-- Zandronum LAN (app LÖVE de Smok, v7-lan): configurar y lanzar
-- partidas LAN entre consolas sin teclear comandos.
--
-- La app NO juega: recoge la configuración con el mando, la escribe
-- en lan-result.txt (carpeta de guardado de LÖVE) y sale. El lanzador
-- "Zandronum LAN.sh" lee ese archivo y arranca Zandronum.sh en modo
-- host (servidor dedicado + cliente local) o join (cliente directo).
-- Los ajustes se guardan en lan-settings.txt y sobreviven entre
-- sesiones.
--
-- Descubrimiento: el servidor Zandronum anuncia la partida cada
-- segundo por broadcast UDP al puerto 15101 (sv_broadcast). El
-- paquete va codificado Huffman, así que no se parsea el contenido:
-- basta el remitente (IP y puerto del servidor) para listar la
-- partida y conectar a esa dirección. Si el descubrimiento no
-- llega (Wi-Fi de invitados, aislamiento de clientes...), queda la
-- conexión directa a una IP guardada y editable con el mando.
--
-- Controles: una sola fuente, botones crudos H700 probados en
-- consola (A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11) + cruceta
-- por hat/ejes, igual que Barajas. A confirma, B atrás, cruceta
-- arriba/abajo mueve, izquierda/derecha cambia valores,
-- Select+Start sale sin lanzar nada. Sin shaders.

local W, H = 640, 480

local MODES = {
  { id = "dm",   label = "DM - FreeDM" },
  { id = "coop", label = "Coop - Freedoom2" },
}
local BOTSKILL = { "Muy fácil", "Fácil", "Normal", "Difícil", "Pesadilla" } -- 0..4
local SKILL = { "Muy fácil", "Fácil", "Normal", "Difícil", "Pesadilla" }    -- 0..4
local FRAGS = { 0, 10, 20, 30, 50 }
local TIMES = { 0, 5, 10, 15, 30 }
local WADS = {
  { id = "freedm",    label = "FreeDM (DM)" },
  { id = "freedoom2", label = "Freedoom2 (coop)" },
}

local cfg = {
  mode = 1,        -- índice en MODES
  map = 1,         -- 1..32
  bots = 3,        -- 0..7
  botskill = 3,    -- índice 1..5 -> botskill 0..4
  skill = 3,       -- índice 1..5 -> skill 0..4 (coop)
  frags = 1,       -- índice en FRAGS
  time = 1,        -- índice en TIMES
  join_wad = 1,    -- índice en WADS
  join_ip = "192.168.1.100",
}

local screen = "menu"   -- menu | create | join | ipedit
local sel = 1
local discovered = {}   -- {ip=, port=, seen=}
local udp, udp_err = nil, nil
local clock = 0
local ip_octets = { 192, 168, 1, 100 }
local ip_sel = 1
local fonts = {}

-- Persistencia ---------------------------------------------------------------
local function saveSettings()
  local lines = {
    "mode=" .. MODES[cfg.mode].id,
    "map=" .. cfg.map,
    "bots=" .. cfg.bots,
    "botskill=" .. (cfg.botskill - 1),
    "skill=" .. (cfg.skill - 1),
    "fraglimit=" .. FRAGS[cfg.frags],
    "timelimit=" .. TIMES[cfg.time],
    "join_wad=" .. WADS[cfg.join_wad].id,
    "join_ip=" .. cfg.join_ip,
  }
  pcall(function() love.filesystem.write("lan-settings.txt", table.concat(lines, "\n") .. "\n") end)
end

local function loadSettings()
  local ok, data = pcall(function() return love.filesystem.read("lan-settings.txt") end)
  if not (ok and data) then return end
  local kv = {}
  for k, v in data:gmatch("([%w_]+)=([^\n\r]+)") do kv[k] = v end
  for i, m in ipairs(MODES) do if m.id == kv.mode then cfg.mode = i end end
  for i, w in ipairs(WADS) do if w.id == kv.join_wad then cfg.join_wad = i end end
  local function clampNum(v, lo, hi, def)
    local n = tonumber(v)
    if not n then return def end
    return math.max(lo, math.min(hi, math.floor(n)))
  end
  cfg.map = clampNum(kv.map, 1, 32, cfg.map)
  cfg.bots = clampNum(kv.bots, 0, 7, cfg.bots)
  cfg.botskill = clampNum(kv.botskill, 0, 4, cfg.botskill - 1) + 1
  cfg.skill = clampNum(kv.skill, 0, 4, cfg.skill - 1) + 1
  for i, f in ipairs(FRAGS) do if f == tonumber(kv.fraglimit) then cfg.frags = i end end
  for i, t in ipairs(TIMES) do if t == tonumber(kv.timelimit) then cfg.time = i end end
  if kv.join_ip and kv.join_ip:match("^%d+%.%d+%.%d+%.%d+$") then cfg.join_ip = kv.join_ip end
end

local function writeResult(action, extra)
  local lines = { "action=" .. action }
  if extra then for _, l in ipairs(extra) do lines[#lines + 1] = l end end
  pcall(function() love.filesystem.write("lan-result.txt", table.concat(lines, "\n") .. "\n") end)
  print("[zanlan] result action=" .. action)
end

local function launchHost()
  saveSettings()
  writeResult("host", {
    "mode=" .. MODES[cfg.mode].id,
    "map=" .. string.format("MAP%02d", cfg.map),
    "bots=" .. cfg.bots,
    "botskill=" .. (cfg.botskill - 1),
    "skill=" .. (cfg.skill - 1),
    "fraglimit=" .. FRAGS[cfg.frags],
    "timelimit=" .. TIMES[cfg.time],
  })
  love.event.quit(0)
end

local function launchJoin(ip, port)
  cfg.join_ip = ip
  saveSettings()
  writeResult("join", {
    "join_ip=" .. ip,
    "join_port=" .. (port or 10666),
    "join_wad=" .. WADS[cfg.join_wad].id,
  })
  love.event.quit(0)
end

local function quitNone()
  saveSettings()
  writeResult("none")
  love.event.quit(0)
end

-- Descubrimiento UDP 15101 ---------------------------------------------------
local function startDiscovery()
  if udp then return end
  local ok, socket = pcall(require, "socket")
  if not ok then udp_err = "sin LuaSocket"; print("[zanlan] discovery: " .. udp_err); return end
  local u = socket.udp()
  if not u then udp_err = "sin socket UDP"; return end
  pcall(function() u:setoption("reuseaddr", true) end)
  local bound, err = u:setsockname("*", 15101)
  if not bound then
    udp_err = tostring(err)
    print("[zanlan] discovery bind 15101 fallo: " .. udp_err)
    pcall(function() u:close() end)
    return
  end
  u:settimeout(0)
  udp = u
  print("[zanlan] discovery escuchando UDP 15101")
end

local function pollDiscovery()
  if not udp then return end
  for _ = 1, 16 do
    local data, ip, port = udp:receivefrom()
    if not data then break end
    -- Anuncio Zandronum: paquete Huffman de decenas de bytes desde el
    -- puerto del servidor (10666). Se acepta cualquier remitente con
    -- paquete no trivial; el puerto remitente es el de la partida.
    if ip and #data >= 16 then
      local found = nil
      for _, d in ipairs(discovered) do if d.ip == ip and d.port == port then found = d end end
      if found then
        found.seen = clock
      else
        discovered[#discovered + 1] = { ip = ip, port = port or 10666, seen = clock }
        -- Mantener el foco en la misma fila: la nueva partida se
        -- inserta encima de las filas fijas de Unirse.
        if screen == "join" then sel = sel + 1 end
        print("[zanlan] descubierta partida en " .. ip .. ":" .. tostring(port))
      end
    end
  end
  for i = #discovered, 1, -1 do
    if clock - discovered[i].seen > 8 then table.remove(discovered, i) end
  end
end

-- Entrada: botones crudos H700 (una sola fuente) + teclado para pruebas ------
local prevBtn = {}
local function poll()
  local now = { a = false, b = false, x = false, y = false, l1 = false, r1 = false,
                select = false, start = false,
                left = false, right = false, up = false, down = false }
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isDown(4) then now.a = true end       -- A físico
    if j:isDown(5) then now.b = true end       -- B físico
    if j:isDown(7) then now.x = true end       -- X físico
    if j:isDown(6) then now.y = true end       -- Y físico
    if j:isDown(8) then now.l1 = true end
    if j:isDown(9) then now.r1 = true end
    if j:isDown(10) then now.select = true end
    if j:isDown(11) then now.start = true end
    local hat = (j:getHatCount() >= 1 and j:getHat(1)) or "c"
    local lx = (j:getAxisCount() >= 1 and j:getAxis(1)) or 0
    local ly = (j:getAxisCount() >= 2 and j:getAxis(2)) or 0
    if hat == "l" or hat == "lu" or hat == "ld" or lx < -0.45 then now.left = true end
    if hat == "r" or hat == "ru" or hat == "rd" or lx > 0.45 then now.right = true end
    if hat == "u" or hat == "lu" or hat == "ru" or ly < -0.45 then now.up = true end
    if hat == "d" or hat == "ld" or hat == "rd" or ly > 0.45 then now.down = true end
  end
  local kb = love.keyboard.isDown
  if kb("return") or kb("z") then now.a = true end
  if kb("backspace") or kb("x") then now.b = true end
  if kb("left") then now.left = true end
  if kb("right") then now.right = true end
  if kb("up") then now.up = true end
  if kb("down") then now.down = true end
  if kb("escape") then now.select = true; now.start = true end
  local pressed = {}
  for k, v in pairs(now) do pressed[k] = v and not prevBtn[k] end
  prevBtn = now
  return pressed, now
end

-- Filas de cada pantalla -----------------------------------------------------
local function cycle(v, dir, lo, hi)
  v = v + dir
  if v < lo then v = hi end
  if v > hi then v = lo end
  return v
end

local function createRows()
  local rows = {
    { label = "Modo", value = MODES[cfg.mode].label,
      change = function(d) cfg.mode = cycle(cfg.mode, d, 1, #MODES) end },
    { label = "Mapa", value = string.format("MAP%02d", cfg.map),
      change = function(d) cfg.map = cycle(cfg.map, d, 1, 32) end },
    { label = "Bots", value = tostring(cfg.bots),
      change = function(d) cfg.bots = cycle(cfg.bots, d, 0, 7) end },
    { label = "Dificultad bots", value = BOTSKILL[cfg.botskill],
      change = function(d) cfg.botskill = cycle(cfg.botskill, d, 1, 5) end },
  }
  if MODES[cfg.mode].id == "coop" then
    rows[#rows + 1] = { label = "Dificultad juego", value = SKILL[cfg.skill],
      change = function(d) cfg.skill = cycle(cfg.skill, d, 1, 5) end }
  else
    rows[#rows + 1] = { label = "Límite de frags", value = FRAGS[cfg.frags] == 0 and "Sin límite" or tostring(FRAGS[cfg.frags]),
      change = function(d) cfg.frags = cycle(cfg.frags, d, 1, #FRAGS) end }
    rows[#rows + 1] = { label = "Límite de tiempo", value = TIMES[cfg.time] == 0 and "Sin límite" or (TIMES[cfg.time] .. " min"),
      change = function(d) cfg.time = cycle(cfg.time, d, 1, #TIMES) end }
  end
  rows[#rows + 1] = { label = "Crear y jugar", action = launchHost }
  rows[#rows + 1] = { label = "Volver", action = function() screen = "menu"; sel = 1 end }
  return rows
end

local function joinRows()
  local rows = {}
  for _, d in ipairs(discovered) do
    local ip, port = d.ip, d.port
    rows[#rows + 1] = { label = "Partida en " .. ip .. ":" .. port,
                        action = function() launchJoin(ip, port) end }
  end
  rows[#rows + 1] = { label = "Juego de la partida", value = WADS[cfg.join_wad].label,
    change = function(d) cfg.join_wad = cycle(cfg.join_wad, d, 1, #WADS) end }
  rows[#rows + 1] = { label = "IP guardada", value = cfg.join_ip,
    action = function()
      local a, b, c, e = cfg.join_ip:match("^(%d+)%.(%d+)%.(%d+)%.(%d+)$")
      ip_octets = { tonumber(a) or 192, tonumber(b) or 168, tonumber(c) or 1, tonumber(e) or 100 }
      ip_sel = 1; screen = "ipedit"
    end }
  rows[#rows + 1] = { label = "Conectar a la IP guardada",
                      action = function() launchJoin(cfg.join_ip, 10666) end }
  rows[#rows + 1] = { label = "Volver", action = function() screen = "menu"; sel = 2 end }
  return rows
end

local function menuRows()
  return {
    { label = "Crear partida", action = function() screen = "create"; sel = 1 end },
    { label = "Unirse a partida", action = function() screen = "join"; sel = 1; startDiscovery() end },
    { label = "Salir", action = quitNone },
  }
end

local function currentRows()
  if screen == "create" then return createRows() end
  if screen == "join" then return joinRows() end
  return menuRows()
end

-- LÖVE -----------------------------------------------------------------------
function love.load()
  fonts.title = love.graphics.newFont(34)
  fonts.mid = love.graphics.newFont(22)
  fonts.small = love.graphics.newFont(17)
  loadSettings()
  writeResult("none")  -- sin acción hasta que el usuario lance algo
  for _, j in ipairs(love.joystick.getJoysticks()) do
    print("[zanlan] joystick:", j:getName(), "buttons=" .. j:getButtonCount())
  end
  print("[zanlan] app lista, pantalla menu")
end

function love.update(dt)
  clock = clock + dt
  if screen == "join" then pollDiscovery() end
  local pressed, held = poll()

  if held.select and held.start then quitNone(); return end

  if screen == "ipedit" then
    if pressed.left then ip_sel = cycle(ip_sel, -1, 1, 4) end
    if pressed.right then ip_sel = cycle(ip_sel, 1, 1, 4) end
    if pressed.up then ip_octets[ip_sel] = cycle(ip_octets[ip_sel], 1, 0, 255) end
    if pressed.down then ip_octets[ip_sel] = cycle(ip_octets[ip_sel], -1, 0, 255) end
    if pressed.l1 then ip_octets[ip_sel] = cycle(ip_octets[ip_sel], -10, 0, 255) end
    if pressed.r1 then ip_octets[ip_sel] = cycle(ip_octets[ip_sel], 10, 0, 255) end
    if pressed.a then
      cfg.join_ip = table.concat(ip_octets, ".")
      saveSettings()
      screen = "join"; sel = #discovered + 2
      print("[zanlan] IP guardada " .. cfg.join_ip)
    end
    if pressed.b then screen = "join"; sel = #discovered + 2 end
    return
  end

  local rows = currentRows()
  if sel > #rows then sel = #rows end
  if pressed.up then sel = cycle(sel, -1, 1, #rows) end
  if pressed.down then sel = cycle(sel, 1, 1, #rows) end
  local row = rows[sel]
  if row and row.change then
    if pressed.left then row.change(-1); saveSettings() end
    if pressed.right then row.change(1); saveSettings() end
  end
  if pressed.a and row then
    if row.action then row.action()
    elseif row.change then row.change(1); saveSettings() end
  end
  if pressed.b then
    if screen == "menu" then quitNone()
    else screen = "menu"; sel = 1 end
  end
end

local function drawRows(rows, y0)
  for i, row in ipairs(rows) do
    local y = y0 + (i - 1) * 42
    if i == sel then
      love.graphics.setColor(0.75, 0.25, 0.15)
      love.graphics.rectangle("fill", 60, y - 4, W - 120, 38)
      love.graphics.setColor(1, 0.95, 0.85)
    else
      love.graphics.setColor(0.92, 0.88, 0.78)
    end
    love.graphics.setFont(fonts.mid)
    love.graphics.print(row.label, 84, y)
    if row.value then
      love.graphics.printf("< " .. row.value .. " >", 300, y, W - 384, "right")
    end
  end
end

function love.draw()
  love.graphics.clear(0.08, 0.07, 0.10)
  love.graphics.setColor(0.85, 0.30, 0.18)
  love.graphics.rectangle("fill", 0, 0, W, 74)
  love.graphics.setColor(1, 0.95, 0.85)
  love.graphics.setFont(fonts.title)
  love.graphics.printf("Zandronum LAN", 0, 16, W, "center")
  love.graphics.setFont(fonts.small)
  love.graphics.setColor(0.75, 0.72, 0.65)

  if screen == "menu" then
    love.graphics.printf("Partidas entre consolas en la misma Wi-Fi", 0, 92, W, "center")
    drawRows(menuRows(), 150)
    love.graphics.setFont(fonts.small)
    love.graphics.setColor(0.75, 0.72, 0.65)
    love.graphics.printf("A confirmar · B salir · Select+Start salir", 0, H - 44, W, "center")
  elseif screen == "create" then
    love.graphics.printf("Configura la partida y pulsa Crear y jugar", 0, 92, W, "center")
    drawRows(createRows(), 132)
    love.graphics.setFont(fonts.small)
    love.graphics.setColor(0.75, 0.72, 0.65)
    love.graphics.printf("Arriba/abajo elige · izquierda/derecha cambia · A ok · B atrás", 0, H - 44, W, "center")
  elseif screen == "join" then
    if #discovered > 0 then
      love.graphics.printf("Partidas encontradas en tu Wi-Fi:", 0, 92, W, "center")
    elseif udp then
      love.graphics.printf("Buscando partidas en tu Wi-Fi... (la otra consola debe crear primero)", 0, 92, W, "center")
    else
      love.graphics.printf("Sin descubrimiento UDP (" .. tostring(udp_err) .. "): usa la IP guardada", 0, 92, W, "center")
    end
    drawRows(joinRows(), 132)
    love.graphics.setFont(fonts.small)
    love.graphics.setColor(0.75, 0.72, 0.65)
    love.graphics.printf("El juego debe coincidir con el de quien crea · A confirma · B atrás", 0, H - 44, W, "center")
  elseif screen == "ipedit" then
    love.graphics.printf("IP de la consola que crea la partida", 0, 110, W, "center")
    love.graphics.setFont(fonts.title)
    local parts = {}
    for i = 1, 4 do parts[i] = tostring(ip_octets[i]) end
    local text = table.concat(parts, ".")
    local tw = fonts.title:getWidth(text)
    local x = (W - tw) / 2
    for i = 1, 4 do
      local p = parts[i]
      if i == ip_sel then
        love.graphics.setColor(0.75, 0.25, 0.15)
        love.graphics.rectangle("fill", x - 4, 196, fonts.title:getWidth(p) + 8, 48)
        love.graphics.setColor(1, 0.95, 0.85)
      else
        love.graphics.setColor(0.92, 0.88, 0.78)
      end
      love.graphics.print(p, x, 200)
      x = x + fonts.title:getWidth(p)
      if i < 4 then
        love.graphics.setColor(0.92, 0.88, 0.78)
        love.graphics.print(".", x, 200)
        x = x + fonts.title:getWidth(".")
      end
    end
    love.graphics.setFont(fonts.small)
    love.graphics.setColor(0.75, 0.72, 0.65)
    love.graphics.printf("Izquierda/derecha octeto · arriba/abajo +-1 · L1/R1 +-10", 0, 290, W, "center")
    love.graphics.printf("A guardar · B cancelar", 0, 320, W, "center")
  end
end

-- API para el harness de regresión en Oracle (no se usa en consola).
ZANLAN_API = {
  screen = function() return screen end,
  sel = function() return sel end,
  cfg = function() return cfg end,
  discovered = function() return discovered end,
  udpOk = function() return udp ~= nil end,
  result = function() return love.filesystem.read("lan-result.txt") end,
}
