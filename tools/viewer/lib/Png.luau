--[[
	Png: writes a picture out of a buffer of bytes, three for each pixel. For pictures that are drawn here instead of in
	the renderer: plans, maps of numbers.
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local Png = {}

local TABLE: { number } = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		c = if bit32.band(c, 1) == 1 then bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) else bit32.rshift(c, 1)
	end
	TABLE[i] = c
end

local function check(data: string): number
	local c = 0xFFFFFFFF
	for i = 1, #data do
		c = bit32.bxor(TABLE[bit32.band(bit32.bxor(c, string.byte(data, i)), 0xFF)], bit32.rshift(c, 8))
	end
	return bit32.bxor(c, 0xFFFFFFFF)
end

local function chunk(kind: string, data: string): string
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", check(kind .. data))
end

-- pixels: red, green, blue, row after row from the top left.
function Png.write(path: string, pixels: buffer, width: number, height: number)
	local rows = buffer.create(height * (width * 3 + 1))
	for y = 0, height - 1 do
		buffer.copy(rows, y * (width * 3 + 1) + 1, pixels, y * width * 3, width * 3)
	end
	fs.writeFile(
		path,
		"\137PNG\r\n\26\n"
			.. chunk("IHDR", string.pack(">I4I4BBBBB", width, height, 8, 2, 0, 0, 0))
			.. chunk("IDAT", serde.compress("zlib", buffer.tostring(rows)))
			.. chunk("IEND", "")
	)
end

return Png
