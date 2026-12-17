extends "res://tests/test_fase11a.gd"
## Fase 11a: a derrota POR PONTOS existe de verdade (só acontece no JJ Finalização, tática Defensiva; o Designer confirmou). O estado
## `f11a_derrota_pontos` do ui_audit monta exatamente esta luta. Reusa os helpers do test_fase11a (user://test/, nunca o save real).


func rodar_testes() -> void:
	casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	var gs := _no_dojo("f11a_pontos", 3, "bjj")
	var base: Array = casos.fight_points["bjj@1"]
	var achou := {}
	for f in [0.85, 0.8, 0.9, 0.75, 0.95, 1.0]:
		for sem in [1, 2, 3, 4, 5, 6]:
			gs.atributos = {"strength": float(base[0]) * f, "agility": float(base[1]) * f, "endurance": float(base[2]) * f}
			gs._recalcular_bonus()
			gs.rng.seed = sem
			var info: Dictionary = gs.final_lutar("defensive")
			if not info.is_empty() and not bool(info.final.win) and str(info.final.short.kind) == "points" and achou.is_empty():
				achou = {"f": f, "sem": sem, "n": int(info.final.short.n)}
			gs.final_voltar()
	print("derrota por pontos (JJ, Defensiva): ", achou)
	checar(not achou.is_empty(), "existe uma derrota por pontos com JJ Defensiva (vetor bjj@1 x 0,75..1,0)")
	_liberar(gs)
