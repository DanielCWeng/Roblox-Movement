--[[
	Reads the place as Studio gets it and says whether Studio would convert something in it on opening. Called by check.sh.
		lune run scripts/built_place [file]

	Studio converts the lighting of a file that doesn't say Technology = Unified: Soft instead of Realistic, brighter, without the
	exposure, and with a ColorGradingEffect of its own.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local file = process.args[1] or "build/ChessShenanigans.rbxl"
local lighting = roblox.deserializePlace(fs.readFile(file)):GetService("Lighting") :: any
local wanted = serde.decode("json", fs.readFile("default.project.json")).tree.Lighting

local wrong: { string } = {}

local function same(is: any, should: any): boolean
	if type(should) == "number" then
		return math.abs(is - should) < 1e-4
	elseif type(should) == "table" then
		return math.abs(is.R - should[1]) + math.abs(is.G - should[2]) + math.abs(is.B - should[3]) < 1e-3
	elseif type(should) == "string" then
		return is.Name == should
	end
	return is == should
end

local function compare(instance: any, properties: { [string]: any })
	for name, should in properties do
		local found, is = pcall(function()
			return instance[name]
		end)
		if not found or is == nil or not same(is, should) then
			table.insert(wrong, `{instance.Name}.{name} is {if found then tostring(is) else "missing"}`)
		end
	end
end

local chosen = wanted["$properties"]
chosen.Technology, chosen.LightingStyle = "Unified", "Realistic" -- whatever the project file says
compare(lighting, chosen)
for _, child in lighting:GetChildren() do
	local own = wanted[child.Name]
	if own then
		compare(child, own["$properties"])
	else
		table.insert(wrong, `Lighting has a {child.ClassName} "{child.Name}" that isn't ours`)
	end
end

if #wrong > 0 then
	print(`{file}: Studio will not show the light we chose:\n  {table.concat(wrong, "\n  ")}`)
	process.exit(1)
end
print("The place keeps its lighting.")
