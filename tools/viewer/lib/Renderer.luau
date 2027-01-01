--[[
	Renderer: collects frames and picture sheets into one scene file and runs the C++ renderer on it.
	The renderer is compiled the first time it is needed and whenever its sources change (render/build.sh).
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Meshes = require("./Meshes")

local Renderer = {}
Renderer.__index = Renderer

local HERE = debug.info(1, "s"):match('([^"%[%]]*)/[^/]*$') or "tools/viewer/lib"
local ROOT = HERE .. "/.."
local BUILD = ROOT .. "/.build"
local AT_ONCE = 8 -- frames in the renderer's memory; eight in full HD take about 400 MB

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

-- The shapes that these frames need, each once.
local function meshesIn(frames: { any }): { any }
	local list, known = {}, {}
	for _, frame in frames do
		for id in frame.meshes or {} do
			if not known[id] then
				known[id] = true
				table.insert(list, Meshes.shape(id))
			end
		end
	end
	return list
end

local function render(images: { any }, frames: { any }, assets: string?)
	for _, image in images do
		makeFolders(image.out)
		if fs.isFile(image.out) then
			fs.removeFile(image.out)
		end
	end
	local file = `{BUILD}/scene-{math.floor(os.clock() * 1e6) % 100000000}.json`
	fs.writeFile(file, serde.encode("json", { frames = frames, images = images, meshes = meshesIn(frames) }))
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
	for _, image in images do
		-- Lune calls a program that was killed a success, for example one that ran out of memory.
		if not fs.isFile(image.out) then
			error(`the renderer was stopped before it wrote {image.out}; is there enough memory?`)
		end
		print("wrote " .. image.out)
	end
end

-- Draws everything added so far, a few frames at a time.
function Renderer:draw(assets: string?)
	local images, frames = {}, {}
	for i, image in self.images do
		local known: { [number]: number } = {}
		for _, cell in image.cells do
			if not known[cell.frame] then
				table.insert(frames, self.frames[cell.frame + 1])
				known[cell.frame] = #frames - 1
			end
			cell.frame = known[cell.frame]
		end
		table.insert(images, image)
		if #frames >= AT_ONCE or i == #self.images then
			render(images, frames, assets)
			images, frames = {}, {}
		end
	end
	self.frames, self.images = {}, {}
end

return Renderer
