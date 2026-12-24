"""Lo que se comprueba con el disquete y los listados, sin numpy ni PIL ni emulador."""
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import basic as B  # noqa: E402
import disco  # noqa: E402
import formatos as F  # noqa: E402
import programa  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def instrucciones(n):
    return [l for l in lee("src", n + ".asm").split("\n") if re.match(r"\t.*;[0-9a-f]{4}", l) and "\tdef" not in l]


class Disquete(unittest.TestCase):
    def test_cuatro_ficheros(self):
        self.assertEqual([(f[0], f[1]) for f in disco.Disco().ficheros(True)],
                         [("W-HEAD.BAS", 107), ("W-HEAD1.BIN", 16256), ("WARH.SCR", 7168), ("AUTOEXEC.BAS", 23)])

    def test_cabecera_del_juego(self):
        self.assertEqual(F.FICHEROS["W-HEAD1.BIN"][:7].hex(), "fe009078cf6ccf")               # 9000-CF78, arranca en CF6C
        self.assertEqual(len(F.PROGRAMA), 0x3F79)

    def test_la_pantalla_de_carga_esta_cortada(self):
        p = F.FICHEROS["WARH.SCR"]
        self.assertEqual(p[:7].hex(), "fe0000ff3f0000")                                        # dice 16 KB
        self.assertEqual(len(p) - 7, 7161)                                                     # y la tabla de colores empieza en 0x2000

    def test_el_basic_da_sus_bytes(self):
        for k in programa.BAS:
            self.assertEqual(b"\xff" + B.programa(lee("src", k[:-4].lower() + ".bas")), F.FICHEROS[k])


class Listados(unittest.TestCase):
    def test_comentadas_mas_de_la_mitad(self):
        n = c = 0
        for q in disco.TROZOS:
            ls = instrucciones(q)
            n += len(ls)
            c += sum(";" in re.split(r";[0-9a-f]{4}", l, maxsplit=1)[1] for l in ls)
        self.assertEqual(n, 2277)
        self.assertGreater(c / n, 0.5)

    def test_todo_con_nombre(self):
        for q in disco.TROZOS:
            self.assertNotRegex(lee("src", q + ".asm"), r"\bL_[0-9A-F]{4}\b")

    def test_los_datos_son_los_del_disquete(self):
        for q in disco.TROZOS:
            for l in lee("src", q + ".asm").split("\n"):
                m = re.match(r"\tdefb ([0-9a-fh,]+)\t+;\s?([0-9a-f]{4})", l)
                if m:
                    b = bytes(int(x.rstrip("h"), 16) for x in m.group(1).split(","))
                    self.assertEqual(b, F.B(int(m.group(2), 16), len(b)), l)

    def test_nada_de_otro_juego(self):
        malas = re.compile(r"chiemi|butamaru|eggerland|locke\b|jackie|helicoptero|konami|namcot|dizzy|protector|swing|bokepin|philips|cartucho", re.I)
        for d in ("src", "tools"):
            for n in os.listdir(os.path.join(RAIZ, d)):
                if n.endswith((".asm", ".notes", ".bas", ".tsv", ".entries")) or n in ("formatos.py", "pinta.py", "modelo.py", "modelo.c", "partida.py", "escenas.py", "imagenes.py", "sonidos.py", "programa.py", "disco.py"):
                    self.assertIsNone(malas.search(lee(d, n)), n)


class Juego(unittest.TestCase):
    def test_textos_traducidos(self):
        t = [l.split("\t") for l in lee("tools", "traducciones.tsv").split("\n") if l]
        self.assertEqual([x[1] for x in t[:-2]], [F.se_lee(r[3]) for _, a in F.titulos() for r in F.rotulos(a)])
        self.assertTrue(all(len(x) == 4 and all(x) for x in t))

    def test_nadie_lee_el_numero_de_fase(self):
        """0xA012 solo sale en 0x9A9E y 0x9AA2, y ninguna tabla apunta a ella: todas las fases son iguales."""
        self.assertEqual([m.start() + 0x9000 for m in re.finditer(b"\x12\xa0", F.PROGRAMA)], [0x9A9F, 0x9AA3])

    def test_los_ajustes_no_los_escribe_nadie(self):
        """Ni una instruccion escribe en 0xA05B-0xA076 ni en 0xA0A3-0xA1BC."""
        for q in ("warhead", "rutinas"):
            for l in instrucciones(q):
                m = re.match(r"\tld \(0?([0-9a-f]{4})h\),", l)
                if m:
                    self.assertFalse(0xA05B <= int(m[1], 16) < 0xA077 or 0xA0A3 <= int(m[1], 16) < 0xA1BD, l)

    def test_puntos(self):
        for a, v in ((0xA11D, 3), (0xA124, 5), (0xA12B, 15), (0xA132, 100)):
            self.assertEqual((F.B(a)[0], int("".join(map(str, F.B(a + 1, 6))))), (v, v))
        self.assertEqual((F.W(0xA05B), F.B(0xA063)[0], F.B(0xA06A)[0], F.W(0xA03F)), (100, 20, 3, 1000))

    def test_las_tres_tiras_de_la_bola_son_iguales(self):
        self.assertEqual(F.B(0xA0AF, 8), F.B(0xA0B7, 8))
        self.assertEqual(F.B(0xA0AF, 8), F.B(0xA0BF, 8))

    def test_el_azar(self):
        t = F.B(0xEE01, 64)
        self.assertEqual([sum(not x & k for x in t) for k in (1, 3, 7)], [28, 12, 5])

    def test_sonidos_sin_las_ordenes_que_no_se_usan(self):
        self.assertEqual([F.sonido(n)[0] for n in range(1, 9)], list("CCCBAAAC"))              # y ninguna tira lleva FF ni FC
        for a in range(0xEB1C, 0xEC38):
            self.assertNotIn(F.B(a)[0], (0xFF, 0xFC))

    def test_dibujos_en_blanco(self):
        lisas = [i for i in range(48) if F.ficha(i) == (b"\x11" * 32, b"\x11" * 32)]
        negras = [i for i in range(48) if F.ficha(i) == (b"\xff" * 32, b"\x10" * 32)]
        self.assertEqual((lisas, negras), ([0] + list(range(20, 48)), list(range(9, 20))))
        self.assertEqual(set(sum(F.plano(), [])), {5, 6, 7, 8})
        self.assertEqual([i for i in range(64) if F.B(0xBC00 + 32 * i, 32) != b"\x11" * 32], list(range(44)))
        u = set(sum((F.tira(0xA0A7 + 8 * i) for i in range(13)), []))
        self.assertEqual(u, set(range(44)))                                                    # y las tiras los usan todos

    def test_el_fuente_que_queda(self):
        t = F.B(0xEF35, 75)
        self.assertEqual(t, b"11L: EX DE,HL\rJP 0059H\r;\rSUB12: LD A,(PATTNO)\rPUSH DE\rLD L,A\rLD H,0\rADD HL,")
        self.assertEqual(F.B(0xF268, 4), b"\xeb\xc3\x59\x00")                                  # EX DE,HL / JP 0059H
        self.assertEqual(F.B(0xF26C, 8), b"\x3a\x9d\xef\xd5\x6f\x26\x00\x29")                  # LD A,(EF9D) / PUSH DE / LD L,A / LD H,0 / ADD HL,HL


if __name__ == "__main__":
    unittest.main()
