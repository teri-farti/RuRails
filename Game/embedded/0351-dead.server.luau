-- Скрипт внутрь NPC (R15)
local npc = script.Parent
local humanoid = npc:FindFirstChildOfClass("Humanoid")
if not humanoid then return end

-- Функция для создания шарнира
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

-- Создаём рэгдолл
local function ragdollifyR15(character)
	-- Удаляем Motor6D

	-- Соединения для R15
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

	-- Добавляем BoolValue "IsCorpse"
	if not character:FindFirstChild("IsCorpse") then
		local corpseFlag = Instance.new("BoolValue")
		corpseFlag.Name = "IsCorpse"
		corpseFlag.Value = true
		corpseFlag.Parent = character
	end
	if character:FindFirstChild("Gun") then
		local bulka = game.ReplicatedStorage.Models.Tools["Gun"]:Clone()
		bulka.Handle.CFrame = character["Gun"].Handle.CFrame
		bulka.Parent = workspace
		character["Gun"]:Destroy()
	end
	if character:FindFirstChild("AK47") then
		local bulka = game.ReplicatedStorage.Models.Tools["AK47"]:Clone()
		bulka.Handle.CFrame = character["AK47"].Handle.CFrame
		bulka.Parent = workspace
		character["AK47"]:Destroy()
	end
	-- Убираем аниматор и сам Humanoid (чтобы Roblox не ресетил позу и не удалял модель)
	if humanoid:FindFirstChild("Animator") then
		humanoid.Animator:Destroy()
		humanoid.HumanoidDescription:Destroy()
		humanoid.Status:Destroy()
		humanoid.HeadScale:Destroy()
		humanoid.BodyWidthScale:Destroy()
		humanoid.BodyTypeScale:Destroy()
		humanoid.BodyProportionScale:Destroy()
		humanoid.BodyHeightScale:Destroy()
		humanoid.BodyDepthScale:Destroy()
	end
	task.wait(0.1)
	for _, motor in pairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			if motor.Name ~= "HandleSSS" then
				motor:Destroy()
			end
		end
	end
end

-- Событие смерти
humanoid.Died:Connect(function()
	task.wait(0.1)

	if npc:FindFirstChild("Animate") then npc.Animate:Destroy() end
	if npc:FindFirstChild("Follow") then npc.Follow:Destroy() end
	if npc:FindFirstChild("Health") then npc.Health:Destroy() end
	if npc:FindFirstChild("NPC") then npc.NPC:Destroy() end
	if npc:FindFirstChild("UpperTorso") and npc.UpperTorso:FindFirstChild("Attack") then
		npc.UpperTorso.Attack:Destroy()
	end

	ragdollifyR15(npc)

	-- труп можно удалять вручную через Debris, если нужно:
	-- game:GetService("Debris"):AddItem(npc, 30)
end)
