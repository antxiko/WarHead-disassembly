# El juego

![la primera fase](../imagenes/juego_fase_1.gif)

*La primera fase, entera.*

La nave va abajo y solo se mueve a los lados. **Para pasar de fase hay que romper 20 aros**, a dos tiros cada uno: el primero lo convierte en bola y el segundo la rompe. Lo demás da puntos, pero no cuenta.

**Todas las fases son iguales, y no hay final.** El juego cuenta por qué fase vas, pero nadie mira ese número: ni salen más enemigos, ni van más deprisa.

## Los controles

| | |
|---|---|
| Izquierda, derecha, o el mando 1 | mover la nave |
| Espacio o botón | disparar |
| STOP | pausa |

No puede haber más de **dos disparos** en la pantalla. Fallar uno cuesta un segundo, que es lo que tarda en salir por arriba.

## El panel

![el panel](../imagenes/partida_vacia.png)

| | |
|---|---|
| STAGE | la fase |
| LEFT | los aros que faltan |
| BEAM | las naves que quedan |

## Naves y puntos

Tres naves. Se pierde una con solo tocar algo (`choca_jugador`, 0x9781).

![perder una nave](../imagenes/juego_nave_perdida.gif)

A los **10.000 puntos** te dan otra, y ya no hay más en toda la partida.

![la nave de regalo](../imagenes/juego_nave_de_regalo.gif)

Pasar de fase son 1.000 puntos.

![fin de la partida](../imagenes/juego_final_de_partida.gif)

## 54 minutos

Hemos jugado una partida de **103 fases y 655.420 puntos**, solo con las teclas y desde encender el ordenador. Las teclas las elige un programa nuestro, y están en `tools/partidas.txt`. La fase 103 es igual que la primera.
