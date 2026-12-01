--!nocheck
--[[
	Zirex Mini UI - Vex-style glass shell (black & white)
	Launcher - tabs - smooth Gen2-like slider - click/ripple feel - no color gradients on buttons

	local Z = loadstring(game:HttpGet(".../ZirexMiniUi.luau"))()
	local W = Z:CreateWindow({ Title = "Zirex Hub", Subtitle = "Mini" })
	local T = W:AddTab("Main")
	local S = T:AddSection("Test")
	S:AddToggle({ Title = "On", Default = false, Callback = print })
	S:AddSlider({ Title = "Value", Min = 0, Max = 100, Default = 50, Callback = print })
]]

local VERSION = "2.1.0-vex"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer
if not LP then
	repeat task.wait() until Players.LocalPlayer
	LP = Players.LocalPlayer
end
local ICON = 89144595093267

-- Vex-like B&W theme (no accent rainbow)
local T = {
	accent = Color3.fromRGB(245, 245, 245),
	accentDark = Color3.fromRGB(160, 160, 160),
	bg = Color3.fromRGB(12, 12, 12),
	row = Color3.fromRGB(22, 22, 22),
	field = Color3.fromRGB(34, 34, 34),
	stroke = Color3.fromRGB(70, 70, 70),
	text = Color3.fromRGB(245, 245, 245),
	sub = Color3.fromRGB(140, 140, 140),
	switchOff = Color3.fromRGB(55, 55, 55),
	onAccent = Color3.fromRGB(12, 12, 12),
}

local FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local MED = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local POP = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local Library = { Version = VERSION, Windows = {}, Accent = T.accent }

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
		pcall(function()
			gui.Parent = CoreGui
			ok = gui.Parent ~= nil
		end)
	end
	if not ok then
		pcall(function()
			local pg = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
			gui.Parent = pg
		end)
	end
	if not gui.Parent then
		warn("[Zirex Mini] Could not parent ScreenGui")
	end
end

local function tw(o, info, goal)
	TweenService:Create(o, info or FAST, goal):Play()
end

local function corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = p
end

local function stroke(p, color, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = color or T.stroke
	s.Thickness = th or 1
	s.Transparency = tr or 0.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

local function gloss(parent, radius)
	local g = Instance.new("Frame")
	g.Name = "Gloss"
	g.Size = UDim2.new(1, 0, 0.48, 0)
	g.BackgroundColor3 = Color3.new(1, 1, 1)
	g.BackgroundTransparency = 0
	g.BorderSizePixel = 0
	g.Active = false
	g.ZIndex = (parent.ZIndex or 1) + 1
	g.Parent = parent
	corner(g, radius or 10)
	local gr = Instance.new("UIGradient")
	gr.Rotation = 90
	gr.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.88),
		NumberSequenceKeypoint.new(0.55, 0.97),
		NumberSequenceKeypoint.new(1, 1),
	})
	gr.Parent = g
end

local function pad(p, l, t, r, b)
	local u = Instance.new("UIPadding")
	u.PaddingLeft = UDim.new(0, l or 0)
	u.PaddingTop = UDim.new(0, t or 0)
	u.PaddingRight = UDim.new(0, r or 0)
	u.PaddingBottom = UDim.new(0, b or 0)
	u.Parent = p
end

local function list(p, gap)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, gap or 8)
	l.Parent = p
	return l
end

local function pulse(btn)
	local sc = btn:FindFirstChildOfClass("UIScale")
	if not sc then sc = Instance.new("UIScale"); sc.Parent = btn end
	sc.Scale = 0.93
	tw(sc, POP, { Scale = 1 })
end

-- soft ripple on press
local function ripple(parent, pos)
	local r = Instance.new("Frame")
	r.BackgroundColor3 = Color3.new(1, 1, 1)
	r.BackgroundTransparency = 0.75
	r.Size = UDim2.fromOffset(0, 0)
	r.AnchorPoint = Vector2.new(0.5, 0.5)
	r.Position = pos or UDim2.fromScale(0.5, 0.5)
	r.ZIndex = 10
	r.Parent = parent
	corner(r, 999)
	tw(r, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(120, 120),
		BackgroundTransparency = 1,
	})
	task.delay(0.42, function() r:Destroy() end)
end

function Library:SetAccent(c)
	if typeof(c) == "Color3" then
		self.Accent = c
		T.accent = c
	end
end

function Library:Notify(o)
	o = o or {}
	local host = self._notify
	if not host then return end
	local card = Instance.new("Frame")
	card.BackgroundColor3 = T.row
	card.BackgroundTransparency = 0.08
	card.Size = UDim2.fromOffset(260, 56)
	card.Parent = host
	corner(card, 12)
	stroke(card, T.stroke, 1, 0.4)
	gloss(card, 12)
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Position = UDim2.fromOffset(12, 8)
	tl.Size = UDim2.new(1, -24, 0, 18)
	tl.Font = Enum.Font.GothamBold
	tl.TextSize = 13
	tl.TextColor3 = T.text
	tl.TextXAlignment = Enum.TextXAlignment.Left
	tl.Text = tostring(o.Title or "Zirex Hub")
	tl.Parent = card
	local bd = Instance.new("TextLabel")
	bd.BackgroundTransparency = 1
	bd.Position = UDim2.fromOffset(12, 28)
	bd.Size = UDim2.new(1, -24, 0, 18)
	bd.Font = Enum.Font.Gotham
	bd.TextSize = 12
	bd.TextColor3 = T.sub
	bd.TextXAlignment = Enum.TextXAlignment.Left
	bd.Text = tostring(o.Content or "")
	bd.Parent = card
	task.delay(tonumber(o.Duration) or 3, function()
		if card.Parent then
			tw(card, FAST, { BackgroundTransparency = 1 })
			task.wait(0.15)
			card:Destroy()
		end
	end)
end

function Library:CreateWindow(o)
	o = o or {}
	local title = tostring(o.Title or "Zirex Hub")
	local subtitle = tostring(o.Subtitle or "Mini - Vex glass")
	local iconId = tonumber(o.Icon) or ICON
	if o.Accent then self:SetAccent(o.Accent) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "ZirexMini_" .. HttpService:GenerateGUID(false):gsub("%W", "")
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 12000
	gui.Enabled = true
	protect(gui)
	if not gui.Parent then error("[Zirex Mini] ScreenGui parent failed", 0) end

	local notify = Instance.new("Frame")
	notify.BackgroundTransparency = 1
	notify.AnchorPoint = Vector2.new(1, 0)
	notify.Position = UDim2.new(1, -14, 0, 14)
	notify.Size = UDim2.fromOffset(270, 400)
	notify.Parent = gui
	list(notify, 8)
	self._notify = notify

	-- launcher
	local launcher = Instance.new("TextButton")
	launcher.AutoButtonColor = false
	launcher.Size = UDim2.fromOffset(50, 50)
	launcher.Position = UDim2.new(0, 16, 0.5, -25)
	launcher.BackgroundColor3 = T.bg
	launcher.BackgroundTransparency = 0.06
	launcher.Text = ""
	launcher.Visible = false
	launcher.ClipsDescendants = true
	launcher.Parent = gui
	corner(launcher, 14)
	stroke(launcher, T.stroke, 1, 0.35)
	gloss(launcher, 14)
	local li = Instance.new("ImageLabel")
	li.BackgroundTransparency = 1
	li.Size = UDim2.fromOffset(28, 28)
	li.Position = UDim2.fromOffset(11, 11)
	li.Image = "rbxassetid://" .. tostring(iconId)
	li.ScaleType = Enum.ScaleType.Fit
	li.Parent = launcher

	-- window
	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(0, 0)
	root.Position = UDim2.new(0.5, -240, 0.5, -175)
	root.BackgroundColor3 = T.bg
	root.BackgroundTransparency = 0.06
	root.ClipsDescendants = true
	root.Active = true
	root.Parent = gui
	corner(root, 14)
	stroke(root, T.stroke, 1, 0.3)
	gloss(root, 14)
	local rs = Instance.new("UIScale")
	rs.Scale = 0.92
	rs.Parent = root
	tw(root, MED, { Size = UDim2.fromOffset(480, 350) })
	tw(rs, POP, { Scale = 1 })

	-- header
	local top = Instance.new("Frame")
	top.BackgroundTransparency = 1
	top.Size = UDim2.new(1, 0, 0, 48)
	top.Parent = root

	local iconBg = Instance.new("Frame")
	iconBg.Size = UDim2.fromOffset(30, 30)
	iconBg.Position = UDim2.fromOffset(12, 9)
	iconBg.BackgroundColor3 = T.field
	iconBg.Parent = top
	corner(iconBg, 9)
	stroke(iconBg, T.stroke, 1, 0.45)
	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(22, 22)
	icon.Position = UDim2.fromOffset(4, 4)
	icon.Image = "rbxassetid://" .. tostring(iconId)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = iconBg

	local titleL = Instance.new("TextLabel")
	titleL.BackgroundTransparency = 1
	titleL.Position = UDim2.fromOffset(50, 8)
	titleL.Size = UDim2.new(1, -120, 0, 17)
	titleL.Font = Enum.Font.GothamBold
	titleL.TextSize = 14
	titleL.TextColor3 = T.text
	titleL.TextXAlignment = Enum.TextXAlignment.Left
	titleL.Text = title
	titleL.Parent = top

	local subL = Instance.new("TextLabel")
	subL.BackgroundTransparency = 1
	subL.Position = UDim2.fromOffset(50, 26)
	subL.Size = UDim2.new(1, -120, 0, 14)
	subL.Font = Enum.Font.Gotham
	subL.TextSize = 11
	subL.TextColor3 = T.sub
	subL.TextXAlignment = Enum.TextXAlignment.Left
	subL.Text = subtitle
	subL.Parent = top

	local function topBtn(x, label)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(28, 28)
		b.Position = UDim2.new(1, x, 0, 10)
		b.BackgroundColor3 = T.field
		b.Text = label
		b.TextColor3 = T.text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.AutoButtonColor = false
		b.ClipsDescendants = true
		b.Parent = top
		corner(b, 8)
		stroke(b, T.stroke, 1, 0.5)
		return b
	end
	local minBtn = topBtn(-68, "-")
	local closeBtn = topBtn(-36, "x")

	-- drag
	local drag, d0, p0
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, d0, p0 = true, i.Position, root.Position
		end
	end)
	top.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - d0
			root.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
		end
	end)

	local side = Instance.new("Frame")
	side.BackgroundColor3 = T.row
	side.BackgroundTransparency = 0.15
	side.Position = UDim2.fromOffset(10, 52)
	side.Size = UDim2.new(0, 112, 1, -62)
	side.Parent = root
	corner(side, 12)
	stroke(side, T.stroke, 1, 0.55)
	gloss(side, 12)
	pad(side, 6, 6, 6, 6)
	list(side, 5)

	local content = Instance.new("ScrollingFrame")
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Position = UDim2.fromOffset(130, 52)
	content.Size = UDim2.new(1, -140, 1, -62)
	content.ScrollBarThickness = 3
	content.ScrollBarImageColor3 = T.accent
	content.CanvasSize = UDim2.new()
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = root
	pad(content, 2, 2, 6, 10)
	list(content, 10)

	local Window = { Gui = gui, Root = root, _tabs = {}, _open = true }

	local function setOpen(open)
		Window._open = open
		if open then
			launcher.Visible = false
			root.Visible = true
			rs.Scale = 0.9
			root.Size = UDim2.fromOffset(0, 0)
			tw(root, MED, { Size = UDim2.fromOffset(480, 350) })
			tw(rs, POP, { Scale = 1 })
		else
			tw(rs, FAST, { Scale = 0.88 })
			local a = TweenService:Create(root, FAST, { Size = UDim2.fromOffset(0, 0) })
			a:Play()
			a.Completed:Connect(function()
				root.Visible = false
				launcher.Visible = true
			end)
		end
	end

	minBtn.MouseButton1Click:Connect(function() pulse(minBtn); ripple(minBtn); setOpen(false) end)
	launcher.MouseButton1Click:Connect(function() pulse(launcher); setOpen(true) end)
	closeBtn.MouseButton1Click:Connect(function()
		pulse(closeBtn)
		tw(rs, FAST, { Scale = 0.8 })
		task.delay(0.18, function() gui:Destroy() end)
	end)

	function Window:Notify(opts) Library:Notify(opts) end

	function Window:AddTab(nameOrOpts)
		local name = type(nameOrOpts) == "table" and tostring(nameOrOpts.Title or "Tab") or tostring(nameOrOpts or "Tab")
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 30)
		btn.BackgroundColor3 = T.field
		btn.BackgroundTransparency = 0.55
		btn.Text = "  " .. name
		btn.TextColor3 = T.text
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 12
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.AutoButtonColor = false
		btn.ClipsDescendants = true
		btn.Parent = side
		corner(btn, 8)
		Instance.new("UIScale", btn)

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
			end
			page.Visible = true
			tw(btn, FAST, { BackgroundTransparency = 0.05 })
			pulse(btn)
			ripple(btn)
		end
		btn.MouseButton1Click:Connect(select)
		table.insert(Window._tabs, tab)
		if #Window._tabs == 1 then select() end

		function tab:AddSection(secName)
			secName = type(secName) == "table" and (secName.Name or secName.Title) or secName or "Section"
			local box = Instance.new("Frame")
			box.BackgroundColor3 = T.row
			box.BackgroundTransparency = 0.12
			box.Size = UDim2.new(1, 0, 0, 0)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.Parent = page
			corner(box, 12)
			stroke(box, T.stroke, 1, 0.5)
			gloss(box, 12)
			pad(box, 12, 10, 12, 12)
			list(box, 8)

			local head = Instance.new("TextLabel")
			head.BackgroundTransparency = 1
			head.Size = UDim2.new(1, 0, 0, 14)
			head.Font = Enum.Font.GothamBold
			head.TextSize = 10
			head.TextColor3 = T.sub
			head.TextXAlignment = Enum.TextXAlignment.Left
			head.Text = string.upper(tostring(secName))
			head.Parent = box

			local Section = {}

			function Section:AddToggle(opts)
				opts = opts or {}
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 30)
				row.Parent = box
				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Size = UDim2.new(1, -52, 1, 0)
				lab.Font = Enum.Font.Gotham
				lab.TextSize = 13
				lab.TextColor3 = T.text
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = tostring(opts.Title or "Toggle")
				lab.Parent = row
				local state = opts.Default == true or opts.CurrentValue == true
				local sw = Instance.new("TextButton")
				sw.Size = UDim2.fromOffset(44, 24)
				sw.Position = UDim2.new(1, -44, 0.5, -12)
				sw.BackgroundColor3 = state and T.accent or T.switchOff
				sw.Text = ""
				sw.AutoButtonColor = false
				sw.ClipsDescendants = true
				sw.Parent = row
				corner(sw, 12)
				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(18, 18)
				knob.BackgroundColor3 = state and T.onAccent or T.text
				knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
				knob.Parent = sw
				corner(knob, 9)
				local function set(v, silent)
					state = not not v
					tw(sw, FAST, { BackgroundColor3 = state and T.accent or T.switchOff })
					tw(knob, POP, {
						Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
						BackgroundColor3 = state and T.onAccent or T.text,
					})
					if not silent and opts.Callback then pcall(opts.Callback, state) end
				end
				sw.MouseButton1Click:Connect(function()
					ripple(sw)
					set(not state)
				end)
				return { Set = set, Value = function() return state end }
			end

			function Section:AddSlider(opts)
				-- Rayfield Gen2-style slider (full feature set)
				-- opts: Title/Name, Range or Min/Max, Increment, Suffix,
				--       CurrentValue/Default, Flag, Callback
				opts = opts or {}
				local min = tonumber(opts.Min) or (type(opts.Range) == "table" and tonumber(opts.Range[1])) or 0
				local max = tonumber(opts.Max) or (type(opts.Range) == "table" and tonumber(opts.Range[2])) or 100
				if max <= min then max = min + 1 end
				local step = tonumber(opts.Increment or opts.Step)
				if step and step <= 0 then step = nil end
				local suffix = tostring(opts.Suffix or opts.suffix or "")
				local flag = opts.Flag or opts.flag
				local value = tonumber(opts.CurrentValue or opts.Default or opts.Value)
				if value == nil then value = min end
				value = math.clamp(value, min, max)
				if step then
					value = math.floor((value - min) / step + 0.5) * step + min
					value = math.clamp(value, min, max)
				end

				local row = Instance.new("Frame")
				row.Name = "Slider"
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 52)
				row.Parent = box

				local lab = Instance.new("TextLabel")
				lab.BackgroundTransparency = 1
				lab.Size = UDim2.new(1, -72, 0, 16)
				lab.Font = Enum.Font.Gotham
				lab.TextSize = 13
				lab.TextColor3 = T.text
				lab.TextXAlignment = Enum.TextXAlignment.Left
				lab.Text = tostring(opts.Title or opts.Name or "Slider")
				lab.Parent = row

				local valL = Instance.new("TextLabel")
				valL.BackgroundTransparency = 1
				valL.Size = UDim2.fromOffset(68, 16)
				valL.Position = UDim2.new(1, -68, 0, 0)
				valL.Font = Enum.Font.GothamMedium
				valL.TextSize = 12
				valL.TextColor3 = T.sub
				valL.TextXAlignment = Enum.TextXAlignment.Right
				valL.Parent = row

				-- hit area (taller for easy finger track like Gen2)
				local hit = Instance.new("TextButton")
				hit.Name = "Hit"
				hit.BackgroundTransparency = 1
				hit.Text = ""
				hit.AutoButtonColor = false
				hit.Size = UDim2.new(1, 0, 0, 28)
				hit.Position = UDim2.fromOffset(0, 20)
				hit.ZIndex = 2
				hit.Parent = row

				local track = Instance.new("Frame")
				track.Name = "Track"
				track.Size = UDim2.new(1, 0, 0, 8)
				track.Position = UDim2.fromOffset(0, 10)
				track.BackgroundColor3 = T.field
				track.ZIndex = 2
				track.Parent = hit
				corner(track, 4)

				local fill = Instance.new("Frame")
				fill.Name = "Fill"
				fill.BackgroundColor3 = T.accent
				fill.BorderSizePixel = 0
				fill.Size = UDim2.new(0, 0, 1, 0)
				fill.ZIndex = 3
				fill.Parent = track
				corner(fill, 4)

				local knob = Instance.new("Frame")
				knob.Name = "Knob"
				knob.Size = UDim2.fromOffset(18, 18)
				knob.AnchorPoint = Vector2.new(0.5, 0.5)
				knob.Position = UDim2.new(0, 0, 0.5, 0)
				knob.BackgroundColor3 = T.text
				knob.ZIndex = 4
				knob.Parent = track
				corner(knob, 9)
				stroke(knob, T.stroke, 1, 0.25)
				local ks = Instance.new("UIScale")
				ks.Parent = knob

				local function decimals()
					if not step then return 0 end
					local s = tostring(step)
					local dot = s:find("%.")
					return dot and (#s - dot) or 0
				end

				local function format(v)
					local d = decimals()
					local text
					if d > 0 then
						text = string.format("%." .. d .. "f", v)
					else
						text = tostring(math.floor(v + 1e-9))
					end
					if suffix ~= "" then
						return text .. " " .. suffix
					end
					return text
				end

				local function visual(a, animate)
					a = math.clamp(a, 0, 1)
					if animate then
						tw(fill, FAST, { Size = UDim2.new(a, 0, 1, 0) })
						tw(knob, FAST, { Position = UDim2.new(a, 0, 0.5, 0) })
					else
						fill.Size = UDim2.new(a, 0, 1, 0)
						knob.Position = UDim2.new(a, 0, 0.5, 0)
					end
				end

				local function apply(v, dragging, silent)
					v = math.clamp(tonumber(v) or min, min, max)
					-- Gen2: no snap while dragging; snap when released / Set()
					if not dragging and step then
						v = math.floor((v - min) / step + 0.5) * step + min
						v = math.clamp(v, min, max)
					end
					local changed = v ~= value
					value = v
					visual((value - min) / (max - min), not dragging)
					valL.Text = format(value)
					if flag then
						Library._flags = Library._flags or {}
						Library._flags[flag] = value
					end
					if changed and not silent and opts.Callback then
						pcall(opts.Callback, value)
					end
				end

				-- AbsolutePosition continuous track (Gen2 feel)
				local function fromPointer(x)
					local abs = track.AbsolutePosition.X
					local w = math.max(track.AbsoluteSize.X, 1)
					local a = math.clamp((x - abs) / w, 0, 1)
					apply(min + a * (max - min), true, false)
				end

				apply(value, false, true) -- initial silent

				local sliding = false
				local function begin(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1
						and input.UserInputType ~= Enum.UserInputType.Touch then
						return
					end
					sliding = true
					tw(ks, POP, { Scale = 1.3 })
					fromPointer(input.Position.X)
				end
				local function finish(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1
						and input.UserInputType ~= Enum.UserInputType.Touch then
						return
					end
					if not sliding then return end
					sliding = false
					tw(ks, POP, { Scale = 1 })
					apply(value, false, false) -- snap + final callback
				end

				hit.InputBegan:Connect(begin)
				track.InputBegan:Connect(begin)
				knob.InputBegan:Connect(begin)
				UserInputService.InputEnded:Connect(finish)
				UserInputService.InputChanged:Connect(function(input)
					if not sliding then return end
					if input.UserInputType == Enum.UserInputType.MouseMovement
						or input.UserInputType == Enum.UserInputType.Touch then
						fromPointer(input.Position.X)
					end
				end)

				-- optional mouse wheel over row (desktop Gen2 convenience)
				pcall(function()
					hit.MouseWheelForward:Connect(function()
						local s = step or (max - min) / 100
						apply(value + s, false)
					end)
					hit.MouseWheelBackward:Connect(function()
						local s = step or (max - min) / 100
						apply(value - s, false)
					end)
				end)

				return {
					Set = function(v) apply(v, false, false) end,
					SetSilent = function(v) apply(v, false, true) end,
					Value = function() return value end,
					Flag = flag,
				}
			end

			-- solid B&W button (no gradient)
			function Section:AddButton(opts)
				opts = opts or {}
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 32)
				b.BackgroundColor3 = T.accent
				b.Text = tostring(opts.Title or "Button")
				b.TextColor3 = T.onAccent
				b.Font = Enum.Font.GothamBold
				b.TextSize = 12
				b.AutoButtonColor = false
				b.ClipsDescendants = true
				b.Parent = box
				corner(b, 9)
				-- subtle gloss only, not a color gradient
				gloss(b, 9)
				local sc = Instance.new("UIScale")
				sc.Parent = b
				b.MouseButton1Click:Connect(function()
					sc.Scale = 0.94
					tw(sc, POP, { Scale = 1 })
					ripple(b)
					if opts.Callback then pcall(opts.Callback) end
				end)
				return b
			end

			function Section:AddButtons(items)
				items = items or {}
				local row = Instance.new("Frame")
				row.BackgroundTransparency = 1
				row.Size = UDim2.new(1, 0, 0, 32)
				row.Parent = box
				local lay = Instance.new("UIListLayout")
				lay.FillDirection = Enum.FillDirection.Horizontal
				lay.Padding = UDim.new(0, 8)
				lay.Parent = row
				local n = math.max(#items, 1)
				for _, opts in ipairs(items) do
					local b = Instance.new("TextButton")
					b.Size = UDim2.new(1 / n, -math.floor(8 * (n - 1) / n), 1, 0)
					b.BackgroundColor3 = T.accent
					b.Text = tostring(opts.Title or "Button")
					b.TextColor3 = T.onAccent
					b.Font = Enum.Font.GothamBold
					b.TextSize = 12
					b.AutoButtonColor = false
					b.ClipsDescendants = true
					b.Parent = row
					corner(b, 9)
					gloss(b, 9)
					local sc = Instance.new("UIScale")
					sc.Parent = b
					b.MouseButton1Click:Connect(function()
						sc.Scale = 0.94
						tw(sc, POP, { Scale = 1 })
						ripple(b)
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
				lab.TextColor3 = T.sub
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
		self:Notify({ Title = "Zirex Hub", Content = "Vex glass mini - " .. VERSION, Duration = 2.5 })
	end)
	return Window
end


print("[Zirex Mini] Library loaded " .. VERSION)
return Library
