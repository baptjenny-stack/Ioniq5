# -*- coding: utf-8 -*-
"""Visuel v1.4.3 : onglet Secours complet, clavier etire vers la droite.

Lit kbRows et les coordonnees reelles du QML, applique la meme logique de
largeur que secKeyW (rangees alignees a x=714, bord de la barre), dessine
le tab 1:1 en SVG.
"""
import re

QML = "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/qml/WifiPage.qml"
src = open(QML, encoding="utf-8").read()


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


anchor = src.find("readonly property var kbRows:")
raw = parse_rows(src[anchor:src.find("// ---- ping", anchor)])
couches, cur = [], []
for row in raw:
    cur.append(row)
    if row and row[0] in ("abc", "SYM"):
        couches.append(cur)
        cur = []
couches.sort(key=lambda g: 0 if any(k in "0123456789" for r in g for k in r)
             else (1 if "!" in {k for r in g for k in r} else 2))
NOMS = ["lettres (defaut)", "?123", "=\\<"]

SPEC = {"SHIFT", "BKSP", "SYM", "MORE", "abc"}
KX, SP, KH = 0, 6, 40
RIGHT = 714


def sec_key_w(row, k):
    n = len(row)
    spec = sum(1 for x in row if x in SPEC)
    norm = sum(1 for x in row if x not in SPEC and x != "SPACE")
    if k == "SPACE":
        return RIGHT - spec * 86 - norm * 66 - (n - 1) * SP
    if k in SPEC:
        return 86
    if "SPACE" in row:
        return 66
    return (RIGHT - spec * 86 - (n - 1) * SP) / norm


LBL = {"BKSP": "\u2190", "SHIFT": "Maj", "SPACE": "espace",
       "SYM": "?123", "abc": "abc", "MORE": "=\\<"}


def esc(s):
    return (s.replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace('"', "&quot;"))


svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="920" '
       'font-family="Segoe UI, sans-serif">',
       '<rect width="1920" height="920" fill="#101418"/>',
       '<text x="20" y="34" font-size="22" fill="#E6E6E6" font-weight="600">'
       'Onglet Secours v1.4.3 \u2014 clavier \u00e9tir\u00e9 : toutes les rang\u00e9es '
       'finissent au bord de la barre Reconnexion (x=714)</text>']

# ---- fond du tab (zone utile) ----
svg.append('<rect x="0" y="60" width="1920" height="614" fill="#181C22"/>')

# ---- console ----
svg.append('<rect x="14" y="166" width="1090" height="164" rx="12" '
           'fill="#0B0E12" stroke="#2A313A" stroke-width="1"/>')
svg.append('<text x="30" y="192" font-size="13" fill="#4A9E4A">'
           '23:46:22 \u00e9couteur secours d\u00e9marr\u00e9 \u00b7 127.0.0.1:8094 '
           '\u00b7 loopback uniquement</text>')
svg.append('<text x="30" y="216" font-size="13" fill="#4A9E4A">'
           '05:15:33 \u00e9couteur secours d\u00e9marr\u00e9 \u00b7 127.0.0.1:8094 '
           '\u00b7 loopback uniquement</text>')
svg.append('<text x="30" y="240" font-size="13" fill="#4A9E4A">'
           '05:37:27 \u00e9couteur secours d\u00e9marr\u00e9 \u00b7 127.0.0.1:8094 '
           '\u00b7 loopback uniquement</text>')
svg.append('<text x="30" y="316" font-size="12" fill="#5A6169">'
           'console \u00e9largie 164 px (v1.4.2)</text>')

# ---- saisie + boutons ----
svg.append('<rect x="14" y="334" width="530" height="44" rx="10" '
           'fill="#20262E" stroke="#39424D" stroke-width="1"/>')
svg.append('<text x="30" y="362" font-size="16" fill="#00A9CE">&gt; |</text>')
for x, w, t in [(738, 100, "Historique"), (846, 180, "Ex\u00e9cuter"),
                (1034, 70, "Effacer")]:
    fill = "#0E5E77" if t == "Ex\u00e9cuter" else "#232A33"
    svg.append('<rect x="%d" y="334" width="%d" height="44" rx="10" '
               'fill="%s"/>' % (x, w, fill))
    svg.append('<text x="%d" y="362" font-size="15" fill="#E6E6E6" '
               'text-anchor="middle">%s</text>' % (x + w / 2, t))

# ---- clavier etire (couche lettres dans le tab) ----
kb_y = 382
couche0 = couches[0]
for ri, row in enumerate(couche0):
    x = KX
    y = kb_y + ri * (KH + SP)
    for k in row:
        w = sec_key_w(row, k)
        lbl = LBL.get(k, k)
        fill = "#2A323C"
        svg.append('<rect x="%g" y="%g" width="%g" height="40" rx="8" '
                   'fill="%s" stroke="#45505C" stroke-width="1"/>'
                   % (x, y, w, fill))
        fs = 15 if len(lbl) < 8 else 12
        svg.append('<text x="%g" y="%g" font-size="%d" fill="#E6E6E6" '
                   'text-anchor="middle">%s</text>'
                   % (x + w / 2, y + 25, fs, esc(lbl)))
        x += w + SP

# lignes guide : bord droit clavier vs bord gauche barre
svg.append('<line x1="714" y1="382" x2="714" y2="606" stroke="#C0392B" '
           'stroke-width="1.5" stroke-dasharray="5,4"/>')
svg.append('<text x="720" y="396" font-size="12" fill="#E67E22">'
           'bord clavier (714) \u2192 colle la barre (720)</text>')

# ---- barre Reconnexion ----
svg.append('<rect x="720" y="566" width="360" height="40" rx="10" '
           'fill="#232A33" stroke="#39424D" stroke-width="1"/>')
svg.append('<text x="734" y="582" font-size="12" fill="#00A9CE" '
           'font-weight="600">Reconnexion</text>')
svg.append('<text x="734" y="600" font-size="12" fill="#8A939E">Client : '
           'HUAWEI_B628_E6 \u00b7 192.168.1.228      AP : Ioniq5Kme \u00b7 inactif'
           '</text>')
svg.append('<text x="1056" y="600" font-size="12" fill="#8A939E" '
           'text-anchor="end">ssh -p 2222</text>')

# ---- colonne droite ----
svg.append('<rect x="1110" y="150" width="380" height="104" rx="12" '
           'fill="#20262E" stroke="#39424D" stroke-width="1"/>')
svg.append('<text x="1124" y="172" font-size="14" fill="#8A939E">Secours'
           '</text>')
svg.append('<circle cx="1198" cy="167" r="6" fill="#66BB6A"/>')
svg.append('<text x="1124" y="196" font-size="16" fill="#E6E6E6" '
           'font-weight="600">\u00c9couteur : actif</text>')
svg.append('<text x="1124" y="216" font-size="12" fill="#8A939E">'
           '127.0.0.1:8094 \u00b7 loopback \u00b7 1 backups</text>')
svg.append('<text x="1124" y="236" font-size="12" fill="#8A939E">'
           'Derni\u00e8re action : OK</text>')

svg.append('<rect x="1110" y="262" width="380" height="340" rx="12" '
           'fill="#20262E" stroke="#39424D" stroke-width="1"/>')
svg.append('<text x="1124" y="282" font-size="14" fill="#8A939E">'
           'Pr\u00e9r\u00e9glages (r\u00e9parer sans clavier)</text>')
PRESETS = ["Wi-Fi reset", "Wi-Fi ON", "Wi-Fi OFF", "AP ON", "AP OFF",
           "SSH relance", "Client HUAWEI", "\u00c9tat r\u00e9seau", "Ping test",
           "Logs secours", "Snapshot cfg", "Restaurer snap", "AP \u2192 d\u00e9faut",
           "Unit\u00e9s \u2192 origine", "Hotfix iptables", "Reboot UI"]
KINDC = ["#00A9CE", "#E67E22", "#C0392B"]
for i, p in enumerate(PRESETS):
    px = 1118 + (i % 2) * 184
    py = 294 + (i // 2) * 36
    kc = KINDC[0] if i < 10 else (KINDC[1] if i < 14 else KINDC[2])
    svg.append('<rect x="%d" y="%d" width="180" height="32" rx="7" '
               'fill="#232A33" stroke="%s" stroke-width="1"/>' % (px, py, kc))
    svg.append('<text x="%d" y="%d" font-size="12" fill="#E6E6E6" '
               'text-anchor="middle">%s</text>' % (px + 90, py + 20, p))
svg.append('<text x="1110" y="628" font-size="12" fill="#5A6169">'
           '4-6 boutons r\u00e9serv\u00e9s \u00e0 venir (liste \u00e0 choisir)</text>')

# ---- mini-claviers des 2 autres couches (meme logique d'etirement) ----
svg.append('<text x="20" y="650" font-size="14" fill="#5A6169" '
           'font-weight="600">Les 3 couches (m\u00eame logique d\u2019\u00e9tirement, '
           'bord droit 714) :</text>')
y = 664
for ci in range(3):
    x0 = 20
    svg.append('<text x="%d" y="%d" font-size="12" fill="#5A6169">couche %s :</text>'
               % (x0, y + 12, esc(NOMS[ci])))
    for row in couches[ci]:
        x = x0 + 110
        for k in row:
            w = sec_key_w(row, k)
            svg.append('<rect x="%g" y="%g" width="%g" height="14" rx="3" '
                       'fill="#2A323C" stroke="#45505C" stroke-width="0.5"/>'
                       % (x, y, w))
            svg.append('<text x="%g" y="%g" font-size="10" fill="#8A939E" '
                       'text-anchor="middle">%s</text>'
                       % (x + w / 2, y + 11, esc(LBL.get(k, k))))
            x += w + SP
        y += 18
    y += 10

svg.append('</svg>')
out = "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/visuel/apercu-secours-v1.4.3-clavier-etire.svg"
open(out, "w", encoding="utf-8").write("\n".join(svg))
print("OK :", out)
