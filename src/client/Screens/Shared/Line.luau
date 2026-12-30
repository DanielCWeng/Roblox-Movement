--!strict
--[[
	Line: is the server still there? Quiet means: two wishes in a row got no answer, and nothing at all has come from it for
	a while. One of the two alone happens in every healthy game.
]]

local Net = require("@game/ReplicatedStorage/Shared/Net")

local CHANNELS = { "Fight", "Body", "Vitals", "Scene", "World", "Mode" }
local QUIET_SECONDS = 10
local UNANSWERED = 2
-- A remote keeps its first messages for whoever listens first; by now their owners have.
local LISTEN_AFTER_SECONDS = 10

local Line = {}

local heardAt = os.clock()
local unanswered = 0

function Line.start()
	task.delay(LISTEN_AFTER_SECONDS, function()
		for _, channel in CHANNELS do
			Net.listen(channel, function()
				heardAt = os.clock()
				unanswered = 0
			end)
		end
	end)
end

function Line.answered(was: boolean)
	unanswered = if was then 0 else unanswered + 1
end

function Line.isQuiet(): boolean
	return unanswered >= UNANSWERED and os.clock() - heardAt > QUIET_SECONDS
end

return Line
