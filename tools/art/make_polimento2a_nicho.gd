extends SceneTree
## Polimento 2a (Diretor de Arte): mockup ANTES/DEPOIS do nicho dos cinturões no Complexo Pico Azul.
## O fundo novo sai do make_arte_fase8b2.gd (-- --only-bg). Este script só monta a comparação:
##   git show HEAD:assets/sprites/elite/elite_bg.png > <tmp>/antes.png
##   godot --headless --path <worktree> --script res://tools/art/make_polimento2a_nicho.gd -- --antes <tmp>/antes.png
## Grava docs/arte/mockups/polimento2a_nicho.png. Por cima do fundo vão as peças que a UI posiciona na parede
## (cartaz do James, recorte do vulto, pera da parede, Comissão técnica) e a sombra do painel da loja (x >= 508).

const PANEL_X := 508
const ZOOM_R := Rect2i(330, 40, 212, 110)   # recorte ampliado: cartaz do James até depois do painel

var ROOT := ""
var L
var MAN := {}

func _init() -> void:
	ROOT = ProjectSettings.globalize_path("res://")
	if not ROOT.ends_with("/"):
		ROOT += "/"
	L = load("res://tools/art/pixel_lib.gd").new()
	var f := FileAccess.open(ROOT + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	var args := OS.get_cmdline_user_args()
	var i := args.find("--antes")
	if i < 0 or i + 1 >= args.size():
		printerr("uso: -- --antes <png do fundo antigo>")
		quit(1)
		return
	var antes := room(load_png(args[i + 1]))
	var depois := room(load_png(ROOT + "assets/sprites/elite/elite_bg.png"))
	var W := 640 * 2 + 24 + 8
	var zh := ZOOM_R.size.y * 3
	var H := 22 + 360 + 26 + zh + 10
	var b: Image = L.blank(W, H)
	L.R(b, 0, 0, W, H, "d1")
	L.text(b, "POLIMENTO 2A: NICHO DOS CINTURÕES DO COMPLEXO PICO AZUL (ESCALA 1X EM CIMA, 3X EMBAIXO)", 8, 6, "y1", 1, "ink")
	var cols := [[antes, "ANTES: NICHO EM X 534..566 (ATRÁS DO PAINEL DA LOJA)"], [depois, "DEPOIS: NICHO EM X 392..424, Y 66..106; RELÓGIO EM 481,100"]]
	for k in 2:
		var x0 := 8 + k * (640 + 16)
		var im: Image = cols[k][0]
		b.blit_rect(im, Rect2i(0, 0, 640, 360), Vector2i(x0, 22))
		L.text(b, cols[k][1], x0, 22 + 360 + 8, "white", 1, "ink")
		var z := im.get_region(ZOOM_R)
		z.resize(ZOOM_R.size.x * 3, zh, Image.INTERPOLATE_NEAREST)
		var zx := x0 + (640 - z.get_width()) / 2
		b.blit_rect(z, Rect2i(Vector2i.ZERO, z.get_size()), Vector2i(zx, 22 + 360 + 22))
		# moldura do recorte no 1x
		outline(b, Rect2i(x0 + ZOOM_R.position.x, 22 + ZOOM_R.position.y, ZOOM_R.size.x, ZOOM_R.size.y), "y1")
	b.save_png(ROOT + "docs/arte/mockups/polimento2a_nicho.png")
	print("polimento2a: docs/arte/mockups/polimento2a_nicho.png")
	quit()

func room(bg: Image) -> Image:
	var im: Image = bg.duplicate()
	put(im, "wall_poster_james_signed_elite", MAN.layout.elite_james_poster_spot)
	put(im, "wall_clipping_black_cat_center", MAN.layout.elite_clipping_black_cat_spot)
	put(im, "speed_bag_l1_wall_elite", MAN.sprites.speed_bag_l1_wall_elite.positions.parede)
	put(im, "elite_staff", MAN.sprites.elite_staff.pos)
	# sombra do painel da loja (o que fica atrás dele não aparece no jogo)
	for y in range(18, 330):
		for x in range(PANEL_X, 640):
			var c := im.get_pixel(x, y)
			im.set_pixel(x, y, c.darkened(0.6))
	L.R(im, PANEL_X, 18, 1, 312, "r2")
	return im

func put(im: Image, id: String, pos) -> void:
	var e: Dictionary = MAN.sprites[id]
	var src := load_png(ROOT + String(e.file).replace("res://", ""))
	var fs: Array = e.frame_size
	var pv: Array = e.pivot
	var fr := src.get_region(Rect2i(0, 0, int(fs[0]), int(fs[1])))
	im.blend_rect(fr, Rect2i(0, 0, int(fs[0]), int(fs[1])), Vector2i(int(pos[0]) - int(pv[0]), int(pos[1]) - int(pv[1])))

func outline(img: Image, r: Rect2i, c: String) -> void:
	L.R(img, r.position.x, r.position.y, r.size.x, 1, c)
	L.R(img, r.position.x, r.end.y - 1, r.size.x, 1, c)
	L.R(img, r.position.x, r.position.y, 1, r.size.y, c)
	L.R(img, r.end.x - 1, r.position.y, 1, r.size.y, c)

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im
