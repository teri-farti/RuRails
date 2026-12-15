function GetMoney(hit, Mony)
	local bag = game.ReplicatedStorage.Parts.Bag:Clone()
	bag.Parent = workspace
	bag.bag.Value.Value = Mony
	bag.bag.Size = Vector3.new(1.75 * (Mony/100),0.875 * (Mony/100),1.75 * (Mony/100))
	bag.bag.CFrame = script.Parent.CFrame
	hit.Parent:Destroy()
end

script.Parent.Touched:connect(function(hit)
	if hit.Parent.ClassName == "Tool"  then
		if hit.Parent.Name == "AK47" then
			local Mony = 125
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "C4" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Gun" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Healing  Drink" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Metal" then
			local Mony = 25
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Mini Gun" then
			local Mony = 250
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "RocketLauncher" then
			local Mony = 250
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Shot gun" then
			local Mony = 125
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Speed Drink" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "SprialWiring" then
			local Mony = 25
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Battery" then
			local Mony = 25
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "FlashLight" then
			local Mony = 25
			GetMoney(hit, Mony)
		end
	elseif hit.Parent:FindFirstChild("ThisMebel") then
		if hit.Parent.Name == "Cassette" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Chair" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Fridge" then
			local Mony = 100
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Gramophone" then
			local Mony = 100
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Microwave" then
			local Mony = 75
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Old Table" then
			local Mony = 25
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "RadioMag" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "RadioStal" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "RadioVintage" then
			local Mony = 50
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "Small Table" then
			local Mony = 25
			GetMoney(hit, Mony)
		elseif hit.Parent.Name == "TV" then
			local Mony = 100
			GetMoney(hit, Mony)
		end
	end
end)