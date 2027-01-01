"""
The game's body in Blender: which joints there are, how an action is put on it, and how the pose of a frame is read off it in
the numbers the game plays (src/shared/Core/KeyframeSampler). Used by every script in this folder.

Works the same in Blender 3.0 and 5.x: it asks Blender for finished poses, frame by frame, and never looks into an action.

Game: studs, x right, y up, -z ahead. Blender: metres for studs, x right, z up, +y ahead. The floor is at 0.
"""

import math

import bpy
from mathutils import Matrix, Vector

FPS = 60
RIG = "CrownTakerRig"
OLD = "_Old"  # at the end of the name of an action that came out of the game

# joint -> the joint it hangs on, in the order of the game's list
PARENT = {
    "Root": None,
    "Waist": "Root",
    "Neck": "Waist",
    "LeftShoulder": "Waist",
    "LeftElbow": "LeftShoulder",
    "LeftWrist": "LeftElbow",
    "RightShoulder": "Waist",
    "RightElbow": "RightShoulder",
    "RightWrist": "RightElbow",
    "LeftHip": "Root",
    "LeftKnee": "LeftHip",
    "LeftAnkle": "LeftKnee",
    "RightHip": "Root",
    "RightKnee": "RightHip",
    "RightAnkle": "RightKnee",
}
JOINTS = list(PARENT)

TRUNK = ("Root", "Waist", "Neck")
HINGES = ("LeftElbow", "RightElbow", "LeftKnee", "RightKnee")  # they only bend: around x


class Leg:
    """The bones of a leg that stands on a goal."""

    def __init__(self, side):
        self.top, self.middle = side + "Hip", side + "Knee"
        self.goal, self.bend = side + "FootGoal", side + "KneeGoal"
        self.thigh, self.shin = side + "ThighHelper", side + "ShinHelper"


GOALS = {"LeftAnkle": Leg("Left"), "RightAnkle": Leg("Right")}
CONTROLS = TRUNK + tuple(s + j for s in ("Left", "Right") for j in ("Shoulder", "Elbow", "Wrist", "FootGoal", "KneeGoal"))

# Turns the game's directions into Blender's.
BASIS = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def rig():
    return bpy.data.objects[RIG]


def script_arguments():
    """What stands after -- on the command line."""
    import sys

    return sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []


def assign(body, action):
    """Puts an action on the body. Since Blender 4.4 an action has slots, and one of them has to be chosen."""
    data = body.animation_data or body.animation_data_create()
    data.action = action
    if action and hasattr(data, "action_slot") and data.action_slot is None:
        slots = data.action_suitable_slots
        if len(slots):
            data.action_slot = slots[0]


def frames_of(action):
    """Length in frames, 60 a second. The property Frames says it; without one the last key does."""
    return int(round(action.get("Frames", action.frame_range[1])))


def contact_of(action):
    for marker in action.pose_markers:
        if marker.name == "Contact":
            return marker.frame
    return None


def faces_of(action):
    """Expressions: markers called "Face Fierce", "Face Smug" and so on."""
    found = [(m.frame, m.name[5:]) for m in action.pose_markers if m.name.startswith("Face ")]
    return sorted(found)


def mark(action, name, frame):
    action.pose_markers.new(name).frame = frame


def curves_of(action):
    """The curves of an action, before and after Blender 5 put them into channel bags."""
    if hasattr(action, "fcurves"):
        return list(action.fcurves)
    return [c for layer in action.layers for strip in layer.strips for bag in strip.channelbags for c in bag.fcurves]


def _joint_frames(body):
    """Each joint at rest: in the armature, with the directions of the game."""
    return {n: Matrix.Translation(body.data.bones[n].head_local) @ BASIS for n in JOINTS}


def _euler(m):
    """The three turns of CFrame.Angles(x, y, z), in degrees."""
    y = math.atan2(m[0][2], math.hypot(m[0][0], m[0][1]))
    if abs(m[0][2]) > 0.999999:
        return [math.degrees(math.atan2(m[2][1], m[1][1])), math.degrees(y), 0.0]
    return [math.degrees(math.atan2(-m[1][2], m[2][2])), math.degrees(y), math.degrees(math.atan2(-m[0][1], m[0][0]))]


def read(body):
    """The pose the body has now, as the game writes poses: joint -> [rx, ry, rz, x, y, z]."""
    rest = _joint_frames(body)
    moved = {n: body.pose.bones[n].matrix @ body.data.bones[n].matrix_local.inverted() for n in JOINTS}
    pose = {}
    for name, parent in PARENT.items():
        holds = moved[parent] if parent else Matrix.Identity(4)
        turn = (holds @ rest[name]).inverted() @ (moved[name] @ rest[name])
        pose[name] = _euler(turn) + list(turn.translation)
    return pose


def _nearest(old, angles):
    out = [o + (a - o + 180) % 360 - 180 for o, a in zip(old, angles)]
    return out, sum(abs(a - o) for o, a in zip(old, out))


def follow(before, pose):
    """
    The same turns, written so that every joint goes the short way from the frame before (as Anim/Clip does). Each turn can be
    written in two ways; taken as it comes, a head would roll over on its way.
    """
    for name, joint in pose.items():
        x, y, z = joint[:3]
        one, a = _nearest(before[name], (x, y, z))
        other, b = _nearest(before[name], (x + 180, 180 - y, z + 180))
        joint[:3] = other if b < a else one


def sample(body, action):
    """Every frame of an action, from 0 to its last one."""
    scene = bpy.context.scene
    assign(body, action)
    poses = []
    for frame in range(frames_of(action) + 1):
        scene.frame_set(frame)
        pose = read(body)
        if poses:
            follow(poses[-1], pose)
        poses.append(pose)
    return poses


def goals_on(body, share, frame):
    """Lets the legs follow their goals (1) or the turns of their own bones (0) from this frame on."""
    for end, leg in GOALS.items():
        for bone in (leg.top, leg.middle, end):
            for constraint in body.pose.bones[bone].constraints:
                constraint.influence = share
                constraint.keyframe_insert("influence", frame=frame)


def key(body, name, frame):
    """A key on everything a control can do."""
    bone = body.pose.bones[name]
    if name in TRUNK[:1] or name.endswith("Goal"):
        bone.keyframe_insert("location", frame=frame)
    quaternion = bone.rotation_mode == "QUATERNION"
    bone.keyframe_insert("rotation_quaternion" if quaternion else "rotation_euler", frame=frame)


def knee_goal(body, end):
    """A point 2 studs in front of the knee, on the side it points to now."""
    leg, bones = GOALS[end], body.pose.bones
    thigh, shin = bones[leg.top].matrix.to_3x3(), bones[leg.middle].matrix.to_3x3()
    # Between the two fronts: that is the outside of the knee however far it is bent.
    return bones[leg.middle].head + (thigh.col[2] + shin.col[2]).normalized() * 2


def start_from(body, source, name, frames):
    """
    A new action to work on, out of an old one: a key on every control at each of these frames, the feet on goals.
    Returns it, already on the body.
    """
    scene = bpy.context.scene
    bones = body.pose.bones
    assign(body, source)
    taken = []
    for frame in frames:
        scene.frame_set(frame)
        now = {}
        for control in CONTROLS:
            if not control.endswith("Goal"):
                bone = bones[control]
                turn = bone.rotation_quaternion if bone.rotation_mode == "QUATERNION" else bone.rotation_euler
                now[control] = (bone.location.copy(), turn.copy())
        for end, leg in GOALS.items():
            now[leg.goal] = bones[end].matrix.copy()
            now[leg.bend] = Matrix.Translation(knee_goal(body, end))
        taken.append((frame, now))
    action = new_action(body, name, frames_of(source))
    for marker in source.pose_markers:
        mark(action, marker.name, marker.frame)
    for entry in ("Looped", "Stride"):
        if entry in source:
            action[entry] = source[entry]
    for frame, now in taken:
        scene.frame_set(frame)
        for control, value in now.items():
            bone = bones[control]
            if control.endswith("Goal"):
                bone.matrix = value
            elif bone.rotation_mode == "QUATERNION":
                bone.location, bone.rotation_quaternion = value
            else:
                bone.location, bone.rotation_euler = value
            key(body, control, frame)
    return action


def new_action(body, name, frames):
    """An empty action with the feet on goals, on the body."""
    assign(body, None)
    for bone in body.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    action["Frames"] = frames
    action["Looped"] = False
    assign(body, action)
    goals_on(body, 1, 0)
    return action
