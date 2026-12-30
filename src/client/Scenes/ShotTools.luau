--!strict
--[[
	ShotTools: what a stage can do beside poses and places: hold time, impact frames, shake, rim light, smears, colours.
	SceneStage makes one per shot and adds these functions to the stage. docs/v3/CUTSCENES.md, section 10.

	There are two times. The shot's clock always runs; what the shot shows follows its own time, which stands still in a
	Hold and creeps in a Slow. `inner` turns one into the other.
]]

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")

local Animator = require("../Anim/Animator")
local Canvas = require("./Canvas")
local ClientTypes = require("../ClientTypes")
local Figures = require("./Figures")
local Ink = require("../Fx/Ink")
local Light = require("./Light")
local Marks = require("./Marks")
local Pictures = require("./Pictures")
local Settings = require("../Modes/Settings")

type Stage = ClientTypes.Stage
type Drawing = ClientTypes.Drawing
type Hold = { At: number, Seconds: number, Rate: number, Pictures: { ClientTypes.Picture }? }
type Stroke = { At: number, Seconds: number, Drawing: Drawing, Point: ClientTypes.Spot? }
type Shake = { At: number, Way: Vector3, Seconds: number, Turn: number }

export type Tools = {
	Seconds: number, -- of the shot, without the holds
	inner: (raw: number) -> number,
	outer: (at: number) -> number,
	poseTime: (t: number) -> number,
	-- The camera of this moment; and then everything that hangs on it.
	view: (raw: number, lens: CFrame, fov: number) -> (CFrame, number),
	draw: (raw: number, lens: CFrame, fov: number) -> (),
}

local SHAKES = 21 -- radians a second
local WHIP_BLUR = 22
local IVORY = Color3.fromRGB(242, 232, 213)
-- An impact frame is flat ink: no bloom, no haze, no colours of the place.
local FLAT = { Bloom = false, Atmosphere = false, ColorCorrection = false }

local ShotTools = {}

local function calm(): boolean
	return Settings.get("Shake") <= 0 or GuiService.ReducedMotionEnabled
end

local function effect(class: string, stage: Stage, properties: { [string]: any }): any
	local made = Instance.new(class) :: any
	made.Name = "FxTint" -- by this name Scenes/Light leaves it alone
	for name, value in properties do
		made[name] = value
	end
	made.Parent = Lighting
	stage.Maid:Add(made)
	return made
end

-- Adds the functions to the stage. `seconds`: the length of the shot on the clock.
function ShotTools.equip(stage: Stage, seconds: number): Tools
	local holds: { Hold } = {}
	local strokes: { Stroke } = {}
	local shakes: { Shake } = {}
	local twos: { { From: number, To: number, Rate: number } } = {}
	local after: { (number, CFrame, number) -> () } = {}
	local sheet: Pictures.Sheet? = nil
	local flat = false
	local grades: { ColorCorrectionEffect } = {} -- off while an impact frame shows: its colours are its own
	local tools: Tools

	local function find(spot: ClientTypes.Spot?): Vector3?
		if typeof(spot) == "Vector3" then
			return stage.Origin * spot
		elseif spot then
			local body = stage.Cast[(spot :: any).Of]
			local part = body and body.Model:FindFirstChild((spot :: any).Part, true) :: BasePart?
			return part and part.Position
		end
		return nil
	end

	local function inner(raw: number): (number, Hold?, number)
		local t = raw
		for _, hold in holds do
			if t >= hold.At + hold.Seconds then
				t -= hold.Seconds * (1 - hold.Rate)
			elseif t >= hold.At then
				return hold.At + (t - hold.At) * hold.Rate, hold, t - hold.At
			end
		end
		return t, nil, 0
	end

	stage.Slow = function(_, at, long, rate)
		local hold: Hold = { At = at, Seconds = long, Rate = rate }
		table.insert(holds, hold)
		table.sort(holds, function(a, b)
			return if a.At == b.At then a.Rate < b.Rate else a.At < b.At -- first it stops, then it creeps
		end)
		tools.Seconds -= long * (1 - rate)
		stage.Seconds = tools.Seconds
	end
	stage.Hold = function(self, at, long)
		self:Slow(at, long, 0)
	end
	stage.Impact = function(self, at, pictures)
		self:Hold(at, Pictures.length(pictures))
		for _, hold in holds do
			if hold.At == at and not hold.Pictures then
				hold.Pictures = pictures
			end
		end
	end
	stage.Strike = function(self, index, pose, at, options)
		local body = stage.Cast[index]
		local anim = body and Animator.find(body.Character.Id, pose)
		if not anim then
			return
		end
		local o: ClientTypes.PoseOptions = table.clone(options or {})
		local speed = o.Speed or 1
		local contact = anim.Contact or anim.Length / 2
		o.At = math.max(0, at - contact / speed)
		o.From = math.max(0, contact - at * speed)
		self:Pose(index, pose, o)
	end
	stage.Twos = function(_, from, to, perSecond)
		table.insert(twos, { From = from, To = to, Rate = perSecond or 12 })
	end
	stage.After = function(_, draw)
		table.insert(after, draw)
	end
	stage.Once = function(self, at, act)
		local began: boolean? = nil
		self:Each(function(t)
			if began == nil and t > at + 0.15 then
				began = true -- came late: it is over
			elseif not began and t >= at then
				began = true
				act()
			end
		end)
	end

	stage.Shake = function(_, at, way, long, turn)
		table.insert(shakes, { At = at, Way = way, Seconds = long, Turn = turn or 0 })
	end
	stage.Draw = function(_, at, long, drawing, point)
		table.insert(strokes, { At = at, Seconds = long, Drawing = drawing, Point = point })
	end
	stage.Whip = function(self, at, long, turn)
		if not stage.Close or calm() then
			return
		end
		local blur = effect("BlurEffect", stage, { Size = 0 })
		self:After(function(t)
			local u = (t - at) / long
			blur.Size = if u > 0 and u < 1 then WHIP_BLUR * math.sin(u * math.pi) else 0
		end)
		self:Draw(
			at + long * 0.15,
			long * 0.7,
			Marks.streaks(IVORY, turn or 0, { Layer = Canvas.FRONT, Count = 26, Wide = 0.03 })
		)
	end

	local covered = false -- an impact frame shows: whatever hangs in the air near the figures would be right at its lens
	stage.Rim = function(_, index, color, options)
		local body = stage.Cast[index]
		if not body or not stage.Close then
			return
		end
		local o: any = options or {}
		local figure = Figures.new(body, stage.Folder, stage.Maid, false)
		table.insert(after, function(t, lens)
			if not covered and t >= (o.At or 0) and t <= (o.To or math.huge) then
				Figures.rim(figure, lens, o.Side or 1, o.Width or 0.07, color)
			else
				Figures.hide(figure)
			end
		end)
	end
	stage.Smear = function(_, index, partName, at, long, color, wide)
		local body = stage.Cast[index]
		local part = body and body.Model:FindFirstChild(partName, true) :: BasePart?
		if not part or not stage.Close then
			return
		end
		local spike: Ink.Shape? = nil
		local trail: { { At: number, Point: Vector3 } } = {}
		table.insert(after, function(t, lens)
			local shown = not covered and t >= at and t <= at + long
			if not shown then
				if spike then
					Ink.release(spike)
					spike = nil
				end
				if t < at then
					table.clear(trail)
					table.insert(trail, { At = t, Point = part.Position })
				end
				return
			end
			table.insert(trail, { At = t, Point = part.Position })
			while #trail > 2 and t - trail[1].At > 0.07 do
				table.remove(trail, 1)
			end
			local way = trail[1].Point - part.Position
			if way.Magnitude < 0.3 then
				return
			end
			local shape = spike or Ink.spike({ Color = color, Material = Enum.Material.Neon })
			spike = shape
			local size = (wide or 1) * (1 - 0.6 * (t - at) / long)
			shape.Place(Ink.facing(part.Position, way, lens.Position), way.Magnitude * 1.15, size)
		end)
		stage.Maid:Add(function()
			if spike then
				Ink.release(spike)
			end
		end)
	end
	stage.Grade = function(_, properties)
		if stage.Close then
			table.insert(grades, effect("ColorCorrectionEffect", stage, properties))
		end
	end
	stage.Focus = function(_, studs, radius, far, near)
		if stage.Close then
			effect("DepthOfFieldEffect", stage, {
				FocusDistance = studs,
				InFocusRadius = radius,
				FarIntensity = far or 0.6,
				NearIntensity = near or 0,
			})
		end
	end

	stage.Maid:Add(function()
		if flat then
			Light.pop("Impact")
		end
	end)

	local function picture(raw: number): ({ ClientTypes.Picture }?, number, number)
		local _, hold, passed = inner(raw)
		if hold and hold.Pictures and stage.Close then
			local index, u = Pictures.at(hold.Pictures, passed)
			return hold.Pictures, index, u
		end
		return nil, 0, 0
	end

	tools = {
		Seconds = seconds,
		inner = function(raw)
			return (inner(raw))
		end,
		outer = function(at)
			local raw = at
			for _, hold in holds do
				local within = hold.Seconds * hold.Rate
				if at >= hold.At + within and at > hold.At then
					raw += hold.Seconds - within
				elseif at > hold.At then
					raw += (at - hold.At) / hold.Rate - (at - hold.At)
				end
			end
			return raw
		end,
		poseTime = function(t)
			for _, two in twos do
				if t >= two.From and t < two.To then
					return two.From + math.floor((t - two.From) * two.Rate) / two.Rate
				end
			end
			return t
		end,
		view = function(raw, lens, fov)
			local pictures, index, shown = picture(raw)
			if pictures and not Pictures.isCalm() then
				return Pictures.view(pictures[index], shown, stage.Cast, lens, fov)
			end
			local strength = if calm() then 0 else Settings.get("Shake")
			local t = inner(raw)
			for _, shake in shakes do
				local u = (t - shake.At) / shake.Seconds
				if u >= 0 and u < 1 and strength > 0 then
					-- The first picture is the full jolt, then it swings out.
					local swing = math.cos((t - shake.At) * SHAKES * 2) * (1 - u) ^ 2 * strength
					lens *= CFrame.new(shake.Way * swing) * CFrame.Angles(0, 0, math.rad(shake.Turn * swing))
				end
			end
			return lens, fov
		end,
		draw = function(raw, lens, fov)
			local t = inner(raw)
			covered = picture(raw) ~= nil
			for i = #after, 1, -1 do
				local ok, problem: any = pcall(after[i], t, lens, fov)
				if not ok then
					table.remove(after, i)
					warn(`[Scenes] {problem}`)
				end
			end
			if not stage.Close or (#holds == 0 and #strokes == 0) then
				return
			end
			local own: Pictures.Sheet = sheet or Pictures.sheet(stage.Cast, stage.Folder, stage.Maid, find)
			sheet = own
			local pictures, index, u = picture(raw)
			if (pictures ~= nil) ~= flat then
				flat = pictures ~= nil
				for _, grade in grades do
					grade.Enabled = not flat
				end
				if flat then
					Light.push("Impact", FLAT)
				else
					Light.pop("Impact")
				end
			end
			own:Begin(lens, fov)
			if pictures then
				own:Show(pictures, index, u, lens, fov)
			else
				for i, stroke in strokes do
					local passed = t - stroke.At
					if passed >= 0 and passed < stroke.Seconds then
						-- Drawn anew every other frame of a 24-frame film, like lines by hand.
						local seed = i * 100 + math.floor(passed * 12)
						own:Draw(stroke.Drawing, stroke.Point, seed, passed / stroke.Seconds, lens, fov)
					end
				end
			end
			own:Finish()
		end,
	}
	return tools
end

return ShotTools
