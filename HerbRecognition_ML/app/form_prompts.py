"""
Opisy po angielsku dla wartości słowników eZielnika (BioCLIP rozumie tylko angielski).

Klucze to polskie nazwy ze słowników w bazie zapisane bez polskich znaków
i małymi literami (funkcja key). Jeśli admin doda nową wartość słownika,
której tu nie ma, model ją pominie – wystarczy dopisać ją do właściwego słownika.

Dla każdej części rośliny są tylko wartości, które mają sens (np. liść nie
bywa "lejowaty", a kapelusz "pierzasty").
"""

import unicodedata


def key(name: str) -> str:
    text = name.replace("ł", "l").replace("Ł", "L")
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return " ".join(text.lower().replace(",", " ").replace("(", " ").replace(")", " ").split())


# ---------------------------------------------------------------------
#  Typ rośliny – tylko z wyglądu na zdjęciu
# ---------------------------------------------------------------------

# Kwiaty z bliska (np. rumianek, wrotycz) i wysokie kwiatostany (np. naparstnica) muszą
# trafiać do "zioło" – stąd dużo opisów kwiatów w klasie zioła, a w klasie drzewa
# tylko pień, kora i cała korona (pojedyncza gałązka z liśćmi wyglądała jak zioło z liśćmi pierzastymi).
PLANT_TYPES = {
    "drzewo": ["a photo of a tall tree with a woody trunk.", "a photo of a tree trunk with bark.",
               "a photo of a forest tree with a crown of branches.", "a photo of a tree in a park."],
    "ziolo": ["a photo of a herbaceous plant.", "a photo of a wildflower.", "a photo of a small green plant.",
              "a close-up photo of a flower with petals.", "a photo of a flowering plant in a meadow.",
              "a close-up photo of the leaves of a small plant.",
              "a photo of a tall flower spike with many bell-shaped flowers.",
              "a photo of a garden plant with flowers.", "a photo of a roadside weed with small flowers.",
              "a photo of a bush with roses."],
    "grzyb": ["a photo of a mushroom.", "a photo of a fungus.", "a photo of a toadstool growing on the forest floor.",
              "a photo of a bracket fungus on a tree trunk."],
}

# Królestwo: BioCLIP uczył się na nazwach taksonomicznych (Fungi, Plantae, ...),
# więc "grzyb czy roślina" ocenia ze zdjęcia pewniej niż z opisów potocznych.
KINGDOMS = {
    "grzyb": ["a photo of Fungi.", "a photo of a fungus, kingdom Fungi.",
              "a photo of Fungi Basidiomycota Agaricomycetes."],
    "roslina": ["a photo of Plantae.", "a photo of a plant, kingdom Plantae.",
                "a photo of Plantae Tracheophyta Magnoliopsida."],
}

# ---------------------------------------------------------------------
#  Co widać na zdjęciu – sceny
# ---------------------------------------------------------------------

# Zamiast pytać osobno "czy widać kwiat", "czy widać owoc" (CLIP źle radzi sobie z "nie ma"),
# model wybiera, który opis całego zdjęcia pasuje najlepiej. Każda scena mówi, jakie części
# na niej widać. Prawdopodobieństwo części = suma prawdopodobieństw scen, na których ją widać.
# Owoce mają opisy konkretne (jagody, jabłka, strąki), żeby kwiaty i pąki nie były brane za owoce.
SCENES = {
    "flower_closeup": (["a close-up photo of a flower in bloom.", "a macro photo of colorful petals.",
                        "a close-up photo of a blossom.", "a close-up photo of a daisy-like flower head."],
                       {"flower"}),
    "flowering_plant": (["a photo of a flowering plant with green leaves.",
                         "a photo of blooming flowers and buds on a green plant.",
                         "a photo of a tall plant with clusters of small flowers.",
                         "a photo of a plant with a spike of bell-shaped flowers."],
                        {"flower", "leaf"}),
    "leafy_plant": (["a photo of a green leafy plant without flowers.", "a close-up photo of green leaves.",
                     "a photo of a plant with serrated green leaves.", "a photo of fresh herb leaves."],
                    {"leaf"}),
    "fruiting_plant": (["a photo of ripe berries on a plant.", "a photo of apples hanging on a branch.",
                        "a close-up photo of a bunch of berries.", "a photo of seed pods on a plant.",
                        "a photo of nuts or acorns on a branch."],
                       {"fruit", "leaf"}),
    "whole_tree": (["a photo of a whole tree.", "a photo of a tree with a crown of leaves."],
                   {"leaf", "stalk"}),
    "bark": (["a close-up photo of tree bark.", "a photo of tree trunks.", "a photo of white birch trunks."],
             {"stalk"}),
    "mushroom": (["a photo of a mushroom cap.", "a photo of a mushroom growing on the ground.",
                  "a photo of a bracket fungus on a tree trunk."],
                 {"hat"}),
    # korzeń zwykle jest w ziemi – wypełniamy go tylko, gdy model jest naprawdę pewny (FORM_ROOT_MIN)
    "roots": (["a photo of plant roots.", "a photo of an uprooted plant with visible roots.",
               "a photo of a root dug out of the soil.", "a close-up photo of a taproot."],
              {"root"}),
}
TREE_SCENES = {"whole_tree", "bark"}
HERB_SCENES = {"flower_closeup", "flowering_plant", "leafy_plant"}

# ---------------------------------------------------------------------
#  Kolory: klucz -> angielska nazwa koloru
# ---------------------------------------------------------------------

COLOR_WORDS = {
    "bialy": "white",
    "kremowy": "cream",
    "zolty": "yellow",
    "zloty": "golden yellow",
    "pomaranczowy": "orange",
    "czerwony": "red",
    "burgundowy": "burgundy",
    "ciemny czerwony": "dark red",
    "brazowy": "brown",
    "ciemny brazowy": "dark brown",
    "bezowy": "beige",
    "rozowy": "pink",
    "rozany": "magenta pink",
    "purpurowy": "purple",
    "fioletowy": "violet",
    "niebieski": "blue",
    "ciemny niebieski": "dark blue",
    "jasny niebieski": "light blue",
    "turkusowy": "turquoise",
    "jasny zielony": "light green",
    "zielony": "green",
    "ciemny zielony": "dark green",
    "oliwkowy": "olive green",
    "szary": "grey",
    "ciemny szary": "dark grey",
    "czarny": "black",
}

# szablon opisu i dozwolone kolory dla każdej części
COLOR_TEMPLATES = {
    "leaf": "a photo of a plant with {} leaves.",
    "flower": "a photo of {} flowers.",
    "fruit": "a photo of {} fruits.",
    "hat": "a photo of a mushroom with a {} cap.",
    "stalk": "a photo of a tree with {} bark.",
    "root": "a photo of {} plant roots.",
}

COLORS_FOR = {
    "leaf": ["jasny zielony", "zielony", "ciemny zielony", "oliwkowy", "szary", "zolty",
             "czerwony", "burgundowy", "purpurowy", "brazowy"],
    "flower": [k for k in COLOR_WORDS if k not in ("oliwkowy", "ciemny szary", "ciemny zielony")],
    "fruit": list(COLOR_WORDS),
    "hat": ["bialy", "kremowy", "bezowy", "zolty", "zloty", "pomaranczowy", "czerwony",
            "brazowy", "ciemny brazowy", "szary", "oliwkowy", "zielony", "fioletowy", "czarny"],
    "stalk": ["bialy", "szary", "ciemny szary", "brazowy", "ciemny brazowy", "ciemny czerwony",
              "zielony", "czarny"],
    "root": ["bialy", "kremowy", "bezowy", "zolty", "pomaranczowy", "czerwony", "brazowy",
             "ciemny brazowy", "czarny"],
}

# części, dla których kolor bierzemy też z palety zdjęcia (palette.py): to one zwykle
# zajmują środek kadru. Liść – tylko BioCLIP, bo na zdjęciu kwiatu paleta
# pokazałaby kolor kwiatu, a nie liścia.
PALETTE_PARTS = {"flower", "hat", "fruit", "stalk"}
# kolory pomijane w palecie danej części (zieleń w kadrze to prawie zawsze liście, nie kwiat)
PALETTE_SKIP = {
    "flower": {"jasny zielony", "zielony", "ciemny zielony", "oliwkowy"},
    "fruit": {"jasny zielony", "ciemny zielony", "oliwkowy"},
    "stalk": {"zielony"},
}

# kolory liści inne niż zielone muszą być wyraźnie widoczne – mnożnik przed wyborem
# (bez tego model widział np. "purpurowe" liście wrotyczu)
LEAF_GREEN = {"jasny zielony", "zielony", "ciemny zielony", "oliwkowy"}
LEAF_OTHER_COLOR_FACTOR = 0.4

# ---------------------------------------------------------------------
#  Kształty: pełne opisy dla każdej części
# ---------------------------------------------------------------------

SHAPES_FOR = {
    "leaf": {
        "okragly": "a photo of a plant with round leaves.",
        "owalny jajowaty": "a photo of a plant with oval, egg-shaped leaves.",
        "lezkowaty": "a photo of a plant with teardrop-shaped leaves.",
        "trojkatny grotowaty": "a photo of a plant with triangular, arrow-shaped leaves.",
        "sercowaty": "a photo of a plant with heart-shaped leaves.",
        "liniowy wydluzony": "a photo of a plant with long, narrow, linear leaves.",
        "nieregularny": "a photo of a plant with irregular, deeply lobed leaves.",
        "pierzasty": "a photo of a plant with pinnate, feather-like compound leaves.",
        "polkolisty nerkowaty": "a photo of a plant with kidney-shaped leaves.",
        "koniczynowaty": "a photo of a plant with clover-like leaves made of three leaflets.",
    },
    "flower": {
        "okragly": "a photo of round, flat, daisy-like flowers.",
        "kulisty": "a photo of globular, ball-shaped flower heads.",
        "baldachimowaty": "a photo of tiny flowers in flat umbrella-shaped clusters.",
        "lejowaty": "a photo of funnel-shaped, trumpet-like flowers.",
        "liniowy wydluzony": "a photo of flowers in long narrow spikes or catkins.",
        "nieregularny": "a photo of irregular, asymmetric flowers.",
        "lezkowaty": "a photo of drooping bell-shaped flowers.",
    },
    "fruit": {
        "kulisty": "a photo of small round berries.",
        "okragly": "a photo of round fruits.",
        "owalny jajowaty": "a photo of oval fruits.",
        "lezkowaty": "a photo of teardrop-shaped fruits.",
        "gruszkowaty": "a photo of pear-shaped fruits.",
        "liniowy wydluzony": "a photo of long narrow pods or elongated fruits.",
        "trojkatny grotowaty": "a photo of triangular fruits.",
        "nieregularny": "a photo of irregularly shaped fruits.",
    },
    "hat": {
        "okragly": "a photo of a mushroom with a flat round cap.",
        "kulisty": "a photo of a mushroom with a ball-shaped cap.",
        "polkolisty nerkowaty": ["a photo of a mushroom with a hemispherical, convex cap.",
                                 "a photo of a bracket fungus with a semicircular, kidney-shaped cap."],
        "lejowaty": "a photo of a mushroom with a funnel-shaped cap.",
        "nieregularny": "a photo of a mushroom with an irregular, wavy cap.",
        "owalny jajowaty": "a photo of a mushroom with an egg-shaped cap.",
    },
}

# ---------------------------------------------------------------------
#  Powierzchnie
# ---------------------------------------------------------------------

SURFACE_WORDS = {
    "gladka": "smooth",
    "szorstki": "rough",
    "kolczasty": "spiny, thorny",
    "wilgotny": "wet, slimy",
    "suchy": "dry",
    "welurowy omszaly": "velvety, fuzzy",
    "woskowy": "waxy",
    "pomarszczony": "wrinkled",
    "blyszczacy": "glossy, shiny",
    "matowy": "matte",
    "delikatne gietkie wloski": "covered with fine soft hairs",
}

SURFACE_TEMPLATES = {
    "leaf": "a photo of a plant with {} leaves.",
    "fruit": "a photo of {} fruits.",
    "hat": "a photo of a mushroom with a {} cap.",
    "root": "a photo of {} plant roots.",
}

SURFACES_FOR = {
    "leaf": ["gladka", "szorstki", "kolczasty", "welurowy omszaly", "woskowy", "pomarszczony",
             "blyszczacy", "matowy", "delikatne gietkie wloski"],
    "fruit": ["gladka", "szorstki", "kolczasty", "welurowy omszaly", "woskowy", "pomarszczony",
              "blyszczacy", "matowy", "suchy"],
    "hat": ["gladka", "szorstki", "wilgotny", "suchy", "welurowy omszaly", "pomarszczony",
            "blyszczacy", "matowy"],
    "root": ["gladka", "szorstki", "pomarszczony"],
}

# ---------------------------------------------------------------------
#  Pola Tak/Nie: (opis "tak", opis "nie")
# ---------------------------------------------------------------------

FLAGS = {
    ("hat", "hasSpots"): (
        ["a photo of a mushroom with white spots on its cap."],
        ["a photo of a mushroom with a plain cap without spots."]),
    ("leaf", "hasSpots"): (
        ["a photo of leaves with dark spots."],
        ["a photo of plain, evenly colored leaves."]),
}
