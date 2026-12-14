-- Made by TheAlterShadow

-- Arms are deletable and wont affect the script, makesure you always rename (Ex: LightArm1) and must have the same properties when re-adding another arm.

-- Best, Lighting Technology is Set to "Future" for more realistic vibe

-- while true do fuction cause lag, this solution is best.

local lights = {
	{
		lightpart = script.Parent.LightArm2.Light,
		pointlight = script.Parent.LightArm2.Light.LightSource,
		FX = script.Parent.LightArm2.Light.LightBeamFX
	}
}

-- Function to update lights based on time
local function updateLights()
	local time = game.Lighting:GetMinutesAfterMidnight()
	
	-- 24h Format
	local Day = time >= 6 * 60 and time <= 17 * 60   -- Between 6 AM and 5 PM
	local Night = time > 17 * 60 or time < 6 * 60    -- After 5 PM or before 6 AM

	for _, light in ipairs(lights) do
		if Day then
			-- Reset lights if after 7 AM
			light.lightpart.Material = Enum.Material.SmoothPlastic
			light.pointlight.Enabled = false
			light.FX.Enabled = false
		end
		if Night then
			-- Set lights to Neon if after 5 PM
			light.lightpart.Material = Enum.Material.Neon
			light.pointlight.Enabled = true
			light.FX.Enabled = true
			
			light.lightpart.LightSource.Brightness = 0.8 -- change brightness
		end
	end
end

-- Timer to update lights every 1 second
local lastUpdateTime = 0
game:GetService("RunService").Heartbeat:Connect(function()
	local currentTime = tick() -- Get the current time
	if currentTime - lastUpdateTime >= 1 then  -- Only update once per second
		updateLights()
		lastUpdateTime = currentTime
	end
end)