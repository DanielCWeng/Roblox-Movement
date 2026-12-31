--[[
	Polgar on her cord all over the real town, blindly: from many places, in any direction, held for a while and let go, jumped
	off or dashed out of. Wherever she ends up has to be a place somebody can be: on the map, not under it, not in a wall.
	Fewer flights on a busy machine:  FLIGHTS=12 lune run tests/live/run polgar_town
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Place = require("../../src/shared/Config/Place")
local Walker = require("./Walker")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local FLIGHTS = tonumber(process.env.FLIGHTS) or 36
local EDGE = Place.Table.HalfSize + Place.Table.RimWidth + 1
local FEW = 0.25 -- of all tries at least: she looks anywhere, and in the middle of the Board and at the rim there is nothing
local INSIDE = Vector3.new(0.5, 1.5, 0.5)
local WAYS_OFF = { "", ", 0.75 Space", ", 0.7 Q+W" }

return function(T: any)
	local arena = Arena.new({
		map = true,
		players = { { name = "Ann", fps = 30 } },
		ping = 0.1,
		set = {
			"Place.Express.EverySeconds=100000",
			"Place.Subway.EverySeconds=100000",
		},
	})
	arena:frames(20)
	local ann = arena.stage:player("Ann")
	local cast = Cast.find(arena.stage)
	local walker = Walker.eye(arena.server)
	local own = arena.stage:module(ann, "Control.Own")
	local random = arena.server.globals.Random.new(Place.Seed)

	local function street(): (any, any)
		while true do
			local at = Vector3.new(random:NextInteger(-185, 185), 6, random:NextInteger(-185, 185))
			local hit = walker:floor(at.X, at.Y, at.Z)
			if hit and math.abs(hit.Position.Y) < 1 and walker:free(at.X, hit.Position.Y, at.Z) then
				return Vector3.new(at.X, hit.Position.Y, at.Z), math.rad(random:NextInteger(0, 359))
			end
		end
	end

	T.describe("the cord in town", function()
		T.it("carries her wherever there is a house, and never out of the map or into one", function()
			local swung, wrong, corrected = 0, {}, 0
			arena.stage:module(ann, "Shared.Net").listen("Body", function(message)
				corrected += if message.Kind == "Correct" then 1 else 0
			end)
			for i = 1, FLIGHTS do
				local at, turn = street()
				local fighter = cast:become(ann, "Polgar", CFrame.new(at) * CFrame.Angles(0, turn, 0))
				arena:frames(20)
				local look = (CFrame.Angles(0, turn, 0) * CFrame.Angles(math.rad(12), 0, 0)).LookVector
				ann:aim(at + look * 60)
				arena:frames(12)
				ann:script("0 Three:0.8" .. WAYS_OFF[i % #WAYS_OFF + 1])
				local flew = false
				for _ = 1, 26 do
					arena:frames(6)
					flew = flew or (own.Cast ~= nil and own.Cast.MoveId == "HookSwing")
					local spot = fighter.Root.Position
					if math.abs(spot.X) > EDGE or math.abs(spot.Z) > EDGE or spot.Y < Place.Subway.Line.Bed then
						table.insert(wrong, `flight {i} from {at}: at {spot}`)
						break
					end
				end
				swung += if flew then 1 else 0
				if i % 3 == 0 then
					print(`    {i} flights, {swung} of them on a cord, {#wrong} wrong {wrong[#wrong] or ""}`)
				end
				local rest = fighter.Root.Position
				-- She may lean on a wall, but the middle of her must be in the open.
				for _, part in walker.space:GetPartBoundsInBox(CFrame.new(rest), INSIDE, walker.boxes) do
					if not part:IsDescendantOf(fighter.Model) then
						table.insert(wrong, `flight {i} from {at}: in {part:GetFullName()} at {rest}`)
						break
					end
				end
			end
			print(`  {swung} of {FLIGHTS} tries found something to swing from; {corrected} corrections`)
			T.eq(table.concat(wrong, "\n"), "")
			T.truthy(swung >= FLIGHTS * FEW, `{swung} of {FLIGHTS}`)
			T.truthy(corrected <= 1, `{corrected} corrections`)
		end)
	end)
end
