local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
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
	Muted = Color3.fromRGB(155, 158, 170),
	VerifiedBlue = Color3.fromRGB(29, 155, 240),
	OnColor = Color3.fromRGB(46, 204, 113),
	DangerColor = Color3.fromRGB(235, 77, 75),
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

local State = {
	AntiPCError = false,
	InstaSaveTP = false,
	FastInteract = false,
	BeastAlert = false,
	AutoBoostOn = false,
	AutoBoostSpeed = 27,
	AutoBoostRadius = 32,
	IsBoosting = false,
	SpectateBeast = false,
	ESPPlayers = false,
	ESPComputers = false,
	ESPPodsExits = false,
	Fullbright = false,
	ThirdPerson = false,
	WalkSpeedOn = false,
	WalkSpeedValue = 22,
	JumpPowerOn = false,
	JumpPowerValue = 58,
	Noclip = false,
	InfiniteJump = false,
	IsSaving = false,
}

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

task.spawn(function()
	while alive and task.wait(0.35) do
		if State.InstaSaveTP and not State.IsSaving and IsPlayerInMatch(LocalPlayer) and not IsPlayerBeast(LocalPlayer) then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if myRoot and not IsPlayerCaptured(LocalPlayer) then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and IsPlayerInMatch(plr) and not IsPlayerBeast(plr) and IsPlayerCaptured(plr) then
						local podPart = FindPodForPlayer(plr)
						if podPart then
							local beast = GetBeast()
							local beastRoot = beast and IsPlayerInMatch(beast) and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
							local beastDist = beastRoot and (beastRoot.Position - podPart.Position).Magnitude or 999

							if beastDist >= 26 then
								State.IsSaving = true
								local savedCFrame = myRoot.CFrame
								Notify("Insta Save", "Salvando " .. plr.Name .. "...", 2.4, "zap", Palette.VerifiedBlue)

								myRoot.CFrame = podPart.CFrame * CFrame.new(0, 0, -3.2)
								task.wait(0.15)

								local remote = GetRemote()
								local timeout = 0
								while IsPlayerCaptured(plr) and IsPlayerInMatch(plr) and IsPlayerInMatch(LocalPlayer) and timeout < 35 and State.InstaSaveTP and alive do
									myRoot.CFrame = podPart.CFrame * CFrame.new(0, 0, -3.2)
									if remote then
										pcall(function()
											remote:FireServer("Input", "Action", true)
										end)
									end
									task.wait(0.1)
									timeout += 1

									local bRoot = beast and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
									if bRoot and (bRoot.Position - podPart.Position).Magnitude < 14 then
										Notify("Alerta Beast", "Beast perto! Voltando...", 2.4, "alert-triangle", Palette.DangerColor)
										break
									end
								end

								task.wait(0.12)
								if myRoot and myRoot.Parent and IsPlayerInMatch(LocalPlayer) then
									myRoot.CFrame = savedCFrame
								end
								Notify("Resgate Concluído", "Retornou à posição anterior.", 2.6, "check-circle", Palette.OnColor)
								task.wait(1.5)
								State.IsSaving = false
								break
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

local function ClearESPByTag(tag)
	for _, child in ipairs(ESPFolder:GetChildren()) do
		if child:GetAttribute("Tag") == tag then
			child:Destroy()
		end
	end
end

local function ApplyHighlight(adornee, tag, color, textLabelStr)
	if not adornee or not adornee.Parent then return end
	local hl = Instance.new("Highlight")
	hl.Adornee = adornee
	hl.FillColor = color
	hl.OutlineColor = color
	hl.FillTransparency = 0.55
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl:SetAttribute("Tag", tag)
	hl.Parent = ESPFolder

	if textLabelStr then
		local part = adornee:IsA("BasePart") and adornee or adornee:FindFirstChildWhichIsA("BasePart")
		if part then
			local bb = Instance.new("BillboardGui")
			bb.Adornee = part
			bb.Size = UDim2.new(0, 120, 0, 24)
			bb.StudsOffset = Vector3.new(0, 2.5, 0)
			bb.AlwaysOnTop = true
			bb:SetAttribute("Tag", tag)
			bb.Parent = ESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = FONT_MAIN
			lbl.Text = textLabelStr
			lbl.TextColor3 = color
			lbl.TextStrokeTransparency = 0.35
			lbl.TextSize = 12
			lbl.Parent = bb
		end
	end
end

task.spawn(function()
	while alive and task.wait(1) do
		local activeMap = FindActiveMap()

		ClearESPByTag("Players")
		if State.ESPPlayers and activeMap then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and IsPlayerInMatch(plr) and plr.Character then
					local beast = IsPlayerBeast(plr)
					ApplyHighlight(
						plr.Character,
						"Players",
						beast and Palette.DangerColor or Palette.OnColor,
						beast and ("BEAST • " .. plr.Name) or plr.Name
					)
				end
			end
		end

		ClearESPByTag("Computers")
		if State.ESPComputers and activeMap then
			for _, obj in ipairs(activeMap:GetDescendants()) do
				if obj.Name == "ComputerTable" and obj:IsA("Model") then
					local screen = obj:FindFirstChild("Screen")
					local done = screen and screen:IsA("BasePart") and screen.Color == Color3.fromRGB(40, 127, 71)
					ApplyHighlight(
						obj,
						"Computers",
						done and Palette.OnColor or Palette.VerifiedBlue,
						done and "PC Pronto" or "PC"
					)
				end
			end
		end

		ClearESPByTag("PodsExits")
		if State.ESPPodsExits and activeMap then
			for _, obj in ipairs(activeMap:GetDescendants()) do
				if obj.Name == "FreezePod" and obj:IsA("Model") then
					ApplyHighlight(obj, "PodsExits", Color3.fromRGB(90, 200, 250), "Pod")
				elseif obj.Name == "ExitDoor" and obj:IsA("Model") then
					ApplyHighlight(obj, "PodsExits", Color3.fromRGB(255, 214, 10), "Saída")
				end
			end
		end
	end
end)

local DefaultLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
}

local function restoreLocalCamera()
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if cam and hum then
		cam.CameraSubject = hum
	end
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

local jumpConn = UserInputService.JumpRequest:Connect(function()
	if not alive or not State.InfiniteJump then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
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

	if State.ThirdPerson then
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		LocalPlayer.CameraMaxZoomDistance = 16
		LocalPlayer.CameraMinZoomDistance = 6
	end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")

	if hum then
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
				end
			end
		elseif State.WalkSpeedOn then
			hum.WalkSpeed = State.WalkSpeedValue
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

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 496, 0, 344)
MainFrame.Position = UDim2.new(0.5, -248, 0.5, -172)
MainFrame.BackgroundColor3 = Palette.Bg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.9
MainScale.Parent = MainFrame

local MiniBtn = Instance.new("ImageButton")
MiniBtn.Name = "MiniImageBtn"
MiniBtn.Size = UDim2.new(0, 56, 0, 56)
MiniBtn.Position = MainFrame.Position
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
TitleLabel.Size = UDim2.new(1, -166, 0, 22)
TitleLabel.Position = UDim2.new(0, 84, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = FONT_MAIN
TitleLabel.Text = "Flee the Facility V1!"
TitleLabel.TextSize = 17
TitleLabel.TextColor3 = Palette.White
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local AuthorRow = Instance.new("Frame")
AuthorRow.Size = UDim2.new(1, -166, 0, 18)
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

local SideBar = Instance.new("Frame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 132, 1, -58)
SideBar.Position = UDim2.new(0, 0, 0, 58)
SideBar.BackgroundColor3 = Palette.Surface
SideBar.BorderSizePixel = 0
SideBar.Parent = MainFrame

local SingleDivider = Instance.new("Frame")
SingleDivider.Name = "TabDivider"
SingleDivider.Size = UDim2.new(0, 1, 1, 0)
SingleDivider.Position = UDim2.new(1, -1, 0, 0)
SingleDivider.BackgroundColor3 = Palette.White
SingleDivider.BackgroundTransparency = 0.65
SingleDivider.BorderSizePixel = 0
SingleDivider.Parent = SideBar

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

local function selectTab(tabIndex)
	local targetY = 19 + (tabIndex - 1) * 46
	tw(TabIndicator, 0.22, {Position = UDim2.new(0, 6, 0, targetY)})

	for i, item in ipairs(Tabs) do
		local active = (i == tabIndex)
		item.btn.BackgroundTransparency = active and 0 or 1
		item.lbl.TextTransparency = active and 0 or 0.45
		item.ic.ImageTransparency = active and 0 or 0.45
		Pages[i].Visible = active
	end
end

local function createTab(text, iconName, tabIndex)
	local posY = 12 + (tabIndex - 1) * 46
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -14, 0, 38)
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

	local page = Instance.new("ScrollingFrame")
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

	Tabs[tabIndex] = { btn = btn, ic = ic, lbl = lbl }
	Pages[tabIndex] = page

	btn.Activated:Connect(function()
		selectTab(tabIndex)
	end)

	return page
end

local function addOnOffCard(page, title, desc, iconName, stateKey, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 56)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = page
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

	Btn.Activated:Connect(function()
		State[stateKey] = not State[stateKey]
		local isOn = State[stateKey]
		Btn.Text = isOn and "ON" or "OFF"
		tw(Btn, 0.18, {
			BackgroundColor3 = isOn and Palette.OnColor or Palette.Track
		})

		Notify(
			title,
			isOn and "Ativado com sucesso." or "Desativado.",
			2.2,
			iconName,
			isOn and Palette.OnColor or Palette.Muted
		)

		if callback then
			callback(isOn)
		end
	end)
end

local function addSliderToggleCard(page, title, iconName, toggleKey, valKey, minVal, maxVal, options)
	options = options or {}
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 82)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = page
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

	local sliding = false
	local function updateSlider(inputX)
		local absPos = Track.AbsolutePosition.X
		local absSize = Track.AbsoluteSize.X
		if absSize <= 0 then return end
		local alpha = math.clamp((inputX - absPos) / absSize, 0, 1)
		local val = math.floor(minVal + alpha * (maxVal - minVal) + 0.5)
		State[valKey] = val
		TitleLbl.Text = title .. " • " .. tostring(val)
		local snapped = (val - minVal) / (maxVal - minVal)
		Fill.Size = UDim2.new(snapped, 0, 1, 0)
		Knob.Position = UDim2.new(snapped, 0, 0.5, 0)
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

	local function refreshVisual()
		local locked = options.isLocked and options.isLocked()
		local isOn = State[toggleKey]
		if locked then
			Btn.Text = "BLOQ"
			Btn.TextColor3 = Palette.Muted
			tw(Btn, 0.18, { BackgroundColor3 = Palette.Locked })
		else
			Btn.Text = isOn and "ON" or "OFF"
			Btn.TextColor3 = Palette.White
			tw(Btn, 0.18, { BackgroundColor3 = isOn and Palette.OnColor or Palette.Track })
		end
	end

	Btn.Activated:Connect(function()
		if options.isLocked and options.isLocked() then
			if options.onBlocked then
				options.onBlocked()
			end
			return
		end

		State[toggleKey] = not State[toggleKey]
		local isOn = State[toggleKey]
		refreshVisual()

		Notify(
			title,
			isOn and ("Ativado (" .. tostring(State[valKey]) .. ")") or "Desativado.",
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
		Refresh = refreshVisual
	}
end

local function addActionCard(page, title, desc, btnText, iconName, accentColor, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 56)
	Card.BackgroundColor3 = Palette.Surface
	Card.BorderSizePixel = 0
	Card.Parent = page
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
end

local MainPage = createTab("Main", "shield-check", 1)
local VisualPage = createTab("Visual", "eye", 2)
local PlayerPage = createTab("Player", "gamepad-2", 3)
local MiscPage = createTab("Misc", "sliders-horizontal", 4)

local walkSpeedCardRef

addOnOffCard(MainPage, "Anti-PC Error", "Nunca erra o minigame do PC", "cpu", "AntiPCError")
addOnOffCard(MainPage, "Insta TP Freeze", "Salva aliado preso na partida e volta", "zap", "InstaSaveTP")
addOnOffCard(MainPage, "Fast Interact", "Interação rápida em pods e portas", "mouse-pointer-click", "FastInteract")
addOnOffCard(MainPage, "Beast Alert", "Avisa quando a Beast chega perto", "siren", "BeastAlert")

addSliderToggleCard(MainPage, "Auto Boost", "wind", "AutoBoostOn", "AutoBoostSpeed", 20, 48, {
	onToggleOn = function()
		if State.WalkSpeedOn then
			State.WalkSpeedOn = false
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

addActionCard(MainPage, "TP para PC Ativo", "Teleporta direto para um PC livre", "IR PC", "monitor", Palette.VerifiedBlue, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("No Lobby", "Aguarde a partida começar para usar.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	local activeMap = FindActiveMap()
	if not activeMap then return end
	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "ComputerTable" and obj:IsA("Model") then
			local screen = obj:FindFirstChild("Screen")
			local done = screen and screen:IsA("BasePart") and screen.Color == Color3.fromRGB(40, 127, 71)
			if not done then
				local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				if part then
					myRoot.CFrame = part.CFrame * CFrame.new(0, 2.5, -3)
					Notify("Teleporte", "Teleportado para um PC ativo!", 2.4, "monitor", Palette.VerifiedBlue)
					return
				end
			end
		end
	end
	Notify("Aviso", "Nenhum PC ativo encontrado.", 2.4, "alert-circle", Palette.DangerColor)
end)

addActionCard(MainPage, "TP para Saída", "Teleporta para uma Exit Door do mapa", "SAÍDA", "door-open", Palette.OnColor, function()
	if IsPlayerInLobby(LocalPlayer) then
		Notify("No Lobby", "Aguarde a partida começar para usar.", 2.4, "alert-circle", Palette.DangerColor)
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end
	local activeMap = FindActiveMap()
	if not activeMap then return end
	for _, obj in ipairs(activeMap:GetDescendants()) do
		if obj.Name == "ExitDoor" and obj:IsA("Model") then
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
			if part then
				myRoot.CFrame = part.CFrame * CFrame.new(0, 2.5, -4)
				Notify("Teleporte", "Teleportado para a saída!", 2.4, "door-open", Palette.OnColor)
				return
			end
		end
	end
	Notify("Aviso", "Nenhuma saída encontrada agora.", 2.4, "alert-circle", Palette.DangerColor)
end)

addOnOffCard(VisualPage, "Spectate Beast", "Assiste a câmera da Beast ao vivo", "video", "SpectateBeast", function(on)
	if on then
		local beast = GetBeast()
		if not beast then
			Notify("Spectate", "Nenhuma Beast na partida agora.", 2.4, "alert-circle", Palette.DangerColor)
		end
	else
		restoreLocalCamera()
	end
end)
addOnOffCard(VisualPage, "ESP Players", "Beast em vermelho e aliados em verde", "users", "ESPPlayers", function(on)
	if not on then ClearESPByTag("Players") end
end)
addOnOffCard(VisualPage, "ESP Computers", "Mostra PCs e status pelo mapa", "monitor", "ESPComputers", function(on)
	if not on then ClearESPByTag("Computers") end
end)
addOnOffCard(VisualPage, "ESP Pods & Exits", "Marca Freeze Pods e saídas", "door-open", "ESPPodsExits", function(on)
	if not on then ClearESPByTag("PodsExits") end
end)
addOnOffCard(VisualPage, "Fullbright", "Ilumina todo o mapa sem sombras", "sun", "Fullbright", function(on)
	if not on then
		Lighting.Brightness = DefaultLighting.Brightness
		Lighting.ClockTime = DefaultLighting.ClockTime
		Lighting.FogEnd = DefaultLighting.FogEnd
		Lighting.GlobalShadows = DefaultLighting.GlobalShadows
		Lighting.Ambient = DefaultLighting.Ambient
	end
end)

walkSpeedCardRef = addSliderToggleCard(PlayerPage, "WalkSpeed", "gauge", "WalkSpeedOn", "WalkSpeedValue", 16, 65, {
	isLocked = function()
		return State.AutoBoostOn
	end,
	onBlocked = function()
		Notify("WalkSpeed Bloqueado", "Desative o Auto Boost para ligar o WalkSpeed.", 2.6, "lock", Palette.DangerColor)
	end,
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
	end,
})

addSliderToggleCard(PlayerPage, "JumpPower", "arrow-up-circle", "JumpPowerOn", "JumpPowerValue", 50, 150, {
	onToggleOff = function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.JumpPower = 50 end
	end,
})

addOnOffCard(PlayerPage, "Noclip", "Atravessa paredes e portas do mapa", "ghost", "Noclip", function(on)
	if not on then
		restoreCharacterCollision()
	end
end)

addOnOffCard(PlayerPage, "Infinite Jump", "Permite pular infinitamente no ar", "feather", "InfiniteJump")

addOnOffCard(PlayerPage, "Third Person", "Libera câmera em terceira pessoa", "camera", "ThirdPerson", function(on)
	if not on then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end)

addActionCard(MiscPage, "YouTube • @cullinansscripts", "Clique para copiar o link do canal", "COPIAR", "youtube", Palette.DangerColor, function()
	local link = "https://youtube.com/@cullinansscripts?si=ykGEP0qgr-sPwiGZ"
	if type(setclipboard) == "function" then
		pcall(setclipboard, link)
	end
	Notify("YouTube Copiado", "Link do @cullinansscripts copiado!", 3, "youtube", Palette.DangerColor)
end)

addActionCard(MiscPage, "Rejoin Server", "Reconecta rapidamente neste servidor", "REJOIN", "refresh-cw", Palette.VerifiedBlue, function()
	Notify("Rejoin", "Reconectando ao servidor...", 2.5, "refresh-cw", Palette.VerifiedBlue)
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
end)

selectTab(1)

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
			MainFrame.Position = newPos
			MiniBtn.Position = newPos
		end
	end)
end

makeDraggable(Header, MainFrame)
makeDraggable(MiniBtn, MiniBtn, function()
	MainFrame.Position = MiniBtn.Position
	MiniBtn.Visible = false
	MainFrame.Visible = true
	MainScale.Scale = 0.85
	tw(MainScale, 0.24, {Scale = 1}, Enum.EasingStyle.Back)
end)

MinBtn.Activated:Connect(function()
	MiniBtn.Position = MainFrame.Position
	tw(MainScale, 0.16, {Scale = 0.85})
	task.delay(0.14, function()
		MainFrame.Visible = false
		MiniBtn.Visible = true
	end)
end)

local cleanup = function()
	alive = false
	restoreLocalCamera()
	restoreCharacterCollision()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end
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
		if alive and MainFrame then
			MainFrame.Visible = true
			tw(MainScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
			Notify("FTF Hub", "Pronto para jogar!", 3, "shield-check", Palette.OnColor)
		end
	end)
	if not ok then
		if introGui then
			pcall(function() introGui:Destroy() end)
			introGui = nil
		end
		if alive and MainFrame then
			MainFrame.Visible = true
			tw(MainScale, 0.35, {Scale = 1}, Enum.EasingStyle.Back)
		end
	end
end)
