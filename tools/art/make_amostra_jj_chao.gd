extends SceneTree
## Polimento 1 (P1a), item 3: AMOSTRA do jogo de chão do Jiu-jitsu no aparelho próprio (boneco de grappling).
## Artista de Personagens. Só a amostra para o dono aprovar: NÃO grava sprites do jogo nem mexe no manifest.
##
## Hoje (antes): com o boneco em foco, o lutador em pé usa o fighter_punch (jab) no boneco sentado (ui/sala.gd, BONECO).
## Proposta (depois): um ciclo de 5 posições, cada clique faz UMA passagem (3 quadros, o 3º é o contato):
##   A GUARDA (por baixo) -> RASPOU -> B POR CIMA (na guarda dele) -> PASSOU -> C CEM QUILOS -> MONTOU -> D MONTADA
##   -> FINALIZOU -> E CHAVE DE BRAÇO -> PUXOU PARA A GUARDA -> A ...
## Lutador e boneco no MESMO quadro (um corpo passa por dentro do outro: perna da frente na frente do boneco, perna de trás
## atrás), desenhados pela personagem_lib (mesmo rig, mesmo contorno só na silhueta, mesma luz, mesmas luvas), na vista de
## perfil (a mesma do jogo de chão da luta), com as medidas do corpo da SALA (glu/glf/glt/gls), não as da luta.
##
## Rodar headless a partir de uma pasta temporária com um project.godot vazio (nunca no projeto):
##   godot --headless --path <pasta_tmp> --script E:/Fightclicker/.claude/worktrees/polimento-1/tools/art/make_amostra_jj_chao.gd -- <saida.png> [<pasta_debug>]
## Lê (só leitura): assets/sprites/manifest.json e os PNG do jogo (fundo da academia, saco, esteira, corda, lutador, boneco).

var ROOT := ""
const FW := 112
const FH := 60
const PIV := Vector2(56, 54)
## Ponto do pivô do quadro novo na sala (meio da frente do tatame, no chão). O boneco hoje fica em (338,279) e o
## lutador em (303,272): o par fica no meio dos dois, no mesmo chão do tatame de hoje.
const POS_SALA := Vector2(322, 281)

var L
var P
var M: Dictionary

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ corpo do lutador na escala da SALA
const GLOVES := {
	"": {"style": "old", "ramp": ["r0", "r1", "r2"]},
	"_glove_l1": {"style": "lona", "ramp": ["br3", "cream", "white"]},
	"_glove_l2": {"style": "couro", "ramp": ["r0", "br1", "br2"]},
	"_glove_l3": {"style": "marca", "ramp": ["d1", "d2", "g0"]},
	"_glove_l4": {"style": "campeao", "ramp": ["b1", "b2", "b3"]},
}

func make_build(suffix: String) -> Dictionary:
	var g: Dictionary = GLOVES[suffix]
	var o: Dictionary = P.identidade("disc")
	var sl := []
	for e in P.SL_SIDE:
		sl.append([e[0], e[1] * 0.84, e[2] * 0.84])
	# medidas da garagem/sala (o lutador da sala tem ~67 px; o da luta, ~78)
	o.merge({"glove": g.style, "glove_ramp": g.ramp, "lu": 10.0, "lf": 10.5, "lt": 14.2, "ls": 13.2,
		"arm_r": [2.6, 2.0, 2.4, 1.9], "leg_r": [3.6, 2.7, 2.5, 1.5], "sl_side": sl}, true)
	return P.build(o)

# ================================================================ BONECO (rig próprio, mesmo motor de partes)
## Boneco de grappling: cabeça lisa, tronco, braços curtos sem mão, pernas sem pé. Comprimentos fixos (IK).
const D_TH := 12.5
const D_SH := 12.0
const D_UA := 9.0
const D_FA := 8.5
const D_TORSO := 18.0
const MATS := {
	"l1": {"ramp": ["b1", "b2", "b3"], "far": ["b0", "b1", "b2"], "band": ["ink", "d1", "d2"], "mat": ["d1", "b0", "b1", "b2"]},
	"l1c": {"ramp": ["b2", "b3", "white"], "far": ["b1", "b2", "b3"], "band": ["ink", "d1", "d2"], "mat": ["d1", "b0", "b1", "b2"]},
	"l0": {"ramp": ["g2", "g3", "cream"], "far": ["g1", "g2", "g3"], "band": ["st1", "st2", "st3"], "mat": ["d1", "b0", "b1", "b2"]},
}
var dmat: Dictionary = MATS["l1"]

## Camadas do boneco em relação ao lutador: B = atrás de tudo, M = atrás do tronco (na frente da perna/braço de trás),
## T = na frente do tronco e da cabeça (atrás da perna da frente), L = na frente da perna da frente (atrás do braço da
## frente), F = na frente de tudo.
const LAYER_BASE := {"B": 1, "M": 23, "T": 41, "L": 54, "F": 80}
const PART_OFF := {"arm_far": 0, "leg_far": 0, "torso": 1, "head": 2, "leg_near": 3, "arm_near": 3}
const ORDER := ["arm_far", "leg_far", "torso", "head", "leg_near", "arm_near"]

## d = {hip, top, head?, fn (pé/ponta da perna da frente), ff, hn (ponta do braço da frente), hf, kn/kf/en/ef (lado
## para onde dobra), lay (camada padrão), lays {parte: camada}}
func dummy_geom(lib, O: Vector2, d: Dictionary) -> Dictionary:
	var hip: Vector2 = O + d.hip
	var top: Vector2 = O + d.top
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
	var kn: Vector2 = lib.ik(hpn, fn, D_TH, D_SH, d.get("kn", fr), "boneco perna")
	var kf: Vector2 = lib.ik(hpf, ff, D_TH, D_SH, d.get("kf", d.get("kn", fr)), "boneco perna de trás")
	var en: Vector2 = lib.ik(shn, hn, D_UA, D_FA, d.get("en", -dn), "boneco braço")
	var ef: Vector2 = lib.ik(shf, hf, D_UA, D_FA, d.get("ef", d.get("en", -dn)), "boneco braço de trás")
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
			# faixa preta na cintura (n1) / fita prata (n0)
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

func _dids(d: Dictionary) -> Dictionary:
	var out := {}
	var lays: Dictionary = d.get("lays", {})
	for part in ORDER:
		var lay: String = lays.get(part, d.get("lay", "M"))
		out[part] = [lay, int(LAYER_BASE[lay]) + int(PART_OFF[part])]
	return out

## Desenha as partes do boneco que moram na camada `lay`. Na camada B (atrás de tudo) desenha e depois devolve os
## pixels que o lutador já ocupava.
func dummy_layer(lib, O: Vector2, d: Dictionary, lay: String) -> void:
	if d.is_empty():
		return
	var g := dummy_geom(lib, O, d)
	var idm := _dids(d)
	var any := false
	for part in ORDER:
		if idm[part][0] == lay:
			any = true
	if not any:
		return
	var saved_img: Image = null
	var saved_ids := PackedInt32Array()
	if lay == "B":
		saved_img = (lib.img as Image).duplicate()
		saved_ids = (lib.ids as PackedInt32Array).duplicate()
	for part in ORDER:
		if idm[part][0] == lay:
			_dpart(lib, g, part, idm[part][1])
	if lay == "B":
		var ids2: PackedInt32Array = lib.ids
		for i in ids2.size():
			if saved_ids[i] != 0:
				ids2[i] = saved_ids[i]
				lib.img.set_pixel(i % lib.cw, i / lib.cw, saved_img.get_pixel(i % lib.cw, i / lib.cw))
		lib.ids = ids2
	# juntas do boneco (sem risco de sombra no pescoço, ombro e quadril)
	var t: int = idm.torso[1]
	lib.joint(t, idm.head[1], g.top, 4.5)
	lib.joint(t, idm.leg_near[1], g.hpn, 5.0)
	lib.joint(t, idm.leg_far[1], g.hpf, 5.0)
	lib.joint(t, idm.arm_near[1], g.shn, 3.5)
	lib.joint(t, idm.arm_far[1], g.shf, 3.5)

## Gancha o boneco nas camadas do lutador. A camada B e a F vão no gancho "end" (B primeiro).
func with_dummy(fp: Dictionary, d: Dictionary) -> Dictionary:
	var p := fp.duplicate()
	p["before_torso"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "M")
	p["after_torso"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "T")
	p["after_near_leg"] = func(lib, O, _ctx): dummy_layer(lib, O, d, "L")
	p["end"] = func(lib, O, _ctx):
		dummy_layer(lib, O, d, "B")
		dummy_layer(lib, O, d, "F")
	return p

# ================================================================ POSES (relativas ao pivô; y para cima é negativo)
## Lutador (perfil, de frente para a direita): hip, top, head, hrot, face, hf/hb (luvas), toef/toeb + shoef/shoeb,
## kf/kb e pf/pb (para onde dobram joelho e cotovelo). Perna "f" = da frente (mais perto de quem olha).
func F(o: Dictionary) -> Dictionary:
	return o

## Boneco deitado de costas, cabeça à direita (depois da raspagem).
func D_back(o := {}) -> Dictionary:
	var d := {"hip": V(11, -6.5), "top": V(29, -7), "fn": V(-11, -2.5), "kn": V(0.2, -1),
		"hn": V(25, -2), "en": V(-1, 0.2), "lay": "M"}
	for k in o:
		d[k] = o[k]
	return d

## O ciclo: [nome da passagem, [quadros]]. Cada quadro = [pose do lutador, pose do boneco]. O ÚLTIMO quadro de cada
## passagem é a posição alcançada (contato: impacto e número saem aqui).
func ciclo() -> Array:
	var out := []
	# ---------------------------------------------------------------- A: GUARDA FECHADA (lutador por baixo)
	# Deitado de costas, pernas cruzadas nas costas do boneco (perna da frente na frente dele, a de trás atrás), as luvas
	# seguram os punhos dele. O boneco ajoelhado entre as pernas, apoiado no peito do lutador.
	var A_f := F({"hip": V(-11, -5), "top": V(-29, -7), "head": V(-36, -9), "hrot": -75.0,
		"toef": V(15, -12), "shoef": "flat", "angf": 20.0, "kf": V(0, -1),
		"toeb": V(16, -15), "shoeb": "flat", "angb": 20.0, "kb": V(0, -1),
		"hf": V(-13, -17), "hb": V(-16, -15), "pf": V(0, 1), "pb": V(0, 1)})
	var A_d := {"hip": V(1, -14), "top": V(-4, -31), "fn": V(10, -3), "kn": V(-1, 0.3),
		"hn": V(-12, -17), "en": V(-1, -0.3), "lay": "M", "lays": {"arm_near": "T", "arm_far": "T", "leg_near": "T", "leg_far": "T"}}
	# ---------------------------------------------------------------- B: POR CIMA, NA GUARDA DELE (depois da raspagem)
	# Ajoelhado de frente para o boneco caído; as pernas do boneco abraçam a cintura dele (troca de papel com a guarda).
	var B_f := F({"hip": V(-4, -15), "top": V(-1, -34),
		"toef": V(-15, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(-17, -4), "shoeb": "kneel", "kb": V(1, 0),
		"hf": V(8, -15), "hb": V(6, -17), "pf": V(0, 1), "pb": V(0, 1)})
	var B_d := D_back({"fn": V(-11, -18), "ff": V(-12, -20), "kn": V(0, -1),
		"lays": {"leg_near": "F", "leg_far": "B"}})
	# ---------------------------------------------------------------- C: CEM QUILOS (passou a guarda)
	var C_f := F({"hip": V(5, -16), "top": V(21, -21), "head": V(27, -25), "hrot": 40.0,
		"toef": V(-7, -4), "shoef": "kneel", "kf": V(1, 0.6), "toeb": V(-9, -4), "shoeb": "kneel", "kb": V(1, 0.6),
		"hf": V(37, -14), "hb": V(33, -11), "pf": V(0, 1), "pb": V(0, 1)})
	var C_d := D_back({"lays": {"head": "F"}})
	# ---------------------------------------------------------------- D: MONTADA
	var D_f := F({"hip": V(16, -15), "top": V(17, -34),
		"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(8, -4), "shoeb": "kneel", "kb": V(1, 0),
		"hf": V(27, -16), "hb": V(25, -17), "pf": V(0, 1), "pb": V(0, 1)})
	var D_d := D_back()
	# ---------------------------------------------------------------- E: CHAVE DE BRAÇO
	# Deitado de costas sobre o ombro do boneco, pernas por cima do peito e do pescoço dele; o braço do boneco esticado
	# entre as pernas, preso no peito pelas duas luvas.
	var E_f := F({"hip": V(28, -9), "top": V(17, -25), "hrot": -20.0,
		"toef": V(54, -1), "shoef": "flat", "angf": 20.0, "kf": V(0.2, -1),
		"toeb": V(51, -4), "shoeb": "flat", "angb": 20.0, "kb": V(0.2, -1),
		"hf": V(25, -28), "hb": V(23, -27), "pf": V(-0.3, 1), "pb": V(-0.3, 1)})
	var E_d := D_back({"hn": V(25, -24), "hf": V(26, -2), "en": V(1, 0),
		"lays": {"arm_near": "T", "arm_far": "B", "leg_near": "B", "leg_far": "B", "torso": "B", "head": "B"}})

	# passagens (2 intermediários + a posição)
	out.append(["RASPOU", [
		# os pés entram no quadril do boneco e levantam (gancho)
		[F({"hip": V(-11, -6), "top": V(-29, -8), "head": V(-36, -10), "hrot": -75.0,
			"toef": V(6, -24), "shoef": "flat", "angf": -30.0, "kf": V(0, -1), "toeb": V(7, -27), "shoeb": "flat", "angb": -30.0, "kb": V(0, -1),
			"hf": V(-13, -24), "hb": V(-16, -22), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(2, -22), "top": V(-4, -39), "fn": V(12, -12), "kn": V(-1, 0.3), "hn": V(-11, -25), "en": V(-1, -0.3),
				"lay": "M", "lays": {"arm_near": "T", "arm_far": "T"}}],
		# senta e empurra: o boneco tomba para trás
		[F({"hip": V(-11, -6), "top": V(-21, -22), "hrot": -15.0,
			"toef": V(14, -14), "shoef": "flat", "angf": 0.0, "kf": V(0, -1), "toeb": V(15, -17), "shoeb": "flat", "angb": 0.0, "kb": V(0, -1),
			"hf": V(2, -24), "hb": V(-1, -23), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(12, -12), "top": V(22, -27), "fn": V(0, -26), "kn": V(0, -1), "hn": V(12, -32), "en": V(0, -1), "lay": "M"}],
		[B_f, B_d]]])
	out.append(["PASSOU", [
		# abre a guarda: as pernas do boneco sobem, as luvas seguram os joelhos
		[F({"hip": V(-5, -16), "top": V(-1, -34),
			"toef": V(-16, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(-18, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(5, -25), "hb": V(3, -27), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"fn": V(0, -28), "ff": V(-2, -27), "kn": V(0, -1), "lays": {"leg_near": "L", "leg_far": "B"}})],
		# empurra os joelhos para o lado e vai por cima
		[F({"hip": V(-2, -17), "top": V(13, -27), "hrot": 30.0,
			"toef": V(-13, -4), "shoef": "kneel", "kf": V(1, 0.3), "toeb": V(-15, -4), "shoeb": "kneel", "kb": V(1, 0.3),
			"hf": V(3, -11), "hb": V(0, -12), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"fn": V(-10, -9), "kn": V(-0.4, -1), "lays": {"leg_near": "T"}})],
		[C_f, C_d]]])
	out.append(["MONTOU", [
		# o joelho da frente passa por cima da barriga
		[F({"hip": V(8, -21), "top": V(19, -36), "hrot": 15.0,
			"toef": V(16, -14), "shoef": "kneel", "angf": -30.0, "kf": V(1, -0.4), "toeb": V(-6, -4), "shoeb": "kneel", "kb": V(1, 0.3),
			"hf": V(29, -15), "hb": V(26, -14), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back()],
		[F({"hip": V(14, -18), "top": V(17, -37),
			"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(6, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(28, -17), "hb": V(25, -16), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back()],
		[D_f, D_d]]])
	out.append(["FINALIZOU", [
		# pega o braço do boneco e puxa para cima, junto ao peito
		[F({"hip": V(17, -15), "top": V(15, -34),
			"toef": V(10, -4), "shoef": "kneel", "kf": V(1, 0), "toeb": V(8, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(22, -26), "hb": V(20, -25), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"hn": V(22, -23), "en": V(1, 0), "lays": {"arm_near": "T"}})],
		# passa a perna por cima da cabeça e cai para trás segurando o braço
		[F({"hip": V(20, -11), "top": V(13, -29), "hrot": -15.0,
			"toef": V(40, -22), "shoef": "flat", "angf": 40.0, "kf": V(0.3, -1), "toeb": V(8, -4), "shoeb": "kneel", "kb": V(1, 0),
			"hf": V(22, -24), "hb": V(20, -23), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back({"hn": V(23, -21), "en": V(1, 0), "lays": {"arm_near": "T"}})],
		[E_f, E_d]]])
	out.append(["PUXOU PARA A GUARDA", [
		# solta o braço, senta e segura o boneco pela gola
		[F({"hip": V(18, -7), "top": V(8, -23), "hrot": -25.0,
			"toef": V(34, -4), "shoef": "flat", "kf": V(0, -1), "toeb": V(31, -4), "shoeb": "flat", "kb": V(0, -1),
			"hf": V(25, -16), "hb": V(22, -15), "pf": V(0, 1), "pb": V(0, 1)}),
			D_back()],
		# rola para trás e puxa: o boneco vem por cima
		[F({"hip": V(-8, -5), "top": V(-26, -8), "head": V(-33, -10), "hrot": -75.0,
			"toef": V(13, -19), "shoef": "flat", "angf": 20.0, "kf": V(0, -1), "toeb": V(14, -22), "shoeb": "flat", "angb": 20.0, "kb": V(0, -1),
			"hf": V(-9, -25), "hb": V(-12, -23), "pf": V(0, 1), "pb": V(0, 1)}),
			{"hip": V(8, -20), "top": V(-3, -34), "fn": V(22, -10), "kn": V(-1, 0.4), "hn": V(-8, -26), "en": V(-1, -0.3),
				"lay": "M", "lays": {"arm_near": "T", "arm_far": "T"}}],
		[A_f, A_d]]])
	return out

const POS_NOMES := ["GUARDA", "POR CIMA", "CEM QUILOS", "MONTADA", "CHAVE DE BRACO"]

# ================================================================ render
func render(b: Dictionary, fp: Dictionary, d: Dictionary, tag: String) -> Image:
	var im: Image = P.fight_frame(b, with_dummy(fp, d), tag, Vector2i(FW, FH), PIV)
	return separa_corpos(im)

func _eh_boneco(id: int) -> bool:
	for lay in LAYER_BASE:
		var b0: int = LAYER_BASE[lay]
		if id >= b0 and id <= b0 + 3:
			return true
	return false

## Contorno ENTRE os dois corpos: o lutador e o boneco são objetos diferentes, então onde um passa na frente do outro o
## de trás ganha 1 px de contorno (dentro do mesmo corpo continua só a sombra de contato, regra 5b.1 do padrão).
func separa_corpos(im: Image) -> Image:
	var out: Image = im.duplicate()
	var ids: PackedInt32Array = P.ids
	var w: int = P.cw
	var h: int = P.ch
	var ink: Color = L.col("ink")
	for y in h:
		for x in w:
			var a: int = ids[y * w + x]
			if a == 0:
				continue
			var ba := _eh_boneco(a)
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var qx: int = x + dd.x
				var qy: int = y + dd.y
				if qx < 0 or qy < 0 or qx >= w or qy >= h:
					continue
				var bb: int = ids[qy * w + qx]
				if bb == 0 or bb <= a or _eh_boneco(bb) == ba:
					continue
				out.set_pixel(x, y, ink)
				break
	return out

## Tatame comprido do chão (fica embaixo dos dois; cores do nível do boneco).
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
	# contorno
	for x in range(1, w - 1):
		L.P(im, x, 0, "ink")
		L.P(im, x, 8, "ink")
	for y in range(1, 8):
		L.P(im, 0, y, "ink")
		L.P(im, w - 1, y, "ink")
	return im

func on_mat(fr: Image, bg := "") -> Image:
	var out: Image = L.blank(FW, FH + 4)
	if bg != "":
		L.R(out, 0, 0, FW, FH + 4, bg)
	var mt := mat(104)
	out.blend_rect(mt, Rect2i(0, 0, mt.get_width(), mt.get_height()), Vector2i(int(PIV.x) - 52, int(PIV.y) - 4))
	out.blend_rect(fr, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
	return out

## Material do boneco usado na amostra principal (as cores do boneco de couro do jogo, nível visual 1).
const MAIN_MAT := "l1"
## Ponto de contato de cada passagem (relativo ao pivô do quadro): onde sai o impacto e o número no 3º quadro.
const HIT := {"RASPOU": Vector2(14, -12), "PASSOU": Vector2(22, -15), "MONTOU": Vector2(16, -14),
	"FINALIZOU": Vector2(24, -24), "PUXOU PARA A GUARDA": Vector2(-6, -24)}

# ================================================================ utilidades da prancha
func load_png(rel: String) -> Image:
	var path := ROOT + "assets/sprites/" + rel
	if not FileAccess.file_exists(path):
		return null
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	return im

func spr_entry(id: String) -> Dictionary:
	return M.sprites.get(id, {})

## Quadro i de um sprite do jogo (pelo manifest).
func game_frame(id: String, i := 0) -> Image:
	var e := spr_entry(id)
	if e.is_empty():
		return null
	var im := load_png(str(e.file).replace("res://assets/sprites/", ""))
	if im == null:
		return null
	var fw := int(e.frame_size[0])
	return im.get_region(Rect2i(i * fw, 0, fw, int(e.frame_size[1])))

func put_at(dst: Image, src: Image, pos: Vector2, pivot: Vector2) -> void:
	if src == null:
		return
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(int(pos.x - pivot.x), int(pos.y - pivot.y)))

func put_spr(dst: Image, id: String, pos_key: String, i := 0, pos_override = null) -> void:
	var e := spr_entry(id)
	if e.is_empty():
		return
	var pos: Vector2
	if pos_override != null:
		pos = pos_override
	else:
		var pp: Array = e.positions[pos_key]
		pos = Vector2(float(pp[0]), float(pp[1]))
	put_at(dst, game_frame(id, i), pos, Vector2(float(e.pivot[0]), float(e.pivot[1])))

func gym(id: String) -> String:
	return id + "_gym" if M.sprites.has(id + "_gym") else id

## A sala (academia) com o foco no boneco: os outros aparelhos no lugar de descanso, como no manifest (layout.foco_boneco).
func sala(depois: bool, novo: Image = null, punch_f := 2, dummy_f := 0) -> Image:
	var im := load_png("gym/gym_bg.png")
	put_spr(im, gym("bag_l1_side"), "lado_esquerdo")
	put_spr(im, "rope_l1_idle", "prego")
	put_spr(im, gym("treadmill_l1_side"), "lado_direito")
	if not depois:
		put_spr(im, "grappling_dummy_l1_hit", "centro", dummy_f)
		put_spr(im, "floor_shadow", "", 0, Vector2(303, 271))
		put_spr(im, "fighter_punch_disc", "foco_saco", punch_f)
	else:
		var mt := mat(104)
		im.blend_rect(mt, Rect2i(Vector2i.ZERO, mt.get_size()), Vector2i(int(POS_SALA.x) - 52, int(POS_SALA.y) - 4))
		put_at(im, novo, POS_SALA, PIV)
	return im

func scaled(im: Image, k: int) -> Image:
	return P.scaled(im, k)

func bbox(im: Image, pad := 3) -> Rect2i:
	var r := im.get_used_rect()
	r = r.grow(pad).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	return r

## Quadro no tatame, recortado em volta do corpo (o tatame é cortado nas bordas).
func tile(fr: Image, bg: String) -> Image:
	var r := bbox(fr, 4)
	var full := on_mat(fr, bg)
	r.size.y = full.get_height() - r.position.y
	return full.get_region(r)

func label(img: Image, s: String, x: int, y: int, c := "cream", sc := 1) -> void:
	L.text(img, s, x, y, c, sc, "ink")

func frame_box(img: Image, x: int, y: int, w: int, h: int, c := "g1") -> void:
	for i in range(x - 1, x + w + 1):
		L.P(img, i, y - 1, c)
		L.P(img, i, y + h, c)
	for j in range(y - 1, y + h + 1):
		L.P(img, x - 1, j, c)
		L.P(img, x + w, j, c)

func paste(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

# ================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var base: String = get_script().resource_path.get_base_dir()
	ROOT = base.get_base_dir().get_base_dir() + "/"
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	var out_png: String = args[0]
	var dbg: String = args[1] if args.size() > 1 else ""
	dmat = MATS[MAIN_MAT]
	var b := make_build("")
	var cyc := ciclo()
	var frames := []
	var names := []
	for trans in cyc:
		var fl: Array = trans[1]
		for i in fl.size():
			var fd: Array = fl[i]
			frames.append(render(b, fd[0], fd[1], "%s[%d]" % [trans[0], i]))
		names.append(trans[0])
	for l in P.log_lines:
		if (l as String).begins_with("AVISO") and not (l as String).contains("boneco"):
			print(l)
	# posições (último quadro de cada passagem): A = puxou (14), B = raspou (2), C = passou (5), D = montou (8), E = finalizou (11)
	var pos_idx := [14, 2, 5, 8, 11]
	var pos_nome := ["GUARDA FECHADA", "POR CIMA, NA GUARDA DELE", "CEM QUILOS", "MONTADA", "CHAVE DE BRAÇO"]
	var pos_click := ["(começo do ciclo)", "1o clique: RASPOU", "2o clique: PASSOU A GUARDA", "3o clique: MONTOU", "4o clique: FINALIZOU"]

	var W := 1440
	var H := 1900
	var out: Image = L.blank(W, H)
	L.R(out, 0, 0, W, H, "d1")
	L.text(out, "JIU-JITSU NO CHÃO - AMOSTRA PARA APROVAR (Polimento 1, P1a)", 14, 10, "y1", 2, "ink")
	label(out, "Hoje o lutador dá um jab em pé no boneco sentado. Proposta: cada clique faz UMA passagem do jogo de chão (3 quadros; o 3o é o contato: impacto e número).", 14, 36, "g3")
	label(out, "Ciclo de 5 cliques: GUARDA > raspou > POR CIMA > passou > CEM QUILOS > montou > MONTADA > finalizou > CHAVE DE BRAÇO > puxou para a guarda > GUARDA ...", 14, 48, "g3")
	label(out, "Lutador e boneco no mesmo quadro (uma perna na frente do boneco, a outra atrás), mesmo rig e luvas do jogo, vista de perfil (a do chão na luta), medidas da sala.", 14, 60, "g3")

	# ---------------------------------------------------------------- 1. antes x depois (3x)
	var y := 80
	label(out, "1. ANTES x DEPOIS, NO LUGAR DO APARELHO (3x)", 14, y, "y1", 2)
	y += 24
	var crop := Rect2i(246, 196, 150, 100)
	var s_antes := sala(false, null, 2, 0).get_region(crop)
	var s_mont := sala(true, frames[8]).get_region(crop)
	var s_chave := sala(true, frames[11]).get_region(crop)
	var x := 14
	for pair in [[s_antes, "ANTES: fighter_punch_disc (jab) no boneco sentado", "r3"], [s_mont, "DEPOIS: MONTADA (3o clique)", "gr3"],
			[s_chave, "DEPOIS: CHAVE DE BRAÇO (4o clique)", "gr3"]]:
		var sc := scaled(pair[0], 3)
		paste(out, sc, x, y)
		frame_box(out, x, y, sc.get_width(), sc.get_height(), pair[2])
		label(out, pair[1], x, y + sc.get_height() + 6, pair[2])
		x += sc.get_width() + 16
	y += 300 + 24

	# ---------------------------------------------------------------- 2. as 5 posições (3x)
	label(out, "2. AS 5 POSIÇÕES (quadros-chave, 3x)", 14, y, "y1", 2)
	y += 24
	x = 14
	var row_h := 0
	var tiles := []
	for k in 5:
		var sc := scaled(tile(frames[pos_idx[k]], "g0"), 3)
		tiles.append(sc)
		row_h = maxi(row_h, sc.get_height())
	for k in 5:
		var sc: Image = tiles[k]
		paste(out, sc, x, y + row_h - sc.get_height())
		label(out, "%s. %s" % ["ABCDE"[k], pos_nome[k]], x, y + row_h + 4, "cream")
		label(out, pos_click[k], x, y + row_h + 15, "g2")
		x += sc.get_width() + 10
	y += row_h + 36

	# ---------------------------------------------------------------- 3. sequência 1x (e 2x para ler)
	label(out, "3. O CICLO INTEIRO, 15 QUADROS (1x e 2x). * = quadro de contato (impacto e número)", 14, y, "y1", 2)
	y += 26
	for linha in [[1, [0, 1, 2, 3, 4]], [2, [0, 1, 2]], [2, [3, 4]]]:
		var sc_k: int = linha[0]
		x = 14
		var hmax := 0
		var top_y := y + 12
		for ti in linha[1]:
			label(out, "%d %s" % [ti + 1, names[ti]], x, y, "cream")
			for fi in 3:
				var t := tile(frames[ti * 3 + fi], "g0")
				var sc: Image = scaled(t, sc_k) if sc_k > 1 else t
				if x + sc.get_width() > W - 10:
					break
				paste(out, sc, x, top_y)
				if fi == 2:
					label(out, "*", x + sc.get_width() / 2 - 2, top_y + sc.get_height() + 2, "y1")
				x += sc.get_width() + (2 * sc_k)
				hmax = maxi(hmax, sc.get_height())
			x += 8 * sc_k
		y = top_y + hmax + 16
	y += 6

	# ---------------------------------------------------------------- 4. na sala (1x)
	label(out, "4. NA SALA, TAMANHO REAL (1x): o par fica no meio do lugar de hoje, no mesmo tatame", 14, y, "y1", 2)
	y += 26
	var sa := sala(false, null, 2, 0)
	var sd := sala(true, frames[8])
	paste(out, sa, 14, y)
	frame_box(out, 14, y, 640, 360, "r3")
	paste(out, sd, 14 + 640 + 20, y)
	frame_box(out, 14 + 640 + 20, y, 640, 360, "gr3")
	label(out, "ANTES (jab no boneco sentado)", 14, y + 364, "r3")
	label(out, "DEPOIS (montada)", 14 + 640 + 20, y + 364, "gr3")
	y += 360 + 24

	# ---------------------------------------------------------------- 5. variações: material do boneco e as 5 luvas (2x)
	label(out, "5. NÍVEIS DO BONECO (lona crua / couro azul / couro azul claro, opção) E AS 5 LUVAS (2x)", 14, y, "y1", 2)
	y += 26
	x = 14
	var pose_mont: Array = cyc[2][1][2]
	var pose_chave: Array = cyc[3][1][2]
	var hm := 0
	for mk in ["l0", "l1", "l1c"]:
		dmat = MATS[mk]
		for pz in [pose_mont, pose_chave]:
			var fr := render(b, pz[0], pz[1], "var")
			var sc := scaled(tile(fr, "g0"), 2)
			paste(out, sc, x, y)
			label(out, {"l0": "nível 0", "l1": "nível 1", "l1c": "nível 1 (claro)"}[mk], x, y + sc.get_height() + 3, "g2")
			x += sc.get_width() + 8
			hm = maxi(hm, sc.get_height())
		x += 10
	y += hm + 20
	dmat = MATS[MAIN_MAT]
	x = 14
	for suf in GLOVES:
		var bg := make_build(suf)
		var fr := render(bg, pose_mont[0], pose_mont[1], "luva")
		var sc := scaled(tile(fr, "g0"), 2)
		paste(out, sc, x, y)
		label(out, {"": "luva velha", "_glove_l1": "lona", "_glove_l2": "couro", "_glove_l3": "marca", "_glove_l4": "competição"}[suf], x, y + sc.get_height() + 3, "g2")
		x += sc.get_width() + 8
		hm = sc.get_height()
	y += hm + 20
	label(out, "Gerado por tools/art/make_amostra_jj_chao.gd (personagem_lib.gd). Nenhum sprite do jogo foi trocado.", 14, y, "g2")
	y += 16
	out = out.get_region(Rect2i(0, 0, W, mini(y + 4, H)))
	out.save_png(out_png)

	if dbg != "":
		var S := 4
		var sheet: Image = L.blank((FW + 2) * 5 * S, (FH + 6) * 3 * S)
		L.R(sheet, 0, 0, sheet.get_width(), sheet.get_height(), "g1")
		for i in frames.size():
			var im := on_mat(frames[i], "g2")
			var sc: Image = P.scaled(im, S)
			sheet.blend_rect(sc, Rect2i(Vector2i.ZERO, sc.get_size()), Vector2i((i / 3) * (FW + 2) * S, (i % 3) * (FH + 6) * S))
		sheet.save_png(dbg + "/dbg_ciclo.png")
		for i in frames.size():
			P.scaled(on_mat(frames[i], "g2"), 6).save_png(dbg + "/f%02d.png" % i)
		var e11: Array = cyc[3][1][2]
		render(b, e11[0], e11[1], "dbg")
		var idm: Image = L.blank(FW, FH)
		for i in P.ids.size():
			var v: int = P.ids[i]
			if v == 0:
				continue
			var c := Color(0.2, 0.2, 0.2)
			if _eh_boneco(v):
				c = Color(1, 0, 1) if v < 50 else Color(0, 1, 1)
			elif v >= 50:
				c = Color(0.9, 0.9, 0.2)
			elif v >= 30:
				c = Color(0.6, 0.6, 0.6)
			idm.set_pixel(i % FW, i / FW, c)
		P.scaled(idm, 6).save_png(dbg + "/ids11.png")
		var hits := ""
		for n in HIT:
			hits += "%s: quadro %s, sala %s\n" % [n, str(HIT[n]), str(POS_SALA + HIT[n])]
		var fh := FileAccess.open(dbg + "/hits.txt", FileAccess.WRITE)
		fh.store_string(hits)
		fh.close()
	print("ok: %d quadros -> %s" % [frames.size(), out_png])
	quit()
