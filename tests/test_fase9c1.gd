extends "res://tests/test_base.gd"
## Fase 9c1 (Templo na Montanha): local 5 e requisito `world_belt`, mudança com preço, x16, gerador novo e 4 reforços, 7ª melhoria,
## anúncio e aviso único, objetos, dica de 2ª arte contra o Bento (6 jeitos), save v13 só com opcionais e "nada muda antes do cinturão mundial".
## Referência: tools/sim/fase9c1_sim.py e docs/fases/fase9c1-design.md. Casos exatos: tests/data/fase9c1_casos.json.
## Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase9c1_casos.json"
const I_BENTO := 17  # índice do Bento na escada (a escada completa tem 18)

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_dados_e_casos()
	_teste_mudanca_e_reserva()
	_teste_chegada()
	_teste_gerador_e_reforcos()
	_teste_melhoria_7()
	_teste_anuncio_e_aviso()
	_teste_objetos()
	_teste_dica_do_bento()
	_teste_saves()
	_teste_nada_muda_antes()
	_teste_sem_capuz_no_templo()
	_teste_ciclo_do_dia()
	_teste_dialogos()
	_teste_arquivo_ausente()


func _novo(nome: String, arte: String = "boxing") -> Node:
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


## Campanha completa no complexo (Bento vencido), pronta para o MUDAR do templo.
func _no_bento(gs: Node, dinheiro: float = 500000.0) -> void:
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "elite"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["elite_campaign"] = 1
	gs.dinheiro = dinheiro
	gs.fight_day = -1


func _no_templo(nome: String) -> Node:
	var gs := _novo(nome)
	_no_bento(gs)
	gs.mudar()
	return gs


func _teste_dados_e_casos() -> void:
	var gs := _novo("f9c1_dados")
	checar(gs.templo.ativo and gs.templo.local == "temple" and gs.templo_existe(), "temple.json lido")
	checar_igual(gs.academia.destino_mudanca("elite").id, "temple", "destino do complexo = templo")
	checar_igual(gs.academia.destino_mudanca("temple").id, "dojo", "10f1: depois do templo vem o dojo")
	var loc: Dictionary = gs.academia.local("temple")
	checar_igual(str(loc.move.requires), "world_belt", "templo pede o cinturao mundial")
	checar_igual(loc.move.cost, float(casos.move.cost), "custo da mudanca (casos)")
	checar_igual(loc.training_mult, float(casos.move.training_mult), "multiplicador x16 (casos)")
	checar_igual(str(loc.apparatus_suffix), "_temple", "sufixo dos aparelhos")
	checar("world_belt" in GymData.REQUISITOS, "requisito world_belt conhecido")
	var g: Dictionary = gs.centro.gerador("temple_climbers")
	checar(not g.is_empty() and str(g.min_location) == "temple", "gerador junto dos do centro (local temple)")
	var ok := true
	for c in casos.climbers_cost:
		ok = ok and Economia.custo_gerador(g.base_cost, g.growth, int(c.n)) == float(c.cost)
	checar(ok, "custo dos SUBIDORES 0..%d bate com os casos" % (casos.climbers_cost.size() - 1))
	checar_igual(g.production, 500000.0, "SUBIDORES produzem 500.000")
	checar_igual(g.draw_thresholds, [1, 5, 12, 25], "desenho 1/5/12/25")
	checar_igual(gs.dados.reforcos.filter(func(r: Dictionary) -> bool: return str(r.generator) == "temple_climbers").size(), 4, "4 reforcos")
	for r0 in casos.climbers_upgrades:
		var r: Dictionary = gs.dados.reforco(str(r0.id))
		checar(not r.is_empty() and int(r.need) == int(r0.need) and float(r.cost) == float(r0.cost) and float(r.mult) == float(r0.mult),
			"reforco %s: precisa %d, custa %s, x%s" % [r0.id, r0.need, r0.cost, r0.mult])
	for m0 in casos.apparatus_upgrades:
		var lista: Array = gs.centro.melhorias_do(str(m0.apparatus))
		var m: Dictionary = lista[lista.size() - 1]
		checar(str(m.id) == str(m0.id) and float(m.cost) == float(m0.cost) and float(m.multiplier) == float(m0.multiplier) and str(m.location) == "temple",
			"7a melhoria %s: %s, x%s" % [m0.id, m0.cost, m0.multiplier])
	gs.local_id = "temple"
	ok = true
	for par in casos.mult_local:
		gs._bonus["gym_training_bonus"] = float(par.gym_training_bonus)
		ok = ok and absf(gs.mult_local() - float(par.mult)) < 1.0e-9
	checar(ok, "mult do templo com 0 / 0,5 / 1,25 de bonus (casos)")
	gs._bonus["gym_training_bonus"] = 0.0
	_liberar(gs)


func _teste_mudanca_e_reserva() -> void:
	var gs := _novo("f9c1_mudanca")
	# complexo, SEM o cinturao mundial: botao trancado, reserva 0
	gs.local_id = "elite"
	gs.indice_escada = I_BENTO
	gs.permanente["national_belts"] = 1
	gs.dinheiro = 1.0e7
	checar(not gs.cinturao_mundial(), "antes do Bento: sem cinturao mundial")
	checar_igual(gs.estado_mudanca(), "locked", "sem o cinturao mundial o MUDAR do templo nao aparece")
	checar_igual(gs.reserva_mudanca(), 0.0, "reserva da LOJA = 0 antes do Bento")
	checar_igual(gs.loja_estado(9.9e6), "ok", "LOJA gasta livremente antes do Bento")
	checar(not gs.pode_mudar() and not gs.mudar(), "mudar() recusa sem o cinturao mundial")
	# depois do Bento
	_no_bento(gs, 499999.0)
	checar_igual(gs.estado_mudanca(), "missing", "com o cinturao e sem $500.000: apagado")
	checar_igual(gs.reserva_mudanca(), 500000.0, "depois do Bento a LOJA reserva $500.000")
	var m: Dictionary = gs.mudanca()
	checar(m.location == "temple" and m.cost == 500000.0 and m.mult == 16.0, "cartao da mudanca: templo, 500.000, x16")
	checar(str(m.title) == gs.texto_ui("move_title_temple") and str(m.title) != "" and str(m.effect_text).contains("16"), "cartao usa move_title_temple e o efeito")
	checar(str(m.no_fights_text) != "" and str(m.arrived_text) != "" and str(m.hud_next_text) != "", "textos do templo no cartao")
	checar_igual(str(m.hud_next_text), gs.texto_ui("hud_next_move_temple"), "HUD pede a mudanca (hud_next_move_temple)")
	gs.dinheiro = 500000.0
	checar_igual(gs.estado_mudanca(), "ready", "com os dois: pronto")
	checar(gs.mudar(), "mudar() leva ao templo")
	checar(gs.local_id == "temple" and gs.dinheiro == 0.0, "no templo e sem o dinheiro")
	checar(gs.mudanca().location == "dojo" and gs.estado_mudanca() == "missing", "10f1: no templo com a escada completa a proxima mudanca e o dojo (sem $1.000.000)")
	checar_igual(gs.reserva_mudanca(), 1000000.0, "10f1: a LOJA reserva o preco do dojo")
	checar(gs.no_templo() and gs.em_academia() and not gs.no_centro(), "no_templo()/em_academia()")
	checar_igual(gs.mult_local(), 16.0, "treino x16 no templo")
	checar_igual(gs.sufixo_aparelhos(), "_temple", "sufixo _temple")
	# o requisito e do DESTINO: em campanha do centro o do complexo continua o nacional
	var c := _novo("f9c1_mudanca_centro")
	c.local_id = "center"
	c.indice_escada = 14
	c.permanente["regional_belts"] = 1
	c.permanente["national_belts"] = 1
	c.dinheiro = 100000.0
	checar_igual(c.estado_mudanca(), "ready", "centro -> complexo continua pelo cinturao nacional")
	_liberar(c)
	_liberar(gs)


func _teste_chegada() -> void:
	var gs := _novo("f9c1_chegada")
	_no_bento(gs)
	gs.geradores["neighbor_kid"] = 7
	gs.niveis_melhoria["punching_bag"] = 2
	gs.treino = 123456.0
	gs.mudar()
	checar(gs.marco("temple_arrival"), "marco temple_arrival gravado")
	checar(bool(gs.permanente.get("temple_reached", false)), "permanent.temple_reached ligado na 1a mudanca")
	checar_igual(int(gs.permanente.get("temple_campaign", 0)), gs.numero_carreira(), "temple_campaign = campanha da 1a mudanca")
	checar(gs._gatilhos_quadro.any(func(g: Dictionary) -> bool: return g.id == "temple_arrival"), "gatilho temple_arrival disparado")
	checar(gs.cena_sala == "", "o templo nao toca cena")
	checar(gs.geradores["neighbor_kid"] == 7 and gs.niveis_melhoria["punching_bag"] == 2 and gs.treino == 123456.0, "mudar nunca tira nada")
	var salvo: Dictionary = gs.para_save()
	checar(salvo.career.location == "temple" and salvo.permanent.temple_reached == true and int(salvo.permanent.temple_campaign) >= 1, "o save leva o templo e temple_reached")
	var info: Dictionary = gs.chegada_do_templo()
	checar(info.first_line == "cl_primeiro_templo" and info.again_group == "templo_volta" and float(info.max_seconds) == 15.0, "chegada_do_templo(): fala unica, grupo das voltas, 15 s")
	checar_igual(info.first_lines, ["cl_primeiro_templo", "cl_primeiro_templo_2", "cl_primeiro_templo_3"], "chegada: 3 baloes em ordem")
	checar(gs.aviso_templo().is_empty(), "quem chegou ao templo nao ve o aviso")
	_liberar(gs)


func _teste_gerador_e_reforcos() -> void:
	var gs := _no_templo("f9c1_gerador")
	gs.treino = 1.0e13
	checar(gs.geradores_do_local().any(func(g: Dictionary) -> bool: return g.id == "temple_climbers"), "aba EQUIPE do templo tem os SUBIDORES")
	checar(gs.geradores_do_local().any(func(g: Dictionary) -> bool: return g.id == "elite_staff"), "...e a Comissao segue")
	checar_igual(gs.custo_gerador("temple_climbers"), 200000000000.0, "1a unidade custa 200B")
	var t0: float = gs.treino
	checar(gs.comprar_gerador("temple_climbers"), "compra o 1o SUBIDOR")
	checar_igual(t0 - gs.treino, 200000000000.0, "gastou 200B de Treino")
	checar_igual(gs.custo_gerador("temple_climbers"), 250000000000.0, "2a custa 250B")
	var fator: float = gs._loja._fator_equipe()
	checar(absf(gs.producao_gerador("temple_climbers") - 500000.0 * fator) < 1.0e-6 * 500000.0 * fator, "1 unidade = 500.000 x fator da equipe")
	var ok := true
	var ids := ["climb_up_1", "climb_up_2", "climb_up_3", "climb_up_4"]
	for c in casos.climbers_production:
		gs.geradores["temple_climbers"] = int(c.qtd)
		gs.reforcos_comprados = ids.slice(0, int(c.refs))
		var esp: float = float(c.base_s) * fator
		ok = ok and absf(gs.producao_gerador("temple_climbers") - esp) < 1.0e-6 * esp
	checar(ok, "producao dos SUBIDORES por quantidade e reforcos (casos)")
	gs.reforcos_comprados = []
	gs.geradores["temple_climbers"] = 2
	gs.treino = 1.0e14
	checar(gs.comprar_reforco("climb_up_1"), "Corrimao novo com 2 unidades (precisa de 1)")
	checar(not gs.comprar_reforco("climb_up_1"), "reforco nao se compra duas vezes")
	checar(not gs.pode_comprar_reforco("climb_up_2"), "Garrafa de cafe precisa de 3 unidades")
	gs.geradores["temple_climbers"] = 3
	gs.treino = 1.4e12
	checar(not gs.pode_comprar_reforco("climb_up_2"), "sem os 1,5T nao compra")
	gs.treino = 1.5e12
	checar(gs.comprar_reforco("climb_up_2"), "com 3 unidades e 1,5T compra")
	checar_igual(gs.reforcos_do_gerador("temple_climbers").size(), 4, "a UI lista os 4 reforcos")
	var estado: Dictionary = gs.para_save()
	checar_igual(int(estado.career.generators.temple_climbers), 3, "save: SUBIDORES")
	checar(estado.career.crew_upgrades.has("climb_up_2"), "save: reforcos")
	gs.aplicar_save(estado)
	checar(gs.quantidade_gerador("temple_climbers") == 3 and gs.reforcos_comprados.has("climb_up_2"), "carga: SUBIDORES e reforcos voltam")
	# fora do templo nao produz nem se compra
	gs.local_id = "elite"
	checar_igual(gs.producao_gerador("temple_climbers"), 0.0, "fora do templo os SUBIDORES nao produzem")
	checar(not gs.pode_comprar_gerador("temple_climbers"), "...e nao se compra")
	# no complexo a lista de EQUIPE nao ganha o cartao novo
	checar(not gs.geradores_do_local().any(func(g: Dictionary) -> bool: return g.id == "temple_climbers"), "complexo: sem o cartao dos SUBIDORES")
	_liberar(gs)


func _teste_melhoria_7() -> void:
	var gs := _no_templo("f9c1_melhoria7")
	gs.niveis_melhoria["punching_bag"] = 6
	checar_igual(gs.melhorias_do_aparelho("punching_bag").size(), 7, "templo: 7 melhorias")
	var m: Dictionary = gs.proxima_melhoria("punching_bag")
	checar(str(m.id) == "bag_temple" and float(m.cost) == 3.0e11 and float(m.multiplier) == 3.0, "7a do saco: 300B, x3")
	var mult6: float = gs.multiplicador_aparelho("punching_bag")
	gs.treino = 1.0e14
	checar(gs.comprar_melhoria("punching_bag"), "compra a 7a")
	checar_igual(gs.multiplicador_aparelho("punching_bag"), mult6 * 3.0, "x3 a mais no aparelho")
	checar(gs.proxima_melhoria("punching_bag").is_empty(), "depois da 7a a linha acabou")
	checar_igual(float(gs.centro.melhorias_do("speed_bag")[2].cost), 6.0e11, "7a da pera: 600B")
	# no complexo o aparelho para na 6a; nivel 7 fora do templo volta a 6 com aviso
	var estado: Dictionary = gs.para_save()
	estado.career.location = "elite"
	gs.aplicar_save(estado)
	checar_igual(gs.niveis_melhoria["punching_bag"], 6, "save sujo: nivel 7 no complexo volta a 6")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("Melhoria")), "aviso do nivel 7 fora do templo")
	checar_igual(gs.melhorias_do_aparelho("punching_bag").size(), 6, "complexo: 6 melhorias")
	_liberar(gs)


func _vencer(gs: Node, id: String) -> Dictionary:
	gs.luta = {"opponent": id, "tactic": "balanced", "seed": 1, "player": {"strength": 1.0, "agility": 1.0, "endurance": 1.0},
		"result": {"win": true, "ko": true, "t_ko": 5.0, "t_end": 5.0, "round": 1, "pct_player": 0.5, "pct_opponent": 0.0}}
	return gs.concluir_luta()


func _teste_anuncio_e_aviso() -> void:
	# 1a vitoria da linhagem sobre o Bento: anuncio e marco
	var gs := _novo("f9c1_anuncio")
	gs.indice_escada = I_BENTO
	gs.local_id = "elite"
	gs.permanente["career_number"] = 3
	gs.permanente["national_belts"] = 1
	var r: Dictionary = _vencer(gs, "opp_mun_champ")
	checar(bool(r.get("first_world_belt", false)) and bool(r.get("temple_unlocked", false)), "1a vitoria sobre o Bento: temple_unlocked")
	checar_igual(str(r.temple_title), "TEMPLO NA MONTANHA LIBERADO", "titulo do anuncio")
	checar(str(r.temple_line) != "", "linha do anuncio")
	checar(gs.marco("temple_notice_seen"), "grava temple_notice_seen na mesma vitoria")
	checar(gs.aviso_templo().is_empty(), "e o aviso do save antigo nunca sai")
	# vitoria seguinte: sem anuncio
	gs.indice_escada = I_BENTO
	gs.permanente["career_number"] = 4
	r = _vencer(gs, "opp_mun_champ")
	checar(bool(r.get("world_belt_again", false)) and not r.has("temple_unlocked"), "vitorias seguintes: belt_world_again, sem anuncio")
	_liberar(gs)
	# save antigo com cinturao mundial e sem o marco: aviso unico
	var b := _novo("f9c1_aviso")
	b.permanente["world_belts"] = 2
	b.permanente["first_world_belt_campaign"] = 2
	b.indice_escada = 3
	var a: Dictionary = b.aviso_templo()
	checar_igual(str(a.get("title", "")), "TEMPLO NA MONTANHA LIBERADO", "aviso do save antigo: titulo")
	checar_igual(str(a.get("line", "")), b.texto_ui("temple_notice_line"), "aviso do save antigo: linha 'venca o poste de novo'")
	checar(b.aviso_templo_visto(), "fechar grava o marco")
	checar(b.aviso_templo().is_empty() and b.marco("temple_notice_seen"), "o aviso nao volta")
	var salvo: Dictionary = b.para_save()
	b.aplicar_save(salvo)
	checar(b.aviso_templo().is_empty(), "nem depois de recarregar")
	checar(not b.aviso_templo_visto(), "sem aviso, fechar nao faz nada")
	_liberar(b)
	# parado no complexo com o Bento ja vencido nesta campanha: outra linha
	var c := _novo("f9c1_aviso_agora")
	_no_bento(c)
	c.permanente["world_belts"] = 1
	var ac: Dictionary = c.aviso_templo()
	checar_igual(str(ac.get("line", "")), c.texto_ui("temple_notice_line_now"), "no complexo com o Bento vencido: 'o botao MUDAR ja esta no complexo'")
	_liberar(c)
	# quem nunca venceu o Bento nao ve nada
	var d := _novo("f9c1_aviso_nada")
	checar(d.aviso_templo().is_empty(), "sem cinturao mundial: sem aviso")
	_liberar(d)


func _teste_objetos() -> void:
	var gs := _novo("f9c1_objetos")
	checar(gs.objetos_do_templo().is_empty(), "fora do templo nao ha objetos")
	_liberar(gs)
	var t := _no_templo("f9c1_objetos_templo")
	var lista: Array = t.objetos_do_templo()
	checar_igual(lista.size(), 4, "4 objetos no templo")
	var ok := true
	for o0 in casos.objects:
		var achou := false
		for o in lista:
			if str(o.id) == str(o0.id):
				achou = str(o.source_line) == str(o0.source_line) and str(o.hover) != "" and str(o.spot).begins_with("temple_obj_") and not str(o.hover).contains("\n") and str(o.hover).length() <= 44
		ok = ok and achou
		# a fala de origem existe (nenhuma fala antiga muda)
		ok = ok and not t.dialogos.linha(str(o0.source_line)).is_empty()
	checar(ok, "cada objeto ligado a uma fala antiga existente, hover de 1 linha ate 44 letras")
	_liberar(t)


func _teste_dica_do_bento() -> void:
	# tabela do desenho: arte principal + passiva -> 2a arte
	var esperado := {"fast_hands": ["boxing", 1, "bjj", false], "counter_punch": ["boxing", 2, "muay_thai", false],
		"submission": ["bjj", 1, "muay_thai", true], "top_control": ["bjj", 2, "muay_thai", true],
		"shin": ["muay_thai", 1, "bjj", false], "thai_clinch": ["muay_thai", 2, "bjj", false]}
	for tipo in casos.bento_plan_b_tip:
		checar(esperado.has(tipo) and str(casos.bento_plan_b_tip[tipo].art) == str(esperado[tipo][2]) and bool(casos.bento_plan_b_tip[tipo].weak) == bool(esperado[tipo][3]),
			"casos: %s" % tipo)
	for tipo in esperado:
		var e: Array = esperado[tipo]
		var gs := _novo("f9c1_dica_" + tipo, "")
		gs.permanente["last_passive"] = {}
		gs.permanente["skill_nodes"] = ["lin_mentor"]  # libera a 2a arte (plano B)
		gs.escolher_arte(str(e[0]), int(e[1]), "")
		var d: Dictionary = gs.dica_bento()
		checar(str(d.get("art", "")) == str(e[2]) and bool(d.get("weak", false)) == bool(e[3]), "%s: dica aponta %s%s" % [tipo, e[2], " (fraca)" if e[3] else ""])
		var linha := str(d.get("line", ""))
		if bool(e[3]):
			checar_igual(linha, gs.texto_ui("bento_tip_line_weak"), "%s: texto fraco" % tipo)
		else:
			checar(linha.contains(str(gs.academia.arte(str(e[2])).name).to_upper()), "%s: a linha cita a arte (%s)" % [tipo, linha])
		# na previa do Bento (so com a 2a arte liberada)
		gs.indice_escada = I_BENTO
		gs.local_id = "elite"
		var pv: Dictionary = gs.previa()
		checar_igual(str(pv.get("plan_b_tip_line", "")), linha, "%s: a previa do Bento traz plan_b_tip_line" % tipo)
		# quem ja usa a 2a arte da dica nao ve a linha
		gs.segunda_arte = str(e[2])
		checar(gs.dica_bento().is_empty(), "%s: com a 2a arte certa nao ha dica" % tipo)
		gs.segunda_arte = ""
		# nada muda no numero da previa: a chance e a mesma com e sem a dica
		_liberar(gs)
	# sem a 2a arte liberada nada aparece
	var s := _novo("f9c1_dica_sem_no")
	checar(s.dica_bento().is_empty(), "sem o no de 2a arte: nenhuma dica")
	s.indice_escada = I_BENTO
	s.local_id = "elite"
	checar(not s.previa().has("plan_b_tip_line"), "...nem na previa")
	_liberar(s)


func _teste_saves() -> void:
	var gs := _no_templo("f9c1_saves")
	gs.treino = 1.0e13
	gs.comprar_gerador("temple_climbers")
	var s: Dictionary = gs.para_save()
	checar_igual(SaveStore.VERSAO_ATUAL, 13, "o save continua v13")
	# 1) templo sem cinturao mundial volta para o complexo, com aviso
	var sujo: Dictionary = s.duplicate(true)
	sujo.permanent.erase("world_belts")
	sujo.career["ladder_index"] = 14  # passou do Soberano (cinturao nacional), antes do Bento
	gs.aplicar_save(sujo)
	checar_igual(gs.local_id, "elite", "save no templo sem cinturao mundial volta ao complexo")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("templo")), "...com aviso")
	checar(gs.quantidade_gerador("temple_climbers") == 0 and not gs.permanente.has("temple_reached"), "gerador zerado e temple_reached removido")
	# 2) gerador do templo fora do templo e ignorado
	var s2: Dictionary = s.duplicate(true)
	s2.career.location = "elite"
	gs.aplicar_save(s2)
	checar_igual(gs.quantidade_gerador("temple_climbers"), 0, "gerador do templo fora do templo e zerado")
	# 3) save certo volta inteiro
	gs.aplicar_save(s.duplicate(true))
	checar(gs.local_id == "temple" and gs.quantidade_gerador("temple_climbers") == 1 and bool(gs.permanente.get("temple_reached", false)), "save certo: templo, gerador e temple_reached")
	checar(gs.marco("temple_arrival"), "marco temple_arrival volta")
	# 4) reforco sem estar no templo e removido
	var s4: Dictionary = s.duplicate(true)
	s4.career.location = "elite"
	s4.career.generators.erase("temple_climbers")
	s4.career["crew_upgrades"] = ["climb_up_1"]
	gs.aplicar_save(s4)
	checar(not gs.reforcos_comprados.has("climb_up_1"), "reforco do templo fora do templo e removido")
	# 5) temple_reached sem cinturao mundial e removido
	var s5: Dictionary = s.duplicate(true)
	s5.permanent.erase("world_belts")
	s5.career.location = "elite"
	gs.aplicar_save(s5)
	checar(not gs.permanente.has("temple_reached") and not gs.permanente.has("temple_campaign"), "temple_reached sem cinturao mundial e descartado")
	# 6) save sem nenhum campo novo abre igual
	var limpo: Dictionary = s.duplicate(true)
	for k in ["temple_reached", "temple_campaign"]:
		limpo.permanent.erase(k)
	limpo.career.location = "elite"
	limpo.career.generators.erase("temple_climbers")
	gs.aplicar_save(limpo)
	checar(not gs.permanente.has("temple_reached") and gs.local_id == "elite", "save sem os campos novos abre normal")
	_liberar(gs)


func _teste_nada_muda_antes() -> void:
	# quem nunca venceu o Bento: nenhum campo novo no save, nada novo na API
	var gs := _novo("f9c1_antes")
	gs.indice_escada = 14
	gs.local_id = "elite"
	gs.dinheiro = 1.0e9
	var s: Dictionary = gs.para_save()
	checar(not s.permanent.has("temple_reached") and not s.permanent.has("temple_campaign"), "sem Bento: save sem temple_*")
	checar(not s.school.milestones.has("temple_arrival") and not s.school.milestones.has("temple_notice_seen"), "sem Bento: sem marcos do templo")
	checar(gs.estado_mudanca() == "locked" and not gs.mudar(), "sem Bento: o botao do templo nao existe")
	checar(gs.aviso_templo().is_empty() and gs.objetos_do_templo().is_empty(), "sem Bento: sem aviso nem objetos")
	checar(gs.dica_bento_da_escolha("boxing").is_empty(), "sem Bento: sem etiqueta na janela da arte")
	checar_igual(gs.reserva_mudanca(), 0.0, "sem Bento: LOJA livre")
	# vencer o Bento sem o templo nos dados (arquivo ausente) = jogo da 9b
	_liberar(gs)


func _teste_sem_capuz_no_templo() -> void:
	var gs := _no_templo("f9c1_capuz")
	checar(gs.no_complexo(), "no_complexo() vale do complexo em diante (templo incluso)")
	checar_igual(gs.capuz_visivel(), "", "sem capuz no templo")
	_liberar(gs)


func _teste_ciclo_do_dia() -> void:
	var gs := _no_templo("f9c1_ciclo")
	checar_igual(gs.templo.ciclo.phases, ["dawn", "morning", "noon", "afternoon", "sunset", "night"], "6 fases na ordem da arte")
	checar_igual(float(gs.templo.ciclo.seconds), 720.0, "volta de 720 s")
	gs.segundos_campanha = 0.0
	var c0: Dictionary = gs.ciclo_do_dia()
	checar(c0.phase == "afternoon" and c0.next_phase == "sunset" and c0.step == 0, "o templo abre na tarde, parado")
	gs.segundos_campanha = 71.9
	checar_igual(int(gs.ciclo_do_dia().step), 0, "72 s parado")
	gs.segundos_campanha = 72.0
	checar_igual(int(gs.ciclo_do_dia().step), 1, "a troca comeca no degrau 1")
	gs.segundos_campanha = 75.0
	checar_igual(int(gs.ciclo_do_dia().step), 2, "3 s por degrau")
	gs.segundos_campanha = 119.9
	checar_igual(int(gs.ciclo_do_dia().step), 16, "ultimo degrau = 16")
	gs.segundos_campanha = 120.0
	var c1: Dictionary = gs.ciclo_do_dia()
	checar(c1.phase == "sunset" and c1.step == 0, "depois de 120 s: por do sol, parado")
	gs.segundos_campanha = 600.0
	checar_igual(str(gs.ciclo_do_dia().phase), "noon", "6a parte (a partir da tarde): meio-dia")
	gs.segundos_campanha = 720.0 * 3.25
	checar(absf(float(gs.ciclo_do_dia().cycle) - 0.25) < 1.0e-9, "a volta recomeca")
	var antes: float = gs.mult_local()
	gs.segundos_campanha = 720.0 * 0.9
	checar_igual(gs.mult_local(), antes, "o ciclo nao muda nenhum numero")
	_liberar(gs)


func _teste_dialogos() -> void:
	var gs := _novo("f9c1_dialogos")
	var d: DialogosData = gs.dialogos
	var l: Dictionary = d.linha("cl_primeiro_templo")
	checar(not l.is_empty() and str(l.repeat) == "once" and str(l.trigger) == "temple_arrival" and str(l.speaker) == "coach", "fala do Osmar na 1a chegada (once)")
	checar(not d.gatilho("temple_arrival").is_empty(), "gatilho temple_arrival existe")
	var volta := 0
	for id in ["templo_volta_1", "templo_volta_2", "templo_volta_3"]:
		var v: Dictionary = d.linha(id)
		if not v.is_empty() and str(v.get("group", "")) == "templo_volta" and str(v.repeat) == "rest":
			volta += 1
	checar_igual(volta, 3, "grupo templo_volta com 3 frases (repeat rest)")
	checar(d.duracao_fala("cl_primeiro_templo") <= 15.0, "fala de chegada cabe em 15 s")
	_liberar(gs)


func _teste_arquivo_ausente() -> void:
	var t := TemploData.carregar_templo("res://data/nao_existe.json")
	checar(not t.ativo and t.objetos.is_empty() and t.dica_bento.is_empty(), "temple.json ausente = jogo da 9b")
