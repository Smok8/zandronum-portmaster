#!/bin/bash
# Zandronum + Freedoom/FreeDM para PortMaster (porter: Smok) - v7-lan
# v7-lan: app LÖVE "Zandronum LAN" (zandronum/lanapp/) para crear o
# unirse a partidas LAN con el mando. La app escribe lan-config.txt
# en la carpeta zandronum/ y este lanzador lo lee en modo host/join:
# modo dm/coop, mapa, bots, dificultad, limites, o IP:puerto y WAD
# al unirse. Sin config, host/join se comportan como la POC v6.
# Musica MIDI con el sintetizador OPL interno ('+snd_mididevice -3'),
# como en la edicion local v6.1 publicada: el defecto -1 llama a un
# TiMidity++ externo ausente y la musica quedaba muda.
# Nombre: Zandronum es el MOTOR; Freedoom (Free+Doom, no "Freedom")
# es el JUEGO (campana) y FreeDM su variante deathmatch.
# v6: LAN con -useip <IP Wi-Fi real>. Los logs de Smok en Knulli
# cantaron "IP address 127.0.1.1" en servidor y cliente: el motor
# resuelve el hostname a 127.x y el anuncio broadcast (UDP 15101,
# clase A -> 127.255.255.255) nunca salia a la Wi-Fi, asi que la otra
# consola no veia la partida. El lanzador detecta la IP LAN, se la
# pasa con -useip al servidor y al cliente local (que ahora conecta
# a esa IP, no a 127.0.0.1, porque -useip liga el socket a esa IP)
# y tambien al cliente de Unirse. Ajuste manual: ZAN_IP=192.168.x.y
# v2: libbsd/libmd empaquetadas (las pide libsndio de OpenAL y Knulli
# no las trae; la v1 moria con exit 127 antes de arrancar).
# Fork ARM ptitSeb, render software 640x480, OpenAL, twin-stick gptokeyb.
# Solo: campana Freedoom Phase 2 y escaramuza con bots desde el menu.
# LAN: entrada "Zandronum LAN" (app LÖVE). Crear levanta servidor
# dedicado en segundo plano con la config elegida y entra como
# cliente; Unirse conecta directo a la partida descubierta por
# broadcast UDP 15101 o a la IP guardada.
# Controles: A fisico (Enter) abre puertas/usar y confirma menus;
# LT (Space) salta; L3 (E) tambien usar. Sin esto A era invuse y LT usar.
# v5: cl_startasspectator 0 (entra directo a jugar, no espectador);
# X/Y fisicos cambian de arma (] weapnext / [ weapprev, antes inventario);
# R1 (Ctrl) agacharse (+crouch); Select sigue siendo el mapa.
# Modo en zandronum/modo.txt: freedoom2 (defecto) o freedm (mapas DM).
# Ajustes: ZAN_WIDTH/ZAN_HEIGHT, ZAN_GPTK=0 sin gptokeyb.

ZAN_WIDTH=${ZAN_WIDTH:-640}
ZAN_HEIGHT=${ZAN_HEIGHT:-480}
ZAN_FULLSCREEN=${ZAN_FULLSCREEN:-1}
ZAN_GPTK=${ZAN_GPTK:-1}
ZAN_MODE=${ZAN_MODE:-solo}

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

echo "=== Zandronum PortMaster launcher (Smok) v7-lan mode=$ZAN_MODE ==="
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

# Config de la app LAN (lan-config.txt, clave=valor). Solo se aceptan
# valores de listas cerradas o numericos acotados: nunca se ejecuta
# ni se interpola texto libre del archivo.
LAN_ACTION=""; LAN_MODE="dm"; LAN_MAP="MAP01"; LAN_BOTS=3
LAN_BOTSKILL=2; LAN_SKILL=2; LAN_FRAGLIMIT=0; LAN_TIMELIMIT=0
LAN_JOIN_IP=""; LAN_JOIN_PORT=10666; LAN_JOIN_WAD="freedm"
if [ -f "$GAMEDIR/lan-config.txt" ]; then
  while IFS='=' read -r k v; do
    v=$(echo "$v" | tr -d ' \r')
    case "$k" in
      action) case "$v" in host|join|none) LAN_ACTION="$v";; esac;;
      mode) case "$v" in dm|coop) LAN_MODE="$v";; esac;;
      map) echo "$v" | grep -Eq '^MAP(0[1-9]|[12][0-9]|3[0-2])$' && LAN_MAP="$v";;
      bots) echo "$v" | grep -Eq '^[0-7]$' && LAN_BOTS="$v";;
      botskill) echo "$v" | grep -Eq '^[0-4]$' && LAN_BOTSKILL="$v";;
      skill) echo "$v" | grep -Eq '^[0-4]$' && LAN_SKILL="$v";;
      fraglimit) case "$v" in 0|10|20|30|50) LAN_FRAGLIMIT="$v";; esac;;
      timelimit) case "$v" in 0|5|10|15|30) LAN_TIMELIMIT="$v";; esac;;
      join_ip) echo "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' && LAN_JOIN_IP="$v";;
      join_port) echo "$v" | grep -Eq '^[0-9]{2,5}$' && LAN_JOIN_PORT="$v";;
      join_wad) case "$v" in freedm|freedoom2) LAN_JOIN_WAD="$v";; esac;;
    esac
  done < "$GAMEDIR/lan-config.txt"
  echo "lan-config: action=$LAN_ACTION mode=$LAN_MODE map=$LAN_MAP bots=$LAN_BOTS botskill=$LAN_BOTSKILL skill=$LAN_SKILL fraglimit=$LAN_FRAGLIMIT timelimit=$LAN_TIMELIMIT join=$LAN_JOIN_IP:$LAN_JOIN_PORT wad=$LAN_JOIN_WAD"
fi

IWAD="freedoom2.wad"
if [ -f "$GAMEDIR/modo.txt" ]; then
  MODO=$(tr -d ' \r\n' < "$GAMEDIR/modo.txt")
  [ "$MODO" = "freedm" ] && IWAD="freedm.wad"
  [ "$MODO" = "freedoom2" ] && IWAD="freedoom2.wad"
fi
# LAN: el WAD lo manda la config de la app (dm=FreeDM, coop=Freedoom2;
# al unirse, el elegido en la app, que debe coincidir con el anfitrion).
if [ "$ZAN_MODE" = "host" ]; then
  if [ "$LAN_MODE" = "coop" ]; then IWAD="freedoom2.wad"; else IWAD="freedm.wad"; fi
elif [ "$ZAN_MODE" = "join" ]; then
  IWAD="$LAN_JOIN_WAD.wad"
fi
echo "IWAD: $IWAD"
ls -la "$GAMEDIR"/*.wad "$GAMEDIR"/*.pk3 2>/dev/null
echo "--- ldd (SDL 1.2 debe venir del firmware, sdl12-compat) ---"
LD_LIBRARY_PATH="$GAMEDIR/libs.$DEVICE_ARCH" ldd "./$BINARY" 2>&1 | grep -E "SDL|openal|bsd|not found" || true

export HOME="$GAMEDIR/home"
mkdir -p "$HOME" "$GAMEDIR/home-server"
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

SERVER_PID=""
EXTRA_ARGS=()

# IP LAN real de la consola (Wi-Fi), nunca 127.x: ver cabecera v6.
detect_lan_ip() {
  if [ -n "$ZAN_IP" ]; then echo "$ZAN_IP"; return; fi
  local ip=""
  if command -v ip >/dev/null 2>&1; then
    ip=$(ip -4 route get 1.1.1.1 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p' | head -n 1)
    [ -z "$ip" ] && ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{split($4,a,"/"); print a[1]}' | grep -v '^127\.' | head -n 1)
  fi
  if [ -z "$ip" ] && command -v hostname >/dev/null 2>&1; then
    ip=$(hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | grep -v '^127\.' | head -n 1)
  fi
  echo "$ip" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | grep -v '^127\.' || true
}

if [ "$ZAN_MODE" = "host" ]; then
  # -host es servidor dedicado sin video: por eso va en segundo plano y
  # esta misma consola entra despues como cliente a 127.0.0.1:10666.
  # sv_broadcast anuncia la partida en la LAN (puerto UDP 15101) para
  # que la otra consola la vea en Browse servers > Local.
  echo "--- LAN host: servidor $LAN_MODE $LAN_MAP bots=$LAN_BOTS en segundo plano ---"
  LAN_IP=$(detect_lan_ip)
  USEIP_ARGS=()
  CONNECT_IP="127.0.0.1"
  if [ -n "$LAN_IP" ]; then
    USEIP_ARGS=(-useip "$LAN_IP")
    CONNECT_IP="$LAN_IP"
    echo "LAN IP detectada: $LAN_IP (anuncio broadcast a su subred)"
    echo "La otra consola debe ver la partida o conectar a $LAN_IP:10666"
  else
    echo "WARNING: sin IP LAN detectada (Wi-Fi?); el anuncio puede quedarse en 127.x y la otra consola no vera la partida."
  fi
  if [ "$LAN_MODE" = "coop" ]; then
    MODE_ARGS=(+cooperative 1 +deathmatch 0 +teamgame 0 +skill "$LAN_SKILL")
  else
    MODE_ARGS=(+deathmatch 1 +cooperative 0 +teamgame 0 +fraglimit "$LAN_FRAGLIMIT" +timelimit "$LAN_TIMELIMIT")
  fi
  BOT_NAMES=(Chubbs Deimos Crash Aldebaran Procyon Sirius Rigel)
  BOT_ARGS=()
  i=0
  while [ "$i" -lt "$LAN_BOTS" ]; do
    BOT_ARGS+=(+addbot "${BOT_NAMES[$i]}")
    i=$((i + 1))
  done
  HOME="$GAMEDIR/home-server" "./$BINARY" -iwad "$GAMEDIR/$IWAD" -host 8 -private "${USEIP_ARGS[@]}" \
    "${MODE_ARGS[@]}" \
    +sv_hostname "Zandronum LAN" +sv_broadcast 1 +sv_updatemaster 0 \
    +sv_maxclients 8 +sv_maxplayers 8 +botskill "$LAN_BOTSKILL" \
    +map "$LAN_MAP" "${BOT_ARGS[@]}" \
    > "$GAMEDIR/server-log.txt" 2>&1 < /dev/null &
  SERVER_PID=$!
  echo "server pid: $SERVER_PID"
  sleep 3
  EXTRA_ARGS=("${USEIP_ARGS[@]}" -connect "$CONNECT_IP:10666")
elif [ "$ZAN_MODE" = "join" ]; then
  # La app ya descubrio la partida (broadcast UDP 15101) o el usuario
  # eligio la IP guardada: conexion directa -connect, sin navegador.
  # Sin IP en la config, respaldo v6: navegador de servidores locales.
  # -useip tambien aqui: liga el socket a la Wi-Fi real.
  LAN_IP=$(detect_lan_ip)
  USEIP_ARGS=()
  if [ -n "$LAN_IP" ]; then
    USEIP_ARGS=(-useip "$LAN_IP")
    echo "LAN IP detectada: $LAN_IP"
  else
    echo "WARNING: sin IP LAN detectada (Wi-Fi?)."
  fi
  if [ -n "$LAN_JOIN_IP" ]; then
    echo "--- LAN join: conectando a $LAN_JOIN_IP:$LAN_JOIN_PORT con $IWAD ---"
    EXTRA_ARGS=("${USEIP_ARGS[@]}" -connect "$LAN_JOIN_IP:$LAN_JOIN_PORT")
  else
    echo "--- LAN join sin IP: navegador de servidores locales (respaldo v6) ---"
    EXTRA_ARGS=("${USEIP_ARGS[@]}" +menu_browser_servers 1 +menu_browser_gametype 0 +menu_browser_showempty 1 +menu_browser_showfull 1 +wait 35 +openmenu ZA_Browser)
  fi
fi

"./$BINARY" -iwad "$GAMEDIR/$IWAD" \
  +vid_defwidth "$ZAN_WIDTH" +vid_defheight "$ZAN_HEIGHT" +fullscreen "$ZAN_FULLSCREEN" \
  +freelook 1 +cl_run 1 +cl_startasspectator 0 +cl_respawnonfire 1 \
  '+snd_mididevice -3' \
  '+bind enter +use' '+bind space +jump' '+bind e +use' \
  '+bind ] weapnext' '+bind [ weapprev' '+bind ctrl +crouch' \
  "${EXTRA_ARGS[@]}" "$@" < /dev/null
EXITCODE=$?
[ -n "$SERVER_PID" ] && kill $SERVER_PID 2>/dev/null
[ -n "$GPTK_PID" ] && kill $GPTK_PID 2>/dev/null
echo "Zandronum exited with code $EXITCODE"
type pm_finish >/dev/null 2>&1 && pm_finish
exit $EXITCODE
