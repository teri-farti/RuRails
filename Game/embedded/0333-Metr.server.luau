while wait(1) do
	script.Parent.Parent.Parent.Parent.Metr.Value = (math.floor(workspace["Ne Igra"].pos.Position.X - script.Parent.Parent.Parent.Parent.Position.X))
	script.Parent.Text = script.Parent.Parent.Parent.Parent.Metr.Value .."M"
end