# Por dentro

## Rehacer el disquete

El disquete no se distribuye. Con el tuyo en la raíz como `warhead.dsk` (737.280 bytes, sha1 `3ea34be5ad022988baf2493ec70bba85aea9792b`):

    make comprueba    # el sha256 del volcado
    make              # los listados, el disquete montado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

El juego está repartido en tres listados: el juego, sus rutinas de sonido y dibujo, y el trozo que las coloca en su sitio.

## Las cifras

| | |
|---|---|
| bytes del juego | 16.249 |
| de ellos, código | 4.440 |
| y datos, con nombre | 11.809 |
| bytes sin identificar | 0 |
| instrucciones | 2.277 |
| instrucciones comentadas | 1.251 (54,9 %) |
| rutinas y etiquetas | 249 |

## Las comprobaciones

- **1.595 pantallas** de los GIF, pintadas desde el disquete y comparadas con él en marcha: 0 bytes distintos.
- Las reglas del juego, escritas otra vez aparte: **2.600 vueltas seguidas** iguales a las suyas.

El ritmo está medido en nuestro emulador, no en un MSX.

## Cómo está hecho

El juego **no espera a la pantalla**: va tan deprisa como puede, unas 43 vueltas por segundo.

Guardó sin querer lo que había en la memoria: el fondo de una partida ya empezada. Lo grabaron después de probarlo.

## La memoria

| Dirección | Qué hay |
|---|---|
| 0x9000 | el juego |
| 0xA000 | los ajustes y las variables |
| 0xA012 | la fase, que nadie lee |
| 0xA024 | los aros que faltan |
| 0xA139 | el fondo |
| 0xAE40 | las letras |
| 0xB000 | las piezas del fondo |
| 0xBC00 | los sprites |
| 0xE990 | las rutinas de sonido y dibujo |
| 0xEE01 | la lista de 64 números del azar |
