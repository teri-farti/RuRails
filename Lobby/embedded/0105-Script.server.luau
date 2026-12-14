while wait() do
	local min = script.Parent.Value.Value
	local hour = 0
	while min > 59 do
		hour += 1
		min -= 60
	end
	if min < 10 then
		min = "0".. min
	end
	script.Parent.Text = hour ..":".. min
end