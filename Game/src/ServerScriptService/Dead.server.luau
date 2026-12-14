local Players = game:GetService("Players")

-- Функция рэгдолла
local function ragdollifyR15(character, player)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local function makeSocket(part0, part1, c0, c1)
		if not (part0 and part1) then return end

		local att0 = Instance.new("Attachment")
		att0.CFrame = c0 or CFrame.new()
		att0.Parent = part0

		local att1 = Instance.new("Attachment")
		att1.CFrame = c1 or CFrame.new()
		att1.Parent = part1

		local socket = Instance.new("BallSocketConstraint")
		socket.Attachment0 = att0
		socket.Attachment1 = att1
		socket.Parent = part0

		socket.LimitsEnabled = true
		socket.UpperAngle = 45
		socket.TwistLimitsEnabled = true
		socket.TwistLowerAngle = -45
		socket.TwistUpperAngle = 45
	end

	-- суставы
	local head = character:FindFirstChild("Head")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local lowerTorso = character:FindFirstChild("LowerTorso")
	local leftUpperArm = character:FindFirstChild("LeftUpperArm")
	local leftLowerArm = character:FindFirstChild("LeftLowerArm")
	local leftHand = character:FindFirstChild("LeftHand")
	local rightUpperArm = character:FindFirstChild("RightUpperArm")
	local rightLowerArm = character:FindFirstChild("RightLowerArm")
	local rightHand = character:FindFirstChild("RightHand")
	local leftUpperLeg = character:FindFirstChild("LeftUpperLeg")
	local leftLowerLeg = character:FindFirstChild("LeftLowerLeg")
	local leftFoot = character:FindFirstChild("LeftFoot")
	local rightUpperLeg = character:FindFirstChild("RightUpperLeg")
	local rightLowerLeg = character:FindFirstChild("RightLowerLeg")
	local rightFoot = character:FindFirstChild("RightFoot")

	makeSocket(upperTorso, head, CFrame.new(0, 0.5, 0), CFrame.new(0, -0.5, 0))
	makeSocket(upperTorso, lowerTorso, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, leftUpperArm, CFrame.new(-0.5, 0.4, 0), CFrame.new(0.5, 0.4, 0))
	makeSocket(leftUpperArm, leftLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerArm, leftHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, rightUpperArm, CFrame.new(0.5, 0.4, 0), CFrame.new(-0.5, 0.4, 0))
	makeSocket(rightUpperArm, rightLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerArm, rightHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, leftUpperLeg, CFrame.new(-0.3, -0.5, 0), CFrame.new(0.3, 0.5, 0))
	makeSocket(leftUpperLeg, leftLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerLeg, leftFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, rightUpperLeg, CFrame.new(0.3, -0.5, 0), CFrame.new(-0.3, 0.5, 0))
	makeSocket(rightUpperLeg, rightLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerLeg, rightFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	-- Физика
	for _, part in pairs(character:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = true
		end
	end

	-- Флаг
	if not character:FindFirstChild("IsCorpse") then
		local corpseFlag = Instance.new("BoolValue")
		corpseFlag.Name = "IsCorpse"
		corpseFlag.Value = true
		corpseFlag.Parent = character
	end

	-- Удаляем humanoid
	if humanoid:FindFirstChild("Animator") then
		humanoid.Animator:Destroy()
	end
	task.wait(0.05)
	for _, motor in pairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			motor:Destroy()
		end
	end

	-- ⚡ сообщаем клиенту, что нужно переключить камеру
	if player then
		local head = character:FindFirstChild("Head") or upperTorso
		if head then
			game.ReplicatedStorage.CameraEvent:FireClient(player, head)
		end
	end
end

-- Игроки
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(char)
		local hum = char:WaitForChild("Humanoid")

		hum.Died:Connect(function()
			task.wait(0.1)
			ragdollifyR15(char, player)

			-- ⚡ говорим клиенту сделать Game Over экран
			game.ReplicatedStorage.GameOverEvent:FireClient(player)
		end)

	end)
end)
