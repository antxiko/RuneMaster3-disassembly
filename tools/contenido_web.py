#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Rune Master III'
EDITOR = 'Compile'
ANIO = 1991
REPOSITORIO = 'https://github.com/antxiko/RuneMaster3-disassembly'
SHA1 = 'e53336878bac05d273f4cbb7edc36322c63567d6'
TAM = 125952
CODIGO = 62075
DATOS = 63877
RUTINAS = 3563
INSTRUCCIONES = 29354
COMENTARIOS = 15467


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Rune Master III</em> es un juego de Compile de 1991 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Rune Master III</em> is a 1991 Compile game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Rune Master III - desensamblado comentado',
        'claim': 'Los Tres Reinos de China convertidos en un juego de tablero para cuatro: tiras un dado, reclutas generales y '
                 'gana quien tome antes la capital. Aqu&iacute; est&aacute;n <b>los tres mapas enteros con lo que hay en cada '
                 'casilla</b>, <b>los 94 generales y todos los enemigos con sus n&uacute;meros</b> y <b>la historia entera '
                 'traducida</b>. Y lo que no se ve jugando: <b>una prueba de sonido escondida en el segundo disco</b>, <b>un '
                 'programa que hace girar una cara y que nadie carga</b> y <b>un regalo que no regala nada</b>.',
        'ficha': ['<b>Compile</b>',
                  '<b>1991</b>',
                  '<b>tres disquetes</b>',
                  '<b>MSX2</b>, con MSX-MUSIC',
                  'Volcado <b>e5333687...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer los disquetes</b> o de '
                 '<b>ejecutarlos</b> en un emulador nuestro. A casi todas las escenas se llega poniendo en la memoria '
                 'd&oacute;nde est&aacute; el h&eacute;roe y qu&eacute; sale en el dado, y se dice.'},
 'en': {'titulo': 'Rune Master III - commented disassembly',
        'claim': "China's Three Kingdoms turned into a board game for four: roll a die, recruit warlords, and whoever takes the "
                 'capital first wins. Here are <b>the three maps, whole, with what is in every space</b>, <b>the 94 warlords and '
                 'every enemy with their numbers</b> and <b>the whole story translated</b>. And what you do not see when '
                 'playing: <b>a sound test hidden on the second disk</b>, <b>a program that spins a face and that nobody '
                 'loads</b> and <b>a gift that gives you nothing</b>.',
        'ficha': ['<b>Compile</b>',
                  '<b>1991</b>',
                  '<b>three disks</b>',
                  '<b>MSX2</b>, with MSX-MUSIC',
                  'Dump <b>e5333687...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the disks</b> '
                 'or <b>running them</b> on an emulator of ours. Most scenes are reached by setting in memory where the hero '
                 'stands and what the die shows, and we say so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how it is played, turn by turn',
   'c&oacute;mo se juega, turno a turno'),
  ('THE-MAPS.html',
   'LOS-MAPAS.html',
   'The maps',
   'Los mapas',
   'the three maps and what every space does',
   'los tres mapas y lo que hace cada casilla'),
  ('THE-STORY.html',
   'LA-HISTORIA.html',
   'The story',
   'La historia',
   'the three scenarios, castle by castle',
   'las tres historias, castillo a castillo'),
  ('THE-EVENTS.html',
   'LOS-SUCESOS.html',
   'The events',
   'Los sucesos',
   'rivers, tigers, hermits and locusts',
   'r&iacute;os, tigres, ermita&ntilde;os y langostas'),
  ('THE-ENDINGS.html',
   'LOS-FINALES.html',
   'The endings',
   'Los finales',
   'the twelve endings and the credits',
   'los doce finales y los cr&eacute;ditos')],
 [('THE-HEROES.html',
   'LOS-HEROES.html',
   'The heroes',
   'Los h&eacute;roes',
   'the twelve you can choose, and how the computer decides',
   'los doce que se pueden elegir, y c&oacute;mo decide el ordenador'),
  ('THE-WARLORDS.html',
   'LOS-GENERALES.html',
   'The warlords',
   'Los generales',
   'the 94: what they give and what they ask for',
   'los 94: lo que dan y lo que piden'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'bandits, monsters and bosses, with their numbers',
   'bandidos, monstruos y jefes, con sus n&uacute;meros'),
  ('THE-VILLAGE.html',
   'LA-ALDEA.html',
   'The village',
   'La aldea',
   'volunteers, shops and monkey races',
   'voluntarios, tiendas y carreras de monos')],
 [('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all of them, in Japanese and translated',
   'todos, en japon&eacute;s y traducidos'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'every tune and every effect',
   'todas las m&uacute;sicas y todos los efectos'),
  ('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the sound test, the forgotten program, the old prices and the bugs',
   'la prueba de sonido, el programa olvidado, los precios de antes y los fallos'),
  ('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the disks, the other dumps and what we checked',
   'rehacer los discos, los dem&aacute;s volcados y lo que hemos comprobado')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
