while wait(0.1) do
	if 	script.run.Value == false then
		if script.time.Value > 0 then
			script.time.Value -= 1
		else
			script.Parent.view.Value = 70
			script.Parent.speed.Value = 16
		end
		if script.speed.Value < 100 then
			script.speed.Value += 1
		end
	elseif script.time.Value <= 0 then
	
		if script.speed.Value > 0 then
			script.speed.Value -= 1
		else
			script.Parent.view.Value = 70
			script.Parent.speed.Value = 16
			script.run.Value = false
		end
	end
end