local fs = require("@lune/fs")
local Config = require("../../src/shared/Config")
local Badges = require("../../src/shared/Util/Badges")
local OpeningTracker = require("../../src/shared/Core/OpeningTracker")

-- Every .luau file under `dir`, recursively.
local function luauFiles(dir: string, out: { string }?): { string }
	local list = out or {}
	for _, name in fs.readDir(dir) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			luauFiles(path, list)
		elseif string.match(name, "%.luau$") then
			table.insert(list, path)
		end
	end
	return list
end

local BADGES = {
	"Brilliant",
	"Great",
	"Best",
	"Excellent",
	"Good",
	"Book",
	"Inaccuracy",
	"Mistake",
	"Miss",
	"Blunder",
}

return function(T)
	local A = Config.Annotations

	T.describe("Annotation badges", function()
		T.it("every annotation key used anywhere in src exists in Config.Annotations", function()
			local used = 0
			for _, path in luauFiles("src") do
				local src = fs.readFile(path)
				for _, pattern in { 'annotate%(%s*[^,%)]+,%s*"([%w_]+)"', 'Annotations%.show%(%s*[^,%)]+,%s*"([%w_]+)"' } do
					for key in string.gmatch(src, pattern) do
						used += 1
						local spec = A[key]
						T.truthy(type(spec) == "table" and spec.Color ~= nil, path .. ' uses unknown annotation "' .. key .. '"')
					end
				end
			end
			T.truthy(used >= 10, "expected to find the annotation call sites, found " .. used)
		end)
		T.it("all ten badges exist, each with a colour and exactly one of Text or Icon", function()
			for _, key in BADGES do
				local spec = A[key]
				T.truthy(type(spec) == "table", key .. " missing")
				T.eq(#spec.Color, 3, key .. " colour")
				T.truthy((spec.Text ~= nil) ~= (spec.Icon ~= nil), key .. " needs Text or Icon")
				if spec.Icon then
					T.truthy(Badges.Icons[spec.Icon] ~= nil, key .. " icon " .. spec.Icon)
				end
			end
		end)
		T.it("the old keys are gone (Dubious was renamed Inaccuracy)", function()
			T.eq(A.Dubious, nil)
		end)
		T.it("symbols are white except on Inaccuracy (dark brown)", function()
			T.eq(table.concat(A.SymbolColor, ","), "255,255,255")
			for _, key in BADGES do
				if key == "Inaccuracy" then
					T.eq(table.concat(A[key].SymbolColor, ","), "65,36,2")
				else
					T.eq(A[key].SymbolColor, nil, key)
				end
			end
		end)
		T.it("look settings are in range", function()
			T.truthy(A.SymbolPadding >= 0.1 and A.SymbolPadding <= 0.2, "padding about 15%")
			T.truthy(A.OuterRingPixels >= 2 and A.OuterRingPixels <= 3, "dark ring 2-3 px")
			T.truthy(A.MinPixels >= 36 and A.MinPixels <= 48, "min size about 40 px")
			T.near(A.StackWindowSeconds, 0.3, 1e-9)
		end)
	end)

	T.describe("Badge icons", function()
		for name in Badges.Icons do
			T.it(name .. " rasterises to strips inside its box", function()
				local spans = Badges.spans(name, A.IconRows)
				T.truthy(#spans > 0)
				local symbolArea = 0
				for _, s in spans do
					T.truthy(s.X0 >= 0 and s.X1 <= 1 and s.Y0 >= 0 and s.Y1 <= 1 + 1e-9, "inside 0..1")
					T.truthy(s.X1 > s.X0 and s.Y1 > s.Y0, "non-empty")
					if s.Kind == "Symbol" then
						symbolArea += (s.X1 - s.X0) * (s.Y1 - s.Y0)
					end
				end
				-- Bold enough to read at 40 px, but not a solid block.
				T.truthy(symbolArea > 0.15 and symbolArea < 0.75, string.format("%s fills %.2f", name, symbolArea))
			end)
		end
		T.it("the star is left-right symmetric", function()
			local left, right = 0, 0
			for _, s in Badges.spans("Star", 64) do
				local h = s.Y1 - s.Y0
				left += math.max(0, math.min(s.X1, 0.5) - s.X0) * h
				right += math.max(0, s.X1 - math.max(s.X0, 0.5)) * h
			end
			T.near(left, right, 0.01)
		end)
		T.it("the star has a hole-free centre and its top point at the top", function()
			local spans = Badges.spans("Star", 64)
			local top = math.huge
			local centreCovered = false
			for _, s in spans do
				top = math.min(top, s.Y0)
				if s.Y0 <= 0.55 and s.Y1 >= 0.55 and s.X0 <= 0.5 and s.X1 >= 0.5 then
					centreCovered = true
				end
			end
			T.truthy(top < 0.1)
			T.truthy(centreCovered)
		end)
	end)

	T.describe("Badge stacking", function()
		local W = A.StackWindowSeconds
		T.it("a lone badge takes the bottom slot", function()
			T.eq(Badges.pickSlot({}, 10, W), 0)
		end)
		T.it("two badges within 0.3 s stack", function()
			T.eq(Badges.pickSlot({ { firedAt = 10, slot = 0 } }, 10.2, W), 1)
			T.eq(Badges.pickSlot({ { firedAt = 10, slot = 0 }, { firedAt = 10.1, slot = 1 } }, 10.2, W), 2)
		end)
		T.it("a badge after the window takes the bottom slot again", function()
			T.eq(Badges.pickSlot({ { firedAt = 10, slot = 0 } }, 10.5, W), 0)
		end)
		T.it("fills the lowest free slot", function()
			T.eq(Badges.pickSlot({ { firedAt = 10, slot = 1 } }, 10.1, W), 0)
		end)
	end)

	T.describe("Book (opening move)", function()
		local gap = A.BookNewFightAfterSeconds
		T.it("only the first landed hit of a fight is Book", function()
			local t = OpeningTracker.new()
			T.truthy(OpeningTracker.record(t, 1, 2, 0, true, gap))
			T.falsy(OpeningTracker.record(t, 1, 2, 0.3, true, gap))
			T.falsy(OpeningTracker.record(t, 2, 1, 0.6, true, gap), "either direction is the same fight")
		end)
		T.it("blocked or dodged contact starts the fight but isn't Book", function()
			local t = OpeningTracker.new()
			T.falsy(OpeningTracker.record(t, 1, 2, 0, false, gap))
			T.truthy(OpeningTracker.record(t, 1, 2, 1, true, gap))
		end)
		T.it("a long break starts a new fight", function()
			local t = OpeningTracker.new()
			OpeningTracker.record(t, 1, 2, 0, true, gap)
			T.falsy(OpeningTracker.record(t, 1, 2, gap - 0.1, true, gap))
			T.truthy(OpeningTracker.record(t, 1, 2, 2 * gap, true, gap))
		end)
		T.it("different pairs are different fights", function()
			local t = OpeningTracker.new()
			T.truthy(OpeningTracker.record(t, 1, 2, 0, true, gap))
			T.truthy(OpeningTracker.record(t, 1, 3, 0, true, gap))
		end)
	end)
end
