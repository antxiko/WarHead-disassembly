#!/usr/bin/env python3
"""Los datos de W-HEAD1.BIN: dibujos, letras, plano, tablas, textos y sonidos. Las direcciones son las del listado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import disco  # noqa: E402

FICHEROS = disco.ficheros()
PROGRAMA = FICHEROS["W-HEAD1.BIN"][7:]
LETRAS, DIBUJOS = 0xADF8, 0xAFF8
SIGNOS = {0: " ", 40: ".", 41: "!", 42: "?", 43: "©"}
SONIDOS = {1: "fase hecha", 2: "nave de regalo", 3: "disparo", 4: "rueda", 5: "tipo 2", 6: "aro, segundo tiro", 7: "aro, primer tiro", 8: "te dan"}


def B(a, n=1, p=None):
    """n bytes desde a, contando las bibliotecas donde trabajan."""
    a -= 0xE990 - 0xC668 if a >= 0xE990 else 0
    return (p or PROGRAMA)[a - 0x9000:a - 0x9000 + n]


def W(a):
    b = B(a, 2)
    return b[0] | b[1] << 8


def ficha(n, p=None):
    """32 bytes de patrones y 32 de colores; los cuatro cuartos, por columnas."""
    d = B(W(DIBUJOS + 2) + 64 * n, 64, p)
    return d[:32], d[32:]


def sprite(n, p=None):
    return B(W(DIBUJOS + 4) + 32 * n, 32, p), B(W(DIBUJOS + 6) + n, 1, p)[0]


def letra(n, p=None):
    """Ocho bytes y el color, que va por grupos de cuatro."""
    return B(W(LETRAS + 4) + 8 * n, 8, p), B(W(LETRAS + 6) + n // 4, 1, p)[0]


def numero_de_letra(c):
    """Como 0xEEE7: del texto al numero de letra."""
    if c >= 0x60:
        c -= 0x20
    return 0 if c == 0x20 else c - 0x2C if c < 0x3A else c - 0x33


def se_lee(b):
    """El texto como sale en la pantalla."""
    n = [numero_de_letra(c) for c in b]
    return "".join(SIGNOS[k] if k in SIGNOS else str(k - 4) if 4 <= k < 14 else chr(k + 51) if 14 <= k < 40 else " " for k in n)


def rotulos(a, p=None):
    """Una lista de 0x9808: [(fila, columna, color, letras)]"""
    n, o = B(a, 1, p)[0], []
    for _ in range(n):
        while B(a, 1, p)[0]:
            a += 1
        f, c, k = B(a + 1, 3, p)
        a += 4
        t = b""
        while B(a, 1, p)[0]:
            t += B(a, 1, p)
            a += 1
        o.append((f, c, k, t))
    return o


def plano():
    return [list(B(0xA139 + 11 * i, 11)) for i in range(12)]


def tira(a):
    """Los dibujos de una animacion."""
    t = list(B(a, 8))
    return t[:t.index(0xFF)] if 0xFF in t else t


def periodo(n):
    return W(0xEC40 + 2 * (n - 1))


def sonido(n):
    """(canal, [(que, interrupciones)]): que es un periodo, 0 (silencio) o ('ruido', tono)."""
    canal, a = B(0xEB01 + 3 * n)[0], W(0xEB02 + 3 * n)
    o = []
    while B(a)[0] != 0xFE:
        x = B(a)[0]
        assert x != 0xFF
        if x == 0xFD:
            o.append((("ruido", B(a + 1)[0]), B(a + 2)[0]))
            a += 3
        else:
            o.append((periodo(x) if x else 0, B(a + 1)[0]))
            a += 2
    return "CBA"[canal - 1], o


def titulos():
    """[(donde, lista de rotulos)] de todo lo que el juego escribe."""
    return [("la presentación", 0x9C1B), ("la presentación", 0xA041), ("el panel", 0x989A), ("el final", 0x9C82)]


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for q, a in titulos():
        for f, c, k, t in rotulos(a):
            print("%-16s %04X  fila %2d columna %2d color %X  %s" % (q, a, f, c, k >> 4, se_lee(t)))
    for i in range(1, 9):
        print(i, SONIDOS[i], sonido(i))
