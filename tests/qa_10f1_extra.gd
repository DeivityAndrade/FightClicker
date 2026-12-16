extends "res://tests/test_base.gd"
## QA 10f1: cenarios que ninguem testou (MUDAR em todos os indices, relogio da volta, save corrompido, Legado so com fim, rasgo, sinal, textos).
## Uso: Godot --headless --script res://tests/qa_10f1_extra.gd   (tudo em user://test/, nunca o save real)

const GameStateScript := preload("res://scripts/game_state.gd")


func _novo(nome: String, calendario: bool = false) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	if not calendario:
		gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 777
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte("boxing", 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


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


func _no_dojo(nome: String, calendario: bool = false) -> Node:
	var gs := _novo(nome, calendario)
	_no_dono(gs)
	gs.mudar()
	gs._gatilhos_quadro.clear()  # a fala de chegada do Osmar para o relogio da volta por natureza; aqui medimos o relogio puro
	gs._balao = {}
	return gs


func rodar_testes() -> void:
	_mudar_em_todos_os_indices()
	_mudar_em_outros_locais()
	_mudar_dinheiro_limite()
	_relogio_estados()
	_relogio_com_calendario_real()
	_salvar_carregar_relogio()
	_legado_so_com_fim()
	_save_lixo()
	_rasgo_rodado()
	_sinal_nao_grava()
	_textos()
	_menu_e_permanente()
	_save_real_copiado()
	_save_ponto_certo_e_errado()


func _mudar_em_todos_os_indices() -> void:
	var gs := _novo("qa10f1_idx")
	_no_dono(gs, 9.0e9)
	var dono := -1
	for i in gs.lutas.adversarios.size():
		if gs._secreto.e_dono(gs.lutas.adversarios[i]):
			dono = i
	print("  indice do dono = %d, escada = %d" % [dono, gs.lutas.adversarios.size()])
	var errado := []
	for i in range(0, gs.lutas.adversarios.size() + 1):
		gs.indice_escada = i
		gs.local_id = "temple"
		gs.dinheiro = 9.0e9
		var est: String = gs.estado_mudanca()
		var esperado := "ready" if i > dono else "locked"
		if est != esperado or (i <= dono and (gs.pode_mudar() or gs.reserva_mudanca() != 0.0)):
			errado.append("%d:%s" % [i, est])
	checar(errado.is_empty(), "MUDAR do templo: locked ate o dono (indice %d) e ready depois, reserva 0 antes %s" % [dono, str(errado)])
	# MUDAR no templo antes do dono nao esconde a mudanca no cartao
	gs.indice_escada = dono
	checar(gs.mudanca().is_empty() or str(gs.mudanca().get("location", "")) != "dojo" or gs.estado_mudanca() == "locked", "antes do dono o cartao nao oferece o dojo como pronto")
	# nova campanha (indice 0) com permanent do dono vencido em campanha antiga: nada
	gs.indice_escada = 0
	checar_igual(gs.estado_mudanca(), "locked", "campanha nova com dono vencido na linhagem: MUDAR trancado")
	_liberar(gs)


func _mudar_em_outros_locais() -> void:
	var gs := _novo("qa10f1_outros")
	_no_dono(gs, 9.0e9)
	for loc in ["garage", "gym", "center", "elite"]:
		if gs.academia.local(loc).is_empty():
			continue
		gs.local_id = loc
		var d: Dictionary = gs.academia.destino_mudanca(loc)
		checar(str(d.get("id", "")) != "dojo", "de %s o destino nao e o dojo (%s)" % [loc, str(d.get("id", ""))])
	_liberar(gs)


func _mudar_dinheiro_limite() -> void:
	var gs := _novo("qa10f1_din")
	_no_dono(gs, 999999.99)
	checar_igual(gs.estado_mudanca(), "missing", "$999.999,99 = FALTA")
	checar(not gs.mudar() and gs.local_id == "temple" and gs.dinheiro == 999999.99, "mudar sem dinheiro: nada acontece, nada descontado")
	gs.dinheiro = 1000000.0
	checar(gs.mudar() and gs.dinheiro == 0.0, "com exatamente $1.000.000 muda e zera")
	checar(not gs.mudar(), "segunda mudar() no dojo recusa")
	var ap_ok := true
	for ap in gs.dados.aparelhos:
		ap_ok = ap_ok and str(gs.academia.local("dojo").apparatus_suffix) == "_dojo"
	checar(ap_ok, "sufixo _dojo dos aparelhos")
	checar_igual(gs.mult_local(), 32.0, "treino x32")
	# dinheiro negativo / NaN / enorme
	var g2 := _novo("qa10f1_din2")
	_no_dono(g2, -5.0)
	checar_igual(g2.estado_mudanca(), "missing", "dinheiro negativo = FALTA")
	g2.dinheiro = 1.0e300
	checar(g2.mudar() and g2.dinheiro > 1.0e299, "dinheiro 1e300 muda sem estourar")
	_liberar(gs)
	_liberar(g2)


func _relogio_estados() -> void:
	var gs := _no_dojo("qa10f1_relogio")
	gs.dojo_estado = {"base": 50000, "s": 0.0}
	var s0 := 0.0
	# cada estado que congela a sala
	var casos := {
		"luta": func() -> void: gs.luta = {"x": 1},
		"fim": func() -> void: gs.fim = {"kind": "retire"},
		"cena_sala": func() -> void: gs.cena_sala = "primeira_academia",
		"treino_fora": func() -> void: gs.treino_fora = "medida",
		"ronda": func() -> void: gs.ronda_ativa = "noite_x",
		"modal": func() -> void: gs.modal_aberto = true,
		"balao": func() -> void: gs._balao = {"id": "x", "ate": 1.0e9},
		"gesto_luva": func() -> void: gs._gesto = {"momento": "glove", "ate": 1.0e9},
		"sucessao": func() -> void: gs.sucessao = "choose",
	}
	var quebrados := []
	for nome in casos:
		var antes: float = float(gs.dojo_estado.s)
		casos[nome].call()
		_andar(gs, 7.0, true)
		var depois: float = float(gs.dojo_estado.s)
		if absf(depois - antes) > 1.0e-9:
			quebrados.append("%s(+%.1f)" % [nome, depois - antes])
		# desfaz
		gs.luta = {}
		gs.fim = {}
		gs.cena_sala = ""
		gs.treino_fora = ""
		gs.ronda_ativa = ""
		gs.modal_aberto = false
		gs._balao = {}
		gs._gesto = {}
		gs.sucessao = "none"
	checar(quebrados.is_empty(), "relogio da volta parado em: luta, fim, cena, minigame, ronda, janela, fala, gesto, sucessao %s" % str(quebrados))
	_andar(gs, 7.0)
	checar(absf(float(gs.dojo_estado.s) - 7.0) < 1.0e-6, "e anda quando tudo isso termina (s=%.2f)" % float(gs.dojo_estado.s))
	# escolha de arte pendente
	# um unico tick enorme (suspender o computador) enche a volta de uma vez
	var antes_s := float(gs.dojo_estado.s)
	gs.tick(3600.0)
	checar(float(gs.dojo_estado.s) - antes_s <= 1.0 + 1.0e-6, "[R1] um tick de 3600 s (computador suspenso) soma no maximo 1 s")
	# a producao tambem usa delta cru (padrao do jogo), so informativo
	_liberar(gs)


func _relogio_com_calendario_real() -> void:
	var gs := _no_dojo("qa10f1_cal", true)
	checar(gs.calendario_ligado(), "calendario real ligado neste teste")
	gs.dojo_estado = {"base": 50000, "s": 0.0}
	var dia0: int = gs.dia_campanha()
	_andar(gs, 10.0)
	checar(absf(float(gs.dojo_estado.s) - 10.0) < 1.0e-6, "calendario ligado + campanha completa: relogio anda (s=%.2f)" % float(gs.dojo_estado.s))
	checar_igual(gs.dia_campanha(), dia0, "o dia da campanha nao anda no dojo")
	checar(not gs.no_dia_da_luta(), "dojo nunca e dia de luta")
	_liberar(gs)


func _salvar_carregar_relogio() -> void:
	var gs := _no_dojo("qa10f1_sl")
	gs.fama = 30000
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 0.0}
	_andar(gs, 599.0)
	var s: Dictionary = gs.para_save()
	checar(not bool(gs.dica_aposentar().show), "599 s: ainda sem aviso")
	# salvar e carregar nao reinicia nem avanca
	gs.aplicar_save(JSON.parse_string(JSON.stringify(s)))
	checar(absf(float(gs.dojo_estado.s) - 599.0) < 1.0e-6, "salvar+carregar mantem s=599 (obtido %.4f)" % float(gs.dojo_estado.s))
	_andar(gs, 1.5)
	checar(bool(gs.dica_aposentar().show) and bool(gs.volta_vitoria().hint), "aos 600 s aparecem aviso e destaque do APOSENTAR")
	_andar(gs, 1800.0)
	checar(bool(gs.volta_vitoria().done) and int(gs.volta_vitoria().rate_per_min) == 0, "aos 40 min VOLTA COMPLETA")
	checar_igual(int(gs.volta_vitoria().pot_bonus), int(floor(float(gs.dojo_estado.base) * 0.75 + 1.0e-9)), "teto exato")
	# gravar em disco de verdade e reabrir
	checar(gs.salvar(), "salvar em disco de teste")
	var pasta: String = gs.store.pasta
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	checar(g2.local_id == "dojo" and float(g2.dojo_estado.s) == 2400.0 and g2.volta_vitoria().done, "reabrir do disco: no dojo, volta completa")
	checar_igual(int(g2.dojo_estado.base), int(gs.dojo_estado.base), "base igual depois de reabrir")
	# passar do teto no fim: legado do aposentar
	var antes: int = int(g2.previa_aposentar().total)
	var sem: int = g2._carreira.total_do_pote(g2.legado_em_jogo() - g2.volta_do_dojo())
	checar(antes > sem, "aposentar leva mais que sem a volta (%d vs %d)" % [antes, sem])
	_liberar(g2)
	_liberar(gs)


func _legado_so_com_fim() -> void:
	var gs := _no_dojo("qa10f1_legado")
	gs.fama = 30000
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 600.0}
	var legado0: int = int(gs.permanente.legacy_total)
	_andar(gs, 100.0)
	gs.salvar()
	checar_igual(int(gs.permanente.legacy_total), legado0, "voltar no dojo nao soma Legado sozinho (so no fim)")
	var esperado: int = int(gs.previa_aposentar().total)
	var fim: Dictionary = gs.aposentar()
	checar(not fim.is_empty() and int(fim.legacy_gained) == esperado, "fim com Legado = previa (%d)" % esperado)
	checar_igual(int(gs.permanente.legacy_total), legado0 + esperado, "Legado somado uma vez")
	checar(int(fim.summary.get("dojo_lap", 0)) > 0, "fim.summary.dojo_lap > 0")
	# segunda chamada nao soma de novo
	checar(gs.aposentar().is_empty(), "aposentar de novo com fim pendente recusa")
	checar_igual(int(gs.permanente.legacy_total), legado0 + esperado, "Legado nao dobrou")
	# o relogio nao anda com o fim pendente
	var s_antes: float = float(gs.dojo_estado.s)
	_andar(gs, 50.0)
	checar_igual(float(gs.dojo_estado.s), s_antes, "com a tela de fim o relogio nao anda")
	# recarregar com fim pendente: a linha da volta continua
	var estado: Dictionary = JSON.parse_string(JSON.stringify(gs.para_save()))
	gs.aplicar_save(estado)
	checar(not gs.fim.is_empty() and int(gs.fim.summary.get("dojo_lap", 0)) > 0, "recarregar com fim pendente mantem o dojo_lap")
	checar(str(gs.textos_fim().dojo_lap_line) != "", "tela de fim recarregada ainda mostra a linha da volta")
	checar_igual(int(gs.permanente.legacy_total), legado0 + esperado, "Legado igual depois de recarregar")
	gs.nova_carreira()
	checar_igual(int(gs.permanente.legacy_total), legado0 + esperado, "nova carreira nao soma Legado a mais")
	checar(gs.dojo_estado.is_empty() and gs.local_id != "dojo", "nova carreira tira do dojo e zera a volta")
	_liberar(gs)
	# Legado sem volta (aposentar com s=0) nao grava dojo_lap
	var g2 := _no_dojo("qa10f1_legado0")
	g2.fama = 30000
	g2.dojo_estado = {"base": g2.legado_em_jogo(), "s": 0.0}
	var f2: Dictionary = g2.aposentar()
	checar(not f2.is_empty() and not f2.summary.has("dojo_lap") and str(g2.textos_fim().dojo_lap_line) == "", "aposentar na chegada: sem linha da volta")
	_liberar(g2)


func _save_lixo() -> void:
	var gs := _no_dojo("qa10f1_lixo")
	gs.fama = 30000
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 100.0}
	var base_ok: Dictionary = JSON.parse_string(JSON.stringify(gs.para_save()))
	var variantes := {
		"s string": {"base": 1000, "s": "abc"},
		"s null": {"base": 1000, "s": null},
		"s bool": {"base": 1000, "s": true},
		"s 1e308": {"base": 1000, "s": 1.0e308},
		"s -1e308": {"base": 1000, "s": -1.0e308},
		"base 1e30": {"base": 1.0e30, "s": 5.0},
		"base string": {"base": "999", "s": 5.0},
		"base null": {"base": null, "s": 5.0},
		"base array": {"base": [1, 2], "s": 5.0},
		"vazio": {},
		"array": [1, 2, 3],
		"numero": 42,
		"base float": {"base": 123.7, "s": 5.5},
	}
	for nome in variantes:
		var e: Dictionary = base_ok.duplicate(true)
		e.career["dojo"] = variantes[nome]
		gs.aplicar_save(e)
		var b := int(gs.dojo_estado.get("base", -1))
		var s := float(gs.dojo_estado.get("s", -1.0))
		var ok: bool = gs.local_id == "dojo" and b >= 0 and b <= gs.legado_em_jogo() and s >= 0.0 and s <= 2400.0 and is_finite(s)
		checar(ok, "career.dojo '%s' preso: base=%d s=%s" % [nome, b, str(s)])
	# gerador absurdo
	var e2: Dictionary = base_ok.duplicate(true)
	e2.career.generators["dojo_compass"] = -7
	gs.aplicar_save(e2)
	checar(gs.quantidade_gerador("dojo_compass") >= 0, "COMPASSO negativo preso (>=0)")
	e2.career.generators["dojo_compass"] = 1.0e30
	gs.aplicar_save(e2)
	checar(gs.quantidade_gerador("dojo_compass") >= 0 and is_finite(float(gs.producao_gerador("dojo_compass"))), "COMPASSO 1e30 nao quebra producao")
	e2.career.generators["dojo_compass"] = "muitos"
	gs.aplicar_save(e2)
	checar(gs.quantidade_gerador("dojo_compass") == 0, "COMPASSO 'muitos' vira 0")
	# location desconhecido
	var e3: Dictionary = base_ok.duplicate(true)
	e3.career.location = "lua"
	gs.aplicar_save(e3)
	checar(gs.academia.local(gs.local_id).size() > 0, "local desconhecido volta a um local valido (%s)" % gs.local_id)
	# permanent absurdo
	var e4: Dictionary = base_ok.duplicate(true)
	e4.permanent["dojo_campaign"] = -9
	gs.aplicar_save(e4)
	checar(int(gs.permanente.get("dojo_campaign", 1)) >= 1, "dojo_campaign negativo preso em >= 1")
	e4.permanent["dojo_reached"] = "sim"
	gs.aplicar_save(e4)
	checar(not gs.permanente.has("dojo_reached") or gs.permanente.dojo_reached == true, "dojo_reached string nao vira verdadeiro estranho")
	# save antigo (sem nada do dojo) com location temple
	var e5: Dictionary = base_ok.duplicate(true)
	e5.career.erase("dojo")
	e5.career.location = "temple"
	e5.career.generators.erase("dojo_compass")
	e5.permanent.erase("dojo_reached")
	e5.permanent.erase("dojo_campaign")
	gs.aplicar_save(e5)
	checar(gs.local_id == "temple" and gs.dojo_estado.is_empty() and gs.erros.is_empty() if "erros" in gs else gs.local_id == "temple", "save sem nada do dojo carrega no templo")
	_liberar(gs)


func _rasgo_rodado() -> void:
	var gs := _no_dojo("qa10f1_rasgo")
	var eventos := []
	gs.dojo_rasgo.connect(func(info: Dictionary) -> void: eventos.append(info))
	# critico forcado: chance 1 via bonus_arte_critico nao e facil; usa muitos cliques e confere a contagem
	var criticos := [0]
	var rodados := [0]
	gs.clicou.connect(func(_g: float, c: bool, _a: String, _b: String, t: String) -> void:
		if c:
			criticos[0] += 1
		if t.contains("RODADO"):
			rodados[0] += 1)
	var normais_com_rasgo := 0
	for i in 2000:
		var antes := eventos.size()
		var crit_antes: int = criticos[0]
		gs.clicar()
		if eventos.size() > antes and criticos[0] == crit_antes:
			normais_com_rasgo += 1
	checar(criticos[0] > 20 and eventos.size() == criticos[0], "2000 cliques: rasgo = criticos (%d = %d)" % [eventos.size(), criticos[0]])
	checar_igual(normais_com_rasgo, 0, "nenhum clique normal rasga")
	print("  rodados no clique manual: %d (todos tambem rasgam, pois _socar marca critico=true)" % rodados[0])
	# 6 pontos distintos
	var ids := {}
	for e in eventos:
		ids[str(e.spot)] = true
	checar_igual(ids.size(), 6, "os 6 pontos fixos sao usados")
	# rasgo fora do dojo nunca
	gs.local_id = "temple"
	var n := eventos.size()
	for i in 500:
		gs.clicar()
	checar_igual(eventos.size(), n, "no templo nao rasga")
	_liberar(gs)


func _sinal_nao_grava() -> void:
	var gs := _no_dojo("qa10f1_sinal")
	var a: String = JSON.stringify(gs.para_save())
	for i in 50:
		gs.sinal_do_dojo()
		gs.rasgo_do_dojo()
	var b: String = JSON.stringify(gs.para_save())
	checar(a == b, "consultar sinal e rasgo 50x nao muda o save")
	var h: String = str(gs.sinal_do_dojo().hover)
	print("  hover do sinal: '%s' (%d letras)" % [h, h.length()])
	for proibida in ["alma", "brasa", "sombra", "eco", "feixe", "bala", "tiro", "primeiro", "mestre", "verde"]:
		checar(not h.to_lower().contains(proibida), "hover sem '%s'" % proibida)
	_liberar(gs)


func _textos() -> void:
	var gs := _novo("qa10f1_txt")
	var ui: Dictionary = JSON.parse_string(ler("res://data/ui_texts.json"))
	var chaves := ["dojo_name", "dojo_short_name", "dojo_ambience", "dojo_move_description", "move_title_dojo", "move_effect_dojo", "move_no_fights_dojo",
		"move_arrived_dojo", "hud_next_move_dojo", "dojo_compass_name", "dojo_compass_short_name", "dojo_compass_description", "compass_up_effect",
		"compass_up_1_name", "compass_up_1_description", "compass_up_2_name", "compass_up_2_description", "compass_up_3_name", "compass_up_3_description",
		"compass_up_4_name", "compass_up_4_description", "dojo_sign_hover", "dojo_lap_title", "dojo_lap_line", "dojo_lap_hint", "dojo_lap_done",
		"dojo_lap_help", "dojo_lap_end_line", "shop_new_tag"]
	var faltam := []
	var proibidas := ["alma", "brasa", "sombra", "eco ", "feixe", "bala", "tiro", "primeiro", "mestre", "verde"]
	for k in chaves:
		var t = ui.get(k, null)
		if t == null:
			faltam.append(k)
			continue
		for p in proibidas:
			if str(t).to_lower().contains(p):
				print("  PALAVRA PROIBIDA '%s' em %s: %s" % [p, k, str(t)])
				_falhas += 1
				_total += 1
	print("  chaves de texto ausentes no ui_texts: %s" % str(faltam))
	checar(faltam == ["shop_new_tag"] or faltam.is_empty(), "so shop_new_tag falta (tem fallback NOVO no codigo)")
	# falas do Osmar: 26 colunas e 15 s
	var d: Dictionary = JSON.parse_string(ler("res://data/dialogos.json"))
	var ls: Array = d.get("lines", d.get("linhas", []))
	var vistas := 0
	for l in ls:
		var id := str(l.get("id", ""))
		if id.begins_with("cl_primeiro_dojo") or id.begins_with("dojo_volta"):
			vistas += 1
			var txt := str(l.get("text", l.get("texto", "")))
			var maior := 0
			for linha in txt.split("\n"):
				maior = maxi(maior, linha.length())
			checar(maior <= 26, "fala %s: maior linha %d colunas (<=26) '%s'" % [id, maior, txt.replace("\n", " / ")])
			for p in proibidas:
				checar(not txt.to_lower().contains(p) or id.begins_with("cl_primeiro"), "fala %s sem '%s'" % [id, p])
	checar_igual(vistas, 6, "6 falas do dojo (3 + 3)")
	# coach_presence.dojo
	var esc: Dictionary = JSON.parse_string(ler("res://data/escola.json"))
	var cp: Dictionary = esc.get("coach_presence", {})
	checar(cp.has("dojo"), "escola.json coach_presence.dojo existe (%s)" % str(cp.get("dojo", "")))
	var dis: String = ler("res://data/disciples.json")
	checar(dis.contains("\"dojo\""), "disciples.json cita o dojo")
	_liberar(gs)


func _menu_e_permanente() -> void:
	var gs := _novo("qa10f1_menu")
	checar_igual(gs.vista_menu_dojo(), "", "menu sem a vista antes da 1a chegada")
	_no_dono(gs)
	checar_igual(gs.vista_menu_dojo(), "", "mesmo com o dono vencido, sem a vista antes de chegar")
	gs.mudar()
	checar_igual(gs.vista_menu_dojo(), "menu_dojo_view", "vista do dojo depois da 1a chegada")
	var dojo_campaign: int = int(gs.permanente.dojo_campaign)
	gs.aposentar()
	gs.nova_carreira()
	checar_igual(gs.vista_menu_dojo(), "menu_dojo_view", "a vista fica na campanha seguinte")
	checar_igual(int(gs.permanente.dojo_campaign), dojo_campaign, "dojo_campaign so grava na 1a vez")
	_liberar(gs)


func _save_real_copiado() -> void:
	# copia do save real do dono (somente leitura) para uma pasta de teste, abre e confere que nada do dojo aparece
	var origem: String = SaveStore.PASTA_REAL.path_join("save.json")
	if not FileAccess.file_exists(origem):
		print("  (sem save real para copiar)")
		return
	var pasta := pasta_limpa("qa10f1_real")
	escrever(pasta.path_join("save.json"), ler(origem))
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	checar(not gs.permanente.has("dojo_reached") and gs.dojo_estado.is_empty() and gs.local_id != "dojo", "copia do save real: nada do dojo, local '%s'" % gs.local_id)
	checar(gs.avisos.filter(func(a: String) -> bool: return a.to_lower().contains("dojo")).is_empty(), "copia do save real: sem avisos do dojo")
	checar_igual(gs.estado_mudanca() == "ready" and gs.local_id == "temple" and gs.dono_vencido_na_campanha(), false, "copia do save real: MUDAR do dojo nao pronto")
	print("  save real: local=%s indice=%d avisos=%s" % [gs.local_id, gs.indice_escada, str(gs.avisos)])
	_liberar(gs)


func _save_ponto_certo_e_errado() -> void:
	# save no templo com o dono vencido nesta campanha, gravado em disco e reaberto: MUDAR pronto, sem aviso do dojo
	var gs := _novo("qa10f1_ponto")
	_no_dono(gs, 3.0e6)
	checar(gs.salvar(), "salvar o templo no ponto certo")
	var pasta: String = gs.store.pasta
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	checar_igual(g2.estado_mudanca(), "ready", "reaberto no ponto certo: MUDAR pronto (sem cliques extras)")
	checar(g2.avisos.filter(func(a: String) -> bool: return a.to_lower().contains("dojo")).is_empty(), "sem aviso do dojo no ponto certo")
	checar(not g2.permanente.has("dojo_reached") and g2.dojo_estado.is_empty(), "nada do dojo gravado antes de mudar")
	checar(g2.mudar() and g2.no_dojo(), "mudar por 1 clique (API) leva ao dojo")
	_liberar(g2)
	# ponto errado: dono nao vencido nesta campanha (indice 21) no templo
	gs.indice_escada = 21
	checar(gs.salvar(), "salvar o templo no ponto errado")
	var g3: Node = GameStateScript.new()
	g3.inicializar(pasta, "res://data/config.json")
	g3.autosave_ativo = false
	checar_igual(g3.estado_mudanca(), "locked", "reaberto no ponto errado: nada aparece")
	checar_igual(g3.reserva_mudanca(), 0.0, "reaberto no ponto errado: reserva 0")
	_liberar(g3)
	_liberar(gs)


## Anda `seg` segundos em passos de 1 s (o dojo limita cada tick a 1 s).
func _andar(gs: Node, seg: float, manter := false) -> void:
	var resto := seg
	while resto > 0.0:
		if not manter:  # comentarios aleatorios do Osmar param o relogio por natureza; aqui medimos o relogio puro
			gs._balao = {}
		gs.tick(minf(1.0, resto))
		resto -= 1.0
