extends SceneTree
## QA 10d2: junta as capturas c*.png de uma pasta numa folha de contato (recorta uma regiao, grade de colunas).
## Uso: Godot --headless --path . --script res://tests/qa_10d2_montagem.gd -- --dir=<pasta> --out=<arquivo.png> [--crop=x,y,w,h] [--cols=6] [--de=0] [--ate=999] [--esc=1.0] [--pref=c]

func _initialize() -> void:
	var dir := ""
	var out := ""
	var crop := Rect2i(120, 80, 760, 420)
	var cols := 5
	var de := 0
	var ate := 9999
	var esc := 0.5
	var pref := "c"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--cols="): cols = int(a.substr(7))
		if a.begins_with("--de="): de = int(a.substr(5))
		if a.begins_with("--ate="): ate = int(a.substr(6))
		if a.begins_with("--esc="): esc = float(a.substr(6))
		if a.begins_with("--pref="): pref = a.substr(7)
		if a.begins_with("--crop="):
			var p := a.substr(7).split(",")
			crop = Rect2i(int(p[0]), int(p[1]), int(p[2]), int(p[3]))
	var arqs: Array = []
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(pref) and f.ends_with(".png"):
			arqs.append(f)
	arqs.sort()
	arqs = arqs.slice(de, mini(ate + 1, arqs.size()))
	var w := int(crop.size.x * esc)
	var h := int(crop.size.y * esc)
	var linhas := int(ceil(float(arqs.size()) / cols))
	var folha := Image.create(w * cols, h * linhas, false, Image.FORMAT_RGBA8)
	folha.fill(Color(0.1, 0.1, 0.1))
	for i in arqs.size():
		var img := Image.load_from_file(dir + "/" + arqs[i])
		var rec := img.get_region(crop)
		rec.resize(w, h, Image.INTERPOLATE_NEAREST)
		folha.blit_rect(rec, Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
		print(i, " ", arqs[i])
	folha.save_png(out)
	quit()
