extends "res://tests/test_ronda2a2_e2e.gd"
## QA 8b1: tempo (relogio do jogo = tempo de parede da animacao) de uma noite do chefe Apagao: contagem + aproximacao + luta + premio.
func rodar_testes() -> void:
	var tot: Array = []
	for k in 16:
		var gs := _novo("qa_noite_%d" % k)
		gs.rng.seed = 100 + k
		_capuz(gs)
		gs.ronda_ir("alley", CHEFE)
		var t := 0.0
		var fase := ""
		for _i in 4000:
			gs.tick(0.1)
			t += 0.1
			fase = str(gs.briga_estado().fase)
			if fase == "previa":
				break
		var ap := str(gs.briga_estado().approach)
		var f := 3.0e8 * (1.0 + 0.3 * (k % 5))  # atributos variados
		gs.atributos = {"strength": f, "agility": f, "endurance": f}
		var info: Dictionary = gs.briga_lutar(_tat(gs))
		var res: Dictionary = info.get("result", gs.luta.get("result", {})) if info.has("result") else {}
		var tend := float(info.get("result", {}).get("t_end", info.get("t_end", -1.0)))
		tot.append([t, tend, ap])
		print("  noite %d: contagem+aproximacao %.1f s (%s), luta %.1f s, premio ~4 s => %.1f s" % [k, t, ap, tend, t + tend + 4.0])
		_liberar(gs)
	checar(tot.size() == 16, "16 noites medidas")
