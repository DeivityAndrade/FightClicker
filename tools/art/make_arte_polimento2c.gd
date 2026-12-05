extends SceneTree
## Polimento 2c (Diretor de Arte, skill padrao-personagem para a gente): DEMONSTRAÇÃO NA PRAÇA. PLACEHOLDER gerado por código.
## Rodar headless de uma pasta com project.godot vazio e APPDATA temporário (nunca no projeto):
##   python tools/art/poses_p2c.py
##   FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=<repo>/tools/art/golpes_p2c.json godot --headless --path <tmp> \
##       --script <repo>/tools/art/make_golpes_jogador.gd -- <tmp>/out_j
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_polimento2c.gd -- <tmp>/out_j <tmp>/out
##   python tools/art/manifest_p2c.py <tmp>/out_j <tmp>/out      (copia as folhas do lutador e registra tudo no manifest)
## Grava no projeto (pasta do próprio script/../..):
##   assets/sprites/minigame/demo_bg.png                         praça de dia, 640x360 (mesmo tamanho do flyers_bg)
##   assets/sprites/minigame/demo_pile_<mat>_<n>.png             pilha parada (mat = plank|tile|brick, n = 1..3), 64x48
##   assets/sprites/minigame/demo_pile_<mat>_<n>_rise.png        a pilha nova entra (3 quadros)
##   assets/sprites/minigame/demo_pile_<mat>_<n>_break.png       quebrando (3 quadros: impacto, V, no chão)
##   assets/sprites/minigame/demo_crowd_<tipo>_<acao>.png        público 48x76 (7 tipos x watch|clap|ooh|film)
##   assets/sprites/minigame/demo_crowd_vulto_idle.png           o vulto de capuz (48x76)
##   assets/sprites/ui/icon_demo_16.png
##   docs/arte/mockups/polimento2c_*.png                          mockup da tela e pranchas de conferência
## Grava em <out>: p2c_sprites.json (entradas do manifest) e p2c_layout.json (minigame_layout.demo). O lutador é
## do make_golpes_jogador.gd (lido de <out_j> só para o mockup e as pranchas).

var ROOT := ""
var ASSETS := ""
var MOCK := ""
var L
var P
var D: Dictionary
var OUTJ := ""
var OUT := ""
var report: Array = []
var entradas := {}

# ------------------------------------------------------------------ contrato da tela (1x). Vai para o manifest (minigame_layout.demo).
const HUD_H := 40
const FIGHTER := Vector2i(262, 318)          # pivô (pés) do lutador, quadro 72x88 pivô (24,83)
const PILE_OFS := Vector2i(19, 3)             # pivô da pilha = lutador + isto (tools/art/poses_p2c.py usa o mesmo)
const PILE_FW := 64
const PILE_FH := 48
const PILE_PIV := Vector2i(32, 44)            # chão no meio da pilha
const BAR := Rect2i(314, 150, 26, 168)        # barra de força (sugestão: do UI/UX)
const CROWD_FW := 48
const CROWD_FH := 76
const CROWD_PIV := Vector2i(24, 71)
## vagas do público (pés), quem vira (espelha a folha) e o tipo. Ordem de desenho = y dos pés.
const SLOTS := [
	{"id": "l1", "feet": [110, 298], "flip": false, "tipo": "trabalhador"},
	{"id": "l2", "feet": [164, 281], "flip": false, "tipo": "senhora"},
	{"id": "l3", "feet": [220, 266], "flip": false, "tipo": "menino"},
	{"id": "c1", "feet": [362, 256], "flip": true, "tipo": "estudante"},   # P2c ajuste: era 254; 256 > 255 do vulto (ele fica atrás de todos)
	{"id": "r3", "feet": [430, 266], "flip": true, "tipo": "moca"},       # P2c ajuste: r3 e r2 ombro a ombro (20 px), a "parede"
	{"id": "r2", "feet": [450, 274], "flip": true, "tipo": "tiozinho"},   # que esconde o vulto (eram 410,264 e 464,280)
	{"id": "r1", "feet": [520, 298], "flip": true, "tipo": "rapaz"},
]
## o vulto: atrás da moça (r3) e do tiozinho (r2), entre as cabeças dos dois; só o capuz e a linha dos ombros aparecem.
## x 440 = 106 px da borda direita da barra (334). Pés 11 px atrás da moça; capuz ~5 px acima das cabeças vizinhas.
## (antes: 384,246, de corpo inteiro, colado na barra)
const VULTO_FEET := Vector2i(440, 255)
const POSTS := [182, 458]
const BANNER := Rect2i(236, 92, 168, 26)
const TIPOS := ["estudante", "senhora", "trabalhador", "moca", "menino", "tiozinho", "rapaz"]
const ACOES := ["watch", "clap", "ooh", "film"]
const MATS := ["plank", "tile", "brick"]

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUTJ = args[0].trim_suffix("/") + "/"
	OUT = args[1].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	ROOT = base.get_base_dir().get_base_dir() + "/"
	ASSETS = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(OUT)
	DirAccess.make_dir_recursive_absolute(ASSETS + "minigame")
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	D = JSON.parse_string(FileAccess.get_file_as_string(base + "/golpes_p2c.json"))
	var bg := demo_bg()
	bg.save_png(ASSETS + "minigame/demo_bg.png")
	reg("demo_bg", "minigame/demo_bg.png", 640, 360, 1, 0.0, [0, 0], {"pos": [0, 0], "layer": "fundo", "z": -100, "note":
		"Polimento 2c: cenário da DEMONSTRAÇÃO, a praça do bairro de dia. Céu, prédios baixos e copas lá atrás, mureta com canteiro, "
		+ "calçada de placas claras em perspectiva; banco à esquerda, árvore à direita, dois postes apagados (x 182 e 458) com a faixa "
		+ "de pano RAÍZES FIGHT CLUB amarrada entre eles (236,92 168x26). Sombras no chão já pintadas nas vagas do lutador, da pilha e "
		+ "do público (minigame_layout.demo). y 0..39 = céu liso para o HUD. Luz do sol da esquerda, de cima."})
	var piles := gera_pilhas()
	var icon := icon_demo()
	icon.save_png(ASSETS + "ui/icon_demo_16.png")
	reg("icon_demo_16", "ui/icon_demo_16.png", 16, 16, 1, 0.0, [0, 0], {"note":
		"Polimento 2c: DEMONSTRAÇÃO (tábua partida em duas com o traço do impacto): balão do convite (à esquerda do IR), tela "
		+ "de prêmio, título. Mesmo molde do icon_spar_16."})
	var crowd := gera_publico()
	var lut := carrega_lutador()
	mockup(bg, piles, crowd, lut, icon)
	prancha_pilhas(piles)
	prancha_lutador(bg, piles, lut)
	prancha_publico(bg, crowd)
	prancha_vulto(bg, piles, crowd, lut)
	if args.size() > 2:
		prancha_arvore(load_img(args[2]), bg)
	var f := FileAccess.open(OUT + "p2c_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entradas, "\t"))
	f.close()
	var f2 := FileAccess.open(OUT + "p2c_layout.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(layout(), "\t"))
	f2.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("p2c: %d entradas" % entradas.size())
	quit()

func reg(id: String, rel: String, fw: int, fh: int, frames: int, fps: float, piv: Array, extra := {}) -> void:
	var e := {"file": "res://assets/sprites/" + rel, "frame_size": [fw, fh], "frames": frames, "fps": fps, "pivot": piv}
	e.merge(extra, true)
	entradas[id] = e

# ------------------------------------------------------------------ utilidades
func strip(frames: Array) -> Image:
	var f0: Image = frames[0]
	var out: Image = L.blank(f0.get_width() * frames.size(), f0.get_height())
	for i in frames.size():
		out.blit_rect(frames[i], Rect2i(Vector2i.ZERO, f0.get_size()), Vector2i(i * f0.get_width(), 0))
	return out

func scaled(img: Image, k: int) -> Image:
	var o: Image = img.duplicate()
	o.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return o

func hash01(x: int, y: int, s := 0) -> float:
	var h := int(x * 73856093) ^ int(y * 19349663) ^ int(s * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	return float((h >> 8) & 0xFFFF) / 65535.0

func load_img(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func frames_of(path: String, fw: int) -> Array:
	var s := load_img(path)
	var out := []
	for i in s.get_width() / fw:
		out.append(s.get_region(Rect2i(i * fw, 0, fw, s.get_height())))
	return out

func put_at(dst: Image, src: Image, feet: Vector2i, piv: Vector2i, flip := false) -> void:
	var im := src
	var px := piv.x
	if flip:
		im = src.duplicate()
		im.flip_x()
		px = src.get_width() - 1 - piv.x
	L.blit(dst, im, feet.x - px, feet.y - piv.y)

## Contorno ink em volta da silhueta (só onde é transparente).
func outline(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var src: Image = img.duplicate()
	var ink: Color = L.col("ink")
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and src.get_pixel(q.x, q.y).a > 0.0:
					img.set_pixel(x, y, ink)
					break

## Sombra no chão: um passo mais escuro, miolo cheio e borda em dither.
func sombra(img: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var nx := (x + 0.5 - cx) / rx
			var ny := (y + 0.5 - cy) / ry
			var d := nx * nx + ny * ny
			if d <= 0.55 or (d <= 1.0 and (x + y) % 2 == 0):
				img.set_pixel(x, y, L.shade(img.get_pixel(x, y), -1))

# ================================================================== CENÁRIO: a praça de dia
const HORIZ := 100.0      # fuga das juntas da calçada (320, HORIZ)

func px_persp(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * (y - HORIZ) / (360.0 - HORIZ)

func demo_bg() -> Image:
	var img: Image = L.blank(640, 360)
	# céu: azul claro, clareando perto dos prédios (dither só na troca de faixa)
	for y in 150:
		for x in 640:
			var t := clampf(float(y - 92) / 26.0, 0.0, 1.0)
			img.set_pixel(x, y, L.col("white") if t > (L.BAYER[y % 4][x % 4] + 0.5) / 16.0 else L.col("b3"))
	nuvem(img, 112, 62, 1)
	nuvem(img, 520, 52, 2)
	nuvem(img, 330, 74, 3)
	# prédios baixos do outro lado da praça (fachadas lisas, janelas, caixa-d'água)
	var x := -6
	var i := 0
	var cores := ["cream", "g3", "br3", "st3", "y1", "b2", "cream", "g3"]
	while x < 646:
		var w := 44 + int(hash01(i, 3, 4) * 46)
		var h := 26 + int(hash01(i, 5, 4) * 34)
		var top := 150 - h
		var c: String = cores[i % cores.size()]
		L.R(img, x, top, w, h, "ink")
		L.R(img, x + 1, top + 1, w - 2, h - 1, c)
		L.R(img, x + 1, top + 1, w - 2, 1, L.shade(L.col(c), 1))
		L.R(img, x + w - 3, top + 2, 2, h - 2, L.shade(L.col(c), -1))   # sol da esquerda: lado direito na sombra
		for wy in range(top + 6, 146, 9):
			for wx in range(x + 5, x + w - 7, 9):
				L.R(img, wx, wy, 4, 5, "b1")
				L.R(img, wx, wy, 4, 1, "b0")
				L.P(img, wx + 3, wy + 1, "b2")
		if hash01(i, 9, 4) > 0.6:
			L.R(img, x + w / 2 - 4, top - 7, 9, 7, "ink")
			L.R(img, x + w / 2 - 3, top - 6, 7, 6, "st2")
			L.R(img, x + w / 2 - 3, top - 6, 7, 1, "st3")
		x += w + 2
		i += 1
	# copas das árvores da praça (fileira do fundo)
	# cada árvore com altura, largura e número de tufos próprios; a mesma luz (de cima, da esquerda) da árvore grande
	for k in 16:
		var cx := -6 + k * 42 + int(hash01(k, 1, 7) * 16)
		var hgt := 26 + int(hash01(k, 2, 7) * 20)
		var wid := 15 + int(hash01(k, 3, 7) * 15)
		var by := 150
		L.R(img, cx - 2, by - hgt / 2 - 2, 4, hgt / 2 + 2, "ink")
		L.R(img, cx - 1, by - hgt / 2 - 2, 2, hgt / 2 + 2, "br1")
		L.P(img, cx - 1, by - hgt / 2 + 3, "br2")
		var cl := []
		var n := 4 + int(hash01(k, 4, 7) * 3)
		for j in n:
			var ox := (hash01(j, k, 81) - 0.5) * wid * 1.3
			var oy := (hash01(j, k, 82) - 0.5) * hgt * 0.45
			var r := wid * 0.40 + hash01(j, k, 83) * wid * 0.25
			cl.append([cx + ox, by - 10 - hgt * 0.5 + oy, r, 0.55 if j < n / 2 else 0.0])
		folhagem(img, cl, [], 100 + k, 0.06)
	# canteiro e mureta no fundo da calçada
	L.R(img, 0, 150, 640, 16, "gr1")
	for xx in 640:
		if (xx * 7) % 5 == 0:
			L.P(img, xx, 150, "gr2")
		if (xx * 3) % 7 == 0:
			L.P(img, xx, 151, "gr2")
	for k in 22:   # flores miúdas
		var fx := int(hash01(k, 4, 9) * 636)
		var fy := 153 + int(hash01(k, 5, 9) * 9)
		L.P(img, fx, fy, ["y1", "r3", "white", "p2"][k % 4])
	L.R(img, 0, 166, 640, 2, "white")
	L.R(img, 0, 168, 640, 4, "g3")
	L.R(img, 0, 172, 640, 1, "g1")
	# calçada: placas claras em perspectiva (juntas g3), uma faixa de placas escuras no meio da praça
	for y in range(173, 360):
		for xx in 640:
			img.set_pixel(xx, y, L.col("cream"))
	var yy := 173.0
	var passo := 6.0
	while yy < 360.0:
		L.R(img, 0, int(yy), 640, 1, "g3")
		passo *= 1.16
		yy += passo
	for xb in range(-1600, 2300, 40):
		for y in range(173, 360):
			var xp := int(round(px_persp(float(xb), float(y))))
			if xp >= 0 and xp < 640:
				img.set_pixel(xp, y, L.col("g3"))
	for y in range(201, 223):   # faixa de placas cinza no meio da praça (desenho de piso próprio)
		for xx in 640:
			img.set_pixel(xx, y, L.col("g2") if img.get_pixel(xx, y) == L.col("g3") else L.col("g3"))
	L.R(img, 0, 200, 640, 1, "g2")
	L.R(img, 0, 223, 640, 1, "g2")
	# banco (esquerda), árvore (direita), postes apagados com a faixa
	banco(img, 18, 252)
	arvore(img, 606, 270)
	for pxx in POSTS:
		poste(img, pxx, 252)
	faixa(img)
	lixeira(img, 560, 300)
	# sombras no chão das vagas (o sol vem da esquerda: a sombra puxa 2 px para a direita)
	sombra(img, FIGHTER.x + 2, FIGHTER.y, 14, 3)
	sombra(img, FIGHTER.x + PILE_OFS.x + 2, FIGHTER.y + PILE_OFS.y, 22, 3)
	for s in SLOTS:
		var ft: Array = s.feet
		var r := 8.0 if s.tipo == "menino" else 10.0
		sombra(img, float(ft[0]) + 2, float(ft[1]), r, 2.5)
	return img

func nuvem(img: Image, cx: int, cy: int, s: int) -> void:
	for k in 5:
		var ox := int((hash01(k, s, 11) - 0.5) * 40)
		var oy := int((hash01(k, s, 12) - 0.5) * 6)
		L.ellipse(img, cx + ox, cy + oy, 12 + int(hash01(k, s, 13) * 8), 5 + int(hash01(k, s, 14) * 3), "white")
	for xx in range(cx - 34, cx + 35):
		for y in range(cy + 2, cy + 9):
			if xx >= 0 and xx < 640 and img.get_pixel(xx, y) == L.col("white") and img.get_pixel(xx, mini(y + 1, 359)) != L.col("white"):
				img.set_pixel(xx, y, L.col("cream"))

## ---------------------------------------------------------------- folhagem por tufos (P2c, pedido do dono: "a árvore tá bem ruim")
## Cada tufo é um círculo de borda irregular (raio sorteado por fatia de ângulo + dentes de folha na beira), iluminado de
## cima-esquerda (gr3 -> gr2 -> gr1 -> gr0 embaixo e dentro), com textura de tufinhos 2x2. "fundo" (0..1) escurece os tufos
## de trás: a copa ganha volume. Buracos mostram o que está atrás (céu, prédios, galhos) e têm a beira de folha escura (gr0).
## O contorno ink fica só na silhueta de fora (flood fill), nunca dentro da copa.
const LUZ := Vector2(-0.55, -0.83)
const FOLHA := ["gr3", "gr2", "gr1", "gr0"]

func folhagem(img: Image, clusters: Array, buracos: Array, seed: int, escurece := 0.0) -> void:
	var x0 := 99999
	var y0 := 99999
	var x1 := -99999
	var y1 := -99999
	for c in clusters:
		x0 = mini(x0, int(float(c[0]) - float(c[2]) * 1.3) - 3)
		y0 = mini(y0, int(float(c[1]) - float(c[2]) * 1.3) - 3)
		x1 = maxi(x1, int(float(c[0]) + float(c[2]) * 1.3) + 3)
		y1 = maxi(y1, int(float(c[1]) + float(c[2]) * 1.3) + 3)
	var w := x1 - x0 + 1
	var h := y1 - y0 + 1
	var lay: Image = L.blank(w, h)
	for c in clusters:
		var cx := float(c[0])
		var cy := float(c[1])
		var r := float(c[2])
		var fundo := float(c[3])
		var cid := int(cx) * 7 + int(cy) * 13
		for y in range(int(cy - r * 1.3), int(cy + r * 1.3) + 1):
			for x in range(int(cx - r * 1.3), int(cx + r * 1.3) + 1):
				var d := Vector2(x + 0.5 - cx, (y + 0.5 - cy) * 1.12)
				var ang := atan2(d.y, d.x)
				var fat := posmod(int(floor((ang + PI) / TAU * 11.0)), 11)
				var rr := r * (0.84 + 0.26 * hash01(fat, cid, seed))
				var dist := d.length()
				if dist > rr:
					continue
				if dist > rr - 1.7 and hash01(x, y, seed + 3) > 0.5:
					continue     # dentes de folha na beira
				var nv := d / maxf(rr, 1.0)
				var t := 0.42 - 0.5 * nv.dot(LUZ)
				t += fundo * 0.32 + escurece
				t += (hash01(x / 2, y / 2, seed + 5) - 0.5) * 0.3     # tufinhos
				var bq: float = (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0
				var idx := clampi(int(floor(t * 3.3 + (bq - 0.5) * 0.7)), 0, 3)
				lay.set_pixel(x - x0, y - y0, L.col(FOLHA[idx]))
	for bq in buracos:
		for y in range(int(bq[1] - bq[3]) - 1, int(bq[1] + bq[3]) + 2):
			for x in range(int(bq[0] - bq[2]) - 1, int(bq[0] + bq[2]) + 2):
				var nx := (x + 0.5 - float(bq[0])) / float(bq[2])
				var ny := (y + 0.5 - float(bq[1])) / float(bq[3])
				if nx * nx + ny * ny <= 1.0 and x - x0 >= 0 and y - y0 >= 0 and x - x0 < w and y - y0 < h:
					lay.set_pixel(x - x0, y - y0, Color(0, 0, 0, 0))
	# fora x buraco: flood fill do transparente a partir da borda da camada
	var fora := PackedByteArray()
	fora.resize(w * h)
	var pilha_ff: Array = [Vector2i(0, 0)]
	fora[0] = 1
	while not pilha_ff.is_empty():
		var q: Vector2i = pilha_ff.pop_back()
		for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = q + dd
			if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h or fora[n.y * w + n.x] == 1:
				continue
			if lay.get_pixel(n.x, n.y).a > 0.0:
				continue
			fora[n.y * w + n.x] = 1
			pilha_ff.append(n)
	var src: Image = lay.duplicate()
	var ink: Color = L.col("ink")
	var g0c: Color = L.col("gr0")
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(x, y) + dd
				if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h or src.get_pixel(n.x, n.y).a == 0.0:
					continue
				if fora[y * w + x] == 1:
					lay.set_pixel(x, y, ink)            # silhueta
				else:
					lay.set_pixel(n.x, n.y, g0c)        # beira do buraco: folha na sombra (o buraco não encolhe)
	L.blit(img, lay, x0, y0)

## Galho: traço que afina de a até b, com contorno ink e luz em cima (br2).
func galho(img: Image, a: Vector2, b: Vector2, w0: float, w1: float) -> void:
	var n := int((b - a).length()) + 1
	for passo_c in 2:
		for k in n + 1:
			var t := float(k) / float(n)
			var p := a.lerp(b, t)
			var r := lerpf(w0, w1, t) + (1.0 if passo_c == 0 else 0.0)
			for y in range(int(p.y - r), int(p.y + r) + 1):
				for x in range(int(p.x - r), int(p.x + r) + 1):
					if Vector2(x + 0.5 - p.x, y + 0.5 - p.y).length() <= r:
						var c := "ink" if passo_c == 0 else ("br2" if y + 0.5 < p.y - r * 0.3 else "br1")
						L.P(img, x, y, c)

## Tronco: mais grosso embaixo, levemente torto, casca em riscos verticais (br0), luz à esquerda, raiz alargando no chão.
func tronco(img: Image, x: int, base: int, top_y: int) -> void:
	for y in range(top_y, base + 1):
		var t := float(y - top_y) / float(base - top_y)
		var cxf := float(x) + sin(t * 2.4 + 0.6) * 3.0
		var half := lerpf(3.6, 5.6, t)
		if t > 0.86:
			half += pow((t - 0.86) / 0.14, 2.0) * 8.0
		var a := int(round(cxf)) - int(round(half))      # centro e meia-largura arredondados à parte: o contorno não serrilha
		var b := int(round(cxf)) + int(round(half))
		L.R(img, a - 1, y, b - a + 3, 1, "ink")
		for xx in range(a, b + 1):
			var u := float(xx - a) / maxf(float(b - a), 1.0)
			var c := "br1"
			if u < 0.3:
				c = "br2"
			if u < 0.14 and y % 3 != 0:
				c = "br3"
			if u > 0.74:
				c = "br0"
			if u > 0.16 and u < 0.8 and int(hash01(xx, y / 4, 71) * 5) == 0:
				c = "br0"     # riscos da casca
			L.P(img, xx, y, c)
	# nó na casca e as raízes (línguas que entram no canteiro)
	var ky := top_y + (base - top_y) * 45 / 100
	L.R(img, x - 1, ky, 3, 2, "br0")
	L.P(img, x - 1, ky - 1, "br2")
	for rx in [-11, -6, 6, 11]:
		L.R(img, x + rx - 1, base - 1, 3, 2, "ink")
		L.P(img, x + rx, base - 1, "br1")

func banco(img: Image, x: int, base: int) -> void:
	# banco de praça: ripas de madeira, pé de ferro; encosto
	for k in 2:
		L.R(img, x + 4 + k * 50, base - 12, 3, 12, "d1")
	L.R(img, x - 1, base - 15, 62, 6, "ink")
	L.R(img, x, base - 14, 60, 2, "br3")
	L.R(img, x, base - 12, 60, 2, "br2")
	L.R(img, x - 1, base - 31, 62, 12, "ink")
	L.R(img, x, base - 30, 60, 4, "br3")
	L.R(img, x, base - 25, 60, 4, "br2")
	L.R(img, x, base - 30, 60, 1, "y0")
	for k in 2:
		L.R(img, x + 4 + k * 50, base - 20, 3, 6, "d1")
	sombra(img, x + 32, base + 1, 32, 2)

func arvore(img: Image, x: int, base: int) -> void:
	# sombra da copa no chão, com manchas de luz (a copa tem buracos), puxada para a direita (sol da esquerda)
	for y in range(base - 4, base + 10):
		for xx in range(x - 56, mini(x + 72, 640)):
			var nx := (xx + 0.5 - float(x + 8)) / 60.0
			var ny := (y + 0.5 - float(base + 3)) / 7.0
			var d := nx * nx + ny * ny
			if d > 1.0 or hash01(xx / 3, y / 2, 77) > 0.86:
				continue
			if d <= 0.6 or (xx + y) % 2 == 0:
				img.set_pixel(xx, y, L.shade(img.get_pixel(xx, y), -1))
	L.R(img, x - 16, base - 1, 33, 3, "g2")   # gola do canteiro
	L.R(img, x - 16, base - 1, 33, 1, "g3")
	L.R(img, x - 13, base - 2, 27, 1, "br0")  # terra
	var dy := 22    # a copa desce: menos tronco pelado, ainda acima das cabeças do público e da lixeira
	tronco(img, x, base, 118 + dy)
	# galhos que aparecem entre as folhas (desenhados antes da copa)
	galho(img, Vector2(x - 1, 124 + dy), Vector2(x - 24, 100 + dy), 2.6, 1.2)
	galho(img, Vector2(x + 2, 122 + dy), Vector2(x + 22, 96 + dy), 2.4, 1.1)
	galho(img, Vector2(x, 124 + dy), Vector2(x - 4, 82 + dy), 2.8, 1.2)
	galho(img, Vector2(x - 12, 112 + dy), Vector2(x - 36, 118 + dy), 1.6, 0.8)
	var cl := [
		[x + 6, 70 + dy, 20, 1.0], [x - 30, 84 + dy, 18, 1.0], [x + 28, 92 + dy, 18, 1.0], [x - 16, 56 + dy, 15, 1.0], [x + 26, 60 + dy, 14, 1.0],
		[x - 46, 108 + dy, 16, 0.55], [x - 6, 96 + dy, 21, 0.55], [x + 22, 120 + dy, 17, 0.55], [x - 22, 124 + dy, 15, 0.55], [x + 34, 76 + dy, 13, 0.55],
		[x - 8, 70 + dy, 16, 0.0], [x - 36, 96 + dy, 14, 0.0], [x + 12, 102 + dy, 16, 0.0], [x - 56, 124 + dy, 11, 0.0], [x - 2, 132 + dy, 13, 0.0],
		[x + 30, 106 + dy, 11, 0.0], [x - 26, 66 + dy, 11, 0.0],
	]
	var bur := [[x - 16, 106 + dy, 3, 2], [x + 16, 86 + dy, 2, 2], [x - 34, 116 + dy, 2, 2], [x, 116 + dy, 3, 2], [x - 6, 84 + dy, 2, 1], [x + 24, 132 + dy, 2, 2]]
	folhagem(img, cl, bur, 91)

func poste(img: Image, x: int, base: int) -> void:
	# poste de praça de ferro (verde escuro) com luminária de vidro apagada (de dia)
	L.R(img, x - 3, 60, 7, base - 60, "ink")
	L.R(img, x - 2, 60, 5, base - 60, "gr0")
	L.R(img, x - 2, 60, 1, base - 60, "gr1")
	L.R(img, x - 5, base - 8, 11, 8, "ink")
	L.R(img, x - 4, base - 7, 9, 7, "gr0")
	L.R(img, x - 4, base - 7, 9, 1, "gr1")
	L.R(img, x - 7, 44, 15, 16, "ink")       # luminária
	L.R(img, x - 6, 46, 13, 13, "g3")
	L.R(img, x - 6, 46, 4, 13, "white")
	L.R(img, x - 6, 52, 13, 1, "g2")
	L.R(img, x - 8, 41, 17, 4, "ink")
	L.R(img, x - 7, 42, 15, 2, "gr0")
	L.R(img, x - 1, 36, 3, 6, "ink")
	L.P(img, x, 37, "gr1")
	sombra(img, x + 6, base + 1, 9, 2)

func faixa(img: Image) -> void:
	var r := BANNER
	# cordas dos postes até as pontas da faixa (barriga de 2 px)
	for k in 2:
		var x0: int = POSTS[0] + 3 if k == 0 else r.end.x
		var x1: int = r.position.x if k == 0 else POSTS[1] - 3
		for xx in range(x0, x1 + 1):
			var t := float(xx - x0) / float(maxi(x1 - x0, 1))
			var yy := 86 + int(round(sin(t * PI) * 2.0)) + (r.position.y + 2 - 86) * (t if k == 0 else 1.0 - t)
			L.P(img, xx, int(yy), "br1")
	# pano azul da escola, levemente ondulado (dobras em dither)
	L.R(img, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	L.R(img, r.position.x, r.position.y, r.size.x, r.size.y, "b1")
	L.R(img, r.position.x, r.position.y, r.size.x, 1, "b2")
	L.R(img, r.position.x, r.end.y - 2, r.size.x, 2, "b0")
	for k in [30, 62, 104, 140]:
		L.dither(img, r.position.x + k, r.position.y + 2, 2, r.size.y - 4, "b0")
	var sym := Image.load_from_file(ASSETS + "ui/school_symbol_16.png")
	if sym != null:
		sym.convert(Image.FORMAT_RGBA8)
		L.R(img, r.position.x + 3, r.position.y + 3, 20, 20, "ink")     # selo creme costurado no pano (o R azul lê em cima dele)
		L.R(img, r.position.x + 4, r.position.y + 4, 18, 18, "cream")
		L.blit(img, sym, r.position.x + 5, r.position.y + 5)
	var cx := r.position.x + 24 + (r.size.x - 26) / 2
	L.text_center(img, "RAÍZES FIGHT CLUB", cx, r.position.y + 4, "white", 1, "b0")
	L.text_center(img, "AULA GRÁTIS", cx, r.position.y + 14, "y1", 1, "b0")
	# nós nas pontas
	for xx in [r.position.x - 2, r.end.x + 1]:
		L.R(img, xx - 1, r.position.y, 3, 3, "br1")
		L.P(img, xx, r.position.y + 1, "br3")

func lixeira(img: Image, x: int, base: int) -> void:
	L.R(img, x - 1, base - 21, 14, 21, "ink")
	L.R(img, x, base - 20, 12, 19, "gr1")
	L.R(img, x, base - 20, 3, 19, "gr2")
	L.R(img, x - 2, base - 23, 16, 3, "ink")
	L.R(img, x - 1, base - 22, 14, 1, "gr0")
	sombra(img, x + 8, base + 1, 9, 2)

# ================================================================== A PILHA (blocos de concreto + tábua / telha / tijolo)
## Quadro 64x48, pivô (32,44) = chão no meio da pilha. Blocos: 2 de cada lado (10x7), de x -18..-9 e 8..17.
## Unidade i (0 = de baixo): 4 linhas, base na linha 29 - 5i; 1 linha de calço entre as unidades. Topo de n = 13 + 5n.
const UNIT_X0 := -18
const UNIT_X1 := 17

func unit_colors(mat: String) -> Array:
	match mat:
		"plank":
			return ["y0", "br3", "br3", "br2"]
		"tile":
			return ["y1", "r3", "r3", "r2"]     # telha de barro: laranja claro, brilho em cima
	return ["r2", "r1", "r1", "r0"]             # tijolo: vermelho escuro, furado

## Pinta uma faixa de 4 linhas entre x0 e x1 (relativos), com o topo indo de ya (em x0) a yb (em x1). Cortada sem rotação:
## colunas deslocadas (fica nítido em pixel).
func faixa_unidade(img: Image, mat: String, x0: int, x1: int, ya: float, yb: float, seed: int) -> void:
	var cs := unit_colors(mat)
	var n := absi(x1 - x0)
	var dirx := 1 if x1 >= x0 else -1
	for k in n + 1:
		var x := x0 + k * dirx
		var t := float(k) / float(maxi(n, 1))
		var yt := int(round(lerpf(ya, yb, t)))
		var gx := PILE_PIV.x + x
		var h := 4
		if mat == "tile" and (x <= UNIT_X0 + 2 or x >= UNIT_X1 - 2):
			h = 3       # a telha afina nas pontas (curva)
		for r in h:
			var c: String = cs[r if h == 4 else mini(r + 1, 3)]
			if mat == "plank" and r == 1 and int(hash01(x, seed, 31) * 7) == 0:
				c = "br2"   # veio da madeira
			if mat == "plank" and r == 2 and (x + seed) % 9 == 0:
				c = "br2"
			if mat == "brick" and r == 2 and (x - UNIT_X0) % 4 == 2:
				c = "r0"    # os furos do tijolo, em fila
			if mat == "brick" and r == 1 and hash01(x, seed, 33) > 0.8:
				c = "br1"   # grão do barro
			if mat == "tile" and r == 1 and (x + seed) % 6 == 0:
				c = "y0"    # brilho do esmalte
			L.P(img, gx, yt + r, c)
		if (x == x0 or x == x1) and mat == "brick":
			L.P(img, gx, yt + 1, "r0")     # furos do tijolo na ponta
			L.P(img, gx, yt + 2, "ink")
		if (x == x0 or x == x1) and mat == "tile":
			L.P(img, gx, yt + h - 1, "r0")  # o oco da telha visto na ponta

func blocos(img: Image) -> void:
	for side in [-1, 1]:
		var bx := PILE_PIV.x + (UNIT_X0 if side < 0 else 8)
		for k in 2:
			var by := PILE_PIV.y - 7 * (k + 1)
			L.R(img, bx, by, 10, 7, "g2")
			L.R(img, bx, by, 10, 1, "g3")
			L.R(img, bx + 9, by + 1, 1, 6, "g1")
			L.R(img, bx + 2, by + 2, 2, 3, "d2")    # os dois ocos do bloco de concreto
			L.R(img, bx + 6, by + 2, 2, 3, "d2")
			L.P(img, bx + 2, by + 2, "ink")
			L.P(img, bx + 6, by + 2, "ink")
			for q in 3:
				L.P(img, bx + 1 + int(hash01(q, k + side, 41) * 8), by + 1 + int(hash01(q, k - side, 42) * 5), "g1")
			L.R(img, bx, by + 6, 10, 1, "g1")

func calcos(img: Image, n: int, dy: int) -> void:
	for i in range(1, n):
		var y := PILE_PIV.y - 14 - 5 * i + dy
		for side in [-1, 1]:
			var x := PILE_PIV.x + (-15 if side < 0 else 11)
			L.R(img, x, y, 4, 1, "br1")

func unit_top(i: int) -> int:
	return PILE_PIV.y - 18 - 5 * i    # linha de cima da unidade i (0 = 26 no quadro)

func pilha(mat: String, n: int, dy := 0) -> Image:
	var img: Image = L.blank(PILE_FW, PILE_FH)
	blocos(img)
	for i in n:
		var yt := float(unit_top(i) + dy)
		faixa_unidade(img, mat, UNIT_X0, UNIT_X1, yt, yt, i * 7)
	calcos(img, n, dy)
	outline(img)
	return img

func pilha_entra(mat: String, n: int) -> Array:
	var out := []
	for dy in [-6, -2, 0]:
		var im := pilha(mat, n, dy)
		if dy == 0:
			for side in [-1, 1]:   # poeirinha nos blocos quando assenta
				var x := PILE_PIV.x + (-20 if side < 0 else 19)
				L.P(im, x, PILE_PIV.y - 15, "white")
				L.P(im, x + side, PILE_PIV.y - 16, "cream")
		out.append(im)
	return out

## Quebrando: 0 impacto (racha no meio, V raso, pó), 1 as metades caem em V (lascas voando), 2 no chão entre os blocos.
func pilha_quebra(mat: String, n: int) -> Array:
	var out := []
	var poeira := "r3" if mat == "brick" else "cream"
	for f in 3:
		var img: Image = L.blank(PILE_FW, PILE_FH)
		blocos(img)
		var piso := float(PILE_PIV.y - 4)      # o topo do pedaço de baixo, quando ele chega ao chão
		for i in n:
			var yt := float(unit_top(i))
			var drop: float = [2.0, 8.0, 0.0][f]
			var lift: float = [0.0, 1.0, 2.0][f]
			var gap: int = [1, 2, 2][f]
			if f == 2:
				drop = minf(piso - yt, 16.0)
			if f == 1:
				drop = minf(drop, piso - yt)
			for side in [-1, 1]:
				var xo := UNIT_X0 if side < 0 else UNIT_X1
				var xi: int = -gap if side < 0 else gap - 1
				faixa_unidade(img, mat, xo, xi, yt - lift, yt + drop, i * 7 + side)
				if mat == "plank":     # farpas na quebra (curtas, sem nada cortante)
					L.P(img, PILE_PIV.x + xi + side * -1, int(yt + drop) - 1, "y0")
			if f == 2:
				piso = yt + minf(piso - yt, 16.0) - 4.0
		if f < 2:
			calcos(img, n, 0)
		outline(img)
		# lascas e pó (depois do contorno: lascas de 1-2 px soltas)
		var topo := float(unit_top(n - 1))
		var lc: String = unit_colors(mat)[1]
		var nl := 6 if mat == "tile" else 4
		for k in nl:
			var ang := -PI * (0.15 + 0.7 * hash01(k, n, 51))
			var dist: float = [3.0, 9.0, 0.0][f] + hash01(k, n, 52) * [2.0, 6.0, 0.0][f]
			var cx: float = PILE_PIV.x + cos(ang) * dist * 1.6
			var cy: float = topo - 1 + sin(ang) * dist
			if f == 2:
				cx = PILE_PIV.x + (1 if k % 2 == 0 else -1) * (21 + int(hash01(k, n, 53) * 6))
				cy = PILE_PIV.y - 1
			L.P(img, int(cx), int(cy), lc)
			if mat != "plank" or k % 2 == 0:
				L.P(img, int(cx) + 1, int(cy), unit_colors(mat)[3])
		if f == 0:
			nuvem_po(img, PILE_PIV.x, int(topo) - 2, 3, 5, poeira, n)
			L.R(img, PILE_PIV.x - 1, int(topo) - 7, 2, 3, "white")       # o estalo (traço do impacto)
			L.P(img, PILE_PIV.x - 4, int(topo) - 5, "white")
			L.P(img, PILE_PIV.x + 3, int(topo) - 5, "white")
		elif f == 1:
			nuvem_po(img, PILE_PIV.x, int(topo) - 4, 5, 9, poeira, n + 3)
		else:
			nuvem_po(img, PILE_PIV.x, PILE_PIV.y - 3, 3, 8, poeira, n + 7)
		out.append(img)
	return out

## pó: bolinhas irregulares (não um oval chapado), miolo cheio e borda em dither
func nuvem_po(img: Image, cx: int, cy: int, k: int, spread: int, c: String, seed: int) -> void:
	for i in k:
		var ox := int((hash01(i, seed, 61) - 0.5) * spread * 2)
		var oy := int((hash01(i, seed, 62) - 0.5) * spread * 0.6)
		var r := 2.0 + hash01(i, seed, 63) * 1.5
		L.ellipse(img, cx + ox, cy + oy, r, r * 0.8, c)
		L.ellipse_dither(img, cx + ox, cy + oy, r + 1.5, r + 1.0, c, i)

func gera_pilhas() -> Dictionary:
	var d := {}
	var nome := {"plank": "TÁBUA", "tile": "TELHA (cerâmica curva)", "brick": "TIJOLO"}
	for m in MATS:
		for n in [1, 2, 3]:
			var id := "demo_pile_%s_%d" % [m, n]
			var still := pilha(m, n)
			var rise := pilha_entra(m, n)
			var brk := pilha_quebra(m, n)
			still.save_png(ASSETS + "minigame/%s.png" % id)
			strip(rise).save_png(ASSETS + "minigame/%s_rise.png" % id)
			strip(brk).save_png(ASSETS + "minigame/%s_break.png" % id)
			d[id] = still
			d[id + "_rise"] = rise
			d[id + "_break"] = brk
			var comum := "Pivô no chão, no meio da pilha (minigame_layout.demo.pile_spot). Blocos de concreto já desenhados (2 de cada lado)."
			reg(id, "minigame/%s.png" % id, PILE_FW, PILE_FH, 1, 0.0, [PILE_PIV.x, PILE_PIV.y], {"material": m, "count": n,
				"top_y": -(13 + 5 * n), "note": "Polimento 2c: pilha de %d %s nos blocos, parada (enquanto carrega e no erro: 'nem se mexeu'). %s" % [n, nome[m], comum]})
			reg(id + "_rise", "minigame/%s_rise.png" % id, PILE_FW, PILE_FH, 3, 12.0, [PILE_PIV.x, PILE_PIV.y], {"loop": false,
				"note": "Polimento 2c: a pilha nova ENTRA (0 a 6 px acima, 1 a 2 px, 2 assentada com poeirinha nos blocos). Depois fica a folha parada. %s" % comum})
			reg(id + "_break", "minigame/%s_break.png" % id, PILE_FW, PILE_FH, 3, 10.0, [PILE_PIV.x, PILE_PIV.y], {"loop": false,
				"frames_note": "0 impacto (racha, V raso, estalo e pó), 1 as metades caem em V com lascas, 2 no chão entre os blocos (segurar até a pilha nova).",
				"note": "Polimento 2c: %d %s QUEBRANDO: duas metades + lascas e pó, nada cortante. Trocar pela parada no hit_frame do fighter_demo_strike. %s" % [n, nome[m], comum]})
	return d

# ================================================================== ÍCONE
func icon_demo() -> Image:
	## tábua partida em duas (V), com o traço do impacto em cima
	var img: Image = L.blank(16, 16)
	for side in [-1, 1]:
		for k in 7:
			var x := 8 + (k if side > 0 else -k - 1)
			var y := 8 + int((6 - k) * 0.6)
			L.P(img, x, y, "y0")
			L.P(img, x, y + 1, "br3")
			L.P(img, x, y + 2, "br2")
	L.P(img, 7, 9, "y1")
	L.P(img, 8, 9, "y1")
	var o: Image = L.outlined(img.get_region(Rect2i(0, 0, 16, 16)), "ink").get_region(Rect2i(1, 1, 16, 16))
	# traços do impacto (amarelo claro, sem contorno: ficam leves) e um pó embaixo
	for p in [Vector2i(7, 2), Vector2i(7, 3), Vector2i(8, 3), Vector2i(8, 4), Vector2i(4, 4), Vector2i(5, 5),
			Vector2i(11, 4), Vector2i(10, 5)]:
		L.P(o, p.x, p.y, "y1")
	L.P(o, 7, 1, "white")
	L.R(o, 5, 14, 6, 1, "g2")
	return o

# ================================================================== PÚBLICO E VULTO (gente: skill padrao-personagem)
## capuz do vulto em 3/4 (13x14, âncora 6,8): orelhas de gato largas e baixas com costura (n), rosto na sombra (K),
## só o queixo aparece (S/s). O mesmo capuz do recorte do jornal, sem a faixa (de dia, à paisana).
const HOOD_34 := [
	"..kk....jj...",
	".kkkk..kjjj..",
	".knknkkknjnj.",
	"Kkkkkkkkkkjjj",
	"Kkkkkkkkkkkjj",
	"KkkkkjjjjjjKj",
	"KkkkjKKKKKKK.",
	"KkkkjKKKKKKK.",
	"KkkkjKKKKKKK.",
	".kkkjKKKSSSK.",
	".kkkjKSSsSSk.",
	"..kkkjSSSSk..",
	"...kkkkkkk...",
	".....KKKk....",
]

## o mesmo capuz em ~90% (12x12, âncora 6,6): o vulto está mais ao fundo que o público. Redesenhado à mão (não escalado):
## orelhas e costura iguais, uma coluna e duas linhas a menos.
const HOOD_34_LONGE := [
	"..kk...jj...",
	".knkk.kjnj..",
	"Kkkkkkkkkjjj",
	"Kkkkkkkkkkjj",
	"KkkkkjjjjjKj",
	"KkkkjKKKKKK.",
	"KkkkjKKKKKK.",
	".kkkjKKKSSK.",
	".kkkjKSsSSk.",
	"..kkkjSSSk..",
	"...kkkkkk...",
	".....KKk....",
]
const VULTO_ESC := 0.9     # escala do corpo do vulto (pontos da pose e medidas dos membros); o capuz é o HOOD_34_LONGE
const PONTOS_POSE := ["hip", "top", "head", "sl", "sr", "toel", "toer", "hl", "hr", "el", "er"]

func transfer_faces(base: Array, faces: Dictionary, custom: Array) -> Dictionary:
	var out := {}
	var face_chars := ["s", "S", "l", "e", "b", "m", "x", "E", "u", "o"]
	for f in faces:
		var ov: Dictionary = faces[f]
		var nd := {}
		for k in ov:
			var pr: String = base[int(k)]
			var fr: String = ov[k]
			var cr: String = custom[int(k)]
			var nr := ""
			for i in cr.length():
				var c := cr[i]
				if i < pr.length() and i < fr.length() and pr[i] != fr[i] and c in face_chars:
					c = fr[i]
				nr += c
			nd[int(k)] = nr
		out[f] = nd
	return out

func pessoa_build(t: String) -> Dictionary:
	var S7 = load(ROOT + "tools/art/make_sprites_fase7a2.gd")
	var o := {"lu": 10.0, "lf": 10.5, "lt": 15.0, "ls": 14.0, "glu": 10.0, "glf": 10.5, "glt": 14.2, "gls": 13.2,
		"arm_r": [2.4, 1.8, 1.9, 1.4], "leg_r": [3.3, 2.5, 2.3, 1.4], "g_arm_r": [2.4, 1.8, 2.1, 1.6], "g_leg_r": [3.3, 2.5, 2.3, 1.4],
		"shoulder": 0.82, "hip_w": 0.86, "glove": "open"}
	match t:
		"estudante":   # os 4 da Panfletagem, as mesmas roupas
			o.merge({"hair": ["ink", "d2"], "brow": "ink", "skin": ["br1", "br2", "br3"],
				"top": "tshirt", "shirt": ["r0", "r1", "r2"], "sleeve_long": true,
				"bottom": "pants", "shorts": ["b0", "b1", "b2"], "band": "b0", "shoes": ["g1", "g3", "white", "white", "g2"]}, true)
		"senhora":
			o.merge({"head_34": S7.H34_COQUE, "hair": ["g2", "g3"], "brow": "g1", "skin": ["sk0", "sk1", "sk2"],
				"top": "tshirt", "shirt": ["p0", "p1", "p2"], "sleeve_long": true, "belly": 1.5, "hip_w": 1.0, "shoulder": 0.78,
				"bottom": "pants", "shorts": ["br0", "br1", "br2"], "band": "br0", "shoes": ["d1", "d2", "g0", "g1", "d2"]}, true)
		"trabalhador":
			o.merge({"head_34": S7.H34_BONE, "cap": ["b0", "b1", "b2"], "stubble": "br0",
				"hair": ["d1", "d2"], "brow": "ink", "skin": ["sk1", "sk2", "y2"],
				"top": "tshirt", "shirt": ["st0", "st1", "st2"], "sleeve_t": 0.5, "trim": "y0", "shoulder": 0.92,
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "shoes": ["br0", "br1", "br2", "br2", "d1"]}, true)
		"moca":
			o.merge({"head_34": S7.H34_RABO, "hair": ["br0", "br1"], "brow": "br0", "skin": ["br1", "br2", "br3"],
				"top": "tshirt", "shirt": ["gr0", "gr1", "gr2"], "sleeve_long": true, "shoulder": 0.76, "hip_w": 0.9,
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "shoes": ["g1", "g3", "white", "r2", "g2"]}, true)
		"menino":      # criança: mesma cabeça, corpo menor (os pontos da pose vêm escalados 0,74 do poses_p2c.py)
			o.merge({"glu": 7.4, "glf": 7.8, "glt": 10.4, "gls": 9.8, "g_arm_r": [1.9, 1.5, 1.7, 1.3], "g_leg_r": [2.6, 2.0, 1.8, 1.2],
				"shoulder": 0.7, "hip_w": 0.8, "hair": ["br0", "br1"], "brow": "br0", "skin": ["sk0", "sk1", "sk2"],
				"top": "tshirt", "shirt": ["y0", "y1", "y2"], "sleeve_t": 0.5,
				"bottom": "shorts", "shorts": ["b0", "b1", "b2"], "band": "b0", "shorts_t": 0.5,
				"shoes": ["d1", "r1", "r2", "white", "g3"]}, true)
		"tiozinho":    # barriga, grisalho de entradas, regata branca, bermuda cáqui, chinelo
			o.merge(P.cut_opts("buzz"), true)
			o.merge({"hair": ["g1", "g2"], "brow": "g1", "skin": ["sk0", "sk1", "sk2"], "stubble": "g1", "belly": 2.4, "hip_w": 1.0,
				"shoulder": 0.86, "top": "tank", "shirt": ["g3", "cream", "white"],
				"bottom": "shorts", "shorts": ["br1", "br2", "br3"], "band": "br1", "shorts_t": 0.62,
				"shoes": ["d1", "d2", "g0", "g1", "d2"]}, true)
		"rapaz":       # cabelo com volume, camiseta mostarda, bermuda cinza, tênis branco
			o.merge(P.cut_opts("volume"), true)
			o.merge({"hair": ["ink", "d1"], "brow": "ink", "skin": ["br0", "br1", "br2"], "shoulder": 0.9,
				"top": "tshirt", "shirt": ["br2", "br3", "y0"], "sleeve_t": 0.45,
				"bottom": "shorts", "shorts": ["st0", "st1", "st2"], "band": "st0", "shorts_t": 0.58,
				"shoes": ["g1", "g3", "white", "white", "g2"]}, true)
		"vulto":       # moletom escuro com o capuz de orelhas, calça escura, tênis escuro
			# cinza-chumbo, não preto: de dia, preto chapado chamaria o olho (ele tem de ser achado, não visto)
			# mais ao fundo: ~90% do público (membros e capuz menores; pontos da pose escalados em gera_publico)
			o.merge({"glu": 10.0 * VULTO_ESC, "glf": 10.5 * VULTO_ESC, "glt": 14.2 * VULTO_ESC, "gls": 13.2 * VULTO_ESC,
				"g_arm_r": [2.2, 1.7, 1.9, 1.4], "g_leg_r": [3.0, 2.3, 2.1, 1.3]}, true)
			o.merge({"head_34": HOOD_34_LONGE, "head_anchor_34": Vector2i(6, 6), "faces_34": {"normal": {}},
				"head_legend_extra": {"K": "d1", "k": "g0", "j": "g1", "n": "g2"}, "hair": ["d1", "d2"], "brow": "d1",
				"skin": ["sk0", "sk1", "sk2"], "top": "tshirt", "shirt": ["d2", "g0", "g1"], "sleeve_long": true, "shoulder": 0.86,
				# calça escura como a da moça da frente: se uma fresta de perna aparecer entre os dois, some na calça dela
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "shoes": ["d1", "d2", "g0", "g1", "d2"]}, true)
	if not o.has("faces_34"):
		var h34: Array = o.get("head_34", P.HEAD_34)
		o["faces_34"] = transfer_faces(P.HEAD_34, P.FACES_34, h34)
	return P.build(o)

func pose34(q: Dictionary) -> Dictionary:
	var p := {}
	for k in q:
		if (k as String).begins_with("_") or k in ["view", "prop"]:
			continue
		var v: Variant = q[k]
		p[k] = Vector2(float(v[0]), float(v[1])) if (v is Array and (v as Array).size() == 2) else v
	p["gkl"] = ""
	p["gkr"] = ""
	var prop: String = q.get("prop", "")
	if prop.begins_with("phone"):
		var rec := prop == "phone_rec"
		p["end"] = func(lib, _O: Vector2, ctx: Dictionary) -> void:
			# celular deitado entre as duas mãos, de costas para nós (lente em cima, ponto vermelho de gravando)
			var a: Vector2 = ctx.hl
			var b: Vector2 = ctx.hr
			var x0 := int(round(a.x)) + 1
			var x1 := int(round(b.x)) - 1
			var yc := int(round((a.y + b.y) * 0.5)) - 1
			for x in range(x0, x1 + 1):
				for y in range(yc - 2, yc + 2):
					var c := "d1"
					if y == yc - 2 or y == yc + 1 or x == x0 or x == x1:
						c = "ink"
					lib.put(x, y, c, 76)
			lib.put(x0 + 1, yc - 1, "g2", 76)
			lib.put(x0 + 2, yc - 1, "st2", 76)
			if rec:
				lib.put(x1 - 1, yc - 1, "r2", 76)
	return p

func gera_folha(t: String, acao: String) -> Array:
	var g: Dictionary = D.publico["%s_%s" % [t, acao]]
	var b := pessoa_build(t)
	var frames := []
	var i := 0
	for q in g.frames:
		var im: Image = P.garage_frame(b, pose34(q), "demo_crowd_%s_%s[%d]" % [t, acao, i], Vector2i(CROWD_FW, CROWD_FH), Vector2(CROWD_PIV))
		frames.append(im)
		i += 1
	confere("demo_crowd_%s_%s" % [t, acao], frames)
	return frames

func confere(id: String, frames: Array) -> void:
	for i in frames.size():
		var im: Image = frames[i]
		for y in im.get_height():
			for x in [0, im.get_width() - 1]:
				if im.get_pixel(x, y).a > 0.0:
					report.append("AVISO %s[%d]: pixel na borda (x %d)" % [id, i, x])
					return
		for x in im.get_width():
			if im.get_pixel(x, 0).a > 0.0:
				report.append("AVISO %s[%d]: pixel na borda de cima" % [id, i])
				return

const ACAO_NOTA := {
	"watch": "OLHANDO (parado, respira; cada tipo com o seu jeito). Estado normal do público.",
	"clap": "APLAUDINDO no acerto (palmas na frente do peito, loop).",
	"ooh": "UUUH no erro (mãos na cabeça, boca aberta). Quadros 0-1 uma vez, 2-3 em loop (loop_from 2).",
	"film": "FILMANDO com o celular deitado (ponto vermelho piscando nos quadros 0-1). Na pilha de tijolo.",
}

func gera_publico() -> Dictionary:
	var d := {}
	for t in TIPOS:
		for a in ACOES:
			var id := "demo_crowd_%s_%s" % [t, a]
			var fr := gera_folha(t, a)
			strip(fr).save_png(ASSETS + "minigame/%s.png" % id)
			d[id] = fr
			var g: Dictionary = D.publico["%s_%s" % [t, a]]
			var ex := {"loop": true, "facing": "direita", "who": "publico", "tipo": t, "action": a,
				"note": "Polimento 2c: público da Demonstração, %s. 3/4 virado para a direita; nas vagas com flip, espelhar a folha (pivô x 23). Escala da sala." % ACAO_NOTA[a]}
			if g.has("loop_from"):
				ex["loop_from"] = int(g.loop_from)
			reg(id, "minigame/%s.png" % id, CROWD_FW, CROWD_FH, fr.size(), float(g.fps), [CROWD_PIV.x, CROWD_PIV.y], ex)
	var gv: Dictionary = D.publico["vulto_idle"]
	var bv := pessoa_build("vulto")
	var fv := []
	var i := 0
	for q in gv.frames:
		var pq := pose34(q)
		for k in PONTOS_POSE:
			if pq.has(k) and pq[k] is Vector2:
				pq[k] = ((pq[k] as Vector2) * VULTO_ESC).round()
		var fim: Image = P.garage_frame(bv, pq, "demo_crowd_vulto_idle[%d]" % i, Vector2i(CROWD_FW, CROWD_FH), Vector2(CROWD_PIV))
		# moletom fechado: o decote em V da camiseta mostrava pele logo abaixo do capuz, justo na parte que aparece entre as
		# cabeças. Pele do peito (abaixo do queixo, acima das mãos) vira o tecido do moletom.
		var troca := {L.col("sk0"): L.col("d2"), L.col("sk1"): L.col("g0"), L.col("sk2"): L.col("g1")}
		for y in range(CROWD_PIV.y - 46, CROWD_PIV.y - 35):
			for x in CROWD_FW:
				var c := fim.get_pixel(x, y)
				if troca.has(c):
					fim.set_pixel(x, y, troca[c])
		fv.append(fim)
		i += 1
	confere("demo_crowd_vulto_idle", fv)
	strip(fv).save_png(ASSETS + "minigame/demo_crowd_vulto_idle.png")
	d["demo_crowd_vulto_idle"] = fv
	reg("demo_crowd_vulto_idle", "minigame/demo_crowd_vulto_idle.png", CROWD_FW, CROWD_FH, fv.size(), float(gv.fps),
		[CROWD_PIV.x, CROWD_PIV.y], {"loop": true, "facing": "direita", "who": "vulto", "note":
		"Polimento 2c: o VULTO DE CAPUZ no fundo do público (só na partida da pista, black_cat_rumor_demo). Moletom escuro fechado com o "
		+ "capuz de orelhas de gato costuradas (o mesmo do recorte do jornal, sem a faixa, redesenhado menor), rosto na sombra, calça escura; "
		+ "não reage. ~90% do público (está mais ao fundo); mesmo quadro 48x76 e pivô 24,71. Vaga: minigame_layout.demo.vulto_spot, atrás de "
		+ "r3 e r2 (desenhar ANTES de todo o público): só o capuz e os ombros aparecem. Discreto de propósito: o jogador tem de achar."})
	return d

# ================================================================== lutador (folhas do make_golpes_jogador.gd)
func carrega_lutador() -> Dictionary:
	var d := {}
	for nm in ["idle", "charge", "strike", "miss_early_1", "miss_early_2", "miss_early_3", "miss_late"]:
		var p := OUTJ + "characters/fighter_demo_%s_disc.png" % nm
		if FileAccess.file_exists(p):
			d[nm] = frames_of(p, 72)
		else:
			report.append("AVISO: falta %s (rodar o make_golpes_jogador.gd antes)" % p)
	return d

# ================================================================== layout (vai para minigame_layout.demo)
func layout() -> Dictionary:
	var slots := []
	for s in SLOTS:
		slots.append({"id": s.id, "feet": s.feet, "flip": s.flip, "tipo": s.tipo})
	var pile := FIGHTER + PILE_OFS
	return {
		"_nota": "Polimento 2c (Diretor de Arte): contrato da tela da Demonstração (1x, 640x360). Pés e vagas são do cenário (as sombras já "
			+ "estão pintadas no demo_bg); HUD e barra são sugestão (a final é do UI/UX). Gerador: tools/art/make_arte_polimento2c.gd "
			+ "(constantes no topo) + manifest_p2c.py. Mockup: docs/arte/mockups/polimento2c_demo.png.",
		"bg": "demo_bg", "hud_band": [0, 0, 640, HUD_H],
		"fighter_spot": [FIGHTER.x, FIGHTER.y], "fighter_frame": [72, 88], "fighter_pivot": [24, 83],
		"fighter_actions": {"idle": "fighter_demo_idle", "charge": "fighter_demo_charge", "hit": "fighter_demo_strike",
			"miss_early": "fighter_demo_miss_early_{n}", "miss_late": "fighter_demo_miss_late"},
		"fighter_note": "Ids sem o sufixo: o jogo acrescenta a luva (_glove_lN) e _disc / _disc_layered como na Panfletagem (as 5 "
			+ "luvas dão o mesmo corpo: mãos nuas). charge: quadro = min(floor(p * 3), 2) pela posição p do ponteiro. strike: no "
			+ "hit_frame (2) a pilha troca pela _break. miss_early_{n}: n = unidades na pilha (1..3: a mão para em cima dela); "
			+ "segurar o último quadro até o miss_s acabar e voltar ao idle. miss_late: idem.",
		"pile_spot": [pile.x, pile.y], "pile_offset_from_fighter": [PILE_OFS.x, PILE_OFS.y], "pile_frame": [PILE_FW, PILE_FH],
		"pile_pivot": [PILE_PIV.x, PILE_PIV.y], "pile_top_y": {"1": -18, "2": -23, "3": -28},
		"pile_sprites": "demo_pile_{mat}_{n} (parada), _rise (entra, 3 q), _break (quebra, 3 q); mat = plank|tile|brick pela linha de demo.piles.",
		"pile_materials": {"plank": "tábua", "tile": "telha", "brick": "tijolo"},
		"bar_rect": [BAR.position.x, BAR.position.y, BAR.size.x, BAR.size.y],
		"bar_note": "Sugestão do mockup: barra vertical 26x168 logo à direita da pilha, 0 embaixo e 1 em cima, faixa verde gr2 com borda gr3, "
			+ "resto neutro (g0/d2, nunca vermelho), ponteiro ouro y1 com linha branca. Rótulo CARREGANDO 10 px acima.",
		"crowd_frame": [CROWD_FW, CROWD_FH], "crowd_pivot": [CROWD_PIV.x, CROWD_PIV.y], "crowd_pivot_flipped": [CROWD_FW - 1 - CROWD_PIV.x, CROWD_PIV.y],
		"crowd_slots": slots,
		"crowd_actions": {"watch": "demo_crowd_{tipo}_watch", "clap": "demo_crowd_{tipo}_clap", "ooh": "demo_crowd_{tipo}_ooh",
			"film": "demo_crowd_{tipo}_film"},
		"crowd_note": "Desenhar por y dos pés (menor primeiro); o lutador e a pilha por cima de todos. Normal: watch. Acerto: clap "
			+ "(2 a 3 vagas seguem em watch, para não virar coreografia). Erro: ooh. Pilha de tijolo: 2 vagas em film (sugestão: c1 e r2). "
			+ "Quem não reage volta ao watch em ~1 s. Defasar o quadro inicial de cada vaga.",
		"vulto_spot": [VULTO_FEET.x, VULTO_FEET.y], "vulto_sprite": "demo_crowd_vulto_idle", "vulto_flip": false,
		"vulto_note": "Atrás da moça (r3) e do tiozinho (r2), entre as cabeças dos dois: só o capuz e os ombros aparecem. Desenhar ANTES de todo o "
				+ "público (z = y dos pés, menor que todas as vagas). ~90% do público (está mais longe); x 440 = 106 px da barra. Só na partida da "
				+ "pista. Sem legenda em cima dele: a dica é só a fala do Osmar. r3 e r2 ficam ombro a ombro de propósito (a parede); "
				+ "mexer numa das três vagas desfaz o esconderijo.",
		"counter_box": [264, 6, 112, 20], "timer_box": [584, 6, 48, 18], "exit_button": [8, 334, 48, 18], "tip_center": [320, 343],
		"banner_rect": [BANNER.position.x, BANNER.position.y, BANNER.size.x, BANNER.size.y],
	}

# ================================================================== mockup e pranchas
func cena(bg: Image, crowd: Dictionary, reac: Dictionary, frame_i: int, com_vulto: bool) -> Image:
	var im: Image = bg.duplicate()
	if com_vulto:
		put_at(im, crowd["demo_crowd_vulto_idle"][0], VULTO_FEET, CROWD_PIV)
	var ordem := SLOTS.duplicate()
	ordem.sort_custom(func(a, b): return a.feet[1] < b.feet[1])
	for s in ordem:
		var a: String = reac.get(s.id, "watch")
		var fr: Array = crowd["demo_crowd_%s_%s" % [s.tipo, a]]
		put_at(im, fr[(frame_i + s.id.length() + int(s.feet[0]) / 50) % fr.size()], Vector2i(s.feet[0], s.feet[1]), CROWD_PIV, s.flip)
	return im

func lutador_e_pilha(im: Image, lut: Array, li: int, pile: Image) -> void:
	if lut.size() > 0:
		put_at(im, lut[li], FIGHTER, Vector2i(24, 83))
	put_at(im, pile, FIGHTER + PILE_OFS, PILE_PIV)

func barra(im: Image, p: float, z0: float, z1: float) -> void:
	var r := BAR
	L.R(im, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	L.R(im, r.position.x, r.position.y, r.size.x, r.size.y, "d2")
	L.R(im, r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y - 2, "g0")
	var inner := r.size.y - 4
	var yof := func(v: float) -> int: return r.end.y - 2 - int(round(v * inner))
	var ya: int = yof.call(z1)
	var yb: int = yof.call(z0)
	L.R(im, r.position.x + 2, ya, r.size.x - 4, yb - ya, "gr2")
	L.R(im, r.position.x + 2, ya, r.size.x - 4, 1, "gr3")
	L.R(im, r.position.x + 2, yb - 1, r.size.x - 4, 1, "gr3")
	L.R(im, r.position.x + 2, ya, 1, yb - ya, "gr3")
	var yp: int = yof.call(p)
	L.R(im, r.position.x + 2, yp + 1, r.size.x - 4, r.end.y - 3 - yp, "g1")      # o que já subiu (neutro)
	L.R(im, r.position.x + 2, ya, r.size.x - 4, 1, "gr3")
	for k in range(1, 4):
		L.R(im, r.position.x + 1, yof.call(k * 0.25), 3, 1, "g2")
	L.R(im, r.position.x - 3, yp, r.size.x + 6, 1, "white")
	for k in 5:   # ponteiro ouro (triângulo à direita)
		L.R(im, r.end.x + 1 + k, yp - 4 + k, 1, 9 - 2 * k, "y1")
	L.R(im, r.end.x + 1, yp - 5, 1, 11, "ink")
	L.text_center(im, "CARREGANDO", r.position.x + r.size.x / 2, r.position.y - 11, "white", 1, null, "ink")

func hud(im: Image, n: int, goal: int, tempo: String, icon: Image) -> void:
	L.panel(im, 264, 6, 112, 20, "d1", "d2", "ink")
	L.blit(im, icon, 270, 8)
	L.text(im, "%d DE %d" % [n, goal], 292, 12, "white")
	L.panel(im, 584, 6, 48, 18, "d1", "d2", "ink")
	L.text_center(im, tempo, 608, 11, "y1")
	L.button(im, 8, 334, 48, 18, "d2", "SAIR")

func mockup(bg: Image, piles: Dictionary, crowd: Dictionary, lut: Dictionary, icon: Image) -> void:
	# tela 1: carregando com 2 tijolos, público olhando e filmando (o estado mais cheio)
	var a := cena(bg, crowd, {"c1": "film", "r2": "film"}, 0, false)
	lutador_e_pilha(a, lut.get("charge", []), 2 if lut.has("charge") else 0, piles["demo_pile_brick_2"])
	barra(a, 0.62, 0.55, 0.68)
	hud(a, 7, 11, "0:14", icon)
	# tela 2: o acerto (quebrando 3 tábuas, público aplaudindo) e tela 3: o erro cedo com o vulto no fundo
	var b := cena(bg, crowd, {"l1": "clap", "l2": "clap", "c1": "clap", "r3": "clap", "r1": "clap"}, 1, false)
	lutador_e_pilha(b, lut.get("strike", []), 3 if lut.has("strike") else 0, piles["demo_pile_plank_3_break"][1])
	barra(b, 0.71, 0.62, 0.85)
	hud(b, 3, 11, "0:22", icon)
	L.text_center(b, "TÁBUA!", FIGHTER.x + PILE_OFS.x, 214, "y1", 2, null, "ink")
	L.text_center(b, "OLHA, QUEBROU!", 164, 192, "white", 1, null, "ink")
	var c := cena(bg, crowd, {"l1": "ooh", "l3": "ooh", "r3": "ooh", "r2": "ooh"}, 2, true)
	lutador_e_pilha(c, lut.get("miss_early_1", []), 5 if lut.has("miss_early_1") else 0, piles["demo_pile_tile_1"])
	barra(c, 0.31, 0.50, 0.70)
	hud(c, 3, 11, "0:09", icon)
	L.text_center(c, "A TÁBUA NEM SE MEXEU", FIGHTER.x - 40, 222, "g3", 1, null, "ink")
	L.text_center(c, "UUUH...", 470, 192, "white", 1, null, "ink")
	scaled(a, 2).save_png(MOCK + "polimento2c_demo.png")
	scaled(b, 2).save_png(MOCK + "polimento2c_demo_acerto.png")
	scaled(c, 2).save_png(MOCK + "polimento2c_demo_erro_vulto.png")

func prancha_pilhas(piles: Dictionary) -> void:
	var cw := PILE_FW + 4
	var im: Image = L.blank(cw * 7 + 4, (PILE_FH + 12) * 9 + 4)
	im.fill(L.col("g2"))
	var y := 2
	for m in MATS:
		for n in [1, 2, 3]:
			var id := "demo_pile_%s_%d" % [m, n]
			var row: Array = [piles[id]] + piles[id + "_rise"] + piles[id + "_break"]
			L.text(im, "%s %d: PARADA / ENTRA x3 / QUEBRA x3" % [m.to_upper(), n], 4, y, "ink")
			for i in row.size():
				var cel: Image = L.blank(PILE_FW, PILE_FH)
				cel.fill(L.col("cream"))
				L.R(cel, 0, PILE_PIV.y, PILE_FW, 1, "g3")
				L.blit(cel, row[i], 0, 0)
				L.blit(im, cel, 2 + i * cw, y + 9)
			y += PILE_FH + 12
	scaled(im, 3).save_png(MOCK + "polimento2c_pilhas_x3.png")

func prancha_lutador(bg: Image, piles: Dictionary, lut: Dictionary) -> void:
	## folha de contato (skill padrao-personagem §6): cada quadro no cenário real, com a pilha certa, em 1x e 3x
	var linhas := [["idle", "PARADO (loop)", "demo_pile_plank_1"], ["charge", "CARREGANDO (quadro pela barra)", "demo_pile_plank_1"],
		["strike", "QUEBROU (contato no 2: pilha troca pela quebrada)", "demo_pile_plank_2"],
		["miss_early_1", "CEDO, 1 na pilha (a mao para em cima, cara de ue)", "demo_pile_plank_1"],
		["miss_early_2", "CEDO, 2 na pilha", "demo_pile_tile_2"], ["miss_early_3", "CEDO, 3 na pilha", "demo_pile_brick_3"],
		["miss_late", "TARDE (bateu no ar, quase perde o equilibrio)", "demo_pile_brick_1"]]
	var cw := 96
	var chh := 100
	var rows := []
	for ln in linhas:
		if not lut.has(ln[0]):
			continue
		var fr: Array = lut[ln[0]]
		var row: Image = L.blank(cw * 6, chh + 10)
		row.fill(L.col("ink"))
		L.text(row, ln[1], 2, 1, "y1")
		for i in fr.size():
			var cel: Image = bg.get_region(Rect2i(FIGHTER.x - 34, FIGHTER.y - 90, cw, chh))
			var pile: Image = piles[ln[2]]
			if ln[0] == "strike" and i >= 2:
				pile = piles[ln[2] + "_break"][mini(i - 2, 2)]
			L.blit(cel, fr[i], 34 - 24, 90 - 83)
			L.blit(cel, pile, 34 + PILE_OFS.x - PILE_PIV.x, 90 + PILE_OFS.y - PILE_PIV.y)
			L.blit(row, cel, i * cw, 10)
		rows.append(row)
	var h := 0
	for r in rows:
		h += (r as Image).get_height() + 2
	var im: Image = L.blank(cw * 6, h)
	im.fill(L.col("ink"))
	var y := 0
	for r in rows:
		L.blit(im, r, 0, y)
		y += (r as Image).get_height() + 2
	im.save_png(MOCK + "polimento2c_lutador_x1.png")
	scaled(im, 3).save_png(MOCK + "polimento2c_lutador_x3.png")

func prancha_publico(bg: Image, crowd: Dictionary) -> void:
	var cw := 52
	var rows := []
	for t in TIPOS + ["vulto"]:
		var row: Image = L.blank(cw * 16 + 12, 90)
		row.fill(L.col("ink"))
		L.text(row, (t as String).to_upper() + ("  (OLHANDO / APLAUDINDO / UUUH / FILMANDO)" if t != "vulto" else "  (PARADO, NAO REAGE)"), 2, 1, "y1")
		var x := 0
		for a in (ACOES if t != "vulto" else ["idle"]):
			var fr: Array = crowd["demo_crowd_%s_%s" % [t, a]]
			for q in fr:
				var cel: Image = bg.get_region(Rect2i(200, 196, cw, 80))
				L.blit(cel, q, 26 - 24, 76 - 71)
				L.blit(row, cel, x, 10)
				x += cw
			x += 4
		rows.append(row)
	var im: Image = L.blank(cw * 16 + 12, rows.size() * 92)
	im.fill(L.col("ink"))
	for i in rows.size():
		L.blit(im, rows[i], 0, i * 92)
	scaled(im, 2).save_png(MOCK + "polimento2c_publico_x2.png")

func prancha_vulto(bg: Image, piles: Dictionary, crowd: Dictionary, lut: Dictionary) -> void:
	## o teste do "achar": a mesma cena sem e com o vulto, recorte do público em 2x (com a barra da tela, x 306..334).
	## FC_VULTO_ANTES=<png> (o polimento2c_vulto_x2.png antigo, 2x): a metade de baixo dele entra em cima como ANTES.
	var r := Rect2i(80, 160, 480, 170)
	var a := cena(bg, crowd, {}, 0, false)
	var b := cena(bg, crowd, {}, 0, true)
	for im in [a, b]:
		lutador_e_pilha(im, lut.get("idle", []), 0, piles["demo_pile_plank_2"])
		barra_tela(im)
	var paineis := []
	var antes := OS.get_environment("FC_VULTO_ANTES")
	if antes != "" and FileAccess.file_exists(antes):
		var old := load_img(antes)
		paineis.append(["ANTES: CORPO INTEIRO, COLADO NA BARRA", old.get_region(Rect2i(0, old.get_height() - r.size.y * 2, r.size.x * 2, r.size.y * 2))])
	paineis.append(["DEPOIS, SEM O VULTO", scaled(a.get_region(r), 2)])
	paineis.append(["DEPOIS, COM O VULTO (ATRAS DA MOCA E DO TIOZINHO)", scaled(b.get_region(r), 2)])
	var o: Image = L.blank(r.size.x * 2, paineis.size() * (r.size.y * 2 + 14))
	o.fill(L.col("ink"))
	var y := 0
	for pn in paineis:
		L.text(o, pn[0], 4, y + 3, "y1")
		L.blit(o, pn[1], 0, y + 14)
		y += r.size.y * 2 + 14
	o.save_png(MOCK + "polimento2c_vulto_x2.png")

## a barra como a tela desenha hoje (ui/tela_demo.gd: 306,150 28x168), vazia: só para medir a distância do vulto na prancha
func barra_tela(im: Image) -> void:
	var r := Rect2i(306, 150, 28, 168)
	L.R(im, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, "ink")
	L.R(im, r.position.x, r.position.y, r.size.x, r.size.y, "d2")
	L.R(im, r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4, "d1")
	var y0 := r.end.y - 2 - int(round(0.92 * (r.size.y - 4)))
	var y1 := r.end.y - 2 - int(round(0.48 * (r.size.y - 4)))
	L.R(im, r.position.x + 2, y0, r.size.x - 4, y1 - y0, "gr2")

func prancha_arvore(antes: Image, depois: Image) -> void:
	## antes/depois da árvore (pedido do dono): as duas cenas inteiras em 1x e a árvore ampliada 3x
	var r := Rect2i(520, 28, 120, 262)
	var o: Image = L.blank(1284, 360 + 14 + r.size.y * 3 + 14)
	o.fill(L.col("ink"))
	for i in 2:
		var im: Image = antes if i == 0 else depois
		L.text(o, "ANTES" if i == 0 else "DEPOIS", i * 644 + 2, 2, "y1")
		L.blit(o, im, i * 644, 12)
		L.blit(o, scaled(im.get_region(r), 3), i * 644 + (640 - r.size.x * 3) / 2, 360 + 26)
	o.save_png(MOCK + "polimento2c_arvore.png")
