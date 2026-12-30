--!strict
--[[
	Animator: plays poses on a body by writing Transform on its joints, Motor6D or AnimationConstraint.
	Owner: CORE_KIT. Runs in PreSimulation, after Roblox's own animations. Nothing else writes Transform.

	Layers, low to high: Walk (idle, walk, sprint, from speed), Stance (block, carried props), Action (moves), Reaction
	(hits, falls), Scene. Lean, breath, flinch and face are added on top of whatever plays.
]]

local ClientTypes = require("../ClientTypes")

type Body = ClientTypes.Body

export type Options = {
	Speed: number?,
	FadeSeconds: number?, -- default 0.08
	From: number?, -- start this many seconds in
	Upper: boolean?, -- arms, head and torso only: the legs keep walking
	Mirror: boolean?,
}

local Animator = {}

-- Looks in the character's Poses first, then in SharedPoses. Unknown names warn once and play nothing.
function Animator.play(_body: Body, _pose: string, _layer: string, _options: Options?) end

function Animator.stop(_body: Body, _layer: string, _fadeSeconds: number?) end

function Animator.face(_body: Body, _name: string, _seconds: number?) end -- "Calm", "Shout", "Hurt", "Smug", "Shut"

-- A short jerk away from a blow, on top of everything else.
function Animator.flinch(_body: Body, _direction: Vector3, _strength: number) end

-- For previews, tests and scenes: put this exact pose on the joints now.
function Animator.apply(_model: Model, _character: string, _pose: string, _time: number) end

return Animator
