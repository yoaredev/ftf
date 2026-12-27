-- CULLINANS FTF · Obsidian edition · FULL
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
local StarterGui = game:GetService("StarterGui")
local unpackFn = table.unpack or unpack
local LocalPlayer = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.FTFHubCleanup) == "function" then pcall(env.FTFHubCleanup) end

local IMAGES_BASE = "https://raw.githubusercontent.com/yoaredev/updflt/main/"
local YT_LOGO_FILE = "file_00000000b770820eb7a5ef6b9b578103.png"
local UI_LOGO_FILE = "file_00000000836c920ea6185ce71467187a.png"
local FONT_MAIN = Enum.Font.GothamBold
local FONT_BODY = Enum.Font.GothamMedium

local function isFTFGame()
	if game.GameId == 9271746647 then return true end
	if game.PlaceId == 893973440 or game.PlaceId == 123974602339071 then return true end
	if ReplicatedStorage:FindFirstChild("ItemDatabase") or ReplicatedStorage:FindFirstChild("RemoteEvent") then return true end
	if workspace:FindFirstChild("Lobby") then return true end
	return false
end
if not isFTFGame() then pcall(function() StarterGui:SetCore("SendNotification", { Title = "Cullinans FTF", Text = "Place não reconhecido. Rodando mesmo assim.", Duration = 4 }) end) end

-- ===== LIB =====
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local Options, Toggles = Library.Options, Library.Toggles

local Window = Library:CreateWindow({
	Title = "Cullinans FTF", Footer = "full build", Icon = 95816097006870,
	NotifySide = "Right", ShowCustomCursor = true, Center = true, AutoShow = false,
})

-- ===== TEMAS =====
local Themes = {
	Blue = { Bg=Color3.fromRGB(10,14,22), Surface=Color3.fromRGB(18,24,38), SurfaceAlt=Color3.fromRGB(30,39,58), Track=Color3.fromRGB(40,52,76), Locked=Color3.fromRGB(24,31,46), Text=Color3.fromRGB(240,245,255), Muted=Color3.fromRGB(150,164,190), Accent=Color3.fromRGB(42,118,255), AccentGlow=Color3.fromRGB(96,160,255), Border=Color3.fromRGB(36,47,68), OnColor=Color3.fromRGB(38,198,108), DangerColor=Color3.fromRGB(235,72,72), WarnColor=Color3.fromRGB(250,200,25), CyanColor=Color3.fromRGB(64,196,255) },
	Ice = { Bg=Color3.fromRGB(8,16,24), Surface=Color3.fromRGB(14,26,38), SurfaceAlt=Color3.fromRGB(22,40,56), Track=Color3.fromRGB(30,54,74), Locked=Color3.fromRGB(18,32,46), Text=Color3.fromRGB(235,248,255), Muted=Color3.fromRGB(146,180,200), Accent=Color3.fromRGB(40,180,235), AccentGlow=Color3.fromRGB(120,215,255), Border=Color3.fromRGB(28,52,70), OnColor=Color3.fromRGB(42,202,140), DangerColor=Color3.fromRGB(235,72,72), WarnColor=Color3.fromRGB(250,200,25), CyanColor=Color3.fromRGB(90,220,255) },
	Violet = { Bg=Color3.fromRGB(12,10,18), Surface=Color3.fromRGB(20,16,30), SurfaceAlt=Color3.fromRGB(32,26,46), Track=Color3.fromRGB(44,36,62), Locked=Color3.fromRGB(26,21,36), Text=Color3.fromRGB(246,242,255), Muted=Color3.fromRGB(158,148,182), Accent=Color3.fromRGB(140,92,255), AccentGlow=Color3.fromRGB(182,146,255), Border=Color3.fromRGB(52,44,72), OnColor=Color3.fromRGB(42,202,115), DangerColor=Color3.fromRGB(235,72,72), WarnColor=Color3.fromRGB(250,200,25), CyanColor=Color3.fromRGB(64,196,255) },
	Blood = { Bg=Color3.fromRGB(14,9,11), Surface=Color3.fromRGB(22,14,17), SurfaceAlt=Color3.fromRGB(34,21,25), Track=Color3.fromRGB(46,28,33), Locked=Color3.fromRGB(27,17,20), Text=Color3.fromRGB(252,245,247), Muted=Color3.fromRGB(172,144,150), Accent=Color3.fromRGB(235,58,82), AccentGlow=Color3.fromRGB(255,112,132), Border=Color3.fromRGB(64,35,41), OnColor=Color3.fromRGB(42,202,115), DangerColor=Color3.fromRGB(245,78,78), WarnColor=Color3.fromRGB(250,200,25), CyanColor=Color3.fromRGB(64,196,255) },
	Arctic = { Bg=Color3.fromRGB(240,243,248), Surface=Color3.fromRGB(255,255,255), SurfaceAlt=Color3.fromRGB(230,235,243), Track=Color3.fromRGB(212,219,230), Locked=Color3.fromRGB(224,229,237), Text=Color3.fromRGB(18,20,26), Muted=Color3.fromRGB(100,109,126), Accent=Color3.fromRGB(24,118,242), AccentGlow=Color3.fromRGB(74,154,255), Border=Color3.fromRGB(202,210,223), OnColor=Color3.fromRGB(28,178,96), DangerColor=Color3.fromRGB(224,56,56), WarnColor=Color3.fromRGB(230,175,10), CyanColor=Color3.fromRGB(20,165,230) },
}
local ThemeOrder = { "Blue", "Ice", "Violet", "Blood", "Arctic" }
local Palette = {}
for k, v in pairs(Themes.Blue) do Palette[k] = v end

local function ApplyTheme(name)
	local t = Themes[name]
	if not t then return end
	for k, v in pairs(t) do Palette[k] = v end
	State.ThemeName = name
	Library.Scheme.BackgroundColor = t.Bg
	Library.Scheme.MainColor = t.Surface
	Library.Scheme.OutlineColor = t.Border
	Library.Scheme.AccentColor = t.Accent
	Library.Scheme.FontColor = t.Text
	Library.Scheme.DarkColor = t.Bg
	pcall(function() Library:UpdateColorsUsingRegistry() end)
	SaveConfig()
end
local function applyScheme()
	Library.Scheme.BackgroundColor = Palette.Bg
	Library.Scheme.MainColor = Palette.Surface
	Library.Scheme.OutlineColor = Palette.Border
	Library.Scheme.AccentColor = Palette.Accent
	Library.Scheme.FontColor = Palette.Text
	Library.Scheme.DarkColor = Palette.Bg
	pcall(function() Library:SetFont(Enum.Font.GothamMedium) end)
	pcall(function() Library:UpdateColorsUsingRegistry() end)
end
applyScheme()

-- ===== HELPERS =====
local function getSafeGuiParent()
	local okH, hui = pcall(function() if type(gethui) == "function" then return gethui() end end)
	if okH and hui then return hui end
	local okC, core = pcall(function() return game:GetService("CoreGui") end)
	if okC and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end
local function safeParent(g)
	local ok = pcall(function() g.Parent = getSafeGuiParent() end)
	if not ok then pcall(function() g.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
end
local function loadRemoteFile(name, localName)
	if not (writefile and getcustomasset and isfile) then return nil, nil end
	local folder, path = "CullinansFTF", "CullinansFTF/" .. localName
	local bytes
	local ok, asset = pcall(function()
		if makefolder and isfolder and not isfolder(folder) then makefolder(folder) end
		local okG, data = pcall(function() return game:HttpGet(IMAGES_BASE .. name) end)
		if okG and type(data) == "string" and #data > 100 then writefile(path, data); bytes = data end
		if not isfile(path) then return nil end
		if not bytes and readfile then bytes = readfile(path) end
		return getcustomasset(path)
	end)
	if ok and asset then return asset, bytes end
	return nil, nil
end
local function pngSize(d)
	if type(d) ~= "string" or #d < 24 or d:sub(2,4) ~= "PNG" then return nil end
	local function u32(i) local a,b,c,e = d:byte(i,i+3) return a*16777216+b*65536+c*256+e end
	return u32(17), u32(21)
end
local function tw(o,t,p,s)
	local x = TweenService:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p); x:Play(); return x
end
local LucideLib, pendingIcons = nil, {}
local function setLucideIcon(img, name, size, color)
	img.BackgroundTransparency = 1
	img.ImageColor3 = color or Palette.Text
	img:SetAttribute("IconName", name)
	if LucideLib and LucideLib.GetAsset then
		local ok, a = pcall(LucideLib.GetAsset, name, size or 48)
		if ok and a then img.Image = a.Url; img.ImageRectSize = a.ImageRectSize; img.ImageRectOffset = a.ImageRectOffset; return end
	end
	table.insert(pendingIcons, { img = img, name = name, size = size or 48 })
end
task.spawn(function()
	local ok, res = pcall(function()
		local l = loadstring or load
		return l(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"))()
	end)
	if ok and type(res) == "table" and res.GetAsset then
		LucideLib = res
		for _, it in ipairs(pendingIcons) do
			if it.img and it.img.Parent then
				local okI, a = pcall(LucideLib.GetAsset, it.name, it.size)
				if okI and a then it.img.Image = a.Url; it.img.ImageRectSize = a.ImageRectSize; it.img.ImageRectOffset = a.ImageRectOffset end
			end
		end
		table.clear(pendingIcons)
	end
end)

local alive = true
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CullinansFTF_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(ScreenGui)

local function Notify(title, message, duration, icon, barColor)
	if not alive then return end
	pcall(function()
		Library:Notify({ Title = title, Description = message, Time = duration or 2.8, IconColor = barColor or Palette.Accent })
	end)
end

-- ===== INTRO =====
local introGui
local assetsReady, ytAsset, ytBytes, uiAsset, uiBytes = false
task.spawn(function()
	local done = 0
	task.spawn(function() ytAsset, ytBytes = loadRemoteFile(YT_LOGO_FILE, "ftf_yt.png"); done += 1 end)
	task.spawn(function() uiAsset, uiBytes = loadRemoteFile(UI_LOGO_FILE, "ftf_ui.png"); done += 1 end)
	local t0 = tick()
	while done < 2 and tick() - t0 < 10 do task.wait(0.05) end
	assetsReady = true
end)
local function playIntro(done)
	local pg = getSafeGuiParent()
	local old = pg and pg:FindFirstChild("CullinansFTFIntro")
	if old then old:Destroy() end
	local gui = Instance.new("ScreenGui")
	gui.Name = "CullinansFTFIntro"; gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 999999
	safeParent(gui); introGui = gui
	local skipped = false
	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1,0,1,0); bg.BackgroundColor3 = Color3.new(); bg.BackgroundTransparency = 1; bg.BorderSizePixel = 0; bg.Parent = gui
	local skip = Instance.new("TextButton")
	skip.AnchorPoint = Vector2.new(1,1); skip.Position = UDim2.new(1,-22,1,-20); skip.Size = UDim2.new(0,74,0,30)
	skip.BackgroundColor3 = Color3.fromRGB(16,22,34); skip.BackgroundTransparency = 1; skip.BorderSizePixel = 0
	skip.Font = FONT_MAIN; skip.Text = "SKIP"; skip.TextSize = 12; skip.TextColor3 = Color3.fromRGB(215,228,255); skip.TextTransparency = 1
	skip.AutoButtonColor = false; skip.Parent = bg
	Instance.new("UICorner", skip).CornerRadius = UDim.new(0,5)
	local ss = Instance.new("UIStroke"); ss.Color = Palette.Accent; ss.Transparency = 1; ss.Parent = skip
	skip.Activated:Connect(function() skipped = true end)
	local function hold(t)
		local t0 = tick()
		while not skipped and tick() - t0 < t do task.wait(0.02) end
	end
	tw(bg, 0.35, { BackgroundTransparency = 0 })
	tw(skip, 0.35, { BackgroundTransparency = 0.2, TextTransparency = 0 })
	tw(ss, 0.35, { Transparency = 0.35 })
	hold(0.36)
	local w0 = tick()
	while not assetsReady and tick() - w0 < 8 and not skipped do task.wait(0.05) end
	local ytR, uiR = 1, 1
	if ytBytes then local w,h = pngSize(ytBytes); if w and h and h > 0 then ytR = w/h end end
	if uiBytes then local w,h = pngSize(uiBytes); if w and h and h > 0 then uiR = w/h end end
	local slides = {}
	if ytAsset then table.insert(slides, { a = ytAsset, r = ytR, c = "@cullinansscripts" }) end
	if uiAsset then table.insert(slides, { a = uiAsset, r = uiR, c = "CULLINANS FTF" }) end
	if #slides == 0 then table.insert(slides, { a = "", r = 1, c = "CULLINANS FTF" }) end
	for _, s in ipairs(slides) do
		if skipped then break end
		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5,0.5); holder.Position = UDim2.new(0.5,0,0.48,0); holder.Size = UDim2.new(0,176,0,176)
		holder.BackgroundTransparency = 1; holder.Parent = bg
		local sc = Instance.new("UIScale"); sc.Scale = 0.82; sc.Parent = holder
		local img = Instance.new("ImageLabel")
		img.AnchorPoint = Vector2.new(0.5,0.5); img.Position = UDim2.new(0.5,0,0.5,0); img.Size = UDim2.new(1,0,1,0)
		img.BackgroundTransparency = 1; img.Image = s.a; img.ImageTransparency = 1; img.ScaleType = Enum.ScaleType.Fit; img.Parent = holder
		local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = s.r; ar.AspectType = Enum.AspectType.FitWithinMaxSize; ar.Parent = img
		local cap = Instance.new("TextLabel")
		cap.AnchorPoint = Vector2.new(0.5,0); cap.Position = UDim2.new(0.5,0,1,14); cap.Size = UDim2.new(0,260,0,22)
		cap.BackgroundTransparency = 1; cap.Font = FONT_MAIN; cap.Text = s.c; cap.TextSize = 14; cap.TextColor3 = Color3.fromRGB(228,238,255); cap.TextTransparency = 1; cap.Parent = holder
		tw(img, 0.42, { ImageTransparency = 0 })
		tw(cap, 0.42, { TextTransparency = 0 })
		tw(sc, 0.52, { Scale = 1 }, Enum.EasingStyle.Quint)
		hold(1.35)
		if skipped then holder:Destroy() break end
		tw(img, 0.34, { ImageTransparency = 1 })
		tw(cap, 0.34, { TextTransparency = 1 })
		tw(sc, 0.34, { Scale = 1.08 })
		hold(0.36)
		holder:Destroy()
	end
	if done then done() end
	tw(skip, 0.3, { BackgroundTransparency = 1, TextTransparency = 1 })
	tw(ss, 0.3, { Transparency = 1 })
	tw(bg, 0.45, { BackgroundTransparency = 1 })
	task.wait(0.47)
	gui:Destroy()
	if introGui == gui then introGui = nil end
end

-- ===== STATE =====
local CONFIG_FOLDER, CONFIG_PATH = "CullinansFTF", "CullinansFTF/config.json"
local State = {
	ThemeName = "Blue", AntiPCError = false, InstaSaveTP = false, FastInteract = false, BeastAlert = false,
	AutoBoostOn = false, AutoBoostSpeed = 27, AutoBoostRadius = 32, IsBoosting = false,
	AutoHit = false, AutoRope = false, AutoFreeze = false, BeastUnlockCrawl = false, BeastIsCrawling = false,
	SpectateBeast = false, ESPPlayers = false, ESPComputers = false, ESPPodsExits = false, ESPLockers = false,
	Fullbright = false, NoFog = false, FPSBoost = false, ThirdPerson = false, ShiftLock = false, ShiftLockBtnVisible = false,
	AntiSpectator = false, AutoLeak = false, AntiSeeker = false,
	WalkSpeedOn = false, WalkSpeedValue = 22, JumpPowerOn = false, JumpPowerValue = 58,
	Noclip = false, InfiniteJump = false, Wallhop = false, NoCrouchSlow = false, NoHitEffects = false,
	CustomBackpack = true, IsSaving = false, IsFlinging = false,
	SelectedFlingPlayer = nil, SelectedHammer = nil, SelectedGem = nil,
}
local SavedKeys = {
	"ThemeName","AntiPCError","InstaSaveTP","FastInteract","BeastAlert","AutoBoostOn","AutoBoostSpeed","AutoBoostRadius",
	"AutoHit","AutoRope","AutoFreeze","BeastUnlockCrawl","ESPPlayers","ESPComputers","ESPPodsExits","ESPLockers",
	"Fullbright","NoFog","FPSBoost","ThirdPerson","ShiftLock","ShiftLockBtnVisible","AntiSpectator","AutoLeak","AntiSeeker",
	"WalkSpeedOn","WalkSpeedValue","JumpPowerOn","JumpPowerValue","Noclip","InfiniteJump","Wallhop","NoCrouchSlow",
	"NoHitEffects","CustomBackpack","SelectedHammer","SelectedGem",
}
local saveQueued = false
function SaveConfig()
	if not writefile or saveQueued then return end
	saveQueued = true
	task.delay(0.5, function()
		saveQueued = false
		pcall(function()
			if isfolder and makefolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
			local d = {}
			for _, k in ipairs(SavedKeys) do d[k] = State[k] end
			writefile(CONFIG_PATH, HttpService:JSONEncode(d))
		end)
	end)
end
pcall(function()
	if readfile and isfile and isfile(CONFIG_PATH) then
		local d = HttpService:JSONDecode(readfile(CONFIG_PATH))
		if type(d) == "table" then
			for _, k in ipairs(SavedKeys) do
				if d[k] ~= nil and type(d[k]) == type(State[k]) then State[k] = d[k] end
			end
		end
	end
end)
if Themes[State.ThemeName] then for k, v in pairs(Themes[State.ThemeName]) do Palette[k] = v end else State.ThemeName = "Blue" end

local Listeners = {}
local function onStateChanged(key, fn)
	Listeners[key] = Listeners[key] or {}
	table.insert(Listeners[key], fn)
end
local function emitStateChanged(key)
	local l = Listeners[key]
	if l then for _, f in ipairs(l) do pcall(f, State[key]) end end
	SaveConfig()
end
local function setState(key, v)
	State[key] = v
	emitStateChanged(key)
end

local function char() return LocalPlayer.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function remote() return ReplicatedStorage:FindFirstChild("RemoteEvent") end
local function distL(o)
	local r = hrp()
	if not r or not o then return 0 end
	local p = o:IsA("BasePart") and o.Position or (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")) and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")).Position
	if not p then return 0 end
	return math.floor((r.Position - p).Magnitude)
end
local function activeMap()
	local cm = ReplicatedStorage:FindFirstChild("CurrentMap")
	if cm and cm:IsA("ObjectValue") and cm.Value then return cm.Value end
	for _, o in ipairs(workspace:GetChildren()) do
		if o:IsA("Model") and o.Name ~= "Lobby" and (o:FindFirstChild("ComputerTable", true) or o:FindFirstChild("FreezePod", true)) then return o end
	end
end
local function inMatch()
	local v = ReplicatedStorage:FindFirstChild("IsGameActive")
	if v and v:IsA("BoolValue") and not v.Value then return false end
	return activeMap() ~= nil
end
local function stats(p)
	return p and p:FindFirstChild("TempPlayerStatsModule")
end
local function isBeast(p)
	if not p then return false end
	local s = stats(p)
	if s and s:FindFirstChild("IsBeast") then return s.IsBeast.Value == true end
	local c = p.Character
	return c ~= nil and (c:FindFirstChild("BeastPowers") ~= nil or c:FindFirstChild("Hammer") ~= nil)
end
local function isCaptured(p)
	local s = stats(p)
	return s and s:FindFirstChild("Captured") and s.Captured.Value == true or false
end
local function isRagdoll(p)
	local s = stats(p)
	if s then
		local r = s:FindFirstChild("Ragdoll")
		if r and r:IsA("BoolValue") and r.Value then return true end
	end
	local c = p and p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return h ~= nil and (h.PlatformStand or h:GetState() == Enum.HumanoidStateType.Physics)
end
local function getBeast()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and isBeast(p) then return p end
	end
end
local function isDone(pc)
	if not pc or not pc.Parent then return true end
	local s = pc:FindFirstChild("Screen")
	if s and s:IsA("BasePart") then
		if s.Color == Color3.fromRGB(40,127,71) or s.BrickColor == BrickColor.new("Dark green") then return true end
	end
	return false
end
local function getMapDesc(map)
	return map and map:GetDescendants() or {}
end
local function restoreCollision()
	local c = char()
	if not c then return end
	for _, p in ipairs(c:GetDescendants()) do
		if p:IsA("BasePart") and (p.Name == "HumanoidRootPart" or p.Name == "Torso" or p.Name == "UpperTorso" or p.Name == "LowerTorso" or p.Name == "Head") then
			p.CanCollide = true
		end
	end
end

-- ===== HOOKS =====
local function getMeta(name)
	if type(getrawmetatable) ~= "function" then return nil end
	local ok, mt = pcall(getrawmetatable, game)
	if not ok or type(mt) ~= "table" then return nil end
	local okR, fn = pcall(function() return rawget(mt, name) end)
	return okR and type(fn) == "function" and fn or nil
end
local function installHook(name, handler)
	if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" then return nil end
	local orig = getMeta(name)
	local cl = newcclosure(handler)
	local ok, ret = pcall(hookmetamethod, game, name, cl)
	if not ok then return nil end
	local base = (type(ret) == "function" and ret ~= cl) and ret or ((type(orig) == "function" and orig ~= cl) and orig or nil)
	return base
end
local oldNamecall
oldNamecall = installHook("__namecall", function(self, ...)
	local base = oldNamecall
	local method
	if type(getnamecallmethod) == "function" then
		local ok, m = pcall(getnamecallmethod)
		if ok and type(m) == "string" then method = m end
	end
	if method == "FireServer" and (State.AntiPCError or State.BeastUnlockCrawl or State.AntiSpectator) then
		local args = { ... }
		if State.AntiPCError and args[1] == "SetPlayerMinigameResult" and args[2] == false then
			args[2] = true
			if base then return base(self, unpackFn(args)) end
			return nil
		end
		if State.BeastUnlockCrawl and State.BeastIsCrawling and args[1] == "Input" and args[2] == "Crouch" and args[3] == false then
			return nil
		end
		if State.AntiSpectator and self.ClassName == "RemoteEvent" then
			local rn = tostring(self):lower()
			if rn:find("spectat") or (type(args[1]) == "string" and args[1]:lower():find("spectat")) then return nil end
		end
	end
	if base then return base(self, ...) end
end)
local oldNewIndex
oldNewIndex = installHook("__newindex", function(self, idx, val)
	local base = oldNewIndex
	if not (State.BeastUnlockCrawl or State.NoCrouchSlow or State.NoHitEffects) then
		if base then return base(self, idx, val) end
		return nil
	end
	if idx ~= "HipHeight" and idx ~= "WalkSpeed" and idx ~= "CameraOffset" and idx ~= "FieldOfView" then
		if base then return base(self, idx, val) end
		return nil
	end
	local ours = false
	if type(checkcaller) == "function" then
		local ok, res = pcall(checkcaller)
		if ok then ours = res == true end
	end
	if not ours then
		if idx == "FieldOfView" then
			if State.NoHitEffects and self == workspace.CurrentCamera and type(val) == "number" and val ~= 70 then val = 70 end
		else
			local c = char()
			if c and self.Parent == c then
				local okH, isH = pcall(function() return self:IsA("Humanoid") end)
				if okH and isH then
					if State.BeastUnlockCrawl and State.BeastIsCrawling and isBeast(LocalPlayer) then
						if idx == "HipHeight" and type(val) == "number" and val > -1.0 then val = -1.7
						elseif idx == "WalkSpeed" and type(val) == "number" and val < 12 then val = 14 end
					elseif State.NoCrouchSlow and idx == "WalkSpeed" then
						local minS = State.AutoBoostOn and State.AutoBoostSpeed or (State.WalkSpeedOn and State.WalkSpeedValue or 16)
						if type(val) == "number" and val < minS then val = minS end
					elseif State.NoHitEffects and not State.ShiftLock and idx == "CameraOffset" then
						val = Vector3.zero
					end
				end
			end
		end
	end
	if base then return base(self, idx, val) end
end)

-- ===== PODS / PATH =====
local function nearestPodEmpty(from)
	local map = activeMap() or workspace
	local best, bd = nil, math.huge
	for _, o in ipairs(getMapDesc(map)) do
		if o.Name == "FreezePod" and o:IsA("Model") then
			local part = o:FindFirstChild("PodTrigger", true) or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
			if part then
				local occ = false
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and isCaptured(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
						if (p.Character.HumanoidRootPart.Position - part.Position).Magnitude < 6 then occ = true; break end
					end
				end
				if not occ then
					local d = (part.Position - from).Magnitude
					if d < bd then bd, best = d, part end
				end
			end
		end
	end
	return best
end
local function podForPlayer(p)
	local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, bd = nil, 25
	for _, o in ipairs(getMapDesc(activeMap() or workspace)) do
		if o.Name == "FreezePod" and o:IsA("Model") then
			local part = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
			if part then
				local d = (part.Position - root.Position).Magnitude
				if d < bd then bd, best = d, part end
			end
		end
	end
	return best
end
local stealthStore = {}
local function stealthVisual(c, hidden)
	if hidden then
		if not c then return end
		table.clear(stealthStore)
		for _, o in ipairs(c:GetDescendants()) do
			if o:IsA("BasePart") and o.Name ~= "HumanoidRootPart" then
				stealthStore[o] = o.LocalTransparencyModifier
				o.LocalTransparencyModifier = 1
			elseif o:IsA("Decal") then
				stealthStore[o] = o.Transparency
				o.Transparency = 1
			end
		end
	else
		for o, orig in pairs(stealthStore) do
			if o and o.Parent then
				if o:IsA("BasePart") then o.LocalTransparencyModifier = orig else o.Transparency = orig end
			end
		end
		table.clear(stealthStore)
	end
end
local function applyFPS(on)
	if not on then return end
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
local function serverHop()
	pcall(function()
		local raw = game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
		local data = HttpService:JSONDecode(raw)
		if data and data.data then
			for _, s in ipairs(data.data) do
				if s.id ~= game.JobId and s.playing < s.maxPlayers then
					Notify("Server Hop", "Trocando de servidor...", 2.5, "shuffle", Palette.Accent)
					TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
					return
				end
			end
		end
		Notify("Server Hop", "Nenhum servidor disponível.", 2.4, "alert-circle", Palette.DangerColor)
	end)
end
local function fling(target)
	if State.IsFlinging then Notify("Fling", "Já existe um fling em andamento", 2, "alert-circle", Palette.DangerColor); return end
	if not target or target == LocalPlayer then Notify("Fling", "Alvo inválido", 2, "alert-circle", Palette.DangerColor); return end
	local tc = target.Character
	local tr = tc and tc:FindFirstChild("HumanoidRootPart")
	local th = tc and tc:FindFirstChildOfClass("Humanoid")
	local mc = char()
	local mr = mc and mc:FindFirstChild("HumanoidRootPart")
	local mh = mc and mc:FindFirstChildOfClass("Humanoid")
	if not (tr and th and mr and mh) then Notify("Fling", "Alvo indisponível", 2, "alert-circle", Palette.DangerColor); return end
	State.IsFlinging = true
	Notify("Fling", "Arremessando " .. target.Name, 2.2, "flame", Palette.DangerColor)
	local saved = mr.CFrame
	local prevStand = mh.PlatformStand
	local ba = Instance.new("BodyAngularVelocity")
	ba.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); ba.P = math.huge
	ba.AngularVelocity = Vector3.new(0, 99999, 0); ba.Parent = mr
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge); bv.P = math.huge
	bv.Velocity = Vector3.zero; bv.Parent = mr
	local t0, ang = tick(), 0
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if not alive or not State.IsFlinging or tick() - t0 >= 2.2 or not tr.Parent or not mr.Parent then
			if conn then conn:Disconnect() end
			return
		end
		for _, p in ipairs(mc:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
		ang += dt * 120
		local pred = tr.Position + (tr.AssemblyLinearVelocity * 0.14)
		local jit = Vector3.new(math.cos(ang) * 1.4, math.sin(ang * 1.7) * 0.8, math.sin(ang) * 1.4)
		mr.CFrame = CFrame.new(pred + jit) * CFrame.Angles(ang, ang * 1.5, ang * 0.8)
		mr.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
		bv.Velocity = Vector3.new(math.cos(ang) * 4500, 5500, math.sin(ang) * 4500)
	end)
	task.wait(2.25)
	if conn then conn:Disconnect() end
	pcall(function() ba:Destroy(); bv:Destroy() end)
	if mr.Parent then mr.CFrame = saved end
	if mh.Parent then mh.PlatformStand = prevStand; mh:ChangeState(Enum.HumanoidStateType.GettingUp) end
	task.delay(0.15, function()
		State.IsFlinging = false
		Notify("Fling", "Concluído", 2, "check-circle", Palette.OnColor)
	end)
end
local function podEntry(podPart)
	local model = podPart:FindFirstAncestor("FreezePod") or podPart.Parent
	local pos, fwd, right = podPart.Position, podPart.CFrame.LookVector, podPart.CFrame.RightVector
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = {}
	if char() then table.insert(ign, char()) end
	if model then table.insert(ign, model) end
	rp.FilterDescendantsInstances = ign
	local offs = { fwd*22, -fwd*22, right*22, -right*22, (fwd+right).Unit*24, (fwd-right).Unit*24, (-fwd+right).Unit*24, (-fwd-right).Unit*24, fwd*30, -fwd*30, right*30, -right*30 }
	local best, bs = nil, -math.huge
	for _, o in ipairs(offs) do
		local raw = pos + o + Vector3.new(0,3,0)
		local floor = workspace:Raycast(raw, Vector3.new(0,-14,0), rp)
		if floor then
			local gp = floor.Position + Vector3.new(0,3,0)
			if not workspace:Raycast(gp, Vector3.new(0,5,0), rp) then
				local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 3.5 })
				local ok = pcall(function() path:ComputeAsync(gp, pos + fwd * 3.5) end)
				if ok and path.Status == Enum.PathStatus.Success then
					local wps = path:GetWaypoints()
					if #wps >= 2 then
						local score = 100 - (#wps * 1.5)
						local b = getBeast()
						local br = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
						if br then score += math.min((gp - br.Position).Magnitude, 60) * 0.6 end
						if score > bs then bs, best = score, gp end
					end
				end
			end
		end
	end
	return best or (pos + fwd * 16 + Vector3.new(0,2,0))
end
local function walkPath(target, maxDur, abort)
	local c = char()
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not (h and r) then return false end
	local path = PathfindingService:CreatePath({ AgentRadius = 1.9, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 3 })
	local ok = pcall(function() path:ComputeAsync(r.Position, target) end)
	local wps = (ok and path.Status == Enum.PathStatus.Success) and path:GetWaypoints() or { { Position = target, Action = Enum.PathWaypointAction.Walk } }
	local t0 = tick()
	for i, wp in ipairs(wps) do
		if i == 1 and (wp.Position - r.Position).Magnitude < 2.5 then continue end
		if not alive or (abort and abort()) or tick() - t0 > maxDur then return false end
		if wp.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
		h:MoveTo(wp.Position)
		local ws = tick()
		while alive and tick() - ws < 1.35 do
			if (abort and abort()) or tick() - t0 > maxDur then return false end
			if ((wp.Position - r.Position) * Vector3.new(1,0,1)).Magnitude <= 2.4 then break end
			if r.AssemblyLinearVelocity.Magnitude < 1.2 and tick() - ws > 0.45 then
				h.Jump = true
				h:MoveTo(wp.Position + Vector3.new(math.random(-2,2), 0, math.random(-2,2)))
			end
			task.wait(0.05)
		end
	end
	return true
end

-- ===== LOOPS =====
task.spawn(function()
	while alive and task.wait(0.3) do
		pcall(function()
			if State.InstaSaveTP and not State.IsSaving and not State.IsFlinging and inMatch() and not isBeast(LocalPlayer) then
				local c = char()
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if r and not isCaptured(LocalPlayer) then
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= LocalPlayer and inMatch() and not isBeast(p) and isCaptured(p) then
							local pod = podForPlayer(p)
							if pod then
								State.IsSaving = true
								Notify("Insta Save", "Resgatando " .. p.Name, 3, "footprints", Palette.Accent)
								local aborted, t0 = false, tick()
								while tick() - t0 < 4 do
									if not alive or not State.InstaSaveTP or not inMatch() or isCaptured(LocalPlayer) or not isCaptured(p) then aborted = true; break end
									task.wait(0.15)
								end
								if not aborted then
									c = char()
									r = c and c:FindFirstChild("HumanoidRootPart")
									local h = c and c:FindFirstChildOfClass("Humanoid")
									pod = podForPlayer(p)
									if r and h and pod and isCaptured(p) then
										local saved = r.CFrame
										local entry = podEntry(pod)
										local front = pod.Position + pod.CFrame.LookVector * 3.4
										local function abort2() return not alive or not State.InstaSaveTP or not inMatch() or isCaptured(LocalPlayer) end
										r.CFrame = CFrame.new(entry, Vector3.new(pod.Position.X, entry.Y, pod.Position.Z))
										r.AssemblyLinearVelocity = Vector3.zero
										task.wait(0.08)
										walkPath(front, 4.5, function() return abort2() or not isCaptured(p) end)
										if not abort2() and isCaptured(p) then
											h:MoveTo(front)
											local rs = tick()
											local rm = remote()
											while tick() - rs < 1.3 and isCaptured(p) and not abort2() do
												h:MoveTo(pod.Position + pod.CFrame.LookVector * 2.8)
												if rm then pcall(function() rm:FireServer("Input", "Action", true) end) end
												task.wait(0.08)
											end
										end
										if not abort2() then walkPath(podEntry(pod), 3.8, abort2) end
										if r.Parent and h.Parent and inMatch() and not isCaptured(LocalPlayer) then
											h:MoveTo(r.Position)
											r.CFrame = saved
											r.AssemblyLinearVelocity = Vector3.zero
										end
										Notify("Resgate", "Concluído", 2.4, "check-circle", Palette.OnColor)
									end
								end
								task.wait(1.4)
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

local function seekerActive(b)
	if not b or not inMatch() then return false end
	local bc = b.Character
	local bh = bc and bc:FindFirstChildOfClass("Humanoid")
	local br = bc and bc:FindFirstChild("HumanoidRootPart")
	local s = stats(b)
	if s then
		for _, v in ipairs(s:GetDescendants()) do
			if v:IsA("BoolValue") and v.Value then
				local n = v.Name:lower()
				if n:find("power") or n:find("seeker") or n:find("runner") or n:find("active") or n:find("ability") then return true end
			end
		end
	end
	if bc then
		local bp = bc:FindFirstChild("BeastPowers")
		if bp then
			for _, v in ipairs(bp:GetDescendants()) do
				if v:IsA("BoolValue") and v.Value then
					local n = v.Name:lower()
					if n:find("active") or n:find("use") or n:find("runner") or n:find("seeker") or n:find("power") then return true end
				end
			end
		end
		if br then
			for _, snd in ipairs(br:GetChildren()) do
				if snd:IsA("Sound") and snd.IsPlaying then
					local n = snd.Name:lower()
					if n:find("power") or n:find("seeker") or n:find("runner") or n:find("heartbeat") or n:find("roar") then return true end
				end
			end
		end
	end
	if bh and bh.WalkSpeed >= 21.5 then return true end
	return false
end
local function nearestLocker(pos)
	local best, bd, inside, trig = nil, math.huge, nil, nil
	for _, o in ipairs(getMapDesc(activeMap() or workspace)) do
		if o:IsA("Model") then
			local n = o.Name:lower()
			if n:find("locker") or n:find("closet") or n:find("wardrobe") or n:find("cabinet") or n:find("hiding") then
				local part = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
				if part then
					local d = (part.Position - pos).Magnitude
					if d < bd then
						bd, best = d, part
						trig = o:FindFirstChildWhichIsA("ProximityPrompt", true) or o:FindFirstChildWhichIsA("ClickDetector", true)
						inside = part.Position - part.CFrame.LookVector * 1.2
					end
				end
			end
		end
	end
	return best, inside, trig
end
local hiding = false
task.spawn(function()
	while alive and task.wait(0.22) do
		pcall(function()
			if State.AntiSeeker and not hiding and not State.IsSaving and not State.IsFlinging and inMatch() and not isBeast(LocalPlayer) and not isCaptured(LocalPlayer) then
				local b = getBeast()
				if b and seekerActive(b) then
					local c = char()
					local r = c and c:FindFirstChild("HumanoidRootPart")
					if r then
						local locker, inside, trig = nearestLocker(r.Position)
						hiding = true
						local saved = r.CFrame
						if locker and inside then
							Notify("Anti-Seeker", "Seeker ativo! Armário", 2.6, "door-closed", Palette.CyanColor)
							r.CFrame = CFrame.new(locker.Position + locker.CFrame.LookVector * 2.8, locker.Position)
							r.AssemblyLinearVelocity = Vector3.zero
							task.wait(0.08)
							local rm = remote()
							if rm then pcall(function() rm:FireServer("Input", "Action", true) end) end
							if trig and trig:IsA("ProximityPrompt") and fireproximityprompt then pcall(fireproximityprompt, trig)
							elseif trig and trig:IsA("ClickDetector") and fireclickdetector then pcall(fireclickdetector, trig) end
							task.wait(0.1)
							r.CFrame = CFrame.new(inside, inside + locker.CFrame.LookVector)
							r.AssemblyLinearVelocity = Vector3.zero
							stealthVisual(c, true)
						else
							Notify("Anti-Seeker", "Seeker ativo! Oculto", 2.6, "shield", Palette.CyanColor)
							r.CFrame = saved * CFrame.new(0,-14,0)
							r.AssemblyLinearVelocity = Vector3.zero
							stealthVisual(c, true)
						end
						local hs = tick()
						while alive and State.AntiSeeker and tick() - hs < 14 do
							if not inMatch() or isCaptured(LocalPlayer) then break end
							local cb = getBeast()
							if not cb or not seekerActive(cb) then
								task.wait(1.2)
								if not cb or not seekerActive(cb) then break end
							end
							if r.Parent then
								if locker and inside then r.CFrame = CFrame.new(inside, inside + locker.CFrame.LookVector)
								else r.CFrame = saved * CFrame.new(0,-14,0) end
								r.AssemblyLinearVelocity = Vector3.zero
							end
							task.wait(0.08)
						end
						c = char()
						r = c and c:FindFirstChild("HumanoidRootPart")
						stealthVisual(c, false)
						if locker and r and r.Parent and inMatch() and not isCaptured(LocalPlayer) then
							r.CFrame = CFrame.new(locker.Position + locker.CFrame.LookVector * 3.2)
							r.AssemblyLinearVelocity = Vector3.zero
							local rm = remote()
							if rm then pcall(function() rm:FireServer("Input", "Action", true) end) end
							task.wait(0.1)
						end
						if r and r.Parent and inMatch() and not isCaptured(LocalPlayer) then
							r.CFrame = saved
							r.AssemblyLinearVelocity = Vector3.zero
						end
						hiding = false
						Notify("Anti-Seeker", "Fim! Voltando", 2.2, "check-circle", Palette.OnColor)
					end
				end
			end
		end)
	end
end)

local leaking, lastJuke, jukeSide = false, 0, 1
local function setCrouch(want)
	if leaking == want then return end
	local rm = remote()
	if rm then pcall(function() rm:FireServer("Input", "Crouch", want) end) end
	leaking = want
end
local function bestLeak(myPos, bPos, bLook)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = {}
	if char() then table.insert(ign, char()) end
	local b = getBeast()
	if b and b.Character then table.insert(ign, b.Character) end
	rp.FilterDescendantsInstances = ign
	local away = (myPos - bPos) * Vector3.new(1,0,1)
	away = away.Magnitude < 0.1 and Vector3.new(1,0,0) or away.Unit
	local best, bs = nil, -math.huge
	for i = 0, 15 do
		local ang = (i / 16) * math.pi * 2
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		for _, d in ipairs({ 14, 26 }) do
			local cand = myPos + dir * d + Vector3.new(0, 2.5, 0)
			if not workspace:Raycast(myPos + Vector3.new(0,1.5,0), dir * d, rp) then
				local floor = workspace:Raycast(cand, Vector3.new(0,-10,0), rp)
				if floor then
					local gp = floor.Position + Vector3.new(0,2.5,0)
					local cover = workspace:Raycast(bPos + Vector3.new(0,2.5,0), gp - bPos, rp) ~= nil
					local front = ((gp - bPos).Unit):Dot(bLook)
					local score = (gp - bPos).Magnitude * 1.4 + dir:Dot(away) * 22 + (cover and 28 or 0) - front * 18
					if score > bs then bs, best = score, gp end
				end
			end
		end
	end
	return best
end
task.spawn(function()
	while alive and task.wait(0.14) do
		pcall(function()
			if State.AutoLeak and not State.IsSaving and not State.IsFlinging and not hiding and inMatch() and not isBeast(LocalPlayer) and not isCaptured(LocalPlayer) then
				local c = char()
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				local b = getBeast()
				local br = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
				if r and h and br then
					local to = br.Position - r.Position
					local d = to.Magnitude
					if d <= 38 then
						local rp = RaycastParams.new()
						rp.FilterType = Enum.RaycastFilterType.Exclude
						rp.FilterDescendantsInstances = { c, b.Character }
						local los = workspace:Raycast(r.Position + Vector3.new(0,1.5,0), to, rp) == nil
						local right = Vector3.new(-to.Unit.Z, 0, to.Unit.X)
						if d <= 13 and los then
							setCrouch(false)
							if tick() - lastJuke > 0.65 then lastJuke = tick(); jukeSide = -jukeSide end
							h:MoveTo(r.Position + (right * jukeSide * 0.85 - to.Unit * 0.55).Unit * 10)
							if d <= 9.5 and h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
						elseif not los and d > 11 and d <= 26 then
							setCrouch(true)
							h:MoveTo(r.Position - to.Unit * 3.5)
						else
							local bp = bestLeak(r.Position, br.Position, br.CFrame.LookVector)
							if bp then
								setCrouch(d > 18)
								h:MoveTo(bp)
								if workspace:Raycast(r.Position - Vector3.new(0,1.2,0), r.CFrame.LookVector * 3.5, rp) and not workspace:Raycast(r.Position + Vector3.new(0,2.2,0), r.CFrame.LookVector * 3.5, rp) and h.FloorMaterial ~= Enum.Material.Air then
									h.Jump = true
								end
							end
						end
					elseif leaking then setCrouch(false) end
				elseif leaking then setCrouch(false) end
			elseif leaking then setCrouch(false) end
		end)
	end
end)

task.spawn(function()
	local baseC0, joint, phase = nil, nil, 0
	while alive and task.wait(0.08) do
		pcall(function()
			if State.AntiSpectator and not State.IsSaving and not State.IsFlinging and not hiding and not (State.BeastIsCrawling and isBeast(LocalPlayer)) then
				local c = char()
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if r then
					local rj = r:FindFirstChild("RootJoint") or (c:FindFirstChild("LowerTorso") and c.LowerTorso:FindFirstChild("Root"))
					if rj and rj:IsA("Motor6D") then
						if joint ~= rj then joint, baseC0 = rj, rj.C0 end
						phase += 1
						rj.C0 = baseC0 * CFrame.Angles(0, 0, (phase % 2 == 0) and math.rad(179) or math.rad(-179))
					end
				end
			elseif joint and joint.Parent and baseC0 then
				joint.C0 = baseC0
				joint, baseC0 = nil, nil
			end
		end)
	end
end)

-- ===== CRAWL =====
local CrawlGui = Instance.new("ScreenGui")
CrawlGui.Name = "CullinansCrawlHUD"; CrawlGui.ResetOnSpawn = false; CrawlGui.Enabled = false
safeParent(CrawlGui)
local CrawlBtn = Instance.new("TextButton")
CrawlBtn.Size = UDim2.new(0,58,0,58); CrawlBtn.Position = UDim2.new(1,-158,1,-82)
CrawlBtn.BackgroundColor3 = Color3.fromRGB(20,24,32); CrawlBtn.BackgroundTransparency = 0.25; CrawlBtn.BorderSizePixel = 0
CrawlBtn.Text = "C"; CrawlBtn.Font = FONT_MAIN; CrawlBtn.TextSize = 23; CrawlBtn.TextColor3 = Color3.new(1,1,1); CrawlBtn.AutoButtonColor = false
CrawlBtn.Parent = CrawlGui
Instance.new("UICorner", CrawlBtn).CornerRadius = UDim.new(1,0)
local CrawlStroke = Instance.new("UIStroke"); CrawlStroke.Color = Color3.new(1,1,1); CrawlStroke.Transparency = 0.38; CrawlStroke.Thickness = 2; CrawlStroke.Parent = CrawlBtn
local crawlTrack, savedHip, crawlJoint, crawlBase, crawlPhase = nil, nil, nil, nil, 0
local PRONE = math.rad(-88)
function SetBeastCrawlState(want)
	local c = char()
	local h = c and c:FindFirstChildOfClass("Humanoid")
	State.BeastIsCrawling = want
	if want then
		CrawlBtn.BackgroundColor3 = Palette.Accent
		CrawlStroke.Color = Palette.AccentGlow
		if h then
			savedHip = savedHip or h.HipHeight
			h.HipHeight = -1.7
			local r = c:FindFirstChild("HumanoidRootPart")
			local rj = r and r:FindFirstChild("RootJoint")
			if rj and rj:IsA("Motor6D") then crawlJoint, crawlBase = rj, rj.C0 end
			local a = ReplicatedStorage:FindFirstChild("CrawlAnimation", true) or c:FindFirstChild("Crawl", true)
			if a and a:IsA("Animation") then
				crawlTrack = h:LoadAnimation(a)
				crawlTrack.Priority = Enum.AnimationPriority.Action4
				crawlTrack:Play()
			end
		end
	else
		CrawlBtn.BackgroundColor3 = Color3.fromRGB(20,24,32)
		CrawlStroke.Color = Color3.new(1,1,1)
		if crawlJoint and crawlJoint.Parent and crawlBase then crawlJoint.C0 = crawlBase end
		crawlJoint, crawlBase = nil, nil
		if h then h.HipHeight = savedHip or 0 end
		savedHip = nil
		if crawlTrack then pcall(function() crawlTrack:Stop() end); crawlTrack = nil end
	end
end
CrawlBtn.Activated:Connect(function()
	if not alive or not State.BeastUnlockCrawl then return end
	SetBeastCrawlState(not State.BeastIsCrawling)
end)

-- ===== AUTO COMBAT =====
local lastHit, lastEquip, lastRopedTarget, lastRopedAt = 0, 0, nil, 0
local function jointPairs()
	local list = {}
	for _, o in ipairs(workspace:GetDescendants()) do
		if o:IsA("Weld") then
			if o.Part0 and o.Part1 then table.insert(list, { o.Part0, o.Part1 }) end
		elseif o:IsA("Constraint") then
			local p0 = o.Attachment0 and o.Attachment0.Parent
			local p1 = o.Attachment1 and o.Attachment1.Parent
			if p0 and p1 then table.insert(list, { p0, p1 }) end
		end
	end
	return list
end
local function isRoped(p)
	if not p or isCaptured(p) then return false end
	local s = stats(p)
	if s then
		for _, ch in ipairs(s:GetChildren()) do
			if ch:IsA("BoolValue") and ch.Value then
				local n = ch.Name:lower()
				if n:find("rope") or n:find("tie") or n:find("drag") or n:find("carry") then return true end
			end
		end
	end
	local mc, tc = char(), p.Character
	if mc and tc then
		for _, pr in ipairs(jointPairs()) do
			local a, b = pr[1], pr[2]
			if a and b and a.Parent and b.Parent then
				if (a:IsDescendantOf(mc) and b:IsDescendantOf(tc)) or (b:IsDescendantOf(mc) and a:IsDescendantOf(tc)) then return true end
			end
		end
	end
	if lastRopedTarget == p and tick() - lastRopedAt < 12 and isRagdoll(p) then return true end
	return false
end
task.spawn(function()
	while alive and task.wait(0.12) do
		pcall(function()
			if not (State.AutoHit or State.AutoRope or State.AutoFreeze) or State.IsFlinging or not inMatch() or not isBeast(LocalPlayer) then return end
			local c = char()
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local h = c and c:FindFirstChildOfClass("Humanoid")
			if not (r and h) then return end
			local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
			local tool = c:FindFirstChild("Hammer") or (bp and bp:FindFirstChild("Hammer"))
			local equipped = tool ~= nil and tool.Parent == c
			if tool and not equipped and tick() - lastEquip > 0.5 then
				lastEquip = tick()
				pcall(function() h:EquipTool(tool) end)
			end
			local hr = equipped and tool:FindFirstChild("HammerEvent") or nil
			local rm = remote()
			if State.AutoHit and hr and tick() - lastHit >= 0.32 then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and inMatch() and not isBeast(p) and not isCaptured(p) then
						local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if tr and (r.Position - tr.Position).Magnitude <= 20 then
							lastHit = tick()
							pcall(function() hr:FireServer("HammerClick", true); hr:FireServer("HammerHit", tr) end)
							break
						end
					end
				end
			end
			if State.AutoRope and hr then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and inMatch() and not isBeast(p) and isRagdoll(p) and not isCaptured(p) and not isRoped(p) then
						local tc = p.Character
						local tr = tc and tc:FindFirstChild("HumanoidRootPart")
						local tt = tc and (tc:FindFirstChild("UpperTorso") or tc:FindFirstChild("Torso") or tr)
						if tr and (r.Position - tr.Position).Magnitude <= 18 then
							pcall(function()
								hr:FireServer("HammerRope", tt)
								hr:FireServer("HammerRope", tr)
								if rm then rm:FireServer("Input", "Action", true) end
							end)
							lastRopedTarget, lastRopedAt = p, tick()
							break
						end
					end
				end
			end
			if State.AutoFreeze then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and inMatch() and not isBeast(p) and isRagdoll(p) and not isCaptured(p) and isRoped(p) then
						local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if tr and (r.Position - tr.Position).Magnitude <= 20 then
							local pod = nearestPodEmpty(r.Position)
							if pod then
								r.CFrame = pod.CFrame * CFrame.new(0, 2.5, -2.5)
								r.AssemblyLinearVelocity = Vector3.zero
								task.wait(0.08)
								if rm then pcall(function() rm:FireServer("Input", "Action", true) end) end
							end
							break
						end
					end
				end
			end
		end)
	end
end)

local lastWarn = 0
task.spawn(function()
	while alive and task.wait(0.5) do
		pcall(function()
			if State.BeastAlert and inMatch() and not isBeast(LocalPlayer) then
				local r = hrp()
				local b = getBeast()
				local br = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
				if r and br and (r.Position - br.Position).Magnitude <= 28 and tick() - lastWarn >= 5 then
					lastWarn = tick()
					Notify("Beast próxima!", b.Name .. " a " .. math.floor((r.Position - br.Position).Magnitude) .. "m", 2.5, "siren", Palette.DangerColor)
				end
			end
		end)
	end
end)
task.spawn(function()
	while alive and task.wait(0.15) do
		pcall(function()
			if State.FastInteract and inMatch() then
				local rm = remote()
				if rm then pcall(function() rm:FireServer("Input", "Action", true) end) end
			end
		end)
	end
end)

-- ===== ESP =====
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "FTF_ESP"
ESPFolder.Parent = ScreenGui
local ESPCache = {}
local function anchorOf(a)
	if not a or not a.Parent then return nil end
	if a:IsA("BasePart") then return a end
	if a:IsA("Model") then
		return a:FindFirstChild("HumanoidRootPart") or a:FindFirstChild("Head") or a:FindFirstChild("Screen") or a:FindFirstChild("PodTrigger", true) or a.PrimaryPart or a:FindFirstChildWhichIsA("BasePart", true)
	end
end
local function destroyESP(a)
	local e = ESPCache[a]
	if e then
		if e.hl then pcall(function() e.hl:Destroy() end) end
		if e.bb then pcall(function() e.bb:Destroy() end) end
		ESPCache[a] = nil
	end
end
local function clearTag(tag)
	for a, e in pairs(ESPCache) do
		if e.tag == tag then destroyESP(a) end
	end
end
local function upsertESP(a, tag, color, text, hl)
	local part = anchorOf(a)
	if not part then return end
	local e = ESPCache[a]
	if not e then e = { tag = tag }; ESPCache[a] = e else e.tag = tag end
	if hl then
		if not e.hl or not e.hl.Parent then
			local h = Instance.new("Highlight")
			h.FillTransparency = 0.52; h.OutlineTransparency = 0.08
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = ESPFolder
			e.hl = h
		end
		e.hl.Adornee = a
		e.hl.FillColor = color
		e.hl.OutlineColor = color
	elseif e.hl then
		pcall(function() e.hl:Destroy() end); e.hl = nil
	end
	if text then
		if not e.bb or not e.bb.Parent then
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.new(0,160,0,26); bb.StudsOffset = Vector3.new(0,2.4,0); bb.AlwaysOnTop = true
			bb.Parent = ESPFolder
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1
			l.Font = FONT_MAIN; l.TextSize = 13; l.TextStrokeTransparency = 0.25; l.Parent = bb
			e.bb, e.lbl = bb, l
		end
		e.bb.Adornee = part
		e.lbl.Text = text
		e.lbl.TextColor3 = color
	end
end
task.spawn(function()
	while alive and task.wait(0.5) do
		pcall(function()
			local map = activeMap()
			local keep, cands = {}, {}
			if State.ESPPlayers and map then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and inMatch() and p.Character then
						local d = distL(p.Character)
						local col, lbl = Palette.OnColor, p.Name
						if isBeast(p) then col, lbl = Palette.DangerColor, "BEAST • " .. p.Name
						elseif isCaptured(p) then col, lbl = Palette.CyanColor, "POD • " .. p.Name
						elseif isRagdoll(p) then col, lbl = Palette.WarnColor, "DOWN • " .. p.Name end
						keep[p.Character] = true
						table.insert(cands, { a = p.Character, tag = "Players", c = col, t = lbl .. " [" .. d .. "m]", pri = 1, d = d })
					end
				end
			else clearTag("Players") end
			local comps, pods, exits = {}, {}, {}
			if map and (State.ESPComputers or State.ESPPodsExits) then
				for _, o in ipairs(getMapDesc(map)) do
					if o:IsA("Model") then
						if o.Name == "ComputerTable" then comps[o] = true
						elseif o.Name == "FreezePod" then pods[o] = true
						elseif o.Name == "ExitDoor" then exits[o] = true end
					end
				end
			end
			if State.ESPComputers then
				for o in pairs(comps) do
					if o.Parent then
						local d = distL(o)
						keep[o] = true
						table.insert(cands, { a = o, tag = "Computers", c = isDone(o) and Palette.OnColor or Palette.Accent, t = (isDone(o) and "PC Done" or "PC") .. " [" .. d .. "m]", pri = 2, d = d })
					end
				end
			else clearTag("Computers") end
			if State.ESPPodsExits then
				for o in pairs(pods) do
					if o.Parent then
						local d = distL(o)
						keep[o] = true
						table.insert(cands, { a = o, tag = "PodsExits", c = Palette.CyanColor, t = "Pod [" .. d .. "m]", pri = 3, d = d })
					end
				end
				for o in pairs(exits) do
					if o.Parent then
						local d = distL(o)
						keep[o] = true
						table.insert(cands, { a = o, tag = "PodsExits", c = Palette.WarnColor, t = "Exit [" .. d .. "m]", pri = 2, d = d })
					end
				end
			else clearTag("PodsExits") end
			if State.ESPLockers and map then
				for _, l in ipairs(CollectionService:GetTagged("LOCKER")) do
					if l and l.Parent then
						local d = distL(l)
						keep[l] = true
						table.insert(cands, { a = l, tag = "Lockers", c = Color3.fromRGB(185,130,255), t = "Locker [" .. d .. "m]", pri = 4, d = d })
					end
				end
			else clearTag("Lockers") end
			for a in pairs(ESPCache) do
				if not keep[a] or not a or not a.Parent then destroyESP(a) end
			end
			table.sort(cands, function(x, y)
				if x.pri ~= y.pri then return x.pri < y.pri end
				return x.d < y.d
			end)
			for i, it in ipairs(cands) do
				upsertESP(it.a, it.tag, it.c, it.t, i <= 34)
			end
		end)
	end
end)

-- ===== LIGHTING / MISC LOOPS =====
local DefLight = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient }
local atmDens = {}
local function noFog(on)
	if on then
		Lighting.FogStart = 100000; Lighting.FogEnd = 100000
		for _, i in ipairs(Lighting:GetDescendants()) do
			if i:IsA("Atmosphere") then
				atmDens[i] = atmDens[i] or i.Density
				i.Density = 0
			end
		end
	else
		Lighting.FogStart = DefLight.FogStart
		if not State.Fullbright then Lighting.FogEnd = DefLight.FogEnd end
		for i, d in pairs(atmDens) do if i and i.Parent then i.Density = d end end
		table.clear(atmDens)
	end
end
local function restoreCam()
	local cam = workspace.CurrentCamera
	local h = hum()
	if cam and h then cam.CameraSubject = h end
end
local noclipConn = RunService.Stepped:Connect(function()
	if not alive or not State.Noclip then return end
	local c = char()
	if c then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
		end
	end
end)
local lastWallhop = 0
local jumpConn = UserInputService.JumpRequest:Connect(function()
	if not alive then return end
	local c = char()
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not (h and r) then return end
	if State.InfiniteJump then h:ChangeState(Enum.HumanoidStateType.Jumping); return end
	if State.Wallhop and tick() - lastWallhop >= 0.22 then
		local st = h:GetState()
		if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping then
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { c }
			local hit = nil
			for _, d in ipairs({ r.CFrame.LookVector, -r.CFrame.LookVector, r.CFrame.RightVector, -r.CFrame.RightVector }) do
				local hh = workspace:Raycast(r.Position, d * 3.4, rp)
				if hh and hh.Instance and hh.Instance.CanCollide then hit = hh; break end
			end
			if hit then
				lastWallhop = tick()
				r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(38), 0)
				task.defer(function() if r.Parent then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(-38), 0) end end)
				local jp = State.JumpPowerOn and State.JumpPowerValue or 52
				r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, jp, r.AssemblyLinearVelocity.Z)
				h:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end)
task.spawn(function()
	while alive and task.wait(0.25) do
		pcall(function()
			if State.Fullbright then
				Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 100000
				Lighting.GlobalShadows = false; Lighting.Ambient = Color3.fromRGB(178,178,178)
			end
			if State.NoFog then
				Lighting.FogStart = 100000; Lighting.FogEnd = 100000
				for _, i in ipairs(Lighting:GetDescendants()) do
					if i:IsA("Atmosphere") and i.Density ~= 0 then
						atmDens[i] = atmDens[i] or i.Density
						i.Density = 0
					end
				end
			end
			if State.NoHitEffects then
				local cam = workspace.CurrentCamera
				if cam and cam.FieldOfView ~= 70 then cam.FieldOfView = 70 end
				for _, f in ipairs(Lighting:GetChildren()) do
					if f:IsA("BlurEffect") or f:IsA("ColorCorrectionEffect") then f.Enabled = false end
				end
			end
		end)
	end
end)
local mainLoop = RunService.RenderStepped:Connect(function()
	if not alive then return end
	pcall(function()
		if State.ThirdPerson or State.ShiftLock then
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
			if State.ThirdPerson then
				LocalPlayer.CameraMaxZoomDistance = 16
				LocalPlayer.CameraMinZoomDistance = 6
			end
		end
		local c = char()
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local isB = (getBeast() == LocalPlayer)
		if State.BeastUnlockCrawl and isB and h then
			CrawlGui.Enabled = true
			if State.BeastIsCrawling then
				h.HipHeight = -1.7
				if h.WalkSpeed < 12 then h.WalkSpeed = 14 end
				local rj = crawlJoint or (r and r:FindFirstChild("RootJoint"))
				if rj and rj:IsA("Motor6D") then
					crawlJoint = rj
					crawlBase = crawlBase or rj.C0
					local jit = 0
					if State.AntiSpectator then crawlPhase += 1; jit = (crawlPhase % 2 == 0) and math.rad(179) or math.rad(-179) end
					rj.C0 = crawlBase * CFrame.Angles(PRONE, 0, 0) * CFrame.Angles(0, 0, jit)
				end
			end
		else
			CrawlGui.Enabled = false
			if State.BeastIsCrawling then SetBeastCrawlState(false) end
		end
		if h then
			if State.ShiftLock and not State.IsFlinging then
				h.AutoRotate = false
				h.CameraOffset = Vector3.new(1.75, 0, 0)
				local cam = workspace.CurrentCamera
				if cam and r then
					local look = cam.CFrame.LookVector
					local flat = Vector3.new(look.X, 0, look.Z)
					if flat.Magnitude > 0.001 then r.CFrame = CFrame.new(r.Position, r.Position + flat.Unit) end
				end
			elseif State.NoHitEffects and not State.ShiftLock and h.CameraOffset ~= Vector3.zero then
				h.CameraOffset = Vector3.zero
			end
			if not State.BeastIsCrawling then
				if State.AutoBoostOn then
					local should = false
					if inMatch() and not isB and r then
						local b = getBeast()
						local br = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
						if br and (r.Position - br.Position).Magnitude <= State.AutoBoostRadius then should = true end
					end
					if should then
						if not State.IsBoosting then
							State.IsBoosting = true
							Notify("Auto Boost", "Beast perto! Velocidade+", 2, "wind", Palette.OnColor)
						end
						h.WalkSpeed = State.AutoBoostSpeed
					else
						if State.IsBoosting then
							State.IsBoosting = false
							h.WalkSpeed = 16
							Notify("Auto Boost", "Beast longe. Normal", 2, "check-circle", Palette.Muted)
						elseif State.NoCrouchSlow and h.WalkSpeed < 16 then
							h.WalkSpeed = 16
						end
					end
				elseif State.WalkSpeedOn then
					h.WalkSpeed = State.WalkSpeedValue
				elseif State.NoCrouchSlow and h.WalkSpeed < 16 then
					h.WalkSpeed = 16
				end
			end
			if State.JumpPowerOn then
				h.UseJumpPower = true
				h.JumpPower = State.JumpPowerValue
			end
		end
		if State.SpectateBeast then
			local b = getBeast()
			local bh = b and b.Character and b.Character:FindFirstChildOfClass("Humanoid")
			local cam = workspace.CurrentCamera
			if cam and bh then cam.CameraSubject = bh end
		end
	end)
end)
local idleConn = LocalPlayer.Idled:Connect(function()
	pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
end)

-- ===== COSMETICS =====
local ItemDB = ReplicatedStorage:FindFirstChild("ItemDatabase")
local Skin = { Hammers = {}, Gems = {} }
function Skin:Load()
	table.clear(self.Hammers); table.clear(self.Gems)
	ItemDB = ReplicatedStorage:FindFirstChild("ItemDatabase")
	if not ItemDB then return end
	for _, f in ipairs(ItemDB:GetChildren()) do
		local id = f.Name
		local pre = id:sub(1,1):upper()
		if (pre == "H" or pre == "G") and (f:FindFirstChild("Model") or f:FindFirstChild("AccessoryModel")) then
			local nm = f:GetAttribute("ItemName")
			nm = (nm and tostring(nm) ~= "") and tostring(nm) or id
			local e = { id = id, name = nm, thumb = tostring(f:GetAttribute("Thumbnail") or ""), folder = f }
			table.insert(pre == "H" and self.Hammers or self.Gems, e)
		end
	end
	table.sort(self.Hammers, function(a,b) return a.name:lower() < b.name:lower() end)
	table.sort(self.Gems, function(a,b) return a.name:lower() < b.name:lower() end)
end
local function applySource(target, source)
	if not target or not source then return false end
	local th, sh = target:FindFirstChild("Handle"), source:FindFirstChild("Handle")
	if not (th and sh) then return false end
	local tcf, scf = th.CFrame, sh.CFrame
	for _, c in ipairs(target:GetChildren()) do if c ~= th then c:Destroy() end end
	for _, c in ipairs(th:GetChildren()) do
		if c.Name ~= "AccessoryWeld" and not c:IsA("Motor6D") and not c:IsA("Weld") and not c:IsA("WeldConstraint") then c:Destroy() end
	end
	th.Transparency = 1; th.CanCollide = false
	for _, e in ipairs(sh:GetChildren()) do
		if not (e:IsA("Weld") or e:IsA("WeldConstraint") or e:IsA("Motor6D")) then pcall(function() e:Clone().Parent = th end) end
	end
	for _, sub in ipairs(source:GetChildren()) do
		if sub ~= sh then
			local ok, cl = pcall(function() return sub:Clone() end)
			if ok and cl then
				for _, d in ipairs(cl:GetDescendants()) do
					if d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Motor6D") then d:Destroy() end
				end
				local parts = {}
				if cl:IsA("BasePart") then table.insert(parts, cl) end
				for _, d in ipairs(cl:GetDescendants()) do if d:IsA("BasePart") then table.insert(parts, d) end end
				for _, p in ipairs(parts) do
					local rel = scf:ToObjectSpace(p.CFrame)
					p.Anchored = false; p.CanCollide = false; p.Massless = true
					p.CFrame = tcf * rel
				end
				cl.Parent = target
				for _, p in ipairs(parts) do
					local w = Instance.new("WeldConstraint")
					w.Part0 = th; w.Part1 = p; w.Parent = p
				end
			end
		end
	end
	return true
end
function Skin:ApplyHammer(id)
	State.SelectedHammer = id; SaveConfig()
	local f = ItemDB and ItemDB:FindFirstChild(id)
	local c = char()
	if not f or not c then return end
	local packed = c:FindFirstChild("PackedHammer")
	local src = f:FindFirstChild("AccessoryModel") or f:FindFirstChild("Model")
	if packed and src then applySource(packed, src) end
	local hand = c:FindFirstChild("Hammer")
	local src2 = f:FindFirstChild("Model") or f:FindFirstChild("AccessoryModel")
	if hand and src2 then applySource(hand, src2) end
end
function Skin:ApplyGem(id)
	State.SelectedGem = id; SaveConfig()
	local f = ItemDB and ItemDB:FindFirstChild(id)
	local c = char()
	if not f or not c then return end
	local packed = c:FindFirstChild("PackedGemstone") or c:FindFirstChild("PackedGem")
	local src = f:FindFirstChild("AccessoryModel") or f:FindFirstChild("Model")
	if packed and src then applySource(packed, src) end
	local hand = c:FindFirstChild("Gemstone") or c:FindFirstChild("Gem")
	local src2 = f:FindFirstChild("Model") or f:FindFirstChild("AccessoryModel")
	if hand and src2 then applySource(hand, src2) end
end
function Skin:Hook(c)
	if not c then return end
	c.ChildAdded:Connect(function(ch)
		task.wait(0.15)
		if (ch.Name == "PackedHammer" or ch.Name == "Hammer") and State.SelectedHammer then self:ApplyHammer(State.SelectedHammer)
		elseif ch.Name:find("Gem") and State.SelectedGem then self:ApplyGem(State.SelectedGem) end
	end)
	task.defer(function()
		if State.SelectedHammer then self:ApplyHammer(State.SelectedHammer) end
		if State.SelectedGem then self:ApplyGem(State.SelectedGem) end
	end)
end
Skin:Load()
if char() then Skin:Hook(char()) end
LocalPlayer.CharacterAdded:Connect(function(c) if alive then Skin:Hook(c) end end)

-- ===== DRAWER =====
local drawerOpen, drawerTab, previewEntry = false, "Hammers", nil
local yaw, pitch, spinAuto, camDist = 0.55, 0.25, true, 5
local Drawer = Instance.new("Frame")
Drawer.Size = UDim2.new(0,326,0,420); Drawer.Position = UDim2.new(0.5, 340, 0.5, -210)
Drawer.BackgroundColor3 = Palette.Bg; Drawer.BorderSizePixel = 0; Drawer.ClipsDescendants = true; Drawer.Visible = false
Drawer.ZIndex = 40; Drawer.Parent = ScreenGui
Instance.new("UICorner", Drawer).CornerRadius = UDim.new(0,6)
local dScale = Instance.new("UIScale"); dScale.Scale = 0.94; dScale.Parent = Drawer
local dStroke = Instance.new("UIStroke"); dStroke.Color = Palette.Border; dStroke.Thickness = 1.2; dStroke.Parent = Drawer
local dHead = Instance.new("Frame"); dHead.Size = UDim2.new(1,0,0,54); dHead.BackgroundColor3 = Palette.Surface; dHead.BorderSizePixel = 0; dHead.Parent = Drawer
local dTitle = Instance.new("TextLabel")
dTitle.Size = UDim2.new(1,-46,0,20); dTitle.Position = UDim2.new(0,12,0,10); dTitle.BackgroundTransparency = 1
dTitle.Font = FONT_MAIN; dTitle.Text = "3D Cosmetics Studio"; dTitle.TextSize = 14; dTitle.TextColor3 = Palette.Text
dTitle.TextXAlignment = Enum.TextXAlignment.Left; dTitle.Parent = dHead
local dSub = Instance.new("TextLabel")
dSub.Size = UDim2.new(1,-46,0,14); dSub.Position = UDim2.new(0,12,0,30); dSub.BackgroundTransparency = 1
dSub.Font = FONT_BODY; dSub.Text = "Arraste o modelo para girar"; dSub.TextSize = 11; dSub.TextColor3 = Palette.Muted
dSub.TextXAlignment = Enum.TextXAlignment.Left; dSub.Parent = dHead
local dClose = Instance.new("TextButton")
dClose.Size = UDim2.new(0,26,0,26); dClose.Position = UDim2.new(1,-34,0,14); dClose.BackgroundColor3 = Palette.SurfaceAlt
dClose.Text = "X"; dClose.Font = FONT_MAIN; dClose.TextSize = 12; dClose.TextColor3 = Palette.Text; dClose.AutoButtonColor = false; dClose.Parent = dHead
Instance.new("UICorner", dClose).CornerRadius = UDim.new(0,4)
local vpCard = Instance.new("Frame")
vpCard.Size = UDim2.new(1,-20,0,128); vpCard.Position = UDim2.new(0,10,0,62); vpCard.BackgroundColor3 = Palette.Surface
vpCard.BorderSizePixel = 0; vpCard.ClipsDescendants = true; vpCard.Parent = Drawer
Instance.new("UICorner", vpCard).CornerRadius = UDim.new(0,5)
local vp = Instance.new("ViewportFrame")
vp.Size = UDim2.new(1,0,1,0); vp.BackgroundTransparency = 1
vp.Ambient = Color3.fromRGB(195,200,215); vp.LightColor = Color3.new(1,1,1); vp.LightDirection = Vector3.new(-1,-1.5,-1); vp.Parent = vpCard
local vpCam = Instance.new("Camera"); vpCam.FieldOfView = 38; vpCam.Parent = vp; vp.CurrentCamera = vpCam
local vpWorld = Instance.new("WorldModel"); vpWorld.Parent = vp
local vpBadge = Instance.new("TextLabel")
vpBadge.AnchorPoint = Vector2.new(0,1); vpBadge.Position = UDim2.new(0,8,1,-6); vpBadge.Size = UDim2.new(1,-16,0,16)
vpBadge.BackgroundTransparency = 1; vpBadge.Font = FONT_MAIN; vpBadge.Text = "Selecione um item"; vpBadge.TextSize = 11
vpBadge.TextColor3 = Palette.Text; vpBadge.TextXAlignment = Enum.TextXAlignment.Left; vpBadge.ZIndex = 4; vpBadge.Parent = vpCard
local curModel
local function loadPreview(e)
	previewEntry = e
	if curModel then curModel:Destroy(); curModel = nil end
	if not e or not e.folder then vpBadge.Text = "Selecione um item"; return end
	vpBadge.Text = e.name; spinAuto = true
	local src = e.folder:FindFirstChild("Model") or e.folder:FindFirstChild("AccessoryModel")
	if not src then return end
	local holder = Instance.new("Model")
	local sh = src:FindFirstChild("Handle")
	for _, o in ipairs(src:GetDescendants()) do
		if o:IsA("BasePart") and not (sh and o == sh and o.Transparency >= 0.95) then
			local ok, cl = pcall(function() return o:Clone() end)
			if ok and cl then cl:ClearAllChildren(); cl.Anchored = true; cl.CanCollide = false; cl.Parent = holder end
		end
	end
	holder.Parent = vpWorld
	local cf, size = holder:GetBoundingBox()
	camDist = math.max(size.X, size.Y, size.Z, 0.8) * 1.65
	for _, p in ipairs(holder:GetDescendants()) do
		if p:IsA("BasePart") then p.CFrame = CFrame.new(-cf.Position) * p.CFrame end
	end
	curModel = holder
end
do
	local drag, last = false, Vector2.zero
	vpCard.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true; spinAuto = false; last = Vector2.new(i.Position.X, i.Position.Y)
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local cur = Vector2.new(i.Position.X, i.Position.Y)
			local d = cur - last
			last = cur
			yaw -= d.X * 0.018
			pitch = math.clamp(pitch + d.Y * 0.014, -1.15, 1.15)
		end
	end)
end
RunService.RenderStepped:Connect(function(dt)
	if not alive or not Drawer.Visible then return end
	if spinAuto then yaw += dt * 1.15 end
	if curModel then
		local rot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
		vpCam.CFrame = CFrame.lookAt((rot * CFrame.new(0, 0, camDist)).Position, Vector3.zero)
	end
end)
local segRow = Instance.new("Frame")
segRow.Size = UDim2.new(1,-20,0,28); segRow.Position = UDim2.new(0,10,0,198); segRow.BackgroundColor3 = Palette.Surface; segRow.BorderSizePixel = 0; segRow.Parent = Drawer
Instance.new("UICorner", segRow).CornerRadius = UDim.new(0,4)
local hTab = Instance.new("TextButton")
hTab.Size = UDim2.new(0.5,-4,1,-4); hTab.Position = UDim2.new(0,2,0,2); hTab.BackgroundColor3 = Palette.Accent
hTab.Font = FONT_MAIN; hTab.TextSize = 11; hTab.TextColor3 = Color3.new(1,1,1); hTab.AutoButtonColor = false; hTab.Parent = segRow
Instance.new("UICorner", hTab).CornerRadius = UDim.new(0,3)
local gTab = Instance.new("TextButton")
gTab.Size = UDim2.new(0.5,-4,1,-4); gTab.Position = UDim2.new(0.5,2,0,2); gTab.BackgroundColor3 = Palette.SurfaceAlt; gTab.BackgroundTransparency = 1
gTab.Font = FONT_MAIN; gTab.TextSize = 11; gTab.TextColor3 = Palette.Muted; gTab.AutoButtonColor = false; gTab.Parent = segRow
Instance.new("UICorner", gTab).CornerRadius = UDim.new(0,3)
local dSearch = Instance.new("TextBox")
dSearch.Size = UDim2.new(1,-20,0,26); dSearch.Position = UDim2.new(0,10,0,232); dSearch.BackgroundColor3 = Palette.SurfaceAlt
dSearch.Font = FONT_BODY; dSearch.PlaceholderText = "Filtrar..."; dSearch.PlaceholderColor3 = Palette.Muted
dSearch.Text = ""; dSearch.TextSize = 11; dSearch.TextColor3 = Palette.Text; dSearch.ClearTextOnFocus = false; dSearch.Parent = Drawer
Instance.new("UICorner", dSearch).CornerRadius = UDim.new(0,4)
local dList = Instance.new("ScrollingFrame")
dList.Size = UDim2.new(1,-20,1,-270); dList.Position = UDim2.new(0,10,0,264); dList.BackgroundTransparency = 1
dList.BorderSizePixel = 0; dList.ScrollBarThickness = 2; dList.CanvasSize = UDim2.new()
dList.AutomaticCanvasSize = Enum.AutomaticSize.Y; dList.Parent = Drawer
dList.UIListLayout = Instance.new("UIListLayout", dList)
dList.UIListLayout.Padding = UDim.new(0,5)
local function syncSeg()
	hTab.Text = string.format("Marretas (%d)", #Skin.Hammers)
	gTab.Text = string.format("Gems (%d)", #Skin.Gems)
	hTab.BackgroundTransparency = drawerTab == "Hammers" and 0 or 1
	hTab.TextColor3 = drawerTab == "Hammers" and Color3.new(1,1,1) or Palette.Muted
	gTab.BackgroundTransparency = drawerTab == "Gems" and 0 or 1
	gTab.TextColor3 = drawerTab == "Gems" and Color3.new(1,1,1) or Palette.Muted
end
local refreshList
refreshList = function()
	if #Skin.Hammers == 0 and #Skin.Gems == 0 then Skin:Load() end
	syncSeg()
	for _, c in ipairs(dList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local q = (dSearch.Text or ""):lower()
	local pool = drawerTab == "Hammers" and Skin.Hammers or Skin.Gems
	local n = 0
	for _, e in ipairs(pool) do
		if q == "" or e.name:lower():find(q, 1, true) or e.id:lower():find(q, 1, true) then
			n += 1
			if n > 140 then break end
			local equipped = (drawerTab == "Hammers" and State.SelectedHammer == e.id) or (drawerTab == "Gems" and State.SelectedGem == e.id)
			local r = Instance.new("TextButton")
			r.Size = UDim2.new(1,-4,0,34); r.BackgroundColor3 = equipped and Palette.SurfaceAlt or Palette.Surface
			r.BorderSizePixel = 0; r.Text = ""; r.AutoButtonColor = false; r.Parent = dList
			Instance.new("UICorner", r).CornerRadius = UDim.new(0,4)
			local st = Instance.new("UIStroke"); st.Color = equipped and Palette.OnColor or Palette.Border; st.Parent = r
			local th = Instance.new("ImageLabel")
			th.Size = UDim2.new(0,24,0,24); th.Position = UDim2.new(0,6,0.5,-12); th.BackgroundColor3 = Palette.SurfaceAlt
			th.Image = e.thumb; th.ScaleType = Enum.ScaleType.Fit; th.Parent = r
			Instance.new("UICorner", th).CornerRadius = UDim.new(0,3)
			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1,-94,1,0); nm.Position = UDim2.new(0,36,0,0); nm.BackgroundTransparency = 1
			nm.Font = FONT_MAIN; nm.Text = e.name; nm.TextSize = 11; nm.TextColor3 = equipped and Palette.OnColor or Palette.Text
			nm.TextXAlignment = Enum.TextXAlignment.Left; nm.TextTruncate = Enum.TextTruncate.AtEnd; nm.Parent = r
			local act = Instance.new("TextButton")
			act.Size = UDim2.new(0,52,0,22); act.Position = UDim2.new(1,-58,0.5,-11); act.BackgroundColor3 = equipped and Palette.OnColor or Palette.Track
			act.Font = FONT_MAIN; act.Text = equipped and "ATIVO" or "USAR"; act.TextSize = 9
			act.TextColor3 = equipped and Color3.new(1,1,1) or Palette.Text; act.AutoButtonColor = false; act.Parent = r
			Instance.new("UICorner", act).CornerRadius = UDim.new(0,3)
			local function pick()
				loadPreview(e)
				if drawerTab == "Hammers" then Skin:ApplyHammer(e.id); Notify("Marreta", e.name, 2, "hammer", Palette.OnColor)
				else Skin:ApplyGem(e.id); Notify("Gem", e.name, 2, "gem", Palette.OnColor) end
				refreshList()
			end
			r.Activated:Connect(pick)
			act.Activated:Connect(pick)
		end
	end
end
hTab.Activated:Connect(function() drawerTab = "Hammers"; refreshList(); if Skin.Hammers[1] then loadPreview(Skin.Hammers[1]) end end)
gTab.Activated:Connect(function() drawerTab = "Gems"; refreshList(); if Skin.Gems[1] then loadPreview(Skin.Gems[1]) end end)
dSearch:GetPropertyChangedSignal("Text"):Connect(refreshList)
dClose.Activated:Connect(function()
	drawerOpen = false
	tw(Drawer, 0.24, { Position = Drawer.Position + UDim2.new(0, 40, 0, 0) })
	task.delay(0.26, function() if not drawerOpen then Drawer.Visible = false end end)
end)
local function openDrawer(tab)
	drawerTab = tab or drawerTab
	Drawer.Visible = true
	Drawer.Size = UDim2.new(0, 326, 0, 420)
	tw(dScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	refreshList()
	local first = drawerTab == "Hammers" and Skin.Hammers[1] or Skin.Gems[1]
	if first and not previewEntry then loadPreview(first) end
	drawerOpen = true
end

-- ===== HOTBAR =====
local HotGui = Instance.new("ScreenGui")
HotGui.Name = "CullinansHotbar"; HotGui.ResetOnSpawn = false; HotGui.DisplayOrder = 40
safeParent(HotGui)
local HotHolder = Instance.new("Frame")
HotHolder.AnchorPoint = Vector2.new(0.5,1); HotHolder.Position = UDim2.new(0.5,0,1,-14)
HotHolder.Size = UDim2.new(0,74,0,68); HotHolder.BackgroundTransparency = 1; HotHolder.Visible = false; HotHolder.Parent = HotGui
local HotLayout = Instance.new("UIListLayout")
HotLayout.FillDirection = Enum.FillDirection.Horizontal; HotLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
HotLayout.VerticalAlignment = Enum.VerticalAlignment.Center; HotLayout.Padding = UDim.new(0,8); HotLayout.Parent = HotHolder
local function setBackpackCore(on) pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, on) end) end
local rebuildHotbar
rebuildHotbar = function()
	if not alive then return end
	if not State.CustomBackpack then HotHolder.Visible = false; setBackpackCore(true); return end
	setBackpackCore(false)
	for _, c in ipairs(HotHolder:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local c = char()
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tools, seen = {}, {}
	if c then for _, i in ipairs(c:GetChildren()) do if i:IsA("Tool") and not seen[i] then seen[i] = true; table.insert(tools, i) end end end
	if bp then for _, i in ipairs(bp:GetChildren()) do if i:IsA("Tool") and not seen[i] then seen[i] = true; table.insert(tools, i) end end end
	if #tools == 0 then HotHolder.Visible = false; return end
	HotHolder.Visible = true
	HotHolder.Size = UDim2.new(0, (#tools * 68) + ((#tools - 1) * 8), 0, 68)
	for i, t in ipairs(tools) do
		local eq = c ~= nil and t.Parent == c
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0,68,0,68); b.BackgroundColor3 = eq and Palette.SurfaceAlt or Palette.Surface
		b.BackgroundTransparency = 0.06; b.BorderSizePixel = 0; b.Text = ""; b.AutoButtonColor = false; b.LayoutOrder = i; b.Parent = HotHolder
		Instance.new("UICorner", b).CornerRadius = UDim.new(0,10)
		local s = Instance.new("UIStroke"); s.Color = eq and Palette.Accent or Palette.Border; s.Thickness = eq and 2 or 1.2; s.Parent = b
		local k = Instance.new("TextLabel")
		k.Size = UDim2.new(0,16,0,16); k.Position = UDim2.new(0,5,0,4); k.BackgroundColor3 = eq and Palette.Accent or Palette.Track
		k.Font = FONT_MAIN; k.Text = tostring(i); k.TextSize = 10; k.TextColor3 = eq and Color3.new(1,1,1) or Palette.Muted; k.Parent = b
		Instance.new("UICorner", k).CornerRadius = UDim.new(0,4)
		local ic = Instance.new("ImageLabel")
		ic.AnchorPoint = Vector2.new(0.5,0.5); ic.Position = UDim2.new(0.5,0,0.44,0); ic.Size = UDim2.new(0,30,0,30); ic.Parent = b
		if t.TextureId and t.TextureId ~= "" then ic.Image = t.TextureId; ic.BackgroundTransparency = 1
		else setLucideIcon(ic, t.Name:lower() == "hammer" and "hammer" or "backpack", 48, eq and Palette.AccentGlow or Palette.Text) end
		local nl = Instance.new("TextLabel")
		nl.AnchorPoint = Vector2.new(0.5,1); nl.Position = UDim2.new(0.5,0,1,-5); nl.Size = UDim2.new(1,-8,0,13)
		nl.BackgroundTransparency = 1; nl.Font = FONT_MAIN; nl.Text = t.Name:upper(); nl.TextSize = 9
		nl.TextColor3 = eq and Palette.Text or Palette.Muted; nl.TextTruncate = Enum.TextTruncate.AtEnd; nl.Parent = b
		b.Activated:Connect(function()
			local cc = char()
			local h = cc and cc:FindFirstChildOfClass("Humanoid")
			if not (cc and h and t.Parent) then return end
			if t.Parent == cc then h:UnequipTools() else pcall(function() h:EquipTool(t) end) end
		end)
	end
end
local function watchInv(cont)
	if not cont then return end
	cont.ChildAdded:Connect(function(c) if c:IsA("Tool") then task.defer(rebuildHotbar) end end)
	cont.ChildRemoved:Connect(function(c) if c:IsA("Tool") then task.defer(rebuildHotbar) end end)
end
watchInv(LocalPlayer.Character)
watchInv(LocalPlayer:FindFirstChildOfClass("Backpack"))
LocalPlayer.ChildAdded:Connect(function(c) if c:IsA("Backpack") then watchInv(c); task.defer(rebuildHotbar) end end)
LocalPlayer.CharacterAdded:Connect(function(c)
	task.wait(0.2)
	watchInv(c)
	watchInv(LocalPlayer:FindFirstChildOfClass("Backpack"))
	rebuildHotbar()
end)

-- ===== TROLL POSES =====
local ActiveTroll, TrollConn = nil, nil
local function resetPose(c)
	if not c then return end
	local h = c:FindFirstChildOfClass("Humanoid")
	if h then h.Sit = false; h.PlatformStand = false end
	restoreCollision()
end
local function stopTroll()
	ActiveTroll = nil
	if TrollConn then TrollConn:Disconnect(); TrollConn = nil end
	resetPose(char())
end
local function toggleTroll(mode)
	if ActiveTroll == mode then stopTroll(); Notify("Pose", mode .. " off", 1.8, "smile", Palette.Muted); return end
	stopTroll()
	local target = State.SelectedFlingPlayer
	if not target or not target.Parent then
		target = getBeast()
		if target then State.SelectedFlingPlayer = target; emitStateChanged("SelectedFlingPlayer")
		else Notify("Troll", "Selecione um alvo", 2.2, "alert-circle", Palette.DangerColor); return end
	end
	ActiveTroll = mode
	Notify("Pose", mode .. " em " .. target.Name, 2, "smile", Palette.Accent)
	local ang = 0
	TrollConn = RunService.Heartbeat:Connect(function(dt)
		if not alive or not ActiveTroll then stopTroll(); return end
		local t = State.SelectedFlingPlayer
		local c = char()
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		local tc = t and t.Character
		local tr = tc and tc:FindFirstChild("HumanoidRootPart")
		local th = tc and tc:FindFirstChild("Head")
		if not (r and h and tr) then stopTroll(); return end
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
		if mode == "Sit on Head" then
			h.Sit = true
			r.CFrame = (th and th.CFrame or tr.CFrame * CFrame.new(0,1.5,0)) * CFrame.new(0,1.65,0)
		elseif mode == "Backpack" then
			h.Sit = true
			r.CFrame = tr.CFrame * CFrame.new(0,0.2,1.15)
		elseif mode == "Inverted T-Pose" then
			h.PlatformStand = true
			ang += dt * 3.2
			r.CFrame = (th and th.CFrame or tr.CFrame * CFrame.new(0,1.5,0)) * CFrame.new(0,3.1,0) * CFrame.Angles(math.pi, ang, 0)
		elseif mode == "Face Cling" then
			h.PlatformStand = true
			r.CFrame = tr.CFrame * CFrame.new(0,0.35,-1.1) * CFrame.Angles(0, math.pi, 0)
		elseif mode == "Orbit" then
			ang += dt * State.OrbitSpeed
			local off = Vector3.new(math.cos(ang) * 3.5, 0.5, math.sin(ang) * 3.5)
			r.CFrame = CFrame.lookAt(tr.Position + off, tr.Position)
		end
	end)
end

-- ===== UI =====
local Tabs = {
	Main = Window:AddTab("Main", "shield-check"),
	Beast = Window:AddTab("Beast", "skull"),
	Visual = Window:AddTab("Visual", "eye"),
	Player = Window:AddTab("Player", "gamepad-2"),
	Cosmetics = Window:AddTab("Cosmetics", "sparkles"),
	Troll = Window:AddTab("Troll", "smile"),
	Misc = Window:AddTab("Misc", "sliders-horizontal"),
}

local function bind(idx, stateKey, extra)
	local o = Options[idx]
	if not o then return end
	o:OnChanged(function(v)
		State[stateKey] = v
		emitStateChanged(stateKey)
		if extra then pcall(extra, v) end
	end)
end
local function T(group, idx, text, key, opts)
	opts = opts or {}
	opts.Text = text
	opts.Default = State[key]
	return group:AddToggle(idx, opts)
end
local function S(group, idx, text, key, min, max, opts)
	opts = opts or {}
	opts.Text = text; opts.Min = min; opts.Max = max; opts.Default = State[key]; opts.Rounding = 0
	return group:AddSlider(idx, opts)
end

local ML = Tabs.Main:AddLeftGroupbox("Main", "shield-check")
T(ML, "AntiPCError", "Anti-PC Error", "AntiPCError")
T(ML, "InstaSaveTP", "Insta Save (smart path)", "InstaSaveTP")
T(ML, "AutoLeak", "Auto Leak (IA juke)", "AutoLeak")
T(ML, "AntiSeeker", "Anti-Seeker (armário)", "AntiSeeker")
T(ML, "FastInteract", "Fast Interact", "FastInteract")
T(ML, "BeastAlert", "Beast Alert", "BeastAlert")
S(ML, "AutoBoostSpeed", "Auto Boost speed", "AutoBoostSpeed", 20, 48)
ML:AddSlider("AutoBoostRadius", { Text = "Boost trigger", Min = 10, Max = 100, Default = State.AutoBoostRadius, Suffix = "m", Rounding = 0 }):OnChanged(function(v) State.AutoBoostRadius = v; SaveConfig() end)
T(ML, "AutoBoostOn", "Auto Boost", "AutoBoostOn", {
	Callback = function(v)
		if v and State.WalkSpeedOn then
			State.WalkSpeedOn = false
			if Options.WalkSpeedOn then Options.WalkSpeedOn:SetValue(false) end
		end
		if not v then
			State.IsBoosting = false
			local h = hum()
			if h then h.WalkSpeed = 16 end
		end
	end,
})
ML:AddDivider()
ML:AddButton({ Text = "TP Free PC", Func = function()
	if not inMatch() then Notify("Lobby", "Aguarde a partida", 2.2, "alert-circle", Palette.DangerColor); return end
	local r = hrp()
	local map = activeMap()
	if not (r and map) then return end
	local b = getBeast()
	local br = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
	local best, bd = nil, -1
	for _, o in ipairs(getMapDesc(map)) do
		if o.Name == "ComputerTable" and o:IsA("Model") and not isDone(o) then
			local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
			if p then
				local d = br and (p.Position - br.Position).Magnitude or 999
				if d > bd then bd, best = d, p end
			end
		end
	end
	if best then r.CFrame = best.CFrame * CFrame.new(0,2.5,-3); Notify("TP", "PC seguro", 2.2, "monitor", Palette.Accent)
	else Notify("TP", "Nenhum PC livre", 2.2, "alert-circle", Palette.DangerColor) end
end })
ML:AddButton({ Text = "TP Exit", Func = function()
	if not inMatch() then Notify("Lobby", "Aguarde a partida", 2.2, "alert-circle", Palette.DangerColor); return end
	local r = hrp()
	local map = activeMap()
	if not (r and map) then return end
	for _, o in ipairs(getMapDesc(map)) do
		if o.Name == "ExitDoor" and o:IsA("Model") then
			local p = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
			if p then r.CFrame = p.CFrame * CFrame.new(0,2.5,-4); Notify("TP", "Saída", 2.2, "door-open", Palette.OnColor); return end
		end
	end
end })

local BL = Tabs.Beast:AddLeftGroupbox("Beast", "skull")
T(BL, "BeastUnlockCrawl", "Unlock Crawling", "BeastUnlockCrawl", { Callback = function(v) if not v then SetBeastCrawlState(false) end end })
T(BL, "AutoHit", "Auto Hit", "AutoHit")
T(BL, "AutoRope", "Auto Tie", "AutoRope")
T(BL, "AutoFreeze", "Auto Freeze", "AutoFreeze")

local VL = Tabs.Visual:AddLeftGroupbox("Visual", "eye")
T(VL, "SpectateBeast", "Spectate Beast", "SpectateBeast", { Callback = function(v) if not v then restoreCam() end end })
T(VL, "ESPPlayers", "Player ESP", "ESPPlayers", { Callback = function(v) if not v then clearTag("Players") end end })
T(VL, "ESPComputers", "PC ESP", "ESPComputers", { Callback = function(v) if not v then clearTag("Computers") end end })
T(VL, "ESPPodsExits", "Pod & Exit ESP", "ESPPodsExits", { Callback = function(v) if not v then clearTag("PodsExits") end end })
T(VL, "ESPLockers", "Lockers ESP", "ESPLockers", { Callback = function(v) if not v then clearTag("Lockers") end end })
T(VL, "Fullbright", "Fullbright", "Fullbright", { Callback = function(v)
	if not v then
		Lighting.Brightness = DefLight.Brightness
		Lighting.ClockTime = DefLight.ClockTime
		if not State.NoFog then Lighting.FogEnd = DefLight.FogEnd end
		Lighting.GlobalShadows = DefLight.GlobalShadows
		Lighting.Ambient = DefLight.Ambient
	end
end })
T(VL, "NoFog", "No Fog", "NoFog", { Callback = function(v) noFog(v) end })
T(VL, "FPSBoost", "FPS Boost", "FPSBoost", { Callback = function(v) if v then applyFPS(true) end end })

local PL = Tabs.Player:AddLeftGroupbox("Player", "gamepad-2")
S(PL, "WalkSpeedValue", "WalkSpeed", "WalkSpeedValue", 16, 65)
T(PL, "WalkSpeedOn", "WalkSpeed on", "WalkSpeedOn", {
	Callback = function(v)
		if v and State.AutoBoostOn then
			Notify("WalkSpeed", "Desative o Auto Boost", 2.4, "lock", Palette.DangerColor)
			State.WalkSpeedOn = false
			if Options.WalkSpeedOn then Options.WalkSpeedOn:SetValue(false) end
			return
		end
		local h = hum()
		if h then h.WalkSpeed = v and State.WalkSpeedValue or 16 end
	end,
})
S(PL, "JumpPowerValue", "JumpPower", "JumpPowerValue", 50, 150)
T(PL, "JumpPowerOn", "JumpPower on", "JumpPowerOn", { Callback = function(v)
	local h = hum()
	if h then
		if v then h.UseJumpPower = true; h.JumpPower = State.JumpPowerValue else h.JumpPower = 50 end
	end
end })
T(PL, "NoCrouchSlow", "No Crouch Slow", "NoCrouchSlow")
T(PL, "NoHitEffects", "No Hit Effects", "NoHitEffects")

local CL = Tabs.Cosmetics:AddLeftGroupbox("Cosmetics", "sparkles")
CL:AddButton({ Text = "Abrir Studio 3D", Func = function() openDrawer(drawerTab) end })
CL:AddButton({ Text = "Marretas 3D", Func = function() openDrawer("Hammers") end })
CL:AddButton({ Text = "Gems 3D", Func = function() openDrawer("Gems") end })
CL:AddLabel("Equipado: " .. tostring(State.SelectedHammer or "nenhuma") .. " / " .. tostring(State.SelectedGem or "nenhuma"))

local TL = Tabs.Troll:AddLeftGroupbox("Troll", "smile")
TL:AddDropdown("FlingTarget", { SpecialType = "Player", ExcludeLocalPlayer = true, Text = "Alvo" }):OnChanged(function(v)
	local p = Players:FindFirstChild(v)
	State.SelectedFlingPlayer = p
	emitStateChanged("SelectedFlingPlayer")
end)
TL:AddButton({ Text = "Fling alvo", Func = function()
	local t = State.SelectedFlingPlayer or getBeast()
	if t then fling(t) else Notify("Fling", "Escolha um alvo", 2, "alert-circle", Palette.DangerColor) end
end })
TL:AddButton({ Text = "Fling todos", Func = function()
	task.spawn(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if not alive then break end
			if p ~= LocalPlayer then fling(p); task.wait(0.4) end
		end
	end)
end })
TL:AddDivider()
for _, mode in ipairs({ "Sit on Head", "Backpack", "Inverted T-Pose", "Face Cling", "Orbit" }) do
	TL:AddButton({ Text = "Pose: " .. mode, Func = function() toggleTroll(mode) end })
end
S(TL, "OrbitSpeed", "Orbit speed", "OrbitSpeed", 1, 30)

local ML2 = Tabs.Misc:AddLeftGroupbox("Misc", "sliders-horizontal")
T(ML2, "CustomBackpack", "Custom Hammer Slot", "CustomBackpack", { Callback = function(v)
	if v then rebuildHotbar() else HotHolder.Visible = false; setBackpackCore(true) end
end })
T(ML2, "AntiSpectator", "Anti-Spectator", "AntiSpectator")
T(ML2, "Noclip", "Noclip", "Noclip", { Callback = function(v) if not v then restoreCollision() end end })
T(ML2, "InfiniteJump", "Infinite Jump", "InfiniteJump")
T(ML2, "Wallhop", "Wallhop", "Wallhop")
T(ML2, "ShiftLock", "ShiftLock", "ShiftLock", { Callback = function(v)
	local h = hum()
	if v then
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		State.ShiftLockBtnVisible = true
	else
		if h then h.AutoRotate = true; h.CameraOffset = Vector3.zero end
		if not State.ThirdPerson then LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson end
	end
end })
T(ML2, "ThirdPerson", "Third Person", "ThirdPerson", { Callback = function(v)
	if not v and not State.ShiftLock then LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson end
end })
ML2:AddDivider()
ML2:AddButton({ Text = "Copiar YouTube", Func = function()
	if setclipboard then pcall(setclipboard, "https://youtube.com/@cullinansscripts") end
	Notify("YouTube", "Link copiado", 2.4, "youtube", Palette.DangerColor)
end })
ML2:AddButton({ Text = "Rejoin", Func = function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end })
ML2:AddButton({ Text = "Server Hop", Func = serverHop })

local MR = Tabs.Misc:AddRightGroupbox("Interface", "palette")
MR:AddDropdown("Theme", { Values = ThemeOrder, Default = State.ThemeName, Text = "Tema" }):OnChanged(function(v) ApplyTheme(v) end)
MR:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu" })
Library.ToggleKeybind = Options.MenuKeybind
MR:AddButton({ Text = "Unload", Func = function() Library:Unload() end })

ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("CullinansFTF")
ThemeManager:ApplyToGroupbox(MR)

-- ===== SHIFTLOCK BTN =====
local SLBtn = Instance.new("TextButton")
SLBtn.Size = UDim2.new(0,46,0,46); SLBtn.Position = UDim2.new(1,-74,0.5,42)
SLBtn.BackgroundColor3 = Palette.Surface; SLBtn.BorderSizePixel = 0; SLBtn.Text = ""; SLBtn.AutoButtonColor = false
SLBtn.Visible = State.ShiftLockBtnVisible; SLBtn.ZIndex = 25; SLBtn.Parent = ScreenGui
Instance.new("UICorner", SLBtn).CornerRadius = UDim.new(0,6)
local SLStroke = Instance.new("UIStroke"); SLStroke.Color = Palette.Muted; SLStroke.Thickness = 1.6; SLStroke.Transparency = 0.2; SLStroke.Parent = SLBtn
local SLIcon = Instance.new("ImageLabel"); SLIcon.Size = UDim2.new(0,22,0,22); SLIcon.Position = UDim2.new(0.5,-11,0.5,-11); SLIcon.Parent = SLBtn
setLucideIcon(SLIcon, "crosshair", 48, Palette.Muted)
local function syncSL()
	SLBtn.Visible = State.ShiftLockBtnVisible
	local col = State.ShiftLock and Palette.OnColor or Palette.Muted
	SLStroke.Color = col
	SLBtn.BackgroundColor3 = Palette.Surface
	setLucideIcon(SLIcon, "crosshair", 48, col)
end
onStateChanged("ShiftLock", syncSL)
syncSL()
do
	local drag, moved, din, ds, sp
	SLBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true; moved = false; ds = i.Position; sp = SLBtn.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					drag = false
					if not moved then
						setState("ShiftLock", not State.ShiftLock)
						Notify("ShiftLock", State.ShiftLock and "ON" or "OFF", 1.8, "crosshair", State.ShiftLock and Palette.OnColor or Palette.Muted)
					end
				end
			end)
		end
	end)
	SLBtn.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then din = i end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if i == din and drag then
			local d = i.Position - ds
			if d.Magnitude > 6 then moved = true end
			SLBtn.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
		end
	end)
end

-- ===== CLEANUP =====
local function cleanup()
	alive = false
	stopTroll()
	pcall(function() SetBeastCrawlState(false) end)
	pcall(function() noFog(false) end)
	Lighting.Brightness = DefLight.Brightness
	Lighting.ClockTime = DefLight.ClockTime
	Lighting.FogStart = DefLight.FogStart
	Lighting.FogEnd = DefLight.FogEnd
	Lighting.GlobalShadows = DefLight.GlobalShadows
	Lighting.Ambient = DefLight.Ambient
	pcall(restoreCam)
	pcall(restoreCollision)
	local c = char()
	if c then
		pcall(function() stealthVisual(c, false) end)
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 16; h.AutoRotate = true; h.CameraOffset = Vector3.zero end
	end
	pcall(function() noclipConn:Disconnect() end)
	pcall(function() jumpConn:Disconnect() end)
	pcall(function() mainLoop:Disconnect() end)
	pcall(function() idleConn:Disconnect() end)
	setBackpackCore(true)
	pcall(function() ScreenGui:Destroy(); HotGui:Destroy(); CrawlGui:Destroy() end)
	if introGui then pcall(function() introGui:Destroy() end); introGui = nil end
	if env.FTFHubCleanup == cleanup then env.FTFHubCleanup = nil end
end
env.FTFHubCleanup = cleanup
Library:OnUnload(cleanup)

-- ===== INIT =====
if State.FPSBoost then ApplyFPS(true) end
applyScheme()
if State.CustomBackpack then rebuildHotbar() else setBackpackCore(true) end
if State.ShiftLock then LocalPlayer.CameraMode = Enum.CameraMode.Classic end

task.spawn(function()
	local ok = pcall(playIntro, function()
		Window:Show()
		applyScheme()
		Notify("Cullinans FTF", "Carregado · RightShift abre/fecha", 3.5, "check", Palette.OnColor)
	end)
	if not ok then Window:Show(); Notify("Cullinans FTF", "Carregado", 3, "check") end
end)
print("BOOT-END")
end
local ok, err = xpcall(__boot, function(e) return tostring(e) .. "\n" .. debug.traceback("", 2) end)
if not ok then print("[FTF-FAIL]", tostring(err)) end
