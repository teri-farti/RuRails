local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local leverEvent = ReplicatedStorage:WaitForChild("LeverEvent")



local lever = workspace.Spawn.Train:WaitForChild("TrainEnginecar").Grani.Cabin.lever.pull.hitbox
local startCFrame = workspace.Spawn.Train:WaitForChild("TrainEnginecar").Grani.Cabin.lever.pull.hitbox.CFrame
local endCFrame = startCFrame * CFrame.new(0,0,5) -- движение по Z
local speed = 5

local activePlayers = {}

-- сервер слушает клиентов
leverEvent.OnServerEvent:Connect(function(player, holding)
	if holding then
		activePlayers[player] = true
	else
		activePlayers[player] = nil
	end
end)

-- плавное движение рычага
RunService.Heartbeat:Connect(function(dt)
	if next(activePlayers) then
		lever.CFrame = lever.CFrame:Lerp(endCFrame, dt * speed)
	else
		lever.CFrame = lever.CFrame:Lerp(startCFrame, dt * speed)
	end
end)
