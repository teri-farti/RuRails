-- Temporary server playtest: exercise real VehicleSeat throttle and controls.
local train=workspace.Models.Terain.Train
local body=train.TrainEnginecar
local player=game.Players:GetPlayers()[1]
local humanoid=player.Character.Humanoid
player.Character.HumanoidRootPart.Anchored=false
local seat=body:FindFirstChildWhichIsA("VehicleSeat",true)
assert(seat,"Driver seat missing")
seat:Sit(humanoid)
task.wait(0.3)
assert(seat.Occupant==humanoid,"Driver must occupy the seat")
local wheel=body.lever.pullS.hitbox.RR_ControlMotor
local gear=body.ruchka.Ss.Block.RR_ControlMotor
local wheelBefore,gearBefore=wheel.C0,gear.C0
local input=game:GetService("RunService").PreSimulation:Connect(function() seat.ThrottleFloat=1 end)
task.wait(2.6)
input:Disconnect();seat.ThrottleFloat=0
local speed=body.Speed.Value
local currentGear=train:GetAttribute("RR_Gear")
local wheelMoved=not wheel.C0:FuzzyEq(wheelBefore,0.01)
local gearMoved=not gear.C0:FuzzyEq(gearBefore,0.01)
humanoid.Sit=false
assert(speed>20,"Throttle must move the train")
assert(wheelMoved,"Throttle wheel must rotate while driving")
assert(gearMoved and currentGear>=1,"Gear lever must follow driving gears")
return {speed=speed,gear=currentGear,wheelMoved=wheelMoved,gearMoved=gearMoved}
