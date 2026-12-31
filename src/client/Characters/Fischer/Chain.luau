--!strict
--[[
	Chain: what the Rook hangs on. While it is out, the piece on the handle is gone from his hand and flies at the far end;
	between the two, links. One place function draws every way it can go: round him, out and back, or fast to somebody.
]]

local ClientTypes = require("../../ClientTypes")
local Hands = require("../../Moves/Hands")
local Pool = require("../../Fx/Pool")
local Weapons = require("./Weapons")

type Cue = ClientTypes.Cue

local LINKS = 24
local LINK = 0.62 -- of the way from one to the next that a link fills; every second one lies on its side
local LEAST = 0.32 -- studs, for a short chain
local IRON = Color3.fromRGB(104, 112, 122)
local TALL = 2.5 -- studs: the piece in flight is larger than on the handle, to be seen from where the camera is

local Chain = {}

-- The piece at the end of the handle, in his hand: there or not.
local function onHandle(cue: Cue, isThere: boolean)
	local held = (cue.Body.Costume :: any).RightRook
	local shown = isThere and cue.Body.Model:GetAttribute("Style") == "Rook"
	for _, part in if held then held:GetDescendants() else {} do
		if part:IsA("BasePart") and part.Name == Weapons.Head then
			part.Transparency = if shown then 0 else 1
		end
	end
end

-- For so many frames the Rook is where place(frame) says. sag: how far the chain hangs through, in studs.
function Chain.out(cue: Cue, frames: number, place: (frame: number) -> Vector3, sag: number?)
	local hand = Hands.limb(cue.Body, "RightHand")
	local piece = Weapons.head(TALL)
	for _, part in piece:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	piece.Parent = workspace:FindFirstChild("Effects")
	local links: { BasePart } = {}
	for i = 1, LINKS do
		links[i] = Pool.take("Block", Vector3.one * 0.1, Pool.Away, { Color = IRON, Material = Enum.Material.Metal })
	end
	onHandle(cue, false)
	local isOver = false
	local function over()
		if isOver then
			return
		end
		isOver = true
		piece:Destroy()
		for _, link in links do
			Pool.give(link)
		end
		onHandle(cue, true)
	end
	local stop = Hands.draw(cue.Body, frames, function(frame)
		if isOver then
			return
		end
		local from = (hand.CFrame * Weapons.Grip).Position
		local to = place(frame)
		local way = to - from
		if way.Magnitude < 0.2 then
			way = Vector3.new(0, 0, -0.2)
		end
		local hangs = (sag or 0) * math.min(1, way.Magnitude / 12)
		local last = from
		for i, link in links do
			local share = i / LINKS
			local at = from + way * share - Vector3.new(0, 4 * hangs * share * (1 - share), 0)
			local long = math.max(LEAST, (at - last).Magnitude * (1 + LINK) / 1.3)
			local isFlat = i % 2 == 0
			link.Size = Vector3.new(if isFlat then 0.3 else 0.1, if isFlat then 0.1 else 0.3, long)
			if (at - last).Magnitude > 0.01 then
				link.CFrame = CFrame.lookAt((at + last) / 2, at)
			end
			last = at
		end
		-- Its foot towards him, its battlements first.
		piece:PivotTo(CFrame.lookAt(to - way.Unit * TALL * 0.4, to + way) * CFrame.Angles(-math.pi / 2, 0, 0))
	end, over)
	cue.Maid:Add(stop)
	cue.Maid:Add(over)
end

return Chain
