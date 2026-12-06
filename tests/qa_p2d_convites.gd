extends SceneTree
## QA P2d, critério 2: roda IGUAL na main e no branch. Imprime
##  (a) convites por hora de sala (10 h, ignorando tudo) para 4 estados: sem arte, boxing, bjj, muay_thai, e a sequência de tipos;
##  (b) o sorteio puro (convite_sortear) para todo (eleg, último, seguidos, warm) x 20.000 u, em listas sem "pads" -> hash;
##  (c) o instante (room_s) de cada convite: tem de ser igual main x branch.
## godot --headless --path . --script res://tests/qa_p2d_convites.gd
const GS := preload("res://scripts/game_state.gd")


func novo(camp: int, arte: String) -> Node:
	var g: Node = GS.new()
	var pasta := "user://test/qa_p2d_conv_%d_%s/" % [camp, arte]
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + f)
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["career_number"] = camp
	if arte != "":
		g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
		g.escolher_arte(arte)
	g._gravar_marco("garage_saved", {}, false)
	return g


func _initialize() -> void:
	await process_frame
	for arte in ["", "boxing", "bjj", "muay_thai"]:
		for warm in [false, true]:
			var g := novo(1, arte)
			var seq: Array = []
			var inst: Array = []
			var visto := false
			var t := 0.0
			while t < 36000.0:
				if warm:
					g.convite["warm"] = true
				g.tick(0.1)
				g._balao = {}
				t += 0.1
				if g.convite.open != "" and not visto:
					visto = true
					seq.append(str(g.convite.open))
					inst.append(int(round(float(g.convite.open_since))))
				elif g.convite.open == "":
					visto = false
			print("SEQ arte=%s warm=%s n=%d por_hora=%.2f tipos=%s" % [arte, str(warm), seq.size(), seq.size() / 10.0, ",".join(PackedStringArray(seq.slice(0, 40)))])
			print("INST arte=%s warm=%s %s" % [arte, str(warm), str(inst.slice(0, 40))])
			g.aguardar_motivo()
			g.free()
	# primeiros convites de cada campanha, por arte
	for arte in ["boxing", "muay_thai"]:
		var firsts: Array = []
		for c in range(1, 9):
			var g2 := novo(c, arte)
			var k := ""
			for i in 8000:
				g2.tick(0.1)
				g2._balao = {}
				if g2.convite.open != "":
					k = str(g2.convite.open)
					break
			firsts.append(k)
			g2.aguardar_motivo()
			g2.free()
		print("PRIMEIROS arte=%s %s" % [arte, ",".join(PackedStringArray(firsts))])
	# sorteio puro, listas sem pads, hash de todos os resultados
	var gs := novo(1, "boxing")
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var listas := [["spar", "demo"], ["demo"], ["spar"]]
	var h := 5381
	var cont := {}
	var n := 0
	for lista in listas:
		for ultimo in ["", "spar", "demo"]:
			for seg in [0, 1, 2]:
				for warm in [false, true]:
					for i in 20000:
						var u := rng.randf()
						var r: String = gs.convite_sortear(lista, ultimo, seg, warm, u)
						h = (h * 33 + hash(r)) & 0x7fffffff
						n += 1
						cont[r] = int(cont.get(r, 0)) + 1
	print("SORTEIO_PURO n=%d hash=%d cont=%s" % [n, h, str(cont)])
	quit(0)
