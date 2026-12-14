аlocal speedValue = script.Parent.Parent.Parent.Parent.Speed
local needle = script.Parent
local maxSpeed = 120
local minAngle = math.rad(-60)   -- угол стрелки на 0 км/ч
local maxAngle = math.rad(240)   -- угол стрелки на 120 км/ч

-- Настройки анимации
local responseSpeed = 4           -- скорость реакции стрелки
local overshootFactor = 0.15      -- подпрыгивание при ускорении
local shakeFactor = 0.02          -- тряска при торможении
local nonlinearPower = 1.5        -- сила нелинейности (1 = линейно, >1 = низкие скорости медленнее)

-- Состояние стрелки
local currentAngle = maxAngle       -- стартуем с максимального угла для обратного вращения
local targetAngle = maxAngle
local previousSpeed = speedValue.Value
local shakeOffset = 0

-- Функция нелинейного расчета угла
local function nonlinearRatio(speed)
	local ratio = math.clamp(speed / maxSpeed, 0, 1)
	return ratio ^ nonlinearPower
end

-- Обновление целевого угла (обратное вращение)
local function updateTargetAngle(speed)
	local ratio = nonlinearRatio(speed)
	-- Обратное движение: при speed=0 → maxAngle, при speed=max → minAngle
	targetAngle = maxAngle - (maxAngle - minAngle) * ratio
end

-- Подписка на изменение скорости
speedValue.Changed:Connect(updateTargetAngle)
updateTargetAngle(speedValue.Value)

-- Главный цикл обновления стрелки
spawn(function()
	while true do
		local dt = wait(0.03) -- ~30 FPS

		-- Разница между текущим и целевым углом
		local diff = targetAngle - currentAngle

		-- Подпрыгивание при ускорении
		local overshoot = (diff / (maxAngle - minAngle)) * overshootFactor

		-- Тряска при торможении
		if previousSpeed > speedValue.Value then
			shakeOffset = math.sin(tick() * 50) * shakeFactor * math.abs(previousSpeed - speedValue.Value) / maxSpeed
		else
			shakeOffset = 0
		end

		-- Плавное движение стрелки с инерцией
		currentAngle = currentAngle + diff * math.clamp(dt * responseSpeed, 0, 1) + overshoot + shakeOffset

		-- Применяем поворот относительно родителя спидометра
		needle.CFrame = needle.Parent.Parent.CFrame * CFrame.Angles(currentAngle, 0, 0)

		previousSpeed = speedValue.Value
	end
end)

