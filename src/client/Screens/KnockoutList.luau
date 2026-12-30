--!strict
--[[
	KnockoutList: who took whom, and with what. Four lines, six seconds each, newest at the bottom. Yours are brass.
	Bottom left; on touch, where the stick is, top left under Roblox's buttons.
]]

local Bodies = require("../Bodies")
local ClientTypes = require("../ClientTypes")
local Events = require("../Events")
local Lay = require("./Kit/Lay")
local LeftEdge = require("./Shared/LeftEdge")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local MoveNames = require("./Shared/MoveNames")
local Now = require("./Shared/Now")
local People = require("./Shared/People")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Slip = require("./Kit/Slip")
local Theme = require("./Kit/Theme")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Line = { By: string?, Victim: string, Drawing: string, Character: any, Move: string, Mine: boolean, At: number }

local LINES, LINES_COMPACT, SECONDS = 4, 2, 6
local HEIGHT = 32
local NAME_COMPACT = 104 -- design pixels a name may take on a phone

local KnockoutList = { Order = Look.Layers.Hud }

local lines: { Line } = {}
local added = 0

function KnockoutList.Shows(now: Now.Now): boolean
	return now.Phase ~= "Loading"
		and now.Phase ~= "Title"
		and now.Phase ~= "KnockedOut"
		and not now.InDuel
		and not now.InScene
		and now.Page == nil
end

function KnockoutList.start()
	Events.KnockoutSeen:Connect(function(knockout)
		local by = if knockout.By then Bodies.get(knockout.By) else nil
		local own = Bodies.mine()
		local function called(id: number): string
			return if own and own.Id == id then Words.You else People.fighter(id)
		end
		local character = if by then by.Character else nil
		added += 1
		table.insert(lines, {
			By = if by then called(by.Id) else nil,
			Victim = called(knockout.Victim),
			Drawing = MoveNames.sign(character, knockout.MoveId),
			Character = character,
			Move = MoveNames.name(character, knockout.MoveId),
			Mine = knockout.Mine == true,
			At = os.clock(),
		})
		if #lines > LINES then
			table.remove(lines, 1)
		end
	end)
end

local function draw(line: Line, list: Frame, order: number, compact: boolean)
	local color = if line.Mine then "Brass" else "Ivory"
	local face = Slip({ Name = "Line", LayoutOrder = order, Parent = list }, HEIGHT, color)
	local function word(text: string, at: number, font: string?)
		local label = Write.line(face, text, {
			Font = font,
			TextSize = if font then Look.Body else Look.Small,
			LayoutOrder = at,
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
		})
		if compact then
			Make("UISizeConstraint", { MaxSize = Vector2.new(NAME_COMPACT, 24), Parent = label })
		end
	end
	if line.By then
		word(line.By, 1)
	end
	local colors = if line.Character then Theme.character(line.Character) else nil
	local inlay = Make("Frame", {
		Name = "With",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = if colors then colors.Ink else "Ebony",
		Parent = face,
	})
	Sign(line.Drawing, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 24,
		Parent = inlay,
	}, {
		Paper = "Ivory",
		Main = if colors then colors.Main else "Brass",
		Accent = if colors then colors.Accent else nil,
	})
	if not compact and line.By then
		word(line.Move, 3, "Display")
	end
	word(line.Victim, 4)
	return face
end

function KnockoutList.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local most = if shape.Compact then LINES_COMPACT else LINES
	local list = Make("Frame", {
		Name = "Knockouts",
		AnchorPoint = if shape.Touch then Vector2.zero else Vector2.new(0, 1),
		Position = if shape.Touch
			then UDim2.fromOffset(8, shape.Top + 4)
			else UDim2.new(0, Look.Margin, 1, -Look.Margin - 6),
		Size = UDim2.fromOffset(300, most * (HEIGHT + 6)),
		Parent = root,
	}, { Lay.column(6, "Left", if shape.Touch then "Top" else "Bottom") })
	local shown: { [Line]: Frame } = {}
	local known = 0
	local home = list.Position
	return function()
		list.Position = home + UDim2.fromOffset(0, LeftEdge.Taken + (if shape.Portrait then TopPlace.Taken else 0))
		while lines[1] and (os.clock() - lines[1].At > SECONDS or #lines > most) do
			table.remove(lines, 1)
		end
		if known ~= added then
			known = added
			for _, line in lines do
				if not shown[line] then
					shown[line] = draw(line, list, math.floor(line.At * 100), shape.Compact)
				end
			end
		end
		for line, frame in shown do
			if not table.find(lines, line) then
				shown[line] = nil
				frame:Destroy()
			end
		end
	end
end

return KnockoutList
