extends "res://tests/test_base.gd"
## QA 8b3: chance de vitoria e do desafio, no motor real do jogo, por escala de um jogador "igual ao adversario".
const GameStateScript := preload("res://scripts/game_state.gd")

func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("qa_chances"), "res://data/config.json")
	gs.autosave_ativo = false
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if bool(f.hidden):
			continue
		var b: Dictionary = gs._beco.lutador_ringue(str(f.id))
		var adv: Array = [b.strength, b.agility, b.endurance, b.passive]
		var cond: Callable = gs._beco._cond(b, "time")
		for esc in [0.6, 0.8, 1.0, 1.2, 1.5, 2.0]:
			var jog: Array = [b.strength * esc, b.agility * esc, b.endurance * esc]
			var linha := "%s x%.1f:" % [str(f.id).trim_prefix("opp_ringue_"), esc]
			for t in gs.lutas.taticas:
				var w := 0
				var c := 0
				for s in range(1, 401):
					var r: Dictionary = gs.motor.lutar(jog, adv, str(t.id), s)
					if bool(r.win):
						w += 1
					if cond.call(r):
						c += 1
				linha += "  %s win %.0f%% des %.0f%%" % [str(t.id), w / 4.0, c / 4.0]
			print(linha)
	gs.aguardar_motivo()
	gs.free()
