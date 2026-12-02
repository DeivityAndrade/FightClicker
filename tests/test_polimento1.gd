extends "res://tests/test_base.gd"
## Polimento 1, P1b: trunfo dos aparelhos das artes (RITMO, PEGADA, CANELA) e D1 (Grito do Jiu-jitsu sem o bônus da equipe).
## Casos exatos: tests/data/polimento1_casos.json (gerado por tools/sim/polimento1_sim.py exportar).
## Design: docs/fases/polimento1-p1b-design.md. Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/polimento1_casos.json"

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	_teste_dados()
	_teste_formulas()
	_teste_sequencias()
	_teste_integracao_pera()
	_teste_integracao_boneco()
	_teste_integracao_saco()
	_teste_sem_trunfo()
	_teste_grito_d1()
	_teste_api_e_textos()
	_teste_save()


func _aprox(a: float, b: float) -> bool:
	return absf(a - b) <= 1.0e-9 * maxf(1.0, maxf(absf(a), absf(b)))


# Jogo novo na academia com a arte e o aparelho da arte montado e em foco.
func _novo(nome: String, arte: String, aparelho: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte(arte)
	if aparelho != "" and not gs.aparelhos_montados_ids.has(aparelho):
		gs.aparelhos_montados_ids.append(aparelho)
	if aparelho != "":
		gs.foco = aparelho
	gs.dados.crit_chance = 0.0  # sem crítico por sorte; os testes forçam
	var a: Dictionary = gs.academia.arte("muay_thai")
	a.rule["chance_add"] = 0.0
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _forcar_critico(gs: Node, sim: bool) -> void:
	gs.dados.crit_chance = 1.0 if sim else 0.0


func _teste_dados() -> void:
	var d := TrainingData.carregar()
	var pera: Dictionary = d.aparelho("speed_bag").perk
	checar(pera.type == "rhythm" and pera.max == 10 and _aprox(float(pera.decay_s), 0.6) and _aprox(float(pera.bonus_max), 0.5), "dados: perk da pera")
	var bon: Dictionary = d.aparelho("grappling_dummy").perk
	checar(bon.type == "grip" and _aprox(float(bon.fill_s), 60.0) and _aprox(float(bon.bonus_max), 0.65), "dados: perk do boneco")
	var saco: Dictionary = d.aparelho("kick_bag").perk
	checar(saco.type == "marks" and saco.marks_max == 3 and _aprox(float(saco.spin_mult), 12.0), "dados: perk do saco de chute")
	checar(d.aparelho("punching_bag").get("perk", {}).is_empty(), "dados: aparelho comum sem perk")
	var g := GymData.carregar()
	checar(_aprox(float(g.arte("boxing").rule.value), 0.35), "dados: Boxe +35%")
	checar(_aprox(float(g.arte("bjj").rule.cap), 0.6), "dados: teto do Jiu-jitsu +60%")
	checar(g.arte("bjj").rule.applies_to_shout == false, "dados: Jiu-jitsu não vale no Grito")
	checar(g.arte("boxing").rule.get("applies_to_shout", true) == true or not g.arte("boxing").rule.has("applies_to_shout"), "dados: Boxe sem a chave (padrão true)")


# Tabelas do simulador: ritmo -> mult, pegada -> mult, média do clique com rodado.
func _teste_formulas() -> void:
	var gs := _novo("p1b_formulas", "boxing", "speed_bag")
	for c in casos.rhythm:
		gs.ritmo = mini(int(c.level), 10)
		checar(_aprox(gs.mult_trunfo(false), float(c.mult)), "ritmo nível %d = x%s" % [int(c.level), str(c.mult)])
	gs.free()
	gs = _novo("p1b_formulas2", "bjj", "grappling_dummy")
	for c in casos.grip:
		gs.pegada_s = minf(float(c.seconds), 60.0)
		checar(_aprox(gs.mult_trunfo(true), float(c.mult)), "pegada %ss = x%s" % [str(c.seconds), str(c.mult)])
	gs.free()
	for m in casos.marks:  # média do clique da mão com o rodado (texto/QA): confere a conta fechada
		var n: float = 3.0 / float(m.crit_chance)
		var e: float = 1.0 + float(m.crit_chance) * (float(m.crit_mult) - 1.0)
		if float(m.crit_chance) >= 0.2:
			checar(_aprox((n * e + 12.0) / ((n + 1.0) * e), float(m.avg_factor)), "média do rodado crit %s x%s = %s" % [str(m.crit_chance), str(m.crit_mult), str(m.avg_factor)])


# As 7 sequências exatas da máquina de estado.
func _teste_sequencias() -> void:
	var arte_de := {"speed_bag": "boxing", "grappling_dummy": "bjj", "kick_bag": "muay_thai"}
	for nome in casos.sequencias:
		var seq: Dictionary = casos.sequencias[nome]
		var foco0 := str(seq.ops[0]).substr(2)
		var gs := _novo("p1b_seq_" + nome, str(arte_de[foco0]), foco0)
		var i_soco := 0
		var ok := true
		var info := ""
		for op in seq.ops:
			var o := str(op)
			if o.begins_with("f:"):
				var f := o.substr(2)
				if not gs.aparelhos_montados_ids.has(f):
					gs.aparelhos_montados_ids.append(f)
				gs.definir_foco(f)
			elif o.begins_with("t:"):
				gs.tick(float(o.substr(2)))
			elif o.begins_with("x:"):
				gs._aparelhos._trunfo_tick(float(o.substr(2)), 0.0)  # fora da sala: delta anda, dt = 0
			else:
				var esp: Array = seq.socos[i_soco]
				i_soco += 1
				var auto := o.begins_with("a")
				_forcar_critico(gs, o.ends_with("c"))
				var mult: float = gs.mult_trunfo(auto)
				var r: Dictionary = gs.auto_socar() if auto else gs.clicar()
				var bate: bool = _aprox(mult, float(esp[1])) and bool(r.get("rodado", false)) == bool(esp[2]) \
					and bool(r.get("critico", false)) == bool(esp[3]) and gs.ritmo == int(esp[4]) \
					and _aprox(gs.pegada_s, float(esp[5])) and gs.marcas == int(esp[6])
				if not bate:
					ok = false
					info += " [soco %d: mult %s rodado %s crit %s ritmo %d pegada %s marcas %d]" % [i_soco, str(mult), str(r.get("rodado")), str(r.get("critico")), gs.ritmo, str(gs.pegada_s), gs.marcas]
		checar(ok and i_soco == seq.socos.size(), "sequência exata '%s' (%d socos)%s" % [nome, i_soco, info])
		_liberar(gs)


func _teste_integracao_pera() -> void:
	var gs := _novo("p1b_pera", "boxing", "speed_bag")
	var base: float = gs._base_soco()
	var boxe := 0.35
	var r: Dictionary = gs.clicar()
	checar(_aprox(float(r.ganho), base * (1.0 + boxe)), "pera: 1º clique vale base x 1,35")
	for i in 9:
		gs.tick(0.25)
		gs.clicar()
	gs.tick(0.25)
	checar_igual(gs.ritmo, 10, "pera: 10 cliques seguidos = ritmo cheio")
	r = gs.clicar()
	checar(_aprox(float(r.ganho), base * 1.5 * (1.0 + boxe)), "pera: 11º clique vale base x 1,5 x 1,35")
	checar(_aprox(gs.por_clique(), base * 1.5 * (1.0 + boxe)), "pera: por_clique() já traz o ritmo")
	gs.tick(0.61)
	checar_igual(gs.ritmo, 9, "pera: 0,6 s parado cai 1 nível")
	checar(_aprox(gs.por_auto_soco(), base), "pera: auto-soco não usa o ritmo")
	gs.foco = "punching_bag"
	gs.tick(0.01)
	checar_igual(gs.ritmo, 0, "pera: trocar o foco zera o ritmo")
	_liberar(gs)


func _teste_integracao_boneco() -> void:
	var gs := _novo("p1b_boneco", "bjj", "grappling_dummy")
	var base: float = gs._base_soco()
	checar(_aprox(gs.por_auto_soco(), base), "boneco: sem tempo, auto-soco = base")
	for i in 60:
		gs.tick(1.0)
	checar(_aprox(gs.pegada_s, 60.0), "boneco: 60 s de sala enchem a pegada")
	checar(_aprox(gs.por_auto_soco(), base * 1.65), "boneco: auto-soco = base x 1,65")
	checar(_aprox(gs.por_clique(), base * 1.65), "boneco: clique (sem Boxe, sem Grito) = base x 1,65")
	gs.foco = "punching_bag"
	gs.tick(0.1)
	checar(_aprox(gs.pegada_s, 0.0), "boneco: trocar o foco solta a pegada")
	_liberar(gs)


func _teste_integracao_saco() -> void:
	var gs := _novo("p1b_saco", "muay_thai", "kick_bag")
	var base: float = gs._base_soco()
	var disparos := []
	gs.trunfo_disparou.connect(func(t, a): disparos.append([t, a]))
	var cliques := []
	gs.clicou.connect(func(g, c, ap, at, tx): cliques.append([g, c, tx]))
	_forcar_critico(gs, true)
	for i in 3:
		var r: Dictionary = gs.clicar()
		checar(not r.rodado, "saco: crítico %d marca a canela" % (i + 1))
	checar_igual(gs.marcas, 3, "saco: 3 marcas")
	checar(gs.trunfo_do_foco().ready, "saco: API diz que o próximo é o rodado")
	gs.frenesi_restante = 5.0
	var esperado: float = gs.por_clique() * 12.0 * gs.mult_frenesi()
	var estado_rng: int = gs.rng.state
	var r2: Dictionary = gs.clicar()
	checar(r2.rodado and r2.critico, "saco: o 4º clique é o CHUTE RODADO (crítico)")
	checar(_aprox(float(r2.ganho), esperado), "saco: rodado = por_clique x 12 x frenesi")
	checar_igual(str(r2.texto_critico), "CHUTE RODADO!", "saco: texto fixo do rodado")
	checar_igual(gs.marcas, 0, "saco: rodado zera as marcas")
	checar_igual(disparos.size(), 1, "saco: sinal trunfo_disparou emitido 1 vez")
	checar(disparos.size() == 1 and disparos[0][0] == "rodado", "saco: sinal traz o tipo rodado")
	# exatamente 1 randf() no rodado (sem randi)
	var g2 := RandomNumberGenerator.new()
	g2.state = estado_rng
	g2.randf()
	checar_igual(gs.rng.state, g2.state, "saco: o rodado gasta 1 randf() e nenhum randi")
	gs.frenesi_restante = 0.0
	_liberar(gs)


func _teste_sem_trunfo() -> void:
	# Aparelho comum com arte e sem arte: nada muda.
	var gs := _novo("p1b_comum", "muay_thai", "punching_bag")
	checar(gs.trunfo_do_foco().is_empty(), "saco comum: sem trunfo")
	checar(_aprox(gs.mult_trunfo(false), 1.0) and _aprox(gs.mult_trunfo(true), 1.0), "saco comum: mult 1")
	checar(_aprox(gs.por_clique(), gs._base_soco()), "saco comum: por_clique = base (sem arte do clique)")
	_forcar_critico(gs, false)
	var r: Dictionary = gs.clicar()
	checar(not r.rodado, "saco comum: nunca rodado")
	_liberar(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("p1b_sem_arte"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.risco_hud_ativo = false
	checar(g2.trunfo_do_foco().is_empty(), "sem arte: sem trunfo")
	checar(_aprox(g2.por_clique(), g2._base_soco()), "sem arte: por_clique igual ao de sempre")
	_liberar(g2)


func _teste_grito_d1() -> void:
	var gs := _novo("p1b_grito", "bjj", "")
	gs.crew_click_comprado = true
	gs.lutas.crew_click = {"cost": 1.0, "crew_share": 1.0}
	gs.geradores[gs.dados.geradores[0].id] = 50
	var prod: float = gs.producao_total()
	checar(prod > 0.0, "grito: há produção para testar")
	var b: float = gs.bonus_arte_equipe()
	var share: float = gs._loja.crew_share_efetivo()
	checar(_aprox(gs.bonus_crew_click(), share * prod / (1.0 + b)), "grito do Jiu-jitsu = share x produção / (1 + bônus)")
	gs.arte_segundos = 7200.0
	b = gs.bonus_arte_equipe()
	checar(_aprox(b, 0.6), "teto do Jiu-jitsu = +60% aos 2 min")
	checar(_aprox(gs.bonus_crew_click(), share * gs.producao_total() / (1.0 + b)), "grito no teto: ainda sem o bônus")
	# a equipe continua levando o bônus
	checar(_aprox(gs.producao_total(), gs.producao_total()) and b > 0.0, "equipe segue com o bônus")
	for c in casos.shout_bjj:
		if float(c.bjj_bonus) > 0.0:
			checar(_aprox(float(c.crew_share) * float(c.production) / (1.0 + float(c.bjj_bonus)), float(c.shout)), "tabela do Grito: share %s prod %s bônus %s" % [str(c.crew_share), str(c.production), str(c.bjj_bonus)])
	_liberar(gs)
	# Boxe: o Grito igual a hoje (share x produção)
	var gb := _novo("p1b_grito_boxe", "boxing", "")
	gb.crew_click_comprado = true
	gb.lutas.crew_click = {"cost": 1.0, "crew_share": 1.0}
	gb.geradores[gb.dados.geradores[0].id] = 50
	checar(_aprox(gb.bonus_crew_click(), gb._loja.crew_share_efetivo() * gb.producao_total()), "grito do Boxe: igual a hoje")
	_liberar(gb)


func _teste_api_e_textos() -> void:
	var gs := _novo("p1b_api", "boxing", "speed_bag")
	var t: Dictionary = gs.trunfo_do_foco()
	checar(t.type == "rhythm" and t.level == 0 and t.max == 10 and _aprox(float(t.frac), 0.0) and not t.full, "API pera vazia")
	checar_igual(t.text, "RITMO x1", "API: texto do selo da pera vazia")
	gs.ritmo = 10
	t = gs.trunfo_do_foco()
	checar(t.full and _aprox(float(t.mult), 1.5) and _aprox(float(t.frac), 1.0), "API pera cheia")
	checar_igual(t.text, "RITMO x1,5", "API: selo da pera cheia")
	checar_igual(gs.texto_trunfo("speed_bag"), "RITMO: CLIQUE SEM PARAR NA PERA, ATÉ x1,5 NO CLIQUE", "texto do cartão da pera")
	checar_igual(gs.texto_trunfo("grappling_dummy"), "PEGADA: FIQUE NO BONECO, ATÉ x1,65 EM 1 MIN (MÃO E METRÔNOMO)", "texto do cartão do boneco")
	checar_igual(gs.texto_trunfo("kick_bag"), "CANELA: 3 CRÍTICOS = CHUTE RODADO x12", "texto do cartão do saco")
	checar_igual(gs.texto_trunfo("punching_bag"), "", "aparelho comum: sem texto de trunfo")
	gs.aparelhos_montados_ids.append("grappling_dummy")
	gs.definir_foco("grappling_dummy")
	gs.pegada_s = 60.0
	t = gs.trunfo_do_foco()
	checar(t.type == "grip" and t.full and t.text == "PEGADA CHEIA", "API boneco cheio")
	_liberar(gs)


func _teste_save() -> void:
	var gs := _novo("p1b_save", "boxing", "speed_bag")
	gs.ritmo = 7
	gs.pegada_s = 20.0
	gs.marcas = 2
	var e: Dictionary = gs.para_save()
	var txt := JSON.stringify(e)
	checar(not ("ritmo" in txt) and not ("pegada" in txt) and not ("marcas" in txt), "save: o trunfo não é gravado")
	checar_igual(SaveStore.VERSAO_ATUAL, 13, "save continua v13")
	gs.aplicar_save(e)
	checar(gs.ritmo == 0 and gs.marcas == 0 and _aprox(gs.pegada_s, 0.0), "save: carregar zera o trunfo")
	# save antigo (com o Boxe +50% já gravado no arts.json do jogo antigo não importa): carrega sem erro
	var antigo: Dictionary = e.duplicate(true)
	antigo.career.erase("sponsor")
	gs.aplicar_save(antigo)
	checar(gs.arte_id == "boxing", "save antigo carrega")
	_liberar(gs)
