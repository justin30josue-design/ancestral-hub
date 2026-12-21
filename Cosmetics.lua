--[[
    Cosmetics.lua  |  Prismatic Hub: cosmeticos del avatar (solo en TU cliente, nadie mas los ve)
    Modulo que carga el script principal bajo demanda (cuando enciendes Headless o Korblox, o al arrancar si ya estaban encendidos).

    Que ofrece:
        engine.sync()   aplica o quita cada cosmetico segun S.headless / S.korblox (se puede llamar las veces que quieras)
        engine.stop()   quita todo, restaura las piezas ocultas y desconecta los eventos (se llama al cerrar el script)
    Al reaparecer el personaje se vuelven a aplicar solos.

    Lo que recibe del script (build(env)):  env.S (ajustes), env.Players
    Credito Korblox: ozashub / Boog X
]]
local M = {API = 1}

function M.build(env)
    local S = env.S
    local player = env.Players.LocalPlayer
    local engine = {}
    local alive = true

    local headlessHidden, korbloxHidden, korbloxLeg = {}, {}, nil

    -- oculta una pieza guardando su transparencia original para poder devolverla
    local function hidePart(tbl, inst)
        if tbl[inst] == nil then tbl[inst] = inst.Transparency end
        inst.Transparency = 1
    end
    local function restoreHidden(tbl)
        for inst, old in pairs(tbl) do
            if inst.Parent then inst.Transparency = old end
            tbl[inst] = nil
        end
    end

    local function setHeadless(on)
        restoreHidden(headlessHidden)
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        if not (on and head) then return end
        hidePart(headlessHidden, head)
        for _, d in ipairs(head:GetChildren()) do
            if d:IsA("Decal") then hidePart(headlessHidden, d) end
        end
    end

    local function setKorblox(on)
        if korbloxLeg then korbloxLeg:Destroy() korbloxLeg = nil end
        restoreHidden(korbloxHidden)
        local char = player.Character
        if not (on and char) then return end
        local anchor = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg")
        if not anchor then return end
        for _, name in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg"}) do
            local p = char:FindFirstChild(name)
            if p then hidePart(korbloxHidden, p) end
        end
        local leg = Instance.new("Part")
        leg.Name = "EgoKorbloxLeg" -- el script principal ignora esta pieza en el noclip
        leg.Size = anchor.Size
        leg.CanCollide = false
        leg.Massless = true
        leg.Color = Color3.fromRGB(15, 15, 15)
        leg.CFrame = anchor.CFrame
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://101851696"
        mesh.TextureId = "rbxassetid://101851254"
        mesh.Parent = leg
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1 = anchor, leg
        weld.Parent = leg
        leg.Parent = char
        korbloxLeg = leg
    end

    function engine.sync()
        if not alive then return end
        setHeadless(S.headless == true)
        setKorblox(S.korblox == true)
    end

    -- personaje nuevo: las piezas viejas ya no existen, se vacian las tablas y se vuelve a aplicar
    local respawn = player.CharacterAdded:Connect(function()
        table.clear(headlessHidden)
        table.clear(korbloxHidden)
        korbloxLeg = nil
        if not (S.headless or S.korblox) then return end
        task.wait(0.8) -- espera a que el avatar termine de cargar
        if alive then engine.sync() end
    end)

    function engine.stop()
        if not alive then return end
        alive = false
        respawn:Disconnect()
        pcall(setHeadless, false)
        pcall(setKorblox, false)
    end

    return engine
end

return M
