"""
Kolory, które naprawdę są na zdjęciu.

BioCLIP dobrze rozumie "co" jest na zdjęciu, ale kolory potrafi pomylić
(np. brązowo-biała huba jako "czarny kapelusz"). Dlatego zanim model wybierze
kolor, liczymy paletę zdjęcia:
  1. piksele grupujemy w kilka kolorów (k-średnich w przestrzeni Lab, bliższej ludzkiemu oku niż RGB),
  2. kolory, których jest dużo przy brzegach kadru, to zwykle tło (las, trawa, pień, cień) –
     ich udział zmniejszamy; roślina jest zwykle w środku,
  3. każdą grupę przypisujemy do najbliższych kolorów ze słownika bazy (kolumny r, g, b).

Wynik: dla każdego koloru ze słownika – jaka część "pierwszego planu" ma ten kolor (0–1).
"""

import numpy as np
from PIL import Image

SAMPLE_SIDE = 96        # zdjęcie zmniejszone do 96 px – wystarcza i jest szybkie
CENTER_SHARE = 0.6      # środek = 60% szerokości i wysokości, reszta to brzeg (tło)
BORDER_PENALTY = 0.8    # ile udziału na brzegu odejmujemy od udziału w środku
CLUSTERS = 8
SHADOW_FLOOR = 0.25      # waga najciemniejszej grupy względem najjaśniejszej
ITERATIONS = 12


def _rgb_to_lab(rgb: np.ndarray) -> np.ndarray:
    """rgb: (N, 3) w zakresie 0–255 -> Lab (N, 3)."""
    c = rgb / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805],
                  [0.2126, 0.7152, 0.0722],
                  [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    lab = np.empty_like(f)
    lab[:, 0] = 116 * f[:, 1] - 16
    lab[:, 1] = 500 * (f[:, 0] - f[:, 1])
    lab[:, 2] = 200 * (f[:, 1] - f[:, 2])
    return lab


def _kmeans(points: np.ndarray, k: int) -> tuple[np.ndarray, np.ndarray]:
    """Proste k-średnich; zwraca (środki, udział każdej grupy)."""
    rng = np.random.default_rng(0)   # stałe ziarno – ten sam wynik dla tego samego zdjęcia
    centers = points[rng.choice(len(points), size=k, replace=False)]
    for _ in range(ITERATIONS):
        distances = ((points[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2)
        labels = distances.argmin(axis=1)
        for i in range(k):
            members = points[labels == i]
            if len(members):
                centers[i] = members.mean(axis=0)
    weights = np.bincount(labels, minlength=k) / len(points)
    return centers, weights


class Palette:
    """
    Kolory pierwszego planu jednego zdjęcia. Liczone raz, potem można je
    przypisywać do różnych list kolorów (np. inne kolory są dozwolone dla kwiatu, inne dla kapelusza).
    """

    def __init__(self, image: Image.Image):
        self.centers = np.zeros((0, 3))
        self.weights = np.zeros(0)

        small = image.convert("RGB").copy()
        small.thumbnail((SAMPLE_SIDE, SAMPLE_SIDE))
        pixels = np.asarray(small, dtype=np.float64)
        h, w = pixels.shape[:2]
        if h * w < CLUSTERS * 4:
            return

        my, mx = int(h * (1 - CENTER_SHARE) / 2), int(w * (1 - CENTER_SHARE) / 2)
        in_center = np.zeros((h, w), dtype=bool)
        in_center[my:h - my, mx:w - mx] = True

        lab = _rgb_to_lab(pixels.reshape(-1, 3))
        centers, _ = _kmeans(lab, CLUSTERS)
        labels = ((lab[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2).argmin(axis=1)

        center_mask = in_center.reshape(-1)
        center_w = np.bincount(labels[center_mask], minlength=CLUSTERS) / max(1, center_mask.sum())
        border_w = np.bincount(labels[~center_mask], minlength=CLUSTERS) / max(1, (~center_mask).sum())

        # pierwszy plan: dużo w środku, mało na brzegu
        weights = np.clip(center_w - BORDER_PENALTY * border_w, 0, None)
        if weights.sum() <= 0:
            weights = center_w

        self.centers = centers
        self.weights = weights / weights.sum()

    def shares(self, colors: list[dict]) -> dict[int, float]:
        """
        colors: kolory z bazy [{"id", "name", "r", "g", "b"}].
        Zwraca {id koloru: udział}, suma = 1. Każda grupa pikseli liczy się w pełni dla
        najbliższego koloru i w połowie dla drugiego (kolory w słowniku bywają bardzo podobne).
        """
        with_rgb = [c for c in colors if all(c.get(x) is not None for x in ("r", "g", "b"))]
        if len(with_rgb) < 2 or len(self.weights) == 0:
            return {}

        dict_lab = _rgb_to_lab(np.array([[c["r"], c["g"], c["b"]] for c in with_rgb], dtype=np.float64))
        shares: dict[int, float] = {int(c["id"]): 0.0 for c in with_rgb}

        # cienie i ciemne zakamarki to rzadko kolor samej rośliny – ciemne grupy liczą się mniej
        # (czarny kapelusz nadal ma szansę: kolor wybiera też BioCLIP, paleta to tylko część oceny)
        light = np.clip(self.centers[:, 0] / 100.0, 0, 1)
        weights = self.weights * (SHADOW_FLOOR + (1 - SHADOW_FLOOR) * light)

        for center_lab, weight in zip(self.centers, weights):
            distances = ((dict_lab - center_lab) ** 2).sum(axis=1)
            nearest = np.argsort(distances)[:2]
            shares[int(with_rgb[nearest[0]]["id"])] += float(weight)
            shares[int(with_rgb[nearest[1]]["id"])] += float(weight) * 0.5

        total = sum(shares.values())
        return {k: v / total for k, v in shares.items()} if total > 0 else {}


def color_shares(image: Image.Image, colors: list[dict]) -> dict[int, float]:
    """Skrót: paleta zdjęcia przypisana do podanych kolorów."""
    return Palette(image).shares(colors)
