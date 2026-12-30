#!/usr/bin/env python3
"""Rehace los tres discos: los programas salen de los listados reensamblados (work/TROZO.out.bin) y lo demas, del disco original.
Tienen que dar los mismos sha256."""
import hashlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import modulos as M  # noqa: E402

SHA = ("db5a2fc98e4eed61c4c610fdbfc222e388ed30e21274ae2bff5de6a49bd9fe54", "24c15ac297623808eaa2c722b865562e40a83d986f738e0211d2f84b627feccd", "e56a66f66344dac25aeddf841016742118d3f68fa534c7e221fce2dcfeb9bfc7")


def main():
    mal = 0
    for k in range(1, 4):
        d, n = bytearray(M.D[k - 1]), 0
        sitios = [(m, q, s) for m, (q, s, _, _, _) in M.MOD.items()] + M.COPIAS
        for m, q, s in sitios:
            if q != k:
                continue
            t = M.MOD[m][2]
            with open(os.path.join(M.RAIZ, "work", m + ".out.bin"), "rb") as f:
                b = f.read()
            assert len(b) == t * 512, (m, len(b))
            d[s * 512:(s + t) * 512] = b
            n += t
        h = hashlib.sha256(d).hexdigest()
        with open(os.path.join(M.RAIZ, "work", "rehecho_%d.dsk" % k), "wb") as f:
            f.write(d)
        print("disco %d: %d sectores de los listados, el resto del original: %s" % (k, n, "IGUAL" if h == SHA[k - 1] else "DISTINTO"))
        mal += h != SHA[k - 1]
    return 1 if mal else 0


if __name__ == "__main__":
    sys.exit(main())
