--!strict
--[[
	CueSystem: what one sees and hears when something on the map answers: bells, secrets, the crooked rook, the pendulum,
	the Express, a pawn picked up. Owner: MAP. The server decides that it happened (channel "World", Kind "Cue").
]]

local RunService = game:GetService("RunService")

local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Carried = require("./Carried")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local LastPage = require("./LastPage")
local MapVoice = require("./MapVoice")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Sounds = require("../Sound/Sounds")

local EXPRESS = Config.Place.Express
local BRASS = Build.rgb(Config.Art.Colors.Brass)
local IVORY = Build.rgb(Config.Art.Colors.Ivory)
local BELLS = 2 -- times the tram rings
local UP = CFrame.Angles(math.pi / 2, 0, 0)

local function mine(id: number?): boolean
	local body = Bodies.mine()
	return body ~= nil and body.Id == id
end

local cues: { [string]: (any) -> () } = {
	-- Only the finder hears of it. What it earns is shown by the interface (toast "Secret").
	Secret = function()
		local body = Bodies.mine()
		if body then
			local at = body.Root.Position
			Sounds.play("TaDa", body.Root, { Group = "World" })
			MapVoice.once("Shimmer", body.Root)
			Fx.squares(CFrame.new(at) * UP, 22, 20, BRASS)
			Fx.squares(CFrame.new(at) * UP, 12, 26, IVORY)
			Fx.ring(CFrame.new(at) * UP, 12, 0.5, BRASS)
		end
	end,
	Sock = function()
		local body = Bodies.mine()
		if body then
			Sounds.play("TaDa", body.Root, { Group = "World" })
			MapVoice.once("Shimmer", body.Root)
			Fx.squares(CFrame.new(body.Root.Position) * UP, 14, 18, Build.rgb(Config.Art.Colors.Flag))
			Events.Said:Fire(nil, "The other sock! It will want to go back in its drawer.", 4)
		end
	end,
	LastPage = function(data)
		LastPage.open(data.At)
	end,
	TowerBell = function(data)
		MapVoice.once("TowerBell", data.At)
		Camera.shake("Medium", data.At, false)
		Fx.ring(CFrame.new(data.At) * UP, 40, 0.7, BRASS)
	end,
	RookKnock = function(data)
		-- Every knock a little higher: one hears that it is going somewhere.
		Sounds.play("WoodFall", data.At, { Pitch = 1 + data.Count * 0.16, Group = "World" })
		Fx.dust(data.At, 1.5 + data.Count * 0.5)
	end,
	Rooks = function(data)
		Sounds.play("BoardGroan", data.At, { Group = "World" })
		Camera.shake("Medium", data.At, false)
		Fx.dust(data.At, 5)
	end,
	Pendulum = function(data)
		Sounds.play("HitHeavy", data.At, { Group = "World", Pitch = 0.8 })
		Camera.shake("Medium", data.At, mine(data.Fighter))
		Fx.star(data.At, 5, BRASS)
	end,
	ExpressHit = function(data)
		Sounds.play("SceneImpact", data.At, { Group = "Fight" })
		Camera.shake("Heavy", data.At, mine(data.Fighter))
		Fx.star(data.At, 9, IVORY)
		Fx.debris(data.At, 8, 22, IVORY)
	end,
	-- At the point of its line that is nearest to us.
	ExpressBell = function()
		local eye = workspace.CurrentCamera.CFrame.Position
		local at = Vector3.new(EXPRESS.X, 6, math.clamp(eye.Z, EXPRESS.FromZ, EXPRESS.ToZ))
		for i = 0, BELLS - 1 do
			task.delay(i * 0.9, MapVoice.once, "TramBell", at)
		end
	end,
}

return {
	Needs = { "BodiesSystem" },
	start = function()
		Net.listen("World", function(message: any)
			if message.Kind == "Throwable" then
				Carried.heard(message)
			elseif message.Kind == "Cue" and cues[message.Name] then
				cues[message.Name](message.Data)
			end
		end)
		RunService.RenderStepped:Connect(Carried.step)
	end,
}
