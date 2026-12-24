/* Las reglas de War Head escritas otra vez en C, rutina a rutina, sobre las mismas variables que usa el juego (0xA000-0xA2E8). Sin
   pantalla ni sonido: es mil veces mas rapido que la maquina, y por eso sirve para buscar jugadas (tools/partida.py)
   y para dibujar cada vuelta sin la maquina (tools/pinta.py): lleva la tabla de sprites y las filas que ha bajado el fondo. Que hace lo mismo
   que el juego se comprueba variable a variable en tests/test_juego.py. Las direcciones son las del listado. */
#include <stdint.h>
#include <string.h>
typedef uint8_t u8; typedef uint16_t u16;
#define EXP __declspec(dllexport)
typedef struct { u8 m[0x2E9], azar, momento, cuenta, fin; int vueltas, aros, dobles, resucitados; u8 sat[128]; int filas, marcado, suena; } Estado;
EXP Estado e; EXP u8 tabla[64];
#define V(a) e.m[(a) - 0xA000]
#define PAL(a) (V(a) | V((a) + 1) << 8)
enum { ENTRADA, BUCLE, PERDIDA };                              /* cien vueltas antes de que salgan; el bucle; cien vueltas tras caer */
static void pon(int a, int v) { V(a) = v; V(a + 1) = v >> 8; }
static u8 lee(int a) { return a >= 0xA000 && a < 0xA2E9 ? V(a) : 0; }    /* las fichas sin estrenar apuntan a 0x0000: a la BIOS, y fuera de la vista */
static u8 azar(void) { u8 v = tabla[e.azar]; e.azar = (e.azar + 1) & 63; return v; }                                   /* EDEB */
static void suma(int hl, int de) { int i, c = 0; for (i = 5; i >= 0; i--) { int s = V(hl + i) + V(de + i) + c; c = s >= 10; V(hl + i) = c ? s - 10 : s; } V(hl - 1) += c; }
static void resta(int hl, int de) { int i, c = 0; for (i = 5; i >= 0; i--) { int s = V(hl + i) - V(de + i) - c; c = s < 0; V(hl + i) = c ? s + 10 : s; } V(hl - 1) -= c; }
static void puntos(int hl) { e.marcado = 1; pon(0xA009, PAL(0xA009) + V(hl)); suma(0xA00C, hl + 1); }                                  /* 98D9 */
static void anima(u8 *f) {                                                                                             /* ED24 */
    if (f[5] != f[4]) { f[5]++; return; }
    { u8 *t = e.sat + 4 * f[9]; t[0] = f[2]; t[1] = f[3]; t[2] = 4 * (lee((f[6] | f[7] << 8) + f[8]) & 63); t[3] = 1; }          /* ED7E */
    f[5] = 0; f[8] = (f[8] + 1) & 7; if (lee((f[6] | f[7] << 8) + f[8]) == 0xFF) f[8] = 0;
}
static void tira(u8 *f, int t) { f[6] = t; f[7] = t >> 8; }
static void rebota(u8 *f) {                                                                                            /* 929C */
    u8 a = f[3]; if (f[1] == 3) a += 4; else if (f[1] == 7) a -= 4; f[3] = a; if (a >= 8 && a < 0xA9) return;
    if (f[1] == 3) { if (f[0] == 2) tira(f, 0xA0AF); f[3] = 0xA8; f[1] = 7; }
    else if (f[1] == 7) { if (f[0] == 2) tira(f, 0xA0B7); f[3] = 8; f[1] = 3; }
    else if (f[0] == 2) tira(f, 0xA0BF);
}
static void mueve_tipo(int d) {                                                                                        /* 91A8 */
    int q = 0, i, tipo = V(d + 2), n = V(d + 3);
    if (V(d + 4) == V(d + 6)) { q |= 1; V(d + 6) = 0xFF; } if (V(d + 5) == V(d + 7)) { q |= 2; V(d + 7) = 0xFF; }
    for (i = 0; i < n; i++) { u8 *f = &V(PAL(d) + 10 * i);
        if (f[0] & 3) {
            if (tipo == 1 || tipo == 3) {
                if (q & 1) { if (tipo == 3 && !(azar() & 7)) f[1] = f[1] == 3 ? 7 : 3; rebota(f); }
                if (q & 2) { f[2] += 2; if (f[2] >= 0xC2 && f[2] < 0xF0) f[0] = 0; } }
            else if (tipo == 2) {
                if (q & 1) { if (f[1] == 3) f[3] += 2; else if (f[1] == 7) f[3] -= 2; if (f[3] < 8 || f[3] >= 0xA9) f[2] = 0xC0; }
                if (q & 2) { f[2] += 4; if (f[2] >= 0xC5 && f[2] < 0xF0) f[0] = 0; } }
            else if (q & 2) { if (f[2] < 0xC0 || f[2] >= 0xF0) f[2] += tipo == 5 ? -4 : 4; else f[0] = 0; } }
        anima(f);
        if (f[0] == 4 && !(f[8] | f[5])) { f[0] = 1; f[2] = 0xC8; } }
    V(d + 6)++; V(d + 7)++;
}
static void mueve_jugador(int dir) {                                                                                   /* 936B */
    u8 *f = &V(0xA28F); int toca = V(0xA09F) == V(0xA0A0); if (toca) V(0xA0A0) = 0xFF;
    if (toca && (f[0] & 1)) { u8 a = f[3]; int r = dir == 3 || dir == 7 ? dir : -1;
        if (r < 0) { if (V(0xA03A) != dir) { V(0xA03A) = dir; tira(f, 0xA0DF); f[8] = 0; } }
        else { if (V(0xA03A) != r) { V(0xA03A) = r; tira(f, r == 3 ? 0xA0E7 : 0xA0EF); f[8] = 0; } a += r == 3 ? 4 : -4; }
        if (a >= 0xA9) a = 0xA8; if (a < 8) a = 8; f[3] = a; }
    anima(f); if (f[0] == 4 && !(f[8] | f[5])) { f[0] = 0; f[2] = 0xC8; }
    V(0xA0A0)++;
}
static u8 *libre(int t, int n) { for (; n--; t += 10) if (!V(t)) return &V(t); return 0; }
static void nace(u8 *f, int y, int x, int ritmo, int t) { f[0] = 1; f[2] = y; f[3] = x; f[4] = V(ritmo); f[5] = V(ritmo + 1); tira(f, t); f[8] = 0; }
static void dispara(int fuego) {                                                                                       /* 944C */
    u8 *f; if (!(V(0xA28F) & 3)) return; if (!fuego) { V(0xA039) = 0; return; } if (V(0xA039)) return; V(0xA039) = 0xFF;
    if ((f = libre(0xA299, V(0xA092)))) nace(f, V(0xA291) - 8, V(0xA292), 0xA117, 0xA0F7), e.suena = 3;
}
static void dispara_rueda(void) { u8 *f; if (V(0xA02F) & 3 || !V(0xA235)) return; if (azar() & V(0xA0A6)) return;       /* 94C3 */
    if ((f = libre(0xA23F, V(0xA09A)))) nace(f, V(0xA237) + 8, V(0xA238), 0xA119, 0xA0FF); }
static void sale_rueda(void) { u8 *f = &V(0xA235); if (V(0xA0A5) & V(0xA030) || V(0xA02F) || f[0]) return;              /* 950D */
    f[1] = azar() & 1 ? 3 : 7; nace(f, 0xF0, (azar() & 127) + 32, 0xA115, 0xA0D7); }
static void sale_aro(void) { u8 *f; if (V(0xA02F) & 15) return; if (azar() & V(0xA0A3)) return;                         /* 9552 */
    if ((f = libre(0xA1BD, V(0xA07A)))) { f[1] = !(azar() & 3) ? 0 : azar() & 1 ? 3 : 7; nace(f, 0xF0, (azar() & 127) + 32, 0xA10F, 0xA0A7); } }
static void sale_fijo(void) { u8 *f; if (V(0xA02F) & 3) return; if (azar() & V(0xA0A4)) return;                         /* 95AC */
    if ((f = libre(0xA20D, V(0xA082)))) { f[1] = azar() & 1 ? 3 : 7; nace(f, 0xF0, (azar() & 127) + 32, 0xA113, f[1] == 3 ? 0xA0C7 : 0xA0CF); } }
static int cerca(int a, int b) { return (u8)(a + 11 - b) < 23; }
static void estalla(u8 *f) { f[0] = 4; f[4] = f[5] = V(0xA11B); tira(f, 0xA107); f[8] = 0; }
static void choca_aros(void) {                                                                                         /* 96A0 */
    int i, j; for (i = 0; i < V(0xA07A); i++) { u8 *f = &V(0xA1BD + 10 * i); int golpes = 0; if (!(f[0] & 3)) continue;
        for (j = 0; j < V(0xA092); j++) { u8 *d = &V(0xA299 + 10 * j); if (!d[0] || !cerca(f[2], d[2]) || !cerca(f[3], d[3])) continue;
            d[2] = d[3] = 0xF0; golpes++;
            if (f[0] == 2) { pon(0xA024, PAL(0xA024) - 1); resta(0xA027, 0xA071); e.aros++; estalla(f); puntos(0xA124); e.suena = 6; }
            else { if (f[0] == 4) e.resucitados++; f[0] = 2; f[4] = f[5] = V(0xA111); puntos(0xA11D); e.suena = 7; tira(f, f[1] == 3 ? 0xA0B7 : f[1] == 7 ? 0xA0AF : 0xA0BF); f[8] = 0; } } }
}
static void choca_grupo(int t, int n, int p) {                                                                         /* 9632 */
    int i, j; for (i = 0; i < n; i++) { u8 *f = &V(t + 10 * i); if (!(f[0] & 3)) continue;
        for (j = 0; j < V(0xA092); j++) { u8 *d = &V(0xA299 + 10 * j); if (!d[0] || !cerca(f[2], d[2]) || !cerca(f[3], d[3])) continue;
            if (f[0] == 4) e.dobles++; estalla(f); d[2] = d[3] = 0xF0; puntos(p); e.suena = p == 0xA132 ? 4 : 5; } }
}
static void choca_jugador(void) {                                                                                      /* 9781 */
    int i; u8 *p = &V(0xA28F); if (!(p[0] & 1)) return;
    for (i = 0; i < 21; i++) { u8 *f = &V(0xA1BD + 10 * i); if ((f[0] & 3) && cerca(p[2], f[2]) && cerca(p[3], f[3])) { estalla(p); e.suena = 8; return; } }
}
static void vuelta(int dir, int fuego, int truco) {                                                                    /* 900C */
    int s = V(0xA02D), n = V(0xA02E);
    if (s & 1) mueve_tipo(0xA077); if (s & 2) mueve_tipo(0xA07F); if (s & 4) mueve_tipo(0xA087); if (s & 16) mueve_tipo(0xA08F); if (s & 32) mueve_tipo(0xA097);
    if (s & 8) mueve_jugador(dir); if (s & 64) { if (V(0xA0A1) == V(0xA0A2)) V(0xA0A2) = 0xFF, e.filas++; V(0xA0A2)++; }
    if (n & 16) dispara(fuego); if (n & 32) dispara_rueda(); if (n & 4) sale_rueda(); if (n & 1) sale_aro(); if (n & 2) sale_fijo();
    choca_aros(); choca_grupo(0xA20D, V(0xA082), 0xA12B); choca_grupo(0xA235, 1, 0xA132); if (!truco) choca_jugador();
    pon(0xA02F, PAL(0xA02F) + 1); e.vueltas++;
}
static void otra_nave(void) {                                                                                          /* 9AD5 */
    int i; for (i = 0; i < 21; i++) V(0xA1BF + 10 * i) = 0xC0;
    for (i = 0; i < 8; i++) { V(0xA29B + 10 * i) = 0xEF; V(0xA29C + 10 * i) = 0xC8; }
    V(0xA28F) = 1; pon(0xA295, 0xA0DF); V(0xA02D) = 0x7F; V(0xA02E) = 0x10; e.momento = ENTRADA; e.cuenta = 100;
}
static void fase(void) { suma(0xA015, 0xA071); pon(0xA012, PAL(0xA012) + 1); pon(0xA024, V(0xA063)); memcpy(&V(0xA027), &V(0xA064), 6); otra_nave(); }   /* 9A95 */
/* una vuelta con esas teclas, y lo que el juego hace hasta la siguiente */
EXP void paso(int dir, int fuego, int truco) {
    if (e.fin) return; e.suena = 0; vuelta(dir, fuego, truco);
    if (e.momento != BUCLE) { if (--e.cuenta) return; if (e.momento == ENTRADA) { V(0xA02E) = 0x7F; e.momento = BUCLE; return; }
        pon(0xA291, 0x58A0); V(0xA02D) = 0; resta(0xA01E, 0xA071); if (!--V(0xA01B)) { e.fin = 1; return; } otra_nave(); return; }
    if (!V(0xA03B) && PAL(0xA009) >= PAL(0xA03F)) { V(0xA01B)++; suma(0xA01E, 0xA071); V(0xA03B) = 1; e.suena = 2; }
    if (!V(0xA024)) { V(0xA02E) = V(0xA02D) = 0; pon(0xA009, PAL(0xA009) + PAL(0xA05B)); suma(0xA00C, 0xA05D); e.marcado = 1; e.suena = 1; fase(); return; }
    if (!V(0xA28F)) { V(0xA02E) = 0; e.momento = PERDIDA; e.cuenta = 100; }
}
EXP int tamano(void) { return sizeof(Estado); }

/* ---------------------------------------------------------------- el buscador */
static uint32_t dado = 1; static int tira_dado(int n) { dado = dado * 1103515245u + 12345u; return (dado >> 16 & 0x7FFF) % n; }
EXP void siembra(int s) { dado = s; }
EXP double peso_aro = 60, peso_puntos = 0.02; EXP int pasarse;
/* Prueba `veces` planes de `largo` vueltas: ir a una X, quedarse, y disparar o no cada cuatro vueltas. En mejor deja las teclas del que mas
   vale: bits 0-1, quieto, derecha o izquierda; bit 2, el disparo. Devuelve cuanto vale. */
EXP double busca(u8 *mejor, int largo, int veces) {
    Estado base = e; u8 plan[512]; double tope = -1e30; int k, i;
    for (k = 0; k < veces; k++) { double v; int x1 = 8 + 4 * tira_dado(41), x2 = 8 + 4 * tira_dado(41), corte = tira_dado(largo), prisa = tira_dado(4), vidas = 0; e = base;
        if (k & 1 && k > 1) { x2 = x1; } if (k == 0) x1 = x2 = V(0xA292);
        int p0 = PAL(0xA009), a0 = e.aros, muerte = 0;
        for (i = 0; i < largo; i++) { int x = V(0xA292), o = i < corte ? x1 : x2, t = x < o ? 1 : x > o ? 2 : 0, f = !(i & 1) && (prisa == 0 ? 0 : prisa == 1 ? 1 : tira_dado(6) == 0);
            plan[i] = t | f << 2; paso(t == 1 ? 3 : t == 2 ? 7 : 0, f, 0); if (V(0xA28F) != 1 && !muerte) { muerte = i + 1; break; } }
        for (i = 0, vidas = 0; i < 2; i++) vidas += V(0xA299 + 10 * i) != 0;
        v = peso_aro * (e.aros - a0) + peso_puntos * (u16)(PAL(0xA009) - p0) - 2 * vidas - (muerte ? 1e6 - 1000.0 * muerte : 0);
        if (PAL(0xA024) > 100 && V(0xA024) && !pasarse) v -= 5e5;                                                                 /* el fallo de LEFT: se evita */
        { int j, x = V(0xA292); for (j = 0; j < 21; j++) if (V(0xA1BD + 10 * j) == 2) v += 8; v -= 0.02 * (x > 88 ? x - 88 : 88 - x); }
        if (v > tope) { tope = v; memset(mejor, 0, largo); memcpy(mejor, plan, muerte ? muerte : largo); } }
    e = base; return tope;
}
