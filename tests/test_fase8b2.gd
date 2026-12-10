extends "res://tests/test_base.gd"
## Fase 8b2 (Complexo Pico Azul): mudança (custo, requisito, reserva), multiplicador, Comissão técnica e reforços, 6ª melhoria, região ELITE,
## respeito do James (5 balões, 1 vez), falas rival_jr_*, cartaz, save sujo e "nada muda antes do cinturão nacional".
## Referência: tools/sim/fase8b2_sim.py e docs/fases/fase8b2-design.md. Casos exatos: tests/data/fase8b2_casos.json.
## Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase8b2_casos.json"
const I_CAMPEAO := 13  # índice do campeão nacional na escada (a escada completa tem 14)

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_dados_e_casos()
	_teste_mudanca_e_reserva()
	_teste_chegada()
	_teste_comissao_e_reforcos()
	_teste_melhoria_6()
	_teste_arvore()
	_teste_respeito()
	_teste_falas_depois_do_respeito()
	_teste_saves()
	_teste_nada_muda_antes()
	_teste_sem_capuz_no_complexo()
	_teste_pontos_do_complexo()
	_teste_dialogos()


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


## Campanha completa no centro (campeão vencido), pronta para o MUDAR do complexo.
func _no_campeao(gs: Node, dinheiro: float = 100000.0) -> void:
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "center"
	gs.permanente["regional_belts"] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["national_belts"] = 1
	gs.dinheiro = dinheiro
	gs.fight_day = -1


func _no_complexo(nome: String) -> Node:
	var gs := _novo(nome)
	_no_campeao(gs)
	gs.mudar()
	return gs


func _teste_dados_e_casos() -> void:
	var gs := _novo("f8b2_dados")
	checar(gs.elite.ativo and gs.elite.local == "elite", "elite.json lido")
	checar_igual(gs.academia.destino_mudanca("center").id, "elite", "destino do centro = complexo")
	checar_igual(gs.academia.destino_mudanca("elite").id, "temple", "9c1: depois do complexo vem o templo")
	var loc: Dictionary = gs.academia.local("elite")
	checar_igual(str(loc.move.requires), "national_belt", "complexo pede o cinturao nacional")
	checar_igual(loc.move.cost, float(casos.move.cost), "custo da mudanca (casos)")
	checar_igual(loc.training_mult, float(casos.move.training_mult), "multiplicador x8 (casos)")
	checar_igual(str(loc.apparatus_suffix), "_elite", "sufixo dos aparelhos")
	var st: Dictionary = gs.centro.gerador("elite_staff")
	checar(not st.is_empty() and str(st.location) == "elite", "Comissao tecnica junto dos geradores do centro (location elite)")
	var ok := true
	for c in casos.staff_cost:
		ok = ok and Economia.custo_gerador(st.base_cost, st.growth, int(c.n)) == float(c.cost)
	checar(ok, "custo da Comissao 0..%d bate com os casos" % (casos.staff_cost.size() - 1))
	checar_igual(st.production, 5000.0, "Comissao produz 5.000")
	checar_igual(st.draw_thresholds, [1, 5, 12, 25], "desenho 1/5/12/25")
	# reforcos (casos)
	checar_igual(gs.dados.reforcos.filter(func(r: Dictionary) -> bool: return str(r.generator) == "elite_staff").size(), 5, "5 reforcos da Comissao")
	for r0 in casos.staff_upgrades:
		var r: Dictionary = gs.dados.reforco(str(r0.id))
		checar(not r.is_empty() and int(r.need) == int(r0.need) and float(r.cost) == float(r0.cost) and float(r.mult) == float(r0.mult),
			"reforco %s: precisa %d, custa %s, x%s" % [r0.id, r0.need, r0.cost, r0.mult])
	# 6a melhoria (casos)
	for m0 in casos.apparatus_upgrades:
		var lista: Array = gs.centro.melhorias_do(str(m0.apparatus))
		var m: Dictionary = lista.filter(func(x: Dictionary) -> bool: return x.id == m0.id)[0]  # 9c1: a 7a (templo) vem depois da 6a
		checar(str(m.id) == str(m0.id) and float(m.cost) == float(m0.cost) and float(m.multiplier) == float(m0.multiplier) and str(m.location) == "elite",
			"6a melhoria %s: %s, x%s" % [m0.id, m0.cost, m0.multiplier])
	# multiplicador do complexo com os bonus de Ventilador/Piso/ELITE
	gs.local_id = "elite"
	ok = true
	for par in casos.mult_local:
		gs._bonus["gym_training_bonus"] = float(par.gym_training_bonus)
		ok = ok and absf(gs.mult_local() - float(par.mult)) < 1.0e-9
	checar(ok, "mult do complexo com 0..1,25 de bonus (casos)")
	gs._bonus["gym_training_bonus"] = 0.0
	# nos
	var total := 0
	for n0 in casos.elite_nodes:
		var n: Dictionary = gs.lutas.no_da_arvore(str(n0.id))
		checar(int(n.cost) == int(n0.cost) and str(n.effect_type) == str(n0.effect.type) and is_equal_approx(float(n.effect_value), float(n0.effect.value)) and bool(n.root) == bool(n0.root),
			"no %s: %d, %s %s" % [n0.id, n0.cost, n0.effect.type, n0.effect.value])
		total += int(n.cost)
	checar_igual(total, int(casos.elite_region_total), "regiao ELITE soma 60.000")
	_liberar(gs)


func _teste_mudanca_e_reserva() -> void:
	var gs := _novo("f8b2_mudanca")
	# centro, SEM o cinturao nacional: botao trancado, reserva 0
	gs.local_id = "center"
	gs.indice_escada = I_CAMPEAO
	gs.permanente["regional_belts"] = 1
	gs.dinheiro = 1.0e7
	checar(not gs.cinturao_nacional(), "antes do campeao: sem cinturao nacional")
	checar_igual(gs.estado_mudanca(), "locked", "sem o cinturao nacional o MUDAR do complexo nao aparece")
	checar_igual(gs.reserva_mudanca(), 0.0, "reserva da LOJA = 0 antes do campeao")
	checar_igual(gs.loja_estado(9.9e6), "ok", "LOJA gasta livremente antes do campeao")
	checar(not gs.pode_mudar() and not gs.mudar(), "mudar() recusa sem o cinturao nacional")
	# depois do campeao
	_no_campeao(gs, 99999.0)
	checar_igual(gs.estado_mudanca(), "missing", "com o cinturao e sem $100.000: apagado")
	checar_igual(gs.reserva_mudanca(), 100000.0, "depois do campeao a LOJA reserva $100.000")
	var m: Dictionary = gs.mudanca()
	checar(m.location == "elite" and m.cost == 100000.0 and m.mult == 8.0, "cartao da mudanca: complexo, 100.000, x8")
	checar(str(m.title) == gs.texto_ui("move_title_elite") and str(m.title) != "" and str(m.effect_text).contains("8"), "cartao usa move_title_elite e o efeito")
	checar(str(m.no_fights_text) != "" and str(m.arrived_text) != "" and str(m.hud_next_text) != "", "textos do complexo no cartao")
	gs.dinheiro = 100000.0
	checar_igual(gs.estado_mudanca(), "ready", "com os dois: pronto")
	checar(gs.mudar(), "mudar() leva ao complexo")
	checar(gs.local_id == "elite" and gs.dinheiro == 0.0, "no complexo e sem o dinheiro")
	checar(gs.mudanca().location == "temple" and gs.estado_mudanca() == "missing", "9c1: no complexo com o Bento vencido o destino e o templo (sem o dinheiro)")
	checar_igual(gs.reserva_mudanca(), 500000.0, "9c1: a reserva e a do templo")
	checar(gs.no_complexo() and gs.em_academia() and not gs.no_centro(), "no_complexo()/em_academia()")
	checar_igual(gs.mult_local(), 8.0, "treino x8 no complexo")
	checar_igual(gs.sufixo_aparelhos(), "_elite", "sufixo _elite")
	# o texto "proxima versao" virou a vaga no complexo
	checar_igual(gs.texto_ui("belt_national_soon"), "A VAGA NO COMPLEXO ESPERA VOCÊ", "belt_national_soon trocado")
	_liberar(gs)


func _teste_chegada() -> void:
	var gs := _novo("f8b2_chegada")
	_no_campeao(gs)
	gs.geradores["neighbor_kid"] = 7
	gs.niveis_melhoria["punching_bag"] = 2
	gs.treino = 123456.0
	gs.mudar()
	checar(gs.marco("elite_arrival"), "marco elite_arrival gravado")
	checar(bool(gs.permanente.get("elite_reached", false)), "permanent.elite_reached ligado na 1a mudanca")
	checar_igual(int(gs.permanente.get("elite_campaign", 0)), gs.numero_carreira(), "elite_campaign = campanha da 1a mudanca")
	checar(gs._gatilhos_quadro.any(func(g: Dictionary) -> bool: return g.id == "elite_arrival"), "gatilho elite_arrival disparado")
	checar(gs.cena_sala == "", "o complexo nao toca cena")
	checar(gs.geradores["neighbor_kid"] == 7 and gs.niveis_melhoria["punching_bag"] == 2 and gs.treino == 123456.0, "mudar nunca tira nada")
	var salvo: Dictionary = gs.para_save()
	checar(salvo.career.location == "elite" and salvo.permanent.elite_reached == true, "o save leva o complexo e elite_reached")
	# a fala do Osmar: 1 balao, so uma vez
	var d: DialogosData = gs.dialogos
	var l: Dictionary = d.linha("cl_primeiro_complexo")
	checar(not l.is_empty() and str(l.repeat) == "once" and str(l.trigger) == "elite_arrival", "fala do Osmar na chegada (once)")
	_liberar(gs)


func _teste_comissao_e_reforcos() -> void:
	var gs := _no_complexo("f8b2_comissao")
	gs.treino = 1.0e12
	checar(gs.geradores_do_local().any(func(g: Dictionary) -> bool: return g.id == "elite_staff"), "aba EQUIPE do complexo tem a Comissao")
	checar(gs.geradores_do_local().any(func(g: Dictionary) -> bool: return g.id == "center_students"), "...e os Alunos da Raizes seguem")
	checar_igual(gs.custo_gerador("elite_staff"), 500000000.0, "1a unidade custa 500M")
	var t0: float = gs.treino
	checar(gs.comprar_gerador("elite_staff"), "compra a 1a Comissao")
	checar_igual(t0 - gs.treino, 500000000.0, "gastou 500M de Treino")
	checar_igual(gs.custo_gerador("elite_staff"), 625000000.0, "2a custa 625M")
	var fator: float = gs._loja._fator_equipe()
	checar(absf(gs.producao_gerador("elite_staff") - 5000.0 * fator) < 1.0e-6 * 5000.0 * fator, "1 unidade = 5.000 x fator da equipe (x8 do complexo)")
	# producao por quantidade e reforcos (casos)
	var ok := true
	var ids := ["staff_up_1", "staff_up_2", "staff_up_3", "staff_up_4", "staff_up_5"]
	for c in casos.staff_production:
		gs.geradores["elite_staff"] = int(c.qtd)
		gs.reforcos_comprados = ids.slice(0, int(c.refs))
		var esp: float = float(c.base_s) * fator
		ok = ok and absf(gs.producao_gerador("elite_staff") - esp) < 1.0e-6 * esp
	checar(ok, "producao da Comissao por quantidade e reforcos (casos)")
	# reforco: precisa da quantidade e do Treino
	gs.reforcos_comprados = []
	gs.geradores["elite_staff"] = 2
	gs.treino = 1.0e12
	checar(gs.comprar_reforco("staff_up_1"), "Prancheta de aco com 2 unidades (precisa de 1)")
	checar(not gs.comprar_reforco("staff_up_1"), "reforco nao se compra duas vezes")
	checar(not gs.pode_comprar_reforco("staff_up_2"), "Fisio de plantao precisa de 3 unidades")
	gs.geradores["elite_staff"] = 3
	gs.treino = 2.9e9
	checar(not gs.pode_comprar_reforco("staff_up_2"), "sem os 3B nao compra")
	gs.treino = 3.0e9
	checar(gs.comprar_reforco("staff_up_2"), "com 3 unidades e 3B compra")
	checar_igual(gs.reforcos_do_gerador("elite_staff").size(), 5, "a UI lista os 5 reforcos da Comissao")
	# save: a quantidade e os reforcos voltam
	var estado: Dictionary = gs.para_save()
	checar_igual(int(estado.career.generators.elite_staff), 3, "save: Comissao")
	checar(estado.career.crew_upgrades.has("staff_up_2"), "save: reforcos da Comissao")
	gs.aplicar_save(estado)
	checar(gs.quantidade_gerador("elite_staff") == 3 and gs.reforcos_comprados.has("staff_up_2"), "carga: Comissao e reforcos voltam")
	# Comissao nao produz fora do complexo
	gs.local_id = "center"
	checar_igual(gs.producao_gerador("elite_staff"), 0.0, "fora do complexo a Comissao nao produz")
	checar(not gs.pode_comprar_gerador("elite_staff"), "...e nao se compra")
	_liberar(gs)


func _teste_melhoria_6() -> void:
	var gs := _no_complexo("f8b2_melhoria6")
	gs.niveis_melhoria["punching_bag"] = 5
	checar_igual(gs.melhorias_do_aparelho("punching_bag").size(), 6, "complexo: 6 melhorias")
	var m: Dictionary = gs.proxima_melhoria("punching_bag")
	checar(str(m.id) == "bag_elite" and float(m.cost) == 2.0e9 and float(m.multiplier) == 3.0, "6a do saco: 2B, x3")
	var mult5: float = gs.multiplicador_aparelho("punching_bag")
	gs.treino = 1.0e12
	checar(gs.comprar_melhoria("punching_bag"), "compra a 6a")
	checar_igual(gs.multiplicador_aparelho("punching_bag"), mult5 * 3.0, "x3 a mais no aparelho")
	checar(gs.proxima_melhoria("punching_bag").is_empty(), "depois da 6a a linha acabou")
	# o aparelho da arte: pera do Boxe
	checar_igual(float(gs.centro.melhorias_do("speed_bag")[1].cost), 4.0e9, "6a da pera: 4B")
	# na 5a o aparelho ainda deve mostrar a 5a
	if not gs.aparelhos_montados_ids.has("treadmill"):
		gs.aparelhos_montados_ids.append("treadmill")
	gs.niveis_melhoria["treadmill"] = 4
	checar(str(gs.proxima_melhoria("treadmill").id) == "treadmill_center", "a 5a vem antes da 6a")
	# nivel 6 fora do complexo volta a 5 (centro) com aviso
	var estado: Dictionary = gs.para_save()
	estado.career.location = "center"
	gs.aplicar_save(estado)
	checar_igual(gs.niveis_melhoria["punching_bag"], 5, "save sujo: nivel 6 no centro volta a 5")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("centro")), "aviso do nivel 6 fora do complexo")
	_liberar(gs)


func _teste_arvore() -> void:
	var gs := _novo("f8b2_arvore")
	gs.permanente["legacy_total"] = 60000
	checar_igual(gs.estado_mapa("elt_catraca"), "hidden", "regiao ELITE escondida antes da 1a mudanca")
	checar(not gs.arvore_mapa_info().regions.filter(func(r: Dictionary) -> bool: return r.id == "elite")[0].open, "regiao ELITE fechada")
	gs.permanente["elite_reached"] = true
	checar_igual(gs.estado_mapa("elt_catraca"), "visible", "com elite_reached a raiz aparece")
	checar_igual(gs.estado_mapa("elt_pico"), "hidden", "os outros esperam a raiz")
	checar(gs.comprar_no("elt_catraca") and gs.comprar_no("elt_laudo") and gs.comprar_no("elt_vestiario") and gs.comprar_no("elt_pico"), "compra os 4 nos")
	checar_igual(int(gs.permanente.legacy_total), 0, "gastou 60.000")
	var b: Dictionary = gs._arvore.bonus_de(["elt_catraca", "elt_laudo", "elt_vestiario", "elt_pico"])
	checar(is_equal_approx(b.gym_training_bonus, 0.75) and is_equal_approx(b.click_bonus, 0.5) and is_equal_approx(b.passive_bonus, 0.5), "efeitos: treino fora +75%, clique +50%, equipe +50%")
	# a vizinhanca de ctr_metro_8 ganhou a volta
	checar("elt_catraca" in gs.lutas.no_da_arvore("ctr_metro_8").neighbors, "ctr_metro_8 liga na ELITE")
	checar_igual(gs.lutas.no_da_arvore("gym_fan").cost, 700, "no antigo intacto")
	_liberar(gs)


## O James preparado a 1 luta; `elite` liga o complexo "ja alcancado numa campanha anterior".
func _gs_no_james(nome: String, elite: bool, forca: float) -> Node:
	var gs := _novo(nome)
	gs.indice_escada = 12
	gs.local_id = "center"
	gs.permanente["career_number"] = 5
	gs.permanente["regional_belts"] = 1
	if elite:
		gs.permanente["elite_reached"] = true
		gs.permanente["elite_campaign"] = 3
	gs.atributos = {"strength": forca, "agility": forca, "endurance": forca}
	gs.fight_day = 1
	gs.segundos_campanha = 1.0e9
	return gs


func _teste_respeito() -> void:
	# (a) sem o complexo alcancado: nada de respeito
	var a := _gs_no_james("f8b2_resp_a", false, 1.0e13)
	var ia: Dictionary = a.lutar()
	checar(bool(a.luta.result.win) and not ia.has("respect_lines"), "sem elite_reached: vitoria sem respeito")
	a.concluir_luta()
	checar(not a.marco("rival_respect") and not a.james_respeita(), "sem elite_reached: sem marco")
	_liberar(a)
	# (b) com o complexo e a vitoria: 5 baloes, marco, campo, no lugar da fala de depois
	var b := _gs_no_james("f8b2_resp_b", true, 1.0e13)
	var ib: Dictionary = b.lutar()
	checar(bool(b.luta.result.win), "o James perde (forca sobrando)")
	checar_igual(ib.get("respect_lines", []), ["rival_jn_respect_1", "rival_jn_respect_2", "rival_jn_respect_3", "rival_jn_respect_4", "rival_jn_respect_5"], "vitoria: os 5 baloes do respeito")
	checar_igual(ib.get("respect_falas", []).size(), 5, "5 falas com texto")
	checar(float(ib.respect_seconds) == 3.5 and float(ib.respect_max_seconds) == 20.0 and 5.0 * float(ib.respect_seconds) <= float(ib.respect_max_seconds), "3,5 s por balao, 17,5 s <= 20 s")
	checar(str(ib.outro_line) == "" and ib.outro_fala.is_empty(), "o respeito vem NO LUGAR da fala de depois")
	checar(b.marco("rival_respect") and b.james_respeita(), "marco rival_respect gravado ja no LUTAR")
	checar_igual(int(b.escola.rival.respect_campaign), 5, "escola.rival.respect_campaign = campanha")
	checar(b.rival_spoke.after_nac, "after_nac gravado")
	var salvo: Dictionary = b.para_save()
	checar(salvo.school.milestones.has("rival_respect") and int(salvo.school.rival.respect_campaign) == 5, "o save leva o marco e o campo")
	# fechar e abrir no meio dos baloes nao repete
	b.aplicar_save(salvo)
	checar(b.james_respeita() and int(b.escola.rival.respect_campaign) == 5, "recarregar mantem o respeito")
	checar_igual(b.luta_atual().get("respect_lines", []), [], "reabrir a luta nao repete os baloes")
	b.concluir_luta()
	# ...e na proxima luta com o James (outra campanha) nao repete
	var info: Dictionary = b.respeito_do_james()
	checar(info.lines.size() == 5 and info.falas.size() == 5, "API respeito_do_james()")
	# cartaz assinado
	var cz: Dictionary = b.cartaz_do_james()
	checar(cz.spot == "elite_james_poster_spot" and str(cz.text).contains("J. BLINDADO") and str(cz.hover).begins_with("CARTAZ ASSINADO"), "cartaz assinado depois do respeito")
	_liberar(b)
	# (c) com o complexo e a DERROTA: nada de respeito
	var c := _gs_no_james("f8b2_resp_c", true, 1.0)
	var ic: Dictionary = c.lutar()
	checar(not bool(c.luta.result.win) and not ic.has("respect_lines") and not c.marco("rival_respect"), "derrota: sem respeito")
	checar(c.cartaz_do_james().is_empty(), "sem o marco nao ha cartaz")
	_liberar(c)
	# (d) marco ja gravado: nao repete
	var d := _gs_no_james("f8b2_resp_d", true, 1.0e13)
	d._escola._gravar_marco("rival_respect", {}, false)
	var id_: Dictionary = d.lutar()
	checar(not id_.has("respect_lines"), "marco ja gravado: nao repete")
	_liberar(d)
	# (e) a campanha da 1a mudanca nao conta (precisa ser uma campanha DEPOIS)
	var e := _gs_no_james("f8b2_resp_e", true, 1.0e13)
	e.permanente["elite_campaign"] = 5
	checar(not e.lutar().has("respect_lines"), "mesma campanha da 1a mudanca: sem respeito")
	_liberar(e)


func _teste_falas_depois_do_respeito() -> void:
	var gs := _gs_no_james("f8b2_falas", true, 1.0e13)
	checar_igual(gs._nacional.id_depois(true), "rival_jn_after_lose_first_1", "antes do respeito: fala de sempre")
	gs._escola._gravar_marco("rival_respect", {}, false)
	checar_igual(gs.fala_depois_james(true), "rival_jr_after_lose_1", "depois do respeito: James perdeu, 1a vez")
	checar_igual(gs.fala_depois_james(false), "rival_jr_after_win_1", "depois do respeito: James venceu, 1a vez")
	gs.escola["rival"]["nac_met"] = 2
	checar_igual(gs.fala_depois_james(true), "rival_jr_after_lose_many_1", "depois do respeito: James perdeu, de novo")
	checar_igual(gs.fala_depois_james(false), "rival_jr_after_win_many_1", "depois do respeito: James venceu, de novo")
	checar_igual(gs.fala_previa_james(), ["rival_jr_intro_1", "rival_jr_intro_2"], "intro com respeito (nada estudado)")
	gs.escola["rival"]["last_win_type"] = "fast_hands"
	gs.escola["rival"]["last_win_campaign"] = 1
	checar_igual(gs.fala_previa_james(), ["rival_jr_intro_studied_1", "rival_jr_intro_studied_2"], "intro com respeito (estudou o seu jeito)")
	var info: Dictionary = gs.lutar()
	checar(info.intro_lines.size() == 2 and str(info.intro_lines[0]).begins_with("rival_jr_intro"), "lutar() traz as falas rival_jr")
	checar(str(info.outro_line).begins_with("rival_jr_after_"), "e a fala de depois rival_jr")
	_liberar(gs)
	# James regional tambem usa as falas de respeito
	var r := _novo("f8b2_falas_reg")
	r.local_id = "gym"
	r.indice_escada = 9
	r.permanente["regional_belts"] = 1
	r._escola._gravar_marco("rival_respect", {}, false)
	checar(r.fala_previa_james().size() == 2 and str(r.fala_previa_james()[0]) == "rival_jr_intro_1", "James regional: intro rival_jr depois do respeito")
	checar_igual(r.fala_depois_james(true), "rival_jr_after_lose_1", "James regional: depois rival_jr")
	_liberar(r)


func _teste_saves() -> void:
	var gs := _novo("f8b2_saves")
	var base: Dictionary = gs.para_save()
	# elite sem o cinturao nacional volta para o centro
	var e: Dictionary = base.duplicate(true)
	e.career.location = "elite"
	e.career.ladder_index = 12
	e.career.generators["elite_staff"] = 5
	e.career["crew_upgrades"] = ["staff_up_1"]
	e.career.upgrades["punching_bag"] = 6
	e.permanent["regional_belts"] = 1
	e.permanent["center_reached"] = true
	gs.aplicar_save(e)
	checar_igual(gs.local_id, "center", "elite sem o cinturao nacional volta para o centro")
	checar(gs.quantidade_gerador("elite_staff") == 0 and not gs.reforcos_comprados.has("staff_up_1"), "Comissao e reforcos zerados")
	checar_igual(gs.niveis_melhoria["punching_bag"], 5, "6a melhoria volta a 5")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("complexo") or a.contains("Cinturão Nacional")), "avisa a correcao")
	# elite com o cinturao nacional fica
	var ok: Dictionary = base.duplicate(true)
	ok.career.location = "elite"
	ok.career.ladder_index = 14
	ok.career.belt = true
	ok.career.generators["elite_staff"] = 5
	ok.career.upgrades["punching_bag"] = 6
	ok.permanent["regional_belts"] = 1
	ok.permanent["center_reached"] = true
	ok.permanent["national_belts"] = 1
	ok.permanent["elite_reached"] = true
	ok.permanent["elite_campaign"] = 4
	gs.aplicar_save(ok)
	checar(gs.local_id == "elite" and gs.quantidade_gerador("elite_staff") == 5 and gs.niveis_melhoria["punching_bag"] == 6, "elite com o cinturao nacional abre no complexo")
	checar(bool(gs.permanente.elite_reached) and int(gs.permanente.elite_campaign) == 4, "elite_reached e elite_campaign validos")
	# campo ruim: tipos errados viram padrao
	var sujo: Dictionary = base.duplicate(true)
	sujo.permanent["elite_reached"] = "sim"
	sujo.permanent["elite_campaign"] = "x"
	sujo.school["rival"] = {"met": 1, "school_wins": 0, "james_wins": 1, "respect_campaign": "x"}
	gs.aplicar_save(sujo)
	checar(not gs.permanente.has("elite_reached") and not gs.escola.rival.has("respect_campaign"), "campos ruins viram o padrao")
	# no elite comprado liga o campo
	var no: Dictionary = base.duplicate(true)
	no.permanent["skill_nodes"] = ["elt_catraca"]
	gs.aplicar_save(no)
	checar(bool(gs.permanente.get("elite_reached", false)), "no elt_* comprado liga elite_reached")
	_liberar(gs)


func _teste_nada_muda_antes() -> void:
	var gs := _novo("f8b2_antes")
	gs.permanente["regional_belts"] = 1
	var s: Dictionary = gs.para_save()
	checar(not s.permanent.has("elite_reached") and not s.permanent.has("elite_campaign"), "save sem campos da 8b2 antes do complexo")
	checar(not s.school.rival.has("respect_campaign"), "school.rival sem respect_campaign")
	checar(not s.career.generators.has("elite_staff"), "sem Comissao no save antes da compra")
	# campanha no centro com o campeao ainda vivo: jogo de sempre
	gs.local_id = "center"
	gs.indice_escada = 12
	gs.dinheiro = 5.0e6
	checar_igual(gs.estado_mudanca(), "locked", "campeao vivo: MUDAR trancado")
	checar_igual(gs.reserva_mudanca(), 0.0, "campeao vivo: reserva 0")
	checar(gs.melhorias_do_aparelho("punching_bag").size() == 5, "centro: 5 melhorias (a 6a so no complexo)")
	checar(gs.geradores_do_local().all(func(g: Dictionary) -> bool: return g.id != "elite_staff"), "centro: sem Comissao na aba EQUIPE")
	checar(gs.cartaz_do_james().is_empty() and not gs.james_respeita(), "sem respeito antes")
	_liberar(gs)
	# sem o arquivo elite.json o jogo e o da 8b1
	var sem := EliteData.carregar_elite("res://data/nao_existe.json")
	checar(not sem.ativo and sem.geradores.is_empty() and sem.reforcos.is_empty(), "arquivo ausente = jogo da 8b1")


func _teste_dialogos() -> void:
	var d := DialogosData.carregar()
	checar(d.erros.is_empty(), "dialogos validam sem erros: %s" % str(d.erros))
	for id in ["rival_jn_respect_1", "rival_jn_respect_5", "rival_jr_intro_1", "rival_jr_intro_studied_2", "rival_jr_after_win_1",
			"rival_jr_after_win_many_1", "rival_jr_after_lose_1", "rival_jr_after_lose_many_1", "cl_primeiro_complexo"]:
		var l := d.linha(id)
		checar(not l.is_empty() and bool(l.get("enabled", true)), "fala %s existe e esta ligada" % id)
		for linha in str(l.text).split("\n"):
			checar(linha.length() <= DialogosData.COLUNAS_MAX, "%s: linha com %d <= 26 caracteres" % [id, linha.length()])
	checar(not d.gatilho("james_respect").is_empty() and not d.gatilho("elite_arrival").is_empty(), "gatilhos novos")
	checar(d.texto_objeto("elite_james_poster_text") != "" and d.texto_objeto("elite_james_poster_hover") != "", "textos do cartaz")


## Decisao do Diretor (fase8b2-revisao.md): capuz e Esconderijo nao existem no complexo.
func _teste_sem_capuz_no_complexo() -> void:
	var gs := _no_complexo("f8b2_capuz")
	gs.permanente["career_number"] = 5
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 3, "version": 1}
	checar(gs.ronda_aberta(), "a Ronda esta aberta na linhagem")
	checar(str(gs.ronda_cfg.capuz.spot_by_location.get("elite", "")) == "elite_hood_spot", "10a: o ponto do capuz do complexo é o da chave mundial (elite_hood_spot)")
	var h0: float = gs.capuz.hood_s
	for _i in 600:
		gs.tick(1.0)
	checar(gs.capuz_visivel() == "" and gs.capuz_info().is_empty(), "600 s no complexo: nenhum capuz")
	checar_igual(gs.capuz.hood_s, h0, "o relogio do capuz nao anda no complexo")
	checar(gs.ronda_ir().is_empty() and gs.ronda_ir("alley", "").is_empty(), "ronda_ir recusa no complexo (susto e briga)")
	# capuz que ja estava no prego (save de antes) tambem some no complexo
	gs.capuz["open"] = "scare"
	checar(gs.capuz_visivel() == "" and gs.ronda_ir().is_empty(), "capuz no prego do save nao aparece no complexo")
	gs.local_id = "center"
	checar(gs.capuz_visivel() == "scare", "de volta ao centro o capuz do save reaparece")
	_liberar(gs)


## Vulto e beco tem pontos proprios no complexo (os do centro caem atras do cartaz do James).
func _teste_pontos_do_complexo() -> void:
	var gs := _no_complexo("f8b2_pontos")
	var lay: Dictionary = JSON.parse_string(ler("res://assets/sprites/manifest.json")).layout
	checar(lay.has("elite_clipping_black_cat_spot") and lay.has("elite_alley_clipping_spot"), "manifest tem os pontos elite_* do vulto e do beco")
	gs.permanente["career_number"] = 5
	gs.escola.milestones["garage_saved"] = {"campaign": 1, "version": 1}
	var rec: Dictionary = gs.recorte_gato_preto()
	checar(not rec.is_empty() and rec.spot == lay.elite_clipping_black_cat_spot, "recorte do vulto no ponto proprio do complexo")
	var cartaz: Array = lay.elite_james_poster_spot
	var v: Array = lay.elite_clipping_black_cat_spot
	var cr := Rect2(float(cartaz[0]), float(cartaz[1]), 46.0, 62.0)
	checar(not cr.intersects(Rect2(float(v[0]), float(v[1]), 23.0, 28.0)), "vulto fora do cartaz do James")
	for k in lay.elite_alley_clipping_spot:
		var p: Array = lay.elite_alley_clipping_spot[k]
		checar(not cr.intersects(Rect2(float(p[0]), float(p[1]), 15.0, 18.0)), "recorte do beco %s fora do cartaz do James" % k)
	_liberar(gs)
