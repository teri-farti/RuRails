local text = "Find a canister, and press E"
local boolleion = true
function toch(hit, gui, pos)
	local plr = game.Players:FindFirstChild(hit.Parent.Name)
	if plr then
		if pos == 1 then
			pos = 2
			text = "Find a train"
			gui.Text.Text = "F"
			wait(0.1)
			gui.Text.Text = "Fi"
			wait(0.1)
			gui.Text.Text = "Fin"
			wait(0.1)
			gui.Text.Text = "Find"
			wait(0.1)
			gui.Text.Text = "Find a"
			wait(0.1)
			gui.Text.Text = "Find a t"
			wait(0.1)
			gui.Text.Text = "Find a tr"
			wait(0.1)
			gui.Text.Text = "Find a tra"
			wait(0.1)
			gui.Text.Text = "Find a trai"
			wait(0.1)
			gui.Text.Text = "Find a train"
		end
	end
	
	workspace.Models.Terain.Start.tra.Touched:Connect(function(hit)
		local plr2 = game.Players:FindFirstChild(hit.Parent.Name)
		if plr2 then
			if plr then
				if pos == 2 then
					if gui.Text.Text == "Find a train" then
						pos = 3
						text ="Refuel the train"
						gui.Text.Text = "R"
						wait(0.1)
						gui.Text.Text = "Re"
						wait(0.1)
						gui.Text.Text = "Ref"
						wait(0.1)
						gui.Text.Text = "Refu"
						wait(0.1)
						gui.Text.Text = "Refue"
						wait(0.1)
						gui.Text.Text = "Refuel"
						wait(0.1)
						gui.Text.Text = "Refuel t"
						wait(0.1)
						gui.Text.Text = "Refuel th"
						wait(0.1)
						gui.Text.Text = "Refuel the"
						wait(0.1)
						gui.Text.Text = "Refuel the t"
						wait(0.1)
						gui.Text.Text = "Refuel the tr"
						wait(0.1)
						gui.Text.Text = "Refuel the tra"
						wait(0.1)
						gui.Text.Text = "Refuel the trai"
						wait(0.1)
						gui.Text.Text = "Refuel the train"
					end
				end
			end
			workspace.Models.Terain.Train.TrainEnginecar.Darka.Touched:Connect(function(hit)
				if hit.Parent.Name == "Сanister" then
					if gui.Text.Text == "Refuel the train" then
						if pos == 3 then
							pos = 4
							text = "Okay, now get going!"
							gui.Text.Text = "O"
							wait(0.1)
							gui.Text.Text = "Ok"
							wait(0.1)
							gui.Text.Text = "Oka"
							wait(0.1)
							gui.Text.Text = "Okay"
							wait(0.1)
							gui.Text.Text = "Okay,"
							wait(0.1)
							gui.Text.Text = "Okay, n"
							wait(0.1)
							gui.Text.Text = "Okay, no"
							wait(0.1)
							gui.Text.Text = "Okay, now "
							wait(0.1)
							gui.Text.Text = "Okay, now g"
							wait(0.1)
							gui.Text.Text = "Okay, now ge"
							wait(0.1)
							gui.Text.Text = "Okay, now get"
							wait(0.1)
							gui.Text.Text = "Okay, now get g"
							wait(0.1)
							gui.Text.Text = "Okay, now get go"
							wait(0.1)
							gui.Text.Text = "Okay, now get goi"
							wait(0.1)
							gui.Text.Text = "Okay, now get goin"
							wait(0.1)
							gui.Text.Text = "Okay, now get going"
							wait(0.1)
							gui.Text.Text = "Okay, now get going!"
							wait(3)
							gui:Destroy()
							wait(30)
							boolleion = false
						end
					end
				end
			end)
		end
	end)
end
game.Players.PlayerAdded:Connect(function(player)
	if boolleion then
		local pos = 1
		local gui = game.ReplicatedStorage.GUI.Education:Clone()
		gui.Text.Text = text
		wait(5)
		gui.Parent = player.PlayerGui
		workspace.Models.Terain.Start.can.Touched:Connect(function(hit)
			if pos == 1 then
				toch(hit, gui, pos)
				pos = 2
			end
		end)
		workspace.Models.Terain.Start.can2.Touched:Connect(function(hit)
			if pos == 1 then
				toch(hit, gui, pos)
				pos = 2
			end
		end)
		workspace.Models.Terain.Start.can3.Touched:Connect(function(hit)
			if pos == 1 then
				toch(hit, gui, pos)
				pos = 2
			end
		end)
	end
end)
