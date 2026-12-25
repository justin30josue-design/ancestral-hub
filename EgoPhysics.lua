--[[
    EgoPhysics module  |  API 1  |  v1.1.0
    Fisica propia del pull (modo "Ego Physics"). Solo matematica: no crea Instances ni conexiones.
    El script principal le da en cada paso de fisica (PreSimulation) tu posicion, la meta y la velocidad de la meta,
    y el modulo devuelve la velocidad 3D exacta que hay que escribir.

    Idea: en cada frame se recorre la fraccion de LO QUE FALTA que pide la curva:
        f = (s(x + dx) - s(x)) / (1 - s(x))        velocidad = (meta - posicion) * f / dt + velocidad de la meta
    Como parte siempre de tu posicion real, los desvios se corrigen solos, el recorrido es el mismo a 30 o a 240 FPS
    y en x = 1 la fraccion es 1: llegas al terminar la duracion (salvo tope de velocidad o una pared).

    PEGADO (physStick = "Timed" | "Always"): al llegar a physStickAt studs la velocidad pasa a ser
        tu caminar + velocidad del enemigo x physEnemyPct + correccion (physCorrect) hacia la meta
]]

local CURVES = {
    -- s(x): avance de 0 a 1.  peak = velocidad maxima de la curva respecto a la velocidad media
    ["Far Fast"]  = {peak = 3,     s = function(x) local y = 1 - x return 1 - y * y * y end},
    ["Constant"]  = {peak = 1,     s = function(x) return x end},
    ["Soft"]      = {peak = 1.875, s = function(x) return x * x * x * (10 + x * (6 * x - 15)) end},
    ["Near Fast"] = {peak = 2,     s = function(x) return x * x end},
    ["Expo"]      = {peak = 5.57,  s = function(x) return (1 - 2 ^ (-8 * x)) / (1 - 2 ^ -8) end},
    ["Sine"]      = {peak = 1.571, s = function(x) return (1 - math.cos(math.pi * x)) / 2 end},
}

local GRACE = 0.2          -- margen extra (s) antes de rendirse
local ARRIVE = 0.1         -- studs: ya estas en la meta
local TV_TAU = 0.05        -- suavizado (s) de la velocidad de la meta, filtra el ruido de la red
local GRAV_COMP = 0.6      -- fraccion de g * dt que la gravedad te quita dentro de un paso
local STUCK_FRAMES = 6     -- frames seguidos casi sin avanzar = pared

return {
    API = 1,
    build = function(env)
        local S = env.S
        local engine = {}

        function engine.sync() end
        function engine.stop() end

        -- o = {pos, goal, duration, predict}
        function engine.new(o)
            local curve = CURVES[S.physCurve] or CURVES["Far Fast"]
            local maxV = math.clamp(tonumber(S.physMaxSpeed) or 120, 20, 400)
            local d0 = (o.goal - o.pos).Magnitude
            local arcH = math.clamp(tonumber(S.physArc) or 0, 0, 10)
            local function arc(x) return Vector3.new(0, arcH * 4 * x * (1 - x), 0) end -- parabola: 0 al salir y al llegar
            local stick = S.physStick or "Off"
            local stickAt = math.clamp(tonumber(S.physStickAt) or 0.5, 0.1, 5)
            local stickTime = math.clamp(tonumber(S.physStickTime) or 1, 0.1, 10)
            local breakAt = math.max(math.clamp(tonumber(S.physBreak) or 10, 2, 30), stickAt + 1)
            local share = math.clamp(tonumber(S.physEnemyPct) or 100, 1, 100) / 100
            local gain = math.clamp(tonumber(S.physCorrect) or 25, 0, 100) / 100 * 20 -- por segundo
            -- Si la curva pediria mas que Max Speed, se alarga la duracion en vez de recortar (recortar rompe la curva)
            local T = math.max(o.duration, (d0 * curve.peak + 4 * arcH) / maxV, 0.03)

            local st = {limit = T + GRACE, T = T, sticking = false}
            local stickT = 0
            local t, tv = 0, nil
            local lastPos, expected, lastStep = nil, nil, 0
            local n, sum, worst, stuck, final = 0, 0, 0, 0, d0
            local reason = "ok"

            -- Devuelve (terminado, velocidad). walk = tu velocidad al caminar (solo se usa estando pegado)
            function st:step(dt, pos, goal, goalVel, walk)
                dt = math.clamp(dt or (1 / 60), 1 / 500, 1 / 15)

                tv = tv and tv:Lerp(goalVel, 1 - math.exp(-dt / TV_TAU)) or goalVel
                local rel = goal - pos

                if not self.sticking and stick ~= "Off" and rel.Magnitude <= stickAt then
                    self.sticking = true
                    final = rel.Magnitude -- el reporte mide la llegada
                end

                if self.sticking then
                    stickT += dt
                    if rel.Magnitude > breakAt or (stick == "Timed" and stickT >= stickTime) then
                        return true, Vector3.zero
                    end
                    -- la altura siempre se corrige (minimo 8/s) para no caerte aunque Correction sea 0
                    local k = math.min(gain, 1 / dt)
                    local ky = math.min(math.max(gain, 8), 1 / dt)
                    local v = walk + tv * share + Vector3.new(rel.X * k, rel.Y * ky, rel.Z * k)
                    if v.Magnitude > maxV then v = v.Unit * maxV end
                    return false, v + Vector3.new(0, GRAV_COMP * workspace.Gravity * dt, 0)
                end

                -- Correlacion: donde debia dejarte la orden anterior contra donde estas de verdad
                if expected then
                    local e = (pos - expected).Magnitude
                    n += 1
                    sum += e
                    worst = math.max(worst, e)
                    if lastStep > 0.2 and (pos - lastPos).Magnitude < lastStep * 0.2 then
                        stuck += 1
                    else
                        stuck = 0
                    end
                end

                local lead = o.predict and tv or Vector3.zero
                final = rel.Magnitude
                local x0 = math.min(t / T, 1)

                if stuck >= STUCK_FRAMES then reason = "blocked" return true, Vector3.zero end
                if stick == "Off" and final <= ARRIVE and lead.Magnitude < 2 then return true, Vector3.zero end
                -- con pegado activo y sin estar aun a stickAt, se sigue corrigiendo hasta el margen de gracia
                if x0 >= 1 and (stick == "Off" or t >= T + GRACE) then
                    if final > 0.5 then reason = "short" end
                    return true, Vector3.zero
                end

                t += dt
                local x1 = math.min(t / T, 1)
                local s0 = curve.s(x0)
                local f = (x1 >= 1 or s0 >= 0.999999) and 1 or (curve.s(x1) - s0) / (1 - s0)

                -- el arco se quita de tu posicion, se avanza en linea y se vuelve a sumar: la llegada sigue siendo exacta
                local v = ((rel + arc(x0)) * f + arc(x1) - arc(x0)) / dt + lead
                if v.Magnitude > maxV then v = v.Unit * maxV end

                lastPos, expected, lastStep = pos, pos + v * dt, v.Magnitude * dt
                -- compensar la gravedad de este paso para no hundirte
                return false, v + Vector3.new(0, GRAV_COMP * workspace.Gravity * dt, 0)
            end

            function st:report()
                local avg = n > 0 and sum / n or 0
                local note = (reason == "blocked" and " | blocked") or (reason == "short" and " | short") or ""
                return string.format("avg %.2f | max %.2f | end %.2f studs | %.2f s%s", avg, worst, final, t, note)
            end

            return st
        end

        return engine
    end,
}
