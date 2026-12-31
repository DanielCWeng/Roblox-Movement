--!strict
-- Settings: four pages drawn from the list in Config/Settings. Everything counts at once; nothing has to be confirmed.

local Choosers = require("./Kit/Choosers")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Input = require("../Control/Input")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Pages = require("./Kit/Pages")
local Scroll = require("./Kit/Scroll")
local Settings = require("../Modes/Settings")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local NAME_SHARE = 0.42
local NAME_SHARE_NARROW = 0.32
local HINT_HIGH = 34 -- two lines

-- 0.65 of 0 to 1 is 65 %, 1.5 of 0.2 to 3 is 1.5, 70 is 70.
local function written(setting: any, value: number): string
	local range = setting.Range
	if range[1] == 0 and range[2] == 1 then
		return `{math.floor(value * 100 + 0.5)}%`
	elseif range[3] >= 1 then
		return tostring(value)
	end
	return string.format("%.2f", value)
end

local function control(page: Pages.Page, setting: any, props: { [string]: any })
	local id = setting.Id
	local value = Settings.get(id)
	local function changed(new: any)
		Settings.set(id, new)
	end
	props.Name = id
	if id == "ButtonPlaces" then
		props.Name = nil
		props.Text = Words.Edit
		props.Size = UDim2.fromOffset(150, Look.TileHeight)
		props.OnPress = function()
			page:open("MoveButtons")
		end
		Tile.new(props :: any)
	elseif setting.Range then
		Choosers.slider(props, setting.Range, value, function(number)
			return written(setting, number)
		end, changed)
	elseif setting.Choices then
		Choosers.choice(props, setting.Choices, value, changed)
	else
		props.Size = nil
		Choosers.switch(props, value, changed)
	end
end

return {
	Title = Words.Pages.Settings,
	Kind = "Side",
	page = function(page: Pages.Page)
		local tab = page.Keep.Tab or Words.SettingsPages[1].Id
		local ids, names = {}, {}
		for i, one in Words.SettingsPages do
			ids[i], names[i] = one.Id, one.Name
		end
		Choosers.choice({ Name = "Tab", Parent = page.Body }, ids, tab, function(new)
			page.Keep.Tab = new
			page.Keep.Scroll = Vector2.zero
			page:redraw()
		end, names)
		local top = Look.TileHeight + 12
		local list = Scroll({
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.new(1, 0, 1, -top),
			Gap = 0,
			Parent = page.Body,
		}, page.Keep)
		local stacked = page.Shape.Portrait and page.Shape.Compact
		local named = if page.Width < 520 then NAME_SHARE_NARROW else NAME_SHARE
		local order = 0
		for _, setting in Config.Settings do
			if setting.Page ~= tab or (setting.Only and setting.Only ~= Input.device()) then
				continue
			end
			order += 1
			local hint = Words.SettingHints[setting.Id]
			local simple = setting.Default == true or setting.Default == false
			local two = stacked and not simple
			local high = if two then (if hint then 112 else 92) elseif hint then 70 else 62
			local row = Make("Frame", {
				Name = `Row{setting.Id}`,
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, high),
				Parent = list,
			}, {
				Make("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = "Rule",
				}),
			})
			local share = if simple then 0.76 elseif two then 1 else named
			Write.fit(row, setting.Name, 12, {
				Name = "SettingName",
				Position = UDim2.fromOffset(4, if two then 6 elseif hint then 9 else 19),
				Size = UDim2.new(share, -14, 0, 24),
			})
			if hint then
				Write.line(row, hint, {
					Name = "Hint",
					TextSize = Look.Tiny,
					TextColor3 = "Quiet",
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top,
					Position = UDim2.fromOffset(4, if two then 28 else 32),
					Size = UDim2.new(share, -14, 0, HINT_HIGH),
				})
			end
			control(page, setting, {
				AnchorPoint = Vector2.new(1, if two then 1 else 0.5),
				Position = if two then UDim2.new(1, -6, 1, -6) else UDim2.new(1, -6, 0.5, 0),
				Size = UDim2.new(if two then 1 else 1 - named, -6, 0, Look.TileHeight),
				Parent = row,
			})
		end
		Tile.new({
			Parent = list,
			Text = Words.Normal,
			Sign = "Again",
			LayoutOrder = order + 1,
			Size = UDim2.fromOffset(210, Look.TileHeight),
			OnPress = function()
				for _, setting in Config.Settings do
					if setting.Page == tab then
						Settings.set(setting.Id, setting.Default)
					end
				end
				page:redraw()
			end,
		})
	end,
}
