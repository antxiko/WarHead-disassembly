#!/usr/bin/env python3
"""Las reglas del juego en C (tools/modelo.c), manejadas con ctypes, y su cotejo con el juego de verdad."""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import disco  # noqa: E402
import maquina as M  # noqa: E402

DIR = {0: 0, 1: 3, 2: 7}
TECLA = {1: "derecha", 2: "izquierda"}


class Estado(ct.Structure):
    _fields_ = [("m", ct.c_uint8 * 0x2E9), ("azar", ct.c_uint8), ("momento", ct.c_uint8), ("cuenta", ct.c_uint8), ("fin", ct.c_uint8),
                ("vueltas", ct.c_int), ("aros", ct.c_int), ("dobles", ct.c_int), ("resucitados", ct.c_int), ("sat", ct.c_uint8 * 128),
                ("filas", ct.c_int), ("marcado", ct.c_int), ("suena", ct.c_int)]


def carga():
    f = os.path.join(AQUI, "modelo.c")
    with open(f, "rb") as g:
        dll = os.path.join(disco.RAIZ, "work", "modelo_%s.dll" % hashlib.md5(g.read()).hexdigest()[:8])
    if not os.path.exists(dll):
        subprocess.check_call([M.GCC, "-O3", "-march=native", "-shared", "-o", dll, f], env=dict(os.environ, PATH=os.path.dirname(M.GCC) + os.pathsep + os.environ["PATH"]))
    d = ct.CDLL(dll)
    d.busca.restype = ct.c_double
    assert d.tamano() == ct.sizeof(Estado)
    return d


class Modelo:
    def __init__(self):
        self.d = carga()
        self.e = Estado.in_dll(self.d, "e")
        p = disco.ficheros()["W-HEAD1.BIN"][7:]
        ct.memmove((ct.c_uint8 * 64).in_dll(self.d, "tabla"), p[0xC668 - 0x9000 + 0xEE01 - 0xE990:], 64)

    def desde(self, m):
        """Empieza donde esta la maquina, que tiene que estar en la primera vuelta de la partida (0x9000, llamada desde 0x9CC4)."""
        for i in range(0x2E9):
            self.e.m[i] = m.mem[0xA000 + i]
        self.e.azar = m.mem[0xED23]
        self.e.momento, self.e.cuenta, self.e.fin = 0, 100, 0
        self.e.vueltas = self.e.aros = self.e.dobles = self.e.resucitados = self.e.filas = self.e.marcado = self.e.suena = 0
        ct.memset(self.e.sat, 0, 128)

    def paso(self, t):
        self.d.paso(DIR[t & 3], t >> 2 & 1, t >> 3)

    def w(self, a):
        return self.e.m[a - 0xA000] | self.e.m[a - 0x9FFF] << 8


# lo que el modelo no lleva: el descriptor de trabajo (A031-A038) y las variables de paso (A03C-A03E)
FUERA = set(range(0xA031, 0xA039)) | {0xA03C, 0xA03D, 0xA03E}


def primera(m):
    """La maquina, de la presentacion a la primera vuelta de la partida."""
    m.pulsa("espacio")
    assert m.hasta(0x9A5F) is not None
    m.pulsa()
    assert m.hasta(M.UNA) is not None


def pulsa(m, t):
    m.pulsa(*([TECLA[t & 3]] if t & 3 else []) + (["espacio"] if t & 4 else []) + (["mayus", "graph"] if t & 8 else []))


def distintas(m, mo):
    return [a for a in range(0xA000, 0xA2E9) if a not in FUERA and m.mem[a] != mo.e.m[a - 0xA000]] + ([0xED23] if m.mem[0xED23] != mo.e.azar else [])
