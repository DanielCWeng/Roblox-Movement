"""
What a picture doesn't show: feet under the floor, feet that slide, knees folded through the thigh, where the blades are at the
hit, and whether each punch begins where the one before it ends. Old and new beside each other.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/measure.py -- M1_1 M1_2 M1_3 M1_4 Sprint NoQuietMoves
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402

SOLE = [Vector((x, y, -0.252)) for x in (-0.4, 0.4) for y in (-0.5, 0.65)]  # the corners of a boot, from the ankle
TIP = Vector((0, 2.5, -0.19))  # of a blade, from the wrist
STRINGS = {"M1_2": "M1_1", "M1_3": "M1_2", "M1_4": "M1_3"}
ON_FLOOR = 0.03


def moved(body, name, point):
    """Where something is that stands `point` away from a joint at rest."""
    rest = body.data.bones[name]
    return body.pose.bones[name].matrix @ rest.matrix_local.inverted() @ (rest.head_local + point)


def apart(a, b):
    worst = 0
    for name in gamerig.JOINTS:
        turns = []
        for pose in (a, b):
            x, y, z = (Matrix.Rotation(math.radians(v), 3, axis) for v, axis in zip(pose[name], "XYZ"))
            turns.append(x @ y @ z)
        angle = (turns[0].inverted() @ turns[1]).to_quaternion().angle
        worst = max(worst, math.degrees(min(angle, 2 * math.pi - angle)))
    return worst


def measure(body, action):
    poses = gamerig.sample(body, action)
    frames = gamerig.frames_of(action)
    step = action["Stride"] / frames if "Stride" in action else None
    lowest, slid, tips, before = 0, 0, "", {}
    for frame in range(frames + 1):
        bpy.context.scene.frame_set(frame)
        for side in ("Left", "Right"):
            corners = [moved(body, side + "Ankle", corner) for corner in SOLE]
            floor = min(c.z for c in corners)
            lowest = min(lowest, floor)
            toes = moved(body, side + "Ankle", Vector((0, 0.45, -0.252)))
            if step and side in before and floor < ON_FLOOR and before[side][1] < ON_FLOOR:
                # The floor goes back under her by a step a frame.
                slid += abs(before[side][0] - toes.y - step)
            before[side] = (toes.y, floor)
        if frame == gamerig.contact_of(action):
            places = (moved(body, side + "Wrist", TIP) for side in ("Left", "Right"))
            tips = "   tips at the hit: " + ", ".join("%.1f ahead %.1f up" % (p.y, p.z) for p in places)
    knee = min(p[s + "Knee"][0] for p in poses for s in ("Left", "Right"))
    print(
        "%-18s lowest foot %5.2f   most bent knee %4.0f%s%s"
        % (action.name, lowest, -knee, "   slides %.1f studs a loop" % slid if step else "", tips)
    )
    return poses


def main():
    body = gamerig.rig()
    poses = {}
    for name in gamerig.script_arguments():
        for full in (name + gamerig.OLD, name):
            poses[full] = measure(body, bpy.data.actions[full])
    for name, before in STRINGS.items():
        for ending in (gamerig.OLD, ""):
            if name + ending in poses and before + ending in poses:
                gap = apart(poses[before + ending][-1], poses[name + ending][0])
                print("%s begins %.1f degrees from the end of %s" % (name + ending, gap, before + ending))


main()
