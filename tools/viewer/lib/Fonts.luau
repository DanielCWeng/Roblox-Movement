--[[
	Fonts: which open font stands in for each Roblox font, and how wide text is.
	Roblox draws Gotham with Montserrat itself; the others marked `near` are look-alikes for fonts that are not free.
	Widths come from .build/fonts.json, which the renderer writes from the font files.
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Renderer = require("./Renderer")

local Fonts = {}

local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/lib"

-- family -> weight -> file
local FAMILIES: { [string]: { [number]: string } } = {
	Montserrat = {
		[400] = "Montserrat-Regular",
		[500] = "Montserrat-Medium",
		[600] = "Montserrat-SemiBold",
		[700] = "Montserrat-Bold",
		[800] = "Montserrat-ExtraBold",
		[900] = "Montserrat-Black",
	},
	SourceSans = { [400] = "SourceSans3-Regular", [600] = "SourceSans3-SemiBold", [700] = "SourceSans3-Bold" },
	Arimo = { [400] = "Arimo-Regular", [700] = "Arimo-Bold" },
	Roboto = { [400] = "Roboto-Regular", [700] = "Roboto-Bold", [900] = "Roboto-Black" },
	RobotoMono = { [400] = "RobotoMono-Regular", [700] = "RobotoMono-Bold" },
	RobotoCondensed = { [400] = "RobotoCondensed-Regular", [700] = "RobotoCondensed-Bold" },
	Oswald = { [400] = "Oswald-Regular", [700] = "Oswald-Bold" },
	FredokaOne = { [400] = "FredokaOne-Regular" },
	LuckiestGuy = { [400] = "LuckiestGuy-Regular" },
	Bangers = { [400] = "Bangers-Regular" },
	PermanentMarker = { [400] = "PermanentMarker-Regular" },
	Nunito = { [400] = "Nunito-Regular", [700] = "Nunito-Bold", [900] = "Nunito-Black" },
	Ubuntu = { [400] = "Ubuntu-Regular", [700] = "Ubuntu-Bold" },
	TitilliumWeb = { [400] = "TitilliumWeb-Regular", [700] = "TitilliumWeb-Bold", [900] = "TitilliumWeb-Black" },
	Merriweather = { [400] = "Merriweather-Regular", [700] = "Merriweather-Bold", [900] = "Merriweather-Black" },
	Michroma = { [400] = "Michroma-Regular" },
	Sarpanch = { [400] = "Sarpanch-Regular", [900] = "Sarpanch-Black" },
	DenkOne = { [400] = "DenkOne-Regular" },
	Jura = { [700] = "Jura-Bold" },
	Inconsolata = { [400] = "Inconsolata-Regular", [700] = "Inconsolata-Bold" },
	PressStart2P = { [400] = "PressStart2P-Regular" },
	ComicNeue = { [700] = "ComicNeue-Bold" },
	Balthazar = { [400] = "Balthazar-Regular" },
	PatrickHand = { [400] = "PatrickHand-Regular" },
	Kalam = { [700] = "Kalam-Bold" },
	SpecialElite = { [400] = "SpecialElite-Regular" },
	AmaticSC = { [700] = "AmaticSC-Bold" },
	Creepster = { [400] = "Creepster-Regular" },
	GrenzeGotisch = { [700] = "GrenzeGotisch-Bold" },
	IndieFlower = { [400] = "IndieFlower-Regular" },
	PlayfairDisplay = { [900] = "PlayfairDisplay-Black" },
}

-- Roblox family file name (rbxasset://fonts/families/<name>.json) -> stand-in
local STAND_IN: { [string]: string } = {
	GothamSSm = "Montserrat",
	Montserrat = "Montserrat",
	BuilderSans = "Montserrat",
	BuilderExtended = "Montserrat",
	HighwayGothic = "Montserrat",
	SourceSansPro = "SourceSans",
	Arial = "Arimo",
	Arimo = "Arimo",
	LegacyArial = "Arimo",
	LegacyArimo = "Arimo",
	AccanthisADFStd = "Merriweather",
	ComicNeueAngular = "ComicNeue",
	Inconsolata = "Inconsolata",
	BuilderMono = "RobotoMono",
	Zekton = "Michroma",
	RomanAntique = "Merriweather",
	Balthazar = "Balthazar",
	Guru = "PlayfairDisplay",
	JosefinSans = "Nunito",
	Fondamento = "Balthazar",
}

local ENUM_FAMILY: { [string]: { any } } = {
	Legacy = { "Arimo", 400 },
	Arial = { "Arimo", 400 },
	ArialBold = { "Arimo", 700 },
	Arimo = { "Arimo", 400 },
	ArimoBold = { "Arimo", 700 },
	SourceSans = { "SourceSans", 400 },
	SourceSansBold = { "SourceSans", 700 },
	SourceSansSemibold = { "SourceSans", 600 },
	SourceSansLight = { "SourceSans", 400 },
	SourceSansItalic = { "SourceSans", 400 },
	Gotham = { "Montserrat", 400 },
	GothamMedium = { "Montserrat", 500 },
	GothamBold = { "Montserrat", 700 },
	GothamBlack = { "Montserrat", 900 },
	Montserrat = { "Montserrat", 400 },
	MontserratMedium = { "Montserrat", 500 },
	MontserratBold = { "Montserrat", 700 },
	MontserratBlack = { "Montserrat", 900 },
	BuilderSans = { "Montserrat", 400 },
	BuilderSansMedium = { "Montserrat", 500 },
	BuilderSansBold = { "Montserrat", 700 },
	BuilderSansExtraBold = { "Montserrat", 800 },
	Code = { "Inconsolata", 400 },
	RobotoMono = { "RobotoMono", 400 },
	Cartoon = { "ComicNeue", 700 },
	Arcade = { "PressStart2P", 400 },
	SciFi = { "Michroma", 400 },
	Fantasy = { "Balthazar", 400 },
	Antique = { "Merriweather", 400 },
	Garamond = { "Merriweather", 400 },
	Bodoni = { "PlayfairDisplay", 900 },
	Highway = { "Montserrat", 600 },
	JosefinSans = { "Nunito", 400 },
	Fondamento = { "Balthazar", 400 },
}

local metrics: any = nil

-- Before the game starts. Reading a file yields, and a game asking for AbsoluteSize can't wait for that.
function Fonts.load()
	if not metrics then
		local path = HERE .. "/../.build/fonts.json"
		if not fs.isFile(path) then
			Renderer.prepare()
		end
		metrics = serde.decode("json", fs.readFile(path))
	end
end

local function nearest(family: string, weight: number): string
	local list = FAMILIES[family]
	local best, bestGap = nil, math.huge
	for w, file in list do
		local gap = math.abs(w - weight)
		if gap < bestGap then
			best, bestGap = file, gap
		end
	end
	return best :: any
end

-- The font file for an Enum.Font or a Font value.
function Fonts.fromEnum(font: any): string
	local spec = ENUM_FAMILY[font.Name] or { font.Name, 400 }
	if not FAMILIES[spec[1]] then
		spec = { "Montserrat", 400 }
	end
	return nearest(spec[1], spec[2])
end

local function familyKey(family: string): string
	local name = string.match(family, "([%w_%-]+)%.json$") or string.match(family, "([%w_%-]+)$") or "Montserrat"
	return if FAMILIES[name] then name else (STAND_IN[name] or "Montserrat")
end

function Fonts.fromFace(face: any): string
	return nearest(familyKey(face.Family), face.Weight.Value)
end

-- A font from rich-text attributes (face="GothamBlack", family="rbxasset://...", weight="bold").
function Fonts.fromRich(base: string, attributes: { [string]: string }, bold: boolean): string
	local file = base
	if attributes.face then
		file = Fonts.fromEnum({ Name = attributes.face })
	elseif attributes.family then
		file = nearest(familyKey(attributes.family), 400)
	end
	local weight = tonumber(attributes.weight)
		or (
			if attributes.weight == "heavy"
				then 900
				elseif attributes.weight == "bold" then 700
				elseif attributes.weight == "medium" then 500
				else nil
		)
	if bold or weight then
		for family, list in FAMILIES do
			for w, f in list do
				if f == file then
					local target = weight or (if w >= 700 then w else 700)
					return nearest(family, target)
				end
			end
		end
	end
	return file
end

-- Text width at a pixel size, and the font's ascent as a share of the line height.
function Fonts.width(file: string, size: number, text: string): number
	local m = metrics.fonts[file]
	local total = 0
	for _, code in utf8.codes(text) do
		total += m.advance[tostring(code)] or metrics.fallback[tostring(code)] or 0.62
	end
	return total * size
end

function Fonts.ascent(file: string): number
	return metrics.fonts[file].ascent
end

return Fonts
