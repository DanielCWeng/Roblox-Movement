"""
Crown Taker's animations made in Blender. Writes the actions into the .blend file; export_poses.py takes them into the game.

    blender -b assets/blender/crown_taker_rig.blend -P tools/blender/crown_taker_moves.py -- M1_1 M1_2
"""

import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402
import posing  # noqa: E402
from posing import Move  # noqa: E402

READY_ROOT, READY_WAIST, READY_LOOK = (-13, -24, 0, 0, -0.2, -0.24), (3, -8, 0), (-1, 0, 0)
READY_LEFT_FOOT, READY_RIGHT_FOOT = (-0.4, -1.0, 0, 0, 6), (0.52, 0.95, 0, -36, -24)

# How each punch ends is how the next one begins.
AFTER_FIRST = {
    "Root": (-12, 36, -5, -0.08, -0.36, -0.42), "Waist": (2, 20, -4), "Neck": (-1, 0, -2),
    "LeftFoot": (-0.45, -1.35, 0, 0, 12), "RightFoot": (0.5, 1.1, 0, -46, -8),
    "LeftArm": ((-1.65, 3.5, -0.35), (-0.8, -0.1, 0.6), (-0.8, 0, 0.6)),
    "RightArm": ((1.1, 2.75, -0.35), (0.6, -0.35, -0.6), (1, 0, 0.6)),
}
AFTER_SECOND = {
    "Root": (-10, -32, 5, 0.08, -0.28, -0.4), "Waist": (4, -18, 4), "Neck": (-1, 0, 2),
    "LeftFoot": (-0.5, 0.95, 0, -44, 12), "RightFoot": (0.45, -1.3, 0, 0, -10),
    "LeftArm": ((-1.35, 3.5, -0.2), (-0.7, 0.3, 0.4), (-1, 0, 0.5)),
    "RightArm": ((1.7, 4.0, -0.25), (0.75, 0.4, 0.5), (0.9, -0.2, 0.5)),
}
AFTER_THIRD = {
    "Root": (-18, 10, 0, 0, -0.5, -0.42), "Waist": (-8, 14, 0), "Neck": (-3, 0, 0),
    "LeftFoot": (-0.5, -1.4, 0, 0, 8), "RightFoot": (0.5, 1.05, 0, -46, -10),
    "LeftArm": ((-1.3, 2.3, -1.0), (-0.5, -0.5, -0.6), (-1, 0.1, 0.5)),
    "RightArm": ((0.5, 2.4, -1.5), (-0.5, -0.45, -0.7), (1, 0.1, 0.4)),
}

# In the first 8 frames of a punch the game carries her 2.2 studs forward. A foot that stands goes back under her by as much.


def wide_arm(side, yaw, y, ahead):
    """An arm stretched out to the side of a chest that looks there, the blade going on in the same line."""
    x = -1 if side == "Left" else 1
    return (
        posing.around(yaw, (2.6 * x, y, -ahead)),
        posing.around(yaw, (x, (y - 4) * 0.25, -ahead * 0.5)),
        posing.around(yaw, (0.2 * x, -0.4, 1)),
    )


def first_cut(body):
    """From behind her right hip up to the left. The front foot is down before the hips turn, and the blade comes last."""
    m = Move(body, "M1_1", 24, contact=10)
    m.trunk("Root", [
        (0, READY_ROOT),
        (4, (-8, -56, 5, 0.14, -0.44, 0.08), "Out"),
        (7, (-9, -64, 6, 0.17, -0.5, 0.12), "Linear"),
        (9, (-17, -6, -2, 0, -0.44, -0.4), "In"),
        (10, (-20, 20, -6, -0.06, -0.42, -0.56), "Linear"),
        (13, (-17, 46, -9, -0.12, -0.46, -0.64), "Out"),
        (24, AFTER_FIRST["Root"], "InOut"),
    ])
    m.trunk("Waist", [
        (0, READY_WAIST),
        (5, (4, -32, 6), "Out"),
        (8, (4, -40, 7), "Linear"),
        (10, (-6, 8, -4), "In"),
        (14, (-4, 34, -9), "Out"),
        (24, AFTER_FIRST["Waist"], "InOut"),
    ])
    m.trunk("Neck", [
        (0, READY_LOOK),
        (6, (-5, 8, 5), "Out"),
        (8, (-5, 10, 6)),
        (11, (-8, -4, -6), "In"),
        (16, (-2, -6, -8), "Out"),
        (24, AFTER_FIRST["Neck"], "InOut"),
    ])
    m.foot("Left", [
        (0, READY_LEFT_FOOT),
        (4, (-0.42, -1.1, 0.38, 14, 4)),
        (8, (-0.45, -1.45, 0, 0, 12), "In"),
        (24, AFTER_FIRST["LeftFoot"], "InOut"),
    ])
    m.foot("Right", [
        (0, READY_RIGHT_FOOT),
        (4, (0.55, 1.5, 0, -50, -22), "Linear"),
        (9, (0.5, 1.15, 0.05, -50, -12), "InOut"),
        (11, (0.5, 1.2, 0, -58, 2), "Out"),
        (24, AFTER_FIRST["RightFoot"], "InOut"),
    ])
    m.arm("Left", [
        (0, "Ready"),
        (5, (0.9, 2.7, -0.5), (0.8, -0.3, 0.55), (-0.2, 0.3, -1), "Out"),
        (8, (1.05, 2.6, -0.3), (0.7, -0.35, 0.7), (-0.2, 0.3, -1), "Linear"),
        (9, (0.75, 3.1, -1.5), (1, -0.15, -0.3), (-0.6, 0.2, -1)),
        (10, (-0.6, 3.8, -2.15), (-0.34, 0.16, -1), (-1, 0, 0), "Linear"),
        (11, (-1.4, 4.25, -1.75), (-0.9, 0.3, -0.35), (-1, 0, 0.3), "Linear"),
        (14, (-1.95, 4.75, -0.6), (-0.75, 0.55, 0.45), (-0.6, -0.4, 0.6), "Out"),
        (24, *AFTER_FIRST["LeftArm"], "InOut"),
    ])
    m.arm("Right", [
        (0, "Ready"),
        (6, (0.75, 2.5, 1.3), (0.9, -0.3, 0.5), (0.3, 0.3, 1), "Out"),
        (9, (0.95, 2.6, 1.2), (0.7, -0.4, 0.7), (0.5, 0.2, 1)),
        (13, (1.35, 2.9, 0.35), (0.5, -0.5, 0.75), (1, 0, 0.5), "Out"),
        (24, *AFTER_FIRST["RightArm"], "InOut"),
    ])


def second_cut(body):
    """Back again, left to right. She walks through it: up over the step, and down into the blow."""
    m = Move(body, "M1_2", 24, contact=10)
    m.trunk("Root", [
        (0, AFTER_FIRST["Root"]),
        (4, (-6, 56, -6, -0.16, -0.2, 0.02), "Out"),
        (7, (-8, 64, -7, -0.18, -0.24, 0.02), "Linear"),
        (9, (-18, 4, 2, 0, -0.46, -0.46), "In"),
        (10, (-21, -22, 7, 0.06, -0.52, -0.62), "Linear"),
        (13, (-18, -48, 10, 0.13, -0.5, -0.68), "Out"),
        (24, AFTER_SECOND["Root"], "InOut"),
    ])
    m.trunk("Waist", [
        (0, AFTER_FIRST["Waist"]),
        (5, (5, 32, -7), "Out"),
        (8, (5, 40, -8), "Linear"),
        (10, (-6, -8, 4), "In"),
        (14, (-3, -36, 10), "Out"),
        (24, AFTER_SECOND["Waist"], "InOut"),
    ])
    m.trunk("Neck", [
        (0, AFTER_FIRST["Neck"]),
        (6, (-4, -8, -6), "Out"),
        (8, (-4, -10, -7)),
        (11, (-9, 4, 7), "In"),
        (16, (-1, 6, 8), "Out"),
        (24, AFTER_SECOND["Neck"], "InOut"),
    ])
    m.foot("Left", [
        (0, AFTER_FIRST["LeftFoot"]),
        (8, (-0.47, 0.8, 0, -30, 12), "Linear"),
        (10, (-0.5, 1.15, 0.05, -58, 4), "Out"),
        (24, AFTER_SECOND["LeftFoot"], "InOut"),
    ])
    m.foot("Right", [
        (0, AFTER_FIRST["RightFoot"]),
        (3, (0.5, 0.7, 0.5, -46, -8)),
        (6, (0.5, -0.8, 0.5, 8, -6)),
        (9, (0.47, -1.5, 0, 0, -12), "In"),
        (24, AFTER_SECOND["RightFoot"], "InOut"),
    ])
    m.arm("Right", [
        (0, *AFTER_FIRST["RightArm"]),
        (5, (-0.9, 2.8, -0.5), (-0.8, -0.3, 0.55), (0.2, 0.3, -1), "Out"),
        (8, (-1.05, 2.7, -0.3), (-0.7, -0.35, 0.7), (0.2, 0.3, -1), "Linear"),
        (9, (-0.75, 3.2, -1.5), (-1, -0.15, -0.3), (0.6, 0.2, -1)),
        (10, (0.6, 3.75, -2.2), (0.34, 0.14, -1), (1, 0, 0), "Linear"),
        (11, (1.4, 4.2, -1.8), (0.9, 0.28, -0.35), (1, 0, 0.3), "Linear"),
        (14, (1.95, 4.9, -0.6), (0.75, 0.7, 0.4), (0.6, -0.4, 0.6), "Out"),
        (24, *AFTER_SECOND["RightArm"], "InOut"),
    ])
    m.arm("Left", [
        (0, *AFTER_FIRST["LeftArm"]),
        (6, (-1.0, 3.9, 1.2), (-0.9, 0.3, 0.5), (-0.4, 0.2, 1), "Out"),
        (9, (-1.15, 3.6, 1.1), (-0.8, 0, 0.7), (-0.5, 0.2, 1)),
        (13, (-1.55, 2.7, 0.3), (-0.5, -0.6, 0.7), (-1, 0, 0.5), "Out"),
        (24, *AFTER_SECOND["LeftArm"], "InOut"),
    ])


def both_down(body):
    """Up on her toes, both blades over her head, and then the whole body folds after them."""
    m = Move(body, "M1_3", 27, contact=11, faces={0: "Fierce"})
    m.trunk("Root", [
        (0, AFTER_SECOND["Root"]),
        (5, (8, -10, 3, 0.04, 0.08, 0.02), "Out"),
        (8, (12, -12, 3, 0.05, 0.14, 0.08), "Linear"),
        (10, (-14, 2, 0, 0, -0.5, -0.62), "In"),
        (11, (-32, 3, 0, 0, -0.66, -0.86), "Linear"),
        (14, (-40, 6, 0, 0, -0.84, -0.94), "Out"),
        (19, (-37, 7, 0, 0, -0.8, -0.88)),
        (27, AFTER_THIRD["Root"], "InOut"),
    ])
    m.trunk("Waist", [
        (0, AFTER_SECOND["Waist"]),
        (5, (16, -8, 2), "Out"),
        (9, (24, -8, 2), "Linear"),
        (11, (-10, 0, 0), "In"),
        (14, (-26, 5, 0), "Out"),
        (19, (-22, 6, 0)),
        (27, AFTER_THIRD["Waist"], "InOut"),
    ])
    m.trunk("Neck", [
        (0, AFTER_SECOND["Neck"]),
        (6, (8, 0, 3), "Out"),
        (9, (6, 0, 3)),
        (12, (-22, 0, 0), "In"),
        (18, (-10, 0, 0), "Out"),
        (27, AFTER_THIRD["Neck"], "InOut"),
    ])
    m.foot("Left", [
        (0, AFTER_SECOND["LeftFoot"]),
        (3, (-0.48, 0.5, 0.6, -40, 8)),
        (7, (-0.48, -0.75, 0.75, 12, 4)),
        (10, (-0.5, -1.6, 0, 0, 8), "In"),
        (27, AFTER_THIRD["LeftFoot"], "InOut"),
    ])
    m.foot("Right", [
        (0, AFTER_SECOND["RightFoot"]),
        (6, (0.48, 0.35, 0, -24, -10), "Linear"),
        (8, (0.5, 0.75, 0, -50, -10), "Linear"),
        (11, (0.5, 1.15, 0.05, -64, -8), "In"),
        (27, AFTER_THIRD["RightFoot"], "InOut"),
    ])
    m.arm("Right", [
        (0, *AFTER_SECOND["RightArm"]),
        (5, (1.1, 6.1, 0.1), (0.5, 0.7, 0.5), (1, -0.2, -0.4), "Out"),
        (9, (1.0, 6.1, 0.35), (0.35, 0.35, 0.9), (1, -0.2, -0.5), "Linear"),
        (10, (0.7, 5.9, -1.5), (0.25, 0.9, -0.3), (1, 0, 0)),
        (11, (0.42, 3.5, -2.75), (0.12, 0.05, -1), (1, 0, 0.2), "Linear"),
        (12, (0.4, 2.1, -2.5), (0.1, -0.5, -0.8), (1, 0.1, 0.3), "Linear"),
        (14, (0.75, 1.35, -1.9), (0.5, -0.35, -0.75), (1, 0.2, 0.4), "Out"),
        (19, (0.8, 1.5, -1.9), (0.5, -0.35, -0.7), (1, 0.2, 0.4)),
        (27, *AFTER_THIRD["RightArm"], "InOut"),
    ])
    m.arm("Left", [
        (0, *AFTER_SECOND["LeftArm"]),
        (6, (-1.1, 6.0, 0.1), (-0.5, 0.7, 0.5), (-1, -0.2, -0.4), "Out"),
        (9, (-1.0, 6.0, 0.35), (-0.35, 0.35, 0.9), (-1, -0.2, -0.5), "Linear"),
        (10, (-0.7, 5.8, -1.5), (-0.25, 0.9, -0.3), (-1, 0, 0)),
        (11, (-0.42, 3.4, -2.75), (-0.12, 0.05, -1), (-1, 0, 0.2), "Linear"),
        (12, (-0.5, 2.0, -2.4), (-0.2, -0.5, -0.8), (-1, 0.1, 0.3), "Linear"),
        (15, (-1.2, 1.35, -1.6), (-0.8, -0.25, -0.5), (-1, 0.2, 0.4), "Out"),
        (20, (-1.25, 1.5, -1.6), (-0.8, -0.25, -0.5), (-1, 0.2, 0.4)),
        (27, *AFTER_THIRD["LeftArm"], "InOut"),
    ])


def round_cut(body):
    """Coils low, then once round on the front foot with both blades out. Her eyes are the last to leave and the first back."""
    m = Move(body, "M1_4", 44, contact=15, faces={8: "Fierce", 24: "Smug", 40: "Calm"})
    hit, past = -286, -366  # which way the hips look
    m.trunk("Root", [
        (0, AFTER_THIRD["Root"]),
        (6, (-16, 56, 5, -0.14, -0.78, 0.1), "Out"),
        (10, (-15, 68, 6, -0.16, -0.88, 0.14), "Linear"),
        (12, (-10, -60, 0, 0, -0.34, -0.2), "In"),
        (15, (-14, hit, 0, 0, -0.3, -0.55), "Linear"),
        (20, (-15, past, -7, -0.05, -0.62, -0.66), "Out"),
        (28, (-14, past - 8, -6, -0.04, -0.58, -0.58)),
        (44, (-13, -384, 0, 0, -0.2, -0.24), "InOut"),
    ])
    m.trunk("Waist", [
        (0, AFTER_THIRD["Waist"]),
        (7, (-8, 34, 6), "Out"),
        (10, (-8, 40, 6), "Linear"),
        (12, (-2, 34, 2), "In"),
        (15, (-2, -4, 0), "Linear"),
        (21, (-2, -20, -7), "Out"),
        (30, (0, -17, -6)),
        (44, READY_WAIST, "InOut"),
    ])
    m.trunk("Neck", [
        (0, AFTER_THIRD["Neck"]),
        (8, (-4, -8, 6), "Out"),
        (11, (-4, 0, 4)),
        (14, (-4, -340, 0), "InOut"),
        (18, (-6, -366, -6), "Out"),
        (30, (-3, -360, -5)),
        (44, (-1, -360, 0), "InOut"),
    ])
    m.foot("Left", [
        (0, AFTER_THIRD["LeftFoot"]),
        (5, (-0.5, -0.75, 0, 0, 20), "Linear"),
        (10, (-0.45, -0.6, 0, 0, 24), "Linear"),
        (12, (-0.3, -0.35, 0, -28, -60), "In"),
        (15, (-0.25, -0.35, 0, -34, -220), "Linear"),
        (18, (-0.45, -0.7, 0.12, -12, -330)),
        (21, (-0.6, -1.25, 0, 0, -350), "Out"),
        (34, (-0.6, -1.25, 0, 0, -350)),
        (44, (*READY_LEFT_FOOT[:4], READY_LEFT_FOOT[4] - 360), "InOut"),
    ])

    def swings(yaw, x, z, lift, pitch):
        x, _, z = posing.around(yaw, (x, 0, z))
        return (x, z, lift, pitch, yaw)

    m.foot("Right", [
        (0, AFTER_THIRD["RightFoot"]),
        (6, (0.65, 0.9, 0, -24, -14), "InOut"),
        (10, (0.7, 0.85, 0, -40, -4), "Linear"),
        (12, swings(-60, 1.1, 0.6, 0.25, -40)),
        (15, swings(hit, 1.2, 0.4, 0.35, -30), "Linear"),
        (17, swings(-345, 1.0, 0.9, 0.2, -30)),
        (19, (0.75, 1.05, 0, -30, -376), "InOut"),
        (34, (0.75, 1.05, 0, -34, -378)),
        (44, (*READY_RIGHT_FOOT[:4], READY_RIGHT_FOOT[4] - 360), "InOut"),
    ])

    m.arm("Right", [
        (0, *AFTER_THIRD["RightArm"]),
        (7, (-1.1, 2.6, -0.5), (-0.8, 0.1, 0.55), (0.2, 0.3, -1), "Out"),
        (10, (-1.2, 2.55, -0.2), (-0.6, 0.15, 0.8), (0.2, 0.3, -1), "Linear"),
        (12, *wide_arm("Right", -26, 3.7, 0.9), "In"),
        (15, *wide_arm("Right", -290, 4.0, 0.7), "Linear"),
        (20, (2.5, 5.0, 0.5), (0.85, 0.6, 0.35), (0.5, -0.8, 0.4), "Out"),
        (30, (2.4, 4.7, 0.5), (0.9, 0.5, 0.3), (0.5, -0.8, 0.4)),
        (37, (2.0, 3.2, 0.6), (0.85, -0.35, 0.45), (0.8, 0, 0.6)),
        (44, "Ready", "InOut"),
    ])
    m.arm("Left", [
        (0, *AFTER_THIRD["LeftArm"]),
        (7, (-1.3, 3.5, 1.1), (-0.5, 0.35, 0.9), (-0.5, 0.2, 1), "Out"),
        (10, (-1.15, 3.6, 1.3), (-0.3, 0.4, 0.9), (-0.5, 0.2, 1), "Linear"),
        (12, *wide_arm("Left", -26, 3.4, -0.3), "In"),
        (15, *wide_arm("Left", -290, 3.3, 0), "Linear"),
        (18, (-0.9, 3.4, -2.0), (-0.1, 0, -1), (-1, 0, 0.2)),
        (21, (-2.3, 2.6, -0.9), (-0.95, -0.25, -0.3), (-0.6, -0.2, 0.8), "Out"),
        (30, (-2.2, 2.6, -0.8), (-0.95, -0.2, -0.3), (-0.6, -0.2, 0.8)),
        (38, (-1.4, 2.8, -1.4), (-0.6, 0.05, -0.8), (-0.8, -0.5, 0.4)),
        (44, "Ready", "InOut"),
    ])


def sprint(body):
    """
    Long flat leaps. A foot is on the floor for as long as the floor needs to pass under it and no longer, so nothing slides;
    between two steps she flies. Both blades trail behind her, a little later than the shoulders.
    """
    frames, stride, stands = 32, 15.5, 0.15  # of the whole loop
    front, back = -1.0, -1.0 + stride * stands
    m = Move(body, "Sprint", frames, faces={0: "Calm"}, looped=True, stride=stride)
    half = frames // 2

    def loop(keys):
        """The same once more before and after, so that the curves run through the seam."""
        return [(f + frames * round_, *rest) for round_ in (-1, 0, 1) for f, *rest in keys]

    def steps(one):
        """What happens with the left foot in front happens again, the other way round, with the right one."""
        other = [(f + half, tuple(-v if i in (1, 2, 3) else v for i, v in enumerate(value))) for f, value in one]
        return loop(one + other)

    m.trunk("Root", steps([
        (0, (-15, -15, 2, 0.02, -0.28, 0)),
        (3, (-17, -9, -4, -0.06, -0.4, 0.02)),
        (7, (-13, 8, -3, -0.03, -0.14, 0)),
        (11, (-12, 15, 0, 0, 0.1, 0)),
    ]))
    m.trunk("Waist", steps([
        (1, (-20, 26, -2)),
        (5, (-23, 16, 4)),
        (9, (-18, -14, 3)),
        (13, (-16, -27, 0)),
    ]))
    m.trunk("Neck", steps([(2, (-4, 2, -1)), (6, (-6, 2, 1)), (13, (1, -2, 1))]))

    def stride_of(side, start):
        x, turn = (-0.3, 3) if side == "Left" else (0.3, -3)
        down = stands * frames
        keys = [
            (0, (x, front, 0, 6, turn), "Linear"),
            (1, (x, front + (back - front) / down, 0, 0, turn), "Linear"),
            (3, (x, front + (back - front) * 3 / down, 0, -14, turn), "Linear"),
            (down, (x, back, 0, -56, turn), "Linear"),
            (8, (x, 1.6, 0.6, -80, turn)),
            (12, (x, 1.1, 0.95, -66, turn)),
            (17, (x, -0.35, 0.7, -18, turn)),
            (22, (x, -1.5, 0.85, 12, turn)),
            (28, (x, -1.45, 0.35, 18, turn)),
        ]
        return loop([((f + start) % frames, *rest) for f, *rest in sorted(keys, key=lambda k: (k[0] + start) % frames)])

    m.foot("Left", stride_of("Left", 0))
    m.foot("Right", stride_of("Right", half))

    def trails(side, start):
        x = -1 if side == "Left" else 1
        keys = [
            (3, (1.5 * x, 2.75, 1.0), (0.3 * x, -0.2, 1), (x, 0.5, -0.1)),
            (11, (1.6 * x, 3.2, 1.35), (0.55 * x, 0.12, 1), (x, 0.5, 0)),
            (19, (1.45 * x, 2.8, 0.75), (0.25 * x, -0.22, 1), (x, 0.5, 0)),
            (27, (1.65 * x, 3.1, 1.15), (0.5 * x, 0.05, 1), (x, 0.5, 0)),
        ]
        return loop([((f + start) % frames, *rest) for f, *rest in sorted(keys, key=lambda k: (k[0] + start) % frames)])

    m.arm("Left", trails("Left", half))
    m.arm("Right", trails("Right", 0))


def no_quiet_moves(body):
    """
    The left arm throws the cord, and it takes her along by that arm: hand first, then chest, hips, legs. She lands out of the
    flight into the first cut and lets its swing carry her round into the second.
    """
    m = Move(body, "NoQuietMoves", 49, contact=14, faces={0: "Smug", 9: "Fierce", 40: "Calm"})
    m.trunk("Root", [
        (0, READY_ROOT),
        (3, (-10, 34, -4, -0.05, -0.55, 0.1), "Out"),
        (6, (-20, -34, 4, 0.04, -0.5, 0.05), "In"),
        (9, (-64, -28, 8, 0.04, 0.05, -0.2), "InOut"),
        (11, (-52, -52, 8, 0.1, 0.1, -0.3)),
        (13, (-26, 4, 0, 0, -0.35, -0.6), "In"),
        (14, (-22, 28, -6, -0.05, -0.5, -0.72), "Linear"),
        (17, (-20, 62, -10, -0.14, -0.74, -0.6), "Out"),
        (20, (-18, 68, -9, -0.14, -0.78, -0.5), "Linear"),
        (22, (-10, -50, 0, 0, -0.3, -0.5), "In"),
        (25, (-20, -292, 2, 0, -0.5, -0.8), "Linear"),
        (30, (-24, -398, 10, 0.12, -0.9, -0.72), "Out"),
        (36, (-22, -396, 9, 0.1, -0.86, -0.64)),
        (49, (-13, -384, 0, 0, -0.2, -0.24), "InOut"),
    ])
    m.trunk("Waist", [
        (0, READY_WAIST),
        (3, (2, 26, -4), "Out"),
        (6, (-4, -24, 4), "In"),
        (9, (14, -20, 2), "InOut"),
        (12, (8, -40, 4)),
        (14, (-6, 12, -4), "In"),
        (18, (-6, 34, -8), "Out"),
        (21, (-4, 38, -6)),
        (25, (-4, -4, 0), "InOut"),
        (31, (-8, -36, 8), "Out"),
        (37, (-6, -32, 8)),
        (49, READY_WAIST, "InOut"),
    ])
    m.trunk("Neck", [
        (0, READY_LOOK),
        (4, (-2, -4, -4), "Out"),
        (9, (10, 0, 4)),
        (15, (-8, -4, -6), "In"),
        (20, (-4, -8, -6), "Out"),
        (24, (-4, -330, 0), "InOut"),
        (30, (-6, -356, 9), "Out"),
        (49, (-1, -360, 0), "InOut"),
    ])
    m.foot("Left", [
        (0, READY_LEFT_FOOT),
        (6, (-0.42, -0.95, 0, -20, 0), "Linear"),
        (9, (-0.35, 1.75, 1.35, -84, 0), "Out"),
        (11, (-0.4, 0.3, 1.5, -40, 0)),
        (13, (-0.45, -1.6, 0.2, 14, 8)),
        (14, (-0.45, -1.6, 0, 0, 12), "Linear"),
        (20, (-0.4, -1.0, 0, 0, 26), "InOut"),
        (22, (-0.3, -0.6, 0, -28, -50), "In"),
        (25, (-0.45, 0.35, 0.3, -40, -220)),
        (28, (-0.6, 1.15, 0, -46, -345), "Out"),
        (37, (-0.6, 1.15, 0, -44, -345)),
        (43, (-0.5, 0, 0.3, -10, -350)),
        (49, (*READY_LEFT_FOOT[:4], READY_LEFT_FOOT[4] - 360), "In"),
    ])
    m.foot("Right", [
        (0, READY_RIGHT_FOOT),
        (6, (0.5, 1.15, 0, -54, -20), "Linear"),
        (9, (0.35, 2.1, 1.1, -84, 0), "Out"),
        (11, (0.4, 1.6, 1.3, -76, 0)),
        (14, (0.5, 1.35, 0, -56, -4), "In"),
        (20, (0.6, 1.1, 0, -44, 14), "InOut"),
        (22, (0.75, -0.3, 0.5, -20, -50)),
        (25, (0.5, -1.4, 0.05, 6, -350)),
        (26, (0.5, -1.5, 0, 0, -364), "Linear"),
        (37, (0.5, -1.45, 0, 0, -366)),
        (43, (0.55, -0.2, 0, -14, -376)),
        (49, (*READY_RIGHT_FOOT[:4], READY_RIGHT_FOOT[4] - 360), "InOut"),
    ])
    m.arm("Left", [
        (0, "Ready"),
        (3, (-1.2, 4.9, 0.7), (-0.3, 0.8, 0.5), (-0.6, 0, 1), "Out"),
        (6, (0.1, 4.3, -2.6), (0.1, 0.2, -1), (-1, 0, 0), "In"),
        (9, (-0.1, 4.2, -3.4), (0.05, 0.2, -1), (-1, 0, 0)),
        (12, (0.9, 3.0, -0.9), (0.9, -0.2, 0.3), (-0.2, 0.3, -1)),
        (13, (0.6, 3.3, -1.9), (1, -0.1, -0.4), (-0.6, 0.2, -1)),
        (14, (-0.7, 3.8, -2.3), (-0.34, 0.14, -1), (-1, 0, 0), "Linear"),
        (15, (-1.45, 4.2, -1.9), (-0.9, 0.25, -0.35), (-1, 0, 0.3), "Linear"),
        (18, (-1.9, 4.6, -0.1), (-0.6, 0.5, 0.7), (-0.6, -0.4, 0.6), "Out"),
        (21, (-1.7, 4.3, 0.6), (-0.4, 0.4, 0.9), (-0.6, -0.4, 0.6)),
        (25, *wide_arm("Left", -296, 3.4, 0), "InOut"),
        (31, (-1.9, 3.2, -1.4), (-0.9, 0.1, -0.5), (-0.6, -0.4, 0.6), "Out"),
        (37, (-1.7, 3.1, -1.5), (-0.8, 0, -0.6), (-0.8, -0.3, 0.6)),
        (43, (-1.2, 3.0, -1.5), (-0.5, 0.1, -0.85), (-0.7, -0.6, 0.4)),
        (49, "Ready", "InOut"),
    ])
    m.arm("Right", [
        (0, "Ready"),
        (4, (1.3, 2.9, -1.1), (0.5, -0.4, -0.7), (1, 0, 0.4), "Out"),
        (9, (1.5, 3.5, 1.0), (0.45, 0.1, 1), (1, 0.4, 0)),
        (12, (1.3, 3.5, 1.3), (0.6, 0.2, 0.9), (1, 0.4, 0)),
        (15, (1.4, 3.2, 0.3), (0.7, -0.3, 0.7), (1, 0.2, 0.6), "InOut"),
        (18, (-0.6, 2.5, -1.4), (-0.9, 0.05, 0.2), (0.5, 0.3, -1), "Out"),
        (20, (-1.0, 2.4, -1.1), (-0.8, 0.1, 0.5), (0.2, 0.3, -1), "Linear"),
        (22, *wide_arm("Right", -14, 3.6, 0.9), "In"),
        (25, *wide_arm("Right", -296, 3.9, 0.7), "Linear"),
        (27, (1.9, 3.2, -1.6), (0.9, -0.1, -0.45), (1, 0, 0.3), "Linear"),
        (31, (1.9, 2.4, 0.9), (0.7, -0.15, 0.8), (0.8, 0.3, 0.6), "Out"),
        (37, (1.8, 2.5, 0.9), (0.7, -0.15, 0.8), (0.8, 0.3, 0.6)),
        (43, (1.6, 2.6, 0.6), (0.6, -0.6, 0.5), (0.6, 0.2, 0.8)),
        (49, "Ready", "InOut"),
    ])


MOVES = {
    "M1_1": first_cut,
    "M1_2": second_cut,
    "M1_3": both_down,
    "M1_4": round_cut,
    "Sprint": sprint,
    "NoQuietMoves": no_quiet_moves,
}


def main():
    wanted = gamerig.script_arguments() or list(MOVES)
    body = gamerig.rig()
    posing.learn_ready(body, bpy.data.actions["M1_1" + gamerig.OLD])
    for name in wanted:
        MOVES[name](body)
        print("made", name)
    bpy.ops.wm.save_mainfile()


main()
