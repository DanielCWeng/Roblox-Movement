--!strict
--[[
	Touch: the fight buttons for two thumbs. Roblox's own stick stays bottom left; its jump button is hidden, ours is here.
	Where they are: Shared/TouchPlan. Moving them: the page MoveButtons.
]]

local Bodies = require("../Bodies")
local Carried = require("../World/Carried")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local Events = require("../Events")
local Input = require("../Control/Input")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Newcomer = require("./Shared/Newcomer")
local Now = require("./Shared/Now")
local Settings = require("../Modes/Settings")
local Shape = require("./Kit/Shape")
local ShiftLock = require("../Control/ShiftLock")
local SkillShuffle = require("./Shared/SkillShuffle")
local SkillTile = require("./Shared/SkillTile")
local TouchButton = require("./Shared/TouchButton")
local TouchPlan = require("./Shared/TouchPlan")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Vitals = require("../Vitals")
local Words = require("./Words")

local SKILLS: { [string]: number } = { Skill1 = 1, Skill2 = 2, Skill3 = 3, Skill4 = 4 }

local Touch = { Order = Look.Layers.Touch }

function Touch.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and now.HasBody
		and not now.Card
		and not now.InScene
		and now.Page == nil
		and Input.device() == "Touch"
end

function Touch.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): ((number) -> ())?
	if not shape.Touch then
		return nil
	end
	local tiles: { [string]: SkillTile.SkillTile } = {}
	local buttons: { [string]: TouchButton.TouchButton } = {}
	local made: ClientTypes.Maid? = nil

	local function place()
		if made then
			made:Clean()
		end
		local own = maid:Add(Trove.new() :: any) :: ClientTypes.Maid
		made = own
		local spots = TouchPlan.spots(
			shape.Width,
			shape.Height,
			shape.Factor,
			shape.Portrait,
			Settings.get("ButtonSize"),
			Settings.get("ButtonPlaces")
		)
		for _, name in TouchPlan.Order do
			local spot = spots[name]
			local size = math.floor(spot.Size)
			local button = TouchButton.new(name, size, own, function(down)
				Input.press(name, down)
			end)
			button.Button.Position = UDim2.fromOffset(spot.X, spot.Y)
			buttons[name] = button
			if SKILLS[name] or name == "Special" then
				tiles[name] = SkillTile.new({
					Name = "Skill",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Parent = button.Block,
				}, size, { Button = name })
			end
			button.Button.Parent = root
			own:Add(button.Button)
		end
	end
	place()
	maid:Connect(Settings.Changed, function(id)
		if id == "ButtonSize" or id == "ButtonPlaces" then
			place()
		end
	end)
	maid:Connect(Events.Refused, function(button: string)
		local own = buttons[button]
		if own then
			Motion.shake(own.Block, UDim2.new())
		end
	end)
	local shuffle = SkillShuffle.new(function(name)
		return tiles[name]
	end, function(name)
		local at = buttons[name].Button.Position
		return Vector2.new(at.X.Offset, at.Y.Offset)
	end)
	return function()
		local vitals = Vitals.read()
		local character = Characters.get(vitals.Character)
		for name, index in SKILLS do
			tiles[name]:show(character, vitals.Slots[index], false)
		end
		shuffle(vitals)
		tiles.Special:show(character, vitals.Special, false)
		for name, tile in tiles do
			tile:cue(ComboCoach.Lit == name)
		end
		for _, name in { "M1", "Block", "Awaken" } do
			buttons[name]:cue(ComboCoach.Lit == name)
		end
		for name, button in buttons do
			button:dim(ComboCoach.isQuiet(name))
			button.Button.ZIndex = if ComboCoach.Lit == name then 5 else 1
		end
		buttons.Awaken.Button.Visible = vitals.Awaken.Ready or vitals.Awaken.DomainReady
		buttons.Lock.Button.Visible = Newcomer.shows("Lock")
		buttons.Special.Button.Visible = Newcomer.shows("Special")
		buttons.Lock:light(ShiftLock.isOn())
		local own = Bodies.mine()
		buttons.M1:say(if own and Carried.isBy(own) then Words.ThrowIt else nil)
	end
end

return Touch
