--[[
	ClassDb: what every engine class has. Properties, types and defaults come from Lune's reflection database;
	methods and events from lib/api.json (see gen_api.py). The behaviour itself is registered by the other modules:

	  ClassDb.method("Instance", "Destroy", fn)    fn(self, ...)
	  ClassDb.getter("BasePart", "Position", fn)   computed property
	  ClassDb.setter("BasePart", "CFrame", fn)     fn(self, value) replaces the plain store
	  ClassDb.onChange("Humanoid", "Health", fn)   fn(self, value) after the store
	  ClassDb.created("Humanoid", fn)              runs when an object of the class is made
	  ClassDb.zone("BasePart", fn)                 fn(self, newZone, oldZone): entered or left a service

	A class member that exists in the engine but is not modelled warns once and returns a neutral value; one that
	does not exist raises the same error as the engine. That is how the viewer catches misspelt members.
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Types = require("./Types")

local Enum = roblox.Enum :: any

local ClassDb = {}

local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/lib"
local reflection = roblox.getReflectionDatabase()
local api = serde.decode("json", fs.readFile(HERE .. "/api.json"))

export type Info = {
	name: string,
	super: Info?,
	isA: { [string]: boolean },
	members: { [string]: any },
	defaults: { [string]: any },
	created: { (any) -> () },
	zoned: { (any, any, any) -> () },
	creatable: boolean,
	service: boolean,
	isGui: boolean,
}

local infos: { [string]: Info } = {}
local behaviours: { [string]: any } = {}

local function behaviour(class: string): any
	local b = behaviours[class]
	if not b then
		b = { methods = {}, getters = {}, setters = {}, changes = {}, created = {}, zoned = {} }
		behaviours[class] = b
	end
	return b
end

function ClassDb.method(class: string, name: string, fn: any)
	behaviour(class).methods[name] = fn
end
function ClassDb.methods(class: string, list: { [string]: any })
	for name, fn in list do
		behaviour(class).methods[name] = fn
	end
end
function ClassDb.getter(class: string, name: string, fn: any)
	behaviour(class).getters[name] = fn
end
function ClassDb.setter(class: string, name: string, fn: any)
	behaviour(class).setters[name] = fn
end
function ClassDb.onChange(class: string, name: string, fn: any)
	behaviour(class).changes[name] = fn
end
function ClassDb.created(class: string, fn: any)
	table.insert(behaviour(class).created, fn)
end
function ClassDb.zone(class: string, fn: any)
	table.insert(behaviour(class).zoned, fn)
end

-- Property values the reflection database has no default for, because they are never saved in a file.
local EXTRA_DEFAULTS: { [string]: any } = {
	number = 0,
	string = "",
	boolean = false,
	Vector2 = roblox.Vector2.zero,
	Vector3 = roblox.Vector3.zero,
	CFrame = roblox.CFrame.identity,
	Color3 = roblox.Color3.new(),
	UDim2 = roblox.UDim2.new(),
}

local NO_KEY = (Enum.KeyCode :: any)["None"]

-- Enum properties the reflection database leaves out and whose engine default is not the enum's lowest value (which
-- is what Instances falls back to). Values are those of Instance.new, not of Studio's Insert menu.
local ENUM_DEFAULTS: { [string]: { [string]: any } } = {
	UIGridStyleLayout = {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
	},
	UIListLayout = { FillDirection = Enum.FillDirection.Vertical },
	UITableLayout = { FillDirection = Enum.FillDirection.Vertical },
	BasePart = { Material = Enum.Material.Plastic },
	Decal = { Face = Enum.NormalId.Front },
	SurfaceGui = { Face = Enum.NormalId.Front },
}

local function definition(name: string): any?
	local ok, class = pcall(function()
		return reflection:GetClass(name)
	end)
	return if ok then class else nil
end

local NUMERIC = { Float32 = "number", Float64 = "number", Int32 = "number", Int64 = "number" }
local TYPES = {
	String = "string",
	Bool = "boolean",
	ContentId = "string",
	BinaryString = "string",
	SharedString = "string",
	Ref = "Instance",
}

local function normalise(datatype: string): string
	return NUMERIC[datatype] or TYPES[datatype] or datatype
end

function ClassDb.get(name: string): Info?
	local existing = infos[name]
	if existing then
		return existing
	end
	local class = definition(name)
	local members = api[name]
	if not class and not members then
		return nil
	end
	local superName = if class then class.Superclass else "Instance"
	if name == "Instance" then
		superName = nil
	elseif superName == nil or superName == "Object" then
		superName = "Instance"
	end
	local super = if superName then ClassDb.get(superName) else nil
	local info: Info = {
		name = name,
		super = super,
		isA = if super then table.clone(super.isA) else {},
		members = if super then table.clone(super.members) else {},
		defaults = if super then table.clone(super.defaults) else {},
		created = if super then table.clone(super.created) else {},
		zoned = if super then table.clone(super.zoned) else {},
		creatable = true,
		service = false,
		isGui = false,
	}
	info.isA[name] = true
	if class then
		for _, tag in class.Tags or {} do
			if tag == "NotCreatable" then
				info.creatable = false
			elseif tag == "Service" then
				info.service = true
			end
		end
		for key, p in class.Properties do
			if p.Scriptability ~= "None" and not info.members[key] then
				local kind = normalise(p.Datatype)
				info.members[key] = { kind = "property", type = kind, readOnly = p.Scriptability == "Read" }
				if info.defaults[key] == nil and EXTRA_DEFAULTS[kind] ~= nil then
					info.defaults[key] = EXTRA_DEFAULTS[kind]
				end
			end
		end
		for key, value in class.DefaultProperties do
			-- The database's name for "no key" is not the documented one.
			info.defaults[key] = if value == NO_KEY then Types.UnknownKey else value
		end
	end
	for key, value in ENUM_DEFAULTS[name] or {} do
		info.defaults[key] = value
	end
	if members then
		for key, declared in members.props or {} do
			if not info.members[key] then
				local bare = declared:gsub("%?$", "")
				local kind = if string.sub(bare, 1, 4) == "Enum" and #bare > 4
					then "Enum." .. string.sub(bare, 5)
					elseif string.find(bare, "%->") then "function"
					elseif
						bare == "number"
						or bare == "string"
						or bare == "boolean"
						or typeof((roblox :: any)[bare]) ~= "nil"
					then bare
					elseif api[bare] then "Instance"
					else "any"
				info.members[key] = { kind = "property", type = kind, readOnly = false }
				if info.defaults[key] == nil and EXTRA_DEFAULTS[kind] ~= nil then
					info.defaults[key] = EXTRA_DEFAULTS[kind]
				end
			end
		end
		for key, returns in members.methods or {} do
			info.members[key] = { kind = "missing", returns = returns }
		end
		for _, key in members.events or {} do
			info.members[key] = { kind = "event" }
		end
	end
	local b = behaviours[name]
	if b then
		for key, fn in b.methods do
			info.members[key] = { kind = "method", fn = fn }
		end
		local function override(key: string, field: string, fn: any)
			local m = table.clone(info.members[key] or { kind = "property", type = "any", readOnly = false })
			m[field] = fn
			info.members[key] = m
		end
		for key, fn in b.getters do
			override(key, "get", fn)
		end
		for key, fn in b.setters do
			override(key, "set", fn)
		end
		for key, fn in b.changes do
			override(key, "changed", fn)
		end
		for _, fn in b.created do
			table.insert(info.created, fn)
		end
		for _, fn in b.zoned do
			table.insert(info.zoned, fn)
		end
	end
	-- Changes to these invalidate the GUI layout.
	info.isGui = info.isA.GuiBase2d == true or info.isA.UIBase == true
	infos[name] = info
	return info
end

-- The neutral value a method that is not modelled returns.
function ClassDb.neutral(returns: string): any
	if returns == "boolean" then
		return false
	elseif returns == "number" then
		return 0
	elseif returns == "string" then
		return ""
	elseif string.sub(returns, 1, 1) == "{" then
		return {}
	elseif returns == "CFrame" then
		return roblox.CFrame.identity
	elseif returns == "Vector3" then
		return roblox.Vector3.zero
	end
	return nil
end

return ClassDb
