#!/usr/bin/env python3
"""Traza todos los trozos de programa de los tres discos.

Los discos no tienen ficheros: el programa pide sectores. Cada trozo se carga siempre en el mismo sitio (ORG). Los pueblos, los campos y las cuevas
llevan cada uno su copia entera del motor, 

Uso:  modulos.py            traza y escribe work/<trozo>.{bin,blocks,trace.json}
      modulos.py org TROZO  donde se ejecuta; titulo TROZO, la cabecera del listado
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import z80trace as Z  # noqa: E402


# nombre: (disco, sector, sectores, ORG, que es)
MOD = {
    "arranque1": (1, 0x000, 1, 0xC000, "arranque del disco 1"),
    "disco": (1, 0x003, 3, 0xC100, "lectura y grabacion de sectores"),
    "rutinas": (1, 0x008, 5, 0xC800, "biblioteca"),
    "juego1": (1, 0x010, 0x20, 0x4000, "la partida, disco 1"),
    "ciudad1": (1, 0x166, 0x0A, 0x8000, "la ciudad"),
    "musica1": (1, 0x0E2, 0x1A, 0x0100, "motor de sonido y musica del disco 1"),
    "titulo": (1, 0x300, 0x20, 0x4000, "titulo"),
    "arranque2": (2, 0x000, 1, 0xC000, "arranque del disco 2"),
    "juego2": (2, 0x010, 0x20, 0x4000, "la partida, disco 2"),
    "musica2": (2, 0x06A, 0x1A, 0x0100, "motor de sonido y musica del disco 2"),
    "ciudad2": (2, 0x166, 0x0A, 0x8000, "la ciudad, de antes: nadie la carga"),
    "aviso2": (2, 0x320, 4, 0x4000, "si se arranca con el disco 2"),
    "arranque3": (3, 0x000, 1, 0xC000, "arranque del disco 3"),
    "juego3": (3, 0x010, 0x20, 0x4000, "la partida, disco 3"),
    "musica3": (3, 0x06A, 0x18, 0x0100, "motor de sonido y musica del disco 3"),
    "suelto": (3, 0x500, 3, 0x4000, "un programa suelto, que nadie carga"),
    "aviso3": (3, 0x320, 4, 0x4000, "si se arranca con el disco 3"),
}


# los mismos bytes, en otro sitio: (trozo, disco, sector). Los programas que cargan cada uno estan en el propio disco
COPIAS = [("disco", 2, 0x003), ("disco", 3, 0x003), ("rutinas", 2, 0x008), ("rutinas", 3, 0x008), ("musica1", 2, 0x328), ("musica1", 3, 0x328), ("ciudad1", 2, 0x122), ("ciudad1", 3, 0x122), ("ciudad2", 3, 0x166)]


def _lee(n):
    with open(os.path.join(RAIZ, "runemaster3_%d.dsk" % n), "rb") as f:
        return f.read()


D = [_lee(n) for n in range(1, 4)]


def bytes_de(m):
    k, s, n = MOD[m][:3]
    return D[k - 1][s * 512:(s + n) * 512]


def org(m):
    return MOD[m][3]


def fichero(m, ext):
    p = os.path.join(RAIZ, "src", m + "." + ext)
    o = []
    if os.path.exists(p):
        with open(p, encoding="utf-8") as f:
            for ln in f:
                t = ln.partition("#")[0].split()
                if t:
                    o.append(t)
    return o


def entradas(m):
    """Las de src/TROZO.entries: una direccion por linea, `!tabla direccion cuantas` (direcciones) o `!saltos direccion cuantos` (una fila de jp) o `!casillas direccion` (que rutina
    lleva cada casilla)."""
    b, o0, o = bytes_de(m), org(m), set()
    for p in fichero(m, "entries"):
        if p[0] in ("!tabla", "!saltos"):
            x, n, q = int(p[1], 0) - o0, int(p[2], 0), p[0] == "!tabla"
            o |= {b[x + 2 * i] | b[x + 2 * i + 1] << 8 for i in range(n)} if q else {o0 + x + 3 * i for i in range(n)}
        elif p[0] == "!casillas":                       # cuantas casillas, rutina, casillas...; acaba en 00
            x = int(p[1], 0) - o0
            while b[x]:
                o.add(b[x + 1] | b[x + 2] << 8)
                x += 3 + 2 * b[x]
        else:
            o.add(int(p[0], 0))
    return o


def traza(m):
    """Entra por las direcciones de src/TROZO.entries: el principio, los ganchos de interrupcion y lo que esta en tablas de saltos."""
    t = Z.Tracer(bytes_de(m), org(m), nocode=[(int(p[0], 0), int(p[1], 0)) for p in fichero(m, "nocode")])
    t.trace(sorted(entradas(m)))
    return t


def titulo(m):
    k, s, _, o, q = MOD[m]
    return "Rune Master III - %s (disco %d, sector %03X, se ejecuta en %04X)" % (q, k, s, o)


def main(argv):
    if argv[1:2] == ["org"]:
        print("%#x" % org(argv[2]))
        return
    if argv[1:2] == ["titulo"]:
        print(titulo(argv[2]))
        return
    tot = ins = 0
    for m in MOD:
        t = traza(m)
        r = t.report()
        tot, ins = tot + r["code_bytes"], ins + r["instructions"]
        pre = os.path.join(RAIZ, "work", m)
        with open(pre + ".bin", "wb") as f:
            f.write(bytes_de(m))
        bl = t.blocks()
        Z.write_z80dasm_blocks(bl, pre + ".blocks")
        with open(pre + ".trace.json", "w") as f:
            json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind], params=[], externos=[[a, b] for a, b in t.externos], blocks=[[k, a, b] for k, a, b in bl]), f, indent=1)
    print("%d trozos: %d bytes de programa, %d instrucciones" % (len(MOD), tot, ins))


if __name__ == "__main__":
    main(sys.argv)
