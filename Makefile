# War Head (Pony Inc., 1985) - desensamblado
#
# Un disquete con cuatro ficheros: AUTOEXEC.BAS, W-HEAD.BAS, WARH.SCR (la pantalla de carga) y W-HEAD1.BIN (el juego).
#
# El orden: sacar los ficheros del disquete -> trazar y generar los listados -> reensamblarlos, volver a montar el disquete y comprobar
# que sale byte a byte -> las comprobaciones que el reensamblado NO cubre.
# El disquete no se distribuye: hace falta warhead.dsk en la raiz, y `make comprueba` verifica su sha256.

JUEGO  = warhead
DSK    = warhead.dsk
SHA    = 3e5dc32e15877dabf7d7444a29a8581b8d3b8cbc95282bd100386b2b12c0f2c9
SRC    = src
WORK   = work
W      = $(WORK)
ORG    = 0x9000
TAM    = 0x3668
DISCO  = $(W)/disco
MONTA  = $(W)/monta
export JUEGO TAM W ORG
# los tres trozos de W-HEAD1.BIN: nombre, direccion y tamanio
TROZOS = warhead:0x9000:0x3668 rutinas:0xE990:0x900 traslado:0xCF68:0x11
TITULO = War Head (Pony Inc., 1985) para MSX, en disquete

all: listado verify sanity

$(DSK):
	@echo "=================================================================="
	@echo " Falta $@, y este repositorio NO lo distribuye."
	@echo " Es War Head (Pony Inc., 1985) para MSX, disquete de 737280 bytes."
	@echo "     sha256: $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(DSK)
	@echo "$(SHA)  $(DSK)" | shasum -a 256 -c -

$(DISCO)/$(JUEGO).bin: $(DSK) tools/disco.py
	@python3 tools/disco.py extrae $(DISCO)

$(W)/$(JUEGO).trace.json: $(DISCO)/$(JUEGO).bin $(wildcard $(SRC)/*.entries) $(wildcard $(SRC)/*.nocode)
	@set -e; for o in $(TROZOS); do n=$${o%%:*}; r=$${o#*:}; \
	python3 tools/z80trace.py $(DISCO)/$$n.bin $${r%%:*} $(SRC)/$$n.entries $(W)/$$n $(SRC)/$$n.nocode; done

trace: $(W)/$(JUEGO).trace.json

listado: comprueba $(W)/$(JUEGO).trace.json $(wildcard $(SRC)/*.notes)
	@set -e; for o in $(TROZOS); do n=$${o%%:*}; r=$${o#*:}; python3 tools/simbolos.py $$n $(W)/$$n.sym; \
	python3 tools/mkasm.py $(DISCO)/$$n.bin $${r%%:*} $(W)/$$n.trace.json $(SRC)/$$n.notes $(W)/$$n.sym $(SRC)/$$n.asm "$(TITULO): $$n"; done
	python3 tools/programa.py genera

# La prueba que decide si el desensamblado es fiable: los listados dan sus bytes, y con ellos sale el disquete entero.
verify: comprueba $(DISCO)/$(JUEGO).bin
	@mkdir -p $(MONTA)
	@set -e; for o in autoexec:0x8000: w-head:0x8000: $(TROZOS); do n=$${o%%:*}; r=$${o#*:}; \
	sh tools/verify_build.sh $(SRC)/$$n.asm $(DISCO)/$$n.bin $${r%%:*} sin $(MONTA); done
	@echo "== el disquete, montado con lo reensamblado =="
	@python3 tools/programa.py monta $(MONTA)

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o lineas sin explicar.
sanity: $(W)/$(JUEGO).trace.json
	@set -e; for o in $(TROZOS); do n=$${o%%:*}; r=$${o#*:}; echo "== $$n"; \
	export JUEGO=$$n ORG=$${r%%:*} TAM=$${r#*:}; \
	python3 tools/check_trace.py $(W)/$$n.trace.json $(SRC)/$$n.nocode; \
	python3 tools/check_datos_como_codigo.py $(W) $(SRC) --umbral=0; \
	python3 tools/check_entradas.py $(SRC)/$$n.entries $(SRC)/$$n.notes $(SRC)/$$n.nocode; \
	python3 tools/check_notas.py $(SRC)/$$n.notes $(SRC)/$$n.asm; \
	python3 tools/presupuesto.py $(W) $(SRC); done
	@echo "== los dos programas en BASIC y el disquete"
	@python3 tools/programa.py comprueba

densidad:
	@python3 tools/densidad.py $(SRC)/warhead.asm
	@python3 tools/densidad.py $(SRC)/rutinas.asm

# Lo que sale de leer y ejecutar el disquete. Necesitan PIL, numpy y lameenc (el python de Programs), gcc y una BIOS japonesa de MSX1.
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
SALIDA ?= $(W)/web
test:
	@python3 -m unittest tests.test_listado -v
	@$(PYIMG) -m unittest tests.test_juego -v

imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)

.PHONY: all comprueba trace listado verify sanity densidad test imagenes gif sonidos

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
