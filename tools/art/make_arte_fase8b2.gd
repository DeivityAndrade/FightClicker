extends SceneTree
## Fase 8b2 (Diretor de Arte): COMPLEXO PICO AZUL (local 4). PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b2.gd              (sprites + mockups)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b2.gd -- --no-assets  (só mockups)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b2.gd -- --only-bg    (só elite_bg/elite_light)
## Depois: python tools/art/manifest_8b2.py (lê tools/art/fase8b2_sprites.json, que este script grava).
## Grava:
##   assets/sprites/elite/elite_bg.png, elite_light.png                         (sala larga do complexo, padrão da 6d2/8a2)
##   assets/sprites/elite/<GEN_ID>.png                                          (gerador novo: área da Comissão técnica)
##   assets/sprites/elite/wall_poster_james_signed_elite.png                    (cartaz do James assinado, parede da ala direita)
##   assets/sprites/equipment/<aparelho>_l0|l1_<quadro>_elite.png                (versões do complexo; mesma forma, pivô e quadros)
##   assets/sprites/ui/ui_poster_james_signed_zoom.png, icon_<GEN_ID>.png
##   assets/sprites/ui/icon_move_elite(_9).png, ui_move_card_elite(_ready|_dim).png, ui_badge_elite_zoom.png  (mudança = crachá)
##   assets/sprites/ui/icon_region_elite(_9).png, ui/map/ui_map_region_label_elite.png, map_tile_elite_region.png,
##   map_node_s|b_owned_marble.png, ui/skill_elt_catraca|laudo|vestiario|pico.png
##   docs/arte/mockups/fase8b2_*.png
## Pontos (pés = pivô) iguais aos do centro (8a2) para tudo que já existia. Novos: GEN_POS (onde ficava a porta do centro) e
## JAMES_POS (parede da ala direita). Conferência pixel a pixel no fim (CHECKS).
## Textos pintados: constantes TXT_* [ROT] (docs/fases/fase8b2-textos.md). Trocar e rodar de novo.

const TXT_BRAND := "PICO AZUL"                 # [ROT] nome curto do local (placa da parede, crachá)
const TXT_SCHOOL := "RAÍZES"                   # crachá
const TXT_JAMES_1 := "O VALE TEM"              # [ROT] cartaz assinado, 3 linhas do zoom
const TXT_JAMES_2 := "UMA ESCOLA."
const TXT_JAMES_3 := "EU CONFIRMO."
const TXT_JAMES_SIGN := "- J. BLINDADO"        # [ROT] assinatura (zoom, 5x7)
const TXT_JAMES_MINI := "EU CONFIRMO"          # 3x5, legível em 1x no cartaz da parede
const TXT_JAMES_HEAD := "BLINDADO"             # 3x5, faixa de cima do cartaz da parede
const TXT_BADGE := "CRACHÁ"                    # zoom do crachá

# Gerador novo (Comissão técnica, fase8b2-textos.md §2). Trocar aqui se o Designer mudar o id/ponto/tamanho.
const GEN_ID := "elite_staff"                  # sprite = elite/elite_staff.png, ícone = ui/icon_elite_staff.png
const GEN_SIZE := Vector2i(64, 112)
const GEN_PIVOT := Vector2i(32, 111)           # meio da base
const GEN_POS := Vector2i(432, 219)            # pés no pé da parede do fundo, onde ficava a porta do centro
const GEN_FPS := 4.0
const BENCH_DY := 8                            # bancada de pé (Artista de Personagens, 8b2)
const GEN_PEOPLE := "tools/art/fonte_8b2/elite_staff_pessoas.png"   # camada das pessoas (make_sprites_fase8b2_comissao.gd)

const JAMES_POS := Vector2i(340, 66)           # canto de cima à esquerda (parede livre entre o espelho e a TV, embaixo da placa PICO AZUL; a ala direita fica atrás do painel EQUIPE)
const JAMES_SIZE := Vector2i(46, 62)
const NICHO := Vector2i(392, 66)               # Polimento 2a: nicho dos cinturões 33x41 (x 392..424, y 66..106), à vista
const CLOCK_POS := Vector2i(481, 100)          # Polimento 2a: relógio de round 24x17 (x 481..504, y 100..116), embaixo do recorte do vulto (482,66 23x28)

var ROOT := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var MAN := {}
var LY := {}
var F := {}
var META := {}
var CHECKS := []

# ---------------------------------------------------------------- geometria (a mesma da 6d2 / 8a2)
const VPX := 320.0
const VPY := -28.0
const FLOOR_Y := 220
const BW0 := 70
const BW1 := 570
const STRIP_Y := 330
const PANEL_X := 506
const ALVO := Rect2i(273, 150, 98, 142)
const BEAM_Y := 26
const WAIN_Y := 150
const PIL_L := Rect2i(164, 18, 11, 202)
const PIL_R := Rect2i(468, 18, 11, 202)
const LEDS := [Vector2i(118, 46), Vector2i(230, 40), Vector2i(392, 40), Vector2i(522, 46)]

# ---------------------------------------------------------------- pontos (iguais aos do centro)
const P_FIGHTER := Vector2i(303, 272)
const P_BAG := Vector2i(336, 183)
const P_BAG_SIDE := Vector2i(258, 160)
const P_ROPE := Vector2i(296, 166)
const P_PERA_WALL := Vector2i(436, 46)
const P_TREAD := Vector2i(466, 324)
const P_ART_REST := Vector2i(192, 318)
const P_COACH := Vector2i(196, 236)
const P_MENTOR := Vector2i(132, 254)
const P_CRATE := Vector2i(116, 234)
const P_MENTOR2 := Vector2i(62, 256)
const P_METRO := Vector2i(240, 118)
const P_MURAL := Vector2i(176, 128)
const P_CAT := Vector2i(482, 66)  # recorte do vulto: parede livre entre o pilar e o painel fixado (o cartaz do James ocupa 340,66)
const ALLEY := {"tire": Vector2i(226, 58), "bike": Vector2i(246, 58), "gate": Vector2i(236, 74)}  # recortes do beco: parede livre entre o R e a porta de vidro
const P_ENVELOPE := Vector2i(250, 302)
const CREW_P := {"neighbor_1": Vector2i(72, 322), "neighbor_2": Vector2i(126, 322), "neighbor_3": Vector2i(590, 322),
	"uncle_1": Vector2i(400, 324), "uncle_2": Vector2i(484, 262), "coach_1": Vector2i(548, 250)}
const STUDENTS := [[Vector2i(390, 250), "direita"], [Vector2i(436, 257), "esquerda"], [Vector2i(530, 316), "esquerda"],
	[Vector2i(24, 300), "direita"]]
const STUDENT_SHEETS := ["student_1", "student_2", "student_3", "student_4"]
const GPIV := Vector2i(22, 67)

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	OUT = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	NO_ASSETS = OS.get_cmdline_user_args().has("--no-assets")
	L = load("res://tools/art/pixel_lib.gd").new()
	var f := FileAccess.open(ROOT + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	LY = MAN.layout
	make_bg()
	if OS.get_cmdline_user_args().has("--only-bg"):
		# Polimento 2a: refaz só elite_bg.png / elite_light.png (o resto foi retocado por outros scripts depois da 8b2)
		print("8b2: só o fundo (elite_bg, elite_light)")
		quit()
		return
	make_apparatus()
	make_generator()
	make_james_poster()
	make_move()
	make_region()
	if not NO_ASSETS:
		var fo := FileAccess.open(ROOT + "tools/art/fase8b2_sprites.json", FileAccess.WRITE)
		fo.store_string(JSON.stringify(META, "\t", true))
		fo.close()
	mock_sala()
	mock_pecas()
	check_sala()
	for c in CHECKS:
		print(c)
	print("8b2: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; mockups em ", MOCK)
	quit()

# ================================================================== util (iguais aos da 8a2)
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

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func res_abs(r: String) -> String:
	return ROOT + r.replace("res://", "")

var _cache := {}
func frame_of(id: String, q := 0) -> Image:
	var key := "%s#%d" % [id, q]
	if _cache.has(key):
		return _cache[key]
	var out: Image
	if F.has(id):
		out = F[id][clampi(q, 0, F[id].size() - 1)]
	else:
		var e := spr(id)
		var img := load_png(res_abs(str(e.file)))
		var fw := int(e.frame_size[0])
		var fh := int(e.frame_size[1])
		var n := maxi(img.get_width() / fw, 1)
		out = img.get_region(Rect2i(clampi(q, 0, n - 1) * fw, 0, fw, fh))
	_cache[key] = out
	return out

func nframes(id: String) -> int:
	if F.has(id):
		return F[id].size()
	return int(spr(id).get("frames", 1))

func pivot_of(id: String) -> Vector2i:
	if META.has(id):
		return Vector2i(int(META[id].pivot[0]), int(META[id].pivot[1]))
	var e := spr(id)
	return Vector2i(int(e.pivot[0]), int(e.pivot[1])) if e.has("pivot") else GPIV

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func color_name(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

func swap(src: Image, m: Dictionary) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var n := color_name(c)
			if m.has(n):
				var to: Color = L.col(m[n])
				to.a = c.a
				im.set_pixel(x, y, to)
	return im

func box(img: Image, x: int, y: int, w: int, h: int, fill: String, edge := "ink") -> void:
	L.R(img, x, y, w, h, edge)
	L.R(img, x + 1, y + 1, w - 2, h - 2, fill)

const MINI := {
	"D": ["##.", "#.#", "#.#", "#.#", "##."], "O": ["###", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."], "A": [".#.", "#.#", "###", "#.#", "#.#"],
	"L": ["#..", "#..", "#..", "#..", "###"], "E": ["###", "#..", "##.", "#..", "###"],
	"B": ["##.", "#.#", "##.", "#.#", "##."], "I": ["###", ".#.", ".#.", ".#.", "###"],
	"N": ["#.#", "###", "###", "#.#", "#.#"], "C": ["###", "#..", "#..", "#..", "###"],
	"P": ["##.", "#.#", "##.", "#..", "#.."], "M": ["#.#", "###", "#.#", "#.#", "#.#"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"], "Z": ["###", "..#", ".#.", "#..", "###"],
	"S": ["###", "#..", "###", "..#", "###"], "Í": [".#.", "...", ".#.", ".#.", ".#."],
	"F": ["###", "#..", "##.", "#..", "#.."], "T": ["###", ".#.", ".#.", ".#.", ".#."],
	"G": ["###", "#..", "#.#", "#.#", "###"], "U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"J": ["..#", "..#", "..#", "#.#", "###"], ".": ["...", "...", "...", "...", ".#."],
	"-": ["...", "...", "###", "...", "..."],
}

func mini_text(img: Image, s: String, x: int, y: int, c) -> void:
	for i in s.length():
		if s[i] == " " or not MINI.has(s[i]):
			continue
		var g: Array = MINI[s[i]]
		for r in 5:
			for k in 3:
				if g[r][k] == "#":
					L.P(img, x + i * 4 + k, y + r, c)

func mini_w(s: String) -> int:
	return s.length() * 4 - 1

## marca Pico Azul: pico azul com neve branca (w x h), sem contorno externo
func peak(img: Image, x: int, y: int, w: int, h: int, snow := true) -> void:
	for r in h:
		var hw := int(round(float(r + 1) * w / (2.0 * h)))
		var cx := x + w / 2
		L.R(img, cx - hw, y + r, hw * 2, 1, "b2")
		L.R(img, cx, y + r, hw, 1, "b1")
		if snow and r < h / 3:
			L.R(img, cx - hw, y + r, hw * 2, 1, "white")
			L.R(img, cx, y + r, hw, 1, "b3")

# ================================================================== FUNDO: elite_bg (640x360)
func floor_hw(y: float) -> float:
	return 250.0 * (y - VPY) / (FLOOR_Y - VPY)

func side_s(x: float) -> float:
	return absf(VPX - x) / (VPX - BW0)

func side_y(x: float, yb: float) -> float:
	return VPY + (yb - VPY) * side_s(x)

func on_floor(x: int, y: int) -> bool:
	return y >= FLOOR_Y and absf(x + 0.5 - VPX) <= floor_hw(y + 0.5)

var BG: Image

func make_bg() -> void:
	var img: Image = L.blank(640, 360)
	L.R(img, 0, 0, 640, 360, "ink")
	paint_back_wall(img)
	paint_side_walls(img)
	paint_floor(img)
	paint_left_bay(img)
	paint_center_bay(img)
	paint_right_bay(img)
	paint_pillars(img)
	paint_beam(img)
	for p in LEDS:
		blend(img, light_bar(true), p.x - 28, p.y)
	room_light(img)
	L.R(img, 0, 0, 640, 18, "ink")
	BG = img
	save_sheet("elite_bg", "elite/elite_bg.png", [img], 0.0, Vector2i.ZERO)
	save_sheet("elite_light", "elite/elite_light.png", [light_bar(true), light_bar(false)], 0.0, Vector2i(28, 0))

## luminária linear (56x6): 2 cabos finos, perfil preto, difusor branco com reflexo azul. Quadro 1 = apagada.
func light_bar(on: bool) -> Image:
	var im: Image = L.blank(56, 6)
	L.R(im, 8, 0, 1, 3, "g0"); L.R(im, 47, 0, 1, 3, "g0")
	L.R(im, 0, 3, 56, 3, "ink")
	L.R(im, 1, 3, 54, 1, "d2")
	L.R(im, 1, 4, 54, 1, "white" if on else "g1")
	L.R(im, 2, 5, 52, 1, "b3" if on else "d2")
	return im

func paint_back_wall(img: Image) -> void:
	# alto: concreto liso em placas grandes (60x66, juntas finas); embaixo, ripado de nogueira com filete de ouro
	for y in range(18, FLOOR_Y):
		for x in range(BW0, BW1):
			var c := "g3"
			if y < WAIN_Y - 2:
				if (x - BW0) % 60 == 59 or (y - 18) % 66 == 65:
					c = "g2"
				elif hsh(x, y, 3) < 0.035:
					c = "cream"
				elif hsh(x, y, 7) < 0.012:
					c = "g2"
			elif y < WAIN_Y:
				c = "y1" if y == WAIN_Y - 2 else "y0"
			else:
				var k := posmod(x - BW0, 5)
				c = "br1"
				if k == 0:
					c = "br0"
				elif k == 1:
					c = "br2"
				elif hsh(x / 5, y / 9, 5) < 0.18 and k == 3:
					c = "br2"
				if y >= FLOOR_Y - 6:
					c = "d1" if y >= FLOOR_Y - 5 else "y0"
				if y >= FLOOR_Y - 2:
					c = "ink"
			L.P(img, x, y, c)
	# forro escuro acima da viga, com spots embutidos
	for y in range(18, 26):
		for x in range(BW0, BW1):
			L.P(img, x, y, "d1" if y < 24 else "d2")
	for x in range(BW0 + 20, BW1, 40):
		L.R(img, x, 21, 3, 1, "white"); L.R(img, x - 1, 22, 5, 1, "g2")

func paint_side_walls(img: Image) -> void:
	# paredes laterais: pano de vidro do chão ao forro com a cidade lá embaixo (o complexo fica no alto)
	for side in [0, 1]:
		var xa := 0 if side == 0 else BW1
		var xb := BW0 if side == 0 else 640
		for x in range(xa, xb):
			var yt := side_y(x, 18.0)
			var yg0 := int(side_y(x, 30.0))
			var yg1 := int(side_y(x, 206.0))
			var yf := side_y(x + 0.5, float(FLOOR_Y))
			for y in range(18, mini(int(yf), 360)):
				var c := "d1"
				if y >= int(yt):
					if y < yg0:
						c = "d2"
					elif y <= yg1:
						c = city(x, y, yg0, yg1, side)
					else:
						c = "br1" if posmod(x, 5) != 0 else "br0"
					if y >= int(yf) - 3:
						c = "ink"
				L.P(img, x, y, c)
			L.P(img, x, yg0, "ink"); L.P(img, x, yg1, "st0"); L.P(img, x, yg1 + 1, "g3")

func city(x: int, y: int, y0: int, y1: int, side: int) -> String:
	var u := float(y - y0) / float(maxi(y1 - y0, 1))
	# montantes de aço
	var xm := x if side == 0 else 639 - x
	if xm % 14 == 0:
		return "st0"
	if xm % 14 == 1:
		return "st2"
	# céu: azul claro em cima, mais claro perto do horizonte
	var c := "b3"
	if u > 0.35 and bayer(x, y) < (u - 0.35) * 2.0:
		c = "white"
	# prédios: altura por coluna de 5 px
	var col := xm / 5
	var top := 0.45 + hsh(col, side, 41) * 0.3
	if u > top:
		c = "st2" if hsh(col, 1, 43) < 0.5 else "st1"
		if posmod(xm, 5) in [1, 3] and posmod(y, 4) == 1 and hsh(x, y, 47) < 0.5:
			c = "b3"
		if u > 0.9:
			c = "st0"
	# reflexo do vidro em diagonal
	if (xm + y) % 23 == 0 and u < 0.7:
		c = "white"
	return c

func paint_floor(img: Image) -> void:
	# borracha grafite em placas grandes; área de treino azul da escola com linha branca em volta do alvo
	for y in range(FLOOR_Y, 360):
		var hw := floor_hw(y + 0.5)
		var t := (float(y) - VPY)
		for x in range(0, 640):
			if not on_floor(x, y) and y < 300:
				continue
			var u := (x + 0.5 - VPX) / hw * 250.0
			var depth := 248.0 * 248.0 / t
			var c := "d2"
			var du := posmod(int(floor(u + 1000.0)), 100)
			var dv := posmod(int(floor(depth * 0.9)), 60)
			var in_zone := u > -96.0 and u < 98.0 and y >= 232 and y < 296
			if in_zone:
				c = "b1"
				if absf(u + 96.0) < 1.4 or absf(u - 98.0) < 1.4 or y == 232 or y == 233:
					c = "white"
				elif hsh(x, y, 9) < 0.04:
					c = "b0"
			elif du == 0 or dv == 0:
				c = "d1"
			elif hsh(x, y, 9) < 0.04:
				c = "g0"
			L.P(img, x, y, c)
	# tatame (onde a arte deita): vermelho, borda de ouro
	for y in range(292, 330):
		var hw := floor_hw(y + 0.5)
		for x in range(0, 640):
			var u := (x + 0.5 - VPX) / hw * 250.0
			if u < -228.0 or u > -78.0:
				continue
			var c := "r1"
			if posmod(int(floor((u + 228.0) / 50.0)), 2) == 1:
				c = "r0"
			if absf(u + 228.0) < 1.2 or absf(u + 78.0) < 1.2 or y == 292:
				c = "ink"
			elif absf(u + 226.0) < 1.2 or absf(u + 80.0) < 1.2 or y == 293:
				c = "y0"
			L.P(img, x, y, c)

func paint_left_bay(img: Image) -> void:
	# vidro interno para o salão do ringue (o complexo tem um ringue de verdade do outro lado)
	var r := Rect2i(80, 40, 78, 44)
	L.R(img, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := "d1"
			var cone := absf(x - 119.0) < (y - 40.0) * 0.6 + 4.0
			if cone and bayer(x, y) < 0.5:
				c = "d2"
			if y > 72:
				c = "g0" if bayer(x, y) < 0.5 else "d2"   # lona do ringue lá dentro
			L.P(img, x, y, c)
	# cordas (vermelha, branca, azul) e poste do canto
	for k in 3:
		L.R(img, r.position.x, 56 + k * 6, r.size.x, 1, ["r2", "white", "b2"][k])
	L.R(img, 98, 52, 3, 22, "st2"); L.R(img, 98, 52, 1, 22, "st3"); L.R(img, 96, 52, 7, 2, "r1")
	L.ellipse(img, 119, 41, 4, 1.5, "y2")
	for k in 6:
		L.P(img, r.position.x + 6 + k, r.position.y + 2 + k * 2, "g1")
	L.R(img, r.position.x - 1, r.end.y, r.size.x + 2, 1, "st2")
	# rack baixo de halteres no pé da parede (atrás do 2º mentor e do caixote)
	L.R(img, 76, 200, 84, 3, "ink"); L.R(img, 77, 200, 82, 1, "st3")
	for lx in [78, 156]:
		L.R(img, lx, 203, 2, 16, "st0")
	for k in 7:
		var hx := 82 + k * 11
		L.R(img, hx, 194, 3, 6, "ink"); L.R(img, hx + 6, 194, 3, 6, "ink"); L.R(img, hx + 2, 196, 5, 2, "st2")
		L.P(img, hx + 1, 195, "g1"); L.P(img, hx + 7, 195, "g1")

func paint_center_bay(img: Image) -> void:
	# R da escola em letras de aço escovado com halo azul (luz por trás)
	var sym := load_png(ROOT + "assets/sprites/ui/school_symbol_32.png")
	for y in 32:
		for x in 32:
			if sym.get_pixel(x, y).a > 0.0:
				for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 1)]:
					var px: int = 188 + x + d.x
					var py: int = 46 + y + d.y
					if color_name(img.get_pixel(px, py)) in ["g3", "cream", "g2"]:
						L.P(img, px, py, "b3")
	for y in 32:
		for x in 32:
			var c := sym.get_pixel(x, y)
			if c.a > 0.0:
				var n := color_name(c)
				L.P(img, 188 + x, 46 + y, "st3" if n in ["b2", "b3", "white", "cream"] else "st1")
	# prateleira flutuante de nogueira do Metrônomo (240,118)
	L.R(img, 218, 118, 50, 4, "ink")
	L.R(img, 219, 118, 48, 1, "br3"); L.R(img, 219, 119, 48, 2, "br2")
	L.R(img, 254, 110, 4, 8, "ink"); L.R(img, 255, 111, 2, 7, "b2"); L.P(img, 255, 110, "white")
	# painel de nogueira do mural (o mural cobre: 176,128 55x23)
	box(img, 176, 128, 55, 23, "br1")
	# espelho sem moldura com fita de LED em cima (x 270..332, y 52..146)
	var mr := Rect2i(270, 52, 62, 94)
	L.R(img, mr.position.x - 1, mr.position.y - 3, mr.size.x + 2, mr.size.y + 4, "ink")
	L.R(img, mr.position.x, mr.position.y - 2, mr.size.x, 1, "white")
	for y in range(mr.position.y, mr.end.y):
		for x in range(mr.position.x, mr.end.x):
			var c := "g3"
			var k := (x - mr.position.x) + (y - mr.position.y) * 0.5
			if posmod(int(k), 46) < 2 or posmod(int(k) + 9, 46) < 1:
				c = "white"
			elif y > mr.end.y - 30 and bayer(x, y) < float(y - (mr.end.y - 30)) / 40.0:
				c = "g2"
			L.P(img, x, y, c)
	L.R(img, mr.position.x - 1, mr.end.y, mr.size.x + 2, 1, "st3")
	# relógio de round (digital, dígitos azuis). Polimento 2a: saiu de (408,80) para CLOCK_POS, embaixo do recorte do vulto,
	# para o nicho dos cinturões caber na parede livre ao lado do cartaz do James
	box(img, CLOCK_POS.x, CLOCK_POS.y, 24, 17, "d1")
	L.text(img, "3:00", CLOCK_POS.x + 1, CLOCK_POS.y + 2, "b3", 1)
	for i in 3:
		L.R(img, CLOCK_POS.x + 4 + i * 6, CLOCK_POS.y + 12, 4, 2, ["gr2", "y1", "r2"][i])
	# a porta do centro virou parede: aqui fica a área da Comissão técnica (sprite GEN_ID em GEN_POS)
	# rodapé com tomada de piso (fica atrás da bancada)
	L.R(img, 404, 206, 6, 6, "ink"); L.R(img, 405, 207, 4, 4, "g3")
	# gancho da corda no ripado (296,166)
	L.R(img, 294, 162, 5, 2, "ink"); L.R(img, 295, 162, 3, 1, "st3"); L.R(img, 296, 164, 1, 3, "st2")
	# banco estofado atrás do Osmar
	L.R(img, 178, 198, 70, 6, "ink"); L.R(img, 179, 199, 68, 2, "d2"); L.R(img, 179, 201, 68, 2, "d1")
	for lx in [184, 240]:
		L.R(img, lx, 204, 3, 15, "ink"); L.R(img, lx + 1, 204, 1, 15, "st2")
	# toalha dobrada e garrafinha
	L.R(img, 186, 193, 12, 5, "ink"); L.R(img, 187, 194, 10, 3, "white"); L.R(img, 187, 196, 10, 1, "b3")
	L.R(img, 230, 189, 5, 9, "ink"); L.R(img, 231, 190, 3, 8, "b2"); L.P(img, 231, 190, "white")

func paint_right_bay(img: Image) -> void:
	# placa iluminada PICO AZUL (x 340..410, y 47..63): na parede livre, acima do cartaz do James
	box(img, 340, 47, 70, 17, "d1")
	L.R(img, 341, 48, 68, 1, "d2")
	peak(img, 344, 50, 14, 11)
	var tw: int = L.text_w(TXT_BRAND, 1)
	L.text(img, TXT_BRAND, 362 + (44 - tw) / 2, 52, "white", 1)
	# o cartaz do James assinado entra por cima em JAMES_POS (parede lisa embaixo)
	# nicho iluminado dos cinturões (NICHO, 33x41): nacional, Vale e amador. Polimento 2a: saiu de x 534..566 (atrás do painel
	# da loja) para a parede livre entre o cartaz do James (x 340..385) e a TV da Comissão (x 406.., y 108..); a pera fica à direita.
	var nx := NICHO.x
	var ny := NICHO.y
	box(img, nx, ny, 33, 41, "br1")
	L.R(img, nx + 2, ny + 2, 29, 37, "d1")
	L.R(img, nx + 2, ny + 2, 29, 1, "white"); L.R(img, nx + 2, ny + 3, 29, 1, "b3")
	for s in 3:
		var sy := ny + 14 + s * 11
		L.R(img, nx + 2, sy, 29, 2, "g3"); L.R(img, nx + 2, sy + 2, 29, 1, "d2")
	var belts := [["r0", "y1", "b0"], ["ink", "y0", "b2"], ["r1", "y1", "y1"]]
	for i in 3:
		var by := ny + 6 + i * 11
		var b: Array = belts[i]
		L.R(img, nx + 4, by, 25, 5, "ink"); L.R(img, nx + 5, by + 1, 23, 3, b[0])
		L.ellipse(img, nx + 16.5, by + 2.5, 6, 4.5, "ink"); L.ellipse(img, nx + 16.5, by + 2.5, 5, 3.5, b[1]); L.ellipse(img, nx + 16.5, by + 2.5, 2, 1.5, b[2])
		L.P(img, nx + 14, by, "y2")
	# planta alta no canto (embaixo do cartaz, fica atrás do tio 2)
	L.R(img, 486, 204, 12, 15, "ink"); L.R(img, 487, 205, 10, 14, "g0"); L.R(img, 487, 205, 10, 1, "g1")
	for k in 16:
		var ly := 176 + int(hsh(k, 1, 71) * 28.0)
		var spread := 3.0 + float(ly - 176) * 0.25
		var lx := 492 + int((hsh(k, 2, 73) - 0.5) * 2.0 * spread)
		L.ellipse(img, lx + 0.5, ly + 0.5, 2.5, 3.5, "ink")
		L.ellipse(img, lx + 0.5, ly + 0.5, 1.5, 2.5, "gr1" if k % 3 else "gr2")
		L.P(img, lx, ly - 1, "gr3" if k % 4 == 0 else "gr2")

func paint_pillars(img: Image) -> void:
	# pilares pretos foscos com filete de ouro e sapata de latão
	for p: Rect2i in [PIL_L, PIL_R]:
		for y in range(p.position.y, p.end.y):
			for x in range(p.position.x, p.end.x):
				var k := x - p.position.x
				var c := "d2"
				if k == 0 or k == p.size.x - 1:
					c = "ink"
				elif k == 1:
					c = "g0"
				elif k == p.size.x - 2:
					c = "d1"
				elif k == 5:
					c = "y0" if y > WAIN_Y else "d1"
				if y >= p.end.y - 8 and k > 0 and k < p.size.x - 1:
					c = "y1" if y == p.end.y - 8 else "y0"
				L.P(img, x, y, c)

func paint_beam(img: Image) -> void:
	L.R(img, BW0, BEAM_Y - 1, BW1 - BW0, 9, "ink")
	L.R(img, BW0, BEAM_Y, BW1 - BW0, 1, "g0")
	L.R(img, BW0, BEAM_Y + 1, BW1 - BW0, 5, "d2")
	L.R(img, BW0, BEAM_Y + 6, BW1 - BW0, 1, "d1")
	for gx in [257, 335]:
		L.R(img, gx - 3, BEAM_Y + 1, 8, 5, "y0"); L.R(img, gx - 3, BEAM_Y + 1, 8, 1, "y1")
		L.R(img, gx - 1, BEAM_Y + 7, 4, 1, "ink"); L.R(img, gx, BEAM_Y + 7, 2, 1, "st3")

func light_step(x: int, y: int) -> int:
	var best := -9.0
	for p in LEDS:
		var d := Vector2(x - p.x, (y - p.y - 30) * 0.8).length() / 300.0
		best = maxf(best, 1.05 - d * 1.8)
	for wpos in [Vector2(30, 120), Vector2(610, 120)]:
		var d2 := Vector2(x - wpos.x, (y - wpos.y) * 0.7).length() / 200.0
		best = maxf(best, 0.85 - d2 * 1.5)
	best -= clampf(float(y - 270) / 140.0, 0.0, 0.25)
	var base := floorf(best)
	var fr := clampf((best - base - 0.5) * 3.0 + 0.5, 0.0, 1.0)
	return clampi(int(base) + (1 if fr > bayer(x, y) else 0), -2, 0)

func room_light(img: Image) -> void:
	for y in range(18, 360):
		for x in range(0, 640):
			var c := img.get_pixel(x, y)
			if c.a == 0.0 or color_name(c) in ["ink", "white", "y2", "b3"]:
				continue
			var st := light_step(x, y)
			if st != 0:
				img.set_pixel(x, y, L.shade(c, st))
	# reflexo do chão encerado embaixo das luminárias (brilho em faixas)
	for y in range(226, 300):
		for x in range(0, 640):
			if not on_floor(x, y):
				continue
			for p in LEDS:
				if absf(x - p.x) < 22.0 - (y - 226) * 0.1 and posmod(y, 3) == 0 and bayer(x, y) < 0.35:
					var c := img.get_pixel(x, y)
					if color_name(c) != "white":
						img.set_pixel(x, y, L.shade(c, 1))

# ================================================================== APARELHOS _elite (forma igual, material novo)
## Base: a versão da academia quando existe; senão a da garagem (as mesmas fontes que o centro usou). Mesmo quadro, pivô, fps e anim.
const MAT := {
	# Saco de laboratório: corpo branco com faixas azul-marinho (l1); couro grafite (l0)
	"bag_l1": {"d1": "g2", "d2": "g3", "g0": "cream", "g2": "white", "r1": "b0", "r2": "b1", "r3": "b2"},
	"bag_l0": {"br0": "d1", "br1": "d2", "br2": "g0", "br3": "g1"},
	# Corda cronometrada: cabo dourado, punhos pretos (l1); cabo de aço com punhos azuis (l0)
	"rope_l1": {"st1": "y0", "st3": "y1", "br1": "ink", "br3": "d2"},
	"rope_l0": {"r1": "st2", "r2": "st3", "d1": "b1", "d2": "b2"},
	# Esteira com telemetria: preta com painel azul claro (l1); preta com faixa dourada (l0)
	"treadmill_l1": {"white": "g1", "g3": "g0", "g2": "d2", "g1": "d1", "gr1": "b1", "gr2": "b2", "gr3": "b3"},
	"treadmill_l0": {"white": "g1", "g3": "g0", "g2": "d2", "g1": "d1", "gr1": "y0", "gr3": "y1"},
	# Pera com sensor: pera de couro preto, plataforma de nogueira (l1); pera azul (l0)
	"speed_bag_l1": {"r0": "d1", "r1": "d2", "r2": "g0", "r3": "g1", "br2": "br1", "br3": "br2"},
	"speed_bag_l0": {"r0": "b0", "r1": "b1", "r2": "b2", "r3": "b3"},
	# Boneco articulado de elite: couro preto com costura dourada (l1); lona azul-marinho (l0)
	"grappling_dummy_l1": {"b0": "d1", "b1": "d2", "b2": "g0", "b3": "y0"},
	"grappling_dummy_l0": {"g1": "b0", "g2": "b1", "g3": "b2", "cream": "b3"},
	# Saco de lona tripla: azul-marinho com cintas de aço (l1); grafite (l0)
	"kick_bag_l1": {"d1": "b0", "d2": "b1", "g0": "b2", "g2": "b3", "br2": "st1", "br3": "st2", "y0": "st3"},
	"kick_bag_l0": {"br1": "d1", "br2": "d2", "br3": "g0", "y0": "g1", "y1": "g2"},
}
const APP_SHEETS := {
	"bag": ["idle", "hit", "side"],
	"rope": ["idle", "swing", "swing_back"],
	"treadmill": ["idle", "run", "side"],
	"speed_bag": ["idle", "hit", "wall", "wall_swing"],
	"grappling_dummy": ["idle", "hit", "rest"],
	"kick_bag": ["idle", "hit", "rest"],
}

func make_apparatus() -> void:
	for base in APP_SHEETS:
		for lv in [0, 1]:
			for q in APP_SHEETS[base]:
				var plain := "%s_l%d_%s" % [base, lv, q]
				var src_id := plain + "_gym" if not spr(plain + "_gym").is_empty() else plain
				if spr(src_id).is_empty():
					continue
				var e := spr(src_id)
				var sheet := load_png(res_abs(str(e.file)))
				var fw := int(e.frame_size[0])
				var fh := int(e.frame_size[1])
				var frames := []
				for i in maxi(sheet.get_width() / fw, 1):
					frames.append(swap(sheet.get_region(Rect2i(i * fw, 0, fw, fh)), MAT["%s_l%d" % [base, lv]]))
				var cid := plain + "_elite"
				var pv: Array = e.get("pivot", [0, 0])
				save_sheet(cid, "equipment/" + cid + ".png", frames, float(e.get("fps", 0.0)), Vector2i(int(pv[0]), int(pv[1])))
				META[cid]["from"] = src_id

# ================================================================== GERADOR: área da Comissão técnica
## Placeholder de "equipamento de elite" que lê como a comissão: TV de replay na parede, bancada de pé com notebook e café,
## maleta de fisio na prateleira de baixo e um tripé de câmera. 4 quadros: o replay anda, o REC pisca.
## As pessoas (analista de colete com prancheta; fisio de agasalho com cronômetro e toalha) são do Artista de Personagens:
## camada GEN_PEOPLE, gerada por make_sprites_fase8b2_comissao.gd e posta por cima da bancada no fim de gen_frame.
func gen_frame(q: int) -> Image:
	var w := GEN_SIZE.x
	var h := GEN_SIZE.y
	var im: Image = L.blank(w, h)
	# TV de replay (suporte na parede)
	L.R(im, 30, 30, 4, 6, "ink"); L.R(im, 31, 30, 2, 6, "st1")
	box(im, 6, 0, 52, 31, "d1")
	L.R(im, 7, 1, 50, 1, "d2")
	var sc := Rect2i(9, 3, 46, 24)
	L.R(im, sc.position.x, sc.position.y, sc.size.x, sc.size.y, "b0")
	for y in range(sc.position.y, sc.end.y):
		if y % 3 == 0:
			L.R(im, sc.position.x, y, sc.size.x, 1, "d1")
	# lona e cordas do replay
	L.R(im, sc.position.x, sc.end.y - 6, sc.size.x, 6, "b1")
	L.R(im, sc.position.x, sc.end.y - 13, sc.size.x, 1, "g1")
	# os dois lutadores do replay (silhuetas 2 tons), o da escola avança 1 px por quadro
	var ax := 20 + q
	L.R(im, ax, 9, 3, 3, "b3"); L.R(im, ax - 1, 12, 5, 6, "b3"); L.R(im, ax + 4, 12, 3 + (1 if q % 2 == 0 else 0), 2, "b3")
	L.R(im, ax - 1, 18, 2, 3, "b3"); L.R(im, ax + 2, 18, 2, 3, "b3")
	var bx := 38
	L.R(im, bx, 10, 3, 3, "g2"); L.R(im, bx - 1, 13, 5, 6, "g2"); L.R(im, bx - 1, 19, 2, 2, "g2"); L.R(im, bx + 2, 19, 2, 2, "g2")
	# linha do gráfico e o REC
	for k in 14:
		L.P(im, 39 + k, 6 + int(round(sin((k + q * 2) * 0.9) * 1.5)), "gr3")
	if q < 2:
		L.R(im, 11, 5, 2, 2, "r2")
	L.R(im, 14, 5, 6, 1, "white")
	# bancada (tampo branco, borda de aço). 8b2 Artista de Personagens: desceu BENCH_DY px para a altura de bancada de
	# pé (cintura de quem está na frente); prancheta e cronômetro saíram do tampo e foram para as mãos da comissão.
	var d := BENCH_DY
	box(im, 2, 66 + d, 60, 5, "white")
	L.R(im, 3, 69 + d, 58, 1, "g3")
	L.R(im, 2, 71 + d, 60, 1, "ink")
	for lx in [7, 54]:
		L.R(im, lx, 72 + d, 3, 38 - d, "ink"); L.R(im, lx + 1, 72 + d, 1, 38 - d, "st2")
		L.R(im, lx - 2, 109, 7, 2, "ink")
	# prateleira de baixo com a maleta de fisio (cruz vermelha) e garrafas
	var ds := d - 3
	L.R(im, 9, 94 + ds, 46, 3, "ink"); L.R(im, 10, 94 + ds, 44, 1, "st3")
	box(im, 23, 83 + ds, 18, 11, "white"); L.R(im, 24, 92 + ds, 16, 1, "g3"); L.R(im, 31, 85 + ds, 2, 6, "r2"); L.R(im, 29, 87 + ds, 6, 2, "r2")
	L.R(im, 29, 81 + ds, 6, 2, "ink")
	for k in 3:
		L.R(im, 12 + k * 3, 85 + ds, 2, 9, "ink"); L.R(im, 12 + k * 3, 86 + ds, 1, 8, "b2"); L.P(im, 12 + k * 3, 85 + ds, "white")
	# notebook aberto (tela com os números), no meio do tampo, entre as duas pessoas
	box(im, 23, 54 + d, 18, 12, "d1")
	L.R(im, 25, 56 + d, 14, 8, "b1")
	for k in 3:
		L.R(im, 26, 57 + d + k * 2, 6 + ((k + q) % 3) * 2, 1, "b3")
	L.R(im, 21, 65 + d, 22, 2, "st2"); L.R(im, 21, 66 + d, 22, 1, "ink")
	# copo de café (Sala de vídeo com café)
	L.R(im, 44, 61 + d, 4, 5, "ink"); L.R(im, 45, 62 + d, 2, 4, "cream"); L.P(im, 45, 61 + d, "br1"); L.P(im, 48, 63 + d, "ink")
	# tripé com câmera no canto direito (em cima do tampo; a câmera fica na altura de antes, acima da cabeça do fisio)
	L.line(im, 59, 42, 56, 64 + d, "ink"); L.line(im, 59, 42, 62, 64 + d, "ink"); L.line(im, 59, 42, 59, 64 + d, "st1")
	box(im, 55, 36, 9, 7, "d2"); L.R(im, 52, 38, 4, 3, "ink"); L.P(im, 53, 39, "b3")
	if q % 2 == 0:
		L.P(im, 62, 37, "r2")
	# as pessoas da comissão (Artista de Personagens: make_sprites_fase8b2_comissao.gd), NA FRENTE da bancada
	var pp := ROOT + GEN_PEOPLE
	if FileAccess.file_exists(pp):
		var lay := load_png(pp)
		var fr := lay.get_region(Rect2i(q * w, 0, w, h))
		blend(im, fr, 0, 0)
	elif q == 0:
		CHECKS.append("AVISO comissão: sem a camada de pessoas (%s)" % GEN_PEOPLE)
	return im

func make_generator() -> void:
	var frames := []
	for q in 4:
		frames.append(gen_frame(q))
	save_sheet(GEN_ID, "elite/%s.png" % GEN_ID, frames, GEN_FPS, GEN_PIVOT)
	# ícone 16x16 do painel EQUIPE: prancheta de aço com os vistos azuis e o cronômetro
	var ic: Image = L.blank(16, 16)
	box(ic, 2, 2, 10, 13, "st2")
	L.R(ic, 3, 4, 8, 10, "white")
	for k in 3:
		L.P(ic, 4, 6 + k * 3, "b2"); L.P(ic, 5, 7 + k * 3, "b2"); L.R(ic, 6, 7 + k * 3, 4, 1, "g2")
	L.R(ic, 5, 1, 4, 2, "ink"); L.R(ic, 6, 1, 2, 1, "st3")
	L.ellipse(ic, 12.5, 12.5, 3.5, 3.5, "ink"); L.ellipse(ic, 12.5, 12.5, 2.5, 2.5, "st3"); L.P(ic, 12, 11, "ink"); L.P(ic, 12, 12, "ink")
	L.R(ic, 11, 8, 3, 1, "y0")
	save_sheet("icon_" + GEN_ID, "ui/icon_%s.png" % GEN_ID, [ic], 0.0, Vector2i.ZERO)

# ================================================================== CARTAZ DO JAMES ASSINADO
func james_portrait() -> Image:
	return load_png(ROOT + "assets/sprites/opponents/portrait_opp_james.png")

## rabisco da assinatura (caneta azul) de (x0,y0) a largura w
func signature(im: Image, x0: int, y0: int, w: int, c := "b1") -> void:
	var py := y0
	for k in w:
		var y := y0 + int(round(sin(k * 1.3) * 2.0 - k * 0.12))
		if k > 0:
			L.line(im, x0 + k - 1, py, x0 + k, y, c)
		py = y
	L.line(im, x0, y0 + 3, x0 + w, y0 + 1, c)

func make_james_poster() -> void:
	var w := JAMES_SIZE.x
	var h := JAMES_SIZE.y
	var im: Image = L.blank(w, h)
	box(im, 0, 0, w, h, "white")
	L.R(im, 1, h - 2, w - 2, 1, "g3")
	# faixa de cima azul-marinho com BLINDADO em ouro
	L.R(im, 1, 1, w - 2, 9, "b0")
	mini_text(im, TXT_JAMES_HEAD, (w - mini_w(TXT_JAMES_HEAD)) / 2, 3, "y1")
	# foto: o retrato do James (o mesmo do HUD), com moldura fina
	var ph := james_portrait()
	L.R(im, (w - 34) / 2, 11, 34, 34, "ink")
	blend(im, ph, (w - 32) / 2, 12)
	# EU CONFIRMO (3x5) e a assinatura passando por cima da foto
	mini_text(im, TXT_JAMES_MINI, (w - mini_w(TXT_JAMES_MINI)) / 2, 47, "ink")
	signature(im, 8, 56, 30)
	signature(im, 24, 38, 16)
	# fita nos dois cantos de cima
	for tx in [0, w - 6]:
		for x in range(tx, tx + 6):
			for y in range(0, 3):
				if (x + y) % 2 == 0 or y == 1:
					L.P(im, x, y, "cream")
	save_sheet("wall_poster_james_signed_elite", "elite/wall_poster_james_signed_elite.png", [im], 0.0, Vector2i.ZERO)
	# zoom 112x148 com o texto inteiro
	var zw := 112
	var zh := 148
	var z: Image = L.blank(zw, zh)
	box(z, 0, 0, zw, zh, "white")
	L.R(z, 1, 1, zw - 2, 18, "b0")
	L.text_center(z, "JAMES BLINDADO", zw / 2, 6, "y1", 1)
	L.R(z, zw / 2 - 33, 22, 66, 66, "ink")
	blend(z, scaled(ph, 2), zw / 2 - 32, 23)
	L.text_center(z, TXT_JAMES_1, zw / 2, 93, "ink", 1)
	L.text_center(z, TXT_JAMES_2, zw / 2, 103, "ink", 1)
	L.text_center(z, TXT_JAMES_3, zw / 2, 115, "b0", 1)
	L.text_right(z, TXT_JAMES_SIGN, zw - 6, 128, "b1", 1)
	signature(z, 30, 141, 50)
	signature(z, 60, 70, 30)
	save_sheet("ui_poster_james_signed_zoom", "ui/ui_poster_james_signed_zoom.png", [z], 0.0, Vector2i.ZERO)

# ================================================================== MUDANÇA: o crachá do complexo
func badge(w: int, h: int, big := false) -> Image:
	var im: Image = L.blank(w, h)
	box(im, 0, 0, w, h, "white")
	var band := maxi(2, h / 5)
	L.R(im, 1, 1, w - 2, band, "b1")
	if big:
		peak(im, 4, 3, 12, 9, true)
		L.text(im, TXT_BRAND, 18, 4, "white", 1)
		var s := load_png(ROOT + "assets/sprites/ui/school_symbol_32.png")
		box(im, 6, band + 6, 22, 26, "g3")
		blend(im, scaled(load_png(ROOT + "assets/sprites/ui/school_symbol_9.png"), 2), 8, band + 10)
		L.text(im, TXT_SCHOOL, 32, band + 8, "ink", 1)
		for k in 3:
			L.R(im, 32, band + 20 + k * 4, w - 38, 1, "g2")
		# código de barras
		for x in range(6, w - 6):
			if hsh(x, 0, 51) < 0.55:
				L.R(im, x, h - 10, 1, 6, "ink")
		s = null
	else:
		L.R(im, 2, band + 2, maxi(2, w / 3), maxi(2, h / 3), "g2")
		for k in 2:
			L.R(im, 2 + w / 3 + 1, band + 2 + k * 2, w - w / 3 - 5, 1, "g2")
	return im

func make_move() -> void:
	# ícone 16: crachá azul pendurado no cordão
	var i16: Image = L.blank(16, 16)
	L.line(i16, 4, 0, 6, 4, "b1"); L.line(i16, 11, 0, 9, 4, "b1")
	L.R(i16, 6, 3, 4, 2, "ink"); L.R(i16, 7, 3, 2, 1, "st3")
	blend(i16, badge(11, 11), 2, 5)
	save_sheet("icon_move_elite", "ui/icon_move_elite.png", [i16], 0.0, Vector2i.ZERO)
	var i9: Image = L.blank(9, 9)
	L.P(i9, 3, 0, "b1"); L.P(i9, 5, 0, "b1")
	blend(i9, badge(7, 8), 1, 1)
	save_sheet("icon_move_elite_9", "ui/icon_move_elite_9.png", [i9], 0.0, Vector2i.ZERO)
	# cartão do bloco PRÓXIMA (20x20, como o ui_move_card): crachá em cima do fundo; normal / pronto / sem dinheiro
	for v in [["ui_move_card_elite", "b0", "b1"], ["ui_move_card_elite_ready", "b1", "b2"], ["ui_move_card_elite_dim", "d1", "d2"]]:
		var c: Image = L.blank(20, 20)
		box(c, 0, 0, 20, 20, v[1])
		L.R(c, 1, 1, 18, 1, v[2])
		var bd := badge(12, 13)
		if v[0].ends_with("_dim"):
			bd = swap(bd, {"white": "g2", "b1": "d2", "g2": "g1"})
		L.line(c, 7, 2, 8, 5, "y1" if not v[0].ends_with("_dim") else "g1"); L.line(c, 12, 2, 11, 5, "y1" if not v[0].ends_with("_dim") else "g1")
		blend(c, bd, 4, 5)
		save_sheet(v[0], "ui/%s.png" % v[0], [c], 0.0, Vector2i.ZERO)
	# crachá grande (janela da mudança / chegada), 80x56
	save_sheet("ui_badge_elite_zoom", "ui/ui_badge_elite_zoom.png", [badge(80, 56, true)], 0.0, Vector2i.ZERO)

# ================================================================== REGIÃO ELITE do mapa + ícones dos nós
func make_region() -> void:
	# ícone 16: o pico azul com a estrela de ouro e a base de mármore
	var im: Image = L.blank(16, 16)
	for r in 11:
		var hw := int(round(float(r + 1) * 7.0 / 11.0))
		L.R(im, 8 - hw - 1, 3 + r, hw * 2 + 2, 1, "ink")
	peak(im, 1, 3, 14, 11)
	L.R(im, 1, 14, 14, 2, "ink"); L.R(im, 2, 14, 12, 1, "g3")
	L.P(im, 8, 0, "y1"); L.R(im, 7, 1, 3, 1, "y1"); L.P(im, 8, 2, "y0")
	save_sheet("icon_region_elite", "ui/icon_region_elite.png", [im], 0.0, Vector2i.ZERO)
	var i9: Image = L.blank(9, 9)
	for r in 7:
		var hw := int(round(float(r + 1) * 4.0 / 7.0))
		L.R(i9, 4 - hw, 1 + r, hw * 2 + 1, 1, "ink")
	peak(i9, 1, 2, 7, 6)
	L.R(i9, 0, 8, 9, 1, "ink"); L.P(i9, 4, 0, "y1")
	save_sheet("icon_region_elite_9", "ui/icon_region_elite_9.png", [i9], 0.0, Vector2i.ZERO)
	# plaquinha 16x13 (9-slice 4,1,1,1): faixa de mármore com filete de ouro
	var lb: Image = L.blank(16, 13)
	L.R(lb, 0, 0, 16, 13, "ink"); L.R(lb, 1, 1, 14, 11, "d1"); L.R(lb, 1, 1, 14, 1, "d2")
	L.R(lb, 1, 1, 3, 11, "g3"); L.R(lb, 1, 1, 3, 1, "white"); L.R(lb, 3, 1, 1, 11, "y0")
	save_sheet("ui_map_region_label_elite", "ui/map/ui_map_region_label_elite.png", [lb], 0.0, Vector2i.ZERO)
	# ladrilho 32x32: mármore cinza com veios e junta fina
	var t: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			var c := "g2"
			var v := sin((x + y * 0.6) * 0.35 + sin(y * 0.4) * 1.5)
			if absf(v) < 0.08:
				c = "g1"
			elif hsh(x, y, 61) < 0.06:
				c = "g3"
			if x % 16 == 15 or y % 16 == 15:
				c = "g1"
			L.P(t, x, y, c)
	save_sheet("map_tile_elite_region", "ui/map/map_tile_elite_region.png", [t], 0.0, Vector2i.ZERO)
	# anel "mármore" dos nós comprados (troca de cor do anel azul; o brilho de ouro diferencia do giz)
	var ring_swap := {"b0": "g1", "b1": "g3", "b2": "white", "b3": "y1"}
	for k in ["s", "b"]:
		var e := spr("map_node_%s_owned_blue" % k)
		var src := load_png(ROOT + "assets/sprites/ui/map/map_node_%s_owned_blue.png" % k)
		var fw := int(e.frame_size[0]) if not e.is_empty() else src.get_width()
		var fh := int(e.frame_size[1]) if not e.is_empty() else src.get_height()
		var frames := []
		for i in maxi(src.get_width() / fw, 1):
			frames.append(swap(src.get_region(Rect2i(i * fw, 0, fw, fh)), ring_swap))
		var pv: Array = e.get("pivot", [0, 0])
		save_sheet("map_node_%s_owned_marble" % k, "ui/map/map_node_%s_owned_marble.png" % k, frames, float(e.get("fps", 0.0)), Vector2i(int(pv[0]), int(pv[1])))
	save_sheet("skill_elt_catraca", "ui/skill_elt_catraca.png", [icon_catraca()], 0.0, Vector2i.ZERO)
	save_sheet("skill_elt_laudo", "ui/skill_elt_laudo.png", [icon_laudo()], 0.0, Vector2i.ZERO)
	save_sheet("skill_elt_vestiario", "ui/skill_elt_vestiario.png", [icon_vestiario()], 0.0, Vector2i.ZERO)
	save_sheet("skill_elt_pico", "ui/skill_elt_pico.png", [icon_pico()], 0.0, Vector2i.ZERO)

## Catraca: coluna de aço com os 3 braços e a luz verde do crachá
func icon_catraca() -> Image:
	var im: Image = L.blank(16, 16)
	box(im, 2, 3, 6, 13, "st2"); L.R(im, 3, 4, 1, 11, "st3")
	L.R(im, 3, 5, 4, 2, "ink"); L.R(im, 4, 5, 2, 1, "gr3")
	L.ellipse(im, 9.5, 8.5, 2, 2, "ink"); L.P(im, 9, 8, "st3")
	L.R(im, 10, 8, 5, 2, "ink"); L.R(im, 10, 8, 5, 1, "st3")
	L.line(im, 9, 7, 12, 2, "ink"); L.line(im, 10, 7, 13, 2, "st3")
	L.line(im, 9, 10, 11, 14, "ink")
	return im

## Laudo completo: folha com a linha do pulso e o carimbo azul
func icon_laudo() -> Image:
	var im: Image = L.blank(16, 16)
	box(im, 3, 1, 11, 14, "white")
	L.R(im, 4, 13, 9, 1, "g3")
	var pts := [Vector2i(4, 7), Vector2i(6, 7), Vector2i(7, 4), Vector2i(8, 10), Vector2i(9, 6), Vector2i(10, 7), Vector2i(12, 7)]
	for i in pts.size() - 1:
		L.line(im, pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y, "r2")
	L.R(im, 5, 3, 6, 1, "g2")
	L.ellipse(im, 10.5, 11.5, 2.5, 2.5, "b2"); L.P(im, 10, 11, "white")
	return im

## Vestiário de mármore: armário com a porta de mármore e o puxador de ouro
func icon_vestiario() -> Image:
	var im: Image = L.blank(16, 16)
	box(im, 2, 1, 12, 15, "g3")
	L.R(im, 7, 2, 1, 13, "g1")
	for p in [Vector2i(3, 4), Vector2i(4, 5), Vector2i(5, 9), Vector2i(9, 3), Vector2i(10, 4), Vector2i(11, 10), Vector2i(12, 11)]:
		L.P(im, p.x, p.y, "g2")
	L.R(im, 3, 2, 4, 1, "white"); L.R(im, 8, 2, 5, 1, "white")
	L.R(im, 5, 7, 1, 3, "y1"); L.R(im, 9, 7, 1, 3, "y1")
	L.R(im, 3, 12, 3, 1, "ink"); L.R(im, 9, 12, 3, 1, "ink")
	return im

## Pico da forma: o pico com a bandeira vermelha fincada no topo
func icon_pico() -> Image:
	var im: Image = L.blank(16, 16)
	for r in 10:
		var hw := int(round(float(r + 1) * 7.0 / 10.0))
		L.R(im, 8 - hw - 1, 5 + r, hw * 2 + 2, 1, "ink")
	peak(im, 1, 5, 14, 10)
	L.R(im, 1, 15, 14, 1, "ink")
	L.R(im, 8, 0, 1, 6, "ink")
	L.R(im, 9, 0, 5, 3, "ink"); L.R(im, 9, 1, 4, 1, "r2"); L.R(im, 9, 0, 4, 1, "r3")
	return im

# ================================================================== MONTAGEM DA SALA (mockups + conferência)
const CUR_LOOK := ["skin_1", "copper", "purple"]
const M2_LOOK := ["skin_4", "black", "blue"]

func _region(path: String, fw: int, fh: int, q: int) -> Image:
	var img := load_png(path)
	var n := maxi(img.get_width() / fw, 1)
	return img.get_region(Rect2i(clampi(q, 0, n - 1) * fw, 0, fw, fh))

func recolor_map(look: Array) -> Dictionary:
	var pb: Dictionary = MAN.by_data_id.disciple_palette
	var m := {}
	var fields := ["skin", "hair_color", "shorts_color"]
	for i in 3:
		var keys: Dictionary = pb["keys"][fields[i]]
		var ramp := {}
		for o in pb.options[fields[i]]:
			if o.id == look[i]:
				ramp = o.ramp
		for slot in keys:
			if ramp.has(slot):
				m[(keys[slot] as String).substr(1).to_lower()] = Color.html(ramp[slot])
	return m

func layered(id: String, q: int, look: Array) -> Image:
	var key := "L%s#%d#%s" % [id, q, str(look)]
	if _cache.has(key):
		return _cache[key]
	var e := spr(id)
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var lay: Dictionary = e.layers
	var body := _region(res_abs(lay.body), fw, fh, q)
	var head := _region(res_abs(lay.head.short), fw, fh, q)
	var mask := _region(res_abs(lay.front_mask), fw, fh, q)
	var rc := recolor_map(look)
	var out := Image.create_empty(fw, fh, false, Image.FORMAT_RGBA8)
	for y in fh:
		for x in fw:
			var c := body.get_pixel(x, y)
			var hc := head.get_pixel(x, y)
			if hc.a > 0.0:
				c = hc
			if mask.get_pixel(x, y).a > 0.0:
				c = body.get_pixel(x, y)
			if c.a > 0.0:
				var hx := c.to_html(false).to_lower()
				if rc.has(hx):
					c = rc[hx]
			out.set_pixel(x, y, c)
	_cache[key] = out
	return out

func student_frames(i: int) -> Array:
	var sid: String = STUDENT_SHEETS[i]
	var out := []
	var flip: bool = STUDENTS[i][1] == "esquerda"
	for q in nframes(sid):
		var fr: Image = frame_of(sid, q).duplicate()
		if flip and str(spr(sid).get("facing", "direita")) != "esquerda":
			fr.flip_x()
		out.append([fr, pivot_of(sid)])
	return out

func lpt(k: String) -> Vector2i:
	var v: Array = LY[k]
	return Vector2i(int(v[0]), int(v[1]))

func items(state: Dictionary) -> Array:
	var it := []
	var art: String = state.get("art", "boxing")
	var nst: int = state.get("students", 4)
	var add := func(id: String, sheet: String, pos: Vector2i, kind: String, sort: float, qs := []):
		var fr := []
		var list: Array = qs if not qs.is_empty() else range(nframes(sheet))
		for q in list:
			fr.append([frame_of(sheet, q), pos - pivot_of(sheet)])
		it.append({"id": id, "frames": fr, "sort": sort, "kind": kind})
	# parede (mesmos pontos do centro)
	add.call("metronomo", "metronome_l1", P_METRO, "parede", -60.0, [0])
	add.call("mural", "wall_mural_gym", P_MURAL, "parede", -45.0, [3])
	add.call("foto_torta", "wall_photo_old_gym", lpt("center_photo_spot"), "parede", -45.0, [1])
	add.call("recorte_emoldurado", "wall_clipping_regional_framed", lpt("center_clipping_spot"), "parede", -45.0)
	add.call("convite_nacional", "wall_poster_league_national_center", lpt("center_league_poster_spot"), "parede", -45.0)
	add.call("recorte_vulto", "wall_clipping_black_cat_gym", P_CAT, "parede", -45.0)
	# (sem capuz no complexo: decisão do Diretor, fase8b2-revisao.md)
	for bid in ["tire", "bike", "gate"]:
		add.call("recorte_beco_" + bid, "wall_clipping_alley_%s_gym" % bid, ALLEY[bid], "parede", -44.0, [0])
	if state.get("james", true):
		add.call("cartaz_james", "wall_poster_james_signed_elite", JAMES_POS, "parede", -45.0)
	if art == "boxing":
		add.call("pera_parede", "speed_bag_l1_wall_elite", P_PERA_WALL, "parede", -40.0, [0])
	if state.get("gen", true):
		add.call("comissao", GEN_ID, GEN_POS, "aparelho", float(GEN_POS.y))
	# aparelhos
	add.call("corda_gancho", "rope_l1_idle_elite", P_ROPE, "aparelho", 206.0)
	if state.get("focus", "bag") != "bag":
		add.call("saco_de_lado", "bag_l1_side_elite", P_BAG_SIDE, "aparelho", 236.0)
	else:
		add.call("saco_centro", "bag_l1_idle_elite", P_BAG, "alvo", 253.0)
	add.call("esteira", "treadmill_l1_side_elite", P_TREAD, "aparelho", 324.0)
	if art == "bjj":
		add.call("boneco", "grappling_dummy_l1_rest_elite", P_ART_REST, "aparelho", 270.0)
	elif art == "muay_thai":
		add.call("saco_comprido", "kick_bag_l1_rest_elite", P_ART_REST, "aparelho", 306.0)
	# gente
	var lf := []
	for q in 4:
		lf.append([layered("fighter_idle_disc_layered", q, CUR_LOOK), P_FIGHTER - GPIV])
	it.append({"id": "lutador", "frames": lf, "sort": 272.0, "kind": "alvo", "shadow": P_FIGHTER})
	add.call("osmar", "coach_idle_gym", P_COACH, "gente", float(P_COACH.y))
	it[-1]["shadow"] = P_COACH
	add.call("caixote", "garage_crate_gym", P_CRATE, "aparelho", 250.0)
	add.call("john_sentado", "john_sit_rest", P_MENTOR, "gente", float(P_MENTOR.y))
	var m2 := []
	for q in 4:
		m2.append([layered("disciple_stand_bare", q, M2_LOOK), P_MENTOR2 - GPIV])
	it.append({"id": "mentor_2", "frames": m2, "sort": float(P_MENTOR2.y), "kind": "gente", "shadow": P_MENTOR2})
	for cid in CREW_P:
		add.call(cid, cid, CREW_P[cid], "gente", float(CREW_P[cid].y))
		it[-1]["shadow"] = CREW_P[cid]
	for i in mini(nst, 4):
		var fr := []
		var p: Vector2i = STUDENTS[i][0]
		for pair in student_frames(i):
			fr.append([pair[0], p - pair[1]])
		it.append({"id": "aluno_%d" % (i + 1), "frames": fr, "sort": float(p.y), "kind": "gente", "shadow": p})
	return it

func compose(state: Dictionary, q := 0) -> Image:
	var im: Image = BG.duplicate()
	var its := items(state)
	its.sort_custom(func(a, b): return a.sort < b.sort)
	var chain := frame_of("bag_chain_tile")
	var p: Vector2i = P_BAG_SIDE if state.get("focus", "bag") != "bag" else P_BAG
	for y in range(33, p.y, 6):
		blend(im, chain.get_region(Rect2i(0, 0, 4, mini(6, p.y - y))), p.x - 2, y)
	var fs := frame_of("floor_shadow")
	for it in its:
		if it.has("shadow"):
			blend(im, fs, it.shadow.x - 16, it.shadow.y - 1 - 4)
	for it in its:
		var fr: Array = it.frames[clampi(q, 0, it.frames.size() - 1)]
		blend(im, fr[0], fr[1].x, fr[1].y)
	return im

func hud_strip(im: Image) -> void:
	## HUD aproximado (o de verdade é do UI/UX)
	L.R(im, 0, 0, 640, 18, "d1")
	L.text(im, "TREINO 4,1B  +12,6M/S   $ 2,4M", 6, 5, "gr3", 1)
	L.text_right(im, "COMPLEXO PICO AZUL: TREINO X8", 634, 5, "b3", 1)
	L.R(im, 0, STRIP_Y, 640, 30, "d1")
	L.R(im, 0, STRIP_Y, 640, 1, "d2")
	for i in 4:
		L.button(im, 92 + i * 92, STRIP_Y + 6, 86, 18, "r1" if i == 0 else "d2", ["SACO", "ESTEIRA", "CORDA", "PERA"][i])
	L.button(im, 510, STRIP_Y + 4, 100, 22, "r2", "PASSAR O POSTO")

func mock_sala() -> void:
	var states := [
		{"name": "cheia_boxe", "art": "boxing", "students": 4, "focus": "bag"},
		{"name": "chegada_muaythai", "art": "muay_thai", "students": 1, "focus": "bag", "gen": false, "james": false},
		{"name": "cheia_jiujitsu", "art": "bjj", "students": 4, "focus": "rope"},
	]
	for st in states:
		var a := compose(st)
		hud_strip(a)
		if st.name == "cheia_boxe":
			a.save_png(MOCK + "fase8b2_complexo.png")
			scaled(a, 2).save_png(MOCK + "fase8b2_complexo_x2.png")
		else:
			scaled(a, 2).save_png(MOCK + "fase8b2_complexo_%s_x2.png" % st.name)
	BG.save_png(MOCK + "fase8b2_fundo_complexo.png")
	# conferência: ocupação dos novos (gerador e cartaz) e zona do alvo
	var c := compose(states[0])
	for it in items(states[0]):
		if it.id in ["comissao", "cartaz_james"]:
			rect_outline(c, occ_rect(it), "f2")
	rect_outline(c, ALVO, "r2")
	for y in range(18, STRIP_Y):
		if y % 3 == 0:
			L.P(c, PANEL_X, y, "white")
	var board: Image = L.blank(1280, 764)
	L.R(board, 0, 0, 1280, 764, "d1")
	board.blit_rect(scaled(c, 2), Rect2i(0, 0, 1280, 720), Vector2i(0, 44))
	label(board, "FASE 8B2 - CONFERÊNCIA DO COMPLEXO (X2): ROSA = NOVO (COMISSÃO TÉCNICA EM %d,%d; CARTAZ DO JAMES EM %d,%d); VERMELHO = ZONA DO ALVO" % [GEN_POS.x, GEN_POS.y, JAMES_POS.x, JAMES_POS.y], 6, 6, "y1")
	label(board, "PONTILHADO = BORDA DO PAINEL FIXADO (X 506). TODOS OS OUTROS PONTOS SÃO OS DO CENTRO.", 6, 22, "g3")
	board.save_png(MOCK + "fase8b2_complexo_conferencia_x2.png")

func occ_rect(it: Dictionary) -> Rect2i:
	var r := Rect2i()
	var first := true
	for pair in it.frames:
		var img: Image = pair[0]
		var u := img.get_used_rect()
		if not u.has_area():
			continue
		var rr := Rect2i(u.position + pair[1], u.size)
		r = rr if first else r.merge(rr)
		first = false
	return r

func rect_outline(img: Image, r: Rect2i, c: String) -> void:
	for x in range(r.position.x, r.end.x):
		L.P(img, x, r.position.y, c); L.P(img, x, r.end.y - 1, c)
	for y in range(r.position.y, r.end.y):
		L.P(img, r.position.x, y, c); L.P(img, r.end.x - 1, y, c)

func mask_of(it: Dictionary) -> Dictionary:
	var m := {}
	for pair in it.frames:
		var img: Image = pair[0]
		var tl: Vector2i = pair[1]
		var u := img.get_used_rect()
		for y in range(u.position.y, u.end.y):
			for x in range(u.position.x, u.end.x):
				if img.get_pixel(x, y).a > 0.0:
					m[Vector2i(x + tl.x, y + tl.y)] = true
	return m

func check_sala() -> void:
	var problems := 0
	var novo := ["comissao", "cartaz_james"]
	for st in [{"art": "boxing", "students": 4, "focus": "bag"}, {"art": "bjj", "students": 4, "focus": "rope"},
			{"art": "muay_thai", "students": 4, "focus": "bag"}]:
		var its := items(st)
		var masks := {}
		for it in its:
			masks[it.id] = mask_of(it)
		for a in novo:
			var ia: Array = its.filter(func(x): return x.id == a)
			if ia.is_empty():
				continue
			for it in its:
				var b: String = it.id
				if b == a:
					continue
				# gente e aparelho de chão na frente do gerador é profundidade normal (ele fica no pé da parede); só parede conta
				if a == "comissao" and it.kind != "parede":
					continue
				var n := 0
				var ma: Dictionary = masks[a]
				for k in masks[b]:
					if ma.has(k):
						n += 1
				if n > 0:
					problems += 1
					CHECKS.append("SOBREPÕE (%s): %s x %s = %d px" % [st.art, a, b, n])
			var r := occ_rect(ia[0])
			if r.intersects(ALVO):
				problems += 1
				CHECKS.append("NA ZONA DO ALVO: %s %s" % [a, str(r)])
			if r.end.x > PANEL_X:
				CHECKS.append("AVISO: %s passa da borda do painel fixado (%s)" % [a, str(r)])
		# quanto do gerador fica à vista com a sala cheia (gente na frente)
		var gm: Dictionary = masks.get("comissao", {})
		var hidden := 0
		for it in its:
			if it.kind in ["gente", "alvo"] or it.id == "esteira":
				for k in masks[it.id]:
					if gm.has(k):
						hidden += 1
		CHECKS.append("comissão (%s): %d de %d px cobertos por gente (sala cheia)" % [st.art, hidden, gm.size()])
	# parede lisa atrás das peças de parede (as do centro e as novas)
	var spots := [[JAMES_POS, JAMES_SIZE], [lpt("center_photo_spot"), Vector2i(18, 21)], [lpt("center_clipping_spot"), Vector2i(36, 36)],
		[lpt("center_league_poster_spot"), Vector2i(38, 54)], [P_CAT, Vector2i(23, 28)], [ALLEY.tire, Vector2i(15, 18)], [ALLEY.bike, Vector2i(15, 18)], [ALLEY.gate, Vector2i(15, 18)]]
	for p in spots:
		var other := 0
		for y in range(p[0].y, p[0].y + p[1].y):
			for x in range(p[0].x, p[0].x + p[1].x):
				if not (color_name(BG.get_pixel(x, y)) in ["cream", "white", "g3", "g2", "g1", "y0", "y1"]):  # o filete de ouro (y 148..149) conta como parede
					other += 1
		CHECKS.append("parede atrás de %s %s: %d px que não são parede lisa" % [str(p[0]), str(p[1]), other])
		if other > 0:
			problems += 1
	# chão livre no envelope
	var bad := 0
	for y in range(P_ENVELOPE.y - 10, P_ENVELOPE.y + 1):
		for x in range(P_ENVELOPE.x - 8, P_ENVELOPE.x + 8):
			if not on_floor(x, y):
				bad += 1
	CHECKS.append("envelope (%s): %d px fora do chão" % [str(P_ENVELOPE), bad])
	CHECKS.append("CONFERÊNCIA DO COMPLEXO: %d problema(s)" % problems)

# ================================================================== prancha das peças
func mock_pecas() -> void:
	var W := 1500
	var H := 900
	var board: Image = L.blank(W, H)
	L.R(board, 0, 0, W, H, "d1")
	label(board, "FASE 8B2 - COMPLEXO PICO AZUL: PEÇAS (PLACEHOLDER GERADO POR CÓDIGO). APARELHOS: CENTRO À ESQUERDA, COMPLEXO À DIREITA (2X)", 6, 6, "y1")
	var x := 6
	var y := 26
	var rowh := 0
	for base in APP_SHEETS:
		for lv in [1, 0]:
			var q: String = APP_SHEETS[base][0] if base != "speed_bag" else "wall"
			if base in ["grappling_dummy", "kick_bag"]:
				q = "idle"
			var cid := "%s_l%d_%s_elite" % [base, lv, q]
			var ccid := "%s_l%d_%s_center" % [base, lv, q]
			if not F.has(cid):
				continue
			for id in [ccid, cid]:
				if spr(id).is_empty() and not F.has(id):
					continue
				var fr := frame_of(id)
				if fr.get_width() > 150:
					fr = fr.get_region(Rect2i(0, 0, 150, fr.get_height()))
				if x + fr.get_width() * 2 > W - 6:
					x = 6
					y += rowh + 8
					rowh = 0
				blend(board, scaled(fr, 2), x, y)
				x += fr.get_width() * 2 + 4
				rowh = maxi(rowh, fr.get_height() * 2)
			x += 14
	y += rowh + 14
	label(board, "COMISSÃO TÉCNICA (GERADOR, 4 QUADROS, 3X) | ÍCONE | CARTAZ DO JAMES ASSINADO (3X) + ZOOM | CRACHÁ DA MUDANÇA | REGIÃO ELITE (4X)", 6, y, "y1")
	y += 16
	x = 6
	for q in 4:
		blend(board, scaled(F[GEN_ID][q], 3), x, y)
		x += GEN_SIZE.x * 3 + 4
	blend(board, scaled(F["icon_" + GEN_ID][0], 4), x, y)
	x += 70
	blend(board, scaled(F["wall_poster_james_signed_elite"][0], 3), x, y)
	x += JAMES_SIZE.x * 3 + 8
	blend(board, F["ui_poster_james_signed_zoom"][0], x, y)
	x += 120
	var yy := y
	for id in ["icon_move_elite", "icon_move_elite_9", "ui_move_card_elite", "ui_move_card_elite_ready", "ui_move_card_elite_dim"]:
		blend(board, scaled(F[id][0], 4), x, yy)
		yy += F[id][0].get_height() * 4 + 4
	blend(board, scaled(F["ui_badge_elite_zoom"][0], 2), x + 90, y)
	var y2 := y + GEN_SIZE.y * 3 + 10
	x = 6
	for id in ["icon_region_elite", "icon_region_elite_9", "ui_map_region_label_elite", "map_tile_elite_region", "map_node_s_owned_marble",
			"map_node_b_owned_marble", "skill_elt_catraca", "skill_elt_laudo", "skill_elt_vestiario", "skill_elt_pico", "map_node_s_owned_steel"]:
		var fr := frame_of(id)
		blend(board, scaled(fr, 4), x, y2)
		x += fr.get_width() * 4 + 10
	label(board, "ÚLTIMO = ANEL AÇO DO CENTRO PARA COMPARAR. NÓS: CATRACA, LAUDO COMPLETO, VESTIÁRIO DE MÁRMORE, PICO DA FORMA.", 6, y2 + 140, "g3")
	board.save_png(MOCK + "fase8b2_pecas.png")
