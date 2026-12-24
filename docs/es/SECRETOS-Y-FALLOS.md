# Secretos y fallos

## Invencible

![invencible](../imagenes/juego_truco_invencible.gif)

**Mantén SHIFT y GRAPH apretadas a la vez**, y nada te toca (la comprobación está en 0x9081). Con una sola no vale. Quietos y sin el truco, perdemos la primera nave a los diez segundos; con él, ninguna.

## Que se calle

Con **F4, F5, ESC, TAB, STOP, BS, SELECT y RETURN a la vez**, el sonido se apaga (`cada_interrupcion`, 0xE9F3) y no vuelve hasta cargar otra vez el juego. En un MSX de verdad, ocho teclas a la vez quizá no lleguen todas: no lo hemos comprobado.

## De 1 a 999999

![el contador se vuelve loco](../imagenes/juego_fallo_left.gif)

Si queda **un aro** y los dos disparos rompen dos bolas a la vez, el contador pasa de largo el cero. Pone 999999, y hay que romper **255 más** para salir de la fase.

![la fase siguiente](../imagenes/juego_left_fase_2.gif)

*Y en las siguientes, el 20 sale con ceros delante.*

## El aro que revive

![revive](../imagenes/juego_aro_que_revive.gif)

Si los dos disparos le dan a la vez a una bola, el primero la rompe y el segundo **la vuelve a poner en pie**. Vale, además, para contarla dos veces.

Con la cometa y la rueda, los dos a la vez **cobran el doble**.

## El récord que baja

A los 655.360 puntos, la cuenta con que se compara el récord vuelve a cero. Hicimos una partida de **655.420 puntos**, y la siguiente, **de 3.480, le quitó el récord**.

*Todos estos fallos los hemos provocado jugando, solo con las teclas.*

## Un trozo del programa original

Entre los datos quedaron 75 letras del **texto que escribió el autor** (`DATA_resto_del_fuente`, 0xEF35):

    11L: EX DE,HL
    JP 0059H
    ;
    SUB12: LD A,(PATTNO)
    PUSH DE
    LD L,A
    LD H,0
    ADD HL,

Es lo mismo que hay, ya convertido en código, en 0xF268. Así sabemos que llamaba **SUB12** a una rutina y **PATTNO** a una variable: el número de dibujo.
