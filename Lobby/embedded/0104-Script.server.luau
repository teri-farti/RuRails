while wait(5) do
	local ran = math.random(0, 1440)
	local speed = math.random(0.000000001, 0.00000000000000000001)
	while script.Parent.Value ~= ran do
		if script.Parent.Value < ran then
			script.Parent.Value = script.Parent.Value + 1
		elseif script.Parent.Value > ran then
			script.Parent.Value = script.Parent.Value - 1
		end
		wait(speed)
	end

end