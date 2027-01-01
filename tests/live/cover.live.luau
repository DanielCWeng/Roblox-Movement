--[[
	A clear view (docs/v3/FEEL.md, section 8b): whatever is drawn, whoever fights sees themselves and the opponent, and
	whoever stands beside them sees both. Every move of every character, through the eyes of three people.
	One character is a minute or two:  lune run tests/live/run cover "Gotham keeps"
]]

local roblox = require("@lune/roblox")

local Art = require("../../src/shared/Config/Art")
local Deeds = require("./Deeds")
local Feel = require("../../src/shared/Config/Feel")
local Onlookers = require("./Onlookers")
local Roster = require("../Roster")

local CFrame, Vector3 = roblox.CFrame, roblox.Vector3

local MOST_HIDDEN = 1 / 3
local LONGEST = 0.1 -- seconds
-- Crown Taker's cuts keep three quarters of their opacity on purpose (FEEL.md, section 8b), so they may cross a body a little longer.
local LONGEST_OF: { [string]: number } = { Polgar = 0.14 }
local FRAME = 1 / 30 -- the onlookers' frame rate: what lasts 0.1 s can be seen in one picture more
local FLASH, FLASH_SECONDS = 0.5, 0.2 -- the brightest a whole picture may get, and for how long it may be brighter than a tenth
local WHOM = {
	Ann = { Self = "themselves", Other = "Bob" },
	Bob = { Self = "themselves", Other = "Ann" },
	Cid = { Self = "Ann", Other = "Bob" },
}

return function(T: any)
	-- What a watched deed did that it may not do.
	local function faults(id: string, name: string, moments: any): { string }
		local found = {}
		for view, whom in WHOM do
			for of, who in whom do
				local sum = Onlookers.sum(moments[view], of, MOST_HIDDEN)
				if sum.Longest > (LONGEST_OF[id] or LONGEST) + FRAME * 1.1 then
					local share, longest = math.round(sum.Peak * 100), string.format("%.2f", sum.Longest)
					table.insert(found, `{name}: {view} doesn't see {who} for {longest} s, {share} % at {sum.At} s`)
				end
			end
			local flash = Onlookers.sum(moments[view], "Flash", 0.1)
			if flash.Peak > FLASH or flash.Longest > FLASH_SECONDS then
				table.insert(found, `{name}: the whole picture flashes for {view}, {flash.Peak} for {flash.Longest} s`)
			end
		end
		return found
	end

	-- A gold plate as large as a door between this player's camera and whoever they look at.
	local function plate(fight: any, view: string, whom: any): any
		local pool = fight:client("Fx.Pool", fight.seats[view])
		local eye = fight.seats[view].client:service("Workspace").CurrentCamera.CFrame.Position
		local body = fight:model(view, whom).HumanoidRootPart.Position
		local at = CFrame.lookAt(eye:Lerp(body, 0.7), body)
		return pool.take("Block", Vector3.new(5, 7, 0.3), at, { Color = roblox.Color3.new(1, 1, 0) }), pool
	end

	T.describe("something in the way", function()
		T.it("thins out and comes back, whoever has drawn it", function()
			local fight = Onlookers.new()
			fight:become("Gotham", "Magnus", 10)
			local part = plate(fight, "Ann", fight.foe)
			T.eq(part.LocalTransparencyModifier, 0)
			fight:wait(Art.ClearView.FreeSeconds + 0.12)
			T.truthy(part.LocalTransparencyModifier > 1 - MOST_HIDDEN, `still {1 - part.LocalTransparencyModifier}`)
			T.truthy(part.LocalTransparencyModifier < 1, "it can't be made out any more")
			part.CFrame += Vector3.new(0, 14, 0)
			fight:wait(1)
			T.eq(part.LocalTransparencyModifier, 0, "out of the way")
			T.eq(fight:problems(), "")
		end)

		T.it("beside the fighters or behind them it stays as it is", function()
			local fight = Onlookers.new()
			fight:become("Gotham", "Magnus", 10)
			local part = plate(fight, "Ann", fight.foe)
			for _, at in { Vector3.new(9, 3, -10), Vector3.new(0, 3, -18), Vector3.new(0, 12, -10) } do
				part.CFrame = CFrame.new(at)
				fight:wait(0.9)
				T.eq(part.LocalTransparencyModifier, 0, tostring(at))
			end
		end)
	end)

	T.describe("whose fight it is", function()
		T.it("other people's is drawn quieter, and one's own is not", function()
			local fight = Onlookers.new()
			fight:become("Gotham", "Magnus", 5)
			local quiet = 1 - Art.ClearView.OthersOpacity
			local loudest: { [string]: number } = {} -- the most opaque part of the effects that each of them saw
			for name, seat in fight.seats do
				local pool = fight:client("Fx.Pool", seat)
				local take = pool.take
				pool.take = function(...)
					local part = take(...)
					if fight.striking then
						loudest[name] = math.min(loudest[name] or 1, part.LocalTransparencyModifier)
					end
					return part
				end
			end
			fight.me:press("M1", 1.7) -- until it is known who fights whom
			fight:wait(1.9 + Feel.M1.StringEndLockFrames / Feel.FPS) -- after the fourth punch the fists rest
			fight:again(5)
			fight.striking = true
			fight.me:press("M1", 1.2)
			fight:wait(1.4)
			T.eq(loudest.Ann, 0)
			T.eq(loudest.Bob, 0)
			T.near(loudest.Cid, quiet, 0.01)
			-- A warning is meant for whoever sees it, also in somebody else's fight.
			loudest.Cid = nil
			fight:client("Fx.Whose", fight.seats.Cid).run(true, function()
				local at = CFrame.new(3, 0, 0)
				fight
					:client("Fx.Floor", fight.seats.Cid)
					.square(at, 6, 0.4, roblox.Color3.new(1, 0, 0), { Danger = true })
			end)
			T.eq(loudest.Cid, 0, "a warning")
		end)

		T.it("the opponent has a rim, once blows were traded, and never on Low", function()
			local fight = Onlookers.new()
			fight:become("Gotham", "Magnus", 5)
			local function rim(view: string): any
				local line = fight.seats[view].client:service("Workspace"):FindFirstChild("RivalRim")
				return line and line.Enabled and line.Adornee or nil
			end
			T.eq(rim("Ann"), nil, "before the first blow")
			fight.me:press("M1", 0.5)
			fight:wait(0.9)
			T.eq(rim("Ann"), fight:model("Ann", fight.foe))
			T.eq(rim("Bob"), fight:model("Bob", fight:fighter()))
			T.eq(rim("Cid"), nil, "it isn't Cid's fight")
			fight.views.Ann.Settings.set("Effects", "Low")
			fight:wait(0.6)
			T.eq(rim("Ann"), nil, "on Low")
		end)
	end)

	T.describe("every move", function()
		for _, id in Roster.Ids do
			T.it(`{id} keeps the view clear`, function()
				local fight = Onlookers.new({ ping = 0.05 })
				local found = {}
				for _, kind in { "normal", "awake", "scenes" } do
					for _, deed in Deeds.of(id, kind) do
						local moments = Deeds.watch(fight, id, kind, deed)
						for _, fault in
							faults(id, `{kind} {deed.Name} ({table.concat(fight.deed.Started, ", ")})`, moments)
						do
							table.insert(found, fault)
						end
					end
				end
				T.eq(table.concat(found, "\n       "), "")
				T.eq(fight:problems(), "")
			end)
		end

		T.it("what everybody does keeps it clear, also with four in one place", function()
			local fight = Onlookers.new({ ping = 0.05 })
			local found = {}
			for _, deed in Deeds.of("Gotham", "shared") do
				for _, fault in faults("Gotham", deed.Name, Deeds.watch(fight, "Gotham", "shared", deed)) do
					table.insert(found, fault)
				end
			end
			T.eq(table.concat(found, "\n       "), "")
			T.eq(fight:problems(), "")
		end)
	end)
end
