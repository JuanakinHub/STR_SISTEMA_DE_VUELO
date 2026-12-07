
#!/bin/bash

# El programa a ejecutar
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST="${TEST:-modo}"
BOTON="${BOTON:-$(if [ "$TEST" = modo ]; then echo modo; else echo sin_cambios; fi)}"
TSIM="${TSIM:-/usr/local/tsim/tsim-erc32}"
cd "$ROOT/build/obj/$TEST-$BOTON" || exit 1
if [ ! -f main ]; then
    echo "Compila primero: make TEST=$TEST BOTON=$BOTON" >&2
    exit 1
fi

# Ejecutar el programa y procesar su salida línea por línea
echo -e "\033c" > /dev/pts/1
echo -e "\033c" > /dev/pts/2
"$TSIM" main | while IFS= read -r line; do
  if echo "$line" | grep -q "&"; then
      # Limpiar el tty1 si la línea contiene un $
      clear > /dev/pts/1
  else
    if echo "$line" | grep -q "#"; then
        # Volcar al tty1 si la línea contiene un #
        echo "$line" > /dev/pts/1
    else
      if echo "$line" | grep -q "%"; then
        # Volcar al tty2 si la línea contiene un %
        echo "$line" > /dev/pts/2
      else      
        # Volcar al tty0 si la línea no contiene ni # ni % 
        echo "$line" > /dev/pts/0
      fi
    fi
  fi
done
