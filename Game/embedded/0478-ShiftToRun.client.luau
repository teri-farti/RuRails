-- Made by ScriptedMikeey, a2x#4440

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local camera = game.Workspace.CurrentCamera

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Configuration = require(game.ReplicatedStorage:WaitForChild("Configuration"))

if Configuration.WalkAnimationId ~= nil then
	character.Animate.walk.WalkAnim.AnimationId = "rbxassetid://"..Configuration.WalkAnimationId
end

if Configuration.RunAnimationId ~= nil then
	character.Animate.run.RunAnim.AnimationId = "rbxassetid://"..Configuration.RunAnimationId
end


function IsWalking()
	if humanoid.MoveDirection.Magnitude > 0 then
		return true
	else
		return false
	end
end


function Walk()
	script.Parent.RemoteEvent:FireServer(false)
end

function Run()
	script.Parent.RemoteEvent:FireServer(true)
end


UIS.InputBegan:Connect(function(key, proccess)
	if key.KeyCode == Configuration.RunKey then
		if IsWalking() and character.ScriptRunZ.Script.speed.Value >= 10 then
			Run()
		end
	end
end)

UIS.InputEnded:Connect(function(key, proccess)
	if key.KeyCode == Configuration.RunKey then
		Walk()
	end
end)

player.PlayerGui.Button.Shift.MouseButton1Down:Connect(function()
	if IsWalking() and character.ScriptRunZ.Script.speed.Value >= 10 then
		Run()
	end
end)

player.PlayerGui.Button.Shift.MouseButton1Up:Connect(function()
	Walk()
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if IsWalking() == false then
		Walk()
	end
end)
