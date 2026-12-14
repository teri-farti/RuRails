game.Players.PlayerAdded:Connect(function(player)
	local leaderstats= Instance.new("Folder")
	leaderstats.Name= ("leaderstats")
	leaderstats.Parent= player

	local cash= Instance.new("IntValue")
	cash.Name= ("Cash")
	cash.Parent = leaderstats
	
	
	
	local Arm= Instance.new("Folder")
	Arm.Name= ("Arm")
	Arm.Parent= player


	local shotgun= Instance.new("IntValue")
	shotgun.Name= ("shotgun")
	shotgun.Parent = Arm
	
	local gun= Instance.new("IntValue")
	gun.Name= ("gun")
	gun.Parent = Arm
	
	local minigun= Instance.new("IntValue")
	minigun.Name= ("minigun")
	minigun.Parent = Arm
	
	local rocketlauncher= Instance.new("IntValue")
	rocketlauncher.Name= ("rocketlauncher")
	rocketlauncher.Parent = Arm
	
	local ak47= Instance.new("IntValue")
	ak47.Name= ("ak47")
	ak47.Parent = Arm
end)