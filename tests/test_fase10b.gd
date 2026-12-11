extends "res://tests/test_base.gd"
## Fase 10b (chefe Cornélio, 2 fases na mesma luta): dados, `life0` no motor, a luta inteira com 1 semente, vida que continua, prévia honesta,
## pistas, plano B, vitória/derrota/desafio, falas, save sujo e os casos exatos do simulador. Casos de lógica de docs/fases/fase10b-design.md §12
## (os T16 de tela ficam com o QA). Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const VAMPIRO := "opp_ringue_vampiro"


func rodar_testes() -> void:
	_teste_dados()
	_teste_life0()
	_teste_luta_inteira()
	_teste_degraus_e_quadro()
	_teste_previa()
	_teste_derrotas_e_pistas()
	_teste_vitoria_e_desafio()
	_teste_plano_b_e_sem_arte()
	_teste_save_sujo()
	_teste_python_exato()
	_teste_previa_honesta()


func _novo(nome: String, w1: bool = true, w2: bool = true, local: String = "temple") -> Node:
	var gs: Node = GameStateScript.new()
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
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var mundo := {}
	if w1:
		mundo[W1] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": false, "clues": 0}
	if w2:
		mundo[W2] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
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
		if gs.capuz_info().get("clickable", false):
			return true
		gs.tick(1.0)
	return false


func _aproximar(gs: Node) -> void:
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 0
	j.vistos = 0
	j.fase = "fim"
	gs.tick(0.01)


func _tatica(gs: Node) -> String:
	return str(gs.lutas.taticas[0].id)


## Até a prévia da noite do chefe com os atributos dados (deixa a noite aberta). {} se não pôde ir.
func _ate_previa(gs: Node, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", W3).is_empty():
		return {}
	_aproximar(gs)
	gs.atributos = atributos.duplicate()
	return gs.briga_previa()


func _noite(gs: Node, atributos: Dictionary) -> Dictionary:
	if _ate_previa(gs, atributos).is_empty():
		return {}
	var info: Dictionary = gs.briga_lutar(_tatica(gs))
	gs.ronda_voltar()
	return info


## Tamanho (soma) do vulto em múltiplos do Cornélio: 35% força, 30% agilidade, 35% resistência.
func _vulto(m: float) -> Dictionary:
	var soma := (17.7e12 + 13.0e12 + 15.8e12) * m
	return {"strength": 0.35 * soma, "agility": 0.3 * soma, "endurance": 0.35 * soma}


## Repete a noite (restaurando o save) até o desfecho pedido: "p1" (caiu na fase 1), "p2" (caiu na 2) ou "win". {} se não saiu.
func _ate_desfecho(gs: Node, atributos: Dictionary, quer: String) -> Dictionary:
	for _i in 60:
		var antes: Dictionary = _bc(gs).duplicate(true)
		var info := _noite(gs, atributos)
		if info.is_empty():
			return {}
		var p: Dictionary = info.night_prize
		var fim := int(info.phase_end)
		if (quer == "win" and bool(p.win)) or (quer == "p1" and not bool(p.win) and fim == 1) or (quer == "p2" and not bool(p.win) and fim == 2):
			return info
		gs.permanente["black_cat"] = antes
		gs.capuz["next_at"] = 0.0
	return {}


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("r10b_dados")
	var f: Dictionary = gs._mundo.lutador(W3)
	checar(not f.is_empty() and not bool(f.hidden), "T0: o Cornélio está ligado (hidden falso)")
	checar(gs._mundo.chefe_id() == W3 and gs._mundo.duas_fases(W3) and not gs._mundo.duas_fases(W2), "T0: só o Cornélio luta em 2 fases")
	var p1: Dictionary = gs._mundo.adv_fase(1, 0)
	var p2: Dictionary = gs._mundo.adv_fase(2, 0)
	checar(absf(float(p1.strength) - 10.5e12) < 1.0 and absf(float(p1.agility) - 17.5e12) < 1.0 and absf(float(p1.endurance) - 7.0e12) < 1.0, "fase 1: Magno 10,5T / 17,5T / 7T")
	checar(absf(float(p2.strength) - 17.7e12) < 1.0 and absf(float(p2.agility) - 13.0e12) < 1.0 and absf(float(p2.endurance) - 15.8e12) < 1.0, "fase 2: Cornélio 17,7T / 13T / 15,8T")
	checar(str(p1.passive.id) == "adv_sumico" and p1.passive.has("locks"), "fase 1: a passiva do Magno da 10a (do night_w1)")
	checar(str(p2.passive.id) == "adv_ja_vi" and not p2.passive.has("locks") and not p2.passive.has("read"), "fase 2: sem arte a leitura não trava nada")
	checar(f.between.carry_life == true and float(f.between.heal) == 0.0 and float(f.between.turn_s) == 5.0, "between: a vida continua, respiro 0, virada 5 s")
	checar(str(f.challenge.type) == "clean_win" and absf(float(f.challenge.min_life) - 0.4) < 1e-9, "desafio: 2 fases com 40% da vida")
	checar(str(f.style.id) == "world_lua_torta" and str(f.trophy.id) == "cartola_lua" and int(f.trophy.slot) == 2, "estilo e troféu do chefe")
	checar(str(f.menu_layer) == "lua_torta" and str(f.press_title) == "press_title_world" and str(f.night_move.id) == "o_lencol", "camada do menu, título e golpe da noite")
	checar(float(f.phase1.agility) > float(f.phase1.strength) and str(f.phase1.passive_from) == W1, "phase1 lida (Magno rápido, passive_from night_w1)")
	checar(gs._mundo.album().size() == 3 and str(gs._mundo.album()[2].id) == "comic_w3" and bool(gs._mundo.album()[2].locked), "álbum: 3ª página trancada")
	_liberar(gs)


# ---------------------------------------------------------------- T6: life0 não muda as lutas de hoje
func _teste_life0() -> void:
	var gs := _novo("r10b_life0")
	var gym := GymData.carregar()
	var jog := [3.0e13, 2.5e13, 3.2e13]
	var adv_com: Array = [2.0e13, 2.0e13, 2.0e13, gs._mundo.adv_fase(1, 0).passive]
	var adv_sem: Array = [2.0e13, 2.0e13, 2.0e13]
	var iguais := 0
	var total := 0
	var artes: Array = [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	for ap in artes:
		var m := Luta.new(gs.lutas)
		if str(ap[0]) != "":
			m.passiva = gym.arte(str(ap[0])).get("passive" if int(ap[1]) == 1 else "passive_2").duplicate(true)
		for adv in [adv_com, adv_sem]:
			for t in gs.lutas.taticas:
				var cen := m.preparar(jog, adv, str(t.id))
				var cen1 := cen.duplicate()
				cen1["life0"] = 1.0
				for s in [1, 2, 3, 7, 40]:
					var r1 := RandomNumberGenerator.new()
					r1.seed = s
					var r2 := RandomNumberGenerator.new()
					r2.seed = s
					total += 1
					if m.rodar(cen, r1, PackedFloat64Array(), true) == m.rodar(cen1, r2, PackedFloat64Array(), true):
						iguais += 1
	checar_igual(iguais, total, "T6: life0 = 1,0 dá a luta idêntica à sem life0 (%d lutas, os 6 laços, com e sem passiva dele)" % total)
	# life0 < 1 de fato começa com menos vida: pct_player nunca passa dele
	var m2 := Luta.new(gs.lutas)
	m2.passiva = gym.arte("boxing").get("passive").duplicate(true)
	var cen2 := m2.preparar(jog, adv_com, str(gs.lutas.taticas[0].id))
	cen2["life0"] = 0.5
	var rr := RandomNumberGenerator.new()
	rr.seed = 5
	var res := m2.rodar(cen2, rr, PackedFloat64Array(), false)
	checar(float(res.pct_player) <= 0.5 + 1e-9, "life0 0,5: o jogador termina com no máximo 50%% da vida (%.2f)" % float(res.pct_player))
	_liberar(gs)


# ---------------------------------------------------------------- T5, T7: luta inteira
func _teste_luta_inteira() -> void:
	var gs := _novo("r10b_inteira")
	var gym := GymData.carregar()
	gs.motor.passiva = gym.arte("boxing").get("passive").duplicate(true)
	var jog: Array = [_vulto(1.3).strength, _vulto(1.3).agility, _vulto(1.3).endurance]
	var tat := str(gs.lutas.taticas[0].id)
	var a: Dictionary = gs.chefe_fases(jog, tat, 77, true)
	var b: Dictionary = gs.chefe_fases(jog, tat, 77, true)
	checar(a.phase_end == b.phase_end and a.life_start_2 == b.life_start_2 and a.pct_player == b.pct_player and a.win == b.win
		and a.phases[0].events.size() == b.phases[0].events.size(), "T5: a mesma semente dá a mesma luta inteira")
	var algum2 := false
	var vida_ok := true
	var heal_ok := true
	var cheia_ok := true
	for s in range(1, 40):
		var r: Dictionary = gs.chefe_fases(jog, tat, s)
		if int(r.phase_end) == 2:
			algum2 = true
			vida_ok = vida_ok and absf(float(r.life_start_2) - float(r.phases[0].pct_player)) < 1e-9
			if bool(r.win):
				vida_ok = vida_ok and float(r.pct_player) <= float(r.life_start_2) + 1e-9
			var h: Dictionary = gs.chefe_fases(jog, tat, s, false, {"heal": 0.15})
			heal_ok = heal_ok and absf(float(h.life_start_2) - minf(1.0, float(r.phases[0].pct_player) + 0.15)) < 1e-9
			var c: Dictionary = gs.chefe_fases(jog, tat, s, false, {"carry": false})
			cheia_ok = cheia_ok and float(c.life_start_2) == 1.0
		else:
			vida_ok = vida_ok and float(r.life_start_2) == 0.0 and r.phases.size() == 1
	checar(algum2, "T7: há lutas que chegam à fase 2")
	checar(vida_ok, "T7: a fase 2 começa com a vida em que a 1 acabou (e não termina acima dela)")
	checar(heal_ok, "T7: heal 0,15 sobe a vida da virada (teto 1)")
	checar(cheia_ok, "T7: carry_life falso começa a fase 2 com a vida cheia")
	# 1 semente decide as 2 fases: a fase 2 continua o sorteio da 1 (rng único) e não repete o da fase 1
	var rng := RandomNumberGenerator.new()
	var m1: Luta = gs.motor
	var a1: Array = gs._beco._array(gs._mundo.adv_fase(1, 0))
	var a2: Array = gs._beco._array(gs._mundo.adv_fase(2, 0))
	rng.seed = 9
	var x: Dictionary = gs._mundo.luta_inteira(m1, m1, m1.preparar(jog, a1, tat), m1.preparar(jog, a2, tat), rng, true, 0.0, false)
	var y: Dictionary = gs.chefe_fases(jog, tat, 9)
	checar(x.win == y.win and x.phase_end == y.phase_end and x.pct_player == y.pct_player, "T5: chefe_fases = luta_inteira com a mesma semente")
	# o muito forte vence as 2 fases com vida quase cheia
	var forte: Dictionary = gs.chefe_fases([1.0e15, 1.0e15, 1.0e15], tat, 3)
	checar(bool(forte.win) and int(forte.phase_end) == 2 and float(forte.pct_player) > 0.9, "jogador enorme vence as 2 fases")
	var fraco: Dictionary = gs.chefe_fases([1.0, 1.0, 1.0], tat, 3)
	checar(not bool(fraco.win) and int(fraco.phase_end) == 1, "jogador minúsculo cai na fase 1")
	_liberar(gs)


# ---------------------------------------------------------------- T1, T2: degraus e quadro
func _teste_degraus_e_quadro() -> void:
	var sem := _novo("r10b_sem_w2", true, false)
	checar(sem._mundo.proximo() == W2 and not sem._mundo.pode_ir(W3), "T1: sem vencer o w2 o chefe não tem IR")
	var chave: Array = sem._mundo.chave()
	checar(chave.size() == 3 and str(chave[2].id) == W3 and str(chave[2].state) == "next", "T1: o 3º degrau aparece como 'a seguir', sem luta")
	_liberar(sem)
	var gs := _novo("r10b_degrau3")
	checar(gs._mundo.proximo() == W3 and gs._mundo.pode_ir(W3) and gs._mundo.degrau() == 3, "T2: w1 e w2 vencidos: o chefe é o próximo (degrau 3)")
	checar(gs._mundo.tem_noite(), "T2: o capuz volta no templo enquanto o chefe está por vencer")
	var cartoes: Array = gs._mundo.cartoes()
	checar(not cartoes.is_empty() and str(cartoes[0].fighter) == W3 and str(cartoes[0].steps_text).find("3") >= 0, "T2: cartão do chefe no quadro (DEGRAU 3)")
	checar(not bool(cartoes[0].get("known", true)), "T2: o nome só aparece depois de vencer")
	var d: Array = gs._mundo.dossie()
	checar(d.size() == 3 and str(d[2].fighter) == W3 and not bool(d[2].hidden) and not bool(d[2].known), "Dossiê: ficha do chefe sem nome antes de vencer")
	_liberar(gs)


# ---------------------------------------------------------------- T2, T3: prévia
func _teste_previa() -> void:
	var gs := _novo("r10b_previa")
	var pv := _ate_previa(gs, _vulto(1.2))
	checar(not pv.is_empty(), "T2: chegou à prévia")
	checar(int(pv.phases) == 2 and str(pv.two_phases_line) != "" and bool(pv.show_percent), "T2: a prévia diz 2 FASES e mostra 1 número")
	checar(not bool(pv.phase2_seen) and str(pv.phase_line) == gs.texto_ui("world_boss_phase2_hidden", "FASE 2: ???"), "T2: antes de ver o coelho: FASE 2: ???")
	checar(str(pv.carry_line) != "", "T2: a linha da vida que continua")
	var tat := str(pv.tactic)
	var cc: Dictionary = gs.chance_chefe(gs._luta._atributos_cru(), tat, 200)
	checar(int(pv.percent) == gs._textos._porcentagem(float(cc.chance)), "T2: o número da prévia = a luta inteira de 200 sementes (%d%%)" % int(pv.percent))
	gs.ronda_concluir()
	gs.ronda_voltar()
	_liberar(gs)
	# T3: depois de ver o coelho
	var g2 := _novo("r10b_previa_vista")
	g2.permanente["black_cat"].world[W3] = {"won": 0, "lost": 1, "first_win_campaign": 0, "challenge": false, "clues": 1, "phase2_seen": true}
	var p2 := _ate_previa(g2, _vulto(1.3))
	checar(bool(p2.phase2_seen), "T3: phase2_seen vindo do save")
	var a := int(p2.phase1_chance)
	var b := int(p2.phase2_chance)
	checar(str(p2.phase_line) == g2.preencher(g2.texto_ui("world_boss_phase_line", ""), {"a": a, "b": b}), "T3: FASE 1: x%% · FASE 2: y%% (%d / %d)" % [a, b])
	var tot := float(int(p2.percent))
	checar(absf(float(a) * float(b) / 100.0 - tot) <= 2.0, "T3: x · y ≈ total (%d x %d / 100 = %.1f, total %d)" % [a, b, float(a) * float(b) / 100.0, int(tot)])
	checar(int(p2.clues) == 1 and str(p2.clue_effect_line) != "", "T3: a pista aparece na prévia")
	_liberar(g2)


# ---------------------------------------------------------------- T9, T10, T11
func _teste_derrotas_e_pistas() -> void:
	var gs := _novo("r10b_derrota")
	var info := _ate_desfecho(gs, PEQUENO, "p1")
	checar(not info.is_empty(), "T9: perdeu na fase 1")
	if not info.is_empty():
		var f := _ficha(gs, W3)
		checar(int(f.lost) == 1 and int(f.get("clues", 0)) == 1 and not bool(f.get("phase2_seen", false)), "T9: lost +1, pista +1, phase2_seen não muda")
		checar(info.phases == 2 and int(info.phase_end) == 1 and float(info.life_start_2) == 0.0 and (info.phase_infos as Array).size() == 1, "T9: a luta diz que acabou na fase 1")
		var p: Dictionary = info.night_prize
		checar(str(p.card_line) == gs.texto_ui("night_w3_card_not_yet", "") and str(p.reason_id) == "w3_fell_p1" and bool(p.revenge), "T9: carta 'ainda não.' e motivo da fase 1")
		checar(gs.capuz.open == "" and float(gs.capuz.next_at) > 0.0, "T9: o capuz foi gasto")
	_liberar(gs)
	# T10: perder na fase 2 (tamanho ×1,0: chega à 2 em geral e cai)
	var g2 := _novo("r10b_derrota2")
	var i2 := _ate_desfecho(g2, _vulto(1.0), "p2")
	checar(not i2.is_empty(), "T10: perdeu na fase 2")
	if not i2.is_empty():
		var f2 := _ficha(g2, W3)
		checar(int(f2.lost) == 1 and int(f2.clues) == 1 and bool(f2.phase2_seen), "T10: lost +1, pista +1, phase2_seen verdadeiro")
		var p2: Dictionary = i2.night_prize
		checar(int(p2.phase_end) == 2 and str(p2.reason_id) == "w3_fell_p2" and str(p2.reason_line).find("%") >= 0, "T10: motivo 'caiu no coelho' com a vida do começo da fase 2")
		checar(str(p2.card_line) == g2.texto_ui("night_w3_card_lose", ""), "T10: carta da derrota da fase 2")
		checar(str(p2.ally_id) == "loss_3", "T10: o Capivarão fala a derrota do chefe")
		checar(g2._mundo.fala_pendente() == "w3_seen" or g2._mundo.fala_pendente() != "", "T10: o Capivarão tem fala devida (viu o coelho)")
	# T11: 3 derrotas: pistas 2 (não passa); a leitura +0,4 e agilidade x0,7
	g2.permanente["black_cat"].world[W3] = {"won": 0, "lost": 5, "first_win_campaign": 0, "challenge": false, "clues": 2, "phase2_seen": true}
	var gym := GymData.carregar()
	g2.motor.passiva = gym.arte("boxing").get("passive").duplicate(true)
	checar(g2._mundo.pistas(W3) == 2, "T11: pistas 2")
	g2.permanente["black_cat"].world[W3].clues = 9
	checar(g2._mundo.pistas(W3) == 2, "T11: pistas 9 no save = 2 (teto)")
	var q: Dictionary = g2.adv_fase(2, 2)
	var l: Dictionary = q.passive.locks.fast_hands
	checar(absf(float(l.ko_per_streak) - 0.65) < 1e-9 and absf(float(l.damage_mult) - 0.98) < 1e-9, "T11: leitura +0,4 em todos os campos (ko 0,65; dano 0,98)")
	checar(absf(float(q.agility) - 13.0e12 * 0.7) < 1.0, "T11: agilidade x0,7 com 2 pistas")
	var q3: Dictionary = g2.adv_fase(2, 5)
	checar(float(q3.passive.locks.fast_hands.damage_mult) <= 1.0, "T11: teto 1 na leitura")
	var m1a: Dictionary = g2.adv_fase(1, 0)
	var m1b: Dictionary = g2.adv_fase(1, 2)
	checar(m1a.agility == m1b.agility and m1a.passive == m1b.passive, "T11: o Magno da fase 1 não muda com as pistas")
	_liberar(g2)


# ---------------------------------------------------------------- T12, T13
func _teste_vitoria_e_desafio() -> void:
	var gs := _novo("r10b_vitoria")
	var info := _ate_desfecho(gs, GRANDE, "win")
	checar(not info.is_empty(), "T12: venceu as 2 fases")
	if not info.is_empty():
		var p: Dictionary = info.night_prize
		var f := _ficha(gs, W3)
		checar(int(f.won) == 1 and bool(f.phase2_seen), "T12: won 1 e phase2_seen verdadeiro")
		checar(bool(p.dossier_new) and bool(p.key_advanced) and str(p.comic_page_new) == "comic_w3", "T12: ficha no Dossiê e página comic_w3")
		checar(int(p.trophy.slot) == 2 and str(p.trophy.id) == "cartola_lua" and str(p.trophy_new) != "", "T12: troféu no lugar 2")
		checar(bool(p.press_title_new) and str(p.menu_layer) == "lua_torta" and bool(p.night_move_new) and str(p.night_move.id) == "o_lencol", "T12: título, camada do menu e golpe O LENÇOL")
		checar(bool(p.phase2_seen_new) and int(p.phase_end) == 2, "T12: viu o coelho agora")
		checar(absf(float(info.turn.turn_s) - 5.0) < 1e-9 and absf(float(info.turn.card_s) - 1.2) < 1e-9 and not bool(info.phase2_seen),
			"B2: na 1ª vitória (coelho nunca visto) a virada é a longa: 5 s e carta 1,2 s")
		# T13: desafio (vida final >= 40%)
		checar(bool(f.challenge) and str(p.trophy_new) == "rare" and str(p.comic_rare_new) == "comic_w3", "T13: vitória limpa = desafio: troféu raro e página rara")
		checar(gs._beco.estilo_liberado("world_lua_torta"), "T13: estilo world_lua_torta liberado para o próximo discípulo")
		for k in [W1, W2]:
			gs.permanente["black_cat"].world[k].challenge = true
		checar(not gs._mundo.tem_noite(), "T12: chefe vencido com desafio cumprido: o capuz some até a 10c")
		checar(not gs._mundo.dossie()[2].hidden and gs._mundo.dossie()[2].known, "Dossiê: a ficha do chefe abre")
		checar(gs._mundo.album()[2].rare == true and not bool(gs._mundo.album()[2].locked), "álbum: página 3 aberta e rara")
	_liberar(gs)
	# B2: com o coelho já visto antes da luta, a virada é a curta
	var gv := _novo("r10b_virada_curta")
	gv.permanente["black_cat"].world[W3] = {"won": 0, "lost": 1, "first_win_campaign": 0, "challenge": false, "clues": 1, "phase2_seen": true}
	var iv := _ate_desfecho(gv, GRANDE, "win")
	checar(not iv.is_empty() and absf(float(iv.turn.turn_s) - 2.0) < 1e-9 and absf(float(iv.turn.card_s) - 0.6) < 1e-9 and bool(iv.phase2_seen),
		"B2: coelho já visto antes: virada curta (2 s, carta 0,6 s)")
	var pe: Dictionary = gv._mundo.extras(gv._beco.alvo(W3))
	checar(absf(float(pe.turn.turn_s) - 2.0) < 1e-9, "B2: extras() depois da vitória gravada também dá a curta (já visto)")
	_liberar(gv)
	# vitória sem desafio: tem_noite verdadeiro (desafio pendente)
	var g2 := _novo("r10b_vitoria2")
	for k in [W1, W2]:
		g2.permanente["black_cat"].world[k].challenge = true
	g2.permanente["black_cat"].world[W3] = {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": false, "clues": 0, "phase2_seen": true}
	checar(g2._mundo.tem_noite(), "T12: vencido sem desafio: o capuz continua (desafio pendente)")
	var c: Array = g2._mundo.cartoes().filter(func(x: Dictionary) -> bool: return not bool(x.get("final", false)))  # 10c1: o cartão final vem à parte
	checar(c.size() == 1 and bool(c[0].challenge_only), "T12: cartão DESAFIO do chefe")
	_liberar(g2)
	# o critério do desafio: vida final >= 0,4 e a conta da prévia concorda
	var g3 := _novo("r10b_desafio")
	var b: Dictionary = g3._beco.alvo(W3)
	checar(g3._beco._cumpriu(b, {"win": true, "pct_player": 0.4}, "seen") and not g3._beco._cumpriu(b, {"win": true, "pct_player": 0.39}, "seen")
		and not g3._beco._cumpriu(b, {"win": false, "pct_player": 0.9}, "seen"), "T13: clean_win com 40% de vida")
	_liberar(g3)


# ---------------------------------------------------------------- T14, T15
func _teste_plano_b_e_sem_arte() -> void:
	var gs := _novo("r10b_planob")
	var gym := GymData.carregar()
	var tat := str(gs.lutas.taticas[0].id)
	# T15: sem arte, a leitura não trava nada e a luta é a do motor sem arte nas 2 fases
	var a2: Array = gs._beco._array(gs._mundo.adv_fase(2, 2))
	checar(a2.size() == 4 and not (a2[3] as Dictionary).has("locks"), "T15: sem arte, leitura sem locks (mesmo com pistas)")
	var jog: Array = [3.0e13, 3.0e13, 3.0e13]
	var r: Dictionary = gs.chefe_fases(jog, tat, 11, true)
	var m := Luta.new(gs.lutas)
	var a1: Array = gs._beco._array(gs._mundo.adv_fase(1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var r1 := m.rodar(m.preparar(jog, a1, tat), rng, PackedFloat64Array(), true)
	checar(r1.events.size() == r.phases[0].events.size() and r1.win == r.phases[0].win, "T15: a fase 1 sem arte é a do motor sem arte")
	# T14: com 2ª arte
	gs.motor.passiva = gym.arte("boxing").get("passive").duplicate(true)
	gs.segunda_arte = "muay_thai"
	gs.motor_b = Luta.new(gs.lutas)
	gs.motor_b.passiva = gym.arte("muay_thai").get("passive").duplicate(true)
	var x1: Array = gs._beco._array(gs._mundo.adv_fase(1))
	var x2: Array = gs._beco._array(gs._mundo.adv_fase(2))
	checar(not gs._linhagem.usa_b(x1), "T14: o Magno trava os 6 jeitos: o plano B nunca entra na fase 1")
	checar(gs._linhagem.usa_b(x2), "T14: o coelho lê só o jeito principal: o plano B escapa dele")
	var viu_b := false
	var fase1_b := false
	for s in range(1, 60):
		var rr: Dictionary = gs.chefe_fases([17.5e12, 15.0e12, 17.5e12], tat, s)
		fase1_b = fase1_b or bool(rr.plan_b_1)
		viu_b = viu_b or bool(rr.plan_b_2)
	checar(not fase1_b, "T14: a fase 1 nunca usa o plano B")
	checar(viu_b, "T14: a fase 2 usa o plano B quando a chance dele é maior")
	var jj := [17.5e12, 15.0e12, 17.5e12]
	var info: Dictionary = gs._mundo.chefe_fases(jj, tat, 5, true)
	checar(info.motors[1] == gs._linhagem.motor_para(x2, tat, jj), "T14: o motor da fase 2 é o do `motor_para` (vida cheia)")
	_liberar(gs)


# ---------------------------------------------------------------- T18: save sujo
func _teste_save_sujo() -> void:
	var gs := _novo("r10b_sujo", false, false)
	var mundo := {W3: {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": false, "clues": 9, "phase2_seen": "sim"}}
	var v: Dictionary = gs._beco.validar_mundo(mundo, {"career_number": 14, "world_belts": 1}, {VAMPIRO: {"won": 1}}, 150)
	checar(v.has(W3) and int(v[W3].clues) == 2, "T18: clues 9 = 2")
	checar(bool(v[W3].get("phase2_seen", false)), "T18: vencido = phase2_seen verdadeiro mesmo com texto no save")
	checar(v.has(W2) and int(v[W2].won) == 1 and v.has(W1) and int(v[W1].won) == 1, "T18: w3 vencido sem w2: conserta w2 e w1 (degrau nunca volta)")
	var v2: Dictionary = gs._beco.validar_mundo({W3: {"won": 0, "lost": 2, "clues": 1, "phase2_seen": "talvez"}}, {"career_number": 14, "world_belts": 1}, {VAMPIRO: {"won": 1}}, 150)
	checar(v2.has(W3) and not v2[W3].has("phase2_seen"), "T18: phase2_seen texto (sem vitória) = falso, não gravado")
	var v3: Dictionary = gs._beco.validar_mundo({W3: {"won": 0, "lost": 2, "clues": 1, "phase2_seen": true}}, {"career_number": 14, "world_belts": 1}, {VAMPIRO: {"won": 1}}, 150)
	checar(bool(v3[W3].get("phase2_seen", false)), "T18: phase2_seen verdadeiro é mantido")
	_liberar(gs)
	# o save de quem não tem nada do chefe não ganha campo novo
	var g2 := _novo("r10b_limpo")
	var f: Dictionary = g2._beco._ficha(W2)
	checar(not f.has("phase2_seen"), "w1/w2: ficha sem campo novo")
	_liberar(g2)


# ---------------------------------------------------------------- T4: casos exatos do simulador
func _iguais(a: Variant, b: Variant) -> bool:
	if a is Dictionary and b is Dictionary:
		for k in a:
			if str(k) != "_doc" and (not b.has(k) or not _iguais(a[k], b[k])):
				return false
		return true
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 1e-9
	return a == b


func _teste_python_exato() -> void:
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase10b_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase10b_casos.json existe")
		return
	var gs := _novo("r10b_casos")
	var gym := GymData.carregar()
	var casos: Array = cj.casos
	var heal := float(cj.heal)
	var ml := float(cj.min_life)
	var ok_adv := 0
	var ok_tot := 0
	var ok_f1 := 0
	var ok_ch := 0
	var soma := 0.0
	var primeira := ""
	var rng := RandomNumberGenerator.new()
	for c in casos:
		var m := Luta.new(gs.lutas)
		if str(c.art) != "":
			m.passiva = gym.arte(str(c.art)).get("passive" if int(c.passive) == 1 else "passive_2").duplicate(true)
		gs.motor.passiva = m.passiva
		var q1: Dictionary = gs._mundo.adv_fase(1, 0)
		var q2: Dictionary = gs._mundo.adv_fase(2, int(c.clues))
		var bom: bool = absf(float(q1.strength) - float(c.phase1_opp[0])) < 1.0 and absf(float(q1.agility) - float(c.phase1_opp[1])) < 1.0 \
			and absf(float(q1.endurance) - float(c.phase1_opp[2])) < 1.0 and absf(float(q2.strength) - float(c.phase2_opp[0])) < 1.0 \
			and absf(float(q2.agility) - float(c.phase2_opp[1])) < 1.0 and absf(float(q2.endurance) - float(c.phase2_opp[2])) < 1.0 \
			and _iguais(c.phase1_passive, q1.passive) and _iguais(c.phase2_passive, q2.passive) and (c.phase2_passive.has("locks") == q2.passive.has("locks"))
		if bom:
			ok_adv += 1
		var a1: Array = [c.phase1_opp[0], c.phase1_opp[1], c.phase1_opp[2], c.phase1_passive]
		var a2: Array = [c.phase2_opp[0], c.phase2_opp[1], c.phase2_opp[2], c.phase2_passive]
		var tat := str(c.tactic)
		var c1 := m.preparar(c.player, a1, tat)
		var c2 := m.preparar(c.player, a2, tat)
		var w := 0
		var w1 := 0
		var cw := 0
		for s in range(1, 201):
			rng.seed = s
			var r: Dictionary = gs._mundo.luta_inteira(m, m, c1, c2, rng, str(c.mode) == "continua", heal, false)
			if int(r.phase_end) == 2:
				w1 += 1
			if bool(r.win):
				w += 1
				if float(r.pct_player) >= ml - 1e-9:
					cw += 1
		var d1 := absf(float(w) / 200.0 - float(c.chance_200))
		soma += d1
		if d1 <= 0.15:
			ok_tot += 1
		elif primeira == "":
			primeira = "%s %d/%d %s %s %d pistas: %.2f" % [str(c.art), int(c.passive), int(c.clues), tat, str(c.mode), int(c.clues), d1]
		if absf(float(w1) / 200.0 - float(c.phase1_200)) <= 0.15:
			ok_f1 += 1
		if absf(float(cw) / 200.0 - float(c.challenge_200)) <= 0.15:
			ok_ch += 1
	gs.motor.passiva = {}
	checar_igual(ok_adv, casos.size(), "T4: atributos e passiva de cada fase (GDScript) = os do simulador nos %d casos" % casos.size())
	checar_igual(ok_tot, casos.size(), "T4: chance_200 a no máximo 15 pontos em cada caso%s" % ["" if primeira == "" else " (1a falha: " + primeira + ")"])
	checar_igual(ok_f1, casos.size(), "T4: phase1_200 a no máximo 15 pontos em cada caso")
	checar_igual(ok_ch, casos.size(), "T4: challenge_200 a no máximo 15 pontos em cada caso")
	checar(casos.size() >= 300, "T4: pelo menos 300 casos (%d)" % casos.size())
	checar(soma / casos.size() <= 0.04, "T4: chance média bate (%.4f)" % [soma / casos.size()])
	_liberar(gs)


# ---------------------------------------------------------------- T8: prévia honesta (luta real x prévia)
func _teste_previa_honesta() -> void:
	var gs := _novo("r10b_honesta")
	var gym := GymData.carregar()
	var soma := 46.5e12 * 0.0
	var alvo2: Dictionary = gs._mundo.adv_fase(2, 0)
	soma = float(alvo2.strength) + float(alvo2.agility) + float(alvo2.endurance)
	var tat := str(gs.lutas.taticas[0].id)
	for ap in [["boxing", 1], ["bjj", 1], ["muay_thai", 2]]:
		gs.motor.passiva = gym.arte(str(ap[0])).get("passive" if int(ap[1]) == 1 else "passive_2").duplicate(true)
		var jog: Array = [0.35 * soma * 1.07, 0.3 * soma * 1.07, 0.35 * soma * 1.07]
		var prev: float = gs.chance_chefe(jog, tat, 1000).chance
		var vit := 0
		for s in range(9000, 10000):
			vit += 1 if bool(gs.chefe_fases(jog, tat, s).win) else 0
		checar(absf(prev - vit / 1000.0) <= 0.05, "T8: prévia %.1f%% x real %.1f%% (%s)" % [prev * 100.0, vit / 10.0, str(ap[0])])
	gs.motor.passiva = {}
	_liberar(gs)
