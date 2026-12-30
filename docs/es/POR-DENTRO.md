# Por dentro

## Rehacer los discos

Con los tres discos en la carpeta, `make` traza los programas, monta los listados, los vuelve a ensamblar y rehace los discos. **Salen los mismos bytes.**

- `src/*.asm`: los diecisiete programas, cada uno en la dirección en la que se ejecuta.
- `src/datos_1.txt` a `src/datos_3.txt`: qué hay en cada sector de cada disco. **No queda ni un byte sin explicar.**

En los listados hay 62.075 bytes de código y 63.877 de datos: 29.354 instrucciones y 15.467 comentarios, el 52,7 %.

De esos comentarios, 1.666 están escritos a mano para este juego; 1.751 son los mismos, repetidos donde un disco lleva el mismo código que otro; 4.909 vienen de *Rune Master II* y *Randar III*, que llevan el mismo programa de disco y de sonido; y 7.141 los ha puesto una herramienta: qué variable es, qué texto, qué tecla.

## Cómo está guardado

- **No hay ficheros.** El programa pide sectores por su número. Al arrancar, el disco 1 lleva al título; el título pide el disco de la historia y le deja la partida en la memoria.
- **Los dibujos van comprimidos**: un byte dice si lo que sigue son bytes tal cual o uno repetido. Las estampas miden 112 por 112 y van en dos mitades.
- **Los tres discos llevan cada uno su copia de la partida**, casi igual. Cambian los sucesos, los jefes y el final.
- **La partida guardada** ocupa los sectores 591 y 592 del disco de la historia: las cuatro fichas, el día y las casillas que quedan.
- **Las letras y los objetos** van en una sola lámina.
- **Los tres discos** repiten muchos dibujos y arrastran trozos de otros que ya no usa nadie.

![las letras](../imagenes/letras.png)

## Los demás volcados

Los que hemos comparado, sector a sector:

| | En qué cambia |
|---|---|
| Los tres sueltos y la imagen única | Iguales. Son los que hemos usado: sin partidas guardadas |
| **[a]**, **[a2]** y **[a3]** | Solo los sectores 591 y 592: **alguien había guardado partidas**. En una van por el día 148. El primer disco de [a3] tiene además dos bytes cambiados en un sector vacío |
| Las traducciones al inglés | Entre 30 y 35 sectores de cada disco: textos y letras |

## Qué hemos comprobado ejecutándolo

En un emulador nuestro, con las ROM de un MSX2 japonés:

- el mapa que se ve, contra el montado desde el disco: 480 casillas, todas iguales;
- lo que da cada suceso, el río, las tres visitas a Kongming, Diaochan y Lü Bu, y Luofeng;
- los fallos y secretos de [esta página](SECRETOS-Y-FALLOS.html) donde lo dice;
- guardar la partida con F1.

**Lo que no hemos hecho**: jugar una partida entera de principio a fin, y oír el MSX-AUDIO.

## Qué se ha tocado en cada vídeo

| Vídeo | Qué hemos cambiado en la memoria |
|---|---|
| [titulo](../imagenes/titulo.gif) | nada |
| [menus](../imagenes/menus.gif) | nada |
| [turno](../imagenes/turno.gif) | nada |
| [mapa](../imagenes/mapa.gif) | nada |
| [rio](../imagenes/rio.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1, y el del rio un 6 |
| [nieve](../imagenes/nieve.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1, y el de la nieve un 2 |
| [langostas](../imagenes/langostas.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1 |
| [tigre](../imagenes/tigre.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 80 hombres, ataque 5D+8 y defensa 5 |
| [dique](../imagenes/dique.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; tiene 2000 monedas |
| [general](../imagenes/general.gif) | sale el general que se le dice, y las cuatro cualidades valen 15 |
| [combate](../imagenes/combate.gif) | sale el enemigo 1 |
| [tactica](../imagenes/tactica.gif) | sale el enemigo 3, y el heroe tiene 60 MP |
| [derrota](../imagenes/derrota.gif) | sale el enemigo 13, y al heroe le quedan 3 hombres |
| [plaza](../imagenes/plaza.gif) | el heroe se pone junto a una ciudad, con 5 hombres y 2000 monedas |
| [armas](../imagenes/armas.gif) | junto a una ciudad, con 2000 monedas |
| [objetos](../imagenes/objetos.gif) | junto a una ciudad, con 2000 monedas |
| [monos](../imagenes/monos.gif) | junto a una ciudad, con 2000 monedas |
| [zhang bao](../imagenes/zhang_bao.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 80 hombres, ataque 5D+8 y defensa 5 |
| [wang yun](../imagenes/wang_yun.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; tiene 6 de virtud |
| [lu bu diaochan](../imagenes/lu_bu_diaochan.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva a Diaochan |
| [dong zhuo](../imagenes/dong_zhuo.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 200 hombres, ataque 5D+8 y defensa 15 |
| [final liu bei](../imagenes/final_liu_bei.gif) | se pone que gana Liu Bei |
| [rio tan dilu](../imagenes/rio_tan_dilu.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva a Dilu |
| [rio tan](../imagenes/rio_tan.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1, y el del rio un 2 |
| [kongming](../imagenes/kongming.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; es la tercera visita |
| [luofeng](../imagenes/luofeng.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva a Pang Tong, y 60 hombres |
| [ma chao](../imagenes/ma_chao.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 80 hombres, ataque 5D+8 y defensa 5 |
| [final cao cao](../imagenes/final_cao_cao.gif) | se pone que gana Cao Cao |
| [jieting](../imagenes/jieting.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1, y el del monte un 3 |
| [carros](../imagenes/carros.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 80 hombres, ataque 5D+8 y defensa 5 |
| [zhang he](../imagenes/zhang_he.gif) | el heroe se pone al lado de la casilla y el primer dado saca un 1; lleva 200 hombres, ataque 5D+8 y defensa 15 |
| [creditos](../imagenes/creditos.gif) | se pone que gana Kongming |
| [aviso sonido](../imagenes/aviso_sonido.gif) | nada: la S apretada al encender con el disco 2 |
| [giro](../imagenes/giro.gif) | el programa suelto del disco 3, puesto en 4000 |
