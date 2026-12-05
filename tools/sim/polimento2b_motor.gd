extends "res://tests/test_base.gd"
## Designer P2b (docs/fases/polimento2b-design.md): o campeão do Ringue (O Açougueiro) contra QUEM ACABOU DE CHEGAR, no MOTOR REAL,
## com o vetor de atributos de cada arte (o do robô na noite em que vence o Vampiro, fase8b4_sim), e não o vetor comum da 8b4.
## Mede vitória na prévia (melhor tática) e desafio por tentativa (só táticas com vitória >= 50%). 400 sementes. Só mede.
## godot --headless --path . --script res://tools/sim/polimento2b_motor.gd [-- clinch=0.5,0.55,0.6]
##   clinch=...: troca a trava thai_clinch (clinch_base e clinch_cap) do adv_acougueiro só nesta medida (sem argumento: a do data).
const GameStateScript := preload("res://scripts/game_state.gd")

## Mediana do vetor (F, A, R) de quem venceu o Vampiro, por arte e passiva (fase8b4_sim, 6 jogadores x 4/s e 3/s, 20 campanhas).
## Medido no P2b; ver o design. "" = sem arte (usa o vetor comum da 8b4).
const VETOR := {
	"|0": [2.39e9, 2.10e9, 2.49e9],
	"boxing|1": [2.199e9, 2.475e9, 2.384e9],
	"boxing|2": [2.578e9, 2.912e9, 2.484e9],
	"bjj|1": [1.503e9, 1.293e9, 3.856e9],
	"bjj|2": [1.673e9, 1.478e9, 4.229e9],
	"muay_thai|1": [2.533e9, 1.903e9, 2.295e9],
	"muay_thai|2": [2.666e9, 1.932e9, 2.328e9],
}


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("p2b_motor"), "res://data/config.json")
	gs.autosave_ativo = false
	var gym := GymData.carregar()
	var cp: Dictionary = {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			cp = f
	var travas: Array = []
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("clinch="):
			for x in str(a).substr(7).split(","):
				travas.append(float(x))
	if travas.is_empty():
		travas.append(-1.0)
	# vet=arte:passiva:F,A,R;F,A,R;... : só a prévia (x1,0) de cada discípulo real dessa arte e a mediana delas.
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("vet="):
			var p: PackedStringArray = str(a).substr(4).split(":")
			var m := Luta.new(gs.lutas)
			m.passiva = gym.arte(p[0]).get("passive" if p[1] == "1" else "passive_2").duplicate(true)
			for tv in travas:
				var pas: Dictionary = cp.passive.duplicate(true)
				if tv >= 0.0:
					pas.locks.thai_clinch = {"clinch_base": tv, "clinch_cap": tv}
				var adv: Array = [cp.strength, cp.agility, cp.endurance, pas]
				var ws: Array = []
				for trio in p[2].split(";", false):
					var x: PackedStringArray = trio.split(",")
					var melhor := 0.0
					for t in gs.lutas.taticas:
						var w := 0
						for s in range(1, 401):
							if bool(m.lutar([float(x[0]), float(x[1]), float(x[2])], adv, str(t.id), s).win):
								w += 1
						melhor = maxf(melhor, w / 400.0)
					ws.append(roundi(100.0 * melhor))
				var ord := ws.duplicate()
				ord.sort()
				print("vet %s%s clinch %.2f: %s  mediana %.1f%%" % [p[0], p[1], float(pas.locks.thai_clinch.clinch_base), str(ws),
					(ord[(ord.size() - 1) / 2] + ord[ord.size() / 2]) / 2.0])
			gs.aguardar_motivo()
			gs.free()
			return
	var regras := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	for tv in travas:
		var pas: Dictionary = cp.passive.duplicate(true)
		if tv >= 0.0:
			pas.locks.thai_clinch = {"clinch_base": tv, "clinch_cap": tv}
		var adv: Array = [cp.strength, cp.agility, cp.endurance, pas]
		for esc in [1.0, 1.25, 1.5]:
			var linha := "clinch %.2f x%.2f:" % [float(pas.locks.thai_clinch.clinch_base), esc]
			for rg in regras:
				var v: Array = VETOR["%s|%d" % [rg[0], rg[1]]]
				var jog: Array = [v[0] * esc, v[1] * esc, v[2] * esc]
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
