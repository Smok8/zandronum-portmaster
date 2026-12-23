# 👹 Zandronum + Freedoom para PortMaster — campaña v6.1 y LAN v7

**Zandronum es el motor** y **Freedoom es el juego**: una campaña gratuita
estilo Doom con sus propios mapas, enemigos, armas, música y sonidos.
Doom modernizado en la portátil, sin necesitar ningún archivo comercial,
y ahora también **entre consolas en la misma Wi-Fi**.

| Portada | Freedoom Phase 2 | FreeDM |
| :---: | :---: | :---: |
| [![Portada](screenshots/cover.png)](screenshots/cover.png) | [![Freedoom Phase 2](screenshots/freedoom-phase2.jpg)](screenshots/freedoom-phase2.jpg) | [![FreeDM](screenshots/freedm.jpg)](screenshots/freedm.jpg) |

| App LAN: crear o unirse | App LAN: crear partida |
| :---: | :---: |
| [![App LAN, menú](screenshots/lan-menu.png)](screenshots/lan-menu.png) | [![App LAN, crear partida](screenshots/lan-create.png)](screenshots/lan-create.png) |

*Capturas in-game de Freedoom Phase 2 y FreeDM reutilizadas de la
[página oficial de capturas de Freedoom](https://freedoom.github.io/screenshots.html)
(GZDoom), bajo la misma licencia BSD del juego; la portada es del paquete
y las capturas de la app LAN son de la propia app del port.*

## 🗺️ Qué trae

- **Freedoom Phase 2**: 32 niveles de llaves, secretos, emboscadas y
  hordas, con escopeta de doble cañón incluida.
- **FreeDM**: mapas deathmatch para escaramuza contra bots o en LAN.
- Cámara libre con el stick derecho, salto y agacharse: se juega como un
  FPS moderno, con el alma y la velocidad de siempre.
- Render software a 640×480, controles twin-stick y música MIDI con el
  sintetizador OPL interno del motor.
- Juego completo incluido, **sin BYOF**. Freedoom/FreeDM 0.13.0 son BSD
  y el código de Zandronum es libre; licencias dentro del paquete.

## 📦 Dos ediciones, se pueden tener las dos

- **v6.1 local — campaña**: solitario y bots offline, una entrada
  **Zandronum**. [Post en el canal](https://t.me/smok008/464) ·
  [Release v6.1-local](https://github.com/Smok8/zandronum-portmaster/releases/tag/v6.1-local)
- **v7 LAN — entre consolas y con bots** (paquete v7.1-lan):
  deathmatch FreeDM o cooperativo Freedoom2 entre consolas en la misma
  Wi-Fi, con app para crear/unirse con el mando. **También sirve para
  modo con bots en solitario**: crea partida y rellénala con 0–7 bots
  a la dificultad que quieras (DM contra ellos o coop con ellos de
  compañeros); con dos consolas, los bots completan la partida igual. Trae dos entradas, **Zandronum** (solo) y
  **Zandronum LAN**. Si ya tienes la v6.1, instalar este encima añade la
  entrada LAN y conserva el solo; comparten la carpeta `zandronum/`, no
  son dos instalaciones independientes.
  [Post en el canal](https://t.me/smok008/467) ·
  [Release v7.1-lan](https://github.com/Smok8/zandronum-portmaster/releases/tag/v7.1-lan)

## 📥 Descarga e instalación

📦 **[Descargar `zandronum-portmaster-v7.1-lan.zip` (LAN + solo)](https://github.com/Smok8/zandronum-portmaster/releases/download/v7.1-lan/zandronum-portmaster-v7.1-lan.zip)**

📦 **[Descargar `zandronum-portmaster-v6.1-local.zip` (solo campaña)](https://github.com/Smok8/zandronum-portmaster/releases/download/v6.1-local/zandronum-portmaster-v6.1-local.zip)**

1. Copia el zip en `ports/autoinstall` de la SD (en las dos consolas si
   vas a jugar en LAN).
2. Abre PortMaster y se instala solo.
3. Edición LAN: aparecen **Zandronum** y **Zandronum LAN**. Edición
   local: solo **Zandronum**.

MD5 v7.1-lan: `70215e78502e9b411e97933432b09792` ·
SHA-256: `e034b26bc8c939cf9c74c69fadfb8198f972449ce155a6216cc84ab606b96524`

MD5 v6.1-local: `f82b97bb6bda15d42ab429d22e160344` ·
SHA-256: `7135bab2e09bbe18603ec9452453da5d8fe85a9ae65d28e0f9684e4cdd019030`

El código y la app del paquete v7.1-lan son idénticos a la v7 probada
en hardware entre dos consolas; la v7.1 solo actualiza la documentación
y los metadatos que decían «pendiente de confirmación».

## 📶 Guía LAN paso a paso

Las dos consolas en la **misma Wi-Fi**, con la edición LAN en ambas.

1. **Crear**: una consola abre **Zandronum LAN → Crear partida**: modo
   (Deathmatch FreeDM o Cooperativo Freedoom2), mapa MAP01–MAP32, bots
   0–7 y su dificultad, límite de frags/tiempo en DM o dificultad del
   juego en coop, y **Crear y jugar**. Se levanta el servidor y entras a
   jugar en esa consola. Sin segunda consola también vale: esa misma
   partida creada con bots es el modo con bots en solitario.
2. **Unirse**: la otra abre **Zandronum LAN → Unirse a partida**. La
   partida creada aparece sola en la lista (descubrimiento automático
   por broadcast UDP 15101); elige el mismo juego que quien crea
   (FreeDM o Freedoom2) y pulsa **A** sobre la partida.
3. **Si no aparece** (red de invitados, aislamiento de clientes): edita
   la **IP guardada** con el mando poniendo la IP de la consola que crea
   y pulsa **Conectar a la IP guardada** (puerto 10666). La IP y los
   ajustes se guardan entre sesiones.

Sin CTF: ni FreeDM ni Freedoom2 traen mapas con banderas.

## 🎮 Cómo jugar en solitario

- **Campaña**: Single Player (32 niveles de Freedoom Phase 2).
- **Bots sin conexión**: Options → Multiplayer Options → Offline Skirmish,
  o con la app **Zandronum LAN → Crear partida** rellenando con 0–7 bots
  (DM en FreeDM o coop en Freedoom2), aunque no se una ninguna consola.
- **Modo**: edita `zandronum/modo.txt`: `freedoom2` (campaña, defecto)
  o `freedm` (mapas deathmatch).

## 🕹️ Controles (rótulos físicos H700)

- **App LAN**: cruceta arriba/abajo elige, izquierda/derecha cambia
  valores, **A** confirma, **B** atrás, **Select+Start** sale. Editando
  la IP: izquierda/derecha octeto, arriba/abajo ±1, **L1/R1** ±10.
- **En partida**: stick izquierdo moverse, stick derecho mirar, **RT**
  disparar, **R3** fuego secundario, **LT** saltar, **R1** agacharse
  manteniendo y **L1** correr.
- **Puertas y armas**: **A** abrir puertas / usar, **X** arma siguiente,
  **Y** arma anterior, **L3** usar y **Select** mapa.
- **Menús**: stick derecho o cruceta, **A** confirmar, **B** atrás,
  **Start** pausa y **Select+Start** salir del port.

## ✅ Estado

Probado en **RG40XX H con Knulli**: campaña, controles y música OPL
confirmados, y **LAN confirmada entre dos consolas** en la misma Wi-Fi
(crear, descubrir, unirse y jugar). **ROCKNIX sin probar** todavía.

## 🔧 Cómo se ha hecho

Fork ARM de ptitSeb de Zandronum compilado aarch64 con render software
(sin GL ni gl4es), audio OpenAL, SDL 1.2 del firmware (sdl12-compat),
controles twin-stick con gptokeyb y música MIDI por el OPL interno
(`snd_mididevice -3`). La app LAN es LÖVE: configura la partida y lanza
el servidor dedicado con la IP Wi-Fi real de la consola (`-useip`), que
es lo que permite que la otra consola descubra la partida. Detalle
completo, fallos por versión y pruebas en [COMO-SE-HIZO.md](COMO-SE-HIZO.md)
y [BUILD.md](BUILD.md). En `package/` (v6.1 local) y `package-lan/`
(v7.1-lan, con el código de la app en `package-lan/lanapp/`) van
lanzadores y metadatos sin binarios ni WAD; los paquetes jugables
completos están en las releases.

Motor: https://zandronum.com/ · Juego: https://freedoom.github.io/

Si algo falla, pasa `log.txt` de la carpeta `zandronum/` (y en LAN
también `lan-log.txt` y, si creaste partida, `server-log.txt`), con
consola y firmware. 🐘
