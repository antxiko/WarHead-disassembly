# Secrets and bugs

## Invincible

![invincible](imagenes/juego_truco_invencible.gif)

**Hold SHIFT and GRAPH down together**, and nothing touches you (the check is at 0x9081). One on its own is no good. Standing still without the cheat we lose the first ship after ten seconds; with it, none.

## Be quiet

With **F4, F5, ESC, TAB, STOP, BS, SELECT and RETURN all at once**, the sound goes off (`cada_interrupcion`, 0xE9F3) and does not come back until the game is loaded again. On a real MSX, eight keys at once may not all get through: we have not checked.

## From 1 to 999999

![the counter goes mad](imagenes/juego_fallo_left.gif)

If there is **one ring** left and the two shots break two balls at once, the counter goes straight past zero. It says 999999, and you have to break **255 more** to get out of the stage.

![the next stage](imagenes/juego_left_fase_2.gif)

*And in the following ones, the 20 comes out with zeros in front.*

## The ring that comes back to life

![it comes back](imagenes/juego_aro_que_revive.gif)

If the two shots hit a ball at once, the first breaks it and the second **puts it back on its feet**. It also lets you count it twice.

With the comet and the wheel, both at once **pay double**.

## The high score that goes down

At 655,360 points, the sum the high score is compared with goes back to zero. We played a game of **655,420 points**, and the next one, **of 3,480, took the high score from it**.

*We caused all these bugs by playing, with the keys alone.*

## A piece of the original program

Among the data, 75 letters of the **text the author wrote** were left (`DATA_resto_del_fuente`, 0xEF35):

    11L: EX DE,HL
    JP 0059H
    ;
    SUB12: LD A,(PATTNO)
    PUSH DE
    LD L,A
    LD H,0
    ADD HL,

It is the same thing that sits, already turned into code, at 0xF268. That is how we know the author called a routine **SUB12** and a variable **PATTNO**: the pattern number.
