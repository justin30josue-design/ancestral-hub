--[[
    AutoDash module  |  API 1  |  v1.0.0
    Loaded on demand by the Prismatic Hub script (only when Auto Dash or Auto Jump is turned on).

    When your uppercut animation (10503381238) starts playing, it fires the dash remote by itself after
    S.autoDashDelay seconds (and not again until S.autoDashCooldown seconds have passed), and/or jumps after
    S.autoJumpDelay seconds. The main script only draws the tab and keeps the settings; all the logic lives here.

    ctx (passed by the main script): S (autoDash, autoDashDelay, autoDashCooldown, autoJump, autoJumpDelay, autoJumpPower),
    Players, RunService, isAlive (function), getRoot (function).
    build(ctx) returns { sync = function, stop = function, fire = function }.
]]
return {
    API = 1,
    Version = "1.0.0",
    build = function(ctx)
        local S = ctx.S
        local Players = ctx.Players
        local RunService = ctx.RunService
        local isAlive = ctx.isAlive or function() return true end
        local getRoot = ctx.getRoot
        local player = Players.LocalPlayer

        local ANIM = "10503381238" -- uppercut
        local lastDash, lastUpper = -1e9, -1e9
        local running = false
        local conns = {}
        local animConn, animator, hookedChar
        local seen, spare = {}, {}                          -- dos tablas que se intercambian cada frame (antes: una nueva por frame)
        local isUpper = setmetatable({}, {__mode = "k"})    -- pista -> si es el uppercut (el string.find se hace una vez por pista)
        local api = {}

        -- el remoto que usa CharacterHandler.Client para las teclas: Character.Communicate (RemoteEvent)
        local function findRemote(char)
            if not char then return nil end
            for _, name in ipairs({"Communicate", "Communicator"}) do
                local r = char:FindFirstChild(name)
                if r and r:IsA("BaseRemoteEvent") then return r end
            end
            for _, d in ipairs(char:GetDescendants()) do
                if (d.Name == "Communicate" or d.Name == "Communicator") and d:IsA("BaseRemoteEvent") then return d end
            end
            return nil
        end

        -- mismo paquete que manda el juego al hacer dash: {Key = Q, Dash = W, Goal = "KeyPress", MousePos = <CFrame de camara>, Tick = 1}
        function api.fire()
            local remote = findRemote(player.Character)
            if not remote then return false end
            local cam = workspace.CurrentCamera
            local args = {
                Dash = Enum.KeyCode.W,
                Key = Enum.KeyCode.Q,
                Goal = "KeyPress",
                MousePos = cam and cam.CFrame or CFrame.new(),
                Tick = 1,
            }
            return (pcall(function() remote:FireServer(args) end))
        end

        local function doJump()
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            local root = getRoot and getRoot()
            if not (hum and root and hum.Health > 0) then return end
            -- igual que Frog Jump: se fija la velocidad vertical (el juego puede bloquear el salto normal durante un ataque)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            hum.Jump = true
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(v.X, math.clamp(S.autoJumpPower or 50, 10, 200), v.Z)
        end

        local function onUppercut()
            local now = os.clock()
            if now - lastUpper < 0.25 then return end -- la misma animacion no cuenta dos veces
            lastUpper = now
            if S.autoDash and now - lastDash >= math.clamp(S.autoDashCooldown or 6, 0, 7) then
                lastDash = now -- se reserva ya: si llegan dos uppercuts seguidos no se dispara doble
                local d = math.max(S.autoDashDelay or 0, 0)
                task.spawn(function()
                    if d > 0 then task.wait(d) end
                    if not (running and isAlive()) then return end
                    if not api.fire() then lastDash = -1e9 end -- sin remoto no se gasta el cooldown
                end)
            end
            if S.autoJump then
                local d = math.max(S.autoJumpDelay or 0, 0)
                task.spawn(function()
                    if d > 0 then task.wait(d) end
                    if not (running and isAlive()) then return end
                    doJump()
                end)
            end
        end

        -- AnimationPlayed avisa al instante, pero NO salta si el juego reproduce el uppercut desde el servidor; por eso ademas
        -- cada frame se miran las pistas que suenan en tu Animator (una pista cuenta una vez cada vez que EMPIEZA a sonar).
        local function hookAnimator()
            local ch = player.Character
            -- camino rapido: mismo personaje y el Animator sigue vivo -> sin buscar Humanoid / Animator en cada frame
            if ch and ch == hookedChar and animator and animator.Parent then return animator end
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local an = hum and hum:FindFirstChildOfClass("Animator")
            hookedChar = an and ch or nil
            if an == animator then return an end
            if animConn then animConn:Disconnect() animConn = nil end
            animator = an
            if an then
                animConn = an.AnimationPlayed:Connect(function(tr)
                    local id = tr.Animation and tr.Animation.AnimationId or ""
                    if string.find(id, ANIM, 1, true) then onUppercut() end
                end)
            end
            return an
        end

        local function poll()
            if not (S.autoDash or S.autoJump) then
                if next(seen) then table.clear(seen) end
                return
            end
            local an = hookAnimator()
            if not an then return end
            local nowSet, fresh = spare, false
            table.clear(nowSet)
            for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                local match = isUpper[tr]
                if match == nil then
                    local id = tr.Animation and tr.Animation.AnimationId or ""
                    match = string.find(id, ANIM, 1, true) ~= nil
                    isUpper[tr] = match
                end
                if match then
                    nowSet[tr] = true
                    if not seen[tr] then fresh = true end
                end
            end
            spare = seen
            seen = nowSet
            if fresh then onUppercut() end
        end

        function api.stop()
            running = false
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            table.clear(conns)
            if animConn then animConn:Disconnect() animConn = nil end
            animator = nil
            hookedChar = nil
            seen = {}
        end

        local function start()
            if running then return end
            running = true
            seen = {}
            conns[#conns + 1] = RunService.Heartbeat:Connect(poll)
            -- un personaje nuevo trae otro Animator: se vuelve a enganchar en el siguiente sondeo
            conns[#conns + 1] = player.CharacterAdded:Connect(function()
                if animConn then animConn:Disconnect() animConn = nil end
                animator = nil
                seen = {}
            end)
        end

        -- aplica los ajustes actuales de la tab (se llama al cambiar un interruptor)
        function api.sync()
            local want = (S.autoDash or S.autoJump) and true or false
            if want and not running then start() end
            if not want and running then api.stop() end
        end

        return api
    end,
}
