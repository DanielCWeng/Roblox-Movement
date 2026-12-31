--[[
	The interface as it runs: every button does something, a gamepad gets everywhere, a finger reaches everything, and what
	it works out from the character files is right.
]]

local Devices = require("../../tools/viewer/lib/Devices")
local Gui = require("../../tools/viewer/lib/Gui")
local Instances = require("../../tools/viewer/lib/Instances")
local Navigation = require("../../tools/viewer/lib/Navigation")
local Scenes = require("../screens/Scenes")
local Stage = require("../../tools/viewer/lib/Stage")
local Visit = require("../screens/Visit")

local FRAME = 1 / 60
local WAYS = { "DPadUp", "DPadDown", "DPadLeft", "DPadRight" }
-- Scenes with buttons on them that aren't part of the fight.
local PRESSED = {
	"KnockoutCard",
	"DuelCard",
	"DuelAsked",
	"DuelResult",
	"Watch",
	"LessonOffer",
	"LessonStep",
	"ProblemProfile",
	"Menu",
	"Characters",
	"Players",
	"Settings",
	"Titles",
	"Boards",
	"PrivateServer",
	"Moves",
	"MovesCombos",
	"Shop",
	"EmoteWheel",
	"Emotes",
	"Training",
	"ComboTry",
}
local AGAIN = 0.1 -- a scene that has been looked at already
local ANSWERED = 0.15 -- seconds until a press has shown

local function sceneCalled(name: string): any
	for _, scene in Scenes do
		if scene.Name == name then
			return scene
		end
	end
	error(`no scene called {name}`)
end

return function(T: any)
	local function visiting(device: string): any
		local stage = Stage.new({ screen = Devices(device), set = { "Place.Empty=true" } })
		return Visit.new(stage, stage:player())
	end

	local function gui(visit: any): any
		return visit.Player.client.player:FindFirstChildOfClass("PlayerGui")
	end

	-- What one can press now, without the fight buttons and the three at the top right.
	local function buttons(visit: any, forGamepad: boolean): { any }
		local found = {}
		for _, layer in gui(visit):GetChildren() do
			if
				layer.ClassName ~= "ScreenGui"
				or not layer.Enabled
				or layer.Name == "Touch"
				or layer.Name == "Corner"
			then
				continue
			end
			Instances.eachDescendant(layer, function(d)
				if d:IsA("GuiButton") and d.Active ~= false and (d.Selectable or not forGamepad) then
					local node = Gui.nodeOf(d)
					local shown, up = node ~= nil and node.w > 0, d
					while shown and up:IsA("GuiObject") do
						shown = up.Visible
						up = up.Parent
					end
					if shown then
						table.insert(found, d)
					end
				end
			end)
		end
		return found
	end

	-- Pressing what is chosen already may do nothing.
	local function isChosen(button: any): boolean
		local mark = button:FindFirstChild("Inner", true) or button:FindFirstChild("Mark")
		return mark ~= nil and mark.Visible
	end

	-- Everything one could notice, as one text.
	local function fingerprint(visit: any): string
		local parts = {}
		for _, layer in gui(visit):GetChildren() do
			table.insert(parts, `{layer.Name} {layer.ClassName ~= "ScreenGui" or layer.Enabled}`)
		end
		Instances.eachDescendant(gui(visit), function(d)
			if d:IsA("GuiObject") and d.Visible then
				local color, place = d.BackgroundColor3, d.Position
				table.insert(
					parts,
					string.format(
						"%s %.2f %.2f %.2f %.2f",
						d.Name,
						color.R + color.G * 3 + color.B * 7,
						place.X.Scale,
						place.Y.Scale,
						d.Size.X.Scale
					)
				)
				if d:IsA("TextLabel") then
					table.insert(parts, d.Text)
				end
			end
		end)
		return table.concat(parts, "\n")
	end

	T.describe("every button does something", function()
		local visit = visiting("1280x720")
		local asked = 0
		visit:run(function(game)
			local real = game.ClientState.ask
			game.ClientState.ask = function(...)
				asked += 1
				real(...)
			end
			local function count()
				asked += 1
			end
			game.Settings.Changed:Connect(count)
			game.Notice.Said:Connect(count) -- the reason why not
		end)
		for _, name in PRESSED do
			T.it(name, function()
				local scene = sceneCalled(name)
				visit:show(scene)
				local names, seen = {}, {}
				for _, button in buttons(visit, false) do
					if not seen[button.Name] and not isChosen(button) then
						seen[button.Name] = true
						table.insert(names, button.Name)
					end
				end
				T.truthy(#names > 0, "no buttons")
				local dead = {}
				for i, wanted in names do
					if i > 1 then
						visit:show(scene, AGAIN)
					end
					for _, button in buttons(visit, false) do
						if button.Name == wanted then
							local before, count = fingerprint(visit), asked
							visit:run(function()
								Instances.fire(button, "Activated", nil, 1)
							end)
							visit.Stage:advance(ANSWERED)
							if asked == count and fingerprint(visit) == before then
								table.insert(dead, wanted)
							end
							break
						end
					end
				end
				T.eq(table.concat(dead, ", "), "", "dead")
				T.eq(visit.Player.client.errors, 0, "script errors")
			end)
		end
	end)

	T.describe("a gamepad alone gets everywhere", function()
		local visit = visiting("tv")
		for _, name in PRESSED do
			T.it(name, function()
				visit:show(sceneCalled(name))
				visit.Stage:advance(2 * FRAME)
				local client = visit.Player.client
				local start = client:service("GuiService").SelectedObject
				local all = buttons(visit, true)
				if not start then
					-- A card that comes during a fight: its keys are printed on it.
					for _, button in all do
						T.truthy(button:FindFirstChild("Key", true), `{button.Name} has no key`)
					end
					return
				end
				local reached, waiting = { [start] = true }, { start }
				while #waiting > 0 do
					local from = table.remove(waiting) :: any
					for _, way in WAYS do
						local to = Navigation.next(client, from, way)
						if to and not reached[to] then
							reached[to] = true
							table.insert(waiting, to)
						end
					end
				end
				local missed = {}
				for _, button in all do
					if not reached[button] then
						table.insert(missed, button.Name)
					end
				end
				T.eq(table.concat(missed, ", "), "", "out of reach")
			end)
		end
		T.it("opens the menu, walks to a page and comes back out", function()
			visit:show({ Do = function() end })
			local client = visit.Player.client
			local function press(key: string)
				client:input(key, true)
				visit.Stage:advance(3 * FRAME)
				client:input(key, false)
				visit.Stage:advance(0.2)
			end
			local pages = visit.Game.Pages
			press("DPadLeft")
			T.eq(pages.top(), "Menu")
			press("DPadRight")
			press("ButtonA")
			T.truthy(pages.top() ~= "Menu" and pages.top() ~= nil, `still at {pages.top()}`)
			press("ButtonB")
			T.eq(pages.top(), "Menu")
			press("ButtonB")
			T.eq(pages.top(), nil)
			T.eq(client:service("GuiService").SelectedObject, nil)
		end)
	end)

	T.describe("on a phone", function()
		local visit = visiting("phone")
		T.it("a finger opens the menu, a page, and closes it", function()
			visit:show({ Do = function() end })
			for _, step in
				{ { "OpenMenu", "Menu" }, { "MenuSettings", "Settings" }, { "Back", "Menu" }, { "Close", nil } }
			do
				visit:click(step[1])
				visit.Stage:advance(0.4)
				T.eq(visit.Game.Pages.top(), step[2], step[1])
			end
		end)
		T.it("a dragged button stays where it was let go", function()
			visit:show(sceneCalled("MoveButtons"))
			local client = visit.Player.client
			local button
			Instances.eachDescendant(gui(visit), function(d)
				if d.Name == "M1" and d:IsA("GuiButton") and d.AbsoluteSize.X > 0 then
					button = d
				end
			end)
			local from = Gui.centerOf(button)
			local places
			visit:run(function(game)
				places = game.Settings.get
			end)
			T.eq(next(places("ButtonPlaces")), nil)
			client:input("Touch", true, from)
			visit.Stage:advance(2 * FRAME)
			client:input("Touch", false, from)
			visit.Stage:advance(2 * FRAME)
			T.truthy(places("ButtonPlaces").M1, "not saved")
			visit:click("All back")
			visit.Stage:advance(0.3)
			T.eq(next(places("ButtonPlaces")), nil)
		end)
	end)

	T.describe("on the map", function()
		local visit = visiting("1280x720")
		local hands = visit.Stage:module(visit.Player, "World.Hands")
		local function use(kind: string, attributes: { [string]: any })
			local answer = hands.answer(kind)
			visit:run(function(game)
				answer({
					GetAttribute = function(_, name)
						return attributes[name]
					end,
				})
			end)
			visit.Stage:advance(0.6)
			return visit.Game.Pages.top()
		end
		T.it("a bust opens the characters at whoever it shows", function()
			visit:show({ Do = function() end })
			T.eq(use("Bust", { Character = "Magnus" }), "Characters")
			local names = {}
			Instances.eachDescendant(gui(visit), function(d)
				if d:IsA("TextLabel") and d.AbsoluteSize.X > 0 then
					names[d.Text] = true
				end
			end)
			local character = visit.Stage:module(visit.Player, "Shared.Characters").get("Magnus")
			T.truthy(names[character.Name.Parody], "another name on the card")
		end)
		T.it("the board of a bay opens the training", function()
			visit:show({ Do = function() end })
			T.eq(use("Bay", { Bay = 1 }), "Training")
		end)
	end)

	T.describe("the figures in the booth", function()
		T.it("have their costume's pieces at hand, for poses and emotes that need them", function()
			local visit = visiting("laptop")
			visit.Stage:advance(0.5)
			local costumes = visit.Stage:module(visit.Player, "Model.Costumes")
			local player = visit.Stage:module(visit.Player, "Moves.MovePlayer")
			local figure = costumes.mannequin("Fischer")
			figure.Parent = visit.Player.client.game:GetService("Workspace")
			local body = player.figure(figure, "Fischer")
			T.truthy(body.Costume.Jacket, "no jacket to take off")
			local stop = player.emote(body, "Portrait")
			visit.Stage:advance(0.5)
			T.eq(
				body.Costume.Jacket:FindFirstChildWhichIsA("BasePart", true).Transparency,
				1,
				"he sits there in his shirt"
			)
			stop()
			T.eq(body.Costume.Jacket:FindFirstChildWhichIsA("BasePart", true).Transparency, 0, "and has it back on")
		end)
	end)

	T.describe("worked out from the character files", function()
		local visit = visiting("1280x720")
		local function find(name: string): any
			return visit.Stage:module(visit.Player, name)
		end
		local characters, facts, route, combos =
			find("Shared.Characters"), find("Shared.MoveFacts"), find("Shared.Route"), find("Shared.Combos")
		for _, character in characters.all() do
			T.it(`{character.Id}: five skills in both kits, each with a name and something to say`, function()
				for _, awakened in { false, true } do
					local skills = facts.skills(character, awakened)
					T.eq(#skills, 5)
					for _, skill in skills do
						T.truthy(skill.Name ~= "" and skill.Hint ~= "", skill.Id)
					end
				end
				T.truthy(facts.punches(character).Damage > 0)
			end)
			T.it(`{character.Id}: every combo can be walked to its end`, function()
				for _, combo in combos[character.Id] do
					local walk = route.new(combo.Steps, character.Moves)
					for i, step in combo.Steps do
						local id = string.gsub(step, "^P(%d)$", "M1_%1")
						route.blow(walk, id, true, i * 0.5)
						T.eq(walk.Done, i, `{combo.Name}, step {i}`)
					end
					T.truthy(walk.Finished, combo.Name)
				end
			end)
		end
		T.it("a combo breaks at the step where it broke", function()
			local moves = characters.get("Gotham").Moves
			local walk = route.new({ "P1", "P2", "P3", "KnightFork", "P4" }, moves)
			route.blow(walk, "M1_1", true, 1)
			route.blow(walk, "M1_2", true, 1.3)
			route.blow(walk, "M1_2", true, 1.3)
			T.eq(walk.Done, 2, "the same step again is its second hit")
			route.blow(walk, "TheRook", true, 1.6)
			T.eq(walk.Broke, 3)
			T.eq(walk.Done, 0)
			route.blow(walk, "M1_1", true, 2)
			T.eq(walk.Broke, nil)
			route.wait(walk, 9)
			T.eq(walk.Broke, 2, "waited too long")
			route.blow(walk, "M1_1", true, 10)
			route.blow(walk, "M1_2", false, 10.3)
			T.eq(walk.Broke, 2, "blocked")
		end)
	end)
end
