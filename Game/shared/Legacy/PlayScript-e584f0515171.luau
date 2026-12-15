function onClicked(playerWhoClicked)
	game.Workspace.Generator.SoundBrick.Enginestart:Play()
	wait(1.6)
    game.Workspace.Generator.SoundBrick.Engine:Play()
    game.Workspace.Generator.SoundBrick.Engine1:Play()
    game.Workspace.Generator.SmokeBrick.Smoke.Enabled = true

end

 script.Parent.ClickDetector.MouseClick:connect(onClicked)
