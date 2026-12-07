extends "res://tests/test_base.gd"
## Designer 9b (docs/fases/fase9b-design.md): a liga mundial no MOTOR REAL (scripts/luta.gd, com a trava na passiva inteira da 9a1).
## Só mede (não grava nada). Lê data/league_world.json (adversários), data/linhagem.json (plano B) e tools/sim/fase9b_vetores.json
## (mediana dos atributos com que o robô de cada combinação lutou com cada mundial, gerada por fase9b_sim.py vetores).
## godot --headless --path . --script res://tools/sim/fase9b_motor.gd [-- n=200 esc=1,0.85 so=opp_mun_1 combo=bjj1 honesta nh=200 lenda=F,A,R]
##   Para cada mundial e combinação: melhor tática SEM 2ª arte, LIVRE (sem a passiva dele) e com o PLANO B de cada 2ª arte (mult 0,6 e 0,8),
##   escolha POR TÁTICA (plano B só se vencer mais nas sementes 1..200, a regra da 9a). Desafio (>= 80% da vida, só táticas >= 50%) no campeão.
##   honesta: prévia (mesma escolha, sementes 1..200) x luta real (semente sorteada), atributos x0,6..1,4, tática sorteada, nh lutas por linha.
const GameStateScript := preload("res://scripts/game_state.gd")
const COMBOS := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
const ARTES := ["boxing", "bjj", "muay_thai"]

var fd: FightData
var gym: GymData
var pb: Dictionary
var ops: Array = []
var vet: Dictionary = {}
var n_sem := 200


func _json(caminho: String) -> Variant:
	var f := FileAccess.open(caminho, FileAccess.READ)
	return JSON.parse_string(f.get_as_text())


func _pv_ef(o: Dictionary, tipo_main: String) -> Dictionary:
	var p: Dictionary = (o.get("passive", {}) as Dictionary).duplicate(true)
	if p.has("read"):
		var r := {"id": str(p.get("id", ""))}
		if tipo_main != "" and (p.read as Dictionary).has(tipo_main):
			r["locks"] = {tipo_main: p.read[tipo_main]}
		if p.has("guard"):
			r["guard"] = p.guard
		return r
	return p


func _trava_ativa(pv: Dictionary, tipo: String) -> bool:
	var lk: Dictionary = pv.get("locks", {})
	if not lk.has(tipo):
		return false
	for c in lk[tipo]:
		if float(lk[tipo][c]) < 1.0:
			return true
	return false


func _usa_b(tm: String, tb: String, pv: Dictionary) -> bool:
	return _trava_ativa(pv, tm) and not (pv.get("locks", {}) as Dictionary).has(tb)


func _motor(arte: String, k: int) -> Luta:
	var m := Luta.new(fd)
	m.passiva = gym.arte(arte).get("passive" if k == 1 else "passive_2").duplicate(true)
	return m


func _motor_b(arte2: String, mult: float) -> Luta:
	var b: Dictionary = gym.arte(arte2).passive.duplicate(true)
	for campo in pb.fields[str(b.type)]:
		b[campo] = float(b[campo]) * mult
	var m := Luta.new(fd)
	m.passiva = b
	return m


func _conta(m: Luta, jog: Array, adv: Array, tat: String, n: int) -> Array:
	var w := 0
	var c := 0
	for s in range(1, n + 1):
		var r: Dictionary = m.lutar(jog, adv, tat, s)
		if bool(r.win):
			w += 1
			if float(r.pct_player) >= 0.8 - 1.0e-9:
				c += 1
	return [w / float(n), c / float(n)]


## [melhor, desafio, tática, táticas em que o plano B entrou]
func _melhor(m: Luta, mb: Luta, jog: Array, adv: Array) -> Array:
	var melhor := 0.0
	var des := 0.0
	var tat := ""
	var usou := ""
	for t in fd.taticas:
		var e: Array = _conta(m, jog, adv, str(t.id), n_sem)
		if mb != null:
			var eb: Array = _conta(mb, jog, adv, str(t.id), n_sem)
			if eb[0] > e[0]:
				e = eb
				usou += str(t.id).left(1)
		if e[0] > melhor:
			melhor = e[0]
			tat = str(t.id).left(3)
		if e[0] >= 0.5:
			des = maxf(des, e[1])
	return [melhor, des, tat, usou]


func _adv(o: Dictionary, pv: Dictionary) -> Array:
	return [float(o.strength), float(o.agility), float(o.endurance), pv]


func rodar_testes() -> void:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa("f9b_motor"), "res://data/config.json")
	gs.autosave_ativo = false
	fd = gs.lutas
	gym = GymData.carregar()
	pb = (_json("res://data/linhagem.json") as Dictionary).plan_b
	ops = (_json("res://data/league_world.json") as Dictionary).opponents
	vet = _json("res://tools/sim/fase9b_vetores.json")
	var escs := [1.0, 0.85]
	var so := ""
	var so_combo := ""
	var honesta := false
	var nh := 200
	for a in OS.get_cmdline_user_args():
		var s := str(a)
		if s.begins_with("n="):
			n_sem = int(s.substr(2))
		elif s.begins_with("esc="):
			escs = []
			for x in s.substr(4).split(","):
				escs.append(float(x))
		elif s.begins_with("so="):
			so = s.substr(3)
		elif s.begins_with("combo="):
			so_combo = s.substr(6)
		elif s == "honesta":
			honesta = true
		elif s.begins_with("nh="):
			nh = int(s.substr(3))
		elif s.begins_with("lenda="):
			var v := s.substr(6).split(",")
			for o in ops:
				if o.has("world_belt"):
					o.strength = float(v[0])
					o.agility = float(v[1])
					o.endurance = float(v[2])
	var mults := [float(pb.base_mult), float(pb.max_mult)]
	var t0 := Time.get_ticks_msec()
	for o in ops:
		if so != "" and str(o.id) != so:
			continue
		for cb in COMBOS:
			var arte: String = cb[0]
			var k: int = cb[1]
			if so_combo != "" and "%s%d" % [arte, k] != so_combo:
				continue
			var chave := "%s|%d|%s" % [arte, k, o.id]
			if not vet.has(chave):
				print("%s: sem vetor" % chave)
				continue
			var v: Array = vet[chave]
			var m := _motor(arte, k)
			var tm := str(m.passiva.type)
			var pv := _pv_ef(o, tm)
			for esc in escs:
				var jog: Array = [float(v[0]) * esc, float(v[1]) * esc, float(v[2]) * esc]
				var sem: Array = _melhor(m, null, jog, _adv(o, pv))
				var livre: Array = _melhor(m, null, jog, _adv(o, {}))
				var linha := "%s | %s%d | x%.2f | sem %.0f%% %s des %.0f%% | livre %.0f%%" % [o.id, arte.left(3), k, esc, 100.0 * sem[0], sem[2],
					100.0 * sem[1], 100.0 * livre[0]]
				for a2 in ARTES:
					if a2 == arte:
						continue
					var mb0 := _motor_b(a2, 1.0)
					if not _usa_b(tm, str(mb0.passiva.type), pv):
						linha += " | %s: nao entra" % a2.left(3)
						continue
					var cel := " | %s:" % a2.left(3)
					for mu in mults:
						var r: Array = _melhor(m, _motor_b(a2, mu), jog, _adv(o, pv))
						cel += " x%.1f %.0f%% des %.0f%% (B em %s)" % [mu, 100.0 * r[0], 100.0 * r[1], r[3] if r[3] != "" else "-"]
					linha += cel
				print(linha)
	print("tempo das tabelas: %d s" % ((Time.get_ticks_msec() - t0) / 1000))
	if honesta:
		_honesta(nh, so, so_combo)
	gs.aguardar_motivo()
	gs.free()


## Prévia x real: a prévia é a média de 1..200 sementes com a mesma escolha (principal ou plano B, por tática) que a luta usa.
func _honesta(nh: int, so: String, so_combo: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var pior := 0.0
	for o in ops:
		if so != "" and str(o.id) != so:
			continue
		for cb in COMBOS:
			var arte: String = cb[0]
			var k: int = cb[1]
			if so_combo != "" and "%s%d" % [arte, k] != so_combo:
				continue
			var chave := "%s|%d|%s" % [arte, k, o.id]
			if not vet.has(chave):
				continue
			var v: Array = vet[chave]
			var m := _motor(arte, k)
			var tm := str(m.passiva.type)
			var pv := _pv_ef(o, tm)
			var adv := _adv(o, pv)
			for a2 in [""] + ARTES:
				if a2 == arte:
					continue
				var mb: Luta = null
				if a2 != "":
					mb = _motor_b(a2, float(pb.base_mult))
					if not _usa_b(tm, str(mb.passiva.type), pv):
						continue
				var sp := 0.0
				var sw := 0.0
				for i in nh:
					var e := 0.6 + 0.8 * rng.randf()
					var jog: Array = [float(v[0]) * e, float(v[1]) * e, float(v[2]) * e]
					var tat := str(fd.taticas[rng.randi_range(0, fd.taticas.size() - 1)].id)
					var usar := m
					var pm: float = _conta(m, jog, adv, tat, 200)[0]
					if mb != null:
						var pbb: float = _conta(mb, jog, adv, tat, 200)[0]
						if pbb > pm:
							usar = mb
							pm = pbb
					sp += pm
					sw += 1.0 if bool(usar.lutar(jog, adv, tat, rng.randi_range(100000, 2000000000)).win) else 0.0
				var d := (sw - sp) / nh
				pior = maxf(pior, absf(d))
				print("honesta %s | %s%d + %s | previa %.1f%% | real %.1f%% | %+.1f" % [o.id, arte.left(3), k, a2 if a2 != "" else "-",
					100.0 * sp / nh, 100.0 * sw / nh, 100.0 * d])
	print("honesta: pior %.1f pontos (meta <= 5)" % (100.0 * pior))
