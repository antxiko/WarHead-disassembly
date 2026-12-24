"""Lo que se comprueba ejecutando el disquete. Hacen falta PIL, numpy, gcc, la BIOS de un MSX1 japones y su ROM de disco: sin ellas, falla."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import modelo as Q  # noqa: E402
import partida as J  # noqa: E402
import pinta as P  # noqa: E402
import sonidos as S  # noqa: E402

m, mo = M.Maquina(), Q.Modelo()
PARTIDAS = J.lee()


def cifras(a):
    return int("".join(str(m.mem[a + i]) for i in range(6)))


class Carga(unittest.TestCase):
    def test_la_pantalla_de_carga_no_se_ve(self):
        """BLOAD ,S deja los 7.161 bytes en la VRAM, pero los colores siguen a cero: la pantalla es del color del borde."""
        m.d.prepara()
        self.assertIsNotNone(m.hasta_con_disco(0x9F))
        s = F.FICHEROS["WARH.SCR"][7:]
        self.assertEqual(bytes(m.vram[0:len(s)]), s)
        self.assertEqual(set(m.vram[0x2000:0x3800]), {0})
        self.assertEqual(set(m.indices()), {7})

    def test_pisa_la_memoria_del_disk_basic(self):
        m.d.prepara()
        m.hasta_con_disco(0x9F)
        self.assertEqual(m.w(0xFC4A), 0xDE77)                                                   # HIMEM antes del CLEAR: el juego trabaja mas arriba
        self.assertEqual(bytes(m.mem[0xFD9F:0xFDA2]).hex(), "f7012b")                           # el gancho de la interrupcion, de la ROM de disco
        m.cuadros(30)
        m.pulsa("espacio")
        m.cuadros(5)
        m.pulsa()
        self.assertIsNotNone(m.hasta_con_disco(0xCF6C))
        a = bytes(m.mem[0xE990:0xF290])
        self.assertIsNotNone(m.hasta(0xCF77))
        b = bytes(m.mem[0xE990:0xF290])
        self.assertEqual(b, F.B(0xE990, 0x900))
        self.assertGreater(sum(x != y and x != 0 for x, y in zip(a, b)), 900)                   # habia cosas del disco


class Partida(unittest.TestCase):
    def test_presentacion_y_final(self):
        m.enciende()
        self.assertEqual(P.distintos(P.titulo(), bytes(m.vram)), [])
        self.assertEqual(bytes(m.vr)[:7], P.REGISTROS[:7])
        Q.primera(m)
        m.mem[M.NAVES] = 1                                                                      # con una sola nave; solo para llegar antes
        m.pulsa()
        self.assertIsNotNone(m.hasta(0x9BED))
        self.assertEqual([i for i in P.distintos(P.fin(), bytes(m.vram)) if i < 0x3800], [])

    def test_imagen_y_reglas_vuelta_a_vuelta(self):
        """2.600 vueltas (dos fases): las variables del juego y los 16 KB de la VRAM, contra el modelo y contra lo dibujado desde el disquete."""
        m.enciende()
        n = []

        def mira(i, m, mo):
            self.assertEqual(P.distintos(P.partida(mo.e), bytes(m.vram)), [], i)
            n.append(i)
        J.juega(m, mo, PARTIDAS["larga"][0][:2600], 1, mira)
        self.assertEqual(len(n), 2600)
        self.assertEqual(mo.w(0xA012), 3)

    def test_cuanto_dura_una_vuelta(self):
        m.enciende()
        Q.primera(m)
        r = m.reloj
        for k in PARTIDAS["larga"][0][:1100]:
            Q.pulsa(m, k)
            m.hasta(M.UNA)
        self.assertAlmostEqual((m.reloj - r) / 1100 / 3579.545, 23.2, delta=0.3)                # milisegundos

    def test_la_partida_larga_y_el_record(self):
        """Con teclas, desde el encendido: pasa de 655.360 puntos, la cuenta en binario da la vuelta y la siguiente partida, de 3.480, se queda con el record."""
        m.enciende()
        a, b = PARTIDAS["larga"]
        J.juega(m, mo, a, 100)
        self.assertEqual((cifras(0xA003), m.w(0xA000), mo.w(0xA012), mo.e.aros), (65542, 6, 103, 2041))
        J.juega(m, mo, b, 100)
        self.assertEqual((cifras(0xA003), m.w(0xA000)), (348, 348))

    def test_left_da_la_vuelta(self):
        m.enciende()
        v = []

        def mira(i, m, mo):
            if i == 1166:
                v.append((m.w(M.FALTAN), cifras(0xA027), mo.e.aros))
        J.juega(m, mo, PARTIDAS["left"][0], 100, mira)
        self.assertEqual(v, [(0xFFFF, 999999, 21)])
        self.assertEqual((mo.e.aros, mo.w(0xA012), m.mem[0xA026]), (276, 2, 0xFF))              # 255 aros mas; y el resto queda en LEFT

    def test_aro_que_revive_y_tiro_doble(self):
        m.enciende()
        v = {}

        def mira(i, m, mo):
            v[i] = (mo.w(0xA009), mo.e.resucitados, mo.e.dobles, mo.e.aros, bytes(m.mem[0xA1BD + 10 * k] for k in range(5)))
        J.juega(m, mo, PARTIDAS["larga"][0][:3870], 1, mira)
        a, b = v[1486], v[1487]
        self.assertEqual((b[0] - a[0], b[1] - a[1], b[3] - a[3]), (8, 1, 1))                    # 50 + 30 puntos: roto y vivo a la vez
        self.assertEqual([(x, y) for x, y in zip(a[4], b[4]) if x != y], [])                    # sigue en el estado 2
        a, b = v[3867], v[3868]
        self.assertEqual((b[0] - a[0], b[2] - a[2]), (30, 1))                                   # dos tiros a la vez: 150 dos veces


class Secretos(unittest.TestCase):
    def test_shift_y_graph(self):
        m.enciende()
        e = m.guarda()
        for truco, naves in ((0, 2), (8, 3)):
            m.recupera(e)
            J.juega(m, mo, [truco] * 1500, 10)
            self.assertLessEqual(m.mem[M.NAVES], naves)
        self.assertEqual(m.mem[M.NAVES], 3)
        m.recupera(e)                                                                           # con una sola de las dos no vale
        Q.primera(m)
        m.pulsa("graph")
        m.vueltas(1500, cual=M.UNA)
        self.assertLess(m.mem[M.NAVES], 3)

    def test_callarlo_todo(self):
        m.enciende()
        m.pulsa("f4", "f5", "esc", "tab", "stop", "bs", "select", "return")
        m.cuadros(3)
        m.pulsa()
        self.assertEqual((m.mem[0xFD9F], m.mem[0xE999], m.psg[7]), (0xC9, 0xFF, 0xFF))
        m.sonidos()
        J.juega(m, mo, PARTIDAS["larga"][0][:300], 100)
        self.assertEqual({r for _, r, _ in m.sonidos()} & {0, 1, 2, 3, 4, 5, 8, 9}, set())      # ni un tono en toda la partida

    def test_stop_es_la_pausa(self):
        m.enciende()
        m.empieza()
        m.pulsa("stop")
        self.assertIsNotNone(m.hasta(0x9BFD))
        m.pulsa()
        m.cuadros(5)
        v = m.w(M.VUELTA)
        m.cuadros(200)
        self.assertEqual(m.w(M.VUELTA), v)
        m.pulsa("stop")
        m.cuadros(5)
        m.pulsa()
        self.assertIsNotNone(m.hasta(M.BUCLE))


class Sonido(unittest.TestCase):
    def test_los_ocho(self):
        """Lo que el motor escribe en el PSG es lo que tools/sonidos.py saca de las tiras."""
        for n in S.NOMBRES:
            m.enciende()
            m.cuadros(5)
            self.assertEqual(m.hasta(M.ESPERA), M.ESPERA)
            m.sonidos()
            m.z.sp -= 2
            m.pw(m.z.sp, M.ESPERA)
            m.z.a, m.z.pc = n, 0xE990
            m.cuadros(90)
            self.assertEqual([(r, v) for _, r, v in m.sonidos()], [x for c in S.cuadros(n) for x in c], n)


class Copias(unittest.TestCase):
    def test_el_cartucho_y_las_cintas(self):
        if not os.path.isdir(os.path.join(RAIZ, "work", "otros")):
            self.skipTest("las otras copias van en work/otros y no se distribuyen")
        import copias as C
        c = C.lee("x.rom")
        self.assertEqual([0x9000 + i for i in range(len(F.PROGRAMA)) if c[0x30 + i] != F.PROGRAMA[i]], [0xCF77])
        antes = bytes(m.cartucho)
        m.cartucho[:] = list(c)
        m.d.prepara()
        try:
            self.assertIsNotNone(m.hasta(0x9A00, tope=1000))                                    # el cartucho, desde el encendido
            self.assertIsNotNone(m.hasta(M.ESPERA))
            self.assertEqual(P.distintos(P.titulo(), bytes(m.vram)), [])
        finally:
            m.cartucho[:] = list(antes)
        t = C.cintas()
        self.assertEqual(t["destroyer"], t["avenger"])
        self.assertEqual(t["alienoid"], t["alienoid_2"])
        for n in ("destroyer", "alienoid"):                                                     # sus presentaciones, ejecutadas
            p = t[n][0]
            m.enciende()
            m.mem[0x9000:0x9000 + len(p)] = list(p)
            m.mem[0xE990:0xF290] = list(p[0x3668:0x3F68])
            m.z.pc = 0x9A00
            self.assertIsNotNone(m.hasta(M.ESPERA))
            self.assertEqual(P.distintos(P.titulo(p), bytes(m.vram)), [], n)


if __name__ == "__main__":
    unittest.main()
