#!/usr/bin/env python3
"""Las letras del juego: el juego de caracteres del MSX japones, con kana de ancho medio. El dakuten va aparte (DE) y el handakuten tambien (DF)."""
import unicodedata

ALTO = "をぁぃぅぇぉゃゅょっ あいうえおかきくけこさしすせそ"                        # 86-9F
BAJO = "たちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわん"                 # E0-FD
TABLA = {0x86 + i: c for i, c in enumerate(ALTO)}
TABLA.update({0xE0 + i: c for i, c in enumerate(BAJO)})
TABLA.update({i: chr(i) for i in range(0x20, 0x7F)})
TABLA.update({0xA0 + i: chr(0xFF60 + i) for i in range(1, 0x40)})
TABLA[0xA0] = " "
OTRAS = dict(zip(range(0x80, 0x86), " 。「」、・"))                               # las de A0-A5, con el bit 5 cambiado
OTRAS[0x90] = "ー"
KATA = {c: unicodedata.normalize("NFKC", c) for c in map(chr, range(0xFF61, 0xFFA0))}


def lee(b, cambia=False):
    """bytes -> texto. Con `cambia`, como en el titulo y el final: empieza en hiragana al reves (bit 5 cambiado) y 5C cambia de silabario."""
    o, x = "", 0x20
    for c in b:
        if c == 0x5C:
            x ^= 0x20
            continue
        if cambia and c >= 0x80:
            c ^= x
        if c in (0xDE, 0xFE):
            o += "\u3099"
        elif c in (0xDF, 0xFF):
            o += "\u309A"
        elif c in OTRAS:
            o += OTRAS[c]
        else:
            o += KATA.get(TABLA.get(c), TABLA.get(c, "{%02X}" % c))
    return unicodedata.normalize("NFC", o)
