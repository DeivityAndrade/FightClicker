extends "res://tests/test_fase8b1.gd"
## QA 8b1: tenta quebrar a liga nacional (save antigo, save editado ruim, estudo do James, lutas em sequencia). Tudo em user://test/.


func rodar_testes() -> void:
	dados = FightData.carregar()
	gym = GymData.carregar()
	_q_antigo_na_academia()
	_q_save_ruim()
	_q_estudo_dois_tipos_mesma_campanha()
	_q_sequencia_longa()
	_q_perde_para_campeao()


func _q_antigo_na_academia() -> void:
	var gs := _novo("qa_ant_gym", "boxing")
	gs.lutas.calendario["seconds_per_day"] = 30.0
	gs.indice_escada = 10
	gs.local_id = "gym"
	gs.permanente["regional_belts"] = 1
	gs.fight_day = -1
	gs.dinheiro = 0.0
	checar_igual(gs.estado_escada(), "move", "academia depois do James: move")
	var d0: int = gs.dia_campanha()
	for i in 200:
		gs.tick(5.0)
	checar_igual(gs.dia_campanha(), d0, "relogio parado sem mudar (dia %d -> %d)" % [d0, gs.dia_campanha()])
	checar(not gs.mudar(), "sem dinheiro nao muda")
	checar_igual(gs.estado_escada(), "move", "continua move sem dinheiro")
	var info: Dictionary = gs.proximo_adversario()
	checar(info.is_empty(), "proximo_adversario vazio no gym (pede mudanca)")
	var p: Dictionary = gs.previa()
	checar(p is Dictionary, "previa no 'move' nao quebra")
	gs.dinheiro = 1.0e12
	checar(gs.mudar(), "com dinheiro muda")
	checar_igual(gs.local_id, "center", "no centro")
	var salvo: Dictionary = gs.para_save()
	gs.aplicar_save(salvo)
	checar_igual(gs.indice_escada, 10, "roundtrip indice")
	_liberar(gs)


func _q_save_ruim() -> void:
	var lixos: Array = [null, "x", [], -5, 1.0e30, {}, true, {"a": 1}, 1.5, -1.0e30]
	var n := 0
	for lixo in lixos:
		var gs := _novo("qa_ruim_%d" % n, "boxing")
		gs.indice_escada = 11
		gs.local_id = "center"
		gs.permanente["regional_belts"] = 1
		var e: Dictionary = gs.para_save()
		e.school["rival"] = lixo
		e.career["rival_spoke"] = lixo
		e.permanent["national_belts"] = lixo
		e.permanent["first_national_belt_campaign"] = lixo
		e.career["ladder_index"] = lixo
		e.school["milestones"] = lixo
		gs.aplicar_save(e)
		var ok := true
		var opp: Dictionary = gs.proximo_adversario()
		var p: Dictionary = gs.previa()
		gs.rival()
		gs.james_estudou()
		gs.cinturao_nacional()
		checar(gs.indice_escada >= 0 and gs.indice_escada <= 14, "lixo %s: indice fica na escada (%s)" % [str(lixo), str(gs.indice_escada)])
		checar(int(gs.permanente.get("national_belts", 0)) >= 0, "lixo %s: national_belts >= 0 (%s)" % [str(lixo), str(gs.permanente.get("national_belts"))])
		checar(gs.rival_spoke is Dictionary and gs.rival() is Dictionary, "lixo %s: rival e rival_spoke seguem dicionarios" % str(lixo))
		if not opp.is_empty() and gs.pode_lutar():
			gs.fight_day = 1
			gs.segundos_campanha = 1.0e9
			gs.lutar()
			gs.concluir_luta()
		# 2o roundtrip
		gs.aplicar_save(gs.para_save())
		_liberar(gs)
		n += 1
	# valores pequenos mas absurdos nos contadores
	var g := _novo("qa_ruim_cnt", "boxing")
	var e2: Dictionary = g.para_save()
	e2.school["rival"] = {"met": -3, "school_wins": 9.9e30, "james_wins": "a", "nac_met": -1, "nac_school_wins": -7, "last_win_type": 5, "prev_win_type": [], "last_win_campaign": -2}
	g.aplicar_save(e2)
	var rv: Dictionary = g.rival()
	checar(int(rv.nac_met) >= 0 and int(rv.nac_school_wins) >= 0 and int(rv.last_win_campaign) >= 0, "contadores negativos corrigidos: %s" % str(rv))
	checar_igual(str(rv.last_win_type), "", "tipo numerico vira vazio")
	_liberar(g)
	# national_belts alto com indice baixo (editado): nao deve virar cinturao sem ter vencido
	var g2 := _novo("qa_ruim_belt", "boxing")
	var e3: Dictionary = g2.para_save()
	e3.permanent["national_belts"] = 5
	e3.career["ladder_index"] = 3
	g2.aplicar_save(e3)
	checar(not g2.cinturao_nacional(), "indice 3 nao tem cinturao nacional mesmo com national_belts=5 (so informativo)")
	_liberar(g2)


func _q_estudo_dois_tipos_mesma_campanha() -> void:
	var gs := _gs_no_james("qa_estudo2", "boxing", 1)
	gs.escola["rival"] = {"met": 1, "school_wins": 1, "james_wins": 0, "last_win_type": "shin", "last_win_campaign": 2, "prev_win_type": ""}
	gs._nacional.gravar_vitoria_sobre_james()  # boxe, campanha 3: shin -> prev
	var r: Dictionary = gs.rival()
	checar_igual(str(r.prev_win_type), "shin", "prev = shin")
	checar_igual(str(r.last_win_type), "fast_hands", "last = fast_hands")
	gs.permanente["career_number"] = 3
	gs._nacional.gravar_vitoria_sobre_james()  # de novo na mesma campanha: prev nao pode virar fast_hands
	r = gs.rival()
	checar_igual(str(r.prev_win_type), "shin", "2a vitoria na mesma campanha mantem prev")
	checar_igual(gs.james_estudou(), "shin", "estuda o da campanha anterior (shin), nao o da atual")
	# campanha 4: estuda o da 3
	gs.permanente["career_number"] = 4
	checar_igual(gs.james_estudou(), "fast_hands", "campanha 4: estuda o da campanha 3")
	_liberar(gs)


func _q_sequencia_longa() -> void:
	var gs := _gs_no_james("qa_seq", "bjj", 1)
	gs.indice_escada = 12
	var ganhou := 0
	var perdeu := 0
	for i in 60:
		if gs.escada_completa():
			break
		gs.fight_day = gs.dia_campanha() + 1 if gs.fight_day <= 0 else gs.fight_day
		gs.segundos_campanha = 1.0e9
		var opp: Dictionary = gs.proximo_adversario()
		if opp.is_empty() or not gs.pode_lutar():
			break
		# alterna: forte (ganha) e fraco (perde)
		var f := 1.0e13 if i % 3 != 2 else 1.0e3
		gs.atributos = {"strength": f, "agility": f, "endurance": f}
		gs.lutar()
		var r: Dictionary = gs.concluir_luta()
		if bool(r.win):
			ganhou += 1
		else:
			perdeu += 1
		gs.aplicar_save(gs.para_save())
	var rv: Dictionary = gs.rival()
	checar(int(rv.nac_school_wins) <= int(rv.nac_met), "placar coerente (%d/%d)" % [int(rv.nac_school_wins), int(rv.nac_met)])
	checar(ganhou + perdeu > 0, "lutou %d/%d" % [ganhou, perdeu])
	print("  seq: ganhou %d perdeu %d, indice %d, rival %s" % [ganhou, perdeu, gs.indice_escada, str(rv)])
	_liberar(gs)


func _q_perde_para_campeao() -> void:
	var gs := _gs_no_james("qa_perde", "muay_thai", 2)
	gs.indice_escada = 13
	gs.fight_day = 1
	gs.segundos_campanha = 1.0e9
	gs.atributos = {"strength": 1.0e3, "agility": 1.0e3, "endurance": 1.0e3}
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	checar(not bool(r.win), "fraco perde para o campeao")
	checar(not gs.cinturao_nacional() and int(gs.permanente.get("national_belts", 0)) == 0, "perder nao da cinturao")
	_liberar(gs)
