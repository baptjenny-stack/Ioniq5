import re

src = open("/mnt/c/Users/kme88/Ioniq5/tuile-wifi-aa/qml/WifiPage.qml", encoding="utf-8").read()
lines = src.splitlines()
starts = [(i + 1, int(re.search(r"currentTab === (\d)", l).group(1)))
          for i, l in enumerate(lines) if re.search(r"currentTab === \d", l)]
bounds = [s[0] for s in starts] + [len(lines)]
names = {0: "WiFi", 1: "Réseaux", 2: "Ping", 3: "SSH", 4: "Log", 5: "Secours"}
for k in range(len(starts)):
    ln, tab = starts[k]
    lo, hi = ln, bounds[k + 1]
    bottom, who = 0, ""
    for i in range(lo, hi):
        m1 = re.search(r"\by:\s*(\d+)", lines[i])
        if not m1:
            continue
        y = int(m1.group(1))
        h = 0
        mm = re.search(r"\bheight:\s*(\d+)", lines[i])
        if not mm:
            for j in range(i, min(i + 4, hi)):
                mm = re.search(r"\bheight:\s*(\d+)", lines[j])
                if mm:
                    break
        if mm:
            h = int(mm.group(1))
        if y + h > bottom:
            bottom, who = y + h, "ligne %d (y=%d h=%d)" % (i + 1, y, h)
    print("onglet %-8s : bas le plus bas = %4d  [%s]" % (names[tab], bottom, who))
