pos = workspace["Ne Igra"].pos.Position.X
while wait(1) do
	script.Parent.Parent.Parent.Parent.Speed.Value = math.floor(pos - script.Parent.Parent.Parent.Parent.Position.X) 
	if script.Parent.Parent.Parent.Parent.Speed.Value >= 0 then
		script.Parent.Text = script.Parent.Parent.Parent.Parent.Speed.Value .."M/H"
	end

	if script.Parent.Parent.Parent.Parent.Speed.Value  > 0 then
		script.Parent.Parent.Parent.Parent.Top.Value -= math.floor(script.Parent.Parent.Parent.Parent.Speed.Value / 2)
	end
	if script.Parent.Parent.Parent.Parent.Speed.Value  > 20 then
		script.Parent.Parent.Parent.Parent.Parent["Joint Breaker Brick by Zonex64"].Toucheds.Enabled = true
	else
		script.Parent.Parent.Parent.Parent.Parent["Joint Breaker Brick by Zonex64"].Toucheds.Enabled = false
	end
	pos = script.Parent.Parent.Parent.Parent.Position.X
end

