extends "res://tests/test_base.gd"
## Designer 8b4: chance de vencer o campeão do Ringue (e do desafio) NO MOTOR REAL, sem arte e nas 6 combinações.
## Jogador = vetor "quem acabou de chegar" (soma ~7,1B da 8b3) x escala. 400 sementes por tática. Só mede (não grava nada).
## godot --headless --path . --script res://tools/sim/fase8b4_motor.gd
const GameStateScript := preload("res://scripts/game_state.gd")

const LOCKS := {"fast_hands": {"ko_per_streak": 0.5, "ko_cap": 0.5}, "counter_punch": {"ko_per_charge": 0.5, "ko_cap": 0.5},
	"submission": {"sub_base": 0.5, "sub_cap": 0.5}, "top_control": {"td_base": 0.5, "td_cap": 0.5},
	"shin": {"spin_ko": 0.5}, "thai_clinch": {"clinch_base": 0.5, "clinch_cap": 0.5}}
const JOG := [2.39e9, 2.10e9, 2.49e9]


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("d8b4_motor"), "res://data/config.json")
	gs.autosave_ativo = false
	var gym := GymData.carregar()
	var pas := {"id": "adv_acougueiro", "guard": {"rounds": 1, "taken_mult": 0.6}, "locks": LOCKS}
	var cp_data: Dictionary = {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao" and not bool(f.get("hidden", false)):
			cp_data = f
	var advs := {"7.7B": [2.77e9, 1.54e9, 3.39e9, pas], "7.4B": [2.66e9, 1.48e9, 3.26e9, pas]}
	if not cp_data.is_empty():
		advs = {"data": [cp_data.strength, cp_data.agility, cp_data.endurance, cp_data.passive]}
	var regras := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	for nome in advs:
		var adv: Array = advs[nome]
		for esc in [1.0, 1.25, 1.5, 2.0]:
			var linha := "campeao %s x%.2f:" % [nome, esc]
			var jog: Array = [JOG[0] * esc, JOG[1] * esc, JOG[2] * esc]
			for rg in regras:
				var m := Luta.new(gs.lutas)
				if str(rg[0]) != "":
					m.passiva = gym.arte(str(rg[0])).get("passive" if int(rg[1]) == 1 else "passive_2").duplicate(true)
				var melhor := 0.0
				var des := 0.0
				for t in gs.lutas.taticas:
					var w := 0
					var c := 0
					for s in range(1, 401):
						var r: Dictionary = m.lutar(jog, adv, str(t.id), s)
						if bool(r.win):
							w += 1
							if float(r.pct_player) >= 0.8 - 1.0e-9:
								c += 1
					melhor = maxf(melhor, w / 400.0)
					if w / 400.0 >= 0.5:
						des = maxf(des, c / 400.0)
				linha += "  %s%d win %.0f%% des %.0f%%" % [str(rg[0]).left(3) if str(rg[0]) != "" else "sem", int(rg[1]), 100.0 * melhor, 100.0 * des]
			print(linha)
	gs.aguardar_motivo()
	gs.free()
