local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:WaitForChild("LeverRotation")

local lever = workspace.Spawn.Train:WaitForChild("TrainEnginecar").Grani.Cabin.ruchka.Model:WaitForChild("Block")
local clickDetector = workspace.Spawn.Train:WaitForChild("TrainEnginecar").Grani.Cabin.ruchka.Model:WaitForChild("click").ClickDetector

local minAngle = 0
local maxAngle = 340

local holding = false

-- Когда нажали на ClickDetector
clickDetector.MouseClick:Connect(function()
	holding = true
end)

-- Когда отпустили ЛКМ
UserInputService.InputEnded:Connect(function(input, gp)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		holding = false
	end
end)

-- Постоянно обновляем угол, если держим
RunService.RenderStepped:Connect(function()
	if holding then
		local mousePos = Vector3.new(mouse.Hit.X, lever.Position.Y, mouse.Hit.Z)
		local direction = (mousePos - lever.Position).Unit

		local angle = math.deg(math.atan2(direction.X, direction.Z))
		if angle < 0 then
			angle = angle + 360
		end

		angle = math.clamp(angle, minAngle, maxAngle)

		-- Отправляем угол на сервер
		remote:FireServer(angle)
	end
end)
