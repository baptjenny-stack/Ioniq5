import re

QML = "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/qml/WifiPage.qml"
src = open(QML, encoding="utf-8").read()

anchor = src.find("readonly property var kbRows:")
needle = '"' + "'" + '"' + ']]'
endmark = src.find(needle, anchor)
block = src[anchor:endmark + 6]
rows = re.findall(r"\[((?:\s*\"(?:[^\"\\]|\\.)*\"\s*,?)+)\]", block)

def keys(rowtext):
    out = []
    for k in re.findall(r"\"((?:[^\"\\]|\\.)*)\"", rowtext):
        out.append(k.replace('\\"', '"').replace("\\\\", "\\"))
    return out

layers = [keys(r) for r in rows]
sym2 = layers[0:2]
sym1 = layers[2:5]
letters = layers[5:10]

LABELS = {"BKSP": "\u2190", "SHIFT": "Maj", "SPACE": "espace",
          "SYM": "?123", "abc": "abc", "MORE": "=\\<"}
SPECIAL = {"SHIFT", "BKSP", "SYM", "abc", "MORE"}

def kw(k):
    if k == "SPACE": return 300
    if k in SPECIAL: return 86
    return 64

def label(k):
    return LABELS.get(k, k)

KH, SP, W = 46, 8, 764
X0, Y0 = 24, 64

def esc(s):
    return (s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
             .replace('"', "&quot;"))

svg = []
svg.append('<svg xmlns="http://www.w3.org/2000/svg" width="812" height="700" '
           'font-family="Segoe UI, sans-serif">')
svg.append('<rect width="812" height="700" fill="#FFFFFF"/>')
svg.append('<text x="24" y="30" font-size="20" fill="#333C44" font-weight="600">'
           'Clavier Secours/Connexion \u2014 3 couches (v1.4)</text>')

titles = [("Couche lettres (d\u00e9faut)", letters, "#5A6169"),
          ("Couche ?123  (touche ?123)", sym1, "#5A6169"),
          ("Couche =\\<  (NOUVELLE touche =\\<)", sym2, "#00A9CE")]

y = Y0 - 30
for title, rows_, color in titles:
    svg.append('<text x="24" y="%d" font-size="15" fill="%s" font-weight="600">%s</text>'
               % (y + 14, color, esc(title)))
    y += 26
    for row in rows_:
        x = X0
        for k in row:
            w = kw(k)
            fill = "#F2F5F7" if k not in SPECIAL and k != "SPACE" else "#E3EAF0"
            border = "#00A9CE" if k == "MORE" else "#C3CCD3"
            sw = 2 if k == "MORE" else 1
            svg.append('<rect x="%d" y="%d" width="%d" height="%d" rx="8" '
                       'fill="%s" stroke="%s" stroke-width="%d"/>'
                       % (x, y, w, KH, fill, border, sw))
            t = label(k)
            fs = 17 if k not in SPECIAL and k != "SPACE" else 15
            svg.append('<text x="%d" y="%d" font-size="%d" fill="#333C44" '
                       'text-anchor="middle">%s</text>'
                       % (x + w // 2, y + 30, fs, esc(t)))
            x += w + SP
        y += KH + SP
    y += 18

svg.append('<text x="24" y="%d" font-size="12" fill="#8A9199">'
           'Nouveau : la touche =\\< bascule entre ?123 et la couche =\\< ('
           '\\ | &lt; &gt; &quot; [ ] { } et backtick). abc revient aux lettres. '
           'Seul caract\u00e8re ASCII encore absent : ^.</text>' % (y + 6))
svg.append("</svg>")

out = "/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/visuel/apercu-clavier-3couches-v1.4.svg"
open(out, "w", encoding="utf-8").write("\n".join(svg))
print("SVG ecrit:", out)
