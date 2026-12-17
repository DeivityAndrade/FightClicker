extends SceneTree
## Fase 11a (Artista de Personagens): FOLHA COMPLETA do JOHN BULLET MAIS VELHO (adversário da ÚLTIMA LUTA).
## Corpo, cabeça (cabelo, barba, rosto), luva remendada e postura = amostra v2 APROVADA (make_amostra_fase11_john_v2.gd):
## as constantes V2_HEAD_SIDE / PATCH, v2_build() e aged() são cópia fiel de lá. Aqui só entram rostos NOVOS (dor, cansado,
## olhar para baixo, K.O.) e as poses de cada folha (storyboard docs/fases/fase11a-storyboard.md §4–§6 e §9.1).
## Quadro 112x104, pivô (56,98), virado para a ESQUERDA (desenha virado à direita no pivô 55 e espelha, como os adversários
## de make_sprites_elenco.gd). Mãos por quadro = alvo do IK (comprimento do braço constante).
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase11_john_velho.gd -- <repo> [<saida>]
## Grava em <saida> (padrão = <repo>): assets/sprites/opponents/opp_john_old/opp_john_old_<ação>.png,
## assets/sprites/opponents/portrait_opp_john_old(_silhouette).png, tools/art/fase11_john_sprites.json (entradas prontas
## para o manifest) e docs/arte/mockups/fase11_john_folha.png. Só cores da paleta, sem modulate. Nada no manifest.

var ROOT := "E:/Fightclicker/"
var OUT := ""
var L
var P
var M: Dictionary

const FW := 112
const FH := 104
const PIV := Vector2(56, 98)        # pivô no arquivo (virado à esquerda)
const GPIV := Vector2(55, 98)       # pivô no desenho (virado à direita; o espelho leva 55 -> 56)
const OPP := "opp_john_old"
const HEAD_ANCHOR := [-5, -79]      # rabicho do balão (o do jovem é (5,-80); a cabeça do velho fica 1 px abaixo)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ cabeça v2 (APROVADA, não mexe)
## G = grisalho forte (g2), J = fio claro (g3, salpicado), H/h = topo g0/g1, Z = barba g1, Y = luz da barba g2.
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
## normal / bite / smile = os da amostra aprovada. NOVOS (só trocam olho, sobrancelha e boca; cabelo e barba iguais):
##  pain  = sobrancelha franzida, olho espremido, boca aberta na barba;   tired = sobrancelha caída, boca aberta (respira);
##  down  = olho 1 linha abaixo, pálpebra (olhar para baixo, R8);         ko = olho quase fechado, boca entreaberta (queda);
##  sit   = sentado no K.O.: olho ABERTO, sobrancelha caída, boca fechada (digno, sem X).
const V2_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GGJGGHSsSbbl..", 7: "GJGEEsSbbxsl..", 12: "...SZZYZxWWx..", 13: "....SZYZZxx..."},
	"smile": {7: "GJGEEsSSsxsl..", 12: "...SZZYZsZxs..", 13: "....SZYZxxs..."},
	"pain": {6: "GGJGGHSsbbSl..", 7: "GJGEEsSbxxsl..", 12: "...SZZYZxxZs..", 13: "....SZYZZxs..."},
	"tired": {6: "GGJGGHSSsbbl..", 12: "...SZZYZsxZs..", 13: "....SZYZZxs..."},
	"down": {6: "GGJGGHSsbbbl..", 7: "GJGEEsSSsSsl..", 8: "GGJEsEsssesl.."},
	"ko": {6: "GGJGGHSSsbbl..", 7: "GJGEEsSSxxsl..", 12: "...SZZYZsxZs.."},
	"sit": {6: "GGJGGHSSsbbl..", 12: "...SZZYZsZZs.."},
}

## Remendo do 2º par: nos nós dos dedos, por orientação (i, j, chave). t = g3, T = cream.
const PATCH := {
	"up": [[5, 2, "t"], [6, 2, "T"], [5, 3, "t"], [6, 3, "T"], [7, 3, "t"]],
	"diag": [[6, 2, "t"], [7, 2, "T"], [6, 3, "t"], [7, 3, "T"], [8, 3, "t"]],
	"side": [[8, 3, "t"], [9, 3, "T"], [8, 4, "t"], [9, 4, "T"], [8, 5, "t"]],
	"diagdown": [[6, 4, "t"], [7, 4, "T"], [6, 5, "t"], [7, 5, "T"], [6, 6, "t"]],
	"down": [[5, 7, "t"], [6, 7, "T"], [5, 8, "t"], [6, 8, "T"], [7, 8, "t"]],
}

func patched_gloves(b: Dictionary) -> void:
	for k in P.GLOVES_MAPS:
		var rows: Array = P.glove_rows(k, "old")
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
		"head_legend_extra": {"P": "white", "W": "white", "G": "g2", "J": "g3", "Z": "g1", "Y": "g2"},
		"shoulder": 1.10, "hip_w": 1.14, "belly": 1.6,
		"arm_r": [3.4, 2.5, 2.6, 1.8], "leg_r": [4.6, 3.3, 2.9, 1.7]}, true)
	var b: Dictionary = P.build(o)
	patched_gloves(b)
	return b

## Postura do mais velho sobre uma pose do jovem: base mais larga, quadril/ombros/cabeça 1 px abaixo. Mãos iguais.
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

# ================================================================ poses (virado à DIREITA, relativas ao pivô)
func fpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1)}
	for k in o:
		p[k] = o[k]
	return p

func mhands(id: String, i: int) -> Array:
	var h: Dictionary = M.sprites[id].hands[i]
	return [V(h.hand_front[0], h.hand_front[1]), V(h.hand_back[0], h.hand_back[1])]

## pose do jovem (make_sprites_jogador.gd) + mãos do manifest, já com a postura do velho
func from_player(id: String, i: int, base: Dictionary, extra := {}) -> Dictionary:
	var p := fpose(base)
	var hh := mhands(id, i)
	p["hf"] = hh[0]; p["hb"] = hh[1]
	p.merge(extra, true)
	return aged(p)

## ombros como o rig calcula (para pendurar os braços pelo peso)
func shoulders(p: Dictionary) -> Array:
	var dn: Vector2 = (p.top - p.hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	return [p.top + fr * 2.0 - dn * 3.0, p.top - fr * 2.0 - dn * 2.0]

## braços caídos: a luva pende quase reta do ombro (braço 12+13; cotovelo levemente para trás), sw = balanço do passo
func hang(p: Dictionary, swf := 0.0, swb := 0.0) -> Dictionary:
	var sh := shoulders(p)
	p["hf"] = (sh[0] as Vector2) + V(2.0 + swf, 22.5)
	p["hb"] = (sh[1] as Vector2) + V(0.5 + swb, 22.5)
	p["pf"] = V(-1, 0.25)
	p["pb"] = V(-1, 0.25)
	p["gkf"] = "down"
	p["gkb"] = "down"
	return p

var GUARDA := [{"head": V(5, -71)}, {"top": V(2, -62), "head": V(5, -72)},
	{"hip": V(0, -36), "top": V(2, -60), "head": V(5, -70)}, {"hip": V(0, -36), "top": V(2, -61), "head": V(5, -71)}]

func stand_low(breath: int, face := "normal", dhead := Vector2.ZERO) -> Dictionary:
	var p := aged(fpose({"head": V(5, -71) + dhead, "face": face}))
	if breath == 1:
		p["top"] = p.top + V(0, -1)
		p["head"] = p.head + V(0, -1)
	return hang(p)

## Gesto "fecho e dois toques" (as poses de make_sprites_fase6a.gd, fight_gesture, iguais à amostra aprovada).
func gesture_pose(i: int, b: Dictionary) -> Dictionary:
	var base := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1), "head": V(5, -71)}
	var q := [
		{"hf": V(16, -59), "hb": V(12, -61)},
		{"head": V(6, -70), "face": "bite", "hf": V(18, -70), "hb": V(11, -57), "pf": V(0.3, 1.0), "gkf": "up", "strap": 2},
		{"head": V(5, -70), "face": "bite", "top": V(2, -60), "hf": V(19, -68), "hb": V(11, -57), "pf": V(0.3, 1.0), "gkf": "up", "strap": 3},
		{"hf": V(18, -62), "hb": V(11, -57)},
		{"hf": V(20, -65), "hb": V(15, -52), "far_glove_front": true},
		{"hf": V(17, -59), "hb": V(15, -52), "far_glove_front": true, "tap": true},
		{"hf": V(19, -62), "hb": V(15, -52), "far_glove_front": true},
		{"hf": V(17, -59), "hb": V(15, -52), "far_glove_front": true, "tap": true},
	]
	var p := base.duplicate()
	p.merge(q[i], true)
	var n: int = p.get("strap", 0)
	p.erase("strap")
	p.erase("tap")
	if n > 0:
		var mo: Vector2 = P.mouth_offset(b, "side")
		p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
			var tooth: Vector2 = (ctx.hd + mo + V(2, 0)).round()
			var cuff: Vector2 = (ctx.hf + V(-4, 4)).round()
			lib.strap_tip(b, tooth, cuff, n)
	return aged(p)

## Passa por baixo da porta (R6): a porta emperrou 62 px acima dos pés; ele dobra quadril e joelhos, a cabeça desce a
## ~-62 e volta. Os pés ficam no lugar (a tela anda com ele só no walk).
func duck_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(0, -35), "top": V(4, -58), "head": V(8, -68), "face": "normal"},
		{"hip": V(-1, -30), "top": V(8, -50), "head": V(14, -58), "face": "down", "shoeb": "ball"},
		{"hip": V(0, -28), "top": V(11, -46), "head": V(17, -53), "face": "down", "shoeb": "ball"},
		{"hip": V(0, -32), "top": V(8, -54), "head": V(13, -63), "face": "normal", "shoeb": "ball"},
		{"hip": V(0, -36), "top": V(3, -60), "head": V(6, -70), "face": "normal"},
	][i]
	var p := fpose({"toef": V(16, -1), "toeb": V(-6, -1)})
	p.merge(k, true)
	var dn: Vector2 = (p.top - p.hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	p["kf"] = fr * 1.0 - dn * 0.1
	p["kb"] = fr * 1.0 - dn * 0.1
	return hang(p, 1.0 if i in [1, 2] else 0.0, 1.0 if i in [1, 2] else 0.0)

## Andar (R6, 48 px/s): 4 quadros a 6 fps = 8 px por quadro; o pé de apoio recua 8 px por quadro (sem patinar).
## 0 contato (frente avança), 1 passagem (sobe 1 px), 2 contato do outro pé, 3 passagem.
func walk_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(2, -36), "top": V(4, -60), "head": V(7, -70), "toef": V(12, -1), "toeb": V(-5, -1), "shoeb": "ball", "sw": [-2.0, 2.0]},
		{"hip": V(2, -37), "top": V(4, -61), "head": V(7, -71), "toef": V(4, -1), "toeb": V(5, -4), "shoeb": "ball", "sw": [0.0, 0.0]},
		{"hip": V(2, -36), "top": V(4, -60), "head": V(7, -70), "toef": V(-4, -1), "toeb": V(12, -1), "shoef": "ball", "sw": [2.0, -2.0]},
		{"hip": V(2, -37), "top": V(4, -61), "head": V(7, -71), "toef": V(5, -4), "toeb": V(4, -1), "shoef": "ball", "sw": [0.0, 0.0]},
	][i]
	var p := fpose()
	p.merge(k, true)
	var sw: Array = p.sw
	p.erase("sw")
	return hang(p, sw[0], sw[1])

## Carga do golpe forte (A3–A4): 0 o ombro de trás gira para trás e o queixo baixa, 1 o peso vai ao pé de trás,
## 2 antecipação (o braço de trás no ponto mais aberto, cotovelo alto).
func wind_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(-1, -37), "top": V(0, -61), "head": V(4, -70), "tw": -0.8, "face": "bite",
			"sb": V(-3, -59), "hb": V(4, -63), "hf": V(15, -60), "pb": V(-0.5, 1.0)},
		{"hip": V(-2, -36), "top": V(-3, -60), "head": V(2, -68), "tw": -1.4, "face": "bite",
			"sb": V(-6, -58), "hb": V(-5, -64), "hf": V(13, -62), "pb": V(-0.3, 1.0), "kb": V(1.0, 0.3)},
		{"hip": V(-3, -35), "top": V(-5, -59), "head": V(0, -67), "tw": -1.8, "face": "bite",
			"sb": V(-8, -58), "hb": V(-19, -60), "hf": V(12, -62), "pb": V(0.0, -1.0), "gkb": "side", "kb": V(1.0, 0.4)},
	][i]
	return aged(fpose(k))

## Gancho largo (H1–H3): a mão de TRÁS fecha em arco curvo à altura da cabeça (cotovelo alto, antebraço deitado);
## o pé de trás gira na ponta. 0 CONTATO, 1 o corpo segue o giro (passa do alvo).
func hook_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(3, -37), "top": V(8, -61), "head": V(11, -70), "tw": 2.4, "face": "bite", "shoeb": "ball",
			"sb": V(11, -60), "hb": V(33, -65), "pb": V(0.0, -1.0), "gkb": "side", "far_glove_front": true,
			"hf": V(14, -58), "sf": V(6, -58)},
		{"hip": V(4, -37), "top": V(10, -60), "head": V(13, -69), "tw": 2.6, "face": "bite", "shoeb": "ball",
			"sb": V(13, -59), "hb": V(31, -58), "pb": V(0.0, -1.0), "gkb": "side", "far_glove_front": true,
			"hf": V(14, -57), "sf": V(8, -57)},
	][i]
	return aged(fpose(k))

## Direto curto de trás (G4): compacto, sem arco. 0 carrega, 1 CONTATO, 2 segura, 3 volta.
func cross_pose(i: int) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(-1, -36), "top": V(0, -60), "head": V(3, -70), "tw": -0.4, "hf": V(15, -60), "hb": V(8, -62)},
		{"hip": V(2, -37), "top": V(6, -61), "head": V(9, -70), "tw": 1.6, "shoeb": "ball", "sb": V(9, -60), "sf": V(5, -58),
			"hf": V(14, -59), "hb": V(30, -62), "gkb": "side"},
		{"hip": V(2, -37), "top": V(5, -61), "head": V(8, -70), "tw": 1.2, "shoeb": "ball", "sb": V(8, -60), "sf": V(4, -58),
			"hf": V(14, -59), "hb": V(27, -62), "gkb": "side"},
		{"hip": V(0, -37), "top": V(3, -61), "head": V(6, -71), "tw": 0.3, "hf": V(16, -59), "hb": V(13, -61)},
	][i]
	return aged(fpose(k))

## K.O. sentado e digno (K2): 0 o golpe tira o peso, 1 os joelhos cedem, 2 desce apoiando a mão de trás,
## 3 SENTADO: uma mão no chão atrás, a outra no joelho, olhos abertos. K3 (hold) respira 1 px.
func ko_pose(i: int, breath := 0) -> Dictionary:
	var k: Dictionary = [
		{"hip": V(-1, -36), "top": V(-3, -60), "head": V(-1, -70), "face": "pain", "hf": V(8, -56), "hb": V(2, -58),
			"toef": V(16, -1), "toeb": V(-5, -1)},
		{"hip": V(-2, -29), "top": V(-3, -53), "head": V(0, -63), "face": "ko", "hf": V(10, -42), "hb": V(-4, -40),
			"toef": V(16, -1), "toeb": V(-4, -1), "shoeb": "ball", "kf": V(1, -0.2), "kb": V(1, -0.1)},
		{"hip": V(-4, -16), "top": V(-6, -40), "head": V(-3, -50), "face": "ko", "hf": V(10, -22), "hb": V(-14, -14),
			"toef": V(18, -1), "toeb": V(13, -1), "kf": V(0.5, -1), "kb": V(0.5, -1), "pb": V(-1, -0.3)},
		{"hip": V(-5, -7), "top": V(-9, -31), "head": V(-6, -41), "face": "sit", "hf": V(9, -17), "hb": V(-14, -5),
			"toef": V(23, -1), "toeb": V(18, -1), "kf": V(0.2, -1), "kb": V(0.2, -1), "pb": V(-1, -0.4), "pf": V(0.2, 1),
			"gkb": "down"},
	][i]
	var p := fpose(k)
	if breath == 1:
		p["top"] = p.top + V(0, -1)
		p["head"] = p.head + V(0, -1)
		p["hf"] = p.hf + V(0, 0)
	return p

# ================================================================ reações do rig comum (chão, clinch)
func suave(u: float, modo: String) -> float:
	match modo:
		"in":
			return u * u
		"out":
			return 1.0 - (1.0 - u) * (1.0 - u)
		"inout":
			return u * u * (3.0 - 2.0 * u)
	return u

func u_parte(lin: float, modo: String, lag: float) -> float:
	var l := lin
	if lag > 0.0:
		if modo == "out":
			l = clampf(lin * (1.0 + lag), 0.0, 1.0)
		else:
			l = clampf((lin - lag) / (1.0 - lag), 0.0, 1.0)
	return suave(l, modo)

## Cópia de make_golpes_jogador.gd/expandir (chaves -> quadros), sem os "hold".
func expandir(g: Dictionary) -> Array:
	var keys: Array = g.keys
	var n := int(g.n)
	var frames := []
	for i in n:
		var k0: Dictionary = keys[0]
		for kk in keys:
			if float(kk.at) <= float(i):
				k0 = kk
		var k1: Dictionary = k0
		for kk in keys:
			if float(kk.at) > float(k0.at):
				k1 = kk
				break
		var lin := 0.0
		if k1 != k0:
			lin = (float(i) - float(k0.at)) / (float(k1.at) - float(k0.at))
		var lags: Dictionary = g.get("lag", {})
		var q := {}
		for key in k0:
			if key in ["at", "ease", "hold"]:
				continue
			var a: Variant = k0[key]
			var bb: Variant = k1.get(key, a)
			var u := u_parte(lin, str(k1.get("ease", "inout")), float(lags.get(key, 0.0)))
			if a is Array and bb is Array and (a as Array).size() == 2:
				q[key] = V(lerpf(float(a[0]), float(bb[0]), u), lerpf(float(a[1]), float(bb[1]), u))
			elif (a is float or a is int) and (bb is float or bb is int):
				q[key] = lerpf(float(a), float(bb), u)
			else:
				q[key] = a
		frames.append(q)
	return frames

var REA := {}

func rea_poses(nome: String) -> Array:
	var out := []
	for q in expandir(REA[nome]):
		var p := fpose()
		for k in q:
			p[k] = q[k]
		p.erase("lock_x")
		var em_pe: bool = not bool(p.get("lying", false)) and (p.hip as Vector2).y <= -30.0
		if em_pe:
			p = aged(p)
		out.append(p)
	return out

# ================================================================ desenho
var b: Dictionary

func draw(p: Dictionary, tag: String) -> Image:
	return P.fight_frame(b, p, tag, Vector2i(FW, FH), GPIV)

func px_empty(im: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height() and im.get_pixel(x, y).a < 0.5

## Arco CURVO do gancho (J4): 2 px creme, só no vazio, de trás da cabeça até antes da luva; a cauda afina em g3.
func hook_arc(im: Image, a0: float, a1: float, c: Vector2, r: Vector2, thick: int) -> void:
	var steps := 90
	for s in steps + 1:
		var t := float(s) / float(steps)
		var ang := deg_to_rad(lerpf(a0, a1, t))
		var pt := GPIV + c + Vector2(cos(ang) * r.x, sin(ang) * r.y)
		var cor := "cream" if t > 0.35 else "g3"
		var th := thick if t > 0.35 else 1
		for d in th:
			var x := roundi(pt.x)
			var y := roundi(pt.y) + d
			if px_empty(im, x, y):
				im.set_pixel(x, y, L.col(cor))

## Poeira do pé de trás que gira (H1): três tufos claros no chão, atrás do calcanhar.
func dust(im: Image, heel: Vector2, big: bool) -> void:
	var pts := [[-3, -1, "cream"], [-4, -1, "g3"], [-5, -2, "cream"], [-6, -1, "g3"], [-4, -3, "g3"],
		[-8, -2, "cream"], [-9, -1, "g3"], [-9, -3, "g3"]]
	if not big:
		pts = [[-6, -2, "g3"], [-9, -3, "g3"], [-10, -1, "g3"]]
	for q in pts:
		var x := roundi(GPIV.x + heel.x + float(q[0]))
		var y := roundi(GPIV.y + heel.y + float(q[1]))
		if px_empty(im, x, y):
			im.set_pixel(x, y, L.col(q[2]))

func mir(v: Vector2) -> Array:
	return [-v.x, v.y]

## Gera uma folha: lista de poses -> quadros espelhados + mãos (espelhadas) para o manifest.
var SHEETS := {}     # ação -> {frames: [Image], hands: [...]}
var ORDER := []

func sheet(act: String, poses: Array, post := Callable()) -> void:
	var frames := []
	var hands := []
	for i in poses.size():
		var p: Dictionary = poses[i]
		var im := draw(p, "%s_%s[%d]" % [OPP, act, i])
		var hfp: Vector2 = GPIV + p.hf
		if P.ids[int(hfp.y) * FW + int(hfp.x)] != P.NEAR_GLOVE:
			report.append("AVISO %s[%d]: mão da frente %s fora da luva" % [act, i, str(p.hf)])
		if post.is_valid():
			post.call(im, i, p)
		check_bounds(im, act, i)
		im.flip_x()
		frames.append(im)
		hands.append({"hand_front": mir(p.hf), "hand_back": mir(p.hb)})
	SHEETS[act] = {"frames": frames, "hands": hands, "poses": poses}
	ORDER.append(act)

var report: Array = []

func check_bounds(im: Image, act: String, i: int) -> void:
	for x in im.get_width():
		if im.get_pixel(x, 0).a > 0.0:
			report.append("AVISO %s[%d]: encosta na borda de cima" % [act, i])
			return
	for y in im.get_height():
		if im.get_pixel(0, y).a > 0.0 or im.get_pixel(im.get_width() - 1, y).a > 0.0:
			report.append("AVISO %s[%d]: encosta na borda lateral" % [act, i])
			return

func build_all() -> void:
	# --- cena (R3–R9)
	sheet("stand_arms_low", [stand_low(0), stand_low(1)])
	var gs := []
	for i in 8:
		gs.append(gesture_pose(i, b))
	sheet("gesture_slow", gs)
	sheet("gesture_short", [gs[4], gs[5], gs[6], gs[7]])
	var du := []
	for i in 5:
		du.append(duck_pose(i))
	sheet("duck_under", du)
	var wk := []
	for i in 4:
		wk.append(walk_pose(i))
	sheet("walk", wk)
	sheet("look_emblem", [stand_low(0, "down"), stand_low(1, "down")])
	sheet("look_gloves", [stand_low(0, "down", V(1, 1)), stand_low(1, "down", V(1, 1))])
	# --- guarda (G1, R9)
	sheet("guard", [from_player("fight_player_idle", 0, GUARDA[0]), from_player("fight_player_idle", 2, GUARDA[2])])
	sheet("guard_smile", [from_player("fight_player_idle", 0, GUARDA[0], {"face": "smile"})])
	# --- luta de sempre (G2–G4)
	sheet("hit", [from_player("fight_player_hit", 0, {"hip": V(-1, -37), "top": V(-3, -60), "head": V(-2, -69), "face": "pain"})])
	var dg := [{"hip": V(-1, -36), "top": V(-3, -59)}, {"hip": V(-3, -33), "top": V(-8, -55)},
		{"hip": V(-3, -34), "top": V(-7, -56)}, {"hip": V(-1, -36), "top": V(0, -60)}]
	var dl := []
	for i in 4:
		dl.append(from_player("fight_player_dodge", i, dg[i]))
	sheet("dodge", dl)
	var bk := [{"head": V(5, -70), "far_glove_front": true}, {"hip": V(-2, -37), "top": V(0, -61), "head": V(3, -70), "far_glove_front": true},
		{"hip": V(-1, -37), "top": V(1, -61), "head": V(4, -70), "far_glove_front": true}]
	var bl := []
	for i in 3:
		bl.append(from_player("fight_player_block", i, bk[i]))
	sheet("block", bl)
	var jb := [{"hip": V(0, -36), "top": V(1, -61), "head": V(4, -71), "sf": V(3, -58), "sb": V(-1, -59), "gkf": "up"},
		{"hip": V(1, -37), "top": V(5, -61), "head": V(7, -70), "sf": V(6.5, -60), "sb": V(2, -59), "shoeb": "ball", "tw": 1.2, "gkf": "side"},
		{"hip": V(1, -37), "top": V(3, -61), "head": V(5, -71), "sf": V(4, -58.5), "sb": V(1, -59), "shoeb": "ball", "tw": 0.4, "pf": V(-0.6, 1.0), "gkf": "side"},
		{"top": V(3, -61), "head": V(5, -71), "sf": V(5, -58), "sb": V(0, -59)}]
	var jl := []
	for i in 4:
		jl.append(from_player("fight_player_jab", i, jb[i]))
	sheet("jab", jl)
	var cr := []
	for i in 4:
		cr.append(cross_pose(i))
	sheet("cross_short", cr)
	var tr := [{"hip": V(0, -36), "top": V(3, -59), "head": V(7, -68), "face": "tired"}, {"hip": V(0, -35), "top": V(3, -58), "head": V(7, -67), "face": "tired"},
		{"hip": V(0, -35), "top": V(3, -58), "head": V(7, -66), "face": "tired"}, {"hip": V(0, -36), "top": V(3, -59), "head": V(7, -67), "face": "tired"}]
	var tl := []
	for i in 4:
		tl.append(from_player("fight_player_tired", i, tr[i]))
	sheet("tired", tl)
	# --- aviso e golpe forte (A3–A4, H1–H3)
	var wd := [wind_pose(0), wind_pose(1), wind_pose(2)]
	sheet("heavy_wind", wd)
	var hk := [hook_pose(0), hook_pose(1)]
	var hook_post := func(im: Image, i: int, p: Dictionary) -> void:
		if i == 0:
			hook_arc(im, 200.0, 345.0, V(10, -61), V(21, 9), 2)
			dust(im, p.toeb, true)
		else:
			dust(im, p.toeb, false)
	sheet("heavy_hook", hk, hook_post)
	var heavy_post := func(im: Image, i: int, p: Dictionary) -> void:
		if i >= 3:
			hook_post.call(im, i - 3, p)
	sheet("heavy", [wd[0], wd[1], wd[2], hk[0], hk[1]], heavy_post)
	# --- K.O. sentado (K2–K3)
	sheet("ko_sit", [ko_pose(0), ko_pose(1), ko_pose(2), ko_pose(3)])
	sheet("ko_sit_hold", [ko_pose(3, 0), ko_pose(3, 1)])
	# --- chão e clinch (rig comum dos adversários, 7a1/7b1)
	for nome in ["hit_clinch", "held_clinch", "fall", "ground_bottom_idle", "ground_hit", "ground_punch", "tap_out"]:
		sheet(nome, rea_poses(nome))

# ================================================================ manifest (entradas prontas)
const SPEC := {
	"stand_arms_low": {"fps": 2.0, "loop": true, "use": "R3, R7, X2, TEMPO!: braços baixos, respira (ombros 1 px)."},
	"gesture_slow": {"fps": 5.0, "loop": false, "bite_frame": 1, "tap_frames": [5, 7], "use": "R4-R5: os 8 do gesto. Quadros 0-4 a 5 fps, 5-7 a 9 fps (toques a 0,22 s): a tela troca o fps no quadro 5."},
	"gesture_short": {"fps": 9.0, "loop": false, "tap_frames": [1, 3], "use": "C2 e aviso A1: punho recua, toque, separa, toque (0,44 s)."},
	"duck_under": {"fps": 7.0, "loop": false, "use": "R6: passa por baixo da porta emperrada (5 quadros = 0,71 s); a cabeça desce a ~-62 no quadro 2."},
	"walk": {"fps": 6.0, "loop": true, "use": "R6: anda até a luz a 48 px/s (8 px por quadro a 6 fps), braços baixos."},
	"look_emblem": {"fps": 2.0, "loop": true, "use": "R8: olha o símbolo no peito do discípulo (olho 1 px abaixo)."},
	"look_gloves": {"fps": 2.0, "loop": true, "use": "R8, últimos 0,4 s: olha as luvas (olhar 2 px abaixo)."},
	"guard": {"fps": 2.0, "loop": true, "use": "G1, R10: guarda alta, rosto sério, 2 quadros a 2 fps (respira)."},
	"guard_smile": {"fps": 1.0, "loop": false, "use": "R9: a mesma guarda com o sorriso leve (1 quadro)."},
	"hit": {"fps": 8.0, "loop": false, "use": "G2: 1 quadro (0,12 s). Durante o aviso, volta para a carga sem sair dele."},
	"dodge": {"fps": 14.0, "loop": false, "use": "G3."},
	"block": {"fps": 12.0, "loop": false, "use": "G3 e H2 bloqueado."},
	"jab": {"fps": 14.0, "loop": false, "hit_frame": 1, "use": "G4: curto, sem arco."},
	"cross_short": {"fps": 14.0, "loop": false, "hit_frame": 1, "use": "G4: direto curto de trás, compacto, sem arco."},
	"tired": {"fps": 6.0, "loop": true, "use": "Cansado (fim do 3º round), se o motor pedir."},
	"heavy_wind": {"fps": 5.0, "loop": false, "use": "A3-A4: 0-1 carregando (ombro de trás atrás, peso atrás, queixo baixo), 2 antecipação (segurar até t=1,0)."},
	"heavy_hook": {"fps": 10.0, "loop": false, "hit_frame": 0, "use": "H1-H3: 0 CONTATO com o arco curvo creme e a poeira do pé de trás; 1 o corpo segue o giro."},
	"heavy": {"fps": 8.0, "loop": false, "hit_frame": 3, "use": "Compatibilidade com a ação 'heavy' do motor: heavy_wind + heavy_hook numa folha só."},
	"ko_sit": {"fps": 8.0, "loop": false, "hold_last": true, "use": "K2: cai SENTADO, mão de trás no chão, a da frente no joelho, olhos abertos."},
	"ko_sit_hold": {"fps": 2.0, "loop": true, "use": "K3: sentado, respira (1 px)."},
	"hit_clinch": {"fps": 14.0, "loop": false, "use": "Clinch (rig comum, 7a1)."},
	"held_clinch": {"fps": 12.0, "loop": false, "use": "Preso no clinch (rig comum, 7b1)."},
	"fall": {"fps": 12.0, "loop": false, "ground_frame": 4, "use": "Derrubado (Por cima), rig comum 7a1."},
	"ground_bottom_idle": {"fps": 5.0, "loop": true, "use": "No chão, por baixo."},
	"ground_hit": {"fps": 14.0, "loop": false, "use": "Apanha no chão."},
	"ground_punch": {"fps": 14.0, "loop": false, "use": "Soca de baixo, no chão.", "attack": true},
	"tap_out": {"fps": 10.0, "loop": false, "use": "Bate (finalização)."},
}

const ACTIONS_MAP := {
	"idle": "guard", "guard": "guard", "hit": "hit", "dodge": "dodge", "block": "block", "jab": "jab", "heavy": "heavy",
	"tired": "tired", "ko": "ko_sit", "victory": "stand_arms_low", "signature": "gesture_short",
	"hit_clinch": "hit_clinch", "held_clinch": "held_clinch", "fall": "fall", "ground_bottom_idle": "ground_bottom_idle",
	"ground_hit": "ground_hit", "ground_punch": "ground_punch", "tap_out": "tap_out",
	"stand_arms_low": "stand_arms_low", "gesture_slow": "gesture_slow", "gesture_short": "gesture_short",
	"duck_under": "duck_under", "walk": "walk", "look_emblem": "look_emblem", "look_gloves": "look_gloves",
	"guard_smile": "guard_smile", "cross_short": "cross_short", "heavy_wind": "heavy_wind", "heavy_hook": "heavy_hook",
	"ko_sit": "ko_sit", "ko_sit_hold": "ko_sit_hold",
}

func rnd(v: float) -> float:
	return snappedf(v, 0.1)

func entries() -> Dictionary:
	var sp := {}
	for act in ORDER:
		var s: Dictionary = SHEETS[act]
		var c: Dictionary = SPEC[act]
		var hands := []
		for h in s.hands:
			hands.append({"hand_front": [rnd(h.hand_front[0]), rnd(h.hand_front[1])], "hand_back": [rnd(h.hand_back[0]), rnd(h.hand_back[1])]})
		var e := {"file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, act], "frame_size": [FW, FH],
			"frames": (s.frames as Array).size(), "fps": c.fps, "pivot": [56, 98], "loop": c.loop, "facing": "esquerda",
			"action": act, "hands": hands, "head_anchor": HEAD_ANCHOR, "note": "Fase 11a, John Bullet mais velho. " + str(c.use)}
		for k in ["hold_last", "ground_frame", "bite_frame", "tap_frames"]:
			if c.has(k):
				e[k] = c[k]
		if c.has("tap_frames"):
			e["tap_points"] = [[-16, -56], [-16, -56]]
		if c.has("hit_frame") or c.get("attack", false):
			var hf: int = int(c.get("hit_frame", int(REA.get(act, {}).get("hit_frame", 0))))
			e["hit_frame"] = hf
			var p: Dictionary = s.poses[hf]
			var hand: Vector2 = p.hb if act in ["cross_short", "heavy_hook", "heavy"] else p.hf
			e["hit_point"] = [rnd(-hand.x), rnd(hand.y)]
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
		sp["%s_%s" % [OPP, act]] = e
	sp["portrait_%s" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s.png" % OPP, "frame_size": [32, 32], "frames": 1,
		"fps": 0, "pivot": [0, 0], "facing": "direita"}
	sp["portrait_%s_silhouette" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_silhouette.png" % OPP,
		"frame_size": [32, 32], "frames": 1, "fps": 0, "pivot": [0, 0], "facing": "direita",
		"note": "Prévia antes do marco (P2): silhueta de GRAFITE (cinza com hachura de lápis), nunca preta."}
	var acts := {}
	for k in ACTIONS_MAP:
		acts[k] = "%s_%s" % [OPP, ACTIONS_MAP[k]]
	return {"sprites": sp, "by_data_id_actions": acts,
		"_nota": "Fase 11a: John Bullet mais velho (adversário da ÚLTIMA LUTA). 112x104, pivô (56,98), virado à esquerda, scale 1.0 (mesmo corpo do jogador). Nomes do storyboard: old_<ação> = opp_john_old_<ação>. O UI/UX registra no manifest."}

# ================================================================ retrato e silhueta
const PBG := ["g0", "g1"]

func portrait_bg() -> Image:
	var bg: Image = L.blank(32, 32)
	L.R(bg, 0, 0, 32, 32, "d1")
	L.dither(bg, 0, 18, 32, 6, PBG[0])
	L.R(bg, 0, 24, 32, 8, PBG[0])
	L.dither(bg, 0, 28, 32, 4, PBG[1], 1)
	return bg

var crop32: Image

func make_portrait() -> Image:
	var p := aged(fpose({"head": V(5, -71), "hf": V(16, -55), "hb": V(12, -53)}))
	var fr: Image = P.fight_frame(b, p, "retrato", Vector2i(FW, FH), PIV)
	var hc: Vector2 = PIV + (p.head as Vector2)
	crop32 = fr.get_region(Rect2i(int(hc.x) - 15, int(hc.y) - 13, 32, 32))
	var bg := portrait_bg()
	bg.blend_rect(crop32, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	return bg

## Silhueta de grafite: corpo g1 com hachura diagonal g0 de lápis a cada 3 px, borda de cima g2. Nada preto.
func make_silhouette() -> Image:
	var bg := portrait_bg()
	var sil: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			if crop32.get_pixel(x, y).a < 0.5:
				continue
			var top_edge := y == 0 or crop32.get_pixel(x, y - 1).a < 0.5
			var side_edge := x == 0 or x == 31 or crop32.get_pixel(x - 1, y).a < 0.5 or crop32.get_pixel(x + 1, y).a < 0.5
			var cor := "g1"
			if top_edge:
				cor = "g2"
			elif side_edge:
				cor = "g0"
			elif (x + y) % 3 == 0:
				cor = "g0"
			sil.set_pixel(x, y, L.col(cor))
	bg.blend_rect(sil, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	return bg

# ================================================================ prancha
var dojo: Image

func tile(fr: Image, w := 112, h := 104) -> Image:
	var rx := 346 - 56 + (112 - w) / 2
	var bg: Image = dojo.get_region(Rect2i(rx, 318 - 98, w, h))
	bg.blend_rect(fr, Rect2i((112 - w) / 2, 0, w, h), Vector2i.ZERO)
	return bg

func box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func put(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	box(dst, x, y, src.get_width(), src.get_height())

func label(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func prancha() -> void:
	var W := 1500
	var TW := 100   # largura do ladrilho 1x (recorte central do quadro)
	var rows := ORDER.size()
	var H := 70 + rows * 0  # calculado abaixo
	# duas colunas de folhas em 1x
	var col_w := 740
	var per_col := int(ceil(rows / 2.0))
	var row_h := 122
	var y0 := 56
	var hx3 := 3 * 104 + 40
	H = y0 + per_col * row_h + 30 + hx3 * 2 + 200
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11A - JOHN BULLET MAIS VELHO, FOLHA COMPLETA (OPP_JOHN_OLD)", 16, 10, "white", 2, "ink")
	label(img, "AMOSTRA V2 APROVADA: CABELO, BARBA, ROSTO, CORPO, LUVA E POSTURA IGUAIS. 112X104, PIVO (56,98), VIRADO A ESQUERDA. 1X NO CHAO DO DOJO.", 16, 32, "g3")
	for idx in rows:
		var act: String = ORDER[idx]
		var s: Dictionary = SHEETS[act]
		var cx := 16 + (idx / per_col) * col_w
		var cy := y0 + (idx % per_col) * row_h
		var c: Dictionary = SPEC[act]
		var extra := ""
		if c.has("hit_frame"):
			extra = "  HIT %d" % int(c.hit_frame)
		if c.has("tap_frames"):
			extra = "  TOQUES %s" % str(c.tap_frames)
		label(img, "%s  %dQ  %d FPS%s" % [act.to_upper(), (s.frames as Array).size(), int(c.fps), extra], cx, cy, "y1" if act in ["heavy_hook", "gesture_short", "ko_sit", "stand_arms_low"] else "cream")
		var n: int = (s.frames as Array).size()
		var tw := TW if n <= 7 else int(floor((col_w - 20) / float(n))) - 2
		for i in n:
			put(img, tile(s.frames[i], tw, 104), cx + i * (tw + 2), cy + 12)
	# 3x: quadros-chave
	var ky := y0 + per_col * row_h + 16
	label(img, "3X: GUARDA / SORRISO R9 / BRACOS BAIXOS / OLHA O SIMBOLO / GESTO 1o TOQUE / CARGA 2 / GANCHO (CONTATO) / K.O. SENTADO", 16, ky)
	var keys := [["guard", 0], ["guard_smile", 0], ["stand_arms_low", 0], ["look_emblem", 0], ["gesture_slow", 5], ["heavy_wind", 2], ["heavy_hook", 0], ["ko_sit", 3]]
	var kx := 16
	var krow := 0
	for k in keys:
		var fr: Image = SHEETS[k[0]].frames[k[1]]
		var t := tile(fr, 84, 104)
		var w3 := P.scaled(t, 3) as Image
		if kx + w3.get_width() > W - 16:
			kx = 16
			krow += 1
		put(img, w3, kx, ky + 14 + krow * (hx3))
		kx += w3.get_width() + 10
	# retrato e silhueta (1x e 4x)
	var ry := ky + 14 + (krow + 1) * hx3
	label(img, "RETRATO 32X32 E SILHUETA DE GRAFITE (PREVIA): 1X E 4X", 16, ry)
	put(img, portrait, 16, ry + 14)
	put(img, silhouette, 56, ry + 14)
	put(img, P.scaled(portrait, 4), 100, ry + 14)
	put(img, P.scaled(silhouette, 4), 240, ry + 14)
	DirAccess.make_dir_recursive_absolute(OUT + "docs/arte/mockups")
	img.save_png(OUT + "docs/arte/mockups/fase11_john_folha.png")

var portrait: Image
var silhouette: Image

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
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	for f in ["tools/art/golpes_7a1_adv.json", "tools/art/golpes_7b1_adv.json"]:
		var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT + f))
		for k in g.reactions:
			REA[k] = g.reactions[k]
	dojo = P.load_png(ROOT + "assets/sprites/dojo/dojo_bg.png")
	b = v2_build()
	build_all()
	for l in P.log_lines:
		if "fora" in l or "AVISO" in l:
			report.append(l)
	var dir := OUT + "assets/sprites/opponents/%s/" % OPP
	DirAccess.make_dir_recursive_absolute(dir)
	for act in ORDER:
		P.strip(SHEETS[act].frames).save_png(dir + "%s_%s.png" % [OPP, act])
	portrait = make_portrait()
	silhouette = make_silhouette()
	portrait.save_png(OUT + "assets/sprites/opponents/portrait_%s.png" % OPP)
	silhouette.save_png(OUT + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP)
	DirAccess.make_dir_recursive_absolute(OUT + "tools/art")
	var f := FileAccess.open(OUT + "tools/art/fase11_john_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entries(), "\t"))
	f.close()
	prancha()
	if OS.get_environment("FC_DBG") != "":
		var sel: Array = (OS.get_environment("FC_DBG") as String).split(",")
		var dbg: Image = L.blank(5 * 270, int(ceil(sel.size() / 5.0)) * 312)
		L.R(dbg, 0, 0, dbg.get_width(), dbg.get_height(), "d2")
		for n in sel.size():
			var parts: PackedStringArray = (sel[n] as String).split(":")
			var fr: Image = SHEETS[parts[0]].frames[int(parts[1])]
			var t := P.scaled(fr.get_region(Rect2i(11, 0, 90, 104)), 3) as Image
			dbg.blend_rect(t, Rect2i(Vector2i.ZERO, t.get_size()), Vector2i((n % 5) * 270, (n / 5) * 312))
		dbg.save_png(OUT + "dbg_x3.png")
	for r in report:
		print(r)
	print("ok: %d folhas" % ORDER.size())
	quit()
