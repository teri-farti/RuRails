while wait(5) do
	local ran = math.random(0, 100000)
	local speed = math.random(0.0000001, 0.000000000000001)
	while script.Parent.Value ~= ran do
		if script.Parent.Value < ran then
			script.Parent.Value = script.Parent.Value + 1
		elseif script.Parent.Value > ran then
			script.Parent.Value = script.Parent.Value - 1
		end
		wait(speed)
	end
end