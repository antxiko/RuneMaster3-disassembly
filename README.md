# Rune Master III - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Rune Master III** (ルーンマスター 三国英傑伝, Compile, 1991) for the MSX, three disks with seventeen programs.

- **100 %** of the binary explained: 62,075 bytes of code and 63,877 of named data; not one byte unassigned.
- **52.7 %** of the instructions commented, 3,563 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The **2,211,840 bytes** of the three disks, explained stretch by stretch in `src/datos_1.txt` to `src/datos_3.txt` (in Spanish).
- The three maps, whole, with what is in every space: [THE MAPS](docs/THE-MAPS.md). How to play: [THE GAME](docs/THE-GAME.md).
- The [enemies](docs/THE-ENEMIES.md), the [94 warlords](docs/THE-WARLORDS.md) and the [village](docs/THE-VILLAGE.md), with their numbers.
- The whole story and every text, in Japanese and translated: [THE STORY](docs/THE-STORY.md), [THE TEXTS](docs/THE-TEXTS.md).
- A hidden sound test, a program nobody loads, a gift that gives you nothing and the old prices: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).

The site: <https://antxiko.github.io/RuneMaster3-disassembly/>
(in Spanish: <https://antxiko.github.io/RuneMaster3-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `runemaster3_1.dsk` ... `runemaster3_3.dsk` (sha1 `e5333687...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
