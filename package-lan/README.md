# Zandronum + Freedoom/FreeDM para PortMaster — v7.1-lan (app LAN)

**El nombre:** **Zandronum es el motor** y **Freedoom es el juego**
(Free + Doom, no «Freedom»): campaña gratuita estilo Doom más
**FreeDM**, su variante de mapas deathmatch. Porter: Smok.

La **edición LAN** añade la app que faltaba: una entrada **Zandronum
LAN** en Ports que abre una app LÖVE para configurar la partida con
el mando y lanzarla, sin scripts sueltos ni teclear IP. **LAN
confirmada entre dos consolas** en la misma Wi-Fi (RG40XX H/Knulli,
2026-12-23). El código y la app son idénticos a la v7-lan probada en
hardware; la v7.1 solo actualiza esta documentación y los metadatos
(antes decían «pendiente de confirmación»).

Convive con la edición local v6.1 (campaña/bots offline): este
paquete completo trae las dos entradas, **Zandronum** (solo) y
**Zandronum LAN**; si ya tienes la v6.1, instalarlo encima añade la
entrada LAN y conserva el solo (comparten la carpeta `zandronum/`,
no son dos instalaciones independientes).

## Instalación

- **Completo**: copia `zandronum-portmaster-v7.1-lan.zip` en
  `ports/autoinstall`, abre PortMaster y espera a que instale.
  Aparecen dos entradas: **Zandronum** (solo) y **Zandronum LAN**.
- **Parche** (encima de la v6.1 local o de la v6 LAN):
  descomprime `zandronum-parche-v7.1-lan.zip` encima de `ports/`.
  Añade la entrada Zandronum LAN y actualiza el lanzador; la
  partida en solitario queda como estaba. Si venías de la v6 LAN,
  borra a mano `Zandronum LAN Crear.sh` y `Zandronum LAN
  Unirse.sh` de `ports/` (un zip no puede borrar archivos).

## Cómo jugar en LAN (dos consolas, misma Wi-Fi)

1. Una consola abre **Zandronum LAN → Crear partida**: elige modo
   (Deathmatch FreeDM o Cooperativo Freedoom2), mapa MAP01–MAP32,
   bots 0–7 y su dificultad, límite de frags/tiempo en DM o
   dificultad del juego en coop, y pulsa **Crear y jugar**. Se
   levanta el servidor en segundo plano y entras a jugar en esa
   consola. Apunta su IP: sale en `zandronum/log.txt` («LAN IP
   detectada»).
2. La otra abre **Zandronum LAN → Unirse a partida**: la partida
   creada debe aparecer sola en la lista (descubrimiento por
   broadcast UDP 15101). Elige el mismo juego que quien crea
   (FreeDM o Freedoom2) y pulsa A sobre la partida.
3. Si no aparece (red de invitados, aislamiento de clientes),
   edita la **IP guardada** con el mando poniendo la IP de la
   consola que crea y pulsa **Conectar a la IP guardada**
   (puerto 10666). La IP y los ajustes se guardan entre sesiones.

No hay CTF: ni FreeDM ni Freedoom2 traen mapas con banderas, así
que la app no lo ofrece. La música MIDI suena con el sintetizador
OPL interno, como en la v6.1 local.

## Solo

Abre **Zandronum**: campaña Freedoom Phase 2 en Single Player y
bots sin conexión en Options → Multiplayer Options → Offline
Skirmish. `zandronum/modo.txt`: `freedoom2` o `freedm`.

## Controles (rótulos físicos H700)

- **App LAN**: cruceta arriba/abajo elige, izquierda/derecha
  cambia valores, **A** confirma, **B** atrás, Select+Start sale.
  En la IP: izquierda/derecha octeto, arriba/abajo ±1, L1/R1 ±10.
- **En partida**: stick izquierdo moverse, derecho mirar, RT
  disparar, LT saltar, R1 agacharse, L1 correr, A puertas/usar,
  X arma siguiente, Y anterior, Select mapa, B atrás/pausa,
  Select+Start salir del port.

## Si algo falla

Pasa `zandronum/log.txt`, `zandronum/lan-log.txt` y, si creaste
partida, `zandronum/server-log.txt`. En el de quien crea debe
poner «LAN IP detectada: 192.168.…» y en server-log «IP address
192.168.…:10666» (nunca 127.x).

Juego completo incluido, sin BYOF. Freedoom/FreeDM 0.13.0 son BSD
y el código de Zandronum es libre; licencias dentro del paquete.

Confirmado entre dos consolas en Knulli; ROCKNIX sin probar.
