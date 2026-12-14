local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

-- Функция создания черного следа
local function createFootprint(position, normal)
	local footprint = Instance.new("Part")
	footprint.Size = Vector3.new(1, 0.1, 1)
	footprint.Anchored = true
	footprint.CanCollide = false
	footprint.Material = Enum.Material.SmoothPlastic
	footprint.Color = Color3.fromRGB(53, 53, 53)
	footprint.Transparency = 0.6
	footprint.CastShadow = false

	-- ставим на поверхность (по нормали)
	local up = normal.Unit
	local forward = Vector3.new(0, 0, 1)
	if math.abs(up:Dot(forward)) > 0.9 then
		forward = Vector3.new(1, 0, 0)
	end
	local right = up:Cross(forward).Unit
	forward = right:Cross(up).Unit

	footprint.CFrame = CFrame.fromMatrix(position, right, up, forward)
	footprint.Parent = workspace
	
	
	task.wait(5)
	for i=0,40,1 do
		footprint.Transparency += 0.01
		task.wait(0.025)
	end
	Debris:AddItem(footprint, 1)
end

-- Функция создания дыма (именно из пятки!)
local function createSmokeFromFoot(foot, color)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Color = ColorSequence.new(color)
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 0)
	})
	smoke.Rate = 80
	smoke.Lifetime = NumberRange.new(0.3, 0.6)
	smoke.Speed = NumberRange.new(1, 2)
	smoke.Transparency = NumberSequence.new(0.2)
	smoke.Rotation = NumberRange.new(-180, 180)
	smoke.Enabled = true
	smoke.Parent = foot

	-- автоудаление
	Debris:AddItem(smoke, 0.5)
end

-- Обработка персонажа
local function setupCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	local leftFoot = char:FindFirstChild("LeftFoot") or char:FindFirstChild("Left Leg")
	local rightFoot = char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg")

	if not leftFoot or not rightFoot then return end

	local lastStep = 0
	local leftNext = true -- чередуем стопы

	RunService.Heartbeat:Connect(function()
		if hum.MoveDirection.Magnitude > 0 and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
			if tick() - lastStep > 0.35 then
				lastStep = tick()

				local foot = leftNext and leftFoot or rightFoot
				leftNext = not leftNext

				-- луч вниз от выбранной стопы
				local ray = Ray.new(foot.Position, Vector3.new(0, -3, 0))
				local part, pos, normal = workspace:FindPartOnRay(ray, char)
				if part and pos then
					local color = part.Color or Color3.fromRGB(255, 255, 255)

					-- след на земле
					createFootprint(pos, normal)

					-- дым прямо из стопы
					createSmokeFromFoot(foot, color)
				end
			end
		end
	end)
end

-- Отслеживаем игроков
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(setupCharacter)
end)
