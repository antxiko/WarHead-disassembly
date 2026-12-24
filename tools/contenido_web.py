#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'War Head'
EDITOR = 'Pony'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/WarHead-disassembly'
SHA1 = '3ea34be5ad022988baf2493ec70bba85aea9792b'
TAM = 16249
CODIGO = 4440
DATOS = 11809
RUTINAS = 249
INSTRUCCIONES = 2277
COMENTARIOS = 1251


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>War Head</em> es un juego de Pony de 1985, con la marca Ponyca, para MSX. Todos los derechos sobre el juego siguen '
       'siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>War Head</em> is a 1985 Pony (Ponyca) game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'War Head - desensamblado comentado',
        'claim': 'Un juego de naves con un solo escenario y sin final. Aqu&iacute; est&aacute; entero y comentado, con sus '
                 'secretos: <b>SHIFT y GRAPH a la vez te hacen invencible</b>, el contador que salta de <b>1 a 999999</b> y el '
                 'r&eacute;cord que <b>te quita una partida peor</b>. Y un disquete raro: <b>su pantalla de carga es de otro '
                 'juego</b>.',
        'ficha': ['Pony, marca Ponyca - <b>1985</b>',
                  'por <b>Hirofumi Ino</b> y <b>Happy End</b>',
                  '<b>disquete</b>',
                  '<b>MSX</b>',
                  'Volcado <b>3ea34be5...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos del disquete</b> o de '
                 '<b>ejecutarlo</b> en un emulador nuestro. Los fallos est&aacute;n grabados jugando, solo con las teclas.'},
 'en': {'titulo': 'War Head - commented disassembly',
        'claim': 'A shooting game with a single background and no ending. Here it is whole and commented, with its secrets: '
                 '<b>SHIFT and GRAPH together make you invincible</b>, the counter that jumps from <b>1 to 999999</b> and the '
                 'high score that <b>a worse game takes from you</b>. And an odd disk: <b>its loading screen belongs to another '
                 'game</b>.',
        'ficha': ['Pony, Ponyca label - <b>1985</b>',
                  'by <b>Hirofumi Ino</b> and <b>Happy End</b>',
                  '<b>disk</b>',
                  '<b>MSX</b>',
                  'Dump <b>3ea34be5...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the disk's data</b> or "
                 'from <b>running it</b> on an emulator of ours. The bugs are recorded by playing, with the keys alone.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'how to play, the controls and the points',
   'c&oacute;mo se juega, los controles y los puntos'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'the four there are, how they move and when they come',
   'los cuatro que hay, c&oacute;mo se mueven y cu&aacute;ndo salen'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the whole background, the sprites and the letters',
   'el escenario entero, los sprites y las letras'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'the eight sounds, in MP3', 'los ocho sonidos, en MP3'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'all of them, translated', 'todos, traducidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'being invincible, the mad counter and the ring that comes back to life',
   'ser invencible, el contador loco y el aro que revive'),
  ('THE-DISK.html',
   'EL-DISQUETE.html',
   'The disk',
   'El disquete',
   'the BASIC, the loading screen that is not its own and the other copies',
   'el BASIC, la pantalla de carga ajena y las otras copias')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the disk, the figures and the memory',
   'rehacer el disquete, las cifras y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
