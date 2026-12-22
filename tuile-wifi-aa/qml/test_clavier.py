# -*- coding: utf-8 -*-
"""Banc d'essai integral du clavier Secours (WifiPage.qml v1.4.2).

Extraction reelle de kbRows (parseur mini-JS, echappements \\" \\\\ \\uXXXX),
simulation complete de la machine a etats (SYM/MORE/abc/Maj), frappe de
commandes reelles, audit ASCII, integralite touche/tat/couche, coherence
kbKey == secKey.
"""
import re
import sys

QML = "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/qml/WifiPage.qml"
src = open(QML, encoding="utf-8").read()
errors = []

# ---- 1. extraction des couches kbRows -------------------------------------
anchor = src.find("readonly property var kbRows:")
endmark = src.find("// ---- ping", anchor)
if anchor < 0 or endmark < 0:
    print("ECHEC: bloc kbRows introuvable")
    sys.exit(1)
block = src[anchor:endmark]


def parse_rows(text):
    rows, cur, i, n = [], [], 0, len(text)
    in_str = False
    tok = ""
    while i < n:
        c = text[i]
        if in_str:
            if c == "\\" and i + 1 < n:
                if text[i + 1] == "u":
                    tok += chr(int(text[i + 2:i + 6], 16))
                    i += 6
                    continue
                tok += {"n": "\n", "t": "\t", '"': '"', "\\": "\\",
                        "'": "'"}.get(text[i + 1], text[i + 1])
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


raw_rows = parse_rows(block)
layers, cur = [], []
for row in raw_rows:
    cur.append(row)
    if row and row[0] in ("abc", "SYM"):
        layers.append(cur)
        cur = []

if len(layers) != 3:
    errors.append("nb de couches kbRows = %d (attendu 3)" % len(layers))
if [len(g) for g in layers] != [4, 3, 5]:
    errors.append("rangees par couche = %s (attendu [4, 3, 5])"
                  % [len(g) for g in layers])

by_name = {}
for grp in layers:
    flat = {k for row in grp for k in row}
    if any(k in "0123456789" for k in flat):
        by_name["lettres"] = grp
    elif "!" in flat:
        by_name["sym123"] = grp
    else:
        by_name["more"] = grp
assert set(by_name) == {"lettres", "sym123", "more"}, by_name.keys()

sym2 = [k for row in by_name["more"] for k in row]
sym1 = [k for row in by_name["sym123"] for k in row]
letters = [k for row in by_name["lettres"] for k in row]

print("couche 2 (=\\<) :", " | ".join(" ".join(r) for r in by_name["more"]))
print("couche 1 (?123) :", " | ".join(" ".join(r) for r in by_name["sym123"]))
print("lettres :", " | ".join(" ".join(r) for r in by_name["lettres"]))

# ---- 2. machine a etats (miroir exact de kbKey/secKey v1.4.2) --------------
state = {"sym": 0, "shift": False}


def press(k, buf):
    if k == "SHIFT":
        state["shift"] = not state["shift"]
        return buf
    if k == "SYM":
        state["sym"] = 1
        return buf
    if k == "abc":
        state["sym"] = 0
        return buf
    if k == "MORE":
        state["sym"] = 2 if state["sym"] == 1 else 1
        return buf
    if k == "SPACE":
        return buf + " "
    if k == "BKSP":
        return buf[:-1]
    ch = k
    if state["shift"] and k != k.upper():
        ch = k.upper()
    return buf + ch


CTRL = {"SHIFT", "SYM", "abc", "MORE", "SPACE", "BKSP"}


def find_key(ch):
    """(couche, touche_a_presser) ou None."""
    for L, keys in ((0, letters), (1, sym1), (2, sym2)):
        if ch in keys:
            return L, ch
        if ch != ch.lower() and ch.lower() in keys:
            return L, ch.lower()
    return None


def type_cmd(cmd):
    global state
    state = {"sym": 0, "shift": False}
    buf = ""
    presses = []
    for ch in cmd:
        if ch == " ":
            presses.append("SPACE")
            buf = press("SPACE", buf)
            continue
        found = find_key(ch)
        if found is None:
            return None, "caractere injoignable: %r" % ch
        L, base = found
        while state["sym"] != L:
            if L == 0:
                presses.append("abc")
                buf = press("abc", buf)
            elif state["sym"] == 0:
                presses.append("SYM")
                buf = press("SYM", buf)
            else:
                presses.append("MORE")
                buf = press("MORE", buf)
        need_shift = base != ch
        if state["shift"] != need_shift:
            presses.append("SHIFT")
            buf = press("SHIFT", buf)
        presses.append(base)
        buf = press(base, buf)
    return buf, presses


# ---- 3. commandes reelles ---------------------------------------------------
tests = [
    "cp /rw_data/wifi/wifi_daemon.bak-20261222 /rw_data/wifi/wifi_daemon && systemctl restart wifi-daemon",
    "dmesg | tail -50 > /tmp/dmesg.log",
    'echo "secours ok" > /tmp/a.txt',
    "sh /rw_data/wifi/rescue/start.sh",
    "tar czf /rw_data/wifi/logs.tgz /rw_data/wifi/daemon.log",
    "IONIQ5-Test maj",
    "grep -c \"applying\" /rw_data/wifi/status.json",
    "echo d\u00e9j\u00e0 vu > /tmp/a.txt",
    "mv /tmp/\u00c9.txt /tmp/e.txt",
    'sed -i "s/\\x27/quotes/g" /tmp/f.conf',
]
for cmd in tests:
    buf, info = type_cmd(cmd)
    if buf != cmd:
        errors.append("frappe KO: %r -> %r (%s)"
                      % (cmd[:40], (buf or "")[:40], info))
    else:
        print("frappe OK (%2d touches): %s" % (len(info), cmd[:52]))

# ---- 4. audit ASCII imprimable ----------------------------------------------
missing = []
for c in range(33, 127):
    ch = chr(c)
    if ch in letters or ch in sym1 or ch in sym2:
        continue
    if ch != ch.lower() and ch.lower() in letters:
        continue   # majuscules via Maj epingle
    missing.append(ch)
print("ASCII injoignables :", " ".join(missing) if missing else "AUCUN")
if missing:
    errors.append("ASCII injoignable: %s" % " ".join(missing))

# ---- 5. coherence structurelle ----------------------------------------------
if "property bool kbSym" in src:
    errors.append("kbSym encore bool quelque part")
if re.search(r"kbSym = false", src):
    errors.append("kbSym = false restant")
if re.search(r"kbSym = !kbSym", src):
    errors.append("kbSym = !kbSym restant")
n_more = len(re.findall(r'"MORE"', src))
# 9 = 8 historiques + 2 dans secKeyW (boucle + largeur) - 1 (le delegate
# Secours ne teste plus "MORE" en dur : la largeur vient de secKeyW)
if n_more != 9:
    errors.append("occurrences MORE = %d (attendu 9)" % n_more)
if src.count("{") != src.count("}"):
    errors.append("accolades {} %d/%d"
                  % (src.count("{"), src.count("}")))
if src.count("(") != src.count(")"):
    errors.append("parentheses () %d/%d"
                  % (src.count("("), src.count(")")))
if 'return "=\\\\<"' not in src:
    errors.append("label =\\< manquant")
print("MORE x%d, accolades %d/%d, parentheses %d/%d" % (
    n_more, src.count("{"), src.count("}"), src.count("("), src.count(")")))

# ---- 6. INTEGRALITE : chaque touche, chaque couche, Maj, toggles -------------
def fresh(sym=0, shift=False):
    global state
    state = {"sym": sym, "shift": shift}
    return ""


checks = [0]


def expect(desc, got, want):
    checks[0] += 1
    if got != want:
        errors.append("touche KO: %s -> %r (attendu %r)" % (desc, got, want))


for name, keys in (("l0", letters), ("l1", sym1), ("l2", sym2)):
    for k in keys:
        if k in CTRL:
            continue
        want = k.upper() if k != k.upper() else k
        expect("%s %r" % (name, k), press(k, fresh(0 if name == "l0" else
                                                    (1 if name == "l1" else 2))), k)
        expect("%s maj %r" % (name, k),
               press(k, fresh(0 if name == "l0" else
                              (1 if name == "l1" else 2), True)), want)

for L in (0, 1, 2):
    expect("espace couche %d" % L, press("SPACE", fresh(L)), " ")
expect("bksp champ vide", press("BKSP", fresh(0)), "")
buf = fresh(0)
buf = press("a", buf)
buf = press("BKSP", buf)
expect("bksp champ plein", buf, "")

# Maj + accents specifiques (couche 2)
for k in ("é", "è", "à", "ç"):
    expect("maj accent %s" % k, press(k, fresh(2, True)), k.upper())


def end_state(seq, start=(0, False)):
    global state
    state = {"sym": start[0], "shift": start[1]}
    for k in seq:
        press(k, "")
    return (state["sym"], state["shift"])


for desc, seq, start, want in [
    ("SYM depuis 0", ["SYM"], (0, False), (1, False)),
    ("SYM depuis 1", ["SYM"], (1, False), (1, False)),
    ("MORE depuis 1", ["MORE"], (1, False), (2, False)),
    ("MORE depuis 2", ["MORE"], (2, False), (1, False)),
    ("abc depuis 1", ["abc"], (1, False), (0, False)),
    ("abc depuis 2", ["abc"], (2, False), (0, False)),
    ("SYM depuis 2", ["SYM"], (2, False), (1, False)),
    ("MORE depuis 0", ["MORE"], (0, False), (1, False)),
    ("Maj bascule", ["SHIFT"], (0, False), (0, True)),
    ("Maj x2", ["SHIFT", "SHIFT"], (0, False), (0, False)),
    ("cycle ?123 puis =< puis abc", ["SYM", "MORE", "abc"], (0, False), (0, False)),
]:
    expect(desc, end_state(seq, start), want)

buf = fresh(0, True)
buf = press("a", buf)
buf = press("b", buf)
expect("maj epingle AB", buf, "AB")
state["shift"] = False
buf = press("c", buf)
expect("apres relachement", buf, "ABc")


def fn_logic(name):
    m = re.search(r"function %s\(k\) \{(.*?)\n    \}" % name, src, re.S)
    lines = [l.strip() for l in m.group(1).strip().splitlines()]
    return [l for l in lines if "pskField" not in l and "secInput" not in l]


kb_logic, sec_logic = fn_logic("kbKey"), fn_logic("secKey")
if kb_logic != sec_logic:
    errors.append("kbKey/secKey divergent")
else:
    print("kbKey et secKey : logique identique (%d lignes)" % len(kb_logic))
print("integralite : %d verifications touche/etat" % checks[0])

print()
if errors:
    print("== ERREURS ==")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print("== TOUS LES TESTS PASSENT ==")
