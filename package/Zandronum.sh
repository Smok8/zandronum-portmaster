#!/bin/bash
# Zandronum + Freedoom/FreeDM para PortMaster (porter: Smok) - v6.1 local
# Nombre: Zandronum es el MOTOR; Freedoom (Free+Doom, no "Freedom")
# es el JUEGO (campana) y FreeDM su variante deathmatch.
# Edicion local: campana Freedoom Phase 2 y escaramuza contra bots sin
# conexion. Sin entradas LAN en esta version; la LAN sigue en otra rama.
# v2: libbsd/libmd empaquetadas (las pide libsndio de OpenAL y Knulli
# no las trae; la v1 moria con exit 127 antes de arrancar).
# Fork ARM ptitSeb, render software 640x480, OpenAL, twin-stick gptokeyb.
# Controles: A fisico (Enter) abre puertas/usar y confirma menus;
# LT (Space) salta; L3 (E) tambien usar.
# v5: cl_startasspectator 0 (entra directo a jugar, no espectador);
# X/Y fisicos cambian de arma (] weapnext / [ weapprev);
# R1 (Ctrl) agacharse (+crouch); Select sigue siendo el mapa.
# Modo en zandronum/modo.txt: freedoom2 (defecto) o freedm (mapas DM
# para escaramuza offline contra bots).
# Ajustes: ZAN_WIDTH/ZAN_HEIGHT, ZAN_GPTK=0 sin gptokeyb.
# v6.1: musica MIDI con el sintetizador OPL interno
# ('+snd_mididevice -3'). El defecto -1 de este fork llama a un
# TiMidity++ externo que no va en el paquete ni en Knulli
# (execvp failed) y solo sonaban los efectos. El volumen se
# ajusta en Options -> Sound dentro del juego.

ZAN_WIDTH=${ZAN_WIDTH:-640}
ZAN_HEIGHT=${ZAN_HEIGHT:-480}
ZAN_GPTK=${ZAN_GPTK:-1}

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  type get_controls >/dev/null 2>&1 && get_controls
fi
DEVICE_ARCH=${DEVICE_ARCH:-aarch64}
BINARY="zandronum.${DEVICE_ARCH}"

SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
CANDIDATES=""
[ -n "$directory" ] && CANDIDATES="$CANDIDATES /${directory#/}/ports/zandronum"
[ -n "$SCRIPTDIR" ] && CANDIDATES="$CANDIDATES $SCRIPTDIR/zandronum $SCRIPTDIR"
CANDIDATES="$CANDIDATES /userdata/roms/ports/zandronum /roms/ports/zandronum /storage/roms/ports/zandronum"

GAMEDIR=""
for d in $CANDIDATES; do
  if [ -f "$d/$BINARY" ]; then GAMEDIR="$d"; break; fi
  if [ -f "$d/zandronum/$BINARY" ]; then GAMEDIR="$d/zandronum"; break; fi
done

if [ -n "$GAMEDIR" ]; then LOGFILE="$GAMEDIR/log.txt"; else LOGFILE="/tmp/zandronum-log.txt"; fi
: > "$LOGFILE" 2>/dev/null || LOGFILE="/tmp/zandronum-log.txt"
exec >>"$LOGFILE" 2>&1

echo "=== Zandronum PortMaster launcher (Smok) v6.1 local ==="
echo "date: $(date) script: $0"
echo "directory var: ${directory:-<unset>} DEVICE_ARCH: $DEVICE_ARCH CFW: ${CFW_NAME:-<unset>}"
echo "candidates:$CANDIDATES"
echo "GAMEDIR: ${GAMEDIR:-<not found>}"

if [ -z "$GAMEDIR" ]; then
  echo "ERROR: $BINARY not found in any candidate directory."
  exit 1
fi
cd "$GAMEDIR" || { echo "ERROR: cannot cd to $GAMEDIR"; exit 1; }
chmod +x "./$BINARY" 2>/dev/null

IWAD="freedoom2.wad"
if [ -f "$GAMEDIR/modo.txt" ]; then
  MODO=$(tr -d ' \r\n' < "$GAMEDIR/modo.txt")
  [ "$MODO" = "freedm" ] && IWAD="freedm.wad"
  [ "$MODO" = "freedoom2" ] && IWAD="freedoom2.wad"
fi
echo "IWAD: $IWAD"
ls -la "$GAMEDIR"/*.wad "$GAMEDIR"/*.pk3 2>/dev/null
echo "--- ldd (SDL 1.2 debe venir del firmware, sdl12-compat) ---"
LD_LIBRARY_PATH="$GAMEDIR/libs.$DEVICE_ARCH" ldd "./$BINARY" 2>&1 | grep -E "SDL|openal|bsd|not found" || true

export HOME="$GAMEDIR/home"
mkdir -p "$HOME"
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
unset SDL_NOMOUSE

for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor /sys/class/devfreq/*/governor; do
  [ -w "$gov" ] && echo performance > "$gov" 2>/dev/null
done

GPTK_PID=""
if [ "$ZAN_GPTK" != "0" ]; then
  if [ -n "$GPTOKEYB" ]; then
    $GPTOKEYB "$BINARY" -c "$GAMEDIR/zandronum.gptk" &
    GPTK_PID=$!
  elif command -v gptokeyb >/dev/null 2>&1; then
    gptokeyb "$BINARY" -c "$GAMEDIR/zandronum.gptk" &
    GPTK_PID=$!
  else
    echo "WARNING: gptokeyb not found; gamepad will not work."
  fi
fi

type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$GAMEDIR/$BINARY"

echo "--- launching ${ZAN_WIDTH}x${ZAN_HEIGHT} software renderer ---"
echo "SDL_VIDEODRIVER: ${SDL_VIDEODRIVER:-<unset>} SDL_AUDIODRIVER: ${SDL_AUDIODRIVER:-<unset>}"
export LD_LIBRARY_PATH="$GAMEDIR/libs.$DEVICE_ARCH${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

"./$BINARY" -iwad "$GAMEDIR/$IWAD" \
  +vid_defwidth "$ZAN_WIDTH" +vid_defheight "$ZAN_HEIGHT" +fullscreen 1 \
  +freelook 1 +cl_run 1 +cl_startasspectator 0 +cl_respawnonfire 1 \
  '+snd_mididevice -3' \
  '+bind enter +use' '+bind space +jump' '+bind e +use' \
  '+bind ] weapnext' '+bind [ weapprev' '+bind ctrl +crouch' \
  "$@" < /dev/null
EXITCODE=$?
[ -n "$GPTK_PID" ] && kill $GPTK_PID 2>/dev/null
echo "Zandronum exited with code $EXITCODE"
type pm_finish >/dev/null 2>&1 && pm_finish
exit $EXITCODE
