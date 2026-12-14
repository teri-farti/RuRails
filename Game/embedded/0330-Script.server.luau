local TweenService = game:GetService("TweenService")

local debounse = false
local acriv = true

-- точки открыто/закрыто
local op = script.Parent.Parent.Parent.two
local cl = script.Parent.Parent.Parent.one

-- сама дверь
local pa = script.Parent.Parent.Parent.Loops
-- петля
local motor = script.Parent.Parent.Parent.Parent.Left.Loops

-- запоминаем базовый C0
local baseC0 = motor.C0

-- считаем угол между векторами, но ограничиваем
local function getAngle(hinge, fromPart, toPart)
	local fromRelative = hinge.CFrame:ToObjectSpace(fromPart.CFrame)
	local toRelative = hinge.CFrame:ToObjectSpace(toPart.CFrame)

	local v1 = Vector2.new(fromRelative.LookVector.X, fromRelative.LookVector.Z).Unit
	local v2 = Vector2.new(toRelative.LookVector.X, toRelative.LookVector.Z).Unit

	local dot = math.clamp(v1:Dot(v2), -1, 1)
	local angle = math.acos(dot)

	-- направление (право/лево)
	local cross = v1.X * v2.Y - v1.Y * v2.X
	if cross < 0 then
		angle = -angle
	end

	-- ограничиваем максимум до 125 градусов
	local maxAngle = math.rad(105)
	if math.abs(angle) > maxAngle then
		angle = maxAngle * (angle > 0 and 1 or -1)
	end

	return angle
end

local openAngle = getAngle(pa, cl, op)
local closeAngle = 0

-- твиним
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)

local function setDoor(angle)
	local goal = {}
	goal.C0 = baseC0 * CFrame.Angles(angle, 0, 0) -- вращение по Y (ось вверх)
	TweenService:Create(motor, tweenInfo, goal):Play()
end

-- обработка
script.Parent.Triggered:Connect(function()
	if debounse then return end
	debounse = true

	if acriv then
		acriv = false
		script.Parent.Parent.Open:Play()
		setDoor(openAngle)
	else
		acriv = true
		script.Parent.Parent.Close:Play()
		setDoor(closeAngle)
	end

	task.wait(1)
	debounse = false
end)
