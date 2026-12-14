function Zapravka(hit, Dop)
	script.Parent.Parent.Top.Value += Dop
	hit.Parent:Destroy()
	script.Parent.Fire:Play()
	script.Parent.Parent.Parent["Main Conveyor"].Scripts.Enabled = true
end



script.Parent.Touched:Connect(function(hit)
	if script.Parent.Parent.Top.Value <= 10000 then
		if hit.Parent.Name == "Сanister" then
			Zapravka(hit, 1000)
		end
	end
end)