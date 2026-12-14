local activ = false
local light = script.Parent.Parent.Parent.Parent.Grani.LIghts.Front
local offon = true
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()

		light.Model1.Part.LightBeamFX.Enabled = not offon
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

		light.Model3.Part.LightBeamFX.Enabled = not offon
		light.Model3.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model3.Part.Material = Enum.Material.Glass
		else
			light.Model3.Part.Material = Enum.Material.Neon
		end
		
		light.Model4.Part.LightBeamFX.Enabled = not offon
		light.Model4.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model4.Part.Material = Enum.Material.Glass
		else
			light.Model4.Part.Material = Enum.Material.Neon
		end
		
		light.Model5.Part.LightBeamFX.Enabled = not offon
		light.Model5.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model5.Part.Material = Enum.Material.Glass
		else
			light.Model5.Part.Material = Enum.Material.Neon
		end
		
		light.Model6.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model6.Part.Material = Enum.Material.Glass
		else
			light.Model6.Part.Material = Enum.Material.Neon
		end
		
		light.Model7.Part.PointLight.Enabled = not offon
		light.Model7.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model7.Part.Material = Enum.Material.Glass
		else
			light.Model7.Part.Material = Enum.Material.Neon
		end
		
		light.Lamp.Part.PointLight.Enabled = not offon
		if offon then
			light.Lamp.Part.Material = Enum.Material.Glass
		else
			light.Lamp.Part.Material = Enum.Material.Neon
		end
		wait(1)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(1)
		offon = not offon
		activ = false
	end
end)