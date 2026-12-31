--!strict
--[[
	Arbiter: whoever hits somebody in the Playing Hall is asked for silence by a small paper sign on a spring. Every second
	time or so it has something else to say: Words.Arbiter, the first of them being the plain SHH.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local Regions = require("@game/ReplicatedStorage/Shared/Core/Regions")
local Signs = require("@game/ReplicatedStorage/Shared/MapKit/Signs")
local Sounds = require("../../Sound/Sounds")
local Words = require("../../Screens/Words")

local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local HALL = Config.Place.Districts.TournamentHall.At
local LASTS = 2.4 -- seconds
local PLAIN = 0.4 -- how often it only says SHH
local HIDDEN = -9 -- studs under the floor
local BESIDE = 6 -- studs from the blow
local AWAY = CFrame.new(0, 5000, 0)

return {
	At = Vector3.new(HALL[1], 6, HALL[2]),
	Range = 120,
	Make = function(folder: Instance): (number, number) -> ()
		local bench = Bench.new(folder, CFrame.identity, 1):model("Arbiter")
		for i = 0, 6 do
			bench:disc(
				1.1,
				0.16,
				CFrame.new((i % 2) * 0.16 - 0.08, i * 0.5, 0),
				"Ink++",
				{ Drawn = true, Shadow = false, Material = Enum.Material.Metal }
			)
		end
		bench:stand(2.4, 2.8, 0.24, 0, 3.4, 0, "Ink", DRAWN)
		bench:stand(0.9, 1.6, 0.28, 0, 4.4, 0, "Ivory", DRAWN)
		bench:stand(0.3, 1, 0.32, 0, 4.7, 0, "Flag", DRAWN)
		bench:rod(1.7, Vector3.new(0, 7, 0.14), Vector3.new(0, 7, -0.14), "Ivory-", DRAWN)
		bench:stand(1.3, 0.24, 0.32, 0, 7.1, 0, "Ebony", DRAWN) -- glasses
		local sheet = Signs.board(bench, 5.4, 2.5, CFrame.new(0, 9.6, 0))
		sheet.Name = "Sign"
		local words = Signs.write(sheet, Enum.NormalId.Front, Words.Arbiter[1], { Color = "Flag-", Lines = 2 })
		local model = bench.Folder :: Model
		model.WorldPivot = CFrame.identity
		model:PivotTo(AWAY)

		local random = Random.new()
		local other = 1 -- the last joke; they come in turn
		local at, began, up = CFrame.identity, -math.huge, false
		Events.HitSeen:Connect(function(hit)
			local where: Vector3 = hit.At
			local now = os.clock()
			if now - began > LASTS + 1 and where.Y < 20 and Regions.at(where.X, where.Z, -4) == "TournamentHall" then
				local eye = workspace.CurrentCamera.CFrame.Position
				local side = (where - eye):Cross(Vector3.yAxis)
				side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
				local place = where + side * BESIDE
				place = Vector3.new(place.X, 0, place.Z)
				at = CFrame.lookAt(place, Vector3.new(eye.X, 0, eye.Z))
				began, up = now, true
				local plain = random:NextNumber() < PLAIN
				other = if plain then other else other % (#Words.Arbiter - 1) + 1
				words.Text = Words.Arbiter[if plain then 1 else other + 1]
				Sounds.play("SoftThump", place, { Pitch = 1.6, Group = "World" })
			end
		end)
		return function()
			if not up then
				return
			end
			local t = os.clock() - began
			if t > LASTS then
				up = false
				model:PivotTo(AWAY)
				return
			end
			-- Up like a jack-in-the-box, trembling, then down.
			local rise = 1 - math.exp(-t * 14) * math.cos(t * 30)
			local down = math.clamp((t - LASTS + 0.3) / 0.3, 0, 1)
			local high = HIDDEN * (1 - rise) + HIDDEN * down
			model:PivotTo(at * CFrame.new(0, high, 0) * CFrame.Angles(0, 0, math.sin(t * 18) * 0.12 * math.exp(-t * 2)))
		end
	end,
}
