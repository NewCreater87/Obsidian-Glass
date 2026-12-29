--!nocheck
-- ObsidianUI: librería black liquid glass para Roblox (ModuleScript en ReplicatedStorage)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Http = game:GetService("HttpService")

local Library = {}

local ICONS = {
	house = 98755624629571, settings = 80758916183665, palette = 86350350950064,
	bell = 97392696311902, user = 81589895647169, zap = 130551565616516,
	x = 110786993356448, minus = 118026365011536, check = 93898873302694,
	["chevron-down"] = 134243273101015, sparkles = 138635884129147,
	search = 121018724060431, info = 124560466474914,
	["triangle-alert"] = 125920361880643, ["circle-check"] = 85262178816537,
	["circle-x"] = 76821953846248,
}
function Library:AddIcon(name, id) ICONS[name] = id end

local function iconId(v)
	if not v then return "" end
	if type(v) == "number" then return "rbxassetid://" .. v end
	if ICONS[v] then return "rbxassetid://" .. ICONS[v] end
	return v
end

local rgb = Color3.fromRGB
local function theme(bg, card, a, b, mid, bg2)
	return { Bg = bg, Bg2 = bg2 or bg:Lerp(card, 0.5), Card = card, Accent = a, AccentMid = mid or a:Lerp(b, 0.5), Accent2 = b, Text = rgb(244, 245, 250), Sub = rgb(146, 150, 165) }
end
Library.Themes = {
	Obsidiana = theme(rgb(7, 7, 9), rgb(32, 32, 36), rgb(228, 228, 232), rgb(128, 128, 136)),
	Hielo = theme(rgb(3, 8, 13), rgb(22, 34, 46), rgb(90, 220, 255), rgb(170, 240, 255)),
	Amatista = theme(rgb(9, 4, 15), rgb(36, 24, 52), rgb(160, 90, 255), rgb(255, 110, 210)),
	Esmeralda = theme(rgb(2, 10, 7), rgb(19, 40, 32), rgb(40, 230, 150), rgb(170, 255, 90)),
	Carmesi = theme(rgb(12, 3, 5), rgb(46, 22, 28), rgb(255, 60, 90), rgb(255, 150, 80)),
	Oro = theme(rgb(9, 7, 2), rgb(40, 33, 18), rgb(255, 200, 70), rgb(255, 235, 170)),
	Oceano = theme(rgb(2, 5, 16), rgb(18, 28, 54), rgb(50, 120, 255), rgb(30, 230, 210)),
	Sakura = theme(rgb(13, 6, 10), rgb(46, 28, 40), rgb(255, 135, 185), rgb(255, 200, 225)),
	Lava = theme(rgb(11, 4, 1), rgb(44, 24, 14), rgb(255, 95, 20), rgb(255, 205, 40)),
	Mono = theme(rgb(0, 0, 0), rgb(30, 30, 30), rgb(235, 235, 235), rgb(120, 120, 120)),
	Venom = theme(rgb(10, 3, 12), rgb(38, 18, 40), rgb(255, 45, 190), rgb(200, 20, 60), rgb(150, 30, 140), rgb(34, 5, 24)),
	Cyberpunk = theme(rgb(8, 5, 18), rgb(30, 24, 52), rgb(0, 235, 255), rgb(255, 40, 170), rgb(150, 90, 255), rgb(28, 8, 38)),
	Toxic = theme(rgb(4, 9, 3), rgb(24, 38, 18), rgb(170, 255, 0), rgb(0, 220, 120), rgb(90, 240, 40), rgb(12, 28, 6)),
	Aurora = theme(rgb(3, 7, 16), rgb(18, 30, 48), rgb(60, 255, 190), rgb(170, 110, 255), rgb(60, 180, 255), rgb(16, 10, 36)),
	Sangre = theme(rgb(9, 1, 2), rgb(40, 12, 16), rgb(255, 40, 40), rgb(120, 0, 20), rgb(200, 10, 35), rgb(32, 2, 6)),
}

local function new(class, props, children)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("GuiButton") then o.AutoButtonColor = false end
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then o[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = o end
	if props and props.Parent then o.Parent = props.Parent end
	return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end

local function accentSequence(T)
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, T.Accent), ColorSequenceKeypoint.new(0.5, T.AccentMid),
		ColorSequenceKeypoint.new(1, T.Accent2) })
end

local function softGlow(parent, color, strength)
	local f = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, Parent = parent })
	local g = new("UIGradient", { Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1 - strength), NumberSequenceKeypoint.new(0.2, 1 - strength * 0.62),
		NumberSequenceKeypoint.new(0.4, 1 - strength * 0.28), NumberSequenceKeypoint.new(0.6, 1 - strength * 0.07),
		NumberSequenceKeypoint.new(0.75, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = f })
	return f, g
end

-- ===== PANTALLAS DE CARGA =====
-- Estilos: "Obsidiana" (defecto), "Anillo", "Puntos", "Barras", o tu propia animación con Custom
function Library:Loading(o)
	o = o or {}
	local T = Library.Themes[o.Theme or "Obsidiana"] or Library.Themes.Obsidiana
	local duration = o.Duration or 3
	local gui = new("ScreenGui", { Name = "ObsidianUILoading", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Active = true, Parent = gui }, {
		new("UIGradient", { Color = ColorSequence.new(T.Bg, T.Bg2), Rotation = 90 }) })
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ClipToDeviceSafeArea = false
	local glows = {}
	for i = 1, 2 do
		local _, g = softGlow(back, i == 1 and T.Accent or T.Accent2, 0.11)
		glows[i] = g
	end
	local fit = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 360, 0.8, 2)
	local center = new("Frame", { Size = UDim2.fromOffset(320, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1, Parent = back })
	local zoom = new("UIScale", { Scale = fit * 0.8, Parent = center })
	local function gradient(p, rot)
		return new("UIGradient", { Color = accentSequence(T), Rotation = ((rot or 0) + (o.GradientAngle or 0)) % 360, Parent = p })
	end
	local function dot(parent, size, color)
		return new("Frame", { Size = UDim2.fromOffset(size, size), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, Parent = parent }, { corner(999) })
	end
	local function text(y, h, value, size, color, font)
		return new("TextLabel", { Size = UDim2.new(1, 0, 0, h), Position = UDim2.fromOffset(0, y), BackgroundTransparency = 1,
			Text = value, TextSize = size, TextColor3 = color, Font = font, Parent = center })
	end

	local stage = new("Frame", { Size = UDim2.fromOffset(160, 160), Position = UDim2.new(0.5, -80, 0, 0), BackgroundTransparency = 1, Parent = center })
	local animate
	local style = o.Style or "Obsidiana"
	local function logo()
		if o.Logo then
			return new("ImageLabel", { Size = UDim2.fromOffset(76, 76), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1, Image = iconId(o.Logo), ScaleType = Enum.ScaleType.Fit, Parent = stage })
		end
		-- Logo ObsidianUI: gema facetada dibujada con código
		local gem = new("Frame", { Size = UDim2.fromOffset(62, 62), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45, BackgroundColor3 = Color3.new(1, 1, 1), Parent = stage }, { corner(12) })
		gradient(gem, 45)
		local face = new("Frame", { Size = UDim2.fromOffset(40, 40), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15, Parent = gem }, { corner(14) })
		local core = new("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1), Parent = face }, { corner(4) })
		gradient(core, 225)
		return gem
	end

	if o.Custom then
		animate = o.Custom(stage, T) -- puede devolver function(tiempo, progreso)
	else
		local mark = logo()
		local base = mark.Size
		local parts = {}
		if style == "Obsidiana" then
			for i = 1, 10 do parts[i] = dot(stage, 4 + i % 3 * 2, i % 2 == 0 and T.Accent or T.Accent2) end
		elseif style == "Anillo" then
			local ring = new("Frame", { Size = UDim2.fromOffset(132, 132), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1, Parent = stage }, { corner(999) })
			local st = new("UIStroke", { Thickness = 4, Color = Color3.new(1, 1, 1), Parent = ring })
			parts[1] = gradient(st)
			parts[1].Transparency = NumberSequence.new(0, 1)
		elseif style == "Puntos" then
			for i = 1, 5 do parts[i] = dot(stage, 10, T.Accent:Lerp(T.Accent2, (i - 1) / 4)) end
		elseif style == "Barras" then
			for i = 1, 9 do
				parts[i] = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = T.Accent:Lerp(T.Accent2, (i - 1) / 8), Parent = stage }, { corner(4) })
			end
		end
		animate = function(t)
			local pulse = 1 + math.sin(t * 3) * 0.06
			mark.Size = UDim2.fromOffset(base.X.Offset * pulse, base.Y.Offset * pulse)
			if style == "Obsidiana" then
				for i, p in ipairs(parts) do
					local a = t * 1.8 + i * math.pi / 5
					local r = 66 + math.sin(t * 2 + i) * 10
					p.Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r)
					p.BackgroundTransparency = 0.35 - math.sin(a) * 0.35
				end
			elseif style == "Anillo" then
				parts[1].Rotation = (t * 320) % 360
			elseif style == "Puntos" then
				for i, p in ipairs(parts) do
					p.Position = UDim2.new(0.5, (i - 3) * 22, 0.94, -math.max(math.sin(t * 6 - i * 0.7), 0) * 14)
				end
			elseif style == "Barras" then
				for i, p in ipairs(parts) do
					p.Position = UDim2.new(0.5, (i - 5) * 13, 1, 0)
					p.Size = UDim2.fromOffset(8, 6 + math.abs(math.sin(t * 4 + i * 0.55)) * 24)
				end
			end
		end
	end

	local title = text(168, 34, o.Title or "ObsidianUI", 28, Color3.new(1, 1, 1), Enum.Font.Ubuntu)
	local shine = new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, T.Accent),
		ColorSequenceKeypoint.new(0.35, T.AccentMid), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, T.Accent2) }), Parent = title })
	text(204, 18, o.Subtitle or "black liquid glass", 13, T.Sub, Enum.Font.Ubuntu)
	local track = new("Frame", { Size = UDim2.fromOffset(240, 6), Position = UDim2.new(0.5, -120, 0, 244), BackgroundColor3 = T.Card, Parent = center }, { corner(999) })
	local fill = new("Frame", { Size = UDim2.new(), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track }, { corner(999) })
	gradient(fill)
	local status = text(260, 18, "Cargando...", 12, T.Sub, Enum.Font.Ubuntu)

	local api = {}
	local done = Instance.new("BindableEvent")
	local target, shown, clock, finished, connection = 0, 0, 0, false, nil
	function api:SetProgress(v) target = math.clamp(v, 0, 1) end
	function api:SetStatus(v) status.Text = v end
	function api:Finish()
		if finished then return end
		finished, target = true, 1
		task.spawn(function()
			task.wait(0.45)
			TweenService:Create(zoom, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = fit * 1.2 }):Play()
			local items = back:GetDescendants()
			table.insert(items, back)
			for _, x in ipairs(items) do
				local goal = {}
				if x:IsA("GuiObject") then goal.BackgroundTransparency = 1 end
				if x:IsA("TextLabel") then goal.TextTransparency = 1 end
				if x:IsA("ImageLabel") then goal.ImageTransparency = 1 end
				if x:IsA("UIStroke") then goal.Transparency = 1 end
				if next(goal) then TweenService:Create(x, TweenInfo.new(0.45), goal):Play() end
			end
			task.wait(0.46)
			connection:Disconnect()
			gui:Destroy()
			api.Done = true
			done:Fire()
			if o.OnFinish then task.spawn(o.OnFinish) end
		end)
	end
	function api:Wait()
		if not api.Done then done.Event:Wait() end
	end

	connection = RunService.RenderStepped:Connect(function(dt)
		clock = clock + dt
		if not o.Manual and not finished then
			target = math.min(clock / duration, 1)
			local steps = o.Steps
			if steps and #steps > 0 then status.Text = steps[math.min(math.floor(target * #steps) + 1, #steps)] end
			if target >= 1 then api:Finish() end
		end
		shown = shown + (target - shown) * math.min(dt * 10, 1)
		fill.Size = UDim2.fromScale(shown, 1)
		shine.Offset = Vector2.new((clock * 0.8) % 2 - 1, 0)
		for i, g in ipairs(glows) do g.Rotation = (i * 180 + 45 + math.sin(clock * 0.6) * 30) % 360 end
		if animate then animate(clock, shown) end
	end)
	-- seguro: una carga manual nunca bloquea más de 30 s
	task.delay(o.Timeout or 30, function() api:Finish() end)
	TweenService:Create(zoom, TweenInfo.new(0.6, Enum.EasingStyle.Back), { Scale = fit }):Play()
	return api
end

-- ===== SISTEMA DE KEY (siempre dark glass minimalista, fuente Ubuntu) =====
function Library:KeyScreen(o)
	local T = Library.Themes.Obsidiana
	local gui = new("ScreenGui", { Name = "ObsidianUIKey", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 55,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	gui.ScreenInsets = Enum.ScreenInsets.None
	local back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Bg, BackgroundTransparency = 0.2, Active = true, Parent = gui })
	local card = new("Frame", { Size = UDim2.fromOffset(360, 270), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = T.Bg, BackgroundTransparency = 0.08, Parent = back }, { corner(30) })
	new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 1, Parent = card })
	local glowFrame = softGlow(card, T.Accent, 0.09)
	corner(30).Parent = glowFrame
	local vp = workspace.CurrentCamera.ViewportSize
	local fit = math.min(1.4, vp.X / 390, vp.Y / 300)
	local zoom = new("UIScale", { Scale = fit * 0.85, Parent = card })
	TweenService:Create(zoom, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Scale = fit }):Play()

	local function make(class, y, h, props)
		props.Position = props.Position or UDim2.fromOffset(28, y)
		props.Size = props.Size or UDim2.new(1, -56, 0, h)
		props.Font = Enum.Font.Ubuntu
		props.TextColor3 = props.TextColor3 or T.Text
		props.Parent = card
		return new(class, props)
	end
	make("TextLabel", 24, 28, { Text = o.Title or "ObsidianUI", TextSize = 24, BackgroundTransparency = 1 })
	make("TextLabel", 54, 18, { Text = o.Subtitle or "Introduce tu key para continuar", TextSize = 13, TextColor3 = T.Sub, BackgroundTransparency = 1 })
	local input = make("TextBox", 90, 44, { Text = "", PlaceholderText = "Key", PlaceholderColor3 = T.Sub, TextSize = 15,
		ClearTextOnFocus = false, BackgroundColor3 = T.Card, BackgroundTransparency = 0.2 })
	corner(16).Parent = input
	local verify = make("TextButton", 144, 44, { Text = "Verificar", TextSize = 16, TextColor3 = T.Bg, BackgroundColor3 = T.Accent })
	corner(16).Parent = verify
	local status = make("TextLabel", 196, 18, { Text = "", TextSize = 12, TextColor3 = T.Sub, BackgroundTransparency = 1 })
	if o.Link and o.Link ~= "" then
		local link = make("TextBox", 222, 28, { Text = o.Link, TextSize = 12, TextColor3 = T.Sub, TextEditable = false,
			ClearTextOnFocus = false, BackgroundTransparency = 1 })
		link.Focused:Connect(function()
			link.SelectionStart = 1
			link.CursorPosition = #link.Text + 1
		end)
		status.Text = "Consigue tu key aquí abajo"
	end

	local busy = false
	verify.Activated:Connect(function()
		if busy then return end
		busy = true
		status.Text = "Verificando..."
		local ran, valid = pcall(o.Verify, input.Text)
		if ran and valid == true then
			status.Text = "Acceso concedido"
			TweenService:Create(zoom, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 }):Play()
			task.wait(0.4)
			gui:Destroy()
			if o.OnSuccess then o.OnSuccess() end
			return
		end
		status.Text = ran and "Key incorrecta" or "No se pudo verificar"
		for _, x in ipairs({ 10, -8, 5, -3, 0 }) do
			local t = TweenService:Create(card, TweenInfo.new(0.05), { Position = UDim2.new(0.5, x, 0.5, 0) })
			t:Play()
			t.Completed:Wait()
		end
		task.wait(0.8)
		busy = false
	end)
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local player = Players.LocalPlayer
	local W = {
		Flags = {}, Tabs = {},
		Settings = {
			Theme = cfg.Theme or "Obsidiana", Transparency = 0.22, Radius = 32, Speed = 1,
			Scale = 1, Background = "Resplandor", Fullscreen = UIS.TouchEnabled, Border = "Flujo", BorderWidth = 1.6,
			Blur = true, HUD = not UIS.TouchEnabled, Sounds = true, LoadingScreen = cfg.Loading ~= false, Font = "Ubuntu", Glow = true, NotifyPosition = "Abajo derecha",
			GradientAngle = 0, BgAngle = 90, CardTransparency = 0.42, StrokeTransparency = 0.82, BlurSize = 20,
		},
	}
	local S = W.Settings
	local defaults = table.clone(S)
	local strokes, cards = {}, {}
	local limits = { Transparency = { 0, 0.6 }, Radius = { 8, 40 }, Speed = { 0.4, 2.5 }, Scale = { 0.6, 1.3 }, BorderWidth = { 0, 5 },
		GradientAngle = { 0, 360 }, BgAngle = { 0, 360 }, CardTransparency = { 0, 0.8 }, StrokeTransparency = { 0, 1 }, BlurSize = { 0, 30 } }
	local T = table.clone(Library.Themes[S.Theme] or Library.Themes.Obsidiana)
	local painted, grads, texts, corners, conns = {}, {}, {}, {}, {}

	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(conns, c)
		return c
	end
	local function tween(o, t, props, style, dir)
		local tw = TweenService:Create(o, TweenInfo.new(t / S.Speed, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end
	local function paint(o, prop, key)
		if not painted[o] then
			painted[o] = {}
			o.Destroying:Once(function() painted[o] = nil end)
		end
		painted[o][prop] = key
		o[prop] = T[key]
	end
	local function accentGradient(parent, rotation)
		local base = rotation or 0
		local g = new("UIGradient", { Color = accentSequence(T), Rotation = (base + S.GradientAngle) % 360, Parent = parent })
		grads[g] = base
		g.Destroying:Once(function() grads[g] = nil end)
		return g
	end
	local function repaint()
		for o, list in pairs(painted) do
			for prop, key in pairs(list) do tween(o, 0.35, { [prop] = T[key] }) end
		end
		local sequence = accentSequence(T)
		for g in pairs(grads) do g.Color = sequence end
		if W.Recolor then W.Recolor() end
	end
	local function round(o, offset)
		local c = corner(math.max(S.Radius + (offset or 0), 0))
		c.Parent = o
		corners[c] = offset or 0
		return c
	end
	local function label(props, key)
		props.BackgroundTransparency = 1
		props.Font = props.Font or Enum.Font[S.Font]
		props.TextSize = props.TextSize or 14
		props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
		props.TextTruncate = Enum.TextTruncate.AtEnd
		local l = new("TextLabel", props)
		paint(l, "TextColor3", key or "Text")
		table.insert(texts, l)
		return l
	end
	local function strokeAlpha(base)
		local v = S.StrokeTransparency
		if v <= 0.82 then return base * v / 0.82 end
		return base + (1 - base) * math.min((v - 0.82) / 0.18, 1)
	end
	local function glassStroke(o, alpha)
		local stroke = new("UIStroke", {
			Color = Color3.new(1, 1, 1), Transparency = strokeAlpha(alpha or 0.82), Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o,
		}, { new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.75), NumberSequenceKeypoint.new(1, 0.35) }) }) })
		strokes[stroke] = alpha or 0.82
		stroke.Destroying:Once(function() strokes[stroke] = nil end)
		return stroke
	end
	local function image(parent, id, size, pos, key)
		local i = new("ImageLabel", { BackgroundTransparency = 1, Image = iconId(id), Size = UDim2.fromOffset(size, size),
			Position = pos, AnchorPoint = Vector2.new(0.5, 0.5), ScaleType = Enum.ScaleType.Fit, Parent = parent })
		if key then paint(i, "ImageColor3", key) end
		return i
	end

	-- Arrastre único para ratón y táctil
	local active
	local function drag(handle, began, moved, ended)
		connect(handle.InputBegan, function(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
				active = { input = input, start = input.Position, moved = moved, ended = ended }
				if began then began(input.Position) end
			end
		end)
	end
	connect(UIS.InputChanged, function(i)
		if active and (i == active.input or (active.input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
			if active.moved then active.moved(i.Position, i.Position - active.start) end
		end
	end)
	connect(UIS.InputEnded, function(i)
		if active and (i == active.input or i.UserInputType == Enum.UserInputType.MouseButton1) then
			local a = active
			active = nil
			if a.ended then a.ended(i.Position - a.start) end
		end
	end)

	local gui = new("ScreenGui", { Name = "ObsidianUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 50, Parent = player:WaitForChild("PlayerGui") })
	-- Sonido y rebote en todos los botones
	W.ClickSound = "rbxasset://sounds/clickfast.wav"
	local function sound(id, speed)
		if not S.Sounds then return end
		local snd = new("Sound", { SoundId = id or W.ClickSound, Volume = 0.35, PlaybackSpeed = speed or 1 })
		game:GetService("SoundService"):PlayLocalSound(snd)
		task.delay(2, function() snd:Destroy() end)
	end
	connect(gui.DescendantAdded, function(b)
		if not b:IsA("TextButton") then return end
		b.Activated:Connect(function()
			sound()
			if not b.Parent then return end
			local target = b
			if b.BackgroundTransparency >= 1 then
				target = b.Parent:GetAttribute("Search") and b.Parent or nil
			end
			if not target or (target.Size.X.Scale == 1 and target.Size.Y.Scale == 1) then return end
			local k = target:FindFirstChild("Bounce") or new("UIScale", { Name = "Bounce", Parent = target })
			k.Scale = 0.95
			tween(k, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end)
	local blur = new("BlurEffect", { Name = "ObsidianaBlur", Size = 0, Parent = Lighting })

	local size = cfg.Size or Vector2.new(600, 400)
	local root = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(size.X, size.Y),
		Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = gui })
	local scale = new("UIScale", { Scale = 0.01, Parent = root })
	local function targetScale()
		local vp = workspace.CurrentCamera.ViewportSize
		return math.min(1, vp.X / (size.X + 30), vp.Y / (size.Y + 70)) * S.Scale
	end

	-- Fondo animado
	local fx = new("Frame", { ClipsDescendants = true, Size = UDim2.fromScale(1, 1), BackgroundTransparency = S.Transparency, Parent = root })
	fx.BackgroundColor3 = Color3.new(1, 1, 1)
	local bgGradient = new("UIGradient", { Color = ColorSequence.new(T.Bg, T.Bg2), Rotation = S.BgAngle, Parent = fx })
	local fxCorner = round(fx)
	local layer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = fx })
	local sheen = new("Frame", { Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1), Parent = fx }, {
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.93, 1) }) })
	round(sheen)

	local actors = {}
	local function buildBackground()
		layer:ClearAllChildren()
		table.clear(actors)
		local mode = S.Background
		if mode == "Ninguno" then return end
		local count = ({ Resplandor = 3, Particulas = 34, Lluvia = 30 })[mode] or 0
		for i = 1, count do
			local a = { phase = math.random() * 6.28, x = math.random(), y = math.random(), v = 0.4 + math.random(), mode = mode }
			local key = i % 2 == 0 and "Accent2" or "Accent"
			local f = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Parent = layer })
			if mode == "Resplandor" then
				f:Destroy()
				local glow, g = softGlow(layer, T[key], 0.1)
				paint(glow, "BackgroundColor3", key)
				round(glow)
				f, a.g, a.phase = glow, g, i * 2.1
			else
				f.BackgroundTransparency = mode == "Aurora" and 0.84 or 0.35
				paint(f, "BackgroundColor3", key)
				corner(999).Parent = f
				if mode == "Aurora" then
					f.Size = UDim2.new(1.4, 0, 0, 90)
					new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = f })
				elseif mode == "Lluvia" then
					f.Size = UDim2.fromOffset(2, math.random(10, 24))
				else
					local d = math.random(2, 5)
					f.Size = UDim2.fromOffset(d, d)
				end
			end
			a.f = f
			table.insert(actors, a)
		end
	end

	local main = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root })
	local edge = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root })
	round(edge)
	local stroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = S.BorderWidth, Parent = edge })
	local strokeGrad = new("UIGradient", { Parent = stroke })

	-- Pantalla completa (por defecto en celular)
	local windowScale = targetScale
	targetScale = function()
		if not S.Fullscreen then
			gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
			root.Size = UDim2.fromOffset(size.X, size.Y)
			main.Position, main.Size = UDim2.new(), UDim2.fromScale(1, 1)
			return windowScale()
		end
		gui.ScreenInsets = Enum.ScreenInsets.None
		gui.ClipToDeviceSafeArea = false
		local area = gui.AbsoluteSize
		local k = math.clamp(area.Y / 420, 0.7, 1.2) * S.Scale
		local top = game:GetService("GuiService"):GetGuiInset().Y / k
		root.Size = UDim2.fromOffset(area.X / k, area.Y / k)
		main.Position = UDim2.fromOffset(24, top)
		main.Size = UDim2.new(1, -48, 1, -top - 6)
		return k
	end

	-- Cabecera con logo
	local header = new("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true, Parent = main })
	local logo = new("Frame", { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(14, 11),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = header }, { corner(16) })
	accentGradient(logo, 45)
	if cfg.Logo then
		image(logo, cfg.Logo, 24, UDim2.fromScale(0.5, 0.5))
	else
		new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Ubuntu,
			TextSize = 17, TextColor3 = rgb(8, 8, 12), Text = string.sub(cfg.Title or "O", 1, 1), Parent = logo })
	end
	label({ Position = UDim2.fromOffset(56, 10), Size = UDim2.new(1, -300, 0, 18), Text = cfg.Title or "ObsidianUI", TextSize = 16, Parent = header })
	label({ Position = UDim2.fromOffset(56, 29), Size = UDim2.new(1, -300, 0, 14), Text = cfg.Subtitle or "liquid glass", TextSize = 12, Parent = header }, "Sub")

	local function chip(parent, w, pos)
		local b = new("TextButton", { Text = "", Size = UDim2.fromOffset(w, 30), Position = pos, BackgroundTransparency = 0.45, Parent = parent })
		paint(b, "BackgroundColor3", "Card")
		round(b, -10)
		glassStroke(b)
		return b
	end
	local searchBox = chip(header, 150, UDim2.new(1, -232, 0, 12))
	image(searchBox, "search", 14, UDim2.new(0, 15, 0.5, 0), "Sub")
	local search = new("TextBox", { Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1,
		PlaceholderText = "Buscar", Text = "", Font = Enum.Font.Ubuntu, TextSize = 13, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = searchBox })
	paint(search, "TextColor3", "Text")
	paint(search, "PlaceholderColor3", "Sub")
	local minimize = chip(header, 30, UDim2.new(1, -74, 0, 12))
	image(minimize, "minus", 16, UDim2.fromScale(0.5, 0.5), "Text")
	local close = chip(header, 30, UDim2.new(1, -40, 0, 12))
	image(close, "x", 16, UDim2.fromScale(0.5, 0.5), "Text")

	-- Categorías ARRIBA
	local bar = new("ScrollingFrame", { Position = UDim2.fromOffset(12, 56), Size = UDim2.new(1, -24, 0, 42),
		BackgroundTransparency = 0.55, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X, Parent = main })
	paint(bar, "BackgroundColor3", "Card")
	round(bar, -6)
	glassStroke(bar)
	local holder = new("Frame", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = bar })
	local pill = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.05,
		Size = UDim2.fromOffset(0, 32), Position = UDim2.fromOffset(5, 5), Parent = holder })
	round(pill, -10)
	accentGradient(pill)
	local row = new("Frame", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 2, Parent = holder }, {
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center }),
		new("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }) })
	local pages = new("Frame", { Position = UDim2.fromOffset(12, 106), Size = UDim2.new(1, -24, 1, -116),
		BackgroundTransparency = 1, ClipsDescendants = true, Parent = main })

	local current
	local function movePill(instant)
		if not current then return end
		local b = current.Chip
		local x = (b.AbsolutePosition.X - holder.AbsolutePosition.X) / math.max(scale.Scale, 0.01)
		local w = b.AbsoluteSize.X / math.max(scale.Scale, 0.01)
		local goal = { Position = UDim2.fromOffset(x, 5), Size = UDim2.fromOffset(w, 32) }
		if instant then pill.Position, pill.Size = goal.Position, goal.Size
		else tween(pill, 0.45, goal, Enum.EasingStyle.Back) end
	end
	local function filter()
		if not current then return end
		local q = string.lower(search.Text)
		for _, c in ipairs(current.Page:GetChildren()) do
			if c:IsA("GuiObject") then
				c.Visible = q == "" or string.find(c:GetAttribute("Search") or "", q, 1, true) ~= nil
			end
		end
	end
	connect(search:GetPropertyChangedSignal("Text"), filter)
	connect(row:GetPropertyChangedSignal("AbsoluteSize"), function() movePill(true) end)
	local function select(tab)
		if current == tab then return end
		if current then
			current.Page.Visible = false
			paint(current.Label, "TextColor3", "Sub")
			if current.Icon then paint(current.Icon, "ImageColor3", "Sub") end
		end
		current = tab
		paint(tab.Label, "TextColor3", "Bg")
		if tab.Icon then paint(tab.Icon, "ImageColor3", "Bg") end
		tab.Page.Position = UDim2.fromOffset(0, 18)
		tab.Page.Visible = true
		tween(tab.Page, 0.4, { Position = UDim2.new() })
		movePill()
		filter()
	end

	-- Mostrar / ocultar y botón flotante
	local open = true
	-- Cápsula minimizada con rayita para moverla
	local opener = new("Frame", { Size = UDim2.fromOffset(170, 66), Position = UDim2.new(0.5, 0, 0, game:GetService("GuiService"):GetGuiInset().Y + 8),
		AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Visible = false, Parent = gui })
	local openerScale = new("UIScale", { Parent = opener })
	local capsule = new("TextButton", { Text = "", Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 0.12, Parent = opener }, { corner(21) })
	paint(capsule, "BackgroundColor3", "Bg")
	local capsuleStroke = new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = capsule })
	accentGradient(capsuleStroke)
	local badgeLogo = new("Frame", { Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1), Parent = capsule }, { corner(15) })
	accentGradient(badgeLogo, 45)
	image(badgeLogo, cfg.Logo or "sparkles", 18, UDim2.fromScale(0.5, 0.5))
	label({ Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -56, 1, 0), Text = cfg.Title or "ObsidianUI", TextSize = 14, Parent = capsule })

	-- Zona táctil amplia; la rayita visible es pequeña
	local handle = new("TextButton", { Text = "", Size = UDim2.fromOffset(110, 22), Position = UDim2.new(0.5, -55, 0, 44),
		BackgroundTransparency = 1, Parent = opener })
	local line = new("Frame", { Size = UDim2.fromOffset(56, 5), Position = UDim2.fromScale(0.5, 0.4), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0.5, Parent = handle }, { corner(999) })
	paint(line, "BackgroundColor3", "Text")
	connect(capsule.Activated, function() W:SetOpen(true) end)
	function W:SetOpen(state)
		if state and W.Locked then return end
		if W.CloseFan then W:CloseFan() end
		open = state
		if state then
			root.Visible, opener.Visible = true, false
			tween(scale, 0.5, { Scale = targetScale() }, Enum.EasingStyle.Back).Completed:Once(function() movePill(true) end)
		else
			local t = tween(scale, 0.25, { Scale = 0.01 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			t.Completed:Once(function()
				if not open then
					root.Visible, opener.Visible = false, true
					gui.ScreenInsets = Enum.ScreenInsets.None
					gui.ClipToDeviceSafeArea = false
					openerScale.Scale = 0.3
					if W.Poke then W.Poke(false) end
					tween(openerScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
				end
			end)
		end
		tween(blur, 0.3, { Size = (state and S.Blur) and S.BlurSize or 0 })
	end
	function W:Destroy()
		for _, c in ipairs(conns) do c:Disconnect() end
		blur:Destroy()
		gui:Destroy()
	end
	local rootStart, openerStart
	drag(header, function() rootStart = root.Position end, function(_, d)
		if S.Fullscreen then return end
		root.Position = UDim2.new(rootStart.X.Scale, rootStart.X.Offset + d.X, rootStart.Y.Scale, rootStart.Y.Offset + d.Y)
	end)
	drag(handle, function()
		if W.Poke then W.Poke(true) end
		openerStart = opener.Position
		tween(line, 0.2, { Size = UDim2.fromOffset(76, 6), BackgroundTransparency = 0.15 })
		tween(openerScale, 0.2, { Scale = 1.06 })
	end, function(_, d)
		local vp = gui.AbsoluteSize
		local x = math.clamp(openerStart.X.Offset + d.X, 135 - vp.X / 2, vp.X / 2 - 85)
		local y = math.clamp(openerStart.Y.Offset + d.Y, 0, vp.Y - 70)
		opener.Position = UDim2.new(0.5, x, 0, y)
	end, function()
		tween(line, 0.25, { Size = UDim2.fromOffset(56, 5), BackgroundTransparency = 0.5 })
		tween(openerScale, 0.25, { Scale = 1 })
		if W.Poke then W.Poke(false) end
	end)
	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if open then scale.Scale = targetScale() end
	end)
	connect(minimize.Activated, function() W:SetOpen(false) end)
	connect(UIS.InputBegan, function(i, busy)
		if not busy and i.KeyCode == (cfg.ToggleKey or Enum.KeyCode.RightControl) then W:SetOpen(not open) end
	end)

	-- Notificaciones
	local toasts = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 290, 1, -24), Parent = gui }, {
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local function placeToasts()
		local p = S.NotifyPosition
		local top, left, mid = p:find("Arriba"), p:find("izquierda"), p:find("centro")
		local x, y = mid and 0.5 or (left and 0 or 1), top and 0 or 1
		toasts.AnchorPoint = Vector2.new(x, y)
		toasts.Position = UDim2.new(x, mid and 0 or (left and 12 or -12), y, top and 12 or -12)
		toasts.UIListLayout.VerticalAlignment = top and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	end
	placeToasts()
	local order = 0
	function W:Notify(n)
		order = order + 1
		local kinds = { info = "info", ok = "circle-check", aviso = "triangle-alert", error = "circle-x" }
		local duration = n.Duration or 4
		local slot = new("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, LayoutOrder = order, Parent = toasts })
		local card = new("TextButton", { Text = "", Size = UDim2.new(1, 0, 0, 68), Position = UDim2.fromScale(1.3, 0),
			BackgroundTransparency = 0.1, ClipsDescendants = true, Parent = slot })
		paint(card, "BackgroundColor3", "Bg")
		round(card, -8)
		glassStroke(card, 0.55)
		image(card, n.Icon or kinds[n.Type or "info"] or "bell", 22, UDim2.fromOffset(26, 30), "Accent")
		label({ Position = UDim2.fromOffset(48, 12), Size = UDim2.new(1, -58, 0, 18), Text = n.Title or "Aviso", Parent = card })
		label({ Position = UDim2.fromOffset(48, 32), Size = UDim2.new(1, -58, 0, 28), Text = n.Content or "", TextSize = 12,
			TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = card }, "Sub")
		local progress = new("Frame", { Position = UDim2.new(0, 10, 1, -4), Size = UDim2.new(1, -20, 0, 2),
			BackgroundColor3 = Color3.new(1, 1, 1), Parent = card })
		accentGradient(progress)
		tween(slot, 0.3, { Size = UDim2.new(1, 0, 0, 68) })
		tween(card, 0.5, { Position = UDim2.new() }, Enum.EasingStyle.Back)
		TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, 2) }):Play()
		local gone = false
		local function dismiss()
			if gone or not slot.Parent then return end
			gone = true
			tween(card, 0.3, { Position = UDim2.fromScale(1.3, 0) })
			task.delay(0.2 / S.Speed, function()
				tween(slot, 0.25, { Size = UDim2.new(1, 0, 0, 0) }).Completed:Once(function() slot:Destroy() end)
			end)
		end
		card.Activated:Connect(dismiss)
		task.delay(duration, dismiss)
	end

	-- Diálogo de confirmación
	function W:Dialog(d)
		local shade = new("TextButton", { Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 1, ZIndex = 10, Parent = main })
		round(shade)
		local box = new("Frame", { Size = UDim2.fromOffset(300, 140), Position = UDim2.fromScale(0.5, 0.58),
			AnchorPoint = Vector2.new(0.5, 0.5), Parent = shade })
		paint(box, "BackgroundColor3", "Card")
		round(box, -4)
		glassStroke(box, 0.5)
		label({ Position = UDim2.fromOffset(18, 16), Size = UDim2.new(1, -36, 0, 20), Text = d.Title or "Confirmar", TextSize = 16, Parent = box })
		label({ Position = UDim2.fromOffset(18, 42), Size = UDim2.new(1, -36, 0, 42), Text = d.Content or "", TextWrapped = true, TextSize = 13, Parent = box }, "Sub")
		local function button(text, x, fn)
			local b = chip(box, 126, UDim2.fromOffset(x, 94))
			label({ Size = UDim2.fromScale(1, 1), Text = text, TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
			b.Activated:Connect(function()
				shade:Destroy()
				if fn then task.spawn(fn) end
			end)
		end
		button(d.Cancel or "Cancelar", 18, d.OnCancel)
		button(d.Confirm or "Aceptar", 156, d.OnConfirm)
		tween(shade, 0.25, { BackgroundTransparency = 0.45 })
		tween(box, 0.4, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
	end
	connect(close.Activated, function()
		W:Dialog({ Title = "¿Cerrar la interfaz?", Content = "Se quitará hasta que vuelvas a cargarla.",
			Confirm = "Cerrar", OnConfirm = function() W:Destroy() end })
	end)

	-- Pestañas y elementos
	function W:Tab(t)
		local tab = {}
		tab.Chip = new("TextButton", { Text = "", Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1, ZIndex = 2, LayoutOrder = #W.Tabs + 1, Parent = row }, {
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
				VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder }),
			new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })
		if t.Icon then tab.Icon = image(tab.Chip, t.Icon, 15, UDim2.new(), "Sub") end
		tab.Label = label({ Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, Text = t.Title,
			Font = Enum.Font.Ubuntu, TextSize = 13, LayoutOrder = 2, Parent = tab.Chip }, "Sub")
		tab.Label.TextTruncate = Enum.TextTruncate.None
		if t.Badge then
			local badge = new("TextLabel", { Text = t.Badge, Font = Enum.Font.Ubuntu, TextSize = 9, Size = UDim2.fromOffset(0, 14),
				AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3, TextColor3 = Color3.new(1, 1, 1), Parent = tab.Chip }, {
				corner(7), new("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }) })
			paint(badge, "BackgroundColor3", "Accent2")
			paint(badge, "TextColor3", "Bg")
		end
		local page = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
			ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, Parent = pages }, {
			new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6) }) })
		paint(page, "ScrollBarImageColor3", "Accent")
		tab.Page, tab.Name = page, t.Title
		table.insert(W.Tabs, tab)
		connect(tab.Chip.Activated, function() select(tab) end)

		local count = 0
		local function card(c, height)
			count = count + 1
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = S.CardTransparency,
				ClipsDescendants = true, LayoutOrder = count, Parent = page })
			paint(f, "BackgroundColor3", "Card")
			cards[f] = true
			round(f, -8)
			glassStroke(f)
			f:SetAttribute("Search", string.lower((c.Title or "") .. " " .. (c.Desc or "")))
			f:SetAttribute("Title", c.Title or "")
			label({ Position = UDim2.fromOffset(14, c.Desc and 9 or 15), Size = UDim2.new(1, -200, 0, 18), Text = c.Title or "", Parent = f })
			if c.Desc then
				label({ Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -200, 0, 14), Text = c.Desc, TextSize = 12, Parent = f }, "Sub")
			end
			local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height), Parent = f })
			hit.MouseEnter:Connect(function() tween(f, 0.2, { BackgroundTransparency = math.max(S.CardTransparency - 0.17, 0) }) end)
			hit.MouseLeave:Connect(function() tween(f, 0.3, { BackgroundTransparency = S.CardTransparency }) end)
			return f, hit
		end
		local function element(c, value, apply)
			local api = {}
			function api:Get() return value end
			function api:Set(v, silent)
				value = v
				apply(v)
				if not silent and c.Callback then task.spawn(c.Callback, v) end
			end
			if c.Flag then W.Flags[c.Flag] = api end
			apply(value)
			return api
		end

		function tab:Profile()
			local f = card({ Title = "" }, 70)
			local pic = new("ImageLabel", { Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 0.5,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150", Parent = f }, { corner(999) })
			paint(pic, "BackgroundColor3", "Bg")
			local ring = new("UIStroke", { Thickness = 2, Parent = pic })
			paint(ring, "Color", "Accent")
			label({ Position = UDim2.fromOffset(70, 16), Size = UDim2.new(1, -84, 0, 20), Text = player.DisplayName, TextSize = 16, Parent = f })
			label({ Position = UDim2.fromOffset(70, 38), Size = UDim2.new(1, -84, 0, 16), Text = "@" .. player.Name, TextSize = 12, Parent = f }, "Sub")
			f:SetAttribute("Search", "perfil " .. string.lower(player.Name))
		end
		function tab:Segmented(c)
			local f = card({ Title = c.Title }, 82)
			local values = c.Values
			local base = new("Frame", { Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 32), Parent = f }, { corner(16) })
			paint(base, "BackgroundColor3", "Bg")
			local slide = new("Frame", { Size = UDim2.new(1 / #values, -6, 1, -6), BackgroundColor3 = Color3.new(1, 1, 1), Parent = base }, { corner(14) })
			accentGradient(slide)
			local names, api = {}, nil
			for i, v in ipairs(values) do
				local b = new("TextButton", { Text = v, Font = Enum.Font.Ubuntu, TextSize = 13, BackgroundTransparency = 1, ZIndex = 2,
					Size = UDim2.fromScale(1 / #values, 1), Position = UDim2.fromScale((i - 1) / #values, 0), Parent = base })
				names[v] = b
				b.Activated:Connect(function() api:Set(v) end)
			end
			api = element(c, c.Value or values[1], function(v)
				local i = table.find(values, v) or 1
				for name, b in pairs(names) do paint(b, "TextColor3", name == v and "Bg" or "Sub") end
				tween(slide, 0.4, { Position = UDim2.new((i - 1) / #values, 3, 0, 3) }, Enum.EasingStyle.Back)
			end)
			return api
		end
		function tab:Progress(c)
			local f = card({ Title = c.Title }, 62)
			local out = label({ Position = UDim2.new(1, -94, 0, 12), Size = UDim2.fromOffset(80, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
			local track = new("Frame", { Position = UDim2.fromOffset(14, 42), Size = UDim2.new(1, -28, 0, 8), Parent = f }, { corner(999) })
			paint(track, "BackgroundColor3", "Bg")
			local fill = new("Frame", { Size = UDim2.new(), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track }, { corner(999) })
			accentGradient(fill)
			return element(c, c.Value or 0, function(v)
				local a = math.clamp(v / 100, 0, 1)
				out.Text = math.floor(a * 100 + 0.5) .. "%"
				tween(fill, 0.6, { Size = UDim2.fromScale(a, 1) })
			end)
		end
		function tab:Graph(c)
			local f = card({ Title = c.Title }, 110)
			local out = label({ Position = UDim2.new(1, -94, 0, 12), Size = UDim2.fromOffset(80, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
			local area = new("Frame", { Position = UDim2.fromOffset(12, 40), Size = UDim2.new(1, -24, 0, 60), BackgroundTransparency = 1, Parent = f })
			local bars, data = {}, {}
			for i = 1, 30 do
				data[i] = 0
				bars[i] = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale((i - 1) / 30, 1),
					Size = UDim2.new(1 / 30, -3, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), Parent = area }, { corner(3) })
				accentGradient(bars[i], 90)
			end
			return { Push = function(_, v)
				table.remove(data, 1)
				table.insert(data, v)
				local top = math.max(c.Max or 1, table.unpack(data))
				for i, bar in ipairs(bars) do tween(bar, 0.25, { Size = UDim2.new(1 / 30, -3, math.clamp(data[i] / top, 0, 1), 2) }) end
				out.Text = tostring(v)
			end }
		end
		function tab:Stepper(c)
			local f = card(c, 50)
			local min, max, step = c.Min or 0, c.Max or 100, c.Step or 1
			local out = label({ Position = UDim2.new(1, -90, 0, 16), Size = UDim2.fromOffset(46, 18), TextXAlignment = Enum.TextXAlignment.Center, Parent = f }, "Accent")
			local api = element(c, c.Value or min, function(v) out.Text = tostring(v) end)
			for _, item in ipairs({ { "-", -124, -1 }, { "+", -42, 1 } }) do
				local b = new("TextButton", { Text = item[1], Font = Enum.Font.Ubuntu, TextSize = 18, Size = UDim2.fromOffset(30, 30),
					Position = UDim2.new(1, item[2], 0, 10), BackgroundTransparency = 0.3, Parent = f }, { corner(15) })
				paint(b, "BackgroundColor3", "Bg")
				paint(b, "TextColor3", "Text")
				b.Activated:Connect(function() api:Set(math.clamp(api:Get() + item[3] * step, min, max)) end)
			end
			return api
		end
		function tab:AsyncButton(c)
			local f, hit = card(c, 50)
			local icon = image(f, "sparkles", 18, UDim2.new(1, -24, 0.5, 0), "Accent")
			local busy = false
			hit.Activated:Connect(function()
				if busy then return end
				busy = true
				local spin = TweenService:Create(icon, TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
				spin:Play()
				local ok = pcall(c.Callback or function() end)
				spin:Cancel()
				icon.Rotation = 0
				busy = false
				W:Notify({ Title = ok and "Completado" or "Falló", Content = c.Title, Type = ok and "ok" or "error" })
			end)
		end
		-- Solo aparece si pones un Link
		function tab:Discord(c)
			if not c or not c.Link or c.Link == "" then return end
			local f = card({ Title = "" }, 100)
			local pic = new("Frame", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(12, 10), BackgroundTransparency = 0.4, Parent = f }, { corner(14) })
			paint(pic, "BackgroundColor3", "Bg")
			image(pic, c.Logo or "user", c.Logo and 40 or 22, UDim2.fromScale(0.5, 0.5))
			label({ Position = UDim2.fromOffset(68, 14), Size = UDim2.new(1, -80, 0, 18), Text = c.Name or "Discord", TextSize = 16, Parent = f })
			label({ Position = UDim2.fromOffset(68, 34), Size = UDim2.new(1, -80, 0, 14), Text = "Comunidad de Discord", TextSize = 12, Parent = f }, "Sub")
			local link = new("TextBox", { Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -144, 0, 28), BackgroundTransparency = 0.3,
				Text = c.Link, TextEditable = false, ClearTextOnFocus = false, Font = Enum.Font.Ubuntu, TextSize = 13, ClipsDescendants = true, Parent = f }, { corner(14) })
			paint(link, "BackgroundColor3", "Bg")
			paint(link, "TextColor3", "Text")
			local copy = new("TextButton", { Text = "Copiar link", Font = Enum.Font.Ubuntu, TextSize = 13, Size = UDim2.fromOffset(114, 28),
				Position = UDim2.new(1, -126, 0, 62), Parent = f }, { corner(14) })
			paint(copy, "BackgroundColor3", "Accent")
			paint(copy, "TextColor3", "Bg")
			copy.Activated:Connect(function()
				-- Roblox no deja copiar solo: se selecciona el link para copiarlo a mano
				link:CaptureFocus()
				link.SelectionStart = 1
				link.CursorPosition = #link.Text + 1
				W:Notify({ Title = "Link seleccionado", Content = "Cópialo desde el cuadro de texto." })
			end)
			f:SetAttribute("Search", "discord " .. string.lower(c.Name or ""))
			f:SetAttribute("Title", "Discord")
		end
		function tab:Section(text)
			count = count + 1
			local l = label({ Size = UDim2.new(1, 0, 0, 22), Text = text, Font = Enum.Font.Ubuntu, LayoutOrder = count, Parent = page }, "Accent")
			l:SetAttribute("Search", string.lower(text))
		end
		function tab:Paragraph(c)
			local f = card({ Title = c.Title }, 80)
			label({ Position = UDim2.fromOffset(14, 36), Size = UDim2.new(1, -28, 0, 38), Text = c.Content or "",
				TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = f }, "Sub")
			f:SetAttribute("Search", string.lower((c.Title or "") .. " " .. (c.Content or "")))
		end
		function tab:Button(c)
			local f, hit = card(c, 50)
			image(f, c.Icon or "zap", 18, UDim2.new(1, -24, 0.5, 0), "Accent")
			hit.Activated:Connect(function()
				local m = UIS:GetMouseLocation()
				local s = math.max(scale.Scale, 0.01)
				local ripple = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(), BackgroundTransparency = 0.6,
					Position = UDim2.fromOffset((m.X - f.AbsolutePosition.X) / s, 25), Parent = f }, { corner(999) })
				paint(ripple, "BackgroundColor3", "Accent")
				tween(ripple, 0.6, { Size = UDim2.fromOffset(420, 420), BackgroundTransparency = 1 }).Completed:Once(function() ripple:Destroy() end)
				if c.Callback then task.spawn(c.Callback) end
			end)
		end
		function tab:Toggle(c)
			local f, hit = card(c, 50)
			local track = new("Frame", { Size = UDim2.fromOffset(46, 26), Position = UDim2.new(1, -58, 0, 12), Parent = f }, { corner(999) })
			local knob = new("Frame", { Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track }, { corner(999) })
			local api = element(c, c.Value or false, function(v)
				paint(track, "BackgroundColor3", v and "Accent" or "Bg")
				paint(knob, "BackgroundColor3", v and "Bg" or "Text")
				tween(knob, 0.35, { Position = UDim2.fromOffset(v and 23 or 3, 3) }, Enum.EasingStyle.Back)
			end)
			hit.Activated:Connect(function() api:Set(not api:Get()) end)
			return api
		end
		function tab:Slider(c)
			local min, max, step = c.Min or 0, c.Max or 100, c.Step or 1
			local f = card(c, 66)
			local out = label({ Position = UDim2.new(1, -94, 0, 12), Size = UDim2.fromOffset(80, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
			local area = new("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 14, 1, -24), Size = UDim2.new(1, -28, 0, 22), Parent = f })
			local track = new("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), Parent = area }, { corner(999) })
			paint(track, "BackgroundColor3", "Bg")
			local fill = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Parent = track }, { corner(999) })
			accentGradient(fill)
			local knob = new("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(1, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), Parent = fill }, { corner(999) })
			local api = element(c, c.Value or min, function(v)
				out.Text = tostring(math.floor(v * 100 + 0.5) / 100) .. (c.Suffix or "")
				tween(fill, 0.12, { Size = UDim2.fromScale(math.clamp((v - min) / (max - min), 0, 1), 1) })
			end)
			local function update(pos)
				local a = math.clamp((pos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				local v = math.clamp(min + math.floor(a * (max - min) / step + 0.5) * step, min, max)
				if v ~= api:Get() then api:Set(v) end
			end
			drag(area, function(p)
				page.ScrollingEnabled = false
				tween(knob, 0.2, { Size = UDim2.fromOffset(20, 20) })
				update(p)
			end, update, function()
				page.ScrollingEnabled = true
				tween(knob, 0.2, { Size = UDim2.fromOffset(14, 14) })
			end)
			return api
		end
		function tab:Input(c)
			local f = card(c, 50)
			local box = new("TextBox", { Size = UDim2.fromOffset(170, 30), Position = UDim2.new(1, -182, 0, 10), BackgroundTransparency = 0.3,
				Font = Enum.Font.Ubuntu, TextSize = 13, PlaceholderText = c.Placeholder or "Escribe...", Text = "",
				ClearTextOnFocus = false, ClipsDescendants = true, Parent = f })
			round(box, -12)
			paint(box, "BackgroundColor3", "Bg")
			paint(box, "TextColor3", "Text")
			paint(box, "PlaceholderColor3", "Sub")
			local api = element(c, c.Value or "", function(v) box.Text = v end)
			box.FocusLost:Connect(function() api:Set(box.Text) end)
			return api
		end
		function tab:Keybind(c)
			local f, hit = card(c, 50)
			local key = label({ Position = UDim2.new(1, -134, 0, 16), Size = UDim2.fromOffset(120, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
			local waiting = false
			local api = element({ Flag = c.Flag }, c.Value or Enum.KeyCode.F, function(v) key.Text = v.Name end)
			hit.Activated:Connect(function() waiting, key.Text = true, "Pulsa una tecla" end)
			connect(UIS.InputBegan, function(i, busy)
				if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
				if waiting then
					waiting = false
					api:Set(i.KeyCode)
				elseif not busy and i.KeyCode == api:Get() and c.Callback then
					task.spawn(c.Callback, i.KeyCode)
				end
			end)
			return api
		end
		function tab:Dropdown(c)
			local f, hit = card(c, 50)
			local shown = label({ Position = UDim2.new(1, -194, 0, 16), Size = UDim2.fromOffset(150, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = f }, "Accent")
			local arrow = image(f, "chevron-down", 16, UDim2.new(1, -24, 0, 25), "Sub")
			local values = c.Values or {}
			local list = new("ScrollingFrame", { Position = UDim2.fromOffset(10, 52), Size = UDim2.new(1, -20, 0, math.min(#values * 34, 170)),
				BackgroundTransparency = 1, ScrollBarThickness = 2, CanvasSize = UDim2.fromOffset(0, #values * 34), Parent = f }, {
				new("UIListLayout", { Padding = UDim.new(0, 4) }) })
			local options, isOpen = {}, false
			local default = c.Value
			if c.Multi then default = default or {} else default = default or values[1] or "" end
			local function has(v, value)
				if c.Multi then return table.find(value, v) ~= nil end
				return v == value
			end
			local api = element(c, default, function(value)
				shown.Text = c.Multi and table.concat(value, ", ") or tostring(value)
				for name, b in pairs(options) do tween(b, 0.2, { BackgroundTransparency = has(name, value) and 0.1 or 0.7 }) end
			end)
			local function toggle()
				isOpen = not isOpen
				tween(f, 0.35, { Size = UDim2.new(1, 0, 0, isOpen and 60 + list.Size.Y.Offset or 50) })
				tween(arrow, 0.35, { Rotation = isOpen and 180 or 0 })
			end
			for _, v in ipairs(values) do
				local b = new("TextButton", { Text = "", Size = UDim2.new(1, -6, 0, 30), BackgroundTransparency = 0.7, Parent = list }, { corner(14) })
				paint(b, "BackgroundColor3", "Bg")
				label({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = v, TextSize = 13, Parent = b })
				local mark = new("UIStroke", { Thickness = 1, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b })
				paint(mark, "Color", "Accent")
				options[v] = b
				b.Activated:Connect(function()
					if c.Multi then
						local copy = table.clone(api:Get())
						local i = table.find(copy, v)
						if i then table.remove(copy, i) else table.insert(copy, v) end
						api:Set(copy)
					else
						api:Set(v)
						toggle()
					end
				end)
			end
			api:Set(api:Get(), true)
			hit.Activated:Connect(toggle)
			return api
		end
		function tab:Colorpicker(c)
			local f, hit = card(c, 50)
			local swatch = new("Frame", { Size = UDim2.fromOffset(44, 26), Position = UDim2.new(1, -56, 0, 12), Parent = f }, { corner(14) })
			glassStroke(swatch, 0.4)
			local function pad(props)
				props.Text = ""
				props.Parent = f
				return new("TextButton", props, { corner(14) })
			end
			local square = pad({ Position = UDim2.fromOffset(14, 56), Size = UDim2.new(1, -28, 0, 100) })
			local white = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = square }, {
				corner(14), new("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
			new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), Parent = square }, {
				corner(14), new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
			local dot = new("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1, ZIndex = 3, Parent = square }, { corner(999), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
			local hueBar = pad({ Position = UDim2.fromOffset(14, 166), Size = UDim2.new(1, -28, 0, 18), BackgroundColor3 = Color3.new(1, 1, 1) })
			local keys = {}
			for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
			new("UIGradient", { Color = ColorSequence.new(keys), Parent = hueBar })
			local mark = new("Frame", { Size = UDim2.new(0, 4, 1, 4), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), Parent = hueBar }, { corner(4) })
			local hex = new("TextBox", { Position = UDim2.fromOffset(14, 192), Size = UDim2.new(1, -28, 0, 28), BackgroundTransparency = 0.3,
				Font = Enum.Font.Code, TextSize = 14, ClearTextOnFocus = false, Parent = f }, { corner(14) })
			paint(hex, "BackgroundColor3", "Bg")
			paint(hex, "TextColor3", "Text")
			local h, s, v = (c.Value or T.Accent):ToHSV()
			local internal, isOpen = false, false
			local api = element(c, c.Value or T.Accent, function(col)
				if not internal then h, s, v = col:ToHSV() end
				swatch.BackgroundColor3 = col
				square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				dot.Position = UDim2.fromScale(s, 1 - v)
				mark.Position = UDim2.fromScale(h, 0.5)
				hex.Text = "#" .. col:ToHex()
			end)
			local function commit()
				internal = true
				api:Set(Color3.fromHSV(h, s, v))
				internal = false
			end
			local function area(obj, fn)
				local function update(p)
					fn(math.clamp((p.X - obj.AbsolutePosition.X) / obj.AbsoluteSize.X, 0, 1),
						math.clamp((p.Y - obj.AbsolutePosition.Y) / obj.AbsoluteSize.Y, 0, 1))
					commit()
				end
				drag(obj, function(p) page.ScrollingEnabled = false update(p) end, update, function() page.ScrollingEnabled = true end)
			end
			area(square, function(x, y) s, v = x, 1 - y end)
			area(hueBar, function(x) h = x end)
			hex.FocusLost:Connect(function()
				local ok, col = pcall(Color3.fromHex, hex.Text)
				if ok then api:Set(col) else hex.Text = "#" .. api:Get():ToHex() end
			end)
			hit.Activated:Connect(function()
				isOpen = not isOpen
				tween(f, 0.4, { Size = UDim2.new(1, 0, 0, isOpen and 230 or 50) })
			end)
			return api
		end

		if #W.Tabs == 1 then
			select(tab)
			task.defer(movePill, true)
		end
		return tab
	end

	-- Personalización
	function W:SetTheme(name)
		local t = Library.Themes[name]
		if not t then return end
		S.Theme = name
		T = table.clone(t)
		repaint()
	end
	function W:SetColor(key, color)
		T[key] = color
		repaint()
	end
	function W:Set(key, value)
		S[key] = value
		if key == "Transparency" then fx.BackgroundTransparency = value
		elseif key == "Radius" then
			for c, off in pairs(corners) do c.CornerRadius = UDim.new(0, math.max(value + off, 0)) end
		elseif key == "Scale" and open then tween(scale, 0.3, { Scale = targetScale() })
		elseif key == "Background" then buildBackground()
		elseif key == "BorderWidth" then stroke.Thickness = value
		elseif key == "Blur" then tween(blur, 0.3, { Size = (value and open) and S.BlurSize or 0 })
		elseif key == "BlurSize" then tween(blur, 0.2, { Size = (S.Blur and open) and value or 0 })
		elseif key == "GradientAngle" then
			for g, base in pairs(grads) do g.Rotation = (base + value) % 360 end
		elseif key == "BgAngle" then bgGradient.Rotation = value
		elseif key == "CardTransparency" then
			for f in pairs(cards) do
				if f.Parent then f.BackgroundTransparency = value end
			end
		elseif key == "StrokeTransparency" then
			for stroke, base in pairs(strokes) do stroke.Transparency = strokeAlpha(base) end
		elseif key == "Font" then
			for _, l in ipairs(texts) do l.Font = Enum.Font[value] end
		elseif key == "NotifyPosition" then placeToasts()
		elseif key == "HUD" then W:ShowHUD(value)
		elseif key == "Glow" then W.GlowFrame.Visible = value
		elseif key == "Fullscreen" then
			root.Position = UDim2.fromScale(0.5, 0.5)
			if open then scale.Scale = targetScale() end
		end
	end
	function W:ExportConfig()
		local data = { version = 3, settings = S, colors = {}, flags = {} }
		for k, v in pairs(T) do data.colors[k] = v:ToHex() end
		for k, api in pairs(W.Flags) do
			local v = api:Get()
			if typeof(v) == "Color3" then v = { hex = v:ToHex() }
			elseif typeof(v) == "EnumItem" then v = { key = v.Name } end
			data.flags[k] = v
		end
		return Http:JSONEncode(data)
	end
	function W:ImportConfig(json)
		local ok, data = pcall(Http.JSONDecode, Http, json)
		if not ok or type(data) ~= "table" then return false end
		if type(data.flags) == "table" then
			for k, v in pairs(data.flags) do
				pcall(function()
					if type(v) == "table" and v.hex then v = Color3.fromHex(v.hex)
					elseif type(v) == "table" and v.key then v = Enum.KeyCode[v.key] end
					if W.Flags[k] then W.Flags[k]:Set(v) end
				end)
			end
		end
		if data.version ~= 3 then return true end
		if type(data.settings) == "table" then
			for k, v in pairs(data.settings) do
				-- solo ajustes conocidos, del tipo correcto y dentro de rango
				if defaults[k] ~= nil and type(v) == type(defaults[k]) then
					local limit = limits[k]
					if limit then v = math.clamp(v, limit[1], limit[2]) end
					if k ~= "Font" or pcall(function() return Enum.Font[v] end) then pcall(W.Set, W, k, v) end
				end
			end
		end
		if type(data.colors) == "table" then
			for k, v in pairs(data.colors) do
				if T[k] then pcall(function() T[k] = Color3.fromHex(v) end) end
			end
			if not data.colors.AccentMid then T.AccentMid = T.Accent:Lerp(T.Accent2, 0.5) end
			if not data.colors.Bg2 then T.Bg2 = T.Bg:Lerp(T.Card, 0.5) end
		end
		repaint()
		if W.SyncStyle then W.SyncStyle() end
		return true
	end

	function W:ResetStyle()
		W:SetTheme(defaults.Theme)
		for k, v in pairs(defaults) do
			if k ~= "Theme" then W:Set(k, v) end
		end
		if W.SyncStyle then W.SyncStyle() end
	end

	function W:SettingsTab()
		local tab = W:Tab({ Title = "Estilo", Icon = "palette" })
		local names = {}
		for name in pairs(Library.Themes) do table.insert(names, name) end
		table.sort(names)
		local pickers, controls = {}, {}
		tab:Section("Estilos rápidos")
		tab:Segmented({ Title = "Un toque y listo", Values = { "Cristal negro", "Neón", "Minimal", "Cósmico" }, Callback = function(v)
			W:SetLook(v)
			for k, p in pairs(pickers) do p:Set(T[k], true) end
		end })
		tab:Section("Colores")
		tab:Dropdown({ Title = "Tema", Values = names, Value = S.Theme, Callback = function(v)
			W:SetTheme(v)
			for k, p in pairs(pickers) do p:Set(T[k], true) end
		end })
		for _, item in ipairs({ { "Accent", "Color principal" }, { "AccentMid", "Color intermedio" }, { "Accent2", "Color secundario" },
			{ "Bg", "Fondo" }, { "Bg2", "Fondo (segundo color)" },
			{ "Card", "Tarjetas" }, { "Text", "Texto" }, { "Sub", "Texto secundario" } }) do
			pickers[item[1]] = tab:Colorpicker({ Title = item[2], Value = T[item[1]], Callback = function(c) W:SetColor(item[1], c) end })
		end
		tab:Section("Cristal y animación")
		local function choice(title, key, values)
			controls[key] = tab:Dropdown({ Title = title, Values = values, Value = S[key], Callback = function(v) W:Set(key, v) end })
		end
		local function range(title, key, min, max, step)
			controls[key] = tab:Slider({ Title = title, Min = min, Max = max, Step = step, Value = S[key], Callback = function(v) W:Set(key, v) end })
		end
		choice("Fondo animado", "Background", { "Resplandor", "Particulas", "Lluvia", "Ninguno" })
		choice("Borde animado", "Border", { "Flujo", "Pulso", "Arcoiris", "Fijo" })
		range("Grosor del borde", "BorderWidth", 0, 5, 0.2)
		range("Transparencia", "Transparency", 0, 0.6, 0.02)
		range("Transparencia de tarjetas", "CardTransparency", 0, 0.8, 0.02)
		range("Transparencia de bordes", "StrokeTransparency", 0, 1, 0.02)
		range("Ángulo de degradados", "GradientAngle", 0, 360, 5)
		range("Ángulo del fondo", "BgAngle", 0, 360, 5)
		range("Nivel de desenfoque", "BlurSize", 0, 30, 1)
		range("Redondez", "Radius", 8, 40, 1)
		range("Velocidad", "Speed", 0.4, 2.5, 0.1)
		range("Tamaño", "Scale", 0.6, 1.3, 0.05)
		controls.Fullscreen = tab:Toggle({ Title = "Pantalla completa", Value = S.Fullscreen, Callback = function(v) W:Set("Fullscreen", v) end })
		controls.Glow = tab:Toggle({ Title = "Luz que sigue el dedo", Value = S.Glow, Callback = function(v) W:Set("Glow", v) end })
		controls.Blur = tab:Toggle({ Title = "Desenfoque del juego", Value = S.Blur, Callback = function(v) W:Set("Blur", v) end })
		controls.HUD = tab:Toggle({ Title = "Marcador de FPS y ping", Value = S.HUD, Callback = function(v) W:Set("HUD", v) end })
		controls.Sounds = tab:Toggle({ Title = "Sonidos al tocar", Value = S.Sounds, Callback = function(v) W:Set("Sounds", v) end })
		controls.LoadingScreen = tab:Toggle({ Title = "Pantalla de carga", Desc = "Se aplica al volver a entrar", Value = S.LoadingScreen,
			Callback = function(v) W:Set("LoadingScreen", v) end })
		choice("Fuente", "Font", { "Gotham", "BuilderSans", "Ubuntu", "Nunito", "Arcade", "SciFi" })
		choice("Notificaciones", "NotifyPosition", { "Abajo derecha", "Abajo izquierda", "Abajo centro", "Arriba derecha", "Arriba izquierda", "Arriba centro" })
		W.SyncStyle = function()
			for key, control in pairs(controls) do control:Set(S[key], true) end
			for key, picker in pairs(pickers) do picker:Set(T[key], true) end
		end

		tab:Section("Tu configuración")
		local manual = tab:Input({ Title = "Copia manual", Placeholder = "Aparece al copiar" })
		tab:Button({ Title = "Copiar configuración", Callback = function()
			local json = W:ExportConfig()
			if typeof(setclipboard) == "function" and pcall(setclipboard, json) then
				W:Notify({ Title = "Configuración copiada", Type = "ok" })
			else
				manual:Set(json, true)
				W:Notify({ Title = "Cópiala a mano", Content = "Está en el cuadro Copia manual." })
			end
		end })
		tab:Input({ Title = "Importar", Placeholder = "Pega aquí", Callback = function(text)
			if text == "" then return end
			local ok = W:ImportConfig(text)
			W:Notify({ Title = ok and "Configuración aplicada" or "Texto no válido", Type = ok and "ok" or "error" })
		end })
		tab:Button({ Title = "Restablecer estilo", Callback = function()
			W:ResetStyle()
			W:Notify({ Title = "Estilo restablecido", Type = "ok" })
		end })
		return tab
	end

	-- Luz suave que sigue el dedo o el ratón
	local glow = new("Frame", { Size = UDim2.fromOffset(240, 240), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3),
		BackgroundTransparency = 1, Visible = S.Glow, Parent = fx })
	for n = 1, 24 do
		local k = 1 - (n - 1) / 25
		local ring = new("Frame", { Size = UDim2.fromScale(k, k), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0.993, Parent = glow }, { corner(999) })
		paint(ring, "BackgroundColor3", "Accent")
	end
	local function follow(i)
		if not (S.Glow and root.Visible) then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local rel = (Vector2.new(i.Position.X, i.Position.Y) - fx.AbsolutePosition) / math.max(scale.Scale, 0.01)
			tween(glow, 0.8, { Position = UDim2.fromOffset(rel.X, rel.Y) }, Enum.EasingStyle.Sine)
		end
	end
	connect(UIS.InputChanged, follow)
	connect(UIS.InputBegan, follow)
	W.GlowFrame = glow

	-- Marcador flotante: FPS, ping y hora
	local hud = new("Frame", { Size = UDim2.fromOffset(230, 30), Position = UDim2.fromOffset(12, 60), BackgroundTransparency = 0.15, Active = true, Parent = gui })
	paint(hud, "BackgroundColor3", "Bg")
	round(hud, -10)
	hud.Visible = S.HUD
	glassStroke(hud, 0.6)
	local hudText = label({ Size = UDim2.fromScale(1, 1), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Text = "", Parent = hud })
	local hudStart
	drag(hud, function() hudStart = hud.Position end, function(_, d)
		hud.Position = UDim2.fromOffset(hudStart.X.Offset + d.X, hudStart.Y.Offset + d.Y)
	end)
	local frames, elapsed = 0, 0
	connect(RunService.RenderStepped, function(dt)
		frames, elapsed = frames + 1, elapsed + dt
		if elapsed >= 0.5 then
			W.FPS = math.floor(frames / elapsed + 0.5)
			hudText.Text = string.format("%d FPS   %d ms   %s", W.FPS, math.floor(player:GetNetworkPing() * 1000), os.date("%H:%M"))
			frames, elapsed = 0, 0
		end
	end)
	function W:ShowHUD(v) hud.Visible = v end

	-- Esquina para cambiar el tamaño
	local grip = new("TextButton", { Text = "", Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -26, 1, -26),
		BackgroundTransparency = 1, ZIndex = 5, Parent = main })
	local dotGrip = new("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(10, 10), BackgroundTransparency = 0.3, Parent = grip }, { corner(999) })
	paint(dotGrip, "BackgroundColor3", "Accent")
	local startSize
	drag(grip, function() startSize = size end, function(_, d)
		if S.Fullscreen then return end
		local k = math.max(scale.Scale, 0.01)
		size = Vector2.new(math.clamp(startSize.X + d.X * 2 / k, 460, 900), math.clamp(startSize.Y + d.Y * 2 / k, 300, 600))
		root.Size = UDim2.fromOffset(size.X, size.Y)
	end)

	-- Enter en el buscador salta a la categoría que tenga el resultado
	connect(search.FocusLost, function(enter)
		if not enter or search.Text == "" then return end
		local q = string.lower(search.Text)
		local order = { current }
		for _, t in ipairs(W.Tabs) do table.insert(order, t) end
		for _, t in ipairs(order) do
			for _, c in ipairs(t.Page:GetChildren()) do
				if c:IsA("Frame") and string.find(c:GetAttribute("Search") or "", q, 1, true) then
					select(t)
					local flash = new("UIStroke", { Thickness = 2, Parent = c })
					paint(flash, "Color", "Accent")
					tween(flash, 1.6, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function() flash:Destroy() end)
					return
				end
			end
		end
		W:Notify({ Title = "Sin resultados", Content = search.Text, Type = "aviso" })
	end)

	-- Ir a cualquier función
	local function jump(t, c)
		if not open then W:SetOpen(true) end
		search.Text = ""
		select(t)
		task.defer(function()
			t.Page.CanvasPosition = Vector2.new(0, math.max(c.AbsolutePosition.Y - t.Page.AbsolutePosition.Y + t.Page.CanvasPosition.Y, 0))
		end)
		local flash = new("UIStroke", { Thickness = 2, Parent = c })
		paint(flash, "Color", "Accent")
		tween(flash, 1.8, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Once(function() flash:Destroy() end)
	end

	-- Paleta de comandos (Ctrl+K)
	local palette
	function W:Palette()
		if W.Locked then return end
		if palette then palette:Destroy() palette = nil return end
		palette = new("TextButton", { Text = "", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.5, ZIndex = 20, Parent = gui })
		local function shut() if palette then palette:Destroy() palette = nil end end
		palette.Activated:Connect(shut)
		local box = new("Frame", { Size = UDim2.new(0.9, 0, 0, 280), Position = UDim2.new(0.5, 0, 0, 40), AnchorPoint = Vector2.new(0.5, 0), Active = true, Parent = palette }, {
			new("UISizeConstraint", { MaxSize = Vector2.new(420, 280) }) })
		paint(box, "BackgroundColor3", "Bg")
		round(box, -6)
		glassStroke(box, 0.4)
		local input = new("TextBox", { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 36), BackgroundTransparency = 1, Text = "",
			PlaceholderText = "¿Qué quieres hacer?", Font = Enum.Font.Ubuntu, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = box })
		paint(input, "TextColor3", "Text")
		paint(input, "PlaceholderColor3", "Sub")
		local list = new("ScrollingFrame", { Position = UDim2.fromOffset(8, 50), Size = UDim2.new(1, -16, 1, -58), BackgroundTransparency = 1,
			ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = box }, {
			new("UIListLayout", { Padding = UDim.new(0, 4) }) })
		local function fill()
			for _, o in ipairs(list:GetChildren()) do
				if o:IsA("TextButton") then o:Destroy() end
			end
			local q = string.lower(input.Text)
			for _, t in ipairs(W.Tabs) do
				for _, c in ipairs(t.Page:GetChildren()) do
					local title = c:GetAttribute("Title")
					if title and title ~= "" and string.find(c:GetAttribute("Search"), q, 1, true) then
						local b = new("TextButton", { Text = "", Size = UDim2.new(1, -6, 0, 34), BackgroundTransparency = 0.5, Parent = list }, { corner(15) })
						paint(b, "BackgroundColor3", "Card")
						label({ Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.65, -10, 1, 0), Text = title, Parent = b })
						label({ Position = UDim2.fromScale(0.65, 0), Size = UDim2.new(0.35, -10, 1, 0), Text = t.Name, TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Right, Parent = b }, "Sub")
						b.Activated:Connect(function() shut() jump(t, c) end)
					end
				end
			end
		end
		input:GetPropertyChangedSignal("Text"):Connect(fill)
		fill()
	end
	connect(UIS.InputBegan, function(i)
		if i.KeyCode == Enum.KeyCode.K and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then W:Palette() end
	end)

	-- Menú rápido flotante en abanico
	local fab = new("TextButton", { Text = "", Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(-50, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = opener }, { corner(21) })
	accentGradient(fab, 45)
	local fabIcon = image(fab, "zap", 22, UDim2.fromScale(0.5, 0.5))
	local quick, fan = {}, false
	local function layout()
		local down = fab.AbsolutePosition.Y < gui.AbsoluteSize.Y / 2 and 1 or -1
		for i, b in ipairs(quick) do
			local a = math.rad(#quick == 1 and 90 or 65 + (i - 1) * 115 / (#quick - 1))
			b.Visible = true
			tween(b, 0.35, {
				Position = UDim2.new(0.5, fan and math.cos(a) * 72 or 0, 0.5, fan and math.sin(a) * 72 * down or 0),
				Size = UDim2.fromOffset(fan and 42 or 0, fan and 42 or 0),
			}, Enum.EasingStyle.Back)
		end
		tween(fabIcon, 0.35, { Rotation = fan and 180 or 0 })
	end
	function W:QuickAction(c)
		local b = new("TextButton", { Text = "", Size = UDim2.new(), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0.05, Visible = false, ClipsDescendants = true, Parent = fab }, { corner(21) })
		paint(b, "BackgroundColor3", "Bg")
		glassStroke(b, 0.3)
		image(b, c.Icon or "zap", 19, UDim2.fromScale(0.5, 0.5), "Accent")
		table.insert(quick, b)
		b.Activated:Connect(function()
			fan = false
			layout()
			W.Poke(false)
			if c.Title then W:Notify({ Title = c.Title, Duration = 1.5, Icon = c.Icon }) end
			if c.Callback then task.spawn(c.Callback) end
		end)
	end
	-- Medio transparente cuando lleva un rato quieta
	local token, faded = 0, nil
	local function wake()
		if not faded then return end
		for o, props in pairs(faded) do
			if o.Parent then tween(o, 0.2, props) end
		end
		faded = nil
	end
	local function dim()
		if faded or not opener.Visible then return end
		faded = {}
		local items = opener:GetDescendants()
		for _, o in ipairs(items) do
			local props = {}
			if o:IsA("GuiObject") then table.insert(props, "BackgroundTransparency") end
			if o:IsA("TextLabel") or o:IsA("TextButton") then table.insert(props, "TextTransparency") end
			if o:IsA("ImageLabel") then table.insert(props, "ImageTransparency") end
			if o:IsA("UIStroke") then table.insert(props, "Transparency") end
			if #props > 0 then
				local base, goal = {}, {}
				for _, name in ipairs(props) do
					base[name] = o[name]
					goal[name] = o[name] + (1 - o[name]) * 0.6
				end
				faded[o] = base
				tween(o, 0.8, goal)
			end
		end
	end
	function W.Poke(holding)
		token = token + 1
		local mine = token
		wake()
		if holding then return end
		task.delay(2.5, function()
			if mine == token and not fan then dim() end
		end)
	end
	connect(fab.Activated, function()
		fan = not fan
		layout()
		W.Poke(false)
	end)
	function W:CloseFan()
		if fan then
			fan = false
			layout()
		end
	end
	W:QuickAction({ Icon = "search", Callback = function() W:Palette() end })
	W:QuickAction({ Icon = "house", Callback = function() W:SetOpen(true) end })

	-- Confeti para celebrar
	function W:Confetti()
		sound("rbxasset://sounds/electronicpingshort.wav", 1.2)
		for i = 1, 60 do
			local bit = new("Frame", { Size = UDim2.fromOffset(math.random(5, 9), math.random(8, 14)), Position = UDim2.new(math.random(), 0, -0.05, 0),
				Rotation = math.random(360), ZIndex = 30, BackgroundColor3 = i % 3 == 0 and T.Text or (i % 2 == 0 and T.Accent or T.Accent2), Parent = gui }, { corner(2) })
			local t = TweenService:Create(bit, TweenInfo.new(1.4 + math.random(), Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(bit.Position.X.Scale + (math.random() - 0.5) * 0.2, 0, 1.05, 0), Rotation = math.random(-500, 500) })
			t.Completed:Once(function() bit:Destroy() end)
			t:Play()
		end
	end

	-- Estilos completos en un toque
	W.Looks = {
		["Cristal negro"] = { "Obsidiana", "Resplandor", "Flujo", 32, 0.22 },
		["Neón"] = { "Amatista", "Lluvia", "Arcoiris", 16, 0.08 },
		["Minimal"] = { "Mono", "Ninguno", "Fijo", 12, 0.04 },
		["Cósmico"] = { "Oceano", "Particulas", "Pulso", 28, 0.18 },
	}
	function W:SetLook(name)
		local l = W.Looks[name]
		if not l then return end
		W:SetTheme(l[1])
		W:Set("Background", l[2])
		W:Set("Border", l[3])
		W:Set("Radius", l[4])
		W:Set("Transparency", l[5])
	end

	local borderSequence = accentSequence(T)
	function W.Recolor()
		borderSequence = accentSequence(T)
		bgGradient.Color = ColorSequence.new(T.Bg, T.Bg2)
	end
	W.Recolor()

	local clock = 0
	connect(RunService.RenderStepped, function(dt)
		if not root.Visible then return end
		clock = clock + dt * S.Speed
		local mode = S.Border
		if mode == "Arcoiris" then
			local hue = (clock * 0.12) % 1
			strokeGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, 0.8, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.fromHSV((hue + 0.33) % 1, 0.8, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + 0.66) % 1, 0.8, 1)) })
		else
			strokeGrad.Color = borderSequence
		end
		strokeGrad.Rotation = (mode == "Flujo" or mode == "Arcoiris") and (clock * 70 + S.GradientAngle) % 360 or (45 + S.GradientAngle) % 360
		stroke.Transparency = mode == "Pulso" and 0.3 + math.sin(clock * 2.5) * 0.3 or 0
		sheen.BackgroundTransparency = 0.2 + math.sin(clock * 0.7) * 0.2
		for _, a in ipairs(actors) do
			local p = clock * a.v * 0.35 + a.phase
			if a.mode == "Resplandor" then
				a.g.Rotation = (a.phase * 57 + clock * 9) % 360
			elseif a.mode == "Aurora" then
				a.f.Position = UDim2.fromScale(0.5 + math.sin(p) * 0.25, a.y + math.cos(p * 0.6) * 0.15)
				a.f.Rotation = math.sin(p * 0.7) * 18
			elseif a.mode == "Lluvia" then
				a.f.Position = UDim2.fromScale(a.x, (a.y + clock * a.v * 0.35) % 1.1 - 0.05)
			else
				a.f.Position = UDim2.fromScale(a.x + math.sin(p) * 0.04, (a.y - clock * a.v * 0.05) % 1)
			end
		end
	end)

	buildBackground()
	W.Locked = cfg.KeySystem ~= nil and cfg.KeySystem ~= false
	local function enter()
		if not W.Locked then
			W:SetOpen(true)
			return
		end
		local options = table.clone(cfg.KeySystem)
		options.Title = options.Title or cfg.Title
		options.OnSuccess = function()
			W.Locked = false
			W:SetOpen(true)
		end
		Library:KeyScreen(options)
	end
	open, root.Visible = false, false
	if cfg.Loading == false or not S.LoadingScreen then
		enter()
	else
		local options = type(cfg.Loading) == "table" and table.clone(cfg.Loading) or {}
		options.Title = options.Title or cfg.Title
		options.Logo = options.Logo or cfg.Logo
		options.Theme = options.Theme or S.Theme
		options.GradientAngle = options.GradientAngle or S.GradientAngle
		W.Loading = Library:Loading(options)
		task.spawn(function()
			W.Loading:Wait()
			enter()
		end)
	end
	return W
end

return Library
