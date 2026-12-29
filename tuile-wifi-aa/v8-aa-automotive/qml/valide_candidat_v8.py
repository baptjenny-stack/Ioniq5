# Validateur scratch (PC) du candidat WifiPage v8 (AA automotive) : tokenizer,
# equilibres, forme structurelle vs original voiture, refs root.* des blocs EV.
import re, sys
BS = chr(92)
ORIG = sys.argv[1] if len(sys.argv) > 1 else 'car-wifi/WifiPage.voiture-v146-20261229.qml'
CAND = sys.argv[2] if len(sys.argv) > 2 else 'car-wifi/WifiPage.candidat-v8.qml'

def tokenize(path):
    src = open(path, encoding='utf-8').read()
    out, strings = [], []
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == '/' and i + 1 < n and src[i+1] == '/':
            j = src.find('\n', i); i = n if j < 0 else j
        elif c == '/' and i + 1 < n and src[i+1] == '*':
            j = src.find('*/', i + 2); i = n if j < 0 else j + 2
        elif c in '"\'':
            q = c; j = i + 1; buf = []
            while j < n:
                if src[j] == BS and j + 1 < n:
                    buf.append(src[j:j+2]); j += 2; continue
                if src[j] == q: break
                buf.append(src[j]); j += 1
            strings.append(''.join(buf)); out.append('""'); i = j + 1
        else:
            out.append(c); i += 1
    return ''.join(out), strings

def delims(code):
    stack, pairs, bad = [], {'}': '{', ')': '(', ']': '['}, None
    for ch in code:
        if ch in '{([': stack.append(ch)
        elif ch in '})]':
            if not stack or stack[-1] != pairs[ch]:
                return False, 'desequilibre: ' + ch
            stack.pop()
    return not stack, ('ok' if not stack else 'pile: ' + str(stack))

oc, _ = tokenize(ORIG); cc, cstrings = tokenize(CAND)
fails = 0

print('== 1. Equilibre delimiteurs ==')
for name, code in (('original', oc), ('candidat ', cc)):
    ok, msg = delims(code)
    d = (code.count('{') - code.count('}'), code.count('(') - code.count(')'), code.count('[') - code.count(']'))
    print(f'  {name} : {"OK" if ok else "ECHEC"} ({msg}) | deltas {d}')
    if not ok: fails += 1

print('== 2. Forme structurelle : ajouts/suppressions auto-equilibres ==')
import difflib
ol = open(ORIG, encoding='utf-8').readlines()
cl = open(CAND, encoding='utf-8').readlines()
d = list(difflib.unified_diff(ol, cl, lineterm=''))
adds = [l[1:] for l in d if l.startswith('+') and not l.startswith('+++')]
dels = [l[1:] for l in d if l.startswith('-') and not l.startswith('---')]
BS2 = chr(92)

def net_nostro(txt):
    # net accolades hors chaines et hors commentaires de ligne
    net = 0
    i, n = 0, len(txt)
    while i < n:
        c = txt[i]
        if c == '/' and i + 1 < n and txt[i+1] == '/':
            j = txt.find(chr(10), i); i = n if j < 0 else j + 1
        elif c in ('"', "'"):
            q = c; i += 1
            while i < n and txt[i] != q:
                i += 2 if txt[i] == BS2 else 1
            i += 1
        else:
            if c == '{': net += 1
            elif c == '}': net -= 1
            i += 1
    return net

na, nd = net_nostro(''.join(adds)), net_nostro(''.join(dels))
so = [c for c in oc if c in '{}']; sc = [c for c in cc if c in '{}']
print('  ajoutees %d lignes (net %+d), supprimees %d lignes (net %+d)'
      % (len(adds), na, len(dels), nd))
print('  accolades fichier: original %d -> candidat %d (delta %+d)'
      % (len(so), len(sc), len(sc) - len(so)))
print('  (informatif — qmllint fait foi pour la syntaxe)')

print('== 3. Refs root.* des blocs EV -> toutes definies ? ==')
lines = open(CAND, encoding='utf-8').read().split('\n')
idxs = [n for n, l in enumerate(lines)
        if ('postEv' in l or 'refreshEv' in l or 'evButton' in l or 'evDot' in l
            or 'AA auto' in l or 'evFlashTimer' in l or 'evBusyTimer' in l
            or 'evOn' in l or 'evDisabled' in l)]
lo, hi = min(idxs), max(idxs) + 1
block = '\n'.join(lines[lo:hi])
refs = sorted(set(re.findall(r'root\.([A-Za-z_][A-Za-z0-9_]*)', block)))
allc = '\n'.join(lines)
QML_BUILTIN = ('visible', 'enabled', 'width', 'height',
               'x', 'y', 'parent', 'z')
missing = [r for r in refs
           if r not in QML_BUILTIN
           and not re.search(r'(property|function|readonly property)\s+\S+\s+' + r + r'\b', allc)
           and not re.search(r'function\s+' + r + r'\b', allc)]
print('  refs:', ', '.join(refs))
print('  non definies:', missing if missing else 'aucune')
if missing: fails += 1

print(r"== 4. Accents bruts dans les chaines QML (attendu: escapes uXXXX) ==")
raw = [s for s in cstrings if re.search(r'[^\x00-\x7f]', s) and 'AA auto' in s or (re.search(r'[^\x00-\x7f]', s) and ('automotive' in s or 'AA auto' in s))]
bad = [s for s in cstrings if re.search(r'[\u00c0-\u017f\u2014\u2026]', s) and 'AA auto' in s]
print('  chaines EV a accents bruts:', bad if bad else 'aucune')
if bad: fails += 1

print('== 5. Accolades EV : ouverture/fermeture par bloc ==')
for pat in ('id: evButton', 'id: evDot', 'id: evFlashTimer', 'id: evBusyTimer'):
    n = allc.count(pat)
    print(f'  {pat}: {n}', 'OK' if n == 1 else 'ECHEC')
    if n != 1: fails += 1

print()
print('VALIDATEUR v8 :', 'TOUT OK' if fails == 0 else f'{fails} ECHEC(S)')
sys.exit(0 if fails == 0 else 1)
