--!strict
--[[
	Cape: his cape, four strips side by side, near-black outside and a chessboard inside. No physics: each plate follows the wind of a moment
	ago, the later the further down it is, so the same speed always gives the same picture. `wear` keeps it moving on a body;
	`lay` puts it somewhere for scenes, whose copies of a body have nobody to move it. How far he holds it open is the attribute `Open`
	of his model: 0 hangs, 1 stands out to both sides.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Quality = require("../../Fx/Quality")
local RunService = game:GetService("RunService")

type Strip = { X: number, Z: number, Side: number, Yaw: number }

local ROWS = 4
local WIDE, LONG, THICK = 0.88, 0.83, 0.07
local WIDENS = 0.13 -- studs each row is wider than the one above
local TOP = 0.66 -- where it hangs from, on the upper body
local WEIGHT = 17 -- studs per second of wind that lift it half-way
local BACK = 0.1 -- how far from his back it keeps, as a share of its length
local FAST = 18 -- studs per second: from here on it flutters less and less
local BLINKS = 200 -- faster than this he has been put somewhere else
local LAG = 0.05 -- seconds each plate is later than the one above
local PULL = 15
local INSIDE = CFrame.new(0, 0, -THICK / 2 - 0.005) -- where the lining lies on a plate
local SEAM = CFrame.new(0, -LONG / 2 + 0.05, 0.01)
local BREEZE = Vector3.new(1.2, 0, 0.8) -- also when nothing moves

local STRIPS: { Strip } = {
	{ X = -1.16, Z = 0.5, Side = -11, Yaw = 24 },
	{ X = -0.4, Z = 0.66, Side = -3.5, Yaw = 6 },
	{ X = 0.4, Z = 0.66, Side = 3.5, Yaw = -6 },
	{ X = 1.16, Z = 0.5, Side = 11, Yaw = -24 },
}

local Cape = {}

Cape.Rows, Cape.Strips = ROWS, #STRIPS

local function nameOf(strip: number, row: number): string
	return `Cape{strip}x{row}`
end

-- Cloth and lining on the back of `model`. Returns the plates and the squares of the lining by name.
function Cape.make(
	model: Model,
	parent: Instance,
	outside: Color3,
	square: Color3,
	field: Color3,
	hem: Color3
): { [string]: Instance }
	local torso = (model :: any).UpperTorso :: BasePart
	local pieces: { [string]: Instance } = {}
	for s in STRIPS do
		for row = 1, ROWS do
			local wide = WIDE + (row - 1) * WIDENS
			local plate = Build.part("Block", Vector3.new(wide, LONG, THICK), torso.CFrame, outside, {
				Name = nameOf(s, row),
				Material = Enum.Material.Fabric,
			})
			plate.Parent = parent
			Build.weld(torso, plate)
			pieces[plate.Name] = plate
			local lining = Build.part(
				"Block",
				Vector3.new(wide - 0.02, LONG - 0.01, 0.03),
				plate.CFrame * INSIDE,
				if (s + row) % 2 == 0 then square else field,
				{ Name = "Lining" .. s .. "x" .. row, Shadow = false }
			)
			lining.Parent = parent
			Build.weld(plate, lining)
			pieces[lining.Name] = lining
			if row == ROWS then
				local seam = Build.part("Block", Vector3.new(wide, 0.09, THICK + 0.03), plate.CFrame * SEAM, hem, {
					Name = "Hem" .. s,
					Shadow = false,
				})
				seam.Parent = parent
				Build.weld(plate, seam)
				pieces[seam.Name] = seam
			end
		end
	end
	return pieces
end

local function hang(model: Model, holder: Instance, wind: (row: number) -> Vector3, t: number, open: number)
	local torso = model:FindFirstChild("UpperTorso") :: BasePart?
	if not torso then
		return
	end
	local frame = torso.CFrame
	local isLoose = not model:IsDescendantOf(workspace) -- there no weld moves anything: portraits and dolls being dressed
	for s, strip in STRIPS do
		local from = Vector3.new(strip.X * (1 + 0.1 * open), TOP, strip.Z)
		local yaw = CFrame.Angles(0, math.rad(strip.Yaw * (1 - 0.8 * open)), 0)
		for row = 1, ROWS do
			local plate = holder:FindFirstChild(nameOf(s, row)) :: BasePart?
			if not plate then
				return
			end
			local blows = wind(row) + BREEZE * (0.6 + 0.4 * math.sin(t * 1.2 + row))
			local speed = blows.Magnitude
			local flutter = math.min(1, speed / FAST) * (1 - 0.6 * math.clamp((speed - FAST) / 50, 0, 1))
			local way = frame:VectorToObjectSpace((Vector3.new(0, -WEIGHT, 0) + blows).Unit)
			local wave = math.sin(t * (6 + speed * 0.12) - row * 1.1 + s * 0.9)
			way += Vector3.new(
				math.sin(math.rad(strip.Side)) + strip.X * 1.5 * open,
				0.35 * open * row / ROWS + wave * 0.06 * flutter,
				wave * 0.13 * flutter * row * 0.5 + 0.1 * open
			)
			-- Never through his back.
			way = Vector3.new(way.X, way.Y, math.max(way.Z, BACK)).Unit
			local long = plate.Size.Y
			local face = yaw.RightVector
			local across = face - way * way:Dot(face)
			across = if across.Magnitude > 0.05 then across.Unit else Vector3.zAxis
			local weld = plate:FindFirstChildOfClass("Weld")
			if weld then
				weld.C0 = CFrame.fromMatrix(from + way * long / 2, across, -way, across:Cross(-way))
				if isLoose then
					plate.CFrame = frame * weld.C0
					local lining = holder:FindFirstChild(`Lining{s}x{row}`)
					if lining and lining:IsA("BasePart") then
						lining.CFrame = plate.CFrame * INSIDE
					end
					local seam = if row == ROWS then holder:FindFirstChild("Hem" .. s) else nil
					if seam and seam:IsA("BasePart") then
						seam.CFrame = plate.CFrame * SEAM
					end
				end
			end
			from += way * long * 0.95
		end
	end
end

local function openOf(model: Model): number
	local open = model:GetAttribute("Open")
	return if type(open) == "number" then open else 0
end

local function holderOf(model: Model): Instance
	return model:FindFirstChild("Clothes") or model
end

-- For copies in scenes: with this wind, at this time.
function Cape.lay(model: Model, wind: Vector3, t: number, open: number?)
	hang(model, holderOf(model), function()
		return wind
	end, t, open or openOf(model))
end

function Cape.wear(model: Model, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local holder = holderOf(model)
	local winds: { Vector3 } = table.create(ROWS, Vector3.zero)
	local now, due = 0, 0
	maid:Connect(RunService.Heartbeat, function(dt: number)
		now += dt
		local speed = root.AssemblyLinearVelocity
		local wind = if speed.Magnitude < BLINKS then -speed else Vector3.zero
		winds[1] = winds[1]:Lerp(wind, 1 - math.exp(-PULL * dt))
		for row = 2, ROWS do
			winds[row] = winds[row]:Lerp(winds[row - 1], 1 - math.exp(-dt / LAG))
		end
		-- Far away a few pictures a second are enough.
		local rate = Quality.at(root.Position)
		if now < due then
			return
		end
		due = now + (if rate > 0.6 then 0 elseif rate > 0 then 1 / 20 else 1 / 5)
		hang(model, holder, function(row)
			return winds[row]
		end, now, openOf(model))
	end)
end

return Cape
