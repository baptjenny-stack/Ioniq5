# -*- coding: utf-8 -*-
# Verificateur d'equilibre de delimiteurs pour QML : scanner a etats
# (gere /* */, //, "…", '…' et les echappements \\ sans faux positifs)
import sys

src = open(sys.argv[1], encoding='utf-8').read()
i, n = 0, len(src)
pile = []
ligne = 1
errs = []
while i < n:
    ch = src[i]
    if ch == '\n':
        ligne += 1
        i += 1
        continue
    if ch == '/' and i + 1 < n and src[i+1] == '*':
        j = src.find('*/', i + 2)
        seg = src[i:j+2 if j >= 0 else n]
        ligne += seg.count('\n')
        i = (j + 2) if j >= 0 else n
        continue
    if ch == '/' and i + 1 < n and src[i+1] == '/':
        j = src.find('\n', i)
        i = j if j >= 0 else n
        continue
    if ch in '"\'':
        q = ch
        i += 1
        while i < n:
            if src[i] == '\\':
                i += 2
                continue
            if src[i] == q:
                i += 1
                break
            if src[i] == '\n':
                ligne += 1
            i += 1
        continue
    if ch in '{([':
        pile.append((ch, ligne))
    elif ch in '})]':
        attendu = {'}': '{', ')': '(', ']': '['}[ch]
        if not pile:
            errs.append('fermant %s sans ouvrant, ligne %d' % (ch, ligne))
        else:
            o, lo = pile.pop()
            if o != attendu:
                errs.append('mismatch %s (ligne %d) vs %s (ligne %d)' % (ch, ligne, o, lo))
    i += 1
if pile:
    errs.append('non fermes: ' + ', '.join('%s (ligne %d)' % (c, l) for c, l in pile[-5:]))
if errs:
    for e in errs:
        print('ERREUR:', e)
else:
    print('EQUILIBRE OK (%d lignes)' % (src.count('\n') + 1))
