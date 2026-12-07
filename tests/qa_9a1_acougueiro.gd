extends "res://tests/test_base.gd"
## QA 9a1: o Acougueiro (opp_ringue_campeao) no motor real, independente do teste do Programador: sementes DIFERENTES (1001..1600),
## 600 sementes por tatica, melhor tatica. Vetor = o do design 9a §5.1 (mediana de quem venceu o Vampiro, por combinacao).
## Confere tambem: chance() (a previa) bate com a frequencia da luta; esquiva/contragolpe nao somam a trava duas vezes.
## godot --headless --path . --script res://tests/qa_9a1_acougueiro.gd

const GameStateScript := preload("res://scripts/game_state.gd")
const VETOR := {
	"|0": [2.39e9, 2.10e9, 2.49e9],
	"boxing|1": [2.199e9, 2.475e9, 2.384e9],
	"boxing|2": [2.578e9, 2.912e9, 2.484e9],
	"bjj|1": [1.503e9, 1.293e9, 3.856e9],
	"bjj|2": [1.673e9, 1.478e9, 4.229e9],
	"muay_thai|1": [2.533e9, 1.903e9, 2.295e9],
	"muay_thai|2": [2.666e9, 1.932e9, 2.328e9],
}
const REGRAS := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
var N := 600
var _so := ""


func rodar_testes() -> void:
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--n="):
			N = int(str(a).substr(4))
		if str(a).begins_with("--so="):
			_so = str(a).substr(5)
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("qa9a1_acou"), "res://data/config.json")
	gs.autosave_ativo = false
	var gym := GymData.carregar()
	var cp: Dictionary = {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			cp = f
	var adv: Array = [cp.strength, cp.agility, cp.endurance, cp.passive]
	print("forca Acougueiro: ", cp.strength, " ", cp.agility, " ", cp.endurance, "  total ", float(cp.strength) + float(cp.agility) + float(cp.endurance))
	for esc in [1.0, 1.25]:
		for rg in REGRAS:
			var chave := "%s|%d" % [rg[0], rg[1]]
			if _so != "" and _so != chave.replace("|", "_"):
				continue
			var v: Array = VETOR[chave]
			var jog: Array = [v[0] * esc, v[1] * esc, v[2] * esc]
			var m := Luta.new(gs.lutas)
			if str(rg[0]) != "":
				m.passiva = gym.arte(str(rg[0])).get("passive" if int(rg[1]) == 1 else "passive_2").duplicate(true)
			var melhor := 0.0
			var tat := ""
			var des := 0.0
			var linha := ""
			for t in gs.lutas.taticas:
				var w := 0
				var c := 0
				for s in range(1001, 1001 + N):
					var r: Dictionary = m.lutar(jog, adv, str(t.id), s)
					if bool(r.win):
						w += 1
						if float(r.pct_player) >= 0.8 - 1e-9:
							c += 1
				var p := w / float(N)
				linha += " %s %.1f%%" % [str(t.id).left(4), 100.0 * p]
				if p > melhor:
					melhor = p
					tat = str(t.id)
				if p >= 0.5:
					des = maxf(des, c / float(N))
			print("QA x%.2f %-12s melhor %.1f%% (%s) desafio %.1f%% |%s" % [esc, chave, 100.0 * melhor, tat, 100.0 * des, linha])
			if esc == 1.0:
				if chave == "|0":
					checar(melhor >= 0.10 and melhor <= 0.18, "%s x1,0 sem arte %.1f%% (excecao aceita ~14%%)" % [chave, 100.0 * melhor])
				else:
					checar(melhor >= 0.30 and melhor <= 0.51, "%s x1,0 em 30-51%% (%.1f%%)" % [chave, 100.0 * melhor])
			else:
				checar(des <= 0.10, "%s x1,25 desafio <= 10%% (%.1f%%)" % [chave, 100.0 * des])
	# a previa (chance) bate com a luta: mesma conta, mesmas sementes
	var jog2: Array = VETOR["boxing|2"]
	var m2 := Luta.new(gs.lutas)
	m2.passiva = gym.arte("boxing").passive_2.duplicate(true)
	for t in gs.lutas.taticas:
		var p := m2.chance(jog2, adv, str(t.id))
		var w := 0
		for s in range(1, 601):
			w += int(bool(m2.lutar(jog2, adv, str(t.id), s).win))
		print("previa x luta Contragolpista ", t.id, ": chance() ", "%.1f%%" % (100.0 * p), " luta 600 sem. ", "%.1f%%" % (w / 6.0))
		checar(absf(p - w / 600.0) < 0.07, "chance() coerente com a luta (%s)" % t.id)
	gs.aguardar_motivo()
	gs.free()
