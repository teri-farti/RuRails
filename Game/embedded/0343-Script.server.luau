local one = true
script.Parent.ClickDetector.MouseClick:Connect(function()
	if one == true then
		one = nil
		game:GetService("TweenService"):Create(script.Parent, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.two.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		script.Parent.Parent.Parent.light.blinker.Color = Color3.new(1, 0, 0)
		wait(1)
		one = false
	elseif one == false then
		one = nil
		game:GetService("TweenService"):Create(script.Parent, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.one.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		script.Parent.Parent.Parent.light.blinker.Color = Color3.new(1, 1, 1)
		wait(1)
		one = true
	end
end)