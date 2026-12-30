--!strict
--[[
	Cosmetics: shows a K.O. effect or a trail on a figure that only stands there, for the Pawn Shop. Owner: MODES.
	In the game itself CosmeticsSystem shows them, on the bodies the server has marked.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Endings = require("@self/Endings")
local Knockouts = require("../Moves/Knockouts")
local Pieces = require("../Model/Pieces")
local RunService = game:GetService("RunService")
local Trails = require("@self/Trails")

type Body = ClientTypes.Body

local MAPLE = Build.rgb(Config.Art.Colors.Maple)
local HEIGHT = 5
local BESIDE = CFrame.new(-4, 0, -0.5) * CFrame.Angles(0, math.rad(140), 0) -- of whoever wins: falls away from them and from the buyer
local WAIT = 0.35 -- the piece stands there first
local AROUND = Vector3.new(3.4, 0, 2.2) -- half the size of the round a trail is walked in
local WALK_SPEED = 9 -- studs per second

local Cosmetics = {}

local function floorUnder(body: Body): CFrame
	return body.Root.CFrame * CFrame.new(0, -body.Root.Size.Y / 2 - body.Humanoid.HipHeight, 0)
end

local function knockout(body: Body, id: string): () -> ()
	local foot = floorUnder(body) * BESIDE
	local color = Build.rgb(body.Character.Colors.Main)
	local piece = Pieces.piece("Pawn", HEIGHT, { Color = MAPLE, Trim = color })
	piece.Parent = workspace:FindFirstChild("Effects")
	piece:PivotTo(foot)
	local plan = { Piece = piece, Foot = foot, Height = HEIGHT, Color = color, By = body }
	local begins = task.delay(WAIT, Endings[id] or Knockouts.topple, plan)
	return function()
		if coroutine.status(begins) == "suspended" then
			task.cancel(begins)
			piece:Destroy()
		end
	end
end

-- Somebody who isn't there walks around the figure.
local function trail(body: Body, id: string): () -> ()
	local walked, count = 0, 0
	local middle = floorUnder(body)
	local turnPerStud = 1 / ((AROUND.X + AROUND.Z) / 2)
	local connection = RunService.RenderStepped:Connect(function(dt: number)
		walked += dt * WALK_SPEED
		if walked < Trails.apart(id) then
			return
		end
		walked -= Trails.apart(id)
		count += 1
		local angle = count * Trails.apart(id) * turnPerStud
		local at = Vector3.new(math.cos(angle) * AROUND.X, 0, math.sin(angle) * AROUND.Z)
		local way = Vector3.new(-math.sin(angle) * AROUND.X, 0, math.cos(angle) * AROUND.Z)
		Trails.mark(id, middle * CFrame.lookAt(at, at + way), count, body)
	end)
	return function()
		connection:Disconnect()
	end
end

-- kind: "KnockoutEffect" or "WalkTrail". Returns what ends it, or nil if there is nothing to see.
function Cosmetics.preview(body: Body, kind: string, id: string): (() -> ())?
	if kind == "KnockoutEffect" then
		return knockout(body, id)
	elseif kind == "WalkTrail" and Trails.has(id) then
		return trail(body, id)
	end
	return nil
end

return Cosmetics
