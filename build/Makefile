# Compilacion original GNAT/ORK para ERC32, con fuentes separadas.
MAIN = main
GNATMAKE = sparc-ork-gnatmake
SIZE = sparc-ork-size
NM = sparc-ork-nm
TSIM = tsim-erc32
GF = -g
BF =
LF = -k -specs ork_specs -mcpu=cypress
LF_LINK_FILE = -Xlinker -Map -Xlinker $(MAIN).map

TEST ?= modo
TESTS = 1 altitud velocidad colision display modo
ifeq ($(filter $(TEST),$(TESTS)),)
$(error TEST=$(TEST) no valido; elige: $(TESTS))
endif
ifeq ($(TEST),modo)
BOTON ?= modo
else
BOTON ?= sin_cambios
endif
ifeq ($(filter $(BOTON),modo sin_cambios),)
$(error BOTON=$(BOTON) no valido; elige modo o sin_cambios)
endif

# Cada combinacion tiene su propio directorio para evitar objetos obsoletos.
OUT = obj/$(TEST)-$(BOTON)
ROOT = $(abspath ..)
INCLUDES = -I"$(ROOT)/src" -I"$(ROOT)/src/tasks" -I"$(ROOT)/src/shared" \
           -I"$(ROOT)/src/devices" -I"$(ROOT)/src/utils" -I"$(ROOT)/tests"

.PHONY: all prepare run clean clean-all
all: prepare
	cd "$(OUT)" && $(GNATMAKE) $(MAIN).adb $(INCLUDES) -cargs $(GF) -bargs $(BF) -largs $(LF) $(LF_LINK_FILE)
	cd "$(OUT)" && $(NM) $(MAIN) > $(MAIN).nm
	cd "$(OUT)" && $(SIZE) $(MAIN)

prepare:
	mkdir -p "$(OUT)"
	@cmp -s gnat.adc "$(OUT)/gnat.adc" || cp gnat.adc "$(OUT)/gnat.adc"
	@printf 'with Testing_$(TEST);\npackage Testing_Activo renames Testing_$(TEST);\n' > "$(OUT)/testing_activo.tmp"
	@cmp -s "$(OUT)/testing_activo.tmp" "$(OUT)/testing_activo.ads" || cp "$(OUT)/testing_activo.tmp" "$(OUT)/testing_activo.ads"
	@rm -f "$(OUT)/testing_activo.tmp"
	@printf 'with Pulsaciones_$(BOTON);\npackage Pulsaciones_Activas renames Pulsaciones_$(BOTON);\n' > "$(OUT)/pulsaciones_activas.tmp"
	@cmp -s "$(OUT)/pulsaciones_activas.tmp" "$(OUT)/pulsaciones_activas.ads" || cp "$(OUT)/pulsaciones_activas.tmp" "$(OUT)/pulsaciones_activas.ads"
	@rm -f "$(OUT)/pulsaciones_activas.tmp"

run: all
	cd "$(OUT)" && $(TSIM) $(MAIN)

clean:
	rm -rf "$(OUT)"

clean-all:
	rm -rf obj
