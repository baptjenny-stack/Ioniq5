# -*- coding: utf-8 -*-
"""Audit AZERTY : compare les caracteres tapables du clavier Secours
(kbRows dans WifiPage.qml) avec un vrai clavier AZERTY francais.

Sortie : caractere par caractere, PRESENT / ABSENT, avec la touche AZERTY
d'origine (normal, Maj, AltGr). Un caractere absent est acceptable seulement
s'il est marque (optionnel).
"""
import json
import os
import re
import sys

QML = os.environ.get("QML_PATH",
                     "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/qml/WifiPage.qml")
if not os.path.exists(QML):
    QML = r"C:\Users\kme88\Ioniq5\tuile-wifi-aa\qml\WifiPage.qml"

# --- extraction des chaines QML --------------------------------------------
def parse_rows(block):
    """Parseur mini-JS : une rangee = un groupe [...], chaque chaine QML
    (echappements \\" \\\\ \\uXXXX) devient un token. Les crochets DANS les
    chaines sont respectes."""
    rows, cur, i, n = [], [], 0, len(block)
    in_str = False
    tok = ""
    while i < n:
        c = block[i]
        if in_str:
            if c == "\\" and i + 1 < n:
                if block[i + 1] == "u":
                    tok += chr(int(block[i + 2:i + 6], 16))
                    i += 6
                    continue
                nxt = block[i + 1]
                tok += {"n": "\n", "t": "\t", '"': '"',
                        "\\": "\\", "'": "'"}.get(nxt, nxt)
                i += 2
                continue
            if c == '"':
                in_str = False
                cur.append(tok)
                tok = ""
            else:
                tok += c
            i += 1
            continue
        if c == '"':
            in_str = True
        elif c == "]" and cur:
            rows.append(cur)
            cur = []
        i += 1
    return rows

def extract_kbrows(text):
    m = re.search(r'readonly property var kbRows:.*?(?=\n    // ----)',
                  text, re.S)
    if not m:
        sys.exit("kbRows introuvable")
    rows = parse_rows(m.group(0))
    layers, cur = [], []
    for row in rows:
        cur.append(row)
        if row and row[0] in ("abc", "SYM"):
            layers.append(cur)
            cur = []
    return layers

qml = open(QML, encoding="utf-8").read()
layers = extract_kbrows(qml)
rows = [r for grp in layers for r in grp]

# couches : lettres = celle qui contient les chiffres 0-9 (attention : "²".isdigit()
# est True en Python, d'ou le test explicite), ?123 = celle avec "!",
# =\< = la restante
layers_by_name = {}
for grp in layers:
    flat = {k for row in grp for k in row}
    if any(k in "0123456789" for k in flat):
        layers_by_name["lettres"] = grp
    elif "!" in flat:
        layers_by_name["sym123"] = grp
    else:
        layers_by_name["more"] = grp

assert set(layers_by_name) == {"lettres", "sym123", "more"}, layers_by_name.keys()

typeable = set()
for grp in layers_by_name.values():
    for row in grp:
        for k in row:
            if k in ("SHIFT", "SYM", "MORE", "abc", "SPACE", "BKSP"):
                continue
            typeable.add(k)
            # Maj capitalise (lettres ET accents, regle kbKey/secKey v1.4.2)
            typeable.add(k.upper())

# --- inventaire AZERTY français --------------------------------------------
# (caractere, touche, description, obligatoire)
AZERTY = [
    # rangée chiffres, touche directe
    ("&", "&", "direct", True),
    ("é", "é", "direct", True),
    ('"', '"', "direct", True),
    ("'", "'", "direct", True),
    ("(", "(", "direct", True),
    ("-", "-", "direct", True),
    ("è", "è", "direct", True),
    ("_", "_", "direct", True),
    ("ç", "ç", "direct", True),
    ("à", "à", "direct", True),
    (")", ")", "direct", True),
    ("=", "=", "direct", True),
    # rangée chiffres, Maj
    ("1", "1", "Maj", True), ("2", "2", "Maj", True), ("3", "3", "Maj", True),
    ("4", "4", "Maj", True), ("5", "5", "Maj", True), ("6", "6", "Maj", True),
    ("7", "7", "Maj", True), ("8", "8", "Maj", True), ("9", "9", "Maj", True),
    ("0", "0", "Maj", True),
    ("°", ")", "Maj", False),
    ("+", "=", "Maj", True),
    # lettres min + maj
] + [(c, c, "direct", True) for c in "azertyuiopqsdfghjklmwxcvbn"] \
  + [(c.upper(), c, "Maj", True) for c in "azertyuiopqsdfghjklmwxcvbn"] + [
    # rangée basse
    (",", ",", "direct", True),
    (";", ";", "direct", True),
    (":", ":", "direct", True),
    ("!", "!", "direct", True),
    ("?", ",", "Maj", True),
    (".", ";", "Maj", True),
    ("/", ":", "Maj", True),
    # caractères shell / config courants (hors AZERTY direct)
    ("@", "0", "AltGr-é or ?123", True),
    ("#", "3", "AltGr or ?123", True),
    ("$", ")", "AltGr or ?123", True),
    ("%", "é", "Maj or ?123", True),
    ("*", "*", "direct/?123", True),
    ("~", "~", "AltGr or ?123", True),
    ("`", "`", "AltGr or =\\<", True),
    ("\\", "\\", "AltGr or =\\<", True),
    ("|", "|", "AltGr or =\\<", True),
    ("<", "<", "AltGr or =\\<", True),
    (">", ">", "AltGr or =\\<", True),
    ("[", "[", "AltGr or =\\<", True),
    ("]", "]", "AltGr or =\\<", True),
    ("{", "{", "AltGr or =\\<", True),
    ("}", "}", "AltGr or =\\<", True),
    ("^", "^", "direct (chapeau)", True),
    ("¨", "^", "Maj (trema)", False),
    ("€", "e", "AltGr", False),
    ("£", "3", "AltGr", False),
    ("¤", ")", "AltGr", False),
    ("§", ";", "AltGr", False),
    ("µ", "*", "AltGr", False),
    ("²", "²", "direct", False),
    ("ù", "ù", "AltGr-è", False),
    ("œ", "o", "AltGr", False),
    ("«", "k", "AltGr", False),
    ("»", "l", "AltGr", False),
    # accents usuels (nos rangées dédiées)
    ("ê", "e", "accent ajoute", False),
    ("â", "a", "accent ajoute", False),
    ("î", "i", "accent ajoute", False),
    ("ô", "o", "accent ajoute", False),
    ("û", "u", "accent ajoute", False),
    ("ù", "ù", "accent ajoute", False),
    ("ü", "u", "trema alemand", False),
    ("ö", "o", "trema alemand", False),
    ("ï", "i", "trema", False),
    ("ÿ", "y", "trema", False),
    ("É", "é", "Maj+accent", False),
    ("È", "è", "Maj+accent", False),
    ("Ç", "ç", "Maj+accent", False),
    ("À", "à", "Maj+accent", False),
]

missing_req, missing_opt, present = [], [], []
for ch, key, how, req in AZERTY:
    if ch in typeable:
        present.append((ch, how))
    elif req:
        missing_req.append((ch, key, how))
    else:
        missing_opt.append((ch, key, how))

# capitales accentuees via Maj ?
def maj_ok(ch):
    return ch.upper() in typeable or (ch.upper() != ch and ch.upper() in typeable)

print("=== COUCHES EXTRAITES ===")
for i, row in enumerate(rows):
    print("rangee %2d : %s" % (i + 1, " ".join(row)))

print("\n=== OBLIGATOIRES MANQUANTS (%d) ===" % len(missing_req))
for ch, key, how in missing_req:
    print("  MANQUE  %r  (touche AZERTY %s, %s)" % (ch, key, how))
if not missing_req:
    print("  aucun")

print("\n=== OPTIONNELS ABSENTS (%d) ===" % len(missing_opt))
for ch, key, how in missing_opt:
    print("  absent  %r  (touche AZERTY %s, %s)" % (ch, key, how))

# doublons inutiles ?
from collections import Counter
cnt = Counter()
for grp in layers_by_name.values():
    for row in grp:
        for k in row:
            if k not in ("SHIFT", "SYM", "MORE", "abc", "SPACE", "BKSP"):
                cnt[k] += 1
dups = {k: v for k, v in cnt.items() if v > 1}
print("\n=== DOUBLONS ENTRE COUCHES (info) ===")
print(" ", ", ".join("%s x%d" % (k, v) for k, v in sorted(dups.items())) or "aucun")

print("\nBILAN : %d pres, %d obligatoires manquants, %d optionnels absents"
      % (len(present), len(missing_req), len(missing_opt)))
sys.exit(1 if missing_req else 0)
