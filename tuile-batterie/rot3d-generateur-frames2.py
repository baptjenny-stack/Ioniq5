import struct, math, zlib, time
import numpy as np
from PIL import Image

# --- charge le maillage ---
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

# --- decimation par clustering de vertices ---
mn = [min(p[k] for p in pos) for k in range(3)]
pas = 0.035
cmap, npos = {}, []
def vidx(p):
    c = tuple(int((p[k] - mn[k]) / pas) for k in range(3))
    if c not in cmap:
        cmap[c] = len(npos)
        npos.append(p)
    return cmap[c]
ntris = []
for v0, v1, v2, m in tris:
    a, b, c = vidx(pos[v0]), vidx(pos[v1]), vidx(pos[v2])
    if a != b and b != c and a != c:
        ntris.append((a, b, c, m))
utilises = sorted({i for t in ntris for i in t[:3]})
renum = {i: k for k, i in enumerate(utilises)}
ntris = [(renum[a], renum[b], renum[c], m) for a, b, c, m in ntris]
p2 = [npos[i] for i in utilises]
print(f'decime: {len(p2)} vertices, {len(ntris)} triangles')

# --- normalisation : centre + echelle commune ---
bmn = [min(p[k] for p in p2) for k in range(3)]
bmx = [max(p[k] for p in p2) for k in range(3)]
ext = [bmx[k] - bmn[k] for k in range(3)]
ctr = [(bmn[k] + bmx[k]) / 2 for k in range(3)]
e = max(ext)
UP = ext.index(min(ext))          # l'axe le plus court = la hauteur
H1, H2 = [k for k in range(3) if k != UP]
pn = np.array([[ (p[k] - ctr[k]) / e for k in range(3)] for p in p2])
print(f'bbox ext {ext} -> up = axe {UP}')

GROUPE = {0: (185, 188, 194), 1: (35, 43, 47), 2: (26, 58, 92), 3: (43, 48, 53),
          4: (138, 143, 149), 5: (24, 30, 38), 7: (232, 234, 236), 8: (55, 71, 79),
          10: (249, 168, 37), 11: (17, 20, 24), 16: (85, 90, 96), 17: (17, 20, 24),
          18: (138, 143, 149), 19: (51, 56, 61), 20: (85, 90, 96), 21: (43, 48, 53),
          22: (102, 106, 112), 23: (43, 48, 53), 24: (119, 124, 130), 25: (61, 66, 72)}
LUM = np.array([0.32, -0.62, -0.72]); LUM = LUM / np.linalg.norm(LUM)
FR, W, H = 36, 260, 190
SS = 2                              # supersampling
WR, HR = W * SS, H * SS

tA = np.array([t[0] for t in ntris]); tB = np.array([t[1] for t in ntris])
tC = np.array([t[2] for t in ntris]); tM = [t[3] for t in ntris]
baseR = np.array([GROUPE.get(m, (150, 150, 150))[0] for m in tM], float)
baseG = np.array([GROUPE.get(m, (150, 150, 150))[1] for m in tM], float)
baseB = np.array([GROUPE.get(m, (150, 150, 150))[2] for m in tM], float)

# --- fit global : K constant pour les 36 trames ---
maxh1 = maxv = 0.0
for k in range(FR):
    ang = 2 * math.pi * k / FR
    ca, sa = math.cos(ang), math.sin(ang)
    r1 = pn[:, H1] * ca - pn[:, H2] * sa
    maxh1 = max(maxh1, float(np.abs(r1).max()))
    maxv = max(maxv, float(np.abs(pn[:, UP]).max()))
K = min((WR / 2 - 12 * SS) / maxh1, (HR / 2 - 10 * SS) / maxv)
print(f'fit: maxh1={maxh1:.3f} maxv={maxv:.3f} K={K:.1f}')

t0 = time.time()
frames = []
for k in range(FR):
    ang = 2 * math.pi * k / FR
    ca, sa = math.cos(ang), math.sin(ang)
    r1 = pn[:, H1] * ca - pn[:, H2] * sa
    r2 = pn[:, H1] * sa + pn[:, H2] * ca
    vv = pn[:, UP]
    SCR = np.empty((len(pn), 2))
    SCR[:, 0] = WR / 2 + r1 * K
    SCR[:, 1] = HR / 2 - vv * K
    R3 = np.stack([r1, vv, r2], axis=1)
    A3, B3, C3 = R3[tA], R3[tB], R3[tC]
    nrm = np.cross(B3 - A3, C3 - A3)
    ln = np.linalg.norm(nrm, axis=1); ln[ln == 0] = 1.0
    shade = np.maximum(0.22, np.abs(nrm @ LUM) / ln)
    cols = np.empty((len(tA), 4), np.uint8)
    cols[:, 0] = np.minimum(255, baseR * shade).astype(np.uint8)
    cols[:, 1] = np.minimum(255, baseG * shade).astype(np.uint8)
    cols[:, 2] = np.minimum(255, baseB * shade).astype(np.uint8)
    cols[:, 3] = 255
    img = np.zeros((HR, WR, 4), np.uint8)
    zbuf = np.full((HR, WR), -np.inf, np.float32)
    scrx = SCR[:, 0]; scry = SCR[:, 1]; rz = R3[:, 2]
    for i in range(len(tA)):
        ax = scrx[tA[i]]; ay = scry[tA[i]]; za = rz[tA[i]]
        bx = scrx[tB[i]]; by = scry[tB[i]]; zb = rz[tB[i]]
        cx = scrx[tC[i]]; cy = scry[tC[i]]; zc = rz[tC[i]]
        x0 = max(0, int(min(ax, bx, cx))); x1 = min(WR - 1, int(max(ax, bx, cx)) + 1)
        y0 = max(0, int(min(ay, by, cy))); y1 = min(HR - 1, int(max(ay, by, cy)) + 1)
        if x1 <= x0 or y1 <= y0:
            continue
        dd = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(dd) < 1e-9:
            continue
        PX, PY = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        w0 = ((by - cy) * (PX - cx) + (cx - bx) * (PY - cy)) / dd
        w1 = ((cy - ay) * (PX - cx) + (ax - cx) * (PY - cy)) / dd
        w2 = 1.0 - w0 - w1
        ins = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not ins.any():
            continue
        zz = (w0 * za + w1 * zb + w2 * zc).astype(np.float32)
        sub = zbuf[y0:y1 + 1, x0:x1 + 1]
        upd = ins & (zz > sub)
        if not upd.any():
            continue
        img[y0:y1 + 1, x0:x1 + 1][upd] = cols[i]
        sub[upd] = zz[upd]
    im = Image.fromarray(img).resize((W, H), Image.LANCZOS)
    frames.append(np.asarray(im).tobytes())
    assert len(frames[-1]) == W * H * 4, f'trame {k}: {len(frames[-1])}'
dt = time.time() - t0
print(f'36 trames (z-buffer x{SS}) en {dt:.0f} s')

# --- recadrage vertical : la voiture n'occupe qu'une bande centrale ---
arr = np.frombuffer(b''.join(frames), dtype=np.uint8).reshape(FR, H, W, 4)
alpha = arr[:, :, :, 3].reshape(FR * H, W)
nz = np.where(alpha.any(axis=1))[0]
r0 = max(0, int(nz.min() % H) - 6)
r1 = min(H - 1, int(nz.max() % H) + 6)
Hc = r1 - r0 + 1
print(f'recadrage: lignes {r0}..{r1} (hauteur {Hc})')
frames = [f[r0 * W * 4:(r1 + 1) * W * 4] for f in frames]
H = Hc

# --- bande horizontale : 36 trames cote a cote ---
SW, SH = W * FR, H
rows = []
for yy in range(SH):
    rows.append(b''.join(frames[k][yy * W * 4:(yy + 1) * W * 4] for k in range(FR)))

def chunk(tag, data):
    c = tag + data
    return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c))

ihdr = struct.pack('>IIBBBBB', SW, SH, 8, 6, 0, 0, 0)
scan = b''.join(b'\x00' + r for r in rows)
assert len(scan) == SH * (1 + SW * 4), f'scan {len(scan)} != {SH * (1 + SW * 4)}'
with open('rotation-ioniq5.png', 'wb') as f:
    f.write(b'\x89PNG\r\n\x1a\n')
    f.write(chunk(b'IHDR', ihdr))
    f.write(chunk(b'IDAT', zlib.compress(scan, 6)))
    f.write(chunk(b'IEND', b''))
import os
print('bande:', os.path.getsize('rotation-ioniq5.png'), 'octets,', SW, 'x', SH)
