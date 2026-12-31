--!strict
--[[
	ComboTry: a combo from the move list, step by step on the dummy: what comes next has a brass frame, what has landed is
	green, and where it broke is red. It stays until one stops it or walks out of the bay.
]]

local Answer = require("./Shared/Answer")
local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Now = require("./Shared/Now")
local MoveFacts = require("./Shared/MoveFacts")
local Practice = require("./Shared/Practice")
local Route = require("@game/ReplicatedStorage/Shared/Core/Route")
local RouteSteps = require("./Shared/RouteSteps")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sounds = require("../Sound/Sounds")
local Tile = require("./Kit/Tile")
local Theme = require("./Kit/Theme")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

local WIDTH = 620
local HEAD = 34
local HIGH = HEAD + RouteSteps.Size + 24
local STOP = 62

local ComboTry = { Order = Look.Layers.Strips, Top = HIGH + 6 }

local version = 0

function ComboTry.Shows(now: Now.Now): boolean
	return Practice.Trying ~= nil
		and now.InBay
		and now.Phase == "Playing"
		and not now.InScene
		and not now.InDuel
		and now.Page == nil
end

local function mine(id: number): Practice.Trying?
	local own = Bodies.mine()
	return if own and own.Id == id then Practice.Trying else nil
end

-- Does pressing it already count? A step that hits nobody can't land.
local function countsAtOnce(trying: Practice.Trying, moveId: string): boolean
	local move = trying.Character.Moves[moveId]
	return move ~= nil and MoveFacts.damage(move) == nil
end

function ComboTry.start()
	Events.HitSeen:Connect(function(hit)
		local trying = mine(hit.Attacker)
		if trying then
			local before = trying.Route.Done
			Route.blow(trying.Route, hit.MoveId or "", hit.Outcome == "Hit" or hit.Outcome == "GuardBreak", os.clock())
			if trying.Route.Finished and before ~= trying.Route.Done then
				Sounds.play("Ready")
			end
			version += 1
		end
	end)
	Events.CastSeen:Connect(function(body, moveId)
		local trying = mine(body.Id)
		if trying and countsAtOnce(trying, moveId) then
			Route.blow(trying.Route, moveId, true, os.clock())
			version += 1
		end
	end)
	Now.Changed:Connect(function()
		if not Now.State.InBay then
			Practice.stop()
		end
	end)
end

local function say(trying: Practice.Trying): (string, string)
	local route = trying.Route
	if route.Finished then
		return Words.ComboDone, "Felt"
	elseif route.Broke then
		return Words.brokeAt(route.Broke, #route.Steps), "Flag"
	end
	return `{route.Done}/{#route.Steps}`, "Quiet"
end

function ComboTry.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local props, width = TopPlace.of(shape, WIDTH)
	props.Name = "ComboTry"
	props.Size = UDim2.fromOffset(width, HIGH)
	props.Parent = root
	local face = Sheet(props)
	local room = width - 6 - STOP - 36
	local name = Write.fit(face, "", 12, {
		Name = "ComboName",
		Font = "Display",
		TextSize = Look.Body + 1,
		Position = UDim2.fromOffset(12, 3),
		Size = UDim2.fromOffset(room * 0.5, HEAD - 6),
	})
	local status = Write.fit(face, "", 11, {
		Name = "Status",
		TextSize = Look.Small,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(12 + room * 0.5, 3),
		Size = UDim2.fromOffset(room * 0.5, HEAD - 6),
	})
	local _, stopKey = Answer.keys()
	local stop = Tile.new({
		Parent = face,
		Text = Words.Stop,
		Name = "StopCombo",
		TextSize = Look.Small,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(STOP, Look.TileHeight),
		OnPress = Practice.stop,
	})
	stop.Button.Selectable = false
	KeyCap.new(stopKey, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = stop.Face })
	maid:Add(Answer.listen("ComboTry", root, nil, Practice.stop))
	local steps: Frame? = nil
	local drawn: string? = nil
	return function()
		local trying = Practice.Trying
		if not trying then
			return
		end
		Route.wait(trying.Route, os.clock())
		local id = `{trying.Name}/{version}/{trying.Route.Broke}/{trying.Route.Done}`
		if id == drawn then
			return
		end
		drawn = id
		if steps then
			steps:Destroy()
		end
		name.Text = trying.Name
		local text, ink = say(trying)
		status.Text = text
		status.TextColor3 = Theme.color(ink)
		steps =
			RouteSteps.draw(face, trying.Character, trying.Route.Steps, UDim2.fromOffset(12, HEAD), room, trying.Route)
	end
end

return ComboTry
