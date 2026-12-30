--!strict
-- Carried: the knight on his arm. When it is thrown, ridden or given away his arm is empty until it comes back.

local ClientTypes = require("../../ClientTypes")

local Carried = {}

local away: { [Instance]: number } = {} -- how many reasons there are for it to be gone

local function show(knight: Instance, visible: boolean)
	for _, part in knight:GetDescendants() do
		if part:IsA("BasePart") and part.Name ~= "Root" then
			part.Transparency = if visible then 0 else 1
		end
	end
end

-- Returns what brings it back.
function Carried.hide(body: ClientTypes.Body): () -> ()
	local knight = body.Costume.Knight
	if not knight then
		return function() end
	end
	away[knight] = (away[knight] or 0) + 1
	show(knight, false)
	local isBack = false
	return function()
		if isBack then
			return
		end
		isBack = true
		away[knight] -= 1
		if away[knight] == 0 then
			away[knight] = nil
			show(knight, true)
		end
	end
end

return Carried
