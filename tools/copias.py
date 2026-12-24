#!/usr/bin/env python3
"""Las otras copias de War Head que circulan (no se distribuyen: se buscan en work/otros): otro disquete, un cartucho y cuatro cintas de revistas
italianas. Que cambia en cada una respecto a W-HEAD1.BIN.   Uso: copias.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cinta  # noqa: E402
import disco  # noqa: E402
import formatos as F  # noqa: E402

OTROS = os.path.join(disco.RAIZ, "work", "otros")
CINTAS = {"destroyer": "c16.cas", "alienoid": "hit.cas", "alienoid_2": "newprog.cas", "avenger": "newvideo.cas"}


def lee(n):
    with open(os.path.join(OTROS, n), "rb") as f:
        return f.read()


def cintas():
    """{copia: (programa desde 0x9000, direccion de arranque)}"""
    o = {}
    for n, f in CINTAS.items():
        b = [x for x in cinta.ficheros(lee(f)) if x["tipo"] == "binario"]
        assert len(b) == 1 and b[0]["carga"] == 0x9000
        o[n] = (b[0]["datos"], b[0]["ejecuta"])
    return o


def cambios(p):
    """[(desde, hasta)] de los bytes distintos, juntando los que estan a 16 o menos."""
    r = []
    for i in range(len(p)):
        if i >= len(F.PROGRAMA) or p[i] != F.PROGRAMA[i]:
            if r and 0x9000 + i - r[-1][1] <= 16:
                r[-1][1] = 0x9000 + i
            else:
                r.append([0x9000 + i, 0x9000 + i])
    return [tuple(x) for x in r]


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    a = {f[0]: f[4] for f in disco.Disco(os.path.join(OTROS, "a.dsk")).ficheros()}
    print("otro disquete:", ", ".join("%s %s" % (n, "igual" if c == F.FICHEROS[n] else "distinto") for n, c in a.items()))
    c = lee("x.rom")
    print("cartucho: distintos", ["%04X" % (0x9000 + i) for i in range(len(F.PROGRAMA)) if c[0x30 + i] != F.PROGRAMA[i]])
    for n, (p, e) in cintas().items():
        print("%s: %d bytes, arranca en %04X; cambia %s" % (n, len(p), e, " ".join("%04X-%04X" % x for x in cambios(p))))
        for q, d in F.titulos():
            print("    ", " / ".join(F.se_lee(t[3]).strip() or "(borrado)" for t in F.rotulos(d, p)))
