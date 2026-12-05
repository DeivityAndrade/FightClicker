extends SceneTree
## QA 8b4: mede (em pixels, no mundo) onde fica o corpo do Acougueiro quadro a quadro: entrance, transform, idle, chains.
## Caixa opaca (alfa > 0.5) em coordenadas relativas ao piv do chao do adversario. Nao toca em save.
## godot --headless --path . --script res://tests/qa_f8b4_vao.gd

const DIR := "res://assets/sprites/opponents/opp_ringue_campeao/opp_ringue_campeao_"


func _caixa(img: Image, fw: int, fh: int, k: int, piv: Vector2) -> Dictionary:
	var x0 := 9999
	var x1 := -9999
	var y0 := 9999
	var y1 := -9999
	var peso := 0
	for y in fh:
		for x in fw:
			var c := img.get_pixel(k * fw + x, y)
			if c.a > 0.5:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
				y0 = mini(y0, y)
				y1 = maxi(y1, y)
				peso += 1
	if peso == 0:
		return {"vazio": true}
	return {"x0": x0 - piv.x, "x1": x1 - piv.x, "y0": y0 - piv.y, "y1": y1 - piv.y, "n": peso}


func _banda(img: Image, fw: int, k: int, piv: Vector2, ya: int, yb: int) -> String:
	var x0 := 9999
	var x1 := -9999
	for y in range(int(piv.y) + ya, int(piv.y) + yb):
		for x in fw:
			if img.get_pixel(k * fw + x, y).a > 0.5:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
	return "x %+d..%+d" % [x0 - piv.x, x1 - piv.x] if x1 >= x0 else "vazio"


func _initialize() -> void:
	var folhas := {"idle": [112, 104, 4, Vector2(56, 98)], "entrance": [128, 136, 2, Vector2(64, 130)],
		"transform": [128, 136, 8, Vector2(64, 130)], "chains": [128, 136, 4, Vector2(64, 130)]}
	for nome in folhas:
		var f: Array = folhas[nome]
		var img := Image.load_from_file(ProjectSettings.globalize_path(DIR + nome + ".png"))
		print("%s: %dx%d (esperado %dx%d)" % [nome, img.get_width(), img.get_height(), f[0] * f[2], f[1]])
		for k in f[2]:
			var c := _caixa(img, f[0], f[1], k, f[3])
			if c.has("vazio"):
				print("  [%d] vazio" % k)
			else:
				print("  [%d] x %+d..%+d (centro %+.1f)  y %+d..%+d  px=%d" % [k, c.x0, c.x1, (c.x0 + c.x1) / 2.0, c.y0, c.y1, c.n])
	print("-- bandas (cabeca y-90..-70 | tronco -70..-35 | pernas -35..0), por quadro")
	for nome in ["idle", "entrance", "transform"]:
		var f2: Array = folhas[nome]
		var img2 := Image.load_from_file(ProjectSettings.globalize_path(DIR + nome + ".png"))
		for k in f2[2]:
			print("  %s[%d] cabeca %s | tronco %s | pernas %s" % [nome, k, _banda(img2, f2[0], k, f2[3], -92, -70), _banda(img2, f2[0], k, f2[3], -70, -35), _banda(img2, f2[0], k, f2[3], -35, 0)])
	quit(0)
