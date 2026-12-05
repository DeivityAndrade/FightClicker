extends SceneTree
## QA P2b: procura pixels soltos (componentes 8-conexos com <= 3 px) e quadros vazios/cortados nas folhas do campeao. So le.
## godot --headless --path . --script res://tests/qa_p2_pixels.gd


func _initialize() -> void:
	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
	var spr: Dictionary = man.get("sprites", man)
	var total_soltos := 0
	for nome in spr:
		if not str(nome).begins_with("opp_ringue_campeao_"):
			continue
		var e: Dictionary = spr[nome]
		if not e.has("file") or not e.has("frame_size"):
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(str(e.file)))
		if img == null:
			print("%s: sem arquivo" % nome)
			continue
		var fw := int(e.frame_size[0])
		var fh := int(e.frame_size[1])
		var n := int(e.get("frames", img.get_width() / fw))
		if img.get_width() != fw * n or img.get_height() != fh:
			print("TAMANHO: %s imagem %dx%d x manifest %dx%d (%d quadros)" % [nome, img.get_width(), img.get_height(), fw * n, fh, n])
		var rel: PackedStringArray = []
		for k in n:
			var vis := {}
			var comps: Array = []
			var opacos := 0
			var borda := 0
			for y in fh:
				for x in fw:
					if img.get_pixel(k * fw + x, y).a > 0.5:
						opacos += 1
						if x == 0 or y == 0 or x == fw - 1 or y == fh - 1:
							borda += 1
						vis[Vector2i(x, y)] = false
			for p in vis:
				if vis[p]:
					continue
				var pilha: Array = [p]
				vis[p] = true
				var area := 0
				var cx := 0
				var cy := 0
				while not pilha.is_empty():
					var q: Vector2i = pilha.pop_back()
					area += 1
					cx += q.x
					cy += q.y
					for dx in [-1, 0, 1]:
						for dy in [-1, 0, 1]:
							var r := Vector2i(q.x + dx, q.y + dy)
							if vis.has(r) and not vis[r]:
								vis[r] = true
								pilha.append(r)
				if area <= 3:
					comps.append("(%d,%d)a%d" % [cx / area, cy / area, area])
			if opacos == 0:
				rel.append("q%d VAZIO" % k)
			if borda > 0:
				rel.append("q%d toca a borda (%d px)" % [k, borda])
			if not comps.is_empty():
				rel.append("q%d soltos: %s" % [k, " ".join(comps)])
				total_soltos += comps.size()
		if not rel.is_empty():
			print("%s: %s" % [str(nome).trim_prefix("opp_ringue_campeao_"), " | ".join(rel)])
	print("total de componentes soltos (<=3 px): %d" % total_soltos)
	quit(0)
