extends "res://tests/test_base.gd"
const GS := preload("res://scripts/game_state.gd")


func rodar_testes() -> void:
	for lenda in [100, 120]:
		var gs: Node = GS.new()
		gs.inicializar(pasta_limpa("qa_rua%d" % lenda), "res://data/config.json")
		gs.autosave_ativo = false
		gs.pular_abertura()
		gs.permanente["career_number"] = 12
		gs.permanente["regional_belts"] = 1
		gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
		gs.escola.milestones["regional_league_opened"] = {"campaign": 8, "version": 1}
		gs.permanente["black_cat"] = {"legend": lenda, "rounds": 20, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3}
		for _i in 600:
			if gs.capuz_info().get("clickable", false):
				break
			gs.tick(1.0)
		var ir: Dictionary = gs.ronda_ir()
		print("lenda %d: nivel %d layers=%s" % [lenda, gs.lenda().level, str(ir.get("layers"))])
		checar(not ir.is_empty(), "ronda_ir")
		gs.ronda_concluir()
		gs.ronda_voltar()
		gs.aguardar_motivo()
		gs.free()
