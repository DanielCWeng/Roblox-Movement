local Config = require("../../src/shared/Config")
local DashCurve = require("../../src/shared/Core/DashCurve")
local LaunchMath = require("../../src/shared/Core/LaunchMath")
local Punches = require("../../src/shared/Core/Punches")
local Roster = require("../Roster")

local Feel = Config.Feel
local GRAVITY = 196.2

return function(T)
	local function checkString(name: string, string)
		for i = 1, #string - 1 do
			local now, after = string[i], string[i + 1]
			local needed = now.Active + now.Recovery + after.Startup + Feel.M1.SpareFrames
			T.truthy(now.Stun >= needed, `{name}: punch {i} stuns {now.Stun}, needs {needed}`)
		end
	end

	T.describe("M1 strings", function()
		for id, character in Roster.All do
			T.it(`{id}'s string is a real combo with {Feel.M1.SpareFrames} frames to spare`, function()
				checkString(id, Roster.string(character))
			end)
		end
		T.it("Fischer's Rook string is too", function()
			checkString("Rook", Roster.string(Roster.All.Fischer, "Rook"))
			checkString("Bishop", Roster.string(Roster.All.Fischer, "Bishop"))
		end)
		T.it("a punch can be looked up like a skill, with and without a style", function()
			local fischer = Roster.All.Fischer
			local plain, rook = Punches.get(fischer, "M1_4"), Punches.get(fischer, "M1_4:Rook")
			T.eq(rook.Startup, plain.Startup + fischer.Styles.Rook.M1.StartupAdd)
			T.eq(rook.Hit.Down, Feel.M1.Finishers.Launcher.Down)
			T.eq(Punches.get(fischer, "M1_4:Queen"), nil)
			T.eq(Punches.get(Roster.All.Magnus, "TableSlam"), nil)
			T.eq(Punches.plain("M1_4:Rook"), "M1_4")
			T.truthy(Punches.get(Roster.All.Magnus, "M1_Downslam").Hit.BreaksGuard)
			T.truthy(Punches.get(Roster.All.Magnus, "DashStrike").Hit.Damage > 0)
		end)
		T.it("a full string does 13 to 18 damage", function()
			for id, character in Roster.All do
				local sum = 0
				for _, hit in Roster.string(character) do
					sum += hit.Damage
				end
				T.truthy(sum >= 13 and sum <= 18, `{id}: {sum}`)
			end
		end)
	end)

	T.describe("Dashes", function()
		for name, dash in
			{ Side = Feel.Dash.Side, Back = Feel.Dash.Back, Front = Feel.Dash.Front, Chase = Feel.Dash.Chase }
		do
			T.it(`{name} covers its distance at any frame rate`, function()
				local total = dash.Frames / Feel.FPS
				T.near(DashCurve.travelled(dash :: any, Feel.FPS, total), dash.Distance, 1e-6)
				local sum, step = 0, total / 2000
				for i = 0, 1999 do
					sum += DashCurve.speed(dash :: any, Feel.FPS, (i + 0.5) * step) * step
				end
				T.near(sum, dash.Distance, 0.01)
			end)
			T.it(`{name} starts fastest and never stops before its end`, function()
				local last = math.huge
				for i = 0, dash.Frames - 1 do
					local speed = DashCurve.speed(dash :: any, Feel.FPS, i / Feel.FPS)
					T.truthy(speed <= last and speed >= dash.ExitSpeed, `frame {i}: {speed}`)
					last = speed
				end
			end)
		end
		T.it("the stick picks the dash", function()
			local cone = Feel.Dash.FrontConeDegrees
			local kind = function(forward, right)
				return DashCurve.kind(forward, right, cone, Feel.Dash.NoDirection)
			end
			T.eq(kind(1, 0), "Front")
			T.eq(kind(0.7, 0.7), "Front")
			T.eq(kind(0, 1), "Side")
			T.eq(kind(0, -1), "Side")
			T.eq(kind(-1, 0), "Back")
			T.eq(kind(-0.7, 0.7), "Back")
			T.eq(kind(0, 0), "Front")
		end)
		T.it("a dodge outlasts the longest M1 swing", function()
			for _, dash in { Feel.Dash.Side, Feel.Dash.Back } do
				T.truthy(dash.IFrames.To - dash.IFrames.From >= 4)
				T.truthy(dash.IFrames.To < dash.Frames)
			end
		end)
	end)

	T.describe("Knockdowns", function()
		T.it("nobody can act before they have landed", function()
			local function check(where, hit)
				if hit.Launch and hit.Launch.Height > 0 then
					local air = LaunchMath.throw(hit.Launch.Distance, hit.Launch.Height, GRAVITY).Seconds * Feel.FPS
					T.truthy(hit.Down, `{where} launches without knocking down`)
					T.truthy(air + 6 <= hit.Down, `{where}: {math.round(air)} frames in the air, down for {hit.Down}`)
				end
			end
			for name, finisher in Feel.M1.Finishers do
				check(name, finisher)
			end
			for id, character in Roster.All do
				for moveId, move in character.Moves do
					for _, found in Roster.hits(move) do
						check(`{id}.{moveId}.{found.Where}`, found.Hit)
					end
				end
			end
		end)
		T.it("a throw lands where it says", function()
			local throw = LaunchMath.throw(14, 4, GRAVITY)
			T.near(throw.Along * throw.Seconds, 14)
			T.near(throw.Up ^ 2 / (2 * GRAVITY), 4)
		end)
		T.it("the clock pays for one escape, not two", function()
			T.truthy(Feel.Clock.StartSeconds >= Feel.Clock.EscapeCostSeconds)
			T.truthy(Feel.Clock.StartSeconds < 2 * Feel.Clock.EscapeCostSeconds)
		end)
	end)

	T.describe("Block and parry", function()
		T.it("one blocked string does not break a guard, one Downslam does", function()
			local sum = 0
			for _, hit in Feel.M1.Hits do
				sum += hit.Guard
			end
			T.truthy(sum < Feel.Block.GuardMeterMax)
			T.truthy(Feel.M1.Finishers.Downslam.BreaksGuard)
		end)
		T.it("a parry buys a full string", function()
			T.truthy(Feel.Parry.AttackerStunFrames >= Feel.M1.Hits[1].Startup + Feel.M1.SpareFrames)
		end)
	end)
end
