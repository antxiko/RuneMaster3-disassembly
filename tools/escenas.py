#!/usr/bin/env python3
"""Las imagenes en movimiento, jugadas por el propio programa en tools/maquina.c. La partida empieza con las teclas; para llegar antes a cada sitio se
cambia la memoria: ESCENAS dice que se cambia en cada una (donde esta el heroe, su ficha y lo que sale en los dados).

Uso: escenas.py <carpeta> [escena ...]     sin escenas, todas
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import modulos as M  # noqa: E402
from juego import Juego  # noqa: E402

HZ, PASO = 59.92, 6


def nombres(m):
    """Los nombres de las rutinas de un trozo, de sus notas."""
    r = {}
    with open(os.path.join(M.RAIZ, "src", m + ".notes"), encoding="utf-8") as f:
        for ln in f:
            q = re.match(r"L 0x([0-9A-F]{4}) (\w+)", ln)
            if q:
                r[q[2]] = int(q[1], 16)
    return r


def variables(m):
    """Donde esta cada cosa, por la descripcion de su bloque de datos."""
    r = {}
    with open(os.path.join(M.RAIZ, "src", m + ".notes"), encoding="utf-8") as f:
        for ln in f:
            q = re.match(r"D 0x([0-9A-F]{4}) 0x[0-9A-F]{4} (\w+)", ln)
            if q:
                r[q[2]] = int(q[1], 16)
    return r


def gif(ruta, fotos, paso=PASO):
    """De una foto a otra solo se guarda lo que cambia; los colores, hasta 254."""
    import numpy as np
    from PIL import GifImagePlugin, Image
    A = [np.asarray(f, dtype=np.uint32) for f in fotos]
    A = [a[..., 0] << 16 | a[..., 1] << 8 | a[..., 2] for a in A]
    c, n = np.unique(np.concatenate([a.ravel()[::7] for a in A] + [A[0].ravel()]), return_counts=True)
    c = np.sort(c[np.argsort(-n)][:254])
    rgb = np.stack([c >> 16, c >> 8 & 255, c & 255], 1).astype(int)

    def indices(a):
        i = np.clip(np.searchsorted(c, a), 0, len(c) - 1)
        for v in np.unique(a[c[i] != a]):
            q = np.array([v >> 16, v >> 8 & 255, v & 255]).astype(int)
            i[a == v] = int(((rgb - q) ** 2).sum(1).argmin())
        return i.astype(np.uint8)
    sal, ant, t, fin = [], None, 0.0, 0
    for a in A:
        i = indices(a)
        t += paso / HZ * 100
        d, fin = round(t) - fin, round(t)
        if ant is not None and (i == ant).all():
            sal[-1][2] += d
            continue
        if ant is None:
            sal.append([i, (0, 0), d])
        else:
            y, z = np.where(i != ant)
            y0, y1, x0, x1 = y.min(), y.max() + 1, z.min(), z.max() + 1
            sal.append([np.where(i == ant, 255, i)[y0:y1, x0:x1].astype(np.uint8), (int(x0), int(y0)), d])
        ant = i
    sal[-1][2] += 100
    pal = [int(v) for p in rgb for v in p] + [0] * (768 - 3 * len(c))
    with open(ruta, "wb") as g:
        for j, (q, o, d) in enumerate(sal):
            im = Image.frombytes("P", (q.shape[1], q.shape[0]), q.tobytes())
            im.putpalette(pal)
            if j == 0:
                g.write(b"GIF89a" + bytes((q.shape[1] & 255, q.shape[1] >> 8, q.shape[0] & 255, q.shape[0] >> 8, 0xF7, 0, 0)) + bytes(pal))
                g.write(b"\x21\xFF\x0BNETSCAPE2.0\x03\x01\x00\x00\x00")
            im.encoderinfo = {}
            for bl in GifImagePlugin.getdata(im, o, duration=max(20, d * 10), disposal=1, transparency=255, include_color_table=False):
                g.write(bl)
        g.write(b";")
    return os.path.getsize(ruta), len(sal)


class Estudio(Juego):
    def __init__(self, **k):
        super().__init__(ciega=False, **k)
        self.rollo = None
        self.dados = []

    def prepara(self, era, **k):
        """Partida nueva con las teclas; deja a mano las direcciones de esa historia."""
        self.empieza(era, **k)
        self.N, self.V = nombres("juego%d" % era), variables("juego%d" % era)
        a = self.N["suma_los_dados"]
        while self.lee(a) != 0xC9 or self.lee(a - 3) != 0x32:           # el `ret` de despues de apuntar la suma
            a += 1
        self.suma = a

    def graba(self):
        self.rollo = []

    def anda(self, n=PASO):
        """Seis cuadros, y una foto. Si por el camino acaban de contarse los dados y hay algo en self.dados, sale eso."""
        fin = self.cuadro + n
        while self.cuadro < fin:
            if not self.dados:
                self.corre(fin - self.cuadro)
                break
            try:
                self.hasta(self.suma, tope=fin - self.cuadro)
            except RuntimeError as e:
                if "no llega" not in str(e):
                    raise
                break
            v = self.dados.pop(0)
            self.z.a = v
            self.pon(self.V["lo_que_ha_salido_o_los_pasos"], v)
        if self.rollo is not None:
            self.rollo.append(self.foto(ya=True))

    def pega(self, *t, n=6, d=24):
        """Aprieta, suelta y espera, grabando."""
        self.tecla(*t)
        for _ in range(n // PASO):
            self.anda()
        self.tecla()
        for _ in range(d // PASO):
            self.anda()

    # ------------------------------------------------------------ la partida, por la memoria
    def ficha(self, **k):
        """Cambia la ficha del que juega (D0C0)."""
        SITIO = dict(hombres=2, mp=3, at=4, df=5, virtud=6, inteligencia=7, fuerza=8, fama=9, arma=0x11, tope=0x1C, tope_mp=0x1D, dados=0x1E, mas=0x1F, avisos=0x22, generales=0x26, visitas=0x2C)
        for q, v in k.items():
            if q == "dinero":
                self.ponw(0xD0CA, v)
            elif q == "vasallos":
                self.pon(0xD0CC, *v)
                self.pon(0xD0E6, len(v))
            elif q == "objetos":
                self.pon(0xD0D2, *v)
            else:
                self.pon(0xD0C0 + SITIO[q], v)

    def ve_a(self, x, y):
        """Lo pone en la casilla de al lado de (x, y), mirando hacia ella, y vuelve a pintar."""
        m = F.mapa(self.era)
        ocupadas = {F.sitio(q) for cual in ("sucesos", "jefes") for _, c in F.casillas(self.era, cual) for q in c}
        lados = [(dx, dy, d) for libre in (True, False) for dx, dy, d in ((0, 1, 0x11), (0, -1, 0x22), (1, 0, 0x44), (-1, 0, 0x88)) if ((x + dx, y + dy) not in ocupadas) == libre]
        for dx, dy, d in lados:
            v = m[(y + dy) * 32 + x + dx]
            if v < 10 and v not in (2, 3, 7, 8, 9):
                break
        else:
            raise ValueError((x, y))
        self.ponw(0xD0D9, (y + dy) * 32 + x + dx)
        self.pon(0xD0DB, d)
        self.repinta()

    def repinta(self):
        self.sigue_en(REPINTA[self.era])
        self.en_espera()
        self.corre(2)

    def como_suceso(self, rutina, **reg):
        """Entra en una rutina como si la hubiera llamado la partida; al volver, acaba el turno."""
        self.z.sp = 0xD7FE
        self.ponw(0xD7FE, self.N["pasa_el_turno"])
        self.sigue_en(self.N[rutina] if isinstance(rutina, str) else rutina, **reg)


REPINTA = {1: 0x40A1, 2: 0x40A7, 3: 0x40A8}
BASE = {}


def base(m, era):
    """La partida recien empezada de cada historia, una vez."""
    if era not in BASE:
        m.repon(BASE[0])
        m.prepara(era)
        BASE[era] = m.guarda(), m.N, m.V, m.suma
    g, m.N, m.V, m.suma = BASE[era]
    m.repon(g)
    m.era, m.rollo, m.dados = era, None, []
    m.en_espera()


def dale(m, cada=84, veces=20, tecla="espacio", fin=None):
    """Aprieta cada tanto; se para al llegar a que otro tire el dado."""
    for _ in range(veces):
        m.pega(tecla, d=cada - 6)
        if fin and fin(m):
            return


# ------------------------------------------------------------------ las escenas
def suceso(era, casilla, dado=(1,), veces=8, cada=84, **ficha):
    """Se pone al heroe junto a la casilla, se tira y sale un 1 (dicho)."""
    def f(m):
        base(m, era)
        m.ficha(**ficha)
        m.ve_a(*casilla)
        m.dados = list(dado)
        m.graba()
        m.anda()
        dale(m, cada=cada, veces=veces)
    return f


def combate(era, enemigo, veces=10, jefe=False, orden=(), **ficha):
    """El programa entra en el combate como si le hubiera salido ese enemigo. orden: teclas antes de cada barra."""
    def f(m):
        base(m, era)
        m.ficha(**ficha)
        m.pon(m.V["como_va_el_combate_0_jefe_1"], 1 if jefe else 0)
        m.repinta()
        m.como_suceso("combate", a=enemigo)
        m.graba()
        for _ in range(16):
            m.anda()
        for t in list(orden) + ["espacio"] * veces:
            m.pega(t, d=24 if t != "espacio" else 78)
            if m.lee(0xCF37) == 3:
                break
    return f


def titulo(m):
    m.repon(ARRANQUE[0])
    m.graba()
    m.hasta(0x40BA, tope=9000)
    for _ in range(340):
        m.anda(4)
    m.paso = 4


def menus(m):
    m.repon(ARRANQUE[0])
    m.hasta_era()
    m.graba()
    for t in ("abajo", "abajo", "abajo", "espacio", "espacio", "espacio", "derecha", "abajo", "espacio"):
        m.pega(t, d=48)
        if t == "espacio":
            for _ in range(14):
                m.anda()


def turno(m):
    """Un turno del jugador y otro del ordenador, tal cual."""
    base(m, 1)
    m.graba()
    for _ in range(6):
        m.anda()
    m.pega("espacio", d=600)


def ciudad(que, era=1, veces=6, orden=(), cola=0, **ficha):
    def f(m):
        base(m, era)
        m.ficha(**ficha)
        c = next(i for i, v in enumerate(F.mapa(era)) if v == 2 and i // 32 > (50 if era == 1 else 60))
        m.ve_a(c % 32, c // 32)
        m.dados = [1]
        m.graba()
        m.anda()
        m.pega("espacio", d=150)
        m.pega("espacio", d=120)                                       # si, entra
        for _ in range(que):
            m.pega("abajo", d=18)
        for t in ("espacio",) + tuple(orden) + ("espacio",) * veces:
            m.pega(t, d=66 if t == "espacio" else 18)
        for _ in range(cola):
            m.anda()
    return f


def final(era, heroe, cuadros):
    """Pone el heroe que gana y entra en la rutina del final con los textos de la historia."""
    def f(m):
        base(m, era)
        m.llama(m.N["pon_los_textos"], a=1)
        m.pon(0xD0C1, heroe)
        m.sigue_en(m.N["final"])
        m.corre(66)
        m.graba()
        for _ in range(cuadros // 8):
            m.anda(8)
        m.paso = 8
    return f


def sonido(m):
    """Con el disco 2 y la S apretada desde que se enciende."""
    m.repon(ARRANQUE[2])
    m.tecla("s")
    m.hasta(0x4070, tope=9000, donde=lambda q: q.lee(0x4115) == 2)
    m.tecla()
    m.graba()
    for _ in range(16):
        m.anda()
    for t in ("abajo", "abajo", "abajo", "espacio", "arriba", "espacio"):
        m.pega(t, d=36)


def giro(m):
    """El programa suelto del disco 3: se pone en 4000 en vez del aviso, y se le deja correr."""
    m.repon(ARRANQUE[3])
    m.hasta(0x4000, tope=9000, donde=lambda q: q.lee(0x4000, 3) == b"\x3e\xff\x32")
    m.pon(0x4000, *M.bytes_de("suelto"))
    m.graba()
    m.hasta(0x4064, tope=9000)
    for _ in range(17):                                                # diecisiete dieciseisavos de vuelta
        m.hasta(0x4078, tope=9000)
        m.corre(2)
        m.rollo.append(m.foto(ya=True))
        m.vuelta = m.cuadro
    c = m.cuadro
    m.hasta(0x4078, tope=9000)
    m.paso = m.cuadro - c


def general(era, cual, **ficha):
    """El programa presenta al general que se le dice; el heroe cumple lo que pide."""
    def f(m):
        base(m, era)
        m.ficha(**ficha)
        m.repinta()
        m.como_suceso("se_presenta", a=cual + 1)
        m.graba()
        for _ in range(12):
            m.anda()
        dale(m, cada=90, veces=7)
    return f


def menu(teclas, era=1, espera=60, **ficha):
    def f(m):
        base(m, era)
        m.ficha(**ficha)
        m.repinta()
        m.graba()
        for t in teclas:
            m.pega(t, d=espera)
    return f


PANG_TONG = 1 + [g["nombre"] for g in F.generales(2)].index("ほうとう")
FUERTE = dict(hombres=80, tope=80, mp=60, tope_mp=60, dados=5, mas=8, df=5)
_J = "el heroe se pone al lado de la casilla y el primer dado saca un 1"
_F = _J + "; lleva 80 hombres, ataque 5D+8 y defensa 5"
ESCENAS = {
    "titulo": (titulo, "nada"),
    "menus": (menus, "nada"),
    "turno": (turno, "nada"),
    "mapa": (menu(("shift", "abajo", "derecha", "espacio") + ("arriba",) * 6 + ("derecha",) * 4, espera=24), "nada"),
    "rio": (suceso(1, (28, 53), (1, 6), veces=8), _J + ", y el del rio un 6"),
    "nieve": (suceso(1, (20, 35), (1, 2), veces=6), _J + ", y el de la nieve un 2"),
    "langostas": (suceso(1, (12, 27), veces=5), _J),
    "tigre": (suceso(1, (27, 56), veces=16, cada=72, **FUERTE), _F),
    "dique": (suceso(1, (28, 51), veces=9, dinero=2000), _J + "; tiene 2000 monedas"),
    "general": (general(1, 0x49, virtud=15, inteligencia=15, fuerza=15, fama=15), "sale el general que se le dice, y las cuatro cualidades valen 15"),
    "combate": (combate(1, 1, veces=9), "sale el enemigo 1"),
    "tactica": (combate(1, 3, veces=5, orden=("derecha", "espacio", "abajo", "espacio"), mp=60, tope_mp=60), "sale el enemigo 3, y el heroe tiene 60 MP"),
    "derrota": (combate(1, 13, veces=8, hombres=3), "sale el enemigo 13, y al heroe le quedan 3 hombres"),
    "plaza": (ciudad(0, hombres=5, dinero=2000), "el heroe se pone junto a una ciudad, con 5 hombres y 2000 monedas"),
    "armas": (ciudad(1, veces=2, orden=("abajo", "abajo"), dinero=2000), "junto a una ciudad, con 2000 monedas"),
    "objetos": (ciudad(2, veces=2, dinero=2000), "junto a una ciudad, con 2000 monedas"),
    "monos": (ciudad(3, veces=8, cola=260, dinero=2000), "junto a una ciudad, con 2000 monedas"),
    "zhang_bao": (suceso(1, (16, 54), veces=14, cada=72, **FUERTE), _F),
    "wang_yun": (suceso(1, (28, 45), veces=12, virtud=6), _J + "; tiene 6 de virtud"),
    "lu_bu_diaochan": (suceso(1, (13, 20), veces=20, avisos=4), _J + "; lleva a Diaochan"),
    "dong_zhuo": (suceso(1, (4, 6), veces=34, cada=66, **dict(FUERTE, hombres=200, tope=200, df=15)), _J + "; lleva 200 hombres, ataque 5D+8 y defensa 15"),
    "final_liu_bei": (final(1, 0, 2000), "se pone que gana Liu Bei"),
    "rio_tan_dilu": (suceso(2, (10, 67), (1,), veces=8, avisos=4), _J + "; lleva a Dilu"),
    "rio_tan": (suceso(2, (10, 67), (1, 2), veces=8), _J + ", y el del rio un 2"),
    "kongming": (suceso(2, (25, 57), veces=12, visitas=3), _J + "; es la tercera visita"),
    "luofeng": (suceso(2, (6, 37), veces=6, vasallos=(PANG_TONG,), hombres=60, tope=60, mp=60, tope_mp=60, at=15, df=6), _J + "; lleva a Pang Tong, y 60 hombres"),
    "ma_chao": (suceso(2, (6, 5), veces=22, cada=72, **FUERTE), _F),
    "final_cao_cao": (final(2, 1, 2000), "se pone que gana Cao Cao"),
    "jieting": (suceso(3, (19, 32), (1, 3), veces=9), _J + ", y el del monte un 3"),
    "carros": (suceso(3, (3, 33), veces=14, cada=72, **FUERTE), _F),
    "zhang_he": (suceso(3, (7, 18), veces=18, cada=72, **dict(FUERTE, hombres=200, tope=200, df=15)), _J + "; lleva 200 hombres, ataque 5D+8 y defensa 15"),
    "creditos": (final(3, 0, 12000), "se pone que gana Kongming"),
    "aviso_sonido": (sonido, "nada: la S apretada al encender con el disco 2"),
    "giro": (giro, "el programa suelto del disco 3, puesto en 4000"),
}


ARRANQUE = {}


def main():
    ruta = sys.argv[1]
    os.makedirs(ruta, exist_ok=True)
    m = Estudio()
    ARRANQUE[0] = BASE[0] = m.guarda()
    for k in (2, 3):
        m.disco(k)
        ARRANQUE[k] = m.guarda()
    for q in sys.argv[2:] or ESCENAS:
        m.paso, m.dados = PASO, []
        ESCENAS[q][0](m)
        t, n = gif(os.path.join(ruta, q + ".gif"), m.rollo, m.paso)
        print("%-22s %4d fotos, %4d KB" % (q, n, t // 1024), flush=True)
        if q == "titulo":
            f = m.rollo[-1]
            f.crop((0, 10, 256, 202)).resize((512, 384), 0).save(os.path.join(ruta, "titulo.png"))
        if "-h" in os.environ.get("HOJA", "-h"):
            hoja(m.rollo).save(os.path.join(M.RAIZ, "work", "e_%s.png" % q))


def hoja(r, n=16):
    """Dieciseis fotos repartidas, para mirarlas de una vez."""
    from PIL import Image
    W = Image.new("RGB", (4 * 192, 4 * 159))
    for i in range(n):
        W.paste(r[min(len(r) - 1, i * len(r) // n)].resize((192, 159)), (i % 4 * 192, i // 4 * 159))
    return W


if __name__ == "__main__":
    main()
