extends SceneTree
## QA 10d1: junta os quadros q*.png de uma pasta em folhas de contato (2 colunas x 3 linhas, cada quadro em 640x360, com o numero).
## Uso: Godot --headless --path . --script res://tests/qa_10d1_folha.gd -- <pasta> [primeiro] [ultimo] [cols] [x0 y0 w h = recorte em 640x360]


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var dir: String = a[0]
	var ini := int(a[1]) if a.size() > 1 else 0
	var fim := int(a[2]) if a.size() > 2 else 9999
	var cols := int(a[3]) if a.size() > 3 else 2
	var rec := Rect2i(0, 0, 640, 360)
	if a.size() > 7:
		rec = Rect2i(int(a[4]), int(a[5]), int(a[6]), int(a[7]))
	var arquivos: Array = []
	for f in DirAccess.get_files_at(dir):
		if f.begins_with("q") and f.ends_with(".png"):
			arquivos.append(f)
	arquivos.sort()
	var sel: Array = []
	for f in arquivos:
		var n := int(f.substr(1, 3))
		if n >= ini and n <= fim:
			sel.append(f)
	var linhas := 3
	var por := cols * linhas
	var folha := 0
	var i := 0
	while i < sel.size():
		var img := Image.create(cols * rec.size.x, linhas * rec.size.y, false, Image.FORMAT_RGBA8)
		img.fill(Color.BLACK)
		for k in range(por):
			if i + k >= sel.size():
				break
			var im := Image.load_from_file(dir.path_join(sel[i + k]))
			im.resize(640, 360, Image.INTERPOLATE_NEAREST)
			var sub := im.get_region(rec)
			img.blit_rect(sub, Rect2i(Vector2i.ZERO, rec.size), Vector2i((k % cols) * rec.size.x, (k / cols) * rec.size.y))
		img.save_png(dir.path_join("folha%02d.png" % folha))
		folha += 1
		i += por
	print("folhas: %d" % folha)
	quit(0)
