--!nocheck
--[[
	NeverloseUI: the hub's interface.
	Widgets from "Neverlose Reloaded UI", a Roblox recreation of
	https://github.com/kdt255/Neverlose-Reloaded (Dear ImGui), changed for the hub: touch input,
	scrolling pages, a shorter window on phones, extra rows (keybind, button, text) and, at the
	bottom of the file, the adapter that offers the calls the hub already used.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Library = { Language = 0, Theme = "Dark", ThemeNames = { "Dark", "Light" } }

local floor, ceil, max, min, abs, exp, huge = math.floor, math.ceil, math.max, math.min, math.abs, math.exp, math.huge
local function round(x) return floor(x + 0.5) end
local function clamp(x, a, b) return (x < a and a) or (x > b and b) or x end
local function sat(x) return clamp(x, 0, 1) end

local FONT_ID = "rbxassetid://12187365364" -- Inter
local FontMedium = Font.new(FONT_ID, Enum.FontWeight.Medium)
local FontSemi = Font.new(FONT_ID, Enum.FontWeight.SemiBold)

--[[ ---------------------------------------- Theme ---------------------------------------- ]]

local function rgb(r, g, b, a) return { Color3.new(r, g, b), a or 1 } end
local function u8(r, g, b, a) return { Color3.fromRGB(r, g, b), a or 1 } end

local Palettes = {
	Dark = {
		Text = rgb(.922, .922, .941), Disabled = rgb(.51, .52, .56), Soft = rgb(.76, .77, .81),
		Border = rgb(.118, .129, .173), PopupBorder = rgb(.165, .18, .235),
		FrameInactive = rgb(.098, .11, .149), FrameActive = rgb(.043, .07, .137), TabActive = rgb(.153, .169, .212),
		Button = rgb(.102, .102, .133), ButtonHovered = rgb(.05, .054, .078), ButtonActive = rgb(.07, .074, .098),
		Side = rgb(.071, .078, .114), Top = rgb(.043, .059, .09), Body = rgb(.043, .055, .086),
		Group = rgb(.071, .078, .114), Popup = rgb(.071, .078, .114), FieldBg = u8(25, 27, 36),
		SwitchOff = rgb(.055, .071, .098), SwitchRim = rgb(1, 1, 1, .07), KnobOff = rgb(.498, .529, .557),
		Divider = rgb(1, 1, 1, 30 / 255), LabelOff = u8(150, 150, 150), LabelOn = rgb(1, 1, 1),
		Separator = rgb(.11, .122, .157), Ink = rgb(1, 1, 1), SwatchLine = rgb(1, 1, 1, .08),
	},
	Light = {
		Text = rgb(.11, .118, .145), Disabled = rgb(.463, .482, .529), Soft = rgb(.31, .325, .369),
		Border = rgb(.855, .867, .894), PopupBorder = rgb(.8, .816, .855),
		FrameInactive = rgb(.89, .902, .929), FrameActive = rgb(.82, .859, .957), TabActive = rgb(.851, .871, .918),
		Button = rgb(.906, .914, .937), ButtonHovered = rgb(.867, .878, .906), ButtonActive = rgb(.831, .843, .875),
		Side = rgb(.918, .925, .945), Top = rgb(.957, .961, .973), Body = rgb(.945, .949, .965),
		Group = rgb(.988, .988, .992), Popup = rgb(.965, .969, .98), FieldBg = rgb(.898, .906, .933),
		SwitchOff = rgb(.792, .808, .847), SwitchRim = rgb(0, 0, 0, .06), KnobOff = rgb(1, 1, 1),
		Divider = rgb(0, 0, 0, .1), LabelOff = rgb(.463, .482, .529), LabelOn = rgb(.11, .118, .145),
		Separator = rgb(.855, .867, .894), Ink = rgb(.11, .118, .145), SwatchLine = rgb(0, 0, 0, .12),
	},
}

local Accent = Color3.new(.318, .486, .992)
local White, Black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local T, A = {}, {}

local Fallback = Palettes.Dark -- a theme file may name only some colours; the rest come from here

local function applyPalette()
	local palette = Palettes[Library.Theme] or Fallback
	for name, value in Fallback do
		local entry = palette[name] or value
		T[name], A[name] = entry[1], entry[2]
	end
	T.Title = T.Ink
end
applyPalette()

--[[ ---------------------------------------- Translations --------------------------------- ]]

-- The script sets Library.Translate; without it the English text is shown.
local function tr(text)
	local translate = Library.Translate
	if translate and text ~= "" then
		local ok, result = pcall(translate, text)
		if ok and result then return result end
	end
	return text
end

--[[ ---------------------------------------- Instances ------------------------------------ ]]

local function New(class, props, parent)
	local object = Instance.new(class)
	for key, value in props do object[key] = value end
	if parent then object.Parent = parent end
	return object
end

local function Box(parent, x, y, w, h, color, radius)
	local frame = New("Frame", {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BorderSizePixel = 0,
		BackgroundColor3 = color or White, BackgroundTransparency = color and 0 or 1,
	}, parent)
	if radius then New("UICorner", { CornerRadius = UDim.new(0, radius) }, frame) end
	return frame
end

local function Stroke(frame, color, thickness)
	return New("UIStroke", {
		Color = color or White, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, frame)
end

-- Not every client has UIShadow yet. Those that don't simply go without a shadow.
local function Shadow(parent, blur, transparency, offsetY)
	local ok, shadow = pcall(function()
		return New("UIShadow", {
			BlurRadius = UDim.new(0, blur), Color = Black, Offset = UDim2.fromOffset(0, offsetY or 0), Transparency = transparency,
		}, parent)
	end)
	return ok and shadow or nil
end

local function setXY(frame, x, y) frame.Position = UDim2.fromOffset(x, y) end
local function setWH(frame, w, h) frame.Size = UDim2.fromOffset(w, h) end

--[[ ---------------------------------------- Files ----------------------------------------- ]]

local hasDisk = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	and type(isfolder) == "function" and type(makefolder) == "function" and type(listfiles) == "function"

local Files = { memory = {}, disk = hasDisk }

function Files.folder(path)
	if hasDisk then pcall(function() if not isfolder(path) then makefolder(path) end end) end
end

function Files.write(path, text)
	if not text then return end
	if hasDisk then pcall(writefile, path, text) else Files.memory[path] = text end
end

function Files.read(path)
	if not hasDisk then return Files.memory[path] end
	local ok, text = pcall(function() return isfile(path) and readfile(path) or nil end)
	return ok and text or nil
end

function Files.delete(path)
	if not hasDisk then
		Files.memory[path] = nil
	elseif type(delfile) == "function" then
		pcall(delfile, path)
	end
end

function Files.list(folder)
	local names = {}
	if hasDisk then
		local ok, paths = pcall(listfiles, folder)
		if ok then
			for _, path in paths do table.insert(names, string.match(path, "([^/\\]+)$")) end
		end
	else
		local prefix = folder .. "/"
		for path in Files.memory do
			if string.sub(path, 1, #prefix) == prefix then table.insert(names, string.sub(path, #prefix + 1)) end
		end
	end
	table.sort(names)
	return names
end

local function encodeJSON(value)
	local ok, text = pcall(HttpService.JSONEncode, HttpService, value)
	return ok and text or nil
end

local function decodeJSON(text)
	if not text then return nil end
	local ok, value = pcall(HttpService.JSONDecode, HttpService, text)
	return ok and value or nil
end

local function toHex(color, alpha)
	local text = string.format("%02X%02X%02X", round(color.R * 255), round(color.G * 255), round(color.B * 255))
	if alpha and alpha < 1 then text ..= string.format("%02X", round(alpha * 255)) end
	return text
end

local function fromHex(text)
	if type(text) ~= "string" then return nil end
	local digits = string.gsub(text, "[^%x]", "")
	if #digits ~= 6 and #digits ~= 8 then return nil end
	local function byte(i) return tonumber(string.sub(digits, i, i + 1), 16) end
	return Color3.fromRGB(byte(1), byte(3), byte(5)), #digits == 8 and byte(7) / 255 or 1
end

local function safeName(name) return (string.gsub(name, '[\\/:*?"<>|]', "_")) end

--[[ ---------------------------------------- Screen ---------------------------------------- ]]

local Screen, Stage, StageScale, Probe
local Scale = 1
local Overlays = {}
local TouchPoint = nil

local function guiParent()
	local ok, hidden = pcall(function() return gethui and gethui() end)
	if ok and hidden then return hidden end
	local okCore, core = pcall(function()
		local service = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = service
		probe:Destroy()
		return service
	end)
	if okCore and core then return core end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function buildScreen()
	if Screen then return end
	local parent = guiParent()
	Screen = New("ScreenGui", {
		Name = "PrismaticHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, nil) -- this name is skipped by the font engine
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(Screen) end end)
	Screen.Parent = parent
	Stage = Box(Screen, 0, 0, 0, 0)
	Stage.Size = UDim2.fromScale(1, 1)
	StageScale = New("UIScale", { Scale = 1 }, Stage)
	Probe = New("TextLabel", {
		Text = "", BackgroundTransparency = 1, TextTransparency = 1, Size = UDim2.fromOffset(1000, 40),
		Position = UDim2.fromOffset(-2000, -2000), FontFace = FontMedium, TextSize = 12,
	}, Screen)
	table.clear(Overlays)
	table.insert(Overlays, Screen)
end

local Widths = {}
local function measure(text, size, font)
	local key = (font == FontSemi and "S" or "M") .. size .. text
	local cached = Widths[key]
	if cached then return cached end
	Probe.FontFace, Probe.TextSize, Probe.Text = font or FontMedium, size, text
	local width = Probe.TextBounds.X
	if width > 0 then Widths[key] = width end
	return width
end

-- Inter is a cloud font, so everything measured must wait until it has arrived.
local function preloadFonts()
	local ok, service = pcall(game.GetService, game, "TextService")
	if not ok or not service then return end
	for _, font in { FontMedium, FontSemi } do
		pcall(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = "Neverlose", font, 12, 500
			service:GetTextBoundsAsync(params)
		end)
	end
end

-- Mouse in the same space as AbsolutePosition.
local function mouseAbs() return TouchPoint or (UserInputService:GetMouseLocation() + Screen.AbsolutePosition) end
local function toStage(point) return (point - Stage.AbsolutePosition) / Scale end
local function inside(gui, p)
	local a, s = gui.AbsolutePosition, gui.AbsoluteSize
	return p.X >= a.X and p.Y >= a.Y and p.X < a.X + s.X and p.Y < a.Y + s.Y
end
local function viewport() return Stage.AbsoluteSize / Scale end

--[[ ---------------------------------------- Scopes ---------------------------------------- ]]
-- A scope owns painters (redrawn on theme, language and fades) and hit regions. Its effective
-- alpha is what a pushed ImGuiStyleVar_Alpha would have been.

local Scope = {}
Scope.__index = Scope

local function newScope(parent)
	local scope = setmetatable({ parent = parent, own = 1, alpha = parent and parent.alpha or 1, painters = {}, items = {}, wheels = {}, scrolls = {}, kids = {}, inert = false }, Scope)
	if parent then table.insert(parent.kids, scope) end
	return scope
end

function Scope:paint(fn)
	table.insert(self.painters, fn)
	fn()
	return fn
end

function Scope:refresh()
	self.alpha = self.own * (self.parent and self.parent.alpha or 1)
	for _, fn in self.painters do fn() end
	for _, kid in self.kids do kid:refresh() end
end

function Scope:setAlpha(alpha)
	if self.own ~= alpha then
		self.own = alpha
		self:refresh()
	end
end

local Root = newScope(nil)

--[[ ---------------------------------------- Animation ------------------------------------- ]]

local Moving, Queue, Stepping = {}, {}, false
local Tickers = {}

local function Anim(value, speed, callback, epsilon)
	return setmetatable({ v = value, t = value, speed = speed or 15, cb = callback, eps = epsilon or 0.002 }, { __index = {
		to = function(self, target, newSpeed)
			if newSpeed then self.speed = newSpeed end
			self.t = target
			if self.v ~= target then
				if Stepping then Queue[self] = true else Moving[self] = true end
			end
		end,
		set = function(self, value2)
			self.v, self.t = value2, value2
			Moving[self], Queue[self] = nil, nil
			if self.cb then self.cb(value2) end
		end,
	} })
end

local function Run(fn) Tickers[fn] = true end

local function stepAnimations(dt)
	dt = min(dt, 0.05)
	Stepping = true
	for anim in Moving do
		anim.v += (anim.t - anim.v) * (1 - exp(-anim.speed * dt))
		if abs(anim.t - anim.v) < anim.eps then
			anim.v = anim.t
			Moving[anim] = nil
		end
		if anim.cb then anim.cb(anim.v) end
	end
	for fn in Tickers do
		if fn(dt) == false then Tickers[fn] = nil end
	end
	Stepping = false
	for anim in Queue do Moving[anim] = true end
	table.clear(Queue)
end

--[[ ---------------------------------------- Input ----------------------------------------- ]]
-- ImGui's rules, not Roblox's: the top popup owns the pointer, a press outside only closes,
-- the held widget keeps the pointer, and the first widget submitted wins an overlap.
-- Touch adds: swipe up / down scrolls, sliders wait for a sideways drag, holding shows the tooltip.

local Popups, Windows = {}, {}
local Hover, Held, Dragging = nil, nil, nil
local Tip = { item = nil, time = 0 }
local ShowTip, HideTip
local Press, Fling = nil, nil

local function Hit(scope, gui, handlers)
	handlers.gui = gui
	table.insert(scope.items, handlers)
	return handlers
end

local function Wheel(scope, gui, fn)
	table.insert(scope.wheels, { gui = gui, fn = fn })
end

-- A region that scrolls. fn receives how far the finger (or wheel) moved, in stage pixels.
local function Scroll(scope, gui, fn)
	table.insert(scope.scrolls, { gui = gui, fn = fn })
end

local function pick(scope, p, field)
	if scope.inert or (scope.clip and not inside(scope.clip, p)) then return nil end
	for i = #scope.kids, 1, -1 do
		local found = pick(scope.kids[i], p, field)
		if found then return found end
	end
	for _, item in scope[field] do
		if item.gui.Visible ~= false and not item.off and inside(item.gui, p) then return item end
	end
	return nil
end

local function targetAt(p, field)
	if #Popups > 0 then
		local top = Popups[#Popups]
		return inside(top.frame, p) and pick(top.scope, p, field) or nil
	end
	for i = #Windows, 1, -1 do
		local window = Windows[i]
		if window.frame.Visible and inside(window.frame, p) then return pick(window.scope, p, field) end
	end
	return nil
end

local function setHover(item)
	if Hover == item then return end
	if Hover and Hover.hover then Hover.hover(false) end
	Hover = item
	if item and item.hover then item.hover(true) end
	Tip.item, Tip.time = item, 0
end

-- Floating buttons and the island are drawn above the menu: a press on them is not for us.
local function blocked(p)
	for _, root in Overlays do
		if root.Parent and root.Enabled then
			for _, child in root:GetChildren() do
				if child ~= Stage and child ~= Probe and child:IsA("GuiObject") and child.Visible and inside(child, p) then
					return true
				end
			end
		end
	end
	return false
end

local function updatePointer(dt)
	local p = mouseAbs()
	if Held then
		if Held.drag and not (Press and Press.pending) then Held.drag(p) end
	elseif not Dragging and not (Press and Press.touch) then
		setHover(targetAt(p, "items"))
	end
	if Dragging then Dragging(p) end
	if Press and Press.touch and not Press.mode and Held and Held.tip and not Press.tipShown and os.clock() - Press.time > 0.55 then
		Press.tipShown = true
		ShowTip(Held)
	end
	local wants = Tip.item and Tip.item.tip and not Held and not Dragging and not Press
	if wants then
		Tip.time += dt
		if Tip.time > 0.5 then ShowTip(Tip.item) end
	elseif not (Press and Press.tipShown) then
		HideTip()
	end
end

local closePopupsTo

local function beginDrag(owner, p)
	local grab = toStage(p) - owner.dragTarget
	Dragging = function(point) owner:dragTo(toStage(point) - grab) end
end

local function onPress(p, touch)
	Fling = nil
	Press = nil
	if blocked(p) then return end
	if #Popups > 0 then
		local level = 0
		for i = #Popups, 1, -1 do
			if inside(Popups[i].frame, p) then level = i break end
		end
		if level < #Popups then
			closePopupsTo(level)
			return
		end
	end
	setHover(targetAt(p, "items"))
	Press = { start = p, last = p, touch = touch, time = os.clock(), stamp = os.clock(), speed = 0, scroll = touch and targetAt(p, "scrolls") or nil }
	if Hover then
		Held = Hover
		if Held.down then
			if Press.scroll then Press.pending = true else Held.down(p) end
		end
		return
	end
	if #Popups > 0 then
		if Press.scroll then Press.window = Popups[#Popups] else beginDrag(Popups[#Popups], p) end
		return
	end
	for i = #Windows, 1, -1 do
		local window = Windows[i]
		if window.frame.Visible and inside(window.frame, p) then
			if window.dragTo then
				if Press.scroll then Press.window = window else beginDrag(window, p) end
			end
			return
		end
	end
end

local function onMove(p)
	local press = Press
	if not press or not press.touch then return end
	if press.mode == "scroll" then
		local dy = (p.Y - press.last.Y) / Scale
		local now = os.clock()
		press.speed = press.speed * 0.3 + (dy / max(now - press.stamp, 1 / 240)) * 0.7
		press.stamp, press.last = now, p
		press.scroll.fn(dy)
		return
	end
	if press.mode or press.tipShown then return end
	local d = p - press.start
	if d.Magnitude < 9 then return end
	press.moved = true
	if press.scroll and abs(d.Y) > abs(d.X) then
		press.mode = "scroll"
		press.pending = false
		Held = nil
		setHover(nil)
		press.last, press.stamp = p, os.clock()
		press.scroll.fn(d.Y / Scale)
	else
		press.mode = "drag"
		if Held then
			if press.pending then
				press.pending = false
				Held.down(press.start)
			end
		elseif press.window then
			beginDrag(press.window, press.start)
		end
	end
end

local function onRelease(p)
	local press = Press
	Press = nil
	Dragging = nil
	local item = Held
	Held = nil
	if press and press.mode == "scroll" then
		local speed, target = press.speed, press.scroll
		if os.clock() - press.stamp < 0.1 and abs(speed) > 80 then
			local token = {}
			Fling = token
			Run(function(dt)
				if Fling ~= token then return false end
				target.fn(speed * dt)
				speed *= exp(-4.5 * dt)
				return abs(speed) > 15
			end)
		end
		return
	end
	if press and press.tipShown then
		HideTip()
		return
	end
	if item then
		if press and press.pending then item.down(press.start) end
		if item.up then item.up(p) end
		if item.click and not (press and press.moved) and inside(item.gui, p) then item.click(p) end
	end
end

local Connected = false
local Connections = {}

local function connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(Connections, connection)
	return connection
end

local function connectInput()
	if Connected then return end
	Connected = true
	local finger = nil
	connect(UserInputService.InputBegan, function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch then
			if finger then return end
			finger = input
			TouchPoint = Vector2.new(input.Position.X, input.Position.Y)
			onPress(TouchPoint, true)
		elseif kind == Enum.UserInputType.MouseButton1 then
			TouchPoint = nil
			onPress(mouseAbs(), false)
		elseif kind == Enum.UserInputType.MouseButton2 then
			local p = mouseAbs()
			local item = targetAt(p, "items")
			if item and item.right then item.right(p) end
		elseif kind == Enum.UserInputType.Keyboard and Library.Capture and input.KeyCode ~= Enum.KeyCode.Unknown then
			local capture = Library.Capture
			Library.Capture = nil
			-- stays "capturing" for a moment so the script does not also act on this key
			task.delay(0.1, function() if not Library.Capture then Library.Capturing = false end end)
			capture(input.KeyCode)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input == finger then
			finger = nil
			TouchPoint = Vector2.new(input.Position.X, input.Position.Y)
			onRelease(TouchPoint)
			setHover(nil)
			TouchPoint = Vector2.new(-100000, -100000) -- a lifted finger hovers nothing
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not finger then
			onRelease(mouseAbs())
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if input == finger then
			TouchPoint = Vector2.new(input.Position.X, input.Position.Y)
			onMove(TouchPoint)
		elseif input.UserInputType == Enum.UserInputType.MouseWheel then
			local p = mouseAbs()
			local scroll = targetAt(p, "scrolls")
			local wheel = targetAt(p, "wheels")
			if wheel then
				wheel.fn(input.Position.Z)
			elseif scroll then
				scroll.fn(input.Position.Z * 75)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement and not finger then
			TouchPoint = nil
		end
	end)
	connect(RunService.RenderStepped, function(dt)
		stepAnimations(dt)
		updatePointer(dt)
	end)
end

--[[ ---------------------------------------- Icons ----------------------------------------- ]]
-- Outlines from the original's icon font, 512 units to the em with y running down from the top
-- of the em. They are rasterised with exact coverage to whatever size the widget asks for, then
-- drawn as runs of 1px frames, which is what a baked font atlas amounts to.

local GlyphData = {
	CROSSHAIRS = {512,"500,224,509,227,512,236,512,276,509,285,500,288,470,288,449,353,408,408,353,449,288,470,288,500,285,509,276,512,236,512,227,509,224,500,224,470,159,449,104,408,63,353,42,288,12,288,3,285,0,276,0,236,3,227,12,224,42,224,63,159,104,104,159,63,224,42,224,12,227,3,236,0,276,0,285,3,288,12,288,42,353,63,408,104,449,159,470,224;288,405,329,390,364,364,390,329,405,288,364,288,355,285,352,276,352,236,355,227,364,224,405,224,390,183,364,148,329,122,288,107,288,148,285,157,276,160,236,160,227,157,224,148,224,107,183,122,148,148,122,183,107,224,148,224,157,227,160,236,160,276,157,285,148,288,107,288,122,329,148,364,183,390,224,405,224,364,227,355,236,352,276,352,285,355,288,364;278,234,288,256,278,278,256,288,234,278,224,256,234,234,256,224"},
	MOUSE = {384,"0,352,0,224,384,224,384,352,379,394,363,432,337,465,304,491,266,507,224,512,160,512,118,507,80,491,47,465,21,432,5,394;176,0,176,192,0,192,0,160,5,118,21,80,47,47,80,21,118,5,160,0;224,0,266,5,304,21,337,47,363,80,379,118,384,160,384,192,208,192,208,0"},
	IMAGE = {512,"464,448,48,448,30,444,14,434,4,418,0,400,0,112,4,94,14,78,30,68,48,64,464,64,482,68,498,78,508,94,512,112,512,400,508,418,498,434,482,444;152,136,133,124,112,120,91,124,72,136,60,155,56,176,60,197,72,216,91,228,112,232,133,228,152,216,164,197,168,176,164,155;64,384,448,384,448,272,360,184,344,184,208,320,152,264,136,264,64,336"},
	USER = {448,"314,218,273,247,224,256,175,247,134,218,105,177,96,128,105,79,134,38,175,9,224,0,273,9,314,38,343,79,352,128,343,177;314,288,365,298,408,328,438,371,448,422,448,464,444,482,434,498,418,508,400,512,48,512,30,508,14,498,4,482,0,464,0,422,10,371,40,328,83,298,134,288,151,288,187,300,224,304,261,300,297,288"},
	GLOBE = {496,"336,160,160,160,174,98,195,50,220,18,248,8,276,18,301,50,322,98;155,192,341,192,344,256,341,320,155,320,152,256;477,160,369,160,349,78,319,18,369,39,414,72,450,112;177,18,146,78,127,160,19,160,46,112,82,72,127,39;487,192,496,256,487,320,373,320,376,256,373,192;120,256,123,320,9,320,0,256,9,192,123,192;160,352,336,352,322,414,301,462,276,494,248,504,220,494,195,462,174,414;319,494,350,434,369,352,477,352,450,400,414,440,369,473;19,352,127,352,147,434,177,494,127,473,82,440,46,400"},
	MAGIC = {512,"224,96,208,64,176,48,208,32,224,0,240,32,272,48,240,64;80,160,53,107,0,80,53,53,80,0,107,53,160,80,107,107;432,288,459,341,512,368,459,395,432,448,405,395,352,368,405,341;503,94,512,117,503,139,139,503,117,512,94,503,9,418,0,395,9,373,373,9,395,0,418,9;359,203,446,117,395,66,309,153"},
	SLIDERS_H = {512,"496,384,508,388,512,400,512,432,508,444,496,448,160,448,160,464,156,476,144,480,112,480,100,476,96,464,96,448,16,448,4,444,0,432,0,400,4,388,16,384,96,384,96,368,100,356,112,352,144,352,156,356,160,368,160,384;496,224,508,228,512,240,512,272,508,284,496,288,416,288,416,304,412,316,400,320,368,320,356,316,352,304,352,288,16,288,4,284,0,272,0,240,4,228,16,224,352,224,352,208,356,196,368,192,400,192,412,196,416,208,416,224;496,64,508,68,512,80,512,112,508,124,496,128,288,128,288,144,284,156,272,160,240,160,228,156,224,144,224,128,16,128,4,124,0,112,0,80,4,68,16,64,224,64,224,48,228,36,240,32,272,32,284,36,288,48,288,64"},
	SAVE = {448,"434,130,444,146,448,164,448,432,444,450,434,466,418,476,400,480,48,480,30,476,14,466,4,450,0,432,0,80,4,62,14,46,30,36,48,32,316,32,334,36,350,46;178,398,199,411,224,416,249,411,270,398,283,377,288,352,283,327,270,306,249,293,224,288,199,293,178,306,165,327,160,352,165,377;320,111,316,103,313,100,305,96,76,96,67,99,64,108,64,212,67,221,76,224,308,224,317,221,320,212"},
	CHEVRON_DOWN = {448,"207,381,13,187,6,170,13,153,35,131,52,124,69,130,224,285,379,130,396,124,413,131,435,153,442,170,435,187,241,381,224,389"},
	CHEVRON_RIGHT = {320,"285,273,91,467,74,474,57,467,35,445,28,428,34,411,189,256,34,101,28,84,35,67,57,45,74,38,91,45,285,239,293,256"},
	SEARCH = {512,"505,443,512,460,505,477,477,505,460,512,443,505,343,405,336,388,336,372,276,405,208,416,153,409,104,389,61,355,27,312,7,263,0,208,7,153,27,104,61,61,104,27,153,7,208,0,263,7,312,27,355,61,389,104,409,153,416,208,405,276,372,336,388,336,405,343;118,298,159,327,208,336,257,327,298,298,327,257,336,208,327,159,298,118,257,89,208,80,159,89,118,118,89,159,80,208,89,257"},
	RUNNING = {416,"306,82,290,92,272,96,254,92,238,82,228,66,224,48,228,30,238,14,254,4,272,0,290,4,306,14,316,30,320,48,316,66;114,317,130,342,152,360,162,366,154,387,136,409,109,416,32,416,10,406,0,384,10,362,32,352,99,352;384,224,406,234,416,256,406,278,384,288,330,288,304,281,287,261,267,220,235,298,297,334,317,358,318,388,287,490,276,506,256,512,246,510,228,495,225,470,253,383,168,333,150,318,140,297,136,274,142,252,179,165,164,160,139,167,99,197,76,204,55,192,48,168,61,146,100,116,139,98,181,99,252,120,288,138,314,171,340,224"},
	AWARD = {384,"98,363,122,379,150,384,185,374,133,502,122,512,107,507,70,469,18,471,4,464,2,449,48,337,73,351,82,353,95,360;384,449,382,464,368,471,316,469,279,507,264,512,253,502,201,374,236,384,264,379,288,363,296,356,301,354,313,351,338,337;264,340,240,352,214,346,193,340,172,346,146,352,122,340,117,335,113,332,109,328,106,326,102,325,96,324,90,322,83,320,65,310,55,291,50,274,46,266,41,258,29,245,18,227,18,206,22,188,24,179,22,170,18,153,18,132,29,113,41,101,46,94,50,85,55,67,65,49,83,38,100,34,108,30,116,25,128,12,146,1,167,1,184,6,193,7,202,6,219,1,240,1,258,12,270,25,278,30,286,34,303,38,321,49,331,67,336,85,340,94,345,101,357,113,368,132,368,153,364,170,362,179,364,188,368,206,368,227,357,245,345,258,340,266,336,274,331,291,321,310,303,320,295,322,288,324,284,326,278,328,274,330,270,334;126,108,106,139,99,176,106,213,126,244,157,265,193,272,229,265,260,244,280,213,287,176,280,139,260,108,229,87,193,80,157,87"},
	WIND = {512,"157,256,192,262,222,280,245,306,255,339,252,380,232,416,200,440,160,448,127,442,98,426,77,401,66,370,69,358,82,352,114,352,124,354,130,362,141,378,160,384,174,381,184,372,192,347,180,328,158,320,16,320,4,316,0,304,0,272,4,260,16,256;16,224,4,220,0,208,0,176,4,164,16,160,350,160,372,152,384,133,376,108,366,99,352,96,333,102,322,118,316,126,306,128,274,128,261,122,258,110,272,75,298,48,334,34,373,34,398,44,420,60,436,82,446,107,446,150,426,188,393,215,352,224;400,256,449,266,488,298,510,343,509,395,498,423,478,448,453,467,424,477,383,479,345,466,314,440,295,405,297,390,310,384,344,384,358,392,376,410,400,416,418,412,434,402,444,386,448,368,444,350,434,334,418,324,400,320,284,320,268,285,244,256"},
	TINT = {352,"205,22,248,122,274,164,297,196,336,260,348,296,352,334,346,381,329,423,300,460,264,489,222,506,176,512,130,506,88,489,52,460,23,423,6,381,0,334,4,296,16,260,56,196,79,163,104,121,147,22,158,6,176,0,195,6;176,448,188,444,192,432,188,420,176,416,145,410,120,392,102,367,96,336,92,324,80,320,68,324,64,336,72,379,97,415,133,440"},
	BOLT = {320,"297,160,309,163,318,172,318,196,142,500,133,509,121,512,102,503,98,482,144,288,25,288,7,280,1,261,33,21,41,6,57,0,201,0,220,10,224,30,182,160"},
	CLOUD_SHOWERS = {512,"416,128,453,135,484,156,505,187,512,224,505,261,484,292,453,313,416,320,96,320,59,313,28,292,7,261,0,224,5,194,18,168,40,147,66,133,64,112,72,69,97,33,133,8,176,0,207,4,234,16,258,36,275,61,302,39,336,32,367,38,392,56,410,81,416,112,414,128;64,384,64,464,60,476,48,480,36,476,32,464,32,384,36,372,48,368,60,372;160,416,160,496,156,508,144,512,132,508,128,496,128,416,132,404,144,400,156,404;256,384,256,464,252,476,240,480,228,476,224,464,224,384,228,372,240,368,252,372;352,416,352,496,348,508,336,512,324,508,320,496,320,416,324,404,336,400,348,404;448,384,448,464,444,476,432,480,420,476,416,464,416,384,420,372,432,368,444,372"},
	SNOWFLAKE = {448,"441,345,448,354,447,366,431,393,422,401,410,399,377,379,383,405,382,416,373,424,358,428,346,426,339,417,320,346,257,310,257,388,310,441,315,452,310,464,299,475,288,480,277,475,257,456,257,496,252,508,241,512,209,512,198,508,193,496,193,456,173,475,162,480,151,475,139,464,134,452,139,442,193,388,193,310,130,346,111,417,104,426,92,428,77,424,68,417,66,405,73,379,40,399,28,401,19,393,3,366,0,354,9,345,43,326,17,319,7,312,6,300,10,285,16,276,29,274,99,293,163,256,99,219,29,238,16,236,10,227,6,212,7,200,17,193,43,186,9,167,0,158,3,146,19,119,28,111,40,113,73,133,67,107,68,96,77,88,92,84,104,86,111,95,130,166,193,202,193,124,139,71,135,60,139,48,151,37,162,31,173,37,193,56,193,16,198,4,209,0,241,0,252,4,257,16,257,56,277,37,288,32,299,37,311,48,315,60,311,71,257,124,257,202,320,166,339,95,346,86,358,84,373,88,382,96,383,107,377,133,410,113,422,111,431,119,447,146,449,158,441,167,407,186,433,193,443,200,444,212,440,227,434,236,421,238,351,219,287,256,351,293,421,274,434,276,440,285,444,300,443,312,433,319,407,326"},
	FONT = {448,"432,416,444,420,448,432,448,464,444,476,432,480,304,480,292,476,288,464,288,432,292,420,304,416,324,416,300,352,148,352,124,416,144,416,156,420,160,432,160,464,156,476,144,480,16,480,4,476,0,464,0,432,4,420,16,416,39,416,170,54,182,38,200,32,248,32,266,38,278,54,409,416;177,272,271,272,224,143"},
	FONT_CASE = {640,"230,86,351,427,352,432,348,444,336,448,285,448,276,445,270,437,251,384,101,384,82,437,76,445,67,448,16,448,4,444,0,432,1,427,122,86,134,70,152,64,200,64,218,70;130,304,222,304,176,175;624,160,636,164,640,176,640,432,636,444,624,448,592,448,580,444,576,432,576,430,544,444,512,448,463,439,422,410,393,369,384,320,384,288,393,239,422,198,463,169,512,160,544,164,576,178,576,176,580,164,592,160;560,320,560,288,556,270,546,254,530,244,512,240,494,244,478,254,468,270,464,288,464,320,468,338,478,354,494,364,512,368,530,364,546,354,556,338"},
	USER_CIRCLE = {496,"72,80,124,40,183,16,248,8,313,16,372,40,424,80,464,132,488,191,496,256,488,321,464,380,424,432,372,472,313,496,248,504,183,496,124,472,72,432,32,380,8,321,0,256,8,191,32,132;310,130,282,110,248,104,214,110,186,130,166,158,160,192,166,226,186,254,214,274,248,280,282,274,310,254,330,226,336,192,330,158;394,380,377,356,354,336,326,324,296,320,289,321,248,328,207,321,200,320,170,324,142,336,119,356,102,380,144,418,192,440,248,448,304,440,352,418"},
	PROJECT_DIAGRAM = {640,"384,320,406,330,416,352,416,480,406,502,384,512,256,512,234,502,224,480,224,352,234,330,256,320;192,32,192,64,416,64,416,128,192,128,192,176,256,288,224,296,201,320,128,192,32,192,10,182,0,160,0,32,10,10,32,0,160,0,182,10;608,0,630,10,640,32,640,160,630,182,608,192,480,192,458,182,448,160,448,32,458,10,480,0"},
	SKULL = {512,"512,224,506,274,487,321,457,363,418,398,406,411,404,428,413,494,410,506,398,512,320,512,320,456,312,448,296,448,288,456,288,512,224,512,224,456,216,448,200,448,192,456,192,512,114,512,102,506,99,494,108,428,106,411,94,398,55,363,25,321,6,274,0,224,8,165,33,112,75,66,128,29,189,7,256,0,323,7,384,29,437,66,479,112,504,165;115,301,136,315,160,320,184,315,205,301,219,280,224,256,219,232,205,211,184,197,160,192,136,197,115,211,101,232,96,256,101,280;307,301,328,315,352,320,376,315,397,301,411,280,416,256,411,232,397,211,376,197,352,192,328,197,307,211,293,232,288,256,293,280"},
	ADJUST = {512,"80,432,40,380,16,321,8,256,16,191,40,132,80,80,132,40,191,16,256,8,321,16,380,40,432,80,472,132,496,191,504,256,496,321,472,380,432,432,380,472,321,496,256,504,191,496,132,472;256,440,304,434,348,416,386,386,416,348,434,304,440,256,434,208,416,164,386,126,348,96,304,78,256,72"},
	TREE = {384,"379,378,385,390,383,402,375,413,362,416,225,416,225,440,255,489,254,504,241,512,145,512,132,504,131,489,161,440,161,416,24,416,11,413,3,402,1,390,7,378,87,288,56,288,43,285,35,275,33,262,38,251,117,160,88,160,75,156,67,146,65,134,71,122,181,5,193,0,205,5,315,122,321,134,319,146,311,156,298,160,269,160,348,251,353,262,351,275,343,285,330,288,299,288"},
	ELLIPSIS_H = {512,"307,205,323,228,328,256,323,284,307,307,284,323,256,328,228,323,205,307,189,284,184,256,189,228,205,205,228,189,256,184,284,189;381,205,404,189,432,184,460,189,483,205,499,228,504,256,499,284,483,307,460,323,432,328,404,323,381,307,365,284,360,256,365,228;29,205,52,189,80,184,108,189,131,205,147,228,152,256,147,284,131,307,108,323,80,328,52,323,29,307,13,284,8,256,13,228"},
	TIMES = {352,"244,256,344,356,353,378,344,401,322,423,299,432,277,423,177,323,77,423,55,432,32,423,10,401,1,378,10,356,110,256,10,156,1,134,10,111,32,89,55,80,77,89,177,189,277,89,299,80,322,89,344,111,353,134,344,156"},
	FILE_IMPORT = {512,"16,288,128,288,128,352,16,352,4,348,0,336,0,304,4,292;505,105,512,122,512,128,384,128,384,0,390,0,407,7;352,136,359,153,376,160,512,160,512,488,505,505,488,512,152,512,135,505,128,488,128,352,256,352,256,417,258,426,266,432,283,428,379,332,385,320,379,308,283,212,266,208,258,214,256,223,256,288,128,288,128,24,135,7,152,0,352,0"},
	USER_MINUS = {640,"624,208,636,212,640,224,640,256,636,268,624,272,432,272,420,268,416,256,416,224,420,212,432,208;314,218,273,247,224,256,175,247,134,218,105,177,96,128,105,79,134,38,175,9,224,0,273,9,314,38,343,79,352,128,343,177;314,288,365,298,408,328,438,371,448,422,448,464,444,482,434,498,418,508,400,512,48,512,30,508,14,498,4,482,0,464,0,422,10,371,40,328,83,298,134,288,151,288,187,300,224,304,261,300,297,288"},
	LIST_ALT = {512,"464,480,48,480,30,476,14,466,4,450,0,432,0,80,4,62,14,46,30,36,48,32,464,32,482,36,498,46,508,62,512,80,512,432,508,450,498,466,482,476;156,132,144,123,128,120,112,123,100,132,91,144,88,160,91,176,100,188,112,197,128,200,144,197,156,188,165,176,168,160,165,144;156,228,144,219,128,216,112,219,100,228,91,240,88,256,91,272,100,284,112,293,128,296,144,293,156,284,165,272,168,256,165,240;156,324,144,315,128,312,112,315,100,324,91,336,88,352,91,368,100,380,112,389,128,392,144,389,156,380,165,368,168,352,165,336;416,176,416,144,413,135,404,132,204,132,195,135,192,144,192,176,195,185,204,188,404,188,413,185;416,272,416,240,413,231,404,228,204,228,195,231,192,240,192,272,195,281,204,284,404,284,413,281;416,368,416,336,413,327,404,324,204,324,195,327,192,336,192,368,195,377,204,380,404,380,413,377"},
	EXPAND_ALT = {448,"213,315,120,408,153,439,160,451,158,465,150,476,136,480,24,480,7,473,0,456,0,344,4,330,15,322,29,320,41,327,72,360,165,267,176,262,187,267,213,293,218,304;235,197,328,104,295,73,288,61,290,47,298,36,312,32,424,32,441,39,448,56,448,168,444,182,433,190,419,192,407,185,376,152,283,245,272,250,261,245,235,219,230,208"},
	TEXT_HEIGHT = {576,"304,32,316,36,320,48,320,144,316,156,304,160,272,160,260,156,256,144,256,112,200,112,200,416,240,416,252,420,256,432,256,464,252,476,240,480,80,480,68,476,64,464,64,432,68,420,80,416,120,416,120,112,64,112,64,144,60,156,48,160,16,160,4,156,0,144,0,48,4,36,16,32;560,368,569,370,575,378,571,395,491,475,480,480,469,475,389,395,385,378,391,370,400,368,448,368,448,144,400,144,391,142,385,134,389,117,469,37,480,32,491,37,571,117,575,134,569,142,560,144,512,144,512,368"},
	TEXT_SIZE = {640,"624,32,636,36,640,48,640,144,636,156,624,160,592,160,580,156,576,144,576,112,488,112,488,416,528,416,540,420,544,432,544,464,540,476,528,480,368,480,356,476,352,464,352,432,356,420,368,416,408,416,408,112,320,112,320,144,316,156,304,160,272,160,260,156,256,144,256,48,260,36,272,32;304,224,316,228,320,240,320,304,316,316,304,320,272,320,260,316,256,304,256,288,200,288,200,416,224,416,236,420,240,432,240,464,236,476,224,480,96,480,84,476,80,464,80,432,84,420,96,416,120,416,120,288,64,288,64,304,60,316,48,320,16,320,4,316,0,304,0,240,4,228,16,224"},
	CLONE = {512,"464,0,482,4,498,14,508,30,512,48,512,336,508,354,498,370,482,380,464,384,176,384,158,380,142,370,132,354,128,336,128,48,132,30,142,14,158,4,176,0;176,416,384,416,384,464,380,482,370,498,354,508,336,512,48,512,30,508,14,498,4,482,0,464,0,176,4,158,14,142,30,132,48,128,96,128,96,336,102,367,120,392,145,410"},
	RULER_TRIANGLE = {512,"502,452,512,470,509,490,496,507,477,512,35,512,10,502,0,477,0,35,10,10,36,0,60,10,111,62,73,100,73,111,84,123,95,123,134,84,190,141,152,179,152,191,163,202,174,202,213,163,269,220,231,258,231,270,242,281,254,281,292,243,349,299,310,338,310,349,321,360,333,360,371,322,428,378,389,417,389,428,401,439,412,439,450,401;128,384,253,384,128,259"},
	FILL_DRIP = {576,"512,320,548,376,569,418,576,448,571,473,558,494,537,507,512,512,487,507,466,494,453,473,448,448,452,428,464,400,496,344;503,217,512,240,503,262,281,484,250,505,213,512,176,505,145,484,28,367,7,336,0,299,7,262,28,231,123,136,37,50,31,39,37,27,59,5,71,-1,82,5,168,91,250,9,272,0,295,9;386,288,435,240,272,77,213,136,272,195,281,218,272,240,250,249,227,240,168,181,87,263,73,276,66,288"},
	COG = {512,"487,316,493,322,493,330,471,380,438,424,424,427,381,402,352,422,320,437,320,486,318,494,311,498,256,504,202,498,194,494,192,486,192,437,160,422,131,402,89,427,74,424,41,380,19,330,25,316,67,291,64,256,67,221,25,196,19,190,19,182,41,132,74,88,89,86,131,110,160,90,192,75,192,26,194,18,201,14,256,8,311,14,318,18,320,26,320,75,352,90,381,110,423,85,438,88,471,132,493,182,493,190,487,196,445,221,445,291;200,312,225,330,256,336,287,330,312,312,330,287,336,256,330,225,312,200,287,182,256,176,225,182,200,200,182,225,176,256,182,287"},
	SHIELD_ALT = {512,"466,84,488,101,496,128,490,204,474,274,449,337,417,388,382,430,346,464,274,508,238,508,197,487,158,458,121,420,87,376,58,325,36,264,21,198,16,128,24,101,46,84,238,4,256,0,274,4;256,446,303,416,345,377,380,328,408,271,425,208,432,139,256,65"},
	SYNC_ALT = {512,"371,133,318,99,256,88,201,97,152,124,115,164,93,215,89,222,81,224,24,224,14,220,12,210,29,155,58,107,98,66,146,34,198,14,256,8,319,16,376,39,427,77,463,41,475,34,489,36,500,44,504,58,504,192,497,209,480,216,346,216,332,212,324,201,322,187,329,175;32,296,166,296,180,300,188,311,190,325,183,337,141,379,194,413,256,424,311,415,360,388,397,348,419,297,423,290,431,288,488,288,498,292,500,302,483,357,454,405,414,446,366,478,314,498,256,504,193,496,136,473,85,435,49,471,37,478,23,476,12,468,8,454,8,320,15,303"},
	MUSIC = {512,"470,2,480,0,502,10,512,32,512,384,505,409,484,430,453,443,416,448,379,443,348,430,327,409,320,384,327,359,348,338,379,325,416,320,448,324,448,139,192,214,192,448,185,473,164,494,133,507,96,512,59,507,28,494,7,473,0,448,7,423,28,402,59,389,96,384,128,388,128,127,134,107,150,96"},
	COPYRIGHT = {512,"80,80,132,40,191,16,256,8,321,16,380,40,432,80,472,132,496,191,504,256,496,321,472,380,432,432,380,472,321,496,256,504,191,496,132,472,80,432,40,380,16,321,8,256,16,191,40,132;373,355,376,347,374,340,349,306,340,302,331,305,322,313,299,326,265,334,234,328,210,310,196,284,191,254,196,224,211,200,234,183,265,178,298,184,327,202,336,205,345,200,367,165,369,159,366,150,354,139,340,131,318,122,263,112,206,122,160,153,129,199,119,255,129,312,160,358,206,390,263,400,323,388,346,377,360,368"},
	COMMENTS = {576,"209,352,151,346,98,327,54,346,9,352,2,347,3,338,22,314,39,284,10,240,1,192,8,150,28,112,62,79,105,53,154,37,209,32,264,37,313,53,356,79,390,112,410,150,417,192,410,234,390,272,356,305,313,331,264,347;539,412,556,442,575,466,576,475,569,480,524,474,480,455,427,474,369,480,308,473,253,453,208,422,177,382,209,384,272,378,328,359,378,328,418,287,441,242,449,192,448,172,500,196,541,230,568,273,577,320,568,368"},
	CLOUD = {640,"538,227,578,242,611,271,633,309,640,352,631,401,602,442,561,471,512,480,144,480,88,470,42,438,10,392,0,336,7,292,27,252,58,220,96,200,96,192,101,150,117,112,143,79,176,53,214,37,256,32,298,38,337,54,370,80,395,112,420,100,448,96,485,103,516,124,537,155,544,192"},
	PLUS = {448,"416,208,438,218,448,240,448,272,438,294,416,304,272,304,272,448,262,470,240,480,208,480,186,470,176,448,176,304,32,304,10,294,0,272,0,240,10,218,32,208,176,208,176,64,186,42,208,32,240,32,262,42,272,64,272,208"},
	TRASH_RESTORE = {448,"53,467,32,128,416,128,395,467,391,484,380,499,365,509,347,512,101,512,83,509,68,499,57,484;123,291,120,310,126,317,135,320,192,320,192,432,196,444,208,448,240,448,252,444,256,432,256,320,313,320,322,317,328,310,325,291,235,197,224,192,213,197;432,32,444,36,448,48,448,80,444,92,432,96,16,96,4,92,0,80,0,48,4,36,16,32,136,32,145,13,154,3,167,0,281,0,294,3,303,13,312,32"},
	CLOUD_UPLOAD_ALT = {640,"538,227,578,242,611,271,633,309,640,352,631,401,602,442,561,471,512,480,144,480,88,470,42,438,10,392,0,336,7,292,27,252,58,220,96,200,96,192,101,150,117,112,143,79,176,53,214,37,256,32,298,38,337,54,370,80,395,112,420,100,448,96,485,103,516,124,537,155,544,192;393,288,402,286,408,278,405,261,299,155,288,150,277,155,171,261,168,278,174,286,183,288,248,288,248,400,252,412,264,416,312,416,324,412,328,400,328,288"},
	SORT_AMOUNT_DOWN = {512,"305,416,316,420,321,432,321,464,316,476,305,480,241,480,230,476,225,464,225,432,230,420,241,416;177,352,186,354,192,362,188,379,108,475,97,480,86,475,6,379,2,362,8,354,17,352,65,352,65,48,70,36,81,32,113,32,124,36,129,48,129,352;433,160,444,164,449,176,449,208,444,220,433,224,241,224,230,220,225,208,225,176,230,164,241,160;369,288,380,292,385,304,385,336,380,348,369,352,241,352,230,348,225,336,225,304,230,292,241,288;497,32,508,36,513,48,513,80,508,92,497,96,241,96,230,92,225,80,225,48,230,36,241,32"},
	GEM = {576,"486,0,576,160,475,160,406,0;358,0,427,160,149,160,218,0;90,0,170,0,101,160,0,160;0,192,101,192,224,444,222,448,219,447;148,192,428,192,291,510,288,512,285,510;352,444,475,192,576,192,357,447,354,448"},
	CLOUD_DOWNLOAD_ALT = {640,"538,227,578,242,611,271,633,309,640,352,631,401,602,442,561,471,512,480,144,480,88,470,42,438,10,392,0,336,7,292,27,252,58,220,96,200,96,192,101,150,117,112,143,79,176,53,214,37,256,32,298,38,337,54,370,80,395,112,420,100,448,96,485,103,516,124,537,155,544,192;405,315,408,298,402,290,393,288,328,288,328,176,324,164,312,160,264,160,252,164,248,176,248,288,183,288,174,290,168,298,171,315,277,421,288,426,299,421"},
	SHARE = {512,"504,190,512,208,504,226,328,378,316,384,302,382,292,373,288,360,288,272,243,274,205,278,146,296,124,311,110,330,101,354,98,383,101,418,111,458,111,469,104,477,83,476,51,447,24,408,6,366,0,322,4,281,15,245,32,215,55,192,83,173,118,158,196,142,288,136,288,56,292,43,302,34,316,32,328,38"},
	COPY = {448,"320,448,320,488,313,505,296,512,24,512,7,505,0,488,0,120,7,103,24,96,96,96,96,392,100,413,112,432,131,444,152,448;320,104,327,121,344,128,448,128,448,392,441,409,424,416,152,416,135,409,128,392,128,24,135,7,152,0,320,0;441,73,448,90,448,96,352,96,352,0,358,0,375,7"},
	TRASH = {448,"432,32,444,36,448,48,448,80,444,92,432,96,16,96,4,92,0,80,0,48,4,36,16,32,136,32,145,13,154,3,167,0,281,0,294,3,303,13,312,32;53,467,32,128,416,128,395,467,391,484,380,499,365,509,347,512,101,512,83,509,68,499,57,484"},
	UNDO = {512,"212,224,12,224,4,220,0,212,0,12,3,3,12,0,60,0,69,3,72,12,72,90,110,55,156,30,205,13,258,8,323,17,382,41,433,82,473,133,497,192,504,256,496,322,472,380,432,432,380,472,321,496,256,504,195,497,140,476,90,440,85,431,89,422,123,388,131,384,140,388,194,421,256,432,302,426,344,409,380,380,409,344,426,302,432,256,426,210,409,168,380,132,344,103,302,86,256,80,214,85,176,100,142,122,114,152,212,152,220,156,224,164,224,212,220,220"},
	CHECK = {512,"174,439,7,273,0,255,7,237,44,201,62,193,80,201,192,313,432,73,450,65,468,73,505,109,512,127,505,145,210,439,192,447"},
	FIRE = {384,"216,24,220,51,234,77,276,124,324,171,347,199,366,234,380,275,384,320,378,370,359,415,328,456,287,487,242,506,192,512,142,506,97,487,56,456,25,415,6,370,0,320,6,270,24,225,55,185,67,178,81,179,92,188,96,202,96,287,101,312,114,333,135,347,159,352,184,347,205,334,219,313,224,288,214,255,192,226,164,199,140,168,128,130,128,107,136,78,150,46,172,11,184,1,199,1,212,9"},
	STAR = {576,"259,18,271,4,288,0,305,4,317,18,382,150,528,172,544,178,554,193,555,211,546,226,440,329,465,475,463,492,452,506,436,512,419,508,288,440,157,508,140,512,124,506,113,492,111,475,136,329,30,226,21,211,22,193,32,178,48,172,194,150"},
	WATER = {576,"562,384,572,390,576,400,576,432,571,444,559,448,518,440,480,422,436,442,385,448,334,442,288,422,244,442,193,448,142,442,96,422,59,440,17,448,5,444,0,432,0,400,4,390,14,384,45,376,71,362,95,352,118,360,151,377,191,384,231,378,264,361,287,352,310,360,343,377,384,384,424,378,456,361,480,353,504,361,531,376;562,240,572,246,576,256,576,288,571,300,559,304,518,296,480,278,436,298,385,304,334,298,288,278,244,298,193,304,142,298,96,278,59,296,17,304,5,300,0,288,0,256,4,246,14,240,45,232,71,218,95,208,118,216,151,233,191,240,231,234,264,217,287,208,310,216,343,233,384,240,424,234,456,217,480,209,504,217,531,232;562,96,572,102,576,112,576,144,571,156,559,160,518,152,480,134,436,154,385,160,334,154,288,134,244,154,193,160,142,154,96,134,59,152,17,160,5,156,0,144,0,112,4,102,14,96,45,88,71,74,95,64,118,72,151,89,191,96,231,90,264,73,287,64,310,72,343,89,384,96,424,90,456,73,480,65,504,73,530,88"},
	PALETTE = {512,"205,5,283,1,356,20,421,58,470,114,502,181,513,255,508,280,494,301,473,315,448,320,368,320,334,328,310,352,299,384,307,418,315,446,309,476,292,499,265,510,217,510,166,496,117,470,74,435,39,389,14,332,1,269,6,203,31,134,76,74,136,30;74,310,97,320,120,310,129,288,120,266,97,256,74,266,65,288;106,182,129,192,152,182,161,160,152,138,129,128,106,138,97,160;234,118,257,128,280,118,289,96,280,74,257,64,234,74,225,96;362,182,385,192,408,182,417,160,408,138,385,128,362,138,353,160"},
	SUN = {512,"189,188,220,167,257,160,294,167,325,188,346,219,353,256,346,293,325,324,294,345,257,352,220,345,189,324,168,293,161,256,168,219;503,240,513,256,503,272,409,319,442,419,438,437,420,441,320,408,272,502,266,510,257,512,241,502,194,408,94,441,76,438,72,419,105,319,11,272,1,256,11,240,105,193,72,93,76,75,94,71,194,104,241,10,257,0,273,10,320,104,420,71,438,75,442,93,409,193;257,384,306,375,348,346,376,305,385,256,376,207,348,166,306,137,257,128,208,137,166,166,138,207,129,256,138,305,166,346,208,375"},
	WAVE_SQUARE = {640,"476,480,324,480,298,470,288,444,288,96,192,96,192,252,182,278,156,288,16,288,4,284,0,272,0,240,4,228,16,224,128,224,128,68,138,42,164,32,316,32,342,42,352,68,352,416,448,416,448,260,458,234,484,224,624,224,636,228,640,240,640,272,636,284,624,288,512,288,512,444,502,470"},
	ATOM = {448,"202,234,225,224,248,234,257,256,248,278,225,288,202,278,193,256;439,128,450,166,441,208,414,256,441,304,450,346,439,384,413,412,375,426,323,426,296,474,263,502,225,512,187,502,154,474,127,426,75,426,37,412,11,384,0,346,9,304,36,256,9,208,0,166,11,128,37,100,75,86,127,86,154,38,187,10,225,0,263,10,296,38,323,86,375,86,413,100;64,352,78,361,108,363,101,323,79,304,64,334;101,189,108,149,105,148,102,148,77,151,64,160,64,178,79,208;191,101,225,114,259,101,242,73,225,64,208,73;259,411,225,398,191,411,208,439,225,448,242,439;168,312,194,330,225,336,256,330,282,312,299,287,305,256,299,225,282,200,256,182,225,176,194,182,168,200,151,225,145,256,151,287;386,352,386,334,371,304,349,323,342,363,372,361;371,208,386,178,386,160,373,151,348,148,345,148,342,149,349,189"},
	CERTIFICATE = {512,"460,256,506,301,512,312,512,324,506,335,495,341,432,357,450,419,450,432,444,443,433,450,420,449,358,431,342,494,336,505,325,512,312,512,302,505,257,459,212,505,202,512,189,512,178,505,172,494,156,431,94,449,81,450,70,443,64,432,64,419,82,357,19,341,8,335,2,324,2,312,8,301,54,256,8,211,2,200,2,188,8,177,19,171,82,155,64,93,64,80,70,69,81,62,94,63,156,81,172,18,178,7,189,0,202,0,212,7,257,54,302,7,313,0,326,1,336,7,342,18,358,81,420,63,433,62,444,69,450,80,450,93,432,155,495,171,506,177,512,188,512,200,506,211"},
	MOUNTAIN = {640,"635,463,640,480,636,495,624,508,608,512,32,512,16,508,4,495,0,480,5,463,293,15,305,4,320,0,335,4,347,15;320,91,218,250,256,288,320,224,405,224"},
	TH = {512,"149,56,149,136,142,153,125,160,24,160,7,153,0,136,0,56,7,39,24,32,125,32,142,39;331,296,324,313,307,320,205,320,188,313,181,296,181,216,188,199,205,192,307,192,324,199,331,216;363,56,370,39,387,32,488,32,505,39,512,56,512,136,505,153,488,160,387,160,370,153,363,136;331,136,324,153,307,160,205,160,188,153,181,136,181,56,188,39,205,32,307,32,324,39,331,56;125,192,142,199,149,216,149,296,142,313,125,320,24,320,7,313,0,296,0,216,7,199,24,192;0,376,7,359,24,352,125,352,142,359,149,376,149,456,142,473,125,480,24,480,7,473,0,456;387,320,370,313,363,296,363,216,370,199,387,192,488,192,505,199,512,216,512,296,505,313,488,320;387,480,370,473,363,456,363,376,370,359,387,352,488,352,505,359,512,376,512,456,505,473,488,480;181,376,188,359,205,352,307,352,324,359,331,376,331,456,324,473,307,480,205,480,188,473,181,456"},
	TH_LARGE = {512,"296,32,488,32,505,39,512,56,512,216,505,233,488,240,296,240,279,233,272,216,272,56,279,39;216,32,233,39,240,56,240,216,233,233,216,240,24,240,7,233,0,216,0,56,7,39,24,32;0,296,7,279,24,272,216,272,233,279,240,296,240,456,233,473,216,480,24,480,7,473,0,456;296,480,279,473,272,456,272,296,279,279,296,272,488,272,505,279,512,296,512,456,505,473,488,480"},
	ROCKET = {512,"505,19,510,56,512,102,504,168,478,224,438,271,384,313,384,417,376,442,357,460,259,509,248,512,231,505,224,488,224,384,202,407,178,416,156,407,105,356,96,332,105,310,128,288,24,288,7,281,0,264,3,253,52,154,70,136,95,128,199,128,241,74,288,34,344,8,410,0,456,2,493,7;356,156,368,165,384,168,400,165,412,156,421,144,424,128,421,112,412,100,400,91,384,88,368,91,356,100,347,112,344,128,347,144"},
	VECTOR_SQUARE = {512,"512,128,502,150,480,160,480,352,502,362,512,384,512,480,502,502,480,512,384,512,362,502,352,480,160,480,150,502,128,512,32,512,10,502,0,480,0,384,10,362,32,352,32,160,10,150,0,128,0,32,10,10,32,0,128,0,150,10,160,32,352,32,362,10,384,0,480,0,502,10,512,32;416,64,416,96,448,96,448,64;64,64,64,96,96,96,96,64;96,448,96,416,64,416,64,448;448,448,448,416,416,416,416,448;416,352,416,160,384,160,362,150,352,128,352,96,160,96,160,128,150,150,128,160,96,160,96,352,128,352,150,362,160,384,160,416,352,416,352,384,362,362,384,352"},
	CLOUD_RAIN = {512,"416,128,453,135,484,156,505,187,512,224,505,261,484,292,453,313,416,320,96,320,59,313,28,292,7,261,0,224,5,194,18,168,40,147,66,133,64,112,72,69,97,33,133,8,176,0,207,4,234,16,258,36,275,61,302,39,336,32,367,38,392,56,410,81,416,112,414,128;88,374,96,368,104,374,127,420,140,443,144,462,140,481,130,498,114,508,96,512,78,508,62,498,52,481,48,462,52,444,65,420;248,374,256,368,264,374,287,420,300,443,304,462,300,481,290,498,274,508,256,512,238,508,222,498,212,481,208,462,212,444,225,420;408,374,416,368,424,374,447,420,460,443,464,462,460,481,450,498,434,508,416,512,398,508,382,498,372,481,368,462,372,444,385,420"},
	BULLSEYE = {496,"72,80,124,40,183,16,248,8,313,16,372,40,424,80,464,132,488,191,496,256,488,321,464,380,424,432,372,472,313,496,248,504,183,496,124,472,72,432,32,380,8,321,0,256,8,191,32,132;118,386,156,416,200,434,248,440,296,434,340,416,378,386,408,348,426,304,432,256,426,208,408,164,378,126,340,96,296,78,248,72,200,78,156,96,118,126,88,164,70,208,64,256,70,304,88,348;158,166,199,137,248,128,297,137,338,166,367,207,376,256,367,305,338,346,297,375,248,384,199,375,158,346,129,305,120,256,129,207;203,301,224,315,248,320,272,315,293,301,307,280,312,256,307,232,293,211,272,197,248,192,224,197,203,211,189,232,184,256,189,280"},
	VOLUME_MUTE = {512,"215,71,227,64,241,66,252,74,256,88,256,424,252,438,241,446,227,448,215,441,126,352,24,352,7,345,0,328,0,184,7,167,24,160,126,160;462,256,507,302,513,313,507,324,484,347,473,353,462,347,416,302,370,347,359,353,348,347,325,324,319,313,325,302,370,256,325,210,319,199,325,188,348,165,359,159,370,165,416,210,462,165,473,159,484,165,507,188,513,199,507,210"},
	MICROPHONE_ALT = {352,"336,192,348,196,352,208,352,256,341,318,308,372,260,411,200,430,200,464,256,464,268,468,272,480,272,496,268,508,256,512,96,512,84,508,80,496,80,480,84,468,96,464,152,464,152,430,111,419,75,399,44,368,11,312,0,248,0,208,4,196,16,192,32,192,44,196,48,208,48,250,56,298,81,340,118,370,163,383,216,378,262,350,294,308,304,256,304,208,308,196,320,192;80,256,80,96,87,59,108,28,139,7,176,0,213,7,244,28,265,59,272,96,187,96,179,98,176,104,176,120,179,126,187,128,272,128,272,160,187,160,179,162,176,168,176,184,179,190,187,192,272,192,272,224,187,224,179,226,176,232,176,248,179,254,187,256,272,256,265,293,244,324,213,345,176,352,139,345,108,324,87,293"},
	FILM = {512,"488,64,505,71,512,88,512,424,505,441,488,448,480,448,480,428,477,419,468,416,428,416,419,419,416,428,416,448,96,448,96,428,93,419,84,416,44,416,35,419,32,428,32,448,24,448,7,441,0,424,0,88,7,71,24,64,32,64,32,84,35,93,44,96,84,96,93,93,96,84,96,64,416,64,416,84,419,93,428,96,468,96,477,93,480,84,480,64;96,372,96,332,93,323,84,320,44,320,35,323,32,332,32,372,35,381,44,384,84,384,93,381;96,276,96,236,93,227,84,224,44,224,35,227,32,236,32,276,35,285,44,288,84,288,93,285;96,180,96,140,93,131,84,128,44,128,35,131,32,140,32,180,35,189,44,192,84,192,93,189;368,388,368,292,365,283,356,280,156,280,147,283,144,292,144,388,147,397,156,400,356,400,365,397;368,220,368,124,365,115,356,112,156,112,147,115,144,124,144,220,147,229,156,232,356,232,365,229;480,372,480,332,477,323,468,320,428,320,419,323,416,332,416,372,419,381,428,384,468,384,477,381;480,276,480,236,477,227,468,224,428,224,419,227,416,236,416,276,419,285,428,288,468,288,477,285;480,180,480,140,477,131,468,128,428,128,419,131,416,140,416,180,419,189,428,192,468,192,477,189"},
	EXTERNAL_LINK_ALT = {512,"432,320,444,324,448,336,448,464,444,482,434,498,418,508,400,512,48,512,30,508,14,498,4,482,0,464,0,112,4,94,14,78,30,68,48,64,208,64,220,68,224,80,224,112,220,124,208,128,64,128,64,448,384,448,384,336,388,324,400,320;488,0,505,7,512,24,512,152,508,166,497,174,483,176,471,169,435,133,192,377,175,384,158,377,135,354,128,337,135,320,379,77,343,41,336,29,338,15,346,4,360,0"},
}


local GlyphCache, RasterCache = {}, {}

local function glyphContours(name)
	local cached = GlyphCache[name]
	if cached then return cached end
	local data = assert(GlyphData[name], name)
	local contours, x0, y0, x1, y1 = {}, huge, huge, -huge, -huge
	for part in string.gmatch(data[2], "[^;]+") do
		local c, i = {}, 0
		for number in string.gmatch(part, "-?%d+") do
			i += 1
			local value = tonumber(number)
			c[i] = value
			if i % 2 == 1 then x0, x1 = min(x0, value), max(x1, value) else y0, y1 = min(y0, value), max(y1, value) end
		end
		table.insert(contours, c)
	end
	cached = { adv = data[1], contours = contours, x0 = x0, y0 = y0, x1 = x1, y1 = y1 }
	GlyphCache[name] = cached
	return cached
end

local function addSpan(cov, a, b, weight, width)
	if b <= 0 or a >= width then return end
	a, b = max(a, 0), min(b, width)
	local i0, i1 = floor(a), floor(b)
	if i0 == i1 then
		cov[i0] = (cov[i0] or 0) + (b - a) * weight
		return
	end
	cov[i0] = (cov[i0] or 0) + (i0 + 1 - a) * weight
	for i = i0 + 1, i1 - 1 do cov[i] = (cov[i] or 0) + weight end
	if b > i1 then cov[i1] = (cov[i1] or 0) + (b - i1) * weight end
end

local byX = function(a, b) return a[1] < b[1] end

-- contours: lists of x,y in design pixels. device: how many device pixels one design pixel is.
local function rasterize(contours, unit, device)
	local k = unit * device
	local edges, minX, minY, maxX, maxY = {}, huge, huge, -huge, -huge
	for _, c in contours do
		local n = #c // 2
		for i = 1, n do
			local x1, y1 = c[i * 2 - 1] * k, c[i * 2] * k
			local j = i % n + 1
			local x2, y2 = c[j * 2 - 1] * k, c[j * 2] * k
			minX, maxX, minY, maxY = min(minX, x1), max(maxX, x1), min(minY, y1), max(maxY, y1)
			if y1 < y2 then
				table.insert(edges, { y1, y2, x1, (x2 - x1) / (y2 - y1), 1 })
			elseif y2 < y1 then
				table.insert(edges, { y2, y1, x2, (x1 - x2) / (y1 - y2), -1 })
			end
		end
	end
	local x0, y0 = floor(minX), floor(minY)
	local width, height = ceil(maxX) - x0, ceil(maxY) - y0
	local rects, open = {}, {}
	local SUB = 5
	for row = 0, height - 1 do
		local cov = {}
		for s = 0, SUB - 1 do
			local y = y0 + row + (s + 0.5) / SUB
			local hits = {}
			for _, e in edges do
				if y >= e[1] and y < e[2] then table.insert(hits, { e[3] + (y - e[1]) * e[4], e[5] }) end
			end
			table.sort(hits, byX)
			local winding = 0
			for i = 1, #hits - 1 do
				winding += hits[i][2]
				if winding ~= 0 then addSpan(cov, hits[i][1] - x0, hits[i + 1][1] - x0, 1 / SUB, width) end
			end
		end
		local nextOpen, x = {}, 0
		while x < width do
			local level = floor(min(cov[x] or 0, 1) * 15 + 0.5)
			local start = x
			repeat x += 1 until x >= width or floor(min(cov[x] or 0, 1) * 15 + 0.5) ~= level
			if level > 0 then
				local key = start * 4096 + (x - start) * 16 + level
				local rect = open[key]
				if rect then
					rect[4] += 1
				else
					rect = { start, row, x - start, 1, level / 15 }
					table.insert(rects, rect)
				end
				nextOpen[key] = rect
			end
		end
		open = nextOpen
	end
	return { x0 = x0, y0 = y0, w = width, h = height, rects = rects }
end

local Shapes = setmetatable({}, { __mode = "k" })
local LazyRoots = {}

local ShapeMeta = {}
ShapeMeta.__index = ShapeMeta

function ShapeMeta:rebuild()
	if self.deferred then return end
	local key = self.key and (self.key .. "@" .. Scale)
	local raster = key and RasterCache[key]
	if not raster then
		raster = rasterize(self.contours, self.unit, Scale)
		if key then RasterCache[key] = raster end
	end
	for _, frame in self.frames do frame:Destroy() end
	table.clear(self.frames)
	self.raster = raster
	-- Offsets are whole numbers, so the holder rounds up and each run is placed by its share of
	-- the holder's real device size. Every run then lands on an exact device pixel at any scale.
	local holderW, holderH = ceil(raster.w / Scale), ceil(raster.h / Scale)
	local deviceW, deviceH = holderW * Scale, holderH * Scale
	for _, r in raster.rects do
		table.insert(self.frames, New("Frame", {
			BorderSizePixel = 0, BackgroundColor3 = self.color,
			BackgroundTransparency = 1 - r[5] * self.alpha,
			Position = UDim2.fromScale(r[1] / deviceW, r[2] / deviceH),
			Size = UDim2.fromScale(r[3] / deviceW, r[4] / deviceH),
		}, self.holder))
	end
	setWH(self.holder, holderW, holderH)
	self:at(self.px, self.py)
end

function ShapeMeta:at(x, y)
	self.px, self.py = x, y
	if self.raster then setXY(self.holder, x + self.raster.x0 / Scale, y + self.raster.y0 / Scale) end
	return self
end

function ShapeMeta:paint(color, alpha)
	alpha = alpha or 1
	if self.color == color and self.alpha == alpha then return self end
	local changed = self.color ~= color
	self.color, self.alpha = color, alpha
	if self.deferred then return self end
	local rects = self.raster.rects
	for i, frame in self.frames do
		if changed then frame.BackgroundColor3 = color end
		frame.BackgroundTransparency = 1 - rects[i][5] * alpha
	end
	return self
end

-- A glyph is positioned by the centre of its ink, as the original does for nearly every icon.
function ShapeMeta:center(cx, cy)
	return self:at(round(cx - self.inkX), round(cy - self.inkY))
end

function ShapeMeta:setVisible(state) self.holder.Visible = state end

local function Shape(parent, contours, unit, key)
	local shape = setmetatable({
		holder = Box(parent, 0, 0, 0, 0), contours = contours, unit = unit or 1, key = key,
		frames = {}, color = White, alpha = 1, px = 0, py = 0, inkX = 0, inkY = 0,
	}, ShapeMeta)
	local lazy = parent
	while lazy and not LazyRoots[lazy] do lazy = lazy.Parent end
	if lazy then
		shape.deferred = true
		table.insert(LazyRoots[lazy], shape)
	else
		shape:rebuild()
	end
	Shapes[shape] = true
	return shape
end

local function flushLazy(root)
	local pending = LazyRoots[root]
	if not pending then return end
	LazyRoots[root] = nil
	for _, shape in pending do
		shape.deferred = false
		shape:rebuild()
	end
end

local function Glyph(parent, name, size)
	local g = glyphContours(name)
	local unit = size / 512
	local shape = Shape(parent, g.contours, unit, name .. "#" .. size)
	shape.inkX, shape.inkY = (g.x0 + g.x1) * 0.5 * unit, (g.y0 + g.y1) * 0.5 * unit
	shape.boxW = g.adv * unit
	shape.name = name
	return shape
end

-- An anti-aliased polyline with square ends, used for the hand-drawn chevrons and the check.
local function strokeContours(points, thickness)
	local contours, half = {}, thickness * 0.5
	for i = 1, #points - 2, 2 do
		local x1, y1, x2, y2 = points[i], points[i + 1], points[i + 2], points[i + 3]
		local dx, dy = x2 - x1, y2 - y1
		local length = math.sqrt(dx * dx + dy * dy)
		local nx, ny = -dy / length * half, dx / length * half
		-- extended by half the width so that the joints overlap
		local ex, ey = dx / length * half, dy / length * half
		local a, b = { x1 - ex + nx, y1 - ey + ny }, { x2 + ex + nx, y2 + ey + ny }
		local c, d = { x2 + ex - nx, y2 + ey - ny }, { x1 - ex - nx, y1 - ey - ny }
		table.insert(contours, { a[1], a[2], b[1], b[2], c[1], c[2], d[1], d[2] })
	end
	return contours
end

local function setRasterScale(scale)
	Scale = scale
	StageScale.Scale = scale
	Stage.Size = UDim2.fromScale(1 / scale, 1 / scale)
	table.clear(Widths)
	for shape in Shapes do
		if shape.holder.Parent then shape:rebuild() end
	end
end

local function repaintAll()
	applyPalette()
	Root:refresh()
end

--[[ ---------------------------------------- Text ------------------------------------------ ]]

-- From the live client: Inter's capitals start 2px below a Top-aligned label's top edge.
local CapCentre = { [11] = 6, [12] = 6.4, [14] = 7.5 }

-- Top of a label whose capitals are centred on cy.
local function capY(cy, size)
	return round(cy - CapCentre[size])
end

local function Label(parent, text, x, y, size, font, color)
	return New("TextLabel", {
		Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(max(measure(text, size, font) + 4, 4), ceil(size * 1.3)),
		BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = font or FontMedium, TextSize = size,
		TextColor3 = color or White, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, parent)
end

local function setText(label, text, size, font)
	if label.Text ~= text then
		label.Text = text
		label.Size = UDim2.fromOffset(max(measure(text, size, font) + 4, 4), label.Size.Y.Offset)
	end
end

local function wrapLines(text, size, width, font)
	local lines = {}
	for paragraph in string.gmatch(text .. "\n", "([^\n]*)\n") do
		local line = ""
		for word in string.gmatch(paragraph, "%S+") do
			local joined = line == "" and word or (line .. " " .. word)
			if line ~= "" and measure(joined, size, font) > width then
				table.insert(lines, line)
				line = word
			else
				line = joined
			end
		end
		table.insert(lines, line)
	end
	return lines
end

-- A label held to a rectangle. If it overflows it fades at the edge and creeps along while hovered.
local function ScrollText(parent, x, y, w, h, size, font)
	local clip = Box(parent, x, y, w, h)
	clip.ClipsDescendants = true
	local label = Label(clip, "", 0, capY(h * 0.5, size), size, font)
	local object = { clip = clip, label = label, scroll = 0, over = 0, hovered = false, text = nil, wait = 0 }
	local fade = New("UIGradient", { Enabled = false }, label)

	local function refreshFade()
		label.Position = UDim2.fromOffset(-round(object.scroll), label.Position.Y.Offset)
		if object.over <= 0 then
			fade.Enabled = false
			return
		end
		local width = object.textW
		local rectW = clip.Size.X.Offset
		local band = min(18, rectW * 0.4)
		local left, right = sat(object.scroll / band), sat((object.over - object.scroll) / band)
		local a0 = object.scroll / width
		local a1 = (object.scroll + band) / width
		local b0 = (object.scroll + rectW - band) / width
		local b1 = (object.scroll + rectW) / width
		local keys = { NumberSequenceKeypoint.new(0, left > 0 and 1 or 0) }
		local function add(t, v)
			t = clamp(t, 0.0001, 0.9999)
			if t > keys[#keys].Time + 0.0005 then table.insert(keys, NumberSequenceKeypoint.new(t, v)) end
		end
		add(a0, left)
		add(a1, 0)
		add(b0, 0)
		add(b1, right)
		table.insert(keys, NumberSequenceKeypoint.new(1, right > 0 and 1 or 0))
		fade.Transparency = NumberSequence.new(keys)
		fade.Enabled = true
	end

	local ticking = false
	local function ensureTicker()
		if ticking then return end
		ticking = true
		Run(function(dt)
			if object.over > 0 and object.hovered then
				object.wait += dt
				if object.wait >= 0.25 then object.scroll = min(object.over, object.scroll + 40 * dt) end
			else
				object.wait = 0
				object.scroll += (0 - object.scroll) * (1 - exp(-14 * dt))
				if object.scroll < 0.01 then object.scroll = 0 end
			end
			refreshFade()
			if object.scroll == 0 and not object.hovered then
				ticking = false
				return false
			end
			return true
		end)
	end

	function object:set(text)
		if self.text == text then return end
		self.text = text
		setText(label, text, size, font)
		self.textW = max(measure(text, size, font), 1)
		self.over = max(0, self.textW - clip.Size.X.Offset)
		self.scroll = 0
		refreshFade()
	end
	function object:paint(color, alpha)
		label.TextColor3 = color
		label.TextTransparency = 1 - alpha
	end
	function object:hover(state)
		self.hovered = state
		if self.over > 0 then ensureTicker() end
	end
	function object:width(w2)
		setWH(clip, w2, h)
		if self.textW then
			self.over = max(0, self.textW - w2)
			refreshFade()
		end
	end
	return object
end

--[[ ---------------------------------------- Popup cards ----------------------------------- ]]

local CurrentWindow
local ZCounter = 100
local function nextZ() ZCounter += 1 return ZCounter end

local Card = {}
Card.__index = Card

local function buildSurface(frame, width, height, rounding, border)
	local surface = Box(frame, 0, 0, width, height, T.Popup, rounding)
	local shadow = Shadow(surface, 26, 0.5, 6)
	local ring
	if border then
		ring = Stroke(Box(frame, 1, 1, width - 2, height - 2, nil, max(rounding - 1, 0)), T.PopupBorder)
	end
	return surface, shadow, ring
end

local function resizeSurface(card, width, height)
	setWH(card.surface, width, height)
	if card.ring then setWH(card.ring.Parent, width - 2, height - 2) end
	setWH(card.frame, width, height)
end

function Card:paintSurface()
	local a = self.scope.alpha
	self.surface.BackgroundColor3, self.surface.BackgroundTransparency = T.Popup, 1 - a
	if self.shadow then self.shadow.Transparency = 1 - 0.5 * a end
	if self.ring then
		self.ring.Color = T.PopupBorder
		self.ring.Transparency = 1 - a
	end
end

local function newCard(o)
	local width, padding = o.width or 240, o.padding or 10
	local rounding = o.rounding or 12
	local frame = Box(Stage, 0, 0, width, 40)
	frame.Visible, frame.Active, frame.Name = false, true, o.name or "Card"
	local surface, shadow, ring = buildSurface(frame, width, 40, rounding, o.border ~= false)
	local content = Box(frame, 0, 0, width, 40)
	local card = setmetatable({
		frame = frame, surface = surface, shadow = shadow, ring = ring, content = content,
		width = width, height = 40, padding = padding, build = o.build, place = o.place,
		scope = newScope(Root), state = 0, isOpen = false, built = false, base = Vector2.zero, drag = Vector2.zero, dragTarget = Vector2.zero,
	}, Card)
	card.scope.own = 0
	card.scope:paint(function() card:paintSurface() end)
	return card
end

function Card:setHeight(height)
	self.height = height
	resizeSurface(self, self.width, height)
	setWH(self.content, self.width, height)
	self:paintSurface()
end

function Card:apply()
	local p = self.base + self.drag
	setXY(self.frame, round(p.X), round(p.Y))
	self:paintSurface()
end

function Card:dragTo(target)
	self.dragTarget = target
	if self.dragging then return end
	self.dragging = true
	Run(function(dt)
		self.drag = self.drag:Lerp(self.dragTarget, 1 - exp(-20 * dt))
		if (self.dragTarget - self.drag).Magnitude < 0.5 then self.drag = self.dragTarget end
		self:apply()
		if self.drag == self.dragTarget then
			self.dragging = false
			return false
		end
		return true
	end)
end

function Card:startFade()
	if self.fading then return end
	self.fading = true
	Run(function(dt)
		local value = self.state
		if self.isOpen then
			value += (1 - value) * (1 - exp(-15 * dt))
			if value > 0.998 then value = 1 end
		else
			value = max(0, value - dt / 0.16)
			if value < 0.01 then value = 0 end
		end
		self.state = value
		self.scope:setAlpha(value)
		if value == 0 then self.frame.Visible = false end
		if (self.isOpen and value == 1) or value == 0 then
			self.fading = false
			return false
		end
		return true
	end)
end

function Card:open(level, ...)
	closePopupsTo(level or 0)
	self.level = #Popups + 1
	if not self.built then
		self.built = true
		if self.build then self.build(self) end
	end
	if self.onOpen then self.onOpen(...) end
	self.drag, self.dragTarget = Vector2.zero, Vector2.zero
	if self.place then self.base = self.place(self, ...) end
	self.isOpen = true
	table.insert(Popups, self)
	self.frame.ZIndex = nextZ()
	self.frame.Visible = true
	self:apply()
	self:startFade()
	if self.onState then self.onState(true) end
end

function Card:close()
	self.isOpen = false
	self:startFade()
	if self.onState then self.onState(false) end
end

function Card:destroy()
	if self.isOpen then closePopupsTo((self.level or 1) - 1) end
	local index = table.find(Root.kids, self.scope)
	if index then table.remove(Root.kids, index) end
	self.frame:Destroy()
end

closePopupsTo = function(level)
	for i = #Popups, level + 1, -1 do
		local card = table.remove(Popups, i)
		card:close()
	end
end

local function keepOnScreen(card, x, y, margin)
	margin = margin or 10
	local view = viewport()
	return Vector2.new(clamp(x, margin, max(margin, view.X - card.width - margin)), clamp(y, margin, max(margin, view.Y - card.height - margin)))
end

-- Beside the click, centred on its row, outside the menu when there is room.
local function placeBeside(card, click)
	local x, y = click.X + 45, click.Y
	if CurrentWindow then
		local a = CurrentWindow:pos()
		local top, bottom = a.Y, a.Y + CurrentWindow.h
		y = clamp(y, top + 16 + card.height * 0.5, max(top + 16 + card.height * 0.5, bottom - 16 - card.height * 0.5))
	end
	return keepOnScreen(card, x, y - card.height * 0.5)
end

--[[ ---------------------------------------- Tooltip --------------------------------------- ]]

local TipFrame, TipTitle, TipBody, TipOwner, TipCard
local TipAlpha = 0

local function buildTip()
	TipCard = newCard({ width = 200, rounding = 10, name = "Tooltip" })
	TipCard.frame.Active = false
	TipFrame = TipCard.frame
	TipTitle = Label(TipCard.content, "", 14, capY(20.5, 14), 14, FontSemi)
	TipBody = Label(TipCard.content, "", 14, capY(44.5, 12), 12)
	TipCard.scope:paint(function()
		local a = TipCard.scope.alpha
		TipTitle.TextColor3, TipTitle.TextTransparency = T.Text, 1 - a
		TipBody.TextColor3, TipBody.TextTransparency = T.Soft, 1 - a
	end)
end

local function runTip()
	Run(function(dt)
		local showing = TipOwner ~= nil
		TipAlpha = showing and min(1, TipAlpha + dt / 0.12) or max(0, TipAlpha - dt / 0.14)
		TipCard.scope:setAlpha(TipAlpha)
		if TipAlpha == 0 then
			TipFrame.Visible = false
			Tip.running = false
			return false
		end
		return true
	end)
end

ShowTip = function(item)
	if TipOwner == item then return end
	if not TipFrame then buildTip() end
	TipOwner = item
	local title, body = tr(item.tip[1]), tr(item.tip[2])
	local lines = body ~= "" and wrapLines(body, 12, 260) or {}
	local widest = measure(title, 14, FontSemi)
	for _, line in lines do widest = max(widest, measure(line, 12)) end
	TipTitle.Text, TipBody.Text = title, table.concat(lines, "\n")
	TipBody.TextWrapped = false
	setWH(TipTitle, measure(title, 14, FontSemi) + 4, 18)
	setWH(TipBody, ceil(widest) + 2, #lines * 15 + 4)
	local width = ceil(widest) + 28
	TipCard.width = width
	TipCard.height = 12 + 17 + (#lines > 0 and 8 + #lines * 15 or 0) + 12
	resizeSurface(TipCard, width, TipCard.height)
	setWH(TipCard.content, width, TipCard.height)
	local a = toStage(item.gui.AbsolutePosition)
	local s = item.gui.AbsoluteSize / Scale
	local spot
	if Press and Press.touch then
		spot = keepOnScreen(TipCard, a.X, a.Y - TipCard.height - 8, 6)
	else
		spot = keepOnScreen(TipCard, a.X + s.X + 30, a.Y, 6)
	end
	setXY(TipFrame, round(spot.X), round(spot.Y))
	TipFrame.ZIndex = 100000
	TipFrame.Visible = true
	TipCard:paintSurface()
	if not Tip.running then
		Tip.running = true
		runTip()
	end
end

HideTip = function()
	TipOwner = nil
end

--[[ ---------------------------------------- Small parts ----------------------------------- ]]

local function Switch(parent, x, y, scope)
	local track = Box(parent, x, y, 30, 19, White, 9)
	track:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	local rimFrame = Box(track, 1, 1, 28, 17, nil, 8)
	rimFrame:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	local rim = Stroke(rimFrame)
	local knob = Box(track, 2, 2, 15, 15, White, 8)
	knob:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	return function(t)
		t = sat(t)
		local a = scope.alpha
		track.BackgroundColor3 = T.SwitchOff:Lerp(Accent, t)
		track.BackgroundTransparency = 1 - a
		rim.Color, rim.Transparency = T.SwitchRim, 1 - A.SwitchRim * (1 - t) * a
		setXY(knob, round(2 + 11 * t), 2)
		knob.BackgroundColor3 = T.KnobOff:Lerp(White, t)
		knob.BackgroundTransparency = 1 - a
	end
end

-- A 4px bar on a half pixel, as ImGui rasterises it: half coverage on the rows either side.
local function SoftBar(parent, x, y, w, color, corners)
	local bar = Box(parent, x, y, w, 5, color, 2)
	local g = New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, .5), NumberSequenceKeypoint.new(.199, .5), NumberSequenceKeypoint.new(.2, 0),
			NumberSequenceKeypoint.new(.799, 0), NumberSequenceKeypoint.new(.8, .5), NumberSequenceKeypoint.new(1, .5),
		}),
	}, bar)
	return bar, g
end

local function circle(frame)
	frame:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	return frame
end

--[[ ---------------------------------------- Colours --------------------------------------- ]]

local function newColor(c, alpha, c2, alpha2, gradient)
	return { a = c, aa = alpha or 1, b = c2 or c, ba = alpha2 or alpha or 1, gradient = gradient or false }
end
Library.Color = newColor

local function Preview(parent, x, y, size, radius, scope)
	local base = Box(parent, x, y, size, size, Color3.fromRGB(204, 204, 204), radius)
	local cell = max(2, size / 3)
	local checks = {}
	for row = 0, 2 do
		for col = 0, 2 do
			if (row + col) % 2 == 1 then
				local px, py = floor(col * cell), floor(row * cell)
				table.insert(checks, Box(base, px, py, ceil(cell), ceil(cell), Color3.fromRGB(128, 128, 128)))
			end
		end
	end
	local fill = Box(base, 0, 0, size, size, White, radius)
	local grad = New("UIGradient", {}, fill)
	local lineFrame = Box(base, 1, 1, size - 2, size - 2, nil, max(radius - 1, 1))
	local line = Stroke(lineFrame)
	return base, function(value, alpha)
		alpha = alpha or scope.alpha
		local c1, a1 = value.gradient and value.b or value.a, value.gradient and value.ba or value.aa
		local clear = value.aa < 1 or a1 < 1
		base.BackgroundTransparency = clear and 1 - alpha or 1
		for _, f in checks do f.BackgroundTransparency = clear and 1 - alpha or 1 end
		fill.BackgroundTransparency = 1 - alpha
		grad.Color = ColorSequence.new(value.a, c1)
		grad.Transparency = NumberSequence.new(1 - value.aa, 1 - a1)
		line.Color, line.Transparency = T.SwatchLine, 1 - A.SwatchLine * alpha
	end
end

local function encodeColor(col)
	return { c = toHex(col.a), a = col.aa, c2 = toHex(col.b), a2 = col.ba, g = col.gradient }
end

local function decodeColor(col, data)
	if type(data) ~= "table" then return end
	col.a = fromHex(data.c) or col.a
	col.b = fromHex(data.c2) or col.b
	col.aa, col.ba = tonumber(data.a) or col.aa, tonumber(data.a2) or col.ba
	col.gradient = data.g == true
end

local function hsv(color)
	local h, s, v = color:ToHSV()
	return h, s, v
end

local function hexOf(c, a)
	return string.format("%02X%02X%02X%02X", round(c.R * 255), round(c.G * 255), round(c.B * 255), round(a * 255))
end

-- Builds the picker's controls into a card. Returns the y the extras start at.
local function buildPicker(flow, slots, allowGradient, onChange, onSlot)
	local card, parent, scope = flow.card, flow.parent, flow.scope
	local p0, y0, w = flow.x, flow.y, flow.w
	local slot = 1
	local mode = 0
	local states = {}
	local function state(i)
		local st = states[i]
		if not st then
			st = { h = { 0, 0 }, s = { 0, 0 }, v = { 1, 1 }, stop = 1, grab = nil, synced = {} }
			states[i] = st
		end
		return st
	end
	local redraw
	local view = { init = false, h = 0, a = 1, grad = 0, s = { 0, 0 }, v = { 1, 1 } }

	local top = y0
	local chipFrames, ring, nameLabel
	if #slots > 1 then
		local row_w = #slots * 16 + (#slots - 1) * 9
		local x0 = p0 + round((w - row_w) * 0.5)
		local cy = y0 + 16 + 8
		nameLabel = Box(parent, p0, y0, w, 18)
		nameLabel = New("TextLabel", {
			Text = "", Size = UDim2.fromOffset(w, 18), BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top,
		}, nameLabel)
		ring = Box(parent, x0 - 3, cy - 3, 22, 22, nil, 6)
		local ringStroke = Stroke(ring, Accent, 1.5)
		chipFrames = {}
		for i, s in slots do
			local cx = x0 + (i - 1) * 25
			local base, paintPreview = Preview(parent, cx, cy, 16, 4, scope)
			local hoverRing = Box(parent, cx - 2, cy - 2, 20, 20, nil, 6)
			local hoverStroke = Stroke(hoverRing, T.Text)
			local ht = Anim(0, 14)
			local function paint()
				paintPreview(s.value)
				hoverStroke.Color, hoverStroke.Transparency = T.Text, 1 - 0.25 * ht.v * scope.alpha
			end
			ht.cb = paint
			scope:paint(paint)
			chipFrames[i] = paint
			Hit(scope, base, {
				hover = function(b) ht:to((b and i ~= slot) and 1 or 0) end,
				click = function()
					slot = i
					setXY(ring, x0 + (i - 1) * 25 - 3, cy - 3)
					nameLabel.Text = tr(slots[i].name or "")
					view.init = false
					if onSlot then onSlot(i) end
					redraw()
				end,
			})
		end
		scope:paint(function()
			ringStroke.Color, ringStroke.Transparency = Accent, 1 - scope.alpha
			nameLabel.TextColor3, nameLabel.TextTransparency = T.Text, 1 - scope.alpha
			nameLabel.Text = tr(slots[slot].name or "")
		end)
		top = cy + 16 + 16
	end

	local svH = round(w * 0.82)
	local sv = Box(parent, p0, top, w, svH, White, 8)
	local svColor = New("UIGradient", {}, sv)
	local svBlack = Box(parent, p0, top, w, svH, Black, 8)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, svBlack)

	local function knob(radius)
		local outer = circle(Box(parent, 0, 0, radius * 2, radius * 2, White, 1))
		local shadow = Shadow(outer, 5, 0.55, 1)
		local inner = circle(Box(parent, 0, 0, (radius - 2) * 2, (radius - 2) * 2, White, 1))
		return function(x, y, fill, alpha)
			x, y = round(x), round(y)
			setXY(outer, x - radius, y - radius)
			setXY(inner, x - radius + 2, y - radius + 2)
			outer.BackgroundTransparency = 1 - alpha
			if shadow then shadow.Transparency = 1 - 0.45 * alpha end
			inner.BackgroundColor3, inner.BackgroundTransparency = fill, 1 - alpha
		end
	end

	local link = Box(parent, 0, 0, 0, 0, White)
	local linkShadow = Shadow(link, 3, 0.6, 0)
	local otherKnob = knob(6)
	local mainKnob = knob(7)

	local hueY = top + svH + 14
	local hueBar = Box(parent, p0, hueY, w, 8, White, 4)
	New("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)), ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)), ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
	}) }, hueBar)
	local huePill = Box(parent, 0, hueY - 4, 7, 16, White, 3)
	local hueShadow = Shadow(huePill, 4, 0.65, 1)
	local hueFill = Box(huePill, 1, 1, 5, 14, White, 2)
	local hueHit = Box(parent, p0, hueY - 5, w, 18)

	local alphaY = hueY + 8 + 12
	local alphaBase = Box(parent, p0, alphaY, w, 8, Color3.fromRGB(204, 204, 204), 4)
	local alphaChecks = {}
	for col = 1, floor(w / 4) - 2 do
		for row = 0, 1 do
			if (col + row) % 2 == 1 then
				table.insert(alphaChecks, Box(alphaBase, col * 4, row * 4, 4, 4, Color3.fromRGB(128, 128, 128)))
			end
		end
	end
	local alphaFill = Box(parent, p0, alphaY, w, 8, White, 4)
	local alphaGrad = New("UIGradient", { Transparency = NumberSequence.new(1, 0) }, alphaFill)
	local alphaKnob = circle(Box(parent, 0, alphaY - 2, 12, 12, White, 1))
	local alphaKnobShadow = Shadow(alphaKnob, 4, 0.6, 1)
	local alphaHit = Box(parent, p0, alphaY - 5, w, 18)

	local ry = alphaY + 8 + 14
	local rowH = 26
	local fmtChevron = Glyph(parent, "CHEVRON_DOWN", 11)
	local fmtLabel = Label(parent, "HEX", round(p0 + fmtChevron.boxW + 5), capY(ry + 13, 11), 11)
	local fmtHit = Box(parent, p0, ry, round(fmtChevron.boxW + 5 + measure("HEX", 11) + 4), rowH)
	local fmtWidth = fmtChevron.boxW + 5 + measure("HEX", 11)
	local btnW = allowGradient and 22 or 0
	local btnX = p0 + w - btnW
	local pctW = 44
	local pctX = btnX - (allowGradient and 6 or 0) - pctW
	local valX = p0 + fmtWidth + 12
	local valW = max(40, pctX - 6 - valX)
	fmtChevron:center(p0 + fmtChevron.boxW * 0.5, ry + 13)
	local valBox = Box(parent, valX, ry, valW, rowH, White, 6)
	local _, previewPaint = Preview(parent, valX + 8, ry + 7, 12, 3, scope)
	local hash = Label(parent, "#", valX + 8 + 12 + 7, capY(ry + 13, 11), 11)
	local textX = valX + 8 + 12 + 7 + measure("#", 11) + 1
	local input = New("TextBox", {
		Text = "", ClearTextOnFocus = false, BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(textX, capY(ry + 13, 11)), Size = UDim2.fromOffset(valX + valW - 8 - textX, 15),
		ClipsDescendants = true,
	}, parent)
	local pctBox = Box(parent, pctX, ry, pctW, rowH, White, 6)
	local pctInput = New("TextBox", {
		Text = "100%", ClearTextOnFocus = false, BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(pctX, capY(ry + 13, 11)), Size = UDim2.fromOffset(pctW, 15),
	}, parent)
	local gradIcon, gradT
	if allowGradient then
		gradIcon = Glyph(parent, "ADJUST", 13)
		gradIcon:center(btnX + btnW * 0.5, ry + 13)
		gradT = Anim(0, 15)
	end
	local fmtT = Anim(0, 15)

	local function current() return slots[slot].value end
	local function stops(col, i)
		if i == 1 then return col.a, col.aa end
		return col.b, col.ba
	end
	local function setStop(col, i, c, a)
		if i == 1 then col.a, col.aa = c, a else col.b, col.ba = c, a end
	end
	local function sync()
		local st, col = state(slot), current()
		for i = 1, 2 do
			local c, a = stops(col, i)
			local key = hexOf(c, a)
			if st.synced[i] ~= key then
				local h, s, v = hsv(c)
				if s > 0 and v > 0 then st.h[i] = h end
				if v > 0 then st.s[i] = s end
				st.v[i] = v
				st.synced[i] = key
			end
		end
		if not col.gradient then st.stop = 1 end
	end
	local function commit(i)
		local st, col = state(slot), current()
		local c = Color3.fromHSV(st.h[i], st.s[i], st.v[i])
		local _, a = stops(col, i)
		setStop(col, i, c, a)
		st.synced[i] = hexOf(c, a)
		if onChange then onChange(col) end
	end
	local function startGradient(s, v)
		local st, col = state(slot), current()
		col.gradient = true
		st.h[2], st.s[2], st.v[2] = st.h[1], s, v
		col.ba = col.aa
		commit(2)
		st.stop = 2
	end

	local writingInputs = false
	local dragging = false
	local viewTicking = false

	local function drawNow()
		local st, col = state(slot), current()
		local a = scope.alpha
		local d = st.stop
		local svX = function(i) return p0 + view.s[i] * w end
		local svY = function(i) return top + (1 - view.v[i]) * svH end
		local hueColor = Color3.fromHSV(view.h, 1, 1)
		svColor.Color = ColorSequence.new(White, hueColor)
		sv.BackgroundTransparency, svBlack.BackgroundTransparency = 1 - a, 1 - a
		local shown = Color3.fromHSV(view.h, view.s[d], view.v[d])
		mainKnob(svX(d), svY(d), shown, a)
		otherKnob(svX(3 - d), svY(3 - d), select(1, stops(col, 3 - d)), a * view.grad)
		local x1, y1, x2, y2 = svX(1), svY(1), svX(2), svY(2)
		local dx, dy = x2 - x1, y2 - y1
		local len = math.sqrt(dx * dx + dy * dy)
		if view.grad > 0.01 and len > 14 then
			link.Visible = true
			link.Size = UDim2.fromOffset(round(len - 14), 2)
			link.AnchorPoint = Vector2.new(0.5, 0.5)
			link.Position = UDim2.fromOffset(round((x1 + x2) * 0.5), round((y1 + y2) * 0.5))
			link.Rotation = math.deg(math.atan2(dy, dx))
			link.BackgroundTransparency = 1 - 0.95 * view.grad * a
			if linkShadow then linkShadow.Transparency = 1 - 0.4 * view.grad * a end
		else
			link.Visible = false
		end

		hueBar.BackgroundTransparency = 1 - a
		local hx = clamp(p0 + view.h * w, p0 + 3.5, p0 + w - 3.5)
		setXY(huePill, round(hx - 3.5), hueY - 4)
		huePill.BackgroundTransparency = 1 - a
		if hueShadow then hueShadow.Transparency = 1 - 0.35 * a end
		hueFill.BackgroundColor3, hueFill.BackgroundTransparency = hueColor, 1 - a

		alphaBase.BackgroundTransparency = 1 - a
		for _, f in alphaChecks do f.BackgroundTransparency = 1 - a end
		alphaFill.BackgroundColor3, alphaFill.BackgroundTransparency = shown, 1 - a
		local ax = clamp(p0 + view.a * w, p0 + 6, p0 + w - 6)
		setXY(alphaKnob, round(ax - 6), alphaY - 2)
		alphaKnob.BackgroundTransparency = 1 - a
		if alphaKnobShadow then alphaKnobShadow.Transparency = 1 - 0.4 * a end

		local fmtCol = T.Disabled:Lerp(T.Text, fmtT.v)
		fmtChevron:paint(fmtCol, a)
		fmtLabel.TextColor3, fmtLabel.TextTransparency = fmtCol, 1 - a
		fmtLabel.Text = mode == 0 and "HEX" or "RGB"
		valBox.BackgroundColor3, valBox.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		pctBox.BackgroundColor3, pctBox.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		previewPaint(col, a)
		hash.TextColor3, hash.TextTransparency = T.Disabled, (mode == 0) and 1 - a or 1
		input.TextColor3, input.TextTransparency = T.Text, 1 - a
		pctInput.TextColor3, pctInput.TextTransparency = T.Text, 1 - a
		if gradIcon then gradIcon:paint(col.gradient and Accent or T.Disabled:Lerp(T.Text, gradT.v), a) end
		if chipFrames then chipFrames[slot]() end
	end

	redraw = function()
		sync()
		local st, col = state(slot), current()
		local d = st.stop
		local c, ca = stops(col, d)
		writingInputs = true
		if not input:IsFocused() then
			input.Text = mode == 0 and hexOf(c, ca) or string.format("%d, %d, %d", round(c.R * 255), round(c.G * 255), round(c.B * 255))
		end
		if not pctInput:IsFocused() then pctInput.Text = round(ca * 100) .. "%" end
		writingInputs = false
		local gradTarget = col.gradient and 1 or 0
		if not view.init or dragging then
			view.h, view.a = st.h[d], ca
			for i = 1, 2 do view.s[i], view.v[i] = st.s[i], st.v[i] end
			if not view.init then view.grad = gradTarget end
			view.init = true
			if dragging then view.grad = gradTarget end
			drawNow()
			return
		end
		if viewTicking then return end
		viewTicking = true
		Run(function(dt)
			local ease = 1 - exp(-18 * dt)
			local st2, col2 = state(slot), current()
			local d2 = st2.stop
			local _, ca2 = stops(col2, d2)
			local dh = st2.h[d2] - view.h
			if dh > 0.5 then dh -= 1 elseif dh < -0.5 then dh += 1 end
			view.h = (view.h + dh * ease) % 1
			if abs(dh) < 0.0005 then view.h = st2.h[d2] end
			local settled = abs(dh) < 0.0005
			local function approach(value, target)
				local nextValue = value + (target - value) * ease
				if abs(target - nextValue) < 0.0005 then return target end
				settled = false
				return nextValue
			end
			view.a = approach(view.a, ca2)
			for i = 1, 2 do view.s[i] = approach(view.s[i], st2.s[i]); view.v[i] = approach(view.v[i], st2.v[i]) end
			view.grad = approach(view.grad, col2.gradient and 1 or 0)
			drawNow()
			if settled then
				viewTicking = false
				return false
			end
			return true
		end)
	end

	local function fieldValues(point)
		local at = toStage(point) - toStage(sv.AbsolutePosition)
		return sat(at.X / w), 1 - sat(at.Y / svH)
	end
	local function nearKnob(point, i)
		local st = state(slot)
		local at = toStage(point) - toStage(sv.AbsolutePosition)
		local dx, dy = at.X - st.s[i] * w, at.Y - (1 - st.v[i]) * svH
		return dx * dx + dy * dy <= 11 * 11
	end
	Hit(scope, sv, {
		down = function(point)
			local st, col = state(slot), current()
			st.grab = st.stop
			if col.gradient then
				local n = nearKnob(point, 1) and 1 or (nearKnob(point, 2) and 2)
				if n then st.grab = n end
			end
			st.stop = st.grab
			dragging = true
			st.s[st.grab], st.v[st.grab] = fieldValues(point)
			commit(st.grab)
			redraw()
		end,
		drag = function(point)
			local st = state(slot)
			if st.grab then
				st.s[st.grab], st.v[st.grab] = fieldValues(point)
				commit(st.grab)
				redraw()
			end
		end,
		up = function() dragging = false; state(slot).grab = nil end,
		right = function(point)
			if not allowGradient then return end
			local st, col = state(slot), current()
			local ms, mv = fieldValues(point)
			if not col.gradient then
				startGradient(ms, mv)
			elseif nearKnob(point, 2) then
				col.gradient = false
				st.stop = 1
			elseif nearKnob(point, 1) then
				col.a, col.aa = col.b, col.ba
				st.h[1], st.s[1], st.v[1] = st.h[2], st.s[2], st.v[2]
				st.synced[1] = hexOf(col.a, col.aa)
				col.gradient = false
				st.stop = 1
			else
				st.s[2], st.v[2] = ms, mv
				commit(2)
				st.stop = 2
			end
			if onChange then onChange(col) end
			redraw()
		end,
	})
	local function barValue(point)
		return sat((toStage(point).X - toStage(hueBar.AbsolutePosition).X) / w)
	end
	Hit(scope, hueHit, {
		down = function(point)
			dragging = true
			local st = state(slot)
			st.h[st.stop] = clamp(barValue(point), 0, 0.9999)
			commit(st.stop)
			redraw()
		end,
		drag = function(point)
			local st = state(slot)
			st.h[st.stop] = clamp(barValue(point), 0, 0.9999)
			commit(st.stop)
			redraw()
		end,
		up = function() dragging = false end,
	})
	local function setAlpha(value)
		local st, col = state(slot), current()
		local c = stops(col, st.stop)
		setStop(col, st.stop, c, value)
		st.synced[st.stop] = hexOf(c, value)
		if onChange then onChange(col) end
		redraw()
	end
	Hit(scope, alphaHit, {
		down = function(point) dragging = true; setAlpha(barValue(point)) end,
		drag = function(point) setAlpha(barValue(point)) end,
		up = function() dragging = false end,
	})
	Hit(scope, fmtHit, {
		hover = function(b) fmtT:to(b and 1 or 0) end,
		click = function() mode = 1 - mode; redraw() end,
	})
	fmtT.cb = function() drawNow() end

	Hit(scope, input, {})
	Hit(scope, pctInput, {})
	input:GetPropertyChangedSignal("Text"):Connect(function()
		if writingInputs or not input:IsFocused() then return end
		local st, col = state(slot), current()
		local c, a = stops(col, st.stop)
		if mode == 0 then
			local digits = string.gsub(input.Text, "[^%x]", "")
			if #digits == 6 or #digits == 8 then
				local v = tonumber(digits, 16)
				local alpha = a
				if #digits == 8 then alpha = (v % 256) / 255; v = v // 256 end
				setStop(col, st.stop, Color3.fromRGB((v // 65536) % 256, (v // 256) % 256, v % 256), alpha)
				if onChange then onChange(col) end
				redraw()
			end
		else
			local numbers = {}
			for n in string.gmatch(input.Text, "%d+") do table.insert(numbers, min(tonumber(n), 255)) end
			if #numbers == 3 then
				setStop(col, st.stop, Color3.fromRGB(numbers[1], numbers[2], numbers[3]), a)
				if onChange then onChange(col) end
				redraw()
			end
		end
	end)
	input.FocusLost:Connect(function() redraw() end)
	pctInput.FocusLost:Connect(function()
		local n = tonumber(string.match(pctInput.Text, "%d+"))
		if n then setAlpha(min(n, 100) / 100) else redraw() end
	end)
	Wheel(scope, pctBox, function(z)
		local st, col = state(slot), current()
		local _, a = stops(col, st.stop)
		setAlpha(sat(a + z * 0.01))
	end)
	if allowGradient then
		local gradHit = Box(parent, btnX, ry, btnW, rowH)
		Hit(scope, gradHit, {
			hover = function(b) gradT:to(b and 1 or 0) end,
			click = function()
				local st, col = state(slot), current()
				if col.gradient then
					col.gradient = false
					st.stop = 1
					if onChange then onChange(col) end
				else
					startGradient(st.s[1], st.v[1] > 0.5 and st.v[1] - 0.4 or st.v[1] + 0.4)
				end
				redraw()
			end,
		})
		gradT.cb = function() drawNow() end
	end

	scope:paint(function()
		if view.init then drawNow() end
	end)
	card.onOpen = function()
		view.init = false
		redraw()
	end
	return ry + rowH, ry + rowH + 12
end

--[[ ---------------------------------------- Rows ------------------------------------------ ]]

local Flow = {}
Flow.__index = Flow

local function newFlow(o)
	return setmetatable({
		parent = o.parent, scope = o.scope, x = o.x or 0, y = o.y or 0, w = o.w, rw = o.rw or o.w, spacing = o.spacing or 0,
		separators = o.separators or false, card = o.card, level = o.level or 0, started = false, search = o.search, win = o.win,
		path = o.path or "", store = o.store, hostRight = o.hostRight, trail = 0,
	}, Flow)
end

function Flow:rowBegin()
	if self.separators and self.started then
		local line = Box(self.parent, self.x, self.y, self.rw, 1, T.Separator)
		self.scope:paint(function()
			line.BackgroundColor3, line.BackgroundTransparency = T.Separator, 1 - self.scope.alpha
		end)
		self.y += self.spacing
	end
	self.started = true
end

function Flow:advance(height)
	self.y += height + self.spacing
	self.trail = 0
end

-- Where the content really ends, without the gap left after the last section.
function Flow:bottom() return self.y - self.trail end

function Flow:note(label)
	if not self.search then return nil end
	local entry = { label = label, box = self.search.box, tabName = self.search.tabName, tab = self.search.tab, flash = 0, paint = nil, flow = self, y = self.y }
	table.insert(self.search.win.searchIndex, entry)
	return entry
end

-- Every control with a flag is saved in configs. A control inside a card that has not been built
-- yet picks its saved value up from `pending` the moment it is created.
function Flow:flag(o, name, get, set)
	local store = self.store
	if not store or o.Flag == false then return nil end
	local base = o.Flag or (self.path .. "/" .. name)
	local count = (store.used[base] or 0) + 1
	store.used[base] = count
	local id = count > 1 and (base .. "#" .. count) or base
	store.controls[id] = { get = get, set = set }
	local waiting = store.pending[id]
	if waiting ~= nil then
		store.pending[id] = nil
		set(waiting)
	end
	return id
end

function Flow:changed()
	if self.store and self.store.onChange then self.store.onChange() end
end

local function flashColor(color, entry)
	if entry and entry.flash > 0 then return color:Lerp(Accent, min(1, entry.flash / 0.7)) end
	return color
end

local function splitIcon(name)
	local icon, text = string.match(name, "^%[(.-)%]%s*(.*)$")
	return icon, text or name
end

-- Same slot a colour swatch uses: just left of the toggle about to be drawn.
function Flow:swatchRect()
	return self.rw - 30 - 8 - 15, 5
end

function Flow:makeSwatch(row, x, y, value, o)
	local slots = o.slots or { { name = o.name, value = value } }
	local current = slots[1].value
	local size = 15
	local base, paintPreview = Preview(row, x, y, size, 4, self.scope)
	local ring = Box(row, x - 1, y - 1, size + 2, size + 2, nil, 5)
	local ringStroke = Stroke(ring)
	local hot = Anim(0, 15)
	local scope = self.scope
	local function paint()
		paintPreview(current)
		ringStroke.Color = White
		ringStroke.Transparency = 1 - 0.35 * hot.v * scope.alpha
	end
	hot.cb = paint
	scope:paint(paint)
	local level, win, path, store = self.level, self.win, self.path, self.store
	local cardObject
	local flow = self
	local function changed(col)
		paint()
		if o.onChange then o.onChange(col) end
		flow:changed()
	end
	local function ensure()
		if cardObject then return cardObject end
		local allow = o.allowGradient ~= false
		cardObject = newCard({
			width = 274, padding = 16, name = "ColorPicker",
			build = function(card)
				local inner = newFlow({ parent = card.content, scope = card.scope, x = 16, y = 16, w = 242, rw = 240, card = card, level = card.level, win = win, path = path .. "/" .. (o.name or "Color"), store = store })
				local bottom, lineY = buildPicker(inner, slots, allow, changed, function(i)
					current = slots[i].value
					paint()
				end)
				local height = bottom
				inner.y = bottom + 20
				if o.extras then
					local line = Box(card.content, 16, lineY, 242, 1, T.PopupBorder)
					card.scope:paint(function()
						line.BackgroundColor3, line.BackgroundTransparency = T.PopupBorder, 1 - 0.55 * card.scope.alpha
					end)
					o.extras(inner)
					height = inner:bottom()
				end
				card:setHeight(height + 16)
			end,
			place = function(card)
				local at = toStage(base.AbsolutePosition)
				local view = viewport()
				local right = at.X + size + 12 + 274 <= view.X - 10
				local x0 = right and at.X + size + 12 or at.X - 12 - 274
				return keepOnScreen(card, x0, at.Y - 18)
			end,
		})
		return cardObject
	end
	Hit(scope, base, {
		hover = function(b) hot:to(b and 1 or 0) end,
		click = function()
			ensure():open(level)
			paint()
		end,
	})
	for _, slot in slots do
		local suffix = o.slots and ("." .. slot.name) or ".Color"
		self:flag(o, (o.name or "Color") .. suffix, function() return encodeColor(slot.value) end, function(data)
			decodeColor(slot.value, data)
			paint()
		end)
	end
	return paint
end

function Flow:dotsButton(row, x, y, o)
	local rect = Box(row, x - 3, y - 2, 21, 19, White, 6)
	local dots = {}
	for i = -1, 1 do dots[i] = circle(Box(rect, 9 + i * 4, 8, 3, 3, White, 1)) end
	local t = Anim(0, 15)
	local isUp, hovered = false, false
	local scope = self.scope
	local function paint()
		local a = scope.alpha
		rect.BackgroundColor3 = T.FrameInactive
		rect.BackgroundTransparency = 1 - 0.85 * t.v * a
		local col = T.Disabled:Lerp(T.Text, max(t.v, isUp and 1 or 0))
		for _, d in dots do d.BackgroundColor3, d.BackgroundTransparency = col, 1 - a end
	end
	t.cb = paint
	scope:paint(paint)
	local level, win, path, store = self.level, self.win, self.path, self.store
	local width = o.width or 240
	local card
	Hit(scope, rect, {
		hover = function(b)
			hovered = b
			t:to((b or isUp) and 1 or 0)
		end,
		click = function()
			if not card then
				card = newCard({
					width = width, name = "Options",
					build = function(c)
						local flow = newFlow({ parent = c.content, scope = c.scope, x = 10, y = 10, w = width - 20, rw = min(240, width - 20), card = c, level = c.level, win = win, path = path .. "/" .. (o.name or "Options") .. " options", store = store })
						o.build(flow)
						c:setHeight(flow:bottom() + 10)
					end,
					place = function(c)
						local at = toStage(rect.AbsolutePosition)
						return placeBeside(c, Vector2.new(at.X + 21, at.Y + 9))
					end,
				})
				card.onState = function(state)
					isUp = state
					t:to((state or hovered) and 1 or 0)
					paint()
				end
			end
			card:open(level)
		end,
	})
end

function Flow:Toggle(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local icon, text = splitIcon(o.Name)
	local value = o.Default == true
	local row = Box(self.parent, self.x, top, W, 27)
	local entry = self:note(text)
	local labelRight = W - 30 - 8
	if o.Color then
		local sx, sy = self:swatchRect()
		self:makeSwatch(row, sx, sy, o.Color, { name = text, extras = o.ColorExtras, onChange = o.ColorChanged, Flag = o.Flag and (o.Flag .. ".Color") or nil })
		labelRight = sx - 8
	elseif o.Options then
		local sx, sy = self:swatchRect()
		self:dotsButton(row, sx, sy, { build = o.Options, width = o.OptionsWidth, name = text })
		labelRight = sx - 11
	end
	local hover, on = Anim(0, 15), Anim(value and 1 or 0, 12)
	local paintSwitch = Switch(row, W - 30, 4, scope)
	local textX = 0
	local iconShape
	if icon then
		iconShape = Glyph(row, icon, 13.07)
		iconShape:center(7, 13.5)
		textX = 18
	end
	local label = ScrollText(row, textX, 0, labelRight - textX, 27, 12)
	local function paint()
		local t = max(on.v, hover.v)
		local color = flashColor(T.LabelOff:Lerp(T.LabelOn, t), entry)
		label:set(tr(text))
		label:paint(color, scope.alpha)
		if iconShape then iconShape:paint(color, scope.alpha) end
		paintSwitch(on.v)
	end
	hover.cb, on.cb = paint, paint
	if entry then entry.paint = paint end
	scope:paint(paint)
	local flow = self
	local object = {}
	function object:Set(state, silent)
		value = state == true
		on:to(value and 1 or 0)
		if o.Callback and not silent then o.Callback(value) end
		flow:changed()
	end
	function object:Get() return value end
	Hit(scope, row, {
		hover = function(b) hover:to(b and 1 or 0); label:hover(b) end,
		click = function() object:Set(not value) end,
		tip = o.Tip ~= false and (o.Tip or measure(tr(text), 12) > labelRight - textX) and { text, o.Tip or "" } or nil,
	})
	self:flag(o, text, function() return value end, function(v) object:Set(v == true) end)
	self:advance(27)
	return object
end

-- Label, value box you can type into, and a full width track underneath (wide enough for a finger).
function Flow:Slider(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local lo, hi = o.Min or 0, o.Max or 100
	local step = o.Step or 10 ^ -(o.Decimals or 0)
	local function plain(v) return (string.gsub(string.format("%.4f", v), "%.?0+$", "")) end
	local function format(v)
		if type(o.Format) == "function" then
			local ok, text = pcall(o.Format, v)
			if ok and text ~= nil then return tostring(text) end
		elseif o.Format then
			return string.format(o.Format, v)
		end
		return plain(v)
	end
	local function snap(v)
		return tonumber(string.format("%.6f", clamp(lo + round((v - lo) / step) * step, lo, hi)))
	end
	local value = clamp(o.Default or lo, lo, hi)
	local row = Box(self.parent, self.x, top, W, 42)
	local entry = self:note(o.Name)
	local numberW = ceil(max(46, measure(tr(format(lo)), 12) + 14, measure(tr(format(hi)), 12) + 14, measure(tr(format(value)), 12) + 14))
	local left, trackW = 7, W - 14
	local track = SoftBar(row, left, 29, trackW, T.FieldBg)
	local fill = SoftBar(row, left, 29, 0, Accent)
	local knob = circle(Box(row, left - 6, 25, 13, 13, White, 1))
	local label = ScrollText(row, 0, 0, W - numberW - 8, 21, 12)
	local box = Box(row, W - numberW, 0, numberW, 21, T.FieldBg, 6)
	local boxLine = Box(box, 1, 1, numberW - 2, 19, nil, 5)
	local stroke = Stroke(boxLine, T.Border)
	local input = New("TextBox", {
		Text = "", BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = FontMedium, TextSize = 12, Size = UDim2.fromOffset(numberW, 16),
		Position = UDim2.fromOffset(0, capY(10.5, 12)), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top,
	}, box)
	local hoverA, focusA, fillA = Anim(0, 15), Anim(0, 15), nil
	local editing = false
	local function paint()
		local a = scope.alpha
		local x = fillA.v
		local color = flashColor(T.Disabled:Lerp(T.Text, max(x > 0.1 and 1 or 0, hoverA.v)), entry)
		label:set(tr(o.Name))
		label:paint(color, a)
		track.BackgroundColor3, track.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		fill.BackgroundColor3, fill.BackgroundTransparency = Accent, 1 - a
		setWH(fill, round(x), 5)
		fill.Visible = x > 0.1
		setXY(knob, round(left + x - 6.5), 25)
		knob.BackgroundColor3 = T.Text.R < 0.5 and Accent or White -- a white knob disappears on the light theme
		knob.BackgroundTransparency = 1 - a
		box.BackgroundColor3, box.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		stroke.Color, stroke.Transparency = T.Border:Lerp(Accent, focusA.v), 1 - a
		if not editing then input.Text = tr(format(value)) end
		input.TextColor3, input.TextTransparency = T.Text, 1 - a
	end
	local function share() return (value - lo) / max(hi - lo, 1e-6) * trackW end
	fillA = Anim(0, 15, paint, 0.05)
	hoverA.cb, focusA.cb = paint, paint
	if entry then entry.paint = paint end

	local flow = self
	local object = {}
	function object:Set(new, silent)
		new = silent and clamp(new, lo, hi) or snap(new)
		if new == value then
			paint()
			return
		end
		value = new
		fillA:to(share())
		if o.Callback and not silent then o.Callback(value) end
		flow:changed()
		paint()
	end
	function object:Get() return value end
	fillA:set(share())
	scope:paint(paint)

	input.Focused:Connect(function()
		editing = true
		input.Text = plain(value)
		input.CursorPosition = #input.Text + 1
		input.SelectionStart = 1
		focusA:to(1)
	end)
	input.FocusLost:Connect(function()
		editing = false
		local typed = tonumber((string.gsub(input.Text, "[^%d%.%-]", "")))
		if typed then object:Set(typed) end
		focusA:to(0)
		paint()
	end)

	local function fromPoint(p)
		local at = toStage(p).X - toStage(row.AbsolutePosition).X
		object:Set(lo + sat((at - left) / trackW) * (hi - lo))
	end
	local tip = o.Tip and { o.Name, o.Tip } or nil
	Hit(scope, box, { hover = function(b) hoverA:to(b and 1 or 0) end })
	Hit(scope, Box(row, 0, 20, W, 22), {
		down = fromPoint,
		drag = fromPoint,
		hover = function(b) hoverA:to(b and 1 or 0) end,
	})
	Hit(scope, row, {
		hover = function(b) hoverA:to(b and 1 or 0); label:hover(b) end,
		tip = tip,
	})
	self:flag(o, o.Name, function() return value end, function(v)
		if type(v) == "number" then object:Set(v) end
	end)
	self:advance(42)
	return object
end

local function chevronShape(parent, up)
	local d = up and -1 or 1
	return Shape(parent, strokeContours({ -3, -1.5 * d, 0, 1.5 * d, 3, -1.5 * d }, 1.15), 1, up and "CHEV_U" or "CHEV_D")
end

local function selectableRows(card, listW, options, isSelected, onPick, indent)
	local rows = {}
	for i, option in options do
		local row = Box(card.content, 6, 6 + (i - 1) * 29, listW - 12, 25)
		local plate = Box(row, 0, 0, listW - 12, 25, T.FrameInactive, 6)
		local check = Glyph(row, "CHECK", 11.2)
		local t, hover = Anim(isSelected(i) and 1 or 0, 12), Anim(0, 15)
		local label = Label(row, "", 28, capY(12.5, 12), 12)
		local function paint()
			local a = card.scope.alpha
			plate.BackgroundColor3, plate.BackgroundTransparency = T.FrameInactive, 1 - hover.v * 0.6 * a
			check:paint(Accent, t.v * a)
			check:center(15 + (1 - t.v) * -4, 12.5)
			label.TextColor3 = T.Disabled:Lerp(T.Text, max(t.v, hover.v))
			label.TextTransparency = 1 - a
			setText(label, tr(option), 12)
			if indent then setXY(label, round(10 + 18 * indent.v), capY(12.5, 12)) end
		end
		t.cb, hover.cb = paint, paint
		card.scope:paint(paint)
		Hit(card.scope, row, {
			hover = function(b) hover:to(b and 1 or 0) end,
			click = function() onPick(i) end,
		})
		rows[i] = { refresh = function() t:to(isSelected(i) and 1 or 0) end, paint = paint }
	end
	return rows
end

local function dropdown(self, o, multi)
	self:rowBegin()
	local W, scope, level = self.rw, self.scope, self.level
	local options = o.Options
	local two = measure(tr(o.Name), 12) > W - 130 - 8
	local rowH = two and 46 or 27
	local row = Box(self.parent, self.x, self.y, W, rowH)
	local entry = self:note(o.Name)
	local comboW = two and W or 130
	local bb = Box(row, W - comboW, two and 23 or 3, comboW, 21, T.FieldBg, 8)
	local line = Stroke(Box(bb, 1, 1, comboW - 2, 19, nil, 7), T.Border)
	local arrowDown = chevronShape(bb, false):at(comboW - 11, 10.5)
	local arrowUp = chevronShape(bb, true):at(comboW - 11, 10.5)
	local preview = ScrollText(bb, 10, 0, comboW - 34, 21, 12)
	local label = ScrollText(row, 0, 0, two and W or W - comboW - 8, two and 21 or 27, 12)
	local index, chosen = multi and 1 or (o.Default or 1), {}
	if multi then
		for i in options do chosen[i] = o.Default and o.Default[i] or false end
	end
	local hover, openA = Anim(0, 15), Anim(0, 15)
	local function isSelected(i)
		if multi then return chosen[i] end
		return i == index
	end
	local function anySelected()
		for i in options do
			if chosen[i] then return true end
		end
		return false
	end
	local function previewText()
		if not multi then return tr(options[index] or "") end
		local parts = {}
		for i, option in options do
			if chosen[i] then table.insert(parts, tr(option)) end
		end
		return #parts > 0 and table.concat(parts, ", ") or tr("Select")
	end
	local function paint()
		local a = scope.alpha
		local color = T.Disabled:Lerp(T.Text, max(openA.v, hover.v))
		bb.BackgroundColor3, bb.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		line.Color, line.Transparency = T.Border, 1 - a
		arrowDown:paint(T.Text, a * (1 - openA.v))
		arrowUp:paint(T.Text, a * openA.v)
		preview:set(previewText())
		preview:paint(color, a)
		label:set(tr(o.Name))
		label:paint(flashColor(color, entry), a)
	end
	hover.cb, openA.cb = paint, paint
	if entry then entry.paint = paint end
	scope:paint(paint)

	local card, rows, indent, offset
	local function centreOffset() return 7 + (index - 0.5) * 29 end
	local function refresh()
		if rows then
			for _, r in rows do r.refresh() end
		end
		if indent then indent:to(anySelected() and 1 or 0) end
		if offset and not multi then offset:to(centreOffset()) end
		paint()
	end
	local flow = self
	local object = {}
	local function fire()
		if o.Callback then
			if multi then o.Callback(chosen) else o.Callback(options[index], index) end
		end
		flow:changed()
	end
	function object:Set(new, silent)
		if multi then
			for i in options do chosen[i] = new[i] == true end
		else
			index = new
		end
		refresh()
		if not silent then fire() end
	end
	function object:Get()
		if multi then return chosen end
		return options[index], index
	end
	local function ensure()
		if card then return card end
		local listW = min(comboW, 200)
		for _, option in options do listW = max(listW, ceil(measure(tr(option), 12)) + 46) end
		local height = 12 + #options * 25 + (#options - 1) * 4
		card = newCard({
			width = listW, rounding = 10, padding = 6, name = multi and "MultiList" or "ComboList",
			build = function(c)
				if multi then indent = Anim(anySelected() and 1 or 0, 12) end
				rows = selectableRows(c, listW, options, isSelected, function(i)
					if multi then
						chosen[i] = not chosen[i]
					else
						index = i
					end
					refresh()
					fire()
				end, indent)
				if indent then
					indent.cb = function()
						for _, r in rows do r.paint() end
					end
				end
				c:setHeight(height)
			end,
			place = function(c)
				local at, size = toStage(bb.AbsolutePosition), bb.AbsoluteSize / Scale
				local hostEdge = flow.hostRight and flow.hostRight() or at.X + size.X
				local x = max(at.X + size.X, hostEdge) + 8
				local middle = at.Y + size.Y * 0.5
				if multi then return keepOnScreen(c, x, middle - height * 0.5, 3) end
				c.middle = middle
				offset = offset or Anim(0, 12, function(v)
					c.base = Vector2.new(c.base.X, c.middle - v)
					c:apply()
				end)
				local target = centreOffset()
				offset.v, offset.t = target, target
				return keepOnScreen(c, x, middle - target, 3)
			end,
		})
		card.onState = function(state) openA:to(state and 1 or 0) end
		return card
	end
	Hit(scope, bb, {
		hover = function(b) hover:to(b and 1 or 0); preview:hover(b) end,
		click = function() ensure():open(level) end,
		tip = o.Tip and { o.Name, o.Tip } or nil,
	})
	Hit(scope, row, { tip = o.Tip and { o.Name, o.Tip } or nil, hover = function(b) label:hover(b) end })
	self:flag(o, o.Name, function()
		if not multi then return options[index] end
		local names = {}
		for i, option in options do
			if chosen[i] then table.insert(names, option) end
		end
		return names
	end, function(v)
		if multi then
			if type(v) ~= "table" then return end
			local picked = {}
			for i, option in options do picked[i] = table.find(v, option) ~= nil end
			object:Set(picked)
		else
			local i = type(v) == "number" and v or table.find(options, v)
			if i and options[i] then object:Set(i) end
		end
	end)
	self:advance(rowH)
	return object
end

function Flow:Combo(o) return dropdown(self, o, false) end
function Flow:Multi(o) return dropdown(self, o, true) end

-- A row with a chevron that opens a card beside itself.
function Flow:SubMenu(o)
	self:rowBegin()
	local W, scope, level, top = self.rw, self.scope, self.level, self.y
	local row = Box(self.parent, self.x, top, W, 25)
	local entry = self:note(o.Name)
	local t = Anim(0, 15)
	local chevron = Glyph(row, "CHEVRON_RIGHT", 14)
	chevron:center(W - 4 - chevron.boxW * 0.5, 12.5)
	local label = ScrollText(row, 0, 0, W - 4 - chevron.boxW - 8, 25, 12)
	local isUp, hovered = false, false
	local function paint()
		local a = scope.alpha
		local color = flashColor(T.Disabled:Lerp(T.Text, t.v), entry)
		label:set(tr(o.Name))
		label:paint(color, a)
		chevron:paint(color, a)
	end
	t.cb = paint
	if entry then entry.paint = paint end
	scope:paint(paint)
	local width = o.Width or 240
	local flow = self
	local card
	local function ensure()
		if card then return card end
		card = newCard({
			width = width, name = o.Name,
			build = function(c)
				local title = Label(c.content, "", 13, capY(20, 14), 14, FontSemi)
				c.scope:paint(function()
					setText(title, tr(o.Name), 14, FontSemi)
					title.TextColor3, title.TextTransparency = T.Text, 1 - c.scope.alpha
				end)
				local inner = newFlow({ parent = c.content, scope = c.scope, x = 10, y = 36, w = width - 20, rw = min(240, width - 20), card = c, level = c.level, win = flow.win, path = flow.path .. "/" .. o.Name, store = flow.store })
				o.Build(inner)
				c:setHeight(inner:bottom() + 10)
			end,
			place = function(c, click) return placeBeside(c, click) end,
		})
		card.onState = function(state)
			isUp = state
			t:to((state or hovered) and 1 or 0)
		end
		return card
	end
	Hit(scope, row, {
		hover = function(b)
			hovered = b
			t:to((b or isUp) and 1 or 0)
			label:hover(b)
		end,
		click = function(p)
			if o.Callback then o.Callback() end
			if o.Build then ensure():open(level, toStage(p)) end
		end,
		tip = { o.Name, o.Tip or "Open this section to adjust its settings." },
	})
	self:advance(25)
	return { card = ensure }
end

-- A row of its own: label left, colour swatch right.
function Flow:Color(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local row = Box(self.parent, self.x, top, W, 25)
	local entry = self:note(o.Name)
	local t = Anim(0, 15)
	self:makeSwatch(row, W - 15, 5, o.Color or (o.Slots and o.Slots[1].value), { name = o.Name, slots = o.Slots, extras = o.Extras, onChange = o.Callback })
	local label = ScrollText(row, 0, 0, W - 15 - 8, 25, 12)
	local function paint()
		local color = flashColor(T.Disabled:Lerp(T.Text, t.v), entry)
		label:set(tr(o.Name))
		label:paint(color, scope.alpha)
	end
	t.cb = paint
	if entry then entry.paint = paint end
	scope:paint(paint)
	Hit(scope, row, {
		hover = function(b) t:to(b and 1 or 0); label:hover(b) end,
		tip = { o.Name, o.Tip or (o.Slots and "Click the swatch to edit the colors." or "Click the swatch to edit the color.") },
	})
	self:advance(25)
	return {}
end

--[[ ---------------------------------------- Extra rows ------------------------------------ ]]

function Flow:Keybind(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local row = Box(self.parent, self.x, top, W, 27)
	local entry = self:note(o.Name)
	local boxW = 110
	local bb = Box(row, W - boxW, 3, boxW, 21, T.FieldBg, 6)
	local line = Stroke(Box(bb, 1, 1, boxW - 2, 19, nil, 5), T.Border)
	local shown = ScrollText(bb, 8, 0, boxW - 16, 21, 12)
	local label = ScrollText(row, 0, 0, W - boxW - 8, 27, 12)
	local value = tostring(o.Default or "None")
	local listening = false
	local hover = Anim(0, 15)
	local function paint()
		local a = scope.alpha
		local color = T.Disabled:Lerp(T.Text, hover.v)
		bb.BackgroundColor3, bb.BackgroundTransparency = T.FieldBg, 1 - A.FieldBg * a
		line.Color, line.Transparency = listening and Accent or T.Border, 1 - a
		shown:set(listening and "..." or ((o.Prefix or "") .. value))
		shown:paint(listening and Accent or T.Text, a)
		label:set(tr(o.Name))
		label:paint(flashColor(color, entry), a)
	end
	hover.cb = paint
	if entry then entry.paint = paint end
	scope:paint(paint)
	local flow = self
	local object = {}
	function object:Set(new, silent)
		value = tostring(new)
		paint()
		if o.Callback and not silent then o.Callback(value) end
		flow:changed()
	end
	function object:Get() return value end
	Hit(scope, row, {
		hover = function(b) hover:to(b and 1 or 0); label:hover(b) end,
		tip = o.Tip and { o.Name, o.Tip } or nil,
		click = function()
			listening = true
			Library.Capturing = true
			paint()
			Library.Capture = function(code)
				listening = false
				if code ~= Enum.KeyCode.Escape then object:Set(code.Name) else paint() end
			end
		end,
	})
	self:flag(o, o.Name, function() return value end, function(v)
		if type(v) == "string" then object:Set(v) end
	end)
	self:advance(27)
	return object
end

function Flow:Button(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local caption = o.Label or "RUN"
	local widest = measure(tr(caption), 12)
	if o.Confirm then widest = max(widest, measure(tr("CONFIRM?"), 12)) end
	local btnW = ceil(clamp(widest + 28, 70, 150))
	local two = measure(tr(o.Name), 12) > W - btnW - 8
	local height = two and 46 or 27
	local row = Box(self.parent, self.x, top, W, height)
	local entry = self:note(o.Name)
	local bw = two and W or btnW
	local btn = Box(row, two and 0 or W - btnW, two and 23 or 3, bw, 21, T.Button, 6)
	local line = Stroke(Box(btn, 1, 1, bw - 2, 19, nil, 5), Accent)
	local text = Label(btn, "", 0, capY(10.5, 12), 12)
	local label = ScrollText(row, 0, 0, two and W or W - btnW - 8, two and 21 or 27, 12)
	local armed = 0
	local hover = Anim(0, 15)
	local function paint()
		local a = scope.alpha
		btn.BackgroundColor3 = T.Button:Lerp(Accent, 0.15 + 0.35 * hover.v + (armed > 0 and 0.45 or 0))
		btn.BackgroundTransparency = 1 - a
		line.Color, line.Transparency = Accent, 1 - 0.8 * a
		local shown = tr(armed > 0 and "CONFIRM?" or caption)
		setText(text, shown, 12)
		setXY(text, round((bw - measure(shown, 12)) * 0.5), capY(10.5, 12))
		text.TextColor3, text.TextTransparency = T.Text, 1 - a
		label:set(tr(o.Name))
		label:paint(flashColor(T.Disabled:Lerp(T.Text, 0.6 + 0.4 * hover.v), entry), a)
	end
	hover.cb = paint
	if entry then entry.paint = paint end
	scope:paint(paint)
	Hit(scope, btn, {
		hover = function(b) hover:to(b and 1 or 0) end,
		tip = o.Tip and { o.Name, o.Tip } or nil,
		click = function()
			if o.Confirm and armed == 0 then
				local token = os.clock() + 1
				armed = token
				paint()
				task.delay(2.5, function()
					if armed == token then
						armed = 0
						paint()
					end
				end)
				return
			end
			armed = 0
			paint()
			if o.Callback then task.spawn(o.Callback) end
		end,
	})
	Hit(scope, row, {
		hover = function(b) label:hover(b) end,
		tip = o.Tip and { o.Name, o.Tip } or nil,
	})
	self:advance(height)
	return {}
end

-- Free text, wrapped. o.Text may be a function; it is read again on every repaint.
function Flow:Text(o)
	self:rowBegin()
	local W, scope, top = self.rw, self.scope, self.y
	local size = o.TextSize or 11
	local font = o.Bold and FontSemi or FontMedium
	local function source()
		local text = o.Text
		if type(text) == "function" then
			local ok, result = pcall(text)
			text = ok and result or ""
		end
		return tostring(text or "")
	end
	local lines = #wrapLines((string.gsub(tr(source()), "<[^>]->", "")), size, W * 0.92, font)
	local height = lines * ceil(size * 1.25) + 6
	if type(o.Text) == "function" and o.Height then height = max(height, o.Height) end
	local label = New("TextLabel", {
		BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = font, TextSize = size, TextWrapped = true, RichText = true, Text = "",
		Position = UDim2.fromOffset(self.x, top), Size = UDim2.fromOffset(W, height),
		TextXAlignment = o.Align == "Center" and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, self.parent)
	scope:paint(function()
		local shown = tr(source())
		if label.Text ~= shown then label.Text = shown end
		label.TextColor3 = o.Color == "accent" and Accent or o.Color == "fg" and T.Text or T.Disabled
		label.TextTransparency = 1 - scope.alpha
	end)
	self:advance(height)
	return {}
end

--[[ ---------------------------------------- Popup rows ------------------------------------ ]]

function Flow:Separator()
	local line = Box(self.parent, self.x, self.y + 6, self.rw, 1, T.PopupBorder)
	local scope = self.scope
	scope:paint(function()
		line.BackgroundColor3, line.BackgroundTransparency = T.PopupBorder, 1 - 0.55 * scope.alpha
	end)
	self.y += 13
	self.trail = 0
end

function Flow:Space(height) self.y += height end

-- A group inside a card, built like the menu's own group boxes: an inset panel, rows divided by
-- hairlines. Border = false gives plain rows with no panel.
function Flow:Section(o, build)
	local panel = o.Border ~= false
	local padY = panel and (o.Pad or 6) or 0
	local inset = o.Inset or (panel and 12 or 4)
	local top = self.y
	local scope, card = self.scope, self.card
	local plate, stroke, plateLine
	if panel then
		plate = Box(self.parent, self.x, top, self.w, 10, T.Body, 10)
		plateLine = Box(self.parent, self.x + 1, top + 1, self.w - 2, 8, nil, 9)
		stroke = Stroke(plateLine, T.Border)
		scope:paint(function()
			plate.BackgroundColor3, plate.BackgroundTransparency = T.Body, 1 - scope.alpha
			stroke.Color, stroke.Transparency = T.Border, 1 - scope.alpha
		end)
	end
	local inner = newFlow({
		parent = self.parent, scope = scope, x = self.x + inset, y = top + padY, w = self.w - inset * 2, rw = self.w - inset * 2,
		spacing = panel and 4 or 0, separators = panel, card = card, level = self.level, win = self.win, path = self.path, store = self.store,
		hostRight = function()
			local a = toStage(card.frame.AbsolutePosition)
			return a.X + card.width
		end,
	})
	build(inner)
	local contentEnd = inner.y - (inner.started and inner.spacing or 0)
	local total = contentEnd - top + padY
	if panel then
		setWH(plate, self.w, total)
		setWH(plateLine, self.w - 2, total - 2)
	end
	self.y = top + total + 8
	self.trail = 8
end

function Flow:rowImpl(icon, label, lit, deferred)
	local W, scope, top = self.rw, self.scope, self.y
	local row = Box(self.parent, self.x, top, W, 33)
	local t = Anim(0, 15)
	local lx = 4
	local glyph
	if icon then
		glyph = Glyph(row, icon, 14)
		glyph:center(15, 16.5)
		lx = 4 + 22 + 10
	end
	local text = Label(row, "", lx, capY(16.5, 12), 12)
	local hovered, active = false, lit or false
	local handlers = { hover = function(b) hovered = b; t:to((b or active) and 1 or 0) end }
	local state = { row = row, t = t, top = top, W = W, handlers = handlers, setLit = function(on) active = on; t:to((on or hovered) and 1 or 0) end }
	local extra
	local function paint()
		local a = scope.alpha
		if glyph then glyph:paint(T.Disabled:Lerp(T.Text, t.v * 0.6), a) end
		setText(text, tr(label), 12)
		text.TextColor3, text.TextTransparency = T.Text, 1 - a * (0.8 + 0.2 * t.v)
		if extra then extra() end
	end
	t.cb = paint
	state.setExtra = function(fn) extra = fn end
	state.paint = paint
	state.labelEnd = function() return lx + measure(tr(label), 12) end
	if not deferred then scope:paint(paint) end
	self.y += 33
	self.trail = 0
	return state
end

function Flow:Row(icon, label, callback)
	local r = self:rowImpl(icon, label, false)
	r.handlers.click = callback
	Hit(self.scope, r.row, r.handlers)
	return r
end

function Flow:PopupToggle(icon, label, default, callback)
	local r = self:rowImpl(icon, label, false, true)
	local value = default == true
	local on = Anim(value and 1 or 0, 12)
	local paintSwitch = Switch(r.row, r.W - 4 - 30, 7, self.scope)
	local flow = self
	local object = {}
	r.setExtra(function() paintSwitch(on.v) end)
	on.cb = r.paint
	self.scope:paint(r.paint)
	function object:Set(state, silent)
		value = state == true
		on:to(value and 1 or 0)
		if callback and not silent then callback(value) end
		flow:changed()
	end
	function object:Get() return value end
	r.handlers.click = function() object:Set(not value) end
	Hit(self.scope, r.row, r.handlers)
	self:flag({}, label, function() return value end, function(v) object:Set(v == true) end)
	return object
end

local function choiceWidth(options)
	local widest = 0
	for _, option in options do widest = max(widest, measure(tr(option), 12)) end
	return ceil(max(170, widest + 64))
end

local function checkContours()
	local sz = 9
	local thickness = max(sz / 5, 1)
	sz -= thickness * 0.5
	local p = thickness * 0.25
	local third = sz / 3
	local bx, by = p + third, p + sz - third * 0.5
	return strokeContours({ bx - third, by - third, bx, by, bx + third * 2, by - third * 2 }, thickness)
end

-- Rows of a little option card: a sliding check, the label pushed along behind it.
local function choiceRows(c, flowW, options, isSelected, onPick, startY)
	local rows = {}
	for i, option in options do
		local row = Box(c.content, 10, startY + (i - 1) * 33, flowW, 33)
		local plate = Box(row, 0, 0, flowW, 33, T.FrameInactive, 6)
		local check = Shape(row, checkContours(), 1, "CHECKMARK")
		check:at(10, 12)
		local t, hover = Anim(isSelected(i) and 1 or 0, 18), Anim(0, 15)
		local label = Label(row, "", 10, capY(16.5, 12), 12)
		local function paint()
			local a = c.scope.alpha
			plate.BackgroundColor3, plate.BackgroundTransparency = T.FrameInactive, 1 - hover.v * 0.6 * a
			check:paint(T.Text, t.v * a)
			setXY(label, round(10 + 22 * t.v), capY(16.5, 12))
			setText(label, tr(option), 12)
			label.TextColor3, label.TextTransparency = T.Disabled:Lerp(T.Text, max(t.v, hover.v)), 1 - a
		end
		t.cb, hover.cb = paint, paint
		c.scope:paint(paint)
		Hit(c.scope, row, {
			hover = function(b) hover:to(b and 1 or 0) end,
			click = function() onPick(i) end,
		})
		rows[i] = function() t:to(isSelected(i) and 1 or 0) end
	end
	return rows
end

local function optionCard(flow, options, getIndex, setIndex, rowTop, onState)
	local card, rows
	local width = choiceWidth(options)
	card = newCard({
		width = width, name = "OptionCard",
		build = function(c)
			rows = choiceRows(c, width - 20, options, function(i) return i == getIndex() end, function(i)
				setIndex(i)
				for _, r in rows do r() end
			end, 10)
			c:setHeight(20 + #options * 33)
		end,
		place = function(c)
			local at = toStage(flow.card.frame.AbsolutePosition)
			return keepOnScreen(c, at.X + flow.card.width + 8, at.Y + rowTop - 10)
		end,
	})
	card.onState = onState
	return card
end

function Flow:Option(icon, label, options, default, callback)
	local r = self:rowImpl(icon, label, false, true)
	local index = default or 1
	local chevron = Glyph(r.row, "CHEVRON_RIGHT", 13)
	local chevX = r.W - 4 - chevron.boxW
	chevron:center(chevX + chevron.boxW * 0.5, 16.5)
	local value = New("TextLabel", {
		Text = "", BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12, Size = UDim2.fromOffset(120, 16), TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(round(chevX - 6 - 120), capY(16.5, 12)), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top,
	}, r.row)
	local scope = self.scope
	r.setExtra(function()
		local color = T.Disabled:Lerp(T.Text, r.t.v * 0.6)
		chevron:paint(color, scope.alpha)
		-- a long value stops short of the row's own label
		local right = round(chevX - 6)
		local room = max(20, right - ceil(r.labelEnd()) - 12)
		setWH(value, room, 16)
		setXY(value, right - room, capY(16.5, 12))
		value.Text = tr(options[index])
		value.TextColor3, value.TextTransparency = color, 1 - scope.alpha
	end)
	scope:paint(r.paint)
	local flow = self
	local object = {}
	function object:Get() return options[index], index end
	function object:Set(i, silent)
		index = i
		r.paint()
		if callback and not silent then callback(options[index], index) end
		flow:changed()
	end
	local card
	r.handlers.click = function()
		if not card then
			card = optionCard(flow, options, function() return index end, function(i) object:Set(i) end, r.top, function(state) r.setLit(state) end)
		end
		card:open(flow.level)
	end
	Hit(scope, r.row, r.handlers)
	self:flag({}, label, function() return options[index] end, function(v)
		local i = table.find(options, v)
		if i then object:Set(i) end
	end)
	return object
end

--[[ ---------------------------------------- Shared bits ----------------------------------- ]]

local function IconButton(parent, scope, name, x, y, w, h, colors, onClick, plate)
	local holder = Box(parent, x, y, w, h)
	local glyph = Glyph(holder, name, 14)
	glyph:center(w * 0.5, h * 0.5)
	local t = Anim(0, 15)
	local function paint()
		local idle, hot = colors()
		glyph:paint(idle:Lerp(hot, t.v), scope.alpha)
		if plate then plate(t.v) end
	end
	t.cb = paint
	scope:paint(paint)
	Hit(scope, holder, { hover = function(b) t:to(b and 1 or 0) end, click = onClick })
	return holder, paint, glyph
end

local function DimHot() return T.Disabled, T.Text end

-- Icon + label rows of the small popup menus.
local function MenuRow(c, y, width, icon, label, colors, onClick)
	local row = Box(c.content, 10, y, width, 33)
	local glyph = Glyph(row, icon, 14)
	glyph:center(10 + glyph.boxW * 0.5, 16.5)
	local text = Label(row, "", 36, capY(16.5, 12), 12)
	local t = Anim(0, 15)
	local function paint()
		local idle, hot = colors()
		local color = idle:Lerp(hot, t.v)
		glyph:paint(color, c.scope.alpha)
		setText(text, tr(label), 12)
		text.TextColor3, text.TextTransparency = color, 1 - c.scope.alpha
	end
	t.cb = paint
	c.scope:paint(paint)
	Hit(c.scope, row, { hover = function(b) t:to(b and 1 or 0) end, click = onClick })
end

local Avatar = {}
do
	local head, body = {}, {}
	for i = 0, 47 do
		local a = i / 48 * math.pi * 2
		table.insert(head, 15 + math.cos(a) * 6)
		table.insert(head, 12 + math.sin(a) * 6)
	end
	-- the shoulders are a circle cropped by the avatar's own circular mask
	local steps = 20
	local s0 = math.asin(11.25 / 15.16)
	for i = 0, steps do
		local a = -s0 + 2 * s0 * i / steps
		table.insert(body, 15 + math.sin(a) * 15.16)
		table.insert(body, 34.66 - math.cos(a) * 15.16)
	end
	local e0 = math.acos(9.5 / 15)
	for i = 1, steps - 1 do
		local a = e0 - 2 * e0 * i / steps
		table.insert(body, 15 + math.sin(a) * 15)
		table.insert(body, 15 + math.cos(a) * 15)
	end
	function Avatar.new(parent, x, y, size, scope)
		local unit = size / 30
		local shape = Shape(parent, { head, body }, unit, "AVATAR" .. size)
		shape:at(x, y)
		scope:paint(function() shape:paint(Color3.fromRGB(130, 133, 143), scope.alpha) end)
		return shape
	end
end

--[[ ---------------------------------------- Notifications --------------------------------- ]]

local Notes, NoteLayer = {}, nil
local NoteKinds = { success = Color3.fromRGB(52, 199, 89), warn = Color3.fromRGB(255, 204, 0), error = Color3.fromRGB(255, 69, 58) }

local function pushNotification(title, message, o)
	o = type(o) == "number" and { Duration = o } or o or {}
	if not Screen then return { SetProgress = function() end, Close = function() end } end
	if not NoteLayer or NoteLayer.Parent ~= Stage then
		NoteLayer = Box(Stage, 0, 0, 0, 0)
		NoteLayer.Size = UDim2.fromScale(1, 1)
		NoteLayer.ZIndex = 200000
		table.clear(Notes)
	end
	local lines = wrapLines(tr(tostring(message or "")), 12, 210)
	while #lines > 6 do table.remove(lines) end
	local height = 72 + (#lines - 1) * 15
	local frame = Box(NoteLayer, -1000, 0, 280, height)
	local bg = Box(frame, 0, 0, 280, height, T.Popup, 10)
	local shadow = Shadow(bg, 16, 0.55, 3)
	local line = Stroke(Box(bg, 1, 1, 278, height - 2, nil, 9), T.PopupBorder)
	local logo = Box(frame, 12, 14, 44, 44, T.Body, 10)
	local cog = Glyph(logo, o.Kind == "error" and "TIMES" or o.Kind == "success" and "CHECK" or "COG", 14)
	cog:center(22, 22)
	local head = Label(frame, tr(tostring(title or "")), 68, capY(26, 12), 12, FontSemi)
	local body = New("TextLabel", {
		Text = table.concat(lines, "\n"), BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = FontMedium, TextSize = 12,
		Position = UDim2.fromOffset(68, capY(46, 12)), Size = UDim2.fromOffset(212, #lines * 15 + 4),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, frame)
	local barBack = Box(frame, 4, height - 5, 272, 3, T.FieldBg, 1)
	local bar = Box(frame, 4, height - 5, 272, 3, Accent, 1)
	local note = { age = 0, offset = 1, height = height, duration = o.Duration or (o.Progress and 30 or 3), progress = o.Progress }
	if #Notes >= 4 then Notes[1].duration = min(Notes[1].duration, Notes[1].age) end
	table.insert(Notes, note)
	Run(function(dt)
		note.age += dt
		local age, duration = note.age, note.duration
		note.offset += (0 - note.offset) * clamp(dt * 8, 0, 1)
		local alpha = 1
		if age < 0.15 then alpha = age / 0.15 end
		if age > duration then alpha = 1 - (age - duration) / 0.4 end
		alpha = sat(alpha)
		local y = 56
		for _, other in Notes do
			if other == note then break end
			y += other.height + 8
		end
		note.y = note.y and note.y + (y - note.y) * clamp(dt * 12, 0, 1) or y
		local view = viewport()
		setXY(frame, round(view.X - 280 - 12 + note.offset * 300), round(note.y))
		local tint = NoteKinds[o.Kind] or Accent
		if shadow then shadow.Transparency = 1 - 0.45 * alpha end
		bg.BackgroundTransparency = 1 - alpha
		line.Transparency = 1 - alpha
		logo.BackgroundTransparency = 1 - alpha
		cog:paint(tint, alpha)
		head.TextColor3, head.TextTransparency = T.Text, 1 - alpha
		body.TextColor3, body.TextTransparency = T.Soft, 1 - alpha
		barBack.BackgroundTransparency = 1 - 0.6 * alpha
		bar.BackgroundColor3, bar.BackgroundTransparency = tint, 1 - alpha
		setWH(bar, round(272 * sat(note.progress or (1 - age / max(duration, 0.01)))), 3)
		if age > duration + 0.4 then
			local index = table.find(Notes, note)
			if index then table.remove(Notes, index) end
			frame:Destroy()
			return false
		end
		return true
	end)
	return {
		SetProgress = function(f) note.progress = sat(f) end,
		Close = function() note.duration = min(note.duration, note.age) end,
	}
end

--[[ ---------------------------------------- Tabs and boxes -------------------------------- ]]

local TabMeta = {}
TabMeta.__index = TabMeta

function TabMeta:Columns(weights) self.weights = weights end

function TabMeta:Box(o)
	local win, page = self.win, self.page
	local box = { name = o.Name, column = o.Column or 1, height = o.Height or "auto", tab = self, spacing = o.RowSpacing or 8, padY = o.PadY or 8 }
	local holder = Box(self.inner, 0, 0, 100, 100)
	local fill = Box(holder, 0, 18, 100, 80, T.Group, 13)
	local lineFrame = Box(holder, 1, 19, 98, 78, nil, 12)
	local line = Stroke(lineFrame, T.Border)
	local title = Label(holder, "", 12, 0, 11, FontSemi)
	local content = Box(holder, 0, 18, 100, 80)
	local scope = newScope(self.scope)
	local scroller
	local flow = newFlow({ parent = content, scope = scope, x = 12, y = box.padY, w = 100, rw = 100, spacing = box.spacing, separators = true, level = 0, win = win,
		path = self.name .. "/" .. o.Name, store = win.store, search = { win = win, tab = self, tabName = self.name, box = o.Name } })
	flow.hostRight = function()
		local a = toStage(holder.AbsolutePosition)
		return a.X + box.width
	end
	scope:paint(function()
		local a = scope.alpha
		fill.BackgroundColor3, fill.BackgroundTransparency = T.Group, 1 - a
		line.Color, line.Transparency = T.Border, 1 - a
		setText(title, tr(o.Name), 11, FontSemi)
		title.TextColor3, title.TextTransparency = T.Title, 1 - 0.5 * a
	end)
	box.holder, box.fill, box.lineFrame, box.content, box.flow, box.scope = holder, fill, lineFrame, content, flow, scope
	flow.box = box
	-- the widgets are built knowing the column width, which the column split decides
	local columns = self.weights
	local total = 0
	for i = 1, 2 do total += columns and columns[i] or 1 end
	local usable = 600 - 8
	local width = usable * (columns and columns[box.column] or 1) / total
	box.width = width
	flow.w, flow.rw = width - 24, width - 24
	setWH(holder, width, 100)
	setWH(fill, width, 80)
	setWH(lineFrame, width - 2, 78)
	setWH(content, width, 80)
	if o.Scrollable then
		content.ClipsDescendants = true
		scope.clip = content
		local inner = Box(content, 0, 0, width, 80)
		flow.parent = inner
		box.inner = inner
		scroller = { y = 0, max = 0 }
		box.scroller = scroller
		local fadeTop = Box(content, 0, 0, width, 40, White)
		local fadeBottom = Box(content, 0, 40, width, 40, White)
		local gTop = New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 1) }, fadeTop)
		local gBottom = New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, fadeBottom)
		box.fadeTop, box.fadeBottom = fadeTop, fadeBottom
		local function paintFades()
			local topStrength = sat(scroller.y / 40)
			local bottomStrength = sat((scroller.max - scroller.y) / 40)
			local color = T.Group
			fadeTop.BackgroundColor3, fadeBottom.BackgroundColor3 = color, color
			fadeTop.BackgroundTransparency = 1 - topStrength * scope.alpha
			fadeBottom.BackgroundTransparency = 1 - bottomStrength * scope.alpha
		end
		box.paintFades = paintFades
		scope:paint(paintFades)
		Scroll(scope, content, function(dy)
			scroller.y = clamp(scroller.y - dy, 0, scroller.max)
			setXY(inner, 0, -scroller.y)
			paintFades()
		end)
	end
	table.insert(self.boxes, box)
	setmetatable(box, { __index = function(_, key)
		local method = Flow[key]
		if method then return function(_, ...) return method(flow, ...) end end
	end })
	return box
end

function TabMeta:layout()
	local cursors = { 0, 0 }
	local pageH = self.win.pageH
	for _, box in self.boxes do
		local used = box.flow.y
		if used <= (box.isCustom and 0 or box.padY) then
			box.holder.Visible = false
			continue
		end
		box.holder.Visible = true
		local h = floor(used - box.spacing + box.padY + 18)
		-- picked once, so a list that grows later does not jump to the other side
		box.side = box.side or (cursors[1] <= cursors[2] and 1 or 2)
		local i = box.side
		setXY(box.holder, i == 1 and 0 or 304, cursors[i])
		setWH(box.holder, box.width, h)
		setWH(box.fill, box.width, h - 18)
		setWH(box.lineFrame, box.width - 2, h - 20)
		setWH(box.content, box.width, h - 18)
		cursors[i] += h + 8
	end
	local total = max(cursors[1], cursors[2]) - 8
	self.sc.max = max(0, total + 6 - pageH)
	setWH(self.inner, 600, max(pageH, total))
	self.scrollTo(self.sc.y)
end

-- One line of a framed list: accent border while selected, optional trailing action.
function Flow:Framed(label, o)
	o = o or {}
	local W, scope, top = o.Width or self.rw, self.scope, self.y
	local row = Box(self.parent, self.x, top, W, 36)
	local fill = Box(row, 0, 0, W, 36, T.FrameInactive, 8)
	local lineFrame = Box(row, 1, 1, W - 2, 34, nil, 7)
	local line = Stroke(lineFrame, Accent)
	local icon, text = splitIcon(label)
	local textX = 12
	local glyph
	if icon then
		glyph = Glyph(row, icon, 14)
		glyph:center(12 + glyph.boxW * 0.5, 18)
		textX = round(12 + glyph.boxW + 8)
	end
	local name = Label(row, "", textX, capY(18, 12), 12)
	local hot, on = Anim(0, 15), Anim(o.Selected and 1 or 0, 14)
	local actionHot, actionFill, actionPaint, actionLabel, actionGlyph
	if o.ActionIcon or o.ActionLabel then
		actionHot = Anim(0, 15)
		local iconW = 0
		if o.ActionIcon then iconW = glyphContours(o.ActionIcon).adv / 512 * 14 end
		local labelW = o.ActionLabel and measure(tr(o.ActionLabel), 12) or 0
		local aw = iconW + labelW + (o.ActionIcon and o.ActionLabel and 6 or 0) + 16
		local ax = W - 6 - aw
		local action = Box(row, ax, 6, aw, 24)
		actionFill = Box(action, 0, 0, aw, 24, T.FrameInactive, 6)
		if o.ActionIcon then
			actionGlyph = Glyph(action, o.ActionIcon, 14)
			actionGlyph:center(8 + iconW * 0.5, 12)
		end
		if o.ActionLabel then
			actionLabel = Label(action, tr(o.ActionLabel), 8 + iconW + (o.ActionIcon and 6 or 0), capY(12, 12), 12)
		end
		actionPaint = function()
			local a = scope.alpha
			actionFill.BackgroundColor3, actionFill.BackgroundTransparency = T.FrameInactive, 1 - 0.8 * actionHot.v * a
			local color = T.Disabled:Lerp(T.Text, actionHot.v)
			if actionGlyph then actionGlyph:paint(color, a) end
			if actionLabel then actionLabel.TextColor3, actionLabel.TextTransparency = color, 1 - a end
		end
		actionHot.cb = actionPaint
		scope:paint(actionPaint)
		Hit(scope, action, { hover = function(b) actionHot:to(b and 1 or 0) end, click = o.Action })
	end
	local function paint()
		local a = scope.alpha
		fill.BackgroundColor3, fill.BackgroundTransparency = T.FrameInactive, 1 - (0.45 + 0.35 * hot.v) * a
		line.Color = T.PopupBorder:Lerp(Accent, on.v)
		line.Transparency = 1 - (0.55 + 0.45 * on.v) * a
		setText(name, tr(text), 12)
		name.TextColor3 = T.Text
		name.TextTransparency = 1 - (0.85 + 0.15 * max(hot.v, on.v)) * a
		if glyph then glyph:paint(T.Text, (0.85 + 0.15 * max(hot.v, on.v)) * a) end
	end
	hot.cb, on.cb = paint, paint
	scope:paint(paint)
	Hit(scope, row, { hover = function(b) hot:to(b and 1 or 0) end, click = o.Callback })
	self.y += 36 + self.spacing
	local object = {}
	function object:Select(state) on:to(state and 1 or 0) end
	return object
end

--[[ ---------------------------------------- Window ---------------------------------------- ]]

local WindowMeta = {}
WindowMeta.__index = WindowMeta

function WindowMeta:pos() return self.position end

function WindowMeta:dragTo(target)
	local view = viewport()
	self.dragTarget = Vector2.new(clamp(target.X, 120 - 800, view.X - 120), clamp(target.Y, 0, max(0, view.Y - 60)))
	if self.moving then return end
	self.moving = true
	Run(function(dt)
		self.position = self.position:Lerp(self.dragTarget, 1 - exp(-20 * dt))
		if (self.dragTarget - self.position).Magnitude < 0.5 then self.position = self.dragTarget end
		setXY(self.frame, round(self.position.X), round(self.position.Y))
		if self.position == self.dragTarget then
			self.moving = false
			return false
		end
		return true
	end)
end

function WindowMeta:Group(name)
	self.groupFirst = self.groupFirst == nil
	local label = Label(self.sideInner, "", 10, 0, 11, FontSemi)
	local scope = self.sideScope
	scope:paint(function()
		setText(label, tr(name), 11, FontSemi)
		label.TextColor3, label.TextTransparency = T.Title, 1 - 0.5 * scope.alpha
	end)
	table.insert(self.sideItems, { kind = "group", frame = label, first = self.groupFirst })
end

function WindowMeta:selectTab(tab, instantly)
	if self.current == tab then return end
	local previous = self.current
	self.current = tab
	if previous then
		previous.page.Visible = false
		previous.scope.inert = true
	end
	flushLazy(tab.page)
	tab.page.Visible = true
	tab.scope.inert = false
	local parent = tab.parentTab
	self:setExpanded(tab.expandedOwner or (parent) or (tab.children and tab) or nil)
	for _, t in self.tabs do t:paintActive() end
	if instantly then self.pageAnim:set(1) else self.pageAnim:set(0); self.pageAnim:to(1) end
end

function WindowMeta:setExpanded(owner)
	if self.expanded == owner then return end
	if self.expanded then self.expanded.expandAnim:to(0) end
	self.expanded = owner
	if owner then owner.expandAnim:to(1) end
end

function WindowMeta:relayoutSide()
	local y = 0
	for _, item in self.sideItems do
		if item.kind == "group" then
			if not item.first then y += 10 end
			setXY(item.frame, 10, y + 1)
			y = floor(y + 12.5 + 4)
		elseif not item.tab.parentTab then
			local tab = item.tab
			setXY(tab.row, 0, y)
			y += 34
			if tab.children then
				local v = tab.expandAnim.v
				setXY(tab.subClip, 0, y)
				for i, child in tab.children do
					child.row.Visible = v > 0.01
					child.rowScope.own = v
					child.rowScope:refresh()
					setXY(child.row, 0, (i - 1) * 34)
				end
				local full = #tab.children * 34
				setWH(tab.subClip, 150, round(full * v))
				y += round(full * v)
			end
		end
	end
	local view = self.sideClip.Size.Y.Offset
	local scroll = self.sideScroll
	scroll.max = max(0, y - view)
	scroll.y = clamp(scroll.y, 0, scroll.max)
	setXY(self.sideInner, 0, -round(scroll.y))
	setWH(self.sideInner, 150, max(view, y))
end

function WindowMeta:Tab(o)
	local win = self
	local parentTab = o.Parent
	local tab = setmetatable({ win = win, name = o.Name, boxes = {}, parentTab = parentTab }, TabMeta)
	local host = parentTab and parentTab.subClip or self.sideInner
	local row = Box(host, 0, 0, 150, 30)
	local indent = parentTab and 10 or 0
	local scope = newScope(self.tabsScope)
	local pill = Box(row, 6 + indent, 0, 138 - indent, 30, T.TabActive, 6)
	local glyph = Glyph(row, o.Icon, 14)
	glyph:center(6 + indent + 9 + 8, 15)
	local label = ScrollText(row, 6 + indent + 32, 0, 138 - indent - 32 - 8, 30, 12)
	local active, hover = Anim(0, 4.85), Anim(0, 4.85)
	local function paint()
		local a = scope.alpha
		pill.BackgroundColor3 = T.TabActive
		pill.BackgroundTransparency = 1 - sat(active.v + hover.v * 0.4) * a
		local icon = T.Disabled
		if hover.v > 0 then icon = icon:Lerp(T.Text, hover.v) end
		if active.v > 0 then icon = icon:Lerp(Accent, active.v) end
		glyph:paint(icon, a)
		label:set(tr(o.Name))
		label:paint(T.Disabled:Lerp(T.Text, sat(active.v + hover.v)), a)
	end
	active.cb, hover.cb = paint, paint
	scope:paint(paint)
	tab.row, tab.rowScope = row, scope
	function tab:paintActive()
		local on = win.current == tab or (tab.children and win.current and win.current.parentTab == tab)
		active:to(on and 1 or 0)
	end
	Hit(scope, row, {
		hover = function(b) hover:to(b and 1 or 0); label:hover(b) end,
		click = function()
			if tab.children then
				local cur = win.current
				if not (cur and cur.parentTab == tab) then
					win:selectTab(tab.children[1])
				else
					win:setExpanded(tab)
				end
			else
				win:selectTab(tab)
			end
		end,
	})
	local page = Box(self.pages, 0, 0, 605, self.pageH)
	page.Visible = false
	page.ClipsDescendants = true
	LazyRoots[page] = {}
	local inner = Box(page, 0, 0, 600, self.pageH)
	tab.page, tab.inner = page, inner
	tab.pageScope = newScope(self.pagesScope)
	tab.pageScope.inert = true
	tab.pageScope.clip = page
	tab.scope = tab.pageScope
	local sc = { y = 0, max = 0 }
	tab.sc = sc
	local bar = Box(page, 602, 0, 3, 30, White, 1)
	local function paintBar()
		bar.Visible = sc.max > 0
		if sc.max <= 0 then return end
		local view = win.pageH
		local length = max(24, view * view / (view + sc.max))
		setWH(bar, 3, round(length))
		setXY(bar, 602, round((view - length) * sc.y / sc.max))
		bar.BackgroundColor3, bar.BackgroundTransparency = T.Disabled, 1 - 0.6 * tab.pageScope.alpha
	end
	tab.pageScope:paint(paintBar)
	function tab.scrollTo(y)
		sc.y = clamp(y, 0, sc.max)
		setXY(inner, 0, -round(sc.y))
		paintBar()
	end
	Scroll(tab.pageScope, page, function(dy) tab.scrollTo(sc.y - dy) end)
	local entry = { kind = "tab", tab = tab }
	table.insert(self.tabs, tab)
	if parentTab then
		-- sub-tabs live in their parent's clip; relayout handles position and fade
		parentTab.children = parentTab.children or {}
		table.insert(parentTab.children, tab)
		entry.subIndex = #parentTab.children
	else
		function tab:EnableChildren()
			tab.expandAnim = Anim(0, 12, function() win:relayoutSide() end, 0.01)
			tab.subClip = Box(win.sideInner, 0, 0, 150, 0)
			tab.subClip.ClipsDescendants = true
			return tab
		end
	end
	table.insert(self.sideItems, entry)
	if not self.current and not parentTab then self:selectTab(tab, true) end
	return tab
end

function WindowMeta:Finish()
	for _, tab in self.tabs do tab:layout() end
	self:relayoutSide()
	for _, tab in self.tabs do tab:paintActive() end
	self.configs.init()
	self.scope:refresh()
	return self
end

-- Puts a value that is not a control into configs.
function WindowMeta:Flag(id, get, set)
	self.store.controls[id] = { get = get, set = set }
	local waiting = self.store.pending[id]
	if waiting ~= nil then
		self.store.pending[id] = nil
		set(waiting)
	end
end

function WindowMeta:Get(id)
	local control = self.store.controls[id]
	if control then return control.get() end
	return self.store.pending[id]
end

local function settingsChanged()
	if CurrentWindow then CurrentWindow.queueSettings() end
end

function Library:SetTheme(name)
	if not Palettes[name] then return end
	Library.Theme = name
	repaintAll()
	settingsChanged()
end

function Library:SetAccent(color)
	Accent = color
	repaintAll()
	settingsChanged()
end

function Library:SetLanguage(index)
	Library.Language = index
	if CurrentWindow and CurrentWindow.onLanguage then CurrentWindow.onLanguage() end
	repaintAll()
	settingsChanged()
end

function Library:SetScale(scale)
	setRasterScale(scale)
	repaintAll()
	settingsChanged()
end

local function buildSearch(win, top)
	local scope, parent = win.topScope, win.frame
	local rightX, baseY = 750, 15
	local plate = Box(parent, rightX - 30, baseY, 30, 30, T.FrameInactive, 6)
	local iconHit = Box(parent, rightX - 30, baseY, 30, 30)
	local mag = Glyph(parent, "SEARCH", 14)
	mag:center(rightX - 15, baseY + 15)
	local input = New("TextBox", {
		Text = "", PlaceholderText = "", ClearTextOnFocus = false, BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12, Visible = false,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ClipsDescendants = true,
	}, parent)
	local placeholder = Label(parent, "", 0, 0, 12)
	placeholder.Visible = false
	local isOpen, hovered, hotA, openA = false, false, nil, nil
	local results
	local listFrame, listScope, listRows = nil, nil, {}
	local listA = 0
	local sel = 1
	local hits = {}
	local function paint()
		local a, o, h = scope.alpha, openA.v, hotA.v
		local e = o * o * (3 - 2 * o)
		local width = 30 + (250 - 30) * e
		if win.onSearch then win.onSearch(e > 0.01) end
		setXY(plate, round(rightX - width), baseY)
		setWH(plate, round(width), 30)
		plate.BackgroundColor3, plate.BackgroundTransparency = T.FrameInactive, 1 - (0.5 + 0.3 * max(h, e)) * a
		mag:paint(T.Disabled:Lerp(T.Text, max(h, e)), a)
		local textX = round(rightX - width + 12)
		local textW = max(1, rightX - 30 + 4 - textX)
		input.Visible = e > 0.01
		placeholder.Visible = e > 0.01 and input.Text == ""
		setXY(input, textX, capY(baseY + 15, 12))
		setWH(input, textW, 16)
		setXY(placeholder, textX, capY(baseY + 15, 12))
		input.TextColor3, input.TextTransparency = T.Text, 1 - e * a
		setText(placeholder, tr("Search functions..."), 12)
		placeholder.TextColor3, placeholder.TextTransparency = T.Disabled, 1 - 0.75 * e * a
	end
	hotA, openA = Anim(0, 15, paint), Anim(0, 16, paint)
	scope:paint(paint)

	local foldMap = { [0x401] = 0x435, [0x451] = 0x435, [0x130] = 105, [0x131] = 105, [0xC7] = 99, [0xE7] = 99, [0x11E] = 103, [0x11F] = 103, [0x15E] = 115, [0x15F] = 115, [0xD6] = 111, [0xF6] = 111, [0xDC] = 117, [0xFC] = 117 }
	local function fold(text)
		local out = {}
		for _, code in utf8.codes(text) do
			if code >= 65 and code <= 90 then code += 32
			elseif code >= 0x410 and code <= 0x42F then code += 0x20
			else code = foldMap[code] or code end
			table.insert(out, utf8.char(code))
		end
		return table.concat(out)
	end
	local rowW, rowH = 238, 32
	local function ensureList()
		if listFrame then return end
		local card = newCard({ width = 250, rounding = 12, name = "SearchList" })
		card.frame.Active = true
		listFrame, listScope = card, card.scope
		table.insert(Windows, { frame = card.frame, scope = card.scope })
		for i = 1, 8 do
			local row = Box(card.content, 6, 6 + (i - 1) * rowH, rowW, rowH)
			local bg = Box(row, 0, 0, rowW, rowH, T.FrameInactive, 6)
			local labelClip = Box(row, 0, 0, rowW, rowH)
			labelClip.ClipsDescendants = true
			local a = Label(labelClip, "", 10, capY(16, 12), 12)
			local b = Label(labelClip, "", 0, capY(16, 12), 12)
			local m = Label(labelClip, "", 0, capY(16, 12), 12)
			local path = New("TextLabel", {
				Text = "", BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12, Size = UDim2.fromOffset(150, 16),
				Position = UDim2.fromOffset(rowW - 10 - 150, capY(16, 12)), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top,
			}, row)
			local t = Anim(0, 15)
			local rowObj = { row = row }
			local function paintRow()
				local alpha = card.scope.alpha
				bg.BackgroundColor3, bg.BackgroundTransparency = T.FrameInactive, 1 - 0.8 * t.v * alpha
				a.TextColor3, a.TextTransparency = T.Text, 1 - alpha
				m.TextColor3, m.TextTransparency = Accent, 1 - alpha
				b.TextColor3, b.TextTransparency = T.Text, 1 - alpha
				path.TextColor3, path.TextTransparency = T.Disabled, 1 - 0.9 * alpha
			end
			t.cb = paintRow
			card.scope:paint(paintRow)
			rowObj.fill = function(entry, startAt, needleLen)
				local shown = tr(entry.label)
				local first = utf8.offset(shown, startAt or (utf8.len(shown) + 1)) or (#shown + 1)
				local after = startAt and utf8.offset(shown, startAt + needleLen) or (#shown + 1)
				local part1, part2, part3 = string.sub(shown, 1, first - 1), string.sub(shown, first, after - 1), string.sub(shown, after)
				setText(a, part1, 12)
				setText(m, part2, 12)
				setText(b, part3, 12)
				local w1 = part1 ~= "" and measure(part1, 12) or 0
				setXY(m, round(10 + w1), capY(16, 12))
				setXY(b, round(10 + w1 + (part2 ~= "" and measure(part2, 12) or 0)), capY(16, 12))
				path.Text = tr(entry.tabName) .. "   " .. tr(entry.box or "")
				setWH(labelClip, max(1, rowW - 10 - measure(path.Text, 12) - 6), rowH)
				rowObj.entry = entry
			end
			rowObj.t = t
			Hit(card.scope, row, {
				hover = function(state)
					if state then
						sel = i
						for k, r in listRows do r.t:to(k == sel and 1 or 0) end
					end
				end,
				click = function() if rowObj.entry then results(rowObj.entry) end end,
			})
			listRows[i] = rowObj
		end
		local empty = Label(card.content, "", 16, capY(22, 12), 12)
		empty.Visible = false
		card.scope:paint(function()
			setText(empty, tr("No matching functions"), 12)
			empty.TextColor3, empty.TextTransparency = T.Disabled, 1 - card.scope.alpha
		end)
		card.empty = empty
	end
	local function setList(show)
		ensureList()
		local card = listFrame
		card.frame.ZIndex = 50000
		if show then
			card.frame.Visible = true
			local a = toStage(parent.AbsolutePosition)
			card.base = Vector2.new(a.X + rightX - 250, a.Y + baseY + 30 + 8)
			card:apply()
			card.isOpen = true
		else
			card.isOpen = false
		end
		card:startFade()
	end
	local function refreshHits()
		local q = fold(input.Text)
		table.clear(hits)
		if q ~= "" then
			local prefix = 0
			for _, entry in win.searchIndex do
				if #hits >= 8 then break end
				if not string.match(entry.label, "^%d+$") then
					local folded = fold(tr(entry.label))
					local at = string.find(folded, q, 1, true)
					if at then
						at = utf8.len(folded, 1, at) -- characters, since folding can change byte lengths
						if at == 1 then
							prefix += 1
							table.insert(hits, prefix, { entry, at })
						else
							table.insert(hits, { entry, at })
						end
					elseif string.find(fold(entry.label), q, 1, true) then
						table.insert(hits, { entry })
					end
				end
			end
		end
		sel = clamp(sel, 1, max(1, #hits))
		ensureList()
		for i, row in listRows do
			local hit = hits[i]
			row.row.Visible = hit ~= nil
			if hit then row.fill(hit[1], hit[2], utf8.len(q)) end
			row.t:to(i == sel and 1 or 0)
		end
		listFrame.empty.Visible = #hits == 0
		listFrame:setHeight(12 + max(1, #hits) * rowH)
		setList(isOpen and q ~= "" and input:IsFocused())
	end
	local function setOpen(state)
		isOpen = state
		openA:to(state and 1 or 0)
		if state then
			input.Visible = true
			input:CaptureFocus()
		else
			input.Text = ""
			input:ReleaseFocus()
			setList(false)
		end
	end
	results = function(entry)
		win:selectTab(entry.tab)
		local tabObj = entry.tab
		if tabObj and tabObj.parentTab then win:setExpanded(tabObj.parentTab) end
		if entry.flow and entry.flow.box then tabObj.scrollTo(entry.flow.box.holder.Position.Y.Offset + entry.y - 30) end
		setOpen(false)
		entry.flash = 1.2
		Run(function(dt)
			entry.flash = max(0, entry.flash - dt)
			if entry.paint then entry.paint() end
			return entry.flash > 0
		end)
	end
	input:GetPropertyChangedSignal("Text"):Connect(function()
		placeholder.Visible = input.Visible and input.Text == ""
		if isOpen then refreshHits() end
	end)
	input.FocusLost:Connect(function(enter)
		if enter and hits[sel] then
			results(hits[sel][1])
			return
		end
		task.delay(0.25, function()
			if input:IsFocused() or not isOpen then return end
			if listFrame and listFrame.frame.Visible and (inside(listFrame.frame, mouseAbs()) or (Press and inside(listFrame.frame, Press.start))) then return end
			if input.Text == "" and not hovered then setOpen(false) else setList(false) end
		end)
	end)
	Hit(scope, iconHit, {
		hover = function(b) hovered = b; hotA:to(b and 1 or 0) end,
		click = function() setOpen(not isOpen) end,
	})
	Hit(scope, input, {})
	connect(UserInputService.InputBegan, function(input2)
		if not isOpen then return end
		if input2.KeyCode == Enum.KeyCode.Escape then
			setOpen(false)
		elseif #hits > 0 and (input2.KeyCode == Enum.KeyCode.Down or input2.KeyCode == Enum.KeyCode.Up) then
			local count = #hits
			sel = input2.KeyCode == Enum.KeyCode.Down and sel % count + 1 or (sel - 2) % count + 1
			for k, r in listRows do r.t:to(k == sel and 1 or 0) end
		end
	end)
	win.search = { setOpen = setOpen }
end

-- Presets on disk. One JSON file per preset; `selected` is the one loaded right now.
local function newConfigs(win, onChanged)
	local store = win.store
	local configDir, trashDir = win.folder .. "/configs", win.folder .. "/trash"
	local M = { list = {}, trash = {}, selected = 1 }
	local sequence = 0

	local function stamp()
		sequence += 1
		return os.time() + sequence / 1000
	end
	local function pathFor(dir, name) return dir .. "/" .. safeName(name) .. ".json" end
	local function snapshot()
		local values = {}
		for id, value in store.pending do values[id] = value end
		for id, control in store.controls do values[id] = control.get() end
		return values
	end
	local function apply(values)
		if type(values) ~= "table" then return end
		for id, value in values do
			local control = store.controls[id]
			if control then control.set(value) else store.pending[id] = value end
		end
	end
	local function writeConfig(dir, cfg, values)
		Files.write(pathFor(dir, cfg.name), encodeJSON({ name = cfg.name, created = cfg.created, modified = cfg.modified, values = values }))
	end
	local function readValues(dir, cfg)
		local data = decodeJSON(Files.read(pathFor(dir, cfg.name)))
		return type(data) == "table" and data.values or {}
	end
	local function unique(list, name, except)
		local function taken(candidate)
			local key = string.lower(safeName(candidate))
			for _, cfg in list do
				if cfg ~= except and string.lower(safeName(cfg.name)) == key then return true end
			end
			return false
		end
		if not taken(name) then return name end
		local n = 2
		while taken(name .. " " .. n) do n += 1 end
		return name .. " " .. n
	end
	local function scan(dir, into)
		table.clear(into)
		for _, file in Files.list(dir) do
			if string.sub(file, -5) == ".json" then
				local data = decodeJSON(Files.read(dir .. "/" .. file))
				if type(data) == "table" then
					table.insert(into, { name = data.name or string.sub(file, 1, -6), created = tonumber(data.created) or 0, modified = tonumber(data.modified) or 0 })
				end
			end
		end
	end

	function M.current() return M.list[M.selected] end

	function M.create(name)
		local time = stamp()
		local cfg = { name = unique(M.list, name), created = time, modified = time }
		table.insert(M.list, cfg)
		writeConfig(configDir, cfg, snapshot())
		return #M.list
	end

	function M.save(i)
		local cfg = M.list[i]
		cfg.modified = stamp()
		writeConfig(configDir, cfg, snapshot())
	end

	function M.load(i)
		M.selected = i
		Library.Loading = true
		apply(readValues(configDir, M.list[i]))
		Library.Loading = false
		if win.afterLoad then task.defer(win.afterLoad) end
		win.queueSettings()
	end

	function M.rename(i, name)
		local cfg = M.list[i]
		local values = readValues(configDir, cfg)
		Files.delete(pathFor(configDir, cfg.name))
		cfg.name = unique(M.list, name, cfg)
		cfg.modified = stamp()
		writeConfig(configDir, cfg, values)
		win.queueSettings()
	end

	function M.duplicate(i)
		local source = M.list[i]
		local time = stamp()
		local copy = { name = unique(M.list, source.name), created = time, modified = time }
		writeConfig(configDir, copy, readValues(configDir, source))
		table.insert(M.list, i + 1, copy)
		if M.selected > i then M.selected += 1 end
		return copy
	end

	function M.remove(i)
		local cfg = table.remove(M.list, i)
		local values = readValues(configDir, cfg)
		Files.delete(pathFor(configDir, cfg.name))
		cfg.name = unique(M.trash, cfg.name)
		writeConfig(trashDir, cfg, values)
		table.insert(M.trash, cfg)
		if #M.list == 0 then M.create("Default") end
		if M.selected > i or M.selected > #M.list then M.selected = max(1, M.selected - 1) end
		win.queueSettings()
		return cfg
	end

	function M.restore(j)
		local cfg = table.remove(M.trash, j)
		local values = readValues(trashDir, cfg)
		Files.delete(pathFor(trashDir, cfg.name))
		cfg.name = unique(M.list, cfg.name)
		cfg.modified = stamp()
		writeConfig(configDir, cfg, values)
		table.insert(M.list, cfg)
		return cfg
	end

	function M.purge(j)
		local cfg = table.remove(M.trash, j)
		Files.delete(pathFor(trashDir, cfg.name))
	end

	-- Hands the preset's file to the clipboard, where the executor provides one.
	function M.export(i)
		if type(setclipboard) ~= "function" then return false end
		return (pcall(setclipboard, Files.read(pathFor(configDir, M.list[i].name)) or ""))
	end

	function M.init()
		Files.folder(configDir)
		Files.folder(trashDir)
		scan(configDir, M.list)
		scan(trashDir, M.trash)
		if #M.list == 0 then M.create("Default") end
		M.selected = 1
		for i, cfg in M.list do
			if cfg.name == win.saved.lastConfig then M.selected = i end
		end
		onChanged()
	end

	return M
end

local function buildConfigPopup(win, configs, onChanged)
	local sortMode = 1
	local searchText = ""
	local card, rowsScope, searchInput
	local rebuild, rowMenu, sortMenu, binMenu, menuRow
	local listClip, listInner, listScroll
	local listY, width, inner, rowH, rowGap = 90, 340, 320, 36, 8

	local function notify(title, text, ...)
		pushNotification(tr(title), string.format(tr(text), ...))
	end
	local function copied(i)
		if configs.export(i) then
			notify("Share", "Copied %s to the clipboard", configs.list[i].name)
		else
			pushNotification(tr("Share"), tr("Clipboard is not available"))
		end
	end
	local function order()
		local out = {}
		local needle = string.lower(searchText)
		for i, cfg in configs.list do
			if needle == "" or string.find(string.lower(cfg.name), needle, 1, true) then table.insert(out, i) end
		end
		table.sort(out, function(a, b)
			local x, y = configs.list[a], configs.list[b]
			if sortMode == 2 then return x.modified > y.modified end
			if sortMode == 3 then return string.lower(x.name) < string.lower(y.name) end
			return x.created > y.created
		end)
		return out
	end
	local function pick(i)
		if i == configs.selected then return end
		configs.load(i)
		notify("Config Loaded", "Loaded config: %s", configs.list[i].name)
		rebuild()
		onChanged()
	end

	rebuild = function()
		if not card or not listClip then return end
		if rowsScope then
			local index = table.find(card.scope.kids, rowsScope)
			if index then table.remove(card.scope.kids, index) end
		end
		rowsScope = newScope(card.scope)
		rowsScope.clip = listClip
		for _, child in listInner:GetChildren() do child:Destroy() end
		local list = order()
		local rows = max(1, #list)
		local listH = min(rows, 7) * (rowH + rowGap) - rowGap
		setWH(listClip, inner, listH)
		setWH(listInner, inner, rows * (rowH + rowGap) - rowGap)
		listScroll.max = max(0, rows * (rowH + rowGap) - rowGap - listH)
		listScroll.y = clamp(listScroll.y, 0, listScroll.max)
		setXY(listInner, 0, -listScroll.y)
		card:setHeight(10 + listY + listH + 10)
		if #list == 0 then
			local empty = Label(listInner, "", 0, capY(rowH * 0.5, 12), 12)
			empty.Text = tr("No presets found")
			setWH(empty, inner, 16)
			empty.TextXAlignment = Enum.TextXAlignment.Center
			rowsScope:paint(function() empty.TextColor3, empty.TextTransparency = T.Disabled, 1 - rowsScope.alpha end)
		end
		for n, i in list do
			local cfg = configs.list[i]
			local isSelected = i == configs.selected
			local rowFrame = Box(listInner, 0, (n - 1) * (rowH + rowGap), inner, rowH)
			local fill = Box(rowFrame, 0, 0, inner, rowH, T.FrameInactive, 8)
			local tint = Box(rowFrame, 0, 0, inner, rowH, Accent, 8)
			local line = Stroke(Box(rowFrame, 1, 1, inner - 2, rowH - 2, nil, 7), Accent)
			local nameLabel = Label(rowFrame, "", 12, capY(rowH * 0.5, 12), 12)
			local hov = Anim(isSelected and 1 or 0, 15)
			local function paintRow()
				local a = rowsScope.alpha
				fill.BackgroundColor3, fill.BackgroundTransparency = T.FrameInactive, 1 - (0.45 + 0.4 * hov.v) * a
				tint.BackgroundColor3, tint.BackgroundTransparency = Accent, isSelected and 1 - 0.1 * a or 1
				line.Color = isSelected and Accent or T.PopupBorder
				line.Transparency = 1 - (isSelected and 1 or 0.5) * a
				setText(nameLabel, cfg.name, 12)
				nameLabel.TextColor3 = T.Text
				nameLabel.TextTransparency = 1 - ((isSelected and 1 or 0.85) + (isSelected and 0 or 0.15) * hov.v) * a
			end
			hov.cb = paintRow
			rowsScope:paint(paintRow)
			local actX = inner - 10 - 26
			local menuX = actX - 26 - 2
			IconButton(rowFrame, rowsScope, "ELLIPSIS_H", menuX, 0, 26, rowH, DimHot, function()
				menuRow = i
				rowMenu:open(1, mouseAbs())
			end)
			IconButton(rowFrame, rowsScope, isSelected and "SAVE" or "CLOUD_DOWNLOAD_ALT", actX, 0, 26, rowH, DimHot, function()
				if isSelected then
					configs.save(i)
					notify("Config Saved", "Saved changes to %s", cfg.name)
				else
					pick(i)
				end
			end)
			local lastClick = 0
			Hit(rowsScope, rowFrame, {
				hover = function(b) hov:to((b or isSelected) and 1 or 0) end,
				click = function()
					local now = os.clock()
					if now - lastClick < 0.35 then
						local box = New("TextBox", {
							Text = cfg.name, ClearTextOnFocus = false, BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12,
							TextColor3 = T.Text, Position = UDim2.fromOffset(12, capY(rowH * 0.5, 12)), Size = UDim2.fromOffset(menuX - 18, 16),
							TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5,
						}, rowFrame)
						nameLabel.Visible = false
						box:CaptureFocus()
						box.FocusLost:Connect(function(enter)
							if enter and box.Text ~= "" and box.Text ~= cfg.name then
								local old = cfg.name
								configs.rename(i, box.Text)
								notify("Config Renamed", "Renamed %s to %s", old, cfg.name)
							end
							box:Destroy()
							rebuild()
							onChanged()
						end)
						return
					end
					lastClick = now
					pick(i)
				end,
			})
		end
		rowsScope:refresh()
	end

	local function miniCard(w, build, offX, offY)
		return newCard({
			width = w, name = "CfgMenu", build = build,
			place = function(self2, point)
				local at = toStage(point or mouseAbs())
				local a = win:pos()
				return Vector2.new(clamp(at.X + offX, a.X + 10, a.X + 800 - w - 10), clamp(at.Y + offY, a.Y + 10, a.Y + win.h - self2.height - 10))
			end,
		})
	end
	local function red()
		local color = Color3.new(.898, .286, .29)
		return color, color
	end

	rowMenu = miniCard(152, function(c)
		MenuRow(c, 10, 132, "SHARE", "Share", DimHot, function()
			if configs.list[menuRow] then copied(menuRow) end
			closePopupsTo(1)
		end)
		MenuRow(c, 43, 132, "COPY", "Duplicate", DimHot, function()
			if configs.list[menuRow] then
				local copy = configs.duplicate(menuRow)
				notify("Config Duplicated", "Duplicated %s", copy.name)
				rebuild()
			end
			closePopupsTo(1)
		end)
		MenuRow(c, 76, 132, "TRASH", "Delete", red, function()
			if configs.list[menuRow] then
				local gone = configs.remove(menuRow)
				notify("Config Deleted", "Removed config: %s", gone.name)
				rebuild()
				onChanged()
			end
			closePopupsTo(1)
		end)
		c:setHeight(20 + 33 * 3)
	end, 8, 14)

	local sortOptions = { "Newest First", "Recently Modified", "Alphabetical" }
	local sortW = choiceWidth(sortOptions)
	sortMenu = miniCard(sortW, function(c)
		local rows
		rows = choiceRows(c, sortW - 20, sortOptions, function(i) return i == sortMode end, function(i)
			sortMode = i
			for _, r in rows do r() end
			rebuild()
		end, 10)
		c:setHeight(20 + 3 * 33)
	end, -(sortW - 28), 24)

	local binScope, binRebuild
	binMenu = miniCard(216, function(c)
		local holder = Box(c.content, 10, 10, 196, 33)
		binRebuild = function()
			if binScope then
				local index = table.find(c.scope.kids, binScope)
				if index then table.remove(c.scope.kids, index) end
			end
			binScope = newScope(c.scope)
			for _, child in holder:GetChildren() do child:Destroy() end
			if #configs.trash == 0 then
				local empty = New("TextLabel", {
					Text = tr("Bin is empty"), BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12, Size = UDim2.fromOffset(196, 16),
					Position = UDim2.fromOffset(0, capY(16.5, 12)), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top,
				}, holder)
				binScope:paint(function() empty.TextColor3, empty.TextTransparency = T.Disabled, 1 - binScope.alpha end)
			end
			for i, cfg in configs.trash do
				local y = (i - 1) * 33
				local name = Label(holder, cfg.name, 2, y + capY(16.5, 12), 12)
				binScope:paint(function() name.TextColor3, name.TextTransparency = T.Text, 1 - binScope.alpha end)
				IconButton(holder, binScope, "TRASH", 196 - 52 - 6, y, 26, 33, red, function()
					configs.purge(i)
					binRebuild()
				end)
				IconButton(holder, binScope, "UNDO", 196 - 26, y, 26, 33, DimHot, function()
					local back = configs.restore(i)
					notify("Config Restored", "Restored %s", back.name)
					binRebuild()
					rebuild()
				end)
			end
			local n = max(1, #configs.trash)
			setWH(holder, 196, n * 33)
			c:setHeight(20 + n * 33)
			binScope:refresh()
		end
		binRebuild()
	end, -110, 24)
	binMenu.onOpen = function() if binRebuild then binRebuild() end end

	local function ensure()
		if card then return card end
		card = newCard({
			width = width, name = "Presets",
			place = function()
				local a = win:pos()
				return Vector2.new(a.X + 190 + 35, a.Y + 15 + 36)
			end,
			build = function(c)
				local content, scope = c.content, c.scope
				local o = 10
				local iconW = glyphContours("CLOUD").adv / 512 * 14
				local badgeW = 12 + iconW + 7 + measure(tr("Presets"), 14, FontSemi) + 12
				local badge = Box(content, o, o, round(badgeW), 30, Accent, 8)
				local cloud = Glyph(badge, "CLOUD", 14)
				cloud:center(12 + iconW * 0.5, 15)
				local title = Label(badge, "", round(12 + iconW + 7), capY(15, 14), 14, FontSemi)
				scope:paint(function()
					badge.BackgroundColor3, badge.BackgroundTransparency = Accent, 1 - scope.alpha
					cloud:paint(White, scope.alpha)
					setText(title, tr("Presets"), 14, FontSemi)
					title.TextColor3, title.TextTransparency = White, 1 - scope.alpha
				end)
				local top = o + 1
				local x = o + inner - 28
				IconButton(content, scope, "PLUS", x, top, 28, 28, DimHot, function()
					configs.selected = configs.create("Unnamed")
					win.queueSettings()
					pushNotification(tr("Config Created"), tr("Created new config"))
					rebuild()
					onChanged()
				end)
				x -= 34
				IconButton(content, scope, "TRASH_RESTORE", x, top, 28, 28, DimHot, function() binMenu:open(1, mouseAbs()) end)
				x -= 34
				IconButton(content, scope, "CLOUD_UPLOAD_ALT", x, top, 28, 28, function() return Accent, T.Text end, function()
					if configs.current() then copied(configs.selected) end
				end)

				local searchY = o + 30 + 14
				local fieldW = inner - 34 - 8
				local field = Box(content, o, searchY, fieldW, 34, T.FrameInactive, 8)
				local fieldLine = Stroke(Box(field, 1, 1, fieldW - 2, 32, nil, 7), T.PopupBorder)
				local mag = Glyph(field, "SEARCH", 14)
				mag:center(12 + mag.boxW * 0.5, 17)
				local textX = round(12 + mag.boxW + 10)
				searchInput = New("TextBox", {
					Text = "", ClearTextOnFocus = false, BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(textX, capY(17, 12)),
					Size = UDim2.fromOffset(fieldW - 12 - textX, 16), ClipsDescendants = true,
				}, field)
				local hint = Label(field, "", textX, capY(17, 12), 12)
				local sortBox = Box(content, o + inner - 34, searchY, 34, 34, T.FrameInactive, 8)
				local sortLine = Stroke(Box(sortBox, 1, 1, 32, 32, nil, 7), T.PopupBorder)
				IconButton(content, scope, "SORT_AMOUNT_DOWN", o + inner - 34, searchY, 34, 34, DimHot, function() sortMenu:open(1, mouseAbs()) end)
				scope:paint(function()
					local a = scope.alpha
					field.BackgroundColor3, field.BackgroundTransparency = T.FrameInactive, 1 - 0.85 * a
					sortBox.BackgroundColor3, sortBox.BackgroundTransparency = T.FrameInactive, 1 - 0.85 * a
					fieldLine.Color, fieldLine.Transparency = T.PopupBorder, 1 - 0.6 * a
					sortLine.Color, sortLine.Transparency = T.PopupBorder, 1 - 0.6 * a
					mag:paint(T.Disabled, a)
					searchInput.TextColor3, searchInput.TextTransparency = T.Text, 1 - a
					setText(hint, tr("Search"), 12)
					hint.TextColor3, hint.TextTransparency = T.Disabled, 1 - 0.75 * a
				end)
				searchInput:GetPropertyChangedSignal("Text"):Connect(function()
					searchText = searchInput.Text
					hint.Visible = searchText == "" and not searchInput:IsFocused()
					rebuild()
				end)
				Hit(scope, searchInput, {})
				searchInput.Focused:Connect(function() hint.Visible = false end)
				searchInput.FocusLost:Connect(function() hint.Visible = searchInput.Text == "" end)

				listClip = Box(content, o, o + listY, inner, 100)
				listClip.ClipsDescendants = true
				listInner = Box(listClip, 0, 0, inner, 100)
				listScroll = { y = 0, max = 0 }
				Scroll(scope, listClip, function(dy)
					listScroll.y = clamp(listScroll.y - dy, 0, listScroll.max)
					setXY(listInner, 0, -listScroll.y)
				end)
				rebuild()
			end,
		})
		return card
	end
	return function()
		local c = ensure()
		c:open(0)
		rebuild()
	end
end

-- Centred, but low enough to leave the island its strip at the top.
local function startPosition(tall)
	local view = viewport()
	local spare = max(0, view.Y - tall)
	return Vector2.new(floor((view.X - 800) * 0.5), floor(min(spare, max(spare * 0.5, 42 / Scale))))
end

-- settings.json only remembers which preset is selected; the look belongs to the script's own config.
local function loadSaved(folder)
	Files.folder(folder)
	local saved = decodeJSON(Files.read(folder .. "/settings.json"))
	return type(saved) == "table" and saved or {}
end

function Library:CreateWindow(o)
	o = o or {}
	buildScreen()
	preloadFonts()
	connectInput()
	if o.Scale then setRasterScale(o.Scale) end
	local folder = o.Folder or "NeverloseReloaded"
	Files.folder(folder)
	local saved = loadSaved(folder)
	local tall = o.Height or 600
	local start = startPosition(tall)
	local frame = Box(Stage, start.X, start.Y, 800, tall)
	frame.Active, frame.Name, frame.ZIndex = true, "Menu", 10
	New("TextButton", { Modal = true, Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0) }, frame) -- frees a locked mouse
	local scope = newScope(Root)
	local win = setmetatable({
		frame = frame, scope = scope, position = start, dragTarget = start, tabs = {}, sideItems = {}, searchIndex = {}, Library = Library,
		folder = folder, saved = saved, store = { controls = {}, pending = {}, used = {} }, h = tall, pageH = tall - 91,
	}, WindowMeta)
	table.insert(Windows, win)
	CurrentWindow = win

	local waiting, timer = false, 0
	local function writeSettings()
		local current = win.configs and win.configs.current()
		Files.write(folder .. "/settings.json", encodeJSON({ lastConfig = current and current.name or nil }))
	end
	function win.queueSettings()
		timer = 0.4
		if waiting then return end
		waiting = true
		Run(function(dt)
			timer -= dt
			if timer > 0 then return true end
			waiting = false
			writeSettings()
			return false
		end)
	end

	local side = Box(frame, 0, 0, 800, tall, T.Side, 20)
	Shadow(side, 22, 0.45, 4)
	local plate = Box(frame, 170, 0, 630, tall, T.Body, 20)
	local topClip = Box(frame, 170, 0, 630, 61)
	topClip.ClipsDescendants = true
	local topBar = Box(topClip, 0, 0, 630, 120, T.Top, 20)
	local topLine = Box(frame, 185, 60, 600, 1, T.Border)
	local sideLine = Box(frame, 10, 60, 150, 1, T.Border)
	local userLine = Box(frame, 10, tall - 48, 150, 1, T.Border)
	scope:paint(function()
		side.BackgroundColor3, plate.BackgroundColor3, topBar.BackgroundColor3 = T.Side, T.Body, T.Top
		topLine.BackgroundColor3, sideLine.BackgroundColor3, userLine.BackgroundColor3 = T.Border, T.Border, T.Border
	end)

	-- wordmark, tracked by hand like the original
	local sideScope = newScope(scope)
	win.sideScope = sideScope
	local function tracked(text, x, y, size, font, spacing, alpha)
		local letters = {}
		local pen = x
		for i = 1, #text do
			local ch = string.sub(text, i, i)
			if ch ~= " " then table.insert(letters, Label(frame, ch, round(pen), y, size, font)) end
			pen += measure(ch, size, font) + spacing
		end
		sideScope:paint(function()
			for _, letter in letters do
				letter.TextColor3, letter.TextTransparency = T.Text, 1 - alpha * sideScope.alpha
			end
		end)
	end
	tracked(o.Brand or "NEVERLOSE", 28, 15, 14, FontSemi, 0.935, 1)
	tracked(o.SubBrand or "", 28, 31, 11, FontSemi, 2.17, 0.62)

	-- the tab list scrolls on its own, it does not fit a phone otherwise
	local sideClip = Box(frame, 10, 66, 150, tall - 118)
	sideClip.ClipsDescendants = true
	win.sideClip = sideClip
	win.sideInner = Box(sideClip, 0, 0, 150, tall - 118)
	win.tabsScope = newScope(sideScope)
	win.tabsScope.clip = sideClip
	win.sideScroll = { y = 0, max = 0 }
	Scroll(win.tabsScope, sideClip, function(dy)
		local s = win.sideScroll
		s.y = clamp(s.y - dy, 0, s.max)
		setXY(win.sideInner, 0, -round(s.y))
	end)

	-- content area
	local pagesScope = newScope(scope)
	win.pagesScope = pagesScope
	local pages = Box(frame, 185, 66, 605, tall - 72)
	win.pages = pages
	win.pageH = tall - 72
	win.pageAnim = Anim(0, 2.76, function(v)
		setXY(pages, 185, 71 - round(5 * v))
		pagesScope:setAlpha(v)
	end, 0.004)

	-- top bar
	local topScope = newScope(scope)
	win.topScope = topScope
	local presetPlate = Box(frame, 190, 15, 160, 30, T.FrameInactive, 6)
	local saveHit = Box(frame, 190, 15, 35, 30)
	local saveIcon = Glyph(frame, "SAVE", 14)
	saveIcon:center(190 + 17, 30)
	local divider = Box(frame, 225, 15, 1, 30, T.Divider)
	local dropHit = Box(frame, 225, 15, 125, 30)
	local dropClip = Box(frame, 225, 15, 100, 30)
	dropClip.ClipsDescendants = true
	local dropLabel = Label(dropClip, "", 0, capY(15, 12), 12)
	local dropChevron = Glyph(frame, "CHEVRON_DOWN", 14)
	local saveHot, dropHot, presetA = false, false, nil
	local function layoutTop()
		local current = win.configs and win.configs.current()
		local name = current and current.name or "None"
		local textW = measure(name, 12)
		local chevW = glyphContours("CHEVRON_DOWN").adv / 512 * 14
		local dropW = floor(clamp(textW + chevW + 40, 125, 250))
		local btnW = 35 + dropW
		setWH(presetPlate, btnW, 30)
		setWH(dropHit, dropW, 30)
		local labelArea = dropW - chevW - 24
		setWH(dropClip, 12 + labelArea, 30)
		setText(dropLabel, name, 12)
		setXY(dropLabel, round(12 + max(0, labelArea - textW) * 0.5), capY(15, 12))
		dropChevron:center(190 + btnW - 12 - chevW * 0.5, 30)
	end
	local function paintTop()
		local a = topScope.alpha
		presetPlate.BackgroundColor3 = T.FrameInactive
		presetPlate.BackgroundTransparency = 1 - (0.5 + presetA.v * 0.3) * a
		saveIcon:paint(saveHot and Accent or T.Text, a)
		divider.BackgroundColor3, divider.BackgroundTransparency = T.Divider, 1 - A.Divider * a
		dropLabel.TextColor3, dropLabel.TextTransparency = T.Text, 1 - a
		dropChevron:paint(T.Disabled, a)
	end
	presetA = Anim(0, 15, paintTop)
	topScope:paint(paintTop)
	local function presetsChanged()
		layoutTop()
		paintTop()
	end
	win.configs = newConfigs(win, presetsChanged)
	layoutTop()
	local function updatePreset()
		presetA:to((saveHot or dropHot) and 1 or 0)
		paintTop()
	end
	Hit(topScope, saveHit, {
		hover = function(b) saveHot = b; updatePreset() end,
		click = function()
			local current = win.configs.current()
			if current then
				win.configs.save(win.configs.selected)
				pushNotification(tr("Config Saved"), string.format(tr("Saved changes to %s"), current.name))
			end
		end,
	})
	local openConfigs = buildConfigPopup(win, win.configs, presetsChanged)
	Hit(topScope, dropHit, { hover = function(b) dropHot = b; updatePreset() end, click = openConfigs })
	buildSearch(win)
	IconButton(frame, topScope, "TIMES", 763, 15, 30, 30, DimHot, function()
		if o.OnClose then o.OnClose() end
	end)

	-- account block: a shortcut to the look settings
	local profile = { name = o.UserName or "Player", status = o.UserStatus or "" }
	local userHit = Box(frame, 10, tall - 45, 150, 40)
	Avatar.new(userHit, 8, 5, 30, sideScope)
	local nameL = ScrollText(userHit, 47, 5, 100, 16, 12)
	local subL = ScrollText(userHit, 47, 21, 100, 15, 11)
	local hotUser = Anim(0, 15)
	local function paintUser()
		local a = sideScope.alpha
		nameL:set(profile.name)
		subL:set(tr(profile.status))
		nameL:paint(T.Disabled:Lerp(T.Text, 0.8 + 0.2 * hotUser.v), a)
		subL:paint(T.Disabled, a)
	end
	hotUser.cb = paintUser
	sideScope:paint(paintUser)
	Hit(sideScope, userHit, {
		hover = function(b) hotUser:to(b and 1 or 0) end,
		click = function() if o.OnUser then o.OnUser() end end,
	})

	win.Screen = Screen
	return win
end

-- Back to the middle, after the screen or the scale changed.
function WindowMeta:Recentre()
	self.position = startPosition(self.h)
	self.dragTarget = self.position
	setXY(self.frame, self.position.X, self.position.Y)
end

function Library:Unload()
	for _, connection in Connections do connection:Disconnect() end
	table.clear(Connections)
	table.clear(Tickers)
	table.clear(Moving)
	Connected = false
	Library.Capture, Library.Capturing = nil, false
	if Screen then Screen:Destroy() end
	Screen = nil
end

--[[ ======================================== Hub adapter =====================================
	Same calls the hub already made to its previous interface (CreateWindow, AddTab, Build,
	AddFloatButton, Notify, the island...), drawn with the Neverlose widgets above.
============================================================================================ ]]

local function buildAdapter()
	local UI = { API = 1, Name = "NeverloseUI" }
	function UI:CheckAPI(minimum) return UI.API >= (minimum or 1) end

	local TweenService = game:GetService("TweenService")
	local Lighting = game:GetService("Lighting")

	local function c(r, g, b) return Color3.fromRGB(r, g, b) end
	local ORDER = { "Neverlose", "Mint", "Obsidian", "Aurora", "Amethyst", "Rose", "Frost", "Void" }
	local THEMES = {
		Neverlose = { base = "Dark", accent = c(81, 124, 253), onacc = c(255, 255, 255) },
		Mint = { base = "Dark", accent = c(82, 214, 165), onacc = c(7, 21, 18) },
		Obsidian = { base = "Dark", accent = c(110, 168, 255), onacc = c(255, 255, 255) },
		Aurora = { base = "Dark", accent = c(70, 226, 196), onacc = c(6, 24, 22) },
		Amethyst = { base = "Dark", accent = c(176, 128, 255), onacc = c(255, 255, 255) },
		Rose = { base = "Dark", accent = c(255, 118, 160), onacc = c(255, 255, 255) },
		Frost = { base = "Light", accent = c(64, 120, 255), onacc = c(255, 255, 255) },
		Void = { base = "Dark", accent = c(150, 150, 165), onacc = c(0, 0, 0) },
	}
	local TAB_ICONS = {
		bolt = "BOLT", scope = "CROSSHAIRS", shield = "SHIELD_ALT", sparkles = "MAGIC", eye = "IMAGE",
		gamecontroller = "ROCKET", document = "LIST_ALT", gearshape = "COG", paintpalette = "PALETTE",
	}
	local SUB_ICONS = {
		Pull = "BULLSEYE", Motion = "RUNNING", Magnet = "ATOM", Finish = "CHECK", Tuning = "SLIDERS_H",
		Buttons = "MOUSE", Fonts = "FONT", General = "SLIDERS_H", Noclip = "CLONE", Controls = "MOUSE", Debug = "WAVE_SQUARE",
	}

	local function create(class, props, parent)
		local object = Instance.new(class)
		for key, value in props do object[key] = value end
		object.Parent = parent
		return object
	end
	local function corner(object, px)
		local found = object:FindFirstChildOfClass("UICorner") or create("UICorner", {}, object)
		found.CornerRadius = UDim.new(0, px)
		return found
	end
	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end

	function UI:CreateWindow(opts)
		opts = opts or {}
		local cfg = opts.Config or {}
		if not THEMES[cfg.Theme] then cfg.Theme = "Neverlose" end
		if cfg.Notify == nil then cfg.Notify = true end
		if cfg.Island == nil then cfg.Island = true end

		local env = (getgenv and getgenv()) or _G
		if env.__NeverloseHubWindow then pcall(function() env.__NeverloseHubWindow:Destroy() end) end

		local win = { Config = cfg, Name = opts.Name or "Hub" }
		env.__NeverloseHubWindow = win
		local alive, visible, built = true, false, false
		local refreshers, themeFns, binds, connections, dirty = {}, {}, {}, {}, {}
		local function track(connection)
			table.insert(connections, connection)
			return connection
		end
		local function changed() if opts.OnConfigChanged then pcall(opts.OnConfigChanged, cfg) end end
		local function sound(kind)
			if opts.Sound and not Library.Loading then pcall(opts.Sound, kind) end
		end
		Library.Translate = function(text)
			local translate = rawget(win, "Translate")
			return translate and translate(text) or text
		end

		local function themeNow() return THEMES[cfg.Theme] or THEMES.Neverlose end
		Library.Theme, Accent = themeNow().base, themeNow().accent
		applyPalette()

		-- size: a shorter window on phones, then scaled to fit
		local camera = workspace.CurrentCamera
		local function screenSize()
			local size = camera and camera.ViewportSize
			if size and size.X > 50 then return size end
			return Vector2.new(1280, 720)
		end
		local tall = screenSize().Y < 620 and 430 or 600
		local function fitScale()
			local size = screenSize()
			return clamp(min((size.X - 16) / 800, (size.Y - 50) / tall), 0.42, 1)
		end
		local function targetScale() return fitScale() * clamp(tonumber(cfg.UIScale) or 1, 0.7, 1.3) end

		local lib, appearancePage, closeQuick, islandShow
		local localPlayer = Players.LocalPlayer
		lib = Library:CreateWindow({
			Folder = "PrismaticHub_UI", Brand = "PRISMATIC", SubBrand = "HUB", Height = tall, Scale = targetScale(),
			UserName = localPlayer and localPlayer.DisplayName or "Player", UserStatus = "by Javier",
			OnClose = function() win:Hide() end,
			OnUser = function() if appearancePage then lib:selectTab(appearancePage) end end,
		})
		lib.frame.Visible = false
		win.Gui = Screen

		local islandGui = create("ScreenGui", {
			Name = "PrismaticHubIsland", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000000,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, guiParent())
		win.IslandGui = islandGui
		table.insert(Overlays, islandGui)

		-- ---------------------------------------------------------------
		-- helpers the script uses to build its own buttons
		-- ---------------------------------------------------------------
		local function colorOf(key)
			if type(key) == "function" then return key() end
			if key == "accent" then return Accent end
			if key == "onacc" then return themeNow().onacc end
			if key == "sub" then return T.Disabled end
			if key == "off" then return T.TabActive end
			if key == "bg" then return T.Body end
			if key == "bg2" then return T.Side end
			if key == "border" then return T.PopupBorder end
			return T.Text
		end
		local function bind(object, property, key)
			object[property] = colorOf(key)
			for _, entry in binds do
				if entry[1] == object and entry[2] == property then
					entry[3] = key
					return
				end
			end
			table.insert(binds, { object, property, key })
		end
		local function paintBinds()
			for i = #binds, 1, -1 do
				local entry = binds[i]
				if entry[1].Parent then entry[1][entry[2]] = colorOf(entry[3]) else table.remove(binds, i) end
			end
		end
		local TI = { fast = TweenInfo.new(0.12), med = TweenInfo.new(0.25) }
		local function play(object, info, goal)
			local tween = TweenService:Create(object, info, goal)
			tween:Play()
			return tween
		end
		local function pressable(button)
			local scaler = create("UIScale", {}, button)
			button.InputBegan:Connect(function(input) if isPress(input) then play(scaler, TI.fast, { Scale = 0.9 }) end end)
			button.InputEnded:Connect(function(input) if isPress(input) then play(scaler, TI.fast, { Scale = 1 }) end end)
		end
		local function text(parent, str, size, colorKey)
			local label = create("TextLabel", {
				BackgroundTransparency = 1, Text = str or "", TextSize = size or 12, FontFace = FontMedium,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, parent)
			bind(label, "TextColor3", colorKey or "fg")
			return label
		end
		local H = { create = create, bind = bind, pressable = pressable, round = corner, T = colorOf, play = play, TI = TI, text = text }
		win.Helpers = H

		function win:OnTheme(fn) table.insert(themeFns, fn) end

		local function repaint()
			repaintAll()
			paintBinds()
		end
		local function applyTheme()
			Library.Theme, Accent = themeNow().base, themeNow().accent
			repaint()
			for _, fn in themeFns do task.spawn(fn) end
		end

		function win:Refresh()
			for _, fn in refreshers do
				local ok, err = pcall(fn)
				if not ok then warn("[NeverloseUI] refresh: " .. tostring(err)) end
			end
			repaint()
		end

		-- ---------------------------------------------------------------
		-- window: show / hide / blur
		-- ---------------------------------------------------------------
		local blur
		local function applyBlur()
			local on = alive and visible and cfg.Blur == true
			if on and not blur then
				blur = create("BlurEffect", { Name = "PrismaticHubBlur", Size = 0 }, Lighting)
			end
			if blur then
				blur.Enabled = on
				blur.Size = on and (tonumber(cfg.BlurAmount) or 10) or 0
			end
		end
		function win:IsVisible() return visible end
		function win:IsListening() return Library.Capturing == true end
		function win:Show()
			visible = true
			lib.frame.Visible = true
			if closeQuick then closeQuick() end
			applyBlur()
		end
		function win:Hide()
			visible = false
			closePopupsTo(0)
			HideTip()
			lib.frame.Visible = false
			applyBlur()
		end
		function win:Toggle() if visible then win:Hide() else win:Show() end end

		-- call once every tab has been built
		function win:Finish()
			if built then return end
			built = true
			lib:Finish()
			win:Show()
		end

		function win:Destroy()
			if not alive then return end
			alive = false
			for _, connection in connections do connection:Disconnect() end
			table.clear(connections)
			if blur then blur:Destroy() end
			islandGui:Destroy()
			table.clear(Overlays)
			Library:Unload()
			if env.__NeverloseHubWindow == win then env.__NeverloseHubWindow = nil end
		end

		-- ---------------------------------------------------------------
		-- tabs and rows
		-- ---------------------------------------------------------------
		local function relayout(page)
			if not built or dirty[page] then return end
			dirty[page] = true
			task.defer(function()
				dirty[page] = nil
				if alive then page:layout() end
			end)
		end

		local function accessor(row, kind)
			if row.Get then return row.Get, (row.Set or row.Callback or function() end) end
			local source, key = row.Table or cfg, row.Key
			local own = row.Table ~= nil and row.Table ~= cfg
			return function() return source[key] end, function(value)
				source[key] = value
				if kind then sound(kind == "toggle" and (value and "ON" or "OFF") or "CLICK") end
				if row.Callback then row.Callback(value) end
				if own then changed() end
			end
		end

		local function restack(box)
			local y = box.padY
			for _, entry in box.rows do
				setXY(entry.frame, 0, y)
				y += entry.height + 2
			end
			box.flow.y = #box.rows > 0 and y - 2 + box.spacing or 0
		end

		local function makeApi(page)
			local api = { lib = page }
			local subs, box = {}, nil

			local function plainBox()
				if not box or box.isCustom then box = page:Box({ Name = "" }) end
				return box
			end

			function api:SubTab(name)
				if subs[name] then return subs[name] end
				if not page.children then page:EnableChildren() end
				local child = lib:Tab({ Name = name, Parent = page, Icon = SUB_ICONS[name] or "ELLIPSIS_H" })
				if lib.current == page then lib:selectTab(child, true) end
				lib:relayoutSide()
				subs[name] = makeApi(child)
				return subs[name]
			end

			function api:Section(row)
				box = page:Box({ Name = string.upper(row.Title or "") })
			end

			function api:Toggle(row)
				local get, set = accessor(row, "toggle")
				local control = plainBox():Toggle({
					Name = row.Title, Default = get() and true or false, Tip = row.Desc or "",
					Callback = function(value) task.spawn(set, value) end,
				})
				table.insert(refreshers, function()
					local value = get() and true or false
					if control:Get() ~= value then control:Set(value, true) end
				end)
				return control
			end

			function api:Slider(row)
				local get, set = accessor(row)
				local control = plainBox():Slider({
					Name = row.Title, Min = row.Min, Max = row.Max, Step = row.Step or 1, Format = row.Format,
					Default = tonumber(get()) or row.Min, Tip = row.Desc,
					Callback = function(value) task.spawn(set, value) end,
				})
				table.insert(refreshers, function()
					local value = tonumber(get())
					if value then control:Set(value, true) end
				end)
				return control
			end

			function api:Choice(row)
				local get, set = accessor(row, "click")
				local options = row.Options
				local control
				if row.Multi then
					local function flags()
						local current, result = get(), {}
						for i, name in options do
							result[i] = if type(current) == "table" then current[name] == true else current == name
						end
						return result
					end
					control = plainBox():Multi({
						Name = row.Title, Options = options, Default = flags(), Tip = row.Desc,
						Callback = function(chosen)
							local picked, count = {}, 0
							for i, name in options do
								if chosen[i] then
									picked[name] = true
									count += 1
								end
							end
							if count == 0 then
								control:Set(flags(), true) -- at least one stays on
								return
							end
							task.spawn(set, picked)
						end,
					})
					table.insert(refreshers, function() control:Set(flags(), true) end)
				else
					control = plainBox():Combo({
						Name = row.Title, Options = options, Default = table.find(options, get()) or 1, Tip = row.Desc,
						Callback = function(value) task.spawn(set, value) end,
					})
					table.insert(refreshers, function()
						local i = table.find(options, get())
						if i then control:Set(i, true) end
					end)
				end
				return control
			end

			function api:Keybind(row)
				local get, set = accessor(row)
				local control = plainBox():Keybind({
					Name = row.Title, Prefix = row.Prefix, Default = get(), Tip = row.Desc,
					Callback = function(value)
						task.spawn(function()
							set(value)
							win:Refresh()
						end)
					end,
				})
				table.insert(refreshers, function() control:Set(get(), true) end)
				return control
			end

			function api:Button(row)
				plainBox():Button({ Name = row.Title, Label = row.Label, Confirm = row.Confirm, Tip = row.Desc, Callback = row.Callback })
			end

			function api:Info(row)
				plainBox():Text({ Text = row.Text, TextSize = row.TextSize, Bold = row.Bold, Align = row.Align, Color = row.Color, Height = row.Height })
			end

			-- a row the script draws itself; returns something with :Destroy()
			function api:Custom(height, builder)
				if not (box and box.isCustom) then
					box = page:Box({ Name = "" })
					box.isCustom, box.rows = true, {}
					box.flow.separators = false
					box.flow.y = 0
				end
				local own = box
				local holder = Box(own.flow.parent, 0, 0, own.width, height)
				local entry = { frame = holder, height = height }
				table.insert(own.rows, entry)
				local helpers = table.clone(H)
				-- use this for taps: it tells a tap apart from a swipe
				function helpers.click(object, fn)
					Hit(own.scope, object, { click = function() task.spawn(fn) end })
				end
				restack(own)
				local ok, err = pcall(builder, holder, helpers)
				if not ok then warn("[NeverloseUI] custom row: " .. tostring(err)) end
				relayout(page)
				return {
					Destroy = function()
						local index = table.find(own.rows, entry)
						if not index then return end
						table.remove(own.rows, index)
						for i = #own.scope.items, 1, -1 do
							local gui = own.scope.items[i].gui
							if gui == holder or gui:IsDescendantOf(holder) then table.remove(own.scope.items, i) end
						end
						holder:Destroy()
						restack(own)
						relayout(page)
					end,
				}
			end

			function api:Build(rows)
				local target = api
				for _, row in rows do
					if row.Type == "SubTab" then
						target = api:SubTab(row.Title)
					else
						local add = target[row.Type]
						if add then
							add(target, row)
							relayout(target.lib)
						else
							warn("[NeverloseUI] unknown row type: " .. tostring(row.Type))
						end
					end
				end
			end

			return api
		end

		local groups = {}
		function win:AddTab(name, o)
			o = o or {}
			local group = string.upper(o.Section or "General")
			if not groups[group] then
				groups[group] = true
				lib:Group(group)
			end
			local page = lib:Tab({ Name = name, Icon = TAB_ICONS[o.Icon] or "ELLIPSIS_H" })
			lib:relayoutSide()
			return makeApi(page)
		end

		-- ---------------------------------------------------------------
		-- notifications
		-- ---------------------------------------------------------------
		function win:Notify(title, message, o)
			if not cfg.Notify or not alive then return { SetProgress = function() end, Close = function() end } end
			return pushNotification(title, message, o)
		end

		-- ---------------------------------------------------------------
		-- floating round button (drag to move, tap = OnTap)
		-- ---------------------------------------------------------------
		function win:AddFloatButton(def)
			local source = def.Table or cfg
			local function value(key, default)
				local v = key and source[key]
				if v == nil then return default end
				return v
			end
			local button = create("TextButton", {
				Name = def.Name or "FloatButton", AnchorPoint = Vector2.new(0.5, 0.5), Text = def.Text or "", FontFace = FontSemi, TextSize = 13,
				AutoButtonColor = false, BorderSizePixel = 0, Active = true, ZIndex = 45,
			}, Screen)
			local round_ = corner(button, 999)
			bind(button, "BackgroundColor3", "accent")
			bind(button, "TextColor3", "onacc")
			local stroke = create("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
			local function strokeColor() return value(def.KeyLocked, false) and T.Text or T.Disabled end
			bind(stroke, "Color", strokeColor)

			local handle = { Button = button }
			function handle.Apply()
				local size = value(def.KeySize, 64)
				button.Visible = value(def.KeyVisible, true) and true or false
				button.Size = UDim2.fromOffset(size, size)
				button.TextSize = clamp(floor(size * 0.21), 10, 22)
				button.BackgroundTransparency = clamp(value(def.KeyAlpha, 0.08), 0, 0.92) -- background only, the rim stays
				local half = floor(size * 0.5)
				round_.CornerRadius = UDim.new(0, clamp(floor(value(def.KeyRound, half)), 0, half))
				button.Position = UDim2.fromScale(clamp(value(def.KeyX, 0.84), 0.05, 0.95), clamp(value(def.KeyY, 0.66), 0.08, 0.92))
				stroke.Color = strokeColor()
			end
			function handle.Destroy() pcall(function() button:Destroy() end) end

			local finger, moved, start, from = nil, false, nil, nil
			button.InputBegan:Connect(function(input)
				if not isPress(input) then return end
				moved, start = false, input.Position
				from = Vector2.new(value(def.KeyX, 0.84), value(def.KeyY, 0.66))
				finger = not value(def.KeyLocked, false) and input or nil
			end)
			button.MouseButton1Click:Connect(function()
				if moved then return end
				sound("CLICK")
				if def.OnTap then def.OnTap() end
			end)
			track(UserInputService.InputChanged:Connect(function(input)
				if not finger then return end
				if finger.UserInputType == Enum.UserInputType.Touch then
					if input ~= finger then return end
				elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				local delta = input.Position - start
				if delta.Magnitude > 6 then moved = true end
				if not moved then return end
				local size = screenSize()
				local x = clamp(from.X + delta.X / max(size.X, 1), 0.05, 0.95)
				local y = clamp(from.Y + delta.Y / max(size.Y, 1), 0.08, 0.92)
				if def.KeyX then source[def.KeyX] = x end
				if def.KeyY then source[def.KeyY] = y end
				button.Position = UDim2.fromScale(x, y)
			end))
			track(UserInputService.InputEnded:Connect(function(input)
				if finger and (input == finger or (input.UserInputType == Enum.UserInputType.MouseButton1 and finger.UserInputType == input.UserInputType)) then
					if moved then changed() end
					finger = nil
				end
			end))
			handle.Apply()
			return handle
		end

		-- ---------------------------------------------------------------
		-- status (top bar)
		-- ---------------------------------------------------------------
		local statusText, statusOn, footerText = "", false, ""
		local statusLabel = create("TextLabel", {
			BackgroundTransparency = 1, FontFace = FontMedium, TextSize = 12, RichText = true, Text = "",
			Position = UDim2.fromOffset(496, capY(30, 12)), Size = UDim2.fromOffset(216, 16),
			TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top,
		}, lib.frame)
		local function paintStatus()
			local shown = tr(statusText)
			if statusOn and shown ~= "" then
				shown = string.format('<font color="#%s">%s</font>', toHex(Accent), shown)
			end
			if footerText ~= "" then shown = shown .. (shown ~= "" and "   " or "") .. footerText end
			statusLabel.Text = shown
			statusLabel.TextColor3 = T.Disabled
		end
		lib.topScope:paint(paintStatus)
		lib.onSearch = function(open) statusLabel.Visible = not open end
		function win:SetStatus(str, active)
			statusText, statusOn = str or "", active == true
			paintStatus()
		end
		function win:SetFooter(str)
			footerText = str or ""
			paintStatus()
		end

		-- ---------------------------------------------------------------
		-- island: a small pill on top; tap it for the quick card
		-- ---------------------------------------------------------------
		local islandHolder = create("Frame", {
			Name = "Island", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, opts.IslandY or 6), Size = UDim2.fromOffset(150, 30), Visible = cfg.Island,
		}, islandGui)
		local islandScale = create("UIScale", { Scale = clamp(fitScale() + 0.15, 0.75, 1) }, islandHolder)
		local pill = create("TextButton", {
			Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		}, islandHolder)
		corner(pill, 15)
		bind(pill, "BackgroundColor3", "bg2")
		local pillStroke = create("UIStroke", { Thickness = 1.2, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
		bind(pillStroke, "Color", "accent")
		local dot = create("Frame", { BorderSizePixel = 0, Position = UDim2.new(0, 12, 0.5, -4), Size = UDim2.fromOffset(8, 8) }, pill)
		corner(dot, 4)
		local idleText, idleOn = opts.IslandText or win.Name, false
		bind(dot, "BackgroundColor3", function() return idleOn and Accent or T.Disabled end)
		local pillText = text(pill, idleText, 12, "fg")
		pillText.FontFace = FontSemi
		pillText.Position, pillText.Size = UDim2.fromOffset(28, 0), UDim2.new(0, 110, 1, 0)
		local pillFoe = text(pill, "", 11, "sub")
		pillFoe.TextXAlignment = Enum.TextXAlignment.Right
		pillFoe.AnchorPoint, pillFoe.Position, pillFoe.Size = Vector2.new(1, 0), UDim2.new(1, -12, 0, 0), UDim2.new(0, 0, 1, 0)

		local quick, panel, list, painters = nil, nil, nil, {}
		local function sizePill()
			local shown = tr(pillText.Text)
			local main = measure(shown, 12, FontSemi)
			local foe = pillFoe.Text ~= "" and min(measure(pillFoe.Text, 11), 90) or 0
			pillText.Size = UDim2.new(0, main + 4, 1, 0)
			pillFoe.Size = UDim2.new(0, foe, 1, 0)
			islandHolder.Size = UDim2.fromOffset(ceil(28 + main + (foe > 0 and foe + 14 or 0) + 14), 30)
		end
		local function paintQuick()
			if not (panel and panel.Visible) then return end
			for _, fn in painters do pcall(fn) end
			local content = list.UIListLayout.AbsoluteContentSize.Y / max(islandScale.Scale, 0.1)
			local room = (screenSize().Y - 14) / max(islandScale.Scale, 0.1) - 44
			panel.Size = UDim2.fromOffset(280, floor(min(content + 20, max(120, room))))
			list.CanvasSize = UDim2.fromOffset(0, ceil(content + 4))
		end
		closeQuick = function() if panel then panel.Visible = false end end

		local function buildQuick()
			if panel then panel:Destroy() end
			painters = {}
			panel = create("Frame", {
				Name = "QuickCard", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36),
				Size = UDim2.fromOffset(280, 200), BorderSizePixel = 0, Visible = false, Active = true,
			}, islandHolder)
			corner(panel, 12)
			bind(panel, "BackgroundColor3", "bg2")
			local edge = create("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
			bind(edge, "Color", "border")
			list = create("ScrollingFrame", {
				BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20),
				ScrollBarThickness = 2, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y,
			}, panel)
			create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
			local order = 0
			local function block(height)
				order += 1
				return create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, height), LayoutOrder = order }, list)
			end
			local function call(fn)
				local ok, a, b = pcall(fn)
				if ok then return a, b end
				return "-"
			end
			local function pair(parent, y, label, fn, x, w)
				local left = text(parent, "", 11, "sub")
				left.Position, left.Size = UDim2.new(x, 0, 0, y), UDim2.new(w, -6, 0, 16)
				local right = text(parent, "", 11, "fg")
				right.TextXAlignment = Enum.TextXAlignment.Right
				right.Position, right.Size = UDim2.new(x, 0, 0, y), UDim2.new(w, -6, 0, 16)
				table.insert(painters, function()
					left.Text = tr(label)
					right.Text = tr(tostring(call(fn)))
				end)
			end

			local head = block(34)
			local title = text(head, "", 14, "fg")
			title.FontFace, title.Size = FontSemi, UDim2.new(1, 0, 0, 18)
			local state = text(head, "", 11, "sub")
			state.Position, state.Size = UDim2.fromOffset(0, 18), UDim2.new(1, 0, 0, 14)
			table.insert(painters, function()
				title.Text = tostring(quick.Title and call(quick.Title) or win.Name)
				state.Text = tr(tostring(quick.Status and call(quick.Status) or ""))
			end)

			if quick.Lines then
				local lines = block(#quick.Lines * 17)
				for i, line in quick.Lines do pair(lines, (i - 1) * 17, line[1], line[2], 0, 1) end
			end
			if quick.Columns then
				local most = 0
				for _, column in quick.Columns do most = max(most, #column.Rows) end
				local columns = block(18 + most * 17)
				for i, column in quick.Columns do
					local x, w = (i - 1) / #quick.Columns, 1 / #quick.Columns
					local caption = text(columns, "", 11, "accent")
					caption.FontFace = FontSemi
					caption.Position, caption.Size = UDim2.new(x, 0, 0, 0), UDim2.new(w, 0, 0, 16)
					table.insert(painters, function() caption.Text = tr(column.Title) end)
					for j, row in column.Rows do pair(columns, 18 + (j - 1) * 17, row[1], row[2], x, w) end
				end
			end
			local function chip(parent)
				local button = create("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, FontFace = FontMedium, TextSize = 12, Text = "" }, parent)
				corner(button, 7)
				return button
			end
			if quick.Presets then
				local row = block(28)
				local count = #quick.Presets
				for i, name in quick.Presets do
					local button = chip(row)
					button.Position, button.Size = UDim2.new((i - 1) / count, 0, 0, 0), UDim2.new(1 / count, -6, 1, 0)
					local downAt = 0
					button.InputBegan:Connect(function(input) if isPress(input) then downAt = os.clock() end end)
					button.MouseButton1Click:Connect(function()
						local held = downAt > 0 and os.clock() - downAt >= 0.5
						local action = held and quick.OnPresetSave or quick.OnPreset
						sound("CLICK")
						if action then task.spawn(action, name) end
						task.defer(paintQuick)
					end)
					table.insert(painters, function()
						local on = quick.Current and call(quick.Current) == name
						button.Text = tr(quick.Labels and quick.Labels[name] or name)
						button.BackgroundColor3 = on and Accent or T.TabActive
						button.TextColor3 = on and themeNow().onacc or T.Text
					end)
				end
				local hint = block(14)
				local hintText = text(hint, "", 10, "sub")
				hintText.Size = UDim2.fromScale(1, 1)
				table.insert(painters, function() hintText.Text = tr("Hold a preset to save your settings into it") end)
			end
			if quick.Toggles then
				local grid = block(ceil(#quick.Toggles / 2) * 32)
				for i, toggle in quick.Toggles do
					local button = chip(grid)
					button.Position = UDim2.new(((i - 1) % 2) / 2, 0, 0, floor((i - 1) / 2) * 32)
					button.Size = UDim2.new(0.5, -6, 0, 28)
					button.MouseButton1Click:Connect(function()
						task.spawn(function()
							toggle.Set(not toggle.Get())
							paintQuick()
						end)
					end)
					table.insert(painters, function()
						local on = call(toggle.Get) == true
						button.Text = tr(toggle.Label)
						button.BackgroundColor3 = on and Accent or T.TabActive
						button.TextColor3 = on and themeNow().onacc or T.Disabled
					end)
				end
			end
		end

		pill.MouseButton1Click:Connect(function()
			sound("CLICK")
			if not quick then
				win:Toggle()
				return
			end
			panel.Visible = not panel.Visible
			paintQuick()
			task.defer(paintQuick)
		end)

		function win:SetIsland(str, active)
			if str then idleText = str end
			if active ~= nil then idleOn = active == true end
			if not quick then pillText.Text = idleText end
			dot.BackgroundColor3 = idleOn and Accent or T.Disabled
			sizePill()
		end

		function win:SetIslandQuick(definition)
			quick = definition
			if quick then
				buildQuick()
			elseif panel then
				panel:Destroy()
				panel = nil
			end
		end

		local pulse = 0
		function win:SetIslandPulse(on)
			pulse += 1
			local mine = pulse
			if not on then
				pillStroke.Thickness, pillStroke.Transparency = 1.2, 0.45
				return
			end
			task.spawn(function()
				local high = true
				while alive and pulse == mine do
					play(pillStroke, TI.med, { Thickness = high and 3 or 1.2, Transparency = high and 0 or 0.45 })
					high = not high
					task.wait(0.28)
				end
			end)
		end

		islandShow = function(on)
			islandHolder.Visible = on
			if not on then closeQuick() end
		end
		sizePill()

		task.spawn(function()
			while alive do
				if quick and islandHolder.Visible then
					local ok, err = pcall(function()
						local state, active = quick.Status()
						pillText.Text = tr(tostring(state))
						idleOn = active == true
						dot.BackgroundColor3 = idleOn and Accent or T.Disabled
						pillFoe.Text = quick.Title and tostring(quick.Title()) or ""
						sizePill()
						paintQuick()
					end)
					if not ok then warn("[NeverloseUI] island: " .. tostring(err)) end
				end
				task.wait(0.25)
			end
		end)
		win:OnTheme(function() paintQuick() end)

		-- ---------------------------------------------------------------
		-- screen size changes (rotating the phone)
		-- ---------------------------------------------------------------
		local rescaleToken = 0
		local function rescale()
			rescaleToken += 1
			local mine = rescaleToken
			task.delay(0.35, function()
				if not alive or mine ~= rescaleToken then return end
				closePopupsTo(0)
				setRasterScale(targetScale())
				repaint()
				lib:Recentre()
				islandScale.Scale = clamp(fitScale() + 0.15, 0.75, 1)
			end)
		end
		if camera then track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)) end

		-- ---------------------------------------------------------------
		-- appearance tab
		-- ---------------------------------------------------------------
		function win:AddAppearanceTab(label, o)
			local tab = win:AddTab(label or "Appearance", o)
			appearancePage = tab.lib
			local function percent(v) return string.format("%d%%", floor(v * 100 + 0.5)) end
			tab:Build({
				{ Type = "Section", Title = "Look" },
				{ Type = "Choice", Title = "Theme", Desc = "Accent color of the menu.", Table = cfg, Key = "Theme", Options = ORDER,
					Callback = function() applyTheme() changed() end },
				{ Type = "Slider", Title = "UI Scale", Table = cfg, Key = "UIScale", Min = 0.7, Max = 1.3, Step = 0.05, Format = percent,
					Callback = function() rescale() changed() end },
				{ Type = "Toggle", Title = "Background Blur", Desc = "Frosts the world behind the window.", Table = cfg, Key = "Blur",
					Callback = function() applyBlur() changed() end },
				{ Type = "Slider", Title = "Blur Amount", Table = cfg, Key = "BlurAmount", Min = 0, Max = 24, Step = 1,
					Callback = function() applyBlur() changed() end },
				{ Type = "Section", Title = "Notifications" },
				{ Type = "Toggle", Title = "Notifications", Desc = "Show notices for events.", Table = cfg, Key = "Notify", Callback = changed },
				{ Type = "Toggle", Title = "Dynamic Island", Desc = "The pill on top of the screen.", Table = cfg, Key = "Island",
					Callback = function(v) islandShow(v) changed() end },
				{ Type = "Section", Title = "Maintenance" },
				{ Type = "Button", Title = "Reset Appearance", Desc = "Restores the look to default.", Label = "RESET", Confirm = true,
					Callback = function()
						cfg.Theme, cfg.UIScale, cfg.Blur, cfg.BlurAmount, cfg.Notify, cfg.Island = "Neverlose", 1, false, 10, true, true
						applyTheme()
						rescale()
						applyBlur()
						islandShow(true)
						win:Refresh()
						changed()
						win:Notify("Appearance", "Reset to defaults")
					end },
			})
			return tab
		end

		-- presets loaded from the top bar must not play a sound per control
		lib.afterLoad = function() win:Refresh() end

		return win
	end

	return UI
end

return buildAdapter()
