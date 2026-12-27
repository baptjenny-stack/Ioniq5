# -*- coding: utf-8 -*-
# Mockup v7 : box cliente avec PRIORITE NAVIGATION (compacte) + trait + AU DEMARRAGE
from PIL import Image, ImageDraw, ImageFont

S = 2  # supersampling
W, H = 940 * S, 700 * S
img = Image.new("RGB", (W, H), "#F1F2F4")
d = ImageDraw.Draw(img)

F = "C:/Windows/Fonts/segoeui.ttf"
FB = "C:/Windows/Fonts/segoeuib.ttf"
def font(sz, bold=False):
    return ImageFont.truetype(FB if bold else F, sz * S)

# palette (mode jour, depuis le QML deploye)
cAccent = "#00A9CE"; cInk = "#333C44"; cSub = "#6F7880"; cLabel = "#8A9199"
cCard = "#FBFCFD"; cCardBorder = "#DCDCDC"; cSep = "#E7EAEE"
cChipBg = "#EEF1F4"; cChipBorder = "#D5DAE0"; cChipSel = "#D9F2F8"

CW, CH = 900, 294  # carte

def rrect(x, y, w, h, r, fill, outline=None, ow=1):
    d.rounded_rectangle([x * S, y * S, (x + w) * S, (y + h) * S], radius=r * S,
                        fill=fill, outline=outline, width=max(1, int(ow * S)))

def txt(x, y, s, sz, color, bold=False):
    d.text((x * S, y * S), s, font=font(sz, bold), fill=color)

def card_top(ox, oy):
    rrect(ox, oy, CW, CH, 12, cCard, cCardBorder, 1)
    txt(ox + 32, oy + 10, "Client", 20, cAccent, True)
    t1 = "Client"
    w1 = d.textlength(t1, font=font(20, True)) / S
    txt(ox + 32 + w1 + 8, oy + 10, "\u00b7  HUAWEI_B628_E6BB", 20, cInk, True)
    txt(ox + 32, oy + 42, "IP 192.168.1.228  \u00b7  2412  \u00b7  signal -73 dBm", 12, cSub)
    # GHz chips
    for gx, gt in ((32, "2.4 GHz  \u00b7  HUAWEI_B628_E6BB"), (332, "5 GHz  \u00b7  HUAWEI_B628_E6BB-5G")):
        rrect(ox + gx, oy + 64, 290, 30, 8, cChipBg, cChipBorder, 1)
        txt(ox + gx + 12, oy + 71, gt, 13, cInk)
    # boutons
    rrect(ox + 32, oy + 120, 130, 48, 10, cChipBg, cChipBorder, 1); txt(ox + 70, oy + 136, "\u2192 5 GHz", 15, cInk)
    rrect(ox + 174, oy + 120, 150, 48, 10, cChipBg, cChipBorder, 1); txt(ox + 204, oy + 136, "D\u00e9connecter", 15, cInk)
    rrect(ox + 336, oy + 120, 110, 48, 10, cAccent); txt(ox + 370, oy + 136, "IOT", 15, "#FFFFFF", True)

def navprio(ox, oy, chip_h, y_title):
    txt(ox + 32, oy + y_title, "PRIORIT\u00c9 NAVIGATION", 14, cLabel, True)
    txt(ox + 230, oy + y_title, "actif  \u00b7  guide : personne", 14, cAccent)
    chips = [("Usine", "le dernier d\u00e9marr\u00e9 gagne", False),
             ("AA", "le GPS voiture s'efface", True),
             ("Les deux", "personne ne coupe", False),
             ("Voiture", "nav t\u00e9l\u00e9phone refus\u00e9e", False)]
    x = 32
    for t, dd, sel in chips:
        rrect(ox + x, oy + y_title + 18, 204, chip_h, 12,
              cChipSel if sel else cChipBg, cAccent if sel else cChipBorder, 1)
        txt(ox + x + 14, oy + y_title + 18 + 8, t, 18, cInk, True)
        txt(ox + x + 14, oy + y_title + 18 + 32, dd, 11, cSub)
        x += 204 + 10

def bootmode(oy_sep, oy_row, ox, oy):
    d.line([(ox + 32) * S, (oy + oy_sep) * S, (ox + CW - 32) * S, (oy + oy_sep) * S], fill="#C9CDD2", width=2 * S)
    txt(ox + 32, oy + oy_row + 12, "AU D\u00c9MARRAGE", 12, cLabel, True)
    # pills Client / AP
    rrect(ox + 150, oy + oy_row, 110, 38, 8, cChipSel, cAccent, 1)
    txt(ox + 150 + 28, oy + oy_row + 10, "Client", 15, cInk, True)
    rrect(ox + 268, oy + oy_row, 80, 38, 8, cChipBg, cChipBorder, 1)
    txt(ox + 268 + 26, oy + oy_row + 10, "AP", 15, cInk, True)
    txt(ox + 360, oy + oy_row + 12, "\u00b7  client au prochain d\u00e9marrage", 12, cSub)

# --- carte 1 : aujourd'hui ---
cap = "AUJOURD'HUI (d\u00e9ploy\u00e9 \u00e0 bord)"
d.text((20 * S, 8 * S), cap, font=font(16, True), fill="#4A5560")
card_top(20, 24 + 0)
navprio(20, 24, 64, 186)  # y_title 186, chips h64 -> bas de chips 268

# --- carte 2 : v7 ---
oy2 = 24 + CH + 56
cap2 = "v7 PROPOS\u00c9 (m\u00eame box, compact\u00e9 + trait + AU D\u00c9MARRAGE)"
d.text((20 * S, (oy2 - 28) * S), cap2, font=font(16, True), fill="#4A5560")
card_top(20, oy2)
navprio(20, oy2, 54, 176)                 # compacte : bas de chips = 176+18+54 = 248
bootmode(252, 256, 20, oy2)               # sep y252, rangee y256 h38 -> bas 294

img = img.resize((W // S, H // S), Image.LANCZOS)
img.save(r"C:\Users\kme88\.vibe\scratch\1a832fad-8b6e-4a41-a054-75c66aa33bbc\car-wifi\navprio\visuel-v7-box-demarrage.png")
print("OK")
