# BUILD — Zandronum + Freedoom para PortMaster

## Upstream

- Motor: fork ARM de ptitSeb de Zandronum (base 3.1-alpha, commit
  `92dad02`), porque el cliente oficial no compila en ARM64 útil:
  SDL 1.2, FMOD Ex propietario sin build ARM64, render software con
  ensamblador x86 y GL de escritorio en vez de GLES.
- Juego: Freedoom Phase 2 + FreeDM 0.13.0 oficiales (BSD), incluidos
  completos en el zip de la release, sin BYOF.

## Compilación (aarch64, en servidor ARM)

Script reproducible en `parches-codigo/build-oracle.sh`. Resumen:

- Dependencias jammy arm64 extraídas a sysroot propio, sin instalar
  nada en el sistema; prefijos pkg-config corregidos al sysroot.
- CMake con `NO_GL=ON NO_FMOD=ON NO_GTK=ON`: render software en C
  (sobrado para Doom a 640×480 y evita gl4es) y OpenAL en vez de FMOD.
- `FORCE_INTERNAL_ZLIB/JPEG/BZIP2/GME=ON`, SDL 1.2 del sysroot para
  compilar; en consola se usa la sdl12-compat del firmware Knulli.
- Flags: `-mcpu=cortex-a53 -fcommon -Wno-error`, C++ `gnu++14`.
- Fallo encontrado: la herramienta `lemon` con -O3 se caía generando
  el parser; recompilada a -O0 y la compilación continuó.

## Paquete

- `package/` en este repo: lanzador, `port.json` (version de esquema
  PortMaster fija a 4), `gameinfo.xml`, portada, captura, README y
  mapeo gptokeyb. Sin binarios ni WAD en el repo.
- El zip jugable completo va en la release: motor aarch64, librerías
  de audio empaquetadas (OpenAL, sndfile, mpg123, libbsd/libmd…),
  `freedoom2.wad`, `freedm.wad`, pk3 del motor y licencias.
- Música: el lanzador fuerza `'+snd_mididevice -3'` (OPL interno);
  el defecto del fork llama a un TiMidity++ externo ausente y la
  música quedaba muda. El valor negativo va como argumento único
  entrecomillado o el motor lo ignora.
- Controles twin-stick con gptokeyb cruzado para rótulos físicos H700
  y binds del motor (A puertas/usar, LT saltar, R1 agacharse, X/Y armas).

## Pruebas

- Servidor ARM: host FreeDM con bots, cliente conectando y entrando en
  partida, Freedoom2 MAP01 a 640×480 con pico de 53 MB de RAM, stream
  de música OPL creado sin errores y validador autoinstall OK.
- Hardware RG40XX H/Knulli: arranque, campaña, controles y música
  confirmados. ROCKNIX y LAN entre consolas sin probar en esta edición.

Detalle completo por versión en [COMO-SE-HIZO.md](COMO-SE-HIZO.md).

## Edición LAN v7 / paquete v7.1-lan

- App LÖVE en `package-lan/lanapp/` (main.lua/conf.lua, botones crudos
  H700, sin shaders): configura crear/unirse con el mando y escribe el
  resultado; `Zandronum LAN.sh` delega en `Zandronum.sh` con
  `ZAN_MODE=host|join`. Construcción en
  `parches-codigo/build-lan-v7.py`.
- Crear: servidor dedicado `-host 8 -private -useip <IP Wi-Fi real>`
  con `sv_broadcast 1` + cliente local a esa IP. El `-useip` es la
  clave: sin él, Knulli resuelve el hostname a 127.x y el broadcast
  UDP 15101 nunca sale a la Wi-Fi. Unirse: la app escucha ese
  broadcast y lista la partida por remitente; respaldo por IP
  guardada editable con el mando (puerto 10666).
- Modos: deathmatch FreeDM o cooperativo Freedoom2, MAP01–MAP32,
  bots 0–7, límites de frags/tiempo o dificultad. Sin CTF (los WAD
  no traen mapas con banderas).
- v7.1-lan: mismo código/app/lanzadores que la v7 confirmada entre
  dos consolas; solo README/port.json actualizados (diff de entradas
  del zip: esos dos archivos). Validador autoinstall OK.
