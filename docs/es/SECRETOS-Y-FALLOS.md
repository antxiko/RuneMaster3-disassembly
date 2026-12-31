# Secretos y fallos

Todo lo de esta página está leído en el programa y, donde se dice, comprobado ejecutándolo.

## La prueba de sonido escondida

**Enciende el MSX con el segundo disco puesto y la tecla S apretada.** En vez del aviso de «mete el disco 1» sale una lista con las quince músicas. Arriba y abajo para elegir, la barra para tocar y SHIFT para callar.

![la prueba de sonido](../imagenes/aviso_sonido.gif)

Con el disco 3 no funciona: ni siquiera mira la tecla. Lo hemos probado con los dos (`prueba_de_sonido` 0x41E9, en `src/aviso2.asm`).

## El programa que nadie carga

En el tercer disco, sector 500, hay un programa que no es de la partida. **Coge la cara de Kongming y la hace girar sin parar.** Lleva su propia tabla de senos y usa la biblioteca del juego. No lo carga nadie: parece una prueba de alguien del equipo que se quedó en el disco.

![la cara que gira](../imagenes/giro.gif)

Lo que gira cada punto está en `gira` 0x4253, en `src/suelto.asm`.

*Para verlo lo hemos puesto nosotros en la memoria. En la pantalla está además la lámina de la que sale la cara.*

## Los enemigos no saben usar sus hechizos

Cada enemigo lleva apuntado un hechizo y cada cuánto lo lanza. El programa tira el azar, carga los dados del hechizo... y **en la línea siguiente carga encima los del ataque normal** (64DB y 64DE en el primer disco). Pasa en los tres discos. Hemos hecho pegar cuarenta veces al hechicero, que debería lanzarlo cuatro de cada cinco veces: ninguna (`golpe_del_enemigo` 0x64BA).

## El Libro de Medicina no te da nada

![Hua Tuo](../imagenes/estampa_hua_tuo.png)

El médico Hua Tuo te da su libro y el juego dice que lo has conseguido. **No lo has conseguido**: ni va a la bolsa ni cambia nada. Hay un aviso en la ficha del héroe que solo sirve para que las ciruelas verdes no te sienten mal, y nadie lo enciende nunca. Parece que era eso lo que tenía que hacer el libro.

Hasta tiene su dibujo de objeto, que nunca se ve: ![el libro](../imagenes/objeto_04.png)

En el primer disco es peor: el suceso está escrito y no hay ninguna casilla que lo use (`suceso_libro` 0x4FA8).

## Wang Yun quiere un 6, ni más ni menos

Para que te confíe a Diaochan hace falta una cualidad que valga **exactamente 6**. Con un 8 en todo te dice que en la casa no hay nadie. Lo hemos probado con los dos casos (`suceso_wang_yun` 0x5135).

## Los generales que salen del programa de sonido

El mapa se divide en cuatro zonas y cada una tiene su lista de generales. **Pero solo hay tres listas.** En la zona del norte, el juego lee la cuarta, que no existe, y acaba mirando los bytes del programa de sonido. El resultado: en el primer disco, más de la mitad de las veces sale el mismo: Yi Ji, el primero de la lista general (`sale_un_general` 0x5B1A).

## El ordenador y sus cuentas

- **Solo sabe usar el Rito de las Siete Estrellas en combate si tiene 40 MP justos.** Con 41 o más, ni lo piensa (`se_cura_en_el_combate` 0x5A35).
- **Se lía con la tienda.** Antes de comprar una carta secreta mira si ya lleva un caballo, y al revés. Mira lo que no es porque en la tienda van en otro orden.
- **Al elegir víctima por el mapa** lee dos veces el mismo byte de la posición, así que no va a por el que cree.

## El ermitaño del bosque

En el segundo mapa hay un ermitaño puesto en (25, 67), en mitad del bosque. El camino pasa tres casillas a la izquierda: nadie puede llegar.

## Los precios de antes

En los discos 2 y 3 quedó otra versión de la aldea que nadie carga. Es casi igual, pero **todo era bastante más caro**:

| | Antes | Ahora |
|---|---|---|
| Espada del Dragón Azul | 300 | 100 |
| Lanza | 800 | 300 |
| Espada de las Siete Estrellas | 1.200 | 600 |
| Espada Qinggang | 2.000 | 1.000 |
| Espada Yitian | 3.200 | 1.500 |
| Alabarda del Cielo | 4.500 | 2.500 |
| Caballo veloz | 2.000 | 500 |
| Carta secreta | 3.000 | 1.000 |

También están los tres árboles de los monos de antes, sin las cintas:

| Ahora | Antes |
|---|---|
| ![los árboles](../imagenes/arboles.png) | ![los árboles de antes](../imagenes/arboles_antes.png) |

## Y además

- **Hay músicas y ruidos que no pide nadie**: la que la prueba de sonido llama «he muerto» y cinco efectos. Están en [EL SONIDO](EL-SONIDO.html).
- **El segundo título.** En los tres discos queda un arranque viejo que se llama «compile2», el nombre del disco de *Rune Master II*.
- **El otro procesador.** Detrás de cada arranque hay restos de un programa para un 8086: seguramente, del ordenador en el que se grabaron los discos.
- **La F2 quita las animaciones y las pausas** del ordenador. Se nota mucho si juegan tres.
