extends SceneTree
## Busto do Capivarão v3 (Artista de Personagens): grava a folha e a moldura nova (mesmos ids da 10a) e a prancha
## "antes x depois" em 1x, 3x e 6x. O desenho mora em tools/art/capivarao_v3.gd (o make_arte_fase10a.gd usa o mesmo).
## Rodar headless de uma pasta temporária com project.godot vazio (não importa o projeto):
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_capivarao_v3.gd -- <repo> <antes_bust.png> <antes_frame.png> [--no-assets]
## (antes_* = cópia das folhas antigas, para a prancha; o manifest NÃO é mexido aqui)

var L

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var R: String = a[0].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var V = load(R + "tools/art/capivarao_v3.gd").new(L)
	var fr: Array = V.frames()
	var bg: Image = V.backdrop()
	var old_b := Image.load_from_file(a[1])
	old_b.convert(Image.FORMAT_RGBA8)
	var old_f := Image.load_from_file(a[2])
	old_f.convert(Image.FORMAT_RGBA8)
	var old := []
	for i in 5:
		old.append(old_b.get_region(Rect2i(i * 64, 0, 64, 64)))
	# paleta
	var ok := {}
	for k in L.PAL_HEX:
		ok[(L.C[k] as Color).to_html(false)] = true
	var bad := 0
	for im in fr + [bg]:
		for y in (im as Image).get_height():
			for x in (im as Image).get_width():
				var c: Color = (im as Image).get_pixel(x, y)
				if c.a > 0.0 and (c.a < 1.0 or not ok.has(c.to_html(false))):
					bad += 1
	print("paleta: pixels fora da paleta ou com alfa parcial = ", bad)
	if not a.has("--no-assets"):
		var s: Image = L.blank(64 * 5, 64)
		for i in 5:
			s.blit_rect(fr[i], Rect2i(0, 0, 64, 64), Vector2i(i * 64, 0))
		s.save_png(R + "assets/sprites/chave_mundial/capivarao_bust.png")
		bg.save_png(R + "assets/sprites/chave_mundial/capivarao_bust_frame.png")
		print("gravado: capivarao_bust.png (320x64, 5 quadros de 64x64) e capivarao_bust_frame.png (72x72)")
	prancha(R + "docs/arte/mockups/fase10a_capivarao_v3.png", old, old_f, fr, bg)
	quit()

func cell(bust: Image, frame: Image) -> Image:
	var c: Image = L.blank(76, 76)
	c.fill(L.col("d1"))
	c.blend_rect(frame, Rect2i(0, 0, 72, 72), Vector2i(2, 2))
	c.blend_rect(bust, Rect2i(0, 0, 64, 64), Vector2i(6, 6))
	return c

func put(dst: Image, src: Image, x: int, y: int, k: int) -> void:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	dst.blit_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y))

func prancha(path: String, old: Array, old_f: Image, fr: Array, bg: Image) -> void:
	var NOMES := ["NORMAL", "SUSTO", "BEBENDO", "PENSANDO", "DE COSTAS"]
	var Wd := 1456
	var im: Image = L.blank(Wd, 1880)
	im.fill(L.col("d1"))
	L.text(im, "CAPIVARÃO - BUSTO DO ESCONDERIJO V3: ANTES X DEPOIS", 16, 12, "y1", 2)
	L.text(im, "MESMO TAMANHO E MESMOS IDS: FOLHA 320X64 (5 QUADROS DE 64X64: NORMAL / SUSTO / BEBENDO / PENSANDO / DE COSTAS), MOLDURA 72X72, BUSTO EM +4,+4. A UI NÃO MUDA.", 16, 34, "g3", 1)
	var y := 52
	# 1x
	L.text(im, "1. TAMANHO DO JOGO (1X)", 16, y, "cream", 1)
	y += 12
	L.text(im, "ANTES", 16, y + 34, "g2", 1)
	for i in 5:
		put(im, cell(old[i], old_f), 70 + i * 80, y, 1)
	L.text(im, "DEPOIS", 486, y + 34, "y1", 1)
	for i in 5:
		put(im, cell(fr[i], bg), 540 + i * 80, y, 1)
	y += 90
	# 3x
	L.text(im, "2. TODOS OS QUADROS EM 3X (EM CIMA ANTES, EMBAIXO DEPOIS)", 16, y, "cream", 1)
	y += 12
	for i in 5:
		L.text(im, NOMES[i], 16 + i * 236, y, "g3", 1)
	y += 12
	for i in 5:
		put(im, cell(old[i], old_f), 16 + i * 236, y, 3)
	y += 236
	for i in 5:
		put(im, cell(fr[i], bg), 16 + i * 236, y, 3)
	y += 240
	# 6x
	L.text(im, "3. DETALHE EM 6X", 16, y, "cream", 1)
	y += 12
	var row1 := [["ANTES - NORMAL", old[0], old_f], ["DEPOIS - NORMAL", fr[0], bg], ["DEPOIS - SUSTO", fr[1], bg]]
	var row2 := [["DEPOIS - BEBENDO", fr[2], bg], ["DEPOIS - PENSANDO", fr[3], bg], ["DEPOIS - DE COSTAS", fr[4], bg]]
	for row in [row1, row2]:
		for i in 3:
			var it: Array = row[i]
			L.text(im, it[0], 16 + i * 476, y, "y1" if (it[0] as String).begins_with("DEPOIS") else "g2", 1)
			put(im, cell(it[1], it[2]), 16 + i * 476, y + 10, 6)
		y += 476
	im.crop(Wd, y + 4)
	im.save_png(path)
	print("prancha: ", path, " ", im.get_size())
