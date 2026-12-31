--!strict
-- RouteSteps: a combo as a row of squares: the sign of each step and the key for it. In the lesson the ones that landed
-- turn green, the next one has a brass frame and the one where it broke a red one.

local Box = require("../Kit/Box")
local KeyCap = require("../Kit/KeyCap")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Route = require("./Route")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Theme = require("../Kit/Theme")

local RouteSteps = {
	Size = 46,
	Gap = 8,
}

local CAP = 12 -- how far a key hangs over the lower edge
local KEYED = 34 -- a smaller square has no room for a key

local function isPunch(step: string): boolean
	return string.match(step, "^P%d$") ~= nil
end

local function buttonOf(character: any, step: string): string?
	if isPunch(step) then
		return "M1"
	elseif step == character.Special or step == character.Awakening.Special then
		return "Special"
	end
	local all = { character.Slots, character.Awakening.Slots }
	for _, style in character.Styles or {} do
		table.insert(all, style.Slots)
	end
	for _, slots in all do
		local at = table.find(slots, step)
		if at then
			return `Skill{at}`
		end
	end
	return nil
end

-- How high a row is with the keys below it, where the device has any.
function RouteSteps.height(): number
	return RouteSteps.Size + (if KeyCap.text("M1") == "" then 0 else CAP)
end

-- room: how wide it may be.
function RouteSteps.draw(
	parent: Instance,
	character: any,
	steps: { string },
	at: UDim2,
	room: number,
	route: Route.Route?
): Frame
	local gap = RouteSteps.Gap
	local size = math.floor(math.min(RouteSteps.Size, (room - (#steps - 1) * gap) / #steps))
	local row = Make("Frame", {
		Name = "Steps",
		Position = at,
		Size = UDim2.fromOffset(#steps * (size + gap) - gap, size),
		Parent = parent,
	})
	local colors = Theme.character(character)
	for i, step in steps do
		local landed = route ~= nil and i <= route.Done
		local isNext = route ~= nil and i == route.Done + 1
		local line = if route and route.Broke == i then "Flag" elseif isNext then "Brass" else "Ebony"
		local face = Box({
			Name = `Step{i}`,
			Position = UDim2.fromOffset((i - 1) * (size + gap), 0),
			Size = UDim2.fromOffset(size, size),
			Parent = row,
		}, {
			Face = if landed then "Mint" else colors.Ink,
			LineColor = line,
			Line = if line == "Ebony" then Look.ThinLine else Look.Line + 1,
			Shadow = 0,
		})
		Sign(
			if isPunch(step) then Signs.button("Punch") else Signs.move(character, step),
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = math.max(12, math.floor((size - 8) / 12) * 12),
				Parent = face,
			},
			if landed
				then { Paper = "Ebony", Main = "Ebony", Accent = "Ebony" }
				else { Paper = "Ivory", Main = colors.Main, Accent = colors.Accent }
		)
		local button = buttonOf(character, step)
		if button and size >= KEYED then
			KeyCap.of(button, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 1, 4),
				TextSize = Look.Tiny,
				Size = UDim2.fromOffset(if #KeyCap.text(button) > 2 then 38 else 22, 18),
				Parent = face,
			})
		end
	end
	return row
end

return RouteSteps
