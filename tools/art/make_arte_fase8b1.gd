extends SceneTree
## Fase 8b1 (Diretor de Arte): Liga Nacional. PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b1.gd              (sprites + mockups)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b1.gd -- --no-assets  (só mockups)
## Depois: python tools/art/manifest_8b1.py (lê tools/art/fase8b1_sprites.json, que este script grava).
## Grava:
##   assets/sprites/fight/arena_nacional_bg|crowd_back|crowd_front|ropes_side.png  (ginásio nacional coberto, telão, TV)
##   assets/sprites/fight/arena_nacional_screen_scan.png                            (vidro/linhas do telão por cima do retrato)
##   assets/sprites/ui/belt_national_big.png, fight/belt_national_raised.png, ui/icon_belt_national(_9).png (cinturão nacional)
##   assets/sprites/center/wall_poster_league_national_center.png + ui/ui_poster_league_national_zoom.png (cartaz/convite)
##   assets/sprites/ui/adv_cold_read|adv_oak_leg|adv_champion (16 e _9)                (passivas dos nacionais)
##   assets/sprites/ui/ui_banner_opp_cold_read|opp_oak_leg|opp_sub_escape.png        (sinais da §3.1, opcionais)
##   docs/arte/mockups/fase8b1_*.png
## Contrato da arena = o das outras (manifest fight_layout): 640x360, y 0..45 ink liso (HUD), pés em y 318, pivôs 296/346,
## chão livre x 200..440, público da frente só nos cantos. MESMA geometria de ringue da arena regional (lona, postes, cordas).
## Textos provisórios [ROT] nas constantes TXT_* (Roteirista: trocar e rodar de novo).
## Retratos: se o Artista de Personagens já gravou portrait_opp_nac_champ.png, o cartaz usa ele (foto em 2 tons); senão um busto
## provisório. Rodar de novo quando o retrato chegar.

const TXT_LEAGUE := "LIGA NACIONAL"          # [ROT]
const TXT_ARENA := "ARENA NACIONAL"          # [ROT] arena_nacional_name
const TXT_TV := "TV NACIONAL"                # [ROT]
const TXT_SPONSOR := "COLCHÕES SONECA"       # patrocinador da saia do ringue (inventado, Roteirista)
const TXT_COLD_READ := "LEU O CONTRA"        # fight_opp_block_adv_cold_read [ROT]
const TXT_OAK_LEG := "PERNA DE PAU"          # fight_opp_block_adv_oak_leg [ROT]
const TXT_SUB_ESCAPE := "SAIU DA CHAVE"      # sinal da finalização (campeão, James) [ROT]
const CHAMP_ID := "opp_nac_champ"

var ROOT := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var F := {}
var META := {}
var CHECKS := []

# ---------------------------------------------------------------- geometria do ringue (igual à arena regional)
const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const ROPE_C := [["b1", "b2"], ["g3", "white"], ["r1", "r2"]]
const SKIRT_BOT := 357
const CROWD_Y := 180
const ROPES_Y := 196
const SPOT_C := Vector2(320, 300)
# telão: moldura e as 2 vagas de retrato (32x32, 1x). O fundo já traz silhuetas; a tela de luta pode pôr os retratos por cima.
const SCREEN := Rect2i(226, 52, 188, 74)          # moldura inteira
const SCREEN_IN := Rect2i(231, 57, 178, 56)       # vidro
const SLOT_P := Vector2i(248, 66)                 # canto de cima à esquerda, retrato do jogador (32x32)
const SLOT_O := Vector2i(360, 66)                 # retrato do adversário (32x32, espelhado: olha para a esquerda)

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	OUT = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	NO_ASSETS = OS.get_cmdline_user_args().has("--no-assets")
	L = load("res://tools/art/pixel_lib.gd").new()
	make_arena()
	make_passive_icons()
	make_banners()
	make_belt()
	make_poster()
	if not NO_ASSETS:
		var f := FileAccess.open(ROOT + "tools/art/fase8b1_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	mock_arena()
	mock_arte()
	for c in CHECKS:
		print(c)
	print("8b1: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; mockups em ", MOCK)
	quit()

# ================================================================== util (os mesmos da 8a1)
func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func save_sheet(id: String, rel: String, frames: Array, fps: float, pivot: Vector2i) -> void:
	F[id] = frames
	META[id] = {"rel": rel, "frame_size": [frames[0].get_width(), frames[0].get_height()], "frames": frames.size(),
		"fps": fps, "pivot": [pivot.x, pivot.y]}
	if NO_ASSETS:
		return
	var path := OUT + rel
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	strip(frames).save_png(path)

func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

func pmap(img: Image, x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[i]
			if ch != "." and leg.has(ch):
				L.P(img, x + i, y + j, leg[ch])

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func region_of(p: String, i: int, w: int, h: int) -> Image:
	return load_png(ROOT + p).get_region(Rect2i(i * w, 0, w, h))

func put(dst: Image, src: Image, pos: Vector2i, pivot: Vector2i) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), pos - pivot)

func put_k(dst: Image, src: Image, x: int, y: int, k: int) -> void:
	var s := scaled(src, k)
	dst.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func kf(y: float) -> float:
	return (y - VPY) / (CANVAS_BOT - VPY)

func x_at(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * kf(y)

func color_name(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

# ================================================================== ARENA NACIONAL: ginásio grande coberto, noite de TV
## Degrau acima do Clube Ferroviário: em vez de tijolo e madeira, um ginásio de concreto e aço com teto de treliça em arco,
## arquibancada alta em 2 anéis (anel de cima no escuro, cheio de gente pequena e celulares acesos), faixa de LED
## contornando o ginásio, TELÃO pendurado no meio com os 2 rostos, luzes de cima cruzando em X sobre o ringue, grua da TV
## nacional à esquerda e a mesa dos narradores à direita. Mesmo ringue da regional (pés e cordas no mesmo lugar),
## com a saia azul-marinho e o emblema de estrela da liga.
var ARENA: Image
var RING_MASK: Image
var ROPES_FRONT: Image

func make_arena() -> void:
	var img: Image = L.blank(640, 360)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8201
	L.R(img, 0, 0, 640, 360, "ink")
	roof(img)
	upper_ring(img, rng)
	lower_stands(img, rng)
	ringside_floor(img, rng)
	crane(img)
	desk_and_corner(img)
	arena_light(img, Rect2i(0, 46, 640, 314), Vector2i.ZERO)
	var ring := ring_layer()
	img.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	led_band(img, 146)
	led_band_small(img, 103)
	cross_lights(img)
	telao(img)
	ARENA = img
	RING_MASK = L.blank(640, 360)
	RING_MASK.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	var fg: Image = L.blank(640, 360)
	crane(fg)
	desk_and_corner(fg)
	RING_MASK.blend_rect(fg, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	check_contract(img)
	save_sheet("arena_nacional_bg", "fight/arena_nacional_bg.png", [img], 0.0, Vector2i.ZERO)
	save_sheet("arena_nacional_crowd_back", "fight/arena_nacional_crowd_back.png", crowd_back(), 4.0, Vector2i.ZERO)
	save_sheet("arena_nacional_crowd_front", "fight/arena_nacional_crowd_front.png", crowd_front(), 4.0, Vector2i.ZERO)
	var ropes: Image = ROPES_FRONT.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	save_sheet("arena_nacional_ropes_side", "fight/arena_nacional_ropes_side.png", [ropes], 0.0, Vector2i.ZERO)
	save_sheet("arena_nacional_screen_scan", "fight/arena_nacional_screen_scan.png", [screen_scan()], 0.0, Vector2i.ZERO)
	check_ropes_clear()

func check_contract(img: Image) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("arena_nacional: faixa do HUD (y 0..45) px fora do ink = %d" % bad)

func check_ropes_clear() -> void:
	var bad := 0
	for y in ROPES_FRONT.get_height():
		for x in range(200, 441):
			if ROPES_FRONT.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("arena_nacional_ropes_side: px dentro de x 200..440 = %d" % bad)

## Luz: o ginásio de TV é mais claro que o clube (raio maior), mas o anel de cima ainda cai no escuro.
func arena_light(img: Image, area: Rect2i, off: Vector2i) -> void:
	L.light(img, area, SPOT_C - Vector2(off), 360.0, 1.35, 2.1, -2, 1, 1.3)

func roof(img: Image) -> void:
	## teto de aço em arco (y 46..62): fundo escuro, 2 banzos e diagonais, contraluz
	L.R(img, 0, 46, 640, 18, "d1")
	for x in 640:
		var t := (x - 320.0) / 320.0
		var y0 := 50 + int(round(t * t * 7.0))
		L.P(img, x, y0, "st0"); L.P(img, x, y0 + 6, "st0")
		if x % 10 == 0:
			L.line(img, x, y0, x + 5, y0 + 6, "st0")
		if x % 10 == 5:
			L.line(img, x, y0 + 6, x + 5, y0, "st0")
	L.R(img, 0, 63, 640, 1, "ink")

func tiny_fan(img: Image, x: int, y: int, rng: RandomNumberGenerator) -> void:
	## torcedor do anel de cima: cabeça 2x2 e ombros 4x2 (lê como multidão de longe)
	var shirts := ["b1", "r1", "y0", "gr1", "white", "st1", "b2", "r0", "br1", "p1"]
	var sk: String = ["sk0", "sk1", "sk2"][rng.randi_range(0, 2)]
	var sc: String = shirts[rng.randi_range(0, shirts.size() - 1)]
	L.R(img, x - 1, y + 2, 4, 2, sc)
	L.R(img, x, y, 2, 2, sk)
	if rng.randf() < 0.5:
		L.R(img, x, y, 2, 1, ["ink", "d1", "br0"][rng.randi_range(0, 2)])

func upper_ring(img: Image, rng: RandomNumberGenerator) -> void:
	## anel de cima (y 64..102) e anel do meio (y 108..145): degraus de concreto com gente pequena, escadas nos corredores
	for band in [[64, 102], [109, 145]]:
		var y0: int = band[0]
		var y1: int = band[1]
		L.R(img, 0, y0, 640, y1 - y0, "d2")
		var y := y0
		while y < y1 - 1:
			L.R(img, 0, y + 4, 640, 1, "g0")
			L.R(img, 0, y + 5, 640, 1, "d1")
			var x := rng.randi_range(1, 4)
			while x < 638:
				if rng.randf() < 0.86:
					tiny_fan(img, x, y, rng)
				x += rng.randi_range(4, 6)
			y += 6
		# corredores com escada (cinza, sem gente)
		for ax in [96, 236, 404, 544]:
			L.R(img, ax, y0, 8, y1 - y0, "g0")
			for sy in range(y0, y1, 3):
				L.R(img, ax, sy, 8, 1, "g1")
			L.R(img, ax - 1, y0, 1, y1 - y0, "ink"); L.R(img, ax + 8, y0, 1, y1 - y0, "ink")
	# celulares acesos (flashes) no escuro
	for i in 46:
		var px := rng.randi_range(2, 637)
		var py := rng.randi_range(64, 140)
		L.P(img, px, py, "white" if rng.randf() < 0.5 else "b3")

func led_band_small(img: Image, y: int) -> void:
	## parapeito do anel de cima: faixa fina de LED (y..y+5), pontinhos ouro
	L.R(img, 0, y, 640, 6, "ink")
	L.R(img, 0, y + 1, 640, 4, "b0")
	for x in range(2, 640, 3):
		L.P(img, x, y + 2, "y0" if (x / 3) % 7 != 0 else "r2")
	L.R(img, 0, y + 5, 640, 1, "st0")

func led_band(img: Image, y: int) -> void:
	## placa de LED que contorna o ginásio (y..y+12), em painéis: liga, TV, arena, patrocinador. Acesa (depois da luz).
	L.R(img, 0, y, 640, 13, "ink")
	var panels := [[0, 120, "b1", TXT_TV, "white"], [120, 136, "r1", TXT_LEAGUE, "y1"], [256, 128, "b0", "", "y1"],
		[384, 136, "r1", TXT_LEAGUE, "y1"], [520, 120, "b1", TXT_TV, "white"]]
	for p in panels:
		var px: int = p[0]
		var pw: int = p[1]
		L.R(img, px + 1, y + 1, pw - 2, 11, p[2])
		L.R(img, px + 1, y + 1, pw - 2, 1, L.shade(L.col(p[2]), 1))
		if str(p[3]) != "":
			L.text_center(img, p[3], px + pw / 2, y + 3, p[4], 1)
		else:
			for k in 5:
				star5(img, px + 20 + k * 22, y + 6, "y1")
	# grade de LED (linhas escuras finas): lê como placa luminosa de perto
	for x in range(0, 640, 2):
		for yy in range(y + 1, y + 12):
			if (x + yy) % 4 == 0 and img.get_pixel(x, yy).is_equal_approx(L.C.r1):
				L.P(img, x, yy, "r0")
	L.R(img, 0, y + 12, 640, 1, "st0")

func star5(img: Image, cx: int, cy: int, c: String) -> void:
	pmap(img, cx - 2, cy - 2, ["..#..", "#####", ".###.", ".#.#."], {"#": c})

func seated(img: Image, x: int, y: int, rng: RandomNumberGenerator) -> void:
	## torcedor do anel de baixo (mesma figura do clube, camisas da torcida nacional)
	var shirts := ["b1", "r1", "y0", "gr1", "white", "b2", "st1", "r0", "cream", "br1"]
	var sc: String = shirts[rng.randi_range(0, shirts.size() - 1)]
	var sk: String = ["sk0", "sk1", "sk2"][rng.randi_range(0, 2)]
	var top := y - 10
	L.R(img, x - 3, top + 5, 7, 7, sc)
	L.P(img, x - 3, top + 5, L.shade(L.col(sc), -1)); L.P(img, x + 3, top + 5, L.shade(L.col(sc), -1))
	L.R(img, x - 1, top, 3, 5, sk)
	L.P(img, x - 2, top + 1, sk); L.P(img, x + 2, top + 1, sk); L.P(img, x - 2, top + 2, sk); L.P(img, x + 2, top + 2, sk)
	var hair: String = ["ink", "d1", "br0", "br1", "g2"][rng.randi_range(0, 4)]
	L.R(img, x - 1, top - 1, 3, 2, hair); L.P(img, x - 2, top, hair); L.P(img, x + 2, top, hair)
	if rng.randf() < 0.08:
		L.R(img, x + 2, top - 3, 2, 3, "b3"); L.P(img, x + 2, top - 3, "white")

func lower_stands(img: Image, rng: RandomNumberGenerator) -> void:
	## anel de baixo (y 159..232): cadeiras de plástico azuis em 5 degraus, torcida sentada; bandeiras da torcida
	var sy0 := 159
	var sh := 15
	for s in 5:
		var y := sy0 + s * sh
		L.R(img, 0, y, 640, 3, "g1"); L.R(img, 0, y, 640, 1, "g2")
		L.R(img, 0, y + 3, 640, sh - 3, "b1"); L.R(img, 0, y + 3, 640, 1, "b0")
		for x in range(0, 640, 9):
			L.R(img, x, y + 5, 1, sh - 6, "b0")
		L.dither(img, 0, y + sh - 3, 640, 3, "b0")
	for s in 5:
		var y := sy0 + s * sh + 3
		var xx := rng.randi_range(2, 8)
		while xx < 636:
			if rng.randf() < 0.85:
				seated(img, xx, y, rng)
			xx += rng.randi_range(8, 11)
	# bandeiras penduradas no parapeito (cores da liga; nada de time ou país real)
	for fl in [[22, "b1", "y1"], [180, "r1", "white"], [440, "y0", "b1"], [596, "gr1", "white"]]:
		var fx: int = fl[0]
		L.R(img, fx, 159, 24, 15, "ink"); L.R(img, fx + 1, 159, 22, 14, fl[1])
		star5(img, fx + 12, 166, fl[2])

func ringside_floor(img: Image, rng: RandomNumberGenerator) -> void:
	## grade da pista, chão de quadra escuro e o tapete azul da beira do ringue (área da TV)
	L.R(img, 0, 232, 640, 2, "st2"); L.R(img, 0, 232, 640, 1, "st3")
	for x in range(6, 640, 10):
		L.R(img, x, 234, 1, 10, "st1")
	L.R(img, 0, 243, 640, 1, "st0")
	L.R(img, 0, 244, 640, 116, "d2")
	for y in range(244, 360, 6):
		L.R(img, 0, y, 640, 1, "d1")
	for i in 200:
		L.P(img, rng.randi_range(0, 639), rng.randi_range(245, 359), "g0")
	# tapete azul em volta do ringue (trapézio pelo ponto de fuga)
	var top := 250
	L.trap(img, top, 359, x_at(60, top), x_at(580, top), x_at(60, 359), x_at(580, 359), "b0")
	L.trap(img, top, top, x_at(60, top), x_at(580, top), x_at(60, top), x_at(580, top), "b1")

func crane(img: Image) -> void:
	## grua da TV nacional (esquerda, fora do miolo): base com rodas, coluna, braço em diagonal e a câmera na ponta
	L.R(img, 18, 246, 46, 6, "ink"); L.R(img, 19, 247, 44, 4, "st0")
	for wx in [22, 56]:
		L.ellipse(img, wx + 0.5, 253.5, 3, 3, "ink"); L.P(img, wx, 253, "g1")
	L.R(img, 37, 206, 7, 41, "ink"); L.R(img, 38, 206, 5, 41, "st1"); L.R(img, 38, 206, 1, 41, "st2")
	# braço: contrapeso atrás (esquerda baixa) até a câmera (alto, sobre o canto do ringue)
	var a := Vector2i(6, 222)
	var b := Vector2i(128, 168)
	for k in 4:
		L.line(img, a.x, a.y + k, b.x, b.y + k, "ink" if k == 0 or k == 3 else "st1")
	L.line(img, a.x, a.y + 1, b.x, b.y + 1, "st2")
	L.R(img, 2, 218, 12, 14, "ink"); L.R(img, 3, 219, 10, 12, "st0"); L.R(img, 3, 219, 10, 1, "st1")
	L.R(img, 36, 200, 9, 9, "ink"); L.R(img, 37, 201, 7, 7, "st0")
	# câmera na ponta (virada para o ringue, para baixo/direita)
	L.R(img, 120, 166, 22, 12, "ink"); L.R(img, 121, 167, 20, 10, "d2"); L.R(img, 121, 167, 20, 2, "st1")
	L.R(img, 141, 169, 7, 7, "ink"); L.R(img, 142, 170, 5, 5, "d1"); L.R(img, 145, 171, 2, 3, "b2")
	L.P(img, 123, 169, "r3"); L.text(img, "TV", 126, 170, "y1", 1)

func desk_and_corner(img: Image) -> void:
	## mesa dos narradores da TV (direita) com 2 narradores de fone e o monitor aceso; mesa dos juízes (esquerda)
	var x0 := 548
	var y0 := 226
	# narradores (silhuetas atrás da mesa)
	for nx in [566, 606]:
		L.ellipse(img, nx + 0.5, y0 - 8.5, 4.5, 5.5, "ink")
		L.R(img, nx - 7, y0 - 3, 15, 10, "ink")
		L.R(img, nx - 5, y0 - 15, 11, 2, "g0"); L.P(img, nx - 5, y0 - 11, "g0"); L.P(img, nx + 5, y0 - 11, "g0")
		L.R(img, nx + 4, y0 - 8, 3, 1, "g1")
	L.R(img, x0, y0, 92, 34, "ink"); L.R(img, x0 + 1, y0 + 1, 90, 32, "b0"); L.R(img, x0 + 1, y0 + 1, 90, 2, "b1")
	L.R(img, x0 + 1, y0 + 10, 90, 9, "r1"); L.R(img, x0 + 1, y0 + 18, 90, 1, "r0")
	L.text_center(img, TXT_TV, x0 + 46, y0 + 11, "white", 1)
	star5(img, x0 + 46, y0 + 26, "y1")
	# monitor de retorno e microfone
	L.R(img, 584, y0 - 7, 12, 8, "ink"); L.R(img, 585, y0 - 6, 10, 5, "b2"); L.R(img, 585, y0 - 6, 10, 1, "b3")
	# mesa dos juízes (esquerda, na frente da grade), como a regional
	var x := 6
	var y := 262
	L.R(img, x, y + 6, 88, 3, "ink"); L.R(img, x + 1, y + 6, 86, 2, "g2")
	L.R(img, x + 2, y + 9, 84, 13, "b0"); L.R(img, x + 2, y + 9, 84, 1, "b1"); L.R(img, x + 2, y + 21, 84, 1, "ink")
	L.text(img, "MESA", x + 31, y + 12, "g3", 1)
	L.R(img, x + 6, y + 22, 2, 8, "st0"); L.R(img, x + 80, y + 22, 2, 8, "st0")
	L.R(img, x + 62, y - 2, 12, 8, "ink"); L.ellipse(img, x + 68, y + 2, 5, 4, "y0"); L.P(img, x + 66, y + 1, "y2"); L.R(img, x + 63, y + 5, 10, 1, "br1")
	L.R(img, x + 12, y + 1, 12, 6, "ink"); L.R(img, x + 13, y + 2, 10, 4, "cream")
	# banco do corner (direita, fora da lona)
	L.R(img, 562, 276, 34, 4, "ink"); L.R(img, 563, 276, 32, 2, "r1"); L.R(img, 566, 280, 2, 12, "st0"); L.R(img, 590, 280, 2, 12, "st0")
	L.R(img, 600, 280, 14, 13, "ink"); L.R(img, 601, 281, 12, 11, "st1"); L.R(img, 601, 281, 12, 2, "st2")
	L.R(img, 566, 272, 14, 5, "ink"); L.R(img, 567, 273, 12, 3, "white")

## Ringue (mesma geometria da regional): lona, saia azul-marinho com o patrocinador, 4 postes, 3 cordas.
func ring_layer() -> Image:
	var img: Image = L.blank(640, 360)
	ROPES_FRONT = L.blank(640, 360)
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	L.R(img, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
	L.R(img, XL_B - 1, CANVAS_BOT + 2, XR_B - XL_B + 3, SKIRT_BOT - CANVAS_BOT - 2, "b0")
	L.R(img, XL_B - 1, CANVAS_BOT + 2, XR_B - XL_B + 3, 1, "b1")
	L.text_center(img, TXT_SPONSOR, 320, CANVAS_BOT + 4, "y1", 1, "ink")
	for sx in [180, 460]:
		star5(img, sx, CANVAS_BOT + 7, "y0")
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
		var xl := lerpf(xl_t, float(XL_B), t)
		var xr := lerpf(xr_t, float(XR_B), t)
		for x in range(int(round(xl)), int(round(xr)) + 1):
			var c := "cream" if (x * 31 + y * 17) % 61 != 0 else "g3"
			L.P(img, x, y, c)
	L.R(img, XL_B, CANVAS_BOT, XR_B - XL_B + 1, 1, "g3")
	# emblema da liga na lona: elipse azul com a estrela de ouro e LIGA NACIONAL
	L.ellipse(img, 320.5, 300.5, 64, 14, "b1")
	L.ring(img, 320.5, 300.5, 64, 14, 1.0, "b0")
	L.ring(img, 320.5, 300.5, 60, 11.5, 1.0, "y0")
	L.text_center(img, TXT_LEAGUE, 320, 297, "white", 1)
	for sx in [262, 378]:
		star5(img, sx, 300, "y1")
	L.light(img, Rect2i(0, CANVAS_TOP, 640, SKIRT_BOT - CANVAS_TOP + 1), SPOT_C, 250.0, 1.6, 1.6, -2, 1, 1.4)
	var posts := [[Vector2i(int(round(xl_t)), CANVAS_TOP), h_back, 3, "b2"], [Vector2i(int(round(xr_t)), CANVAS_TOP), h_back, 3, "r2"]]
	for p in posts:
		post(img, p[0], p[1], p[2], p[3], false)
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var c: Array = ROPE_C[i]
		L.R(img, int(round(xl_t)) + 2, yb, int(round(xr_t - xl_t)) - 3, 1, c[1])
		L.R(img, int(round(xl_t)) + 2, yb + 1, int(round(xr_t - xl_t)) - 3, 1, c[0])
		for q in [0.25, 0.5, 0.75]:
			var qx := int(round(lerpf(xl_t, xr_t, q)))
			L.R(img, qx - 1, yb, 2, 2, "y0")
	for side in [[XL_B, xl_t], [XR_B, xr_t]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for tgt in [img, ROPES_FRONT]:
			for i in 3:
				var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
				var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
				var c: Array = ROPE_C[i]
				L.line(tgt, xf, yf, xb, yb, c[1])
				L.line(tgt, xf, yf + 1, xb, yb + 1, c[0])
				L.line(tgt, xf, yf + 2, xb, yb + 1, "ink")
		for tgt in [img, ROPES_FRONT]:
			post(tgt, Vector2i(xf, CANVAS_BOT), POST_H, 5, "gold", true)
	return img

func post(img: Image, base: Vector2i, h: int, w: int, pad: String, front: bool) -> void:
	var x0 := base.x - w / 2
	L.R(img, x0 - 1, base.y - h - 1, w + 2, h + 2, "ink")
	L.R(img, x0, base.y - h, w, h, "st1")
	L.R(img, x0, base.y - h, 1, h, "st2")
	L.R(img, x0 + w - 1, base.y - h, 1, h, "st0")
	var top := base.y - h + 2
	var pad_h := int(round(h * 0.78))
	var pw := w + (2 if front else 1)
	L.R(img, base.x - pw / 2 - 1, top - 1, pw + 2, pad_h + 2, "ink")
	var ramp_pad := {"gold": ["br2", "y0", "y1"], "b2": ["b0", "b1", "b2"], "r2": ["r0", "r1", "r2"]}
	var rp: Array = ramp_pad[pad]
	L.R(img, base.x - pw / 2, top, pw, pad_h, rp[1])
	L.R(img, base.x - pw / 2, top, 1, pad_h, rp[2])
	L.R(img, base.x - pw / 2 + pw - 1, top, 1, pad_h, rp[0])
	for k in range(1, 3):
		L.R(img, base.x - pw / 2, top + pad_h * k / 3, pw, 1, rp[0])
	L.R(img, x0 - 1, base.y - 1, w + 2, 2, "ink")

func cross_lights(img: Image) -> void:
	## refletores em 2 grupos no alto dos cantos; os fachos CRUZAM em X sobre o ringue (cada canto ilumina o lado oposto)
	var lamps := [[Vector2i(40, 66), Vector2(470, 300)], [Vector2i(600, 66), Vector2(170, 300)],
		[Vector2i(150, 66), Vector2(400, 300)], [Vector2i(490, 66), Vector2(240, 300)]]
	for lp in lamps:
		var s: Vector2i = lp[0]
		var e: Vector2 = lp[1]
		for y in range(s.y + 6, CANVAS_TOP + 24):
			var t := float(y - s.y - 6) / float(CANVAS_TOP + 24 - s.y - 6)
			var cx := lerpf(s.x, e.x, t)
			var hw := lerpf(3.0, 26.0, t)
			for xx in range(int(cx - hw), int(cx + hw) + 1):
				if xx < 0 or xx >= 640:
					continue
				if SCREEN.has_point(Vector2i(xx, y)):
					continue
				var edge := absf(xx - cx) / hw
				if bayer(xx, y) < 0.15 * (1.0 - edge) * (1.0 - t * 0.4):
					img.set_pixel(xx, y, L.shade(img.get_pixel(xx, y), 1))
	for lp in lamps:
		var s: Vector2i = lp[0]
		L.R(img, s.x - 1, 60, 2, s.y - 60, "ink")
		L.R(img, s.x - 7, s.y - 2, 14, 8, "ink"); L.R(img, s.x - 6, s.y - 1, 12, 5, "d2"); L.R(img, s.x - 6, s.y - 1, 12, 1, "g0")
		L.R(img, s.x - 5, s.y + 4, 10, 2, "y2"); L.R(img, s.x - 3, s.y + 6, 6, 1, "y1")

## Telão: caixa preta pendurada por 2 cabos, vidro com o rosto dos 2 (silhuetas no fundo; a tela pode pôr os retratos nas
## vagas SLOT_P/SLOT_O), VS no meio, barras azul/vermelha embaixo e o letreiro AO VIVO correndo.
func telao(img: Image) -> void:
	var r := SCREEN
	for cx in [r.position.x + 20, r.end.x - 21]:
		L.R(img, cx, 46, 1, r.position.y - 46, "st1")
	L.R(img, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	L.R(img, r.position.x, r.position.y, r.size.x, r.size.y, "d1")
	L.R(img, r.position.x, r.position.y, r.size.x, 1, "d2")
	var g := SCREEN_IN
	L.R(img, g.position.x, g.position.y, g.size.x, g.size.y, "b0")
	# fundo do vídeo: faixas diagonais azuis e a estrela da liga no meio
	for y in range(g.position.y, g.end.y):
		for x in range(g.position.x, g.end.x):
			if posmod(x + y, 14) < 3:
				L.P(img, x, y, "b1")
	# vagas dos rostos: lado azul (você) e vermelho (ele)
	for s in [[SLOT_P, "b2", "b1"], [SLOT_O, "r2", "r1"]]:
		var p: Vector2i = s[0]
		L.R(img, p.x - 2, p.y - 2, 36, 36, s[1])
		L.R(img, p.x - 1, p.y - 1, 34, 34, "ink")
		L.R(img, p.x, p.y, 32, 32, s[2])
		# silhueta do busto (o retrato do lutador entra por cima), presa dentro da vaga 32x32
		var sil: Image = L.blank(32, 32)
		L.ellipse(sil, 16.5, 13.5, 7, 8, "ink")
		L.ellipse(sil, 16.5, 34, 14, 10, "ink")
		img.blend_rect(sil, Rect2i(0, 0, 32, 32), p)
	L.text_center(img, "VS", 320, 74, "y1", 2, "r1")
	star5(img, 320, 96, "y1")
	# barras de nome
	L.R(img, SLOT_P.x - 2, 102, 36, 5, "b2"); L.R(img, SLOT_O.x - 2, 102, 36, 5, "r2")
	# letreiro AO VIVO (faixa de baixo do telão)
	L.R(img, r.position.x + 3, 115, r.size.x - 6, 9, "ink")
	L.ellipse(img, r.position.x + 9.5, 119.5, 2, 2, "r3")
	L.text(img, "AO VIVO", r.position.x + 14, 116, "r3", 1)
	L.text_right(img, TXT_TV, r.end.x - 6, 116, "y1", 1)
	# brilho do vidro (2 riscos claros no canto de cima)
	for k in 6:
		L.P(img, g.position.x + 2 + k, g.position.y + 7 - k, "b3")
	CHECKS.append("telão: moldura %s, vagas de retrato 32x32 em %s (jogador) e %s (adversário)" % [str(SCREEN), str(SLOT_P), str(SLOT_O)])

func screen_scan() -> Image:
	## camada opcional por cima do retrato no telão: linhas de varredura (1 a cada 2) em ink 35% e o brilho do canto
	var im: Image = L.blank(32, 32)
	for y in range(1, 32, 2):
		for x in 32:
			im.set_pixel(x, y, Color(L.C.ink.r, L.C.ink.g, L.C.ink.b, 0.35))
	for k in 5:
		im.set_pixel(2 + k, 6 - k, L.C.b3)
	return im

## Público de trás: o mesmo do Ginásio Alvorada (como a regional fez), com paleta nova da torcida nacional e recortado.
const CROWD_SWAP := {"r1": "b1", "b1": "y0", "gr1": "r1", "r2": "b2", "y0": "white", "p1": "r0", "cream": "y1",
	"st2": "b1", "br2": "g1", "b2": "r2"}

func crowd_back() -> Array:
	var src := load_png(ROOT + "assets/sprites/fight/arena_league_crowd_back.png")
	var frames := []
	for f in 2:
		var im: Image = src.get_region(Rect2i(f * 640, 0, 640, 100))
		for y in 100:
			for x in 640:
				var c := im.get_pixel(x, y)
				if c.a == 0.0:
					continue
				var cn := color_name(c)
				if CROWD_SWAP.has(cn):
					im.set_pixel(x, y, L.col(CROWD_SWAP[cn]))
		arena_light(im, Rect2i(0, 0, 640, 100), Vector2i(0, CROWD_Y))
		L.shade_rect(im, 0, 0, 640, 100, -1, true)     # meio passo mais escuro (em dither): o lutador destaca da torcida
		for y in 100:
			for x in 640:
				if RING_MASK.get_pixel(x, y + CROWD_Y).a > 0.0:
					im.set_pixel(x, y, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

func crowd_front() -> Array:
	## silhuetas da frente (Ginásio) com boné e bandeira azul, e um cinegrafista da TV nacional com câmera no ombro (direita)
	var src := load_png(ROOT + "assets/sprites/fight/arena_league_crowd_front.png")
	var frames := []
	for f in 2:
		var im: Image = src.get_region(Rect2i(f * 640, 0, 640, 48))
		for y in 48:
			for x in 640:
				var c := im.get_pixel(x, y)
				if c.a == 0.0:
					continue
				var n := color_name(c)
				if n == "r0" or n == "b0":
					im.set_pixel(x, y, L.C.b0)
		var bob := 1 if f == 1 else 0
		L.R(im, 560, 12 - bob, 26, 13, "ink"); L.R(im, 553, 15 - bob, 8, 8, "ink")
		L.R(im, 562, 14 - bob, 14, 1, "d2"); L.P(im, 554, 18 - bob, "b2"); L.R(im, 570, 17 - bob, 10, 3, "r1")
		L.text(im, "TV", 571, 16 - bob, "white", 1)
		L.P(im, 583, 14 - bob, "r2" if f == 0 else "r3")
		frames.append(im)
	return frames

# ================================================================== ícones das passivas (escudinho vermelho = dele)
func badge16(inner: Image, gold := false) -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 0, 0, [
		".kkkkkkkkkkkkkk.",
		"kRRRRRRRRRRRRRRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		"kRddddddddddddRk",
		".kRddddddddddRk.",
		"..kRRRRRRRRRRk..",
		"...kkkkkkkkkk...",
		], {"k": "ink", "R": "r1", "d": "d1"})
	if gold:
		# o campeão: coroinha de ouro na borda de cima (continua vermelho = dele)
		pmap(im, 5, 0, ["y.yy.y", "yyyyyy"], {"y": "y1"})
	im.blend_rect(inner, Rect2i(0, 0, 16, 16), Vector2i.ZERO)
	return im

## LEITURA FRIA (Nacional 1, contragolpe): um olho azul-gelo bem aberto com um floco de gelo: "ele viu o contra chegando".
func icon_cold_read_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 2, 5, [
		"...kkkkkk...",
		".kkWWWWWWkk.",
		"kWWWBBBBWWWk",
		"kWWBbkkbBWWk",
		"kWWBbkkbBWWk",
		".kkWBBBBWkk.",
		"...kkkkkk...",
		], {"k": "ink", "W": "white", "B": "b2", "b": "b1"})
	L.P(im, 7, 8, "white")
	pmap(im, 10, 1, [".c.", "cWc", ".c."], {"c": "b3", "W": "white"})
	L.P(im, 4, 2, "b3")
	return badge16(im)

func icon_cold_read_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"......c..",
		".....cWc.",
		"..kkkkkc.",
		".kWBBBWk.",
		"kWBbkbBWk",
		".kWBBBWk.",
		"..kkkkk..",
		".........",
		"........."], {"k": "ink", "W": "white", "B": "b2", "b": "b1", "c": "b3"})
	return im

## CANELA DE PAU (Nacional 2): canela em forma de tora de madeira, com anéis no topo e a folha brotando: "chute bate em pau".
func icon_oak_leg_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 4, 2, [
		"..kkkk..",
		".kYyyYk.",
		".kyYYyk.",
		".kBbBBk.",
		".kBbBDk.",
		".kBBbDk.",
		".kbBBDk.",
		".kBbBDk.",
		".kBBbDk.",
		"kkBbBBkk",
		"kBBBBBBk",
		"kkkkkkkk",
		], {"k": "ink", "Y": "br3", "y": "y0", "B": "br2", "b": "br1", "D": "br1"})
	pmap(im, 11, 4, ["gg", "gG", ".k"], {"g": "gr2", "G": "gr3", "k": "gr1"})
	return badge16(im)

func icon_oak_leg_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"..kkkk.gg",
		"..kYyk.Gg",
		"..kBbk.k.",
		"..kBbkk..",
		"..kbBk...",
		"..kBbk...",
		".kBBBk...",
		".kBBBBk..",
		".kkkkkk.."], {"k": "ink", "Y": "br3", "y": "y0", "B": "br2", "b": "br1", "g": "gr2", "G": "gr3"})
	return im

## O CAMPEÃO (lê todos os jeitos): olho de ouro no meio e 6 pontinhos em volta (os 6 jeitos), coroinha na borda.
func icon_champion_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 4, 5, [
		"..kkkk..",
		".kYYYYk.",
		"kYYkkYYk",
		"kYYkkYYk",
		".kYYYYk.",
		"..kkkk..",
		], {"k": "ink", "Y": "y1"})
	L.P(im, 7, 7, "white")
	for a in 6:
		var ang := a * TAU / 6.0 - PI / 2.0
		var px := 8 + int(round(cos(ang) * 5.6)) - (1 if cos(ang) < -0.1 else 0)
		var py := 8 + int(round(sin(ang) * 5.0))
		L.P(im, px, py, "y0")
	return badge16(im, true)

func icon_champion_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"..y.y.y..",
		"..yyyyy..",
		"..kkkkk..",
		".kYYYYYk.",
		"kYYkWkYYk",
		"kYYkkkYYk",
		".kYYYYYk.",
		"..kkkkk..",
		"........."], {"k": "ink", "Y": "y1", "y": "y0", "W": "white"})
	return im

func make_passive_icons() -> void:
	var defs := [["adv_cold_read", icon_cold_read_16(), icon_cold_read_9()],
		["adv_oak_leg", icon_oak_leg_16(), icon_oak_leg_9()],
		["adv_champion", icon_champion_16(), icon_champion_9()]]
	for d in defs:
		var id: String = d[0]
		save_sheet(id, "ui/%s.png" % id, [d[1]], 0.0, Vector2i.ZERO)
		save_sheet(id + "_9", "ui/%s_9.png" % id, [d[2]], 0.0, Vector2i.ZERO)

# ================================================================== sinais (família da 8a1: branco/aço, sombra vermelha)
func banner_small(txt: String, top: String, bottom: String, shadow: String) -> Image:
	var sc := 2
	var hh := 28
	var kw: int = L.text_w(txt, sc) + 8
	var im: Image = L.blank(kw, hh)
	L.text(im, txt, 4, 8 + sc, shadow, sc)
	L.text(im, txt, 4, 8, top, sc)
	var out := ol(im)
	for y in range(8, hh - 1):
		for x in kw:
			if out.get_pixel(x, y).is_equal_approx(L.col(top)) and y >= 8 + 3 * sc:
				out.set_pixel(x, y, L.col(bottom))
	return out

func make_banners() -> void:
	for d in [["ui_banner_opp_cold_read", TXT_COLD_READ], ["ui_banner_opp_oak_leg", TXT_OAK_LEG],
			["ui_banner_opp_sub_escape", TXT_SUB_ESCAPE]]:
		var b := banner_small(d[1], "white", "st3", "r1")
		save_sheet(d[0], "ui/%s.png" % d[0], [b], 0.0, Vector2i(b.get_width() / 2, 14))

# ================================================================== Cinturão nacional
## Degrau acima do Vale (couro preto + placa de ouro com esmalte azul): couro VINHO com borda de ouro, placa central
## maior em escudo com esmalte azul-marinho e a ESTRELA de ouro com louros, 3 placas de cada lado. Mesmo formato e mesmos
## tamanhos dos outros (grande 120x52, erguido 40x22 com as pegadas no mesmo lugar, ícones 16 e 9).
const GOLD := ["br2", "y0", "y1", "y2"]

func belt_strap(im: Image, x0: int, x1: int, cy: int, h: int) -> void:
	L.R(im, x0, cy - h / 2 - 1, x1 - x0, h + 2, "ink")
	L.R(im, x0, cy - h / 2, x1 - x0, h, "r0")
	L.R(im, x0, cy - h / 2, x1 - x0, 1, GOLD[1])
	L.R(im, x0, cy + h / 2 - 1, x1 - x0, 1, GOLD[0])
	for x in range(x0 + 1, x1 - 1, 3):
		L.P(im, x, cy - h / 2 + 2, "r1")
		L.P(im, x, cy + h / 2 - 3, "r1")

func side_plate(im: Image, cx: int, cy: int, w: int, h: int) -> void:
	L.R(im, cx - w / 2 - 1, cy - h / 2 - 1, w + 2, h + 2, "ink")
	L.R(im, cx - w / 2, cy - h / 2, w, h, GOLD[1])
	L.R(im, cx - w / 2, cy - h / 2, w, 1, GOLD[2])
	L.R(im, cx - w / 2, cy - h / 2, 1, h, GOLD[2])
	L.R(im, cx - w / 2, cy + h / 2 - 1, w, 1, GOLD[0])
	L.R(im, cx + w / 2 - 1, cy - h / 2, 1, h, GOLD[0])
	L.R(im, cx - w / 2 + 2, cy - h / 2 + 2, w - 4, h - 4, "b0")
	star5(im, cx, cy, GOLD[2])

func center_plate(im: Image, cx: int, cy: int, w: int, h: int, small := false) -> void:
	## escudo de ouro (topo reto com 2 pontas, base em bico) com esmalte azul-marinho e a estrela grande
	for y in range(-h / 2 - 1, h / 2 + 2):
		var yy := y + h / 2
		var half := w / 2
		if yy > h * 0.55:
			half = int(round(w / 2.0 * (1.0 - (yy - h * 0.55) / (h * 0.45 + 1.0))))
		for x in range(-half - 1, half + 2):
			var inside := absi(x) <= half and y >= -h / 2 and y <= h / 2
			var c := "ink"
			if inside:
				c = GOLD[1]
				if y < -h / 2 + 2 or x < -half + 2:
					c = GOLD[2]
				elif x > half - 2 or y > h / 2 - 2:
					c = GOLD[0]
			L.P(im, cx + x, cy + y, c)
	# pontas de cima (coroa do escudo)
	for sx in [-w / 2, w / 2]:
		L.P(im, cx + sx, cy - h / 2 - 2, "ink"); L.P(im, cx + sx, cy - h / 2 - 1, GOLD[2])
	var m := 5 if not small else 3
	for y in range(-h / 2 + m, h / 2 - m + 2):
		var yy := y + h / 2
		var half := w / 2 - m
		if yy > h * 0.55:
			half = int(round(w / 2.0 * (1.0 - (yy - h * 0.55) / (h * 0.45 + 1.0)))) - m
		if half < 0:
			continue
		for x in range(-half, half + 1):
			L.P(im, cx + x, cy + y, "b0" if y > -h / 2 + m + 1 else "b1")
	if not small:
		# estrela grande e os louros
		pmap(im, cx - 5, cy - 9, [
			".....k.....",
			"....kYk....",
			"....kYk....",
			"kkkkYYYkkkk",
			"kYYYYYYYYYk",
			".kYYYYYYYk.",
			"..kYYYYYk..",
			"..kYYkYYk..",
			".kYYk.kYYk.",
			".kkk...kkk.",
			], {"k": "ink", "Y": GOLD[2]})
		L.P(im, cx, cy - 6, "white")
		for side in [-1, 1]:
			for k in 4:
				L.P(im, cx + side * (9 - k / 2), cy - 2 + k * 2, "gr2")
				L.P(im, cx + side * (8 - k / 2), cy - 1 + k * 2, "gr1")
		L.R(im, cx - 9, cy + 7, 19, 1, GOLD[0])
	else:
		star5(im, cx, cy - 1, GOLD[2])

func glint(im: Image, cx: int, cy: int, w: int, h: int, f: int) -> void:
	if f == 0:
		return
	var off := -10 if f == 1 else 8
	for y in range(cy - h / 2 - 2, cy + h / 2 + 2):
		for x in range(cx - w / 2 - 1, cx + w / 2 + 2):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			var c := im.get_pixel(x, y)
			if c.a == 0.0 or c.is_equal_approx(L.C.ink):
				continue
			var d := (x - cx) + (y - cy) - off
			if d >= 0 and d <= 2:
				im.set_pixel(x, y, L.C.white if d == 1 else L.col(GOLD[3]))

func belt_big(f: int) -> Image:
	var w := 120
	var h := 52
	var im: Image = L.blank(w, h)
	var cy := 26
	belt_strap(im, 1, w - 1, cy, 18)
	for x in [5, 9, 13]:
		L.P(im, x, cy, "ink")
	L.R(im, w - 12, cy - 9, 4, 18, "ink"); L.R(im, w - 11, cy - 8, 2, 16, GOLD[1])
	for px in [20, 31, 42, 78, 89, 100]:
		side_plate(im, px, cy, 9, 14)
	center_plate(im, 60, cy, 42, 46)
	glint(im, 60, cy, 42, 46, f)
	return im

const GRIP_L := Vector2i(15, 15)
const GRIP_R := Vector2i(25, 15)
const RAISED_PIVOT := Vector2i(20, 15)

func belt_raised(f: int) -> Image:
	## mesmo desenho do erguido do Vale (40x22, tira reta entre as luvas, placa em cima delas), nas cores do nacional
	var w := 40
	var h := 22
	var im: Image = L.blank(w, h)
	var gy := 15
	for x in w:
		var dx := absi(x * 2 + 1 - w) / 2
		var d := 0 if dx <= 12 else int(round((dx - 12) * 0.75))
		var y := gy - 1 + d
		L.P(im, x, y, "ink")
		L.P(im, x, y + 1, GOLD[1])
		L.P(im, x, y + 2, "r0")
		L.P(im, x, y + 3, "ink")
	L.P(im, 1, gy + 5, "ink"); L.R(im, w - 2, gy + 3, 2, 3, GOLD[1])
	for sx in [7, 32]:
		var dx2 := absi(sx * 2 + 1 - w) / 2
		var yy := gy - 1 + (0 if dx2 <= 12 else int(round((dx2 - 12) * 0.75)))
		L.R(im, sx - 2, yy, 5, 4, "ink"); L.R(im, sx - 1, yy + 1, 3, 2, GOLD[1]); L.P(im, sx - 1, yy + 1, GOLD[2])
	center_plate(im, 20, 7, 13, 12, true)
	glint(im, 20, 7, 13, 12, f)
	for g in [GRIP_L, GRIP_R]:
		for y in range(gy - 1, gy + 3):
			for x in range(g.x - 2, g.x + 2):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
	return im

func icon_belt_16() -> Image:
	## tira vinho com borda de ouro e o escudinho azul com a estrela no meio
	var im: Image = L.blank(16, 16)
	belt_strap(im, 0, 16, 8, 6)
	pmap(im, 3, 1, [
		".k.kkkk.k.",
		"kYkYYYYkYk",
		"kYYYYYYYYk",
		"kYbbbbbbYk",
		"kYbbYYbbYk",
		"kYbYYYYbYk",
		"kYbbYYbbYk",
		".kYbbbbYk.",
		"..kYbbYk..",
		"...kYYk...",
		"....kk....",
		], {"k": "ink", "Y": GOLD[1], "b": "b0"})
	L.P(im, 4, 2, GOLD[2]); L.P(im, 4, 3, GOLD[2]); L.P(im, 7, 5, GOLD[2]); L.P(im, 8, 5, GOLD[2])
	return im

func icon_belt_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"..k...k..",
		"..kYYYk..",
		"kkkYyYkkk",
		"rrrybyrrr",
		"ryrYbYryr",
		"kkkYbYkkk",
		"...kYk...",
		"....k....",
		"........."], {"k": "ink", "Y": GOLD[2], "y": GOLD[1], "b": "b0", "r": "r0"})
	return im

func make_belt() -> void:
	save_sheet("belt_national_big", "ui/belt_national_big.png", [belt_big(0), belt_big(1), belt_big(2)], 6.0, Vector2i(60, 26))
	save_sheet("belt_national_raised", "fight/belt_national_raised.png", [belt_raised(0), belt_raised(1), belt_raised(2)], 6.0, RAISED_PIVOT)
	save_sheet("icon_belt_national", "ui/icon_belt_national.png", [icon_belt_16()], 0.0, Vector2i.ZERO)
	save_sheet("icon_belt_national_9", "ui/icon_belt_national_9.png", [icon_belt_9()], 0.0, Vector2i.ZERO)

# ================================================================== cartaz/convite da liga no centro + zoom
## Mesmo tamanho do cartaz da regional (38x54), mas é um CONVITE impresso caro: papel azul-marinho com borda de ouro,
## LIGA / NACIONAL, foto do campeão em 2 tons (ouro), estrela. Na parede de tijolo da ala esquerda do centro, embaixo do
## janelão, à esquerda do recorte emoldurado (canto da memória: o Vale ao lado do convite do próximo degrau).
const POSTER := Vector2i(38, 54)
const POSTER_SPOT := Vector2i(84, 92)

const MINI := {
	"N": ["#.#", "###", "###", "#.#", "#.#"], "A": [".#.", "#.#", "###", "#.#", "#.#"],
	"C": ["###", "#..", "#..", "#..", "###"], "I": ["###", ".#.", ".#.", ".#.", "###"],
	"O": ["###", "#.#", "#.#", "#.#", "###"], "L": ["#..", "#..", "#..", "#..", "###"],
	"M": ["#.#", "###", "#.#", "#.#", "#.#"], "P": ["##.", "#.#", "##.", "#..", "#.."],
	"E": ["###", "#..", "##.", "#..", "###"], "Ã": ["###", "#.#", "###", "#.#", "#.#"],
	"?": ["##.", "..#", ".#.", "...", ".#."],
}

func mini_text(img: Image, s: String, x: int, y: int, c) -> void:
	for i in s.length():
		if s[i] == " ":
			continue
		var g: Array = MINI[s[i]]
		for r in 5:
			for k in 3:
				if g[r][k] == "#":
					L.P(img, x + i * 4 + k, y + r, c)

func mini_w(s: String) -> int:
	return s.length() * 4 - 1

func duotone(src: Image, w: int, h: int, dark: String, mid: String, light: String) -> Image:
	var im: Image = L.blank(w, h)
	for y in h:
		for x in w:
			var sx := int(float(x) * src.get_width() / w)
			var sy := int(float(y) * src.get_height() / h)
			var c := src.get_pixel(sx, sy)
			if c.a == 0.0:
				L.P(im, x, y, dark)
				continue
			var lum := c.r * 0.3 + c.g * 0.55 + c.b * 0.15
			var v := lum * 1.5
			if v < 0.33:
				L.P(im, x, y, dark)
			elif v < 0.62:
				L.P(im, x, y, mid if bayer(x, y) < 0.7 else dark)
			elif v < 0.85:
				L.P(im, x, y, mid if bayer(x, y) < 0.5 else light)
			else:
				L.P(im, x, y, light)
	return im

func champ_placeholder(w: int, h: int) -> Image:
	## busto provisório do campeão (até o retrato do Artista): ombros largos, cabeça raspada, faixa na testa, braços cruzados
	var im: Image = L.blank(w, h)
	var cx := w / 2
	var k := float(h) / 24.0
	L.ellipse(im, cx, h + 2 * k, 13 * k, 12 * k, "g2")
	L.R(im, int(cx - 9 * k), int(h - 7 * k), int(18 * k), int(3 * k), "g3")
	L.R(im, int(cx - 2 * k), int(9 * k), int(4 * k), int(4 * k), "g2")
	L.ellipse(im, cx, 7.5 * k, 4.5 * k, 5.5 * k, "g2")
	L.R(im, int(cx - 4.5 * k), int(4 * k), int(9 * k), int(1.5 * k), "white")
	L.P(im, int(cx - 2 * k), int(7 * k), "ink"); L.P(im, int(cx + 1.5 * k), int(7 * k), "ink")
	return im

func champ_photo(w: int, h: int, dark: String, mid: String, light: String) -> Image:
	var p := ROOT + "assets/sprites/opponents/portrait_%s.png" % CHAMP_ID
	if FileAccess.file_exists(p):
		var src := load_png(p)
		CHECKS.append("cartaz: usando o retrato do Artista (%s)" % p.get_file())
		return duotone(src.get_region(Rect2i(0, 0, mini(src.get_width(), 32), mini(src.get_height(), 32))), w, h, dark, mid, light)
	CHECKS.append("cartaz: retrato do campeão ainda não existe; busto provisório (rodar de novo quando chegar)")
	return duotone(champ_placeholder(w, h), w, h, dark, mid, light)

func poster_small() -> Image:
	var w := POSTER.x
	var h := POSTER.y
	var im: Image = L.blank(w, h)
	L.R(im, 0, 0, w, h, "ink")
	L.R(im, 1, 1, w - 2, h - 2, GOLD[1])
	L.R(im, 1, 1, w - 2, 1, GOLD[2]); L.R(im, 1, h - 2, w - 2, 1, GOLD[0])
	L.R(im, 2, 2, w - 4, h - 4, "b0")
	L.text_center(im, "LIGA", w / 2, 4, "white", 1)
	mini_text(im, "NACIONAL", (w - mini_w("NACIONAL")) / 2, 13, GOLD[2])
	var ph := champ_photo(28, 22, "ink", GOLD[0], GOLD[2])
	L.R(im, 4, 20, 30, 24, GOLD[1])
	im.blit_rect(ph, Rect2i(0, 0, 28, 22), Vector2i(5, 21))
	mini_text(im, "CAMPEÃO", (w - mini_w("CAMPEÃO")) / 2, 46, "white")
	star5(im, 5, 48, GOLD[2]); star5(im, w - 6, 48, GOLD[2])
	return im

func poster_zoom() -> Image:
	var w := 112
	var h := 148
	var im: Image = L.blank(w, h)
	L.R(im, 0, 0, w, h, "ink")
	L.R(im, 1, 1, w - 2, h - 2, GOLD[1])
	L.R(im, 1, 1, w - 2, 1, GOLD[2]); L.R(im, 1, h - 2, w - 2, 1, GOLD[0])
	L.R(im, 3, 3, w - 6, h - 6, "b0")
	L.R(im, 3, 3, w - 6, 22, "b1")
	L.text_center(im, "CONVITE", w / 2, 5, GOLD[2], 1)
	L.text_center(im, TXT_LEAGUE, w / 2, 15, "white", 1)
	var ph := champ_photo(64, 48, "ink", GOLD[0], GOLD[2])
	L.R(im, w / 2 - 34, 29, 68, 52, GOLD[1])
	im.blit_rect(ph, Rect2i(0, 0, 64, 48), Vector2i(w / 2 - 32, 31))
	L.text_center(im, "CAMPEÃO NACIONAL", w / 2, 86, GOLD[2], 1)
	L.R(im, 12, 97, w - 24, 1, GOLD[0])
	L.text_center(im, "4 LUTAS", w / 2, 102, "white", 1)
	L.text_center(im, "AO VIVO NA TV", w / 2, 112, "b3", 1)
	for k in 5:
		star5(im, w / 2 - 24 + k * 12, 125, GOLD[2])
	L.R(im, 3, 133, w - 6, 12, "r1")
	L.text_center(im, TXT_ARENA, w / 2, 135, "white", 1)
	return im

func make_poster() -> void:
	save_sheet("wall_poster_league_national_center", "center/wall_poster_league_national_center.png", [poster_small()], 0.0, Vector2i.ZERO)
	save_sheet("ui_poster_league_national_zoom", "ui/ui_poster_league_national_zoom.png", [poster_zoom()], 0.0, Vector2i.ZERO)
	# conferência: o cartaz cai só em parede de tijolo (creme) do centro, longe do janelão, do recorte e da foto
	var cen := load_png(ROOT + "assets/sprites/center/center_bg.png")
	var counts := {}
	for y in range(POSTER_SPOT.y - 1, POSTER_SPOT.y + POSTER.y + 1):
		for x in range(POSTER_SPOT.x - 1, POSTER_SPOT.x + POSTER.x + 1):
			var n := color_name(cen.get_pixel(x, y))
			counts[n] = counts.get(n, 0) + 1
	CHECKS.append("cartaz no centro em (%d,%d) %dx%d: cores embaixo (com 1 px de folga) = %s" % [POSTER_SPOT.x, POSTER_SPOT.y, POSTER.x, POSTER.y, str(counts)])
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	var lay: Dictionary = m["layout"]
	var me := Rect2i(POSTER_SPOT, POSTER)
	for k in lay:
		if str(k).begins_with("center_") and str(k).ends_with("_spot_info") and lay[k] is Dictionary and lay[k].has("click_rect"):
			var cr: Array = lay[k]["click_rect"]
			var r := Rect2i(int(cr[0]), int(cr[1]), int(cr[2]), int(cr[3]))
			CHECKS.append("  vs %s %s: %s" % [k, str(r), "SOBREPÕE" if r.intersects(me) else "livre"])

# ================================================================== mockups
const PIV := Vector2i(56, 98)

func opp_sheet(pose: String, id: String, stand_in := "opp_reg_1") -> String:
	var p := "assets/sprites/opponents/%s/%s_%s.png" % [id, id, pose]
	if FileAccess.file_exists(ROOT + p):
		return p
	return "assets/sprites/opponents/%s/%s_%s.png" % [stand_in, stand_in, pose]

func scene_base(crowd_f: int) -> Image:
	var sc: Image = ARENA.duplicate()
	sc.blend_rect(F["arena_nacional_crowd_back"][crowd_f], Rect2i(0, 0, 640, 100), Vector2i(0, CROWD_Y))
	return sc

func scene_front(sc: Image, front_f: int) -> void:
	var r: Image = F["arena_nacional_ropes_side"][0]
	sc.blend_rect(r, Rect2i(Vector2i.ZERO, r.get_size()), Vector2i(0, ROPES_Y))
	sc.blend_rect(F["arena_nacional_crowd_front"][front_f], Rect2i(0, 0, 640, 48), Vector2i(0, 312))

func screen_faces(sc: Image, opp_portrait: String) -> void:
	## como a tela de luta pode ligar o telão: retrato do jogador na vaga azul, o dele espelhado na vermelha, scan por cima
	var pp := ROOT + "assets/sprites/fight/portrait_player.png"
	var po := ROOT + "assets/sprites/opponents/portrait_%s.png" % opp_portrait
	var scan: Image = F["arena_nacional_screen_scan"][0]
	if FileAccess.file_exists(pp):
		sc.blend_rect(load_png(pp).get_region(Rect2i(0, 0, 32, 32)), Rect2i(0, 0, 32, 32), SLOT_P)
		sc.blend_rect(scan, Rect2i(0, 0, 32, 32), SLOT_P)
	if FileAccess.file_exists(po):
		var o := load_png(po).get_region(Rect2i(0, 0, 32, 32))
		o.flip_x()
		sc.blend_rect(o, Rect2i(0, 0, 32, 32), SLOT_O)
		sc.blend_rect(scan, Rect2i(0, 0, 32, 32), SLOT_O)

func shadow_at(sc: Image, p: Vector2i) -> void:
	var shadow := load_png(ROOT + "assets/sprites/fight/fight_shadow.png")
	sc.blend_rect(shadow, Rect2i(0, 0, 48, 8), p - Vector2i(24, 4))

func fighter_at(sc: Image, path: String, frame: int, p: Vector2i, flip: bool) -> void:
	var fr := region_of(path, frame, 112, 104)
	if flip:
		fr.flip_x()
	put(sc, fr, p, PIV)

func hud(img: Image, opp_name: String, icon_id: String, opp_id := "") -> void:
	L.panel(img, 6, 6, 34, 34, "b0"); L.panel(img, 600, 6, 34, 34, "r0")
	L.text(img, "VOCÊ", 46, 6, "cream", 1)
	L.text_right(img, opp_name, 594, 6, "cream", 1)
	L.bar(img, 46, 16, 236, 12, 0.62, "gr2")
	L.bar(img, 358, 16, 236, 12, 0.48, "r2")
	L.panel(img, 292, 4, 56, 32, "d1")
	L.text_center(img, "1º", 320, 9, "g2", 1)
	L.text_center(img, "44", 320, 19, "y1", 2)
	var spr = load_png(ROOT + "assets/sprites/fight/portrait_player.png")
	img.blend_rect(spr, Rect2i(0, 0, 32, 32), Vector2i(7, 7))
	var op := ROOT + "assets/sprites/opponents/portrait_%s.png" % opp_id
	if opp_id != "" and FileAccess.file_exists(op):
		img.blend_rect(load_png(op), Rect2i(0, 0, 32, 32), Vector2i(601, 7))
	if icon_id != "":
		var ic: Image = F[icon_id + "_9"][0]
		img.blend_rect(ic, Rect2i(0, 0, 9, 9), Vector2i(346, 17))

func hands_mid(frame: int) -> Vector2i:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	var hs: Array = m["sprites"]["fight_player_victory"].get("hands", [])
	if hs.is_empty():
		return Vector2i(4, -83)
	var e: Dictionary = hs[clampi(frame, 0, hs.size() - 1)]
	var a: Array = e["hand_front"]
	var b: Array = e["hand_back"]
	return Vector2i(int(floor((float(a[0]) + float(b[0])) / 2.0)), int(floor((float(a[1]) + float(b[1])) / 2.0)))

func mock_arena() -> void:
	## prancha da arena: luta em pé (sinal LEU O CONTRA, ícone na vida dele, rostos no telão) e a vitória com o cinturão
	var W := 8 + 2 * 648
	var H := 34 + 360 + 8 + 360 + 8
	var board: Image = L.blank(W, H)
	L.R(board, 0, 0, W, H, "d1")
	label(board, "FASE 8B1 - ARENA NACIONAL (GINÁSIO GRANDE COBERTO, TELÃO, TV NACIONAL, LUZES EM X). PLACEHOLDER POR CÓDIGO. LUTADORES = DUBLÊS (ARTISTA DE PERSONAGENS)", 8, 6, "y1")
	label(board, "EM PÉ: NACIONAL 1 SEGURA O K.O. DE CONTRAGOLPE (LEU O CONTRA) - TELÃO COM OS 2 ROSTOS", 8, 20, "g3")
	label(board, "VITÓRIA: CINTURÃO NACIONAL ERGUIDO (CAMPEÃO NO CHÃO)", 656, 20, "g3")
	var ply := "assets/sprites/fight/fight_player_"
	for panel in 2:
		var sc := scene_base(panel)
		if panel == 0:
			screen_faces(sc, "opp_nac_1" if FileAccess.file_exists(ROOT + "assets/sprites/opponents/portrait_opp_nac_1.png") else "opp_reg_1")
			shadow_at(sc, Vector2i(296, 318)); shadow_at(sc, Vector2i(346, 318))
			fighter_at(sc, ply + "heavy.png", 2, Vector2i(296, 318), false)
			fighter_at(sc, opp_sheet("block", "opp_nac_1"), 1, Vector2i(346, 318), true)
			scene_front(sc, 1)
			hud(sc, "NACIONAL 1", "adv_cold_read", "opp_nac_1")
			var b: Image = scaled(F["ui_banner_opp_cold_read"][0], 2)
			put(sc, b, Vector2i(346, 196), b.get_size() / 2)
		else:
			screen_faces(sc, CHAMP_ID if FileAccess.file_exists(ROOT + "assets/sprites/opponents/portrait_%s.png" % CHAMP_ID) else "opp_james")
			var p := Vector2i(300, 318)
			shadow_at(sc, p); shadow_at(sc, Vector2i(372, 318))
			fighter_at(sc, opp_sheet("ko", CHAMP_ID, "opp_reg_3"), 4, Vector2i(372, 318), true)
			fighter_at(sc, ply + "victory.png", 1, p, false)
			put(sc, F["belt_national_raised"][1], p + hands_mid(1), RAISED_PIVOT)
			scene_front(sc, 0)
			hud(sc, "CAMPEÃO NACIONAL", "adv_champion", CHAMP_ID)
		board.blit_rect(sc, Rect2i(0, 0, 640, 360), Vector2i(8 + panel * 648, 34))
	# embaixo: a arena vazia e o recorte 2x do telão
	var solo: Image = scene_base(0)
	scene_front(solo, 0)
	board.blit_rect(solo, Rect2i(0, 0, 640, 360), Vector2i(8, 34 + 368))
	label(board, "VAZIA (FUNDO + PÚBLICO + CORDAS)", 12, 34 + 372, "y1")
	var reg := load_png(ROOT + "assets/sprites/fight/arena_regional_bg.png")
	var half := reg.get_region(Rect2i(0, 0, 640, 360))
	half.resize(320, 180, Image.INTERPOLATE_NEAREST)
	board.blit_rect(half, Rect2i(0, 0, 320, 180), Vector2i(656, 34 + 368))
	label(board, "REGIONAL (1/2), PARA COMPARAR", 660, 34 + 372, "y1")
	var tel := solo.get_region(Rect2i(SCREEN.position.x - 6, 46, SCREEN.size.x + 12, 84))
	put_k(board, tel, 656, 34 + 368 + 186, 2)
	board.save_png(MOCK + "fase8b1_arena_nacional.png")
	solo.save_png(MOCK + "fase8b1_arena_nacional_vazia.png")

func mock_arte() -> void:
	## prancha de conferência: ícones, sinais, cinturão (com o Vale e o amador para comparar), cartaz no centro e zoom
	var W := 1000
	var H := 720
	var b: Image = L.blank(W, H)
	L.R(b, 0, 0, W, H, "d1")
	label(b, "FASE 8B1 - CONFERÊNCIA DA ARTE (DIRETOR DE ARTE). PLACEHOLDER GERADO POR CÓDIGO", 8, 6, "y1")
	var y := 24
	label(b, "PASSIVAS DOS NACIONAIS: 16 (4X) / 9 (4X). AO LADO, AS DA 8A1 PARA COMPARAR (1X)", 8, y, "cream")
	y += 14
	var x := 8
	for id in ["adv_cold_read", "adv_oak_leg", "adv_champion"]:
		put_k(b, F[id][0], x, y, 4)
		put_k(b, F[id + "_9"][0], x + 70, y + 14, 4)
		label(b, id.replace("adv_", "").to_upper(), x, y + 70, "g3")
		x += 136
	for id in ["adv_iron_chin", "adv_wide_base", "adv_slippery", "adv_blindado", "adv_cold_read", "adv_oak_leg", "adv_champion"]:
		var p := ROOT + "assets/sprites/ui/%s.png" % id
		var im: Image = F[id][0] if F.has(id) else load_png(p)
		b.blend_rect(im, Rect2i(0, 0, 16, 16), Vector2i(x, y + 20))
		var p9 := ROOT + "assets/sprites/ui/%s_9.png" % id
		var im9: Image = F[id + "_9"][0] if F.has(id + "_9") else load_png(p9)
		b.blend_rect(im9, Rect2i(0, 0, 9, 9), Vector2i(x + 4, y + 40))
		x += 22
	y += 88
	label(b, "SINAIS (1X; NO JOGO 2X SOBRE A CABEÇA DELE)", 8, y, "cream")
	y += 14
	x = 8
	for id in ["ui_banner_opp_cold_read", "ui_banner_opp_oak_leg", "ui_banner_opp_sub_escape"]:
		var im: Image = F[id][0]
		b.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, y))
		x += im.get_width() + 10
	y += 40
	label(b, "CINTURÃO NACIONAL: GRANDE (3 QUADROS, 2X) / ERGUIDO (2X) / ÍCONES 16 E 9 (4X). EMBAIXO: VALE E AMADOR (2X)", 8, y, "cream")
	y += 14
	for i in 3:
		put_k(b, F["belt_national_big"][i], 8 + i * 248, y, 2)
	y += 110
	put_k(b, load_png(ROOT + "assets/sprites/ui/belt_regional_big.png").get_region(Rect2i(0, 0, 120, 52)), 8, y, 2)
	put_k(b, load_png(ROOT + "assets/sprites/ui/belt_amateur_big.png").get_region(Rect2i(0, 0, 112, 48)), 256, y, 2)
	put_k(b, F["belt_national_raised"][0], 500, y, 2)
	put_k(b, F["belt_national_raised"][1], 590, y, 2)
	put_k(b, F["icon_belt_national"][0], 690, y, 4)
	put_k(b, F["icon_belt_national_9"][0], 770, y + 14, 4)
	put_k(b, load_png(ROOT + "assets/sprites/ui/icon_belt_regional.png"), 830, y, 4)
	put_k(b, load_png(ROOT + "assets/sprites/ui/icon_belt_regional_9.png"), 900, y + 14, 4)
	label(b, "VALE 16/9", 830, y + 70, "g2")
	y += 110
	label(b, "CARTAZ/CONVITE NO CENTRO (2X, PONTO %d,%d) / 4X / ZOOM (1X)" % [POSTER_SPOT.x, POSTER_SPOT.y], 8, y, "cream")
	y += 14
	var cen := load_png(ROOT + "assets/sprites/center/center_bg.png")
	cen.blend_rect(F["wall_poster_league_national_center"][0], Rect2i(Vector2i.ZERO, POSTER), POSTER_SPOT)
	var clip := ROOT + "assets/sprites/center/wall_clipping_regional_framed.png"
	if FileAccess.file_exists(clip):
		var c := load_png(clip)
		cen.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(128, 90))
	var photo := ROOT + "assets/sprites/center/wall_photo_old_center.png"
	if FileAccess.file_exists(photo):
		var ph := load_png(photo).get_region(Rect2i(18, 0, 18, 21))
		cen.blend_rect(ph, Rect2i(0, 0, 18, 21), Vector2i(130, 128))
	var crop := cen.get_region(Rect2i(40, 30, 220, 200))
	put_k(b, crop, 8, y, 2)
	put_k(b, F["wall_poster_league_national_center"][0], 460, y, 4)
	b.blend_rect(F["ui_poster_league_national_zoom"][0], Rect2i(0, 0, 112, 148), Vector2i(630, y))
	put_k(b, F["arena_nacional_screen_scan"][0], 760, y, 4)
	label(b, "SCAN DO TELÃO (4X)", 760, y + 132, "g2")
	b.save_png(MOCK + "fase8b1_arte.png")
