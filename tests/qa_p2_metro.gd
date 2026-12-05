extends "res://tests/test_polimento1d.gd"
## QA P2a (B3): tenta quebrar o recorte do Metrônomo com saves sujos e confere que nenhum nível legítimo se perde.
## godot --headless --path . --script res://tests/qa_p2_metro.gd


func rodar_testes() -> void:
	_legitimos()
	_sujos()


func _escrever_save(pasta: String, career: Dictionary, perm: Dictionary) -> void:
	var d := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000,
		"state": {"career": career, "permanent": perm, "ending": null}}
	escrever(pasta + "save.json", JSON.stringify(d))


# Para cada local e conjunto de nós: nível máximo à venda; salvar com ele, com todos abaixo dele e com +1 (deve cortar para o máximo).
func _legitimos() -> void:
	var nos_casos := [[], ["ctr_metro_6"], ["ctr_metro_6", "ctr_metro_7"], ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]]
	var n := 0
	for loc in ["garage", "gym", "center", "elite"]:
		for nos in nos_casos:
			var base := pasta_limpa("qa_p2m_base")
			var g := _abrir(base)
			g.permanente["regional_belts"] = 1
			g.permanente["national_belts"] = 1
			g.permanente["center_reached"] = true
			g.permanente["skill_nodes"] = nos.duplicate()
			g.indice_escada = g.lutas.adversarios.size()
			g.cinturao = true
			g.local_id = loc
			_nos(g, nos)
			var maximo := 0
			for d in g.lutas.metronomo.levels:
				if g._reforcos.metronomo_a_venda(d):
					maximo = maxi(maximo, int(d.level))
			var local_real: String = g.local_id
			for niv in range(0, maximo + 1):
				g.nivel_metronomo = niv
				g.salvar()
				var g2 := _abrir(base)
				if g2.nivel_metronomo != niv:
					checar(false, "LEGITIMO PERDIDO: local %s (real %s) nos %s nivel %d virou %d" % [loc, local_real, str(nos), niv, g2.nivel_metronomo])
				n += 1
				g2.free()
			# +1 deve cortar para o maximo (se existir nivel acima)
			if maximo < g.lutas.metronomo.levels.size():
				g.nivel_metronomo = maximo + 1
				g.salvar()
				var g3 := _abrir(base)
				checar_igual(g3.nivel_metronomo, maximo, "corte: local %s nos %s: %d -> maximo %d (veio %d)" % [loc, str(nos), maximo + 1, maximo, g3.nivel_metronomo])
				g3.free()
			print("   local %s (real %s) nos %d: maximo a venda %d" % [loc, local_real, nos.size(), maximo])
			g.free()
	checar(true, "legitimos: %d niveis testados" % n)


func _sujos() -> void:
	var niveis: Array = [-5, -1, 0, 0.5, 3.7, 8, 9, 99, 1e30, -1e30, "7", "abc", null, true, [], [8], {}, {"a": 8}, 1e300]
	var locais: Array = ["garage", "gym", "center", "elite", "lixo", 7, null, ""]
	var nos_v: Array = ["ausente", [], null, "x", ["ctr_metro_8"], [1, 2, null], ["ctr_metro_6", "ctr_metro_6"]]
	var total := 0
	var pasta := pasta_limpa("qa_p2m_sujo")
	for nv in niveis:
		for loc in locais:
			for nos in nos_v:
				var career := {"money": 10.0, "metronome_level": nv, "location": loc}
				if not (nos is String and nos == "ausente"):
					career["active_nodes"] = nos
				_escrever_save(pasta, career, {"legacy_total": 0, "career_number": 2, "skill_nodes": ["ctr_metro_8"], "arts_unlocked": []})
				var g := _abrir(pasta)
				var m: int = g.nivel_metronomo
				total += 1
				if typeof(g.nivel_metronomo) != TYPE_INT or m < 0 or m > g.lutas.metronomo.levels.size():
					checar(false, "SUJO fora da faixa: metro=%s local=%s nos=%s -> %s" % [str(nv), str(loc), str(nos), str(m)])
				else:
					var ok: bool = m == 0 or g._reforcos.metronomo_a_venda(g.lutas.metronomo.levels[m - 1])
					if not ok:
						checar(false, "SUJO acima do permitido: metro=%s local=%s nos=%s -> %d" % [str(nv), str(loc), str(nos), m])
				# tick curto e salvar de novo nao quebram
				g.salvar()
				g.free()
	checar(true, "sujos: %d combinacoes sem quebrar" % total)
	# campo metronome_level ausente + career vazio / state sem career
	for st in [{}, {"career": null}, {"career": 5}, {"career": []}]:
		var d := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": st}
		escrever(pasta + "save.json", JSON.stringify(d))
		var g4 := _abrir(pasta)
		checar(g4.nivel_metronomo >= 0, "state estranho %s abre" % str(st))
		g4.free()
