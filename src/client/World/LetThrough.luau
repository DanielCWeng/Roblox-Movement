--!strict
-- LetThrough: what appears where our own body stands lets it pass until it is out. Owner: MAP. Only on this screen.

local BODY = Vector3.new(1.3, 2.6, 1.3) -- half of ours

local LetThrough = {}

local own: Vector3? = nil
local passing: { [BasePart]: true } = {}

local function touches(part: BasePart, body: Vector3): boolean
	local own = part.CFrame:PointToObjectSpace(body)
	local half = part.Size / 2
	return math.abs(own.X) < half.X + BODY.X and math.abs(own.Y) < half.Y + BODY.Y and math.abs(own.Z) < half.Z + BODY.Z
end

function LetThrough.check(part: BasePart)
	if own and part.CanCollide and touches(part, own) then
		-- Standing on it isn't standing in it.
		local top = part.CFrame:PointToObjectSpace(own - Vector3.new(0, BODY.Y, 0))
		if math.abs(part.CFrame.UpVector.Y) > 0.9 and top.Y > part.Size.Y / 2 - 0.4 then
			return
		end
		part.CanCollide = false
		passing[part] = true
	end
end

-- It has left the world: when it comes back it is as it was.
function LetThrough.forget(part: BasePart)
	if passing[part] then
		passing[part] = nil
		part.CanCollide = true
	end
end

-- body: where the middle of ours is, nil without one.
function LetThrough.step(body: Vector3?)
	own = body
	for part in passing do
		if not part.Parent then
			passing[part] = nil
		elseif not body or not touches(part, body) then
			passing[part] = nil
			part.CanCollide = true
		end
	end
end

return LetThrough
