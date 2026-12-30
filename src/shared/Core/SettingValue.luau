--!strict
--[[
	SettingValue: may a setting have this value? The server asks before it saves what a client sent, and the client before
	it believes what was saved. The list of settings: Config.Settings. Owner: MODES. Pure.
]]

export type Setting = {
	Id: string,
	Default: any,
	Range: { number }?,
	Choices: { string }?,
}

local MAX_BUTTONS = 24
local NAME_LENGTH = 16
local FULL = 1000 -- places of touch buttons are in thousandths of the safe area

local SettingValue = {}

local function places(value: any): any
	if type(value) ~= "table" then
		return nil
	end
	local kept, count = {}, 0
	for name, at in value do
		if
			type(name) ~= "string"
			or #name > NAME_LENGTH
			or type(at) ~= "table"
			or type(at[1]) ~= "number"
			or type(at[2]) ~= "number"
			or not (at[1] >= 0 and at[1] <= FULL and at[2] >= 0 and at[2] <= FULL)
		then
			return nil
		end
		count += 1
		kept[name] = { math.round(at[1]), math.round(at[2]) }
	end
	return if count <= MAX_BUTTONS then kept else nil
end

-- The value as it may be saved, or nil.
function SettingValue.check(setting: Setting, value: any): any
	if type(setting.Default) == "table" then
		return places(value)
	elseif type(value) ~= type(setting.Default) then
		return nil
	elseif setting.Choices then
		return if table.find(setting.Choices, value) then value else nil
	elseif setting.Range then
		local low, high = setting.Range[1], setting.Range[2]
		return if value >= low and value <= high then value else nil -- also refuses nan
	end
	return value
end

return SettingValue
