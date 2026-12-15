-- Run as a temporary ServerScript in a Studio playtest so require uses the
-- same module state as the actual train scripts, rather than the MCP sandbox.
local T=require(game.ServerScriptService.RuRails.Train)
local train=workspace.Models.Terain.Train
local b=train.TrainEnginecar
local actor=Instance.new("Model")
local h=Instance.new("Humanoid");h.RequiresNeck=false;h.Parent=actor
local root=Instance.new("Part");root.Name="HumanoidRootPart";root.Anchored=true;root.Parent=actor
local fake={Character=actor}
local result={}
for _,g in {b.Grani.Mid.LeftDoor,b.Grani.Mid.RightDoor,b.dorka.Model} do
	local moving=g:FindFirstChild("Loops") or g:FindFirstChild("Solo") or g.Door
	local motor=moving.RR_ControlMotor
	local before=motor.C0
	local offsets={}
	for _,part in g:GetDescendants() do
		if part:IsA("BasePart") and part.Name~="one" and part.Name~="two" then offsets[part]=moving.CFrame:ToObjectSpace(part.CFrame) end
	end
	local vertical=g.Door.CFrame:VectorToObjectSpace(Vector3.yAxis)
	root.Position=moving.Position+Vector3.new(0,0,3)
	T.ActivateControl(moving,fake);task.wait(0.65)
	assert(not motor.C0:FuzzyEq(before,0.001),g.Name.." must open")
	assert(g.Door.CFrame:VectorToWorldSpace(vertical):Dot(Vector3.yAxis)>0.99,g.Name.." must stay upright")
	for part,offset in offsets do
		assert(moving.CFrame:ToObjectSpace(part.CFrame):FuzzyEq(offset,0.015),part.Name.." left behind")
	end
	result[g:GetFullName()]=true
end
for _,role in {"Front","Back"} do
	local button
	for _,part in b:GetDescendants() do
		if part:IsA("BasePart") and part:GetAttribute("RR_ControlRole")==role then button=part end
	end
	assert(button,"Missing light button")
	root.Position=button.Position+Vector3.new(0,0,3)
	T.ActivateControl(button,fake);task.wait(0.1)
	for _,light in b.Grani.LIghts[role]:GetDescendants() do
		if light:IsA("Light") or light:IsA("Beam") then assert(not light.Enabled,role.." must turn off on first press") end
	end
	task.wait(0.8)
	T.ActivateControl(button,fake);task.wait(0.1)
	for _,light in b.Grani.LIghts[role]:GetDescendants() do
		if light:IsA("Light") or light:IsA("Beam") then assert(light.Enabled,role.." must turn back on") end
	end
	result[role]=true
end
actor:Destroy()
return result
