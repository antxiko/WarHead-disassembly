# Under the hood

## Rebuilding the disk

The disk is not distributed. With yours in the root as `warhead.dsk` (737,280 bytes, sha1 `3ea34be5ad022988baf2493ec70bba85aea9792b`):

    make comprueba    # the sha256 of the dump
    make              # the listings, the disk put together byte for byte and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

The game is split into three listings: the game, its sound and drawing routines, and the piece that puts them in place. The listings, the names and the comments are in Spanish.

## The figures

| | |
|---|---|
| bytes of the game | 16,249 |
| of which, code | 4,440 |
| and data, named | 11,809 |
| unidentified bytes | 0 |
| instructions | 2,277 |
| commented instructions | 1,251 (54.9%) |
| routines and labels | 249 |

## The checks

- **1,595 screens** from the GIFs, painted from the disk and compared with it running: 0 bytes of difference.
- The rules of the game, written out again separately: **2,600 turns in a row** the same as its own.

The pace is measured on our emulator, not on an MSX.

## How it is made

The game **does not wait for the screen**: it goes as fast as it can, some 43 turns a second.

It kept by accident what was in memory: the background of a game already under way. It was saved after being tried out.

## The memory

| Address | What is there |
|---|---|
| 0x9000 | the game |
| 0xA000 | the settings and the variables |
| 0xA012 | the stage, which nothing reads |
| 0xA024 | the rings left |
| 0xA139 | the background |
| 0xAE40 | the letters |
| 0xB000 | the pieces of the background |
| 0xBC00 | the sprites |
| 0xE990 | the sound and drawing routines |
| 0xEE01 | the list of 64 numbers for chance |
