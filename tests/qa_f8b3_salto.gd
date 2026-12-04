extends SceneTree
## QA 8b3: caixa dos pixels (relativa ao pivo) do ultimo quadro da transformacao vs 1o quadro do idle.
var M: Dictionary
func _caixa(nome: String, quadro: int) -> Array:
	var s: Dictionary = M.sprites[nome]
	var img := Image.load_from_file(ProjectSettings.globalize_path(str(s.file)))
	var n := int(s.get("frames", 1))
	var w := img.get_width() / n
	var h := img.get_height()
	var pv = s.get("pivot", [w / 2, h])
	var x0 := 9999; var x1 := -1; var y0 := 9999; var y1 := -1
	for y in h:
		for x in w:
			if img.get_pixel(quadro * w + x, y).a > 0.1:
				x0 = mini(x0, x); x1 = maxi(x1, x); y0 = mini(y0, y); y1 = maxi(y1, y)
	return ["x %d..%d" % [x0 - int(pv[0]), x1 - int(pv[0])], "y %d..%d" % [y0 - int(pv[1]), y1 - int(pv[1])], "frame %dx%d pivot %s n=%d" % [w, h, str(pv), n]]
func _initialize() -> void:
	await process_frame
	M = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
	for id in ["opp_ringue_lobo", "opp_ringue_vampiro"]:
		var a: Dictionary = M.by_data_id[id].actions
		var t: String = a.transform
		var n := int(M.sprites[t].frames)
		print(id, " peak_frame=", M.sprites[t].get("peak_frame"), " frames=", n)
		print("  idle[0]        ", _caixa(str(a.idle), 0))
		print("  transform[last]", _caixa(t, n - 1))
		print("  transform[peak]", _caixa(t, int(M.sprites[t].peak_frame)))
		print("  entrance[0]    ", _caixa(str(a.entrance), 0))
	quit(0)
