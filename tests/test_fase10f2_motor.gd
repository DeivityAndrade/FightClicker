extends "res://tests/test_base.gd"
## Fase 10f2 (A4 do Diretor): o balanço do MOTOR na chegada ao dojo contra o simulador. O estado real do robô (6 combinações, 1 jogador cada,
## tests/data/fase10f2_casos.json -> engine_states) é montado num save de teste pelas funções do jogo; o MUDAR roda de verdade
## e a renda, o 1º COMPASSO e clique ÷ renda saem do motor, com tolerância de 2x para cima e para baixo do `expected`.
## Montagem errada (mult_local, bônus, hall) acusa "montagem", não "balanço". Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10f2_casos.json"
const TOL_MONTAGEM := 1.0e-6
const CPS := 4.0
const MEDIA_CRIT := 1.2

var casos: Dictionary
var tabela: Array = []


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	var tol := 1.5  # apertado de 2x para 1,5x (a JSON diz 2x; não regerada)
	for combo in casos.engine_states.combos:
		_combinacao(str(combo), casos.engine_states.combos[combo], tol)
	print("")
	print("TABELA DO MOTOR x SIMULADOR (razao = motor / simulador; tolerancia %sx)" % str(tol))
	print("combinacao | renda s/ mao motor | sim | razao | clique motor | sim | razao | total 4/s motor | sim | razao | 1o COMPASSO conta | jogado | sim (s) | clique/renda motor | sim")
	for l in tabela:
		print(l)


func _novo(nome: String, arte: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


## Monta a campanha do robô no templo, com o dono do torneio vencido, e devolve o GameState pronto para o MUDAR.
func _montar(nome: String, e: Dictionary) -> Node:
	var gs := _novo(nome, str(e.art))
	# linhagem: tudo que o MUDAR do dojo pede (cinturões, locais visitados, o dono vencido)
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
	gs.permanente["elite_campaign"] = 1
	gs.permanente["temple_campaign"] = 1
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.fight_day = -1
	# árvore do robô
	gs.permanente["skill_nodes"] = (e.skill_nodes as Array).duplicate()
	gs.nos_ativos_ids = (e.skill_nodes as Array).duplicate()
	# hall cheio e os retratos que contam
	var hall_ids: Array = []
	for n in gs.hall_cfg.get("hall", {}).get("nodes", []):
		hall_ids.append(str(n.id))
	gs.escola["hall_nodes"] = hall_ids if bool(e.hall_full) else []
	var roster: Array = []
	for i in int(e.portraits_counted):
		roster.append({"honor": 1, "kind": "disciple"})
	gs.escola["roster"] = roster
	# a campanha: aparelhos, geradores, reforços, escolinha, Metrônomo, luva, Grito
	gs.aparelhos_montados_ids = (e.apparatus_owned as Array).duplicate()
	gs.foco = str(e.art_apparatus)
	gs.niveis_melhoria = {}
	for k in e.apparatus_levels:
		gs.niveis_melhoria[str(k)] = int(e.apparatus_levels[k])
	gs.geradores = {}
	for k in e.generators:
		if int(e.generators[k]) > 0:
			gs.geradores[str(k)] = int(e.generators[k])
	gs.geradores_pagos = {}
	for k in e.paid_generators:
		gs.geradores_pagos[str(k)] = int(e.paid_generators[k])
	gs.reforcos_comprados = (e.crew_upgrades as Array).duplicate()
	gs.grito_melhorias = int(e.megaphone)
	gs.aulas_escolinha = int(e.school_lessons)
	gs.material_escolinha = int(e.school_material)
	gs.nivel_metronomo = int(e.metronome_level)
	gs.nivel_luva = int(e.glove_level)
	gs.crew_click_comprado = int(e.crew_click) > 0
	gs.atributos = {"strength": float(e.attributes[0]), "agility": float(e.attributes[1]), "endurance": float(e.attributes[2])}
	gs.treino = 0.0
	gs.dinheiro = float(e.money_after_move) + 1000000.0
	gs._recalcular_bonus()
	gs._atualizar_passiva()
	return gs


func _combinacao(chave: String, c: Dictionary, tol: float) -> void:
	var e: Dictionary = c.state
	var nome := "f10f2_motor_" + chave.replace("@", "_")
	var gs := _montar(nome, e)
	gs.arte_segundos = 3600.0  # o bônus do JJ na equipe depende do tempo de arte (0 = metade)
	checar(gs.mudar(), "%s: o MUDAR do motor chegou ao dojo" % chave)
	checar(gs.no_dojo(), "%s: no dojo" % chave)
	gs._balao = {}
	gs.arte_segundos = 3600.0
	gs.treino = float(e.training)  # o saldo do robô depois da mudança
	# ---- conferência da montagem
	var ck: Dictionary = e.check
	var b: Dictionary = gs.bonus_ativos()
	var m_ok := absf(gs.mult_local() - float(ck.mult_local)) <= TOL_MONTAGEM * float(ck.mult_local)
	checar(m_ok, "%s: montagem: mult_local do motor %s = %s" % [chave, str(gs.mult_local()), str(ck.mult_local)])
	for k in ["click_bonus", "passive_bonus", "gym_training_bonus"]:
		checar(absf(float(b.get(k, 0.0)) - float(ck[k])) <= TOL_MONTAGEM, "%s: montagem: %s do motor %s = %s" % [chave, k, str(b.get(k, 0.0)), str(ck[k])])
	checar(absf(float(b.get("crew_click_bonus", 0.0)) - float(ck.crew_click_bonus)) <= TOL_MONTAGEM,
		"%s: montagem: crew_click_bonus do motor %s = %s" % [chave, str(b.get("crew_click_bonus", 0.0)), str(ck.crew_click_bonus)])
	checar(absf(gs.mult_escola() - float(ck.hall_mult)) <= TOL_MONTAGEM, "%s: montagem: mult do hall %s = %s" % [chave, str(gs.mult_escola()), str(ck.hall_mult)])
	# ---- medida
	var ex: Dictionary = e.expected
	var renda: float = gs.producao_total() + gs.socos_por_segundo_metronomo() * gs.por_auto_soco()
	var clique: float = gs.por_clique() * _fator_rodado(gs)
	var total: float = renda + CPS * clique * MEDIA_CRIT
	var custo: float = gs.custo_gerador("dojo_compass")
	var conta: float = maxf(0.0, custo - gs.treino) / total if total > 0.0 else INF
	var sim_s := float(ex.first_compass_s)
	var jogado := _jogar_ate_o_compasso(gs)
	_razao(chave, "renda sem a mão", renda, float(ex.passive_per_s), tol)
	_razao(chave, "1 clique", clique, float(ex.click), tol)
	_razao(chave, "renda total a 4 cliques/s", total, float(ex.total_per_s_4cps), tol)
	checar(absf(custo - float(ex.first_compass_cost)) <= 1.0, "%s: custo do 1o COMPASSO %s = %s" % [chave, str(custo), str(ex.first_compass_cost)])
	checar((conta <= sim_s * tol and conta >= sim_s / tol) or (conta <= 60.0 and sim_s <= 60.0),
		"%s: 1o COMPASSO na conta %.1f s x simulador %.1f s (2x, ou os dois <= 60 s)" % [chave, conta, sim_s])
	checar(jogado >= 0.0 and ((jogado <= sim_s * tol and jogado >= sim_s / tol) or (jogado <= 60.0 and sim_s <= 60.0)),
		"%s: 1o COMPASSO jogado %.1f s x simulador %.1f s (2x, ou os dois <= 60 s)" % [chave, jogado, sim_s])
	var cr: float = clique / renda if renda > 0.0 else INF
	var cr_sim := float(ex.click_over_passive)
	checar(cr <= cr_sim * tol and cr >= cr_sim / tol, "%s: clique / renda %.0f%% x simulador %.0f%% (2x)" % [chave, cr * 100.0, cr_sim * 100.0])
	checar(cr >= 0.25, "%s: clique / renda >= 25%% (critério 4 da 10f1): %.0f%%" % [chave, cr * 100.0])
	tabela.append("%s | %s | %s | %.2f | %s | %s | %.2f | %s | %s | %.2f | %.1f s | %.1f s | %.1f s | %.0f%% | %.0f%%" % [chave, _c(renda),
		_c(float(ex.passive_per_s)), renda / float(ex.passive_per_s), _c(clique), _c(float(ex.click)), clique / float(ex.click), _c(total),
		_c(float(ex.total_per_s_4cps)), total / float(ex.total_per_s_4cps), conta, jogado, sim_s, cr * 100.0, cr_sim * 100.0])
	_liberar(gs)


## Muay Thai: o `click` do simulador é a média com o CHUTE RODADO (a cada n críticos o rodado vale spin_mult). Outras artes: 1.
## n = marks_max / chance; E = 1 + chance * (mult - 1); fator = (n*E + spin_mult + perk_extra) / ((n+1)*E).
func _fator_rodado(gs: Node) -> float:
	var p: Dictionary = gs._aparelhos._perk(gs.foco)
	if p.is_empty() or str(p.get("type", "")) != "marks":
		return 1.0
	var cc: Dictionary = gs.bonus_arte_critico()
	var chance := float(cc.chance)
	if chance <= 0.0:
		return 1.0
	var n := float(p.marks_max) / chance
	var e := 1.0 + chance * (float(cc.mult) - 1.0)
	return (n * e + float(p.spin_mult) + gs._reforcos.perk_extra(gs.foco)) / ((n + 1.0) * e)


func _razao(chave: String, medida: String, motor: float, sim: float, tol: float) -> void:
	var r := motor / sim if sim > 0.0 else INF
	checar(r <= tol and r >= 1.0 / tol, "%s: %s: motor %s x simulador %s (razão %.2f, 2x)" % [chave, medida, _c(motor), _c(sim), r])


## Joga: tique de 0,05 s e 4 cliques por segundo até poder comprar o 1º COMPASSO (teto 300 s). Devolve os segundos, ou -1.
func _jogar_ate_o_compasso(gs: Node) -> float:
	var t := 0.0
	var dt := 0.05
	var clique_a := 0.0
	while t < 300.0:
		if gs.pode_comprar_gerador("dojo_compass"):
			return t
		gs.tick(dt)
		clique_a += dt * CPS
		while clique_a >= 1.0:
			clique_a -= 1.0
			gs.clicar()
		t += dt
	return t if gs.pode_comprar_gerador("dojo_compass") else -1.0


## Número grande em notação curta (3 algarismos): 4.2e11.
static func _c(x: float) -> String:
	if x == 0.0:
		return "0"
	var e := int(floor(log(absf(x)) / log(10.0)))
	return "%.2fe%d" % [x / pow(10.0, e), e]
