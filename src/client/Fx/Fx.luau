--!strict
--[[
	Fx: the shared effects. Owner: CORE_KIT. Everything is pooled, follows the look in docs/v3/ART.md, section 5, and
	scales itself down by distance, crowd and device. Characters combine these and add their own shapes.
	Colours are Color3. Every function returns at once.
]]

local ClientTypes = require("../ClientTypes")

local Fx = {}

-- The full stack of a hit: flash, streaks, ring, chips, victim shake, camera. weight as in Feel.Shake.
function Fx.impact(_at: CFrame, _weight: string, _color: Color3, _mine: boolean?) end
function Fx.blocked(_at: CFrame, _color: Color3) end
function Fx.ring(_at: CFrame, _radius: number, _seconds: number, _color: Color3) end
function Fx.squares(_at: CFrame, _count: number, _speed: number, _color: Color3) end -- paper squares, our sparks
function Fx.streaks(_at: CFrame, _count: number, _length: number, _color: Color3) end
function Fx.dust(_at: Vector3, _size: number) end
function Fx.crack(_at: Vector3, _radius: number, _seconds: number?) end -- the floor breaks along its squares
function Fx.debris(_at: Vector3, _count: number, _speed: number, _color: Color3?) end
function Fx.arrow(_from: Vector3, _to: Vector3, _width: number, _seconds: number, _color: Color3) end -- an analysis arrow
function Fx.square(_at: CFrame, _size: number, _seconds: number, _color: Color3) end -- a glowing square on the floor
function Fx.afterimage(_body: ClientTypes.Body, _color: Color3, _seconds: number?) end
function Fx.trail(
	_part: BasePart,
	_from: Vector3,
	_to: Vector3,
	_color: Color3,
	_seconds: number,
	_maid: ClientTypes.Maid
)
end
function Fx.badge(_body: ClientTypes.Body, _id: string) end -- Config.Art.Badges
function Fx.flash(_color: Color3, _strength: number, _seconds: number) end -- whole screen; obeys the Flashes setting
function Fx.speedLines(_strength: number, _seconds: number) end
function Fx.tint(_reason: string, _properties: { [string]: any }?, _fadeSeconds: number?) end -- colour correction; nil ends it

return Fx
