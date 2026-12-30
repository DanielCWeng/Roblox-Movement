--[[
	Renderer: collects frames and picture sheets into one scene file and runs the C++ renderer on it.
	The renderer is compiled the first time it is needed and whenever its sources change (render/build.sh).
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Renderer = {}
Renderer.__index = Renderer

local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/lib"
local ROOT = HERE .. "/.."
local BUILD = ROOT .. "/.build"

function Renderer.prepare()
	local result = process.exec("bash", { ROOT .. "/render/build.sh" }, { stdio = { stderr = "inherit" } })
	if not result.ok then
		error("the renderer did not compile:\n" .. result.stderr)
	end
end

function Renderer.new(): any
	return setmetatable({ frames = {}, images = {}, missing = {} }, Renderer)
end

-- Adds a frame (Export.frame) and returns its number.
function Renderer:add(frame: any): number
	table.insert(self.frames, frame)
	return #self.frames - 1
end

-- One picture file showing one frame.
function Renderer:still(path: string, frame: any)
	local index = self:add(frame)
	table.insert(
		self.images,
		{ out = path, w = frame.w, h = frame.h, cells = { { x = 0, y = 0, w = frame.w, h = frame.h, frame = index } } }
	)
end

--[[
	One picture file with many frames in a grid, each with a caption.
	cells: { { frame, label } }, options: { columns, cellWidth, title }
]]
function Renderer:sheet(path: string, cells: { any }, options: any)
	local columns = math.min(options.columns or 4, #cells)
	local first = cells[1].frame
	local cw = options.cellWidth or math.min(first.w, 480)
	local ch = math.round(cw * first.h / first.w)
	local caption = 22
	local top = if options.title then 34 else 0
	local gap = 4
	local rows = math.ceil(#cells / columns)
	local image: any = {
		out = path,
		w = columns * (cw + gap) + gap,
		h = top + rows * (ch + caption + gap) + gap,
		cells = {},
		labels = {},
	}
	if options.title then
		table.insert(image.labels, { x = 10, y = 24, text = options.title, size = 20 })
	end
	for i, cell in cells do
		local x = gap + ((i - 1) % columns) * (cw + gap)
		local y = top + gap + ((i - 1) // columns) * (ch + caption + gap)
		table.insert(image.cells, { x = x, y = y + caption, w = cw, h = ch, frame = self:add(cell.frame) })
		table.insert(image.labels, { x = x + 4, y = y + 16, text = cell.label, size = 15 })
	end
	table.insert(self.images, image)
end

local function makeFolders(path: string)
	local folder = string.match(path, "^(.*)/[^/]+$")
	if folder and folder ~= "" and not fs.isDir(folder) then
		makeFolders(folder)
		fs.writeDir(folder)
	end
end

-- Draws everything added so far.
function Renderer:draw(assets: string?)
	if #self.images == 0 then
		return
	end
	for _, image in self.images do
		makeFolders(image.out)
	end
	local file = `{BUILD}/scene-{math.floor(os.clock() * 1e6) % 100000000}.json`
	fs.writeFile(file, serde.encode("json", { frames = self.frames, images = self.images }))
	local args = { "-n", "10", BUILD .. "/render", file, "--fonts", ROOT .. "/fonts" }
	if assets then
		table.insert(args, "--assets")
		table.insert(args, assets)
	end
	local result = process.exec("nice", args, { stdio = { stderr = "inherit" } })
	if not process.env.VIEWER_KEEP_SCENE then
		fs.removeFile(file)
	end
	if not result.ok then
		error("the renderer failed")
	end
	for _, image in self.images do
		print("wrote " .. image.out)
	end
	self.frames, self.images = {}, {}
end

return Renderer
