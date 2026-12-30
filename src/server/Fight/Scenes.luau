--!strict
--[[
	Scenes: the server's half of a cutscene: who is locked, full or short, the marks, the clean end. Owner: CORE_KIT.
	Timings come from Character.Scenes and Config.Fight.Scenes; the pictures are the client's business.
]]

local FightTypes = require("./FightTypes")

type Fighter = FightTypes.Fighter

export type Scene = {
	Name: string,
	Cast: { Fighter }, -- the first one stands at the origin
	Short: boolean,
	EndsAt: number,
	Mark: (Scene, name: string) -> (), -- yields until this moment; errors if the scene was stopped
	Stop: (Scene, reason: string) -> (),
}

local Scenes = {}

-- owner: a character id, or "Shared". Locks and protects everybody in cast. Returns nil if one of them can't be locked.
function Scenes.play(_owner: string, _name: string, _cast: { Fighter }, _place: CFrame): Scene?
	return nil
end

function Scenes.isLocked(_fighter: Fighter): boolean
	return false
end

return Scenes
