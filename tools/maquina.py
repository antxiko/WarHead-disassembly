#!/usr/bin/env python3
"""El disquete ejecutado: un MSX1 con unidad de disco (tools/maquina.c, compilado y manejado con ctypes), con la BIOS y la ROM de disco de
un ordenador japones de verdad, que no se distribuyen (variables MSX_BIOS y MSX_DISCO, o las de la carpeta de abajo). El controlador de
la disquetera no se imita: cuando la ROM pide sectores (DSKIO, 0x4010), se le dan los de warhead.dsk.

    m = Maquina(); m.enciende()      arranca del disquete, con su AUTOEXEC.BAS, hasta la presentacion del juego ya pintada
    m.empieza()                      pulsa la barra y llega al bucle de la partida
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import disco  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                                         # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
CARPETA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/"
JAPONESA = "National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
DE_DISCO = "National Matsushita CF-3300 MSX Disk BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[DISK.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"mayus": (6, 0), "graph": (6, 2), "f4": (7, 0), "f5": (7, 1), "esc": (7, 2), "tab": (7, 3), "stop": (7, 4), "bs": (7, 5),
          "select": (7, 6), "return": (7, 7), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}

TITULO, ESPERA, BUCLE, FASE, NAVE, FIN = 0x9A18, 0x9A54, 0x9B1D, 0x9A95, 0x9AD5, 0x9BDE
UNA = 0x9000                                                           # empieza una vuelta de la partida
PUNTOS, STAGE, NAVES, FALTAN, SALEN, VUELTA, REGALO = 0xA009, 0xA012, 0xA01B, 0xA024, 0xA02E, 0xA02F, 0xA03B
ENEMIGOS, JUGADOR, DISPAROS = 0xA1BD, 0xA28F, 0xA299


def rom(variable, nombre):
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get(variable), os.path.join(os.path.expanduser("~/Documents"), CARPETA, nombre), os.path.join(RAIZ, "..", "..", "..", CARPETA, nombre)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


def compila():
    """La DLL de esta version de maquina.c, compilada si falta."""
    if not os.path.exists(DLL):
        subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
    return DLL


class Maquina:
    def __init__(self, dsk=disco.DSK):
        compila()
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self._veces = v("veces", ct.c_int)
        self.palanca = v("palanca", ct.c_uint8)
        b, u = rom("MSX_BIOS", JAPONESA), rom("MSX_DISCO", DE_DISCO)
        assert b and u, "hacen falta la BIOS de un MSX1 japones y su ROM de disco (variables MSX_BIOS y MSX_DISCO)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b[:0x8000], 0x8000)
        u = bytearray(u)
        u[0x3FB8:0x3FBD] = bytes(5)                                    # los registros del controlador: nunca ocupado
        self.cartucho = v("cartucho", ct.c_uint8 * 0x4000)
        ct.memmove(self.cartucho, bytes(u), 0x4000)
        self.a8 = v("a8", ct.c_uint8)
        self.sectores = []                                             # lo que se ha leido del disquete
        if dsk:
            with open(dsk, "rb") as f:
                self.dsk = f.read()
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def vueltas(self, n, *finales, cual=BUCLE):
        """n vueltas de la partida seguidas, sin parar en medio. Devuelve BUCLE, o la de `finales` por la que haya pasado."""
        self._veces.value = n
        self._para[cual] = 2
        for d in finales:
            self._para[d] = 1
        self.d.corre(20 * n + 200)
        self._para[cual] = 0
        for d in finales:
            self._para[d] = 0
        return self._parado.value if self._parado.value >= 0 else None

    # ------------------------------------------------------------ el teclado y el mando
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    # ------------------------------------------------------------ arrancar
    def _disquetera(self):
        """La ROM de disco ha llamado a una de sus rutinas de la unidad: se hace aqui y se vuelve."""
        z = self.z
        if self._parado.value == 0x4010:                               # DSKIO: B sectores desde el DE, a HL
            assert not z.f & 1, "nadie escribe en el disquete"
            n = 512 * z.b
            self.sectores += range(z.de, z.de + z.b)
            for i, b in enumerate(self.dsk[512 * z.de:][:n]):
                self.mem[z.hl + i & 0xFFFF] = b
            z.b = 0
        else:                                                          # DSKCHG: no se sabe si han cambiado el disquete
            z.b = 0
        z.f &= 0xFE
        z.iff = 2
        z.pc = self.w(z.sp)
        z.sp += 2

    def hasta_con_disco(self, *dirs, tope=3000):
        """Como hasta(), sirviendo mientras tanto los sectores que pida la ROM de disco."""
        fin = self.cuadro + tope
        while self.cuadro < fin:
            p = self.hasta(0x4010, 0x4013, *dirs, tope=fin - self.cuadro)
            if p in (0x4010, 0x4013):
                if self.a8.value >> 2 & 3 == 1:
                    self._disquetera()
            elif p in dirs:
                return p
        return None

    def enciende(self):
        """Del encendido a la presentacion, con la barra pulsada cuando el BASIC espera una tecla tras la pantalla de carga."""
        self.d.prepara()
        assert self.hasta_con_disco(0x9F) is not None                  # CHGET: INPUT$(1) en la linea 10
        self.cuadros(30)
        self.pulsa("espacio")
        self.cuadros(5)
        self.pulsa()
        assert self.hasta_con_disco(0x9A00) is not None                # A=USR(0)
        ct.memset(self.leido, 0, 65536)
        ct.memset(self.visto, 0, 65536)
        self._ns.value = 0
        assert self.hasta(ESPERA) is not None                          # la presentacion, ya pintada

    def empieza(self):
        """De la presentacion a la primera vuelta del bucle, con la barra."""
        self.pulsa("espacio")
        assert self.hasta(0x9A5F) is not None
        self.pulsa()
        assert self.hasta(BUCLE) is not None

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG; el registro 16 es el altavoz del teclado, desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o
