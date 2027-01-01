"""
Builds the .blend file of a character out of what dump_character.luau wrote: the body with the game's joints, the outfit as it
is today, every animation as an action called <Name>_Old, the player's camera and somebody to hit.

    blender -b -P tools/blender/build_rig.py -- out/polgar.json assets/blender/crown_taker_rig.blend

Only needed for a new character or when the game's body changes. It writes a new file: never run it over one with work in it.
"""

import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gamerig  # noqa: E402
from gamerig import BASIS, FPS, GOALS, HINGES, PARENT, RIG, TRUNK  # noqa: E402

ROOT_HEIGHT = 3  # of the middle of the root part over the floor
ROUND = 0.12  # the edges of the standard limbs
OPPONENT_AT = 6  # studs ahead: where a punch lands
AHEAD, BACK, UP = Vector((0, 1, 0)), Vector((0, -1, 0)), Vector((0, 0, 1))
GREY = (0.45, 0.47, 0.5)
FLOOR_LIGHT, FLOOR_DARK = (0.56, 0.53, 0.47), (0.44, 0.42, 0.38)


def linear(c):
    """A colour as Roblox writes it, as Blender calculates with it."""
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def material(color, metal=False):
    name = "#" + "".join("%02x" % round(c * 255) for c in color) + (" metal" if metal else "")
    found = bpy.data.materials.get(name)
    if found:
        return found
    made = bpy.data.materials.new(name)
    rgba = [linear(c) for c in color] + [1]
    made.diffuse_color = rgba  # Workbench
    made.use_nodes = True
    shader = made.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = rgba
    shader.inputs["Roughness"].default_value = 0.35 if metal else 0.75
    shader.inputs["Metallic"].default_value = 0.6 if metal else 0
    made.roughness, made.metallic = (0.35, 0.6) if metal else (0.75, 0)
    return made


def collection(name):
    made = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(made)
    return made


# ---------------------------------------------------------------------------------------------------------------- shapes


def shape(kind, size):
    """A mesh in the game's directions, size in studs."""
    form = bmesh.new()
    x, y, z = size
    round_faces = []
    if kind == "Ellipsoid":
        bmesh.ops.create_uvsphere(form, u_segments=20, v_segments=12, radius=0.5)
        bmesh.ops.scale(form, vec=(x, y, z), verts=form.verts)
        round_faces = form.faces
    elif kind in ("Cylinder", "Head"):
        across, high = (z, x) if kind == "Cylinder" else (x, y)
        bmesh.ops.create_cone(form, cap_ends=True, segments=24, radius1=across / 2, radius2=across / 2, depth=high)
        # Blender's cylinder stands on z: a head stands on the game's y, a cylinder lies along x.
        turn = Matrix.Rotation(math.pi / 2, 3, "Y" if kind == "Cylinder" else "X")
        bmesh.ops.rotate(form, matrix=turn, verts=form.verts)
        if kind == "Head":
            rims = [e for e in form.edges if sum(len(f.verts) > 4 for f in e.link_faces) == 1]
            bmesh.ops.bevel(form, geom=rims, offset=ROUND, segments=3, profile=0.5, affect="EDGES")
        round_faces = [f for f in form.faces if len(f.verts) == 4]
    elif kind == "Wedge":
        # High at the back, down to nothing at the front.
        sides = [[form.verts.new((s * x / 2, h * y / 2, d * z / 2)) for h, d in ((-1, -1), (-1, 1), (1, 1))] for s in (-1, 1)]
        bmesh.ops.contextual_create(form, geom=sides[0])
        bmesh.ops.contextual_create(form, geom=sides[1])
        bmesh.ops.bridge_loops(form, edges=form.edges[:])
        bmesh.ops.recalc_face_normals(form, faces=form.faces)
    else:
        bmesh.ops.create_cube(form, size=1)
        bmesh.ops.scale(form, vec=(x, y, z), verts=form.verts)
        if kind == "RoundedBox":
            width = min(ROUND, min(size) / 2 * 0.95)
            edges = form.edges[:]
            round_faces = bmesh.ops.bevel(form, geom=edges, offset=width, segments=3, profile=0.5, affect="EDGES")["faces"]
        elif kind != "Box":
            raise ValueError("no shape called " + kind)
    for face in round_faces:
        face.smooth = True
    mesh = bpy.data.meshes.new(kind)
    form.to_mesh(mesh)
    form.free()
    return mesh


# ------------------------------------------------------------------------------------------------------------------ body


def body_frames(data):
    """Where every limb and every joint is at rest, in the game's directions, the floor at 0."""
    limbs = {"HumanoidRootPart": Vector((0, ROOT_HEIGHT, 0))}
    joints = {}
    left = list(data["Joints"])
    while left:
        for joint in list(left):
            if joint["Parent"] in limbs:
                at = limbs[joint["Parent"]] + Vector(joint["C0"])
                joints[joint["Name"]] = (at, joint["Child"])
                limbs[joint["Child"]] = at - Vector(joint["C1"])
                left.remove(joint)
    return limbs, joints


def blender(v):
    return (BASIS @ v.to_4d()).to_3d()


def slanted(length, degrees):
    """Down, and forward by so many degrees."""
    a = math.radians(degrees)
    return (AHEAD * math.sin(a) - UP * math.cos(a)) * length


def build_armature(joints):
    armature = bpy.data.armatures.new(RIG)
    body = bpy.data.objects.new(RIG, armature)
    bpy.context.scene.collection.objects.link(body)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.mode_set(mode="EDIT")
    at = {name: blender(where) for name, (where, _) in joints.items()}
    tails = {"Root": at["Waist"], "Waist": at["Neck"], "Neck": at["Neck"] + UP}
    for side in ("Left", "Right"):
        for first, second in (("Shoulder", "Elbow"), ("Elbow", "Wrist"), ("Hip", "Knee"), ("Knee", "Ankle")):
            tails[side + first] = at[side + second]
        tails[side + "Wrist"] = at[side + "Wrist"] - UP * 0.3
        tails[side + "Ankle"] = at[side + "Ankle"] + AHEAD * 0.45
    bones = {}
    for name, parent in PARENT.items():
        bone = bones[name] = armature.edit_bones.new(name)
        bone.head, bone.tail = at[name], tails[name]
        # x points to her right in every bone. The bones of the trunk have exactly the game's directions.
        up = name in TRUNK
        bone.align_roll(BACK if up else UP if name.endswith("Ankle") else AHEAD)
        bone.parent = bones[parent] if parent else None
    # The head keeps looking where it looks, whatever the chest does: `Look` of Anim/Posture.
    bones["Neck"].use_inherit_rotation = False
    for end, leg in GOALS.items():
        target = armature.edit_bones.new(leg.goal)
        target.head, target.tail, target.roll = bones[end].head, bones[end].tail, bones[end].roll
        bend = armature.edit_bones.new(leg.bend)
        bend.head, bend.tail = at[leg.middle] + AHEAD * 2, at[leg.middle] + AHEAD * 2 + UP * 0.3
        # Two helpers find out where the knee is; the leg itself is only pointed there. They are bent at rest, because a
        # straight chain doesn't know which way to fold.
        thigh, shin = armature.edit_bones.new(leg.thigh), armature.edit_bones.new(leg.shin)
        thigh.head, thigh.tail = at[leg.top], at[leg.top] + slanted(bones[leg.top].length, 20)
        shin.head, shin.tail = thigh.tail, thigh.tail + slanted(bones[leg.middle].length, -20)
        for helper in (thigh, shin):
            helper.align_roll(AHEAD)
            helper.use_deform = False
        thigh.parent, shin.parent = bones["Root"], thigh
        target.use_deform = bend.use_deform = False
    bpy.ops.object.mode_set(mode="OBJECT")
    for bone in body.pose.bones:
        hinge = bone.name in HINGES
        # In this order the three turns of the trunk are the numbers of a pose file.
        bone.rotation_mode = "XYZ" if hinge else "ZYX" if bone.name in TRUNK else "QUATERNION"
        bone.lock_rotation = (False, hinge, hinge)
    armature.display_type = "STICK"
    body.show_in_front = True
    return body


def add_goals(body):
    """Feet stay where their goals are, and knees point at theirs. Exactly how Anim/Posture places a leg."""
    bones = body.pose.bones
    for end, leg in GOALS.items():
        reach = bones[leg.shin].constraints.new("IK")
        reach.target, reach.subtarget = body, leg.goal
        reach.pole_target, reach.pole_subtarget = body, leg.bend
        reach.pole_angle = math.radians(90)
        reach.chain_count = 2
        for name, to in ((leg.top, leg.shin), (leg.middle, leg.goal)):
            points = bones[name].constraints.new("DAMPED_TRACK")
            points.target, points.subtarget, points.track_axis = body, to, "TRACK_Y"
        # With the thigh turned towards the bend, the shortest way for the shin is around the hinge of the knee.
        rolls = bones[leg.top].constraints.new("LOCKED_TRACK")
        rolls.target, rolls.subtarget = body, leg.bend
        rolls.lock_axis, rolls.track_axis = "LOCK_Y", "TRACK_Z"
        flat = bones[end].constraints.new("COPY_ROTATION")
        flat.target, flat.subtarget = body, leg.goal


def put(mesh, name, where, home, body=None, bone=None, color=None, metal=False):
    """An object at `where` (the game's directions, floor at 0), held by a bone."""
    thing = bpy.data.objects.new(name, mesh)
    home.objects.link(thing)
    if color:
        mesh.materials.append(material(color, metal))
    world = BASIS @ where
    if bone:
        thing.parent, thing.parent_type, thing.parent_bone = body, "BONE", bone
        rest = body.data.bones[bone]
        holds = rest.matrix_local @ Matrix.Translation((0, rest.length, 0))
        thing.matrix_basis = holds.inverted() @ world
    else:
        thing.matrix_world = world
    return thing


def frame(numbers):
    p, r = numbers[:3], numbers[3:]
    return Matrix((r[0:3] + [p[0]], r[3:6] + [p[1]], r[6:9] + [p[2]], [0, 0, 0, 1]))


def dress(data, body, limbs, joints):
    bone_of = {limb: name for name, (_, limb) in joints.items()}
    skin, outfit = collection("Body"), collection("OutfitToday")
    for limb in data["Limbs"]:
        name = limb["Name"]
        where = Matrix.Translation(limbs[name])
        put(shape(limb["Shape"], limb["Size"]), name, where, skin, body, bone_of[name], limb["Color"])
    for piece in data["Clothes"]:
        limb = piece["Limb"]
        where = Matrix.Translation(limbs[limb]) @ frame(piece["At"])
        home = skin if piece["Name"].startswith("Face") else outfit
        name = limb + " " + piece["Name"]
        metal = piece["Material"] == "Metal"
        put(shape(piece["Shape"], piece["Size"]), name, where, home, body, bone_of[limb], piece["Color"], metal)


def build_opponent(data, limbs):
    """A plain grey body, arms half up, where the punch lands."""
    home = collection("Opponent")
    there = Matrix.Translation((0, 0, -OPPONENT_AT)) @ Matrix.Rotation(math.pi, 4, "Y")
    for limb in data["Limbs"]:
        where = there @ Matrix.Translation(limbs[limb["Name"]])
        put(shape(limb["Shape"], limb["Size"]), "Opponent " + limb["Name"], where, home, color=GREY)


# --------------------------------------------------------------------------------------------------------------- actions


def add_actions(data, body):
    """Every animation of the game with a key on every frame: exact, and only there to be looked at and compared."""
    rest = {n: Matrix.Translation(body.data.bones[n].head_local) @ BASIS for n in PARENT}
    for name, clip in sorted(data["Animations"].items()):
        action = bpy.data.actions.new(name + gamerig.OLD)
        action.use_fake_user = True
        action["Frames"] = clip["Frames"]
        action["Looped"] = clip["Looped"]
        if clip.get("Stride"):
            action["Stride"] = clip["Stride"]
        if clip.get("Contact") is not None:
            gamerig.mark(action, "Contact", clip["Contact"])
        for seconds, face in clip.get("Faces") or []:
            gamerig.mark(action, "Face " + face, round(seconds * FPS))
        gamerig.assign(body, action)
        gamerig.goals_on(body, 0, 0)
        bake(body, rest, clip["Poses"])
    gamerig.assign(body, None)


def bake(body, rest, poses):
    curves = {}
    before = {}
    for frame_number, pose in enumerate(poses):
        moved = {}
        for name, parent in PARENT.items():
            j = pose.get(name) or [0] * 6
            j = j + [0] * (6 - len(j))
            turn = Matrix.Translation(j[3:6])
            for axis, degrees in zip("XYZ", j[:3]):
                turn = turn @ Matrix.Rotation(math.radians(degrees), 4, axis)
            holds = moved[parent] if parent else Matrix.Identity(4)
            moved[name] = holds @ rest[name] @ turn @ rest[name].inverted()
            bone = body.data.bones[name]
            pose_bone = body.pose.bones[name]
            basis = pose_bone_basis(bone, moved[name], holds)
            if pose_bone.rotation_mode == "QUATERNION":
                q = basis.to_quaternion()
                if name in before and q.dot(before[name]) < 0:
                    q.negate()
                before[name] = q
                path, values = "rotation_quaternion", q
            else:
                order = pose_bone.rotation_mode
                e = basis.to_euler(order, before[name]) if name in before else basis.to_euler(order)
                if name == "Root":  # whole turns count
                    e = [math.radians(d) for d in j[:3]]
                else:
                    before[name] = e
                path, values = "rotation_euler", e
            for i, value in enumerate(values):
                curves.setdefault((name, path, i), []).append((frame_number, value))
            # Also where it is 0: a channel without a key keeps what the action before it left there.
            for i, value in enumerate(basis.translation):
                curves.setdefault((name, "location", i), []).append((frame_number, value))
    action = body.animation_data.action
    for (name, path, i), points in curves.items():
        if all(abs(v - points[0][1]) < 1e-6 for _, v in points):
            points = points[:1]
        curve = action.fcurves.new('pose.bones["%s"].%s' % (name, path), index=i, action_group=name)
        curve.keyframe_points.add(len(points))
        curve.keyframe_points.foreach_set("co", [c for p in points for c in p])
        for key in curve.keyframe_points:
            key.interpolation = "LINEAR"
        curve.update()


def pose_bone_basis(bone, moved, holds):
    """What has to be written into the channels of a bone so that it ends up `moved` from its rest."""
    wanted = moved @ bone.matrix_local
    parent = holds @ bone.matrix_local
    basis = parent.inverted() @ wanted
    if not bone.use_inherit_rotation:
        # It turns on its own, but its offset still goes in the directions of its parent.
        turn = bone.matrix_local.to_3x3().inverted() @ wanted.to_3x3()
        basis = Matrix.Translation(basis.translation) @ turn.to_4x4()
    return basis


# ----------------------------------------------------------------------------------------------------------------- scene


def camera(name, matrix, degrees):
    lens = bpy.data.cameras.new(name)
    lens.sensor_fit = "VERTICAL"
    lens.angle_y = math.radians(degrees)
    thing = bpy.data.objects.new(name, lens)
    bpy.context.scene.collection.objects.link(thing)
    thing.matrix_world = matrix
    return thing


def look(at, to):
    turn = (to - at).to_track_quat("-Z", "Y").to_matrix().to_4x4()
    return Matrix.Translation(at) @ turn


def build_scene(data):
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.frame_start, scene.frame_end = 0, 24
    view = data["Camera"]
    # A Roblox camera looks along -z with y up, a Blender one too: only the world around it is turned.
    behind = BASIS @ Matrix.Translation((0, ROOT_HEIGHT, 0)) @ frame(view["At"])
    scene.camera = camera("PlayerCamera", behind, view["FieldOfView"])
    camera("SideCamera", look(Vector((11.5, 1.6, 3.4)), Vector((0, 1.6, 2.7))), 40)
    camera("FrontCamera", look(Vector((4.5, 8.5, 4.4)), Vector((0, 0.3, 2.7))), 40)

    sun = bpy.data.lights.new("Sun", "SUN")
    sun.energy, sun.angle = 3.2, math.radians(8)
    thing = bpy.data.objects.new("Sun", sun)
    thing.matrix_world = look(Vector((6, -7, 12)), Vector((0, 0, 0)))
    scene.collection.objects.link(thing)
    world = bpy.data.worlds.new("Sky")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.68, 0.78, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.75
    world.color = (0.2, 0.22, 0.26)
    scene.world = world
    scene.view_settings.view_transform = "Standard"

    # A floor of squares two studs wide: a foot that slides can be seen sliding.
    form = bmesh.new()
    squares = range(-8, 8)
    for i in squares:
        for j in squares:
            corners = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            face = form.faces.new([form.verts.new((2 * x, 2 * y, 0)) for x, y in corners])
            face.material_index = (i + j) % 2
    mesh = bpy.data.meshes.new("Floor")
    form.to_mesh(mesh)
    form.free()
    mesh.materials.append(material(FLOOR_LIGHT))
    mesh.materials.append(material(FLOOR_DARK))
    collection("Floor").objects.link(bpy.data.objects.new("Floor", mesh))


def main():
    source, target = gamerig.script_arguments()[:2]
    with open(source) as file:
        data = json.load(file)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_scene(data)
    limbs, joints = body_frames(data)
    body = build_armature(joints)
    body["Character"] = data["Character"]
    dress(data, body, limbs, joints)
    build_opponent(data, limbs)
    add_goals(body)
    add_actions(data, body)
    first = "M1_1" if "M1_1" in data["Animations"] else min(data["Animations"])
    gamerig.assign(body, bpy.data.actions[first + gamerig.OLD])
    bpy.context.scene.frame_set(0)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(target), compress=True)
    print("wrote", target, len(bpy.data.actions), "actions")


main()
