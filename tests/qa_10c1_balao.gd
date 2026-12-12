extends SceneTree
func _initialize() -> void:
	await process_frame
	var b = load("res://ui/balao.gd").new()
	root.add_child(b)
	await process_frame
	var ok_a = b.mostrar("t1", "rival", "oi tudo bem", Vector2(200, 150))
	print("sem timbre: ok=%s timbre=%s" % [ok_a, b._timbre])
	b.timbre_fala = "visitor"
	var ok_b = b.mostrar("t2", "rival", "oi tudo bem", Vector2(200, 150))
	print("com timbre: ok=%s timbre=%s" % [ok_b, b._timbre])
	b.timbre_fala = ""
	var ok_c = b.mostrar("t3", "rival", "oi tudo bem", Vector2(200, 150))
	print("depois: ok=%s timbre=%s" % [ok_c, b._timbre])
	b.timbre_fala = ""
	b.mostrar("t4", "coach", "oi tudo bem", Vector2(200, 150))
	print("coach: timbre=%s" % b._timbre)
	quit()
