--[[
    Fonts.lua  |  Prismatic Hub: motor de fuentes (Javier Font)
    Descarga las fuentes .ttf/.otf de GitHub a la carpeta del executor y las aplica a la interfaz del juego.
    Modulo bajo demanda: el script principal lo carga al arrancar si Enable Fonts esta encendido, o en el momento en que lo enciendes.
    Si no se puede descargar, el script avisa y todo lo demas sigue funcionando.

    Lo que recibe del script (build(env)):
        env.S (ajustes: fontsEnabled, fontSelected, fontSize), env.Players, env.saveSettings, env.httpRequest, env.isAlive,
        env.Fonts = la tabla del script: rowRefreshers, status, statusLabel y onChange son del script; el motor le pone
                    list, byId, active, current y las funciones (applyCurrent, stop, rescan, restart, boot...).
    Devuelve engine = {sync, stop}:  sync() arranca / reaplica segun S.fontsEnabled   stop() restaura todo (al cerrar el script)
]]
local M = {API = 1}

function M.build(env)
    local S, Players, saveSettings, httpRequest = env.S, env.Players, env.saveSettings, env.httpRequest
    local HttpService = game:GetService("HttpService")
    local CoreGui = game:GetService("CoreGui")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer
    local function isAlive() return env.isAlive() end

    local Fonts = env.Fonts -- tabla del script (ya trae rowRefreshers / status / statusLabel / onChange); el motor le pone sus funciones
    Fonts.ROOT = "Javier Font"
    Fonts.REPO = "https://github.com/justin30josue-design/Fonts/tree/main/Fonts"
    Fonts.list, Fonts.byId, Fonts.faces = {}, {}, {}
    Fonts.originals, Fonts.hooks = {}, {}
    Fonts.current, Fonts.active, Fonts.busy, Fonts.token = nil, false, false, 0
    Fonts.appliedFace = nil
    Fonts.CACHE = Fonts.ROOT .. "/Cache"

    do
        local ga = (type(getcustomasset) == "function" and getcustomasset)
            or (type(getsynasset) == "function" and getsynasset) or nil
        Fonts.getAsset = ga
        Fonts.supported = ga ~= nil
            and type(makefolder) == "function" and type(isfolder) == "function"
            and type(listfiles) == "function" and type(writefile) == "function"
    end

    function Fonts.setStatus(t)
        Fonts.status = t
        if Fonts.statusLabel and Fonts.statusLabel.Parent then Fonts.statusLabel.Text = t end
    end

    function Fonts.ensure(path)
        pcall(function() if not isfolder(path) then makefolder(path) end end)
    end

    function Fonts.setup()
        if not Fonts.supported then return end
        Fonts.ensure(Fonts.ROOT)
        Fonts.ensure(Fonts.CACHE)
    end

    function Fonts.isFontName(name)
        local ext = tostring(name):lower():match("%.(%w+)$")
        return ext == "ttf" or ext == "otf"
    end

    function Fonts.displayName(file)
        return (tostring(file):gsub("%.[^%.]+$", ""))
    end

    function Fonts.urlEncode(p)
        return (p:gsub("[^%w%-%._~/]", function(c) return string.format("%%%02X", string.byte(c)) end))
    end

    function Fonts.http(url)
        local req = httpRequest or (fluxus and fluxus.request)
        if req then
            local ok, res = pcall(req, {Url = url, Method = "GET", Headers = {["User-Agent"] = "JavierFont"}})
            if ok and type(res) == "table" then
                local code = res.StatusCode or res.status_code
                if res.Success ~= false and (code == nil or code == 200) and type(res.Body) == "string" then
                    return res.Body
                end
                return nil, "HTTP " .. tostring(code)
            end
        end
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" then return body end
        return nil, "no connection"
    end

    function Fonts.looksLikeFont(body)
        if #body < 1000 then return false end
        local h = body:sub(1, 4)
        return h == "\0\1\0\0" or h == "true" or h == "OTTO" or h == "ttcf"
    end

    function Fonts.download(url, fileName)
        local body, err = Fonts.http(url)
        if not body then return false, err or "download failed" end
        if not Fonts.looksLikeFont(body) then return false, "not a valid .ttf/.otf" end
        local ok, werr = pcall(writefile, Fonts.ROOT .. "/" .. fileName, body)
        if not ok then return false, tostring(werr) end
        return true
    end

    function Fonts.parseRepo(str)
        str = tostring(str or ""):gsub("^https?://github%.com/", ""):gsub("%.git$", ""):gsub("/+$", "")
        local parts = {}
        for seg in str:gmatch("[^/]+") do parts[#parts + 1] = seg end
        if #parts < 2 then return nil end
        local branch, startIdx = nil, 3
        if parts[3] == "tree" or parts[3] == "blob" then
            branch, startIdx = parts[4], 5
        end
        local pathParts = {}
        for i = startIdx, #parts do pathParts[#pathParts + 1] = parts[i] end
        return parts[1], parts[2], branch, table.concat(pathParts, "/")
    end

    function Fonts.listViaApi(user, repo, branch, path)
        local api = "https://api.github.com/repos/" .. user .. "/" .. repo .. "/contents"
        if path ~= "" then api = api .. "/" .. Fonts.urlEncode(path) end
        if branch then api = api .. "?ref=" .. branch end
        local body, err = Fonts.http(api)
        if not body then return nil, err end
        local ok, list = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(list) ~= "table" then return nil, "invalid response" end
        if list.message then return nil, tostring(list.message) end
        local out = {}
        for _, item in ipairs(list) do
            if item.type == "file" and item.download_url and Fonts.isFontName(item.name) then
                out[#out + 1] = {name = item.name, urls = {item.download_url}}
            end
        end
        return out
    end

    function Fonts.listViaJsd(user, repo, branch, path)
        local branches = branch and {branch} or {"main", "master"}
        local lastErr = "no response"
        for _, br in ipairs(branches) do
            local endpoints = {
                "https://data.jsdelivr.com/v1/packages/gh/" .. user .. "/" .. repo .. "@" .. br .. "?structure=flat",
                "https://data.jsdelivr.com/v1/package/gh/" .. user .. "/" .. repo .. "@" .. br .. "/flat",
            }
            for _, endpoint in ipairs(endpoints) do
                local body, err = Fonts.http(endpoint)
                if body then
                    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
                    if ok and type(data) == "table" and type(data.files) == "table" then
                        local prefix = (path ~= "") and ("/" .. path .. "/") or "/"
                        local out = {}
                        for _, f in ipairs(data.files) do
                            local full = tostring(f.name)
                            if full:sub(1, #prefix) == prefix then
                                local rest = full:sub(#prefix + 1)
                                if not rest:find("/", 1, true) and Fonts.isFontName(rest) then
                                    local enc = Fonts.urlEncode(full:sub(2))
                                    out[#out + 1] = {
                                        name = rest,
                                        urls = {
                                            "https://raw.githubusercontent.com/" .. user .. "/" .. repo .. "/" .. br .. "/" .. enc,
                                            "https://cdn.jsdelivr.net/gh/" .. user .. "/" .. repo .. "@" .. br .. "/" .. enc,
                                        },
                                    }
                                end
                            end
                        end
                        if #out > 0 then return out end
                        lastErr = "no .ttf/.otf in that folder"
                    else
                        lastErr = "invalid response"
                    end
                else
                    lastErr = err
                end
            end
        end
        return nil, lastErr
    end

    function Fonts.sync(progress)
        local repoStr = (Fonts.REPO or ""):gsub("%s+", "")
        if repoStr == "" then return true, 0, 0 end
        if not Fonts.supported then return false, "executor has no file support" end
        Fonts.setup()

        local user, repo, branch, path = Fonts.parseRepo(repoStr)
        if not user then return false, "bad repo format" end

        local targets, apiErr = Fonts.listViaApi(user, repo, branch, path)
        if not targets or #targets == 0 then
            local jsTargets, jsErr = Fonts.listViaJsd(user, repo, branch, path)
            if not jsTargets then
                return false, "could not read repo (" .. tostring(apiErr or "no fonts") .. " | " .. tostring(jsErr) .. ")"
            end
            targets = jsTargets
        end

        local done, failed = 0, 0
        for i, item in ipairs(targets) do
            if progress then progress(i, #targets, item.name) end
            local safeName = item.name:gsub("[^%w%._%-]", "_")
            local okDl = false
            for _, url in ipairs(item.urls) do
                okDl = Fonts.download(url, safeName)
                if okDl then break end
            end
            if okDl then done = done + 1 else failed = failed + 1 end
        end
        return true, done, failed
    end

    function Fonts.listFiles()
        local files = {}
        local ok, list = pcall(listfiles, Fonts.ROOT)
        if not ok or type(list) ~= "table" then return files end
        for _, path in ipairs(list) do
            local p = tostring(path):gsub("\\", "/")
            local name = p:match("([^/]+)$")
            if name and Fonts.isFontName(name) then files[#files + 1] = name end
        end
        table.sort(files, function(a, b) return a:lower() < b:lower() end)
        return files
    end

    function Fonts.build(fileName)
        local ok, result = pcall(function()
            local baseName = fileName:gsub("%.[^%.]+$", "")
            local safeName = baseName:gsub("[^%w_%-]", "_")
            local fontUri = Fonts.getAsset(Fonts.ROOT .. "/" .. fileName)
            local jsonPath = Fonts.CACHE .. "/" .. safeName .. ".json"
            writefile(jsonPath, HttpService:JSONEncode({
                name = baseName,
                faces = {{name = "Regular", weight = 400, style = "normal", assetId = fontUri}},
            }))
            return Font.new(Fonts.getAsset(jsonPath))
        end)
        if ok then return result end
        return nil
    end

    function Fonts.reload(force)
        if not Fonts.supported then return end
        Fonts.setup()
        if force then Fonts.faces = {} end
        local list, byId = {}, {}
        for _, file in ipairs(Fonts.listFiles()) do
            local face = Fonts.faces[file] or Fonts.build(file)
            if face then
                Fonts.faces[file] = face
                local entry = {id = file, name = Fonts.displayName(file), file = file, fontFace = face}
                list[#list + 1] = entry
                byId[file] = entry
            end
        end
        Fonts.list, Fonts.byId = list, byId
        if Fonts.onChange then pcall(Fonts.onChange) end
    end

    function Fonts.isProtected(inst)
        if not inst or not inst.Parent then return true end
        local p = inst
        while p do
            local n = p.Name
            if n == "PrismaticHub" or n == "ClaudeMaxxing" or n == "TopBarApp" or n == "Chrome" or n == "UnibarLeftFrame"
                or n == "UnibarRightFrame" or n == "InGameMenuInformational" or n == "CoreGuiTopBar"
                or n == "ControlBar" or n == "TopBarFrame" or n == "RightIconsFrame" or n == "LeftIconsFrame" then
                return true
            end
            p = p.Parent
        end

        local nameLower = inst.Name:lower()
        if nameLower:find("icon") or nameLower:find("glyph") or nameLower:find("symbol")
            or nameLower:find("vector") or nameLower:find("badge") or nameLower:find("dot")
            or nameLower:find("avatar") or nameLower:find("thumb") or nameLower:find("arrow") then
            return true
        end

        local txt = ""
        pcall(function() txt = tostring(inst.Text or "") end)
        if #txt == 0 then return false end

        if txt:find("%-") and (
            txt:find("arrow") or txt:find("dots") or txt:find("glass") or txt:find("speech")
            or txt:find("bubble") or txt:find("circle") or txt:find("cross") or txt:find("settings")
            or txt:find("flag") or txt:find("help") or txt:find("tilt") or txt:find("report")
            or txt:find("camera") or txt:find("volume") or txt:find("mic") or txt:find("player")
            or txt:find("heart") or txt:find("star") or txt:find("check") or txt:find("shield")
            or txt:find("chevron") or txt:find("menu") or txt:find("close") or txt:find("search")
        ) then
            return true
        end

        if #txt <= 4 then
            local b1 = string.byte(txt, 1) or 0
            if b1 >= 0xE0 and b1 <= 0xF4 then return true end
        end
        return false
    end

    function Fonts.applyTo(inst, face)
        if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
        if Fonts.isProtected(inst) then return end
        pcall(function()
            local o = Fonts.originals[inst]
            if o == nil then
                o = {face = inst.FontFace, size = inst.TextSize, scaled = inst.TextScaled}
                Fonts.originals[inst] = o
            end
            inst.FontFace = face
            local mult = (S.fontSize or 100) / 100
            if mult ~= 1 then
                if inst.TextScaled then inst.TextScaled = false end
                inst.TextSize = math.clamp(math.round(o.size * mult), 8, 80)
            else
                inst.TextScaled = o.scaled
                inst.TextSize = o.size
            end
        end)
    end

    function Fonts.scan(face, token)
        local roots = {}
        local pg = player:FindFirstChild("PlayerGui")
        if pg then roots[#roots + 1] = pg end
        roots[#roots + 1] = CoreGui
        roots[#roots + 1] = Workspace
        local n = 0
        for _, root in ipairs(roots) do
            local ok, desc = pcall(function() return root:GetDescendants() end)
            if ok then
                for _, d in ipairs(desc) do
                    if token ~= Fonts.token or not isAlive() then return end
                    Fonts.applyTo(d, face)
                    n = n + 1
                    if n % 300 == 0 then task.wait() end
                end
            end
        end
    end

    function Fonts.stopHooks()
        for _, c in ipairs(Fonts.hooks) do pcall(function() c:Disconnect() end) end
        Fonts.hooks = {}
    end

    function Fonts.startHooks()
        Fonts.stopHooks()
        local function listen(root)
            if not root then return end
            local ok, conn = pcall(function()
                return root.DescendantAdded:Connect(function(child)
                    if not Fonts.active or not Fonts.current then return end
                    local e = Fonts.byId[Fonts.current]
                    if e then Fonts.applyTo(child, e.fontFace) end
                end)
            end)
            if ok and conn then Fonts.hooks[#Fonts.hooks + 1] = conn end
        end
        listen(player:FindFirstChild("PlayerGui"))
        listen(CoreGui)
        listen(Workspace)
    end

    function Fonts.enable(id)
        local e = Fonts.byId[id]
        if not e then return false end
        Fonts.current, Fonts.active, Fonts.appliedFace = id, true, e.fontFace
        Fonts.token = Fonts.token + 1
        Fonts.startHooks()
        task.spawn(Fonts.scan, e.fontFace, Fonts.token)
        return true
    end

    function Fonts.rescan()
        if not Fonts.active or not Fonts.current then return end
        local e = Fonts.byId[Fonts.current]
        if not e then return end
        Fonts.token = Fonts.token + 1
        task.spawn(Fonts.scan, e.fontFace, Fonts.token)
    end

    function Fonts.stop(restore)
        Fonts.token = Fonts.token + 1
        Fonts.active, Fonts.appliedFace = false, nil
        Fonts.stopHooks()
        if restore then
            for inst, o in pairs(Fonts.originals) do
                if inst.Parent then
                    pcall(function()
                        inst.FontFace = o.face
                        inst.TextSize = o.size
                        inst.TextScaled = o.scaled
                    end)
                end
            end
            Fonts.originals = {}
        end
    end

    function Fonts.pick()
        if S.fontSelected ~= "" and Fonts.byId[S.fontSelected] then return S.fontSelected end
        local first = Fonts.list[1]
        return first and first.id or nil
    end

    function Fonts.applyCurrent(force)
        if not S.fontsEnabled then return end
        local id = Fonts.pick()
        if not id then return end
        local e = Fonts.byId[id]
        if not force and Fonts.active and Fonts.current == id and Fonts.appliedFace == e.fontFace then return end
        if S.fontSelected ~= id then
            S.fontSelected = id
            saveSettings()
        end
        Fonts.enable(id)
    end

    function Fonts.runSync()
        Fonts.setStatus("Connecting to GitHub...")
        local ok, success, info, failed = pcall(Fonts.sync, function(i, total, name)
            Fonts.setStatus("Downloading " .. i .. "/" .. total .. ": " .. Fonts.displayName(name))
        end)
        if not ok then return false, tostring(success) end
        if success == true then return true, info, failed end
        return false, tostring(info)
    end

    function Fonts.finishStatus(ok, a, b)
        local count = #Fonts.list
        if ok then
            local msg = count .. " font(s) synced"
            if b and b > 0 then msg = msg .. " (" .. b .. " failed)" end
            Fonts.setStatus(msg)
        else
            Fonts.setStatus("Sync failed: " .. tostring(a) .. (count > 0 and " - using saved fonts" or ""))
        end
    end

    function Fonts.restart()
        if Fonts.busy then return Fonts.status end
        Fonts.busy = true
        Fonts.stop(true)
        if not Fonts.supported then
            Fonts.setStatus("Your executor has no file support")
            Fonts.busy = false
            return Fonts.status
        end
        local ok, a, b = Fonts.runSync()
        Fonts.reload(true)
        Fonts.applyCurrent(true)
        Fonts.finishStatus(ok, a, b)
        Fonts.busy = false
        return Fonts.status
    end

    function Fonts.boot()
        if Fonts.busy then return end
        Fonts.busy = true
        if not Fonts.supported then
            Fonts.setStatus("Your executor has no file support")
            Fonts.busy = false
            return
        end
        Fonts.reload(false)
        Fonts.applyCurrent(false)
        local ok, a, b = Fonts.runSync()
        if not isAlive() then Fonts.busy = false return end
        Fonts.reload(false)
        Fonts.applyCurrent(false)
        Fonts.finishStatus(ok, a, b)
        Fonts.busy = false
    end

    -- ---- interfaz con el script (Remote.make) ----
    local engine, booted, dead = {}, false, false

    function engine.sync()
        if dead then return end
        if not S.fontsEnabled then
            Fonts.stop(true)
        elseif not booted then
            booted = true
            task.spawn(Fonts.boot) -- lista las fuentes guardadas y sincroniza con GitHub en segundo plano
        else
            Fonts.applyCurrent(false)
        end
    end

    function engine.stop()
        if dead then return end
        dead = true
        Fonts.stop(true)
    end

    return engine
end

return M
