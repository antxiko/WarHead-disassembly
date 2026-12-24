#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas desde el disquete con tools/pinta.py.   Uso: imagenes.py CARPETA"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image  # noqa: E402

import disco  # noqa: E402
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402

NEGRO, SEPARA = 0, 16                                                  # 16: el color de entre los dibujos
PAL = sum(map(list, P.PALETA), []) + [70, 40, 70]


def nueva(w, h, c=0):
    im = Image.new("P", (w, h), c)
    im.putpalette(PAL)
    return im


def ocho(im, x, y, b, k):
    for j in range(8):
        for i in range(8):
            v = b[j] >> (7 - i) & 1
            c = k[j] >> 4 if v else k[j] & 15
            im.putpixel((x + i, y + j), c if c != 1 else 0)


def letra(im, x, y, n, color=None, p=None):
    b, k = F.letra(n, p)
    ocho(im, x, y, b, [(k if color is None else color) << 4] * 8)


def escribe(im, x, y, t, color=15):
    """Con las letras del juego."""
    for c in t:
        letra(im, x, y, F.numero_de_letra(ord(c)), color)
        x += 8


def ficha(im, x, y, n, p=None):
    b, k = F.ficha(n, p)
    for q in range(4):
        ocho(im, x + 8 * (q >> 1), y + 8 * (q & 1), b[8 * q:8 * q + 8], k[8 * q:8 * q + 8])


def guarda(im, d, n, amplia=2):
    im = im.resize((im.width * amplia, im.height * amplia), 0)
    im.save(os.path.join(d, n + ".png"))
    print("%-28s %d x %d" % (n, im.width, im.height))


def tabla(filas):
    """[(rotulo, [sprites])] con el numero de cada uno debajo."""
    ancho = 8 * max(len(r) for r, _ in filas) + 16 + 24 * max(len(s) for _, s in filas)
    im = nueva(ancho, 32 * len(filas) + 4)
    for i, (r, s) in enumerate(filas):
        escribe(im, 4, 32 * i + 8, r)
        for j, n in enumerate(s):
            x = ancho - 24 * max(len(q) for _, q in filas) + 24 * j
            im.paste(E.un_sprite(n), (x, 32 * i + 4))
            escribe(im, x, 32 * i + 22, "%2d" % n, 14)
    return im


def main(d):
    os.makedirs(d, exist_ok=True)
    guarda(P.imagen(P.titulo()), d, "titulo")
    guarda(P.imagen(P.campo()), d, "partida_vacia")
    guarda(P.imagen(P.fin()), d, "game_over")
    im = nueva(176, 192)
    for y, r in enumerate(F.plano()):
        for x, n in enumerate(r):
            ficha(im, 16 * x, 16 * y, n)
    guarda(im, d, "fondo_entero", 1)
    guarda(im, d, "fondo_entero_x3", 3)
    im = nueva(8 * 20 + 4, 32, SEPARA)
    for i in range(1, 9):
        ficha(im, 4 + 20 * (i - 1), 4, i)
        escribe(im, 8 + 20 * (i - 1), 22, "%d" % i)
    guarda(im, d, "fichas", 4)
    im = nueva(16 * 10 + 2, 4 * 10 + 2, SEPARA)
    for i in range(52):
        letra(im, 2 + i % 16 * 10, 2 + i // 16 * 10, i)
    guarda(im, d, "letras", 4)
    im = nueva(32, 16)
    for i, n in enumerate(F.B(0x9904, 8)):
        letra(im, 8 * (i % 4), 8 * (i // 4), n)
    guarda(im, d, "escudo_pony", 8)
    guarda(tabla([("RING", F.tira(0xA0A7)), ("BALL", F.tira(0xA0AF)), ("COMET R", F.tira(0xA0C7)), ("COMET L", F.tira(0xA0CF)), ("WHEEL", F.tira(0xA0D7)),
                  ("BOMB", F.tira(0xA0FF)), ("SHIP", F.tira(0xA0DF)), ("SHIP L", F.tira(0xA0EF)), ("SHIP R", F.tira(0xA0E7)), ("SHOT", F.tira(0xA0F7)),
                  ("BLAST", F.tira(0xA107))]), d, "sprites", 3)
    # la pantalla de carga, como sale y como saldria con letra blanca
    s = bytearray(0x4000)
    q = disco.ficheros()["WARH.SCR"][7:]
    s[:len(q)] = q
    r = bytes((0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x07))
    for n, c in (("carga_como_sale", 0), ("carga_con_un_color", 0xF1)):
        s[0x2000:0x3800] = bytes([c]) * 0x1800
        im = Image.frombytes("P", (256, 192), P.indices(s, False, r))
        im.putpalette(PAL)
        guarda(im, d, n)
    if os.path.isdir(os.path.join(disco.RAIZ, "work", "otros")):
        import copias
        c = copias.cintas()
        for n in ("destroyer", "alienoid"):
            guarda(P.imagen(P.titulo(c[n][0])), d, "copia_%s_titulo" % n)
        guarda(P.imagen(P.campo(c["alienoid"][0])), d, "copia_alienoid_partida")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
