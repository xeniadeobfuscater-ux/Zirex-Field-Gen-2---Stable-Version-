--!nocheck
--[[
	Zirex Mini UI - Vex Duels style (black / clear glass)
	Top tabs - row toggles - Gen2 slider - soft springs

	local Z = loadstring(game:HttpGet(".../ZirexMiniUi.luau"))()
	local W = Z:CreateWindow({ Title = "Zirex Hub", Subtitle = "discord" })
]]

local VERSION = "2.4.0-liquid-vex"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
if not LP then
	repeat task.wait() until Players.LocalPlayer
	LP = Players.LocalPlayer
end

local ICON = 89144595093267

local C = {
	bg = Color3.fromRGB(18, 18, 20),
	bgGlass = Color3.fromRGB(28, 28, 32),
	row = Color3.fromRGB(32, 32, 36),
	rowHover = Color3.fromRGB(40, 40, 46),
	field = Color3.fromRGB(48, 48, 54),
	stroke = Color3.fromRGB(255, 255, 255),
	text = Color3.fromRGB(245, 245, 245),
	sub = Color3.fromRGB(140, 140, 148),
	accent = Color3.fromRGB(255, 255, 255),
	onDark = Color3.fromRGB(18, 18, 20),
	tabOn = Color3.fromRGB(255, 255, 255),
	tabOff = Color3.fromRGB(255, 255, 255),
	switchOff = Color3.fromRGB(60, 60, 68),
	switchOn = Color3.fromRGB(255, 255, 255),
}

local FAST = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SPRING = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SOFT = TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local Library = { Version = VERSION, Windows = {}, Accent = C.accent, _flags = {} }

local function protect(gui)
	local ok = false
	pcall(function()
		if typeof(gethui) == "function" then
			gui.Parent = gethui()
			ok = gui.Parent ~= nil
		end
	end)
	if not ok then
		pcall(function()
			if syn and syn.protect_gui then syn.protect_gui(gui) end
			gui.Parent = CoreGui
			ok = gui.Parent ~= nil
		end)
	end
	if not ok then
		pcall(function() gui.Parent = CoreGui end)
	end
	if not gui.Parent then
		pcall(function()
			gui.Parent = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
		end)
	end
end

local function tw(o, info, goal)
	local t = TweenService:Create(o, info or FAST, goal)
	t:Play()
	return t
end

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = p
	return c
end

local function stroke(p, tr, th)
	local s = Instance.new("UIStroke")
	s.Color = C.stroke
	s.Transparency = tr == nil and 0.86 or tr
	s.Thickness = th or 1
	s.Parent = p
	return s
end

local function pad(p, l, t, r, b)
	local u = Instance.new("UIPadding")
	u.PaddingLeft = UDim.new(0, l or 0)
	u.PaddingTop = UDim.new(0, t or 0)
	u.PaddingRight = UDim.new(0, r or 0)
	u.PaddingBottom = UDim.new(0, b or 0)
	u.Parent = p
end

local function list(p, gap, horiz)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, gap or 6)
	if horiz then
		l.FillDirection = Enum.FillDirection.Horizontal
		l.VerticalAlignment = Enum.VerticalAlignment.Center
	end
	l.Parent = p
	return l
end

local function gloss(parent, radius)
	-- liquid-glass top sheen
	local g = Instance.new("Frame")
	g.Name = "Gloss"
	g.BackgroundColor3 = Color3.new(1, 1, 1)
	g.BorderSizePixel = 0
	g.Size = UDim2.new(1, 0, 0.55, 0)
	g.Active = false
	g.ZIndex = (parent.ZIndex or 1)
	g.Parent = parent
	corner(g, radius or 14)
	local gr = Instance.new("UIGradient")
	gr.Rotation = 90
	gr.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.72),
		NumberSequenceKeypoint.new(0.35, 0.9),
		NumberSequenceKeypoint.new(1, 1),
	})
	gr.Parent = g
	-- soft bottom fade edge (liquid depth)
	local edge = Instance.new("Frame")
	edge.Name = "GlassEdge"
	edge.BackgroundColor3 = Color3.new(1, 1, 1)
	edge.BorderSizePixel = 0
	edge.AnchorPoint = Vector2.new(0, 1)
	edge.Position = UDim2.fromScale(0, 1)
	edge.Size = UDim2.new(1, 0, 0.28, 0)
	edge.Active = false
	edge.ZIndex = (parent.ZIndex or 1)
	edge.Parent = parent
	corner(edge, radius or 14)
	local eg = Instance.new("UIGradient")
	eg.Rotation = 90
	eg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.94),
	})
	eg.Parent = edge
end

-- Vex-style press: scale + white flash (B&W gradient pill)
local function vexPress(btn)
	local sc = btn:FindFirstChildOfClass("UIScale")
	if not sc then
		sc = Instance.new("UIScale")
		sc.Parent = btn
	end
	sc.Scale = 0.94
	tw(sc, SPRING, { Scale = 1 })
	local flash = Instance.new("Frame")
	flash.Name = "VexFlash"
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 0.55
	flash.Size = UDim2.fromScale(1, 1)
	flash.ZIndex = (btn.ZIndex or 1) + 2
	flash.Active = false
	flash.Parent = btn
	corner(flash, 12)
	tw(flash, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	})
	task.delay(0.3, function()
		if flash.Parent then flash:Destroy() end
	end)
end

local function bwGradient(btn)
	-- monochrome liquid gradient (not rainbow) - Vex/gears style reset
	local old = btn:FindFirstChild("BWGrad")
	if old then old:Destroy() end
	local gr = Instance.new("UIGradient")
	gr.Name = "BWGrad"
	gr.Rotation = 90
	gr.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(210, 210, 215)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 170, 178)),
	})
	gr.Parent = btn
	return gr
end

function Library:SetAccent(c)
	if typeof(c) == "Color3" then
		self.Accent = c
		C.accent = c
		C.switchOn = c
	end
end

function Library:Notify(o)
	o = o or {}
	local host = self._notify
	if not host then return end
	local card = Instance.new("Frame")
	card.BackgroundColor3 = C.bgGlass
	card.BackgroundTransparency = 0.12
	card.Size = UDim2.fromOffset(250, 54)
	card.Parent = host
	corner(card, 14)
	stroke(card, 0.82)
	gloss(card, 14)
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Position = UDim2.fromOffset(14, 8)
	tl.Size = UDim2.new(1, -28, 0, 18)
	tl.Font = Enum.Font.GothamBold
	tl.TextSize = 13
	tl.TextColor3 = C.text
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Text = tostring(o.Title or "Zirex Hub")
	tl.Parent = card
	local bd = Instance.new("TextLabel")
	bd.BackgroundTransparency = 1
	bd.Position = UDim2.fromOffset(14, 28)
	bd.Size = UDim2.new(1, -28, 0, 16)
	bd.Font = Enum.Font.Gotham
	bd.TextSize = 11
	bd.TextColor3 = C.sub
	bd.TextXAlignment = Enum.TextXAlignment.Left
	bd.Text = tostring(o.Content or "")
	bd.Parent = card
	task.delay(tonumber(o.Duration) or 3, function()
		if card.Parent then
			tw(card, FAST, { BackgroundTransparency = 1 })
			task.delay(0.16, function() card:Destroy() end)
		end
	end)
end

function Library:CreateWindow(o)
	o = o or {}
	local title = tostring(o.Title or "Zirex Hub")
	local subtitle = tostring(o.Subtitle or o.SubTitle or "")
	local iconId = tonumber(o.Icon) or ICON
	if o.Accent then self:SetAccent(o.Accent) end

	local W, H = 300, 420
	if o.Size and typeof(o.Size) == "Vector2" then
		W, H = o.Size.X, o.Size.Y
	elseif o.Width then
		W = tonumber(o.Width) or W
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ZirexMini_" .. HttpService:GenerateGUID(false):gsub("%W", "")
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 12000
	gui.Enabled = true
	protect(gui)
	if not gui.Parent then
		error("[Zirex Mini] ScreenGui parent failed", 0)
	end

	local notify = Instance.new("Frame")
	notify.BackgroundTransparency = 1
	notify.AnchorPoint = Vector2.new(1, 0)
	notify.Position = UDim2.new(1, -12, 0, 12)
	notify.Size = UDim2.fromOffset(260, 400)
	notify.Parent = gui
	list(notify, 8)
	self._notify = notify

	-- launcher pill
	local launcher = Instance.new("TextButton")
	launcher.AutoButtonColor = false
	launcher.Size = UDim2.fromOffset(48, 48)
	launcher.Position = UDim2.new(0, 14, 0.5, -24)
	launcher.BackgroundColor3 = C.bg
	launcher.BackgroundTransparency = 0.1
	launcher.Text = ""
	launcher.Visible = false
	launcher.ClipsDescendants = true
	launcher.Parent = gui
	corner(launcher, 14)
	stroke(launcher, 0.8)
	gloss(launcher, 14)
	local li = Instance.new("ImageLabel")
	li.BackgroundTransparency = 1
	li.Size = UDim2.fromOffset(26, 26)
	li.Position = UDim2.fromOffset(11, 11)
	li.Image = "rbxassetid://" .. tostring(iconId)
	li.ScaleType = Enum.ScaleType.Fit
	li.Parent = launcher

	-- main glass window
	local root = Instance.new("Frame")
	root.Name = "Window"
	root.Size = UDim2.fromOffset(0, 0)
	root.Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2)
	root.BackgroundColor3 = C.bg
	root.BackgroundTransparency = 0.38
	root.ClipsDescendants = true
	root.Active = true
	root.Parent = gui
	corner(root, 18)
	stroke(root, 0.68, 1.1)
	gloss(root, 18)
	local rs = Instance.new("UIScale")
	rs.Scale = 0.94
	rs.Parent = root
	tw(root, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(W, H),
	})
	tw(rs, SPRING, { Scale = 1 })

	-- header
	local top = Instance.new("Frame")
	top.BackgroundTransparency = 1
	top.Size = UDim2.new(1, 0, 0, 52)
	top.Parent = root

	local iconBg = Instance.new("Frame")
	iconBg.Size = UDim2.fromOffset(32, 32)
	iconBg.Position = UDim2.fromOffset(14, 10)
	iconBg.BackgroundColor3 = C.field
	iconBg.BackgroundTransparency = 0.2
	iconBg.Parent = top
	corner(iconBg, 10)
	stroke(iconBg, 0.85)
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(22, 22)
	icon.Position = UDim2.fromOffset(5, 5)
	icon.Image = "rbxassetid://" .. tostring(iconId)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = iconBg

	local titleL = Instance.new("TextLabel")
	titleL.BackgroundTransparency = 1
	titleL.Position = UDim2.fromOffset(54, 10)
	titleL.Size = UDim2.new(1, -120, 0, 18)
	titleL.Font = Enum.Font.GothamBold
	titleL.TextSize = 14
	titleL.TextColor3 = C.text
	titleL.TextXAlignment = Enum.TextXAlignment.Left
	titleL.Text = string.upper(title)
	titleL.Parent = top

	local subL = Instance.new("TextLabel")
	subL.BackgroundTransparency = 1
	subL.Position = UDim2.fromOffset(54, 28)
	subL.Size = UDim2.new(1, -120, 0, 14)
	subL.Font = Enum.Font.Gotham
	subL.TextSize = 11
	subL.TextColor3 = C.sub
	subL.TextXAlignment = Enum.TextXAlignment.Left
	subL.Text = subtitle
	subL.Parent = top

	local function chromeBtn(xOff, text)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(28, 28)
		b.Position = UDim2.new(1, xOff, 0, 12)
		b.BackgroundColor3 = C.field
		b.BackgroundTransparency = 0.35
		b.Text = text
		b.TextColor3 = C.text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.AutoButtonColor = false
		b.Parent = top
		corner(b, 14)
		stroke(b, 0.88)
		return b
	end
	local minBtn = chromeBtn(-68, "-")
	local closeBtn = chromeBtn(-34, "x")

	-- drag
	local dragging, d0, p0
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, d0, p0 = true, i.Position, root.Position
		end
	end)
	top.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - d0
			root.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
		end
	end)

	-- TOP TAB BAR (Vex style - horizontal pills)
	local tabBar = Instance.new("ScrollingFrame")
	tabBar.Name = "TabBar"
	tabBar.BackgroundTransparency = 1
	tabBar.BorderSizePixel = 0
	tabBar.Position = UDim2.fromOffset(12, 54)
	tabBar.Size = UDim2.new(1, -24, 0, 32)
	tabBar.ScrollBarThickness = 0
	tabBar.CanvasSize = UDim2.new()
	tabBar.ScrollingDirection = Enum.ScrollingDirection.X
	tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabBar.Parent = root
	local tabList = list(tabBar, 6, true)
	tabList.HorizontalAlignment = Enum.HorizontalAlignment.Left
	pad(tabBar, 0, 0, 0, 0)

	-- content
	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Position = UDim2.fromOffset(12, 92)
	content.Size = UDim2.new(1, -24, 1, -124)
	content.ScrollBarThickness = 3
	content.ScrollBarImageColor3 = C.accent
	content.ScrollBarImageTransparency = 0.5
	content.CanvasSize = UDim2.new()
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = root
	pad(content, 2, 2, 4, 8)
	list(content, 10)

	-- footer
	local foot = Instance.new("TextLabel")
	foot.BackgroundTransparency = 1
	foot.Position = UDim2.new(0, 14, 1, -26)
	foot.Size = UDim2.new(1, -28, 0, 18)
	foot.Font = Enum.Font.Gotham
	foot.TextSize = 10
	foot.TextColor3 = C.sub
	foot.TextXAlignment = Enum.TextXAlignment.Left
	foot.Text = "Zirex Mini  " .. VERSION
	foot.Parent = root

	local Window = { Gui = gui, Root = root, _tabs = {}, _open = true }

	local function setOpen(open)
		Window._open = open
		if open then
			launcher.Visible = false
			root.Visible = true
			rs.Scale = 0.94
			root.Size = UDim2.fromOffset(0, 0)
			tw(root, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(W, H),
			})
			tw(rs, SPRING, { Scale = 1 })
		else
			tw(rs, FAST, { Scale = 0.9 })
			local a = TweenService:Create(root, FAST, { Size = UDim2.fromOffset(0, 0) })
			a:Play()
			a.Completed:Connect(function()
				root.Visible = false
				launcher.Visible = true
			end)
		end
	end

	minBtn.MouseButton1Click:Connect(function() setOpen(false) end)
	launcher.MouseButton1Click:Connect(function() setOpen(true) end)
	closeBtn.MouseButton1Click:Connect(function()
		tw(rs, FAST, { Scale = 0.82 })
		task.delay(0.16, function() gui:Destroy() end)
	end)

	function Window:Notify(opts)
		Library:Notify(opts)
	end

	function Window:AddTab(nameOrOpts)
		local name = type(nameOrOpts) == "table" and tostring(nameOrOpts.Title or nameOrOpts.Name or "Tab")
			or tostring(nameOrOpts or "Tab")

		local btn = Instance.new("TextButton")
		btn.AutoButtonColor = false
		btn.Size = UDim2.fromOffset(0, 28)
		btn.AutomaticSize = Enum.AutomaticSize.X
		btn.BackgroundColor3 = C.field
		btn.BackgroundTransparency = 0.55
		btn.Text = "  " .. string.upper(name) .. "  "
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.TextColor3 = C.sub
		btn.Parent = tabBar
		corner(btn, 10)
		stroke(btn, 0.9)

		local page = Instance.new("Frame")
		page.BackgroundTransparency = 1
		page.Size = UDim2.new(1, 0, 0, 0)
		page.AutomaticSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = content
		list(page, 10)

		local tab = { Name = name, Button = btn, Page = page }

		local function select()
			for _, t in ipairs(Window._tabs) do
				t.Page.Visible = false
				tw(t.Button, FAST, { BackgroundTransparency = 0.55 })
				t.Button.TextColor3 = C.sub
			end
			page.Visible = true
			tw(btn, SOFT, { BackgroundTransparency = 0.05 })
			btn.TextColor3 = C.text
		end
		btn.MouseButton1Click:Connect(select)
		table.insert(Window._tabs, tab)
		if #Window._tabs == 1 then select() end

		function tab:AddSection(secName)
			secName = type(secName) == "table" and (secName.Name or secName.Title) or secName or "Section"

			local wrap = Instance.new("Frame")
			wrap.BackgroundTransparency = 1
			wrap.Size = UDim2.new(1, 0, 0, 0)
			wrap.AutomaticSize = Enum.AutomaticSize.Y
			wrap.Parent = page
			list(wrap, 6)

			local head = Instance.new("TextLabel")
			head.BackgroundTransparency = 1
			head.Size = UDim2.new(1, 0, 0, 16)
			head.Font = Enum.Font.GothamBold
			head.TextSize = 10
			head.TextColor3 = C.sub
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.Text = "  " .. string.upper(tostring(secName))
			head.Parent = wrap

			local box = Instance.new("Frame")
			box.BackgroundColor3 = C.bgGlass
			box.BackgroundTransparency = 0.45
			box.Size = UDim2.new(1, 0, 0, 0)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.Parent = wrap
			corner(box, 14)
			stroke(box, 0.88)
			pad(box, 10, 8, 10, 8)
			list(box, 4)

			local Section = {}

			-- Vex-style ROW toggle (iOS spring, not web checkbox)
			function Section:AddToggle(opts)
				opts = opts or {}
				local row = Instance.new("TextButton")
				row.AutoButtonColor = false
				row.BackgroundColor3 = C.row
				row.BackgroundTransparency = 0.55
				row.Size = UDim2.new(1, 0, 0, 40)
				row.Text = ""
				row.ClipsDescendants = true
				row.Parent = box
				corner(row, 12)

				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Position = UDim2.fromOffset(12, 0)
				lab.Size = UDim2.new(1, -70, 1, 0)
				lab.Font = Enum.Font.GothamMedium
				lab.TextSize = 13
				lab.TextColor3 = C.text
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = string.upper(tostring(opts.Title or opts.Name or "Toggle"))
				lab.Parent = row

				local state = opts.Default == true or opts.CurrentValue == true
				-- track
				local track = Instance.new("Frame")
				track.Size = UDim2.fromOffset(46, 26)
				track.Position = UDim2.new(1, -58, 0.5, -13)
				track.BackgroundColor3 = state and C.switchOn or C.switchOff
				track.Parent = row
				corner(track, 13)

				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(22, 22)
				knob.BackgroundColor3 = state and C.onDark or C.text
				knob.Position = state and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
				knob.Parent = track
				corner(knob, 11)
				local ks = Instance.new("UIScale")
				ks.Parent = knob

				local function set(v, silent)
					state = not not v
					-- springy native feel
					tw(track, SOFT, { BackgroundColor3 = state and C.switchOn or C.switchOff })
					tw(knob, SPRING, {
						Position = state and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11),
						BackgroundColor3 = state and C.onDark or C.text,
					})
					-- micro bounce
					ks.Scale = 0.86
					tw(ks, SPRING, { Scale = 1 })
					if opts.Flag then
						Library._flags[opts.Flag] = state
					end
					if not silent and opts.Callback then
						pcall(opts.Callback, state)
					end
				end

				row.MouseButton1Click:Connect(function()
					vexPress(row)
					set(not state)
				end)
				-- press dim
				row.MouseButton1Down:Connect(function()
					tw(row, FAST, { BackgroundTransparency = 0.2 })
				end)
				row.MouseButton1Up:Connect(function()
					tw(row, FAST, { BackgroundTransparency = 0.4 })
				end)

				return { Set = set, Value = function() return state end }
			end

			function Section:AddSlider(opts)
				--[[
					Rayfield Gen2-faithful slider (full behavior port):
					- range / increment / suffix / value / flag / callback
					- RenderStepped drag loop (_updateFromMouse)
					- snap via increment (same formula as Gen2)
					- hover track tint, held handle scale
					- end on InputEnded + WindowFocusReleased
					- Set / Value API
				]]
				opts = opts or {}
				local range = opts.Range or opts.range
				local min = tonumber(opts.Min) or (type(range) == "table" and tonumber(range[1])) or 0
				local max = tonumber(opts.Max) or (type(range) == "table" and tonumber(range[2])) or 100
				if min > max then min, max = max, min end
				if max <= min then max = min + 1 end
				local increment = tonumber(opts.Increment or opts.increment or opts.Step) or 1
				if increment <= 0 then increment = 1 end
				local suffix = tostring(opts.Suffix or opts.suffix or "")
				local flag = opts.Flag or opts.flag
				local callback = opts.Callback or opts.callback or function() end

				local function decimalsOf(inc)
					local d = 0
					while d < 6 do
						local e = inc * (10 ^ d)
						if math.abs(e - math.round(e)) < 1e-9 then break end
						d += 1
					end
					return d
				end
				local function snap(v)
					local g = min + math.round((v - min) / increment) * increment
					return math.clamp(g, min, max)
				end
				local function frac(v)
					return math.clamp((v - min) / (max - min), 0, 1)
				end

				local value = opts.Value or opts.value or opts.CurrentValue or opts.currentValue
				if value == nil then value = min end
				value = snap(tonumber(value) or min)
				local dec = decimalsOf(increment)

				local EXP = TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				local Q = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

				local row = Instance.new("Frame")
				row.Name = "Slider"
				row.BackgroundColor3 = C.row
				row.BackgroundTransparency = 0.55
				row.Size = UDim2.new(1, 0, 0, 58)
				row.Parent = box
				corner(row, 12)

				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Position = UDim2.fromOffset(12, 6)
				lab.Size = UDim2.new(1, -80, 0, 16)
				lab.Font = Enum.Font.GothamMedium
				lab.TextSize = 12
				lab.TextColor3 = C.text
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = string.upper(tostring(opts.Title or opts.Name or opts.name or "Slider"))
				lab.Parent = row

				local valL = Instance.new("TextLabel")
				valL.BackgroundTransparency = 1
				valL.Position = UDim2.new(1, -72, 0, 6)
				valL.Size = UDim2.fromOffset(60, 16)
				valL.Font = Enum.Font.GothamBold
				valL.TextSize = 12
				valL.TextColor3 = C.sub
				valL.TextXAlignment = Enum.TextXAlignment.Right
				valL.Parent = row

				-- track (Gen2-like bar)
				local track = Instance.new("Frame")
				track.Name = "Track"
				track.AnchorPoint = Vector2.new(0.5, 0.5)
				track.Position = UDim2.new(0.5, 0, 0, 40)
				track.Size = UDim2.new(1, -24, 0, 14)
				track.BackgroundColor3 = C.field
				track.BackgroundTransparency = 0.15
				track.BorderSizePixel = 0
				track.Parent = row
				corner(track, 13)

				local progress = Instance.new("Frame")
				progress.Name = "Progress"
				progress.AnchorPoint = Vector2.new(0, 0.5)
				progress.Position = UDim2.fromScale(0, 0.5)
				progress.Size = UDim2.fromScale(0, 1)
				progress.BackgroundColor3 = C.accent
				progress.BackgroundTransparency = 0.05
				progress.BorderSizePixel = 0
				progress.ZIndex = 2
				progress.Parent = track
				corner(progress, 13)
				local pGrad = Instance.new("UIGradient")
				pGrad.Rotation = 2
				pGrad.Offset = Vector2.new(0, 0.5)
				pGrad.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.85),
					NumberSequenceKeypoint.new(1, 0),
				})
				pGrad.Parent = progress

				local handle = Instance.new("Frame")
				handle.Name = "Handle"
				handle.AnchorPoint = Vector2.new(0.5, 0.5)
				handle.Position = UDim2.new(1, 0, 0.5, 0)
				handle.Size = UDim2.fromOffset(18, 18)
				handle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				handle.BorderSizePixel = 0
				handle.ZIndex = 5
				handle.Parent = progress
				corner(handle, 999)
				local handleStroke = Instance.new("UIStroke")
				handleStroke.Color = Color3.fromRGB(255, 255, 255)
				handleStroke.Transparency = 0.35
				handleStroke.Thickness = 1
				handleStroke.Parent = handle
				local hScale = Instance.new("UIScale")
				hScale.Parent = handle

				local interact = Instance.new("TextButton")
				interact.Name = "Interact"
				interact.BackgroundTransparency = 1
				interact.Size = UDim2.fromScale(1, 1)
				interact.Text = ""
				interact.TextTransparency = 1
				interact.ZIndex = 10
				interact.Parent = track

				local function format(v)
					local text = string.format("%." .. dec .. "f", v)
					if suffix ~= "" then return text .. " " .. suffix end
					return text
				end

				local function applyVisual(a, animate)
					a = math.clamp(a, 0, 1)
					if animate then
						tw(progress, Q, { Size = UDim2.new(a, 0, 1, 0) })
					else
						progress.Size = UDim2.new(a, 0, 1, 0)
					end
				end

				local dragging = false
				local dragConn
				local lastCallback = value

				local function setValue(v, skipCallback, animate)
					v = snap(tonumber(v) or min)
					value = v
					applyVisual(frac(value), animate ~= false and not dragging)
					valL.Text = format(value)
					if flag then Library._flags[flag] = value end
					if not skipCallback and value ~= lastCallback then
						lastCallback = value
						pcall(callback, value)
					elseif skipCallback then
						lastCallback = value
					end
				end

				local function updateFromMouse()
					local pos = UserInputService:GetMouseLocation()
					-- GetMouseLocation is screen space; AbsolutePosition is also screen with IgnoreGuiInset
					local abs = track.AbsolutePosition
					local w = math.max(track.AbsoluteSize.X, 1)
					-- prefer input from last touch if available via AbsolutePosition math on X only
					local x = pos.X
					local a = math.clamp((x - abs.X) / w, 0, 1)
					local raw = min + a * (max - min)
					-- while dragging Gen2 still snaps to increment each update
					setValue(raw, false, false)
				end

				local function endDrag()
					if not dragging then return end
					dragging = false
					if dragConn then
						dragConn:Disconnect()
						dragConn = nil
					end
					tw(hScale, SPRING, { Scale = 1 })
					tw(handleStroke, Q, { Transparency = 0.35 })
					setValue(value, false, true)
				end

				interact.InputBegan:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1
						and input.UserInputType ~= Enum.UserInputType.Touch then
						return
					end
					dragging = true
					tw(hScale, SPRING, { Scale = 1.2 })
					tw(handleStroke, Q, { Transparency = 0.1 })
					-- use event position for first sample (mobile accurate)
					local abs = track.AbsolutePosition
					local w = math.max(track.AbsoluteSize.X, 1)
					local a = math.clamp((input.Position.X - abs.X) / w, 0, 1)
					setValue(min + a * (max - min), false, false)
					if dragConn then dragConn:Disconnect() end
					dragConn = RunService.RenderStepped:Connect(function()
						if not dragging then
							if dragConn then dragConn:Disconnect() dragConn = nil end
							return
						end
						updateFromMouse()
					end)
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch then
						endDrag()
					end
				end)
				UserInputService.WindowFocusReleased:Connect(endDrag)

				row.MouseEnter:Connect(function()
					if dragging then return end
					tw(track, EXP, { BackgroundTransparency = 0 })
				end)
				row.MouseLeave:Connect(function()
					if dragging then return end
					tw(track, EXP, { BackgroundTransparency = 0.15 })
				end)

				setValue(value, true, false)

				return {
					Set = function(v) setValue(v, false, true) end,
					SetSilent = function(v) setValue(v, true, true) end,
					Value = function() return value end,
					Get = function() return value end,
					Flag = flag,
				}
			end

			function Section:AddButton(opts)
				opts = opts or {}
				local b = Instance.new("TextButton")
				b.AutoButtonColor = false
				b.Size = UDim2.new(1, 0, 0, 38)
				b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				b.BackgroundTransparency = 0.08
				b.Text = string.upper(tostring(opts.Title or "Button"))
				b.TextColor3 = Color3.fromRGB(18, 18, 20)
				b.Font = Enum.Font.GothamBold
				b.TextSize = 12
				b.ClipsDescendants = true
				b.Parent = box
				corner(b, 12)
				stroke(b, 0.75)
				bwGradient(b)
				local sc = Instance.new("UIScale")
				sc.Parent = b
				b.MouseButton1Down:Connect(function()
					tw(b, FAST, { BackgroundTransparency = 0.2 })
				end)
				b.MouseButton1Up:Connect(function()
					tw(b, FAST, { BackgroundTransparency = 0.08 })
				end)
				b.MouseButton1Click:Connect(function()
					vexPress(b)
					if opts.Callback then pcall(opts.Callback) end
				end)
				return b
			end

			function Section:AddButtons(items)
				items = items or {}
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 38)
				row.Parent = box
				local lay = Instance.new("UIListLayout")
				lay.FillDirection = Enum.FillDirection.Horizontal
				lay.Padding = UDim.new(0, 6)
				lay.Parent = row
				local n = math.max(#items, 1)
				for _, opts in ipairs(items) do
					local b = Instance.new("TextButton")
					b.AutoButtonColor = false
					b.Size = UDim2.new(1 / n, -math.floor(6 * (n - 1) / n), 1, 0)
					b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					b.BackgroundTransparency = 0.08
					b.Text = string.upper(tostring(opts.Title or "BTN"))
					b.TextColor3 = Color3.fromRGB(18, 18, 20)
					b.Font = Enum.Font.GothamBold
					b.TextSize = 11
					b.ClipsDescendants = true
					b.Parent = row
					corner(b, 12)
					stroke(b, 0.75)
					bwGradient(b)
					local sc = Instance.new("UIScale")
					sc.Parent = b
					b.MouseButton1Click:Connect(function()
						vexPress(b)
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
				lab.TextSize = 11
				lab.TextColor3 = C.sub
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.TextWrapped = true
				lab.Text = tostring(opts.Content or opts.Text or "")
				lab.Parent = box
				return lab
			end

			return Section
		end

		return tab
	end

	table.insert(self.Windows, Window)
	task.defer(function()
		self:Notify({ Title = "Zirex Hub", Content = "Vex-feel mini " .. VERSION, Duration = 2.2 })
	end)
	return Window
end

print("[Zirex Mini] Library loaded " .. VERSION)
return Library
