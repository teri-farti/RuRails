local activ = false
local light = script.Parent.Parent.Parent.Parent.Grani.LIghts.Back
local offon = true
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()
		
		light.Model1.Part.LightBeamFX.Enabled = not offon
		light.Model1.Part.PointLight.Enabled = not offon
		light.Model1.Part.SpotLight.Enabled = not offon
		light.Model1.Part["green stuff?"]["GreenPoison "].Enabled = not offon
		light.Model1.Part["green stuff?"].MatGreenPoison.Enabled = not offon
		light.Model1.Part["green stuff?"].Shine.Enabled = not offon
		if offon then
			light.Model1.Part.Material = Enum.Material.Glass
		else
			light.Model1.Part.Material = Enum.Material.Neon
		end
		
		light.Model2.Part.LightBeamFX.Enabled = not offon
		light.Model2.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model2.Part.Material = Enum.Material.Glass
		else
			light.Model2.Part.Material = Enum.Material.Neon
		end
		
		wait(1)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(1)
		offon = not offon
		activ = false
	end
end)