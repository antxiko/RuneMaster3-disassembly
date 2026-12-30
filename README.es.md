# Rune Master III - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Rune Master III** (ルーンマスター 三国英傑伝, Compile, 1991) para MSX, tres disquetes con diecisiete programas.

- **100 %** del binario explicado: 62.075 bytes de código y 63.877 de datos con nombre; ni un byte sin asignar.
- **52,7 %** de las instrucciones comentadas, 3.563 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los **2.211.840 bytes** de los tres disquetes, explicados tramo a tramo en `src/datos_1.txt` a `src/datos_3.txt`.
- Los tres mapas enteros, con lo que hay en cada casilla: [LOS MAPAS](docs/es/LOS-MAPAS.md). Cómo se juega: [EL JUEGO](docs/es/EL-JUEGO.md).
- Los [enemigos](docs/es/LOS-ENEMIGOS.md), los [94 generales](docs/es/LOS-GENERALES.md) y la [aldea](docs/es/LA-ALDEA.md), con sus números.
- La historia entera y todos los textos, en japonés y traducidos: [LA HISTORIA](docs/es/LA-HISTORIA.md), [LOS TEXTOS](docs/es/LOS-TEXTOS.md).
- Una prueba de sonido escondida, un programa que nadie carga, un regalo que no regala nada y los precios de antes: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).

La web: <https://antxiko.github.io/RuneMaster3-disassembly/es/>
(en inglés: <https://antxiko.github.io/RuneMaster3-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `runemaster3_1.dsk` ... `runemaster3_3.dsk` (sha1 `e5333687...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
