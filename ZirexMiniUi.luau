--!nocheck
--[[
	Zirex Hub MiniUi (Lite / executor-safe)
	Pure Gui — no 3D blur, no writefile, no getcustomasset.

	local ZirexHub = loadstring(game:HttpGet(".../ZirexMiniUi.luau"))()
	local Window = ZirexHub:CreateWindow({ Title = "Zirex Hub", Icon = 89144595093267 })
	local Tab = Window:AddTab({ Title = "Main" })
	local Sec = Tab:AddSection("Test")
	Sec:AddToggle({ Title = "On", Default = true, Callback = print })
]]

local VERSION = "1.2.0-lite"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local DEFAULT_ICON = 89144595093267
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local BG = Color3.fromRGB(14, 14, 18)
local PANEL = Color3.fromRGB(22, 22, 28)
local TRACK = Color3.fromRGB(48, 48, 56)

local Library = {
	Version = VERSION,
	Windows = {},
	Accent = WHITE,
	Settings = { Blur = false, Theme = "Dark" },
	Unloaded = false,
}

local function protect(gui)
	pcall(function()
		if gethui then gui.Parent = gethui() return end
	end)
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(gui) end
	end)
	pcall(function()
		if not gui.Parent then gui.Parent = CoreGui end
	end)
	if not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function stroke(parent, tr, color)
	local s = Instance.new("UIStroke")
	s.Color = color or WHITE
	s.Transparency = tr == nil and 0.82 or tr
	s.Thickness = 1
	s.Parent = parent
	return s
end

local function padding(parent, l, t, r, b)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, l or 0)
	p.PaddingTop = UDim.new(0, t or 0)
	p.PaddingRight = UDim.new(0, r or 0)
	p.PaddingBottom = UDim.new(0, b or 0)
	p.Parent = parent
	return p
end

local function listLayout(parent, pad, dir)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, pad or 8)
	if dir then l.FillDirection = dir end
	l.Parent = parent
	return l
end

function Library:SetAccent(c)
	if typeof(c) == "Color3" then self.Accent = c end
end

function Library:SetBlur()
	self.Settings.Blur = false
end

function Library:Notify(o)
	o = o or {}
	local host = self._notifyHost
	if not host or not host.Parent then return end
	local card = Instance.new("Frame")
	card.BackgroundColor3 = PANEL
	card.BackgroundTransparency = 0.08
	card.Size = UDim2.fromOffset(270, 62)
	card.Parent = host
	corner(card, 12)
	stroke(card, 0.8)
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(12, 8)
	title.Size = UDim2.new(1, -24, 0, 20)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextColor3 = WHITE
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = tostring(o.Title or "Zirex Hub")
	title.Parent = card
	local body = Instance.new("TextLabel")
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(12, 30)
	body.Size = UDim2.new(1, -24, 0, 22)
	body.Font = Enum.Font.Gotham
	body.TextSize = 12
	body.TextColor3 = Color3.fromRGB(190, 190, 200)
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextTruncate = Enum.TextTruncate.AtEnd
	body.Text = tostring(o.Content or o.Text or "")
	body.Parent = card
	task.delay(tonumber(o.Duration) or 3, function()
		if card and card.Parent then card:Destroy() end
	end)
end

function Library:Destroy()
	self.Unloaded = true
	for _, w in ipairs(self.Windows) do
		pcall(function() if w.Gui then w.Gui:Destroy() end end)
	end
	table.clear(self.Windows)
	if self._rootGui then pcall(function() self._rootGui:Destroy() end) self._rootGui = nil end
end

function Library:CreateWindow(o)
	o = o or {}
	local title = tostring(o.Title or o.Name or "Zirex Hub")
	local subtitle = tostring(o.Subtitle or o.SubTitle or "")
	local iconId = tonumber(o.Icon or o.showIcon) or DEFAULT_ICON
	if o.Accent then self:SetAccent(o.Accent) else self:SetAccent(WHITE) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ZirexHub_" .. HttpService:GenerateGUID(false):gsub("-", "")
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 10000
	protect(gui)
	self._rootGui = gui

	local notifyHost = Instance.new("Frame")
	notifyHost.Name = "Notifies"
	notifyHost.BackgroundTransparency = 1
	notifyHost.AnchorPoint = Vector2.new(1, 0)
	notifyHost.Position = UDim2.new(1, -16, 0, 16)
	notifyHost.Size = UDim2.fromOffset(280, 400)
	notifyHost.Parent = gui
	listLayout(notifyHost, 8)
	self._notifyHost = notifyHost

	local root = Instance.new("Frame")
	root.Name = "Window"
	root.Size = UDim2.fromOffset(540, 360)
	root.Position = UDim2.new(0.5, -270, 0.5, -180)
	root.BackgroundColor3 = BG
	root.BackgroundTransparency = 0.05
	root.Active = true
	root.ClipsDescendants = true
	root.Parent = gui
	corner(root, 16)
	stroke(root, 0.75)

	local top = Instance.new("Frame")
	top.Name = "Top"
	top.BackgroundTransparency = 1
	top.Size = UDim2.new(1, 0, 0, 50)
	top.Parent = root

	local iconBg = Instance.new("Frame")
	iconBg.Size = UDim2.fromOffset(32, 32)
	iconBg.Position = UDim2.fromOffset(12, 9)
	iconBg.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	iconBg.Parent = top
	corner(iconBg, 8)
	stroke(iconBg, 0.7)

	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(24, 24)
	icon.Position = UDim2.fromOffset(4, 4)
	icon.Image = "rbxassetid://" .. tostring(iconId)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = iconBg

	local titleL = Instance.new("TextLabel")
	titleL.BackgroundTransparency = 1
	titleL.Position = UDim2.fromOffset(52, 8)
	titleL.Size = UDim2.new(1, -120, 0, 18)
	titleL.Font = Enum.Font.GothamBold
	titleL.TextSize = 15
	titleL.TextColor3 = WHITE
	titleL.TextXAlignment = Enum.TextXAlignment.Left
	titleL.Text = title
	titleL.Parent = top

	local subL = Instance.new("TextLabel")
	subL.BackgroundTransparency = 1
	subL.Position = UDim2.fromOffset(52, 28)
	subL.Size = UDim2.new(1, -120, 0, 14)
	subL.Font = Enum.Font.Gotham
	subL.TextSize = 11
	subL.TextColor3 = Color3.fromRGB(150, 150, 160)
	subL.TextXAlignment = Enum.TextXAlignment.Left
	subL.Text = subtitle
	subL.Parent = top

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -40, 0, 11)
	closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	closeBtn.Text = "x"
	closeBtn.TextColor3 = WHITE
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 16
	closeBtn.Parent = top
	corner(closeBtn, 8)

	local dragging, dragStart, startPos
	top.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = root.Position
		end
	end)
	top.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)

	local side = Instance.new("Frame")
	side.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	side.BackgroundTransparency = 0.25
	side.Position = UDim2.fromOffset(10, 54)
	side.Size = UDim2.new(0, 132, 1, -64)
	side.Parent = root
	corner(side, 12)
	stroke(side, 0.85)
	padding(side, 8, 8, 8, 8)
	listLayout(side, 6)

	local content = Instance.new("ScrollingFrame")
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Position = UDim2.fromOffset(152, 54)
	content.Size = UDim2.new(1, -164, 1, -64)
	content.ScrollBarThickness = 3
	content.ScrollBarImageColor3 = WHITE
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = root
	padding(content, 2, 2, 6, 10)
	listLayout(content, 10)

	local Window = {
		Title = title,
		Gui = gui,
		Root = root,
		Visible = true,
		_tabs = {},
	}

	closeBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
		Window.Visible = false
	end)

	function Window:Notify(opts)
		Library:Notify(opts)
	end

	function Window:Dialog(opts)
		opts = opts or {}
		Library:Notify({ Title = opts.Title or "Zirex Hub", Content = opts.Content or "", Duration = 3 })
		for _, b in ipairs(opts.Buttons or {}) do
			if b.Callback then pcall(b.Callback) end
		end
	end

	function Window:Destroy()
		if gui then gui:Destroy() end
	end

	function Window:AddTab(a, b)
		local opts = type(a) == "table" and a or { Title = a, Icon = b }
		local name = tostring(opts.Title or opts.Name or "Tab")

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
		btn.BackgroundTransparency = 0.35
		btn.Text = "  " .. name
		btn.TextColor3 = WHITE
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 13
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Parent = side
		corner(btn, 8)

		local page = Instance.new("Frame")
		page.BackgroundTransparency = 1
		page.Size = UDim2.new(1, 0, 0, 0)
		page.AutomaticSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = content
		listLayout(page, 10)

		local tab = { Name = name, Button = btn, Page = page }

		local function selectTab()
			for _, t in ipairs(Window._tabs) do
				t.Page.Visible = false
				t.Button.BackgroundTransparency = 0.35
			end
			page.Visible = true
			btn.BackgroundTransparency = 0
		end
		btn.MouseButton1Click:Connect(selectTab)
		table.insert(Window._tabs, tab)
		if #Window._tabs == 1 then selectTab() end

		function tab:AddSection(nameOrOpts)
			local secName = type(nameOrOpts) == "table" and tostring(nameOrOpts.Name or nameOrOpts.Title or "Section") or tostring(nameOrOpts or "Section")
			local box = Instance.new("Frame")
			box.BackgroundColor3 = PANEL
			box.BackgroundTransparency = 0.15
			box.Size = UDim2.new(1, 0, 0, 0)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.Parent = page
			corner(box, 12)
			stroke(box, 0.88)
			padding(box, 12, 10, 12, 12)
			listLayout(box, 8)

			local head = Instance.new("TextLabel")
			head.BackgroundTransparency = 1
			head.Size = UDim2.new(1, 0, 0, 16)
			head.Font = Enum.Font.GothamBold
			head.TextSize = 11
			head.TextColor3 = Color3.fromRGB(160, 160, 170)
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.Text = string.upper(secName)
			head.Parent = box

			local Section = {}

			function Section:AddToggle(opts)
				opts = opts or {}
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 32)
				row.Parent = box
				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Size = UDim2.new(1, -56, 1, 0)
				lab.Font = Enum.Font.Gotham
				lab.TextSize = 13
				lab.TextColor3 = WHITE
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = tostring(opts.Title or opts.Name or "Toggle")
				lab.Parent = row
				local state = opts.Default == true or opts.CurrentValue == true or opts.Value == true
				local sw = Instance.new("TextButton")
				sw.Size = UDim2.fromOffset(46, 24)
				sw.Position = UDim2.new(1, -46, 0.5, -12)
				sw.BackgroundColor3 = state and Library.Accent or TRACK
				sw.Text = ""
				sw.Parent = row
				corner(sw, 12)
				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(18, 18)
				knob.BackgroundColor3 = state and BLACK or WHITE
				knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
				knob.Parent = sw
				corner(knob, 9)
				local function set(v, silent)
					state = v and true or false
					sw.BackgroundColor3 = state and Library.Accent or TRACK
					knob.BackgroundColor3 = state and BLACK or WHITE
					knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
					if not silent and opts.Callback then pcall(opts.Callback, state) end
				end
				sw.MouseButton1Click:Connect(function() set(not state) end)
				return { Set = set, Value = function() return state end }
			end

			function Section:AddSlider(opts)
				opts = opts or {}
				local min = tonumber(opts.Min) or (opts.Range and opts.Range[1]) or 0
				local max = tonumber(opts.Max) or (opts.Range and opts.Range[2]) or 100
				if max <= min then max = min + 1 end
				local value = math.clamp(tonumber(opts.Default or opts.CurrentValue) or min, min, max)
				local step = tonumber(opts.Increment or opts.Step)
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 46)
				row.Parent = box
				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Size = UDim2.new(1, -48, 0, 16)
				lab.Font = Enum.Font.Gotham
				lab.TextSize = 13
				lab.TextColor3 = WHITE
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = tostring(opts.Title or opts.Name or "Slider")
				lab.Parent = row
				local valL = Instance.new("TextLabel")
				valL.BackgroundTransparency = 1
				valL.Size = UDim2.fromOffset(44, 16)
				valL.Position = UDim2.new(1, -44, 0, 0)
				valL.Font = Enum.Font.GothamMedium
				valL.TextSize = 12
				valL.TextColor3 = Color3.fromRGB(200, 200, 210)
				valL.TextXAlignment = Enum.TextXAlignment.Right
				valL.Text = tostring(value)
				valL.Parent = row
				local track = Instance.new("Frame")
				track.Size = UDim2.new(1, 0, 0, 6)
				track.Position = UDim2.fromOffset(0, 28)
				track.BackgroundColor3 = TRACK
				track.Parent = row
				corner(track, 3)
				local fill = Instance.new("Frame")
				fill.BackgroundColor3 = Library.Accent
				fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
				fill.Parent = track
				corner(fill, 3)
				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(14, 14)
				knob.AnchorPoint = Vector2.new(0.5, 0.5)
				knob.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
				knob.BackgroundColor3 = WHITE
				knob.Parent = track
				corner(knob, 7)
				local function apply(v, silent)
					v = math.clamp(tonumber(v) or min, min, max)
					if step and step > 0 then
						v = math.floor((v - min) / step + 0.5) * step + min
						v = math.clamp(v, min, max)
					end
					value = v
					local a = (value - min) / (max - min)
					fill.Size = UDim2.new(a, 0, 1, 0)
					knob.Position = UDim2.new(a, 0, 0.5, 0)
					valL.Text = tostring(math.floor(value * 100 + 0.5) / 100)
					if not silent and opts.Callback then pcall(opts.Callback, value) end
				end
				local function fromX(x)
					local abs = track.AbsolutePosition.X
					local w = math.max(track.AbsoluteSize.X, 1)
					apply(min + math.clamp((x - abs) / w, 0, 1) * (max - min))
				end
				local sliding = false
				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						sliding = true
						fromX(input.Position.X)
					end
				end)
				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						sliding = false
					end
				end)
				UserInputService.InputChanged:Connect(function(input)
					if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						fromX(input.Position.X)
					end
				end)
				return { Set = function(v) apply(v) end, Value = function() return value end }
			end

			function Section:AddButton(opts)
				opts = opts or {}
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 34)
				b.BackgroundColor3 = Library.Accent
				b.Text = tostring(opts.Title or opts.Name or "Button")
				b.TextColor3 = BLACK
				b.Font = Enum.Font.GothamBold
				b.TextSize = 13
				b.Parent = box
				corner(b, 10)
				b.MouseButton1Click:Connect(function()
					if opts.Callback then pcall(opts.Callback) end
				end)
				return b
			end

			function Section:AddButtons(items)
				items = items or {}
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 34)
				row.Parent = box
				local lay = Instance.new("UIListLayout")
				lay.FillDirection = Enum.FillDirection.Horizontal
				lay.Padding = UDim.new(0, 8)
				lay.Parent = row
				local n = math.max(#items, 1)
				for _, opts in ipairs(items) do
					local b = Instance.new("TextButton")
					b.Size = UDim2.new(1 / n, -math.floor(8 * (n - 1) / n), 1, 0)
					b.BackgroundColor3 = Library.Accent
					b.Text = tostring(opts.Title or "Button")
					b.TextColor3 = BLACK
					b.Font = Enum.Font.GothamBold
					b.TextSize = 12
					b.Parent = row
					corner(b, 10)
					b.MouseButton1Click:Connect(function()
						if opts.Callback then pcall(opts.Callback) end
					end)
				end
			end

			function Section:AddParagraph(opts)
				opts = opts or {}
				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Size = UDim2.new(1, 0, 0, 0)
				lab.AutomaticSize = Enum.AutomaticSize.Y
				lab.Font = Enum.Font.Gotham
				lab.TextSize = 12
				lab.TextColor3 = Color3.fromRGB(180, 180, 190)
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.TextWrapped = true
				lab.Text = tostring(opts.Content or opts.Text or opts.Title or "")
				lab.Parent = box
				return lab
			end

			return Section
		end

		return tab
	end

	table.insert(self.Windows, Window)
	task.defer(function()
		Library:Notify({ Title = "Zirex Hub", Content = "Lite UI loaded · " .. VERSION, Duration = 3 })
	end)
	return Window
end

return Library
