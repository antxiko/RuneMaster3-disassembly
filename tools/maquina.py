#!/usr/bin/env python3
"""El juego, ejecutado entero en tools/maquina.c: se enciende el ordenador con el disco metido.

Hacen falta las ROM de un MSX2 japones (BIOS con BASIC, SUB-ROM y disco) y, para la musica de FM, la de un FM-PAC; no se distribuyen. Las rutas, en
MSX2_ROMS (separadas por ;) o las de abajo.

    m = Maquina()                       con el disco del juego
    m.hasta(0x4064)                     hasta que el programa llegue a esa direccion
    m.tecla("espacio")                  aprieta (y m.tecla() suelta)
    m.foto().save("x.png")              lo que se ve, 256 x 212
"""
import ctypes as ct
import hashlib
import os
import shutil
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = os.environ.get("GCC") or shutil.which("gcc") or "gcc"
ROMS = ["hb-f900_basic-bios2.rom", "hb-f900_msx2sub.rom", "hb-f900_disk.rom"]
# la matriz del teclado japones: fila y bit
TECLAS = {"SELECT": (7, 6), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "stop": (7, 4), "ctrl": (6, 1), "shift": (6, 0),
          "return": (7, 7), "esc": (7, 2), "bs": (7, 5), ":": (2, 0), "-": (1, 2), ".": (2, 3), "f1": (6, 5), "F1": (6, 5), "F2": (6, 6), "graph": (6, 2), "f10": (7, 1), "kana": (6, 4), "caps": (6, 3)}
TECLAS.update({str(i): (i >> 3, i & 7) for i in range(10)})
TECLAS.update({c: ((i + 22) >> 3, (i + 22) & 7) for i, c in enumerate("abcdefghijklmnopqrstuvwxyz")})
CUADRO = 228 * 262                                                     # ciclos del Z80
TAMANO = 737280


def roms():
    v = os.environ.get("MSX2_ROMS")
    if v:
        return v.split(";")
    for c in (os.path.expanduser("~/Documents"), os.path.join(RAIZ, "..", "..", "..")):
        d = os.path.join(c, "openMSX", "share", "systemroms")
        if os.path.exists(os.path.join(d, ROMS[0])):
            return [os.path.join(d, r) for r in ROMS]
    raise RuntimeError("hacen falta las tres ROM de un MSX2 japones (variable MSX2_ROMS)")


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Maquina:
    def __init__(self, disco=None, ciega=True, fm=False, v9958=False):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O3", "-shared", "-static", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)                                # noqa: E731
        self.ligero = v("ligero", ct.c_int)
        self.ram, self.vram, self.vr = v("ram", ct.c_uint8 * 0x20000), v("vram", ct.c_uint8 * 0x20000), v("vr", ct.c_uint8 * 64)
        self.teclas, self.pal, self.z = v("teclas", ct.c_uint8 * 16), v("pal", ct.c_uint16 * 16), v("z", Z)
        self.px, self.mapa, self.mando = v("cuadro_px", ct.c_uint16 * (212 * 512)), v("mapa", ct.c_uint8 * 4), v("mando", ct.c_uint8 * 2)
        self._paradas, self._np, self._parado, self._mal = v("paradas", ct.c_int * 64), v("n_paradas", ct.c_int), v("parado", ct.c_int), v("desconocida", ct.c_int)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self.fuera, self.protegido, self.cambiado, self._ciega = (v(n, ct.c_int) for n in ("fuera", "protegido", "cambiado", "ciega"))
        self.grabados, self._cuadro, self._reloj = v("n_escritos", ct.c_int), v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self.hecho, self.apunta = v("hecho", ct.c_uint8 * 65536), v("apunta", ct.c_int)
        self._disco = v("disco", ct.c_uint8 * TAMANO)
        self._a8, self._ff = v("a8", ct.c_uint8), v("ff", ct.c_uint8)
        for n, r in zip(("bios", "subrom", "discorom"), roms()):
            with open(r, "rb") as f:
                b = f.read()
            t = 0x8000 if n == "bios" else 0x4000
            ct.memmove(v(n, ct.c_uint8 * t), b[:t], min(t, len(b)))
        self._mv = memoryview(self.ram).cast("B")
        with open(os.path.join(os.path.dirname(roms()[0]), next(x for x in sorted(os.listdir(os.path.dirname(roms()[0]))) if x.lower().startswith("fmpac"))), "rb") as f:
            ct.memmove(v("fmpac", ct.c_uint8 * 0x10000), f.read(), 0x10000)
        v("con_fm", ct.c_int).value, v("con_v9958", ct.c_int).value = int(fm), int(v9958)
        self.mete(disco)
        d.prepara()
        self._ciega.value = int(ciega)
        self._tam = {}
        self.cada = None                                               # lo que se hace al acabar cada cuadro

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    # ------------------------------------------------------------ la memoria
    def lee(self, a, n=1):
        if (a & 0x3FFF) + n > 0x4000:
            k = 0x4000 - (a & 0x3FFF)
            return self._trozo(a, k) + self.lee(a + k, n - k) if n - k > 1 else self._trozo(a, k) + bytes([self.lee(a + k)])
        r = self._trozo(a, n)
        return r[0] if n == 1 else r

    def _trozo(self, a, n):
        p = (self.mapa[a >> 14 & 3] & 7) << 14 | (a & 0x3FFF)
        return bytes(self._mv[p:p + n])

    def w(self, a):
        return self.lee(a) | self.lee(a + 1) << 8

    def pon(self, a, *v):
        """Cambia la memoria: solo para llegar antes a una escena, y se dice siempre que se hace."""
        for i, b in enumerate(v):
            self.ram[(self.mapa[(a + i) >> 14] & 7) << 14 | (a + i & 0x3FFF)] = b

    def ponw(self, a, v):
        self.pon(a, v & 255, v >> 8 & 255)

    def en_ram(self, a):
        """Si en esa direccion se ve la memoria y no una ROM."""
        s = a >> 14 << 1
        return self._a8.value >> s & 3 == 3 and self._ff.value >> s & 3 == 0

    # ------------------------------------------------------------ andar
    def _anda(self, n):
        k = self.d.corre(n)
        if self._mal.value >= 0:
            raise RuntimeError("desconocido %X en %04X" % (self._mal.value, self.z.pc))
        return k

    def corre(self, n):
        self._np.value = 0
        while n > 0:
            c = self.cuadro
            self._anda(1 if self.cada else n)
            n -= self.cuadro - c
            if self.cada and self.cuadro != c:
                self.cada(self)

    def hasta(self, *pcs, tope=20000, donde=None):
        """Corre hasta ejecutar una de esas direcciones y dice cual."""
        for i, p in enumerate(pcs):
            self._paradas[i] = p
        fin = self.cuadro + tope
        try:
            while self.cuadro < fin:
                self._np.value = len(pcs)
                c = self.cuadro
                self._anda(1 if self.cada else min(600, fin - c))
                if self.cada and self.cuadro != c:
                    self.cada(self)
                if self._parado.value > 0 and self.en_ram(self._parado.value) and (donde is None or donde(self)):
                    return self._parado.value
        finally:
            self._np.value = 0
        raise RuntimeError("no llega a %s; pc %04X" % (["%04X" % x for x in pcs], self.z.pc))

    def tecla(self, *t):
        for i in range(16):
            self.teclas[i] = 255
        for k in t:
            f, b = TECLAS[k]
            self.teclas[f] &= ~(1 << b) & 255

    def mete(self, b):
        """Mete otro disco: su imagen. Sin ella, la del juego."""
        if b is None:
            with open(os.path.join(RAIZ, "runemaster3_1.dsk"), "rb") as f:
                b = f.read()
        assert len(b) == TAMANO
        ct.memmove(self._disco, bytes(b), TAMANO)
        self.cambiado.value = 1

    def imagen(self):
        return bytes(self._disco)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def puntos(self, x, y, an, al):
        """Los colores de un trozo de la VRAM, en SCREEN 5 (256 x 212, 4 bits)."""
        o = bytearray()
        for j in range(y, y + al):
            f = bytes(self.vram[j * 128:j * 128 + 128])
            o += bytes(f[i >> 1] >> (0 if i & 1 else 4) & 15 for i in range(x, x + an))
        return bytes(o)

    def paleta(self):
        return [((c >> 3 & 7) * 255 // 7, (c >> 6 & 7) * 255 // 7, (c & 7) * 255 // 7) for c in self.pal]

    def mira(self):
        """Un cuadro pintado entero, sin que la partida avance."""
        g, c = self.guarda(), self._ciega.value
        self._ciega.value = 0
        fin = self.cuadro + 2
        while self.cuadro < fin:
            self.d.corre(fin - self.cuadro)
        self._ciega.value = c
        foto = bytes(self.px)
        self.repon(g)
        ct.memmove(self.px, foto, len(foto))

    def foto(self, ya=False):
        import numpy as np
        from PIL import Image
        if not ya:
            self.mira()
        a = np.ctypeslib.as_array(self.px).reshape(212, 512)[:, ::2]
        a = a.astype(int)
        r = np.stack([a >> 3 & 7, a >> 6 & 7, a & 7], -1) * 255 // 7
        y = np.stack([a >> 10 & 31, a >> 5 & 31, a & 31], -1) * 255 // 31       # YJK: cinco bits por color
        r = np.where((a & 0x8000)[..., None] != 0, y, r)
        h, v = self.vr[18] & 15, self.vr[18] >> 4                       # el ajuste de R#18
        h, v = (-h if h < 8 else 16 - h), (-v if v < 8 else 16 - v)
        if h or v:
            b = np.zeros_like(r)
            b[max(v, 0):212 + min(v, 0), max(h, 0):256 + min(h, 0)] = r[max(-v, 0):212 + min(-v, 0), max(-h, 0):256 + min(-h, 0)]
            r = b
        return Image.fromarray(r.astype(np.uint8))

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        r = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(self._ns.value)]
        self._ns.value = 0
        return r

    def guarda(self, ligero=False):
        """La maquina entera; ligero: sin el disco ni el cuadro pintado."""
        self.ligero.value = int(ligero)
        if ligero not in self._tam:
            self._tam[ligero] = self.d.estado(None, 0)
        b = (ct.c_uint8 * self._tam[ligero])()
        self.d.estado(b, 0)
        return b, ligero

    def repon(self, g):
        self.ligero.value = int(g[1])
        self.d.estado(g[0], 1)

