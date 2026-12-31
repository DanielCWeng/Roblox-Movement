--[[
	Instances: the instance tree of one machine (server or client).

	Every instance is a table whose raw fields are the "\1..." keys below; everything game code touches goes
	through __index / __newindex, which look the member up in ClassDb. `zone` is the service an instance lives in
	(nil while it is outside the DataModel), so other modules can react when something enters the Workspace.
]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Signal = require("./Signal")
local Types = require("./Types")

local Instances = {}

local TYPE = Types.TYPE
local Enum = roblox.Enum

-- Raw fields. Exported so the other modules can use them without going through the metatable.
local F = {
	info = "\1info",
	props = "\1props",
	children = "\1children",
	parent = "\1parent",
	attributes = "\1attributes",
	signals = "\1signals",
	tags = "\1tags",
	machine = "\1machine",
	zone = "\1zone",
	id = "\1id",
	locked = "\1locked",
	data = "\1data", -- free for the module that owns the class
}
Instances.Fields = F

local INFO, PROPS, CHILDREN, PARENT, ATTRIBUTES, SIGNALS, TAGS, MACHINE, ZONE, ID, LOCKED =
	F.info, F.props, F.children, F.parent, F.attributes, F.signals, F.tags, F.machine, F.zone, F.id, F.locked

local function isInstance(v: any): boolean
	return type(v) == "table" and rawget(v, INFO) ~= nil
end
Instances.isInstance = isInstance

local function fullName(self: any): string
	local names = {}
	local node = self
	while node and node[INFO].name ~= "DataModel" do
		table.insert(names, 1, node[PROPS].Name)
		node = node[PARENT]
	end
	return table.concat(names, ".")
end
Instances.fullName = fullName

------------------------------------------------------------------------------------------------
-- Signals
------------------------------------------------------------------------------------------------

local function signalOf(self: any, key: string): any
	local signals = self[SIGNALS]
	local s = signals[key]
	if not s then
		s = Signal.new(self[MACHINE].scheduler)
		signals[key] = s
	end
	return s
end
Instances.signal = signalOf

-- Fire an event if anybody listens.
local function fire(self: any, key: string, ...: any)
	local s = self[SIGNALS][key]
	if s then
		s:fire(...)
	end
end
Instances.fire = fire

-- The event behind GetPropertyChangedSignal.
local function changedEvent(property: string): string
	return "\1prop:" .. property
end
Instances.changedEvent = changedEvent

------------------------------------------------------------------------------------------------
-- Properties
------------------------------------------------------------------------------------------------

local function enumDefault(kind: string): any
	local items = (Enum :: any)[string.sub(kind, 6)]:GetEnumItems()
	local best = items[1]
	for _, item in items do
		if item.Value < best.Value then
			best = item
		end
	end
	return best
end

local function readProperty(self: any, member: any, key: string): any
	if member.get then
		return member.get(self)
	end
	local v = self[PROPS][key]
	if v ~= nil then
		return v
	end
	local defaults = self[INFO].defaults
	v = defaults[key]
	if v == nil and string.sub(member.type, 1, 5) == "Enum." then
		v = enumDefault(member.type)
		defaults[key] = v
	end
	return v
end

local function mismatch(self: any, key: string, expected: string, value: any)
	error(`Unable to assign property {key}. {expected} expected, got {Types.typeof(value)}`, 4)
end

-- Checks and converts a value for a property, the way the engine does.
local function coerce(self: any, member: any, key: string, value: any): any
	local kind = member.type
	local got = Types.typeof(value)
	if got == kind or kind == "any" or kind == "function" then
		return value
	elseif kind == "Instance" then
		if value ~= nil and got ~= "Instance" then
			mismatch(self, key, "Instance", value)
		end
		return value
	elseif kind == "number" then
		local n = if got == "string" then tonumber(value) else nil
		if n == nil then
			mismatch(self, key, "number", value)
		end
		return n
	elseif kind == "string" then
		if got ~= "number" then
			mismatch(self, key, "string", value)
		end
		return tostring(value)
	elseif string.sub(kind, 1, 5) == "Enum." then
		local enumName = string.sub(kind, 6)
		local enum = (Enum :: any)[enumName]
		if got == "EnumItem" then
			if tostring(value.EnumType) ~= enumName and tostring(value.EnumType) ~= "Enum." .. enumName then
				mismatch(self, key, kind, value)
			end
			return value
		elseif got == "string" then
			local ok, item = pcall(function()
				return enum[value]
			end)
			if not ok or item == nil then
				error(`Invalid value "{value}" for enum {enumName}`, 4)
			end
			return item
		elseif got == "number" then
			for _, item in enum:GetEnumItems() do
				if item.Value == value then
					return item
				end
			end
		end
		mismatch(self, key, "EnumItem", value)
	elseif kind == "ColorSequence" and got == "Color3" then
		return (roblox :: any).ColorSequence.new(value)
	elseif kind == "NumberSequence" and got == "number" then
		return (roblox :: any).NumberSequence.new(value)
	elseif kind == "NumberRange" and got == "number" then
		return (roblox :: any).NumberRange.new(value)
	elseif value == nil and (kind == "Content" or kind == "PhysicalProperties") then
		return nil
	end
	mismatch(self, key, kind, value)
end

-- Store a property and tell everyone who cares. Internal code may call this directly.
local function store(self: any, key: string, value: any, member: any?)
	local props = self[PROPS]
	local old = props[key]
	if old == nil then
		old = self[INFO].defaults[key]
	end
	props[key] = value
	if old == value then
		return
	end
	local signals = self[SIGNALS]
	local machine = self[MACHINE]
	if self[INFO].isGui then
		machine.guiVersion += 1
	end
	if machine.onProperty and self[ZONE] then
		machine.onProperty(self, key, value)
	end
	member = member or self[INFO].members[key]
	if member and member.changed then
		member.changed(self, value, old)
	end
	if next(signals) then
		local s = signals[changedEvent(key)]
		if s then
			s:fire()
		end
		s = signals.Changed
		if s then
			-- Value objects pass their new value, everything else the property's name.
			s:fire(if self[INFO].isA.ValueBase then value else key)
		end
	end
end
Instances.store = store

------------------------------------------------------------------------------------------------
-- Tree
------------------------------------------------------------------------------------------------

local function zoneFor(parent: any): any
	if parent == nil then
		return nil
	end
	return if parent[INFO].name == "DataModel" then nil else parent[ZONE]
end

local function setZone(self: any, zone: any)
	local old = self[ZONE]
	if old == zone then
		return
	end
	self[ZONE] = zone
	for _, fn in self[INFO].zoned do
		fn(self, zone, old)
	end
	for _, child in table.clone(self[CHILDREN]) do
		if child[PARENT] == self then
			setZone(child, zone)
		end
	end
end
Instances.setZone = setZone

local function fireAncestry(self: any, moved: any, parent: any)
	fire(self, "AncestryChanged", moved, parent)
	for _, child in self[CHILDREN] do
		fireAncestry(child, moved, parent)
	end
end

local function eachDescendant(self: any, fn: (any) -> ())
	for _, child in self[CHILDREN] do
		fn(child)
		eachDescendant(child, fn)
	end
end
Instances.eachDescendant = eachDescendant

local function fireUp(parent: any, event: string, self: any)
	local node = parent
	while node do
		local s = node[SIGNALS][event]
		if s then
			s:fire(self)
			eachDescendant(self, function(d)
				s:fire(d)
			end)
		end
		node = node[PARENT]
	end
end

function Instances.setParent(self: any, parent: any)
	if self[LOCKED] then
		if parent == nil then
			return
		end
		error(`The Parent property of {fullName(self)} is locked, current parent: NULL, new parent {parent}`, 3)
	end
	local old = self[PARENT]
	if old == parent then
		return
	end
	if parent ~= nil then
		if not isInstance(parent) then
			error(`Unable to assign property Parent. Instance expected, got {Types.typeof(parent)}`, 3)
		end
		local node = parent
		while node do
			if node == self then
				error(
					`Attempt to set parent of {fullName(self)} to {fullName(parent)} would result in circular reference`,
					3
				)
			end
			node = node[PARENT]
		end
	end
	local machine = self[MACHINE]
	if old then
		fireUp(old, "DescendantRemoving", self)
		local siblings = old[CHILDREN]
		local i = table.find(siblings, self)
		if i then
			table.remove(siblings, i)
		end
	end
	self[PARENT] = parent
	if parent then
		table.insert(parent[CHILDREN], self)
	end
	if self[INFO].isGui then
		machine.guiVersion += 1
	end
	local wasIn = self[ZONE]
	setZone(self, zoneFor(parent))
	if machine.onParent then
		machine.onParent(self, parent, wasIn)
	end
	if old then
		fire(old, "ChildRemoved", self)
	end
	if parent then
		fire(parent, "ChildAdded", self)
		fireUp(parent, "DescendantAdded", self)
	end
	if self[PARENT] == parent then
		fireAncestry(self, self, parent)
	end
	local s = self[SIGNALS]["\1prop:Parent"]
	if s then
		s:fire()
	end
end

------------------------------------------------------------------------------------------------
-- Metatable
------------------------------------------------------------------------------------------------

local function findChild(self: any, name: string): any
	for _, child in self[CHILDREN] do
		if child[PROPS].Name == name then
			return child
		end
	end
	return nil
end
Instances.findChild = findChild

local meta = {}

function meta.__index(self: any, key: any): any
	local member = self[INFO].members[key]
	if member then
		local kind = member.kind
		if kind == "property" then
			if key == "Parent" then
				return self[PARENT]
			end
			return readProperty(self, member, key)
		elseif kind == "method" then
			return member.fn
		elseif kind == "event" then
			return signalOf(self, key)
		elseif kind == "missing" then
			local class = self[INFO].name
			return function(...)
				self[MACHINE].world:unmodelled(`{class}:{key}()`)
				return ClassDb.neutral(member.returns)
			end
		end
	end
	if type(key) == "string" and string.byte(key) == 1 then
		return nil -- one of the raw fields above, not set yet
	elseif key == "ClassName" then
		return self[INFO].name
	elseif key == "Changed" then
		return signalOf(self, "Changed")
	end
	local child = if type(key) == "string" then findChild(self, key) else nil
	if child then
		return child
	end
	if self[INFO].name == "DataModel" and type(key) == "string" then
		local service = self[MACHINE]:service(key, true)
		if service then
			return service
		end
	end
	error(`{tostring(key)} is not a valid member of {self[INFO].name} "{fullName(self)}"`, 2)
end

function meta.__newindex(self: any, key: any, value: any)
	if key == "Parent" then
		Instances.setParent(self, value)
		return
	end
	local member = self[INFO].members[key]
	if not member or member.kind ~= "property" then
		if type(key) == "string" and string.byte(key) == 1 then
			rawset(self, key, value)
			return
		end
		error(`{tostring(key)} is not a valid member of {self[INFO].name} "{fullName(self)}"`, 2)
	end
	if member.readOnly and not member.set then
		error(`Unable to assign property {key}. Property is read only`, 2)
	end
	value = coerce(self, member, key, value)
	if member.set then
		member.set(self, value)
	else
		store(self, key, value, member)
	end
end

function meta.__tostring(self: any): string
	return self[PROPS].Name
end

------------------------------------------------------------------------------------------------
-- Creation
------------------------------------------------------------------------------------------------

function Instances.create(machine: any, class: string): any
	local info = ClassDb.get(class)
	if not info then
		error(`Unable to create an Instance of type "{class}"`, 3)
	end
	machine.nextId += 1
	if machine.onMade then
		machine.onMade(machine)
	end
	local self = {
		[TYPE] = "Instance",
		[INFO] = info,
		[PROPS] = { Name = class },
		[CHILDREN] = {},
		[SIGNALS] = {},
		[ATTRIBUTES] = {},
		[MACHINE] = machine,
		[ID] = machine.idPrefix .. machine.nextId,
	}
	setmetatable(self, meta)
	for _, fn in info.created do
		fn(self)
	end
	return self
end

-- The `Instance` library of one machine.
function Instances.library(machine: any): any
	return {
		new = function(class: string, parent: any?): any
			local info = if type(class) == "string" then ClassDb.get(class) else nil
			if not info or info.service or class == "Instance" then
				error(`Unable to create an Instance of type "{tostring(class)}"`, 2)
			end
			local made = Instances.create(machine, class)
			if parent then
				made.Parent = parent
			end
			return made
		end,
		fromExisting = function(existing: any): any
			local copy = Instances.create(machine, existing[INFO].name)
			for k, v in existing[PROPS] do
				copy[PROPS][k] = v
			end
			return copy
		end,
	}
end

local function copyTree(self: any, machine: any, map: any): any?
	if self[PROPS].Archivable == false then
		return nil
	end
	local copy = Instances.create(machine, self[INFO].name)
	map[self] = copy
	for k, v in self[PROPS] do
		copy[PROPS][k] = v
	end
	copy[ATTRIBUTES] = table.clone(self[ATTRIBUTES])
	copy[TAGS] = if self[TAGS] then table.clone(self[TAGS]) else nil
	for _, child in self[CHILDREN] do
		local c = copyTree(child, machine, map)
		if c then
			c[PARENT] = copy
			table.insert(copy[CHILDREN], c)
		end
	end
	return copy
end

function Instances.clone(self: any): any?
	local map = {}
	local copy = copyTree(self, self[MACHINE], map)
	if copy then
		-- References inside the copied tree point at the copies; references outside it stay.
		for _, c in map do
			for k, v in c[PROPS] do
				if isInstance(v) and map[v] then
					c[PROPS][k] = map[v]
				end
			end
		end
	end
	return copy
end

------------------------------------------------------------------------------------------------
-- Instance methods
------------------------------------------------------------------------------------------------

local function isA(self: any, class: string): boolean
	return self[INFO].isA[class] == true
end
Instances.isA = isA

local M = {}

function M:IsA(class: string): boolean
	return isA(self, class)
end
M.isA = M.IsA

function M:GetChildren(): { any }
	return table.clone(self[CHILDREN])
end
M.children = M.GetChildren
M.getChildren = M.GetChildren

-- QueryDescendants selectors: "Part", "#Name", ".Tag", "[Property = value]", "[$Attribute = value]", joined without
-- spaces; "A > B" for a direct child, "A B"... for a descendant, commas for either.
local function matches(item: any, compound: string): boolean
	local class = string.match(compound, "^[%a_][%w_]*")
	if class and not item[INFO].isA[class] then
		return false
	end
	for name in string.gmatch(compound, "#([%w_]+)") do
		if item[PROPS].Name ~= name then
			return false
		end
	end
	for tag in string.gmatch(compound, "%.([%w_]+)") do
		if not (item[TAGS] and item[TAGS][tag]) then
			return false
		end
	end
	for test in string.gmatch(compound, "%[(.-)%]") do
		local attribute, name, value = string.match(test, "^%s*(%$?)([%w_]+)%s*=?%s*(.-)%s*$")
		local actual
		if attribute == "$" then
			actual = item[ATTRIBUTES][name]
		else
			local known = item[INFO].members[name]
			actual = if known then item[name] else nil
		end
		if actual == nil or (value ~= "" and tostring(actual) ~= string.gsub(value, "^[\"'](.*)[\"']$", "%1")) then
			return false
		end
	end
	return true
end

local function chainMatches(item: any, root: any, steps: { string }, i: number): boolean
	if not matches(item, steps[i]) then
		return false
	elseif i == 1 then
		return true
	end
	local direct = steps[i - 1] == ">"
	local before = if direct then i - 2 else i - 1
	local up = item[PARENT]
	while up and up ~= root do
		if chainMatches(up, root, steps, before) then
			return true
		elseif direct then
			return false
		end
		up = up[PARENT]
	end
	return false
end

function M:QueryDescendants(selector: string): { any }
	local chains = {}
	for part in string.gmatch(selector, "[^,]+") do
		local steps = {}
		-- Spaces inside [ ] belong to the test, not to the chain.
		local packed = string.gsub(part, "%b[]", function(test)
			return (string.gsub(test, "%s+", ""))
		end)
		for step in string.gmatch(string.gsub(packed, ">", " > "), "%S+") do
			table.insert(steps, step)
		end
		table.insert(chains, steps)
	end
	local found = {}
	Instances.eachDescendant(self, function(d)
		for _, steps in chains do
			if chainMatches(d, self, steps, #steps) then
				table.insert(found, d)
				break
			end
		end
	end)
	return found
end

function M:GetDescendants(): { any }
	local out = {}
	eachDescendant(self, function(d)
		table.insert(out, d)
	end)
	return out
end

function M:FindFirstChild(name: string, recursive: boolean?): any
	if type(name) ~= "string" then
		error("Argument 1 missing or nil", 2)
	end
	local child = findChild(self, name)
	if child or not recursive then
		return child
	end
	for _, c in self[CHILDREN] do
		local found = c:FindFirstChild(name, true)
		if found then
			return found
		end
	end
	return nil
end
M.findFirstChild = M.FindFirstChild

function M:FindFirstDescendant(name: string): any
	return M.FindFirstChild(self, name, true)
end

function M:FindFirstChildOfClass(class: string): any
	for _, c in self[CHILDREN] do
		if c[INFO].name == class then
			return c
		end
	end
	return nil
end

function M:FindFirstChildWhichIsA(class: string, recursive: boolean?): any
	for _, c in self[CHILDREN] do
		if isA(c, class) then
			return c
		end
		if recursive then
			local found = c:FindFirstChildWhichIsA(class, true)
			if found then
				return found
			end
		end
	end
	return nil
end

function M:FindFirstAncestor(name: string): any
	local node = self[PARENT]
	while node do
		if node[PROPS].Name == name then
			return node
		end
		node = node[PARENT]
	end
	return nil
end

function M:FindFirstAncestorOfClass(class: string): any
	local node = self[PARENT]
	while node do
		if node[INFO].name == class then
			return node
		end
		node = node[PARENT]
	end
	return nil
end

function M:FindFirstAncestorWhichIsA(class: string): any
	local node = self[PARENT]
	while node do
		if isA(node, class) then
			return node
		end
		node = node[PARENT]
	end
	return nil
end

function M:IsDescendantOf(ancestor: any): boolean
	local node = self[PARENT]
	while node do
		if node == ancestor then
			return true
		end
		node = node[PARENT]
	end
	return ancestor == nil
end
M.isDescendantOf = M.IsDescendantOf

function M:IsAncestorOf(descendant: any): boolean
	return M.IsDescendantOf(descendant, self)
end

function M:GetFullName(): string
	return fullName(self)
end

function M:GetDebugId(): string
	return self[ID]
end

function M:WaitForChild(name: string, timeout: number?): any
	local child = findChild(self, name)
	if child then
		return child
	end
	local machine = self[MACHINE]
	local started = machine.clock()
	local warned = false
	while true do
		machine.scheduler.library.wait()
		child = findChild(self, name)
		if child then
			return child
		end
		local waited = machine.clock() - started
		if timeout and waited >= timeout then
			return nil
		elseif not timeout and waited > 5 and not warned then
			warned = true
			machine:log("warn", `Infinite yield possible on '{fullName(self)}:WaitForChild("{name}")'`)
		end
	end
end

function M:Clone(): any
	return Instances.clone(self)
end
M.clone = M.Clone

function M:Destroy()
	if self[LOCKED] then
		return
	end
	fire(self, "Destroying")
	Instances.setParent(self, nil)
	self[LOCKED] = true
	for _, child in table.clone(self[CHILDREN]) do
		child:Destroy()
	end
	for _, s in self[SIGNALS] do
		s:disconnectAll()
	end
end
M.destroy = M.Destroy

function M:Remove()
	Instances.setParent(self, nil)
end
M.remove = M.Remove

function M:ClearAllChildren()
	for _, child in table.clone(self[CHILDREN]) do
		child:Destroy()
	end
end

local ATTRIBUTE_TYPES = {
	string = true,
	boolean = true,
	number = true,
	UDim = true,
	UDim2 = true,
	BrickColor = true,
	Color3 = true,
	Vector2 = true,
	Vector3 = true,
	CFrame = true,
	NumberSequence = true,
	ColorSequence = true,
	NumberRange = true,
	Rect = true,
	Font = true,
	EnumItem = true,
}

function M:SetAttribute(name: string, value: any)
	if value ~= nil and not ATTRIBUTE_TYPES[Types.typeof(value)] then
		error(`{Types.typeof(value)} is not a supported attribute type`, 2)
	end
	local attributes = self[ATTRIBUTES]
	if attributes[name] == value then
		return
	end
	attributes[name] = value
	local machine = self[MACHINE]
	if machine.onAttribute and self[ZONE] then
		machine.onAttribute(self, name, value)
	end
	fire(self, "AttributeChanged", name)
	fire(self, "\1attr:" .. name)
end

function M:GetAttribute(name: string): any
	return self[ATTRIBUTES][name]
end

function M:GetAttributes(): any
	return table.clone(self[ATTRIBUTES])
end

function M:GetAttributeChangedSignal(name: string): any
	return signalOf(self, "\1attr:" .. name)
end

-- Properties the layout works out. Machine compares them once a frame for whoever asked to hear of changes.
local LAID_OUT = {
	AbsoluteSize = true,
	AbsolutePosition = true,
	AbsoluteContentSize = true,
	AbsoluteCanvasSize = true,
	AbsoluteWindowSize = true,
	TextBounds = true,
	TextFits = true,
}

function M:GetPropertyChangedSignal(name: string): any
	local member = self[INFO].members[name]
	if name ~= "Parent" and (not member or member.kind ~= "property") then
		error(`{name} is not a valid property name.`, 2)
	end
	if LAID_OUT[name] then
		local watched = self[MACHINE].laidOut
		watched[self] = watched[self] or {}
		watched[self][name] = member.get(self)
	end
	return signalOf(self, changedEvent(name))
end

local function setTag(self: any, tag: string, on: boolean)
	local tags = self[TAGS]
	if not tags then
		tags = {}
		self[TAGS] = tags
	end
	if (tags[tag] == true) == on then
		return
	end
	tags[tag] = if on then true else nil
	local machine = self[MACHINE]
	if self[ZONE] then
		if machine.onTag then
			machine.onTag(self, tag, on)
		end
		machine:tagged(self, tag, on)
	end
end
Instances.setTag = setTag

function M:AddTag(tag: string)
	setTag(self, tag, true)
end
function M:RemoveTag(tag: string)
	setTag(self, tag, false)
end
function M:HasTag(tag: string): boolean
	local tags = self[TAGS]
	return tags ~= nil and tags[tag] == true
end
function M:GetTags(): { string }
	local out = {}
	for tag in self[TAGS] or {} do
		table.insert(out, tag)
	end
	return out
end

ClassDb.methods("Instance", M)
ClassDb.zone("Instance", function(self, zone, old)
	local tags = self[TAGS]
	if tags and (zone == nil) ~= (old == nil) then
		for tag in tags do
			self[MACHINE]:tagged(self, tag, zone ~= nil)
		end
	end
end)

return Instances
