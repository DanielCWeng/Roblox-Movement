--[[
	Services: the engine services game code calls, other than TweenService (Tweens), the Workspace queries (Parts)
	and the GUI (Gui). Anything not listed here still exists through ClassDb and warns once when it is used.
]]

local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local ClassDb = require("./ClassDb")
local Instances = require("./Instances")
local Meshes = require("./Meshes")
local Parts = require("./Parts")
local Rig = require("./Rig")
local Signal = require("./Signal")
local Types = require("./Types")

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, MACHINE, DATA, INFO = F.props, F.children, F.parent, F.machine, F.data, F.info
local Vector2, Vector3, CFrame, Enum = roblox.Vector2, roblox.Vector3, roblox.CFrame, roblox.Enum

local function dataTable(class: string, make: () -> any)
	ClassDb.created(class, function(self)
		self[DATA] = make()
	end)
end

------------------------------------------------------------------------------------------------
-- DataModel, RunService
------------------------------------------------------------------------------------------------

ClassDb.methods("ServiceProvider", {
	GetService = function(self, name)
		local s = self[MACHINE]:service(name, true)
		if not s then
			error(`'{name}' is not a valid Service name`, 2)
		end
		return s
	end,
	FindService = function(self, name)
		return self[MACHINE]:service(name, true)
	end,
})
ClassDb.getter("DataModel", "Workspace", function(self)
	return self[MACHINE]:service("Workspace")
end)
ClassDb.methods("DataModel", {
	IsLoaded = function()
		return true
	end,
	BindToClose = function(self, fn)
		table.insert(self[MACHINE].closers, fn)
	end,
	GetJobsInfo = function()
		return {}
	end,
})
ClassDb.getter("DataModel", "PlaceId", function(self)
	return self[MACHINE].world.options.placeId or 0
end)
-- options.privateOwner: the user id of whoever has this server to themselves
ClassDb.getter("DataModel", "PrivateServerOwnerId", function(self)
	return self[MACHINE].world.options.privateOwner or 0
end)
ClassDb.getter("DataModel", "PrivateServerId", function(self)
	return if self[MACHINE].world.options.privateOwner then "private" else ""
end)

ClassDb.methods("RunService", {
	IsServer = function(self)
		return self[MACHINE].kind == "server"
	end,
	IsClient = function(self)
		return self[MACHINE].kind == "client"
	end,
	IsStudio = function(self)
		return self[MACHINE].world.options.studio ~= false
	end,
	IsRunning = function()
		return true
	end,
	IsRunMode = function()
		return false
	end,
	IsEdit = function()
		return false
	end,
	BindToRenderStep = function(self, name, priority, fn)
		local machine = self[MACHINE]
		if machine.kind ~= "client" then
			error("BindToRenderStep can only be called from a LocalScript", 2)
		end
		machine.renderOrder += 1
		table.insert(machine.renderSteps, {
			name = name,
			priority = if type(priority) == "number" then priority else priority.Value,
			order = machine.renderOrder,
			fn = fn,
		})
		table.sort(machine.renderSteps, function(a, b)
			if a.priority ~= b.priority then
				return a.priority < b.priority
			end
			return a.order < b.order
		end)
	end,
	-- frequency is ignored: everything steps at the machine's own frame rate.
	BindToSimulation = function(self, fn, _frequency, _priority)
		return self.PreSimulation:Connect(fn)
	end,
	UnbindFromRenderStep = function(self, name)
		local steps = self[MACHINE].renderSteps
		for i = #steps, 1, -1 do
			if steps[i].name == name then
				table.remove(steps, i)
			end
		end
	end,
})

------------------------------------------------------------------------------------------------
-- Workspace, Camera
------------------------------------------------------------------------------------------------

ClassDb.methods("Workspace", {
	GetServerTimeNow = function(self)
		return self[MACHINE].world.time + self[MACHINE].world.epoch
	end,
	GetRealPhysicsFPS = function()
		return 60
	end,
	GetNumAwakeParts = function(self)
		local n = 0
		for _ in self[MACHINE].space.loose do
			n += 1
		end
		return n
	end,
	PGSIsEnabled = function()
		return true
	end,
})
ClassDb.getter("Workspace", "DistributedGameTime", function(self)
	return self[MACHINE].clock()
end)

ClassDb.created("Camera", function(self)
	self[PROPS].CFrame = CFrame.new(0, 20, 20) * CFrame.Angles(math.rad(-45), 0, 0)
	self[PROPS].Focus = CFrame.identity
end)
ClassDb.getter("Camera", "ViewportSize", function(self)
	local screen = self[MACHINE].screen
	return Vector2.new(screen.width, screen.height)
end)
ClassDb.setter("Camera", "CoordinateFrame", function(self, cf)
	self.CFrame = cf
end)
ClassDb.getter("Camera", "CoordinateFrame", function(self)
	return self.CFrame
end)

local function project(camera: any, position: any): (any, boolean)
	local size = camera.ViewportSize
	local p = camera[PROPS].CFrame:PointToObjectSpace(position)
	local depth = -p.Z
	local scale = size.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2)
	local d = if math.abs(depth) < 1e-4 then 1e-4 else depth
	local x, y = size.X / 2 + p.X / d * scale, size.Y / 2 - p.Y / d * scale
	return Vector3.new(x, y, depth), depth > 0 and x >= 0 and y >= 0 and x <= size.X and y <= size.Y
end

local function rayAt(camera: any, x: number, y: number, depth: number?): any
	local size = camera.ViewportSize
	local scale = size.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2)
	local direction = camera[PROPS].CFrame:VectorToWorldSpace(
		Vector3.new((x - size.X / 2) / scale, (size.Y / 2 - y) / scale, -1)
	).Unit
	return (roblox :: any).Ray.new(camera[PROPS].CFrame.Position + direction * (depth or 0), direction)
end

local function inset(machine: any): number
	return machine.screen.topInset
end

ClassDb.methods("Camera", {
	WorldToViewportPoint = project,
	WorldToScreenPoint = function(self, position)
		local p, seen = project(self, position)
		return Vector3.new(p.X, p.Y - inset(self[MACHINE]), p.Z), seen
	end,
	ViewportPointToRay = rayAt,
	ScreenPointToRay = function(self, x, y, depth)
		return rayAt(self, x, y + inset(self[MACHINE]), depth)
	end,
	GetRenderCFrame = function(self)
		return self[PROPS].CFrame
	end,
	GetPartsObscuringTarget = function(self, targets, ignore)
		local params = Types.RaycastParams.new()
		params.FilterDescendantsInstances = ignore
		local out = {}
		for _, target in targets do
			local from = self[PROPS].CFrame.Position
			local hit = self[MACHINE]:service("Workspace"):Raycast(from, target - from, params)
			if hit then
				table.insert(out, hit.Instance)
			end
		end
		return out
	end,
	GetLargestCutoffDistance = function()
		return 0
	end,
	GetRoll = function()
		return 0
	end,
})

------------------------------------------------------------------------------------------------
-- Players
------------------------------------------------------------------------------------------------

ClassDb.getter("Players", "LocalPlayer", function(self)
	return self[MACHINE].player
end)

local function playerList(self: any): { any }
	local out = {}
	for _, c in self[CHILDREN] do
		if c[INFO].name == "Player" then
			table.insert(out, c)
		end
	end
	return out
end

local function buildFromDescription(self: any, description: any, _rigType: any): any
	local model = Rig.build(self[MACHINE], "Player", Rig.look(description))
	model:FindFirstChildOfClass("Humanoid")[DATA].description = description
	return model
end

ClassDb.methods("Players", {
	GetPlayers = playerList,
	getPlayers = playerList,
	GetPlayerFromCharacter = function(self, character)
		for _, p in playerList(self) do
			if character and p.Character == character then
				return p
			end
		end
		return nil
	end,
	GetPlayerByUserId = function(self, id)
		for _, p in playerList(self) do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end,
	CreateHumanoidModelFromDescription = buildFromDescription,
	CreateHumanoidModelFromDescriptionAsync = buildFromDescription,
	CreateHumanoidModelFromUserId = function(self)
		return Rig.build(self[MACHINE], "Player", Rig.PlayerLook)
	end,
	CreateHumanoidModelFromUserIdAsync = function(self)
		return Rig.build(self[MACHINE], "Player", Rig.PlayerLook)
	end,
	GetHumanoidDescriptionFromUserId = function(self)
		return self[MACHINE].Instance.new("HumanoidDescription")
	end,
	GetHumanoidDescriptionFromUserIdAsync = function(self)
		return self[MACHINE].Instance.new("HumanoidDescription")
	end,
	GetUserThumbnailAsync = function(_, id)
		return `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`, true
	end,
	GetNameFromUserIdAsync = function(self, id)
		local p = self:GetPlayerByUserId(id)
		return if p then p.Name else "Player" .. id
	end,
})

ClassDb.getter("Player", "CharacterAppearanceLoaded", function(self)
	return Instances.signal(self, "CharacterAppearanceLoaded")
end)
ClassDb.onChange("Player", "Character", function(self, character, old)
	if old then
		Instances.fire(self, "CharacterRemoving", old)
	end
	if character then
		local machine = self[MACHINE]
		if machine.kind == "server" then
			-- Whoever a character belongs to simulates it.
			for _, part in character:GetDescendants() do
				if Instances.isA(part, "BasePart") then
					part[DATA].owner = self
				end
			end
		end
		Instances.fire(self, "CharacterAdded", character)
		machine.scheduler:defer(function()
			Instances.fire(self, "CharacterAppearanceLoaded", character)
		end)
	end
end)

local function loadCharacter(self: any)
	self[MACHINE].world:spawnCharacter(self)
end
ClassDb.methods("Player", {
	GetNetworkPing = function(self)
		return self[MACHINE].world:pingOf(self)
	end,
	LoadCharacter = loadCharacter,
	LoadCharacterAsync = loadCharacter,
	LoadCharacterWithHumanoidDescription = loadCharacter,
	Kick = function(self, message)
		local machine = self[MACHINE]
		machine:log("warn", `{self.Name} was kicked: {message or ""}`)
		machine.scheduler:defer(function()
			for _, client in machine.world.clients do
				if client.serverPlayer == self then
					machine.world:leave(client)
					return
				end
			end
		end)
	end,
	GetMouse = function(self)
		return self[MACHINE]:mouse()
	end,
	IsInGroup = function()
		return false
	end,
	IsInGroupAsync = function()
		return false
	end,
	GetRankInGroup = function()
		return 0
	end,
	GetRankInGroupAsync = function()
		return 0
	end,
	GetRoleInGroup = function()
		return "Guest"
	end,
	IsFriendsWith = function()
		return false
	end,
	IsFriendsWithAsync = function()
		return false
	end,
	IsVerified = function()
		return false
	end,
	HasAppearanceLoaded = function()
		return true
	end,
	DistanceFromCharacter = function(self, point)
		local root = self.Character and self.Character:FindFirstChild("HumanoidRootPart")
		return if root then (root.Position - point).Magnitude else 0
	end,
	GetJoinData = function()
		return {}
	end,
	Move = function(self, direction, relative)
		local humanoid = self.Character and self.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:Move(direction, relative)
		end
	end,
	RequestStreamAroundAsync = function() end,
	ClearCharacterAppearance = function() end,
})

------------------------------------------------------------------------------------------------
-- Input
------------------------------------------------------------------------------------------------

ClassDb.methods("UserInputService", {
	IsKeyDown = function(self, code)
		return self[MACHINE].keys[if type(code) == "string" then code else code.Name] == true
	end,
	IsMouseButtonPressed = function(self, button)
		return self[MACHINE].keys[button.Name] == true
	end,
	IsGamepadButtonDown = function(self, _pad, code)
		return self[MACHINE].keys[code.Name] == true
	end,
	GetKeysPressed = function(self)
		local out = {}
		for name in self[MACHINE].keys do
			table.insert(out, (self[MACHINE]:inputObject(name, "Begin")))
		end
		return out
	end,
	GetMouseButtonsPressed = function()
		return {}
	end,
	GetMouseLocation = function(self)
		return self[MACHINE].mousePosition
	end,
	GetMouseDelta = function(self)
		return self[MACHINE].mouseDelta
	end,
	GetLastInputType = function(self)
		return self[MACHINE].lastInput
	end,
	GetFocusedTextBox = function()
		return nil
	end,
	GetConnectedGamepads = function(self)
		return if self[MACHINE].screen.gamepad then { Enum.UserInputType.Gamepad1 } else {}
	end,
	GetNavigationGamepads = function(self)
		return if self[MACHINE].screen.gamepad then { Enum.UserInputType.Gamepad1 } else {}
	end,
	GetGamepadConnected = function(self, pad)
		return self[MACHINE].screen.gamepad == true and pad.Name == "Gamepad1"
	end,
	GetGamepadState = function(self)
		return self[MACHINE]:gamepadState()
	end,
	GetSupportedGamepadKeyCodes = function()
		return {}
	end,
	GamepadSupports = function(self)
		return self[MACHINE].screen.gamepad == true
	end,
	GetStringForKeyCode = function(_, code)
		local name = code.Name
		local digits = {
			One = "1",
			Two = "2",
			Three = "3",
			Four = "4",
			Five = "5",
			Six = "6",
			Seven = "7",
			Eight = "8",
			Nine = "9",
			Zero = "0",
		}
		return digits[name] or (if #name == 1 then name else "")
	end,
	GetImageForKeyCode = function(_, code)
		return `rbxasset://textures/ui/Controls/{code.Name}.png`
	end,
	GetPlatform = function(self)
		return if self[MACHINE].screen.touch then Enum.Platform.IOS else Enum.Platform.Windows
	end,
	GetDeviceRotation = function()
		return nil, CFrame.identity
	end,
	RecenterUserHeadCFrame = function() end,
})
for _, spec in
	{
		{ "TouchEnabled", "touch" },
		{ "KeyboardEnabled", "keyboard" },
		{ "MouseEnabled", "mouse" },
		{ "GamepadEnabled", "gamepad" },
	}
do
	ClassDb.getter("UserInputService", spec[1], function(self)
		return self[MACHINE].screen[spec[2]] == true
	end)
end
ClassDb.getter("UserInputService", "PreferredInput", function(self)
	local screen = self[MACHINE].screen
	local kind = (Enum :: any).PreferredInput
	return if screen.touch
		then kind.Touch
		elseif screen.gamepad and not screen.keyboard then kind.Gamepad
		else kind.KeyboardAndMouse
end)

dataTable("ContextActionService", function()
	return { bound = {}, order = 0 }
end)
local function bind(self: any, name: string, fn: any, touchButton: boolean, priority: number, inputs: { any })
	local data = self[DATA]
	data.order += 1
	data.bound[name] =
		{ name = name, fn = fn, inputs = inputs, priority = priority, order = data.order, touch = touchButton }
	Instances.fire(self, "BoundActionAdded", name, touchButton, {})
end
ClassDb.methods("ContextActionService", {
	BindAction = function(self, name, fn, touchButton, ...)
		bind(self, name, fn, touchButton, 2000, { ... })
	end,
	BindActionAtPriority = function(self, name, fn, touchButton, priority, ...)
		bind(self, name, fn, touchButton, priority, { ... })
	end,
	BindCoreAction = function() end,
	UnbindAction = function(self, name)
		self[DATA].bound[name] = nil
	end,
	UnbindAllActions = function(self)
		self[DATA].bound = {}
	end,
	GetAllBoundActionInfo = function(self)
		local out = {}
		for name, b in self[DATA].bound do
			out[name] =
				{ inputTypes = b.inputs, priorityLevel = b.priority, createTouchButton = b.touch, stackOrder = b.order }
		end
		return out
	end,
	GetBoundActionInfo = function(self, name)
		local b = self[DATA].bound[name]
		return if b
			then { inputTypes = b.inputs, priorityLevel = b.priority, createTouchButton = b.touch, stackOrder = b.order }
			else {}
	end,
	SetTitle = function() end,
	SetImage = function() end,
	SetDescription = function() end,
	SetPosition = function() end,
	GetButton = function()
		return nil
	end,
})

------------------------------------------------------------------------------------------------
-- Remotes and bindables
------------------------------------------------------------------------------------------------

ClassDb.methods("BindableEvent", {
	Fire = function(self, ...)
		Instances.fire(self, "Event", ...)
	end,
})
ClassDb.methods("BindableFunction", {
	Invoke = function(self, ...)
		local fn = self[PROPS].OnInvoke
		if not fn then
			error("OnInvoke is not set on " .. Instances.fullName(self), 2)
		end
		return fn(...)
	end,
})

local function remoteMethods(reliable: boolean): any
	return {
		FireServer = function(self, ...)
			self[MACHINE].world:toServer(self, reliable, ...)
		end,
		FireClient = function(self, player, ...)
			if not player or Types.typeof(player) ~= "Instance" or player[INFO].name ~= "Player" then
				error("FireClient: player argument must be a Player object", 2)
			end
			self[MACHINE].world:toClient(self, player, reliable, ...)
		end,
		FireAllClients = function(self, ...)
			for _, p in playerList(self[MACHINE]:service("Players")) do
				self[MACHINE].world:toClient(self, p, reliable, ...)
			end
		end,
	}
end
ClassDb.methods("RemoteEvent", remoteMethods(true))
ClassDb.methods("UnreliableRemoteEvent", remoteMethods(false))
ClassDb.methods("RemoteFunction", {
	InvokeServer = function(self, ...)
		return self[MACHINE].world:invokeServer(self, ...)
	end,
	InvokeClient = function(self, player, ...)
		return self[MACHINE].world:invokeClient(self, player, ...)
	end,
})

------------------------------------------------------------------------------------------------
-- Small services
------------------------------------------------------------------------------------------------

ClassDb.methods("Debris", {
	AddItem = function(self, item, lifetime)
		self[MACHINE].scheduler:delay(lifetime or 10, function()
			item:Destroy()
		end)
	end,
	addItem = function(self, item, lifetime)
		self:AddItem(item, lifetime)
	end,
})

ClassDb.methods("CollectionService", {
	AddTag = function(_, item, tag)
		Instances.setTag(item, tag, true)
	end,
	RemoveTag = function(_, item, tag)
		Instances.setTag(item, tag, false)
	end,
	HasTag = function(_, item, tag)
		return item:HasTag(tag)
	end,
	GetTags = function(_, item)
		return item:GetTags()
	end,
	GetTagged = function(self, tag)
		local out = {}
		for item in self[MACHINE].tags[tag] or {} do
			table.insert(out, item)
		end
		table.sort(out, function(a, b)
			return a[F.id] < b[F.id]
		end)
		return out
	end,
	GetAllTags = function(self)
		local out = {}
		for tag in self[MACHINE].tags do
			table.insert(out, tag)
		end
		return out
	end,
	GetInstanceAddedSignal = function(self, tag)
		return Instances.signal(self, "\1added:" .. tag)
	end,
	GetInstanceRemovedSignal = function(self, tag)
		return Instances.signal(self, "\1removed:" .. tag)
	end,
})

ClassDb.methods("PhysicsService", {
	RegisterCollisionGroup = function(self, name)
		local groups = self[MACHINE].world.collisionGroups
		groups[name] = groups[name] or {}
	end,
	CreateCollisionGroup = function(self, name)
		self:RegisterCollisionGroup(name)
	end,
	UnregisterCollisionGroup = function(self, name)
		self[MACHINE].world.collisionGroups[name] = nil
	end,
	RenameCollisionGroup = function(self, from, to)
		local groups = self[MACHINE].world.collisionGroups
		groups[to], groups[from] = groups[from], nil
	end,
	IsCollisionGroupRegistered = function(self, name)
		return self[MACHINE].world.collisionGroups[name] ~= nil
	end,
	CollisionGroupSetCollidable = function(self, a, b, on)
		local groups = self[MACHINE].world.collisionGroups
		if not groups[a] or not groups[b] then
			error(`Collision group "{if groups[a] then b else a}" is not registered`, 2)
		end
		groups[a][b] = on
		groups[b][a] = on
	end,
	CollisionGroupsAreCollidable = function(self, a, b)
		return Parts.groupsCollide(self[MACHINE].space, a, b)
	end,
	SetPartCollisionGroup = function(_, part, name)
		part.CollisionGroup = name
	end,
	GetMaxCollisionGroups = function()
		return 32
	end,
	GetRegisteredCollisionGroups = function(self)
		local out = {}
		for name in self[MACHINE].world.collisionGroups do
			table.insert(out, { name = name, mask = 0 })
		end
		return out
	end,
})

ClassDb.methods("HttpService", {
	JSONEncode = function(_, value)
		return serde.encode("json", value)
	end,
	JSONDecode = function(_, text)
		return serde.decode("json", text)
	end,
	GenerateGUID = function(self, braces)
		local r = self[MACHINE].random
		local id = string.gsub("xxxxxxxx-xxxx-4xxx-8xxx-xxxxxxxxxxxx", "x", function()
			return string.format("%X", r:NextInteger(0, 15))
		end)
		return if braces == false then id else "{" .. id .. "}"
	end,
	UrlEncode = function(_, text)
		return (string.gsub(text, "[^%w%-_%.~]", function(c)
			return string.format("%%%02X", string.byte(c))
		end))
	end,
})

ClassDb.methods("GuiService", {
	GetGuiInset = function(self)
		return Vector2.new(0, inset(self[MACHINE])), Vector2.zero
	end,
	IsTenFootInterface = function(self)
		return self[MACHINE].screen.tv == true
	end,
	Select = function() end,
	AddSelectionParent = function() end,
	RemoveSelectionGroup = function() end,
	GetSafeZoneOffsets = function()
		return { top = 0, bottom = 0, left = 0, right = 0 }
	end,
})
ClassDb.getter("GuiService", "TopbarInset", function(self)
	local screen = self[MACHINE].screen
	return (roblox :: any).Rect.new(104, 0, screen.width - 60, screen.topInset)
end)

ClassDb.methods("StarterGui", {
	SetCore = function() end,
	SetCoreGuiEnabled = function() end,
	GetCore = function()
		return nil
	end,
	GetCoreGuiEnabled = function()
		return true
	end,
	RegisterSetCore = function() end,
})
ClassDb.methods("AssetService", {
	LoadAssetAsync = function(self, id)
		local character = (self[MACHINE].world.options.meshes or {})[id]
		if not character then
			error(`asset {id} isn't there`, 2)
		end
		self[MACHINE].scheduler.library.wait(0.3)
		return Meshes.model(self[MACHINE], character)
	end,
})
ClassDb.methods("ContentProvider", {
	PreloadAsync = function(self, items, callback)
		for _, item in items do
			if callback then
				local id = if type(item) == "string" then item else ""
				callback(id, Enum.AssetFetchStatus.Success)
			end
		end
		self[MACHINE].scheduler.library.wait()
	end,
	Preload = function() end,
	SetBaseUrl = function() end,
	GetAssetFetchStatus = function()
		return Enum.AssetFetchStatus.Success
	end,
})
ClassDb.methods("HapticService", {
	IsVibrationSupported = function()
		return false
	end,
	IsMotorSupported = function()
		return false
	end,
	SetMotor = function() end,
	GetMotor = function()
		return 0
	end,
})
ClassDb.methods("MarketplaceService", {
	UserOwnsGamePassAsync = function()
		return false
	end,
	PlayerOwnsAsset = function()
		return false
	end,
	PromptGamePassPurchase = function() end,
	PromptProductPurchase = function() end,
	PromptPurchase = function() end,
	GetProductInfo = function()
		return { Name = "Item", PriceInRobux = 0, Description = "" }
	end,
	GetProductInfoAsync = function()
		return { Name = "Item", PriceInRobux = 0, Description = "" }
	end,
})
ClassDb.methods("BadgeService", {
	AwardBadge = function()
		return true
	end,
	AwardBadgeAsync = function()
		return true
	end,
	UserHasBadgeAsync = function()
		return false
	end,
	GetBadgeInfoAsync = function()
		return { Name = "Badge", Description = "", IsEnabled = true, IconImageId = 0 }
	end,
})
ClassDb.methods("SoundService", {
	PlayLocalSound = function(_, sound)
		sound:Play()
	end,
	SetListener = function() end,
	GetListener = function()
		return Enum.ListenerType.Camera
	end,
})
ClassDb.methods("Lighting", {
	GetMinutesAfterMidnight = function(self)
		return self.ClockTime * 60
	end,
	SetMinutesAfterMidnight = function(self, minutes)
		self.ClockTime = minutes / 60 % 24
	end,
})
ClassDb.setter("Lighting", "TimeOfDay", function(self, text)
	local h, m, s = string.match(text, "(%d+):?(%d*):?(%d*)")
	self.ClockTime = (tonumber(h) or 0) + (tonumber(m) or 0) / 60 + (tonumber(s) or 0) / 3600
end)
ClassDb.methods("Teams", {
	GetTeams = function(self)
		return self:GetChildren()
	end,
})
ClassDb.methods("TextChatService", {
	DisplayBubble = function() end,
	CanUserChatAsync = function()
		return true
	end,
	CanUsersChatAsync = function()
		return true
	end,
})
ClassDb.methods("TextService", {
	FilterStringAsync = function(_, text)
		return Types.record("TextFilterResult", {
			GetNonChatStringForBroadcastAsync = function()
				return text
			end,
			GetNonChatStringForUserAsync = function()
				return text
			end,
		})
	end,
})
ClassDb.methods("UserGameSettings", {
	InFullScreen = function()
		return true
	end,
	InStudioMode = function()
		return true
	end,
	GetOnboardingCompleted = function()
		return true
	end,
	SetOnboardingCompleted = function() end,
})

------------------------------------------------------------------------------------------------
-- Data stores: kept in memory for the length of the run
------------------------------------------------------------------------------------------------

local function plain(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = plain(v)
	end
	return out
end

local function store(self: any, name: string, scope: any): any
	local all = self[MACHINE].world.dataStores
	local key = name .. "/" .. (if type(scope) == "string" then scope else "global")
	if not all[key] then
		local s = Instances.create(self[MACHINE], "DataStore")
		s[DATA] = { values = {}, notes = {} }
		s.Name = name
		all[key] = s
	end
	return all[key]
end
ClassDb.methods("DataStoreService", {
	GetDataStore = store,
	GetGlobalDataStore = function(self)
		return store(self, "global")
	end,
	GetOrderedDataStore = function(self, name, scope)
		local s = Instances.create(self[MACHINE], "OrderedDataStore")
		local base = store(self, "ordered:" .. name, scope)
		s[DATA] = base[DATA]
		return s
	end,
	GetRequestBudgetForRequestType = function()
		return 100
	end,
})

-- One server, so a message comes straight back to whoever subscribed here.
dataTable("MessagingService", function()
	return {}
end)
ClassDb.methods("MessagingService", {
	SubscribeAsync = function(self, topic, fn)
		local topics = self[DATA]
		topics[topic] = topics[topic] or Signal.new(self[MACHINE].scheduler)
		return topics[topic]:Connect(fn)
	end,
	PublishAsync = function(self, topic, message)
		if self[DATA][topic] then
			self[DATA][topic]:fire({ Data = plain(message), Sent = os.time() })
		end
	end,
})

-- What Roblox hands back beside every value: whose data it is and what was noted with it.
local function keyInfo(data: any, key: string): any
	if data.values[key] == nil then
		return nil
	end
	local note = data.notes[key] or {}
	return Types.record("DataStoreKeyInfo", {
		Version = "1",
		CreatedTime = 0,
		UpdatedTime = 0,
		GetUserIds = function()
			return plain(note.userIds or {})
		end,
		GetMetadata = function()
			return plain(note.metadata or {})
		end,
	})
end

-- world.dataStoresDown = true: Roblox has one of its bad days, and every call fails.
local function answer(self: any)
	if self[MACHINE].world.dataStoresDown then
		error("502: API Services rejected request with error. HTTP 502 (Bad Gateway)", 0)
	end
end

ClassDb.methods("GlobalDataStore", {
	GetAsync = function(self, key)
		answer(self)
		return plain(self[DATA].values[key]), keyInfo(self[DATA], key)
	end,
	SetAsync = function(self, key, value, userIds)
		answer(self)
		self[DATA].values[key] = plain(value)
		self[DATA].notes[key] = { userIds = userIds }
		return "1"
	end,
	UpdateAsync = function(self, key, fn)
		answer(self)
		local data = self[DATA]
		local new, userIds, metadata = fn(plain(data.values[key]), keyInfo(data, key))
		if new == nil then
			return nil
		end
		data.values[key] = plain(new)
		data.notes[key] = { userIds = userIds, metadata = metadata }
		return plain(new), keyInfo(data, key)
	end,
	IncrementAsync = function(self, key, delta)
		local values = self[DATA].values
		values[key] = (values[key] or 0) + (delta or 1)
		return values[key]
	end,
	RemoveAsync = function(self, key)
		answer(self)
		local old = self[DATA].values[key]
		self[DATA].values[key] = nil
		return old
	end,
})
ClassDb.methods("OrderedDataStore", {
	GetSortedAsync = function(self, ascending, pageSize)
		answer(self)
		local list = {}
		for key, value in self[DATA].values do
			table.insert(list, { key = key, value = value })
		end
		table.sort(list, function(a, b)
			return if ascending then a.value < b.value else a.value > b.value
		end)
		while #list > pageSize do
			table.remove(list)
		end
		return Types.record("DataStorePages", {
			IsFinished = true,
			GetCurrentPage = function()
				return list
			end,
			AdvanceToNextPageAsync = function() end,
		})
	end,
})

------------------------------------------------------------------------------------------------
-- Sound and animation tracks (timing only: nothing is heard, and asset animations have no pose)
------------------------------------------------------------------------------------------------

local UNKNOWN_SOUND_SECONDS = 1

dataTable("Sound", function()
	return { playing = false, startedAt = 0, token = 0 }
end)
local function playSound(self: any)
	local data, machine = self[DATA], self[MACHINE]
	data.playing, data.startedAt = true, machine.clock()
	data.token += 1
	local token = data.token
	if machine.kind == "client" then
		table.insert(
			machine.sounds,
			{ t = machine.world.time, id = self.SoundId, name = self.Name, volume = self.Volume }
		)
	end
	Instances.fire(self, "Played", self.SoundId)
	if not self.Looped then
		machine.scheduler:delay(UNKNOWN_SOUND_SECONDS / math.max(self.PlaybackSpeed, 0.05), function()
			if data.playing and data.token == token then
				data.playing = false
				Instances.fire(self, "Ended", self.SoundId)
			end
		end)
	end
end
local function stopSound(self: any)
	if self[DATA].playing then
		self[DATA].playing = false
		Instances.fire(self, "Stopped", self.SoundId)
	end
end
ClassDb.methods("Sound", {
	Play = playSound,
	play = playSound,
	Stop = stopSound,
	stop = stopSound,
	Pause = stopSound,
	pause = stopSound,
	Resume = playSound,
})
for _, name in { "Playing", "IsPlaying" } do
	ClassDb.getter("Sound", name, function(self)
		return self[DATA].playing
	end)
end
ClassDb.setter("Sound", "Playing", function(self, on)
	if on then
		playSound(self)
	else
		stopSound(self)
	end
end)
ClassDb.getter("Sound", "IsLoaded", function()
	return true
end)
ClassDb.getter("Sound", "TimeLength", function()
	return UNKNOWN_SOUND_SECONDS
end)

dataTable("AnimationTrack", function()
	return { playing = false, time = 0, speed = 1, weight = 0, target = 1, fade = 0.1 }
end)
ClassDb.methods("Animator", {
	LoadAnimation = function(self, animation)
		local machine = self[MACHINE]
		local track = Instances.create(machine, "AnimationTrack")
		local id = animation.AnimationId
		local sequence = machine.world.keyframes[id]
		local data = track[DATA]
		data.animator, data.animation = self, animation
		data.clip = sequence
		data.length = if sequence then sequence.length else 0
		track[PROPS].Looped = sequence ~= nil and sequence.looped
		track[PROPS].Name = animation.Name
		track[PROPS].Priority = if sequence then sequence.priority else Enum.AnimationPriority.Action
		if not sequence then
			machine.world:unmodelled(`animation asset {id} (it plays with no pose)`)
		end
		return track
	end,
	GetPlayingAnimationTracks = function(self)
		local out = {}
		for track in self[MACHINE].tracks do
			if track[DATA].animator == self and track[DATA].playing then
				table.insert(out, track)
			end
		end
		return out
	end,
	StepAnimations = function() end,
})
ClassDb.methods("AnimationTrack", {
	Play = function(self, fade, weight, speed)
		local data = self[DATA]
		data.playing, data.time = true, 0
		data.fade, data.target, data.speed = fade or 0.1, weight or 1, speed or 1
		data.weight = if data.fade <= 0 then data.target else 0
		self[MACHINE].tracks[self] = true
		Instances.fire(data.animator, "AnimationPlayed", self)
	end,
	Stop = function(self, fade)
		local data = self[DATA]
		if data.playing then
			data.playing = false
			data.fade, data.target = fade or 0.1, 0
			Instances.fire(self, "Stopped")
		end
	end,
	AdjustSpeed = function(self, speed)
		self[DATA].speed = speed or 1
	end,
	AdjustWeight = function(self, weight, fade)
		self[DATA].target, self[DATA].fade = weight or 1, fade or 0.1
	end,
	GetMarkerReachedSignal = function(self, name)
		return Instances.signal(self, "\1marker:" .. name)
	end,
	GetTimeOfKeyframe = function(self, name)
		for _, k in self[DATA].clip and self[DATA].clip.keys or {} do
			if k.name == name then
				return k.t
			end
		end
		error("Could not find a keyframe by that name!", 2)
	end,
})
ClassDb.getter("AnimationTrack", "IsPlaying", function(self)
	return self[DATA].playing
end)
ClassDb.getter("AnimationTrack", "Length", function(self)
	return self[DATA].length
end)
ClassDb.getter("AnimationTrack", "Speed", function(self)
	return self[DATA].speed
end)
ClassDb.getter("AnimationTrack", "Animation", function(self)
	return self[DATA].animation
end)
ClassDb.getter("AnimationTrack", "WeightCurrent", function(self)
	return self[DATA].weight
end)
ClassDb.getter("AnimationTrack", "WeightTarget", function(self)
	return self[DATA].target
end)
ClassDb.getter("AnimationTrack", "TimePosition", function(self)
	return self[DATA].time
end)
ClassDb.setter("AnimationTrack", "TimePosition", function(self, t)
	self[DATA].time = t
end)

-- KeyframeSequences built in code can be registered and then played by id.
ClassDb.methods("KeyframeSequenceProvider", {
	RegisterKeyframeSequence = function(self, sequence)
		local world = self[MACHINE].world
		local keys = {}
		for _, frame in sequence:GetChildren() do
			if frame[INFO].name == "Keyframe" then
				local poses = {}
				Instances.eachDescendant(frame, function(d)
					if d[INFO].name == "Pose" then
						poses[d.Name] = {
							cf = d.CFrame,
							weight = d.Weight,
							style = d.EasingStyle.Name,
							direction = d.EasingDirection.Name,
						}
					end
				end)
				table.insert(keys, { t = frame.Time, poses = poses, name = frame.Name })
			end
		end
		table.sort(keys, function(a, b)
			return a.t < b.t
		end)
		world.keyframeCount += 1
		local id = "active://" .. world.keyframeCount
		world.keyframes[id] = {
			keys = keys,
			length = if #keys > 0 then keys[#keys].t else 0,
			looped = sequence.Loop,
			priority = sequence.Priority,
		}
		return id
	end,
})

------------------------------------------------------------------------------------------------
-- Paths: a straight line, which is right on the open floors of an arena
------------------------------------------------------------------------------------------------

ClassDb.methods("PathfindingService", {
	CreatePath = function(self)
		local path = Instances.create(self[MACHINE], "Path")
		path[DATA] = { points = {} }
		return path
	end,
})
ClassDb.methods("Path", {
	ComputeAsync = function(self, from, to)
		self[DATA].points = { Types.PathWaypoint.new(from), Types.PathWaypoint.new(to) }
	end,
	GetWaypoints = function(self)
		return self[DATA].points
	end,
})
ClassDb.getter("Path", "Status", function()
	return Enum.PathStatus.Success
end)

-- Proximity prompts are triggered by Session:holdPrompt; nothing to do per frame.
ClassDb.methods("ProximityPrompt", {
	InputHoldBegin = function(self)
		local player = self[MACHINE].player
		Instances.fire(self, "PromptButtonHoldBegan", player)
	end,
	InputHoldEnd = function(self)
		Instances.fire(self, "PromptButtonHoldEnded", self[MACHINE].player)
	end,
})

return nil
