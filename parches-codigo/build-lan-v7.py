#!/usr/bin/env python3
"""Build Zandronum v7-lan: app LÖVE de configuración LAN.

Base: port/ (POC v6 LAN, -useip) sin tocar la edición local v6.1
publicada. La v7-lan es un paquete completo autocontenido con dos
entradas en Ports (Zandronum solo + Zandronum LAN app) y un parche
pequeño que se pone encima de la v6.1 local o de la v6 LAN: añade
la entrada LAN y actualiza Zandronum.sh (solo intacto + música OPL
también en LAN). Si venías de la v6 LAN hay que borrar a mano las
entradas viejas "Zandronum LAN Crear.sh" y "Zandronum LAN
Unirse.sh" de ports/: un zip no puede borrar archivos.
"""
import hashlib
import json
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "port"          # POC v6 LAN (binario, WADs, libs, portada)
APP = ROOT / "lanapp-src"    # app LÖVE + lanzadores v7
OUT = ROOT / "lan-v7"
ZIP = ROOT / "zandronum-portmaster-v7-lan.zip"
PATCH = ROOT / "zandronum-parche-v7-lan.zip"

if OUT.exists():
    shutil.rmtree(OUT)
shutil.copytree(SRC, OUT)

# Entradas viejas de la rama LAN v6: fuera, las sustituye la app.
for old in ("Zandronum LAN Crear.sh", "Zandronum LAN Unirse.sh"):
    (OUT / old).unlink()

# Lanzadores y app.
shutil.copy(APP / "Zandronum.sh", OUT / "Zandronum.sh")
shutil.copy(APP / "Zandronum LAN.sh", OUT / "Zandronum LAN.sh")
(OUT / "Zandronum.sh").chmod(0o755)
(OUT / "Zandronum LAN.sh").chmod(0o755)
lanapp = OUT / "zandronum" / "lanapp"
lanapp.mkdir()
shutil.copy(APP / "main.lua", lanapp / "main.lua")
shutil.copy(APP / "conf.lua", lanapp / "conf.lua")

README = """# Zandronum + Freedoom/FreeDM para PortMaster — v7-lan (app LAN)

**El nombre:** **Zandronum es el motor** y **Freedoom es el juego**
(Free + Doom, no «Freedom»): campaña gratuita estilo Doom más
**FreeDM**, su variante de mapas deathmatch. Porter: Smok.

La **v7-lan** añade la app que faltaba: una entrada **Zandronum
LAN** en Ports que abre una app LÖVE para configurar la partida con
el mando y lanzarla, sin scripts sueltos ni teclear IP. La edición
local v6.1 publicada no se toca: esta rama LAN va aparte hasta que
se confirme entre dos consolas.

## Instalación

- **Completo**: copia `zandronum-portmaster-v7-lan.zip` en
  `ports/autoinstall`, abre PortMaster y espera a que instale.
  Aparecen dos entradas: **Zandronum** (solo) y **Zandronum LAN**.
- **Parche** (encima de la v6.1 local o de la v6 LAN):
  descomprime `zandronum-parche-v7-lan.zip` encima de `ports/`.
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
"""
(OUT / "README.md").write_text(README)

info = {
    "attr": {
        "arch": ["aarch64"],
        "desc": "Zandronum (ARM fork) with Freedoom Phase 2 and FreeDM included, v7-lan edition: solo campaign and offline bots plus a LÖVE LAN app (Zandronum LAN entry) to create or join LAN games between handhelds with the gamepad: deathmatch or cooperative, map MAP01-MAP32, 0-7 bots, difficulty and frag/time limits, server discovery via UDP 15101 broadcast or saved IP. Software renderer at 640x480, twin-stick controls, MIDI music through the internal OPL synth. Freedoom is BSD and Zandronum code is free, so the full game is included, no BYOF. LAN between two handhelds pending hardware confirmation; ROCKNIX untested.",
        "genres": ["action", "fps"],
        "image": {},
        "inst": "Ready to run. Needs two analog sticks. Solo: Zandronum. LAN: same Wi-Fi, one handheld opens Zandronum LAN, Create game, the other opens Zandronum LAN, Join game and picks the discovered game (or connects to the saved IP). A confirm and open doors/use, LT jump, B back/pause, RT fire, X/Y next/previous weapon, R1 crouch, Select map. Please report LAN results with log.txt, lan-log.txt and server-log.txt from the zandronum folder.",
        "porter": ["Smok"],
        "reqs": ["analog_2"],
        "rtr": True,
        "runtime": None,
        "title": "Zandronum",
    },
    "items": ["Zandronum.sh", "Zandronum LAN.sh", "zandronum"],
    "items_opt": [],
    "name": "zandronum.zip",
    "version": 4,
}
(OUT / "port.json").write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n")

GAMEINFO = """<?xml version="1.0" encoding="utf-8"?>
<gameList>
  <game>
    <path>./Zandronum.sh</path>
    <name>Zandronum</name>
    <desc>Zandronum con Freedoom Phase 2 y FreeDM incluidos: campana Doom de 32 niveles en solitario y escaramuza contra bots sin conexion, con camara libre, salto y agacharse. Render software a 640x480 y controles twin-stick. Para partidas entre consolas usa la entrada Zandronum LAN. Juego completo incluido, sin BYOF.</desc>
    <releasedate>20261223T000000</releasedate>
    <developer>Zandronum team / Freedoom project</developer>
    <publisher>Zandronum team</publisher>
    <genre>Action FPS</genre>
    <image>./zandronum/cover.png</image>
  </game>
  <game>
    <path>./Zandronum LAN.sh</path>
    <name>Zandronum LAN</name>
    <desc>App para crear o unirse a partidas LAN de Zandronum entre consolas en la misma Wi-Fi: deathmatch FreeDM o cooperativo Freedoom2, mapa, bots y limites con el mando, descubrimiento automatico de partidas o conexion por IP guardada.</desc>
    <releasedate>20261223T000000</releasedate>
    <developer>Smok</developer>
    <publisher>Smok</publisher>
    <genre>Action FPS</genre>
    <image>./zandronum/cover.png</image>
  </game>
</gameList>
"""
(OUT / "gameinfo.xml").write_text(GAMEINFO)


def make_zip(path, entries):
    if path.exists():
        path.unlink()
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for arc, src in entries:
            if src is None:
                zf.writestr(arc, "")
            else:
                zf.write(src, arc)


full_entries = []
for path in sorted(OUT.rglob("*")):
    arc = path.relative_to(OUT).as_posix()
    full_entries.append((arc + "/" if path.is_dir() else arc,
                         None if path.is_dir() else path))
make_zip(ZIP, full_entries)

LEEME = """Parche Zandronum v7-lan: app LAN (encima de v6.1 local o v6 LAN)

Descomprime encima de ports/. Anade la entrada "Zandronum LAN"
(app LOVE para crear/unirse a partidas entre consolas con el
mando) y actualiza Zandronum.sh; el solo queda como estaba y la
musica OPL tambien suena en LAN.

Si venias de la v6 LAN, borra a mano de ports/ las entradas
viejas "Zandronum LAN Crear.sh" y "Zandronum LAN Unirse.sh":
un zip no puede borrar archivos y ya no hacen falta.
"""
patch_entries = [
    ("LEEME-PARCHE.txt", None),
    ("Zandronum.sh", OUT / "Zandronum.sh"),
    ("Zandronum LAN.sh", OUT / "Zandronum LAN.sh"),
    ("README.md", OUT / "README.md"),
    ("port.json", OUT / "port.json"),
    ("gameinfo.xml", OUT / "gameinfo.xml"),
    ("zandronum/lanapp/main.lua", lanapp / "main.lua"),
    ("zandronum/lanapp/conf.lua", lanapp / "conf.lua"),
]
if PATCH.exists():
    PATCH.unlink()
with zipfile.ZipFile(PATCH, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    zf.writestr("LEEME-PARCHE.txt", LEEME)
    for arc, src in patch_entries[1:]:
        zf.write(src, arc)

for path in (ZIP, PATCH):
    data = path.read_bytes()
    print(path.name, len(data), hashlib.md5(data).hexdigest())
    with zipfile.ZipFile(path) as zf:
        names = zf.namelist()
        print(" entries", len(names))
        assert not any("LAN Crear" in n or "LAN Unirse" in n for n in names), names
        assert "Zandronum LAN.sh" in names
        assert "zandronum/lanapp/main.lua" in names
        assert "snd_mididevice -3" in zf.read("Zandronum.sh").decode()
        assert json.loads(zf.read("port.json"))["version"] == 4
print("OK")
