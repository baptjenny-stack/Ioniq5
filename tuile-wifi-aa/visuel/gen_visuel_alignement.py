import re

W, H = 1000, 720
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" '
       'font-family="Segoe UI, sans-serif">' % (W, H)]
svg.append('<rect width="%d" height="%d" fill="#F5F7F9"/>' % (W, H))

# echelle : 1 px QML = 0.9 px visuel, offset 12
S, OX, OY = 0.9, 12, 14
def R(x, y, w, h, fill, stroke, label="", fs=13, tc="#333C44", dash=""):
    svg.append('<rect x="%.0f" y="%.0f" width="%.0f" height="%.0f" rx="6" '
               'fill="%s" stroke="%s" stroke-width="1.5" %s/>'
               % (OX + x * S, OY + y * S, w * S, h * S, fill, stroke, dash))
    if label:
        svg.append('<text x="%.0f" y="%.0f" font-size="%d" fill="%s" '
                   'text-anchor="middle">%s</text>'
                   % (OX + (x + w / 2) * S, OY + (y + h / 2) * S + fs * 0.35,
                      fs, tc, label))

def line_y(y, color, label):
    svg.append('<line x1="%d" y1="%.0f" x2="%d" y2="%.0f" stroke="%s" '
               'stroke-dasharray="6 4" stroke-width="1.2"/>'
               % (W - 150, OY + y * S, W - 10, OY + y * S, color))
    svg.append('<text x="%d" y="%.0f" font-size="11" fill="%s">%s</text>'
               % (W - 148, OY + y * S - 3, color, label))

# limite visible
svg.append('<rect x="%d" y="%.0f" width="%d" height="%d" fill="#FFFFFF" '
           'opacity="0.55"/>' % (OX, OY + 614 * S, W - 2 * OX - 150, (720 - 614) * S))
line_y(614, "#C4443C", "limite visible (~614, prouvée v1.2)")

# colonne gauche
R(0, 166, 1120, 110, "#1C242C", "#3A4550", "Console (110 px, suit la queue)", 12, "#C9D4DC")
R(0, 284, 560, 44, "#FFFFFF", "#B8C2CA", "> champ de commande", 12)
R(568, 284, 100, 44, "#EAF6FB", "#00A9CE", "Historique", 12)
R(676, 284, 180, 44, "#00A9CE", "#0086A3", "Exécuter / STOP", 12, "#FFFFFF")
R(864, 284, 160, 44, "#FFFFFF", "#B8C2CA", "Effacer", 12)
# clavier 5 rangees 40px / 6
rows = [["1","2","3","4","5","6","7","8","9","0"],
        ["a","z","e","r","t","y","u","i","o","p"],
        ["q","s","d","f","g","h","j","k","l","m"],
        ["Maj","w","x","c","v","b","n",",","\u2190"],
        ["?123",".","espace","'"]]
y = 336
for row in rows:
    x = 0
    for k in row:
        w = 300 if k == "espace" else (86 if k in ("Maj","\u2190","?123") else 64)
        fill = "#E3EAF0" if k in ("Maj","\u2190","?123") else "#FFFFFF"
        R(x, y, w, 40, fill, "#B8C2CA", k, 12)
        x += w + 6
    y += 46
line_y(560, "#888888", "fin clavier 560")
# barre reconnexion
R(720, 566, 790, 40, "#FFFFFF", "#B8C2CA", "Reconnexion — Client : HUAWEI_B628_E6BB · 192.168.1.228   AP : Ioniq5Kme · inactif   ssh -p 2222", 10)
line_y(606, "#2E7D32", "bas Secours 606")

# colonne droite
R(1140, 166, 380, 104, "#FFFFFF", "#B8C2CA", "Carte Secours (écouteur · backups · verdict)", 11)
R(1140, 278, 380, 324, "#FFFFFF", "#B8C2CA", "", 11)
svg.append('<text x="%.0f" y="%.0f" font-size="12" fill="#5A6169">Préréglages (16 boutons, 2 col. — boutons 32 px)</text>'
           % (OX + 1152, OY + 296 * S))
for i in range(16):
    px = 1148 if i % 2 == 0 else 1336
    py = 306 + (i // 2) * 36
    col = "#00A9CE" if i < 11 else ("#DE8F2E" if i < 15 else "#C4443C")
    R(px - 1140, 278 + (py - 306) + 8, 180, 32, "#F2F5F7", col,
      ["Wi-Fi reset","Wi-Fi ON","Wi-Fi OFF","AP ON","AP OFF","SSH relance",
       "Client HUAWEI","État réseau","Ping test","Logs secours","Snapshot cfg",
       "Restaurer snap","AP → défaut","Unités → origine","Hotfix iptables",
       "Reboot UI"][i], 9)
line_y(602, "#2E7D32", "bas préréglages 602")

svg.append('<text x="%d" y="%d" font-size="12" fill="#333C44" font-weight="600">'
           'Onglet Secours v1.4.1 — tout le contenu sous la limite visible</text>' % (OX, 12))
svg.append("</svg>")
open("/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/visuel/apercu-secours-v1.4.1-alignement.svg",
     "w", encoding="utf-8").write("\n".join(svg))
print("SVG ecrit")
