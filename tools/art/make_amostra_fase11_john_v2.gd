extends SceneTree
## Fase 11a (Artista de Personagens): AMOSTRA v2 do JOHN BULLET MAIS VELHO. Pedido do dono sobre a v1 (commit 741cd533):
## "mais idade visível; em 1x quase não difere do jovem". A v1 (make_amostra_fase11_john.gd) NÃO muda; este script a
## reproduz (cabeça v1) só para comparar jovem / v1 / v2.
## O que a v2 muda (mantendo topete, regata, calção azul, luva velha remendada nos nós dos dedos e o gesto dos dois toques):
##  - cabeça: grisalho forte nas têmporas e laterais (g2 com fios g3), topo g0 com fios g1 (não fica branco), barba marcada
##    (g1 cheia na mandíbula, buço e queixo, com luz g2), rugas na testa, pé de galinha, olheira, maçã funda e sulco;
##  - corpo encorpado: ombro x1,10, quadril x1,14, barriga 1,6 px, braço e perna um pouco mais grossos (comprimentos iguais);
##  - postura plantada: base 4 px mais larga, quadril e ombros 1 px mais baixos (ombro caído, joelho mais dobrado).
##    As MÃOS por quadro continuam as do manifest (IK), então hit_frame/hit_point/tap_points/pivô seguem valendo.
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase11_john_v2.gd -- <repo>
## Grava: docs/arte/mockups/fase11_john_amostra_v2.png e, para conferência, <tmp>/john_v2_*.png.

var ROOT := "E:/Fightclicker/"
var L
var P
var M: Dictionary

const FW := 112
const FH := 104
const PIV := Vector2(56, 98)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ cabeça (vista de luta, perfil virado à direita)
## Mesmo contorno, tamanho e âncora (7,8) do PRIMEIRO_HEAD_SIDE. Chaves novas: G = fio grisalho (g1), Z = barba por fazer (g1, esparsa, só mandíbula/queixo/buço).
## S (sombra da pele) faz as rugas; o esparadrapo (P) sai e vira uma ruga de testa.
const OLD_HEAD_SIDE := [
	"........hHH...",
	"....HHHHhHHH..",
	"..HHHhHhHHHH..",
	".HHHhhGhhHHHG.",
	".HHGHHHHGHHHHH",
	"HGHHHHHssSSl..",
	"GHGHHHsbbbbl..",
	"HGHEEssSsesl..",
	"GHGEsEsssssl..",
	".GHEEssssssll.",
	"HHGHsssssssss.",
	"..HSZsZsSsZs..",
	"...SSZsZsmZs..",
	"....SSZsZss...",
	".....SSZsZ....",
]
const OLD_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GHGHHHsssbbl..", 7: "HGHEEssbbxsl..", 12: "...SSZsZxWWx..", 13: "....SSZsZxx..."},
	"smile": {7: "HGHEEssSsxsl..", 11: "..HSZsZsSsxs..", 12: "...SSZsZssxs..", 13: "....SSZsxxs..."},
}

## Remendo do 2º par: nos nós dos dedos, por orientação (i, j, chave). t = g3, T = cream (as mesmas cores da fita da velha).
const PATCH := {
	"up": [[5, 2, "t"], [6, 2, "T"], [5, 3, "t"], [6, 3, "T"], [7, 3, "t"]],
	"diag": [[6, 2, "t"], [7, 2, "T"], [6, 3, "t"], [7, 3, "T"], [8, 3, "t"]],
	"side": [[8, 3, "t"], [9, 3, "T"], [8, 4, "t"], [9, 4, "T"], [8, 5, "t"]],
	"diagdown": [[6, 4, "t"], [7, 4, "T"], [6, 5, "t"], [7, 5, "T"], [6, 6, "t"]],
	"down": [[5, 7, "t"], [6, 7, "T"], [5, 8, "t"], [6, 8, "T"], [7, 8, "t"]],
}

func old_build() -> Dictionary:
	var o: Dictionary = P.identidade("primeiro")
	o.merge({"glove": "old", "glove_ramp": ["r0", "r1", "r2"],
		"hair": ["d2", "g0"], "brow": "d1",
		"head_side": OLD_HEAD_SIDE, "faces_side": OLD_FACES_SIDE,
		"head_legend_extra": {"P": "white", "W": "white", "G": "g1", "K": "d1", "Z": "g1"}}, true)
	var b: Dictionary = P.build(o)
	# o 2º par: mesmo mapa, remendo em outro lugar (cache da lib, chave "tipo|old")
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
	return b

func young_build() -> Dictionary:
	var o: Dictionary = P.identidade("primeiro")
	o.merge({"glove": "old", "glove_ramp": ["r0", "r1", "r2"]}, true)
	return P.build(o)


## ---------------------------------------------------------------- v2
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
const V2_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GGJGGHSsSbbl..", 7: "GJGEEsSbbxsl..", 12: "...SZZYZxWWx..", 13: "....SZYZZxx..."},
	"smile": {7: "GJGEEsSSsxsl..", 12: "...SZZYZsZxs..", 13: "....SZYZxxs..."},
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

## Postura do mais velho sobre qualquer pose do jovem: base mais larga, quadril/ombros/cabeça 1 px abaixo. Mãos iguais.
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

# ================================================================ poses (as mesmas do John jovem)
func fpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1)}
	for k in o:
		p[k] = o[k]
	return p

func hands(id: String, i: int) -> Array:
	var h: Dictionary = M.sprites[id].hands[i]
	return [V(h.hand_front[0], h.hand_front[1]), V(h.hand_back[0], h.hand_back[1])]

func idle_pose(i: int, face := "normal") -> Dictionary:
	var ps := [fpose({"head": V(5, -71)}), fpose({"top": V(2, -62), "head": V(5, -72)}),
		fpose({"hip": V(0, -36), "top": V(2, -60), "head": V(5, -70)}), fpose({"hip": V(0, -36), "top": V(2, -61), "head": V(5, -71)})]
	var p: Dictionary = ps[i]
	var hh := hands("fight_player_idle", i)
	p["hf"] = hh[0]; p["hb"] = hh[1]; p["face"] = face
	return p

func heavy_pose(i: int) -> Dictionary:
	var ps := [fpose({"hip": V(-1, -36), "top": V(-2, -60), "head": V(1, -70)}),
		fpose({"hip": V(1, -37), "top": V(4, -61), "head": V(7, -71), "tw": 1.0, "shoeb": "ball"}),
		fpose({"hip": V(3, -37), "top": V(8, -60), "head": V(11, -70), "tw": 2.0, "shoeb": "ball", "sb": V(12, -59), "sf": V(7, -57), "gkb": "side"}),
		fpose({"hip": V(3, -37), "top": V(7, -60), "head": V(10, -70), "tw": 1.6, "shoeb": "ball", "sb": V(10, -59), "sf": V(6, -57), "gkb": "side"}),
		fpose({"hip": V(1, -37), "top": V(3, -61), "head": V(6, -71), "tw": 0.4})]
	var p: Dictionary = ps[i]
	var hh := hands("fight_player_heavy", i)
	p["hf"] = hh[0]; p["hb"] = hh[1]
	return p

## Gesto "fecho e dois toques" (cópia das poses de make_sprites_fase6a.gd, fight_gesture, sem mudar nada).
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
	if n > 0:
		var mo: Vector2 = P.mouth_offset(b, "side")
		p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
			var tooth: Vector2 = (ctx.hd + mo + V(2, 0)).round()
			var cuff: Vector2 = (ctx.hf + V(-4, 4)).round()
			lib.strap_tip(b, tooth, cuff, n)
	return p

func frame(b: Dictionary, p: Dictionary, tag: String) -> Image:
	return P.fight_frame(b, p, tag, Vector2i(FW, FH), PIV)

# ================================================================ fundo (recorte do dojo + lâmpada a lápis)
var dojo: Image

## Recorte do dojo com a lâmpada da garagem riscada a lápis e a luz amarela dela (só sugestão; o palco é do Diretor de Arte).
func stage(rect: Rect2i, lamp_x: int) -> Image:
	var im: Image = dojo.get_region(rect)
	if lamp_x < 0:
		return im
	# luz da lâmpada: poça de pontilhado y2 no piso + halo y1/y2 em volta do bulbo (paleta, sem modulate)
	var lx := lamp_x - rect.position.x
	var ly := 192 - rect.position.y
	for y in im.get_height():
		for x in im.get_width():
			var d := Vector2((x - lx) / 1.0, (y - ly) / 1.0).length()
			var bay: int = L.BAYER[y % 4][x % 4]
			if d < 9.0 and d > 3.5 and bay < 6:
				im.set_pixel(x, y, L.col("y2"))
			elif d < 15.0 and d >= 9.0 and bay < 2:
				im.set_pixel(x, y, L.col("y1"))
	# fio a lápis até o topo + bocal
	for y in range(0, ly - 4):
		L.P(im, lx + (1 if (y / 9) % 2 == 1 else 0), y, "g1")
	L.R(im, lx - 1, ly - 5, 3, 2, "g0")
	L.R(im, lx - 2, ly - 3, 5, 4, "y1")
	L.R(im, lx - 1, ly - 2, 3, 2, "y2")
	L.P(im, lx - 2, ly - 3, "y0"); L.P(im, lx + 2, ly - 3, "y0")
	# poça de luz no chão (elipse pontilhada clara sobre a madeira)
	var fy := 318 - rect.position.y + 2
	for y in range(fy - 7, fy + 6):
		for x in range(lx - 46, lx + 47):
			var e := pow((x - lx) / 46.0, 2.0) + pow((y - fy) / 6.5, 2.0)
			var bay2: int = L.BAYER[(y + 400) % 4][(x + 400) % 4]
			if e < 1.0 and bay2 < (5 if e < 0.45 else 2) and x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
				im.set_pixel(x, y, L.col("br3" if e > 0.45 else "y1"))
	return im

func put_fighter(dst: Image, fr: Image, foot: Vector2i, flip: bool) -> void:
	var f: Image = L.flipped(fr) if flip else fr
	var px := (FW - 1 - int(PIV.x)) if flip else int(PIV.x)
	dst.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(foot.x - px, foot.y - int(PIV.y)))

## Ladrilho: um quadro sobre o recorte do dojo (pés no chão do dojo em y 318), recortado e ampliado k vezes.
func tile(fr: Image, flip: bool, k: int, crop_w := 64, crop_h := 92, dx := 0) -> Image:
	var rx := 346 - crop_w / 2 + dx
	var bg := stage(Rect2i(rx, 318 - crop_h + 4, crop_w, crop_h), -1)
	put_fighter(bg, fr, Vector2i(346 - rx, crop_h - 4), flip)
	return P.scaled(bg, k)

func label(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func frame_box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	frame_box(dst, x, y, src.get_width(), src.get_height())

# ================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ROOT = args[0].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	dojo = P.load_png(ROOT + "assets/sprites/dojo/dojo_bg.png")
	var b1 := old_build()
	var b2 := v2_build()
	var tmp := ProjectSettings.globalize_path("res://")

	var y_idle: Image = P.load_png(ROOT + "assets/sprites/fight/fight_player_idle.png").get_region(Rect2i(0, 0, FW, FH))
	var y_heavy: Image = P.load_png(ROOT + "assets/sprites/fight/fight_player_heavy.png").get_region(Rect2i(2 * FW, 0, FW, FH))
	var y_ges: Array = P.frames_of(ROOT + "assets/sprites/fight/fight_player_gesture.png", FW)
	var v1_idle := frame(b1, idle_pose(0), "v1 idle")
	var v1_heavy := frame(b1, heavy_pose(2), "v1 heavy2")
	var v1_ges := []
	for i in 8:
		v1_ges.append(frame(b1, gesture_pose(i, b1), "v1 gesto[%d]" % i))
	var v2_idle := []
	for i in 4:
		v2_idle.append(frame(b2, aged(idle_pose(i)), "v2 idle[%d]" % i))
	var v2_smile := frame(b2, aged(idle_pose(0, "smile")), "v2 smile")
	var v2_heavy := []
	for i in 5:
		v2_heavy.append(frame(b2, aged(heavy_pose(i)), "v2 heavy[%d]" % i))
	var v2_ges := []
	for i in 8:
		v2_ges.append(frame(b2, aged(gesture_pose(i, b2)), "v2 gesto[%d]" % i))
	for l in P.log_lines:
		if "fora" in l or "AVISO" in l:
			print(l)
	P.strip(v2_idle).save_png(tmp + "john_v2_idle.png")
	P.strip(v2_heavy).save_png(tmp + "john_v2_heavy.png")
	P.strip(v2_ges).save_png(tmp + "john_v2_gesto.png")

	# rostos 8x: jovem / v1 / v2 / v2 sorriso
	var heads: Image = L.blank(4 * 240, 26 * 8)
	var hi := 0
	for fr in [y_idle, v1_idle, v2_idle[0], v2_smile]:
		var dy := 1 if hi >= 2 else 0
		var c: Image = (fr as Image).get_region(Rect2i(int(PIV.x) + 5 - 14, int(PIV.y) - 71 - 12 + dy, 30, 26))
		heads.blit_rect(P.scaled(c, 8), Rect2i(0, 0, 240, 208), Vector2i(hi * 240, 0))
		hi += 1
	heads.save_png(tmp + "john_v2_rostos_8x.png")

	var W := 1290
	var H := 1460
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11A - JOHN BULLET MAIS VELHO, AMOSTRA V2 (MAIS IDADE)", 16, 10, "white", 2, "ink")
	label(img, "V2: GRISALHO FORTE NAS TEMPORAS, BARBA MARCADA, ROSTO VINCADO, CORPO ENCORPADO, BASE MAIS LARGA E OMBRO CAIDO. TOPETE, REGATA, CALCAO, LUVA E GESTO IGUAIS.", 16, 32, "g3")

	# 1) cena 1x e 2x: jovem (discípulo/jogador) x v2
	var sc_rect := Rect2i(121, 124, 400, 210)
	var sc := stage(sc_rect, 321)
	put_fighter(sc, y_idle, Vector2i(296 - sc_rect.position.x, 318 - sc_rect.position.y), false)
	put_fighter(sc, v2_idle[0], Vector2i(346 - sc_rect.position.x, 318 - sc_rect.position.y), true)
	label(img, "1X NO DOJO: JOVEM X V2", 16, 52)
	blit(img, sc, 16, 64)
	label(img, "2X", 432, 52)
	blit(img, P.scaled(sc, 2), 432, 64)
	# fileira 1x: jovem / v1 / v2, todos virados para a esquerda
	label(img, "1X LADO A LADO: JOVEM / V1 / V2", 16, 290)
	var row: Image = L.blank(3 * 56, 92)
	var ri := 0
	for fr in [y_idle, v1_idle, v2_idle[0]]:
		row.blit_rect(tile(fr, true, 1, 56, 92, -4), Rect2i(0, 0, 56, 92), Vector2i(ri * 56, 0))
		ri += 1
	blit(img, row, 16, 302)
	label(img, "JOVEM", 22, 398, "g3"); label(img, "V1", 84, 398, "g2"); label(img, "V2", 140, 398, "y1")
	label(img, "LAMPADA A LAPIS: SO SUGESTAO", 200, 302, "g2")
	label(img, "DE PALCO (DIRETOR DE ARTE)", 200, 312, "g2")

	# 2) guarda 3x: jovem / v1 / v2 / v2 sorriso
	var y1 := 510
	label(img, "GUARDA 3X: JOVEM / V1 / V2 / V2 COM SORRISO (R9)", 16, y1)
	var gi := 0
	for fr in [y_idle, v1_idle, v2_idle[0], v2_smile]:
		blit(img, tile(fr, true, 3, 52, 92, -4), 16 + gi * 166, y1 + 14)
		gi += 1
	label(img, "ROSTOS 8X: JOVEM / V1 / V2 / V2 SORRINDO", 690, y1)
	var hs: Image = heads.get_region(Rect2i(0, 0, 960, 208))
	hs.resize(576, 125, Image.INTERPOLATE_NEAREST)
	blit(img, hs, 690, y1 + 14)
	label(img, "(REDUZIDO; O 8X INTEIRO SAI EM JOHN_V2_ROSTOS_8X.PNG)", 690, y1 + 144, "g2")

	# 3) golpe forte, contato 3x: jovem / v1 / v2 + v2 5 quadros 1x
	var y2 := 820
	label(img, "GOLPE FORTE, QUADRO DE CONTATO (HIT_FRAME 2) 3X: JOVEM / V1 / V2", 16, y2)
	var hi2 := 0
	for fr in [y_heavy, v1_heavy, v2_heavy[2]]:
		blit(img, tile(fr, true, 3, 78, 92, -14), 16 + hi2 * 244, y2 + 14)
		hi2 += 1
	label(img, "V2, OS 5 QUADROS 1X", 752, y2 + 14)
	var hseq: Image = L.blank(5 * 60, 92)
	for i in 5:
		hseq.blit_rect(tile(v2_heavy[i], true, 1, 60, 92, -8), Rect2i(0, 0, 60, 92), Vector2i(i * 60, 0))
	blit(img, hseq, 752, y2 + 26)

	# 4) gesto: 8 quadros 1x jovem / v1 / v2 + quadros-chave 3x v2
	var y3 := 1130
	label(img, "GESTO 'FECHO E DOIS TOQUES' 1X: JOVEM / V1 / V2", 16, y3)
	var gr := 0
	for seq in [y_ges, v1_ges, v2_ges]:
		for i in 8:
			blit(img, tile(seq[i], true, 1, 44, 92), 16 + i * 48, y3 + 14 + gr * 100)
		label(img, ["JOVEM", "V1", "V2"][gr], 404, y3 + 56 + gr * 100, ["g3", "g2", "y1"][gr])
		gr += 1
	label(img, "V2 2X: 1 MORDE O FECHO / 5 1O TOQUE / 7 2O TOQUE", 460, y3)
	var ki := 0
	for i in [1, 5, 7]:
		blit(img, tile(v2_ges[i], true, 2, 52, 92, -4), 460 + ki * 112, y3 + 14)
		ki += 1
	
	img.save_png(ROOT + "docs/arte/mockups/fase11_john_amostra_v2.png")
	print("ok: prancha v2 gravada")
	quit()
