--!strict
--[[
	Craters: where the floor has taken a blow. Owner: MAP. The floor itself never opens: a crater is only a note in the
	folder "Craters", and the clients tilt a few tiles around it (client/World/Craters).
]]

local CollectionService = game:GetService("CollectionService")

local Config = require("@game/ReplicatedStorage/Shared/Config")

type Crater = { Note: Configuration, At: Vector3, Radius: number, Until: number }

local RULES = Config.Place.Craters
local BELOW = 5 -- studs from the blow to the floor
local FLAT = 0.95

local Craters = {}

local all: { Crater } = {}
local folder: Folder
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
down.RespectCanCollide = true

local function drop(index: number)
	(table.remove(all, index) :: Crater).Note:Destroy()
end

-- size: 1 a body, 2 a big skill, 3 a domain.
function Craters.add(at: Vector3, size: number)
	local people = workspace:FindFirstChild("Fighters")
	down.FilterDescendantsInstances = if people then { people } else {}
	local floor = workspace:Raycast(at + Vector3.new(0, 1, 0), Vector3.new(0, -BELOW - 1, 0), down)
	if not floor or floor.Normal.Y < FLAT or at.Y > 200 then
		return
	end
	local radius = RULES.Radius[size]
	for i = #all, 1, -1 do
		local other = all[i]
		if (other.At - floor.Position).Magnitude < math.max(RULES.Apart, other.Radius) then
			if other.Radius >= radius then
				other.Until = os.clock() + RULES.Seconds
				return -- it is there already
			end
			drop(i)
		end
	end
	if #all >= RULES.Most then
		drop(1)
	end
	local note = Instance.new("Configuration")
	note.Name = "Crater"
	note:SetAttribute("At", floor.Position)
	note:SetAttribute("Radius", radius)
	note:SetAttribute("Since", workspace:GetServerTimeNow())
	CollectionService:AddTag(note, "Crater")
	note.Parent = folder
	table.insert(all, { Note = note, At = floor.Position, Radius = radius, Until = os.clock() + RULES.Seconds })
end

function Craters.step(now: number)
	for i = #all, 1, -1 do
		if now >= all[i].Until then
			drop(i)
		end
	end
end

function Craters.count(): number
	return #all
end

function Craters.start()
	folder = Instance.new("Folder")
	folder.Name = "Craters"
	folder.Parent = workspace:WaitForChild("Place")
end

return Craters
