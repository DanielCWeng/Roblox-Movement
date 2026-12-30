-- Polgar's own pure rules: the cord she swings on, what a thrown one becomes, giants, the score sheet, the kings.
local HookChoice = require("../../src/shared/Core/HookChoice")
local KingRing = require("../../src/shared/Core/KingRing")
local Paths = require("../../src/shared/Core/Paths")
local Polgar = require("../../src/shared/Characters/Polgar")
local Rope = require("../../src/shared/Core/Rope")
local ScoreSheet = require("../../src/shared/Core/ScoreSheet")
local Slayer = require("../../src/shared/Core/Slayer")

local CORD = Polgar.Moves.Hook.Params.Rope
local FEET = 3 -- from the middle of the body to its feet

-- Swings from x 0 along x until past the anchor by so many degrees. Returns what happened on the way.
local function swing(anchorX, anchorY, speed, height, fps, past)
	local x, y, z, dt = 0, height, 0, 1 / fps
	local rope = Rope.catch(CORD, { x, y, z }, { speed, 0, 0 }, { anchorX, anchorY, 0 }, 1, 0, 0)
	local seen = { Seconds = 0, Lowest = y, Fastest = 0, X = 0, Y = 0, Longest = 0 }
	repeat
		local dx, dy, dz = Rope.step(rope, x, y, z, 1, 0, dt)
		if y + dy < FEET then -- there is a floor; shared/Cords sees to it in the game
			dy = FEET - y
			rope.VY = math.max(rope.VY, 0)
		end
		x, y, z = x + dx, y + dy, z + dz
		seen.Seconds += dt
		seen.Lowest = math.min(seen.Lowest, y)
		seen.Fastest = math.max(seen.Fastest, math.sqrt(dx * dx + dy * dy + dz * dz) / dt)
		if seen.Seconds > 0.6 then
			seen.Longest = math.max(seen.Longest, math.sqrt((x - anchorX) ^ 2 + (y - anchorY) ^ 2) - rope.Length)
		end
	until seen.Seconds > 2.5 or (x > anchorX and math.deg(math.atan2(x - anchorX, anchorY - y)) > past)
	seen.X, seen.Y, seen.Rope = x, y, rope
	return seen
end

return function(T)
	T.describe("Polgar: a swing", function()
		T.it("takes her from a run over the ground and up on the other side", function()
			local seen = swing(30, 28, 28, FEET, 60, 40)
			T.truthy(seen.Seconds < 1.2, `it takes {seen.Seconds} s`)
			T.truthy(seen.Fastest > 45, `only {seen.Fastest} studs per second`)
			T.truthy(seen.Y > FEET + 5, `ends at {seen.Y}`)
			local vx, vy = Rope.leave(seen.Rope, true)
			T.truthy(vx > 30 and vy > 40, `leaves with {vx}, {vy}`)
		end)
		T.it("also from a stand", function()
			local seen = swing(24, 30, 0, FEET, 60, 30)
			T.truthy(seen.Seconds < 1.4 and seen.Fastest > 35, `{seen.Seconds} s, {seen.Fastest} studs per second`)
		end)
		T.it("stays on the cord and keeps its limit of speed", function()
			for _, anchor in { { 12, 24 }, { 35, 50 }, { 10, 60 } } do
				local seen = swing(anchor[1], anchor[2], 60, 20, 60, 60)
				T.truthy(seen.Longest < 0.6, `{seen.Longest} studs longer than the cord`)
				T.truthy(seen.Fastest <= CORD.TopSpeed + CORD.ReelSpeed, `{seen.Fastest}`)
			end
		end)
		T.it("is the same at 30, 60 and 240 frames per second", function()
			local slow, middle, fast =
				swing(30, 28, 28, 8, 30, 40), swing(30, 28, 28, 8, 60, 40), swing(30, 28, 28, 8, 240, 40)
			for _, other in { slow, fast } do
				T.near(other.Seconds, middle.Seconds, 0.1)
				T.near(other.X, middle.X, 4)
			end
		end)
		T.it("only catches in reach and over her head", function()
			T.truthy(Rope.reaches(CORD, 20, 20, 0))
			T.falsy(Rope.reaches(CORD, 20, CORD.Least - 1, 0))
			T.falsy(Rope.reaches(CORD, CORD.Range, 20, 0))
		end)
		T.it("jumping off gives more height than letting go", function()
			local seen = swing(30, 28, 28, FEET, 60, 40)
			local _, let = Rope.leave(seen.Rope, false)
			local _, jumped = Rope.leave(seen.Rope, true)
			T.truthy(jumped > let)
		end)
	end)

	T.describe("Polgar: what a thrown cord becomes", function()
		local function choose(id, changes)
			local now = { Held = false, Swings = 0, CanSwing = true, HasTarget = true, HasWall = true }
			for key, value in changes do
				now[key] = value
			end
			return HookChoice.choose(Polgar.Moves[id], now)
		end
		T.it("held: a swing; tapped: to them, else to the wall, else nothing", function()
			T.eq(choose("Hook", { Held = true }), "HookSwing")
			T.eq(choose("Hook", {}), "HookZip")
			T.eq(choose("Hook", { HasTarget = false }), "HookPull")
			T.eq(choose("Hook", { HasTarget = false, HasWall = false }), nil)
		end)
		T.it("no third swing without touching the ground", function()
			T.eq(choose("Hook", { Held = true, Swings = 2 }), "HookZip")
			T.eq(choose("WholeStreet", { Held = true, Swings = 3 }), "HookSwing")
			T.eq(choose("WholeStreet", { Held = true, Swings = 4 }), nil)
		end)
	end)

	T.describe("Polgar: along a cord", function()
		T.it("ends short of them, wherever they are", function()
			local motion = Polgar.Moves.HookZip.Motion[1]
			for _, way in { { 30, 0 }, { 20, 15 }, { 5, 25 }, { 40, -10 } } do
				local path = Paths.zip(motion, way[1], way[2])
				local along, _, up = path.At(path.Frames)
				local left = math.sqrt((way[1] - along) ^ 2 + (way[2] - up) ^ 2)
				T.near(left, motion.Short, 0.2, `{way[1]}, {way[2]}`)
				T.truthy(path.Frames <= Polgar.Moves.HookZip.Active + 2, `{path.Frames} frames`)
			end
		end)
	end)

	T.describe("Polgar: Giant Slayer", function()
		local rules = Polgar.Passive.Params
		T.it("grows with what they are ahead, up to a limit, and never punishes", function()
			T.eq(Slayer.bonus(rules, 60, 60), 0)
			T.eq(Slayer.bonus(rules, 80, 40), 0)
			T.near(Slayer.bonus(rules, 60, 85), 0.1, 1e-6)
			T.near(Slayer.bonus(rules, 10, 100), rules.Most, 1e-6)
		end)
	end)

	T.describe("Polgar: the score sheet", function()
		local rules = Polgar.Awakening.Params
		T.it("counts a big one whole and a small one half, up to twelve and a half", function()
			T.eq(ScoreSheet.worth(rules, 3), 0.5)
			T.eq(ScoreSheet.worth(rules, rules.BigFrom), 1)
			T.eq(ScoreSheet.worth(rules, 0), 0)
			T.eq(ScoreSheet.add(rules, 12, 20), 12.5)
			T.truthy(ScoreSheet.isFull(rules, 12.5))
			T.falsy(ScoreSheet.isFull(rules, 12))
		end)
		T.it("is written the way tournaments write it", function()
			T.eq(ScoreSheet.text(0), "0")
			T.eq(ScoreSheet.text(0.5), "½")
			T.eq(ScoreSheet.text(12.5), "12½")
			T.eq(ScoreSheet.text(7), "7")
		end)
		T.it("only counts moves that exist as the last one", function()
			for _, id in rules.LastMoves do
				T.truthy(Polgar.Moves[id], id)
			end
		end)
	end)

	T.describe("Polgar: the Hall of Kings", function()
		local rules = Polgar.Domain.Params
		T.it("every king still stands on the floor when its turn comes", function()
			for i = 1, rules.Kings do
				local x, z = KingRing.place(rules, i)
				local away = math.sqrt(x * x + z * z)
				T.truthy(away + 4 < KingRing.floor(rules, i - 1), `king {i} at {away}`)
				T.truthy(away > 12, `king {i} stands on the marks`)
			end
		end)
		T.it("no two of them stand in each other", function()
			for i = 1, rules.Kings do
				for j = i + 1, rules.Kings do
					local ax, az = KingRing.place(rules, i)
					local bx, bz = KingRing.place(rules, j)
					T.truthy(math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2) > 12, `kings {i} and {j}`)
				end
			end
		end)
		T.it("the floor shrinks from one size to the other", function()
			T.eq(KingRing.floor(rules, 0), rules.FloorFrom)
			T.eq(KingRing.floor(rules, rules.Kings), rules.FloorTo)
		end)
		T.it("a crown is in reach of a cord from anywhere on the floor", function()
			local crown = rules.KingHeight * rules.CrownShare
			local x, z = KingRing.place(rules, rules.Kings)
			local away = math.sqrt(x * x + z * z) + KingRing.floor(rules, rules.Kings - 1)
			T.truthy(math.sqrt(away * away + crown * crown) <= CORD.Range + 1, "the last king is out of reach")
		end)
	end)
end
