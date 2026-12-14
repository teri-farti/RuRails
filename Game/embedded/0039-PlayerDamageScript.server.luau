local fire = Instance.new("Fire") -- making fire
fire.Parent = script.Parent -- putting it in the parent
fire.Heat = 10
fire.Size = 4

for i = 1, 100 do
	script.Parent.Parent.Humanoid:TakeDamage(0.1) -- making the player take damage
	wait(0.1)
end

fire:Destroy() -- removing the fire and the script
script:Destroy()