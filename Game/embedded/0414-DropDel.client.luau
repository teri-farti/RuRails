local Ser = game:GetService("UserInputService")
script.Parent.Equipped:Connect(function()
	Ser.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Backspace then
			script.Parent.RemoteEvent:FireServer()
		end
	end)
	game.Players.LocalPlayer.PlayerGui.Button.Del.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer()
	end)
end)
