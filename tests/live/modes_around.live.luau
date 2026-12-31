--[[
	Everything around the fight: choosing, watching, practising, the lesson, the shop, emotes, private servers (Crowd.luau).
]]

local Config = require("../../src/shared/Config")
local Crowd = require("./Crowd")
local Goods = require("../../src/shared/Config/Goods")
local Roster = require("../Roster")

local Game = Config.Game
local BAYS = Config.Place.Training.Bays

return function(T)
	local function town(count: number, set: { string }?): (any, { any })
		local crowd = Crowd.new({ guests = count, set = set })
		for _, guest in crowd.guests do
			guest:ask("Begin")
		end
		crowd:wait(0.3)
		for i, guest in crowd.guests do
			guest:stand(i * 8, 0)
		end
		crowd:wait(0.2)
		return crowd, crowd.guests
	end

	local function clean(crowd: any)
		T.eq(#crowd:errors(), 0, table.concat(crowd:errors(), "\n"))
	end

	T.describe("Choosing", function()
		T.it("in peace on the spot, not in a fight, and after a K.O.", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			a:ask("OpenChoosing")
			crowd:wait(0.2)
			T.eq(a.state.Phase, "Choosing")
			local at = a:fighter().Root.Position
			a:ask("Play", "Magnus")
			crowd:wait(0.4)
			T.eq(a.state.Phase, "Playing")
			T.eq(a:fighter().Character.Id, "Magnus")
			T.eq(a.state.Character, "Magnus")
			T.eq(a.state.Profile.LastCharacter, "Magnus")
			T.near(a:fighter().Root.Position.X, at.X, 6)
			b:hurt(a, 10)
			crowd:wait(0.2)
			a:ask("OpenChoosing")
			crowd:wait(0.2)
			T.eq(a.state.Phase, "Playing")
			T.truthy(a:toast("Error"))
			a:ask("Play", "Witty") -- without the menu: ignored
			crowd:wait(0.2)
			T.eq(a:fighter().Character.Id, "Magnus")
			b:knockOut(a)
			crowd:wait(1.5)
			a:ask("OpenChoosing")
			crowd:wait(5)
			T.eq(a.state.Phase, "Choosing", "nobody is pushed out of the menu")
			a:ask("Play", "Witty")
			crowd:wait(0.3)
			T.eq(a:fighter().Character.Id, "Witty")
			T.eq(a.state.Phase, "Playing")
			a:ask("OpenChoosing")
			crowd:wait(0.2)
			a:ask("Play", "Dummy")
			a:ask("Play", "Nobody")
			crowd:wait(0.2)
			T.eq(a.state.Phase, "Choosing")
			a:ask("CloseChoosing")
			crowd:wait(0.2)
			T.eq(a.state.Phase, "Playing")
			clean(crowd)
		end)

		T.it("the Eval bar outlives a K.O. and is gone with another character", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			a:hurt(b, 60)
			local eval = b:fighter().Eval.value
			T.truthy(eval > 0)
			a:knockOut(b)
			crowd:wait(4)
			T.truthy(b:fighter().Eval.value >= eval)
			crowd:wait(Game.Spawn.ChangeOutOfCombatSeconds)
			b:ask("OpenChoosing")
			crowd:wait(0.2)
			b:ask("Play", "Niemann")
			crowd:wait(0.3)
			T.eq(b:fighter().Eval.value, 0)
			clean(crowd)
		end)

		T.it("menus protect for a while, not again and again", function()
			local crowd, guests = town(2)
			local a = guests[1]
			crowd:wait(Game.Spawn.SafeSeconds)
			a:ask("Shield", true)
			crowd:wait(0.2)
			T.eq(a:fighter().Safe, true)
			a:ask("Shield", false)
			crowd:wait(2)
			T.eq(a:fighter().Safe, false)
			a:ask("Shield", true)
			crowd:wait(0.2)
			T.eq(a:fighter().Safe, false)
			clean(crowd)
		end)
	end)

	T.describe("Watching", function()
		T.it("one after the other, when they fall, leave, and back into the town", function()
			local crowd, guests = town(4)
			local a, b, c, d = guests[1], guests[2], guests[3], guests[4]
			a:ask("Watch", b.id)
			crowd:wait(0.3)
			T.eq(a.state.Phase, "Watching")
			T.eq(a.state.Watching, b:fighter().Id)
			T.eq(a:fighter(), nil)
			a:ask("WatchNext", 1)
			crowd:wait(0.2)
			T.eq(a.state.Watching, c:fighter().Id)
			b:knockOut(c)
			crowd:wait(4)
			T.eq(a.state.Watching, c:fighter().Id)
			crowd:leave(c)
			crowd:wait(0.4)
			T.truthy(a.state.Watching)
			T.eq(a.state.Phase, "Watching")
			crowd:leave(b)
			crowd:leave(d)
			crowd:wait(0.4)
			local watched = crowd.fighters.get(a.state.Watching)
			T.truthy(watched and not watched.Player, "only clockwork left to look at")
			a:ask("Watch", 0)
			crowd:wait(0.2)
			T.eq(a.state.Phase, "Playing")
			T.truthy(a:fighter())
			T.eq(a.state.Watching, nil)
			clean(crowd)
		end)
	end)

	T.describe("The practice bays", function()
		local function inBay(count: number)
			local crowd, guests = town(count)
			for i, guest in guests do
				guest:stand(BAYS[1].At[1] + i * 3, BAYS[1].At[2])
				crowd:wait(0.4)
			end
			crowd:wait(Game.Spawn.SafeSeconds)
			return crowd, guests
		end

		T.it("whoever came first decides, and only there", function()
			local crowd, guests = inBay(2)
			local a, b = guests[1], guests[2]
			T.eq(a.state.Training.InBay, 1)
			T.eq(a.state.Training.Mine, true)
			T.eq(b.state.Training.Mine, false)
			a:ask("Dummy", "Block")
			crowd:wait(0.3)
			T.eq(b.state.Training.Dummy, "Block")
			b:ask("Dummy", "Stand")
			crowd:wait(0.3)
			T.eq(a.state.Training.Dummy, "Block")
			T.truthy(b:toast("Error"))
			a:ask("Sparring", "Hard")
			crowd:wait(0.3)
			T.eq(a.state.Training.Dummy, "Sparring")
			T.eq(a.state.Training.Difficulty, "Hard")
			a:ask("SparringCharacter", "Witty")
			crowd:wait(0.3)
			T.eq(a.state.Training.Character, "Witty")
			local found = 0
			for _, fighter in crowd.fighters.all() do
				if not fighter.Player and fighter.Character.Id == "Witty" then
					found += 1
				end
			end
			T.eq(found, 1)
			a:stand(0, 0)
			crowd:wait(0.6)
			T.eq(a.state.Training.InBay, nil)
			T.eq(b.state.Training.Mine, true)
			a:ask("Dummy", "Stand")
			crowd:wait(0.3)
			T.eq(b.state.Training.Dummy, "Sparring")
			b:stand(8, 0)
			crowd:wait(Game.Practice.TidyAfterSeconds + 1)
			T.eq(crowd:get("Modes.Bays").Plans[1].Dummy, BAYS[1].Dummy)
			clean(crowd)
		end)

		T.it("two hurt each other only when both want to", function()
			local crowd, guests = inBay(2)
			local a, b = guests[1], guests[2]
			local function can(): boolean
				return crowd:run(function()
					return crowd.fighters.canHurt(a:fighter(), b:fighter())
				end)
			end
			T.eq(can(), false)
			a:ask("PracticeTogether")
			crowd:wait(0.3)
			T.eq(can(), false)
			T.eq(a.state.Training.TogetherWith, b.id)
			b:ask("PracticeTogether")
			crowd:wait(0.3)
			T.eq(can(), true)
			T.eq(a.state.Training.Together, true)
			a:knockOut(b)
			crowd:wait(4)
			T.eq(a:session().Knockouts, 0, "practice doesn't count")
			T.eq(a.state.Profile.Knockouts, 0)
			clean(crowd)
		end)

		for _, id in Roster.Ids do
			if not Roster.All[id].Domain then
				continue
			end
			T.it(`{id}: a domain opened there is not the way out`, function()
				local crowd, guests = town(1)
				local a = guests[1]
				a:ask("OpenChoosing")
				crowd:wait(0.2)
				a:ask("Play", id)
				crowd:wait(0.5)
				T.eq(a:fighter().Character.Id, id)
				a:stand(BAYS[1].At[1] + 3, BAYS[1].At[2])
				crowd:wait(Game.Spawn.SafeSeconds + 0.3)
				T.eq(a.state.Training.InBay, 1)
				a:ask("TrainingOption", "FullMeter")
				crowd:wait(0.3)
				local awakenings = crowd:get("Fight.Awakenings")
				crowd:run(function()
					awakenings.give(a:fighter())
				end)
				crowd:wait(0.2)
				local _, refused = crowd:run(function()
					return awakenings.press(a:fighter())
				end)
				T.eq(refused, nil)
				local domains = crowd:get("Fight.Domains")
				T.truthy(
					crowd:waitFor(8, function()
						return string.find(a:fighter().Arena, "Domain", 1, true) ~= nil
					end),
					"no domain"
				)
				crowd:wait(1)
				T.eq(a:fighter().Model:GetAttribute("Awake"), true, "awake inside")
				T.eq(a.state.Training.InBay, 1)
				T.truthy(a:fighter().Training.FullMeter, "what was switched on at the board")
				crowd:run(function()
					domains.of(a:fighter()):Close("Test")
				end)
				crowd:wait(2)
				T.eq(a:fighter().Arena, "Town")
				T.eq(a:fighter().Model:GetAttribute("Awake"), true, "awake afterwards")
				T.eq(a.state.Training.InBay, 1)
				a:stand(0, 0)
				crowd:wait(0.6)
				T.eq(a:fighter().Model:GetAttribute("Awake"), false, "awake in the street")
				clean(crowd)
			end)
		end

		T.it("help for oneself ends at the door", function()
			local crowd, guests = inBay(1)
			local a = guests[1]
			a:ask("TrainingOption", "FullMeter")
			a:ask("TrainingOption", "NoCooldowns")
			a:ask("TrainingOption", "Wings")
			crowd:wait(0.5)
			T.eq(a.state.Training.Options.FullMeter, true)
			T.eq(a.state.Training.Options.Wings, nil)
			T.truthy(a:fighter().Eval.value >= Config.Fight.Eval.Max)
			a:stand(0, 0)
			crowd:wait(0.5)
			T.eq(next(a:fighter().Training), nil)
			T.eq(a:fighter().Eval.value, 0)
			a:ask("TrainingOption", "FullMeter")
			crowd:wait(0.3)
			T.eq(next(a:fighter().Training), nil)
			clean(crowd)
		end)
	end)

	T.describe("The lesson", function()
		T.it("goes through all steps even for somebody who does nothing, pays once, nobody interferes", function()
			local crowd, guests = town(2, { "Game.Tutorial.MaxSecondsPerStep=3" })
			local a, b = guests[1], guests[2]
			local before = a.state.Profile.Pawns
			a:ask("Lesson", "Start")
			crowd:wait(0.3)
			T.eq(a.state.Tutorial.Step, "Hit")
			T.eq(a.state.Tutorial.Of, #Game.Tutorial.Steps)
			T.eq(a:fighter().Character.Id, Game.Tutorial.Character)
			local seen = {}
			crowd:run(function()
				crowd.fighters.endProtection(a:fighter())
			end)
			T.eq(
				crowd:run(function()
					return crowd.fighters.canHurt(b:fighter(), a:fighter())
				end),
				false
			)
			T.truthy(crowd:waitFor(60, function()
				if a.state.Tutorial then
					seen[a.state.Tutorial.Step] = true
				end
				return a.state.Tutorial == nil
			end))
			for _, step in Game.Tutorial.Steps do
				T.truthy(seen[step.Id], step.Id)
			end
			crowd:wait(0.3)
			T.eq(a.state.Profile.TutorialDone, true)
			T.eq(a.state.Profile.Pawns, before + Game.Pawns.Tutorial)
			T.eq(a:fighter().State.dead, false)
			T.eq(next(a:fighter().Training), nil)
			crowd:wait(Game.Spawn.ChangeOutOfCombatSeconds)
			a:ask("Lesson", "Start")
			crowd:wait(0.3)
			for _ = 1, #Game.Tutorial.Steps do
				a:ask("Lesson", "Skip")
				crowd:wait(0.3)
			end
			T.eq(a.state.Tutorial, nil)
			T.eq(a.state.Profile.Pawns, before + Game.Pawns.Tutorial)
			clean(crowd)
		end)

		T.it("is over for whoever walks off, stops or leaves; their king goes too", function()
			local crowd, guests = town(3)
			local a, b, c = guests[1], guests[2], guests[3]
			local function kings(): number
				local count = 0
				for _, fighter in crowd.fighters.all() do
					if fighter.Character.Id == "Dummy" and fighter.Name == Config.Practice.KingName then
						count += 1
					end
				end
				return count
			end
			local usual = kings()
			for _, guest in guests do
				guest:ask("Lesson", "Start")
			end
			crowd:wait(0.4)
			T.eq(kings(), usual + 3)
			a:stand(a:fighter().Root.Position.X, a:fighter().Root.Position.Z + Game.Tutorial.LeaveStuds + 5)
			b:ask("Lesson", "Stop")
			crowd:leave(c)
			crowd:wait(0.6)
			T.eq(kings(), usual)
			T.eq(a.state.Tutorial, nil)
			T.eq(b.state.Tutorial, nil)
			clean(crowd)
		end)
	end)

	T.describe("One's own things", function()
		T.it("the evil coach can't be bought: he comes with 25 caught hits", function()
			local crowd, guests = town(1)
			local a = guests[1]
			crowd:run(function()
				a:data().Pawns = 5000
			end)
			local slot = "CostumeColors/Gotham"
			a:ask("Buy", "ColorsGothamEvil")
			a:ask("Wear", `{slot}:ColorsGothamEvil`)
			crowd:wait(0.3)
			T.eq(a:data().Pawns, 5000)
			T.eq(a.state.Profile.Worn[slot], nil)
			crowd:run(function()
				crowd:get("Server.Events").Deed:Fire(a:fighter(), "OtherCoach", 25)
			end)
			crowd:wait(0.3)
			a:ask("Wear", `{slot}:ColorsGothamEvil`)
			crowd:wait(0.3)
			T.eq(a.state.Profile.Worn[slot], "ColorsGothamEvil")
			T.eq(a:fighter().Model:GetAttribute("CostumeColors"), "ColorsGothamEvil")
			clean(crowd)
		end)
		T.it("buying, wearing, titles, the wheel", function()
			local crowd, guests = town(1)
			local a = guests[1]
			crowd:run(function()
				a:data().Pawns = 5000
			end)
			local goods = {}
			for _, good in Goods do
				if good.Price > 0 and not goods[good.Kind] then
					goods[good.Kind] = good
				end
			end
			local effect = goods.KnockoutEffect or goods.Trail
			T.truthy(effect, "something to buy for Pawns")
			a:ask("Wear", `{effect.Kind}:{effect.Id}`)
			crowd:wait(0.2)
			T.eq(a.state.Profile.Worn[effect.Kind], nil)
			a:ask("Buy", effect.Id)
			a:ask("Buy", effect.Id)
			crowd:wait(0.3)
			T.eq(a.state.Profile.Pawns, 5000 - effect.Price, "paid once")
			a:ask("Wear", `{effect.Kind}:{effect.Id}`)
			crowd:wait(0.3)
			T.eq(a.state.Profile.Worn[effect.Kind], effect.Id)
			a:ask("Wear", `{effect.Kind}:`)
			crowd:wait(0.3)
			T.eq(a.state.Profile.Worn[effect.Kind], nil)
			a:ask("TitleSet", "Knight")
			crowd:wait(1)
			T.eq(a.state.Profile.Title, "")
			crowd:run(function()
				a:data().Knockouts = 60
			end)
			a:ask("TitleSet", "Knight")
			crowd:wait(0.3)
			T.eq(a.state.Profile.Title, "Knight")
			a:ask("WheelSet", "8:Bow")
			crowd:wait(0.3)
			T.eq(a.state.Profile.Wheel[8], "Bow")
			a:ask("WheelSet", "9:Bow")
			a:ask("WheelSet", "1:CanCan")
			crowd:wait(0.3)
			T.eq(a.state.Profile.Wheel[1], "Wave")
			clean(crowd)
		end)

		T.it("emotes end with walking and can be joined", function()
			local crowd, guests = town(2)
			local a, b = guests[1], guests[2]
			crowd:wait(Game.Spawn.SafeSeconds)
			b:stand(14, 0)
			a:ask("Emote", "Handshake")
			crowd:wait(0.2)
			T.truthy(a:fighter().Model:GetAttribute("Emote"))
			b:ask("JoinEmote", a:fighter().Id)
			crowd:wait(0.2)
			T.eq(string.match(b:fighter().Model:GetAttribute("Emote"), "^Handshake/%d+/(%d)/0$"), "2")
			a:stand(40, 0)
			crowd:wait(0.4)
			T.eq(a:fighter().Model:GetAttribute("Emote"), nil)
			a:ask("Emote", "CanCan")
			crowd:wait(0.2)
			T.eq(a:fighter().Model:GetAttribute("Emote"), nil, "not theirs")
			clean(crowd)
		end)

		T.it("settings are kept", function()
			local crowd, guests = town(1)
			local a = guests[1]
			local id = a.id
			a:ask("Setting", "Shake=0.5")
			a:ask("Setting", "Shake=9e9")
			a:ask("Setting", "Nonsense=1")
			a:ask("Setting", "Shake={")
			a:ask("ButtonPlace", "M1:850:720")
			crowd:wait(0.5)
			crowd:leave(a)
			crowd:wait(2)
			local again = crowd:join({ name = "again", userId = id })
			crowd:wait(1.5)
			T.eq(again.state.Settings.Shake, 0.5)
			T.eq(again.state.Settings.Nonsense, nil)
			T.eq(again.state.Settings.ButtonPlaces.M1[1], 850)
			clean(crowd)
		end)
	end)
end
