--!strict
--[[
	FrameBar: in a training bay, your last two moves as strips: wind-up, hits, recovery, one sixtieth of a second per step.
	Below, what the hit did and who may move first. What is shown is chosen on the board of the bay.
]]

local Bodies = require("../Bodies")
local Casts = require("../Moves/Casts")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local FrameSums = require("./Shared/FrameSums")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local MoveNames = require("./Shared/MoveNames")
local MovePhase = require("@game/ReplicatedStorage/Shared/Core/MovePhase")
local Now = require("./Shared/Now")
local Practice = require("./Shared/Practice")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

-- Playing keeps its number up to date: the server gives a move that began here one of its own (Casts.rename).
type Strip = { Playing: Casts.Playing, Name: string, Move: any, Damage: number, Stun: number, Gain: number? }

local WIDTH = 560
local ROW = 34
local HIGH = 2 * ROW + 36
local MOST_FRAMES = 90 -- a longer move is squeezed to fit
local COLORS = { Startup = "Sky", Active = "Flag", Recovery = "Walnut" }

local FrameBar = { Order = Look.Layers.Strips, Top = HIGH + 6 }

local strips: { Strip } = {} -- newest first
local version = 0

function FrameBar.Shows(now: Now.Now): boolean
	return now.InBay
		and now.Phase == "Playing"
		and not now.InScene
		and not now.InDuel
		and now.Page == nil
		and Practice.Trying == nil
		and (Practice.Frames or Practice.Numbers)
end

function FrameBar.start()
	Events.CastSeen:Connect(function(body, moveId, castId)
		local playing = Casts.get(castId)
		if Now.State.InBay and body == Bodies.mine() and playing then
			-- It was over here before the server had answered, and begins again: not another one.
			local newest = strips[1]
			if newest and newest.Playing.Id < 0 and castId > 0 and newest.Move == playing.Move then
				newest.Playing = playing
				return
			end
			table.insert(strips, 1, {
				Playing = playing,
				Name = MoveNames.name(body.Character, moveId),
				Move = playing.Move,
				Damage = 0,
				Stun = 0,
			})
			strips[3] = nil
			version += 1
		end
	end)
	Events.CastOver:Connect(function(_, castId)
		if strips[1] and strips[1].Playing.Id == castId then
			version += 1 -- only now is it certain that it has missed
		end
	end)
	Events.HitSeen:Connect(function(hit)
		local own = Bodies.mine()
		if not own or hit.Attacker ~= own.Id or not Now.State.InBay then
			return
		end
		for _, strip in strips do
			if strip.Playing.Id == hit.Cast then
				local playing = Casts.get(hit.Cast)
				strip.Damage += hit.Damage
				strip.Stun = hit.Stun or 0
				local frame = if playing then Casts.frame(playing) else strip.Move.Startup + 1
				strip.Gain = FrameSums.gain(MovePhase.length(strip.Move), frame, strip.Stun)
				version += 1
				break
			end
		end
	end)
end

function FrameBar.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local props, width = TopPlace.of(shape, WIDTH)
	props.Name = "Frames"
	props.Size = UDim2.fromOffset(width, HIGH)
	props.Parent = root
	local face = Sheet(props)
	local nameWidth = if width < 420 then 92 else 150
	local room = width - 6 - nameWidth - 20
	local content: Frame? = nil
	local drawn = -1

	local function draw()
		if content then
			content:Destroy()
		end
		local made = Make("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), Parent = face })
		content = made
		for i = 1, 2 do
			local strip = strips[i]
			local top = 6 + (i - 1) * ROW
			Write.fit(made, if strip then strip.Name else Words.LastTwo[i], 11, {
				TextSize = Look.Small,
				TextColor3 = if strip then "Ebony" else "Quiet",
				Position = UDim2.fromOffset(10, top),
				Size = UDim2.fromOffset(nameWidth - 6, 26),
			})
			local lane = Make("Frame", {
				Name = "Lane",
				Position = UDim2.fromOffset(nameWidth + 6, top),
				Size = UDim2.fromOffset(room, 26),
				BackgroundColor3 = "Rule",
				Parent = made,
			})
			if strip and Practice.Frames then
				local length = MovePhase.length(strip.Move)
				local one = room / math.max(length, MOST_FRAMES)
				for _, part in FrameSums.parts(strip.Move) do
					Make("TextLabel", {
						Name = part.Kind,
						Font = "Clock",
						TextSize = Look.Tiny,
						Text = if part.Length * one >= 20 then tostring(part.Length) else "",
						TextColor3 = if part.Kind == "Startup" then "Ebony" else "Ivory",
						Position = UDim2.fromOffset(part.From * one, 0),
						Size = UDim2.new(0, part.Length * one - 1, 1, 0),
						BackgroundColor3 = COLORS[part.Kind],
						Parent = lane,
					})
				end
			end
		end
		local newest = strips[1]
		local line
		if not newest then
			line = Words.FramesEmpty
		elseif not newest.Gain then
			line = if Casts.get(newest.Playing.Id) then "" else Words.FramesNoHit
		else
			local parts = {}
			if Practice.Numbers then
				table.insert(parts, Words.damage(math.floor(newest.Damage + 0.5)))
			end
			if Practice.Frames then
				table.insert(parts, Words.frameGain(newest.Gain))
			end
			line = table.concat(parts, "  ·  ")
		end
		Write.fit(made, line, 11, {
			Name = "Sum",
			TextSize = Look.Small,
			Position = UDim2.fromOffset(10, 6 + 2 * ROW),
			Size = UDim2.new(1, -20, 0, 22),
		})
	end

	return function()
		if drawn ~= version then
			drawn = version
			draw()
		end
	end
end

return FrameBar
