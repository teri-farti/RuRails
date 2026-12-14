local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ToolsEvent = script.Parent.ToolsEvent

-- Загружаем анимацию один раз
local anim = nil

---
--### Функция: `ForeachPartInModel`
--Рекурсивно проходит по всем частям в модели и применяет к ним функцию.
	--`T` - модель/инстанс, который нужно обработать.
	--`rootPart` - корневая часть, к которой будут приварены найденные части.
	---
	local function ForeachPartInModel(model, rootPart)
		for _, child in ipairs(model:GetChildren()) do
			if child:IsA("BasePart") then -- BasePart включает Part, MeshPart, UnionOperation и т.д.
				child.CanCollide = false
				local weld = Instance.new("Weld")
				weld.Parent = child
				weld.Part0 = child
				weld.Part1 = rootPart
			elseif child:IsA("Model") then
				ForeachPartInModel(child, rootPart)
			end
		end
	end

---
--### Функция: `RemoveAllWelds`
--Рекурсивно удаляет все Weld'ы из модели.
---`instance` - модель/инстанс, из которого нужно удалить Weld'ы.
---
local function RemoveAllWelds(instance)
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Weld") then
			child:Destroy()
		elseif child:IsA("Model") or child:IsA("BasePart") then -- Также проверяем части, так как Weld может быть их дочерним элементом
			RemoveAllWelds(child)
		end
	end
end

---
--### Обработчик событий сервера
--Этот код будет реагировать на события, отправленные клиентом.
	---
	ToolsEvent.OnServerEvent:Connect(function(plr, event, point, any2, any3)
		-- Загружаем анимацию, если она ещё не загружена
	if not anim and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
		anim = plr.Character:FindFirstChildOfClass("Humanoid"):LoadAnimation(script.Hard)
		anim.Looped = true
		anim.Priority = Enum.AnimationPriority.Action
	end

		-- Вспомогательная функция для обновления патронов/значений
	local function handleAmmunition(ammunitionType, characterValuePath, ammoSoundName)
		local valueObject = characterValuePath
		local amount = point.Parent.Amm.Value

		if valueObject and valueObject:IsA("IntValue") or valueObject:IsA("NumberValue") then
			valueObject.Value += amount
			amount = 0
			if point.Parent:FindFirstChild("Handle") then
				if point.Parent.Handle:FindFirstChild(ammoSoundName) then
					point.Parent.Handle[ammoSoundName]:Play()
					task.wait(0.0001)
					point.Parent:Destroy()
				end
			else
				if point.Parent.Parent.Handle:FindFirstChild(ammoSoundName) then
					point.Parent.Parent.Handle[ammoSoundName]:Play()
				end
				task.wait(0.0001)
				point.Parent.Parent:Destroy()
			end
		else
			warn("Invalid path for ammunition value:", ammunitionType)
		end
	end

		-- Таблица для сопоставления событий и функций
	local eventHandlers = {
		["XYZ"] = function()
			-- **Оставляем эти проверки, они по-прежнему важны для безопасности!**
			if point and point:IsA("BasePart") then
				point.CustomPhysicalProperties = PhysicalProperties.new(0)
				TweenService:Create(point, TweenInfo.new(0.001, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {Position = any2}):Play()
			else
				warn("ToolsServer: Received 'XYZ' event with invalid or non-BasePart 'point'. Client might have sent an invalid reference.")
			end
		end,    
		["non"] = function()
			-- **Оставляем эти проверки, они по-прежнему важны для безопасности!**
			if point and point:IsA("BasePart") then
				point.CustomPhysicalProperties = PhysicalProperties.new(0.7)
			else
				warn("ToolsServer: Received 'non' event with invalid or non-BasePart 'point'. Client might have sent an invalid reference.")
			end
		end,
			["Train"] = function()
				point.Parent.Parent = Workspace
				if point:FindFirstChild("Motor6D") then
					point.Motor6D:Destroy()
				end
			end,
			["NotTrain"] = function()
				if not point.Parent then return end

				local toolClone = nil
				if point.Parent:FindFirstChild("ThisMebel") then
					toolClone = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
				elseif point.Parent:FindFirstChild("ThisTool") then
					toolClone = ReplicatedStorage.Models.Tools:FindFirstChild(point.Parent.Name):Clone()
				end

				if toolClone then
					toolClone.Parent = Workspace.Models.Terain.Train.TrainEnginecar
					local motor = Instance.new("Motor6D")
					motor.Parent = toolClone.Handle
					motor.Part0 = Workspace.Models.Terain.Train.TrainEnginecar
					motor.Part1 = toolClone.Handle
					toolClone.Handle.Position = point.Position
					toolClone.Handle.Orientation = point.Orientation
					if anim and anim.IsPlaying then
						anim:Stop()
					end
					point.Parent:Destroy()
				end
			end,
			["AmmunitionAK47"] = function()
				handleAmmunition("AK47", any2.Arm.ak47, "Ammo")
			end,
			["AmmunitionGun"] = function()
				handleAmmunition("Gun", any2.Arm.gun, "Ammo")
			end,
			["AmmunitionMiniGun"] = function()
				handleAmmunition("MiniGun", any2.Arm.minigun, "Ammo")
			end,
			["AmmunitionRocketLauncher"] = function()
				handleAmmunition("RocketLauncher", any2.Arm.rocketlauncher, "Ammo")
			end,
			["AmmunitionShotGun"] = function()
				handleAmmunition("ShotGun", any2.Arm.shotgun, "Ammo") -- Убедитесь, что 'shotgun' - это прямой потомок 'any2.Arm' или другой путь
			end,
			["Bag"] = function()
				any2.leaderstats.Cash.Value += point.Value.Value
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["HatRUS"] = function()
				local character = any2.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if not character or not humanoid or character:FindFirstChild("HatRUS") then return end

				local hat = Instance.new("Hat")
				hat.Name = "HatRUS"
				hat.Parent = character
				hat.AttachmentForward = Vector3.new(0, 0, -1)
				hat.AttachmentPos = Vector3.new(0, 0.092, 0)
				hat.AttachmentRight = Vector3.new(1, 0, 0)
				hat.AttachmentUp = Vector3.new(0, 1, 0)

				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(0.01, 0.01, 0.01) -- Сделаем его очень маленьким, так как MeshPart будет отвечать за видимость
				handle.Transparency = 1 -- Скрываем handle
				handle.Parent = hat
				handle.CFrame = character:FindFirstChild("Head").CFrame * CFrame.new(0, humanoid.HeadScale.Value / 2, 0) -- Позиционируем относительно головы

				if point:FindFirstChildOfClass("MeshPart") or point:FindFirstChildOfClass("SpecialMesh") then
					point:Clone().Parent = handle
				else
					warn("HatRUS: No MeshPart or SpecialMesh found in 'point'")
				end

				humanoid.MaxHealth += 50
				humanoid.Health = humanoid.MaxHealth
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["HatSSSR"] = function()
				local character = any2.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if not character or not humanoid or character:FindFirstChild("HatSSSR") then return end

				local hat = Instance.new("Hat")
				hat.Name = "HatSSSR"
				hat.Parent = character
				hat.AttachmentForward = Vector3.new(0, 0, -1)
				hat.AttachmentPos = Vector3.new(0, 0.092, 0)
				hat.AttachmentRight = Vector3.new(1, 0, 0)
				hat.AttachmentUp = Vector3.new(0, 1, 0)

				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(0.01, 0.01, 0.01)
				handle.Transparency = 1
				handle.Parent = hat
				handle.CFrame = character:FindFirstChild("Head").CFrame * CFrame.new(0, humanoid.HeadScale.Value / 2, 0)

				if point:FindFirstChildOfClass("MeshPart") or point:FindFirstChildOfClass("SpecialMesh") then
					point:Clone().Parent = handle
				else
					warn("HatSSSR: No MeshPart or SpecialMesh found in 'point'")
				end

				humanoid.MaxHealth += 100
				humanoid.Health = humanoid.MaxHealth
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["Tool"] = function()
				if not point.Parent then return end
				local tool = ReplicatedStorage.Tools:FindFirstChild(point.Parent.Name):Clone()
				if tool then
					point.Parent:Destroy()
					tool.Parent = any2.Backpack
					if any2.Character and any2.Character:FindFirstChild("ScriptRunZ") and any2.Character.ScriptRunZ:FindFirstChild("kg") then
						any2.Character.ScriptRunZ.kg.Value += 1
					end
				end
			end,
			-- Закомментированный код из вашего исходного скрипта
			 ["false"] = function()
			     if point.Parent then
			         local tool = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
			         tool.Parent = plr.Character
			         tool.ThisMebel.Value = true
			         ForeachPartInModel(tool, any2.Character.PrimaryPart)
			         any2.Character.ScriptRunZ.kg.Value += 1
			         anim:Play()
			         point.Parent:Destroy()
			     end
			 end,
			 ["true"] = function()
			     if point.Parent then
			         local tool = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
			         tool.Handle.Position = point.Position
			         point.Parent:Destroy()
			         tool.Parent = Workspace
			        any2.Character.ScriptRunZ.kg.Value -= 1
			         anim:Stop()
			     end
			 end,
		}

		-- Вызываем соответствующий обработчик, если он существует
		local handler = eventHandlers[event]
		if handler then
			handler()
		end
	end)