local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local leverEvent = ReplicatedStorage:WaitForChild("LeverEvent")

local clickDetector = workspace.Spawn.Train:WaitForChild("TrainEnginecar").Grani.Cabin.lever.pull:WaitForChild("hitbox").ClickDetector
local holding = false

clickDetector.MouseClick:Connect(function()
	holding = true
	leverEvent:FireServer(true) -- говорим серверу, что начали держать
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and holding then
		holding = false
		leverEvent:FireServer(false) -- говорим серверу, что отпустили
	end
end)
