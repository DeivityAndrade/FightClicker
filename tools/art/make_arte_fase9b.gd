extends SceneTree
## Fase 9b (Diretor de Arte): Liga Mundial, a arte que NÃO é personagem. PLACEHOLDER gerado por código, tudo original.
## Design: docs/fases/fase9b-design.md §2, §4.2, §5, §6 e §13; conceito: docs/fases/fase9b-conceito-v2.md (Bento) e fase9b-conceito.md §2.
##
## Rodar headless de uma pasta temporária com project.godot vazio (não reimporta nada no projeto):
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_arte_fase9b.gd -- <repo>
##   (acrescente --no-assets depois do <repo> para gravar só a prancha)
## Registro no manifest: passo separado (lê tools/art/fase9b_arte_sprites.json, que este script grava).
##
## Grava (um arquivo por peça, 1x, paleta de 45, fonte 5x7 do jogo):
##   fight/arena_mundial_bg|crowd_back|crowd_front|ropes_side.png      ESTÁDIO DAS MIL BANDEIRAS (aberto, noite, telão MUNDOVISÃO)
##   fight/arena_mundial_dark_bg|dark_crowd_back|dark_crowd_front|dark_ropes_side.png   "a luz do estádio cai" (entrada do Bento)
##   fight/fight_bento_stool.png                                        banquinho de canto do Bento, solto (2 quadros: parado, quique)
##   ui/adv_padlock|adv_spin|adv_tide|adv_legend_read (16 e _9)         passivas dos mundiais (escudinho vermelho = dele)
##   ui/belt_world_big.png, fight/belt_world_raised.png, ui/icon_belt_world(_9).png   cinturão mundial
##   docs/arte/mockups/fase9b_arena.png (prancha ampliada 2x) e fase9b_arena_vazia.png (1x)
## As peças do telão (montagem, placa, plaquinhas, granulado) JÁ existem em assets/sprites/world/ (amostra aprovada,
## tools/art/make_amostra_fase9b_entrada.gd): 178x56 = o vidro deste telão. Este script só confere e usa na prancha.
##
## Contrato da arena = o das outras (manifest fight_layout): 640x360, y 0..45 ink liso (HUD), pés em y 318, pivôs 296/346,
## chão livre x 200..440, público da frente só nos cantos (0 px em x 138..502). MESMA geometria de ringue da regional/nacional.
## Telão: vidro no MESMO lugar do nacional (231,57 178x56) e vagas de retrato iguais; a moldura cresce para os lados (asas).

const TXT_ARENA := "ESTÁDIO DAS MIL BANDEIRAS"   # [TXT:arena_mundial_name] aprovado
const TXT_TV := "MUNDOVISÃO"                     # conceito §2
const TXT_LEAGUE := "LIGA MUNDIAL"               # [TXT:league_world_name]
const CHAMP_ID := "opp_mun_champ"

var R := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var F := {}
var META := {}
var CHECKS := []

# ---------------------------------------------------------------- geometria do ringue (igual à regional/nacional)
const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const ROPE_C := [["br2", "y1"], ["g3", "white"], ["br2", "y1"]]
const SKIRT_BOT := 357
const CROWD_Y := 180
const ROPES_Y := 196
const SPOT_C := Vector2(320, 300)
# telão: vidro e vagas iguais aos do nacional; moldura maior (asas dos lados)
const SCREEN := Rect2i(188, 49, 264, 82)
const SCREEN_IN := Rect2i(231, 57, 178, 56)
const WING_L := Rect2i(193, 57, 34, 56)
const WING_R := Rect2i(413, 57, 34, 56)
const TICKER := Rect2i(193, 117, 254, 10)
const SLOT_P := Vector2i(248, 66)
const SLOT_O := Vector2i(360, 66)
# banquinho: ponto sugerido no canto do desafiante (você = poste azul, fundo à esquerda), pés na lona
const STOOL_SPOT := Vector2i(150, 334)
const TOWERS := [26, 140, 500, 614]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = R + "assets/sprites/"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	make_arena()
	make_passive_icons()
	make_belt()
	make_stool()
	check_world_pieces()
	check_palette()
	if not NO_ASSETS:
		var f := FileAccess.open(R + "tools/art/fase9b_arte_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	mock_board()
	for c in CHECKS:
		print(c)
	print("9b arte: ", META.size(), " sprites", " (não gravados)" if NO_ASSETS else "", "; prancha em ", MOCK)
	quit()

# ================================================================== util (os mesmos da 8b1)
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
	return load_png(R + p).get_region(Rect2i(i * w, 0, w, h))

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

func shade_all(src: Image, n: int) -> Image:
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a > 0.0:
				var s: Color = L.shade(Color(c.r, c.g, c.b, 1.0), n)
				im.set_pixel(x, y, Color(s.r, s.g, s.b, c.a))
	return im

func grad(im: Image, x0: int, y0: int, w: int, h: int, cols: Array) -> void:
	var n := cols.size() - 1
	for y in range(y0, y0 + h):
		var t := float(y - y0) / float(maxi(h - 1, 1)) * n
		var i := int(floor(t))
		var f := t - i
		if i >= n:
			i = n - 1
			f = 1.0
		f = clampf((f - 0.5) * 2.5 + 0.5, 0.0, 1.0)
		for x in range(x0, x0 + w):
			L.P(im, x, y, cols[i] if f < bayer(x, y) else cols[i + 1])

# ================================================================== BANDEIRAS INVENTADAS
## 12 bandeiras de países que não existem. Regra: nenhuma é tricolor lisa nem cruz simples (essas existem); cada uma tem um
## desenho que não é de país nenhum: âncora, onda, roda, meia-lua de lado, xadrez de canto, triângulo com ponto fora do centro.
## Desenhadas em 8x5 (bandeirinha do anel de cima e da torcida) e 22x13 (as grandes do parapeito e do telão).
func flag(img: Image, x: int, y: int, kind: int, big := false) -> void:
	var w := 22 if big else 8
	var h := 13 if big else 5
	var a := []
	match kind % 12:
		0: a = ["p1", "y1", "y1"]       # roxo com sol de canto amarelo (baixo-esquerda)
		1: a = ["br2", "cream", "b1"]   # terra com faixa diagonal creme e ponto azul
		2: a = ["gr1", "white", "gr1"]  # verde com onda branca no meio
		3: a = ["r1", "y0", "d1"]       # vermelho com roda de ouro e borda escura em cima
		4: a = ["b2", "white", "r2"]    # azul-claro com xadrez de canto e risco vermelho
		5: a = ["y0", "p1", "p1"]       # ouro com triângulo roxo da direita
		6: a = ["st1", "r2", "white"]   # aço com meia-lua vermelha deitada
		7: a = ["cream", "gr1", "br1"]  # creme com 2 faixas finas verdes e âncora
		8: a = ["p2", "b0", "white"]    # lilás com barra azul-marinho e estrela de 4 pontas
		9: a = ["gr2", "y1", "r1"]      # verde-claro com zigue-zague amarelo
		10: a = ["b0", "b2", "y1"]      # azul-marinho com degraus azuis e ponto de ouro
		11: a = ["r2", "d1", "cream"]   # vermelho-claro com canto escuro em L e ponto creme
	var k: int = kind % 12
	for yy in h:
		for xx in w:
			var u := float(xx) / float(w - 1)
			var v := float(yy) / float(h - 1)
			var c: String = a[0]
			match k:
				0:
					if Vector2(u - 0.12, (v - 0.88) * 0.6).length() < 0.28:
						c = a[1]
				1:
					var d := u - v * 0.7
					if d > 0.25 and d < 0.5:
						c = a[1]
					if Vector2(u - 0.82, (v - 0.75) * 0.6).length() < 0.12:
						c = a[2]
				2:
					var wy := 0.5 + sin(u * TAU * 1.5) * 0.18
					if absf(v - wy) < (0.16 if big else 0.22):
						c = a[1]
				3:
					if v < 0.2:
						c = a[2]
					elif absf(Vector2(u - 0.5, (v - 0.6) * 0.6).length() - 0.17) < (0.05 if big else 0.12):
						c = a[1]
				4:
					if u < 0.36 and v < 0.6 and (int(u * 6) + int(v * 5)) % 2 == 0:
						c = a[1]
					elif absf(v - 0.8) < 0.1 and u > 0.36:
						c = a[2]
				5:
					if u > 1.0 - (0.5 - absf(v - 0.5)) * 1.1:
						c = a[1]
				6:
					var dd := Vector2(u - 0.5, (v - 0.85) * 0.5).length()
					if dd < 0.26 and v < 0.85:
						c = a[1]
					if dd < 0.16 and v < 0.85:
						c = a[2] if big else a[1]
				7:
					if absf(v - 0.15) < 0.08 or absf(v - 0.85) < 0.08:
						c = a[1]
				8:
					if u < 0.22:
						c = a[1]
				9:
					var zz := absf(fposmod(u * 4.0, 1.0) - 0.5)
					if absf(v - (0.3 + zz * 0.8)) < (0.12 if big else 0.2):
						c = a[1]
				10:
					if v > 1.0 - floor(u * 3.0 + 1.0) * 0.25:
						c = a[1]
				11:
					if u < 0.2 or v > 0.78:
						c = a[1]
			L.P(img, x + xx, y + yy, c)
	# detalhes que só cabem na grande
	if big:
		match k:
			7:
				pmap(img, x + 9, y + 3, ["..k..", ".kkk.", "..k..", "k.k.k", ".kkk."], {"k": "br1"})
			8:
				pmap(img, x + 11, y + 4, ["..w..", "..w..", "wwwww", "..w..", "..w.."], {"w": "white"})
			10:
				L.R(img, x + 17, y + 2, 2, 2, "y1")
			11:
				L.R(img, x + 12, y + 4, 3, 3, "cream")
	else:
		match k:
			8:
				L.P(img, x + 5, y + 2, "white")
			10:
				L.P(img, x + 6, y + 1, "y1")
			11:
				L.P(img, x + 5, y + 2, "cream")

## Bandeira pendurada (parapeito): contorno ink e a ponta de baixo em 2 bicos.
func hung_flag(img: Image, x: int, y: int, kind: int) -> void:
	L.R(img, x - 1, y, 24, 15, "ink")
	flag(img, x, y, kind, true)
	L.P(img, x + 7, y + 13, "ink"); L.P(img, x + 14, y + 13, "ink")

func pole_flag(img: Image, x: int, y_base: int, kind: int, h := 10, wave := 0) -> void:
	## mastro (1 px aço) e bandeirinha 8x5 no topo, com 1 px de ondulação
	L.R(img, x, y_base - h, 1, h, "st2")
	L.P(img, x, y_base - h - 1, "y1")
	var tmp: Image = L.blank(8, 5)
	flag(tmp, 0, 0, kind)
	for xx in 8:
		var dy := 1 if ((xx + wave) / 3) % 2 == 1 else 0
		for yy in 5:
			img.set_pixel(x + 1 + xx, y_base - h + yy + dy, tmp.get_pixel(xx, yy))

# ================================================================== ARENA MUNDIAL: ESTÁDIO DAS MIL BANDEIRAS
## Degrau acima da arena nacional (ginásio coberto): agora é um ESTÁDIO ABERTO, à noite. Céu com estrelas por cima do anel,
## 4 torres de refletor, a borda do estádio coroada por uma fileira de mastros com bandeiras inventadas, anel de cima lotado
## (gente pequena, bandeirinhas), fileira de camarotes, faixa de LED, telão MUNDOVISÃO maior (asas com o globo e o placar
## de bandeiras), anel de baixo com bandeiras grandes no parapeito, placas de LED na beira do gramado e o ringue montado em
## cima do GRAMADO (listras de corte) num tablado preto com borda de ouro. Câmera aérea em cabo (spidercam) no lugar da grua.
## Mesmo ringue da nacional (pés e cordas no mesmo lugar); pele preta e ouro, lona branca, emblema do globo.
var ARENA: Image
var RING_MASK: Image
var ROPES_FRONT: Image

func make_arena() -> void:
	var img: Image = L.blank(640, 360)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9201
	L.R(img, 0, 0, 640, 360, "ink")
	sky(img, rng)
	towers(img)
	upper_stands(img, rng)
	rim(img, rng)
	boxes(img, rng)
	lower_stands(img, rng)
	pitch(img, rng)
	desk_and_corner(img)
	arena_light(img, Rect2i(0, 46, 640, 314), Vector2i.ZERO)
	var ring := ring_layer()
	img.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	led_band(img, 146)
	tower_lamps(img)
	spidercam(img)
	telao(img)
	L.R(img, 0, 0, 640, 46, "ink")
	ARENA = img
	RING_MASK = L.blank(640, 360)
	RING_MASK.blend_rect(ring, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	var fg: Image = L.blank(640, 360)
	desk_and_corner(fg)
	spidercam(fg)
	RING_MASK.blend_rect(fg, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	check_contract(img, "arena_mundial_bg")
	save_sheet("arena_mundial_bg", "fight/arena_mundial_bg.png", [img], 0.0, Vector2i.ZERO)
	var cb := crowd_back()
	var cf := crowd_front()
	save_sheet("arena_mundial_crowd_back", "fight/arena_mundial_crowd_back.png", cb, 4.0, Vector2i.ZERO)
	save_sheet("arena_mundial_crowd_front", "fight/arena_mundial_crowd_front.png", cf, 4.0, Vector2i.ZERO)
	var ropes: Image = ROPES_FRONT.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	save_sheet("arena_mundial_ropes_side", "fight/arena_mundial_ropes_side.png", [ropes], 0.0, Vector2i.ZERO)
	check_ropes_clear(ropes)
	check_front_clear(cf)
	# a luz do estádio cai (entrada do Bento): as mesmas camadas 2 passos abaixo na rampa, telão aceso, celulares
	var dark := dark_bg(img)
	check_contract(dark, "arena_mundial_dark_bg")
	save_sheet("arena_mundial_dark_bg", "fight/arena_mundial_dark_bg.png", [dark], 0.0, Vector2i.ZERO)
	var dcb := []
	for i in cb.size():
		dcb.append(phones(shade_all(cb[i], -2), 9300 + i, 60))
	save_sheet("arena_mundial_dark_crowd_back", "fight/arena_mundial_dark_crowd_back.png", dcb, 4.0, Vector2i.ZERO)
	var dcf := []
	for im in cf:
		dcf.append(shade_all(im, -2))
	save_sheet("arena_mundial_dark_crowd_front", "fight/arena_mundial_dark_crowd_front.png", dcf, 4.0, Vector2i.ZERO)
	save_sheet("arena_mundial_dark_ropes_side", "fight/arena_mundial_dark_ropes_side.png", [shade_all(ropes, -2)], 0.0, Vector2i.ZERO)

func check_contract(img: Image, id: String) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("%s: faixa do HUD (y 0..45) px fora do ink = %d" % [id, bad])

func check_ropes_clear(ropes: Image) -> void:
	var bad := 0
	for y in ropes.get_height():
		for x in range(200, 441):
			if ropes.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("arena_mundial_ropes_side: px dentro de x 200..440 = %d" % bad)

func check_front_clear(frames: Array) -> void:
	var bad := 0
	for im in frames:
		for y in im.get_height():
			for x in range(138, 503):
				if (im as Image).get_pixel(x, y).a > 0.0:
					bad += 1
	CHECKS.append("arena_mundial_crowd_front: px dentro de x 138..502 = %d" % bad)

func arena_light(img: Image, area: Rect2i, off: Vector2i) -> void:
	L.light(img, area, SPOT_C - Vector2(off), 380.0, 1.35, 2.0, -2, 1, 1.3)

func rim_y(x: int) -> int:
	## borda de cima do estádio (a elipse do anel vista de dentro: mais alta no meio, desce nos lados)
	var t := (x - 320.0) / 320.0
	return 72 + int(round(t * t * 16.0))

func sky(img: Image, rng: RandomNumberGenerator) -> void:
	grad(img, 0, 46, 640, 44, ["ink", "d1", "b0"])
	for i in 70:
		var x := rng.randi_range(0, 639)
		var y := rng.randi_range(47, 80)
		if y < rim_y(x) - 14:
			L.P(img, x, y, "white" if rng.randf() < 0.25 else ("b3" if rng.randf() < 0.5 else "g2"))
	# brilho do estádio no céu baixo (luz subindo dos refletores)
	for y in range(64, 92):
		for x in 640:
			if y < rim_y(x) and bayer(x, y) < float(y - 64) / 60.0:
				img.set_pixel(x, y, L.shade(img.get_pixel(x, y), 1))

func towers(img: Image) -> void:
	## mastros de treliça das torres de refletor (atrás do anel; as cabeças de lâmpada vêm depois da luz)
	for tx in TOWERS:
		var x: int = tx
		L.R(img, x - 3, 56, 7, rim_y(x) - 56 + 2, "ink")
		L.R(img, x - 2, 56, 5, rim_y(x) - 56 + 2, "d2")
		for y in range(58, rim_y(x), 4):
			L.line(img, x - 2, y, x + 2, y + 3, "st0")
			L.line(img, x + 2, y, x - 2, y + 3, "st0")
		L.R(img, x - 2, 56, 1, rim_y(x) - 56, "st0")

func tower_lamps(img: Image) -> void:
	## cabeça de refletor 22x10 (grade de lâmpadas acesas) e um halo em dither
	for tx in TOWERS:
		var x: int = tx
		var y := 47
		for yy in range(46, 80):
			for xx in range(x - 26, x + 27):
				if xx < 0 or xx >= 640:
					continue
				var d := Vector2((xx - x) / 1.6, (yy - y - 5) * 1.0).length()
				if d < 18.0 and bayer(xx, yy) < (1.0 - d / 18.0) * 0.55:
					img.set_pixel(xx, yy, L.shade(img.get_pixel(xx, yy), 1))
		L.R(img, x - 11, y, 22, 10, "ink")
		for r in 2:
			for c in 5:
				L.R(img, x - 10 + c * 4, y + 1 + r * 4, 3, 3, "y2")
				L.P(img, x - 10 + c * 4, y + 1 + r * 4, "white")
		L.R(img, x - 11, y + 9, 22, 1, "st0")

func tiny_fan(img: Image, x: int, y: int, rng: RandomNumberGenerator) -> void:
	var shirts := ["b1", "r1", "y0", "gr1", "white", "p1", "b2", "r2", "br2", "p2", "gr2", "cream"]
	var sk: String = ["sk0", "sk1", "sk2"][rng.randi_range(0, 2)]
	var sc: String = shirts[rng.randi_range(0, shirts.size() - 1)]
	L.R(img, x - 1, y + 2, 4, 2, sc)
	L.R(img, x, y, 2, 2, sk)
	if rng.randf() < 0.5:
		L.R(img, x, y, 2, 1, ["ink", "d1", "br0", "y0"][rng.randi_range(0, 3)])

func upper_stands(img: Image, rng: RandomNumberGenerator) -> void:
	## anel de cima: do rim até y 117, degraus com gente pequena; bandeirinhas acima das cabeças; escadas nos corredores
	var y := 66
	while y < 116:
		for x in 640:
			if y + 6 > rim_y(x) + 2:
				L.R(img, x, maxi(y, rim_y(x) + 2), 1, y + 6 - maxi(y, rim_y(x) + 2), "d2")
				if y + 4 > rim_y(x) + 2:
					L.P(img, x, y + 4, "g0")
				if y + 5 > rim_y(x) + 2:
					L.P(img, x, y + 5, "d1")
		var x := rng.randi_range(1, 4)
		while x < 638:
			if y >= rim_y(x) + 2 and rng.randf() < 0.88:
				tiny_fan(img, x, y, rng)
			x += rng.randi_range(4, 6)
		y += 6
	for ax in [96, 232, 400, 540]:
		var a: int = ax
		var top := rim_y(a) + 2
		L.R(img, a, top, 8, 117 - top, "g0")
		for sy in range(top, 117, 3):
			L.R(img, a, sy, 8, 1, "g1")
		L.R(img, a - 1, top, 1, 117 - top, "ink"); L.R(img, a + 8, top, 1, 117 - top, "ink")
	# bandeirinhas da torcida (mastro curto) espalhadas no anel
	for i in 34:
		var fx := rng.randi_range(4, 628)
		var fy := rng.randi_range(rim_y(fx) + 12, 114)
		pole_flag(img, fx, fy, rng.randi_range(0, 11), 6, rng.randi_range(0, 2))

func rim(img: Image, rng: RandomNumberGenerator) -> void:
	## a borda do estádio: parapeito de concreto e a fileira de mastros com bandeiras (as "mil bandeiras")
	for x in 640:
		var y := rim_y(x)
		L.P(img, x, y, "ink")
		L.P(img, x, y + 1, "g1")
		L.P(img, x, y + 2, "st0")
	var k := 0
	var x := 3
	while x < 630:
		pole_flag(img, x, rim_y(x + 4), k, 10, k)
		k += 5
		x += 13

func boxes(img: Image, rng: RandomNumberGenerator) -> void:
	## camarotes (y 118..140): faixa de vidro aceso com gente em silhueta, pilarzinhos pretos
	L.R(img, 0, 117, 640, 1, "ink")
	L.R(img, 0, 118, 640, 2, "g1"); L.R(img, 0, 118, 640, 1, "g2")
	L.R(img, 0, 120, 640, 16, "b1")
	for y in range(120, 136):
		for x in 640:
			if bayer(x, y) < float(y - 120) / 22.0:
				L.P(img, x, y, "b0")
	for x in range(0, 640, 32):
		L.R(img, x, 120, 2, 16, "ink")
	for i in 70:
		var px := rng.randi_range(2, 636)
		if px % 32 < 3:
			continue
		var py := 127
		L.R(img, px, py + 2, 4, 7, "ink"); L.R(img, px + 1, py, 2, 2, "ink")
	for x in range(0, 640, 32):
		for k in 5:
			L.P(img, x + 4 + k, 122 + k / 2, "b3")
	L.R(img, 0, 136, 640, 1, "ink"); L.R(img, 0, 137, 640, 9, "d1"); L.R(img, 0, 137, 640, 1, "st0")

func led_band(img: Image, y: int) -> void:
	## placa de LED que contorna o estádio (y..y+12): MUNDOVISÃO, LIGA MUNDIAL e uma faixa de bandeirinhas
	L.R(img, 0, y, 640, 13, "ink")
	var panels := [[0, 152, "d1", TXT_LEAGUE, "y1"], [152, 336, "b1", TXT_ARENA, "white"], [488, 152, "d1", TXT_LEAGUE, "y1"]]
	for p in panels:
		var px: int = p[0]
		var pw: int = p[1]
		L.R(img, px + 1, y + 1, pw - 2, 11, p[2])
		if pw > 200:
			for i in 7:
				flag(img, px + 5 + i * 13, y + 4, i + 3)
				flag(img, px + pw - 13 - i * 13, y + 4, i + 7)
		L.R(img, px + 1, y + 1, pw - 2, 1, L.shade(L.col(p[2]), 1))
		L.text_center(img, p[3], px + pw / 2, y + 3, p[4], 1)
	L.R(img, 0, y + 12, 640, 1, "st0")

func seated(img: Image, x: int, y: int, rng: RandomNumberGenerator) -> void:
	var shirts := ["b1", "r1", "y0", "gr1", "white", "p1", "b2", "r2", "cream", "br2", "p2", "gr2", "st3"]
	var sc: String = shirts[rng.randi_range(0, shirts.size() - 1)]
	var sk: String = ["sk0", "sk1", "sk2"][rng.randi_range(0, 2)]
	var top := y - 10
	L.R(img, x - 3, top + 5, 7, 7, sc)
	L.P(img, x - 3, top + 5, L.shade(L.col(sc), -1)); L.P(img, x + 3, top + 5, L.shade(L.col(sc), -1))
	L.R(img, x - 1, top, 3, 5, sk)
	L.P(img, x - 2, top + 1, sk); L.P(img, x + 2, top + 1, sk); L.P(img, x - 2, top + 2, sk); L.P(img, x + 2, top + 2, sk)
	var hair: String = ["ink", "d1", "br0", "br1", "g2", "y0"][rng.randi_range(0, 5)]
	L.R(img, x - 1, top - 1, 3, 2, hair); L.P(img, x - 2, top, hair); L.P(img, x + 2, top, hair)

func lower_stands(img: Image, rng: RandomNumberGenerator) -> void:
	## anel de baixo (y 159..232): cadeiras escuras, torcida de todo lugar; bandeiras grandes no parapeito
	var sy0 := 159
	var sh := 15
	for s in 5:
		var y := sy0 + s * sh
		L.R(img, 0, y, 640, 3, "g1"); L.R(img, 0, y, 640, 1, "g2")
		L.R(img, 0, y + 3, 640, sh - 3, "d2"); L.R(img, 0, y + 3, 640, 1, "d1")
		for x in range(0, 640, 9):
			L.R(img, x, y + 5, 1, sh - 6, "d1")
	for s in 5:
		var y := sy0 + s * sh + 3
		var xx := rng.randi_range(2, 8)
		while xx < 636:
			if rng.randf() < 0.86:
				seated(img, xx, y, rng)
			xx += rng.randi_range(8, 11)
	var k := 0
	for fx in [10, 64, 150, 470, 556, 608]:
		hung_flag(img, fx, 159, [0, 2, 5, 8, 10, 4][k])
		k += 1

func pitch(img: Image, rng: RandomNumberGenerator) -> void:
	## placas de LED na beira do gramado (y 232..243) e o GRAMADO com listras de corte que fogem para o ponto de fuga
	L.R(img, 0, 232, 640, 12, "ink")
	var x := 0
	var i := 0
	while x < 640:
		var w := 106
		var on := i % 2 == 0
		L.R(img, x + 1, 233, w - 2, 9, "b0" if on else "d1")
		L.R(img, x + 1, 233, w - 2, 1, "b1" if on else "d2")
		for f in 6:
			if on and (f == 2 or f == 3):
				continue
			flag(img, x + 9 + f * 15, 235, i * 2 + f)
		if on:
			globe(img, x + w / 2, 237, 3)
		x += w
		i += 1
	L.R(img, 0, 243, 640, 1, "st0")
	for y in range(244, 360):
		for xx in 640:
			var xb := 320.0 + (xx - 320.0) / kf(y)
			var band := int(floor((xb + 4000.0) / 46.0)) % 2
			L.P(img, xx, y, "gr1" if band == 0 else "gr0")
	for n in 260:
		var px := rng.randi_range(0, 639)
		var py := rng.randi_range(245, 359)
		L.P(img, px, py, L.shade(img.get_pixel(px, py), 1))
	# linha de cal do gramado (passa atrás do ringue)
	L.R(img, 0, 249, 640, 1, "g3")
	# tablado preto com borda de ouro em volta do ringue (trapézio pelo ponto de fuga)
	var top := 254
	L.trap(img, top, 359, x_at(64, top), x_at(576, top), x_at(64, 359), x_at(576, 359), "d1")
	L.trap(img, top, top, x_at(64, top), x_at(576, top), x_at(64, top), x_at(576, top), "y0")
	for y in range(top + 1, 360):
		L.P(img, int(round(x_at(64, y))), y, "br2")
		L.P(img, int(round(x_at(576, y))), y, "br2")

func desk_and_corner(img: Image) -> void:
	## mesa da MUNDOVISÃO (direita) com 3 narradores de fone (um é o tradutor, de fone dobrado); mesa dos juízes (esquerda)
	var x0 := 546
	var y0 := 226
	for k in 3:
		var nx: int = [560, 590, 620][k]
		L.ellipse(img, nx + 0.5, y0 - 8.5, 4.5, 5.5, "ink")
		L.R(img, nx - 7, y0 - 3, 15, 10, "ink")
		L.R(img, nx - 5, y0 - 15, 11, 2, "g0"); L.P(img, nx - 5, y0 - 11, "g0"); L.P(img, nx + 5, y0 - 11, "g0")
		L.R(img, nx + 4, y0 - 8, 3, 1, "g1")
		if k == 1:
			L.R(img, nx - 7, y0 - 11, 2, 3, "y0")   # o tradutor: fone com a concha amarela
	L.R(img, x0, y0, 94, 34, "ink"); L.R(img, x0 + 1, y0 + 1, 92, 32, "d1"); L.R(img, x0 + 1, y0 + 1, 92, 2, "d2")
	L.R(img, x0 + 1, y0 + 10, 92, 9, "b1"); L.R(img, x0 + 1, y0 + 18, 92, 1, "b0")
	L.R(img, x0 + 1, y0 + 9, 92, 1, "y0"); L.R(img, x0 + 1, y0 + 19, 92, 1, "y0")
	L.text_center(img, TXT_TV, x0 + 47, y0 + 11, "white", 1)
	globe(img, x0 + 47, y0 + 26, 4)
	L.R(img, 576, y0 - 7, 12, 8, "ink"); L.R(img, 577, y0 - 6, 10, 5, "b2"); L.R(img, 577, y0 - 6, 10, 1, "b3")
	var x := 6
	var y := 262
	L.R(img, x, y + 6, 88, 3, "ink"); L.R(img, x + 1, y + 6, 86, 2, "g2")
	L.R(img, x + 2, y + 9, 84, 13, "d1"); L.R(img, x + 2, y + 9, 84, 1, "y0"); L.R(img, x + 2, y + 21, 84, 1, "ink")
	L.text(img, "MESA", x + 31, y + 12, "y1", 1)
	L.R(img, x + 6, y + 22, 2, 8, "st0"); L.R(img, x + 80, y + 22, 2, 8, "st0")
	L.R(img, x + 62, y - 2, 12, 8, "ink"); L.ellipse(img, x + 68, y + 2, 5, 4, "y0"); L.P(img, x + 66, y + 1, "y2"); L.R(img, x + 63, y + 5, 10, 1, "br1")
	L.R(img, x + 12, y + 1, 12, 6, "ink"); L.R(img, x + 13, y + 2, 10, 4, "cream")
	# canto dele (direita, fora da lona): banco vermelho, balde
	L.R(img, 562, 276, 34, 4, "ink"); L.R(img, 563, 276, 32, 2, "r1"); L.R(img, 566, 280, 2, 12, "st0"); L.R(img, 590, 280, 2, 12, "st0")
	L.R(img, 600, 280, 14, 13, "ink"); L.R(img, 601, 281, 12, 11, "st1"); L.R(img, 601, 281, 12, 2, "st2")
	L.R(img, 566, 272, 14, 5, "ink"); L.R(img, 567, 273, 12, 3, "white")

func globe(img: Image, cx: int, cy: int, r: int, sea := "b1", land := "gr1", line := "y0") -> void:
	## globo inventado (continentes que não são os da Terra): disco, 2 manchas de terra, meridiano e equador de ouro
	L.ellipse(img, cx + 0.5, cy + 0.5, r + 1, r + 1, "ink")
	L.ellipse(img, cx + 0.5, cy + 0.5, r, r, sea)
	if r >= 4:
		L.ellipse(img, cx - r * 0.35 + 0.5, cy - r * 0.3 + 0.5, r * 0.4, r * 0.3, land)
		L.ellipse(img, cx + r * 0.4 + 0.5, cy + r * 0.35 + 0.5, r * 0.3, r * 0.35, land)
	L.R(img, cx - r + 1, cy, 2 * r - 1, 1, line)
	L.R(img, cx, cy - r + 1, 1, 2 * r - 1, line)
	if r >= 6:
		L.ring(img, cx + 0.5, cy + 0.5, r * 0.5, r, 1.0, line)

## Ringue (mesma geometria da nacional): lona branca, saia preta com borda de ouro e bandeirinhas, postes, cordas de ouro.
func ring_layer() -> Image:
	var img: Image = L.blank(640, 360)
	ROPES_FRONT = L.blank(640, 360)
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	L.R(img, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
	L.R(img, XL_B - 1, CANVAS_BOT + 2, XR_B - XL_B + 3, SKIRT_BOT - CANVAS_BOT - 2, "d1")
	L.R(img, XL_B - 1, CANVAS_BOT + 2, XR_B - XL_B + 3, 1, "y0")
	L.R(img, XL_B - 1, SKIRT_BOT - 2, XR_B - XL_B + 3, 1, "br2")
	L.text_center(img, TXT_TV, 320, CANVAS_BOT + 5, "y1", 1, "ink")
	for i in 7:
		flag(img, 126 + i * 12, CANVAS_BOT + 5, i)
		flag(img, 434 + i * 12, CANVAS_BOT + 5, i + 6)
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
		var xl := lerpf(xl_t, float(XL_B), t)
		var xr := lerpf(xr_t, float(XR_B), t)
		for x in range(int(round(xl)), int(round(xr)) + 1):
			var c := "white" if (x * 31 + y * 17) % 53 != 0 else "cream"
			L.P(img, x, y, c)
	L.R(img, XL_B, CANVAS_BOT, XR_B - XL_B + 1, 1, "g3")
	# emblema da liga na lona: elipse preta com aro de ouro, globo nos lados e LIGA MUNDIAL
	L.ellipse(img, 320.5, 300.5, 66, 14, "d1")
	L.ring(img, 320.5, 300.5, 66, 14, 1.0, "ink")
	L.ring(img, 320.5, 300.5, 62, 11.5, 1.0, "y0")
	L.text_center(img, TXT_LEAGUE, 320, 297, "y1", 1)
	for sx in [272, 368]:
		globe(img, sx, 300, 4)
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
			L.R(img, qx - 1, yb, 2, 2, "d1")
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

func spidercam(img: Image) -> void:
	## câmera aérea em cabos (no lugar da grua da nacional): 2 cabos das torres de fora até a câmera, acima da cabeça do adversário
	var cam := Vector2i(486, 182)
	L.line(img, TOWERS[3], 58, cam.x + 6, cam.y, "st0")
	L.line(img, TOWERS[0], 58, cam.x - 6, cam.y, "st0")
	L.R(img, cam.x - 8, cam.y, 16, 9, "ink"); L.R(img, cam.x - 7, cam.y + 1, 14, 7, "d2"); L.R(img, cam.x - 7, cam.y + 1, 14, 1, "st1")
	L.R(img, cam.x - 3, cam.y + 8, 7, 6, "ink"); L.R(img, cam.x - 2, cam.y + 9, 5, 4, "d1"); L.R(img, cam.x - 1, cam.y + 10, 2, 2, "b2")
	L.P(img, cam.x + 5, cam.y + 2, "r3")

## Telão MUNDOVISÃO: maior que o da nacional (asas dos lados), em pé numa treliça em cima do anel de cima.
## Vidro no mesmo lugar (231,57 178x56) e as mesmas vagas de retrato: a placa e a montagem do Bento (178x56) entram no vidro.
## Asa esquerda: globo da MUNDOVISÃO. Asa direita: placar de bandeiras (4 x 3). Embaixo: AO VIVO e MUNDOVISÃO.
func telao(img: Image) -> void:
	var r := SCREEN
	for lx in [r.position.x + 28, r.end.x - 34]:
		var x: int = lx
		L.R(img, x - 1, r.end.y, 8, 146 - r.end.y, "ink")
		L.R(img, x, r.end.y, 6, 146 - r.end.y, "st0")
		for y in range(r.end.y, 146, 4):
			L.line(img, x, y, x + 5, y + 3, "st1")
	L.R(img, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	L.R(img, r.position.x, r.position.y, r.size.x, r.size.y, "d1")
	L.R(img, r.position.x, r.position.y, r.size.x, 1, "d2")
	L.R(img, r.position.x, r.end.y - 1, r.size.x, 1, "ink")
	# filete de ouro na moldura (o mundial)
	L.R(img, r.position.x + 2, r.position.y + 2, r.size.x - 4, 1, "br2")
	for k in range(r.position.x + 6, r.end.x - 4, 8):
		L.P(img, k, r.position.y + 4, "y0")
	var g := SCREEN_IN
	L.R(img, g.position.x - 1, g.position.y - 1, g.size.x + 2, g.size.y + 2, "ink")
	L.R(img, g.position.x, g.position.y, g.size.x, g.size.y, "b0")
	for y in range(g.position.y, g.end.y):
		for x in range(g.position.x, g.end.x):
			if posmod(x + y, 14) < 3:
				L.P(img, x, y, "b1")
	for s in [[SLOT_P, "b2", "b1"], [SLOT_O, "r2", "r1"]]:
		var p: Vector2i = s[0]
		L.R(img, p.x - 2, p.y - 2, 36, 36, s[1])
		L.R(img, p.x - 1, p.y - 1, 34, 34, "ink")
		L.R(img, p.x, p.y, 32, 32, s[2])
		var sil: Image = L.blank(32, 32)
		L.ellipse(sil, 16.5, 13.5, 7, 8, "ink")
		L.ellipse(sil, 16.5, 34, 14, 10, "ink")
		img.blend_rect(sil, Rect2i(0, 0, 32, 32), p)
	L.text_center(img, "VS", 320, 74, "y1", 2, "r1")
	globe(img, 320, 96, 4)
	L.R(img, SLOT_P.x - 2, 102, 36, 5, "b2"); L.R(img, SLOT_O.x - 2, 102, 36, 5, "r2")
	for k in 6:
		L.P(img, g.position.x + 2 + k, g.position.y + 7 - k, "b3")
	# asa esquerda: globo grande e MUNDO / VISÃO
	var wl := WING_L
	L.R(img, wl.position.x, wl.position.y, wl.size.x, wl.size.y, "ink")
	L.R(img, wl.position.x + 1, wl.position.y + 1, wl.size.x - 2, wl.size.y - 2, "b0")
	globe(img, wl.position.x + 17, wl.position.y + 17, 10)
	L.text_center(img, "MUNDO", wl.position.x + 17, wl.position.y + 33, "white", 1)
	L.text_center(img, "VISÃO", wl.position.x + 17, wl.position.y + 44, "y1", 1)
	# asa direita: placar de bandeiras (12 países inventados, 3 colunas x 4 linhas)
	var wr := WING_R
	L.R(img, wr.position.x, wr.position.y, wr.size.x, wr.size.y, "ink")
	L.R(img, wr.position.x + 1, wr.position.y + 1, wr.size.x - 2, wr.size.y - 2, "d1")
	for i in 12:
		var fx := wr.position.x + 3 + (i % 3) * 10
		var fy := wr.position.y + 4 + (i / 3) * 13
		L.R(img, fx - 1, fy - 1, 10, 7, "ink")
		flag(img, fx, fy, i)
		L.R(img, fx, fy + 7, 8, 1, "g1" if i % 4 != 0 else "y0")
		L.R(img, fx, fy + 8, 5 - (i % 3), 1, "g0")
	# letreiro de baixo: AO VIVO e MUNDOVISÃO
	var t := TICKER
	L.R(img, t.position.x, t.position.y, t.size.x, t.size.y, "ink")
	L.ellipse(img, t.position.x + 6.5, t.position.y + 4.5, 2, 2, "r3")
	L.text(img, "AO VIVO", t.position.x + 11, t.position.y + 2, "r3", 1)
	for i in 9:
		flag(img, 266 + i * 12, t.position.y + 3, i + 2)
	L.text_right(img, TXT_TV, t.end.x - 4, t.position.y + 2, "y1", 1)
	CHECKS.append("telão: moldura %s, vidro %s (= placa/montagem 178x56), vagas 32x32 em %s e %s" % [str(SCREEN), str(SCREEN_IN), str(SLOT_P), str(SLOT_O)])

## A luz do estádio cai: tudo 2 passos abaixo; o telão continua aceso (vidro preto para a placa entrar), um halo em volta
## da moldura e celulares acesos nas arquibancadas. As cabeças de refletor ficam apagadas (cinza).
func dark_bg(src: Image) -> Image:
	var im := shade_all(src, -2)
	# a lona branca ainda brilhava demais no escuro: mais 1 passo só nela (a entrada usa o facho por cima)
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		for x in range(XL_B, XR_B + 1):
			if color_name(src.get_pixel(x, y)) in ["white", "cream", "g3", "g2"]:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), -1))
	var keep := [Rect2i(SCREEN.position.x - 1, SCREEN.position.y - 1, SCREEN.size.x + 2, SCREEN.size.y + 2)]
	for k in keep:
		var rr: Rect2i = k
		im.blit_rect(src, rr, rr.position)
	L.R(im, SCREEN_IN.position.x, SCREEN_IN.position.y, SCREEN_IN.size.x, SCREEN_IN.size.y, "ink")
	for tx in TOWERS:
		var x: int = tx
		L.R(im, x - 11, 47, 22, 10, "ink")
		for r in 2:
			for c in 5:
				L.R(im, x - 10 + c * 4, 48 + r * 4, 3, 3, "g0")
	var sr := Rect2i(SCREEN.position.x - 1, SCREEN.position.y - 1, SCREEN.size.x + 2, SCREEN.size.y + 2)
	for y in range(46, 160):
		for x in range(150, 490):
			if sr.has_point(Vector2i(x, y)):
				continue
			var d := Vector2((x - 320) / 1.7, (y - 90) * 1.0).length()
			if d < 92.0 and bayer(x, y) < (1.0 - d / 92.0) * 0.9:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), 1))
	phones(im, 9301, 140, Rect2i(0, 76, 640, 156))
	L.R(im, 0, 0, 640, 46, "ink")
	return im

func phones(im: Image, sd: int, n: int, area := Rect2i(0, 0, 640, 100)) -> Image:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var placed := 0
	var tries := 0
	while placed < n and tries < n * 20:
		tries += 1
		var x := rng.randi_range(area.position.x, area.end.x - 2)
		var y := rng.randi_range(area.position.y, area.end.y - 2)
		if im.get_pixel(x, y).a == 0.0 or SCREEN.grow(1).has_point(Vector2i(x, y)):
			continue
		L.P(im, x, y, "white" if rng.randf() < 0.6 else "y2")
		placed += 1
	return im

## Público de trás: o do Ginásio Alvorada (como a nacional fez) com as cores de todo lugar, meio passo mais escuro,
## recortado onde o ringue e as mesas ficam na frente. Quadro 1 (vibrando): bandeirinhas levantadas sobre as cabeças.
const CROWD_SWAP := {"r1": "p1", "b1": "y0", "gr1": "r1", "r2": "gr2", "y0": "white", "p1": "b2", "cream": "y1",
	"st2": "p2", "br2": "g1", "b2": "r2"}

func crowd_back() -> Array:
	var src := load_png(R + "assets/sprites/fight/arena_league_crowd_back.png")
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
		L.shade_rect(im, 0, 0, 640, 100, -1, true)
		# bandeirinhas: no quadro 1 sobem e trocam de lado (lê como acenando)
		var rng := RandomNumberGenerator.new()
		rng.seed = 9310
		for i in 16:
			var fx := rng.randi_range(6, 626)
			var top := -1
			for y in 40:
				if im.get_pixel(fx, y).a > 0.0:
					top = y
					break
			if top < 9:
				continue
			var lift := 3 if f == 1 else 0
			var kind := rng.randi_range(0, 11)
			var tmp: Image = L.blank(10, 7)
			L.R(tmp, 0, 0, 10, 7, "ink")
			flag(tmp, 1, 1, kind)
			if f == 1:
				tmp.flip_x()
			var hx := fx + (1 if f == 0 else -9)
			L.R(im, fx, top - 8 - lift, 1, 8 + lift, "st2")
			im.blend_rect(tmp, Rect2i(0, 0, 10, 7), Vector2i(hx, top - 9 - lift))
		for y in 100:
			for x in 640:
				if RING_MASK.get_pixel(x, y + CROWD_Y).a > 0.0:
					im.set_pixel(x, y, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

func crowd_front() -> Array:
	## silhuetas da frente (Ginásio) em preto-azulado; no canto esquerdo um torcedor com a BANDEIRA GRANDE no mastro (acena)
	## e no direito o cinegrafista da MUNDOVISÃO com câmera de ombro. Nada entre x 138 e 502.
	var src := load_png(R + "assets/sprites/fight/arena_league_crowd_front.png")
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
					im.set_pixel(x, y, L.C.d1)
		var bob := 1 if f == 1 else 0
		# bandeira grande no mastro (esquerda): mastro de x 58, pano para a direita até x <= 130
		L.R(im, 57, 0, 3, 30, "ink"); L.R(im, 58, 0, 1, 30, "br2")
		var tmp: Image = L.blank(24, 15)
		L.R(tmp, 0, 0, 24, 15, "ink")
		flag(tmp, 1, 1, 0, true)
		for xx in 24:
			var dy := int(round(sin((xx + f * 6) * 0.45) * 1.5))
			for yy in 15:
				var cc := tmp.get_pixel(xx, yy)
				if cc.a > 0.0 and 3 + yy + dy >= 0:
					im.set_pixel(60 + xx, 3 + yy + dy - bob, cc)
		# cinegrafista (direita)
		L.R(im, 560, 12 - bob, 26, 13, "ink"); L.R(im, 553, 15 - bob, 8, 8, "ink")
		L.R(im, 562, 14 - bob, 14, 1, "d2"); L.P(im, 554, 18 - bob, "b2"); L.R(im, 570, 17 - bob, 10, 3, "y0")
		L.P(im, 583, 14 - bob, "r2" if f == 0 else "r3")
		for y in 48:
			for x in range(138, 503):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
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
		pmap(im, 5, 0, ["y.yy.y", "yyyyyy"], {"y": "y1"})
	im.blend_rect(inner, Rect2i(0, 0, 16, 16), Vector2i.ZERO)
	return im

## O CADEADO (Mundial 1, fecha o Boxe): cadeado de latão trancado, arco de aço, buraco da chave.
func icon_padlock_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 3, 2, [
		"...kkkk...",
		"..kSSSSk..",
		".kSkkkkSk.",
		".kSk..kSk.",
		".kSk..kSk.",
		"kkkkkkkkkk",
		"kYYYYYYYyk",
		"kYyYkkYYyk",
		"kYYYkkYYyk",
		"kYYYYkYYyk",
		"kyyyyyyyyk",
		".kkkkkkkk.",
		], {"k": "ink", "S": "st3", "Y": "y1", "y": "y0"})
	L.P(im, 5, 4, "white")
	return badge16(im)

func icon_padlock_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"..kkkkk..",
		".kSkkkSk.",
		".kSk.kSk.",
		"kkkkkkkkk",
		"kYYYYYYyk",
		"kYYYkYYyk",
		"kYYYkYYyk",
		"kyyyyyyyk",
		"kkkkkkkkk"], {"k": "ink", "S": "st3", "Y": "y1", "y": "y0"})
	return im

## O PIÃO (Mundial 2, fecha o Jiu-Jitsu): pião de madeira com faixa vermelha, girando na ponta (riscos de giro dos lados).
func icon_spin_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 3, 2, [
		"....kk....",
		"....kk....",
		"..kkkkkk..",
		".kYYYYYYk.",
		"kBYBBBBBBk",
		"kRRRRRRRRk",
		"kBBBBBBBbk",
		".kBBBBBbk.",
		"..kBBBbk..",
		"...kBbk...",
		"....kk....",
		"....k.....",
		], {"k": "ink", "Y": "br3", "B": "br2", "b": "br1", "R": "r2"})
	for p in [Vector2i(2, 6), Vector2i(2, 7), Vector2i(2, 8), Vector2i(13, 7), Vector2i(13, 8), Vector2i(13, 9)]:
		L.P(im, p.x, p.y, "g3")
	L.P(im, 3, 5, "g3"); L.P(im, 12, 10, "g3")
	return badge16(im)

func icon_spin_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"....k....",
		"..kkkkk..",
		".kYYYYYk.",
		"kBBBBBBBk",
		"kRRRRRRRk",
		".kBBBBbk.",
		"..kBBbk..",
		"...kbk...",
		"....k...."], {"k": "ink", "Y": "br3", "B": "br2", "b": "br1", "R": "r2"})
	return im

## A MARÉ (Mundial 3, fecha o Muay Thai): onda que quebra e volta (crista de espuma branca enrolando para trás).
func icon_tide_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 2, 2, [
		"......kkkk..",
		"....kkWWWWk.",
		"...kWBkkkWWk",
		"..kBBk..kWk.",
		"..kBk...kk..",
		".kBBk.......",
		".kBBBk...kk.",
		"kbBBBBkkkWWk",
		"kbbBBBBBBBWk",
		"kbbbbBBBBBBk",
		"kkkkkkkkkkkk",
		], {"k": "ink", "W": "white", "B": "b2", "b": "b1"})
	L.P(im, 4, 6, "b3"); L.P(im, 4, 7, "b3")
	return badge16(im)

func icon_tide_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"...kkkk..",
		"..kWBBWk.",
		".kBk.kWk.",
		".kBk..k..",
		"kBBk.....",
		"kBBBkkkk.",
		"kbBBBBBWk",
		"kbbbBBBBk",
		"kkkkkkkkk"], {"k": "ink", "W": "white", "B": "b2", "b": "b1"})
	return im

## A LEITURA DO BENTO (campeão mundial, "O Poste do Cais"): o cabeço de amarração do cais, de ferro, com a corda
## enrolada no pescoço. Coroinha de ouro na borda (campeão, como o nacional).
func icon_legend_read_16() -> Image:
	var im: Image = L.blank(16, 16)
	pmap(im, 3, 3, [
		"...kkkk...",
		"..kSSSsk..",
		".kSSSSssk.",
		".kssssgsk.",
		"..kkSskk..",
		"...kSsk...",
		"..kCCCCk..",
		"..kcCcCk..",
		"...kSsk...",
		"..kSSssk..",
		".kkkkkkkk.",
		], {"k": "ink", "S": "st2", "s": "st1", "g": "st0", "C": "cream", "c": "br3"})
	L.P(im, 6, 4, "st3"); L.P(im, 6, 5, "st3")
	# a ponta da corda caindo para o lado
	for p in [Vector2i(11, 10), Vector2i(12, 11), Vector2i(12, 12), Vector2i(13, 12)]:
		L.P(im, p.x, p.y, "cream")
	return badge16(im, true)

func icon_legend_read_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"..y.y.y..",
		"..kkkkk..",
		".kSSSSsk.",
		".kssssgk.",
		"..kkSkk..",
		"..kCCCk..",
		"..kSSsk..",
		".kkkkkkk.",
		"........."], {"k": "ink", "S": "st2", "s": "st1", "C": "cream", "y": "y1"})
	return im

func make_passive_icons() -> void:
	var defs := [["adv_padlock", icon_padlock_16(), icon_padlock_9()],
		["adv_spin", icon_spin_16(), icon_spin_9()],
		["adv_tide", icon_tide_16(), icon_tide_9()],
		["adv_legend_read", icon_legend_read_16(), icon_legend_read_9()]]
	for d in defs:
		var id: String = d[0]
		save_sheet(id, "ui/%s.png" % id, [d[1]], 0.0, Vector2i.ZERO)
		save_sheet(id + "_9", "ui/%s_9.png" % id, [d[2]], 0.0, Vector2i.ZERO)

# ================================================================== Cinturão mundial
## O topo da escada: amador (pano vermelho) → Vale (couro preto, octógono) → nacional (vinho e ouro, escudo) → MUNDIAL:
## couro ROXO-REAL com borda de ouro, placa central REDONDA de ouro com o globo inventado em esmalte, louros de ouro,
## 12 pedrinhas coloridas em volta (as mil bandeiras) e 6 plaquinhas laterais com bandeiras inventadas em esmalte.
## Mesmos tamanhos e pegadas dos outros (grande 120x52 pivô 60,26; erguido 40x22 pivô 20,15; ícones 16 e 9).
const GOLD := ["br2", "y0", "y1", "y2"]

func belt_strap(im: Image, x0: int, x1: int, cy: int, h: int) -> void:
	L.R(im, x0, cy - h / 2 - 1, x1 - x0, h + 2, "ink")
	L.R(im, x0, cy - h / 2, x1 - x0, h, "p0")
	L.R(im, x0, cy - h / 2, x1 - x0, 1, GOLD[1])
	L.R(im, x0, cy + h / 2 - 1, x1 - x0, 1, GOLD[0])
	for x in range(x0 + 1, x1 - 1, 3):
		L.P(im, x, cy - h / 2 + 2, "p1")
		L.P(im, x, cy + h / 2 - 3, "p1")

func side_plate(im: Image, cx: int, cy: int, w: int, h: int, kind: int) -> void:
	L.R(im, cx - w / 2 - 1, cy - h / 2 - 1, w + 2, h + 2, "ink")
	L.R(im, cx - w / 2, cy - h / 2, w, h, GOLD[1])
	L.R(im, cx - w / 2, cy - h / 2, w, 1, GOLD[2])
	L.R(im, cx - w / 2, cy - h / 2, 1, h, GOLD[2])
	L.R(im, cx - w / 2, cy + h / 2 - 1, w, 1, GOLD[0])
	L.R(im, cx + w / 2 - 1, cy - h / 2, 1, h, GOLD[0])
	# bandeira inventada em esmalte, deitada em pé (5x8 -> recorte 5 de largura)
	var tmp: Image = L.blank(8, 5)
	flag(tmp, 0, 0, kind)
	tmp.rotate_90(CLOCKWISE)
	var fw := mini(w - 4, 5)
	var fh := mini(h - 4, 8)
	im.blit_rect(tmp, Rect2i(0, 0, fw, fh), Vector2i(cx - fw / 2, cy - fh / 2))

func center_disc(im: Image, cx: int, cy: int, r: int, small := false) -> void:
	L.ellipse(im, cx + 0.5, cy + 0.5, r + 1.2, r + 1.2, "ink")
	L.ellipse(im, cx + 0.5, cy + 0.5, r, r, GOLD[1])
	# luz de cima-esquerda / sombra de baixo-direita no aro
	for y in range(cy - r, cy + r + 1):
		for x in range(cx - r, cx + r + 1):
			var d := Vector2(x - cx, y - cy)
			var dl := d.length()
			if dl > r - 0.2 or dl < r - 2.2:
				continue
			var lit := (-d.x - d.y) / maxf(dl, 0.01)
			if lit > 0.5:
				L.P(im, x, y, GOLD[2])
			elif lit < -0.5:
				L.P(im, x, y, GOLD[0])
	if small:
		globe(im, cx, cy, maxi(r - 3, 2), "b1", "gr1", GOLD[2])
		return
	# pedrinhas coloridas em volta (12, as mil bandeiras)
	var gems := ["r2", "gr2", "b2", "p2", "white", "r2", "gr2", "b2", "p2", "white", "y2", "r3"]
	for i in 12:
		var a := i * TAU / 12.0 - PI / 2.0
		var gx := cx + int(round(cos(a) * (r - 3.2)))
		var gy := cy + int(round(sin(a) * (r - 3.2)))
		L.P(im, gx, gy, gems[i])
	L.ellipse(im, cx + 0.5, cy + 0.5, r - 5, r - 5, "ink")
	L.ellipse(im, cx + 0.5, cy + 0.5, r - 6, r - 6, "b0")
	globe(im, cx, cy - 1, r - 10, "b1", "gr1", GOLD[2])
	# louros de ouro dos 2 lados do globo
	for sd in [-1, 1]:
		var side: int = sd
		for k in 6:
			var a := 0.35 + k * 0.38
			var lx: int = cx + side * int(round(sin(a) * (r - 8.5)))
			var ly: int = cy + int(round(cos(a) * (r - 8.5)))
			L.P(im, lx, ly, GOLD[2])
			L.P(im, lx + side, ly, GOLD[1])
	L.R(im, cx - 2, cy + r - 8, 5, 1, GOLD[2])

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
	var k := 0
	for px in [20, 31, 42, 78, 89, 100]:
		side_plate(im, px, cy, 9, 14, [0, 2, 5, 8, 10, 4][k])
		k += 1
	center_disc(im, 60, cy, 24)
	glint(im, 60, cy, 48, 50, f)
	return im

const GRIP_L := Vector2i(15, 15)
const GRIP_R := Vector2i(25, 15)
const RAISED_PIVOT := Vector2i(20, 15)

func belt_raised(f: int) -> Image:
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
		L.P(im, x, y + 2, "p0")
		L.P(im, x, y + 3, "ink")
	L.P(im, 1, gy + 5, "ink"); L.R(im, w - 2, gy + 3, 2, 3, GOLD[1])
	for sx in [7, 32]:
		var dx2 := absi(sx * 2 + 1 - w) / 2
		var yy := gy - 1 + (0 if dx2 <= 12 else int(round((dx2 - 12) * 0.75)))
		L.R(im, sx - 2, yy, 5, 4, "ink"); L.R(im, sx - 1, yy + 1, 3, 2, GOLD[1]); L.P(im, sx - 1, yy + 1, GOLD[2])
	center_disc(im, 20, 7, 7, true)
	glint(im, 20, 7, 15, 15, f)
	for g in [GRIP_L, GRIP_R]:
		for y in range(gy - 1, gy + 3):
			for x in range(g.x - 2, g.x + 2):
				im.set_pixel(x, y, Color(0, 0, 0, 0))
	return im

func icon_belt_16() -> Image:
	var im: Image = L.blank(16, 16)
	belt_strap(im, 0, 16, 8, 6)
	center_disc(im, 8, 8, 6, true)
	return im

func icon_belt_9() -> Image:
	var im: Image = L.blank(9, 9)
	pmap(im, 0, 0, [
		"...kkk...",
		"..kYYYk..",
		"kkYbgbYkk",
		"ppYgbbYpp",
		"pyYbbgYyp",
		"kkYbbbYkk",
		"..kYYYk..",
		"...kkk...",
		"........."], {"k": "ink", "Y": GOLD[2], "y": GOLD[1], "b": "b1", "g": "gr1", "p": "p0"})
	return im

func make_belt() -> void:
	save_sheet("belt_world_big", "ui/belt_world_big.png", [belt_big(0), belt_big(1), belt_big(2)], 6.0, Vector2i(60, 26))
	save_sheet("belt_world_raised", "fight/belt_world_raised.png", [belt_raised(0), belt_raised(1), belt_raised(2)], 6.0, RAISED_PIVOT)
	save_sheet("icon_belt_world", "ui/icon_belt_world.png", [icon_belt_16()], 0.0, Vector2i.ZERO)
	save_sheet("icon_belt_world_9", "ui/icon_belt_world_9.png", [icon_belt_9()], 0.0, Vector2i.ZERO)

# ================================================================== Banquinho de canto do Bento (objeto solto)
## Banquinho de madeira de 41 anos: assento quadrado gasto (visto de cima em 3/4), 4 pernas abertas com travessa,
## UMA PERNA TROCADA (madeira nova, mais clara, amarrada com fita de lona), chapinha de lata pregada no assento
## tampando uma rachadura e um PREGO APARENTE na quina. 30x28, pivô (15,27) = meio dos pés no chão.
## Quadro 0 parado; quadro 1 quique (largado no chão: assento 1 px mais baixo, pernas abrem 1 px).
## Paleta igual à que o Artista usa no banquinho das costas do Bento: br1/br2/br3 (madeira), cream/g3 (fita), st (lata e prego).
const STOOL_SIZE := Vector2i(30, 28)
const STOOL_PIVOT := Vector2i(15, 27)

func stool(f: int) -> Image:
	var sq := 1 if f == 1 else 0
	var sy := 5 + sq
	var body: Image = L.blank(STOOL_SIZE.x, STOOL_SIZE.y)
	# pernas: 2 de trás (br1, mais curtas) e 2 da frente; a da frente à direita é a TROCADA (madeira nova br3)
	var legs := [[Vector2i(11, sy + 7), Vector2i(10 - sq, 24), "br1"], [Vector2i(18, sy + 7), Vector2i(19 + sq, 24), "br1"],
		[Vector2i(8, sy + 8), Vector2i(5 - sq, 26), "br2"], [Vector2i(21, sy + 8), Vector2i(24 + sq, 26), "br3"]]
	for lg in legs:
		var a: Vector2i = lg[0]
		var b: Vector2i = lg[1]
		L.line(body, a.x, a.y, b.x, b.y, lg[2])
		L.line(body, a.x + 1, a.y, b.x + 1, b.y, lg[2])
	# travessa entre as pernas da frente
	L.R(body, 7, 19 + sq, 17, 2, "br1"); L.R(body, 7, 19 + sq, 17, 1, "br2")
	# assento em 3/4: tampo (5 linhas, alarga para a frente) e a borda da frente (3 linhas)
	for y in range(sy, sy + 5):
		var hw := 7 + (y - sy) / 2
		L.R(body, 15 - hw, y, hw * 2, 1, "br2")
	L.R(body, 6, sy + 5, 18, 3, "br1")
	L.R(body, 6, sy + 7, 18, 1, "br0")
	# 2 tábuas (junta no meio) e veio
	L.R(body, 15, sy, 1, 5, "br1")
	L.R(body, 9, sy + 1, 5, 1, "br3")
	L.P(body, 19, sy + 2, "br1"); L.P(body, 21, sy + 3, "br1"); L.P(body, 17, sy + 1, "br3")
	# chapinha de lata pregada na tábua da direita (tampa a rachadura), 2 pregos; a rachadura passa dela
	L.R(body, 17, sy + 2, 5, 3, "st2"); L.R(body, 17, sy + 2, 5, 1, "st3")
	L.P(body, 18, sy + 3, "ink"); L.P(body, 20, sy + 3, "ink")
	L.P(body, 16, sy + 4, "br0"); L.P(body, 22, sy + 1, "br0")
	# prego aparente na quina da frente esquerda (torto para fora)
	L.P(body, 6, sy + 5, "st3"); L.P(body, 5, sy + 4, "white")
	# fita de lona amarrando a perna trocada
	for y in range(15 + sq, 19 + sq):
		L.R(body, 22 + (y - 15 - sq) / 2 + sq, y, 3, 1, "cream" if y % 2 == 0 else "g3")
	# quina gasta (sem verniz)
	L.P(body, 23, sy + 5, "br3"); L.P(body, 22, sy + 5, "br3")
	return ol(body)

func make_stool() -> void:
	save_sheet("fight_bento_stool", "fight/fight_bento_stool.png", [stool(0), stool(1)], 8.0, STOOL_PIVOT)
	# conferência: pés tocam a última linha
	var last := 0
	var im: Image = F["fight_bento_stool"][0]
	for x in im.get_width():
		if im.get_pixel(x, STOOL_SIZE.y - 1).a > 0.0:
			last += 1
	CHECKS.append("fight_bento_stool: px na última linha (pés no chão) = %d; ponto sugerido no canto do desafiante: pés em %s" % [last, str(STOOL_SPOT)])

# ================================================================== conferências
func check_world_pieces() -> void:
	var d := R + "assets/sprites/world/"
	for n in ["telao_bento_montagem_a", "telao_bento_montagem_b", "telao_bento_montagem_c", "telao_bento_placa_14976",
			"telao_bento_placa_zero", "telao_bento_placa_base"]:
		var p: String = d + n + ".png"
		if not FileAccess.file_exists(p):
			CHECKS.append("FALTA %s" % p)
			continue
		var im := load_png(p)
		CHECKS.append("%s: %dx%d %s" % [n, im.get_width(), im.get_height(), "= vidro" if im.get_size() == SCREEN_IN.size else "DIFERENTE DO VIDRO"])
	var dg := load_png(d + "telao_bento_placa_digitos.png")
	CHECKS.append("telao_bento_placa_digitos: %dx%d (11 x 14x18)" % [dg.get_width(), dg.get_height()])
	var gr := load_png(d + "telao_fita_granulado.png")
	CHECKS.append("telao_fita_granulado: %dx%d (2 x 178x56)" % [gr.get_width(), gr.get_height()])

func check_palette() -> void:
	var bad := {}
	for id in F:
		for im in F[id]:
			var img: Image = im
			for y in img.get_height():
				for x in img.get_width():
					var c := img.get_pixel(x, y)
					if c.a == 0.0:
						continue
					if c.a < 1.0 and id.ends_with("crowd_back"):
						pass
					if color_name(Color(c.r, c.g, c.b)) == "":
						bad[id] = bad.get(id, 0) + 1
	CHECKS.append("paleta: px fora da paleta de 45 = %s" % ("0" if bad.is_empty() else str(bad)))

# ================================================================== prancha
const PIV := Vector2i(56, 98)

func opp_sheet(pose: String, id: String, stand_in: String) -> String:
	var p := "assets/sprites/opponents/%s/%s_%s.png" % [id, id, pose]
	if FileAccess.file_exists(R + p):
		return p
	return "assets/sprites/opponents/%s/%s_%s.png" % [stand_in, stand_in, pose]

func scene_base(crowd_f: int, dark := false) -> Image:
	var sc: Image = (F["arena_mundial_dark_bg"][0] if dark else ARENA).duplicate()
	var cb: Array = F["arena_mundial_dark_crowd_back" if dark else "arena_mundial_crowd_back"]
	sc.blend_rect(cb[crowd_f], Rect2i(0, 0, 640, 100), Vector2i(0, CROWD_Y))
	return sc

func scene_front(sc: Image, front_f: int, dark := false) -> void:
	var r: Image = F["arena_mundial_dark_ropes_side" if dark else "arena_mundial_ropes_side"][0]
	sc.blend_rect(r, Rect2i(Vector2i.ZERO, r.get_size()), Vector2i(0, ROPES_Y))
	sc.blend_rect(F["arena_mundial_dark_crowd_front" if dark else "arena_mundial_crowd_front"][front_f], Rect2i(0, 0, 640, 48), Vector2i(0, 312))

func screen_faces(sc: Image, opp_portrait: String) -> void:
	var pp := R + "assets/sprites/fight/portrait_player.png"
	var po := R + "assets/sprites/opponents/portrait_%s.png" % opp_portrait
	var scan := load_png(R + "assets/sprites/fight/arena_nacional_screen_scan.png")
	if FileAccess.file_exists(pp):
		sc.blend_rect(load_png(pp).get_region(Rect2i(0, 0, 32, 32)), Rect2i(0, 0, 32, 32), SLOT_P)
		sc.blend_rect(scan, Rect2i(0, 0, 32, 32), SLOT_P)
	if FileAccess.file_exists(po):
		var o := load_png(po).get_region(Rect2i(0, 0, 32, 32))
		o.flip_x()
		sc.blend_rect(o, Rect2i(0, 0, 32, 32), SLOT_O)
		sc.blend_rect(scan, Rect2i(0, 0, 32, 32), SLOT_O)

func on_glass(sc: Image, piece: String, grain := -1) -> void:
	var im := load_png(R + "assets/sprites/world/%s.png" % piece)
	sc.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), SCREEN_IN.position)
	if grain >= 0:
		var g := load_png(R + "assets/sprites/world/telao_fita_granulado.png").get_region(Rect2i(grain * 178, 0, 178, 56))
		sc.blend_rect(g, Rect2i(0, 0, 178, 56), SCREEN_IN.position)
	var ic: Color = L.C.ink
	for y in range(1, 56, 2):
		for x in 178:
			var p := SCREEN_IN.position + Vector2i(x, y)
			var c := sc.get_pixel(p.x, p.y)
			sc.set_pixel(p.x, p.y, c.lerp(ic, 0.2))

func shadow_at(sc: Image, p: Vector2i) -> void:
	var shadow := load_png(R + "assets/sprites/fight/fight_shadow.png")
	sc.blend_rect(shadow, Rect2i(0, 0, 48, 8), p - Vector2i(24, 4))

func fighter_at(sc: Image, path: String, frame: int, p: Vector2i, flip: bool) -> void:
	if not FileAccess.file_exists(R + path):
		return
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
	img.blend_rect(load_png(R + "assets/sprites/fight/portrait_player.png"), Rect2i(0, 0, 32, 32), Vector2i(7, 7))
	var op := R + "assets/sprites/opponents/portrait_%s.png" % opp_id
	if opp_id != "" and FileAccess.file_exists(op):
		img.blend_rect(load_png(op), Rect2i(0, 0, 32, 32), Vector2i(601, 7))
	if icon_id != "":
		var ic: Image = F[icon_id + "_9"][0]
		img.blend_rect(ic, Rect2i(0, 0, 9, 9), Vector2i(346, 17))

func hands_mid(frame: int) -> Vector2i:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R + "assets/sprites/manifest.json"))
	var hs: Array = m["sprites"]["fight_player_victory"].get("hands", [])
	if hs.is_empty():
		return Vector2i(4, -83)
	var e: Dictionary = hs[clampi(frame, 0, hs.size() - 1)]
	var a: Array = e["hand_front"]
	var b: Array = e["hand_back"]
	return Vector2i(int(floor((float(a[0]) + float(b[0])) / 2.0)), int(floor((float(a[1]) + float(b[1])) / 2.0)))

func pick_opp(id: String, fallback: String) -> String:
	return id if DirAccess.dir_exists_absolute(R + "assets/sprites/opponents/" + id) else fallback

func mock_board() -> void:
	## prancha em 1x, depois ampliada 2x inteira. 4 cenas + a conferência das peças soltas.
	var W := 8 + 2 * 648
	var H := 30 + 2 * 380 + 300
	var b: Image = L.blank(W, H)
	L.R(b, 0, 0, W, H, "d1")
	label(b, "FASE 9B - ESTÁDIO DAS MIL BANDEIRAS (ABERTO, NOITE, TELÃO MUNDOVISÃO). PLACEHOLDER POR CÓDIGO. LUTADORES = DUBLÊS SE O ARTISTA AINDA NÃO ENTREGOU", 8, 6, "y1")
	var ply := "assets/sprites/fight/fight_player_"
	var o1 := pick_opp("opp_mun_1", "opp_nac_1")
	var champ := pick_opp(CHAMP_ID, "opp_nac_champ")
	var titles := ["1. EM PÉ CONTRA O CADEADO: RETRATOS NO TELÃO, ÍCONE DA PASSIVA NA VIDA DELE",
		"2. A LUZ CAI: TELÃO COM A PLACA (14.976), BANQUINHO NO CANTO DO DESAFIANTE",
		"3. VITÓRIA: PLACA ZERADA NO TELÃO E O CINTURÃO MUNDIAL ERGUIDO",
		"4. VAZIA (FUNDO + PÚBLICO VIBRANDO COM AS BANDEIRINHAS + CORDAS)"]
	for i in 4:
		var px := 8 + (i % 2) * 648
		var py := 30 + (i / 2) * 380
		label(b, titles[i], px, py, "g3")
		var sc: Image
		if i == 0:
			sc = scene_base(0)
			screen_faces(sc, o1)
			shadow_at(sc, Vector2i(296, 318)); shadow_at(sc, Vector2i(346, 318))
			fighter_at(sc, ply + "heavy.png", 2, Vector2i(296, 318), false)
			fighter_at(sc, opp_sheet("block", o1, "opp_nac_1"), 1, Vector2i(346, 318), true)
			scene_front(sc, 1)
			hud(sc, "O CADEADO", "adv_padlock", o1)
		elif i == 1:
			sc = scene_base(0, true)
			on_glass(sc, "telao_bento_placa_14976", 0)
			shadow_at(sc, STOOL_SPOT)
			put(sc, F["fight_bento_stool"][0], STOOL_SPOT, STOOL_PIVOT)
			fighter_at(sc, opp_sheet("idle", champ, "opp_nac_champ"), 0, Vector2i(420, 318), true)
			scene_front(sc, 0, true)
		elif i == 2:
			sc = scene_base(1)
			on_glass(sc, "telao_bento_placa_zero")
			var p := Vector2i(300, 318)
			shadow_at(sc, p); shadow_at(sc, Vector2i(372, 318)); shadow_at(sc, STOOL_SPOT)
			put(sc, F["fight_bento_stool"][0], STOOL_SPOT, STOOL_PIVOT)
			fighter_at(sc, opp_sheet("ko", champ, "opp_nac_champ"), 4, Vector2i(372, 318), true)
			fighter_at(sc, ply + "victory.png", 1, p, false)
			put(sc, F["belt_world_raised"][1], p + hands_mid(1), RAISED_PIVOT)
			scene_front(sc, 0)
			hud(sc, "BENTO ARRIMO", "adv_legend_read", champ)
		else:
			sc = scene_base(1)
			scene_front(sc, 1)
			if not NO_ASSETS:
				sc.save_png(MOCK + "fase9b_arena_vazia.png")
		b.blit_rect(sc, Rect2i(0, 0, 640, 360), Vector2i(px, py + 12))
	# conferência das peças soltas
	var y := 30 + 2 * 380 + 4
	label(b, "PASSIVAS (16 EM 4X / 9 EM 4X): CADEADO, PIÃO, MARÉ, LEITURA DO BENTO. EM 1X AO LADO, COM AS DA 8B1", 8, y, "cream")
	var x := 8
	for id in ["adv_padlock", "adv_spin", "adv_tide", "adv_legend_read"]:
		put_k(b, F[id][0], x, y + 14, 4)
		put_k(b, F[id + "_9"][0], x + 70, y + 28, 4)
		x += 116
	for id in ["adv_cold_read", "adv_oak_leg", "adv_champion", "adv_padlock", "adv_spin", "adv_tide", "adv_legend_read"]:
		var im: Image = F[id][0] if F.has(id) else load_png(R + "assets/sprites/ui/%s.png" % id)
		b.blend_rect(im, Rect2i(0, 0, 16, 16), Vector2i(x, y + 24))
		var im9: Image = F[id + "_9"][0] if F.has(id + "_9") else load_png(R + "assets/sprites/ui/%s_9.png" % id)
		b.blend_rect(im9, Rect2i(0, 0, 9, 9), Vector2i(x + 4, y + 46))
		x += 22
	x += 16
	label(b, "BANQUINHO (4X, PARADO / QUIQUE)", x, y, "cream")
	put_k(b, F["fight_bento_stool"][0], x, y + 14, 4)
	put_k(b, F["fight_bento_stool"][1], x + 128, y + 14, 4)
	y += 136
	label(b, "CINTURÃO MUNDIAL: GRANDE (3 QUADROS, 2X) / ERGUIDO (2X) / ÍCONES 16 E 9 (4X) / NACIONAL E VALE PARA COMPARAR (1X)", 8, y, "cream")
	y += 14
	for i in 3:
		put_k(b, F["belt_world_big"][i], 8 + i * 248, y, 2)
	put_k(b, F["belt_world_raised"][0], 752, y, 2)
	put_k(b, F["belt_world_raised"][1], 840, y, 2)
	put_k(b, F["icon_belt_world"][0], 930, y, 4)
	put_k(b, F["icon_belt_world_9"][0], 1004, y + 14, 4)
	var nb := load_png(R + "assets/sprites/ui/belt_national_big.png").get_region(Rect2i(0, 0, 120, 52))
	b.blend_rect(nb, Rect2i(0, 0, 120, 52), Vector2i(1060, y))
	var vb := load_png(R + "assets/sprites/ui/belt_regional_big.png").get_region(Rect2i(0, 0, 120, 52))
	b.blend_rect(vb, Rect2i(0, 0, 120, 52), Vector2i(1180, y))
	for k in 3:
		var n: String = ["icon_belt_world", "icon_belt_national", "icon_belt_regional"][k]
		var im: Image = F[n][0] if F.has(n) else load_png(R + "assets/sprites/ui/%s.png" % n)
		b.blend_rect(im, Rect2i(0, 0, 16, 16), Vector2i(1070 + k * 22, y + 60))
	if not NO_ASSETS or true:
		scaled(b, 2).save_png(MOCK + "fase9b_arena.png")

func ROOT_IMG(rel: String) -> Image:
	if not FileAccess.file_exists(R + rel):
		return null
	return load_png(R + rel)
