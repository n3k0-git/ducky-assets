# Convertir una Raspberry Pi Pico en un USB Rubber Ducky (pico-ducky)

Guía basada en el proyecto [dbisu/pico-ducky](https://github.com/dbisu/pico-ducky). Hecha y probada en **macOS**.

## Requisitos

- Raspberry Pi Pico o Pico W (funciona igual con clones, con la salvedad del WiFi — ver nota al final).
- Cable USB de **datos** (no solo de carga). En Mac, si no aparece nada al conectar en modo BOOTSEL, sospecha primero del cable.
- Terminal de macOS.

## 1. Poner la Pico en modo BOOTSEL

1. Desconecta la placa si está conectada.
2. Mantén presionado el botón **BOOTSEL** de la placa.
3. Sin soltarlo, conecta el cable USB a la Mac.
4. Suelta el botón después de 2-3 segundos.

**Validar:**

```bash
diskutil list | grep -i RPI
```

Debe aparecer una línea con `RPI-RP2`. Si no aparece nada, revisa con `system_profiler SPUSBDataType` para ver si el Mac detecta algo a nivel USB (si no detecta nada ni ahí, es cable o puerto, no la placa).

## 2. Instalar CircuitPython

pico-ducky corre sobre CircuitPython, no MicroPython.

1. Descarga el `.uf2` correcto según tu placa:
   - Pico normal: https://circuitpython.org/board/raspberry_pi_pico/
   - Pico W: https://circuitpython.org/board/raspberry_pi_pico_w/
2. Copia el archivo `.uf2` descargado a la unidad `RPI-RP2`. Desde terminal:

```bash
cp ~/Downloads/nombre-del-archivo.uf2 /Volumes/RPI-RP2/
```

3. La placa se reinicia sola y, después de un momento, vuelve a aparecer como una unidad nueva llamada **`CIRCUITPY`**.

**Validar:**

```bash
ls /Volumes/CIRCUITPY
```

Nota: en Pico W, por diseño, la unidad USB puede venir **oculta por default** (para que un futuro servicio web tenga acceso exclusivo al almacenamiento). Si no ves `CIRCUITPY`, no es error — es el comportamiento esperado en ese modelo.

## 3. Descargar los archivos necesarios

Dos descargas:

1. El repo del proyecto: https://github.com/dbisu/pico-ducky (botón "Code" → "Download ZIP", o `git clone`). Desde terminal:

```bash
cd ~/Downloads
curl -L -o pico-ducky.zip https://github.com/dbisu/pico-ducky/archive/refs/heads/main.zip
unzip pico-ducky.zip
```

2. El **Adafruit CircuitPython Bundle**, en la versión que coincida con tu firmware (revisa la versión exacta con el comando de validación de más abajo): https://github.com/adafruit/Adafruit_CircuitPython_Bundle/releases/latest. Desde terminal (ajusta la versión y fecha del nombre de archivo según la que descargues):

```bash
cd ~/Downloads
curl -L -o bundle.zip "https://github.com/adafruit/Adafruit_CircuitPython_Bundle/releases/latest/download/adafruit-circuitpython-bundle-9.x-mpy-YYYYMMDD.zip"
unzip bundle.zip
```

**Validar versión de CircuitPython instalada** (con la placa conectada, buscando el puerto serial):

```bash
ls /dev/tty.usbmodem*
screen /dev/tty.usbmodemXXXX 115200
```

Al presionar una tecla entras al REPL y arriba se imprime la versión exacta, ej. `Adafruit CircuitPython 9.2.4 on ...`. Descarga el bundle que coincida con el número mayor (9.x, 10.x, etc.) — mezclar versiones puede causar errores raros al importar librerías.

## 4. Copiar librerías a la placa

Del bundle descargado, dentro de su carpeta `lib/`, copia a la carpeta `lib/` de `CIRCUITPY`:

- `adafruit_hid/` (carpeta completa)
- `adafruit_debouncer.mpy`
- `adafruit_ticks.mpy`
- `asyncio/` (carpeta completa)
- Solo si es **Pico W**: `adafruit_wsgi/` (carpeta completa)

Desde terminal (ajusta el nombre de la carpeta del bundle descomprimido):

```bash
mkdir -p /Volumes/CIRCUITPY/lib
cd ~/Downloads/adafruit-circuitpython-bundle-9.x-mpy-YYYYMMDD/lib

cp -r adafruit_hid /Volumes/CIRCUITPY/lib/
cp adafruit_debouncer.mpy /Volumes/CIRCUITPY/lib/
cp adafruit_ticks.mpy /Volumes/CIRCUITPY/lib/
cp -r asyncio /Volumes/CIRCUITPY/lib/

# solo si es Pico W
cp -r adafruit_wsgi /Volumes/CIRCUITPY/lib/
```

## 5. Copiar los archivos del proyecto

Del repo de pico-ducky descargado, copia a la **raíz** de `CIRCUITPY`:

- `boot.py`
- `duckyinpython.py`
- `code.py`
- `pins.py`
- Solo si es **Pico W**: `webapp.py`, `wsgiserver.py`

Desde terminal (ajusta el nombre de la carpeta del repo descomprimido):

```bash
cd ~/Downloads/pico-ducky-main

cp boot.py duckyinpython.py code.py pins.py /Volumes/CIRCUITPY/

# solo si es Pico W
cp webapp.py wsgiserver.py /Volumes/CIRCUITPY/
```

**Validar:**

```bash
ls /Volumes/CIRCUITPY
ls /Volumes/CIRCUITPY/lib
```

## 6. (Solo Pico W) Configurar el WiFi

Si vas a usar la interfaz web para editar payloads, crea `secrets.py` en la raíz de `CIRCUITPY`:

```python
secrets = { 'ssid' : "NombreDeTuRed", 'password' : "tupassword123" }
```

Desde terminal:

```bash
cat > /Volumes/CIRCUITPY/secrets.py << 'EOF'
secrets = { 'ssid' : "NombreDeTuRed", 'password' : "tupassword123" }
EOF
```

Luego conéctate a esa red WiFi desde tu Mac y entra a `http://192.168.4.1` en el navegador.

**Nota importante de nuestra experiencia:** en clones de AliExpress es común que el chip WiFi (se espera un `CYW43439`) sea en realidad un chip distinto e incompatible. Si al conectarte por consola serial ves el error `[CYW43] Failed to start CYW43` repetido y una excepción `RuntimeError: AP could not be started` al probar `wifi.radio.start_ap(...)`, es un problema de hardware del clon, no de configuración. En ese caso, usa un Pico normal (sin W) y edita `payload.dd` manualmente por USB — el BadUSB funciona igual de bien sin WiFi.

## 7. Corregir el layout de teclado (si tu Mac usa Español)

Por default, pico-ducky asume teclado **US**. Si tu Mac tiene un input source en español, los símbolos van a salir mal (`-` como `'`, `:` como `Ñ`, `/` como `-`, `_` como `?`, etc.).

1. Descarga el bundle de layouts (versión que coincida con tu CircuitPython): https://github.com/Neradoc/Circuitpython_Keyboard_Layouts/releases/latest. Desde terminal (ajusta versión y fecha):

```bash
cd ~/Downloads
curl -L -o layouts.zip "https://github.com/Neradoc/Circuitpython_Keyboard_Layouts/releases/download/TAG/circuitpython-keyboard-layouts-9.x-mpy-YYYYMMDD.zip"
unzip -o layouts.zip -d layouts
```

2. Copia `keyboard_layout_win_es.mpy` y `keycode_win_es.mpy` directo a la carpeta `lib/` de `CIRCUITPY` (no dentro de `adafruit_hid/`). Desde terminal (ajusta el nombre de la carpeta extraída):

```bash
cp ~/Downloads/layouts/circuitpython-keyboard-layouts-9.x-mpy-YYYYMMDD/lib/keyboard_layout_win_es.mpy /Volumes/CIRCUITPY/lib/
cp ~/Downloads/layouts/circuitpython-keyboard-layouts-9.x-mpy-YYYYMMDD/lib/keycode_win_es.mpy /Volumes/CIRCUITPY/lib/
```

3. Edita `duckyinpython.py` en la raíz de `CIRCUITPY`: comenta las líneas que importan el layout US y descomenta (o agrega) las de español. Desde terminal, con `sed` (edita el archivo directo, sin abrir un editor gráfico):

```bash
sed -i '' \
  -e 's/^from adafruit_hid.keyboard_layout_us import KeyboardLayoutUS as KeyboardLayout/#from adafruit_hid.keyboard_layout_us import KeyboardLayoutUS as KeyboardLayout/' \
  -e 's/^from adafruit_hid.keycode import Keycode/#from adafruit_hid.keycode import Keycode/' \
  -e 's/^#from keyboard_layout_win_LANG import KeyboardLayout as KeyboardLayout/from keyboard_layout_win_es import KeyboardLayout as KeyboardLayout/' \
  -e 's/^#from keycode_win_LANG import Keycode/from keycode_win_es import Keycode/' \
  /Volumes/CIRCUITPY/duckyinpython.py
```

O bien, manualmente el resultado debe quedar así:

```python
# comenta estas dos líneas
#from adafruit_hid.keyboard_layout_us import KeyboardLayoutUS as KeyboardLayout
#from adafruit_hid.keycode import Keycode

# y agrega/descomenta estas dos
from keyboard_layout_win_es import KeyboardLayout as KeyboardLayout
from keycode_win_es import Keycode
```

**Nota:** el layout "es" corresponde a español de España. Si tu Mac usa Latinoamericano, la mayoría de caracteres coincide, pero algunos símbolos (como `|`) pueden seguir fallando. Si pasa, evita ese símbolo en tus scripts (por ejemplo, usa `&&` en vez de `|` para encadenar comandos, o descarga y ejecuta el script en dos pasos en vez de con pipe).

## 8. Crear y probar un payload

Crea (o edita) `payload.dd` en la raíz de `CIRCUITPY`. DuckyScript básico:

```
DELAY 1000
GUI SPACE
DELAY 500
STRING Terminal
DELAY 500
ENTER
DELAY 1500
STRING echo hola desde pico-ducky
ENTER
```

Desde terminal, sin editor gráfico:

```bash
cat > /Volumes/CIRCUITPY/payload.dd << 'EOF'
DELAY 1000
GUI SPACE
DELAY 500
STRING Terminal
DELAY 500
ENTER
DELAY 1500
STRING echo hola desde pico-ducky
ENTER
EOF
```

**Importante:** en un Pico normal (sin W) y sin modo setup activado, el payload se ejecuta automáticamente en cuanto conectas la placa a cualquier computadora — incluida la tuya, mientras pruebas. Ten el `DELAY` inicial suficientemente largo para reaccionar, o usa el modo setup (conectar temporalmente el pin `GP0` a `GND` con un jumper) para que no se autoejecute mientras editas.

**Validar:** conecta la placa a un USB y observa si escribe correctamente el texto esperado.

## Resumen de validaciones útiles

| Qué quieres confirmar | Comando |
|---|---|
| Placa en modo BOOTSEL | `diskutil list \| grep -i RPI` |
| Qué detecta el Mac a nivel USB | `system_profiler SPUSBDataType` |
| Unidades montadas | `ls /Volumes/` |
| Contenido de CIRCUITPY | `ls /Volumes/CIRCUITPY` y `ls /Volumes/CIRCUITPY/lib` |
| Puerto serial de la placa | `ls /dev/tty.usbmodem*` |
| Consola / logs de arranque | `screen /dev/tty.usbmodemXXXX 115200` (salir: `Ctrl+A` luego `K`) |

## Problemas comunes

- **No aparece `RPI-RP2` en modo BOOTSEL:** casi siempre es el cable (muchos cables de carga no transfieren datos) o el puerto USB. Prueba con otro cable/puerto antes de sospechar de la placa.
- **`[CYW43] Failed to start CYW43` (solo Pico W):** chip WiFi defectuoso o incompatible (común en clones). No se arregla por software; usa la placa sin WiFi o reclama garantía.
- **Símbolos incorrectos al escribir:** mismatch de layout de teclado entre lo que asume pico-ducky (US) y lo que tiene activo tu Mac. Ver sección 7.