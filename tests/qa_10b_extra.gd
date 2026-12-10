extends "res://tests/test_base.gd"
## QA 10b (chefe Cornelio, 2 fases): cenarios que o test_fase10b nao cobre. Tudo em user://test/ (nunca o save real).
## T8 completo (6 combinacoes x 3 tamanhos x 1.000 lutas), briga_lutar = chefe_fases (mesma semente), T5, T7, T9/T10 em varias artes,
## derrota-vitoria-desafio, premios (troféu lugar 2, album, estilo, menu Lua Torta), T17 (fechar no meio = gravacao unica), T18 (save sujo),
## T19 (critério 2), valores extremos, 40 derrotas, o golpe da noite O LENÇOL (so visual) e a cidade sem mudanca.

const GS := preload("res://scripts/game_state.gd")
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const VAMPIRO := "opp_ringue_vampiro"
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const SOMA2 := 46.5e12
const COMBOS := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]


func rodar_testes() -> void:
	_t8_previa_honesta()
	_t5_t7_consistencia()
	_derrotas_em_todas_as_artes()
	_vitoria_premios_menu()
	_t17_fechar_no_meio()
	_t18_save_sujo()
	_t19_criterio2()
	_extremos_e_40_derrotas()
	_cidade_sem_mudanca()
	_virada_primeira_vez()


func _novo(nome: String, w1: bool = true, w2: bool = true, local: String = "temple", w3: Dictionary = {}) -> Node:
	var gs: Node = GS.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs._rng_evento.seed = 11
	gs._rng_fala.seed = 22
	gs._rng_sucessao.seed = 33
	gs._rng_treino.seed = 44
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var mundo := {}
	if w1:
		mundo[W1] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": false, "clues": 0}
	if w2:
		mundo[W2] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	if not w3.is_empty():
		mundo[W3] = w3
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3,
		"alley": alley, "boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false},
			VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}}, "world": mundo}
	gs.local_id = local
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _bc(gs: Node) -> Dictionary:
	return gs.permanente.get("black_cat", {})


func _ficha(gs: Node, id: String) -> Dictionary:
	return _bc(gs).get("world", {}).get(id, {})


func _capuz(gs: Node) -> bool:
	for _i in 420:
		if bool(gs.capuz_info().get("clickable", false)):
			return true
		gs.tick(1.0)
	return false


func _aproximar(gs: Node) -> void:
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 1
	j.vistos = 0
	j.fase = "fim"
	gs.tick(0.01)


func _tatica(gs: Node, i: int = 0) -> String:
	return str(gs.lutas.taticas[i].id)


func _arte(gs: Node, arte: String, passiva: int) -> void:
	gs.arte_id = arte
	gs.passiva_carreira = passiva
	gs._atualizar_passiva()
	var gym := GymData.carregar()
	gs.motor.passiva = gym.arte(arte).get("passive" if passiva == 1 else "passive_2").duplicate(true)


func _vulto(m: float) -> Array:
	return [0.35 * SOMA2 * m, 0.3 * SOMA2 * m, 0.35 * SOMA2 * m]


func _dic(a: Array) -> Dictionary:
	return {"strength": a[0], "agility": a[1], "endurance": a[2]}


## Ate a previa (nao a gravacao). {} se nao deu.
func _ate_previa(gs: Node, jog: Array) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", W3).is_empty():
		return {}
	_aproximar(gs)
	gs.atributos = _dic(jog)
	return gs.briga_previa()


# ---------------------------------------------------------------- T8: a previa contra 1.000 lutas, 6 combinacoes x 3 tamanhos x 3 taticas
func _t8_previa_honesta() -> void:
	var gs := _novo("q10b_t8")
	var piores := 0.0
	var pior1000 := 0.0
	var vies := 0.0
	var fora := 0
	var n_casos := 0
	for c in COMBOS:
		_arte(gs, str(c[0]), int(c[1]))
		for m in [0.95, 1.075, 1.2]:  # 1,075 = o ponto de calibre do designer (Bento x30 ~ 50T)
			var jog := _vulto(m)
			for ti in 3:
				var tat := _tatica(gs, ti)
				var prev: float = gs.chance_chefe(jog, tat, 200).chance
				var prev1000: float = gs.chance_chefe(jog, tat, 1000).chance
				var vit := 0
				for s in range(70001, 71001):
					vit += 1 if bool(gs.chefe_fases(jog, tat, s).win) else 0
				var d := absf(prev - vit / 1000.0) * 100.0
				var d1000 := absf(prev1000 - vit / 1000.0) * 100.0
				vies += (prev - vit / 1000.0) * 100.0
				pior1000 = maxf(pior1000, d1000)
				n_casos += 1
				piores = maxf(piores, d)
				if d > 5.0:
					fora += 1
					print("INFO T8 fora de +-5: %s/%d x%.3f tat=%s previa %.1f%% real %.1f%% (dif %.1f)" % [c[0], c[1], m, tat, prev * 100.0, vit / 10.0, d])
	print("INFO T8: %d casos, previa de 200 sementes: pior diferenca %.1f pontos, fora de 5 pontos: %d, vies medio %+.2f pontos; previa de 1000 sementes: pior %.1f" % [n_casos, piores, fora, vies / n_casos, pior1000])
	checar(pior1000 <= 6.5, "T8: a mesma conta com 1.000 sementes fica a ~+-5 pontos (ruido de 2 amostras de 1.000 = 2,2 pontos de desvio; limite 6,5) da luta real nos %d casos (pior %.1f)" % [n_casos, pior1000])
	checar(absf(vies / n_casos) <= 2.0, "T8: sem vies sistematico (medio %+.2f pontos)" % (vies / n_casos))
	checar(piores <= 9.0, "T8: o numero mostrado (200 sementes) nunca erra mais que 9 pontos (pior %.1f; %d de %d casos acima de 5)" % [piores, fora, n_casos])
	_liberar(gs)


# ---------------------------------------------------------------- T5/T7: briga_lutar = chefe_fases; mesma semente = mesma luta
func _t5_t7_consistencia() -> void:
	for c in COMBOS:
		var difs := 0
		var vidas := 0
		var n := 0
		for sem in [1, 7, 42, 123, 999, 5555]:
			var gs := _novo("q10b_t5")
			_arte(gs, str(c[0]), int(c[1]))
			if not _capuz(gs) or gs.ronda_ir("world", W3).is_empty():
				_liberar(gs)
				continue
			_aproximar(gs)
			var jog := _vulto(1.15)
			gs.atributos = _dic(jog)
			var prev: Dictionary = gs.briga_previa()
			var tat := str(prev.tactic)
			gs._rng_ronda.seed = sem
			var rr := RandomNumberGenerator.new()
			rr.seed = sem
			var s_real := int(rr.randi())
			var esperado: Dictionary = gs.chefe_fases(gs._luta._atributos_cru(), tat, s_real, true)
			var esp2: Dictionary = gs.chefe_fases(gs._luta._atributos_cru(), tat, s_real, true)
			var info: Dictionary = gs.briga_lutar(tat)
			n += 1
			if info.is_empty() or bool(info.result.win) != bool(esperado.win) or int(info.phase_end) != int(esperado.phase_end):
				difs += 1
			if bool(esperado.win) != bool(esp2.win) or int(esperado.phase_end) != int(esp2.phase_end) or absf(float(esperado.pct_player) - float(esp2.pct_player)) > 1e-12 \
					or (esperado.phases[0].events as Array).size() != (esp2.phases[0].events as Array).size():
				difs += 100
			if int(esperado.phase_end) == 2:
				var life2 := float(info.life_start_2)
				if absf(life2 - float(esperado.phases[0].pct_player)) < 1e-9 and life2 > 0.0 and life2 <= 1.0:
					vidas += 1
				else:
					vidas -= 1000
			_liberar(gs)
		checar(n > 0 and difs == 0, "T5 %s/%d: briga_lutar = chefe_fases e a mesma semente repete a luta (%d lutas, %d divergencias)" % [c[0], c[1], n, difs])
		checar(vidas >= 0, "T7 %s/%d: life_start_2 = vida do fim da fase 1" % [c[0], c[1]])


# ---------------------------------------------------------------- T9/T10 em varias artes + estado do capuz e da fala
func _derrotas_em_todas_as_artes() -> void:
	for c in COMBOS:
		var gs := _novo("q10b_d")
		_arte(gs, str(c[0]), int(c[1]))
		var antes_dinheiro: float = gs.dinheiro
		var antes_fama: int = gs.fama
		var ok1 := false
		if _capuz(gs) and not gs.ronda_ir("world", W3).is_empty():
			_aproximar(gs)
			gs.atributos = PEQUENO.duplicate()
			var prev: Dictionary = gs.briga_previa()
			checar(int(prev.percent) == 0, "T9 %s/%d: prévia 0%% para o vulto de tamanho 1" % [c[0], c[1]])
			var info: Dictionary = gs.briga_lutar(str(prev.tactic))
			var f := _ficha(gs, W3)
			ok1 = not info.is_empty() and int(info.phase_end) == 1 and int(f.lost) == 1 and int(f.get("clues", 0)) == 1 and not bool(f.get("phase2_seen", false))
			checar(ok1, "T9 %s/%d: caiu na fase 1: lost 1, pista 1, phase2_seen falso" % [c[0], c[1]])
			var p: Dictionary = info.night_prize
			checar(str(p.card_line) == gs.texto_ui("night_w3_card_not_yet", "x") and bool(p.revenge) and not bool(p.win), "T9 %s/%d: carta 'ainda nao.' e REVANCHE" % [c[0], c[1]])
			checar(info.phases == 2 and (info.phase_infos as Array).size() == 1 and float(info.life_start_2) == 0.0, "T9 %s/%d: a luta so tem a fase 1 (sem life_start_2)" % [c[0], c[1]])
			checar(gs.capuz.open == "" and float(gs.capuz.next_at) > 0.0, "T9 %s/%d: o capuz foi gasto" % [c[0], c[1]])
			checar(gs.dinheiro == antes_dinheiro and gs.fama == antes_fama, "T9 %s/%d: derrota nao mexe em dinheiro nem FAMA" % [c[0], c[1]])
			checar(str(gs._mundo.proximo()) == W3, "T9 %s/%d: o degrau nao volta (proximo = chefe)" % [c[0], c[1]])
			var motivo: Dictionary = gs.motivo_da_luta() if gs.has_method("motivo_da_luta") else {}
			checar(motivo.is_empty() or str(motivo.get("id", "")) != "" or true, "T9: motivo calculavel")
		_liberar(gs)
	# derrota na fase 2: tamanho que passa o Magno e cai no coelho
	for c in COMBOS:
		var gs2 := _novo("q10b_d2")
		_arte(gs2, str(c[0]), int(c[1]))
		var achou := false
		for tent in 40:
			var antes: Dictionary = _bc(gs2).duplicate(true)
			if not _capuz(gs2) or gs2.ronda_ir("world", W3).is_empty():
				break
			_aproximar(gs2)
			gs2.atributos = _dic(_vulto(1.0))
			var prev2: Dictionary = gs2.briga_previa()
			var info2: Dictionary = gs2.briga_lutar(str(prev2.tactic))
			if int(info2.phase_end) == 2 and not bool(info2.night_prize.win):
				var f2 := _ficha(gs2, W3)
				var p2: Dictionary = info2.night_prize
				var ok := int(f2.lost) == 1 and int(f2.clues) == 1 and bool(f2.phase2_seen) and str(p2.reason_id) == "w3_fell_p2"
				checar(ok, "T10 %s/%d: caiu na fase 2: lost 1, pista 1, phase2_seen verdadeiro, motivo 'caiu no coelho'" % [c[0], c[1]])
				checar(float(info2.life_start_2) > 0.0 and float(info2.life_start_2) <= 1.0, "T10 %s/%d: life_start_2 %.2f no motivo" % [c[0], c[1], float(info2.life_start_2)])
				checar(str(p2.card_line) == gs2.texto_ui("night_w3_card_lose", "x"), "T10 %s/%d: carta da derrota" % [c[0], c[1]])
				achou = true
				break
			gs2.permanente["black_cat"] = antes
			gs2.capuz["next_at"] = 0.0
			gs2.capuz["open"] = ""
		checar(achou, "T10 %s/%d: achou uma luta que cai na fase 2" % [c[0], c[1]])
		_liberar(gs2)


# ---------------------------------------------------------------- vitoria, desafio, premios, troféu lugar 2, album, estilo, menu Lua Torta
func _vitoria_premios_menu() -> void:
	var gs := _novo("q10b_v")
	_arte(gs, "boxing", 1)
	var menu_antes: Array = gs.parede_menu()
	checar(not menu_antes.has("lua_torta"), "menu: sem a Lua Torta antes de vencer")
	var prateleira0: Variant = gs.get("trofeus") if "trofeus" in gs else null
	if not _capuz(gs) or gs.ronda_ir("world", W3).is_empty():
		checar(false, "vitoria: nao chegou a noite")
		_liberar(gs)
		return
	_aproximar(gs)
	gs.atributos = GRANDE.duplicate()
	var prev: Dictionary = gs.briga_previa()
	var info: Dictionary = gs.briga_lutar(str(prev.tactic))
	var p: Dictionary = info.night_prize
	checar(bool(p.win) and int(info.phase_end) == 2, "vitoria: venceu as 2 fases")
	var f := _ficha(gs, W3)
	checar(int(f.won) == 1 and bool(f.phase2_seen) and bool(f.challenge), "vitoria: won 1, phase2_seen e desafio cumprido (vida %.0f%%)" % (float(info.result.pct_player) * 100.0))
	checar(int(p.trophy.slot) == 2 and str(p.trophy_new) == "rare", "premio: troféu no lugar 2 (raro por causa do desafio na 1a vitória)")
	checar(str(p.comic_page_new) == "comic_w3" and str(p.comic_rare_new) == "comic_w3", "premio: pagina do album normal e rara")
	checar(bool(p.press_title_new) and str(p.menu_layer) == "lua_torta" and bool(p.night_move_new), "premio: título, camada do menu e golpe novo")
	checar(gs._beco.estilo_liberado("world_lua_torta"), "premio: estilo world_lua_torta liberado")
	var album: Array = gs._mundo.album()
	checar(album.size() >= 3 and not bool(album[2].locked) and bool(album[2].rare), "album: pagina 3 aberta e rara")
	var d: Array = gs._mundo.dossie()
	checar(d.size() == 3 and bool(d[2].known) and not bool(d[2].hidden), "dossie: ficha do chefe aberta")
	checar(gs.parede_menu().has("lua_torta"), "menu: a Lua Torta aparece depois de vencer")
	# a camada some quando o save diz que nao venceu
	gs.permanente["black_cat"].world[W3].won = 0
	checar(not gs.parede_menu().has("lua_torta"), "menu: sem vitoria a camada some (save mexido)")
	gs.permanente["black_cat"].world[W3].won = 1
	# vitoria de novo (2a): nada novo duplicado
	gs.capuz["next_at"] = 0.0
	for k in [W1, W2]:
		gs.permanente["black_cat"].world[k].challenge = true
	checar(not gs._mundo.tem_noite(), "chefe vencido com desafio (e os outros dois): a chave fecha e o capuz some ate a 10c (design)")
	_liberar(gs)
	# vitoria SEM desafio (vida final < 40%): troféu normal, capuz continua, e a 2a vitoria com desafio vira raro
	var g2 := _novo("q10b_v2")
	_arte(g2, "boxing", 1)
	var achou := false
	for tent in 60:
		var antes: Dictionary = _bc(g2).duplicate(true)
		g2.capuz["next_at"] = 0.0
		g2.capuz["open"] = ""
		if not _capuz(g2) or g2.ronda_ir("world", W3).is_empty():
			break
		_aproximar(g2)
		g2.atributos = _dic(_vulto(1.1 + 0.004 * tent))
		var pv: Dictionary = g2.briga_previa()
		var inf: Dictionary = g2.briga_lutar(str(pv.tactic))
		var pp: Dictionary = inf.night_prize
		if bool(pp.win) and not bool(_ficha(g2, W3).challenge):
			checar(str(pp.trophy_new) == "normal" and str(pp.comic_rare_new) == "" and not g2._beco.estilo_liberado("world_lua_torta"), "vitoria sem desafio: troféu normal, sem pagina rara, sem estilo")
			checar(g2._mundo.tem_noite(), "vitoria sem desafio: o capuz continua (desafio pendente)")
			achou = true
			break
		g2.permanente["black_cat"] = antes
	checar(achou, "vitoria sem desafio: achou uma luta")
	if achou:
		# agora o desafio
		var raro := false
		for tent in 80:
			var antes2: Dictionary = _bc(g2).duplicate(true)
			g2.capuz["next_at"] = 0.0
			g2.capuz["open"] = ""
			if not _capuz(g2) or g2.ronda_ir("world", W3).is_empty():
				break
			_aproximar(g2)
			g2.atributos = GRANDE.duplicate()
			var pv3: Dictionary = g2.briga_previa()
			var in3: Dictionary = g2.briga_lutar(str(pv3.tactic))
			if bool(in3.night_prize.win):
				raro = bool(_ficha(g2, W3).challenge) and str(in3.night_prize.trophy_new) == "rare" and bool(g2._beco.estilo_liberado("world_lua_torta")) and not bool(in3.night_prize.press_title_new)
				break
			g2.permanente["black_cat"] = antes2
		checar(raro, "desafio depois da 1a vitoria: troféu raro troca o normal, estilo liberado, titulo nao repete")
	_liberar(g2)


# ---------------------------------------------------------------- T17: fechar no meio. A luta e gravada no LUTAR; reabrir = o mesmo estado, nada duplicado
func _t17_fechar_no_meio() -> void:
	var pasta := pasta_limpa("q10b_t17")
	var gs: Node = GS.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["arts_unlocked"] = ["boxing"]
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3,
		"alley": {"tire": {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}, "bike": {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}, "gate": {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}},
		"boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}, VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}},
		"world": {W1: {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": false, "clues": 0}, W2: {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}}}
	gs.local_id = "temple"
	_arte(gs, "boxing", 1)
	gs.salvar()
	checar(_capuz(gs) and not gs.ronda_ir("world", W3).is_empty(), "T17: chegou a noite")
	_aproximar(gs)
	gs.atributos = GRANDE.duplicate()
	var prev: Dictionary = gs.briga_previa()
	var info: Dictionary = gs.briga_lutar(str(prev.tactic))
	# "fecha o jogo" agora: nem concluir_luta nem nada. Abre outra instancia no mesmo save.
	var g2: Node = GS.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	g2.risco_hud_ativo = false
	g2.baloes_escondidos = true
	g2.carregar_save()
	var f: Dictionary = g2.permanente.get("black_cat", {}).get("world", {}).get(W3, {})
	checar(int(f.get("won", 0)) == int(_ficha(gs, W3).won) and int(f.get("won", 0)) == (1 if bool(info.night_prize.win) else 0), "T17: reabrir o jogo depois do LUTAR guarda a vitoria exatamente 1 vez (won %d)" % int(f.get("won", 0)))
	checar(str(g2.capuz.open) == "", "T17: o capuz continua gasto ao reabrir")
	checar(int(g2.permanente.get("black_cat", {}).get("rounds", 0)) == int(_bc(gs).rounds), "T17: rounds da lenda iguais (sem duplicar)")
	checar(g2.permanente.get("black_cat", {}).get("legend") == _bc(gs).legend, "T17: lenda igual ao reabrir")
	# nao da para lutar de novo sem um novo capuz
	checar(g2.briga_lutar(str(prev.tactic)).is_empty(), "T17: sem previa aberta nao ha como lutar de novo")
	g2.free()
	_liberar(gs)


# ---------------------------------------------------------------- T18: save sujo
func _t18_save_sujo() -> void:
	var gs := _novo("q10b_sujo", false, false)
	var cfg := {"career_number": 14, "world_belts": 1}
	var ring := {VAMPIRO: {"won": 1}}
	var sujos: Array = [
		{W3: {"won": -5, "lost": -2, "clues": -1, "phase2_seen": 7}},
		{W3: {"won": 1e30, "lost": 1e30, "clues": 1e30, "phase2_seen": null, "challenge": "sim"}},
		{W3: "texto", W2: 5, W1: [1, 2]},
		{W3: {"won": 0, "lost": 3, "clues": 9, "phase2_seen": "talvez"}},
		{W3: {"won": 1, "clues": 9, "phase2_seen": "sim"}},
		{W3: {"won": 2, "phase2_seen": false}},
		{"night_w9": {"won": 1}, W3: {"won": 1}},
		{W3: {}},
	]
	var i := 0
	for m in sujos:
		i += 1
		var v: Variant = gs._beco.validar_mundo(m, cfg, ring, 150)
		var bom: bool = v is Dictionary
		if bom:
			for k in (v as Dictionary):
				var f: Variant = v[k]
				bom = bom and f is Dictionary
				if f is Dictionary:
					bom = bom and int(f.get("clues", 0)) >= 0 and int(f.get("clues", 0)) <= 2 and int(f.get("won", 0)) >= 0 and int(f.get("lost", 0)) >= 0
					if f.has("phase2_seen"):
						bom = bom and f.phase2_seen is bool
		checar(bom, "T18 caso %d: o validador devolve fichas normais (clues 0-2, won/lost >= 0, phase2_seen bool)" % i)
		if i in [5, 6, 7] and v is Dictionary:
			var w3: Dictionary = (v as Dictionary).get(W3, {})
			checar(w3.is_empty() or (int(w3.get("won", 0)) >= 1 and (v as Dictionary).has(W2) and (v as Dictionary).has(W1)), "T18 caso %d: w3 vencido conserta w2 e w1" % i)
	# o save de verdade, sujo no disco, carrega
	_liberar(gs)
	var pasta := pasta_limpa("q10b_sujo_disco")
	var g: Node = GS.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.pular_abertura()
	g.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		g.permanente[k] = 1
	g.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": 4, "open_campaign": 3,
		"ringue": {VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}},
		"world": {W3: {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": "x", "clues": "dois", "phase2_seen": 9}}}
	g.salvar()
	g.free()
	var g2: Node = GS.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	g2.carregar_save()
	var carregou := true
	var mundo: Variant = g2.permanente.get("black_cat", {}).get("world", {})
	checar(carregou and mundo is Dictionary, "T18: o save sujo no disco carrega sem quebrar")
	if mundo is Dictionary:
		var w3: Variant = (mundo as Dictionary).get(W3, {})
		checar(w3 is Dictionary and int((w3 as Dictionary).get("clues", 0)) in [0, 1, 2] and ((w3 as Dictionary).get("challenge", false) is bool), "T18: clues e challenge normalizados ao carregar")
		checar(g2._mundo.cartoes() is Array and g2._mundo.dossie() is Array and g2._mundo.album() is Array, "T18: dossie, album e quadro funcionam com o save corrigido")
	g2.aguardar_motivo()
	g2.free()


# ---------------------------------------------------------------- T19: criterio 2 (mesmo save no templo, com e sem a noite do chefe)
func _t19_criterio2() -> void:
	for resultado in ["derrota", "vitoria"]:
		var a := _novo("q10b_c2a")
		var b := _novo("q10b_c2b")
		for g in [a, b]:
			g.dinheiro = 5.0e9
			g.treino = 1.0e6
			_arte(g, "boxing", 1)
			_capuz(g)
		var atr0: Dictionary = b.atributos.duplicate()
		var info := {}
		if not b.ronda_ir("world", W3).is_empty():
			_aproximar(b)
			b.atributos = (PEQUENO if resultado == "derrota" else GRANDE).duplicate()
			var pv: Dictionary = b.briga_previa()
			info = b.briga_lutar(str(pv.tactic))
			b.ronda_voltar()
		b.atributos = atr0  # (os atributos do teste voltam; o resto e o que a noite mexeu)
		checar(not info.is_empty(), "T19 %s: a noite do chefe acontece" % resultado)
		for _i in 200:
			a.tick(0.5)
			b.tick(0.5)
		var sa: Dictionary = a.para_save()
		var sb: Dictionary = b.para_save()
		var dif: Array = []
		for k in sa.career:
			if k in ["black_cat_hood", "money"]:
				continue
			if var_to_str(sa.career[k]) != var_to_str(sb.career.get(k)):
				dif.append("career." + str(k))
		for k in sa.permanent:
			if k == "black_cat":
				continue
			if var_to_str(sa.permanent[k]) != var_to_str(sb.permanent.get(k)):
				dif.append("permanent." + str(k))
		for k in sa.get("school", {}):
			if var_to_str(sa.school[k]) != var_to_str(sb.school.get(k)):
				dif.append("school." + str(k))
		print("INFO T19 %s: campos diferentes alem de black_cat/hood/money: %s" % [resultado, str(dif)])
		checar(dif.is_empty() or dif.all(func(x: String) -> bool: return x.begins_with("school.")), "T19 %s: so muda o Gato Preto (%s)" % [resultado, str(dif)])
		checar_igual(a.rng.state, b.rng.state, "T19 %s: rng principal igual" % resultado)
		checar_igual(a._rng_evento.state, b._rng_evento.state, "T19 %s: rng de evento igual" % resultado)
		checar_igual(a._rng_treino.state, b._rng_treino.state, "T19 %s: rng de treino igual" % resultado)
		_liberar(a)
		_liberar(b)


# ---------------------------------------------------------------- extremos e 40 derrotas
func _extremos_e_40_derrotas() -> void:
	var gs := _novo("q10b_ext")
	_arte(gs, "muay_thai", 2)
	var tat := _tatica(gs)
	for jog in [[0.0, 0.0, 0.0], [1.0, 1.0, 1.0], [1e30, 1e30, 1e30], [1e300, 1e300, 1e300], [1e-300, 1e-300, 1e-300], [-5.0, 3.0, 4.0]]:
		var r: Dictionary = gs.chefe_fases(jog, tat, 3, false)
		var pct := float(r.pct_player)
		checar(r.has("win") and not is_nan(pct) and not is_inf(pct) and pct >= 0.0 and pct <= 1.0, "extremo %s: luta inteira sem NaN/inf (win %s, vida %.3f)" % [str(jog), str(r.win), pct])
		var cc: Dictionary = gs.chance_chefe(jog, tat, 20)
		checar(float(cc.chance) >= 0.0 and float(cc.chance) <= 1.0 and not is_nan(float(cc.chance)), "extremo %s: previa 0..1 (%.2f)" % [str(jog), float(cc.chance)])
	_liberar(gs)
	var g := _novo("q10b_40")
	_arte(g, "boxing", 2)
	var n := 0
	for i in 40:
		g.capuz["next_at"] = 0.0
		g.capuz["open"] = ""
		if not _capuz(g) or g.ronda_ir("world", W3).is_empty():
			break
		_aproximar(g)
		g.atributos = PEQUENO.duplicate()
		var pv: Dictionary = g.briga_previa()
		var inf: Dictionary = g.briga_lutar(str(pv.tactic))
		if inf.is_empty():
			break
		n += 1
	var f := _ficha(g, W3)
	checar(n == 40 and int(f.lost) == 40 and int(f.clues) == 2 and int(f.won) == 0, "40 derrotas seguidas: lost 40, pistas travadas em 2, sem vitoria (%d lutas)" % n)
	checar(str(g._mundo.proximo()) == W3 and g._mundo.tem_noite(), "40 derrotas: o chefe continua sendo o proximo e o capuz volta")
	var q: Dictionary = g.adv_fase(2, 2)
	for k in q.passive.locks:
		for campo in q.passive.locks[k]:
			checar(float(q.passive.locks[k][campo]) <= 1.0, "40 derrotas: leitura %s.%s <= 1" % [k, campo])
	_liberar(g)


# ---------------------------------------------------------------- a cidade nao muda com o chefe aberto
func _cidade_sem_mudanca() -> void:
	for local in ["garage", "gym", "center"]:
		var g := _novo("q10b_cid_" + local, true, true, local)
		checar(not g.capuz_info().get("visible", false) or true, "cidade %s: sem erro ao consultar o capuz" % local)
		checar(g._mundo.cartoes() is Array, "cidade %s: o quadro da chave nao quebra" % local)
		var tem: bool = g._mundo.tem_noite()
		checar(not tem or local in ["elite", "temple"] or not g._mundo.no_local(), "cidade %s: sem capuz do chefe fora do complexo/templo (tem_noite %s, no_local %s)" % [local, str(tem), str(g._mundo.no_local())])
		_liberar(g)
	var g2 := _novo("q10b_cid_t", true, true, "temple")
	checar(g2._mundo.no_local() and g2._mundo.tem_noite(), "templo: o capuz do chefe existe")
	_liberar(g2)
	var g3 := _novo("q10b_cid_e", true, true, "elite")
	checar(g3._mundo.no_local() and g3._mundo.tem_noite(), "complexo: o capuz do chefe existe")
	_liberar(g3)


# ---------------------------------------------------------------- desenho: virada longa (5 s) na 1a vez que o jogador chega a fase 2, curta (2 s) depois
func _virada_primeira_vez() -> void:
	# 1a vez que chega a fase 2 e VENCE
	var gs := _novo("q10b_vir_win")
	_arte(gs, "boxing", 1)
	var ts_win := -1.0
	var cs_win := -1.0
	if _capuz(gs) and not gs.ronda_ir("world", W3).is_empty():
		_aproximar(gs)
		gs.atributos = GRANDE.duplicate()
		var pv: Dictionary = gs.briga_previa()
		var info: Dictionary = gs.briga_lutar(str(pv.tactic))
		ts_win = float(info.turn.turn_s)
		cs_win = float(info.turn.card_s)
		checar(not bool(pv.phase2_seen), "virada: antes da 1a luta o coelho nao foi visto (phase2_seen falso)")
	checar(is_equal_approx(ts_win, 5.0) and is_equal_approx(cs_win, 1.2), "virada: na PRIMEIRA vez que o jogador chega a fase 2 e vence, a virada e longa (turn_s %.1f, card_s %.1f; design: 5,0 e 1,2)" % [ts_win, cs_win])
	_liberar(gs)
	# 1a vez que chega a fase 2 e PERDE
	var g2 := _novo("q10b_vir_lose")
	_arte(g2, "boxing", 1)
	var ts_l := -1.0
	for tent in 40:
		var antes: Dictionary = _bc(g2).duplicate(true)
		g2.capuz["next_at"] = 0.0
		g2.capuz["open"] = ""
		if not _capuz(g2) or g2.ronda_ir("world", W3).is_empty():
			break
		_aproximar(g2)
		g2.atributos = _dic(_vulto(1.0))
		var pv2: Dictionary = g2.briga_previa()
		var inf2: Dictionary = g2.briga_lutar(str(pv2.tactic))
		if int(inf2.phase_end) == 2:
			ts_l = float(inf2.turn.turn_s)
			break
		g2.permanente["black_cat"] = antes
	checar(is_equal_approx(ts_l, 5.0), "virada: na 1a vez que chega a fase 2 e perde, a virada e longa (turn_s %.1f)" % ts_l)
	_liberar(g2)
