Light = script.Parent.Handle.SpotLight


script.Parent.Activated:Connect(function()
	script.Parent.Handle.Sound:Play()
	Light.Enabled = not Light.Enabled 
	script.Parent.Power.power.Enabled = not Light.Enabled 
	wait(0.1)
end)
script.Parent.Unequipped:Connect(function()
	script.Parent.Handle.Sound:Play()
	Light.Enabled = false
	script.Parent.Power.power.Enabled = false
	wait(0.1)
end)