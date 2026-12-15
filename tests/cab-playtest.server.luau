-- Inject as a temporary ServerScript during a Studio playtest.
local Http = game:GetService("HttpService")
local rows = {}
local input
local ok, err = pcall(function()
	local t = workspace:FindFirstChild("Train") or workspace.Models.Terain.Train
	local b = t.TrainEnginecar
	local state = require(game.ServerScriptService.RuRails.Train).Register(t)
	local p = game.Players:GetPlayers()[1]
	local h = p.Character:FindFirstChildOfClass("Humanoid")
	p.Character.HumanoidRootPart.Anchored = false
	local seat = b:FindFirstChildWhichIsA("VehicleSeat", true)
	seat:Sit(h)
	task.wait(1)
	assert(seat.Occupant == h, "Player did not sit")
	local lever, handle
	for _, c in state.drivingControls do
		if c.sliding then lever = c else handle = c end
	end
	local function sample(label)
		local row = {stage=label, speed=b.Speed.Value, fuel=b.Top.Value,
			gear=t:GetAttribute("RR_Gear"), handleDegrees=-340*handle.position, leverPosition=lever.position}
		for _, g in state.gauges do
			row[if g.name == "Speed" then "speedNeedleDegrees" else "fuelNeedleDegrees"] = math.deg(g.angle)
		end
		table.insert(rows, row)
		print("RR_CAB_TEST " .. Http:JSONEncode(row))
		return row
	end
	local first = sample("stationary")
	assert(math.abs(first.fuelNeedleDegrees+80*first.fuel/10000) < 0.2, "Fuel must reflect fraction of full capacity")
	assert(math.abs(first.speedNeedleDegrees) < 0.2, "Speed must start at minimum")
	local throttle = 1
	input = game:GetService("RunService").PreSimulation:Connect(function() seat.ThrottleFloat = throttle end)
	task.wait(1.2)
	sample("accelerating")
	task.wait(2)
	local top = sample("maximum")
	assert(top.speed == 70, "Train must reach maximum speed")
	assert(math.abs(top.handleDegrees+340) < 0.2, "Handle must reach 340 degrees")
	assert(math.abs(top.speedNeedleDegrees+300) < 0.2, "Speed gauge must reach -300 degrees")
	assert(math.abs(top.leverPosition-1) < 0.001, "Lever must reach final gear")
	throttle = -1
	task.wait(2.5)
	local stopped = sample("braked")
	assert(stopped.speed == 0 and math.abs(stopped.handleDegrees) < 0.2, "Handle must return when braking")
	assert(math.abs(stopped.speedNeedleDegrees) < 0.2, "Speed gauge must return to minimum")
	for _, fuel in {0, 5000, 10000} do
		b.Top.Value = fuel
		task.wait(1.1)
		local row = sample("fuel_" .. fuel)
		assert(math.abs(row.fuelNeedleDegrees+80*fuel/10000) < 0.2, "Fuel needle sweep")
		assert(math.abs(row.speedNeedleDegrees) < 0.2, "Fuel changed speed needle")
	end
	input:Disconnect()
	seat.ThrottleFloat = 0
	h.Sit = false
end)
if input then input:Disconnect() end
workspace:SetAttribute("RR_CabPlaytestLog", Http:JSONEncode({passed=ok, error=if ok then nil else tostring(err), samples=rows}))
print("RR_CAB_TEST " .. (if ok then "PASS" else tostring(err)))
