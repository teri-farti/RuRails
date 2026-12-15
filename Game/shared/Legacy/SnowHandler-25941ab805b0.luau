local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local camera = Workspace.CurrentCamera

-- CONFIGURATION
local SNOW_DENSITY = 150
local SNOW_AREA = 100
local SNOW_HEIGHT = 25
local WIND_STRENGTH = Vector3.new(1, 0, 0)
local CHECK_INDOORS_INTERVAL = 2

-- POOL
local Snowflakes = {}
local ActiveFlakes = {}

-- Raycast params
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams.IgnoreWater = true
raycastParams.FilterDescendantsInstances = {camera}

-- Snowflake template
local function createSnowflake()
	local part = Instance.new("Part")
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1)
	part.Transparency = 1
	part.Shape = Enum.PartType.Ball
	part.CastShadow = false
	part.Name = "Snowflake"
	part.Parent = workspace.Terrain
	return part
end

local function getFlake()
	for _, flake in pairs(Snowflakes) do
		if not ActiveFlakes[flake] then
			ActiveFlakes[flake] = true
			flake.Transparency = 0
			return flake
		end
	end
	local flake = createSnowflake()
	table.insert(Snowflakes, flake)
	ActiveFlakes[flake] = true
	flake.Transparency = 0
	return flake
end

local function releaseFlake(flake)
	flake.Transparency = 1
	ActiveFlakes[flake] = nil
end

-- Fade-out function
local function fadeAndRemove(part, duration)
	local start = tick()
	local endTime = start + duration
	local origTransparency = part.Transparency
	RunService.Heartbeat:Connect(function()
		if not part or not part.Parent then return end
		local now = tick()
		if now >= endTime then
			part:Destroy()
			return
		end
		local alpha = (now - start) / duration
		part.Transparency = origTransparency + alpha * (1 - origTransparency)
	end)
end

-- Check if player is indoors
local function isOutdoors(position)
	local origin = position
	local direction = Vector3.new(0, SNOW_HEIGHT, 0)
	local result = workspace:Raycast(origin, direction, raycastParams)
	return not result
end

-- Main loop
local lastIndoorCheck = 0
local isIndoors = false

RunService.RenderStepped:Connect(function()
	local now = tick()

	if now - lastIndoorCheck >= CHECK_INDOORS_INTERVAL then
		isIndoors = not isOutdoors(camera.CFrame.Position)
		lastIndoorCheck = now
	end

	if isIndoors then return end

	for _ = 1, SNOW_DENSITY do
		if math.random() < 0.05 then
			local flake = getFlake()
			local origin = camera.CFrame.Position + Vector3.new(
				math.random(-SNOW_AREA, SNOW_AREA),
				SNOW_HEIGHT,
				math.random(-SNOW_AREA, SNOW_AREA)
			)

			local drift = Vector3.new(
				math.random(-2, 2) / 10,
				-1,
				math.random(-2, 2) / 10
			) + WIND_STRENGTH * 0.1

			local startTime = tick()
			local position = origin
			flake.Position = origin

			-- Simulate fall
			task.spawn(function()
				local hitDetected = false
				while not hitDetected and tick() - startTime < 4 do
					local ray = workspace:Raycast(position, drift.Unit * 0.8, raycastParams)
					if ray then
						hitDetected = true
						local hit = ray.Instance
						local hitModel = hit:FindFirstAncestorOfClass("Model")

						-- Check if it's a character
						if hitModel and hitModel:FindFirstChild("Humanoid") then
							local root = hitModel:FindFirstChild("Torso") or hitModel:FindFirstChild("HumanoidRootPart") or hit
							local clone = flake:Clone()
							clone.Anchored = false
							clone.CanCollide = false
							clone.CFrame = CFrame.new(ray.Position)
							clone.Parent = workspace

							local weld = Instance.new("WeldConstraint")
							weld.Part0 = clone
							weld.Part1 = root
							weld.Parent = clone

							fadeAndRemove(clone, 2)
						end
					else
						position += drift
						flake.Position = position
						RunService.Heartbeat:Wait()
					end
				end
				releaseFlake(flake)
			end)
		end
	end
end)
