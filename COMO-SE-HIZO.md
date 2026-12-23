# Zandronum + Freedoom/FreeDM → PortMaster: cómo se ha hecho (POC v1, 2026-12-23)

Propuesto por Smok por el bot tras aparcar Nexuiz en POC por lento.
Pregunta: ¿bots en solitario y LAN entre consolas? Sí a las dos, y viable:
el motor Doom es ligero (53 MB de RSS medidos, frente a 331 MB de Nexuiz v2).

## Ruta

- Upstream Zandronum no va en ARM (SDL 1.2, FMOD Ex propietario sin ARM64,
  render software con ensamblador x86, GL de escritorio no GLES).
- Fork ARM de ptitSeb (github.com/ptitSeb/zandronum, commit 92dad02,
  2021-12-08, base 3.1-alpha): sin ensamblador, OpenAL en vez de FMOD,
  OpenGL opcional vía gl4es. Aquí se compila **sin GL** (`NO_GL=ON`):
  render software en C, que a 640×480 en Doom va sobrado y evita gl4es.
- Freedoom/FreeDM 0.13.0 oficiales (BSD): Phase 2 (campaña 32 niveles) y
  FreeDM (deathmatch). Paquete completo sin BYOF, publicable si va bien.
  Antes de publicar, rebuscar Zandronum/Doom/Freedoom en la app PortMaster.

## Compilación (Oracle ARM, Ubuntu 22.04 jammy, gcc 11)

- Dependencias como .deb jammy arm64 extraídos a sysroot propio
  (`~/mise-zandronum/sysroot`), sin instalar nada en el sistema:
  libsdl1.2-dev, libopenal-dev, libsndfile1-dev, libmpg123-dev,
  libfluidsynth-dev (+ pkg-config, que faltaba en el Oracle).
- cmake 3.28.3 reutilizado del taller (`~/mise-test/openarena/build-tools`).
- `build-oracle.sh`: `NO_GL=ON NO_FMOD=ON NO_GTK=ON`,
  zlib/jpeg/bzip2/gme internos, `-mcpu=cortex-a53 -fcommon -std=gnu++14`.
- Fallo: la herramienta `lemon` compilada con -O3 se caía (segfault)
  generando xlat_parser.c. Recompilada a -O0 a mano y `make` continuó.
- Resultado: ELF aarch64 9,2 MB + zandronum.pk3/brightmaps/skulltag_actors.
  NEEDED: libopenal, libSDL-1.2, libcrypto.so.3, libsndfile, libmpg123.

## SDL 1.2 en la consola (riesgo principal)

El binario enlaza libSDL-1.2.so.0. La SDL 1.2 real de jammy arrastra X11
y no sirve en Knulli, así que **no va en el paquete**: se espera la
sdl12-compat del firmware (SDL 1.2 sobre SDL2), habitual en Batocera/
Knulli/ROCKNIX. El lanzador anota en `log.txt` el resultado de `ldd`
para diagnosticarlo si falta. Compilar sdl12-compat propio quedó
pendiente de aceptación tras un aviso automático de seguridad al clonar
ese repo; si el firmware no la trae, esa es la vía.

Librerías sí empaquetadas (jammy, en `libs.aarch64/`, solo para el
cliente vía LD_LIBRARY_PATH del lanzador): openal+sndio, sndfile+FLAC/
vorbis/opus/ogg, mpg123 y libcrypto.so.3. FluidSynth se carga en
dinámico si está; si no, música MIDI por el sintetizador OPL interno.

## Pruebas en el Oracle (llvmpipe/dummy, no es la Mali ni el mando físico)

- Host FreeDM MAP01 con `+deathmatch 1` y bots con nombre
  (`+addbot Chubbs` etc.; `+addbot` a secas toma el siguiente argumento
  como nombre y falla): los bots entran y hablan por chat.
- **LAN**: host en segundo plano y segundo cliente `-connect
  127.0.0.1:10666`: conecta, autentica el nivel, recibe snapshot y entra
  en la partida con el bot. Es la misma ruta que entre dos consolas.
- Freedoom2 MAP01 en solitario: arranca a 640×480, pico RSS 53 MB.
- Audio OpenAL inicializa; sin dispositivo en el Oracle cae a nosound
  sin tumbar el juego. Captura en el Oracle no salió (SDL dummy/Xvfb
  sin xkbcomp); la portada es el TITLEPIC oficial de Freedoom Phase 2
  extraído del WAD, no una captura inventada.

## Paquete

- `zandronum-portmaster-v1.zip`, 27 MB, MD5
  `c2290657b3e9ba3018a815c39f8b262a`, validador autoinstall OK.
  `port.json` version 4 (esquema), porter Smok, gameinfo.xml con portada.
- Lanzador tipo Nexuiz: busca la carpeta, log en `zandronum/log.txt`,
  HOME propio, gptokeyb twin-stick cruzado para rótulos H700
  (A físico confirma, B físico atrás), Select+Start salir.
- Modo en `zandronum/modo.txt`: `freedoom2` (defecto) o `freedm`.
  Para LAN, las dos consolas con el mismo modo.

## Sin probar (para Smok en la RG40XX H)

- Que arranque en Knulli (SDL 1.2 del firmware), fps y sonido reales.
- Mando físico y rótulos, sensibilidad de mira.
- LAN real entre dos consolas y bots en escaramuza desde el menú.
- ROCKNIX.

## v2 (2026-12-23): libbsd empaquetada

Smok probó la v1 en la RG40XX H/Knulli: no arrancó. Su log
(`inbox-2026-12-23-1302/log.txt`, por el bot) lo cantó: la SDL 1.2
del firmware sí está (`/usr/lib64/libSDL-1.2.so.0`, sdl12-compat),
pero `libbsd.so.0 => not found` y exit 127. La pide `libsndio.so.7`,
dependencia del OpenAL empaquetado; en el Oracle no se vio porque
Ubuntu la trae de sistema. Era el único «not found» del ldd en
consola (ALSA, SDL y demás resuelven del firmware).

Arreglo v2: `libbsd.so.0` 0.11.5 + `libmd.so.0` 1.0.4 (jammy arm64,
BSD, nota en `licenses/libbsd-libmd.txt`) en `libs.aarch64/`, junto
al resto de librerías solo para el cliente. Lanzador v2 con el ldd
ampliado a bsd. Probado en el Oracle con las librerías empaquetadas
delante en LD_LIBRARY_PATH: ldd resuelve libbsd/libmd desde el
paquete y el motor inicializa completo (OpenAL incluido) con exit 0.
Eso prueba la carga; arranque/fps/sonido/mando/LAN siguen para la
consola.

- Completo: `zandronum-portmaster-v2.zip`, 28.146.996 bytes,
  MD5 `f3b55f21e33a9b84d72ad28c8cd8ac68`, validador autoinstall OK.
- Parche v1→v2 (63 KB, enviado por el bot):
  `zandronum-parche-v2.zip`, MD5 `23af9b7d82844bc4371dbbcb73a6907d`,
  descomprimir encima de `ports/`.

## v3/v4 (2026-12-23): LAN visible y puertas con A

Smok confirmó que la v2 arranca y funciona en RG40XX H/Knulli, con
cámara libre, pero no veía la LAN. Causa: Zandronum no tiene «Host Game»
en el menú principal; Browse servers está en Options → Multiplayer
Options y crear partida es lanzar servidor dedicado con `-host`. El
README v2 mandaba a un menú inexistente.

v3 añade tres entradas en Ports (`gameinfo.xml` + `port.json` items):
Zandronum (solo), Zandronum LAN Crear y Zandronum LAN Unirse. Crear
fuerza FreeDM, levanta servidor dedicado en segundo plano
(`-host 8 -private +deathmatch 1 +sv_broadcast 1 +sv_updatemaster 0
+map MAP01 +addbot Chubbs/Deimos/Crash`, log en `server-log.txt`) y
entra como cliente a `127.0.0.1:10666`. Unirse fuerza FreeDM y abre
`+menu_browser_servers 1 +wait 35 +openmenu ZA_Browser` (Local).
Probado en Oracle: host MAP01 con los 3 bots, cliente conectado,
nivel autenticado y snapshot recibido; Unirse guarda
`menu_browser_servers=1`. LAN real entre consolas sin probar.

v4, a petición de Smok («puertas con A»): el mapeo anterior era
incorrecto. A físico enviaba Enter = `invuse`, LT enviaba Space =
`+use` (abría puertas) y L3 enviaba E sin bind útil, aunque el README
dijera LT saltar. Lanzador v4 pasa binds como argumentos únicos:
`'+bind enter +use' '+bind space +jump' '+bind e +use'`. Así A confirma
menús y abre puertas/usar, LT salta y L3 también usa. Probado en Oracle:
el ini guarda `enter=+use`, `space=+jump`, `e=+use`. Ojo: pasar
`+bind enter +use` sin comillas como tres argumentos no aplicaba el bind.

- v3 completo MD5 `b41fcbf17e0f7d68af1e0b88dcf9c6b1`, parche
  `e20a37715be0bf5fc54cb63e399f0aeb` (enviados por bot, mensajes
  249-251, sustituidos enseguida por v4).
- v4 completo MD5 `dbc4ca0ac06f79cb7b97e1829dd62424`, parche
  `4dcdff010668e6e4778717268ff5d981`, validador autoinstall OK.

## v5 (2026-12-23): no espectador, armas X/Y, agacharse R1

Smok probó LAN Crear en la RG40XX H: arrancaba y salían los bots,
pero él era espectador y no podía disparar. Causa: Zandronum entra por
defecto como espectador (`cl_startasspectator` true; el HUD dice
«Spectating - Press USE to join»). Arreglo en el lanzador para todas
las entradas: `+cl_startasspectator 0 +cl_respawnonfire 1`, así al
conectar entra directo a jugar y al morir reaparece disparando. Si
alguna vez quedara de espectador, A (Enter = `+use`) es el botón de
unirse.

Controles de campaña que preguntó (agacharse / cambiar de arma /
saltar): saltar ya era LT (Space = `+jump`, v4) y se queda. X/Y
enviaban `]`/`[` sin bind propio, que en ZDoom es inventario
(invnext/invprev), no armas: ahora el lanzador pasa
`'+bind ] weapnext' '+bind [ weapprev'` y el gptk se cruza por rótulo
físico H700 (x=oeste=rótulo Y → `[`, y=norte=rótulo X → `]`), así
X físico arma siguiente e Y físico arma anterior. Agacharse no tenía
botón: R1 pasa de mapa duplicado a Ctrl con `'+bind ctrl +crouch'`
(mantener para agacharse); el mapa sigue en Select.

Sin prueba de ejecución nueva en Oracle en esta v5 (cambios de cvar y
binds documentados de Zandronum/ZDoom; validador autoinstall del zip
completo, abajo). Pendiente en hardware: entrar jugando en LAN Crear
y disparar, X/Y con dos armas en campaña, R1 agacharse, LT saltar.
- v5 completo: `zandronum-portmaster-v5.zip`, 28.020.741 bytes,
  MD5 `629ca73c81c6abe273b9b720de2775b6`, validador autoinstall OK.
- Parche v4→v5: `zandronum-parche-v5.zip`, 8.023 bytes,
  MD5 `28e297f09bd7f7098d44ad5d466fe466`. Enviados por el bot privado
  (parche 255, completo 256, explicación 257), MD5 verificados en
  Oracle antes de enviar; script `send-v5-oracle.py`.

## v6 (2026-12-23): descubrimiento LAN con -useip; nombre aclarado

Smok preguntó si el juego se llama «Freedom» o Zandronum: **Zandronum
es el motor** y **Freedoom (Free+Doom) es el juego** (campaña Phase 2;
FreeDM, mapas deathmatch). Queda escrito en la cabecera del README y
del lanzador v6.

Logs que pasó por el bot (mensajes 260-262, misma consola como
servidor y cliente; guardados en `inbox-2026-12-23-1750/`): confirman
la sospecha de la revisión anterior. `server-log.txt` canta
`IP address 127.0.1.1:10666` y `log.txt`, `127.0.1.1:10667`: Knulli
resuelve el hostname a 127.x, `NETWORK_GetLocalAddress` lo toma como
dirección local y `SERVER_MASTER_Broadcast` (sv_master.cpp) calcula
el broadcast por clases: 127.x es clase A → 127.255.255.255, que nunca
sale a la Wi-Fi. Por eso crear+jugar contra bots iba, pero la otra
consola no veía el servidor en el navegador. De paso, su log muestra
un segfault al salir (código 139) tras la partida; anotado, sin tocar
en esta v6.

Arreglo v6, solo lanzador: `detect_lan_ip()` saca la IP Wi-Fi real
(`ip route get` → `ip addr scope global` → `hostname -I`, descartando
127.x; ajuste manual `ZAN_IP`) y se pasa `-useip <IP>` al servidor
dedicado y al cliente local de Crear, que ahora conecta a
`<IP>:10666` en vez de 127.0.0.1 (con `-useip` el socket se liga a esa
IP y loopback ya no lo alcanza). Unirse también pasa `-useip` (liga
el socket LAN UDP 15101 a la Wi-Fi) y resetea
`menu_browser_gametype 0`. Sin IP detectada, avisa en el log y sigue
como antes. Ojo: si la red casera fuera 10.x/8, el broadcast por
clases seguiría sin ser el de la subred; en 192.168.x.x (clase C →
x.x.x.255) es correcto. Si Smok está en 10.x y no se ve, tocaría
parchear el motor para anunciar también a 255.255.255.255.

Probado en Oracle con el zip v6 extraído (`oracle-test-v6.sh`):
servidor `-useip 10.0.0.79` anuncia `IP address 10.0.0.79:10666`,
bots dentro, y cliente `-useip 10.0.0.79 -connect 10.0.0.79:10666`
conecta, autentica el nivel, recibe snapshot y entra en partida
(exit 124 por timeout de la prueba, sin `+quit`, que cancelaba la
conexión). La escucha local del broadcast UDP 15101 no recibió nada
en el VPC del Oracle (10.x, broadcast de clase A fuera de subred),
así que el descubrimiento real entre dos consolas en su Wi-Fi queda
para su prueba: v6 en ambas, misma Wi-Fi, una Crear y otra Unirse;
en logs debe salir «LAN IP detectada» e «IP address 192.168.…».
- v6 completo: `zandronum-portmaster-v6.zip`, 28.301.110 bytes,
  MD5 `18e59ddcf5ca3bfe71f9996c4935bfeb`, validador autoinstall OK.
- Parche v5→v6: `zandronum-parche-v6.zip`, 9.897 bytes,
  MD5 `32ada71e8a5541ed968e11f95360782a`.

## v6 local (2026-12-23): edición solo local + borrador de post

Smok pidió dejar la LAN para seguirla aparte y hacer de momento una
versión solo local, con post preparado con mimo en el bot para revisarlo
antes de publicar. Como la v6 LAN ya existía con ese nombre/zip, esta
edición se llama **v6-local** (`zandronum-portmaster-v6-local.zip`) para
no reutilizar nombre con contenido distinto; la rama LAN en `port/`
queda intacta e independiente.

Construcción reproducible con `build-local-v6.py`: copia `port/` a
`local-v6/`, elimina `Zandronum LAN Crear.sh`/`Unirse.sh`, recorta del
lanzador todo el bloque host/join/`-useip`/servidor (queda campaña +
Offline Skirmish contra bots; `modo.txt` freedoom2/freedm sigue valiendo
en local), portada regenerada desde el TITLEPIC oficial con banda
«campaña + bots», README/port.json/gameinfo de una sola entrada y sin
promesa LAN. Ojo al instalar encima de la POC LAN: autoinstall no borra
lanzadores antiguos, hay que eliminar los dos `.sh` LAN a mano.

Pruebas: `bash -n` OK, validador autoinstall OK y Oracle con el zip
final extraído (`oracle-test-local-v6.sh`): sin entradas LAN, Freedoom
Phase 2 MAP01 a 640×480 cargado y en partida hasta cortar la prueba
(timeout 124), binds enter=+use / space=+jump / ctrl=+crouch guardados.
Hardware: Smok ya confirmó campaña y controles en RG40XX H/Knulli en
la línea v5/v6; ROCKNIX sin probar. Antes de publicar, rebuscar
Zandronum/Freedoom en la app de PortMaster.

- Zip: 28.017.950 bytes, MD5 `5ea4975ee90881a8176844d9b90372cd`,
  SHA-256 `78d3c8f3d47b7703fb8a3a64ceed148da7634f35c12c0a9c2c33a29dcd2b1d65`.
- Borrador de post en `post-canal-local-v6.html` (título con coletilla
  «para PortMaster», descripción, controles por bloques con rótulos
  H700, instalación autoinstall, licencia/enlaces oficiales, MD5 y
  aviso honesto de edición local/ROCKNIX sin probar).
- Enviado al privado del bot para revisión de Smok, sin publicar:
  intro 266, portada 267, texto del post 268, zip 269 y nota 270
  (`send-local-v6-oracle.py`, guarda antiduplicado en el Oracle).

## v6.1 local (2026-12-23): música OPL, post corregido

Smok revisó el borrador y cazó que el post decía «música y sonidos»
pero en su consola solo sonaban los efectos. Tenía razón: los WAD
llevan 35 lumps de música cada uno (`D_*`), pero el fork mapea el
`snd_mididevice -1` por defecto a TiMidity++ externo
(`music_midistream.cpp`: `case -1: return MDEV_TIMIDITY`), que no va
en el paquete ni en Knulli: `execvp failed` y música muda. El
sintetizador OPL interno es `snd_mididevice -3` y no necesita
soundfont ni binarios externos; ojo, el valor negativo hay que
pasarlo como argumento único entrecomillado (`'+snd_mididevice -3'`),
sin comillas el motor lo ignora y se queda en -1.

Arreglo v6.1-local (`build-local-v61.py` desde `local-v6/`): lanzador
con `'+snd_mididevice -3'`, README con sección Música, port.json y
post corregido (`post-canal-local-v61.html`: la música MIDI suena con
el OPL interno). No se reutiliza el nombre v6-local con contenido
distinto. La rama LAN en `port/` sigue con el defecto sin música:
aplicar el mismo arreglo cuando se retome.

Pruebas: validador autoinstall OK, `bash -n` OK y Oracle con el zip
final (`oracle-test-local-v61.sh`, `ALSOFT_DRIVERS=null` para que
OpenAL cree el stream sin tarjeta): MAP01 con OPL sin `execvp failed`
ni «Could not open MIDI out device» y `snd_mididevice=-3` guardado;
con el defecto, en la misma prueba, `execvp failed`. Eso prueba que
el stream se crea; que suene en la RG40XX H lo confirma Smok antes
de publicar.

- Completo: `zandronum-portmaster-v6.1-local.zip`, 28.018.308 bytes,
  MD5 `f82b97bb6bda15d42ab429d22e160344`.
- Parche v6-local→v6.1-local: `zandronum-parche-v61-local.zip`,
  4.982 bytes, MD5 `6499455c603b28d24a80f2516c481112`.
- Enviado al privado del bot (intro 271, parche 272, zip 273, post
  corregido 274, nota 275; `send-local-v61-oracle.py`), sin publicar.


## Publicación v6.1 local (2026-12-23)

Smok confirmó música OPL funcionando en RG40XX H/Knulli y pidió
publicar. Canal @smok008/463-465, índice /422 actualizado, repo
github.com/Smok8/zandronum-portmaster con release v6.1-local y zip.
Taller Web actualizado. LAN aparte.

## v7-lan: app LÖVE de configuración LAN (2026-12-23)

Smok preguntó si la v6.1 local publicada quedó preparada para
«poner la otra app y que lance el online» y autorizó hacerla y
probarla. Respuesta honesta: la v6.1 publicada no lleva app ni
entradas LAN; la base era la rama LAN POC v6 (servidor dedicado,
`-useip`, binds, `cl_startasspectator 0`) y sobre ella se monta la
app, sin tocar lo publicado ni publicar nada nuevo.

Diseño (`lanapp-src/`, `build-lan-v7.py` desde `port/`):

- Dos entradas en Ports: **Zandronum** (solo, como la v6.1, con
  música OPL `'+snd_mididevice -3'` también en esta rama) y
  **Zandronum LAN** (app LÖVE 11.5 del runtime PortMaster, patrón
  Barajas: botones crudos H700 A=4 B=5 Y=6 X=7 L1=8 R1=9
  Select=10 Start=11 + hat/ejes, una sola fuente, sin shaders).
- La app no juega: configura con el mando y sale escribiendo
  `lan-result.txt` en su guardado
  (`zandronum/conf-lan/love/zandronum-lan/`); `Zandronum LAN.sh`
  lo copia a `zandronum/lan-config.txt` y delega en
  `Zandronum.sh` con `ZAN_MODE=host|join`. Ajustes e IP persisten
  en `lan-settings.txt`. El lanzador solo acepta valores de listas
  cerradas/numéricos acotados de la config.
- **Crear**: modo DM (FreeDM) o cooperativo (Freedoom2), mapa
  MAP01–MAP32 (ambos WAD traen 32), bots 0–7 (Chubbs, Deimos,
  Crash, Aldebaran, Procyon, Sirius, Rigel de `botinfo.txt`),
  dificultad de bots 0–4 (`botskill`), en DM límite de frags
  (0/10/20/30/50) y tiempo (0/5/10/15/30 min), en coop dificultad
  del juego (`skill` 0–4). Servidor dedicado `-host 8 -private
  -useip <IP Wi-Fi>` con `sv_broadcast 1` + cliente local a esa
  IP, como la v6. **Sin CTF**: ni FreeDM ni Freedoom2 traen mapas
  con banderas; no se ofrece lo que los datos no soportan.
- **Unirse**: descubrimiento propio escuchando el broadcast UDP
  15101 del servidor (cada segundo). El paquete va codificado
  Huffman, así que no se parsea el contenido: basta el remitente
  (IP y puerto del servidor) para listar y conectar con
  `-connect <IP>:<puerto>`. El WAD (FreeDM/Freedoom2) se elige en
  la app y debe coincidir con quien crea. Respaldo: IP guardada
  editable con el mando (octetos, L1/R1 ±10) y conexión directa a
  `:10666`. Sin IP en config, el lanzador cae al navegador interno
  de la v6.
- Parche pequeño encima de la v6.1 local o de la v6 LAN (añade la
  entrada LAN y actualiza el lanzador; el solo queda igual). Si
  venía de la v6 LAN hay que borrar a mano `Zandronum LAN
  Crear.sh`/`Unirse.sh`: un zip no borra archivos. Paquete
  completo autocontenido también, sin pisar v6 ni v6.1-local.
- `ZAN_FULLSCREEN` (defecto 1) en el lanzador: con vídeo dummy,
  `+fullscreen 1` segfaulta en el Oracle tras inicializar UDP
  (bisecado contra la invocación v6; en consola va a pantalla
  completa, confirmado en la v6.1).

Pruebas en Oracle (`harness-lan.lua` + `oracle-remote-lan-v7.sh`,
contenedor `mise-love-test:local` con mando falso, zip final):

- App 21/21 PASS: menú→crear (modo coop, MAP03, bots 2, ajustes
  guardados), B atrás, menú→unirse (UDP 15101 escuchando, partida
  listada), edición de IP con mando, foco en la descubierta,
  persistencia entre sesiones (modo/mapa/bots/IP de la última
  partida), cruceta que envuelve y resultados `action=join` /
  `action=host` correctos. Capturas en `lan-v7-shots/` (el primer
  pase cantó valores largos envolviendo a la fila siguiente;
  etiquetas acortadas y regresión repetida con el zip final).
- Descubrimiento: el VPC del Oracle es 10.x y el broadcast de
  clase A del servidor real no vuelve al mismo host (ya visto en
  la v6), así que la llegada del anuncio se simuló con un emisor
  UDP al 15101 desde el puerto 10666 mientras el servidor real
  anunciaba. Probada la escucha/listado/selección de la app; el
  anuncio real entre dos consolas en Wi-Fi 192.168.x queda para
  hardware, igual que rótulos físicos, audio Knulli y ROCKNIX.
- Lanzador con la config generada por la app: host DM MAP03
  bots=2 (Chubbs/Deimos dentro, cliente autentica y entra),
  join directo a IP contra servidor aparte (autentica y entra) y
  host cooperativo Freedoom2 MAP01 bots=1 (entra). Validador
  autoinstall OK en completo y parche; `port.json` version 4.

- Completo: `zandronum-portmaster-v7-lan.zip`, 28.029.173 bytes,
  MD5 `3399e338126a2ffcb44b34a8b8a684c9`.
- Parche: `zandronum-parche-v7-lan.zip`, 15.490 bytes,
  MD5 `d6e731bb359cd9523a089176c8e1054c`.
- Enviado al privado del bot (parche 280, zip 281, explicación
  282; `send-lan-v7-oracle.py`, offset 741208424 confirmado y
  buzón vacío). Sin publicar en canal ni repo: espera prueba de
  Smok con dos consolas en la misma Wi-Fi y su visto bueno.

## Confirmación LAN y publicación v7.1-lan (2026-12-23)

Smok confirmó por el bot (mensaje privado 283): «funcionaa la LAN,
perfecto, he podido jugar con 2 consolas». LAN entre dos consolas en
la misma Wi-Fi confirmada en Knulli (crear, descubrir, unirse y
jugar); ROCKNIX sigue sin probar.

Publicación pedida por él: editar el post v6.1 (método del port +
aclarar que es la edición de campaña) y post nuevo de la LAN con
guía, indicando que ambas ediciones se pueden tener instaladas.

Paquete final **v7.1-lan** (`zandronum-portmaster-v7.1-lan.zip`,
28.029.459 bytes, MD5 `70215e78502e9b411e97933432b09792`, SHA-256
`e034b26bc8c939cf9c74c69fadfb8198f972449ce155a6216cc84ab606b96524`):
no se reutiliza el nombre v7-lan con contenido distinto. Código,
app LÖVE y lanzadores idénticos a la v7 probada en hardware;
diff de entradas contra el zip v7: solo cambian `README.md` y
`port.json` (antes «pendiente de confirmación», ahora confirmado).
Parche equivalente `zandronum-parche-v7.1-lan.zip` (15.839 bytes,
MD5 `6411daaf982ec9ce62878502c19d85b6`). Validador autoinstall OK;
extracción en Oracle con `bash -n` de ambos lanzadores y
`port.json` version 4 verificados.

Canal @smok008: captura app LAN /466, texto /467, zip /468; texto
v6.1 /464 editado en su sitio (sección «Cómo está hecho el port»,
v6.1 = campaña/bots offline, enlace a /467; captura /463 y zip /465
intactos); índice /422 con ambas entradas y Goody /306 intacto
(44 enlaces verificados por API). Repo y release v7.1-lan
actualizados; Taller Web con ficha de ambas ediciones.

Ajuste posterior el mismo día: Smok añadió por el bot «y que tambien
sirve para modo con bots». El texto /467 se editó en su sitio (captura
/466 y zip /468 intactos) para dejar explícito que la edición LAN
también sirve en solitario rellenando la partida DM/coop con 0–7 bots
y su dificultad, además de entre dos consolas; misma aclaración en
README/release v7.1-lan y en la ficha del Taller Web. Sin cambios de
paquete: MD5 `70215e78502e9b411e97933432b09792`, ROCKNIX sin probar.
