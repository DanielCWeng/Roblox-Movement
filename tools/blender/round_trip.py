"""
Proves that the way out of the game and back into it changes nothing. For each action that came out of the game:
  1. its poses, read frame by frame, are those the game itself samples (out/polgar.json, from dump_character.luau);
  2. made into an action to work on, with the feet on goals and a key on every frame, every limb still is where it was.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/round_trip.py -- out/polgar.json M1_1 M1_2 Sprint
"""

import json
import math
import os
import sys

import bpy
from mathutils import Matrix

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402

DEGREES, STUDS = 0.15, 0.002  # as far apart as two readings of the same pose may be: near 90 degrees Blender counts coarsely
GOAL_DEGREES, GOAL_STUDS = 1, 0.002  # and the same pose with its feet on goals
KNEES = ("LeftKnee", "RightKnee")


def turn(joint):
    x, y, z = (Matrix.Rotation(math.radians(a), 3, axis) for a, axis in zip(joint, "XYZ"))
    return x @ y @ z


def apart(a, b):
    """The largest difference between two poses: degrees of a joint, studs of an offset."""
    degrees = studs = 0
    for name in gamerig.JOINTS:
        one, other = (a.get(name) or [0] * 6), (b.get(name) or [0] * 6)
        between = turn(one).inverted() @ turn(other)
        degrees = max(degrees, math.degrees(between.to_quaternion().angle))
        studs = max([studs] + [abs(p - q) for p, q in zip(one[3:6], other[3:6])])
    return min(degrees, 360 - degrees), studs


def wrong_way(pose):
    """How far a knee is bent forwards. On goals it can't be: it comes back bent as far the right way, twice that apart."""
    return max(0, *(pose[knee][0] for knee in KNEES))


def main():
    arguments = gamerig.script_arguments()
    with open(arguments[0]) as file:
        clips = json.load(file)["Animations"]
    body, good = gamerig.rig(), True
    for name in arguments[1:] or sorted(clips):
        old = bpy.data.actions[name + gamerig.OLD]
        poses = gamerig.sample(body, old)
        gaps = [apart(p, q) for p, q in zip(poses, clips[name]["Poses"])]
        degrees, studs = max(g[0] for g in gaps), max(g[1] for g in gaps)
        fine = degrees < DEGREES and studs < STUDS and len(poses) == len(clips[name]["Poses"])

        copy = gamerig.start_from(body, old, "Trial", range(gamerig.frames_of(old) + 1))
        off = [apart(p, q) for p, q in zip(gamerig.sample(body, copy), poses)]
        knees = max(wrong_way(p) for p in poses)
        bpy.data.actions.remove(copy)
        goal_degrees, goal_studs = max(g[0] for g in off), max(g[1] for g in off)
        followed = goal_degrees < GOAL_DEGREES + 2 * knees and goal_studs < GOAL_STUDS
        good = good and fine and followed
        print(
            "%-16s %3d frames  out and back: %s %.3f deg %.4f studs   feet on goals: %s %.2f deg %.4f studs"
            % (name, len(poses), "same" if fine else "DIFFERS", degrees, studs, "same" if followed else "DIFFERS",
               goal_degrees, goal_studs)
        )
    print("ROUND TRIP", "PASSED" if good else "FAILED")


main()
