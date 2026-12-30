#!/usr/bin/env python3
"""Llevar el juego a donde haga falta. Hasta la partida se llega con las teclas; lo demas se pone en la memoria, y se dice."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import modulos as M  # noqa: E402
from maquina import Maquina  # noqa: E402


class Juego(Maquina):
    puesto = 1

    def __init__(self, disco=1, **k):
        super().__init__(disco=M.D[disco - 1], **k)
        self.puesto = disco

    def disco(self, n):
        if n != self.puesto:
            self.mete(M.D[n - 1])
            self.puesto = n

    def guarda(self, ligero=False):
        return super().guarda(ligero), self.puesto

    def repon(self, g):
        super().repon(g[0])
        self.puesto = g[1]

    def pulsa(self, *t, n=4, d=12):
        self.tecla(*t)
        self.corre(n)
        self.tecla()
        self.corre(d)

    # ------------------------------------------------------------ del encendido a la partida, con las teclas
    def hasta_era(self):
        """El menu de las tres eras."""
        self.hasta(0x40BA, tope=9000)
        self.corre(60)
        self.hasta(0x41A9, tope=4000)
        self.corre(20)
        self.tecla("espacio")
        self.hasta(0x4270, tope=4000)
        self.tecla()
        self.corre(12)

    def empieza(self, era=1, humanos=1, quien=0):
        """Partida nueva. era: 1 a 3 (y su disco); quien: 0 a 3, el heroe del primer jugador."""
        self.hasta_era()
        for _ in range(era - 1):
            self.pulsa("abajo", d=40)
        self.disco(era)
        self.pulsa("espacio")
        self.hasta(0x42E7, tope=2000)
        self.corre(20)
        self.pulsa("espacio")
        self.hasta(0x4341, tope=2000)
        self.corre(20)
        for _ in range(humanos - 1):
            self.pulsa("abajo", d=40)
        self.pulsa("espacio")
        self.hasta(0x4439, tope=3000)
        self.corre(20)
        for j in range(humanos):
            if j == 0:
                if quien & 1:
                    self.pulsa("derecha", d=16)
                if quien & 2:
                    self.pulsa("abajo", d=16)
            elif j:
                self.pulsa("derecha" if j & 1 else "abajo", d=16)
            self.pulsa("espacio", d=20)
        self.era = era
        self.hasta(ESPERA[era][0], tope=9000)
        self.corre(4)
        self.en_espera()

    def en_espera(self, tope=20000):
        """Parado donde el turno espera el dado, fuera de la interrupcion."""
        self.hasta(ESPERA[self.era][0], tope=tope)

    def llama(self, rutina, tope=20000, **reg):
        """Llama a una rutina del juego y espera a que vuelva."""
        v = self.z.pc
        self.z.sp -= 2
        self.ponw(self.z.sp, v)
        self.sigue_en(rutina, **reg)
        sp = self.z.sp
        self.hasta(v, tope=tope, donde=lambda m: m.z.sp == sp + 2)
        self.z.iff = 2                                                 # la de los sectores vuelve con la interrupcion cerrada: la abre la siguiente orden al VDP

    def sigue_en(self, rutina, **reg):
        """Sigue por ahi, sin volver."""
        for r, x in reg.items():
            setattr(self.z, r, x)
        self.z.pc = rutina


# donde espera una tecla el turno, y donde empieza el turno de uno, en cada era
ESPERA = {1: (0x4148, 0x4090), 2: (0x414E, 0x4096), 3: (0x414F, 0x4097)}
