extends SceneTree
## QA P2f: data/minigames.json ruim. Tirar ou estragar qualquer campo do bloco "pegada" desliga só a Pegada (bloco {}) ou vira valor seguro; a partida roda até o fim.
## godot --headless --path . --script res://tests/qa_p2f_dados.gd
var erros := 0


func ck(c: bool, t: String) -> void:
	if not c:
		erros += 1
		print("FAIL  " + t)


func _fim_ok(r: Dictionary) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var jj := PegadaLogica.new(r, 0, rng, false)
	jj.passo(500.0)
	if jj.fase != "fim":
		return false
	# e com o botão segurado
	var j2 := PegadaLogica.new(r, 5, rng, true)
	for i in 60000:
		if j2.fase == "fim":
			break
		j2.segurar(true)
		j2.passo(0.02)
	return j2.fase == "fim"


func _initialize() -> void:
	await process_frame
	var cru: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/minigames.json"))
	var mg := MinigamesData.carregar()
	ck(not mg.pegada.is_empty(), "bloco pegada válido no arquivo real")
	var m: Dictionary = cru.pegada
	var desligou := 0
	var total := 0
	for k in m.keys():
		var d: Dictionary = m.duplicate(true)
		d.erase(k)
		var r: Dictionary = mg._bloco_pegada(d)
		total += 1
		if r.is_empty():
			desligou += 1
		else:
			print("INFO  sem '%s' o bloco continua válido" % k)
			ck(_fim_ok(r), "sem '%s': partida roda até o fim" % k)
	print("INFO  campos removidos um a um: %d de %d desligam a Pegada" % [desligou, total])
	var ruins := [["goal", -5], ["goal", 0], ["goal", "x"], ["goal", null], ["rounds", 0], ["rounds", 100], ["rounds", -1], ["wins_needed", 0], ["wins_needed", 99],
		["round_s", -1], ["round_s", 1e30], ["round_s", 0], ["countdown_s", -2], ["countdown_s", 1e9], ["break_s", -1], ["fill_s", 0], ["fill_s", -1], ["drain_s", 0],
		["grip_s", -1], ["grip_s", 1e9], ["start_fill", 2.0], ["start_fill", -1], ["start_fill", 1.0], ["m_min", 0.95], ["m_max", 0.05], ["min_shift", 5.0],
		["min_shift", -1], ["up_acc", 0], ["up_acc", 1e9], ["down_acc", 0], ["v_max", 0], ["v_max", 1e9], ["moves_drawn", 0], ["moves_drawn", -4], ["moves_drawn", 1e9],
		["pos_speed", []], ["pos_speed", [0, 0, 0]], ["pos_speed", "x"], ["positions", 0], ["positions", 99], ["dart_mult", 0], ["dart_mult", 1e9],
		["pass_s", -1], ["sweep_s", 1e30], ["levels", []], ["levels", "x"], ["levels", [{}]], ["aula", {"center": 5, "hold_s": 1e9}], ["aula", null],
		["first_time", null], ["first_time", {"slow_mult": 0}], ["reward", {"max_seconds": -1, "floor": 0.25}], ["reward", {}]]
	for par in ruins:
		var d: Dictionary = m.duplicate(true)
		d[par[0]] = par[1]
		var r: Dictionary = mg._bloco_pegada(d)
		var bom := r.is_empty()
		var txt := "vazio"
		if not bom:
			txt = "goal=%s rounds=%s round_s=%s wins=%s" % [str(r.goal), str(r.rounds), str(r.round_s), str(r.wins_needed)]
			bom = int(r.rounds) >= 1 and int(r.wins_needed) >= 1 and int(r.wins_needed) <= int(r.rounds) and int(r.goal) >= 1 and float(r.round_s) >= 0.0 and float(r.round_s) <= 120.0 \
				and float(r.fill_s) > 0.0 and float(r.drain_s) > 0.0 and float(r.up_acc) > 0.0 and int(r.positions) >= 1 and _fim_ok(r)
		ck(bom, "%s = %s: desliga ou vira valor seguro (%s)" % [par[0], str(par[1]), txt])
	ck(mg._bloco_pegada(null).is_empty() and mg._bloco_pegada("x").is_empty() and mg._bloco_pegada([]).is_empty(), "bloco não-dicionário = vazio")
	# convite: sem pegada no data -> JJ cai no Choque/Demonstração (nunca "pegada")
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
