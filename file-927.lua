local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

pcall(function()
	if game:GetService("CoreGui"):FindFirstChild("FTF_CullinansHub") then
		game:GetService("CoreGui").FTF_CullinansHub:Destroy()
	end
	if PlayerGui:FindFirstChild("FTF_CullinansHub") then
		PlayerGui.FTF_CullinansHub:Destroy()
	end
end)

local function LoadGitHubImage(rawUrl, fileName)
	local ok, asset = pcall(function()
		if writefile and getcustomasset then
			local data = game:HttpGet(rawUrl)
			if data and #data > 0 then
				writefile(fileName, data)
				return getcustomasset(fileName)
			end
		end
		return nil
	end)
	return (ok and asset) or "rbxassetid://0"
end

local INTRO_IMG = LoadGitHubImage(
	"https://raw.githubusercontent.com/yoaredev/updflt/main/file_00000000b770820eb7a5ef6b9b578103.png",
	"ftf_intro_logo.png"
)
local ICON_IMG = LoadGitHubImage(
	"https://raw.githubusercontent.com/yoaredev/updflt/main/file_000000002418820e88887ce9c27623a8.png",
	"ftf_hub_icon.png"
)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FTF_CullinansHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true

local parentOk = pcall(function()
	ScreenGui.Parent = game:GetService("CoreGui")
end)
if not parentOk then
	ScreenGui.Parent = PlayerGui
end

local Theme = {
	Bg = Color3.fromRGB(16, 17, 21),
	Card = Color3.fromRGB(25, 27, 34),
	TabActive = Color3.fromRGB(255, 255, 255),
	TabActiveText = Color3.fromRGB(14, 15, 19),
	TabIdle = Color3.fromRGB(25, 27, 34),
	TabIdleText = Color3.fromRGB(170, 175, 188),
	Divider = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(245, 246, 250),
	SubText = Color3.fromRGB(150, 155, 168),
	OnBtn = Color3.fromRGB(52, 199, 89),
	OffBtn = Color3.fromRGB(46, 49, 60),
	Accent = Color3.fromRGB(10, 132, 255),
	Red = Color3.fromRGB(255, 69, 58)
}

local NotifHolder = Instance.new("Frame")
NotifHolder.Name = "Notifications"
NotifHolder.Size = UDim2.new(0, 275, 1, -30)
NotifHolder.Position = UDim2.new(1, -290, 0, 15)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 60
NotifHolder.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.Parent = NotifHolder

local function Notify(title, message, duration, accentColor)
	duration = duration or 3
	accentColor = accentColor or Theme.Accent

	local Toast = Instance.new("Frame")
	Toast.Size = UDim2.new(0, 270, 0, 58)
	Toast.BackgroundColor3 = Theme.Bg
	Toast.BackgroundTransparency = 0.04
	Toast.BorderSizePixel = 0
	Toast.ClipsDescendants = true
	Toast.ZIndex = 61
	Toast.Parent = NotifHolder

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 12)
	Corner.Parent = Toast

	local Bar = Instance.new("Frame")
	Bar.Size = UDim2.new(0, 4, 1, 0)
	Bar.BackgroundColor3 = accentColor
	Bar.BorderSizePixel = 0
	Bar.ZIndex = 62
	Bar.Parent = Toast

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -22, 0, 20)
	TitleLbl.Position = UDim2.new(0, 14, 0, 7)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = Enum.Font.GothamBold
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Theme.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.ZIndex = 62
	TitleLbl.Parent = Toast

	local MsgLbl = Instance.new("TextLabel")
	MsgLbl.Size = UDim2.new(1, -22, 0, 22)
	MsgLbl.Position = UDim2.new(0, 14, 0, 27)
	MsgLbl.BackgroundTransparency = 1
	MsgLbl.Font = Enum.Font.Gotham
	MsgLbl.Text = message
	MsgLbl.TextColor3 = Theme.SubText
	MsgLbl.TextSize = 11
	MsgLbl.TextWrapped = true
	MsgLbl.TextXAlignment = Enum.TextXAlignment.Left
	MsgLbl.ZIndex = 62
	MsgLbl.Parent = Toast

	local Progress = Instance.new("Frame")
	Progress.Size = UDim2.new(1, 0, 0, 2)
	Progress.Position = UDim2.new(0, 0, 1, -2)
	Progress.BackgroundColor3 = accentColor
	Progress.BorderSizePixel = 0
	Progress.ZIndex = 62
	Progress.Parent = Toast

	TweenService:Create(Progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration, function()
		if Toast and Toast.Parent then
			local out = TweenService:Create(Toast, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 270, 0, 0)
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
	ESPPlayers = false,
	ESPComputers = false,
	ESPPodsExits = false,
	Fullbright = false,
	ThirdPerson = false,
	SpeedLock = false,
	IsSaving = false
}

local function GetRemote()
	return ReplicatedStorage:FindFirstChild("RemoteEvent")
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

	local closestPod, bestDist = nil, 25
	for _, obj in ipairs(workspace:GetDescendants()) do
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
	while task.wait(0.35) do
		if State.InstaSaveTP and not State.IsSaving and not IsPlayerBeast(LocalPlayer) then
			local myChar = LocalPlayer.Character
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if myRoot and not IsPlayerCaptured(LocalPlayer) then
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer and not IsPlayerBeast(plr) and IsPlayerCaptured(plr) then
						local podPart = FindPodForPlayer(plr)
						if podPart then
							local beast = GetBeast()
							local beastRoot = beast and beast.Character and beast.Character:FindFirstChild("HumanoidRootPart")
							local beastDist = beastRoot and (beastRoot.Position - podPart.Position).Magnitude or 999

							if beastDist >= 26 then
								State.IsSaving = true
								local savedCFrame = myRoot.CFrame
								Notify("Insta Save", "Salvando " .. plr.Name .. "...", 2.4, Theme.Accent)

								myRoot.CFrame = podPart.CFrame * CFrame.new(0, 0, -3.2)
								task.wait(0.15)

								local remote = GetRemote()
								local timeout = 0
								while IsPlayerCaptured(plr) and timeout < 35 and State.InstaSaveTP do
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
										Notify("Alerta Beast", "Beast perto! Voltando...", 2.4, Theme.Red)
										break
									end
								end

								task.wait(0.12)
								if myRoot and myRoot.Parent then
									myRoot.CFrame = savedCFrame
								end
								Notify("Resgate Concluído", "Retornou à posição anterior.", 2.6, Theme.OnBtn)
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

task.spawn(function()
	while task.wait(0.15) do
		if State.FastInteract then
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
			bb.Size = UDim2.new(0, 110, 0, 24)
			bb.StudsOffset = Vector3.new(0, 2.5, 0)
			bb.AlwaysOnTop = true
			bb:SetAttribute("Tag", tag)
			bb.Parent = ESPFolder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.Text = textLabelStr
			lbl.TextColor3 = color
			lbl.TextStrokeTransparency = 0.35
			lbl.TextSize = 11
			lbl.Parent = bb
		end
	end
end

task.spawn(function()
	while task.wait(1) do
		ClearESPByTag("Players")
		if State.ESPPlayers then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					local beast = IsPlayerBeast(plr)
					ApplyHighlight(
						plr.Character,
						"Players",
						beast and Theme.Red or Theme.OnBtn,
						beast and ("BEAST • " .. plr.Name) or plr.Name
					)
				end
			end
		end

		ClearESPByTag("Computers")
		if State.ESPComputers then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj.Name == "ComputerTable" and obj:IsA("Model") then
					local screen = obj:FindFirstChild("Screen")
					local done = screen and screen:IsA("BasePart") and screen.Color == Color3.fromRGB(40, 127, 71)
					ApplyHighlight(
						obj,
						"Computers",
						done and Theme.OnBtn or Theme.Accent,
						done and "PC Pronto" or "PC"
					)
				end
			end
		end

		ClearESPByTag("PodsExits")
		if State.ESPPodsExits then
			for _, obj in ipairs(workspace:GetDescendants()) do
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
	Ambient = Lighting.Ambient
}

RunService.RenderStepped:Connect(function()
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

	if State.SpeedLock then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed < 20 then
			hum.WalkSpeed = 20
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainHub"
MainFrame.Size = UDim2.new(0, 440, 0, 310)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -155)
MainFrame.BackgroundColor3 = Theme.Bg
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 56)
Header.BackgroundTransparency = 1
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local LogoImg = Instance.new("ImageLabel")
LogoImg.Size = UDim2.new(0, 38, 0, 38)
LogoImg.Position = UDim2.new(0, 14, 0, 9)
LogoImg.BackgroundColor3 = Theme.Card
LogoImg.BorderSizePixel = 0
LogoImg.Image = ICON_IMG
LogoImg.ScaleType = Enum.ScaleType.Fit
LogoImg.Parent = Header

local LogoCorner = Instance.new("UICorner")
LogoCorner.CornerRadius = UDim.new(0, 10)
LogoCorner.Parent = LogoImg

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0, 220, 0, 22)
TitleText.Position = UDim2.new(0, 62, 0, 9)
TitleText.BackgroundTransparency = 1
TitleText.Font = Enum.Font.GothamBold
TitleText.Text = "Flee the Facility"
TitleText.TextColor3 = Theme.Text
TitleText.TextSize = 15
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = Header

local SubText = Instance.new("TextLabel")
SubText.Size = UDim2.new(0, 220, 0, 16)
SubText.Position = UDim2.new(0, 62, 0, 30)
SubText.BackgroundTransparency = 1
SubText.Font = Enum.Font.Gotham
SubText.Text = "by cullinansscripts"
SubText.TextColor3 = Theme.SubText
SubText.TextSize = 11
SubText.TextXAlignment = Enum.TextXAlignment.Left
SubText.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 32, 0, 32)
MinBtn.Position = UDim2.new(1, -44, 0, 12)
MinBtn.BackgroundColor3 = Theme.Card
MinBtn.BorderSizePixel = 0
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "-"
MinBtn.TextColor3 = Theme.Text
MinBtn.TextSize = 18
MinBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 10)
MinCorner.Parent = MinBtn

local FloatingBtn = Instance.new("ImageButton")
FloatingBtn.Name = "OpenHubBtn"
FloatingBtn.Size = UDim2.new(0, 52, 0, 52)
FloatingBtn.Position = UDim2.new(0, 18, 0.5, -26)
FloatingBtn.BackgroundColor3 = Theme.Bg
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Image = ICON_IMG
FloatingBtn.ScaleType = Enum.ScaleType.Fit
FloatingBtn.Visible = false
FloatingBtn.Active = true
FloatingBtn.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(1, 0)
FloatCorner.Parent = FloatingBtn

local function MakeDraggable(dragHandle, targetFrame)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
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
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

MakeDraggable(Header, MainFrame)
MakeDraggable(FloatingBtn, FloatingBtn)

MinBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	FloatingBtn.Visible = true
end)

FloatingBtn.MouseButton1Click:Connect(function()
	FloatingBtn.Visible = false
	MainFrame.Visible = true
end)

local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -28, 0, 34)
TabBar.Position = UDim2.new(0, 14, 0, 58)
TabBar.BackgroundTransparency = 1
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Padding = UDim.new(0, 8)
TabLayout.Parent = TabBar

local SingleDivider = Instance.new("Frame")
SingleDivider.Name = "TabDivider"
SingleDivider.Size = UDim2.new(1, -28, 0, 1)
SingleDivider.Position = UDim2.new(0, 14, 0, 98)
SingleDivider.BackgroundColor3 = Theme.Divider
SingleDivider.BackgroundTransparency = 0.82
SingleDivider.BorderSizePixel = 0
SingleDivider.Parent = MainFrame

local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "Pages"
PagesHolder.Size = UDim2.new(1, -28, 1, -110)
PagesHolder.Position = UDim2.new(0, 14, 0, 104)
PagesHolder.BackgroundTransparency = 1
PagesHolder.BorderSizePixel = 0
PagesHolder.Parent = MainFrame

local Tabs = {}
local Pages = {}

local function SelectTab(tabName)
	for name, btn in pairs(Tabs) do
		local active = (name == tabName)
		btn.BackgroundColor3 = active and Theme.TabActive or Theme.TabIdle
		btn.TextColor3 = active and Theme.TabActiveText or Theme.TabIdleText
		Pages[name].Visible = active
	end
end

local function CreateTab(name)
	local TabBtn = Instance.new("TextButton")
	TabBtn.Size = UDim2.new(0, 96, 0, 30)
	TabBtn.BackgroundColor3 = Theme.TabIdle
	TabBtn.BorderSizePixel = 0
	TabBtn.Font = Enum.Font.GothamBold
	TabBtn.Text = name
	TabBtn.TextColor3 = Theme.TabIdleText
	TabBtn.TextSize = 12
	TabBtn.Parent = TabBar

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 9)
	Corner.Parent = TabBtn

	local Page = Instance.new("ScrollingFrame")
	Page.Name = name .. "_Page"
	Page.Size = UDim2.new(1, 0, 1, 0)
	Page.BackgroundTransparency = 1
	Page.BorderSizePixel = 0
	Page.ScrollBarThickness = 2
	Page.ScrollBarImageColor3 = Theme.SubText
	Page.CanvasSize = UDim2.new(0, 0, 0, 0)
	Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Page.Visible = false
	Page.Parent = PagesHolder

	local List = Instance.new("UIListLayout")
	List.SortOrder = Enum.SortOrder.LayoutOrder
	List.Padding = UDim.new(0, 8)
	List.Parent = Page

	Tabs[name] = TabBtn
	Pages[name] = Page

	TabBtn.MouseButton1Click:Connect(function()
		SelectTab(name)
	end)

	return Page
end

local function AddOnOffCard(page, title, desc, stateKey, callback)
	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, -4, 0, 52)
	Card.BackgroundColor3 = Theme.Card
	Card.BorderSizePixel = 0
	Card.Parent = page

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0, 12)
	Corner.Parent = Card

	local TitleLbl = Instance.new("TextLabel")
	TitleLbl.Size = UDim2.new(1, -96, 0, 20)
	TitleLbl.Position = UDim2.new(0, 14, 0, 7)
	TitleLbl.BackgroundTransparency = 1
	TitleLbl.Font = Enum.Font.GothamBold
	TitleLbl.Text = title
	TitleLbl.TextColor3 = Theme.Text
	TitleLbl.TextSize = 13
	TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	TitleLbl.Parent = Card

	local DescLbl = Instance.new("TextLabel")
	DescLbl.Size = UDim2.new(1, -96, 0, 16)
	DescLbl.Position = UDim2.new(0, 14, 0, 28)
	DescLbl.BackgroundTransparency = 1
	DescLbl.Font = Enum.Font.Gotham
	DescLbl.Text = desc
	DescLbl.TextColor3 = Theme.SubText
	DescLbl.TextSize = 11
	DescLbl.TextXAlignment = Enum.TextXAlignment.Left
	DescLbl.Parent = Card

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(0, 68, 0, 30)
	Btn.Position = UDim2.new(1, -80, 0.5, -15)
	Btn.BackgroundColor3 = State[stateKey] and Theme.OnBtn or Theme.OffBtn
	Btn.BorderSizePixel = 0
	Btn.Font = Enum.Font.GothamBold
	Btn.Text = State[stateKey] and "ON" or "OFF"
	Btn.TextColor3 = Theme.Text
	Btn.TextSize = 12
	Btn.Parent = Card

	local BtnCorner = Instance.new("UICorner")
	BtnCorner.CornerRadius = UDim.new(0, 9)
	BtnCorner.Parent = Btn

	Btn.MouseButton1Click:Connect(function()
		State[stateKey] = not State[stateKey]
		local isOn = State[stateKey]
		Btn.Text = isOn and "ON" or "OFF"
		TweenService:Create(Btn, TweenInfo.new(0.18), {
			BackgroundColor3 = isOn and Theme.OnBtn or Theme.OffBtn
		}):Play()

		Notify(
			title,
			isOn and "Ativado com sucesso." or "Desativado.",
			2.2,
			isOn and Theme.OnBtn or Theme.OffBtn
		)

		if callback then
			callback(isOn)
		end
	end)
end

local MainPage = CreateTab("Main")
local VisualPage = CreateTab("Visual")
local PlayerPage = CreateTab("Player")
local MiscPage = CreateTab("Misc")

AddOnOffCard(MainPage, "Anti-PC Error", "Bloqueia falhas ao hackear computadores", "AntiPCError")
AddOnOffCard(MainPage, "Insta TP Freeze", "Salva aliado congelado e volta ao local", "InstaSaveTP")
AddOnOffCard(MainPage, "Fast Interact", "Acelera interação com portas e pods", "FastInteract")

AddOnOffCard(VisualPage, "ESP Players", "Destaca Beast em vermelho e aliados em verde", "ESPPlayers", function(on)
	if not on then ClearESPByTag("Players") end
end)
AddOnOffCard(VisualPage, "ESP Computers", "Mostra todos os PCs e status pelo mapa", "ESPComputers", function(on)
	if not on then ClearESPByTag("Computers") end
end)
AddOnOffCard(VisualPage, "ESP Pods & Exits", "Marca Freeze Pods e portas de saída", "ESPPodsExits", function(on)
	if not on then ClearESPByTag("PodsExits") end
end)
AddOnOffCard(VisualPage, "Fullbright", "Remove sombras e escuridão do mapa", "Fullbright", function(on)
	if not on then
		Lighting.Brightness = DefaultLighting.Brightness
		Lighting.ClockTime = DefaultLighting.ClockTime
		Lighting.FogEnd = DefaultLighting.FogEnd
		Lighting.GlobalShadows = DefaultLighting.GlobalShadows
		Lighting.Ambient = DefaultLighting.Ambient
	end
end)

AddOnOffCard(PlayerPage, "Third Person", "Libera câmera em terceira pessoa", "ThirdPerson", function(on)
	if not on then
		LocalPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end)
AddOnOffCard(PlayerPage, "Speed Lock", "Mantém velocidade estável sem resetar", "SpeedLock", function(on)
	if not on then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
	end
end)

local YTCard = Instance.new("Frame")
YTCard.Size = UDim2.new(1, -4, 0, 56)
YTCard.BackgroundColor3 = Theme.Card
YTCard.BorderSizePixel = 0
YTCard.Parent = MiscPage

local YTCorner = Instance.new("UICorner")
YTCorner.CornerRadius = UDim.new(0, 12)
YTCorner.Parent = YTCard

local YTTitle = Instance.new("TextLabel")
YTTitle.Size = UDim2.new(1, -110, 0, 20)
YTTitle.Position = UDim2.new(0, 14, 0, 9)
YTTitle.BackgroundTransparency = 1
YTTitle.Font = Enum.Font.GothamBold
YTTitle.Text = "YouTube • @cullinansscripts"
YTTitle.TextColor3 = Theme.Text
YTTitle.TextSize = 13
YTTitle.TextXAlignment = Enum.TextXAlignment.Left
YTTitle.Parent = YTCard

local YTDesc = Instance.new("TextLabel")
YTDesc.Size = UDim2.new(1, -110, 0, 16)
YTDesc.Position = UDim2.new(0, 14, 0, 30)
YTDesc.BackgroundTransparency = 1
YTDesc.Font = Enum.Font.Gotham
YTDesc.Text = "Clique para copiar o link do canal"
YTDesc.TextColor3 = Theme.SubText
YTDesc.TextSize = 11
YTDesc.TextXAlignment = Enum.TextXAlignment.Left
YTDesc.Parent = YTCard

local YTBtn = Instance.new("TextButton")
YTBtn.Size = UDim2.new(0, 84, 0, 32)
YTBtn.Position = UDim2.new(1, -96, 0.5, -16)
YTBtn.BackgroundColor3 = Theme.Red
YTBtn.BorderSizePixel = 0
YTBtn.Font = Enum.Font.GothamBold
YTBtn.Text = "COPIAR"
YTBtn.TextColor3 = Theme.Text
YTBtn.TextSize = 12
YTBtn.Parent = YTCard

local YTBtnCorner = Instance.new("UICorner")
YTBtnCorner.CornerRadius = UDim.new(0, 9)
YTBtnCorner.Parent = YTBtn

YTBtn.MouseButton1Click:Connect(function()
	local link = "https://youtube.com/@cullinansscripts?si=ykGEP0qgr-sPwiGZ"
	if setclipboard then
		setclipboard(link)
	end
	Notify("YouTube Copiado", "Link do canal @cullinansscripts copiado!", 3, Theme.Red)
end)

SelectTab("Main")

local function PlayIntro()
	local Overlay = Instance.new("Frame")
	Overlay.Size = UDim2.new(1, 0, 1, 0)
	Overlay.BackgroundColor3 = Color3.fromRGB(10, 11, 14)
	Overlay.BackgroundTransparency = 1
	Overlay.BorderSizePixel = 0
	Overlay.ZIndex = 100
	Overlay.Parent = ScreenGui

	local IntroPic = Instance.new("ImageLabel")
	IntroPic.Size = UDim2.new(0, 150, 0, 150)
	IntroPic.Position = UDim2.new(0.5, -75, 0.5, -95)
	IntroPic.BackgroundTransparency = 1
	IntroPic.ImageTransparency = 1
	IntroPic.Image = INTRO_IMG
	IntroPic.ScaleType = Enum.ScaleType.Fit
	IntroPic.ZIndex = 101
	IntroPic.Parent = Overlay

	local IntroCorner = Instance.new("UICorner")
	IntroCorner.CornerRadius = UDim.new(0, 22)
	IntroCorner.Parent = IntroPic

	local IntroLbl = Instance.new("TextLabel")
	IntroLbl.Size = UDim2.new(0, 300, 0, 28)
	IntroLbl.Position = UDim2.new(0.5, -150, 0.5, 68)
	IntroLbl.BackgroundTransparency = 1
	IntroLbl.Font = Enum.Font.GothamBold
	IntroLbl.Text = "CULLINANS SCRIPTS"
	IntroLbl.TextColor3 = Theme.Text
	IntroLbl.TextTransparency = 1
	IntroLbl.TextSize = 18
	IntroLbl.ZIndex = 101
	IntroLbl.Parent = Overlay

	TweenService:Create(Overlay, TweenInfo.new(0.35), {BackgroundTransparency = 0.25}):Play()
	TweenService:Create(IntroPic, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		ImageTransparency = 0,
		Size = UDim2.new(0, 170, 0, 170),
		Position = UDim2.new(0.5, -85, 0.5, -105)
	}):Play()
	TweenService:Create(IntroLbl, TweenInfo.new(0.45), {TextTransparency = 0}):Play()

	task.wait(1.75)

	local fadeOut = TweenService:Create(Overlay, TweenInfo.new(0.35), {BackgroundTransparency = 1})
	TweenService:Create(IntroPic, TweenInfo.new(0.3), {ImageTransparency = 1}):Play()
	TweenService:Create(IntroLbl, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
	fadeOut:Play()
	fadeOut.Completed:Wait()
	Overlay:Destroy()

	MainFrame.Visible = true
	Notify("Hub Carregado", "Bem-vindo ao Flee the Facility Hub!", 3.2, Theme.OnBtn)
end

task.spawn(PlayIntro)
