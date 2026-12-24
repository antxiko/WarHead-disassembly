#!/usr/bin/env python3
"""Los ocho sonidos, a MP3: las tiras de 0xEB04 leidas como las lee el motor (0xE9F3), una nota por interrupcion, a 60 Hz. No hay musica.
Que el motor escribe eso mismo en el PSG lo comprueba tests/test_juego.py.   Uso: sonidos.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

NOMBRES = {1: "fase_hecha", 2: "nave_de_regalo", 3: "disparo", 4: "rueda", 5: "cometa_celeste", 6: "aro_segundo_tiro", 7: "aro_primer_tiro", 8: "te_dan"}


def cuadros(n):
    """[[(registro, valor)...] por interrupcion]"""
    canal, notas = F.sonido(n)
    c = "ABC".index(canal)
    o = []
    for q, dura in notas:
        if q == 0:
            e = [(8 + c, 0)]
        elif isinstance(q, tuple):
            e = [(6, q[1]), (7, 0x1C), (8 + c, 15)]
        else:
            e = [(2 * c, q & 255), (2 * c + 1, q >> 8), (8 + c, 15)]
        o += [e] + [[]] * (dura - 1)
    return o


def main(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, nom in NOMBRES.items():
        c = cuadros(n)
        print("sonido_%d_%-18s canal %s, 0x%04X, %3d interrupciones, %.2f s" % (n, nom, F.sonido(n)[0], F.W(0xEB02 + 3 * n), len(c), len(c) / 60))
        ps.a_mp3(ps.sintetiza([[]] * 3 + c + [[]] * 12, 60, {7: 0x38}), os.path.join(carpeta, "sonido_%d_%s.mp3" % (n, nom)))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
