--!strict
-- All the Stars Aligned: his stage among the stars, what its cues look like, and the tent it is from outside. docs/v3/scenes/niemann.md

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Glitter = require("./Glitter")
local Lamps = require("@self/Lamps")
local Quality = require("../../Fx/Quality")
local Results = require("@self/Results")
local Ride = require("@self/Ride")
local RunService = game:GetService("RunService")
local Sets = require("@self/Sets")
local Show = require("@self/Show")
local Sounds = require("../../Sound/Sounds")
local Tent = require("@self/Tent")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local PARAMS = (Characters.get("Niemann").Domain :: any).Params
local SLOTS = Config.Place.DomainSlots
local OWN = { Character = "Niemann" }
local BELOW_THE_TOP = 0.94 -- how much of the hill the car climbs before the scene takes over
local LAST_SECONDS = 3 -- the clock is heard
local OPENS, STEP, BLINK = 0.55, 0.16, 0.5 -- seconds
local FALLS, LIES = 1.1, 0.6 -- seconds the tent takes to go, and the share of them after which it lies on the ground
local CLIMB, SLIP, HOME = 0.7, 0.5, 2.4 -- seconds the car takes: up, down a little, back to the foot of the hill

local function sound(name: string, folder: Folder, center: CFrame)
	local show = Show.of(folder)
	Sounds.play(name, if show then (center * CFrame.new(0, 12, 30)).Position else center.Position, OWN)
end

-- Where on the hill the car belongs, for so many show moves.
local function height(landed: number): number
	return Ride.Crest * BELOW_THE_TOP * math.min(1, landed / PARAMS.ShowMovesToWin)
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	Rules = function(_, folder)
		local show = Show.of(folder)
		if show then
			Show.light(show, 1)
			Show.cheer(show, 1, 4)
		end
	end,
	Round = function(center, folder, data)
		local show = Show.of(folder)
		if show then
			Show.release(show)
			Results.say(show.Results, `ROUND {data.Number}`)
			if data.Number > 1 then -- the first one is played under the rules
				Results.rank(show.Results, Results.rows(show.Results))
			end
			Show.cheer(show, 0.8, 3)
			if show.Ride.Along > 1 and not show.Ride.Roll then
				Ride.roll(show.Ride, 0, HOME)
			end
		end
		sound("RoundOpens", folder, center)
	end,
	Clock = function(center, folder, data)
		local show = Show.of(folder)
		if show then
			local words = show.Results.Head.Text:match("^ROUND %d+")
			if words then
				Results.say(show.Results, `{words}  -  {data.Seconds}`)
			end
		end
		if data.Seconds <= LAST_SECONDS and data.Seconds > 0 then
			sound("ClockTicks", folder, center)
		end
	end,
	Landed = function(center, folder, data)
		local show = Show.of(folder)
		if show then
			Ride.roll(show.Ride, height(data.Landed), CLIMB)
			Show.cheer(show, 1.2, 5)
		end
		sound("MoveLands", folder, center)
	end,
	-- It slips back a little and catches again.
	Stopped = function(center, folder, data)
		local show = Show.of(folder)
		if show then
			Ride.roll(show.Ride, height(data.Landed), SLIP, function(t)
				return t + 0.5 * math.sin(t * math.pi)
			end)
			Show.cheer(show, 0.4)
		end
		sound("MoveStops", folder, center)
	end,
	-- Decided, but nobody is told yet: the scene that follows makes them wait for it.
	Result = function(_, folder, data)
		local show = Show.of(folder)
		if show then
			Results.say(show.Results, `ROUND {data.Number}`)
			Show.cheer(show, 0.8, 4)
		end
	end,
	NoAudience = function(center, folder)
		local show = Show.of(folder)
		if show then
			Show.hold(show)
			Show.light(show, 0)
			Results.say(show.Results, "NO AUDIENCE")
		end
		sound("LightsOff", folder, center)
	end,
}

-- The middle of the room that belongs to a shell: both folders end in the number of their slot.
local function roomOf(folder: Folder): Vector3
	local slot = tonumber(folder.Name:match("%d+$")) or 1
	return Vector3.new(SLOTS.First[1] + SLOTS.Apart * (slot - 1), SLOTS.First[2], SLOTS.First[3])
end

local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	-- In a folder of its own: it falls open only when everything else of the domain has gone.
	local cloth = Instance.new("Folder")
	cloth.Name = "WildCardTent"
	cloth.Parent = folder.Parent
	local tent = Tent.new(cloth, radius, Quality.limits().Detail < 0.6)
	local room = roomOf(folder)
	local kept, isUp, leaving = 1, false, false
	local shown = "----"
	tent.Draw(at, 0, kept)
	local stopOpening = Timeline.add(OPENS, function(t)
		tent.Draw(at, t, kept)
	end, function()
		if not leaving then
			isUp = true
			tent.Draw(at, 1, kept)
			Fx.dust(at.Position, radius)
			Glitter.confetti(at * CFrame.new(0, radius * 1.4, 0) * CFrame.Angles(math.pi / 2, 0, 0), 30, 26, 1)
			Sounds.play("RoundOpens", at.Position, OWN)
		end
	end)
	local last = 0
	local link = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if isUp and now - last > STEP then
			last = now
			shown = Lamps.read(room) or shown -- when he has left the room, the sign keeps its last word
			Tent.tell(tent, shown, now % BLINK < BLINK * 0.6)
			Tent.run(tent, math.floor(now / STEP))
		end
	end)
	maid:Add(function()
		leaving = true
		link:Disconnect()
		stopOpening()
		local won = shown:find("W", 1, true) ~= nil
		if won or shown == "LLLL" then
			Tent.say(tent, "STILL LEADING")
		end
		Timeline.add(FALLS, function(t)
			tent.Draw(at, 1 - t / LIES, kept * math.min(1, (1 - t) / (1 - LIES)))
		end, function()
			cloth:Destroy()
		end)
		-- And a shower of paper: a big one if he has won.
		local up = at * CFrame.new(0, radius * 0.7, 0) * CFrame.Angles(math.pi / 2, 0, 0)
		Glitter.confetti(up, if won then 70 else 24, if won then 60 else 30, 0.9)
		Fx.dust(at.Position, radius)
	end)
	return function(share)
		kept = 0.25 + 0.75 * share
		tent.Draw(at, 1, kept)
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.7, 0), Vector3.yAxis), 6, 18, Glitter.Gold)
	end
end

return {
	Build = function(folder: Folder, center: CFrame, maid: Maid)
		Show.build(folder, center, maid)
	end,
	Lighting = {
		Ambient = Color3.fromRGB(162, 140, 194),
		OutdoorAmbient = Color3.fromRGB(158, 136, 196),
		Brightness = 2.1,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.2,
		EnvironmentSpecularScale = 0.2,
		Atmosphere = false,
		Bloom = { Intensity = 0.55, Size = 22, Threshold = 1.35 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.1 },
	},
	Cues = Cues,
	Shell = shell,
	Break = function(folder: Folder)
		local show = Show.of(folder)
		-- Not in the middle of his awakening: there it stands until everybody has gone.
		if show and not show.Held then
			Timeline.add(Config.Fight.Domain.CloseSeconds, function(t)
				Show.fall(show, t * Config.Fight.Domain.CloseSeconds)
			end)
		end
	end,
	Side = function(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
		local show = Show.build(folder, origin, maid, side)
		return function(seam)
			Show.cut(show, side, seam)
		end
	end,
	Sets = Sets,
}
