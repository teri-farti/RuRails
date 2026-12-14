while wait(1) do
	if game.Lighting.ClockTime >= 7 and game.Lighting.ClockTime <= 18 then
		if workspace["Ne Igra"].Day.Playing == false then
			workspace["Ne Igra"].Night:Stop()
			workspace["Ne Igra"].Day:Play()
		end
	else
		if workspace["Ne Igra"].Night.Playing == false then
			workspace["Ne Igra"].Day:Stop()
			workspace["Ne Igra"].Night:Play()
		end
	end
end