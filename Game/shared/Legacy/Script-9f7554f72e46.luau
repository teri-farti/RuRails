local gui = script.Parent.TopGUI:Clone()
script.Parent.Equipped:Connect(function()
	gui.Parent = game.Players:FindFirstChild(script.Parent.Parent.Name).PlayerGui
	gui.TextLabel.Visible = true
end)
script.Parent.Unequipped:Connect(function()
	gui.TextLabel.Visible = false
end)
while wait(0.1) do
	gui.TextLabel.Text = script.Parent.Top.Value .." A"
end