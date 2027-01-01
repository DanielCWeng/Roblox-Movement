--[[
	Which writing got smaller than it was meant to be, or doesn't fit at all: the page of every character, both kits, the
	longest text open. Kit/Write shrinks a line that is too long, so a picture alone hides it.

		tools/viewer/viewer run tests/screens/fits.luau --device 1280x720,phone

	--only   ids of characters. Three at a time: later on somebody in the street joins in, and in a fight the page closes.
	--out    a folder for one picture of every kit, with its longest text open
]]

local process = require("@lune/process")

local deviceNamed = require("../../tools/viewer/lib/Devices")
local Gui = require("../../tools/viewer/lib/Gui")
local Roster = require("../Roster")
local Text = require("../../tools/viewer/lib/Text")
local Visit = require("./Visit")

local LEAST_SHARE = 0.97 -- of the size in the code

-- Calls back for every label that is smaller than it says, or cut off.
local function check(root: any, found: (string) -> ())
	for _, label in root:GetDescendants() do
		if label.ClassName ~= "TextLabel" or Text.plain(label) == "" then
			continue
		end
		local node = Gui.nodeOf(label)
		if not node then
			continue
		end
		local laid = Text.layout(label, node.inner.w, node.inner.h, node.scale)
		local size = math.huge
		for _, line in laid.lines do
			for _, piece in line.runs do
				size = math.min(size, piece.run.size)
			end
		end
		local most = label:FindFirstChildOfClass("UITextSizeConstraint")
		local share = if label.TextScaled and most then size / (most.MaxTextSize * node.scale) else 1
		if laid.cut then
			found(`cut off: "{Text.plain(label)}"`)
		elseif share < LEAST_SHARE then
			found(`{math.floor(share * 100)}% of its size: "{Text.plain(label)}"`)
		end
	end
end

local function longest(character: any, awakened: boolean): string
	local most, name = 0, ""
	local slots = if awakened then character.Awakening.Slots else character.Slots
	for _, id in slots do
		local move = character.Moves[id]
		local letters = #move.Hint
		for _, other in { move.Air, move.Again and move.Again.Move } do
			letters += #character.Moves[other].Hint
		end
		if letters > most then
			most, name = letters, id
		end
	end
	return name
end

-- Pushes the list until this row is its first.
local function toTop(gui: any, name: string)
	local row = gui:FindFirstChild(name, true)
	row.Parent.CanvasPosition += row.AbsolutePosition - row.Parent.AbsolutePosition
end

return function(Stage, args)
	local only = args:list("only", Roster.Ids)
	local folder = args:text("out", "")
	local total = 0
	for _, device in args:list("device", { "1280x720", "phone" }) do
		local stage = Stage.new(args:stage({ screen = deviceNamed(device) }))
		local visit = Visit.new(stage, stage:player())
		visit:reset()
		stage:advance(8) -- the greetings at the edge are gone
		for _, id in only do
			for _, awakened in { false, true } do
				visit:reset()
				stage:advance(0.3)
				visit:run(function(game)
					game.Pages.open("Characters", id)
				end)
				stage:advance(0.6)
				local open = `Move{longest(Roster.All[id], awakened)}`
				local gui = visit.Player.client:service("Players").LocalPlayer.PlayerGui
				if awakened then
					visit:click("KitAwakened")
					stage:advance(0.3)
				end
				toTop(gui, open)
				stage:advance(0.1)
				visit:click(open)
				stage:advance(0.1)
				local seen: { [string]: boolean } = {}
				check(gui, function(problem)
					if not seen[problem] then
						seen[problem] = true
						total += 1
						print(`{id} {device}: {problem}`)
					end
				end)
				if folder ~= "" then
					toTop(gui, open)
					stage:advance(0.1)
					local kit = if awakened then "Awakened" else "Normal"
					stage:still(
						`{folder}/{id}-{kit}-{device}.png`,
						visit.Player:shot({ core = true, samples = 1, quick = true })
					)
				end
			end
		end
		stage:draw()
	end
	print(`{total} text(s) that don't fit`)
	if total > 0 then
		process.exit(1)
	end
end
