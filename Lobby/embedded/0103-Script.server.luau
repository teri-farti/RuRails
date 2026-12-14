local debounse = false
local acriv = true
local op = script.Parent.Parent.Parent.two
local cl = script.Parent.Parent.Parent.one
local pa = script.Parent.Parent.Parent.Loops
script.Parent.Triggered:Connect(function()
	if debounse == false then
		debounse = true
		if acriv then
			acriv = not acriv
			script.Parent.Parent.Open:Play()
			game:GetService("TweenService"):Create(pa, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {CFrame = op.CFrame}):Play()
			wait(1)
		else
			acriv = not acriv
			script.Parent.Parent.Close:Play()
			game:GetService("TweenService"):Create(pa, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {CFrame = cl.CFrame}):Play()
			wait(1)
		end
		debounse = false
	end
end)

