-- Black Recoil - Night City. Copyright (C) 2026 AXC000001
-- SPDX-License-Identifier: GPL-3.0-only

-- Black Recoil Night City - modo dev: mide cada disparo y deja ajustar ladeo y empuje en vivo.
-- Se prende con la casilla "Modo dev" del menú (MCM / Mod Settings), en la ventana del mod (con la consola
-- de CET abierta) o con su tecla. Apagado solo mira esa casilla, y no crea archivos ni dibuja.
--
-- Prendido escribe en esta carpeta (con MO2, en overwrite):
--   disparos.csv  una línea por bala: dirección, fuerza y stats finales del arma
--   muestras.csv  la vista en cada cuadro mientras se dispara y 1 s después
--   dispersion.csv  cuánto se puede abrir cada bala según los stats finales
--   fuerza.csv    por cada bala, patada del juego y por cuánto la multiplica el mod
--   arma.csv      por cada bala, categoría que el mod le dio al arma, postura y tiempos
--   ladeo.csv     ladeo visto y pedido, y qué repaso encontró la cámara reescrita por otro mod
--   golpe.csv     por cada bala, a dónde debía llegar la mira y cuánto del golpe anterior se descontó
--   retomar.csv   cada vez que el juego soltó el arma en la mano y el mod la retomó, y por qué
--   cromo.csv     por cada bala, el cromo que cuenta y su ayuda, si está el mod opcional
--   camara.csv    en esos cuadros, ladeo y FOV que se ven y los que pide el mod
local Medidor = require("medir")

local STATS = { "RecoilDir", "RecoilAngle", "RecoilKickMin", "RecoilKickMax",
                "RecoilTime", "RecoilHoldDuration", "RecoilRecoveryTime",
                "LinearDirectionUpdateMin", "LinearDirectionUpdateMax", "RecoilDelay",
                "RecoilUseDifferentStatsInADS" }
-- La dispersión va en su propio archivo para no cambiar las columnas de disparos.csv
local DISPERSION = { "SpreadDefaultX", "SpreadAdsDefaultX", "SpreadMaxX", "SpreadAdsMaxX",
                     "SpreadFastSpeedMaxAdd", "SpreadAdsFastSpeedMaxAdd" }
local COLA = 1.0         -- segundos de muestras tras la última bala
local PUNTOS = 60        -- balas que se ven en el dibujo
local APUNTANDO = 6      -- gamePSMUpperBodyStates.Aim

local t, sesion = 0, ""
local dev, consola, dibujo = false, false, true
local archivos = {}
local retomadas, golpes
local armaId, municion, armaNombre, stats
local ultimoDisparo, ultimoVolcado, ultimaLectura = -99, 0, -99
local balas, cuenta, total = {}, {}, 0
local aviso

local function reiniciar()
    balas, cuenta, total = {}, {}, 0
    for i = 1, 8 do cuenta[i] = 0 end
end
reiniciar()

local function num(v) return v and string.format("%.4f", v) or "" end

-- Un archivo por tema. Sus columnas no se cambian: los CSV crecen de una sesión a otra
local CABECERAS = {
    disparos = "sesion,t,arma,modo,stamina,municion,dir,sector,fuerza,derecha,arriba," .. table.concat(STATS, ","),
    muestras = "sesion,t,arriba,rumbo,municion",
    dispersion = "sesion,t,modo,municion," .. table.concat(DISPERSION, ","),
    fuerza = "sesion,t,modo,municion,stamina,kickmax,fuerza_mod,calor,ajuste_fuerza,ajuste_desvio",
    arma = "sesion,t,arma,categoria,modo,postura,ciclo,subida,vuelta,ads_aparte,preset,crece,cansancio",
    golpe = "sesion,t,bala,meta_arriba,meta_izquierda,resto",
    ladeo = "sesion,t,ladeo,ladeo_pedido,reescrito_consola,reescrito_estado,reescrito_aviso",
    retomar = "sesion,t,arma,retomadas,motivo",
    cromo = "sesion,t,arma,modo,patada,camara,trepa,vuelta,mueve,piezas",
    camara = "sesion,t,ladeo,fov,ladeo_pedido,empuje_pedido,ajuste_ladeo,ajuste_empuje,municion",
}

local function abrirTodos()
    for nombre, cabecera in pairs(CABECERAS) do
        local f = io.open(nombre .. ".csv", "a")
        if f then
            if f:seek("end") == 0 then f:write(cabecera, "\n") end
            archivos[nombre] = f
        else
            aviso = "No pude abrir " .. nombre .. ".csv"
        end
    end
end

local function escribir(nombre, fila)
    local f = archivos[nombre]
    if f then f:write(table.concat(fila, ","), "\n") end
end

local function conStats(fila, lista, valores)
    for _, s in ipairs(lista) do fila[#fila + 1] = num(valores[s]) end
    return fila
end

local medidor = Medidor.nuevo(function(d)
    if d.sector then
        cuenta[d.sector] = cuenta[d.sector] + 1
        total = total + 1
        balas[#balas + 1] = d
        if #balas > PUNTOS then table.remove(balas, 1) end
    end
    local modo = d.apuntando and "ads" or "cadera"
    escribir("disparos", conStats({ sesion, num(d.t), d.arma, modo, num(d.stamina), d.municion, num(d.dir),
        d.sector and Medidor.NOMBRES[d.sector] or "nada", num(d.fuerza), num(d.der), num(d.arr) }, STATS, d.stats))
    escribir("fuerza", { sesion, num(d.t), modo, d.municion, num(d.stamina), num(d.stats.RecoilKickMax),
        num(d.fuerzaMod), num(d.calor), num(d.opFuerza), num(d.opDesvio) })
    if d.categoria then
        escribir("arma", { sesion, num(d.t), d.arma, d.categoria, modo, num(d.postura), num(d.ciclo), num(d.subida),
            num(d.vuelta), num(d.stats.RecoilUseDifferentStatsInADS), d.preset, num(d.opCrece), num(d.opCansancio) })
    end
    if d.piezas then
        local y = d.ayuda
        escribir("cromo", { sesion, num(d.t), d.arma, modo, num(y.patada), num(y.camara), num(y.trepa), num(y.vuelta),
            num(y.mueve), d.piezas })
    end
    escribir("dispersion", conStats({ sesion, num(d.t), modo, d.municion }, DISPERSION, d.stats))
end)

local function leerStats(arma)
    local r, sistema, id = {}, Game.GetStatsSystem(), arma:GetEntityID()
    for _, s in ipairs(STATS) do r[s] = sistema:GetStatValue(id, gamedataStatType[s]) end
    for _, s in ipairs(DISPERSION) do r[s] = sistema:GetStatValue(id, gamedataStatType[s]) end
    return r
end

local function estaApuntando(jugador)
    local defs = Game.GetAllBlackboardDefs()
    local bb = Game.GetBlackboardSystem():GetLocalInstanced(jugador:GetEntityID(), defs.PlayerStateMachine)
    return bb ~= nil and bb:GetInt(defs.PlayerStateMachine.UpperBody) == APUNTANDO
end

-- El centro del mod (ajustes.reds); en su campo dev está lo que se mide (dev.reds)
local function ajustes()
    return Game.GetScriptableSystemsContainer():Get("BlackRecoilNC.Ajustes")
end

-- El mod opcional (carpeta cromo); nil si no está instalado
local function cromo()
    return Game.GetScriptableSystemsContainer():Get("BlackRecoilNC.Cromo.Cromo")
end

local function soltarArma()
    if armaId then medidor:olvidar() end
    armaId, municion, stats = nil, nil, nil
end

local function paso()
    local jugador = Game.GetPlayer()
    local arma = jugador and ScriptedPuppet.GetActiveWeapon(jugador)
    if not arma then soltarArma(); return end

    local a = ajustes()
    local m = a and a.dev
    if m and m.retomadas ~= retomadas then
        if retomadas then
            escribir("retomar", { sesion, num(t), TDBID.ToStringDEBUG(arma:GetItemID().id), m.retomadas, m.motivo })
        end
        retomadas = m.retomadas
    end
    if m and m.balas ~= golpes then
        if golpes then
            escribir("golpe", { sesion, num(t), m.balas, num(m.metaArriba), num(m.metaIzquierda), num(m.resto) })
        end
        golpes = m.balas
    end

    local v = Game.GetCameraSystem():GetActiveCameraForward()
    local arriba, rumbo = Medidor.aGrados(v.x, v.y, v.z)
    local ahora = arma:GetSharedData():GetUint(Game.GetAllBlackboardDefs().Weapon.MagazineAmmoCount)
    local id = tostring(arma:GetEntityID().hash)

    if id ~= armaId then
        soltarArma()
        armaId, municion = id, ahora
        armaNombre = TDBID.ToStringDEBUG(arma:GetItemID().id)
        ultimaLectura = -99
    end

    if ahora < municion then medidor:cerrar() end   -- que esta bala no cuente en la anterior
    medidor:cuadro(t, arriba, rumbo)
    if ahora < municion then
        stats = leerStats(arma)
        local p, c = a and a.perfil, cromo()
        medidor:disparo(t, {
            ayuda = p and p.ayuda, piezas = p and c and c:Lista(),
            categoria = p and p.nombre, postura = m and m.posturaAhora,
            ciclo = p and p.ciclo, subida = p and p.subida, vuelta = p and p.vuelta,
            fuerzaMod = m and m.fuerzaAhora, calor = m and m.calorAhora,
            opFuerza = a and a.valores.fuerza, opDesvio = a and a.valores.desvio,
            preset = a and a.valores.nombre, opCrece = a and a.valores.crece, opCansancio = a and a.valores.cansancio,
            arma = armaNombre, stats = stats, municion = ahora, apuntando = estaApuntando(jugador),
            stamina = Game.GetStatPoolsSystem():GetStatPoolValue(jugador:GetEntityID(),
                gamedataStatPoolType.Stamina, true),
        })
        ultimoDisparo = t
    end
    municion = ahora

    if t - ultimoDisparo <= COLA then
        escribir("muestras", { sesion, num(t), num(arriba), num(rumbo), ahora })
        if m then
            local camara = Game.GetCameraSystem()
            local ladeo = Medidor.aLadeo(camara:GetActiveCameraRight().z, camara:GetActiveCameraUp().z)
            escribir("camara", { sesion, num(t), num(ladeo), num(camara:GetActiveCameraFOV()), num(m.ladeoAhora),
                num(m.empujeAhora), num(a.valores.ladeo), num(a.valores.empuje), ahora })
            escribir("ladeo", { sesion, num(t), num(ladeo), num(m.ladeoAhora), 0, m.reescritoEstado, m.reescritoAviso })
        end
    end
    if t - ultimaLectura > 0.5 then
        stats, ultimaLectura = leerStats(arma), t
    end
end

local function apagar()
    if not dev then return end
    soltarArma()
    for _, f in pairs(archivos) do f:close() end
    archivos, dev, retomadas, golpes = {}, false, nil, nil
end

local function prender()
    if dev then return end
    dev, aviso, dibujo = true, nil, true
    ultimoDisparo, ultimoVolcado, ultimaLectura = -99, t, -99
    sesion = os.date("%Y-%m-%d_%H-%M-%S")
    reiniciar()
    abrirTodos()
end

registerForEvent("onOverlayOpen", function() consola = true end)
registerForEvent("onOverlayClose", function() consola = false end)

-- La casilla del menú manda cuando cambia (y al cargar, si quedó prendida). Entre cambios, la ventana y la
-- tecla pueden prender o apagar sin tocar lo guardado.
local casilla, espera = false, 0
local function mirarCasilla(dt)
    espera = espera - dt
    if espera > 0 then return end
    espera = 0.5
    local bien, v = pcall(function() local a = ajustes(); return a and a.opciones.modoDev end)
    if not bien or type(v) ~= "boolean" or v == casilla then return end
    casilla = v
    if v then prender() else apagar() end
end

registerForEvent("onUpdate", function(dt)
    mirarCasilla(dt)
    if not dev then return end
    t = t + dt
    local bien, fallo = pcall(paso)
    if not bien and aviso ~= tostring(fallo) then
        aviso = tostring(fallo)           -- una vez por fallo distinto, no en cada cuadro
        print("[Black Recoil] " .. aviso)
    end
    if t - ultimoVolcado > 2 then
        ultimoVolcado = t
        for _, f in pairs(archivos) do f:flush() end
    end
end)

registerForEvent("onShutdown", apagar)

registerHotkey("brnc_dev", "Prender o apagar el modo dev", function() if dev then apagar() else prender() end end)
registerHotkey("brnc_reiniciar", "Modo dev: poner la cuenta a cero", reiniciar)

-- Diana: cada punto es una bala, la más nueva en amarillo
local function dibujar()
    local lado = 220
    local x, y = ImGui.GetCursorScreenPos()
    local lista = ImGui.GetWindowDrawList()
    local cx, cy, r = x + lado / 2, y + lado / 2, lado / 2 - 6
    local gris = ImGui.GetColorU32(0.5, 0.5, 0.5, 0.6)
    ImGui.ImDrawListAddCircle(lista, cx, cy, r, gris, 48)
    ImGui.ImDrawListAddLine(lista, cx - r, cy, cx + r, cy, gris, 1)
    ImGui.ImDrawListAddLine(lista, cx, cy - r, cx, cy + r, gris, 1)
    local tope = 0.5
    for _, d in ipairs(balas) do tope = math.max(tope, d.fuerza) end
    for i, d in ipairs(balas) do
        local color = i == #balas and ImGui.GetColorU32(1, 0.9, 0, 1) or ImGui.GetColorU32(0.3, 0.8, 1, 0.6)
        ImGui.ImDrawListAddCircleFilled(lista, cx + d.der / tope * r, cy - d.arr / tope * r,
            i == #balas and 5 or 3, color, 12)
    end
    ImGui.Dummy(lado, lado)
    ImGui.Text(string.format("Borde = %.2f grados", tope))
end

local BARRAS = {
    { "fuerza", "Fuerza del culatazo (%)", 25, 300, "%.0f" }, { "crece", "Crece al sostener (%)", 0, 200, "%.0f" },
    { "cansancio", "Efecto del cansancio (%)", 0, 150, "%.0f" }, { "desvio", "Desvio en rafaga (%)", 0, 100, "%.0f" },
    { "ladeo", "Ladeo (grados)", 0, 10, "%.1f" }, { "empuje", "Empuje de FOV (%)", 0, 8, "%.1f" },
}

local function controles()
    -- Solo para probar en vivo: lo que se guarda es lo del menú Mod Settings
    local a = ajustes()
    if not a then ImGui.Text("El script no cargo"); return end
    a.valores:Cargar(a.opciones)   -- con el juego en pausa el script no corre y se vería el preset anterior
    ImGui.Text("Preset: " .. tostring(a.valores.nombre))
    for i, nombre in ipairs({ "Veterano", "Edgerunner", "Novato", "Tu build", "Apagado" }) do
        if i > 1 then ImGui.SameLine() end
        if ImGui.Button(nombre) then a:ProbarPreset(i - 1) end
    end
    for _, b in ipairs(BARRAS) do
        local v, toco = ImGui.SliderFloat(b[2], a.valores[b[1]], b[3], b[4], b[5])
        if toco then a:ProbarBarras(); a.opciones[b[1]] = v; a:ProbarPreset(3) end
    end
    local o = a.opciones
    local v, toco = ImGui.SliderFloat("Apertura de la reticula (%)", o.reticula, 0, 300, "%.0f")
    if toco then o.reticula = v end
    v, toco = ImGui.Checkbox("Balas rectas (desde la siguiente bala)", o.balasRectas)
    if toco then o.balasRectas = v end
end

-- Nombre del juego; si su ficha no es Preset_<nombre>_Default, va después del igual
local ARMAS = {
    { "Pistolas", "Unity Liberty Lexington Nue Omaha Kenshin Grit Ticon Yukimura Chao Kappa Malorian=Silverhand_3516 Slaughtomatic=Base_Slaughtomatic" },
    { "Revolveres", "Overture Nova Metel Burya Quasar" },
    { "Escopetas", "Carnage Tactician Igla Testera Pozhar Crusher Satara Palica Zhuo" },
    { "Francotiradores", "Grad Nekomata Osprey Ashura Rasetsu=Tech_Sniper_Rifle_Default" },
    { "Fusiles de precision", "Sor22 Kolac Achilles" },
    { "Fusiles", "Ajax Copperhead Masamune Umbra Kyubi Sidewinder Hercules" },
    { "Subfusiles", "Guillotine Saratoga Pulsar Warden Borg4a Senkoh Dian Shingen" },
    { "Ametralladoras", "Defender MA70" },
}
local otra, dicho = "Items.Preset_Carnage_Mox", nil

-- Con o sin el "Items." del principio
local function darArma(id)
    id = "Items." .. id:gsub("%s", ""):gsub("^Items%.", "")
    dicho = ajustes().dev:Armero():Dar(Game.GetPlayer(), id)
end

-- Las prestadas se guardan si se guarda la partida: por eso el botón de devolver
local function armero()
    if not ImGui.CollapsingHeader("Probar un arma") then return end
    for _, grupo in ipairs(ARMAS) do
        ImGui.Text(grupo[1])
        local n = 0
        for pieza in grupo[2]:gmatch("%S+") do
            local nombre, ficha = pieza:match("^([^=]+)=?(.*)$")
            if n % 6 > 0 then ImGui.SameLine() end
            n = n + 1
            if ImGui.Button(nombre) then darArma("Items.Preset_" .. (ficha ~= "" and ficha or nombre .. "_Default")) end
        end
    end
    otra = ImGui.InputText("Otra", otra, 100)
    ImGui.SameLine()
    if ImGui.Button("Dar") then darArma(otra) end
    local prestadas = ajustes().dev:Armero():Prestadas()
    if prestadas > 0 and ImGui.Button("Devolver las prestadas (" .. prestadas .. ")") then
        ajustes().dev:Armero():Devolver()
        dicho = "Devueltas"
    end
    if dicho then ImGui.Text(dicho) end
end

-- Fingir no toca el cromo de V: el mod lo cuenta como puesto hasta volver al real o recargar la partida
local CROMO = {
    { "Brazos", "Gorila=StrongArms Mantis=MantisBlades Lanzador=ProjectileLauncher Monocable=NanoWires Johnny=Johnny" },
    { "Esqueleto", "Titanio=TitaniumInfusedBones Articulaciones=BionicJoints" },
    { "Piernas", "Lynx=CatPaws Jenkins=JenkinsTendons Leeroy=IconicJenkinsTendons Doble_salto=BoostedTendons Salto_cargado=ReinforcedMuscles" },
}

local function probarCromo()
    local c = cromo()
    if not c or not ImGui.CollapsingHeader("Probar cromo") then return end
    for _, grupo in ipairs(CROMO) do
        ImGui.Text(grupo[1])
        for nombre, familia in grupo[2]:gmatch("([^=%s]+)=(%S+)") do
            ImGui.SameLine()
            if ImGui.Button(nombre) then c:Fingir(familia) end
        end
    end
    if ImGui.Button("Que me hackeen (12 s)") then c:Hackear(Game.GetPlayer()) end
    if c.fingir then
        ImGui.SameLine()
        if ImGui.Button("Volver a mi cromo") then c.fingir = false end
    end
    local lista = c:Lista()
    ImGui.Text((c.fingir and "Fingido: " or "V trae: ") .. (lista ~= "" and lista or "nada que cuente"))
    local p = ajustes().perfil
    if p then
        local y = p.ayuda
        ImGui.Text(string.format("Patada x%.2f   camara x%.2f   trepa x%.2f   vuelta x%.2f   moverse x%.2f",
            y.patada, y.camara, y.trepa, y.vuelta, y.mueve))
    end
end

local function panelDev()
    local bien, fallo = pcall(controles)
    if not bien then aviso = "Controles: " .. tostring(fallo) end
    bien, fallo = pcall(armero)
    if not bien then aviso = "Armas: " .. tostring(fallo) end
    bien, fallo = pcall(probarCromo)
    if not bien then aviso = "Cromo: " .. tostring(fallo) end
    ImGui.Text(armaId and tostring(armaNombre) or "Sin arma en la mano")
    local a = ajustes()
    if armaId and a then
        ImGui.Text(string.format("%s   patada x%.2f   postura x%.2f", a.perfil and a.perfil.nombre or "El mod no la toca",
            a.dev.fuerzaAhora, a.dev.posturaAhora))
    end
    if stats then
        ImGui.Text(string.format("Dir %.1f   Abanico %.1f", stats.RecoilDir, stats.RecoilAngle))
        ImGui.Text(string.format("Kick %.2f - %.2f", stats.RecoilKickMin, stats.RecoilKickMax))
        ImGui.Text(string.format("Dispersion: cadera %.2f   apuntando %.2f",
            stats.SpreadDefaultX, stats.SpreadAdsDefaultX))
    end
    if dibujo then
        local bien, fallo = pcall(dibujar)
        if not bien then dibujo = false; aviso = "Sin dibujo: " .. tostring(fallo) end
    end
    for i, nombre in ipairs(Medidor.NOMBRES) do
        ImGui.Text(string.format("%-11s %3d  (%.0f%%)", nombre, cuenta[i],
            total > 0 and cuenta[i] * 100 / total or 0))
    end
    ImGui.Text("Balas: " .. total)
    if ImGui.Button("Poner a cero") then reiniciar() end
    if aviso then ImGui.TextWrapped("Aviso: " .. aviso) end
end

registerForEvent("onDraw", function()
    if not (dev or consola) then return end
    if ImGui.Begin("Black Recoil", ImGuiWindowFlags.AlwaysAutoResize) then
        local quiere = ImGui.Checkbox("Modo dev (medir y guardar disparos)", dev)
        if quiere ~= dev then if quiere then prender() else apagar() end end
        if dev then panelDev() end
    end
    ImGui.End()
end)
