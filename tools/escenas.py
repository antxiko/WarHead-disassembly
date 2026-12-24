#!/usr/bin/env python3
"""Los GIF. Los jugados: el juego corre en la maquina con las teclas de tools/partidas.txt; de ella solo se toma cuanto dura cada vuelta, y cada
imagen la hace tools/pinta.py desde el disquete. En cada imagen se compara la VRAM entera. No se toca la memoria.
Los sueltos (anim_): una tira de sprites, cada dibujo las vueltas que dura en el juego, a 23,2 ms por vuelta.   Uso: escenas.py CARPETA [nombre...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import modelo as Q  # noqa: E402
import partida as J  # noqa: E402
import pinta as P  # noqa: E402

# nombre: (partida, cual, desde que vuelta, hasta cual)
TOMAS = {
    "juego_fase_1": ("larga", 0, 0, 1330),
    "juego_rueda": ("larga", 0, 500, 700),
    "juego_aro_que_revive": ("larga", 0, 1440, 1560),
    "juego_nave_de_regalo": ("larga", 0, 1800, 1920),
    "juego_fallo_left": ("left", 0, 1080, 1290),
    "juego_left_fase_2": ("left", 0, 10330, 10478),
    "juego_truco_invencible": ("truco", 0, 100, 700),
    "juego_nave_perdida": ("larga", 1, 980, 1220),
    "juego_final_de_partida": ("larga", 1, 2060, 2268),
}
# nombre: (tira, vueltas por dibujo)
SUELTOS = {
    "anim_aro": (0xA0A7, 0xA10F), "anim_bola": (0xA0AF, 0xA111), "anim_cometa_derecha": (0xA0C7, 0xA113), "anim_cometa_izquierda": (0xA0CF, 0xA113),
    "anim_rueda": (0xA0D7, 0xA115), "anim_nave_recta": (0xA0DF, None), "anim_nave_derecha": (0xA0E7, None), "anim_nave_izquierda": (0xA0EF, None),
    "anim_disparo": (0xA0F7, 0xA117), "anim_disparo_rueda": (0xA0FF, 0xA119), "anim_estallido": (0xA107, 0xA11B)}
VUELTA = 0.0232                                                        # segundos; medido en tests/test_juego.py


def gif(tomas, ruta, amplia=1):
    """tomas: [(imagen, segundos)]. Las iguales seguidas se juntan; el tiempo se redondea acumulado."""
    q = []
    for im, s in tomas:
        if q and q[-1][0].tobytes() == im.tobytes():
            q[-1][1] += s
        else:
            q.append([im, s])
    ims, ds, t, puesto = [], [], 0.0, 0
    for im, s in q:
        t += s
        d = max(2, round(100 * t) - puesto)
        puesto += d
        ims.append(im.resize((im.width * amplia, im.height * amplia), 0) if amplia > 1 else im)
        ds.append(10 * d)
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=ds, loop=0, optimize=False, disposal=1)
    return len(ims), puesto / 100


def jugados(d, solo=()):
    m, mo = M.Maquina(), Q.Modelo()
    ps = J.lee()
    mal = 0
    for n, (que, cual, a, b) in TOMAS.items():
        if solo and n not in solo:
            continue
        m.enciende()
        if cual:                                                       # tras la primera; su record sale en el panel
            J.juega(m, mo, ps[que][0], 10 ** 9)
        o, v = [], {"r": 0, "c": 0, "k": 0}

        def mira(i, m, mo):
            r, v["r"] = v["r"], m.reloj
            if i < a or i > b:
                return
            if mo.e.fin:
                w = P.fin()
            elif (i - a) % 2 and i < b:                                # una imagen cada dos vueltas
                v["k"] += m.reloj - r
                return
            else:
                w = P.partida(mo.e)
                malos = P.distintos(w, bytes(m.vram))
                v["c"] += 1
                v["mal"] = v.get("mal", 0) + len(malos)
            if o:
                o[-1][1] = (v["k"] + m.reloj - r) / 3579545
            v["k"] = 0
            o.append([P.imagen(w), 2.0])
        J.juega(m, mo, ps[que][cual][:b + 1], 10 ** 9, mira)
        k, s = gif(o, os.path.join(d, n + ".gif"))
        mal += v.get("mal", 0)
        print("%-26s %4d imagenes, %5.1f s, %4d KB; %d comparadas, %d bytes distintos" % (
            n, k, s, os.path.getsize(os.path.join(d, n + ".gif")) // 1024, v["c"], v.get("mal", 0)), flush=True)
    return mal


def un_sprite(n):
    from PIL import Image
    b, k = F.sprite(n)
    im = Image.new("P", (16, 16), 0)
    im.putpalette(sum(map(list, P.PALETA), []))
    im.putdata([k if b[(x >> 3) * 16 + y] >> (7 - (x & 7)) & 1 else 0 for y in range(16) for x in range(16)])
    return im


def sueltos(d, solo=()):
    for n, (t, r) in SUELTOS.items():
        if solo and n not in solo:
            continue
        vueltas = (F.B(r)[0] if r else F.B(0xA28F + 4)[0]) + 1
        ims = [(un_sprite(i), vueltas * VUELTA) for i in F.tira(t)]
        k, s = gif(ims, os.path.join(d, n + ".gif"), 8)
        print("%-26s %d dibujos (%s), %d vueltas cada uno" % (n, len(ims), " ".join(map(str, F.tira(t))), vueltas))
    if not solo or "anim_fondo" in solo:                               # ocho filas y vuelve a estar igual
        from PIL import Image
        v = P.campo()
        im = Image.frombytes("P", (256, 192), P.indices(v, False))
        im.putpalette(sum(map(list, P.PALETA), []))
        c = im.crop((8, 0, 184, 192))
        o = []
        for i in range(8):
            q = Image.new("P", c.size, 0)
            q.putpalette(c.getpalette())
            q.paste(c.crop((0, 0, 176, 192 - 8 * i)), (0, 8 * i))
            if i:
                q.paste(c.crop((0, 192 - 8 * i, 176, 192)), (0, 0))
            o.append((q, 3 * VUELTA))
        print("anim_fondo", gif(o, os.path.join(d, "anim_fondo.gif"), 2))


if __name__ == "__main__":
    c = sys.argv[1] if len(sys.argv) > 1 else "work/web"
    os.makedirs(c, exist_ok=True)
    s = sys.argv[2:]
    sueltos(c, s)
    sys.exit(1 if jugados(c, s) else 0)
