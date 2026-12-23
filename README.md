# 👹 Zandronum + Freedoom v6.1 local para PortMaster

**Zandronum es el motor** y **Freedoom es el juego**: una campaña gratuita
estilo Doom con sus propios mapas, enemigos, armas, música y sonidos.
Doom modernizado en la portátil, sin necesitar ningún archivo comercial.

| Portada | Freedoom Phase 2 | FreeDM |
| :---: | :---: | :---: |
| [![Portada](screenshots/cover.png)](screenshots/cover.png) | [![Freedoom Phase 2](screenshots/freedoom-phase2.jpg)](screenshots/freedoom-phase2.jpg) | [![FreeDM](screenshots/freedm.jpg)](screenshots/freedm.jpg) |

*Capturas in-game de Freedoom Phase 2 y FreeDM reutilizadas de la
[página oficial de capturas de Freedoom](https://freedoom.github.io/screenshots.html)
(GZDoom), bajo la misma licencia BSD del juego; la portada es del paquete.*

## 🗺️ Qué trae

- **Freedoom Phase 2**: 32 niveles de llaves, secretos, emboscadas y
  hordas, con escopeta de doble cañón incluida.
- **FreeDM**: mapas deathmatch para escaramuza contra bots sin conexión.
- Cámara libre con el stick derecho, salto y agacharse: se juega como un
  FPS moderno, con el alma y la velocidad de siempre.
- Render software a 640×480, controles twin-stick y música MIDI con el
  sintetizador OPL interno del motor.
- Juego completo incluido, **sin BYOF**. Freedoom/FreeDM 0.13.0 son BSD
  y el código de Zandronum es libre; licencias dentro del paquete.

Esta primera versión es **local**: campaña y bots offline. La LAN entre
consolas sigue en desarrollo aparte y llegará cuando esté fina.

## 📥 Descarga e instalación

📦 **[Descargar `zandronum-portmaster-v6.1-local.zip`](https://github.com/Smok8/zandronum-portmaster/releases/download/v6.1-local/zandronum-portmaster-v6.1-local.zip)**
· [Release v6.1-local](https://github.com/Smok8/zandronum-portmaster/releases/tag/v6.1-local)
· [Post en el canal](https://t.me/smok008/464)

1. Copia el zip en `ports/autoinstall` de la SD.
2. Abre PortMaster y se instala solo.
3. Aparece una entrada: **Zandronum**.

MD5: `f82b97bb6bda15d42ab429d22e160344` ·
SHA-256: `7135bab2e09bbe18603ec9452453da5d8fe85a9ae65d28e0f9684e4cdd019030`

## 🎮 Cómo jugar

- **Campaña**: Single Player (32 niveles de Freedoom Phase 2).
- **Bots sin conexión**: Options → Multiplayer Options → Offline Skirmish.
- **Modo**: edita `zandronum/modo.txt`: `freedoom2` (campaña, defecto)
  o `freedm` (mapas deathmatch).

## 🕹️ Controles (rótulos físicos H700)

- **En partida**: stick izquierdo moverse, stick derecho mirar, **RT**
  disparar, **R3** fuego secundario, **LT** saltar, **R1** agacharse
  manteniendo y **L1** correr.
- **Puertas y armas**: **A** abrir puertas / usar, **X** arma siguiente,
  **Y** arma anterior, **L3** usar y **Select** mapa.
- **Menús**: stick derecho o cruceta, **A** confirmar, **B** atrás,
  **Start** pausa y **Select+Start** salir del port.

## ✅ Estado

Probado en **RG40XX H con Knulli**: campaña, controles y música OPL
confirmados en hardware. **ROCKNIX sin probar** todavía.

## 🔧 Cómo se ha hecho

Fork ARM de Zandronum compilado aarch64 con render software, OpenAL y
SDL 1.2 del firmware, controles twin-stick con gptokeyb y música MIDI
por el OPL interno (`snd_mididevice -3`). Detalle completo, fallos por
versión y pruebas en [COMO-SE-HIZO.md](COMO-SE-HIZO.md) y
[BUILD.md](BUILD.md). En `package/` va el lanzador y metadatos sin
binarios ni WAD; el paquete jugable completo está en la release.

Motor: https://zandronum.com/ · Juego: https://freedoom.github.io/

Si algo falla, pasa `log.txt` de la carpeta `zandronum/`, con consola
y firmware. 🐘
