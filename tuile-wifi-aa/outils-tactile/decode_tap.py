"""Decode evdev dump (24-byte input_event, x86_64 LE) from /dev/input/event1."""
import struct, sys

EV_SYN, EV_KEY, EV_ABS = 0x00, 0x01, 0x03
NAMES = {
    (0x03, 47): "ABS_MT_SLOT", (0x03, 57): "ABS_MT_TRACKING_ID",
    (0x03, 53): "ABS_MT_POSITION_X", (0x03, 54): "ABS_MT_POSITION_Y",
    (0x03, 58): "ABS_MT_PRESSURE", (0x03, 48): "ABS_MT_TOUCH_MAJOR",
    (0x03, 50): "ABS_MT_WIDTH_MAJOR", (0x01, 330): "BTN_TOUCH",
    (0x00, 0): "SYN_REPORT", (0x00, 1): "SYN_CONFIG", (0x00, 2): "SYN_MT_REPORT",
}

path = sys.argv[1] if len(sys.argv) > 1 else "tapdump2.bin"
data = open(path, "rb").read()
n = len(data) // 24
print(f"{n} events ({len(data)} octets)")

slot = -1
contacts = []          # one entry per tracking id: list of (x,y)
cur = None
xs, ys = [], []

for i in range(n):
    tv_sec, tv_usec, etype, code, value = struct.unpack_from("<QQhhi", data, i * 24)
    label = NAMES.get((etype, code), f"type={etype} code={code}")
    if (etype, code) == (0x03, 47):
        slot = value
    if (etype, code) == (0x03, 57):
        if cur is not None:
            contacts.append(cur)
        if value == -1:
            cur = None
        else:
            cur = {"slot": slot, "id": value, "pts": []}
    elif (etype, code) == (0x03, 53):
        xs.append(value)
        if cur is not None:
            cur["pts"].append([value, cur["pts"][-1][1] if cur["pts"] else None])
    elif (etype, code) == (0x03, 54):
        ys.append(value)
        if cur is not None:
            cur["pts"][-1][1] = value
    if cur is not None and (etype, code) in ((0x01, 330),):
        pass  # BTN_TOUCH handled implicitly via tracking id

if cur is not None:
    contacts.append(cur)

print("\n-- Contacts (tracking id) --")
for c in contacts:
    pts = c["pts"]
    x0, y0 = pts[0]
    x1, y1 = pts[-1]
    print(f"slot={c['slot']} id={c['id']} npts={len(pts)} debut=({x0},{y0}) fin=({x1},{y1})")

if xs:
    print(f"\nX min={min(xs)} max={max(xs)}  Y min={min(ys)} max={max(ys)}")

print("\n-- Sequence brute (compactee) --")
for i in range(n):
    tv_sec, tv_usec, etype, code, value = struct.unpack_from("<QQhhi", data, i * 24)
    label = NAMES.get((etype, code), f"type={etype} code={code}")
    if (etype, code) == (0x00, 0):
        print(f"[{i:3d}] SYN_REPORT")
    elif (etype, code) == (0x03, 57) and value == -1:
        print(f"[{i:3d}] {label} = -1 (release)")
    else:
        print(f"[{i:3d}] {label} = {value}")
