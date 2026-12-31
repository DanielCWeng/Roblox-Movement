--[[
	Checks that the viewer's stand-in for Roblox behaves as Roblox documents it, and that the game itself runs in it
	without script errors. From the repo root:  lune run tools/viewer/tests/run
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local T = require("../../../tests/T")
local Gui = require("../lib/Gui")
local Instances = require("../lib/Instances")
local Parts = require("../lib/Parts")
local Rig = require("../lib/Rig")
local ScreenCheck = require("../lib/ScreenCheck")
local Smoke = require("../lib/Smoke")
local Types = require("../lib/Types")
local World = require("../lib/World")

local Vector3, CFrame, UDim2 = roblox.Vector3, roblox.CFrame, roblox.UDim2
local Color3, Enum = roblox.Color3, roblox.Enum

-- A world with nothing in it but a floor whose top is at height 0.
local function empty(options: any?): any
	local world = World.new(options or { ping = 0 })
	local floor = world.server.Instance.new("Part")
	floor.Name, floor.Anchored = "Floor", true
	floor.Size, floor.CFrame = Vector3.new(400, 2, 400), CFrame.new(0, -1, 0)
	floor.Parent = world.server:service("Workspace")
	local starter = world.server:service("StarterPlayer")
	for _, name in { "StarterPlayerScripts", "StarterCharacterScripts" } do
		Instances.create(world.server, name).Parent = starter
	end
	return world
end

local function joined(options: any?, names: { string }): (any, { any })
	local world = empty(options)
	world:start()
	local clients = {}
	for _, name in names do
		table.insert(clients, world:join({ name = name }))
	end
	world:advance(1)
	for i, c in clients do
		-- Side by side, facing -Z, well apart.
		for _, machine in { c, world.server } do
			local character = if machine == c then c.player.Character else c.serverPlayer.Character
			Parts.move(character.HumanoidRootPart, CFrame.new(i * 20, 3, 0))
			Parts.assembly(character.HumanoidRootPart).velocity = Vector3.zero
		end
	end
	world:advance(1)
	return world, clients
end

T.describe("task", function()
	T.it("resumes in the engine's order: spawn now, defer at the end, delay when due", function()
		local world = empty()
		local order, waited = {}, nil
		local task = world.server.scheduler.library
		world.server.scheduler:spawn(function()
			task.defer(function()
				table.insert(order, "defer")
			end)
			task.delay(0.1, function()
				table.insert(order, "delay")
			end)
			task.spawn(function()
				table.insert(order, "spawn")
			end)
			table.insert(order, "body")
			waited = task.wait(0.5)
		end)
		world:advance(1)
		T.eq(table.concat(order, " "), "spawn body defer delay")
		T.near(waited, 0.5, 1 / 59)
	end)
	T.it("connections fire newest first and stop after Disconnect", function()
		local world = empty()
		local part = world.server.Instance.new("Part")
		local order = {}
		part.ChildAdded:Connect(function()
			table.insert(order, "first")
		end)
		local second = part.ChildAdded:Connect(function()
			table.insert(order, "second")
		end)
		world.server.Instance.new("Attachment", part)
		second:Disconnect()
		world.server.Instance.new("Attachment", part)
		T.eq(table.concat(order, " "), "second first first")
	end)
end)

T.describe("tween", function()
	T.it("reaches the easing curve's value half-way and fires Completed", function()
		local world = empty()
		local part = world.server.Instance.new("Part")
		part.Anchored, part.Position, part.Parent = true, Vector3.zero, world.server:service("Workspace")
		local tween = world.server:service("TweenService"):Create(
			part,
			Types.TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = Vector3.new(10, 0, 0) }
		)
		local state
		tween.Completed:Connect(function(s)
			state = s
		end)
		tween:Play()
		world:advance(0.5)
		T.near(part.Position.X, 7.5, 0.35)
		world:advance(0.6)
		T.near(part.Position.X, 10, 1e-4)
		T.eq(state, Enum.PlaybackState.Completed)
	end)
end)

T.describe("workspace queries", function()
	local world = empty()
	local space = world.server:service("Workspace")
	local function part(props: any): any
		local p = world.server.Instance.new("Part")
		p.Anchored = true
		for k, v in props do
			p[k] = v
		end
		p.Parent = space
		return p
	end
	local box = part({
		Name = "Box",
		Size = Vector3.new(4, 4, 4),
		CFrame = CFrame.new(0, 2, -10) * CFrame.Angles(0, math.pi / 4, 0),
	})
	local ball = part({
		Name = "Ball",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(4, 4, 4),
		Position = Vector3.new(20, 2, -10),
	})
	T.it("rays hit turned boxes and balls where geometry says", function()
		local hit = space:Raycast(Vector3.new(0, 2, 0), Vector3.new(0, 0, -50))
		T.eq(hit.Instance, box)
		T.near(hit.Distance, 10 - 2 * math.sqrt(2), 1e-3)
		hit = space:Raycast(Vector3.new(20, 2, 0), Vector3.new(0, 0, -50))
		T.eq(hit.Instance, ball)
		T.near(hit.Position.Z, -8, 1e-3)
		T.near(hit.Normal.Z, 1, 1e-3)
	end)
	T.it("filters leave parts out", function()
		local params = Types.RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { box }
		T.eq(space:Raycast(Vector3.new(0, 2, 0), Vector3.new(0, 0, -50), params), nil)
	end)
	T.it("overlap boxes and spheres find what they touch", function()
		T.eq(#space:GetPartBoundsInBox(CFrame.new(0, 2, -6), Vector3.new(1, 1, 1)), 0)
		T.eq(space:GetPartBoundsInBox(CFrame.new(0, 2, -7), Vector3.new(1, 1, 1))[1], box)
		T.eq(space:GetPartBoundsInRadius(Vector3.new(20, 2, -6.5), 1.9)[1], ball)
	end)
end)

for _, kind in { "AnimationConstraint", "Motor6D" } do
	T.describe("R15 rig with " .. kind, function()
		local world = empty({ ping = 0, joints = string.lower(kind) })
		local model = Rig.build(world.server, "Rig", Rig.PlayerLook)
		model.Parent = world.server:service("Workspace")
		T.it("has the fifteen joints of the default body, each holding its part where the attachments meet", function()
			local joints = 0
			for _, d in model:GetDescendants() do
				if d:IsA(kind) then
					joints += 1
					local a = d.Part0.CFrame * d.C0
					local b = d.Part1.CFrame * d.C1
					T.near((a.Position - b.Position).Magnitude, 0, 1e-4, d.Name)
				end
			end
			T.eq(joints, 15)
		end)
		T.it("stands with its feet three studs under the root", function()
			local foot = model.LeftFoot
			T.near(model.HumanoidRootPart.Position.Y - (foot.Position.Y - foot.Size.Y / 2), 3, 0.02)
		end)
		T.it("moves the whole limb when a joint's Transform changes", function()
			local before = model.RightHand.Position
			model.RightUpperArm.RightShoulder.Transform = CFrame.Angles(math.pi / 2, 0, 0)
			Parts.solve(world.server, 1 / 60)
			local shoulder = model.RightUpperArm.CFrame * model.RightUpperArm.RightShoulder.C1
			T.truthy((model.RightHand.Position - before).Magnitude > 1.5, "hand moved")
			-- Arm straight forward: the hand is in front of the shoulder, level with it.
			T.near(model.RightHand.Position.Y, shoulder.Position.Y, 0.05)
			T.truthy(model.RightHand.Position.Z < shoulder.Position.Z - 1, "hand in front")
		end)
	end)
end

T.describe("Avatar Joint Upgrade", function()
	local world = empty()
	local model = Rig.build(world.server, "Rig", Rig.PlayerLook)
	model.Parent = world.server:service("Workspace")
	local shoulder = model.LeftUpperArm.LeftShoulder
	T.it("is not a Motor6D, and its old names only read", function()
		T.eq(shoulder:IsA("Motor6D"), false)
		T.eq(shoulder.Part1, model.LeftUpperArm)
		T.eq(
			pcall(function()
				shoulder.C0 = CFrame.identity
			end),
			false
		)
	end)
	T.it("leaves the limb on its ball socket when switched off", function()
		local before = model.LeftHand.Position
		shoulder.Enabled = false
		for _ = 1, 60 do
			Parts.solve(world.server, 1 / 60)
		end
		T.eq(Parts.assembly(model.LeftHand), Parts.assembly(model.Head))
		T.truthy((model.LeftHand.Position - before).Magnitude > 0.5, "arm sagged")
		shoulder.Enabled = true
		Parts.solve(world.server, 1 / 60)
		T.near((model.LeftHand.Position - before).Magnitude, 0, 1e-3, "back in place")
	end)
	T.it("answers QueryDescendants", function()
		T.eq(#model:QueryDescendants("AnimationConstraint"), 15)
		T.eq(#model:QueryDescendants("BallSocketConstraint, Humanoid"), 15)
		T.eq(model:QueryDescendants("#LeftUpperArm > AnimationConstraint")[1], shoulder)
		T.eq(#model:QueryDescendants("BasePart[Transparency = 1]"), 1)
	end)
end)

T.describe("humanoid", function()
	T.it("walks at WalkSpeed and jumps to v²/2g", function()
		local world, clients = joined(nil, { "Walker" })
		local c = clients[1]
		local root = c.player.Character.HumanoidRootPart
		local from = root.Position
		c:input("W", true)
		world:advance(2)
		c:input("W", false)
		T.near((root.Position - from).Magnitude, 32, 1.5)
		world:advance(0.5)
		T.near(root.Position.Y, 3, 0.05, "standing height")
		local humanoid = c.player.Character.Humanoid
		humanoid.UseJumpPower, humanoid.JumpPower = true, 50
		local top = 0
		c:input("Space", true)
		for _ = 1, 40 do
			world:advance(1 / 60)
			c:input("Space", false)
			top = math.max(top, root.Position.Y - 3)
		end
		T.near(top, 50 * 50 / (2 * 196.2), 0.6, "jump height")
	end)
end)

T.describe("network", function()
	T.it("a model arrives with the attributes set right after it", function()
		local world, clients = joined({ ping = 0.08 }, { "Reader" })
		local folder = world.server.Instance.new("Folder")
		folder.Name = "Late"
		folder.Parent = world.server:service("Workspace")
		for i = 1, 20 do
			folder:SetAttribute("A" .. i, i)
		end
		world:advance(0.3)
		local copy = clients[1]:service("Workspace").Late
		for i = 1, 20 do
			T.eq(copy:GetAttribute("A" .. i), i)
		end
	end)
	T.it("events wait for the end of the script when signals are deferred", function()
		for signals, expected in { immediate = "heard set", deferred = "set heard" } do
			local world = empty({ signals = signals })
			world.server.scheduler.deferSignals = world:defersSignals()
			local order = {}
			world.server.scheduler:spawn(function()
				local value = world.server.Instance.new("IntValue")
				value.Changed:Connect(function()
					table.insert(order, "heard")
				end)
				value.Value = 5
				table.insert(order, "set")
			end)
			world:advance(0.1)
			T.eq(table.concat(order, " "), expected)
		end
	end)
	T.it("remotes and properties take half a round trip each way", function()
		local world, clients = joined({ ping = 0.2 }, { "Far" })
		local c = clients[1]
		local remote = world.server.Instance.new("RemoteEvent")
		remote.Parent = world.server:service("ReplicatedStorage")
		world:advance(0.5)
		local copy = c:service("ReplicatedStorage"):FindFirstChildOfClass("RemoteEvent")
		local sent, atServer, back = world.time, nil, nil
		remote.OnServerEvent:Connect(function(player, n)
			atServer = world.time - sent
			remote:FireClient(player, n + 1)
		end)
		copy.OnClientEvent:Connect(function(n)
			back = { world.time - sent, n }
		end)
		copy:FireServer(41)
		world:advance(0.5)
		T.near(atServer, 0.1, 0.035)
		T.near(back[1], 0.2, 0.06)
		T.eq(back[2], 42)
	end)
	T.it("on a bad line guaranteed events come late but in order, and unreliable ones go missing", function()
		local world, clients = joined({ loss = 0.3 }, { "A" })
		local sure, maybe = world.server.Instance.new("RemoteEvent"), world.server.Instance.new("UnreliableRemoteEvent")
		sure.Name, maybe.Name = "Sure", "Maybe"
		sure.Parent, maybe.Parent = world.server:service("ReplicatedStorage"), world.server:service("ReplicatedStorage")
		world:advance(2)
		local got = { Sure = {}, Maybe = {} }
		for name, list in got do
			clients[1]:service("ReplicatedStorage")[name].OnClientEvent:Connect(function(i)
				table.insert(list, i)
			end)
		end
		for i = 1, 50 do
			sure:FireAllClients(i)
			maybe:FireAllClients(i)
			world:advance(0.05)
		end
		world:advance(2)
		T.eq(#got.Sure, 50)
		for i, value in got.Sure do
			T.eq(value, i)
		end
		T.eq(#got.Maybe > 20 and #got.Maybe < 45, true, `{#got.Maybe} of 50 arrived`)
	end)
	T.it("a character's owner is ahead of what the others see", function()
		local world, clients = joined({ ping = 0.1 }, { "Mover", "Watcher" })
		local mover, watcher = clients[1], clients[2]
		mover:input("W", true)
		world:advance(1)
		local own = mover.player.Character.HumanoidRootPart.Position
		local id = mover.serverPlayer.Character.HumanoidRootPart[Instances.Fields.id]
		local seen = watcher.byId[id].Position
		local lag = (own - seen).Magnitude / 16
		T.truthy(lag > 0.1 and lag < 0.3, string.format("others see it %.3f s late", lag))
	end)
end)

T.describe("a character the game builds itself", function()
	T.it("belongs to its player once it is set as Player.Character", function()
		local world = empty()
		world.server:service("Players").CharacterAutoLoads = false
		world:start()
		local client = world:join({ name = "Alice" })
		world:advance(0.5)
		T.eq(client.player.Character, nil)
		local description = world.server.Instance.new("HumanoidDescription")
		local players = world.server:service("Players")
		local model = players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
		model.HumanoidRootPart.CFrame = CFrame.new(0, 3, 0)
		client.serverPlayer.Character = model
		model.Parent = world.server:service("Workspace")
		world:advance(0.5)
		client:input("W", true)
		world:advance(1)
		T.truthy(model.HumanoidRootPart.Position.Magnitude > 8, "it walked, and the server saw it")
	end)
end)

T.describe("interface layout", function()
	local world, clients = joined(nil, { "Reader" })
	local new = clients[1].Instance.new
	local gui = new("ScreenGui")
	gui.IgnoreGuiInset = true
	gui.Parent = clients[1].player.PlayerGui
	local function frame(parent: any, size: any, position: any?): any
		local f = new("Frame")
		f.Size, f.Position = size, position or UDim2.new()
		f.Parent = parent
		return f
	end
	T.it("adds scale and offset, then the anchor point", function()
		local f = frame(gui, UDim2.new(0.5, -20, 0, 100), UDim2.fromScale(1, 1))
		f.AnchorPoint = roblox.Vector2.new(1, 1)
		T.near(f.AbsoluteSize.X, 620)
		T.near(f.AbsolutePosition.X, 660)
	end)
	T.it("lists stack with padding in LayoutOrder", function()
		local holder = frame(gui, UDim2.fromOffset(300, 300))
		local list = new("UIListLayout")
		list.Padding, list.SortOrder = roblox.UDim.new(0, 10), Enum.SortOrder.LayoutOrder
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.Parent = holder
		local a, b = frame(holder, UDim2.fromOffset(100, 40)), frame(holder, UDim2.fromOffset(50, 60))
		a.LayoutOrder, b.LayoutOrder = 2, 1
		T.near(b.AbsolutePosition.Y - holder.AbsolutePosition.Y, 0)
		T.near(a.AbsolutePosition.Y - holder.AbsolutePosition.Y, 70)
		T.near(a.AbsolutePosition.X, 100)
		T.near(list.AbsoluteContentSize.Y, 110)
	end)
	T.it("grids wrap to the next row", function()
		local holder = frame(gui, UDim2.fromOffset(230, 300))
		local grid = new("UIGridLayout")
		grid.CellSize, grid.CellPadding = UDim2.fromOffset(100, 50), UDim2.fromOffset(10, 10)
		grid.Parent = holder
		local cells = {}
		for i = 1, 3 do
			cells[i] = frame(holder, UDim2.new())
		end
		T.near(cells[2].AbsolutePosition.X, 110)
		T.near(cells[3].AbsolutePosition.X, 0)
		T.near(cells[3].AbsolutePosition.Y - holder.AbsolutePosition.Y, 60)
	end)
	T.it("tells listeners when a layout changes a size", function()
		local f = frame(gui, UDim2.fromScale(0.5, 0.5))
		local holder = frame(gui, UDim2.fromOffset(100, 100))
		f.Parent = holder
		local seen
		f:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			seen = f.AbsoluteSize.X
		end)
		holder.Size = UDim2.fromOffset(300, 100)
		world:advance(0.1)
		T.near(seen, 150)
	end)
	T.it("keeps aspect ratios and scales", function()
		local f = frame(gui, UDim2.fromOffset(200, 200))
		local ratio = new("UIAspectRatioConstraint")
		ratio.AspectRatio = 2
		ratio.Parent = f
		T.near(f.AbsoluteSize.Y, 100)
		local scale = new("UIScale")
		scale.Scale = 0.5
		scale.Parent = f
		T.near(f.AbsoluteSize.X, 100)
	end)
end)

T.describe("screen check", function()
	T.it("finds what is cut off, overlapping, unreadable or too small, and nothing on a tidy screen", function()
		local _, clients = joined(nil, { "A" })
		local client = clients[1]
		client.screen = { width = 800, height = 400, topInset = 58, touch = true }
		local gui = client.Instance.new("ScreenGui")
		gui.IgnoreGuiInset = true
		gui.Parent = client.player.PlayerGui
		local function add(class: string, name: string, x: number, y: number, w: number, h: number): any
			local item = client.Instance.new(class)
			item.Name, item.Position, item.Size = name, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
			if class ~= "Frame" then
				item.Text, item.TextSize, item.TextColor3 = name, 14, Color3.new(0, 0, 0)
				item.BackgroundColor3 = Color3.new(1, 1, 1)
			end
			item.Parent = gui
			return item
		end
		add("TextButton", "Fine", 300, 100, 80, 60)
		T.eq(table.concat(ScreenCheck.run(client), "; "), "")
		add("TextButton", "Tiny", 400, 100, 30, 30)
		add("Frame", "Edge", 780, 200, 100, 50)
		add("Frame", "Over", 360, 140, 30, 60)
		local long = add("TextLabel", "Two lines are too many here", 500, 200, 100, 16)
		long.TextWrapped, long.TextTruncate = true, client.Enum.TextTruncate.AtEnd
		add("TextLabel", "Pale", 500, 100, 80, 40).TextColor3 = Color3.new(0.9, 0.9, 0.9)
		local found = table.concat(ScreenCheck.run(client), "; ")
		for _, expected in
			{
				"small for a finger: Tiny",
				"cut off by the edge: Edge",
				"panels overlap: Fine",
				"hardly stands out",
				"text doesn't fit its box: Two lines",
			}
		do
			T.eq(string.find(found, expected, 1, true) ~= nil, true, `{expected} in: {found}`)
		end
	end)
end)

T.describe("input", function()
	local function action(client: any, context: any, kind: string, bindings: { any }): any
		local a = client.Instance.new("InputAction")
		a.Type = (Enum :: any).InputActionType[kind]
		for _, properties in bindings do
			local binding = client.Instance.new("InputBinding")
			for key, value in properties do
				binding[key] = value
			end
			binding.Parent = a
		end
		a.Parent = context
		return a
	end
	local function context(client: any, priority: number, sink: boolean): any
		local c = client.Instance.new("InputContext")
		c.Priority, c.Sink, c.Parent = priority, sink, client.player.PlayerGui
		return c
	end
	local KeyCode = Types.globals.Enum.KeyCode

	T.it("an InputAction follows its key, and a sinking context keeps it from lower ones", function()
		local _, clients = joined(nil, { "A" })
		local client = clients[1]
		local menu, play = context(client, 2000, true), context(client, 1000, false)
		local close = action(client, menu, "Bool", { { KeyCode = KeyCode.E } })
		local punch = action(client, play, "Bool", { { KeyCode = KeyCode.E }, { KeyCode = KeyCode.MouseLeftButton } })
		local log = {}
		for name, a in { close = close, punch = punch } do
			a.Pressed:Connect(function()
				table.insert(log, name .. " down")
			end)
			a.Released:Connect(function()
				table.insert(log, name .. " up")
			end)
		end
		client:input("E", true)
		T.eq(close:GetState(), true)
		menu.Enabled = false
		client:input("E", false)
		client:input("E", true)
		client:input("MouseButton1", true)
		client:input("E", false)
		client:input("MouseButton1", false)
		T.eq(table.concat(log, ", "), "close down, close up, punch down, punch up")
	end)
	T.it("four keys make a direction no longer than one", function()
		local _, clients = joined(nil, { "A" })
		local client = clients[1]
		local move = action(client, context(client, 1000, false), "Direction2D", {
			{ Up = KeyCode.W, Down = KeyCode.S, Left = KeyCode.A, Right = KeyCode.D },
		})
		client:input("D", true)
		T.near(move:GetState().X, 1)
		client:input("W", true)
		T.near(move:GetState().Magnitude, 1)
		T.near(move:GetState().Y, math.sqrt(0.5))
	end)
	T.it("a modifier has to be down first", function()
		local _, clients = joined(nil, { "A" })
		local client = clients[1]
		local a = action(
			client,
			context(client, 1000, false),
			"Bool",
			{ { KeyCode = KeyCode.Q, PrimaryModifier = KeyCode.LeftShift } }
		)
		client:input("Q", true)
		T.eq(a:GetState(), false)
		client:input("Q", false)
		client:input("LeftShift", true)
		client:input("Q", true)
		T.eq(a:GetState(), true)
	end)
	T.it("a click reaches the button under it and the action bound to that button", function()
		local _, clients = joined(nil, { "A" })
		local client = clients[1]
		local gui = client.Instance.new("ScreenGui")
		gui.Parent = client.player.PlayerGui
		local button = client.Instance.new("TextButton")
		button.Position, button.Size, button.Parent = UDim2.fromOffset(100, 100), UDim2.fromOffset(80, 40), gui
		local dash = action(client, context(client, 1000, false), "Bool", { { UIButton = button } })
		local clicks, processed = 0, nil
		button.Activated:Connect(function()
			clicks += 1
		end)
		client:service("UserInputService").InputBegan:Connect(function(_, p)
			processed = p
		end)
		local at = Gui.centerOf(button)
		client:input("Touch", true, at)
		T.eq(dash:GetState(), true)
		T.eq(processed, true)
		client:input("Touch", false, at)
		T.eq(dash:GetState(), false)
		T.eq(clicks, 1)
	end)
end)

T.describe("menus with a gamepad", function()
	-- Three buttons: two side by side in a group, one below, outside of it.
	local function menu(stops: boolean): ((string) -> (), any, { [string]: any })
		local world, clients = joined(nil, { "A" })
		local client = clients[1]
		local new = client.Instance.new
		local gui = new("ScreenGui")
		gui.Parent = client.player.PlayerGui
		local group = new("Frame")
		group.Size, group.Parent = UDim2.fromOffset(300, 100), gui
		group.SelectionGroup = true
		if stops then
			group.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
		end
		local buttons = {}
		for name, place in { Left = { 0, 0, group }, Right = { 150, 0, group }, Below = { 0, 200, gui } } do
			local button = new("TextButton")
			button.Position, button.Size = UDim2.fromOffset(place[1], place[2]), UDim2.fromOffset(100, 50)
			button.Parent = place[3]
			buttons[name] = button
		end
		local service = client:service("GuiService")
		service.SelectedObject = buttons.Left
		local function press(key: string)
			client:input(key, true)
			client:input(key, false)
			world:advance(0.05)
		end
		return press, service, buttons
	end

	T.it("the D-pad goes to the nearest button on that side, A presses it", function()
		local press, service, buttons = menu(false)
		local pressed = 0
		buttons.Right.Activated:Connect(function()
			pressed += 1
		end)
		press("DPadRight")
		T.eq(service.SelectedObject, buttons.Right)
		press("ButtonA")
		T.eq(pressed, 1)
		press("DPadRight")
		T.eq(service.SelectedObject, buttons.Right, "nothing further right")
		press("DPadLeft")
		press("DPadDown")
		T.eq(service.SelectedObject, buttons.Below)
	end)
	T.it("a group that stops keeps the selection, and hidden buttons are passed over", function()
		local press, service, buttons = menu(true)
		press("DPadDown")
		T.eq(service.SelectedObject, buttons.Left)
		buttons.Right.Visible = false
		press("DPadRight")
		T.eq(service.SelectedObject, buttons.Left)
	end)
end)

T.describe("the game", function()
	T.it("runs two players pressing every key for twenty seconds without a script error", function()
		local errors = Smoke.run({ seconds = 20 })
		T.eq(#errors, 0, table.concat(errors, "\n"))
	end)
end)

print(string.format("\n%d passed, %d failed", T.passed, T.failed))
for _, f in T.failures do
	print("  FAIL " .. f)
end
if T.failed > 0 then
	process.exit(1)
end
