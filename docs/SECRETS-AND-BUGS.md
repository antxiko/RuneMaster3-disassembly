# Secrets and bugs

Everything on this page was read in the program and, where it says so, checked by running it.

## The hidden sound test

**Switch the MSX on with the second disk in and the S key held down.** Instead of the “insert disk 1” notice you get a list of the fifteen tunes. Up and down to choose, the space bar to play and SHIFT to stop.

![the sound test](imagenes/aviso_sonido.gif)

It does not work with disk 3: that one does not even look at the key. We tried both (`prueba_de_sonido` 0x41E9, in `src/aviso2.asm`).

## The program nobody loads

On the third disk, at sector 500, there is a program that is not part of the game. **It takes Kongming's face and spins it for ever.** It carries its own sine table and uses the game's library. Nobody loads it: it looks like someone on the team's experiment, left behind on the disk.

![the spinning face](imagenes/giro.gif)

The spinning itself is in `gira` 0x4253, in `src/suelto.asm`.

*To see it we placed it in memory ourselves. The screen also shows the sheet the face comes from.*

## The enemies cannot use their spells

Every enemy has a spell written down, and how often to cast it. The program rolls the chance, loads the spell's dice... and **on the next line loads the normal attack's dice on top** (64DB and 64DE on the first disk). It happens on all three disks. We made the sorcerer, who should cast it four times out of five, strike forty times: not once (`golpe_del_enemigo` 0x64BA).

## The Book of Medicine gives you nothing

![Hua Tuo](imagenes/estampa_hua_tuo.png)

Hua Tuo the physician gives you his book and the game says you got it. **You did not**: it does not go into your bag, nor does it change anything. There is a flag on the hero's sheet that only stops unripe plums from upsetting your stomach, and nothing ever turns it on. That seems to be what the book was meant to do.

It even has its own item picture, which is never seen: ![the book](imagenes/objeto_04.png)

On the first disk it is worse: the event is written and no space uses it (`suceso_libro` 0x4FA8).

## Wang Yun wants a 6, no more, no less

For him to entrust Diaochan to you, one quality must be **exactly 6**. With an 8 in everything it says the house is empty. We tried both cases (`suceso_wang_yun` 0x5135).

## The warlords who come out of the sound program

The map is split into four zones and each has its list of warlords. **But there are only three lists.** In the northern zone the game reads the fourth, which does not exist, and ends up looking at the bytes of the sound program. The result: on the first disk, more than half the time the same one appears, Iseki, the first on the general list (`sale_un_general` 0x5B1A).

## The computer and its sums

- **It only knows how to use the Rite of the Seven Stars in a fight if it has exactly 40 MP.** With 41 or more it never even considers it (`se_cura_en_el_combate` 0x5A35).
- **It gets muddled in the shop.** Before buying a secret letter it checks whether it already has a horse, and the other way round. It looks at the wrong one because the shop lists them in a different order.
- **When choosing a victim by the map** it reads the same byte of the position twice, so it does not go after the one it thinks.

## The hermit in the woods

On the second map there is a hermit placed at (25, 67), in the middle of the forest. The road passes three spaces to the left: nobody can reach him.

## The old prices

Disks 2 and 3 still hold another version of the village that nobody loads. It is almost the same, but **everything was a good deal dearer**:

| | Before | Now |
|---|---|---|
| Green Dragon Blade | 300 | 100 |
| Spear | 800 | 300 |
| Seven Star Sword | 1,200 | 600 |
| Qinggang Sword | 2,000 | 1,000 |
| Yitian Sword | 3,200 | 1,500 |
| Sky Piercer | 4,500 | 2,500 |
| Swift horse | 2,000 | 500 |
| Secret letter | 3,000 | 1,000 |

The monkeys' three trees are there in an older version too, without the ribbons:

| Now | Before |
|---|---|
| ![the trees](imagenes/arboles.png) | ![the old trees](imagenes/arboles_antes.png) |

## And also

- **There are tunes and noises nobody asks for**: the one the sound test calls “I died”, and five effects. They are in [THE SOUND](THE-SOUND.html).
- **The second title.** All three disks still carry an old boot sector called “compile2”, the disk name of *Rune Master II*.
- **The other processor.** Behind each boot sector there are remains of a program for an 8086: most likely from the computer the disks were written on.
- **F2 turns off the animations and the computer's pauses.** You notice it a lot if it plays three.
