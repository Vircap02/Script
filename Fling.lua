local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Bersihkan GUI lama jika eksekusi ulang
if PlayerGui:FindFirstChild("FLNX_TeleportFling") then
	PlayerGui.FLNX_TeleportFling:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FLNX_TeleportFling"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

-- Main Frame (Centered dengan AnchorPoint 0.5, 0.5)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.Size = UDim2.new(0, 270, 0, 465)
mainFrame.Active = true
mainFrame.Parent = screenGui

-- Auto Scale untuk layar HP / Tablet / PC
local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function updateResponsiveScale()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local vp = camera.ViewportSize
	local maxHeightScale = (vp.Y * 0.86) / 465
	local maxWidthScale = (vp.X * 0.88) / 270
	uiScale.Scale = math.clamp(math.min(maxHeightScale, maxWidthScale, 1.05), 0.62, 1.05)
end

updateResponsiveScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
end

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = mainFrame

local bgGradient = Instance.new("UIGradient")
bgGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 150, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 50, 255)),
})
bgGradient.Parent = mainFrame

-- Header Drag Zone
local headerBar = Instance.new("TextButton")
headerBar.Name = "HeaderBar"
headerBar.BackgroundTransparency = 1
headerBar.Text = ""
headerBar.AutoButtonColor = false
headerBar.Position = UDim2.new(0, 0, 0, 0)
headerBar.Size = UDim2.new(1, 0, 0, 44)
headerBar.Parent = mainFrame

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0.06, 0, 0, 4)
titleLabel.Size = UDim2.new(0.56, 0, 0, 36)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.Text = "FLN-X (TP)"
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 22
titleLabel.Parent = headerBar

-- Minimize Button (—)
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeButton"
minimizeBtn.Position = UDim2.new(1, -80, 0, 5)
minimizeBtn.Size = UDim2.new(0, 34, 0, 34)
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 75)
minimizeBtn.TextSize = 18
minimizeBtn.ZIndex = 3
minimizeBtn.Parent = headerBar

local minBtnCorner = Instance.new("UICorner")
minBtnCorner.CornerRadius = UDim.new(0, 9)
minBtnCorner.Parent = minimizeBtn

-- Close Button (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
closeBtn.TextSize = 18
closeBtn.ZIndex = 3
closeBtn.Parent = headerBar

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 9)
closeBtnCorner.Parent = closeBtn

-- Toggle ON/OFF Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Position = UDim2.new(0.08, 0, 0.115, 0)
toggleBtn.Size = UDim2.new(0.84, 0, 0.092, 0)
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
toggleBtn.TextSize = 22
toggleBtn.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 12)
toggleCorner.Parent = toggleBtn

-- Fling Power Label
local powerLabel = Instance.new("TextLabel")
powerLabel.BackgroundTransparency = 1
powerLabel.Position = UDim2.new(0.08, 0, 0.215, 0)
powerLabel.Size = UDim2.new(0.84, 0, 0.055, 0)
powerLabel.Font = Enum.Font.SourceSansBold
powerLabel.Text = "Fling Power:"
powerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
powerLabel.TextSize = 17
powerLabel.Parent = mainFrame

-- Fling Power Input (1 - 10000)
local powerBox = Instance.new("TextBox")
powerBox.Position = UDim2.new(0.08, 0, 0.275, 0)
powerBox.Size = UDim2.new(0.84, 0, 0.075, 0)
powerBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
powerBox.Font = Enum.Font.SourceSansBold
powerBox.PlaceholderText = "1 - 10000"
powerBox.Text = "3500"
powerBox.TextColor3 = Color3.fromRGB(255, 255, 255)
powerBox.TextSize = 18
powerBox.ClearTextOnFocus = false
powerBox.Parent = mainFrame

local powerCorner = Instance.new("UICorner")
powerCorner.CornerRadius = UDim.new(0, 12)
powerCorner.Parent = powerBox

-- + and - Buttons
local plusBtn = Instance.new("TextButton")
plusBtn.Position = UDim2.new(0.08, 0, 0.362, 0)
plusBtn.Size = UDim2.new(0.39, 0, 0.075, 0)
plusBtn.Font = Enum.Font.SourceSansBold
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
plusBtn.TextSize = 24
plusBtn.Parent = mainFrame

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 12)
plusCorner.Parent = plusBtn

local minusBtn = Instance.new("TextButton")
minusBtn.Position = UDim2.new(0.53, 0, 0.362, 0)
minusBtn.Size = UDim2.new(0.39, 0, 0.075, 0)
minusBtn.Font = Enum.Font.SourceSansBold
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
minusBtn.TextSize = 24
minusBtn.Parent = mainFrame

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 12)
minusCorner.Parent = minusBtn

-- Multi-Select Dropdown Target Selector
local selectAllMode = true
local selectedPlayers: { [string]: boolean } = {} -- [player.Name] = true
local dropdownOpen = false

local dropdownBtn = Instance.new("TextButton")
dropdownBtn.Name = "DropdownButton"
dropdownBtn.Position = UDim2.new(0.08, 0, 0.452, 0)
dropdownBtn.Size = UDim2.new(0.84, 0, 0.082, 0)
dropdownBtn.Font = Enum.Font.SourceSansBold
dropdownBtn.Text = "Targets: All Players ▼"
dropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dropdownBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 55)
dropdownBtn.TextScaled = true
dropdownBtn.Parent = mainFrame

local dropTextConstraint = Instance.new("UITextSizeConstraint")
dropTextConstraint.MaxTextSize = 16
dropTextConstraint.MinTextSize = 11
dropTextConstraint.Parent = dropdownBtn

local dropdownCorner = Instance.new("UICorner")
dropdownCorner.CornerRadius = UDim.new(0, 10)
dropdownCorner.Parent = dropdownBtn

local dropdownPanel = Instance.new("Frame")
dropdownPanel.Name = "DropdownPanel"
dropdownPanel.Position = UDim2.new(0.08, 0, 0.545, 0)
dropdownPanel.Size = UDim2.new(0.84, 0, 0.34, 0)
dropdownPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
dropdownPanel.BorderSizePixel = 0
dropdownPanel.Visible = false
dropdownPanel.ZIndex = 10
dropdownPanel.Parent = mainFrame

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = dropdownPanel

local dropdownList = Instance.new("ScrollingFrame")
dropdownList.Name = "DropdownList"
dropdownList.Position = UDim2.new(0, 0, 0, 0)
dropdownList.Size = UDim2.new(1, 0, 0.78, 0)
dropdownList.BackgroundTransparency = 1
dropdownList.BorderSizePixel = 0
dropdownList.ZIndex = 11
dropdownList.ScrollBarThickness = 5
dropdownList.ScrollingDirection = Enum.ScrollingDirection.Y
dropdownList.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
dropdownList.CanvasSize = UDim2.new(0, 0, 0, 0)
dropdownList.Parent = dropdownPanel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = dropdownList

local doneDropdownBtn = Instance.new("TextButton")
doneDropdownBtn.Name = "DoneDropdownButton"
doneDropdownBtn.Position = UDim2.new(0.04, 0, 0.80, 0)
doneDropdownBtn.Size = UDim2.new(0.92, 0, 0.17, 0)
doneDropdownBtn.Font = Enum.Font.SourceSansBold
doneDropdownBtn.Text = "Done"
doneDropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
doneDropdownBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
doneDropdownBtn.TextSize = 15
doneDropdownBtn.ZIndex = 12
doneDropdownBtn.Parent = dropdownPanel

local doneCorner = Instance.new("UICorner")
doneCorner.CornerRadius = UDim.new(0, 7)
doneCorner.Parent = doneDropdownBtn

-- Spectate Toggle Button
local spectateBtn = Instance.new("TextButton")
spectateBtn.Name = "SpectateButton"
spectateBtn.Position = UDim2.new(0.08, 0, 0.548, 0)
spectateBtn.Size = UDim2.new(0.84, 0, 0.08, 0)
spectateBtn.Font = Enum.Font.SourceSansBold
spectateBtn.Text = "Spectate: OFF"
spectateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spectateBtn.BackgroundColor3 = Color3.fromRGB(55, 45, 115)
spectateBtn.TextScaled = true
spectateBtn.Parent = mainFrame

local spectateConstraint = Instance.new("UITextSizeConstraint")
spectateConstraint.MaxTextSize = 16
spectateConstraint.MinTextSize = 11
spectateConstraint.Parent = spectateBtn

local spectateCorner = Instance.new("UICorner")
spectateCorner.CornerRadius = UDim.new(0, 10)
spectateCorner.Parent = spectateBtn

-- Anti-GameplayPaused Toggle Button
local antiPauseBtn = Instance.new("TextButton")
antiPauseBtn.Name = "AntiPauseButton"
antiPauseBtn.Position = UDim2.new(0.08, 0, 0.640, 0)
antiPauseBtn.Size = UDim2.new(0.84, 0, 0.08, 0)
antiPauseBtn.Font = Enum.Font.SourceSansBold
antiPauseBtn.Text = "Anti-GameplayPaused: ON"
antiPauseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
antiPauseBtn.BackgroundColor3 = Color3.fromRGB(0, 135, 110)
antiPauseBtn.TextScaled = true
antiPauseBtn.Parent = mainFrame

local antiPauseConstraint = Instance.new("UITextSizeConstraint")
antiPauseConstraint.MaxTextSize = 16
antiPauseConstraint.MinTextSize = 11
antiPauseConstraint.Parent = antiPauseBtn

local antiPauseCorner = Instance.new("UICorner")
antiPauseCorner.CornerRadius = UDim.new(0, 10)
antiPauseCorner.Parent = antiPauseBtn

-- Server Hop Button
local serverHopBtn = Instance.new("TextButton")
serverHopBtn.Name = "ServerHopButton"
serverHopBtn.Position = UDim2.new(0.08, 0, 0.732, 0)
serverHopBtn.Size = UDim2.new(0.84, 0, 0.082, 0)
serverHopBtn.Font = Enum.Font.SourceSansBold
serverHopBtn.Text = "Server Hop"
serverHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
serverHopBtn.BackgroundColor3 = Color3.fromRGB(255, 130, 0)
serverHopBtn.TextSize = 18
serverHopBtn.Parent = mainFrame

local hopCorner = Instance.new("UICorner")
hopCorner.CornerRadius = UDim.new(0, 10)
hopCorner.Parent = serverHopBtn

-- Credit Label
local creditLabel = Instance.new("TextLabel")
creditLabel.BackgroundTransparency = 1
creditLabel.Position = UDim2.new(0.08, 0, 0.905, 0)
creditLabel.Size = UDim2.new(0.84, 0, 0.07, 0)
creditLabel.Font = Enum.Font.SourceSans
creditLabel.Text = "Credit: x3fr (on YouTube)"
creditLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
creditLabel.TextSize = 15
creditLabel.Parent = mainFrame

local creditGradient = Instance.new("UIGradient")
creditGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
})
creditGradient.Parent = creditLabel

task.spawn(function()
	while screenGui.Parent do
		creditGradient.Rotation = (creditGradient.Rotation + 1) % 360
		task.wait(0.03)
	end
end)

-- Floating Restore Button
local restoreBtn = Instance.new("TextButton")
restoreBtn.Name = "RestoreButton"
restoreBtn.AnchorPoint = Vector2.new(0.5, 0.5)
restoreBtn.Position = UDim2.new(0.12, 0, 0.78, 0)
restoreBtn.Size = UDim2.new(0, 54, 0, 54)
restoreBtn.BackgroundColor3 = Color3.fromRGB(0, 110, 240)
restoreBtn.Font = Enum.Font.SourceSansBold
restoreBtn.Text = "FLN"
restoreBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
restoreBtn.TextSize = 16
restoreBtn.Visible = false
restoreBtn.Active = true
restoreBtn.Parent = screenGui

local restoreCorner = Instance.new("UICorner")
restoreCorner.CornerRadius = UDim.new(1, 0)
restoreCorner.Parent = restoreBtn

local restoreStroke = Instance.new("UIStroke")
restoreStroke.Color = Color3.fromRGB(255, 255, 255)
restoreStroke.Thickness = 2
restoreStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
restoreStroke.Parent = restoreBtn

-- State & Connections
local MIN_POWER = 1
local MAX_POWER = 10000
local STEP_POWER = 500

local flingEnabled = false
local spectateEnabled = false
local flingPower = 3500
local antiGameplayPaused = true
local isHopping = false
local isFlingingStep = false
local targetIndex = 1
local activeSpectateHum: Humanoid? = nil
local connections: { RBXScriptConnection } = {}

local function countSelectedPlayers(): number
	local count = 0
	for name, isChecked in pairs(selectedPlayers) do
		if isChecked and Players:FindFirstChild(name) then
			count += 1
		end
	end
	return count
end

local function updateDropdownButtonText()
	local arrow = dropdownOpen and "▲" or "▼"
	if selectAllMode or countSelectedPlayers() == 0 then
		dropdownBtn.Text = "Targets: All Players " .. arrow
	else
		local count = countSelectedPlayers()
		if count == 1 then
			for name, isChecked in pairs(selectedPlayers) do
				if isChecked and Players:FindFirstChild(name) then
					dropdownBtn.Text = "Target: " .. name .. " " .. arrow
					break
				end
			end
		else
			dropdownBtn.Text = "Targets: " .. tostring(count) .. " Selected " .. arrow
		end
	end
end

local function resetCameraToLocalPlayer()
	local camera = workspace.CurrentCamera
	local myChar = LocalPlayer.Character
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if camera then
		camera.CameraType = Enum.CameraType.Custom
		if myHum then
			camera.CameraSubject = myHum
		end
	end
end

local function updateSpectateCamera(preferredHum: Humanoid?)
	local camera = workspace.CurrentCamera
	if not camera or not spectateEnabled or not screenGui.Parent then
		return
	end

	local targetHum: Humanoid? = nil

	if not selectAllMode and countSelectedPlayers() > 0 then
		if preferredHum and preferredHum.Parent and preferredHum.Health > 0 then
			local ownerPlr = Players:GetPlayerFromCharacter(preferredHum.Parent)
			if ownerPlr and selectedPlayers[ownerPlr.Name] then
				targetHum = preferredHum
			end
		end
		if not targetHum then
			for name, isChecked in pairs(selectedPlayers) do
				if isChecked then
					local plr = Players:FindFirstChild(name)
					if plr and plr.Character then
						local hum = plr.Character:FindFirstChildOfClass("Humanoid")
						if hum and hum.Health > 0 then
							targetHum = hum
							break
						end
					end
				end
			end
		end
	else
		if preferredHum and preferredHum.Parent and preferredHum.Health > 0 then
			targetHum = preferredHum
		else
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					local hum = plr.Character:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 then
						targetHum = hum
						break
					end
				end
			end
		end
	end

	if targetHum then
		camera.CameraType = Enum.CameraType.Custom
		camera.CameraSubject = targetHum
	else
		resetCameraToLocalPlayer()
	end
end

-- Infinite Yield Style Anti-GameplayPaused Logic
local function enforceUnpaused()
	if not antiGameplayPaused then
		return
	end
	if LocalPlayer.GameplayPaused then
		pcall(function()
			LocalPlayer.GameplayPaused = false
		end)
	end
	pcall(function()
		GuiService:SetGameplayPausedNotificationEnabled(false)
	end)
end

enforceUnpaused()
table.insert(connections, LocalPlayer:GetPropertyChangedSignal("GameplayPaused"):Connect(enforceUnpaused))

spectateBtn.MouseButton1Click:Connect(function()
	spectateEnabled = not spectateEnabled
	spectateBtn.Text = "Spectate: " .. (spectateEnabled and "ON" or "OFF")
	spectateBtn.BackgroundColor3 = spectateEnabled
		and Color3.fromRGB(0, 145, 220)
		or Color3.fromRGB(55, 45, 115)

	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	else
		resetCameraToLocalPlayer()
	end
end)

antiPauseBtn.MouseButton1Click:Connect(function()
	antiGameplayPaused = not antiGameplayPaused
	antiPauseBtn.Text = "Anti-GameplayPaused: " .. (antiGameplayPaused and "ON" or "OFF")
	antiPauseBtn.BackgroundColor3 = antiGameplayPaused
		and Color3.fromRGB(0, 135, 110)
		or Color3.fromRGB(85, 85, 95)

	if antiGameplayPaused then
		enforceUnpaused()
	else
		pcall(function()
			GuiService:SetGameplayPausedNotificationEnabled(true)
		end)
	end
end)

-- Universal PC Mouse + Mobile Touch Drag Helper
local function makeDraggable(dragHandle: GuiObject, targetGui: GuiObject, onTapCallback: (() -> ())?)
	local dragging = false
	local moved = false
	local activeInputType: Enum.UserInputType? = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

	local function clampToScreen(pos: UDim2): UDim2
		local camera = workspace.CurrentCamera
		if not camera then
			return pos
		end
		local vp = camera.ViewportSize
		local absSize = targetGui.AbsoluteSize
		local halfW = absSize.X * 0.5
		local halfH = absSize.Y * 0.5

		local targetX = (pos.X.Scale * vp.X) + pos.X.Offset
		local targetY = (pos.Y.Scale * vp.Y) + pos.Y.Offset

		local clampedX = math.clamp(targetX, halfW + 6, math.max(halfW + 6, vp.X - halfW - 6))
		local clampedY = math.clamp(targetY, halfH + 6, math.max(halfH + 6, vp.Y - halfH - 6))

		return UDim2.new(0, clampedX, 0, clampedY)
	end

	local function applyDelta(currentPos: Vector2)
		if not dragging then
			return
		end
		local delta = currentPos - dragStart
		if delta.Magnitude > 5 then
			moved = true
		end
		if moved then
			local newPos = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			targetGui.Position = clampToScreen(newPos)
		end
	end

	table.insert(connections, dragHandle.InputBegan:Connect(function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			moved = false
			activeInputType = input.UserInputType
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = targetGui.Position
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input: InputObject)
		if not dragging then
			return
		end
		if
			(activeInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
			or (activeInputType == Enum.UserInputType.Touch and input.UserInputType == Enum.UserInputType.Touch)
		then
			applyDelta(Vector2.new(input.Position.X, input.Position.Y))
		end
	end))

	-- Fallback khusus gerakan mouse di PC
	if Mouse then
		table.insert(connections, Mouse.Move:Connect(function()
			if dragging and activeInputType == Enum.UserInputType.MouseButton1 then
				applyDelta(Vector2.new(Mouse.X, Mouse.Y))
			end
		end))
	end

	table.insert(connections, UserInputService.InputEnded:Connect(function(input: InputObject)
		if dragging and input.UserInputType == activeInputType then
			dragging = false
			activeInputType = nil
			if not moved and onTapCallback then
				onTapCallback()
			end
		end
	end))
end

local function setMinimized(minimized: boolean)
	mainFrame.Visible = not minimized
	restoreBtn.Visible = minimized
end

makeDraggable(headerBar, mainFrame, nil)
makeDraggable(restoreBtn, restoreBtn, function()
	setMinimized(false)
end)

local function closeGui()
	flingEnabled = false
	spectateEnabled = false
	resetCameraToLocalPlayer()
	for _, conn in ipairs(connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
end

minimizeBtn.MouseButton1Click:Connect(function()
	setMinimized(true)
end)

closeBtn.MouseButton1Click:Connect(closeGui)

local function setDropdownOpen(openState: boolean)
	dropdownOpen = openState
	dropdownPanel.Visible = dropdownOpen
	spectateBtn.Visible = not dropdownOpen
	antiPauseBtn.Visible = not dropdownOpen
	serverHopBtn.Visible = not dropdownOpen
	creditLabel.Visible = not dropdownOpen
	updateDropdownButtonText()
end

local refreshDropdown: () -> ()

local function createAllOptionButton(order: number)
	local optionBtn = Instance.new("TextButton")
	optionBtn.Size = UDim2.new(1, -10, 0, 32)
	optionBtn.Position = UDim2.new(0, 5, 0, 0)
	optionBtn.LayoutOrder = order
	optionBtn.Font = Enum.Font.SourceSansBold
	optionBtn.Text = (selectAllMode and "[✓] " or "[ ] ") .. "All Players"
	optionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	optionBtn.TextScaled = true
	optionBtn.ZIndex = 12
	optionBtn.BackgroundColor3 = selectAllMode
		and Color3.fromRGB(0, 130, 220)
		or Color3.fromRGB(45, 45, 70)
	optionBtn.Parent = dropdownList

	local optConstraint = Instance.new("UITextSizeConstraint")
	optConstraint.MaxTextSize = 15
	optConstraint.MinTextSize = 10
	optConstraint.Parent = optionBtn

	local optCorner = Instance.new("UICorner")
	optCorner.CornerRadius = UDim.new(0, 7)
	optCorner.Parent = optionBtn

	optionBtn.MouseButton1Click:Connect(function()
		selectAllMode = true
		table.clear(selectedPlayers)
		targetIndex = 1
		refreshDropdown()
		if spectateEnabled then
			updateSpectateCamera(activeSpectateHum)
		end
	end)
end

local function createPlayerOptionButton(plr: Player, order: number)
	local isChecked = selectedPlayers[plr.Name] == true
	local optionBtn = Instance.new("TextButton")
	optionBtn.Size = UDim2.new(1, -10, 0, 32)
	optionBtn.Position = UDim2.new(0, 5, 0, 0)
	optionBtn.LayoutOrder = order
	optionBtn.Font = Enum.Font.SourceSansBold
	optionBtn.Text = (isChecked and "[✓] " or "[ ] ") .. plr.DisplayName .. " (@" .. plr.Name .. ")"
	optionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	optionBtn.TextScaled = true
	optionBtn.ZIndex = 12
	optionBtn.BackgroundColor3 = isChecked
		and Color3.fromRGB(0, 130, 220)
		or Color3.fromRGB(45, 45, 70)
	optionBtn.Parent = dropdownList

	local optConstraint = Instance.new("UITextSizeConstraint")
	optConstraint.MaxTextSize = 15
	optConstraint.MinTextSize = 10
	optConstraint.Parent = optionBtn

	local optCorner = Instance.new("UICorner")
	optCorner.CornerRadius = UDim.new(0, 7)
	optCorner.Parent = optionBtn

	optionBtn.MouseButton1Click:Connect(function()
		selectAllMode = false
		selectedPlayers[plr.Name] = not (selectedPlayers[plr.Name] == true)
		if not selectedPlayers[plr.Name] then
			selectedPlayers[plr.Name] = nil
		end
		if countSelectedPlayers() == 0 then
			selectAllMode = true
		end
		targetIndex = 1
		refreshDropdown()
		if spectateEnabled then
			updateSpectateCamera(activeSpectateHum)
		end
	end)
end

refreshDropdown = function()
	if not screenGui.Parent then
		return
	end

	for _, child in ipairs(dropdownList:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	for name, _ in pairs(selectedPlayers) do
		if not Players:FindFirstChild(name) then
			selectedPlayers[name] = nil
		end
	end

	if countSelectedPlayers() == 0 then
		selectAllMode = true
	end

	createAllOptionButton(1)

	local order = 2
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			createPlayerOptionButton(plr, order)
			order += 1
		end
	end

	dropdownList.CanvasSize = UDim2.new(0, 0, 0, order * 37)
	updateDropdownButtonText()
end

dropdownBtn.MouseButton1Click:Connect(function()
	refreshDropdown()
	setDropdownOpen(not dropdownOpen)
end)

doneDropdownBtn.MouseButton1Click:Connect(function()
	setDropdownOpen(false)
end)

table.insert(connections, Players.PlayerAdded:Connect(refreshDropdown))
table.insert(connections, Players.PlayerRemoving:Connect(refreshDropdown))
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.15)
	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	else
		resetCameraToLocalPlayer()
	end
end))
refreshDropdown()

-- Server Hop Function
local function doServerHop()
	if isHopping then
		return
	end
	isHopping = true
	flingEnabled = false
	spectateEnabled = false
	resetCameraToLocalPlayer()
	toggleBtn.Text = "OFF"
	toggleBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
	spectateBtn.Text = "Spectate: OFF"
	spectateBtn.BackgroundColor3 = Color3.fromRGB(55, 45, 115)
	serverHopBtn.Text = "Searching Server..."

	task.spawn(function()
		local placeId = game.PlaceId
		local currentJobId = game.JobId
		local availableServers = {}
		local cursor = ""

		for _ = 1, 2 do
			local url = string.format(
				"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
				placeId,
				cursor ~= "" and ("&cursor=" .. cursor) or ""
			)

			local ok, response = pcall(function()
				return game:HttpGet(url)
			end)

			if ok and response then
				local decodedOk, data = pcall(function()
					return HttpService:JSONDecode(response)
				end)

				if decodedOk and data and data.data then
					for _, server in ipairs(data.data) do
						if
							type(server) == "table"
							and server.id ~= currentJobId
							and tonumber(server.playing)
							and tonumber(server.maxPlayers)
							and server.playing < server.maxPlayers
						then
							table.insert(availableServers, server.id)
						end
					end

					if data.nextPageCursor and data.nextPageCursor ~= "" then
						cursor = data.nextPageCursor
					else
						break
					end
				else
					break
				end
			else
				break
			end
		end

		if not screenGui.Parent then
			return
		end

		if #availableServers > 0 then
			local chosenId = availableServers[math.random(1, #availableServers)]
			serverHopBtn.Text = "Hopping..."
			TeleportService:TeleportToPlaceInstance(placeId, chosenId, LocalPlayer)
		else
			serverHopBtn.Text = "Fallback Teleport..."
			TeleportService:Teleport(placeId, LocalPlayer)
		end

		task.wait(5)
		if serverHopBtn and serverHopBtn.Parent then
			serverHopBtn.Text = "Server Hop"
		end
		isHopping = false
	end)
end

serverHopBtn.MouseButton1Click:Connect(doServerHop)

-- UI Controls
toggleBtn.MouseButton1Click:Connect(function()
	flingEnabled = not flingEnabled
	toggleBtn.Text = flingEnabled and "ON" or "OFF"
	toggleBtn.BackgroundColor3 = flingEnabled
		and Color3.fromRGB(0, 150, 0)
		or Color3.fromRGB(150, 0, 0)
end)

plusBtn.MouseButton1Click:Connect(function()
	flingPower = math.clamp(flingPower + STEP_POWER, MIN_POWER, MAX_POWER)
	powerBox.Text = tostring(flingPower)
end)

minusBtn.MouseButton1Click:Connect(function()
	flingPower = math.clamp(flingPower - STEP_POWER, MIN_POWER, MAX_POWER)
	powerBox.Text = tostring(flingPower)
end)

powerBox.FocusLost:Connect(function()
	local parsed = tonumber(powerBox.Text)
	if parsed then
		flingPower = math.clamp(math.floor(parsed), MIN_POWER, MAX_POWER)
		powerBox.Text = tostring(flingPower)
	else
		powerBox.Text = tostring(flingPower)
	end
end)

-- Helper untuk mendapatkan daftar target HRP yang valid
local function getTargetRoots(): { BasePart }
	local roots = {}

	if selectAllMode or countSelectedPlayers() == 0 then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					table.insert(roots, hrp)
				end
			end
		end
	else
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and selectedPlayers[plr.Name] and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					table.insert(roots, hrp)
				end
			end
		end
	end

	return roots
end

-- Teleport Fling Loop (Bergilir 1 target per putaran agar semua player terpilih kena)
table.insert(connections, RunService.Heartbeat:Connect(function()
	if not flingEnabled or not screenGui.Parent or isFlingingStep then
		if spectateEnabled then
			updateSpectateCamera(activeSpectateHum)
		end
		return
	end

	if antiGameplayPaused and LocalPlayer.GameplayPaused then
		enforceUnpaused()
	end

	local myChar = LocalPlayer.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
	if not myHrp or not myHum or myHum.Health <= 0 then
		return
	end

	local targets = getTargetRoots()
	if #targets == 0 then
		activeSpectateHum = nil
		if spectateEnabled then
			updateSpectateCamera(nil)
		end
		return
	end

	if targetIndex > #targets then
		targetIndex = 1
	end

	local targetHrp = targets[targetIndex]
	local targetChar = targetHrp.Parent
	local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
	activeSpectateHum = targetHum

	targetIndex += 1
	if targetIndex > #targets then
		targetIndex = 1
	end

	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	end

	isFlingingStep = true

	local savedCFrame = myHrp.CFrame
	local powerRatio = flingPower / MAX_POWER
	local pushSpeed = 650 + (flingPower * 1.4)
	local liftSpeed = 850 + (flingPower * 1.8)
	local spinSpeed = 1400 + (flingPower * 3.2)

	local predictedPos = targetHrp.Position + (targetHrp.AssemblyLinearVelocity * 0.1)
	myHrp.CFrame = CFrame.new(predictedPos) * CFrame.Angles(
		math.rad(targetIndex * 35),
		math.rad(targetIndex * 55),
		math.rad(targetIndex * 35)
	)
	myHrp.AssemblyLinearVelocity = Vector3.new(
		pushSpeed * (0.35 + powerRatio),
		liftSpeed,
		-pushSpeed * (0.35 + powerRatio)
	)
	myHrp.AssemblyAngularVelocity = Vector3.new(spinSpeed, spinSpeed, spinSpeed)

	RunService.Stepped:Wait()

	if myHrp and myHrp.Parent then
		myHrp.AssemblyLinearVelocity = Vector3.zero
		myHrp.AssemblyAngularVelocity = Vector3.zero
		myHrp.CFrame = savedCFrame
	end

	isFlingingStep = false
end))