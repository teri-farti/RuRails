while wait(4) do
	local ran = math.random(0, 10000)
	while script.Parent.Value ~= ran do
		if script.Parent.Value < ran then
			script.Parent.Value = script.Parent.Value + 1
		elseif script.Parent.Value > ran then
			script.Parent.Value = script.Parent.Value - 1
		end
	end
end