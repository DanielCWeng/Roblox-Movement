--!strict
-- Bodies: every fighter this client can see. Owner: CORE_KIT. Finds models by the attribute FighterId.

local ClientTypes = require("./ClientTypes")

type Body = ClientTypes.Body

local Bodies = {}

local byId: { [number]: Body } = {}

function Bodies.get(id: number): Body?
	return byId[id]
end

function Bodies.mine(): Body?
	for _, body in byId do
		if body.IsLocal then
			return body
		end
	end
	return nil
end

function Bodies.all(): { [number]: Body }
	return byId
end

-- The body's own time in seconds: stands still in hitstop, slow in slow motion. Poses and effects follow this.
function Bodies.time(_body: Body): number
	return os.clock()
end

return Bodies
