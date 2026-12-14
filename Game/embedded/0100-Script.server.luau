script.Parent.Touched:Connect(function(hit)
	local plr = game.Players:FindFirstChild(hit.Parent.Name)
	if game.Players:FindFirstChild(hit.Parent.Name) ~= nil then
		local gui = game.ReplicatedStorage.GUI.Ending:Clone()
		gui.Parent = plr.PlayerGui
		if workspace.Models.Terain:FindFirstChild("Train") ~= nil then
			gui.Frame.Metr = workspace.Models.Terain.Train.TrainEnginecar.Metr.Value .. "M"
		else
			gui.Frame.Metr = 0 .. "M"
		end
		gui.Frame.Exit.MouseButton1Click:Connect(function()
			game:GetService("TeleportService"):Teleport(7368416630, plr)
		end)
		gui.Frame.PlayAgain.MouseButton1Click:Connect(function()
			game:GetService("TeleportService"):Teleport(7346379808, plr)
		end)
	end
end)