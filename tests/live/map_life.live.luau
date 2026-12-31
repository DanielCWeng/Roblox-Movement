--[[
	What the map does by itself and what one can do with it: breaking, throwing, the Express, the pendulum, the secrets, the
	duel boards. docs/v3/MAP.md, sections 3 to 7.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Instances = require("../../tools/viewer/lib/Instances")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local RETURN = 4
local AHEAD = Vector3.new(0, 0, -1)

return function(T: any)
	-- Everything that takes its time comes round sooner here.
	local arena = Arena.new({
		map = true,
		players = { "Ann", "Ben" },
		ping = 0.06,
		clientFps = 30,
		set = {
			`Place.Breakables.ReturnSeconds={RETURN}`,
			"Place.Express.EverySeconds=20",
			"Place.Riddles.BackSeconds=3",
		},
	})
	arena:frames(40)
	local stage, server = arena.stage, arena.server
	local cast = Cast.find(stage)
	local ann, ben = stage:player("Ann"), stage:player("Ben")
	local fighters = arena.fighters
	local breaks, clockwork = arena:get("World.Breaks"), arena:get("Core.Clockwork")
	local space = server:service("Workspace")
	local found = {}
	arena:run(function()
		arena:get("Server.Events").SecretFound:Connect(function(player, id)
			found[`{player.Name} {id}`] = true
		end)
	end)

	local function stand(player: any, x: number, z: number, y: number?, look: any?): any
		local at = Vector3.new(x, y or 0, z)
		local fighter = cast:become(player, "Gotham", CFrame.lookAt(at, at + (look or AHEAD)))
		arena:frames(30)
		player:aim(at + (look or AHEAD) * 60 + Vector3.new(0, 3, 0))
		arena:run(function()
			fighters.endProtection(fighter)
		end)
		arena:frames(4)
		return fighter
	end
	local function thing(id: string): any
		return assert(breaks.named(id), `there is no {id}`)
	end
	-- The prompt of this kind, used by this player.
	local function use(player: any, kind: string, where: any?)
		for _, item in (where or space):GetDescendants() do
			if item.ClassName == "ProximityPrompt" and item.Name == kind then
				Instances.fire(item, "Triggered", player.client.serverPlayer)
				return
			end
		end
		error(`there is no prompt {kind}`)
	end
	-- All that is taken from somebody in this time, whatever comes back by itself meanwhile.
	local function lost(fighter: any, frames: number): number
		local sum, before = 0, fighter.State.hp
		for _ = 1, frames do
			arena:frames(1)
			sum += math.max(0, before - fighter.State.hp)
			before = fighter.State.hp
		end
		return sum
	end
	-- Lets time pass until the clock of the map says so.
	local function untilRide(running: boolean)
		for _ = 1, 60 * 50 do
			local ride = clockwork.express(space:GetServerTimeNow())
			if (ride.Running == true) == running then
				return
			end
			arena:frames(1)
		end
		error("the Express never came")
	end
	local function seenBy(player: any, name: string): any
		return player.client:service("Workspace"):FindFirstChild(name, true)
	end

	T.describe("breaking", function()
		T.it("a skill breaks a table, everybody sees it go, and it comes back", function()
			local seat = thing("CafeTable2")
			local at = seat.Middle.Position
			stand(ann, at.X, at.Z + 6)
			T.truthy(seenBy(ben, "CafeTable2"), "it isn't there to begin with")
			arena:run(function()
				arena:get("World.Place").breakAt(at, 2, 1, nil)
			end)
			arena:frames(12)
			T.falsy(breaks.isWhole(seat))
			T.falsy(seenBy(ben, "CafeTable2"), "Ben still sees it")
			-- Somebody stands where it was: it waits.
			stand(ann, at.X, at.Z)
			arena:frames(60 * (RETURN + 1))
			T.falsy(breaks.isWhole(seat), "it came back into somebody")
			stand(ann, at.X, at.Z + 12)
			arena:frames(20)
			T.truthy(breaks.isWhole(seat), "it doesn't come back")
			T.truthy(seenBy(ben, "CafeTable2"), "Ben doesn't see it again")
		end)
		T.it("a punch is enough for small things", function()
			local seat = thing("CafeTable2")
			local at = seat.Middle.Position
			stand(ann, at.X, at.Z + 5.5)
			ann:script("0 M1")
			arena:frames(30)
			T.falsy(breaks.isWhole(seat))
		end)
		T.it("a dash goes through a table as if it weren't there", function()
			local seat = thing("HallTable3")
			local at = seat.Middle.Position
			local fighter = stand(ann, at.X, at.Z - 10, 0, -AHEAD)
			local from = fighter.Root.Position
			ann:script("0 Q+W")
			arena:frames(50)
			T.falsy(breaks.isWhole(seat))
			T.truthy((fighter.Root.Position - from).Magnitude > 18, "it caught the dash")
		end)
	end)

	T.describe("throwing", function()
		T.it("take a pawn, carry it, throw it with a punch", function()
			local spot = Place.Throwables.At[1]
			local a = stand(ann, spot[1] + 3, spot[2] + 2, 0, -AHEAD)
			local b = stand(ben, spot[1] + 3, spot[2] + 24) -- out on the Board
			local throwables = arena:get("World.Throwables")
			local one = arena:run(function()
				return throwables.near(a)
			end)
			T.truthy(one, "nothing to take")
			use(ann, "PickUp", one.Model)
			arena:frames(20)
			T.truthy(throwables.carriedBy(a), "the hands are empty")
			ann:aim(b.Root.Position)
			local health = b.State.hp
			ann:script("0.05 M1")
			arena:frames(60)
			T.falsy(throwables.carriedBy(a), "still carried")
			T.near(b.State.hp, health - Place.Throwables.Damage, 0.6)
		end)
		T.it("whoever is hit drops it", function()
			local spot = Place.Throwables.At[3]
			local a = stand(ann, spot[1] + 3, spot[2])
			local throwables = arena:get("World.Throwables")
			arena:run(function()
				throwables.take(a, throwables.near(a))
			end)
			arena:frames(10)
			T.truthy(throwables.carriedBy(a))
			local b = stand(ben, spot[1] + 3, spot[2] - 4, 0, Vector3.new(0, 0, 1))
			arena:cast(b, "M1_1", a)
			arena:frames(30)
			T.falsy(throwables.carriedBy(a))
		end)
	end)

	T.describe("the Express", function()
		T.it("throws whoever stands on its line off it, once", function()
			untilRide(true)
			untilRide(false)
			local track = clockwork.express(space:GetServerTimeNow()).X
			local fighter = stand(ann, track + 2, 0)
			untilRide(true)
			-- The throw may end at a wall, and that hurts as after any other throw.
			local taken = lost(fighter, 60 * 6)
			T.truthy(
				math.abs(taken - Place.Express.Damage) < 0.5
					or math.abs(taken - Place.Express.Damage - Place.WallHit.Damage) < 0.5,
				`it took {taken}`
			)
			T.truthy(math.abs(fighter.Root.Position.X - track) > 12, `still at {fighter.Root.Position}`)
		end)
	end)

	T.it("the pendulum pushes out of the arch", function()
		local tower = Place.Districts.ClockTower.At
		stand(ann, tower[1], tower[2] + 20)
		-- It may well be on its way already, so nobody waits for the landing here.
		local at = Vector3.new(tower[1], 0, tower[2] + 1)
		local fighter = cast:become(ann, "Gotham", CFrame.lookAt(at, at + AHEAD))
		T.near(lost(fighter, 60 * 5), Place.Pendulum.Damage, 0.5)
		T.truthy(fighter.Root.Position.Z > tower[2] + 6, `still at {fighter.Root.Position}`)
	end)

	T.describe("secrets", function()
		T.it("under the table, and out again", function()
			local fighter = stand(ann, Place.Park.Table[1] + 9, Place.Park.Table[2])
			use(ann, "Hatch")
			arena:frames(20)
			T.near(fighter.Root.Position.Y, Place.Drawer.At[2] + 3, 1)
			T.truthy(found["Ann UnderTheTable"])
			arena:frames(120)
			T.near(fighter.Root.Position.Y, Place.Drawer.At[2] + 3, 1, "fell out of it")
			use(ann, "Ladder")
			arena:frames(20)
			T.near(fighter.Root.Position.Y, 3, 1)
		end)
		T.it("the wrong rook", function()
			local rook = nil
			for _, item in server:service("CollectionService"):GetTagged("CornerRook") do
				rook = if item:GetAttribute("Crooked") then item else rook
			end
			local at = rook:GetPivot().Position
			local fighter = stand(ann, at.X, at.Z + 5.5)
			local leaning = rook:GetPivot()
			for _ = 1, 4 do
				arena:cast(fighter, "M1_1")
				arena:frames(50)
			end
			T.truthy(found["Ann WrongRook"])
			T.truthy(rook:GetPivot().UpVector.Y > leaning.UpVector.Y + 0.005, "it still leans")
		end)
		T.it("the light of the Cold Room", function()
			local cold = Place.Districts.ColdHall.At
			stand(ann, cold[1] + 14, cold[2])
			for _ = 1, 3 do
				arena:run(function()
					for i = 1, 4 do
						breaks.smash({ breaks.named(`ColdLamp{i}`) }, Vector3.new(cold[1], 3, cold[2]), 1, nil)
					end
				end)
				arena:frames(60 * RETURN + 30)
			end
			T.truthy(found["Ann ColdLight"])
		end)
		T.it("the weight carries up into the tower, and one gets down again", function()
			local tower, plan = Place.Districts.ClockTower.At, Place.TowerWeights
			untilRide(true)
			untilRide(false)
			while clockwork.weight(space:GetServerTimeNow()) > 0.001 do
				arena:frames(6)
			end
			local fighter = stand(ann, tower[1] + plan.At[1], tower[2] + plan.At[2], plan.Low)
			untilRide(true)
			arena:frames(60 * (plan.UpSeconds + 1))
			T.near(fighter.Root.Position.Y, plan.High + 3, 1.2)
			T.truthy(found["Ann TowerWeights"])
		end)
		T.it("the riddles in the corners: a piece moves, and later all is as it was", function()
			for _, id in { "MateInOne", "Stalemate", "Resigned" } do
				local at = Place.Riddles[id]
				stand(ann, at[1] + 9, at[2])
				local before = {}
				for _, item in server:service("CollectionService"):GetTagged("Riddle") do
					if item:GetAttribute("Riddle") == id then
						before[item] = item:GetPivot()
					end
				end
				use(ann, id)
				arena:frames(20)
				T.truthy(found[`Ann {id}`], id)
				for item, pivot in before do
					T.truthy((item:GetPivot().Position - pivot.Position).Magnitude > 0.5, `{id}: nothing moved`)
				end
				arena:frames(60 * 3 + 30)
				for item, pivot in before do
					T.near((item:GetPivot().Position - pivot.Position).Magnitude, 0, 0.01, id)
				end
			end
		end)
		T.it("a pawn's walk over the Board, but not a sprint", function()
			local size = Place.Board.SquareSize
			local function walk(seconds: number)
				for rank = 8, 1, -1 do
					stand(ann, size * 1.5, (rank - 4.5) * size)
					arena:frames(math.max(1, math.floor(seconds * 60 / 7) - 34))
				end
				arena:frames(40)
			end
			walk(4.2)
			T.falsy(found["Ann Promotion"], "too fast for a pawn")
			walk(12)
			T.truthy(found["Ann Promotion"])
		end)
		T.it("the last page", function()
			local book = Place.Districts.BookStacks.At
			stand(ann, book[1] + 20, book[2] - 34, 24)
			use(ann, "LastPage")
			arena:frames(60 * 5)
			T.truthy(found["Ann LastPage"])
			T.truthy(seenBy(ben, "Drawing"), "nobody draws")
			arena:frames(60 * 11)
			T.falsy(seenBy(ben, "Drawing"), "the page stays open")
		end)
	end)

	T.it("a player who is off the map is knocked out, wherever that is; the edge and the drawer are fine", function()
		local out = Place.Table.HalfSize + 14
		for _, at in { { out + 8, 5, 20 }, { 20, 5, -out }, { 30, -14, 150 }, { 74, 5, out + 8 } } do
			local fighter = stand(ann, 0, 0)
			arena:run(function()
				fighters.place(fighter, CFrame.new(at[1], at[2], at[3]))
			end)
			arena:frames(45)
			T.truthy(fighter.State.dead, `still alive at {at[1]}, {at[2]}, {at[3]}`)
		end
		local fighter = stand(ann, Place.Table.HalfSize + 4, 60, Place.Table.RimHeight)
		arena:frames(30)
		T.falsy(fighter.State.dead, "on the rim")
	end)

	T.it("a dummy that falls off the table is put back on it", function()
		local fighter = nil
		for _, one in fighters.all() do
			if not one.Player and one.Arena == "Town" and one.Character.Id == "Dummy" then
				fighter = one
			end
		end
		arena:run(function()
			fighters.place(fighter, CFrame.new(Place.Table.HalfSize + 24, -60, 20))
		end)
		arena:frames(45)
		T.truthy(math.abs(fighter.Root.Position.Y - 3) < 1.5, `at {fighter.Root.Position}`)
		T.truthy(math.abs(fighter.Root.Position.X) < Place.Table.HalfSize)
		T.falsy(fighter.State.dead)
	end)

	T.it("a duel board has room for two and stays small", function()
		local place = arena:get("World.Place")
		local a, b = arena:run(function()
			place.openDuelBoard(1, "Gotham", "Magnus")
			return place.duelStarts(1)
		end)
		local count = 0
		for _, item in space:GetDescendants() do
			if item:IsA("BasePart") and (item.Position - a.Position).Magnitude < 130 then
				count += 1
			end
		end
		print(`  a duel board: {count} parts`)
		T.truthy(count > 50 and count <= 350, `{count} parts`)
		T.near((a.Position - b.Position).Magnitude, Place.DuelBoards.StartApart, 0.01)
		T.truthy(a.LookVector:Dot((b.Position - a.Position).Unit) > 0.99)
		for _, start in { a, b } do
			local hit = space:Raycast(start.Position + Vector3.new(0, 5, 0), Vector3.new(0, -10, 0))
			T.near(hit.Position.Y, start.Position.Y, 0.3)
		end
		arena:run(function()
			place.closeDuelBoard(1)
		end)
	end)

	T.eq(table.concat(arena:errors(), "\n"), "")
end
