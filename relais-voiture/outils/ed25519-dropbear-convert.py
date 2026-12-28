#!/usr/bin/env python3
# ed25519-dropbear-convert.py — convertir une cle PRIVEE ed25519 au format Dropbear
# vers le format OpenSSH (PEM) + la ligne authorized_keys.
#
# Format cle Dropbear ed25519 (83 octets typiques) :
#   [uint32 len=11]["ssh-ed25519"][uint32 len=64][seed(32) || pub(32)]
#   (le blob wire de la cle publique = uint32 len=11 + "ssh-ed25519" + uint32 32 + pub)
#
# PIEGES rencontrés (28/12) :
#   1. Le PEM OpenSSH doit être écrit en BINAIRE avec LF pur — un open(mode='w')
#      sous Windows écrit CRLF et ssh-keygen répond « invalid format ».
#   2. La section privée OpenSSH ed25519 : chk(8) + string type + string seed(32)
#      + string pub(32) + string comment + padding 1,2,3... jusqu'a multiple de 8.
#      (PAS un seul champ de 64 octets !)
#   3. Verifier la cle publique dérivée mathématiquement (RFC 8032) avant de se
#      fier au moitié-moitié : ed25519 pubkey = scalarmult(B, clamp(sha512(seed)))
#      — et dans xrecover, multiplier par l'INVERSE modulaire de (d*y^2+1).
#
# Usage : python ed25519-dropbear-convert.py <cle-dropbear> <sortie.key>
#         (la ligne authorized_keys est affichée ; empreinte via ssh-keygen -lf)

import base64
import hashlib
import struct
import sys

def read_dropbear(path):
    data = open(path, 'rb').read()
    l1 = struct.unpack('>I', data[:4])[0]
    assert data[4:4+l1] == b'ssh-ed25519', 'pas une cle ed25519 dropbear'
    off = 4 + l1
    l2 = struct.unpack('>I', data[off:off+4])[0]
    block = data[off+4:off+4+l2]
    assert l2 == 64, 'bloc prive inattendu'
    seed, pub = block[:32], block[32:]
    return seed, pub

def write_openssh(seed, pub, comment, path):
    def s(b):
        return struct.pack('>I', len(b)) + b
    chk = hashlib.sha512(comment).digest()[:4]  # quelconque mais deterministe
    priv = (chk + chk
            + s(b'ssh-ed25519')
            + s(seed)
            + s(pub)
            + s(comment))
    n = 1
    while len(priv) % 8:
        priv += bytes([n]); n += 1
    wirepub = s(b'ssh-ed25519') + s(pub)
    body = (b'openssh-key-v1\x00' + s(b'none') + s(b'none') + s(b'')
            + struct.pack('>I', 1) + s(wirepub) + s(priv))
    b64 = base64.b64encode(body).decode('ascii')
    lines = '\n'.join(b64[i:i+64] for i in range(0, len(b64), 64))
    pem = ('-----BEGIN OPENSSH PRIVATE KEY-----\n' + lines
           + '\n-----END OPENSSH PRIVATE KEY-----\n')
    open(path, 'wb').write(pem.encode('ascii'))  # BINAIRE, LF pur (piege CRLF)

def main():
    seed, pub = read_dropbear(sys.argv[1])
    out = sys.argv[2]
    write_openssh(seed, pub, b'dropbear-import', out)
    blob = struct.pack('>I', 11) + b'ssh-ed25519' + struct.pack('>I', 32) + pub
    print('authorized_keys : ssh-ed25519 ' + base64.b64encode(blob).decode())
    print('verifier :      ssh-keygen -y -f ' + out + '  (doit rendre la meme cle)')

if __name__ == '__main__':
    main()
