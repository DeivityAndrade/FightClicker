extends SceneTree
## Gera a arte pequena da Fase 9c2 (placeholder no padrão da paleta do jogo):
##   assets/sprites/ui/skill_start_ahead.png               (nó 16x16 dos 2 degraus: escada com bandeira)
##   assets/sprites/ui/icon_region_temple_9.png            (região TEMPLO 9x9, para a plaquinha)
##   assets/sprites/ui/map/ui_map_region_label_temple.png  (plaquinha 9-slice 16x13)
##   assets/sprites/ui/map/map_tile_temple_region.png      (ladrilho 32x32: lajes de pedra da serra)
## Uso: Godot --headless --path . --script res://tools/art/make_arte_fase9c2.gd

const OUT := "res://assets/sprites/"
const INK := Color("14101a")
const D0 := Color("2a2233")
const D1 := Color("3d3346")
const S0 := Color("4a4552")
const S1 := Color("6b6570")
const S2 := Color("8f8890")
const S3 := Color("b8b0aa")
const GO := Color("c98a4b")
const GH := Color("f5d26b")
const RD := Color("d86f6e")
const BR := Color("6b3f2a")
const CR := Color("fff3c4")


func _init() -> void:
	_salvar(_skill(), "ui/skill_start_ahead.png")
	_salvar(_icone9(), "ui/icon_region_temple_9.png")
	_salvar(_placa(), "ui/map/ui_map_region_label_temple.png")
	_salvar(_ladrilho(), "ui/map/map_tile_temple_region.png")
	quit()


func _novo(w: int, h: int) -> Image:
	var im := Image.create(w, h, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	return im


func _r(im: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	im.fill_rect(Rect2i(x, y, w, h), c)


func _contorno(im: Image) -> Image:
	var o := im.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var p: Vector2i = Vector2i(x, y) + d
				if p.x >= 0 and p.y >= 0 and p.x < im.get_width() and p.y < im.get_height() and im.get_pixel(p.x, p.y).a > 0.0:
					o.set_pixel(x, y, INK)
					break
	return o


func _skill() -> Image:
	var a := _novo(16, 16)
	# escada de 3 degraus subindo para a direita, com bandeira no topo
	_r(a, 2, 11, 4, 3, GO)
	_r(a, 6, 8, 4, 6, GO)
	_r(a, 10, 5, 4, 9, GO)
	_r(a, 2, 11, 4, 1, GH)
	_r(a, 6, 8, 4, 1, GH)
	_r(a, 10, 5, 4, 1, GH)
	_r(a, 2, 13, 12, 1, BR)
	_r(a, 12, 1, 1, 4, CR)
	_r(a, 13, 1, 2, 2, RD)
	return _contorno(a)


func _icone9() -> Image:
	var a := _novo(9, 9)
	# serra com o portal no topo e o sol
	_r(a, 0, 6, 9, 2, S1)
	_r(a, 1, 4, 7, 2, S2)
	_r(a, 2, 3, 5, 1, S3)
	_r(a, 3, 2, 3, 1, S3)
	_r(a, 4, 0, 1, 2, RD)
	_r(a, 6, 1, 2, 1, GH)
	_r(a, 0, 8, 9, 1, S0)
	return a


func _placa() -> Image:
	var lb := _novo(16, 13)
	_r(lb, 0, 0, 16, 13, INK)
	_r(lb, 1, 1, 14, 11, D0)
	_r(lb, 1, 1, 14, 1, D1)
	_r(lb, 1, 1, 3, 11, S1)
	_r(lb, 1, 1, 3, 1, S2)
	_r(lb, 3, 1, 1, 11, GO)
	return lb


func _h(x: int, y: int, s: int) -> float:
	var v := int(sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453 * 1000.0)
	return float(absi(v) % 1000) / 1000.0


func _ladrilho() -> Image:
	var t := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var c := S0
			var r := _h(x, y, 3)
			if r < 0.07:
				c = S1
			elif r < 0.09:
				c = D1
			elif r > 0.985:
				c = GO
			# lajes de 16x16 com a junta em ink/d1, meia laje deslocada na fileira de baixo
			var xx := x if y < 16 else (x + 8) % 32
			if y % 16 == 15 or xx % 16 == 15:
				c = INK if _h(x, y, 5) < 0.5 else D1
			t.set_pixel(x, y, c)
	return t


func _salvar(im: Image, rel: String) -> void:
	var p := ProjectSettings.globalize_path(OUT + rel)
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	im.save_png(p)
	print("ok ", rel)
