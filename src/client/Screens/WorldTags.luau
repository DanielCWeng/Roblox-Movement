--!strict
--[[
	WorldTags: everything that hangs over somebody's head: name and title, health while there is a fight near, the sign of a
	full bar, the frame of those who can't be hit yet, the damage you have done, how much more a giant takes. And on the edge of the screen where the
	crown is.
]]

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Corners = require("./Kit/Corners")
local Doubles = require("../Scenes/Doubles")
local Events = require("../Events")
local HealthBar = require("./Kit/HealthBar")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Players = game:GetService("Players")
local Shape = require("./Kit/Shape")
local SlayerSigns = require("./Shared/SlayerSigns")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Theme = require("./Kit/Theme")
local Titles = require("./Shared/Titles")
local Write = require("./Kit/Write")

type Body = ClientTypes.Body

type Tag = {
	Body: Body,
	Board: BillboardGui,
	Name: TextLabel,
	Title: TextLabel,
	Health: HealthBar.HealthBar,
	Full: Frame,
	Frame: BillboardGui,
	Known: string,
	Maid: ClientTypes.Maid,
}

local HEALTH_WITHIN = 60 -- studs
local NAME_WITHIN = 110
local FIGHT_SECONDS = 8 -- after the last blow
local SUM_SECONDS = 1.6 -- damage inside this is one number
local FULL_EVAL = Config.Fight.Eval.Max or 100
local EDGE = 54 -- design pixels between the crown's sign and the edge

local WorldTags = { Order = Look.Layers.World }

local fights: { [number]: number } = {} -- fighter id -> when its last blow was

-- Also in a scene: only what is stepped can take its names away, and they hang in the world, not on this screen.
function WorldTags.Shows(now: Now.Now): boolean
	return now.Phase ~= "Loading" and now.PageKind ~= "Whole"
end

local function make(body: Body, folder: Instance, factor: number): Tag
	local maid = Trove.new() :: any
	local head = (body.Model:FindFirstChild("Head") or body.Root) :: BasePart
	local board = Make("BillboardGui", {
		Name = "Tag",
		Size = UDim2.fromOffset(190 * factor, 58 * factor),
		StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0),
		LightInfluence = 0,
		AlwaysOnTop = true,
		MaxDistance = NAME_WITHIN,
		Adornee = head,
		Parent = folder,
	})
	local root = Make("Frame", {
		Size = UDim2.fromScale(1 / factor, 1 / factor),
		Parent = board,
	}, { Make("UIScale", { Scale = factor }) })
	local name = Write.over(root, "", { TextSize = Look.Small + 1, Position = UDim2.fromOffset(0, 18) })
	local title = Write.over(root, "", { TextSize = Look.Tiny, Size = UDim2.new(1, 0, 0, 17) })
	local health = HealthBar.new({
		Name = "Health",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 41),
		Size = UDim2.fromOffset(110, 13),
		Parent = root,
	}, { Line = 2, Shadow = 0 })
	-- A full bar is the one thing about the other side that changes what you do.
	local full = Sign(Signs.button("Awaken"), {
		Position = UDim2.new(0.5, 60, 0, 35),
		Size = 24,
		Visible = false,
		Parent = root,
	}, { Paper = "Brass", Main = "Ivory" })
	local frame = Make("BillboardGui", {
		Name = "Safe",
		Size = UDim2.fromScale(5, 7),
		LightInfluence = 0,
		Enabled = false,
		Adornee = body.Root,
		Parent = folder,
	})
	Corners(Make("Frame", { Size = UDim2.fromScale(1, 1), Parent = frame }), {
		Color = "Ivory",
		Thickness = 2,
		Share = 0.3,
	})
	maid:Add(board)
	maid:Add(frame)
	return {
		Body = body,
		Board = board,
		Name = name,
		Title = title,
		Health = health,
		Full = full,
		Frame = frame,
		Known = "",
		Maid = maid,
	}
end

local function update(tag: Tag, eye: Vector3, dt: number)
	local body = tag.Body
	local model = body.Model
	local health = (model:GetAttribute("Health") :: number?) or 0
	local gone = Now.State.InScene or health <= 0 or model:GetAttribute("Hidden") == true or Doubles.isCovered(body)
	tag.Frame.Enabled = not gone and model:GetAttribute("Safe") == true and not model:GetAttribute("Arena")
	-- One's own name is no news.
	-- In a duel both names stand beside the clock, and the countdown needs the place over their heads.
	tag.Board.Enabled = not gone and not body.IsLocal and not Now.State.InDuel
	if not tag.Board.Enabled then
		return
	end
	local titleId = (model:GetAttribute("Title") :: string?) or ""
	local color = model:GetAttribute("TitleColor") :: string?
	local called = People.body(body)
	local known = `{called}/{titleId}/{color}`
	if known ~= tag.Known then
		tag.Known = known
		tag.Name.Text = called
		tag.Title.Text = Titles.name(titleId) or ""
		tag.Title.TextColor3 = Titles.color(color)
	end
	local near = (body.Root.Position - eye).Magnitude <= HEALTH_WITHIN
	local fighting = os.clock() - (fights[body.Id] or -math.huge) < FIGHT_SECONDS
	local shows = near and fighting
	tag.Health.Whole.Visible = shows
	tag.Full.Visible = shows
		and (((model:GetAttribute("Eval") :: number?) or 0) >= FULL_EVAL or model:GetAttribute("Awake") == true)
	if shows then
		tag.Health:show(health, (model:GetAttribute("MaxHealth") :: number?) or 100, dt)
	end
end

------------------------------------------------------------------------------------------------
-- The damage you do
------------------------------------------------------------------------------------------------

type Sum = { Board: BillboardGui, Label: TextLabel, Scale: UIScale, Damage: number, At: number }

local function damageNumbers(folder: Instance, maid: ClientTypes.Maid, factor: number): () -> ()
	local sums: { [number]: Sum } = {}
	maid:Connect(Events.HitSeen, function(hit)
		local own = Bodies.mine()
		local victim = Bodies.get(hit.Victim)
		if not own or hit.Attacker ~= own.Id or not victim or (hit.Damage or 0) <= 0 then
			return
		end
		local sum = sums[hit.Victim]
		if not sum then
			local board = Make("BillboardGui", {
				Name = "Damage",
				Size = UDim2.fromOffset(120 * factor, 70 * factor),
				StudsOffsetWorldSpace = Vector3.new(0, 1, 0),
				SizeOffset = Vector2.new(0.75, 0.2),
				LightInfluence = 0,
				AlwaysOnTop = true,
				MaxDistance = NAME_WITHIN,
				Adornee = victim.Root,
				Parent = folder,
			})
			local label = Write.over(board, "", {
				Font = "Display",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Rotation = -6,
			})
			sum = { Board = board, Label = label, Scale = Make("UIScale", { Parent = label }), Damage = 0, At = 0 }
			sums[hit.Victim] = sum
		end
		sum.Damage += hit.Damage
		sum.At = os.clock()
		sum.Label.Text = tostring(math.floor(sum.Damage + 0.5))
		sum.Label.TextSize = math.min(24 + sum.Damage * 0.4, 46) * factor
		sum.Label.TextColor3 = Theme.color(if sum.Damage >= 30 then "Brass" else "Ivory")
		Motion.pop(sum.Scale, 1.45, 0.12)
	end)
	return function()
		for id, sum in sums do
			if os.clock() - sum.At > SUM_SECONDS then
				sum.Board:Destroy()
				sums[id] = nil
			end
		end
	end
end

------------------------------------------------------------------------------------------------
-- Where the crown is
------------------------------------------------------------------------------------------------

local function crownSign(root: Frame, shape: Shape.Shape): () -> ()
	local face, whole = Sheet({
		Name = "Crown",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(70, 42),
		Visible = false,
		Parent = root,
	})
	Sign(
		Signs.button("Crown"),
		{ Position = UDim2.fromOffset(4, 6), Size = 24, Parent = face },
		{ Paper = "BrassDark" }
	)
	local far = Write.line(face, "", {
		Font = "Clock",
		TextSize = Look.Tiny,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -32, 1, 0),
	})
	return function()
		local crowned: Body? = nil
		for _, body in Bodies.all() do
			if body.Model:GetAttribute("Crown") == true and not body.IsLocal then
				crowned = body
			end
		end
		local own = Bodies.mine()
		if not crowned or not own or own.Model:GetAttribute("Arena") ~= crowned.Model:GetAttribute("Arena") then
			whole.Visible = false
			return
		end
		local camera = workspace.CurrentCamera
		local at = camera.CFrame:PointToObjectSpace(crowned.Root.Position)
		local point, onScreen = camera:WorldToViewportPoint(crowned.Root.Position)
		-- In view it hangs over their head already.
		whole.Visible = not (onScreen and point.Z > 0)
		if whole.Visible then
			local way = Vector2.new(at.X, -at.Y)
			if at.Z > 0 then
				way = Vector2.new(at.X, math.abs(at.Z)) -- behind: downwards
			end
			way = if way.Magnitude > 0.01 then way.Unit else Vector2.yAxis
			local half = Vector2.new(shape.Width / 2 - EDGE, shape.Height / 2 - EDGE)
			local reach = math.min(half.X / math.max(math.abs(way.X), 0.001), half.Y / math.max(math.abs(way.Y), 0.001))
			-- Never lower than a little under the middle: below are the HUD and the thumbs.
			local y = math.min(way.Y * reach, shape.Height * 0.08)
			whole.Position = UDim2.new(0.5, way.X * reach, 0.5, math.max(y, -half.Y + 60))
			far.Text = tostring(math.floor((crowned.Root.Position - own.Root.Position).Magnitude))
		end
	end
end

function WorldTags.start()
	Events.HitSeen:Connect(function(hit)
		for _, id in { hit.Attacker, hit.Victim } do
			fights[id] = os.clock()
		end
	end)
	Events.BodyRemoved:Connect(function(body)
		fights[body.Id] = nil
	end)
end

function WorldTags.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	-- Billboards belong straight into PlayerGui, not under a ScreenGui.
	local folder = Make("Folder", { Name = "Tags", Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	maid:Add(folder)
	local tags: { [Body]: Tag } = {}
	local numbers = damageNumbers(folder, maid, shape.Factor)
	local crown = crownSign(root, shape)
	local slayer = SlayerSigns.new(folder, shape.Factor)
	maid:Connect(ClientState.Changed, function(field: string)
		if field == "Players" then
			for _, tag in tags do
				tag.Known = ""
			end
		end
	end)
	return function(dt)
		local eye = workspace.CurrentCamera.CFrame.Position
		for id, body in Bodies.all() do
			-- Ids below zero are figures of the menus.
			if id > 0 and not tags[body] and body.Model.Parent then
				tags[body] = make(body, folder, shape.Factor)
			end
		end
		for body, tag in tags do
			if Bodies.get(body.Id) ~= body then
				tag.Maid:Clean()
				tags[body] = nil
			else
				update(tag, eye, dt)
			end
		end
		numbers()
		if not Now.State.InScene then
			crown()
		end
		slayer()
	end
end

return WorldTags
