--!strict
--[[
	SkillShuffle: the skills on the buttons change places (status Shuffled): every sign slides from the button it was on to the
	one it is on now, and back when it is over. The keys stay where they are. Used by the HUD and by the touch buttons.
]]

local Shuffle = require("@game/ReplicatedStorage/Shared/Core/Shuffle")
local SkillTile = require("./SkillTile")
local Sounds = require("../../Sound/Sounds")
local Vitals = require("../../Vitals")

local STEP_SECONDS = 0.05 -- between one sign and the next: four small knocks, not one big one

local SkillShuffle = {}

-- placeOf: the middle of a button in pixels. Call what this returns in every frame, after the tiles have been shown.
function SkillShuffle.new(
	tileOf: (button: string) -> SkillTile.SkillTile?,
	placeOf: (button: string) -> Vector2
): (vitals: Vitals.Vitals) -> ()
	local known: { number }? = nil
	local shown = ""
	return function(vitals)
		local order = vitals.Order
		local name = if order then table.concat(order) else ""
		if name == shown then
			return
		end
		shown = name
		for button = 1, #vitals.Slots do
			local before = Shuffle.buttonOf(known, Shuffle.skillOn(order, button))
			local tile = tileOf(`Skill{button}`)
			if tile then
				tile:mark(order ~= nil)
				if before ~= button then
					local way = placeOf(`Skill{before}`) - placeOf(`Skill{button}`)
					tile:slideFrom(way, (button - 1) * STEP_SECONDS)
				end
			end
		end
		known = order
		if #vitals.Slots > 0 then
			Sounds.play(if order then "Shuffled" else "Sorted")
		end
	end
end

return SkillShuffle
