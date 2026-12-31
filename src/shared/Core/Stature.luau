--!strict
--[[
	Stature: what a style does to the body itself, not only to its fists: somebody in a saddle is wider, turns in a curve, can't
	hold a block and looks from higher up. Styles[..].Stature in a character's data; without it everybody is as they are.
	Pure module: server and clients ask the same question.
]]

export type Stature = {
	Girth: number, -- the width and height that blows are judged by, 1 = everybody's
	TurnDegrees: number?, -- a second: how fast the way of a running body bends; nil: at once, as feet do
	NoBlock: boolean,
	EyeStuds: number, -- the camera looks from so much higher
}

local PLAIN: Stature = table.freeze({ Girth = 1, TurnDegrees = nil, NoBlock = false, EyeStuds = 0 }) :: any

local Stature = {}

function Stature.of(character: any, style: string?): Stature
	local styles = character.Styles
	local own = style and styles and styles[style]
	return (own and own.Stature) or PLAIN
end

-- What the hitbox of the body is multiplied by.
function Stature.girth(character: any, style: string?): number
	return (character.Scale or 1) * Stature.of(character, style).Girth
end

return table.freeze(Stature)
