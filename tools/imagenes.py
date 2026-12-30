#!/usr/bin/env python3
"""Los dibujos, sacados de los discos con tools/formatos.py: los tres mapas, las estampas, los heroes, los enemigos, los generales y los objetos.

Uso: imagenes.py <carpeta>"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

LETRA = "C:/Windows/Fonts/segoeuib.ttf"
ROJO, AZUL, VERDE, MORADO, NARANJA, MARRON, NEGRO = (200, 30, 30), (20, 80, 200), (10, 120, 40), (120, 30, 150), (200, 100, 0), (110, 70, 30), (40, 40, 40)
# cada suceso: letra, color, en castellano, en ingles
SUCESOS = {
    "suceso_ciruelas": ("c", VERDE, "Ciruelos", "Plum trees"), "suceso_rio": ("r", AZUL, "Río revuelto: 1 o 6", "Rough river: 1 or 6"), "suceso_enfermedad": ("e", MARRON, "Enfermedad", "Disease"), "suceso_langostas": ("l", MARRON, "Langostas", "Locusts"),
    "suceso_edicto": ("i", MORADO, "Edicto: fama", "Edict: fame"), "suceso_tigre": ("t", NARANJA, "Tigre: fuerza", "Tiger: strength"), "suceso_dique": ("d", NARANJA, "Dique: inteligencia", "Dyke: intelligence"), "suceso_ermitano": ("z", MORADO, "Ermitaño: virtud", "Hermit: virtue"),
    "suceso_nieve": ("n", AZUL, "Ventisca: 6", "Blizzard: 6"), "suceso_libro": ("h", MORADO, "Hua Tuo", "Hua Tuo"), "suceso_campo_de_batalla": ("b", MARRON, "Campo de batalla", "Battlefield"), "suceso_voluntarios": ("v", VERDE, "Voluntarios", "Volunteers"),
    "suceso_dilu": ("D", VERDE, "El caballo Dilu", "The horse Dilu"), "suceso_piedras": ("p", MARRON, "Desprendimiento", "Rockslide"), "barranco_de_luofeng": ("L", MARRON, "Cuesta de Luofeng", "Luofeng Slope"), "suceso_rio_tan": ("T", AZUL, "Río Tan", "Tan stream"),
    "cabana_de_kongming": ("K", VERDE, "Cabaña de Kongming", "Kongming's hut"), "aviso_de_ma_chao": ("!", NEGRO, "Aviso: a Jiameng", "News: to Jiameng"), "carros_de_hierro": ("X", ROJO, "Carros de hierro", "Iron chariots"), "suceso_jieting": ("J", AZUL, "Jieting: 1 o 6", "Jieting: 1 or 6"),
    "suceso_wang_yun": ("W", VERDE, "Casa de Wang Yun", "Wang Yun's house"),
}
JEFES = {"jefe_cheng_yuanzhi": "Cheng Yuanzhi", "jefe_zhang_bao": "Zhang Bao", "jefe_hua_xiong": "Hua Xiong", "jefe_lu_bu": "Lü Bu", "jefe_li_ru": "Li Ru", "jefe_dong_zhuo": "Dong Zhuo", "jefe_yang_huai": "Yang Huai", "jefe_yan_yan": "Yan Yan", "jefe_zhang_ren": "Zhang Ren", "jefe_li_yan": "Li Yan",
         "jefe_ma_chao": "Ma Chao", "jefe_liu_zhang": "Liu Zhang", "jefe_han_de": "Han De", "jefe_ma_zun": "Ma Zun", "jefe_cui_liang": "Cui Liang", "jefe_jiang_wei": "Jiang Wei", "jefe_xiahou_mao": "Xiahou Mao", "jefe_zhang_he": "Zhang He", "jefe_yueji": "Yue Ji", "jefe_hao_zhao": "Hao Zhao",
         "jefe_cao_zhen": "Cao Zhen", "jefe_sima_yi": "Sima Yi", "jefe_sima_shi_y_sima_zhao": "Sima Zhao, Sima Shi"}


def rutinas(k):
    import re
    import modulos as M
    r = {}
    with open(os.path.join(M.RAIZ, "src", "juego%d.notes" % k), encoding="utf-8") as f:
        for ln in f:
            q = re.match(r"L 0x([0-9A-F]{4}) (\w+)", ln)
            if q:
                r[int(q[1], 16)] = q[2]
    return r


def puntos(k):
    """[(casilla, letra, color, castellano, ingles)]; los jefes, numerados de abajo arriba por el camino."""
    N, r = rutinas(k), []
    salida = F.w("titulo", F.w("titulo", 0x4C00 + 2 * k) + 0x19)
    r.append((F.sitio(salida), "S", VERDE, "Salida", "Start"))
    m = F.mapa(k)
    r += [((i % 32, i // 32), "C", NEGRO, "Ciudad", "Village") for i, v in enumerate(m) if v == 2 and i != salida]
    r += [((i % 32, i // 32), ">", NEGRO, "Puerta: se cruza la muralla", "Gate: through the wall") for i, v in enumerate(m) if v == 3]
    r += [(F.sitio(a), "?", NARANJA, "Cruce: hay que sacar...", "Fork: you must roll...") for a, _ in F.cruces(k, "cruce")]
    for cual in ("sucesos", "jefes"):
        for a, c in F.casillas(k, cual):
            n = N[a]
            for p in c:
                if n in SUCESOS:
                    r.append((F.sitio(p), *SUCESOS[n]))
                else:
                    r.append((F.sitio(p), None, ROJO, JEFES[n], JEFES[n]))
    o = []
    orden = ORDEN_JEFES[k]
    for p, x, col, e, g in r:
        o.append((p, str(orden.index(e) + 1) if x is None else x, col, e, g))
    return o


ORDEN_JEFES = {1: ["Cheng Yuanzhi", "Zhang Bao", "Hua Xiong", "Lü Bu", "Li Ru", "Dong Zhuo"], 2: ["Yang Huai", "Yan Yan", "Zhang Ren", "Li Yan", "Ma Chao", "Liu Zhang"],
               3: ["Han De", "Ma Zun", "Cui Liang", "Jiang Wei", "Xiahou Mao", "Yue Ji", "Hao Zhao", "Cao Zhen", "Zhang He", "Sima Yi", "Sima Zhao, Sima Shi"]}


def mapa(k):
    from PIL import Image
    t, m = F.baldosas(k), F.mapa(k)
    im = Image.new("RGB", (512, len(m) // 2))
    for i, c in enumerate(m):
        im.paste(t.get(c, t[0]), (i % 32 * 16, i // 32 * 16))
    return im


def anotado(k, im, es):
    from PIL import Image, ImageDraw, ImageFont
    z, der = 2, 380
    g = im.resize((im.width * z, im.height * z), 0)
    h = Image.new("RGB", (g.width + der, g.height), (24, 24, 32))
    h.paste(g, (0, 0))
    f, f2 = ImageFont.truetype(LETRA, 20), ImageFont.truetype(LETRA, 26)
    d = ImageDraw.Draw(h)
    d.text((g.width + 20, 20), "Qué hay en cada casilla" if es else "What is in each space", fill=(255, 255, 255), font=f2)
    y, visto = 74, set()
    P = puntos(k)
    for (cx, cy), x, col, e, i in P:
        px, py = cx * 16 * z + 16, cy * 16 * z + 16
        d.ellipse((px - 15, py - 15, px + 15, py + 15), fill=col, outline=(255, 255, 255), width=2)
        d.text((px, py - 1), x, fill=(255, 255, 255), font=f, anchor="mm")
    for _, x, col, e, i in sorted(P, key=lambda q: (q[2] == ROJO, int(q[1]) if q[1].isdigit() else 0)):
        if (x, e) not in visto:
            visto.add((x, e))
            d.ellipse((g.width + 20, y, g.width + 54, y + 34), fill=col, outline=(255, 255, 255), width=2)
            d.text((g.width + 37, y + 16), x, fill=(255, 255, 255), font=f, anchor="mm")
            d.text((g.width + 66, y + 3), e if es else i, fill=(235, 235, 235), font=f)
            y += 46
    return h


def cara(k, piezas, _c={}):
    """Como 465E: pelo, ojos, nariz y boca, cada uno de su trozo de la lamina. La nariz se pinta sin tapar con el color 0."""
    import numpy as np
    from PIL import Image
    if k not in _c:
        _c[k] = F.imagen(F.dibujo(k, {1: 0x041, 2: 0x05E, 3: 0x05E}[k]), F.de_la_era(k))
    L, o = _c[k], Image.new("RGB", (24, 32))
    # cuantas por fila, lo que baja cada fila, linea de la primera, columna de la primera, ancho, alto, y donde va
    for v, (n, paso, y, x0, an, al, x, yd) in zip(piezas, ((6, 0x18, 0, 0, 24, 22, 0, 0), (6, 8, 0x30, 0x30, 16, 6, 4, 12), (9, 4, 0x48, 0, 16, 4, 4, 18), (6, 10, 0x50, 0, 24, 10, 0, 22))):
        for _ in range(2):
            if v >= n:
                v, y = v - n, y + paso
        t = L.crop((x0 + v * an, y, x0 + v * an + an, y + al))
        q = Image.fromarray((np.asarray(t).any(-1) * 255).astype("uint8")) if al == 4 else None
        o.paste(t, (x, yd), q)
    return o


def guarda(im, car, nom, k=1):
    if k > 1:
        im = im.resize((im.width * k, im.height * k), 0)
    if im.width * im.height > 400000:
        im = im.convert("P", palette=1, colors=256)
    im.save(os.path.join(car, nom), optimize=True)


ESTAMPAS = {                                                            # de cada historia, las suyas: (lamina, cual, fichero)
    1: {8: ("qingzhou", "tiemen", "sishui"), 10: ("hulao", "lu_bu_casado", "luoyang"), 11: ("li_ru", "wang_yun_casa", "diaochan"), 12: ("changan", "dong_zhuo_rie", "tropas"), 13: ("final_1_0", "final_1_1"), 14: ("final_1_2", "final_1_3"),
        0: ("rio", "enfermedad", "emboscada"), 1: ("nieve", "batalla", "voluntarios"), 2: ("langostas", "hua_tuo", "edicto"), 3: ("general", "ermitano", "ciruelos"), 4: ("aldeano",)},
    2: {9: ("rio_tan_1", "piedras", "cabana"), 10: ("kongming_casa", "puerta_shu", "luofeng"), 11: ("ba", "luocheng", "zhang_ren"), 12: ("mianzhu", "mensajero", "jiameng"), 13: ("chengdu", "dilu"), 14: ("final_2_0", "final_2_1"), 15: ("final_2_2", "final_2_3")},
    3: {11: ("fengming", "tianshui", "anding"), 12: ("nanan", "paso", "zhang_he_paso"), 13: ("carros_1", "yueji_1", "chencang"), 14: ("jieting_1", "fuego", "cao_zhen_1"), 15: ("wuzhang", "sima_yi_vencido", "changan_3"), 16: ("hijos_vencidos",), 17: ("final_3_0", "final_3_1"), 18: ("final_3_2", "final_3_3")},
}


def main(car):
    from PIL import Image
    os.makedirs(car, exist_ok=True)
    for k in F.ERAS:
        im = mapa(k)
        guarda(im, car, "mapa_%d.png" % k)
        for es in (True, False):
            a, n = anotado(k, im, es), "mapa_%d_sitios%s" % (k, "" if es else "_en")
            guarda(a, car, n + ".png")
            guarda(a.resize((a.width // 2, a.height // 2), Image.LANCZOS), car, n + "_peq.png")
        p, m = F.de_la_era(k), "juego%d" % k
        lam = lambda i: F.imagen(F.dibujo(k, F.w(m, F.DE[k]["escenas"] + 3 * i)), p)          # noqa: E731,B023
        for i, ns in ESTAMPAS[k].items():
            es = F.escenas(lam(i))
            for j, n in enumerate(ns):
                guarda(es[j], car, "estampa_%s.png" % n, 2)
        for i, q in enumerate(F.enemigos(k)):
            if k == 1 or q["nombre"] not in {x["nombre"] for x in F.enemigos(1)} and q["nombre"] not in ("ひとくいとら", "ならずもの"):
                guarda(F.retratos(lam(q["escena"]))[q["lugar"]], car, "enemigo_%d_%02d.png" % (k, i + 1), 2)
        for j, s in enumerate(((0x100, 0x11A) if k == 1 else (0x2CF, 0x2E9))):
            h = F.imagen(F.dibujo(k, s), p)
            for i in range(2):
                f = Image.new("RGB", (224, 56))
                f.paste(h.crop((0, 56 * i, 224, 56 * i + 56)), (0, 0))
                guarda(f, car, "heroe_%d_%d.png" % (k, 2 * j + i), 2)
        if k == 1:
            for i, g in enumerate(F.generales(k)):
                guarda(cara(k, g["cara"]), car, "general_%02d.png" % (i + 1), 2)
        t = F.imagen(F.dibujo(k, 0x135 if k == 1 else 0x030), p)
        if k == 1:
            guarda(t, car, "letras.png", 2)
            for i in range(13):
                guarda(t.crop((8 * (i + 1), 48, 8 * (i + 1) + 8, 56)), car, "objeto_%02d.png" % (i + 1), 4)
    c = F.imagen(F.dibujo(1, 0x140), F.de_la_era(1))
    for i, n in enumerate(("objetos", "armas", "monos")):
        guarda(c.crop((56 * i, 0, 56 * i + 56, 112)), car, "tienda_%s.png" % n, 2)
    a = F.imagen(F.dibujo(1, 0x156), F.de_la_era(1)).crop((0, 0, 224, 112))
    b = F.imagen(F.dibujo(2, 0x156), F.de_la_era(1)).crop((0, 0, 224, 112))
    guarda(a, car, "arboles.png", 2)
    guarda(b, car, "arboles_antes.png", 2)
    print(len(os.listdir(car)), "ficheros")


if __name__ == "__main__":
    main(sys.argv[1])
