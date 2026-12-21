--[[
    AbsoluteSync module  |  API 1  |  v2.1.0
    Loaded on demand by the Prismatic Hub script (when S.absSync is ON, which is the default).

    Port of output.lua ("Hiii v1.36") with these changes:
      * Settings come from the hub (S.absSyncXZ / S.absSyncY / S.absSyncLerp) and are read live, no more getgenv().P_* globals.
      * Can be turned ON / OFF and restarted any number of times (the old one could only be stopped once).
      * The render step is unbound on stop (the old one stayed bound forever) and the visual offset is always restored.
      * Notification "Absolute Sync Loaded" goes through the hub's own notify().
      * If Workspace:Blockcast does not exist in the executor it shows a warning instead of throwing an error.

    v2.1.0: Absolute Sync se pausa mientras suena la animacion del uppercut (10503381238) y vuelve solo en cuanto esa animacion
            termina o se cancela (el adelanto se quita de golpe y al volver se suaviza desde 0).

    ctx (passed by the main script): S, Players, RunService, notify (function), isAlive (function).
    build(ctx) returns { sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "2.0.0",
    build = function(ctx)
        local S = ctx.S
        local Players = ctx.Players
        local RunService = ctx.RunService
        local notify = ctx.notify or function() end
        local isAlive = ctx.isAlive or function() return true end
        local Stats = game:GetService("Stats")
        local player = Players.LocalPlayer

        local BIND_NAME = "PrismaticAbsoluteSync"
        local min, max, clamp, new = math.min, math.max, math.clamp, Vector3.new

        local api = {}
        local running = false
        local session = 0              -- sube en cada start/stop/respawn: invalida setupChar viejos
        local runId = 0                -- sube solo en start/stop: invalida el hilo del ping
        local conns = {}
        local announced = false        -- "Absolute Sync Loaded" solo una vez por carga

        -- personaje actual
        local model, root, hum
        local boxCF, boxSize, boxCount = {}, {}, 0
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.RespectCanCollide = true
        params.IgnoreWater = true

        -- estado del adelanto visual
        local UPPERCUT = "10503381238" -- animacion del uppercut: mientras suena, el sync esta pausado
        local animator                 -- Animator del personaje actual (se busca la primera vez que hace falta)
        local isUpper = setmetatable({}, {__mode = "k"}) -- pista -> si es el uppercut (el string.find se hace una vez por pista)
        local offset = Vector3.zero    -- desplazamiento suavizado (lerp)
        local applied = Vector3.zero   -- lo que se sumo a root.CFrame este frame
        local didApply = false
        local pingSec = 0.04           -- ping medio en segundos (0.04 - 0.2)

        local function num(v, default)
            v = tonumber(v)
            if not v or v ~= v or v == math.huge or v == -math.huge then return default end
            return v
        end

        -- Blockcast puede no existir en este ejecutor
        local okBC, blockcast = pcall(function() return workspace.Blockcast end)
        if not okBC or type(blockcast) ~= "function" then blockcast = nil end

        -- setters sueltos: pcall(fn, ...) no crea un closure nuevo en cada frame (antes habia uno por Heartbeat y otro por render)
        local function shiftBack(part, off) part.CFrame = part.CFrame - off end
        local function setCF(part, cf) part.CFrame = cf end

        -- quita el desplazamiento que se sumo (se llama antes de que Roblox simule / replique)
        local function restore()
            if didApply and root and root.Parent then
                pcall(shiftBack, root, applied)
            end
            applied = Vector3.zero
            didApply = false
        end

        local function clearChar()
            restore()
            model, root, hum, animator = nil, nil, nil, nil
            offset = Vector3.zero
            table.clear(boxCF)
            table.clear(boxSize)
            boxCount = 0
        end

        -- caja (min / max) de un grupo de partes, en el espacio local de la raiz
        local function bounds(char, rootCF, names)
            local lo = new(math.huge, math.huge, math.huge)
            local hi = new(-math.huge, -math.huge, -math.huge)
            local found = false
            local inv = rootCF:Inverse()
            for _, name in ipairs(names) do
                local part = char:FindFirstChild(name)
                if part and part:IsA("BasePart") then
                    found = true
                    local rel = inv * part.CFrame
                    local h = part.Size / 2
                    for i = -1, 1, 2 do
                        for j = -1, 1, 2 do
                            for k = -1, 1, 2 do
                                local p = rel * new(h.X * i, h.Y * j, h.Z * k)
                                lo = new(min(lo.X, p.X), min(lo.Y, p.Y), min(lo.Z, p.Z))
                                hi = new(max(hi.X, p.X), max(hi.Y, p.Y), max(hi.Z, p.Z))
                            end
                        end
                    end
                end
            end
            if found then return lo, hi end
        end

        local function addBox(i, lo, hi, symmetricX, raiseY)
            if not lo or not hi then return end
            if symmetricX then
                local w = max(-lo.X, hi.X)
                lo = new(-w, lo.Y, lo.Z)
                hi = new(w, hi.Y, hi.Z)
            end
            if raiseY then
                lo = new(lo.X, min(lo.Y + raiseY, hi.Y - 0.1), lo.Z)
            end
            local size = hi - lo
            boxCF[i] = CFrame.new((lo + hi) / 2)
            boxSize[i] = new(max(size.X - 0.1, 0.1), max(size.Y - 0.1, 0.1), max(size.Z - 0.1, 0.1))
        end

        -- 3 cajas (cabeza / torso+brazos / piernas) para detectar paredes; si falta una se usa una caja por defecto
        local function buildBoxes(char, rootPart, humanoid)
            table.clear(boxCF)
            table.clear(boxSize)
            local head, torso, legs
            if humanoid.RigType == Enum.HumanoidRigType.R15 then
                head = {"Head"}
                torso = {"UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand"}
                legs = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}
            else
                head = {"Head"}
                torso = {"Torso", "Left Arm", "Right Arm"}
                legs = {"Left Leg", "Right Leg"}
            end
            local cf = rootPart.CFrame
            local lo, hi = bounds(char, cf, head)
            addBox(1, lo, hi, false)
            lo, hi = bounds(char, cf, torso)
            addBox(2, lo, hi, true)
            lo, hi = bounds(char, cf, legs)
            addBox(3, lo, hi, true, 0.5)

            local s = rootPart.Size
            local fallback = {
                {CFrame.new(0, s.Y * 0.75, 0), new(s.X * 0.45, s.Y * 0.4, s.Z * 0.9)},
                {CFrame.new(), new(s.X * 1.8, s.Y * 0.8, s.Z * 0.9)},
                {CFrame.new(0, -s.Y, 0), new(s.X * 0.9, s.Y * 0.8, s.Z * 0.9)},
            }
            for i = 1, 3 do
                if not boxCF[i] then
                    boxCF[i] = fallback[i][1]
                    boxSize[i] = fallback[i][2]
                end
            end
            boxCount = 3
        end

        local function setupChar(char)
            if not running then return end
            session += 1
            local mine = session
            clearChar()
            local r = char:WaitForChild("HumanoidRootPart", 10)
            local h = char:WaitForChild("Humanoid", 10)
            if not running or mine ~= session or not r or not h then return end
            if not r:IsA("BasePart") or not h:IsA("Humanoid") then return end
            params.FilterDescendantsInstances = {char}
            pcall(function() params.CollisionGroup = r.CollisionGroup end)
            buildBoxes(char, r, h)
            if not running or mine ~= session then return end
            model, root, hum = char, r, h
        end

        -- distancia y normal del primer choque al mover las cajas en la direccion dir
        local function sweep(cf, dir)
            local bestDist, bestNormal
            for i = 1, boxCount do
                local ok, res = pcall(blockcast, workspace, cf * boxCF[i], boxSize[i], dir, params)
                if ok and res then
                    local d, n = res.Distance, res.Normal
                    if type(d) == "number" and d == d and d >= 0 and n and n:Dot(dir) < -0.0001 then
                        if not bestDist or d < bestDist then
                            bestDist, bestNormal = d, n
                        end
                    end
                end
            end
            return bestDist, bestNormal
        end

        -- recorta el desplazamiento contra paredes (hasta 3 rebotes, deslizando por la pared)
        local function slide(want)
            if want.Magnitude < 0.01 or boxCount == 0 or not root then return want end
            local cf = root.CFrame
            local left = want
            local moved = Vector3.zero
            for _ = 1, 3 do
                local mag = left.Magnitude
                if mag < 0.01 then break end
                local dist, normal = sweep(cf + moved, left)
                if not dist then
                    moved += left
                    break
                end
                local dir = left / mag
                local step = clamp(dist - 0.06, 0, mag)
                moved += dir * step
                local rest = dir * (mag - step)
                left = rest - normal * rest:Dot(normal)
            end
            return moved
        end

        local function startPingThread()
            local mine = runId
            task.spawn(function()
                local ring = table.create(20, 0)
                local idx, total, count = 0, 0, 0
                local item
                while running and mine == runId and isAlive() do
                    if not item then
                        local ok, res = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"] end)
                        if ok then item = res end
                    end
                    if item then
                        local ok, val = pcall(function() return tonumber(item:GetValue()) end)
                        if ok and val and val >= 0 and val < math.huge then
                            idx = idx % 20 + 1
                            total = total - ring[idx]
                            ring[idx] = val / 1000
                            total = total + ring[idx]
                            count = min(count + 1, 20)
                            pingSec = clamp(total / count, 0.04, 0.2)
                        else
                            item = nil
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end

        -- true mientras alguna pista del uppercut esta sonando. Se mira el estado de la pista cada frame (no solo el evento AnimationPlayed):
        -- asi tambien se entera si el juego la reproduce desde el servidor y, sobre todo, cuando la animacion se CANCELA (la pista deja de sonar).
        local function uppercutPlaying()
            if not (animator and animator.Parent) then
                animator = hum and hum:FindFirstChildOfClass("Animator")
                if not animator then return false end
            end
            local ok, tracks = pcall(animator.GetPlayingAnimationTracks, animator)
            if not ok then return false end
            for _, tr in ipairs(tracks) do
                local m = isUpper[tr]
                if m == nil then
                    local id = tr.Animation and tr.Animation.AnimationId or ""
                    m = string.find(id, UPPERCUT, 1, true) ~= nil
                    isUpper[tr] = m
                end
                if m and tr.IsPlaying then return true end
            end
            return false
        end

        local function onHeartbeat(dt)
            if not running then return end
            restore()
            if not (model and model.Parent and root and root.Parent and hum and hum.Parent and hum.Health > 0) then
                offset = Vector3.zero
                return
            end
            -- uppercut sonando: sin adelanto (restore() ya quito el de este frame). Al acabar / cancelarse vuelve a empezar desde 0 y se suaviza
            if uppercutPlaying() then
                offset = Vector3.zero
                return
            end
            local cf = root.CFrame
            local vel = root.AssemblyLinearVelocity
            local xz = pingSec * max(num(S.absSyncXZ, 1), 0)
            local y = pingSec * max(num(S.absSyncY, 1), 0)
            local target = new(vel.X * xz, vel.Y * y, vel.Z * xz)
            local lerp = clamp(num(S.absSyncLerp, 0.05), 0, 1)
            local d = max(num(dt, 0), 0)
            offset = offset:Lerp(target, 1 - (1 - lerp) ^ (d * 60))
            local final = slide(offset)
            if final.Magnitude > 0 then
                if pcall(setCF, root, cf + final) then
                    applied = final
                    didApply = true
                end
            end
        end

        local function start()
            if running then return end
            if not blockcast then
                notify("Absolute Sync", "This executor has no Workspace:Blockcast", {Kind = "warn", Duration = 4})
                return
            end
            running = true
            runId += 1
            session += 1
            pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)
            conns[#conns + 1] = player.CharacterAdded:Connect(function(char) task.spawn(setupChar, char) end)
            conns[#conns + 1] = player.CharacterRemoving:Connect(function()
                session += 1
                clearChar()
            end)
            conns[#conns + 1] = RunService.Heartbeat:Connect(onHeartbeat)
            -- antes de renderizar se quita el adelanto: la camara y la replicacion ven la posicion real
            RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.First.Value, restore)
            startPingThread()
            if player.Character then task.spawn(setupChar, player.Character) end
            if not announced then
                announced = true
                notify("Absolute Sync", "Absolute Sync Loaded", {Kind = "success", Duration = 4})
            end
        end

        function api.stop()
            if not running then return end
            running = false
            runId += 1
            session += 1
            pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            table.clear(conns)
            clearChar()
        end

        -- aplica el interruptor actual (S.absSync)
        function api.sync()
            local want = S.absSync and true or false
            if want and not running then start() end
            if not want and running then api.stop() end
        end

        return api
    end,
}
