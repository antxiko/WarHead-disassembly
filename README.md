# War Head - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **War Head** (Pony / Ponyca, 1985) for the MSX, a disk with two BASIC programs and a 16,249-byte game.

- **100 %** of the binary explained: 4,440 bytes of code and 11,809 of named data; not one byte unassigned.
- **54.9 %** of the instructions commented, 249 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The two keys that make you invincible and the bugs, recorded by playing: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Why this disk does not look like the original, and the loading screen that belongs to another game: [THE DISK](docs/THE-DISK.md).
- Every picture and sound comes from reading the disk or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/WarHead-disassembly/>
(in Spanish: <https://antxiko.github.io/WarHead-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `warhead.dsk` (sha1 `3ea34be5...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
