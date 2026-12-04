extends SceneTree
## 8b3 (correção do QA, bug 3): o ouro da chave do Ringue marca só o degrau ATUAL.
## Lê assets/sprites/ringue/ui_ringue_bracket.png (com o degrau 3 dourado), apaga o ouro do degrau 3 (moldura, rótulo, estrelinha)
## e grava ui_ringue_atual_1..3.png (300x160, transparente) com a moldura + rótulo "DEGRAU n" em ouro para a UI pôr por cima do degrau atual.
## Rodar uma vez: Godot --headless --path . --script res://tools/art/ajuste_chave_atual.gd  (idempotente: se o degrau 3 já está cinza, só refaz os overlays).
const DIR := "res://assets/sprites/ringue/"
const SLOTS := [Vector2i(22, 98), Vector2i(132, 62), Vector2i(242, 26)]
const GOLD := {"e0a040": "8f8890", "f5d26b": "b8b0aa", "9a5f36": "6b6570"}   # y0->g2, y1->g3, br2->g1
const GREY := {"8f8890": "e0a040", "b8b0aa": "f5d26b", "6b6570": "9a5f36"}


func _hex(c: Color) -> String:
	return c.to_html(false)


func _initialize() -> void:
	var path := ProjectSettings.globalize_path(DIR + "ui_ringue_bracket.png")
	var im := Image.load_from_file(path)
	im.convert(Image.FORMAT_RGBA8)
	var d1 := Color("2a2233")
	# 1) tira o ouro do degrau 3
	var s3: Vector2i = SLOTS[2]
	var cobre := Rect2i(s3.x - 2, s3.y - 12, 36 + 4 + 14, 36 + 14)  # moldura + rótulo + estrelinha (x+44,y+4)
	for y in range(cobre.position.y, cobre.end.y):
		for x in range(cobre.position.x, cobre.end.x):
			var h := _hex(im.get_pixel(x, y))
			if GOLD.has(h):
				var estrela := absi(x - (s3.x + 44)) + absi(y - (s3.y + 4)) <= 3 and (x == s3.x + 44 or y == s3.y + 4)
				im.set_pixel(x, y, d1 if estrela else Color(GOLD[h]))
	# 2) overlays dourados por degrau: a moldura (anel) e o rótulo, recoloridos a partir do cinza
	for i in 3:
		var p: Vector2i = SLOTS[i]
		var ov := Image.create(300, 160, false, Image.FORMAT_RGBA8)
		ov.fill(Color(0, 0, 0, 0))
		var regioes := [Rect2i(p.x, p.y, 36, 36), Rect2i(p.x - 10, p.y - 11, 56, 9)]
		for r in regioes:
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					if r == regioes[0] and Rect2i(p.x + 1, p.y + 1, 34, 34).has_point(Vector2i(x, y)):
						continue
					var h := _hex(im.get_pixel(x, y))
					if GREY.has(h):
						ov.set_pixel(x, y, Color(GREY[h]))
		for dd in [Vector2i(0, -3), Vector2i(0, 3), Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, 0)]:
			ov.set_pixel(p.x + 44 + dd.x, p.y + 4 + dd.y, Color("f5d26b"))
		ov.save_png(ProjectSettings.globalize_path(DIR + "ui_ringue_atual_%d.png" % (i + 1)))
	im.save_png(path)
	print("ok: chave sem ouro fixo + 3 overlays")
	quit()
