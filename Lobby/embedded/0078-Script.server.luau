local spawnPoints = {
	script.Parent.start1, -- точка старта для стороны 1
	script.Parent.start2, -- точка старта для стороны 2
}

local endPoints = {
	script.Parent.end1,   -- точка конца для стороны 1
	script.Parent.end2,   -- точка конца для стороны 2
}

local cars = {script.Parent.car1, script.Parent.car2, script.Parent.car3, script.Parent.car4}
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
-- функция для включения ragdoll
local function enableRagdoll(character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true -- отключаем управление
	end

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("Motor6D") then
			local attachment0 = Instance.new("Attachment")
			attachment0.CFrame = part.C0
			attachment0.Parent = part.Part0

			local attachment1 = Instance.new("Attachment")
			attachment1.CFrame = part.C1
			attachment1.Parent = part.Part1

			local socket = Instance.new("BallSocketConstraint")
			socket.Attachment0 = attachment0
			socket.Attachment1 = attachment1
			socket.Parent = part.Parent

			part.Enabled = false -- отключаем сустав, чтобы конечности болтались
		end
	end
end

-- функция для отключения ragdoll
local function disableRagdoll(character)
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("Motor6D") then
			part.Enabled = true
		elseif part:IsA("BallSocketConstraint") or part:IsA("Attachment") then
			part:Destroy()
		end
	end
end

while wait(math.random(3,12)) do
	local ran = math.random(1, #cars)
	local carTemplate = cars[ran]

	-- Определяем сторону дороги
	local side = (ran % 2 == 0) and 2 or 1

	local carClone = carTemplate:Clone()
	carClone.Parent = workspace

	-- Ставим машину в начало дороги
	carClone.MeshPart.CFrame = (spawnPoints[side].CFrame)
	
	local offset = Vector3.new(math.random(-2,2),0,math.random(-2,2))
	local startPos = spawnPoints[side].Position + offset
	local endPos = endPoints[side].Position

 -- попробуй 90 или -90, чтобы машина ехала вперёд
	
	-- Двигаем машину к концу
	local distance = (endPoints[side].Position - spawnPoints[side].Position).Magnitude
	local speed = math.random(30,100) -- studs/sec
	local travelTime = distance / speed

	-- Tween движение
	local TweenService = game:GetService("TweenService")
	local tweenInfo = TweenInfo.new(travelTime, Enum.EasingStyle.Linear)
	local goal = {CFrame = endPoints[side].CFrame}
	if carTemplate == script.Parent.car1 or carTemplate == script.Parent.car4 then
		local lookCFrame = CFrame.lookAt(startPos, endPos)
		local rotationFix = CFrame.Angles(0,0,0)
		carClone.MeshPart.CFrame = (lookCFrame * rotationFix)
		goal = {CFrame = CFrame.lookAt(endPos, endPos + (endPos - startPos).Unit) * rotationFix}
	elseif carTemplate == script.Parent.car2 then
		local lookCFrame = CFrame.lookAt(startPos, endPos)
		local rotationFix = CFrame.Angles(0, math.rad(-90), 0)
		carClone.MeshPart.CFrame = (lookCFrame * rotationFix)
		goal = {CFrame = CFrame.lookAt(endPos, endPos + (endPos - startPos).Unit) * rotationFix}
	end
	local tween = TweenService:Create(carClone.MeshPart, tweenInfo, goal)
	tween:Play()

	-- Удаляем машину после движения
	
	carClone.MeshPart.Touched:Connect(function(hit)
		local character = hit.Parent
		local player = Players:GetPlayerFromCharacter(character)

		if character and character:FindFirstChild("Humanoid") and character:FindFirstChild("HumanoidRootPart") then
			local hrp = character.HumanoidRootPart

			-- сила зависит от скорости машины
			local knockback = (hrp.Position - carClone.MeshPart.Position).Unit * (speed * 1.5) + Vector3.new(0,25,0)

			local bv = Instance.new("BodyVelocity")
			bv.Velocity = knockback
			bv.MaxForce = Vector3.new(100000,100000,100000)
			bv.P = 10000
			bv.Parent = hrp
			Debris:AddItem(bv, 0.1)
			-- включаем ragdoll
			enableRagdoll(character)

			-- выключаем ragdoll через 2 секунды
			task.delay(5, function()
				if character and character.Parent then
					disableRagdoll(character)
				end
			end)
			-- звук удара
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://9117969687" -- глухой удар
			sound.Volume = 1.5
			sound.Parent = carClone.MeshPart
			sound:Play()
			Debris:AddItem(sound, 2)

			-- тряска камеры (только если это игрок)
			if player and player == Players.LocalPlayer then
				local cam = workspace.CurrentCamera
				local originalCFrame = cam.CFrame
				local shake = TweenService:Create(
					cam,
					TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 4, true),
					{CFrame = originalCFrame * CFrame.Angles(math.rad(2), math.rad(2), 0)}
				)
				shake:Play()
			end

			-- лёгкое замедление
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid then
				local oldWalkSpeed = humanoid.WalkSpeed
				humanoid.WalkSpeed = oldWalkSpeed * 0.5
				task.delay(1.5, function()
					if humanoid then
						humanoid.WalkSpeed = oldWalkSpeed
					end
				end)
			end
		end
	end)

	tween.Completed:Connect(function()
		carClone:Destroy()
	end)
end