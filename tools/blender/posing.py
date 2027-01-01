"""
Writes an animation down the way Anim/Posture does in the game: where hands and feet are, which way a blade points, how the body
leans. What Blender adds: every part of the body has keys of its own, so hips, chest, head, arms and feet needn't start and stop
together; curves run through keys without stopping; arms swing around the shoulder, so blades travel in arcs.

    move = Move(body, "M1_1", 24, contact=10, faces={0: "Fierce"})
    move.trunk("Root", [(0, (-13, -24, 0, 0, -0.2, -0.24)), (5, (...), "Out"), (10, (...), "In")])
    move.foot("Left", [(0, (-0.4, -1.0, 0, 0, 6)), ...])
    move.arm("Left", [(0, hand, blade, elbow), (10, hand, blade, elbow, "In"), ...])

All places are seen from the floor under the body, in the game's directions: studs, x right, y up, -z ahead. The last entry of a
key says how the motion arrives there; without one it passes through. Trunk first: arms and feet are worked out from it.
"""

import math

import bpy
from mathutils import Matrix, Vector

import gamerig
from gamerig import BASIS, GOALS

FLOW = ("BEZIER", "AUTO")  # passes through
EASES = {
    "In": ("CUBIC", "EASE_IN"),  # arrives at full speed: a blow
    "Whip": ("QUINT", "EASE_IN"),  # the same, later and harder
    "Out": ("CUBIC", "EASE_OUT"),  # leaves at full speed, settles
    "InOut": ("SINE", "EASE_IN_OUT"),
    "Linear": ("LINEAR", "AUTO"),
    "Over": ("BACK", "EASE_OUT"),  # a little past it and back
}
# As in Anim/Posture
UPPER_ARM, LOWER_ARM, ARM_SIDE = 0.728, 0.885, 0.5
ANKLE_HEIGHT, TOES = 0.252, 0.45
TURN = BASIS.to_3x3()


def to_blender(rotation):
    return TURN @ rotation @ TURN.transposed()


def to_game(rotation):
    return TURN.transposed() @ rotation @ TURN


def turned(x, y, z):
    """CFrame.Angles, in degrees."""
    a, b, c = (Matrix.Rotation(math.radians(angle), 3, axis) for angle, axis in ((x, "X"), (y, "Y"), (z, "Z")))
    return a @ b @ c


def around(degrees, v):
    """A place or a direction on a body that has turned so far to the left."""
    return tuple(turned(0, degrees, 0) @ Vector(v))


def upright(main, second):
    """A frame whose z is `main` and whose y is as close to `second` as it can be."""
    z = main.normalized()
    y = second - z * second.dot(z)
    y = y.normalized() if y.length > 1e-3 else z.cross(Vector((1, 0, 0))).normalized()
    return Matrix((y.cross(z), y, z)).transposed()


def reach(way, side, elbow):
    """The turn of the upper arm and the angle of the elbow, for a hand that is `way` from the shoulder."""
    a, b, s = UPPER_ARM, LOWER_ARM, ARM_SIDE * side
    longest = math.sqrt(s * s + (a + b) ** 2) - 0.002
    distance = max(abs(a - b) + abs(s) + 0.05, min(longest, way.length))
    cosine = max(-1, min(1, (distance**2 - s**2 - a**2 - b**2) / (2 * a * b)))
    angle = math.acos(cosine)
    rest = Vector((s, -a - b * math.cos(angle), -b * math.sin(angle)))
    return upright(way, -elbow) @ upright(rest, Vector((0, 0, -1))).inverted(), angle


class Move:
    def __init__(self, body, name, frames, contact=None, faces=None, looped=False, stride=None):
        old = bpy.data.actions.get(name)
        if old:
            bpy.data.actions.remove(old)
        self.body, self.frames = body, frames
        self.action = gamerig.new_action(body, name, frames)
        self.action["Looped"] = looped
        if stride:
            self.action["Stride"] = stride
        if contact is not None:
            gamerig.mark(self.action, "Contact", contact)
        for frame, face in (faces or {}).items():
            gamerig.mark(self.action, "Face " + face, frame)
        self.eases = {}

    def _at(self, frame):
        whole = math.floor(frame)
        bpy.context.scene.frame_set(whole, subframe=frame - whole)

    def _key(self, name, frame, ease):
        gamerig.key(self.body, name, frame)
        self.eases.setdefault(name, {})[round(frame, 3)] = ease

    def trunk(self, name, keys):
        """Root, Waist or Neck: (frame, (lean, turn, tilt[, x, y, z])[, ease]). Lean forward is negative, left is positive."""
        bone = self.body.pose.bones[name]
        for frame, value, *ease in keys:
            bone.rotation_euler = [math.radians(a) for a in value[:3]]
            if name == "Root":
                bone.location = value[3:6]
            self._key(name, frame, ease[0] if ease else None)
        self._shape(name)

    def foot(self, side, keys, out=6):
        """(frame, (x, z, lift, pitch, turn)[, ease]). Pitch below 0 is up on the toes. out: degrees the knee points outwards."""
        leg = GOALS[side + "Ankle"]
        goal = self.body.pose.bones[leg.goal]
        rest = self.body.data.bones[leg.goal].matrix_local.to_3x3()
        before = None
        for frame, (x, z, lift, pitch, turn), *ease in keys:
            self._at(frame)
            round_y = turned(0, turn, 0)
            flat = round_y @ turned(pitch, 0, 0)
            # Up on the toes, the ankle swings around them.
            toes = Vector((x, lift, z)) + round_y @ Vector((0, 0, -TOES))
            ankle = toes + flat @ Vector((0, ANKLE_HEIGHT, TOES))
            goal.matrix = Matrix.Translation(TURN @ ankle) @ (to_blender(flat) @ rest).to_4x4()
            # Two quaternions mean the same turn; the nearer one keeps a foot from going round the long way.
            turn_now = goal.rotation_quaternion.copy()
            if before and turn_now.dot(before) < 0:
                goal.rotation_quaternion = turn_now = -turn_now
            before = turn_now
            self._key(leg.goal, frame, ease[0] if ease else None)
        self._shape(leg.goal)
        self._knee(side, out)

    def _knee(self, side, out):
        """
        The knee points to the front of the leg, whichever way the leg lies: down when it trails behind her, up when it is
        lifted ahead. On every frame, because the hips move between the keys of a foot, and a knee that is passed by its goal
        would bend the wrong way.
        """
        leg = GOALS[side + "Ankle"]
        bones = self.body.pose.bones
        rest = self.body.data.bones[leg.goal].matrix_local.to_3x3()
        outwards = turned(0, out if side == "Left" else -out, 0)
        for frame in range(self.frames + 1):
            self._at(frame)
            goal = bones[leg.goal].matrix
            across = to_game(goal.to_3x3() @ rest.transposed()) @ (outwards @ Vector((1, 0, 0)))
            hip, ankle = (TURN.transposed() @ v for v in (bones[leg.thigh].head, goal.translation))
            front = Vector((across.x, 0, across.z)).cross(ankle - hip).normalized()
            bones[leg.bend].matrix = Matrix.Translation(TURN @ ((hip + ankle) / 2 + front * 2.5))
            self._key(leg.bend, frame, "Linear")
        self._shape(leg.bend)

    def arm(self, side, keys):
        """
        (frame, hand, blade, elbow[, ease]): the middle of the hand, which way the blade points, which way the elbow points.
        Instead of the three: "Ready", the arm as it is when she stands ready.
        """
        bones, sign = self.body.pose.bones, -1 if side == "Left" else 1
        shoulder, elbow, wrist = (bones[side + j] for j in ("Shoulder", "Elbow", "Wrist"))
        for frame, *value in keys:
            ease = value.pop() if len(value) in (2, 4) else None
            if value[0] == "Ready":
                for bone, turn in READY[side].items():
                    self._write(bone, turn)
            else:
                self._at(frame)
                hand, blade, out = (Vector(v) for v in value)
                chest = to_game((bones["Waist"].matrix @ self._rest("Waist").inverted()).to_3x3())
                from_ = TURN.transposed() @ shoulder.head
                upper, angle = reach(hand - from_, sign, out)
                lower = upper @ turned(math.degrees(angle), 0, 0)
                # The fist turns as little as it can: its axis stays the one of the elbow.
                tip = -blade.normalized()
                across = lower.col[0] - tip * lower.col[0].dot(tip)
                across = across.normalized() if across.length > 0.05 else lower.col[1].cross(tip).normalized()
                fist = Matrix((across, tip.cross(across), tip)).transposed()
                # A bone's own turn is seen from its parent.
                self._write(shoulder.name, self._own(shoulder, chest.transposed() @ upper))
                self._write(elbow.name, (angle, 0, 0))
                self._write(wrist.name, self._own(wrist, lower.transposed() @ fist))
            for bone in (shoulder, elbow, wrist):
                self._key(bone.name, frame, ease)
        for bone in (shoulder, elbow, wrist):
            self._shape(bone.name)

    def _rest(self, name):
        return self.body.data.bones[name].matrix_local

    def _own(self, bone, rotation):
        rest = self._rest(bone.name).to_3x3()
        return (rest.transposed() @ to_blender(rotation) @ rest).to_quaternion()

    def _write(self, name, turn):
        bone = self.body.pose.bones[name]
        if bone.rotation_mode == "QUATERNION":
            if bone.rotation_quaternion.dot(turn) < 0:
                turn = -turn
            bone.rotation_quaternion = turn
        else:
            bone.rotation_euler = turn

    def _shape(self, name):
        """How each key is arrived at is written into the key before it."""
        eases = self.eases[name]
        for curve in gamerig.curves_of(self.action):
            if not curve.data_path.startswith('pose.bones["%s"]' % name) or "constraints" in curve.data_path:
                continue
            points = curve.keyframe_points
            for point, after in zip(list(points), list(points)[1:]):
                kind, easing = EASES.get(eases.get(round(after.co[0], 3)), FLOW)
                point.interpolation, point.easing = kind, easing
                point.handle_left_type = point.handle_right_type = "AUTO_CLAMPED"
            curve.update()


READY = {}


def learn_ready(body, action, frame=0):
    """Remembers how the arms are in the pose in which everything begins and ends."""
    gamerig.assign(body, action)
    bpy.context.scene.frame_set(frame)
    for side in ("Left", "Right"):
        READY[side] = {}
        for joint in ("Shoulder", "Elbow", "Wrist"):
            bone = body.pose.bones[side + joint]
            turn = bone.rotation_quaternion if bone.rotation_mode == "QUATERNION" else bone.rotation_euler
            READY[side][side + joint] = turn.copy()
