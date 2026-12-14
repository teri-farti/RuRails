local one = true
script.Parent.ClickDetector.MouseClick:Connect(function()
	if one == true then
		one = nil
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.tre.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1.5)
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.two.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(3)
		one = false
	elseif one == false then
		one = nil
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.tre.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1.5)
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.one.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1)
		one = true
	end
end)