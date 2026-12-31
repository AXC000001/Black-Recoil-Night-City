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
--   retomar.csv  cada vez que el juego soltó el arma en la mano y el mod la retomó, y por qué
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
local fDisparos, fMuestras, fCamara, fDispersion, fFuerza, fLadeo, fArma, fRetomar
local retomadas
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

local function abrir(nombre, cabecera)
    local f = io.open(nombre, "a")
    if not f then aviso = "No pude abrir " .. nombre; return nil end
    if f:seek("end") == 0 then f:write(cabecera, "\n") end
    return f
end

local medidor = Medidor.nuevo(function(d)
    if d.sector then
        cuenta[d.sector] = cuenta[d.sector] + 1
        total = total + 1
        balas[#balas + 1] = d
        if #balas > PUNTOS then table.remove(balas, 1) end
    end
    if not fDisparos then return end
    local fila = { sesion, num(d.t), d.arma, d.apuntando and "ads" or "cadera", num(d.stamina),
                   d.municion, num(d.dir), d.sector and Medidor.NOMBRES[d.sector] or "nada",
                   num(d.fuerza), num(d.der), num(d.arr) }
    for _, s in ipairs(STATS) do fila[#fila + 1] = num(d.stats[s]) end
    fDisparos:write(table.concat(fila, ","), "\n")
    if fFuerza then
        fFuerza:write(table.concat({ sesion, num(d.t), d.apuntando and "ads" or "cadera", d.municion,
            num(d.stamina), num(d.stats.RecoilKickMax), num(d.fuerzaMod), num(d.calor),
            num(d.opFuerza), num(d.opDesvio) }, ","), "\n")
    end
    if fArma and d.categoria then
        fArma:write(table.concat({ sesion, num(d.t), d.arma, d.categoria, d.apuntando and "ads" or "cadera",
            num(d.postura), num(d.ciclo), num(d.subida), num(d.vuelta),
            num(d.stats.RecoilUseDifferentStatsInADS),
            d.preset, num(d.opCrece), num(d.opCansancio) }, ","), "\n")
    end
    if fDispersion then
        fila = { sesion, num(d.t), d.apuntando and "ads" or "cadera", d.municion }
        for _, s in ipairs(DISPERSION) do fila[#fila + 1] = num(d.stats[s]) end
        fDispersion:write(table.concat(fila, ","), "\n")
    end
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

-- Los valores del script (camara.reds)
local function ajustes()
    return Game.GetScriptableSystemsContainer():Get("BlackRecoilNC.Ajustes")
end

local function soltarArma()
    if armaId then medidor:olvidar() end
    armaId, municion, stats = nil, nil, nil
end

local function paso()
    local jugador = Game.GetPlayer()
    local arma = jugador and ScriptedPuppet.GetActiveWeapon(jugador)
    if not arma then soltarArma(); return end

    local s = ajustes()
    if s and s.retomadas ~= retomadas then
        if retomadas and fRetomar then
            fRetomar:write(table.concat({ sesion, num(t), TDBID.ToStringDEBUG(arma:GetItemID().id),
                s.retomadas, s.motivo }, ","), "\n")
        end
        retomadas = s.retomadas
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
        local a = ajustes()
        local p = a and a.perfil
        medidor:disparo(t, {
            categoria = p and p.nombre, postura = a and a.posturaAhora,
            ciclo = p and p.ciclo, subida = p and p.subida, vuelta = p and p.vuelta,
            fuerzaMod = a and a.fuerzaAhora, calor = a and a.calorAhora,
            opFuerza = a and a.valores.fuerza, opDesvio = a and a.valores.desvio,
            preset = a and a.valores.nombre, opCrece = a and a.valores.crece, opCansancio = a and a.valores.cansancio,
            arma = armaNombre, stats = stats, municion = ahora, apuntando = estaApuntando(jugador),
            stamina = Game.GetStatPoolsSystem():GetStatPoolValue(jugador:GetEntityID(),
                gamedataStatPoolType.Stamina, true),
        })
        ultimoDisparo = t
    end
    municion = ahora

    if fMuestras and t - ultimoDisparo <= COLA then
        fMuestras:write(sesion, ",", num(t), ",", num(arriba), ",", num(rumbo), ",", ahora, "\n")
        local a, camara = ajustes(), Game.GetCameraSystem()
        if a and fCamara then
            local der, arr = camara:GetActiveCameraRight(), camara:GetActiveCameraUp()
            fCamara:write(table.concat({ sesion, num(t), num(Medidor.aLadeo(der.z, arr.z)),
                num(camara:GetActiveCameraFOV()), num(a.ladeoAhora), num(a.empujeAhora),
                num(a.valores.ladeo), num(a.valores.empuje), ahora }, ","), "\n")
            if fLadeo then
                fLadeo:write(table.concat({ sesion, num(t), num(Medidor.aLadeo(der.z, arr.z)), num(a.ladeoAhora),
                    0, a.reescritoEstado, a.reescritoAviso }, ","), "\n")
            end
        end
    end
    if t - ultimaLectura > 0.5 then
        stats, ultimaLectura = leerStats(arma), t
    end
end

local function apagar()
    if not dev then return end
    soltarArma()
    if fDisparos then fDisparos:close() end
    if fMuestras then fMuestras:close() end
    if fCamara then fCamara:close() end
    if fDispersion then fDispersion:close() end
    if fFuerza then fFuerza:close() end
    if fLadeo then fLadeo:close() end
    if fArma then fArma:close() end
    if fRetomar then fRetomar:close() end
    retomadas = nil
    dev, fDisparos, fMuestras, fCamara, fDispersion, fFuerza, fLadeo, fArma, fRetomar = false, nil, nil, nil, nil, nil, nil, nil, nil
end

local function prender()
    if dev then return end
    dev, aviso, dibujo = true, nil, true
    ultimoDisparo, ultimoVolcado, ultimaLectura = -99, t, -99
    sesion = os.date("%Y-%m-%d_%H-%M-%S")
    reiniciar()
    fDisparos = abrir("disparos.csv",
        "sesion,t,arma,modo,stamina,municion,dir,sector,fuerza,derecha,arriba," .. table.concat(STATS, ","))
    fFuerza = abrir("fuerza.csv", "sesion,t,modo,municion,stamina,kickmax,fuerza_mod,calor,ajuste_fuerza,ajuste_desvio")
    fDispersion = abrir("dispersion.csv", "sesion,t,modo,municion," .. table.concat(DISPERSION, ","))
    fArma = abrir("arma.csv", "sesion,t,arma,categoria,modo,postura,ciclo,subida,vuelta,ads_aparte,preset,crece,cansancio")
    fLadeo = abrir("ladeo.csv", "sesion,t,ladeo,ladeo_pedido,reescrito_consola,reescrito_estado,reescrito_aviso")
    fRetomar = abrir("retomar.csv", "sesion,t,arma,retomadas,motivo")
    fMuestras = abrir("muestras.csv", "sesion,t,arriba,rumbo,municion")
    fCamara = abrir("camara.csv", "sesion,t,ladeo,fov,ladeo_pedido,empuje_pedido,ajuste_ladeo,ajuste_empuje,municion")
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
        if fDisparos then fDisparos:flush() end
        if fMuestras then fMuestras:flush() end
        if fCamara then fCamara:flush() end
        if fDispersion then fDispersion:flush() end
        if fFuerza then fFuerza:flush() end
        if fLadeo then fLadeo:flush() end
        if fArma then fArma:flush() end
        if fRetomar then fRetomar:flush() end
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
    for i, nombre in ipairs({ "Veterano", "Edgerunner", "Novato", "Tu build" }) do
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

local function panelDev()
    local bien, fallo = pcall(controles)
    if not bien then aviso = "Controles: " .. tostring(fallo) end
    ImGui.Text(armaId and tostring(armaNombre) or "Sin arma en la mano")
    local a = ajustes()
    if armaId and a then
        ImGui.Text(string.format("%s   patada x%.2f   postura x%.2f", a.perfil and a.perfil.nombre or "El mod no la toca",
            a.fuerzaAhora, a.posturaAhora))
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
