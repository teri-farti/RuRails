local BuyTools = {"AK47", "C4", "Gun", "Mini Gun", "Shot gun", "AmmunitionAK47", "AmmunitionGun", "AmmunitionMiniGun", "AmmunitionRocketLauncher", "AmmunitionShotGun"}
for i = 1,10,1 do
	local Tool = script.Parent[BuyTools[i]]
	Tool[BuyTools[i]].cennic.SurfaceGui.TextLabel.Text =  "$" .. Tool[BuyTools[i]].Cash.Value 
end