extends "res://tests/test_base.gd"
## Fase 10c1 (O Visitante, passiva BORRACHA): dados, destrave (Cornélio vencido + 1 campanha), guarda do 1º round e trava dos jeitos de agarrar
## (nada novo no motor), pistas, prévia de 500 sementes, plano B, desafio (VENÇA COM METADE DA VIDA), prêmios, eventos de registro
## (BOING!/ESCORREGOU!, 1 aviso por vez), save sujo e os 189 casos do simulador. Casos de lógica de docs/fases/fase10c1-design.md §15 (os de
## tela ficam com o QA). Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const FIM := "night_final"
const VAMPIRO := "opp_ringue_vampiro"
const ARTES := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
const GRAB := ["submission", "top_control", "thai_clinch"]  # os jeitos de agarrar (ESCORREGOU!)


func rodar_testes() -> void:
	_teste_dados()
	_teste_hidden()
	_teste_destrave()
	_teste_guarda_e_travas()
	_teste_pistas_numeros()
	_teste_sinais()
	_teste_plano_b()
	_teste_derrotas_e_pistas()
	_teste_vitoria_e_desafio()
	_teste_save_sujo()
	_teste_menu()
	_teste_python_exato()
	_teste_previa_honesta()
	_teste_sons()


## `w3`: campanha da 1ª vitória do Cornélio (0 = não vencido). Campanha atual = 14.
func _novo(nome: String, w3_campanha: int = 12, local: String = "temple") -> Node:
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
	for k in [W1, W2]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}  # desafios feitos: só o final puxa o capuz
	if w3_campanha > 0:
		mundo[W3] = {"won": 1, "lost": 0, "first_win_campaign": w3_campanha, "challenge": true, "clues": 0, "phase2_seen": true}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3,
		"alley": alley, "boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false},
			VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}}, "world": mundo}
	gs.permanente["black_cat"]["world_seen"] = ["unlock", "first", "win_1", "win_2", "win_3", "boss_clue", "w3_seen", "clue_" + W1, "clue_" + W2, "clue_" + W3]  # falas da chave já ditas
	gs.local_id = local
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _bc(gs: Node) -> Dictionary:
	return gs.permanente.get("black_cat", {})


func _ficha(gs: Node) -> Dictionary:
	return _bc(gs).get("world", {}).get(FIM, {})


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


func _passiva(gym: GymData, art: String, n: int) -> Dictionary:
	return {} if art == "" else gym.arte(art).get("passive" if n == 1 else "passive_2").duplicate(true)


## Atributos em múltiplos do ponto de calibre (84T): 36% força, 30% agilidade, 34% resistência.
func _vet(soma_t: float) -> Dictionary:
	var soma := soma_t * 1.0e12
	return {"strength": 0.36 * soma, "agility": 0.30 * soma, "endurance": 0.34 * soma}


func _arr(d: Dictionary) -> Array:
	return [float(d.strength), float(d.agility), float(d.endurance)]


## Até a prévia da noite do Visitante. {} se não pôde ir.
func _ate_previa(gs: Node, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", FIM).is_empty():
		return {}
	_aproximar(gs)
	gs.atributos = atributos.duplicate()
	return gs.briga_previa()


func _noite(gs: Node, atributos: Dictionary, tatica: String = "") -> Dictionary:
	if _ate_previa(gs, atributos).is_empty():
		return {}
	var info: Dictionary = gs.briga_lutar(tatica if tatica != "" else _tatica(gs))
	gs.ronda_voltar()
	return info


## Repete a noite (restaurando o save) até o desfecho pedido: "win", "lose", "win_ch" (venceu e fez o desafio) ou "win_sem".
func _ate_desfecho(gs: Node, atributos: Dictionary, quer: String, tatica: String = "") -> Dictionary:
	for _i in 120:
		var antes: Dictionary = _bc(gs).duplicate(true)
		var info := _noite(gs, atributos, tatica)
		if info.is_empty():
			return {}
		var p: Dictionary = info.night_prize
		var venceu := bool(p.win)
		if (quer == "win" and venceu) or (quer == "lose" and not venceu) or (quer == "win_ch" and venceu and bool(p.challenge_done)) \
				or (quer == "win_sem" and venceu and not bool(p.challenge_done)):
			return info
		gs.permanente["black_cat"] = antes
		gs.capuz["next_at"] = 0.0
	return {}


func _perto(a: float, b: float) -> bool:
	return absf(a - b) < 1e-9


func _fases(gs: Node, art: String, n: int, jog: Array, tatica: String, pistas_n: int, seeds: int, base: int = 1) -> Array:
	var gym := GymData.carregar()
	var m := Luta.new(gs.lutas)
	m.passiva = _passiva(gym, art, n)
	var adv: Array = gs._final.adv_final(pistas_n)
	var cen := m.preparar(jog, adv, tatica)
	var rng := RandomNumberGenerator.new()
	var r: Array = []
	for s in range(base, base + seeds):
		rng.seed = s
		r.append(m.rodar(cen, rng, PackedFloat64Array(), true))
	return r


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("r10c1_dados")
	var f: Dictionary = gs._final.lutador()
	checar(not f.is_empty() and not bool(f.hidden) and str(f.id) == FIM, "T0: o Visitante está ligado (hidden falso)")
	checar(gs._mundo.lutadores().size() == 3 and gs._mundo.e_mundo(FIM), "T0: fora de `fighters` (3 degraus), mas luta como lutador da chave")
	checar(absf(float(f.strength) - 27.2e12) < 1.0 and absf(float(f.agility) - 23.8e12) < 1.0 and absf(float(f.endurance) - 34.0e12) < 1.0, "27,2T / 23,8T / 34T (85T)")
	checar(str(f.passive.id) == "adv_borracha" and f.passive.has("guard") and f.passive.has("locks") and not f.passive.has("tide"), "passiva adv_borracha: guarda + travas (nenhuma peça nova)")
	checar(int(f.passive.guard.rounds) == 1 and _perto(float(f.passive.guard.taken_mult), 0.5), "guarda: 1 round, x0,5")
	for tipo in GRAB:
		checar(f.passive.locks.has(tipo), "trava no jeito de agarrar %s" % tipo)
	checar(not f.passive.locks.has("shin") and f.passive.locks.has("fast_hands") and f.passive.locks.has("counter_punch"), "Canela sem trava; Boxe só com damage_mult")
	checar(str(f.challenge.type) == "clean_win" and _perto(float(f.challenge.min_life), 0.5) and int(f.preview_samples) == 500 and int(f.step) == 4, "desafio clean_win 50%, prévia de 500, degrau 4")
	checar(_perto(float(f.clue.agility_cut), 0.1) and f.clue_lines.size() == 3, "pista: agilidade -0,1 e 3 falas")
	checar(str(f.style.id) == "world_disco" and str(f.trophy.id) == "bola_brejo" and int(f.trophy.slot) == 3 and str(f.arena) == "arena_brejo", "estilo world_disco, troféu no lugar 3, arena do Brejo")
	checar(float(f.moment.ufo_s) == 4.0 and float(f.moment.ufo_s_short) == 1.5 and bool(f.moment.banner_at_end) and int(f.signal.bounce_text_every) == 3, "momento e sinais do storyboard")
	checar(gs._mundo.pistas_max() == 2, "pistas até 2")
	# B3 do QA: o HUD procura o lutador por `chave_mundial_alvo` (acha o final, fora de `fighters`) e lê apelido, anônimo e perfil
	var alvo: Dictionary = gs.chave_mundial_alvo(FIM)
	checar(str(alvo.get("id", "")) == FIM and str(alvo.nickname) == "night_final_nick" and str(alvo.anon) == "night_final_anon" and str(alvo.profile) == "RESISTENTE",
		"B3: chave_mundial_alvo(night_final) devolve apelido, anônimo e perfil (o HUD não precisa de `fighters`)")
	var rq: Dictionary = gs._final.bloco().requires
	checar(str(rq.won) == W3 and int(rq.after_campaigns) == 1, "destrave: Cornélio vencido + 1 campanha")
	checar(gs._final.paginas(true).size() == 2 and str(gs._final.paginas(true)[1].id) == "comic_final", "2 páginas finais, a última é comic_final")
	_liberar(gs)


# ---------------------------------------------------------------- T1: bloco hidden = jogo de hoje
func _teste_hidden() -> void:
	var gs := _novo("r10c1_hidden")
	gs.ronda_cfg.noites.world["final"] = {}  # o que o RondaData faz com `hidden: true`
	checar(not gs._final.ligado() and gs._final.falta() == "unavailable" and not gs.final_aberto(), "T1: hidden = capítulo desligado")
	checar(gs._mundo.lutador(FIM).is_empty() and not gs._mundo.e_mundo(FIM), "T1: o Visitante nem existe como lutador")
	checar(gs._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false))).is_empty(), "T1: nenhum cartão novo")
	checar(gs._mundo.album().size() == 3 and gs._mundo.dossie().size() == 3 and not gs._mundo.resumo().final.visible, "T1: álbum e Dossiê com 3 (como antes)")
	checar(not gs._mundo.tem_noite() and gs._mundo.alguma_pendencia_de_luta() == false, "T1: sem noite nova")
	var v: Dictionary = gs._beco.validar_mundo({FIM: {"won": 1, "lost": 0}}, {"career_number": 14, "world_belts": 1}, {VAMPIRO: {"won": 1}}, 150)
	checar(not v.has(FIM), "T1: ficha do final no save é ignorada com o bloco desligado")
	_liberar(gs)
	var d := RondaData.carregar()
	checar(not (d.noites.world.final as Dictionary).is_empty(), "o ronda.json de hoje liga o capítulo final")
	# `hidden: true` no arquivo = {} (a leitura que o jogo faz)
	var cru: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/ronda.json"))
	cru.nights.world.final["hidden"] = true
	var d2 := RondaData.new()
	checar(d2._final_mundo(cru.nights.world.final, "t.") .is_empty(), "hidden true: _final_mundo devolve {}")


# ---------------------------------------------------------------- T2, T3: destrave
func _cartoes_final(gs: Node) -> Array:
	return gs._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false)))


func _teste_destrave() -> void:
	var g1 := _novo("r10c1_t2", 0)
	checar(g1._final.falta() == "won" and not g1._final.cartao_visivel(), "T2: Cornélio não vencido = sem cartão CAPÍTULO FINAL")
	checar(_cartoes_final(g1).is_empty() and g1._mundo.album().size() == 3, "T2: nenhum cartão do final; álbum com 3")
	_liberar(g1)
	var g2 := _novo("r10c1_t3", 14)  # venceu o Cornélio NESTA campanha
	checar(g2._final.falta() == "after_campaigns" and not g2.final_aberto(), "T3: Cornélio vencido nesta campanha = trancado")
	var cs: Array = _cartoes_final(g2)
	checar(cs.size() == 1 and bool(cs[0].locked) and str(cs[0].missing) == "after_campaigns" and str(cs[0].missing_text) == g2.texto_ui("world_final_lock", "world_final_lock"),
		"T3: cartão trancado com world_final_lock")
	checar(not g2._mundo.pode_ir(FIM) and g2._ronda.ronda_ir("world", FIM).is_empty(), "T3: sem IR")
	checar(not g2._mundo.tem_noite(), "T3: sem noite no capuz (a chave está fechada e o final trancado)")
	_liberar(g2)
	var g3 := _novo("r10c1_t3b", 13)  # campanha seguinte
	checar(g3._final.falta() == "" and g3.final_aberto() and g3._mundo.pode_ir(FIM), "T3: na campanha seguinte abre")
	checar(g3._mundo.tem_noite() and g3._mundo.modo_chave(), "T3: o capuz volta (por vencer)")
	var cs3: Array = _cartoes_final(g3)
	checar(cs3.size() == 1 and not bool(cs3[0].locked) and str(cs3[0].fighter) == FIM and str(cs3[0].card_title) == g3.texto_ui("world_final_card", "world_final_card"), "T3: cartão aberto com o título do capítulo")
	checar(g3._mundo.album().size() == 5 and bool(g3._mundo.album()[4].locked), "álbum: 5 páginas, as 2 novas trancadas")
	checar(g3._mundo.dossie().size() == 4 and str(g3._mundo.dossie()[3].fighter) == FIM and not bool(g3._mundo.dossie()[3].known), "Dossiê: 4ª ficha (ainda desconhecido)")
	checar(g3.capivarao_fala_pendente() == "final_unlock", "Capivarão: fala do cartão que abre")
	checar(g3._mundo.resumo().final.state == "open" and not g3._mundo.resumo().closed, "resumo do final: aberto; a chave não está fechada")
	g3.permanente["black_cat"].world[W3].first_win_campaign = 5
	checar(g3._final.falta() == "", "campanhas depois também abre")
	g3.local_id = "gym"
	checar(not g3._mundo.pode_ir(FIM) and g3.final_aberto(), "fora do complexo/templo: aberto, mas sem IR")
	_liberar(g3)
	var g4 := _novo("r10c1_t3c", 12, "gym")  # a chave aberta mas sem Cornélio no cartão: sem cartão do final fora do local
	checar(g4._final.cartao_visivel() and not g4._mundo.modo_chave(), "fora do complexo/templo: o cartão existe, mas não puxa o modo chave")
	_liberar(g4)


# ---------------------------------------------------------------- T5, T6: guarda do 1º round e trava dos jeitos de agarrar
func _teste_guarda_e_travas() -> void:
	var gs := _novo("r10c1_guarda")
	var round_s := float(gs.lutas.combate.round_length)
	# T5: dano x0,5 só com t < round_length, nas mesmas sementes (taken_mult 1 = sem guarda)
	var m := Luta.new(gs.lutas)
	m.passiva = {}
	var jog := _arr(_vet(84.0))
	var adv: Array = gs._final.adv_final(0)
	var neutro: Array = [adv[0], adv[1], adv[2], {"id": "adv_borracha", "guard": {"rounds": 1, "taken_mult": 1.0}}]
	var checados := 0
	var errados := 0
	var guard_certo := 0
	var guard_total := 0
	for t in gs.lutas.taticas:
		var c1 := m.preparar(jog, adv, str(t.id))
		var c0 := m.preparar(jog, neutro, str(t.id))
		for s in range(1, 41):
			var r1 := RandomNumberGenerator.new()
			r1.seed = s
			var r0 := RandomNumberGenerator.new()
			r0.seed = s
			var a := m.rodar(c1, r1, PackedFloat64Array(), true)
			var b := m.rodar(c0, r0, PackedFloat64Array(), true)
			var n := mini(a.events.size(), b.events.size())
			for i in n:
				var ea: Dictionary = a.events[i]
				var eb: Dictionary = b.events[i]
				if int(ea.who) != 0 or str(ea.type) == "dodge" or not _perto(float(ea.t), float(eb.t)):
					continue
				guard_total += 1
				if bool(ea.guard) == (float(ea.t) < round_s):
					guard_certo += 1
				var esperado := float(eb.damage) * (0.5 if float(ea.t) < round_s else 1.0)
				checados += 1
				if absf(float(ea.damage) - esperado) > 1e-6 * maxf(1.0, esperado):
					errados += 1
	checar(checados > 500, "T5: acertos conferidos (%d)" % checados)
	checar_igual(errados, 0, "T5: acerto seu com t < round_length sai x0,5; depois, inteiro")
	checar_igual(guard_certo, guard_total, "T5: guard true só no 1º round (%d acertos)" % guard_total)
	# T6: Boxe e Canela nunca têm opp_block (500 lutas cada); Por cima, Finalização e Clinch têm
	for ap in [["boxing", 1, "fast_hands"], ["boxing", 2, "counter_punch"], ["muay_thai", 1, "shin"], ["bjj", 2, "top_control"], ["muay_thai", 2, "thai_clinch"], ["bjj", 1, "submission"]]:
		var rs := _fases(gs, str(ap[0]), int(ap[1]), jog, "defensive" if str(ap[2]) == "submission" else "aggressive", 0, 500)
		var com := 0
		var blocos := 0
		for r in rs:
			blocos += int(r.get("opp_blocks", 0))
			if int(r.get("opp_blocks", 0)) > 0:
				com += 1
		if str(ap[2]) in GRAB:
			checar(com > 0, "T6: %s tem lutas com ESCORREGOU! (%d de 500, %d travas; Finalização só no Defensivo/Contra-ataque)" % [str(ap[2]), com, blocos])
		else:
			checar_igual(blocos, 0, "T6: %s: opp_blocks = 0 em 500 lutas" % str(ap[2]))
	_liberar(gs)


# ---------------------------------------------------------------- T9 (números): pistas
func _teste_pistas_numeros() -> void:
	var gs := _novo("r10c1_pistas")
	var base: Array = gs._final.adv_final(0)
	var p1: Array = gs._final.adv_final(1)
	var p2: Array = gs._final.adv_final(2)
	checar(_perto(base[3].guard.taken_mult, 0.5) and _perto(p1[3].guard.taken_mult, 0.6) and _perto(p2[3].guard.taken_mult, 0.7), "guarda 0,5 -> 0,6 -> 0,7")
	checar(_perto(base[3].locks.submission.sub_base, 0.8) and _perto(p1[3].locks.submission.sub_base, 1.0) and _perto(p2[3].locks.submission.sub_base, 1.0), "Finalização 0,8 -> 1 (teto)")
	checar(_perto(base[3].locks.top_control.td_base, 0.35) and _perto(p1[3].locks.top_control.td_base, 0.55) and _perto(p2[3].locks.top_control.td_base, 0.75), "Por cima 0,35 -> 0,55 -> 0,75")
	checar(_perto(base[3].locks.thai_clinch.clinch_cap, 0.5) and _perto(p2[3].locks.thai_clinch.clinch_cap, 0.9), "Clinch 0,5 -> 0,9")
	checar(_perto(p2[3].locks.fast_hands.damage_mult, 0.9) and _perto(p2[3].locks.counter_punch.damage_mult, 0.8), "damage_mult do Boxe não muda com a pista")
	checar(_perto(float(base[1]), 23.8e12) and _perto(float(p1[1]), 23.8e12 * 0.9) and _perto(float(p2[1]), 23.8e12 * 0.8), "agilidade x0,9 e x0,8")
	checar(_perto(float(p2[0]), 27.2e12) and _perto(float(p2[2]), 34.0e12), "força e resistência não mudam")
	_liberar(gs)


# ---------------------------------------------------------------- T7: eventos de registro (BOING!/ESCORREGOU!)
func _ev(t: float, guard: bool, block: bool, who: int = 0, tipo: String = "jab") -> Dictionary:
	return {"t": t, "who": who, "type": tipo, "guard": guard, "opp_block": block}


func _textos(eventos: Array) -> Array:
	var r: Array = []
	for e in eventos:
		if str(e.sign) != "":
			r.append([float(e.t), str(e.sign)])
	return r


func _teste_sinais() -> void:
	var gs := _novo("r10c1_sinais")
	var fin: Object = gs._final
	# sintético: o BOING! do 1º, depois 1 a cada 3 (#1, #4, #7)
	var ev: Array = []
	for i in 8:
		ev.append(_ev(0.6 + 0.7 * i, true, false))
	var s: Dictionary = fin.anotar_eventos(ev, true, false)
	var tx := _textos(ev)
	checar(tx.size() == 3 and str(tx[0][1]) == "bounce" and absf(float(tx[1][0]) - (0.6 + 0.7 * 3)) < 1e-9 and absf(float(tx[2][0]) - (0.6 + 0.7 * 6)) < 1e-9, "T7: BOING! no 1º quique e 1 a cada 3")
	checar(bool(ev[0].mask_slip) and not bool(ev[1].mask_slip) and int(s.bounces) == 8, "T7: a máscara escorrega só no 1º quique")
	checar(str(ev[0].sign_text) == gs.texto_ui("world_boing", ""), "o texto do aviso vem do id do dado (world_boing)")
	# ESCORREGOU! no lugar do aviso quando caem juntos (mesmo evento)
	ev = [_ev(1.0, true, true), _ev(1.5, true, false)]
	fin.anotar_eventos(ev, true, false)
	checar(str(ev[0].sign) == "slip" and str(ev[1].sign) == "", "T7: bounce e slip no mesmo acerto: ESCORREGOU! ganha")
	# BOING! logo antes de um ESCORREGOU! (dentro de 1,2 s): o BOING! sai
	ev = [_ev(1.0, true, false), _ev(1.5, false, true)]
	fin.anotar_eventos(ev, true, false)
	checar(str(ev[0].sign) == "" and str(ev[1].sign) == "slip", "T7: ESCORREGOU! logo depois: o BOING! é descartado")
	# 2 ESCORREGOU! a menos de 1,2 s: só o 1º; a 1,2 s ou mais: os dois
	ev = [_ev(3.0, false, true), _ev(3.9, false, true), _ev(4.2, false, true)]
	fin.anotar_eventos(ev, true, false)
	checar(str(ev[0].sign) == "slip" and str(ev[1].sign) == "" and str(ev[2].sign) == "slip", "T7: avisos a menos de 1,2 s um do outro: só o primeiro")
	# golpe dele e esquiva não contam
	ev = [_ev(0.5, true, true, 1), _ev(0.9, true, true, 0, "dodge")]
	var s2: Dictionary = fin.anotar_eventos(ev, false, false)
	checar(int(s2.bounces) == 0 and int(s2.slips) == 0 and _textos(ev).is_empty(), "T7: golpe dele e esquiva não contam")
	# K.O. antes de qualquer quique: o quadro boing no impacto
	ev = [_ev(7.0, false, false)]
	ev[0]["ko"] = true
	var s3: Dictionary = fin.anotar_eventos(ev, true, true)
	checar(bool(s3.boing_ko) and bool(ev[0].boing_ko), "T7: sem quique antes do K.O.: boing_ko no último evento")
	# lutas reais: o que a tela recebe
	var jog := _arr(_vet(84.0))
	for ap in ARTES:
		var rs := _fases(gs, str(ap[0]), int(ap[1]), jog, "aggressive", 0, 120)
		var com_quique := 0
		var juntos := 0
		var gap_ruim := 0
		var mask := 0
		var ko_n := 0
		var tipos_max := 0
		for r in rs:
			var evs: Array = []
			for e in r.events:  # a cópia que a UI recebe
				evs.append({"t": e.t, "who": e.who, "type": e.type, "guard": e.get("guard", false), "opp_block": e.get("opp_block", false)})
			var sum: Dictionary = fin.anotar_eventos(evs, bool(r.win), bool(r.ko))
			var tt := _textos(evs)
			var tipos := {}
			for i in tt.size():
				tipos[str(tt[i][1])] = true
				if i > 0 and float(tt[i][0]) - float(tt[i - 1][0]) < 1.2 - 1e-9:
					gap_ruim += 1
			tipos_max = maxi(tipos_max, tipos.size())
			for e in evs:
				if str(e.sign) != "" and bool(e.bounce) and bool(e.slip) and str(e.sign) != "slip":
					juntos += 1
			var k := 0
			for e in evs:
				if bool(e.mask_slip):
					k += 1
			mask += 1 if k == 1 else (0 if int(sum.bounces) > 0 else 1)
			if int(sum.bounces) > 0 or not bool(r.win) or not bool(r.ko):
				com_quique += 1
			if bool(r.win) and bool(r.ko):
				ko_n += 1
		checar_igual(gap_ruim, 0, "T7: nunca 2 avisos a menos de 1,2 s (%s %d)" % [str(ap[0]), int(ap[1])])
		checar_igual(juntos, 0, "T7: no mesmo acerto só ESCORREGOU! (%s %d)" % [str(ap[0]), int(ap[1])])
		checar(tipos_max <= 2, "T7: no máximo 2 tipos de aviso por luta (%s %d)" % [str(ap[0]), int(ap[1])])
		checar_igual(mask, rs.size(), "T7: a máscara escorrega 1 vez por luta (%s %d)" % [str(ap[0]), int(ap[1])])
		checar(float(com_quique) / float(rs.size()) >= 0.95, "T7: >= 95%% das lutas têm um quique antes do K.O. (%s %d: %d/%d)" % [str(ap[0]), int(ap[1]), com_quique, rs.size()])
	_liberar(gs)


# ---------------------------------------------------------------- T12: plano B
func _teste_plano_b() -> void:
	var gs := _novo("r10c1_planob")
	var gym := GymData.carregar()
	var jog := _arr(_vet(84.0))
	var adv: Array = gs._final.adv_final(0)
	# Boxe (Mão rápida) + 2ª arte Muay Thai: o chute passa pela borracha; o plano B entra em alguma tática
	gs.motor.passiva = gym.arte("boxing").get("passive").duplicate(true)
	gs.segunda_arte = "muay_thai"
	gs.motor_b = Luta.new(gs.lutas)
	gs.motor_b.passiva = gym.arte("muay_thai").get("passive").duplicate(true)
	checar(gs._linhagem.usa_b(adv), "T12: o Boxe é travado: a 2ª arte pode entrar")
	var entrou := 0
	for t in gs.lutas.taticas:
		if gs._linhagem.motor_para(adv, str(t.id), jog) == gs.motor_b:
			entrou += 1
	checar(entrou >= 1, "T12: Boxe + 2ª arte Muay Thai: o plano B entra em %d tática(s)" % entrou)
	var pv: Dictionary = gs._linhagem.plano_b_info(adv)
	checar(not pv.is_empty(), "T12: a prévia traz a linha do PLANO B")
	# quem agarra: a 2ª arte de bater nunca é melhor (a prévia = sem 2ª arte)
	for jeito in [["bjj", "submission"], ["bjj", "top_control"], ["muay_thai", "thai_clinch"]]:
		gs.motor.passiva = gym.arte(str(jeito[0])).get("passive_2" if str(jeito[1]) in ["top_control", "thai_clinch"] else "passive").duplicate(true)
		gs.segunda_arte = "boxing"
		gs.motor_b.passiva = gym.arte("boxing").get("passive").duplicate(true)
		var usou := 0
		for t in gs.lutas.taticas:
			if gs._linhagem.motor_para(adv, str(t.id), jog) == gs.motor_b:
				usou += 1
		checar_igual(usou, 0, "T12: %s com 2ª arte Boxe: o plano B não entra" % str(jeito[1]))
	gs.motor.passiva = {}
	gs.segunda_arte = ""
	gs.motor_b = null
	_liberar(gs)


# ---------------------------------------------------------------- T9: perder, pistas e prévia
func _teste_derrotas_e_pistas() -> void:
	var gs := _novo("r10c1_perder", 12)
	var gym := GymData.carregar()
	gs.motor.passiva = gym.arte("bjj").get("passive_2").duplicate(true)
	var previa0: Dictionary = _ate_previa(gs, PEQUENO)
	checar(not previa0.is_empty() and int(previa0.preview_n) == 500 and str(previa0.night) == "world" and bool(previa0.final), "prévia: 500 sementes, noite world, final")
	checar(not bool(previa0.seen_before) and _perto(float(previa0.moment.ufo_s_now), 4.0), "a 1ª vez: entrada longa (4 s)")
	checar(str(previa0.opp_passive_id) == "adv_borracha" and str(previa0.arena) == "arena_brejo", "prévia: a passiva dele e a arena do Brejo")
	# a prévia usa as mesmas 500 sementes da conta pública
	var jog: Array = _arr(PEQUENO)
	var bate := true
	for t in gs.lutas.taticas:
		var cf: Dictionary = gs.chance_final(jog, str(t.id), 500)
		bate = bate and int(previa0.risks[t.id].percent) == int(round(100.0 * float(cf.chance)))
	checar(bate, "a % da prévia é a de chance_final (500 sementes)")
	gs.ronda_concluir()
	checar(gs.ronda_ativa == "" and _ficha(gs).is_empty(), "SAIR da prévia fecha a noite sem gravar")
	var info := {}
	for i in 3:
		gs.capuz["next_at"] = 0.0
		info = _noite(gs, PEQUENO)
		checar(not info.is_empty() and not bool(info.night_prize.win), "derrota %d" % (i + 1))
		if i == 0:
			var p: Dictionary = info.night_prize
			checar(int(p.clue_new) == 1 and int(_ficha(gs).clues) == 1 and str(p.reason_id) == "final_rubber" and str(p.reason_opp_id) == "adv_borracha", "1ª derrota: 1 pista e o motivo da borracha")
			checar(str(p.ally_id) == "final_loss", "o Capivarão fala na derrota")
			checar(str(info.arena) == "arena_brejo" and info.has("signal_summary") and bool(info.events[0].has("sign")), "a luta traz a arena e os eventos de registro")
			checar(str(p.trophy_new) == "" and p.comic_new.is_empty() and not bool(p.cover_stamp_new), "derrota: nenhum prêmio")
		if i == 2:
			checar(int(_ficha(gs).clues) == 2 and int(info.night_prize.clue_new) == 0, "3ª derrota: pistas ficam em 2")
	checar(int(_ficha(gs).lost) == 3 and int(_ficha(gs).won) == 0, "ficha: 3 derrotas, nenhuma vitória")
	var pv: Dictionary = _ate_previa(gs, PEQUENO)
	checar(bool(pv.seen_before) and _perto(float(pv.moment.ufo_s_now), 1.5) and int(pv.clues) == 2, "T9: a entrada já é a curta (1,5 s) e a prévia conta 2 pistas")
	checar(_perto(float(gs._final.adv_final()[3].guard.taken_mult), 0.7), "T9: 2 pistas = guarda 0,7 na prévia e na luta")
	gs.ronda_concluir()
	gs.motor.passiva = {}
	_liberar(gs)
	var g2 := _novo("r10c1_sair")
	var antes := str(_bc(g2).world)
	if _capuz(g2) and not g2.ronda_ir("world", FIM).is_empty():
		_aproximar(g2)
		g2.ronda_concluir()
	checar(str(_bc(g2).world) == antes, "T14: sair antes do LUTAR não grava nada")
	_liberar(g2)


# ---------------------------------------------------------------- T10, T11: vencer, prêmios e desafio
func _teste_vitoria_e_desafio() -> void:
	var gs := _novo("r10c1_vitoria", 12)
	var info := _ate_desfecho(gs, _vet(95.0), "win_sem")
	checar(not info.is_empty(), "venceu sem cumprir o desafio (a vida ficou abaixo de 50%)")
	if not info.is_empty():
		var p: Dictionary = info.night_prize
		checar(int(_ficha(gs).won) == 1 and int(_ficha(gs).first_win_campaign) == 14 and not bool(_ficha(gs).challenge), "ficha: 1 vitória na campanha 14, sem desafio")
		checar(p.comic_new == ["comic_w4", "comic_final"] and bool(p.cover_stamp_new) and str(p.cover_stamp.id) == "fim_da_lenda", "prêmio: 2 páginas e o carimbo FIM DA LENDA")
		checar(str(p.trophy_new) == "normal" and int(p.trophy.slot) == 3 and bool(p.press_title_new) and str(p.menu_layer) == "placar_brejo", "prêmio: troféu normal no lugar 3, título e camada do menu")
		checar(not bool(p.key_advanced) and int(p.step_won) == 0 and str(p.steps_text) == "", "o final não avança a chave")
		var sumario: Dictionary = info.signal_summary
		checar(int(sumario.bounces) >= 1 or bool(sumario.boing_ko), "a luta traz bounce ou o quadro boing no K.O.")
		var al: Array = gs._mundo.album()
		checar(al.size() == 5 and not bool(al[3].locked) and not bool(al[4].locked) and str(al[4].id) == "comic_final" and not bool(al[3].rare), "álbum: comic_w4 e comic_final liberadas; a final é a última")
		checar(str(gs._mundo.album_capa().get("stamp", {}).get("id", "")) == "fim_da_lenda", "a capa ganha o carimbo")
		var tr: Array = gs._beco.esconderijo().trophies
		checar(str(tr[3].state) == "normal" and str(tr[3].id) == "bola_brejo", "prateleira: a bola chamuscada no lugar 3")
		checar(not gs._beco.estilo_liberado("world_disco"), "sem o desafio, o estilo world_disco não abre")
		checar(gs._mundo.tem_noite() and gs._beco.so_desafio(FIM), "só com o desafio pendente o capuz continua")
		var cs: Array = _cartoes_final(gs)
		checar(cs.size() == 1 and bool(cs[0].challenge_only), "o cartão vira só o DESAFIO")
		checar(bool(gs._mundo.dossie()[3].known) and int(gs._mundo.dossie()[3].won) == 1, "Dossiê: ficha conhecida")
		checar(gs._final.arte_do_gato_ganha(), "a arte do Gato Preto (10c2) já é devida (derivada da vitória)")
		checar(gs._final.fala_pendente() != "", "Capivarão: há fala do final pendente depois da vitória")
		for k in ["final_unlock", "clue_" + FIM, "final_seen", "final_win", "final_album_end"]:
			gs.capivarao_fala_dita(k)
		checar(gs._final.fala_pendente() == "", "falas ditas: nenhuma pendente")
		# T11: desafio (vida >= 50%)
		var r := _ate_desfecho(gs, _vet(140.0), "win_ch")
		checar(not r.is_empty() and bool(_ficha(gs).challenge) and int(_ficha(gs).won) == 2, "T11: vencer com pct_player >= 0,5 cumpre o desafio")
		if not r.is_empty():
			checar(str(r.night_prize.trophy_new) == "rare" and str(r.night_prize.comic_rare_new) == "comic_w4" and r.night_prize.comic_new.is_empty(), "T11: troféu raro e página rara")
			checar(gs._beco.estilo_liberado("world_disco") and str(gs._beco.esconderijo().trophies[3].state) == "rare", "T11: estilo world_disco e bola com o anel verde")
			checar(bool(gs._mundo.album()[3].rare) and not bool(gs._mundo.album()[4].rare), "T11: comic_w4 vira a rara; comic_final não tem rara")
			checar(not gs._mundo.tem_noite(), "vencido com desafio: o capuz não volta mais por ele")
	_liberar(gs)
	# GRANDE: K.O. cedo, quase sempre com o desafio e, se não houver quique antes do K.O., o quadro boing
	var g2 := _novo("r10c1_grande", 12)
	var i2 := _noite(g2, GRANDE)
	checar(not i2.is_empty() and bool(i2.night_prize.win) and bool(i2.night_prize.challenge_done), "vencer enorme = desafio na hora")
	checar(int(i2.signal_summary.bounces) >= 1 or bool(i2.signal_summary.boing_ko), "chegar forte: ou quicou antes do K.O. ou o K.O. mostra o boing")
	_liberar(g2)
	# a entrada/saída: 1ª vitória usa a ida embora longa; a seguinte, a curta
	var g3 := _novo("r10c1_saida", 12)
	var pv3 := _ate_previa(g3, GRANDE)
	checar(_perto(float(pv3.moment.exit_s_now), 3.8) and _perto(float(pv3.moment.ufo_s_now), 4.0), "1ª vez: entrada 4 s e ida embora 3,8 s")
	var inf3: Dictionary = g3.briga_lutar(_tatica(g3))
	checar(_perto(float(inf3.moment.exit_s_now), 3.8), "na luta vale o valor de antes de gravar (ida embora longa na 1ª vitória)")
	g3.ronda_voltar()
	g3.capuz["next_at"] = 0.0
	var pv4 := _ate_previa(g3, GRANDE)
	if not pv4.is_empty():
		checar(_perto(float(pv4.moment.exit_s_now), 1.3) and _perto(float(pv4.moment.ufo_s_now), 1.5), "depois: entrada 1,5 s e ida embora 1,3 s")
		g3.ronda_concluir()
	_liberar(g3)


# ---------------------------------------------------------------- T13: save sujo
func _teste_save_sujo() -> void:
	var gs := _novo("r10c1_sujo", 0)
	var rr := {"career_number": 14, "world_belts": 1}
	var v: Dictionary = gs._beco.validar_mundo({FIM: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false, "clues": 9}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(v.has(FIM) and int(v[FIM].clues) == 2, "T13: clues 9 = 2")
	checar(v.has(W3) and int(v[W3].won) == 1 and v.has(W2) and int(v[W2].won) == 1 and v.has(W1) and int(v[W1].won) == 1, "T13: final vencido sem w3: conserta w3, w2 e w1")
	var v2: Dictionary = gs._beco.validar_mundo({FIM: {"won": "x", "lost": [], "clues": "muitas", "challenge": "sim"}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(not v2.has(FIM) or (int(v2[FIM].won) == 0 and not bool(v2[FIM].challenge)), "T13: tipos errados = padrão")
	var v3: Dictionary = gs._beco.validar_mundo({FIM: {"won": 0, "lost": 2, "clues": 1, "challenge": true}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(v3.has(FIM) and not bool(v3[FIM].challenge), "T13: desafio sem vitória é descartado")
	var f: Dictionary = gs._beco._ficha(FIM)
	checar(f.keys().size() == 5 and f.has("clues") and not f.has("phase2_seen"), "a ficha é a de sempre ({won, lost, first_win_campaign, challenge, clues})")
	# o save de verdade: carregar com ficha suja
	gs.permanente["black_cat"].world[FIM] = {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false, "clues": 9}
	gs.permanente["black_cat"].world.erase(W3)
	var dados: Dictionary = gs.para_save()
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("r10c1_sujo2"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(dados)
	var w: Dictionary = g2.permanente.get("black_cat", {}).get("world", {})
	checar(w.has(FIM) and int(w[FIM].clues) == 2 and w.has(W3) and int(w[W3].won) == 1, "T13: carregar um save sujo conserta (clues 2, w3 vencido)")
	_liberar(g2)
	_liberar(gs)


# ---------------------------------------------------------------- menu: a camada placar_brejo
func _teste_menu() -> void:
	var gs := _novo("r10c1_menu")
	checar(not gs._menu._requisito_ok({"black_cat_final_won": true}), "menu: sem a vitória, a camada do final não aparece")
	gs.permanente["black_cat"].world[FIM] = {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": false, "clues": 0}
	checar(gs._menu._requisito_ok({"black_cat_final_won": true}), "menu: com o Visitante vencido, a camada aparece")
	_liberar(gs)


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
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase10c1_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase10c1_casos.json existe")
		return
	var gs := _novo("r10c1_casos")
	var gym := GymData.carregar()
	var casos: Array = cj.casos
	var ok_opp := 0
	var ok_tot := 0
	var ok_ch := 0
	var soma := 0.0
	var soma_ch := 0.0
	var primeira := ""
	var rng := RandomNumberGenerator.new()
	var ml := float(gs._final.lutador().challenge.min_life)
	for c in casos:
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(c.art), int(c.passive))
		var adv: Array = gs._final.adv_final(int(c.clues))
		var tat := str(c.tactic)
		var bom: bool = adv.size() == 4 and absf(float(adv[0]) - float(c.opp[0])) < 1.0 and absf(float(adv[1]) - float(c.opp[1])) < 1.0 \
			and absf(float(adv[2]) - float(c.opp[2])) < 1.0 and _iguais(c.opp_passive, adv[3])
		if bom:
			ok_opp += 1
		elif primeira == "":
			primeira = "opp %s %d/%s %d pistas: %s vs %s" % [str(c.art), int(c.passive), tat, int(c.clues), str(adv), str(c.opp_passive)]
		var cen := m.preparar(c.player, adv, tat)
		var w := 0
		var cw := 0
		for s in range(1, 201):
			rng.seed = s
			var r := m.rodar(cen, rng, PackedFloat64Array(), false)
			if bool(r.win):
				w += 1
				if float(r.pct_player) >= ml - 1.0e-9:
					cw += 1
		var d1 := absf(float(w) / 200.0 - float(c.chance_200))
		var d2 := absf(float(cw) / 200.0 - float(c.challenge_200))
		soma += d1
		soma_ch += d2
		if d1 <= 0.15:
			ok_tot += 1
		elif primeira == "":
			primeira = "%s %d %s %d pistas: chance %.2f" % [str(c.art), int(c.passive), tat, int(c.clues), d1]
		if d2 <= 0.15:
			ok_ch += 1
	checar_igual(casos.size(), 189, "T4: 189 casos")
	checar_igual(ok_opp, casos.size(), "T4: `opp` e `opp_passive` (GDScript) = os do simulador, exatos, nos %d casos%s" % [casos.size(), "" if primeira == "" else " (1a falha: " + primeira + ")"])
	checar_igual(ok_tot, casos.size(), "T4: chance_200 a no máximo 15 pontos em cada caso")
	checar_igual(ok_ch, casos.size(), "T4: challenge_200 a no máximo 15 pontos em cada caso")
	checar(soma / float(casos.size()) <= 0.04 and soma_ch / float(casos.size()) <= 0.04, "T4: diferença média %.3f (chance) e %.3f (desafio), no máximo 0,04" % [soma / float(casos.size()), soma_ch / float(casos.size())])
	_liberar(gs)


# ---------------------------------------------------------------- T8: prévia honesta (500 sementes contra 1.000 lutas novas)
func _teste_previa_honesta() -> void:
	var gs := _novo("r10c1_honesta")
	var gym := GymData.carregar()
	var jog := _arr(_vet(84.0))
	var pior := 0.0
	var rng := RandomNumberGenerator.new()
	var piores := ""
	for ap in ARTES:
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(ap[0]), int(ap[1]))
		gs.motor.passiva = m.passiva
		var melhor := ""
		var mp := -1.0
		for t in gs.lutas.taticas:
			var pv: Dictionary = gs.chance_final(jog, str(t.id), 500, 0)
			if float(pv.chance) > mp:
				mp = float(pv.chance)
				melhor = str(t.id)
		var adv: Array = gs.adv_final(0)
		var cen := m.preparar(jog, adv, melhor)
		var w := 0
		for s in range(100001, 101001):
			rng.seed = s
			if bool(m.rodar(cen, rng, PackedFloat64Array(), false).win):
				w += 1
		var dif := absf(float(w) / 1000.0 - mp)
		if dif > pior:
			pior = dif
			piores = "%s %d %s: prévia %.3f real %.3f" % [str(ap[0]), int(ap[1]), melhor, mp, float(w) / 1000.0]
		checar(mp > 0.05 and mp < 0.95, "T8: prévia plausível (%s %d: %.0f%%, %s)" % [str(ap[0]), int(ap[1]), 100.0 * mp, melhor])
	gs.motor.passiva = {}
	checar(pior <= 0.05, "T8: prévia de 500 a no máximo 5 pontos da luta real (pior: %s)" % piores)
	_liberar(gs)


# ---------------------------------------------------------------- 10c1-sons: os sons próprios do Visitante existem e estão ligados
func _teste_sons() -> void:
	for id in ["boing", "ufo_hum", "ufo_beam", "relay_tuc", "ladder_clank", "rubber_step", "mask_fwip", "cymbal_short",
			"voice_visitor_a", "voice_visitor_e", "voice_visitor_i", "voice_visitor_o", "voice_visitor_u"]:
		checar(FileAccess.file_exists("res://assets/sfx/%s.wav" % id) and ResourceLoader.exists("res://assets/sfx/%s.wav" % id), "som %s existe e importa" % id)
	var lv := FileAccess.get_file_as_string("res://ui/luta_visitante.gd")
	checar(lv.contains("sfx.boing("), "a luta do Visitante toca o boing no quique")
	checar(lv.contains("timbre_fala = \"visitor\""), "a fala do Visitante usa o timbre visitor")
	for id in ["relay_tuc", "ufo_hum", "ufo_beam", "ladder_clank", "mask_fwip", "cymbal_short", "rubber_step"]:
		checar(lv.contains("\"%s\"" % id), "a luta do Visitante liga o som %s" % id)
	var gs := _novo("r10c1_sons")
	checar(gs.dialogos.voices.has("visitor"), "dados: a voz visitor existe em dialogos.json")
	_liberar(gs)
