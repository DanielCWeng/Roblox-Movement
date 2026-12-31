--!strict
--[[
	Ghosts: what a fast body leaves behind: copies of its pose and ribbons.
	A copy is the fifteen limbs and nothing else: with the clothes it would be a hundred parts, for every dodge and every hit. A body
	whose limbs don't show its shape (the Pigeon) marks the few parts of its costume that do with the attribute Outline.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Pool = require("./Pool")
local Quality = require("./Quality")
local Settings = require("../Modes/Settings")
local Timeline = require("./Timeline")

local IVORY = Build.rgb(Config.Art.Colors.Ivory)

local STRUCK = Config.Feel.HitFlash
local RIBBON = Config.Art.ClearView.Ribbon
local SIMPLE_UNDER = 0.5 -- detail: from here on without the small limbs
local SMALL = { "LowerTorso", "UpperArm", "Hand", "Foot" }
local LIMBS = { Head = true, UpperTorso = true, LowerTorso = true } :: { [string]: boolean }
for _, side in { "Left", "Right" } do
	for _, limb in { "UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot" } do
		LIMBS[side .. limb] = true
	end
end

local Ghosts = {}

local function isSmall(limb: BasePart): boolean
	for _, ending in SMALL do
		if string.sub(limb.Name, -#ending) == ending then
			return true
		end
	end
	return false
end

-- The pose of right now in one colour. grow: its size, as a share of the limbs.
local function copy(
	body: ClientTypes.Body,
	color: Color3,
	transparency: number,
	grow: number,
	isSkin: boolean?
): { BasePart }
	local parts: { BasePart } = {}
	local detail = Quality.at(body.Root.Position)
	if detail == 0 then
		return parts
	end
	for _, limb in body.Model:GetChildren() do
		local outline = limb:GetAttribute("Outline") == true
		if
			limb:IsA("BasePart")
			and (outline or LIMBS[limb.Name])
			and limb.Transparency < 1
			and limb.LocalTransparencyModifier < 1 -- first person: nothing right in front of the eye
			and not (detail < SIMPLE_UNDER and isSmall(limb))
		then
			-- A ball from the pool is always round: as wide as this one is on average.
			local size = if outline then Vector3.one * (limb.Size.Magnitude / math.sqrt(3)) else limb.Size
			table.insert(
				parts,
				Pool.take(if outline then "Ball" else "Block", size * grow, limb.CFrame, {
					Color = color,
					Material = Enum.Material.Neon,
					Transparency = transparency,
					Skin = isSkin,
				})
			)
		end
	end
	return parts
end

local function fade(parts: { BasePart }, from: number, seconds: number)
	Timeline.add(seconds, function(t)
		for _, part in parts do
			part.Transparency = from + (1 - from) * t
		end
	end, function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
end

-- What a fast body leaves behind, fading. No clothes: it should read as a shape.
function Ghosts.afterimage(body: ClientTypes.Body, color: Color3, seconds: number?)
	fade(copy(body, color, 0.45, 0.96), 0.45, seconds or 0.25)
end

-- A blow has landed: the body is white for a moment. The hitstop holds it still under the blocks.
function Ghosts.struck(body: ClientTypes.Body)
	local transparency = if Settings.get("Flashes") then STRUCK.Transparency else STRUCK.DimTransparency
	fade(copy(body, IVORY, transparency, STRUCK.Grow, true), transparency, STRUCK.Seconds)
end

local function ribbon(a: Attachment, b: Attachment, color: Color3, seconds: number): Trail
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Color = ColorSequence.new(color)
	trail.Lifetime = seconds
	trail.MinLength = 0.05
	trail.LightEmission = 0.35
	trail.LightInfluence = 0
	trail.FaceCamera = false
	trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1 - RIBBON),
		NumberSequenceKeypoint.new(0.6, 1 - 0.75 * RIBBON),
		NumberSequenceKeypoint.new(1, 1),
	})
	return trail
end

-- A ribbon between two points of a part (in its own coordinates), coloured with an ivory core. Ends with the maid.
function Ghosts.trail(
	part: BasePart,
	from: Vector3,
	to: Vector3,
	color: Color3,
	seconds: number,
	maid: ClientTypes.Maid
)
	if Quality.at(part.Position) == 0 then
		return
	end
	local function point(at: Vector3): Attachment
		local attachment = Instance.new("Attachment")
		attachment.Position = at
		attachment.Parent = part
		return attachment
	end
	local a, b = point(from), point(to)
	local coreA, coreB = point(from:Lerp(to, 0.38)), point(from:Lerp(to, 0.62))
	-- Side by side and not on top of each other: two ribbons in one plane would flicker.
	local trails = {
		ribbon(a, coreA, color, seconds),
		ribbon(coreA, coreB, IVORY, seconds * 0.8),
		ribbon(coreB, b, color, seconds),
	}
	for _, trail in trails do
		trail.Parent = part
	end
	maid:Add(function()
		for _, trail in trails do
			trail.Enabled = false
		end
		task.delay(seconds, function()
			for _, item in { trails[1], trails[2], trails[3], a, b, coreA, coreB } :: { Instance } do
				item:Destroy()
			end
		end)
	end)
end

return Ghosts
