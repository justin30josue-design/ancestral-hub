--[[
    EgoUI  v1.9.0  |  API 1
    UI library: Neverlose-style window (flat dark, accent blue, boxed sections), tabs, rows, dynamic island, toasts.
    UI engine based on Ego's Dash Hub.

    QUICK START
        local UI  = loadstring(game:HttpGet(URL))()
        assert(UI:CheckAPI(1), "EgoUI too old")

        local win = UI:CreateWindow({
            Name = "MyScript", Title = "MY SCRIPT", Subtitle = "v1.0", Logo = "M",
            Icon = 123456789,                 -- optional image asset id: shown in the dynamic island / quick card (the window header has no icon)
            Symbols = SymbolsTable,           -- optional {name = "rbxassetid://..."} (Symbols.lua, Cascade icons). Without it the UI has no icons
            Config = S,                       -- your settings table (lib keys are merged in)
            OnConfigChanged = saveSettings,   -- the lib saves for you: called after appearance options AND after any row that uses Table + Key
            Sound = playSound,                -- optional fn(kind): "ON" / "OFF" for toggles, "CLICK" for choices, keybinds and floating buttons
        })

        local tab = win:AddTab("Combat", {Section = "Gameplay", Icon = "bolt"})   -- Section groups tabs in the sidebar (collapsible); Icon = a name from Symbols
        tab:SubTab("Pull")                    -- sub-tabs show under the tab in the sidebar once it is open (same title = same sub-tab)
        tab:Build({
            {Type = "Section", Title = "Control"},
            {Type = "Toggle",  Title = "Enabled", Desc = "Master switch", Get = function() return S.enabled end, Set = function(v) S.enabled = v end},
            {Type = "Toggle",  Title = "Dash Cancel", Table = S, Key = "dashCancel"},      -- table mode (no Get/Set needed)
            {Type = "Slider",  Title = "Range", Min = 1, Max = 150, Step = 0.5, Table = S, Key = "range", Format = "%.1f studs"},
            {Type = "Choice",  Title = "Mode", Options = {"Magnetic", "Teleport"}, Table = S, Key = "mode"},
            {Type = "Keybind", Title = "Hide key", Table = S, Key = "hideKey"},
            {Type = "Button",  Title = "Reset", Label = "RESET", Confirm = true, Callback = function() end},
            {Type = "Info",    Height = 60, Text = "Plain text or <b>rich</b> text"},
            {Type = "Info",    Height = 64, Text = "by Me", TextSize = 30, Bold = true, Align = "Center", Color = "accent"},   -- big banner
        })
        win:AddAppearanceTab()                -- built-in Theme / Blur / Scale / Island tab
        win:Notify("Loaded", "Ready", {Kind = "success"})

    ROW OPTIONS  (value binding: either Get/Set functions OR Table + Key; Callback runs after a change)
        Section : Title
        Toggle  : Title, Desc, Get/Set | Table/Key, Callback
        Slider  : Title, Desc, Min, Max, Step, Format, Get/Set | Table/Key, Callback
                  Format = function(v) | "%.1f studs" | a preset: "pct" (v already 0-100), "pctMax" (v / Max), "secs", "px", "int"
                  A slider only grabs a touch that moves sideways, so scrolling the page up or down never changes it.
        Choice  : Title, Desc, Options, Get/Set | Table/Key, Callback
                  Multi = true -> several options can be on at once. The value is a set {Option = true}
                  (a new table on every change). Min (default 1) = how many must stay selected.
        Keybind : Title, Desc, Prefix, Get/Set | Table/Key, Callback      (value = KeyCode name)
        Button  : Title, Desc, Label, Callback, Confirm
        Info    : Height, Text (string or function)
        Custom  : tab:Custom(height, function(row, helpers) end)
        SubTab  : {Type = "SubTab", Title, Icon}  -> inside tab:Build: the rows that follow go to that sub-tab
        Rows that use Table + Key also play the sound and save by themselves (opts.Sound / opts.OnConfigChanged).

    BACKGROUND STYLE  (Appearance tab, saved in your Config table like every other appearance key)
        Pattern = "Dots" | "Grid" | "Diamonds" | "Stripes" | "None"      default "Dots"
        PatternStrength = 0 .. 1                                           default 0.5
        Tiles are tiny PNGs built into the lib (written once to the workspace as EgoUI_pattern_v1_<Style>.png, no download).
        They are tinted with the theme's text color. Needs writefile + getcustomasset; without them the pattern is simply off.

    WINDOW METHODS
        :AddTab(name, {Section, Icon}) :AddAppearanceTab(name, {Section, Icon}) :Show() :Hide() :Toggle() :Destroy()
        :AddFloatButton({Name, Text, Table, KeyX, KeyY, KeySize, KeyVisible, KeyLocked, KeyAlpha, KeyRound, OnTap}) -> {Apply, Button, Destroy}
                              draggable floating button (look, drag, position lock and screen limits live here; the script only handles OnTap)
        :OnTheme(fn)          run fn() every time the theme changes (e.g. swap an image per theme)
        :Refresh()  (repaint every row from your values; call after you change settings yourself)
        :Notify(title, msg, {Duration, Kind = "info|success|warn|error", Progress = 0..1})  -> handle {SetProgress, Close}
        :SetIsland(text, active)  :SetStatus(text, active)  :SetFooter(text)
        :SetIslandPulse(on)   soft accent halo that pulses behind the island while on (e.g. during an action)
        :SetIslandQuick(def)  tap the island = quick control card (the card uses the window's theme colors). def = {Presets = {"A","B"}, Current = fn,
                              OnPreset(name), OnPresetSave(name) (hold a chip), Toggles = {{Label, Get = fn, Set = fn(v)}}}; nil = off.
                              While the window is open, tapping the island only CLOSES the window (the quick card never opens over it).
                              There is no "open panel" button on the card: open the window with your own button / key (win:Toggle()).
        :RefreshIslandQuick() :CloseIslandQuick()
        :IsVisible()  :IsListening()  (true while a keybind row waits for a key)

    The sidebar scrolls, so any number of sections / tabs / sub-tabs fits. The title bar has: sidebar toggle, back / forward, search (current page).
]]

local UI = {Version = "1.9.0", API = 1}

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")
local TextService      = game:GetService("TextService")
local CoreGui          = game:GetService("CoreGui")

local C = Color3.fromRGB
local function pickFont(name, fallback)
	local ok, f = pcall(function() return Enum.Font[name] end)
	return ok and f or fallback
end
-- Builder Sans: crisp at small sizes on phones; falls back to Gotham if the enum is missing
local FONT      = pickFont("BuilderSansMedium",    Enum.Font.GothamMedium)
local FONT_BOLD = pickFont("BuilderSansBold",      Enum.Font.GothamBold)
local FONT_BLACK = pickFont("BuilderSansExtraBold", Enum.Font.GothamBlack)
local function assetImage(id) return "rbxassetid://" .. (tostring(id):gsub("%D", "")) end

local THEMES = {
	Neverlose = {bg = C(7, 10, 16), bg2 = C(7, 10, 16), fg = C(255, 255, 255), sub = C(140, 140, 155), off = C(32, 37, 50), accent = C(3, 169, 244), accent2 = C(3, 169, 244), onacc = C(255, 255, 255),
		card = C(13, 17, 26), line = C(36, 41, 54), control = C(9, 12, 19)},
	-- look "Menu Magnet": azul noche + menta
	Mint     = {bg = C(25, 31, 43),   bg2 = C(12, 16, 23), fg = C(243, 247, 255), sub = C(164, 176, 195), off = C(52, 60, 76),   accent = C(176, 255, 226), accent2 = C(141, 173, 255), onacc = C(7, 21, 32)},
	Obsidian = {bg = C(12, 14, 20),   fg = C(246, 248, 252), sub = C(148, 156, 172), off = C(70, 76, 90),   accent = C(110, 168, 255), onacc = C(255, 255, 255)},
	Aurora   = {bg = C(8, 22, 28),    fg = C(240, 252, 250), sub = C(130, 168, 168), off = C(54, 82, 84),   accent = C(70, 226, 196),  onacc = C(6, 24, 22)},
	Amethyst = {bg = C(20, 12, 34),   fg = C(248, 242, 255), sub = C(158, 142, 184), off = C(76, 62, 100),  accent = C(176, 128, 255), onacc = C(255, 255, 255)},
	Rose     = {bg = C(32, 12, 22),   fg = C(255, 244, 248), sub = C(186, 142, 158), off = C(104, 60, 76),  accent = C(255, 118, 160), onacc = C(255, 255, 255)},
	Frost    = {bg = C(236, 241, 250), fg = C(18, 22, 32),   sub = C(92, 102, 120),  off = C(184, 192, 206), accent = C(64, 120, 255),  onacc = C(255, 255, 255)},
	Void     = {bg = C(0, 0, 0),      fg = C(255, 255, 255), sub = C(125, 125, 125), off = C(44, 44, 48),   accent = C(255, 255, 255), onacc = C(0, 0, 0)},
}
local function normalize(p)
	p.glass = p.glass or Color3.new(1, 1, 1)
	p.bg2 = p.bg2 or p.bg:Lerp(Color3.new(0, 0, 0), 0.3)
	p.accent2 = p.accent2 or p.accent:Lerp(p.bg, 0.18)
	p.card = p.card or p.bg:Lerp(p.fg, 0.045) -- caja de cada seccion
	p.line = p.line or p.bg:Lerp(p.fg, 0.14)  -- bordes y separadores
	p.control = p.control or p.bg:Lerp(p.fg, 0.02)
	return p
end
for _, p in pairs(THEMES) do normalize(p) end
UI.Themes = THEMES
UI.ThemeOrder = {"Neverlose", "Mint", "Obsidian", "Aurora", "Amethyst", "Rose", "Frost", "Void"}

function UI:AddTheme(name, palette)
	normalize(palette)
	if not THEMES[name] then table.insert(UI.ThemeOrder, name) end
	THEMES[name] = palette
end
function UI:CheckAPI(min) return UI.API >= (min or 1) end

-- iconos: tabla {nombre = "rbxassetid://..."} (Symbols.lua). Sin ella la interfaz funciona igual, solo que sin iconos
local SYMBOLS = {}
function UI:SetSymbols(t) SYMBOLS = type(t) == "table" and t or {} end

-- formatos con nombre para los sliders (Format = "pct" ...)
UI.Formats = {
	pct  = function(v) return string.format("%d%%", math.floor(v + 0.5)) end,
	secs = function(v) return string.format("%.2f s", v) end,
	px   = function(v) return string.format("%d px", math.floor(v)) end,
	int  = function(v) return tostring(math.floor(v + 0.5)) end,
}

local TI = {
	fast   = TweenInfo.new(0.15, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
	med    = TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	spring = TweenInfo.new(0.50, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
	back   = TweenInfo.new(0.25, Enum.EasingStyle.Back,  Enum.EasingDirection.In),
}

-- BACKGROUND STYLE: teselas PNG blancas con alfa (se tiñen con el color de texto del tema). tile = tamaño en pantalla (px)
local PATTERNS = {
	Dots = {tile = 20, b64 = "iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAYAAACM/rhtAAAAx0lEQVR42u2XwQrCMAyGv5b6MHqU4ZP41B7cTr7LcBgvKRYvgqu2jP+HMEjD+i3Z0iyYGT0r0rkEKEABClCAAhRgW6WK9wrFAz+AKmNSqDRuRYf65GuSweAgCTi57wIsvrYuA2a2xqJf92Y22kuj+8qYr2xNiYPbDrgCB89arswNOAJ3z6L9+yvO79hQwCW3xX2Dx8TNtplNlzhvOANnYCpKPLlvfott0gdzK/lJm+m+UYeKP+5dH3UatwQoQAEKUIACFGAbPQFI2LqojxmF+gAAAABJRU5ErkJggg=="},
	Grid = {tile = 28, b64 = "iVBORw0KGgoAAAANSUhEUgAAADgAAAA4CAYAAACohjseAAAAd0lEQVR42u3RsQ2AQAwEwXsE/dB/TwQvkZvkkWgBay6x09GOqqo03r5uJZnrtgTOJOe6oxP0W/BKcnctmCTHqtey4FuxPn+LbWk+QEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEDAX+8Bch4RWtGSQ0EAAAAASUVORK5CYII="},
	Diamonds = {tile = 28, b64 = "iVBORw0KGgoAAAANSUhEUgAAADgAAAA4CAYAAACohjseAAACJklEQVR42tXbvUtbYRiG8SvJce+opR2ktEICcXRsoUsXl0L/UosUBKdSZzWjUERjC/2iScHBltvB95VDKK0f53me9z0QlJMM58cZjPeV9CRheAyAP8BDYBdYS+c/Aa+AA6ABfltdQN8BtwxsJ9yPhFsBtoBhwjVmVyHJ4jFIP1ckTXR1zCVtSFqVdJbOnUkapdc2FtdiiVuWdJggM0kvWq8ZSZqm56aShlZIb1zTQgw9kN44Fn43R0bgXJFRODdkJM4FGY0zR5aAM0WWgjNDloQzQZaG6xxZIq5TZKm4zpAl4zpBlo67N7IG3L2QteDujKwJdydkbbhbI2vE3Qq5OBDVgvsf8nrIonXnJpXhbnQnkfRI0n6luH8hTyStI+konfhVKe5vyLy7fu3parv/DLwG9qyndOMjX/sz4C3wNE/3FwlZ+5FDyxfgHFAf+AY8Bj64tAKfFvIeGAMXfeAlcJqe2KkU2cZlwwzYxHNGNw497Tcpc0nP85+JxjuIOOaCJfdW4N1C3FuBdwsJCSKeuSAkiHjmgrDq47Woh1Ufr0U9NG15jM6hactjdA7vd9a7bHi/s95li4iUltNlEZHScrospsRaTZellFizXbaESGk6Okf3O/NFPTJtueSCqOrj1kIigohr6ImoPq4Vy3pGH7Vm9KmkJ5IeLHzM2TQXeLWC4wT62Lpz3/O0Z/kfSc/4awW5FYyBd+nT9gA/gTdppF1K6cDkuARkxW2mr+ss9wAAAABJRU5ErkJggg=="},
	Stripes = {tile = 14, b64 = "iVBORw0KGgoAAAANSUhEUgAAABwAAAAcCAYAAAByDd+UAAAA9ElEQVR42r3WPWpCQRTF8TOPh8VLmlTWtlq4kOwnqwvENMEVuAEVtUmTJkGTv0WuMIgf7+PeNzAcmBn4caa6Al6AAZAAOe7C8gH4AP6AvYA1MDQwOWMV8Mr/OmCHI8sIbGbYj+Wngr6xAt4M+bZcAdP8USS2AcaA1BM2sfuyt2ZA6dGwEdYVbIx1AVthbcHWWBuwE9YU7Iw1AV2wuqAbVgd0xe6B7tgtMAS7BoZhl8BQ7BwMx3KwF+wE9oblDfOBJwwDkoDHbJQLxU4N52ej3DafQTwxoJAhe8tlULMEPAHvhaSDpELSTtKzpIWk0s4916+kryMxv1qYCGLJzgAAAABJRU5ErkJggg=="},
}
local PATTERN_ORDER = {"Dots", "Grid", "Diamonds", "Stripes", "None"}

local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64decode(data)
	data = data:gsub("[^%w%+%/=]", "")
	local out, n, bits = {}, 0, 0
	for c in data:gmatch(".") do
		if c ~= "=" then
			n = n * 64 + (B64CHARS:find(c, 1, true) - 1)
			bits = bits + 6
			if bits >= 8 then
				bits = bits - 8
				local pow = 2 ^ bits
				out[#out + 1] = string.char(math.floor(n / pow) % 256)
				n = n % pow
			end
		end
	end
	return table.concat(out)
end

-- escribe la tesela una sola vez y devuelve su asset (cache en memoria compartida por todas las ventanas)
local patternAssets = {}
local function patternAsset(style)
	if patternAssets[style] ~= nil then return patternAssets[style] or nil end
	local def = PATTERNS[style]
	local getAsset = getcustomasset or getsynasset
	if not def or not getAsset or not writefile then
		patternAssets[style] = false
		return nil
	end
	local file = "EgoUI_pattern_v1_" .. style .. ".png"
	local ok, asset = pcall(function()
		if not (isfile and isfile(file)) then writefile(file, b64decode(def.b64)) end
		return getAsset(file)
	end)
	patternAssets[style] = (ok and asset) or false
	return patternAssets[style] or nil
end

-- keys the lib owns inside your Config table (missing ones are filled with these)
local DEFAULTS = {
	Theme = "Neverlose", Transparency = 0.02, Blur = true, BlurAmount = 10,
	Pattern = "None", PatternStrength = 0.5,
	UIScale = 1, Corner = 10, Animations = true, Sheen = false,
	Notify = true, Island = true,
}

local KIND = {success = C(52, 199, 89), warn = C(255, 204, 0), error = C(255, 69, 58)}

local function create(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function textW(str, size, font)
	local ok, v = pcall(function() return TextService:GetTextSize(str, size, font, Vector2.new(1000, 100)).X end)
	return ok and v or (#str * size * 0.55)
end

function UI:CreateWindow(opts)
	opts = opts or {}
	local cfg = opts.Config or {}
	for k, v in pairs(DEFAULTS) do if cfg[k] == nil then cfg[k] = v end end
	if not THEMES[cfg.Theme] then cfg.Theme = "Neverlose" end
	if opts.Symbols then UI:SetSymbols(opts.Symbols) end

	local name = opts.Name or "EgoUI"
	local win = {Config = cfg, Name = name}
	local env = (getgenv and getgenv()) or _G
	env.__EgoUIWindows = env.__EgoUIWindows or {}
	local old = env.__EgoUIWindows[name]
	if old then pcall(old.Destroy, old, true) end
	env.__EgoUIWindows[name] = win

	local conns, themed, corners, refreshers = {}, {}, {}, {}
	local onTheme = {}
	local alive, visible, minimized, listening = true, true, false, false
	local activeSlider, order = nil, 0
	local function track(c) conns[#conns + 1] = c return c end
	local function changed() if opts.OnConfigChanged then pcall(opts.OnConfigChanged, cfg) end end

	-- ---------------------------------------------------------------
	-- theme + animation plumbing
	-- ---------------------------------------------------------------
	local function T(key) return THEMES[cfg.Theme][key] end
	local function play(inst, info, goal)
		if not cfg.Animations then
			for k, v in pairs(goal) do inst[k] = v end
			return nil
		end
		local tw = TweenService:Create(inst, info, goal)
		tw:Play()
		return tw
	end
	local function resolve(key) if type(key) == "function" then return key() end return T(key) end
	local function bind(inst, prop, key)
		themed[#themed + 1] = {inst, prop, key}
		inst[prop] = resolve(key)
		return inst
	end
	local function applyTheme(animate)
		local keep = {}
		for _, e in ipairs(themed) do
			if e[1].Parent then
				keep[#keep + 1] = e
				local v = resolve(e[3])
				if animate and cfg.Animations and typeof(v) ~= "ColorSequence" then TweenService:Create(e[1], TI.med, {[e[2]] = v}):Play()
				else e[1][e[2]] = v end
			end
		end
		themed = keep
		for _, fn in ipairs(onTheme) do fn() end
	end
	local function round(inst, px) return create("UICorner", {CornerRadius = UDim.new(0, px)}, inst) end
	local function roundR(inst, f)
		local c = create("UICorner", {CornerRadius = UDim.new(0, math.max(4, cfg.Corner * f))}, inst)
		corners[#corners + 1] = {c, f}
		return c
	end
	local function applyCorners()
		for _, e in ipairs(corners) do
			if e[1].Parent then e[1].CornerRadius = UDim.new(0, math.max(4, cfg.Corner * e[2])) end
		end
	end
	local function stroke(inst, tr, key)
		local s = create("UIStroke", {Thickness = 1, Transparency = tr, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, inst)
		bind(s, "Color", key or "fg")
		return s
	end
	local function makeText(parent, str, size, key, bold)
		local l = create("TextLabel", {
			BackgroundTransparency = 1, Text = str, TextSize = size, Font = bold and FONT_BOLD or FONT,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
		bind(l, "TextColor3", key)
		return l
	end
	local function pressable(btn)
		local s = create("UIScale", {Scale = 1}, btn)
		btn.MouseButton1Down:Connect(function() play(s, TI.fast, {Scale = 0.93}) end)
		btn.MouseButton1Up:Connect(function() play(s, TI.spring, {Scale = 1}) end)
		btn.MouseLeave:Connect(function() play(s, TI.fast, {Scale = 1}) end)
	end
	local WHITE = Color3.new(1, 1, 1)
	local function accentSeq() return ColorSequence.new(T("accent"), T("accent2")) end
	local function accentGradient(inst, rot)
		local g = create("UIGradient", {Rotation = rot or 12}, inst)
		bind(g, "Color", accentSeq)
		return g
	end
	-- resorte "magnet": solo se actualiza mientras se mueve
	local springs = {}
	local function newSpring(x, eps, apply)
		local sp = {x = x, v = 0, t = x, eps = eps, apply = apply}
		function sp:set(t, instant)
			if instant or not cfg.Animations then
				self.x, self.v, self.t = t, 0, t
				springs[self] = nil
				self.apply(t, 0)
			elseif t ~= self.t or t ~= self.x then
				self.t = t
				springs[self] = true
			end
		end
		return sp
	end
	local function stepSprings(dt)
		dt = math.min(dt, 0.05)
		local n = math.max(1, math.ceil(dt * 240))
		local h = dt / n
		for sp in pairs(springs) do
			for _ = 1, n do
				sp.v += ((sp.t - sp.x) * 420 - sp.v * 30) * h
				sp.x += sp.v * h
			end
			if math.abs(sp.t - sp.x) < sp.eps and math.abs(sp.v) < sp.eps * 10 then
				sp.x, sp.v = sp.t, 0
				springs[sp] = nil
			end
			sp.apply(sp.x, sp.v)
		end
	end
	-- anillo que se expande al tocar
	local function ripple(btn)
		if not cfg.Animations then return end
		local r = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1, ZIndex = 80,
		}, btn)
		create("UICorner", {CornerRadius = UDim.new(1, 0)}, r)
		local st = create("UIStroke", {Thickness = 2, Color = T("accent"), Transparency = 0.15}, r)
		play(r, TI.spring, {Size = UDim2.fromOffset(58, 58)})
		play(st, TI.spring, {Transparency = 1})
		task.delay(0.55, function() r:Destroy() end)
	end
	-- mide un texto envuelto (con la fuente real del label) y avisa de la altura; se repite si cambia texto o fuente
	local function fitText(label, width, done)
		local tick = 0
		local function run()
			tick += 1
			local mine = tick
			task.spawn(function()
				local plain = string.gsub(string.gsub(label.Text, "<br%s*/?>", "\n"), "<[^>]->", "")
				local ok, h = pcall(function()
					local params = Instance.new("GetTextBoundsParams")
					params.Text, params.Font, params.Size, params.Width = plain, label.FontFace, label.TextSize, width - 4
					return TextService:GetTextBoundsAsync(params).Y
				end)
				if not ok then
					ok, h = pcall(function() return TextService:GetTextSize(plain, label.TextSize, label.Font, Vector2.new(width - 4, 4000)).Y end)
				end
				if not ok then h = math.ceil(#plain * label.TextSize * 0.52 / width) * label.TextSize end
				if mine == tick and alive then done(math.ceil(h * label.LineHeight)) end
			end)
		end
		for _, prop in ipairs({"Text", "TextSize", "FontFace"}) do label:GetPropertyChangedSignal(prop):Connect(run) end
		run()
	end

	win.Helpers = {create = create, bind = bind, text = makeText, round = round, roundR = roundR,
		stroke = stroke, play = play, T = T, TI = TI, pressable = pressable}

	-- ---------------------------------------------------------------
	-- window
	-- ---------------------------------------------------------------
	local gui = create("ScreenGui", {
		Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function() gui.DisplayOrder = 999999 end)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	if not pcall(function() gui.Parent = (gethui and gethui()) or CoreGui end) or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	win.Gui = gui
	-- la isla vive en su propia capa, siempre por encima de la ventana (se puede tocar con el panel abierto)
	local islandGui = create("ScreenGui", {
		Name = name .. "Island", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function() islandGui.DisplayOrder = 1000000 end)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(islandGui) end end)
	islandGui.Parent = gui.Parent
	win.IslandGui = islandGui

	local blur = Lighting:FindFirstChild(name .. "Blur") or create("BlurEffect", {Name = name .. "Blur", Size = 0}, Lighting)
	local function applyBlur()
		play(blur, TI.med, {Size = (visible and cfg.Blur) and cfg.BlurAmount or 0})
	end

	local SIDE_W
	local openAnim = Instance.new("NumberValue")
	openAnim.Value = 0.9
	local size = opts.Size or Vector2.new(680, 470)
	local WIDTH, HEIGHT, MIN_WIDTH, MIN_HEIGHT = size.X, size.Y, 440, 56
	local main = create("CanvasGroup", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(WIDTH, HEIGHT), BorderSizePixel = 0, Active = true, GroupTransparency = 1,
		BackgroundTransparency = cfg.Transparency,
	}, gui)
	bind(main, "BackgroundColor3", "bg")
	roundR(main, 1)

	-- fits small screens (phones): shrink the window when the viewport is smaller than it
	local mainScale = create("UIScale", {Scale = 1}, main)
	local function fitScale()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		return math.min(1, (vp.X - 16) / WIDTH, (vp.Y - 16) / HEIGHT)
	end
	local function applyScale() mainScale.Scale = cfg.UIScale * openAnim.Value * fitScale() end
	track(openAnim:GetPropertyChangedSignal("Value"):Connect(applyScale))
	if workspace.CurrentCamera then
		track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale))
	end
	applyScale()

	-- fondo: degradado oscuro + dos halos (imitan los radiales de la web)
	main.BackgroundTransparency = 1
	local backdrop = create("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 0, BackgroundColor3 = WHITE, BackgroundTransparency = cfg.Transparency}, main)
	roundR(backdrop, 1)
	bind(create("UIGradient", {Rotation = 70}, backdrop), "Color", function() return ColorSequence.new(T("bg"), T("bg2")) end)
	local function makeBlob(sz, key)
		local b = create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(sz, sz), BorderSizePixel = 0, ZIndex = 0}, main)
		bind(b, "BackgroundColor3", key)
		create("UICorner", {CornerRadius = UDim.new(1, 0)}, b)
		create("UIGradient", {Rotation = 60, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.91), NumberSequenceKeypoint.new(1, 1)})}, b)
		return b
	end
	local blobA, blobB = makeBlob(330, "accent"), makeBlob(300, "accent2")
	blobA.Position, blobB.Position = UDim2.fromScale(0.14, 0.08), UDim2.fromScale(0.86, 0.18)

	-- estilo de fondo (Dots / Grid / Diamonds / Stripes / None): una tesela PNG repetida sobre el cristal
	local pattern = create("ImageLabel", {
		Name = "Pattern", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Tile, ImageTransparency = 1, Visible = false, ZIndex = 0,
	}, main)
	bind(pattern, "ImageColor3", "fg")
	local function applyPattern()
		local def = PATTERNS[cfg.Pattern]
		local asset = def and patternAsset(cfg.Pattern)
		if not asset then
			pattern.Visible = false
			return
		end
		pattern.Image = asset
		pattern.TileSize = UDim2.fromOffset(def.tile, def.tile)
		pattern.ImageTransparency = 1 - (0.04 + 0.16 * math.clamp(tonumber(cfg.PatternStrength) or 0.5, 0, 1))
		pattern.Visible = true
	end
	applyPattern()

	local edge = create("UIStroke", {Thickness = 1.2, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, main)
	bind(edge, "Color", "line")
	local edgeGradient = create("UIGradient", {Rotation = 45, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.35, 0.82),
		NumberSequenceKeypoint.new(0.65, 0.82), NumberSequenceKeypoint.new(1, 0.45)})}, edge)
	function win:ApplyGlass()
		local on = cfg.Sheen and true or false
		blobA.Visible, blobB.Visible, edgeGradient.Enabled = on, on, on
	end
	win:ApplyGlass()

	local function sym(name) return name and SYMBOLS[name] or nil end
	-- header (barra de titulo, al estilo Cascade): puntos | barra lateral | atras / adelante | titulo + subtitulo | busqueda | estado
	local HEAD_H = 54
	local header = create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD_H), Active = true}, main)

	-- boton de la barra de titulo: simbolo de Cascade (o un caracter si no hay simbolos)
	local function glyphButton(x, w, symbol, fallback)
		local btn = create("TextButton", {
			Position = UDim2.fromOffset(x, 11), Size = UDim2.fromOffset(w, 32), BackgroundTransparency = 1,
			Text = "", AutoButtonColor = false,
		}, header)
		local asset, img = sym(symbol), nil
		if asset then
			img = create("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1, Image = asset, ScaleType = Enum.ScaleType.Fit,
			}, btn)
			bind(img, "ImageColor3", "sub")
		else
			img = makeText(btn, fallback, 20, "sub", true)
			img.Size, img.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
		end
		pressable(btn)
		return btn, img
	end
	local function glyphEnabled(img, on)
		img[img:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"] = on and 0 or 0.65
	end

	-- los tres puntos: rojo = ocultar, amarillo = minimizar, verde = centrar
	local function trafficDot(i, color)
		local btn = create("TextButton", {
			Position = UDim2.fromOffset(10 + (i - 1) * 22, 7), Size = UDim2.fromOffset(22, 40),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
		}, header)
		local d = create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0, BackgroundColor3 = color}, btn)
		round(d, 6)
		pressable(btn)
		btn.MouseEnter:Connect(function() play(d, TI.fast, {Size = UDim2.fromOffset(15, 15)}) end)
		btn.MouseLeave:Connect(function() play(d, TI.fast, {Size = UDim2.fromOffset(12, 12)}) end)
		btn.MouseButton1Click:Connect(function() ripple(btn) end)
		return btn
	end
	local closeBtn = trafficDot(1, C(255, 95, 87))
	local minBtn = trafficDot(2, C(254, 188, 46))
	trafficDot(3, C(40, 200, 64)).MouseButton1Click:Connect(function() play(main, TI.spring, {Position = UDim2.fromScale(0.5, 0.5)}) end)

	local toggleBtn = glyphButton(86, 30, "sidebarLeft", "=")
	local backBtn, backImg = glyphButton(118, 26, "chevronLeft", "<")
	local fwdBtn, fwdImg = glyphButton(144, 26, "chevronRight", ">")

	-- titulo = pagina actual, subtitulo = pestana / seccion (lo pone go() mas abajo)
	local title = makeText(header, opts.Title or string.upper(name), 15, "fg", true)
	title.Font = FONT_BLACK
	title.Position, title.Size = UDim2.fromOffset(180, 8), UDim2.new(1, -(180 + 258), 0, 20)
	local subtitle = makeText(header, opts.Subtitle or "", 11, "sub")
	subtitle.Position, subtitle.Size = UDim2.fromOffset(180, 29), UDim2.new(1, -(180 + 258), 0, 16)

	do -- status pill (bloque propio: ahorra variables locales de la ventana)
		-- status pill
		local statusPill = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(108, 26),
			BackgroundTransparency = 0.9, BorderSizePixel = 0, Visible = opts.StatusPill ~= false,
		}, header)
		bind(statusPill, "BackgroundColor3", "fg")
		round(statusPill, 14)
		stroke(statusPill, 0.85)
		local statusActive = false
		local statusDot = create("Frame", {Position = UDim2.new(0, 13, 0.5, -4), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0}, statusPill)
		bind(statusDot, "BackgroundColor3", function() return statusActive and T("accent") or T("sub") end)
		round(statusDot, 4)
		local statusLabel = create("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -34, 1, 0),
			Font = FONT_BOLD, Text = "READY", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		}, statusPill)
		bind(statusLabel, "TextColor3", function() return statusActive and T("fg") or T("sub") end)
		local pulse
		function win:SetStatus(txt, active)
			statusLabel.Text, statusActive = txt, active and true or false
			if pulse then pulse:Cancel() pulse = nil end
			statusDot.BackgroundTransparency = 0
			play(statusLabel, TI.fast, {TextColor3 = statusActive and T("fg") or T("sub")})
			play(statusDot, TI.fast, {BackgroundColor3 = statusActive and T("accent") or T("sub")})
			if statusActive and cfg.Animations then
				pulse = TweenService:Create(statusDot, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.8})
				pulse:Play()
			end
		end
	end

	-- buscador (filtra las filas de la pagina abierta)
	local searchFrame, searchBox
	do
		searchFrame = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(16 + 108 + 8), 0.5, 0), Size = UDim2.fromOffset(110, 26),
			BackgroundTransparency = 0.9, BorderSizePixel = 0,
		}, header)
		bind(searchFrame, "BackgroundColor3", "fg")
		round(searchFrame, 13)
		stroke(searchFrame, 0.85)
		local searchIconAsset = sym("magnifyingglass")
		if searchIconAsset then
			bind(create("ImageLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(16, 16),
				Image = searchIconAsset, ScaleType = Enum.ScaleType.Fit,
			}, searchFrame), "ImageColor3", "sub")
		end
		searchBox = create("TextBox", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(searchIconAsset and 28 or 10, 0), Size = UDim2.new(1, -(searchIconAsset and 34 or 16), 1, 0),
			Font = FONT, TextSize = 12, Text = "", PlaceholderText = "Search", ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, searchFrame)
		bind(searchBox, "TextColor3", "fg")
		bind(searchBox, "PlaceholderColor3", "sub")
	end

	local divider = create("Frame", {Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0}, main)
	bind(divider, "BackgroundColor3", "fg")

	-- ---------------------------------------------------------------
	-- barra lateral estilo Cascade: secciones plegables > pestanas > sub-pestanas
	-- la pestana abierta se resalta con el color de acento del tema
	-- ---------------------------------------------------------------
	SIDE_W = 170
	local TOP_H, FOOT_H = HEAD_H + 1, 40
	local sideBg = create("Frame", {Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundTransparency = 0.955, BorderSizePixel = 0, ZIndex = 0}, main)
	bind(sideBg, "BackgroundColor3", "fg")
	local sideLine = create("Frame", {Position = UDim2.new(0, SIDE_W, 0, HEAD_H), Size = UDim2.new(0, 1, 1, -HEAD_H), BackgroundTransparency = 0.9, BorderSizePixel = 0}, main)
	bind(sideLine, "BackgroundColor3", "fg")
	local sidebar = create("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(0, SIDE_W, 1, -TOP_H), ClipsDescendants = true}, main)
	local navList = create("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(0, SIDE_W, 1, -FOOT_H), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageTransparency = 0.6,
	}, sidebar)
	bind(navList, "ScrollBarImageColor3", "sub")
	create("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, navList)
	create("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, navList)

	do
		local footer = makeText(sidebar, opts.Footer or "", 10, "sub")
		footer.AnchorPoint = Vector2.new(0, 1)
		footer.Position, footer.Size = UDim2.new(0, 16, 1, -8), UDim2.fromOffset(SIDE_W - 24, 30)
		footer.TextWrapped, footer.TextTruncate, footer.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Bottom
		function win:SetFooter(txt) footer.Text = txt end
	end

	local pageArea = create("Frame", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(SIDE_W, TOP_H), Size = UDim2.new(1, -SIDE_W, 1, -TOP_H), ClipsDescendants = true,
	}, main)

	-- el boton de la barra de titulo muestra / oculta la barra lateral
	local sideOpen = true
	local sideSpring = newSpring(SIDE_W, 0.5, function(w)
		w = math.max(w, 0)
		sideBg.Size = UDim2.new(0, w, 1, 0)
		sideLine.Position = UDim2.new(0, w, 0, HEAD_H)
		sideLine.Visible = w > 4
		sidebar.Size = UDim2.new(0, w, 1, -TOP_H)
		pageArea.Position = UDim2.fromOffset(w, TOP_H)
		pageArea.Size = UDim2.new(1, -w, 1, -TOP_H)
	end)

	-- ---- paginas: se crean solo cuando hacen falta (una pestana que solo tiene sub-pestanas no crea la suya)
	local function newPage()
		local group = create("CanvasGroup", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false}, pageArea)
		local scroll = create("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5,
		}, group)
		bind(scroll, "ScrollBarImageColor3", "sub")
		create("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
		create("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 16)}, scroll)
		local page = {group = group, scroll = scroll, rows = {}, items = {}}
		scroll.ZIndex = 2
		local aura = create("Frame", {Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 44), BackgroundTransparency = 0.93, BorderSizePixel = 0, Visible = false, ZIndex = 1}, group)
		bind(aura, "BackgroundColor3", "accent")
		roundR(aura, 0.6)
		stroke(aura, 0.45, "accent")
		page.aura = aura
		page.ys = newSpring(0, 0.3, function(y) aura.Position = UDim2.fromOffset(14, y) end)
		page.hs = newSpring(44, 0.3, function(h) aura.Size = UDim2.new(1, -28, 0, h) end)
		return page
	end
	local function pageOf(n)
		if not n.page then n.page = newPage() end
		return n.page
	end

	local current, currentPage

	-- ---- buscador: oculta las filas que no coinciden (y las secciones que se quedan vacias)
	local searchText = ""
	local function applyFilter(page)
		local q = string.lower(searchText)
		local head, any
		local function closeHead() if head then head.Visible = (q == "") or any end end
		for _, it in ipairs(page.items) do
			if it.header then
				closeHead()
				head, any = it.frame, false
			else
				local ok = (q == "") or (it.key ~= "" and string.find(it.key, q, 1, true) ~= nil)
				it.frame.Visible = ok
				if ok then any = true end
			end
		end
		closeHead()
	end
	track(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		searchText = searchBox.Text
		if currentPage then applyFilter(currentPage) end
	end))

	local function popRows(page)
		if not cfg.Animations or not page then return end
		for i, pop in ipairs(page.rows) do
			pop.Scale = 0.95
			task.delay(math.min(i, 10) * 0.03, function() play(pop, TI.spring, {Scale = 1}) end)
		end
	end

	-- ---- nodos de la barra lateral
	local nodes, secList = {}, {}
	local defaultSec = {kind = "group", tabs = {}, collapsed = false}
	secList[1] = defaultSec
	local history, hIdx = {}, 0

	local function nodeColor(n)
		if n.kind == "section" then return T("sub") end
		if current == n then return T("fg") end
		if n.kind == "tab" and current and current.parent == n then return T("fg") end
		return n.hover and T("fg") or T("sub")
	end
	local function paintNode(n, animate, force)
		local selected = current == n
		local stateKey = table.concat({tostring(selected), nodeColor(n) == T("fg") and "f" or "s", tostring(n.hover), tostring(n.open), tostring(n.collapsed), cfg.Theme}, "|")
		if not force and n.state == stateKey then return end
		n.state = stateKey
		local function set(inst, goal)
			if animate and cfg.Animations then play(inst, TI.fast, goal) else for k, v in pairs(goal) do inst[k] = v end end
		end
		local col = nodeColor(n)
		set(n.label, {TextColor3 = col})
		if n.icon then set(n.icon, {ImageColor3 = T("accent")}) end
		if n.chev then
			local open = (n.kind == "section") and not n.collapsed or (n.kind ~= "section" and n.open)
			set(n.chev, {[n.chev:IsA("ImageLabel") and "ImageColor3" or "TextColor3"] = col, Rotation = open and 90 or 0})
		end
		if n.pill then
			n.pill.BackgroundColor3 = selected and T("accent") or T("fg")
			set(n.pill, {BackgroundTransparency = selected and 0.84 or (n.hover and 0.95 or 1)})
		end
	end
	local function paintAll(animate, force)
		for _, n in ipairs(nodes) do paintNode(n, animate, force) end
	end
	onTheme[#onTheme + 1] = function() paintAll(false, true) end

	local function relayout()
		for _, n in ipairs(nodes) do
			local vis = true
			if n.kind ~= "section" then
				vis = not n.section.collapsed
				if vis and n.kind == "sub" then vis = n.parent.open end
			end
			n.btn.Visible = vis
		end
	end
	local function renumber()
		local i = 0
		local function put(n) i += 1 n.btn.LayoutOrder = i end
		for _, sec in ipairs(secList) do
			if sec.btn then put(sec) end
			for _, t in ipairs(sec.tabs) do
				put(t)
				for _, s in ipairs(t.subs) do put(s) end
			end
		end
	end

	local function ensureChev(n)
		if n.chev then return end
		local asset = sym("chevronRight")
		local props = {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(12, 12), ZIndex = 3,
		}
		if asset then
			props.Image, props.ScaleType = asset, Enum.ScaleType.Fit
			n.chev = create("ImageLabel", props, n.btn)
		else
			props.Text, props.Font, props.TextSize = ">", FONT_BOLD, 14
			n.chev = create("TextLabel", props, n.btn)
		end
	end

	local function setNavState()
		glyphEnabled(backImg, hIdx > 1)
		glyphEnabled(fwdImg, hIdx < #history)
	end

	local go
	go = function(n, fromHistory, instant)
		-- una pestana con sub-pestanas y sin filas propias abre su primera sub-pestana
		if n.kind == "tab" and #n.subs > 0 and not (n.page and #n.page.items > 0) then n = n.subs[1] end
		if n == current and not instant then return end
		local oldPage = currentPage
		current = n
		local page = pageOf(n)
		currentPage = page
		local fam = (n.kind == "sub") and n.parent or n
		if #fam.subs > 0 then fam.open = true end -- al abrir una pestana se despliegan sus sub-pestanas
		if n.section.collapsed then n.section.collapsed = false end
		page.group.Visible = true
		if cfg.Animations and not instant then
			page.group.GroupTransparency = 1
			page.group.Position = UDim2.fromOffset(-9, 0)
			play(page.group, TI.med, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
			if oldPage and oldPage ~= page then
				play(oldPage.group, TI.fast, {GroupTransparency = 1})
				task.delay(0.17, function() if currentPage ~= oldPage then oldPage.group.Visible = false end end)
			end
		else
			page.group.GroupTransparency, page.group.Position = 0, UDim2.fromOffset(0, 0)
			if oldPage and oldPage ~= page then oldPage.group.Visible = false end
		end
		if not fromHistory then
			for i = #history, hIdx + 1, -1 do history[i] = nil end
			history[#history + 1] = n
			hIdx = #history
		end
		title.Text = n.title
		subtitle.Text = (n.kind == "sub" and n.parent.title) or n.section.title or opts.Subtitle or ""
		applyFilter(page)
		relayout()
		paintAll(not instant)
		setNavState()
		popRows(page)
	end

	local function addNode(kind, ttl, iconName, parent, sec)
		local n = {kind = kind, title = ttl, parent = parent, section = sec, subs = {}, tabs = {}, open = false, collapsed = false}
		local h = (kind == "section") and 26 or (kind == "sub" and 30 or 34)
		local btn = create("TextButton", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2}, navList)
		n.btn = btn
		if kind ~= "section" then
			n.pill = create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2}, btn)
			round(n.pill, 5)
		end
		local x = (kind == "section") and 6 or (10 + ((kind == "sub") and 18 or 0))
		local asset = (kind ~= "section") and sym(iconName) or nil
		if asset then
			n.icon = create("ImageLabel", {
				BackgroundTransparency = 1, Position = UDim2.new(0, x, 0.5, -8), Size = UDim2.fromOffset(16, 16),
				Image = asset, ScaleType = Enum.ScaleType.Fit, ZIndex = 3,
			}, btn)
			x += 24
		end
		n.label = create("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + 26), 1, 0),
			Font = (kind == "sub") and FONT or FONT_BOLD, Text = ttl, TextSize = (kind == "section") and 11 or ((kind == "sub") and 12 or 13),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3,
		}, btn)
		if kind == "section" then ensureChev(n) end
		btn.MouseButton1Click:Connect(function()
			if kind == "section" then
				n.collapsed = not n.collapsed
				relayout()
				paintNode(n, true, true)
			elseif kind == "tab" and #n.subs > 0 and current and (current == n or current.parent == n) then
				n.open = not n.open -- ya estas dentro: tocar la pestana pliega / despliega sus sub-pestanas
				relayout()
				paintNode(n, true, true)
			else
				go(n)
			end
		end)
		btn.MouseEnter:Connect(function() n.hover = true paintNode(n, true) end)
		btn.MouseLeave:Connect(function() n.hover = false paintNode(n, true) end)
		nodes[#nodes + 1] = n
		return n
	end

	local function getSection(ttl)
		if not ttl then return defaultSec end
		for _, s in ipairs(secList) do
			if s.title == ttl then return s end
		end
		local s = addNode("section", ttl, nil, nil, nil)
		secList[#secList + 1] = s
		return s
	end

	backBtn.MouseButton1Click:Connect(function()
		if hIdx > 1 then hIdx -= 1 go(history[hIdx], true) end
	end)
	fwdBtn.MouseButton1Click:Connect(function()
		if hIdx < #history then hIdx += 1 go(history[hIdx], true) end
	end)
	toggleBtn.MouseButton1Click:Connect(function()
		sideOpen = not sideOpen
		sideSpring:set(sideOpen and SIDE_W or 0)
	end)
	setNavState()

	-- pestana inicial: la primera que exista cuando el script termine de armar la ventana
	task.defer(function()
		if current or not alive then return end
		for _, sec in ipairs(secList) do
			if sec.tabs[1] then go(sec.tabs[1], false, true) return end
		end
	end)

	-- ---------------------------------------------------------------
	-- row builders
	-- ---------------------------------------------------------------
	-- kind: "toggle" (ON / OFF) o "click" (CLICK) = sonido de opts.Sound; las filas con Table + Key tambien guardan (opts.OnConfigChanged)
	local function accessor(o, kind)
		if o.Get then return o.Get, (o.Set or o.Callback or function() end) end
		local t, k = o.Table or cfg, o.Key
		local own = o.Table ~= nil and o.Table ~= cfg
		return function() return t[k] end, function(v)
			t[k] = v
			if kind and opts.Sound then pcall(opts.Sound, kind == "toggle" and (v and "ON" or "OFF") or "CLICK") end
			if o.Callback then o.Callback(v) end
			if own then changed() end
		end
	end

	-- cada seccion es una caja con su titulo encima; las filas van dentro, separadas por lineas
	local function section(page, str)
		order += 1
		local holder = create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order}, page.scroll)
		create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
		page.items[#page.items + 1] = {header = true, frame = holder}
		if str then
			local l = makeText(holder, string.upper(str), 11, "sub", true)
			l.Size, l.LayoutOrder = UDim2.new(1, 0, 0, 20), 1
			create("UIPadding", {PaddingLeft = UDim.new(0, 4)}, l)
		end
		local box = create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, LayoutOrder = 2}, holder)
		bind(box, "BackgroundColor3", "card")
		roundR(box, 0.7)
		stroke(box, 0, "line")
		create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, box)
		page.box, page.boxRows = box, 0
	end

	-- side = ancho que ocupa el control de la derecha (para que la descripcion no lo pise)
	local function newRow(page, height, ttl, desc, side)
		order += 1
		if not page.box then section(page, nil) end
		local row = create("Frame", {Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order}, page.box)
		bind(row, "BackgroundColor3", "fg")
		roundR(row, 0.5)
		if page.boxRows > 0 then
			bind(create("Frame", {Name = "Sep", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 1), BorderSizePixel = 0}, row), "BackgroundColor3", "line")
		end
		page.boxRows += 1
		page.rows[#page.rows + 1] = create("UIScale", {Scale = 1}, row)
		page.items[#page.items + 1] = {frame = row, key = (ttl or desc) and string.lower((ttl or "") .. " " .. (desc or "")) or ""}
		row.MouseEnter:Connect(function() play(row, TI.fast, {BackgroundTransparency = 0.97}) end)
		row.MouseLeave:Connect(function() play(row, TI.fast, {BackgroundTransparency = 1}) end)
		if ttl then
			local t = makeText(row, ttl, 14, "fg")
			local top = desc or height > 50 -- rows with a control below the title: pin the title to the top
			t.Position = UDim2.fromOffset(14, top and 8 or 0)
			t.Size = top and UDim2.new(0.62, 0, 0, 20) or UDim2.new(0.62, 0, 1, 0)
			if desc then
				-- la descripcion se envuelve en varias lineas y la fila crece (nunca "...")
				local reserve = side or 0
				local d = makeText(row, desc, 11, "sub")
				d.TextWrapped, d.TextTruncate, d.TextYAlignment, d.RichText = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top, true
				d.Position, d.Size = UDim2.fromOffset(14, 29), UDim2.new(1, -(28 + reserve), 0, 16)
				fitText(d, WIDTH - SIDE_W - 31 - 28 - reserve, function(h)
					d.Size = UDim2.new(1, -(28 + reserve), 0, h + 2)
					row.Size = UDim2.new(1, 0, 0, height + math.max(0, h - 13))
				end)
			end
		end
		return row
	end

	local function toggleRow(page, o)
		local get, set = accessor(o, "toggle")
		local row = newRow(page, o.Desc and 54 or 44, o.Title, o.Desc, 60)
		local tb = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(40, 22),
			Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		}, row)
		round(tb, 11)
		stroke(tb, 0, "line")
		local knob = create("Frame", {AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(18, 18), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1)}, tb)
		round(knob, 9)
		bind(tb, "BackgroundColor3", function() return get() and WHITE or T("off") end)
		local tbGrad = accentGradient(tb)
		bind(knob, "BackgroundColor3", function() return get() and T("onacc") or WHITE end)
		local function paint(animate)
			local on = get() and true or false
			local pos = on and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			knob.BackgroundTransparency = on and 0 or 0.45
			local col = on and WHITE or T("off")
			tbGrad.Enabled = on
			knob.BackgroundColor3 = on and T("onacc") or WHITE
			if animate then
				play(knob, TI.spring, {Position = pos, Size = UDim2.fromOffset(18, 18)})
				play(tb, TI.med, {BackgroundColor3 = col})
			else
				knob.Position, knob.Size, tb.BackgroundColor3 = pos, UDim2.fromOffset(18, 18), col
			end
		end
		paint(false)
		refreshers[#refreshers + 1] = function() paint(false) end
		tb.MouseButton1Down:Connect(function() play(knob, TI.fast, {Size = UDim2.fromOffset(23, 18)}) end)
		tb.MouseButton1Click:Connect(function()
			set(not get())
			paint(true)
		end)
		tb.MouseLeave:Connect(function() play(knob, TI.fast, {Size = UDim2.fromOffset(18, 18)}) end)
	end

	local function sliderRow(page, o)
		local get, set = accessor(o)
		local min, max, step = o.Min or 0, o.Max or 1, o.Step or 0.01
		local fmt = o.Format
		local function format(v)
			if type(fmt) == "function" then return fmt(v) end
			if fmt == "pctMax" then return UI.Formats.pct(v / math.max(max, 1e-9) * 100) end
			if type(fmt) == "string" then
				local preset = UI.Formats[fmt]
				return preset and preset(v) or string.format(fmt, v)
			end
			return tostring(v)
		end
		local row = newRow(page, o.Desc and 72 or 62, o.Title, o.Desc)
		local value = makeText(row, "", 13, "sub", true)
		value.AnchorPoint, value.Position, value.Size = Vector2.new(1, 0), UDim2.new(1, -14, 0, 8), UDim2.new(0.3, 0, 0, 20)
		value.TextXAlignment = Enum.TextXAlignment.Center
		value.Size, value.AutomaticSize, value.TextTruncate = UDim2.fromOffset(44, 20), Enum.AutomaticSize.X, Enum.TextTruncate.None
		value.BackgroundTransparency, value.BorderSizePixel, value.TextSize = 0, 0, 12
		bind(value, "BackgroundColor3", "control")
		round(value, 4)
		stroke(value, 0, "line")
		create("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, value)
		local bar = create("Frame", {Position = UDim2.new(0, 14, 1, -20), Size = UDim2.new(1, -28, 0, 3), BorderSizePixel = 0}, row)
		bind(bar, "BackgroundColor3", "off")
		round(bar, 2)
		local fill = create("Frame", {Size = UDim2.fromScale(0, 1), BorderSizePixel = 0}, bar)
		fill.BackgroundColor3 = WHITE
		accentGradient(fill, 0)
		round(fill, 2)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), Position = UDim2.fromScale(0, 0.5),
			BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = Color3.new(1, 1, 1),
		}, bar)
		round(knob, 12)
		bind(knob, "BackgroundColor3", "accent")
		local hit = create("TextButton", {BackgroundTransparency = 1, Text = "", Position = UDim2.new(0, -8, 0.5, -14), Size = UDim2.new(1, 16, 0, 28), ZIndex = 3}, bar)

		local function paint(animate)
			local v = tonumber(get()) or min
			local f = math.clamp((v - min) / (max - min), 0, 1)
			if animate then
				play(fill, TI.fast, {Size = UDim2.fromScale(f, 1)})
				play(knob, TI.fast, {Position = UDim2.fromScale(f, 0.5)})
			else
				fill.Size, knob.Position = UDim2.fromScale(f, 1), UDim2.fromScale(f, 0.5)
			end
			value.Text = format(v)
		end
		local function update(x)
			local w = bar.AbsoluteSize.X
			if w <= 0 then return end
			local f = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
			local v = math.floor((min + f * (max - min)) / step + 0.5) * step
			set(tonumber(string.format("%.3f", math.clamp(v, min, max))))
			paint(true)
		end
		paint(false)
		refreshers[#refreshers + 1] = function() paint(false) end
		-- raton: agarra al pulsar. DEDO: no hace nada al tocar; solo agarra si el dedo se mueve de lado (ver InputChanged mas abajo).
		-- Asi, al hacer scroll hacia arriba / abajo por encima de un slider, el valor nunca cambia.
		hit.InputBegan:Connect(function(input)
			local ut = input.UserInputType
			local isTouch = ut == Enum.UserInputType.Touch
			if ut ~= Enum.UserInputType.MouseButton1 and not isTouch then return end
			activeSlider = {
				update = update, touch = isTouch, start = input.Position, committed = not isTouch,
				commit = function(self)
					self.committed = true
					page.scroll.ScrollingEnabled = false -- ya es un arrastre: la pagina no se desplaza
					play(knob, TI.fast, {Size = UDim2.fromOffset(17, 17)})
				end,
				release = function(self)
					if not self.committed then return end
					page.scroll.ScrollingEnabled = true
					play(knob, TI.spring, {Size = UDim2.fromOffset(12, 12)})
				end,
			}
			if not isTouch then
				activeSlider:commit()
				update(input.Position.X)
			end
		end)
	end

	-- Choice with Multi = true: every option is its own chip you can switch on/off (value = set {Option = true}).
	local function multiChoiceRow(page, o)
		local get, set = accessor(o, "click")
		local options = o.Options or {}
		local n = math.max(#options, 1)
		local minOn = o.Min or 1
		local row = newRow(page, o.Desc and 96 or 80, o.Title, o.Desc)
		local holder = create("Frame", {Position = UDim2.new(0, 14, 1, -42), Size = UDim2.new(1, -28, 0, 30), BackgroundTransparency = 1}, row)
		local function current()
			local v = get()
			if type(v) == "string" then return {[v] = true} end
			return type(v) == "table" and v or {}
		end
		local chips = {}
		local function paint(animate)
			local sel = current()
			for i, c in ipairs(chips) do
				local on = sel[options[i]] == true
				local goals = {
					{c.frame, {BackgroundTransparency = on and 0.88 or 0.97, BackgroundColor3 = on and T("accent") or T("fg")}},
					{c.stroke, {Transparency = on and 0.35 or 0.89, Color = on and T("accent") or T("fg")}},
					{c.btn, {TextColor3 = on and T("accent") or T("sub")}},
				}
				for _, g in ipairs(goals) do
					if animate then play(g[1], TI.med, g[2]) else for k, v in pairs(g[2]) do g[1][k] = v end end
				end
			end
		end
		for i, option in ipairs(options) do
			local frame = create("Frame", {
				Size = UDim2.new(1 / n, -4, 1, -4), Position = UDim2.new((i - 1) / n, 2, 0, 2),
				BorderSizePixel = 0, BackgroundTransparency = 1,
			}, holder)
			round(frame, 5)
			local st = create("UIStroke", {Thickness = 1}, frame)
			local b = create("TextButton", {
				BackgroundTransparency = 1, Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0),
				Font = FONT_BOLD, Text = option, TextSize = 12, AutoButtonColor = false, ZIndex = 2,
			}, holder)
			bind(b, "TextColor3", function() return current()[option] and T("accent") or T("sub") end)
			b.MouseButton1Click:Connect(function()
				ripple(b)
				local sel, nextSel, count = current(), {}, 0
				for _, name in ipairs(options) do
					if sel[name] then nextSel[name] = true count += 1 end
				end
				if nextSel[option] then
					if count <= minOn then return end -- at least Min options always stay on
					nextSel[option] = nil
				else
					nextSel[option] = true
				end
				set(nextSel)
				paint(true)
			end)
			chips[i] = {frame = frame, btn = b, stroke = st}
		end
		paint(false)
		refreshers[#refreshers + 1] = function() paint(false) end
		onTheme[#onTheme + 1] = function() paint(false) end
	end

	local function choiceRow(page, o)
		if o.Multi then return multiChoiceRow(page, o) end
		local get, set = accessor(o, "click")
		local options = o.Options or {}
		local n = #options
		local row = newRow(page, o.Desc and 96 or 80, o.Title, o.Desc)
		local holder = create("Frame", {Position = UDim2.new(0, 14, 1, -42), Size = UDim2.new(1, -28, 0, 30), BorderSizePixel = 0}, row)
		bind(holder, "BackgroundColor3", "control")
		round(holder, 6)
		stroke(holder, 0, "line")
		local thumb = create("Frame", {Size = UDim2.new(1 / n, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BorderSizePixel = 0}, holder)
		thumb.BackgroundColor3 = WHITE
		round(thumb, 4)
		accentGradient(thumb)
		local thumbSpring = newSpring(0, 0.004, function(x, v)
			local stretch = math.min(math.abs(v) * 3, 18)
			thumb.Position, thumb.Size = UDim2.new(x / n, 2 - stretch / 2, 0, 2), UDim2.new(1 / n, stretch - 4, 1, -4)
		end)
		local buttons = {}
		local function indexOf()
			for i, v in ipairs(options) do if v == get() then return i end end
			return 1
		end
		local function paint(animate)
			local idx = indexOf()
			thumbSpring:set(idx - 1, not animate)
			for i, b in ipairs(buttons) do
				local col = (i == idx) and T("onacc") or T("sub")
				if animate then play(b, TI.med, {TextColor3 = col}) else b.TextColor3 = col end
			end
		end
		for i, option in ipairs(options) do
			local b = create("TextButton", {
				BackgroundTransparency = 1, Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0),
				Font = FONT_BOLD, Text = option, TextSize = 12, TextScaled = true, AutoButtonColor = false, ZIndex = 2,
			}, holder)
			create("UITextSizeConstraint", {MaxTextSize = 12, MinTextSize = 8}, b)
			create("UIPadding", {PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3)}, b)
			bind(b, "TextColor3", function() return (get() == option) and T("onacc") or T("sub") end)
			b.MouseButton1Click:Connect(function()
				set(option)
				paint(true)
			end)
			buttons[i] = b
		end
		paint(false)
		refreshers[#refreshers + 1] = function() paint(false) end
	end

	local function keybindRow(page, o)
		local get, set = accessor(o, "click")
		local row = newRow(page, o.Desc and 54 or 44, o.Title, o.Desc, 140)
		local function label() return (o.Prefix or "") .. string.upper(tostring(get() or "")) end
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(128, 28),
			BorderSizePixel = 0, Font = FONT_BOLD, TextSize = 12, AutoButtonColor = false,
			Text = label(), TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		bind(btn, "BackgroundColor3", "control")
		bind(btn, "TextColor3", "fg")
		round(btn, 5)
		local st = stroke(btn, 0, "line")
		pressable(btn)
		refreshers[#refreshers + 1] = function() btn.Text = label() end
		btn.MouseButton1Click:Connect(function()
			if listening then return end
			listening = true
			btn.Text = "PRESS A KEY"
			local blink
			if cfg.Animations then
				blink = TweenService:Create(st, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Transparency = 0.05})
				blink:Play()
			end
			local conn
			conn = UserInputService.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
				conn:Disconnect()
				if blink then blink:Cancel() end
				st.Transparency = 0
				if input.KeyCode ~= Enum.KeyCode.Escape then set(input.KeyCode.Name) end
				win:Refresh()
				task.defer(function() listening = false end)
			end)
		end)
	end

	local function buttonRow(page, o)
		local row = newRow(page, o.Desc and 54 or 44, o.Title, o.Desc, 140)
		local lbl = o.Label or "RUN"
		-- el degradado va en un Frame aparte: un UIGradient sobre el TextButton tambien teñiria el texto
		local face = create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(128, 28),
			BorderSizePixel = 0, BackgroundColor3 = WHITE,
		}, row)
		accentGradient(face)
		round(face, 5)
		local btn = create("TextButton", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Font = FONT_BOLD, TextSize = 12, AutoButtonColor = false, Text = lbl,
		}, face)
		bind(btn, "TextColor3", "onacc")
		local sc = create("UIScale", {Scale = 1}, face)
		btn.MouseButton1Down:Connect(function() play(sc, TI.fast, {Scale = 0.93}) end)
		btn.MouseButton1Up:Connect(function() play(sc, TI.spring, {Scale = 1}) end)
		btn.MouseEnter:Connect(function() play(face, TI.fast, {BackgroundTransparency = 0.12}) end)
		btn.MouseLeave:Connect(function() play(sc, TI.fast, {Scale = 1}) play(face, TI.fast, {BackgroundTransparency = 0}) end)
		local armed = false
		btn.MouseButton1Click:Connect(function()
			ripple(btn)
			if o.Confirm and not armed then
				armed = true
				btn.Text = "CONFIRM?"
				task.delay(2.5, function() if armed then armed = false btn.Text = lbl end end)
				return
			end
			armed = false
			btn.Text = lbl
			if o.Callback then o.Callback() end
		end)
		return btn
	end

	local function infoRow(page, o)
		local row = newRow(page, o.Height or 60)
		local function getText() return type(o.Text) == "function" and o.Text() or tostring(o.Text or "") end
		-- optional look: TextSize (default 12), Bold, Align = "Center" (centered both ways, good for a banner), Color = theme key
		-- ("sub" default, "fg", "accent")
		local centered = o.Align == "Center"
		local l = create("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 1, -20),
			Font = o.Bold and FONT_BOLD or FONT, TextSize = o.TextSize or 12, TextWrapped = true, RichText = true, LineHeight = 1.25,
			TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
			TextYAlignment = centered and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top, Text = getText(),
		}, row)
		bind(l, "TextColor3", o.Color or "sub")
		if not centered then
			fitText(l, WIDTH - SIDE_W - 31 - 28, function(h)
				row.Size = UDim2.new(1, 0, 0, math.max(o.Height or 60, h + 22))
			end)
		end
		refreshers[#refreshers + 1] = function() l.Text = getText() end
	end

	-- ---------------------------------------------------------------
	-- tabs / sub-tabs
	--   win:AddTab(name, {Section = "Gameplay", Icon = "bolt"})  -> tab
	--   tab:SubTab(name, {Icon})  or a {Type = "SubTab", Title = "..."} row inside tab:Build({...})
	-- ---------------------------------------------------------------
	local makeApi
	makeApi = function(n)
		local api = {Node = n}
		local function P() return pageOf(n) end
		function api:Section(t) section(P(), type(t) == "table" and t.Title or t) end
		function api:Toggle(o) toggleRow(P(), o) end
		function api:Slider(o) sliderRow(P(), o) end
		function api:Choice(o) choiceRow(P(), o) end
		function api:Keybind(o) keybindRow(P(), o) end
		function api:Button(o) return buttonRow(P(), o) end
		function api:Info(o) infoRow(P(), o) end
		function api:Custom(height, builder)
			local row = newRow(P(), height)
			if builder then builder(row, win.Helpers) end
			return row
		end
		function api:SubTab(subName, so)
			if n.kind ~= "tab" then warn("[EgoUI] sub-tabs only go under a tab") return api end
			for _, s in ipairs(n.subs) do
				if s.title == subName then return makeApi(s) end -- misma sub-pestana: se reutiliza
			end
			so = so or {}
			local s = addNode("sub", subName, so.Icon or "document", n, n.section)
			n.subs[#n.subs + 1] = s
			ensureChev(n)
			renumber()
			relayout()
			paintNode(n, false, true)
			paintNode(s, false, true)
			-- la pestana abierta que aun no tiene sub-pestanas pasa a la primera en cuanto aparece
			if current == n and #n.subs == 1 and not (n.page and #n.page.items > 0) then go(n, true, true) end
			return makeApi(s)
		end
		-- list = filas; una fila {Type = "SubTab", Title = "..."} cambia a esa sub-pestana para las filas que siguen
		function api:Build(list)
			local target = api
			for _, o in ipairs(list) do
				if o.Type == "SubTab" then
					target = api:SubTab(o.Title, o)
				else
					local fn = target[o.Type]
					if fn then fn(target, o) else warn("[EgoUI] unknown row type: " .. tostring(o.Type)) end
				end
			end
		end
		return api
	end

	function win:AddTab(tabName, o)
		o = o or {}
		local sec = getSection(o.Section)
		local n = addNode("tab", tabName, o.Icon, nil, sec)
		sec.tabs[#sec.tabs + 1] = n
		renumber()
		relayout()
		paintNode(n, false, true)
		return makeApi(n)
	end

	-- ---------------------------------------------------------------
	-- boton flotante arrastrable (PULL, etc.). El aspecto, el arrastre, el bloqueo de posicion y el limite de pantalla viven aqui;
	-- el script solo dice que hacer al pulsarlo.
	--   local b = win:AddFloatButton({Name, Text, Table = S, KeyX, KeyY, KeySize, KeyVisible, KeyLocked, KeyAlpha, KeyRound, OnTap = fn})
	--   b.Apply()  repinta desde tus valores (llamalo cuando cambies tamano / visibilidad / transparencia)    b.Button = el TextButton
	-- Las claves (KeyX...) son nombres de campos de Table. Posicion = fraccion de la pantalla (0-1). Mover = arrastrar; tocar = OnTap.
	-- ---------------------------------------------------------------
	function win:AddFloatButton(def)
		local tbl = def.Table or cfg
		local function V(key, default)
			local v = key and tbl[key]
			if v == nil then return default end
			return v
		end
		local btn = create("TextButton", {
			Name = def.Name or "FloatButton", AnchorPoint = Vector2.new(0.5, 0.5), Text = def.Text or "", Font = FONT_BOLD, TextSize = 13,
			AutoButtonColor = false, BorderSizePixel = 0, Active = true, ZIndex = 45,
		}, gui)
		local corner = create("UICorner", {CornerRadius = UDim.new(1, 0)}, btn)
		bind(btn, "BackgroundColor3", "accent")
		bind(btn, "TextColor3", "onacc")
		local st = create("UIStroke", {Thickness = 2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, btn)
		local function strokeColor() return V(def.KeyLocked, false) and T("fg") or T("sub") end
		bind(st, "Color", strokeColor)

		local handle = {Button = btn}
		function handle.Apply()
			local size = V(def.KeySize, 64)
			btn.Visible = V(def.KeyVisible, true) and true or false
			btn.Size = UDim2.fromOffset(size, size)
			btn.TextSize = math.clamp(math.floor(size * 0.21), 10, 22)
			btn.BackgroundTransparency = math.clamp(V(def.KeyAlpha, 0.08), 0, 0.92) -- solo el fondo: el borde no cambia
			local maxR = math.floor(size * 0.5)
			corner.CornerRadius = UDim.new(0, math.clamp(math.floor(V(def.KeyRound, maxR)), 0, maxR))
			btn.Position = UDim2.fromScale(math.clamp(V(def.KeyX, 0.84), 0.05, 0.95), math.clamp(V(def.KeyY, 0.66), 0.08, 0.92))
			st.Color = strokeColor()
		end
		function handle.Destroy() pcall(function() btn:Destroy() end) end

		-- arrastrar (si no esta bloqueado) / tocar = OnTap
		local dragging, moved, dStart, dFrom = false, false, nil, nil
		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				moved = false
				dStart = input.Position
				dFrom = Vector2.new(V(def.KeyX, 0.84), V(def.KeyY, 0.66))
				dragging = not V(def.KeyLocked, false)
			end
		end)
		btn.MouseButton1Click:Connect(function()
			if moved then return end
			if opts.Sound then pcall(opts.Sound, "CLICK") end
			if def.OnTap then def.OnTap() end
		end)
		track(UserInputService.InputChanged:Connect(function(input)
			local t = input.UserInputType
			if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
			if dragging and dStart and dFrom then
				local d = input.Position - dStart
				if d.Magnitude > 6 then moved = true end
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local nx = math.clamp(dFrom.X + d.X / math.max(vp.X, 1), 0.05, 0.95)
				local ny = math.clamp(dFrom.Y + d.Y / math.max(vp.Y, 1), 0.08, 0.92)
				if def.KeyX then tbl[def.KeyX] = nx end
				if def.KeyY then tbl[def.KeyY] = ny end
				btn.Position = UDim2.fromScale(nx, ny)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				if dragging and moved then changed() end -- guarda la posicion nueva
				dragging, dStart, dFrom = false, nil, nil
			end
		end))

		handle.Apply()
		return handle
	end

	function win:Refresh() for _, fn in ipairs(refreshers) do fn() end end
	function win:OnTheme(fn) onTheme[#onTheme + 1] = fn end

	-- ---------------------------------------------------------------
	-- dynamic island (notifications) + toasts (when island is off)
	-- ---------------------------------------------------------------
	local ISL_BG = T("bg") -- la isla usa el fondo del tema (igual que la ventana)
	local island = create("Frame", {
		Name = "Island", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, opts.IslandY or 8),
		Size = UDim2.fromOffset(110, 34), BackgroundColor3 = ISL_BG, BorderSizePixel = 0, ClipsDescendants = true,
		Visible = cfg.Island, ZIndex = 50,
	}, islandGui)
	local islandCorner = round(island, 17)
	bind(island, "BackgroundColor3", "bg")
	local islandStroke = stroke(island, 0.15, "accent")
	local islandShine = create("UIGradient", {Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.75), NumberSequenceKeypoint.new(1, 0.1)})}, islandStroke)

	-- fondo del control rapido: mismo degradado que la ventana (tema). Solo se ve con el panel abierto; va DEBAJO de la cabecera (ZIndex 50)
	local quickBg = create("Frame", {Name = "QuickBg", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50}, island)
	local quickBgCorner = round(quickBg, 17)
	bind(create("UIGradient", {Rotation = 70}, quickBg), "Color", function() return ColorSequence.new(T("bg"), T("bg2")) end)

	-- glow: tres capas suaves detras de la isla; laten mientras hay actividad (win:SetIslandPulse)
	local GLOW = {{pad = 3, idle = 0.84, hot = 0.6}, {pad = 7, idle = 0.92, hot = 0.78}, {pad = 13, idle = 0.965, hot = 0.89}}
	for _, g in ipairs(GLOW) do
		g.frame = create("Frame", {
			Name = "IslandGlow", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, (opts.IslandY or 8) - g.pad),
			BackgroundTransparency = g.idle, BorderSizePixel = 0, Visible = cfg.Island, ZIndex = 49,
		}, islandGui)
		bind(g.frame, "BackgroundColor3", "accent")
		g.corner = round(g.frame, 17 + g.pad)
	end
	local function syncHalo()
		for _, g in ipairs(GLOW) do
			g.frame.Size = UDim2.fromOffset(island.Size.X.Offset + g.pad * 2, island.Size.Y.Offset + g.pad * 2)
		end
	end
	island:GetPropertyChangedSignal("Size"):Connect(syncHalo)
	-- las esquinas se redondean mas al crecer (como la isla de iOS); el glow las sigue
	local function setRadius(r, info)
		play(islandCorner, info, {CornerRadius = UDim.new(0, r)})
		play(quickBgCorner, info, {CornerRadius = UDim.new(0, r)})
		for _, g in ipairs(GLOW) do play(g.corner, info, {CornerRadius = UDim.new(0, r + g.pad)}) end
	end
	local function showIsland(on)
		island.Visible = on
		for _, g in ipairs(GLOW) do g.frame.Visible = on end
	end
	local islandText, islandActive, islandKind = opts.IslandText or name, false, nil
	local function dotColor()
		if islandKind == "info" then return T("accent") end
		if islandKind then return KIND[islandKind] or T("accent") end
		return islandActive and T("accent") or T("sub")
	end
	local dot = create("Frame", {Position = UDim2.new(0, 14, 0.5, -4), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0, ZIndex = 51}, island)
	round(dot, 4)
	bind(dot, "BackgroundColor3", dotColor)
	local function islandLabel(sz, bold, col, z)
		return create("TextLabel", {
			BackgroundTransparency = 1, Font = bold and FONT_BOLD or FONT, TextSize = sz, TextColor3 = col,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z,
		}, island)
	end
	local idleLabel = islandLabel(12, true, T("fg"), 51)
	bind(idleLabel, "TextColor3", "fg")
	local icon
	if opts.Icon then
		icon = create("ImageLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(20, 20),
			Image = assetImage(opts.Icon), ScaleType = Enum.ScaleType.Fit, ZIndex = 51,
		}, island)
		dot.Visible = false -- idle: the icon replaces the status dot
	end
	local textX = icon and 36 or 30
	idleLabel.Position, idleLabel.Size, idleLabel.Text = UDim2.fromOffset(textX, 0), UDim2.new(1, -(textX + 10), 1, 0), islandText
	local isTitle = islandLabel(13, true, T("fg"), 51)
	bind(isTitle, "TextColor3", "fg")
	isTitle.Size, isTitle.Visible = UDim2.new(1, -46, 0, 18), false
	local isDesc = islandLabel(12, false, T("sub"), 51)
	bind(isDesc, "TextColor3", "sub")
	isDesc.Position, isDesc.Size, isDesc.Visible = UDim2.fromOffset(30, 29), UDim2.new(1, -46, 0, 18), false
	isDesc.TextWrapped, isDesc.TextTruncate, isDesc.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top
	local function msgHeight(msg, size, width)
		local ok, v = pcall(function() return TextService:GetTextSize(msg, size, FONT, Vector2.new(width, 400)).Y end)
		return ok and math.ceil(v) + 2 or size * 2
	end
	local barTrack = create("Frame", {
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 30, 1, -10), Size = UDim2.new(1, -46, 0, 4),
		BackgroundColor3 = C(60, 60, 66), BorderSizePixel = 0, Visible = false, ZIndex = 51,
	}, island)
	round(barTrack, 2)
	local barFill = create("Frame", {Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, ZIndex = 52}, barTrack)
	round(barFill, 2)
	bind(barFill, "BackgroundColor3", "accent")
	local islandBtn = create("TextButton", {BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 60}, island)

	local function tr(str) return win.Translate and win.Translate(str) or str end
	local function compactSize() return UDim2.fromOffset(math.max(96, textX + 22 + textW(tr(islandText), 12, FONT_BOLD)), 34) end
	island.Size = compactSize()
	syncHalo()

	local queue, busy, current, skip = {}, false, nil, false
	local quickOpen = false -- panel de control rapido (se define mas abajo)
	local quickHide -- cierra el panel al instante (sin animar); lo asigna el bloque de control rapido
	local function expand(it)
		if quickOpen then quickOpen = false if quickHide then quickHide() end end
		islandKind = it.kind
		local hasDesc = it.msg ~= nil and it.msg ~= ""
		local w = math.clamp(math.max(textW(tr(it.title), 13, FONT_BOLD), textW(tr(it.msg or ""), 12, FONT)) + 62, 220, 380)
		local mh = hasDesc and math.max(14, msgHeight(tr(it.msg), 12, w - 50)) or 0
		local h = (hasDesc and 48 + mh or 42) + (it.progress and 12 or 0)
		isDesc.Size = UDim2.new(1, -46, 0, mh + 4)
		local ty = hasDesc and 9 or 12
		idleLabel.Visible = false
		dot.Visible = true
		if icon then icon.Visible = false end
		isTitle.Text, isDesc.Text = it.title, it.msg or ""
		isTitle.Position = UDim2.fromOffset(30, ty)
		isTitle.Visible, isDesc.Visible = true, hasDesc
		dot.Position = UDim2.fromOffset(14, ty + 5)
		barTrack.Visible = it.progress ~= nil
		barFill.Size = UDim2.fromScale(it.progress or 0, 1)
		play(dot, TI.fast, {BackgroundColor3 = dotColor()})
		play(island, TI.spring, {Size = UDim2.fromOffset(w, h)})
		setRadius(h > 52 and 22 or 17, TI.spring)
	end
	local function collapse()
		islandKind = nil
		isTitle.Visible, isDesc.Visible, barTrack.Visible = false, false, false
		idleLabel.Visible = true
		if icon then icon.Visible, dot.Visible = true, false end
		dot.Position = UDim2.new(0, 14, 0.5, -4)
		play(dot, TI.fast, {BackgroundColor3 = dotColor()})
		play(island, TI.med, {Size = compactSize()})
		setRadius(17, TI.med)
	end
	local function runQueue()
		if busy then return end
		busy = true
		task.spawn(function()
			while alive and #queue > 0 do
				local it = table.remove(queue, 1)
				current = it
				expand(it)
				local t0 = os.clock()
				-- a waiting notice shortens the current one so nothing piles up
				while alive and not it.closed and not skip
					and os.clock() - t0 < ((#queue > 0) and math.min(it.duration, 1.2) or it.duration) do
					task.wait(0.05)
				end
				skip, current = false, nil
				if alive and not quickOpen then collapse() end
				task.wait(0.4)
			end
			busy = false
		end)
	end

	function win:SetIsland(text, active)
		if text then
			islandText = text
			idleLabel.Text = text
			if not current and not quickOpen then play(island, TI.med, {Size = compactSize()}) end
		end
		if active ~= nil then
			islandActive = active and true or false
			if not current then play(dot, TI.fast, {BackgroundColor3 = dotColor()}) end
		end
	end
	-- ---------------------------------------------------------------
	-- control rapido dentro de la isla: presets + interruptores + abrir panel (win:SetIslandQuick)
	-- ---------------------------------------------------------------
	local quickDef, quickTouch, quickSession = nil, 0, 0
	local Q_W = 300
	-- colores del panel: salen del tema de la ventana (se leen al construir el panel)
	local function qHint() return T("sub"):Lerp(T("bg"), 0.45) end
	local function qGroup() return T("bg"):Lerp(T("fg"), 0.08) end
	local function qSep() return T("bg"):Lerp(T("fg"), 0.14) end
	local function qOff() return T("off") end
	local quick = create("CanvasGroup", {
		Name = "Quick", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 55,
	}, island)
	local quickScale = create("UIScale", {Scale = 0.92}, quick)
	local presetChips, toggleRows = {}, {}
	local seg = {thumb = nil, w = 0, pad = 3, h = 34, index = {}}
	local ROW_H = 38

	local function refreshQuick()
		local d = quickDef
		if not d then return end
		local cur = d.Current and d.Current() or nil
		-- control segmentado: el selector acento se desliza al preset activo
		local idx = seg.index[cur]
		for name, b in pairs(presetChips) do
			play(b, TI.fast, {TextColor3 = (name == cur) and T("onacc") or T("sub")})
		end
		if seg.thumb then
			if idx then
				seg.grad.Color = accentSeq()
				play(seg.thumb, TI.spring, {Position = UDim2.fromOffset(seg.pad + (idx - 1) * seg.w, seg.pad), BackgroundTransparency = 0})
			else
				play(seg.thumb, TI.fast, {BackgroundTransparency = 1})
			end
		end
		-- interruptores estilo iOS
		for _, r in ipairs(toggleRows) do
			local on = r.def.Get() and true or false
			play(r.track, TI.med, {BackgroundColor3 = on and T("accent") or qOff()})
			play(r.knob, TI.med, {BackgroundColor3 = on and T("onacc") or WHITE})
			play(r.knob, TI.med, {Position = UDim2.fromOffset(on and 18 or 2, 2)})
		end
	end

	local function buildQuick()
		for _, c in ipairs(quick:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		presetChips, toggleRows = {}, {}
		seg.thumb, seg.index = nil, {}
		local d = quickDef
		local y = 44
		local function sectionLabel(txt, hint)
			create("TextLabel", {
				BackgroundTransparency = 1, Text = txt, Font = FONT_BOLD, TextSize = 11, TextColor3 = T("sub"),
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, y), Size = UDim2.fromOffset(Q_W - 40, 14), ZIndex = 56,
			}, quick)
			if hint then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = hint, Font = FONT, TextSize = 10, TextColor3 = qHint(),
					TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(20, y), Size = UDim2.fromOffset(Q_W - 40, 14), ZIndex = 56,
				}, quick)
			end
			y += 20
		end

		-- presets: control segmentado. Toque = aplicar, mantener pulsado = guardar los ajustes actuales ahi
		if d.Presets and #d.Presets > 0 then
			sectionLabel(d.PresetsTitle or "Presets", d.PresetsHint or "Hold to save")
			local n = #d.Presets
			seg.w = (Q_W - 32 - seg.pad * 2) / n
			local track = create("Frame", {
				Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(Q_W - 32, seg.h), BackgroundColor3 = qGroup(), BorderSizePixel = 0, ZIndex = 56,
			}, quick)
			round(track, seg.h / 2)
			seg.thumb = create("Frame", {
				Position = UDim2.fromOffset(seg.pad, seg.pad), Size = UDim2.fromOffset(seg.w, seg.h - seg.pad * 2),
				BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 57,
			}, track)
			seg.grad = create("UIGradient", {Rotation = 12, Color = accentSeq()}, seg.thumb)
			round(seg.thumb, (seg.h - seg.pad * 2) / 2)
			for i, name in ipairs(d.Presets) do
				seg.index[name] = i
				local b = create("TextButton", {
					AutoButtonColor = false, Text = d.Labels and d.Labels[name] or name, Font = FONT_BOLD, TextSize = 13, BorderSizePixel = 0, BackgroundTransparency = 1,
					TextColor3 = T("sub"), ZIndex = 58,
					Position = UDim2.fromOffset(seg.pad + (i - 1) * seg.w, seg.pad), Size = UDim2.fromOffset(seg.w, seg.h - seg.pad * 2),
				}, track)
				presetChips[name] = b
				local down, fired, tok = false, false, 0
				b.MouseButton1Down:Connect(function()
					down, fired, tok = true, false, tok + 1
					local mine = tok
					quickTouch = os.clock()
					play(b, TI.fast, {TextTransparency = 0.45})
					task.delay(0.55, function()
						if down and not fired and tok == mine and quickOpen then
							fired = true
							play(b, TI.spring, {TextTransparency = 0})
							if d.OnPresetSave then d.OnPresetSave(name) end
							refreshQuick()
						end
					end)
				end)
				local function release(trigger)
					if not down then return end
					down = false
					quickTouch = os.clock()
					play(b, TI.fast, {TextTransparency = 0})
					if trigger and not fired then
						if d.OnPreset then d.OnPreset(name) end
						refreshQuick()
					end
				end
				b.MouseButton1Up:Connect(function() release(true) end)
				b.MouseLeave:Connect(function() release(false) end)
			end
			y += seg.h + 16
		end

		-- lista agrupada con interruptores (como Ajustes de iOS)
		if d.Toggles and #d.Toggles > 0 then
			sectionLabel(d.TogglesTitle or "Quick toggles")
			local n = #d.Toggles
			local group = create("Frame", {
				Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(Q_W - 32, n * ROW_H), BackgroundColor3 = qGroup(),
				BorderSizePixel = 0, ZIndex = 56, ClipsDescendants = true,
			}, quick)
			round(group, 14)
			for i, td in ipairs(d.Toggles) do
				local row = create("TextButton", {
					AutoButtonColor = false, Text = "", BackgroundColor3 = T("fg"), BackgroundTransparency = 1, BorderSizePixel = 0,
					Position = UDim2.fromOffset(0, (i - 1) * ROW_H), Size = UDim2.new(1, 0, 0, ROW_H), ZIndex = 57,
				}, group)
				create("TextLabel", {
					BackgroundTransparency = 1, Text = td.Label, Font = FONT, TextSize = 13, TextColor3 = T("fg"),
					TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -78, 1, 0), ZIndex = 58,
				}, row)
				local swTrack = create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(40, 24),
					BackgroundColor3 = qOff(), BorderSizePixel = 0, ZIndex = 58,
				}, row)
				round(swTrack, 12)
				local knob = create("Frame", {
					Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0, ZIndex = 59,
				}, swTrack)
				round(knob, 10)
				if i < n then
					create("Frame", {
						Position = UDim2.fromOffset(14, i * ROW_H - 1), Size = UDim2.new(1, -14, 0, 1),
						BackgroundColor3 = qSep(), BorderSizePixel = 0, ZIndex = 57,
					}, group)
				end
				toggleRows[#toggleRows + 1] = {def = td, track = swTrack, knob = knob}
				row.MouseButton1Down:Connect(function() quickTouch = os.clock() play(row, TI.fast, {BackgroundTransparency = 0.94}) end)
				row.MouseButton1Up:Connect(function() play(row, TI.med, {BackgroundTransparency = 1}) end)
				row.MouseLeave:Connect(function() play(row, TI.med, {BackgroundTransparency = 1}) end)
				row.MouseButton1Click:Connect(function()
					quickTouch = os.clock()
					td.Set(not td.Get())
					refreshQuick()
				end)
			end
			y += n * ROW_H + 16
		end

		return y -- alto total de la isla abierta (y ya incluye el margen de abajo)
	end

	quickHide = function()
		quick.Visible = false
		quick.GroupTransparency = 1
		quickBg.BackgroundTransparency = 1
		idleLabel.TextColor3 = T("fg")
		islandBtn.Size = UDim2.fromScale(1, 1)
	end

	local function openQuick()
		if quickOpen or not quickDef or visible then return end -- con la UI abierta el control rapido no se abre
		while #queue > 0 do table.remove(queue) end
		if current then -- hay un aviso en la isla: se descarta y se abre el control
			current.closed = true
			current = nil
			collapse()
		end
		quickOpen = true
		quickTouch = os.clock()
		local h = buildQuick()
		refreshQuick()
		islandBtn.Size = UDim2.new(1, 0, 0, 34) -- solo la cabecera cierra; el resto son los botones del panel
		quick.Visible = true
		quick.GroupTransparency = 1
		quickScale.Scale = 0.92
		play(island, TI.spring, {Size = UDim2.fromOffset(Q_W, h)})
		play(quickBg, TI.med, {BackgroundTransparency = 0}) -- fondo = tema de la UI
		play(idleLabel, TI.med, {TextColor3 = T("fg")})     -- la cabecera se lee sobre el fondo del tema
		setRadius(30, TI.spring)
		task.delay(0.07, function()
			if not quickOpen then return end
			play(quick, TI.med, {GroupTransparency = 0})
			play(quickScale, TI.spring, {Scale = 1})
		end)
		-- timeout: se cierra solo sin toques; la barra de abajo muestra el tiempo que queda
		quickSession += 1
		local mine, limit = quickSession, quickDef.Timeout or 5
		local timer = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(Q_W / 2, h - 9), Size = UDim2.fromOffset(Q_W - 80, 3),
			BackgroundColor3 = T("accent"), BorderSizePixel = 0, ZIndex = 57,
		}, quick)
		round(timer, 2)
		task.spawn(function()
			while alive and quickOpen and mine == quickSession do
				local left = 1 - (os.clock() - quickTouch) / limit
				if left <= 0 then
					win:CloseIslandQuick()
					break
				end
				timer.Size = UDim2.fromOffset((Q_W - 80) * left, 3)
				task.wait(0.05)
			end
		end)
	end

	function win:CloseIslandQuick()
		if not quickOpen then return end
		quickOpen = false
		play(quick, TI.fast, {GroupTransparency = 1})
		play(quickScale, TI.fast, {Scale = 0.94})
		play(quickBg, TI.med, {BackgroundTransparency = 1})
		play(idleLabel, TI.med, {TextColor3 = T("fg")})
		islandBtn.Size = UDim2.fromScale(1, 1)
		task.delay(cfg.Animations and 0.16 or 0, function()
			if not quickOpen then quick.Visible = false end
		end)
		if not current then
			play(island, TI.med, {Size = compactSize()})
			setRadius(17, TI.med)
		end
	end

	-- def = {PresetsTitle, Presets = {"A", "B"}, Current = fn -> name, OnPreset(name), OnPresetSave(name),
	--        TogglesTitle, Toggles = {{Label, Get = fn, Set = fn(v)}}}; nil = sin panel (toque = abrir/cerrar la ventana)
	function win:SetIslandQuick(def)
		quickDef = def
		if not def then win:CloseIslandQuick() end
	end
	function win:RefreshIslandQuick()
		if quickOpen then refreshQuick() end
	end

	-- pulso del glow: win:SetIslandPulse(true) mientras haya actividad, false al terminar
	local pulsing, pulses = false, {}
	function win:SetIslandPulse(on)
		on = on and true or false
		if on == pulsing then return end
		pulsing = on
		for _, tw in ipairs(pulses) do tw:Cancel() end
		pulses = {}
		for _, g in ipairs(GLOW) do
			if on and cfg.Animations then
				g.frame.BackgroundTransparency = g.idle
				local tw = TweenService:Create(g.frame, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = g.hot})
				tw:Play()
				pulses[#pulses + 1] = tw
			else
				play(g.frame, TI.med, {BackgroundTransparency = on and g.hot or g.idle})
			end
		end
	end

	islandBtn.MouseButton1Click:Connect(function()
		if visible then win:Hide() return end -- UI abierta: la isla solo la cierra; el control rapido no se abre encima
		if quickOpen then win:CloseIslandQuick()
		elseif quickDef then openQuick()
		elseif current then skip = true
		elseif opts.OnIslandClick then opts.OnIslandClick()
		else win:Toggle() end
	end)

	local toastHolder = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28), Size = UDim2.fromOffset(340, 220), BackgroundTransparency = 1,
	}, gui)
	create("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
	}, toastHolder)
	local toastCount = 0
	local function toast(it)
		toastCount += 1
		local hasDesc = it.msg ~= nil and it.msg ~= ""
		local t = create("CanvasGroup", {
			Size = UDim2.fromOffset(300, hasDesc and 34 + math.max(18, msgHeight(it.msg, 11, 254)) or 38), BorderSizePixel = 0, BackgroundTransparency = 0.15,
			GroupTransparency = 1, LayoutOrder = toastCount,
		}, toastHolder)
		bind(t, "BackgroundColor3", "bg")
		round(t, 19)
		stroke(t, 0.6, "accent")
		local pop = create("UIScale", {Scale = 0.85}, t)
		local d = create("Frame", {Position = UDim2.new(0, 16, 0, hasDesc and 12 or 16), Size = UDim2.fromOffset(6, 6), BorderSizePixel = 0}, t)
		round(d, 3)
		bind(d, "BackgroundColor3", function() return (it.kind and KIND[it.kind]) or T("accent") end)
		local a = makeText(t, it.title, 12, "fg", true)
		a.Position, a.Size = UDim2.fromOffset(30, hasDesc and 7 or 0), UDim2.new(1, -44, 0, hasDesc and 18 or 38)
		if hasDesc then
			local b = makeText(t, it.msg, 11, "sub")
			b.TextWrapped, b.TextTruncate, b.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top
			b.Position, b.Size = UDim2.fromOffset(30, 26), UDim2.new(1, -44, 1, -30)
		end
		play(t, TI.med, {GroupTransparency = 0})
		play(pop, TI.spring, {Scale = 1})
		task.delay(math.min(it.duration, 4), function()
			local tw = play(t, TI.med, {GroupTransparency = 1})
			task.delay(tw and 0.35 or 0, function() t:Destroy() end)
		end)
	end

	function win:Notify(ttl, msg, o)
		local handle = {SetProgress = function() end, Close = function() end}
		if not cfg.Notify or not alive then return handle end
		if type(o) == "number" then o = {Duration = o} end
		o = o or {}
		local it = {
			title = tostring(ttl or ""), msg = msg, kind = o.Kind or "info",
			duration = o.Duration or (o.Progress and 30 or 2.4), progress = o.Progress,
		}
		if cfg.Island then
			if #queue >= 3 then table.remove(queue, 1) end
			queue[#queue + 1] = it
			runQueue()
			function handle.SetProgress(f)
				it.progress = math.clamp(f, 0, 1)
				if current == it then
					barTrack.Visible = true
					play(barFill, TI.fast, {Size = UDim2.fromScale(it.progress, 1)})
				end
			end
			function handle.Close() it.closed = true end
		else
			toast(it)
		end
		return handle
	end

	-- ---------------------------------------------------------------
	-- appearance tab (optional)
	-- ---------------------------------------------------------------
	function win:AddAppearanceTab(label, o)
		local t = win:AddTab(label or "Appearance", o)
		local function pct(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end
		t:Build({
			{Type = "Section", Title = "Look"},
			{Type = "Choice", Title = "Theme", Desc = "Pick an accent and glass tint.", Key = "Theme", Options = UI.ThemeOrder,
				Callback = function() applyTheme(true) changed() end},
			{Type = "Choice", Title = "Background Style", Desc = "Pattern on the glass: Dots, Grid, Diamonds, Stripes or None.", Key = "Pattern", Options = PATTERN_ORDER,
				Callback = function() applyPattern() changed() end},
			{Type = "Slider", Title = "Pattern Strength", Desc = "How visible the pattern is.", Key = "PatternStrength", Min = 0, Max = 1, Step = 0.05, Format = pct,
				Callback = function() applyPattern() changed() end},
			{Type = "Slider", Title = "Glass Transparency", Key = "Transparency", Min = 0, Max = 0.85, Step = 0.01,
				Format = function(v) return pct(v / 0.85) end,
				Callback = function(v) play(backdrop, TI.fast, {BackgroundTransparency = v}) changed() end},
			{Type = "Toggle", Title = "Background Blur", Desc = "Frosts the world behind the window.", Key = "Blur",
				Callback = function() applyBlur() changed() end},
			{Type = "Slider", Title = "Blur Amount", Key = "BlurAmount", Min = 0, Max = 24, Step = 1,
				Callback = function() applyBlur() changed() end},
			{Type = "Slider", Title = "UI Scale", Key = "UIScale", Min = 0.7, Max = 1.3, Step = 0.05, Format = pct,
				Callback = function() applyScale() changed() end},
			{Type = "Slider", Title = "Corner Roundness", Key = "Corner", Min = 4, Max = 30, Step = 1,
				Callback = function() applyCorners() changed() end},
			{Type = "Section", Title = "Motion"},
			{Type = "Toggle", Title = "Animations", Desc = "Off = instant, no motion at all.", Key = "Animations",
				Callback = function() changed() end},
			{Type = "Toggle", Title = "Liquid Glass Motion", Desc = "Drifting light and a shimmering edge.", Key = "Sheen",
				Callback = function() win:ApplyGlass() changed() end},
			{Type = "Section", Title = "Notifications"},
			{Type = "Toggle", Title = "Notifications", Desc = "Show notices for events.", Key = "Notify", Callback = changed},
			{Type = "Toggle", Title = "Dynamic Island", Desc = "Notices on a top pill. Off = bottom toasts.", Key = "Island",
				Callback = function(v) showIsland(v) changed() end},
		})
		t:Build({
			{Type = "Section", Title = "Maintenance"},
			{Type = "Button", Title = "Reset Appearance", Desc = "Restores the look to default.", Label = "RESET", Confirm = true,
				Callback = function()
					for k, v in pairs(DEFAULTS) do cfg[k] = v end
					win:ApplyAll()
					win:Refresh()
					changed()
					win:Notify("Appearance", "Reset to defaults")
				end},
		})
		return t
	end

	-- ---------------------------------------------------------------
	-- show / hide / minimize / drag / destroy
	-- ---------------------------------------------------------------
	function win:IsVisible() return visible end
	function win:IsListening() return listening end
	function win:Show(instant)
		if quickOpen then win:CloseIslandQuick() end -- UI y control rapido nunca a la vez
		visible = true
		main.Visible = true
		applyBlur()
		if instant or not cfg.Animations then
			openAnim.Value, main.GroupTransparency = 1, 0
		else
			openAnim.Value = 0.9
			TweenService:Create(openAnim, TI.spring, {Value = 1}):Play()
			play(main, TI.med, {GroupTransparency = 0})
			popRows(currentPage)
		end
	end
	function win:Hide(instant)
		visible = false
		applyBlur()
		if instant or not cfg.Animations then
			main.GroupTransparency, main.Visible = 1, false
		else
			TweenService:Create(openAnim, TI.back, {Value = 0.92}):Play()
			play(main, TI.fast, {GroupTransparency = 1})
			task.delay(0.27, function() if not visible then main.Visible = false end end)
		end
	end
	function win:Toggle() if visible then win:Hide() else win:Show() end end

	local dragging, dragStart, startPos, dragGoal

	-- la ventana nunca sale de la pantalla: la posicion (centro, AnchorPoint 0.5) se limita segun el tamano real (UIScale incluida)
	local function clampWindow(pos)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local sc = cfg.UIScale * fitScale()
		local w = (minimized and MIN_WIDTH or WIDTH) * sc
		local h = (minimized and MIN_HEIGHT or HEIGHT) * sc
		local pad = 6
		local cx = vp.X * pos.X.Scale + pos.X.Offset
		local cy = vp.Y * pos.Y.Scale + pos.Y.Offset
		local loX, hiX = w / 2 + pad, vp.X - w / 2 - pad
		local loY, hiY = h / 2 + pad, vp.Y - h / 2 - pad
		cx = (loX <= hiX) and math.clamp(cx, loX, hiX) or vp.X / 2 -- mas grande que la pantalla: centrada
		cy = (loY <= hiY) and math.clamp(cy, loY, hiY) or vp.Y / 2
		return UDim2.new(pos.X.Scale, cx - vp.X * pos.X.Scale, pos.Y.Scale, cy - vp.Y * pos.Y.Scale)
	end
	local function keepOnScreen() dragGoal = clampWindow(main.Position) end
	if workspace.CurrentCamera then
		track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(keepOnScreen))
	end

	local function setMinimized(v)
		minimized = v
		play(main, TI.med, {Size = UDim2.fromOffset(v and MIN_WIDTH or WIDTH, v and MIN_HEIGHT or HEIGHT)})
		sidebar.Visible, pageArea.Visible, divider.Visible = not v, not v, not v
		sideBg.Visible, sideLine.Visible = not v, (not v) and sideOpen
		toggleBtn.Visible, backBtn.Visible, fwdBtn.Visible, searchFrame.Visible = not v, not v, not v, not v
		keepOnScreen()
	end
	minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)
	closeBtn.MouseButton1Click:Connect(function() win:Hide() end)

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, main.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
		if activeSlider then
			local sl = activeSlider
			if sl.committed then
				sl.update(input.Position.X)
			elseif t == Enum.UserInputType.Touch then
				-- dedo apoyado en el slider: sube / baja = scroll (se suelta el slider); de lado = arrastre
				local d = input.Position - sl.start
				local ax, ay = math.abs(d.X), math.abs(d.Y)
				if ay > 10 and ay > ax then
					activeSlider = nil
				elseif ax > 8 and ax > ay * 1.5 then
					sl:commit()
					sl.update(input.Position.X)
				end
			end
		elseif dragging then
			local d = input.Position - dragStart
			dragGoal = clampWindow(UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y))
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			dragging = false
			if activeSlider then activeSlider:release() activeSlider = nil end
		end
	end))
	track(RunService.RenderStepped:Connect(function(dt)
		stepSprings(dt)
		if cfg.Island and cfg.Animations then islandShine.Rotation = (islandShine.Rotation + dt * 40) % 360 end
		-- el aura sigue a la fila bajo el dedo / raton (tambien al hacer scroll)
		local page = visible and currentPage
		if page then
			local row = page.hover
			if row and row.Parent then
				local s = math.max(mainScale.Scale, 0.01)
				local first = not page.aura.Visible
				page.ys:set((row.AbsolutePosition.Y - page.group.AbsolutePosition.Y) / s, first)
				page.hs:set(row.Size.Y.Offset, first)
				page.aura.Visible = true
			else
				page.aura.Visible = false
			end
		end
		if visible and cfg.Sheen and cfg.Animations then
			local t = os.clock()
			edgeGradient.Rotation = (edgeGradient.Rotation + dt * 18) % 360
			blobA.Position = UDim2.fromScale(0.14 + 0.08 * math.sin(t * 0.45), 0.08 + 0.08 * math.cos(t * 0.35))
			blobB.Position = UDim2.fromScale(0.86 + 0.07 * math.cos(t * 0.4), 0.18 + 0.08 * math.sin(t * 0.5))
		end
		if dragGoal then
			local a = 1 - math.exp(-dt * 24)
			local p = main.Position
			local nx = p.X.Offset + (dragGoal.X.Offset - p.X.Offset) * a
			local ny = p.Y.Offset + (dragGoal.Y.Offset - p.Y.Offset) * a
			if not dragging and math.abs(dragGoal.X.Offset - nx) < 0.5 and math.abs(dragGoal.Y.Offset - ny) < 0.5 then
				main.Position, dragGoal = dragGoal, nil
			else
				main.Position = UDim2.new(dragGoal.X.Scale, nx, dragGoal.Y.Scale, ny)
			end
		end
	end))

	function win:ApplyAll()
		applyTheme(true)
		applyCorners()
		applyScale()
		keepOnScreen() -- otra escala de UI: la ventana sigue dentro de la pantalla
		applyBlur()
		applyPattern()
		win:ApplyGlass()
		showIsland(cfg.Island)
		if not cfg.Island and quickOpen then win:CloseIslandQuick() end
		backdrop.BackgroundTransparency = cfg.Transparency
	end

	function win:Destroy(instant)
		if not alive then return end
		alive = false
		if env.__EgoUIWindows[name] == win then env.__EgoUIWindows[name] = nil end
		local function final()
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			pcall(function() gui:Destroy() end)
			pcall(function() islandGui:Destroy() end)
			pcall(function() blur:Destroy() end)
		end
		if instant then
			final()
		else
			win:Hide()
			task.delay(0.4, final)
		end
	end

	-- boot
	if opts.Visible == false then win:Hide(true) else win:Show() end
	return win
end

return UI
