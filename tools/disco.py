#!/usr/bin/env python3
"""Lee un disquete de MSX (FAT12) sin mas ayuda que su sector de arranque.

    disco.py extrae CARPETA     deja en ella los ficheros de warhead.dsk y, aparte, los tres trozos del programa sin su cabecera
    disco.py dir [FICHERO]      el directorio, con la direccion de cada fichero en el disquete
"""
import hashlib
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DSK = os.path.join(RAIZ, "warhead.dsk")
ORG = 0x9000
# los tres trozos de W-HEAD1.BIN: donde caen al cargarlo, cuantos bytes y donde trabajan
TROZOS = {"warhead": (0x9000, 0x3668, 0x9000), "rutinas": (0xC668, 0x900, 0xE990), "traslado": (0xCF68, 0x11, 0xCF68)}
SHA = "3e5dc32e15877dabf7d7444a29a8581b8d3b8cbc95282bd100386b2b12c0f2c9"


class Disco:
    def __init__(self, ruta=DSK):
        with open(ruta, "rb") as f:
            d = self.d = f.read()
        p = lambda a: d[a] | d[a + 1] << 8                             # noqa: E731
        self.sector, self.por_racimo, self.reservados, self.fats = p(11), d[13], p(14), d[16]
        self.entradas, self.sectores, self.por_fat, self.medio = p(17), p(19), p(22), d[21]
        self.fat = d[self.reservados * self.sector:][:self.por_fat * self.sector]
        self.dir = (self.reservados + self.fats * self.por_fat) * self.sector
        self.datos = self.dir + 32 * self.entradas

    def siguiente(self, c):
        v = self.fat[c * 3 // 2] | self.fat[c * 3 // 2 + 1] << 8
        return v >> 4 if c & 1 else v & 0xFFF

    def racimos(self, c):
        o = []
        while 2 <= c < 0xFF0:
            assert c not in o, "la cadena de racimos da vueltas"
            o.append(c)
            c = self.siguiente(c)
        return o

    def lugar(self, c):
        return self.datos + (c - 2) * self.por_racimo * self.sector

    def ficheros(self, borrados=False):
        """[(nombre, tamano, racimos, fecha, contenido)]"""
        o = []
        for i in range(self.entradas):
            e = self.d[self.dir + 32 * i:][:32]
            if e[0] == 0:
                break
            if e[0] == 0xE5 and not borrados or e[11] & 8:
                continue
            n = (e[:8].decode("latin1").rstrip() + "." + e[8:11].decode("latin1").rstrip()).rstrip(".")
            h, f, c = e[22] | e[23] << 8, e[24] | e[25] << 8, e[26] | e[27] << 8
            t = int.from_bytes(e[28:32], "little")
            r = self.racimos(c)
            q = b"".join(self.d[self.lugar(x):][:self.por_racimo * self.sector] for x in r)
            o.append((n, t, r, "%d-%02d-%02d %02d:%02d" % (1980 + (f >> 9), f >> 5 & 15, f & 31, h >> 11, h >> 5 & 63), q[:t]))
        return o


def ficheros():
    """Los cuatro ficheros del disquete, por su nombre."""
    return {f[0]: f[4] for f in Disco().ficheros()}


def main(orden, *a):
    a_ = a[0] if a else ""
    if orden == "dir":
        d = Disco(*a)
        print("  %d bytes; sector de %d, racimo de %d sectores, medio %02X, OEM %r" % (len(d.d), d.sector, d.por_racimo, d.medio, d.d[3:11]))
        for n, t, r, f, _ in d.ficheros(True):
            print("  %-12s %6d bytes  %s  racimos %s  desde 0x%05X" % (n, t, f, r, d.lugar(r[0]) if r else 0))
        return
    os.makedirs(a[0], exist_ok=True)
    for n, c in ficheros().items():
        with open(os.path.join(a[0], n), "wb") as g:
            g.write(c)
    b = ficheros()["W-HEAD1.BIN"]
    ini, fin = b[1] | b[2] << 8, b[3] | b[4] << 8
    assert b[0] == 0xFE and ini == ORG and len(b) == 7 + fin - ini + 1
    for n, (a, t, _) in TROZOS.items():
        with open(os.path.join(a_, n + ".bin"), "wb") as g:
            g.write(b[7 + a - ORG:7 + a - ORG + t])
    for n in ("AUTOEXEC", "W-HEAD"):
        with open(os.path.join(a_, n.lower() + ".bin"), "wb") as g:
            g.write(ficheros()[n + ".BAS"])


if __name__ == "__main__":
    main(*sys.argv[1:])
