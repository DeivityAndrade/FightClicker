extends "res://tests/test_base.gd"
## Fase 9a1 (docs/fases/fase9a-design.md, decisões D3/D4/D8): o motor aplica a trava dele na passiva inteira (§5.2) e o Açougueiro
## ganhou as travas novas (§5.1). Aqui: (1) o motor, (2) os 180 casos da regra de trava de tests/data/fase9a_casos.json com os dados
## reais, (3) T14 refeito no motor real (400 sementes, melhor tática). A 2ª arte em si fica para a 9a2.
## godot --headless --path . --script res://tests/test_fase9a1.gd

const GameStateScript := preload("res://scripts/game_state.gd")

# Vetor = mediana de quem venceu o Vampiro, por combinação (design §5.1).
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
# [vitória ×1,0 (min, max), desafio ×1,25 (máx)] por combinação, §5.1 (com folga de medição de 400 sementes)
const FAIXAS := {
	"|0": [0.10, 0.18, 0.05],
	"boxing|1": [0.28, 0.36, 0.14],
	"boxing|2": [0.38, 0.46, 0.09],
	"bjj|1": [0.31, 0.39, 0.06],
	"bjj|2": [0.47, 0.515, 0.13],
	"muay_thai|1": [0.28, 0.36, 0.08],
	"muay_thai|2": [0.27, 0.34, 0.11],
}

var gs: Node
var gym: GymData


func rodar_testes() -> void:
	gs = GameStateScript.new()
	gs.inicializar(pasta_limpa("f9a1"), "res://data/config.json")
	gs.autosave_ativo = false
	gym = GymData.carregar()
	_teste_motor_trava_inteira()
	_teste_casos_regra()
	_teste_t14()
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- dados do Açougueiro
func _campeao() -> Dictionary:
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			return f
	return {}


func _luta_com(art: String, pas: int) -> Luta:
	var m := Luta.new(gs.lutas)
	if art != "":
		m.passiva = gym.arte(art).get("passive" if pas == 1 else "passive_2").duplicate(true)
	return m


# ---------------------------------------------------------------- motor: trava na passiva inteira
func _teste_motor_trava_inteira() -> void:
	var cp := _campeao()
	var lk: Dictionary = cp.passive.locks
	checar(lk.counter_punch.dodge_add == 0.5 and lk.counter_punch.counter_power == 0.5 and absf(lk.counter_punch.damage_mult - 0.8) < 1e-9,
		"ronda.json: Contragolpista x esquiva 0,5, contragolpe 0,5, dano 0,8")
	checar(absf(lk.submission.sub_base - 1.25) < 1e-9 and absf(lk.submission.sub_cap - 1.25) < 1e-9, "ronda.json: Finalização sub x1,25")
	checar(absf(lk.fast_hands.ko_per_streak - 0.5) < 1e-9 and absf(lk.top_control.td_base - 0.5) < 1e-9 and absf(lk.thai_clinch.clinch_base - 0.7) < 1e-9,
		"ronda.json: as outras travas ficam como estavam (Clinch 0,7)")
	var adv: Array = [cp.strength, cp.agility, cp.endurance, cp.passive]
	var jog: Array = VETOR["boxing|2"]
	var m := _luta_com("boxing", 2)
	var cen: Dictionary = m.preparar(jog, adv, "aggressive")
	var pef: Dictionary = cen.pas
	checar(absf(float(pef.damage_mult) - float(m.passiva.damage_mult) * 0.8) < 1e-9, "cenário: damage_mult do Contragolpista já x0,8")
	checar(absf(float(pef.counter_power) - float(m.passiva.counter_power) * 0.5) < 1e-9, "cenário: counter_power já x0,5")
	checar(m.passiva.damage_mult == gym.arte("boxing").passive_2.damage_mult, "a passiva original do motor não é alterada")
	# a tática do jogador leva o dano com a trava (conta direta)
	var tj: Dictionary = cen.tac[0]
	var base: Dictionary = gs.lutas.tatica("aggressive")
	checar(absf(float(tj.damage_mult) - float(base.damage_mult) * float(pef.damage_mult)) < 1e-9, "tática: damage_mult = tática x passiva já travada")
	# sem trava (adversário de antes) o cenário usa a própria passiva: nada muda
	var opp: Dictionary = gs.lutas.adversario("opp_reg_1")
	var adv2: Array = gs._luta._array_adversario(opp)
	var cen2: Dictionary = m.preparar(jog, adv2, "aggressive")
	checar(cen2.pas == m.passiva, "sem trava sobre o seu jeito: passiva igual à original")
	# sem arte: sem passiva no cenário
	var sem := Luta.new(gs.lutas)
	checar(sem.preparar(jog, adv, "aggressive").pas.is_empty(), "sem arte: cenário sem passiva")
	# a luta com e sem trava na passiva inteira difere só para o Açougueiro: mesma semente, mesma luta quando a trava nada toca
	var r1: Dictionary = m.lutar(jog, adv2, "aggressive", 7)
	var r2: Dictionary = m.lutar(jog, adv2, "aggressive", 7)
	checar(bool(r1.win) == bool(r2.win) and r1.pct_player == r2.pct_player, "luta determinística com a mesma semente")


# ---------------------------------------------------------------- 180 casos da regra (só a parte da trava)
func _trava_ativa(pv: Dictionary, tipo: String) -> bool:
	var lk = pv.get("locks", {}).get(tipo, null)
	if not (lk is Dictionary) or lk.is_empty():
		return false
	for k in lk:
		if float(lk[k]) < 1.0:
			return true
	return false


func _usa_b(tipo_main: String, tipo_b: String, pv: Dictionary) -> bool:
	return tipo_b != "" and _trava_ativa(pv, tipo_main) and not _trava_ativa(pv, tipo_b)


func _passiva_do_caso(c: Dictionary) -> Dictionary:
	var id := str(c.opponent)
	if id == "opp_ringue_campeao":
		return _campeao().passive
	var pv: Dictionary = gs.lutas.adversario(id).get("passive", {})
	if pv.has("study"):  # James nacional: guarda + a trava do jeito estudado (mesma montagem de passiva_efetiva)
		var r := {"id": str(pv.id)}
		var est := str(c.get("studied", ""))
		if est != "" and pv.study.has(est):
			r["locks"] = {est: pv.study[est]}
		if pv.has("locks"):
			var l: Dictionary = r.get("locks", {})
			for t in pv.locks:
				if not l.has(t):
					l[t] = pv.locks[t]
			r["locks"] = l
		return r
	return pv


func _teste_casos_regra() -> void:
	var f := FileAccess.open("res://tests/data/fase9a_casos.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var regra: Array = d.rule
	checar(regra.size() == 180, "180 casos da regra de trava")
	var erros := 0
	var sim := 0
	for c in regra:
		var tm: String = str(gym.arte(str(c.art)).get("passive" if int(c.passive) == 1 else "passive_2").type)
		var tb: String = str(gym.arte(str(c.second_art)).passive.type)
		var got := _usa_b(tm, tb, _passiva_do_caso(c))
		sim += int(got)
		if got != bool(c.plan_b):
			erros += 1
			print("  caso diferente: ", JSON.stringify(c), " obtido ", got)
	checar(erros == 0, "regra de trava: os 180 casos batem com os dados reais (erros %d)" % erros)
	checar(sim == 26, "regra de trava: 26 casos 'sim' (obtido %d)" % sim)  # inclui 4 contra o Açougueiro: só quando o plano B seria a Finalização
	var cp: Dictionary = _campeao().passive
	var contra := 0
	for c in regra:
		if str(c.opponent) == "opp_ringue_campeao" and not _usa_b(str(gym.arte(str(c.art)).get("passive" if int(c.passive) == 1 else "passive_2").type), str(gym.arte(str(c.second_art)).passive.type), cp):
			contra += 1
	checar(contra == 8, "regra de trava: contra o Açougueiro entra só quando o plano B é a Finalização (que ele não trava): 8 'não', 4 'sim' (obtido %d não)" % contra)


# ---------------------------------------------------------------- T14 no motor real
func _melhor(m: Luta, jog: Array, adv: Array, n: int) -> Array:
	var melhor := 0.0
	var des := 0.0
	for t in gs.lutas.taticas:
		var w := 0
		var cnt := 0
		for s in range(1, n + 1):
			var r: Dictionary = m.lutar(jog, adv, str(t.id), s)
			if bool(r.win):
				w += 1
				if float(r.pct_player) >= 0.8 - 1.0e-9:
					cnt += 1
		melhor = maxf(melhor, w / float(n))
		if w / float(n) >= 0.5:
			des = maxf(des, cnt / float(n))
	return [melhor, des]


func _teste_t14() -> void:
	var cp := _campeao()
	var adv: Array = [cp.strength, cp.agility, cp.endurance, cp.passive]
	var viu := {}
	for esc in [1.0, 1.25]:
		for rg in REGRAS:
			var chave := "%s|%d" % [rg[0], rg[1]]
			var v: Array = VETOR[chave]
			var m := _luta_com(str(rg[0]), int(rg[1]))
			var r: Array = _melhor(m, [v[0] * esc, v[1] * esc, v[2] * esc], adv, 400)
			print("  T14 x%.2f %-12s vitoria %.1f%% desafio %.1f%%" % [esc, chave, 100.0 * r[0], 100.0 * r[1]])
			var fx: Array = FAIXAS[chave]
			if esc == 1.0:
				viu[chave] = r[0]
				checar(r[0] >= fx[0] and r[0] <= fx[1], "T14 %s x1,0: vitoria %.1f%% na faixa %.0f-%.0f%%" % [chave, 100.0 * r[0], 100.0 * fx[0], 100.0 * fx[1]])
			else:
				checar(r[1] <= fx[2] and r[1] <= 0.105, "T14 %s x1,25: desafio %.1f%% <= %.0f%%" % [chave, 100.0 * r[1], 100.0 * fx[2]])
	for chave in viu:
		if chave != "|0":
			checar(viu[chave] >= 0.295 and viu[chave] <= 0.515, "T14 %s: com arte entre 30%% e 51%% (%.1f%%)" % [chave, 100.0 * viu[chave]])
	checar(absf(viu["boxing|2"] - 0.42) <= 0.04, "T14 Contragolpista ~42%% (%.1f%%)" % (100.0 * viu["boxing|2"]))
	checar(absf(viu["bjj|1"] - 0.35) <= 0.04, "T14 Finalização ~35%% (%.1f%%)" % (100.0 * viu["bjj|1"]))
