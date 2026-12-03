extends SceneTree
## Polimento 1 (P1a), item 3: PRODUÇÃO do jogo de chão do Jiu-jitsu no aparelho próprio (boneco de grappling).
## Artista de Personagens. Amostra aprovada: tools/art/make_amostra_jj_chao.gd (docs/arte/mockups/polimento1_jj_chao_amostra.png).
##
## Ciclo de 5 cliques; cada clique faz UMA passagem de 3 quadros (o 3º é o contato: impacto e número):
##   A GUARDA -> RASPOU -> B POR CIMA -> PASSOU -> C CEM QUILOS -> MONTOU -> D MONTADA -> FINALIZOU -> E CHAVE DE BRAÇO
##   -> PUXOU PARA A GUARDA -> A ...
## Folhas (todas 112x60, pivô (56,54) = meio da frente do tatame, no chão; na sala o pivô vai em (322,281)):
##   fighter_jj_ground  15 quadros: passagem k = quadros 3k..3k+2 (k: 0 raspou, 1 passou, 2 montou, 3 finalizou, 4 puxou)
##   fighter_jj_entry    3 quadros: 1º clique, do lutador em pé com o boneco sentado até a guarda (A)
##   fighter_jj_hold    10 quadros: parado em cada posição: [posição k, respiração k] = quadros 2k, 2k+1
##   (o lutador sai com a luva equipada e "_disc"; + camadas do discípulo em disciple/)
##   grappling_dummy_lN_jj_ground / _entry / _hold (+ _center): o boneco INTEIRO com o tatame, mesmos quadros.
## Montagem na sala: folha do boneco embaixo, folha do lutador por cima, mesmo quadro. Onde o boneco passa na FRENTE do
## lutador, a folha do lutador tem um buraco (e o contorno do lutador em volta dele): assim a troca de luva, de visual e
## de material do boneco nunca multiplica folhas.
##
## Rodar headless a partir de uma pasta temporária com um project.godot vazio (nunca no projeto):
##   godot --headless --path <pasta_tmp> --script E:/Fightclicker/tools/art/make_sprites_jj_chao.gd -- <saida> [--previa]
##   <saida>/characters, <saida>/equipment, <saida>/disciple, <saida>/jj_meta.json (âncoras das camadas) e
##   <saida>/previa_*.png (folhas de contato para conferir). Copiar as pastas para assets/sprites, o jj_meta.json para
##   tools/art/jj_chao_meta.json e rodar tools/art/manifest_jj_chao.py para registrar no manifest.

var ROOT := ""
const FW := 112
const FH := 60
const PIV := Vector2(56, 54)
const POS_SALA := Vector2(322, 281)

const GLOVES := {
	"": {"style": "old", "ramp": ["r0", "r1", "r2"]},
	"_glove_l1": {"style": "lona", "ramp": ["br3", "cream", "white"]},
	"_glove_l2": {"style": "couro", "ramp": ["r0", "br1", "br2"]},
	"_glove_l3": {"style": "marca", "ramp": ["d1", "d2", "g0"]},
	"_glove_l4": {"style": "campeao", "ramp": ["b1", "b2", "b3"]},
}

## Materiais do boneco (n0 = lona crua; n1 = couro azul claro, aprovado pelo dono; centro = os da 8a2).
const MATS := {
	"l0": {"ramp": ["g2", "g3", "cream"], "far": ["g1", "g2", "g3"], "band": ["st1", "st2", "st3"], "mat": ["d1", "b0", "b1", "b2"]},
	"l1": {"ramp": ["b2", "b3", "white"], "far": ["b1", "b2", "b3"], "band": ["ink", "d1", "d2"], "mat": ["d1", "b0", "b1", "b2"]},
	"l0_center": {"ramp": ["g0", "g1", "g2"], "far": ["d2", "g0", "g1"], "band": ["st1", "st2", "st3"], "mat": ["r0", "r1", "r2", "r3"]},
	"l1_center": {"ramp": ["r1", "r2", "r3"], "far": ["r0", "r1", "r2"], "band": ["ink", "d1", "d2"], "mat": ["r0", "r1", "r2", "r3"]},
}
const MAT_FILE := {"l0": "grappling_dummy_l0", "l1": "grappling_dummy_l1", "l0_center": "grappling_dummy_l0", "l1_center": "grappling_dummy_l1"}
var dmat: Dictionary = MATS["l1"]

## Ponto de contato de cada passagem (relativo ao pivô): onde saem o impacto e o número.
const HIT_GROUND := [Vector2(14, -12), Vector2(22, -15), Vector2(16, -14), Vector2(24, -24), Vector2(-6, -24)]
const HIT_ENTRY := Vector2(-6, -24)
const NOMES_PASSAGEM := ["raspou", "passou a guarda", "montou", "finalizou", "puxou para a guarda"]
const NOMES_POSICAO := ["guarda fechada (por baixo)", "por cima, na guarda dele", "cem quilos", "montada", "chave de braço"]

var L
var P

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ corpo do lutador (escala da sala)
func make_build(lib, suffix: String) -> Dictionary:
	var g: Dictionary = GLOVES[suffix]
	var o: Dictionary = lib.identidade("disc")
	var sl := []
	for e in lib.SL_SIDE:
		sl.append([e[0], e[1] * 0.84, e[2] * 0.84])
	o.merge({"glove": g.style, "glove_ramp": g.ramp, "lu": 10.0, "lf": 10.5, "lt": 14.2, "ls": 13.2,
		"arm_r": [2.6, 2.0, 2.4, 1.9], "leg_r": [3.6, 2.7, 2.5, 1.5], "sl_side": sl}, true)
	return lib.build(o)

# ================================================================ BONECO
const D_TH := 12.5
const D_SH := 12.0
const D_UA := 9.0
const D_FA := 8.5
const D_TORSO := 18.0
const LAYER_BASE := {"B": 1, "M": 23, "T": 41, "L": 54, "F": 80}
const PART_OFF := {"arm_far": 0, "leg_far": 0, "torso": 1, "head": 2, "leg_near": 3, "arm_near": 3}
const ORDER := ["arm_far", "leg_far", "torso", "head", "leg_near", "arm_near"]

func dummy_geom(lib, O: Vector2, d: Dictionary) -> Dictionary:
	var hip: Vector2 = O + d.hip
	var top: Vector2
	if d.has("ang"):   # tronco pelo ângulo (0 = em pé; + = tomba para a direita), comprimento fixo
		var r := deg_to_rad(float(d.ang))
		top = hip + Vector2(sin(r), -cos(r)) * D_TORSO
	else:
		top = O + d.top
	var dn := (top - hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	var hd: Vector2 = (O + d.head) if d.has("head") else top + dn * 7.5
	var shn := top - dn * 2.0 + fr * 0.5
	var shf := top - dn * 2.5 - fr * 1.0
	var hpn := hip + fr * 0.5
	var hpf := hip - fr * 0.8
	var fn: Vector2 = O + d.fn
	var ff: Vector2 = O + d.get("ff", d.fn + V(-2, -1))
	var hn: Vector2 = O + d.hn
	var hf: Vector2 = O + d.get("hf", d.hn + V(-2, -1))
	var kn: Vector2 = lib.ik(hpn, fn, D_TH, D_SH, d.get("kn", fr))
	var kf: Vector2 = lib.ik(hpf, ff, D_TH, D_SH, d.get("kf", d.get("kn", fr)))
	var en: Vector2 = lib.ik(shn, hn, D_UA, D_FA, d.get("en", -dn))
	var ef: Vector2 = lib.ik(shf, hf, D_UA, D_FA, d.get("ef", d.get("en", -dn)))
	return {"hip": hip, "top": top, "dn": dn, "fr": fr, "hd": hd, "shn": shn, "shf": shf, "hpn": hpn, "hpf": hpf,
		"fn": fn, "ff": ff, "hn": hn, "hf": hf, "kn": kn, "kf": kf, "en": en, "ef": ef}

func _dpart(lib, g: Dictionary, part: String, id: int) -> void:
	var r: Array = dmat.ramp
	var rf: Array = dmat.far
	match part:
		"arm_far":
			lib.limb(id, g.shf, g.ef, 2.3, 2.0, rf)
			lib.limb(id, g.ef, g.hf, 2.1, 2.0, rf)
		"leg_far":
			lib.limb(id, g.hpf, g.kf, 3.9, 3.0, rf, {"bulge": 0.5, "bulge_t": 0.4, "bulge_w": 0.3})
			lib.limb(id, g.kf, g.ff, 3.0, 2.6, rf)
		"torso":
			lib.limb(id, g.hip - g.dn * 1.5, g.top - g.dn * 1.5, 5.6, 6.4, r, {"bulge": 0.6, "bulge_t": 0.75, "bulge_w": 0.25})
			var a: Vector2 = g.hip + g.dn * 1.0
			var b2: Vector2 = g.hip + g.dn * 3.0
			var band: Array = dmat.band
			for y in range(int(minf(a.y, b2.y)) - 8, int(maxf(a.y, b2.y)) + 9):
				for x in range(int(minf(a.x, b2.x)) - 8, int(maxf(a.x, b2.x)) + 9):
					if x < 0 or y < 0 or x >= lib.cw or y >= lib.ch or lib.ids[y * lib.cw + x] != id:
						continue
					var p: Vector2 = Vector2(x + 0.5, y + 0.5) - g.hip
					var t: float = p.dot(g.dn)
					if t >= 1.0 and t < 3.0:
						var s: float = p.dot(g.fr)
						lib.put(x, y, band[2] if s < -1.5 else band[1], id)
		"head":
			lib.limb(id, g.top - g.dn * 0.5, g.hd - g.dn * 3.0, 2.4, 2.2, r)
			lib.limb(id, g.hd - g.dn * 0.8, g.hd + g.dn * 0.6, 5.0, 4.8, r)
		"leg_near":
			lib.limb(id, g.hpn, g.kn, 4.1, 3.2, r, {"bulge": 0.5, "bulge_t": 0.4, "bulge_w": 0.3})
			lib.limb(id, g.kn, g.fn, 3.2, 2.7, r)
		"arm_near":
			lib.limb(id, g.shn, g.en, 2.7, 2.3, r)
			lib.limb(id, g.en, g.hn, 2.4, 2.3, r)

func _eh_boneco(id: int) -> bool:
	for lay in LAYER_BASE:
		var b0: int = LAYER_BASE[lay]
		if id >= b0 and id <= b0 + 3:
			return true
	return false

## Partes do boneco que moram na camada `lay` (só para tapar o lutador; a camada B fica atrás de tudo e não tapa nada).
func dummy_layer(lib, O: Vector2, d: Dictionary, lay: String) -> void:
	if d.is_empty() or lay == "B":
		return
	var lays: Dictionary = d.get("lays", {})
	var g := {}
	for part in ORDER:
		if lays.get(part, d.get("lay", "M")) == lay:
			if g.is_empty():
				g = dummy_geom(lib, O, d)
			_dpart(lib, g, part, int(LAYER_BASE[lay]) + int(PART_OFF[part]))

## Tira o boneco do quadro do lutador (fica o buraco onde ele passava na frente; o contorno vem no finish()).
func apagar_boneco(lib) -> void:
	var ids2: PackedInt32Array = lib.ids
	var vazio := Color(0, 0, 0, 0)
	for i in ids2.size():
		if ids2[i] != 0 and _eh_boneco(ids2[i]):
			ids2[i] = 0
			lib.img.set_pixel(i % lib.cw, i / lib.cw, vazio)
	lib.ids = ids2

func with_dummy(fp: Dictionary, d: Dictionary) -> Dictionary:
	var p := fp.duplicate()
	p["before_torso"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "M")
	p["after_torso"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "T")
	p["after_near_leg"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "L")
	p["end"] = func(lib, O, _ctx):
		dummy_layer(lib, O, d, "F")
		apagar_boneco(lib)
	return p

## Quadro do lutador (com buracos onde o boneco passa na frente).
func render_lutador(lib, b: Dictionary, fp: Dictionary, d: Dictionary, tag: String) -> Image:
	return lib.fight_frame(b, with_dummy(fp, d), tag, Vector2i(FW, FH), PIV)

## Quadro do boneco sozinho (inteiro, contorno próprio) em cima do tatame.
func render_boneco(lib, d: Dictionary) -> Image:
	lib.canvas(FW, FH)
	var g := dummy_geom(lib, PIV, d)
	for part in ORDER:
		_dpart(lib, g, part, 1 + int(PART_OFF[part]) + (1 if part == "arm_near" else 0))
	lib.joint(2, 3, g.top, 4.5)
	lib.joint(2, 4, g.hpn, 5.0)
	lib.joint(2, 1, g.hpf, 5.0)
	lib.joint(2, 5, g.shn, 3.5)
	lib.joint(2, 1, g.shf, 3.5)
	var fig: Image = lib.finish()
	var out: Image = L.blank(FW, FH)
	var mt := mat(104)
	out.blend_rect(mt, Rect2i(Vector2i.ZERO, mt.get_size()), Vector2i(int(PIV.x) - 52, int(PIV.y) - 4))
	out.blend_rect(fig, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
	return out

## Tatame comprido (cores do material).
func mat(w: int) -> Image:
	var m: Array = dmat.mat
	var im: Image = L.blank(w, 9)
	L.R(im, 1, 1, w - 2, 4, m[2])
	L.R(im, 1, 1, w - 2, 1, m[3])
	L.R(im, 1, 5, w - 2, 3, m[1])
	for x in range(4, w - 4, 4):
		L.P(im, x, 6, m[0])
	for x in range(1, w - 1, 24):
		L.R(im, x, 1, 1, 4, m[1])
	for x in range(1, w - 1):
		L.P(im, x, 0, "ink")
		L.P(im, x, 8, "ink")
	for y in range(1, 8):
		L.P(im, 0, y, "ink")
		L.P(im, w - 1, y, "ink")
	return im

# ================================================================ POSES
func F(o: Dictionary) -> Dictionary:
	return o

func D_back(o := {}) -> Dictionary:
	var d := {"hip": V(11, -6.5), "top": V(29, -7), "fn": V(-11, -2.5), "kn": V(0.2, -1),
		"hn": V(25, -2), "en": V(-1, 0.2), "lay": "M"}
	for k in o:
		d[k] = o[k]
	return d

## As 5 posições: [lutador, boneco].
func posicoes() -> Array:
	# A: GUARDA FECHADA (por baixo; pernas cruzadas nas costas do boneco, luvas nos punhos dele)
	var A := [F({"hip": V(-11, -5), "top": V(-29, -7), "head": V(-36, -9), "hrot": -75.0,
		"toef": V(15, -12), "shoef": "flat", "angf": 20.0, "kf": V(0, -1),
		"toeb": V(16, -15), "shoeb": "flat", "angb": 20.0, "kb": V(0, -1),
		"hf": V(-13, -17), "hb": V(-16, -15), "pf": V(0, 1), "pb": V(0, 1)}),
		{"hip": V(1, -14), "ang": -16.0, "fn": V(10, -3), "kn": V(-1, 0.3),
		"hn": V(-12, -17), "en": V(-1, -0.3), "lay": "M", "lays": {"arm_near": "T", "arm_far": "T", "leg_near": "T", "leg_far": "T"}}]
	# B: POR CIMA, NA GUARDA DELE (as pernas do boneco abraçam a cintura do lutador)
	var B := [F({"hip": V(-4, -15), "top": V(-1, -34),
		"toef": V(-15, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(-17, -4), "shoeb": "kneel", "kb": V(1, 0),
		"hf": V(8, -15), "hb": V(6, -17), "pf": V(0, 1), "pb": V(0, 1)}),
		D_back({"fn": V(-11, -18), "ff": V(-12, -20), "kn": V(0, -1), "lays": {"leg_near": "F", "leg_far": "B"}})]
	# C: CEM QUILOS (peito no peito; o braço da frente abraça a cabeça dele por trás)
	var C := [F({"hip": V(5, -16), "top": V(21, -21), "head": V(27, -25), "hrot": 40.0,
		"toef": V(-7, -4), "shoef": "kneel", "kf": V(1, 0.6), "toeb": V(-9, -4), "shoeb": "kneel", "kb": V(1, 0.6),
		"hf": V(37, -14), "hb": V(33, -11), "pf": V(0, 1), "pb": V(0, 1)}),
		D_back({"lays": {"head": "F"}})]
	# D: MONTADA
	var Dm := [F({"hip": V(16, -15), "top": V(17, -34),
		"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(8, -4), "shoeb": "kneel", "kb": V(1, 0),
		"hf": V(27, -16), "hb": V(25, -17), "pf": V(0, 1), "pb": V(0, 1)}),
		D_back()]
	# E: CHAVE DE BRAÇO. Para ler em 1x: o lutador reclinado, as duas luvas no punho do boneco e o braço dele ESTICADO
	# e quase vertical passando na frente da coxa (barra clara entre as luvas e o corpo), pernas por cima do peito e da cabeça.
	var E := [F({"hip": V(27, -8), "top": V(15, -23), "hrot": -25.0,
		"toef": V(53, -1), "shoef": "flat", "angf": 20.0, "kf": V(0.2, -1),
		"toeb": V(50, -4), "shoeb": "flat", "angb": 20.0, "kb": V(0.2, -1),
		"hf": V(24, -29), "hb": V(22, -28), "pf": V(-0.3, 1), "pb": V(-0.3, 1)}),
		D_back({"hn": V(25, -25), "hf": V(26, -2), "en": V(1, 0),
		"lays": {"arm_near": "L", "arm_far": "B", "leg_near": "B", "leg_far": "B", "torso": "B", "head": "B"}})]
	return [A, B, C, Dm, E]

## Passagens: 2 intermediários cada (o 3º quadro é a posição seguinte).
func intermediarios() -> Array:
	var out := []
	# 0 RASPOU (A -> B). Arco do boneco: quadril (1,-14) -> (4,-22) -> (10,-15) -> (11,-6); tronco gira -16° -> +12° -> +58° -> 90°.
	out.append([
		[F({"hip": V(-11, -6), "top": V(-29, -8), "head": V(-36, -10), "hrot": -75.0,
			"toef": V(5, -20), "shoef": "flat", "angf": -30.0, "kf": V(0, -1), "toeb": V(6, -23), "shoeb": "flat", "angb": -30.0, "kb": V(0, -1),
			"hf": V(-7, -29), "hb": V(-10, -27), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(4, -22), "ang": 12.0, "fn": V(12, -11), "kn": V(-1, 0.3), "hn": V(-6, -29), "en": V(-1, -0.3),
				"lay": "M", "lays": {"arm_near": "T", "arm_far": "T"}}],
		[F({"hip": V(-9, -7), "top": V(-21, -21), "hrot": -25.0,
			"toef": V(13, -15), "shoef": "flat", "angf": 0.0, "kf": V(0, -1), "toeb": V(14, -18), "shoeb": "flat", "angb": 0.0, "kb": V(0, -1),
			"hf": V(4, -27), "hb": V(1, -26), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(10, -15), "ang": 58.0, "fn": V(-1, -26), "kn": V(0, -1), "hn": V(14, -35), "en": V(0, -1), "lay": "M"}],
	])
	# 1 PASSOU (B -> C)
	out.append([
		[F({"hip": V(-5, -16), "top": V(-1, -34),
			"toef": V(-16, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(-18, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(5, -25), "hb": V(3, -27), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"fn": V(0, -28), "ff": V(-2, -27), "kn": V(0, -1), "lays": {"leg_near": "L", "leg_far": "B"}})],
		[F({"hip": V(-2, -17), "top": V(13, -27), "hrot": 30.0,
			"toef": V(-13, -4), "shoef": "kneel", "kf": V(1, 0.3), "toeb": V(-15, -4), "shoeb": "kneel", "kb": V(1, 0.3),
			"hf": V(3, -11), "hb": V(0, -12), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"fn": V(-10, -9), "kn": V(-0.4, -1), "lays": {"leg_near": "T"}})],
	])
	# 2 MONTOU (C -> D)
	out.append([
		[F({"hip": V(8, -21), "top": V(19, -36), "hrot": 15.0,
			"toef": V(16, -14), "shoef": "kneel", "angf": -30.0, "kf": V(1, -0.4), "toeb": V(-6, -4), "shoeb": "kneel", "kb": V(1, 0.3),
			"hf": V(29, -15), "hb": V(26, -14), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back()],
		[F({"hip": V(14, -18), "top": V(17, -37),
			"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(6, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(28, -17), "hb": V(25, -16), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back()],
	])
	# 3 FINALIZOU (D -> E)
	out.append([
		[F({"hip": V(17, -15), "top": V(16, -34),
			"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(8, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(23, -27), "hb": V(21, -26), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"hn": V(24, -24), "en": V(1, 0), "lays": {"arm_near": "L"}})],
		[F({"hip": V(22, -11), "top": V(15, -29), "hrot": -12.0,
			"toef": V(42, -22), "shoef": "flat", "angf": 40.0, "kf": V(0.3, -1), "toeb": V(36, -12), "shoeb": "flat", "angb": 30.0, "kb": V(0.3, -1),
			"hf": V(24, -28), "hb": V(22, -27), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"hn": V(25, -25), "en": V(1, 0), "lays": {"arm_near": "L"}})],
	])
	# 4 PUXOU PARA A GUARDA (E -> A). Arco do boneco: quadril (11,-6) -> (9,-9) -> (5,-17) -> (1,-14); tronco 90° -> 55° -> 8° -> -16°.
	# O lutador solta o braço, rola de costas para a esquerda e recebe o boneco entre as pernas.
	out.append([
		[F({"hip": V(14, -6), "top": V(-3, -12), "hrot": -65.0,
			"toef": V(25, -19), "shoef": "flat", "angf": 30.0, "kf": V(0, -1), "toeb": V(26, -22), "shoeb": "flat", "angb": 30.0, "kb": V(0, -1),
			"hf": V(17, -21), "hb": V(14, -20), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(9, -9), "ang": 55.0, "fn": V(-2, -4), "kn": V(0, -1), "hn": V(17, -20), "en": V(0, 1),
				"lay": "M", "lays": {"leg_near": "B", "leg_far": "B", "arm_near": "T"}}],
		[F({"hip": V(-6, -5), "top": V(-24, -8), "head": V(-31, -10), "hrot": -75.0,
			"toef": V(12, -22), "shoef": "flat", "angf": 20.0, "kf": V(0, -1), "toeb": V(13, -25), "shoeb": "flat", "angb": 20.0, "kb": V(0, -1),
			"hf": V(-5, -28), "hb": V(-8, -26), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(5, -17), "ang": 8.0, "fn": V(16, -8), "kn": V(-1, 0.4), "hn": V(-5, -27), "en": V(-1, -0.3),
				"lay": "M", "lays": {"arm_near": "T", "arm_far": "T"}}],
	])
	return out

## Entrada (1º clique): agacha e pega a gola do boneco sentado, senta puxando, guarda.
func entrada() -> Array:
	var pos := posicoes()
	return [
		[F({"hip": V(-14, -21), "top": V(-6, -38), "hrot": 10.0,
			"toef": V(-5, -1), "shoef": "flat", "kf": V(1, -0.2), "toeb": V(-17, -1), "shoeb": "ball", "kb": V(1, -0.2),
			"hf": V(6, -27), "hb": V(4, -26), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(14, -6), "ang": -10.0, "fn": V(-2, -2), "kn": V(0, -1), "hn": V(5, -11), "en": V(0, 1), "lay": "M"}],
		[F({"hip": V(-12, -6), "top": V(-22, -21), "hrot": -25.0,
			"toef": V(6, -14), "shoef": "flat", "angf": 30.0, "kf": V(0, -1), "toeb": V(7, -17), "shoeb": "flat", "angb": 30.0, "kb": V(0, -1),
			"hf": V(4, -28), "hb": V(1, -27), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(8, -10), "ang": -35.0, "fn": V(19, -6), "kn": V(-1, 0.3), "hn": V(-3, -23), "en": V(-1, -0.3),
				"lay": "M", "lays": {"arm_near": "T", "arm_far": "T"}}],
		pos[0],
	]

## Respiração: ombros/peito 1 px no sentido do tronco (as luvas ficam onde estão).
func respira(fp: Dictionary) -> Dictionary:
	var p := fp.duplicate()
	var hip: Vector2 = p.hip
	var top: Vector2 = p.top
	var dn := (top - hip).normalized()
	p["top"] = top + dn
	if p.has("head"):
		p["head"] = (p.head as Vector2) + dn
	return p

func ground_frames() -> Array:
	var pos := posicoes()
	var mid := intermediarios()
	var out := []
	for k in 5:
		out.append(mid[k][0])
		out.append(mid[k][1])
		out.append(pos[(k + 1) % 5])
	return out

func hold_frames() -> Array:
	var out := []
	for q in posicoes():
		out.append(q)
		out.append([respira(q[0]), q[1]])
	return out

const SHEETS := ["fighter_jj_ground", "fighter_jj_entry", "fighter_jj_hold"]

func frames_of(sheet: String) -> Array:
	match sheet:
		"fighter_jj_ground":
			return ground_frames()
		"fighter_jj_entry":
			return entrada()
	return hold_frames()

func strip(frames: Array) -> Image:
	var s: Image = L.blank(FW * frames.size(), FH)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, FW, FH), Vector2i(i * FW, 0))
	return s

# ================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var base: String = get_script().resource_path.get_base_dir()
	ROOT = base.get_base_dir().get_base_dir() + "/"
	var out: String = args[0].trim_suffix("/") + "/"
	var previa := args.has("--previa")
	for d in ["characters", "equipment", "disciple"]:
		DirAccess.make_dir_recursive_absolute(out + d)
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	var report: Array = []
	# ---- boneco (4 materiais x 3 folhas)
	var dummy_strips := {}
	for mk in MATS:
		dmat = MATS[mk]
		for sh in SHEETS:
			var ims := []
			for fd in frames_of(sh):
				ims.append(render_boneco(P, fd[1]))
			var nome: String = MAT_FILE[mk] + sh.replace("fighter", "") + ("_center" if mk.ends_with("_center") else "")
			var st := strip(ims)
			st.save_png(out + "equipment/" + nome + ".png")
			dummy_strips[nome] = st
	# ---- lutador, cores fixas do discípulo padrão (5 luvas x 3 folhas)
	var fighter_strips := {}
	for suf in GLOVES:
		var b := make_build(P, suf)
		for sh in SHEETS:
			var ims := []
			var i := 0
			for fd in frames_of(sh):
				ims.append(render_lutador(P, b, fd[0], fd[1], "%s%s[%d]" % [sh, suf, i]))
				i += 1
			var st := strip(ims)
			st.save_png(out + "characters/" + sh + suf + "_disc.png")
			fighter_strips[sh + suf] = st
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			report.append(l)
	# ---- discípulo em camadas (cores-chave): outra instância da lib, para não misturar as cores
	var L2 = load(base + "/pixel_lib.gd").new()
	var K = load(base + "/personagem_lib.gd").new(L2)
	K.use_keys()
	K.capture = true
	var meta := {}
	var store := {}
	for suf in GLOVES:
		var b := make_build(K, suf)
		for sh in SHEETS:
			var i := 0
			for fd in frames_of(sh):
				render_lutador(K, b, fd[0], fd[1], "%s%s[%d]" % [sh, suf, i])
				i += 1
			meta[sh + suf] = K.save_layer_sheet(K.capture_take(), out + "disciple/", sh, suf, store, report)
	meta["_variants_stats"] = K.variants_stats
	var fm := FileAccess.open(out + "jj_meta.json", FileAccess.WRITE)
	fm.store_string(JSON.stringify(meta, "\t"))
	fm.close()
	var fr := FileAccess.open(out + "relatorio_jj.txt", FileAccess.WRITE)
	for l in report:
		fr.store_line(l)
	fr.close()
	for l in report:
		print(l)
	print("stats camadas: ", K.variants_stats)
	if previa:
		_previa(out, dummy_strips, fighter_strips)
	print("ok: boneco %d folhas, lutador %d folhas + camadas" % [dummy_strips.size(), fighter_strips.size()])
	quit()

## Folhas de contato para conferir: boneco + lutador montados, 4x (chão) e 1x.
func _previa(out: String, dummies: Dictionary, fighters: Dictionary) -> void:
	for pair in [["grappling_dummy_l1_jj_ground", "fighter_jj_ground"], ["grappling_dummy_l1_jj_entry", "fighter_jj_entry"],
			["grappling_dummy_l1_jj_hold", "fighter_jj_hold"], ["grappling_dummy_l0_jj_ground", "fighter_jj_ground_glove_l2"],
			["grappling_dummy_l1_jj_ground_center", "fighter_jj_ground_glove_l4"], ["grappling_dummy_l0_jj_ground_center", "fighter_jj_ground_glove_l3"]]:
		var d: Image = dummies[pair[0]]
		var f: Image = fighters[pair[1]]
		var c: Image = L.blank(d.get_width(), d.get_height())
		L.R(c, 0, 0, c.get_width(), c.get_height(), "g0")
		c.blend_rect(d, Rect2i(Vector2i.ZERO, d.get_size()), Vector2i.ZERO)
		c.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i.ZERO)
		c.save_png(out + "previa_%s_1x.png" % pair[1])
		var n := c.get_width() / FW
		var cols := 3
		var big: Image = L.blank(FW * cols * 4, FH * int(ceil(n / float(cols))) * 4)
		for i in n:
			var fr2 := c.get_region(Rect2i(i * FW, 0, FW, FH))
			fr2.resize(FW * 4, FH * 4, Image.INTERPOLATE_NEAREST)
			big.blit_rect(fr2, Rect2i(0, 0, FW * 4, FH * 4), Vector2i((i % cols) * FW * 4, (i / cols) * FH * 4))
		big.save_png(out + "previa_%s_4x.png" % pair[1])
