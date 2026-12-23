#!/bin/bash
# Zandronum LAN (app LÖVE de Smok, v7-lan): configurar y lanzar
# partidas LAN entre consolas con el mando.
# Flujo: se abre la app LÖVE (zandronum/lanapp/), el usuario crea o
# se une, la app escribe lan-result.txt en su carpeta de guardado
# (zandronum/conf-lan/love/zandronum-lan/) y sale; este lanzador
# copia el resultado a zandronum/lan-config.txt y delega en
# Zandronum.sh con ZAN_MODE=host o join. Si el usuario sale sin
# lanzar nada (action=none), no se arranca el juego.
# Runtime love_11.5 de PortMaster, como Barajas; no se empaqueta.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  type get_controls >/dev/null 2>&1 && get_controls
fi

SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
GAMEDIR=""
PORTSDIR=""
for d in "/${directory#/}/ports/zandronum" "$SCRIPTDIR/zandronum" "$SCRIPTDIR" /userdata/roms/ports/zandronum /roms/ports/zandronum /storage/roms/ports/zandronum; do
  if [ -f "$d/lanapp/main.lua" ]; then GAMEDIR="$d"; break; fi
  if [ -f "$d/zandronum/lanapp/main.lua" ]; then GAMEDIR="$d/zandronum"; break; fi
done
for d in "$SCRIPTDIR" "/${directory#/}/ports" /userdata/roms/ports /roms/ports /storage/roms/ports; do
  [ -f "$d/Zandronum.sh" ] && { PORTSDIR="$d"; break; }
done
[ -n "$GAMEDIR" ] || { echo "ERROR: zandronum/lanapp/main.lua not found"; exit 1; }

CONFDIR="$GAMEDIR/conf-lan"
mkdir -p "$CONFDIR"
cd "$GAMEDIR" || exit 1
: > "$GAMEDIR/lan-log.txt" 2>/dev/null && exec >>"$GAMEDIR/lan-log.txt" 2>&1
echo "=== Zandronum LAN app (Smok) v7-lan ==="
echo "date: $(date) GAMEDIR=$GAMEDIR PORTSDIR=${PORTSDIR:-<not found>} CFW=${CFW_NAME:-?}"

RESULT="$CONFDIR/love/zandronum-lan/lan-result.txt"
mkdir -p "$(dirname "$RESULT")"
# Sin resultado viejo: si la app muere, no se relanza una partida anterior.
rm -f "$RESULT"

export XDG_DATA_HOME="$CONFDIR"
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
source "$controlfolder/runtimes/love_11.5/love.txt"

GPTK_PID=""
if [ -n "$GPTOKEYB" ]; then
  $GPTOKEYB "$LOVE_GPTK" &
  GPTK_PID=$!
fi
type pm_platform_helper >/dev/null 2>&1 && pm_platform_helper "$LOVE_BINARY"
$LOVE_RUN "$GAMEDIR/lanapp"
CODE=$?
# Matar el gptokeyb de la app: Zandronum.sh arranca el suyo y uno
# viejo corriendo haria que los controles parecieran no cambiar.
[ -n "$GPTK_PID" ] && kill $GPTK_PID 2>/dev/null
echo "LAN app exited with code $CODE"

ACTION=""
if [ -f "$RESULT" ]; then
  ACTION=$(sed -n 's/^action=\([a-z]*\).*/\1/p' "$RESULT" | head -n 1)
  cat "$RESULT"
fi
echo "action: ${ACTION:-<none>}"

if [ "$ACTION" = "host" ] || [ "$ACTION" = "join" ]; then
  cp "$RESULT" "$GAMEDIR/lan-config.txt"
  if [ -z "$PORTSDIR" ]; then
    echo "ERROR: Zandronum.sh not found; config guardada en lan-config.txt"
    type pm_finish >/dev/null 2>&1 && pm_finish
    exit 1
  fi
  export ZAN_MODE="$ACTION"
  echo "Delegando en Zandronum.sh con ZAN_MODE=$ZAN_MODE"
  exec bash "$PORTSDIR/Zandronum.sh"
fi

echo "Sin lanzamiento: vuelta a Ports."
type pm_finish >/dev/null 2>&1 && pm_finish
exit 0
