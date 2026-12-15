local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer

-- Muat Library UI
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Vircap02/Library/refs/heads/main/library.lua"))()

local Window = Library.new({
	judul = "Fling",
	subjudul = "Made by Virgoboy"
})

local Utama = Window:Tab("Utama")
local TargetTab = Window:Tab("Target")

-- State & Konfigurasi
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

local selectAllMode = true
local selectedPlayers: { [string]: boolean } = {}
local connections: { RBXScriptConnection } = {}
local playerToggles: { [string]: any } = {}
local allPlayersToggle: any = nil
local isSyncingTargetToggles = false

local function countSelectedPlayers(): number
	local count = 0
	for name, isChecked in pairs(selectedPlayers) do
		if isChecked and Players:FindFirstChild(name) then
			count += 1
		end
	end
	return count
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
	if not camera or not spectateEnabled then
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

-- Anti-GameplayPaused Logic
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

-- Kontrol Tab Utama
Utama:Saklar("Teleport Fling", function(on)
	flingEnabled = on
	Window:Notif("Teleport Fling: " .. (on and "ON" or "OFF"))
end)

local powerSlider = Utama:Slider("Fling Power", MIN_POWER, MAX_POWER, flingPower, function(nilai)
	flingPower = math.clamp(math.floor(nilai), MIN_POWER, MAX_POWER)
end)

Utama:Tombol("Tambah Power (+500)", function()
	flingPower = math.clamp(flingPower + STEP_POWER, MIN_POWER, MAX_POWER)
	pcall(function()
		if powerSlider and powerSlider.Set then
			powerSlider:Set(flingPower)
		end
	end)
	Window:Notif("Fling Power: " .. tostring(flingPower))
end)

Utama:Tombol("Kurangi Power (-500)", function()
	flingPower = math.clamp(flingPower - STEP_POWER, MIN_POWER, MAX_POWER)
	pcall(function()
		if powerSlider and powerSlider.Set then
			powerSlider:Set(flingPower)
		end
	end)
	Window:Notif("Fling Power: " .. tostring(flingPower))
end)

Utama:Saklar("Spectate Target", function(on)
	spectateEnabled = on
	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	else
		resetCameraToLocalPlayer()
	end
end)

Utama:Saklar("Anti-GameplayPaused", function(on)
	antiGameplayPaused = on
	if antiGameplayPaused then
		enforceUnpaused()
	else
		pcall(function()
			GuiService:SetGameplayPausedNotificationEnabled(true)
		end)
	end
end)

-- Server Hop Function
local function doServerHop()
	if isHopping then
		return
	end
	isHopping = true
	flingEnabled = false
	spectateEnabled = false
	resetCameraToLocalPlayer()
	Window:Notif("Mencari server baru...")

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

		if #availableServers > 0 then
			local chosenId = availableServers[math.random(1, #availableServers)]
			Window:Notif("Melakukan Server Hop...")
			TeleportService:TeleportToPlaceInstance(placeId, chosenId, LocalPlayer)
		else
			Window:Notif("Fallback Teleport...")
			TeleportService:Teleport(placeId, LocalPlayer)
		end

		task.wait(5)
		isHopping = false
	end)
end

Utama:Tombol("Server Hop", function()
	doServerHop()
end)

-- Kontrol Tab Target
local function setToggleState(toggleObj, state: boolean)
	if not toggleObj then
		return
	end
	pcall(function()
		if toggleObj.Set then
			toggleObj:Set(state)
		elseif toggleObj.SetState then
			toggleObj:SetState(state)
		end
	end)
end

local function refreshPlayerTargetToggles()
	isSyncingTargetToggles = true

	for name, _ in pairs(selectedPlayers) do
		if not Players:FindFirstChild(name) then
			selectedPlayers[name] = nil
		end
	end

	if countSelectedPlayers() == 0 then
		selectAllMode = true
	end

	setToggleState(allPlayersToggle, selectAllMode)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and not playerToggles[plr.Name] then
			local label = plr.DisplayName .. " (@" .. plr.Name .. ")"
			playerToggles[plr.Name] = TargetTab:Saklar(label, function(on)
				if isSyncingTargetToggles then
					return
				end
				isSyncingTargetToggles = true

				if on then
					selectAllMode = false
					selectedPlayers[plr.Name] = true
					setToggleState(allPlayersToggle, false)
				else
					selectedPlayers[plr.Name] = nil
					if countSelectedPlayers() == 0 then
						selectAllMode = true
						setToggleState(allPlayersToggle, true)
					end
				end

				targetIndex = 1
				isSyncingTargetToggles = false

				if spectateEnabled then
					updateSpectateCamera(activeSpectateHum)
				end
			end)
		end
	end

	for name, toggleObj in pairs(playerToggles) do
		if not Players:FindFirstChild(name) then
			pcall(function()
				if toggleObj.Destroy then
					toggleObj:Destroy()
				elseif toggleObj.Remove then
					toggleObj:Remove()
				end
			end)
			playerToggles[name] = nil
		else
			setToggleState(toggleObj, (not selectAllMode) and (selectedPlayers[name] == true))
		end
	end

	isSyncingTargetToggles = false
end

allPlayersToggle = TargetTab:Saklar("All Players", function(on)
	if isSyncingTargetToggles then
		return
	end
	isSyncingTargetToggles = true

	if on then
		selectAllMode = true
		table.clear(selectedPlayers)
		for name, toggleObj in pairs(playerToggles) do
			if Players:FindFirstChild(name) then
				setToggleState(toggleObj, false)
			end
		end
	elseif countSelectedPlayers() == 0 then
		selectAllMode = true
		setToggleState(allPlayersToggle, true)
	end

	targetIndex = 1
	isSyncingTargetToggles = false

	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	end
end)

TargetTab:Tombol("Refresh Daftar Pemain", function()
	refreshPlayerTargetToggles()
	Window:Notif("Daftar pemain diperbarui.")
end)

table.insert(connections, Players.PlayerAdded:Connect(refreshPlayerTargetToggles))
table.insert(connections, Players.PlayerRemoving:Connect(refreshPlayerTargetToggles))
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.15)
	if spectateEnabled then
		updateSpectateCamera(activeSpectateHum)
	else
		resetCameraToLocalPlayer()
	end
end))
refreshPlayerTargetToggles()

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

-- Teleport Fling Loop
table.insert(connections, RunService.Heartbeat:Connect(function()
	if not flingEnabled or isFlingingStep then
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
