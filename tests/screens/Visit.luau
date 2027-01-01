--[[
	Visit: a running game in which one screen after another can be brought up. Each scene of Scenes.luau starts from the
	same quiet state: standing in town, no menu, nothing special.
]]

local Fake = require("./Fake")

local Visit = {}
Visit.__index = Visit

function Visit.new(stage: any, player: any)
	local function find(name: string)
		return stage:module(player, name)
	end
	local self = setmetatable({
		Stage = stage,
		Player = player,
		Game = {
			ClientState = find("Modes.ClientState"),
			Settings = find("Modes.Settings"),
			Events = find("Client.Events"),
			Vitals = find("Client.Vitals"),
			Bodies = find("Client.Bodies"),
			Input = find("Control.Input"),
			Pages = find("Kit.Pages"),
			Look = find("Kit.Look"),
			Now = find("Shared.Now"),
			Notice = find("Shared.Notice"),
			Practice = find("Shared.Practice"),
			Routes = find("Core.Routes"),
			LessonPlan = find("Core.LessonPlan"),
			Characters = find("Shared.Characters"),
			Workspace = player.client:service("Workspace"),
			Players = player.client:service("Players"),
		},
	}, Visit)
	self.RealRead = self.Game.Vitals.read
	self.Game.RealPhase = self.Game.Now.phase
	return self
end

-- Runs something on the client, as its own scripts would.
function Visit:run(fn: (game: any) -> ())
	self.Player.client.scheduler:spawn(fn, self.Game)
end

function Visit:now(): number
	local now
	self:run(function(game)
		now = game.Workspace:GetServerTimeNow()
	end)
	return now
end

function Visit:reset()
	self:run(function(game)
		local own = game.Players.LocalPlayer
		game.Pages.close()
		game.Vitals.read = self.RealRead
		local state = game.ClientState.State
		state.Phase = "Playing"
		state.Profile = Fake.profile()
		state.ProfileSafe = true
		state.Players = Fake.players(own.UserId, own.DisplayName)
		state.Tasks = Fake.Tasks
		state.Boards = Fake.boards()
		state.Requests = {}
		state.Training = {}
		state.FreeAt, state.Closing, state.Muted, state.Nearby = 0, nil, {}, {}
		state.Knockout, state.Duel, state.Tutorial, state.Watching, state.PrivateServer = nil, nil, nil, nil, nil
		for _, field in { "Phase", "Profile", "Players", "Tasks", "Boards", "Requests", "Training", "Knockout", "Duel" } do
			game.ClientState.Changed:Fire(field)
		end
		for _, field in { "Tutorial", "Watching", "PrivateServer", "ProfileSafe" } do
			game.ClientState.Changed:Fire(field)
		end
		game.Events.LetterboxChanged:Fire(false)
	end)
end

function Visit:set(field: string, value: any)
	self:run(function(game)
		game.ClientState.State[field] = value
		game.ClientState.Changed:Fire(field)
	end)
end

-- Presses a button of the interface by its name, with what this device has: a finger, a mouse, or A on a gamepad.
function Visit:click(name: string)
	local client = self.Player.client
	if not client.screen.gamepad then
		self.Player:tap(name)
		return
	end
	client:service("GuiService").SelectedObject = self.Player:button(name)
	self.Player:press("ButtonA")
end

function Visit:vitals(change: { [string]: any }?)
	self:run(function(game)
		game.Vitals.read = function()
			return Fake.vitals(self.RealRead(), change)
		end
	end)
end

-- wait: for how long, instead of what the scene asks for to look its best.
function Visit:show(scene: any, wait: number?)
	if self.Undo then
		self.Undo(self)
	end
	self.Undo = scene.Undo
	self:reset()
	-- Toasts and subtitles of the scene before run out.
	self.Stage:advance(if self.Noisy then 7 elseif wait then 0.05 else 0.3)
	self.Noisy = scene.Noisy
	scene.Do(self)
	self.Stage:advance(wait or scene.Wait or 0.7)
end

return Visit
