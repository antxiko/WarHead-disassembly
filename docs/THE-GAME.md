# The game

![the first stage](imagenes/juego_fase_1.gif)

*The first stage, in full.*

The ship is at the bottom and only moves sideways. **To clear a stage you have to break 20 rings**, two shots each: the first turns it into a ball and the second breaks it. Everything else gives points, but does not count.

**All the stages are the same, and there is no ending.** The game counts which stage you are on, but nothing looks at that number: no more enemies come, and they go no faster.

## The controls

| | |
|---|---|
| Left, right, or joystick 1 | move the ship |
| Space or button | shoot |
| STOP | pause |

There can be no more than **two shots** on the screen. Missing one costs a second, which is what it takes to go off the top.

## The panel

![the panel](imagenes/partida_vacia.png)

| | |
|---|---|
| STAGE | the stage |
| LEFT | the rings still to break |
| BEAM | the ships you have |

## Ships and points

Three ships. You lose one just by touching something (`choca_jugador`, 0x9781).

![losing a ship](imagenes/juego_nave_perdida.gif)

At **10,000 points** you get another, and there are no more in the whole game.

![the extra ship](imagenes/juego_nave_de_regalo.gif)

Clearing a stage is 1,000 points.

![game over](imagenes/juego_final_de_partida.gif)

## 54 minutes

We played a game of **103 stages and 655,420 points**, with the keys alone and from switching the computer on. The keys are chosen by a program of ours, and are in `tools/partidas.txt`. Stage 103 is the same as the first.
