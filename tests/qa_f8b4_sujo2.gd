extends "res://tests/test_fase8b4.gd"
## QA 8b4: james_ringue_said com tipo errado (int/string/float) numa linhagem que ja venceu o campeao: o resto do black_cat sobrevive?


func rodar_testes() -> void:
	for lixo in [7, "sim", 1.0, 0, [], {}]:
		var g := _novo_campeao("qa84_j")
		_campeao_dado(g).challenge["min_life"] = 5.0
		_noite(g, CAMPEAO, "scare", GRANDE)
		var s: Dictionary = JSON.parse_string(JSON.stringify(g.para_save()))
		_liberar(g)
		s.permanent.black_cat["james_ringue_said"] = lixo
		s.permanent.black_cat["hood_viseira"] = false
		var g2: Node = GameStateScript.new()
		g2.inicializar(pasta_limpa("qa84_j2"), "res://data/config.json")
		g2.autosave_ativo = false
		g2.aplicar_save(s)
		var bc: Dictionary = g2.permanente.get("black_cat", {})
		print("   james=%s -> black_cat existe=%s degrau=%d ringue=%s hood_viseira=%s" % [str(lixo), not bc.is_empty(), g2.ringue_degrau(), str(bc.get("ringue", {}).keys()), str(bc.get("hood_viseira", "ausente"))])
		checar(g2.ringue_degrau() == 4, "james=%s: progresso do Ringue sobrevive" % str(lixo))
		_liberar(g2)
	# extremo 1e30
	var gs := _novo_campeao("qa84_e")
	_capuz(gs)
	gs.ronda_ir("ringue", CAMPEAO)
	_aproximar(gs, "scare")
	gs.atributos = {"strength": 1e30, "agility": 1e30, "endurance": 1e30}
	var l: Dictionary = gs.briga_lutar(_tatica(gs))
	print("   1e30: keys=%s" % str(l.keys()))
	print("   1e30: %s" % str(l).left(400))
	_liberar(gs)
