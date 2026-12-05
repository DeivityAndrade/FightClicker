extends "res://tests/test_fase8b4.gd"
## QA 8b4: fluxo do campeão com save de teste, valores extremos, save sujo, recarregar no meio, perder em série.
## Só reporta (não corrige nada). godot --headless --path . --script res://tests/qa_f8b4_fluxo.gd


func rodar_testes() -> void:
	_fluxo()
	_perder_em_serie()
	_recarregar_no_meio()
	_save_sujo()
	_extremos()
	_textos_no_jogo()


func _fluxo() -> void:
	var gs := _novo_campeao("qa84_fluxo", false)
	var q: Array = gs.quadro_noite().filter(func(x): return str(x.get("fighter", "")) == CAMPEAO)
	print("-- cartao: name=%s steps=%s portrait=%s key=%s" % [q[0].name, q[0].steps_text, q[0].portrait, str(q[0].key)])
	checar(q.size() == 1 and q[0].name == "O HOMEM DA VISEIRA" and q[0].portrait == "portrait_opp_ringue_campeao_silhouette", "fluxo: silhueta e nome anonimo")
	checar(not gs.esconderijo().ringue.closed, "fluxo: chave aberta antes de vencer")
	# previa para quem e fraco: VOLTE MAIS FORTE (desafio 0%)
	_capuz(gs)
	var ir: Dictionary = gs.ronda_ir("ringue", CAMPEAO)
	_aproximar(gs, "scare")
	var p: Dictionary = gs.briga_previa()
	print("-- previa: by_tactic=%s line=%s" % [str(p.challenge.by_tactic), str(p.challenge.line_by_tactic)])
	print("   previa win_pct keys: %s" % str(p.keys()))
	gs.ronda_voltar()
	# vitoria normal (desafio sempre falha com min_life 5)
	_campeao_dado(gs).challenge["min_life"] = 5.0
	var l: Dictionary = _noite(gs, CAMPEAO, "scare", GRANDE)
	var pr: Dictionary = l.night_prize
	print("-- vitoria: trophy_new=%s title_new=%s menu_mark=%s hood_new=%s challenge_done=%s" % [pr.trophy_new, pr.press_title_new, pr.menu_mark_text, pr.hood_new, pr.challenge_done])
	checar(pr.win and pr.trophy_new == "normal" and pr.press_title_new and pr.menu_mark_new, "fluxo: vitoria normal premia")
	checar(gs.esconderijo().ringue.closed and gs.ringue_degrau() == 4, "fluxo: chave fechada")
	var key: Array = gs.chave() if gs.has_method("chave") else []
	print("   chave: %s" % str(key))
	checar(str(gs.parede_menu().get("ringue", "")) != "" or gs.parede_menu().has("ringue"), "fluxo: marco no menu")
	# vencer de novo o desafio (pode lutar de novo?)
	_campeao_dado(gs).challenge["min_life"] = 0.8
	var l2: Dictionary = _noite(gs, CAMPEAO, "seen", GRANDE)
	var p2: Dictionary = l2.get("night_prize", {})
	print("-- desafio: trophy_new=%s hood_new=%s" % [p2.get("trophy_new"), p2.get("hood_new")])
	checar(p2.get("trophy_new", "") == "rare" and p2.get("hood_new", false), "fluxo: desafio = raro + capuz")
	checar(gs.esconderijo().trophies[1].state == "rare", "fluxo: troféu raro troca o normal")
	# um terceiro: nao pode
	checar(_noite(gs, CAMPEAO, "scare", GRANDE).is_empty(), "fluxo: nada mais a fazer")
	# viseira liga/desliga em rajada
	for i in 50:
		gs.definir_capuz_viseira(i % 2 == 0)
	checar(not gs.capuz_viseira_ligado(), "viseira: 50 liga/desliga termina desligado (i=49)")
	checar(gs.capuz_info().variant == "", "viseira: capuz_info acompanha")
	gs.definir_capuz_viseira(true)
	_liberar(gs)


func _perder_em_serie() -> void:
	var gs := _novo_campeao("qa84_perde")
	var antes: Dictionary = _sem_tempo(gs.para_save())
	for i in 15:
		var l: Dictionary = _noite(gs, CAMPEAO, "scare", PEQUENO)
		if l.is_empty():
			checar(false, "perder %d: noite nao abriu" % i)
			break
	var depois: Dictionary = _sem_tempo(gs.para_save())
	checar(int(_ficha(gs, CAMPEAO).lost) == 15 and int(_ficha(gs, CAMPEAO).won) == 0, "perder 15x: lost 15 won 0 (%s)" % str(_ficha(gs, CAMPEAO)))
	checar(gs.ringue_degrau() == 3, "perder 15x: degrau 3")
	checar(antes.permanent == depois.permanent, "perder 15x: permanente igual")
	checar(not gs.aquecido(), "perder: sem AQUECIDO")
	_liberar(gs)


func _recarregar_no_meio() -> void:
	var gs := _novo_campeao("qa84_reload")
	_campeao_dado(gs).challenge["min_life"] = 5.0
	_noite(gs, CAMPEAO, "scare", GRANDE)
	gs.definir_capuz_viseira(false)
	_campeao_dado(gs).challenge["min_life"] = 0.8
	_noite(gs, CAMPEAO, "scare", GRANDE)
	gs.definir_capuz_viseira(false)
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.para_save()))  # passa por JSON de verdade, como o arquivo
	var tr0: Array = gs.esconderijo().trophies.duplicate(true)
	_liberar(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("qa84_reload2"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(d)
	checar(g2.ringue_degrau() == 4 and g2.esconderijo().ringue.closed, "reload: chave fechada")
	checar(g2.esconderijo().trophies[1].state == "rare" and str(g2.esconderijo().trophies[1].sprite) == "trophy_ringue_corrente", "reload: raro mantido")
	checar(not g2.capuz_viseira_ligado() and g2.capuz_viseira_opcao().variant == "", "reload: viseira DESLIGADA persiste (padrao seria ligado)")
	checar(g2.avisos.filter(func(a): return not str(a).contains("discípulo")).is_empty(), "reload: sem avisos de save (%s)" % str(g2.avisos))
	checar(str(tr0) == str(g2.esconderijo().trophies), "reload: prateleira identica")
	checar(g2.lenda_fala_pendente() == 7 or g2.lenda_fala_pendente() == 8 or g2.lenda_fala_pendente() == 0, "reload: fala pendente coerente (%d)" % g2.lenda_fala_pendente())
	print("   reload: fala pendente=%d" % g2.lenda_fala_pendente())
	_liberar(g2)


func _aplicar(rotulo: String, mod: Callable) -> Node:
	var g: Node = _novo("qa84_sujo")
	var s: Dictionary = JSON.parse_string(JSON.stringify(g.para_save()))
	mod.call(s)
	_liberar(g)
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("qa84_sujo2"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(s)
	# toca tudo que a tela toca
	g2.quadro_noite()
	g2.esconderijo()
	g2.parede_menu()
	g2.capuz_viseira_opcao()
	g2.capuz_info()
	g2.dossie_ringue()
	g2.lenda_fala_pendente()
	g2.james_ringue_pendente()
	g2.james_ringue_recorte()
	g2.tick(5.0)
	print("   sujo[%s]: degrau=%d avisos=%d viseira=%s" % [rotulo, g2.ringue_degrau(), g2.avisos.size(), g2.capuz_viseira_ligado()])
	return g2


func _save_sujo() -> void:
	var casos := {
		"campeao string": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: "oi"},
		"campeao null": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: null},
		"ringue lista": func(s): s.permanent.black_cat["ringue"] = [1, 2],
		"won negativo": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: {"won": -5, "lost": -1, "first_win_campaign": -3, "challenge": "x"}},
		"won gigante": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: {"won": 1e30, "lost": 1e300, "first_win_campaign": 1e20, "challenge": true}},
		"won float nan": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: {"won": "nan", "lost": [], "first_win_campaign": {}, "challenge": 5}},
		"hood string": func(s): s.permanent.black_cat["hood_viseira"] = "sim",
		"hood sem premio": func(s): s.permanent.black_cat["hood_viseira"] = false,
		"legend lines lixo": func(s): s.permanent.black_cat["legend_lines_said"] = [7, 8, -1, 1e9, null, [1], {"a": 1}],
		"legend due absurdo": func(s): s.permanent.black_cat["legend_line_due"] = 99999,
		"legend due string": func(s): s.permanent.black_cat["legend_line_due"] = "8",
		"james int": func(s): s.permanent.black_cat["james_ringue_said"] = 7,
		"so campeao vencido": func(s): s.permanent.black_cat["ringue"] = {CAMPEAO: {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": true}},
		"black_cat null": func(s): s.permanent["black_cat"] = null,
		"black_cat lista": func(s): s.permanent["black_cat"] = [],
	}
	for k in casos:
		var g := _aplicar(k, casos[k])
		checar(is_instance_valid(g), "sujo '%s': nao quebrou" % k)
		_liberar(g)


func _extremos() -> void:
	# atributos extremos na luta com o campeao
	for atr in [{"strength": 1e30, "agility": 1e30, "endurance": 1e30}, {"strength": 0.0, "agility": 0.0, "endurance": 0.0},
			{"strength": -5.0, "agility": 1.0, "endurance": 1.0}]:
		var gs := _novo_campeao("qa84_ext")
		var l: Dictionary = _noite(gs, CAMPEAO, "scare", atr)
		checar(not l.is_empty() and l.has("win"), "extremo %s: luta resolve" % str(atr.strength))
		if not l.is_empty():
			print("   extremo %s: win=%s pct=%s" % [str(atr.strength), l.win, str(l.get("pct_player"))])
		_liberar(gs)
	# sem Lobo/Vampiro: campeao recusado em todos os jeitos
	var g := _novo("qa84_burla")
	_capuz(g)
	checar(g.ronda_ir("ringue", CAMPEAO).is_empty(), "burla: ir ao campeao sem degraus")
	g.ronda_voltar()
	checar(g.capuz_viseira_opcao().is_empty() and not g.definir_capuz_viseira(true), "burla: viseira sem premio")
	g.lenda_fala_dita(7)
	g.lenda_fala_dita(8)
	g.lenda_fala_dita(0)
	g.lenda_fala_dita(-1)
	_liberar(g)


func _textos_no_jogo() -> void:
	var gs := _novo("qa84_txt")
	var rx := RegEx.create_from_string("(?i)batman|morcego|gotham|sangue|sangr")
	var n := 0
	for arq in ["res://data/ui_texts.json", "res://data/ronda.json"]:
		var f := FileAccess.open(arq, FileAccess.READ)
		if f == null:
			continue
		var t := f.get_as_text()
		for m in rx.search_all(t):
			n += 1
			var ini: int = maxi(0, m.get_start() - 60)
			print("   TEXTO %s: ...%s..." % [arq, t.substr(ini, 140).replace("\n", " ")])
	print("   ocorrencias nos dois json: %d" % n)
	_liberar(gs)
