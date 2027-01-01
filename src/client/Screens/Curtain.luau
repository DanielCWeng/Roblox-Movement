--!strict
--[[
	Curtain: between town and a board of one's own (a duel, a lesson) a chessboard lies over the picture and opens again on
	the other side, so that nobody sees themselves being moved. Before a duel it closes first; a lesson begins at a press, so
	there it is shut at once.
]]

local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Squares = require("./Kit/Squares")

local CLOSE_SECONDS, SHUT_SECONDS, OPEN_SECONDS = 0.25, 0.45, 0.45
local WHOLE = CLOSE_SECONDS + SHUT_SECONDS + OPEN_SECONDS

local Curtain = { Order = Look.Layers.Curtain, Whole = true }

local began = -math.huge
local knownDuel: number? = nil

function Curtain.Shows(_now: Now.Now): boolean
	return os.clock() - began < WHOLE
end

-- Without closing first.
local function shut()
	began = os.clock() - CLOSE_SECONDS
end

function Curtain.start()
	local phase, learning = Now.State.Phase, nil :: string?
	Now.Changed:Connect(function()
		if Now.State.Phase ~= phase then
			phase = Now.State.Phase
			if phase == "Introduction" then
				shut() -- the figures take their places behind it
			end
		end
	end)
	ClientState.Changed:Connect(function(field)
		if field == "Tutorial" then
			local told = ClientState.State.Tutorial
			local character = if told then told.Character else nil
			if character ~= learning then
				learning = character
				shut()
			end
			return
		elseif field ~= "Duel" then
			return
		end
		local duel = ClientState.State.Duel
		local id = if duel and Now.inDuel(duel) then duel.Id else nil
		-- There at the first countdown, and back when the duel is over.
		if id ~= knownDuel and not (duel and duel.Stage == "Result") then
			knownDuel = id
			began = os.clock()
		end
	end)
end

function Curtain.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local squares = Squares(root, shape)
	squares(0)
	return function()
		local age = os.clock() - began
		local closed = math.min(age / CLOSE_SECONDS, (WHOLE - age) / OPEN_SECONDS, 1)
		squares(if Motion.isReduced() then (if closed > 0.5 then 1 else 0) else math.max(closed, 0))
	end
end

return Curtain
