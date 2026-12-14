local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local remote = ReplicatedStorage:WaitForChild("LeverRotation")
local lever = workspace.Spawn.Train.TrainEnginecar.Grani.Cabin.ruchka.Model.Block

remote.OnServerEvent:Connect(function(player, angle)
	local tweenInfo = TweenInfo.new(
		0.1, -- скорость реакции
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.Out
	)

	local goal = {}
	goal.CFrame = CFrame.new(lever.Position) * CFrame.Angles(0, math.rad(angle), 0)

	TweenService:Create(lever, tweenInfo, goal):Play()
end)
