#!/usr/bin/env python3
"""Que hay en cada sector de los tres discos. Lo escribe en src/datos_1.txt a src/datos_3.txt y sale con 1 si queda un byte sin explicar.

Sale de lo que pide cada programa: la lista del titulo (47BF a 48A1), la de las escenas de cada historia y las cargas sueltas. Los dibujos van
comprimidos y aqui se descomprimen, para saber donde acaba cada uno. Lo que nadie pide se compara con lo que si se pide, en los tres discos."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import modulos as M  # noqa: E402

T = "titulo"
ESCENAS = {
    1: ["rio, enfermedad y emboscada", "nieve, campo de batalla y voluntarios", "langostas, Hua Tuo y edicto", "general sin senor, ermitano y ciruelos", "aldeanos", "enemigos: demonios y el esqueleto", "enemigos: hechicero, zorro y otros", "enemigos: bandidos, lobo y tigre",
        "Qingzhou, Tiemen y Sishui", "jefes", "Hulao y la casa de Wang Yun", "Luoyang ardiendo y Wang Yun", "Chang'an, Dong Zhuo y sus tropas", "finales de Liu Bei y Cao Cao", "finales de Sun Jian y Yuan Shao"],
    2: ["rio, enfermedad y emboscada", "nieve, campo de batalla y voluntarios", "general sin senor, ermitano y ciruelos", "aldeanos", "langostas, Hua Tuo y edicto", "enemigos: demonios y el esqueleto", "enemigos: hechicero, zorro y otros", "enemigos: bandidos, lobo y tigre", "jefes",
        "el rio Tan, el desprendimiento y la cabana de Kongming", "Kongming en casa, la puerta de Shu y Luofeng", "Ba, Luocheng y Zhang Ren", "Mianzhu, el mensajero y Jiameng", "Chengdu y el caballo Dilu", "finales de Liu Bei y Cao Cao", "finales de Sun Quan y Zhang Lu"],
    3: ["rio, enfermedad y emboscada", "nieve, campo de batalla y voluntarios", "general sin senor, ermitano y ciruelos", "aldeanos", "langostas, Hua Tuo y edicto", "enemigos: demonios y el esqueleto", "enemigos: hechicero, zorro y otros", "enemigos: bandidos, lobo y tigre", "jefes, 1", "jefes, 2", "jefes, 3",
        "los montes Fengming, Tianshui y Anding", "Nan'an, el paso y la avanzada de Sima Yi", "los carros de hierro, Yue Ji y Chencang", "Jieting, el fuego y Cao Zhen", "Wuzhang, Sima Yi y Chang'an", "los hijos de Sima Yi, vencidos", "finales de Kongming y Sun Quan", "finales de Yong Kai y Meng Huo"],
}


def titulo(a):
    return F.w(T, a), F.b(T, a + 2)


def cargas():
    """[(disco, sector, sectores, clase, que)]: todo lo que pide algun programa y no es programa."""
    r = []
    for a, q in ((0x47C7, "titulo: el rotulo de Compile"), (0x47CE, "titulo: las letras"), (0x47D5, "titulo: los tres hermanos"), (0x47DC, "titulo: el fuego de detras"), (0x47E3, "titulo: las casillas de los menus"),
                 (0x47EA, "titulo: el paisaje"), (0x47F1, "titulo: el cartel"), (0x47F8, "titulo: «Rune Master», para encima del cartel")):
        r.append((1, *titulo(a), "dibujo", q))
    for a, q in ((0x47FF, "partida: los heroes 1 y 2, cuatro gestos cada uno"), (0x481A, "partida: los heroes 3 y 4"), (0x4835, "partida: las piezas de las caras de los generales"), (0x4850, "partida: las baldosas del mapa"),
                 (0x486B, "partida: el mapa, un byte por casilla, por pantallas de 16 por 16"), (0x4887, "partida: el marco")):
        for k in F.ERAS:
            r.append((k, *titulo(F.w(T, a + 2 * k - 2)), "mapa" if a == 0x486B else "dibujo", q))
    for k in F.ERAS:
        m, a = "juego%d" % k, F.DE[k]["escenas"]
        for i, q in enumerate(ESCENAS[k]):
            r.append((k, F.w(m, a + 3 * i), F.b(m, a + 3 * i + 2), "dibujo", "partida, lamina %d: %s" % (i, q)))
        r.append((k, F.TEXTOS[k, 0], 10, "textos", "los textos comunes, y los nombres y numeros de tacticas, objetos y enemigos"))
        r.append((k, F.TEXTOS[k, 1], 10 if k < 3 else 11, "textos", "los textos de la historia"))
        r.append((k, F.GENERALES[k], 4, "generales", "los 94 generales: nombre, lo que suman, lo que piden y su cara"))
        r.append((k, 0x591, 2, "partida", "sitio para la partida guardada; aqui, E5: nunca se guardo nada"))
        c = {1: 0x140, 2: 0x0FC, 3: 0x0FC}[k]
        r.append((k, c, 0x16, "dibujo", "ciudad: los que atienden y los monos"))
        r.append((k, c + 0x16, 0x10, "dibujo", "ciudad: los voluntarios y los tres arboles"))
    r.append((2, 0x030, 0x0A, "dibujo", "aviso: las letras"))
    r.append((3, 0x030, 0x0A, "dibujo", "aviso: las letras"))
    r.append((3, 0x342, 2, "textos", "los creditos"))
    return r


def tramos(k, _c={}):
    if not _c:
        _hazlos(_c)
    return _c[k]


def _hazlos(R):
    ya = {q: [None] * 1440 * 512 for q in F.ERAS}

    def pon(q, a, z, t):
        for i in range(a, min(z, 1440 * 512)):
            if ya[q][i] is None:
                ya[q][i] = t

    def cola(q, z):
        d, fin = M.D[q - 1], (z + 511) // 512 * 512
        if fin > z:
            pon(q, z, fin, ("cola", "%02X, hasta el final del sector" % d[z] if len(set(d[z:fin])) == 1 else "lo que habia en la memoria al grabar el sector: nadie lo lee"))
    for m, (q, s, n, o, que) in M.MOD.items():
        pon(q, s * 512, (s + n) * 512, ("programa", "src/%s.asm: %s (se ejecuta en %04X)" % (m, que, o)))
    for m, q, s in M.COPIAS:
        k, s0, n = M.MOD[m][:3]
        assert M.D[q - 1][s * 512:(s + n) * 512] == M.D[k - 1][s0 * 512:(s0 + n) * 512]
        pon(q, s * 512, (s + n) * 512, ("programa", "src/%s.asm: igual que en el sector %03X del disco %d" % (m, s0, k)))
    for q, s, n, t, que in cargas():
        if t == "dibujo":
            b, z = F.suelta(M.D[q - 1], s * 512)
            assert z <= (s + n) * 512, (q, hex(s))
            pon(q, s * 512, z, (t, "%s; %d bytes que dan %d" % (que, z - s * 512, len(b))))
            cola(q, z)
        elif t == "partida":
            pon(q, s * 512, (s + n) * 512, (t, que))
        elif t == "mapa":
            z = s * 512 + 32 * F.MAPA[q][1]
            pon(q, s * 512, z, (t, que + "; %d filas de 32" % F.MAPA[q][1]))
            pon(q, z, (s + n) * 512, ("cola", "se lee detras del mapa, y no se usa"))
        else:
            z = (s + n) * 512
            while M.D[q - 1][z - 1] == M.D[q - 1][z - 2]:
                z -= 1
            if t == "textos":                                          # hasta el ultimo FF
                z = max(z, M.D[q - 1].rindex(b"\xff", s * 512, (s + n) * 512) + 1)
            pon(q, s * 512, z, (t, que))
            pon(q, z, (s + n) * 512, ("cola", "se lee detras, y ya no es nada"))
    for q in F.ERAS:
        for s, n, t, que in SUELTOS.get(q, ()):
            pon(q, s * 512, (s + n) * 512, (t, que))
        for i in range(1440):
            x = M.D[q - 1][i * 512:i * 512 + 512]
            if len(set(x)) == 1:
                pon(q, i * 512, i * 512 + 512, ("relleno", "%02X" % x[0]))
    # lo que nadie pide: donde esta lo mismo, en lo que si se pide
    donde = {}
    for q in F.ERAS:
        for i in range(1440):
            t = ya[q][i * 512]
            if t and t[0] not in ("relleno",):
                donde.setdefault(M.D[q - 1][i * 512:i * 512 + 512], (q, i, t))
    for q in F.ERAS:
        for i in range(1440):
            x = M.D[q - 1][i * 512:i * 512 + 512]
            if ya[q][i * 512] is None and x in donde:
                p, j, t = donde[x]
                pon(q, i * 512, i * 512 + 512, ("resto", "nadie lo lee: lo mismo que desde el sector %03X del disco %d (%s)" % (j, p, t[1].split(";")[0]), j - i, p))
    for q in F.ERAS:
        o, i, v = [], 0, ya[q]
        while i < len(v):
            j = i
            while j < len(v) and (v[j] == v[i] or v[i] and v[j] and len(v[i]) == 4 and len(v[j]) == 4 and v[i][2:] == v[j][2:]):
                j += 1
            o.append((i, j, *((v[i] or ("SIN EXPLICAR", ""))[:2])))
            i = j
        R[q] = o


_FAT = [(0x001, 1, "marca", "principio de una FAT: F9 FF FF, y un fichero de dos trozos. El directorio no esta"),
        (0x007, 1, "resto", "nadie lo lee: un arranque de antes. Se llama «compile2» y carga la partida, del sector 10, sin titulo"),
        (0x00E, 2, "resto", "nadie lo lee: los numeros del 0 al 7, de dos en dos bytes, una y otra vez")]
SUELTOS = {
    1: _FAT + [(0x030, 7, "resto", "nadie lo lee: trozo de un dibujo comprimido, sin el principio"), (0x040, 1, "resto", "nadie lo lee: trozo de un dibujo comprimido"), (0x134, 1, "resto", "nadie lo lee: trozo de un dibujo comprimido")],
    2: _FAT + [(0x134, 1, "resto", "nadie lo lee: trozo de un dibujo comprimido"), (0x156, 16, "resto", "nadie lo lee: los voluntarios y los tres arboles, de antes: a los arboles les falta la cinta de cada mono"), (0x303, 15, "resto", "nadie lo lee: trozo de un dibujo comprimido, sin el principio")],
    3: _FAT + [(0x134, 1, "resto", "nadie lo lee: trozo de un dibujo comprimido"), (0x156, 16, "resto", "nadie lo lee: los voluntarios y los tres arboles, de antes: a los arboles les falta la cinta de cada mono"), (0x303, 15, "resto", "nadie lo lee: trozo de un dibujo comprimido, sin el principio")],
}


if __name__ == "__main__":
    mal = 0
    for k in F.ERAS:
        t = tramos(k)
        with open(os.path.join(M.RAIZ, "src", "datos_%d.txt" % k), "w", encoding="utf-8", newline="\n") as f:
            f.write("# Que hay en cada tramo del disco %d: sector, donde empieza dentro del sector, bytes que ocupa, que es. Lo escribe tools/plano.py.\n" % k)
            for a, z, c, q in t:
                f.write("%03X+%03X %7d  %-9s %s\n" % (a // 512, a % 512, z - a, c, q))
        x = sum(z - a for a, z, c, _ in t if c == "SIN EXPLICAR")
        mal += x
        print("disco %d: %d tramos; sin explicar: %d bytes" % (k, len(t), x))
        if x and "-v" in sys.argv:
            print(" ".join("%03X-%03X" % (a // 512, (z - 1) // 512) for a, z, c, _ in t if c == "SIN EXPLICAR"))
    sys.exit(1 if mal else 0)
