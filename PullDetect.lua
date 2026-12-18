--[[
    PullDetect module  |  API 1  |  v1.0.0
    Decides WHEN the pull should start once your dash has locked a target. It replaces the old "Facing" box
    (a 1.5 stud box in front of you that looked at a single point of the target) with two checks that use speed:

      1) TRAJECTORY (closest approach)
         With your velocity and the target's velocity it computes the moment the two of you will be closest and how
         close that is. If that minimum distance is within S.pdReach and it happens within S.pdLead seconds (or you
         are already within reach) the pull starts. Passing by the side of the target now counts, and it fires a
         little BEFORE the closest point so the network delay does not make you late.

      2) SWEEP (Blockcast along the dash)
         Casts a box from you along your velocity RELATIVE to the target, long enough to cover the next frame plus
         S.pdLead seconds. If the box touches any part of the target, the pull starts at that exact impact. A fast
         dash can no longer jump over the target between two frames (2.3 studs per frame at 141 studs/s).
         The cast only looks at the target model, so walls never block it. Hitbox.lua colliders (children of the
         body parts) are part of the target model, so they are hit too.

    Modes (S.detectMode): "Trajectory", "Sweep", "Trajectory + Sweep". "Facing" is handled by the main script (this
    module is not even downloaded for it).

    ctx (main script): S, getRoot (function), getTargetPosition (function(model) -> Vector3), getDashVelocity (function).
    build(ctx) returns { check = function(target, dt, pos?) -> boolean, why, sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "1.0.0",
    build = function(ctx)
        local S = ctx.S
        local getRoot = ctx.getRoot
        local getTargetPosition = ctx.getTargetPosition
        local getDashVelocity = ctx.getDashVelocity or function() return nil end

        local api = {}

        local okBC, blockcast = pcall(function() return workspace.Blockcast end)
        if not okBC or type(blockcast) ~= "function" then blockcast = nil end

        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Include
        params.IgnoreWater = true
        params.RespectCanCollide = false -- cualquier parte del objetivo cuenta, aunque no colisione

        local lastTarget            -- el filtro solo se reasigna cuando cambia el objetivo (antes: una tabla nueva por frame)
        local sizeW, sizeV          -- la caja solo se recrea cuando cambia el ancho

        local function num(v, default)
            v = tonumber(v)
            if not v or v ~= v or v == math.huge or v == -math.huge then return default end
            return v
        end

        -- tu velocidad real; si la fisica aun no la refleja (dash por BodyVelocity / LinearVelocity) se lee del objeto
        local function myVelocity(root)
            local v = root.AssemblyLinearVelocity
            if v.Magnitude < 1 then
                local dv = getDashVelocity()
                if dv and dv.Parent then
                    local ok, val = pcall(function()
                        if dv:IsA("LinearVelocity") then return dv.VectorVelocity end
                        return dv.Velocity
                    end)
                    if ok and typeof(val) == "Vector3" then v = val end
                end
            end
            return v
        end

        -- r = posicion del objetivo respecto a ti, v = su velocidad respecto a la tuya
        -- r(t) = r + v t  ->  t* = -(r . v) / (v . v)   (instante de maximo acercamiento)
        local function trajectory(r, v, reach, lead)
            local d = r.Magnitude
            local vv = v:Dot(v)
            if vv < 1 then -- casi sin movimiento relativo (< 1 stud/s)
                return d <= reach
            end
            local t = -r:Dot(v) / vv
            if t <= 0 then
                -- ya pasaste el punto de maximo acercamiento: la distancia actual es la minima
                return d <= reach
            end
            local dmin = (r + v * t).Magnitude
            if dmin > reach then return false end
            -- el punto de maximo acercamiento esta a punto de llegar (o ya estas al alcance)
            return t <= lead or d <= reach
        end

        -- caja desde ti a lo largo de tu movimiento relativo; true si toca al objetivo
        local function sweep(root, target, rel, lead, dt, width)
            if not blockcast then return false end
            local speed = rel.Magnitude
            if speed < 1 then return false end
            local len = math.min(speed * (lead + dt), 60)
            if target ~= lastTarget then
                lastTarget = target
                params.FilterDescendantsInstances = {target}
            end
            if width ~= sizeW then
                sizeW = width
                sizeV = Vector3.new(width, 5, width)
            end
            local ok, res = pcall(blockcast, workspace, CFrame.new(root.Position), sizeV, (rel / speed) * len, params)
            return ok and res ~= nil
        end

        -- pos (opcional): la posicion del objetivo que el script principal ya calculo este frame (evita repetir el calculo)
        function api.check(target, dt, pos)
            local root = getRoot()
            if not root or not target then return false end
            local tRoot = target:FindFirstChild("HumanoidRootPart")
            local tPos = pos or getTargetPosition(target)
            if not tRoot or not tPos then return false end

            local mode = S.detectMode
            local useT = mode == "Trajectory" or mode == "Trajectory + Sweep"
            local useS = mode == "Sweep" or mode == "Trajectory + Sweep"

            local reach = math.max(num(S.pdReach, 3), 0.1)
            local lead = math.clamp(num(S.pdLead, 0.06), 0, 0.3)
            local width = math.max(num(S.pdSweepWidth, 4), 1)
            dt = math.clamp(num(dt, 1 / 60), 0, 0.1)

            local myV = myVelocity(root)
            local tV = tRoot.AssemblyLinearVelocity
            local rel = myV - tV                 -- tu movimiento visto desde el objetivo
            local r = tPos - root.Position

            if useT and trajectory(r, -rel, reach, lead) then return true, "trajectory" end
            if useS and sweep(root, target, rel, lead, dt, width) then return true, "sweep" end
            return false
        end

        -- el cargador comun los llama; aqui no hay nada que arrancar ni parar
        function api.sync() end
        function api.stop() lastTarget = nil end

        return api
    end,
}
