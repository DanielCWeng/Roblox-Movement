--!strict
--[[
	NextStep: what to do now, in one short line at the top, and a sign on the edge of the screen that points to whom it is
	about. First whoever took you last, then the first evening's goals (Config.Game.FirstSteps), one after the other. When
	those are done the strip is gone for good.
]]

local Avenge = require("./Shared/Avenge")
local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local EdgePlace = require("./Shared/EdgePlace")
local KeyCap = require("./Kit/KeyCap")
local Lesson = require("./Lesson")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Sounds = require("../Sound/Sounds")
local TopPlace = require("./Shared/TopPlace")
local Vitals = require("../Vitals")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Line = { Text: string, Sign: string, Color: string, Goes: ClientTypes.Body? }

local STEPS = Config.Game.FirstSteps
local LAST = STEPS[#STEPS].Id -- against the partners on the last step of their ladder
local RUNGS = #Config.Practice.Sparring.Ladder
local HIGH, WIDE = 46, 500
local DONE_SECONDS = 2.6
local NEAR_STUDS = 14 -- closer than this nobody has to be shown the way

local NextStep = { Order = Look.Layers.Strips, Top = HIGH + 8 }

local known: { [string]: boolean }? = nil -- the steps that were done when we last looked
local doneUntil, donePawns = 0, 0

-- The first one that is still open.
local function open(): (any?, number)
	local done = Mine.get("FirstSteps")
	for i, step in STEPS do
		if not table.find(done, step.Id) then
			return step, i
		end
	end
	return nil, 0
end

-- The nearest one made of clockwork who hits back.
local function clockwork(): ClientTypes.Body?
	local own = Bodies.mine()
	local best, least = nil, math.huge
	for id, body in Bodies.all() do
		if own and id > 0 and not body.Player and body.Character.Order and not body.Model:GetAttribute("Arena") then
			local far = (body.Root.Position - own.Root.Position).Magnitude
			if far < least and ((body.Model:GetAttribute("Health") :: number?) or 0) > 0 then
				best, least = body, far
			end
		end
	end
	return best
end

local function lineOf(): Line?
	local rival = Avenge.body()
	if rival then
		return { Text = Words.getEven(People.body(rival)), Sign = "Fight", Color = "Flag", Goes = rival }
	end
	local step = open()
	if not step then
		return nil
	end
	local id, nearest = step.Id, clockwork()
	if id == LAST and not nearest then
		return nil -- enough people have come, and the partners have gone
	end
	local awaken = Vitals.read().Awaken
	local text = Words.FirstSteps[id]
	if id == "Awaken" and awaken.Ready then
		text = Words.FirstStepsNow.Awaken
	elseif id == "Inside" and awaken.Awake then
		text = Words.FirstStepsNow.Inside
	elseif id == LAST then
		text = Words.strongest((ClientState.State.Rung or 1) :: number, RUNGS)
	end
	return {
		Text = string.gsub(text, "{(%a+)}", KeyCap.name),
		Sign = if id == "Awaken" or id == "Inside" then "Awaken" elseif id == "Another" then "Characters" else "Fight",
		Color = "Brass",
		Goes = nearest,
	}
end

-- The last one is for whoever stays; it doesn't make anybody new.
function NextStep.isNew(): boolean
	local _, index = open()
	return index > 0 and index < #STEPS
end

function NextStep.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and now.HasBody
		and not (now.Card or now.InScene or now.InDuel or now.InBay)
		and now.Page == nil
		and not Lesson.Shows(now)
		and #ClientState.State.Requests == 0
		and (os.clock() < doneUntil or lineOf() ~= nil)
end

function NextStep.start()
	ClientState.Changed:Connect(function(field)
		if field ~= "Profile" then
			return
		end
		local now: { [string]: boolean } = {}
		for _, id in Mine.get("FirstSteps") do
			now[id] = true
		end
		for _, step in STEPS do
			if known and now[step.Id] and not known[step.Id] then
				doneUntil, donePawns = os.clock() + DONE_SECONDS, step.Pawns
			end
		end
		known = now
	end)
end

local function pointer(root: Frame): (shape: Shape.Shape, line: Line?) -> ()
	local face, whole = Sheet({
		Name = "Way",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(76, 42),
		Visible = false,
		Parent = root,
	})
	Sign(Signs.button("Fight"), { Position = UDim2.fromOffset(6, 6), Size = 24, Parent = face }, { Paper = "Flag" })
	local far = Write.line(face, "", {
		Font = "Clock",
		TextSize = Look.Small,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -34, 1, 0),
	})
	return function(shape, line)
		local goal, own = line and line.Goes, Bodies.mine()
		local studs = if goal and own then (goal.Root.Position - own.Root.Position).Magnitude else 0
		local place = if goal and studs > NEAR_STUDS then EdgePlace(shape, goal.Root.Position) else nil
		whole.Visible = place ~= nil
		if place then
			whole.Position = place
			far.Text = tostring(math.floor(studs))
		end
	end
end

function NextStep.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local props, width = TopPlace.of(shape, WIDE)
	props.Name = "NextStep"
	props.Size = UDim2.fromOffset(width, HIGH)
	props.Parent = root
	local face, whole = Sheet(props)
	local text = Write.fit(face, "", 12, {
		Name = "Goal",
		TextSize = if shape.Compact then Look.Small else Look.Big,
		Position = UDim2.fromOffset(HIGH + 2, 0),
		Size = UDim2.new(1, -HIGH - 50, 1, 0),
	})
	local count = Write.line(face, "", {
		Font = "Clock",
		TextSize = Look.Small,
		TextColor3 = "Quiet",
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.new(0, 36, 1, 0),
	})
	local home = whole.Position
	local point = pointer(root)
	local drawn = ""
	local mark: Frame? = nil
	return function()
		local isDone = os.clock() < doneUntil
		local line: Line? = if isDone
			then { Text = Words.stepDone(donePawns), Sign = "Tick", Color = "Mint", Goes = nil }
			else lineOf()
		whole.Visible = line ~= nil
		point(shape, line)
		if not line or drawn == line.Text then
			return
		end
		drawn = line.Text
		text.Text = line.Text
		local _, index = open()
		count.Text = if line.Color == "Brass" then `{index}/{#STEPS}` else ""
		if mark then
			mark:Destroy()
		end
		local block = Make("Frame", {
			Name = "Mark",
			Size = UDim2.new(0, HIGH - 6, 1, 0),
			BackgroundColor3 = line.Color,
			Parent = face,
		})
		Sign(Signs.button(line.Sign), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 24,
			Parent = block,
		}, { Paper = if line.Color == "Flag" then "Ivory" else "Ebony" })
		mark = block
		whole.Position = home
		Motion.enter(whole, 0, -HIGH - 10)
		Sounds.play(if isDone then "Ready" else "Press")
	end
end

return NextStep
