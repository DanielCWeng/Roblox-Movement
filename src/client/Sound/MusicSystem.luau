--!strict
--[[
	MusicSystem: the music of the town, fuller the more people fight nearby. Owner: CORE_KIT. docs/v3/ART.md, section 9.
	Everything with a higher priority covers it: MODES starts "Duel", "DuelEnd" and "Fanfare", INTERFACE "Select", each with
	Sounds.music(reason, name, priority); awakenings and the clash start their own.
]]

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Sounds = require("./Sounds")

local MUSIC = Config.Art.Music

local function near(): number
	local eye = workspace.CurrentCamera.CFrame.Position
	local count = 0
	for _, body in Bodies.all() do
		if (body.Root.Position - eye).Magnitude <= MUSIC.NearStuds then
			count += 1
		end
	end
	return count
end

return {
	Needs = { "BodiesSystem" },
	start = function()
		Sounds.music("Town", "Town")
		task.spawn(function()
			while true do
				local count = near()
				Sounds.intensity(if count >= MUSIC.Drum then 3 elseif count >= MUSIC.Hat then 2 else 1)
				task.wait(MUSIC.LookEverySeconds)
			end
		end)
	end,
}
