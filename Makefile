# Rune Master III (Compile, 1991, MSX2) - desensamblado
#
# Tres discos de 720 KB sin ficheros: el programa pide sectores. Los trozos de programa (tools/modulos.py) van cada uno en su listado, con la
# direccion en la que se ejecutan. Lo demas (dibujos, mapas, textos, partituras y restos) esta en src/datos_N.txt, tramo a tramo.
# Los discos no se distribuyen: hacen falta en la raiz como runemaster3_1.dsk a runemaster3_3.dsk.

DISCOS  = runemaster3_1.dsk runemaster3_2.dsk runemaster3_3.dsk
SRC     = src
WORK    = work
PYIMG  ?= C:/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
TROZOS := $(shell python3 -c "import sys; sys.path.insert(0,'tools'); import modulos; print(' '.join(modulos.MOD))" 2>/dev/null)
export WORK
export PYTHONUTF8 = 1

all: listado verify sanity

$(DISCOS):
	@echo "Falta $@, y este repositorio NO lo distribuye: Rune Master III (Compile, 1991) para MSX2, tres discos de 737280 bytes."
	@echo "Los sha256 estan en tools/rehace_dsk.py."
	@false

trace: $(DISCOS)
	@mkdir -p $(WORK)
	python3 tools/modulos.py

listado: trace
	@for m in $(TROZOS); do \
	  python3 tools/mkasm.py $(WORK)/$$m.bin `python3 tools/modulos.py org $$m` $(WORK)/$$m.trace.json $(SRC)/$$m.notes tools/msx.sym \
	        $(SRC)/$$m.asm "`python3 tools/modulos.py titulo $$m`" || exit 1; \
	done

verify: trace
	@for m in $(TROZOS); do \
	  sh tools/verify_build.sh $(SRC)/$$m.asm $(WORK)/$$m.bin `python3 tools/modulos.py org $$m` $(WORK)/$$m.out.bin > $(WORK)/verify_$$m.txt || { cat $(WORK)/verify_$$m.txt; exit 1; }; \
	done
	@echo "los $(words $(TROZOS)) trozos reensamblan a sus bytes"
	@python3 tools/rehace_dsk.py

# Lo que el reensamblado NO puede cazar: que unos datos se lean como programa, o que quede un byte sin explicar.
sanity: trace
	@python3 tools/comprueba.py
	@python3 tools/plano.py

densidad:
	@for m in $(TROZOS); do echo "== $$m"; python3 tools/densidad.py $(SRC)/$$m.asm | tail -2; done

web:
	$(PYIMG) tools/jekyll.py docs
	$(PYIMG) tools/make_web.py docs/imagenes docs/index.html en
	$(PYIMG) tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	$(PYIMG) tools/check_enlaces.py $(WORK)/_site

# Los de listado y web no necesitan nada; los del juego, la BIOS, la SUB-ROM y la ROM de disco de un MSX2 (MSX2_ROMS)
test:
	python3 -m unittest tests.test_listado tests.test_web
	$(PYIMG) -m unittest tests.test_juego

.PHONY: all trace listado verify sanity densidad web test
