extends SceneTree
## QA 10c2: explora quais adversarios do dia ativam o plano B O LENCOL (headless). Save so em user://test/.
const GS := preload("res://scripts/game_state.gd")


func _initialize() -> void:
	await process_frame
	var gs: Node = GS.new()
	root.add_child(gs)
	gs.inicializar("user://test/qa10c2_explora/", "res://data/config.json")
	gs.autosave_ativo = false
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	var mundo := {}
	for k in ["night_w1", "night_w2", "night_w3"]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo["night_final"] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}, "world": mundo}
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	gs.local_id = "temple"
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs._atualizar_passiva()
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()
	var n: int = gs.lutas.adversarios.size()
	print("adversarios: ", n)
	for i in n:
		var opp: Dictionary = gs.lutas.adversarios[i]
		var adv: Array = gs._luta._array_adversario(opp)
		var locks: Array = (opp.get("passive", {}) as Dictionary).get("locks", {}).keys() if opp.get("passive", {}) is Dictionary else []
		var usa := []
		for f in [0.3, 1.0, 3.0]:
			var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
			for t in ["aggressive", "defensive", "counter"]:
				if gs._linhagem.motor_para(adv, t, jog) == gs.motor_b:
					usa.append("%.1f/%s" % [f, t.substr(0, 3)])
		print("%2d %-24s loc=%-8s locks=%s planoB=%s" % [i, str(opp.id), str(opp.get("location", "")), str(locks), str(usa)])
	quit(0)
