#!/usr/bin/env python3
"""La partida grabada: solo teclas, una lectura del teclado por vuelta del juego (0x9000), en tools/partidas.txt.

    partida.py juega          la juega entera en la maquina, desde el disquete, y cuenta lo que pasa
    partida.py busca SEMILLA  busca otra igual de larga con el modelo (tools/modelo.c)

En partidas.txt, cada linea es una partida: su nombre y las teclas seguidas de cuantas vueltas duran. Las teclas: 0, ninguna; 1, derecha;
2, izquierda; 4 mas si esta apretada la barra, y 8 mas si lo estan SHIFT y GRAPH (el truco). Las partidas de un mismo nombre van una detras de otra sin apagar.
"""
import ctypes as ct
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import maquina as M  # noqa: E402
import modelo as Q  # noqa: E402

FICHERO = os.path.join(AQUI, "partidas.txt")


def comprime(t):
    o, i = [], 0
    while i < len(t):                                                  # las dos ultimas teclas se repiten mucho alternas: "a.b*n"
        n = 1
        while i + n < len(t) and t[i + n] == t[i]:
            n += 1
        o.append("%d*%d" % (t[i], n) if n > 1 else "%d" % t[i])
        i += n
    s = " ".join(o)
    return re.sub(r"(?:(?<= )|^)(\d) (\d)((?: \1 \2)+)(?= |$)", lambda m: "%s.%s*%d" % (m[1], m[2], 1 + len(m[3]) // 4), s)


def descomprime(s):
    o = []
    for x in s.split():
        a, _, n = x.partition("*")
        o += [int(k) for k in a.split(".")] * int(n or 1)
    return o


def lee():
    """{nombre: [teclas de la primera partida, de la segunda...]}"""
    r = {}
    with open(FICHERO, encoding="utf-8") as f:
        for l in f:
            if l[0] != "#":
                n, _, s = l.partition(":")
                r.setdefault(n, []).append(descomprime(s))
    return r


def juega(m, mo, t, cada=1, mira=None, coteja=True):
    """Desde la presentacion pintada: pulsa la barra y juega t. Devuelve cuantas vueltas; si acaba la partida, deja la maquina en la
    presentacion siguiente. mira(i, m, mo) se llama tras cada vuelta."""
    Q.primera(m)
    mo.desde(m)
    for i, k in enumerate(t):
        Q.pulsa(m, k)
        p = m.hasta(M.UNA, M.FIN)
        mo.paso(k)
        assert (p == M.FIN) == bool(mo.e.fin), i
        if p == M.FIN:
            m.pulsa()
            if mira:
                mira(i, m, mo)
            m.hasta(M.ESPERA)
            return i + 1
        if coteja and i % cada == 0:
            assert not Q.distintas(m, mo), (i, Q.distintas(m, mo))
        if mira:
            mira(i, m, mo)
    return len(t)


def busca(semilla, largo=70, veces=400, vueltas=10 ** 6, hasta=65536):
    m, mo = M.Maquina(), Q.Modelo()
    m.enciende()
    Q.primera(m)
    mo.desde(m)
    ct.c_double.in_dll(mo.d, "peso_puntos").value = 0.2
    mo.d.siembra(semilla)
    b, t, antes, total = (ct.c_uint8 * 512)(), [], 0, 0
    while not mo.e.fin and total < hasta and len(t) < vueltas:
        mo.d.busca(b, largo, veces)
        for i in range(6):
            t.append(b[i])
            mo.paso(b[i])
        p = mo.w(M.PUNTOS)
        total += (p - antes) & 0xFFFF
        antes = p
    return t, total


if __name__ == "__main__":
    if sys.argv[1] == "busca":
        t, total = busca(int(sys.argv[2]))
        print("%d vueltas, %d puntos" % (len(t), 10 * total))
        print(comprime(t))
    else:
        m, mo = M.Maquina(), Q.Modelo()
        for n, ps in lee().items():
            m.enciende()
            for k, t in enumerate(ps):
                r0 = m.reloj
                j = juega(m, mo, t, 50)
                c = lambda a: "".join(str(x) for x in mo.e.m[a - 0xA000:a - 0xA000 + 7])      # noqa: E731
                print("%s %d: %d vueltas, %.1f minutos; puntos %s0 (en binario %d), fase %s, quedan %s, naves %d; el record, %d y %s0; aros %d, dobles %d, resucitados %d" % (
                    n, k + 1, j, (m.reloj - r0) / 3579545 / 60, c(0xA00B), mo.w(0xA009), c(0xA014), c(0xA026), mo.e.m[0x1B],
                    m.w(0xA000), "".join(map(str, m.mem[0xA002:0xA009])), mo.e.aros, mo.e.dobles, mo.e.resucitados))
