extends SceneTree
## Fase 10a (Artista de Personagens): as FOLHAS GRANDES dos vilões da chave mundial e o COELHO, depois do modo "viloes10a"
## do make_sprites_elenco.gd (que faz as ações de luta e as reações). Corpo: viloes10a_lib.gd (a amostra aprovada,
## make_amostra_fase10a.gd, portada sem mudar o desenho). O cenário do Nonato (Ginásio da Rua 9) é do Diretor de Arte.
## Rodar a partir de uma pasta com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10a.gd -- <repo> <out> [prancha.png]
## Lê <out>/fase10a_viloes.json e <out>/opponents/... ; grava as folhas abaixo e acrescenta as entradas no mesmo JSON.
## Quadro 128x136, pivô (64,130) = entre os pés, na sola (o mesmo das ações de luta deles e das entradas do Ringue);
## virados para a ESQUERDA como no jogo (desenhados para a direita e espelhados). Folhas:
##   night_w1_warn       4 q. loop 8 fps  O AVISO (1 s antes do SUMIU!): a cartola sobe da cabeça e treme, risquinhos amarelos
##   night_w1_vanish     7 q. 10 fps      SUMIU! (assinatura, opp_block): some de baixo para cima numa nuvem de fumaça com
##                                        estrelinhas, só a cartola fica no ar (pico 3), e volta inteiro na guarda
##   night_w1_victory    4 q. loop 4 fps  vence: tira a cartola e faz a reverência de palco (substitui o victory do rig)
##   night_w1_entrance   2 q. loop 3 fps  de pé, a mão de trás nas costas, toca a aba da cartola e ergue 2 px (cumprimento)
##   night_w1_transform  8 q. 6 fps       O MOMENTO: tira a cartola, vira de boca para cima e o LENÇOL estrelado sai em arco
##                                        para cobrir o ringue (pico 5), a fumaça sobe e ele volta à guarda (7 = idle[0])
##   night_w1_rabbit     4 q. loop 2 fps  O COELHO sentado na cadeira da beira do ringue (sprite separado, 32x56, pivô 16,52
##                                        = o chão no meio da cadeira): pisca devagar e dá um tique na orelha
##   night_w2_entrance   2 q. loop 3 fps  de pé, reto, luvas baixas, olha as cadeiras vazias e acena com a cabeça
##   night_w2_transform  8 q. 6 fps       O MOMENTO: a MESURA à moda antiga (uma luva na faixa, a outra nas costas) para as
##                                        cadeiras que aplaudem (pico 5) e volta à guarda (7 = idle[0])

const TW := 128
const TH := 136
const DPIV := Vector2(63, 130)    # pivô do desenho virado para a direita
const RPIV := [64, 130]           # pivô registrado (depois do espelho)
var R := ""
var OUT := ""
var L
var P
var VL
var REG := {}
var NOTE := {}
var report := []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

const DEF := {
	"night_w1": {"s": 1.14, "lean": -1.0, "head_d": Vector2(0, -1), "neck_k": 1.08, "shk": 0.95, "stance": [2, -2], "toes": true},
	"night_w2": {"s": 1.1, "lean": 0.0, "head_d": Vector2(1, -1), "neck_k": 1.02, "shk": 1.18, "stance": [1, -2], "toes": false}}

## Pose no espaço do jogador (antes da escala) -> pose do corpo (o mesmo opp_pose do elenco, de pé). Mãos só x escala.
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
	top += ln
	sf += ln
	sb += ln
	head += ln + (d.head_d as Vector2)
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

## Mistura de duas poses já no espaço do corpo (números e vetores; o resto vem da 1ª).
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

func render(oid: String, p: Dictionary, tag: String, i: int) -> Image:
	var b: Dictionary = VL.build_fight(oid)
	VL.prep(oid, p, "big", i, Vector2i(TW, TH), DPIV)
	var im: Image = P.fight_frame(b, p, tag, Vector2i(TW, TH), DPIV)
	im = VL.post(oid, im)
	for x in TW:
		if im.get_pixel(x, 0).a > 0.0:
			report.append("AVISO %s: encosta na borda de cima (x %d)" % [tag, x])
			break
	for y in TH:
		if im.get_pixel(0, y).a > 0.0 or im.get_pixel(TW - 1, y).a > 0.0:
			report.append("AVISO %s: encosta na borda lateral (y %d)" % [tag, y])
			break
	im.flip_x()
	return im

func hands_of(p: Dictionary) -> Dictionary:
	var hf: Vector2 = p.get("hf", V(16, -60))
	var hb: Vector2 = p.get("hb", V(12, -62))
	return {"hand_front": [-roundf(hf.x), roundf(hf.y)], "hand_back": [-roundf(hb.x), roundf(hb.y)]}

## Gera a folha (lista de poses do corpo) e registra.
func sheet(oid: String, action: String, poses: Array, fps: float, loop: bool, ideia: String, extra := {}) -> void:
	var id := oid + "_" + action
	var frames := []
	var maos := []
	var i := 0
	for p in poses:
		frames.append(render(oid, p, "%s[%d]" % [id, i], i))
		maos.append(hands_of(p))
		i += 1
	var rel := "opponents/%s/%s.png" % [oid, id]
	DirAccess.make_dir_recursive_absolute((OUT + rel).get_base_dir())
	P.strip(frames).save_png(OUT + rel)
	var e := {"action": action, "facing": "esquerda", "file": "res://assets/sprites/" + rel, "fps": fps,
		"frame_size": [TW, TH], "frames": frames.size(), "hands": maos, "loop": loop, "pivot": RPIV,
		"note": "%s %s Fase 10a: make_sprites_fase10a.gd." % [NOTE[oid], ideia]}
	for k in extra:
		e[k] = extra[k]
	REG.sprites[id] = e
	REG.by_data_id[oid].actions[action] = id
	SHEETS[id] = frames

var SHEETS := {}

# ================================================================================================ MAGNO
## a guarda da amostra (mãos 20,-67 / 13,-76 depois da escala), no espaço do jogador
func gg(o := {}) -> Dictionary:
	var q := {"hf": V(17.5, -58.8), "hb": V(11.4, -66.7), "pf": V(-0.4, 1), "tail_sw": 0.0}
	for k in o:
		q[k] = o[k]
	return op("night_w1", q)

func magno() -> void:
	var W := "night_w1"
	# ---- AVISO: a cartola sobe e treme (loop enquanto o 1 s do sinal corre)
	var wv := []
	var offs := [[V(1, -3), 5.0], [V(-1, -4), -5.0], [V(1, -4), 4.0], [V(-1, -3), -4.0]]
	for i in 4:
		var up := 1.0 if i % 2 == 1 else 0.0
		wv.append(gg({"hip": V(0, -37 - up), "top": V(2, -61 - up), "head": V(5, -71 - up), "hf": V(17.5, -58.8 - up),
			"hb": V(11.4, -66.7 - up), "shoef": "ball" if up > 0.5 else "flat", "tail_sw": 0.6 * up,
			"hat_off": offs[i][0], "hat_rot": offs[i][1], "ticks": 1.0, "tick_ph": float(i % 2)}))
	sheet(W, "warn", wv, 8.0, true, "O AVISO (sinal da trava adv_sumico, tell_s 1 s): a cartola sobe da cabeça e treme, com os risquinhos amarelos; quem vê bate na volta. Loop.")
	# ---- SUMIU! (assinatura)
	var vs := []
	var vk := [[1.0, 0.0, 0], [0.8, 0.35, 1], [0.35, 0.85, 2], [0.0, 1.0, 3], [0.0, 0.75, 4], [0.55, 0.5, 5], [1.0, 0.12, 6]]
	for e in vk:
		var i: int = e[2]
		var crouch := 2.0 if i in [1, 2] else 0.0
		var q := gg({"hip": V(0, -37 + crouch), "top": V(2, -61 + crouch), "head": V(5, -71 + crouch),
			"hf": V(17.5, -58.8 + crouch), "hb": V(11.4, -66.7 + crouch), "vis": e[0], "smoke": e[1],
			"hat_off": V(0, -3) if i in [2, 3, 4] else (V(1, -3) if i == 0 else Vector2.ZERO), "hat_rot": 4.0 if i == 0 else 0.0,
			"tail_sw": 1.5 if i in [1, 5] else 0.0})
		vs.append(q)
	sheet(W, "vanish", vs, 10.0, false, "SUMIU! (assinatura, opp_block da trava adv_sumico): some de baixo para cima numa nuvem de fumaça com estrelinhas roxas e douradas; no pico (quadro 3) só a cartola fica no ar; volta inteiro na guarda (6 = idle).", {"peak_frame": 3})
	# ---- VITÓRIA: tira a cartola e faz a reverência
	var up0 := gg({"top": V(2, -62), "head": V(6, -73), "hf": V(17, -79), "hb": V(-4, -44), "pb": V(-1, 0.2), "hat": "lift",
		"hat_rot": -10.0, "face": "joy", "spark": 1.0, "tick_ph": 0.0, "gkf": "up"})
	var bow1 := gg({"top": V(5, -60), "head": V(10, -69), "hrot": 14.0, "hf": V(21, -52), "hb": V(-4, -43), "pb": V(-1, 0.2),
		"hat": "lift", "hat_rot": 60.0, "face": "joy", "tail_sw": 1.5, "gkf": "side"})
	var bow2 := gg({"hip": V(-1, -37), "top": V(7, -58), "head": V(13, -66), "hrot": 22.0, "hf": V(23, -46), "hb": V(-5, -42),
		"pb": V(-1, 0.2), "hat": "lift", "hat_rot": 85.0, "face": "joy", "tail_sw": 3.0, "gkf": "side"})
	var up1 := up0.duplicate()
	up1["tick_ph"] = 1.0
	sheet(W, "victory", [up0, bow1, bow2, bow1], 4.0, true, "Magno vence (substitui o victory do rig: com a cartola erguida ele não cabe no 112x104): tira a cartola (estrelinhas) e faz a reverência de palco, a cauda da casaca subindo; a mão de trás nas costas. Loop.")
	# ---- ENTRADA
	var en0 := gg({"hf": V(12, -78), "hb": V(-4, -44), "pb": V(-1, 0.2), "gkf": "up", "toef": V(12, -1), "toeb": V(-2, -1)})
	var en1 := gg({"hf": V(12, -80), "hb": V(-4, -44), "pb": V(-1, 0.2), "gkf": "up", "toef": V(12, -1), "toeb": V(-2, -1),
		"hat_off": V(0, -2), "hat_rot": -6.0, "face": "joy", "tail_sw": 0.8})
	sheet(W, "entrance", [en0, en1], 3.0, true, "Entrada (letreiro): de pé, reto, a mão de trás nas costas; toca a aba da cartola e ergue 2 px, com o meio sorriso. Loop de 2 quadros.")
	# ---- O MOMENTO (lençol)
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
	sheet(W, "transform", tr, 6.0, false, "O MOMENTO (moment.sheet, 1 s, só visual): tira a cartola, vira de boca para cima na mão erguida e o LENÇOL estrelado sai em arco para cobrir o ringue (pico 5, segurar enquanto a arena 'muda de lugar'); a fumaça sobe e ele volta à guarda (7 = idle[0] com um resto de fumaça).", {"peak_frame": 5})
	REG.by_data_id[W].actions["signature"] = W + "_vanish"
	# ---- O COELHO
	var fr := []
	for e in [[0, 0], [0, 0], [1, 0], [0, 1]]:
		var coe: Image = VL.coelho(e[0], e[1])
		fr.append(VL.coelho_na_cadeira(32, 56, 8, 52, coe))
	var rel := "opponents/night_w1/night_w1_rabbit.png"
	P.strip(fr).save_png(OUT + rel)
	REG.sprites["night_w1_rabbit"] = {"action": "rabbit", "facing": "frente", "file": "res://assets/sprites/" + rel, "fps": 2.0,
		"frame_size": [32, 56], "frames": 4, "loop": true, "pivot": [16, 52],
		"note": "O COELHO do Magno (10a, amostra aprovada: menor que um adulto, sentado de verdade numa cadeira dobrável da beira do ringue). Cinza, orelhas caídas até o ombro, barriga e focinho claros, braços cruzados, pálpebra pesada (tédio de quem já viu o truque), dentinhos e bigodes. Sprite separado com a cadeira e a sombra: pivô (16,52) = o chão no meio da cadeira (pôr na fileira de cadeiras da beira do ringue, ao lado de cadeiras vazias). Loop: parado, parado, pisca devagar, tique na orelha. Ninguém explica o coelho. Fase 10a: make_sprites_fase10a.gd."}
	REG.by_data_id[W].actions["rabbit"] = "night_w1_rabbit"
	SHEETS["night_w1_rabbit"] = fr

# ================================================================================================ NONATO
func gn(o := {}) -> Dictionary:
	var q := {"hf": V(23.6, -60), "hb": V(12.7, -66.4), "pf": V(-0.2, 1)}
	for k in o:
		q[k] = o[k]
	return op("night_w2", q)

func nonato() -> void:
	var W := "night_w2"
	var en0 := gn({"hf": V(13, -40), "hb": V(7, -42), "pf": V(-0.3, 1), "pb": V(-0.2, 1), "toef": V(12, -1), "toeb": V(-2, -1),
		"top": V(2, -62), "head": V(5, -72), "ph": 0.0})
	var en1 := en0.duplicate()
	en1["head"] = (en0.head as Vector2) + V(1, 1)
	en1["hrot"] = 9.0
	en1["ph"] = 1.0
	sheet(W, "entrance", [en0, en1], 3.0, true, "Entrada (letreiro): de pé, reto, luvas baixas, olha as cadeiras vazias e acena com a cabeça (fantasma sólido). Loop de 2 quadros.")
	# ---- O MOMENTO: a mesura
	var g0 := gn()
	var low := gn({"hf": V(16, -48), "hb": V(10, -52), "top": V(2, -62), "head": V(5, -72)})
	var U := gn({"hf": V(13.6, -44), "hb": V(-7.3, -41), "pb": V(-1.0, 0.2), "top": V(2, -62), "head": V(5, -72), "toef": V(12, -1), "toeb": V(-8, -1)})
	var B := {"hip": V(-1, -40), "top": V(5, -66), "head": V(12, -75), "hrot": 12.0, "sf": V(6, -63), "sb": V(2, -64),
		"hf": V(15, -46), "hb": V(-8, -45), "pf": V(-0.6, 1.0), "pb": V(-1.0, 0.2), "toef": V(13, -1), "toeb": V(-9, -1),
		"kf": V(1.0, 0.0), "kb": V(1.0, 0.0), "face": "normal"}
	# a mesura mais funda que a amostra no pico (o tronco desce mais um pouco), à moda antiga
	var B2 := B.duplicate()
	B2["hip"] = V(-3, -40)
	B2["top"] = V(10, -62)
	B2["head"] = V(19, -68)
	B2["hrot"] = 30.0
	B2["sf"] = V(11, -59)
	B2["sb"] = V(7, -60)
	B2["hf"] = V(15, -44)
	B2["hb"] = V(-9, -46)
	var tr := [g0, low, U, mix(U, B, 0.5), B, B2, mix(U, B, 0.4), g0]
	sheet(W, "transform", tr, 6.0, false, "O MOMENTO (moment.lights_1961, só visual): baixa a guarda, põe uma luva na faixa de campeão e a outra nas costas e faz a MESURA à moda antiga para as cadeiras vazias que aplaudem (pico 5, segurar enquanto as luzes acendem); levanta e volta à guarda (7 = idle[0]). O ginásio é do Diretor de Arte.", {"peak_frame": 5})

# ================================================================================================ prancha
func prancha(path: String) -> void:
	var ids := ["night_w1_idle", "night_w1_jab", "night_w1_heavy", "night_w1_hit", "night_w1_block", "night_w1_ko", "night_w1_warn",
		"night_w1_vanish", "night_w1_victory", "night_w1_entrance", "night_w1_transform", "night_w2_idle", "night_w2_jab",
		"night_w2_heavy", "night_w2_hit", "night_w2_ko", "night_w2_glow", "night_w2_pass_through", "night_w2_glow_off",
		"night_w2_victory", "night_w2_entrance", "night_w2_transform"]
	var k := 2
	var W := 10 * (TW * k + 6) + 220
	var rows := []
	for id in ids:
		var e: Dictionary = REG.sprites[id]
		var fw := int(e.frame_size[0])
		var fh := int(e.frame_size[1])
		var fr: Array = SHEETS[id] if SHEETS.has(id) else P.frames_of(OUT + str(e.file).replace("res://assets/sprites/", ""), fw)
		rows.append([id, fr, fw, fh, e])
	var H := 60
	for r in rows:
		H += 136 * k + 10
	H += 140
	var im: Image = L.blank(W, H)
	im.fill(L.col("d1"))
	L.text(im, "10A - FOLHAS DOS VILÕES DA CHAVE MUNDIAL (MAGNO SUMIÇO NIGHT_W1, SEU NONATO NIGHT_W2) EM 2X, QUADRO 128X136 PIVÔ 64,130", 10, 8, "y1", 2)
	L.text(im, "GERADO POR CÓDIGO: make_sprites_elenco.gd (modo viloes10a) + poses_10a.py + viloes10a_lib.gd + make_sprites_fase10a.gd. VIRADOS PARA A ESQUERDA. LINHA VERMELHA = CHÃO (PIVÔ).", 10, 34, "g3", 1)
	var y := 60
	for r in rows:
		var fw: int = r[2]
		var fh: int = r[3]
		var e: Dictionary = r[4]
		L.text(im, str(r[0]).to_upper(), 10, y + 4, "cream", 1)
		var x := 210
		var j := 0
		for f in r[1]:
			var big: Image = (f as Image).duplicate()
			big.resize(fw * k, fh * k, Image.INTERPOLATE_NEAREST)
			var bg: Image = L.blank(fw * k, fh * k)
			bg.fill(L.col("b0"))
			bg.blend_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i.ZERO)
			var py := int(e.pivot[1]) * k
			for xx in fw * k:
				if bg.get_pixel(xx, py).a > 0.0 and big.get_pixel(xx, py).a == 0.0:
					bg.set_pixel(xx, py, L.col("r1"))
			if e.has("peak_frame") and int(e.peak_frame) == j:
				L.R(bg, 0, 0, fw * k, 2, "y1")
			im.blit_rect(bg, Rect2i(Vector2i.ZERO, bg.get_size()), Vector2i(x, y + (136 - fh) * k))
			x += fw * k + 6
			j += 1
		y += 136 * k + 10
	# o coelho na cadeira, ao lado do Magno em 1x e 3x
	var cx := 10
	var rb: Array = SHEETS["night_w1_rabbit"]
	for f in rb:
		var b3: Image = (f as Image).duplicate()
		b3.resize(32 * 3, 56 * 3, Image.INTERPOLATE_NEAREST)
		var bg3: Image = L.blank(96, 168)
		bg3.fill(L.col("b0"))
		bg3.blend_rect(b3, Rect2i(0, 0, 96, 168), Vector2i.ZERO)
		im.blit_rect(bg3, Rect2i(0, 0, 96, 168), Vector2i(cx, y - 40))
		cx += 102
	im.save_png(path)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	OUT = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	VL = load(R + "tools/art/viloes10a_lib.gd").new(L, P, R)
	REG = JSON.parse_string(FileAccess.get_file_as_string(OUT + "fase10a_viloes.json"))
	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R + "assets/sprites/manifest.json"))
	NOTE["night_w1"] = str(REG.sprites["night_w1_jab"].note).split(" Ação")[0]
	NOTE["night_w2"] = str(REG.sprites["night_w2_jab"].note).split(" Ação")[0]
	magno()
	nonato()
	var f := FileAccess.open(OUT + "fase10a_viloes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(REG, "\t"))
	f.close()
	if args.size() > 2:
		prancha(args[2])
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("ok fase10a: %d entradas" % REG.sprites.size())
	quit()
