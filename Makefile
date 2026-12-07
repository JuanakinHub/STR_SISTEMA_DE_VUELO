# Punto de entrada: delega en el Makefile de compilacion.
.PHONY: all prepare run clean clean-all
all prepare run clean clean-all:
	$(MAKE) -C build $@
