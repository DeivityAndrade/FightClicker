extends SceneTree
## Fase 11a (Artista de Personagens): AMOSTRA do JOHN BULLET MAIS VELHO, o último adversário. Não é a folha completa.
## Padrão: .claude/skills/padrao-personagem/SKILL.md. Pedido: docs/cutscenes/reencontro-final.md ("O John mais velho") e
## docs/fases/fase11-escopo.md (luta no próprio dojo; luva = um par IGUAL à luva velha, também remendado, aprovado pelo dono).
##
## O que muda em relação ao John da 6a (identidade("primeiro") em personagem_lib.gd) — SÓ a cabeça e a luva:
##  - mesmo corpo (medidas de braço/perna, ombro, quadril, calção azul, regata, tênis) e as MESMAS poses do John jovem;
##  - cabeça com o mesmo contorno e o mesmo topete, mas grisalha (g0 com fios g2, têmporas g2 salpicadas), sobrancelha
##    mais pesada (4 px), ruga na testa no lugar do esparadrapo, pé de galinha, sulco ao lado da boca e barba por fazer
##    (pontilhado g1 no queixo e na mandíbula);
##  - luva: o mesmo desenho e as mesmas cores r0/r1/r2 da luva velha, mas o remendo (fita g3/cream) fica nos NÓS DOS DEDOS,
##    não do lado do polegar: é outro par, igual, remendado em outro lugar. Feito por cache de mapa (nada muda na lib).
##  - sem símbolo da escola. Nada de verde, sombra preta, dourado, bala ou sangue. Paleta do jogo, sem modulate.
##
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase11_john.gd -- <repo>
## Grava: docs/arte/mockups/fase11_john_amostra.png (prancha) e, para conferência, <tmp>/john_velho_*.png (quadros soltos).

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

	var bo := old_build()
	var by := young_build()
	var tmp := ProjectSettings.globalize_path("res://")

	# --- quadros
	var y_idle: Image = P.load_png(ROOT + "assets/sprites/fight/fight_player_idle.png").get_region(Rect2i(0, 0, FW, FH))
	var y_heavy: Image = P.load_png(ROOT + "assets/sprites/fight/fight_player_heavy.png").get_region(Rect2i(2 * FW, 0, FW, FH))
	var y_ges: Array = P.frames_of(ROOT + "assets/sprites/fight/fight_player_gesture.png", FW)
	var o_idle := []
	for i in 4:
		o_idle.append(frame(bo, idle_pose(i), "velho idle[%d]" % i))
	var o_smile := frame(bo, idle_pose(0, "smile"), "velho guarda smile")
	var o_heavy := []
	for i in 5:
		o_heavy.append(frame(bo, heavy_pose(i), "velho heavy[%d]" % i))
	var o_ges := []
	for i in 8:
		var im := frame(bo, gesture_pose(i, bo), "velho gesto[%d]" % i)
		o_ges.append(im)
	# conferência: a mão da frente e o hit_point do golpe forte batem com o manifest (mesmas poses -> mesmos alvos do IK)
	var chk := young_build()
	frame(chk, heavy_pose(2), "jovem heavy[2] (conferência)")
	for l in P.log_lines:
		if "fora" in l or "AVISO" in l:
			print(l)
	P.strip(o_idle).save_png(tmp + "john_velho_idle.png")
	P.strip(o_ges).save_png(tmp + "john_velho_gesto.png")
	P.strip(o_heavy).save_png(tmp + "john_velho_heavy.png")
	o_smile.save_png(tmp + "john_velho_guarda_smile.png")

	# --- rostos 8x (conferência)
	var heads: Image = L.blank(4 * 30 * 8, 26 * 8)
	var hi := 0
	for fr in [y_idle, o_idle[0], o_smile, o_ges[1]]:
		var c: Image = (fr as Image).get_region(Rect2i(int(PIV.x) + 5 - 14, int(PIV.y) - 71 - 12, 30, 26))
		heads.blit_rect(P.scaled(c, 8), Rect2i(0, 0, 240, 208), Vector2i(hi * 240, 0))
		hi += 1
	heads.save_png(tmp + "john_rostos_8x.png")

	# --- prancha
	var W := 1290
	var H := 1130
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "d1")
	L.text(img, "FASE 11A - JOHN BULLET MAIS VELHO (AMOSTRA)", 16, 10, "white", 2, "ink")
	label(img, "MESMO CORPO, MESMAS POSES E MESMA SILHUETA. MUDAM A CABECA (GRISALHO, BARBA POR FAZER, RUGAS, SOBRANCELHA PESADA) E O REMENDO DA LUVA.", 16, 32, "g3")

	# 1) cena em 1x e 2x: John jovem (esquerda, ponto do jogador) x John mais velho (direita, ponto do adversário)
	var sc_rect := Rect2i(121, 124, 400, 210)
	var sc := stage(sc_rect, 321)
	put_fighter(sc, y_idle, Vector2i(296 - sc_rect.position.x, 318 - sc_rect.position.y), false)
	put_fighter(sc, o_idle[0], Vector2i(346 - sc_rect.position.x, 318 - sc_rect.position.y), true)
	label(img, "1X NO DOJO (PONTOS DE LUTA 296 E 346)", 16, 52)
	blit(img, sc, 16, 64)
	label(img, "ESQUERDA: JOVEM (6A)", 16, 64 + 214, "g3")
	label(img, "DIREITA: MAIS VELHO", 16, 64 + 226, "y1")
	label(img, "LAMPADA A LAPIS E LUZ AMARELA:", 16, 64 + 246, "g2")
	label(img, "SO SUGESTAO DE PALCO (DIRETOR DE ARTE)", 16, 64 + 258, "g2")
	label(img, "2X", 432, 52)
	blit(img, P.scaled(sc, 2), 432, 64)

	# 2) guarda 3x (jovem, velho, velho sorrindo) e golpe forte 3x (contato, hit_frame 2)
	var y1 := 510
	label(img, "GUARDA 3X: JOVEM / VELHO / VELHO COM SORRISO (R9)", 16, y1)
	blit(img, tile(y_idle, true, 3, 50, 92, -3), 16, y1 + 14)
	blit(img, tile(o_idle[0], true, 3, 50, 92, -3), 16 + 152, y1 + 14)
	blit(img, tile(o_smile, true, 3, 50, 92, -3), 16 + 304, y1 + 14)
	var hx := 486
	label(img, "GOLPE FORTE, QUADRO DE CONTATO (HIT_FRAME 2) 3X: JOVEM / VELHO", hx, y1)
	blit(img, tile(y_heavy, true, 3, 78, 92, -14), hx, y1 + 14)
	blit(img, tile(o_heavy[2], true, 3, 78, 92, -14), hx + 244, y1 + 14)
	label(img, "1X", hx + 490, y1 + 14)
	blit(img, tile(o_heavy[2], true, 1, 78, 92, -14), hx + 490, y1 + 26)
	var hseq: Image = L.blank(5 * 60, 92)
	for i in 5:
		hseq.blit_rect(tile(o_heavy[i], true, 1, 60, 92, -8), Rect2i(0, 0, 60, 92), Vector2i(i * 60, 0))
	label(img, "OS 5 QUADROS 1X", hx + 490, y1 + 130)
	blit(img, hseq, hx + 490, y1 + 142)

	# 3) gesto dos dois toques: 8 quadros 1x (velho e jovem) + 3 quadros-chave 3x
	var y2 := 820
	label(img, "GESTO 'FECHO E DOIS TOQUES', 8 QUADROS 1X", 16, y2)
	label(img, "TOQUES EM 5 E 7 (A FAISCA E O FX DO JOGO, FORA DO SPRITE)", 16, y2 + 10, "g2")
	for i in 8:
		blit(img, tile(o_ges[i], true, 1, 48, 92), 16 + i * 52, y2 + 24)
		label(img, str(i), 16 + i * 52 + 2, y2 + 24 + 94, "g2")
	label(img, "JOVEM, O MESMO GESTO", 16, y2 + 134, "g3")
	for i in 8:
		blit(img, tile(y_ges[i], true, 1, 48, 92), 16 + i * 52, y2 + 146)
	var kx := 460
	label(img, "3X: 1 MORDE O FECHO / 5 1O TOQUE / 7 2O TOQUE", kx, y2)
	var ki := 0
	for i in [1, 5, 7]:
		blit(img, tile(o_ges[i], true, 3, 48, 92), kx + ki * 154, y2 + 14)
		ki += 1

	img.save_png(ROOT + "docs/arte/mockups/fase11_john_amostra.png")
	print("ok: prancha gravada")
	quit()
