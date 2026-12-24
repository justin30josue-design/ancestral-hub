--[[
    PivotEditor module  |  API 1  |  v1.0.0

    Editor 3D (estilo Blender) para colocar el punto del Ego Pivot: un ViewportFrame gris con cuadricula, un cuerpo de referencia
    (el objetivo), tu silueta en el punto donde quedarias, el anillo del Pivot Range y un circulo que se mueve con los studs.
    El script principal solo lo abre; todo lo demas vive aqui.

    ctx: S, UserInputService, RunService, saveSettings, isAlive, state ({want = bool}),
         goalFor(model) -> meta del pull sobre ese cuerpo (misma formula que usa el pull), refresh(), onOpen(), onClose().
    build(ctx) devuelve { sync = function, stop = function }.
]]
return {
    API = 1,
    Version = "1.0.0",
    build = function(ctx)
        local S = ctx.S
        local UIS = ctx.UserInputService
        local RunService = ctx.RunService
        local state = ctx.state
        local isAlive = ctx.isAlive or function() return true end

        local TEXT = {
            English = {
                title = "Pivot Editor", back = "Behind", front = "Front", side = "Side", top = "Top", persp = "3D",
                body = "Body", torso = "Torso", move = "Move pivot", near = "Closer", far = "Farther",
                range = "Pivot Range", clear = "Height Clearance", sideAxis = "Side", upAxis = "Up", frontAxis = "Front",
                floor = "Height from floor", hint = "Drag the circle to move it. Drag the background to rotate.",
            },
            Spanish = {
                title = "Editor de pivot", back = "Detrás", front = "Frente", side = "Lado", top = "Arriba", persp = "3D",
                body = "Cuerpo", torso = "Torso", move = "Mover pivot", near = "Acercar", far = "Alejar",
                range = "Rango del pivot", clear = "Height Clearance", sideAxis = "Lado", upAxis = "Altura", frontAxis = "Frente",
                floor = "Altura desde el suelo", hint = "Arrastra el círculo para moverlo. Arrastra el fondo para girar.",
            },
        }
        local function T(key)
            local lang = TEXT[S.language] or TEXT.English
            return lang[key] or key
        end

        local rgb = Color3.fromRGB
        local ORANGE, BLUE, PANEL, BUTTON, WHITE = rgb(255, 150, 20), rgb(80, 150, 255), rgb(36, 36, 36), rgb(66, 66, 66), rgb(230, 230, 230)
        local FOV = 40
        local VIEW_W, VIEW_H = 428, 372

        local gui, viewport, camera, marker, readout, floorText, rangeValue, clearValue
        local conns = {}
        local cam = {yaw = 35, pitch = 18, dist = 18, focus = Vector3.new(0, 4, 0)}
        local scene = {}
        local drag, holdToken = nil, 0
        local dirty, lastDraw = true, 0

        local function make(class, props, parent)
            local inst = Instance.new(class)
            for k, v in pairs(props) do inst[k] = v end
            inst.Parent = parent
            return inst
        end

        local function connect(signal, fn)
            conns[#conns + 1] = signal:Connect(fn)
        end

        local function round1(v) return math.floor(v * 10 + 0.5) / 10 end

        local function value(key, default) return tonumber(S[key]) or default end

        local LIMITS = {pivotX = {-4, 4}, pivotY = {-4, 4}, pivotZ = {-4, 4}, pivotRange = {0.1, 2}, heightClearance = {0, 4}}

        local function set(key, v)
            v = math.clamp(round1(v), LIMITS[key][1], LIMITS[key][2])
            if S[key] == v then return end
            S[key] = v
            dirty = true
            ctx.saveSettings()
            if ctx.refresh then pcall(ctx.refresh) end
        end

        local function bump(key, delta) set(key, value(key, 0) + delta) end

        -- -----------------------------------------------------------
        -- camara
        -- -----------------------------------------------------------
        local function cameraCF()
            local yaw, pitch = math.rad(cam.yaw), math.rad(cam.pitch)
            local offset = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
            return CFrame.lookAt(cam.focus + offset * cam.dist, cam.focus)
        end

        -- punto del mundo -> posicion (0..1) dentro del visor
        local function project(cf, point)
            local rel = cf:PointToObjectSpace(point)
            if rel.Z > -0.1 then return nil end
            local t = math.tan(math.rad(FOV) / 2)
            local x = rel.X / (-rel.Z * t * (VIEW_W / VIEW_H))
            local y = rel.Y / (-rel.Z * t)
            return (x + 1) / 2, (1 - y) / 2
        end

        -- -----------------------------------------------------------
        -- escena
        -- -----------------------------------------------------------
        local function part(parent, name, size, position, color, transparency)
            return make("Part", {
                Name = name, Size = size, CFrame = CFrame.new(position), Color = color, Transparency = transparency or 0,
                Anchored = true, Material = Enum.Material.SmoothPlastic,
                TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
            }, parent)
        end

        -- cuerpo R6 completo; `root` = posicion del HumanoidRootPart (pies en root.Y - 3). Mira hacia -Z.
        local BODY = {
            {"Torso", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0)},
            {"Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 1.6, 0)},
            {"Left Arm", Vector3.new(0.95, 2, 0.95), Vector3.new(-1.5, 0, 0)},
            {"Right Arm", Vector3.new(0.95, 2, 0.95), Vector3.new(1.5, 0, 0)},
            {"Left Leg", Vector3.new(0.95, 2, 0.95), Vector3.new(-0.5, -2, 0)},
            {"Right Leg", Vector3.new(0.95, 2, 0.95), Vector3.new(0.5, -2, 0)},
            {"Nose", Vector3.new(0.25, 0.25, 0.3), Vector3.new(0, 1.55, -0.7)},
        }

        local function buildBody(name, root, color, transparency)
            local model = make("Model", {Name = name}, viewport)
            local parts = {}
            for _, b in ipairs(BODY) do
                local c = (b[1] == "Nose") and rgb(40, 40, 40) or color
                parts[#parts + 1] = {p = part(model, b[1], b[2], root + b[3], c, transparency), offset = b[3]}
            end
            local hrp = part(model, "HumanoidRootPart", Vector3.new(2, 2, 1), root, color, 1)
            parts[#parts + 1] = {p = hrp, offset = Vector3.zero}
            return model, parts
        end

        local function segment(p, a, b, thickness)
            local length = (b - a).Magnitude
            p.Size = Vector3.new(thickness, thickness, math.max(length, 0.01))
            p.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
        end

        local function buildScene()
            for i = -6, 6 do
                local axis = i == 0
                part(viewport, "GridX", Vector3.new(12, 0.02, axis and 0.06 or 0.025), Vector3.new(0, 0, i), axis and rgb(205, 70, 90) or rgb(92, 92, 92))
                part(viewport, "GridZ", Vector3.new(axis and 0.06 or 0.025, 0.02, 12), Vector3.new(i, 0.001, 0), axis and rgb(120, 190, 60) or rgb(92, 92, 92))
            end
            scene.target = buildBody("Target", Vector3.new(0, 3, 0), rgb(165, 165, 165), 0)
            scene.target:FindFirstChild("Torso").Color = rgb(200, 140, 90)
            scene.ghost, scene.ghostParts = buildBody("Ghost", Vector3.new(0, 7, 0), BLUE, 0.65)
            scene.goal = part(viewport, "Goal", Vector3.new(0.18, 0.18, 0.18), Vector3.zero, WHITE)
            scene.height = part(viewport, "Height", Vector3.new(0.05, 0.05, 1), Vector3.zero, BLUE)
            scene.link = part(viewport, "Link", Vector3.new(0.05, 0.05, 1), Vector3.zero, ORANGE)
            scene.ring = {}
            for i = 1, 36 do
                scene.ring[i] = part(viewport, "Ring", Vector3.new(0.05, 0.05, 0.1), Vector3.zero, ORANGE)
            end
        end

        -- meta del pull sobre el cuerpo de referencia (la calcula el script principal) y punto del pivot
        local function points()
            local ok, goal = pcall(ctx.goalFor, scene.target)
            if not ok or typeof(goal) ~= "Vector3" then goal = Vector3.new(0, 6, 0) end
            -- X = a la derecha del objetivo, Y = arriba, Z = delante del objetivo (el mira hacia -Z)
            local pivot = goal + Vector3.new(value("pivotX", 0), value("pivotY", 0), -value("pivotZ", 0))
            return goal, pivot
        end

        local function draw()
            dirty = false
            local goal, pivot = points()
            local cf = cameraCF()
            camera.CFrame = cf

            scene.goal.CFrame = CFrame.new(goal)
            for _, e in ipairs(scene.ghostParts) do e.p.CFrame = CFrame.new(pivot + e.offset) end

            local r = math.clamp(value("pivotRange", 1), 0.1, 2)
            local n = #scene.ring
            for i, p in ipairs(scene.ring) do
                local a, b = (i - 1) / n * math.pi * 2, i / n * math.pi * 2
                segment(p, goal + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), goal + Vector3.new(math.cos(b) * r, 0, math.sin(b) * r), 0.05)
            end
            segment(scene.height, Vector3.new(pivot.X, 0, pivot.Z), pivot, 0.05)
            segment(scene.link, goal, pivot, 0.05)

            local x, y = project(cf, pivot)
            marker.Visible = x ~= nil
            if x then marker.Position = UDim2.fromScale(x, y) end

            readout.Text = string.format("%s %+.1f   %s %+.1f   %s %+.1f", T("sideAxis"), value("pivotX", 0),
                T("upAxis"), value("pivotY", 0), T("frontAxis"), value("pivotZ", 0))
            floorText.Text = string.format("%s: %.1f studs", T("floor"), pivot.Y)
            rangeValue.Text = string.format("%.1f", r)
            clearValue.Text = string.format("%.1f", value("heightClearance", 0))
        end

        -- -----------------------------------------------------------
        -- controles relativos a la pantalla
        -- -----------------------------------------------------------
        -- eje horizontal dominante de un vector del mundo -> (ajuste, signo)
        local function axisOf(v)
            if math.abs(v.X) >= math.abs(v.Z) then return "pivotX", v.X >= 0 and 1 or -1 end
            return "pivotZ", v.Z >= 0 and -1 or 1
        end

        -- dx: derecha/izquierda en pantalla; dy: arriba/abajo en pantalla (en la vista Arriba, "arriba" es horizontal)
        local function nudge(dx, dy)
            local cf = cameraCF()
            if dx ~= 0 then
                local key, sign = axisOf(cf.RightVector)
                bump(key, 0.1 * dx * sign)
            end
            if dy ~= 0 then
                if cam.pitch > 60 then
                    local key, sign = axisOf(cf.UpVector)
                    bump(key, 0.1 * dy * sign)
                else
                    bump("pivotY", 0.1 * dy)
                end
            end
        end

        local function depth(d) -- d = 1 aleja de la camara, -1 acerca
            if cam.pitch > 60 then
                bump("pivotY", -0.1 * d)
            else
                local key, sign = axisOf(cameraCF().LookVector)
                bump(key, 0.1 * d * sign)
            end
        end

        local function setView(yaw, pitch)
            cam.yaw, cam.pitch = yaw, pitch
            dirty = true
        end

        local function zoomBody()
            cam.focus, cam.dist = Vector3.new(0, 4, 0), 19
            dirty = true
        end

        local function zoomTorso()
            local _, pivot = points()
            local torso = Vector3.new(0, 3, 0)
            cam.focus = torso:Lerp(pivot, 0.5)
            cam.dist = 7 + (pivot - torso).Magnitude
            dirty = true
        end

        -- -----------------------------------------------------------
        -- interfaz
        -- -----------------------------------------------------------
        local function isPress(input)
            return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
        end

        local function label(parent, text, x, y, w, h, size, align)
            return make("TextLabel", {
                Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, TextSize = size or 13, TextColor3 = WHITE, TextWrapped = true,
                TextXAlignment = align or Enum.TextXAlignment.Center,
            }, parent)
        end

        -- hold = true: mantener pulsado repite
        local function button(parent, text, x, y, w, h, fn, hold)
            local b = make("TextButton", {
                Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = BUTTON,
                BorderSizePixel = 0, AutoButtonColor = true, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = WHITE,
            }, parent)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, b)
            if not hold then
                connect(b.Activated, fn)
                return b
            end
            connect(b.InputBegan, function(input)
                if not isPress(input) then return end
                holdToken += 1
                local mine = holdToken
                fn()
                task.spawn(function()
                    task.wait(0.35)
                    while holdToken == mine and gui and isAlive() do
                        fn()
                        task.wait(0.08)
                    end
                end)
            end)
            connect(b.InputEnded, function(input)
                if isPress(input) then holdToken += 1 end
            end)
            connect(b.MouseLeave, function() holdToken += 1 end)
            return b
        end

        local function stepper(parent, title, y, key, default)
            label(parent, title, 444, y, 208, 18, 13)
            button(parent, "−", 444, y + 20, 56, 30, function() set(key, value(key, default) - 0.1) end, true)
            local v = label(parent, "", 500, y + 20, 96, 30, 16)
            button(parent, "+", 596, y + 20, 56, 30, function() set(key, value(key, default) + 0.1) end, true)
            return v
        end

        local function close(silent)
            if not gui then return end
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            table.clear(conns)
            holdToken += 1
            drag = nil
            pcall(function() gui:Destroy() end)
            gui = nil
            if not silent and ctx.onClose then pcall(ctx.onClose) end
        end

        local function open()
            if gui then return end
            gui = make("ScreenGui", {Name = "PrismaticPivotEditor", ResetOnSpawn = false, IgnoreGuiInset = true,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000002}, nil)
            if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) or not gui.Parent then
                gui.Parent = ctx.Players.LocalPlayer:WaitForChild("PlayerGui")
            end

            local window = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(660, 420), BackgroundColor3 = PANEL, BorderSizePixel = 0, Active = true}, gui)
            make("UICorner", {CornerRadius = UDim.new(0, 10)}, window)
            local scale = make("UIScale", {}, window)
            local screen = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
            if screen then scale.Scale = math.min(1.2, screen.X * 0.96 / 660, screen.Y * 0.92 / 420) end

            label(window, T("title"), 12, 6, 300, 28, 15, Enum.TextXAlignment.Left)
            button(window, "X", 620, 7, 32, 26, function() close(false) end)

            viewport = make("ViewportFrame", {Position = UDim2.fromOffset(8, 40), Size = UDim2.fromOffset(VIEW_W, VIEW_H),
                BackgroundColor3 = rgb(61, 61, 61), BorderSizePixel = 0, ClipsDescendants = true, Active = true,
                Ambient = rgb(150, 150, 150), LightColor = rgb(200, 200, 200), LightDirection = Vector3.new(-1, -2, -1)}, window)
            camera = make("Camera", {FieldOfView = FOV}, viewport)
            viewport.CurrentCamera = camera
            buildScene()

            -- capa 2D encima del visor: el circulo y los botones de vista
            local overlay = make("Frame", {Position = viewport.Position, Size = viewport.Size, BackgroundTransparency = 1,
                ClipsDescendants = true, ZIndex = 2}, window)

            marker = make("TextButton", {Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(40, 40),
                BackgroundTransparency = 1, ZIndex = 3}, overlay)
            local ring = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, marker)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
            make("UIStroke", {Color = ORANGE, Thickness = 3}, ring)
            local dot = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(5, 5), BackgroundColor3 = WHITE, BorderSizePixel = 0}, marker)
            make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)

            local views = {{"back", 0, 6}, {"front", 180, 6}, {"side", 90, 6}, {"top", 0, 89}, {"persp", 35, 18}}
            for i, v in ipairs(views) do
                button(overlay, T(v[1]), 6 + (i - 1) * 66, 6, 62, 26, function() setView(v[2], v[3]) end)
            end
            button(overlay, T("body"), 6, VIEW_H - 32, 70, 26, zoomBody)
            button(overlay, T("torso"), 80, VIEW_H - 32, 70, 26, zoomTorso)
            button(overlay, "−", VIEW_W - 72, VIEW_H - 32, 30, 26, function() cam.dist = math.min(cam.dist * 1.15, 40) dirty = true end, true)
            button(overlay, "+", VIEW_W - 38, VIEW_H - 32, 30, 26, function() cam.dist = math.max(cam.dist / 1.15, 4) dirty = true end, true)
            floorText = label(overlay, "", 8, VIEW_H - 54, 300, 18, 12, Enum.TextXAlignment.Left)

            -- panel derecho
            label(window, T("move"), 444, 40, 208, 18, 13)
            local pad = {
                {"↖", -1, 1}, {"↑", 0, 1}, {"↗", 1, 1},
                {"←", -1, 0}, {"⟳", 0, 0}, {"→", 1, 0},
                {"↙", -1, -1}, {"↓", 0, -1}, {"↘", 1, -1},
            }
            for i, p in ipairs(pad) do
                local x, y = 444 + ((i - 1) % 3) * 44, 62 + math.floor((i - 1) / 3) * 40
                if p[2] == 0 and p[3] == 0 then
                    button(window, p[1], x, y, 40, 36, function() set("pivotX", 0) set("pivotY", 0) set("pivotZ", 0) end)
                else
                    button(window, p[1], x, y, 40, 36, function() nudge(p[2], p[3]) end, true)
                end
            end
            button(window, T("far"), 580, 62, 72, 56, function() depth(1) end, true)
            button(window, T("near"), 580, 122, 72, 56, function() depth(-1) end, true)
            readout = label(window, "", 444, 184, 208, 34, 12)

            rangeValue = stepper(window, T("range"), 224, "pivotRange", 1)
            clearValue = stepper(window, T("clear"), 284, "heightClearance", 0)
            label(window, T("hint"), 444, 352, 208, 56, 12)

            -- arrastrar: el circulo mueve el pivot, el fondo gira la camara
            connect(marker.InputBegan, function(input)
                if not isPress(input) then return end
                drag = {mode = "pivot", input = input, start = input.Position,
                    x = value("pivotX", 0), y = value("pivotY", 0), z = value("pivotZ", 0)}
            end)
            connect(viewport.InputBegan, function(input)
                if not isPress(input) or (drag and drag.input == input) then return end
                drag = {mode = "orbit", input = input, start = input.Position, yaw = cam.yaw, pitch = cam.pitch}
            end)
            connect(UIS.InputChanged, function(input)
                if not drag then return end
                local mouse = drag.input.UserInputType == Enum.UserInputType.MouseButton1
                    and input.UserInputType == Enum.UserInputType.MouseMovement
                if input ~= drag.input and not mouse then return end
                local d = input.Position - drag.start
                if drag.mode == "orbit" then
                    cam.yaw = drag.yaw - d.X * 0.4
                    cam.pitch = math.clamp(drag.pitch + d.Y * 0.4, -10, 89)
                    dirty = true
                else
                    local cf = cameraCF()
                    local _, pivot = points()
                    local height = math.max(viewport.AbsoluteSize.Y, 1)
                    local perPixel = 2 * (cf.Position - pivot).Magnitude * math.tan(math.rad(FOV) / 2) / height
                    local move = cf.RightVector * (d.X * perPixel) - cf.UpVector * (d.Y * perPixel)
                    set("pivotX", drag.x + move.X)
                    set("pivotY", drag.y + move.Y)
                    set("pivotZ", drag.z - move.Z)
                end
            end)
            connect(UIS.InputChanged, function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
                local m = UIS:GetMouseLocation()
                local p, s = viewport.AbsolutePosition, viewport.AbsoluteSize
                local inset = game:GetService("GuiService"):GetGuiInset()
                local x, y = m.X - p.X, m.Y - inset.Y - p.Y
                if x < 0 or y < 0 or x > s.X or y > s.Y then return end
                cam.dist = math.clamp(cam.dist * (input.Position.Z > 0 and 0.87 or 1.15), 4, 40)
                dirty = true
            end)
            connect(UIS.InputEnded, function(input)
                local mouseUp = input.UserInputType == Enum.UserInputType.MouseButton1
                if drag and (input == drag.input or (mouseUp and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
                    drag = nil
                end
                if isPress(input) then holdToken += 1 end
            end)
            -- repinta si algo cambio; cada 0.25 s tambien, por si cambiaste modo / Target / Land On Top desde el panel
            connect(RunService.Heartbeat, function()
                if dirty or os.clock() - lastDraw > 0.25 then
                    lastDraw = os.clock()
                    draw()
                end
            end)

            zoomBody()
            draw()
            if ctx.onOpen then pcall(ctx.onOpen) end
        end

        local api = {}

        function api.sync()
            if state.want then
                state.want = false
                local ok, err = pcall(open)
                if not ok then
                    close(true)
                    warn("[Prismatic Hub] Pivot Editor: " .. tostring(err))
                    if ctx.notify then ctx.notify("Pivot Editor", "Could not open the editor (see console)", {Kind = "warn", Duration = 4}) end
                end
            end
        end

        function api.stop()
            close(true)
        end

        return api
    end,
}
