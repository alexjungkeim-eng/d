--!strict
-- PyStyle UI Library for Roblox
-- Single-file ModuleScript
-- Place in StarterPlayerScripts or ReplicatedStorage and require it from a LocalScript.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	error("PyStyle UI must be required on the client (LocalScript).")
end

local Library = {}
Library.__index = Library
Library.Version = "4.0.0"

Library._openWindows = {}
Library._connections = {}
Library._instances = {}
Library._themes = {}
Library._themeListeners = {}
Library._globalKeyBinds = {}
Library._defaultFont = Enum.Font.Gotham
Library._defaultFontBold = Enum.Font.GothamBold
Library._defaultTextSize = 14
Library._defaultTween = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Library._activeThemeName = "BlackBlue"
Library._debug = false

Library.icons = {
	home = "⌂",
	settings = "⚙",
	play = "▶",
	pause = "⏸",
	stop = "■",
	user = "☺",
	code = "</>",
	folder = "📁",
	search = "⌕",
	notify = "🔔",
	info = "i",
	warning = "⚠",
	check = "✓",
	close = "×",
	up = "▲",
	down = "▼",
	left = "◀",
	right = "▶",
	plus = "+",
	minus = "–",
	star = "★",
	gear = "⚙",
	cloud = "☁",
	lock = "🔒",
	key = "🔑",
	paint = "🎨",
	bolt = "⚡",
	pin = "📌",
	menu = "☰",
	window = "▣",
	edit = "✎",
	trash = "🗑",
	copy = "⧉",
}

Library._themes.BlackBlue = {
	Background = Color3.fromRGB(20, 20, 20),
	TopBar = Color3.fromRGB(26, 120, 255),
	TopBar2 = Color3.fromRGB(16, 92, 210),
	Panel = Color3.fromRGB(25, 25, 25),
	Sidebar = Color3.fromRGB(22, 22, 22),
	Card = Color3.fromRGB(30, 30, 30),
	Input = Color3.fromRGB(28, 28, 28),
	Button = Color3.fromRGB(34, 34, 34),
	ButtonHover = Color3.fromRGB(40, 40, 40),
	ButtonPressed = Color3.fromRGB(46, 46, 46),
	Text = Color3.fromRGB(245, 245, 245),
	SubText = Color3.fromRGB(170, 170, 170),
	Border = Color3.fromRGB(55, 55, 55),
	Accent = Color3.fromRGB(26, 120, 255),
	Accent2 = Color3.fromRGB(76, 160, 255),
	InputStroke = Color3.fromRGB(65, 65, 65),
	ToggleOn = Color3.fromRGB(26, 120, 255),
	ToggleOff = Color3.fromRGB(70, 70, 70),
	Notification = Color3.fromRGB(24, 24, 24),
}

Library._themes.Pythonic = {
	Background = Color3.fromRGB(20, 20, 20),
	TopBar = Color3.fromRGB(0, 120, 212),
	TopBar2 = Color3.fromRGB(0, 95, 170),
	Panel = Color3.fromRGB(25, 25, 25),
	Sidebar = Color3.fromRGB(22, 22, 22),
	Card = Color3.fromRGB(30, 30, 30),
	Input = Color3.fromRGB(28, 28, 28),
	Button = Color3.fromRGB(34, 34, 34),
	ButtonHover = Color3.fromRGB(40, 40, 40),
	ButtonPressed = Color3.fromRGB(46, 46, 46),
	Text = Color3.fromRGB(245, 245, 245),
	SubText = Color3.fromRGB(170, 170, 170),
	Border = Color3.fromRGB(55, 55, 55),
	Accent = Color3.fromRGB(0, 120, 212),
	Accent2 = Color3.fromRGB(76, 160, 255),
	InputStroke = Color3.fromRGB(65, 65, 65),
	ToggleOn = Color3.fromRGB(0, 120, 212),
	ToggleOff = Color3.fromRGB(70, 70, 70),
	Notification = Color3.fromRGB(24, 24, 24),
}

Library._themes.Light = {
	Background = Color3.fromRGB(245, 245, 245),
	TopBar = Color3.fromRGB(0, 120, 212),
	TopBar2 = Color3.fromRGB(0, 95, 170),
	Panel = Color3.fromRGB(250, 250, 250),
	Sidebar = Color3.fromRGB(238, 238, 238),
	Card = Color3.fromRGB(255, 255, 255),
	Input = Color3.fromRGB(255, 255, 255),
	Button = Color3.fromRGB(240, 240, 240),
	ButtonHover = Color3.fromRGB(230, 230, 230),
	ButtonPressed = Color3.fromRGB(220, 220, 220),
	Text = Color3.fromRGB(30, 30, 30),
	SubText = Color3.fromRGB(100, 100, 100),
	Border = Color3.fromRGB(210, 210, 210),
	Accent = Color3.fromRGB(0, 120, 212),
	Accent2 = Color3.fromRGB(0, 150, 255),
	InputStroke = Color3.fromRGB(200, 200, 200),
	ToggleOn = Color3.fromRGB(0, 120, 212),
	ToggleOff = Color3.fromRGB(190, 190, 190),
	Notification = Color3.fromRGB(255, 255, 255),
}

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

local function dprint(...)
	if Library._debug then
		print("[PyStyle]", ...)
	end
end

local function currentTheme()
	return Library._themes[Library._activeThemeName] or Library._themes.BlackBlue
end

local function safeColor(color: Color3?)
	return color or Color3.fromRGB(255, 255, 255)
end

local function c(n: number, minv: number, maxv: number)
	if n < minv then return minv end
	if n > maxv then return maxv end
	return n
end

local function round(n: number)
	return math.floor(n + 0.5)
end

local function deepCopy(v)
	if typeof(v) ~= "table" then
		return v
	end
	local out = {}
	for k, val in pairs(v) do
		out[k] = deepCopy(val)
	end
	return out
end

local function merge(a, b)
	local out = deepCopy(a)
	for k, v in pairs(b or {}) do
		if typeof(v) == "table" and typeof(out[k]) == "table" then
			out[k] = merge(out[k], v)
		else
			out[k] = v
		end
	end
	return out
end

local function jsonEncode(v)
	local ok, res = pcall(function()
		return HttpService:JSONEncode(v)
	end)
	return ok and res or "{}"
end

local function jsonDecode(v)
	local ok, res = pcall(function()
		return HttpService:JSONDecode(v)
	end)
	return ok and res or nil
end

local function fmtKey(key)
	if not key then return "None" end
	if typeof(key) == "EnumItem" then
		return key.Name
	end
	return tostring(key)
end

local function iconText(icon)
	if not icon then return "" end
	if typeof(icon) == "string" then return icon end
	return tostring(icon)
end

local function addInstance(obj: Instance)
	table.insert(Library._instances, obj)
	return obj
end

local function new(className: string, props: {[string]: any}?, parent: Instance?)
	local obj = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			obj[k] = v
		end
	end
	if parent then
		obj.Parent = parent
	end
	return addInstance(obj)
end

local function disconnectAll(list)
	for _, conn in ipairs(list) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(list)
end

local function tween(obj: Instance, props: {[string]: any}, info: TweenInfo?)
	local tw = TweenService:Create(obj, info or Library._defaultTween, props)
	tw:Play()
	return tw
end

local function makeCorner(parent: Instance, radius: number?)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function makeStroke(parent: Instance, color: Color3?, transparency: number?, thickness: number?)
	return new("UIStroke", {
		Color = color or Color3.fromRGB(80, 80, 80),
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function makePadding(parent: Instance, l: number?, r: number?, t: number?, b: number?)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0),
		PaddingRight = UDim.new(0, r or 0),
		PaddingTop = UDim.new(0, t or 0),
		PaddingBottom = UDim.new(0, b or 0),
	}, parent)
end

local function makeListLayout(parent: Instance, pad: number?)
	return new("UIListLayout", {
		Padding = UDim.new(0, pad or 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	}, parent)
end

local function makeShadow(parent: Instance)
	return new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "rbxassetid://1316045217",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(10, 10, 118, 118),
		Size = UDim2.new(1, 38, 1, 38),
		Position = UDim2.new(0, -19, 0, -19),
		ZIndex = 1,
	}, parent)
end

local function getPlayerGui()
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function makeScreenGui(name: string)
	return new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, getPlayerGui())
end

local function createSignal()
	local signal = { _binds = {} }
	function signal:Connect(fn)
		table.insert(self._binds, fn)
		local alive = true
		local conn = {}
		function conn:Disconnect()
			if not alive then return end
			alive = false
			for i, cb in ipairs(signal._binds) do
				if cb == fn then
					table.remove(signal._binds, i)
					break
				end
			end
		end
		return conn
	end
	function signal:Fire(...)
		for _, fn in ipairs(self._binds) do
			task.spawn(fn, ...)
		end
	end
	function signal:Destroy()
		table.clear(self._binds)
	end
	return signal
end

local function connect(owner, signal: RBXScriptSignal, fn)
	local ok, conn = pcall(function()
		return signal:Connect(fn)
	end)
	if ok and conn then
		table.insert(Library._connections, conn)
		if owner and owner._connections then
			table.insert(owner._connections, conn)
		end
		return conn
	end
	return nil
end

local function bindTheme(owner, fn)
	if owner and owner._themeHooks then
		table.insert(owner._themeHooks, fn)
	end
end

local function bindHoverButton(owner, button: GuiButton, normal: Color3, hover: Color3, pressed: Color3)
	local hovering = false
	connect(owner, button.MouseEnter, function()
		hovering = true
		tween(button, { BackgroundColor3 = hover })
	end)
	connect(owner, button.MouseLeave, function()
		hovering = false
		tween(button, { BackgroundColor3 = normal })
	end)
	connect(owner, button.MouseButton1Down, function()
		tween(button, { BackgroundColor3 = pressed })
	end)
	connect(owner, button.MouseButton1Up, function()
		tween(button, { BackgroundColor3 = hovering and hover or normal })
	end)
end

local function makeDrag(owner, handle: GuiObject, target: GuiObject)
	local dragging = false
	local startPos: Vector2? = nil
	local startTarget: UDim2? = nil

	connect(owner, handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			startPos = input.Position
			startTarget = target.Position
		end
	end)

	connect(owner, UserInputService.InputChanged, function(input)
		if dragging and startPos and startTarget and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - startPos
			target.Position = UDim2.new(
				startTarget.X.Scale,
				startTarget.X.Offset + delta.X,
				startTarget.Y.Scale,
				startTarget.Y.Offset + delta.Y
			)
		end
	end)

	connect(owner, UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

local function getMousePosition()
	local m = LocalPlayer:GetMouse()
	return Vector2.new(m.X, m.Y)
end

local function trackWindowConnections(win)
	if not win._connections then
		win._connections = {}
	end
	if not win._themeHooks then
		win._themeHooks = {}
	end
	if not win._signals then
		win._signals = {
			onClose = createSignal(),
			onShow = createSignal(),
			onHide = createSignal(),
			onTabChanged = createSignal(),
		}
	end
end

local function createItemFrame(parent, h)
	local theme = currentTheme()
	local frame = new("Frame", {
		BackgroundColor3 = theme.Button,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, h or 36),
	}, parent)
	makeCorner(frame, 10)
	makeStroke(frame, theme.Border, 0.7, 1)
	makePadding(frame, 12, 12, 8, 8)
	return frame
end

local createLabelWidget
local createInfoWidget
local createDividerWidget
local createSpacerWidget
local createButtonWidget
local createToggleWidget
local createSliderWidget
local createTextboxWidget
local createDropdownWidget
local createKeybindWidget
local createColorpickerWidget
local createSectionWidget

createLabelWidget = function(owner, parent, text)
	local frame = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
	}, parent)
	local label = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFont,
		Size = UDim2.new(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}, frame)
	bindTheme(owner, function(theme)
		label.TextColor3 = theme.Text
	end)
	return frame
end

createInfoWidget = function(owner, parent, labelText, valueText)
	local holder = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
	}, parent)

	local left = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = labelText or "",
		TextColor3 = currentTheme().SubText,
		TextSize = 13,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.55, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local right = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = valueText or "",
		TextColor3 = currentTheme().Text,
		TextSize = 13,
		Font = Library._defaultFont,
		Size = UDim2.new(0.45, 0, 1, 0),
		Position = UDim2.new(0.55, 0, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, holder)

	bindTheme(owner, function(theme)
		left.TextColor3 = theme.SubText
		right.TextColor3 = theme.Text
	end)

	return holder
end

createDividerWidget = function(owner, parent)
	local line = new("Frame", {
		BackgroundColor3 = currentTheme().Border,
		BackgroundTransparency = 0.75,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
	}, parent)

	bindTheme(owner, function(theme)
		line.BackgroundColor3 = theme.Border
	end)

	return line
end

createSpacerWidget = function(_owner, parent, height)
	return new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height or 8),
	}, parent)
end

createButtonWidget = function(owner, parent, text, callback)
	local btn = new("TextButton", {
		BackgroundColor3 = currentTheme().Button,
		Text = text or "Button",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34),
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
	}, parent)

	makeCorner(btn, 10)
	makeStroke(btn, currentTheme().Border, 0.7, 1)
	makePadding(btn, 12, 12, 0, 0)
	bindHoverButton(owner, btn, currentTheme().Button, currentTheme().ButtonHover, currentTheme().ButtonPressed)

	connect(owner, btn.MouseButton1Click, function()
		if callback then
			task.spawn(callback)
		end
	end)

	bindTheme(owner, function(theme)
		btn.BackgroundColor3 = theme.Button
		btn.TextColor3 = theme.Text
	end)

	return btn
end

createToggleWidget = function(owner, parent, text, default, callback)
	local holder = new("TextButton", {
		BackgroundColor3 = currentTheme().Button,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 36),
	}, parent)

	makeCorner(holder, 10)
	makeStroke(holder, currentTheme().Border, 0.7, 1)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Toggle",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.7, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local track = new("Frame", {
		BackgroundColor3 = (default and currentTheme().ToggleOn) or currentTheme().ToggleOff,
		Size = UDim2.new(0, 30, 0, 18),
		Position = UDim2.new(1, -40, 0.5, -9),
		BorderSizePixel = 0,
	}, holder)
	makeCorner(track, 999)

	local knob = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(0, 14, 0, 14),
		Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
		BorderSizePixel = 0,
	}, track)
	makeCorner(knob, 999)

	local state = default and true or false

	local function set(v, silent)
		state = v and true or false
		track.BackgroundColor3 = state and currentTheme().ToggleOn or currentTheme().ToggleOff
		knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
		if callback and not silent then
			task.spawn(callback, state)
		end
	end

	connect(owner, holder.MouseButton1Click, function()
		set(not state)
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		lbl.TextColor3 = theme.Text
		track.BackgroundColor3 = state and theme.ToggleOn or theme.ToggleOff
	end)

	return holder, {
		Set = set,
		Get = function()
			return state
		end,
	}
end

createSliderWidget = function(owner, parent, text, minv, maxv, default, callback, opts)
	opts = opts or {}
	local holder = createItemFrame(parent, 56)

	local top = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
	}, holder)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Slider",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.7, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, top)

	local valueLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = tostring(default or minv),
		TextColor3 = currentTheme().SubText,
		TextSize = 13,
		Font = Library._defaultFont,
		Size = UDim2.new(0.3, 0, 1, 0),
		Position = UDim2.new(0.7, 0, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, top)

	local bar = new("Frame", {
		BackgroundColor3 = currentTheme().Input,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 30),
		Size = UDim2.new(1, 0, 0, 10),
	}, holder)
	makeCorner(bar, 999)
	makeStroke(bar, currentTheme().InputStroke, 0.5, 1)

	local fill = new("Frame", {
		BackgroundColor3 = currentTheme().Accent,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
	}, bar)
	makeCorner(fill, 999)

	local knob = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
	}, bar)
	makeCorner(knob, 999)
	makeStroke(knob, currentTheme().Border, 0.5, 1)

	local value = c(default or minv, minv, maxv)
	local dragging = false

	local function set(v, silent)
		value = opts.integer and round(c(v, minv, maxv)) or c(v, minv, maxv)
		local alpha = (value - minv) / math.max(maxv - minv, 1)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = tostring(value)
		if callback and not silent then
			task.spawn(callback, value)
		end
	end

	local function fromMouse(x)
		local posX = bar.AbsolutePosition.X
		local sizeX = math.max(bar.AbsoluteSize.X, 1)
		local alpha = c((x - posX) / sizeX, 0, 1)
		set(minv + (maxv - minv) * alpha)
	end

	connect(owner, bar.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			fromMouse(input.Position.X)
		end
	end)

	connect(owner, UserInputService.InputChanged, function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			fromMouse(input.Position.X)
		end
	end)

	connect(owner, UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		holder.BorderColor3 = theme.Border
		lbl.TextColor3 = theme.Text
		valueLabel.TextColor3 = theme.SubText
		bar.BackgroundColor3 = theme.Input
		fill.BackgroundColor3 = theme.Accent
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		makeStroke(bar, theme.InputStroke, 0.5, 1)
		makeStroke(knob, theme.Border, 0.5, 1)
	end)

	set(value, true)

	return holder, {
		Set = set,
		Get = function()
			return value
		end,
	}
end

createTextboxWidget = function(owner, parent, text, placeholder, callback)
	local holder = createItemFrame(parent, 56)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Textbox",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local box = new("TextBox", {
		BackgroundColor3 = currentTheme().Input,
		Text = "",
		PlaceholderText = placeholder or "",
		PlaceholderColor3 = currentTheme().SubText,
		TextColor3 = currentTheme().Text,
		TextSize = 13,
		Font = Library._defaultFont,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, 0, 0, 26),
		Position = UDim2.new(0, 0, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)
	makeCorner(box, 8)
	makeStroke(box, currentTheme().InputStroke, 0.4, 1)
	makePadding(box, 10, 10, 0, 0)

	connect(owner, box.FocusLost, function(enterPressed)
		if enterPressed and callback then
			task.spawn(callback, box.Text)
		end
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		lbl.TextColor3 = theme.Text
		box.BackgroundColor3 = theme.Input
		box.PlaceholderColor3 = theme.SubText
		box.TextColor3 = theme.Text
		makeStroke(box, theme.InputStroke, 0.4, 1)
	end)

	return holder, box
end

createDropdownWidget = function(owner, parent, text, options, callback)
	options = options or {}
	local holder = createItemFrame(parent, 58)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Dropdown",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.7, 0, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local selected = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "Select",
		TextColor3 = currentTheme().SubText,
		TextSize = 13,
		Font = Library._defaultFont,
		Size = UDim2.new(0.3, 0, 0, 18),
		Position = UDim2.new(0.7, 0, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, holder)

	local button = new("TextButton", {
		BackgroundColor3 = currentTheme().Input,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.new(0, 0, 0, 24),
	}, holder)
	makeCorner(button, 8)
	makeStroke(button, currentTheme().InputStroke, 0.4, 1)

	local arrow = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = Library.icons.down,
		TextColor3 = currentTheme().SubText,
		TextSize = 12,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0, 24, 1, 0),
		Position = UDim2.new(1, -24, 0, 0),
	}, button)

	local listFrame = new("Frame", {
		BackgroundColor3 = currentTheme().Card,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 6),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ClipsDescendants = true,
	}, holder)
	makeCorner(listFrame, 8)
	makeStroke(listFrame, currentTheme().Border, 0.5, 1)
	makePadding(listFrame, 8, 8, 8, 8)
	makeListLayout(listFrame, 6)

	local open = false
	local current = nil

	local function setOpen(v)
		open = v
		listFrame.Visible = v
		holder.Size = v and UDim2.new(1, 0, 0, 58 + math.min(160, (#options * 28) + 12)) or UDim2.new(1, 0, 0, 58)
		arrow.Text = v and Library.icons.up or Library.icons.down
	end

	local function choose(v, silent)
		current = v
		selected.Text = tostring(v)
		selected.TextColor3 = currentTheme().Text
		if callback and not silent then
			task.spawn(callback, v)
		end
	end

	for _, opt in ipairs(options) do
		local b = new("TextButton", {
			BackgroundColor3 = currentTheme().Button,
			Text = tostring(opt),
			TextColor3 = currentTheme().Text,
			TextSize = 13,
			Font = Library._defaultFont,
			AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, listFrame)
		makeCorner(b, 6)
		makePadding(b, 10, 10, 0, 0)
		bindHoverButton(owner, b, currentTheme().Button, currentTheme().ButtonHover, currentTheme().ButtonPressed)
		connect(owner, b.MouseButton1Click, function()
			choose(opt)
			setOpen(false)
		end)
	end

	connect(owner, button.MouseButton1Click, function()
		setOpen(not open)
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		lbl.TextColor3 = theme.Text
		selected.TextColor3 = current or theme.SubText and theme.Text or theme.SubText
		if not current then
			selected.TextColor3 = theme.SubText
		end
		button.BackgroundColor3 = theme.Input
		arrow.TextColor3 = theme.SubText
		listFrame.BackgroundColor3 = theme.Card
		makeStroke(button, theme.InputStroke, 0.4, 1)
		makeStroke(listFrame, theme.Border, 0.5, 1)
	end)

	return holder, {
		Set = choose,
		Get = function()
			return current
		end,
		Open = function()
			setOpen(true)
		end,
		Close = function()
			setOpen(false)
		end,
	}
end

createKeybindWidget = function(owner, parent, text, defaultKey, callback)
	local holder = createItemFrame(parent, 36)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Keybind",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.7, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local btn = new("TextButton", {
		BackgroundColor3 = currentTheme().Input,
		Text = fmtKey(defaultKey),
		TextColor3 = currentTheme().Text,
		TextSize = 13,
		Font = Library._defaultFontBold,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Position = UDim2.new(0.7, 4, 0.5, -12),
		Size = UDim2.new(0.3, -4, 0, 24),
	}, holder)
	makeCorner(btn, 8)
	makeStroke(btn, currentTheme().InputStroke, 0.4, 1)

	local listening = false
	local key = defaultKey

	connect(owner, btn.MouseButton1Click, function()
		listening = true
		btn.Text = "..."
	end)

	connect(owner, UserInputService.InputBegan, function(input, processed)
		if processed then
			return
		end
		if listening and input.KeyCode ~= Enum.KeyCode.Unknown then
			listening = false
			key = input.KeyCode
			btn.Text = fmtKey(key)
			return
		end
		if key and input.KeyCode == key and callback then
			task.spawn(callback)
		end
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		lbl.TextColor3 = theme.Text
		btn.BackgroundColor3 = theme.Input
		btn.TextColor3 = theme.Text
		makeStroke(btn, theme.InputStroke, 0.4, 1)
	end)

	return holder, {
		Set = function(_, v)
			key = v
			btn.Text = fmtKey(v)
		end,
		Get = function()
			return key
		end,
	}
end

createColorpickerWidget = function(owner, parent, text, defaultColor, callback)
	local holder = createItemFrame(parent, 44)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "Color",
		TextColor3 = currentTheme().Text,
		TextSize = 14,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0.7, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, holder)

	local color = defaultColor or currentTheme().Accent

	local swatch = new("TextButton", {
		BackgroundColor3 = color,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 52, 0, 24),
		Position = UDim2.new(1, -60, 0.5, -12),
	}, holder)
	makeCorner(swatch, 8)
	makeStroke(swatch, currentTheme().InputStroke, 0.4, 1)

	local popup = new("Frame", {
		BackgroundColor3 = currentTheme().Card,
		BorderSizePixel = 0,
		Visible = false,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(0, 0, 1, 8),
		ZIndex = 20,
	}, holder)
	makeCorner(popup, 10)
	makeStroke(popup, currentTheme().Border, 0.5, 1)
	makePadding(popup, 10, 10, 10, 10)
	makeListLayout(popup, 8)

	local preview = new("Frame", {
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 24),
	}, popup)
	makeCorner(preview, 8)
	makeStroke(preview, currentTheme().InputStroke, 0.35, 1)

	local r = math.floor(color.R * 255)
	local g = math.floor(color.G * 255)
	local b = math.floor(color.B * 255)

	local function updateColor(silent)
		color = Color3.fromRGB(r, g, b)
		preview.BackgroundColor3 = color
		swatch.BackgroundColor3 = color
		if callback and not silent then
			task.spawn(callback, color)
		end
	end

	local _, rCtl = createSliderWidget(owner, popup, "R", 0, 255, r, function(v)
		r = v
		updateColor()
	end, { integer = true })
	local _, gCtl = createSliderWidget(owner, popup, "G", 0, 255, g, function(v)
		g = v
		updateColor()
	end, { integer = true })
	local _, bCtl = createSliderWidget(owner, popup, "B", 0, 255, b, function(v)
		b = v
		updateColor()
	end, { integer = true })

	connect(owner, swatch.MouseButton1Click, function()
		popup.Visible = not popup.Visible
		if popup.Visible then
			popup.ZIndex = 20
		end
	end)

	bindTheme(owner, function(theme)
		holder.BackgroundColor3 = theme.Button
		lbl.TextColor3 = theme.Text
		popup.BackgroundColor3 = theme.Card
		preview.BackgroundColor3 = color
		makeStroke(swatch, theme.InputStroke, 0.4, 1)
		makeStroke(popup, theme.Border, 0.5, 1)
		makeStroke(preview, theme.InputStroke, 0.35, 1)
	end)

	return holder, {
		Set = function(_, v)
			if typeof(v) == "Color3" then
				color = v
				r = math.floor(v.R * 255)
				g = math.floor(v.G * 255)
				b = math.floor(v.B * 255)
				rCtl:Set(r, true)
				gCtl:Set(g, true)
				bCtl:Set(b, true)
				updateColor(true)
			end
		end,
		Get = function()
			return color
		end,
		Open = function()
			popup.Visible = true
		end,
		Close = function()
			popup.Visible = false
		end,
	}
end

createSectionWidget = function(tab, title, icon)
	local sec = setmetatable({}, Section)
	sec.Tab = tab
	sec.Window = tab.Window
	sec.Name = title or "Section"
	sec._connections = {}
	sec._themeHooks = {}
	sec._signals = {
		onEnter = createSignal(),
		onLeave = createSignal(),
		onRefresh = createSignal(),
	}
	sec._destroyed = false

	sec.Root = new("Frame", {
		BackgroundColor3 = currentTheme().Panel,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, tab.Page)
	makeCorner(sec.Root, 12)
	makeStroke(sec.Root, currentTheme().Border, 0.65, 1)
	makePadding(sec.Root, 12, 12, 12, 12)
	makeListLayout(sec.Root, 8)

	sec.Header = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 24),
	}, sec.Root)

	local headerText = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = (icon and (iconText(icon) .. " ") or "") .. sec.Name,
		TextColor3 = currentTheme().SubText,
		TextSize = 13,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, sec.Header)

	sec.Body = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, sec.Root)
	makeListLayout(sec.Body, 8)

	bindTheme(tab.Window, function(theme)
		sec.Root.BackgroundColor3 = theme.Panel
		headerText.TextColor3 = theme.SubText
	end)

	function sec:_add(obj)
		return obj
	end

	function sec:label(text)
		return createLabelWidget(self.Window, self.Body, text)
	end

	function sec:button(text, callback)
		return createButtonWidget(self.Window, self.Body, text, callback)
	end

	function sec:toggle(text, default, callback)
		return createToggleWidget(self.Window, self.Body, text, default, callback)
	end

	function sec:slider(text, minv, maxv, default, callback, opts)
		return createSliderWidget(self.Window, self.Body, text, minv, maxv, default, callback, opts)
	end

	function sec:textbox(text, placeholder, callback)
		return createTextboxWidget(self.Window, self.Body, text, placeholder, callback)
	end

	function sec:dropdown(text, options, callback)
		return createDropdownWidget(self.Window, self.Body, text, options, callback)
	end

	function sec:keybind(text, defaultKey, callback)
		return createKeybindWidget(self.Window, self.Body, text, defaultKey, callback)
	end

	function sec:colorpicker(text, defaultColor, callback)
		return createColorpickerWidget(self.Window, self.Body, text, defaultColor, callback)
	end

	function sec:info(label, value)
		return createInfoWidget(self.Window, self.Body, label, value)
	end

	function sec:divider()
		return createDividerWidget(self.Window, self.Body)
	end

	function sec:spacer(height)
		return createSpacerWidget(self.Window, self.Body, height)
	end

	function sec:tooltip(object, text)
		return tab:tooltip(object, text)
	end

	function sec:onEnter(fn) return self._signals.onEnter:Connect(fn) end
	function sec:onLeave(fn) return self._signals.onLeave:Connect(fn) end
	function sec:onRefresh(fn) return self._signals.onRefresh:Connect(fn) end

	function sec:Destroy()
		if self._destroyed then return end
		self._destroyed = true
		if self.Root then self.Root:Destroy() end
		for _, s in pairs(self._signals) do
			s:Destroy()
		end
		disconnectAll(self._connections)
		table.clear(self._themeHooks)
	end

	return sec
end

function Window:_applyTheme()
	local theme = currentTheme()

	if self.Main then self.Main.BackgroundColor3 = theme.Background end
	if self.TopBar then self.TopBar.BackgroundColor3 = theme.TopBar end
	if self.TopBarShadow then self.TopBarShadow.BackgroundColor3 = theme.TopBar2 end
	if self.Sidebar then self.Sidebar.BackgroundColor3 = theme.Sidebar end
	if self.Content then self.Content.BackgroundColor3 = theme.Panel end
	if self.MainStroke then self.MainStroke.Color = theme.Border end
	if self.SidebarStroke then self.SidebarStroke.Color = theme.Border end
	if self.TabList then self.TabList.ScrollBarImageColor3 = theme.Accent end
	if self.Title then self.Title.TextColor3 = theme.Text end
	if self.Subtitle then self.Subtitle.TextColor3 = theme.SubText end
	if self.CloseButton then self.CloseButton.TextColor3 = theme.Text end
	if self.MinButton then self.MinButton.TextColor3 = theme.Text end
	if self.Icon then self.Icon.TextColor3 = Color3.fromRGB(255, 255, 255) end

	for _, fn in ipairs(self._themeHooks or {}) do
		task.spawn(fn, theme)
	end
	self._themeSignal:Fire(theme)
end

function Window:_reflowTabs()
	local count = 0
	for _ in pairs(self._tabs) do
		count += 1
	end
	if self.TabList then
		self.TabList.CanvasSize = UDim2.new(0, 0, 0, math.max(0, count * 42))
	end
end

function Window:_create()
	trackWindowConnections(self)
	local theme = currentTheme()

	self.Gui = makeScreenGui("PyStyleUI")
	self.Shadow = makeShadow(self.Gui)

	self.Main = new("Frame", {
		Size = UDim2.new(0, self.Options.size.X, 0, self.Options.size.Y),
		Position = UDim2.new(0.5, -self.Options.size.X / 2, 0.5, -self.Options.size.Y / 2),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, self.Gui)
	makeCorner(self.Main, 14)
	self.MainStroke = makeStroke(self.Main, theme.Border, 0.1, 1)

	self.TopBar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = theme.TopBar,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, self.Main)
	makeCorner(self.TopBar, 14)

	self.TopBarShadow = new("Frame", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 1, -14),
		BackgroundColor3 = theme.TopBar2,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, self.TopBar)

	self.Icon = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = self.Options.icon or Library.icons.code,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(0, 14, 0, 8),
		ZIndex = 5,
	}, self.TopBar)

	self.Title = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = self.Options.title,
		TextColor3 = theme.Text,
		TextSize = 16,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, -120, 0, 20),
		Position = UDim2.new(0, 46, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, self.TopBar)

	self.Subtitle = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = self.Options.subtitle or "",
		TextColor3 = theme.SubText,
		TextSize = 12,
		Font = Library._defaultFont,
		Size = UDim2.new(1, -120, 0, 16),
		Position = UDim2.new(0, 46, 0, 22),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, self.TopBar)

	self.CloseButton = new("TextButton", {
		BackgroundTransparency = 1,
		Text = Library.icons.close,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		Font = Library._defaultFontBold,
		AutoButtonColor = false,
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, -36, 0, 8),
		ZIndex = 5,
	}, self.TopBar)

	self.MinButton = new("TextButton", {
		BackgroundTransparency = 1,
		Text = Library.icons.minus,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		Font = Library._defaultFontBold,
		AutoButtonColor = false,
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, -64, 0, 8),
		ZIndex = 5,
	}, self.TopBar)

	self.Body = new("Frame", {
		Size = UDim2.new(1, 0, 1, -44),
		Position = UDim2.new(0, 0, 0, 44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, self.Main)

	self.Sidebar = new("Frame", {
		Size = UDim2.new(0, 190, 1, 0),
		BackgroundColor3 = theme.Sidebar,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, self.Body)
	self.SidebarStroke = makeStroke(self.Sidebar, theme.Border, 0.7, 1)

	self.Content = new("Frame", {
		Size = UDim2.new(1, -190, 1, 0),
		Position = UDim2.new(0, 190, 0, 0),
		BackgroundColor3 = theme.Panel,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, self.Body)

	self.SidebarTop = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 46),
	}, self.Sidebar)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Text = self.Options.sidebarTitle or "PAGES",
		TextColor3 = theme.SubText,
		TextSize = 12,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0, 14, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, self.SidebarTop)

	self.TabList = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 46),
		Size = UDim2.new(1, 0, 1, -46),
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = theme.Accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, self.Sidebar)
	makePadding(self.TabList, 10, 10, 10, 10)
	self.TabLayout = makeListLayout(self.TabList, 8)

	self.Pages = new("Folder", { Name = "Pages" }, self.Content)
	self.NotifyLayer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 1000 }, self.Gui)
	self.TooltipLayer = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 2000 }, self.Gui)

	self._tabs = {}
	self._tabOrder = {}
	self._currentTab = nil
	self._destroyed = false
	self._visible = true
	self._notifications = {}
	self._config = {}
	self._themeHooks = self._themeHooks or {}
	self._signals = self._signals or {
		onClose = createSignal(),
		onShow = createSignal(),
		onHide = createSignal(),
		onTabChanged = createSignal(),
	}
	self._localKeyBinds = {}
	self._connections = self._connections or {}

	makeDrag(self, self.TopBar, self.Main)

	connect(self, self.CloseButton.MouseButton1Click, function()
		self:Destroy()
	end)

	connect(self, self.MinButton.MouseButton1Click, function()
		self:toggle_visibility()
	end)

	connect(self, UserInputService.InputBegan, function(input, processed)
		if processed then return end
		for _, bind in ipairs(self._localKeyBinds) do
			if bind.Key == input.KeyCode and bind.Callback then
				task.spawn(bind.Callback)
			end
		end
	end)

	connect(self, UserInputService.InputBegan, function(input, processed)
		if processed then return end
		for _, bind in ipairs(Library._globalKeyBinds) do
			if bind.Key == input.KeyCode and bind.Callback then
				task.spawn(bind.Callback)
			end
		end
	end)

	self:_applyTheme()
end

function Window:toggle_visibility(force)
	if self._destroyed then return end
	if force == nil then
		self._visible = not self._visible
	else
		self._visible = force and true or false
	end
	self.Main.Visible = self._visible
	self.Shadow.Visible = self._visible
	self.NotifyLayer.Visible = self._visible
	self.TooltipLayer.Visible = self._visible
	if self._visible then
		self._signals.onShow:Fire()
	else
		self._signals.onHide:Fire()
	end
end

function Window:show() self:toggle_visibility(true) end
function Window:hide() self:toggle_visibility(false) end
function Window:toggle() self:toggle_visibility() end

function Window:setTitle(title)
	self.Title.Text = title
	self.Options.title = title
end

function Window:setSubtitle(text)
	self.Subtitle.Text = text or ""
	self.Options.subtitle = text or ""
end

function Window:setTheme(name)
	return Library.theme(name)
end

function Window:onThemeChanged(fn)
	return self._themeSignal:Connect(fn)
end

function Window:bindKey(key, callback)
	local bind = { Key = key, Callback = callback }
	table.insert(self._localKeyBinds, bind)
	return bind
end

function Window:notify(titleOrTable, maybeText, maybeDuration)
	local opts
	if typeof(titleOrTable) == "table" then
		opts = titleOrTable
	else
		opts = {
			title = tostring(titleOrTable or "Notification"),
			text = tostring(maybeText or ""),
			duration = maybeDuration or 3,
		}
	end

	local theme = currentTheme()
	local card = new("Frame", {
		BackgroundColor3 = theme.Notification,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 320, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5000,
	}, self.NotifyLayer)
	makeCorner(card, 10)
	makeStroke(card, theme.Border, 0.55, 1)
	makePadding(card, 12, 12, 10, 10)

	local accent = new("Frame", {
		BackgroundColor3 = opts.accent or theme.Accent,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 4, 1, 0),
	}, card)
	makeCorner(accent, 999)

	local wrap = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -10, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, card)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Text = opts.title or "Notification",
		TextColor3 = theme.Text,
		TextSize = 15,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, wrap)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Text = opts.text or "",
		TextColor3 = theme.SubText,
		TextSize = 13,
		Font = Library._defaultFont,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, wrap)

	local idx = #self._notifications + 1
	table.insert(self._notifications, card)
	card.Position = UDim2.new(1, -340, 1, -20 - ((idx - 1) * 78))

	task.delay(opts.duration or 3, function()
		if card and card.Parent then
			card:Destroy()
		end
	end)

	return card
end

function Window:toast(title, text, duration)
	return self:notify(title, text, duration)
end

function Window:config(name, data)
	self._config[name] = data
end

function Window:getConfig(name)
	return self._config[name]
end

function Window:exportConfig(name)
	return jsonEncode(self._config[name] or {})
end

function Window:importConfig(name, raw)
	local decoded = jsonDecode(raw)
	if decoded then
		self._config[name] = decoded
	end
	return decoded
end

function Window:saveConfig(name)
	return self:exportConfig(name)
end

function Window:loadConfig(name, raw)
	return self:importConfig(name, raw)
end

function Window:setTab(name)
	local nextTab = self._tabs[name]
	if not nextTab then return nil end
	if self._currentTab == nextTab then return nextTab end

	if self._currentTab then
		self._currentTab.Page.Visible = false
		self._currentTab.Button.BackgroundColor3 = currentTheme().Button
		self._currentTab.Indicator.Visible = false
		self._currentTab._signals.onLeave:Fire()
	end

	self._currentTab = nextTab
	nextTab.Page.Visible = true
	nextTab.Button.BackgroundColor3 = currentTheme().ButtonPressed
	nextTab.Indicator.Visible = true
	nextTab._signals.onEnter:Fire()
	self._signals.onTabChanged:Fire(nextTab)
	return nextTab
end

function Window:getCurrentTab()
	return self._currentTab
end

function Window:clearTabs()
	for _, tab in pairs(self._tabs) do
		if tab and tab.Destroy then
			tab:Destroy()
		end
	end
	table.clear(self._tabs)
	table.clear(self._tabOrder)
	self._currentTab = nil
	self:_reflowTabs()
end

function Window:onClose(fn) return self._signals.onClose:Connect(fn) end
function Window:onShow(fn) return self._signals.onShow:Connect(fn) end
function Window:onHide(fn) return self._signals.onHide:Connect(fn) end
function Window:onTabChanged(fn) return self._signals.onTabChanged:Connect(fn) end

function Window:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	self._signals.onClose:Fire()

	if self.Gui then
		self.Gui:Destroy()
	end

	for _, s in pairs(self._signals) do
		s:Destroy()
	end
	if self._themeSignal then
		self._themeSignal:Destroy()
	end

	disconnectAll(self._connections)
	table.clear(self._tabs)
	table.clear(self._tabOrder)
	table.clear(self._localKeyBinds)
	table.clear(self._themeHooks)
	table.clear(self._notifications)

	for i = #Library._openWindows, 1, -1 do
		if Library._openWindows[i] == self then
			table.remove(Library._openWindows, i)
			break
		end
	end
end

function Tab:_refresh()
	local theme = currentTheme()
	if self.Window._currentTab == self then
		self.Button.BackgroundColor3 = theme.ButtonPressed
		self.Indicator.Visible = true
	else
		self.Button.BackgroundColor3 = theme.Button
		self.Indicator.Visible = false
	end
end

function Tab:onEnter(fn) return self._signals.onEnter:Connect(fn) end
function Tab:onLeave(fn) return self._signals.onLeave:Connect(fn) end
function Tab:onRefresh(fn) return self._signals.onRefresh:Connect(fn) end
function Tab:show() self.Page.Visible = true end
function Tab:hide() self.Page.Visible = false end

function Tab:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	if self.Button then self.Button:Destroy() end
	if self.Page then self.Page:Destroy() end
	for _, s in pairs(self._signals) do
		s:Destroy()
	end
end

function Tab:section(title, icon)
	return createSectionWidget(self, title, icon)
end

function Tab:label(text)
	return createLabelWidget(self.Window, self.Page, text)
end

function Tab:button(text, callback)
	return createButtonWidget(self.Window, self.Page, text, callback)
end

function Tab:toggle(text, default, callback)
	return createToggleWidget(self.Window, self.Page, text, default, callback)
end

function Tab:slider(text, minv, maxv, default, callback, opts)
	return createSliderWidget(self.Window, self.Page, text, minv, maxv, default, callback, opts)
end

function Tab:textbox(text, placeholder, callback)
	return createTextboxWidget(self.Window, self.Page, text, placeholder, callback)
end

function Tab:dropdown(text, options, callback)
	return createDropdownWidget(self.Window, self.Page, text, options, callback)
end

function Tab:keybind(text, defaultKey, callback)
	return createKeybindWidget(self.Window, self.Page, text, defaultKey, callback)
end

function Tab:colorpicker(text, defaultColor, callback)
	return createColorpickerWidget(self.Window, self.Page, text, defaultColor, callback)
end

function Tab:info(label, value)
	return createInfoWidget(self.Window, self.Page, label, value)
end

function Tab:divider()
	return createDividerWidget(self.Window, self.Page)
end

function Tab:spacer(height)
	return createSpacerWidget(self.Window, self.Page, height)
end

function Tab:tooltip(object, text)
	local tip = new("Frame", {
		BackgroundColor3 = currentTheme().Notification,
		BorderSizePixel = 0,
		Visible = false,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.new(0, 0, 0, 0),
		ZIndex = 3000,
	}, self.Window.TooltipLayer)
	makeCorner(tip, 8)
	makeStroke(tip, currentTheme().Border, 0.4, 1)
	makePadding(tip, 10, 10, 8, 8)

	local lbl = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = currentTheme().Text,
		TextSize = 13,
		Font = Library._defaultFont,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, tip)

	connect(self.Window, object.MouseEnter, function()
		tip.Visible = true
	end)

	connect(self.Window, object.MouseLeave, function()
		tip.Visible = false
	end)

	connect(self.Window, RunService.RenderStepped, function()
		if tip.Visible then
			local m = getMousePosition()
			tip.Position = UDim2.new(0, m.X + 14, 0, m.Y + 18)
		end
	end)

	bindTheme(self.Window, function(theme)
		tip.BackgroundColor3 = theme.Notification
		lbl.TextColor3 = theme.Text
		makeStroke(tip, theme.Border, 0.4, 1)
	end)

	return tip
end

function Window:tab(name, icon)
	if self._destroyed then
		return nil
	end
	if self._tabs[name] then
		return self._tabs[name]
	end

	local tab = setmetatable({}, Tab)
	tab.Window = self
	tab.Name = name or "Tab"
	tab.Icon = icon
	tab._connections = {}
	tab._signals = {
		onEnter = createSignal(),
		onLeave = createSignal(),
		onRefresh = createSignal(),
	}
	tab._destroyed = false

	tab.Button = new("TextButton", {
		BackgroundColor3 = currentTheme().Button,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 36),
	}, self.TabList)
	makeCorner(tab.Button, 10)
	makeStroke(tab.Button, currentTheme().Border, 0.72, 1)

	tab.Indicator = new("Frame", {
		BackgroundColor3 = currentTheme().Accent,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 4, 1, -10),
		Position = UDim2.new(0, 4, 0, 5),
		Visible = false,
	}, tab.Button)
	makeCorner(tab.Indicator, 999)

	local iconLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = iconText(icon),
		TextColor3 = currentTheme().Text,
		TextSize = 15,
		Font = Library._defaultFontBold,
		Size = UDim2.new(0, 18, 0, 18),
		Position = UDim2.new(0, 14, 0.5, -9),
		TextXAlignment = Enum.TextXAlignment.Center,
	}, tab.Button)

	local titleLabel = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = tab.Name,
		TextColor3 = currentTheme().Text,
		TextSize = 13,
		Font = Library._defaultFontBold,
		Size = UDim2.new(1, -50, 1, 0),
		Position = UDim2.new(0, 36, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, tab.Button)

	tab.Page = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Visible = false,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = currentTheme().Accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, self.Content)
	makePadding(tab.Page, 12, 12, 12, 12)
	makeListLayout(tab.Page, 10)

	bindHoverButton(self, tab.Button, currentTheme().Button, currentTheme().ButtonHover, currentTheme().ButtonPressed)

	connect(self, tab.Button.MouseButton1Click, function()
		self:setTab(tab.Name)
	end)

	bindTheme(self, function(theme)
		tab.Button.BackgroundColor3 = (self._currentTab == tab) and theme.ButtonPressed or theme.Button
		tab.Indicator.BackgroundColor3 = theme.Accent
		iconLabel.TextColor3 = theme.Text
		titleLabel.TextColor3 = theme.Text
		tab.Page.ScrollBarImageColor3 = theme.Accent
		makeStroke(tab.Button, theme.Border, 0.72, 1)
	end)

	self._tabs[name] = tab
	table.insert(self._tabOrder, tab)
	self:_reflowTabs()

	if not self._currentTab then
		self:setTab(name)
	end

	return tab
end

function Library.window(options)
	options = options or {}
	if typeof(options) == "string" then
		options = { title = options }
	end

	local win = setmetatable({}, Window)
	win.Options = {
		title = options.title or "PyStyle UI",
		subtitle = options.subtitle or "Roblox Python-like GUI",
		size = options.size or Vector2.new(700, 500),
		theme = options.theme or Library._activeThemeName,
		icon = options.icon or Library.icons.code,
		sidebarTitle = options.sidebarTitle or "PAGES",
	}
	win._tabs = {}
	win._tabOrder = {}
	win._currentTab = nil
	win._visible = true
	win._destroyed = false
	win._notifications = {}
	win._config = {}
	win._themeHooks = {}
	win._connections = {}
	win._localKeyBinds = {}
	win._signals = {
		onClose = createSignal(),
		onShow = createSignal(),
		onHide = createSignal(),
		onTabChanged = createSignal(),
	}
	win._themeSignal = createSignal()

	win:_create()

	if Library._themes[win.Options.theme] then
		Library._activeThemeName = win.Options.theme
		win:_applyTheme()
	end

	table.insert(Library._openWindows, win)
	return win
end

Library.new = Library.window
Library.createWindow = Library.window
Library.Window = Library.window
Library.MakeWindow = Library.window
Library.Open = Library.window

function Library.theme(name)
	if Library._themes[name] then
		Library._activeThemeName = name
		for _, fn in ipairs(Library._themeListeners) do
			task.spawn(fn, name)
		end
		for _, w in ipairs(Library._openWindows) do
			if w and w._applyTheme then
				w:_applyTheme()
			end
		end
		return true
	end
	return false
end

function Library.registerTheme(name, data)
	if typeof(name) ~= "string" or typeof(data) ~= "table" then
		return false
	end
	Library._themes[name] = merge(Library._themes[name] or {}, data)
	return true
end

function Library.listThemes()
	local out = {}
	for k in pairs(Library._themes) do
		table.insert(out, k)
	end
	table.sort(out)
	return out
end

function Library.onThemeChanged(fn)
	table.insert(Library._themeListeners, fn)
	return fn
end

function Library.applyAccent(color)
	local theme = currentTheme()
	theme.Accent = safeColor(color)
	for _, fn in ipairs(Library._themeListeners) do
		task.spawn(fn, Library._activeThemeName)
	end
	for _, w in ipairs(Library._openWindows) do
		if w and w._applyTheme then
			w:_applyTheme()
		end
	end
end

function Library.setDebug(state)
	Library._debug = state and true or false
end

function Library.getTheme(name)
	return Library._themes[name]
end

function Library.exportTheme(name)
	return jsonEncode(Library._themes[name] or {})
end

function Library.importTheme(name, raw)
	local decoded = jsonDecode(raw)
	if decoded then
		Library._themes[name] = decoded
		return true
	end
	return false
end

function Library.destroyAll()
	for i = #Library._openWindows, 1, -1 do
		local w = Library._openWindows[i]
		if w and w.Destroy then
			w:Destroy()
		end
	end
	table.clear(Library._openWindows)
	disconnectAll(Library._connections)
end

function Library.stats()
	return {
		windows = #Library._openWindows,
		instances = #Library._instances,
		connections = #Library._connections,
		theme = Library._activeThemeName,
		version = Library.Version,
	}
end

function Library.bindKey(key, callback)
	local bind = { Key = key, Callback = callback }
	table.insert(Library._globalKeyBinds, bind)
	return bind
end

function Library.clearGlobalKeyBinds()
	table.clear(Library._globalKeyBinds)
end

function Library.quickStart(options)
	local ui = Library.window(options)
	local main = ui:tab("Main", Library.icons.home)
	return ui, main
end

function Library.demo()
	local ui = Library.window({
		title = "PyStyle Demo",
		subtitle = "Black + Blue + Icons",
		theme = "BlackBlue",
		size = Vector2.new(760, 540),
		icon = Library.icons.code,
	})

	local main = ui:tab("Main", Library.icons.home)
	local settings = ui:tab("Settings", Library.icons.settings)

	local sec1 = main:section("Basics", Library.icons.code)
	sec1:label("Welcome to the clean Python-style Roblox GUI.")
	sec1:button(Library.icons.play .. " Run", function() print("Run") end)
	sec1:toggle("Enabled", true, function(v) print(v) end)
	sec1:slider("Speed", 0, 100, 45, function(v) print(v) end, { integer = true })
	sec1:textbox("Name", "type here", function(t) print(t) end)
	sec1:dropdown("Mode", { "Easy", "Normal", "Hard" }, function(v) print(v) end)
	sec1:keybind("Open/Close", Enum.KeyCode.RightShift, function() ui:toggle() end)
	sec1:colorpicker("Accent", Color3.fromRGB(26, 120, 255), function(c) print(c) end)

	local sec2 = settings:section("About", Library.icons.info)
	sec2:info("Version", Library.Version)
	sec2:divider()
	sec2:label("Themes")
	sec2:button("Use BlackBlue", function() ui:setTheme("BlackBlue") end)
	sec2:button("Use Pythonic", function() ui:setTheme("Pythonic") end)
	sec2:button("Use Light", function() ui:setTheme("Light") end)

	ui:notify("Loaded", "Demo ready", 2)
	return ui
end

return Library
