extends "res://tests/test_base.gd"
## Fase 10f1 (Dojo no fim da realidade): local 6 e requisito `secret_owner`, mudança com preço, x32, O COMPASSO e 4 reforços, volta da vitória
## (curva, teto exato, relógio só com a sala ativa, APOSENTAR), rasgo do crítico, sinal, fala da chegada, save v13 só com opcionais
## e "nada muda antes de vencer o dono". Referência: docs/fases/fase10f1-design.md. Casos exatos: tests/data/fase10f1_casos.json.
## Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10f1_casos.json"

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_dados_e_casos()
	_teste_gerador_e_producao()
	_teste_mudanca_e_chegada()
	_teste_curva_da_volta()
	_teste_aposentar()
	_teste_relogio()
	_teste_volta_info_e_dica()
	_teste_rasgo_e_sinal()
	_teste_saves()
	_teste_nada_muda_antes()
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


## Campanha completa no templo (a escada passou do dono do torneio), pronta para o MUDAR do dojo.
func _no_dono(gs: Node, dinheiro: float = 1000000.0) -> void:
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
	gs.permanente["elite_campaign"] = 1
	gs.permanente["temple_campaign"] = 1
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.dinheiro = dinheiro
	gs.fight_day = -1


func _no_dojo(nome: String) -> Node:
	var gs := _novo(nome)
	_no_dono(gs)
	gs.mudar()
	return gs


func _teste_dados_e_casos() -> void:
	var gs := _novo("f10f1_dados")
	checar(gs.dojo.ativo and gs.dojo_existe() and gs.dojo.local == "dojo", "dojo.json lido")
	checar_igual(gs.academia.destino_mudanca("temple").id, "dojo", "destino do templo = dojo")
	checar(gs.academia.destino_mudanca("dojo").is_empty(), "do dojo nao ha destino")
	checar_igual(gs.academia.locais.size(), 6, "6 locais")
	var loc: Dictionary = gs.academia.local("dojo")
	checar_igual(str(loc.move.requires), "secret_owner", "o dojo pede o dono vencido")
	checar_igual(loc.move.cost, float(casos.move.cost), "custo da mudanca (casos)")
	checar_igual(loc.training_mult, float(casos.move.training_mult), "multiplicador x32 (casos)")
	checar_igual(str(loc.apparatus_suffix), "_dojo", "sufixo dos aparelhos")
	checar_igual(str(loc.fight_arena), "", "sem arena de luta")
	checar_igual(str(loc.name), gs.texto_ui("dojo_name"), "nome do local vem do texto")
	checar("secret_owner" in GymData.REQUISITOS, "requisito secret_owner conhecido")
	var p: Dictionary = casos.victory_lap.params
	var v: Dictionary = gs.dojo.volta
	checar(float(v.cap_share) == float(p.cap_share) and float(v.half_life_s) == float(p.half_life_s) and float(v.end_s) == float(p.end_s) and float(v.hint_s) == float(p.hint_s),
		"parametros da volta (casos)")
	var tear: Dictionary = gs.dojo.rasgo
	checar(int(tear.frames) == 4 and float(tear.tear_s) == 0.8 and tear.spots.size() == 6, "rasgo: 4 quadros, 0,8 s, 6 pontos")
	_liberar(gs)


func _teste_gerador_e_producao() -> void:
	var gs := _novo("f10f1_gerador")
	var g: Dictionary = gs.centro.gerador("dojo_compass")
	checar(not g.is_empty() and str(g.min_location) == "dojo", "O COMPASSO junto dos do centro (local dojo)")
	var ok := true
	for c in casos.generator_cost:
		ok = ok and Economia.custo_gerador(g.base_cost, g.growth, int(c.n)) == float(c.cost)
	checar(ok, "custo do COMPASSO 0..%d bate com os casos" % (casos.generator_cost.size() - 1))
	checar_igual(g.production, 5000000.0, "COMPASSO produz 5.000.000")
	checar_igual(g.draw_thresholds, [1, 5, 12, 25], "desenho 1/5/12/25")
	checar_igual(str(g.name), "O Compasso", "nome vem do texto")
	checar_igual(str(g.short_name), "COMPASSO", "nome curto vem do texto")
	checar_igual(gs.dados.reforcos.filter(func(r: Dictionary) -> bool: return str(r.generator) == "dojo_compass").size(), 4, "4 reforcos")
	for r0 in casos.crew_upgrades:
		var r: Dictionary = gs.dados.reforco(str(r0.id))
		checar(not r.is_empty() and int(r.need) == int(r0.need) and float(r.cost) == float(r0.cost) and float(r.mult) == float(r0.mult),
			"reforco %s: precisa %d, custa %s, x%s" % [r0.id, r0.need, r0.cost, r0.mult])
		checar_igual(str(gs.dados.reforco(str(r0.id)).effect_text), "COMPASSO RENDE x2", "efeito do reforco %s" % r0.id)
	# produzem so no dojo
	gs.geradores["dojo_compass"] = 1
	checar_igual(gs.producao_gerador("dojo_compass"), 0.0, "fora do dojo o COMPASSO nao produz")
	gs.local_id = "dojo"
	var base1: float = gs.producao_gerador("dojo_compass")
	checar(base1 > 0.0, "no dojo o COMPASSO produz")
	var fator: float = base1 / 5000000.0
	ok = true
	var visto := 0
	for c in casos.generator_production:
		gs.geradores["dojo_compass"] = int(c.qtd)
		gs.reforcos_comprados = []
		for i in int(c.refs):
			gs.reforcos_comprados.append("compass_up_%d" % (i + 1))
		var esperado: float = float(c.base_s) * fator
		var obtido: float = gs.producao_gerador("dojo_compass")
		if absf(obtido - esperado) > absf(esperado) * 1.0e-9:
			ok = false
			print("  produção %d x %d reforços: obtido %s, esperado %s" % [int(c.qtd), int(c.refs), str(obtido), str(esperado)])
		visto += 1
	checar(ok and visto == casos.generator_production.size(), "producao com 0-4 reforcos (%d casos)" % visto)
	# comprar: caro demais sem treino, compra com treino
	gs.geradores["dojo_compass"] = 0
	gs.reforcos_comprados = []
	gs.treino = 9.0e12
	checar(not gs.comprar_gerador("dojo_compass"), "sem 10T nao compra")
	gs.treino = 1.0e13
	checar(gs.comprar_gerador("dojo_compass") and gs.quantidade_gerador("dojo_compass") == 1, "com 10T compra o 1o COMPASSO")
	gs.treino = 1.0e15
	checar(gs.comprar_reforco("compass_up_1") and not gs.comprar_reforco("compass_up_2"), "reforco 1 compra; o 2 precisa de 3 unidades")
	_liberar(gs)


func _teste_mudanca_e_chegada() -> void:
	var gs := _novo("f10f1_mudanca")
	# templo, dono NAO vencido nesta campanha: o botao nao existe, reserva 0
	_no_dono(gs, 5.0e6)
	gs.indice_escada = 21  # antes do dono (indice 21): a escada ainda nao passou dele
	checar(not gs.dono_vencido_na_campanha(), "indice 21: dono ainda nao vencido")
	checar_igual(gs.estado_mudanca(), "locked", "sem o dono vencido o MUDAR do dojo nao aparece")
	checar_igual(gs.reserva_mudanca(), 0.0, "reserva da LOJA = 0 antes do dono")
	checar(not gs.pode_mudar() and not gs.mudar(), "mudar() recusa sem o dono vencido")
	# dono vencido, sem dinheiro
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.dinheiro = 999999.0
	checar(gs.dono_vencido_na_campanha(), "escada completa: dono vencido nesta campanha")
	checar_igual(gs.estado_mudanca(), "missing", "dono vencido e sem $1.000.000: apagado")
	checar_igual(gs.reserva_mudanca(), 1000000.0, "depois do dono a LOJA reserva $1.000.000")
	var m: Dictionary = gs.mudanca()
	checar(m.location == "dojo" and m.cost == 1000000.0 and m.mult == 32.0, "cartao da mudanca: dojo, 1.000.000, x32")
	checar(str(m.title) == gs.texto_ui("move_title_dojo") and str(m.effect_text).contains("32"), "cartao usa move_title_dojo e o efeito")
	checar(str(m.no_fights_text) != "" and str(m.arrived_text) != "" and str(m.hud_next_text) != "", "textos do dojo no cartao")
	checar_igual(str(m.hud_next_text), gs.texto_ui("hud_next_move_dojo"), "HUD pede a mudanca (hud_next_move_dojo)")
	gs.dinheiro = 1000000.0
	checar_igual(gs.estado_mudanca(), "ready", "com os dois: pronto")
	checar(not gs.permanente.has("dojo_reached") and gs.dojo_estado.is_empty(), "antes da mudanca nada gravado")
	var pote: int = gs.legado_em_jogo()
	checar(gs.mudar(), "mudar() leva ao dojo")
	checar(gs.local_id == "dojo" and gs.dinheiro == 0.0, "no dojo e sem o dinheiro")
	checar(gs.no_dojo() and not gs.no_templo(), "no_dojo() verdadeiro, no_templo() falso")
	checar(gs.mudanca().is_empty() and gs.estado_mudanca() == "none", "no dojo nao ha mudanca")
	checar_igual(gs.mult_local(), 32.0, "treino x32 no dojo")
	checar(gs.permanente.get("dojo_reached", false) == true and int(gs.permanente.get("dojo_campaign", 0)) >= 1, "permanent.dojo_reached e dojo_campaign")
	checar(gs.marco("dojo_arrival"), "marco dojo_arrival")
	checar(int(gs.dojo_estado.base) == pote and float(gs.dojo_estado.s) == 0.0, "pote da chegada congelado e relogio em 0")
	checar_igual(gs.volta_do_dojo(), 0, "volta = 0 na chegada")
	# o templo em diante inclui o dojo
	checar(gs.local_alcanca("temple") and gs.local_alcanca("elite") and gs.no_complexo(), "local_alcanca(temple/elite) e no_complexo() valem no dojo")
	checar(gs.para_save().career.has("dojo") and gs.para_save().career.location == "dojo", "save: career.location dojo e career.dojo")
	# mudar nunca tira nada
	_liberar(gs)
	# bonus da arvore entram no multiplicador (casos)
	var g2 := _no_dojo("f10f1_mult")
	var ok := true
	for par in casos.mult_local:
		g2._bonus["gym_training_bonus"] = float(par.gym_training_bonus)
		ok = ok and absf(g2.mult_local() - float(par.mult)) < 1.0e-9
	checar(ok, "mult do dojo com 0 / 0,5 / 1,25 de bonus (casos)")
	g2._bonus["gym_training_bonus"] = 0.0
	# 7a melhoria (templo) segue valendo e o nivel 7 nao volta a 6
	for ap in g2.dados.aparelhos:
		g2.niveis_melhoria[ap.id] = ap.upgrades.size() + g2._centro.extras_validas(str(ap.id)).size()
	var s: Dictionary = g2.para_save()
	g2.aplicar_save(s.duplicate(true))
	var teto_ok := true
	for ap in g2.dados.aparelhos:
		if g2.aparelho_montado(str(ap.id)):
			teto_ok = teto_ok and g2.niveis_melhoria[ap.id] == ap.upgrades.size() + g2._centro.extras_validas(str(ap.id)).size() and g2.niveis_melhoria[ap.id] >= 7
	checar(teto_ok, "nivel 7 das melhorias segue no dojo")
	_liberar(g2)


func _teste_curva_da_volta() -> void:
	var gs := _novo("f10f1_curva")
	var ok := true
	var n := 0
	for c in casos.victory_lap.curve:
		var v: int = gs._dojo.calcular(int(c.base), float(c.s))
		var r: float = gs._dojo.ritmo(int(c.base), float(c.s))
		if v != int(c.legacy) or absf(r - float(c.rate_per_min)) > 2.0e-6:
			ok = false
			print("  curva base %d s %s: volta %d (esperado %d), ritmo %s (esperado %s)" % [int(c.base), str(c.s), v, int(c.legacy), str(r), str(c.rate_per_min)])
		n += 1
	checar(ok and n == 96, "curva da volta: %d pontos batem com os casos" % n)
	checar_igual(gs._dojo.calcular(40000, 2400.0), 30000, "teto exato aos 40 min (75% de 40.000)")
	checar_igual(gs._dojo.calcular(40000, 1.0e9), 30000, "e nunca passa do teto")
	checar_igual(gs._dojo.calcular(40000, -5.0), 0, "s negativo = 0")
	var anterior := -1
	var cresce := true
	for k in range(0, 49):
		var vv: int = gs._dojo.calcular(112573, float(k) * 50.0)
		cresce = cresce and vv >= anterior and vv <= int(floor(112573 * 0.75))
		anterior = vv
	checar(cresce, "a volta so cresce e fica sempre abaixo do teto")
	_liberar(gs)


func _teste_aposentar() -> void:
	var gs := _novo("f10f1_aposentar")
	var ok := true
	for e in casos.retire_examples:
		gs.cinturao = bool(e.belt)
		gs._bonus["legacy_bonus"] = float(e.legacy_bonus)
		var lap: int = gs._dojo.calcular(int(e.pot_before), float(e.s))
		var total: int = gs._carreira.total_do_pote(int(e.pot_before) + lap)
		if lap != int(e.lap) or int(e.pot_before) + lap != int(e.pot) or total != int(e.total):
			ok = false
			print("  APOSENTAR pote %d s %s: volta %d (esperado %d), total %d (esperado %d)" % [int(e.pot_before), str(e.s), lap, int(e.lap), total, int(e.total)])
	checar(ok, "5 exemplos de APOSENTAR com a volta batem (%d)" % casos.retire_examples.size())
	_liberar(gs)
	# no jogo: a volta entra no pote e no previa_aposentar
	var g := _no_dojo("f10f1_aposentar2")
	g.fama = 40000
	var sem: int = g.previa_aposentar().total
	var pote_sem: int = g.legado_em_jogo()
	g.dojo_estado = {"base": pote_sem, "s": 600.0}
	var lap2: int = g._dojo.calcular(pote_sem, 600.0)
	checar(lap2 > 0 and g.legado_em_jogo() == pote_sem + lap2, "legado_em_jogo() soma a volta")
	checar(int(g.previa_aposentar().total) > sem, "previa_aposentar() leva a volta")
	checar_igual(g._dojo.legado_da_volta(), int(g.previa_aposentar().total) - sem, "legado_da_volta() = diferenca do APOSENTAR")
	var total_antes: int = g.previa_aposentar().total
	var legado_antes: int = int(g.permanente.legacy_total)
	var fim: Dictionary = g.aposentar()
	checar(not fim.is_empty() and int(fim.legacy_gained) == total_antes, "aposentar leva o Legado com a volta")
	checar_igual(int(g.permanente.legacy_total), legado_antes + total_antes, "Legado somado no permanent")
	checar(int(fim.summary.get("dojo_lap", 0)) == total_antes - sem, "resumo do fim traz dojo_lap")
	var tf: Dictionary = g.textos_fim()
	checar(str(tf.dojo_lap_line).contains(str(total_antes - sem)) and str(tf.dojo_lap_line) != "", "textos_fim: linha da volta da vitoria")
	g.nova_carreira()
	checar(g.dojo_estado.is_empty() and g.local_id != "dojo" and not g.para_save().career.has("dojo"), "campanha nova zera a volta e sai do dojo")
	_liberar(g)
	# aposentar na campanha comum nao traz a linha
	var g2 := _novo("f10f1_aposentar3")
	g2.fama = 100
	var f2: Dictionary = g2.aposentar()
	checar(not f2.summary.has("dojo_lap") and str(g2.textos_fim().dojo_lap_line) == "", "fora do dojo: sem a linha da volta")
	_liberar(g2)


func _teste_relogio() -> void:
	var gs := _no_dojo("f10f1_relogio")
	gs.fama = 40000
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 0.0}
	for i in 10:
		gs.tick(1.0)
	checar(absf(float(gs.dojo_estado.s) - 10.0) < 1.0e-6, "o relogio anda com a sala ativa (10 s)")
	gs.modal_aberto = true
	gs.tick(10.0)
	checar(absf(float(gs.dojo_estado.s) - 10.0) < 1.0e-6, "janela/arvore aberta: o relogio nao anda")
	gs.modal_aberto = false
	gs._balao = {"id": "x", "ate": 1.0e9}
	gs.tick(10.0)
	checar(absf(float(gs.dojo_estado.s) - 10.0) < 1.0e-6, "fala aberta: o relogio nao anda")
	gs._balao = {}
	for i in 5:
		gs.tick(1.0)
	checar(absf(float(gs.dojo_estado.s) - 15.0) < 1.0e-6, "fechou a fala: volta a andar")
	gs.tick(0.0)
	gs.tick(-3.0)
	gs.tick(NAN)
	checar(absf(float(gs.dojo_estado.s) - 15.0) < 1.0e-6, "delta invalido nao mexe no relogio")
	gs.tick(1.0e7)
	checar(absf(float(gs.dojo_estado.s) - 16.0) < 1.0e-6, "um quadro gigante soma no maximo 1 s")
	gs._dojo.pausar_volta(true)
	gs.tick(1.0)
	checar(absf(float(gs.dojo_estado.s) - 16.0) < 1.0e-6, "balao da UI aberto (pausar_volta): o relogio nao anda")
	gs._dojo.pausar_volta(false)
	gs.dojo_estado["s"] = 2399.5
	gs._balao = {}
	gs.tick(1.0)
	checar(float(gs.dojo_estado.s) == 2400.0, "o relogio para no fim (end_s)")
	# fora do dojo nada anda e nada e criado
	var g2 := _novo("f10f1_relogio2")
	g2.tick(30.0)
	checar(g2.dojo_estado.is_empty() and g2._dojo.volta() == 0, "fora do dojo: sem relogio e volta 0")
	# o pote da chegada e congelado: fama nova no dojo nao muda B
	gs.dojo_estado = {"base": 1000, "s": 300.0}
	gs.fama += 5000
	checar_igual(int(gs.dojo_estado.base), 1000, "B nao muda com a fama nova")
	_liberar(gs)
	_liberar(g2)


func _teste_volta_info_e_dica() -> void:
	var gs := _no_dojo("f10f1_info")
	gs.fama = 40000
	var b: int = gs.legado_em_jogo()
	gs.dojo_estado = {"base": b, "s": 0.0}
	var i0: Dictionary = gs.volta_vitoria()
	checar(bool(i0.show) and not bool(i0.hint) and not bool(i0.done) and int(i0.pot_bonus) == 0 and float(i0.share) == 0.0, "chegada: bloco aparece, volta 0")
	checar(int(i0.rate_per_min) > 0 and str(i0.title) != "" and str(i0.help) != "" and str(i0.text).contains("+"), "chegada: ritmo, titulo, ajuda e linha")
	gs.dojo_estado.s = 300.0
	var i1: Dictionary = gs.volta_vitoria()
	checar(int(i1.pot_bonus) == gs._dojo.calcular(b, 300.0) and absf(float(i1.share) - 0.5) < 0.01 and int(i1.legacy_now) > 0, "5 min: metade do teto")
	checar(int(i1.rate_per_min) < int(i0.rate_per_min), "o ritmo cai")
	checar(not bool(gs.dica_aposentar().show), "antes dos 10 min: sem destaque no APOSENTAR")
	gs.dojo_estado.s = 600.0
	var i2: Dictionary = gs.volta_vitoria()
	checar(bool(i2.hint) and not bool(i2.done), "10 min: aviso")
	var d: Dictionary = gs.dica_aposentar()
	checar(bool(d.show) and int(d.legacy) == int(gs.previa_aposentar().total) and str(d.text).contains(str(d.legacy)), "10 min: dica_aposentar() em destaque com o Legado")
	gs.dojo_estado.s = 2400.0
	var i3: Dictionary = gs.volta_vitoria()
	checar(bool(i3.done) and int(i3.rate_per_min) == 0 and absf(float(i3.share) - 1.0) < 1.0e-9, "40 min: VOLTA COMPLETA, ritmo 0, barra cheia")
	checar_igual(str(i3.text), gs.texto_ui("dojo_lap_done"), "texto de volta completa")
	var g2 := _novo("f10f1_info2")
	checar(not bool(g2.volta_vitoria().show) and not bool(g2.dica_aposentar().get("show", false)), "fora do dojo: sem bloco")
	_liberar(gs)
	_liberar(g2)


func _teste_rasgo_e_sinal() -> void:
	var gs := _no_dojo("f10f1_rasgo")
	var eventos: Array = []
	gs.dojo_rasgo.connect(func(info: Dictionary) -> void: eventos.append(info))
	gs.treino = 0.0
	# clicar N vezes: so o critico dispara o rasgo
	var criticos: Array = [0]
	var cliques := 0
	var spots := []
	gs.rng.seed = 99
	var cc := func(ganho: float, critico: bool, _a: String, _b: String, _t: String) -> void:
		if critico:
			criticos[0] += 1
	gs.clicou.connect(cc)
	for i in 400:
		gs.clicar()
		cliques += 1
	checar(criticos[0] > 0 and eventos.size() == criticos[0], "rasgo em 100%% dos criticos do clique (%d de %d) e em nenhum normal" % [eventos.size(), criticos[0]])
	var seq_ok := true
	for k in eventos.size():
		spots.append(str(eventos[k].spot))
		seq_ok = seq_ok and str(eventos[k].spot) == "dojo_tear_spot_%d" % ((k % 6) + 1) and float(eventos[k].tear_s) <= 1.0 and int(eventos[k].frames) == 4
	checar(seq_ok, "pontos em rodizio 1..6, 4 quadros, <= 1 s")
	# auto-soco nunca
	var antes := eventos.size()
	for i in 200:
		gs.auto_socar()
	checar_igual(eventos.size(), antes, "auto-soco nao rasga")
	var r: Dictionary = gs.rasgo_do_dojo()
	checar(not r.is_empty() and r.spots.size() == 6 and str(r.sprite) == "fx_dojo_tear", "rasgo_do_dojo(): config e proximo ponto")
	# sinal
	var s: Dictionary = gs.sinal_do_dojo()
	checar(str(s.id) == "dojo_sign" and str(s.spot) == "dojo_sign_spot" and str(s.hover) != "" and not str(s.hover).contains("\n") and str(s.hover).length() <= 44,
		"sinal: id, ponto e hover de 1 linha (<= 44 letras)")
	var s2: Dictionary = gs.sinal_do_dojo()
	checar(s == s2 and not gs.marco("dojo_sign"), "sinal nunca muda e nao grava marco")
	# fora do dojo nada
	var g2 := _novo("f10f1_rasgo2")
	var ev2: Array = []
	g2.dojo_rasgo.connect(func(info: Dictionary) -> void: ev2.append(info))
	g2.rng.seed = 99
	for i in 400:
		g2.clicar()
	checar(ev2.is_empty() and g2.rasgo_do_dojo().is_empty() and g2.sinal_do_dojo().is_empty(), "fora do dojo: sem rasgo e sem sinal")
	_liberar(gs)
	_liberar(g2)


func _teste_saves() -> void:
	var gs := _no_dojo("f10f1_saves")
	gs.treino = 1.0e15
	gs.comprar_gerador("dojo_compass")
	gs.comprar_reforco("compass_up_1")
	gs.fama = 20000
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 123.5}
	var s: Dictionary = gs.para_save()
	checar_igual(SaveStore.VERSAO_ATUAL, 13, "o save continua v13")
	checar(s.career.dojo.s == 123.5 and int(s.career.dojo.base) > 0 and s.career.location == "dojo", "career.dojo gravado")
	# 1) dojo sem o dono vencido nesta campanha volta para o templo, com aviso
	var sujo: Dictionary = s.duplicate(true)
	sujo.career["ladder_index"] = 21
	gs.aplicar_save(sujo)
	checar_igual(gs.local_id, "temple", "save no dojo sem o dono vencido volta ao templo")
	checar(gs.avisos.any(func(a: String) -> bool: return a.contains("dojo")), "...com aviso")
	checar(gs.quantidade_gerador("dojo_compass") == 0 and gs.dojo_estado.is_empty(), "COMPASSO zerado e career.dojo removido")
	# 2) COMPASSO fora do dojo e ignorado; career.dojo fora do dojo descartado
	var s2: Dictionary = s.duplicate(true)
	s2.career.location = "temple"
	gs.aplicar_save(s2)
	checar(gs.quantidade_gerador("dojo_compass") == 0 and gs.dojo_estado.is_empty(), "COMPASSO e career.dojo fora do dojo: descartados")
	checar(not gs.reforcos_comprados.has("compass_up_1"), "reforco do COMPASSO fora do dojo removido")
	# 3) save certo volta inteiro
	gs.aplicar_save(s.duplicate(true))
	checar(gs.local_id == "dojo" and gs.quantidade_gerador("dojo_compass") == 1 and bool(gs.permanente.get("dojo_reached", false)), "save certo: dojo, COMPASSO e dojo_reached")
	checar(gs.reforcos_comprados.has("compass_up_1") and absf(float(gs.dojo_estado.s) - 123.5) < 1.0e-9, "reforco e tempo de dojo voltam")
	checar(gs.marco("dojo_arrival"), "marco dojo_arrival volta")
	# 4) base alto demais e s fora da faixa
	var s4: Dictionary = s.duplicate(true)
	s4.career.dojo = {"base": 999999999, "s": 9.0e9}
	gs.aplicar_save(s4)
	checar(int(gs.dojo_estado.base) <= gs.legado_em_jogo() and float(gs.dojo_estado.s) == 2400.0, "base preso no pote atual e s preso em end_s")
	checar(gs.avisos.size() > 0, "...com aviso")
	var s5: Dictionary = s.duplicate(true)
	s5.career.dojo = {"base": -50, "s": -3.0}
	gs.aplicar_save(s5)
	checar(int(gs.dojo_estado.base) >= 0 and float(gs.dojo_estado.s) == 0.0, "valores negativos viram 0")
	var s6: Dictionary = s.duplicate(true)
	s6.career.erase("dojo")
	gs.aplicar_save(s6)
	checar(not gs.dojo_estado.is_empty() and float(gs.dojo_estado.s) == 0.0, "no dojo sem career.dojo: recomeca do pote atual")
	# 5) dojo_reached sem a ficha do dono removido
	var s7: Dictionary = s.duplicate(true)
	s7.permanent["secret"] = {}
	gs.aplicar_save(s7)
	checar(not gs.permanente.has("dojo_reached") and not gs.permanente.has("dojo_campaign"), "dojo_reached sem a ficha do dono: removido")
	# 6) id de local desconhecido e lixo
	var s8: Dictionary = s.duplicate(true)
	s8.career.dojo = "lixo"
	gs.aplicar_save(s8)
	checar(not gs.dojo_estado.is_empty(), "career.dojo invalido no dojo: recomeca sem erro")
	_liberar(gs)


func _teste_nada_muda_antes() -> void:
	var gs := _novo("f10f1_antes")
	var s: Dictionary = gs.para_save()
	checar(not s.career.has("dojo") and not s.permanent.has("dojo_reached") and not s.permanent.has("dojo_campaign"), "campanha comum: nenhum campo novo no save")
	checar_igual(gs.volta_do_dojo(), 0, "volta 0")
	checar(gs.dojo_estado.is_empty() and gs.rasgo_do_dojo().is_empty() and gs.sinal_do_dojo().is_empty(), "sem rasgo, sem sinal")
	checar_igual(gs.vista_menu_dojo(), "", "menu sem a vista do dojo")
	# templo com o dono NAO vencido: tudo como na 10e2
	_no_dono(gs, 5.0e6)
	gs.indice_escada = 21
	checar(gs.estado_mudanca() == "locked" and gs.reserva_mudanca() == 0.0, "templo antes do dono: trancado e sem reserva")
	checar(gs.geradores_do_local().all(func(g: Dictionary) -> bool: return str(g.id) != "dojo_compass"), "O COMPASSO nao aparece fora do dojo")
	checar_igual(gs.legado_em_jogo(), int(floor(gs.fama * gs.lutas.carreira.legacy_per_fame + 1.0e-9)) + int(gs.lutas.carreira.belt_legacy_bonus) + gs.legado_da_escolinha(), "pote igual ao de antes")
	_liberar(gs)


func _teste_dialogos() -> void:
	var gs := _novo("f10f1_dialogos")
	_no_dono(gs)
	var info: Dictionary = gs.chegada_do_dojo()
	checar(info.first_lines == ["cl_primeiro_dojo", "cl_primeiro_dojo_2", "cl_primeiro_dojo_3"] and str(info.again_group) == "dojo_volta"
		and float(info.max_seconds) == 15.0 and float(info.view_hold_s) == 1.5 and bool(info.first), "chegada_do_dojo(): 3 baloes, grupo das voltas, 15 s, vista 1,5 s")
	checar(not gs.dialogos.gatilho("dojo_arrival").is_empty() and not gs.dialogos.gatilho("dojo_arrival_more").is_empty(), "gatilhos dojo_arrival e dojo_arrival_more")
	gs.mudar()
	var disparou := false
	for g in gs._gatilhos_quadro:
		disparou = disparou or str(g.id) == "dojo_arrival"
	checar(disparou, "mudar() para o dojo dispara o gatilho dojo_arrival (fala do Osmar)")
	var total := 0.0
	for id in info.first_lines:
		total += gs.dialogos.duracao_fala(str(id))
	checar(total <= 15.0 and total > 0.0, "os 3 baloes da 1a chegada cabem em 15 s (%.1f s)" % total)
	var l: Dictionary = gs.dialogos.linha("cl_primeiro_dojo")
	checar(str(l.repeat) == "once" and str(l.trigger) == "dojo_arrival" and str(l.speaker) == "coach", "cl_primeiro_dojo: Osmar, uma vez")
	checar_igual(gs.vista_menu_dojo(), "menu_dojo_view", "menu com a vista do dojo depois da 1a chegada")
	var voltas := 0
	for l2 in gs.dialogos.linhas:
		if str(l2.get("group", "")) == "dojo_volta":
			voltas += 1
	checar(voltas >= 2 and voltas <= 3, "grupo dojo_volta: 2 a 3 falas")
	_liberar(gs)


func _teste_arquivo_ausente() -> void:
	var gs := _novo("f10f1_ausente")
	var d := DojoData.carregar_dojo("res://data/nao_existe_dojo.json")
	checar(not d.ativo and d.reforcos.is_empty() and d.geradores.is_empty(), "dojo.json ausente = dojo desligado")
	# valores ruins usam o padrao do design
	var v := d._ler_volta({"cap_share": 7.0, "half_life_s": -1.0, "end_s": 100.0, "hint_s": 500.0})
	checar(float(v.cap_share) == 0.75 and float(v.half_life_s) == 300.0 and float(v.end_s) == 2400.0 and float(v.hint_s) == 600.0, "volta com valores ruins: padrao do design")
	var t := d._ler_rasgo({"tear_s": 5.0, "frames": 1})
	checar(float(t.tear_s) == 0.8 and int(t.frames) == 4 and t.spots.size() == 6, "rasgo com valores ruins: padrao")
	_liberar(gs)
