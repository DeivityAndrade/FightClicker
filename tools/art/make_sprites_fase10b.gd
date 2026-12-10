extends SceneTree
## Fase 10b (Artista de Personagens): as FOLHAS GRANDES do chefe da chave mundial (Cornélio + o Magno dourado da fase 1),
## o MAGNO SUGADO PELA CARTOLA, O LENÇOL do vulto e a prancha. Roda DEPOIS do modo "viloes10b" do make_sprites_elenco.gd
## (que faz as ações de luta, as reações e os retratos). Corpo: viloes10b_lib.gd.
## Rodar a partir de uma pasta com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10b.gd -- <repo> <out> [prancha.png]
## Lê <out>/fase10b_viloes.json; grava as folhas abaixo em <out>/opponents/night_w3/ (e o lençol do vulto) e acrescenta
## as entradas no mesmo JSON. Quadro 128x136, pivô (64,130) = entre os pés, na sola (o de todos os vilões da chave);
## virados para a ESQUERDA como no jogo (desenhados para a direita e espelhados). Folhas:
##   CORNÉLIO (night_w3)
##   night_w3_entrance   2 q. loop 3 fps  letreiro da fase 2: de pé, a capa fechada, a mão de trás nas costas; toca a aba
##   night_w3_card       8 q. 6 fps       A CARTA (moment.card_s): tira a cartola, vira de boca para cima no peito, enfia a
##                                        luva e ergue a carta DE FRENTE para a plateia (pico 5); volta à guarda (7 = idle[0]).
##                                        card_face por quadro = onde a tela desenha o golpe do vulto (8x10)
##   night_w3_ja_vi      5 q. 12 fps      JÁ VI! (assinatura, opp_block da trava adv_ja_vi): a mão de trás tira a carta da faixa
##                                        da cartola e ergue ao lado da cabeça (pico 2); a da frente fica na guarda
##   night_w3_applause   4 q. loop 3 fps  aplaude devagar (a carta "bravo.", vitória do vulto), o rosto de tédio de sempre
##   night_w3_victory    4 q. loop 4 fps  vence: tira a cartola e faz a REVERÊNCIA CURTA, a capa varrendo (substitui o do rig)
##   night_w3_transform  6 q. 6 fps       O MOMENTO (virada): quadro 192x136, pivô (148,130) nos pés do Cornélio; o Magno
##                                        dourado caído (magno_at = 112 px à esquerda, o pivô dele) é SUGADO em espiral para a
##                                        cartola de boca para a frente na luva do Cornélio (cabeça primeiro), as cartas e as
##                                        estrelinhas entram junto, a cartola dá o tranco e ele volta de pé com a cartola
##   MAGNO DOURADO (night_w3_p1; as mesmas folhas grandes do night_w1, com o ouro): warn, vanish, victory, entrance, transform
##   O LENÇOL DO VULTO (night_move.anim vulto_lencol): camada POR CIMA do vulto, quadro 112x104, pivô (56,98) = o do vulto
func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

const TW := 128
const TH := 136
const DPIV := Vector2(63, 130)
const RPIV := [64, 130]
var R := ""
var OUT := ""
var L
var P
var VB
var M
var REG := {}
var NOTE := {}
var SHEETS := {}
var report := []
var AMOSTRA := ""

# ================================================================================================ poses (espaço do jogador)
const DEF := {
	"night_w3": {"s": 1.3, "lean": 0.5, "crouch": 1.5, "head_d": Vector2(2, 1), "neck_k": 1.0, "shk": 1.2, "stance": [2, -4], "toes": true},
	"night_w3_p1": {"s": 1.14, "lean": -1.0, "crouch": 0.0, "head_d": Vector2(0, -1), "neck_k": 1.08, "shk": 0.95, "stance": [2, -2], "toes": true}}

## Pose no espaço do jogador (antes da escala) -> pose do corpo (a mesma conta do opp_pose do elenco, de pé).
func op(oid: String, o: Dictionary) -> Dictionary:
	var d: Dictionary = DEF[oid]
	var s: float = d.s
	var p := {"hip": V(0, -37), "top": V(2, -61), "head": V(5, -71), "toef": V(15, -1), "toeb": V(-3, -1), "pf": V(-0.4, 1), "pb": V(-0.3, 1)}
	for k in o:
		p[k] = o[k]
	var hip: Vector2 = p.hip
	var top: Vector2 = p.top
	var dn := (top - hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	var sf: Vector2 = p.get("sf", top + fr * 2.0 - dn * 3.0)
	var sb: Vector2 = p.get("sb", top - fr * 2.0 - dn * 2.0)
	var head: Vector2 = p.head
	var toef: Vector2 = p.toef
	var toeb: Vector2 = p.toeb
	var ln := Vector2(float(d.lean), 0.0)
	var cr := Vector2(0.0, float(d.crouch))
	hip += cr
	top += ln + cr
	sf += ln + cr
	sb += ln + cr
	head += ln + cr + (d.head_d as Vector2)
	toef.x += float(d.stance[0])
	toeb.x += float(d.stance[1])
	if d.toes and not p.has("shoeb"):
		p["shoeb"] = "ball"
	p["hip"] = hip * s
	p["top"] = top * s
	var ts: Vector2 = p.top
	p["sf"] = ts + (sf * s - ts) * float(d.shk)
	p["sb"] = ts + (sb * s - ts) * float(d.shk)
	p["head"] = ts + (head * s - ts) * float(d.neck_k)
	p["toef"] = Vector2(toef.x * s, toef.y)
	p["toeb"] = Vector2(toeb.x * s, toeb.y)
	if p.has("hf"):
		p["hf"] = (p.hf as Vector2) * s
	if p.has("hb"):
		p["hb"] = (p.hb as Vector2) * s
	return p

func mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var o := a.duplicate()
	for k in b:
		if a.has(k) and a[k] is Vector2 and b[k] is Vector2:
			o[k] = (a[k] as Vector2).lerp(b[k], t)
		elif a.has(k) and (a[k] is float or a[k] is int) and (b[k] is float or b[k] is int):
			o[k] = lerpf(float(a[k]), float(b[k]), t)
		elif not a.has(k):
			o[k] = b[k]
		elif t >= 0.5:
			o[k] = b[k]
	return o

# ================================================================================================ desenho e registro
var _cards := []
func render(oid: String, p: Dictionary, tag: String, i: int, action: String, size := Vector2i(TW, TH), piv := DPIV) -> Image:
	var b: Dictionary = VB.build_fight(oid)
	VB.prep(oid, p, action, i, size, piv)
	var im: Image = P.fight_frame(b, p, tag, size, piv)
	im = VB.post(oid, im)
	var lc: Rect2 = VB.last_card
	if oid == "night_w3" and lc.size.x > 0.0:
		# a face da carta no quadro já virado para a esquerda, relativa ao pivô registrado
		var x0 := float(size.x - 1) - (lc.position.x + lc.size.x - 1.0)
		_cards.append([x0 - float(size.x - 1 - piv.x), lc.position.y - piv.y, lc.size.x, lc.size.y])
	else:
		_cards.append([])
	for x in size.x:
		if im.get_pixel(x, 0).a > 0.0:
			report.append("AVISO %s: encosta na borda de cima (x %d)" % [tag, x])
			break
	for y in size.y:
		if im.get_pixel(0, y).a > 0.0 or im.get_pixel(size.x - 1, y).a > 0.0:
			report.append("AVISO %s: encosta na borda lateral (y %d)" % [tag, y])
			break
	im.flip_x()
	return im

func hands_of(p: Dictionary) -> Dictionary:
	var hf: Vector2 = p.get("hf", V(16, -60))
	var hb: Vector2 = p.get("hb", V(12, -62))
	return {"hand_front": [-roundf(hf.x), roundf(hf.y)], "hand_back": [-roundf(hb.x), roundf(hb.y)]}

func sheet(oid: String, action: String, poses: Array, fps: float, loop: bool, ideia: String, extra := {}) -> void:
	var id := oid + "_" + action
	var frames := []
	var maos := []
	_cards = []
	var i := 0
	for p in poses:
		frames.append(render(oid, p, "%s[%d]" % [id, i], i, action))
		maos.append(hands_of(p))
		i += 1
	var rel := "opponents/night_w3/%s.png" % id
	DirAccess.make_dir_recursive_absolute((OUT + rel).get_base_dir())
	P.strip(frames).save_png(OUT + rel)
	var e := {"action": action, "facing": "esquerda", "file": "res://assets/sprites/" + rel, "fps": fps,
		"frame_size": [TW, TH], "frames": frames.size(), "hands": maos, "loop": loop, "pivot": RPIV,
		"note": "%s %s Fase 10b: make_sprites_fase10b.gd." % [NOTE[oid], ideia]}
	var tem_carta := false
	for c in _cards:
		if (c as Array).size() > 0:
			tem_carta = true
	if tem_carta:
		e["card_face"] = _cards.duplicate(true)
		e["card_face_note"] = "Por quadro: [x, y, largura, altura] relativos ao pivô (já virado para a esquerda) da área da carta onde a tela desenha o golpe do vulto (ou a carta da tela cobre); [] = sem carta no quadro. No quadro de pico a carta está DE FRENTE (8x10 de face lisa)."
	for k in extra:
		e[k] = extra[k]
	REG.sprites[id] = e
	REG.by_data_id[oid].actions[action] = id
	SHEETS[id] = frames

# ================================================================================================ CORNÉLIO
func gc(o := {}) -> Dictionary:
	var q := {"hf": V(22.3, -59.2), "hb": V(18.5, -66.9), "pf": V(-0.4, 1), "pb": V(-0.3, 1)}
	for k in o:
		q[k] = o[k]
	return op("night_w3", q)

func cornelio() -> void:
	var W := "night_w3"
	var g0 := gc()
	# ---- ENTRADA (letreiro da fase 2)
	var en0 := gc({"hf": V(10, -77), "hb": V(-4, -42), "pb": V(-1, 0.2), "gkf": "up", "toef": V(13, -1), "toeb": V(-2, -1),
		"cape_sw": -2.0})
	var en1 := gc({"hf": V(10, -78), "hb": V(-4, -42), "pb": V(-1, 0.2), "gkf": "up", "toef": V(13, -1), "toeb": V(-2, -1),
		"cape_sw": -1.0, "hat_off": V(0, -2), "hat_rot": -6.0})
	sheet(W, "entrance", [en0, en1], 3.0, true, "Entrada da fase 2 (letreiro night_w3_phase2): de pé, reto, a capa fechada, a mão de trás nas costas; toca a aba da cartola e ergue 2 px. Loop de 2 quadros.")
	# ---- A CARTA (o gesto de mostrar a carta)
	var c1 := gc({"hf": V(11.5, -74.5), "hb": V(14, -50), "gkf": "up"})
	var c2 := gc({"hf": V(12, -77.5), "hb": V(14, -51), "gkf": "up", "hat": "up", "cape_sw": 1.0})
	var c3 := gc({"hf": V(16.5, -56), "hb": V(14, -52), "hat": "chest", "head": V(6.5, -70)})
	var c4 := gc({"hf": V(15, -49.5), "hb": V(14, -52), "hat": "chest", "card": "pull", "head": V(7, -69.5), "hrot": 6.0})
	var c5 := gc({"hf": V(15.4, -77), "hb": V(14, -52), "hat": "chest", "card": "show", "gkf": "up", "cape_sw": 2.0, "cape_open": 2.0})
	var c6 := gc({"hf": V(15.8, -77.4), "hb": V(14, -52.3), "hat": "chest", "card": "show", "gkf": "up", "cape_sw": 1.0, "cape_open": 1.0})
	sheet(W, "card", [g0, c1, c2, c3, c4, c5, c6, g0], 6.0, false, "A CARTA (toda entrada da fase 2, moment.card_s 1,2 / 0,6, relógio parado): leva a luva à aba, tira a cartola, vira de boca para cima no peito, enfia a luva da frente e ergue a carta DE FRENTE para a plateia (pico 5, segurar; 6 = a mesma com a capa assentando); volta à guarda (7 = idle[0]). card_face = onde entra o desenho do golpe do vulto (ou o plano B riscado).", {"peak_frame": 5})
	# ---- JÁ VI! (assinatura)
	var j1 := gc({"hb": V(9, -78), "gkb": "up", "card": "flick"})
	var j2 := gc({"hb": V(16, -73), "gkb": "up", "card": "show_b", "cape_sw": 2.0})
	var j3 := gc({"hb": V(16.2, -72.6), "gkb": "up", "card": "show_b", "cape_sw": 1.0})
	sheet(W, "ja_vi", [g0, j1, j2, j3, g0], 12.0, false, "JÁ VI! (assinatura, opp_block da trava adv_ja_vi e o 1º golpe do vulto na fase 2): a luva de trás tira a carta da faixa da cartola e ergue ao lado da cabeça, de frente (pico 2); a da frente não sai da guarda. Ele nem muda a cara.", {"peak_frame": 2})
	REG.by_data_id[W].actions["signature"] = W + "_ja_vi"
	# ---- APLAUSO
	var a0 := gc({"hf": V(18, -50), "hb": V(12, -51), "gkf": "up", "gkb": "up", "head": V(6, -70.5)})
	var a1 := gc({"hf": V(15, -51), "hb": V(14.5, -51.5), "gkf": "up", "gkb": "up", "clap": 1.0, "head": V(6, -71)})
	var a2 := gc({"hf": V(18.5, -50.5), "hb": V(12, -51.2), "gkf": "up", "gkb": "up", "head": V(6, -70.5)})
	sheet(W, "applause", [a0, a1, a2, a1], 3.0, true, "Aplaude DEVAGAR (vitória do vulto, carta 'bravo.'): as luvas brancas batem na frente do peito com o estalo, o rosto de tédio de sempre. Loop.")
	# ---- VITÓRIA: a reverência curta
	var up0 := gc({"hf": V(12, -78), "hb": V(-4, -42), "pb": V(-1, 0.2), "hat": "up", "hat_rot": -10.0, "gkf": "up"})
	var bow1 := gc({"top": V(5, -59), "head": V(11, -67), "hrot": 14.0, "hf": V(18, -52), "hb": V(-4, -42), "pb": V(-1, 0.2),
		"hat": "up", "hat_rot": 62.0, "gkf": "side", "cape_sw": 3.0})
	var bow2 := gc({"hip": V(-1, -37), "top": V(7, -57), "head": V(14, -64), "hrot": 24.0, "hf": V(19, -47), "hb": V(-5, -42),
		"pb": V(-1, 0.2), "hat": "up", "hat_rot": 85.0, "gkf": "side", "cape_sw": 5.0, "cape_open": 2.0})
	sheet(W, "victory", [up0, bow1, bow2, bow1], 4.0, true, "Cornélio vence (substitui o victory do rig): guarda a carta, tira a cartola e faz a REVERÊNCIA CURTA de picadeiro, a capa varrendo para trás; a mão de trás nas costas. Loop (a tela volta a sentá-lo na cadeira depois).")
	momento()

# ================================================================================================ O MOMENTO: o Magno sugado
const MW := 192
const MPIV := Vector2(148, 130)     # pivô registrado (pés do Cornélio, já virado para a esquerda)
const MAGNO_DX := -112              # onde o Magno caiu (o pivô dele), relativo ao do Cornélio

## Uma pose do Magno no ar, já no espaço do corpo (desenhada virada para a direita, como ele cai: de costas, a cabeça para -x).
## c = centro do tronco, ang = giro (graus, + = a cabeça sobe), as mãos e os pés soltos para trás (desmaiado).
func magno_ar(c: Vector2, ang: float, solto: float) -> Dictionary:
	var rot := func(v: Vector2) -> Vector2: return c + v.rotated(deg_to_rad(-ang))
	return {"hip": rot.call(V(10, 0)), "top": rot.call(V(-16, 0)), "head": rot.call(V(-27, -1)), "hrot": -90.0 - ang,
		"sf": rot.call(V(-14, -2)), "sb": rot.call(V(-14, 2)),
		"hf": rot.call(V(2 + solto, -7)), "hb": rot.call(V(-2 + solto, -10)), "pf": V(0, -1), "pb": V(0, -1),
		"toef": rot.call(V(42 + solto, -6)), "toeb": rot.call(V(46 + solto, 0)), "shoef": "up", "shoeb": "up",
		"kf": V(0, -1).rotated(deg_to_rad(-ang)), "kb": V(0, -1).rotated(deg_to_rad(-ang)), "face": "ko", "hat": "none"}

func momento() -> void:
	var W := "night_w3"
	# o Cornélio: agachado, a cartola de boca para a frente na luva da frente, a luva de trás no alto fazendo o gesto
	var base := {"hip": V(-2, -40), "top": V(4, -70), "head": V(9, -83), "hrot": 4.0, "sf": V(7, -67), "sb": V(-1, -68),
		"hf": V(30, -52), "hb": V(-4, -96), "pf": V(-0.6, 1.0), "pb": V(-1.0, 0.2), "toef": V(24, -1), "toeb": V(-14, -1),
		"shoeb": "ball", "kf": V(1.0, -0.2), "kb": V(1.0, 0.2), "cape_sw": 7.0, "cape_open": 9.0, "hat": "hand", "gkb": "up"}
	var cp := []
	for k in 6:
		var q := base.duplicate()
		q["cape_ph"] = float(k) * 1.3
		match k:
			0:
				q["hat_glow"] = 0.0
				q["cape_sw"] = 3.0
				q["cape_open"] = 3.0
				q["hb"] = V(-3, -90)
			3:
				q["hb"] = V(-2, -97)
			4:
				# o tranco: a cartola dá um coice para trás quando os sapatos entram
				q["hf"] = V(27, -53)
				q["top"] = V(2, -70)
				q["head"] = V(7, -83)
				q["cape_sw"] = 10.0
			5:
				q = gc({"hf": V(10, -77), "hb": V(-4, -42), "pb": V(-1, 0.2), "gkf": "up", "cape_sw": 2.0, "hat_off": V(0, -1)})
		cp.append(q)
	# o Magno dourado: o quadro de K.O. de verdade (chão), depois as poses no ar, puxadas para a boca
	var ko: Image = (P.frames_of(OUT + "opponents/night_w3/night_w3_p1_ko.png", TW) as Array).back()
	var frames := []
	var maos := []
	var magno_frames := []
	for k in 6:
		_cards = []
		var cim := render(W, cp[k], "night_w3_transform[%d]" % k, k, "transform", Vector2i(TW, TH), DPIV)
		var boca_d: Vector2 = VB.last_boca
		var fr := Image.create_empty(MW, TH, false, Image.FORMAT_RGBA8)
		var ox := int(MPIV.x) - 64
		var boca := V(float(ox) + 127.0 - boca_d.x, boca_d.y)
		if k == 5:
			boca = V(float(ox + 30), -60.0 + MPIV.y)
		# o Magno (por trás do Cornélio), cortado na boca da cartola: o que passou da boca já está DENTRO
		var mg: Image = null
		var mx := int(MPIV.x) + MAGNO_DX
		if k == 0:
			mg = Image.create_empty(MW, TH, false, Image.FORMAT_RGBA8)
			mg.blend_rect(ko, Rect2i(0, 0, TW, TH), Vector2i(mx - 64, 0))
		elif k <= 3:
			# no espaço do desenho do Magno (virado para a direita, depois espelhado): a boca fica em -x
			var bx := float(mx) - boca.x            # boca relativa ao pivô do Magno, no espaço dele (espelhado)
			var by := boca.y - MPIV.y
			var cs := [V(-14, -22), V(bx * 0.5, -32), V(bx + 6.0, by + 3.0)]
			var angs := [16.0, 28.0, -24.0]
			var sol := [4.0, 9.0, 4.0]
			var q2 := magno_ar(cs[k - 1], angs[k - 1], sol[k - 1])
			var mpiv_d := V(float(MW - 1 - mx), MPIV.y)
			var b2: Dictionary = VB.build_fight("night_w3_p1")
			VB.prep("night_w3_p1", q2, "sucked", k, Vector2i(MW, TH), mpiv_d)
			mg = P.fight_frame(b2, q2, "magno sugado %d" % k, Vector2i(MW, TH), mpiv_d)
			mg = VB.post("night_w3_p1", mg)
			mg.flip_x()
			if k >= 2:
				mg = M_sugar(mg, boca, 70.0 if k == 2 else 34.0, 0.9 if k == 2 else 0.7)
		elif k == 4:
			mg = pes_entrando(boca)
		if mg != null:
			# corta o que passou da boca (está dentro da cartola)
			for y in TH:
				for x in range(int(boca.x) - 1, MW):
					if mg.get_pixel(x, y).a > 0.0 and k > 0:
						mg.set_pixel(x, y, Color(0, 0, 0, 0))
			fr.blend_rect(mg, Rect2i(0, 0, MW, TH), Vector2i.ZERO)
			magno_frames.append(mg)
		fr.blend_rect(cim, Rect2i(0, 0, TW, TH), Vector2i(ox, 0))
		if k in [1, 2, 3, 4]:
			redemoinho(fr, boca, [0, 40.0, 60.0, 70.0, 30.0][k], k)
		if k == 5:
			for st in [V(-6, -8), V(5, -14), V(-12, 4)]:
				estrela(fr, int(boca.x + st.x), int(boca.y + st.y), "y2")
		frames.append(fr)
		var hf: Vector2 = cp[k].hf
		var hb: Vector2 = cp[k].hb
		maos.append({"hand_front": [-roundf(hf.x), roundf(hf.y)], "hand_back": [-roundf(hb.x), roundf(hb.y)]})
	var rel := "opponents/night_w3/night_w3_transform.png"
	P.strip(frames).save_png(OUT + rel)
	REG.sprites["night_w3_transform"] = {"action": "transform", "facing": "esquerda", "file": "res://assets/sprites/" + rel,
		"fps": 6.0, "frame_size": [MW, TH], "frames": 6, "hands": maos, "loop": false, "pivot": [MPIV.x, MPIV.y],
		"magno_at": [MAGNO_DX, 0], "peak_frame": 3,
		"note": "%s O MOMENTO (virada, moment.big_top: o Magno cai e o coelho se levanta). Quadro LARGO 192x136, pivô (148,130) = os pés do Cornélio; magno_at = onde o Magno dourado caiu (o pivô dele, 112 px à esquerda: pôr o Cornélio de modo que o magno_at caia no lugar do K.O. do night_w3_p1, ou trocar o K.O. por esta folha). Quadros desenhados: 0 o Magno caído (o último quadro do night_w3_p1_ko) e a cartola de boca para a frente ainda apagada na luva do Cornélio agachado; 1 a boca acende, o Magno desmaiado sobe do chão girando, os braços e os sapatos soltos para trás, os primeiros riscos do redemoinho; 2 puxado em espiral, esticado para a boca, as cartas e as estrelinhas entrando junto; 3 (pico) só o meio do corpo e as pernas para fora da boca, girando; 4 os sapatos de verniz entrando e a cartola dá o tranco; 5 o Cornélio de pé com a cartola de volta na cabeça, uma última estrelinha. O que passa da boca da cartola é cortado (está dentro). Depois vem a lona subindo (Diretor de Arte) e a carta (night_w3_card). Fase 10b: make_sprites_fase10b.gd." % NOTE[W]}
	REG.by_data_id[W].actions["transform"] = "night_w3_transform"
	SHEETS["night_w3_transform"] = frames

## Os sapatos de verniz entrando na boca (quadro 4): só as canelas e os sapatos, girando, à mão.
const PES := [
	"....kk......kk....",
	"...kWkk....kWkk...",
	"...kkkkk..kkkkk...",
	"....kkkk..kkkk....",
	".....ggg..ggg.....",
	".....ggg..ggg.....",
	"......gg..gg......",
]
func pes_entrando(boca: Vector2) -> Image:
	var im := Image.create_empty(MW, TH, false, Image.FORMAT_RGBA8)
	var leg := {"k": "ink", "W": "g2", "g": "d1"}
	# girado 90 graus: as solas para trás (longe da boca), as canelas entrando
	var ox := int(boca.x) - 8
	var oy := int(boca.y) - 9
	for j in PES.size():
		var r: String = PES[j]
		for i in r.length():
			var ch := r[i]
			if ch == ".":
				continue
			# girado: as solas (linha 0) ficam à esquerda, longe da boca; as canelas entram na boca
			var x := ox + j
			var y := oy + i
			if x >= 0 and y >= 0 and x < MW and y < TH:
				im.set_pixel(x, y, L.col(leg[ch]))
	return im

## O puxão em espiral (o da amostra, mais forte perto da boca): para os quadros de smear.
func M_sugar(src: Image, h: Vector2, r: float, giro: float) -> Image:
	var w := src.get_width()
	var hh := src.get_height()
	var out := Image.create_empty(w, hh, false, Image.FORMAT_RGBA8)
	for y in hh:
		for x in w:
			var q := Vector2(x + 0.5, y + 0.5) - h
			var d := q.length()
			var k := clampf(d / r, 0.0, 1.0)
			if d < 4.0:
				continue
			var s := lerpf(0.35, 1.0, k * k * (3.0 - 2.0 * k))
			var a := (1.0 - k) * (1.0 - k) * giro
			var pq := h + q.rotated(-a) / s
			var sx := int(floor(pq.x))
			var sy := int(floor(pq.y))
			if sx < 0 or sy < 0 or sx >= w or sy >= hh:
				continue
			var c := src.get_pixel(sx, sy)
			if c.a < 0.5:
				continue
			if k < 0.3:
				c = L.shade(c, -1)
			out.set_pixel(x, y, c)
	return out

func estrela(im: Image, x: int, y: int, c := "y2") -> void:
	for o in [[0, 0, c], [1, 0, "y1"], [-1, 0, "y1"], [0, 1, "y1"], [0, -1, "y1"]]:
		var xx: int = x + int(o[0])
		var yy: int = y + int(o[1])
		if xx >= 0 and yy >= 0 and xx < im.get_width() and yy < im.get_height():
			im.set_pixel(xx, yy, L.col(o[2]))

## O redemoinho: arcos pontilhados que entram em espiral na boca, cartas girando e estrelinhas (andam a cada quadro).
func redemoinho(im: Image, h: Vector2, r: float, ph: int) -> void:
	for i in 4:
		var a0 := float(i) * TAU / 4.0 + 0.5 + float(ph) * 0.9
		for k in 50:
			var t := float(k) / 50.0
			var rr := lerpf(r, 5.0, t)
			var a := a0 + t * 3.0
			var q := h + Vector2(cos(a) * rr * 1.2, sin(a) * rr * 0.55)
			if q.x > h.x + 1.0 or k % 5 > 2:
				continue
			var px := int(q.x)
			var py := int(q.y)
			if px < 0 or py < 0 or px >= im.get_width() or py >= im.get_height():
				continue
			if im.get_pixel(px, py).a > 0.0 and t < 0.5:
				continue
			im.set_pixel(px, py, L.col("white" if t > 0.55 else ("y2" if i % 2 == 0 else "p2")))
	var cartas := [[V(-34, -22), 20.0], [V(-50, -6), -30.0], [V(-22, 8), 60.0]]
	for ci in cartas.size():
		var cd: Array = cartas[ci]
		var t2 := clampf(float(ph - 1) * 0.3, 0.0, 0.9)
		var c0: Vector2 = h + (cd[0] as Vector2) * (1.0 - t2)
		var ang: float = deg_to_rad(float(cd[1]) + float(ph) * 50.0)
		for yy in range(-3, 4):
			for xx in range(-2, 3):
				var q := c0 + Vector2(xx, yy).rotated(ang)
				var c := "white"
				if absi(xx) == 2 or absi(yy) == 3:
					c = "g3"
				if xx == 0 and yy == 0:
					c = "r2"
				var px := int(round(q.x))
				var py := int(round(q.y))
				if px >= 0 and py >= 0 and px < im.get_width() and py < im.get_height() and px < int(h.x):
					im.set_pixel(px, py, L.col(c))
	for st in [V(-10, -12), V(-26, 10), V(-42, -18), V(-6, 9)]:
		var sp: Vector2 = h + (st as Vector2).rotated(float(ph) * 0.5) * (1.0 - float(ph) * 0.12)
		if sp.x < h.x:
			estrela(im, int(sp.x), int(sp.y))

# ================================================================================================ MAGNO DOURADO (folhas grandes)
func gg(o := {}) -> Dictionary:
	var q := {"hf": V(17.5, -58.8), "hb": V(11.4, -66.7), "pf": V(-0.4, 1), "tail_sw": 0.0}
	for k in o:
		q[k] = o[k]
	return op("night_w3_p1", q)

## As mesmas poses do Magno da 10a (make_sprites_fase10a.gd), com o corpo dourado.
func magno() -> void:
	var W := "night_w3_p1"
	var wv := []
	var offs := [[V(1, -3), 5.0], [V(-1, -4), -5.0], [V(1, -4), 4.0], [V(-1, -3), -4.0]]
	for i in 4:
		var up := 1.0 if i % 2 == 1 else 0.0
		wv.append(gg({"hip": V(0, -37 - up), "top": V(2, -61 - up), "head": V(5, -71 - up), "hf": V(17.5, -58.8 - up),
			"hb": V(11.4, -66.7 - up), "shoef": "ball" if up > 0.5 else "flat", "tail_sw": 0.6 * up,
			"hat_off": offs[i][0], "hat_rot": offs[i][1], "ticks": 1.0, "tick_ph": float(i % 2)}))
	sheet(W, "warn", wv, 8.0, true, "O AVISO (o mesmo da 10a, adv_sumico, tell_s 1 s): a cartola dourada sobe da cabeça e treme, com os risquinhos amarelos. Loop.")
	var vs := []
	var vk := [[1.0, 0.0, 0], [0.8, 0.35, 1], [0.35, 0.85, 2], [0.0, 1.0, 3], [0.0, 0.75, 4], [0.55, 0.5, 5], [1.0, 0.12, 6]]
	for e in vk:
		var i: int = e[2]
		var crouch := 2.0 if i in [1, 2] else 0.0
		vs.append(gg({"hip": V(0, -37 + crouch), "top": V(2, -61 + crouch), "head": V(5, -71 + crouch),
			"hf": V(17.5, -58.8 + crouch), "hb": V(11.4, -66.7 + crouch), "vis": e[0], "smoke": e[1],
			"hat_off": V(0, -3) if i in [2, 3, 4] else (V(1, -3) if i == 0 else Vector2.ZERO), "hat_rot": 4.0 if i == 0 else 0.0,
			"tail_sw": 1.5 if i in [1, 5] else 0.0}))
	sheet(W, "vanish", vs, 10.0, false, "SUMIU! (assinatura da fase 1, a mesma do night_w1; também o 'sumiço na queda' do R5): some de baixo para cima na fumaça com estrelinhas, só a cartola dourada fica no ar (pico 3), volta inteiro (6 = idle).", {"peak_frame": 3})
	var up0 := gg({"top": V(2, -62), "head": V(6, -73), "hf": V(17, -79), "hb": V(-4, -44), "pb": V(-1, 0.2), "hat": "lift",
		"hat_rot": -10.0, "face": "joy", "spark": 1.0, "tick_ph": 0.0, "gkf": "up"})
	var bow1 := gg({"top": V(5, -60), "head": V(10, -69), "hrot": 14.0, "hf": V(21, -52), "hb": V(-4, -43), "pb": V(-1, 0.2),
		"hat": "lift", "hat_rot": 60.0, "face": "joy", "tail_sw": 1.5, "gkf": "side"})
	var bow2 := gg({"hip": V(-1, -37), "top": V(7, -58), "head": V(13, -66), "hrot": 22.0, "hf": V(23, -46), "hb": V(-5, -42),
		"pb": V(-1, 0.2), "hat": "lift", "hat_rot": 85.0, "face": "joy", "tail_sw": 3.0, "gkf": "side"})
	sheet(W, "victory", [up0, bow1, bow2, bow1], 4.0, true, "Magno dourado vence (o da 10a): tira a cartola (estrelinhas) e faz a reverência de palco. Loop.")
	var en0 := gg({"hf": V(12, -78), "hb": V(-4, -44), "pb": V(-1, 0.2), "gkf": "up", "toef": V(12, -1), "toeb": V(-2, -1)})
	var en1 := gg({"hf": V(12, -80), "hb": V(-4, -44), "pb": V(-1, 0.2), "gkf": "up", "toef": V(12, -1), "toeb": V(-2, -1),
		"hat_off": V(0, -2), "hat_rot": -6.0, "face": "joy", "tail_sw": 0.8})
	sheet(W, "entrance", [en0, en1], 3.0, true, "Entrada da fase 1 (letreiro night_w3_entrance): de pé, a mão de trás nas costas, toca a aba da cartola dourada. Loop de 2 quadros.")
	var g0 := gg()
	var raise := gg({"hf": V(9, -79), "hb": V(9, -60), "gkf": "up", "tail_sw": 0.6})
	var mom := {"hip": V(0, -42), "top": V(-1.5, -70), "head": V(1, -82), "hrot": -6.0, "sf": V(0.5, -67), "sb": V(-4, -68),
		"hf": V(-4, -89), "hb": V(-24, -58), "pf": V(-1.0, -0.2), "pb": V(-0.3, 1.0), "toef": V(17, -1), "toeb": V(-9, -1),
		"shoeb": "ball", "kf": V(1.0, -0.1), "kb": V(1.0, 0.0), "hat": "hand", "tail_sw": 3.0, "face": "joy", "gkf": "up",
		"sheet_vy": 0.7}
	var tr := [g0, raise]
	for k in [0.0, 0.3, 0.55, 0.74]:
		var q := mom.duplicate()
		q["sheet_k"] = k
		tr.append(q)
	var m6 := mom.duplicate()
	m6["sheet_k"] = 0.6
	m6["smoke"] = 0.55
	m6["tail_sw"] = 1.5
	tr.append(m6)
	var m7 := g0.duplicate()
	m7["smoke"] = 0.2
	tr.append(m7)
	sheet(W, "transform", tr, 6.0, false, "O LENÇOL DE ENTRADA (fase 1, a entrada B3 da 10a: sheet_s 1,0 / 0,6): tira a cartola dourada, vira de boca para cima e o lençol estrelado sai em arco para cobrir o ringue (pico 5); a fumaça sobe e ele volta à guarda (7 = idle[0]).", {"peak_frame": 5})
	REG.by_data_id[W].actions["signature"] = W + "_vanish"
	REG.by_data_id[W].actions["rabbit"] = "night_w1_rabbit"

# ================================================================================================ O LENÇOL DO VULTO
const VW := 112
const VH := 104
const VPIV := Vector2i(56, 98)
const LONA := ["g0", "g1", "g2"]

## A área que a lona tem de cobrir: a união de tudo o que o vulto pode ser (corpo, os 4 capuzes com e sem viseira,
## camiseta) na guarda e nos golpes, inchada 2 px.
func vulto_mascara() -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(VW * VH)
	m.fill(0)
	var base := R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_%s.png"
	var arqs := []
	for ac in ["idle", "mt_idle", "block"]:   # a lona cobre o vulto na guarda (ele some antes do golpe e reaparece já batendo)
		arqs.append(base % [ac, "body"])
		for cut in ["short", "buzz", "volume", "bun"]:
			arqs.append(base % [ac, "head_" + cut])
			arqs.append(base % [ac, "head_%s_viseira" % cut])
		arqs.append(R + "assets/sprites/disciple/fight_player_%s_disc_top_tee.png" % ac)
	for f in arqs:
		if not FileAccess.file_exists(f):
			continue
		var im := Image.load_from_file(f)
		var n := im.get_width() / VW
		for i in n:
			for y in VH:
				for x in VW:
					if im.get_pixel(i * VW + x, y).a > 0.3:
						m[y * VW + x] = 1
	var out := m.duplicate()
	for y in VH:
		for x in VW:
			if m[y * VW + x] == 0:
				continue
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var xx := x + dx
					var yy := y + dy
					if xx >= 0 and yy >= 0 and xx < VW and yy < VH:
						out[yy * VW + xx] = 1
	return out

## Forma do pano (o vulto debaixo da lona, como um fantasma de lençol): domo na cabeça, ombros, e alarga até o chão
## com a barra ondulada. A união da máscara fica toda por dentro. k = altura (1 = de pé .. 0 = no chão), w = abertura
## extra embaixo, ph = fase da onda da barra e das dobras (andam a cada quadro).
func pano(m: PackedByteArray, k: float, w: float, ph: int, arr := 0.0) -> Image:
	var im := Image.create_empty(VW, VH, false, Image.FORMAT_RGBA8)
	var ext := {}
	var ytop := VH
	for y in VH:
		var x0 := -1
		var x1 := -1
		for x in VW:
			if m[y * VW + x] == 1:
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 >= 0:
			ext[y] = [x0, x1]
			ytop = mini(ytop, y)
	var chao := VPIV.y
	var alt := float(chao - ytop) + 2.0
	# perfil: meia-largura e centro por altura relativa t (0 chão .. 1 topo), sempre crescendo para baixo
	var nT := 64
	var hw := []
	var ce := []
	for i in nT + 1:
		var t := float(i) / float(nT)
		var yy := chao - int(round(t * (alt - 2.0)))
		var a0 := 999.0
		var a1 := -999.0
		for d in range(-4, 5):
			if ext.has(yy + d):
				a0 = minf(a0, float(ext[yy + d][0]))
				a1 = maxf(a1, float(ext[yy + d][1]))
		if a1 < 0.0:
			a0 = float(VPIV.x) - 4.0
			a1 = float(VPIV.x) + 4.0
		hw.append((a1 - a0) * 0.5 + 2.0)
		ce.append((a0 + a1) * 0.5)
	for i in range(nT - 1, -1, -1):
		hw[i] = maxf(hw[i], hw[i + 1] + 0.25)
	for _r in 3:
		for i in range(1, nT):
			ce[i] = (ce[i - 1] + ce[i] * 2.0 + ce[i + 1]) / 4.0
	var htot := alt * k
	for y in range(0, chao + 1):
		var t := float(chao - y) / maxf(htot, 1.0)
		if t > 1.0:
			continue
		var i := clampi(int(round(t * nT)), 0, nT)
		var meia: float = hw[i] + w * pow(1.0 - t, 2.0) + (1.0 - k) * 14.0 * (1.0 - t)
		# domo arredondado no alto
		if t > 0.86:
			meia *= sqrt(maxf(0.0, 1.0 - pow((t - 0.86) / 0.14, 2.0)))
		var meio: float = ce[i] + arr * t * t
		for x in range(int(floor(meio - meia)), int(ceil(meio + meia)) + 1):
			if x < 0 or x >= VW:
				continue
			var u := (float(x) + 0.5 - meio) / maxf(meia, 1.0)       # -1 esquerda (luz) .. 1 direita
			# a barra ondulada: o pano assenta em ondas que andam (ph)
			var onda := 1.6 * sin(float(x) * 0.55 + float(ph) * 1.4) + 1.0
			if y > chao - onda and absf(u) > 0.2:
				continue
			# dobras que descem do alto da cabeça e abrem em leque para a barra
			var leque := u * (0.4 + 1.6 * (1.0 - t))
			var fold := sin(leque * 5.5 + float(ph) * 0.8 * (1.0 - t))
			var lit := -u * 0.8 + fold * 0.55 + (t - 0.5) * 0.3
			var c := "g1"
			if lit > 0.62:
				c = "g3"
			elif lit > 0.12:
				c = "g2"
			elif lit < -0.55:
				c = "g0"
			if absf(u) > 0.93 and u > 0.0:
				c = "g0"
			if t < 0.025 and absf(u) < 0.7:
				c = "d2"                                             # o lado de dentro aparecendo na barra
			im.set_pixel(x, y, L.col(c))
	_pano_detalhes(im, k, ph)
	_contorno(im)
	return im

## Fita de lona (a capa voando): curva cúbica a -> b, largura w0 -> w1, com as dobras e a barra torta.
func fita(im: Image, a: Vector2, c1: Vector2, c2: Vector2, b: Vector2, w0: float, w1: float, ph: int) -> void:
	var n := 40
	var pts := []
	for i in n + 1:
		var t := float(i) / float(n)
		var u := 1.0 - t
		pts.append(a * u * u * u + c1 * 3.0 * u * u * t + c2 * 3.0 * u * t * t + b * t * t * t)
	for i in n:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var t := float(i) / float(n)
		var d := (p1 - p0)
		if d.length() < 0.01:
			continue
		d = d.normalized()
		var nn := Vector2(-d.y, d.x)
		var wt := lerpf(w0, w1, pow(t, 0.8)) + sin(t * 14.0 + float(ph)) * 0.9 * t
		for y in range(int(minf(p0.y, p1.y) - wt - 2), int(maxf(p0.y, p1.y) + wt + 3)):
			for x in range(int(minf(p0.x, p1.x) - wt - 2), int(maxf(p0.x, p1.x) + wt + 3)):
				if x < 0 or y < 0 or x >= VW or y >= VH:
					continue
				var q := Vector2(x + 0.5, y + 0.5) - p0
				var al := q.dot(d)
				if al < -0.6 or al > (p1 - p0).length() + 0.6:
					continue
				var sd := q.dot(nn)
				if absf(sd) > wt:
					continue
				var uu := sd / maxf(wt, 0.5)
				var fold := sin(uu * 3.0 + t * 10.0 + float(ph))
				var c := "g1"
				if uu < -0.5 or fold > 0.6:
					c = "g2"
				if fold > 0.9 and uu < 0.2:
					c = "g3"
				if uu > 0.7 or fold < -0.75:
					c = "g0"
				im.set_pixel(x, y, L.col(c))

func _pano_detalhes(im: Image, k: float, ph: int) -> void:
	var bb := Rect2i(VW, VH, 0, 0)
	var x0 := VW
	var x1 := -1
	var y0 := VH
	for y in VH:
		for x in VW:
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
				y0 = mini(y0, y)
	if x1 < 0:
		return
	var hgt := VPIV.y - y0
	# remendo azul de lona com os pontos claros (fica no ombro do pano, de pé; no chão vira uma faixa)
	var pc := Vector2i(x0 + (x1 - x0) * 2 / 3, y0 + int(hgt * 0.35))
	for y in range(pc.y - 3, pc.y + 4):
		for x in range(pc.x - 4, pc.x + 4):
			if x >= 0 and y >= 0 and x < VW and y < VH and im.get_pixel(x, y).a > 0.0:
				var bord := y == pc.y - 3 or y == pc.y + 3 or x == pc.x - 4 or x == pc.x + 3
				im.set_pixel(x, y, L.col("g3" if (bord and (x + y) % 2 == 0) else "b1"))
	# ilhós de metal na borda da esquerda
	for f in [0.3, 0.6]:
		var gy := y0 + int(hgt * f)
		var gx := -1
		for x in VW:
			if im.get_pixel(x, gy).a > 0.0:
				gx = x + 2
				break
		if gx > 0:
			for o in [[0, 0, "d2"], [1, 0, "g3"], [-1, 0, "g3"], [0, 1, "g3"], [0, -1, "g3"]]:
				im.set_pixel(gx + o[0], gy + o[1], L.col(o[2]))
	# a barra torta: a última linha mais escura e o dente
	for x in range(x0, x1 + 1):
		var yb := VPIV.y
		if im.get_pixel(x, yb).a > 0.0:
			im.set_pixel(x, yb, L.col("d2"))
	var dx := x0 + (x1 - x0) / 3 + ph % 3
	for yy in range(VPIV.y - 2, VPIV.y + 1):
		if dx >= 0 and dx < VW:
			im.set_pixel(dx, yy, Color(0, 0, 0, 0))

func _contorno(im: Image) -> void:
	var lst := []
	for y in VH:
		for x in VW:
			if im.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var xx: int = x + d.x
				var yy: int = y + d.y
				if xx >= 0 and yy >= 0 and xx < VW and yy < VH and im.get_pixel(xx, yy).a > 0.0:
					lst.append(Vector2i(x, y))
					break
	for q in lst:
		im.set_pixel(q.x, q.y, L.col("ink"))

## O pano voltando para o pescoço (a capa do traje): arrancado para trás e para cima, t = 0 (aberto) .. 1 (quase assentado).
func pano_voando(t: float, ph: int) -> Image:
	var im := Image.create_empty(VW, VH, false, Image.FORMAT_RGBA8)
	var nuca := V(52, 26)
	var fim := nuca.lerp(V(10, 14), 1.0 - t).lerp(V(40, 44), t)
	fita(im, nuca, nuca + V(-8, -18 + t * 10.0), fim + V(10, -16 + t * 12.0), fim, 2.0, lerpf(13.0, 6.0, t), ph)
	_contorno(im)
	return im

## A capa que sobe por trás dos ombros e passa por cima da cabeça (o 1º quadro: o corpo ainda aparece).
func pano_subindo(ph: int) -> Image:
	var im := Image.create_empty(VW, VH, false, Image.FORMAT_RGBA8)
	var nuca := V(50, 27)
	fita(im, nuca, V(40, 2), V(78, -4), V(84, 30), 3.0, 15.0, ph)
	_contorno(im)
	return im

func estrelas_vulto(im: Image, seed_: int, n: int) -> void:
	for i in n:
		var h := (seed_ * 73856093 + i * 19349663) & 0x7fffffff
		var x := 30 + h % 52
		var y := 40 + (h / 52) % 50
		estrela(im, x, y, "y2" if i % 2 == 0 else "p2")

func lencol_vulto() -> void:
	var m := vulto_mascara()
	var fr := []
	fr.append(pano_subindo(0))
	fr.append(pano(m, 1.0, 0.0, 1))
	fr.append(pano(m, 1.0, 2.0, 2))
	var f3 := pano(m, 0.55, 6.0, 3)
	estrelas_vulto(f3, 3, 3)
	fr.append(f3)
	var f4 := pano(m, 0.08, 12.0, 4)
	estrelas_vulto(f4, 4, 4)
	fr.append(f4)
	# do outro lado: o pano já no chão, sobe na forma do vulto e é arrancado para trás com ele acertando
	var f5 := pano(m, 0.08, 12.0, 5)
	fr.append(f5)
	fr.append(pano(m, 1.0, 2.0, 6))
	var f7 := pano_voando(0.0, 7)
	estrelas_vulto(f7, 7, 3)
	fr.append(f7)
	fr.append(pano_voando(0.6, 8))
	var f9 := Image.create_empty(VW, VH, false, Image.FORMAT_RGBA8)
	estrelas_vulto(f9, 9, 2)
	fr.append(f9)
	var rel := "ronda2a/vulto/vulto_lencol.png"
	DirAccess.make_dir_recursive_absolute((OUT + rel).get_base_dir())
	P.strip(fr).save_png(OUT + rel)
	REG.sprites["vulto_lencol"] = {"action": "lencol", "facing": "direita", "file": "res://assets/sprites/" + rel, "fps": 12.0,
		"frame_size": [VW, VH], "frames": 10, "loop": false, "pivot": [VPIV.x, VPIV.y], "who": "vulto", "mirror_ok": false,
		"hide_body": [2, 6], "jump_frame": 5, "show_body_frame": 7, "body_action": "jab",
		"note": "Fase 10b (Artista de Personagens): O LENÇOL (night_move.anim vulto_lencol, golpe da noite só visual). CAMADA POR CIMA do vulto, mesmo quadro e pivô das folhas de luta dele (112x104, 56,98); serve para qualquer look (cobre a união de corpo, capuzes e camiseta, sem troca de cor: é a LONA CINZA da capa do traje, g0/g1/g2, com o remendo azul, os ilhós e a barra torta). Quadros: 0 a capa sobe por trás e passa por cima da cabeça (o corpo ainda aparece); 1 cobre tudo; 2-4 ESCONDER O VULTO (hide_body 2..6): o pano desce achatando, estrelinhas, no chão; 5 (jump_frame) mover a camada E o vulto para o OUTRO LADO (na frente do adversário; vitória por pontos: o corner dele) com o pano no chão; 6 o pano sobe na forma do vulto; 7 (show_body_frame) o pano é arrancado para trás e o vulto APARECE já no quadro de contato do body_action (jab, hit_frame 1: o acerto/fx_fight_hit no hit_point de sempre); 8 o pano voando some no pontilhado; 9 só as estrelinhas. Nunca espelhar (o vulto luta virado para a direita). Gerador: make_sprites_fase10b.gd."}
	SHEETS["vulto_lencol"] = fr

# ================================================================================================ prancha
func vulto(acao: String, i: int) -> Image:
	var body: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_body.png" % acao)
	var head: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_head_short.png" % acao)
	var f := body.get_region(Rect2i(i * VW, 0, VW, VH))
	f.blend_rect(head.get_region(Rect2i(i * VW, 0, VW, VH)), Rect2i(0, 0, VW, VH), Vector2i.ZERO)
	return f

func prancha(path: String) -> void:
	var k := 2
	var ids := ["night_w3_idle", "night_w3_jab", "night_w3_heavy", "night_w3_hit_head", "night_w3_block", "night_w3_ko",
		"night_w3_ko_back", "night_w3_entrance", "night_w3_card", "night_w3_ja_vi", "night_w3_applause", "night_w3_victory",
		"night_w3_transform", "night_w3_p1_idle", "night_w3_p1_jab", "night_w3_p1_hit", "night_w3_p1_ko", "night_w3_p1_warn",
		"night_w3_p1_vanish", "night_w3_p1_victory", "night_w3_p1_transform", "vulto_lencol"]
	var rows := []
	var W := 1200
	for id in ids:
		var e: Dictionary = REG.sprites[id]
		var fw := int(e.frame_size[0])
		var fh := int(e.frame_size[1])
		var fr: Array = SHEETS[id] if SHEETS.has(id) else P.frames_of(OUT + str(e.file).replace("res://assets/sprites/", ""), fw)
		rows.append([id, fr, fw, fh, e])
		W = maxi(W, 220 + fr.size() * (fw * k + 6))
	var H := 150
	for r in rows:
		H += int(r[3]) * k + 12
	H += 520
	var antes := []
	if AMOSTRA != "" and FileAccess.file_exists(AMOSTRA + "z_cg.png"):
		antes = [P.load_png(AMOSTRA + "z_cg.png"), P.load_png(AMOSTRA + "z_cs.png")]
		H += 60 + maxi((antes[0] as Image).get_height(), (antes[1] as Image).get_height()) + 40
	var im: Image = L.blank(W, H)
	im.fill(L.col("d1"))
	L.text(im, "10B - O CHEFE DA CHAVE MUNDIAL: CORNÉLIO (NIGHT_W3) E O MAGNO DOURADO DA FASE 1 (NIGHT_W3_P1), O MAGNO SUGADO E O LENÇOL DO VULTO - 2X", 10, 8, "y1", 2)
	L.text(im, "GERADO POR CÓDIGO: make_sprites_elenco.gd (modo viloes10b) + poses_10b.py + viloes10b_lib.gd + make_sprites_fase10b.gd. QUADRO 128X136 PIVÔ 64,130 (O MOMENTO: 192X136, PIVÔ 148,130; O LENÇOL: 112X104 DO VULTO). VIRADOS PARA A ESQUERDA. LINHA VERMELHA = CHÃO. FAIXA AMARELA = QUADRO DE PICO.", 10, 34, "g3", 1)
	# retratos
	var px := 10
	for pid in ["portrait_night_w3", "portrait_night_w3_silhouette", "portrait_night_w3_p1", "portrait_night_w1"]:
		var pf := OUT + "opponents/%s.png" % pid
		if pid == "portrait_night_w1":
			pf = R + "assets/sprites/opponents/portrait_night_w1.png"
		if FileAccess.file_exists(pf):
			var pi: Image = P.load_png(pf)
			pi.resize(96, 96, Image.INTERPOLATE_NEAREST)
			im.blit_rect(pi, Rect2i(0, 0, 96, 96), Vector2i(px, 50))
			L.text(im, pid.replace("portrait_", "").to_upper(), px, 150, "cream", 1)
			px += 120
	var y := 170
	for r in rows:
		var fw: int = r[2]
		var fh: int = r[3]
		var e: Dictionary = r[4]
		L.text(im, str(r[0]).to_upper(), 10, y + 4, "cream", 1)
		L.text(im, "%d Q. %s FPS" % [(r[1] as Array).size(), str(e.fps)], 10, y + 18, "g3", 1)
		var x := 210
		var j := 0
		for f in r[1]:
			var big: Image = (f as Image).duplicate()
			big.resize(fw * k, fh * k, Image.INTERPOLATE_NEAREST)
			var bg: Image = L.blank(fw * k, fh * k)
			bg.fill(L.col("b0"))
			if str(r[0]) == "vulto_lencol":
				# o lençol por cima do vulto (o corpo some nos quadros do hide_body)
				var vb := vulto("jab" if j >= 7 else "idle", 1 if j >= 7 else 0)
				if j < 2 or j >= 7:
					vb.resize(fw * k, fh * k, Image.INTERPOLATE_NEAREST)
					bg.blend_rect(vb, Rect2i(0, 0, fw * k, fh * k), Vector2i.ZERO)
			bg.blend_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i.ZERO)
			var py := int(e.pivot[1]) * k
			for xx in fw * k:
				if big.get_pixel(xx, py).a == 0.0:
					bg.set_pixel(xx, py, L.col("r1"))
			if e.has("peak_frame") and int(e.peak_frame) == j:
				L.R(bg, 0, 0, fw * k, 2, "y1")
			if e.has("card_face"):
				var cf: Array = e.card_face[j]
				if cf.size() == 4:
					var cx := (int(e.pivot[0]) + int(cf[0])) * k
					var cy := (int(e.pivot[1]) + int(cf[1])) * k
					for q in int(cf[2]) * k:
						bg.set_pixel(cx + q, cy, L.col("gr3"))
						bg.set_pixel(cx + q, cy + int(cf[3]) * k - 1, L.col("gr3"))
			im.blit_rect(bg, Rect2i(Vector2i.ZERO, bg.get_size()), Vector2i(x, y))
			x += fw * k + 6
			j += 1
		y += fh * k + 12
	# 1x e 3x: o Cornélio, o Magno dourado e o vulto no mesmo chão
	L.text(im, "EM 1X E 3X NO MESMO CHÃO: VULTO / MAGNO (10A) / MAGNO DOURADO / CORNÉLIO", 10, y + 4, "y1", 2)
	y += 30
	var lado := [vulto("idle", 0), P.frames_of(R + "assets/sprites/opponents/night_w1/night_w1_idle.png", TW)[0],
		SHEETS["night_w3_p1_idle"][0] if SHEETS.has("night_w3_p1_idle") else P.frames_of(OUT + "opponents/night_w3/night_w3_p1_idle.png", TW)[0],
		P.frames_of(OUT + "opponents/night_w3/night_w3_idle.png", TW)[0]]
	var piv := [VPIV, Vector2i(64, 130), Vector2i(64, 130), Vector2i(64, 130)]
	var strip1: Image = L.blank(420, 140)
	strip1.fill(L.col("b0"))
	L.R(strip1, 0, 131, 420, 9, "d2")
	var sx := 50
	for i in 4:
		var f: Image = lado[i]
		strip1.blend_rect(f, Rect2i(0, 0, f.get_width(), f.get_height()), Vector2i(sx - piv[i].x, 131 - piv[i].y))
		sx += 100
	im.blit_rect(strip1, Rect2i(0, 0, 420, 140), Vector2i(10, y))
	var s3: Image = strip1.duplicate()
	s3.resize(420 * 3, 140 * 3, Image.INTERPOLATE_NEAREST)
	var cut := mini(W - 450, 1260)
	im.blit_rect(s3, Rect2i(0, 0, cut, 420), Vector2i(440, y))
	y += 440
	if antes.size() == 2:
		L.text(im, "ANTES (AMOSTRA APROVADA) E DEPOIS (FOLHA FINAL): GUARDA EM 6X, DIRETO EM 5X. ORELHA COM VOLUME DE PELO E BALANÇO, CAPA COM A BARRA SOLTA, COXA DE SALTO E PÉ COMPRIDO COM O TUFO, RABINHO", 10, y, "y1", 2)
		y += 30
		var depois := [zoom_bb(P.frames_of(OUT + "opponents/night_w3/night_w3_idle.png", TW)[0], 6),
			zoom_bb(P.frames_of(OUT + "opponents/night_w3/night_w3_jab.png", TW)[1], 5)]
		var xx := 10
		for i in 2:
			for img in [antes[i], depois[i]]:
				var ii: Image = img
				im.blit_rect(ii, Rect2i(0, 0, ii.get_width(), ii.get_height()), Vector2i(xx, y + 16))
				xx += ii.get_width() + 14
			L.text(im, "ANTES / DEPOIS", xx - 200, y, "cream", 1)
			xx += 30
		y += 16 + maxi(maxi((antes[0] as Image).get_height(), (antes[1] as Image).get_height()), 700) + 20
	im.get_region(Rect2i(0, 0, W, mini(y, H))).save_png(path)

func zoom_bb(f: Image, k: int) -> Image:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in f.get_height():
		for x in f.get_width():
			if f.get_pixel(x, y).a > 0.3:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	var r := Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1).grow(3)
	var bg: Image = L.blank(r.size.x, r.size.y)
	bg.fill(L.col("b0"))
	bg.blend_rect(f, r, Vector2i.ZERO)
	bg.resize(r.size.x * k, r.size.y * k, Image.INTERPOLATE_NEAREST)
	return bg

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	OUT = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	VB = load(R + "tools/art/viloes10b_lib.gd").new(L, P, R)
	M = VB.M
	REG = JSON.parse_string(FileAccess.get_file_as_string(OUT + "fase10b_viloes.json"))
	NOTE["night_w3"] = str(REG.sprites["night_w3_jab"].note).split(" Ação")[0]
	NOTE["night_w3_p1"] = str(REG.sprites["night_w3_p1_jab"].note).split(" Ação")[0]
	for row in VB.HEAD_CORN:
		if (row as String).length() != (VB.HEAD_CORN[0] as String).length():
			print("AVISO cabeça do Cornélio com linha de largura errada")
	magno()
	cornelio()
	lencol_vulto()
	var f := FileAccess.open(OUT + "fase10b_viloes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(REG, "\t"))
	f.close()
	if args.size() > 3:
		AMOSTRA = args[3].replace("\\", "/").trim_suffix("/") + "/"
	if args.size() > 2:
		prancha(args[2])
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("ok fase10b: %d entradas" % REG.sprites.size())
	quit()
