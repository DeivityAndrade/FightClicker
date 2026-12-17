extends SceneTree
## Fase 11b (Diretor de Arte): prancha ANTES/DEPOIS do ajuste dos pontos da foto nova (garagem e templo).
## ANTES = capturas reais do jogo (ui_audit, 1280x720 = 2x). DEPOIS = a mesma captura reduzida a 1x, com a foto nova
## tirada da captura do dojo (onde ela aparece inteira) e colada no ponto novo; na garagem o lugar antigo é refeito com
## o garage_bg + os objetos da parede da memória do manifest (o que existe por baixo da foto no jogo).
## Rodar de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_prancha_foto_ajuste_11b.gd -- <repo> <pasta_das_capturas>

var ROOT := ""
const OLD_G := Vector2i(193, 75)
const NEW_G := Vector2i(262, 108)
const OLD_T := Vector2i(105, 95)
const NEW_T := Vector2i(455, 52)
const DOJO := Vector2i(261, 101)
const PW := 40
const PH := 28

func half(src: Image) -> Image:
	var o := Image.create(src.get_width() / 2, src.get_height() / 2, false, Image.FORMAT_RGBA8)
	for y in o.get_height():
		for x in o.get_width():
			o.set_pixel(x, y, src.get_pixel(x * 2, y * 2))
	return o

func ld(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func up(src: Image, k: int) -> Image:
	var b: Image = src.duplicate()
	b.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func box(img: Image, r: Rect2i, c: Color) -> void:
	for x in range(r.position.x, r.end.x):
		img.set_pixel(x, r.position.y, c); img.set_pixel(x, r.end.y - 1, c)
	for y in range(r.position.y, r.end.y):
		img.set_pixel(r.position.x, y, c); img.set_pixel(r.end.x - 1, y, c)

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	ROOT = a[0].trim_suffix("/") + "/"
	var cap: String = a[1].trim_suffix("/") + "/"
	var M: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	var photo := half(ld(cap + "f11b_foto_dojo.png")).get_region(Rect2i(DOJO, Vector2i(PW, PH)))

	# garagem
	var g0 := half(ld(cap + "f11b_foto_garagem.png"))
	var g1: Image = g0.duplicate()
	var bg := ld(ROOT + "assets/sprites/garage/garage_bg.png")
	var hole := Rect2i(OLD_G, Vector2i(PW, PH))
	g1.blit_rect(bg, hole, OLD_G)
	var objs: Dictionary = M.by_data_id.garage_story_wall.objects
	for k in ["form", "photo_old", "photo_team", "clipping"]:
		var o: Dictionary = objs[k]
		var sid := str(o.get("sprite", o.get("sprite_after", "")))
		var s: Dictionary = M.sprites[sid]
		var fs: Array = s.frame_size
		var im := ld(ROOT + str(s.file).trim_prefix("res://")).get_region(Rect2i(0, 0, int(fs[0]), int(fs[1])))
		var p := Vector2i(int(o.pos[0]), int(o.pos[1]))
		var r := Rect2i(p, im.get_size()).intersection(hole)
		if r.has_area():
			g1.blend_rect(im, Rect2i(r.position - p, r.size), r.position)
	g1.blend_rect(photo, Rect2i(Vector2i.ZERO, photo.get_size()), NEW_G)
	# templo
	var t0 := half(ld(cap + "f11b_foto_templo.png"))
	var t1: Image = t0.duplicate()
	# a fatia da foto velha que aparecia ao lado do painel (x 128..145) vira pedra: copia o mesmo trecho do pilar 28 px acima
	t1.blit_rect(t0, Rect2i(128, OLD_T.y - PH, OLD_T.x + PW - 128, PH), Vector2i(128, OLD_T.y))
	t1.blend_rect(photo, Rect2i(Vector2i.ZERO, photo.get_size()), NEW_T)

	var red := Color.html("#d8483a")
	var yel := Color.html("#f2c84b")
	var rg := Rect2i(150, 30, 240, 140)   # recorte da garagem
	var rt := Rect2i(60, 30, 460, 140)    # recorte do templo (pega o painel e o pilar da direita)
	var A := g0.get_region(rg); box(A, Rect2i(OLD_G - rg.position, Vector2i(PW, PH)), red)
	var B := g1.get_region(rg); box(B, Rect2i(NEW_G - rg.position, Vector2i(PW, PH)), yel)
	var C := t0.get_region(rt); box(C, Rect2i(OLD_T - rt.position, Vector2i(PW, PH)), red)
	var D := t1.get_region(rt); box(D, Rect2i(NEW_T - rt.position, Vector2i(PW, PH)), yel)
	var k := 3
	var W := 16 + rg.size.x * k * 2 + 16 + 16
	var H := 16 + rg.size.y * k + 24 + rt.size.y * 2 * 2 + 24
	var out := Image.create(W, H, false, Image.FORMAT_RGBA8)
	out.fill(Color.html("#1e1a2a"))
	out.blit_rect(up(A, k), Rect2i(0, 0, rg.size.x * k, rg.size.y * k), Vector2i(16, 16))
	out.blit_rect(up(B, k), Rect2i(0, 0, rg.size.x * k, rg.size.y * k), Vector2i(32 + rg.size.x * k, 16))
	var ty := 16 + rg.size.y * k + 24
	out.blit_rect(up(C, 2), Rect2i(0, 0, rt.size.x * 2, rt.size.y * 2), Vector2i(16, ty))
	out.blit_rect(up(D, 2), Rect2i(0, 0, rt.size.x * 2, rt.size.y * 2), Vector2i(16, ty + rt.size.y * 2 + 8))
	out.save_png(ROOT + "docs/arte/mockups/fase11b_foto_ajuste.png")
	print("ok: docs/arte/mockups/fase11b_foto_ajuste.png %dx%d" % [W, H])
	quit()
