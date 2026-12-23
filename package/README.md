# Zandronum + Freedoom/FreeDM para PortMaster — v6.1 local

**Zandronum es el motor** (derivado de ZDoom/Skulltag) y **Freedoom es
el juego** — Free + Doom —: campaña gratuita estilo Doom con mapas,
enemigos, música y sonidos propios, más **FreeDM**, su variante de
mapas deathmatch. En Ports la entrada se llama Zandronum, pero lo que
juegas en campaña es Freedoom Phase 2.

Esta es la **edición local**: campaña en solitario y escaramuza contra
bots sin conexión, con cámara libre, salto y agacharse, controles
twin-stick y render software a 640×480. No incluye entradas LAN; el
multijugador entre consolas sigue en desarrollo aparte.

Juego completo incluido, sin BYOF: Freedoom/FreeDM 0.13.0 son BSD y el
código de Zandronum es libre. Confirmado arrancando y jugando en
RG40XX H/Knulli. ROCKNIX sin confirmar.

## Instalación

Copia el zip en `ports/autoinstall`, abre PortMaster y espera a que
instale. Debe aparecer una sola entrada: **Zandronum**.

Si venías de una POC con entradas LAN, borra manualmente
`Zandronum LAN Crear.sh` y `Zandronum LAN Unirse.sh` de `ports/`:
autoinstall no elimina lanzadores antiguos.

## Cómo jugar

- **Campaña**: abre **Zandronum** y entra en Single Player. Son los
  32 niveles de Freedoom Phase 2.
- **Bots sin conexión**: Options → Multiplayer Options → Offline
  Skirmish. Puedes jugar en los mapas de campaña o cambiar el modo.
- **Modo**: edita `zandronum/modo.txt`: `freedoom2` (campaña, defecto)
  o `freedm` (mapas deathmatch, ideales para escaramuza contra bots).

## Controles (rótulos físicos H700)

- Stick izquierdo: moverse. Stick derecho: mirar / cursor de menús.
- RT: disparar (clic en menús). LT: saltar. R3: fuego secundario.
- A: confirmar en menús y abrir puertas / usar en partida.
  B: atrás/pausa. Start: menú/pausa. Select: mapa.
- X: arma siguiente. Y: arma anterior. R1: agacharse (mantener).
  L1: correr. L3: usar.
- Salir del port: Select+Start.

## Música

La música MIDI de Freedoom suena con el sintetizador OPL interno
del motor (`snd_mididevice -3`, forzado en el lanzador): el
dispositivo por defecto de este fork llama a un TiMidity++
externo que no está en la consola y la música quedaba muda,
solo con efectos. Volumen en Options → Sound.

## Ajustes

- `zandronum/modo.txt`: `freedoom2` o `freedm`.
- Sensibilidad de mira: en el juego, Options → Mouse, o
  `mouse_sensitivity` en `zandronum/home/.config/zandronum/zandronum.ini`.
- Resolución: variables `ZAN_WIDTH`/`ZAN_HEIGHT` en el lanzador.

## Si algo falla

Pasa `log.txt` de la carpeta `zandronum/`.
