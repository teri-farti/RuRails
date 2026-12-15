script.Parent.Damage.OnServerEvent:Connect(function(plr, hitHumanoid, Damage)
	hitHumanoid.Health -= Damage
end)