local function __boot()
print("BOOT-OK")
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
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")

local unpackFn = table.unpack or unpack
local function mark(n)
	print("[M] " .. tostring(n))
end
mark(1)

local FTF_UNIVERSE_ID = 9271746647
local FTF_KNOWN_PLACES = { [893973440] = true, [123974602339071] = true }

local function isFTFGame()
	if game.GameId == FTF_UNIVERSE_ID then return true end
	if FTF_KNOWN_PLACES[game.PlaceId] then return true end
	if ReplicatedStorage:FindFirstChild("ItemDatabase") then return true end
	if ReplicatedStorage:FindFirstChild("RemoteEvent") then return true end
	if workspace:FindFirstChild("Lobby") then return true end
	return false
end

if not isFTFGame() then
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Cullinans FTF",
			Text = "Place não reconhecido (" .. tostring(game.PlaceId) .. "). Rodando mesmo assim.",
			Duration = 4,
		})
	end)
end

local LocalPlayer = Players.LocalPlayer

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.FTFHubCleanup) == "function" then
	pcall(env.FTFHubCleanup)
end

local IMAGES_BASE = "https://raw.githubusercontent.com/yoaredev/updflt/main/"
local YT_LOGO_FILE = "file_00000000b770820eb7a5ef6b9b578103.png"
local UI_LOGO_FILE = "file_00000000836c920ea6185ce71467187a.png"

local FONT_MAIN = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium

local Themes = {
	Obsidian = {
		Name = "Obsidian",
		Bg = Color3.fromRGB(10, 10, 12),
		Surface = Color3.fromRGB(17, 17, 21),
		SurfaceAlt = Color3.fromRGB(25, 25, 31),
		Track = Color3.fromRGB(34, 34, 42),
		Locked = Color3.fromRGB(22, 22, 27),
		Text = Color3.fromRGB(248, 249, 252),
		Muted = Color3.fromRGB(145, 150, 165),
		Accent = Color3.fromRGB(45, 140, 255),
		AccentGlow = Color3.fromRGB(95, 175, 255),
		Border = Color3.fromRGB(42, 44, 54),
		OnColor = Color3.fromRGB(38, 198, 108),
		DangerColor = Color3.fromRGB(235, 72, 72),
		WarnColor = Color3.fromRGB(250, 200, 25),
		CyanColor = Color3.fromRGB(64, 196, 255),
	},
	Crimson = {
		Name = "Crimson",
		Bg = Color3.fromRGB(14, 9, 11),
		Surface = Color3.fromRGB(22, 14, 17),
		SurfaceAlt = Color3.fromRGB(33, 20, 24),
		Track = Color3.fromRGB(44, 27, 32),
		Locked = Color3.fromRGB(27, 17, 20),
		Text = Color3.fromRGB(252, 245, 247),
		Muted = Color3.fromRGB(170, 142, 148),
		Accent = Color3.fromRGB(235, 58, 82),
		AccentGlow = Color3.fromRGB(255, 105, 125),
		Border = Color3.fromRGB(62, 34, 40),
		OnColor = Color3.fromRGB(42, 202, 115),
		DangerColor = Color3.fromRGB(245, 78, 78),
		WarnColor = Color3.fromRGB(250, 200, 25),
		CyanColor = Color3.fromRGB(64, 196, 255),
	},
	Emerald = {
		Name = "Emerald",
		Bg = Color3.fromRGB(9, 14, 12),
		Surface = Color3.fromRGB(14, 22, 19),
		SurfaceAlt = Color3.fromRGB(20, 32, 27),
		Track = Color3.fromRGB(28, 44, 37),
		Locked = Color3.fromRGB(17, 26, 22),
		Text = Color3.fromRGB(244, 252, 248),
		Muted = Color3.fromRGB(140, 168, 155),
		Accent = Color3.fromRGB(34, 197, 118),
		AccentGlow = Color3.fromRGB(82, 232, 158),
		Border = Color3.fromRGB(34, 58, 47),
		OnColor = Color3.fromRGB(34, 197, 118),
		DangerColor = Color3.fromRGB(235, 72, 72),
		WarnColor = Color3.fromRGB(250, 200, 25),
		CyanColor = Color3.fromRGB(64, 196, 255),
	},
	Amethyst = {
		Name = "Amethyst",
		Bg = Color3.fromRGB(12, 10, 16),
		Surface = Color3.fromRGB(19, 16, 26),
		SurfaceAlt = Color3.fromRGB(28, 24, 38),
		Track = Color3.fromRGB(38, 32, 52),
		Locked = Color3.fromRGB(24, 20, 32),
		Text = Color3.fromRGB(248, 245, 255),
		Muted = Color3.fromRGB(156, 146, 178),
		Accent = Color3.fromRGB(152, 85, 255),
		AccentGlow = Color3.fromRGB(188, 140, 255),
		Border = Color3.fromRGB(50, 42, 68),
		OnColor = Color3.fromRGB(42, 202, 115),
		DangerColor = Color3.fromRGB(235, 72, 72),
		WarnColor = Color3.fromRGB(250, 200, 25),
		CyanColor = Color3.fromRGB(64, 196, 255),
	},
	Arctic = {
		Name = "Arctic",
		Bg = Color3.fromRGB(242, 244, 248),
		Surface = Color3.fromRGB(255, 255, 255),
		SurfaceAlt = Color3.fromRGB(232, 236, 243),
		Track = Color3.fromRGB(214, 220, 230),
		Locked = Color3.fromRGB(226, 230, 238),
		Text = Color3.fromRGB(18, 20, 26),
		Muted = Color3.fromRGB(102, 110, 126),
		Accent = Color3.fromRGB(24, 118, 242),
		AccentGlow = Color3.fromRGB(70, 152, 255),
		Border = Color3.fromRGB(205, 212, 224),
		OnColor = Color3.fromRGB(28, 178, 96),
		DangerColor = Color3.fromRGB(224, 56, 56),
		WarnColor = Color3.fromRGB(230, 175, 10),
		CyanColor = Color3.fromRGB(20, 165, 230),
	},
}

local ThemeOrder = { "Obsidian", "Crimson", "Emerald", "Amethyst", "Arctic" }
local Palette = {}
for k, v in pairs(Themes.Obsidian) do
	Palette[k] = v
end
mark(2)

local function safeParent(gui)
	local candidates = {}

	local okHui, hui = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if okHui and hui then
		table.insert(candidates, hui)
	end

	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		table.insert(candidates, core)
	end

	local okPg, pg = pcall(function()
		return LocalPlayer:WaitForChild("PlayerGui", 5)
	end)
	if okPg and pg then
		table.insert(candidates, pg)
	end

	for _, p in ipairs(candidates) do
		local ok = pcall(function()
			gui.Parent = p
		end)
		if ok and gui.Parent then
			return p
		end
	end

	pcall(function()
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end)
	return gui.Parent
end

local function getSafeGuiParent()
	local okHui, hui = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if okHui and hui then
		return hui
	end
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		return core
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
	imgLabel.ImageColor3 = customColor or Palette.Text
	imgLabel:SetAttribute("IconName", iconName)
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
mark(3)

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

local ytLogoAsset, ytLogoBytes
local uiLogoAsset, uiLogoBytes
local assetsReady = false

task.spawn(function()
	local done = 0
	task.spawn(function()
		ytLogoAsset, ytLogoBytes = loadRemoteFile(YT_LOGO_FILE, "ftf_yt_logo.png")
		done += 1
	end)
	task.spawn(function()
		uiLogoAsset, uiLogoBytes = loadRemoteFile(UI_LOGO_FILE, "ftf_ui_logo_v2.png")
		done += 1
	end)
	local t0 = tick()
	while done < 2 and tick() - t0 < 10 do
		task.wait(0.05)
	end
	assetsReady = true
end)
mark(4)

local introGui

local function playIntro(onFinished)
	local parent = getSafeGuiParent()
	local old = parent and parent:FindFirstChild("CullinansFTFIntro")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CullinansFTFIntro"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	safeParent(gui)
	introGui = gui

	local skipped = false

	local bg = Instance.new("Frame")
	bg.Name = "BlackBackdrop"
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.Position = UDim2.new(0, 0, 0, 0)
	bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.ZIndex = 1
	bg.Parent = gui

	local skipBtn = Instance.new("TextButton")
	skipBtn.AnchorPoint = Vector2.new(1, 1)
	skipBtn.Position = UDim2.new(1, -22, 1, -20)
	skipBtn.Size = UDim2.new(0, 72, 0, 30)
	skipBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
	skipBtn.BackgroundTransparency = 1
	skipBtn.BorderSizePixel = 0
	skipBtn.Font = FONT_MAIN
	skipBtn.Text = "SKIP"
	skipBtn.TextSize = 12
	skipBtn.TextColor3 = Color3.fromRGB(240, 242, 248)
	skipBtn.TextTransparency = 1
	skipBtn.AutoButtonColor = false
	skipBtn.ZIndex = 10
	skipBtn.Parent = bg
	Instance.new("UICorner", skipBtn).CornerRadius = UDim.new(0, 5)

	local skipStroke = Instance.new("UIStroke")
	skipStroke.Color = Color3.fromRGB(52, 56, 68)
	skipStroke.Thickness = 1
	skipStroke.Transparency = 1
	skipStroke.Parent = skipBtn

	skipBtn.Activated:Connect(function()
		skipped = true
	end)

	local function holdFor(t)
		local t0 = tick()
		while not skipped and tick() - t0 < t do
			task.wait(0.02)
		end
	end

	tw(bg, 0.35, { BackgroundTransparency = 0 })
	tw(skipBtn, 0.35, { BackgroundTransparency = 0.2, TextTransparency = 0 })
	tw(skipStroke, 0.35, { Transparency = 0.35 })
	holdFor(0.36)

	local tWait = tick()
	while not assetsReady and tick() - tWait < 8 and not skipped do
		task.wait(0.05)
	end

	local ytRatio, uiRatio = 1, 1
	if ytLogoBytes then
		local w, h = pngSize(ytLogoBytes)
		if w and h and h > 0 then ytRatio = w / h end
	end
	if uiLogoBytes then
		local w, h = pngSize(uiLogoBytes)
		if w and h and h > 0 then uiRatio = w / h end
	end

	local function buildSlide(asset, ratio, captionText)
		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.new(0.5, 0, 0.48, 0)
		holder.Size = UDim2.new(0, 176, 0, 176)
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.ZIndex = 3
		holder.Parent = bg

		local scale = Instance.new("UIScale")
		scale.Scale = 0.82
		scale.Parent = holder

		local img = Instance.new("ImageLabel")
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.new(0.5, 0, 0.5, 0)
		img.Size = UDim2.new(1, 0, 1, 0)
		img.BackgroundTransparency = 1
		img.Image = asset or ""
		img.ImageTransparency = 1
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 4
		img.Parent = holder

		local ar = Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = ratio
		ar.AspectType = Enum.AspectType.FitWithinMaxSize
		ar.Parent = img

		local caption = Instance.new("TextLabel")
		caption.AnchorPoint = Vector2.new(0.5, 0)
		caption.Position = UDim2.new(0.5, 0, 1, 14)
		caption.Size = UDim2.new(0, 260, 0, 22)
		caption.BackgroundTransparency = 1
		caption.Font = FONT_MAIN
		caption.Text = captionText or ""
		caption.TextSize = 14
		caption.TextColor3 = Color3.fromRGB(235, 238, 245)
		caption.TextTransparency = 1
		caption.ZIndex = 4
		caption.Parent = holder

		return holder, scale, img, caption
	end

	local slides = {}
	if ytLogoAsset then
		table.insert(slides, { asset = ytLogoAsset, ratio = ytRatio, caption = "@cullinansscripts" })
	end
	if uiLogoAsset then
		table.insert(slides, { asset = uiLogoAsset, ratio = uiRatio, caption = "CULLINANS FTF" })
	end
	if #slides == 0 then
		table.insert(slides, { asset = "", ratio = 1, caption = "CULLINANS FTF" })
	end

	for _, slide in ipairs(slides) do
		if skipped then break end
		local holder, scale, img, caption = buildSlide(slide.asset, slide.ratio, slide.caption)

		tw(img, 0.42, { ImageTransparency = 0 })
		tw(caption, 0.42, { TextTransparency = 0 })
		tw(scale, 0.52, { Scale = 1 }, Enum.EasingStyle.Quint)

		holdFor(1.35)
		if skipped then
			holder:Destroy()
			break
		end

		tw(img, 0.34, { ImageTransparency = 1 })
		tw(caption, 0.34, { TextTransparency = 1 })
		tw(scale, 0.34, { Scale = 1.08 }, Enum.EasingStyle.Quad)
		holdFor(0.36)
		holder:Destroy()
	end

	if onFinished then
		onFinished()
	end

	tw(skipBtn, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 })
	tw(skipStroke, 0.3, { Transparency = 1 })
	tw(bg, 0.45, { BackgroundTransparency = 1 })
	task.wait(0.47)

	gui:Destroy()
	if introGui == gui then introGui = nil end
end
mark(5)

local alive = true
local parentGui = getSafeGuiParent()
local oldMain = parentGui and parentGui:FindFirstChild("CullinansFTF_UI")
if oldMain then oldMain:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CullinansFTF_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(ScreenGui)

local NotifHolder = Instance.new("Frame")
NotifHolder.Size = UDim2.new(0, 274, 1, -24)
NotifHolder.Position = UDim2.new(1, -286, 0, 12)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 80
NotifHolder.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 7)
NotifLayout.Parent = NotifHolder

local function Notify(title, message, duration, iconName, barColor)
	if not alive then return end
	duration = duration or 2.8
	iconName = iconName or "bell"
	barColor = barColor or Palette.Accent

	local Toast = Instance.new("Frame")
	Toast.Size = UDim2.new(0, 270, 0, 54)
	Toast.BackgroundColor3 = Palette.Surface
	Toast.BackgroundTransparency = 0.02
	Toast.BorderSizePixel = 0
	Toast.ClipsDescendants = true
	Toast.ZIndex = 81
	Toast.Parent = NotifHolder
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 5)

	local ToastStroke = Instance.new("UIStroke")
	ToastStroke.Color = Palette.Border
	ToastStroke.Thickness = 1
	ToastStroke.Parent = Toast

	local SideStripe = Instance.new("Frame")
	SideStripe.Size = UDim2.new(0, 3, 1, 0)
	SideStripe.Position = UDim2.new(0, 0, 0, 0)
	SideStripe.BackgroundColor3 = barColor
	SideStripe.BorderSizePixel = 0
	SideStripe.ZIndex = 83
	SideStripe.Parent = Toast

	local IconBox = Instance.new("Frame")
	IconBox.Size = UDim2.new(0, 30, 0, 30)
	IconBox.Position = UDim2.new(0, 12, 0.5, -15)
	IconBox.BackgroundColor3 = Palette.SurfaceAlt
	IconBox.BorderSizePixel = 0
	IconBox.ZIndex = 82
	IconBox.Parent = Toast
	Instance.new("UICorner", IconBox).CornerRadius = UDim.new(0, 4)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 16, 0, 16)
	Ic.Position = UDim2.new(0.5, -8, 0.5, -8)
	Ic.ZIndex = 83
	Ic.Parent = IconBox
	setLucideIcon(Ic, iconName, 48, barColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -54, 0, 18)
	TitleLbl.Position = UDim2.new(0, 50, 0, 7)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.ZIndex = 82
	TitleLbl.Parent = Toast

	local MsgLbl = Instance.new("TextLabel")
	MsgLbl.Size = UDim2.new(1, -54, 0, 16)
	MsgLbl.Position = UDim2.new(0, 50, 0, 27)
	MsgLbl.BackgroundTransparency = 1
	MsgLbl.Font = FONT_BODY
	MsgLbl.Text = message
	MsgLbl.TextColor3 = Palette.Muted
	MsgLbl.TextSize = 11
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
	tScale.Scale = 0.9
	tScale.Parent = Toast
	tw(tScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)

	TweenService:Create(Progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration, function()
		if Toast and Toast.Parent then
			local out = TweenService:Create(Toast, TweenInfo.new(0.2), {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 270, 0, 0)
			})
			out:Play()
			out.Completed:Wait()
			Toast:Destroy()
		end
	end)
end
mark(6)

local CONFIG_FOLDER = "CullinansFTF"
local CONFIG_PATH = CONFIG_FOLDER .. "/config.json"

local State = {
	ThemeName = "Obsidian",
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
	BeastUnlockCrawl = false,
	BeastIsCrawling = false,
	SpectateBeast = false,
	ESPPlayers = false,
	ESPComputers = false,
	ESPPodsExits = false,
	ESPLockers = false,
	Fullbright = false,
	NoFog = false,
	FPSBoost = false,
	ThirdPerson = false,
	ShiftLock = false,
	ShiftLockBtnVisible = false,
	AntiSpectator = false,
	AutoLeak = false,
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
	CustomBackpack = true,
	IsSaving = false,
	IsFlinging = false,
	SelectedFlingPlayer = nil,
	SelectedHammer = nil,
	SelectedGem = nil,
}

local SavedKeys = {
	"ThemeName",
	"AntiPCError", "InstaSaveTP", "FastInteract", "BeastAlert",
	"AutoBoostOn", "AutoBoostSpeed", "AutoHit", "AutoRope", "AutoFreeze", "BeastUnlockCrawl",
	"ESPPlayers", "ESPComputers", "ESPPodsExits", "ESPLockers",
	"Fullbright", "NoFog", "FPSBoost", "ThirdPerson", "ShiftLock", "ShiftLockBtnVisible",
	"AntiSpectator", "AutoLeak", "AntiSeeker",
	"WalkSpeedOn", "WalkSpeedValue", "JumpPowerOn", "JumpPowerValue",
	"Noclip", "InfiniteJump", "Wallhop", "NoCrouchSlow", "NoHitEffects", "CustomBackpack",
	"SelectedHammer", "SelectedGem",
}

local saveQueued = false
local function SaveConfig()
	if type(writefile) ~= "function" then return end
	if saveQueued then return end
	saveQueued = true
	task.delay(0.5, function()
		saveQueued = false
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

if Themes[State.ThemeName] then
	for k, v in pairs(Themes[State.ThemeName]) do
		Palette[k] = v
	end
else
	State.ThemeName = "Obsidian"
end
mark(7)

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

local ThemeBinders = {}
local function bindTheme(fn)
	table.insert(ThemeBinders, fn)
	pcall(fn)
end

local function ApplyTheme(themeName)
	local chosen = Themes[themeName]
	if not chosen then return end
	State.ThemeName = themeName
	for k, v in pairs(chosen) do
		Palette[k] = v
	end
	for _, fn in ipairs(ThemeBinders) do
		pcall(fn)
	end
	SaveConfig()
end

local function GetRemote()
	return ReplicatedStorage:FindFirstChild("RemoteEvent")
end

local activeMapCache = nil
local activeMapCacheAt = 0

local function FindActiveMap()
	if activeMapCache and activeMapCache.Parent and (tick() - activeMapCacheAt) < 0.5 then
		return activeMapCache
	end
	activeMapCacheAt = tick()

	local currentMapObj = ReplicatedStorage:FindFirstChild("CurrentMap")
	if currentMapObj and currentMapObj:IsA("ObjectValue") and currentMapObj.Value then
		activeMapCache = currentMapObj.Value
		return activeMapCache
	end

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("Model") and obj.Name ~= "Lobby" then
			if obj:FindFirstChild("ComputerTable", true) or obj:FindFirstChild("FreezePod", true) then
				activeMapCache = obj
				return obj
			end
		end
	end

	activeMapCache = nil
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

local jointPairCache = nil
local jointPairCacheAt = 0

local function getJointPairs()
	if jointPairCache and (tick() - jointPairCacheAt) < 0.5 then
		return jointPairCache
	end
	jointPairCacheAt = tick()
	local list = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Constraint") or obj:IsA("Weld") then
			local p0 = obj:IsA("Constraint") and obj.Attachment0 and obj.Attachment0.Parent or obj.Part0
			local p1 = obj:IsA("Constraint") and obj.Attachment1 and obj.Attachment1.Parent or obj.Part1
			if p0 and p1 then
				table.insert(list, { p0, p1 })
			end
		end
	end
	jointPairCache = list
	return list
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
		for _, pair in ipairs(getJointPairs()) do
			local p0, p1 = pair[1], pair[2]
			if p0 and p1 and p0.Parent and p1.Parent then
				if (p0:IsDescendantOf(myChar) and p1:IsDescendantOf(char)) or (p1:IsDescendantOf(myChar) and p0:IsDescendantOf(char)) then
					return true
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
		local p = targetObj.PrimaryPart or targetObj:FindFirstChild("HumanoidRootPart") or targetObj:FindFirstChildWhichIsA("BasePart")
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
mark(8)

local function getOriginalMeta(name)
	if type(getrawmetatable) ~= "function" then return nil end
	local ok, mt = pcall(getrawmetatable, game)
	if not ok or type(mt) ~= "table" then return nil end
	local okRaw, fn = pcall(function()
		return rawget(mt, name)
	end)
	if okRaw and type(fn) == "function" then
		return fn
	end
	return nil
end

local function installHook(name, handler)
	if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" then
		return nil
	end
	local original = getOriginalMeta(name)
	local closure = newcclosure(handler)
	local ok, ret = pcall(hookmetamethod, game, name, closure)
	if not ok then return nil end
	local base
	if type(ret) == "function" and ret ~= closure then
		base = ret
	elseif type(original) == "function" and original ~= closure then
		base = original
	end
	if type(base) ~= "function" then return nil end
	return base
end

local oldNamecall
oldNamecall = installHook("__namecall", function(self, ...)
	local base = oldNamecall
	local method = "?"
	if type(getnamecallmethod) == "function" then
		local okM, m = pcall(getnamecallmethod)
		if okM and type(m) == "string" then method = m end
	end
	local args = { ... }

	if method == "FireServer" and tostring(self) == "RemoteEvent" then
		if State.AntiPCError and args[1] == "SetPlayerMinigameResult" and args[2] == false then
			args[2] = true
			if type(base) == "function" then
				return base(self, unpackFn(args))
			end
			return nil
		end
		if State.BeastUnlockCrawl and State.BeastIsCrawling then
			if args[1] == "Input" and args[2] == "Crouch" and args[3] == false then
				return nil
			end
		end
		if State.AntiSpectator then
			local rName = tostring(self):lower()
			if rName:find("spectat") or (type(args[1]) == "string" and args[1]:lower():find("spectat")) then
				return nil
			end
		end
	end

	if type(base) == "function" then
		return base(self, ...)
	end
	return nil
end)

local oldNewIndex
oldNewIndex = installHook("__newindex", function(self, idx, val)
	local base = oldNewIndex
	local isOurs = false
	if type(checkcaller) == "function" then
		local okC, res = pcall(checkcaller)
		if okC then isOurs = res == true end
	end

	if not isOurs then
		local okIsA, isHum = pcall(function()
			return self:IsA("Humanoid")
		end)
		if okIsA and isHum and self.Parent == LocalPlayer.Character then
			if State.BeastUnlockCrawl and State.BeastIsCrawling and IsPlayerBeast(LocalPlayer) then
				if idx == "HipHeight" and type(val) == "number" and val > -0.5 then
					val = -1.35
				elseif idx == "WalkSpeed" and type(val) == "number" and val < 12 then
					val = 14
				end
			elseif State.NoCrouchSlow and idx == "WalkSpeed" then
				local minSpd = State.AutoBoostOn and State.AutoBoostSpeed or (State.WalkSpeedOn and State.WalkSpeedValue or 16)
				if type(val) == "number" and val < minSpd then
					val = minSpd
				end
			elseif State.NoHitEffects and not State.ShiftLock and idx == "CameraOffset" then
				val = Vector3.zero
			end
		elseif State.NoHitEffects and idx == "FieldOfView" then
			local cam = workspace.CurrentCamera
			if self == cam and type(val) == "number" and val ~= 70 then
				val = 70
			end
		end
	end

	if type(base) == "function" then
		return base(self, idx, val)
	end
	return nil
end)
mark(9)

local function GetBeastHammer()
	local char = LocalPlayer.Character
	if not char then return nil end
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tool = char:FindFirstChild("Hammer") or (backpack and backpack:FindFirstChild("Hammer"))
	if tool and backpack and tool.Parent == backpack then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function() hum:EquipTool(tool) end)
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

local stealthStore = {}
local function SetCharacterStealthVisual(char, hidden)
	if hidden then
		if not char then return end
		table.clear(stealthStore)
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
				stealthStore[obj] = obj.LocalTransparencyModifier
				obj.LocalTransparencyModifier = 1
			elseif obj:IsA("Decal") then
				stealthStore[obj] = obj.Transparency
				obj.Transparency = 1
			end
		end
	else
		for obj, orig in pairs(stealthStore) do
			if obj and obj.Parent then
				if obj:IsA("BasePart") then
					obj.LocalTransparencyModifier = orig
				elseif obj:IsA("Decal") then
					obj.Transparency = orig
				end
			end
		end
		table.clear(stealthStore)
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
					Notify("Server Hop", "Trocando de servidor...", 2.5, "shuffle", Palette.Accent)
					TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
					return
				end
			end
		end
		Notify("Server Hop", "Nenhum servidor disponível agora.", 2.4, "alert-circle", Palette.DangerColor)
	end)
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

	local bodyAng = Instance.new("BodyAngularVelocity")
	bodyAng.Name = "CullinansFlingSpin"
	bodyAng.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bodyAng.P = math.huge
	bodyAng.AngularVelocity = Vector3.new(0, 99999, 0)
	bodyAng.Parent = myRoot

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.Name = "CullinansFlingVel"
	bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bodyVel.P = math.huge
	bodyVel.Velocity = Vector3.new(0, 0, 0)
	bodyVel.Parent = myRoot

	local startTime = tick()
	local angle = 0
	local flingConn
	flingConn = RunService.Heartbeat:Connect(function(dt)
		if not alive or not State.IsFlinging then
			if flingConn then flingConn:Disconnect() end
			return
		end

		if tick() - startTime >= 2.2 or not targetRoot or not targetRoot.Parent or not myRoot or not myRoot.Parent then
			if flingConn then flingConn:Disconnect() end
			return
		end

		for _, part in ipairs(myChar:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end

		angle += dt * 120
		local predicted = targetRoot.Position + (targetRoot.AssemblyLinearVelocity * 0.14)
		local jitter = Vector3.new(math.cos(angle) * 1.4, math.sin(angle * 1.7) * 0.8, math.sin(angle) * 1.4)
		myRoot.CFrame = CFrame.new(predicted + jitter) * CFrame.Angles(angle, angle * 1.5, angle * 0.8)
		myRoot.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
		myRoot.AssemblyLinearVelocity = Vector3.new(0, 5000, 0)
		bodyVel.Velocity = Vector3.new(math.cos(angle) * 4500, 5500, math.sin(angle) * 4500)
	end)

	task.wait(2.25)
	if flingConn then flingConn:Disconnect() end

	pcall(function() bodyAng:Destroy() end)
	pcall(function() bodyVel:Destroy() end)

	if myRoot and myRoot.Parent then
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
		myRoot.CFrame = savedCFrame
	end
	if myHum and myHum.Parent then
		myHum.PlatformStand = prevPlatformStand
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
mark(10)

task.spawn(function()
	while alive and task.wait(0.3) do
		pcall(function()
			if State.InstaSaveTP and not State.IsSaving and not State.IsFlinging and IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) then
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if myRoot and not IsPlayerCaptured(LocalPlayer) then
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and IsPlayerCaptured(plr) then
							local podPart = FindPodForPlayer(plr)
							if podPart then
								State.IsSaving = true
								Notify("Smart Auto Save (4s)", "Avaliando rota para salvar " .. plr.Name .. " em 4s...", 3.5, "footprints", Palette.Accent)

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

									if myRoot and myRoot.Parent and myHum and myHum.Parent and IsPlayerInMatch(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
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
		end)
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

local function FindNearestLocker(originPos)
	local activeMap = FindActiveMap() or workspace
	local bestPart = nil
	local bestDist = math.huge
	local bestInsidePos = nil
	local bestTrigger = nil

	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj:IsA("Model") then
			local n = obj.Name:lower()
			if n:find("locker") or n:find("closet") or n:find("wardrobe") or n:find("cabinet") or n:find("hiding") then
				local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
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
	end

	return bestPart, bestInsidePos, bestTrigger
end

local isHidingFromSeeker = false
task.spawn(function()
	while alive and task.wait(0.22) do
		pcall(function()
			if State.AntiSeeker and not isHidingFromSeeker and not State.IsSaving and not State.IsFlinging then
				if IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) and not IsPlayerCaptured(LocalPlayer) then
					local beast = GetBeast()
					if beast and IsBeastSeekerActive(beast) then
						local myChar = LocalPlayer.Character
						local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
						if myRoot then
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
		end)
	end
end)

local autoLeakCrouching = false
local lastJukeTime = 0
local jukeSide = 1

local function SetCrouchState(wantCrouch)
	if autoLeakCrouching == wantCrouch then return end
	local remote = GetRemote()
	if remote then
		pcall(function()
			remote:FireServer("Input", "Crouch", wantCrouch)
		end)
	end
	autoLeakCrouching = wantCrouch
end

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
		pcall(function()
			if State.AutoLeak and not State.IsSaving and not State.IsFlinging and not isHidingFromSeeker then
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
							if autoLeakCrouching then
								SetCrouchState(false)
							end
						end
					end
				else
					if autoLeakCrouching then
						SetCrouchState(false)
					end
				end
			else
				if autoLeakCrouching then
					SetCrouchState(false)
				end
			end
		end)
	end
end)

task.spawn(function()
	local baseC0 = nil
	local baseJoint = nil
	local spinPhase = 0
	while alive and task.wait(0.08) do
		pcall(function()
			if State.AntiSpectator and not State.IsSaving and not State.IsFlinging and not isHidingFromSeeker then
				local myChar = LocalPlayer.Character
				local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if myRoot then
					local rootJoint = myRoot:FindFirstChild("RootJoint") or (myChar:FindFirstChild("LowerTorso") and myChar.LowerTorso:FindFirstChild("Root"))
					if rootJoint and rootJoint:IsA("Motor6D") then
						if baseJoint ~= rootJoint then
							baseJoint = rootJoint
							baseC0 = rootJoint.C0
						end
						spinPhase += 1
						local jitterAngle = (spinPhase % 2 == 0) and math.rad(179) or math.rad(-179)
						rootJoint.C0 = baseC0 * CFrame.Angles(0, 0, jitterAngle)
					end
				end
			elseif baseJoint and baseJoint.Parent and baseC0 then
				baseJoint.C0 = baseC0
				baseJoint = nil
				baseC0 = nil
			end
		end)
	end
end)

local CrawlHudGui = Instance.new("ScreenGui")
CrawlHudGui.Name = "CullinansBeastCrawlHUD"
CrawlHudGui.ResetOnSpawn = false
CrawlHudGui.Enabled = false
CrawlHudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(CrawlHudGui)

local BeastCrawlBtn = Instance.new("TextButton")
BeastCrawlBtn.Name = "BeastCrawlBtn"
BeastCrawlBtn.Size = UDim2.new(0, 58, 0, 58)
BeastCrawlBtn.Position = UDim2.new(1, -158, 1, -82)
BeastCrawlBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
BeastCrawlBtn.BackgroundTransparency = 0.25
BeastCrawlBtn.BorderSizePixel = 0
BeastCrawlBtn.Text = "C"
BeastCrawlBtn.Font = FONT_MAIN
BeastCrawlBtn.TextSize = 23
BeastCrawlBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
BeastCrawlBtn.AutoButtonColor = false
BeastCrawlBtn.Parent = CrawlHudGui
Instance.new("UICorner", BeastCrawlBtn).CornerRadius = UDim.new(1, 0)

local BeastCrawlStroke = Instance.new("UIStroke")
BeastCrawlStroke.Color = Color3.fromRGB(255, 255, 255)
BeastCrawlStroke.Transparency = 0.38
BeastCrawlStroke.Thickness = 2
BeastCrawlStroke.Parent = BeastCrawlBtn

local BeastCrawlAnimTrack = nil
local savedHipHeight = nil

local function SetBeastCrawlState(wantCrawl)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	State.BeastIsCrawling = wantCrawl

	if wantCrawl then
		BeastCrawlBtn.BackgroundColor3 = Palette.Accent
		BeastCrawlBtn.BackgroundTransparency = 0.1
		BeastCrawlStroke.Color = Palette.AccentGlow
		BeastCrawlStroke.Transparency = 0.05
		if hum then
			if savedHipHeight == nil then
				savedHipHeight = hum.HipHeight
			end
			hum.HipHeight = -1.35
			local animObj = ReplicatedStorage:FindFirstChild("CrawlAnimation", true) or char:FindFirstChild("Crawl", true)
			if animObj and animObj:IsA("Animation") then
				BeastCrawlAnimTrack = hum:LoadAnimation(animObj)
				BeastCrawlAnimTrack.Priority = Enum.AnimationPriority.Action4
				BeastCrawlAnimTrack:Play()
			end
		end
	else
		BeastCrawlBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
		BeastCrawlBtn.BackgroundTransparency = 0.25
		BeastCrawlStroke.Color = Color3.fromRGB(255, 255, 255)
		BeastCrawlStroke.Transparency = 0.38
		if hum then
			hum.HipHeight = savedHipHeight or 0
		end
		savedHipHeight = nil
		if BeastCrawlAnimTrack then
			pcall(function() BeastCrawlAnimTrack:Stop() end)
			BeastCrawlAnimTrack = nil
		end
	end
end

BeastCrawlBtn.Activated:Connect(function()
	if not alive or not State.BeastUnlockCrawl then return end
	SetBeastCrawlState(not State.BeastIsCrawling)
end)

task.spawn(function()
	while alive and task.wait(0.14) do
		pcall(function()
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
		end)
	end
end)

local lastBeastWarn = 0
task.spawn(function()
	while alive and task.wait(0.5) do
		pcall(function()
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
		end)
	end
end)

task.spawn(function()
	while alive and task.wait(0.15) do
		pcall(function()
			if State.FastInteract and IsPlayerInMatch(LocalPlayer) then
				local remote = GetRemote()
				if remote then
					pcall(function()
						remote:FireServer("Input", "Action", true)
					end)
				end
			end
		end)
	end
end)
mark(11)

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "FTF_ESP_Container"
ESPFolder.Parent = ScreenGui

local ESPCache = {}

local function GetESPAnchorPart(adornee)
	if not adornee or not adornee.Parent then return nil end
	if adornee:IsA("BasePart") then return adornee end
	if adornee:IsA("Model") then
		local hrp = adornee:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then return hrp end
		local head = adornee:FindFirstChild("Head")
		if head and head:IsA("BasePart") then return head end
		local screen = adornee:FindFirstChild("Screen")
		if screen and screen:IsA("BasePart") then return screen end
		local podTrig = adornee:FindFirstChild("PodTrigger", true)
		if podTrig and podTrig:IsA("BasePart") then return podTrig end
		if adornee.PrimaryPart then return adornee.PrimaryPart end
		return adornee:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function DestroyESPEntry(adornee)
	local entry = ESPCache[adornee]
	if entry then
		if entry.hl then pcall(function() entry.hl:Destroy() end) end
		if entry.bb then pcall(function() entry.bb:Destroy() end) end
		ESPCache[adornee] = nil
	end
end

local function ClearESPByTag(tag)
	for adornee, entry in pairs(ESPCache) do
		if entry.tag == tag then
			DestroyESPEntry(adornee)
		end
	end
end

local function UpsertESP(adornee, tag, color, textLabelStr, useHighlight)
	if not adornee or not adornee.Parent then return end
	local part = GetESPAnchorPart(adornee)
	if not part then return end

	local entry = ESPCache[adornee]
	if not entry then
		entry = { tag = tag }
		ESPCache[adornee] = entry
	else
		entry.tag = tag
	end

	if useHighlight then
		if not entry.hl or not entry.hl.Parent then
			local hl = Instance.new("Highlight")
			hl.FillTransparency = 0.52
			hl.OutlineTransparency = 0.08
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl:SetAttribute("Tag", tag)
			hl.Parent = ESPFolder
			entry.hl = hl
		end
		entry.hl.Adornee = adornee
		entry.hl.FillColor = color
		entry.hl.OutlineColor = color
		entry.hl.Enabled = true
	elseif entry.hl then
		pcall(function() entry.hl:Destroy() end)
		entry.hl = nil
	end

	if textLabelStr then
		if not entry.bb or not entry.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.new(0, 160, 0, 26)
			bb.StudsOffset = Vector3.new(0, 2.4, 0)
			bb.AlwaysOnTop = true
			bb:SetAttribute("Tag", tag)
			bb.Parent = ESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Name = "ESPLabel"
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = FONT_MAIN
			lbl.TextStrokeTransparency = 0.25
			lbl.TextSize = 13
			lbl.Parent = bb

			entry.bb = bb
			entry.lbl = lbl
		end
		entry.bb.Adornee = part
		if entry.lbl then
			entry.lbl.Text = textLabelStr
			entry.lbl.TextColor3 = color
		end
	end
end

task.spawn(function()
	while alive and task.wait(0.35) do
		pcall(function()
			local activeMap = FindActiveMap()
			local activeTargets = {}
			local candidates = {}

			if State.ESPPlayers and activeMap then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and IsPlayerInMatch(plr) and plr.Character and plr.Character.Parent then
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
						activeTargets[plr.Character] = true
						table.insert(candidates, {
							adornee = plr.Character,
							tag = "Players",
							color = color,
							text = label .. " [" .. tostring(dist) .. "m]",
							priority = 1,
							dist = dist,
						})
					end
				end
			else
				ClearESPByTag("Players")
			end

			if State.ESPComputers and activeMap then
				for _, obj in ipairs(activeMap:GetDescendants()) do
					if obj.Name == "ComputerTable" and obj:IsA("Model") then
						local done = IsComputerDone(obj)
						local dist = GetDistFromLocal(obj)
						activeTargets[obj] = true
						table.insert(candidates, {
							adornee = obj,
							tag = "Computers",
							color = done and Palette.OnColor or Palette.Accent,
							text = (done and "PC Done" or "PC") .. " [" .. tostring(dist) .. "m]",
							priority = 2,
							dist = dist,
						})
					end
				end
			else
				ClearESPByTag("Computers")
			end

			if State.ESPPodsExits and activeMap then
				for _, obj in ipairs(activeMap:GetDescendants()) do
					if obj.Name == "FreezePod" and obj:IsA("Model") then
						local dist = GetDistFromLocal(obj)
						activeTargets[obj] = true
						table.insert(candidates, {
							adornee = obj,
							tag = "PodsExits",
							color = Palette.CyanColor,
							text = "Pod [" .. tostring(dist) .. "m]",
							priority = 3,
							dist = dist,
						})
					elseif obj.Name == "ExitDoor" and obj:IsA("Model") then
						local dist = GetDistFromLocal(obj)
						activeTargets[obj] = true
						table.insert(candidates, {
							adornee = obj,
							tag = "PodsExits",
							color = Palette.WarnColor,
							text = "Exit [" .. tostring(dist) .. "m]",
							priority = 2,
							dist = dist,
						})
					end
				end
			else
				ClearESPByTag("PodsExits")
			end

			if State.ESPLockers and activeMap then
				for _, locker in ipairs(CollectionService:GetTagged("LOCKER")) do
					if locker and locker.Parent then
						local dist = GetDistFromLocal(locker)
						activeTargets[locker] = true
						table.insert(candidates, {
							adornee = locker,
							tag = "Lockers",
							color = Color3.fromRGB(185, 130, 255),
							text = "Locker [" .. tostring(dist) .. "m]",
							priority = 4,
							dist = dist,
						})
					end
				end
			else
				ClearESPByTag("Lockers")
			end

			for adornee in pairs(ESPCache) do
				if not activeTargets[adornee] or not adornee or not adornee.Parent then
					DestroyESPEntry(adornee)
				end
			end

			table.sort(candidates, function(a, b)
				if a.priority ~= b.priority then
					return a.priority < b.priority
				end
				return a.dist < b.dist
			end)

			for idx, item in ipairs(candidates) do
				UpsertESP(item.adornee, item.tag, item.color, item.text, idx <= 34)
			end
		end)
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

local function restoreLocalCamera()
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if cam and hum then
		cam.CameraSubject = hum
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
	pcall(function()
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

		local beastActive = IsPlayerBeast(LocalPlayer)
		if State.BeastUnlockCrawl and beastActive and hum then
			CrawlHudGui.Enabled = true
			if State.BeastIsCrawling then
				hum.HipHeight = -1.35
				if hum.WalkSpeed < 12 then
					hum.WalkSpeed = 14
				end
			end
		else
			CrawlHudGui.Enabled = false
			if State.BeastIsCrawling then
				SetBeastCrawlState(false)
			end
		end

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
			elseif State.NoHitEffects and not State.ShiftLock and hum.CameraOffset ~= Vector3.zero then
				hum.CameraOffset = Vector3.zero
			end

			if not State.BeastIsCrawling then
				if State.AutoBoostOn then
					local shouldBoost = false
					if IsPlayerInMatch(LocalPlayer) and not beastActive and myRoot then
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
end)

local idleConn = LocalPlayer.Idled:Connect(function()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)
mark(12)

local RootWindow = Instance.new("Frame")
RootWindow.Name = "RootWindow"
RootWindow.Size = UDim2.new(0, 504, 0, 350)
RootWindow.Position = UDim2.new(0.5, -252, 0.5, -175)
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
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Palette.Border
MainStroke.Thickness = 1.2
MainStroke.Parent = MainFrame

bindTheme(function()
	MainFrame.BackgroundColor3 = Palette.Bg
	MainStroke.Color = Palette.Border
end)

local ResizeCornerBtn = Instance.new("TextButton")
ResizeCornerBtn.Name = "ResizeCornerHandle"
ResizeCornerBtn.AnchorPoint = Vector2.new(1, 1)
ResizeCornerBtn.Position = UDim2.new(1, 0, 1, 0)
ResizeCornerBtn.Size = UDim2.new(0, 24, 0, 24)
ResizeCornerBtn.BackgroundTransparency = 1
ResizeCornerBtn.Text = ""
ResizeCornerBtn.AutoButtonColor = false
ResizeCornerBtn.ZIndex = 30
ResizeCornerBtn.Parent = RootWindow

local ResizeTick1 = Instance.new("Frame")
ResizeTick1.AnchorPoint = Vector2.new(1, 1)
ResizeTick1.Position = UDim2.new(1, -4, 1, -4)
ResizeTick1.Size = UDim2.new(0, 10, 0, 2)
ResizeTick1.BackgroundColor3 = Palette.Muted
ResizeTick1.BorderSizePixel = 0
ResizeTick1.Parent = ResizeCornerBtn

local ResizeTick2 = Instance.new("Frame")
ResizeTick2.AnchorPoint = Vector2.new(1, 1)
ResizeTick2.Position = UDim2.new(1, -4, 1, -4)
ResizeTick2.Size = UDim2.new(0, 2, 0, 10)
ResizeTick2.BackgroundColor3 = Palette.Muted
ResizeTick2.BorderSizePixel = 0
ResizeTick2.Parent = ResizeCornerBtn

local SizeBadge = Instance.new("TextLabel")
SizeBadge.AnchorPoint = Vector2.new(1, 1)
SizeBadge.Position = UDim2.new(1, -14, 1, -14)
SizeBadge.Size = UDim2.new(0, 76, 0, 22)
SizeBadge.BackgroundColor3 = Palette.SurfaceAlt
SizeBadge.BorderSizePixel = 0
SizeBadge.Font = FONT_MAIN
SizeBadge.Text = "504 × 350"
SizeBadge.TextColor3 = Palette.Text
SizeBadge.TextSize = 11
SizeBadge.Visible = false
SizeBadge.ZIndex = 35
SizeBadge.Parent = ResizeCornerBtn
Instance.new("UICorner", SizeBadge).CornerRadius = UDim.new(0, 4)

local SizeBadgeStroke = Instance.new("UIStroke")
SizeBadgeStroke.Color = Palette.Accent
SizeBadgeStroke.Thickness = 1
SizeBadgeStroke.Parent = SizeBadge

bindTheme(function()
	ResizeTick1.BackgroundColor3 = Palette.Muted
	ResizeTick2.BackgroundColor3 = Palette.Muted
	SizeBadge.BackgroundColor3 = Palette.SurfaceAlt
	SizeBadge.TextColor3 = Palette.Text
	SizeBadgeStroke.Color = Palette.Accent
end)

do
	local resizing = false
	local resizeInput = nil
	local startMousePos = Vector2.zero
	local startSize = Vector2.new(504, 350)

	ResizeCornerBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeInput = input
			startMousePos = Vector2.new(input.Position.X, input.Position.Y)
			startSize = Vector2.new(RootWindow.AbsoluteSize.X, RootWindow.AbsoluteSize.Y)

			SizeBadge.Text = math.floor(startSize.X) .. " × " .. math.floor(startSize.Y)
			SizeBadge.Visible = true
			tw(ResizeTick1, 0.15, { BackgroundColor3 = Palette.Accent })
			tw(ResizeTick2, 0.15, { BackgroundColor3 = Palette.Accent })

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
					resizeInput = nil
					SizeBadge.Visible = false
					tw(ResizeTick1, 0.2, { BackgroundColor3 = Palette.Muted })
					tw(ResizeTick2, 0.2, { BackgroundColor3 = Palette.Muted })
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input == resizeInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local deltaX = input.Position.X - startMousePos.X
			local deltaY = input.Position.Y - startMousePos.Y

			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local maxW = math.max(410, math.min(780, vp.X - 48))
			local maxH = math.max(270, math.min(560, vp.Y - 40))

			local newW = math.floor(math.clamp(startSize.X + deltaX, 410, maxW) + 0.5)
			local newH = math.floor(math.clamp(startSize.Y + deltaY, 275, maxH) + 0.5)

			RootWindow.Size = UDim2.new(0, newW, 0, newH)
			SizeBadge.Text = newW .. " × " .. newH
		end
	end)
end

local MiniBtn = Instance.new("ImageButton")
MiniBtn.Name = "ToggleHubButton"
MiniBtn.Size = UDim2.new(0, 54, 0, 54)
MiniBtn.Position = UDim2.new(0, 18, 0.5, -27)
MiniBtn.BackgroundTransparency = 1
MiniBtn.BorderSizePixel = 0
MiniBtn.ScaleType = Enum.ScaleType.Fit
MiniBtn.AutoButtonColor = false
MiniBtn.Visible = false
MiniBtn.ZIndex = 60
MiniBtn.Parent = ScreenGui

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 54)
Header.BackgroundColor3 = Palette.Surface
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderLine = Instance.new("Frame")
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 1, -1)
HeaderLine.BackgroundColor3 = Palette.Border
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header

local HeaderLogoBox = Instance.new("Frame")
HeaderLogoBox.Size = UDim2.new(0, 38, 0, 38)
HeaderLogoBox.Position = UDim2.new(0, 10, 0.5, -19)
HeaderLogoBox.BackgroundColor3 = Palette.SurfaceAlt
HeaderLogoBox.BorderSizePixel = 0
HeaderLogoBox.Parent = Header
Instance.new("UICorner", HeaderLogoBox).CornerRadius = UDim.new(0, 5)

local HeaderLogoStroke = Instance.new("UIStroke")
HeaderLogoStroke.Color = Palette.Border
HeaderLogoStroke.Thickness = 1
HeaderLogoStroke.Parent = HeaderLogoBox

local HeaderPhoto = Instance.new("ImageLabel")
HeaderPhoto.Name = "HeaderPhoto"
HeaderPhoto.Size = UDim2.new(0, 30, 0, 30)
HeaderPhoto.Position = UDim2.new(0.5, -15, 0.5, -15)
HeaderPhoto.BackgroundTransparency = 1
HeaderPhoto.BorderSizePixel = 0
HeaderPhoto.ScaleType = Enum.ScaleType.Fit
HeaderPhoto.Parent = HeaderLogoBox

task.spawn(function()
	while not assetsReady and alive do
		task.wait(0.05)
	end
	local chosen = uiLogoAsset or ytLogoAsset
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
TitleLabel.Size = UDim2.new(0, 152, 0, 20)
TitleLabel.Position = UDim2.new(0, 56, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = FONT_MAIN
TitleLabel.Text = "Cullinans FTF"
TitleLabel.TextSize = 15
TitleLabel.TextColor3 = Palette.Text
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = Header

local AuthorRow = Instance.new("Frame")
AuthorRow.Size = UDim2.new(0, 152, 0, 16)
AuthorRow.Position = UDim2.new(0, 56, 0, 29)
AuthorRow.BackgroundTransparency = 1
AuthorRow.Parent = Header

local AuthorLayout = Instance.new("UIListLayout")
AuthorLayout.FillDirection = Enum.FillDirection.Horizontal
AuthorLayout.VerticalAlignment = Enum.VerticalAlignment.Center
AuthorLayout.Padding = UDim.new(0, 4)
AuthorLayout.SortOrder = Enum.SortOrder.LayoutOrder
AuthorLayout.Parent = AuthorRow

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Size = UDim2.new(0, 0, 1, 0)
SubTitleLabel.AutomaticSize = Enum.AutomaticSize.X
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Font = FONT_BODY
SubTitleLabel.Text = "by cullinans"
SubTitleLabel.TextSize = 12
SubTitleLabel.TextColor3 = Palette.Muted
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTitleLabel.LayoutOrder = 1
SubTitleLabel.Parent = AuthorRow

local VerifiedBadge = Instance.new("ImageLabel")
VerifiedBadge.Size = UDim2.new(0, 14, 0, 14)
VerifiedBadge.LayoutOrder = 2
VerifiedBadge.Parent = AuthorRow
setLucideIcon(VerifiedBadge, "badge-check", 48, Palette.Accent)

bindTheme(function()
	Header.BackgroundColor3 = Palette.Surface
	HeaderLine.BackgroundColor3 = Palette.Border
	HeaderLogoBox.BackgroundColor3 = Palette.SurfaceAlt
	HeaderLogoStroke.Color = Palette.Border
	TitleLabel.TextColor3 = Palette.Text
	SubTitleLabel.TextColor3 = Palette.Muted
	setLucideIcon(VerifiedBadge, "badge-check", 48, Palette.Accent)
end)

local function createHeaderIconButton(iconName, offsetX)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 28, 0, 28)
	btn.Position = UDim2.new(1, offsetX, 0.5, -14)
	btn.BackgroundColor3 = Palette.SurfaceAlt
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = Header
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Palette.Border
	stroke.Thickness = 1
	stroke.Parent = btn

	local ic = Instance.new("ImageLabel")
	ic.Size = UDim2.new(0, 15, 0, 15)
	ic.Position = UDim2.new(0.5, -7.5, 0.5, -7.5)
	ic.Parent = btn
	setLucideIcon(ic, iconName, 48, Palette.Text)

	bindTheme(function()
		btn.BackgroundColor3 = Palette.SurfaceAlt
		stroke.Color = Palette.Border
		setLucideIcon(ic, iconName, 48, Palette.Text)
	end)

	return btn
end

local ThemeCycleBtn = createHeaderIconButton("palette", -104)
local MinBtn = createHeaderIconButton("minus", -70)
local CloseBtn = createHeaderIconButton("x", -36)

ThemeCycleBtn.Activated:Connect(function()
	local nextIdx = 1
	for i, name in ipairs(ThemeOrder) do
		if name == State.ThemeName then
			nextIdx = (i % #ThemeOrder) + 1
			break
		end
	end
	local chosen = ThemeOrder[nextIdx]
	ApplyTheme(chosen)
	Notify("Tema: " .. chosen, "Visual atualizado com sucesso.", 2, "palette", Palette.Accent)
end)

local SideBar = Instance.new("ScrollingFrame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 134, 1, -54)
SideBar.Position = UDim2.new(0, 0, 0, 54)
SideBar.BackgroundColor3 = Palette.Surface
SideBar.BorderSizePixel = 0
SideBar.ScrollBarThickness = 0
SideBar.CanvasSize = UDim2.new(0, 0, 0, 250)
SideBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideBar.Parent = MainFrame

local SingleDivider = Instance.new("Frame")
SingleDivider.Name = "TabDivider"
SingleDivider.Size = UDim2.new(0, 1, 1, -54)
SingleDivider.Position = UDim2.new(0, 133, 0, 54)
SingleDivider.BackgroundColor3 = Palette.Border
SingleDivider.BorderSizePixel = 0
SingleDivider.ZIndex = 4
SingleDivider.Parent = MainFrame

local TabIndicator = Instance.new("Frame")
TabIndicator.Size = UDim2.new(0, 3, 0, 22)
TabIndicator.Position = UDim2.new(0, 6, 0, 18)
TabIndicator.BackgroundColor3 = Palette.Accent
TabIndicator.BorderSizePixel = 0
TabIndicator.ZIndex = 3
TabIndicator.Parent = SideBar
Instance.new("UICorner", TabIndicator).CornerRadius = UDim.new(0, 2)

bindTheme(function()
	SideBar.BackgroundColor3 = Palette.Surface
	SingleDivider.BackgroundColor3 = Palette.Border
	TabIndicator.BackgroundColor3 = Palette.Accent
end)

local Tabs = {}
local Pages = {}

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -134, 1, -54)
ContentArea.Position = UDim2.new(0, 134, 0, 54)
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true
ContentArea.Parent = MainFrame

local currentTabIndex = 1
local SearchResultsScroll
local SearchBox
local setCosmeticsDrawerOpen

local function refreshTabsVisual()
	for i, item in ipairs(Tabs) do
		local active = (i == currentTabIndex)
		item.btn.BackgroundColor3 = Palette.SurfaceAlt
		item.btn.BackgroundTransparency = active and 0 or 1
		item.stroke.Color = active and Palette.Accent or Palette.Border
		item.stroke.Transparency = active and 0.45 or 1
		item.lbl.TextColor3 = active and Palette.Text or Palette.Muted
		setLucideIcon(item.ic, item.iconName, 48, active and Palette.Accent or Palette.Muted)
	end
end

bindTheme(refreshTabsVisual)

local function selectTab(tabIndex)
	currentTabIndex = tabIndex
	if SearchBox and SearchBox.Text ~= "" then
		SearchBox.Text = ""
	end
	if SearchResultsScroll then
		SearchResultsScroll.Visible = false
	end

	local targetY = 18 + (tabIndex - 1) * 42
	tw(TabIndicator, 0.22, { Position = UDim2.new(0, 6, 0, targetY) })

	for i, page in ipairs(Pages) do
		page.Visible = (i == tabIndex)
	end
	refreshTabsVisual()

	if type(setCosmeticsDrawerOpen) == "function" then
		setCosmeticsDrawerOpen(tabIndex == 5)
	end
end

local function createTab(text, iconName, tabIndex, customPage)
	local posY = 11 + (tabIndex - 1) * 42
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -14, 0, 36)
	btn.Position = UDim2.new(0, 7, 0, posY)
	btn.BackgroundColor3 = Palette.SurfaceAlt
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = SideBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Palette.Border
	stroke.Thickness = 1
	stroke.Transparency = 1
	stroke.Parent = btn

	local ic = Instance.new("ImageLabel")
	ic.Size = UDim2.new(0, 16, 0, 16)
	ic.Position = UDim2.new(0, 11, 0.5, -8)
	ic.Parent = btn
	setLucideIcon(ic, iconName, 48, Palette.Muted)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -34, 1, 0)
	lbl.Position = UDim2.new(0, 33, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = FONT_MAIN
	lbl.Text = text
	lbl.TextSize = 13
	lbl.TextColor3 = Palette.Muted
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
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingBottom = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = page

		local list = Instance.new("UIListLayout")
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Padding = UDim.new(0, 8)
		list.Parent = page
	else
		page.Visible = false
		page.Parent = ContentArea
	end

	Tabs[tabIndex] = { btn = btn, ic = ic, lbl = lbl, stroke = stroke, iconName = iconName }
	Pages[tabIndex] = page

	btn.Activated:Connect(function()
		selectTab(tabIndex)
	end)

	return page
end

local FeatureRegistry = {}

local function renderOnOffCard(parentPage, categoryName, title, desc, iconName, stateKey, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 54)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke")
	CardStroke.Color = Palette.Border
	CardStroke.Thickness = 1
	CardStroke.Parent = Card

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 10, 0.5, -16)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 4)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 17, 0, 17)
	Ic.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48, Palette.Accent)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -124, 0, 18)
	TitleLbl.Position = UDim2.new(0, 50, 0, 8)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local DescLbl = Instance.new("TextLabel")
	DescLbl.Size = UDim2.new(1, -124, 0, 15)
	DescLbl.Position = UDim2.new(0, 50, 0, 29)
	DescLbl.BackgroundTransparency = 1
	DescLbl.Font = FONT_BODY
	DescLbl.Text = desc
	DescLbl.TextColor3 = Palette.Muted
	DescLbl.TextSize = 11
	DescLbl.TextXAlignment = Enum.TextXAlignment.Left
	DescLbl.TextTruncate = Enum.TextTruncate.AtEnd
	DescLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 58, 0, 28)
	Btn.Position = UDim2.new(1, -68, 0.5, -14)
	Btn.BackgroundColor3 = State[stateKey] and Palette.OnColor or Palette.Track
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = State[stateKey] and "ON" or "OFF"
	Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	Btn.TextSize = 12
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

	local function syncVisual()
		if not Btn or not Btn.Parent then return end
		local isOn = State[stateKey]
		Btn.Text = isOn and "ON" or "OFF"
		Btn.TextColor3 = isOn and Color3.fromRGB(255, 255, 255) or Palette.Text
		tw(Btn, 0.18, {
			BackgroundColor3 = isOn and Palette.OnColor or Palette.Track
		})
	end

	bindTheme(function()
		if not Card or not Card.Parent then return end
		Card.BackgroundColor3 = Palette.Surface
		CardStroke.Color = Palette.Border
		IcBox.BackgroundColor3 = Palette.SurfaceAlt
		setLucideIcon(Ic, iconName, 48, Palette.Accent)
		TitleLbl.TextColor3 = Palette.Text
		DescLbl.TextColor3 = Palette.Muted
		syncVisual()
	end)

	syncVisual()
	onStateChanged(stateKey, syncVisual)

	Btn.Activated:Connect(function()
		State[stateKey] = not State[stateKey]
		local isOn = State[stateKey]
		emitStateChanged(stateKey)

		Notify(
			title,
			isOn and "Ativado." or "Desativado.",
			2.1,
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
	Card.Size = UDim2.new(1, 0, 0, 78)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke")
	CardStroke.Color = Palette.Border
	CardStroke.Thickness = 1
	CardStroke.Parent = Card

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 30, 0, 30)
	IcBox.Position = UDim2.new(0, 10, 0, 10)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 4)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 16, 0, 16)
	Ic.Position = UDim2.new(0.5, -8, 0.5, -8)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48, Palette.Accent)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -124, 0, 20)
	TitleLbl.Position = UDim2.new(0, 48, 0, 14)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title .. " • " .. tostring(State[valKey])
	TitleLbl.TextColor3 = Palette.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 58, 0, 26)
	Btn.Position = UDim2.new(1, -68, 0, 11)
	Btn.BackgroundColor3 = State[toggleKey] and Palette.OnColor or Palette.Track
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = State[toggleKey] and "ON" or "OFF"
	Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	Btn.TextSize = 12
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

	local HitArea = Instance.new("TextButton")
	HitArea.Size = UDim2.new(1, -20, 0, 22)
	HitArea.Position = UDim2.new(0, 10, 0, 46)
	HitArea.BackgroundTransparency = 1
	HitArea.Text = ""
	HitArea.AutoButtonColor = false
	HitArea.Parent = Card

	local Track = Instance.new("Frame")
	Track.Size = UDim2.new(1, 0, 0, 5)
	Track.Position = UDim2.new(0, 0, 0.5, -2.5)
	Track.BackgroundColor3 = Palette.Track
	Track.BorderSizePixel = 0
	Track.Parent = HitArea
	Instance.new("UICorner", Track).CornerRadius = UDim.new(0, 2)

	local initRatio = math.clamp((State[valKey] - minVal) / (maxVal - minVal), 0, 1)
	local Fill = Instance.new("Frame")
	Fill.Size = UDim2.new(initRatio, 0, 1, 0)
	Fill.BackgroundColor3 = Palette.Accent
	Fill.BorderSizePixel = 0
	Fill.Parent = Track
	Instance.new("UICorner", Fill).CornerRadius = UDim.new(0, 2)

	local Knob = Instance.new("Frame")
	Knob.AnchorPoint = Vector2.new(0.5, 0.5)
	Knob.Size = UDim2.new(0, 12, 0, 12)
	Knob.Position = UDim2.new(initRatio, 0, 0.5, 0)
	Knob.BackgroundColor3 = Palette.Text
	Knob.BorderSizePixel = 0
	Knob.Parent = Track
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(0, 2)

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
			Btn.TextColor3 = isOn and Color3.fromRGB(255, 255, 255) or Palette.Text
			tw(Btn, 0.18, { BackgroundColor3 = isOn and Palette.OnColor or Palette.Track })
		end
	end

	bindTheme(function()
		if not Card or not Card.Parent then return end
		Card.BackgroundColor3 = Palette.Surface
		CardStroke.Color = Palette.Border
		IcBox.BackgroundColor3 = Palette.SurfaceAlt
		setLucideIcon(Ic, iconName, 48, Palette.Accent)
		TitleLbl.TextColor3 = Palette.Text
		Track.BackgroundColor3 = Palette.Track
		Fill.BackgroundColor3 = Palette.Accent
		Knob.BackgroundColor3 = Palette.Text
		refreshVisual()
	end)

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
			isOn and ("Ativado (" .. tostring(State[valKey]) .. ")") or "Desativado.",
			2.1,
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
	Card.Size = UDim2.new(1, 0, 0, 54)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke")
	CardStroke.Color = Palette.Border
	CardStroke.Thickness = 1
	CardStroke.Parent = Card

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 10, 0.5, -16)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 4)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 17, 0, 17)
	Ic.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
	Ic.Parent = IcBox
	setLucideIcon(Ic, iconName, 48, accentColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -134, 0, 18)
	TitleLbl.Position = UDim2.new(0, 50, 0, 8)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Palette.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local DescLbl = Instance.new("TextLabel")
	DescLbl.Size = UDim2.new(1, -134, 0, 15)
	DescLbl.Position = UDim2.new(0, 50, 0, 29)
	DescLbl.BackgroundTransparency = 1
	DescLbl.Font = FONT_BODY
	DescLbl.Text = desc
	DescLbl.TextColor3 = Palette.Muted
	DescLbl.TextSize = 11
	DescLbl.TextXAlignment = Enum.TextXAlignment.Left
	DescLbl.TextTruncate = Enum.TextTruncate.AtEnd
	DescLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 68, 0, 28)
	Btn.Position = UDim2.new(1, -78, 0.5, -14)
	Btn.BackgroundColor3 = accentColor
	Btn.BorderSizePixel = 0
	Btn.Font = FONT_MAIN
	Btn.Text = btnText
	Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	Btn.TextSize = 11
	Btn.AutoButtonColor = false
	Btn.Parent = Card
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)

	bindTheme(function()
		if not Card or not Card.Parent then return end
		Card.BackgroundColor3 = Palette.Surface
		CardStroke.Color = Palette.Border
		IcBox.BackgroundColor3 = Palette.SurfaceAlt
		TitleLbl.TextColor3 = Palette.Text
		DescLbl.TextColor3 = Palette.Muted
	end)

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
	Card.Size = UDim2.new(1, 0, 0, 58)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.ClipsDescendants = true
	Card.Parent = parentPage
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke")
	CardStroke.Color = Palette.Border
	CardStroke.Thickness = 1
	CardStroke.Parent = Card

	local IcBox = Instance.new("Frame")
	IcBox.Size = UDim2.new(0, 32, 0, 32)
	IcBox.Position = UDim2.new(0, 10, 0, 13)
	IcBox.BackgroundColor3 = Palette.SurfaceAlt
	IcBox.BorderSizePixel = 0
	IcBox.Parent = Card
	Instance.new("UICorner", IcBox).CornerRadius = UDim.new(0, 4)

	local Ic = Instance.new("ImageLabel")
	Ic.Size = UDim2.new(0, 17, 0, 17)
	Ic.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
	Ic.Parent = IcBox
	setLucideIcon(Ic, "flame", 48, Palette.DangerColor)

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -162, 0, 18)
	TitleLbl.Position = UDim2.new(0, 50, 0, 9)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = FONT_MAIN
	TitleLbl.Text = "Fling Players"
	TitleLbl.TextColor3 = Palette.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLbl.Parent = Card

	local SelectedLbl = Instance.new("TextLabel")
	SelectedLbl.Size = UDim2.new(1, -162, 0, 15)
	SelectedLbl.Position = UDim2.new(0, 50, 0, 30)
	SelectedLbl.BackgroundTransparency = 1
	SelectedLbl.Font = FONT_BODY
	SelectedLbl.Text = "Alvo: Nenhum"
	SelectedLbl.TextColor3 = Palette.Muted
	SelectedLbl.TextSize = 11
	SelectedLbl.TextXAlignment = Enum.TextXAlignment.Left
	SelectedLbl.TextTruncate = Enum.TextTruncate.AtEnd
	SelectedLbl.Parent = Card

	local function syncTargetLabel()
		if not SelectedLbl or not SelectedLbl.Parent then return end
		local sel = State.SelectedFlingPlayer
		if sel and sel.Parent then
			local beast = IsPlayerBeast(sel)
			SelectedLbl.Text = "Alvo: " .. (beast and ("BEAST • " .. sel.Name) or sel.Name)
			SelectedLbl.TextColor3 = beast and Palette.DangerColor or Palette.OnColor
		else
			SelectedLbl.Text = "Alvo: Nenhum"
			SelectedLbl.TextColor3 = Palette.Muted
		end
	end
	syncTargetLabel()
	onStateChanged("SelectedFlingPlayer", syncTargetLabel)

	local ArrowBtn = Instance.new("TextButton")
	ArrowBtn.Size = UDim2.new(0, 30, 0, 28)
	ArrowBtn.Position = UDim2.new(1, -104, 0, 15)
	ArrowBtn.BackgroundColor3 = Palette.SurfaceAlt
	ArrowBtn.BorderSizePixel = 0
	ArrowBtn.Text = ""
	ArrowBtn.AutoButtonColor = false
	ArrowBtn.Parent = Card
	Instance.new("UICorner", ArrowBtn).CornerRadius = UDim.new(0, 4)

	local ArrowIcon = Instance.new("ImageLabel")
	ArrowIcon.Size = UDim2.new(0, 15, 0, 15)
	ArrowIcon.Position = UDim2.new(0.5, -7.5, 0.5, -7.5)
	ArrowIcon.Parent = ArrowBtn
	setLucideIcon(ArrowIcon, "chevron-down", 48, Palette.Text)

	local FlingBtn = Instance.new("TextButton")
	FlingBtn.Size = UDim2.new(0, 58, 0, 28)
	FlingBtn.Position = UDim2.new(1, -68, 0, 15)
	FlingBtn.BackgroundColor3 = Palette.DangerColor
	FlingBtn.BorderSizePixel = 0
	FlingBtn.Font = FONT_MAIN
	FlingBtn.Text = "FLING"
	FlingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FlingBtn.TextSize = 11
	FlingBtn.AutoButtonColor = false
	FlingBtn.Parent = Card
	Instance.new("UICorner", FlingBtn).CornerRadius = UDim.new(0, 4)

	local ListFrame = Instance.new("ScrollingFrame")
	ListFrame.Size = UDim2.new(1, -20, 0, 114)
	ListFrame.Position = UDim2.new(0, 10, 0, 58)
	ListFrame.BackgroundColor3 = Palette.Bg
	ListFrame.BorderSizePixel = 0
	ListFrame.ScrollBarThickness = 2
	ListFrame.ScrollBarImageColor3 = Palette.Muted
	ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ListFrame.Parent = Card
	Instance.new("UICorner", ListFrame).CornerRadius = UDim.new(0, 4)

	local ListPad = Instance.new("UIPadding")
	ListPad.PaddingTop = UDim.new(0, 5)
	ListPad.PaddingBottom = UDim.new(0, 5)
	ListPad.PaddingLeft = UDim.new(0, 5)
	ListPad.PaddingRight = UDim.new(0, 5)
	ListPad.Parent = ListFrame

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Padding = UDim.new(0, 4)
	ListLayout.Parent = ListFrame

	bindTheme(function()
		if not Card or not Card.Parent then return end
		Card.BackgroundColor3 = Palette.Surface
		CardStroke.Color = Palette.Border
		IcBox.BackgroundColor3 = Palette.SurfaceAlt
		TitleLbl.TextColor3 = Palette.Text
		ArrowBtn.BackgroundColor3 = Palette.SurfaceAlt
		ListFrame.BackgroundColor3 = Palette.Bg
		setLucideIcon(ArrowIcon, dropdownOpen and "chevron-up" or "chevron-down", 48, Palette.Text)
		syncTargetLabel()
	end)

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
			emptyBtn.Size = UDim2.new(1, 0, 0, 26)
			emptyBtn.BackgroundColor3 = Palette.SurfaceAlt
			emptyBtn.BorderSizePixel = 0
			emptyBtn.Font = FONT_BODY
			emptyBtn.Text = "Nenhum outro jogador"
			emptyBtn.TextColor3 = Palette.Muted
			emptyBtn.TextSize = 11
			emptyBtn.AutoButtonColor = false
			emptyBtn.Parent = ListFrame
			Instance.new("UICorner", emptyBtn).CornerRadius = UDim.new(0, 4)
			return
		end

		for _, plr in ipairs(allPlayers) do
			local beast = IsPlayerBeast(plr)
			local isSelected = (State.SelectedFlingPlayer == plr)

			local itemBtn = Instance.new("TextButton")
			itemBtn.Size = UDim2.new(1, 0, 0, 26)
			itemBtn.BackgroundColor3 = isSelected and Palette.Accent or Palette.SurfaceAlt
			itemBtn.BorderSizePixel = 0
			itemBtn.Font = FONT_MAIN
			itemBtn.Text = (beast and "[BEAST] " or "[PLAYER] ") .. plr.Name
			itemBtn.TextColor3 = beast and (isSelected and Color3.fromRGB(255, 255, 255) or Palette.DangerColor) or (isSelected and Color3.fromRGB(255, 255, 255) or Palette.Text)
			itemBtn.TextSize = 11
			itemBtn.TextXAlignment = Enum.TextXAlignment.Left
			itemBtn.AutoButtonColor = false
			itemBtn.Parent = ListFrame
			Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 4)

			local p = Instance.new("UIPadding")
			p.PaddingLeft = UDim.new(0, 8)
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
			setLucideIcon(ArrowIcon, "chevron-up", 48, Palette.Text)
			refreshPlayerList()
			tw(Card, 0.22, { Size = UDim2.new(1, 0, 0, 182) })
		else
			setLucideIcon(ArrowIcon, "chevron-down", 48, Palette.Text)
			tw(Card, 0.2, { Size = UDim2.new(1, 0, 0, 58) })
		end
	end)

	FlingBtn.Activated:Connect(function()
		if not State.SelectedFlingPlayer or not State.SelectedFlingPlayer.Parent then
			local beast = GetBeast()
			if beast and beast ~= LocalPlayer then
				State.SelectedFlingPlayer = beast
				emitStateChanged("SelectedFlingPlayer")
			else
				Notify("Fling", "Selecione um jogador na lista!", 2.5, "chevron-down", Palette.DangerColor)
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
		desc = "Arremessar Beast ou jogador",
		keywords = "fling beast players arremessar jogar longe main",
		render = function(targetParent)
			return renderFlingDropdownCard(targetParent)
		end,
	})
	return renderFlingDropdownCard(page)
end

local SearchBarFrame = Instance.new("Frame")
SearchBarFrame.Name = "HeaderSearchBar"
SearchBarFrame.Size = UDim2.new(1, -328, 0, 28)
SearchBarFrame.Position = UDim2.new(0, 214, 0.5, -14)
SearchBarFrame.BackgroundColor3 = Palette.SurfaceAlt
SearchBarFrame.BorderSizePixel = 0
SearchBarFrame.ZIndex = 5
SearchBarFrame.Parent = Header
Instance.new("UICorner", SearchBarFrame).CornerRadius = UDim.new(0, 4)

local SearchBarStroke = Instance.new("UIStroke")
SearchBarStroke.Color = Palette.Border
SearchBarStroke.Thickness = 1
SearchBarStroke.Parent = SearchBarFrame

local SearchIcon = Instance.new("ImageLabel")
SearchIcon.Size = UDim2.new(0, 14, 0, 14)
SearchIcon.Position = UDim2.new(0, 8, 0.5, -7)
SearchIcon.ZIndex = 6
SearchIcon.Parent = SearchBarFrame
setLucideIcon(SearchIcon, "search", 48, Palette.Muted)

SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -50, 1, 0)
SearchBox.Position = UDim2.new(0, 26, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Font = FONT_BODY
SearchBox.PlaceholderText = "Buscar..."
SearchBox.PlaceholderColor3 = Palette.Muted
SearchBox.Text = ""
SearchBox.TextColor3 = Palette.Text
SearchBox.TextSize = 12
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.ClipsDescendants = true
SearchBox.ZIndex = 6
SearchBox.Parent = SearchBarFrame

local ClearSearchBtn = Instance.new("TextButton")
ClearSearchBtn.Size = UDim2.new(0, 18, 0, 18)
ClearSearchBtn.Position = UDim2.new(1, -22, 0.5, -9)
ClearSearchBtn.BackgroundColor3 = Palette.Track
ClearSearchBtn.BorderSizePixel = 0
ClearSearchBtn.Text = ""
ClearSearchBtn.AutoButtonColor = false
ClearSearchBtn.Visible = false
ClearSearchBtn.ZIndex = 6
ClearSearchBtn.Parent = SearchBarFrame
Instance.new("UICorner", ClearSearchBtn).CornerRadius = UDim.new(0, 3)

local ClearSearchIcon = Instance.new("ImageLabel")
ClearSearchIcon.Size = UDim2.new(0, 10, 0, 10)
ClearSearchIcon.Position = UDim2.new(0.5, -5, 0.5, -5)
ClearSearchIcon.ZIndex = 7
ClearSearchIcon.Parent = ClearSearchBtn
setLucideIcon(ClearSearchIcon, "x", 48, Palette.Muted)

bindTheme(function()
	SearchBarFrame.BackgroundColor3 = Palette.SurfaceAlt
	SearchBarStroke.Color = Palette.Border
	SearchBox.PlaceholderColor3 = Palette.Muted
	SearchBox.TextColor3 = Palette.Text
	ClearSearchBtn.BackgroundColor3 = Palette.Track
	setLucideIcon(SearchIcon, "search", 48, Palette.Muted)
end)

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
SearchResultsPad.PaddingTop = UDim.new(0, 10)
SearchResultsPad.PaddingBottom = UDim.new(0, 10)
SearchResultsPad.PaddingLeft = UDim.new(0, 10)
SearchResultsPad.PaddingRight = UDim.new(0, 10)
SearchResultsPad.Parent = SearchResultsScroll

local SearchResultsList = Instance.new("UIListLayout")
SearchResultsList.SortOrder = Enum.SortOrder.LayoutOrder
SearchResultsList.Padding = UDim.new(0, 8)
SearchResultsList.Parent = SearchResultsScroll
mark(13)

local ItemDatabase = ReplicatedStorage:FindFirstChild("ItemDatabase")
local SkinChanger = {
	SelectedHammer = nil,
	SelectedGem = nil,
	Hammers = {},
	Gems = {},
}

function SkinChanger:LoadCatalog()
	table.clear(self.Hammers)
	table.clear(self.Gems)
	if not ItemDatabase then
		ItemDatabase = ReplicatedStorage:FindFirstChild("ItemDatabase")
	end
	if not ItemDatabase then return end

	for _, itemFolder in ipairs(ItemDatabase:GetChildren()) do
		local id = itemFolder.Name
		if type(id) == "string" and #id > 0 then
			local prefix = id:sub(1, 1):upper()

			if (prefix == "H" or prefix == "G") and (itemFolder:FindFirstChild("Model") or itemFolder:FindFirstChild("AccessoryModel")) then
				local itemName = itemFolder:GetAttribute("ItemName")
				if not itemName or tostring(itemName) == "" then
					itemName = id
				else
					itemName = tostring(itemName)
				end

				local entry = {
					id = id,
					name = itemName,
					rarity = tonumber(itemFolder:GetAttribute("Rarity")) or 1,
					thumb = tostring(itemFolder:GetAttribute("Thumbnail") or ""),
					folder = itemFolder,
				}

				if prefix == "H" then
					table.insert(self.Hammers, entry)
				else
					table.insert(self.Gems, entry)
				end
			end
		end
	end

	table.sort(self.Hammers, function(a, b)
		if a.name:lower() == b.name:lower() then
			return a.id < b.id
		end
		return a.name:lower() < b.name:lower()
	end)

	table.sort(self.Gems, function(a, b)
		if a.name:lower() == b.name:lower() then
			return a.id < b.id
		end
		return a.name:lower() < b.name:lower()
	end)
end

local function applySourceToTarget(targetContainer, sourceContainer)
	if not targetContainer or not sourceContainer then return false end

	local targetHandle = targetContainer:FindFirstChild("Handle")
	local sourceHandle = sourceContainer:FindFirstChild("Handle")
	if not targetHandle or not sourceHandle then return false end

	local targetHandleCF = targetHandle.CFrame
	local sourceHandleCF = sourceHandle.CFrame

	for _, child in ipairs(targetContainer:GetChildren()) do
		if child ~= targetHandle then
			child:Destroy()
		end
	end

	for _, child in ipairs(targetHandle:GetChildren()) do
		if child.Name ~= "AccessoryWeld" and not child:IsA("Motor6D") and not child:IsA("Weld") and not child:IsA("WeldConstraint") then
			child:Destroy()
		end
	end

	targetHandle.Transparency = 1
	targetHandle.CanCollide = false

	for _, eff in ipairs(sourceHandle:GetChildren()) do
		if not (eff:IsA("Weld") or eff:IsA("WeldConstraint") or eff:IsA("Motor6D")) then
			pcall(function()
				eff:Clone().Parent = targetHandle
			end)
		end
	end

	for _, sub in ipairs(sourceContainer:GetChildren()) do
		if sub ~= sourceHandle then
			local okSub, clonedSub = pcall(function()
				return sub:Clone()
			end)
			if okSub and clonedSub then
				for _, desc in ipairs(clonedSub:GetDescendants()) do
					if desc:IsA("Weld") or desc:IsA("WeldConstraint") or desc:IsA("Motor6D") then
						desc:Destroy()
					end
				end

				local partsToWeld = {}
				if clonedSub:IsA("BasePart") then
					table.insert(partsToWeld, clonedSub)
				end
				for _, desc in ipairs(clonedSub:GetDescendants()) do
					if desc:IsA("BasePart") then
						table.insert(partsToWeld, desc)
					end
				end

				for _, part in ipairs(partsToWeld) do
					local relCF = sourceHandleCF:ToObjectSpace(part.CFrame)
					part.Anchored = false
					part.CanCollide = false
					part.Massless = true
					part.CFrame = targetHandleCF * relCF
				end

				clonedSub.Parent = targetContainer

				for _, part in ipairs(partsToWeld) do
					local wc = Instance.new("WeldConstraint")
					wc.Part0 = targetHandle
					wc.Part1 = part
					wc.Parent = part
				end
			end
		end
	end

	return true
end

function SkinChanger:ApplyHammer(itemId)
	self.SelectedHammer = itemId
	State.SelectedHammer = itemId
	SaveConfig()
	if not ItemDatabase then
		ItemDatabase = ReplicatedStorage:FindFirstChild("ItemDatabase")
	end
	local itemFolder = ItemDatabase and ItemDatabase:FindFirstChild(itemId)
	local char = LocalPlayer.Character
	if not itemFolder or not char then return end

	local packed = char:FindFirstChild("PackedHammer")
	local accSource = itemFolder:FindFirstChild("AccessoryModel") or itemFolder:FindFirstChild("Model")
	if packed and accSource then
		applySourceToTarget(packed, accSource)
	end

	local handHammer = char:FindFirstChild("Hammer")
	local handSource = itemFolder:FindFirstChild("Model") or itemFolder:FindFirstChild("AccessoryModel")
	if handHammer and handSource then
		applySourceToTarget(handHammer, handSource)
	end
end

function SkinChanger:ApplyGem(itemId)
	self.SelectedGem = itemId
	State.SelectedGem = itemId
	SaveConfig()
	if not ItemDatabase then
		ItemDatabase = ReplicatedStorage:FindFirstChild("ItemDatabase")
	end
	local itemFolder = ItemDatabase and ItemDatabase:FindFirstChild(itemId)
	local char = LocalPlayer.Character
	if not itemFolder or not char then return end

	local packed = char:FindFirstChild("PackedGemstone") or char:FindFirstChild("PackedGem")
	local accSource = itemFolder:FindFirstChild("AccessoryModel") or itemFolder:FindFirstChild("Model")
	if packed and accSource then
		applySourceToTarget(packed, accSource)
	end

	local handGem = char:FindFirstChild("Gemstone") or char:FindFirstChild("Gem")
	local handSource = itemFolder:FindFirstChild("Model") or itemFolder:FindFirstChild("AccessoryModel")
	if handGem and handSource then
		applySourceToTarget(handGem, handSource)
	end
end

function SkinChanger:HookCharacter(char)
	if not char then return end

	char.ChildAdded:Connect(function(child)
		task.wait(0.15)
		if (child.Name == "PackedHammer" or child.Name == "Hammer") and self.SelectedHammer then
			self:ApplyHammer(self.SelectedHammer)
		elseif (child.Name == "PackedGemstone" or child.Name == "PackedGem" or child.Name == "Gemstone" or child.Name == "Gem") and self.SelectedGem then
			self:ApplyGem(self.SelectedGem)
		end
	end)

	task.defer(function()
		if self.SelectedHammer then self:ApplyHammer(self.SelectedHammer) end
		if self.SelectedGem then self:ApplyGem(self.SelectedGem) end
	end)
end

SkinChanger.SelectedHammer = State.SelectedHammer
SkinChanger.SelectedGem = State.SelectedGem

SkinChanger:LoadCatalog()
if LocalPlayer.Character then
	SkinChanger:HookCharacter(LocalPlayer.Character)
end
local skinCharConn = LocalPlayer.CharacterAdded:Connect(function(char)
	if alive then
		SkinChanger:HookCharacter(char)
	end
end)
mark(14)

local MainPage = createTab("Main", "shield-check", 1)
local BeastPage = createTab("Beast", "skull", 2)
local VisualPage = createTab("Visual", "eye", 3)
local PlayerPage = createTab("Player", "gamepad-2", 4)
local CosmeticsPage = createTab("Cosmetics", "sparkles", 5)
local TrollPage = createTab("Troll", "smile", 6)
local MiscPage = createTab("Misc", "sliders-horizontal", 7)
mark(15)

local walkSpeedCardRef

addOnOffCard(MainPage, "Main", "Anti-PC Error", "Nunca errar skill check do PC", "cpu", "AntiPCError")
addOnOffCard(MainPage, "Main", "Insta Save", "Resgate inteligente em 4s da cápsula", "zap", "InstaSaveTP")
addOnOffCard(MainPage, "Main", "Auto Leak", "IA de fuga, juke e agachar da Beast", "route", "AutoLeak")
addOnOffCard(MainPage, "Main", "Anti-Seeker", "Esconde no armário quando Seeker ativa", "door-closed", "AntiSeeker")
addOnOffCard(MainPage, "Main", "Fast Interact", "Interação rápida em portas e cápsulas", "mouse-pointer-click", "FastInteract")
addOnOffCard(MainPage, "Main", "Beast Alert", "Aviso quando a Beast se aproxima", "siren", "BeastAlert")

addSliderToggleCard(MainPage, "Main", "Auto Boost", "Velocidade extra perto da Beast", "wind", "AutoBoostOn", "AutoBoostSpeed", 20, 48, {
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

addActionCard(MainPage, "Main", "TP Free PC", "Teleportar para computador livre", "TP", "monitor", Palette.Accent, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("Lobby", "Aguarde a partida começar.", 2.4, "alert-circle", Palette.DangerColor)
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
		Notify("Teleport", "Teleportado para PC seguro!", 2.4, "monitor", Palette.Accent)
		return
	end
	Notify("Aviso", "Nenhum PC ativo encontrado.", 2.4, "alert-circle", Palette.DangerColor)
end)

addActionCard(MainPage, "Main", "TP Exit", "Teleportar para porta de saída", "TP", "door-open", Palette.OnColor, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("Lobby", "Aguarde a partida começar.", 2.4, "alert-circle", Palette.DangerColor)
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
		Notify("Teleport", "Teleportado para saída!", 2.4, "door-open", Palette.OnColor)
		return
	end
	Notify("Aviso", "Nenhuma saída encontrada.", 2.4, "alert-circle", Palette.DangerColor)
end)

addOnOffCard(BeastPage, "Beast", "Unlock Crawling", "Libera botão C para engatinhar de Beast", "footprints", "BeastUnlockCrawl", function(on)
	if not on then
		SetBeastCrawlState(false)
	end
end)
addOnOffCard(BeastPage, "Beast", "Auto Hit", "Ataca automaticamente jogadores próximos", "hammer", "AutoHit")
addOnOffCard(BeastPage, "Beast", "Auto Tie", "Amarra sobreviventes caídos no alcance", "link", "AutoRope")
addOnOffCard(BeastPage, "Beast", "Auto Freeze", "Leva e congela na cápsula vazia", "snowflake", "AutoFreeze")

addOnOffCard(VisualPage, "Visual", "Spectate Beast", "Assistir câmera da Beast ao vivo", "video", "SpectateBeast", function(on)
	if on then
		local beast = GetBeast()
		if not beast then
			Notify("Spectate", "Nenhuma Beast na partida.", 2.4, "alert-circle", Palette.DangerColor)
		end
	else
		restoreLocalCamera()
	end
end)
addOnOffCard(VisualPage, "Visual", "Player ESP", "Destaque por estado e distância", "users", "ESPPlayers", function(on)
	if not on then ClearESPByTag("Players") end
end)
addOnOffCard(VisualPage, "Visual", "PC ESP", "Computadores e status em tempo real", "monitor", "ESPComputers", function(on)
	if not on then ClearESPByTag("Computers") end
end)
addOnOffCard(VisualPage, "Visual", "Pod & Exit ESP", "Cápsulas e portas de saída", "door-open", "ESPPodsExits", function(on)
	if not on then ClearESPByTag("PodsExits") end
end)
addOnOffCard(VisualPage, "Visual", "Lockers ESP", "Armários marcados no mapa", "box", "ESPLockers", function(on)
	if not on then ClearESPByTag("Lockers") end
end)
addOnOffCard(VisualPage, "Visual", "Fullbright", "Ilumina o mapa sem sombras", "sun", "Fullbright", function(on)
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
addOnOffCard(VisualPage, "Visual", "No Fog", "Remove neblina e atmosfera", "cloud-off", "NoFog", function(on)
	applyNoFogState(on)
end)
addOnOffCard(VisualPage, "Visual", "FPS Boost", "Simplifica materiais e partículas", "zap", "FPSBoost", function(on)
	if on then ApplyFPSBoost(true) end
end)

walkSpeedCardRef = addSliderToggleCard(PlayerPage, "Player", "WalkSpeed", "Velocidade de caminhada", "gauge", "WalkSpeedOn", "WalkSpeedValue", 16, 65, {
	lockKey = "AutoBoostOn",
	isLocked = function()
		return State.AutoBoostOn
	end,
	onBlocked = function()
		Notify("WalkSpeed Bloqueado", "Desative o Auto Boost primeiro.", 2.6, "lock", Palette.DangerColor)
	end,
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
	end,
})

addSliderToggleCard(PlayerPage, "Player", "JumpPower", "Força de pulo customizada", "arrow-up-circle", "JumpPowerOn", "JumpPowerValue", 50, 150, {
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.JumpPower = 50 end
	end,
})

addOnOffCard(PlayerPage, "Player", "No Crouch Slow", "Mantém velocidade total agachado", "footprints", "NoCrouchSlow")
addOnOffCard(PlayerPage, "Player", "No Hit Effects", "Bloqueia tremor, FOV e blur de hit", "shield-off", "NoHitEffects")
mark(16)

local CosmeticsDrawerOpen = false
local CosmeticsActiveTab = "Hammers"
local PreviewEntry = nil
local PreviewYaw = 0.55
local PreviewPitch = 0.25
local PreviewSpinAuto = true
local savedRootPosBeforeDrawer = nil

local CosmeticsDrawer = Instance.new("Frame")
CosmeticsDrawer.Name = "Cosmetics3DDrawer"
CosmeticsDrawer.Size = UDim2.new(0, 326, 0, 350)
CosmeticsDrawer.Position = UDim2.new(0.5, 40, 0.5, -175)
CosmeticsDrawer.BackgroundColor3 = Palette.Bg
CosmeticsDrawer.BorderSizePixel = 0
CosmeticsDrawer.ClipsDescendants = true
CosmeticsDrawer.Visible = false
CosmeticsDrawer.ZIndex = 12
CosmeticsDrawer.Parent = ScreenGui
Instance.new("UICorner", CosmeticsDrawer).CornerRadius = UDim.new(0, 6)

local DrawerScale = Instance.new("UIScale")
DrawerScale.Scale = 0.94
DrawerScale.Parent = CosmeticsDrawer

local DrawerStroke = Instance.new("UIStroke")
DrawerStroke.Color = Palette.Border
DrawerStroke.Thickness = 1.2
DrawerStroke.Parent = CosmeticsDrawer

local DrawerHeader = Instance.new("Frame")
DrawerHeader.Size = UDim2.new(1, 0, 0, 54)
DrawerHeader.BackgroundColor3 = Palette.Surface
DrawerHeader.BorderSizePixel = 0
DrawerHeader.Parent = CosmeticsDrawer

local DrawerHeaderLine = Instance.new("Frame")
DrawerHeaderLine.Size = UDim2.new(1, 0, 0, 1)
DrawerHeaderLine.Position = UDim2.new(0, 0, 1, -1)
DrawerHeaderLine.BackgroundColor3 = Palette.Border
DrawerHeaderLine.BorderSizePixel = 0
DrawerHeaderLine.Parent = DrawerHeader

local DrawerIconBox = Instance.new("Frame")
DrawerIconBox.Size = UDim2.new(0, 34, 0, 34)
DrawerIconBox.Position = UDim2.new(0, 10, 0.5, -17)
DrawerIconBox.BackgroundColor3 = Palette.SurfaceAlt
DrawerIconBox.BorderSizePixel = 0
DrawerIconBox.Parent = DrawerHeader
Instance.new("UICorner", DrawerIconBox).CornerRadius = UDim.new(0, 5)

local DrawerIconStroke = Instance.new("UIStroke")
DrawerIconStroke.Color = Palette.Border
DrawerIconStroke.Thickness = 1
DrawerIconStroke.Parent = DrawerIconBox

local DrawerHeaderIc = Instance.new("ImageLabel")
DrawerHeaderIc.Size = UDim2.new(0, 18, 0, 18)
DrawerHeaderIc.Position = UDim2.new(0.5, -9, 0.5, -9)
DrawerHeaderIc.Parent = DrawerIconBox
setLucideIcon(DrawerHeaderIc, "sparkles", 48, Palette.Accent)

local DrawerTitle = Instance.new("TextLabel")
DrawerTitle.Size = UDim2.new(1, -96, 0, 18)
DrawerTitle.Position = UDim2.new(0, 52, 0, 9)
DrawerTitle.BackgroundTransparency = 1
DrawerTitle.Font = FONT_MAIN
DrawerTitle.Text = "3D Cosmetics Studio"
DrawerTitle.TextSize = 14
DrawerTitle.TextColor3 = Palette.Text
DrawerTitle.TextXAlignment = Enum.TextXAlignment.Left
DrawerTitle.TextTruncate = Enum.TextTruncate.AtEnd
DrawerTitle.Parent = DrawerHeader

local DrawerSub = Instance.new("TextLabel")
DrawerSub.Size = UDim2.new(1, -96, 0, 15)
DrawerSub.Position = UDim2.new(0, 52, 0, 29)
DrawerSub.BackgroundTransparency = 1
DrawerSub.Font = FONT_BODY
DrawerSub.Text = "Arraste o modelo 3D para girar"
DrawerSub.TextSize = 11
DrawerSub.TextColor3 = Palette.Muted
DrawerSub.TextXAlignment = Enum.TextXAlignment.Left
DrawerSub.TextTruncate = Enum.TextTruncate.AtEnd
DrawerSub.Parent = DrawerHeader

local DrawerCloseBtn = Instance.new("TextButton")
DrawerCloseBtn.Size = UDim2.new(0, 28, 0, 28)
DrawerCloseBtn.Position = UDim2.new(1, -38, 0.5, -14)
DrawerCloseBtn.BackgroundColor3 = Palette.SurfaceAlt
DrawerCloseBtn.Text = ""
DrawerCloseBtn.AutoButtonColor = false
DrawerCloseBtn.Parent = DrawerHeader
Instance.new("UICorner", DrawerCloseBtn).CornerRadius = UDim.new(0, 4)

local DrawerCloseStroke = Instance.new("UIStroke")
DrawerCloseStroke.Color = Palette.Border
DrawerCloseStroke.Thickness = 1
DrawerCloseStroke.Parent = DrawerCloseBtn

local DrawerCloseIc = Instance.new("ImageLabel")
DrawerCloseIc.Size = UDim2.new(0, 15, 0, 15)
DrawerCloseIc.Position = UDim2.new(0.5, -7.5, 0.5, -7.5)
DrawerCloseIc.Parent = DrawerCloseBtn
setLucideIcon(DrawerCloseIc, "panel-right-close", 48, Palette.Text)

local ViewportCard = Instance.new("Frame")
ViewportCard.Size = UDim2.new(1, -20, 0, 128)
ViewportCard.Position = UDim2.new(0, 10, 0, 62)
ViewportCard.BackgroundColor3 = Palette.Surface
ViewportCard.BorderSizePixel = 0
ViewportCard.ClipsDescendants = true
ViewportCard.Parent = CosmeticsDrawer
Instance.new("UICorner", ViewportCard).CornerRadius = UDim.new(0, 5)

local ViewportStroke = Instance.new("UIStroke")
ViewportStroke.Color = Palette.Border
ViewportStroke.Thickness = 1
ViewportStroke.Parent = ViewportCard

local Viewport3D = Instance.new("ViewportFrame")
Viewport3D.Size = UDim2.new(1, 0, 1, 0)
Viewport3D.BackgroundTransparency = 1
Viewport3D.Ambient = Color3.fromRGB(195, 200, 215)
Viewport3D.LightColor = Color3.fromRGB(255, 255, 255)
Viewport3D.LightDirection = Vector3.new(-1, -1.5, -1)
Viewport3D.Parent = ViewportCard

local ViewportCam = Instance.new("Camera")
ViewportCam.FieldOfView = 38
ViewportCam.Parent = Viewport3D
Viewport3D.CurrentCamera = ViewportCam

local ViewportWorld = Instance.new("WorldModel")
ViewportWorld.Parent = Viewport3D

local PreviewBadge = Instance.new("TextLabel")
PreviewBadge.AnchorPoint = Vector2.new(0, 1)
PreviewBadge.Position = UDim2.new(0, 8, 1, -7)
PreviewBadge.Size = UDim2.new(1, -16, 0, 18)
PreviewBadge.BackgroundTransparency = 1
PreviewBadge.Font = FONT_MAIN
PreviewBadge.Text = "Selecione um item abaixo"
PreviewBadge.TextColor3 = Palette.Text
PreviewBadge.TextSize = 11
PreviewBadge.TextXAlignment = Enum.TextXAlignment.Left
PreviewBadge.TextTruncate = Enum.TextTruncate.AtEnd
PreviewBadge.ZIndex = 4
PreviewBadge.Parent = ViewportCard

local currentPreviewModel = nil
local previewCamDist = 5

do
	local dragging3D = false
	local lastInputPos = Vector2.zero

	ViewportCard.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging3D = true
			PreviewSpinAuto = false
			lastInputPos = Vector2.new(input.Position.X, input.Position.Y)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging3D = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging3D and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local cur = Vector2.new(input.Position.X, input.Position.Y)
			local delta = cur - lastInputPos
			lastInputPos = cur
			PreviewYaw -= delta.X * 0.018
			PreviewPitch = math.clamp(PreviewPitch + delta.Y * 0.014, -1.15, 1.15)
		end
	end)
end

local function LoadModelInto3DViewport(entry)
	PreviewEntry = entry
	if currentPreviewModel then
		currentPreviewModel:Destroy()
		currentPreviewModel = nil
	end
	if not entry or not entry.folder then
		PreviewBadge.Text = "Selecione um item abaixo"
		return
	end

	PreviewBadge.Text = entry.name
	PreviewSpinAuto = true

	local sourceContainer = entry.folder:FindFirstChild("Model") or entry.folder:FindFirstChild("AccessoryModel")
	if not sourceContainer then return end

	local holder = Instance.new("Model")
	holder.Name = "PreviewItem3D"
	local sourceHandle = sourceContainer:FindFirstChild("Handle")

	for _, obj in ipairs(sourceContainer:GetDescendants()) do
		if obj:IsA("BasePart") then
			if not (sourceHandle and obj == sourceHandle and obj.Transparency >= 0.95) then
				local okClone, pClone = pcall(function()
					return obj:Clone()
				end)
				if okClone and pClone then
					pClone:ClearAllChildren()
					pClone.Anchored = true
					pClone.CanCollide = false
					pClone.Parent = holder
				end
			end
		end
	end

	holder.Parent = ViewportWorld
	local cf, size = holder:GetBoundingBox()
	local maxAxis = math.max(size.X, size.Y, size.Z, 0.8)
	previewCamDist = maxAxis * 1.65

	for _, p in ipairs(holder:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CFrame = CFrame.new(-cf.Position) * p.CFrame
		end
	end

	currentPreviewModel = holder
end

local viewportSpinConn = RunService.RenderStepped:Connect(function(dt)
	if not alive or not CosmeticsDrawer.Visible then return end
	if PreviewSpinAuto then
		PreviewYaw += dt * 1.15
	end
	if currentPreviewModel then
		local rotCF = CFrame.Angles(0, PreviewYaw, 0) * CFrame.Angles(PreviewPitch, 0, 0)
		local camPos = (rotCF * CFrame.new(0, 0, previewCamDist)).Position
		ViewportCam.CFrame = CFrame.lookAt(camPos, Vector3.zero)
	end
end)

local DrawerSegRow = Instance.new("Frame")
DrawerSegRow.Size = UDim2.new(1, -20, 0, 28)
DrawerSegRow.Position = UDim2.new(0, 10, 0, 198)
DrawerSegRow.BackgroundColor3 = Palette.Surface
DrawerSegRow.BorderSizePixel = 0
DrawerSegRow.Parent = CosmeticsDrawer
Instance.new("UICorner", DrawerSegRow).CornerRadius = UDim.new(0, 4)

local DrawerSegStroke = Instance.new("UIStroke")
DrawerSegStroke.Color = Palette.Border
DrawerSegStroke.Thickness = 1
DrawerSegStroke.Parent = DrawerSegRow

local DrawerHammersTabBtn = Instance.new("TextButton")
DrawerHammersTabBtn.Size = UDim2.new(0.5, -4, 1, -4)
DrawerHammersTabBtn.Position = UDim2.new(0, 2, 0, 2)
DrawerHammersTabBtn.BackgroundColor3 = Palette.Accent
DrawerHammersTabBtn.BorderSizePixel = 0
DrawerHammersTabBtn.Font = FONT_MAIN
DrawerHammersTabBtn.Text = "Marretas"
DrawerHammersTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DrawerHammersTabBtn.TextSize = 11
DrawerHammersTabBtn.AutoButtonColor = false
DrawerHammersTabBtn.Parent = DrawerSegRow
Instance.new("UICorner", DrawerHammersTabBtn).CornerRadius = UDim.new(0, 3)

local DrawerGemsTabBtn = Instance.new("TextButton")
DrawerGemsTabBtn.Size = UDim2.new(0.5, -4, 1, -4)
DrawerGemsTabBtn.Position = UDim2.new(0.5, 2, 0, 2)
DrawerGemsTabBtn.BackgroundColor3 = Palette.SurfaceAlt
DrawerGemsTabBtn.BackgroundTransparency = 1
DrawerGemsTabBtn.BorderSizePixel = 0
DrawerGemsTabBtn.Font = FONT_MAIN
DrawerGemsTabBtn.Text = "Gems"
DrawerGemsTabBtn.TextColor3 = Palette.Muted
DrawerGemsTabBtn.TextSize = 11
DrawerGemsTabBtn.AutoButtonColor = false
DrawerGemsTabBtn.Parent = DrawerSegRow
Instance.new("UICorner", DrawerGemsTabBtn).CornerRadius = UDim.new(0, 3)

local DrawerSearchFrame = Instance.new("Frame")
DrawerSearchFrame.Size = UDim2.new(1, -20, 0, 26)
DrawerSearchFrame.Position = UDim2.new(0, 10, 0, 232)
DrawerSearchFrame.BackgroundColor3 = Palette.SurfaceAlt
DrawerSearchFrame.BorderSizePixel = 0
DrawerSearchFrame.Parent = CosmeticsDrawer
Instance.new("UICorner", DrawerSearchFrame).CornerRadius = UDim.new(0, 4)

local DrawerSearchStroke = Instance.new("UIStroke")
DrawerSearchStroke.Color = Palette.Border
DrawerSearchStroke.Thickness = 1
DrawerSearchStroke.Parent = DrawerSearchFrame

local DrawerSearchBox = Instance.new("TextBox")
DrawerSearchBox.Size = UDim2.new(1, -16, 1, 0)
DrawerSearchBox.Position = UDim2.new(0, 8, 0, 0)
DrawerSearchBox.BackgroundTransparency = 1
DrawerSearchBox.Font = FONT_BODY
DrawerSearchBox.PlaceholderText = "Filtrar marreta ou gem..."
DrawerSearchBox.PlaceholderColor3 = Palette.Muted
DrawerSearchBox.Text = ""
DrawerSearchBox.TextColor3 = Palette.Text
DrawerSearchBox.TextSize = 11
DrawerSearchBox.TextXAlignment = Enum.TextXAlignment.Left
DrawerSearchBox.ClearTextOnFocus = false
DrawerSearchBox.Parent = DrawerSearchFrame

local DrawerItemsList = Instance.new("ScrollingFrame")
DrawerItemsList.Size = UDim2.new(1, -20, 1, -270)
DrawerItemsList.Position = UDim2.new(0, 10, 0, 264)
DrawerItemsList.BackgroundTransparency = 1
DrawerItemsList.BorderSizePixel = 0
DrawerItemsList.ScrollBarThickness = 2
DrawerItemsList.ScrollBarImageColor3 = Palette.Muted
DrawerItemsList.CanvasSize = UDim2.new(0, 0, 0, 0)
DrawerItemsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
DrawerItemsList.Parent = CosmeticsDrawer

local DrawerListLayout = Instance.new("UIListLayout")
DrawerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
DrawerListLayout.Padding = UDim.new(0, 5)
DrawerListLayout.Parent = DrawerItemsList

local refreshCosmeticsDrawerList
local function syncDrawerCategoryVisual()
	local isHammers = (CosmeticsActiveTab == "Hammers")
	DrawerHammersTabBtn.BackgroundTransparency = isHammers and 0 or 1
	DrawerHammersTabBtn.BackgroundColor3 = Palette.Accent
	DrawerHammersTabBtn.TextColor3 = isHammers and Color3.fromRGB(255, 255, 255) or Palette.Muted

	DrawerGemsTabBtn.BackgroundTransparency = (not isHammers) and 0 or 1
	DrawerGemsTabBtn.BackgroundColor3 = Palette.Accent
	DrawerGemsTabBtn.TextColor3 = (not isHammers) and Color3.fromRGB(255, 255, 255) or Palette.Muted

	DrawerHammersTabBtn.Text = string.format("Marretas (%d)", #SkinChanger.Hammers)
	DrawerGemsTabBtn.Text = string.format("Gems (%d)", #SkinChanger.Gems)
end

refreshCosmeticsDrawerList = function()
	if #SkinChanger.Hammers == 0 and #SkinChanger.Gems == 0 then
		SkinChanger:LoadCatalog()
	end
	syncDrawerCategoryVisual()

	for _, child in ipairs(DrawerItemsList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local q = (DrawerSearchBox.Text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local pool = (CosmeticsActiveTab == "Hammers") and SkinChanger.Hammers or SkinChanger.Gems
	local count = 0

	for _, entry in ipairs(pool) do
		if q == "" or entry.name:lower():find(q, 1, true) or entry.id:lower():find(q, 1, true) then
			count += 1
			if count > 140 then break end

			local isEquipped = (CosmeticsActiveTab == "Hammers" and SkinChanger.SelectedHammer == entry.id)
				or (CosmeticsActiveTab == "Gems" and SkinChanger.SelectedGem == entry.id)
			local isPreviewing = (PreviewEntry and PreviewEntry.id == entry.id)

			local Row = Instance.new("TextButton")
			Row.Size = UDim2.new(1, -4, 0, 34)
			Row.BackgroundColor3 = isEquipped and Palette.SurfaceAlt or Palette.Surface
			Row.BorderSizePixel = 0
			Row.Text = ""
			Row.AutoButtonColor = false
			Row.Parent = DrawerItemsList
			Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 4)

			local RowStroke = Instance.new("UIStroke")
			RowStroke.Color = isEquipped and Palette.OnColor or (isPreviewing and Palette.Accent or Palette.Border)
			RowStroke.Thickness = (isEquipped or isPreviewing) and 1.3 or 1
			RowStroke.Parent = Row

			local Thumb = Instance.new("ImageLabel")
			Thumb.Size = UDim2.new(0, 24, 0, 24)
			Thumb.Position = UDim2.new(0, 6, 0.5, -12)
			Thumb.BackgroundColor3 = Palette.SurfaceAlt
			Thumb.BorderSizePixel = 0
			Thumb.Image = entry.thumb
			Thumb.ScaleType = Enum.ScaleType.Fit
			Thumb.Parent = Row
			Instance.new("UICorner", Thumb).CornerRadius = UDim.new(0, 3)

			local NameLbl = Instance.new("TextLabel")
			NameLbl.Size = UDim2.new(1, -94, 1, 0)
			NameLbl.Position = UDim2.new(0, 36, 0, 0)
			NameLbl.BackgroundTransparency = 1
			NameLbl.Font = FONT_MAIN
			NameLbl.Text = entry.name
			NameLbl.TextColor3 = isEquipped and Palette.OnColor or Palette.Text
			NameLbl.TextSize = 11
			NameLbl.TextXAlignment = Enum.TextXAlignment.Left
			NameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			NameLbl.Parent = Row

			local ActionTag = Instance.new("TextButton")
			ActionTag.Size = UDim2.new(0, 52, 0, 22)
			ActionTag.Position = UDim2.new(1, -58, 0.5, -11)
			ActionTag.BackgroundColor3 = isEquipped and Palette.OnColor or Palette.Track
			ActionTag.BorderSizePixel = 0
			ActionTag.Font = FONT_MAIN
			ActionTag.Text = isEquipped and "ATIVO" or "USAR"
			ActionTag.TextColor3 = isEquipped and Color3.fromRGB(255, 255, 255) or Palette.Text
			ActionTag.TextSize = 9
			ActionTag.AutoButtonColor = false
			ActionTag.Parent = Row
			Instance.new("UICorner", ActionTag).CornerRadius = UDim.new(0, 3)

			local function selectAndEquipEntry()
				LoadModelInto3DViewport(entry)
				if CosmeticsActiveTab == "Hammers" then
					SkinChanger:ApplyHammer(entry.id)
					Notify("Marreta Equipada", entry.name, 2.2, "hammer", Palette.OnColor)
				else
					SkinChanger:ApplyGem(entry.id)
					Notify("Gem Equipada", entry.name, 2.2, "gem", Palette.OnColor)
				end
				refreshCosmeticsDrawerList()
			end

			Row.Activated:Connect(selectAndEquipEntry)
			ActionTag.Activated:Connect(selectAndEquipEntry)
		end
	end
end

DrawerHammersTabBtn.Activated:Connect(function()
	CosmeticsActiveTab = "Hammers"
	refreshCosmeticsDrawerList()
	if SkinChanger.Hammers[1] then
		LoadModelInto3DViewport(SkinChanger.Hammers[1])
	end
end)

DrawerGemsTabBtn.Activated:Connect(function()
	CosmeticsActiveTab = "Gems"
	refreshCosmeticsDrawerList()
	if SkinChanger.Gems[1] then
		LoadModelInto3DViewport(SkinChanger.Gems[1])
	end
end)

DrawerSearchBox:GetPropertyChangedSignal("Text"):Connect(refreshCosmeticsDrawerList)

bindTheme(function()
	CosmeticsDrawer.BackgroundColor3 = Palette.Bg
	DrawerStroke.Color = Palette.Border
	DrawerHeader.BackgroundColor3 = Palette.Surface
	DrawerHeaderLine.BackgroundColor3 = Palette.Border
	DrawerIconBox.BackgroundColor3 = Palette.SurfaceAlt
	DrawerIconStroke.Color = Palette.Border
	DrawerTitle.TextColor3 = Palette.Text
	DrawerSub.TextColor3 = Palette.Muted
	DrawerCloseBtn.BackgroundColor3 = Palette.SurfaceAlt
	DrawerCloseStroke.Color = Palette.Border
	setLucideIcon(DrawerHeaderIc, "sparkles", 48, Palette.Accent)
	setLucideIcon(DrawerCloseIc, "panel-right-close", 48, Palette.Text)
	ViewportCard.BackgroundColor3 = Palette.Surface
	ViewportStroke.Color = Palette.Border
	PreviewBadge.TextColor3 = Palette.Text
	DrawerSegRow.BackgroundColor3 = Palette.Surface
	DrawerSegStroke.Color = Palette.Border
	DrawerSearchFrame.BackgroundColor3 = Palette.SurfaceAlt
	DrawerSearchStroke.Color = Palette.Border
	DrawerSearchBox.PlaceholderColor3 = Palette.Muted
	DrawerSearchBox.TextColor3 = Palette.Text
	syncDrawerCategoryVisual()
end)

function setCosmeticsDrawerOpen(wantOpen)
	if CosmeticsDrawerOpen == wantOpen then return end
	CosmeticsDrawerOpen = wantOpen

	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local mainW = RootWindow.AbsoluteSize.X > 0 and RootWindow.AbsoluteSize.X or 504
	local mainH = RootWindow.AbsoluteSize.Y > 0 and RootWindow.AbsoluteSize.Y or 350
	local drawerW = math.clamp(math.floor(vp.X * 0.34), 270, 336)
	local gap = 10

	if wantOpen then
		savedRootPosBeforeDrawer = RootWindow.Position
		local totalW = mainW + gap + drawerW
		local leftX = math.max(12, math.floor((vp.X - totalW) * 0.5))
		local centerY = math.floor((vp.Y - mainH) * 0.5)

		tw(RootWindow, 0.34, {
			Position = UDim2.new(0, leftX, 0, centerY)
		}, Enum.EasingStyle.Quint)

		CosmeticsDrawer.Size = UDim2.new(0, drawerW, 0, mainH)
		CosmeticsDrawer.Position = UDim2.new(0, leftX + mainW - 28, 0, centerY)
		DrawerScale.Scale = 0.94
		CosmeticsDrawer.Visible = true

		tw(CosmeticsDrawer, 0.36, {
			Position = UDim2.new(0, leftX + mainW + gap, 0, centerY)
		}, Enum.EasingStyle.Quint)
		tw(DrawerScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back)

		refreshCosmeticsDrawerList()
		if not PreviewEntry then
			local initialList = (CosmeticsActiveTab == "Hammers") and SkinChanger.Hammers or SkinChanger.Gems
			if initialList[1] then
				LoadModelInto3DViewport(initialList[1])
			end
		end
	else
		local curRootPos = RootWindow.Position
		tw(CosmeticsDrawer, 0.26, {
			Position = UDim2.new(0, curRootPos.X.Offset + mainW - 24, 0, curRootPos.Y.Offset)
		}, Enum.EasingStyle.Quad)
		tw(DrawerScale, 0.24, { Scale = 0.92 })

		if savedRootPosBeforeDrawer then
			tw(RootWindow, 0.32, { Position = savedRootPosBeforeDrawer }, Enum.EasingStyle.Quint)
		end

		task.delay(0.26, function()
			if not CosmeticsDrawerOpen and CosmeticsDrawer then
				CosmeticsDrawer.Visible = false
			end
		end)
	end
end

DrawerCloseBtn.Activated:Connect(function()
	setCosmeticsDrawerOpen(false)
end)

addActionCard(CosmeticsPage, "Cosmetics", "3D Cosmetics Studio", "Abrir painel lateral 3D de Marretas & Gems", "ABRIR 3D", "box", Palette.Accent, function()
	setCosmeticsDrawerOpen(true)
end)

addActionCard(CosmeticsPage, "Cosmetics", "Marretas 3D", "Visualizar e equipar marretas no painel 3D", "MARRETAS", "hammer", Palette.OnColor, function()
	CosmeticsActiveTab = "Hammers"
	setCosmeticsDrawerOpen(true)
	refreshCosmeticsDrawerList()
	if SkinChanger.Hammers[1] then
		LoadModelInto3DViewport(SkinChanger.Hammers[1])
	end
end)

addActionCard(CosmeticsPage, "Cosmetics", "Gems 3D", "Visualizar e equipar gems no painel 3D", "GEMS", "gem", Palette.CyanColor, function()
	CosmeticsActiveTab = "Gems"
	setCosmeticsDrawerOpen(true)
	refreshCosmeticsDrawerList()
	if SkinChanger.Gems[1] then
		LoadModelInto3DViewport(SkinChanger.Gems[1])
	end
end)
mark(17)

local ActiveTrollMode = nil
local TrollAttachConn = nil

local function resetTrollPose(char)
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Sit = false
		hum.PlatformStand = false
	end
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	if torso then
		local rs = torso:FindFirstChild("Right Shoulder")
		local ls = torso:FindFirstChild("Left Shoulder")
		if rs and rs:IsA("Motor6D") then
			rs.C0 = CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0)
		end
		if ls and ls:IsA("Motor6D") then
			ls.C0 = CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0)
		end
	end
	restoreCharacterCollision()
end

local function stopTrollAttachMode()
	ActiveTrollMode = nil
	if TrollAttachConn then
		TrollAttachConn:Disconnect()
		TrollAttachConn = nil
	end
	resetTrollPose(LocalPlayer.Character)
end

local refreshTrollModeButtons

local function toggleTrollAttachMode(modeName)
	if ActiveTrollMode == modeName then
		stopTrollAttachMode()
		if refreshTrollModeButtons then refreshTrollModeButtons() end
		Notify("Troll Pose", modeName .. " desativado.", 2, "smile", Palette.Muted)
		return
	end

	stopTrollAttachMode()

	local targetPlr = State.SelectedFlingPlayer
	if not targetPlr or not targetPlr.Parent then
		local beast = GetBeast()
		if beast and beast ~= LocalPlayer then
			targetPlr = beast
			State.SelectedFlingPlayer = beast
			emitStateChanged("SelectedFlingPlayer")
		else
			if refreshTrollModeButtons then refreshTrollModeButtons() end
			Notify("Troll", "Selecione um alvo no dropdown acima!", 2.4, "alert-circle", Palette.DangerColor)
			return
		end
	end

	ActiveTrollMode = modeName
	if refreshTrollModeButtons then refreshTrollModeButtons() end
	Notify("Troll Ativo", modeName .. " em " .. targetPlr.Name, 2.2, "smile", Palette.Accent)

	local angle = 0
	TrollAttachConn = RunService.Heartbeat:Connect(function(dt)
		if not alive or not ActiveTrollMode then
			stopTrollAttachMode()
			if refreshTrollModeButtons then refreshTrollModeButtons() end
			return
		end

		local curTarget = State.SelectedFlingPlayer
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local tChar = curTarget and curTarget.Character
		local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
		local tHead = tChar and tChar:FindFirstChild("Head")

		if not (hrp and hum and tHrp) then
			stopTrollAttachMode()
			if refreshTrollModeButtons then refreshTrollModeButtons() end
			return
		end

		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end

		if ActiveTrollMode == "Sit on Head" then
			hum.Sit = true
			local ref = tHead and tHead.CFrame or (tHrp.CFrame * CFrame.new(0, 1.5, 0))
			hrp.CFrame = ref * CFrame.new(0, 1.65, 0)

		elseif ActiveTrollMode == "Backpack" then
			hum.Sit = true
			hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0.2, 1.15)

		elseif ActiveTrollMode == "Inverted T-Pose" then
			hum.PlatformStand = true
			angle += dt * 3.2
			local ref = tHead and tHead.CFrame or (tHrp.CFrame * CFrame.new(0, 1.5, 0))
			hrp.CFrame = ref * CFrame.new(0, 3.1, 0) * CFrame.Angles(math.pi, angle, 0)
			local torso = char:FindFirstChild("Torso")
			if torso then
				local rs = torso:FindFirstChild("Right Shoulder")
				local ls = torso:FindFirstChild("Left Shoulder")
				if rs and rs:IsA("Motor6D") then
					rs.C0 = CFrame.new(1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
				end
				if ls and ls:IsA("Motor6D") then
					ls.C0 = CFrame.new(-1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(-90))
				end
			end

		elseif ActiveTrollMode == "Face Cling" then
			hum.PlatformStand = true
			hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0.35, -1.1) * CFrame.Angles(0, math.pi, 0)

		elseif ActiveTrollMode == "Orbit" then
			hum.PlatformStand = false
			angle += dt * 6.0
			local radius = 3.5
			local offset = Vector3.new(math.cos(angle) * radius, 0.5, math.sin(angle) * radius)
			hrp.CFrame = CFrame.lookAt(tHrp.Position + offset, tHrp.Position)
		end
	end)
end

addFlingDropdownCard(TrollPage, "Troll")

addActionCard(TrollPage, "Troll", "Fling All Players", "Arremessar todos os jogadores em sequência", "FLING ALL", "flame", Palette.DangerColor, function()
	if State.IsFlinging then
		Notify("Fling All", "Já existe um fling em andamento!", 2.2, "alert-circle", Palette.DangerColor)
		return
	end
	stopTrollAttachMode()
	if refreshTrollModeButtons then refreshTrollModeButtons() end
	Notify("Fling All", "Arremessando todos os jogadores...", 2.4, "flame", Palette.DangerColor)
	task.spawn(function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if not alive then break end
			if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
				FlingTargetPlayer(plr)
				task.wait(0.25)
			end
		end
	end)
end)

do
	local AttachCard = Instance.new("Frame")
	AttachCard.Size = UDim2.new(1, 0, 0, 126)
	AttachCard.BackgroundColor3 = Palette.Surface
	AttachCard.BorderSizePixel = 0
	AttachCard.Parent = TrollPage
	Instance.new("UICorner", AttachCard).CornerRadius = UDim.new(0, 5)

	local AttachStroke = Instance.new("UIStroke")
	AttachStroke.Color = Palette.Border
	AttachStroke.Thickness = 1
	AttachStroke.Parent = AttachCard

	local AttachTitle = Instance.new("TextLabel")
	AttachTitle.Size = UDim2.new(1, -20, 0, 18)
	AttachTitle.Position = UDim2.new(0, 10, 0, 8)
	AttachTitle.BackgroundTransparency = 1
	AttachTitle.Font = FONT_MAIN
	AttachTitle.Text = "Attach & Pose no Alvo"
	AttachTitle.TextColor3 = Palette.Text
	AttachTitle.TextSize = 13
	AttachTitle.TextXAlignment = Enum.TextXAlignment.Left
	AttachTitle.Parent = AttachCard

	local AttachSub = Instance.new("TextLabel")
	AttachSub.Size = UDim2.new(1, -20, 0, 14)
	AttachSub.Position = UDim2.new(0, 10, 0, 26)
	AttachSub.BackgroundTransparency = 1
	AttachSub.Font = FONT_BODY
	AttachSub.Text = "Toque no modo para grudar/desgrudar do jogador selecionado"
	AttachSub.TextColor3 = Palette.Muted
	AttachSub.TextSize = 10
	AttachSub.TextXAlignment = Enum.TextXAlignment.Left
	AttachSub.TextTruncate = Enum.TextTruncate.AtEnd
	AttachSub.Parent = AttachCard

	local GridHolder = Instance.new("Frame")
	GridHolder.Size = UDim2.new(1, -20, 0, 74)
	GridHolder.Position = UDim2.new(0, 10, 0, 44)
	GridHolder.BackgroundTransparency = 1
	GridHolder.Parent = AttachCard

	local GridLayout = Instance.new("UIGridLayout")
	GridLayout.CellSize = UDim2.new(0.485, 0, 0, 22)
	GridLayout.CellPadding = UDim2.new(0.03, 0, 0, 4)
	GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	GridLayout.Parent = GridHolder

	local trollModes = { "Sit on Head", "Backpack", "Inverted T-Pose", "Face Cling", "Orbit" }
	local modeRefs = {}

	refreshTrollModeButtons = function()
		for mName, ref in pairs(modeRefs) do
			local active = (ActiveTrollMode == mName)
			ref.btn.BackgroundColor3 = active and Palette.Accent or Palette.SurfaceAlt
			ref.btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Palette.Text
			ref.stroke.Color = active and Palette.AccentGlow or Palette.Border
		end
	end

	for idx, mName in ipairs(trollModes) do
		local mBtn = Instance.new("TextButton")
		mBtn.BackgroundColor3 = Palette.SurfaceAlt
		mBtn.BorderSizePixel = 0
		mBtn.Font = FONT_MAIN
		mBtn.Text = mName
		mBtn.TextColor3 = Palette.Text
		mBtn.TextSize = 11
		mBtn.AutoButtonColor = false
		mBtn.LayoutOrder = idx
		mBtn.Parent = GridHolder
		Instance.new("UICorner", mBtn).CornerRadius = UDim.new(0, 4)

		local mStroke = Instance.new("UIStroke")
		mStroke.Color = Palette.Border
		mStroke.Thickness = 1
		mStroke.Parent = mBtn

		modeRefs[mName] = { btn = mBtn, stroke = mStroke }

		mBtn.Activated:Connect(function()
			toggleTrollAttachMode(mName)
		end)
	end

	bindTheme(function()
		AttachCard.BackgroundColor3 = Palette.Surface
		AttachStroke.Color = Palette.Border
		AttachTitle.TextColor3 = Palette.Text
		AttachSub.TextColor3 = Palette.Muted
		if refreshTrollModeButtons then refreshTrollModeButtons() end
	end)
end

do
	local ThemeSelectorCard = Instance.new("Frame")
	ThemeSelectorCard.Size = UDim2.new(1, 0, 0, 74)
	ThemeSelectorCard.BackgroundColor3 = Palette.Surface
	ThemeSelectorCard.BorderSizePixel = 0
	ThemeSelectorCard.Parent = MiscPage
	Instance.new("UICorner", ThemeSelectorCard).CornerRadius = UDim.new(0, 5)

	local ThemeCardStroke = Instance.new("UIStroke")
	ThemeCardStroke.Color = Palette.Border
	ThemeCardStroke.Thickness = 1
	ThemeCardStroke.Parent = ThemeSelectorCard

	local ThemeTitle = Instance.new("TextLabel")
	ThemeTitle.Size = UDim2.new(1, -20, 0, 18)
	ThemeTitle.Position = UDim2.new(0, 10, 0, 8)
	ThemeTitle.BackgroundTransparency = 1
	ThemeTitle.Font = FONT_MAIN
	ThemeTitle.Text = "Temas da Interface"
	ThemeTitle.TextColor3 = Palette.Text
	ThemeTitle.TextSize = 13
	ThemeTitle.TextXAlignment = Enum.TextXAlignment.Left
	ThemeTitle.Parent = ThemeSelectorCard

	local SwatchRow = Instance.new("Frame")
	SwatchRow.Size = UDim2.new(1, -20, 0, 32)
	SwatchRow.Position = UDim2.new(0, 10, 0, 32)
	SwatchRow.BackgroundTransparency = 1
	SwatchRow.Parent = ThemeSelectorCard

	local SwatchLayout = Instance.new("UIListLayout")
	SwatchLayout.FillDirection = Enum.FillDirection.Horizontal
	SwatchLayout.Padding = UDim.new(0, 6)
	SwatchLayout.SortOrder = Enum.SortOrder.LayoutOrder
	SwatchLayout.Parent = SwatchRow

	local swatchRefs = {}
	for idx, tName in ipairs(ThemeOrder) do
		local tData = Themes[tName]
		local swBtn = Instance.new("TextButton")
		swBtn.Size = UDim2.new(0.185, 0, 1, 0)
		swBtn.BackgroundColor3 = tData.SurfaceAlt
		swBtn.BorderSizePixel = 0
		swBtn.Text = tName
		swBtn.Font = FONT_MAIN
		swBtn.TextSize = 10
		swBtn.TextColor3 = tData.Text
		swBtn.AutoButtonColor = false
		swBtn.LayoutOrder = idx
		swBtn.Parent = SwatchRow
		Instance.new("UICorner", swBtn).CornerRadius = UDim.new(0, 4)

		local swStroke = Instance.new("UIStroke")
		swStroke.Color = tData.Accent
		swStroke.Thickness = (State.ThemeName == tName) and 1.8 or 1
		swStroke.Transparency = (State.ThemeName == tName) and 0 or 0.65
		swStroke.Parent = swBtn

		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(1, 0, 0, 3)
		dot.Position = UDim2.new(0, 0, 1, -3)
		dot.BackgroundColor3 = tData.Accent
		dot.BorderSizePixel = 0
		dot.Parent = swBtn

		swatchRefs[tName] = swStroke
		swBtn.Activated:Connect(function()
			ApplyTheme(tName)
			Notify("Tema: " .. tName, "Tema aplicado!", 2, "palette", Palette.Accent)
		end)
	end

	bindTheme(function()
		ThemeSelectorCard.BackgroundColor3 = Palette.Surface
		ThemeCardStroke.Color = Palette.Border
		ThemeTitle.TextColor3 = Palette.Text
		for tName, st in pairs(swatchRefs) do
			local active = (State.ThemeName == tName)
			st.Thickness = active and 1.8 or 1
			st.Transparency = active and 0 or 0.65
		end
	end)
end

local CustomHotbarGui = Instance.new("ScreenGui")
CustomHotbarGui.Name = "CullinansCustomHotbar"
CustomHotbarGui.ResetOnSpawn = false
CustomHotbarGui.DisplayOrder = 40
CustomHotbarGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(CustomHotbarGui)

local HotbarHolder = Instance.new("Frame")
HotbarHolder.Name = "HotbarHolder"
HotbarHolder.AnchorPoint = Vector2.new(0.5, 1)
HotbarHolder.Position = UDim2.new(0.5, 0, 1, -14)
HotbarHolder.Size = UDim2.new(0, 74, 0, 68)
HotbarHolder.BackgroundTransparency = 1
HotbarHolder.Visible = false
HotbarHolder.Parent = CustomHotbarGui

local HotbarLayout = Instance.new("UIListLayout")
HotbarLayout.FillDirection = Enum.FillDirection.Horizontal
HotbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HotbarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
HotbarLayout.Padding = UDim.new(0, 8)
HotbarLayout.SortOrder = Enum.SortOrder.LayoutOrder
HotbarLayout.Parent = HotbarHolder

local hotbarConns = {}
local function clearHotbarConns()
	for _, c in ipairs(hotbarConns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(hotbarConns)
end

local function setDefaultBackpackEnabled(enabled)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, enabled)
	end)
end

local function getFriendlyToolName(toolName)
	local low = (toolName or ""):lower()
	if low == "hammer" then
		return "MARRETA"
	end
	return (toolName or "ITEM"):upper()
end

local rebuildCustomHotbar
rebuildCustomHotbar = function()
	if not alive then return end
	if not State.CustomBackpack then
		HotbarHolder.Visible = false
		setDefaultBackpackEnabled(true)
		return
	end

	setDefaultBackpackEnabled(false)

	for _, child in ipairs(HotbarHolder:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local char = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tools = {}
	local seen = {}

	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") and not seen[item] then
				seen[item] = true
				table.insert(tools, item)
			end
		end
	end
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") and not seen[item] then
				seen[item] = true
				table.insert(tools, item)
			end
		end
	end

	if #tools == 0 then
		HotbarHolder.Visible = false
		return
	end

	HotbarHolder.Visible = true
	HotbarHolder.Size = UDim2.new(0, (#tools * 68) + ((#tools - 1) * 8), 0, 68)

	for idx, tool in ipairs(tools) do
		local equipped = (char ~= nil and tool.Parent == char)
		local isHammer = (tool.Name:lower() == "hammer")

		local SlotBtn = Instance.new("TextButton")
		SlotBtn.Name = "Slot_" .. tostring(idx)
		SlotBtn.Size = UDim2.new(0, 68, 0, 68)
		SlotBtn.BackgroundColor3 = equipped and Palette.SurfaceAlt or Palette.Surface
		SlotBtn.BackgroundTransparency = 0.06
		SlotBtn.BorderSizePixel = 0
		SlotBtn.Text = ""
		SlotBtn.AutoButtonColor = false
		SlotBtn.LayoutOrder = idx
		SlotBtn.Parent = HotbarHolder
		Instance.new("UICorner", SlotBtn).CornerRadius = UDim.new(0, 10)

		local SlotStroke = Instance.new("UIStroke")
		SlotStroke.Color = equipped and Palette.Accent or Palette.Border
		SlotStroke.Thickness = equipped and 2 or 1.2
		SlotStroke.Transparency = equipped and 0.05 or 0.25
		SlotStroke.Parent = SlotBtn

		local TopGlow = Instance.new("Frame")
		TopGlow.AnchorPoint = Vector2.new(0.5, 0)
		TopGlow.Position = UDim2.new(0.5, 0, 0, 0)
		TopGlow.Size = UDim2.new(equipped and 0.65 or 0, 0, 0, 2.5)
		TopGlow.BackgroundColor3 = Palette.Accent
		TopGlow.BorderSizePixel = 0
		TopGlow.Parent = SlotBtn
		Instance.new("UICorner", TopGlow).CornerRadius = UDim.new(1, 0)

		local KeyTag = Instance.new("TextLabel")
		KeyTag.Size = UDim2.new(0, 16, 0, 16)
		KeyTag.Position = UDim2.new(0, 5, 0, 4)
		KeyTag.BackgroundColor3 = equipped and Palette.Accent or Palette.Track
		KeyTag.BorderSizePixel = 0
		KeyTag.Font = FONT_MAIN
		KeyTag.Text = tostring(idx)
		KeyTag.TextSize = 10
		KeyTag.TextColor3 = equipped and Color3.fromRGB(255, 255, 255) or Palette.Muted
		KeyTag.Parent = SlotBtn
		Instance.new("UICorner", KeyTag).CornerRadius = UDim.new(0, 4)

		if tool.TextureId and tool.TextureId ~= "" then
			local ToolImg = Instance.new("ImageLabel")
			ToolImg.AnchorPoint = Vector2.new(0.5, 0.5)
			ToolImg.Position = UDim2.new(0.5, 0, 0.44, 0)
			ToolImg.Size = UDim2.new(0, 34, 0, 34)
			ToolImg.BackgroundTransparency = 1
			ToolImg.Image = tool.TextureId
			ToolImg.ScaleType = Enum.ScaleType.Fit
			ToolImg.Parent = SlotBtn
		else
			local FallbackIc = Instance.new("ImageLabel")
			FallbackIc.AnchorPoint = Vector2.new(0.5, 0.5)
			FallbackIc.Position = UDim2.new(0.5, 0, 0.44, 0)
			FallbackIc.Size = UDim2.new(0, 26, 0, 26)
			FallbackIc.Parent = SlotBtn
			setLucideIcon(FallbackIc, isHammer and "hammer" or "backpack", 48, equipped and Palette.AccentGlow or Palette.Text)
		end

		local NameLbl = Instance.new("TextLabel")
		NameLbl.AnchorPoint = Vector2.new(0.5, 1)
		NameLbl.Position = UDim2.new(0.5, 0, 1, -5)
		NameLbl.Size = UDim2.new(1, -8, 0, 13)
		NameLbl.BackgroundTransparency = 1
		NameLbl.Font = FONT_MAIN
		NameLbl.Text = getFriendlyToolName(tool.Name)
		NameLbl.TextSize = 9
		NameLbl.TextColor3 = equipped and Palette.Text or Palette.Muted
		NameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		NameLbl.Parent = SlotBtn

		local slotScale = Instance.new("UIScale")
		slotScale.Scale = equipped and 1.04 or 1.0
		slotScale.Parent = SlotBtn

		SlotBtn.Activated:Connect(function()
			local curChar = LocalPlayer.Character
			local hum = curChar and curChar:FindFirstChildOfClass("Humanoid")
			if not (curChar and hum and tool and tool.Parent) then return end
			tw(slotScale, 0.08, { Scale = 0.92 })
			task.delay(0.08, function()
				if slotScale and slotScale.Parent then
					tw(slotScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
				end
			end)
			if tool.Parent == curChar then
				hum:UnequipTools()
			else
				pcall(function() hum:EquipTool(tool) end)
			end
		end)
	end
end

local function bindInventoryWatchers()
	clearHotbarConns()
	local function watchContainer(container)
		if not container then return end
		table.insert(hotbarConns, container.ChildAdded:Connect(function(child)
			if child:IsA("Tool") then
				task.defer(rebuildCustomHotbar)
			end
		end))
		table.insert(hotbarConns, container.ChildRemoved:Connect(function(child)
			if child:IsA("Tool") then
				task.defer(rebuildCustomHotbar)
			end
		end))
	end
	watchContainer(LocalPlayer.Character)
	watchContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
	table.insert(hotbarConns, LocalPlayer.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then
			watchContainer(child)
			task.defer(rebuildCustomHotbar)
		end
	end))
	table.insert(hotbarConns, LocalPlayer.CharacterAdded:Connect(function(newChar)
		task.wait(0.15)
		watchContainer(newChar)
		watchContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
		rebuildCustomHotbar()
	end))
	rebuildCustomHotbar()
end

bindTheme(function()
	if rebuildCustomHotbar then
		rebuildCustomHotbar()
	end
end)

bindInventoryWatchers()
mark(18)

addOnOffCard(MiscPage, "Misc", "Custom Hammer Slot", "Substitui o botão da marreta por slot moderno", "hammer", "CustomBackpack", function(on)
	if on then
		rebuildCustomHotbar()
	else
		HotbarHolder.Visible = false
		setDefaultBackpackEnabled(true)
	end
end)

addOnOffCard(MiscPage, "Misc", "Anti-Spectator", "Bloqueia jogadores de espectar você", "eye-off", "AntiSpectator")
addOnOffCard(MiscPage, "Misc", "Noclip", "Atravessar paredes e portas", "ghost", "Noclip", function(on)
	if not on then
		restoreCharacterCollision()
	end
end)

addOnOffCard(MiscPage, "Misc", "Infinite Jump", "Pular infinitamente no ar", "feather", "InfiniteJump")
addOnOffCard(MiscPage, "Misc", "Wallhop", "Pular facilmente escalando paredes", "arrow-up-right", "Wallhop")

if State.ShiftLock then
	State.ShiftLockBtnVisible = true
end

local ShiftLockQuickBtn = Instance.new("TextButton")
ShiftLockQuickBtn.Name = "ShiftLockQuickBtn"
ShiftLockQuickBtn.Size = UDim2.new(0, 46, 0, 46)
ShiftLockQuickBtn.Position = UDim2.new(1, -74, 0.5, 42)
ShiftLockQuickBtn.BackgroundColor3 = Palette.Surface
ShiftLockQuickBtn.BorderSizePixel = 0
ShiftLockQuickBtn.Text = ""
ShiftLockQuickBtn.AutoButtonColor = false
ShiftLockQuickBtn.Visible = State.ShiftLockBtnVisible
ShiftLockQuickBtn.ZIndex = 25
ShiftLockQuickBtn.Parent = ScreenGui
Instance.new("UICorner", ShiftLockQuickBtn).CornerRadius = UDim.new(0, 6)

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
	ShiftLockQuickBtn.BackgroundColor3 = Palette.Surface
	local col = enabled and Palette.OnColor or Palette.Muted
	ShiftLockStroke.Color = col
	setLucideIcon(ShiftLockQuickIcon, "crosshair", 48, col)
end

bindTheme(function()
	updateShiftLockButtonVisual(State.ShiftLock)
end)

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
						Notify("ShiftLock", State.ShiftLock and "Ativado." or "Desativado.", 2, "crosshair", State.ShiftLock and Palette.OnColor or Palette.Muted)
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

addOnOffCard(MiscPage, "Misc", "ShiftLock", "Trava de câmera no ombro para mobile", "crosshair", "ShiftLock", function(on)
	if on then
		State.ShiftLockBtnVisible = true
		SaveConfig()
	end
	applyShiftLockState(on)
end)

addOnOffCard(MiscPage, "Misc", "Third Person", "Desbloquear câmera em terceira pessoa", "camera", "ThirdPerson", function(on)
	if not on and not State.ShiftLock then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end)

addActionCard(MiscPage, "Misc", "YouTube • @cullinansscripts", "Copiar link do canal", "COPIAR", "youtube", Palette.DangerColor, function()
	local link = "https://youtube.com/@cullinansscripts?si=ykGEP0qgr-sPwiGZ"
	if type(setclipboard) == "function" then
		pcall(setclipboard, link)
	end
	Notify("YouTube Copiado", "Link de @cullinansscripts copiado!", 3, "youtube", Palette.DangerColor)
end)

addActionCard(MiscPage, "Misc", "Rejoin", "Reconectar ao servidor atual", "REJOIN", "refresh-cw", Palette.Accent, function()
	Notify("Rejoin", "Reconectando ao servidor...", 2.5, "refresh-cw", Palette.Accent)
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
end)

addActionCard(MiscPage, "Misc", "Server Hop", "Trocar para outro servidor público", "HOP", "shuffle", Palette.OnColor, ServerHop)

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
		EmptyCard.Size = UDim2.new(1, 0, 0, 56)
		EmptyCard.BackgroundColor3 = Palette.Surface
		EmptyCard.BorderSizePixel = 0
		EmptyCard.Parent = SearchResultsScroll
		Instance.new("UICorner", EmptyCard).CornerRadius = UDim.new(0, 5)

		local EmptyLbl = Instance.new("TextLabel")
		EmptyLbl.Size = UDim2.new(1, -20, 1, 0)
		EmptyLbl.Position = UDim2.new(0, 10, 0, 0)
		EmptyLbl.BackgroundTransparency = 1
		EmptyLbl.Font = FONT_BODY
		EmptyLbl.Text = 'Nenhum resultado para "' .. rawQuery .. '"'
		EmptyLbl.TextColor3 = Palette.Muted
		EmptyLbl.TextSize = 12
		EmptyLbl.TextWrapped = true
		EmptyLbl.Parent = EmptyCard
		return
	end

	for _, feat in ipairs(matches) do
		feat.render(SearchResultsScroll)
	end
end

SearchBox.Focused:Connect(function()
	tw(SearchBarStroke, 0.16, { Color = Palette.Accent })
	setLucideIcon(SearchIcon, "search", 48, Palette.Accent)
end)

SearchBox.FocusLost:Connect(function()
	tw(SearchBarStroke, 0.16, { Color = Palette.Border })
	setLucideIcon(SearchIcon, "search", 48, Palette.Muted)
end)

SearchBox:GetPropertyChangedSignal("Text"):Connect(updateSearchResults)

ClearSearchBtn.Activated:Connect(function()
	SearchBox.Text = ""
	updateSearchResults()
end)

updateSearchResults()
selectTab(1)
mark(19)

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
ConfirmOverlay.BackgroundTransparency = 0.25
ConfirmOverlay.BorderSizePixel = 0
ConfirmOverlay.Visible = false
ConfirmOverlay.ZIndex = 50
ConfirmOverlay.Parent = MainFrame

local ConfirmCard = Instance.new("Frame")
ConfirmCard.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmCard.Position = UDim2.new(0.5, 0, 0.5, 0)
ConfirmCard.Size = UDim2.new(0, 286, 0, 148)
ConfirmCard.BackgroundColor3 = Palette.Surface
ConfirmCard.BorderSizePixel = 0
ConfirmCard.ZIndex = 51
ConfirmCard.Parent = ConfirmOverlay
Instance.new("UICorner", ConfirmCard).CornerRadius = UDim.new(0, 6)

local ConfirmStroke = Instance.new("UIStroke")
ConfirmStroke.Color = Palette.Border
ConfirmStroke.Thickness = 1.2
ConfirmStroke.Parent = ConfirmCard

local ConfirmScale = Instance.new("UIScale")
ConfirmScale.Scale = 0.9
ConfirmScale.Parent = ConfirmCard

local ConfirmIcon = Instance.new("ImageLabel")
ConfirmIcon.Size = UDim2.new(0, 24, 0, 24)
ConfirmIcon.AnchorPoint = Vector2.new(0.5, 0)
ConfirmIcon.Position = UDim2.new(0.5, 0, 0, 14)
ConfirmIcon.ZIndex = 52
ConfirmIcon.Parent = ConfirmCard
setLucideIcon(ConfirmIcon, "power", 48, Palette.DangerColor)

local ConfirmTitle = Instance.new("TextLabel")
ConfirmTitle.Size = UDim2.new(1, -24, 0, 20)
ConfirmTitle.Position = UDim2.new(0, 12, 0, 44)
ConfirmTitle.BackgroundTransparency = 1
ConfirmTitle.Font = FONT_MAIN
ConfirmTitle.Text = "Fechar Script?"
ConfirmTitle.TextColor3 = Palette.Text
ConfirmTitle.TextSize = 15
ConfirmTitle.ZIndex = 52
ConfirmTitle.Parent = ConfirmCard

local ConfirmDesc = Instance.new("TextLabel")
ConfirmDesc.Size = UDim2.new(1, -24, 0, 18)
ConfirmDesc.Position = UDim2.new(0, 12, 0, 66)
ConfirmDesc.BackgroundTransparency = 1
ConfirmDesc.Font = FONT_BODY
ConfirmDesc.Text = "Deseja encerrar o Cullinans FTF agora?"
ConfirmDesc.TextColor3 = Palette.Muted
ConfirmDesc.TextSize = 12
ConfirmDesc.ZIndex = 52
ConfirmDesc.Parent = ConfirmCard

local YesBtn = Instance.new("TextButton")
YesBtn.Size = UDim2.new(0.5, -16, 0, 32)
YesBtn.Position = UDim2.new(0, 12, 1, -44)
YesBtn.BackgroundColor3 = Palette.DangerColor
YesBtn.BorderSizePixel = 0
YesBtn.Font = FONT_MAIN
YesBtn.Text = "Sim"
YesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
YesBtn.TextSize = 13
YesBtn.AutoButtonColor = false
YesBtn.ZIndex = 52
YesBtn.Parent = ConfirmCard
Instance.new("UICorner", YesBtn).CornerRadius = UDim.new(0, 4)

local NoBtn = Instance.new("TextButton")
NoBtn.Size = UDim2.new(0.5, -16, 0, 32)
NoBtn.Position = UDim2.new(0.5, 4, 1, -44)
NoBtn.BackgroundColor3 = Palette.Track
NoBtn.BorderSizePixel = 0
NoBtn.Font = FONT_MAIN
NoBtn.Text = "Não"
NoBtn.TextColor3 = Palette.Text
NoBtn.TextSize = 13
NoBtn.AutoButtonColor = false
NoBtn.ZIndex = 52
NoBtn.Parent = ConfirmCard
Instance.new("UICorner", NoBtn).CornerRadius = UDim.new(0, 4)

bindTheme(function()
	ConfirmOverlay.BackgroundColor3 = Palette.Bg
	ConfirmCard.BackgroundColor3 = Palette.Surface
	ConfirmStroke.Color = Palette.Border
	ConfirmTitle.TextColor3 = Palette.Text
	ConfirmDesc.TextColor3 = Palette.Muted
	NoBtn.BackgroundColor3 = Palette.Track
	NoBtn.TextColor3 = Palette.Text
end)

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
			targetFrame.Position = newPos
		end
	end)
end

makeDraggable(Header, RootWindow)
makeDraggable(MiniBtn, MiniBtn, function()
	if RootWindow.Visible then
		if CosmeticsDrawerOpen then
			setCosmeticsDrawerOpen(false)
		end
		tw(MainScale, 0.16, { Scale = 0.88 })
		task.delay(0.14, function()
			RootWindow.Visible = false
		end)
	else
		RootWindow.Visible = true
		MainScale.Scale = 0.88
		tw(MainScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end)

MinBtn.Activated:Connect(function()
	if CosmeticsDrawerOpen then
		setCosmeticsDrawerOpen(false)
	end
	tw(MainScale, 0.16, { Scale = 0.88 })
	task.delay(0.14, function()
		RootWindow.Visible = false
	end)
end)

local cleanup = function()
	alive = false
	State.IsFlinging = false
	State.IsSaving = false
	if stopTrollAttachMode then
		pcall(stopTrollAttachMode)
	end
	pcall(function() SetBeastCrawlState(false) end)
	pcall(function() applyNoFogState(false) end)
	Lighting.Brightness = DefaultLighting.Brightness
	Lighting.ClockTime = DefaultLighting.ClockTime
	Lighting.FogStart = DefaultLighting.FogStart
	Lighting.FogEnd = DefaultLighting.FogEnd
	Lighting.GlobalShadows = DefaultLighting.GlobalShadows
	Lighting.Ambient = DefaultLighting.Ambient
	pcall(restoreLocalCamera)
	pcall(restoreCharacterCollision)
	local char = LocalPlayer.Character
	if char then
		pcall(function() SetCharacterStealthVisual(char, false) end)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = 16
			hum.AutoRotate = true
			hum.CameraOffset = Vector3.zero
		end
	end
	if not State.ThirdPerson and not State.ShiftLock then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
	pcall(function() noclipConn:Disconnect() end)
	pcall(function() jumpConn:Disconnect() end)
	pcall(function() mainLoopConn:Disconnect() end)
	pcall(function() idleConn:Disconnect() end)
	pcall(function() viewportSpinConn:Disconnect() end)
	pcall(function() skinCharConn:Disconnect() end)
	if CosmeticsDrawer then
		pcall(function() CosmeticsDrawer:Destroy() end)
	end
	clearHotbarConns()
	setDefaultBackpackEnabled(true)
	if CustomHotbarGui then
		pcall(function() CustomHotbarGui:Destroy() end)
	end
	if CrawlHudGui then
		pcall(function() CrawlHudGui:Destroy() end)
	end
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
	tw(ConfirmScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end)

NoBtn.Activated:Connect(function()
	tw(ConfirmScale, 0.14, { Scale = 0.88 })
	task.delay(0.14, function()
		ConfirmOverlay.Visible = false
	end)
end)

YesBtn.Activated:Connect(function()
	cleanup()
end)

local function revealMainUI()
	if not (alive and RootWindow) then return end
	local targetPos = RootWindow.Position
	RootWindow.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 22)
	MainScale.Scale = 0.86
	RootWindow.Visible = true

	local savedStates = {}
	for _, obj in ipairs(MainFrame:GetDescendants()) do
		if obj:IsA("GuiObject") and obj.BackgroundTransparency < 1 then
			savedStates[obj] = { bg = obj.BackgroundTransparency }
			obj.BackgroundTransparency = 1
		end
		if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
			savedStates[obj] = savedStates[obj] or {}
			savedStates[obj].txt = obj.TextTransparency
			obj.TextTransparency = 1
		elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
			savedStates[obj] = savedStates[obj] or {}
			savedStates[obj].img = obj.ImageTransparency
			obj.ImageTransparency = 1
		elseif obj:IsA("UIStroke") then
			savedStates[obj] = savedStates[obj] or {}
			savedStates[obj].str = obj.Transparency
			obj.Transparency = 1
		end
	end

	local mainBgTarget = MainFrame.BackgroundTransparency
	MainFrame.BackgroundTransparency = 1
	local mainStrokeTarget = MainStroke.Transparency
	MainStroke.Transparency = 1

	tw(MainScale, 0.48, { Scale = 1 }, Enum.EasingStyle.Back)
	tw(RootWindow, 0.45, { Position = targetPos }, Enum.EasingStyle.Quint)
	tw(MainFrame, 0.38, { BackgroundTransparency = mainBgTarget })
	tw(MainStroke, 0.38, { Transparency = mainStrokeTarget })

	for obj, orig in pairs(savedStates) do
		if obj and obj.Parent then
			local props = {}
			if orig.bg ~= nil then props.BackgroundTransparency = orig.bg end
			if orig.txt ~= nil then props.TextTransparency = orig.txt end
			if orig.img ~= nil then props.ImageTransparency = orig.img end
			if orig.str ~= nil then props.Transparency = orig.str end
			tw(obj, 0.38, props)
		end
	end

	local miniScale = MiniBtn:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", MiniBtn)
	miniScale.Scale = 0.6
	MiniBtn.ImageTransparency = 1
	MiniBtn.BackgroundTransparency = 1
	MiniBtn.Visible = true
	tw(miniScale, 0.42, { Scale = 1 }, Enum.EasingStyle.Back)
	tw(MiniBtn, 0.35, { ImageTransparency = 0 })

	task.delay(0.25, function()
		if alive then
			Notify("Cullinans FTF", "Todas as funções carregadas!", 3, "shield-check", Palette.OnColor)
		end
	end)
end
mark(20)

task.spawn(function()
	local ok = pcall(playIntro, revealMainUI)
	if not ok then
		if introGui then
			pcall(function() introGui:Destroy() end)
			introGui = nil
		end
		local ok2, err2 = pcall(revealMainUI)
		if not ok2 then
			print("[FTF-FAIL-REVEAL]", tostring(err2))
		end
	end
end)

print("BOOT-END")
end

local __ok, __err = xpcall(__boot, function(e)
	return tostring(e) .. "\n" .. debug.traceback("", 2)
end)
if not __ok then
	print("[FTF-FAIL]", tostring(__err))
end
