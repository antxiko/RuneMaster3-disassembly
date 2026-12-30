# Under the hood

## Rebuilding the disks

With the three disks in the folder, `make` traces the programs, builds the listings, assembles them again and rebuilds the disks. **The same bytes come out.**

- `src/*.asm`: the seventeen programs, each at the address it runs at.
- `src/datos_1.txt` to `src/datos_3.txt`: what is in every sector of each disk (in Spanish). **Not one byte is left unexplained.**

The listings hold 62,075 bytes of code and 63,877 of data: 29,354 instructions and 15,467 comments, 52.7%.

Of those comments, 1,666 were written by hand for this game; 1,751 are the same ones, repeated where one disk carries the same code as another; 4,909 come from *Rune Master II* and *Randar III*, which carry the same disk and sound programs; and 7,141 were added by a tool: which variable it is, which text, which key.

## How it is stored

- **There are no files.** The program asks for sectors by number. On booting, disk 1 leads to the title; the title asks for the scenario's disk and leaves the game ready in memory.
- **The drawings are compressed**: one byte says whether what follows is plain bytes or one repeated. The pictures measure 112 by 112 and come in two halves.
- **Each of the three disks has its own copy of the main program**, almost the same. The events, the bosses and the ending change.
- **The saved game** takes sectors 591 and 592 of the scenario's disk: the four sheets, the day and the spaces that are left.
- **The letters and the items** share one sheet.
- **The three disks** repeat many drawings and drag along pieces of others that nobody uses any more.

![the letters](imagenes/letras.png)

## The other dumps

The ones we compared, sector by sector:

| | What changes |
|---|---|
| The three single ones and the one-piece image | Identical. These are the ones we used: no saved games |
| **[a]**, **[a2]** and **[a3]** | Only sectors 591 and 592: **somebody had saved games**. One of them is on day 148. The first disk of [a3] also has two bytes changed in an empty sector |
| The English translations | Between 30 and 35 sectors on each disk: texts and letters |

## What we checked by running it

On an emulator of ours, with the ROMs of a Japanese MSX2:

- the map you see, against the one built from the disk: 480 spaces, all the same;
- what each event gives, the river, the three visits to Kongming, Diaochan and Lü Bu, and Luofeng;
- the bugs and secrets on [this page](SECRETS-AND-BUGS.html) where it says so;
- saving the game with F1.

**What we have not done**: play a whole game from beginning to end, or listen to the MSX-AUDIO.

## What was changed in each video

| Video | What we changed in memory |
|---|---|
| [titulo](imagenes/titulo.gif) | nothing |
| [menus](imagenes/menus.gif) | nothing |
| [turno](imagenes/turno.gif) | nothing |
| [mapa](imagenes/mapa.gif) | nothing |
| [rio](imagenes/rio.gif) | the hero is placed next to the space and the first die shows a 1, and the river one a 6 |
| [nieve](imagenes/nieve.gif) | the hero is placed next to the space and the first die shows a 1, and the snow one a 2 |
| [langostas](imagenes/langostas.gif) | the hero is placed next to the space and the first die shows a 1 |
| [tigre](imagenes/tigre.gif) | the hero is placed next to the space and the first die shows a 1; he has 80 men, attack 5D+8 and defence 5 |
| [dique](imagenes/dique.gif) | the hero is placed next to the space and the first die shows a 1; he has 2000 coins |
| [general](imagenes/general.gif) | the warlord we chose appears, and the four qualities are 15 |
| [combate](imagenes/combate.gif) | enemy 1 appears |
| [tactica](imagenes/tactica.gif) | enemy 3 appears, and the hero has 60 MP |
| [derrota](imagenes/derrota.gif) | enemy 13 appears, and the hero has 3 men left |
| [plaza](imagenes/plaza.gif) | the hero is placed next to a village, with 5 men and 2000 coins |
| [armas](imagenes/armas.gif) | next to a village, with 2000 coins |
| [objetos](imagenes/objetos.gif) | next to a village, with 2000 coins |
| [monos](imagenes/monos.gif) | next to a village, with 2000 coins |
| [zhang bao](imagenes/zhang_bao.gif) | the hero is placed next to the space and the first die shows a 1; he has 80 men, attack 5D+8 and defence 5 |
| [wang yun](imagenes/wang_yun.gif) | the hero is placed next to the space and the first die shows a 1; his virtue is 6 |
| [lu bu diaochan](imagenes/lu_bu_diaochan.gif) | the hero is placed next to the space and the first die shows a 1; he has Diaochan |
| [dong zhuo](imagenes/dong_zhuo.gif) | the hero is placed next to the space and the first die shows a 1; he has 200 men, attack 5D+8 and defence 15 |
| [final liu bei](imagenes/final_liu_bei.gif) | we set the winner: Liu Bei |
| [rio tan dilu](imagenes/rio_tan_dilu.gif) | the hero is placed next to the space and the first die shows a 1; he has Dilu |
| [rio tan](imagenes/rio_tan.gif) | the hero is placed next to the space and the first die shows a 1, and the river one a 2 |
| [kongming](imagenes/kongming.gif) | the hero is placed next to the space and the first die shows a 1; it is the third visit |
| [luofeng](imagenes/luofeng.gif) | the hero is placed next to the space and the first die shows a 1; he has Pang Tong, and 60 men |
| [ma chao](imagenes/ma_chao.gif) | the hero is placed next to the space and the first die shows a 1; he has 80 men, attack 5D+8 and defence 5 |
| [final cao cao](imagenes/final_cao_cao.gif) | we set the winner: Cao Cao |
| [jieting](imagenes/jieting.gif) | the hero is placed next to the space and the first die shows a 1, and the hill one a 3 |
| [carros](imagenes/carros.gif) | the hero is placed next to the space and the first die shows a 1; he has 80 men, attack 5D+8 and defence 5 |
| [zhang he](imagenes/zhang_he.gif) | the hero is placed next to the space and the first die shows a 1; he has 200 men, attack 5D+8 and defence 15 |
| [creditos](imagenes/creditos.gif) | we set the winner: Kongming |
| [aviso sonido](imagenes/aviso_sonido.gif) | nothing: S held down when switching on with disk 2 |
| [giro](imagenes/giro.gif) | the loose program on disk 3, placed at 4000 |
