local activ = false
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()
		script.Parent.Parent.Parent.Parent.gudok.Sound:Play()
		script.Parent.Parent.Parent.Parent.par.Part1.Smoke.Enabled = true
		wait(0.5)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(2)
		script.Parent.Parent.Parent.Parent.par.Part1.Smoke.Enabled = false
		activ = false
	end
end)