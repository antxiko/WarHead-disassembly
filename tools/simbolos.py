#!/usr/bin/env python3
"""Los nombres con que se comentan los call y los jp: los de la BIOS y los de los tres listados, cada uno con los de los otros dos.

    simbolos.py LISTADO SALIDA
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
yo, salida = sys.argv[1:3]
with open(os.path.join(RAIZ, "work", "msx.sym"), encoding="utf-8") as f:
    o = f.read()
for n in ("warhead", "rutinas"):
    if n != yo:
        with open(os.path.join(RAIZ, "src", n + ".notes"), encoding="utf-8") as f:
            for m in re.finditer(r"^L 0x(\w{4}) (\w+)", f.read(), re.M):
                o += "%s:\tequ 0x%s\t; ~\n" % (m.group(2), m.group(1).lower())
with open(salida, "w", encoding="utf-8", newline="\n") as f:
    f.write(o)
