-- Black Recoil - Night City. Copyright (C) 2026 AXC000001
-- SPDX-License-Identifier: GPL-3.0-only

-- Medición del recoil: recibe la vista de cada cuadro y calcula hacia dónde fue cada bala.
-- No usa nada del juego, así se puede probar fuera de él.
--
-- Ángulos de dirección: 0 = arriba, 90 = derecha, 180 = abajo, 270 = izquierda.
local Medidor = {}
Medidor.__index = Medidor

Medidor.NOMBRES = { "arriba", "arriba-der", "derecha", "abajo-der",
                    "abajo", "abajo-izq", "izquierda", "arriba-izq" }

local VENTANA = 0.09   -- segundos en que se busca el punto más lejano, si la patada no tarda más en subir
local MINIMO = 0.02    -- grados; menos que esto no se cuenta como culatazo

-- Math.atan2 no existe en todas las versiones de Lua
local function atan2(y, x)
    if x > 0 then return math.atan(y / x) end
    if x < 0 then return math.atan(y / x) + (y >= 0 and math.pi or -math.pi) end
    if y > 0 then return math.pi / 2 end
    if y < 0 then return -math.pi / 2 end
    return 0
end

local function vuelta(a) return (a + 180) % 360 - 180 end

-- Vector de vista del juego (x = este, y = norte, z = arriba) a grados.
-- El rumbo crece hacia la derecha.
function Medidor.aGrados(x, y, z)
    local arriba = math.deg(math.asin(math.max(-1, math.min(1, z))))
    return arriba, math.deg(atan2(x, y))
end

-- Inclinación de la vista en grados, con la altura (z) de sus vectores derecha y arriba
function Medidor.aLadeo(derechaZ, arribaZ) return math.deg(atan2(derechaZ, arribaZ)) end

function Medidor.sector(dir) return math.floor((dir % 360) / 45 + 0.5) % 8 + 1 end

function Medidor.nuevo(alTerminar)
    return setmetatable({ alTerminar = alTerminar }, Medidor)
end

function Medidor:cerrar()
    local d = self.actual
    if not d then return end
    self.actual = nil
    d.fuerza = math.sqrt(d.der * d.der + d.arr * d.arr)
    if d.fuerza >= MINIMO then
        d.dir = math.deg(atan2(d.der, d.arr)) % 360
        d.sector = Medidor.sector(d.dir)
    end
    self.alTerminar(d)
end

function Medidor:cuadro(t, arriba, rumbo)
    self.arriba, self.rumbo = arriba, rumbo
    local d = self.actual
    if not d then return end
    local arr = arriba - d.arriba0
    local der = vuelta(rumbo - d.rumbo0) * math.cos(math.rad(arriba))
    if arr * arr + der * der > d.arr * d.arr + d.der * d.der then d.arr, d.der = arr, der end
    if t - d.t >= math.max(VENTANA, (d.subida or 0) + 0.04) then self:cerrar() end   -- el Nekomata tarda 0.2
end

-- Llamar después de `cuadro` en el mismo cuadro en que baja la munición. Ese cuadro es el punto
-- de partida: en el juego el golpe empieza a verse uno o dos cuadros más tarde.
function Medidor:disparo(t, datos)
    self:cerrar()
    if not self.arriba then return end
    datos.t, datos.arriba0, datos.rumbo0, datos.arr, datos.der = t, self.arriba, self.rumbo, 0, 0
    self.actual = datos
end

function Medidor:olvidar()
    self:cerrar()
    self.arriba, self.rumbo = nil, nil
end

return Medidor
