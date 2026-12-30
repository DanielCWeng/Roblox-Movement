-- Music as lines of signs: how they are read, and that nobody has miscounted.
local MusicLine = require("../../src/shared/Core/MusicLine")
local fs = require("@lune/fs")

local function heard(track: any, from: number, to: number): string
	local list = {}
	for step = from, to do
		local loud, semitones = MusicLine.note(track, step)
		table.insert(list, if loud then `{loud}/{semitones}` else "-")
	end
	return table.concat(list, " ")
end

return function(T)
	T.describe("MusicLine", function()
		T.it("reads strokes, quiet strokes, pauses and notes", function()
			local track = { Id = 1, Notes = { 0, 3, 7 }, Lines = { "xo.13..........." } }
			T.eq(heard(track, 0, 5), "1/0 0.45/0 - 1/0 1/7 -")
			T.eq(heard(track, 16, 17), "1/0 0.45/0", "from the start again")
		end)
		T.it("plays its lines in turn, or as Bars says", function()
			local lines = { "x...............", "................" }
			T.eq(heard({ Id = 1, Lines = lines }, 16, 16), "-")
			T.eq(heard({ Id = 1, Lines = lines }, 32, 32), "1/0")
			local barred = { Id = 1, Lines = lines, Bars = { 2, 2, 1 } }
			T.eq(heard(barred, 0, 0) .. heard(barred, 16, 16) .. heard(barred, 32, 32), "--1/0")
		end)
		T.it("a note that isn't there is a pause, not an error", function()
			T.eq(heard({ Id = 1, Notes = { 0 }, Lines = { "9..............." } }, 0, 0), "-")
			T.eq(heard({ Id = 1, Lines = { "1..............." } }, 0, 0), "-")
		end)
		T.it("every written line in the game has sixteen steps", function()
			local files = { "src/client/Sound/Songs.luau" }
			for _, id in fs.readDir("src/client/Characters") do
				local path = `src/client/Characters/{id}/Sounds.luau`
				if fs.isDir(`src/client/Characters/{id}`) and fs.isFile(path) then
					table.insert(files, path)
				end
			end
			local count = 0
			for _, path in files do
				for lines in string.gmatch(fs.readFile(path), "Lines = (%b{})") do
					for line in string.gmatch(lines, '"([^"]*)"') do
						count += 1
						T.eq(#line, MusicLine.Steps, `{path}: {line}`)
						T.truthy(not string.find(line, "[^xo%.1-9]"), `{path}: {line}`)
					end
				end
			end
			T.truthy(count > 20)
		end)
	end)
end
