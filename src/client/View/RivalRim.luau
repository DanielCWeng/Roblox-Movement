--!strict
--[[
	RivalRim: a thin light line round the one I am fighting, so that my eye finds them again after every blow, in a crowd and
	in front of any wall. One Highlight and never more; Roblox leaves it out by itself on weak devices, and we do on Low.
	Numbers: Config.Art.ClearView.Rim.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../Scenes/Doubles")
local Quality = require("../Fx/Quality")
local Rivals = require("../Moves/Rivals")

type Body = ClientTypes.Body

local Rules = Config.Art.ClearView.Rim

local RivalRim = {}

local line: Highlight? = nil
local around: Body? = nil
local shown = 0 -- 0 to 1

local function make(): Highlight
	local made = Instance.new("Highlight")
	made.Name = "RivalRim"
	made.FillTransparency = 1
	made.OutlineColor = Build.rgb(Config.Art.Colors.Ivory)
	made.DepthMode = Enum.HighlightDepthMode.Occluded -- never through a wall
	made.Enabled = false
	made.Parent = workspace
	return made
end

-- Nobody who has made themselves unseen is given away.
local function maySee(body: Body): boolean
	return body.Model:GetAttribute("Hidden") ~= true
		and body.Model.Parent ~= nil
		and not Doubles.isCovered(body)
		and ((body.Model:GetAttribute("Health") :: number?) or 1) > 0
end

function RivalRim.step(dt: number, active: boolean)
	local rival = if active and Quality.level() ~= "Low" then Rivals.mine() else nil
	if rival and not maySee(rival) then
		rival, shown = nil, 0
	end
	if rival and rival ~= around then
		around, shown = rival, 0
	end
	shown = math.clamp(shown + (if rival then dt else -dt) / Rules.FadeSeconds, 0, 1)
	local rim = line or make()
	line = rim
	rim.Enabled = shown > 0
	if shown > 0 and around then
		rim.Adornee = around.Model
		rim.OutlineTransparency = 1 - Rules.Opacity * shown
	else
		rim.Adornee, around = nil, nil
	end
end

return RivalRim
