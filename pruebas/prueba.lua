-- Corre el modo dev entero con un juego simulado (ver correr.py).
local archivos, eventos, textos = {}, {}, {}
io = { open = function(n)
    local f = { s = "" }; archivos[n] = f
    function f:seek() return #self.s end
    function f:write(...) self.s = self.s .. table.concat({ ... }) end
    function f:flush() end
    function f:close() self.cerrado = true end
    return f
end }
registerForEvent = function(n, f) eventos[n] = f end
local teclas = {}
registerHotkey = function(id, _, f) teclas[id] = f end
print = function(s) textos[#textos + 1] = s end

local ventanas, pulsar = 0, false
local vista, municion, conArma = { 0, 0 }, 30, true
local function vector()
    local a, r = math.rad(vista[1]), math.rad(vista[2])
    return { x = math.cos(a) * math.sin(r), y = math.cos(a) * math.cos(r), z = math.sin(a) }
end
local nada = function() return {} end
local opciones = { ladeo = 3.5, empuje = 1.7, balasRectas = true, fuerza = 100, desvio = 50, reticula = 100, crece = 100, cansancio = 60, nombre = "Edgerunner", Cargar = function() end }
local preset = 1
local medido = { retomadas = 0, motivo = 0, reescritoEstado = 4, reescritoAviso = 0, posturaAhora = 1.3, ladeoAhora = 3,
    empujeAhora = 1, fuerzaAhora = 1.5, calorAhora = 0.5, balas = 0, metaArriba = 0, metaIzquierda = 0, resto = 0 }
local dadas, devueltas = {}, 0
medido.Armero = function() return { Dar = function(_, _, id) dadas[#dadas + 1] = id; return "Lista" end,
    Prestadas = function() return #dadas end, Devolver = function() devueltas = devueltas + 1 end } end
local boton, escrito
local script = { dev = medido,
    perfil = { nombre = "Fusil", ciclo = 0.133, subida = 0.05, vuelta = 0.14,
        ayuda = { patada = 0.81, camara = 0.905, trepa = 0.925, vuelta = 0.9, mueve = 0.33 } }, opciones = opciones, valores = opciones,
    ProbarPreset = function(_, n) preset = n end, ProbarBarras = function() end }
local fingido, hackeos
local cromo = { fingir = false, Lista = function() return "StrongArms CatPaws" end,
    Fingir = function(s, p) s.fingir = true; fingido = p end, Hackear = function() hackeos = (hackeos or 0) + 1 end }
local conCromo = false
local mover
gamedataStatType = setmetatable({}, { __index = function(_, k) return k end })
gamedataStatPoolType = { Stamina = "Stamina" }
TDBID = { ToStringDEBUG = function() return "Items.Preset_Ajax_Default" end }
local arma = {
    GetEntityID = function() return { hash = 7 } end,
    GetItemID = function() return { id = 1 } end,
    GetSharedData = function() return { GetUint = function() return municion end } end,
}
ScriptedPuppet = { GetActiveWeapon = function() return conArma and arma or nil end }
Game = {
    GetPlayer = function() return { GetEntityID = nada } end,
    GetCameraSystem = function() return { GetActiveCameraForward = vector,
        GetActiveCameraRight = function() return { z = math.sin(math.rad(3)) } end,
        GetActiveCameraUp = function() return { z = math.cos(math.rad(3)) } end,
        GetActiveCameraFOV = function() return 59 end } end,
    GetScriptableSystemsContainer = function() return { Get = function(_, n)
        return n == "BlackRecoilNC.Ajustes" and script or n == "BlackRecoilNC.Cromo.Cromo" and conCromo and cromo or nil end } end,
    GetStatsSystem = function() return { GetStatValue = function(_, _, s) return s == "RecoilAngle" and 360 or 1 end } end,
    GetStatPoolsSystem = function() return { GetStatPoolValue = function() return 80 end } end,
    GetAllBlackboardDefs = function() return { Weapon = {}, PlayerStateMachine = {} } end,
    GetBlackboardSystem = function() return { GetLocalInstanced = function() return { GetInt = function() return 6 end } end } end,
}
ImGuiWindowFlags = { AlwaysAutoResize = 0 }
ImGui = setmetatable({
    Begin = function() ventanas = ventanas + 1; return true end,
    Checkbox = function(_, v) if pulsar then pulsar = false; return not v end return v end,
    SliderFloat = function(n, v) if mover and n:find("Ladeo") then return mover, true end return v, false end,
    Button = function(n) return boton ~= nil and n:find(boton) ~= nil end, InputText = function(_, v) return escrito or v end, GetCursorScreenPos = function() return 0, 0 end,
}, { __index = function() return function() return 1 end end })

local medir = CARGAR_MEDIR()
require = function() return medir end
CARGAR_INIT()

local DT, TIRO = 1 / 60, 8        -- 8 cuadros = 0.133 s, la cadencia del Ajax
local function cuadro() eventos.onUpdate(DT); eventos.onDraw() end

-- Apagado: ni lee el juego, ni crea archivos, ni dibuja; con la consola abierta, solo el interruptor
local juego = Game
Game = nil
for _ = 1, 30 do cuadro() end
assert(ventanas == 0 and next(archivos) == nil and #textos == 0, "apagado hizo algo")
eventos.onOverlayOpen(); cuadro()
assert(ventanas == 1 and next(archivos) == nil, "la consola no muestra el interruptor")
Game = juego
pulsar = true; cuadro(); eventos.onOverlayClose()
assert(archivos["disparos.csv"], "el interruptor no prende el modo dev")

-- Una ráfaga: cada bala mueve la vista 0.8 grados hacia una dirección conocida.
-- `retraso`: cuadros que tarda el golpe en empezar desde que baja la munición (en el juego, 1).
local function probar(arriba, rumbo, retraso)
    local nombre = "arriba " .. arriba .. ", rumbo " .. rumbo .. ", retraso " .. retraso
    conArma = false; cuadro(); conArma = true
    vista, municion = { arriba, rumbo }, 30
    for _ = 1, 70 do cuadro() end
    local antes = #archivos["disparos.csv"].s
    for k = 0, 7 do
        local a, p0, r0 = math.rad(k * 45), vista[1], vista[2]
        for c = 1, TIRO do
            local parte = math.max(0, math.min(1, (c - 1 - retraso) / 3)) * 0.8   -- sube en 0.05 s
            vista[1] = p0 + math.cos(a) * parte
            vista[2] = r0 + math.sin(a) * parte / math.cos(math.rad(p0))
            if c == 1 then municion = municion - 1 end
            cuadro()
        end
    end
    for _ = 1, 20 do cuadro() end
    local n = 0
    for linea in archivos["disparos.csv"].s:sub(antes + 1):gmatch("[^\n]+") do
        local c = {}
        for v in (linea .. ","):gmatch("([^,]*),") do c[#c + 1] = v end
        assert(#c == 22, nombre .. ": columnas " .. #c)
        local error = math.abs((tonumber(c[7]) - n * 45 + 180) % 360 - 180)
        assert(error < 3, nombre .. ": bala " .. n .. " salio " .. c[7])
        assert(math.abs(tonumber(c[9]) - 0.8) < 0.03, nombre .. ": fuerza " .. c[9])
        assert(c[4] == "ads" and c[13] == "360.0000")
        n = n + 1
    end
    assert(n == 8, nombre .. ": conto " .. n .. " balas")
end
probar(0, 0, 0); probar(0, 0, 1); probar(-25, 90, 1); probar(30, 179.9, 1); probar(5, -179.9, 0)

-- La cámara se guarda con lo que se ve y lo que pide el script, y el control cambia solo lo suyo
assert(archivos["camara.csv"].s:find("3.0000,59.0000,3.0000,1.0000,3.5000,1.7000", 1, true), "camara.csv mal")
mover = 6; cuadro(); mover = nil
assert(opciones.ladeo == 6 and opciones.empuje == 1.7 and opciones.balasRectas == true, "el control de ladeo no funciona")
assert(preset == 3, "mover una barra no pasa a Tu build")

-- Cada botón pide su arma, la caja de texto la suya, y todo se puede devolver
for nombre, id in pairs({ ["^Carnage$"] = "Items.Preset_Carnage_Default", ["^Rasetsu$"] = "Items.Preset_Tech_Sniper_Rifle_Default",
                          ["^Dar$"] = "Items.Preset_Carnage_Mox", ["^Malorian$"] = "Items.Preset_Silverhand_3516" }) do
    boton = nombre; cuadro(); boton = nil
    assert(dadas[#dadas] == id, nombre .. " dio " .. tostring(dadas[#dadas]))
end
for _, texto in ipairs({ " Preset_Silverhand_3516 ", "Items.Preset_Silverhand_3516" }) do   -- con o sin "Items."
    escrito = texto; boton = "^Dar$"; cuadro(); boton = nil
    assert(dadas[#dadas] == "Items.Preset_Silverhand_3516", dadas[#dadas])
end
escrito = nil
assert(#dadas == 6, "se dieron de mas: " .. #dadas)
boton = "^Devolver"; cuadro(); boton = nil
assert(devueltas == 1, "no devuelve")

-- Sin el mod opcional no hay nada del cromo; con él, cada botón finge su pieza y cada bala dice la ayuda
boton = "^Gorila$"; cuadro(); boton = nil
assert(not fingido and not archivos["cromo.csv"].s:find("StrongArms"), "cromo sin el mod opcional")
conCromo = true
for nombre, familia in pairs({ ["^Gorila$"] = "StrongArms", ["^Titanio$"] = "TitaniumInfusedBones", ["^Salto_cargado$"] = "ReinforcedMuscles" }) do
    boton = nombre; cuadro(); boton = nil
    assert(fingido == familia, nombre .. " fingio " .. tostring(fingido))
end
boton = "^Que me hackeen"; cuadro(); boton = nil
assert(hackeos == 1 and cromo.fingir, "no hackea")
boton = "^Volver a mi cromo$"; cuadro(); boton = nil
assert(cromo.fingir == false, "no vuelve al cromo de V")
municion = municion - 1; for _ = 1, 90 do cuadro() end
assert(archivos["cromo.csv"].s:find("ads,0.8100,0.9050,0.9250,0.9000,0.3300,StrongArms CatPaws\n", 1, true), "cromo.csv mal")
conCromo = false

-- Cada arma retomada se anota una vez, con su motivo
medido.retomadas, medido.motivo = 1, 2; cuadro(); cuadro()
local _, veces = archivos["retomar.csv"].s:gsub("Items.Preset_Ajax_Default,1,2", "")
assert(veces == 1, "retomar.csv mal: " .. veces)

-- Cada golpe se anota una vez, con su meta
medido.balas, medido.metaArriba, medido.metaIzquierda, medido.resto = 1, 0.7, -0.2, 0.6; cuadro(); cuadro()
_, veces = archivos["golpe.csv"].s:gsub(",1,0.7000,%-0.2000,0.6000\n", "")
assert(veces == 1, "golpe.csv mal: " .. veces)

local _, lineas = archivos["dispersion.csv"].s:gsub("\n", "")
assert(lineas == 42, "dispersion.csv: " .. lineas .. " lineas")

assert(archivos["fuerza.csv"].s:find("80.0000,1.0000,1.5000,0.5000,100.0000,50.0000", 1, true), "fuerza.csv mal")

-- Recargar no cuenta como disparo, y sin arma no falla
local antes = #archivos["disparos.csv"].s
municion = 30; for _ = 1, 30 do cuadro() end
conArma = false; for _ = 1, 30 do cuadro() end
assert(#archivos["disparos.csv"].s == antes, "la recarga conto como disparo")
assert(#textos == 0, "avisos inesperados: " .. table.concat(textos, " | "))

-- Apagar cierra los archivos y vuelve a no hacer nada; prender otra vez sigue funcionando
teclas.brnc_dev()
assert(archivos["disparos.csv"].cerrado and archivos["muestras.csv"].cerrado, "no cerro los archivos")
Game, ventanas = nil, 0
for _ = 1, 10 do cuadro() end
assert(ventanas == 0 and #textos == 0, "apagado hizo algo")
Game = juego
teclas.brnc_dev(); probar(0, 0, 0)
eventos.onShutdown()
assert(archivos["arma.csv"].s:find("Fusil,ads,1.3000,0.1330,0.0500,0.1400,1.0000,Edgerunner,100.0000,60.0000", 1, true), "arma.csv mal")
assert(archivos["ladeo.csv"].s:find("3.0000,3.0000,0,4,0", 1, true), "ladeo.csv mal")

-- La casilla del menu: prende y apaga al cambiar, y no pelea con la tecla mientras no cambie
local function prendido() return not archivos["disparos.csv"].cerrado end
local function esperar() for _ = 1, 40 do cuadro() end end
opciones.modoDev = false; esperar(); assert(not prendido(), "la casilla apagada prendio")
opciones.modoDev = true; esperar(); assert(prendido(), "la casilla no prende")
teclas.brnc_dev(); esperar(); assert(not prendido(), "la casilla no deja apagar con la tecla")
opciones.modoDev = false; esperar(); opciones.modoDev = true; esperar(); assert(prendido(), "la casilla no vuelve a prender")
opciones.modoDev = false; esperar(); assert(not prendido() and #textos == 0, "la casilla no apaga")
return "bien: 48 balas, 5 posturas de camara, recarga, sin arma, prender y apagar, casilla del menu"
