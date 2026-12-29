#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Decodeur protobuf minimal pour le banc sensor 26 (v9).
Verifie la structure exacte du message SocCurve (cdpz) produit par le shim v3 :
  racine:  champ 26 wire 2 -> cdpz
  cdpz:    champ 1 wire 2  -> cdqu
  cdqu:    champ 1 varint (% mini bornes), champ 2 varint (% vise destination),
           champ 4 wire 2 repeated -> cdqt { 3: fixed32 raw %, 4: fixed32 shown % }
Contraintes Maps (decompile 26.44): 0 < raw < 100, 0 <= shown <= 100,
raw strictement croissant, shown non-decroissant. Champs 1/2 absents si 0.
"""
import struct, subprocess, sys, os

FAILS = []
def check(name, cond, detail=""):
    print(("PASS  " if cond else "FAIL  ") + name + ("  " + detail if detail else ""))
    if not cond:
        FAILS.append(name)

def rd_varint(b, i):
    v = 0; s = 0
    while True:
        x = b[i]; i += 1
        v |= (x & 0x7f) << s
        if not (x & 0x80):
            return v, i
        s += 7

def fields(b):
    """retourne [(field, wire, value_bytes_ou_int)]"""
    out = []; i = 0
    while i < len(b):
        key, i = rd_varint(b, i)
        f, w = key >> 3, key & 7
        if w == 0:
            v, i = rd_varint(b, i); out.append((f, w, v))
        elif w == 5:
            out.append((f, w, b[i:i+4])); i += 4
        elif w == 2:
            ln, i = rd_varint(b, i); out.append((f, w, b[i:i+ln])); i += ln
        else:
            raise ValueError("wire %d non gere" % w)
    return out

def decode(hexstr):
    raw = bytes.fromhex(hexstr)
    check("enveloppe transport 0x80 0x03 (idiome sensor 23)", raw[:2] == bytes([0x80, 0x03]),
          "octets=%s" % raw[:2].hex())
    raw = raw[2:]
    top = fields(raw)
    check("racine: un seul champ, tag 26 wire 2 (wrapper RAW_EV_TRIP_SETTINGS)", len(top) == 1 and top[0][0] == 26 and top[0][1] == 2,
          "tags=%s" % [(f, w) for f, w, _ in top])
    wrapf = fields(top[0][2])
    check("wrapper: un seul champ 1 wire 2 (cdpz)", len(wrapf) == 1 and wrapf[0][0] == 1 and wrapf[0][1] == 2)
    cdpz = wrapf[0][2]
    f1 = [x for x in fields(cdpz)]
    check("cdpz: un seul champ 1 wire 2 (cdqu)", len(f1) == 1 and f1[0][0] == 1 and f1[0][1] == 2)
    cdqu = f1[0][2]
    return cdqu

def check_cdqu(cdqu, charger, dest):
    fs = fields(cdqu)
    v1 = [v for f, w, v in fs if f == 1 and w == 0]
    v2 = [v for f, w, v in fs if f == 2 and w == 0]
    pts = [v for f, w, v in fs if f == 4 and w == 2]
    if charger > 0:
        check("cdqu champ 1 = %d" % charger, v1 == [charger], "lu=%s" % v1)
    else:
        check("cdqu champ 1 absent (0 = Maps garde ses reglages)", not v1)
    if dest > 0:
        check("cdqu champ 2 = %d" % dest, v2 == [dest], "lu=%s" % v2)
    else:
        check("cdqu champ 2 absent (0 = Maps garde ses reglages)", not v2)
    check("cdqu: 13 points (champ 4 wire 2)", len(pts) == 13, "lus=%d" % len(pts))
    raws = []; showns = []
    for p in pts:
        pf = fields(p)
        r = [struct.unpack("<f", v)[0] for f, w, v in pf if f == 3 and w == 5]
        s = [struct.unpack("<f", v)[0] for f, w, v in pf if f == 4 and w == 5]
        check("point: exactement raw(f3,fixed32)+shown(f4,fixed32)", len(r) == 1 and len(s) == 1, "raw=%s shown=%s" % (r, s))
        raws.append(r[0]); showns.append(s[0])
    check("raw strictement croissant, tous 0<raw<100",
          all(raws[i] < raws[i+1] for i in range(len(raws)-1)) and all(0 < r < 100 for r in raws),
          "raws=%s" % raws)
    check("shown non-decroissant, tous 0<=shown<=100",
          all(showns[i] <= showns[i+1] for i in range(len(showns)-1)) and all(0 <= s <= 100 for s in showns))
    check("ancre E-GMP: shown(raw=1) ~ 3.277", abs(showns[0] - 3.277) < 0.01, "%.3f" % showns[0])
    check("shown(raw=99) ~ 99.023", abs(showns[-1] - 99.023) < 0.01, "%.3f" % showns[-1])
    # la ligne passe par le SOC affiche courant: shown(raw=soc) ~ soc
    return raws, showns

BANC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "banc_soccurve.exe")
if not os.path.exists(BANC):
    BANC = BANC[:-4]

def run(charger, dest):
    r = subprocess.run([BANC, str(charger), str(dest)], capture_output=True, text=True)
    return r.stdout.strip()

print("== Cas 1: arrival 20 60 (les deux curseurs regles)")
cdqu = decode(run(20, 60))
check_cdqu(cdqu, 20, 60)

print("== Cas 2: arrival 0 0 (defaut: Maps garde ses reglages)")
cdqu = decode(run(0, 0))
check_cdqu(cdqu, 0, 0)

print("== Cas 3: arrival 15 0 (seulement bornes)")
cdqu = decode(run(15, 0))
check_cdqu(cdqu, 15, 0)

print()
if FAILS:
    print("ECHEC: %d check(s) en echec" % len(FAILS)); sys.exit(1)
print("TOUT OK")
