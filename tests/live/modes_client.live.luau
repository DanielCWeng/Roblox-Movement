-- What the clients make of server/Modes: two and three of them, far away from the server, with all of the game's scripts.

local roblox = require("@lune/roblox")

local Crowd = require("./Crowd")

local Vector3 = roblox.Vector3

local FAR = 0.2 -- seconds there and back

local function seat(name: string): any
	return { name = name, scripts = true, ping = FAR }
end

return function(T)
	T.describe("the game around the fight, seen by its players", function()
		local crowd =
			Crowd.new({ guests = { seat("Ann"), seat("Ben"), seat("Cleo") }, set = { "Game.Spawn.SafeSeconds=0.2" } })
		local a, b, c = crowd.guests[1], crowd.guests[2], crowd.guests[3]

		local function client(guest: any, name: string): any
			return crowd.stage:module(guest.seat, name)
		end
		local function state(guest: any): any
			return client(guest, "Modes.ClientState").State
		end
		local function onClient(guest: any, fn: () -> any): any
			local out
			guest.seat:onNextFrame(function()
				out = fn()
			end)
			crowd:wait(0.1)
			return out
		end
		local function ask(guest: any, name: string, value: any)
			onClient(guest, function()
				client(guest, "Modes.ClientState").ask(name, value)
			end)
			crowd:wait(FAR + 0.2)
		end
		local function together()
			for i, guest in { a, b, c } do
				guest:stand((i - 1) * 5, if i == 3 then 60 else 0, Vector3.new(2.5, 0, if i == 3 then 0 else 0.1))
			end
			crowd:wait(6)
		end

		T.it("from the title into the town", function()
			crowd:wait(3)
			for _, guest in { a, b, c } do
				ask(guest, "Begin")
				ask(guest, "JustPlay", "Gotham")
				T.eq(state(guest).Phase, "Playing")
				T.truthy(client(guest, "Bodies").mine())
				T.eq(#state(guest).Players, 3)
			end
		end)

		T.it("whoever stands close by can be asked for a duel, with the key", function()
			together()
			T.eq(state(a).Nearby.Duel, b.id)
			T.eq(state(c).Nearby.Duel, nil)
			a.seat:press("E", 0.1)
			crowd:wait(0.8)
			T.eq(state(a).Duel, nil, "a tap isn't a question")
			a.seat:press("E", 0.7)
			crowd:wait(1.2)
			T.eq(state(a).Duel.Stage, "Asked")
			T.eq(state(b).Requests[1].From, a.id)
			T.eq(state(a).Nearby.Duel, nil)
			ask(b, "DuelAnswer", false)
			crowd:wait(0.5)
			T.eq(state(a).Duel, nil)
		end)

		T.it("an emote is joined with a tap, and seen by everybody", function()
			ask(a, "Emote", "Handshake")
			crowd:wait(0.4)
			local emote = client(b, "Bodies").get(a:fighter().Id).Model:GetAttribute("Emote")
			T.eq(emote, "Handshake/1/1/1")
			T.eq(state(b).Nearby.Join, a:fighter().Id)
			b.seat:press("E", 0.1)
			crowd:wait(1)
			T.truthy(string.find(b:fighter().Model:GetAttribute("Emote") or "", "^Handshake/%d+/2/0$"))
			T.eq(state(c).Nearby.Join, nil)
			crowd:wait(3)
		end)

		T.it("walking away ends one's own at once", function()
			crowd:wait(2)
			ask(a, "Emote", "Think")
			crowd:wait(0.4)
			T.truthy(a:fighter().Model:GetAttribute("Emote"))
			a.seat:press("W", 0.5)
			crowd:wait(1.2)
			T.eq(a:fighter().Model:GetAttribute("Emote"), nil)
		end)

		T.it("the camera goes with whom one watches, and comes back", function()
			crowd:wait(5)
			ask(c, "Watch", a.id)
			crowd:wait(0.4)
			T.eq(state(c).Phase, "Watching")
			T.eq(state(c).Watching, a:fighter().Id)
			local function eye(): any
				return c.seat.client:service("Workspace").CurrentCamera
			end
			T.eq(eye().CameraSubject.Parent.Name, client(c, "Bodies").get(a:fighter().Id).Model.Name)
			local at = a:fighter().Root.Position
			T.truthy((eye().CFrame.Position - at).Magnitude < 30, "close to them")
			ask(c, "Watch", 0)
			crowd:wait(1)
			T.eq(state(c).Phase, "Playing")
			T.eq(state(c).Watching, nil)
			T.eq(eye().CameraSubject, client(c, "Bodies").mine().Humanoid)
		end)

		T.it("bought effects are shown, and a duel is played to its end", function()
			crowd:run(function()
				a:fighter().Model:SetAttribute("KnockoutEffect", "KoPigeons")
				b:fighter().Model:SetAttribute("WalkTrail", "TrailNotes")
			end)
			b.seat:press("W", 0.6)
			together()
			ask(a, "Duel", b.id)
			ask(b, "DuelAnswer", true)
			T.truthy(crowd:waitFor(14, function()
				return state(a).Duel and state(a).Duel.Stage == "Fighting"
			end))
			for _ = 1, 2 do
				T.truthy(crowd:waitFor(14, function()
					return state(a).Duel.Stage == "Fighting"
				end))
				a:knockOut(b)
				crowd:wait(1)
			end
			T.truthy(crowd:waitFor(6, function()
				return state(a).Duel.Stage == "Result"
			end))
			T.eq(state(a).Duel.Result, "Won")
			T.eq(state(b).Duel.Result, "Lost")
			crowd:wait(14)
			T.eq(state(a).Duel, nil)
			T.eq(state(b).Phase, "Playing")
		end)

		T.it("without an error on any side", function()
			T.eq(table.concat(crowd:errors(), "\n"), "")
		end)
	end)
end
