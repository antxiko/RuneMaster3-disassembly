"""Lo que dicen los listados y las tablas, comprobado contra los discos. Sin numpy ni PIL ni emulador."""
import glob
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import modulos as M  # noqa: E402
import plano as P  # noqa: E402

ASM = {}
for _m in M.MOD:
    with open(os.path.join(RAIZ, "src", _m + ".asm"), encoding="utf-8") as _f:
        ASM[_m] = _f.read()


def rutina(k, n):
    """El trozo de listado que va desde una etiqueta hasta la siguiente con nombre."""
    t = ASM["juego%d" % k]
    i = t.index("\n%s:" % n)
    return t[i:t.index("\nsuceso_", i + 5) if "\nsuceso_" in t[i + 5:] else None]


class LosListados(unittest.TestCase):
    def test_los_bytes_de_datos_son_los_del_disco(self):
        for m, t in ASM.items():
            b, org = M.bytes_de(m), M.org(m)
            for tipo, vals, a in re.findall(r"(?m)^\tdef([bw]) ([^;]+?)\s*; ([0-9a-f]{4})", t):
                x = b"".join(int(v[:-1], 16).to_bytes(1 if tipo == "b" else 2, "little") for v in vals.split(","))
                a = int(a, 16) - org
                self.assertEqual(x, b[a:a + len(x)], (m, hex(a + org)))

    def test_al_menos_el_40_por_ciento_en_cada_listado(self):
        for m, t in ASM.items():
            i = re.findall(r"(?m)^\t(?!def|org)([^;]+);([0-9a-f]{4})(.*)$", t)
            self.assertGreaterEqual(sum(";" in x[2] for x in i) / len(i), 0.40, m)

    def test_toda_rutina_a_la_que_se_llama_tiene_nombre(self):
        for m, t in ASM.items():
            self.assertNotRegex(t, r"\bcall (?:\w+,)?L_[0-9A-F]{4}\b", m)

    def test_ningun_comentario_cita_el_texto_de_otra_lista(self):
        """En lo que pasa en cada historia estan cargados sus textos; fuera, los comunes."""
        zona = {1: (0x5005, 0x51FF), 2: (0x50BA, 0x54A6), 3: (0x5149, 0x553F)}
        for k, (a, z) in zona.items():
            T = {}
            for q in ("comunes", "historia%d" % k):
                with open(os.path.join(RAIZ, "tools", "textos", q + ".txt"), encoding="utf-8") as f:
                    T[q] = [ln.split("|")[1] for ln in f]
            n = 0
            for d, i, x in re.findall(r";([0-9a-f]{4})   ; texto ([0-9A-F]{2}): (.{12})", ASM["juego%d" % k]):
                q = "historia%d" % k if a <= int(d, 16) < z else "comunes"
                self.assertTrue(T[q][int(i, 16)].startswith(x), (k, d))
                n += 1
            self.assertGreater(n, 70)


class LosDiscos(unittest.TestCase):
    def test_ni_un_byte_sin_explicar(self):
        for k in F.ERAS:
            t = P.tramos(k)
            self.assertEqual([x for x in t if x[2] == "SIN EXPLICAR"], [])
            self.assertEqual(sum(z - a for a, z, _, _ in t), 737280)

    def test_los_nombres(self):
        self.assertEqual([d[3:6] for d in M.D], [b"r31", b"r32", b"r33"])
        self.assertEqual(M.D[0][7 * 512 + 3:7 * 512 + 11], b"compile2")
        self.assertIn(b"89/10/13-pochi", M.bytes_de("disco"))

    def test_nadie_carga_la_ciudad_de_antes_ni_el_programa_suelto(self):
        for m in ("juego2", "juego3", "aviso2", "aviso3"):
            for s in (0x166, 0x500):
                self.assertNotIn("ld hl,%05xh" % s, ASM[m])

    def test_los_precios_de_antes(self):
        p = [[F.w("ciudad1", 0x8562 + 2 * i) for i in range(6)], [F.w("ciudad2", 0x8519 + 2 * i) for i in range(6)]]
        self.assertEqual(p, [[100, 300, 600, 1000, 1500, 2500], [300, 800, 1200, 2000, 3200, 4500]])


class LasTablas(unittest.TestCase):
    def test_los_mapas(self):
        self.assertEqual([len(F.mapa(k)) for k in F.ERAS], [2048, 2560, 3072])
        self.assertEqual([F.mapa(k).count(2) for k in F.ERAS], [16, 15, 12])

    def test_los_sucesos_estan_en_el_camino(self):
        fuera = []
        for k in F.ERAS:
            m, n = F.mapa(k), 0
            for cual in ("sucesos", "jefes"):
                for _, c in F.casillas(k, cual):
                    for p in c:
                        fuera += [(k, F.sitio(p))] * (not (m[p] < 10 or m[p] == 0x11))
                        n += 1
            self.assertEqual(n, {1: 53, 2: 77, 3: 117}[k])
        self.assertEqual(fuera, [(2, (25, 67))])                       # un ermitano, en medio del bosque

    def test_la_zona_del_norte_se_sale_de_la_lista(self):
        for k in F.ERAS:
            a = F.DE[k]["zonas"]
            m = "juego%d" % k
            self.assertEqual(F.w(m, a), a + 6)                         # tres direcciones, y ya empieza la primera lista
            self.assertLess(F.w(m, a + 6), 0x200)                      # la cuarta no es una direccion de aqui

    def test_enemigos_y_generales(self):
        self.assertEqual([len(F.enemigos(k)) for k in F.ERAS], [29, 27, 34])
        g = [F.generales(k) for k in F.ERAS]
        self.assertEqual(g[0], g[1])
        self.assertEqual(g[1], g[2])
        self.assertEqual((len(g[0]), g[0][0x5C]["nombre"], g[0][0x55]["nombre"], g[0][0x5D]["nombre"]), (94, "りょふ", "しょかつりょう", "きょうい"))

    def test_nadie_pone_el_aviso_4(self):
        for m in ("juego1", "juego2", "juego3", "ciudad1"):
            t = ASM[m]
            for q in re.finditer(r"ld hl,0d0e2h[^\n]*\n(\tset (\d),\(hl\))", t):
                self.assertNotEqual(q[2], "4", m)
            self.assertNotRegex(t, r"set 4,\(i[xy]\+022h\)")

    def test_el_libro_solo_se_dice(self):
        for k in (1, 2, 3):
            t = ASM["juego%d" % k]
            i = t.index("\nsuceso_libro:")
            r = t[i:t.index("jp borra_el_suceso", i)]
            self.assertNotRegex(r, r"0d0d|0d0e2|suma_una")

    def test_sonidos_que_nadie_pide(self):
        for m, t in ASM.items():
            self.assertNotRegex(t, r"(?m)^\tld a,0(?:0a|16|17|19|1c|1d)h\s[^\n]*\n\t(?:call|jp) (?:0c872h|00fc3h|suena)\b", m)

    def test_la_salida_y_los_cuatro_heroes(self):
        for k in F.ERAS:
            a = F.w("titulo", 0x4C00 + 2 * k)
            f = [F.b("titulo", a + 48 * i, 48) for i in range(4)]
            self.assertEqual([x[0] for x in f], [1, 2, 3, 4])
            self.assertEqual(len({x[0x19:0x1B] for x in f}), 1 if k < 3 else 4)


if __name__ == "__main__":
    unittest.main()
