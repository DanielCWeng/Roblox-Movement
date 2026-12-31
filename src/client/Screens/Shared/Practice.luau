--!strict
--[[
	Practice: what this player wants to be shown in a training bay, and the combo they are trying. Only a matter of this
	screen: nobody else sees it and nothing of it is saved.
]]

local MovePlayer = require("../../Moves/MovePlayer")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")

export type Trying = { Character: any, Name: string, Route: Route.Route }

local Practice = {
	Frames = true,
	Hitboxes = false,
	Numbers = true,
	Trying = nil :: Trying?,
}

function Practice.set(what: string, on: boolean, inBay: boolean)
	(Practice :: any)[what] = on
	if what == "Hitboxes" then
		MovePlayer.showHitboxes(on and inBay)
	end
end

-- combo: one of shared/Combos
function Practice.try(character: any, combo: any)
	Practice.Trying = { Character = character, Name = combo.Name, Route = Route.new(character, combo.Steps) }
end

function Practice.stop()
	Practice.Trying = nil
end

return Practice
