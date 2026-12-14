local Ser = game:GetService("UserInputService")
script.Parent.Equipped:Connect(function()
	Ser.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Backspace then
			script.Parent.RemoteEvent:FireServer()
		elseif input.KeyCode == Enum.KeyCode.R then
			script.Parent.RemoteEvent:FireServer("rec")
		end
	end)
	game.Players.LocalPlayer.PlayerGui.Button.Del.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer()
	end)
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer("rec")
	end)
end)
