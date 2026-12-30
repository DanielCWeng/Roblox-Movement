--!strict
-- What several of his shots use: the headphones on their way to his neck, the big clock with its time, arrows that stay.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Digits = require("../../../Model/Digits")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")

type Body = ClientTypes.Body
type Maid = ClientTypes.Maid

local ON_EARS = CFrame.new(0, 0.06, 0.05)
local AWAY_FROM = CFrame.new(0, 0.1, -0.5) * Build.turn(-34, 0, 0) -- in front of the chin, on the way
local ON_NECK = CFrame.new(0, -0.92, 0.02) * Build.turn(-100, 0, 0)

local Props = {}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Comes in fast and goes a little too far.
function Props.over(t: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + 2.7 * t * t * t + 1.7 * t * t
end

-- The colours of his shots on the map: daylight held down to a cold evening, so that mint can glow.
Props.Dusk = {
	Brightness = -0.05,
	Contrast = 0.12,
	Saturation = -0.12,
	TintColor = Color3.fromRGB(206, 226, 236),
}

-- Speeds up all the way, for what is thrown or falls.
function Props.falls(t: number): number
	return math.clamp(t, 0, 1) ^ 2.4
end

-- The can of TEMPO in one of his hands instead of on his chest.
function Props.can(body: Body, side: string, maid: Maid)
	Costume.show(body.Costume.Can, false)
	local hand = body.Model:FindFirstChild(`{side}Hand`) :: BasePart?
	if hand then
		local can = Pieces.prop("Can", 0.62, { Color = Look.Amber, Trim = Look.Paper })
		Build.attach(can, hand, CFrame.new(0, -0.42, -0.3) * Build.turn(-90, 0, 0))
		maid:Add(can)
	end
end

-- A double brings the ribbons of the awakened body along; where doubles jump from mark to mark they would draw long lines.
function Props.plain(body: Body)
	for _, item in body.Model:GetDescendants() do
		if item:IsA("Trail") then
			item.Enabled = false
		end
	end
end

-- Nobody in this shot draws lines behind them.
function Props.plainAll(stage: ClientTypes.Stage)
	if stage.Close then
		for _, body in stage.Cast :: { [number]: Body } do
			Props.plain(body)
		end
	end
end

-- His eyes are shut, or not yet clocks.
function Props.plainEyes(body: Body)
	Costume.show(body.Costume.EyeHandL, false)
	Costume.show(body.Costume.EyeHandR, false)
end

-- share: 0 on his ears, 1 round his neck. For a double of him; the pair he wears on his head does all of it.
function Props.phones(body: Body, share: number)
	local pair = body.Costume.PhonesHead
	local root = pair and pair:FindFirstChild("Root") :: BasePart?
	if root then
		Costume.show(pair, true)
		Costume.show(body.Costume.PhonesNeck, false)
		local first = ON_EARS:Lerp(AWAY_FROM, Props.smooth(share * 2))
		Build.move(root, first:Lerp(ON_NECK, Props.smooth(share * 2 - 1)))
	end
end

export type Timer = { Show: (at: CFrame?, minutes: number, seconds: number) -> (), Tint: (Color3) -> () }

-- Time in glowing bars, minutes and seconds with two dots between them; places: 4 for 1:00, 5 for 30:00. It is read from the side `at` looks to.
function Props.timer(places: number, height: number, folder: Instance, maid: Maid, plate: Color3?): Timer
	local digits = Digits.new(places, height, Look.Paper, folder, Color3.fromRGB(22, 38, 46), plate)
	maid:Add(digits.Model)
	-- The place before the last two is left empty for them.
	local across = (places - 2 - (places + 1) / 2) * -0.68 * height
	local dots: { BasePart } = {}
	for i = 1, 2 do
		local dot = Build.part("Block", Vector3.one * height * 0.12, Pool.Away, Look.Paper, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		dot.Parent = digits.Model
		dots[i] = dot
	end
	return {
		Show = function(at, minutes, seconds)
			digits:Show(string.format("%d %02d", minutes, seconds), at)
			for i, dot in dots do
				dot.CFrame = if at then at * CFrame.new(across, height * (i - 1.5) * 0.4, -0.1 * height) else Pool.Away
			end
		end,
		Tint = function(color)
			digits:Tint(color)
			for _, dot in dots do
				dot.Color = color
			end
		end,
	}
end

-- A tournament clock: black, two pale faces, two steel buttons. size: how wide.
function Props.clock(size: number, folder: Instance, maid: Maid): Model
	local clock =
		Pieces.prop("Clock", size, { Color = Color3.fromRGB(52, 76, 88), Trim = Color3.fromRGB(150, 176, 182) })
	clock.Parent = folder
	maid:Add(clock)
	return clock
end

-- Everything in this model becomes one flat colour that needs no light.
function Props.flat(model: Model, color: Color3)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			part.Material, part.Color = Enum.Material.Neon, color
		end
	end
end

-- A block of light that is moved every frame.
function Props.bar(color: Color3, folder: Instance, maid: Maid): BasePart
	local part = Build.part("Block", Vector3.one * 0.05, Pool.Away, color, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	part.Parent = folder
	maid:Add(part)
	return part
end

return Props
