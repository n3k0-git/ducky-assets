#!/bin/bash
# deploy_payload.sh
# Lista los payloads (.dd) de una carpeta y copia el elegido como payload.dd
# a la Raspberry Pi Pico (CIRCUITPY montada por USB).

set -e

PAYLOAD_DIR="${1:-./payloads}"
CIRCUITPY="/Volumes/CIRCUITPY"

# Verifica que la carpeta de payloads exista
if [ ! -d "$PAYLOAD_DIR" ]; then
    echo "No existe la carpeta '$PAYLOAD_DIR'."
    echo "Uso: ./deploy_payload.sh [carpeta_de_payloads]"
    exit 1
fi

# Verifica que la Pico esté conectada y montada
if [ ! -d "$CIRCUITPY" ]; then
    echo "No se encontró la unidad CIRCUITPY en $CIRCUITPY."
    echo "Conecta la Raspberry Pi Pico y asegúrate de que esté corriendo CircuitPython."
    exit 1
fi

# Busca archivos .dd en la carpeta (compatible con bash 3.2 de macOS, sin mapfile)
files=()
while IFS= read -r f; do
    files+=("$f")
done < <(find "$PAYLOAD_DIR" -maxdepth 1 -type f -iname "*.dd" | sort)

if [ ${#files[@]} -eq 0 ]; then
    echo "No se encontraron archivos .dd en '$PAYLOAD_DIR'."
    exit 1
fi

echo "Payloads disponibles en '$PAYLOAD_DIR':"
echo ""
for i in "${!files[@]}"; do
    printf "  %2d) %s\n" "$((i+1))" "$(basename "${files[$i]}")"
done
echo ""

read -rp "Elige el número del payload a copiar: " choice

# Valida que sea un número dentro del rango
if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#files[@]} ]; then
    echo "Selección inválida."
    exit 1
fi

selected="${files[$((choice-1))]}"

cp "$selected" "$CIRCUITPY/payload.dd"

echo ""
echo "Copiado: $(basename "$selected") -> $CIRCUITPY/payload.dd"
echo ""

read -rp "¿Deseas expulsar la unidad CIRCUITPY para desconectar seguro? [s/N]: " eject_choice

case "$eject_choice" in
    [sS]|[sS][iI])
        echo "Expulsando $CIRCUITPY..."
        if diskutil eject "$CIRCUITPY"; then
            echo "Unidad expulsada correctamente. Ya puedes desconectar el cable."
        else
            echo "No se pudo expulsar automáticamente. Expúlsala manualmente antes de desconectar."
        fi
        ;;
    *)
        echo "Listo. Recuerda expulsar la unidad manualmente antes de desconectar el cable."
        ;;
esac