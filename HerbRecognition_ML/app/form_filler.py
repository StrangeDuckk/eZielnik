"""
BioCLIP wypełnia formularz wyszukiwania eZielnika.

Dla każdego pola model porównuje zdjęcie z opisami wszystkich dozwolonych
wartości (np. kolory liścia) i wybiera najlepiej pasującą. Pole zostaje
wypełnione tylko wtedy, gdy model jest wystarczająco pewny – w przeciwnym razie
zostaje "Nie wiem", tak jak u użytkownika, który nie jest pewien.

Zasada: model wypełnia tylko to, co widać na zdjęciu.
  * Smak, zapach, grubość, wielkość i miesiąc zbioru – nigdy (nie widać ich).
  * Sok – nigdy (na zdjęciu go nie widać).
  * Korzeń – tylko gdy model jest bardzo pewny, że korzeń jest na zdjęciu.
  * Grzyb – tylko kapelusz; drzewo – liść, kwiat, owoc i pień; zioło – liść, kwiat, owoc (i korzeń).

Wszystko jest odczytywane WYŁĄCZNIE ze zdjęcia – formularz nie korzysta z tego, jaki
gatunek rozpoznały modele, ani z danych roślin w bazie (z bazy są tylko słowniki wartości).
Dzięki temu głos "formularz + wyszukiwarka" jest niezależny od dwóch pozostałych.

Typ rośliny: grzyb czy roślina – królestwo wg BioCLIP (Fungi / Plantae) + opisy typu;
drzewo czy zioło – opisy typu + sceny (cała korona i kora = drzewo; kwiaty i liście z bliska = zioło).

Widoczne części: model wybiera opis całego zdjęcia (scenę, form_prompts.SCENES),
a każda scena mówi, jakie części na niej widać.

Kolor kwiatu, owocu, kapelusza i pnia to połączenie oceny BioCLIP z paletą zdjęcia (palette.py),
bo BioCLIP potrafi np. brązowo-białą hubę nazwać "czarną".
"""

from dataclasses import dataclass, asdict

import numpy as np

from . import form_prompts as fp
from . import settings
from .bioclip import BioClip
from .palette import Palette


@dataclass
class DictItem:
    id: int
    name: str


@dataclass
class FieldGuess:
    part: str          # "plant", "leaf", "flower", "fruit", "hat", "stalk"
    field: str         # "type", "color", "shape", "surface", "hasSpots"
    id: int | None     # wybrana wartość słownika (dla pól Tak/Nie: None)
    value: bool | None # tylko dla pól Tak/Nie
    name: str          # wartość po polsku (do wyświetlenia)
    score: float
    accepted: bool


def _probs(model: BioClip, image_vec, options: list[tuple[DictItem, list[str]]]) -> list[float]:
    vectors = model.class_vectors([prompts for _, prompts in options])
    return [float(p) for p in model.probabilities(image_vec, vectors)]


def _pick(model: BioClip, image_vec, options: list[tuple[DictItem, list[str]]]):
    """Zwraca (najlepsza opcja, pewność) albo (None, 0)."""
    if len(options) < 2:
        return None, 0.0
    probs = _probs(model, image_vec, options)
    best = int(np.argmax(probs))
    return options[best][0], probs[best]


def _as_list(prompts) -> list[str]:
    return [prompts] if isinstance(prompts, str) else list(prompts)


def fill(model: BioClip, image_vec: np.ndarray, dictionaries: dict, image=None,
         kingdom_model: BioClip | None = None, kingdom_vec: np.ndarray | None = None) -> dict:
    """
    model, image_vec – model, który ocenia cechy (ogólny CLIP albo BioCLIP) i wektor zdjęcia z niego,
    image            – zdjęcie (PIL), do palety kolorów; bez niego kolor ocenia tylko model,
    kingdom_model    – BioCLIP do oceny królestwa Fungi / Plantae (zna nazwy taksonomiczne);
                       brak = ocenia ten sam model.
    """
    def items(name: str) -> list[DictItem]:
        return [DictItem(int(d["id"]), str(d["name"])) for d in dictionaries.get(name, [])]

    plant_types = items("plantTypes")
    colors = items("colors")
    shapes = items("shapes")
    surfaces = items("surfaces")
    color_rgb = {int(c["id"]): c for c in dictionaries.get("colors", [])}

    guesses: list[FieldGuess] = []

    # ---------- 1. sceny: co widać na zdjęciu ----------
    scene_names = list(fp.SCENES)
    scene_probs = model.probabilities(image_vec, model.class_vectors([fp.SCENES[n][0] for n in scene_names]))
    scenes = {n: float(p) for n, p in zip(scene_names, scene_probs)}
    parts = {}
    for n, p in scenes.items():
        for part in fp.SCENES[n][1]:
            parts[part] = parts.get(part, 0.0) + p

    # ---------- 2. typ rośliny ----------
    type_options = [(t, fp.PLANT_TYPES[fp.key(t.name)]) for t in plant_types if fp.key(t.name) in fp.PLANT_TYPES]
    type_probs: dict[str, float] = {}
    kingdom_fungi = None
    if len(type_options) >= 2:
        prompt = {fp.key(t.name): p for (t, _), p in zip(type_options, _probs(model, image_vec, type_options))}

        km, kv = (kingdom_model, kingdom_vec) if kingdom_model is not None else (model, image_vec)
        kingdom_fungi = float(km.probabilities(kv, km.class_vectors(
            [fp.KINGDOMS["grzyb"], fp.KINGDOMS["roslina"]]))[0])
        w = settings.FORM_KINGDOM_WEIGHT
        fungus = w * kingdom_fungi + (1 - w) * prompt.get("grzyb", 0.0)

        p_tree, p_herb = prompt.get("drzewo", 0.0), prompt.get("ziolo", 0.0)
        split = p_tree / (p_tree + p_herb) if p_tree + p_herb > 0 else 0.5
        s_tree = sum(scenes[n] for n in fp.TREE_SCENES)
        s_herb = sum(scenes[n] for n in fp.HERB_SCENES)
        if s_tree + s_herb > 0:
            split = (split + s_tree / (s_tree + s_herb)) / 2

        candidates = {"grzyb": fungus, "drzewo": (1 - fungus) * split, "ziolo": (1 - fungus) * (1 - split)}
        type_probs = {k: candidates[k] for k in prompt if k in candidates}

    plant_type, type_score, type_key = None, 0.0, None
    if type_probs:
        type_key = max(type_probs, key=type_probs.get)
        type_score = type_probs[type_key]
        plant_type = next(t for t, _ in type_options if fp.key(t.name) == type_key)

    type_ok = plant_type is not None and type_score >= settings.FORM_TYPE_MIN
    if plant_type:
        guesses.append(FieldGuess("plant", "type", plant_type.id, None, plant_type.name,
                                  type_score, type_ok))

    # ---------- 3. które części widać ----------
    # typ "na pewno" albo przynajmniej "raczej" – grzyb i roślina mają zupełnie inne części
    likely = type_key if type_score >= 0.5 * settings.FORM_TYPE_MIN else None
    is_fungus = likely == "grzyb"
    is_tree = likely == "drzewo"

    visible = set()
    if is_fungus:
        visible.add("hat")                       # grzyb: tylko kapelusz
    elif likely is not None:
        if parts.get("flower", 0) >= settings.FORM_ORGAN_MIN:
            visible.add("flower")
        if parts.get("leaf", 0) >= settings.FORM_ORGAN_MIN:
            visible.add("leaf")
        # owoc: osobny, wyższy próg i musi przeważać nad kwiatem (pąki i dzwonki kwiatów to nie owoce)
        if parts.get("fruit", 0) >= settings.FORM_FRUIT_MIN and parts.get("fruit", 0) > parts.get("flower", 0):
            visible.add("fruit")
        if is_tree and parts.get("stalk", 0) >= settings.FORM_ORGAN_MIN:
            visible.add("stalk")                 # pień tylko u drzewa
        if not is_tree and parts.get("root", 0) >= settings.FORM_ROOT_MIN:
            visible.add("root")                  # korzeń tylko gdy naprawdę go widać
    # sok – nigdy

    # ---------- 4. kolor / kształt / powierzchnia każdej widocznej części ----------
    palette = Palette(image) if image is not None and color_rgb else None

    def dict_field(part: str, field: str, values: list[DictItem], prompt_for, min_score: float,
                   palette_shares: dict[int, float] | None = None, prior=None):
        options = []
        for item in values:
            prompts = prompt_for(fp.key(item.name))
            if prompts:
                options.append((item, _as_list(prompts)))
        if len(options) < 2:
            return
        probs = _probs(model, image_vec, options)
        if prior:
            probs = [p * prior(fp.key(item.name)) for (item, _), p in zip(options, probs)]
            total = sum(probs)
            probs = [p / total for p in probs] if total > 0 else probs
        if palette_shares:
            w = settings.FORM_PALETTE_WEIGHT
            probs = [(1 - w) * p + w * palette_shares.get(item.id, 0.0) for (item, _), p in zip(options, probs)]
        best = int(np.argmax(probs))
        item, score = options[best][0], float(probs[best])
        guesses.append(FieldGuess(part, field, item.id, None, item.name, score, score >= min_score))

    for part in ("leaf", "flower", "fruit", "hat", "stalk", "root"):
        if part not in visible:
            continue

        allowed_colors = set(fp.COLORS_FOR.get(part, []))
        shares = None
        if palette and part in fp.PALETTE_PARTS:
            skip = fp.PALETTE_SKIP.get(part, set())
            shares = palette.shares([color_rgb[c.id] for c in colors
                                     if fp.key(c.name) in allowed_colors and fp.key(c.name) not in skip])
        dict_field(part, "color", colors,
                   lambda k, p=part: [fp.COLOR_TEMPLATES[p].format(fp.COLOR_WORDS[k])]
                   if k in allowed_colors and k in fp.COLOR_WORDS else None,
                   settings.FORM_FIELD_MIN, shares,
                   prior=(lambda k: 1.0 if k in fp.LEAF_GREEN else fp.LEAF_OTHER_COLOR_FACTOR)
                   if part == "leaf" else None)

        if part in fp.SHAPES_FOR:
            shape_prompts = fp.SHAPES_FOR[part]
            dict_field(part, "shape", shapes,
                       lambda k, sp=shape_prompts: sp.get(k),
                       settings.FORM_FIELD_MIN)

        if part in fp.SURFACES_FOR:
            allowed_surfaces = set(fp.SURFACES_FOR[part])
            dict_field(part, "surface", surfaces,
                       lambda k, p=part, a=allowed_surfaces: [fp.SURFACE_TEMPLATES[p].format(fp.SURFACE_WORDS[k])]
                       if k in a and k in fp.SURFACE_WORDS else None,
                       settings.FORM_SURFACE_MIN)

    # ---------- 5. pola Tak/Nie ----------
    for (part, field), (yes_prompts, no_prompts) in fp.FLAGS.items():
        if part not in visible:
            continue
        probs = model.probabilities(image_vec, model.class_vectors([yes_prompts, no_prompts]))
        value = bool(probs[0] >= probs[1])
        score = float(max(probs))
        guesses.append(FieldGuess(part, field, None, value, "Tak" if value else "Nie", score,
                                  score >= settings.FORM_FLAG_MIN))

    return {
        "typeProbabilities": {k: round(v, 4) for k, v in type_probs.items()},
        "kingdomFungi": round(kingdom_fungi, 4) if kingdom_fungi is not None else None,
        "scenes": {k: round(v, 4) for k, v in scenes.items()},
        "organs": {k: round(v, 4) for k, v in parts.items()},
        "visibleParts": sorted(visible),
        "fields": [asdict(g) for g in guesses],
    }
