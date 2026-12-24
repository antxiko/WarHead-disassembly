#!/usr/bin/env python3
"""La pantalla de War Head hecha desde los datos del disquete: se rellenan los 16 KB de la VRAM como los rellena el juego y se convierten en
imagen. La maquina (tools/maquina.py) no interviene: solo se compara con ella en los tests.

    titulo()                 la presentacion
    partida(estado, record)  la partida, desde las variables que lleva el modelo (tools/modelo.py)
    fin()                    GAME OVER
"""
import ctypes as ct
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

REGISTROS = bytes((0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x00))
# los colores del TMS9918
PALETA = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252), (212, 82, 77), (66, 235, 245), (252, 85, 84), (255, 121, 120),
          (212, 193, 84), (230, 206, 128), (33, 176, 59), (201, 91, 186), (204, 204, 204), (255, 255, 255)]


class Vram(bytearray):
    def __init__(self, p=None):
        super().__init__(0x4000)
        self.p = p
        self[0x1800:0x1B00] = bytes(range(256)) * 3                    # lo que deja SCREEN 2
        for i in range(32):
            self[0x1B00 + 4 * i:0x1B04 + 4 * i] = bytes((209, 209, 4 * i, 15))

    def letra(self, n, fila, col, color=0):
        """0xEF27: una letra en los patrones; el color, el que se pida o el suyo."""
        a = 256 * fila + 8 * col
        if a >= 0x1800:
            return
        d, k = F.letra(n, self.p)
        self[a:a + 8] = d
        self[0x2000 + a:0x2008 + a] = bytes([color or k << 4 & 0xF0]) * 8

    def texto(self, t, fila, col, color):
        """0xEEDC: al llegar a la columna 32 salta a la fila siguiente."""
        for c in t:
            self.letra(F.numero_de_letra(c), fila, col, color)
            col += 1
            if col == 32:
                col, fila = 0, fila + (fila < 23)

    def rotulos(self, a):
        for f, c, k, t in F.rotulos(a, self.p):
            self.texto(t, f, c, k)

    def cifras(self, d, fila, col, color=0xF0):
        """0xEE84: siete bytes; huecos hasta la primera cifra."""
        hueco = True
        for i, x in enumerate(d):
            hueco = hueco and not x and i < 6
            self.letra(0 if hueco else x + 4 & 0xFF, fila, col + i, color)

    def ficha_directa(self, n, fila, col):
        """0xF078: una ficha de 16 x 16 a los patrones."""
        d, k = F.ficha(n, self.p)
        for q in range(4):
            a = 256 * (fila + (q & 1)) + 8 * (col + (q >> 1))
            self[a:a + 8] = d[8 * q:8 * q + 8]
            self[0x2000 + a:0x2008 + a] = k[8 * q:8 * q + 8]

    def ficha(self, n, fila, col):
        """0xEFF4: sus cuatro nombres."""
        for q in range(4):
            self[0x1800 + 32 * (fila + (q & 1)) + col + (q >> 1)] = 4 * n + q

    def dibujos_de_sprite(self):
        for i in range(64):
            self[0x3800 + 32 * i:0x3820 + 32 * i] = F.sprite(i, self.p)[0]


def titulo(p=None):
    v = Vram(p)
    v.rotulos(0xA041)
    v.rotulos(0x9C1B)
    for i in range(4):
        v.ficha_directa(1 + i, 3, 12 + 2 * i)
    return v


def fin(p=None):
    v = Vram(p)
    v.rotulos(0x9C82)
    return v


def campo(p=None):
    """0x9093 y 0x9105: panel y fondo, sin cifras ni sprites."""
    v = Vram(p)
    for f in range(24):
        for c in range(8):
            v[0x1800 + 32 * f + 24 + c] = 8 * f + c & 63
        v[0x1800 + 32 * f] = v[0x1800 + 32 * f + 23] = 0x10
    for i in range(4):
        v.ficha(17 + i, 0, 24 + 2 * i)
    for t in range(3):
        for i in range(48):
            d, k = F.ficha(i, p)
            a = 0x800 * t + 32 * (16 + i)
            v[a:a + 32], v[0x2000 + a:0x2020 + a] = d, k
    v.rotulos(0x989A)
    v.dibujos_de_sprite()
    for i in range(8):
        v.letra(F.B(0x9904, 8, p)[i], 17, 18 + i + 4 * (i > 3))
    for y, r in enumerate(F.plano()):
        for x, n in enumerate(r):
            v.ficha(16 + n, 2 * y, 1 + 2 * x)
    return v


CAMPO = {}


def partida(e, record=None, p=None, sprites=True):
    """La VRAM de una vuelta. e, el Estado del modelo; record, sus siete cifras."""
    if p not in CAMPO:
        CAMPO[p] = campo(p)
    v = Vram.__new__(Vram)
    bytearray.__init__(v, CAMPO[p])
    v.p = p
    filas = [CAMPO[p][0x1801 + 32 * i:0x1817 + 32 * i] for i in range(24)]
    for i in range(24):                                                # 0x913C: baja, y lo que sale entra por arriba
        v[0x1801 + 32 * i:0x1817 + 32 * i] = filas[(i - e.filas) % 24]
    m = e.m
    v.cifras(record or bytes(m[2:9]), 1, 8)
    for a, f, c in ((0x1D, 16, 24), (0x14, 9, 0), (0x26, 9, 24)):      # BEAM, STAGE y LEFT
        v.cifras(bytes(m[a:a + 7]), f, c)
    if e.marcado:                                                      # SCORE no se pinta hasta los primeros puntos
        v.cifras(bytes(m[0x0B:0x12]), 8, 0)
    if sprites:
        for i in range(32):
            y, x, n, puesto = e.sat[4 * i:4 * i + 4]
            if puesto:
                v[0x1B00 + 4 * i:0x1B04 + 4 * i] = bytes((y, x, n, F.sprite(n >> 2, p)[1]))
    return v


def indices(v, sprites=True, registros=REGISTROS):
    """256 x 192 indices de color, con el VDP de tools/maquina.c (cuatro sprites por linea)."""
    import maquina
    d = ct.CDLL(maquina.compila())
    b = (ct.c_uint8 * (256 * 192))()
    d.pantalla_de(b, (ct.c_uint8 * 0x4000).from_buffer_copy(bytes(v)), (ct.c_uint8 * 8).from_buffer_copy(registros), int(sprites))
    return bytes(b)


def imagen(v, sprites=True):
    from PIL import Image
    im = Image.frombytes("P", (256, 192), indices(v, sprites))
    im.putpalette(sum(map(list, PALETA), []))
    return im


def distintos(v, w):
    """Los bytes de la VRAM en que no coinciden. De un sprite escondido (Y de 192 a 239) solo cuenta que lo este."""
    return [i for i in range(0x4000) if v[i] != w[i] and not (0x1B00 <= i < 0x1B80 and 192 <= v[i & ~3] < 240 and 192 <= w[i & ~3] < 240)]
