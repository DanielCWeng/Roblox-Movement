--!strict
--[[
	MovePlayer: moves and emotes on demand, for menus, training and Modes.
	What the server says is shown by MovesSystem, with Casts (moves), Blows (hits), Bearing (dash, block, falls, statuses),
	Flights (shots, minions), Knockouts and Cues, which runs the characters' effect functions.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Casts = require("./Casts")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Costumes = require("../Model/Costumes")
local Cues = require("./Cues")
local HitboxView = require("./HitboxView")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Sounds = require("../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

local LAYER = "Action"

local MovePlayer = {}

type Figure = { Body: ClientTypes.Body, Maid: ClientTypes.Maid }

local figures: { [Model]: Figure } = {}
local previewId = 0

-- The body of a mannequin: for poses and emotes. The same one every time, gone with its model.
function MovePlayer.figure(model: Model, character: string): ClientTypes.Body
	local figure = figures[model]
	if not figure then
		local maid = Trove.new() :: any
		local body = Bodies.figure(model, character, maid)
		body.Costume = Costumes.piecesOf(model)
		figure = { Body = body, Maid = maid }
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
	local body = MovePlayer.figure(model, character)
	previewId += 1
	local id = -1e6 - previewId
	Casts.begin(body, id, moveId)
	local playing = Casts.get(id)
	if playing then
		task.delay(MovePhase.length(playing.Move) / 60, Casts.finish, id, "Done")
	end
end

--[[
	Plays an emote, on any body: its pose, sound and props. `emote` is for those that belong to nobody; without it the
	character's own Emotes are asked. Returns what ends it early, or nil if there is no such emote. One that doesn't loop
	ends by itself; whoever walks or fights should call the returned function at once.
]]
function MovePlayer.emote(body: ClientTypes.Body, id: string, emote: ClientTypes.Emote?): (() -> ())?
	local own: ClientTypes.Emotes? = Characters.part(body.Character.Id, "Emotes")
	local found = emote or (own and own[id])
	if not found then
		return nil
	end
	local maid: ClientTypes.Maid = Trove.new() :: any
	local isOver = false
	local function stop()
		if not isOver then
			isOver = true
			Animator.stop(body, LAYER, 0.2)
			maid:Clean()
		end
	end
	Animator.play(body, found.Pose, LAYER, { FadeSeconds = 0.18, Hold = found.Loop })
	if found.Sound then
		Sounds.play(found.Sound, body.Root, { Character = body.Character.Id })
	end
	if found.Effect then
		Cues.start({
			Body = body,
			Name = id,
			At = body.Root.CFrame,
			Mine = body == Bodies.mine(),
			Maid = maid,
		}, found.Effect)
	end
	if not found.Loop then
		local anim = Animator.find(body.Character.Id, found.Pose)
		task.delay(if anim then anim.Length else 0, stop)
	end
	return stop
end

-- Training: draws the shapes of all hits near the player while they are active.
function MovePlayer.showHitboxes(on: boolean)
	HitboxView.set(on)
end

return MovePlayer
