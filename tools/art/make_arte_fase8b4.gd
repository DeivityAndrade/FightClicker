extends SceneTree
## Fase 8b4 (Diretor de Arte): RINGUE DA LUA, o campeão (O Açougueiro). PRÊMIOS. PLACEHOLDER gerado por código, tudo original.
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b4.gd              (sprites + prancha)
##   godot --headless --path <worktree> --script res://tools/art/make_arte_fase8b4.gd -- --no-assets  (só prancha)
## Depois: python tools/art/manifest_8b4.py (lê tools/art/fase8b4_sprites.json, que este script grava).
## Grava:
##   assets/sprites/ringue/trophy_ringue_gancho.png        GANCHO DA CÂMARA FRIA (troféu normal), 44x30, pivô (22,29)
##   assets/sprites/ringue/trophy_ringue_corrente.png      CORRENTE DO BALCÃO (troféu raro, troca o normal no mesmo lugar)
##   assets/sprites/ringue/ui_ringue_slot_champ.png        fita CAMPEÃO de ouro por cima da vaga 3 vencida (48x36, em vaga-(6,0))
##   assets/sprites/menu/menu_item_ringue.png              marco da parede do menu: FECHOU O / AÇOUGUE / DA LUA (57x69)
##   assets/sprites/ronda2a/vulto/*_head_<corte>_viseira.png e assets/sprites/minigame/ronda_vulto_*_head_<corte>_viseira.png
##       CAPUZ DE VISEIRA EMBAÇADA (prêmio raro, só visual): a mesma cabeça do vulto, com a viseira de plástico embaçada
##       por cima da faixa (a faixa vermelha continua aparecendo por trás) e o aro de aço frio. Um arquivo por cabeça,
##       mesmo quadro e pivô: a tela troca só o caminho da camada head (sufixo _viseira).
##   assets/sprites/ronda2a/vulto/portrait_vulto_viseira.png
##   docs/arte/mockups/fase8b4_premios.png
## NÃO mexe em assets/sprites/opponents (o campeão e o retrato dele são do Artista de Personagens). Sem sangue nos prêmios.
## Textos pintados = constantes TXT_* [ROT] (docs/fases/fase8b4-textos.md): trocar e rodar de novo.

const TXT_MENU_1 := "FECHOU O"   # [ROT] marco do menu: FECHOU O AÇOUGUE DA LUA
const TXT_MENU_2 := "AÇOUGUE"
const TXT_MENU_3 := "DA LUA"
const TXT_CHAMP := "CAMPEÃO"     # [ROT] fita da vaga 3 vencida
const TXT_NORMAL := "GANCHO DA CÂMARA FRIA"
const TXT_RARE := "CORRENTE DO BALCÃO"
const TXT_HOOD := "CAPUZ DE VISEIRA EMBAÇADA"
const POSTER_POS := Vector2i(139, 276)   # espelho do cartaz do Apagão (444,276): canto livre de baixo à esquerda
const BAND_Y1 := 112

var ROOT := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var F := {}
var META := {}
var CHECKS := []
var HOOD_FILES := []   # [[src_rel, dst_rel, frame_w]]

const HOOD_HEX := ["2a2233", "3d3346", "4a4552", "6b6570"]   # d1 d2 g0 g1 (capuz; ink fica)
const INK_HEX := "14101a"
const R1_HEX := "9c2a2a"
const R2_HEX := "d4473a"
const EYE_HEX := "fff3c4"

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	OUT = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	NO_ASSETS = OS.get_cmdline_user_args().has("--no-assets")
	L = load("res://tools/art/pixel_lib.gd").new()
	make_trophies()
	make_slot_champ()
	make_poster()
	make_hood()
	if not NO_ASSETS:
		var f := FileAccess.open(ROOT + "tools/art/fase8b4_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"sprites": META, "hood": HOOD_FILES}, "\t", true))
		f.close()
	mockup()
	for c in CHECKS:
		print(c)
	print("8b4: ", META.size(), " sprites + ", HOOD_FILES.size(), " cabeças com viseira", " (não gravados)" if NO_ASSETS else "", "; prancha em ", MOCK)
	quit()

# ================================================================== util
func save_one(id: String, rel: String, im: Image, pivot: Vector2i) -> void:
	F[id] = im
	META[id] = {"rel": rel, "frame_size": [im.get_width(), im.get_height()], "frames": 1, "fps": 0.0, "pivot": [pivot.x, pivot.y]}
	if NO_ASSETS:
		return
	var path := OUT + rel
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	im.save_png(path)

func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

func pmap(img: Image, x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] != "." and leg.has(r[i]):
				L.P(img, x + i, y + j, leg[r[i]])

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func put_k(dst: Image, src: Image, x: int, y: int, k: int) -> void:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	dst.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func cat_stamp(img: Image, x: int, y: int, c := "r2") -> void:
	pmap(img, x, y, ["#...#", "##.##", "#####", "#.#.#", ".###."], {"#": c})

func empty(im: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or im.get_pixel(x, y).a == 0.0

## Pinta uma peça chapada com a luz do jogo (de cima e da direita): borda de cima/direita clara, de baixo/esquerda escura.
func lit(part: Image, ramp: Array) -> Image:
	var out: Image = L.blank(part.get_width(), part.get_height())
	for y in part.get_height():
		for x in part.get_width():
			if part.get_pixel(x, y).a == 0.0:
				continue
			var c = ramp[1]
			if empty(part, x + 1, y) or empty(part, x, y - 1):
				c = ramp[2]
			elif empty(part, x - 1, y) or empty(part, x, y + 1):
				c = ramp[0]
			L.P(out, x, y, c)
	return out

## Traço de 2 px seguindo os pontos (para o gancho e o trilho).
func stroke(im: Image, pts: Array, c := "white") -> void:
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var n := int(ceil(a.distance_to(b) * 2.0)) + 1
		for k in n + 1:
			var p := a.lerp(b, float(k) / float(n))
			L.R(im, int(floor(p.x)), int(floor(p.y)), 2, 2, c)

func stack(parts: Array) -> Image:
	var out: Image = L.blank(44, 30)
	for p in parts:
		out.blend_rect(ol(p), Rect2i(0, 0, 44, 30), Vector2i.ZERO)
	return out

# ================================================================== troféus (44x30, pivô 22,29; nicho 64x38, em (10,7) do nicho)
## Geometria comum: um pedaço do TRILHO de câmara fria num pé, em cima de uma tábua (o balcão). O gancho pende do carrinho.
const HX := 23   # x da haste do gancho (meio do trilho)

func hook_pts(top: int, shank: int) -> Array:
	## gancho em S visto de lado: argolinha em cima, haste reta, curva grande embaixo com a ponta subindo para a esquerda
	var pts := [Vector2(HX, top + 2), Vector2(HX, top + 2 + shank)]
	var c := Vector2(HX - 3.5, top + 2 + shank)
	for i in range(0, 11):
		var a := PI * float(i) / 10.0           # 0 = direita, PI = esquerda, passando por baixo
		pts.append(c + Vector2(cos(a) * 3.5, sin(a) * 3.5))
	pts.append(Vector2(HX - 7, top + shank - 1))
	return pts

func base_part(rare: bool) -> Array:
	var b: Image = L.blank(44, 30)
	# tábua: tampo (2 linhas) + frente (3 linhas)
	L.R(b, 5, 23, 34, 2, "br1" if rare else "br3")
	L.R(b, 5, 25, 34, 3, "br0" if rare else "br2")
	L.R(b, 5, 27, 34, 1, "d2" if rare else "br1")
	if rare:
		L.R(b, 5, 24, 34, 1, "y0")                       # filete de latão na quina
	else:
		for d in [Vector2i(9, 23), Vector2i(10, 23), Vector2i(16, 24), Vector2i(17, 24), Vector2i(18, 24), Vector2i(30, 23), Vector2i(31, 23)]:
			L.P(b, d.x, d.y, "br2")                         # marcas de faca na tábua (sem sangue)
	# plaquinha de latão na frente
	L.R(b, 17, 25, 10, 2, "y1" if rare else "y0")
	L.R(b, 17, 25, 10, 1, "y2" if rare else "y1")
	return [b]

func frame_parts(rare: bool) -> Array:
	## cavalete: um pedaço do TRILHO da câmara fria em 2 pés (simétrico, baixo e largo: lê como suporte de balcão, nunca como forca)
	var ramp := ["y0", "y1", "y2"] if rare else ["st1", "st2", "st3"]
	var legs: Image = L.blank(44, 30)
	for lx in [7, 35]:
		L.R(legs, lx, 5, 2, 17, "white")
		L.R(legs, lx - 1, 21, 4, 2, "white")                 # sapata
	var rail: Image = L.blank(44, 30)
	L.R(rail, 5, 3, 34, 3, "white")
	var trolley: Image = L.blank(44, 30)
	L.ellipse(trolley, HX + 0.0, 2.0, 2.0, 2.0, "white")
	L.R(trolley, HX - 1, 4, 2, 4, "white")                 # chapa que desce do carrinho
	return [lit(legs, ramp), lit(rail, ramp), lit(trolley, ["g0", "g1", "g2"] if not rare else ["br2", "y0", "y1"])]

func trofeu(rare: bool) -> Image:
	var parts: Array = base_part(rare)
	parts.append_array(frame_parts(rare))
	var steel := ["y0", "y1", "y2"] if rare else ["st1", "st2", "st3"]
	var top := 6
	var shank := 7
	if rare:
		# CORRENTE DO BALCÃO: corrente de ouro do carrinho até o gancho, e o resto enrolado em cima da tábua
		var ch: Image = L.blank(44, 30)
		for k in 4:
			var y := 7 + k * 3
			if k % 2 == 0:
				L.R(ch, HX - 1, y, 3, 3, "white"); L.R(ch, HX, y + 1, 1, 1, "y0")   # elo de frente (furo)
			else:
				L.R(ch, HX, y, 1, 3, "white")                                  # elo de lado
		parts.append(lit(ch, ["y0", "y1", "y2"]))
		var coil: Image = L.blank(44, 30)
		for k in 5:
			var x := 25 + k * 2
			if k % 2 == 0:
				L.R(coil, x, 20, 3, 3, "white"); L.R(coil, x + 1, 21, 1, 1, "br0")
			else:
				L.R(coil, x + 1, 21, 2, 1, "white")
		parts.append(lit(coil, ["y0", "y1", "y2"]))
		top = 17
		shank = 0
	var hook: Image = L.blank(44, 30)
	var hp := hook_pts(top, shank)
	stroke(hook, hp, "white")
	if not rare:
		L.ring(hook, HX + 0.5, top + 0.5, 1.6, 1.6, 1.0, "white")   # argolinha no carrinho
	parts.append(lit(hook, steel))
	var im := stack(parts)
	if rare:
		# brilho de peça polida: 2 cruzinhas brancas e a ponta do gancho acesa
		for c in [Vector2i(31, 9), Vector2i(12, 12)]:
			for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = c + d
				if empty(im, p.x, p.y) or d == Vector2i.ZERO:
					L.P(im, p.x, p.y, "white")
		L.P(im, HX - 7, top + shank - 1, "white")
	else:
		# geada da câmara fria: pontos de gelo no trilho e no gancho, 3 pinguinhos de gelo embaixo do trilho
		for x in range(6, 38, 3):
			L.P(im, x, 3, "white")
		for x in [12, 17, 30]:
			L.P(im, x, 6, "b3"); L.P(im, x, 7, "white")
		L.P(im, HX + 1, 9, "b3"); L.P(im, HX + 1, 12, "white"); L.P(im, 8, 14, "b3"); L.P(im, 36, 11, "b3"); L.P(im, HX - 2, 18, "b3")
	return im

func make_trophies() -> void:
	var n := trofeu(false)
	var r := trofeu(true)
	save_one("trophy_ringue_gancho", "ringue/trophy_ringue_gancho.png", n, Vector2i(22, 29))
	save_one("trophy_ringue_corrente", "ringue/trophy_ringue_corrente.png", r, Vector2i(22, 29))
	for id in ["trophy_ringue_gancho", "trophy_ringue_corrente"]:
		var im: Image = F[id]
		var used := im.get_used_rect()
		CHECKS.append("%s: usado %s (cabe 44x30, base em y %d)" % [id, used, used.end.y - 1])

# ================================================================== vaga 3 vencida: fita CAMPEÃO
func make_slot_champ() -> void:
	var im: Image = L.blank(48, 36)
	var tw: int = L.text_w(TXT_CHAMP, 1) + 6
	var x0 := 24 - tw / 2
	L.R(im, x0, 23, tw, 12, "ink")
	L.R(im, x0 + 1, 24, tw - 2, 10, "y1")
	L.R(im, x0 + 1, 24, tw - 2, 1, "y2")
	L.R(im, x0 + 1, 33, tw - 2, 1, "y0")
	# pontas da fita cortadas em V
	for s in [-1, 1]:
		var ex := x0 - 1 if s < 0 else x0 + tw
		L.R(im, ex, 24, 1, 10, "ink")
		L.P(im, ex, 28, Color(0, 0, 0, 0)); L.P(im, ex, 29, Color(0, 0, 0, 0))
	L.text_center(im, TXT_CHAMP, 24, 27, "ink", 1)
	# lua cheia pequena + carimbo do gato no alto
	L.ellipse(im, 6.5, 6.5, 4, 4, "cream"); L.P(im, 5, 5, "g3"); L.P(im, 8, 8, "g3")
	L.ring(im, 6.5, 6.5, 5, 5, 1.0, "ink")
	cat_stamp(im, 37, 2, "r2")
	save_one("ui_ringue_slot_champ", "ringue/ui_ringue_slot_champ.png", im, Vector2i.ZERO)
	CHECKS.append("fita CAMPEÃO: %d px de largura (cabe nos 48)" % tw)

# ================================================================== marco do menu (tema C, cartaz de luta)
func luz_menu(x: int, y: int) -> int:
	var n := 1
	if y >= BAND_Y1:
		var t := clampf(float(y - BAND_Y1) / float(360 - BAND_Y1), 0.0, 1.0)
		var hw := lerpf(74.0, 196.0, t)
		var d := absf(x - 320.0) / hw
		if d < 0.82 or (d < 1.0 and bayer(x, y) * 16.0 >= 8.0):
			n = 0
	var dx := absf(x - 320.0) / 320.0
	var dy := float(y) / 360.0
	var e := dx * dx * 0.9 + dy * dy * 0.3
	if e > 0.78 or (e > 0.66 and bayer(x, y) * 16.0 < 8.0):
		n += 1
	return mini(n, 2)

const VULTO_MINI := [
	".kk..kk.......",
	".kkkkkk....kk.",
	".kkkkkk....kk.",
	".krrrkk...kk..",
	".kkkkkk..kk...",
	"..kkkkkkkk....",
	".kkkkkkkk.....",
	"gkkkkkkk......",
	"ggkkkkkk......",
	"ggkkkkkk......",
	"gg.kkkkk......",
	"...kkkkk......",
	"...kk.kk......",
	"...kk.kk......",
	"..kkk.kkk.....",
]

## 56x67 de papel (+1 de sombra à direita, +2 embaixo: PNG 57x69), mesma família do cartaz do Apagão:
## FECHOU O / [foto: telhado, lua, o vulto de braço erguido, o gancho pendurado na gambiarra] / AÇOUGUE / tarja azul-noite DA LUA.
func make_poster() -> void:
	var w := 56
	var h := 67
	var im: Image = L.blank(w + 1, h + 2)
	L.R(im, 1, 2, w, h, "d2")
	for y in h:
		for x in w:
			var c := "cream"
			if (x * 5 + y * 13) % 41 == 0:
				c = "g3"
			L.P(im, x, y + 1, c)
	L.R(im, w - 1, 1, 1, h, "g3")
	L.R(im, 0, h, w, 1, "g3")
	# canto de baixo à DIREITA rasgado (o do Apagão é o da esquerda)
	for i in 5:
		for j in 5 - i:
			im.set_pixel(w - 1 - j, h - i, Color(0, 0, 0, 0))
		L.P(im, w - 5 + i, h - i, "g3")
	L.text_center(im, TXT_MENU_1, w / 2, 4, "ink")
	# foto
	var px0 := 3
	var py0 := 13
	var pw := w - 6
	var ph := 22
	var mc := Vector2(px0 + pw - 11, py0 + 8)
	for y in range(py0, py0 + ph):
		for x in range(px0, px0 + pw):
			var d := Vector2(x + 0.5 - mc.x, y + 0.5 - mc.y).length() + (bayer(x, y) - 0.5) * 3.0
			var c := "b0"
			if d < 7.0:
				c = "cream"
			elif d < 10.0:
				c = "b1"
			L.P(im, x, y, c)
	L.P(im, int(mc.x) - 2, int(mc.y) - 1, "g3"); L.P(im, int(mc.x) + 2, int(mc.y) + 2, "g3"); L.P(im, int(mc.x) + 1, int(mc.y) + 2, "g3")
	# estrelas
	for s in [Vector2i(6, 3), Vector2i(14, 6), Vector2i(23, 2), Vector2i(30, 9)]:
		L.P(im, px0 + s.x, py0 + s.y, "cream")
	# caixa-d'água à esquerda (silhueta)
	L.R(im, px0 + 1, py0 + 7, 9, 7, "d1"); L.R(im, px0 + 1, py0 + 7, 9, 1, "d2")
	L.R(im, px0 + 2, py0 + 14, 1, 4, "d1"); L.R(im, px0 + 8, py0 + 14, 1, 4, "d1")
	# gambiarra (fio com 3 lâmpadas) e o gancho pendurado na corrente
	L.line(im, px0, py0 + 2, px0 + pw - 1, py0 + 4, "ink")
	for lx in [8, 20, 44]:
		L.P(im, px0 + lx, py0 + 3 + (1 if lx > 30 else 0), "y1")
	var gx := px0 + 31
	for y in range(py0 + 4, py0 + 11):
		L.P(im, gx, y, "g2" if y % 2 == 0 else "g3")
	pmap(im, gx - 3, py0 + 11, ["...#", "...#", "#..#", "#..#", ".##."], {"#": "g3"})
	# platibanda (chão do telhado)
	L.R(im, px0, py0 + ph - 3, pw, 3, "st0"); L.R(im, px0, py0 + ph - 3, pw, 1, "st1")
	# vulto de braço erguido, em pé na platibanda, contra o céu
	var leg := {"k": "ink", "r": "r2", "g": "g1"}
	for j in VULTO_MINI.size():
		var row: String = VULTO_MINI[j]
		for i in row.length():
			if leg.has(row[i]):
				L.P(im, px0 + 13 + i, py0 + ph - 3 - VULTO_MINI.size() + j, leg[row[i]])
	# moldura fina da foto
	for x in range(px0, px0 + pw):
		L.P(im, x, py0 - 1, "ink"); L.P(im, x, py0 + ph, "ink")
	for y in range(py0 - 1, py0 + ph + 1):
		L.P(im, px0 - 1, y, "ink"); L.P(im, px0 + pw, y, "ink")
	# carimbo do gato vermelho sobre o canto da foto (pega papel e foto)
	cat_stamp(im, px0 + pw - 6, py0 + ph - 3, "r2")
	L.text_center(im, TXT_MENU_2, w / 2, 40, "ink")
	# tarja azul-noite (texto claro sobre b0: contraste ok) com "DA LUA" em creme
	L.R(im, 2, 53, w - 4, 11, "b0")
	L.R(im, 2, 53, w - 4, 1, "b1")
	L.text_center(im, TXT_MENU_3, w / 2, 55, "cream")
	# fita nos cantos de cima (mesma do Apagão)
	L.R(im, 0, 0, 6, 3, "g3"); L.R(im, w - 6, 0, 6, 3, "g3")
	L.R(im, 0, 0, 6, 1, "white"); L.R(im, w - 6, 0, 6, 1, "white")
	# luz do menu já pintada na posição
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a > 0.5:
				im.set_pixel(x, y, L.shade(c, -mini(1, luz_menu(POSTER_POS.x + x, POSTER_POS.y + y))))
	save_one("menu_item_ringue", "menu/menu_item_ringue.png", im, Vector2i.ZERO)

## Parede do menu com todas as camadas + o cartaz novo; confere folga de 2 px, a coluna dos botões e o piso y 348.
func parede_menu() -> Image:
	var im: Image = load_png(OUT + "menu/menu_parede.png")
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "menu/parede.json"))
	var rects: Array = []
	for lay in pj.layers:
		if str(lay.id) == "ringue":
			continue
		var it: Image = load_png(ROOT + str(lay.file).replace("res://", ""))
		im.blend_rect(it, Rect2i(Vector2i.ZERO, it.get_size()), Vector2i(int(lay.pos[0]), int(lay.pos[1])))
		rects.append([str(lay.id), Rect2i(int(lay.pos[0]), int(lay.pos[1]), it.get_width(), it.get_height())])
	var poster: Image = F["menu_item_ringue"]
	var pr := Rect2i(POSTER_POS, poster.get_size())
	im.blend_rect(poster, Rect2i(Vector2i.ZERO, poster.get_size()), POSTER_POS)
	var bad := 0
	for r in rects:
		if (r[1] as Rect2i).grow(2).intersects(pr):
			bad += 1
			CHECKS.append("cartaz encosta em " + str(r[0]))
	if Rect2i(226, 156, 188, 128).intersects(pr) or pr.end.y > 348:
		bad += 1
		CHECKS.append("cartaz fora da área livre")
	CHECKS.append("cartaz do menu: %s em %s; %d problemas (coluna dos botões, piso y 348, 2 px de folga)" % [pr.size, pr.position, bad])
	return im

# ================================================================== CAPUZ DE VISEIRA EMBAÇADA (variação do capuz do vulto)
## Regra (a mesma em todas as cabeças, quadro a quadro): a faixa dos olhos = o maior pedaço vermelho (r1/r2) ligado do quadro
## (as pontas soltas e o nó ficam como estão). Por cima dela, plástico EMBAÇADO: xadrez de 1 px que mistura o vermelho com a
## névoa (r2 -> g3/r3, r1 -> g2/r2: a faixa continua vermelha por trás). O olho que brilha vira branco (névoa acesa).
## Do lado de fora da faixa (o lado oposto ao rosto), o ARO da viseira em aço frio st3 sobre o capuz (o contorno ink fica).
## Nada muda de forma: a silhueta é a do capuz aprovado (orelhas de gato baixas, sem ponta), e o rosto continua escondido.
func visor(im: Image, fw: int) -> int:
	var changed := 0
	var nf := im.get_width() / fw
	for f in nf:
		var x0 := f * fw
		var red := {}
		for y in im.get_height():
			for x in range(x0, x0 + fw):
				var c := im.get_pixel(x, y)
				if c.a > 0.0:
					var hx := c.to_html(false)
					if hx == R1_HEX or hx == R2_HEX:
						red[Vector2i(x, y)] = true
		if red.is_empty():
			continue
		# maior componente 4-ligado
		var seen := {}
		var best: Array = []
		for p in red:
			if seen.has(p):
				continue
			var comp: Array = []
			var q: Array = [p]
			seen[p] = true
			while not q.is_empty():
				var a: Vector2i = q.pop_back()
				comp.append(a)
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var b: Vector2i = a + d
					if red.has(b) and not seen.has(b):
						seen[b] = true
						q.append(b)
			if comp.size() > best.size():
				best = comp
		if best.size() < 6:
			continue
		var band := {}
		var bc := Vector2.ZERO
		var bmin := Vector2i(99999, 99999)
		var bmax := Vector2i(-1, -1)
		for p in best:
			band[p] = true
			bc += Vector2(p)
			bmin = Vector2i(mini(bmin.x, p.x), mini(bmin.y, p.y))
			bmax = Vector2i(maxi(bmax.x, p.x), maxi(bmax.y, p.y))
		bc /= float(best.size())
		# rosto/pele = o que não é capuz, faixa, olho nem contorno
		var sc := Vector2.ZERO
		var sn := 0
		for y in im.get_height():
			for x in range(x0, x0 + fw):
				var c := im.get_pixel(x, y)
				if c.a == 0.0:
					continue
				var hx := c.to_html(false)
				if hx in HOOD_HEX or hx == INK_HEX or hx == R1_HEX or hx == R2_HEX or hx == EYE_HEX:
					continue
				sc += Vector2(x, y)
				sn += 1
		var away := Vector2i(0, -1)
		if sn > 0:
			sc /= float(sn)
			var horiz := (bmax.x - bmin.x) >= (bmax.y - bmin.y)
			if horiz:
				away = Vector2i(0, -1 if sc.y >= bc.y else 1)
			else:
				away = Vector2i(-1 if sc.x >= bc.x else 1, 0)
		# névoa na faixa
		for p in best:
			var hx := im.get_pixel(p.x, p.y).to_html(false)
			var chk: bool = (p.x + p.y) % 2 == 0
			var c: String
			if hx == R2_HEX:
				c = "white" if chk else "r3"
			else:
				c = "g3" if chk else "r2"
			im.set_pixel(p.x, p.y, L.col(c))
			changed += 1
		# a viseira sobe 1 linha por cima do capuz (plástico embaçado b3/g3) e o aro de aço frio st3 fecha em cima
		var fog := {}
		for p in best:
			var r: Vector2i = p + away
			if r.x < x0 or r.x >= x0 + fw or r.y < 0 or r.y >= im.get_height() or band.has(r):
				continue
			var c := im.get_pixel(r.x, r.y)
			if c.a > 0.0 and c.to_html(false) in HOOD_HEX:
				fog[r] = true
		for r in fog:
			var cb: bool = (r.x + r.y) % 2 == 0
			im.set_pixel(r.x, r.y, L.col("b3" if cb else "g3"))
			changed += 1
		for r0 in fog:
			var r: Vector2i = r0 + away
			if r.x < x0 or r.x >= x0 + fw or r.y < 0 or r.y >= im.get_height() or fog.has(r):
				continue
			var c := im.get_pixel(r.x, r.y)
			if c.a > 0.0 and c.to_html(false) in HOOD_HEX:
				im.set_pixel(r.x, r.y, L.col("st3"))
				changed += 1
		# olho que brilha = névoa acesa
		for y in range(maxi(bmin.y - 1, 0), mini(bmax.y + 2, im.get_height())):
			for x in range(maxi(bmin.x - 1, x0), mini(bmax.x + 2, x0 + fw)):
				var c := im.get_pixel(x, y)
				if c.a > 0.0 and c.to_html(false) == EYE_HEX:
					im.set_pixel(x, y, L.col("white"))
	return changed

func make_hood() -> void:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "manifest.json"))
	var done := {}
	var total := 0
	var zero := 0
	for sid in m.sprites:
		if not (str(sid).begins_with("fight_vulto_") or str(sid).begins_with("ronda_vulto_")):
			continue
		var e: Dictionary = m.sprites[sid]
		var lay = e.get("layers", {})
		if not (lay is Dictionary) or not (lay.get("head") is Dictionary):
			continue
		var fw := int(e.frame_size[0])
		for cut in lay.head:
			var src: String = str(lay.head[cut]).replace("res://assets/sprites/", "")
			if done.has(src):
				continue
			var dst := src.replace(".png", "_viseira.png")
			done[src] = dst
			var im := load_png(OUT + src)
			var n := visor(im, fw)
			total += 1
			if n == 0:
				zero += 1
				CHECKS.append("viseira: nada mudou em " + src)
			F["hood:" + src] = im
			HOOD_FILES.append([src, dst, fw])
			if not NO_ASSETS:
				im.save_png(OUT + dst)
	# retrato
	var por := load_png(OUT + "ronda2a/vulto/portrait_vulto.png")
	visor(por, 32)
	save_one("portrait_vulto_viseira", "ronda2a/vulto/portrait_vulto_viseira.png", por, Vector2i.ZERO)
	CHECKS.append("viseira: %d cabeças, %d sem faixa achada" % [total, zero])

# ================================================================== prancha
func compose(m: Dictionary, sid: String, frame: int, viseira: bool, cut := "short") -> Image:
	var e: Dictionary = m.sprites[sid]
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var out: Image = L.blank(fw, fh)
	var lay: Dictionary = e.layers
	for k in lay.order:
		if not lay.has(k):
			continue
		var v = lay[k]
		var path := ""
		if v is Dictionary:
			if k == "head":
				path = str(v.get(cut, v.values()[0]))
			else:
				path = str(v.values()[0])
		else:
			path = str(v)
		if k == "front_mask":
			continue
		var rel := path.replace("res://assets/sprites/", "")
		var im: Image
		if k == "head" and viseira:
			im = F["hood:" + rel]
		else:
			im = load_png(OUT + rel)
		out.blend_rect(im, Rect2i(frame * fw, 0, fw, fh), Vector2i.ZERO)
	return out

func shelf(items: Array) -> Image:
	var im: Image = L.blank(320, 56)
	im.fill(L.col("d1"))
	L.R(im, 0, 0, 320, 1, "d2")
	L.text(im, "TROFÉUS", 6, 6, "y1")
	for i in 3:
		var nx := 70 + i * 76
		L.R(im, nx, 9, 64, 38, "ink")
		L.R(im, nx, 9, 64, 1, "d2")
		if i < items.size() and items[i] != null:
			var t: Image = items[i]
			im.blend_rect(t, Rect2i(0, 0, 44, 30), Vector2i(nx + 10, 9 + 7))
	return im

func mockup() -> void:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "manifest.json"))
	var W := 1320
	var H := 1500
	var board: Image = L.blank(W, H)
	L.R(board, 0, 0, W, H, "d1")
	label(board, "FASE 8B4 - PRÊMIOS DO CAMPEÃO DO RINGUE DA LUA (O AÇOUGUEIRO). PLACEHOLDER POR CÓDIGO (tools/art/make_arte_fase8b4.gd). SEM SANGUE NOS PRÊMIOS.", 8, 6, "y1")
	# 1. prateleira 1x e 3x
	var y := 24
	label(board, "1. PRATELEIRA DO ESCONDERIJO (NICHO 64X38): APAGÃO RARO / %s (NORMAL) / %s (RARO, TROCA O NORMAL)" % [TXT_NORMAL, TXT_RARE], 8, y, "cream")
	var apr := load_png(OUT + "ronda2a/trophy/trophy_apagao_rare.png")
	var sh := shelf([apr, F["trophy_ringue_gancho"], F["trophy_ringue_corrente"]])
	board.blend_rect(sh, Rect2i(0, 0, 320, 56), Vector2i(8, y + 14))
	put_k(board, sh, 340, y + 14, 3)
	y += 14 + 168 + 10
	label(board, "AMPLIADO 6X: GANCHO (AÇO COM GEADA, TÁBUA DE CORTE) / CORRENTE (OURO POLIDO, CORRENTE ENROLADA NO BALCÃO)", 8, y, "cream")
	var z1: Image = L.blank(44, 30); z1.fill(L.col("ink")); z1.blend_rect(F["trophy_ringue_gancho"], Rect2i(0, 0, 44, 30), Vector2i.ZERO)
	var z2: Image = L.blank(44, 30); z2.fill(L.col("ink")); z2.blend_rect(F["trophy_ringue_corrente"], Rect2i(0, 0, 44, 30), Vector2i.ZERO)
	put_k(board, z1, 8, y + 14, 6)
	put_k(board, z2, 8 + 280, y + 14, 6)
	# 2. vaga do campeão
	var bx := 590
	label(board, "2. A CHAVE COM O CAMPEÃO VENCIDO (2X): RETRATO DO ARTISTA + FITA %s" % TXT_CHAMP, bx, y, "cream")
	var br := load_png(OUT + "ringue/ui_ringue_bracket.png")
	var slots := [Vector2i(22, 98), Vector2i(132, 62), Vector2i(242, 26)]
	var won := load_png(OUT + "ringue/ui_ringue_slot_won.png")
	var ids := ["opp_ringue_lobo", "opp_ringue_vampiro", "opp_ringue_campeao"]
	for i in 3:
		var pp := OUT + "opponents/portrait_%s.png" % ids[i]
		var por: Image
		if FileAccess.file_exists(pp):
			por = load_png(pp)
		else:
			por = load_png(OUT + "ringue/ui_ringue_slot_mystery.png")
			L.R(por, 0, 0, 32, 32, "g0"); L.ellipse(por, 16.5, 30, 12, 9, "g1"); L.ellipse(por, 16.5, 15, 6, 7, "g1")
			L.text_center(por, "DUBLÊ", 16, 2, "white")
		br.blend_rect(por, Rect2i(0, 0, 32, 32), slots[i] + Vector2i(2, 2))
		if i < 2:
			br.blend_rect(won, Rect2i(0, 0, 48, 36), slots[i] - Vector2i(6, 0))
		else:
			br.blend_rect(F["ui_ringue_slot_champ"], Rect2i(0, 0, 48, 36), slots[i] - Vector2i(6, 0))
	put_k(board, br, bx, y + 14, 2)
	put_k(board, F["ui_ringue_slot_champ"], 8, y + 14 + 192, 3)
	label(board, "FITA CAMPEÃO (3X)", 170, y + 14 + 240, "g3")
	y += 14 + 330
	# 3. parede do menu
	label(board, "3. PAREDE DO MENU (1X, TODAS AS CAMADAS + O MARCO NOVO EM %s, ESPELHO DO CARTAZ DO APAGÃO) E O CARTAZ EM 4X" % str(POSTER_POS), 8, y, "cream")
	var wall := parede_menu()
	board.blend_rect(wall, Rect2i(0, 0, 640, 360), Vector2i(8, y + 14))
	L.R(board, 8 + POSTER_POS.x - 2, y + 14 + POSTER_POS.y - 2, 61, 1, "y1")
	put_k(board, F["menu_item_ringue"], 664, y + 14, 4)
	put_k(board, load_png(OUT + "menu/menu_item_apagao.png"), 664 + 240, y + 14, 4)
	label(board, "O DO APAGÃO (A MESMA FAMÍLIA)", 664 + 240, y + 300, "g3")
	y += 14 + 368
	# 4. viseira
	label(board, "4. %s (PRÊMIO RARO, SÓ VISUAL): NORMAL / VISEIRA, NA LUTA (IDLE E JAB, 3X) E NA RONDA (TELHADO E SUSTO, 3X). RETRATO 4X." % TXT_HOOD, 8, y, "cream")
	var arena := load_png(OUT + "ringue/arena_ringue_bg.png")
	var x := 8
	for spec in [["fight_vulto_idle", 0], ["fight_vulto_jab", 2]]:
		for vis in [false, true]:
			var cell: Image = arena.get_region(Rect2i(240, 214, 112, 104))
			var fr := compose(m, spec[0], spec[1], vis)
			cell.blend_rect(fr, Rect2i(0, 0, 112, 104), Vector2i.ZERO)
			put_k(board, cell.get_region(Rect2i(28, 8, 64, 92)), x, y + 14, 3)
			x += 196
	var rbg := load_png(OUT + "minigame/ronda_bg.png")
	var y2 := y + 14 + 290
	x = 8
	for spec in [["ronda_vulto_roof", 0], ["ronda_vulto_scare", 5]]:
		for vis in [false, true]:
			var cell: Image = rbg.get_region(Rect2i(500, 20, 96, 100))
			var fr := compose(m, spec[0], spec[1], vis)
			cell.blend_rect(fr, Rect2i(0, 0, 96, 100), Vector2i.ZERO)
			put_k(board, cell.get_region(Rect2i(20, 20, 64, 80)), x, y2, 3)
			x += 196
	put_k(board, load_png(OUT + "ronda2a/vulto/portrait_vulto.png"), 800, y + 14, 4)
	put_k(board, F["portrait_vulto_viseira"], 940, y + 14, 4)
	# 1x de verdade, lado a lado
	label(board, "1X:", 800, y + 160, "g3")
	var c1: Image = arena.get_region(Rect2i(240, 214, 112, 104))
	c1.blend_rect(compose(m, "fight_vulto_idle", 0, false), Rect2i(0, 0, 112, 104), Vector2i.ZERO)
	board.blend_rect(c1, Rect2i(0, 0, 112, 104), Vector2i(800, y + 172))
	var c2: Image = arena.get_region(Rect2i(240, 214, 112, 104))
	c2.blend_rect(compose(m, "fight_vulto_idle", 0, true), Rect2i(0, 0, 112, 104), Vector2i.ZERO)
	board.blend_rect(c2, Rect2i(0, 0, 112, 104), Vector2i(920, y + 172))
	var c3: Image = rbg.get_region(Rect2i(500, 20, 96, 100))
	c3.blend_rect(compose(m, "ronda_vulto_roof", 0, false), Rect2i(0, 0, 96, 100), Vector2i.ZERO)
	board.blend_rect(c3, Rect2i(0, 0, 96, 100), Vector2i(1040, y + 172))
	var c4: Image = rbg.get_region(Rect2i(500, 20, 96, 100))
	c4.blend_rect(compose(m, "ronda_vulto_roof", 0, true), Rect2i(0, 0, 96, 100), Vector2i.ZERO)
	board.blend_rect(c4, Rect2i(0, 0, 96, 100), Vector2i(1150, y + 172))
	board.save_png(MOCK + "fase8b4_premios.png")
