extends "res://tests/test_base.gd"
## QA do P1d: cenários que o test_polimento1d.gd não cobre. Só pastas de user://test/.

const GameStateScript := preload("res://scripts/game_state.gd")


func _abrir(pasta: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.dados.crit_chance = 0.0
	return gs


func _novo(nome: String) -> Node:
	return _abrir(pasta_limpa(nome))


func _salvo(nome: String, career: Dictionary, perm: Dictionary = {}) -> Node:
	var pasta := pasta_limpa(nome)
	_abrir(pasta).free()
	var p := {"legacy_total": 0, "career_number": 2, "skill_nodes": [], "arts_unlocked": []}
	p.merge(perm, true)
	var d := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": {"career": career, "permanent": p, "ending": null}}
	escrever(pasta + "save.json", JSON.stringify(d))
	return _abrir(pasta)


func rodar_testes() -> void:
	# ---- save sem campos / extremos
	var g := _salvo("qa_antigo", {"money": 5.0})
	checar(g.aulas_escolinha == 0 and g.reforcos_comprados.is_empty() and g.nivel_metronomo == 0, "v13 antigo abre zerado")
	g.free()
	g = _salvo("qa_neg", {"school_classes": -5, "school_gear": -1, "crew_click_upgrades": -2, "crew_upgrades": "x"})
	checar(g.aulas_escolinha == 0 and g.material_escolinha == 0 and g.grito_melhorias == 0 and g.reforcos_comprados.is_empty(), "negativos e tipo errado viram 0")
	g.free()
	g = _salvo("qa_nan", {"school_classes": 1e30, "school_gear": "9999999999", "crew_click_upgrades": 99, "crew_upgrades": [null, [], {}, "crew_up_neighbor", "crew_up_neighbor"]})
	checar(g.aulas_escolinha == 1000000, "aulas 1e30 limitadas a 1e6 (%d)" % g.aulas_escolinha)
	checar(g.material_escolinha == 0 and g.grito_melhorias == 0 and g.reforcos_comprados == ["crew_up_neighbor"], "lixo misto tratado")
	var i: Dictionary = g.aula_info()
	g.local_id = "gym"
	i = g.aula_info()
	print("aula com 1e6 aulas: custo=%s estado=%s legado_total=%s pote=%s" % [str(i.get("cost")), str(i.get("state")), str(i.get("legacy_total")), g.legado_em_jogo()])
	g.treino = 1.0e300
	checar(not g.dar_aula(), "com 1e6 aulas (custo inf) não dá aula")
	g.free()
	g = _salvo("qa_megafone", {"crew_click_upgrades": 1})
	checar(g.grito_melhorias == 0, "Megafone sem Grito no save é zerado")
	g.free()
	g = _salvo("qa_megafone2", {"crew_click_upgrades": 1, "crew_click_bought": true})
	print("megafone com flag crew_click_bought: %d (chave pode ter outro nome)" % g.grito_melhorias)
	g.free()

	# ---- Metrônomo no save fora do centro / sem nó
	g = _salvo("qa_metro", {"metronome_level": 8, "location": "garage"})
	print("metro nivel 8 salvo na garagem sem nós: nivel=%d local=%s cap=%d" % [g.nivel_metronomo, g.local_id, g.metronomo_cap()])
	var socos0: float = g.producao_total()
	g.free()

	# ---- reforço duas vezes, sem Treino, sem quantidade
	g = _novo("qa_ref")
	g.local_id = "gym"
	g.geradores["neighbor_kid"] = 100
	g.treino = 1.0e12
	var r1: bool = g.comprar_reforco("crew_up_neighbor")
	var t1: float = g.treino
	var r2: bool = g.comprar_reforco("crew_up_neighbor")
	checar(r1 and not r2 and g.treino == t1 and g.reforcos_comprados.size() == 1, "reforço duas vezes: só cobra uma")
	checar(not g.comprar_reforco("id_que_nao_existe") and not g.comprar_reforco(""), "reforço inexistente recusado")
	g.geradores["retired_uncle"] = 0
	checar(not g.comprar_reforco("crew_up_uncle"), "reforço sem o gerador recusado")
	# aula/material sem dinheiro/treino, na garagem, valores negativos
	g.local_id = "gym"
	g.treino = 0.0
	g.dinheiro = 0.0
	checar(not g.dar_aula() and not g.comprar_material() and g.aulas_escolinha == 0 and g.material_escolinha == 0, "aula/material sem nada recusados")
	g.treino = -100.0
	g.dinheiro = -100.0
	checar(not g.dar_aula() and not g.comprar_material(), "aula/material com saldo negativo recusados")
	# muitas compras seguidas de material: custo cresce, nunca negativo, dinheiro não fica negativo
	g.dinheiro = 1.0e15
	var n := 0
	var ant := 0.0
	var mono := true
	while g.comprar_material() and n < 100:
		n += 1
	checar(g.dinheiro >= 0.0, "dinheiro nunca negativo após %d materiais (resta %s)" % [n, str(g.dinheiro)])
	var c2: float = g.material_info().cost
	print("material: %d compras com 1e15; próximo custa %s" % [n, str(c2)])
	g.free()

	# ---- pote do fim com aulas e material, e pote na derrota
	g = _novo("qa_pote")
	g.local_id = "gym"
	g.fama = 10
	g.aulas_escolinha = 2
	g.material_escolinha = 3
	var pote: int = g.legado_em_jogo()
	var pre: Dictionary = g.previa_aposentar()
	checar(int(pre.pote) == pote and pote >= 2 * 15 + 3 * 25, "pote inclui 30 + 75 (pote=%d)" % pote)
	print("pote=%d aposentar total=%d perder=%d" % [pote, int(pre.total), g.legado_se_perder()])
	var lt0: int = g.permanente.legacy_total
	var fim: Dictionary = g.aposentar()
	checar(int(g.permanente.legacy_total) - lt0 == int(pre.total), "aposentar soma exatamente a prévia (%d)" % (int(g.permanente.legacy_total) - lt0))
	g.nova_carreira()
	checar(g.aulas_escolinha == 0 and g.material_escolinha == 0 and g.reforcos_comprados.is_empty() and g.grito_melhorias == 0, "nova campanha zera escolinha, reforços e Megafone")
	g.free()

	# ---- chefe com lenda 99/100 e save
	for lenda in [99, 100, 101]:
		g = _novo("qa_chefe")
		var alley := {}
		for k in ["tire", "bike", "gate"]:
			alley[k] = {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false}
		g.permanente["regional_belts"] = 1
		g.permanente["black_cat"] = {"legend": lenda, "rounds": 9, "scares": 5, "shown_level": g.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley}
		print("lenda %d: falta='%s' texto='%s' nivel=%s" % [lenda, g.chefe_falta(), g.chefe_falta_texto(), str(g.ronda_cfg.nivel_de(lenda))])
		checar((g.chefe_falta() == "") == (lenda >= 100), "lenda %d: abre só >= 100" % lenda)
		g.free()

	# ---- compra no meio da campanha com o Legado guardado
	g = _novo("qa_meio")
	g.permanente["legacy_total"] = 100000
	g.permanente["arts_unlocked"] = ["boxing"]
	g.arte_id = "boxing"
	g.local_id = "center"
	g.permanente["skill_nodes"] = ["camp_extra_day", "ctr_door", "ctr_metro_6", "gym_partner", "career_purse_2", "body_heavy_hands", "cat_watch", "gar_shoes"]
	for id in ["camp_bank", "gym_sparring_crew", "gar_mutirao", "body_second_wind", "career_agent", "ctr_metro_7", "cat_lantern"]:
		var d0: float = g.dinheiro
		var leg0: int = g.permanente.legacy_total
		var ok: bool = g.comprar_no(id)
		print("no meio da campanha: %s ok=%s legado %d -> %d" % [id, ok, leg0, g.permanente.legacy_total])
	g.nivel_metronomo = 6
	checar(g.metronomo_cap() >= 6, "cap do metrônomo coerente com os nós comprados")
	g.free()

	# ---- Metrônomo 6-8 comprado fora do centro (garagem) forçado
	g = _novo("qa_metro2")
	g.permanente["skill_nodes"] = ["ctr_metro_6"]
	g.local_id = "gym"
	g.nivel_metronomo = 5
	g.dinheiro = 1.0e9
	checar(not g.comprar_metronomo(), "Metrônomo 6 recusado na academia mesmo com o nó")
	g.free()
	g = _novo("qa_metro3")
	g.local_id = "center"
	g.nivel_metronomo = 5
	g.dinheiro = 1.0e9
	checar(not g.comprar_metronomo(), "Metrônomo 6 recusado sem o nó")
	g.free()
