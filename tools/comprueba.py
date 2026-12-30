#!/usr/bin/env python3
"""Lo que el reensamblado no puede cazar. Sale con 1 si algo falla:
  - un rango de datos (D de src/TROZO.notes) que el trazado haya marcado como programa, o un byte de datos sin ningun rango;
  - un nombre o un comentario puesto en una direccion que no es principio de instruccion;
  - una rutina a la que alguien llama y que siga sin nombre."""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import modulos as M  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def main():
    mal = hueco = datos = 0
    for m in M.MOD:
        bl = json.loads(lee("work", m + ".trace.json"))["blocks"]
        cod = [(a, z) for k, a, z in bl if k[0] == "c"]
        notas = [ln.split(None, 4) for ln in lee("src", m + ".notes").splitlines() if ln[:2] in ("D ", "L ", "C ")]
        ds = [(int(p[1], 16), int(p[2], 16)) for p in notas if p[0] == "D"]
        for a, z in ds:
            for x, y in cod:
                if a < y and x < z:
                    print("%s: %04X-%04X son datos y se han leido como programa" % (m, a, z))
                    mal += 1
        for k, a, z in bl:
            if k[0] != "c":
                datos += z - a
                hueco += sum(1 for i in range(a, z) if not any(x <= i < y for x, y in ds))
        asm = lee("src", m + ".asm")
        ins = {int(q, 16) for q in re.findall(r"(?m)^\t(?!def|org)[^;]+;([0-9a-f]{4})", asm)}
        for p in notas:
            if p[0] in "LC" and int(p[1], 16) not in ins:
                print("%s: nota en %s, que no es una instruccion: %s" % (m, p[1], " ".join(p[2:])))
                mal += 1
        for n in sorted(set(re.findall(r"\bcall (?:\w+,)?(L_[0-9A-F]{4})", asm))):
            print("%s: %s se llama y no tiene nombre" % (m, n))
            mal += 1
    print("los %d trozos: %s; bytes de datos %d, sin explicar %d" % (len(M.MOD), "bien" if not mal else "%d fallos" % mal, datos, hueco))
    return 1 if mal or hueco else 0


if __name__ == "__main__":
    sys.exit(main())
