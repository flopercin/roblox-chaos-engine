local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RNG = Random.new()

local CONFIG = {
	PickInterval = 30,
	MinDuration = 60,
	MaxDuration = 240,
	RouletteShowSeconds = 0.25,
	RouletteSpinSeconds = 2.15,
	RouletteHoldSeconds = 2.0,
	RouletteHideSeconds = 0.25,
	HUDMaxVisible = 10,
	HUDEntryHeight = 34,
	Font = Enum.Font.Arcade,
}

local function getOrCreatePlayerGui()
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then return pg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local ChaosGui = Instance.new("ScreenGui")
ChaosGui.Name = "ChaosChallengeModeGui"
ChaosGui.IgnoreGuiInset = false
ChaosGui.ResetOnSpawn = false
ChaosGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ChaosGui.Parent = getOrCreatePlayerGui()

local WelcomeLabel = Instance.new("TextLabel")
WelcomeLabel.Name = "TelegramWatermark"
WelcomeLabel.AnchorPoint = Vector2.new(0.5, 0)
WelcomeLabel.Position = UDim2.new(0.5, 0, 0, 10)
WelcomeLabel.Size = UDim2.new(0, 400, 0, 30)
WelcomeLabel.BackgroundTransparency = 1
WelcomeLabel.Font = Enum.Font.Arcade
WelcomeLabel.TextSize = 16
WelcomeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
WelcomeLabel.Text = "https://t.me/MeowFlopr"
WelcomeLabel.ZIndex = 2000
WelcomeLabel.Parent = ChaosGui

local rainbowActive = true
task.spawn(function()
	local hue = 0
	while rainbowActive do
		hue = (hue + 1) % 360
		WelcomeLabel.TextColor3 = Color3.fromHSV(hue / 360, 0.8, 1)
		task.wait(0.02)
	end
end)

task.delay(5, function()
	rainbowActive = false
	local fadeTi = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local t = TweenService:Create(WelcomeLabel, fadeTi, { TextTransparency = 1 })
	t:Play()
	t.Completed:Connect(function()
		WelcomeLabel:Destroy()
	end)
end)

local function now()
	return os.clock()
end

local function clamp(x, a, b)
	if x < a then return a end
	if x > b then return b end
	return x
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function safeDestroy(inst)
	if inst and inst.Parent then
		inst:Destroy()
	end
end

local function setAllDescendantsTransparency(root, value)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = value
		elseif d:IsA("Decal") then
			d.Transparency = value
		elseif d:IsA("ParticleEmitter") then
			d.Transparency = NumberSequence.new(value)
		end
	end
end

local function setAllDescendantsCanCollide(root, canCollide)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = canCollide
		end
	end
end

local function getCharacter()
	return LocalPlayer.Character
end

local function getHumanoid(char)
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
end

local function getRoot(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
end

local function waitForCharacter()
	local char = getCharacter()
	if char and char.Parent then
		return char
	end
	return LocalPlayer.CharacterAdded:Wait()
end

local function waitForHumanoid(char)
	local hum = getHumanoid(char)
	if hum then return hum end
	return char:WaitForChild("Humanoid")
end

local function waitForRoot(char)
	local root = getRoot(char)
	if root then return root end
	return char:WaitForChild("HumanoidRootPart")
end

local function getOrCreatePlayerGui()
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then return pg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local ChaosGui = Instance.new("ScreenGui")
ChaosGui.Name = "ChaosChallengeModeGui"
ChaosGui.IgnoreGuiInset = false
ChaosGui.ResetOnSpawn = false
ChaosGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ChaosGui.Parent = getOrCreatePlayerGui()

local function makeShadow(parent, z, radius, transparency)
	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.BackgroundTransparency = 1
	shadow.Image = "rbxassetid://1316045217"
	shadow.ImageColor3 = Color3.new(0,0,0)
	shadow.ImageTransparency = transparency or 0.65
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(10,10,118,118)
	shadow.ZIndex = z
	shadow.Size = UDim2.new(1, 18, 1, 18)
	shadow.Position = UDim2.new(0, -9, 0, -9)
	shadow.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 16)
	c.Parent = shadow

	return shadow
end

local function tween(inst, ti, props)
	local t = TweenService:Create(inst, ti, props)
	t:Play()
	return t
end

local UI = {}

do
	local hud = Instance.new("Frame")
	hud.Name = "HUD"
	hud.AnchorPoint = Vector2.new(1, 0)
	hud.Position = UDim2.new(1, -16, 0, 16)
	hud.Size = UDim2.new(0, 320, 0, 420)
	hud.BackgroundTransparency = 1
	hud.Parent = ChaosGui
	UI.HUD = hud

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
	header.BackgroundTransparency = 0.05
	header.Parent = hud
	UI.HUDHeader = header

	makeShadow(header, 0, 16, 0.70)

	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(0, 16)
	hc.Parent = header

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 36, 52)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 22))
	})
	grad.Rotation = 90
	grad.Parent = header

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -12, 1, 0)
	title.Position = UDim2.new(0, 12, 0, 0)
	title.Font = CONFIG.Font
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(240, 240, 255)
	title.Text = "CHAOS MODE"
	title.Parent = header

	local sub = Instance.new("TextLabel")
	sub.Name = "Sub"
	sub.BackgroundTransparency = 1
	sub.Size = UDim2.new(1, -12, 0, 16)
	sub.Position = UDim2.new(0, 12, 1, -16)
	sub.Font = CONFIG.Font
	sub.TextSize = 12
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(170, 170, 190)
	sub.Text = "Active debuffs"
	sub.Parent = header

	local listClip = Instance.new("Frame")
	listClip.Name = "ListClip"
	listClip.BackgroundTransparency = 1
	listClip.ClipsDescendants = true
	listClip.Size = UDim2.new(1, 0, 1, -52)
	listClip.Position = UDim2.new(0, 0, 0, 52)
	listClip.Parent = hud
	UI.HUDListClip = listClip

	local list = Instance.new("Frame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, 0, 1, 0)
	list.Parent = listClip
	UI.HUDList = list

	local layout = Instance.new("UIListLayout")
	layout.Name = "Layout"
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = list
	UI.HUDLayout = layout
end

do
	local rouletteRoot = Instance.new("Frame")
	rouletteRoot.Name = "RouletteRoot"
	rouletteRoot.AnchorPoint = Vector2.new(0.5, 0.5)
	rouletteRoot.Position = UDim2.new(0.5, 0, 0.5, 0)
	rouletteRoot.Size = UDim2.new(0, 520, 0, 220)
	rouletteRoot.BackgroundTransparency = 1
	rouletteRoot.Visible = false
	rouletteRoot.Parent = ChaosGui
	UI.RouletteRoot = rouletteRoot

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.Size = UDim2.new(1, 0, 1, 0)
	panel.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
	panel.BackgroundTransparency = 0.05
	panel.Parent = rouletteRoot
	UI.RoulettePanel = panel

	makeShadow(panel, 0, 20, 0.65)

	local pc = Instance.new("UICorner")
	pc.CornerRadius = UDim.new(0, 20)
	pc.Parent = panel

	local pgrad = Instance.new("UIGradient")
	pgrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 44, 64)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 18))
	})
	pgrad.Rotation = 90
	pgrad.Parent = panel

	local hdr = Instance.new("TextLabel")
	hdr.Name = "Header"
	hdr.BackgroundTransparency = 1
	hdr.Size = UDim2.new(1, -24, 0, 30)
	hdr.Position = UDim2.new(0, 12, 0, 10)
	hdr.Font = CONFIG.Font
	hdr.TextSize = 16
	hdr.TextXAlignment = Enum.TextXAlignment.Left
	hdr.TextColor3 = Color3.fromRGB(240, 240, 255)
	hdr.Text = "ROLLING CHAOS..."
	hdr.Parent = panel
	UI.RouletteHeader = hdr

	local clip = Instance.new("Frame")
	clip.Name = "Clip"
	clip.AnchorPoint = Vector2.new(0.5, 0)
	clip.Position = UDim2.new(0.5, 0, 0, 52)
	clip.Size = UDim2.new(1, -24, 1, -76)
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.Parent = panel
	UI.RouletteClip = clip

	local band = Instance.new("Frame")
	band.Name = "Band"
	band.BackgroundTransparency = 1
	band.Size = UDim2.new(1, 0, 0, 1000)
	band.Position = UDim2.new(0, 0, 0, 0)
	band.Parent = clip
	UI.RouletteBand = band

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = band
	UI.RouletteBandLayout = list

	local marker = Instance.new("Frame")
	marker.Name = "Marker"
	marker.AnchorPoint = Vector2.new(0.5, 0.5)
	marker.Position = UDim2.new(0.5, 0, 0.5, 0)
	marker.Size = UDim2.new(1, 0, 0, 46)
	marker.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	marker.BackgroundTransparency = 0.92
	marker.Parent = clip
	UI.RouletteMarker = marker

	local mc = Instance.new("UICorner")
	mc.CornerRadius = UDim.new(0, 14)
	mc.Parent = marker

	local mgrad = Instance.new("UIGradient")
	mgrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 80)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 90, 140))
	})
	mgrad.Rotation = 0
	mgrad.Parent = marker
end

local function makeHudEntry()
	local row = Instance.new("Frame")
	row.Name = "Entry"
	row.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	row.BackgroundTransparency = 0.12
	row.Size = UDim2.new(1, 0, 0, CONFIG.HUDEntryHeight)
	row.ClipsDescendants = true

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = row

	makeShadow(row, 0, 12, 0.78)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 32, 48)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 22))
	})
	grad.Rotation = 90
	grad.Parent = row

	local name = Instance.new("TextLabel")
	name.Name = "Name"
	name.BackgroundTransparency = 1
	name.Position = UDim2.new(0, 12, 0, 0)
	name.Size = UDim2.new(1, -110, 1, 0)
	name.Font = CONFIG.Font
	name.TextSize = 14
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = Color3.fromRGB(235, 235, 250)
	name.Text = "Effect"
	name.Parent = row

	local time = Instance.new("TextLabel")
	time.Name = "Time"
	time.BackgroundTransparency = 1
	time.Position = UDim2.new(1, -92, 0, 0)
	time.Size = UDim2.new(0, 80, 1, 0)
	time.Font = CONFIG.Font
	time.TextSize = 14
	time.TextXAlignment = Enum.TextXAlignment.Right
	time.TextColor3 = Color3.fromRGB(180, 255, 190)
	time.Text = "0:00"
	time.Parent = row

	row.Size = UDim2.new(1, 0, 0, 0)
	row.BackgroundTransparency = 1
	return row
end

local function fmtTime(sec)
	sec = math.max(0, math.floor(sec + 0.5))
	local m = math.floor(sec / 60)
	local s = sec % 60
	return string.format("%d:%02d", m, s)
end

local Active = {}
local ActiveOrder = {}
local NextId = 0

local function addActive(id)
	table.insert(ActiveOrder, id)
end

local function removeActive(id)
	for i = #ActiveOrder, 1, -1 do
		if ActiveOrder[i] == id then
			table.remove(ActiveOrder, i)
			return
		end
	end
end

local function updateHudLayout()
	local shown = 0
	for _, id in ipairs(ActiveOrder) do
		local st = Active[id]
		if st and st.ui and st.ui.Parent then
			shown += 1
			st.ui.LayoutOrder = shown
			if shown <= CONFIG.HUDMaxVisible then
				st.ui.Visible = true
			else
				st.ui.Visible = false
			end
		end
	end
end

local function attachHud(id, displayName, durationSec)
	local row = makeHudEntry()
	row.Parent = UI.HUDList
	row.Name = "Entry_" .. tostring(id)

	local name = row:FindFirstChild("Name")
	local time = row:FindFirstChild("Time")
	if name then
		name.Text = displayName
	end
	if time then
		time.Text = fmtTime(durationSec)
	end

	local openTi = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tween(row, openTi, { Size = UDim2.new(1, 0, 0, CONFIG.HUDEntryHeight), BackgroundTransparency = 0.12 })

	return row
end

local function detachHud(row)
	if not row then return end
	local closeTi = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local t = tween(row, closeTi, { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1 })
	task.delay(0.20, function()
		safeDestroy(row)
	end)
	return t
end

local function showRoulette(chosenName, poolNames)
	UI.RouletteRoot.Visible = true
	UI.RouletteRoot.BackgroundTransparency = 1
	UI.RouletteRoot.Size = UDim2.new(0, 520, 0, 220)
	UI.RouletteRoot.Position = UDim2.new(0.5, 0, 0.5, 0)

	UI.RoulettePanel.BackgroundTransparency = 0.05
	UI.RoulettePanel.Size = UDim2.new(1, 0, 1, 0)

	for _, c in ipairs(UI.RouletteBand:GetChildren()) do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end

	local function makeRouletteCell(text)
		local cell = Instance.new("Frame")
		cell.Name = "Cell"
		cell.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		cell.BackgroundTransparency = 0.92
		cell.Size = UDim2.new(1, 0, 0, 46)

		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 14)
		cc.Parent = cell

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, -18, 1, 0)
		label.Position = UDim2.new(0, 9, 0, 0)
		label.Font = CONFIG.Font
		label.TextSize = 16
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextColor3 = Color3.fromRGB(245, 245, 255)
		label.Text = text
		label.Parent = cell

		return cell
	end

	local list = {}
	for _, n in ipairs(poolNames) do
		table.insert(list, n)
	end

	local chosenIndexInPool = 1
	for i, n in ipairs(list) do
		if n == chosenName then
			chosenIndexInPool = i
			break
		end
	end

	local cycles = 3
	local totalCells = #list * cycles + #list
	for i = 1, totalCells do
		local idx = ((i - 1) % #list) + 1
		local cell = makeRouletteCell(list[idx])
		cell.LayoutOrder = i
		cell.Parent = UI.RouletteBand
	end

	task.wait()

	local cellHeight = 46
	local padding = 8
	local step = cellHeight + padding

	local targetCell = #list * cycles + chosenIndexInPool
	local targetY = -((targetCell - 1) * step) + (UI.RouletteClip.AbsoluteSize.Y / 2) - (cellHeight / 2)

	UI.RouletteBand.Position = UDim2.new(0, 0, 0, 0)

	local showTi = TweenInfo.new(CONFIG.RouletteShowSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	UI.RoulettePanel.Size = UDim2.new(1, 0, 1, 0)
	UI.RoulettePanel.BackgroundTransparency = 0.05
	UI.RouletteRoot.Visible = true
	UI.RouletteRoot.Position = UDim2.new(0.5, 0, 0.5, 0)
	UI.RouletteRoot.Size = UDim2.new(0, 520, 0, 220)

	local spinTi = TweenInfo.new(CONFIG.RouletteSpinSeconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	tween(UI.RouletteBand, spinTi, { Position = UDim2.new(0, 0, 0, targetY) })

	task.delay(CONFIG.RouletteSpinSeconds, function()
		UI.RouletteHeader.Text = "CHAOS SELECTED"
	end)

	task.delay(CONFIG.RouletteSpinSeconds + CONFIG.RouletteHoldSeconds, function()
		local hideTi = TweenInfo.new(CONFIG.RouletteHideSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(UI.RoulettePanel, hideTi, { BackgroundTransparency = 1 })
		local tt = tween(UI.RouletteRoot, hideTi, { Size = UDim2.new(0, 520, 0, 200) })
		tt.Completed:Connect(function()
			UI.RouletteRoot.Visible = false
			UI.RouletteHeader.Text = "ROLLING CHAOS..."
		end)
	end)
end

local CleanupBin = Instance.new("Folder")
CleanupBin.Name = "ChaosChallengeMode_Local"
CleanupBin.Parent = workspace

local function newLocalPart(name, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color or Color3.fromRGB(255,255,255)
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = CleanupBin
	return p
end

local function getGroundY(rootPos)
	local origin = rootPos + Vector3.new(0, 4, 0)
	local dir = Vector3.new(0, -200, 0)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Blacklist
	rp.FilterDescendantsInstances = {CleanupBin, getCharacter()}
	local res = workspace:Raycast(origin, dir, rp)
	if res then
		return res.Position, res.Normal, res.Instance
	end
	return rootPos - Vector3.new(0, 3, 0), Vector3.new(0, 1, 0), nil
end

local function getBackpack()
	return LocalPlayer:FindFirstChildOfClass("Backpack")
end

local function getTools(container)
	local t = {}
	if not container then return t end
	for _, c in ipairs(container:GetChildren()) do
		if c:IsA("Tool") then
			table.insert(t, c)
		end
	end
	return t
end

local Runtime = {
	char = nil,
	hum = nil,
	root = nil,

	baseWalkSpeed = 16,
	baseJumpPower = nil,
	baseJumpHeight = nil,
	baseCameraMode = nil,
	baseFov = nil,
}

local function snapshotBase()
	local char = Runtime.char
	local hum = Runtime.hum
	if not char or not hum then return end
	Runtime.baseWalkSpeed = hum.WalkSpeed
	Runtime.baseJumpPower = hum.UseJumpPower and hum.JumpPower or nil
	Runtime.baseJumpHeight = (not hum.UseJumpPower) and hum.JumpHeight or nil
	Runtime.baseCameraMode = LocalPlayer.CameraMode
	Runtime.baseFov = Camera.FieldOfView
end

local function ensureCharacter()
	Runtime.char = waitForCharacter()
	Runtime.hum = waitForHumanoid(Runtime.char)
	Runtime.root = waitForRoot(Runtime.char)
	snapshotBase()
end

ensureCharacter()

LocalPlayer.CharacterAdded:Connect(function(char)
	Runtime.char = char
	Runtime.hum = waitForHumanoid(char)
	Runtime.root = waitForRoot(char)
	snapshotBase()
end)

local function newEffectState(displayName, duration)
	NextId += 1
	local id = NextId
	local st = {
		id = id,
		name = displayName,
		startTime = now(),
		duration = duration or 0,
		endTime = (duration and duration > 0) and (now() + duration) or now(),
		ended = false,
		conns = {},
		instances = {},
		tweens = {},
		heartbeat = nil,
		renderStepped = nil,
		inner = {},
		ui = nil,
	}
	return st
end

local function endEffect(st)
	if not st or st.ended then return end
	st.ended = true

	if st.heartbeat then
		st.heartbeat:Disconnect()
		st.heartbeat = nil
	end
	if st.renderStepped then
		st.renderStepped:Disconnect()
		st.renderStepped = nil
	end

	for _, c in ipairs(st.conns) do
		if c and c.Connected then
			c:Disconnect()
		end
	end
	st.conns = {}

	for _, tw in ipairs(st.tweens) do
		pcall(function() tw:Cancel() end)
	end
	st.tweens = {}

	for _, inst in ipairs(st.instances) do
		safeDestroy(inst)
	end
	st.instances = {}

	if st.ui then
		detachHud(st.ui)
		st.ui = nil
	end

	Active[st.id] = nil
	removeActive(st.id)
	updateHudLayout()
end

local function scheduleAutoEnd(st)
	if st.duration and st.duration > 0 then
		task.delay(st.duration, function()
			endEffect(st)
		end)
	end
end

local function startTimedEffect(displayName, duration, startFn)
	local st = newEffectState(displayName, duration)
	Active[st.id] = st
	addActive(st.id)
	st.ui = attachHud(st.id, displayName, duration)
	updateHudLayout()

	if startFn then
		local ok = pcall(function()
			startFn(st)
		end)
		if not ok then
			endEffect(st)
			return nil
		end
	end

	st.heartbeat = RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local remaining = st.endTime - now()
		if st.ui and st.ui.Parent then
			local timeLbl = st.ui:FindFirstChild("Time")
			if timeLbl and timeLbl:IsA("TextLabel") then
				timeLbl.Text = fmtTime(remaining)
				local t = clamp(remaining / duration, 0, 1)
				timeLbl.TextColor3 = Color3.fromRGB(
					math.floor(lerp(255, 180, t)),
					math.floor(lerp(90, 255, t)),
					math.floor(lerp(110, 190, t))
				)
			end
		end
	end)

	scheduleAutoEnd(st)
	return st
end

local function instantEvent(displayName, fn)
	local st = newEffectState(displayName, 0)
	local ok = pcall(function()
		fn(st)
	end)
	for _, inst in ipairs(st.instances) do
		safeDestroy(inst)
	end
	if not ok then
		return
	end
end

local function addInstance(st, inst)
	table.insert(st.instances, inst)
	return inst
end

local function addConn(st, conn)
	table.insert(st.conns, conn)
	return conn
end

local function addTween(st, tw)
	table.insert(st.tweens, tw)
	return tw
end

local function getMovementVector()
	local hum = Runtime.hum
	if not hum then return Vector3.zero end
	return hum.MoveDirection
end

local function pushImpulse(hum, root, horizontal, vertical)
	if not hum or not root then return end
	local v = Vector3.new(horizontal.X, vertical, horizontal.Z)
	root:ApplyImpulse(v * root.AssemblyMass)
end

local function ensureLightingEffect(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing and existing:IsA(className) then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = Lighting
	return inst
end

local function removeLightingEffectByName(name)
	local inst = Lighting:FindFirstChild(name)
	if inst then inst:Destroy() end
end

local function createFullscreenOverlay(name, color, transparency)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = color
	f.BackgroundTransparency = transparency
	f.Size = UDim2.new(1, 0, 1, 0)
	f.Position = UDim2.new(0, 0, 0, 0)
	f.BorderSizePixel = 0
	f.ZIndex = 1000
	f.Parent = ChaosGui
	return f
end

local function createCinematicBars()
	local top = Instance.new("Frame")
	top.Name = "CineTop"
	top.BackgroundColor3 = Color3.new(0,0,0)
	top.BackgroundTransparency = 1
	top.BorderSizePixel = 0
	top.Size = UDim2.new(1, 0, 0, 80)
	top.Position = UDim2.new(0, 0, 0, 0)
	top.ZIndex = 999
	top.Parent = ChaosGui

	local bottom = Instance.new("Frame")
	bottom.Name = "CineBottom"
	bottom.BackgroundColor3 = Color3.new(0,0,0)
	bottom.BackgroundTransparency = 1
	bottom.BorderSizePixel = 0
	bottom.Size = UDim2.new(1, 0, 0, 80)
	bottom.Position = UDim2.new(0, 0, 1, -80)
	bottom.ZIndex = 999
	bottom.Parent = ChaosGui

	return top, bottom
end

local Effects = {}

local function duration()
	return RNG:NextInteger(CONFIG.MinDuration, CONFIG.MaxDuration)
end

Effects[1] = { name = "Улитка", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	local prev = hum.WalkSpeed
	st.inner.prev = prev
	hum.WalkSpeed = 4
	addConn(st, Runtime.hum.Died:Connect(function() endEffect(st) end))
	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = prev
		end
	end
	addConn(st, LocalPlayer.CharacterAdded:Connect(function()
		task.defer(function()
			if st.ended then return end
			if Runtime.hum then
				Runtime.hum.WalkSpeed = 4
			end
		end)
	end))
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		if Runtime.hum then
			Runtime.hum.WalkSpeed = 4
		end
	end))
end }

Effects[2] = { name = "Гиперскорость", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	local prev = hum.WalkSpeed
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		if Runtime.hum then
			Runtime.hum.WalkSpeed = 60
		end
	end))
	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = prev
		end
	end
end }

Effects[3] = { name = "Лунная гравитация", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	if hum.UseJumpPower then
		local prev = hum.JumpPower
		addConn(st, RunService.Heartbeat:Connect(function()
			if st.ended then return end
			if Runtime.hum then
				Runtime.hum.JumpPower = prev * 2.5
			end
		end))
		st.inner.cleanup = function()
			if Runtime.hum then
				Runtime.hum.JumpPower = prev
			end
		end
	else
		local prev = hum.JumpHeight
		addConn(st, RunService.Heartbeat:Connect(function()
			if st.ended then return end
			if Runtime.hum then
				Runtime.hum.JumpHeight = prev * 2.5
			end
		end))
		st.inner.cleanup = function()
			if Runtime.hum then
				Runtime.hum.JumpHeight = prev
			end
		end
	end
end }

Effects[4] = { name = "Тяжелые ботинки", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	if hum.UseJumpPower then
		local prev = hum.JumpPower
		addConn(st, RunService.Heartbeat:Connect(function()
			if st.ended then return end
			if Runtime.hum then
				Runtime.hum.JumpPower = 0
			end
		end))
		st.inner.cleanup = function()
			if Runtime.hum then Runtime.hum.JumpPower = prev end
		end
	else
		local prev = hum.JumpHeight
		addConn(st, RunService.Heartbeat:Connect(function()
			if st.ended then return end
			if Runtime.hum then Runtime.hum.JumpHeight = 0 end
		end))
		st.inner.cleanup = function()
			if Runtime.hum then Runtime.hum.JumpHeight = prev end
		end
	end
end }

Effects[5] = { name = "Гололед", instant = false, run = function(st)
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then return end
	local att = Instance.new("Attachment")
	att.Name = "Ice_Att"
	att.Parent = root
	addInstance(st, att)

	local lv = Instance.new("LinearVelocity")
	lv.Name = "Ice_LinearVelocity"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = root
	addInstance(st, lv)

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local dir = hum.MoveDirection
		if dir.Magnitude > 0 then
			local vel = root.AssemblyLinearVelocity
			local desired = vel + (dir.Unit * 18)
			lv.VectorVelocity = Vector3.new(desired.X, vel.Y, desired.Z)
		else
			local vel = root.AssemblyLinearVelocity
			lv.VectorVelocity = Vector3.new(vel.X * 0.99, vel.Y, vel.Z * 0.99)
		end
	end))
end }

Effects[6] = { name = "Пьяная походка", instant = false, run = function(st)
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then return end
	addConn(st, RunService.Heartbeat:Connect(function() end))
	task.spawn(function()
		while not st.ended do
			if Runtime.root then
				local angle = RNG:NextNumber(0, math.pi * 2)
				local mag = RNG:NextNumber(8, 18)
				local v = Vector3.new(math.cos(angle), 0, math.sin(angle)) * mag
				Runtime.root:ApplyImpulse(v * Runtime.root.AssemblyMass)
			end
			task.wait(1)
		end
	end)
end }

Effects[7] = { name = "Принудительный присед", instant = false, run = function(st)
	task.spawn(function()
		while not st.ended do
			if Runtime.hum then
				Runtime.hum.Sit = true
			end
			task.wait(1.5)
		end
	end)
end }

Effects[8] = { name = "Инверсия управления", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	addConn(st, RunService.RenderStepped:Connect(function()
		if st.ended then return end
		if Runtime.hum then
			local d = Runtime.hum.MoveDirection
			if d.Magnitude > 0 then
				Runtime.hum:Move(-d, false)
			end
		end
	end))
end }

Effects[9] = { name = "Слепой прыжок", instant = false, run = function(st)
	local overlay = createFullscreenOverlay("BlindJumpOverlay", Color3.new(0,0,0), 1)
	addInstance(st, overlay)

	addConn(st, Runtime.hum.Jumping:Connect(function()
		if st.ended then return end
		overlay.BackgroundTransparency = 1
		local tiIn = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tiOut = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		addTween(st, tween(overlay, tiIn, { BackgroundTransparency = 0.1 }))
		task.delay(0.12, function()
			if st.ended then return end
			addTween(st, tween(overlay, tiOut, { BackgroundTransparency = 1 }))
		end)
	end))
end }

Effects[10] = { name = "Землетрясение", instant = false, run = function(st)
	addConn(st, RunService.RenderStepped:Connect(function()
		if st.ended then return end
		if Runtime.hum then
			local x = RNG:NextNumber(-1.2, 1.2)
			local y = RNG:NextNumber(-1.2, 1.2)
			local z = RNG:NextNumber(-1.2, 1.2)
			Runtime.hum.CameraOffset = Vector3.new(x, y, z)
		end
	end))
	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.CameraOffset = Vector3.zero
		end
	end
end }

Effects[11] = { name = "Локальный Ragdoll", instant = false, run = function(st)
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		if Runtime.hum then
			Runtime.hum.PlatformStand = true
		end
	end))

	task.spawn(function()
		while not st.ended do
			if Runtime.root then
				local angle = RNG:NextNumber(0, math.pi * 2)
				local mag = RNG:NextNumber(20, 40)
				local v = Vector3.new(math.cos(angle), RNG:NextNumber(0, 1), math.sin(angle)) * mag
				Runtime.root:ApplyImpulse(v * Runtime.root.AssemblyMass)
			end
			task.wait(0.35)
		end
	end)

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.PlatformStand = false
		end
	end
end }

Effects[12] = { name = "Вверх тормашками", instant = false, run = function(st)
	addConn(st, RunService.RenderStepped:Connect(function()
		if st.ended then return end
		Camera.CFrame = Camera.CFrame * CFrame.Angles(0, 0, math.pi)
	end))
end }

Effects[13] = { name = "Сайлент Хилл", instant = false, run = function(st)
	local prevFogEnd = Lighting.FogEnd
	local prevFogColor = Lighting.FogColor
	st.inner.prevFogEnd = prevFogEnd
	st.inner.prevFogColor = prevFogColor

	Lighting.FogEnd = 15
	Lighting.FogColor = Color3.fromRGB(130, 130, 140)

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		Lighting.FogEnd = 15
		Lighting.FogColor = Color3.fromRGB(130, 130, 140)
	end))

	st.inner.cleanup = function()
		Lighting.FogEnd = prevFogEnd
		Lighting.FogColor = prevFogColor
	end
end }
Effects[15] = { name = "Размытие", instant = false, run = function(st)
	local blur = ensureLightingEffect("BlurEffect", "Chaos_Blur")
	addInstance(st, blur)
	blur.Size = 24
	st.inner.cleanup = function()
		removeLightingEffectByName("Chaos_Blur")
	end
end }

Effects[16] = { name = "Матрица", instant = false, run = function(st)
	local cc = ensureLightingEffect("ColorCorrectionEffect", "Chaos_Matrix")
	addInstance(st, cc)
	cc.TintColor = Color3.fromRGB(80, 255, 120)
	cc.Saturation = 0.2
	cc.Contrast = 0.1
	st.inner.cleanup = function()
		removeLightingEffectByName("Chaos_Matrix")
	end
end }

Effects[17] = { name = "Нуар", instant = false, run = function(st)
	local cc = ensureLightingEffect("ColorCorrectionEffect", "Chaos_Noir")
	addInstance(st, cc)
	cc.Saturation = -1
	cc.Contrast = 0.05
	cc.Brightness = -0.05
	st.inner.cleanup = function()
		removeLightingEffectByName("Chaos_Noir")
	end
end }

Effects[18] = { name = "Стробоскоп", instant = false, run = function(st)
	local overlay = createFullscreenOverlay("StrobeOverlay", Color3.new(1,1,1), 1)
	addInstance(st, overlay)
	task.spawn(function()
		while not st.ended do
			overlay.BackgroundTransparency = 0.2
			task.wait(0.1)
			overlay.BackgroundTransparency = 1
			task.wait(0.1)
		end
	end)
end }

Effects[19] = { name = "Безумный зум", instant = false, run = function(st)
	local base = Runtime.baseFov or 70
	local targetMin, targetMax = 30, 120
	Camera.FieldOfView = base

	task.spawn(function()
		while not st.ended do
			local goal = RNG:NextNumber(targetMin, targetMax)
			local ti = TweenInfo.new(RNG:NextNumber(0.35, 0.85), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			addTween(st, tween(Camera, ti, { FieldOfView = goal }))
			task.wait(RNG:NextNumber(0.7, 1.4))
		end
	end)

	st.inner.cleanup = function()
		local ti = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tween(Camera, ti, { FieldOfView = base })
	end
end }

Effects[20] = { name = "Психоделика", instant = false, run = function(st)
	local cc = ensureLightingEffect("ColorCorrectionEffect", "Chaos_Psy")
	addInstance(st, cc)
	cc.Saturation = 0.35
	cc.Contrast = 0.2
	cc.Brightness = 0.05

	task.spawn(function()
		local t = 0
		while not st.ended do
			t += 0.04
			local h = (math.sin(t) * 0.5 + 0.5)
			local c = Color3.fromHSV(h, 1, 1)
			cc.TintColor = c
			task.wait(0.05)
		end
	end)

	st.inner.cleanup = function()
		removeLightingEffectByName("Chaos_Psy")
	end
end }

Effects[21] = { name = "Первое лицо", instant = false, run = function(st)
	local prev = LocalPlayer.CameraMode
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end))
	st.inner.cleanup = function()
		LocalPlayer.CameraMode = prev
	end
end }

Effects[22] = { name = "Кинематограф", instant = false, run = function(st)
	local top, bottom = createCinematicBars()
	addInstance(st, top)
	addInstance(st, bottom)
	local ti = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	addTween(st, tween(top, ti, { BackgroundTransparency = 0.15 }))
	addTween(st, tween(bottom, ti, { BackgroundTransparency = 0.15 }))

	st.inner.cleanup = function()
		local to = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local t1 = tween(top, to, { BackgroundTransparency = 1 })
		tween(bottom, to, { BackgroundTransparency = 1 })
		t1.Completed:Connect(function()
			safeDestroy(top)
			safeDestroy(bottom)
		end)
	end
end }

Effects[23] = { name = "Внезапный инфаркт", instant = true, run = function(st)
	if Runtime.hum then
		Runtime.hum.Health = 0
	end
end }

Effects[24] = { name = "Спонтанная стена", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local cf = root.CFrame
	local forward = cf.LookVector
	local pos = cf.Position + forward * 8
	local wall = newLocalPart("ChaosWall", Vector3.new(18, 12, 1.5), CFrame.new(pos, pos + forward), Color3.fromRGB(90, 90, 110), Enum.Material.Metal)
	wall.Anchored = true
	wall.CanCollide = true
	Debris:AddItem(wall, 8)
end }

Effects[25] = { name = "Катапульта", instant = true, run = function(st)
	if Runtime.root then
		Runtime.root:ApplyImpulse(Vector3.new(0, 180, 0) * Runtime.root.AssemblyMass)
	end
end }

Effects[26] = { name = "Квантовый скачок", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local dx = RNG:NextNumber(-40, 40)
	local dz = RNG:NextNumber(-40, 40)
	root.CFrame = root.CFrame + Vector3.new(dx, 0, dz)
end }

Effects[27] = { name = "Невидимая клетка", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local base = root.CFrame
	local size = Vector3.new(1, 10, 12)
	local offsets = {
		base * CFrame.new(0, 2, -7),
		base * CFrame.new(0, 2, 7),
		base * CFrame.new(-7, 2, 0) * CFrame.Angles(0, math.pi/2, 0),
		base * CFrame.new(7, 2, 0) * CFrame.Angles(0, math.pi/2, 0),
	}
	for i, c in ipairs(offsets) do
		local p = newLocalPart("Cage_"..i, size, c, Color3.fromRGB(255,255,255), Enum.Material.Glass)
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide = true
		Debris:AddItem(p, 5)
	end
end }

Effects[28] = { name = "Безопасный взрыв", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local ex = Instance.new("Explosion")
	ex.Position = root.Position + Vector3.new(RNG:NextNumber(-6,6), 0, RNG:NextNumber(-6,6))
	ex.BlastPressure = 500000
	ex.BlastRadius = 14
	ex.DestroyJointRadiusPercent = 0
	ex.Parent = workspace
	Debris:AddItem(ex, 2)
end }

Effects[29] = { name = "Модный приговор", instant = true, run = function(st)
	local char = Runtime.char
	if not char then return end
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Accessory") or c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") then
			c:Destroy()
		end
	end
end }

Effects[30] = { name = "Фальшивый клон", instant = true, run = function(st)
	local char = Runtime.char
	if not char then return end
	char.Archivable = true
	local clone = char:Clone()
	clone.Name = "FakeClone"
	clone.Parent = CleanupBin
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Color = Color3.fromRGB(255, 60, 60)
			d.Material = Enum.Material.Neon
			d.Anchored = true
			d.CanCollide = false
		elseif d:IsA("Humanoid") then
			d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
	if Runtime.root then
		clone:PivotTo(Runtime.root.CFrame * CFrame.new(3, 0, -3))
	end
	Debris:AddItem(clone, 3)
end }

Effects[31] = { name = "Солнечное затмение", instant = true, run = function(st)
	Lighting.TimeOfDay = "00:00:00"
end }

Effects[32] = { name = "Фальшивый дождь", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	for i = 1, 28 do
		task.delay(i * 0.06, function()
			if not Runtime.root then return end
			local p = Instance.new("Part")
			p.Name = "FakeRain"
			p.Shape = Enum.PartType.Ball
			p.Size = Vector3.new(0.35, 0.35, 0.35)
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(120, 200, 255)
			p.Anchored = false
			p.CanCollide = false
			p.CFrame = CFrame.new(Runtime.root.Position + Vector3.new(RNG:NextNumber(-6,6), 14, RNG:NextNumber(-6,6)))
			p.Parent = CleanupBin
			p.AssemblyLinearVelocity = Vector3.new(0, -35, 0)
			Debris:AddItem(p, 1.4)
		end)
	end
end }

Effects[33] = { name = "Чистый карман", instant = false, run = function(st)
	local backpack = getBackpack()
	if not backpack then return end
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local char = Runtime.char
		if not char then return end
		for _, tool in ipairs(getTools(char)) do
			tool.Parent = backpack
		end
	end))
end }

Effects[34] = { name = "Скользкие руки", instant = false, run = function(st)
	local backpack = getBackpack()
	if not backpack then return end
	addConn(st, Runtime.char.ChildAdded:Connect(function(ch)
		if st.ended then return end
		if ch:IsA("Tool") then
			task.delay(0.2, function()
				if st.ended then return end
				if ch.Parent == Runtime.char then
					ch.Parent = backpack
				end
			end)
		end
	end))
end }

Effects[35] = { name = "Хаотичный выбор", instant = false, run = function(st)
	local backpack = getBackpack()
	if not backpack then return end
	task.spawn(function()
		while not st.ended do
			local tools = getTools(backpack)
			if Runtime.hum and #tools > 0 then
				local tool = tools[RNG:NextInteger(1, #tools)]
				if tool and tool.Parent == backpack then
					Runtime.hum:EquipTool(tool)
				end
			end
			task.wait(5)
		end
	end)
end }

Effects[36] = { name = "Намертво", instant = false, run = function(st)
	local backpack = getBackpack()
	if not backpack then return end
	local lockedTool = nil

	addConn(st, Runtime.char.ChildAdded:Connect(function(ch)
		if st.ended then return end
		if ch:IsA("Tool") then
			lockedTool = ch
		end
	end))
	addConn(st, (backpack.ChildAdded):Connect(function(ch)
		if st.ended then return end
		if ch:IsA("Tool") and lockedTool and lockedTool.Parent == Runtime.char then
			task.defer(function()
				if st.ended then return end
				if Runtime.hum and lockedTool and lockedTool.Parent == Runtime.char then
					Runtime.hum:EquipTool(lockedTool)
				end
			end)
		end
	end))

	task.spawn(function()
		while not st.ended do
			if Runtime.hum then
				local curTools = getTools(Runtime.char)
				if #curTools > 0 then
					lockedTool = curTools[1]
					Runtime.hum:EquipTool(lockedTool)
				end
			end
			task.wait(0.25)
		end
	end)
end }

Effects[37] = { name = "Тяжелая ноша", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	local base = hum.WalkSpeed
	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local backpack = getBackpack()
		if not backpack or not Runtime.hum then return end
		local count = #getTools(backpack)
		local ws = math.max(4, base - count * 2)
		Runtime.hum.WalkSpeed = ws
	end))
	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = base
		end
	end
end }

Effects[38] = { name = "Сборщик искр", instant = true, run = function(st)
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then return end

	local sparks = {}
	local touchedCount = 0
	local alive = true
	local deadline = now() + 30

	local function makeSpark(i)
		local angle = RNG:NextNumber(0, math.pi * 2)
		local dist = RNG:NextNumber(10, 30)
		local pos = root.Position + Vector3.new(math.cos(angle)*dist, 2, math.sin(angle)*dist)
		local p = Instance.new("Part")
		p.Name = "Spark_" .. i
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(1.1, 1.1, 1.1)
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromRGB(255, 220, 120)
		p.Anchored = true
		p.CanCollide = false
		p.CFrame = CFrame.new(pos)
		p.Parent = CleanupBin

		local light = Instance.new("PointLight")
		light.Color = p.Color
		light.Brightness = 2
		light.Range = 12
		light.Parent = p

		local got = false
		local conn
		conn = p.Touched:Connect(function(hit)
			if got then return end
			if not Runtime.char then return end
			if hit and hit:IsDescendantOf(Runtime.char) then
				got = true
				touchedCount += 1
				if conn and conn.Connected then conn:Disconnect() end
				local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tween(p, ti, { Transparency = 1, Size = Vector3.new(0.2,0.2,0.2) })
				Debris:AddItem(p, 0.22)
			end
		end)

		Debris:AddItem(p, 31)
		table.insert(sparks, {part = p, conn = conn})
	end

	for i = 1, 5 do
		makeSpark(i)
	end

	task.spawn(function()
		while alive and now() < deadline do
			if touchedCount >= 5 then
				alive = false
				break
			end
			task.wait(0.1)
		end

		for _, s in ipairs(sparks) do
			if s.conn and s.conn.Connected then
				s.conn:Disconnect()
			end
		end

		if touchedCount < 5 and Runtime.hum then
			Runtime.hum.Health = 0
		end
	end)
end }

Effects[39] = { name = "Кислородное голодание", instant = true, run = function(st)
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then return end

	local capsule = Instance.new("Part")
	capsule.Name = "OxyCapsule"
	capsule.Size = Vector3.new(2, 4, 2)
	capsule.Material = Enum.Material.Neon
	capsule.Color = Color3.fromRGB(120, 255, 160)
	capsule.Anchored = true
	capsule.CanCollide = false

	local angle = RNG:NextNumber(0, math.pi * 2)
	local dist = RNG:NextNumber(18, 30)
	local groundPos = (getGroundY(root.Position + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)))
	capsule.CFrame = CFrame.new(groundPos + Vector3.new(0, 2, 0))
	capsule.Parent = CleanupBin
	Debris:AddItem(capsule, 35)

	local healed = false
	local conn
	conn = capsule.Touched:Connect(function(hit)
		if healed then return end
		if Runtime.char and hit and hit:IsDescendantOf(Runtime.char) then
			healed = true
			if conn and conn.Connected then conn:Disconnect() end
			local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tween(capsule, ti, { Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) })
			Debris:AddItem(capsule, 0.22)
		end
	end)

	task.spawn(function()
		local t0 = now()
		while not healed and (now() - t0) < 30 do
			if Runtime.hum then
				Runtime.hum.Health = math.max(0, Runtime.hum.Health - 5)
			end
			task.wait(1)
		end
		if conn and conn.Connected then conn:Disconnect() end
	end)
end }

Effects[41] = { name = "Статика", instant = true, run = function(st)
	local hum = Runtime.hum
	if not hum then return end

	local overlay = Instance.new("TextLabel")
	overlay.Name = "StaticChallenge"
	overlay.BackgroundTransparency = 1
	overlay.Size = UDim2.new(1, 0, 0, 60)
	overlay.Position = UDim2.new(0, 0, 0.5, -120)
	overlay.Font = CONFIG.Font
	overlay.TextSize = 18
	overlay.TextColor3 = Color3.fromRGB(255, 255, 255)
	overlay.Text = "НЕ ДВИГАЙСЯ: 8"
	overlay.ZIndex = 1200
	overlay.Parent = ChaosGui

	local still = 0
	local needed = 8
	local t0 = now()
	while now() - t0 < needed do
		if not Runtime.hum then break end
		local moving = (Runtime.hum.MoveDirection.Magnitude > 0.05)
		if moving then
			Runtime.hum.Health = math.max(0, Runtime.hum.Health - 20)
			break
		else
			still = math.floor((now() - t0) + 1)
		end
		overlay.Text = "НЕ ДВИГАЙСЯ: " .. tostring(math.max(0, needed - math.floor(now() - t0)))
		task.wait(0.05)
	end

	local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(overlay, ti, { TextTransparency = 1 })
	Debris:AddItem(overlay, 0.25)
end }

Effects[42] = { name = "Саймон говорит", instant = true, run = function(st)
	local cmds = {
		{ text = "Посмотри строго вверх", check = function()
			local look = Camera.CFrame.LookVector
			return look.Y > 0.85
		end },
		{ text = "Посмотри строго вниз", check = function()
			local look = Camera.CFrame.LookVector
			return look.Y < -0.85
		end },
		{ text = "Поверни камеру назад", check = function()
			local look = Camera.CFrame.LookVector
			local root = Runtime.root
			if not root then return false end
			return look:Dot(root.CFrame.LookVector) < -0.6
		end },
	}

	local cmd = cmds[RNG:NextInteger(1, #cmds)]
	local label = Instance.new("TextLabel")
	label.Name = "SimonSays"
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 60)
	label.Position = UDim2.new(0, 0, 0.5, -150)
	label.Font = CONFIG.Font
	label.TextSize = 18
	label.TextColor3 = Color3.fromRGB(255, 210, 120)
	label.Text = "САЙМОН ГОВОРИТ: " .. cmd.text
	label.ZIndex = 1200
	label.Parent = ChaosGui

	local ok = false
	local deadline = now() + 4
	while now() < deadline do
		if cmd.check() then
			ok = true
			break
		end
		task.wait(0.05)
	end

	if not ok and Runtime.hum then
		local prev = Runtime.hum.WalkSpeed
		Runtime.hum.WalkSpeed = math.max(6, prev - 6)
		task.delay(6, function()
			if Runtime.hum then
				Runtime.hum.WalkSpeed = prev
			end
		end)
	end

	local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(label, ti, { TextTransparency = 1 })
	Debris:AddItem(label, 0.25)
end }

Effects[43] = { name = "Красный куб-преследователь", instant = false, run = function(st)
	local root = Runtime.root
	if not root then return end

	local cube = Instance.new("Part")
	cube.Name = "ChaserCube"
	cube.Size = Vector3.new(3, 3, 3)
	cube.Material = Enum.Material.Neon
	cube.Color = Color3.fromRGB(255, 60, 60)
	cube.Anchored = true
	cube.CanCollide = false
	cube.Parent = CleanupBin
	addInstance(st, cube)

	local bb = Instance.new("BillboardGui")
	bb.Name = "DANGER_BB"
	bb.Size = UDim2.new(0, 140, 0, 40)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.Parent = cube
	addInstance(st, bb)

	local tx = Instance.new("TextLabel")
	tx.BackgroundTransparency = 1
	tx.Size = UDim2.new(1,0,1,0)
	tx.Font = CONFIG.Font
	tx.TextSize = 18
	tx.TextColor3 = Color3.fromRGB(255, 255, 255)
	tx.TextStrokeTransparency = 0.4
	tx.Text = "DANGER"
	tx.Parent = bb

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		if Runtime.root then
			local target = Runtime.root.CFrame * CFrame.new(0, 0, 10)
			local pos = cube.Position:Lerp(target.Position, 0.06)
			cube.CFrame = CFrame.new(pos)
			if (pos - Runtime.root.Position).Magnitude < 2.3 and Runtime.hum then
				Runtime.hum.Health = math.max(0, Runtime.hum.Health - 10)
			end
		end
	end))
end }

Effects[44] = { name = "Орбитальный удар", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local pos = root.Position

	local marker = Instance.new("Part")
	marker.Name = "OrbitalMarker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.Size = Vector3.new(0.4, 0.4, 0.4)
	marker.Transparency = 1
	marker.CFrame = CFrame.new(pos)
	marker.Parent = CleanupBin
	Debris:AddItem(marker, 4)

	local a0 = Instance.new("Attachment")
	a0.Parent = marker

	local sky = Instance.new("Part")
	sky.Name = "OrbitalSky"
	sky.Anchored = true
	sky.CanCollide = false
	sky.Size = Vector3.new(0.4,0.4,0.4)
	sky.Transparency = 1
	sky.CFrame = CFrame.new(pos + Vector3.new(0, 80, 0))
	sky.Parent = CleanupBin
	Debris:AddItem(sky, 4)

	local a1 = Instance.new("Attachment")
	a1.Parent = sky

	local beam = Instance.new("Beam")
	beam.Attachment0 = a1
	beam.Attachment1 = a0
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 60, 60))
	beam.Width0 = 0.25
	beam.Width1 = 1.5
	beam.LightEmission = 1
	beam.Parent = marker
	Debris:AddItem(beam, 4)

	task.delay(3, function()
		local bolt = Instance.new("Part")
		bolt.Name = "Lightning"
		bolt.Anchored = true
		bolt.CanCollide = false
		bolt.Material = Enum.Material.Neon
		bolt.Color = Color3.fromRGB(180, 220, 255)
		bolt.Size = Vector3.new(0.35, 60, 0.35)
		bolt.CFrame = CFrame.new(pos + Vector3.new(0, 30, 0))
		bolt.Parent = CleanupBin
		Debris:AddItem(bolt, 0.25)

		local ex = Instance.new("Explosion")
		ex.Position = pos
		ex.BlastPressure = 0
		ex.BlastRadius = 12
		ex.DestroyJointRadiusPercent = 0
		ex.Parent = workspace
		Debris:AddItem(ex, 2)
	end)
end }

Effects[45] = { name = "Минное поле", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	for i = 1, 3 do
		local angle = RNG:NextNumber(0, math.pi * 2)
		local dist = RNG:NextNumber(6, 14)
		local p = Instance.new("Part")
		p.Name = "Mine_"..i
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(1.2, 1.2, 1.2)
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(20, 20, 20)
		p.Anchored = true
		p.CanCollide = true
		p.CFrame = CFrame.new(root.Position + Vector3.new(math.cos(angle)*dist, 1, math.sin(angle)*dist))
		p.Parent = CleanupBin
		Debris:AddItem(p, 10)

		local conn
		conn = p.Touched:Connect(function(hit)
			if Runtime.char and hit and hit:IsDescendantOf(Runtime.char) then
				if conn and conn.Connected then conn:Disconnect() end
				local ex = Instance.new("Explosion")
				ex.Position = p.Position
				ex.BlastPressure = 0
				ex.BlastRadius = 10
				ex.DestroyJointRadiusPercent = 0
				ex.Parent = workspace
				Debris:AddItem(ex, 2)
				if Runtime.hum then Runtime.hum.Health = math.max(0, Runtime.hum.Health - 35) end
				p:Destroy()
			end
		end)
	end
end }

Effects[46] = { name = "Метеоры", instant = false, run = function(st)
	task.spawn(function()
		while not st.ended do
			local root = Runtime.root
			if root then
				local angle = RNG:NextNumber(0, math.pi * 2)
				local dist = RNG:NextNumber(10, 35)
				local target = root.Position + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)

				local meteor = Instance.new("Part")
				meteor.Name = "Meteor"
				meteor.Shape = Enum.PartType.Ball
				meteor.Size = Vector3.new(2.2, 2.2, 2.2)
				meteor.Material = Enum.Material.Neon
				meteor.Color = Color3.fromRGB(255, 120, 60)
				meteor.Anchored = false
				meteor.CanCollide = true
				meteor.CFrame = CFrame.new(target + Vector3.new(0, 100, 0))
				meteor.Parent = CleanupBin
				Debris:AddItem(meteor, 6)

				meteor.AssemblyLinearVelocity = Vector3.new(0, -120, 0)

				local conn
				conn = meteor.Touched:Connect(function(hit)
					if conn and conn.Connected then conn:Disconnect() end
					local ex = Instance.new("Explosion")
					ex.Position = meteor.Position
					ex.BlastPressure = 0
					ex.BlastRadius = 10
					ex.DestroyJointRadiusPercent = 0
					ex.Parent = workspace
					Debris:AddItem(ex, 2)
					if Runtime.root and (Runtime.root.Position - meteor.Position).Magnitude < 8 and Runtime.hum then
						Runtime.hum.Health = math.max(0, Runtime.hum.Health - 25)
					end
					meteor:Destroy()
				end)
			end
			task.wait(0.8)
		end
	end)
end }

Effects[47] = { name = "Зыбучий песок", instant = false, run = function(st)
	local zone = Instance.new("Part")
	zone.Name = "QuicksandZone"
	zone.Anchored = true
	zone.CanCollide = false
	zone.Size = Vector3.new(18, 1, 18)
	zone.Transparency = 1
	zone.Parent = CleanupBin
	addInstance(st, zone)

	local sel = Instance.new("SelectionBox")
	sel.Adornee = zone
	sel.Color3 = Color3.fromRGB(210, 170, 80)
	sel.LineThickness = 0.05
	sel.Transparency = 0.4
	sel.Parent = zone
	addInstance(st, sel)

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local root = Runtime.root
		local hum = Runtime.hum
		if not root or not hum then return end
		zone.CFrame = CFrame.new(root.Position.X, (root.Position - Vector3.new(0, 3, 0)).Y, root.Position.Z)

		local inZone = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(zone.Position.X, 0, zone.Position.Z)).Magnitude < 7.5
		if inZone then
			hum.WalkSpeed = 2
			hum.CameraOffset = Vector3.new(0, -1.5, 0)
		end
	end))

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = Runtime.baseWalkSpeed or 16
			Runtime.hum.CameraOffset = Vector3.zero
		end
	end
end }

Effects[48] = { name = "Лавовые вспышки", instant = false, run = function(st)
	task.spawn(function()
		while not st.ended do
			local root = Runtime.root
			if root then
				local angle = RNG:NextNumber(0, math.pi * 2)
				local dist = RNG:NextNumber(8, 26)
				local target = root.Position + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
				local groundPos = (getGroundY(target))
				local plate = Instance.new("Part")
				plate.Name = "LavaPlate"
				plate.Anchored = true
				plate.CanCollide = false
				plate.Size = Vector3.new(8, 0.2, 8)
				plate.Transparency = 1
				plate.CFrame = CFrame.new(groundPos + Vector3.new(0, 0.15, 0))
				plate.Parent = CleanupBin
				Debris:AddItem(plate, 3)

				local box = Instance.new("SelectionBox")
				box.Adornee = plate
				box.Color3 = Color3.fromRGB(255, 70, 70)
				box.LineThickness = 0.08
				box.Transparency = 0.2
				box.Parent = plate
				Debris:AddItem(box, 3)

				task.delay(1.5, function()
					if not Runtime.root or not Runtime.hum then return end
					local rp = Runtime.root.Position
					local p0 = plate.Position
					local dx = math.abs(rp.X - p0.X)
					local dz = math.abs(rp.Z - p0.Z)
					if dx < 4 and dz < 4 then
						Runtime.hum.Health = math.max(0, Runtime.hum.Health - 20)
					end
				end)
			end
			task.wait(1.2)
		end
	end)
end }

Effects[49] = { name = "Самонаводящаяся сфера", instant = false, run = function(st)
	local sphere = Instance.new("Part")
	sphere.Name = "HomingSphere"
	sphere.Shape = Enum.PartType.Ball
	sphere.Size = Vector3.new(2,2,2)
	sphere.Material = Enum.Material.Neon
	sphere.Color = Color3.fromRGB(160, 120, 255)
	sphere.Anchored = true
	sphere.CanCollide = false
	sphere.Parent = CleanupBin
	addInstance(st, sphere)

	addConn(st, RunService.Heartbeat:Connect(function(dt)
		if st.ended then return end
		local root = Runtime.root
		if not root then return end
		local target = root.Position + Vector3.new(0, 1.5, 0)
		local pos = sphere.Position
		if pos.Magnitude < 0.1 then
			sphere.Position = target + Vector3.new(RNG:NextNumber(-20,20), 6, RNG:NextNumber(-20,20))
			return
		end
		local newPos = pos:Lerp(target, 0.02)
		sphere.CFrame = CFrame.new(newPos)
		if (newPos - target).Magnitude < 2.1 and Runtime.hum then
			Runtime.hum.Health = math.max(0, Runtime.hum.Health - 8)
		end
	end))
end }

Effects[50] = { name = "Падение кирпичей", instant = false, run = function(st)
	task.spawn(function()
		while not st.ended do
			local root = Runtime.root
			if root then
				local brick = Instance.new("Part")
				brick.Name = "FallingBrick"
				brick.Size = Vector3.new(2, 2, 2)
				brick.Material = Enum.Material.Concrete
				brick.Color = Color3.fromRGB(140, 110, 90)
				brick.Anchored = false
				brick.CanCollide = true
				brick.CFrame = CFrame.new(root.Position + Vector3.new(RNG:NextNumber(-1.2,1.2), 15, RNG:NextNumber(-1.2,1.2)))
				brick.Parent = CleanupBin
				Debris:AddItem(brick, 6)

				local conn
				conn = brick.Touched:Connect(function(hit)
					if conn and conn.Connected then conn:Disconnect() end
					if Runtime.char and hit and hit:IsDescendantOf(Runtime.char) and Runtime.hum then
						Runtime.hum.Health = math.max(0, Runtime.hum.Health - 15)
					end
				end)
			end
			task.wait(3)
		end
	end)
end }

Effects[51] = { name = "Титан", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end

	local scales = {"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}
	local originals = {}

	for _, scaleName in ipairs(scales) do
		local val = hum:FindFirstChild(scaleName)
		if val and val:IsA("NumberValue") then
			originals[scaleName] = val.Value
			val.Value = val.Value * 2.5
		end
	end

	st.inner.cleanup = function()
		local h = Runtime.hum
		if h then
			for scaleName, origVal in pairs(originals) do
				local val = h:FindFirstChild(scaleName)
				if val and val:IsA("NumberValue") then
					val.Value = origVal
				end
			end
		end
	end
end }

Effects[52] = { name = "Муравей", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end

	local scales = {"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}
	local originals = {}

	for _, scaleName in ipairs(scales) do
		local val = hum:FindFirstChild(scaleName)
		if val and val:IsA("NumberValue") then
			originals[scaleName] = val.Value
			val.Value = val.Value * 0.3
		end
	end

	st.inner.cleanup = function()
		local h = Runtime.hum
		if h then
			for scaleName, origVal in pairs(originals) do
				local val = h:FindFirstChild(scaleName)
				if val and val:IsA("NumberValue") then
					val.Value = origVal
				end
			end
		end
	end
end }

Effects[53] = { name = "Энергетический щит", instant = false, run = function(st)
	local hum = Runtime.hum
	if not hum then return end
	local cached = hum.Health
	addConn(st, hum.HealthChanged:Connect(function(h)
		if st.ended then return end
		if hum and h < cached then
			hum.Health = cached
		else
			cached = h
		end
	end))
end }

Effects[54] = { name = "Радиационная аура", instant = false, run = function(st)
	local root = Runtime.root
	if not root then return end
	local light = Instance.new("PointLight")
	light.Name = "RadiationLight"
	light.Color = Color3.fromRGB(80, 255, 120)
	light.Brightness = 2.5
	light.Range = 16
	light.Parent = root
	addInstance(st, light)

	task.spawn(function()
		while not st.ended do
			local hum = Runtime.hum
			local root2 = Runtime.root
			if hum and root2 then
				local nearby = 0
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and plr.Character then
						local r = plr.Character:FindFirstChild("HumanoidRootPart")
						if r and (r.Position - root2.Position).Magnitude <= 10 then
							nearby += 1
						end
					end
				end
				if nearby > 0 then
					hum.Health = math.max(0, hum.Health - (3 * nearby))
				end
			end
			task.wait(1)
		end
	end)
end }

Effects[55] = { name = "Диско-вечеринка", instant = false, run = function(st)
	local root = Runtime.root
	if not root then return end
	local ball = Instance.new("Part")
	ball.Name = "DiscoBall"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(1.8, 1.8, 1.8)
	ball.Material = Enum.Material.Metal
	ball.Color = Color3.fromRGB(200, 200, 210)
	ball.Anchored = true
	ball.CanCollide = false
	ball.Parent = CleanupBin
	addInstance(st, ball)

	local light = Instance.new("PointLight")
	light.Brightness = 3
	light.Range = 22
	light.Parent = ball
	addInstance(st, light)

	local prevAmbient = Lighting.Ambient
	st.inner.prevAmbient = prevAmbient

	task.spawn(function()
		while not st.ended do
			local root2 = Runtime.root
			if root2 then
				ball.CFrame = CFrame.new(root2.Position + Vector3.new(0, 6, 0))
			end
			local c = Color3.fromHSV(RNG:NextNumber(), 1, 1)
			Lighting.Ambient = c
			light.Color = c
			task.wait(0.35)
		end
	end)

	st.inner.cleanup = function()
		Lighting.Ambient = prevAmbient
	end
end }

Effects[56] = { name = "Призрак", instant = false, run = function(st)
	local char = Runtime.char
	if not char then return end
	setAllDescendantsTransparency(char, 0.6)
	setAllDescendantsCanCollide(char, false)

	addConn(st, LocalPlayer.CharacterAdded:Connect(function()
		task.defer(function()
			if st.ended then return end
			if Runtime.char then
				setAllDescendantsTransparency(Runtime.char, 0.6)
				setAllDescendantsCanCollide(Runtime.char, false)
			end
		end)
	end))

	st.inner.cleanup = function()
		if Runtime.char then
			setAllDescendantsTransparency(Runtime.char, 0)
			setAllDescendantsCanCollide(Runtime.char, true)
		end
	end
end }

Effects[57] = { name = "Левитация", instant = false, run = function(st)
	local root = Runtime.root
	if not root then return end

	local att = Instance.new("Attachment")
	att.Parent = root
	addInstance(st, att)

	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.new(0, 0, 0)
	lv.Parent = root
	addInstance(st, lv)

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local r = Runtime.root
		if not r then return end
		local pos, normal = getGroundY(r.Position)
		local targetY = pos.Y + 3
		local dy = targetY - r.Position.Y
		local vy = clamp(dy * 10, -40, 40)
		local vel = r.AssemblyLinearVelocity
		lv.VectorVelocity = Vector3.new(vel.X, vy, vel.Z)
	end))
end }

Effects[58] = { name = "Огненный след", instant = false, run = function(st)
	local trailParts = {}
	local lastDrop = 0

	task.spawn(function()
		while not st.ended do
			local root = Runtime.root
			local hum = Runtime.hum
			if root and hum then
				local moving = hum.MoveDirection.Magnitude > 0.1
				if moving and (now() - lastDrop) > 0.25 then
					lastDrop = now()
					local p = Instance.new("Part")
					p.Name = "FireTrail"
					p.Size = Vector3.new(1.6, 0.2, 1.6)
					p.Anchored = true
					p.CanCollide = false
					p.Transparency = 0.5
					p.Material = Enum.Material.Neon
					p.Color = Color3.fromRGB(255, 120, 60)
					local gp = (getGroundY(root.Position))
					p.CFrame = CFrame.new(gp + Vector3.new(0, 0.12, 0))
					p.Parent = CleanupBin
					Debris:AddItem(p, 4)
					table.insert(trailParts, p)
				end

				for i = #trailParts, 1, -1 do
					local p = trailParts[i]
					if not p or not p.Parent then
						table.remove(trailParts, i)
					else
						local rp = root.Position
						if (Vector3.new(rp.X, 0, rp.Z) - Vector3.new(p.Position.X, 0, p.Position.Z)).Magnitude < 1.2 then
							hum.Health = math.max(0, hum.Health - 2)
						end
					end
				end
			end
			task.wait(0.08)
		end
	end)
end }

Effects[59] = { name = "Планирование", instant = false, run = function(st)
	local root = Runtime.root
	if not root then return end
	local att = Instance.new("Attachment")
	att.Parent = root
	addInstance(st, att)

	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = root
	addInstance(st, lv)

	addConn(st, RunService.Heartbeat:Connect(function()
		if st.ended then return end
		local hum = Runtime.hum
		local r = Runtime.root
		if not hum or not r then return end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Freefall then
			local vel = r.AssemblyLinearVelocity
			lv.VectorVelocity = Vector3.new(vel.X, math.max(vel.Y, -10), vel.Z)
		else
			lv.VectorVelocity = Vector3.new(0, 0, 0)
		end
	end))
end }

Effects[60] = { name = "Стазис", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local prev = root.Anchored
	root.Anchored = true
	task.delay(3, function()
		if Runtime.root then
			Runtime.root.Anchored = prev
		end
	end)
end }

local function cleanupWrapperForTimed(st)
	if st and st.inner and st.inner.cleanup then
		pcall(st.inner.cleanup)
	end
end

local function startEffectByIndex(i)
	local def = Effects[i]
	if not def then return end

local pool = {}
	for _, d in pairs(Effects) do
		table.insert(pool, d.name)
	end

	showRoulette(def.name, pool)

	if def.instant then
		task.delay(CONFIG.RouletteSpinSeconds + 0.05, function()
			instantEvent(def.name, def.run)
		end)
	else
		local dur = duration()
		task.delay(CONFIG.RouletteSpinSeconds + 0.05, function()
			local st = startTimedEffect(def.name, dur, function(st2)
				def.run(st2)
			end)
			if st then
				local originalEnd = endEffect
				local ended = false
				local oldEnd = endEffect
				endEffect = function(s)
					if s == st and not ended then
						ended = true
						cleanupWrapperForTimed(st)
					end
					oldEnd(s)
				end
			end
		end)
	end
end

local function stopAllActive()
	for id, st in pairs(Active) do
		endEffect(st)
	end
	for _, c in ipairs(CleanupBin:GetChildren()) do
		c:Destroy()
	end
end

local lastPick = 0
task.spawn(function()
	while ChaosGui.Parent do
		if not Runtime.char or not Runtime.hum or not Runtime.root then
			ensureCharacter()
		end

if (now() - lastPick) >= CONFIG.PickInterval then
			lastPick = now()
			
			local validKeys = {}
			for k in pairs(Effects) do
				table.insert(validKeys, k)
			end
			
			local randomKey = validKeys[RNG:NextInteger(1, #validKeys)]
			startEffectByIndex(randomKey)
		end
		task.wait(0.2)
	end
	stopAllActive()
end)

LocalPlayer.AncestryChanged:Connect(function(_, parent)
	if not parent then
		stopAllActive()
	end
end)
local function makeCleanupBag()
	local alive = true
	local conns = {}
	local insts = {}
	local tweens = {}
	local function addConn(c)
		if c then
			table.insert(conns, c)
		end
		return c
	end
	local function addInst(i)
		if i then
			table.insert(insts, i)
		end
		return i
	end
	local function addTween(t)
		if t then
			table.insert(tweens, t)
		end
		return t
	end
	local function cleanup()
		if not alive then return end
		alive = false
		for _, t in ipairs(tweens) do
			pcall(function() t:Cancel() end)
		end
		for _, c in ipairs(conns) do
			if typeof(c) == "RBXScriptConnection" and c.Connected then
				c:Disconnect()
			end
		end
		for _, i in ipairs(insts) do
			if i and i.Parent then
				i:Destroy()
			end
		end
	end
	return {
		addConn = addConn,
		addInst = addInst,
		addTween = addTween,
		cleanup = cleanup,
		isAlive = function() return alive end,
	}
end

local function ensureChaosCC(name, props)
	local cc = Lighting:FindFirstChild(name)
	if not (cc and cc:IsA("ColorCorrectionEffect")) then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = name
		cc.Parent = Lighting
	end
	for k, v in pairs(props) do
		cc[k] = v
	end
	return cc
end

local function ensureChaosBlur(name, size)
	local b = Lighting:FindFirstChild(name)
	if not (b and b:IsA("BlurEffect")) then
		b = Instance.new("BlurEffect")
		b.Name = name
		b.Parent = Lighting
	end
	b.Size = size
	return b
end

local function getNearbyCharacters(radius)
	local root = Runtime.root
	if not root then
		return {}
	end
	local out = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		if ch then
			local r = ch:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - root.Position).Magnitude <= radius then
				table.insert(out, ch)
			end
		end
	end
	return out
end

local function makeScratchOverlay()
	local img = Instance.new("ImageLabel")
	img.Name = "OldFilmScratches"
	img.BackgroundTransparency = 1
	img.Size = UDim2.new(1, 0, 1, 0)
	img.Position = UDim2.new(0, 0, 0, 0)
	img.ZIndex = 1300
	img.Image = "rbxassetid://4762206088"
	img.ImageTransparency = 0.55
	img.ImageColor3 = Color3.fromRGB(255, 255, 255)
	img.Parent = ChaosGui
	return img
end

local function makeHelmetMask()
	local holder = Instance.new("Frame")
	holder.Name = "HelmetMask"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.Position = UDim2.new(0, 0, 0, 0)
	holder.ZIndex = 1300
	holder.Parent = ChaosGui

	local vignette = Instance.new("ImageLabel")
	vignette.Name = "Vignette"
	vignette.BackgroundTransparency = 1
	vignette.Size = UDim2.new(1, 0, 1, 0)
	vignette.Position = UDim2.new(0, 0, 0, 0)
	vignette.ZIndex = 1301
	vignette.Image = "rbxassetid://99873944"
	vignette.ImageTransparency = 0.25
	vignette.ImageColor3 = Color3.fromRGB(255, 255, 255)
	vignette.Parent = holder

	local glass = Instance.new("ImageLabel")
	glass.Name = "CrackedGlass"
	glass.BackgroundTransparency = 1
	glass.Size = UDim2.new(1, 0, 1, 0)
	glass.Position = UDim2.new(0, 0, 0, 0)
	glass.ZIndex = 1302
	glass.Image = "rbxassetid://271042516"
	glass.ImageTransparency = 0.35
	glass.ImageColor3 = Color3.fromRGB(255, 255, 255)
	glass.Parent = holder

	return holder
end

Effects[61] = { name = "Режим по-пластунски", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	if not hum then
		return function() end
	end

	local prevWS = hum.WalkSpeed
	local prevPS = hum.PlatformStand

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		if Runtime.hum then
			Runtime.hum.PlatformStand = true
			Runtime.hum.WalkSpeed = 6
		end
	end))

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.PlatformStand = prevPS
			Runtime.hum.WalkSpeed = prevWS
		end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[62] = { name = "Пружинный шаг", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then
		return function() end
	end

	local canBoost = true

	bag.addConn(hum.StateChanged:Connect(function(_, new)
		if not bag.isAlive() then return end
		if new == Enum.HumanoidStateType.Landed then
			canBoost = true
		end
	end))

	bag.addConn(hum.StateChanged:Connect(function(_, new)
		if not bag.isAlive() then return end
		if new == Enum.HumanoidStateType.Landed and canBoost then
			canBoost = false
			if Runtime.root then
				Runtime.root:ApplyImpulse(Vector3.new(0, 120, 0) * Runtime.root.AssemblyMass)
			end
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[63] = { name = "Бег с препятствиями", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then
		return function() end
	end

	local function spawnBarrier()
		local r = Runtime.root
		if not r then return end
		if Runtime.hum and Runtime.hum.MoveDirection.Magnitude < 0.2 then return end

		local forward = r.CFrame.LookVector
		local pos = r.Position + forward * 10
		local barrier = Instance.new("Part")
		barrier.Name = "ParkourBarrier"
		barrier.Anchored = true
		barrier.CanCollide = true
		barrier.Size = Vector3.new(6, 2, 1.6)
		barrier.Material = Enum.Material.Metal
		barrier.Color = Color3.fromRGB(70, 70, 90)
		barrier.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0), pos + forward)
		barrier.Parent = CleanupBin
		bag.addInst(barrier)
		Debris:AddItem(barrier, 6)

		local conn
		conn = barrier.Touched:Connect(function(hit)
			if not bag.isAlive() then return end
			if Runtime.char and hit and hit:IsDescendantOf(Runtime.char) then
				if conn and conn.Connected then conn:Disconnect() end
				if Runtime.hum then
					Runtime.hum.PlatformStand = true
					task.delay(0.55, function()
						if Runtime.hum then
							Runtime.hum.PlatformStand = false
						end
					end)
				end
			end
		end)
		bag.addConn(conn)
	end

	task.spawn(function()
		while bag.isAlive() do
			spawnBarrier()
			task.wait(3)
		end
	end)

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[64] = { name = "Магнитные ботинки", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	if not hum then
		return function() end
	end

	local prevWS = hum.WalkSpeed
	local prevJP = hum.UseJumpPower and hum.JumpPower or nil
	local prevJH = (not hum.UseJumpPower) and hum.JumpHeight or nil

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		local h = Runtime.hum
		local r = Runtime.root
		if not h or not r then return end

		h.WalkSpeed = prevWS * 1.5
		if h.UseJumpPower then
			h.JumpPower = 0
		else
			h.JumpHeight = 0
		end

		local pos, normal = getGroundY(r.Position)
		local targetY = pos.Y + 2.6
		local dy = targetY - r.Position.Y
		local vel = r.AssemblyLinearVelocity
		r.AssemblyLinearVelocity = Vector3.new(vel.X, clamp(dy * 10, -60, 60), vel.Z)
	end))

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = prevWS
			if Runtime.hum.UseJumpPower then
				Runtime.hum.JumpPower = prevJP or Runtime.hum.JumpPower
			else
				Runtime.hum.JumpHeight = prevJH or Runtime.hum.JumpHeight
			end
		end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[65] = { name = "Орбитальное вращение", instant = false, run = function(st)
	local bag = makeCleanupBag()

	bag.addConn(RunService.RenderStepped:Connect(function(dt)
		if not bag.isAlive() then return end
		local hum = Runtime.hum
		local root = Runtime.root
		if not hum or not root then return end
		if hum.MoveDirection.Magnitude > 0.1 then
			local spin = CFrame.Angles(0, dt * 3.6, 0)
			root.CFrame = root.CFrame * spin
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[66] = { name = "Тепловизор", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local cc = ensureChaosCC("Chaos_Thermal", {
		TintColor = Color3.fromRGB(130, 120, 255),
		Saturation = 0.35,
		Contrast = 0.15,
		Brightness = 0.05
	})
	bag.addInst(cc)

	local highlights = {}

	local function refresh()
		for _, h in ipairs(highlights) do
			if h and h.Parent then
				h:Destroy()
			end
		end
		table.clear(highlights)

		for _, ch in ipairs(getNearbyCharacters(60)) do
			if ch and ch.Parent then
				local hl = Instance.new("Highlight")
				hl.Name = "ThermalHL"
				hl.FillColor = Color3.fromRGB(255, 200, 120)
				hl.OutlineColor = Color3.fromRGB(90, 70, 255)
				hl.FillTransparency = 0.2
				hl.OutlineTransparency = 0.2
				hl.Adornee = ch
				hl.Parent = ChaosGui
				table.insert(highlights, hl)
				bag.addInst(hl)
			end
		end
	end

	refresh()
	task.spawn(function()
		while bag.isAlive() do
			refresh()
			task.wait(1.25)
		end
	end)

	st.inner.cleanup = function()
		if cc and cc.Parent then cc:Destroy() end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[67] = { name = "Старое кино", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local cc = ensureChaosCC("Chaos_OldFilm", {
		TintColor = Color3.fromRGB(255, 220, 160),
		Saturation = -0.3,
		Contrast = 0.08,
		Brightness = -0.02
	})
	bag.addInst(cc)

	local scratches = makeScratchOverlay()
	bag.addInst(scratches)

	local hum = Runtime.hum
	local prevOffset = hum and hum.CameraOffset or Vector3.zero

	bag.addConn(RunService.RenderStepped:Connect(function()
		if not bag.isAlive() then return end
		if Runtime.hum then
			local x = RNG:NextNumber(-0.35, 0.35)
			local y = RNG:NextNumber(-0.25, 0.25)
			Runtime.hum.CameraOffset = Vector3.new(x, y, 0)
		end
		if scratches then
			scratches.ImageTransparency = 0.45 + (math.abs(math.sin(now() * 5)) * 0.18)
		end
	end))

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.CameraOffset = prevOffset
		end
		if cc and cc.Parent then cc:Destroy() end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[68] = { name = "Синдром укачивания", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local baseCF = Camera.CFrame
	local phase = RNG:NextNumber(0, math.pi * 2)

	bag.addConn(RunService.RenderStepped:Connect(function(dt)
		if not bag.isAlive() then return end
		local t = now()
		local sway = math.sin(t * 1.6 + phase) * 0.08
		local roll = math.sin(t * 2.1 + phase) * 0.10
		Camera.CFrame = Camera.CFrame * CFrame.Angles(sway, 0, roll)
	end))

	st.inner.cleanup = function()
		Camera.CFrame = baseCF
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[69] = { name = "Защитная маска", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local mask = makeHelmetMask()
	bag.addInst(mask)

	mask.GroupTransparency = 1

	local tiIn = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	bag.addTween(tween(mask, tiIn, { GroupTransparency = 0 }))

	st.inner.cleanup = function()
		local tiOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local t = tween(mask, tiOut, { GroupTransparency = 1 })
		t.Completed:Connect(function()
			bag.cleanup()
		end)
	end
	return st.inner.cleanup
end }

Effects[70] = { name = "Фейковое достижение", instant = true, run = function(st)
	local bag = makeCleanupBag()

	local root = Instance.new("Frame")
	root.Name = "FakeAchievement"
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.new(0.5, 0, 1, -18)
	root.Size = UDim2.new(0, 520, 0, 86)
	root.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
	root.BackgroundTransparency = 1
	root.Parent = ChaosGui
	bag.addInst(root)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 18)
	c.Parent = root

	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(62, 45, 120)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 24))
	})
	g.Parent = root

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 16, 0, 12)
	title.Size = UDim2.new(1, -32, 0, 28)
	title.Font = CONFIG.Font
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(245, 245, 255)
	title.Text = "Достижение разблокировано"
	title.Parent = root

	local desc = Instance.new("TextLabel")
	desc.BackgroundTransparency = 1
	desc.Position = UDim2.new(0, 16, 0, 40)
	desc.Size = UDim2.new(1, -32, 0, 24)
	desc.Font = CONFIG.Font
	desc.TextSize = 14
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.TextColor3 = Color3.fromRGB(200, 230, 255)
	desc.Text = "Выдержать 10 минут хаоса!"
	desc.Parent = root

	root.Size = UDim2.new(0, 520, 0, 0)
	root.BackgroundTransparency = 1

	tween(root, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, 520, 0, 86), BackgroundTransparency = 0.08 })

	task.delay(2.3, function()
		tween(root, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 520, 0, 0), BackgroundTransparency = 1 })
	end)

	Debris:AddItem(root, 2.8)
end }

Effects[71] = { name = "Сдвиг интерфейса", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hud = UI.HUD
	if not hud then
		return function() end
	end

	local prevAnchor = hud.AnchorPoint
	local prevPos = hud.Position

	local corners = {
		{ ap = Vector2.new(1, 0), pos = UDim2.new(1, -16, 0, 16) },
		{ ap = Vector2.new(0, 0), pos = UDim2.new(0, 16, 0, 16) },
		{ ap = Vector2.new(1, 1), pos = UDim2.new(1, -16, 1, -16) },
		{ ap = Vector2.new(0, 1), pos = UDim2.new(0, 16, 1, -16) },
	}

	task.spawn(function()
		while bag.isAlive() do
			local pick = corners[RNG:NextInteger(1, #corners)]
			hud.AnchorPoint = pick.ap
			bag.addTween(tween(hud, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Position = pick.pos }))
			task.wait(RNG:NextNumber(3, 6))
		end
	end)

	st.inner.cleanup = function()
		hud.AnchorPoint = prevAnchor
		tween(hud, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = prevPos })
		task.delay(0.26, function()
			bag.cleanup()
		end)
	end
	return st.inner.cleanup
end }

Effects[72] = { name = "Случайный подарок", instant = true, run = function(st)
	local bag = makeCleanupBag()
	local root = Runtime.root
	local hum = Runtime.hum
	if not root or not hum then return end

	local box = Instance.new("Part")
	box.Name = "GiftBox"
	box.Size = Vector3.new(2.6, 2.6, 2.6)
	box.Material = Enum.Material.Neon
	box.Color = Color3.fromRGB(255, 120, 200)
	box.Anchored = false
	box.CanCollide = true
	box.CFrame = CFrame.new(root.Position + Vector3.new(RNG:NextNumber(-10,10), 60, RNG:NextNumber(-10,10)))
	box.Parent = CleanupBin
	Debris:AddItem(box, 10)

	local conn
	conn = box.Touched:Connect(function(hit)
		if Runtime.char and hit and hit:IsDescendantOf(Runtime.char) then
			if conn and conn.Connected then conn:Disconnect() end
			if Runtime.hum then
				Runtime.hum.Health = clamp(Runtime.hum.Health + 50, 0, Runtime.hum.MaxHealth)
			end
			box:Destroy()
		end
	end)
end }

Effects[73] = { name = "Червоточина", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end
	local dx = RNG:NextNumber(-100, 100)
	local dz = RNG:NextNumber(-100, 100)
	root.CFrame = root.CFrame + Vector3.new(dx, 0, dz)
end }

Effects[74] = { name = "Звуковая волна", instant = true, run = function(st)
	local bag = makeCleanupBag()
	local root = Runtime.root
	if not root then return end

	local sphere = Instance.new("Part")
	sphere.Name = "Shockwave"
	sphere.Shape = Enum.PartType.Ball
	sphere.Anchored = true
	sphere.CanCollide = false
	sphere.Material = Enum.Material.Neon
	sphere.Color = Color3.fromRGB(180, 220, 255)
	sphere.Transparency = 0.75
	sphere.Size = Vector3.new(1, 1, 1)
	sphere.CFrame = CFrame.new(root.Position)
	sphere.Parent = CleanupBin
	bag.addInst(sphere)

	local ti = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	bag.addTween(tween(sphere, ti, { Size = Vector3.new(44, 44, 44), Transparency = 1 }))

	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("BasePart") and p.Parent ~= CleanupBin and not p.Anchored and (p.Position - root.Position).Magnitude <= 28 then
			local dir = (p.Position - root.Position)
			if dir.Magnitude > 0.01 then
				p:ApplyImpulse(dir.Unit * 60 * p.AssemblyMass)
			end
		end
	end

	Debris:AddItem(sphere, 0.7)
end }

Effects[75] = { name = "Двойной прыжок", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	if not hum then
		return function() end
	end

	local used = false

	local function resetIfGrounded()
		local h = Runtime.hum
		if not h then return end
		local s = h:GetState()
		if s == Enum.HumanoidStateType.Running or s == Enum.HumanoidStateType.RunningNoPhysics or s == Enum.HumanoidStateType.Landed then
			used = false
		end
	end

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		resetIfGrounded()
	end))

	bag.addConn(UserInputService.JumpRequest:Connect(function()
		if not bag.isAlive() then return end
		local h = Runtime.hum
		local r = Runtime.root
		if not h or not r then return end
		local s = h:GetState()
		local inAir = (s == Enum.HumanoidStateType.Freefall) or (s == Enum.HumanoidStateType.Jumping)
		if inAir and not used then
			used = true
			r:ApplyImpulse(Vector3.new(0, 90, 0) * r.AssemblyMass)
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[76] = { name = "Вспышка ярости", instant = true, run = function(st)
	local root = Runtime.root
	local hum = Runtime.hum
	if not root or not hum then return end

	local overlay = createFullscreenOverlay("RageFlash", Color3.fromRGB(255, 60, 60), 1)
	overlay.ZIndex = 1500

	tween(overlay, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.2 })
	task.delay(1, function()
		if overlay and overlay.Parent then
			tween(overlay, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
			Debris:AddItem(overlay, 0.25)
		end
	end)

	local prev = hum.WalkSpeed
	hum.WalkSpeed = prev * 3
	task.delay(5, function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = prev
		end
	end)
end }

Effects[77] = { name = "Пол — это лава!", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local root = Runtime.root
	local hum = Runtime.hum
	if not root or not hum then
		return function() end
	end

	local smokePart = Instance.new("Part")
	smokePart.Name = "LavaSmokeAnchor"
	smokePart.Anchored = true
	smokePart.CanCollide = false
	smokePart.Transparency = 1
	smokePart.Size = Vector3.new(1, 1, 1)
	smokePart.Parent = CleanupBin
	bag.addInst(smokePart)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 35
	emitter.Lifetime = NumberRange.new(0.7, 1.2)
	emitter.Speed = NumberRange.new(1, 2)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1),
		NumberSequenceKeypoint.new(1, 2.2),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new(Color3.fromRGB(120, 120, 120), Color3.fromRGB(60, 60, 60))
	emitter.Parent = smokePart
	bag.addInst(emitter)

	task.spawn(function()
		while bag.isAlive() do
			if Runtime.root then
				smokePart.CFrame = CFrame.new(Runtime.root.Position + Vector3.new(0, -2.7, 0))
			end
			task.wait(0.1)
		end
	end)

	task.spawn(function()
		while bag.isAlive() do
			local h = Runtime.hum
			local r = Runtime.root
			if h and r then
				local gp = (getGroundY(r.Position))
				local above = (r.Position.Y - gp.Y) > 3.2
				local state = h:GetState()
				local jumping = (state == Enum.HumanoidStateType.Jumping) or (state == Enum.HumanoidStateType.Freefall)
				if not (above or jumping) then
					h.Health = math.max(0, h.Health - 6)
				end
			end
			task.wait(0.5)
		end
	end)

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[78] = { name = "Математический штурм", instant = true, run = function(st)
	local bag = makeCleanupBag()

	local a = RNG:NextInteger(3, 9)
	local b = RNG:NextInteger(4, 9)
	local ans = a + b

	local frame = Instance.new("Frame")
	frame.Name = "MathStorm"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.new(0.5, 0, 0.5, -160)
	frame.Size = UDim2.new(0, 420, 0, 76)
	frame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
	frame.BackgroundTransparency = 0.08
	frame.Parent = ChaosGui
	bag.addInst(frame)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 18)
	c.Parent = frame

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -24, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.Font = CONFIG.Font
	label.TextSize = 18
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Text = tostring(a) .. " + " .. tostring(b) .. " = ?  (ВВЕДИ: " .. tostring(ans) .. ")"
	label.Parent = frame

	frame.Size = UDim2.new(0, 420, 0, 0)
	tween(frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, 420, 0, 76) })

	local got = ""
	local deadline = now() + 4

	bag.addConn(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if not bag.isAlive() then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local key = input.KeyCode
			local digit = nil
			if key >= Enum.KeyCode.Zero and key <= Enum.KeyCode.Nine then
				digit = tostring(key.Value - Enum.KeyCode.Zero.Value)
			elseif key >= Enum.KeyCode.KeypadZero and key <= Enum.KeyCode.KeypadNine then
				digit = tostring(key.Value - Enum.KeyCode.KeypadZero.Value)
			end
			if digit then
				got ..= digit
				if #got >= #tostring(ans) then
					if tonumber(got) == ans then
						bag.cleanup()
					end
				end
			end
		end
	end))

	task.spawn(function()
		while bag.isAlive() and now() < deadline do
			task.wait(0.05)
		end
		if bag.isAlive() then
			if Runtime.hum then
				Runtime.hum.Health = math.max(0, Runtime.hum.Health - 20)
			end
		end
		tween(frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 420, 0, 0), BackgroundTransparency = 1 })
		Debris:AddItem(frame, 0.25)
		bag.cleanup()
	end)
end }

Effects[79] = { name = "Музыкальная пауза", instant = true, run = function(st)
	local bag = makeCleanupBag()

	local panel = Instance.new("Frame")
	panel.Name = "MusicPause"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 140)
	panel.Size = UDim2.new(0, 520, 0, 80)
	panel.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
	panel.BackgroundTransparency = 0.08
	panel.Parent = ChaosGui
	bag.addInst(panel)

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 18)
	c.Parent = panel

	local line = Instance.new("Frame")
	line.Name = "CenterLine"
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.new(0.5, 0, 0.5, 0)
	line.Size = UDim2.new(0, 4, 1, -20)
	line.BackgroundColor3 = Color3.fromRGB(255, 210, 120)
	line.BackgroundTransparency = 0.1
	line.Parent = panel

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.new(0, 20, 0.5, 0)
	dot.Size = UDim2.new(0, 18, 0, 18)
	dot.BackgroundColor3 = Color3.fromRGB(140, 190, 255)
	dot.BackgroundTransparency = 0.05
	dot.Parent = panel

	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(1, 0)
	dc.Parent = dot

	local goalX = 1 - (20 / 520)
	local travel = TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local tMove = tween(dot, travel, { Position = UDim2.new(goalX, -20, 0.5, 0) })
	bag.addTween(tMove)

	local pressed = false

	bag.addConn(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if not bag.isAlive() then return end
		if input.KeyCode == Enum.KeyCode.Space then
			pressed = true
		end
	end))

	task.spawn(function()
		local t0 = now()
		while bag.isAlive() and (now() - t0) < 1.2 do
			if pressed then
				local px = dot.AbsolutePosition.X + dot.AbsoluteSize.X * 0.5
				local cx = line.AbsolutePosition.X + line.AbsoluteSize.X * 0.5
				local ok = math.abs(px - cx) <= 12
				if ok then
					break
				else
					if Runtime.hum then
						Runtime.hum.Health = math.max(0, Runtime.hum.Health - 15)
					end
					break
				end
			end
			task.wait(0.02)
		end
		tween(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 520, 0, 0), BackgroundTransparency = 1 })
		Debris:AddItem(panel, 0.25)
		bag.cleanup()
	end)
end }

Effects[80] = { name = "Доставка груза", instant = true, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then return end

	local prevJP = hum.UseJumpPower and hum.JumpPower or nil
	local prevJH = (not hum.UseJumpPower) and hum.JumpHeight or nil

	if hum.UseJumpPower then
		hum.JumpPower = 0
	else
		hum.JumpHeight = 0
	end

	local box = Instance.new("Part")
	box.Name = "CargoBox"
	box.Size = Vector3.new(2.6, 2.6, 2.6)
	box.Material = Enum.Material.Wood
	box.Color = Color3.fromRGB(170, 120, 70)
	box.Anchored = false
	box.CanCollide = false
	box.Parent = CleanupBin
	Debris:AddItem(box, 22)

	local wc = Instance.new("WeldConstraint")
	wc.Part0 = box
	wc.Part1 = root
	wc.Parent = box
	box.CFrame = root.CFrame * CFrame.new(0, 0.2, -2)

	local angle = RNG:NextNumber(0, math.pi * 2)
	local dist = RNG:NextNumber(26, 40)
	local target = root.Position + Vector3.new(math.cos(angle)*dist, 0, math.sin(angle)*dist)
	local gp = (getGroundY(target))

	local beacon = Instance.new("Part")
	beacon.Name = "CargoBeacon"
	beacon.Shape = Enum.PartType.Cylinder
	beacon.Size = Vector3.new(0.4, 6, 0.4)
	beacon.Material = Enum.Material.Neon
	beacon.Color = Color3.fromRGB(120, 255, 160)
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.CFrame = CFrame.new(gp + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi/2)
	beacon.Parent = CleanupBin
	Debris:AddItem(beacon, 22)

	task.spawn(function()
		local deadline = now() + 20
		while now() < deadline do
			if not Runtime.root then break end
			if (Runtime.root.Position - beacon.Position).Magnitude <= 6 then
				break
			end
			task.wait(0.05)
		end
		if hum then
			if hum.UseJumpPower then
				hum.JumpPower = prevJP or hum.JumpPower
			else
				hum.JumpHeight = prevJH or hum.JumpHeight
			end
		end
	end)
end }

Effects[81] = { name = "Дроны-камикадзе", instant = true, run = function(st)
	local root = Runtime.root
	if not root then return end

	local function makeDrone(i)
		local p = Instance.new("Part")
		p.Name = "KamikazeDrone_" .. i
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(1.4, 1.4, 1.4)
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromRGB(255, 180, 70)
		p.Anchored = true
		p.CanCollide = false
		p.CFrame = CFrame.new(root.Position + Vector3.new(RNG:NextNumber(-3,3), 8 + i*1.2, RNG:NextNumber(-3,3)))
		p.Parent = CleanupBin
		Debris:AddItem(p, 6)

		local ti = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local t = tween(p, ti, { CFrame = CFrame.new(root.Position + Vector3.new(0, 1.5, 0)) })
		t.Completed:Connect(function()
			if not p or not p.Parent then return end
			local ex = Instance.new("Explosion")
			ex.Position = p.Position
			ex.BlastPressure = 0
			ex.BlastRadius = 10
			ex.DestroyJointRadiusPercent = 0
			ex.Parent = workspace
			Debris:AddItem(ex, 2)
			if Runtime.root and (Runtime.root.Position - p.Position).Magnitude < 6 and Runtime.hum then
				Runtime.hum.Health = math.max(0, Runtime.hum.Health - 25)
			end
			p:Destroy()
		end)
	end

	makeDrone(1)
	makeDrone(2)
end }

Effects[82] = { name = "Ледяной шторм", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	if not hum then
		return function() end
	end

	local blur = ensureChaosBlur("Chaos_BlizzardBlur", 14)
	bag.addInst(blur)

	local overlay = Instance.new("ImageLabel")
	overlay.Name = "BlizzardOverlay"
	overlay.BackgroundTransparency = 1
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.Position = UDim2.new(0, 0, 0, 0)
	overlay.ZIndex = 1250
	overlay.Image = "rbxassetid://5553946656"
	overlay.ImageTransparency = 0.45
	overlay.ImageColor3 = Color3.fromRGB(235, 245, 255)
	overlay.Parent = ChaosGui
	bag.addInst(overlay)

	local baseWS = hum.WalkSpeed
	local freeze = 0

	local pressed = {
		[Enum.KeyCode.W] = false,
		[Enum.KeyCode.A] = false,
		[Enum.KeyCode.S] = false,
		[Enum.KeyCode.D] = false,
	}

	bag.addConn(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if pressed[input.KeyCode] ~= nil then
			pressed[input.KeyCode] = true
		end
	end))

	bag.addConn(UserInputService.InputEnded:Connect(function(input, gp)
		if pressed[input.KeyCode] ~= nil then
			pressed[input.KeyCode] = false
		end
	end))

	bag.addConn(RunService.Heartbeat:Connect(function(dt)
		if not bag.isAlive() then return end
		local h = Runtime.hum
		if not h then return end
		local any = pressed[Enum.KeyCode.W] or pressed[Enum.KeyCode.A] or pressed[Enum.KeyCode.S] or pressed[Enum.KeyCode.D]
		if any then
			freeze = math.max(0, freeze - dt * 0.7)
		else
			freeze = math.min(1, freeze + dt * 0.35)
		end
		h.WalkSpeed = baseWS * (1 - freeze)
		overlay.ImageTransparency = 0.35 + freeze * 0.35
	end))

	st.inner.cleanup = function()
		if Runtime.hum then
			Runtime.hum.WalkSpeed = baseWS
		end
		if blur and blur.Parent then blur:Destroy() end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[83] = { name = "Электрическая дуга", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then
		return function() end
	end

	local lastHit = 0

	local function closestPart()
		local best = nil
		local bestD = 5
		for _, p in ipairs(workspace:GetDescendants()) do
			if p:IsA("BasePart") and p.Parent ~= CleanupBin and p.CanCollide and not p:IsDescendantOf(Runtime.char) then
				local d = (p.Position - root.Position).Magnitude
				if d < bestD then
					bestD = d
					best = p
				end
			end
		end
		return best, bestD
	end

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		local r = Runtime.root
		local h = Runtime.hum
		if not r or not h then return end
		local p, d = closestPart()
		if p and d < 5 then
			if now() - lastHit >= 0.9 then
				lastHit = now()

				local a0 = Instance.new("Attachment")
				a0.Parent = r
				bag.addInst(a0)

				local a1 = Instance.new("Attachment")
				a1.Parent = p
				bag.addInst(a1)

				local beam = Instance.new("Beam")
				beam.Attachment0 = a0
				beam.Attachment1 = a1
				beam.Width0 = 0.2
				beam.Width1 = 0.4
				beam.Color = ColorSequence.new(Color3.fromRGB(180, 220, 255))
				beam.LightEmission = 1
				beam.Parent = r
				bag.addInst(beam)

				Debris:AddItem(beam, 0.2)
				Debris:AddItem(a0, 0.2)
				Debris:AddItem(a1, 0.2)

				h.Health = math.max(0, h.Health - 10)
			end
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[84] = { name = "Призрачный преследователь v2", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local root = Runtime.root
	if not root then
		return function() end
	end

	local dummy = Instance.new("Part")
	dummy.Name = "GhostStalker"
	dummy.Size = Vector3.new(2, 5, 1.2)
	dummy.Material = Enum.Material.Neon
	dummy.Color = Color3.fromRGB(140, 190, 255)
	dummy.Anchored = true
	dummy.CanCollide = false
	dummy.Transparency = 0.25
	dummy.Parent = CleanupBin
	bag.addInst(dummy)

	dummy.CFrame = CFrame.new(root.Position + Vector3.new(RNG:NextNumber(-25, 25), 2.5, RNG:NextNumber(-25, 25)))

	bag.addConn(RunService.Heartbeat:Connect(function(dt)
		if not bag.isAlive() then return end
		local r = Runtime.root
		local h = Runtime.hum
		if not r or not h then return end

		local toDummy = (dummy.Position - Camera.CFrame.Position)
		if toDummy.Magnitude < 0.01 then return end
		local lookingAt = Camera.CFrame.LookVector:Dot(toDummy.Unit) > 0.2
		if not lookingAt then
			local target = r.Position + Vector3.new(0, 2.5, 0)
			local pos = dummy.Position:Lerp(target, 0.06)
			dummy.CFrame = CFrame.new(pos, target)
			if (pos - r.Position).Magnitude < 3.2 then
				h.Health = math.max(0, h.Health - 12)
			end
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[85] = { name = "Токсичное облако", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local root = Runtime.root
	if not root then
		return function() end
	end

	local anchor = Instance.new("Part")
	anchor.Name = "ToxicCloud"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.CFrame = CFrame.new(root.Position + Vector3.new(RNG:NextNumber(-20,20), 2, RNG:NextNumber(-20,20)))
	anchor.Parent = CleanupBin
	bag.addInst(anchor)

	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 55
	emitter.Lifetime = NumberRange.new(1.0, 1.6)
	emitter.Speed = NumberRange.new(0.5, 1.2)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 3),
		NumberSequenceKeypoint.new(1, 6),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new(Color3.fromRGB(80, 255, 120), Color3.fromRGB(40, 180, 80))
	emitter.Parent = anchor
	bag.addInst(emitter)

	task.spawn(function()
		while bag.isAlive() do
			local h = Runtime.hum
			local r = Runtime.root
			if h and r then
				local d = (r.Position - anchor.Position).Magnitude
				if d <= 10 then
					h.Health = math.max(0, h.Health - 5)
				end
			end
			task.wait(1)
		end
	end)

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[86] = { name = "Бумажный персонаж", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local char = Runtime.char
	if not char then
		return function() end
	end

	local prev = {}

	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			prev[p] = p.Size
		end
	end

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		local ch = Runtime.char
		if not ch then return end
		for _, p in ipairs(ch:GetDescendants()) do
			if p:IsA("BasePart") then
				local s = prev[p]
				if s then
					p.Size = Vector3.new(s.X, s.Y, math.max(0.05, s.Z * 0.05))
				end
			end
		end
	end))

	st.inner.cleanup = function()
		local ch = Runtime.char
		if ch then
			for part, size in pairs(prev) do
				if part and part.Parent then
					part.Size = size
				end
			end
		end
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[87] = { name = "Эхо шагов", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local last = 0

	task.spawn(function()
		while bag.isAlive() do
			local hum = Runtime.hum
			local root = Runtime.root
			local char = Runtime.char
			if hum and root and char and hum.MoveDirection.Magnitude > 0.15 then
				if now() - last >= 0.25 then
					last = now()
					local ghost = Instance.new("Part")
					ghost.Name = "FootEcho"
					ghost.Anchored = true
					ghost.CanCollide = false
					ghost.Size = Vector3.new(2.2, 0.2, 2.2)
					ghost.Material = Enum.Material.Neon
					ghost.Color = Color3.fromRGB(200, 230, 255)
					ghost.Transparency = 0.65
					local gp = (getGroundY(root.Position))
					ghost.CFrame = CFrame.new(gp + Vector3.new(0, 0.12, 0))
					ghost.Parent = CleanupBin
					bag.addInst(ghost)

					local ti = TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					bag.addTween(tween(ghost, ti, { Transparency = 1, Size = Vector3.new(3.4, 0.2, 3.4) }))
					Debris:AddItem(ghost, 2.05)
				end
			end
			task.wait(0.05)
		end
	end)

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[88] = { name = "Режим диско-прожектора", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local char = Runtime.char
	if not char then
		return function() end
	end

	local head = char:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return function() end
	end

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(-0.35, 0.1, 0)
	a0.Parent = head
	bag.addInst(a0)

	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0.35, 0.1, 0)
	a1.Parent = head
	bag.addInst(a1)

	local s0 = Instance.new("SpotLight")
	s0.Brightness = 4
	s0.Range = 60
	s0.Angle = 65
	s0.Color = Color3.fromRGB(255, 220, 120)
	s0.Parent = a0
	bag.addInst(s0)

	local s1 = Instance.new("SpotLight")
	s1.Brightness = 4
	s1.Range = 60
	s1.Angle = 65
	s1.Color = Color3.fromRGB(140, 190, 255)
	s1.Parent = a1
	bag.addInst(s1)

	bag.addConn(RunService.RenderStepped:Connect(function()
		if not bag.isAlive() then return end
		local c = Color3.fromHSV(RNG:NextNumber(), 1, 1)
		s0.Color = c
		s1.Color = Color3.fromHSV((c:ToHSV()) + 0.3, 1, 1)
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[89] = { name = "Невесомость", instant = false, run = function(st)
	local bag = makeCleanupBag()
	local hum = Runtime.hum
	local root = Runtime.root
	if not hum or not root then
		return function() end
	end

	local att = Instance.new("Attachment")
	att.Parent = root
	bag.addInst(att)

	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = math.huge
	lv.VectorVelocity = Vector3.zero
	lv.Parent = root
	bag.addInst(lv)

	local activeLift = false

	bag.addConn(UserInputService.JumpRequest:Connect(function()
		if not bag.isAlive() then return end
		activeLift = true
		task.delay(0.9, function()
			activeLift = false
		end)
	end))

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		local r = Runtime.root
		if not r then return end
		if activeLift then
			local vel = r.AssemblyLinearVelocity
			lv.VectorVelocity = Vector3.new(vel.X, 18, vel.Z)
		else
			lv.VectorVelocity = Vector3.new(0, 0, 0)
		end
	end))

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }

Effects[90] = { name = "Игрушечный мир", instant = false, run = function(st)
	local bag = makeCleanupBag()

	local quack = Instance.new("Sound")
	quack.Name = "ToyQuack"
	quack.SoundId = "rbxassetid://130797915"
	quack.Volume = 0.6
	quack.Parent = ChaosGui
	bag.addInst(quack)

	local boing = Instance.new("Sound")
	boing.Name = "ToyBoing"
	boing.SoundId = "rbxassetid://12222225"
	boing.Volume = 0.7
	boing.Parent = ChaosGui
	bag.addInst(boing)

	local lastStep = 0

	bag.addConn(RunService.Heartbeat:Connect(function()
		if not bag.isAlive() then return end
		local hum = Runtime.hum
		if not hum then return end
		if hum.MoveDirection.Magnitude > 0.2 then
			if now() - lastStep >= 0.32 then
				lastStep = now()
				quack:Play()
			end
		end
	end))

	if Runtime.hum then
		bag.addConn(Runtime.hum.StateChanged:Connect(function(_, new)
			if not bag.isAlive() then return end
			if new == Enum.HumanoidStateType.Jumping then
				boing:Play()
			end
		end))
	end

	st.inner.cleanup = function()
		bag.cleanup()
	end
	return st.inner.cleanup
end }
