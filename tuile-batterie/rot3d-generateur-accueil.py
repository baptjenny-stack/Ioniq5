import struct, math, time
import numpy as np
from PIL import Image

# --- maillage COMPLET (pas de decimation) ---
d = open('extract/assets/flutter_assets/assets/cars/3d/ioniq5.evmesh', 'rb').read()
version, nv, nt, nsub = struct.unpack_from('<IIII', d, 4)
pos = []
for i in range(nv):
    x, y, z, w = struct.unpack_from('<4f', d, 20 + i * 24)
    pos.append((x, y, z))
off = 20 + nv * 24
tris = []
while off + 16 <= len(d):
    v0, v1, v2, m = struct.unpack_from('<4I', d, off)
    if v0 >= nv or v1 >= nv or v2 >= nv or m > 63:
        break
    tris.append((v0, v1, v2, m))
    off += 16
print(f'maillage complet: {len(pos)} vertices, {len(tris)} triangles')

bmn = [min(p[k] for p in pos) for k in range(3)]
bmx = [max(p[k] for p in pos) for k in range(3)]
ext = [bmx[k] - bmn[k] for k in range(3)]
ctr = [(bmn[k] + bmx[k]) / 2 for k in range(3)]
UP = ext.index(min(ext))
H1, H2 = [k for k in range(3) if k != UP]
e = max(ext)
pn = np.array([[(p[k] - ctr[k]) / e for k in range(3)] for p in pos])
print(f'ext {ext} -> up = axe {UP}')

GROUPE = {0: (185, 188, 194), 1: (35, 43, 47), 2: (26, 58, 92), 3: (43, 48, 53),
          4: (138, 143, 149), 5: (24, 30, 38), 7: (232, 234, 236), 8: (55, 71, 79),
          10: (249, 168, 37), 11: (17, 20, 24), 16: (85, 90, 96), 17: (17, 20, 24),
          18: (138, 143, 149), 19: (51, 56, 61), 20: (85, 90, 96), 21: (43, 48, 53),
          22: (102, 106, 112), 23: (43, 48, 53), 24: (119, 124, 130), 25: (61, 66, 72)}
LUM = np.array([0.32, -0.62, -0.72]); LUM = LUM / np.linalg.norm(LUM)

W, H = 520, 300
SS = 4
WR, HR = W * SS, H * SS
ANG = 2 * math.pi * 15 / 36          # meme angle que la trame 15 (3/4 avant)
ca, sa = math.cos(ANG), math.sin(ANG)
r1 = pn[:, H1] * ca - pn[:, H2] * sa
r2 = pn[:, H1] * sa + pn[:, H2] * ca
vv = pn[:, UP]
maxh1 = float(np.abs(r1).max()); maxv = float(np.abs(vv).max())
K = min((WR / 2 - 16 * SS) / maxh1, (HR / 2 - 14 * SS) / maxv)
SCR = np.empty((len(pn), 2))
SCR[:, 0] = WR / 2 + r1 * K
SCR[:, 1] = HR / 2 - vv * K
R3 = np.stack([r1, vv, r2], axis=1)
tA = np.array([t[0] for t in tris]); tB = np.array([t[1] for t in tris])
tC = np.array([t[2] for t in tris]); tM = [t[3] for t in tris]
A3, B3, C3 = R3[tA], R3[tB], R3[tC]
zp = (A3[:, 2] + B3[:, 2] + C3[:, 2]) / 3

def raster(idx, col_of, zbuf_mode):
    img = np.zeros((HR, WR, 4), np.uint8)
    zbuf = np.full((HR, WR), -np.inf, np.float32)
    for i in idx:
        a, b, c = tA[i], tB[i], tC[i]
        ax, ay = SCR[a, 0], SCR[a, 1]
        bx, by = SCR[b, 0], SCR[b, 1]
        cx, cy = SCR[c, 0], SCR[c, 1]
        x0 = max(0, int(min(ax, bx, cx))); x1 = min(WR - 1, int(max(ax, bx, cx)) + 1)
        y0 = max(0, int(min(ay, by, cy))); y1 = min(HR - 1, int(max(ay, by, cy)) + 1)
        if x1 <= x0 or y1 <= y0:
            continue
        dd = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(dd) < 1e-9:
            continue
        PXg, PYg = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        w0 = ((by - cy) * (PXg - cx) + (cx - bx) * (PYg - cy)) / dd
        w1 = ((cy - ay) * (PXg - cx) + (ax - cx) * (PYg - cy)) / dd
        w2 = 1.0 - w0 - w1
        ins = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not ins.any():
            continue
        col = col_of(i)
        sub = img[y0:y1 + 1, x0:x1 + 1]
        if zbuf_mode:
            zz = (w0 * R3[a, 2] + w1 * R3[b, 2] + w2 * R3[c, 2]).astype(np.float32)
            zsub = zbuf[y0:y1 + 1, x0:x1 + 1]
            upd = ins & (zz > zsub)
            if upd.any():
                sub[upd] = col
                zsub[upd] = zz[upd]
        else:
            # composite alpha (src-over) sur les pixels couverts
            al = col[3:4].astype(np.float32) / 255.0
            reg = sub[ins].astype(np.float32)
            sub[ins, :3] = (col[:3] * al + reg[:, :3] * (1 - al)).astype(np.uint8)
            sub[ins, 3] = 255
    return img

nrm = np.cross(B3 - A3, C3 - A3)
ln = np.linalg.norm(nrm, axis=1); ln[ln == 0] = 1.0
shade = np.maximum(0.22, np.abs(nrm @ LUM) / ln)
baseR = np.array([GROUPE.get(m, (150, 150, 150))[0] for m in tM], float)
baseG = np.array([GROUPE.get(m, (150, 150, 150))[1] for m in tM], float)
baseB = np.array([GROUPE.get(m, (150, 150, 150))[2] for m in tM], float)

t0 = time.time()
# --- style A : solide, palette tuile ---
colsA = np.empty((len(tA), 4), np.uint8)
colsA[:, 0] = np.minimum(255, baseR * shade).astype(np.uint8)
colsA[:, 1] = np.minimum(255, baseG * shade).astype(np.uint8)
colsA[:, 2] = np.minimum(255, baseB * shade).astype(np.uint8)
colsA[:, 3] = 255
imgA = raster(range(len(tA)), lambda i: colsA[i], True)
Image.fromarray(imgA).resize((W, H), Image.LANCZOS).save('candidat-A-solide.png')

# --- style B : translucide facon usine — coquille UNE couche (z-buffer),
# jantes opaques par-dessus, batterie dessinee en dernier (halo a travers) ---
imgB = np.zeros((HR, WR, 4), np.uint8)
zbufB = np.full((HR, WR), -np.inf, np.float32)

def pass_zbuf(img, zbuf, idx, colfn):
    for i in idx:
        a, b, c = tA[i], tB[i], tC[i]
        ax, ay = SCR[a, 0], SCR[a, 1]
        bx, by = SCR[b, 0], SCR[b, 1]
        cx, cy = SCR[c, 0], SCR[c, 1]
        x0 = max(0, int(min(ax, bx, cx))); x1 = min(WR - 1, int(max(ax, bx, cx)) + 1)
        y0 = max(0, int(min(ay, by, cy))); y1 = min(HR - 1, int(max(ay, by, cy)) + 1)
        if x1 <= x0 or y1 <= y0:
            continue
        dd = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(dd) < 1e-9:
            continue
        PXg, PYg = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        w0 = ((by - cy) * (PXg - cx) + (cx - bx) * (PYg - cy)) / dd
        w1 = ((cy - ay) * (PXg - cx) + (ax - cx) * (PYg - cy)) / dd
        w2 = 1.0 - w0 - w1
        ins = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not ins.any():
            continue
        zz = (w0 * R3[a, 2] + w1 * R3[b, 2] + w2 * R3[c, 2]).astype(np.float32)
        zsub = zbuf[y0:y1 + 1, x0:x1 + 1]
        upd = ins & (zz > zsub)
        if upd.any():
            img[y0:y1 + 1, x0:x1 + 1][upd] = colfn(i)
            zsub[upd] = zz[upd]

CY = (150, 200, 235)
sh_soft = 0.72 + 0.28 * shade
colsShell = np.empty((len(tA), 4), np.uint8)
colsShell[:, 0] = np.minimum(255, CY[0] * sh_soft).astype(np.uint8)
colsShell[:, 1] = np.minimum(255, CY[1] * sh_soft).astype(np.uint8)
colsShell[:, 2] = np.minimum(255, CY[2] * sh_soft).astype(np.uint8)
colsShell[:, 3] = 88
allidx = list(range(len(tA)))
pass_zbuf(imgB, zbufB, allidx, lambda i: colsShell[i])
# jantes (groupe 10) opaques ou elles sont la surface la plus proche
rimidx = [i for i in allidx if tM[i] == 10]
colsRim = np.empty((len(tA), 4), np.uint8)
colsRim[:, 0] = np.minimum(255, 235 * shade).astype(np.uint8)
colsRim[:, 1] = np.minimum(255, 165 * shade).astype(np.uint8)
colsRim[:, 2] = np.minimum(255, 45 * shade).astype(np.uint8)
colsRim[:, 3] = 240
if rimidx:
    pass_zbuf(imgB, zbufB, rimidx, lambda i: colsRim[i])
# batterie en dernier : slab au niveau du plancher (~0,42 m du sol),
# y normalise = (0.42 - 0.77) / 4.44 = -0.079 ; epaisseur 15 cm = 0.034
from PIL import ImageDraw
imB = Image.fromarray(imgB)
dr = ImageDraw.Draw(imB)
YT, TH, SX, SZ = -0.079, 0.034, 0.155, 0.34
corners = []
for sx in (-SX, SX):
    for sz in (-SZ, SZ):
        hx = sx * ca - sz * sa
        hz = sx * sa + sz * ca
        corners.append((WR / 2 + hx * K, HR / 2 - YT * K))
tops = [(p[0], p[1]) for p in corners]
bots = [(p[0], p[1] + TH * K) for p in corners]
slab_poly = [
    # longues laterales (visibles de profil)
    ([tops[0], tops[1], bots[1], bots[0]], (110, 232, 172, 235)),
    ([tops[2], tops[3], bots[3], bots[2]], (110, 232, 172, 235)),
    # petites faces avant/arriere (plus foncees)
    ([tops[0], tops[2], bots[2], bots[0]], (72, 190, 136, 235)),
    ([tops[1], tops[3], bots[3], bots[1]], (72, 190, 136, 235)),
]
for poly, col in slab_poly:
    dr.polygon(poly, fill=col)
imgB = np.asarray(imB).copy()
Image.fromarray(imgB).resize((W, H), Image.LANCZOS).save('candidat-B-translucide.png')
print(f'rendus en {time.time()-t0:.0f} s')

# --- mockups sur fond accueil sombre ---
for f, out in (('candidat-A-solide.png', 'mock-accueil-A.png'),
               ('candidat-B-translucide.png', 'mock-accueil-B.png')):
    im = Image.open(f)
    BG = (26, 32, 40)
    canvas = Image.new('RGB', (760, 340), BG)
    canvas.paste(im, ((760 - W) // 2, (340 - H) // 2), im)
    canvas.save(out)
print('mocks ecrits')
