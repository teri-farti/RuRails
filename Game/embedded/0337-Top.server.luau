local TrainEnginecar = script.Parent.Parent.Parent.Parent
while wait(1) do
	script.Parent.Text = script.Parent.Parent.Parent.Parent.Top.Value .."L"
	if script.Parent.Parent.Parent.Parent.Top.Value <= 70 then
		script.Parent.Parent.Parent.Parent.Top.Value = 0
		script.Parent.Text = script.Parent.Parent.Parent.Parent.Top.Value .."L"
		script.Parent.Parent.Parent.Parent.Parent["Main Conveyor"].Scripts.Enabled = false
		script.Parent.Parent.Parent.Parent.Ometr["Train Move Sound"]:Stop()
		TrainEnginecar.par.Value.Value = false
		TrainEnginecar.par.Part1.Smoke.Enabled = false
		TrainEnginecar.par.Part2.Smoke.Enabled = false
		TrainEnginecar.par.Part3.Smoke.Enabled = false
		TrainEnginecar.goom.Value.Value = false
		TrainEnginecar.goom.Part1.Smoke.Enabled = false
		TrainEnginecar.goom.Part2.Smoke.Enabled = false
		TrainEnginecar.goom.Part3.Smoke.Enabled = false
		TrainEnginecar.goom.Part4.Smoke.Enabled = false
	end
end