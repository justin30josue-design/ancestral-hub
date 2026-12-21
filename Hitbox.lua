--[[
    Hitbox module  |  API 1  |  v3.0.0
    Loaded automatically by the Prismatic Hub script when it opens (S.hitbox is ON by default; the Expander is OFF by default).

    Two independent features, each with its own switch in the hub (Settings > Hitbox):

    1) COLLIDERS (S.hitbox)  -  the original loop, unchanged:
        every 3 s, for every other player whose character is workspace[Name] and has no "CHECKER" inside:
            * a BoolValue named CHECKER is created in the character
            * every Part / MeshPart of that character gets a Part (same Size, same Position, Transparency 1)
              and a Weld (Part0 = the part, Part1 = the new Part), both parented to the part.
        (Players:GetPlayers(), own thread, properties set before parenting, work spread over frames, everything in pcall.)

    2) HITBOX EXPANDER (S.hbxOn)  -  makes the other players' parts bigger on YOUR screen (client side only):
        * Size (width / depth) and Height, Transparency, Color, Material and CanCollide are all adjustable.
        * Parts: HumanoidRootPart (default), Head and/or Torso (UpperTorso on R15).
        * Skip Teammates, Skip Dead and Max Distance (0 = unlimited) decide who gets expanded.
        * Update Every = frames between passes (1 = every frame). A property is only written when it differs, so a pass is cheap.
        * The ORIGINAL values of every part it touches are saved first and put back when you switch it off, when a player leaves
          the range / dies / is skipped, when you untick a part, and when the hub is unloaded.
        * It only changes what your own client sees and simulates: it works in games that check those parts on your side.

    ctx (main script): S, Players, RunService, getRoot (function), isAlive (function).
    build(ctx) returns { sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "3.0.0",
    build = function(ctx)
        local S = ctx.S
        local Players = ctx.Players
        local RunService = ctx.RunService or game:GetService("RunService")
        local getRoot = ctx.getRoot
        local isAlive = ctx.isAlive or function() return true end
        local lp = Players.LocalPlayer

        local INTERVAL = 3  -- segundos entre pasadas de los colliders (igual que el original)
        local BATCH = 10    -- colliders por frame; mas bajo = menos tirones, mas alto = termina antes

        local api = {}

        ------------------------------------------------------------------------------------------------
        -- 1) COLLIDERS (original)
        ------------------------------------------------------------------------------------------------
        local running = false
        local runId = 0

        local function alive(id)
            return running and id == runId and isAlive()
        end

        -- una parte: collider + weld, igual que el original
        local function addCollider(part)
            local collider = Instance.new("Part")
            collider.Size = part.Size
            collider.Position = part.Position
            collider.Transparency = 1
            local weld = Instance.new("Weld")
            weld.Part0 = part
            weld.Part1 = collider
            collider.Parent = part
            weld.Parent = part
        end

        local function processCharacter(char, id)
            local checker = Instance.new("BoolValue")
            checker.Name = "CHECKER"
            checker.Parent = char

            local n = 0
            for _, d in ipairs(char:GetDescendants()) do -- foto antes de crear nada: los colliders nuevos no se vuelven a recorrer
                if not alive(id) then return end
                if (d:IsA("Part") or d:IsA("MeshPart")) and d.Parent then
                    pcall(addCollider, d)
                    n += 1
                    if n % BATCH == 0 then task.wait() end -- reparte el trabajo entre frames
                end
            end
        end

        local function scan(id)
            for _, p in ipairs(Players:GetPlayers()) do
                if not alive(id) then return end
                if p ~= lp then
                    local char = workspace:FindFirstChild(p.Name)
                    if char and not char:FindFirstChild("CHECKER") then
                        pcall(processCharacter, char, id)
                    end
                end
            end
        end

        local function startColliders()
            if running then return end
            running = true
            runId += 1
            local id = runId
            task.spawn(function()
                while alive(id) do
                    task.wait(INTERVAL) -- primero espera, como el `while wait(3)` original: el hub termina de cargar antes
                    if not alive(id) then break end
                    pcall(scan, id)
                end
            end)
        end

        local function stopColliders()
            if not running then return end
            running = false
            runId += 1
        end

        ------------------------------------------------------------------------------------------------
        -- 2) HITBOX EXPANDER
        ------------------------------------------------------------------------------------------------
        local COLORS = {
            White = Color3.new(1, 1, 1),
            Red = Color3.fromRGB(255, 60, 60),
            Green = Color3.fromRGB(70, 230, 100),
            Blue = Color3.fromRGB(70, 130, 255),
            Purple = Color3.fromRGB(170, 90, 255),
            Yellow = Color3.fromRGB(255, 225, 70),
        }
        local MATERIALS = {
            Plastic = Enum.Material.Plastic,
            Neon = Enum.Material.Neon,
            ForceField = Enum.Material.ForceField,
        }

        local saved = setmetatable({}, {__mode = "k"}) -- parte -> valores ORIGINALES (se devuelven al apagar)
        local seen = {}  -- partes tocadas en esta pasada (reutilizada: nada que recoger por pasada)
        local list = {}
        local expConn = nil
        local expFrame = 0

        local function restorePart(part)
            local s = saved[part]
            saved[part] = nil
            if s and part.Parent then
                pcall(function()
                    part.Size = s.Size
                    part.Transparency = s.Transparency
                    part.Color = s.Color
                    part.Material = s.Material
                    part.CanCollide = s.CanCollide
                end)
            end
        end

        local function restoreAll()
            for part in pairs(saved) do restorePart(part) end
        end

        -- partes elegidas de un personaje (Parts en el panel)
        local function pickParts(char, out)
            local want = S.hbxParts
            if type(want) ~= "table" then want = {HumanoidRootPart = true} end
            if want.HumanoidRootPart then
                local p = char:FindFirstChild("HumanoidRootPart")
                if p and p:IsA("BasePart") then out[#out + 1] = p end
            end
            if want.Head then
                local p = char:FindFirstChild("Head")
                if p and p:IsA("BasePart") then out[#out + 1] = p end
            end
            if want.Torso then
                local p = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                if p and p:IsA("BasePart") then out[#out + 1] = p end
            end
        end

        local function applyTo(part, size, tr, color, mat, cc)
            if not saved[part] then
                saved[part] = {
                    Size = part.Size, Transparency = part.Transparency, Color = part.Color,
                    Material = part.Material, CanCollide = part.CanCollide,
                }
            end
            -- solo se escribe lo que cambia: una pasada sin cambios no toca ninguna propiedad
            if part.Size ~= size then part.Size = size end
            if part.Transparency ~= tr then part.Transparency = tr end
            if part.Color ~= color then part.Color = color end
            if part.Material ~= mat then part.Material = mat end
            if part.CanCollide ~= cc then part.CanCollide = cc end
        end

        local function expandPass()
            local w = math.clamp(tonumber(S.hbxSize) or 30, 1, 200)
            local h = math.clamp(tonumber(S.hbxHeight) or 30, 1, 200)
            local size = Vector3.new(w, h, w)
            local tr = math.clamp(tonumber(S.hbxTransparency) or 1, 0, 1)
            local color = COLORS[S.hbxColor] or COLORS.White
            local mat = MATERIALS[S.hbxMaterial] or Enum.Material.Plastic
            local cc = S.hbxCanCollide == true
            local range = tonumber(S.hbxRange) or 0
            local me = getRoot and getRoot()
            local myPos = me and me.Position

            table.clear(seen)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= lp then
                    local char = p.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local ok = true
                        if S.hbxTeamCheck and lp.Team ~= nil and p.Team == lp.Team then ok = false end
                        if ok and S.hbxSkipDead ~= false then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum and hum.Health <= 0 then ok = false end
                        end
                        if ok and range > 0 and myPos then
                            -- distancia al centro REAL (si el HRP ya esta agrandado, su posicion sigue siendo el centro)
                            if (hrp.Position - myPos).Magnitude > range then ok = false end
                        end
                        if ok then
                            table.clear(list)
                            pickParts(char, list)
                            for i = 1, #list do
                                local part = list[i]
                                seen[part] = true
                                applyTo(part, size, tr, color, mat, cc)
                            end
                        end
                    end
                end
            end
            -- lo que ya no toca (fuera de rango, muerto, equipo, parte desmarcada): vuelve a como estaba
            for part in pairs(saved) do
                if not seen[part] then restorePart(part) end
            end
        end

        local function stopExpander()
            if expConn then
                expConn:Disconnect()
                expConn = nil
            end
            restoreAll()
        end

        local function startExpander()
            if expConn then return end
            expFrame = 0
            local okS, sig = pcall(function() return RunService.PreSimulation end)
            if not okS or not sig then sig = RunService.Heartbeat end
            expConn = sig:Connect(function()
                if not isAlive() then
                    stopExpander()
                    return
                end
                expFrame += 1
                if expFrame >= math.max(1, math.floor(tonumber(S.hbxRate) or 2)) then
                    expFrame = 0
                    pcall(expandPass)
                end
            end)
        end

        ------------------------------------------------------------------------------------------------
        function api.stop()
            stopColliders()
            stopExpander()
        end

        -- aplica los interruptores actuales (S.hitbox = colliders, S.hbxOn = Hitbox Expander)
        function api.sync()
            if S.hitbox then startColliders() else stopColliders() end
            if S.hbxOn then startExpander() else stopExpander() end
        end

        return api
    end,
}
