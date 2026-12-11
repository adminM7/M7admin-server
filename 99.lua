-- ==============================================================================
-- 99 Nights in the Forest - Ultimate Hub v32
-- 1) ดึงของแล้วปล่อยตกตามปกติ ไม่ล็อกค้างกลางอากาศ ไม่มีฝืนแรง
-- 2) แก้ระบบ ESP ให้ขึ้นครบและทำงานจริง
-- 3) ปรับ Kill Aura สายโหด ใช้อาวุธอะไรก็ได้สร้างดาเมจได้เหมือนเดิม
-- รองรับตัวรัน Delta Executor
-- ==============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

getgenv().AntiAFK = true
LocalPlayer.Idled:Connect(function()
	if getgenv().AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

local function safeWaitPlayerGui(lp, timeout)
	local pg = lp:FindFirstChild("PlayerGui")
	if pg then return pg end
	local t0 = os.clock()
	while not pg and (os.clock() - t0) < (timeout or 8) do
		pg = lp:FindFirstChild("PlayerGui")
		task.wait(0.1)
	end
	return pg
end

local PlayerGui = safeWaitPlayerGui(LocalPlayer, 8)

local function collectGuiParents()
	local parents, seen = {}, {}
	local function addP(p)
		if p and typeof(p) == "Instance" and not seen[p] then
			seen[p] = true
			table.insert(parents, p)
		end
	end
	if PlayerGui then addP(PlayerGui) end
	pcall(function() if typeof(gethui) == "function" then addP(gethui()) end end)
	pcall(function() addP(game:GetService("CoreGui")) end)
	return parents
end

for _, gp in ipairs(collectGuiParents()) do
	pcall(function()
		for _, name in ipairs({"99Nights_AutoChopUI", "99Nights_CombatSurvivalUI", "99Nights_MapEspUI", "99Nights_ItemWarpUI", "99Nights_CombinedHubUI"}) do
			local old = gp:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "99Nights_CombinedHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 1000
ScreenGui.Enabled = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 344, 0, 390)
MainFrame.Position = UDim2.new(0.5, -172, 0.11, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(27, 21, 17)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.ZIndex = 2
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(235, 130, 45)
MainStroke.Thickness = 2
MainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Color3.fromRGB(41, 31, 23)
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 4
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0.75, 0, 1, 0)
TitleText.Position = UDim2.new(0, 12, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🌲 99 Nights Ultimate Hub v32"
TitleText.TextColor3 = Color3.fromRGB(255, 210, 135)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 13
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.ZIndex = 5
TitleText.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 45, 45)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.ZIndex = 6
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local ToggleMinBtn = Instance.new("TextButton")
ToggleMinBtn.Size = UDim2.new(0, 26, 0, 26)
ToggleMinBtn.Position = UDim2.new(1, -62, 0.5, -13)
ToggleMinBtn.BackgroundColor3 = Color3.fromRGB(215, 125, 35)
ToggleMinBtn.Text = "—"
ToggleMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleMinBtn.Font = Enum.Font.GothamBold
ToggleMinBtn.TextSize = 13
ToggleMinBtn.ZIndex = 6
ToggleMinBtn.Parent = TopBar
Instance.new("UICorner", ToggleMinBtn).CornerRadius = UDim.new(0, 6)

local isChopping = false
local chopSizeMode = "ALL"
local stunFlags = {
	StunDeer = false,
	StunCat = false,
	StunOwl = false,
	StunAlphaWolf = false,
	StunWolf = false,
	StunBear = false
}

local espFlags = {
	Kids = false,
	Enemies = false,
	Animals = false,
	Chests = false,
	Diamonds = false,
	Gear = false,
	FuelWood = false,
	Food = false
}

local settingsVal = {
	WalkSpeed = 36,
	FlySpeed = 55,
	PullLimit = 50,
	PullSpeed = 25,
	ChopRange = 100,
	PlantRadius = 24,
	PlantSpacing = 6,
	RevealStep = 10,
	RevealSpeed = 140
}

local activeESPInstances = {}
local function clearAllESP()
	for _, inst in ipairs(activeESPInstances) do
		if inst and inst.Parent then
			pcall(function() inst:Destroy() end)
		end
	end
	table.clear(activeESPInstances)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "99NightsESP_Tag" or obj.Name == "99NightsESP_Highlight" then
			pcall(function() obj:Destroy() end)
		end
	end
end

CloseBtn.MouseButton1Click:Connect(function()
	isChopping = false
	for _, k in ipairs({
		"KillAura","AutoChest","AutoEat","AutoPlant","AutoCollectLogs",
		"AutoFeedFire","AutoLootPrompt","AutoOpenDoors","AutoPickupGear",
		"Fullbright","SpeedBoost","Noclip","InfiniteJump","IsRevealing",
		"AutoSaveKids","AntiAFK","FlyEnabled","BounceRabbit","FPSBoost"
	}) do
		getgenv()[k] = false
	end
	for sKey in pairs(stunFlags) do stunFlags[sKey] = false end
	for eKey in pairs(espFlags) do espFlags[eKey] = false end
	clearAllESP()
	ScreenGui:Destroy()
end)

local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true; dragStart = input.Position; startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -12, 0, 30)
TabBar.Position = UDim2.new(0, 6, 0, 40)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 4
TabBar.Parent = MainFrame

local function createTabBtn(text, xScale, isDefault)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.24, 0, 1, 0)
	btn.Position = UDim2.new(xScale, 0, 0, 0)
	btn.BackgroundColor3 = isDefault and Color3.fromRGB(235, 130, 45) or Color3.fromRGB(54, 41, 31)
	btn.Text = text
	btn.TextColor3 = isDefault and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 210, 210)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.ZIndex = 5
	btn.Parent = TabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	return btn
end

local TabChopBtn = createTabBtn("🪓 ตัดไม้", 0.00, true)
local TabCombatBtn = createTabBtn("⚔️ สู้/สตั๊นท์", 0.253, false)
local TabMapBtn = createTabBtn("👁️ แมพ/FPS", 0.506, false)
local TabWarpBtn = createTabBtn("📦 ดึงของ", 0.76, false)

local function createTabPage(visible)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -10, 1, -78)
	sf.Position = UDim2.new(0, 5, 0, 74)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.ScrollBarThickness = 4
	sf.ScrollBarImageColor3 = Color3.fromRGB(235, 130, 45)
	sf.Visible = visible
	sf.ZIndex = 3
	sf.Parent = MainFrame

	local layout = Instance.new("UIListLayout")
	layout.Parent = sf
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	return sf
end

local ChopPage = createTabPage(true)
local CombatPage = createTabPage(false)
local MapPage = createTabPage(false)
local WarpPage = createTabPage(false)

local activeTab = "Chop"
local function switchTab(tabName)
	activeTab = tabName
	ChopPage.Visible = (tabName == "Chop")
	CombatPage.Visible = (tabName == "Combat")
	MapPage.Visible = (tabName == "Map")
	WarpPage.Visible = (tabName == "Warp")
	for _, t in ipairs({
		{btn = TabChopBtn, name = "Chop"},
		{btn = TabCombatBtn, name = "Combat"},
		{btn = TabMapBtn, name = "Map"},
		{btn = TabWarpBtn, name = "Warp"}
	}) do
		local sel = (t.name == tabName)
		t.btn.BackgroundColor3 = sel and Color3.fromRGB(235, 130, 45) or Color3.fromRGB(54, 41, 31)
		t.btn.TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 210, 210)
	end
end

TabChopBtn.MouseButton1Click:Connect(function() switchTab("Chop") end)
TabCombatBtn.MouseButton1Click:Connect(function() switchTab("Combat") end)
TabMapBtn.MouseButton1Click:Connect(function() switchTab("Map") end)
TabWarpBtn.MouseButton1Click:Connect(function() switchTab("Warp") end)

local minimized = false
ToggleMinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	TabBar.Visible = not minimized
	if minimized then
		ChopPage.Visible, CombatPage.Visible, MapPage.Visible, WarpPage.Visible = false, false, false, false
		MainFrame.Size = UDim2.new(0, 344, 0, 36)
		ToggleMinBtn.Text = "+"
		ToggleMinBtn.BackgroundColor3 = Color3.fromRGB(65, 155, 75)
	else
		switchTab(activeTab)
		MainFrame.Size = UDim2.new(0, 344, 0, 390)
		ToggleMinBtn.Text = "—"
		ToggleMinBtn.BackgroundColor3 = Color3.fromRGB(215, 125, 35)
	end
end)

local function createButton(parent, text, color, order, height)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.95, 0, 0, height or 32)
	btn.LayoutOrder = order
	btn.BackgroundColor3 = color
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextWrapped = true
	btn.ZIndex = 4
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
	return btn
end

local function createSlider(parent, labelPrefix, minVal, maxVal, defaultVal, decimals, order, onChanged)
	local dec = decimals or 0
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(0.95, 0, 0, 42)
	holder.LayoutOrder = order
	holder.BackgroundColor3 = Color3.fromRGB(41, 31, 23)
	holder.BorderSizePixel = 0
	holder.ZIndex = 4
	holder.Parent = parent
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 7)

	local function fmtVal(v)
		if dec > 0 then
			local mult = 10 ^ dec
			return math.floor(v * mult + 0.5) / mult
		end
		return math.floor(v + 0.5)
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -12, 0, 18)
	lbl.Position = UDim2.new(0, 6, 0, 2)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelPrefix .. " : " .. tostring(fmtVal(defaultVal)) .. (dec > 0 and "x" or "")
	lbl.TextColor3 = Color3.fromRGB(255, 210, 135)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 5
	lbl.Parent = holder

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -16, 0, 10)
	track.Position = UDim2.new(0, 8, 0, 24)
	track.BackgroundColor3 = Color3.fromRGB(25, 19, 15)
	track.BorderSizePixel = 0
	track.ZIndex = 5
	track.Parent = holder
	Instance.new("UICorner", track).CornerRadius = UDim.new(0, 5)

	local initRatio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(initRatio, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(235, 130, 45)
	fill.BorderSizePixel = 0
	fill.ZIndex = 6
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 5)

	local sliding = false
	local function updateFromInputX(xPos)
		local rel = math.clamp((xPos - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + (rel * (maxVal - minVal))
		local val = math.clamp(fmtVal(raw), minVal, maxVal)
		local ratio = (val - minVal) / (maxVal - minVal)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		lbl.Text = labelPrefix .. " : " .. tostring(val) .. (dec > 0 and "x" or "")
		if onChanged then onChanged(val) end
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromInputX(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInputX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	return holder
end

-- ==============================================================================
-- ฟังก์ชันหลัก & ดึงของแล้วปล่อยตกตามปกติ (ไม่มีแรงฝืน / ไม่ค้างกลางอากาศ)
-- ==============================================================================
local DROP_HEIGHT_METERS = 15.0

local function getDamageRemote()
	local remFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if remFolder then
		for _, name in ipairs({"ToolDamageObject", "DamageObject", "HitObject", "AttackObject", "MeleeDamage"}) do
			local r = remFolder:FindFirstChild(name)
			if r then return r end
		end
	end
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
		if d:IsA("RemoteFunction") or d:IsA("RemoteEvent") then
			local n = d.Name:lower()
			if n:find("damage") or n:find("chop") or n:find("hitobject") or n:find("attack") then
				return d
			end
		end
	end
	return nil
end

local function getTargetHitPart(target)
	if not target or not target.Parent then return nil end
	if target:IsA("BasePart") then return target end
	if target:IsA("Model") then
		return target.PrimaryPart
			or target:FindFirstChild("HumanoidRootPart")
			or target:FindFirstChild("Head")
			or target:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function fireDamageRemote(remote, target, tool, cf)
	if not remote or not target or not target.Parent then return end
	local hitPart = getTargetHitPart(target)
	local hitCF = cf or (hitPart and hitPart.CFrame) or CFrame.identity
	local id = tostring(math.random(10, 99)) .. "_" .. tostring(math.random(1000000000, 9999999999))
	pcall(function()
		if remote:IsA("RemoteFunction") then
			remote:InvokeServer(target, tool, id, hitCF, false)
		elseif remote:IsA("RemoteEvent") then
			remote:FireServer(target, tool, id, hitCF, false)
		end
	end)
end

local function getDragRemote()
	local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
	return rem and rem:FindFirstChild("RequestStartDraggingItem")
end

local function getConsumeRemote()
	local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if rem then
		local c = rem:FindFirstChild("RequestConsumeItem")
		if c then return c end
	end
	return ReplicatedStorage:FindFirstChild("RequestConsumeItem", true)
end

local function consumeMapFoodOnce(foodObj)
	local consumeRemote = getConsumeRemote()
	if not consumeRemote then return end
	local targetArg = foodObj or Instance.new("Model", nil)
	pcall(function()
		if consumeRemote:IsA("RemoteFunction") then
			consumeRemote:InvokeServer(targetArg)
		elseif consumeRemote:IsA("RemoteEvent") then
			consumeRemote:FireServer(targetArg)
		end
	end)
end

local function getPlantRemote()
	local rem = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if rem then
		local p = rem:FindFirstChild("RequestPlantItem")
		if p then return p end
	end
	return ReplicatedStorage:FindFirstChild("RequestPlantItem", true)
end

local function findPlantableItems()
	local found = {}
	local items = workspace:FindFirstChild("Items")
	if items then
		for _, obj in ipairs(items:GetChildren()) do
			local n = obj.Name:lower()
			if n:find("sapling") or n:find("seed") or n:find("twig") or n:find("branch") or n:find("stick") then
				table.insert(found, obj)
			end
		end
	end
	local bp = LocalPlayer:FindFirstChild("Backpack")
	if bp then
		for _, tool in ipairs(bp:GetChildren()) do
			local n = tool.Name:lower()
			if n:find("sapling") or n:find("seed") or n:find("twig") or n:find("branch") then
				table.insert(found, tool)
			end
		end
	end
	return found
end

local function getBestWeapon(autoEquip)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local lists = {char, LocalPlayer:FindFirstChild("Backpack"), LocalPlayer:FindFirstChild("Inventory")}
	for idx, container in ipairs(lists) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				local n = string.lower(item.Name)
				if n:find("axe", 1, true) or n:find("saw", 1, true) or n:find("sword", 1, true) or n:find("spear", 1, true) or n:find("knife", 1, true) or n:find("bat", 1, true) or n:find("club", 1, true) then
					if idx == 2 and autoEquip and hum and item:IsA("Tool") then
						pcall(function() hum:EquipTool(item) end)
					end
					return item
				end
			end
		end
	end
	return char and char:FindFirstChildOfClass("Tool") or nil
end

-- สายโหด: คืนค่าอาวุธอะไรก็ได้ที่มี (ถืออยู่ / ในกระเป๋า / หรือ Fallback ออบเจกต์ใด ๆ เพื่อสร้างดาเมจได้เสมอ)
local function getAnyWeaponBrutal(autoEquip)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local held = char and char:FindFirstChildOfClass("Tool")
	if held then return held end

	for _, container in ipairs({LocalPlayer:FindFirstChild("Backpack"), LocalPlayer:FindFirstChild("Inventory"), char}) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") then
					if autoEquip and hum then
						pcall(function() hum:EquipTool(item) end)
					end
					return item
				end
			end
		end
	end

	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	return held or hrp or char
end

local function getMainFireModel()
	local map = workspace:FindFirstChild("Map")
	local camp = map and map:FindFirstChild("Campground")
	return camp and camp:FindFirstChild("MainFire")
end

local function getCampfireCFrame()
	local mainFire = getMainFireModel()
	if mainFire then
		local children = mainFire:GetChildren()
		local targetPart = (children[3] and children[3]:FindFirstChild("Meshes/log_Cylinder")) or mainFire:FindFirstChild("Meshes/log_Cylinder", true)
		if targetPart and targetPart:IsA("BasePart") then return targetPart.CFrame end
		return mainFire:GetPivot()
	end
	return nil
end

local function getCampfireBurnPart()
	local mainFire = getMainFireModel()
	if mainFire then
		for _, desc in ipairs(mainFire:GetDescendants()) do
			local n = desc.Name:lower()
			if desc:IsA("BasePart") and (n:find("fire") or n:find("zone") or n:find("burn") or n:find("center") or n:find("hit")) then
				return desc
			end
		end
		local children = mainFire:GetChildren()
		local targetPart = (children[3] and children[3]:FindFirstChild("Meshes/log_Cylinder")) or mainFire:FindFirstChild("Meshes/log_Cylinder", true)
		if targetPart and targetPart:IsA("BasePart") then return targetPart end
	end
	return nil
end

local function getCraftingBenchModel()
	local map = workspace:FindFirstChild("Map")
	local camp = map and map:FindFirstChild("Campground")
	if camp then
		for _, obj in ipairs(camp:GetChildren()) do
			local n = obj.Name:lower()
			if n:find("craft") or n:find("bench") or n:find("grinder") then
				return obj
			end
		end
	end
	return nil
end

local function getCraftingBenchCFrame()
	local bench = getCraftingBenchModel()
	if bench then
		local cf = bench:IsA("Model") and bench:GetPivot() or (bench:IsA("BasePart") and bench.CFrame)
		if cf then return cf end
	end
	return getCampfireCFrame()
end

local function trySubmitItemToStation(item, mode)
	if not (item and item.Parent) then return end
	if mode ~= "Campfire" then return end
	local burnPart = getCampfireBurnPart()
	local itemPart = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart")
	if itemPart and firetouchinterest and burnPart then
		pcall(function()
			firetouchinterest(itemPart, burnPart, 0)
			firetouchinterest(itemPart, burnPart, 1)
		end)
	end
end

-- ดึงมาจำลองเสร็จแล้วปล่อยของตกลงมาตามปกติ (Anchored = false, CanCollide = true, ไม่ฝืนแรง)
local function executeNormalDrop15m(item, destCF, indexOffset)
	if not (item and item.Parent and destCF) then return end

	local row = math.floor((indexOffset - 1) / 5)
	local col = ((indexOffset - 1) % 5) - 2
	local spreadX = col * 1.45
	local spreadZ = -row * 1.45

	local dropCF = CFrame.new(
		destCF.Position.X + spreadX,
		destCF.Position.Y + DROP_HEIGHT_METERS,
		destCF.Position.Z + spreadZ
	)

	local dragRemote = getDragRemote()
	if dragRemote then
		pcall(function() dragRemote:FireServer(item) end)
	end

	if item:IsA("Model") then
		pcall(function() item:PivotTo(dropCF) end)
		for _, p in ipairs(item:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored = false
				p.CanCollide = true
			end
		end
	elseif item:IsA("BasePart") then
		item.CFrame = dropCF
		item.Anchored = false
		item.CanCollide = true
	end

	if getgenv().WarpTarget == "Campfire" then
		trySubmitItemToStation(item, "Campfire")
	end
end

-- ==============================================================================
-- หน้า 1: ระบบตัดไม้
-- ==============================================================================
local chopActionDelay = 0.06
getgenv().AutoCollectLogs = false
getgenv().AutoFeedFire = false

local ChopBtn = createButton(ChopPage, "🪓 ระบบตัดไม้อัตโนมัติ: ปิด (OFF)", Color3.fromRGB(205, 65, 40), 1, 36)

local ChopModeBtn = createButton(ChopPage, "🌲 โหมดตัดไม้: ตัดทั้งหมด (คลิกเปลี่ยน)", Color3.fromRGB(165, 95, 35), 2, 32)
ChopModeBtn.MouseButton1Click:Connect(function()
	if chopSizeMode == "ALL" then
		chopSizeMode = "SMALL"
		ChopModeBtn.Text = "🌱 โหมดตัดไม้: เฉพาะต้นเล็กอย่างเดียว (คลิกเปลี่ยน)"
		ChopModeBtn.BackgroundColor3 = Color3.fromRGB(55, 155, 95)
	elseif chopSizeMode == "SMALL" then
		chopSizeMode = "BIG"
		ChopModeBtn.Text = "🌳 โหมดตัดไม้: เฉพาะต้นใหญ่เท่านั้น (คลิกเปลี่ยน)"
		ChopModeBtn.BackgroundColor3 = Color3.fromRGB(145, 75, 195)
	else
		chopSizeMode = "ALL"
		ChopModeBtn.Text = "🌲 โหมดตัดไม้: ตัดทั้งหมด (คลิกเปลี่ยน)"
		ChopModeBtn.BackgroundColor3 = Color3.fromRGB(165, 95, 35)
	end
end)

local AxeInfo = Instance.new("TextLabel")
AxeInfo.Size = UDim2.new(0.95, 0, 0, 18)
AxeInfo.LayoutOrder = 3
AxeInfo.BackgroundTransparency = 1
AxeInfo.Text = "🪓 อาวุธ/ขวาน: รอตรวจสอบ..."
AxeInfo.TextColor3 = Color3.fromRGB(255, 195, 120)
AxeInfo.Font = Enum.Font.GothamBold
AxeInfo.TextSize = 11
AxeInfo.TextXAlignment = Enum.TextXAlignment.Left
AxeInfo.ZIndex = 4
AxeInfo.Parent = ChopPage

local TreeInfo = Instance.new("TextLabel")
TreeInfo.Size = UDim2.new(0.95, 0, 0, 18)
TreeInfo.LayoutOrder = 4
TreeInfo.BackgroundTransparency = 1
TreeInfo.Text = "🎯 เป้าหมายต้นไม้: รอเปิดใช้งาน"
TreeInfo.TextColor3 = Color3.fromRGB(240, 225, 205)
TreeInfo.Font = Enum.Font.Gotham
TreeInfo.TextSize = 11
TreeInfo.TextXAlignment = Enum.TextXAlignment.Left
TreeInfo.ZIndex = 4
TreeInfo.Parent = ChopPage

local HpBarFrame = Instance.new("Frame")
HpBarFrame.Size = UDim2.new(0.95, 0, 0, 22)
HpBarFrame.LayoutOrder = 5
HpBarFrame.BackgroundColor3 = Color3.fromRGB(54, 41, 31)
HpBarFrame.BorderSizePixel = 0
HpBarFrame.ZIndex = 4
HpBarFrame.Parent = ChopPage
Instance.new("UICorner", HpBarFrame).CornerRadius = UDim.new(0, 6)

local HpFillBar = Instance.new("Frame")
HpFillBar.Size = UDim2.new(0, 0, 1, 0)
HpFillBar.BackgroundColor3 = Color3.fromRGB(75, 175, 75)
HpFillBar.BorderSizePixel = 0
HpFillBar.ZIndex = 5
HpFillBar.Parent = HpBarFrame
Instance.new("UICorner", HpFillBar).CornerRadius = UDim.new(0, 6)

local HpLabel = Instance.new("TextLabel")
HpLabel.Size = UDim2.new(1, 0, 1, 0)
HpLabel.BackgroundTransparency = 1
HpLabel.Text = "0 / 0"
HpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
HpLabel.Font = Enum.Font.GothamBold
HpLabel.TextSize = 11
HpLabel.ZIndex = 6
HpLabel.Parent = HpBarFrame

createSlider(ChopPage, "📏 ระยะตัดไม้ (10-100)", 10, 100, settingsVal.ChopRange, 0, 6, function(v)
	settingsVal.ChopRange = v
end)

local AutoLogBtn = createButton(ChopPage, "🪵 ดูดท่อนไม้เข้าตัวอัตโนมัติ: ปิด", Color3.fromRGB(180, 55, 55), 7, 32)
local AutoFeedBtn = createButton(ChopPage, "🔥 เติมเชื้อเพลิง/ไม้เข้ากองไฟออโต้: ปิด", Color3.fromRGB(180, 55, 55), 8, 32)

AutoLogBtn.MouseButton1Click:Connect(function()
	getgenv().AutoCollectLogs = not getgenv().AutoCollectLogs
	AutoLogBtn.Text = getgenv().AutoCollectLogs and "🪵 ดูดท่อนไม้เข้าตัวอัตโนมัติ: เปิด" or "🪵 ดูดท่อนไม้เข้าตัวอัตโนมัติ: ปิด"
	AutoLogBtn.BackgroundColor3 = getgenv().AutoCollectLogs and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
end)

AutoFeedBtn.MouseButton1Click:Connect(function()
	getgenv().AutoFeedFire = not getgenv().AutoFeedFire
	AutoFeedBtn.Text = getgenv().AutoFeedFire and "🔥 เติมเชื้อเพลิง/ไม้เข้ากองไฟออโต้: เปิด" or "🔥 เติมเชื้อเพลิง/ไม้เข้ากองไฟออโต้: ปิด"
	AutoFeedBtn.BackgroundColor3 = getgenv().AutoFeedFire and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
end)

ChopBtn.MouseButton1Click:Connect(function()
	isChopping = not isChopping
	if isChopping then
		ChopBtn.Text = "🟢 ระบบตัดไม้อัตโนมัติ: เปิด (ON)"
		ChopBtn.BackgroundColor3 = Color3.fromRGB(65, 155, 70)
		TreeInfo.Text = "🌲 กำลังค้นหาต้นไม้..."
	else
		ChopBtn.Text = "🪓 ระบบตัดไม้อัตโนมัติ: ปิด (OFF)"
		ChopBtn.BackgroundColor3 = Color3.fromRGB(205, 65, 40)
		TreeInfo.Text = "🎯 เป้าหมายต้นไม้: ปิดการทำงาน"
		HpFillBar.Size = UDim2.new(0, 0, 1, 0); HpLabel.Text = "0 / 0"
	end
end)

-- ==============================================================================
-- หน้า 2: ระบบต่อสู้ & สตั๊นท์ & กล่อง & ประตู & กิน & เก็บของ & ปลูก
-- ==============================================================================
getgenv().KillAura = false
getgenv().AutoChest = false
getgenv().AutoEat = false
getgenv().AutoPlant = false
getgenv().BounceRabbit = false
getgenv().AutoLootPrompt = false
getgenv().AutoOpenDoors = false
getgenv().AutoPickupGear = false
local KILL_DISTANCE = 100

local function isChestObj(obj)
	local n = obj.Name:lower()
	return n:find("chest") or n:find("crate") or n:find("box")
end

local function openAllChestsOnce()
	if not fireproximityprompt then return 0 end
	local opened = 0
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local p, m = desc.Parent, desc.Parent and desc.Parent:FindFirstAncestorOfClass("Model")
			if (p and isChestObj(p)) or (m and isChestObj(m)) then
				pcall(function() fireproximityprompt(desc) end)
				opened += 1
			end
		end
	end
	return opened
end

local KillBtn = createButton(CombatPage, "⚔️ Kill Aura สายโหด (ใช้อาวุธอะไรก็ได้ 100m) : ปิด", Color3.fromRGB(180, 55, 55), 1, 34)
local OpenAllChestBtn = createButton(CombatPage, "⚡ เปิดกล่องสมบัติทั้งหมดทีเดียว (Open All)", Color3.fromRGB(215, 130, 35), 2, 32)
local ChestBtn = createButton(CombatPage, "📦 เปิดกล่องสมบัติออโต้ (ระยะใกล้) : ปิด", Color3.fromRGB(180, 55, 55), 3, 32)
local AutoDoorsBtn = createButton(CombatPage, "🚪 เปิดประตู/ตู้เซฟอัตโนมัติ (Auto Doors) : ปิด", Color3.fromRGB(180, 55, 55), 4, 32)
local AutoPickupBtn = createButton(CombatPage, "🎒 เก็บของ/อาวุธใกล้ตัวเข้าตัวออโต้ : ปิด", Color3.fromRGB(180, 55, 55), 5, 32)
local AutoLootBtn = createButton(CombatPage, "🤲 กดเก็บของรอบตัวอัตโนมัติ (Auto Loot) : ปิด", Color3.fromRGB(180, 55, 55), 6, 32)
local AutoEatBtn = createButton(CombatPage, "🍖 กินอาหารในแมพ Auto (RequestConsumeItem) : ปิด", Color3.fromRGB(180, 55, 55), 7, 32)
local BounceRabbitBtn = createButton(CombatPage, "🐇 ระบบเด้งกระต่าย (Bounce Rabbit) : ปิด", Color3.fromRGB(180, 55, 55), 8, 32)

local StunDeerBtn = createButton(CombatPage, "🦌 สตั๊นท์กวาง (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 9, 32)
local StunCatBtn = createButton(CombatPage, "🐱 สตั๊นท์แมว (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 10, 32)
local StunOwlBtn = createButton(CombatPage, "🦉 สตั๊นท์นกฮูก (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 11, 32)
local StunAlphaBtn = createButton(CombatPage, "🐺 สตั๊นท์หมาป่าอัลฟ่า (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 12, 32)
local StunWolfBtn = createButton(CombatPage, "🐕 สตั๊นท์หมาธรรมดา (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 13, 32)
local StunBearBtn = createButton(CombatPage, "🐻 สตั๊นท์หมี (เดินไม่ได้/ไม่ค้าง) : ปิด", Color3.fromRGB(180, 55, 55), 14, 32)

local AutoPlantBtn = createButton(CombatPage, "🌱 ปลูกกิ่งไม้ออโต้ทำกำแพง : ปิด", Color3.fromRGB(180, 55, 55), 15, 34)
createSlider(CombatPage, "⭕ ขนาดวงกลมกำแพงกิ่งไม้ (1-1000)", 1, 1000, settingsVal.PlantRadius, 0, 16, function(v)
	settingsVal.PlantRadius = v
end)
createSlider(CombatPage, "📐 ระยะห่างกิ่งไม้ในกำแพง (1-100)", 1, 100, settingsVal.PlantSpacing, 0, 17, function(v)
	settingsVal.PlantSpacing = v
end)

local function bindStunToggle(btn, key, label)
	btn.MouseButton1Click:Connect(function()
		stunFlags[key] = not stunFlags[key]
		btn.Text = label .. (stunFlags[key] and " : เปิด" or " : ปิด")
		btn.BackgroundColor3 = stunFlags[key] and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
	end)
end

bindStunToggle(StunDeerBtn, "StunDeer", "🦌 สตั๊นท์กวาง (เดินไม่ได้/ไม่ค้าง)")
bindStunToggle(StunCatBtn, "StunCat", "🐱 สตั๊นท์แมว (เดินไม่ได้/ไม่ค้าง)")
bindStunToggle(StunOwlBtn, "StunOwl", "🦉 สตั๊นท์นกฮูก (เดินไม่ได้/ไม่ค้าง)")
bindStunToggle(StunAlphaBtn, "StunAlphaWolf", "🐺 สตั๊นท์หมาป่าอัลฟ่า (เดินไม่ได้/ไม่ค้าง)")
bindStunToggle(StunWolfBtn, "StunWolf", "🐕 สตั๊นท์หมาธรรมดา (เดินไม่ได้/ไม่ค้าง)")
bindStunToggle(StunBearBtn, "StunBear", "🐻 สตั๊นท์หมี (เดินไม่ได้/ไม่ค้าง)")

KillBtn.MouseButton1Click:Connect(function()
	getgenv().KillAura = not getgenv().KillAura
	KillBtn.Text = getgenv().KillAura and "⚔️ Kill Aura สายโหด (ใช้อาวุธอะไรก็ได้ 100m) : เปิด" or "⚔️ Kill Aura สายโหด (ใช้อาวุธอะไรก็ได้ 100m) : ปิด"
	KillBtn.BackgroundColor3 = getgenv().KillAura and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
end)

OpenAllChestBtn.MouseButton1Click:Connect(function()
	local n = openAllChestsOnce()
	OpenAllChestBtn.Text = "⚡ เปิดกล่องทั้งหมดแล้ว (" .. tostring(n) .. " กล่อง)"
	task.wait(1.5)
	OpenAllChestBtn.Text = "⚡ เปิดกล่องสมบัติทั้งหมดทีเดียว (Open All)"
end)

local function bindSimpleToggle(btn, key, onText, offText)
	btn.MouseButton1Click:Connect(function()
		getgenv()[key] = not getgenv()[key]
		btn.Text = getgenv()[key] and onText or offText
		btn.BackgroundColor3 = getgenv()[key] and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
	end)
end

bindSimpleToggle(ChestBtn, "AutoChest", "📦 เปิดกล่องสมบัติออโต้ (ระยะใกล้) : เปิด", "📦 เปิดกล่องสมบัติออโต้ (ระยะใกล้) : ปิด")
bindSimpleToggle(AutoDoorsBtn, "AutoOpenDoors", "🚪 เปิดประตู/ตู้เซฟอัตโนมัติ (Auto Doors) : เปิด", "🚪 เปิดประตู/ตู้เซฟอัตโนมัติ (Auto Doors) : ปิด")
bindSimpleToggle(AutoPickupBtn, "AutoPickupGear", "🎒 เก็บของ/อาวุธใกล้ตัวเข้าตัวออโต้ : เปิด", "🎒 เก็บของ/อาวุธใกล้ตัวเข้าตัวออโต้ : ปิด")
bindSimpleToggle(AutoLootBtn, "AutoLootPrompt", "🤲 กดเก็บของรอบตัวอัตโนมัติ (Auto Loot) : เปิด", "🤲 กดเก็บของรอบตัวอัตโนมัติ (Auto Loot) : ปิด")
bindSimpleToggle(AutoEatBtn, "AutoEat", "🍖 กินอาหารในแมพ Auto (RequestConsumeItem) : เปิด", "🍖 กินอาหารในแมพ Auto (RequestConsumeItem) : ปิด")
bindSimpleToggle(BounceRabbitBtn, "BounceRabbit", "🐇 ระบบเด้งกระต่าย (Bounce Rabbit) : เปิด", "🐇 ระบบเด้งกระต่าย (Bounce Rabbit) : ปิด")
bindSimpleToggle(AutoPlantBtn, "AutoPlant", "🌱 ปลูกกิ่งไม้ออโต้ทำกำแพง : เปิด", "🌱 ปลูกกิ่งไม้ออโต้ทำกำแพง : ปิด")

-- ==============================================================================
-- หน้า 3: ระบบบิน & FPS Boost & เปิดแมพ & ช่วยเด็ก & ESP
-- ==============================================================================
getgenv().Fullbright = false
getgenv().SpeedBoost = false
getgenv().Noclip = false
getgenv().InfiniteJump = false
getgenv().IsRevealing = false
getgenv().AutoSaveKids = false
getgenv().FlyEnabled = false
getgenv().FPSBoost = false

local FPSBtn = createButton(MapPage, "🚀 โหมดเพิ่ม FPS / ลดแลค (FPS Boost) : ปิด", Color3.fromRGB(180, 55, 55), 1, 34)
local FlyBtn = createButton(MapPage, "🕊️ ระบบบิน (Fly Mode) : ปิด", Color3.fromRGB(180, 55, 55), 2, 34)
createSlider(MapPage, "🕊️ ปรับความเร็วบิน (10-100)", 10, 100, settingsVal.FlySpeed, 0, 3, function(v)
	settingsVal.FlySpeed = v
end)

local SpeedBtn = createButton(MapPage, "⚡ วิ่งไวพิเศษ (เปิด/ปิด) : ปิด", Color3.fromRGB(180, 55, 55), 4, 32)
createSlider(MapPage, "⚡ ปรับความเร็ววิ่ง (10-100)", 10, 100, settingsVal.WalkSpeed, 0, 5, function(v)
	settingsVal.WalkSpeed = v
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum and getgenv().SpeedBoost and not getgenv().FlyEnabled then
		hum.WalkSpeed = v
	end
end)

local SaveKidsBtn = createButton(MapPage, "👶 ช่วยเด็ก 4 คน Auto (1→2→3→4 ข้ามคนในกองไฟ)", Color3.fromRGB(45, 135, 185), 6, 34)
local WarpSnowBtn = createButton(MapPage, "❄️ วาร์ปไปไบโอมหิมะ (Snow Biome)", Color3.fromRGB(70, 165, 225), 7, 32)
local WarpLavaBtn = createButton(MapPage, "🌋 วาร์ปไปไบโอมลาวา (Lava Biome)", Color3.fromRGB(215, 75, 45), 8, 32)
local WarpFireBtn = createButton(MapPage, "🔥 วาร์ปตัวละครกลับกองไฟ", Color3.fromRGB(50, 115, 200), 9, 32)
local WarpCraftBtn = createButton(MapPage, "🛠️ วาร์ปตัวละครไปโต๊ะคราฟต์", Color3.fromRGB(65, 125, 190), 10, 32)

createSlider(MapPage, "📏 ระยะขยายเปิดแมพต่อรอบ (1-100m)", 1, 100, settingsVal.RevealStep, 0, 11, function(v)
	settingsVal.RevealStep = v
end)
createSlider(MapPage, "🚀 ความเร็วเปิดแมพ (20-300)", 20, 300, settingsVal.RevealSpeed, 0, 12, function(v)
	settingsVal.RevealSpeed = v
end)
local RevealMapBtn = createButton(MapPage, "🗺️ เปิดแมพ (ปรับระยะ 1-100m & ความเร็วได้)", Color3.fromRGB(145, 75, 195), 13, 34)

local AntiAFKBtn = createButton(MapPage, "🛡️ ระบบกันหลุด AFK : เปิด", Color3.fromRGB(45, 165, 85), 14, 32)
local FullbrightBtn = createButton(MapPage, "☀️ มองกลางคืนสว่าง + ลบหมอก : ปิด", Color3.fromRGB(180, 55, 55), 15, 32)
local NoclipBtn = createButton(MapPage, "👻 เดินทะลุสิ่งกีดขวาง (Noclip) : ปิด", Color3.fromRGB(180, 55, 55), 16, 32)
local InfJumpBtn = createButton(MapPage, "🦘 กระโดดไม่จำกัด (Infinite Jump) : ปิด", Color3.fromRGB(180, 55, 55), 17, 32)

local function applyFPSBoost()
	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 100000
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Smoke") or desc:IsA("Sparkles") then
				desc.Enabled = false
			elseif desc:IsA("Decal") or desc:IsA("Texture") then
				desc.Transparency = 1
			elseif desc:IsA("BasePart") and desc.Material ~= Enum.Material.Neon then
				desc.Material = Enum.Material.SmoothPlastic
				desc.CastShadow = false
			end
		end
	end)
end

FPSBtn.MouseButton1Click:Connect(function()
	getgenv().FPSBoost = not getgenv().FPSBoost
	FPSBtn.Text = getgenv().FPSBoost and "🚀 โหมดเพิ่ม FPS / ลดแลค (FPS Boost) : เปิด" or "🚀 โหมดเพิ่ม FPS / ลดแลค (FPS Boost) : ปิด"
	FPSBtn.BackgroundColor3 = getgenv().FPSBoost and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
	if getgenv().FPSBoost then applyFPSBoost() end
end)

local espDefinitions = {
	{key = "Kids", label = "👶 ESP เด็ก 4 คน (ไม่จำกัดระยะ)"},
	{key = "Enemies", label = "💀 ESP ศัตรู/มอนสเตอร์ (ไม่จำกัดระยะ)"},
	{key = "Animals", label = "🐺 ESP หมาป่า/หมี/กวาง/กระต่าย (ไม่จำกัดระยะ)"},
	{key = "Chests", label = "📦 ESP กล่องสมบัติ (ไม่จำกัดระยะ)"},
	{key = "Diamonds", label = "💎 ESP เพชร/อัญมณี (ไม่จำกัดระยะ)"},
	{key = "Gear", label = "🪚 ESP เลื่อย/ขวาน/ไฟฉาย/กระเป๋า (ไม่จำกัดระยะ)"},
	{key = "FuelWood", label = "🪵 ESP ไม้/เชื้อเพลิง/ไฟ (ไม่จำกัดระยะ)"},
	{key = "Food", label = "🍖 ESP อาหาร/เนื้อ/ผลไม้ (ไม่จำกัดระยะ)"}
}

local function getESPAdorneePart(target)
	if not target or not target.Parent then return nil end
	if target:IsA("BasePart") then return target end
	if target:IsA("Model") then
		return target:FindFirstChild("HumanoidRootPart")
			or target:FindFirstChild("Head")
			or target.PrimaryPart
			or target:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function applyESPToTarget(target, labelText, color)
	if not target or not target.Parent then return end
	local adorneePart = getESPAdorneePart(target)
	if not adorneePart then return end

	local hl = target:FindFirstChild("99NightsESP_Highlight")
	if not hl then
		hl = Instance.new("Highlight")
		hl.Name = "99NightsESP_Highlight"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.45
		hl.OutlineTransparency = 0
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.Adornee = target
		hl.Parent = target
		table.insert(activeESPInstances, hl)
	end
	hl.FillColor = color

	local bb = target:FindFirstChild("99NightsESP_Tag")
	if not bb then
		bb = Instance.new("BillboardGui")
		bb.Name = "99NightsESP_Tag"
		bb.Size = UDim2.new(0, 160, 0, 26)
		bb.StudsOffset = Vector3.new(0, 2.5, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = math.huge
		bb.Adornee = adorneePart
		bb.Parent = target
		table.insert(activeESPInstances, bb)

		local txt = Instance.new("TextLabel")
		txt.Name = "ESPLabel"
		txt.Parent = bb
		txt.BackgroundTransparency = 1
		txt.Size = UDim2.new(1, 0, 1, 0)
		txt.Font = Enum.Font.GothamBold
		txt.TextStrokeTransparency = 0.1
		txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		txt.TextSize = 12
	end
	bb.Adornee = adorneePart
	local lbl = bb:FindFirstChild("ESPLabel")
	if lbl then
		lbl.Text = labelText
		lbl.TextColor3 = color
	end
end

local function resolveESPSubject(obj, char)
	if not obj or obj == char then return nil end
	if Players:GetPlayerFromCharacter(obj) then return nil end
	if obj:IsA("Model") then
		return obj
	elseif obj:IsA("BasePart") then
		local ancModel = obj:FindFirstAncestorOfClass("Model")
		if ancModel and ancModel ~= char and ancModel ~= workspace then
			local parentIsFolder = ancModel.Parent == workspace or (workspace:FindFirstChild("Items") and ancModel:IsDescendantOf(workspace.Items)) or (workspace:FindFirstChild("Characters") and ancModel:IsDescendantOf(workspace.Characters))
			if parentIsFolder then
				return ancModel
			end
		end
		return obj
	end
	return nil
end

local nextOrder = 17
for _, itemDef in ipairs(espDefinitions) do
	nextOrder += 1
	local eBtn = createButton(MapPage, itemDef.label .. " : ปิด", Color3.fromRGB(180, 55, 55), nextOrder, 30)
	eBtn.MouseButton1Click:Connect(function()
		espFlags[itemDef.key] = not espFlags[itemDef.key]
		eBtn.Text = itemDef.label .. (espFlags[itemDef.key] and " : เปิด" or " : ปิด")
		eBtn.BackgroundColor3 = espFlags[itemDef.key] and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
		clearAllESP()
	end)
end

local flyBV, flyBG
local function stopFly()
	if flyBV then flyBV:Destroy(); flyBV = nil end
	if flyBG then flyBG:Destroy(); flyBG = nil end
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	stopFly()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum) then return end

	hum.PlatformStand = true
	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	flyBV.Velocity = Vector3.zero
	flyBV.Parent = root

	flyBG = Instance.new("BodyGyro")
	flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	flyBG.P = 9000
	flyBG.CFrame = root.CFrame
	flyBG.Parent = root
end

FlyBtn.MouseButton1Click:Connect(function()
	getgenv().FlyEnabled = not getgenv().FlyEnabled
	FlyBtn.Text = getgenv().FlyEnabled and "🕊️ ระบบบิน (Fly Mode) : เปิด" or "🕊️ ระบบบิน (Fly Mode) : ปิด"
	FlyBtn.BackgroundColor3 = getgenv().FlyEnabled and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
	if getgenv().FlyEnabled then startFly() else stopFly() end
end)

RunService.RenderStepped:Connect(function()
	if getgenv().FlyEnabled then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local cam = workspace.CurrentCamera
		if root and hum and cam then
			if not flyBV or not flyBV.Parent then startFly() end
			local dir = hum.MoveDirection
			local flySpeed = settingsVal.FlySpeed
			local vel = Vector3.zero
			if dir.Magnitude > 0 then
				local forward = cam.CFrame.LookVector
				local moveFlat = Vector3.new(dir.X, 0, dir.Z)
				local pitchY = (moveFlat:Dot(forward.Unit)) * forward.Y * flySpeed
				vel = Vector3.new(dir.X * flySpeed, pitchY, dir.Z * flySpeed)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.new(0, flySpeed * 0.7, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel -= Vector3.new(0, flySpeed * 0.7, 0) end
			if flyBV then flyBV.Velocity = vel end
			if flyBG then flyBG.CFrame = CFrame.lookAt(root.Position, root.Position + cam.CFrame.LookVector) end
		end
	elseif flyBV or flyBG then
		stopFly()
	end
end)

local function tpRoot(cf)
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if root and cf then root.CFrame = cf; return true end
	return false
end

local function findBiomeCFrame(biomeType)
	local keywords = biomeType == "snow"
		and {"snow", "ice", "frost", "winter", "blizzard", "glacier"}
		or {"lava", "volcano", "magma", "ember", "hell", "ash"}

	for _, rootObj in ipairs({workspace:FindFirstChild("Map"), workspace:FindFirstChild("Biomes"), workspace}) do
		if rootObj then
			for _, desc in ipairs(rootObj:GetDescendants()) do
				local n = desc.Name:lower()
				for _, kw in ipairs(keywords) do
					if n:find(kw, 1, true) then
						if desc:IsA("BasePart") and desc.Size.Magnitude > 15 then
							return desc.CFrame + Vector3.new(0, 6, 0)
						elseif desc:IsA("Model") then
							local ok, cf = pcall(function() return desc:GetPivot() end)
							if ok and cf then return cf + Vector3.new(0, 6, 0) end
						end
					end
				end
			end
		end
	end
	return nil
end

WarpSnowBtn.MouseButton1Click:Connect(function()
	local cf = findBiomeCFrame("snow")
	if cf then tpRoot(cf) else WarpSnowBtn.Text = "❄️ ไม่พบไบโอมหิมะในแมพ"; task.wait(1.5); WarpSnowBtn.Text = "❄️ วาร์ปไปไบโอมหิมะ (Snow Biome)" end
end)

WarpLavaBtn.MouseButton1Click:Connect(function()
	local cf = findBiomeCFrame("lava")
	if cf then tpRoot(cf) else WarpLavaBtn.Text = "🌋 ไม่พบไบโอมลาวาในแมพ"; task.wait(1.5); WarpLavaBtn.Text = "🌋 วาร์ปไปไบโอมลาวา (Lava Biome)" end
end)

WarpFireBtn.MouseButton1Click:Connect(function()
	local cf = getCampfireCFrame()
	if cf then tpRoot(cf + Vector3.new(0, 5, 0)) end
end)

WarpCraftBtn.MouseButton1Click:Connect(function()
	local cf = getCraftingBenchCFrame()
	if cf then tpRoot(cf + Vector3.new(0, 4, 0)) end
end)

RevealMapBtn.MouseButton1Click:Connect(function()
	if getgenv().IsRevealing then
		getgenv().IsRevealing = false
		RevealMapBtn.Text = "🗺️ เปิดแมพ (ปรับระยะ 1-100m & ความเร็วได้)"
		RevealMapBtn.BackgroundColor3 = Color3.fromRGB(145, 75, 195)
		return
	end

	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local fireCFrame = getCampfireCFrame()
	if not (root and fireCFrame) then return end

	getgenv().IsRevealing = true
	RevealMapBtn.BackgroundColor3 = Color3.fromRGB(215, 140, 40)

	task.spawn(function()
		local centerPos = fireCFrame.Position
		local maxRadius = 1100
		local currentRadius = math.clamp(settingsVal.RevealStep or 10, 1, 100)
		local currentAngle = 0

		local bv = Instance.new("BodyVelocity")
		bv.Velocity = Vector3.zero
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Parent = root

		local lastTime = os.clock()
		while getgenv().IsRevealing and currentRadius <= maxRadius do
			local now = os.clock()
			local dt = now - lastTime
			lastTime = now
			if not (root and root.Parent) then break end

			local radiusStep = math.clamp(settingsVal.RevealStep or 10, 1, 100)
			local moveSpeed = math.clamp(settingsVal.RevealSpeed or 140, 20, 300)

			local angularSpeed = moveSpeed / math.max(currentRadius, 1)
			local angleDelta = angularSpeed * dt
			currentAngle += angleDelta
			currentRadius += radiusStep * (angleDelta / (2 * math.pi))

			RevealMapBtn.Text = "เปิดแมพ (" .. tostring(radiusStep) .. "m | รัศมี " .. tostring(math.floor(currentRadius)) .. "m) กดหยุด"

			root.CFrame = CFrame.new(
				centerPos.X + math.cos(currentAngle) * currentRadius,
				centerPos.Y + 40,
				centerPos.Z + math.sin(currentAngle) * currentRadius
			)
			RunService.Heartbeat:Wait()
		end

		if bv then bv:Destroy() end
		if root and root.Parent then root.CFrame = fireCFrame + Vector3.new(0, 5, 0) end
		getgenv().IsRevealing = false
		RevealMapBtn.Text = "🗺️ เปิดแมพ (ปรับระยะ 1-100m & ความเร็วได้)"
		RevealMapBtn.BackgroundColor3 = Color3.fromRGB(145, 75, 195)
	end)
end)

local function isKidInFire(kid)
	local kidCF = kid:IsA("Model") and kid:GetPivot() or (kid:IsA("BasePart") and kid.CFrame)
	if not kidCF then return false end
	local mainFire = getMainFireModel()
	if mainFire and (kidCF.Position - mainFire:GetPivot().Position).Magnitude <= 14 then return true end
	for _, desc in ipairs(kid:GetDescendants()) do
		if desc:IsA("Fire") and desc.Enabled then return true end
	end
	return false
end

local function isActualKidCharacter(obj, char)
	if obj == char then return false end
	local model = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
	if not model or model == char then return false end
	if workspace:FindFirstChild("Items") and model:IsDescendantOf(workspace.Items) then return false end
	local n = model.Name:lower()
	if n:find("tent") or n:find("house") or n:find("cage") or n:find("door") or n:find("item") or n:find("scrap") or n:find("tool") or n:find("toy") or n:find("plush") or n:find("bone") or n:find("egg") then
		return false
	end
	return (model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")) ~= nil
end

SaveKidsBtn.MouseButton1Click:Connect(function()
	if getgenv().AutoSaveKids then
		getgenv().AutoSaveKids = false
		SaveKidsBtn.Text = "👶 ช่วยเด็ก 4 คน Auto (1→2→3→4 ข้ามคนในกองไฟ)"
		SaveKidsBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 185)
		return
	end

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local originalCFrame = root.CFrame
	getgenv().AutoSaveKids = true
	SaveKidsBtn.BackgroundColor3 = Color3.fromRGB(215, 140, 40)

	task.spawn(function()
		local kidSlots = {
			{"spino", "dino", "kid1", "kid 1", "child1"},
			{"kraken", "kid2", "kid 2", "child2"},
			{"squid", "kid3", "kid 3", "child3"},
			{"koala", "kid4", "kid 4", "child4"}
		}

		local foundKidsList = {}
		for _, keywords in ipairs(kidSlots) do
			for _, rootSearch in ipairs({workspace:FindFirstChild("Characters"), workspace}) do
				if rootSearch then
					for _, desc in ipairs(rootSearch:GetDescendants()) do
						local n = desc.Name:lower()
						for _, kw in ipairs(keywords) do
							if n:find(kw, 1, true) then
								local m = desc:IsA("Model") and desc or desc:FindFirstAncestorOfClass("Model")
								if m and isActualKidCharacter(m, char) and not table.find(foundKidsList, m) then
									table.insert(foundKidsList, m); break
								end
							end
						end
					end
				end
			end
		end

		if #foundKidsList < 4 and workspace:FindFirstChild("Characters") then
			for _, m in ipairs(workspace.Characters:GetChildren()) do
				local n = m.Name:lower()
				if (n:find("kid") or n:find("child")) and isActualKidCharacter(m, char) and not table.find(foundKidsList, m) then
					table.insert(foundKidsList, m)
					if #foundKidsList >= 4 then break end
				end
			end
		end

		if #foundKidsList == 0 then
			SaveKidsBtn.Text = "ไม่พบตัวละครเด็กในแมพ!"; task.wait(2)
		else
			for i, kid in ipairs(foundKidsList) do
				if not getgenv().AutoSaveKids then break end
				if not (kid and kid.Parent) then continue end
				if isKidInFire(kid) then
					SaveKidsBtn.Text = "ข้ามคนที่ " .. i .. " (" .. kid.Name .. " อยู่ในกองไฟ!)"
					task.wait(0.8); continue
				end
				local kidCF = kid:IsA("Model") and kid:GetPivot() or nil
				if kidCF and root and root.Parent then
					root.CFrame = kidCF + Vector3.new(0, 3, 2)
					local waitTimer = 0
					while getgenv().AutoSaveKids and kid and kid.Parent and not kid:IsDescendantOf(char) do
						if isKidInFire(kid) then break end
						local curCF = kid:IsA("Model") and kid:GetPivot() or nil
						if curCF and (curCF.Position - kidCF.Position).Magnitude > 16 then break end
						if fireproximityprompt then
							for _, p in ipairs(kid:GetDescendants()) do
								if p:IsA("ProximityPrompt") and p.Enabled then pcall(function() fireproximityprompt(p) end) end
							end
						end
						SaveKidsBtn.Text = "กำลังช่วยเด็กคนที่ " .. i .. "/" .. #foundKidsList .. " (" .. kid.Name .. ")"
						task.wait(0.25); waitTimer += 0.25
						if waitTimer >= 8 then break end
					end
					task.wait(0.25)
				end
			end
			if root and root.Parent then root.CFrame = originalCFrame end
			SaveKidsBtn.Text = "ช่วยเด็กครบแล้ว! กลับจุดเดิม"; task.wait(2)
		end

		getgenv().AutoSaveKids = false
		SaveKidsBtn.Text = "👶 ช่วยเด็ก 4 คน Auto (1→2→3→4 ข้ามคนในกองไฟ)"
		SaveKidsBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 185)
	end)
end)

AntiAFKBtn.MouseButton1Click:Connect(function()
	getgenv().AntiAFK = not getgenv().AntiAFK
	AntiAFKBtn.Text = getgenv().AntiAFK and "🛡️ ระบบกันหลุด AFK : เปิด" or "🛡️ ระบบกันหลุด AFK : ปิด"
	AntiAFKBtn.BackgroundColor3 = getgenv().AntiAFK and Color3.fromRGB(45, 165, 85) or Color3.fromRGB(180, 55, 55)
end)

bindSimpleToggle(FullbrightBtn, "Fullbright", "☀️ มองกลางคืนสว่าง + ลบหมอก : เปิด", "☀️ มองกลางคืนสว่าง + ลบหมอก : ปิด")
bindSimpleToggle(SpeedBtn, "SpeedBoost", "⚡ วิ่งไวพิเศษ (เปิด/ปิด) : เปิด", "⚡ วิ่งไวพิเศษ (เปิด/ปิด) : ปิด")
bindSimpleToggle(NoclipBtn, "Noclip", "👻 เดินทะลุสิ่งกีดขวาง (Noclip) : เปิด", "👻 เดินทะลุสิ่งกีดขวาง (Noclip) : ปิด")
bindSimpleToggle(InfJumpBtn, "InfiniteJump", "🦘 กระโดดไม่จำกัด (Infinite Jump) : เปิด", "🦘 กระโดดไม่จำกัด (Infinite Jump) : ปิด")

UserInputService.JumpRequest:Connect(function()
	if getgenv().InfiniteJump then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

-- ==============================================================================
-- หน้า 4: ระบบดึงของแล้วปล่อยตกตามปกติ (15m)
-- ==============================================================================
getgenv().WarpTarget = "Player"

local function getDropDestinationCFrame()
	if getgenv().WarpTarget == "Campfire" then
		return (getCampfireBurnPart() and getCampfireBurnPart().CFrame) or getCampfireCFrame()
	elseif getgenv().WarpTarget == "Crafting" then
		return getCraftingBenchCFrame()
	end
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	return root and (root.CFrame * CFrame.new(0, 0, -5)) or nil
end

local TargetModeBtn = createButton(WarpPage, "จุดตกของ : ข้างหน้าตัวละคร (ตก 15m ปกติ)", Color3.fromRGB(210, 125, 40), 1, 32)
TargetModeBtn.MouseButton1Click:Connect(function()
	if getgenv().WarpTarget == "Player" then
		getgenv().WarpTarget = "Campfire"; TargetModeBtn.Text = "จุดตกของ : กองไฟ (ตก 15m ปกติ)"
	elseif getgenv().WarpTarget == "Campfire" then
		getgenv().WarpTarget = "Crafting"; TargetModeBtn.Text = "จุดตกของ : โต๊ะคราฟต์ (ตก 15m ปกติ)"
	else
		getgenv().WarpTarget = "Player"; TargetModeBtn.Text = "จุดตกของ : ข้างหน้าตัวละคร (ตก 15m ปกติ)"
	end
end)

createSlider(WarpPage, "🚀 ความเร็วการดึง (0.1x - 100x)", 0.1, 100, settingsVal.PullSpeed, 1, 2, function(v)
	settingsVal.PullSpeed = v
end)

createSlider(WarpPage, "📦 จำนวนชิ้นต่อการดึง (10-100)", 10, 100, settingsVal.PullLimit, 0, 3, function(v)
	settingsVal.PullLimit = v
end)

local function runSequentialDragPull(itemList)
	local destCF = getDropDestinationCFrame()
	if not (destCF and #itemList > 0) then return end

	local maxCount = math.min(#itemList, settingsVal.PullLimit)
	local batchSize = math.clamp(math.floor(settingsVal.PullSpeed / 12) + 2, 2, 12)

	task.spawn(function()
		local i = 1
		while i <= maxCount do
			local batchEnd = math.min(i + batchSize - 1, maxCount)
			for j = i, batchEnd do
				local item = itemList[j]
				if item and item.Parent then
					task.spawn(function()
						executeNormalDrop15m(item, destCF, j)
					end)
				end
			end
			if settingsVal.PullSpeed < 5 then
				task.wait(0.02)
			else
				RunService.Heartbeat:Wait()
			end
			i = batchEnd + 1
		end
	end)
end

local function pullModelsByName(keyword)
	local targets = {}
	for _, r in ipairs({workspace:FindFirstChild("Characters"), workspace:FindFirstChild("Items"), workspace}) do
		if r then
			for _, obj in ipairs(r:GetChildren()) do
				if obj:IsA("Model") and obj.Name:lower():find(keyword, 1, true) then
					table.insert(targets, obj)
					if #targets >= settingsVal.PullLimit then break end
				end
			end
		end
		if #targets >= settingsVal.PullLimit then break end
	end
	runSequentialDragPull(targets)
end

local function warpItemsByKeywords(keywords, excludeKeywords)
	local itemsFolder = workspace:FindFirstChild("Items")
	if not itemsFolder then return end

	local matched = {}
	for _, item in ipairs(itemsFolder:GetChildren()) do
		local n = item.Name:lower()
		local match = false
		for _, kw in ipairs(keywords) do
			if n:find(kw:lower(), 1, true) then match = true; break end
		end
		if match and excludeKeywords then
			for _, ex in ipairs(excludeKeywords) do
				if n:find(ex:lower(), 1, true) then match = false; break end
			end
		end
		if match then
			table.insert(matched, item)
			if #matched >= settingsVal.PullLimit then break end
		end
	end
	runSequentialDragPull(matched)
end

local function isChestCurrentlyOpen(chestObj)
	if not chestObj then return false end
	local openAttr = chestObj:GetAttribute("Open") or chestObj:GetAttribute("IsOpen") or chestObj:GetAttribute("Opened")
	if openAttr == true then return true end

	for _, desc in ipairs(chestObj:GetDescendants()) do
		if desc:IsA("BoolValue") and (desc.Name:lower():find("open") and desc.Value == true) then
			return true
		elseif desc:IsA("ProximityPrompt") then
			local act = (desc.ActionText .. " " .. desc.ObjectText):lower()
			if act:find("close") or act:find("ปิด") or act:find("opened") then
				return true
			end
		end
	end

	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local cf = chestObj:IsA("Model") and chestObj:GetPivot() or (chestObj:IsA("BasePart") and chestObj.CFrame)
	if root and cf and (root.Position - cf.Position).Magnitude <= 14 then
		return true
	end
	return false
end

local PullOpenChestItemsBtn = createButton(WarpPage, "📂 ดึงของเฉพาะจากกล่องที่เปิดอยู่ทั้งหมด", Color3.fromRGB(220, 145, 35), 4, 34)
PullOpenChestItemsBtn.MouseButton1Click:Connect(function()
	local extracted = {}
	for _, desc in ipairs(workspace:GetDescendants()) do
		if (desc:IsA("Model") or desc:IsA("BasePart")) and isChestObj(desc) and isChestCurrentlyOpen(desc) then
			for _, child in ipairs(desc:GetDescendants()) do
				if (child:IsA("Model") or child:IsA("BasePart")) and child ~= desc and not isChestObj(child) then
					local hasPart = child:IsA("BasePart") or child:FindFirstChildWhichIsA("BasePart") ~= nil
					if hasPart and not table.find(extracted, child) then
						table.insert(extracted, child)
						if #extracted >= settingsVal.PullLimit then break end
					end
				end
			end
		end
		if #extracted >= settingsVal.PullLimit then break end
	end
	runSequentialDragPull(extracted)
end)

local PullBandageBtn = createButton(WarpPage, "🩹 ดึงของแผล / ผ้าพันแผลทุกชนิด", Color3.fromRGB(215, 70, 95), 5, 32)
PullBandageBtn.MouseButton1Click:Connect(function()
	warpItemsByKeywords({"bandage", "wound", "heal", "medkit", "first aid", "plaster", "gauze", "salve", "ointment", "patch"})
end)

local WarpChainsawBtn = createButton(WarpPage, "🪚 ดึงเลื่อยยนต์ทั้งหมด", Color3.fromRGB(195, 55, 55), 6, 32)
WarpChainsawBtn.MouseButton1Click:Connect(function()
	warpItemsByKeywords({"chainsaw", "chain saw"})
end)

local PullEssentialsBtn = createButton(WarpPage, "🚀 ดึงของจำเป็น (ตก 15m ปกติ)", Color3.fromRGB(220, 105, 35), 7, 34)
PullEssentialsBtn.MouseButton1Click:Connect(function()
	warpItemsByKeywords({"log", "stick", "coal", "fuel", "carrot", "berry", "apple", "corn", "pumpkin", "morsel", "steak", "ribs", "fish", "diamond", "gem", "bolt", "sheet metal", "scrap"})
end)

local WarpBagBtn = createButton(WarpPage, "🎒 ดึงกระเป๋าทั้งหมด", Color3.fromRGB(145, 95, 55), 8, 32)
WarpBagBtn.MouseButton1Click:Connect(function() warpItemsByKeywords({"sack", "bag", "backpack", "pouch"}) end)

local WarpFlashlightBtn = createButton(WarpPage, "🔦 ดึงไฟฉายทั้งหมด", Color3.fromRGB(215, 185, 55), 9, 32)
WarpFlashlightBtn.MouseButton1Click:Connect(function() warpItemsByKeywords({"flashlight", "flash light", "torch", "lantern"}) end)

local WarpBearBtn = createButton(WarpPage, "🐻 ดึงหมีทั้งหมดมาหา", Color3.fromRGB(120, 75, 50), 10, 32)
WarpBearBtn.MouseButton1Click:Connect(function() pullModelsByName("bear") end)

local WarpWolfBtn = createButton(WarpPage, "🐺 ดึงหมาป่าทั้งหมดมาหา", Color3.fromRGB(130, 85, 65), 11, 32)
WarpWolfBtn.MouseButton1Click:Connect(function() pullModelsByName("wolf") end)

local WarpChestBtn = createButton(WarpPage, "📦 ดึงกล่องสมบัติทั้งหมดมาหา", Color3.fromRGB(165, 110, 45), 12, 32)
WarpChestBtn.MouseButton1Click:Connect(function()
	local chests = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if (obj:IsA("Model") or obj:IsA("BasePart")) and isChestObj(obj) then
			local inChar = LocalPlayer.Character and obj:IsDescendantOf(LocalPlayer.Character)
			if not inChar then
				table.insert(chests, obj)
				if #chests >= settingsVal.PullLimit then break end
			end
		end
	end
	runSequentialDragPull(chests)
end)

local fruitOptions = {
	{label = "Berry", kw = {"berry"}},
	{label = "Apple", kw = {"apple"}},
	{label = "Carrot", kw = {"carrot"}},
	{label = "Corn", kw = {"corn"}},
	{label = "Pumpkin", kw = {"pumpkin"}}
}
local selectedFruitKW = {}

local FruitBox = Instance.new("Frame")
FruitBox.Size = UDim2.new(0.95, 0, 0, 88)
FruitBox.LayoutOrder = 13
FruitBox.BackgroundColor3 = Color3.fromRGB(40, 31, 24)
FruitBox.BorderSizePixel = 0
FruitBox.ZIndex = 4
FruitBox.Parent = WarpPage
Instance.new("UICorner", FruitBox).CornerRadius = UDim.new(0, 7)

local FruitGrid = Instance.new("UIGridLayout")
FruitGrid.CellSize = UDim2.new(0.47, 0, 0, 22)
FruitGrid.CellPadding = UDim2.new(0.02, 0, 0, 3)
FruitGrid.Parent = FruitBox

for _, f in ipairs(fruitOptions) do
	local checked = false
	local tBtn = Instance.new("TextButton")
	tBtn.BackgroundColor3 = Color3.fromRGB(62, 48, 37)
	tBtn.Text = "☐ " .. f.label
	tBtn.TextColor3 = Color3.fromRGB(235, 225, 210)
	tBtn.Font = Enum.Font.GothamBold
	tBtn.TextSize = 10
	tBtn.ZIndex = 5
	tBtn.Parent = FruitBox
	Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 5)

	tBtn.MouseButton1Click:Connect(function()
		checked = not checked
		tBtn.Text = (checked and "☑ " or "☐ ") .. f.label
		tBtn.BackgroundColor3 = checked and Color3.fromRGB(45, 150, 80) or Color3.fromRGB(62, 48, 37)
		if checked then
			for _, k in ipairs(f.kw) do table.insert(selectedFruitKW, k) end
		else
			for _, k in ipairs(f.kw) do
				for idx = #selectedFruitKW, 1, -1 do
					if selectedFruitKW[idx] == k then table.remove(selectedFruitKW, idx) end
				end
			end
		end
	end)
end

local PullSelectedFruitBtn = createButton(WarpPage, "🍓 ดึงผลไม้เฉพาะที่ติ๊กเลือก", Color3.fromRGB(55, 155, 95), 14, 32)
PullSelectedFruitBtn.MouseButton1Click:Connect(function()
	if #selectedFruitKW > 0 then warpItemsByKeywords(selectedFruitKW)
	else warpItemsByKeywords({"berry", "apple", "carrot", "corn", "pumpkin"}) end
end)

local categories = {
	{label = "🪓 ดึงขวานทั้งหมด", color = Color3.fromRGB(195, 65, 55), kw = {"axe"}, ex = {"trim"}},
	{label = "🥩 ดึงเนื้อ: Morsel", color = Color3.fromRGB(185, 95, 65), kw = {"morsel"}},
	{label = "🥩 ดึงเนื้อ: Steak", color = Color3.fromRGB(175, 75, 55), kw = {"steak"}},
	{label = "🍖 ดึงเนื้อ: Ribs", color = Color3.fromRGB(165, 65, 50), kw = {"ribs"}},
	{label = "🐟 ดึงเนื้อ: Fish", color = Color3.fromRGB(70, 135, 175), kw = {"fish"}},
	{label = "🪵 ดึงท่อนไม้", color = Color3.fromRGB(115, 80, 50), kw = {"log"}, ex = {"chair"}},
	{label = "🌿 ดึงกิ่งไม้/เศษไม้", color = Color3.fromRGB(130, 95, 60), kw = {"stick", "branch", "twig", "wood"}, ex = {"log", "wall", "storage"}},
	{label = "🔥 ดึงเชื้อเพลิงกองไฟ", color = Color3.fromRGB(175, 95, 40), kw = {"coal", "fuel", "canister", "oil", "barrel"}},
	{label = "💎 ดึงเพชร & อัญมณี", color = Color3.fromRGB(50, 175, 215), kw = {"diamond", "gem", "fragment", "medallion"}},
	{label = "🔫 ดึงปืนและกระสุน", color = Color3.fromRGB(85, 95, 115), kw = {"revolver", "rifle", "shotgun", "raygun", "gun", "cannon", "flamethrower", "crossbow", "ammo"}},
	{label = "⚙️ ดึงเศษเหล็กทั้งหมด", color = Color3.fromRGB(90, 100, 115), kw = {"bolt", "sheet metal", "tyre", "tire", "fan", "radio", "microwave", "metal chair", "engine", "washing machine", "ufo", "scrap"}}
}

for idx, cat in ipairs(categories) do
	local btn = createButton(WarpPage, cat.label, cat.color, idx + 14, 32)
	btn.MouseButton1Click:Connect(function() warpItemsByKeywords(cat.kw, cat.ex) end)
end

for _, gp in ipairs(collectGuiParents()) do
	local ok = pcall(function() ScreenGui.Parent = gp end)
	if ok and ScreenGui.Parent == gp then break end
end
ScreenGui.Enabled = true

-- ==============================================================================
-- ลูปการทำงานเบื้องหลัง
-- ==============================================================================
local function getTreeHP(tree)
	if not tree or not tree.Parent then return 0, 0, false end
	local hpAttr = tree:GetAttribute("Health") or tree:GetAttribute("HP")
	local maxAttr = tree:GetAttribute("MaxHealth") or tree:GetAttribute("MaxHP")
	if type(hpAttr) == "number" then return hpAttr, (type(maxAttr) == "number" and maxAttr or hpAttr), true end
	local hpObj = tree:FindFirstChild("Health", true) or tree:FindFirstChild("HP", true)
	if hpObj and (hpObj:IsA("NumberValue") or hpObj:IsA("IntValue")) then
		local maxObj = tree:FindFirstChild("MaxHealth", true) or tree:FindFirstChild("MaxHP", true)
		local m = (maxObj and (maxObj:IsA("NumberValue") or maxObj:IsA("IntValue"))) and maxObj.Value or hpObj.Value
		return hpObj.Value, m, true
	end
	return -1, -1, false
end

local function isTreeCandidate(obj)
	local n = obj.Name:lower()
	if n:find("log", 1, true) or n:find("plank", 1, true) or n:find("stick", 1, true) or n:find("sapling", 1, true) then
		return false
	end
	return n:find("tree", 1, true) or n:find("pine", 1, true) or n:find("oak", 1, true) or n:find("birch", 1, true) or n:find("spruce", 1, true)
end

local function matchesChopSizeMode(tree)
	if chopSizeMode == "ALL" then return true end
	local n = tree.Name:lower()
	local sizeVec = Vector3.zero
	if tree:IsA("Model") then
		local ok, ext = pcall(function() return tree:GetExtentsSize() end)
		if ok and ext then sizeVec = ext end
	elseif tree:IsA("BasePart") then
		sizeVec = tree.Size
	end

	local _, maxHp, hasHp = getTreeHP(tree)
	local isSmallByName = n:find("small", 1, true) or n:find("mini", 1, true) or n:find("young", 1, true) or n:find("bush", 1, true) or n:find("shrub", 1, true)
	local isBigByName = n:find("big", 1, true) or n:find("large", 1, true) or n:find("giant", 1, true) or n:find("huge", 1, true) or n:find("old", 1, true)

	local isSmall = isSmallByName or (sizeVec.Y > 0 and sizeVec.Y <= 12 and (not hasHp or maxHp <= 80))
	local isBig = isBigByName or (sizeVec.Y > 12) or (hasHp and maxHp > 80)

	if chopSizeMode == "SMALL" then
		return isSmall and not isBigByName
	elseif chopSizeMode == "BIG" then
		return isBig and not isSmallByName
	end
	return true
end

local function getClosestTree(hrp)
	local searchRoots = {}
	local foliage = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Foliage")
	if foliage then table.insert(searchRoots, foliage) end
	if workspace:FindFirstChild("Map") then table.insert(searchRoots, workspace.Map) end
	table.insert(searchRoots, workspace)

	local closest, minDist = nil, settingsVal.ChopRange * 4
	local seen = {}

	for _, r in ipairs(searchRoots) do
		if r then
			for _, t in ipairs(r:GetDescendants()) do
				if not seen[t] and (t:IsA("Model") or t:IsA("BasePart")) and isTreeCandidate(t) and matchesChopSizeMode(t) then
					seen[t] = true
					local part = getTargetHitPart(t)
					if part then
						local d = (hrp.Position - part.Position).Magnitude
						local hp, _, hasHp = getTreeHP(t)
						if d <= minDist and (not hasHp or hp > 0) then
							minDist = d
							closest = t
						end
					end
				end
			end
		end
	end
	return closest
end

task.spawn(function()
	local lockedTree, maxHpRecorded, swingCount = nil, 100, 0
	while true do
		task.wait(chopActionDelay)
		if isChopping then
			local remote = getDamageRemote()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local axe = getBestWeapon(true)

			if AxeInfo then
				AxeInfo.Text = axe and ("🪓 อาวุธ/ขวาน: " .. axe.Name) or "🪓 อาวุธ/ขวาน: ใช้มือ/ไม่พบขวาน"
			end

			if hrp then
				if lockedTree then
					local part = getTargetHitPart(lockedTree)
					local hp, _, hasHp = getTreeHP(lockedTree)
					if not lockedTree.Parent or not part or (hasHp and hp <= 0) or not matchesChopSizeMode(lockedTree) or (hrp.Position - part.Position).Magnitude > (settingsVal.ChopRange * 4) then
						lockedTree, swingCount = nil, 0
					end
				end

				if not lockedTree then
					lockedTree, swingCount = getClosestTree(hrp), 0
					if lockedTree then
						local _, maxHp, hasHp = getTreeHP(lockedTree)
						maxHpRecorded = (hasHp and maxHp > 0) and maxHp or 100
					end
				end

				if lockedTree then
					local part = getTargetHitPart(lockedTree)
					local hp, maxHp, hasHp = getTreeHP(lockedTree)
					swingCount += 1
					if TreeInfo then
						TreeInfo.Text = "🎯 เป้าหมายต้นไม้: " .. lockedTree.Name
					end
					if hasHp then
						if maxHp > maxHpRecorded then maxHpRecorded = maxHp end
						if HpFillBar then HpFillBar.Size = UDim2.new(math.clamp(hp / math.max(maxHpRecorded, 1), 0, 1), 0, 1, 0) end
						if HpLabel then HpLabel.Text = tostring(math.floor(hp)) .. " / " .. tostring(math.floor(maxHpRecorded)) end
					else
						if HpFillBar then HpFillBar.Size = UDim2.new(math.clamp(1 - ((swingCount % 15) / 15), 0.1, 1), 0, 1, 0) end
						if HpLabel then HpLabel.Text = "กำลังฟัน (" .. tostring(swingCount) .. " ครั้ง)" end
					end

					local pos = part and part.Position or hrp.Position
					local cf = CFrame.lookAt(hrp.Position, Vector3.new(pos.X, hrp.Position.Y, pos.Z)) * CFrame.new(0, 0, -2)
					if axe and axe:IsA("Tool") then
						pcall(function() axe:Activate() end)
					end
					if remote then
						task.spawn(function()
							fireDamageRemote(remote, lockedTree, axe, cf)
						end)
					end
				else
					if TreeInfo then TreeInfo.Text = "🌲 ไม่พบต้นไม้ตามโหมดที่เลือก..." end
					if HpFillBar then HpFillBar.Size = UDim2.new(0, 0, 1, 0) end
					if HpLabel then HpLabel.Text = "0 / 0" end
				end
			end
		end
	end
end)

local function isHostileOrAnimal(model, char)
	if not model or model == char then return false end
	if not model:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(model) then return false end
	if workspace:FindFirstChild("Items") and model:IsDescendantOf(workspace.Items) then return false end

	local n = model.Name:lower()
	if n:find("kid") or n:find("child") or n:find("spino") or n:find("dino") or n:find("kraken") or n:find("squid") or n:find("koala") then
		return false
	end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		return true
	end

	if n:find("wolf") or n:find("bear") or n:find("deer") or n:find("rabbit") or n:find("bunny") or n:find("owl") or n:find("cat") or n:find("cultist") or n:find("monster") or n:find("enemy") or n:find("mob") or n:find("animal") then
		return getTargetHitPart(model) ~= nil
	end

	return false
end

task.spawn(function()
	while task.wait(0.1) do
		if getgenv().KillAura then
			local remote = getDamageRemote()
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local weapon = getAnyWeaponBrutal(true)

			if root then
				local seenMobs = {}
				local containers = {workspace:FindFirstChild("Characters"), workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Animals"), workspace}
				for _, folder in ipairs(containers) do
					if not getgenv().KillAura then break end
					if folder then
						local list = (folder == workspace) and folder:GetChildren() or folder:GetDescendants()
						for _, obj in ipairs(list) do
							if not getgenv().KillAura then break end
							local mob = obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
							if mob and not seenMobs[mob] and isHostileOrAnimal(mob, char) then
								seenMobs[mob] = true
								local hitPart = getTargetHitPart(mob)
								local mobCF = hitPart and hitPart.CFrame or mob:GetPivot()
								if mobCF and (root.Position - mobCF.Position).Magnitude <= KILL_DISTANCE then
									if weapon and weapon:IsA("Tool") then
										pcall(function() weapon:Activate() end)
									end
									if remote then
										task.spawn(function()
											fireDamageRemote(remote, mob, weapon, mobCF)
										end)
									end
								end
							end
						end
					end
				end
			end
		end
	end
end)

local stunnedCache = {}
task.spawn(function()
	while task.wait(0.35) do
		local anyStun = false
		for _, v in pairs(stunFlags) do if v then anyStun = true; break end end

		if anyStun or getgenv().BounceRabbit then
			local charFolder = workspace:FindFirstChild("Characters")
			local candidates = charFolder and charFolder:GetChildren() or workspace:GetChildren()
			local count = 0
			for _, obj in ipairs(candidates) do
				if obj:IsA("Model") and obj ~= LocalPlayer.Character then
					count += 1
					if count > 45 then break end
					local n = obj.Name:lower()

					if getgenv().BounceRabbit and (n:find("rabbit", 1, true) or n:find("bunny", 1, true)) then
						local hrp = obj:FindFirstChild("HumanoidRootPart")
						if hrp and not hrp.Anchored then
							hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X * 0.4, 38, hrp.AssemblyLinearVelocity.Z * 0.4)
						end
					end

					local shouldStun = false
					if stunFlags.StunDeer and n:find("deer", 1, true) then shouldStun = true end
					if stunFlags.StunCat and (n:find("cat", 1, true) or n:find("kitten", 1, true)) then shouldStun = true end
					if stunFlags.StunOwl and n:find("owl", 1, true) then shouldStun = true end
					if stunFlags.StunAlphaWolf and (n:find("alpha", 1, true) or n:find("dire", 1, true)) then shouldStun = true end
					if stunFlags.StunWolf and n:find("wolf", 1, true) and not n:find("alpha", 1, true) and not n:find("dire", 1, true) then shouldStun = true end
					if stunFlags.StunBear and n:find("bear", 1, true) then shouldStun = true end

					if shouldStun then
						local hum = obj:FindFirstChildOfClass("Humanoid")
						if hum and hum.WalkSpeed ~= 0 then
							stunnedCache[obj] = hum.WalkSpeed
							hum.WalkSpeed = 0
							hum.JumpPower = 0
						end
					elseif stunnedCache[obj] then
						local hum = obj:FindFirstChildOfClass("Humanoid")
						if hum and hum.WalkSpeed == 0 then
							hum.WalkSpeed = stunnedCache[obj]
							hum.JumpPower = 50
						end
						stunnedCache[obj] = nil
					end
				end
			end
		end
	end
end)

local function isFoodInMap(obj)
	local n = obj.Name:lower()
	return n:find("carrot") or n:find("berry") or n:find("apple") or n:find("cake") or n:find("corn") or n:find("steak") or n:find("morsel") or n:find("ribs") or n:find("fish") or n:find("pumpkin") or n:find("stew") or n:find("meat") or n:find("cooked")
end

local plantAngleOffset = 0
local lastCapturedPlantItem = nil

local function mimicAndCopyPlantBurst(plantRemote, itemArg, targetVec)
	if not plantRemote then return end
	local dragRemote = getDragRemote()
	if dragRemote and itemArg and itemArg.Parent then
		pcall(function() dragRemote:FireServer(itemArg) end)
	end
	if itemArg and itemArg:IsA("Tool") then
		pcall(function() itemArg:Activate() end)
	end

	for _ = 1, 4 do
		pcall(function()
			if plantRemote:IsA("RemoteFunction") then
				plantRemote:InvokeServer(itemArg, targetVec)
			elseif plantRemote:IsA("RemoteEvent") then
				plantRemote:FireServer(itemArg, targetVec)
			end
		end)
	end
end

local function plantWallAroundBase(plantRemote)
	local fireCF = getCampfireCFrame()
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local centerPos = fireCF and fireCF.Position or (root and root.Position) or Vector3.new(-29.673601150512695, 0.8744869232177734, 43.6983642578125)

	local candidates = findPlantableItems()
	local primaryItem = candidates[1] or lastCapturedPlantItem
	if primaryItem and primaryItem.Parent then
		lastCapturedPlantItem = primaryItem
		if root and not primaryItem:IsA("Tool") then
			pcall(function()
				primaryItem:PivotTo(root.CFrame * CFrame.new(0, 1, -3))
			end)
		end
	end

	local baseRadius = math.clamp(settingsVal.PlantRadius or 24, 1, 1000)
	local spacing = math.clamp(settingsVal.PlantSpacing or 6, 1, 100)
	local circumference = 2 * math.pi * baseRadius
	local pointsPerRing = math.clamp(math.floor(circumference / spacing), 8, 96)

	for idx = 0, pointsPerRing - 1 do
		if not getgenv().AutoPlant then break end
		local angle = plantAngleOffset + ((idx / pointsPerRing) * math.pi * 2)
		local px = centerPos.X + (math.cos(angle) * baseRadius)
		local py = centerPos.Y
		local pz = centerPos.Z + (math.sin(angle) * baseRadius)
		local targetVec = vector.create(px, py, pz)

		local activeItem = (primaryItem and primaryItem.Parent) and primaryItem or Instance.new("Model", nil)
		mimicAndCopyPlantBurst(plantRemote, activeItem, targetVec)
	end

	plantAngleOffset += 0.35
end

task.spawn(function()
	while task.wait(0.08) do
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if getgenv().AutoPlant and hum and hum.Health > 0 then
			local plantRemote = getPlantRemote()
			plantWallAroundBase(plantRemote)
		end
	end
end)

task.spawn(function()
	while task.wait(0.15) do
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if getgenv().AutoCollectLogs and root and workspace:FindFirstChild("Items") then
			for idx, item in ipairs(workspace.Items:GetChildren()) do
				local n = item.Name:lower()
				if n:find("log") and not n:find("chair") then
					executeNormalDrop15m(item, root.CFrame * CFrame.new(0, 0, -5), idx)
				end
			end
		end

		if getgenv().AutoFeedFire and workspace:FindFirstChild("Items") then
			local fireCF = getCampfireCFrame()
			if fireCF then
				local prevTarget = getgenv().WarpTarget
				getgenv().WarpTarget = "Campfire"
				for idx, item in ipairs(workspace.Items:GetChildren()) do
					local n = item.Name:lower()
					if (n:find("log") and not n:find("chair")) or n:find("coal") or n:find("fuel") or n:find("stick") then
						executeNormalDrop15m(item, fireCF, idx)
					end
				end
				getgenv().WarpTarget = prevTarget
			end
		end

		if getgenv().AutoOpenDoors and root and fireproximityprompt then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") and obj.Enabled then
					local act = (obj.ActionText .. " " .. obj.ObjectText .. " " .. obj.Name):lower()
					local parentName = obj.Parent and obj.Parent.Name:lower() or ""
					if act:find("door") or act:find("safe") or act:find("open") or parentName:find("door") or parentName:find("safe") or parentName:find("gate") then
						local part = obj.Parent and (obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart"))
						if part and (root.Position - part.Position).Magnitude <= 30 then
							pcall(function() fireproximityprompt(obj) end)
						end
					end
				end
			end
		end

		if getgenv().AutoPickupGear and root and workspace:FindFirstChild("Items") then
			for _, item in ipairs(workspace.Items:GetChildren()) do
				local part = getTargetHitPart(item)
				if part and (root.Position - part.Position).Magnitude <= 18 then
					local n = item.Name:lower()
					if n:find("axe") or n:find("saw") or n:find("gun") or n:find("rifle") or n:find("shotgun") or n:find("flashlight") or n:find("sack") or n:find("bag") or n:find("bandage") then
						pcall(function() item:PivotTo(root.CFrame) end)
					end
				end
			end
		end

		if getgenv().AutoLootPrompt and root and fireproximityprompt then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") and obj.Enabled then
					local part = obj.Parent and (obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart"))
					if part and (root.Position - part.Position).Magnitude <= 25 then
						pcall(function() fireproximityprompt(obj) end)
					end
				end
			end
		end

		if getgenv().AutoChest and root and fireproximityprompt then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ProximityPrompt") and obj.Enabled then
					local p, m = obj.Parent, obj.Parent and obj.Parent:FindFirstAncestorOfClass("Model")
					if (p and isChestObj(p)) or (m and isChestObj(m)) then
						local part = (p and p:IsA("BasePart") and p) or (m and m:FindFirstChildWhichIsA("BasePart"))
						if part and (root.Position - part.Position).Magnitude <= 35 then pcall(function() fireproximityprompt(obj) end) end
					end
				end
			end
		end

		if getgenv().AutoEat and hum and hum.Health > 0 then
			local foundMapFood = false
			if workspace:FindFirstChild("Items") then
				for _, foodItem in ipairs(workspace.Items:GetChildren()) do
					if not getgenv().AutoEat then break end
					if isFoodInMap(foodItem) then
						foundMapFood = true
						consumeMapFoodOnce(foodItem)
						task.wait(0.05)
					end
				end
			end
			if foundMapFood then
				consumeMapFoodOnce(nil)
			end
		end

		if getgenv().Fullbright then
			Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 100000
			Lighting.GlobalShadows = false; Lighting.Ambient = Color3.fromRGB(180, 180, 180)
		end

		if getgenv().SpeedBoost and hum and hum.Health > 0 and not getgenv().FlyEnabled then
			hum.WalkSpeed = settingsVal.WalkSpeed
		end

		local anyESP = false
		for _, v in pairs(espFlags) do if v then anyESP = true; break end end
		if not anyESP then
			if #activeESPInstances > 0 then clearAllESP() end
		else
			local seenTargets = {}
			local scanRoots = {
				workspace:FindFirstChild("Characters"),
				workspace:FindFirstChild("Items"),
				workspace:FindFirstChild("Map"),
				workspace
			}
			for _, rootScan in ipairs(scanRoots) do
				if rootScan then
					local list = (rootScan == workspace) and rootScan:GetChildren() or rootScan:GetDescendants()
					for _, desc in ipairs(list) do
						local target = resolveESPSubject(desc, char)
						if target and not seenTargets[target] then
							seenTargets[target] = true
							local n = target.Name:lower()

							if espFlags.Kids and (n:find("kid") or n:find("child") or n:find("spino") or n:find("dino") or n:find("kraken") or n:find("squid") or n:find("koala")) then
								if not (n:find("tent") or n:find("cage") or n:find("house")) then
									applyESPToTarget(target, "เด็ก: " .. target.Name, Color3.fromRGB(0, 235, 255))
								end
							elseif espFlags.Enemies and (n:find("cultist") or n:find("enemy") or n:find("monster")) then
								applyESPToTarget(target, "ศัตรู: " .. target.Name, Color3.fromRGB(255, 60, 60))
							elseif espFlags.Animals and (n:find("wolf") or n:find("bear") or n:find("deer") or n:find("owl") or n:find("rabbit") or n:find("bunny") or n:find("cat")) then
								applyESPToTarget(target, "สัตว์: " .. target.Name, Color3.fromRGB(255, 160, 50))
							elseif espFlags.Chests and isChestObj(target) then
								applyESPToTarget(target, "กล่อง: " .. target.Name, Color3.fromRGB(255, 220, 50))
							elseif espFlags.Diamonds and (n:find("diamond") or n:find("gem") or n:find("fragment")) then
								applyESPToTarget(target, "เพชร: " .. target.Name, Color3.fromRGB(60, 230, 255))
							elseif espFlags.Gear and (n:find("chainsaw") or n:find("axe") or n:find("flashlight") or n:find("torch") or n:find("sack") or n:find("bag") or n:find("gun") or n:find("rifle") or n:find("shotgun") or n:find("bandage") or n:find("medkit")) then
								applyESPToTarget(target, "ของสำคัญ: " .. target.Name, Color3.fromRGB(185, 130, 255))
							elseif espFlags.FuelWood and (n:find("log") or n:find("stick") or n:find("coal") or n:find("fuel")) then
								if not n:find("chair") then
									applyESPToTarget(target, "ไม้/ไฟ: " .. target.Name, Color3.fromRGB(180, 125, 75))
								end
							elseif espFlags.Food and isFoodInMap(target) then
								applyESPToTarget(target, "อาหาร: " .. target.Name, Color3.fromRGB(100, 245, 100))
							end
						end
					end
				end
			end
		end
	end
end)

RunService.Stepped:Connect(function()
	if (getgenv().Noclip or getgenv().FlyEnabled) and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
		end
	end
end)
