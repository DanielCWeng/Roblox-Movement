-- Command-line arguments: words, --flags and --name value pairs.
local Args = {}
Args.__index = Args

local SWITCHES = {
	hitboxes = true,
	core = true,
	faces = true,
	echo = true,
	studio = true,
	help = true,
	gui = true,
	still = true,
	lock = true,
	quick = true,
	short = true,
	direct = true,
	meter = true,
	awake = true,
	bay = true,
	empty = true,
}

function Args.parse(list: { string }): any
	local self = setmetatable({ words = {}, options = {} }, Args)
	local i = 1
	while i <= #list do
		local name = string.match(list[i], "^%-%-(.+)$")
		if not name then
			table.insert(self.words, list[i])
		elseif SWITCHES[name] then
			self.options[name] = true
		else
			i += 1
			if list[i] == nil then
				error(`--{name} needs a value`, 0)
			end
			self.options[name] = list[i]
		end
		i += 1
	end
	return self
end

-- The options every command shares, for Stage.new; extra ones win.
function Args:stage(extra: { [string]: any }?): { [string]: any }
	local o = self.options
	local out = {
		project = o.project,
		assets = o.assets,
		echo = o.echo,
		studio = o.studio,
		set = self:list("set", {}),
		meshes = self:list("meshes"),
		joints = o.joints,
		signals = o.signals,
	}
	for key, value in extra or {} do
		out[key] = value
	end
	return out
end

function Args:text(name: string, fallback: any): any
	local v = self.options[name]
	return if v == nil then fallback else v
end

function Args:number(name: string, fallback: any): any
	local v = self.options[name]
	if v == nil then
		return fallback
	end
	return tonumber(v) or error(`--{name} must be a number, not "{v}"`, 0)
end

function Args:list(name: string, fallback: any): any
	local v = self.options[name]
	if v == nil then
		return fallback
	end
	local out = {}
	for piece in string.gmatch(v, "[^,]+") do
		table.insert(out, (string.match(piece, "^%s*(.-)%s*$")))
	end
	return out
end

-- Evenly spaced times, or the ones given with --times.
function Args:times(length: number, frames: number): { number }
	local given = self:list("times")
	local out = {}
	if given then
		for i, t in given do
			out[i] = tonumber(t) or error(`--times: "{t}" is not a number`, 0)
		end
		return out
	end
	length, frames = self:number("length", length), self:number("frames", frames)
	for i = 0, frames - 1 do
		out[i + 1] = length * i / math.max(1, frames - 1)
	end
	return out
end

return Args
