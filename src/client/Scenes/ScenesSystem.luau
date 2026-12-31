--!strict
--[[
	ScenesSystem: brings the messages about cutscenes and domains to ScenePlayer and Interior, and steps them.
	Holding jump skips a scene that no other player has to watch.
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Bodies = require("../Bodies")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local DomainWatch = require("./DomainWatch")
local Events = require("../Events")
local Interior = require("./Interior")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local OwnMail = require("../Control/OwnMail")
local ScenePlayer = require("./ScenePlayer")
local Shelf = require("./Shelf")
local Vitals = require("../Vitals")

local HOLD = Config.Fight.Scenes.SkipHoldSeconds

local heldFor = 0
local fingers = 0

local stopped: { [number]: boolean } = {} -- one can be over before we have the body it was for

local on: { [string]: (any) -> () } = {
	Play = function(message)
		if not stopped[message.Scene] then
			ScenePlayer.play(message)
		end
	end,
	Stop = function(message)
		stopped[message.Scene] = true
		ScenePlayer.stop(message.Scene)
	end,
	Domain = function(message)
		Interior.opened(message)
		if ScenePlayer.slot() ~= message.Slot then
			Interior.live(message) -- no scene that would take us there at its own moment
		end
	end,
	DomainShow = Interior.show,
	DomainLeft = Interior.leaveAll,
	DomainEnd = Interior.ended,
	Clash = function(message)
		local characters = {}
		local own = Bodies.mine()
		for i, id in message.Fighters do
			local body = Bodies.get(id)
			characters[i] = if body then body.Character.Id else "Gotham"
		end
		if own and table.find(message.Fighters, own.Id) then
			Interior.clash(message.Slot, characters, message.Seam, message.EndsAt)
			if not ScenePlayer.isPlaying() then
				Interior.enterClash(message.Slot)
			end
		else
			Interior.clashShell(message.Slot, characters, message.Shell, message.Seam)
		end
	end,
}

-- What the next scene needs is made while there is time: G is ready, or somebody nearby is opening a domain.
local function shelve()
	local owner, scene = ScenePlayer.coming()
	local vitals = Vitals.read()
	if not owner and (vitals.Awaken.Ready or vitals.Awaken.DomainReady) then
		owner = vitals.Character
		scene = if vitals.Awaken.Ready then "Awakening" else "Domain"
	end
	Shelf.prepare(owner, scene)
end

local function skip(dt: number)
	local holds = UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)
		or fingers > 0
	if not holds or not ScenePlayer.canSkip() then
		heldFor = 0
		return
	end
	local before = heldFor
	heldFor += dt
	if before < HOLD and heldFor >= HOLD then
		Net.ask("Ask", { Name = "SkipScene" })
	end
end

return {
	Needs = { "ControlSystem", "MovesSystem" },
	init = function()
		Net.listen("Scene", function(message: any)
			local handler = on[message.Kind]
			if handler and message.Kind == "Play" and message.Fighter then
				OwnMail.hold(message.Fighter, function()
					handler(message)
				end)
			elseif handler then
				handler(message)
			end
		end)
		UserInputService.TouchStarted:Connect(function()
			fingers += 1
		end)
		UserInputService.TouchEnded:Connect(function()
			fingers = math.max(0, fingers - 1)
		end)
		-- A new body, or none: whatever was running is not ours any more.
		Events.LocalBodyChanged:Connect(function()
			ScenePlayer.stopAll()
			Interior.leaveAll()
		end)
	end,
	start = function()
		RunService:BindToRenderStep("Scenes", Enum.RenderPriority.Camera.Value + 1, function(dt)
			skip(dt)
			ScenePlayer.step()
			shelve()
		end)
		RunService.Heartbeat:Connect(ScenePlayer.watchdog)
		RunService.Heartbeat:Connect(DomainWatch.step)
	end,
}
