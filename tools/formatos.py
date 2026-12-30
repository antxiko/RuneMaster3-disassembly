#!/usr/bin/env python3
"""Como esta guardado todo en los tres discos: dibujos comprimidos, mapas, sucesos de cada casilla, monstruos, generales, letras y textos. Sale de los
discos, sin emulador."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import letras  # noqa: E402
import modulos as M  # noqa: E402

TROZO = {m: M.bytes_de(m) for m in M.MOD}
ERAS = (1, 2, 3)
NOMBRE_ERA = {1: "黄巾の乱", 2: "蜀建国", 3: "三国鼎立"}
# donde lleva cada cosa el programa de cada disco: casillas de sucesos, casillas de los jefes, escenas, que dibujo tiene cada enemigo, colores, y cruces
DE = {
    1: dict(sucesos=0x53ED, jefes=0x5465, escenas=0x53C0, dibujos=0x6631, enemigos=29, colores=0x6A7D, obliga=(0x4CD7, 6), cruce=(0x4CE9, 6), zonas=0x5C1A, nombres=0x6B08),
    2: dict(sucesos=0x56BD, jefes=0x5771, escenas=0x5666, dibujos=0x6955, enemigos=27, colores=0x6F1F, obliga=(0x4D37, 6), cruce=(0x4D49, 2), zonas=0x5F3B, nombres=0x6FBA),
    3: dict(sucesos=0x5738, jefes=0x5832, escenas=0x56FF, dibujos=0x6A28, enemigos=34, colores=0x7349, obliga=(0x4DB4, 8), cruce=(0x4DCC, 6), zonas=0x6009, nombres=0x73E4),
}
MAPA = {1: (0x071, 64), 2: (0x092, 80), 3: (0x092, 96)}                                    # sector y filas
BALDOSAS = {1: 0x05E, 2: 0x04B, 3: 0x04B}
TEXTOS = {(1, 0): 0x075, (1, 1): 0x0BE, (2, 0): 0x084, (2, 1): 0x1C0, (3, 0): 0x084, (3, 1): 0x1C0}
GENERALES = {1: 0x0BA, 2: 0x08E, 3: 0x08E}


def b(m, a, n=1):
    i = a - M.org(m)
    r = TROZO[m][i:i + n]
    return r[0] if n == 1 else r


def w(m, a, n=None):
    r = b(m, a, 2 * (n or 1))
    v = [r[2 * i] | r[2 * i + 1] << 8 for i in range(n or 1)]
    return v if n else v[0]


def juego(k):
    return "juego%d" % k


def sectores(k, s, n):
    return M.D[k - 1][s * 512:(s + n) * 512]


def suelta(d, i=0):
    """Descomprime desde d[i]: 01-7F, bytes tal cual; 80-FF, uno repetido; 00, final. Devuelve los bytes y donde acaba."""
    o = bytearray()
    while d[i]:
        n = d[i]
        if n < 0x80:
            o += d[i + 1:i + 1 + n]
            i += 1 + n
        else:
            o += bytes([d[i + 1]]) * (n & 127)
            i += 2
    return bytes(o), i + 1


def dibujo(k, s):
    return suelta(M.D[k - 1], s * 512)[0]


def colores(m, a):
    """16 colores de dos bytes: rojo y azul, verde."""
    d = b(m, a, 32)
    return [tuple(v * 255 // 7 for v in (d[2 * i] >> 4 & 7, d[2 * i + 1] & 7, d[2 * i] & 7)) for i in range(16)]


def de_la_era(k):
    return colores(juego(k), DE[k]["colores"])


def imagen(d, pal, ancho=256):
    import numpy as np
    from PIL import Image
    n = ancho // 2
    a = np.frombuffer(d[:len(d) // n * n], dtype=np.uint8)
    a = np.stack([a >> 4, a & 15], 1).reshape(-1, ancho)
    return Image.fromarray(np.array(pal, dtype=np.uint8)[a])


def escenas(im):
    """Las estampas de 112 por 112 de una lamina: la mitad de arriba esta a la izquierda y la de abajo, a la derecha, cada 56 lineas."""
    from PIL import Image
    r = []
    for y in range(0, im.height - 55, 56):
        e = Image.new("RGB", (112, 112))
        e.paste(im.crop((0, y, 112, y + 56)), (0, 0))
        e.paste(im.crop((112, y, 224, y + 56)), (0, 56))
        r.append(e)
    return r


def retratos(im):
    """Los enemigos de una lamina: 56 por 88, cuatro por fila."""
    return [im.crop((x * 56, y * 88, x * 56 + 56, y * 88 + 88)) for y in range(im.height // 88) for x in range(4)]


# ------------------------------------------------------------------ el mapa y sus casillas
def sitio(v):
    """De la posicion que usa el juego a columna y fila."""
    return v % 32, v // 32


def mapa(k):
    """32 columnas; en el disco va por pantallas de 16 por 16, dos por franja."""
    s, f = MAPA[k]
    d, o = sectores(k, s, f // 16), bytearray()
    for y in range(f):
        i = y // 16 * 512 + y % 16 * 16
        o += d[i:i + 16] + d[i + 256:i + 272]
    return bytes(o)


def baldosas(k):
    """De 16 x 16: el numero es la fila (los cuatro bits de arriba) y la columna."""
    h = imagen(dibujo(k, BALDOSAS[k]), de_la_era(k))
    return {i: h.crop((i % 16 * 16, i // 16 * 16, i % 16 * 16 + 16, i // 16 * 16 + 16)) for i in range(h.height // 16 * 16)}


def casillas(k, cual="sucesos"):
    """[(rutina, [posiciones])]"""
    m, a, r = juego(k), DE[k][cual], []
    while b(m, a):
        n = b(m, a)
        r.append((w(m, a + 1), w(m, a + 3, n)))
        a += 3 + 2 * n
    return r


def cruces(k, cual):
    """[(posicion, numero)]: en `obliga`, por donde hay que seguir; en `cruce`, lo que hay que sacar."""
    a, n = DE[k][cual]
    return [(w(juego(k), a + 3 * i), b(juego(k), a + 3 * i + 2)) for i in range(n)]


# ------------------------------------------------------------------ los textos
def tabla(k, cual, a, n):
    """n textos de la lista que empieza en `a`, dentro del bloque que se carga en A800."""
    d = sectores(k, TEXTOS[k, cual], 12)
    p = [d[a - 0xA800 + 2 * i] | d[a - 0xA7FF + 2 * i] << 8 for i in range(n)]
    return [(x, letras.lee(d[x - 0xA800:d.index(0xFF, x - 0xA800)])) for x in p]


def puntero(k, cual, a):
    d = sectores(k, TEXTOS[k, cual], 1)
    return d[a - 0xA800] | d[a - 0xA7FF] << 8


HECHIZOS, OBJETOS = 7, 13


def enemigos(k):
    """Nombre, hombres, ataque, hechizo, defensa, oro, cada cuanto usa el hechizo, y en que escena y sitio esta su dibujo."""
    n = DE[k]["enemigos"]
    nom = tabla(k, 0, puntero(k, 0, 0xA806), n)
    d, o, r = sectores(k, TEXTOS[k, 0], 12), puntero(k, 0, 0xA808) - 0xA800, []
    for i in range(n):
        x = d[o + 7 * i:o + 7 * i + 7]
        v = b(juego(k), DE[k]["dibujos"] + i)
        r.append(dict(nombre=nom[i][1], hombres=x[0], dados=x[1] >> 4, mas=x[1] & 15, hechizo=x[2], df=x[3], oro=x[4] | x[5] << 8, azar=x[6], escena=v >> 4, lugar=v & 15))
    return r


def generales(k):
    """Los 94: nombre, lo que suman (hombres, AT, DF, MP), lo que piden (virtud, inteligencia, fuerza, fama) y las cuatro piezas de la cara."""
    d = sectores(k, GENERALES[k], 4)
    p = lambda i: d[i] | d[i + 1] << 8                                  # noqa: E731
    n0, t, c = p(0) - 0x8000, p(2) - 0x8000, p(4) - 0x8000
    r = []
    for i in range(0x5E):
        a = p(n0 + 2 * i) - 0x8000
        x = d[t + 8 * i:t + 8 * i + 8]
        r.append(dict(nombre=letras.lee(d[a:d.index(0xFF, a)]), suma=tuple(x[:4]), pide=(x[4], x[6], x[5], x[7]), cara=tuple(d[c + 4 * i:c + 4 * i + 4])))
    return r


def zonas(k):
    """Que generales pueden salir en cada zona del mapa."""
    m, r = juego(k), []
    for a in w(m, DE[k]["zonas"], 3):
        n = b(m, a)
        r.append([min(x, 0x5D) for x in b(m, a + 1, n)])
    return r


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for k in ERAS:
        print("==", k, [x[1] for x in tabla(k, 0, puntero(k, 0, 0xA802), 7)], [x[1] for x in tabla(k, 0, puntero(k, 0, 0xA804), 13)])
        for i, q in enumerate(enemigos(k)):
            print("%2d" % (i + 1), q)
        for i, q in enumerate(generales(k)[:200]):
            print(i, q["nombre"], q["suma"], q["pide"], q["cara"], end=" | ")
        print(zonas(k))
        print([("%04X" % a, [sitio(x) for x in c]) for a, c in casillas(k)], [("%04X" % a, [sitio(x) for x in c]) for a, c in casillas(k, "jefes")])
        print([(sitio(a), v) for a, v in cruces(k, "obliga")], [(sitio(a), v) for a, v in cruces(k, "cruce")])
