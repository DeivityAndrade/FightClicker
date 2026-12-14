extends SceneTree
## QA 10d1: recorta e amplia um pedaco de um PNG. Uso: ... --script res://tests/qa_10d1_zoom.gd -- <png> <x> <y> <w> <h> <escala> <saida.png> (coordenadas em 640x360)


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var im := Image.load_from_file(a[0])
	im.resize(640, 360, Image.INTERPOLATE_NEAREST)
	var sub := im.get_region(Rect2i(int(a[1]), int(a[2]), int(a[3]), int(a[4])))
	var e := int(a[5])
	sub.resize(sub.get_width() * e, sub.get_height() * e, Image.INTERPOLATE_NEAREST)
	sub.save_png(a[6])
	quit(0)
