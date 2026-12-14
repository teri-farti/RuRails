local TrainEnginecar = script.Parent.Parent.TrainEnginecar
local VehicleSeat = TrainEnginecar.ChairPil.VehicleSeat
local Ometr = TrainEnginecar.Ometr
local TrainMoveSound = Ometr["Train Move Sound"]
local RootPart = script.Parent -- Предполагаем, что script.Parent - это основная часть поезда, которую мы хотим стабилизировать

-- Проверяем, существует ли уже BodyGyro, если нет, создаем его
local bodyGyro = RootPart:FindFirstChildOfClass("BodyGyro")
if not bodyGyro then
	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Parent = RootPart
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) -- Максимальный крутящий момент для сильной стабилизации
	bodyGyro.P = 20000 -- Пропорциональный коэффициент. Чем выше, тем сильнее стабилизация.
	bodyGyro.D = 1000 -- Демпфирующий коэффициент. Помогает избежать колебаний.
end

-- Функция для обновления целевой CFrame для BodyGyro
local function updateBodyGyroCFrame()
	local currentCFrame = RootPart.CFrame

	local _, y, _ = currentCFrame:ToOrientation() 

	local targetRotationCFrame = CFrame.fromOrientation(0, y, 0) 

	bodyGyro.CFrame = CFrame.new(currentCFrame.Position) * targetRotationCFrame
end

-- Переменная для хранения текущей скорости (за пределами Connect, чтобы сохранить ее)
local currentSpeed = 0 
local MAX_FORWARD_SPEED = 70
local ACCELERATION_RATE = 3
local DECELERATION_RATE = 1 -- Скорость обычного замедления при сбросе газа
local BRAKING_RATE = 5     -- Скорость активного торможения (при Throttle = -1)

VehicleSeat:GetPropertyChangedSignal("Throttle"):Connect(function()
	if VehicleSeat.Throttle == 1 then -- Движение вперед (разгон)
		while VehicleSeat.Throttle == 1 do
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed -- Движение вперед по оси X-

			-- Управление угловой скоростью (поворотом)
			if RootPart.PovoInt.Value == 1 then
				RootPart.AssemblyAngularVelocity = RootPart.CFrame.YVector * 10
			elseif RootPart.PovoInt.Value == -1 then
				RootPart.AssemblyAngularVelocity = RootPart.CFrame.YVector * -10
			else
				RootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			end

			updateBodyGyroCFrame()

			if not TrainMoveSound.Playing then
				TrainMoveSound:Play()
			end
			if TrainEnginecar.par.Value.Value == false then
				TrainEnginecar.par.Value.Value = true
				TrainEnginecar.par.Part1.Smoke.Enabled = true
				TrainEnginecar.par.Part2.Smoke.Enabled = true
				TrainEnginecar.par.Part3.Smoke.Enabled = true
			end
			if currentSpeed > 40 then
				if TrainEnginecar.goom.Value.Value == false then
					TrainEnginecar.goom.Value.Value = true
					TrainEnginecar.goom.Part1.Smoke.Enabled = true
					TrainEnginecar.goom.Part2.Smoke.Enabled = true
					TrainEnginecar.goom.Part3.Smoke.Enabled = true
					TrainEnginecar.goom.Part4.Smoke.Enabled = true
				end
			end 
			task.wait(0.1) 
			if currentSpeed < MAX_FORWARD_SPEED then
				currentSpeed += ACCELERATION_RATE
			else
				currentSpeed = MAX_FORWARD_SPEED 
			end
		end
	elseif VehicleSeat.Throttle == 0 then -- Сброс газа (обычное замедление)
		while VehicleSeat.Throttle == 0 and math.abs(currentSpeed) > 0.1 do -- Замедляемся, пока скорость не станет очень низкой
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed 

			updateBodyGyroCFrame()

			-- Уменьшаем абсолютное значение скорости
			if currentSpeed > 0 then
				currentSpeed -= DECELERATION_RATE
			else -- Если вдруг скорость отрицательная (теоретически не должно быть, но для надежности)
				currentSpeed += DECELERATION_RATE
			end
			if math.abs(currentSpeed) < 0.1 then currentSpeed = 0 end 

			task.wait(0.1)
		end
		if math.abs(currentSpeed) <= 1 then 
			RootPart.AssemblyLinearVelocity = Vector3.new(0,0,0) 
			if TrainMoveSound.Playing then 
				TrainMoveSound:Stop()
			end
			if TrainEnginecar.par.Value.Value == true then
				TrainEnginecar.par.Value.Value = false
				TrainEnginecar.par.Part1.Smoke.Enabled = false
				TrainEnginecar.par.Part2.Smoke.Enabled = false
				TrainEnginecar.par.Part3.Smoke.Enabled = false
			end
			if currentSpeed < 40 then
				if TrainEnginecar.goom.Value.Value == true then
					TrainEnginecar.goom.Value.Value = false
					TrainEnginecar.goom.Part1.Smoke.Enabled = false
					TrainEnginecar.goom.Part2.Smoke.Enabled = false
					TrainEnginecar.goom.Part3.Smoke.Enabled = false
					TrainEnginecar.goom.Part4.Smoke.Enabled = false
				end
			end 
		end
	elseif VehicleSeat.Throttle == -1 then -- Торможение (кнопка "назад" используется только как тормоз)
		while VehicleSeat.Throttle == -1 and math.abs(currentSpeed) > 0.1 do -- Тормозим, пока скорость не станет очень низкой
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed 

			updateBodyGyroCFrame()

			-- Уменьшаем абсолютное значение скорости с более быстрой скоростью торможения
			if currentSpeed > 0 then
				currentSpeed -= BRAKING_RATE
			else -- Если вдруг скорость отрицательная (на случай, если поезд двигался назад до этого изменения)
				currentSpeed += BRAKING_RATE
			end
			if math.abs(currentSpeed) < 0.1 then currentSpeed = 0 end 

			task.wait(0.1)
		end
		if math.abs(currentSpeed) <= 1 then -- Полностью остановились
			RootPart.AssemblyLinearVelocity = Vector3.new(0,0,0) 
			if TrainMoveSound.Playing then 
				TrainMoveSound:Stop()
			end
			if TrainEnginecar.par.Value.Value == true then
				TrainEnginecar.par.Value.Value = false
				TrainEnginecar.par.Part1.Smoke.Enabled = false
				TrainEnginecar.par.Part2.Smoke.Enabled = false
				TrainEnginecar.par.Part3.Smoke.Enabled = false
			end
			if currentSpeed < 40 then
				if TrainEnginecar.goom.Value.Value == true then
					TrainEnginecar.goom.Value.Value = false
					TrainEnginecar.goom.Part1.Smoke.Enabled = false
					TrainEnginecar.goom.Part2.Smoke.Enabled = false
					TrainEnginecar.goom.Part3.Smoke.Enabled = false
					TrainEnginecar.goom.Part4.Smoke.Enabled = false
				end
			end 
		end
	end
end)