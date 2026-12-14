local l = 1
script.Parent.MouseClick:Connect(function()
	if l == 1 then
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.l2.CFrame}):Play()
		l = 2
	elseif l == 2 then
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.l3.CFrame}):Play()
		
		
		--game:GetService("TweenService"):Create(script.Parent.Parent.Parent.Parent.Povorot.RailsP.Handle, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.Parent.Povorot.r1.CFrame}):Play()
		
		--workspace.Models.Terain.Train["Main Conveyor"].PovoInt.Value = 1
		l = 3
	elseif l == 3 then
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.l1.CFrame}):Play()
		
		
		--game:GetService("TweenService"):Create(script.Parent.Parent.Parent.Parent.Povorot.RailsP.Handle, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.Parent.Povorot.r2.CFrame}):Play()
		
		--workspace.Models.Terain.Train["Main Conveyor"].PovoInt.Value = 0
		l = 1
	end
end)