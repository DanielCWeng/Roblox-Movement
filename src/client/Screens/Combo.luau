--!strict
--[[
	Combo: how many hits in a row and what they did, right of the middle. Stamped anew with every hit, tilted like a stamp.
	A real one, the first of a character or any that has done a lot, gets the word itself, a push of the camera and three notes.
]]

local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local KnockoutStamp = require("./KnockoutStamp")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Numbers = require("./Kit/Numbers")
local Shape = require("./Kit/Shape")
local Sounds = require("../Sound/Sounds")
local Theme = require("./Kit/Theme")
local Vitals = require("../Vitals")
local Words = require("./Words")
local Write = require("./Kit/Write")

local FROM = 2 -- one hit is no combo
local BRASS_FROM = 8
local STAMP_SECONDS = 1.9
local FEEL = Config.Feel.ComboMoment
local BRASS = Build.rgb(Config.Art.Colors.Brass)
local RULES = Config.Game.Coach

local STRING = 0 -- what the four plain punches do
for _, hit in Config.Feel.M1.Hits do
	STRING += hit.Damage
end

local Combo = { Order = Look.Layers.Hud }

local learnt: number? = nil -- the first combo of this character has just landed, for the nth time

function Combo.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and not now.Card and not now.InScene and now.Page == nil
end

function Combo.start()
	ComboCoach.Landed:Connect(function(_, times)
		learnt = times
	end)
end

function Combo.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local frame = Make("Frame", {
		Name = "Combo",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = if shape.Portrait
			then UDim2.fromScale(0.82, 0.36)
			elseif shape.Compact then UDim2.fromScale(0.26, 0.42)
			else UDim2.fromScale(0.68, 0.3),
		Size = UDim2.fromOffset(250, 110),
		Rotation = -5,
		Visible = false,
		Parent = root,
	})
	local scale = Make("UIScale", { Parent = frame })
	local number = Write.over(frame, "", { Font = "Display", TextSize = Look.Huge + 6, Size = UDim2.new(1, 0, 0, 60) })
	local below = Write.over(frame, "", { TextSize = Look.Body, Position = UDim2.fromOffset(0, 60) })
	local third = Write.over(frame, "", { TextSize = Look.Small, Position = UDim2.fromOffset(0, 84) })
	local known, stampedUntil, stamped = 0, 0, false

	local function stamp()
		stamped, stampedUntil = true, os.clock() + STAMP_SECONDS
		number.Text, number.TextColor3 = Words.ComboStamp, Theme.color("Brass")
		third.Text = if learnt == RULES.Times then Words.ComboLearnt elseif learnt then Words.comboBeats(STRING) else ""
		learnt = nil
		frame.Visible = true
		Motion.pop(scale, 2.2, 0.14)
		Camera.kick(FEEL.Fov, FEEL.FovSeconds)
		Fx.flash(BRASS, FEEL.Flash, FEEL.FlashSeconds)
		Sounds.play("ComboDone")
	end

	return function()
		local combo, now = Vitals.read().Combo, os.clock()
		if learnt or (not stamped and combo.Damage >= RULES.StampDamage) then
			if KnockoutStamp.Until > now then
				learnt, stamped = nil, true -- that word is bigger
			else
				stamp()
			end
		end
		if combo.Hits == 0 then
			stamped = false
		end
		if now < stampedUntil then
			if combo.Damage > 0 then -- the last blows of the skill that ended it still count up
				below.Text = Words.comboDamage(Numbers.write(math.floor(combo.Damage + 0.5)))
			end
			known = -1
			return
		end
		local hits = combo.Hits
		if hits == known then
			return
		end
		third.Text = ""
		if hits >= FROM then
			number.Text = tostring(hits)
			number.TextColor3 = Theme.color(if hits >= BRASS_FROM then "Brass" else "Ivory")
			below.Text = `{Words.Hits}  {Numbers.write(math.floor(combo.Damage + 0.5))}`
			Motion.pop(scale, 1.5)
		end
		frame.Visible = hits >= FROM
		known = hits
	end
end

return Combo
