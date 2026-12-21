--[[
    Clones module  |  API 1  |  v1.0.0
    Visual Clones. Se descarga cuando enciendes "Visual Clones" (Automation) o al arrancar si ya estaba encendido.

    Dibuja una COPIA local de cada enemigo cercano en la posicion que predice tu ping (motor PingPred del script principal).
    El jugador real NO se mueve ni se modifica: solo se oculta en tu pantalla mientras existe su clon.

      * Clone Range  : solo los jugadores mas cerca que esto tienen clon (ahorra rendimiento). Histeresis x1.15 para que no parpadee.
      * Max Clones   : como mucho N clones a la vez (los mas cercanos).
      * Enemies Only : tus companeros de equipo no tienen clon.
      * Clone Smooth : interpola el recorrido del enemigo entre muestras con hora (como un NetClient) y compensa el retraso con su velocidad.
      * Fundido      : el clon sale desde la posicion real y al irse vuelve a ella (nunca hay un teletransporte).
      * Paredes / bordes : la posicion final (prediccion + suavizado) se valida con PingPred.validate.
      * Los clones van bajo la camara (no los escanea la deteccion de objetivos) y no tienen colision ni consulta de rayos.

    ctx (main script): S, Players, RunService, getRoot (function), isAlive (function), PingPred (extra).
    build(ctx) returns { sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "1.0.0",
    build = function(ctx)
        local S = ctx.S
        local Players = ctx.Players
        local RunService = ctx.RunService or game:GetService("RunService")
        local getRoot = ctx.getRoot
        local isAlive = ctx.isAlive or function() return true end
        local PingPred = ctx.PingPred
        if not PingPred then return nil end

        local Workspace = game:GetService("Workspace")
        local player = Players.LocalPlayer

        local HYST = 1.15 -- el clon se crea a <= rango y se quita a > rango * 1.15
        -- cosas del clon que no son visuales (scripts, interfaces, efectos, sonidos)
        local DROP = {
            Script = true, LocalScript = true, ModuleScript = true, BillboardGui = true, SurfaceGui = true,
            ParticleEmitter = true, Trail = true, Beam = true, Sound = true, Fire = true, Smoke = true,
            Sparkles = true, PointLight = true, SpotLight = true, SurfaceLight = true, Highlight = true,
            ForceField = true,
        }

        local C = {conn = nil, folder = nil, entries = {}, failed = {}, disabling = false}

        local function getFolder()
            if C.folder and C.folder.Parent then return C.folder end
            local f = Instance.new("Folder")
            f.Name = "EgoVisualClones"
            f.Parent = Workspace.CurrentCamera or Workspace -- bajo la camara: no lo escanea la deteccion de objetivos
            C.folder = f
            return f
        end

        -- empareja cada parte del personaje real con la de su clon por ruta (nombre/nombre/...)
        local function indexParts(model)
            local map, counts = {}, {}
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("BasePart") then
                    local path, p = d.Name, d.Parent
                    while p and p ~= model do
                        path = p.Name .. "/" .. path
                        p = p.Parent
                    end
                    counts[path] = (counts[path] or 0) + 1
                    map[path .. "#" .. counts[path]] = d
                end
            end
            return map
        end

        local function buildClone(pl, char)
            local oldArch = char.Archivable
            char.Archivable = true
            local ok, clone = pcall(function() return char:Clone() end)
            char.Archivable = oldArch
            if not ok or not clone then return nil end

            local realMap, cloneMap = indexParts(char), indexParts(clone)
            local pairsList = {}
            for key, rp in pairs(realMap) do
                local cp = cloneMap[key]
                if cp then pairsList[#pairsList + 1] = {rp, cp} end
            end
            if #pairsList == 0 then
                pcall(function() clone:Destroy() end)
                return nil
            end

            for _, d in ipairs(clone:GetDescendants()) do
                if DROP[d.ClassName] then pcall(function() d:Destroy() end) end
            end
            for _, pr in ipairs(pairsList) do
                local cp = pr[2]
                pcall(function()
                    cp.Anchored = true
                    cp.CanCollide = false
                    cp.CanQuery = false
                    cp.CanTouch = false
                end)
            end
            local hum = clone:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
                pcall(function() hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff end)
                pcall(function() hum.EvaluateStateMachine = false end)
                pcall(function() hum.BreakJointsOnDeath = false end)
            end
            clone.Name = pl.Name .. "_clone"
            clone:SetAttribute("EgoClone", true)

            -- piezas del personaje real que se ocultan mientras exista el clon
            local hide = {}
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then hide[#hide + 1] = d end
            end

            return {
                pl = pl, char = char, clone = clone, pairs = pairsList, hide = hide,
                partCount = #pairsList, delta = Vector3.zero, placed = false, dirty = false,
                nextHide = 0, nextCheck = os.clock() + 1,
                root = char:FindFirstChild("HumanoidRootPart"), buf = {},
                fade = 0, leaving = false,
            }
        end

        local function removeEntry(pl)
            local e = C.entries[pl]
            C.entries[pl] = nil
            if not e then return end
            pcall(function() e.clone:Destroy() end)
            pcall(function()
                for _, h in ipairs(e.hide) do h.LocalTransparencyModifier = 0 end
            end)
        end

        -- SMOOTH (interpolacion de snapshots): guarda la trayectoria reciente del enemigo con su hora y dibuja el clon en
        -- "ahora - delay" interpolando entre dos muestras. El retraso se compensa con su velocidad suavizada para no sumar lag.
        local function smoothOffset(e, now)
            local root = e.root
            if not root or not root.Parent then return Vector3.zero end
            local buf = e.buf
            local pos = root.Position

            local last = buf[#buf]
            if last and (pos - last.pos).Magnitude > 20 then table.clear(buf) end -- dash largo / teleport: empieza de cero
            buf[#buf + 1] = {t = now, pos = pos}
            while #buf > 2 and now - buf[1].t > 1 do table.remove(buf, 1) end

            local D = (S.cloneSmoothDelay or 60) / 1000
            if D <= 0 or #buf < 2 then return Vector3.zero end

            local rt = now - D
            local smoothPos
            if rt <= buf[1].t then
                smoothPos = buf[1].pos
            else
                for i = #buf - 1, 1, -1 do
                    local a, b = buf[i], buf[i + 1]
                    if a.t <= rt then
                        local alpha = math.clamp((rt - a.t) / math.max(b.t - a.t, 1e-4), 0, 1)
                        smoothPos = a.pos:Lerp(b.pos, alpha)
                        break
                    end
                end
            end
            smoothPos = smoothPos or pos

            local v = PingPred.velocity(e.pl)
            if v then smoothPos = smoothPos + Vector3.new(v.X, 0, v.Z) * D end -- compensa el retraso del buffer

            local off = smoothPos - pos
            if off.Magnitude > 12 then
                table.clear(buf)
                return Vector3.zero
            end
            return off
        end

        local function updateEntry(e, dt, now)
            local target = PingPred.delta(e.pl) or Vector3.zero
            if S.cloneSmooth then
                local so = smoothOffset(e, now)
                target = target + so
                -- lo combinado (prediccion + suavizado) tambien se valida contra paredes y bordes
                if so.Magnitude > 0.05 and e.root and e.root.Parent then
                    local o = e.root.Position
                    target = PingPred.validate(o, o + target, PingPred.isAirborne(e.pl)) - o
                end
            end
            e.delta = e.delta:Lerp(target, 1 - math.exp(-25 * dt))

            -- fundido: al aparecer sale desde la posicion real y al irse vuelve a ella (sin teletransporte)
            local f = e.leaving and 0 or 1
            e.fade = e.fade + (f - e.fade) * (1 - math.exp(-10 * dt))
            local d = e.delta * e.fade

            for _, pr in ipairs(e.pairs) do
                local rp, cp = pr[1], pr[2]
                if rp.Parent and cp.Parent then
                    cp.CFrame = rp.CFrame + d
                end
            end
            if not e.placed then
                e.clone.Parent = getFolder() -- se coloca ya en su posicion: sin parpadeo en el origen
                e.placed = true
            end
            if now >= e.nextHide then -- el real se mantiene oculto (otros scripts podrian restablecerlo)
                e.nextHide = now + 0.25
                pcall(function()
                    for _, h in ipairs(e.hide) do h.LocalTransparencyModifier = 1 end
                end)
            end
            if now >= e.nextCheck then -- accesorios nuevos o quitados: se rehace el clon
                e.nextCheck = now + 1
                local n = 0
                for _, dd in ipairs(e.char:GetDescendants()) do
                    if dd:IsA("BasePart") then n = n + 1 end
                end
                if n ~= e.partCount then e.dirty = true end
            end
        end

        local function clearAll()
            for pl in pairs(C.entries) do removeEntry(pl) end
            C.failed = {}
            if C.folder then
                pcall(function() C.folder:Destroy() end)
                C.folder = nil
            end
        end

        -- apagado inmediato (descarga del hub). El motor de ping solo se apaga si Ping Compensation tampoco lo usa.
        local function shutdown()
            C.disabling = false
            if C.conn then C.conn:Disconnect() C.conn = nil end
            clearAll()
            if not S.pingComp and not S.cloneVisual then pcall(PingPred.stop) end
        end

        local function step(dt)
            if not isAlive() then
                shutdown()
                return
            end
            local myRoot = getRoot()
            local range = S.cloneRange or 80
            local maxClones = math.max(1, math.floor((S.cloneMax or 10) + 0.5))
            local now = os.clock()
            local cands = {}

            if myRoot and not C.disabling then
                for _, pl in ipairs(Players:GetPlayers()) do
                    if pl ~= player and not (S.cloneTeamCheck and player.Team ~= nil and pl.Team == player.Team) then
                        local ch = pl.Character
                        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                        if hrp and hum and hum.Health > 0 and PingPred.delta(pl) then
                            local dist = (hrp.Position - myRoot.Position).Magnitude
                            local limit = C.entries[pl] and range * HYST or range
                            if dist <= limit then
                                cands[#cands + 1] = {pl = pl, char = ch, dist = dist}
                            end
                        end
                    end
                end
                table.sort(cands, function(a, b) return a.dist < b.dist end)
            end

            local keep = {}
            for i = 1, math.min(#cands, maxClones) do
                local c = cands[i]
                keep[c.pl] = true
                local e = C.entries[c.pl]
                if e and (e.char ~= c.char or e.dirty or (e.placed and not e.clone.Parent)) then
                    removeEntry(c.pl)
                    e = nil
                end
                if not e then
                    local f = C.failed[c.pl]
                    if not (f and f.char == c.char and now - f.t < 5) then -- si no se pudo clonar, reintenta cada 5 s
                        e = buildClone(c.pl, c.char)
                        if e then
                            C.failed[c.pl] = nil
                            C.entries[c.pl] = e
                        else
                            C.failed[c.pl] = {char = c.char, t = now}
                        end
                    end
                end
                if e then
                    e.leaving = false
                    updateEntry(e, dt, now)
                end
            end

            for pl, e in pairs(C.entries) do
                if not keep[pl] then
                    e.leaving = true
                    updateEntry(e, dt, now) -- sigue dibujandose mientras se desvanece
                    if e.fade < 0.02 then removeEntry(pl) end
                end
            end

            if C.disabling and next(C.entries) == nil then shutdown() end
        end

        local api = {}

        -- Lo llama el hub cada vez que cambia un ajuste: enciende (arranca PingPred + bucle) o apaga (los clones se desvanecen)
        function api.sync()
            if S.cloneVisual then
                pcall(PingPred.start)
                C.disabling = false
                if not C.conn then
                    C.conn = RunService.RenderStepped:Connect(step)
                end
            else
                if C.conn then
                    C.disabling = true -- los clones vuelven a la posicion real y luego se desconecta solo
                else
                    clearAll()
                end
            end
        end

        function api.stop()
            shutdown()
        end

        return api
    end,
}
