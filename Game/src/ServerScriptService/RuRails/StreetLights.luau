local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local Shared = game.ReplicatedStorage:WaitForChild("RuRails")
local Config, Util = require(Shared.Config), require(Shared.Util)
local Lights = {}
local initialized = false
local lastNight
local function update(model)
	if not model:IsDescendantOf(workspace) then return end
	local night = Lighting.ClockTime < 6 or Lighting.ClockTime > 17
	for _, instance in model:GetDescendants() do
		if instance:IsA("Light") or instance:IsA("Beam") then instance.Enabled = night
		elseif instance:IsA("BasePart") and instance.Name == "Light" then
			instance.Material = if night then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end
function Lights.Init()
	if initialized then return end
	initialized = true
	Util.observeTag(Config.LightTag, update)
	Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
		local night = Lighting.ClockTime < 6 or Lighting.ClockTime > 17
		if night == lastNight then return end
		lastNight = night
		for _, model in CollectionService:GetTagged(Config.LightTag) do update(model) end
	end)
end
return Lights
