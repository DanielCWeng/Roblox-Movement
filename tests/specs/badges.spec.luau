local Art = require("../../src/shared/Config/Art")
local BadgeIcons = require("../../src/shared/Core/BadgeIcons")

return function(T)
	T.describe("badges", function()
		T.it("every badge has a colour and exactly one sign", function()
			for id, badge in Art.Badges :: any do
				T.eq(#badge.Color, 3)
				T.truthy((badge.Sign == nil) ~= (badge.Icon == nil), id)
				T.truthy(badge.Icon == nil or BadgeIcons.Icons[badge.Icon] ~= nil, `{id} icon`)
			end
		end)

		T.it("icons stay inside their box and have something to draw", function()
			for name in BadgeIcons.Icons do
				local spans = BadgeIcons.spans(name, Art.BadgeShow.IconRows)
				T.truthy(#spans > 5, name)
				for _, span in spans do
					T.truthy(span.X0 >= -0.001 and span.X1 <= 1.001 and span.Y0 >= 0 and span.Y1 <= 1.001, name)
				end
			end
		end)
	end)
end
