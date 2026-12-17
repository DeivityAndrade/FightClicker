extends SceneTree
## Fase 11b (Artista de Personagens): POSES NOVAS DO FIM (storyboard docs/fases/fase11b-storyboard.md §2, §5, §10.1).
## Amostra aprovada: tools/art/make_amostra_fase11b.gd (as poses de lá eram provisórias; aqui saem as definitivas).
## Aprovado não mexe: o John velho v2 (cabeça, barba, corpo, luva remendada, postura = make_sprites_fase11_john_velho.gd: as
## constantes V2_HEAD_SIDE / V2_FACES_SIDE / PATCH, v2_build() e aged() são cópia fiel de lá) e o corpo do discípulo
## (identidade "disc" do personagem_lib.gd, o mesmo das folhas fight_player_* / fighter_*).
##
## Folhas (todas por código, poses-chave autorais; mãos = alvo do IK, braço com comprimento constante):
##  LUTA, John velho (112x104, pivô (56,98), virado à ESQUERDA; desenha à direita no pivô 55 e espelha):
##   opp_john_old_ground_to_sit (3) · opp_john_old_ko_sit_look (2, extra: o sentado com o olhar na mão, V2) ·
##   opp_john_old_sit_reach (2) · opp_john_old_rise_pulled (4) · opp_john_old_handclasp (4: neutro, smile, nod, estende de pé)
##  LUTA, discípulo (112x104, pivô (56,98), virado à direita), 5 luvas, "_disc" (cores fixas) + camadas em disciple/:
##   fight_player_guard_down (1) · fight_player_offer_hand (3) · fight_player_pull_up (4) · fight_player_handclasp (2)
##  SALA, discípulo: fighter_gesture_short<luva>_disc + camadas (os dois toques do 1º lutador no corpo do discípulo).
##  SALA, John velho (48x72, pivô (22,67), 3/4 virado à direita): john_old_room_idle (2) · _train (6) · _gesture_short (4) ·
##   _look (2) · _ready (2).
##  FOTO: final_photo_john (34x22 = miolo da foto 38x26, fundo transparente; John à direita, sorriso leve, luva no meio).
## Geometria da cena (arena do dojo): John nas marcas x=346; discípulo em x=304 (296 + o passo de 8 px do V2) do V2 ao V5;
## chão y=318. A luva do discípulo e a do John se tocam com os centros a 7 px (a do John 7 px à direita, mesma altura).
##
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase11b_poses.gd -- <repo> [<saida>]
## Grava em <saida> (padrão = <repo>): assets/sprites/opponents/opp_john_old/*, assets/sprites/fight/*, assets/sprites/
## characters/*, assets/sprites/disciple/*, tools/art/fase11b_poses_sprites.json (entradas prontas para o manifest; o manifest
## NÃO é alterado) e docs/arte/mockups/fase11b_poses.png. Só cores da paleta (+ cores-chave nas camadas), sem modulate.

var ROOT := "E:/Fightclicker/"
var OUT := ""
var L
var P        # lib normal: John velho e discípulo de cores fixas
var K        # lib em cores-chave (camadas do discípulo), com os rostos novos em todos os cortes
var L2
var M: Dictionary

const FW := 112
const FH := 104
const PIV := Vector2(56, 98)
const GPIV := Vector2(55, 98)       # John: desenha virado à direita no 55 e espelha (55 -> 56)
const RW := 48
const RH := 72
const RPIV := Vector2(22, 67)
const OPP := "opp_john_old"
const HEAD_ANCHOR := [-5, -79]
const JOHN_X := 346
const DISC_X := 304
const DISC_X0 := 296
const FLOOR_Y := 318
const ROOM_FEET := Vector2i(107, 248)   # pés do John na esteirinha da sala (o ponto da amostra aprovada)

const GLOVES := {
	"": {"name": "Luva velha", "style": "old", "ramp": ["r0", "r1", "r2"]},
	"_glove_l1": {"name": "Luva de lona", "style": "lona", "ramp": ["br3", "cream", "white"]},
	"_glove_l2": {"name": "Luva de couro", "style": "couro", "ramp": ["r0", "br1", "br2"]},
	"_glove_l3": {"name": "Luva de marca", "style": "marca", "ramp": ["d1", "d2", "g0"]},
	"_glove_l4": {"name": "Luva de competição", "style": "campeao", "ramp": ["b1", "b2", "b3"]},
}

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ John v2 (APROVADO, cópia fiel)
const V2_HEAD_SIDE := [
	"........hHH...",
	"....HHhHhHHH..",
	"..HHhGhhHhHH..",
	".HGhhGhhGhHHG.",
	".GGHGHHGGHHHHH",
	"GJGGHHHsSSSl..",
	"GGJGGHSbbbbl..",
	"GJGEEsSSsesl..",
	"GGJEsEsssSsl..",
	".GGEEsSssssll.",
	"GGGGsssSsssss.",
	"..GSZZsZSZZs..",
	"...SZZYZsmZs..",
	"....SZYZZZs...",
	".....SZZZs....",
]
const V2_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GGJGGHSsSbbl..", 7: "GJGEEsSbbxsl..", 12: "...SZZYZxWWx..", 13: "....SZYZZxx..."},
	"smile": {7: "GJGEEsSSsxsl..", 12: "...SZZYZsZxs..", 13: "....SZYZxxs..."},
	"pain": {6: "GGJGGHSsbbSl..", 7: "GJGEEsSbxxsl..", 12: "...SZZYZxxZs..", 13: "....SZYZZxs..."},
	"tired": {6: "GGJGGHSSsbbl..", 12: "...SZZYZsxZs..", 13: "....SZYZZxs..."},
	"down": {6: "GGJGGHSsbbbl..", 7: "GJGEEsSSsSsl..", 8: "GGJEsEsssesl.."},
	"ko": {6: "GGJGGHSSsbbl..", 7: "GJGEEsSSxxsl..", 12: "...SZZYZsxZs.."},
	"sit": {6: "GGJGGHSSsbbl..", 12: "...SZZYZsZZs.."},
	# 11b (novos, só olho/boca; cabelo e barba iguais): o sorriso leve com o olhar baixo (aceno do V5)
	"nod": {6: "GGJGGHSsbbbl..", 7: "GJGEEsSSsSsl..", 8: "GGJEsEsssesl..", 12: "...SZZYZsZxs.."},
}
const PATCH := {
	"up": [[5, 2, "t"], [6, 2, "T"], [5, 3, "t"], [6, 3, "T"], [7, 3, "t"]],
	"diag": [[6, 2, "t"], [7, 2, "T"], [6, 3, "t"], [7, 3, "T"], [8, 3, "t"]],
	"side": [[8, 3, "t"], [9, 3, "T"], [8, 4, "t"], [9, 4, "T"], [8, 5, "t"]],
	"diagdown": [[6, 4, "t"], [7, 4, "T"], [6, 5, "t"], [7, 5, "T"], [6, 6, "t"]],
	"down": [[5, 7, "t"], [6, 7, "T"], [5, 8, "t"], [6, 8, "T"], [7, 8, "t"]],
}
## Cabeça 3/4 (sala e foto): a da amostra 11b aprovada (grisalho G/J, topo H/h, barba Z/Y), mesma legenda da v2.
const V2_HEAD_34 := [
	"......hHH....",
	"..HHhHhHHHHH.",
	".HGhhGhHHhHHH",
	"GGHhhGhhGHHHH",
	"GJGGHHGHHHHHH",
	"GGJGsSllllSll",
	"GJGSsbbsslbbl",
	"GGESsesssles.",
	"GEsSSssssSll.",
	".GESssssssss.",
	".GSZsZsZsZSs.",
	"..SZZsmmmZs..",
	"...SZZYZZs...",
	".....SZZs....",
]
## 3/4: normal e smile = os da amostra. NOVOS: look = os olhos 1 px para a direita (olha o discípulo/cursor);
## look_smile = o mesmo com o sorriso leve; effort = sobrancelha desce no meio, boca fechada firme (o soco no poste).
const V2_FACES_34 := {
	"normal": {},
	"smile": {11: "..SZZsmmmxs..", 10: ".GSZsZsZsZxs."},
	"look": {7: "GGESssessl" + "le."},
	"look_smile": {7: "GGESssessl" + "le.", 11: "..SZZsmmmxs..", 10: ".GSZsZsZsZxs."},
	"effort": {6: "GJGSssbbslbsl", 11: "..SZZsxxxZs.."},
}

func patched_gloves(b: Dictionary, lib) -> void:
	for k in lib.GLOVES_MAPS:
		var rows: Array = lib.glove_rows(k, "old")
		var nr := []
		for r in rows:
			nr.append((r as String).replace("t", "M").replace("T", "M"))
		for q in PATCH[k]:
			var s: String = nr[q[1]]
			if s[q[0]] in ["M", "L", "D"]:
				nr[q[1]] = s.substr(0, q[0]) + q[2] + s.substr(q[0] + 1)
		b._glove_cache["%s|old" % k] = nr

func v2_build() -> Dictionary:
	var o: Dictionary = P.identidade("primeiro")
	o.merge({"glove": "old", "glove_ramp": ["r0", "r1", "r2"],
		"hair": ["g0", "g1"], "brow": "d1",
		"head_side": V2_HEAD_SIDE, "faces_side": V2_FACES_SIDE,
		"head_34": V2_HEAD_34, "faces_34": V2_FACES_34,
		"head_legend_extra": {"P": "white", "W": "white", "G": "g2", "J": "g3", "Z": "g1", "Y": "g2"},
		"shoulder": 1.10, "hip_w": 1.14, "belly": 1.6,
		"arm_r": [3.4, 2.5, 2.6, 1.8], "leg_r": [4.6, 3.3, 2.9, 1.7]}, true)
	var b: Dictionary = P.build(o)
	patched_gloves(b, P)
	return b

func aged(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	q["hip"] = q.hip + V(0, 1)
	q["top"] = q.top + V(0, 1)
	if q.has("head"):
		q["head"] = q.head + V(0, 1)
	for k in ["sf", "sb"]:
		if q.has(k):
			q[k] = q[k] + V(0, 1)
	q["toef"] = q.get("toef", V(15, -1)) + V(2, 0)
	q["toeb"] = q.get("toeb", V(-3, -1)) + V(-2, 0)
	return q

func fpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1)}
	for k in o:
		p[k] = o[k]
	return p

func shoulders(p: Dictionary) -> Array:
	var dn: Vector2 = (p.top - p.hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	return [p.top + fr * 2.0 - dn * 3.0, p.top - fr * 2.0 - dn * 2.0]

## braço de trás solto (pende do ombro, cotovelo um pouco para trás)
func hang_back(p: Dictionary, sw := 0.0) -> Dictionary:
	var sh := shoulders(p)
	p["hb"] = (sh[1] as Vector2) + V(0.5 + sw, 22.5)
	p["pb"] = V(-1, 0.25)
	p["gkb"] = "down"
	return p

func hang_front(p: Dictionary, sw := 0.0) -> Dictionary:
	var sh := shoulders(p)
	p["hf"] = (sh[0] as Vector2) + V(2.0 + sw, 22.5)
	p["pf"] = V(-1, 0.25)
	p["gkf"] = "down"
	return p

# ================================================================ discípulo (rostos novos)
## Rostos NOVOS do discípulo no mapa-base HEAD_SIDE (o gerador aplica aos 4 cortes, como os do personagem_lib):
##  down = olho 1 linha abaixo (olha o John sentado);  talk = boca entreaberta (fala do V5), sobrancelha e olho normais.
const DISC_FACES_EXTRA := {
	"down": {6: "HHHEEssssssl..", 7: "HHHEsEsssesl.."},
	"talk": {11: "...SSssssxSs..", 12: "....SSsssxs..."},
}

## Lib em cores-chave com os rostos novos também nos cortes buzz/volume/bun (o _capture_call_6b2 troca de corte pelo cut_opts).
func make_key_lib(base: String):
	var s := GDScript.new()
	s.source_code = "extends \"%s\"\nvar extra_side := {}\nfunc cut_opts(cut: String) -> Dictionary:\n\tvar o: Dictionary = super(cut)\n\tvar d: Dictionary = DISC_CUTS[cut]\n\tvar ex := _cut_faces(HEAD_SIDE, extra_side, d[\"side\"], int(d.pad[0]), int(d.pad[1]))\n\tvar fs: Dictionary = (o.faces_side as Dictionary).duplicate()\n\tfs.merge(ex, true)\n\to[\"faces_side\"] = fs\n\treturn o\n" % (base + "/personagem_lib.gd")
	var err := s.reload()
	if err != OK:
		push_error("lib em cores-chave: erro %d" % err)
	L2 = load(base + "/pixel_lib.gd").new()
	var k = s.new(L2)
	k.extra_side = DISC_FACES_EXTRA
	return k

func disc_build(lib, suffix: String) -> Dictionary:
	var g: Dictionary = GLOVES[suffix]
	var o: Dictionary = lib.identidade("disc")
	var fs: Dictionary = (lib.FACES_SIDE as Dictionary).duplicate()
	fs.merge(DISC_FACES_EXTRA, true)
	o.merge({"glove": g.style, "glove_ramp": g.ramp, "faces_side": fs}, true)
	return lib.build(o)

# ================================================================ pontos de contato (mundo da arena)
## Centro da luva do DISCÍPULO no mundo; a do John fica 7 px à direita, na mesma altura.
const C_SEAT := Vector2(325, 289)        # o John sentado pega a mão (V3, fim do sit_reach)
const C_RISE := [Vector2(324, 289), Vector2(321, 281), Vector2(320, 275), Vector2(321, 268)]
const C_STAND := Vector2(321, 268)       # mãos dadas de pé (V4-V5)
const GAP := 7.0

func disc_hand(c: Vector2) -> Vector2:
	return V(c.x - DISC_X, c.y - FLOOR_Y)

func john_hand(c: Vector2) -> Vector2:     # no desenho (virado à direita): x = 346 - mundo
	return V(JOHN_X - (c.x + GAP), c.y - FLOOR_Y)

# ================================================================ poses do John (luta, virado à DIREITA)
var KO_SIT := {"hip": V(-5, -7), "top": V(-9, -31), "head": V(-6, -41), "face": "sit", "hf": V(9, -17), "hb": V(-14, -5),
	"toef": V(23, -1), "toeb": V(18, -1), "kf": V(0.2, -1), "kb": V(0.2, -1), "pb": V(-1, -0.4), "pf": V(0.2, 1), "gkb": "down"}

func ko_sit(breath: int, face := "sit") -> Dictionary:
	var p := fpose(KO_SIT)
	p["face"] = face
	if breath == 1:
		p["top"] = p.top + V(0, -1)
		p["head"] = p.head + V(0, -1)
	return p

## Do chão (ground_bottom_idle, de costas, cabeça nas marcas) até sentado nas marcas (ko_sit_hold): 0 apoia nos cotovelos e
## ergue o tronco, 1 senta e as duas mãos empurram o chão atrás (o quadril recua), 2 quase no lugar, mão no joelho.
func ground_to_sit_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(24, -7), "top": V(6, -19), "head": V(-1, -28), "hrot": -40.0, "face": "tired", "hb": V(0, -4), "hf": V(5, -5),
			"pb": V(-1, -0.6), "pf": V(-1, -0.6), "gkb": "down", "gkf": "down", "toef": V(45, -1), "toeb": V(41, -1),
			"kf": V(0.3, -1), "kb": V(0.3, -1)},
		{"hip": V(10, -7), "top": V(3, -30), "head": V(4, -40), "hrot": -8.0, "face": "tired", "hb": V(-6, -5), "hf": V(1, -5),
			"pb": V(-1, -0.4), "pf": V(-1, -0.2), "gkb": "down", "gkf": "down", "toef": V(31, -1), "toeb": V(27, -1),
			"kf": V(0.2, -1), "kb": V(0.2, -1)},
		{"hip": V(-2, -7), "top": V(-6, -31), "head": V(-3, -41), "face": "sit", "hf": V(11, -17), "hb": V(-12, -5),
			"toef": V(25, -1), "toeb": V(20, -1), "kf": V(0.2, -1), "kb": V(0.2, -1), "pb": V(-1, -0.4), "pf": V(0.2, 1), "gkb": "down"},
	][i]
	return fpose(k)

## Sentado, ergue a mão da frente para a do discípulo: 0 o tronco vem para a frente, a luva sobe; 1 a luva chega ao ponto.
func sit_reach_pose(i: int) -> Dictionary:
	var p := fpose(KO_SIT)
	if i == 0:
		p.merge({"top": V(-6, -31), "head": V(-2, -41), "face": "down", "hf": V(6, -27), "gkf": "diag", "pf": V(0.3, 1)}, true)
	else:
		p.merge({"top": V(-3, -31), "head": V(1, -41), "face": "down", "hf": john_hand(C_SEAT), "gkf": "side", "pf": V(0.2, 1),
			"hb": V(-11, -5)}, true)
	return p

## Levanta puxado (4 q): a luva da frente fica presa na do discípulo (C_RISE); os pés vêm para baixo do quadril, o quadril sobe,
## o tronco passa por cima dos pés e termina de pé NAS MARCAS (a mesma base do handclasp).
func rise_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(-5, -8), "top": V(-5, -31), "head": V(-2, -41), "face": "tired", "hb": V(-12, -6), "pb": V(-1, -0.4), "gkb": "down",
			"toef": V(12, -1), "toeb": V(6, -1), "kf": V(0.3, -1), "kb": V(0.3, -1), "gkf": "side", "pf": V(0.2, 1)},
		{"hip": V(-5, -18), "top": V(-2, -41), "head": V(2, -51), "face": "tired", "gkf": "side", "pf": V(0.2, 1),
			"toef": V(13, -1), "toeb": V(4, -1), "shoeb": "ball", "kf": V(1, -0.4), "kb": V(1, -0.3)},
		{"hip": V(-2, -28), "top": V(1, -52), "head": V(5, -62), "face": "tired", "gkf": "side", "pf": V(0.2, 1),
			"toef": V(16, -1), "toeb": V(-2, -1), "kf": V(1, -0.1), "kb": V(1, -0.1)},
		{},
	][i]
	var p: Dictionary
	if i == 3:
		p = clasp_base("normal")
	else:
		p = fpose(k)
		if i == 1:
			hang_back(p, -3.0)
		elif i == 2:
			hang_back(p, -1.0)
	p["hf"] = john_hand(C_RISE[i])
	return p

## De pé, mão dada à altura do peito. Base = a postura do velho (aged) com base aberta.
func clasp_base(face: String, head := V(5, -71)) -> Dictionary:
	var p := aged(fpose({"hip": V(0, -37), "top": V(1, -61), "head": head, "toef": V(15, -1), "toeb": V(-3, -1), "face": face,
		"gkf": "side", "pf": V(0.2, 1)}))
	hang_back(p)
	p["hf"] = john_hand(C_STAND)
	return p

func handclasp_john(i: int) -> Dictionary:
	match i:
		0:
			return clasp_base("normal")
		1:
			return clasp_base("smile")
		2:
			return clasp_base("nod", V(6, -70))
	# 3: caso pontos: de pé (braços baixos), estende a mão à altura do peito, ainda sem tocar
	var p := clasp_base("normal")
	p["hf"] = john_hand(C_STAND) + V(-3, 1)
	p["gkf"] = "side"
	return p

# ================================================================ poses do discípulo (luta, virado à direita)
func disc_base(o := {}) -> Dictionary:
	var p := fpose({"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "toef": V(15, -1), "toeb": V(-4, -1)})
	p.merge(o, true)
	return p

func guard_down_pose() -> Dictionary:
	var p := disc_base({"top": V(1, -59), "head": V(5, -69), "face": "tired"})
	hang_back(p)
	hang_front(p)
	return p

## Estende a mão para quem está sentado: 0 o braço desce e começa a ir (o peso vai à frente), 1 inclinado, a luva baixa
## no ponto do John sentado; 2 (caso pontos) a mão na altura do peito, de pé.
func offer_pose(i: int) -> Dictionary:
	var p: Dictionary
	match i:
		0:
			p = disc_base({"hip": V(1, -37), "top": V(4, -60), "head": V(8, -69), "face": "down", "hf": V(15, -43), "gkf": "diagdown",
				"pf": V(0.2, 1), "toef": V(16, -1), "toeb": V(-5, -1)})
		1:
			p = disc_base({"hip": V(2, -34), "top": V(12, -54), "head": V(16, -63), "face": "down", "hf": disc_hand(C_SEAT),
				"gkf": "diagdown", "pf": V(0.2, 1), "toef": V(17, -1), "toeb": V(-6, -1), "shoeb": "ball", "kf": V(1, -0.2), "kb": V(1, -0.1)})
		_:
			p = disc_base({"face": "normal", "hf": disc_hand(C_STAND) + V(-2, 1), "gkf": "side", "pf": V(0.2, 1)})
	hang_back(p)
	return p

## Puxa (4 q, junto com o rise_pulled, quadro a quadro): o peso vai para trás, o pé de trás firma, o braço estica.
func pull_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(1, -34), "top": V(9, -55), "head": V(13, -64), "face": "down", "toef": V(17, -1), "toeb": V(-6, -1), "kf": V(1, -0.2), "kb": V(1, -0.1)},
		{"hip": V(-2, -35), "top": V(-1, -58), "head": V(3, -68), "face": "normal", "toef": V(16, -1), "toeb": V(-8, -1), "kf": V(1, -0.2), "kb": V(1, 0.3)},
		{"hip": V(-2, -36), "top": V(-1, -60), "head": V(3, -70), "face": "normal", "toef": V(15, -1), "toeb": V(-6, -1)},
		{"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "face": "normal"},
	][i]
	var p := disc_base(k)
	p["hf"] = disc_hand(C_RISE[i])
	p["gkf"] = "side"
	p["pf"] = V(0.2, 1)
	hang_back(p, -1.0 if i == 1 else 0.0)
	return p

func handclasp_disc(i: int) -> Dictionary:
	var p := pull_pose(3)
	p["face"] = "talk" if i == 1 else "normal"
	return p

# ================================================================ John velho na SALA (3/4, virado à direita)
## Base = a guarda da amostra aprovada (1 px mais baixa que o jovem, base aberta).
func rpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -30), "top": V(1, -49), "head": V(1, -56), "sl": V(-7, -46), "sr": V(8, -46),
		"hl": V(-1, -45), "pl": V(-0.3, 1), "hr": V(10, -47), "pr": V(0.1, 1), "toel": V(-3, 0), "toer": V(11, 0),
		"kl": V(1, 0), "kr": V(1, 0), "face": "normal"}
	for k in o:
		p[k] = o[k]
	return p

func breathe(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	for k in ["top", "head", "sl", "sr"]:
		q[k] = q[k] + V(0, -1)
	return q

## Parado (menu e dojo): guarda baixa e solta, luvas na altura do estômago.
func room_idle(face := "normal") -> Dictionary:
	return rpose({"hl": V(-3, -38), "pl": V(-0.6, 1), "hr": V(8, -39), "pr": V(0.4, 1), "gkl": "up", "gkr": "up", "face": face})

## Soco curto no poste da amarração (a amarra fica em (+17..+23, -26..-20) do pivô): 0 guarda, 1 desce o quadril e recolhe,
## 2 CONTATO (luva da frente na amarra), 3 segura, 4 volta, 5 guarda (respira). Pés parados nas marcas.
const POST_HIT := Vector2(16, -24)
func train_pose(i: int) -> Dictionary:
	match i:
		0:
			return rpose()
		1:
			return rpose({"hip": V(0, -28), "top": V(1, -47), "head": V(1, -54), "sl": V(-7, -44), "sr": V(8, -44),
				"hl": V(-1, -43), "hr": V(9, -44), "er": V(13, -37), "face": "effort", "kl": V(1, 0), "kr": V(1.2, 0)})
		2:
			return rpose({"hip": V(1, -27), "top": V(3, -46), "head": V(4, -53), "sl": V(-5, -43), "sr": V(10, -43),
				"hl": V(0, -42), "hr": POST_HIT, "pr": V(0.8, 0.6), "gkr": "side", "face": "effort", "tw": 0.6,
				"kl": V(1, 0), "kr": V(1.3, 0)})
		3:
			return rpose({"hip": V(1, -27), "top": V(3, -46), "head": V(4, -53), "sl": V(-5, -43), "sr": V(10, -43),
				"hl": V(0, -42), "hr": POST_HIT + V(-1, -2), "pr": V(0.8, 0.6), "gkr": "side", "face": "effort", "tw": 0.5,
				"kl": V(1, 0), "kr": V(1.3, 0)})
		4:
			return rpose({"hip": V(0, -29), "top": V(1, -48), "head": V(2, -55), "sl": V(-7, -45), "sr": V(8, -45),
				"hl": V(-1, -44), "hr": V(10, -41), "pr": V(0.4, 1)})
	return breathe(rpose())

## Os dois toques (fighter_gesture_short, make_sprites_fase6a.gd quadros 4-7) na postura do velho (tudo 1 px abaixo).
func room_gesture(i: int) -> Dictionary:
	var q: Dictionary = [
		{"hl": V(0, -44), "pl": V(-1.0, 0.6), "hr": V(10, -53), "pr": V(1.0, 0.8), "gkr": "up"},
		{"hl": V(0, -44), "pl": V(-1.0, 0.6), "hr": V(5, -49), "pr": V(1.0, 0.9), "gkr": "up"},
		{"hl": V(0, -44), "pl": V(-1.0, 0.6), "hr": V(7, -51), "pr": V(1.0, 0.9), "gkr": "up"},
		{"hl": V(0, -44), "pl": V(-1.0, 0.6), "hr": V(5, -49), "pr": V(1.0, 0.9), "gkr": "up"},
	][i]
	var p := {"hip": V(0, -31), "top": V(1, -50), "head": V(1, -57), "sl": V(-7, -47), "sr": V(8, -47),
		"toel": V(-1, 0), "toer": V(10, 0)}
	p.merge(q, true)
	return p

func room_gesture_old(i: int) -> Dictionary:
	var p := room_gesture(i)
	for k in ["hip", "top", "head", "sl", "sr", "hl", "hr"]:
		p[k] = p[k] + V(0, 1)
	p["toel"] = V(-3, 0)
	p["toer"] = V(11, 0)
	return p

func room_look(i: int) -> Dictionary:
	var p := room_idle("look" if i == 0 else "look_smile")
	p["head"] = p.head + V(1, 0)
	return p

func room_ready(i: int) -> Dictionary:
	if i == 0:
		return rpose({"hl": V(-2, -42), "pl": V(-0.4, 1), "hr": V(9, -44), "pr": V(0.2, 1), "gkl": "up", "gkr": "up"})
	return rpose({"hl": V(-1, -47), "pl": V(-0.2, 1), "hr": V(10, -49), "pr": V(0.1, 1), "head": V(1, -57)})

# ================================================================ desenho e folhas
var SHEETS := {}     # id -> {frames, hands, poses, kind}
var ORDER := []
var report: Array = []

func mir(v: Vector2) -> Array:
	return [-v.x, v.y]

func check_bounds(im: Image, tag: String) -> void:
	for x in im.get_width():
		if im.get_pixel(x, 0).a > 0.0:
			report.append("AVISO %s: encosta na borda de cima" % tag)
			return
	for y in im.get_height():
		if im.get_pixel(0, y).a > 0.0 or im.get_pixel(im.get_width() - 1, y).a > 0.0:
			report.append("AVISO %s: encosta na borda lateral" % tag)
			return

var jb: Dictionary

func john_sheet(act: String, poses: Array) -> void:
	var frames := []
	var hands := []
	for i in poses.size():
		var p: Dictionary = poses[i]
		var im: Image = P.fight_frame(jb, p, "%s_%s[%d]" % [OPP, act, i], Vector2i(FW, FH), GPIV)
		var hfp: Vector2 = GPIV + p.hf
		if P.ids[int(hfp.y) * FW + int(hfp.x)] != P.NEAR_GLOVE:
			report.append("AVISO %s[%d]: mão da frente %s fora da luva" % [act, i, str(p.hf)])
		check_bounds(im, "%s[%d]" % [act, i])
		im.flip_x()
		frames.append(im)
		hands.append({"hand_front": mir(p.hf), "hand_back": mir(p.hb)})
	SHEETS[OPP + "_" + act] = {"frames": frames, "hands": hands, "poses": poses, "kind": "john_fight"}
	ORDER.append(OPP + "_" + act)

func room_sheet(id: String, poses: Array, b: Dictionary, lib) -> Array:
	var frames := []
	var hands := []
	for i in poses.size():
		var p: Dictionary = poses[i]
		var im: Image = lib.garage_frame(b, p, "%s[%d]" % [id, i], Vector2i(RW, RH), RPIV)
		check_bounds(im, "%s[%d]" % [id, i])
		frames.append(im)
		hands.append({"hand_front": [p.hr.x, p.hr.y], "hand_back": [p.hl.x, p.hl.y]})
	return [frames, hands]

func disc_fight_frames(lib, b: Dictionary, base: String, poses: Array, gsuf: String) -> Array:
	var frames := []
	for i in poses.size():
		var p: Dictionary = poses[i]
		var im: Image = lib.fight_frame(b, p, "%s%s[%d]" % [base, gsuf, i], Vector2i(FW, FH), PIV)
		var hfp: Vector2 = PIV + p.hf
		if lib.ids[int(hfp.y) * FW + int(hfp.x)] != lib.NEAR_GLOVE:
			report.append("AVISO %s%s[%d]: mão da frente %s fora da luva" % [base, gsuf, i, str(p.hf)])
		check_bounds(im, "%s%s[%d]" % [base, gsuf, i])
		frames.append(im)
	return frames

var DISC_FIGHT := {}   # base -> poses
var disc_fixed := {}   # base+gsuf -> frames (cores fixas)
var cam_meta := {}     # base+gsuf -> meta das camadas
var room_john := {}    # id -> [frames, hands]
var photo_john: Image

func build_all() -> void:
	# ---- John velho, luta
	var gs := []
	for i in 3:
		gs.append(ground_to_sit_pose(i))
	john_sheet("ground_to_sit", gs)
	john_sheet("ko_sit_look", [ko_sit(0, "down"), ko_sit(1, "down")])
	john_sheet("sit_reach", [sit_reach_pose(0), sit_reach_pose(1)])
	var rs := []
	for i in 4:
		rs.append(rise_pose(i))
	john_sheet("rise_pulled", rs)
	var hc := []
	for i in 4:
		hc.append(handclasp_john(i))
	john_sheet("handclasp", hc)
	# ---- discípulo, luta
	DISC_FIGHT["fight_player_guard_down"] = [guard_down_pose()]
	DISC_FIGHT["fight_player_offer_hand"] = [offer_pose(0), offer_pose(1), offer_pose(2)]
	var pl := []
	for i in 4:
		pl.append(pull_pose(i))
	DISC_FIGHT["fight_player_pull_up"] = pl
	DISC_FIGHT["fight_player_handclasp"] = [handclasp_disc(0), handclasp_disc(1)]
	var gest := []
	for i in 4:
		gest.append(room_gesture(i))
	# cores fixas (lib normal)
	for suf in GLOVES:
		var b := disc_build(P, suf)
		for base in DISC_FIGHT:
			disc_fixed[base + suf] = disc_fight_frames(P, b, base, DISC_FIGHT[base], suf)
		disc_fixed["fighter_gesture_short" + suf] = room_sheet("fighter_gesture_short" + suf + "_disc", gest, b, P)[0]
	# camadas (cores-chave)
	K.use_keys()
	K.capture = true
	var store := {}
	var dir := OUT + "assets/sprites/disciple/"
	DirAccess.make_dir_recursive_absolute(dir)
	for suf in GLOVES:
		var b := disc_build(K, suf)
		for base in DISC_FIGHT:
			disc_fight_frames(K, b, base, DISC_FIGHT[base], suf)
			cam_meta[base + suf] = K.save_layer_sheet(K.capture_take(), dir, base, suf, store, report)
		room_sheet("fighter_gesture_short" + suf, gest, b, K)
		cam_meta["fighter_gesture_short" + suf] = K.save_layer_sheet(K.capture_take(), dir, "fighter_gesture_short", suf, store, report)
	K.capture = false
	# ---- John velho, sala
	var rid := [room_idle(), breathe(room_idle())]
	room_john["john_old_room_idle"] = room_sheet("john_old_room_idle", rid, jb, P)
	var tr := []
	for i in 6:
		tr.append(train_pose(i))
	room_john["john_old_room_train"] = room_sheet("john_old_room_train", tr, jb, P)
	var rg := []
	for i in 4:
		rg.append(room_gesture_old(i))
	room_john["john_old_room_gesture_short"] = room_sheet("john_old_room_gesture_short", rg, jb, P)
	room_john["john_old_room_look"] = room_sheet("john_old_room_look", [room_look(0), room_look(1)], jb, P)
	room_john["john_old_room_ready"] = room_sheet("john_old_room_ready", [room_ready(0), room_ready(1)], jb, P)
	# ---- foto: busto (miolo 34x22, como a amostra: palco 96x72, John virado à esquerda com os pés em (57,67), recorte (30,2))
	var jp: Image = P.garage_frame(jb, {"hip": V(0, -30), "top": V(1, -49), "head": V(2, -56), "face": "smile",
		"sl": V(-8, -46), "sr": V(8, -46), "hl": V(-9, -36), "gkl": "down", "pl": V(-0.4, 1), "hr": V(11, -42), "gkr": "side",
		"pr": V(0.3, 1), "toel": V(-1, 0), "toer": V(10, 0), "kl": V(1, 0), "kr": V(1, 0)}, "final_photo_john")
	var stage: Image = L.blank(96, 72)
	put_room(stage, jp, Vector2i(57, 67), true)
	photo_john = stage.get_region(Rect2i(30, 2, 34, 22))

func put_room(dst: Image, f0: Image, foot: Vector2i, flip: bool) -> void:
	var f: Image = L.flipped(f0) if flip else f0
	var px := (RW - 1 - int(RPIV.x)) if flip else int(RPIV.x)
	dst.blend_rect(f, Rect2i(0, 0, RW, RH), Vector2i(foot.x - px, foot.y - int(RPIV.y)))

func put_fighter(dst: Image, f: Image, foot: Vector2i) -> void:
	dst.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(foot.x - int(PIV.x), foot.y - int(PIV.y)))

# ================================================================ entradas do manifest
func rnd(v: float) -> float:
	return snappedf(v, 0.1)

func hands_json(hs: Array) -> Array:
	var out := []
	for h in hs:
		out.append({"hand_front": [rnd(float(h.hand_front[0])), rnd(float(h.hand_front[1]))],
			"hand_back": [rnd(float(h.hand_back[0])), rnd(float(h.hand_back[1]))]})
	return out

const JOHN_SPEC := {
	"ground_to_sit": {"fps": 5.0, "loop": false, "hold_last": true, "use": "V1 (vitória por finalização): do chão (ground_bottom_idle/fim do tap_out) até sentado; depois ko_sit_hold. 0 apoia nos cotovelos, 1 senta e empurra o chão para trás, 2 quase sentado no lugar."},
	"ko_sit_look": {"fps": 2.0, "loop": true, "use": "V2 (EXTRA 11b): o ko_sit_hold com o olhar na mão estendida (olho 1 px abaixo), respira 1 px. Trocar o ko_sit_hold por esta folha durante os 0,8 s parados."},
	"sit_reach": {"fps": 6.67, "loop": false, "hold_last": true, "use": "V3: sentado, ergue a mão da frente até a do discípulo (2 q, 0,3 s). Quadro 1: a luva encosta na do discípulo do fight_player_offer_hand[1] (discípulo em x=304)."},
	"rise_pulled": {"fps": 5.71, "loop": false, "hold_last": true, "use": "V3: levanta puxado (4 q, 0,7 s), quadro a quadro junto com fight_player_pull_up (4 q, mesmo fps). A luva da frente fica presa na do discípulo; termina de pé nas marcas (346,318) igual ao handclasp[0]."},
	"handclasp": {"fps": 1.0, "loop": false, "use": "V4-V5: de pé, mão dada à altura do peito. Quadros: 0 neutro, 1 smile (V4), 2 nod (V5: olhos baixos e a cabeça 1 px abaixo), 3 caso pontos: estende a mão de pé (ainda sem tocar). A tela escolhe o quadro (não é animação)."},
}
const DISC_SPEC := {
	"fight_player_guard_down": {"fps": 1.0, "loop": false, "use": "V1: guarda caída, ombros soltos, respira pela boca (1 quadro)."},
	"fight_player_offer_hand": {"fps": 5.0, "loop": false, "hold_last": true, "use": "V2: estende a mão para o John sentado. 0 o braço desce e o peso vai à frente, 1 inclinado com a luva baixa no ponto do John sentado (segurar). 2 = caso pontos: a mão na altura do peito, de pé (tocar só o 2). Discípulo em x=304 (296 + o passo de 8 px)."},
	"fight_player_pull_up": {"fps": 5.71, "loop": false, "hold_last": true, "use": "V3: puxa o John (4 q, 0,7 s) junto com opp_john_old_rise_pulled, quadro a quadro: o peso vai para trás, o pé de trás firma. Termina igual ao handclasp[0]."},
	"fight_player_handclasp": {"fps": 1.0, "loop": false, "use": "V4-V5: mão dada, olhar no John. 0 neutro, 1 fala (boca entreaberta; alternar 0/1 com os blips da fala)."},
}
const ROOM_SPEC := {
	"john_old_room_idle": {"fps": 2.0, "loop": true, "use": "Dojo e menu: o John velho parado na esteirinha, guarda baixa e solta, respira (ombros e cabeça 1 px)."},
	"john_old_room_train": {"fps": 6.0, "loop": false, "hit_frame": 2, "use": "Dojo (laço): soco curto no poste da amarração. 0 guarda, 1 desce e recolhe, 2 CONTATO (post_thud aqui), 3 segura, 4 volta, 5 guarda. Pausa de 1,5-3 s no quadro 0 entre um soco e outro. Pés parados nas marcas."},
	"john_old_room_gesture_short": {"fps": 9.0, "loop": false, "tap_frames": [1, 3], "use": "Dojo: os dois toques (como o fighter_gesture_short): 0 punho recua, 1 1º TOQUE, 2 separa, 3 2º TOQUE. Som -6 dB, regra da garagem da 6a."},
	"john_old_room_look": {"fps": 2.0, "loop": false, "hold_last": true, "use": "E3 e hover: vira a cabeça para o discípulo/cursor (olhos 1 px à direita), 1 = sorriso leve."},
	"john_old_room_ready": {"fps": 8.0, "loop": false, "hold_last": true, "use": "Clique (revanche): ergue a guarda (2 q, 0,25 s)."},
}

func tap_point(h: Dictionary) -> Array:
	return [roundi((float(h.hand_front[0]) + float(h.hand_back[0])) * 0.5), roundi((float(h.hand_front[1]) + float(h.hand_back[1])) * 0.5)]

func layered_entry(base: String, suf: String, e_fixed: Dictionary) -> Dictionary:
	var meta: Dictionary = cam_meta[base + suf]
	var an: Array = []
	var boxes := []
	for a in meta.anchors:
		var d: Dictionary = (a as Dictionary).duplicate(true)
		if d.has("head_box") and (d.head_box as Array).size() == 4:
			boxes.append(d.head_box)
		an.append(d)
	if boxes.size() > 0:
		var x0 := 9999
		var y0 := 9999
		var x1 := -9999
		var y1 := -9999
		for bx in boxes:
			x0 = mini(x0, int(bx[0])); y0 = mini(y0, int(bx[1]))
			x1 = maxi(x1, int(bx[0]) + int(bx[2])); y1 = maxi(y1, int(bx[1]) + int(bx[3]))
		for d in an:
			d["head_box_max"] = [x0 - 1, y0 - 3, x1 - x0 + 2, y1 - y0 + 3]
	for d in an:
		d["flipped"] = false
		for k in ["head", "hip", "top"]:
			if d.has(k):
				d[k] = [roundi(float(d[k][0])), roundi(float(d[k][1]))]
		if d.has("head_rot"):
			d["head_rot"] = roundi(float(d.head_rot))
		if d.has("tw"):
			d["tw"] = snappedf(float(d.tw), 0.1)
	var dd := "res://assets/sprites/disciple/"
	var e := e_fixed.duplicate(true)
	e.erase("note_disc")
	e["file"] = dd + base + suf + "_disc_body.png"
	e["anchors"] = an
	e["layers"] = {
		"body": dd + base + suf + "_disc_body.png",
		"band": dd + base + "_disc_band.png",
		"front_mask": dd + base + "_disc_front.png",
		"head": {"short": dd + base + "_disc_head_short.png", "buzz": dd + base + "_disc_head_buzz.png",
			"volume": dd + base + "_disc_head_volume.png", "bun": dd + base + "_disc_head_bun.png"},
		"top": {"tank": dd + base + "_disc_top_tank.png", "tee": dd + base + "_disc_top_tee.png"},
		"socks": dd + base + "_disc_socks.png",
		"school_symbol": {"chest": dd + base + "_disc_symbol_chest.png", "leg": dd + base + "_disc_symbol_leg.png"},
		"order": ["body", "top", "socks", "school_symbol", "head", "band", "front_mask"],
	}
	for place in ["chest", "leg"]:
		if FileAccess.file_exists(OUT + "assets/sprites/disciple/" + base + suf + "_disc_symbol_" + place + ".png"):
			e.layers.school_symbol[place] = dd + base + suf + "_disc_symbol_" + place + ".png"
	e["palette_swap"] = "disciple_palette"
	e["same_as"] = base + suf + "_disc"
	e["note"] = "Discípulo EM CAMADAS (Fase 11b): mesmos quadros, fps, pivô e mãos de %s%s_disc; montar na ordem de layers.order (by_data_id.disciple_palette.compose) e trocar as cores-chave." % [base, suf]
	return e

func entries() -> Dictionary:
	var sp := {}
	for id in ORDER:
		var s: Dictionary = SHEETS[id]
		var act: String = (id as String).trim_prefix(OPP + "_")
		var c: Dictionary = JOHN_SPEC[act]
		var e := {"file": "res://assets/sprites/opponents/%s/%s.png" % [OPP, id], "frame_size": [FW, FH],
			"frames": (s.frames as Array).size(), "fps": c.fps, "pivot": [56, 98], "loop": c.loop, "facing": "esquerda",
			"action": act, "hands": hands_json(s.hands), "head_anchor": HEAD_ANCHOR, "note": "Fase 11b, John Bullet mais velho. " + str(c.use)}
		if c.get("hold_last", false):
			e["hold_last"] = true
		sp[id] = e
	for base in DISC_FIGHT:
		var c: Dictionary = DISC_SPEC[base]
		var poses: Array = DISC_FIGHT[base]
		var hs := []
		for p in poses:
			hs.append({"hand_front": [p.hf.x, p.hf.y], "hand_back": [p.hb.x, p.hb.y]})
		for suf in GLOVES:
			var e := {"file": "res://assets/sprites/fight/%s%s_disc.png" % [base, suf], "frame_size": [FW, FH], "frames": poses.size(),
				"fps": c.fps, "pivot": [56, 98], "loop": c.loop, "facing": "direita", "action": base.trim_prefix("fight_player_"),
				"hands": hands_json(hs), "head_anchor": [5, -83], "who": "discipulo",
				"note": "Fase 11b, discípulo (%s). %s" % [GLOVES[suf].name, c.use]}
			if c.get("hold_last", false):
				e["hold_last"] = true
			sp[base + suf + "_disc"] = e
			sp[base + suf + "_disc_layered"] = layered_entry(base, suf, e)
	var gh := []
	for p in [room_gesture(0), room_gesture(1), room_gesture(2), room_gesture(3)]:
		gh.append({"hand_front": [p.hr.x, p.hr.y], "hand_back": [p.hl.x, p.hl.y]})
	for suf in GLOVES:
		var e := {"file": "res://assets/sprites/characters/fighter_gesture_short%s_disc.png" % suf, "frame_size": [RW, RH], "frames": 4,
			"fps": 9.0, "pivot": [22, 67], "loop": false, "facing": "direita", "action": "gesture_short", "bite_frame": -1,
			"tap_frames": [1, 3], "tap_points": [tap_point(gh[1]), tap_point(gh[3])], "hands": hands_json(gh), "head_anchor": [1, -65],
			"positions": {"foco_saco": [303, 272], "foco_corda": [336, 272]}, "who": "discipulo",
			"frames_note": "Fase 11b (E2): os dois toques no corpo do DISCÍPULO (%s), mesmos quadros, tempos, mãos e tap_points do fighter_gesture_short do John: 0 punho recua, 1 1º TOQUE, 2 separa, 3 2º TOQUE." % GLOVES[suf].name}
		sp["fighter_gesture_short" + suf + "_disc"] = e
		sp["fighter_gesture_short" + suf + "_disc_layered"] = layered_entry("fighter_gesture_short", suf, e)
	for id in room_john:
		var c: Dictionary = ROOM_SPEC[id]
		var hs: Array = room_john[id][1]
		var e := {"file": "res://assets/sprites/characters/%s.png" % id, "frame_size": [RW, RH], "frames": (room_john[id][0] as Array).size(),
			"fps": c.fps, "pivot": [22, 67], "loop": c.loop, "facing": "direita", "action": id.trim_prefix("john_old_room_"),
			"hands": hands_json(hs), "head_anchor": [1, -66], "who": "first_fighter_old",
			"positions": {"dojo_esteirinha": [ROOM_FEET.x, ROOM_FEET.y]},
			"note": "Fase 11b, John Bullet mais velho em vista de SALA (3/4, mesma escala dos lutadores da sala). " + str(c.use)}
		if c.get("hold_last", false):
			e["hold_last"] = true
		if c.has("hit_frame"):
			e["hit_frame"] = c.hit_frame
			e["hit_point"] = [POST_HIT.x, POST_HIT.y]
			e["hit_point_note"] = "Centro da luva na amarra do poste (relativo ao pivô); som post_thud."
		if c.has("tap_frames"):
			e["tap_frames"] = c.tap_frames
			e["tap_points"] = [tap_point(hs[1]), tap_point(hs[3])]
		sp[id] = e
	sp["final_photo_john"] = {"file": "res://assets/sprites/characters/final_photo_john.png", "frame_size": [34, 22], "frames": 1, "fps": 0,
		"pivot": [0, 0], "facing": "esquerda",
		"note": "Fase 11b: busto do John velho para a foto nova (final_photo, 38x26). É o MIOLO 34x22 (cola em (2,2) da foto, por cima do fundo de papel e por baixo de nada); o discípulo do save vai à esquerda (amostra: garage_frame com os pés em (38,67) de um palco 96x72 recortado em (30,2)). Sorriso leve, luva no meio da foto."}
	return {"sprites": sp, "by_data_id_actions": {"ground_to_sit": OPP + "_ground_to_sit", "ko_sit_look": OPP + "_ko_sit_look",
		"sit_reach": OPP + "_sit_reach", "rise_pulled": OPP + "_rise_pulled", "handclasp": OPP + "_handclasp"},
		"_nota": "Fase 11b (Artista de Personagens): poses novas do fim. NÃO estão no manifest: o Programador/UI registra. by_data_id_actions = acrescentar em by_data_id.opp_final_john.actions (ou equivalente). Gerador: tools/art/make_sprites_fase11b_poses.gd."}

# ================================================================ discípulo montado (mockups): camadas + look
func disc_map(look: Dictionary) -> Dictionary:
	var pal: Dictionary = M.by_data_id.disciple_palette
	var r := {}
	for campo in ["skin", "hair_color", "shorts_color", "top_color", "headband_color"]:
		_apply(r, pal.keys.get(campo, {}), pal.options.get(campo, []), str(look.get(campo, pal.default.get(campo, ""))))
	_apply(r, pal.keys.get("socks", {}), pal.options.get("socks", []), str(look.get("shorts_color", "")))
	var lugar := "chest" if str(look.get("top", "none")) != "none" else "leg"
	var src: Dictionary = pal.school_symbol_source[lugar]
	var sid := str(src.map.get(str(look.get(src.field, "")), "blue"))
	_apply(r, pal.keys.get("school_symbol", {}), pal.options.get("school_symbol", []), sid)
	return r

func _apply(r: Dictionary, ks: Dictionary, lista: Array, id: String) -> void:
	for o in lista:
		if str(o.get("id", "")) != id:
			continue
		var ramp: Dictionary = o.get("ramp", {})
		for slot in ramp:
			if ks.has(slot):
				r[str(ks[slot]).trim_prefix("#").to_lower()] = Color(str(ramp[slot]))

func recolor(img: Image, m: Dictionary) -> Image:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var k := c.to_html(false).to_lower()
			if m.has(k):
				var n: Color = m[k]
				img.set_pixel(x, y, Color(n.r, n.g, n.b, 1.0))
	return img

func lfr(path: String, w: int, h: int, i: int) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	return im.get_region(Rect2i(i * w, 0, w, h))

func bl(d: Image, s: Image, x := 0, y := 0) -> void:
	if s != null:
		d.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

## Quadro i da folha em camadas, montado com o look (ordem e máscara de by_data_id.disciple_palette.compose).
func disc_layered(base: String, suf: String, i: int, look: Dictionary, w := FW, h := FH) -> Image:
	var d := OUT + "assets/sprites/disciple/" + base
	var m := disc_map(look)
	var body := lfr(d + suf + "_disc_body.png", w, h, i)
	var top := str(look.get("top", "none"))
	if top != "none":
		bl(body, lfr(d + "_disc_top_" + top + ".png", w, h, i))
	if str(look.get("socks", "none")) == "on":
		bl(body, lfr(d + "_disc_socks.png", w, h, i))
	var place := "chest" if top != "none" else "leg"
	var sp := d + suf + "_disc_symbol_" + place + ".png"
	if not FileAccess.file_exists(sp):
		sp = d + "_disc_symbol_" + place + ".png"
	bl(body, lfr(sp, w, h, i))
	var out: Image = body.duplicate()
	bl(out, lfr(d + "_disc_head_" + str(look.get("hair_style", "short")) + ".png", w, h, i))
	if str(look.get("headband", "none")) != "none":
		bl(out, lfr(d + "_disc_band.png", w, h, i))
	var mask := lfr(d + "_disc_front.png", w, h, i)
	for y in h:
		for x in w:
			if mask.get_pixel(x, y).a > 0.5 and body.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, body.get_pixel(x, y))
	return recolor(out, m)

# ================================================================ provisórias da amostra (só para o antes/depois)
func old_disc_pull() -> Dictionary:
	return fpose({"hip": V(-3, -36), "top": V(-5, -59), "head": V(-2, -69), "toef": V(14, -1), "toeb": V(-9, -1),
		"hf": V(19, -46), "gkf": "side", "hb": V(-3, -41), "gkb": "down", "face": "normal"})
func old_john_rise() -> Dictionary:
	return aged({"hip": V(-4, -25), "top": V(5, -46), "head": V(10, -55), "toef": V(13, -1), "toeb": V(-9, -1),
		"hf": V(29, -45), "gkf": "side", "hb": V(8, -29), "gkb": "down", "face": "normal", "kf": V(1.0, -0.2)})
func old_disc_clasp() -> Dictionary:
	return fpose({"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "toef": V(13, -1), "toeb": V(-5, -1),
		"hf": V(22, -50), "gkf": "side", "hb": V(-1, -40), "gkb": "down", "face": "normal"})
func old_john_clasp() -> Dictionary:
	return aged(fpose({"hip": V(0, -37), "top": V(1, -61), "head": V(4, -71), "toef": V(13, -1), "toeb": V(-5, -1),
		"hf": V(26, -51), "gkf": "side", "hb": V(-1, -40), "gkb": "down", "face": "smile"}))
func old_john_room() -> Dictionary:
	return {"hip": V(0, -30), "top": V(1, -49), "head": V(1, -56), "sl": V(-7, -46), "sr": V(8, -46),
		"hl": V(-1, -45), "pl": V(-0.3, 1), "hr": V(10, -47), "pr": V(0.1, 1), "toel": V(-3, 0), "toer": V(11, 0), "face": "normal"}

# ================================================================ prancha
var arena: Image
var dojo: Image
const LOOK_A := {"skin": "skin_4", "hair_color": "black", "hair_style": "buzz", "shorts_color": "purple", "top": "tank",
	"top_color": "white", "headband": "band", "headband_color": "red", "socks": "on"}
const LOOK_B := {"skin": "skin_1", "hair_color": "copper", "hair_style": "bun", "shorts_color": "black", "top": "tee",
	"top_color": "yellow", "headband": "none", "headband_color": "red", "socks": "none"}

func ld(rel: String) -> Image:
	var im := Image.load_from_file(ROOT + rel)
	im.convert(Image.FORMAT_RGBA8)
	return im

func arena_base() -> Image:
	var bg := ld("assets/sprites/dojo/arena/arena_dojo_bg.png")
	bl(bg, ld("assets/sprites/dojo/arena/final_door_pencil.png").get_region(Rect2i(2 * 112, 0, 112, 150)), 370, 150)
	bl(bg, ld("assets/sprites/garage/lamp.png").get_region(Rect2i(0, 0, 29, 48)), 320 - 14, 62)
	bl(bg, ld("assets/sprites/dojo/arena/arena_dojo_sign.png"), 300, 244)
	return bg

## Cena na arena: discípulo (montado com o look) em dx, John em 346. jf = quadro do John (já virado à esquerda).
func scene(df: Image, dx: int, jf: Image) -> Image:
	var im: Image = arena.duplicate()
	put_fighter(im, jf, Vector2i(JOHN_X, FLOOR_Y))
	put_fighter(im, df, Vector2i(dx, FLOOR_Y))
	return im

func label(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func put(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	box(dst, x, y, src.get_width(), src.get_height())

func up(src: Image, k: int) -> Image:
	return P.scaled(src, k)

func jf(id: String, i: int) -> Image:
	return SHEETS[OPP + "_" + id].frames[i]

func old_sheet_frame(act: String, i: int) -> Image:
	var im := ld("assets/sprites/opponents/opp_john_old/opp_john_old_%s.png" % act)
	return im.get_region(Rect2i(i * FW, 0, FW, FH))

func prancha() -> void:
	arena = arena_base()
	dojo = ld("docs/arte/mockups/fase10f_dojo_final.png")
	var W := 1500
	var H := 3400
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11B - POSES DO FIM (ARTISTA DE PERSONAGENS). DEFINITIVAS NO ESPIRITO DA AMOSTRA APROVADA", 16, 10, "white", 2, "ink")
	label(img, "JOHN VELHO V2 E CORPO DO DISCIPULO IGUAIS (APROVADOS). DISCIPULO EM X=304 (296 + PASSO DE 8 PX), JOHN NAS MARCAS X=346. AS LUVAS SE ENCOSTAM (CENTROS A 7 PX).", 16, 32, "g3")
	# ---- 1) a sequência V1..V5 (look A), 2x
	var y := 52
	label(img, "1. A SEQUENCIA NA ARENA DO DOJO (LOOK A, LUVA VELHA), 2X: V1 / V2 / V3 PEGA / V3 PUXA 0-3 / V4 SORRI / V5 FALA E ACENA", 16, y, "y1")
	var dA := func(base: String, i: int) -> Image: return disc_layered(base, "", i, LOOK_A)
	var seq := [
		["V1", scene(dA.call("fight_player_guard_down", 0), DISC_X0, old_sheet_frame("ko_sit_hold", 0))],
		["V2", scene(dA.call("fight_player_offer_hand", 1), DISC_X, jf("ko_sit_look", 0))],
		["V3 PEGA", scene(dA.call("fight_player_offer_hand", 1), DISC_X, jf("sit_reach", 1))],
		["PUXA 0", scene(dA.call("fight_player_pull_up", 0), DISC_X, jf("rise_pulled", 0))],
		["PUXA 1", scene(dA.call("fight_player_pull_up", 1), DISC_X, jf("rise_pulled", 1))],
		["PUXA 2", scene(dA.call("fight_player_pull_up", 2), DISC_X, jf("rise_pulled", 2))],
		["V4 SMILE", scene(dA.call("fight_player_handclasp", 0), DISC_X, jf("handclasp", 1))],
		["V5 NOD", scene(dA.call("fight_player_handclasp", 1), DISC_X, jf("handclasp", 2))],
	]
	var zr := Rect2i(262, 228, 120, 94)
	for n in seq.size():
		var cx := 16 + (n % 4) * 368
		var cy := y + 14 + (n / 4) * 300
		label(img, str(seq[n][0]), cx, cy, "cream")
		put(img, up((seq[n][1] as Image).get_region(zr), 3), cx, cy + 10)
	# ---- 2) antes/depois (amostra provisória x definitivo), 3x
	y = 680
	label(img, "2. ANTES (POSES PROVISORIAS DA AMOSTRA) / DEPOIS (DEFINITIVAS), 3X E 1X", 16, y, "y1")
	var dbA := disc_build(P, "")
	var mA := disc_map(LOOK_A)
	var kd := disc_build(K, "")
	var prov3: Image = arena.duplicate()
	var pj: Image = P.fight_frame(jb, old_john_rise(), "prov john", Vector2i(FW, FH), GPIV)
	pj.flip_x()
	put_fighter(prov3, pj, Vector2i(JOHN_X, FLOOR_Y))
	put_fighter(prov3, recolor(K.fight_frame(kd, old_disc_pull(), "prov disc"), mA), Vector2i(DISC_X0, FLOOR_Y))
	var prov5: Image = arena.duplicate()
	var pj5: Image = P.fight_frame(jb, old_john_clasp(), "prov john5", Vector2i(FW, FH), GPIV)
	pj5.flip_x()
	put_fighter(prov5, recolor(K.fight_frame(kd, old_disc_clasp(), "prov disc5"), mA), Vector2i(DISC_X0, FLOOR_Y))
	put_fighter(prov5, pj5, Vector2i(JOHN_X, FLOOR_Y))
	var zr2 := Rect2i(256, 222, 132, 100)
	label(img, "V3 ANTES", 16, y + 14, "g3")
	put(img, up(prov3.get_region(zr2), 3), 16, y + 24)
	label(img, "V3 DEPOIS (PUXA 1)", 420, y + 14, "g3")
	put(img, up((seq[4][1] as Image).get_region(zr2), 3), 420, y + 24)
	label(img, "V5 ANTES", 824, y + 14, "g3")
	put(img, up(prov5.get_region(zr2), 3), 824, y + 24)
	var y2 := y + 24 + 300 + 14
	label(img, "V5 DEPOIS", 824, y2, "g3")
	put(img, up((seq[7][1] as Image).get_region(zr2), 3), 824, y2 + 10)
	label(img, "1X (JANELA DA CENA)", 16, y2, "g3")
	put(img, prov5.get_region(Rect2i(200, 180, 240, 144)), 16, y2 + 10)
	put(img, (seq[7][1] as Image).get_region(Rect2i(200, 180, 240, 144)), 270, y2 + 10)
	put(img, (seq[4][1] as Image).get_region(Rect2i(200, 180, 240, 144)), 524, y2 + 10)
	# ---- 3) todas as folhas de luta, 1x no chão da arena
	y = 1360
	label(img, "3. FOLHAS DE LUTA 1X (JOHN: OPP_JOHN_OLD_*, VIRADO A ESQUERDA / DISCIPULO: FIGHT_PLAYER_*, LOOK A E LOOK B COM LUVAS DIFERENTES)", 16, y, "y1")
	var tile := func(fr: Image, flip_side: bool) -> Image:
		var t: Image = arena.get_region(Rect2i((JOHN_X if flip_side else DISC_X) - 50, FLOOR_Y - 98, 100, 104))
		t.blend_rect(fr, Rect2i(6, 0, 100, 104), Vector2i.ZERO)
		return t
	var rows := []
	for id in ORDER:
		rows.append([id, SHEETS[id].frames, true])
	for base in DISC_FIGHT:
		var fa := []
		var fb := []
		for i in (DISC_FIGHT[base] as Array).size():
			fa.append(disc_layered(base, "", i, LOOK_A))
			fb.append(disc_layered(base, "_glove_l4", i, LOOK_B))
		rows.append([base + " (A, VELHA)", fa, false])
		rows.append([base + " (B, COMPETICAO)", fb, false])
	var col := 0
	var ry := y + 14
	var rx := 16
	for r in rows:
		var n: int = (r[1] as Array).size()
		var wneed := n * 102
		if rx + wneed > W - 16:
			rx = 16
			ry += 128
		label(img, (r[0] as String).to_upper(), rx, ry, "cream")
		for i in n:
			put(img, tile.call(r[1][i], r[2]), rx + i * 102, ry + 10)
		rx += maxi(wneed, (r[0] as String).length() * 6 + 10) + 24
		col += 1
	# ---- 4) sala: John velho na esteirinha (1x no dojo, 3x) + gesto do discípulo (camadas, 5 luvas)
	y = ry + 140
	label(img, "4. SALA DO DOJO: JOHN VELHO NA ESTEIRINHA (48X72, PIVO (22,67) EM (107,248)), 1X E 3X. IDLE / TRAIN (2 = CONTATO) / GESTO / LOOK / READY", 16, y, "y1")
	var rx2 := 16
	var ry2 := y + 14
	for id in ["john_old_room_idle", "john_old_room_train", "john_old_room_gesture_short", "john_old_room_look", "john_old_room_ready"]:
		var frs: Array = room_john[id][0]
		if rx2 + frs.size() * 124 > W - 16:
			rx2 = 16
			ry2 += 172
		label(img, id.trim_prefix("john_old_room_").to_upper(), rx2, ry2, "cream")
		for i in frs.size():
			var t: Image = dojo.get_region(Rect2i(ROOM_FEET.x - 30, ROOM_FEET.y - 70, 60, 76))
			put_room(t, frs[i], Vector2i(30, 70), false)
			put(img, up(t, 2), rx2 + i * 124, ry2 + 10)
		rx2 += frs.size() * 124 + 20
	y = ry2 + 172
	label(img, "ANTES (AMOSTRA) / DEPOIS: TRAIN 0 E 2 (CONTATO NA AMARRA DO POSTE), 3X", 16, y, "g3")
	var tA: Image = dojo.get_region(Rect2i(ROOM_FEET.x - 30, ROOM_FEET.y - 70, 60, 76))
	put_room(tA, P.garage_frame(jb, old_john_room(), "prov sala"), Vector2i(30, 70), false)
	put(img, up(tA, 3), 16, y + 10)
	for k in 2:
		var t2: Image = dojo.get_region(Rect2i(ROOM_FEET.x - 30, ROOM_FEET.y - 70, 60, 76))
		put_room(t2, room_john["john_old_room_train"][0][k * 2], Vector2i(30, 70), false)
		put(img, up(t2, 3), 210 + k * 194, y + 10)
	# gesto do discípulo em camadas, 5 luvas (look A e B)
	var gx := 620
	label(img, "FIGHTER_GESTURE_SHORT<LUVA>_DISC (CAMADAS): 1o E 2o TOQUE, 5 LUVAS, LOOK A / LOOK B, 2X", gx, y, "g3")
	var gi := 0
	for suf in GLOVES:
		for lk in [LOOK_A, LOOK_B]:
			var g: Image = disc_layered("fighter_gesture_short", suf, 1, lk, RW, RH)
			var t3: Image = L.blank(RW, RH)
			L.R(t3, 0, 0, RW, RH, "cream")
			bl(t3, g)
			put(img, up(t3, 2), gx + (gi % 8) * 100, y + 10 + (gi / 8) * 150)
			gi += 1
	# ---- 5) foto
	y = y + 10 + 2 * 150 + 20
	label(img, "5. FOTO: FINAL_PHOTO_JOHN (MIOLO 34X22), 1X E 6X; NA FOTO DA AMOSTRA (LOOK A), 4X", 16, y, "y1")
	var pb: Image = L.blank(34, 22)
	L.R(pb, 0, 0, 34, 22, "cream")
	bl(pb, photo_john)
	put(img, pb, 16, y + 14)
	put(img, up(pb, 6), 60, y + 14)
	put(img, up(final_photo(LOOK_A), 4), 290, y + 14)
	put(img, up(final_photo(LOOK_B), 4), 460, y + 14)
	DirAccess.make_dir_recursive_absolute(OUT + "docs/arte/mockups")
	img.crop(W, mini(H, y + 14 + 140))
	img.save_png(OUT + "docs/arte/mockups/fase11b_poses.png")

## A foto como na amostra (fundo de papel, poça amarela, moldura), com o busto novo do John e o discípulo da amostra.
const DISC_SMILE_SIDE := {11: "...SSsssssxs..", 12: "....SSssxxs..."}
func final_photo(look: Dictionary) -> Image:
	var o: Dictionary = K.identidade("disc")
	var cut := str(look.get("hair_style", "short"))
	var co: Dictionary = K.cut_opts(cut)
	o.merge(co, true)
	if str(look.get("headband", "none")) != "none":
		o["disc_band"] = true
	var top := str(look.get("top", "none"))
	o["top"] = {"none": "none", "tank": "tank", "tee": "tshirt"}.get(top, "none")
	if str(look.get("socks", "none")) != "none":
		o["sock_on"] = true
	o["school_symbol"] = "chest" if top != "none" else "leg"
	var db: Dictionary = K.build(o)
	var d: Image = recolor(K.garage_frame(db, {"hip": V(0, -31), "top": V(1, -50), "head": V(2, -57), "face": "joy",
		"sl": V(-7, -47), "sr": V(8, -47), "hl": V(-8, -37), "gkl": "down", "hr": V(10, -46), "gkr": "side", "pr": V(0.2, 1),
		"toel": V(-1, 0), "toer": V(10, 0)}, "foto disc"), disc_map(look))
	var iw := 34
	var ih := 22
	var mi: Image = L.blank(iw, ih)
	L.R(mi, 0, 0, iw, ih, "cream")
	for yy in ih:
		for xx in iw:
			var dd := Vector2((xx - iw / 2) / 1.25, (yy - 2) / 1.0).length()
			if dd < 9.0 and (xx + yy) % 2 == 0:
				mi.set_pixel(xx, yy, L.col("y2"))
	var stage: Image = L.blank(96, 72)
	put_room(stage, d, Vector2i(38, 67), false)
	bl(mi, stage.get_region(Rect2i(30, 2, iw, ih)))
	bl(mi, photo_john)
	var im: Image = L.blank(38, 26)
	L.R(im, 0, 0, 38, 26, "br2")
	L.R(im, 0, 0, 38, 1, "br3"); L.R(im, 0, 0, 1, 26, "br3")
	L.R(im, 0, 25, 38, 1, "br1"); L.R(im, 37, 0, 1, 26, "br1")
	L.R(im, 1, 1, 36, 24, "cream")
	bl(im, mi, 2, 2)
	return im

# ================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ROOT = args[0].trim_suffix("/") + "/"
	OUT = ROOT
	if args.size() > 1:
		OUT = args[1].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	K = make_key_lib(base)
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	jb = v2_build()
	build_all()
	for l in P.log_lines + K.log_lines:
		if "fora" in l or "AVISO" in l:
			report.append(l)
	# gravar
	var od := OUT + "assets/sprites/opponents/%s/" % OPP
	var fd := OUT + "assets/sprites/fight/"
	var cd := OUT + "assets/sprites/characters/"
	for d in [od, fd, cd, OUT + "tools/art"]:
		DirAccess.make_dir_recursive_absolute(d)
	for id in ORDER:
		P.strip(SHEETS[id].frames).save_png(od + id + ".png")
	for k in disc_fixed:
		var dir := cd if (k as String).begins_with("fighter_") else fd
		P.strip(disc_fixed[k]).save_png(dir + k + "_disc.png")
	for id in room_john:
		P.strip(room_john[id][0]).save_png(cd + id + ".png")
	photo_john.save_png(cd + "final_photo_john.png")
	var f := FileAccess.open(OUT + "tools/art/fase11b_poses_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entries(), "\t"))
	f.close()
	prancha()
	for r in report:
		print(r)
	print("stats camadas: ", K.variants_stats)
	print("ok: %d folhas do John (luta), %d do discípulo (x5 luvas), %d do John (sala), foto" % [ORDER.size(), DISC_FIGHT.size() + 1, room_john.size()])
	quit()
