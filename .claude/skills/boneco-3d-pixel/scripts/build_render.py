# Blender headless: monta o corpo do personagem sobre o esqueleto Mixamo, aplica os clipes e renderiza
# 3 passes por quadro (id de material, normal na câmera, profundidade) em supersample. O pixelize.py faz o resto.
# uso: blender -b --factory-startup --python build_render.py -- <tmp> <ficha> [clipes...]  (normalmente via run.py)
import bpy, sys, os, json, math
from mathutils import Vector, Matrix
from bpy_extras.object_utils import world_to_camera_view

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ficha

args = sys.argv[sys.argv.index("--") + 1:]
ROOT = os.path.abspath(args[0])
META_ONLY = "--so-meta" in args  # só refaz marcadores no meta.json (sem render): marcador novo em minutos
ONLY = set(a for a in args[2:] if not a.startswith("--"))
cfg = ficha.carrega(args[1])
B = cfg["body"]
R = cfg["render"]
OUT = os.path.join(ROOT, "out", cfg["name"])

# Cores puras: sobrevivem à curva sRGB sem mudar, o pixelize acha o id pelo vizinho mais próximo.
IDS = {"skin": (1, 0, 0), "shirt": (0, 1, 0), "shorts": (0, 0, 1), "glove": (1, 1, 0),
       "shoe": (1, 0, 1), "hair": (0, 1, 1), "eye": (1, 1, 1), "cuff": (0.5, 0, 0), "sole": (0, 0.5, 0),
       "head": (0, 0, 0.5), "rope": (0.5, 0.5, 0), "collar": (0, 0.5, 0.5), "sleeve": (0.5, 0, 0.5),
       "sock": (0, 1, 0.5), "waist": (1, 0.5, 0)}  # head = volume 3D da cabeça; o pixelize apaga e carimba o mapa de pixels do jogo


def ctx(active, selected):
    return bpy.context.temp_override(active_object=active, object=active, selected_objects=selected,
                                     selected_editable_objects=selected)


def emission_mat(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission")
    e.inputs["Color"].default_value = (*rgb, 1)
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(e.outputs[0], o.inputs["Surface"])
    return m


def import_armature(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(ROOT, path))
    new = [o for o in bpy.data.objects if o not in before]
    return next(o for o in new if o.type == "ARMATURE"), new


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
arm, _ = import_armature(cfg["base_fbx"])
arm.name = "rig"
arm.scale = arm.scale * B.get("height_scale", 1.0)  # altura: escala o esqueleto inteiro (anima igual)
arm.data.pose_position = "REST"
bpy.context.view_layer.update()
MW = arm.matrix_world


def J(name):  # posição de repouso (mundo) da cabeça do osso
    return MW @ arm.data.bones["mixamorig:" + name].head_local


def BW(name):  # matriz de repouso (mundo) do osso
    return MW @ arm.data.bones["mixamorig:" + name].matrix_local


UP = Vector((0, 0, 1))
fwd = ((J("LeftToeBase") - J("LeftFoot")) + (J("RightToeBase") - J("RightFoot")))
fwd.z = 0
FWD = fwd.normalized()
RIGHT = FWD.cross(UP).normalized()

# ---------- corpo: metaballs ----------
# Uma família por parte (tronco, cada braço, cada perna): dentro da família as juntas fundem lisas
# (sem cara de Lego); entre famílias nada funde (perna não gruda na perna, braço não gruda no peito).
MBS = B.get("mb_scale", 1.7)  # o metaball desenha menor que o raio pedido: compensação empírica
FAM = {}
cur = None


def family(name):
    global cur
    m = bpy.data.metaballs.new(name)
    m.resolution = m.render_resolution = 0.012
    m.threshold = 0.6
    FAM[name] = m
    cur = m


def ball(p, r):
    e = cur.elements.new()
    e.co = p
    e.radius = r * MBS


def seg(a, b, ra, rb):
    n = max(2, math.ceil((b - a).length / (min(ra, rb) * 0.5)))
    for i in range(n + 1):
        t = i / n
        ball(a.lerp(b, t), ra + (rb - ra) * t)


def slab(c, half_w, half_d):  # fatia achatada do tronco: fileira de bolas na largura
    n = 3
    for i in range(n):
        x = -half_w + half_d + (2 * (half_w - half_d)) * i / (n - 1)
        ball(c + RIGHT * x, half_d)


family("torso")
spine = [J("Hips"), J("Spine"), J("Spine1"), J("Spine2"), J("Neck")]
widths = [B["hips"], B["waist"], B["waist"], B["chest"], [B["chest"][0] * 0.8, B["chest"][1] * 0.9]]
for i in range(len(spine) - 1):
    for k in range(4):
        t = k / 4
        w = [widths[i][j] + (widths[i + 1][j] - widths[i][j]) * t for j in range(2)]
        c = spine[i].lerp(spine[i + 1], t)
        slab(c, w[0], w[1])
        if i < 2 and B.get("belly", 0) > 0:  # barriga: volume extra para a frente no baixo do tronco
            bump = math.sin(math.pi * (i + t) / 2)
            ball(c + FWD * (w[1] * 0.5 + B["belly"] * bump), w[1] * 0.85 + B["belly"] * 0.9 * bump)
seg(J("Neck"), J("Head"), B["neck"], B["neck"])
for s in ("Left", "Right"):
    family("arm" + s)
    seg(J(s + "Shoulder").lerp(J(s + "Arm"), 0.35), J(s + "Arm"), B["shoulder"], B["upper_arm"][0])
    seg(J(s + "Arm"), J(s + "ForeArm"), *B["upper_arm"])
    seg(J(s + "ForeArm"), J(s + "Hand"), *B["forearm"])
    family("leg" + s)
    seg(J("Hips").lerp(J(s + "UpLeg"), 0.6), J(s + "UpLeg"), B["thigh"][0], B["thigh"][0])
    seg(J(s + "UpLeg"), J(s + "Leg"), *B["thigh"])
    seg(J(s + "Leg"), J(s + "Foot"), *B["shin"])

parts = []
for name, m in FAM.items():
    o = bpy.data.objects.new(name, m)
    scene.collection.objects.link(o)
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    with ctx(o, [o]):
        bpy.ops.object.convert(target="MESH")
    parts.append(bpy.context.view_layer.objects.active)
bpy.ops.object.select_all(action="DESELECT")
for o in parts:
    o.select_set(True)
body = parts[0]
bpy.context.view_layer.objects.active = body
with ctx(body, parts):
    bpy.ops.object.join()
body.name = "body"
for p in body.data.polygons:
    p.use_smooth = True

# pesos automáticos (calor dos ossos)
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
with ctx(arm, [body, arm]):
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
groups = {g.index: g.name.replace("mixamorig:", "") for g in body.vertex_groups}
assert groups, "pesos automáticos falharam"
# trapézio: o calor dos ossos prende a "tampa" do tronco ao pescoço, e ela balança com a cabeça no idle.
# Fora do cilindro do pescoço, o peso do Neck passa para o Spine2 (o trapézio segue o peito).
_vg = {g.name.replace("mixamorig:", ""): g for g in body.vertex_groups}
_n0, _n1 = J("Neck"), J("Head")
_axis = (_n1 - _n0).normalized()
for v in body.data.vertices:
    off = v.co - _n0
    if (off - _axis * off.dot(_axis)).length < B["neck"] * 1.4:
        continue
    for g in v.groups:
        if groups.get(g.group) in ("Neck", "Head"):
            w = g.weight
            _vg[groups[g.group]].remove([v.index])
            _vg["Spine2"].add([v.index], w, "ADD")

# material por face: osso dominante (e, na coxa, a altura: o calção cobre o alto)
mats = {k: emission_mat(k, v) for k, v in IDS.items()}
for k in ("skin", "shirt", "shorts", "collar", "sleeve", "sock", "waist"):
    body.data.materials.append(mats[k])
SHIRT = {"Spine", "Spine1", "Spine2"}
CHEST_W = B["chest"][0] * 0.9  # daqui pra fora do tronco já é o ombro (deltoide)


def region(v):
    # 0 pele, 1 regata, 2 calção, 3 "collar" (cava e decote: o que a regata deixa de fora e a camiseta cobre),
    # 4 "sleeve" (manga curta), 5 "sock" (canela: meião), 6 "waist" (cós do calção). O corte é geometria fixa na pose de repouso, não o osso de maior peso: perto do ombro
    # quem manda é o osso do ombro e a regata virava tomara que caia. O pixelize pinta 3 e 4 como pele (regata) ou roupa.
    if not v.groups:
        return 0
    g = max(v.groups, key=lambda x: x.weight)
    name = groups.get(g.group, "")
    rel = v.co - J("Spine2")
    lat, fw = abs(rel.dot(RIGHT)), rel.dot(FWD)
    if name.endswith("Arm") and not name.endswith("ForeArm"):  # braço de cima: manga até sleeve_len
        a, b = J(name), J(name[:-3] + "ForeArm")
        return 4 if (v.co - a).dot(b - a) / (b - a).length_squared < B.get("sleeve_len", 0.4) else 0
    torso = name in SHIRT or name == "Hips" or name.endswith("Shoulder") or name == "Neck"
    if torso and v.co.z > J("Neck").z - 0.01 and (lat < B["neck"] * 1.1 or v.co.z > J("Neck").z + 0.06):
        return 0  # pescoço (o alto do trapézio, mais pro lado, é onde passa a alça)
    if torso and v.co.z > J("Hips").z + B.get("waistband", 0.04) + 0.1:
        c0, c1 = B.get("strap", [0.055, 0.095])  # alça: faixa a esta distância do meio do corpo (m)
        if lat > CHEST_W:
            return 4
        if v.co.z < J("LeftArm").z - B.get("armhole", 0.05):
            return 1  # corpo da regata, abaixo da cava
        if lat > c1:
            return 3  # cava
        if lat >= c0:
            return 1  # alça, por cima do ombro
        return 1 if v.co.z < J("Neck").z - B.get("scoop_front" if fw > 0 else "scoop_back", 0.09 if fw > 0 else 0.04) else 3
    if name in SHIRT or name == "Hips":
        # cintura do calção: um pouco acima da junta do quadril
        dz = v.co.z - J("Hips").z - B.get("waistband", 0.04)
        return 1 if dz >= 0 else 6 if dz > -B.get("waist_h", 0.035) else 2
    if name.endswith("UpLeg"):
        s = name[:-5]
        a, b = J(s + "UpLeg"), J(s + "Leg")
        t = (v.co - a).dot(b - a) / (b - a).length_squared
        return 2 if t < B.get("shorts_len", 0.45) else 0
    if name.endswith("Leg") or name.endswith("Foot"):
        s = name.replace("Leg", "").replace("Foot", "")
        a, b = J(s + "Leg"), J(s + "Foot")
        return 5 if (v.co - a).dot(b - a) / (b - a).length_squared > B.get("sock_from", 0.38) else 0
    return 0


reg = [region(v) for v in body.data.vertices]
for p in body.data.polygons:
    vals = [reg[i] for i in p.vertices]
    p.material_index = max(set(vals), key=vals.count)


# ---------- peças rígidas (rígido é o certo: luva, tênis, cabeça) ----------
def ellipsoid(name, mat, bone, center, dims, rot):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=1)
    o = bpy.context.active_object
    o.name = name
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mats[mat])
    world = Matrix.Translation(center) @ rot.to_4x4() @ Matrix.Diagonal((*dims, 1))
    o.parent = arm
    o.parent_type = "BONE"
    o.parent_bone = "mixamorig:" + bone
    bpy.context.view_layer.update()
    o.matrix_world = world
    return o


def basis(right, up, fwd):  # eixos do personagem -> matriz de rotação (x=lado, y=frente, z=cima)
    return Matrix((right, fwd, up)).transposed()


ROT_BODY = basis(RIGHT, UP, FWD)
head_c = J("Head") + UP * (B["head"][2] * 0.75) + FWD * 0.015
ellipsoid("head", "head", "Head", head_c, B["head"], ROT_BODY)
# cabelo: casca um pouco maior que a cabeça, deslocada para cima e para trás (cobre topo e nuca, deixa o rosto)
hr = B.get("hair", {"up": 0.045, "back": 0.022, "scale": [1.06, 1.04, 0.88]})
ellipsoid("hair", "head", "Head", head_c + UP * hr["up"] - FWD * hr["back"],
          [B["head"][i] * hr["scale"][i] for i in range(3)], ROT_BODY)
LOCS = {}  # marcadores projetados por quadro: olho (vira pixel no pixelize), luvas e cabeça (para o manifest do jogo)


def locator(name, bone, p):
    e = bpy.data.objects.new("loc_" + name, None)
    scene.collection.objects.link(e)
    e.parent = arm
    e.parent_type = "BONE"
    e.parent_bone = "mixamorig:" + bone
    bpy.context.view_layer.update()
    e.matrix_world = Matrix.Translation(p)
    LOCS[name] = e


locator("eye", "Head", head_c + FWD * (B["head"][1] * B.get("eye_fwd", 0.62)) + RIGHT * (B["head"][0] * 0.9) + UP * B.get("eye_up", 0.012))
# rosto: nariz e orelha (do lado da câmera) são volumes de verdade; a linha interna desenha a orelha sozinha
ellipsoid("nose", "head", "Head", head_c + FWD * (B["head"][1] * 0.96) - UP * 0.012, B.get("nose", [0.022, 0.03, 0.026]), ROT_BODY)
ellipsoid("ear", "head", "Head", head_c + RIGHT * (B["head"][0] * 0.93) - FWD * 0.012, B.get("ear", [0.016, 0.026, 0.036]), ROT_BODY)
locator("head", "Head", head_c)
locator("head_top", "Head", head_c + UP * B["head"][2])  # inclinação da cabeça carimbada
locator("head_front", "Head", head_c + FWD * B["head"][1])  # para onde o rosto aponta (lado do carimbo)
# âncoras do guarda-roupa do jogo: símbolo da escola (peito, nas costas; coxa do lado da câmera) e remendo do patrocínio (quadril)
locator("hip", "Hips", J("Hips"))
locator("neck", "Neck", J("Neck"))
locator("sym_chest", "Spine2", J("Spine1").lerp(J("Neck"), 0.45) + RIGHT * B["chest"][0] - FWD * B["chest"][1] * 0.35)
locator("sym_leg", "RightUpLeg", J("RightUpLeg").lerp(J("RightLeg"), 0.3) + RIGHT * B["thigh"][0])
for s in ("Left", "Right"):
    hm = BW(s + "Hand")
    rot = hm.to_quaternion().to_matrix()
    axis = (rot @ Vector((0, 1, 0))).normalized()
    g = B["glove"]
    gl = ellipsoid(s + "_glove", "glove", s + "Hand", J(s + "Hand") + axis * g[2] * 0.75, [g[0], g[2], g[1]], rot)
    LOCS["glove_" + s.lower()] = gl
    ellipsoid(s + "_cuff", "cuff", s + "Hand", J(s + "Hand") + axis * 0.01, [g[0] * 0.72, B.get("cuff_len", 0.035), g[1] * 0.72], rot)
    sh = B["shoe"]
    toe = MW @ arm.data.bones["mixamorig:" + s + "ToeBase"].tail_local
    c = J(s + "Foot").lerp(toe, 0.5)
    c.z = sh[1] * 0.9
    ellipsoid(s + "_shoe", "shoe", s + "Foot", c, [sh[0], sh[2], sh[1]], ROT_BODY)
    ellipsoid(s + "_sole", "sole", s + "Foot", c - UP * sh[1] * 0.7, [sh[0] * 1.03, sh[2] * 1.03, sh[1] * 0.38], ROT_BODY)

# ---------- câmera ortográfica de lado (personagem olhando para a direita da tela) ----------
fw, fh = R["frame"]
ss = R["supersample"]
ppm = R["px_per_m"]
cam_d = cam = bpy.data.cameras.new("cam")
# câmera girada (garagem): "cam_yaw" graus em volta do corpo para o lado da frente, "cam_pitch" graus olhando de cima,
# "cam_dist" metros = perspectiva (sem ela, ortográfica). Padrão = perfil puro, como sempre foi.
YAW, PITCH = math.radians(R.get("cam_yaw", 0)), math.radians(R.get("cam_pitch", 0))
DIST = R.get("cam_dist", 10.0)
if "cam_dist" in R:
    cam.type, cam.sensor_fit, cam.sensor_width = "PERSP", "AUTO", 36
    cam.lens = 36 * DIST / (max(fw, fh) / ppm)  # no plano do pivô a escala é a mesma da ortográfica (ppm)
else:
    cam.type = "ORTHO"
    cam.ortho_scale = max(fw, fh) / ppm
cam.clip_start, cam.clip_end = 0.1, 30
camo = bpy.data.objects.new("cam", cam)
scene.collection.objects.link(camo)
scene.camera = camo
hip0 = J("Hips")
ground = Vector((hip0.x, hip0.y, 0.0))
view = ((-RIGHT * math.cos(YAW) - FWD * math.sin(YAW)) * math.cos(PITCH) - UP * math.sin(PITCH)).normalized()
CZ = -view
CX = UP.cross(CZ).normalized()  # direita da tela (yaw 0: = FWD)
CY = CZ.cross(CX)
center = ground + CY * ((R["pivot"][1] - fh / 2) / ppm) - CX * ((R["pivot"][0] - fw / 2) / ppm)
CAM0 = Matrix.Translation(center - view * DIST) @ Matrix((CX, CY, CZ)).transposed().to_4x4()
camo.matrix_world = CAM0

scene.render.engine = "CYCLES"
scene.cycles.samples = 1
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 0
scene.cycles.filter_width = 0.01
scene.render.film_transparent = True
scene.render.resolution_x, scene.render.resolution_y = fw * ss, fh * ss
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.image_settings.color_depth = "16"
scene.view_settings.view_transform = "Standard"
scene.view_settings.look = "None"


def override_mat(kind):
    m = bpy.data.materials.new("ov_" + kind)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission")
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(e.outputs[0], o.inputs["Surface"])
    if kind == "nrm":
        g = nt.nodes.new("ShaderNodeNewGeometry")
        vt = nt.nodes.new("ShaderNodeVectorTransform")
        vt.vector_type, vt.convert_from, vt.convert_to = "NORMAL", "WORLD", "CAMERA"
        mm = nt.nodes.new("ShaderNodeVectorMath")
        mm.operation = "MULTIPLY_ADD"
        mm.inputs[1].default_value = (0.5, 0.5, 0.5)
        mm.inputs[2].default_value = (0.5, 0.5, 0.5)
        nt.links.new(g.outputs["Normal"], vt.inputs[0])
        nt.links.new(vt.outputs[0], mm.inputs[0])
        nt.links.new(mm.outputs[0], e.inputs["Color"])
    else:
        cd = nt.nodes.new("ShaderNodeCameraData")
        mr = nt.nodes.new("ShaderNodeMapRange")
        mr.inputs["From Min"].default_value = DIST - 1.5
        mr.inputs["From Max"].default_value = DIST + 1.5
        nt.links.new(cd.outputs["View Z Depth"], mr.inputs["Value"])
        nt.links.new(mr.outputs["Result"], e.inputs["Color"])
    return m


OV = {"id": None, "nrm": override_mat("nrm"), "dep": override_mat("dep")}
arm.data.pose_position = "POSE"
arm.animation_data_create()

# cabeçalho comum no meta.json; cada clipe grava o seu <clipe>/meta.json (vários Blenders em paralelo não se atropelam)
meta = {"ids": IDS, "frame": [fw, fh], "supersample": ss, "pivot": R["pivot"], "px_per_m": ppm,
        "depth_range": [DIST - 1.5, DIST + 1.5], "view_transform": "Standard"}
for clip, cc in cfg["clips"].items():
    if ONLY and clip not in ONLY:
        continue
    a2, new = import_armature(cc["fbx"])
    act = a2.animation_data.action
    act.use_fake_user = True
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    arm.animation_data.action = act
    if hasattr(arm.animation_data, "action_slot") and arm.animation_data.action_slot is None and len(act.slots):
        arm.animation_data.action_slot = act.slots[0]
    f0, f1 = (int(x) for x in act.frame_range)
    frames = list(range(f0, f1 + 1, cc.get("step", 2)))
    lock = cc.get("root_lock", cfg.get("root_lock", 1.0))  # 1 = parado no pivô; 0 = anda como o mocap
    P = cc.get("pose")  # pose montada: base = este fbx, ossos de "bones" vêm de outro fbx num quadro (ver SKILL.md)
    if P:
        frames = frames[:P["length"]]
        d2, dnew = import_armature(P["from"])
        bpy.context.scene.frame_set(P["frame"])  # anima o doador no quadro escolhido
        donor = {b: d2.pose.bones["mixamorig:" + b].rotation_quaternion.copy() for b in P["bones"]}
        for o in dnew:
            bpy.data.objects.remove(o, do_unlink=True)
        arm.animation_data.action = act  # a importação não mexe no rig, mas garante a action da base

        def pose_key(i):  # (peso, empurrão px) interpolado nas chaves [quadro, peso, px]
            K = P["keys"]
            for (a, wa, pa), (b, wb, pb) in zip(K, K[1:]):
                if a <= i <= b:
                    t = (i - a) / max(1, b - a)
                    return wa + (wb - wa) * t, pa + (pb - pa) * t
            return K[-1][1], K[-1][2]

        assert pose_key(0) == (P["keys"][0][1], P["keys"][0][2])
        IK = {}  # ajuste fino: puxa o pulso de cada lado para [frente, cima, lado] (m) a partir do centro da cabeça
        for side, off in P.get("ik", {}).items():
            tgt = bpy.data.objects.new("ik_" + side, None)
            scene.collection.objects.link(tgt)
            con = arm.pose.bones["mixamorig:%sForeArm" % side].constraints.new("IK")
            con.target, con.chain_count = tgt, 2  # sem polo: parte da pose da doadora, então o cotovelo fica onde ela pôs
            IK[side] = (tgt, con, Vector(off))

    def hip_now():
        return MW @ arm.pose.bones["mixamorig:Hips"].head

    ROPE = None
    if cc.get("corda"):
        # corda de pular 3D (o Mixamo não tem): curva com espessura presa nas luvas; aparece na frente/atrás do corpo sozinha.
        # Fase pelo pulo: quadril mais alto = corda embaixo do pé; uma volta por pulo (atrás -> em cima -> frente -> embaixo)
        hz = []
        for f in frames:
            scene.frame_set(f)
            hz.append(hip_now().z)
        picos = [k for k in range(1, len(hz) - 1) if hz[k] > hz[k - 1] and hz[k] >= hz[k + 1]]
        per = (picos[-1] - picos[0]) / max(1, len(picos) - 1)
        TH = []
        for k in range(len(hz)):
            a = max([p for p in picos if p <= k], default=picos[0] - per)
            b = min([p for p in picos if p > k], default=a + per)
            TH.append(2 * math.pi * (k - a) / (b - a))
        scene.frame_set(frames[hz.index(min(hz))])
        bpy.context.view_layer.update()
        gw = lambda s: LOCS["glove_" + s].matrix_world.translation.copy()
        RR = (gw("left").z + gw("right").z) / 2 + 0.05  # comprimento: da mão até 5 cm abaixo do pé (no chão)
        cu = bpy.data.curves.new("rope", "CURVE")
        cu.dimensions, cu.bevel_depth, cu.bevel_resolution = "3D", cc.get("corda_mm", 15) / 1000, 2
        sp_ = cu.splines.new("NURBS")
        sp_.points.add(6)
        sp_.order_u, sp_.use_endpoint_u = 3, True
        ROPE = bpy.data.objects.new("rope", cu)
        ROPE.data.materials.append(mats["rope"])
        scene.collection.objects.link(ROPE)

        def rope_pose(i):
            L, Rh = gw("left"), gw("right")
            mid = (L + Rh) / 2
            t = TH[i]
            dirv = -UP * math.cos(t) - FWD * math.sin(t)  # 0 = embaixo, 90° = atrás, 180° = em cima, 270° = na frente
            vel = UP * math.sin(t) - FWD * math.cos(t)
            apex = mid + dirv * RR
            aL, aR = apex + (L - mid), apex + (Rh - mid)
            lag = -vel * 0.2 * RR  # o ar atrasa o meio da corda: é a curva que faz ler como corda girando
            pts = [L, (L + aL) / 2 + lag, aL, apex + lag * 0.2, aR, (Rh + aR) / 2 + lag, Rh]
            for p, v in zip(sp_.points, pts):
                p.co = (*v, 1)

        assert len(TH) == len(frames) and abs(TH[picos[0]]) < 1e-9
    scene.frame_set(frames[0])
    hip_first = hip_now()
    locs = []
    d = os.path.join(OUT, clip, "raw")
    os.makedirs(d, exist_ok=True)
    for i, f in enumerate(frames):
        scene.frame_set(f)
        push = 0.0
        if P:
            # o render reavalia a action e apagaria a pose mexida à mão: copia a pose do quadro, solta a action, aplica
            snap = {pb.name: (pb.location.copy(), pb.rotation_quaternion.copy(), pb.scale.copy()) for pb in arm.pose.bones}
            arm.animation_data.action = None
            for pb in arm.pose.bones:
                pb.location, pb.rotation_quaternion, pb.scale = snap[pb.name]
            w, push = pose_key(i)
            for b, q in donor.items():
                pb = arm.pose.bones["mixamorig:" + b]
                assert pb.rotation_mode == "QUATERNION", pb.rotation_mode
                pb.rotation_quaternion = pb.rotation_quaternion.slerp(q, w)
            bpy.context.view_layer.update()
            if IK:
                hc = LOCS["head"].matrix_world.translation.copy()
                for tgt, con, off in IK.values():
                    tgt.location = hc + FWD * off[0] + UP * off[1] + RIGHT * off[2]
                    con.influence = w
                bpy.context.view_layer.update()
        shift = (hip_first - hip0).dot(FWD) + lock * (hip_now() - hip_first).dot(FWD)
        shift = round(shift * ppm + push) / ppm  # pixel inteiro; push = câmera vai à frente = corpo empurrado para trás
        camo.matrix_world = Matrix.Translation(FWD * shift) @ CAM0  # câmera anda junto pra frente (de perfil = x da tela)
        if ROPE:
            rope_pose(i)
        bpy.context.view_layer.update()
        fr = {}
        for k, o in LOCS.items():
            u, v, z = world_to_camera_view(scene, camo, o.matrix_world.translation)
            fr[k] = [round(u * fw, 2), round((1 - v) * fh, 2), round(z, 4)]  # z = mesma escala do passe de profundidade
        locs.append(fr)
        for kind, m in ({} if META_ONLY or i not in cc.get("quadros", [i]) else OV).items():
            bpy.context.view_layer.material_override = m
            scene.render.filepath = os.path.join(d, "%s_%03d.png" % (kind, i))
            bpy.ops.render.render(write_still=True)
        if P:
            arm.animation_data.action = act
            if hasattr(arm.animation_data, "action_slot") and arm.animation_data.action_slot is None and len(act.slots):
                arm.animation_data.action_slot = act.slots[0]
    if P:
        for side, (tgt, con, _) in IK.items():
            arm.pose.bones["mixamorig:%sForeArm" % side].constraints.remove(con)
            bpy.data.objects.remove(tgt, do_unlink=True)
    if ROPE:
        bpy.data.objects.remove(ROPE, do_unlink=True)
    with open(os.path.join(OUT, clip, "meta.json"), "w") as fm:
        json.dump({"frames": len(frames), "source_frames": frames, "fps": 30 / cc.get("step", 2), "locators": locs}, fm)
    print("CLIP|%s|%d quadros" % (clip, len(frames)))
bpy.context.view_layer.material_override = None
with open(os.path.join(OUT, "meta.json"), "w") as fm:
    json.dump(meta, fm, indent=1)
print("OK|" + OUT)
