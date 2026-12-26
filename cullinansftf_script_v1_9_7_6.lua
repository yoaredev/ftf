local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PathfindingService = game:GetService("PathfindingService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.FTFHubCleanup) == "function" then
	pcall(env.FTFHubCleanup)
end

local IMAGES_BASE = "https://raw.githubusercontent.com/yoaredev/updflt/main/"
local CHAR_IMAGE_FILE = "file_00000000b770820eb7a5ef6b9b578103.png"
local BANNER_IMAGE_FILE = "file_000000002418820e88887ce9c27623a8.png"
local TYPE_SOUND_ID = "rbxassetid://9120386436"

local FONT_MAIN = Enum.Font.Cartoon
local Palette = {
	Bg = Color3.fromRGB(0, 0, 0),
	Surface = Color3.fromRGB(8, 8, 10),
	SurfaceAlt = Color3.fromRGB(16, 16, 20),
	Track = Color3.fromRGB(24, 24, 28),
	Locked = Color3.fromRGB(18, 18, 22),
	White = Color3.fromRGB(255, 255, 255),
	PCGrayWhite = Color3.fromRGB(218, 222, 230),
	Muted = Color3.fromRGB(155, 158, 170),
	VerifiedBlue = Color3.fromRGB(29, 155, 240),
	OnColor = Color3.fromRGB(46, 204, 113),
	DangerColor = Color3.fromRGB(235, 77, 75),
	WarnColor = Color3.fromRGB(255, 214, 10),
	CyanColor = Color3.fromRGB(90, 200, 250),
	PurpleColor = Color3.fromRGB(185, 130, 255),
	LockerColor = Color3.fromRGB(255, 168, 76),
}

local function getSafeGuiParent()
	if type(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local okCore = pcall(function()
		local _ = CoreGui.Name
	end)
	if okCore then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function loadRemoteFile(remoteName, localName)
	if not (type(writefile) == "function" and type(getcustomasset) == "function" and type(isfile) == "function") then
		return nil, nil
	end
	local folder = "CullinansFTF"
	local path = folder .. "/" .. localName
	local bytes
	local ok, asset = pcall(function()
		if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(folder) then
			makefolder(folder)
		end
		local okGet, data = pcall(function()
			return game:HttpGet(IMAGES_BASE .. remoteName)
		end)
		if okGet and type(data) == "string" and #data > 100 then
			writefile(path, data)
			bytes = data
		end
		if not isfile(path) then return nil end
		if not bytes and type(readfile) == "function" then
			bytes = readfile(path)
		end
		return getcustomasset(path)
	end)
	if ok and asset then return asset, bytes end
	return nil, nil
end

local function pngSize(data)
	if type(data) ~= "string" or #data < 24 or data:sub(2, 4) ~= "PNG" then return nil end
	local function u32(i)
		local b1, b2, b3, b4 = data:byte(i, i + 3)
		return b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
	end
	return u32(17), u32(21)
end

local function tw(obj, t, props, style)
	local tweenObj = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tweenObj:Play()
	return tweenObj
end

local LucideLib = nil
local pendingIcons = {}

local function setLucideIcon(imgLabel, iconName, sizePx, customColor)
	imgLabel.BackgroundTransparency = 1
	imgLabel.ImageColor3 = customColor or Palette.White
	if LucideLib and type(LucideLib.GetAsset) == "function" then
		local ok, asset = pcall(LucideLib.GetAsset, iconName, sizePx or 48)
		if ok and asset then
			imgLabel.Image = asset.Url
			imgLabel.ImageRectSize = asset.ImageRectSize
			imgLabel.ImageRectOffset = asset.ImageRectOffset
			return
		end
	end
	table.insert(pendingIcons, { img = imgLabel, name = iconName, size = sizePx or 48 })
end

task.spawn(function()
	local url = "https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"
	local ok, res = pcall(function()
		local loader = loadstring or load
		if type(loader) == "function" then
			return loader(game:HttpGet(url))()
		end
		return nil
	end)
	if ok and type(res) == "table" and type(res.GetAsset) == "function" then
		LucideLib = res
		for _, item in ipairs(pendingIcons) do
			if item.img and item.img.Parent then
				local okIcon, asset = pcall(LucideLib.GetAsset, item.name, item.size)
				if okIcon and asset then
					item.img.Image = asset.Url
					item.img.ImageRectSize = asset.ImageRectSize
					item.img.ImageRectOffset = asset.ImageRectOffset
				end
			end
		end
		table.clear(pendingIcons)
	end
end)

local charAsset, charBytes
local bannerAsset, bannerBytes
local assetsReady = false

task.spawn(function()
	local done = 0
	task.spawn(function()
		charAsset, charBytes = loadRemoteFile(CHAR_IMAGE_FILE, "ftf_char.png")
		done += 1
	end)
	task.spawn(function()
		bannerAsset, bannerBytes = loadRemoteFile(BANNER_IMAGE_FILE, "ftf_banner.png")
		done += 1
	end)
	local t0 = tick()
	while done < 2 and tick() - t0 < 10 do
		task.wait(0.05)
	end
	assetsReady = true
end)

local introGui

local function playIntro(onFinished)
	local parent = getSafeGuiParent()
	local old = parent:FindFirstChild("CullinansFTFIntro")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CullinansFTFIntro"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent
	introGui = gui

	local skipped = false

	local typeSound = Instance.new("Sound")
	typeSound.SoundId = TYPE_SOUND_ID
	typeSound.Volume = 0.25
	typeSound.Parent = gui

	local function playKeyClick()
		pcall(function()
			typeSound.PlaybackSpeed = math.random(96, 106) / 100
			typeSound:Play()
		end)
	end

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.new(0, 0, 0)
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local skipText = Instance.new("TextButton")
	skipText.AnchorPoint = Vector2.new(1, 1)
	skipText.Position = UDim2.new(1, -24, 1, -20)
	skipText.Size = UDim2.new(0, 70, 0, 28)
	skipText.BackgroundTransparency = 1
	skipText.BorderSizePixel = 0
	skipText.Font = FONT_MAIN
	skipText.Text = "Pular"
	skipText.TextSize = 18
	skipText.TextColor3 = Palette.White
	skipText.TextTransparency = 1
	skipText.TextXAlignment = Enum.TextXAlignment.Right
	skipText.AutoButtonColor = false
	skipText.ZIndex = 10
	skipText.Parent = bg

	skipText.Activated:Connect(function()
		skipped = true
	end)

	local function holdFor(t)
		local t0 = tick()
		while not skipped and tick() - t0 < t do
			task.wait(0.02)
		end
	end

	tw(bg, 0.4, {BackgroundTransparency = 0})
	tw(skipText, 0.4, {TextTransparency = 0})

	local tWait = tick()
	while not assetsReady and tick() - tWait < 8 and not skipped do
		task.wait(0.05)
	end

	local charRatio, bannerRatio = 1, 1.4
	if charBytes then
		local w, h = pngSize(charBytes)
		if w and h and h > 0 then charRatio = w / h end
	end
	if bannerBytes then
		local w, h = pngSize(bannerBytes)
		if w and h and h > 0 then bannerRatio = w / h end
	end

	local function aspect(parentObj, ratio)
		local ar = Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = ratio
		ar.AspectType = Enum.AspectType.FitWithinMaxSize
		ar.Parent = parentObj
	end

	local part1 = Instance.new("CanvasGroup")
	part1.Size = UDim2.new(1, 0, 1, 0)
	part1.BackgroundTransparency = 1
	part1.GroupTransparency = 0
	part1.Parent = bg

	local hasLeft = false
	local charVisual, charScale
	if charAsset then
		hasLeft = true
		local img = Instance.new("ImageLabel")
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.new(0.18, 0, 0.5, 0)
		img.Size = UDim2.new(0.36, 0, 0.76, 0)
		img.BackgroundTransparency = 1
		img.Image = charAsset
		img.ImageTransparency = 1
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = part1
		aspect(img, charRatio)

		charScale = Instance.new("UIScale")
		charScale.Scale = 0.85
		charScale.Parent = img
		charVisual = img
	end

	local textBox = Instance.new("Frame")
	textBox.AnchorPoint = Vector2.new(0.5, 0.5)
	textBox.Position = hasLeft and UDim2.new(0.66, 0, 0.5, 0) or UDim2.new(0.5, 0, 0.5, 0)
	textBox.Size = hasLeft and UDim2.new(0.48, 0, 0, 0) or UDim2.new(0.75, 0, 0, 0)
	textBox.AutomaticSize = Enum.AutomaticSize.Y
	textBox.BackgroundTransparency = 1
	textBox.Parent = part1

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 14)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = textBox

	local messages = {
		{ text = "OLA!", size = 40 },
		{ text = "Flee the Facility Hub carregado com proteções ativas.", size = 20 },
		{ text = "by cullinans • Bom jogo!", size = 20 },
	}

	local textLabels = {}
	for i, msg in ipairs(messages) do
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, 0, 0, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.BackgroundTransparency = 1
		l.Text = msg.text
		l.MaxVisibleGraphemes = 0
		l.TextSize = msg.size
		l.TextColor3 = Palette.White
		l.Font = FONT_MAIN
		l.TextWrapped = true
		l.TextTransparency = 0
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.LayoutOrder = i
		l.Parent = textBox
		textLabels[i] = { label = l, fullText = msg.text }
	end

	local finalBanner, finalBannerScale
	if bannerAsset then
		finalBanner = Instance.new("ImageLabel")
		finalBanner.AnchorPoint = Vector2.new(0.5, 0.5)
		finalBanner.Position = UDim2.new(0.5, 0, 0.5, 0)
		finalBanner.Size = UDim2.new(0.66, 0, 0.7, 0)
		finalBanner.BackgroundTransparency = 1
		finalBanner.Image = bannerAsset
		finalBanner.ScaleType = Enum.ScaleType.Fit
		finalBanner.ImageTransparency = 1
		finalBanner.Parent = bg
		aspect(finalBanner, bannerRatio)

		finalBannerScale = Instance.new("UIScale")
		finalBannerScale.Scale = 0.72
		finalBannerScale.Parent = finalBanner
	end

	holdFor(0.2)
	if not skipped and charVisual then
		tw(charVisual, 0.6, {
			ImageTransparency = 0,
			Position = UDim2.new(0.24, 0, 0.5, 0),
		})
		if charScale then
			tw(charScale, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
		end
		holdFor(0.45)
	end

	for i, item in ipairs(textLabels) do
		if skipped then break end
		local count = 0
		for first, last in utf8.graphemes(item.fullText) do
			if skipped then break end
			count += 1
			item.label.MaxVisibleGraphemes = count
			local ch = item.fullText:sub(first, last)
			if ch ~= " " then
				playKeyClick()
			end
			local extra = (ch == "." or ch == "!" or ch == ",") and 0.12 or 0
			holdFor(0.03 + extra)
		end
		if i < #textLabels and not skipped then
			holdFor(0.55)
		end
	end

	holdFor(1.2)

	if not skipped and finalBanner then
		tw(part1, 0.4, {GroupTransparency = 1})
		holdFor(0.42)
		tw(finalBanner, 0.45, {ImageTransparency = 0})
		tw(finalBannerScale, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
		holdFor(2.2)
	end

	tw(part1, 0.3, {GroupTransparency = 1})
	if finalBanner then tw(finalBanner, 0.3, {ImageTransparency = 1}) end
	tw(skipText, 0.3, {TextTransparency = 1})
	task.wait(0.32)

	tw(bg, 0.4, {BackgroundTransparency = 1})
	task.wait(0.42)

	gui:Destroy()
	if introGui == gui then introGui = nil end
	if onFinished then onFinished() end
end

local alive = true
local parentGui = getSafeGuiParent()
local oldMain = parentGui:FindFirstChild("CullinansFTF_UI")
if oldMain then oldMain:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CullinansFTF_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

local NotifHolder = Instance.new("Frame")
NotifHolder.Size = UDim2.new(0, 276, 1, -24)
NotifHolder.Position = UDim2.new(1, -290, 0, 12)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 80
NotifHolder.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.Parent = NotifHolder

local function Notify(title, message, duration, iconName, barColor)
	if not alive then return end
	duration = duration or 3
	iconName = iconName or "bell"
	barColor = barColor or Palette.White

	local Toast = Instance.new("Frame")
	Toast.Size = UDim2.new(0, 272, 0, 58)
	Toast.BackgroundColor3 = Palette.Bg
	Toast.BackgroundTransparency = 0.02
	Toast.BorderSizePixel = 0
	Toast.ClipsDescendants = true
	Toast.ZIndex = 81
	Toast.Parent = NotifHolder
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 11)

	local IconBox = Instance.new("Frame")
	IconBox.Size = UDim2.new(0, 32, 0, 32)
	IconBox.Position = UDim2.new(0, 11, 0.5, -16)
	IconBox.BackgroundColor3 = Palette.SurfaceAlt
	IconBox.BorderSizePixel = 0
	IconBox.ZIndex = 82
	IconBox.Parent = Toast
	Instance.new("UICorner", IconBox).CornerRadius = UDim.new(0, 8)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 17, 0, 17)
	Ic.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
	Ic.ZIndex = 83
	Ic.Parent = IconBox
	setLucideIcon(Ic, iconName, 48, barColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -56, 0, 19)
	TitleLbl.Position = UDim2.new(0, 51, 0, 8)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.White
	TitleLbl.TextSize = 14
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.ZIndex = 82
	TitleLbl.Parent = Toast

	local MsgLbl = Instance.new("TextLabel")
	MsgLbl.Size = UDim2.new(1, -56, 0, 18)
	MsgLbl.Position = UDim2.new(0, 51, 0, 28)
	MsgLbl.BackgroundTransparency = 1
	MsgLbl.Font = FONT_MAIN
	MsgLbl.Text = message
	MsgLbl.TextColor3 = Palette.Muted
	MsgLbl.TextSize = 12
	MsgLbl.TextXAlignment = Enum.TextXAlignment.Left
	MsgLbl.TextTruncate = Enum.TextTruncate.AtEnd
	MsgLbl.ZIndex = 82
	MsgLbl.Parent = Toast

	local Progress = Instance.new("Frame")
	Progress.Size = UDim2.new(1, 0, 0, 2)
	Progress.Position = UDim2.new(0, 0, 1, -2)
	Progress.BackgroundColor3 = barColor
	Progress.BorderSizePixel = 0
	Progress.ZIndex = 83
	Progress.Parent = Toast

	local tScale = Instance.new("UIScale")
	tScale.Scale = 0.88
	tScale.Parent = Toast
	tw(tScale, 0.24, {Scale = 1}, Enum.EasingStyle.Back)

	TweenService:Create(Progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration, function()
		if Toast and Toast.Parent then
			local out = TweenService:Create(Toast, TweenInfo.new(0.22), {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 272, 0, 0)
			})
			out:Play()
			out.Completed:Wait()
			Toast:Destroy()
		end
	end)
end

local CONFIG_FOLDER = "CullinansFTF"
local CONFIG_PATH = CONFIG_FOLDER .. "/config.json"

local State = {
	AntiPCError = false,
	InstaSaveTP = false,
	FastInteract = false,
	BeastAlert = false,
	AutoBoostOn = false,
	AutoBoostSpeed = 27,
	AutoBoostRadius = 32,
	IsBoosting = false,
	AutoHit = false,
	AutoRope = false,
	AutoFreeze = false,
	SpectateBeast = false,
	ESPPlayers = false,
	ESPComputers = false,
	ESPPodsExits = false,
	ESPVents = false,
	ESPLockers = false,
	Fullbright = false,
	NoFog = false,
	FPSBoost = false,
	ThirdPerson = false,
	ShiftLock = false,
	ShiftLockBtnVisible = false,
	AntiSpectator = false,
	AutoLeak = false,
	AutoHide = false,
	AntiSeeker = false,
	WalkSpeedOn = false,
	WalkSpeedValue = 22,
	JumpPowerOn = false,
	JumpPowerValue = 58,
	Noclip = false,
	InfiniteJump = false,
	Wallhop = false,
	NoCrouchSlow = false,
	NoHitEffects = false,
	IsSaving = false,
	IsFlinging = false,
	IsAutoHiding = false,
	SelectedFlingPlayer = nil,
}

local SavedKeys = {
	"AntiPCError", "InstaSaveTP", "FastInteract", "BeastAlert",
	"AutoBoostOn", "AutoBoostSpeed", "AutoHit", "AutoRope", "AutoFreeze",
	"ESPPlayers", "ESPComputers", "ESPPodsExits", "ESPVents", "ESPLockers",
	"Fullbright", "NoFog", "FPSBoost", "ThirdPerson", "ShiftLock", "ShiftLockBtnVisible",
	"AntiSpectator", "AutoLeak", "AutoHide", "AntiSeeker",
	"WalkSpeedOn", "WalkSpeedValue", "JumpPowerOn", "JumpPowerValue",
	"Noclip", "InfiniteJump", "Wallhop", "NoCrouchSlow", "NoHitEffects"
}

local function SaveConfig()
	if type(writefile) ~= "function" then return end
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CONFIG_FOLDER) then
			makefolder(CONFIG_FOLDER)
		end
		local data = {}
		for _, k in ipairs(SavedKeys) do
			data[k] = State[k]
		end
		writefile(CONFIG_PATH, HttpService:JSONEncode(data))
	end)
end

local function LoadConfig()
	if not (type(readfile) == "function" and type(isfile) == "function") then return end
	pcall(function()
		if isfile(CONFIG_PATH) then
			local decoded = HttpService:JSONDecode(readfile(CONFIG_PATH))
			if type(decoded) == "table" then
				for _, k in ipairs(SavedKeys) do
					if decoded[k] ~= nil and type(decoded[k]) == type(State[k]) then
						State[k] = decoded[k]
					end
				end
				if State.AutoBoostOn and State.WalkSpeedOn then
					State.WalkSpeedOn = false
				end
			end
		end
	end)
end

LoadConfig()

local StateListeners = {}
local function onStateChanged(key, fn)
	if not StateListeners[key] then
		StateListeners[key] = {}
	end
	table.insert(StateListeners[key], fn)
end

local function emitStateChanged(key)
	local list = StateListeners[key]
	if list then
		for _, fn in ipairs(list) do
			pcall(fn, State[key])
		end
	end
	SaveConfig()
end

local function GetRemote()
	return ReplicatedStorage:FindFirstChild("RemoteEvent")
end

local function FindActiveMap()
	local currentMapObj = ReplicatedStorage:FindFirstChild("CurrentMap")
	if currentMapObj and currentMapObj:IsA("ObjectValue") and currentMapObj.Value then
		return currentMapObj.Value
	end
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("Model") and obj.Name ~= "Lobby" then
			if obj:FindFirstChild("ComputerTable", true) or obj:FindFirstChild("FreezePod", true) then
				return obj
			end
		end
	end
	return nil
end

local function IsMatchActive()
	local isActiveVal = ReplicatedStorage:FindFirstChild("IsGameActive")
	if isActiveVal and isActiveVal:IsA("BoolValue") then
		if not isActiveVal.Value then
			return false
		end
	end
	return FindActiveMap() ~= nil
end

local function IsPlayerInLobby(plr)
	if not plr then return true end
	if not IsMatchActive() then
		return true
	end

	local stats = plr:FindFirstChild("TempPlayerStatsModule")
	if stats then
		local escaped = stats:FindFirstChild("Escaped")
		if escaped and escaped:IsA("BoolValue") and escaped.Value == true then
			return true
		end
		local health = stats:FindFirstChild("Health")
		if health and health:IsA("NumberValue") and health.Value <= 0 then
			return true
		end
	end

	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return true
	end

	local lobby = workspace:FindFirstChild("Lobby")
	if lobby then
		local okPivot, pivot = pcall(function()
			return lobby:GetPivot()
		end)
		if okPivot and pivot then
			if (root.Position - pivot.Position).Magnitude < 145 then
				return true
			end
		end
	end

	return false
end

local function IsPlayerInMatch(plr)
	return not IsPlayerInLobby(plr)
end

local function IsPlayerBeast(plr)
	if not plr then return false end
	local stats = plr:FindFirstChild("TempPlayerStatsModule")
	if stats and stats:FindFirstChild("IsBeast") then
		return stats.IsBeast.Value == true
	end
	local char = plr.Character
	if char and (char:FindFirstChild("BeastPowers") or char:FindFirstChild("Hammer")) then
		return true
	end
	return false
end

local function GetBeast()
	for _, plr in ipairs(Players:GetPlayers()) do
		if IsPlayerBeast(plr) then
			return plr
		end
	end
	return nil
end

local function IsPlayerCaptured(plr)
	if not plr then return false end
	local stats = plr:FindFirstChild("TempPlayerStatsModule")
	if stats and stats:FindFirstChild("Captured") then
		return stats.Captured.Value == true
	end
	return false
end

local lastRopedTarget = nil
local lastRopedAt = 0

local function IsPlayerRagdoll(plr)
	if not plr then return false end
	local stats = plr:FindFirstChild("TempPlayerStatsModule")
	if stats then
		local rag = stats:FindFirstChild("Ragdoll")
		if rag and rag:IsA("BoolValue") and rag.Value == true then
			return true
		end
		local hp = stats:FindFirstChild("Health")
		if hp and hp:IsA("NumberValue") and hp.Value <= 0 then
			return true
		end
	end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and (hum.PlatformStand or hum.Sit or hum:GetState() == Enum.HumanoidStateType.Physics or hum:GetState() == Enum.HumanoidStateType.Ragdoll) then
		return true
	end
	return false
end

local function IsPlayerRoped(plr)
	if not plr or IsPlayerCaptured(plr) then return false end
	local stats = plr:FindFirstChild("TempPlayerStatsModule")
	if stats then
		for _, child in ipairs(stats:GetChildren()) do
			if child:IsA("BoolValue") and child.Value == true then
				local n = child.Name:lower()
				if n:find("rope") or n:find("tie") or n:find("drag") or n:find("carry") then
					return true
				end
			end
		end
	end
	local myChar = LocalPlayer.Character
	local char = plr.Character
	if myChar and char then
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Constraint") or obj:IsA("Weld") then
				local p0 = obj:IsA("Constraint") and obj.Attachment0 and obj.Attachment0.Parent or obj.Part0
				local p1 = obj:IsA("Constraint") and obj.Attachment1 and obj.Attachment1.Parent or obj.Part1
				if p0 and p1 then
					if (p0:IsDescendantOf(myChar) and p1:IsDescendantOf(char)) or (p1:IsDescendantOf(myChar) and p0:IsDescendantOf(char)) then
						return true
					end
				end
			end
		end
	end
	if lastRopedTarget == plr and (tick() - lastRopedAt) < 12 and IsPlayerRagdoll(plr) then
		return true
	end
	return false
end

local function IsComputerDone(pcModel)
	if not pcModel or not pcModel.Parent then return true end
	local screen = pcModel:FindFirstChild("Screen")
	if screen and screen:IsA("BasePart") then
		if screen.Color == Color3.fromRGB(40, 127, 71) or screen.BrickColor == BrickColor.new("Dark green") then
			return true
		end
	end
	for _, d in ipairs(pcModel:GetDescendants()) do
		if d:IsA("BasePart") then
			local n = d.Name:lower()
			if n:find("screen") or n:find("monitor") or n:find("light") then
				if d.BrickColor == BrickColor.new("Dark green") or d.BrickColor == BrickColor.new("Lime green") or d.BrickColor == BrickColor.new("Bright green") then
					return true
				end
				if d.Color.G > 0.45 and d.Color.G > d.Color.R * 1.45 and d.Color.G > d.Color.B * 1.45 then
					return true
				end
			end
		elseif d:IsA("PointLight") or d:IsA("SurfaceLight") then
			if d.Enabled and d.Color.G > 0.5 and d.Color.G > d.Color.R * 1.45 and d.Color.G > d.Color.B * 1.45 then
				return true
			end
		end
	end
	return false
end

local function GetDistFromLocal(targetObj)
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot or not targetObj then return 0 end
	local pos
	if targetObj:IsA("BasePart") then
		pos = targetObj.Position
	elseif targetObj:IsA("Model") then
		local p = targetObj.PrimaryPart or targetObj:FindFirstChild("HumanoidRootPart") or targetObj:FindFirstChildWhichIsA("BasePart", true)
		if p then pos = p.Position end
	end
	if not pos then return 0 end
	return math.floor((myRoot.Position - pos).Magnitude)
end

local function restoreCharacterCollision()
	local char = LocalPlayer.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.Name == "HumanoidRootPart" or part.Name == "Torso" or part.Name == "UpperTorso" or part.Name == "LowerTorso" or part.Name == "Head" then
				part.CanCollide = true
			end
		end
	end
end

pcall(function()
	if hookmetamethod and newcclosure and getnamecallmethod then
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			local args = {...}
			if State.AntiPCError and method == "FireServer" and tostring(self) == "RemoteEvent" then
				if args[1] == "SetPlayerMinigameResult" and args[2] == false then
					args[2] = true
					return oldNamecall(self, unpack(args))
				end
			end
			return oldNamecall(self, ...)
		end))
	end
end)

pcall(function()
	if hookmetamethod and newcclosure then
		local check = checkcaller or function() return false end
		local oldNewIndex
		oldNewIndex = hookmetamethod(game, "__newindex", newcclosure(function(self, idx, val)
			if not check() then
				if State.NoCrouchSlow and self:IsA("Humanoid") and self.Parent == LocalPlayer.Character and idx == "WalkSpeed" then
					local minSpd = State.AutoBoostOn and State.AutoBoostSpeed or (State.WalkSpeedOn and State.WalkSpeedValue or 16)
					if type(val) == "number" and val < minSpd then
						val = minSpd
					end
				elseif State.NoHitEffects then
					local cam = workspace.CurrentCamera
					if self == cam and idx == "FieldOfView" and type(val) == "number" and val ~= 70 then
						val = 70
					elseif self:IsA("Humanoid") and self.Parent == LocalPlayer.Character and idx == "CameraOffset" then
						val = Vector3.zero
					end
				end
			end
			return oldNewIndex(self, idx, val)
		end))
	end
end)

local function GetBeastHammer()
	local char = LocalPlayer.Character
	if not char then return nil end
	local tool = char:FindFirstChild("Hammer") or LocalPlayer.Backpack:FindFirstChild("Hammer")
	if tool and tool.Parent == LocalPlayer.Backpack then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:EquipTool(tool)
		end
	end
	return char:FindFirstChild("Hammer")
end

local function FindNearestEmptyPod(originPos)
	local activeMap = FindActiveMap() or workspace
	local closestPod, bestDist = nil, math.huge
	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "FreezePod" and obj:IsA("Model") then
			local podPart = obj:FindFirstChild("PodTrigger", true) or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if podPart and podPart:IsA("BasePart") then
				local occupied = false
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and IsPlayerCaptured(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
						if (p.Character.HumanoidRootPart.Position - podPart.Position).Magnitude < 6 then
							occupied = true
							break
						end
					end
				end
				if not occupied then
					local d = (podPart.Position - originPos).Magnitude
					if d < bestDist then
						bestDist = d
						closestPod = podPart
					end
				end
			end
		end
	end
	return closestPod
end

local function FindPodForPlayer(targetPlr)
	local targetChar = targetPlr.Character
	local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if not targetRoot then return nil end

	local searchRoot = FindActiveMap() or workspace
	local closestPod, bestDist = nil, 25
	for _, obj in ipairs(searchRoot:GetDescendants()) do
		if obj.Name == "FreezePod" and obj:IsA("Model") then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if part then
				local d = (part.Position - targetRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					closestPod = part
				end
			end
		end
	end
	return closestPod
end

local function SetCharacterStealthVisual(char, hidden)
	if not char then return end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
			obj.LocalTransparencyModifier = hidden and 1 or 0
		elseif obj:IsA("Decal") then
			obj.Transparency = hidden and 1 or 0
		end
	end
end

local function ApplyFPSBoost(enabled)
	if not enabled then return end
	pcall(function()
		Lighting.GlobalShadows = false
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("BasePart") then
				v.Material = Enum.Material.SmoothPlastic
				v.Reflectance = 0
			elseif v:IsA("Decal") or v:IsA("Texture") then
				v.Transparency = 1
			elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
				v.Enabled = false
			end
		end
	end)
end

local function ServerHop()
	pcall(function()
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		local raw = game:HttpGet(url)
		local data = HttpService:JSONDecode(raw)
		if data and data.data then
			for _, srv in ipairs(data.data) do
				if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
					Notify("Server Hop", "Indo para outro servidor...", 2.5, "shuffle", Palette.VerifiedBlue)
					TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
					return
				end
			end
		end
		Notify("Server Hop", "Nenhum servidor disponível agora.", 2.4, "alert-circle", Palette.DangerColor)
	end)
end

local function restoreLocalCamera()
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if cam and hum then
		cam.CameraSubject = hum
	end
end

local function FlingTargetPlayer(targetPlr)
	if State.IsFlinging then
		Notify("Fling", "Já existe um fling em andamento!", 2.2, "alert-circle", Palette.DangerColor)
		return
	end
	if not targetPlr or targetPlr == LocalPlayer then
		Notify("Fling", "Selecione um jogador válido na lista.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end

	local targetChar = targetPlr.Character
	local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")

	if not (targetRoot and targetHum and myRoot and myHum) then
		Notify("Fling", "Alvo indisponível no momento.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end

	State.IsFlinging = true
	Notify("Fling Iniciado", "Arremessando " .. targetPlr.Name .. "...", 2.4, "flame", Palette.DangerColor)

	local savedCFrame = myRoot.CFrame
	local prevPlatformStand = myHum.PlatformStand
	local prevAutoRotate = myHum.AutoRotate
	local prevCameraSubject = workspace.CurrentCamera and workspace.CurrentCamera.CameraSubject

	local myBodyParts = {}
	for _, part in ipairs(myChar:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(myBodyParts, {
				part = part,
				col = part.CanCollide,
				group = part.CollisionGroup,
				massless = part.Massless,
			})
		end
	end

	local targetBodyParts = {}
	for _, part in ipairs(targetChar:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(targetBodyParts, {
				part = part,
				col = part.CanCollide,
				group = part.CollisionGroup,
			})
		end
	end

	if workspace.CurrentCamera and targetHum then
		workspace.CurrentCamera.CameraSubject = targetHum
	end

	myHum.AutoRotate = false
	myHum.PlatformStand = true

	local bav = Instance.new("BodyAngularVelocity")
	bav.Name = "CullinansFlingBAV"
	bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bav.P = math.huge
	bav.AngularVelocity = Vector3.new(9000, 9000, 9000)
	bav.Parent = myRoot

	local startTime = tick()
	local stepCount = 0
	local flungDone = false
	local initialTargetPos = targetRoot.Position

	local flingConn
	flingConn = RunService.Heartbeat:Connect(function()
		if not alive or not State.IsFlinging then
			if flingConn then flingConn:Disconnect() end
			return
		end

		if tick() - startTime >= 2.6 or not targetRoot or not targetRoot.Parent or not myRoot or not myRoot.Parent then
			if flingConn then flingConn:Disconnect() end
			return
		end

		if (targetRoot.Position - initialTargetPos).Magnitude > 110 or targetRoot.AssemblyLinearVelocity.Magnitude > 120 then
			flungDone = true
			if flingConn then flingConn:Disconnect() end
			return
		end

		stepCount += 1

		for _, entry in ipairs(myBodyParts) do
			if entry.part and entry.part.Parent then
				entry.part.CollisionGroup = "Default"
				entry.part.CanCollide = (entry.part == myRoot or entry.part.Name == "Torso" or entry.part.Name == "UpperTorso" or entry.part.Name == "LowerTorso")
				entry.part.Massless = false
			end
		end

		for _, entry in ipairs(targetBodyParts) do
			if entry.part and entry.part.Parent then
				entry.part.CollisionGroup = "Default"
				if entry.part == targetRoot or entry.part.Name == "Torso" or entry.part.Name == "UpperTorso" or entry.part.Name == "LowerTorso" then
					entry.part.CanCollide = true
				end
			end
		end

		local tVel = targetRoot.AssemblyLinearVelocity
		local clampedVel = Vector3.new(
			math.clamp(tVel.X, -40, 40),
			math.clamp(tVel.Y, -25, 25),
			math.clamp(tVel.Z, -40, 40)
		)
		local predictPos = targetRoot.Position + clampedVel * 0.14
		local spinAngle = stepCount * 1.35

		if stepCount % 2 == 0 then
			myRoot.CFrame = CFrame.new(predictPos + Vector3.new(0, -0.35, 0)) * CFrame.Angles(spinAngle, spinAngle * 1.7, spinAngle * 0.9)
			myRoot.AssemblyLinearVelocity = Vector3.new(math.cos(spinAngle) * 1800, 2200, math.sin(spinAngle) * 1800)
		else
			myRoot.CFrame = CFrame.new(predictPos + Vector3.new(math.cos(spinAngle) * 0.7, 0.35, math.sin(spinAngle) * 0.7)) * CFrame.Angles(-spinAngle, spinAngle * 2.1, -spinAngle)
			myRoot.AssemblyLinearVelocity = Vector3.new(-math.cos(spinAngle) * 1800, 1900, -math.sin(spinAngle) * 1800)
		end

		myRoot.AssemblyAngularVelocity = Vector3.new(9000, 9000, 9000)
	end)

	local waitStart = tick()
	while tick() - waitStart < 2.65 and not flungDone and alive and State.IsFlinging do
		task.wait(0.05)
	end
	if flingConn then flingConn:Disconnect() end

	pcall(function() bav:Destroy() end)

	for _, entry in ipairs(myBodyParts) do
		if entry.part and entry.part.Parent then
			entry.part.CollisionGroup = entry.group
			entry.part.CanCollide = entry.col
			entry.part.Massless = entry.massless
		end
	end

	for _, entry in ipairs(targetBodyParts) do
		if entry.part and entry.part.Parent then
			entry.part.CollisionGroup = entry.group
			entry.part.CanCollide = entry.col
		end
	end

	if workspace.CurrentCamera and prevCameraSubject and prevCameraSubject.Parent then
		workspace.CurrentCamera.CameraSubject = prevCameraSubject
	elseif not State.SpectateBeast then
		restoreLocalCamera()
	end

	if myRoot and myRoot.Parent then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = savedCFrame
	end
	if myHum and myHum.Parent then
		myHum.PlatformStand = prevPlatformStand
		myHum.AutoRotate = prevAutoRotate
		myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	task.delay(0.15, function()
		if myRoot and myRoot.Parent then
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
			myRoot.CFrame = savedCFrame
		end
		State.IsFlinging = false
		Notify("Fling Concluído", "Você voltou para sua posição.", 2.3, "check-circle", Palette.OnColor)
	end)
end

local function FindPodEntryPoint(podPart)
	local podModel = podPart:FindFirstAncestor("FreezePod") or podPart.Parent
	local podPos = podPart.Position
	local forward = podPart.CFrame.LookVector
	local right = podPart.CFrame.RightVector

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	if podModel then table.insert(ignore, podModel) end
	rayParams.FilterDescendantsInstances = ignore

	local candidateOffsets = {
		forward * 22,
		-forward * 22,
		right * 22,
		-right * 22,
		(forward + right).Unit * 24,
		(forward - right).Unit * 24,
		(-forward + right).Unit * 24,
		(-forward - right).Unit * 24,
		forward * 30,
		-forward * 30,
		right * 30,
		-right * 30,
	}

	local bestEntry = nil
	local bestScore = -math.huge

	for _, offset in ipairs(candidateOffsets) do
		local rawTarget = podPos + offset + Vector3.new(0, 3, 0)
		local floorHit = workspace:Raycast(rawTarget, Vector3.new(0, -14, 0), rayParams)
		if floorHit and floorHit.Position then
			local groundPos = floorHit.Position + Vector3.new(0, 3, 0)
			local headClear = workspace:Raycast(groundPos, Vector3.new(0, 5, 0), rayParams)
			if not headClear then
				local path = PathfindingService:CreatePath({
					AgentRadius = 2.0,
					AgentHeight = 5.0,
					AgentCanJump = true,
					WaypointSpacing = 3.5,
				})
				local ok = pcall(function()
					path:ComputeAsync(groundPos, podPos + forward * 3.5)
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					local wps = path:GetWaypoints()
					if #wps >= 2 then
						local score = 100 - (#wps * 1.5)
						local beast = GetBeast()
						local bRoot = beast and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
						if bRoot then
							score += math.min((groundPos - bRoot.Position).Magnitude, 60) * 0.6
						end
						if score > bestScore then
							bestScore = score
							bestEntry = groundPos
						end
					end
				end
			end
		end
	end

	return bestEntry or (podPos + forward * 16 + Vector3.new(0, 2, 0))
end

local function WalkHumanPathTo(targetPos, maxDuration, abortCheck)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return false end

	local path = PathfindingService:CreatePath({
		AgentRadius = 1.9,
		AgentHeight = 5.0,
		AgentCanJump = true,
		WaypointSpacing = 3.0,
	})

	local ok = pcall(function()
		path:ComputeAsync(root.Position, targetPos)
	end)

	local waypoints = {}
	if ok and path.Status == Enum.PathStatus.Success then
		waypoints = path:GetWaypoints()
	else
		waypoints = { { Position = targetPos, Action = Enum.PathWaypointAction.Walk } }
	end

	local tStart = tick()
	for idx, wp in ipairs(waypoints) do
		if idx == 1 and (wp.Position - root.Position).Magnitude < 2.5 then
			continue
		end
		if not alive or (abortCheck and abortCheck()) or tick() - tStart > maxDuration then
			return false
		end

		if wp.Action == Enum.PathWaypointAction.Jump then
			hum.Jump = true
		end

		hum:MoveTo(wp.Position)
		local wpStart = tick()
		while alive and tick() - wpStart < 1.35 do
			if (abortCheck and abortCheck()) or tick() - tStart > maxDuration then
				return false
			end
			local flatDist = ((wp.Position - root.Position) * Vector3.new(1, 0, 1)).Magnitude
			if flatDist <= 2.4 then
				break
			end
			if root.AssemblyLinearVelocity.Magnitude < 1.2 and tick() - wpStart > 0.45 then
				hum.Jump = true
				hum:MoveTo(wp.Position + Vector3.new(math.random(-2, 2), 0, math.random(-2, 2)))
			end
			task.wait(0.05)
		end
	end

	return true
end

task.spawn(function()
	while alive and task.wait(0.3) do
		if State.InstaSaveTP and not State.IsSaving and not State.IsFlinging and IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if myRoot and not IsPlayerCaptured(LocalPlayer) then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and IsPlayerCaptured(plr) then
						local podPart = FindPodForPlayer(plr)
						if podPart then
							State.IsSaving = true
							Notify("Smart Auto Save (4s)", "Avaliando rota para salvar " .. plr.Name .. " em 4s...", 3.5, "footprints", Palette.VerifiedBlue)

							local aborted = false
							local tStart = tick()
							while tick() - tStart < 4.0 do
								if not alive or not State.InstaSaveTP or IsPlayerInLobby(LocalPlayer) or IsPlayerCaptured(LocalPlayer) or not IsPlayerCaptured(plr) or IsPlayerInLobby(plr) then
									aborted = true
									break
								end
								task.wait(0.15)
							end

							if aborted then
								State.IsSaving = false
								break
							end

							myChar = LocalPlayer.Character
							myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
							local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
							podPart = FindPodForPlayer(plr)

							if myRoot and myHum and podPart and IsPlayerCaptured(plr) and IsPlayerInMatch(LocalPlayer) then
								local savedCFrame = myRoot.CFrame
								local entryPos = FindPodEntryPoint(podPart)
								local podFrontPos = podPart.Position + (podPart.CFrame.LookVector * 3.4)

								local function shouldAbortSave()
									return not alive or not State.InstaSaveTP or IsPlayerInLobby(LocalPlayer) or IsPlayerCaptured(LocalPlayer)
								end

								myRoot.CFrame = CFrame.new(entryPos, Vector3.new(podPart.Position.X, entryPos.Y, podPart.Position.Z))
								myRoot.AssemblyLinearVelocity = Vector3.zero
								task.wait(0.08)

								WalkHumanPathTo(podFrontPos, 4.5, function()
									return shouldAbortSave() or not IsPlayerCaptured(plr)
								end)

								if not shouldAbortSave() and IsPlayerCaptured(plr) then
									myHum:MoveTo(podFrontPos)
									local remote = GetRemote()
									local rescueStart = tick()
									while tick() - rescueStart < 1.3 and IsPlayerCaptured(plr) and not shouldAbortSave() do
										myHum:MoveTo(podPart.Position + podPart.CFrame.LookVector * 2.8)
										if remote then
											pcall(function()
												remote:FireServer("Input", "Action", true)
											end)
										end
										task.wait(0.08)
									end
								end

								if not shouldAbortSave() then
									local exitPos = FindPodEntryPoint(podPart)
									WalkHumanPathTo(exitPos, 3.8, shouldAbortSave)
								end

								if myRoot and myRoot.Parent and IsPlayerInMatch(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
									myHum:MoveTo(myRoot.Position)
									myRoot.CFrame = savedCFrame
									myRoot.AssemblyLinearVelocity = Vector3.zero
								end

								Notify("Resgate Concluído", "Salvo pela rota da sala e retornou!", 2.5, "check-circle", Palette.OnColor)
							end

							task.wait(1.5)
							State.IsSaving = false
							break
						end
					end
				end
			end
		end
	end
end)

local function IsBeastSeekerActive(beastPlr)
	if not beastPlr or not IsPlayerInMatch(beastPlr) then return false end
	local bChar = beastPlr.Character
	local bHum = bChar and bChar:FindFirstChildOfClass("Humanoid")
	local bRoot = bChar and bChar:FindFirstChild("HumanoidRootPart")

	local stats = beastPlr:FindFirstChild("TempPlayerStatsModule")
	if stats then
		for _, v in ipairs(stats:GetDescendants()) do
			if v:IsA("BoolValue") and v.Value == true then
				local n = v.Name:lower()
				if n:find("power") or n:find("seeker") or n:find("runner") or n:find("active") or n:find("ability") then
					return true
				end
			end
		end
	end

	if bChar then
		local bp = bChar:FindFirstChild("BeastPowers")
		if bp then
			for _, v in ipairs(bp:GetDescendants()) do
				if v:IsA("BoolValue") and v.Value == true then
					local n = v.Name:lower()
					if n:find("active") or n:find("use") or n:find("runner") or n:find("seeker") or n:find("power") then
						return true
					end
				end
			end
		end
		if bRoot then
			for _, snd in ipairs(bRoot:GetChildren()) do
				if snd:IsA("Sound") and snd.IsPlaying then
					local n = snd.Name:lower()
					if n:find("power") or n:find("seeker") or n:find("runner") or n:find("heartbeat") or n:find("ability") or n:find("roar") then
						return true
					end
				end
			end
		end
	end

	if bHum and bHum.WalkSpeed >= 21.5 then
		return true
	end

	return false
end

local function IsLockerObject(obj)
	if not obj or not obj.Parent then return false end
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
	local n = obj.Name:lower()
	if n:find("locker") or n:find("closet") or n:find("wardrobe") or n:find("cabinet") or n:find("armario") or n:find("hiding") then
		local cur = obj.Parent
		while cur and cur ~= workspace do
			if cur:IsA("Model") then
				local pn = cur.Name:lower()
				if pn:find("locker") or pn:find("closet") or pn:find("wardrobe") or pn:find("cabinet") or pn:find("armario") or pn:find("hiding") then
					return false
				end
			end
			cur = cur.Parent
		end
		if obj:IsA("Model") then
			return obj:FindFirstChildWhichIsA("BasePart", true) ~= nil
		end
		return true
	end
	return false
end

local function FindNearestLocker(originPos)
	local activeMap = FindActiveMap() or workspace
	local bestPart = nil
	local bestDist = math.huge
	local bestInsidePos = nil
	local bestTrigger = nil

	for _, obj in ipairs(activeMap:GetDescendants()) do
		if IsLockerObject(obj) then
			local part = obj:IsA("BasePart") and obj or (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))
			if part then
				local d = (part.Position - originPos).Magnitude
				if d < bestDist then
					bestDist = d
					bestPart = part
					bestTrigger = obj:FindFirstChildWhichIsA("ClickDetector", true) or obj:FindFirstChildWhichIsA("ProximityPrompt", true)
					bestInsidePos = part.Position - (part.CFrame.LookVector * 1.2)
				end
			end
		end
	end

	return bestPart, bestInsidePos, bestTrigger
end

local currentCrouchState = false
local function SetCrouchState(wantCrouch)
	if currentCrouchState == wantCrouch then return end
	local remote = GetRemote()
	if remote then
		pcall(function()
			remote:FireServer("Input", "Crouch", wantCrouch)
		end)
	end
	currentCrouchState = wantCrouch
end

local isHidingFromSeeker = false
task.spawn(function()
	while alive and task.wait(0.22) do
		if State.AntiSeeker and not isHidingFromSeeker and not State.IsSaving and not State.IsFlinging then
			if IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
				local beast = GetBeast()
				if beast and IsBeastSeekerActive(beast) then
					local myChar = LocalPlayer.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					if myRoot and myHum then
						local lockerPart, insidePos, trigger = FindNearestLocker(myRoot.Position)
						isHidingFromSeeker = true
						local savedCFrame = myRoot.CFrame

						if lockerPart and insidePos then
							Notify("Anti-Seeker", "Seeker ativo! Escondendo no armário...", 2.8, "door-closed", Palette.CyanColor)
							myRoot.CFrame = CFrame.new(lockerPart.Position + lockerPart.CFrame.LookVector * 2.8, lockerPart.Position)
							myRoot.AssemblyLinearVelocity = Vector3.zero
							task.wait(0.08)

							local remote = GetRemote()
							if remote then
								pcall(function() remote:FireServer("Input", "Action", true) end)
							end
							if trigger and trigger:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
								pcall(fireproximityprompt, trigger)
							elseif trigger and trigger:IsA("ClickDetector") and type(fireclickdetector) == "function" then
								pcall(fireclickdetector, trigger)
							end

							task.wait(0.1)
							myRoot.CFrame = CFrame.new(insidePos, insidePos + lockerPart.CFrame.LookVector)
							myRoot.AssemblyLinearVelocity = Vector3.zero
							SetCharacterStealthVisual(myChar, true)
						else
							Notify("Anti-Seeker", "Seeker ativo! Ocultando posição...", 2.8, "shield", Palette.CyanColor)
							myRoot.CFrame = savedCFrame * CFrame.new(0, -14, 0)
							myRoot.AssemblyLinearVelocity = Vector3.zero
							SetCharacterStealthVisual(myChar, true)
						end

						local hideStart = tick()
						while alive and State.AntiSeeker and tick() - hideStart < 14 do
							if IsPlayerInLobby(LocalPlayer) or IsPlayerCaptured(LocalPlayer) or not IsMatchActive() then
								break
							end
							local curBeast = GetBeast()
							if not curBeast or not IsBeastSeekerActive(curBeast) then
								task.wait(1.2)
								if not curBeast or not IsBeastSeekerActive(curBeast) then
									break
								end
							end
							if lockerPart and insidePos and myRoot and myRoot.Parent then
								myRoot.CFrame = CFrame.new(insidePos, insidePos + lockerPart.CFrame.LookVector)
								myRoot.AssemblyLinearVelocity = Vector3.zero
							elseif myRoot and myRoot.Parent then
								myRoot.CFrame = savedCFrame * CFrame.new(0, -14, 0)
								myRoot.AssemblyLinearVelocity = Vector3.zero
							end
							task.wait(0.08)
						end

						myChar = LocalPlayer.Character
						myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
						SetCharacterStealthVisual(myChar, false)

						if lockerPart and myRoot and myRoot.Parent and IsPlayerInMatch(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
							myRoot.CFrame = CFrame.new(lockerPart.Position + lockerPart.CFrame.LookVector * 3.2)
							myRoot.AssemblyLinearVelocity = Vector3.zero
							local remote = GetRemote()
							if remote then
								pcall(function() remote:FireServer("Input", "Action", true) end)
							end
							task.wait(0.1)
						end

						if myRoot and myRoot.Parent and IsPlayerInMatch(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
							myRoot.CFrame = savedCFrame
							myRoot.AssemblyLinearVelocity = Vector3.zero
						end

						isHidingFromSeeker = false
						Notify("Anti-Seeker", "Seeker acabou! Você voltou ao local.", 2.4, "check-circle", Palette.OnColor)
					end
				end
			end
		end
	end
end)

local function FindBestAutoHideSpot(myPos, beastPos)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	local beast = GetBeast()
	if beast and beast.Character then table.insert(ignore, beast.Character) end
	rayParams.FilterDescendantsInstances = ignore

	local activeMap = FindActiveMap() or workspace
	local bestSpot = nil
	local bestScore = -math.huge
	local bestMode = "wall"

	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "ComputerTable" and obj:IsA("Model") then
			local pcPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if pcPart and (pcPart.Position - myPos).Magnitude <= 24 then
				local awayDir = (pcPart.Position - beastPos) * Vector3.new(1, 0, 1)
				if awayDir.Magnitude > 0.1 then
					awayDir = awayDir.Unit
				else
					awayDir = pcPart.CFrame.LookVector
				end
				local candidateOffsets = {
					awayDir * 2.2,
					pcPart.CFrame.LookVector * 2.2,
					-pcPart.CFrame.LookVector * 2.2,
					pcPart.CFrame.RightVector * 2.2,
					-pcPart.CFrame.RightVector * 2.2,
				}
				for _, off in ipairs(candidateOffsets) do
					local probe = pcPart.Position + off + Vector3.new(0, 1.5, 0)
					local floorHit = workspace:Raycast(probe, Vector3.new(0, -8, 0), rayParams)
					if floorHit and floorHit.Position then
						local hidePos = floorHit.Position + Vector3.new(0, 1.15, 0)
						local losHit = workspace:Raycast(beastPos + Vector3.new(0, 2.2, 0), hidePos - (beastPos + Vector3.new(0, 2.2, 0)), rayParams)
						local dFromMe = (hidePos - myPos).Magnitude
						local dFromBeast = (hidePos - beastPos).Magnitude
						local score = (losHit and 65 or 18) + (dFromBeast * 0.7) - (dFromMe * 1.4)
						if score > bestScore then
							bestScore = score
							bestSpot = hidePos
							bestMode = "pc"
						end
					end
				end
			end
		end
	end

	for i = 0, 15 do
		local ang = (i / 16) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		for _, dist in ipairs({ 6, 11, 16 }) do
			local probe = myPos + dir * dist + Vector3.new(0, 2.0, 0)
			local wallBetweenMe = workspace:Raycast(myPos + Vector3.new(0, 1.5, 0), dir * dist, rayParams)
			if not wallBetweenMe then
				local floorHit = workspace:Raycast(probe, Vector3.new(0, -9, 0), rayParams)
				if floorHit and floorHit.Position then
					local hidePos = floorHit.Position + Vector3.new(0, 1.25, 0)
					local losHit = workspace:Raycast(beastPos + Vector3.new(0, 2.2, 0), hidePos - (beastPos + Vector3.new(0, 2.2, 0)), rayParams)
					if losHit then
						local dFromMe = (hidePos - myPos).Magnitude
						local dFromBeast = (hidePos - beastPos).Magnitude
						local score = 55 + (dFromBeast * 0.75) - (dFromMe * 1.35)
						if score > bestScore then
							bestScore = score
							bestSpot = hidePos
							bestMode = "wall"
						end
					end
				end
			end
		end
	end

	return bestSpot, bestMode
end

task.spawn(function()
	local autoHideNotified = false
	while alive and task.wait(0.16) do
		if State.AutoHide and not State.IsSaving and not State.IsFlinging and not isHidingFromSeeker then
			if IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				local beast = GetBeast()
				local bRoot = beast and IsPlayerInMatch(beast) and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")

				if myRoot and myHum and bRoot then
					local dist = (myRoot.Position - bRoot.Position).Magnitude
					if dist <= 50 then
						State.IsAutoHiding = true
						SetCrouchState(true)

						local hideSpot, hideMode = FindBestAutoHideSpot(myRoot.Position, bRoot.Position)
						if not autoHideNotified then
							autoHideNotified = true
							local msg = (hideMode == "pc") and "Beast a ≤50m! Deitando abaixo do PC..." or "Beast a ≤50m! Escondendo atrás da parede..."
							Notify("Auto Hide", msg, 2.5, "eye-off", Palette.CyanColor)
						end

						if hideSpot then
							local flatDist = ((hideSpot - myRoot.Position) * Vector3.new(1, 0, 1)).Magnitude
							if flatDist > 1.8 then
								myHum:MoveTo(hideSpot)
							else
								myHum:MoveTo(myRoot.Position)
								local awayLook = (myRoot.Position - bRoot.Position) * Vector3.new(1, 0, 1)
								if awayLook.Magnitude > 0.1 and not State.ShiftLock then
									myRoot.CFrame = CFrame.new(myRoot.Position, myRoot.Position + awayLook.Unit)
								end
							end
						end
					else
						if State.IsAutoHiding then
							State.IsAutoHiding = false
							autoHideNotified = false
							SetCrouchState(false)
							Notify("Auto Hide", "Beast afastou (>50m). Voltando ao normal.", 2.2, "check-circle", Palette.OnColor)
						end
					end
				end
			else
				if State.IsAutoHiding then
					State.IsAutoHiding = false
					autoHideNotified = false
					SetCrouchState(false)
				end
			end
		else
			if State.IsAutoHiding then
				State.IsAutoHiding = false
				autoHideNotified = false
				SetCrouchState(false)
			end
		end
	end
end)

local lastJukeTime = 0
local jukeSide = 1

local function EvaluateBestLeakPoint(myPos, beastPos, beastLook)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	local beast = GetBeast()
	if beast and beast.Character then table.insert(ignore, beast.Character) end
	rayParams.FilterDescendantsInstances = ignore

	local awayFromBeast = (myPos - beastPos) * Vector3.new(1, 0, 1)
	if awayFromBeast.Magnitude < 0.1 then
		awayFromBeast = Vector3.new(1, 0, 0)
	else
		awayFromBeast = awayFromBeast.Unit
	end

	local bestPos = nil
	local bestScore = -math.huge
	local bestHasCover = false

	for i = 0, 15 do
		local ang = (i / 16) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))

		for _, dist in ipairs({ 14, 26 }) do
			local candidate = myPos + dir * dist + Vector3.new(0, 2.5, 0)
			local wallCheck = workspace:Raycast(myPos + Vector3.new(0, 1.5, 0), dir * dist, rayParams)
			if not wallCheck then
				local floorCheck = workspace:Raycast(candidate, Vector3.new(0, -10, 0), rayParams)
				if floorCheck and floorCheck.Position then
					local groundPt = floorCheck.Position + Vector3.new(0, 2.5, 0)
					local newBeastDist = (groundPt - beastPos).Magnitude
					local alignmentAway = dir:Dot(awayFromBeast)

					local losHit = workspace:Raycast(beastPos + Vector3.new(0, 2.5, 0), (groundPt - beastPos), rayParams)
					local hasCover = (losHit ~= nil)

					local inFrontOfBeast = ((groundPt - beastPos).Unit):Dot(beastLook)

					local score = (newBeastDist * 1.4) + (alignmentAway * 22) + (hasCover and 28 or 0) - (inFrontOfBeast * 18)
					if score > bestScore then
						bestScore = score
						bestPos = groundPt
						bestHasCover = hasCover
					end
				end
			end
		end
	end

	return bestPos, bestHasCover
end

task.spawn(function()
	while alive and task.wait(0.14) do
		if State.AutoLeak and not State.IsSaving and not State.IsFlinging and not isHidingFromSeeker and not State.IsAutoHiding then
			if IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				local beast = GetBeast()
				local bRoot = beast and IsPlayerInMatch(beast) and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")

				if myRoot and myHum and bRoot then
					local toBeast = bRoot.Position - myRoot.Position
					local dist = toBeast.Magnitude

					if dist <= 38 then
						local rayParams = RaycastParams.new()
						rayParams.FilterType = Enum.RaycastFilterType.Exclude
						rayParams.FilterDescendantsInstances = { myChar, beast.Character }

						local hasLineOfSight = (workspace:Raycast(myRoot.Position + Vector3.new(0, 1.5, 0), toBeast, rayParams) == nil)
						local rightVec = Vector3.new(-toBeast.Unit.Z, 0, toBeast.Unit.X)

						if dist <= 13 and hasLineOfSight then
							SetCrouchState(false)
							if tick() - lastJukeTime > 0.65 then
								lastJukeTime = tick()
								jukeSide = -jukeSide
							end
							local jukeDir = (rightVec * jukeSide * 0.85 - toBeast.Unit * 0.55).Unit
							local jukeTarget = myRoot.Position + jukeDir * 10
							myHum:MoveTo(jukeTarget)
							if dist <= 9.5 and myHum.FloorMaterial ~= Enum.Material.Air then
								myHum.Jump = true
							end
						elseif not hasLineOfSight and dist > 11 and dist <= 26 then
							SetCrouchState(true)
							local coverStep = myRoot.Position - (toBeast.Unit * 3.5)
							myHum:MoveTo(coverStep)
						else
							local bestPos, bestHasCover = EvaluateBestLeakPoint(myRoot.Position, bRoot.Position, bRoot.CFrame.LookVector)
							if bestPos then
								if bestHasCover and dist > 18 then
									SetCrouchState(true)
								else
									SetCrouchState(false)
								end
								myHum:MoveTo(bestPos)

								local frontHit = workspace:Raycast(myRoot.Position - Vector3.new(0, 1.2, 0), myRoot.CFrame.LookVector * 3.5, rayParams)
								local headHit = workspace:Raycast(myRoot.Position + Vector3.new(0, 2.2, 0), myRoot.CFrame.LookVector * 3.5, rayParams)
								if frontHit and not headHit and myHum.FloorMaterial ~= Enum.Material.Air then
									myHum.Jump = true
								end
							end
						end
					else
						if currentCrouchState and not State.IsAutoHiding then
							SetCrouchState(false)
						end
					end
				end
			else
				if currentCrouchState and not State.IsAutoHiding then
					SetCrouchState(false)
				end
			end
		else
			if currentCrouchState and not State.IsAutoHiding then
				SetCrouchState(false)
			end
		end
	end
end)

pcall(function()
	if hookmetamethod and newcclosure and getnamecallmethod then
		local oldSpecCall
		oldSpecCall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			local args = {...}
			if State.AntiSpectator and method == "FireServer" then
				local rName = tostring(self):lower()
				if rName:find("spectat") or (type(args[1]) == "string" and args[1]:lower():find("spectat")) then
					return nil
				end
			end
			return oldSpecCall(self, ...)
		end))
	end
end)

task.spawn(function()
	local spinPhase = 0
	while alive and task.wait(0.08) do
		if State.AntiSpectator and not State.IsSaving and not State.IsFlinging and not isHidingFromSeeker then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
			if myRoot and myHum then
				spinPhase += 1
				local rootJoint = myRoot:FindFirstChild("RootJoint") or (myChar:FindFirstChild("LowerTorso") and myChar.LowerTorso:FindFirstChild("Root"))
				if rootJoint and rootJoint:IsA("Motor6D") then
					local jitterAngle = (spinPhase % 2 == 0) and math.rad(179) or math.rad(-179)
					rootJoint.C0 = rootJoint.C0 * CFrame.Angles(0, 0, jitterAngle)
					task.defer(function()
						if rootJoint and rootJoint.Parent then
							rootJoint.C0 = rootJoint.C0 * CFrame.Angles(0, 0, -jitterAngle)
						end
					end)
				end
			end
		end
	end
end)

task.spawn(function()
	while alive and task.wait(0.16) do
		if IsPlayerInMatch(LocalPlayer) and IsPlayerBeast(LocalPlayer) and not State.IsFlinging then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if myRoot and (State.AutoHit or State.AutoRope or State.AutoFreeze) then
				local hammer = GetBeastHammer()
				local hammerRemote = hammer and hammer:FindFirstChild("HammerEvent")
				local remote = GetRemote()

				if State.AutoHit and hammerRemote then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and not IsPlayerRagdoll(plr) and not IsPlayerCaptured(plr) then
							local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
							if tRoot and (myRoot.Position - tRoot.Position).Magnitude <= 14 then
								pcall(function()
									hammerRemote:FireServer("HammerClick", true)
									hammerRemote:FireServer("HammerHit", tRoot)
								end)
								break
							end
						end
					end
				end

				if State.AutoRope and hammerRemote then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and IsPlayerRagdoll(plr) and not IsPlayerCaptured(plr) and not IsPlayerRoped(plr) then
							local tChar = plr.Character
							local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
							local tTorso = tChar and (tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso") or tRoot)
							if tRoot and (myRoot.Position - tRoot.Position).Magnitude <= 16 then
								pcall(function()
									hammerRemote:FireServer("HammerRope", tTorso)
									hammerRemote:FireServer("HammerRope", tRoot)
									if remote then
										remote:FireServer("Input", "Action", true)
									end
								end)
								lastRopedTarget = plr
								lastRopedAt = tick()
								break
							end
						end
					end
				end

				if State.AutoFreeze then
					local ropedPlr = nil
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and IsPlayerRagdoll(plr) and not IsPlayerCaptured(plr) and IsPlayerRoped(plr) then
							local tRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
							if tRoot and (myRoot.Position - tRoot.Position).Magnitude <= 18 then
								ropedPlr = plr
								break
							end
						end
					end
					if ropedPlr then
						local pod = FindNearestEmptyPod(myRoot.Position)
						if pod then
							myRoot.CFrame = pod.CFrame * CFrame.new(0, 2.5, -2.5)
							myRoot.AssemblyLinearVelocity = Vector3.zero
							task.wait(0.08)
							if remote then
								pcall(function()
									remote:FireServer("Input", "Action", true)
								end)
							end
						end
					end
				end
			end
		end
	end
end)

local lastBeastWarn = 0
task.spawn(function()
	while alive and task.wait(0.5) do
		if State.BeastAlert and IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local beast = GetBeast()
			local bRoot = beast and IsPlayerInMatch(beast) and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and bRoot then
				local dist = (myRoot.Position - bRoot.Position).Magnitude
				if dist <= 28 and tick() - lastBeastWarn >= 5 then
					lastBeastWarn = tick()
					Notify("Beast Próxima!", beast.Name .. " está a " .. math.floor(dist) .. "m de você!", 2.5, "siren", Palette.DangerColor)
				end
			end
		end
	end
end)

task.spawn(function()
	while alive and task.wait(0.15) do
		if State.FastInteract and IsPlayerInMatch(LocalPlayer) then
			local remote = GetRemote()
			if remote then
				pcall(function()
					remote:FireServer("Input", "Action", true)
				end)
			end
		end
	end
end)

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "FTF_ESP_Container"
ESPFolder.Parent = ScreenGui

local ActiveESPMap = {}

local function RemoveESPKey(key)
	local entry = ActiveESPMap[key]
	if entry then
		if entry.hl then pcall(function() entry.hl:Destroy() end) end
		if entry.bb then pcall(function() entry.bb:Destroy() end) end
		ActiveESPMap[key] = nil
	end
end

local function ClearESPByTag(tag)
	for key, entry in pairs(ActiveESPMap) do
		if entry.tag == tag then
			RemoveESPKey(key)
		end
	end
end

local function UpsertHighlight(key, adornee, tag, color, textLabelStr, fillTransp, outlineTransp)
	if not adornee or not adornee.Parent then
		RemoveESPKey(key)
		return
	end

	local entry = ActiveESPMap[key]
	if not entry or not entry.hl or not entry.hl.Parent or entry.hl.Adornee ~= adornee then
		RemoveESPKey(key)

		local hl = Instance.new("Highlight")
		hl.Adornee = adornee
		hl.FillColor = color
		hl.OutlineColor = Palette.White
		hl.FillTransparency = fillTransp or 0.62
		hl.OutlineTransparency = outlineTransp or 0.08
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl:SetAttribute("Tag", tag)
		hl.Parent = ESPFolder

		local bb, lbl
		if textLabelStr then
			local part = adornee:IsA("BasePart") and adornee or (adornee.PrimaryPart or adornee:FindFirstChildWhichIsA("BasePart", true))
			if part then
				bb = Instance.new("BillboardGui")
				bb.Adornee = part
				bb.Size = UDim2.new(0, 160, 0, 22)
				bb.StudsOffset = Vector3.new(0, 2.6, 0)
				bb.AlwaysOnTop = true
				bb:SetAttribute("Tag", tag)
				bb.Parent = ESPFolder

				lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Font = FONT_MAIN
				lbl.Text = textLabelStr
				lbl.TextColor3 = color
				lbl.TextStrokeColor3 = Palette.Bg
				lbl.TextStrokeTransparency = 0.25
				lbl.TextSize = 12
				lbl.Parent = bb
			end
		end

		ActiveESPMap[key] = {
			tag = tag,
			adornee = adornee,
			hl = hl,
			bb = bb,
			lbl = lbl,
		}
		return
	end

	entry.hl.FillColor = color
	entry.hl.OutlineColor = (color == Palette.PCGrayWhite) and Palette.White or color
	entry.hl.FillTransparency = fillTransp or 0.62
	entry.hl.OutlineTransparency = outlineTransp or 0.08

	if entry.lbl and textLabelStr then
		entry.lbl.Text = textLabelStr
		entry.lbl.TextColor3 = color
	end
end

task.spawn(function()
	while alive and task.wait(0.25) do
		local activeMap = FindActiveMap()
		local validKeys = {}

		if State.ESPPlayers and activeMap then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and IsPlayerInMatch(plr) and plr.Character then
					local k = "plr_" .. tostring(plr.UserId)
					validKeys[k] = true
					local dist = GetDistFromLocal(plr.Character)
					local color = Palette.OnColor
					local label = plr.Name
					if IsPlayerBeast(plr) then
						color = Palette.DangerColor
						label = "BEAST • " .. plr.Name
					elseif IsPlayerCaptured(plr) then
						color = Palette.CyanColor
						label = "POD • " .. plr.Name
					elseif IsPlayerRagdoll(plr) then
						color = Palette.WarnColor
						label = "DOWN • " .. plr.Name
					end
					UpsertHighlight(k, plr.Character, "Players", color, label .. " [" .. tostring(dist) .. "m]", 0.58, 0.05)
				end
			end
		end

		if State.ESPComputers and activeMap then
			for _, obj in ipairs(activeMap:GetDescendants()) do
				if obj.Name == "ComputerTable" and obj:IsA("Model") then
					local k = "pc_" .. tostring(obj:GetDebugId())
					validKeys[k] = true
					local done = IsComputerDone(obj)
					local dist = GetDistFromLocal(obj)
					local pcColor = done and Palette.OnColor or Palette.PCGrayWhite
					local pcLabel = (done and "PC Hacked" or "PC") .. " [" .. tostring(dist) .. "m]"
					UpsertHighlight(k, obj, "Computers", pcColor, pcLabel, done and 0.52 or 0.64, 0.06)
				end
			end
		end

		if State.ESPPodsExits and activeMap then
			for _, obj in ipairs(activeMap:GetDescendants()) do
				if obj.Name == "FreezePod" and obj:IsA("Model") then
					local k = "pod_" .. tostring(obj:GetDebugId())
					validKeys[k] = true
					local dist = GetDistFromLocal(obj)
					UpsertHighlight(k, obj, "PodsExits", Palette.CyanColor, "Pod [" .. tostring(dist) .. "m]", 0.62, 0.08)
				elseif obj.Name == "ExitDoor" and obj:IsA("Model") then
					local k = "exit_" .. tostring(obj:GetDebugId())
					validKeys[k] = true
					local dist = GetDistFromLocal(obj)
					UpsertHighlight(k, obj, "PodsExits", Palette.WarnColor, "Exit [" .. tostring(dist) .. "m]", 0.62, 0.08)
				end
			end
		end

		if State.ESPVents and activeMap then
			for _, obj in ipairs(activeMap:GetDescendants()) do
				if (obj.Name == "Vent" or obj.Name == "VentHatch") and (obj:IsA("Model") or obj:IsA("BasePart")) then
					local k = "vent_" .. tostring(obj:GetDebugId())
					validKeys[k] = true
					local dist = GetDistFromLocal(obj)
					UpsertHighlight(k, obj, "Vents", Palette.PurpleColor, "Vent [" .. tostring(dist) .. "m]", 0.64, 0.08)
				end
			end
		end

		if State.ESPLockers then
			local searchContainer = activeMap or workspace
			local foundAny = false
			for _, obj in ipairs(searchContainer:GetDescendants()) do
				if IsLockerObject(obj) then
					foundAny = true
					local k = "locker_" .. tostring(obj:GetDebugId())
					validKeys[k] = true
					local dist = GetDistFromLocal(obj)
					UpsertHighlight(k, obj, "Lockers", Palette.LockerColor, "Locker [" .. tostring(dist) .. "m]", 0.62, 0.08)
				end
			end
			if not foundAny and searchContainer ~= workspace then
				local lobby = workspace:FindFirstChild("Lobby")
				for _, obj in ipairs(workspace:GetDescendants()) do
					if (not lobby or not obj:IsDescendantOf(lobby)) and IsLockerObject(obj) then
						local k = "locker_" .. tostring(obj:GetDebugId())
						validKeys[k] = true
						local dist = GetDistFromLocal(obj)
						UpsertHighlight(k, obj, "Lockers", Palette.LockerColor, "Locker [" .. tostring(dist) .. "m]", 0.62, 0.08)
					end
				end
			end
		end

		for key in pairs(ActiveESPMap) do
			if not validKeys[key] then
				RemoveESPKey(key)
			end
		end
	end
end)

local DefaultLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
}

local savedAtmosphereDensities = {}
local function applyNoFogState(enabled)
	if enabled then
		Lighting.FogStart = 100000
		Lighting.FogEnd = 100000
		for _, inst in ipairs(Lighting:GetDescendants()) do
			if inst:IsA("Atmosphere") then
				if savedAtmosphereDensities[inst] == nil then
					savedAtmosphereDensities[inst] = inst.Density
				end
				inst.Density = 0
			end
		end
	else
		Lighting.FogStart = DefaultLighting.FogStart
		if not State.Fullbright then
			Lighting.FogEnd = DefaultLighting.FogEnd
		end
		for inst, origDensity in pairs(savedAtmosphereDensities) do
			if inst and inst.Parent then
				inst.Density = origDensity
			end
		end
		table.clear(savedAtmosphereDensities)
	end
end

local noclipConn = RunService.Stepped:Connect(function()
	if not alive then return end
	if State.Noclip then
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
end)

local lastWallhop = 0
local jumpConn = UserInputService.JumpRequest:Connect(function()
	if not alive then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return end

	if State.InfiniteJump then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		return
	end

	if State.Wallhop and tick() - lastWallhop >= 0.22 then
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = { char }

			local dirs = {
				root.CFrame.LookVector,
				-root.CFrame.LookVector,
				root.CFrame.RightVector,
				-root.CFrame.RightVector,
			}

			local wallHit = nil
			for _, dir in ipairs(dirs) do
				local hit = workspace:Raycast(root.Position, dir * 3.4, rayParams)
				if hit and hit.Instance and hit.Instance.CanCollide then
					wallHit = hit
					break
				end
			end

			if wallHit then
				lastWallhop = tick()
				local flickAngle = math.rad(38)
				root.CFrame = root.CFrame * CFrame.Angles(0, flickAngle, 0)
				task.defer(function()
					if root and root.Parent then
						root.CFrame = root.CFrame * CFrame.Angles(0, -flickAngle, 0)
					end
				end)
				local jPower = State.JumpPowerOn and State.JumpPowerValue or 52
				local vel = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(vel.X, jPower, vel.Z)
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end)

local mainLoopConn = RunService.RenderStepped:Connect(function()
	if not alive then return end
	if State.Fullbright then
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(178, 178, 178)
	end

	if State.NoFog then
		Lighting.FogStart = 100000
		Lighting.FogEnd = 100000
		for _, inst in ipairs(Lighting:GetDescendants()) do
			if inst:IsA("Atmosphere") and inst.Density ~= 0 then
				if savedAtmosphereDensities[inst] == nil then
					savedAtmosphereDensities[inst] = inst.Density
				end
				inst.Density = 0
			end
		end
	end

	if State.NoHitEffects then
		local cam = workspace.CurrentCamera
		if cam and cam.FieldOfView ~= 70 then
			cam.FieldOfView = 70
		end
		for _, fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("BlurEffect") or fx:IsA("ColorCorrectionEffect") then
				fx.Enabled = false
			end
		end
	end

	if State.ThirdPerson or State.ShiftLock then
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		if State.ThirdPerson then
			LocalPlayer.CameraMaxZoomDistance = 16
			LocalPlayer.CameraMinZoomDistance = 6
		else
			LocalPlayer.CameraMaxZoomDistance = math.max(LocalPlayer.CameraMaxZoomDistance, 12)
			LocalPlayer.CameraMinZoomDistance = math.min(LocalPlayer.CameraMinZoomDistance, 6)
		end
	end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")

	if hum then
		if State.ShiftLock and not State.IsFlinging then
			hum.AutoRotate = false
			hum.CameraOffset = Vector3.new(1.75, 0, 0)
			local cam = workspace.CurrentCamera
			if cam and myRoot then
				local look = cam.CFrame.LookVector
				local flatDir = Vector3.new(look.X, 0, look.Z)
				if flatDir.Magnitude > 0.001 then
					myRoot.CFrame = CFrame.new(myRoot.Position, myRoot.Position + flatDir.Unit)
				end
			end
		elseif State.NoHitEffects and hum.CameraOffset ~= Vector3.zero then
			hum.CameraOffset = Vector3.zero
		end

		if State.AutoBoostOn then
			local shouldBoost = false
			if IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) and myRoot then
				local beast = GetBeast()
				local bRoot = beast and IsPlayerInMatch(beast) and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
				if bRoot and (myRoot.Position - bRoot.Position).Magnitude <= State.AutoBoostRadius then
					shouldBoost = true
				end
			end

			if shouldBoost then
				if not State.IsBoosting then
					State.IsBoosting = true
					Notify("Auto Boost", "Beast perto! Velocidade aumentada.", 2, "wind", Palette.OnColor)
				end
				hum.WalkSpeed = State.AutoBoostSpeed
			else
				if State.IsBoosting then
					State.IsBoosting = false
					hum.WalkSpeed = 16
					Notify("Auto Boost", "Beast afastou. Velocidade normal.", 2, "check-circle", Palette.Muted)
				elseif State.NoCrouchSlow and hum.WalkSpeed < 16 then
					hum.WalkSpeed = 16
				end
			end
		elseif State.WalkSpeedOn then
			hum.WalkSpeed = State.WalkSpeedValue
		elseif State.NoCrouchSlow and hum.WalkSpeed < 16 then
			hum.WalkSpeed = 16
		end

		if State.JumpPowerOn then
			hum.UseJumpPower = true
			hum.JumpPower = State.JumpPowerValue
		end
	end

	if State.SpectateBeast then
		local beast = GetBeast()
		local bHum = beast and beast.Character and beast.Character:FindFirstChildOfClass("Humanoid")
		local cam = workspace.CurrentCamera
		if cam and bHum then
			cam.CameraSubject = bHum
		end
	end
end)

local idleConn = LocalPlayer.Idled:Connect(function()
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)

local RootWindow = Instance.new("Frame")
RootWindow.Name = "RootWindow"
RootWindow.Size = UDim2.new(0, 496, 0, 344)
RootWindow.Position = UDim2.new(0.5, -248, 0.5, -172)
RootWindow.BackgroundTransparency = 1
RootWindow.BorderSizePixel = 0
RootWindow.Visible = false
RootWindow.Parent = ScreenGui

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.9
MainScale.Parent = RootWindow

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(1, 0, 1, 0)
MainFrame.Position = UDim2.new(0, 0, 0, 0)
MainFrame.BackgroundColor3 = Palette.Bg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = RootWindow
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local ResizeCurveBtn = Instance.new("TextButton")
ResizeCurveBtn.Name = "ResizeCornerArc"
ResizeCurveBtn.AnchorPoint = Vector2.new(1, 1)
ResizeCurveBtn.Position = UDim2.new(1, 9, 1, 9)
ResizeCurveBtn.Size = UDim2.new(0, 38, 0, 38)
ResizeCurveBtn.BackgroundTransparency = 1
ResizeCurveBtn.Text = ""
ResizeCurveBtn.AutoButtonColor = false
ResizeCurveBtn.ZIndex = 30
ResizeCurveBtn.Parent = RootWindow

local CurveArcClip = Instance.new("Frame")
CurveArcClip.Size = UDim2.new(1, 0, 1, 0)
CurveArcClip.BackgroundTransparency = 1
CurveArcClip.ClipsDescendants = true
CurveArcClip.Parent = ResizeCurveBtn

local CurveArcShape = Instance.new("Frame")
CurveArcShape.AnchorPoint = Vector2.new(1, 1)
CurveArcShape.Position = UDim2.new(1, -4, 1, -4)
CurveArcShape.Size = UDim2.new(0, 44, 0, 44)
CurveArcShape.BackgroundTransparency = 1
CurveArcShape.Parent = CurveArcClip
Instance.new("UICorner", CurveArcShape).CornerRadius = UDim.new(1, 0)

local CurveStroke = Instance.new("UIStroke")
CurveStroke.Color = Palette.White
CurveStroke.Thickness = 3.2
CurveStroke.Transparency = 0.3
CurveStroke.Parent = CurveArcShape

local SizeBadge = Instance.new("TextLabel")
SizeBadge.AnchorPoint = Vector2.new(1, 1)
SizeBadge.Position = UDim2.new(1, -14, 1, -14)
SizeBadge.Size = UDim2.new(0, 76, 0, 24)
SizeBadge.BackgroundColor3 = Palette.SurfaceAlt
SizeBadge.BackgroundTransparency = 0.08
SizeBadge.BorderSizePixel = 0
SizeBadge.Font = FONT_MAIN
SizeBadge.Text = "496 × 344"
SizeBadge.TextColor3 = Palette.White
SizeBadge.TextSize = 11
SizeBadge.Visible = false
SizeBadge.ZIndex = 35
SizeBadge.Parent = ResizeCurveBtn
Instance.new("UICorner", SizeBadge).CornerRadius = UDim.new(0, 7)

local SizeBadgeStroke = Instance.new("UIStroke")
SizeBadgeStroke.Color = Palette.White
SizeBadgeStroke.Thickness = 1
SizeBadgeStroke.Transparency = 0.65
SizeBadgeStroke.Parent = SizeBadge

do
	local resizing = false
	local resizeInput = nil
	local startMousePos = Vector2.zero
	local startSize = Vector2.new(496, 344)

	ResizeCurveBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeInput = input
			startMousePos = Vector2.new(input.Position.X, input.Position.Y)
			startSize = Vector2.new(RootWindow.AbsoluteSize.X, RootWindow.AbsoluteSize.Y)

			SizeBadge.Text = math.floor(startSize.X) .. " × " .. math.floor(startSize.Y)
			SizeBadge.Visible = true
			tw(CurveStroke, 0.16, { Transparency = 0, Thickness = 4, Color = Palette.VerifiedBlue })
			tw(CurveArcShape, 0.16, { Size = UDim2.new(0, 48, 0, 48) })

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
					resizeInput = nil
					SizeBadge.Visible = false
					tw(CurveStroke, 0.2, { Transparency = 0.3, Thickness = 3.2, Color = Palette.White })
					tw(CurveArcShape, 0.2, { Size = UDim2.new(0, 44, 0, 44) })
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input == resizeInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local deltaX = input.Position.X - startMousePos.X
			local deltaY = input.Position.Y - startMousePos.Y

			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local maxW = math.max(410, math.min(760, vp.X - 48))
			local maxH = math.max(270, math.min(540, vp.Y - 40))

			local newW = math.floor(math.clamp(startSize.X + deltaX, 400, maxW) + 0.5)
			local newH = math.floor(math.clamp(startSize.Y + deltaY, 265, maxH) + 0.5)

			RootWindow.Size = UDim2.new(0, newW, 0, newH)
			SizeBadge.Text = newW .. " × " .. newH
		end
	end)
end

local MiniBtn = Instance.new("ImageButton")
MiniBtn.Name = "MiniImageBtn"
MiniBtn.Size = UDim2.new(0, 56, 0, 56)
MiniBtn.Position = RootWindow.Position
MiniBtn.BackgroundColor3 = Palette.Bg
MiniBtn.BorderSizePixel = 0
MiniBtn.ScaleType = Enum.ScaleType.Fit
MiniBtn.AutoButtonColor = false
MiniBtn.Visible = false
MiniBtn.Parent = ScreenGui
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(1, 0)

local MiniStroke = Instance.new("UIStroke")
MiniStroke.Color = Palette.White
MiniStroke.Thickness = 1.4
MiniStroke.Transparency = 0.35
MiniStroke.Parent = MiniBtn

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 58)
Header.BackgroundColor3 = Palette.Surface
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderPhoto = Instance.new("ImageLabel")
HeaderPhoto.Name = "HeaderPhoto"
HeaderPhoto.Size = UDim2.new(0, 68, 0, 46)
HeaderPhoto.Position = UDim2.new(0, 10, 0.5, -23)
HeaderPhoto.BackgroundTransparency = 1
HeaderPhoto.BorderSizePixel = 0
HeaderPhoto.ScaleType = Enum.ScaleType.Fit
HeaderPhoto.Parent = Header

task.spawn(function()
	while not assetsReady and alive do
		task.wait(0.05)
	end
	local chosen = bannerAsset or charAsset
	if chosen then
		if HeaderPhoto and HeaderPhoto.Parent then
			HeaderPhoto.Image = chosen
		end
		if MiniBtn and MiniBtn.Parent then
			MiniBtn.Image = chosen
		end
	end
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 136, 0, 22)
TitleLabel.Position = UDim2.new(0, 84, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = FONT_MAIN
TitleLabel.Text = "Flee the Facility V1!"
TitleLabel.TextSize = 16
TitleLabel.TextColor3 = Palette.White
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = Header

local AuthorRow = Instance.new("Frame")
AuthorRow.Size = UDim2.new(0, 136, 0, 18)
AuthorRow.Position = UDim2.new(0, 84, 0, 31)
AuthorRow.BackgroundTransparency = 1
AuthorRow.Parent = Header

local AuthorLayout = Instance.new("UIListLayout")
AuthorLayout.FillDirection = Enum.FillDirection.Horizontal
AuthorLayout.VerticalAlignment = Enum.VerticalAlignment.Center
AuthorLayout.Padding = UDim.new(0, 5)
AuthorLayout.SortOrder = Enum.SortOrder.LayoutOrder
AuthorLayout.Parent = AuthorRow

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Size = UDim2.new(0, 0, 1, 0)
SubTitleLabel.AutomaticSize = Enum.AutomaticSize.X
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Font = FONT_MAIN
SubTitleLabel.Text = "by cullinans"
SubTitleLabel.TextSize = 13
SubTitleLabel.TextColor3 = Palette.White
SubTitleLabel.TextTransparency = 0.15
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLabel.LayoutOrder = 1
SubTitleLabel.Parent = AuthorRow

local VerifiedBadge = Instance.new("ImageLabel")
VerifiedBadge.Size = UDim2.new(0, 15, 0, 15)
VerifiedBadge.LayoutOrder = 2
VerifiedBadge.Parent = AuthorRow
setLucideIcon(VerifiedBadge, "badge-check", 48, Palette.VerifiedBlue)

local function createHeaderIconButton(iconName, offsetX)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 28, 0, 28)
	btn.Position = UDim2.new(1, offsetX, 0.5, -14)
	btn.BackgroundColor3 = Palette.Bg
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = Header
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local ic = Instance.new("ImageLabel")
	ic.Size = UDim2.new(0, 16, 0, 16)
	ic.Position = UDim2.new(0.5, -8, 0.5, -8)
	ic.Parent = btn
	setLucideIcon(ic, iconName, 48)

	return btn
end

local MinBtn = createHeaderIconButton("minus", -70)
local CloseBtn = createHeaderIconButton("x", -36)

local SideBar = Instance.new("ScrollingFrame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 132, 1, -58)
SideBar.Position = UDim2.new(0, 0, 0, 58)
SideBar.BackgroundColor3 = Palette.Surface
SideBar.BorderSizePixel = 0
SideBar.ScrollBarThickness = 0
SideBar.CanvasSize = UDim2.new(0, 0, 0, 250)
SideBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideBar.Parent = MainFrame

local SingleDivider = Instance.new("Frame")
SingleDivider.Name = "TabDivider"
SingleDivider.Size = UDim2.new(0, 1, 1, -58)
SingleDivider.Position = UDim2.new(0, 131, 0, 58)
SingleDivider.BackgroundColor3 = Palette.White
SingleDivider.BackgroundTransparency = 0.65
SingleDivider.BorderSizePixel = 0
SingleDivider.ZIndex = 4
SingleDivider.Parent = MainFrame

local TabIndicator = Instance.new("Frame")
TabIndicator.Size = UDim2.new(0, 3, 0, 24)
TabIndicator.Position = UDim2.new(0, 6, 0, 19)
TabIndicator.BackgroundColor3 = Palette.White
TabIndicator.BorderSizePixel = 0
TabIndicator.ZIndex = 3
TabIndicator.Parent = SideBar
Instance.new("UICorner", TabIndicator).CornerRadius = UDim.new(1, 0)

local Tabs = {}
local Pages = {}

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -132, 1, -58)
ContentArea.Position = UDim2.new(0, 132, 0, 58)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = MainFrame

local currentTabIndex = 1
local SearchResultsScroll
local SearchBox

local function selectTab(tabIndex)
	currentTabIndex = tabIndex
	if SearchBox and SearchBox.Text ~= "" then
		SearchBox.Text = ""
	end
	if SearchResultsScroll then
		SearchResultsScroll.Visible = false
	end

	local targetY = 19 + (tabIndex - 1) * 44
	tw(TabIndicator, 0.22, {Position = UDim2.new(0, 6, 0, targetY)})

	for i, item in ipairs(Tabs) do
		local active = (i == tabIndex)
		item.btn.BackgroundTransparency = active and 0 or 1
		item.lbl.TextTransparency = active and 0 or 0.45
		item.ic.ImageTransparency = active and 0 or 0.45
		Pages[i].Visible = active
	end
end

local function createTab(text, iconName, tabIndex, customPage)
	local posY = 12 + (tabIndex - 1) * 44
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -14, 0, 36)
	btn.Position = UDim2.new(0, 7, 0, posY)
	btn.BackgroundColor3 = Palette.SurfaceAlt
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = SideBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local ic = Instance.new("ImageLabel")
	ic.Size = UDim2.new(0, 17, 0, 17)
	ic.Position = UDim2.new(0, 11, 0.5, -8.5)
	ic.Parent = btn
	setLucideIcon(ic, iconName, 48)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -36, 1, 0)
	lbl.Position = UDim2.new(0, 34, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = FONT_MAIN
	lbl.Text = text
	lbl.TextSize = 14
	lbl.TextColor3 = Palette.White
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = btn

	local page = customPage
	if not page then
		page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 2
		page.ScrollBarImageColor3 = Palette.Muted
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = ContentArea

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 12)
		pad.PaddingBottom = UDim.new(0, 12)
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 12)
		pad.Parent = page

		local list = Instance.new("UIListLayout")
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, 10)
		list.Parent = page
	else
		page.Visible = false
		page.Parent = ContentArea
	end

	Tabs[tabIndex] = { btn = btn, ic = ic, lbl = lbl }
	Pages[tabIndex] = page

	btn.Activated:Connect(function()
		selectTab(tabIndex)
	end)

	return page
end

local FeatureRegistry = {}

local function renderOnOffCard(parentPage, categoryName, title, desc, iconName, stateKey, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 56)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 12, 0.5, -16)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 8)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 18, 0, 18)
	Ic.Position = UDim2.new(0.5, -9, 0.5, -9)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -130, 0, 20)
	TitleLbl.Position = UDim2.new(0, 52, 0, 8)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.White
	TitleLbl.TextSize = 15
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local DescLbl = Instance.new("TextLabel")
	DescLbl.Size = UDim2.new(1, -130, 0, 16)
	DescLbl.Position = UDim2.new(0, 52, 0, 30)
	DescLbl.BackgroundTransparency = 1
	DescLbl.Font = FONT_MAIN
	DescLbl.Text = desc
	DescLbl.TextColor3 = Palette.Muted
	DescLbl.TextSize = 12
	DescLbl.TextXAlignment = Enum.TextXAlignment.Left
	DescLbl.TextTruncate = Enum.TextTruncate.AtEnd
	DescLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 64, 0, 30)
	Btn.Position = UDim2.new(1, -76, 0.5, -15)
	Btn.BackgroundColor3 = State[stateKey] and Palette.OnColor or Palette.Track
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = State[stateKey] and "ON" or "OFF"
	Btn.TextColor3 = Palette.White
	Btn.TextSize = 13
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

	local function syncVisual()
		if not Btn or not Btn.Parent then return end
		local isOn = State[stateKey]
		Btn.Text = isOn and "ON" or "OFF"
		tw(Btn, 0.18, {
			BackgroundColor3 = isOn and Palette.OnColor or Palette.Track
		})
	end

	onStateChanged(stateKey, syncVisual)

	Btn.Activated:Connect(function()
		State[stateKey] = not State[stateKey]
		local isOn = State[stateKey]
		emitStateChanged(stateKey)

		Notify(
			title,
			isOn and "Enabled." or "Disabled.",
			2.2,
			iconName,
			isOn and Palette.OnColor or Palette.Muted
		)

		if callback then
			callback(isOn)
		end
	end)

	return Card
end

local function addOnOffCard(page, categoryName, title, desc, iconName, stateKey, callback)
	table.insert(FeatureRegistry, {
		kind = "onoff",
		category = categoryName,
		title = title,
		desc = desc,
		keywords = (title .. " " .. desc .. " " .. categoryName):lower(),
		render = function(targetParent)
			return renderOnOffCard(targetParent, categoryName, title, desc, iconName, stateKey, callback)
		end,
	})
	return renderOnOffCard(page, categoryName, title, desc, iconName, stateKey, callback)
end

local function renderSliderToggleCard(parentPage, title, iconName, toggleKey, valKey, minVal, maxVal, options)
	options = options or {}
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 82)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 30, 0, 30)
	IcBox.Position = UDim2.new(0, 12, 0, 10)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 8)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 17, 0, 17)
	Ic.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -135, 0, 22)
	TitleLbl.Position = UDim2.new(0, 50, 0, 14)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title .. " • " .. tostring(State[valKey])
	TitleLbl.TextColor3 = Palette.White
	TitleLbl.TextSize = 14
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 64, 0, 28)
	Btn.Position = UDim2.new(1, -76, 0, 11)
	Btn.BackgroundColor3 = State[toggleKey] and Palette.OnColor or Palette.Track
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = State[toggleKey] and "ON" or "OFF"
	Btn.TextColor3 = Palette.White
	Btn.TextSize = 13
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

	local HitArea = Instance.new("TextButton")
	HitArea.Size = UDim2.new(1, -24, 0, 24)
	HitArea.Position = UDim2.new(0, 12, 0, 48)
	HitArea.BackgroundTransparency = 1
	HitArea.Text = ""
	HitArea.AutoButtonColor = false
	HitArea.Parent = Card

	local Track = Instance.new("Frame")
	Track.Size = UDim2.new(1, 0, 0, 6)
	Track.Position = UDim2.new(0, 0, 0.5, -3)
	Track.BackgroundColor3 = Palette.Track
	Track.BorderSizePixel = 0
	Track.Parent = HitArea
	Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

	local initRatio = math.clamp((State[valKey] - minVal) / (maxVal - minVal), 0, 1)
	local Fill = Instance.new("Frame")
	Fill.Size = UDim2.new(initRatio, 0, 1, 0)
	Fill.BackgroundColor3 = Palette.White
	Fill.BorderSizePixel = 0
	Fill.Parent = Track
	Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame")
	Knob.AnchorPoint = Vector2.new(0.5, 0.5)
	Knob.Size = UDim2.new(0, 14, 0, 14)
	Knob.Position = UDim2.new(initRatio, 0, 0.5, 0)
	Knob.BackgroundColor3 = Palette.White
	Knob.BorderSizePixel = 0
	Knob.Parent = Track
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local function syncValueVisual()
		if not TitleLbl or not TitleLbl.Parent then return end
		local val = State[valKey]
		TitleLbl.Text = title .. " • " .. tostring(val)
		local snapped = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
		Fill.Size = UDim2.new(snapped, 0, 1, 0)
		Knob.Position = UDim2.new(snapped, 0, 0.5, 0)
	end

	local function refreshVisual()
		if not Btn or not Btn.Parent then return end
		local locked = options.isLocked and options.isLocked()
		local isOn = State[toggleKey]
		if locked then
			Btn.Text = "LOCK"
			Btn.TextColor3 = Palette.Muted
			tw(Btn, 0.18, { BackgroundColor3 = Palette.Locked })
		else
			Btn.Text = isOn and "ON" or "OFF"
			Btn.TextColor3 = Palette.White
			tw(Btn, 0.18, { BackgroundColor3 = isOn and Palette.OnColor or Palette.Track })
		end
	end

	refreshVisual()
	onStateChanged(toggleKey, refreshVisual)
	onStateChanged(valKey, syncValueVisual)
	if options.lockKey then
		onStateChanged(options.lockKey, refreshVisual)
	end

	local sliding = false
	local function updateSlider(inputX)
		local absPos = Track.AbsolutePosition.X
		local absSize = Track.AbsoluteSize.X
		if absSize <= 0 then return end
		local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
		local val = math.floor(minVal + alpha * (maxVal - minVal) + 0.5)
		State[valKey] = val
		emitStateChanged(valKey)
	end

	HitArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateSlider(input.Position.X)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					sliding = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateSlider(input.Position.X)
		end
	end)

	Btn.Activated:Connect(function()
		if options.isLocked and options.isLocked() then
			if options.onBlocked then
				options.onBlocked()
			end
			return
		end

		State[toggleKey] = not State[toggleKey]
		local isOn = State[toggleKey]
		emitStateChanged(toggleKey)

		Notify(
			title,
			isOn and ("Enabled (" .. tostring(State[valKey]) .. ")") or "Disabled.",
			2.2,
			iconName,
			isOn and Palette.OnColor or Palette.Muted
		)
		if isOn and options.onToggleOn then
			options.onToggleOn()
		elseif not isOn and options.onToggleOff then
			options.onToggleOff()
		end
	end)

	return {
		Card = Card,
		Refresh = refreshVisual,
	}
end

local function addSliderToggleCard(page, categoryName, title, descKeywords, iconName, toggleKey, valKey, minVal, maxVal, options)
	table.insert(FeatureRegistry, {
		kind = "slider",
		category = categoryName,
		title = title,
		desc = descKeywords,
		keywords = (title .. " " .. descKeywords .. " " .. categoryName):lower(),
		render = function(targetParent)
			return renderSliderToggleCard(targetParent, title, iconName, toggleKey, valKey, minVal, maxVal, options).Card
		end,
	})
	return renderSliderToggleCard(page, title, iconName, toggleKey, valKey, minVal, maxVal, options)
end

local function renderActionCard(parentPage, title, desc, btnText, iconName, accentColor, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 56)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 12, 0.5, -16)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 8)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 18, 0, 18)
	Ic.Position = UDim2.new(0.5, -9, 0.5, -9)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48, accentColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -138, 0, 20)
	TitleLbl.Position = UDim2.new(0, 52, 0, 8)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.White
	TitleLbl.TextSize = 15
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local DescLbl = Instance.new("TextLabel")
	DescLbl.Size = UDim2.new(1, -138, 0, 16)
	DescLbl.Position = UDim2.new(0, 52, 0, 30)
	DescLbl.BackgroundTransparency = 1
	DescLbl.Font = FONT_MAIN
	DescLbl.Text = desc
	DescLbl.TextColor3 = Palette.Muted
	DescLbl.TextSize = 12
	DescLbl.TextXAlignment = Enum.TextXAlignment.Left
	DescLbl.TextTruncate = Enum.TextTruncate.AtEnd
	DescLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 74, 0, 30)
	Btn.Position = UDim2.new(1, -86, 0.5, -15)
	Btn.BackgroundColor3 = accentColor
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = btnText
	Btn.TextColor3 = Palette.White
	Btn.TextSize = 12
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

	Btn.Activated:Connect(function()
		if callback then
			callback()
		end
	end)

	return Card
end

local function addActionCard(page, categoryName, title, desc, btnText, iconName, accentColor, callback)
	table.insert(FeatureRegistry, {
		kind = "action",
		category = categoryName,
		title = title,
		desc = desc,
		keywords = (title .. " " .. desc .. " " .. btnText .. " " .. categoryName):lower(),
		render = function(targetParent)
			return renderActionCard(targetParent, title, desc, btnText, iconName, accentColor, callback)
		end,
	})
	return renderActionCard(page, title, desc, btnText, iconName, accentColor, callback)
end

local function renderFlingDropdownCard(parentPage)
	local dropdownOpen = false

	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 62)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.ClipsDescendants = true
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 10)

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 12, 0, 15)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 8)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 18, 0, 18)
	Ic.Position = UDim2.new(0.5, -9, 0.5, -9)
	Ic.Parent = IcBox
	setLucideIcon(Ic, "flame", 48, Palette.DangerColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -172, 0, 20)
	TitleLbl.Position = UDim2.new(0, 52, 0, 10)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = "Fling Players"
	TitleLbl.TextColor3 = Palette.White
	TitleLbl.TextSize = 15
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local SelectedLbl = Instance.new("TextLabel")
	SelectedLbl.Size = UDim2.new(1, -172, 0, 16)
	SelectedLbl.Position = UDim2.new(0, 52, 0, 32)
	SelectedLbl.BackgroundTransparency = 1
	SelectedLbl.Font = FONT_MAIN
	SelectedLbl.Text = "Target: None"
	SelectedLbl.TextColor3 = Palette.Muted
	SelectedLbl.TextSize = 12
	SelectedLbl.TextXAlignment = Enum.TextXAlignment.Left
	SelectedLbl.TextTruncate = Enum.TextTruncate.AtEnd
	SelectedLbl.Parent = Card

	local function syncTargetLabel()
		if not SelectedLbl or not SelectedLbl.Parent then return end
		local sel = State.SelectedFlingPlayer
		if sel and sel.Parent then
			local beast = IsPlayerBeast(sel)
			SelectedLbl.Text = "Target: " .. (beast and ("BEAST • " .. sel.Name) or sel.Name)
			SelectedLbl.TextColor3 = beast and Palette.DangerColor or Palette.OnColor
		else
			SelectedLbl.Text = "Target: None"
			SelectedLbl.TextColor3 = Palette.Muted
		end
	end
	syncTargetLabel()
	onStateChanged("SelectedFlingPlayer", syncTargetLabel)

	local ArrowBtn = Instance.new("TextButton")
	ArrowBtn.Size = UDim2.new(0, 32, 0, 30)
	ArrowBtn.Position = UDim2.new(1, -114, 0, 16)
	ArrowBtn.BackgroundColor3 = Palette.SurfaceAlt
	ArrowBtn.BorderSizePixel = 0
	ArrowBtn.Text = ""
	ArrowBtn.AutoButtonColor = false
	ArrowBtn.Parent = Card
	Instance.new("UICorner", ArrowBtn).CornerRadius = UDim.new(0, 8)

	local ArrowIcon = Instance.new("ImageLabel")
	ArrowIcon.Size = UDim2.new(0, 16, 0, 16)
	ArrowIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
	ArrowIcon.Parent = ArrowBtn
	setLucideIcon(ArrowIcon, "chevron-down", 48, Palette.White)

	local FlingBtn = Instance.new("TextButton")
	FlingBtn.Size = UDim2.new(0, 64, 0, 30)
	FlingBtn.Position = UDim2.new(1, -76, 0, 16)
	FlingBtn.BackgroundColor3 = Palette.DangerColor
	FlingBtn.BorderSizePixel = 0
	FlingBtn.Font = FONT_MAIN
	FlingBtn.Text = "FLING"
	FlingBtn.TextColor3 = Palette.White
	FlingBtn.TextSize = 12
	FlingBtn.AutoButtonColor = false
	FlingBtn.Parent = Card
	Instance.new("UICorner", FlingBtn).CornerRadius = UDim.new(0, 8)

	local ListFrame = Instance.new("ScrollingFrame")
	ListFrame.Size = UDim2.new(1, -24, 0, 118)
	ListFrame.Position = UDim2.new(0, 12, 0, 62)
	ListFrame.BackgroundColor3 = Palette.Bg
	ListFrame.BorderSizePixel = 0
	ListFrame.ScrollBarThickness = 2
	ListFrame.ScrollBarImageColor3 = Palette.Muted
	ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ListFrame.Parent = Card
	Instance.new("UICorner", ListFrame).CornerRadius = UDim.new(0, 8)

	local ListPad = Instance.new("UIPadding")
	ListPad.PaddingTop = UDim.new(0, 6)
	ListPad.PaddingBottom = UDim.new(0, 6)
	ListPad.PaddingLeft = UDim.new(0, 6)
	ListPad.PaddingRight = UDim.new(0, 6)
	ListPad.Parent = ListFrame

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Padding = UDim.new(0, 5)
	ListLayout.Parent = ListFrame

	local function refreshPlayerList()
		for _, child in ipairs(ListFrame:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end

		local allPlayers = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				table.insert(allPlayers, plr)
			end
		end

		table.sort(allPlayers, function(a, b)
			local aBeast = IsPlayerBeast(a) and 0 or 1
			local bBeast = IsPlayerBeast(b) and 0 or 1
			if aBeast ~= bBeast then
				return aBeast < bBeast
			end
			return a.Name:lower() < b.Name:lower()
		end)

		if #allPlayers == 0 then
			local emptyBtn = Instance.new("TextButton")
			emptyBtn.Size = UDim2.new(1, 0, 0, 28)
			emptyBtn.BackgroundColor3 = Palette.SurfaceAlt
			emptyBtn.BorderSizePixel = 0
			emptyBtn.Font = FONT_MAIN
			emptyBtn.Text = "No other players"
			emptyBtn.TextColor3 = Palette.Muted
			emptyBtn.TextSize = 12
			emptyBtn.AutoButtonColor = false
			emptyBtn.Parent = ListFrame
			Instance.new("UICorner", emptyBtn).CornerRadius = UDim.new(0, 6)
			return
		end

		for _, plr in ipairs(allPlayers) do
			local beast = IsPlayerBeast(plr)
			local isSelected = (State.SelectedFlingPlayer == plr)

			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, 0, 0, 28)
			itemBtn.BackgroundColor3 = isSelected and Palette.VerifiedBlue or Palette.SurfaceAlt
			itemBtn.BorderSizePixel = 0
			itemBtn.Font = FONT_MAIN
			itemBtn.Text = (beast and "[BEAST] " or "[PLAYER] ") .. plr.Name
			itemBtn.TextColor3 = beast and (isSelected and Palette.White or Palette.DangerColor) or Palette.White
			itemBtn.TextSize = 12
			itemBtn.TextXAlignment = Enum.TextXAlignment.Left
			itemBtn.AutoButtonColor = false
			itemBtn.Parent = ListFrame
			Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 6)

			local p = Instance.new("UIPadding")
			p.PaddingLeft = UDim.new(0, 10)
			p.Parent = itemBtn

			itemBtn.Activated:Connect(function()
				State.SelectedFlingPlayer = plr
				emitStateChanged("SelectedFlingPlayer")
				refreshPlayerList()
			end)
		end
	end

	ArrowBtn.Activated:Connect(function()
		dropdownOpen = not dropdownOpen
		if dropdownOpen then
			setLucideIcon(ArrowIcon, "chevron-up", 48, Palette.White)
			refreshPlayerList()
			tw(Card, 0.22, { Size = UDim2.new(1, 0, 0, 190) })
		else
			setLucideIcon(ArrowIcon, "chevron-down", 48, Palette.White)
			tw(Card, 0.2, { Size = UDim2.new(1, 0, 0, 62) })
		end
	end)

	FlingBtn.Activated:Connect(function()
		if not State.SelectedFlingPlayer or not State.SelectedFlingPlayer.Parent then
			local beast = GetBeast()
			if beast and beast ~= LocalPlayer then
				State.SelectedFlingPlayer = beast
				emitStateChanged("SelectedFlingPlayer")
			else
				Notify("Fling", "Select a player from the list!", 2.5, "chevron-down", Palette.DangerColor)
				return
			end
		end
		FlingTargetPlayer(State.SelectedFlingPlayer)
	end)

	return Card
end

local function addFlingDropdownCard(page, categoryName)
	table.insert(FeatureRegistry, {
		kind = "fling",
		category = categoryName,
		title = "Fling Players",
		desc = "Fling beast or selected player",
		keywords = "fling beast players arremessar jogar longe main",
		render = function(targetParent)
			return renderFlingDropdownCard(targetParent)
		end,
	})
	return renderFlingDropdownCard(page)
end

local SearchBarFrame = Instance.new("Frame")
SearchBarFrame.Name = "HeaderSearchBar"
SearchBarFrame.Size = UDim2.new(1, -304, 0, 30)
SearchBarFrame.Position = UDim2.new(0, 224, 0.5, -15)
SearchBarFrame.BackgroundColor3 = Palette.Bg
SearchBarFrame.BorderSizePixel = 0
SearchBarFrame.ZIndex = 5
SearchBarFrame.Parent = Header
Instance.new("UICorner", SearchBarFrame).CornerRadius = UDim.new(0, 8)

local SearchBarStroke = Instance.new("UIStroke")
SearchBarStroke.Color = Palette.White
SearchBarStroke.Thickness = 1
SearchBarStroke.Transparency = 0.78
SearchBarStroke.Parent = SearchBarFrame

local SearchIcon = Instance.new("ImageLabel")
SearchIcon.Size = UDim2.new(0, 14, 0, 14)
SearchIcon.Position = UDim2.new(0, 9, 0.5, -7)
SearchIcon.ZIndex = 6
SearchIcon.Parent = SearchBarFrame
setLucideIcon(SearchIcon, "search", 48, Palette.Muted)

SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -54, 1, 0)
SearchBox.Position = UDim2.new(0, 28, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Font = FONT_MAIN
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Palette.Muted
SearchBox.Text = ""
SearchBox.TextColor3 = Palette.White
SearchBox.TextSize = 12
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.ClipsDescendants = true
SearchBox.ZIndex = 6
SearchBox.Parent = SearchBarFrame

local ClearSearchBtn = Instance.new("TextButton")
ClearSearchBtn.Size = UDim2.new(0, 20, 0, 20)
ClearSearchBtn.Position = UDim2.new(1, -24, 0.5, -10)
ClearSearchBtn.BackgroundColor3 = Palette.SurfaceAlt
ClearSearchBtn.BorderSizePixel = 0
ClearSearchBtn.Text = ""
ClearSearchBtn.AutoButtonColor = false
ClearSearchBtn.Visible = false
ClearSearchBtn.ZIndex = 6
ClearSearchBtn.Parent = SearchBarFrame
Instance.new("UICorner", ClearSearchBtn).CornerRadius = UDim.new(0, 6)

local ClearSearchIcon = Instance.new("ImageLabel")
ClearSearchIcon.Size = UDim2.new(0, 11, 0, 11)
ClearSearchIcon.Position = UDim2.new(0.5, -5.5, 0.5, -5.5)
ClearSearchIcon.ZIndex = 7
ClearSearchIcon.Parent = ClearSearchBtn
setLucideIcon(ClearSearchIcon, "x", 48, Palette.Muted)

SearchResultsScroll = Instance.new("ScrollingFrame")
SearchResultsScroll.Name = "SearchResultsPage"
SearchResultsScroll.Size = UDim2.new(1, 0, 1, 0)
SearchResultsScroll.Position = UDim2.new(0, 0, 0, 0)
SearchResultsScroll.BackgroundTransparency = 1
SearchResultsScroll.BorderSizePixel = 0
SearchResultsScroll.ScrollBarThickness = 2
SearchResultsScroll.ScrollBarImageColor3 = Palette.Muted
SearchResultsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
SearchResultsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SearchResultsScroll.Visible = false
SearchResultsScroll.Parent = ContentArea

local SearchResultsPad = Instance.new("UIPadding")
SearchResultsPad.PaddingTop = UDim.new(0, 12)
SearchResultsPad.PaddingBottom = UDim.new(0, 12)
SearchResultsPad.PaddingLeft = UDim.new(0, 12)
SearchResultsPad.PaddingRight = UDim.new(0, 12)
SearchResultsPad.Parent = SearchResultsScroll

local SearchResultsList = Instance.new("UIListLayout")
SearchResultsList.SortOrder = Enum.SortOrder.LayoutOrder
SearchResultsList.Padding = UDim.new(0, 10)
SearchResultsList.Parent = SearchResultsScroll

local MainPage = createTab("Main", "shield-check", 1)
local BeastPage = createTab("Beast", "skull", 2)
local VisualPage = createTab("Visual", "eye", 3)
local PlayerPage = createTab("Player", "gamepad-2", 4)
local MiscPage = createTab("Misc", "sliders-horizontal", 5)

local walkSpeedCardRef

addOnOffCard(MainPage, "Main", "Anti-PC Error", "Never fail PC skill checks", "cpu", "AntiPCError")
addOnOffCard(MainPage, "Main", "Insta Save", "Smart 4s path rescue from pod", "zap", "InstaSaveTP")
addOnOffCard(MainPage, "Main", "Auto Hide", "Hide behind wall or under PC (50m)", "eye-off", "AutoHide")
addOnOffCard(MainPage, "Main", "Auto Leak", "Smart AI juke, crouch & escape Beast", "route", "AutoLeak")
addOnOffCard(MainPage, "Main", "Anti-Seeker", "Auto hide in locker when Seeker activates", "door-closed", "AntiSeeker")
addOnOffCard(MainPage, "Main", "Fast Interact", "Quick pod & door action", "mouse-pointer-click", "FastInteract")
addOnOffCard(MainPage, "Main", "Beast Alert", "Warn when Beast is near", "siren", "BeastAlert")

addFlingDropdownCard(MainPage, "Main")

addSliderToggleCard(MainPage, "Main", "Auto Boost", "Speed boost near Beast", "wind", "AutoBoostOn", "AutoBoostSpeed", 20, 48, {
	onToggleOn = function()
		if State.WalkSpeedOn then
			State.WalkSpeedOn = false
			emitStateChanged("WalkSpeedOn")
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = 16 end
		end
		if walkSpeedCardRef then
			walkSpeedCardRef.Refresh()
		end
	end,
	onToggleOff = function()
		State.IsBoosting = false
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
		if walkSpeedCardRef then
			walkSpeedCardRef.Refresh()
		end
	end,
})

addActionCard(MainPage, "Main", "TP Free PC", "Teleport to active computer", "TP", "monitor", Palette.VerifiedBlue, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("Lobby", "Wait for match to start.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	local activeMap = FindActiveMap()
	if not activeMap then return end
	local beast = GetBeast()
	local bRoot = beast and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
	local bestPart, bestDist = nil, -1
	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "ComputerTable" and obj:IsA("Model") and not IsComputerDone(obj) then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if part then
				local d = bRoot and (part.Position - bRoot.Position).Magnitude or 999
				if d > bestDist then
					bestDist = d
					bestPart = part
				end
			end
		end
	end
	if bestPart then
		myRoot.CFrame = bestPart.CFrame * CFrame.new(0, 2.5, -3)
		Notify("Teleport", "Teleported to safe PC!", 2.4, "monitor", Palette.VerifiedBlue)
		return
	end
	Notify("Notice", "No active PC found.", 2.4, "alert-circle", Palette.DangerColor)
end)

addActionCard(MainPage, "Main", "TP Exit", "Teleport to exit door", "TP", "door-open", Palette.OnColor, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("Lobby", "Wait for match to start.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	local activeMap = FindActiveMap()
	if not activeMap then return end
	local beast = GetBeast()
	local bRoot = beast and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
	local bestPart, bestDist = nil, -1
	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "ExitDoor" and obj:IsA("Model") then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if part then
				local d = bRoot and (part.Position - bRoot.Position).Magnitude or 999
				if d > bestDist then
					bestDist = d
					bestPart = part
				end
			end
		end
	end
	if bestPart then
		myRoot.CFrame = bestPart.CFrame * CFrame.new(0, 2.5, -4)
		Notify("Teleport", "Teleported to exit door!", 2.4, "door-open", Palette.OnColor)
		return
	end
	Notify("Notice", "No exit door found.", 2.4, "alert-circle", Palette.DangerColor)
end)

addOnOffCard(BeastPage, "Beast", "Auto Hit", "Auto swing hammer near players", "hammer", "AutoHit")
addOnOffCard(BeastPage, "Beast", "Auto Rope", "Auto tie downed survivors", "link", "AutoRope")
addOnOffCard(BeastPage, "Beast", "Auto Freeze", "Auto carry & freeze in pod", "snowflake", "AutoFreeze")

addOnOffCard(VisualPage, "Visual", "Spectate Beast", "Watch Beast camera live", "video", "SpectateBeast", function(on)
	if on then
		local beast = GetBeast()
		if not beast then
			Notify("Spectate", "No Beast in match.", 2.4, "alert-circle", Palette.DangerColor)
		end
	else
		restoreLocalCamera()
	end
end)
addOnOffCard(VisualPage, "Visual", "Player ESP", "State colors & live distance", "users", "ESPPlayers", function(on)
	if not on then ClearESPByTag("Players") end
end)
addOnOffCard(VisualPage, "Visual", "PC ESP", "White-gray PCs, green when hacked", "monitor", "ESPComputers", function(on)
	if not on then ClearESPByTag("Computers") end
end)
addOnOffCard(VisualPage, "Visual", "Locker ESP", "Highlight hiding lockers & closets", "door-closed", "ESPLockers", function(on)
	if not on then ClearESPByTag("Lockers") end
end)
addOnOffCard(VisualPage, "Visual", "Pod & Exit ESP", "Freeze pods & exit doors", "door-open", "ESPPodsExits", function(on)
	if not on then ClearESPByTag("PodsExits") end
end)
addOnOffCard(VisualPage, "Visual", "Vent ESP", "Highlight escape vents", "wind", "ESPVents", function(on)
	if not on then ClearESPByTag("Vents") end
end)
addOnOffCard(VisualPage, "Visual", "Fullbright", "Bright map without shadows", "sun", "Fullbright", function(on)
	if not on then
		Lighting.Brightness = DefaultLighting.Brightness
		Lighting.ClockTime = DefaultLighting.ClockTime
		if not State.NoFog then
			Lighting.FogEnd = DefaultLighting.FogEnd
		end
		Lighting.GlobalShadows = DefaultLighting.GlobalShadows
		Lighting.Ambient = DefaultLighting.Ambient
	end
end)
addOnOffCard(VisualPage, "Visual", "No Fog", "Remove map fog & atmosphere", "cloud-off", "NoFog", function(on)
	applyNoFogState(on)
end)
addOnOffCard(VisualPage, "Visual", "FPS Boost", "Simplify materials & particles", "zap", "FPSBoost", function(on)
	if on then ApplyFPSBoost(true) end
end)

walkSpeedCardRef = addSliderToggleCard(PlayerPage, "Player", "WalkSpeed", "Custom walk speed", "gauge", "WalkSpeedOn", "WalkSpeedValue", 16, 65, {
	lockKey = "AutoBoostOn",
	isLocked = function()
		return State.AutoBoostOn
	end,
	onBlocked = function()
		Notify("WalkSpeed Locked", "Disable Auto Boost first.", 2.6, "lock", Palette.DangerColor)
	end,
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
	end,
})

addSliderToggleCard(PlayerPage, "Player", "JumpPower", "Custom jump power", "arrow-up-circle", "JumpPowerOn", "JumpPowerValue", 50, 150, {
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.JumpPower = 50 end
	end,
})

addOnOffCard(PlayerPage, "Player", "No Crouch Slow", "Keep full speed while crouching", "footprints", "NoCrouchSlow")
addOnOffCard(PlayerPage, "Player", "No Hit Effects", "Block shake, FOV & blur effects", "shield-off", "NoHitEffects")

addOnOffCard(MiscPage, "Misc", "Anti-Spectator", "Block players from spectating you", "eye-off", "AntiSpectator")
addOnOffCard(MiscPage, "Misc", "Noclip", "Walk through walls & doors", "ghost", "Noclip", function(on)
	if not on then
		restoreCharacterCollision()
	end
end)

addOnOffCard(MiscPage, "Misc", "Infinite Jump", "Jump infinitely in mid-air", "feather", "InfiniteJump")
addOnOffCard(MiscPage, "Misc", "Wallhop", "Flick & jump off walls easily", "arrow-up-right", "Wallhop")

if State.ShiftLock then
	State.ShiftLockBtnVisible = true
end

local ShiftLockQuickBtn = Instance.new("TextButton")
ShiftLockQuickBtn.Name = "ShiftLockQuickBtn"
ShiftLockQuickBtn.Size = UDim2.new(0, 46, 0, 46)
ShiftLockQuickBtn.Position = UDim2.new(1, -74, 0.5, 42)
ShiftLockQuickBtn.BackgroundColor3 = Palette.Bg
ShiftLockQuickBtn.BorderSizePixel = 0
ShiftLockQuickBtn.Text = ""
ShiftLockQuickBtn.AutoButtonColor = false
ShiftLockQuickBtn.Visible = State.ShiftLockBtnVisible
ShiftLockQuickBtn.ZIndex = 25
ShiftLockQuickBtn.Parent = ScreenGui
Instance.new("UICorner", ShiftLockQuickBtn).CornerRadius = UDim.new(1, 0)

local ShiftLockStroke = Instance.new("UIStroke")
ShiftLockStroke.Color = State.ShiftLock and Palette.OnColor or Palette.Muted
ShiftLockStroke.Thickness = 1.6
ShiftLockStroke.Transparency = 0.2
ShiftLockStroke.Parent = ShiftLockQuickBtn

local ShiftLockQuickIcon = Instance.new("ImageLabel")
ShiftLockQuickIcon.Size = UDim2.new(0, 22, 0, 22)
ShiftLockQuickIcon.Position = UDim2.new(0.5, -11, 0.5, -11)
ShiftLockQuickIcon.ZIndex = 26
ShiftLockQuickIcon.Parent = ShiftLockQuickBtn
setLucideIcon(ShiftLockQuickIcon, "crosshair", 48, State.ShiftLock and Palette.OnColor or Palette.Muted)

local function updateShiftLockButtonVisual(enabled)
	if not (ShiftLockQuickBtn and ShiftLockQuickBtn.Parent) then return end
	if enabled then
		State.ShiftLockBtnVisible = true
	end
	ShiftLockQuickBtn.Visible = State.ShiftLockBtnVisible
	local col = enabled and Palette.OnColor or Palette.Muted
	ShiftLockStroke.Color = col
	setLucideIcon(ShiftLockQuickIcon, "crosshair", 48, col)
end

local function applyShiftLockState(enabled)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if enabled then
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		if LocalPlayer.CameraMaxZoomDistance < 8 then
			LocalPlayer.CameraMaxZoomDistance = 14
		end
		if LocalPlayer.CameraMinZoomDistance > 6 then
			LocalPlayer.CameraMinZoomDistance = 6
		end
		local cam = workspace.CurrentCamera
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if cam and root and (cam.CFrame.Position - root.Position).Magnitude < 4 then
			cam.CFrame = CFrame.new(root.Position - cam.CFrame.LookVector * 8 + Vector3.new(0, 2, 0), root.Position)
		end
	else
		if hum then
			hum.AutoRotate = true
			hum.CameraOffset = Vector3.zero
		end
		if not State.ThirdPerson then
			LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
		end
	end
	updateShiftLockButtonVisual(enabled)
end

onStateChanged("ShiftLock", function(isOn)
	applyShiftLockState(isOn)
end)

do
	local dragging, moved, dragInput, dragStart, startPos
	ShiftLockQuickBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = ShiftLockQuickBtn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved then
						State.ShiftLock = not State.ShiftLock
						emitStateChanged("ShiftLock")
						Notify("ShiftLock", State.ShiftLock and "Enabled." or "Disabled.", 2, "crosshair", State.ShiftLock and Palette.OnColor or Palette.Muted)
					end
				end
			end)
		end
	end)
	ShiftLockQuickBtn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			ShiftLockQuickBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

addOnOffCard(MiscPage, "Misc", "ShiftLock", "Over-the-shoulder lock for mobile", "crosshair", "ShiftLock", function(on)
	if on then
		State.ShiftLockBtnVisible = true
		SaveConfig()
	end
	applyShiftLockState(on)
end)

addOnOffCard(MiscPage, "Misc", "Third Person", "Unlock third person camera", "camera", "ThirdPerson", function(on)
	if not on and not State.ShiftLock then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end)

addActionCard(MiscPage, "Misc", "YouTube • @cullinansscripts", "Copy channel link", "COPY", "youtube", Palette.DangerColor, function()
	local link = "https://youtube.com/@cullinansscripts?si=ykGEP0qgr-sPwiGZ"
	if type(setclipboard) == "function" then
		pcall(setclipboard, link)
	end
	Notify("YouTube Copied", "@cullinansscripts link copied!", 3, "youtube", Palette.DangerColor)
end)

addActionCard(MiscPage, "Misc", "Rejoin", "Reconnect to current server", "REJOIN", "refresh-cw", Palette.VerifiedBlue, function()
	Notify("Rejoin", "Reconnecting to server...", 2.5, "refresh-cw", Palette.VerifiedBlue)
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
end)

addActionCard(MiscPage, "Misc", "Server Hop", "Switch to another public server", "HOP", "shuffle", Palette.OnColor, ServerHop)

local function updateSearchResults()
	local rawQuery = SearchBox.Text or ""
	ClearSearchBtn.Visible = (#rawQuery > 0)
	local q = rawQuery:lower():gsub("^%s+", ""):gsub("%s+$", "")

	if q == "" then
		SearchResultsScroll.Visible = false
		for i, page in ipairs(Pages) do
			page.Visible = (i == currentTabIndex)
		end
		return
	end

	for _, page in ipairs(Pages) do
		page.Visible = false
	end
	SearchResultsScroll.Visible = true

	for _, child in ipairs(SearchResultsScroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local matches = {}
	for _, feat in ipairs(FeatureRegistry) do
		if feat.keywords:find(q, 1, true) then
			table.insert(matches, feat)
		end
	end

	if #matches == 0 then
		local EmptyCard = Instance.new("Frame")
		EmptyCard.Size = UDim2.new(1, 0, 0, 64)
		EmptyCard.BackgroundColor3 = Palette.Surface
		EmptyCard.BorderSizePixel = 0
		EmptyCard.Parent = SearchResultsScroll
		Instance.new("UICorner", EmptyCard).CornerRadius = UDim.new(0, 10)

		local EmptyLbl = Instance.new("TextLabel")
		EmptyLbl.Size = UDim2.new(1, -24, 1, 0)
		EmptyLbl.Position = UDim2.new(0, 12, 0, 0)
		EmptyLbl.BackgroundTransparency = 1
		EmptyLbl.Font = FONT_MAIN
		EmptyLbl.Text = 'No results for "' .. rawQuery .. '"'
		EmptyLbl.TextColor3 = Palette.Muted
		EmptyLbl.TextSize = 13
		EmptyLbl.TextWrapped = true
		EmptyLbl.Parent = EmptyCard
		return
	end

	for _, feat in ipairs(matches) do
		feat.render(SearchResultsScroll)
	end
end

SearchBox.Focused:Connect(function()
	tw(SearchBarStroke, 0.16, { Transparency = 0.25, Color = Palette.VerifiedBlue })
	setLucideIcon(SearchIcon, "search", 48, Palette.VerifiedBlue)
end)

SearchBox.FocusLost:Connect(function()
	tw(SearchBarStroke, 0.16, { Transparency = 0.78, Color = Palette.White })
	setLucideIcon(SearchIcon, "search", 48, Palette.Muted)
end)

SearchBox:GetPropertyChangedSignal("Text"):Connect(updateSearchResults)

ClearSearchBtn.Activated:Connect(function()
	SearchBox.Text = ""
	updateSearchResults()
end)

updateSearchResults()
selectTab(1)

if State.FPSBoost then
	ApplyFPSBoost(true)
end
if State.ShiftLock then
	applyShiftLockState(true)
end

local ConfirmOverlay = Instance.new("Frame")
ConfirmOverlay.Name = "ConfirmOverlay"
ConfirmOverlay.Size = UDim2.new(1, 0, 1, 0)
ConfirmOverlay.BackgroundColor3 = Palette.Bg
ConfirmOverlay.BackgroundTransparency = 0.28
ConfirmOverlay.BorderSizePixel = 0
ConfirmOverlay.Visible = false
ConfirmOverlay.ZIndex = 50
ConfirmOverlay.Parent = MainFrame

local ConfirmCard = Instance.new("Frame")
ConfirmCard.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmCard.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmCard.Size = UDim2.new(0, 290, 0, 152)
ConfirmCard.BackgroundColor3 = Palette.Surface
ConfirmCard.BorderSizePixel = 0
ConfirmCard.ZIndex = 51
ConfirmCard.Parent = ConfirmOverlay
Instance.new("UICorner", ConfirmCard).CornerRadius = UDim.new(0, 12)

local ConfirmStroke = Instance.new("UIStroke")
ConfirmStroke.Color = Palette.White
ConfirmStroke.Thickness = 1.2
ConfirmStroke.Transparency = 0.55
ConfirmStroke.Parent = ConfirmCard

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.9
ConfirmScale.Parent = ConfirmCard

local ConfirmIcon = Instance.new("ImageLabel")
ConfirmIcon.Size = UDim2.new(0, 26, 0, 26)
ConfirmIcon.AnchorPoint = Vector2.new(0.5, 0)
ConfirmIcon.Position = UDim2.new(0.5, 0, 0, 14)
ConfirmIcon.ZIndex = 52
ConfirmIcon.Parent = ConfirmCard
setLucideIcon(ConfirmIcon, "power", 48, Palette.DangerColor)

local ConfirmTitle = Instance.new("TextLabel")
ConfirmTitle.Size = UDim2.new(1, -24, 0, 22)
ConfirmTitle.Position = UDim2.new(0, 12, 0, 44)
ConfirmTitle.BackgroundTransparency = 1
ConfirmTitle.Font = FONT_MAIN
ConfirmTitle.Text = "Fechar Script?"
ConfirmTitle.TextColor3 = Palette.White
ConfirmTitle.TextSize = 17
ConfirmTitle.ZIndex = 52
ConfirmTitle.Parent = ConfirmCard

local ConfirmDesc = Instance.new("TextLabel")
ConfirmDesc.Size = UDim2.new(1, -24, 0, 18)
ConfirmDesc.Position = UDim2.new(0, 12, 0, 68)
ConfirmDesc.BackgroundTransparency = 1
ConfirmDesc.Font = FONT_MAIN
ConfirmDesc.Text = "Deseja encerrar o FTF Hub agora?"
ConfirmDesc.TextColor3 = Palette.Muted
ConfirmDesc.TextSize = 13
ConfirmDesc.ZIndex = 52
ConfirmDesc.Parent = ConfirmCard

local YesBtn = Instance.new("TextButton")
YesBtn.Size = UDim2.new(0.5, -18, 0, 34)
YesBtn.Position = UDim2.new(0, 12, 1, -46)
YesBtn.BackgroundColor3 = Palette.DangerColor
YesBtn.BorderSizePixel = 0
YesBtn.Font = FONT_MAIN
YesBtn.Text = "Sim"
YesBtn.TextColor3 = Palette.White
YesBtn.TextSize = 14
YesBtn.AutoButtonColor = false
YesBtn.ZIndex = 52
YesBtn.Parent = ConfirmCard
Instance.new("UICorner", YesBtn).CornerRadius = UDim.new(0, 8)

local NoBtn = Instance.new("TextButton")
NoBtn.Size = UDim2.new(0.5, -18, 0, 34)
NoBtn.Position = UDim2.new(0.5, 6, 1, -46)
NoBtn.BackgroundColor3 = Palette.Track
NoBtn.BorderSizePixel = 0
NoBtn.Font = FONT_MAIN
NoBtn.Text = "Não"
NoBtn.TextColor3 = Palette.White
NoBtn.TextSize = 14
NoBtn.AutoButtonColor = false
NoBtn.ZIndex = 52
NoBtn.Parent = ConfirmCard
Instance.new("UICorner", NoBtn).CornerRadius = UDim.new(0, 8)

local function makeDraggable(dragHandle, targetFrame, onClickWithoutDrag)
	local dragging, moved, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and onClickWithoutDrag then
						onClickWithoutDrag()
					end
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			RootWindow.Position = newPos
			MiniBtn.Position = newPos
		end
	end)
end

makeDraggable(Header, RootWindow)
makeDraggable(MiniBtn, MiniBtn, function()
	RootWindow.Position = MiniBtn.Position
	MiniBtn.Visible = false
	RootWindow.Visible = true
	MainScale.Scale = 0.85
	tw(MainScale, 0.24, {Scale = 1}, Enum.EasingStyle.Back)
end)

MinBtn.Activated:Connect(function()
	MiniBtn.Position = RootWindow.Position
	tw(MainScale, 0.16, {Scale = 0.85})
	task.delay(0.14, function()
		RootWindow.Visible = false
		MiniBtn.Visible = true
	end)
end)

local cleanup = function()
	alive = false
	State.IsFlinging = false
	State.IsAutoHiding = false
	SetCrouchState(false)
	applyNoFogState(false)
	Lighting.Brightness = DefaultLighting.Brightness
	Lighting.ClockTime = DefaultLighting.ClockTime
	Lighting.FogStart = DefaultLighting.FogStart
	Lighting.FogEnd = DefaultLighting.FogEnd
	Lighting.GlobalShadows = DefaultLighting.GlobalShadows
	Lighting.Ambient = DefaultLighting.Ambient
	restoreLocalCamera()
	restoreCharacterCollision()
	local char = LocalPlayer.Character
	SetCharacterStealthVisual(char, false)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.AutoRotate = true
		hum.CameraOffset = Vector3.zero
	end
	if not State.ThirdPerson and not State.ShiftLock then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
	pcall(function() noclipConn:Disconnect() end)
	pcall(function() jumpConn:Disconnect() end)
	pcall(function() mainLoopConn:Disconnect() end)
	pcall(function() idleConn:Disconnect() end)
	if ScreenGui then
		pcall(function() ScreenGui:Destroy() end)
	end
	if introGui then
		pcall(function() introGui:Destroy() end)
		introGui = nil
	end
	if env.FTFHubCleanup == cleanup then
		env.FTFHubCleanup = nil
	end
end
env.FTFHubCleanup = cleanup

CloseBtn.Activated:Connect(function()
	ConfirmOverlay.Visible = true
	ConfirmScale.Scale = 0.88
	tw(ConfirmScale, 0.22, {Scale = 1}, Enum.EasingStyle.Back)
end)

NoBtn.Activated:Connect(function()
	tw(ConfirmScale, 0.14, {Scale = 0.88})
	task.delay(0.14, function()
		ConfirmOverlay.Visible = false
	end)
end)

YesBtn.Activated:Connect(function()
	cleanup()
end)

task.spawn(function()
	local ok = pcall(playIntro, function()
		if alive and RootWindow then
			RootWindow.Visible = true
			tw(MainScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
			Notify("FTF Hub", "Pronto para jogar!", 3, "shield-check", Palette.OnColor)
		end
	end)
	if not ok then
		if introGui then
			pcall(function() introGui:Destroy() end)
			introGui = nil
		end
		if alive and RootWindow then
			RootWindow.Visible = true
			tw(MainScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
		end
	end
end)
