extends "res://tests/test_base.gd"
## Fase 9c2 (região TEMPLO e "começar mais à frente"): 5 nós novos (dados e casos exatos), trava `temple`, efeito `start_location`
## (cada degrau comprado adianta um local), começo da campanha no degrau (local, aparelhos, força de metade/um quarto do último discípulo),
## registro da força na vitória sobre a âncora, save v13 só com opcionais, local sem o cinturão aceito, getters da árvore.
## Referência: tools/sim/fase9c2_sim.py e docs/fases/fase9c2-design.md. Casos exatos: tests/data/fase9c2_casos.json.
## Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase9c2_casos.json"

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_dados_e_casos()
	_teste_trava_e_visibilidade()
	_teste_efeitos_templo()
	_teste_niveis_por_compra()
	_teste_comeco_por_degrau()
	_teste_exemplos_de_atributos()
	_teste_registro_da_ancora()
	_teste_lutas_iguais()
	_teste_compra_com_campanha_viva()
	_teste_saves()
	_teste_getters_e_cartao()
	_teste_nada_muda_sem_compra()
	_teste_arquivo_ausente()


func _novo(nome: String, arte: String = "") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


## Linhagem que já chegou longe (as travas abertas) com os nós dados comprados; recomeça a campanha.
func _com_nos(nome: String, nos: Array) -> Node:
	var gs := _novo(nome)
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["skill_nodes"] = nos.duplicate()
	gs._carreira._reiniciar_campanha()
	return gs


func _teste_dados_e_casos() -> void:
	var gs := _novo("f9c2_dados")
	checar("start_location" in FightData.TIPOS_EFEITO, "start_location e um tipo de efeito conhecido")
	checar(gs.lutas.regiao("temple").get("lock", "") == "temple", "a regiao TEMPLO existe com a trava temple")
	for c in casos.nodes:
		var n: Dictionary = gs.lutas.no_da_arvore(str(c.id))
		checar(not n.is_empty(), "no %s existe" % c.id)
		if n.is_empty():
			continue
		checar(n.region == c.region and n.lock == c.lock and int(n.cost) == int(c.cost), "no %s: regiao, trava e custo" % c.id)
		checar(n.effect_type == c.effect.type and is_equal_approx(float(n.effect_value), float(c.effect.value)), "no %s: efeito" % c.id)
	# a vizinhanca dos nos antigos ganhou a volta no dado
	checar(gs.lutas.no_da_arvore("ctr_metro_8").neighbors.has("ctr_start_gym"), "ctr_metro_8 ganhou o vizinho ctr_start_gym")
	checar(gs.lutas.no_da_arvore("elt_pico").neighbors.has("elt_start_center"), "elt_pico ganhou o vizinho elt_start_center")
	checar(gs.lutas.no_da_arvore("elt_pico").neighbors.has("tpl_gate"), "elt_pico ganhou o vizinho tpl_gate")
	# start_ahead lido do arquivo = os casos
	var ini: Dictionary = gs.templo.inicio
	checar_igual(int(ini.max_level), int(casos.start_ahead.max_level), "start_ahead.max_level")
	checar_igual(ini.locations.size(), casos.start_ahead.locations.size(), "start_ahead: 2 degraus")
	for i in ini.locations.size():
		var a: Dictionary = ini.locations[i]
		var b: Dictionary = casos.start_ahead.locations[i]
		checar(int(a.level) == int(b.level) and a.location == b.location and a.anchor_opponent == b.anchor_opponent \
				and is_equal_approx(float(a.attr_share), float(b.attr_share)) and int(a.apparatus_level) == int(b.apparatus_level) \
				and bool(a.art_apparatus) == bool(b.art_apparatus), "degrau %d igual ao caso" % (i + 1))
	_liberar(gs)


func _teste_trava_e_visibilidade() -> void:
	var gs := _novo("f9c2_trava")
	checar_igual(gs.estado_no("tpl_gate"), "locked", "sem temple_reached o TEMPLO esta escondido")
	checar(not gs.arvore_mapa_info().regions.any(func(r): return r.id == "temple" and r.open), "regiao TEMPLO fechada")
	gs.permanente["temple_reached"] = true
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "tpl_gate")[0].state, "visible", "com temple_reached tpl_gate (raiz) fica a vista")
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "tpl_steps")[0].state, "hidden", "tpl_steps espera o tpl_gate")
	# degrau 1: so com a regiao CENTRO aberta e ctr_metro_8 comprado (fim da regiao)
	gs.permanente["center_reached"] = true
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "ctr_start_gym")[0].state, "hidden", "degrau 1 escondido sem o fim do CENTRO")
	gs.permanente["skill_nodes"] = ["ctr_metro_8"]
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "ctr_start_gym")[0].state, "visible", "degrau 1 aparece depois do ctr_metro_8")
	gs.permanente["skill_nodes"] = ["elt_pico"]
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "elt_start_center")[0].state, "hidden", "degrau 2 escondido sem a trava elite")
	gs.permanente["elite_reached"] = true
	checar_igual(gs.arvore_mapa().filter(func(n): return n.id == "elt_start_center")[0].state, "visible", "degrau 2 aparece depois do elt_pico")
	var item: Dictionary = gs.arvore_mapa().filter(func(n): return n.id == "elt_start_center")[0]
	checar(item.has("start_step") and int(item.start_step.level) == 2 and item.start_step.location == "center", "item do mapa traz start_step (degrau 2 = centro)")
	checar(not gs.arvore_mapa().filter(func(n): return n.id == "tpl_gate")[0].has("start_step"), "nos comuns nao ganham start_step")
	_liberar(gs)


func _teste_efeitos_templo() -> void:
	var gs := _novo("f9c2_efeitos")
	var b: Dictionary = gs._arvore.bonus_de(["tpl_gate", "tpl_steps", "tpl_bell"])
	checar(is_equal_approx(float(b.passive_bonus), 0.5) and is_equal_approx(float(b.click_bonus), 0.5) and is_equal_approx(float(b.gym_training_bonus), 0.5),
			"TEMPLO: equipe, clique e treino fora da garagem +50% cada")
	checar(not b.has("start_location"), "sem degrau comprado o efeito start_location nem aparece em bonus_de")
	b = gs._arvore.bonus_de(["ctr_start_gym", "elt_start_center"])
	checar_igual(int(b.start_location), 2, "os degraus somam (1 + 1 = 2)")
	_liberar(gs)


func _teste_niveis_por_compra() -> void:
	for c in casos.nivel_por_compra:
		var gs := _novo("f9c2_nivel")
		gs.permanente["skill_nodes"] = c.comprados.duplicate()
		checar_igual(gs.degraus_comprados(), int(c.start_level), "degraus comprados %s" % str(c.comprados))
		_liberar(gs)


func _teste_comeco_por_degrau() -> void:
	# nivel 0: garagem, nada montado a mais
	var g0 := _com_nos("f9c2_c0", [])
	checar(g0.local_id == "garage" and g0.start_nivel == 0 and g0.comeco_adiantado().is_empty(), "sem degrau: garagem e comeco_adiantado vazio")
	checar_igual(g0.atributos.strength, 0.0, "sem degrau: atributos zerados")
	_liberar(g0)
	# degrau 1: academia, saco/esteira/corda no nivel 1, metade da forca do registro
	var g1 := _novo("f9c2_c1")
	g1.permanente["center_reached"] = true
	g1.permanente["skill_nodes"] = ["ctr_start_gym"]
	g1.permanente["start_attrs"] = {"gym": [120.0e6, 80.0e6, 250.0e6]}
	var marcos_antes: Array = g1.escola.milestones.keys()
	g1._carreira._reiniciar_campanha()
	checar(g1.local_id == "gym" and g1.start_nivel == 1, "degrau 1: a campanha nasce na academia")
	checar(g1.aparelho_montado("treadmill") and g1.aparelho_montado("jump_rope") and g1.aparelho_montado("punching_bag"), "degrau 1: saco, esteira e corda montados")
	for id in ["punching_bag", "treadmill", "jump_rope"]:
		checar_igual(int(g1.niveis_melhoria[id]), 1, "degrau 1: %s no nivel 1" % id)
	checar(is_equal_approx(g1.atributos.strength, 60.0e6) and is_equal_approx(g1.atributos.agility, 40.0e6) and is_equal_approx(g1.atributos.endurance, 125.0e6),
			"degrau 1: 50% do registro (F, A, R)")
	checar_igual(g1.dinheiro, 0.0, "degrau 1: sem dinheiro herdado")
	checar(g1.cena_sala == "" and g1.escola.milestones.keys() == marcos_antes, "degrau 1: sem cena e sem marco novo")
	checar(g1.mult_local() > 1.0, "degrau 1: o multiplicador da academia ja vale")
	checar(g1.escolha_arte_pendente(), "degrau 1: a escolha da arte segue pendente")
	g1.escolher_arte("boxing", 1)
	checar(not g1.aparelho_montado("speed_bag"), "degrau 1: o aparelho da arte NAO vem montado")
	checar_igual(g1.comeco_adiantado().location, "gym", "comeco_adiantado: academia")
	_liberar(g1)
	# degrau 2: centro, nivel 2, aparelho da arte montado, 25%
	var g2 := _novo("f9c2_c2")
	g2.permanente["center_reached"] = true
	g2.permanente["elite_reached"] = true
	g2.permanente["skill_nodes"] = ["ctr_start_gym", "elt_start_center"]
	g2.permanente["start_attrs"] = {"center": [4.0e9, 3.0e9, 12.0e9]}
	g2._carreira._reiniciar_campanha()
	checar(g2.local_id == "center" and g2.start_nivel == 2, "degrau 2: a campanha nasce no centro (sem o cinturao do Vale)")
	checar(not g2.cinturao_regional() and g2.local_id == "center", "degrau 2: sem cinturao nesta campanha e continua no centro")
	checar_igual(int(g2.niveis_melhoria["treadmill"]), 2, "degrau 2: aparelhos no nivel 2")
	checar(is_equal_approx(g2.atributos.strength, 1.0e9) and is_equal_approx(g2.atributos.agility, 0.75e9) and is_equal_approx(g2.atributos.endurance, 3.0e9),
			"degrau 2: 25% do registro")
	g2.escolher_arte("boxing", 1)
	checar(g2.aparelho_montado("speed_bag") and int(g2.niveis_melhoria["speed_bag"]) == 0, "degrau 2: o aparelho da arte ja vem montado (nivel 0)")
	checar_igual(g2.estado_mudanca(), "locked", "degrau 2: o proximo MUDAR (complexo) ainda pede o Soberano")
	_liberar(g2)
	# so o degrau 2 comprado (ordem de compra nao importa): soma 1 = academia
	var g3 := _com_nos("f9c2_c3", ["elt_start_center"])
	checar(g3.local_id == "gym" and g3.start_nivel == 1, "so o 2o no comprado: soma 1, comeca na academia")
	_liberar(g3)


func _teste_exemplos_de_atributos() -> void:
	for e in casos.exemplos_inicio:
		var nos: Array = ["ctr_start_gym"] if int(e.level) == 1 else ["ctr_start_gym", "elt_start_center"]
		# sem registro: os atributos do adversario ancora x share
		var gs := _com_nos("f9c2_ex", nos)
		gs.permanente.erase("start_attrs")
		var d: Dictionary = gs.templo.inicio.locations[int(e.level) - 1]
		var obtido: Array = gs._templo.atributos_do_degrau(d)
		for i in 3:
			checar(is_equal_approx(float(obtido[i]), float(e.sem_registro.attrs[i])), "nivel %d sem registro, atributo %d" % [e.level, i])
		# com registro
		gs.permanente["start_attrs"] = {str(e.location): e.com_registro.start_attrs.duplicate()}
		obtido = gs._templo.atributos_do_degrau(d)
		for i in 3:
			checar(is_equal_approx(float(obtido[i]), float(e.com_registro.attrs[i])), "nivel %d com registro, atributo %d" % [e.level, i])
		checar_igual(int(d.apparatus_level), int(e.apparatus_level), "nivel %d: nivel dos aparelhos" % e.level)
		checar_igual(bool(d.art_apparatus), bool(e.art_apparatus), "nivel %d: aparelho da arte" % e.level)
		_liberar(gs)


func _teste_registro_da_ancora() -> void:
	var gs := _novo("f9c2_ancora", "boxing")
	gs.atributos["strength"] = 1000.0
	gs.atributos["agility"] = 2000.0
	gs.atributos["endurance"] = 3000.0
	gs._templo.registrar_ancora("opp_reg_1")
	checar(not gs.permanente.has("start_attrs"), "vitoria sobre quem nao e ancora nao grava nada")
	gs._templo.registrar_ancora("opp_james")
	checar(gs.permanente.start_attrs.gym == [1000.0, 2000.0, 3000.0], "vitoria sobre o James grava F, A, R em start_attrs.gym")
	gs.atributos["strength"] = 5000.0
	gs._templo.registrar_ancora("opp_james")
	checar_igual(gs.permanente.start_attrs.gym[0], 5000.0, "a proxima vitoria sobre o James sobrescreve")
	gs._templo.registrar_ancora("opp_nac_champ")
	checar(gs.permanente.start_attrs.has("center"), "vitoria sobre o Soberano grava start_attrs.center")
	# fluxo real: lutar e concluir contra o James
	var g2 := _novo("f9c2_ancora_real", "boxing")
	g2.local_id = "gym"
	g2.indice_escada = g2.lutas.indice_adversario("opp_james")
	g2.atributos["strength"] = 9.0e15
	g2.atributos["agility"] = 9.0e15
	g2.atributos["endurance"] = 9.0e15
	g2.fight_day = -1
	var r: Dictionary = g2.lutar()
	checar(not r.is_empty() and bool(g2.luta.get("result", {}).get("win", false)), "luta real contra o James vencida (atributos enormes)")
	var antes: Array = g2._luta._atributos_cru()
	g2.concluir_luta()
	checar(g2.permanente.has("start_attrs") and g2.permanente.start_attrs.gym == [float(antes[0]), float(antes[1]), float(antes[2])],
			"concluir_luta grava a forca atual em permanent.start_attrs.gym")
	var s: Dictionary = g2.para_save()
	checar(s.permanent.has("start_attrs"), "start_attrs vai para o save")
	_liberar(g2)
	_liberar(gs)


func _teste_lutas_iguais() -> void:
	var sem := _com_nos("f9c2_l0", [])
	var com := _com_nos("f9c2_l2", ["ctr_start_gym", "elt_start_center"])
	checar_igual(com.indice_escada, 0, "a escada recomeca no 1o adversario")
	checar_igual(com.proximo_adversario().get("id", ""), sem.proximo_adversario().get("id", "x"), "o 1o adversario e o mesmo")
	checar_igual(com.lutas.adversarios.size(), sem.lutas.adversarios.size(), "a escada tem o mesmo tamanho")
	checar(not com.cinturao and not com.cinturao_regional() and not com.cinturao_nacional(), "nenhum cinturao de graca")
	_liberar(sem)
	_liberar(com)


func _teste_compra_com_campanha_viva() -> void:
	var gs := _novo("f9c2_viva", "boxing")
	gs.permanente["center_reached"] = true
	gs.permanente["legacy_total"] = 100000
	gs.permanente["skill_nodes"] = ["ctr_metro_8"]
	var local_antes: String = gs.local_id
	var ativos_antes: Array = gs.nos_ativos_ids.duplicate()
	if gs.pode_comprar_no("ctr_start_gym"):
		gs.comprar_no("ctr_start_gym")
		checar_igual(gs.local_id, local_antes, "comprar o degrau no meio da campanha nao muda o local")
		checar_igual(gs.nos_ativos_ids, ativos_antes, "o degrau fica fora da foto da campanha viva")
		checar_igual(gs.degraus_comprados(), 1, "mas ja conta como comprado para a proxima")
		var m: Dictionary = gs.arvore_mapa().filter(func(n): return n.id == "ctr_start_gym")[0]
		checar(bool(m.next_campaign) and not bool(m.buy_now), "o mapa diz VALE NO PROXIMO (next_campaign)")
	else:
		checar(false, "ctr_start_gym compravel com ctr_metro_8 e Legado (pode_comprar_no)")
	_liberar(gs)


func _teste_saves() -> void:
	checar_igual(SaveStore.VERSAO_ATUAL, 13, "o save continua v13")
	var gs := _novo("f9c2_saves")
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["skill_nodes"] = ["ctr_start_gym", "elt_start_center"]
	gs.permanente["start_attrs"] = {"gym": [1.0, 2.0, 3.0], "center": [4.0, 5.0, 6.0]}
	gs._carreira._reiniciar_campanha()
	var s: Dictionary = gs.para_save()
	checar_igual(int(s.career.get("start_level", 0)), 2, "career.start_level = 2 gravado")
	# 1) save certo volta inteiro, no centro, sem o cinturao do Vale
	gs.aplicar_save(s.duplicate(true))
	checar(gs.local_id == "center" and gs.start_nivel == 2, "save no centro sem o cinturao: continua no centro, nivel 2")
	checar(gs.permanente.start_attrs.center == [4.0, 5.0, 6.0], "start_attrs volta inteiro")
	# 2) mesmo save, sem o campo start_level: o centro sem cinturao volta para a academia (regra de sempre)
	var s2: Dictionary = s.duplicate(true)
	s2.career.erase("start_level")
	gs.aplicar_save(s2)
	checar(gs.local_id == "gym" and gs.start_nivel == 0, "sem start_level, centro sem cinturao volta para a academia (regra antiga)")
	# 3) start_level maior do que os nos comprados e rebaixado, com aviso
	var s3: Dictionary = s.duplicate(true)
	s3.permanent.skill_nodes = ["ctr_start_gym"]
	gs.aplicar_save(s3)
	checar(gs.start_nivel == 1 and gs.local_id == "gym", "start_level 2 com so 1 degrau comprado: ajustado para 1, na academia")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("degrau")), "...com aviso")
	# 4) start_level lixo
	var s4: Dictionary = s.duplicate(true)
	s4.career["start_level"] = "dois"
	gs.aplicar_save(s4)
	checar_igual(gs.start_nivel, 0, "start_level com tipo errado vira 0")
	# 5) start_attrs invalido: removido com aviso, o resto fica
	var s5: Dictionary = s.duplicate(true)
	s5.permanent.start_attrs = {"gym": [1.0, "x", 3.0], "center": [4.0, 5.0, 6.0], "lua": [1.0, 1.0, 1.0], "elite": [-1.0, 0.0, 0.0]}
	gs.aplicar_save(s5)
	checar(gs.permanente.start_attrs.keys() == ["center"], "start_attrs: so a entrada valida sobrevive")
	checar(gs.avisos.size() >= 3, "...cada entrada ruim com aviso")
	var s6: Dictionary = s.duplicate(true)
	s6.permanent.start_attrs = "lixo"
	gs.aplicar_save(s6)
	checar(not gs.permanente.has("start_attrs"), "start_attrs que nao e dicionario: removido")
	# 6) local ate o degrau e aceito; alem dele nao
	var s7: Dictionary = s.duplicate(true)
	s7.career.location = "elite"
	gs.aplicar_save(s7)
	checar_igual(gs.local_id, "center", "elite sem o Soberano continua voltando para o centro (o limite do degrau)")
	# 7) campanha sem degrau: nenhum campo novo no career
	var g0 := _com_nos("f9c2_saves0", [])
	checar(not g0.para_save().career.has("start_level"), "sem degrau: career sem start_level")
	_liberar(g0)
	_liberar(gs)


func _teste_getters_e_cartao() -> void:
	var gs := _com_nos("f9c2_get", ["ctr_start_gym"])
	var ds: Array = gs.degraus_do_comeco()
	checar_igual(ds.size(), 2, "degraus_do_comeco: 2 degraus")
	checar(ds[0].location == "gym" and ds[0].node_id == "ctr_start_gym" and ds[0].bought and ds[0].share_pct == 50, "degrau 1: academia, nó ctr_start_gym, comprado, 50%")
	checar(ds[1].location == "center" and ds[1].node_id == "elt_start_center" and not ds[1].bought and ds[1].share_pct == 25 and ds[1].art_apparatus, "degrau 2: centro, 25%, nao comprado")
	checar(ds[0].anchor_name != "" and ds[0].attrs_next.size() == 3 and not ds[0].has_record, "degrau 1: ancora com nome, atributos da proxima e sem registro")
	var ca: Dictionary = gs.comeco_adiantado()
	checar(ca.level == 1 and ca.location == "gym" and ca.text == "COMEÇA NA ACADEMIA", "comeco_adiantado: nivel, local e o texto do cartao")
	var cartao: Dictionary = gs.cartao_inicio()
	checar(int(cartao.get("start_level", 0)) == 1 and cartao.get("start_text", "") == "COMEÇA NA ACADEMIA", "cartao_inicio traz start_level e start_text")
	_liberar(gs)
	# o cartao de quem nao comeca adiantado nao tem as chaves
	var g0 := _com_nos("f9c2_get0", ["ctr_metro_8"])
	checar(not g0.cartao_inicio().has("start_level"), "sem degrau: cartao sem start_level")
	_liberar(g0)
	# o gatilho da fala sai ao iniciar a campanha adiantada
	var g1 := _com_nos("f9c2_gat", ["ctr_start_gym"])
	g1._gatilhos_quadro.clear()
	g1._carreira._emitir_inicio_da_campanha()
	checar(g1._gatilhos_quadro.any(func(g): return g.id == "start_ahead_first_gym"), "gatilho start_ahead_first_gym disparado")
	checar(not g1.dialogos.linha("cl_comeco_academia").is_empty() and not g1.dialogos.linha("cl_comeco_centro").is_empty(), "as 2 falas do Osmar existem")
	_liberar(g1)


func _teste_nada_muda_sem_compra() -> void:
	var gs := _com_nos("f9c2_nada", ["ctr_metro_8", "elt_pico"])
	checar(not gs.bonus_ativos().has("start_location"), "sem degrau: bonus_ativos nem tem start_location")
	checar(gs.comeco_adiantado().is_empty() and gs.start_nivel == 0 and gs.local_id == "garage", "sem degrau: tudo como antes")
	checar(not gs.para_save().career.has("start_level"), "sem degrau: save sem start_level")
	_liberar(gs)


func _teste_arquivo_ausente() -> void:
	# sem o temple.json (ou sem o bloco start_ahead) o jogo e o da 9c1: nenhum degrau, nenhum no novo
	var d := FightData.carregar(FightData.CAMINHO_LUTAS, FightData.CAMINHO_ADVERSARIOS, FightData.CAMINHO_LOJA, FightData.CAMINHO_CARREIRA, FightData.CAMINHO_ARVORE,
			"auto", "auto", "auto", "auto", "auto", "auto", "auto", "")
	checar(d.no_da_arvore("tpl_gate").is_empty() and d.no_da_arvore("ctr_start_gym").is_empty(), "sem temple.json a arvore nao tem os 5 nos")
	checar(d.regiao("temple").is_empty(), "...nem a regiao TEMPLO")
	var t := TemploData.new()
	checar(t._ler_inicio(null).is_empty() and t._ler_inicio({"locations": []}).is_empty(), "start_ahead ausente ou vazio = sem degraus")
	var ruim: Dictionary = t._ler_inicio({"max_level": 5, "locations": [{"level": 1, "location": "gym", "anchor_opponent": "opp_james", "attr_share": 2.0, "apparatus_level": 1},
			{"level": 3, "location": "center", "anchor_opponent": "x", "attr_share": 0.25, "apparatus_level": 2}]})
	checar(ruim.locations.size() == 1 and int(ruim.max_level) == 1, "degrau fora de ordem e cortado e max_level nao passa dos degraus")
