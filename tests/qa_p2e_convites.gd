extends SceneTree
## QA P2e, critério de convites/sorteio. Roda na main e no branch (compara as saídas).
##  SEQ/INST: 10 h de sala ignorando tudo, por arte, com e sem AQUECIDO guardado: convites/h, instantes e tipos (Boxe: no branch "medida" divide a vaga de "spar").
##  SORTEIO_PURO: convite_sortear nas listas SEM medida: tem de dar o mesmo hash na main e no branch.
##  M1-M10: tabela do design §7.3 (só no branch). RUNS: maior sequência de uma mesma vaga e de Demonstrações no Boxe.
## godot --headless --path . --script res://tests/qa_p2e_convites.gd
const GS := preload("res://scripts/game_state.gd")
var erros := 0


func ck(c: bool, t: String) -> void:
	if not c:
		erros += 1
		print("FAIL  " + t)


func novo(camp: int, arte: String) -> Node:
	var g: Node = GS.new()
	var pasta := "user://test/qa_p2e_conv_%d_%s/" % [camp, arte]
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
	return g.convite_vaga(k) if g.has_method("convite_vaga") else ("train" if k in ["spar", "pads", "medida"] else k)


func _initialize() -> void:
	await process_frame
	var tem_medida := false
	var g0 := novo(1, "boxing")
	tem_medida = g0.minigames != null and not g0.minigames.vazio and g0.minigames.get("medida") != null and not g0.minigames.get("medida").is_empty()
	g0.aguardar_motivo()
	g0.free()
	print("TEM_MEDIDA ", tem_medida)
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
			var norm := seq.map(func(k): return "spar" if k == "medida" else k)
			var corr := 1
			var maxv := 1
			var maxd := 1
			var rd := 1
			for i in range(1, seq.size()):
				corr = corr + 1 if _vaga(g, seq[i]) == _vaga(g, seq[i - 1]) else 1
				maxv = maxi(maxv, corr)
				rd = rd + 1 if seq[i] == "demo" and seq[i - 1] == "demo" else 1
				maxd = maxi(maxd, rd)
			ck(maxv <= 2 or arte == "", "arte=%s warm=%s: nunca 3 da mesma vaga seguidos (maior %d)" % [arte, str(warm), maxv])
			var n_med: int = seq.count("medida")
			var n_train: int = seq.count("spar") + seq.count("pads") + n_med
			print("SEQ arte=%s warm=%s n=%d por_hora=%.2f vaga_max=%d medida=%d/%d treino  normalizado=%s" % [arte, str(warm), seq.size(), seq.size() / 10.0, maxv, n_med, n_train, ",".join(PackedStringArray(norm.slice(0, 40)))])
			print("BRUTO arte=%s warm=%s %s" % [arte, str(warm), ",".join(PackedStringArray(seq.slice(0, 40)))])
			print("INST arte=%s warm=%s %s" % [arte, str(warm), str(inst.slice(0, 40))])
			if arte != "boxing":
				ck(n_med == 0, "arte=%s: nenhum 'medida' para quem não é do Boxe" % arte)
			g.aguardar_motivo()
			g.free()
	# sorteio puro sem medida
	var gs := novo(1, "boxing")
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var h := 5381
	var cont := {}
	var n := 0
	for lista in [["spar", "demo"], ["demo"], ["spar"]]:
		for ultimo in ["", "spar", "demo"]:
			for seg in [0, 1, 2]:
				for warm in [false, true]:
					for i in 20000:
						var r: String = gs.convite_sortear(lista, ultimo, seg, warm, rng.randf())
						h = (h * 33 + hash(r)) & 0x7fffffff
						n += 1
						cont[r] = int(cont.get(r, 0)) + 1
	print("SORTEIO_PURO n=%d hash=%d cont=%s" % [n, h, str(cont)])
	if tem_medida:
		# M1..M10 do design §7.3
		var E := ["spar", "medida", "demo"]
		var casos := [[E, "", 0, false, 0.24, "spar"], [E, "", 0, false, 0.26, "medida"], [E, "", 0, false, 0.51, "demo"],
			[E, "medida", 1, false, 0.20, "spar"], [E, "medida", 1, false, 0.30, "medida"], [E, "", 0, true, 0.00, "demo"],
			[E, "demo", 2, true, 0.30, "spar"], [E, "demo", 2, true, 0.70, "medida"], [E, "medida", 2, false, 0.40, "demo"],
			[E, "spar", 1, false, 0.40, "demo"]]
		for i in casos.size():
			var c: Array = casos[i]
			var r2: String = gs.convite_sortear(c[0], c[1], c[2], c[3], c[4])
			ck(r2 == c[5], "M%d: esperado %s veio %s" % [i + 1, c[5], r2])
		# sorteio com medida: nunca devolve fora da lista; 3 iguais encadeado (estado da P2d)
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 7
		var ultimo := ""
		var seg := 0
		var maxrun := 0
		var warm2 := false
		var cnt := {"spar": 0, "medida": 0, "demo": 0}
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
		print("RUNS_BOXE maior_corrida_de_vaga=%d contagem=%s" % [maxrun, str(cnt)])
		ck(maxrun <= 2, "nunca 3 da mesma vaga")
		# quem não é do Boxe: eleg sem medida dá o mesmo id mesmo com "medida" no data (já está em SORTEIO_PURO); aqui, lista com pads
		var h2 := 5381
		var rng3 := RandomNumberGenerator.new()
		rng3.seed = 5
		for i in 200000:
			var u := rng3.randf()
			var ult: String = ["", "spar", "pads", "demo"][rng3.randi() % 4]
			var sg := rng3.randi() % 3
			var wm := rng3.randf() < 0.5
			var ra: String = gs.convite_sortear(["spar", "pads", "demo"], ult, sg, wm, u)
			h2 = (h2 * 33 + hash(ra)) & 0x7fffffff
		print("SORTEIO_PADS hash=%d" % h2)
	gs.aguardar_motivo()
	gs.free()
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
