"""
Writes actions as poses the game plays: one file for each, in src/client/Characters/<Character>/Poses/Clips.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/export_poses.py -- M1_1 M1_2
    ... -- M1_1 --out somewhere/else        another folder
    ... -- M1_1 --as M1_1_Trial             another name

Every frame is read as Blender shows it, whatever makes the bones move: keys, goals, constraints. Frames that lie on a straight
line between their neighbours are left out again. The scene of the .blend file is not changed.
A name like M1_1:Elder becomes the file M1_1_Elder, because Windows allows no colon; the clip inside keeps its name.
"""

import argparse
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402

DEGREES, STUDS = 1, 0.012  # how far the game may be from Blender between two keys
STANDS = 0.006  # a joint that never does more than this isn't written at all
HEADER = """--!strict
-- Written by tools/blender/export_poses.py out of the action {action} in {file}.
-- Change it there: whatever is changed here is gone with the next export.
"""


def off(pose, a, b, share):
    """How far `pose` is from the straight line between two others, in parts of what is allowed."""
    worst = 0
    for name, joint in pose.items():
        for i, value in enumerate(joint):
            line = a[name][i] + (b[name][i] - a[name][i]) * share
            worst = max(worst, abs(value - line) / (DEGREES if i < 3 else STUDS))
    return worst


def needed(poses, fixed):
    """The frames that have to be written: the fixed ones, and between them as few as possible."""
    keep = set(fixed)
    ends = sorted(keep)
    spans = list(zip(ends, ends[1:]))
    while spans:
        a, b = spans.pop()
        gaps = [(off(poses[f], poses[a], poses[b], (f - a) / (b - a)), f) for f in range(a + 1, b)]
        if gaps and max(gaps)[0] > 1:
            middle = max(gaps)[1]
            keep.add(middle)
            spans += [(a, middle), (middle, b)]
    return sorted(keep)


def number(value, digits):
    text = ("%.*f" % (digits, value)).rstrip("0").rstrip(".") if digits else "%d" % round(value)
    return "0" if text in ("-0", "") else text


def joint_text(joint):
    turns, offset = [number(v, 2) for v in joint[:3]], [number(v, 3) for v in joint[3:]]
    moves = any(o != "0" for o in offset)
    return "{ " + ", ".join(turns + (offset if moves else [])) + " }"


def luau(action, name, poses, file):
    frames = len(poses) - 1
    contact, faces = gamerig.contact_of(action), gamerig.faces_of(action)
    keep = needed(poses, [0, frames] + ([contact] if contact is not None else []))
    used = [n for n in gamerig.JOINTS if any(abs(v) > STANDS for p in poses for v in p[n])]
    fps = gamerig.FPS
    lines = [HEADER.format(action=action.name, file=file)]
    lines += ["return {", '\tName = "%s",' % name, "\tLength = %d / %d," % (frames, fps)]
    lines.append("\tLooped = %s," % ("true" if action.get("Looped") else "false"))
    if contact is not None:
        lines.append("\tContact = %d / %d," % (contact, fps))
    if action.get("Stride"):
        lines.append("\tStride = %s," % number(action["Stride"], 2))
    if faces:
        lines.append("\tFaces = { %s } :: { { any } }," % ", ".join('{ %d / %d, "%s" }' % (f, fps, face) for f, face in faces))
    lines.append("\t-- stylua: ignore")
    lines.append("\tKeyframes = {")
    for frame in keep:
        joints = ", ".join("%s = %s" % (n, joint_text(poses[frame][n])) for n in used)
        lines.append("\t\t{ T = %d / %d, Pose = { %s } }," % (frame, fps, joints))
    lines += ["\t},", "}", ""]
    return "\n".join(lines), len(keep)


def main():
    parser = argparse.ArgumentParser(prog="export_poses.py")
    parser.add_argument("actions", nargs="+")
    parser.add_argument("--out")
    parser.add_argument("--as", dest="name")
    given = parser.parse_args(gamerig.script_arguments())
    body = gamerig.rig()
    repo = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    folder = given.out or os.path.join(
        repo, "src", "client", "Characters", body["Character"], "Poses", "Clips"
    )
    os.makedirs(folder, exist_ok=True)
    for wanted in given.actions:
        action = bpy.data.actions.get(wanted)
        if not action:
            sys.exit("no action called %s. There are: %s" % (wanted, ", ".join(a.name for a in bpy.data.actions)))
        name = given.name or wanted
        poses = gamerig.sample(body, action)
        text, count = luau(action, name, poses, os.path.basename(bpy.data.filepath))
        path = os.path.join(folder, name.replace(":", "_") + ".luau")
        with open(path, "w", encoding="utf-8", newline="\n") as file:
            file.write(text)
        contact = gamerig.contact_of(action)
        print("wrote %s: %d frames, %d of them written, contact %s" % (path, len(poses), count, contact))


main()
