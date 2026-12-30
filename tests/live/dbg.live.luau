local Crowd = require("./Crowd")
return function(T)
	local crowd = Crowd.new({ guests = 2, set = { "Game.Tutorial.MaxSecondsPerStep=3" } })
	local a, b = crowd.guests[1], crowd.guests[2]
	a:ask("Begin")
	b:ask("Begin")
	crowd:wait(0.3)
	a:stand(8, 0)
	b:stand(16, 0)
	crowd:wait(4)
	a:ask("Emote", "Handshake")
	for i = 1, 6 do
		crowd:wait(0.05)
		print(a:fighter().Model:GetAttribute("Emote"), a:fighter().Root.Position)
	end
	b:ask("Lesson", "Start")
	for i = 1, 40 do
		crowd:wait(0.25)
		print(
			b.state.Tutorial and b.state.Tutorial.Step,
			b.state.Tutorial and b.state.Tutorial.Done,
			b:fighter().Root.Position,
			b:fighter().State.dead
		)
	end
	for _, e in crowd:errors() do
		print(e)
	end
end
