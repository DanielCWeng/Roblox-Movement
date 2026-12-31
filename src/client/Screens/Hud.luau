--!strict
--[[
	Hud: what a fighter needs to know about themselves, in one block at the bottom in the middle: health, skills, the bar,
	the clock, what is wrong with them. docs/v3/ART.md, section 7. On touch the skills are on the buttons (Screens/Touch).
]]

local Bodies = require("../Bodies")
local Box = require("./Kit/Box")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local ClockBox = require("./Shared/ClockBox")
local EvalBar = require("./Shared/EvalBar")
local Events = require("../Events")
local HealthBar = require("./Kit/HealthBar")
local KeyCap = require("./Kit/KeyCap")
local Lay = require("./Kit/Lay")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Newcomer = require("./Shared/Newcomer")
local Now = require("./Shared/Now")
local PassiveSigns = require("./Shared/PassiveSigns")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local SkillShuffle = require("./Shared/SkillShuffle")
local SkillTile = require("./Shared/SkillTile")
local Slate = require("./Shared/Slate")
local Slip = require("./Kit/Slip")
local Sounds = require("../Sound/Sounds")
local StatusSign = require("./Shared/StatusSign")
local Vitals = require("../Vitals")
local Words = require("./Words")
local Write = require("./Kit/Write")

-- Where things are, seen from the middle of the lower edge.
type Plan = {
	Health: { X: number, Y: number, Width: number, Height: number }, -- middle of its lower edge
	Eval: { X: number, Y: number, Width: number, Height: number, Lying: boolean }, -- lower left corner
	Slate: { X: number, Y: number }, -- middle of its lower edge
	Clock: { X: number, Y: number, Small: boolean }, -- lower right corner
	Signs: { X: number, Y: number, CoachX: number? }, -- lower left corner of the row of statuses; CoachX: right of the Coach
	Passive: { X: number, Y: number }, -- lower right corner
}

local TILE, SPECIAL, GAP = 74, 60, 10
local ROW = 4 * TILE + 3 * GAP
local NAMED = 18
local TOUCH_WIDE = 470 -- eval bar, health and clock without the skills
local DASH = 46
local LABELS_LIFT = 42 -- over the health bar
local LABELS_SECONDS = 5 -- in training, after a skill was used
local STATUSES = 4
local CAPTION = 38 -- over the bar, where it says what the key does
local FIELD = Vector2.new(9, 20) -- of a score sheet
local REFUSED_SECONDS = 0.9
local BUTTONS_REACH = 256 -- of the buttons at the foot of Shared/TouchPlan, with a little air
local BUTTONS = { "Skill1", "Skill2", "Skill3", "Skill4" }

local Hud = { Order = Look.Layers.Hud }

function Hud.Shows(now: Now.Now): boolean
	return now.Phase == "Playing" and now.HasBody and not now.Card and not now.InScene and now.PageKind ~= "Whole"
end

local function plan(shape: Shape.Shape): Plan
	if shape.Touch and shape.Portrait then
		local half = math.min(shape.Width / 2 - 14, 260)
		local floor = -248 -- above the buttons
		return {
			Health = { X = 0, Y = floor, Width = half * 2, Height = 26 },
			Eval = { X = -half, Y = floor - 34, Width = half * 2 - 118, Height = 26, Lying = true },
			Slate = { X = 0, Y = floor - 68 },
			Clock = { X = half, Y = floor - 34, Small = true },
			Signs = { X = -half, Y = floor - 68 },
			Passive = { X = half, Y = floor - 76 },
		}
	elseif shape.Touch then
		local width = if shape.Compact then 256 else 330
		-- In the middle, but on a narrow phone further left: the Block button starts BUTTONS_REACH from the right edge.
		local x = math.min(-8, shape.Width / 2 - BUTTONS_REACH - width / 2)
		return {
			Health = { X = x, Y = -14, Width = width, Height = 26 },
			Eval = { X = x - width / 2 - 42, Y = -14, Width = 36, Height = 104, Lying = false },
			Slate = { X = x - width / 2 - 42 + 18, Y = -150 },
			Clock = { X = x + width / 2, Y = -50, Small = true },
			Signs = { X = x - width / 2, Y = -52 },
			Passive = { X = x + width / 2, Y = -92 },
		}
	end
	local skills = TILE + NAMED + 16
	return {
		Health = { X = 0, Y = -skills - 14, Width = ROW, Height = 28 },
		Eval = { X = -ROW / 2 - 50, Y = -16, Width = 38, Height = skills + 26, Lying = false },
		Slate = { X = -ROW / 2 - 50 + 7, Y = -16 - skills - 26 - CAPTION }, -- clear of the signs
		Clock = { X = ROW / 2 + 20 + SPECIAL + 14 + 112, Y = -16, Small = false },
		Signs = { X = -ROW / 2, Y = -skills - 52, CoachX = 136 },
		Passive = { X = ROW / 2 + 20 + SPECIAL + 14 + 112, Y = -skills - 14 },
	}
end

local function skills(cluster: Frame): { [string]: SkillTile.SkillTile }
	local tiles: { [string]: SkillTile.SkillTile } = {}
	for i, button in BUTTONS do
		tiles[button] = SkillTile.new({
			Name = button,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0.5, -ROW / 2 + (i - 1) * (TILE + GAP), 1, -16),
			Parent = cluster,
		}, TILE, { Named = true, Button = button, Lift = LABELS_LIFT })
	end
	tiles.Special = SkillTile.new({
		Name = "Special",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, ROW / 2 + 20, 1, -16),
		Parent = cluster,
	}, SPECIAL, { Named = true, Button = "Special" })
	return tiles
end

-- The dash has its own small tile: how soon it is there again decides half of all exchanges.
local function dashTile(cluster: Frame): ((vitals: Vitals.Vitals) -> (), Frame)
	local face, whole = Box({
		Name = "Dash",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, ROW / 2 + 20 + SPECIAL + 14, 1, -74),
		Size = UDim2.fromOffset(DASH, DASH),
		Parent = cluster,
	}, { Face = "Maple" })
	local sign = Sign(Signs.button("Dash"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 24,
		Parent = face,
	})
	local pin = Sign(Signs.status("Pinned"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 36,
		Visible = false,
		Parent = face,
	}, { Main = "Flag" })
	local blind = Make("Frame", {
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = "Ebony",
		BackgroundTransparency = 0.4,
		ZIndex = 3,
		Parent = face,
	})
	KeyCap.of("Dash", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(4, 2),
		ZIndex = 4,
		Parent = face,
	})
	local longest = 0
	return function(vitals)
		local left = vitals.DashReadyIn
		longest = if left > 0 then math.max(longest, left) else 0
		blind.Size = UDim2.fromScale(1, if longest > 0 then left / longest else 0)
		local isPinned = false
		for _, status in vitals.Statuses do
			isPinned = isPinned or status.Id == "Pinned"
		end
		sign.Visible = not isPinned
		pin.Visible = isPinned
	end,
		whole
end

local function guardBar(cluster: Frame, at: Plan): (share: number) -> ()
	local face, whole = Box({
		Name = "Guard",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, at.Health.X, 1, at.Health.Y - at.Health.Height + 2),
		Size = UDim2.fromOffset(at.Health.Width, 9),
		Visible = false,
		Parent = cluster,
	}, { Face = "Shade", Line = 2, Shadow = 0 })
	local fill = Make("Frame", { Name = "Fill", BackgroundColor3 = "Sky", Parent = face })
	return function(share)
		whole.Visible = share > 0.01
		-- What is left of the guard, not what has been taken: a bar that runs out means trouble everywhere else too.
		fill.Size = UDim2.fromScale(1 - share, 1)
	end
end

local function statusRow(cluster: Frame, at: Plan): (list: { { Id: string, SecondsLeft: number } }) -> ()
	local row = Make("Frame", {
		Name = "Statuses",
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromOffset(200, 34),
		Parent = cluster,
	}, { Lay.row(6) })
	local signs: { [string]: StatusSign.StatusSign } = {}
	return function(list)
		local x = if at.Signs.CoachX and ComboCoach.teaches() then at.Signs.CoachX else at.Signs.X
		row.Position = UDim2.new(0.5, x, 1, at.Signs.Y)
		local seen: { [string]: boolean } = {}
		for i, status in list do
			if i > STATUSES then
				break
			end
			seen[status.Id] = true
			local sign = signs[status.Id] or StatusSign.new({ LayoutOrder = i, Parent = row }, status.Id, 34)
			signs[status.Id] = sign
			sign:show(status.SecondsLeft)
		end
		for id, sign in signs do
			if not seen[id] then
				sign.Whole:Destroy()
				signs[id] = nil
			end
		end
	end
end

-- One field for each round; a half fills the lower half of it.
local function scoreSheet(slip: Instance, rounds: number, score: number)
	local row = Make("Frame", {
		Name = "ScoreSheet",
		LayoutOrder = 8,
		Size = UDim2.fromOffset(rounds * (FIELD.X + 2), FIELD.Y),
		Parent = slip,
	})
	for i = 1, rounds do
		local field = Make("Frame", {
			Name = `Round{i}`,
			Position = UDim2.fromOffset((i - 1) * (FIELD.X + 2), 0),
			Size = UDim2.fromOffset(FIELD.X, FIELD.Y),
			BackgroundColor3 = "Rule",
			Parent = row,
		})
		local share = math.clamp(score - i + 1, 0, 1)
		if share > 0 then
			Make("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.fromScale(1, share),
				BackgroundColor3 = "Brass",
				Parent = field,
			})
		end
	end
end

local function passiveChip(cluster: Frame, at: Plan): (body: ClientTypes.Body, vitals: Vitals.Vitals) -> ()
	local chip: Frame? = nil
	local known = ""
	return function(body, vitals)
		local sign = PassiveSigns(body.Character.Id, body.Model, vitals.Passive)
		local key = if sign
			then `{body.Character.Id}/{sign.Drawing}/{sign.Count}/{sign.Text}/{sign.Sheet ~= nil}`
			else ""
		if key == known then
			return
		end
		known = key
		if chip then
			chip:Destroy()
			chip = nil
		end
		if sign then
			local slip = Slip({
				Name = "Passive",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(0.5, at.Passive.X, 1, at.Passive.Y),
				Parent = cluster,
			}, 30)
			for i = 1, sign.Count do
				Sign(sign.Drawing, { Size = 24, LayoutOrder = i, Parent = slip }, { Main = "Brass" })
			end
			if sign.Sheet then
				scoreSheet(slip, sign.Sheet.Rounds, sign.Sheet.Score)
			end
			if sign.Text then
				Write.line(slip, sign.Text, {
					TextSize = Look.Small,
					LayoutOrder = 9,
					Size = UDim2.fromOffset(0, 24),
					AutomaticSize = Enum.AutomaticSize.X,
				})
			end
			chip = slip
		end
	end
end

-- One line over the health bar that says why nothing happened, a short knock, and what belongs to the button shakes its head.
-- Hammering the punch in the middle of a punch is how one fights: that stays quiet.
local function refusals(cluster: Frame, at: Plan, maid: ClientTypes.Maid, shaken: { [string]: GuiObject? }): () -> ()
	local line = Write.over(cluster, "", {
		Name = "Refused",
		TextSize = Look.Body,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(320, 24),
		Visible = false,
	})
	local homes = {} :: { [GuiObject]: UDim2 }
	for _, object in shaken :: { [string]: GuiObject } do
		homes[object] = object.Position
	end
	local untilTime, last = 0, ""
	maid:Connect(Events.Refused, function(button: string, reason: string)
		local hammered = button == "M1" and (reason == "Busy" or reason == "Cooldown")
		if hammered or not Hud.Shows(Now.State) then
			return
		end
		local up = math.max(38 - at.Signs.Y, ComboCoach.reach() + 4) -- over the statuses, and over the Coach
		homes[line] = UDim2.new(0.5, at.Health.X, 1, -up)
		line.Position = homes[line]
		local object = shaken[button] or line
		Motion.shake(object, homes[object])
		local now = os.clock()
		if now >= untilTime or last ~= button .. reason then
			Sounds.play("Refused")
		end
		last, untilTime = button .. reason, now + REFUSED_SECONDS
		line.Text = Words.Refused[reason] or Words.Refused.NotNow
	end)
	return function()
		line.Visible = os.clock() < untilTime
	end
end

function Hud.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local at = plan(shape)
	local cluster = Make("Frame", { Name = "Cluster", Size = UDim2.fromScale(1, 1), Parent = root })
	local scale = Make("UIScale", { Parent = cluster })

	local health = HealthBar.new({
		Name = "Health",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, at.Health.X, 1, at.Health.Y),
		Size = UDim2.fromOffset(at.Health.Width, at.Health.Height),
		Parent = cluster,
	}, { Number = Look.Body })
	local eval = EvalBar.new({
		Name = "Eval",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0.5, at.Eval.X, 1, at.Eval.Y),
		Size = UDim2.fromOffset(at.Eval.Width, at.Eval.Height),
		Parent = cluster,
	}, { Lying = at.Eval.Lying, TextSize = if at.Eval.Lying then Look.Small else 13 })
	local clock = ClockBox.new({
		Name = "Clock",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(0.5, at.Clock.X, 1, at.Clock.Y),
		Parent = cluster,
	}, at.Clock.Small, shape.Touch)

	local tiles: { [string]: SkillTile.SkillTile } = {}
	local dash: ((Vitals.Vitals) -> ())? = nil
	local dashWhole: Frame? = nil
	local shaken: { [string]: GuiObject? } = { Awaken = eval.Whole }
	if not shape.Touch then
		tiles = skills(cluster)
		dash, dashWhole = dashTile(cluster)
		shaken.Dash = dashWhole
		for button, tile in tiles do
			shaken[button] = tile.Whole
		end
	end
	local pointed: { [string]: boolean } = {}
	for button, tile in tiles do
		maid:Connect(tile.Whole.MouseEnter, function()
			pointed[button] = true
		end)
		maid:Connect(tile.Whole.MouseLeave, function()
			pointed[button] = nil
		end)
	end
	-- In a training bay the labels of what you have just used stay up for a while: that is when one asks oneself why.
	local used, usedAt = "", 0
	maid:Connect(Events.CastSeen, function(by: ClientTypes.Body, moveId: string)
		if by == Bodies.mine() then
			used, usedAt = moveId, os.clock()
		end
	end)
	local function labelled(button: string, slot: Vitals.Slot?): boolean
		local fresh = Now.State.InBay and os.clock() - usedAt < LABELS_SECONDS
		return pointed[button] == true or (fresh and slot ~= nil and slot.Move == used)
	end
	local guard = guardBar(cluster, at)
	local statuses = statusRow(cluster, at)
	local passive = passiveChip(cluster, at)
	local slate = Slate.new({
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, at.Slate.X, 1, at.Slate.Y),
		Parent = cluster,
	})
	local shuffle = SkillShuffle.new(function(button)
		return tiles[button]
	end, function(button)
		return Vector2.new(tiles[button].Whole.Position.X.Offset, 0)
	end)
	local refused = refusals(cluster, at, maid, shaken)

	-- A menu takes the right side: the block goes to the left and gets smaller, but it stays. One can still be hit.
	local aside = false
	local function place(isAside: boolean)
		aside = isAside
		local free = shape.Width - math.min(shape.Width * Look.PanelShare, Look.PanelWidth + 2 * Look.Margin)
		local size = if isAside then math.min(1, free / (ROW + 2 * 210)) else math.min(1, shape.Width / (ROW + 2 * 210))
		if shape.Touch then
			size = if isAside then math.min(1, free / TOUCH_WIDE) else 1
		end
		scale.Scale = size
		-- Scaled from the upper left corner: the frame grows to match, so that its lower edge stays put.
		cluster.Size = UDim2.fromScale(1 / size, 1 / size)
		Motion.to(cluster, { Position = UDim2.fromOffset(if isAside then (free - shape.Width) / 2 else 0, 0) })
	end
	place(false)

	local longest = 0
	return function(dt)
		local body = Bodies.mine()
		if not body then
			return
		end
		local vitals = Vitals.read()
		local now = Now.State
		local covered = now.Page ~= nil and (shape.Compact or shape.Portrait)
		cluster.Visible = not covered
		if covered then
			return
		elseif aside ~= (now.PageKind == "Side") then
			place(now.PageKind == "Side")
		end
		local character = Characters.get(vitals.Character)
		health:show(vitals.Health, vitals.MaxHealth, dt)
		longest = if vitals.Awaken.Awake then math.max(longest, vitals.Awaken.SecondsLeft) else 0
		eval:show(vitals, longest)
		clock:show(vitals)
		guard(vitals.Guard)
		statuses(vitals.Statuses)
		Newcomer.step()
		clock.Whole.Visible = Newcomer.shows("Clock")
		eval.Whole.Visible = Newcomer.shows("Eval")
		if not Newcomer.isNew() then
			passive(body, vitals)
		end
		slate:show(vitals.Passive.Run or 0)
		refused()
		if dash then
			dash(vitals)
			for i, button in BUTTONS do
				tiles[button]:show(character, vitals.Slots[i], labelled(button, vitals.Slots[i]))
			end
			shuffle(vitals)
			tiles.Special:show(
				character,
				if Newcomer.shows("Special") then vitals.Special else nil,
				labelled("Special", vitals.Special)
			);
			(dashWhole :: Frame).Visible = Newcomer.shows("Dash")
			for button, tile in tiles do
				tile:cue(ComboCoach.Lit == button)
			end
		end
	end
end

return Hud
