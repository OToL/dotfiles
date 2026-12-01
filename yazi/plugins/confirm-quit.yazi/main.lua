local function entry()
	local yes = ya.confirm {
		pos = { "center", w = 40, h = 5 },
		title = "Quit?",
		body = ui.Text("Do you want to quit?"),
	}
	if yes then
		ya.emit("quit", {})
	end
end

return { entry = entry }
