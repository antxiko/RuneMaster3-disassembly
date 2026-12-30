#!/usr/bin/env python3
"""Las musicas y los efectos, tocados por el propio programa de sonido del juego (src/musica1.asm, musica2.asm y musica3.asm): se pone en la memoria del emulador, se le pide cada
sonido con su numero y se apunta lo que escribe en los chips. tools/fmsynth.c lo sintetiza. Sin FM suena el PSG solo; con MSX-MUSIC, el YM2413 y el PSG.

Uso: sonidos.py <carpeta> psg|fm [numero ...]
"""
import os
import struct
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import modulos as M  # noqa: E402
from maquina import CUADRO, GCC, Maquina  # noqa: E402

SALIDA = 44100
EXE, FUENTE = os.path.join(RAIZ, "work", "fmsynth.exe"), os.path.join(AQUI, "fmsynth.c")
GANANCIA = {False: (1.43, 0.90), True: (0.75, 0.90)}     # PSG solo; PSG y FM juntos
FICHAS, LARGO, VOCES = 0x3D62, 0x28, 14
TABLA = 0x16DB                                                         # donde empieza cada sonido
PREPARA, PIDE = 0x0EB7, 0x0FC3
SOLO = (0x03, 0x0D)                                                    # los que cambian de un disco a otro: la musica del mapa y la del final


def lista():
    """[(numero, motor)]. Los numeros son los mismos en los tres discos; el 1 y el 2 solo estan en el primero."""
    return [(n, "musica1") for n in range(1, 31)] + [(n, "musica%d" % k) for k in (2, 3) for n in SOLO]


def bytes_del(n, motor):
    """La partitura de un sonido, con las direcciones contadas desde su principio, para comparar la de un disco con la de otro."""
    b = M.bytes_de(motor)
    v = [b[TABLA - 0x100 + 2 * i] | b[TABLA - 0xFF + 2 * i] << 8 for i in range(31)]
    return b[v[n] - 0x100:v[n + 1] - 0x100]


def prepara(fm, motor):
    """La maquina parada en un bucle vacio que llama una vez por cuadro al programa de sonido, como hace el juego."""
    m = Maquina(fm=fm)
    m.hasta(0x4075, tope=9000)
    m.z.iff = 0
    m._a8.value, m._ff.value = 0xFF, 0                                 # la RAM tambien en la pagina 0
    m.pon(0x0100, *M.bytes_de(motor))
    m.pon(0x0038, 0xF5, 0xDB, 0x99, 0xF1, 0xFB, 0xC9)                  # la interrupcion, sin nada mas
    m.pon(0xF100, 0xFB, 0x76, 0xCD, 0x00, 0x01, 0x18, 0xF9)
    m.z.sp = 0xF0EE
    m.ponw(0xF0EE, 0xF100)
    m.z.a, m.z.pc = 0x80 if fm else 0, PREPARA
    m.corre(3)
    return m


def pide(m, n):
    m.hasta(0xF102)
    m.z.sp = 0xF0EE
    m.ponw(0xF0EE, 0xF100)
    m.z.a, m.z.pc = n, PIDE


def estado(m):
    """Por donde va la partitura de cada voz en marcha."""
    f = m.lee(FICHAS, LARGO * VOCES)
    return bytes(f[LARGO * i + k] if f[LARGO * i] else 0 for i in range(VOCES) for k in (0, 7, 8, 13, 14))


def vuelta_de(e):
    """(cuadro en que todas las voces han dado una vuelta entera, cuanto dura la de cada una, en segundos). Se mira por donde va la partitura, no los
    cuadros: el tempo lleva fracciones y las notas no duran siempre lo mismo. Cada voz da vueltas por su cuenta."""
    largos, fin = set(), 0
    for v in range(VOCES):
        x = [(t, q[5 * v + 1:5 * v + 3]) for t, q in enumerate(e) if q[5 * v] and (t == 0 or e[t - 1][5 * v + 1:5 * v + 3] != q[5 * v + 1:5 * v + 3])]
        if not e[-1][5 * v]:
            continue
        d = [w for _, w in x]
        n = len(d)
        lejos = next((i for i, (t, _) in enumerate(x) if t > len(e) - 60 * 150), 0)     # se tiene que cumplir en los dos minutos y medio ultimos
        p = next((p for p in range(1, n // 2) if n - 2 * p >= 0 and d[min(lejos, n - 2 * p) + p:] == d[min(lejos, n - 2 * p):n - p]), None)
        if p is None:
            return None
        i = n - 1 - p
        while i >= 0 and d[i] == d[i + p]:
            i -= 1
        fin = max(fin, x[i + 1 + p][0])
        largos.add(round((x[i + 1 + p][0] - x[i + 1][0]) / 59.92))
    return fin, sorted(largos)


def toca(m, n, musica):
    m.sonidos()
    ini = m.reloj
    pide(m, n)
    m.corre(2)
    ev, e = m.sonidos(), []
    while len(e) < (60 * int(os.environ.get("TOPE", 360)) if musica else 60 * 8):
        m.corre(1)
        ev += m.sonidos()
        e.append(estado(m))
        if not any(e[-1][5 * i] for i in range(VOCES)):
            break
    v = vuelta_de(e) if musica and any(e[-1]) else None
    k = 2 + (v[0] if v else len(e))
    fin = k * CUADRO
    return [(c - ini, r, x) for c, r, x in ev if 0 <= c - ini <= fin], k, v


def sintetiza(ev, cuadros, fm):
    import numpy as np
    ent, sal = (os.path.join(RAIZ, "work", "fm_%s_%d.bin" % (q, os.getpid())) for q in ("ev", "sal"))
    with open(ent, "wb") as f:
        for c, r, v in ev:
            if r < 0x100 and r > 13:
                continue
            f.write(struct.pack("<IBBBB", c // 72, r >> 8, r & 0xFF, v, 0))
    gp, gf = GANANCIA[fm]
    subprocess.check_call([EXE, ent, sal, str(int(cuadros * CUADRO / 72))], env=dict(os.environ, FM_GPSG=str(gp), FM_GFM=str(gf)))
    x = np.fromfile(sal, dtype=np.int16).astype(float)
    os.remove(ent), os.remove(sal)
    return x


def mp3(x, ruta, kb):
    import lameenc
    import numpy as np
    pico = np.max(np.abs(x)) if len(x) else 0
    if pico > 32000:
        x = x * (32000 / pico)
    e = lameenc.Encoder()
    e.set_bit_rate(kb), e.set_in_sample_rate(SALIDA), e.set_channels(1), e.set_quality(2)
    with open(ruta, "wb") as f:
        f.write(e.encode(x.astype(np.int16).tobytes()) + e.flush())
    return os.path.getsize(ruta), pico


def compila():
    if not os.path.exists(EXE) or os.path.getmtime(EXE) < os.path.getmtime(FUENTE):
        subprocess.check_call([GCC, "-O2", "-o", EXE, FUENTE, "-lm"], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))


def main(carpeta, fm, cuales):
    compila()
    os.makedirs(carpeta, exist_ok=True)
    todos, base = lista(), {}
    m = None
    for n, q in [x for x in todos if not cuales or x[0] in cuales]:
        if q not in base:                                              # una sola maquina por proceso: el motor se cambia en la memoria
            if m is None:
                m = prepara(fm, q)
                base[q] = m.guarda()
            else:
                m.repon(next(iter(base.values())))
                m.hasta(0xF102)
                m.z.iff = 0
                m.pon(0x0100, *M.bytes_de(q))
                m.z.sp = 0xF0EE
                m.ponw(0xF0EE, 0xF100)
                m.z.a, m.z.pc = 0x80 if fm else 0, PREPARA
                m.corre(3)
                base[q] = m.guarda()
        m.repon(base[q])
        musica = n < 0x10 or n == 0x1E
        ev, k, vuelta = toca(m, n, musica)
        tonos = sum(1 for _, r, v in ev if 0x120 <= r < 0x129 and v & 16), sum(1 for _, r, v in ev if r in (8, 9, 10) and v & 31)
        if not sum(tonos) or fm and not tonos[0]:
            print("%02X no suena" % n if not sum(tonos) else "%02X no usa el FM" % n, flush=True)
            continue
        nom = "%s_%02x%s_%s.mp3" % ("musica" if musica else "efecto", n, "_disco%s" % q[-1] if n in SOLO else "", "fm" if fm else "psg")
        b, pico = mp3(sintetiza(ev, k + 30, fm), os.path.join(carpeta, nom), 64 if fm else 48)
        print("%s: %.1f s, %s, notas FM y PSG %s, pico %d, %d bytes" % (nom, k / 59.92, "vuelta de %s s" % "/".join(map(str, vuelta[1])) if vuelta else "se acaba" if k < (21600 if musica else 480) else "cortado", tonos, pico, b), flush=True)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:3] == ["fm"], [int(x, 16) for x in sys.argv[3:]])
