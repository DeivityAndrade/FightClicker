extends SceneTree
## QA P2f, critério de convites/sorteio. Roda na main e no branch (compara as saídas, normalizando "pegada" e "medida" -> "spar", a mesma vaga).
##  SEQ/INST: 10 h de sala ignorando tudo, por arte, com e sem AQUECIDO guardado: convites/h, instantes e tipos.
##  SORTEIO_PURO: convite_sortear nas listas SEM pegada: mesmo hash na main e no branch (quem não é do JJ).
##  G1-G10: tabela do design §4.3 (só no branch). RUNS: maior sequência de uma mesma vaga no JJ.
## godot --headless --path . --script res://tests/qa_p2f_convites.gd
const GS := preload("res://scripts/game_state.gd")
var erros := 0


func ck(c: bool, t: String) -> void:
	if not c:
		erros += 1
		print("FAIL  " + t)


func novo(camp: int, arte: String) -> Node:
	var g: Node = GS.new()
	var pasta := "user://test/qa_p2f_conv_%d_%s/" % [camp, arte]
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


func _vaga(g: Node, k: String) -> String:
	return g.convite_vaga(k) if g.has_method("convite_vaga") else ("train" if k in ["spar", "pads", "medida", "pegada"] else k)


func _initialize() -> void:
	await process_frame
	var g0 := novo(1, "bjj")
	var tem: bool = g0.minigames != null and not g0.minigames.vazio and g0.minigames.get("pegada") != null and not g0.minigames.get("pegada").is_empty()
	g0.aguardar_motivo()
	g0.free()
	print("TEM_PEGADA ", tem)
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
			var norm := seq.map(func(k): return "spar" if k in ["medida", "pegada"] else k)
			var corr := 1
			var maxv := 1
			for i in range(1, seq.size()):
				corr = corr + 1 if _vaga(g, seq[i]) == _vaga(g, seq[i - 1]) else 1
				maxv = maxi(maxv, corr)
			ck(maxv <= 2 or arte == "", "arte=%s warm=%s: nunca 3 da mesma vaga seguidos (maior %d)" % [arte, str(warm), maxv])
			var n_peg: int = seq.count("pegada")
			var n_train: int = seq.count("spar") + seq.count("pads") + seq.count("medida") + n_peg
			print("SEQ arte=%s warm=%s n=%d por_hora=%.2f vaga_max=%d pegada=%d/%d treino  normalizado=%s" % [arte, str(warm), seq.size(), seq.size() / 10.0, maxv, n_peg, n_train, ",".join(PackedStringArray(norm.slice(0, 40)))])
			print("INST arte=%s warm=%s %s" % [arte, str(warm), str(inst.slice(0, 40))])
			if arte != "bjj":
				ck(n_peg == 0, "arte=%s: nenhuma 'pegada' para quem não é do JJ" % arte)
			g.aguardar_motivo()
			g.free()
	# sorteio puro sem pegada (quem não é do JJ)
	var gs := novo(1, "bjj")
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var h := 5381
	var n := 0
	for lista in [["spar", "demo"], ["demo"], ["spar"], ["spar", "pads", "demo"], ["spar", "medida", "demo"]]:
		for ultimo in ["", "spar", "demo", "pads", "medida"]:
			for seg in [0, 1, 2]:
				for warm in [false, true]:
					for i in 8000:
						var r: String = gs.convite_sortear(lista, ultimo, seg, warm, rng.randf())
						h = (h * 33 + hash(r)) & 0x7fffffff
						n += 1
	print("SORTEIO_PURO n=%d hash=%d" % [n, h])
	if tem:
		var E := ["spar", "pegada", "demo"]
		var casos := [[E, "", 0, false, 0.24, "spar"], [E, "", 0, false, 0.26, "pegada"], [E, "", 0, false, 0.51, "demo"],
			[E, "pegada", 1, false, 0.20, "spar"], [E, "pegada", 1, false, 0.30, "pegada"], [E, "", 0, true, 0.00, "demo"],
			[E, "demo", 2, true, 0.30, "spar"], [E, "demo", 2, true, 0.70, "pegada"], [E, "pegada", 2, false, 0.40, "demo"],
			[E, "spar", 1, false, 0.40, "demo"]]
		for i in casos.size():
			var c: Array = casos[i]
			var r2: String = gs.convite_sortear(c[0], c[1], c[2], c[3], c[4])
			ck(r2 == c[5], "G%d: esperado %s veio %s" % [i + 1, c[5], r2])
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 7
		var ultimo := ""
		var seg := 0
		var maxrun := 0
		var warm2 := false
		var cnt := {"spar": 0, "pegada": 0, "demo": 0}
		for i in 300000:
			if i % 50 == 0:
				warm2 = rng2.randf() < 0.3
			var r3: String = gs.convite_sortear(E, ultimo, seg, warm2, rng2.randf())
			ck(r3 in E, "sorteio fora da lista: %s" % r3)
			var mesma: bool = ultimo != "" and gs.convite_vaga(r3) == gs.convite_vaga(ultimo)
			seg = mini(seg + 1, 2) if mesma else 1
			maxrun = maxi(maxrun, seg)
			ultimo = r3
			cnt[r3] += 1
		print("RUNS_JJ maior_corrida_de_vaga=%d contagem=%s" % [maxrun, str(cnt)])
		ck(maxrun <= 2, "nunca 3 da mesma vaga")
		# "mesma vaga da main": com a pegada trocada por spar na lista da main, a VAGA sorteada tem de ser a mesma, mesmos u/ultimo/seg/warm
		var main_vaga_ok := true
		var rng3 := RandomNumberGenerator.new()
		rng3.seed = 11
		var Em := ["spar", "demo"]
		for i in 200000:
			var u := rng3.randf()
			var ult: String = ["", "spar", "pegada", "demo"][rng3.randi() % 4]
			var sg := rng3.randi() % 3
			var wm := rng3.randf() < 0.5
			var ra: String = gs.convite_sortear(E, ult, sg, wm, u)
			var ult_m := "spar" if ult == "pegada" else ult
			var rm: String = gs.convite_sortear(Em, ult_m, sg, wm, u)
			if _vaga(gs, ra) != _vaga(gs, rm):
				main_vaga_ok = false
		ck(main_vaga_ok, "JJ: a VAGA sorteada com pegada = a vaga da lista da main (200.000 sorteios)")
	gs.aguardar_motivo()
	gs.free()
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
