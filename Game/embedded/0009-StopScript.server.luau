function onClicked(playerWhoClicked)
   game.Workspace.Generator.SoundBrick.Engine:Stop()
   game.Workspace.Generator.SoundBrick.Engine1:Stop()
   game.Workspace.Generator.SoundBrick.Enginestop:Play()
   game.Workspace.Generator.SmokeBrick.Smoke.Enabled = false

end
 script.Parent.ClickDetector.MouseClick:connect(onClicked)