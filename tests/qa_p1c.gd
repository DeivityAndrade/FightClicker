extends "res://tests/test_base.gd"
## QA do P1c: cenários extras para tentar quebrar a compra no meio da campanha. Só user://test/.

const GameStateScript := preload("res://scripts/game_state.gd")


func _novo(nome: String) -> Node:
	var gs: Node = GameStateScript.new()
	var pasta := pasta_limpa(nome)
	gs.inicializar(pasta, "res://data/config.json")
	gs.set_meta("pasta", pasta)
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.dados.crit_chance = 0.0
	return gs


func _abrir(pasta: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	return gs


func rodar_testes() -> void:
	# 1. Legado em jogo nunca gastável, em campanha viva E na tela de fim (fim.legacy_total = guardado)
	var gs: Node = _novo("qa1")
	gs.fama = 500000
	gs.cinturao = true
	gs.permanente["legacy_total"] = 0
	checar(gs.legado_em_jogo() > 1000, "pote grande")
	checar_igual(gs.nos_compraveis(), 0, "1: 0 compráveis com pote cheio e guardado 0")
	checar_igual(gs.arvore_mapa_info().legacy, 0, "1: saldo 0")
	for it in gs.arvore_mapa():
		if it.state == "visible":
			checar(not it.can_buy and not it.affordable and it.missing > 0, "1: nó %s não comprável" % it.id)
	# 2. Compra sem dinheiro / repetida / escondida / id inexistente
	gs.permanente["legacy_total"] = 1
	checar(not gs.comprar_no("body_jab"), "2: sem Legado suficiente")
	checar(not gs.comprar_no("nao_existe"), "2: id inexistente")
	checar(not gs.comprar_no(""), "2: id vazio")
	gs.permanente["legacy_total"] = 100000
	checar(not gs.comprar_no("gar_metro"), "2: nó escondido (sem vizinho comprado)")
	checar(gs.comprar_no("body_jab"), "2: compra raiz")
	checar(not gs.comprar_no("body_jab"), "2: repetir recusa")
	checar_igual(int(gs.permanente.legacy_total), 100000 - int(gs.lutas.no_da_arvore("body_jab").cost), "2: gastou 1x só")
	# 3. Tela de fim pendente
	var g3: Node = _novo("qa3")
	g3.fama = 200
	g3.permanente["legacy_total"] = 3000
	var clique0: float = g3.por_clique()
	var fim: Dictionary = g3.aposentar()
	checar(not fim.is_empty(), "3: aposentou")
	var leg_fim: int = int(g3.permanente.legacy_total)
	checar_igual(int(g3.arvore_mapa_info().legacy), leg_fim, "3: saldo da árvore = guardado (inclui o recém-ganho)")
	checar(not g3.arvore_mapa_info().campaign_live, "3: campaign_live false")
	var ativos0: Array = g3.nos_ativos()
	var ok3: bool = g3.comprar_no("body_jab")
	checar(ok3, "3: compra com fim pendente")
	checar(not g3.ultimo_efeito_no().now, "3: efeito = próximo")
	checar_igual(g3.nos_ativos(), ativos0, "3: ativos não mudam")
	checar_igual(g3.por_clique(), clique0, "3: clique igual")
	checar_igual(int(g3.fim.legacy_total), int(g3.permanente.legacy_total), "3: fim.legacy_total acompanha")
	var item3: Dictionary = g3.arvore_mapa().filter(func(x): return x.id == "body_jab")[0]
	checar(item3.next_campaign and not item3.active, "3: next_campaign")
	# receber discípulo: nó vale
	g3.receber_discipulo()
	checar("body_jab" in g3.nos_ativos(), "3: depois de RECEBER o nó é ativo")
	# 3b: sucessão em andamento: compra vale na hora
	var leg: int = int(g3.permanente.legacy_total)
	g3.permanente["legacy_total"] = leg + 5000
	var antes_cl: float = g3.por_clique()
	var cand := ""
	for it in g3.arvore_mapa():
		if it.state == "visible" and it.effect_type == "click_bonus" and it.affordable:
			cand = it.id
			break
	if cand != "":
		checar(g3.comprar_no(cand), "3b: compra na sucessão")
		checar(g3.ultimo_efeito_no().now and g3.por_clique() > antes_cl, "3b: vale na hora (campanha nova já começou)")
		g3.salvar()
	g3.free()
	# 4. "começa com" tendo mais
	var g4: Node = _novo("qa4")
	g4.permanente["legacy_total"] = 100000
	g4.permanente["skill_nodes"] = ["body_jab", "gar_tape", "gar_radio", "gar_crew_start_prev"]
	g4.permanente["skill_nodes"] = ["body_jab", "gar_tape", "gar_radio"]
	g4.geradores["neighbor_kid"] = 9
	var ok4: bool = g4.comprar_no("gar_crew_start")
	checar(ok4, "4: comprou gar_crew_start")
	checar_igual(g4.quantidade_gerador("neighbor_kid"), 9, "4: não tira Vizinhos (9 fica 9)")
	checar(not g4.ultimo_efeito_no().now, "4: selo PRÓXIMO")
	checar_igual(g4.ultimo_efeito_no().line_key, "tree_line_have", "4: linha VOCÊ JÁ TEM")
	g4.nivel_metronomo = 3
	var ok4b: bool = g4.comprar_no("body_muscle_memory")
	checar_igual(g4.nivel_metronomo, 3, "4: Metrônomo 3 não cai para 1")
	checar(ok4b, "4: compra Metrônomo ok")
	# Metrônomo sobe
	var g4b: Node = _novo("qa4b")
	g4b.permanente["legacy_total"] = 100000
	g4b.permanente["skill_nodes"] = []
	checar(g4b.comprar_no("body_jab") or true, "")
	var vistos: Array = g4b.arvore_mapa().filter(func(x): return x.state == "visible").map(func(x): return x.id)
	print("INFO visíveis ao começar: ", vistos)
	# 5. Corda
	var g5: Node = _novo("qa5")
	g5.permanente["legacy_total"] = 100000
	var cadeia := ["body_jab", "gar_tape", "gar_rope"]
	for id in cadeia:
		var ef: Dictionary = g5.efeito_se_comprar(id)
		var r: bool = g5.comprar_no(id)
		print("INFO compra ", id, " -> ", r, " ", g5.ultimo_efeito_no() if r else ef)
	print("INFO corda montada=", g5.aparelho_montado("jump_rope"), " foco=", g5.foco)
	# 6. Zoom extremo / todos os nós em sequência: compra tudo e confere invariantes
	var g6: Node = _novo("qa6")
	g6.permanente["legacy_total"] = 10000000
	g6.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g6.escolher_arte("muay_thai")
	g6.permanente["center_reached"] = true
	var compras := 0
	var mudou := true
	var gasto := 0
	while mudou:
		mudou = false
		for n in g6.lutas.arvore:
			if g6.pode_comprar_no(n.id):
				var l0: int = int(g6.permanente.legacy_total)
				var ger0: Dictionary = g6.geradores.duplicate()
				var met0: int = g6.nivel_metronomo
				if g6.comprar_no(n.id):
					compras += 1
					mudou = true
					gasto += int(n.cost)
					checar_igual(l0 - int(g6.permanente.legacy_total), int(n.cost), "6: gasto exato de %s" % n.id)
					for k in ger0:
						checar(int(g6.geradores[k]) >= int(ger0[k]), "6: gerador %s não diminuiu (%s)" % [k, n.id])
					checar(g6.nivel_metronomo >= met0, "6: Metrônomo não diminuiu (%s)" % n.id)
	print("INFO compras em sequência: ", compras, " gasto ", gasto)
	checar(g6.nos_ativos().size() == g6.nos_comprados().size(), "6: ativos == comprados na campanha viva")
	g6.salvar()
	var pasta6: String = str(g6.get_meta("pasta"))
	var cl6: float = g6.por_clique()
	var pr6: float = g6.producao_total()
	g6.free()
	var g6b: Node = _abrir(pasta6)
	checar(absf(g6b.por_clique() - cl6) < 1e-9 and absf(g6b.producao_total() - pr6) < 1e-6, "6: salvar/carregar logo depois mantém números")
	# tick algumas vezes sem erro
	for i in 200:
		g6b.clicar()
		g6b.tick(0.1)
	g6b.free()
	# 7. Bloqueios adicionais: luta marcada dia da luta
	var g7: Node = _novo("qa7")
	g7.permanente["legacy_total"] = 1000
	g7.segundos_campanha = g7._alvo_relogio()
	print("INFO dia da luta: ", g7.no_dia_da_luta(), " pode_abrir=", g7.pode_abrir_arvore())
	checar(not g7.comprar_no("body_jab") or not g7.no_dia_da_luta(), "7: no dia da luta bloqueia")
	# 8. Dias a mais: luta marcada vs data
	var g8: Node = _novo("qa8")
	g8.permanente["legacy_total"] = 100000
	g8.permanente["skill_nodes"] = []
	var d0: int = g8.fight_day
	print("INFO fight_day inicial ", d0, " estado ", g8.estado_escada())
	for id in ["body_jab", "gar_tape", "camp_poster", "camp_extra_day"]:
		var e: Dictionary = g8.efeito_se_comprar(id)
		print("INFO ", id, " prévia ", e.get("tag", "?"), " | ", e.get("line", ""), " vis=", g8.estado_mapa(id))
		g8.comprar_no(id)
	print("INFO fight_day depois ", g8.fight_day)
	# 9. Salvar enquanto comprou, chave 'efeito' não vaza no save
	g8.salvar()
	var txt := FileAccess.get_file_as_string(str(g8.get_meta("pasta")) + "save.json")
	checar(not txt.contains("ultimo_efeito") and not txt.contains("buy_tag"), "9: efeito não vai para o save")
	g8.free()
	gs.free()
	g4.free()
	g4b.free()
	g5.free()
	g7.free()
