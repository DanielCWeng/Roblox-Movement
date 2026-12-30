--!strict
--[[
	Vanish: takes a real body out of the picture and brings it back. Said again in every frame, because Roblox sets the
	transparency of the local character itself; afterimages leave out parts that are hidden like this.
	Several reasons may hide the same body (the back room while the cameras are off): the most hidden one counts.
]]

local RunService = game:GetService("RunService")

local ClientTypes = require("../../ClientTypes")
local Doubles = require("../../Scenes/Doubles")

type Body = ClientTypes.Body
type Gone = { Parts: { any }, Reasons: { [string]: () -> number } }

local Vanish = {}

local gone: { [Body]: Gone } = {}

local function show(state: Gone, hidden: number)
	for _, part in state.Parts do
		part.LocalTransparencyModifier = hidden
	end
end

-- hidden: called in every frame, 0 as always, 1 not to be seen.
function Vanish.add(body: Body, reason: string, hidden: () -> number)
	local state = gone[body]
	if not state then
		local parts: { any } = {}
		for _, item in body.Model:GetDescendants() do
			if item:IsA("BasePart") or item:IsA("Decal") then
				table.insert(parts, item)
			end
		end
		state = { Parts = parts, Reasons = {} }
		gone[body] = state
	end
	state.Reasons[reason] = hidden
end

function Vanish.remove(body: Body, reason: string)
	local state = gone[body]
	if state then
		state.Reasons[reason] = nil
		if not next(state.Reasons) then
			gone[body] = nil
			if not Doubles.isCovered(body) then
				show(state, 0)
			end
		end
	end
end

function Vanish.step()
	for body, state in gone do
		if not body.Model.Parent then
			gone[body] = nil
		elseif not Doubles.isCovered(body) then -- a scene hides it already
			local most = 0
			for _, hidden in state.Reasons do
				most = math.max(most, hidden())
			end
			show(state, most)
		end
	end
end

RunService:BindToRenderStep("FischerVanish", Enum.RenderPriority.Last.Value, Vanish.step)

return Vanish
