"""El juego, ejecutado en nuestro emulador (tools/maquina.c). Hacen falta gcc y las ROM de un MSX2 japones: sin ellas, falla."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as X  # noqa: E402
import formatos as F  # noqa: E402
import modulos as M  # noqa: E402

m = X.Estudio()
X.ARRANQUE[0] = X.BASE[0] = m.guarda()
for _k in (2, 3):
    m.disco(_k)
    X.ARRANQUE[_k] = m.guarda()
m.repon(X.ARRANQUE[0])


def ficha():
    """La ficha del jugador 1 como ha quedado al pasar el turno."""
    return m.lee(0xD000, 48)


def juega(era, casilla, tiradas=(1,), tope=60, **k):
    """Un suceso entero, aceptando todo, hasta que le toca al siguiente."""
    X.base(m, era)
    m.ficha(**k)
    m.ve_a(*casilla)
    m.dados = list(tiradas)
    pasa = m.N["pasa_el_turno"]
    for _ in range(tope):
        m.tecla("espacio")
        fin = llega(pasa, 4)
        m.tecla()
        if fin or llega(pasa, 40):
            break
    else:
        raise AssertionError("no acaba")
    m.corre(3)
    return ficha()


def llega(pasa, n):
    """Como anda(), pero avisa si pasa el turno."""
    fin = m.cuadro + n
    while m.cuadro < fin:
        try:
            p = m.hasta(pasa, *([m.suma] if m.dados else []), tope=max(1, fin - m.cuadro))
        except RuntimeError as e:
            if "no llega" not in str(e):
                raise
            return False
        if p == pasa:
            return True
        v = m.dados.pop(0)
        m.z.a = v
        m.pon(m.V["lo_que_ha_salido_o_los_pasos"], v)
    return False


class ElMapa(unittest.TestCase):
    def test_se_ve_lo_que_hay_en_el_disco(self):
        """Las 48 casillas de alrededor del heroe, contra las baldosas montadas desde el disco, en las tres historias."""
        import numpy as np
        mal = n = 0
        for k, sitios in {1: ((27, 57), (13, 38), (22, 30), (8, 24)), 2: ((15, 70), (24, 50), (10, 27)), 3: ((20, 84), (17, 60), (8, 20))}.items():
            t, mapa = {i: np.asarray(v) for i, v in F.baldosas(k).items()}, F.mapa(k)
            for x, y in sitios:
                X.base(m, k)
                for i in range(1, 4):                                  # los otros tres, donde no se vean
                    m.ponw(0xD019 + 48 * i, 0)
                m.ponw(0xD0D9, 32 * y + x)
                m.repinta()
                m.corre(80)
                f = np.asarray(m.foto())
                for j in range(7):
                    for i in range(7):
                        if (i, j) != (3, 3):
                            a = f[18 + 16 * j:34 + 16 * j, 72 + 16 * i:88 + 16 * i]
                            mal += int((a != t[mapa[(y - 3 + j) * 32 + x - 3 + i]]).any())
                            n += 1
        self.assertEqual((mal, n), (0, 480))


class LosSucesos(unittest.TestCase):
    def test_cada_uno_da_lo_que_dice(self):
        f = juega(1, (27, 56), **X.FUERTE)
        self.assertEqual(f[8], 4)                                      # el tigre: la fuerza de Liu Bei, de 3 a 4
        f = juega(1, (28, 51), dinero=2000)
        self.assertEqual((f[7], f[0xA] | f[0xB] << 8), (5, 1500))      # el dique: inteligencia, y 500 monedas menos
        f = juega(1, (12, 27), hombres=30)
        self.assertEqual(f[2], 15)                                     # las langostas
        f = juega(1, (24, 47))
        self.assertEqual(f[9], 4)                                      # el edicto: la fama
        f = juega(1, (25, 60))
        self.assertEqual((f[0x20], f[0x21]), (0x12, 6))                # el ermitano: dos turnos, y un punto de virtud al acabar

    def test_el_rio(self):
        f = juega(1, (28, 53), (1, 2))
        self.assertEqual((f[0x22] & 1, F.sitio(f[0x19] | f[0x1A] << 8)), (1, (28, 53)))
        f = juega(1, (28, 53), (1, 6))
        self.assertEqual(f[0x22] & 1, 0)

    def test_kongming_a_la_tercera(self):
        for visita, cuantos in ((1, 0), (2, 0), (3, 1)):
            f = juega(2, (25, 57), visitas=visita)
            self.assertEqual(f[0x26], cuantos, visita)
        self.assertEqual(F.generales(2)[f[0x0C] - 1]["nombre"], "しょかつりょう")

    def test_diaochan_y_lu_bu(self):
        f = juega(1, (28, 45), virtud=6)
        self.assertEqual(f[0x22] & 4, 4)
        f = juega(1, (13, 20), avisos=4)
        self.assertEqual((f[0x26], F.generales(1)[f[0x0C] - 1]["nombre"], f[0x22] & 4), (1, "りょふ", 0))

    def test_luofeng_se_lleva_al_primer_general(self):
        f = juega(2, (6, 37), vasallos=(X.PANG_TONG, 5), hombres=80, tope=80, mp=60, tope_mp=60, at=20, df=8)
        self.assertEqual((f[0x26], f[0x0C]), (1, 5))


class LosFallos(unittest.TestCase):
    def test_el_libro_de_medicina_no_da_nada(self):
        X.base(m, 2)
        m.ve_a(28, 42)
        antes = m.lee(0xD0C0, 48)
        f = juega(2, (28, 42))
        self.assertEqual((f[0x11:0x19], f[0x22] & 0x10, f[2:0x11]), (bytes(8), 0, antes[2:0x11]))

    def test_wang_yun_pide_un_seis_justo(self):
        f = juega(1, (28, 45), virtud=8, inteligencia=7, fuerza=9, fama=15)
        self.assertEqual(f[0x22] & 4, 0)

    def test_en_el_norte_los_generales_salen_del_programa_de_sonido(self):
        for k, pagina in ((1, 0x114), (2, 0x113), (3, 0x111)):
            X.base(m, k)
            m.ponw(0xD0D9, 5 * 32 + 10)
            a = m.N["sale_un_general"]
            m.como_suceso(m.N["quizas_un_general"])
            m.z.a = 0
            m.z.pc = m.N["quizas_un_general"] + 6                      # como si el azar hubiera dicho que si
            m.hasta(a)
            self.assertEqual(m.z.c, 3)
            m.hasta(a + 7)
            self.assertEqual(m.z.h << 8 | m.z.l, pagina)

    def test_el_ordenador_solo_usa_la_tactica_que_cura_con_40_mp_justos(self):
        r = {}
        for mp in (40, 60):
            X.base(m, 1)
            m.ficha(mp=mp, hombres=3)
            m.repinta()
            r[mp] = set()
            g = m.guarda()
            for i in range(12):
                m.repon(g)
                m.pon(0xCFAC, i * 37 & 255, i)
                m.pon(m.V["lo_que_quiere_hacer_el_ordenador"], 0)
                m.pon(m.V["la_opcion_senalada"], 0)
                m.llama(m.N["se_cura_en_el_combate"])
                r[mp].add(m.lee(m.V["la_opcion_senalada"]))
        self.assertEqual(r[40], {1})
        self.assertNotIn(1, r[60])


    def test_los_enemigos_no_llegan_a_usar_su_hechizo(self):
        """El hechicero pega con 1D y su hechizo son 3D+1, cuatro de cada cinco veces: en cuarenta golpes, siempre 1D."""
        X.base(m, 1)
        m.ficha(**X.FUERTE)
        m.repinta()
        m.como_suceso("combate", a=10)
        m.hasta(m.N["tu_golpe"], tope=4000)
        g, r = m.guarda(), set()
        for i in range(40):
            m.repon(g)
            m.pon(0xCFAC, i * 53 & 255, i)
            m.sigue_en(m.N["golpe_del_enemigo"])
            m.hasta(m.N["echa_y_suma"], tope=600)
            r.add((m.z.a, m.lee(m.V["los_puntos_fijos"])))
        self.assertEqual(r, {(1, 0)})


class LosSecretos(unittest.TestCase):
    def test_la_prueba_de_sonido_solo_en_el_disco_2(self):
        for disco, tecla, v in ((2, "s", 1), (2, None, 0), (3, "s", 0)):
            m.repon(X.ARRANQUE[disco])
            m.tecla(*([tecla] if tecla else []))
            m.hasta(0x4070, tope=9000, donde=lambda q: q.lee(0x4115) == 2)
            m.tecla()
            self.assertEqual(m.lee(0x4217 if disco == 2 else 0x41E0), v, (disco, tecla))

    def test_el_programa_suelto_gira_una_cara(self):
        X.giro(m)
        f = [r.crop((56, 0, 112, 56)).tobytes() for r in m.rollo]
        self.assertGreater(len(set(f)), 14)

    def test_f1_guarda_y_se_puede_seguir(self):
        X.base(m, 1)
        m.ficha(dinero=1234)
        m.ponw(0xD00A, 1234)
        m.pega("F1", d=60)
        m.pega("espacio", d=600)
        d = m.imagen()[0x591 * 512:0x593 * 512]
        self.assertEqual((d[0xA] | d[0xB] << 8, d[0x106]), (1234, 1))
        self.assertEqual(d[0x108:0x108 + 0xA5], M.bytes_de("juego1")[0x13ED:0x13ED + 0xA5])

    def test_sin_personas_no_hay_creditos(self):
        r = []
        for humanos in (1, 0):
            X.base(m, 3)
            m.pon(0xD0F0, humanos)
            m.sigue_en(m.N["final"])
            m.corre(3300)
            r.append(m.lee(0x7286))
        self.assertEqual(r, [0, 1])                                    # 0: los creditos ya han empezado

    def test_f2_quita_las_pausas(self):
        t = []
        for prisa in (0, 1):
            X.base(m, 1)
            m.pon(0xD0F0, 0)
            m.pon(0xCF55, prisa)
            m.sigue_en(m.N["pide_el_dado"])
            c = m.cuadro
            for _ in range(4):
                m.hasta(m.N["pasa_el_turno"], tope=60000)
                m.corre(1)
            t.append(m.cuadro - c)
        self.assertLess(t[1], t[0] * 0.85)


if __name__ == "__main__":
    unittest.main()
