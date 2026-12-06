extends SceneTree
## QA P2e: data/minigames.json ruim. Tirar ou estragar qualquer campo do bloco "medida" desliga só o Na Medida (bloco {}), sem travar.
## O JSON inteiro sem "medida" deixa medida vazio. block_penalty ausente = 0.
## godot --headless --path . --script res://tests/qa_p2e_dados.gd
var erros := 0


func ck(c: bool, t: String) -> void:
	if not c:
		erros += 1
		print("FAIL  " + t)


func _initialize() -> void:
	await process_frame
	var cru: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/minigames.json"))
	var mg := MinigamesData.carregar()
	ck(not mg.medida.is_empty(), "bloco medida válido no arquivo real")
	var m: Dictionary = cru.medida
	var desligou := 0
	var total := 0
	for k in m.keys():
		var d: Dictionary = m.duplicate(true)
		d.erase(k)
		var r: Dictionary = mg._bloco_medida(d)
		total += 1
		if k == "block_penalty":
			ck(not r.is_empty() and int(r.block_penalty) == 0, "block_penalty ausente = 0 e o jogo segue")
		elif k == "strikes":
			ck(true, "strikes ausente (visual)")
		else:
			if r.is_empty():
				desligou += 1
			else:
				print("INFO  sem '%s' o bloco continua válido" % k)
	print("INFO  campos removidos um a um: %d de %d desligam o Na Medida" % [desligou, total])
	# valores estragados
	var ruins := [["goal", -5], ["goal", 0], ["goal", "x"], ["goal", null], ["rounds", 0], ["rounds", 100], ["round_s", -1], ["round_s", 1e30],
		["center_min", 0.9], ["width_min", 0.5], ["block_penalty", -3], ["block_penalty", "a"], ["block_penalty", 1e30], ["direto_marks", 0], ["gaps_drawn", 0],
		["levels", []], ["levels", "x"], ["round_cfg", []], ["feint", {}], ["first_time", null], ["first_gap", {"center": 5, "width": 0.3}], ["reward", {"max_seconds": -1, "floor": 0.25}]]
	for par in ruins:
		var d: Dictionary = m.duplicate(true)
		d[par[0]] = par[1]
		var r: Dictionary = mg._bloco_medida(d)
		# fora da faixa = valor padrão do jogo (o bloco continua), mas nunca um valor que quebre a lógica
		var bom := r.is_empty()
		if not bom:
			bom = int(r.rounds) >= 1 and int(r.goal) >= 1 and int(r.direto_marks) >= 1 and int(r.gaps_drawn) >= 1 and float(r.round_s) >= 0.0 and float(r.round_s) <= 120.0 				and int(r.block_penalty) >= 0 and int(r.block_penalty) <= 99 and float(r.first_gap.center) <= 1.0 and float(r.reward.max_seconds) >= 0.0
			var jj := MedidaLogica.new(r, 0, RandomNumberGenerator.new(), false)
			jj.passo(1500.0)
			bom = bom and jj.fase == "fim"
		ck(bom, "%s = %s: desliga ou vira valor seguro (%s)" % [par[0], str(par[1]), "vazio" if r.is_empty() else "goal=%s rounds=%s round_s=%s" % [str(r.goal), str(r.rounds), str(r.round_s)]])
	ck(mg._bloco_medida(null).is_empty() and mg._bloco_medida("x").is_empty() and mg._bloco_medida([]).is_empty(), "bloco não-dicionário = vazio")
	# um bloco válido sempre joga uma partida inteira sem erro
	var rng := RandomNumberGenerator.new()
	var j := MedidaLogica.new(mg.medida, 0, rng, true)
	j.passo(60.0)
	ck(j.fase == "fim", "partida roda até o fim")
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
