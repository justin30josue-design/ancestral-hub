--[[
    Hitbox module  |  API 1  |  v2.0.0
    Loaded automatically by the Prismatic Hub script when it opens (S.hitbox is ON by default).

    The logic is EXACTLY the original loop, nothing added and nothing removed:
        every 3 s, for every other player whose character is workspace[Name] and has no "CHECKER" inside:
            * a BoolValue named CHECKER is created in the character
            * every Part / MeshPart of that character gets a Part (same Size, same Position, Transparency 1)
              and a Weld (Part0 = the part, Part1 = the new Part), both parented to the part.

    What changed is only HOW it runs, to stop the lag:
      * Players:GetPlayers() instead of game.Players:GetDescendants(): the old call walked every Backpack, PlayerGui and
        every descendant of the Players service every 3 s just to find the Player objects.
      * Runs in its own thread (task.spawn + task.wait): it can never block the hub or the rest of the script.
      * Properties are set BEFORE parenting (Size, Position, Transparency, Part0, Part1), so each new instance is
        replicated / recalculated once instead of once per property.
      * The work is spread over frames (BATCH colliders, then one frame of rest) instead of building a whole
        character (15-20 parts, up to 40 instances) in a single frame when someone joins or respawns.
      * Every step is wrapped in pcall: a character that is destroyed in the middle of the work never stops the loop.

    ctx (main script): S (hitbox), Players, isAlive (function).
    build(ctx) returns { sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "2.0.0",
    build = function(ctx)
        local S = ctx.S
        local Players = ctx.Players
        local isAlive = ctx.isAlive or function() return true end
        local lp = Players.LocalPlayer

        local INTERVAL = 3  -- segundos entre pasadas (igual que el original)
        local BATCH = 10    -- colliders por frame; mas bajo = menos tirones, mas alto = termina antes

        local api = {}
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

        local function start()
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

        function api.stop()
            if not running then return end
            running = false
            runId += 1
        end

        -- aplica el interruptor actual (S.hitbox)
        function api.sync()
            local want = S.hitbox and true or false
            if want and not running then start() end
            if not want and running then api.stop() end
        end

        return api
    end,
}
