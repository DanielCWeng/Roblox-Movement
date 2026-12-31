-- Fischer's two pieces, his score, his doors and his chair, on the real server code.
local roblox = require("@lune/roblox")

local Arena = require("./Arena")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

return function(T)
	local arena = Arena.new()
	local hits = arena:get("Fight.Hits")
	local awakenings = arena:get("Fight.Awakenings")
	local cooldowns = arena:get("Fight.Moves")
	local events = arena:get("Events")
	local statuses = arena:get("Fight.Statuses")

	local deeds: { [string]: number } = {}
	arena:run(function()
		events.Deed:Connect(function(fighter, id, count)
			if fighter.Character.Id == "Fischer" then
				deeds[id] = (deeds[id] or 0) + count
			end
		end)
	end)

	local function clear()
		for _, fighter in table.clone(arena.fighters.all()) do
			arena:run(function()
				arena.fighters.remove(fighter)
			end)
		end
	end

	local function pair(distance: number): (any, any)
		clear()
		local a = arena:fighter("Fischer", 0, 0)
		local b = arena:fighter("Magnus", 0, -distance, a.Root.Position)
		arena:frames(5)
		return a, b
	end

	local function awake(fighter: any)
		arena:run(function()
			awakenings.give(fighter)
		end)
	end

	local function deal(from: any, to: any, hit: any, moveId: string?): string
		return arena:run(function()
			return hits.deal(from, to, hit, { MoveId = moveId or "Test" })
		end)
	end

	local function held(fighter: any, button: string, down: boolean)
		arena:run(function()
			arena:get("Body.InputIntake").press(fighter, button, down)
		end)
	end

	local function hold(fighter: any, piece: string)
		if fighter.Style ~= piece then
			arena:cast(fighter, "SwapPiece")
			arena:finish(fighter)
			arena:run(function()
				cooldowns.cooldown(fighter, "SwapPiece", 0)
			end)
		end
	end

	local function lost(fighter: any): number
		return fighter.State.maxHp - fighter.State.hp
	end

	T.describe("live Fischer", function()
		T.it("starts with the Bishop, and a change brings the other punches and skills", function()
			local a = pair(40)
			T.eq(a.Style, "Bishop")
			T.eq(a.Slots[1], "BestByTest")
			arena:cast(a, "SwapPiece")
			T.eq(arena:finish(a) >= 18, true, "without a hit it takes its time")
			T.eq(a.Style, "Rook")
			T.eq(a.Slots[1], "BackRank")
			T.eq(a.Slots[2], "CrushTheMind")
			T.eq(a.Model:GetAttribute("Style"), "Rook")
			T.eq((arena:cast(a, "SwapPiece")), false, "cooldown")
		end)

		T.it("right after a hit the change is quick and shortens the other cooldowns", function()
			local a, b = pair(4)
			arena:cast(a, "BestByTest", b)
			while next(a.Cast.Landed) == nil do
				arena:frames(1)
			end
			local before = a.Cooldowns.readyAt.BestByTest
			T.eq((arena:cast(a, "SwapPiece", b)), true, "cuts into the move that has hit")
			local frames = arena:finish(a, 60)
			assert(frames <= 24, `{frames} frames, hitstop included`)
			T.eq(a.Style, "Rook")
			T.near(a.Cooldowns.readyAt.BestByTest, before - 1.5, 0.01)
		end)

		T.it("Best by Test reaches 26 studs away and is counted", function()
			local a, b = pair(24)
			local before = deeds.BestByTest or 0
			arena:cast(a, "BestByTest", b)
			arena:finish(a, 120)
			T.near(lost(b), 11, 0.6)
			T.eq(deeds.BestByTest, before + 1)
		end)

		T.it("Long Diagonal, let go in time, cuts twice; held, it is the Poisoned Pawn", function()
			local a, b = pair(12)
			arena:cast(a, "LongDiagonal", b)
			arena:finish(a, 160)
			local plain = lost(b)
			a, b = pair(24)
			held(a, "Skill2", true)
			arena:cast(a, "LongDiagonal", b)
			arena:frames(16)
			T.eq(a.Cast and a.Cast.MoveId, "PoisonedPawn")
			held(a, "Skill2", false)
			arena:finish(a, 160)
			T.near(lost(b), 19, 0.6)
			assert(lost(b) > plain * 1.2, `{lost(b)} against {plain}`)
			T.eq(a.Score, 1, "a knockdown")
		end)

		T.it("the pawn was poisoned: nobody there, and he stands locked in; a block is somebody", function()
			local a, b = pair(60)
			held(a, "Skill2", true)
			arena:cast(a, "LongDiagonal", b)
			arena:frames(56)
			T.eq(a.Cast and a.Cast.MoveId, "LockedIn")
			T.eq((arena:cast(a, "BestByTest", b)), false, "nothing gets him out sooner")
			local frames = arena:finish(a, 120)
			assert(frames > 35, `only {frames} frames more`)
			a, b = pair(20)
			arena:run(function()
				b.Aim.Look = Vector3.new(0, 0, 1)
			end)
			held(b, "Block", true)
			held(a, "Skill2", true)
			arena:cast(a, "LongDiagonal", b)
			local wasLocked = false
			for _ = 1, 160 do
				wasLocked = wasLocked or (a.Cast ~= nil and a.Cast.MoveId == "LockedIn")
				arena:frames(1)
			end
			T.eq(wasLocked, false)
			assert(lost(b) < 6, `{lost(b)} through a block`)
		end)

		T.it("twenty in a row: a stroke for every move that lands, until he is hurt himself", function()
			local a, b = pair(5)
			b.State.maxHp, b.State.hp = 1000, 1000
			for _, strokes in { 0, 1, 19, 20 } do -- more in one go and whoever is hit can no longer be
				if strokes == 19 then
					a.Memory.Slate.Strokes = 19
				end
				local before = lost(b)
				deal(a, b, { Damage = 10, Stun = 5 })
				T.near(lost(b) - before, 10 * (1 + 0.01 * strokes), 0.02, `after {strokes}`)
				arena:frames(45)
			end
			T.eq(a.Memory.Slate.Strokes, 20)
			T.eq(deeds.TwentyInARow, 1)
			deal(b, a, { Damage = 1, Stun = 5 })
			T.eq(a.Memory.Slate, nil, "wiped")
			arena:frames(240)
			deal(a, b, { Damage = 10, Stun = 5 })
			T.eq(a.Memory.Slate.Strokes, 1)
			arena:frames(15 * 60 + 20)
			T.eq(a.Memory.Slate, nil, "too long a pause")
		end)

		T.it("Back Rank carries them and knocks them down at the end", function()
			local a, b = pair(6)
			hold(a, "Rook")
			local start = b.Root.Position.Z
			arena:cast(a, "BackRank", b)
			arena:finish(a, 150)
			arena:frames(30)
			T.near(lost(b), 9, 0.6)
			assert(start - b.Root.Position.Z > 22, `carried only {start - b.Root.Position.Z} studs`)
			T.eq(a.Score, 1, "a knockdown")
		end)

		T.it("Back Rank against a wall stops there and hurts more", function()
			local a, b = pair(6)
			hold(a, "Rook")
			local wall = arena:run(function()
				local part = arena.server.globals.Instance.new("Part")
				part.Size, part.CFrame = Vector3.new(30, 20, 2), CFrame.new(0, 10, -20)
				part.Anchored = true
				part.Parent = arena.server.globals.workspace
				return part
			end)
			arena:cast(a, "BackRank", b)
			arena:finish(a, 150)
			arena:frames(20)
			arena:run(function()
				wall:Destroy()
			end)
			T.near(lost(b), 4 + 11 + 3, 0.6, "three of them are what any wall takes from whoever is thrown into it")
			assert(b.Root.Position.Z > -20, "nobody goes through the wall")
		end)

		T.it("the queen flies, stays, and he is behind whoever she hit", function()
			local a, b = pair(30)
			arena:cast(a, "TheQueen", b)
			arena:finish(a, 90)
			for _ = 1, 40 do
				if a.Slots[3] == "AfterTheQueen" then
					break
				end
				arena:frames(1)
			end
			T.near(lost(b), 11, 0.6)
			T.eq(a.Slots[3], "AfterTheQueen", "the button now follows her")
			T.eq((arena:cast(a, "AfterTheQueen", b)), true)
			arena:finish(a, 90)
			T.near(lost(b), 17, 0.8)
			T.eq(a.Slots[3], "TheQueen")
			assert(a.Root.Position.Z < -25, "he went to her")
		end)

		T.it("a queen that hit nobody can still be followed, but not for long", function()
			local a = pair(60)
			local side = arena:fighter("Magnus", 40, 0)
			arena:cast(a, "TheQueen", side)
			arena:finish(a, 90)
			arena:frames(30)
			local reached = lost(side)
			T.near(reached, 11, 0.6)
			arena:frames(100)
			T.eq(a.Slots[3], "TheQueen", "she is gone after a second and a half")
			T.eq((arena:cast(a, "AfterTheQueen", side)), false)
		end)

		T.it("the back room: nothing can hit him, he comes out behind them, the next hit is harder", function()
			local a, b = pair(20)
			arena:cast(a, "BackRoom", b)
			arena:frames(20)
			T.eq(deal(b, a, { Damage = 5, Stun = 10 }), "Dodged")
			arena:finish(a, 90)
			local beyond = b.Root.Position.Z - a.Root.Position.Z
			assert(beyond > 3 and beyond < 7, `{beyond} studs behind them`)
			deal(a, b, { Damage = 5, Stun = 10 })
			T.near(lost(b), 9, 0.1, "five and four")
			deal(a, b, { Damage = 5, Stun = 10 })
			T.near(lost(b), 14, 0.1, "only once")
		end)

		T.it("without anybody in sight the door leads twenty studs ahead", function()
			local a = pair(90)
			T.eq((arena:cast(a, "BackRoom")), true)
			arena:finish(a, 90)
			T.near(a.Root.Position.Z, -20, 1.5)
		end)

		T.it("scores knockdowns and K.O.s, and six points awaken him", function()
			local a, b = pair(5)
			local before = deeds.SixNil or 0
			for i = 1, 4 do
				deal(a, b, { Damage = 1, Down = 10, Launch = { Distance = 1, Height = 1 } })
				T.eq(a.Score, i)
				deal(a, b, { Damage = 1, Down = 10, Grounded = true })
				T.eq(a.Score, i, "not twice for the same fall")
				arena:frames(140)
			end
			deal(a, b, { Damage = 500, Stun = 5 })
			T.eq(a.Score, 6)
			T.eq(deeds.SixNil, before + 1)
			T.eq((arena:run(function()
				return awakenings.press(a)
			end)), true)
			T.eq(a.Score, 0)
			T.eq(a.Slots[1], "BestAndBest")
			arena:frames(200)
		end)

		T.it("hits harder the more of them there are", function()
			local a, b = pair(5)
			deal(a, b, { Damage = 10, Stun = 5 })
			T.near(lost(b), 10, 0.05)
			local c = arena:fighter("Gotham", 8, 0)
			deal(a, c, { Damage = 10, Stun = 5 })
			T.near(lost(c), 10.7, 0.05, "six per cent for the second enemy, one for the stroke before")
			for i = 1, 5 do
				arena:fighter("Gotham", -8, i * 3)
			end
			deal(a, c, { Damage = 10, Stun = 5 })
			T.near(lost(c), 10.7 + 12, 0.05, "at most 18 %, and two strokes")
		end)

		T.it("keeps his piece through an awakening, with quick changes all the time", function()
			local a = pair(40)
			hold(a, "Rook")
			awake(a)
			T.eq(a.Slots[1], "BestAndBest")
			arena:cast(a, "SwapPiece")
			assert(arena:finish(a) <= 8, "quick without a hit")
			T.eq(a.Style, "Bishop")
			T.eq(a.Slots[1], "BestAndBest")
			arena:run(function()
				awakenings.stop(a)
			end)
			T.eq(a.Slots[2], "LongDiagonal", "the Bishop's skills again")
		end)

		T.it("up to three lunges, each with a press of its own", function()
			for presses = 0, 2 do
				local a, b = pair(8)
				awake(a)
				arena:cast(a, "BestAndBest", b)
				for _ = 1, 260 do
					local cast = a.Cast
					if not cast then
						break
					end
					local again = cast.Move.Again
					local count = if cast.MoveId == "BestAndBest" then 0 else 1
					if again and count < presses and cast:Frame() == again.From + 4 then
						arena:run(function()
							a.Aim.Look = (b.Root.Position - a.Root.Position) * Vector3.new(1, 0, 1)
							arena.moves.press(a, "Skill1")
						end)
					end
					arena:frames(1)
				end
				T.near(lost(b), 6 * (presses + 1), 0.8, `{presses} presses`)
			end
		end)

		T.it("the windmill gives seven checks and the last one throws", function()
			local a, b = pair(6)
			awake(a)
			arena:cast(a, "Windmill", b)
			arena:finish(a, 260)
			T.near(lost(b), 7 * 2.4 + 4, 1)
		end)

		T.it("the last blow of the windmill changes their buttons for a moment", function()
			local a, b = pair(6)
			awake(a)
			arena:cast(a, "Windmill", b)
			arena:finish(a, 260)
			local order = statuses.order(b)
			assert(order, "shuffled")
			local slots = b.Character.Slots
			for button, skill in order do
				assert(button ~= skill, `button {button} has kept its skill`)
				T.eq(b.Slots[skill], slots[skill], "the skills themselves stay")
			end
			arena:frames(5 * 60)
			T.eq(statuses.order(b), nil, "and back")
		end)

		T.it("whoever doesn't want that keeps their order, and the four skills rest instead", function()
			local a, b = pair(6)
			local rules = arena:get("Fight.Rules")
			local before, player = rules.MayShuffle, b.Player
			rules.MayShuffle = function()
				return false
			end
			b.Player = {}
			arena:run(function()
				statuses.give(b, "Shuffled", nil, nil, a)
			end)
			b.Player, rules.MayShuffle = player, before
			T.eq(statuses.order(b), nil)
			T.eq(statuses.isResting(b), true)
			local can, why = arena:cast(b, b.Slots[1], a)
			T.eq(can, false)
			T.eq(why, "Shuffled")
			arena:frames(100)
			T.eq(statuses.isResting(b), false)
			T.eq((arena:cast(b, b.Slots[1], a)), true)
		end)

		T.it("no cameras: gone until he hits or the time is over", function()
			local a, b = pair(5)
			awake(a)
			arena:cast(a, "NoCameras")
			arena:finish(a, 60)
			T.eq(a.Model:GetAttribute("Hidden"), true)
			deal(a, b, { Damage = 5, Stun = 5 })
			T.eq(a.Model:GetAttribute("Hidden"), nil)
			T.near(lost(b), 11, 0.05, "five and six")
			arena:run(function()
				cooldowns.cooldown(a, "NoCameras", 0)
			end)
			arena:frames(40)
			arena:cast(a, "NoCameras")
			arena:frames(200)
			T.eq(a.Model:GetAttribute("Hidden"), nil, "two and a half seconds are over")
			deal(a, b, { Damage = 5, Stun = 5 })
			T.near(lost(b), 16.05, 0.02, "and so is the bonus; one stroke is on the slate")
		end)

		T.it("the empty chair leaves them with one point at worst", function()
			local a, b = pair(25)
			awake(a)
			arena:run(function()
				hits.hurt(b, b.State.hp - 20, "Test")
			end)
			arena:cast(a, "EmptyChair", b)
			arena:frames(60)
			T.eq(b.Safe, false, "the gesture locks nobody")
			arena:frames(330)
			T.near(b.State.hp, 1, 0.01)
			T.eq(b.State.dead, false)
			T.eq(b.Safe, false)
			local apart = (a.Root.Position - b.Root.Position).Magnitude
			assert(apart > 4 and apart < 30, `{apart} studs apart afterwards`)
			T.eq((arena:run(function()
				return awakenings.press(a)
			end)), false, "once per awakening")
		end)

		T.it("a hit while he leaves breaks the chair off, and nothing stays behind", function()
			local a, b = pair(20)
			awake(a)
			arena:cast(a, "EmptyChair", b)
			arena:frames(30)
			deal(b, a, { Damage = 3, Stun = 20 })
			arena:frames(5)
			T.eq(a.Cast, nil)
			T.eq(b.Safe, false)
			T.eq(a.Eval.domainsOpened, 0, "not used up")
			arena:frames(400)
			T.near(lost(b), 0, 0.01)
		end)

		T.it("domains can't see him for twelve seconds; walking in counts for the title", function()
			clear()
			local before = deeds.BackRoomTitle or 0
			local owner = arena:fighter("Gotham", 0, 0)
			local victim = arena:fighter("Magnus", 0, -12, owner.Root.Position)
			local a = arena:fighter("Fischer", 0, 60)
			arena:frames(5)
			awake(owner)
			arena:cast(owner, "Domain", victim)
			local domains = arena:get("Fight.Domains")
			local domain
			for _ = 1, 900 do
				arena:frames(1)
				domain = domains.of(owner)
				if domain and owner.Safe == false and victim.Arena ~= "Town" and victim.Safe == false then
					break
				end
			end
			assert(domain, "no domain")
			local net = arena:get("Shared.Net")
			local tell, door = net.tell, nil :: any
			net.tell = function(name, to, message)
				if message.Cue == "DoorInTheWall" then
					door = message.Data.At
				end
				return tell(name, to, message)
			end
			arena:run(function()
				domains.enter(domain, a)
			end)
			arena:frames(320)
			net.tell = tell
			T.truthy(door and (door.Position - Vector3.new(0, 0, 60)).Magnitude < 1, "a door where he went in")
			T.eq(domains.of(a), domain)
			T.truthy(a.Memory.Visit.Shown, "plain floor under his feet once the scene is over")
			T.eq(deeds.BackRoomTitle, before + 1)
			T.eq(domain:Affects(a), 0)
			T.eq(domain:Affects(victim), 1)
			arena:frames(12 * 60)
			if domains.of(a) == domain then
				T.eq(domain:Affects(a), 0.5)
			end
			arena:run(function()
				domain:Close("Test")
			end)
			arena:frames(90)
			T.eq(a.Arena, "Town")
			T.eq(a.Memory.Visit, nil)
		end)

		T.it("two of him share nothing", function()
			clear()
			local a, b = arena:fighter("Fischer", 0, 0), arena:fighter("Fischer", 0, -5)
			arena:frames(5)
			arena:cast(a, "SwapPiece")
			arena:finish(a)
			T.eq(b.Style, "Bishop")
			deal(a, b, { Damage = 5, Down = 20 })
			T.eq(a.Score, 1)
			T.eq(b.Score, 0)
		end)

		T.it("leaving, falling and stuns in the middle of anything leave nothing behind", function()
			for _, id in { "SwapPiece", "TheQueen", "BackRoom", "BackRank", "NoCameras", "Windmill", "EmptyChair" } do
				for _, ending in { "Hit", "Knockout", "Leave" } do
					local a, b = pair(9)
					if id == "BackRank" then
						hold(a, "Rook")
					elseif id == "NoCameras" or id == "Windmill" or id == "EmptyChair" then
						awake(a)
					end
					arena:cast(a, id, b)
					arena:frames(if ending == "Hit" then 8 else 26)
					if ending == "Leave" then
						arena:run(function()
							arena.fighters.remove(a)
						end)
					else
						deal(b, a, { Damage = if ending == "Hit" then 1 else 500, Stun = 30, Blockable = false })
					end
					arena:frames(200)
					if ending ~= "Leave" then
						T.eq(a.Memory.Gone, nil, `{id} {ending}`)
						T.eq(a.Memory.Queen, nil, `{id} {ending}`)
					end
					T.eq(b.Safe, false, `{id} {ending}`)
				end
			end
		end)

		T.it("nothing went wrong on the way", function()
			T.eq(table.concat(arena:errors(), "\n"), "")
		end)
	end)
end
