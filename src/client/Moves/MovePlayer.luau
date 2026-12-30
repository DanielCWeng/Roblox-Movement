--!strict
--[[
	MovePlayer: moves on demand, for menus and training. Owner: CORE_KIT.
	What the server says is shown by MovesSystem, with Casts (moves), Blows (hits), Bearing (dash, block, falls, statuses),
	Flights (shots, minions), Knockouts and Cues, which runs the characters' effect functions.
]]

local Bodies = require("../Bodies")
local Casts = require("./Casts")
local ClientTypes = require("../ClientTypes")
local HitboxView = require("./HitboxView")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

local MovePlayer = {}

type Figure = { Body: ClientTypes.Body, Maid: ClientTypes.Maid }

local figures: { [Model]: Figure } = {}
local previewId = 0

local function figureOf(model: Model, character: string): ClientTypes.Body
	local figure = figures[model]
	if not figure then
		local maid = Trove.new() :: any
		figure = { Body = Bodies.figure(model, character, maid), Maid = maid }
		figures[model] = figure
		model.Destroying:Connect(function()
			figures[model] = nil
			maid:Clean()
		end)
	end
	return figure.Body
end

-- Plays a move on a mannequin (Costumes.mannequin), without a server. It may be called again at any time.
function MovePlayer.preview(model: Model, character: string, moveId: string)
	local body = figureOf(model, character)
	previewId += 1
	local id = -1e6 - previewId
	Casts.begin(body, id, moveId)
	local playing = Casts.get(id)
	if playing then
		task.delay(MovePhase.length(playing.Move) / 60, Casts.finish, id, "Done")
	end
end

-- Training: draws the shapes of all hits near the player while they are active.
function MovePlayer.showHitboxes(on: boolean)
	HitboxView.set(on)
end

return MovePlayer
