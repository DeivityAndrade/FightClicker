extends "res://tests/test_base.gd"
## Designer 9a (docs/fases/fase9a-design.md): o Açougueiro contra QUEM ACABOU DE CHEGAR, no MOTOR REAL, com o vetor próprio de cada
## combinação (o mesmo do polimento2b_motor.gd), e o plano B em alguns casos (prova de que o motor real dá o mesmo que o simulador).
## Só mede (não grava nada). 400 sementes, melhor tática; desafio só nas táticas com vitória >= 50%.
## godot --headless --path . --script res://tools/sim/fase9a_motor.gd [-- cp=campo:v,campo:v sub=campo:v,... planob]
##   cp= / sub=: troca as travas counter_punch / submission do adv_acougueiro só nesta medida (sem argumento: as do data).
##   planob: mede também os casos de plano B da tabela do design (§4.3) com o motor real.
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


func _travas(txt: String) -> Dictionary:
	var d := {}
	for par in txt.split(",", false):
		var kv := par.split(":")
		d[kv[0]] = float(kv[1])
	return d


func _melhor(m: Luta, jog: Array, adv: Array, n: int) -> Array:
	var melhor := 0.0
	var des := 0.0
	var tat := ""
	for t in gs_lutas.taticas:
		var w := 0
		var c := 0
		for s in range(1, n + 1):
			var r: Dictionary = m.lutar(jog, adv, str(t.id), s)
			if bool(r.win):
				w += 1
				if float(r.pct_player) >= 0.8 - 1.0e-9:
					c += 1
		if w / float(n) > melhor:
			melhor = w / float(n)
			tat = str(t.id)
		if w / float(n) >= 0.5:
			des = maxf(des, c / float(n))
	return [melhor, des, tat]


var gs_lutas: FightData


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("f9a_motor"), "res://data/config.json")
	gs.autosave_ativo = false
	gs_lutas = gs.lutas
	var gym := GymData.carregar()
	var cp: Dictionary = {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			cp = f
	var pas: Dictionary = cp.passive.duplicate(true)
	var medir_b := false
	var inteira := false
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("cp="):
			pas.locks.counter_punch = _travas(str(a).substr(3))
		elif str(a).begins_with("sub="):
			pas.locks.submission = _travas(str(a).substr(4))
		elif str(a) == "planob":
			medir_b = true
		elif str(a) == "inteira":
			inteira = true
	var adv: Array = [cp.strength, cp.agility, cp.endurance, pas]
	print("travas: ", JSON.stringify(pas.locks))
	var regras := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	for esc in [1.0, 1.25]:
		var linha := "acougueiro x%.2f:" % esc
		for rg in regras:
			var v: Array = VETOR["%s|%d" % [rg[0], rg[1]]]
			var jog: Array = [v[0] * esc, v[1] * esc, v[2] * esc]
			var m := Luta.new(gs.lutas)
			var adv_r: Array = adv
			if str(rg[0]) != "":
				m.passiva = gym.arte(str(rg[0])).get("passive" if int(rg[1]) == 1 else "passive_2").duplicate(true)
				if inteira and pas.locks.has(str(m.passiva.type)):
					# "trava na passiva inteira" (design §5.2): campo x mult em TODOS os campos (não só os da prévia), e a trava sai do
					# adversário para não contar 2 vezes. Para os campos que já eram da prévia o resultado é o mesmo.
					var l: Dictionary = pas.locks[str(m.passiva.type)]
					for campo in l:
						if m.passiva.has(campo):
							m.passiva[campo] = float(m.passiva[campo]) * float(l[campo])
					var p2: Dictionary = pas.duplicate(true)
					p2.locks.erase(str(m.passiva.type))
					adv_r = [cp.strength, cp.agility, cp.endurance, p2]
			var r: Array = _melhor(m, jog, adv_r, 400)
			linha += "  %s%d win %.0f%% des %.0f%%" % [str(rg[0]).left(3) if str(rg[0]) != "" else "sem", int(rg[1]), 100.0 * r[0], 100.0 * r[1]]
		print(linha)
	if medir_b:
		_medir_planob(gs, gym)
	gs.aguardar_motivo()
	gs.free()


## Plano B no motor real: o motor recebe a passiva 1 da 2ª arte com os campos x mult e extra 0 (a regra do design §2.1), e a escolha é
## por tática: plano B só se a chance dele (sementes 1..200) for maior que a da principal naquela tática.
func _medir_planob(gs: Node, gym: GymData) -> void:
	var f := FileAccess.open("res://data/linhagem.json", FileAccess.READ)
	var lin: Dictionary = JSON.parse_string(f.get_as_text())
	var pb: Dictionary = lin.plan_b
	for caso in CASOS_B:
		var adv_o: Dictionary = gs.lutas.adversario(str(caso[3]))
		var pv: Dictionary = adv_o.get("passive", {}).duplicate(true)
		if pv.has("study"):
			var r := {"id": pv.id, "guard": pv.guard}
			if str(caso[7]) != "":
				r["locks"] = {str(caso[7]): pv.study[str(caso[7])]}
			pv = r
		var adv: Array = [adv_o.strength, adv_o.agility, adv_o.endurance, pv]
		var jog: Array = [float(caso[4]), float(caso[5]), float(caso[6])]
		var m := Luta.new(gs.lutas)
		m.passiva = gym.arte(str(caso[0])).get("passive" if int(caso[1]) == 1 else "passive_2").duplicate(true)
		var b: Dictionary = gym.arte(str(caso[2])).passive.duplicate(true)
		for campo in pb.fields[str(b.type)]:
			b[campo] = float(b[campo]) * float(pb.base_mult)
		var mb := Luta.new(gs.lutas)
		mb.passiva = b
		var linha := "planob %s%d + %s vs %s%s:" % [str(caso[0]).left(3), int(caso[1]), str(caso[2]).left(3), caso[3],
			(" (estudou %s)" % caso[7]) if str(caso[7]) != "" else ""]
		for t in gs.lutas.taticas:
			var wm := 0
			var wb := 0
			for s in range(1, 201):
				wm += int(bool(m.lutar(jog, adv, str(t.id), s).win))
				wb += int(bool(mb.lutar(jog, adv, str(t.id), s).win))
			linha += "  %s %d/%d%s" % [str(t.id).left(3), wm, wb, " B" if wb > wm else ""]
		print(linha)


## [arte, passiva, 2ª arte, adversário, F, A, R, estudado] (vetor = mediana do robô naquele degrau x0,85; design §3)
const CASOS_B := [
	["muay_thai", 1, "boxing", "opp_nac_2", 9.32824e8, 6.67539e8, 6.42659e8, ""],
	["muay_thai", 1, "bjj", "opp_nac_2", 9.32824e8, 6.67539e8, 6.42659e8, ""],
	["boxing", 1, "muay_thai", "opp_reg_1", 3.33762e7, 3.12431e7, 3.50794e7, ""],
	["boxing", 1, "bjj", "opp_reg_1", 3.33762e7, 3.12431e7, 3.50794e7, ""],
	["muay_thai", 1, "bjj", "opp_james_nac", 1.43409e9, 1.02826e9, 1.08713e9, "shin"],
	["bjj", 1, "boxing", "opp_james_nac", 7.88568e8, 7.77814e8, 1.91544e9, "submission"],
	["boxing", 1, "bjj", "opp_james_nac", 1.20366e9, 1.35041e9, 1.10697e9, "fast_hands"],
]
