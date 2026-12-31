local Combos = require("../Combos")

return function(T)
	T.describe("Combos", function()
		for id, routes in Combos.Routes do
			for _, route in routes do
				T.it(`{id}: {route.Name}`, function()
					local damage, spare = Combos.walk(id, route)
					T.truthy(spare >= 1, `{Combos.names(id, route)} misses by {1 - spare} frames`)
					T.truthy(damage <= Combos.Cap, `{damage} damage is over the cap`)
					T.eq(Combos.miscount(id, route), nil, "the string says otherwise")
				end)
			end
		end
	end)
end
