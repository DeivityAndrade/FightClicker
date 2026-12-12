extends "res://tests/test_fase8b3.gd"
## Fase 8b4 (Ringue da Lua: o campeão, O Açougueiro): destrave, passiva, "momento" só visual, prêmios (troféu, título, marco do menu, capuz de
## viseira com liga/desliga), James e Osmar sem sorteio, "VOLTE MAIS FORTE", save sujo, casos exatos do Python, prévia honesta e
## "quem vai ao Ringue = quem só faz SUSTO" com o campeão. Casos T1-T18 de docs/fases/fase8b4-design.md §12. Tudo em user://test/.
## Reaproveita os ajudantes do test_fase8b3.gd (a bateria dele continua rodando no próprio arquivo).

const NOVOS_TEXTOS := ["ringue_occ_campeao", "ringue_occ_campeao_anon", "ringue_campeao_name", "ringue_campeao_nick", "ringue_campeao_anon",
	"ringue_campeao_rap", "ringue_campeao_entrance", "ringue_campeao_transform", "ringue_campeao_win", "ringue_campeao_lose", "ringue_campeao_headline",
	"ringue_campeao_witness", "ringue_campeao_clipping", "ringue_ch_campeao", "ringue_ch_come_back", "trophy_ringue_name", "trophy_ringue_rare_name",
	"press_title_ringue", "ringue_menu_mark", "ringue_hood_viseira", "ringue_hood_new", "rival_jr_ringue", "ringue_james_headline", "ringue_james_source",
	"cl_lenda_7", "cl_lenda_8", "opp_passive_adv_acougueiro_name", "opp_passive_adv_acougueiro_line", "opp_passive_adv_acougueiro_jeito",
	"reason_opp_adv_acougueiro", "disc_label_hood", "disc_opt_hood_viseira", "disc_opt_hood_plain"]


func rodar_testes() -> void:
	_teste_dados_e_textos_8b4()
	_teste_destrave_e_cartao()
	_teste_perder()
	_teste_vencer_e_premios()
	_teste_momento()
	_teste_viseira()
	_teste_osmar_8b4()
	_teste_james()
	_teste_volte_mais_forte()
	_teste_save_8b4()
	_teste_python_exato_8b4()
	_teste_previa_honesta_8b4()
	_teste_quem_vai_ao_ringue_igual_8b4()


## Linhagem com o Lobo e o Vampiro vencidos (com ou sem os desafios) e o campeão no cartão.
func _novo_campeao(nome: String, desafios: bool = true) -> Node:
	var gs := _novo(nome)
	gs.permanente.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": desafios},
		VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": desafios}}
	return gs


func _campeao_dado(gs: Node) -> Dictionary:
	return gs.ronda_cfg.noites.ringue.fighters[2]


# ---------------------------------------------------------------- dados e textos
func _teste_dados_e_textos_8b4() -> void:
	var gs := _novo("r8b4_dados")
	var cfg: RondaData = gs.ronda_cfg
	checar(cfg.avisos.is_empty(), "ronda.json sem avisos do validador (%s)" % str(cfg.avisos))
	var c := _campeao_dado(gs)
	checar(c.id == CAMPEAO and c.step == 3 and not bool(c.hidden) and c.profile == "FORTE", "campeao ligado: degrau 3, FORTE")
	checar(absf(c.strength - 2.77e9) < 1.0 and absf(c.agility - 1.54e9) < 1.0 and absf(c.endurance - 3.39e9) < 1.0, "2,77 / 1,54 / 3,39B (soma 7,7B)")
	checar(c.passive.id == "adv_acougueiro" and c.passive.has("guard") and c.passive.guard.rounds == 1 and absf(c.passive.guard.taken_mult - 0.6) < 1e-9, "passiva: guarda do Blindado (1o round, 60%)")
	checar(c.passive.locks.size() == 7 and absf(c.passive.locks.shin.spin_ko - 0.5) < 1e-9, "passiva: as 6 travas x 0,5 (+ sheet, 10c2 E6)")
	checar(c.challenge.type == "clean_win" and absf(float(c.challenge.min_life) - 0.8) < 1e-9, "desafio: 80% da vida")
	checar(c.blackout.after_round == 1 and absf(c.blackout.dark_s - 1.2) < 1e-9 and c.blackout.chains and c.blackout.closer and c.blackout.visual_only, "momento: round 1, 1,2 s, correntes e aproximacao")
	checar(c.trophy.slot == 1 and c.trophy.sprite == "trophy_ringue_gancho" and c.trophy.sprite_rare == "trophy_ringue_corrente", "troféu no lugar 1 (normal e raro)")
	checar(c.press_title == "press_title_ringue" and c.menu_layer == "ringue" and c.hood_variant.id == "capuz_viseira", "título, camada do menu e variante do capuz lidos")
	checar(c.osmar_lines.win == 7 and c.osmar_lines.challenge == 8 and c.james_line.line == "rival_jr_ringue", "falas do Osmar (7, 8) e do James lidas")
	checar(not cfg.noites.ringue.fighters[0].has("blackout") and not cfg.noites.ringue.fighters[1].has("trophy"), "Lobo e Vampiro sem extras do campeão")
	for k in NOVOS_TEXTOS:
		checar(gs.texto_ui(k, "") != "", "texto %s existe" % k)
	checar(gs.texto_ui("ringue_campeao_entrance").contains("\n") and gs.texto_ui("ringue_campeao_transform").contains("\n"), "letreiro e balão de 2 linhas")
	checar(gs.texto_ui("ringue_ch_campeao") == "VENÇA COM 80% DA VIDA" and gs.texto_ui("ringue_ch_come_back") == "VOLTE MAIS FORTE", "textos do desafio")
	checar(gs.lista_ui("tip_opp_adv_acougueiro").size() == 2, "tip_opp_adv_acougueiro: lista de 2")
	# T17: nada de sangue ou de personagem conhecido nos textos novos
	var proibidas := ["sangue", "batman", "morcego", "gotham"]
	var ruim := 0
	for k in NOVOS_TEXTOS + ["tip_opp_adv_acougueiro"]:
		var t: String = (str(gs.lista_ui(k)) if k.begins_with("tip_") else gs.texto_ui(k, "")).to_lower()
		for w in proibidas:
			ruim += 1 if t.contains(w) else 0
	checar_igual(ruim, 0, "T17: nenhuma palavra proibida nos textos novos")
	_liberar(gs)


# ---------------------------------------------------------------- T1, T2: destrave e cartão
func _teste_destrave_e_cartao() -> void:
	var a := _novo_campeao("r8b4_t1")
	var q: Array = a.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q.size() == 1 and q[0].fighter == CAMPEAO and not q[0].locked and not q[0].hidden and q[0].steps_text == "DEGRAU 3 DE 3" and q[0].step == 3, "T1: cartao do campeao, DEGRAU 3 DE 3")
	checar(q[0].name == a.texto_ui("ringue_campeao_anon") and q[0].name == "O HOMEM DA VISEIRA", "T1: anonimo O HOMEM DA VISEIRA")
	checar(q[0].key[0].state == "won" and q[0].key[1].state == "won" and q[0].key[2].state == "current" and q[0].key[2].portrait == "portrait_opp_ringue_campeao_silhouette".replace("_silhouette", ""), "T1: chave com 2 vencidos e o 3o atual")
	checar(q[0].portrait == "portrait_opp_ringue_campeao_silhouette" and q[0].challenge_text == "VENÇA COM 80% DA VIDA" and q[0].passive.id == "adv_acougueiro", "T1: silhueta, desafio e passiva no cartao")
	checar_igual(a.ringue_degrau(), 3, "T1: degrau 3")
	_capuz(a)
	var info: Dictionary = a.ronda_ir("ringue", CAMPEAO)
	checar(not info.is_empty() and info.fighter == CAMPEAO and info.step == 3 and info.spot == "telhado_corrente" and a.ronda_ativa == "ringue", "T1: IR liga")
	checar(info.entrance_banner.contains("CORRENTE") and absf(float(info.entrance_s) - 1.5) < 1e-9 and info.occurrence_names[0] == "O HOMEM DA VISEIRA", "T1: letreiro e aproximacao anonima")
	checar(info.transform_line == "hoje o expediente\né mais longo." and info.blackout.after_round == 1 and info.blackout.chains, "T1: balao de entrada e o momento no info")
	_aproximar(a, "time")
	var p: Dictionary = a.briga_previa()
	checar(p.opp_passive_id == "adv_acougueiro" and p.opp_passive_name == "CÂMARA FRIA" and p.challenge.type == "clean_win" and p.opponent.name == "O HOMEM DA VISEIRA", "T1: previa com passiva, desafio e anonimo")
	checar(not p.has("blackout"), "T1: a previa nao sabe do momento")
	a.ronda_voltar()
	# T2: só o Lobo vencido: o campeão nem aparece e não abre
	var b := _novo("r8b4_t2")
	b.permanente.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": true}}
	var qb: Array = b.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(qb.size() == 1 and qb[0].fighter == VAMPIRO, "T2: so o Vampiro no cartao")
	_capuz(b)
	checar(b.ronda_ir("ringue", CAMPEAO).is_empty() and b.ronda_ativa == "", "T2: ronda_ir do campeao recusado")
	# nota da derrota: a guarda do campeao pesa sempre (n = % da vida que ela segurou)
	var m: Dictionary = a.motor.nota_adversario({"win": false, "guard_absorbed": 0.31, "opp_blocks": 0}, [1.0, 1.0, 1.0, _campeao_dado(a).passive])
	checar(m.id == "adv_acougueiro" and m.n == 31, "nota_adversario: tem guarda = pesa sempre (31%)")
	var sem: Dictionary = a.motor.nota_adversario({"win": false, "guard_absorbed": 0.31, "opp_blocks": 0}, [1.0, 1.0, 1.0, {"id": "adv_wide_base", "locks": {}}])
	checar(sem.is_empty(), "nota_adversario: sem guarda e sem bloqueio = nada")
	for g in [a, b]:
		_liberar(g)


# ---------------------------------------------------------------- T3: perder é pequeno
func _teste_perder() -> void:
	var gs := _novo_campeao("r8b4_t3")
	_capuz(gs)
	var rngs := {}
	for k in RNGS:
		rngs[k] = gs.get(k).state
	var antes: Dictionary = _sem_tempo(gs.para_save())
	var hood: float = gs.capuz.hood_s
	var l: Dictionary = _noite(gs, CAMPEAO, "time", PEQUENO)
	var pr: Dictionary = l.night_prize
	checar(not pr.win and pr.revenge and pr.trophy_new == "" and not pr.press_title_new and not pr.hood_new and pr.step_won == 0, "T3: perdeu: REVANCHE, nenhum premio")
	checar(pr.opp_balloon == gs.texto_ui("ringue_campeao_win") and l.has("opp_win_line") and l.opp_win_line == gs.texto_ui("ringue_campeao_win"), "T3: a fala de vitoria dele")
	var f := _ficha(gs, CAMPEAO)
	checar(int(f.lost) == 1 and int(f.won) == 0 and gs.ringue_degrau() == 3, "T3: lost +1, degrau 3")
	checar(gs.capuz.open == "" and absf(float(gs.capuz.next_at) - (hood + float(gs.ronda_cfg.capuz.interval_s))) < 1e-6, "T3: capuz gasto")
	var depois: Dictionary = _sem_tempo(gs.para_save())
	checar(antes.permanent == depois.permanent and depois.career.get("fame", 0) == antes.career.get("fame", 0) and depois.career.get("fight_day", 0) == antes.career.get("fight_day", 0), "T3: Legado, FAMA e dias iguais")
	checar(not gs.aquecido() and gs.esconderijo().trophies[1].state == "empty" and gs.capuz_viseira_opcao().is_empty(), "T3: sem troféu, sem capuz")
	for k in ["_rng_evento", "_rng_fala", "_rng_sucessao", "_rng_treino"]:
		checar(gs.get(k).state == rngs[k], "T3: o Ringue nao mexe em %s" % k)
	var q: Array = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q[0].revenge and q[0].fighter == CAMPEAO, "T3: REVANCHE no cartao")
	_liberar(gs)


# ---------------------------------------------------------------- T4, T5: vencer e os prêmios
func _teste_vencer_e_premios() -> void:
	var gs := _novo_campeao("r8b4_t4")
	var salvos := [0]
	gs.salvo.connect(func(_t): salvos[0] += 1)
	var original: float = float(_campeao_dado(gs).challenge.min_life)
	_campeao_dado(gs).challenge["min_life"] = 5.0  # desafio impossivel nesta copia dos dados
	var l: Dictionary = _noite(gs, CAMPEAO, "time", GRANDE)
	var pr: Dictionary = l.night_prize
	checar_igual(salvos[0], 1, "T4: uma gravacao so")
	checar(pr.win and pr.champion and pr.step_won == 3 and pr.key_advanced and pr.dossier_new and not pr.challenge_done, "T4: venceu: DEGRAU 3, ficha, sem desafio")
	checar(pr.trophy_new == "normal" and pr.press_title_new and pr.press_title == "CAMPEÃO DO RINGUE DA LUA" and not pr.hood_new and pr.hood_line == "", "T4: troféu normal, título da imprensa, sem capuz")
	checar(pr.trophy_line != "" and pr.press_title_line.contains("CAMPEÃO DO RINGUE DA LUA") and pr.menu_mark_text == "FECHOU O AÇOUGUE DA LUA", "T4: linhas do aviso")
	checar(gs.ringue_degrau() == 4 and gs.esconderijo().ringue.closed and int(_ficha(gs, CAMPEAO).first_win_campaign) == 12, "T4: chave fechada (degrau 4)")
	var dz: Array = gs.dossie_ringue()
	checar(dz[2].known and dz[2].name == "DERMEVAL NOGUEIRA" and dz[2].nickname == "O AÇOUGUEIRO" and dz[2].rap_sheet.contains("AÇOUGUE") and dz[2].press_title == "CAMPEÃO DO RINGUE DA LUA", "T4: ficha com o nome real e o título")
	checar(dz[2].stamp.contains("12") and dz[2].headline != "" and dz[2].witness != "" and dz[2].clipping == "AÇOUGUEIRO FECHA O TELHADO", "T4: carimbo, manchete, testemunha e recorte")
	var tr: Dictionary = gs.esconderijo().trophies[1]
	checar(tr.state == "normal" and tr.sprite == "trophy_ringue_gancho" and tr.name == "GANCHO DA CÂMARA FRIA" and gs.esconderijo().trophies[0].id != tr.id, "T4: troféu normal no lugar 1 (o 0 e do Apagao)")
	checar(gs.parede_menu().has("ringue"), "T4: camada ringue na parede do menu")
	var q: Array = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q.size() == 1 and q[0].challenge_only and q[0].fighter == CAMPEAO, "T4: so o cartao DESAFIO do campeao no quadro")
	checar(gs.capuz_viseira_opcao().is_empty() and gs.capuz_info().get("variant", "") == "", "T4: sem o desafio, sem capuz de viseira")
	checar_igual(gs.lenda_fala_pendente(), 7, "T4: Osmar 7 devido")
	# T5: de novo, cumprindo o desafio
	_campeao_dado(gs).challenge["min_life"] = original
	var l5: Dictionary = _noite(gs, CAMPEAO, "time", GRANDE)
	var p5: Dictionary = l5.night_prize
	checar(p5.win and p5.challenge_done and p5.trophy_new == "rare" and p5.hood_new and p5.hood_line == "CAPUZ NOVO: CAPUZ DE VISEIRA EMBAÇADA", "T5: desafio: troféu raro e capuz novo")
	checar(not p5.press_title_new and not p5.dossier_new and p5.step_won == 0 and p5.title != gs.texto_ui("ringue_win_title"), "T5: título e ficha só na 1a vez")
	checar(gs.esconderijo().trophies[1].state == "rare" and gs.esconderijo().trophies[1].sprite == "trophy_ringue_corrente" and gs.esconderijo().trophies[1].name == "CORRENTE DO BALCÃO", "T5: o raro troca o normal no mesmo lugar")
	checar(gs.capuz_viseira_opcao().variant == "capuz_viseira" and gs.capuz_viseira_ligado(), "T5: capuz de viseira ligado ao ganhar")
	checar(gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue").is_empty(), "T5: tudo vencido e cumprido: o cartao do Ringue some")
	var p6: Dictionary = _noite(gs, CAMPEAO, "time", GRANDE).get("night_prize", {})
	checar(p6.is_empty(), "T5: nao ha mais o que fazer (nao da para ir de novo)")
	_liberar(gs)


# ---------------------------------------------------------------- T6: o momento é só visual
func _teste_momento() -> void:
	var longa := 0
	var curta := 0
	for esc in [1.0e9, 3.0e9, 5.0e9, 1.0e12]:
		var gs := _novo_campeao("r8b4_t6_%d" % int(esc / 1.0e9))
		var jog := {"strength": esc, "agility": esc, "endurance": esc}
		_capuz(gs)
		var info: Dictionary = gs.ronda_ir("ringue", CAMPEAO)
		_aproximar(gs, "time")
		gs.atributos = jog.duplicate()
		var luta: Dictionary = gs.briga_lutar(_tatica(gs))
		var rl: float = float(gs.motor.c.round_length)
		var res: Dictionary = luta.result
		var tem: bool = not luta.blackout.is_empty()
		checar_igual(tem, float(res.t_end) > rl + 1e-9, "T6: momento so se a luta passa do fim do round 1 (esc %s, t_end %.2f)" % [esc, float(res.t_end)])
		if tem:
			longa += 1
			checar(absf(float(luta.blackout.t) - rl) < 1e-9 and luta.blackout.chains and luta.blackout.closer and absf(float(luta.blackout.dark_s) - 1.2) < 1e-9, "T6: t = fim do round 1, correntes, aproximacao, 1,2 s")
		else:
			curta += 1
		# mesmo resultado, eventos e sorteios que a mesma luta direto no motor (o momento nao entra em conta nenhuma)
		var b := _campeao_dado(gs)
		var m: Dictionary = gs.motor.lutar([esc, esc, esc], gs._beco._array(b), _tatica(gs), int(luta.seed), true)
		checar(m.win == res.win and absf(float(m.t_end) - float(res.t_end)) < 1e-9 and m.round == res.round and absf(float(m.pct_player) - float(res.pct_player)) < 1e-9, "T6: resultado = o do motor direto (o momento nao entra em conta nenhuma)")
		gs.ronda_voltar()
		_liberar(gs)
	checar(longa >= 1 and curta >= 1, "T6: o teste viu lutas com e sem o momento (%d / %d)" % [longa, curta])
	# o momento nao e dos outros degraus
	var g2 := _novo("r8b4_t6_lobo")
	checar(g2._ringue.blackout(g2.ronda_cfg.noites.ringue.fighters[0]).is_empty(), "T6: Lobo e Vampiro sem momento")
	_liberar(g2)


# ---------------------------------------------------------------- D5: capuz de viseira liga/desliga
func _teste_viseira() -> void:
	var gs := _novo_campeao("r8b4_viseira")
	checar(gs.capuz_viseira_opcao().is_empty() and not gs.definir_capuz_viseira(true) and not gs.capuz_viseira_ligado(), "viseira: sem o prêmio, nada")
	gs.permanente.black_cat["ringue"][CAMPEAO] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": true}
	var o: Dictionary = gs.capuz_viseira_opcao()
	checar(o.label == "CAPUZ" and o.variant == "capuz_viseira" and o.options.size() == 2 and o.options[0].text == "VISEIRA" and o.options[1].text == "COMUM" and o.options[0].selected, "viseira: opção CAPUZ, VISEIRA ligada por padrão")
	checar(not _bc(gs).has("hood_viseira"), "viseira: o padrão nao grava nada")
	_capuz(gs)
	checar_igual(gs.capuz_info().variant, "capuz_viseira", "viseira: capuz_info().variant")
	checar(gs.definir_capuz_viseira(false) and not gs.capuz_viseira_ligado() and gs.capuz_viseira_opcao().variant == "" and gs.capuz_viseira_opcao().options[1].selected, "viseira: desliga (COMUM)")
	checar(_bc(gs).get("hood_viseira", true) == false and gs.capuz_info().variant == "", "viseira: campo opcional false e o capuz comum")
	var s: Dictionary = gs.para_save()
	gs.aplicar_save(s)
	checar(not gs.capuz_viseira_ligado() and _bc(gs).get("hood_viseira", true) == false, "viseira: volta do save igual (desligado)")
	checar(gs.definir_capuz_viseira(true) and gs.capuz_viseira_ligado() and gs.capuz_viseira_opcao().variant == "capuz_viseira" and gs.capuz_info().variant == "capuz_viseira", "viseira: liga de novo")
	_liberar(gs)


# ---------------------------------------------------------------- Osmar 7 e 8
func _teste_osmar_8b4() -> void:
	var gs := _novo_campeao("r8b4_osmar")
	checar_igual(gs.lenda_fala_pendente(), 0, "Osmar: nada antes de vencer")
	gs.permanente.black_cat["legend_line_due"] = 3  # uma subida de nivel ja ocupa o lugar
	_campeao_dado(gs).challenge["min_life"] = 5.0
	_noite(gs, CAMPEAO, "time", GRANDE)
	checar(_bc(gs).legend_line_due == 3 and gs.lenda_fala_pendente() == 3, "Osmar: a fala do nivel ocupa o lugar; a do Ringue espera")
	gs.lenda_fala_dita(3)
	checar_igual(gs.lenda_fala_pendente(), 7, "Osmar: depois dela, a 7 (derivada do save)")
	checar_igual(gs.lenda_fala_texto(7), "ouvi corrente arrastando\nno telhado. era a lua?", "Osmar: texto da 7")
	var salvos := [0]
	gs.salvo.connect(func(_t): salvos[0] += 1)
	gs.lenda_fala_dita(7)
	checar(gs.lenda_fala_pendente() == 0 and _bc(gs).legend_lines_said == [3, 7] and salvos[0] == 1, "Osmar: dita a 7: lista [3, 7], sem pendência")
	_campeao_dado(gs).challenge["min_life"] = 0.8
	_noite(gs, CAMPEAO, "time", GRANDE)
	checar_igual(gs.lenda_fala_pendente(), 8, "Osmar: desafio cumprido = a 8")
	checar_igual(gs.lenda_fala_texto(8), "alguém lavou o telhado.\ncheiro de câmara fria.", "Osmar: texto da 8")
	gs.lenda_fala_dita(8)
	checar(gs.lenda_fala_pendente() == 0 and _bc(gs).legend_lines_said == [3, 7, 8], "Osmar: 1 vez cada")
	var lines_seen := JSON.stringify(gs.escola.get("lines_seen", {}))
	gs.lenda_fala_dita(9)
	checar_igual(JSON.stringify(gs.escola.get("lines_seen", {})), lines_seen, "Osmar: nada entra em lines_seen")
	_liberar(gs)


# ---------------------------------------------------------------- T7, T8, T9: o James liga as tramas
## O James preparado a 1 luta (como o do test_fase8b2), com o campeão vencido (ou não) e o respeito dado (ou não).
func _no_james(nome: String, campeao_vencido: bool, respeito: bool) -> Node:
	var gs := _novo_campeao(nome)
	if campeao_vencido:
		gs.permanente.black_cat["ringue"][CAMPEAO] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false}
	gs.indice_escada = 12
	gs.local_id = "center"
	gs.permanente["regional_belts"] = 1
	gs.permanente["elite_reached"] = true
	gs.permanente["elite_campaign"] = 3
	gs.atributos = {"strength": 1.0e13, "agility": 1.0e13, "endurance": 1.0e13}
	gs.fight_day = 1
	gs.segundos_campanha = 1.0e9
	if respeito:
		gs._escola._gravar_marco("rival_respect", {}, false)
	return gs


func _teste_james() -> void:
	# T7: campeao vencido, sem respeito: nada
	var a := _no_james("r8b4_t7", true, false)
	checar(not a.james_ringue_pendente(), "T7: sem respeito nao ha pendencia")
	var ia: Dictionary = a.lutar()
	checar(not ia.intro_lines.has("rival_jr_ringue") and not bool(_bc(a).get("james_ringue_said", false)) and a.james_ringue_recorte().is_empty(), "T7: nenhuma fala nova, nenhum recorte")
	# T8: campeao + respeito: 1 balao a mais, 1 vez
	var b := _no_james("r8b4_t8", true, true)
	var c := _no_james("r8b4_t8c", false, true)  # gêmeo: sem o campeão
	checar(b.james_ringue_pendente() and not c.james_ringue_pendente(), "T8: pendente so com o campeao vencido")
	var rng_antes: Dictionary = {}
	for k in RNGS:
		rng_antes[k] = b.get(k).state
	var ib: Dictionary = b.lutar()
	var ic: Dictionary = c.lutar()
	checar(ib.intro_lines.size() == ic.intro_lines.size() + 1 and ib.intro_lines[-1] == "rival_jr_ringue" and ib.intro_falas[-1].text == "vi um sujeito de capuz\nno Ringue. luta igual a vocês." and ib.intro_falas[-1].speaker == "rival", "T8: 1 balao fixo a mais, depois das falas de entrada")
	checar(ib.intro_lines.slice(0, ic.intro_lines.size()) == ic.intro_lines, "T8: as falas de sempre continuam na frente, iguais")
	checar(_bc(b).get("james_ringue_said", false) == true and not b.james_ringue_pendente(), "T8: james_ringue_said gravado no LUTAR")
	checar(b.james_ringue_recorte().headline == b.texto_ui("ringue_james_headline") and b.james_ringue_recorte().headline != "" and b.james_ringue_recorte().source.contains("NEM EU PERGUNTEI") and b.esconderijo().ringue.james_clipping == b.james_ringue_recorte(), "T8: recorte no Dossiê")
	checar(c.james_ringue_recorte().is_empty(), "T8: quem nao venceu o campeao nao ve o recorte")
	for k in RNGS:
		checar(b.get(k).state == c.get(k).state, "T8: %s igual com e sem a fala" % k)
	checar_igual(JSON.stringify(b.rival_spoke), JSON.stringify(c.rival_spoke), "T8: rival_spoke igual")
	checar_igual(JSON.stringify(b.escola.rival), JSON.stringify(c.escola.rival), "T8: placar do James igual")
	checar_igual(JSON.stringify(b.escola.get("lines_seen", {})), JSON.stringify(c.escola.get("lines_seen", {})), "T8: school.lines_seen igual")
	checar_igual(JSON.stringify(_sem_tempo(b.para_save())), JSON.stringify(_sem_tempo(c.para_save())), "T8: o resto do save igual (so black_cat muda)")
	b.concluir_luta()
	b.rival_spoke["before_nac"] = false  # "campanha nova": o James fala de novo, mas a do Ringue nao repete
	var ib2: Dictionary = b.lutar() if b.pode_lutar() else {}
	checar(not ib2.get("intro_lines", []).has("rival_jr_ringue"), "T8: 1 vez so na linhagem")
	# T9: respeito so depois do campeao
	var d := _no_james("r8b4_t9", true, false)
	d.lutar()
	checar(not _bc(d).get("james_ringue_said", false), "T9: sem respeito a fala espera")
	d.rival_spoke["before_nac"] = false
	d._escola._gravar_marco("rival_respect", {}, false)
	checar(d.james_ringue_pendente(), "T9: com o respeito, fica pendente")
	var id9: Dictionary = d._nacional.falas_da_luta(false)
	checar(id9.intro_lines.has("rival_jr_ringue") and _bc(d).get("james_ringue_said", false) == true, "T9: a fala vem na 1a luta com o James depois do respeito")
	for g in [a, b, c, d]:
		_liberar(g)


# ---------------------------------------------------------------- T10: VOLTE MAIS FORTE
func _teste_volte_mais_forte() -> void:
	var gs := _novo_campeao("r8b4_t10")
	_capuz(gs)
	gs.ronda_ir("ringue", CAMPEAO)
	_aproximar(gs, "time")
	gs.atributos = PEQUENO.duplicate()
	gs._beco._b["previa"] = {}
	var p: Dictionary = gs.briga_previa()
	var t := _tatica(gs)
	checar(int(p.challenge.by_tactic[t]) == 0 and p.challenge.line_by_tactic[t] == "VOLTE MAIS FORTE", "T10: desafio 0%: VOLTE MAIS FORTE (numero segue 0)")
	gs.ronda_voltar()
	gs.permanente.black_cat["ringue"][VAMPIRO].won = 0
	var g2 := _novo("r8b4_t10b")
	_capuz(g2)
	g2.ronda_ir("ringue", LOBO)
	_aproximar(g2, "time")
	g2.atributos = PEQUENO.duplicate()
	var p2: Dictionary = g2.briga_previa()
	checar(p2.challenge.line_by_tactic[t] == "VOLTE MAIS FORTE", "T10: vale para qualquer cartao do Ringue (o Lobo)")
	g2.ronda_voltar()
	var g3 := _novo_campeao("r8b4_t10c")
	_capuz(g3)
	g3.ronda_ir("ringue", CAMPEAO)
	_aproximar(g3, "time")
	g3.atributos = GRANDE.duplicate()
	var p3: Dictionary = g3.briga_previa()
	var n3 := int(p3.challenge.by_tactic[t])
	checar(n3 > 0 and p3.challenge.line_by_tactic[t] == "CHANCE DO DESAFIO: %d%%" % n3, "T10: acima de 0 o numero aparece como sempre (%d%%)" % n3)
	g3.ronda_voltar()
	# fora do Ringue (briga de beco) o texto nao muda
	for g in [gs, g2, g3]:
		_liberar(g)


# ---------------------------------------------------------------- T11: save sujo
func _teste_save_8b4() -> void:
	var gs := _novo("r8b4_t11")
	var base: Dictionary = gs.para_save()
	var s1: Dictionary = base.duplicate(true)
	s1.permanent.black_cat["ringue"] = {CAMPEAO: {"won": 1, "lost": 2, "first_win_campaign": 9, "challenge": true}}
	s1.permanent.black_cat["james_ringue_said"] = true
	s1.permanent.black_cat["hood_viseira"] = false
	s1.permanent.black_cat["legend_line_due"] = 9
	s1.permanent.black_cat["legend_lines_said"] = [7, 8, 9, 7, "x"]
	gs.aplicar_save(s1)
	var r: Dictionary = _bc(gs).get("ringue", {})
	checar(int(r.get(LOBO, {}).get("won", 0)) == 1 and int(r.get(VAMPIRO, {}).get("won", 0)) == 1 and int(r[CAMPEAO].won) == 1, "T11: campeao vencido sem o Lobo e o Vampiro: os dois viram vencidos")
	checar(gs.avisos.any(func(x): return str(x).contains("sem vencer o anterior")), "T11: aviso do degrau consertado")
	checar(_bc(gs).get("james_ringue_said", false) == true and _bc(gs).get("hood_viseira", true) == false and not gs.capuz_viseira_ligado(), "T11: james_ringue_said e hood_viseira validos mantidos")
	checar(not _bc(gs).has("legend_line_due") and _bc(gs).legend_lines_said == [7, 8], "T11: legend_line_due 9 some; legend_lines_said 7 e 8 valem (sem repetir)")
	var s2: Dictionary = base.duplicate(true)
	s2.permanent.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": true}}
	s2.permanent.black_cat["james_ringue_said"] = true
	s2.permanent.black_cat["hood_viseira"] = true
	s2.permanent.black_cat["legend_line_due"] = 8
	gs.avisos.clear()
	gs.aplicar_save(s2)
	checar(not _bc(gs).has("james_ringue_said") and not _bc(gs).has("hood_viseira") and gs.avisos.size() >= 2, "T11: james_ringue_said sem o campeao e hood_viseira sem o desafio: descartados, com aviso")
	checar(_bc(gs).get("legend_line_due", 0) == 8, "T11: legend_line_due 8 vale")
	var s3: Dictionary = base.duplicate(true)
	s3.permanent.black_cat["ringue"] = {CAMPEAO: {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	s3.permanent.black_cat["hood_viseira"] = "sim"
	gs.aplicar_save(s3)
	checar(not _bc(gs).has("hood_viseira"), "T11: hood_viseira nao-booleano descartado")
	# sem nenhum campo novo o save é o de antes (v13, só opcionais)
	var s4: Dictionary = gs.para_save()
	s4.permanent.black_cat.erase("ringue")
	s4.permanent.black_cat.erase("hood_viseira")
	gs.aplicar_save(s4)
	checar(SaveStore.VERSAO_ATUAL == 13 and gs.ringue_degrau() == 1 and not gs.james_ringue_pendente(), "T11: save v13 sem os campos: tudo como antes")
	_liberar(gs)


# ---------------------------------------------------------------- T12: lutas exatas (GDScript = Python)
func _teste_python_exato_8b4() -> void:
	var cj: Variant = JSON.parse_string(ler("res://tests/data/fase8b4_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase8b4_casos.json existe (rode tools/sim/fase8b4_exportar.py)")
		return
	var gs := _novo("r8b4_casos")
	var gym := GymData.carregar()
	var b := _campeao_dado(gs)
	var casos: Array = cj.exatos
	var iguais := 0
	var primeira := ""
	var soma := 0.0
	var desafios_ok := 0
	for c in casos:
		var m := Luta.new(gs.lutas)
		if str(c.arte) != "":
			m.passiva = gym.arte(str(c.arte)).get("passive" if int(c.passiva) == 1 else "passive_2").duplicate(true)
		var adv: Array = [b.strength, b.agility, b.endurance, b.passive]
		var r := m.lutar_com_sorteios(c.jog, adv, str(c.tatica), PackedFloat64Array(c.draws), true)
		var fim: String = str(r.get("finish", "damage" if r.ko else "points"))
		var erro := ""
		if r.win != c.win or r.ko != c.ko or fim != str(c.finish):
			erro = "resultado (win/ko/finish)"
		elif absf(r.t_ko - c.t_ko) > 1e-9 or absf(r.t_end - c.t_end) > 1e-9:
			erro = "t_ko/t_end"
		elif absf(float(r.pct_player) - float(c.pct[0])) > 1e-9 or absf(float(r.pct_opponent) - float(c.pct[1])) > 1e-9:
			erro = "% de vida"
		elif r.draws_used != c.draws.size() or r.events.size() != c.events.size():
			erro = "sorteios ou numero de eventos"
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s, %s)" % [erro, c.lutador, c.arte, c.tatica]
		soma += absf(m.chance(c.jog, adv, str(c.tatica), 200) - float(c.chance_200))
		if bool(gs._beco._cumpriu(b, r, "time")) == bool(c.challenge_done):
			desafios_ok += 1
	checar_igual(iguais, casos.size(), "T12: GDScript = Python em %d lutas (campeao x 7 regras x 3 atributos x taticas)%s" % [casos.size(), "" if primeira == "" else " | 1a falha: " + primeira])
	checar(soma / float(casos.size()) <= 0.04, "T12: previa de 200 sementes = a do Python (erro medio %.4f)" % (soma / float(casos.size())))
	checar_igual(desafios_ok, casos.size(), "T12: desafio (80 por cento da vida) cumprido igual ao Python")
	_liberar(gs)


# ---------------------------------------------------------------- T13: prévia honesta
func _teste_previa_honesta_8b4() -> void:
	var gs := _novo_campeao("r8b4_honesta")
	var b := _campeao_dado(gs)
	var adv: Array = gs._beco._array(b)
	for esc in [2.4e9, 3.0e9]:
		var jog := [esc, esc * 0.9, esc * 1.0]
		var t := _tatica(gs)
		var prev: float = gs.motor.chance(jog, adv, t, 200)
		var ganhou := 0
		for i in 1000:
			if bool(gs.motor.lutar(jog, adv, t, 5000 + i, true).win):
				ganhou += 1
		checar(absf(float(ganhou) / 1000.0 - prev) <= 0.05, "T13: 1.000 lutas: vitoria real %.1f%% a +-5 pontos da previa %.1f%% (esc %s)" % [ganhou / 10.0, prev * 100.0, esc])
	_liberar(gs)


# ---------------------------------------------------------------- T16: quem vai ao Ringue (até o campeão) = quem só faz SUSTO
func _corrida_campeao(nome: String, ringue: bool) -> Dictionary:
	var gs := _novo_campeao(nome)
	gs.geradores[gs.dados.geradores[0].id] = 3
	var vez := 0
	for _i in 1500:
		gs.tick(1.0)
		if not gs.capuz_info().get("clickable", false):
			continue
		var alvo := ""
		if ringue:
			alvo = gs._ringue.proximo()
			if alvo == "":
				for f in gs.ronda_cfg.noites.ringue.fighters:
					if not bool(f.hidden) and gs._beco.so_desafio(str(f.id)):
						alvo = str(f.id)
						break
		if alvo != "":
			vez += 1
			gs.ronda_ir("ringue", alvo)
			_aproximar(gs, "scare" if vez % 2 == 0 else "time")
			var guardados: Dictionary = gs.atributos.duplicate()
			gs.atributos = (PEQUENO if vez % 3 == 1 else GRANDE).duplicate()
			gs.briga_lutar(_tatica(gs))
			gs.atributos = guardados
			gs.ronda_voltar()
		else:
			gs.ronda_ir()
			gs.ronda_jogo().sustos = 1
			gs.ronda_concluir()
			gs.ronda_voltar()
		# o Osmar fala (canal sem sorteio): a sala o mostra e o jogador fecha
		var n: int = gs.lenda_fala_pendente()
		if n > 0:
			gs.lenda_fala_dita(n)
	var e: Dictionary = _sem_tempo(gs.para_save())
	var r := {"save": JSON.stringify(e, "", true), "ringue": _bc(gs).get("ringue", {}).duplicate(true), "falas": _bc(gs).get("legend_lines_said", [])}
	for k in RNGS:
		r[k] = gs.get(k).state
	_liberar(gs)
	return r


func _teste_quem_vai_ao_ringue_igual_8b4() -> void:
	var a := _corrida_campeao("r8b4_igual_a", false)
	var b := _corrida_campeao("r8b4_igual_b", true)
	checar(b.ringue.has(CAMPEAO) and (int(b.ringue[CAMPEAO].won) + int(b.ringue[CAMPEAO].lost)) >= 1, "T16: B lutou contra o campeao")
	checar(a.ringue.size() == 2 and not a.ringue.has(CAMPEAO), "T16: A so em SUSTOs (so os 2 degraus que ja tinha)")
	checar(a.save == b.save, "T16: mesma campanha: save igual campo a campo (sem black_cat e capuz), mesmo com o campeao e o Osmar")
	for k in RNGS:
		checar(a[k] == b[k], "T16: sorteio %s igual" % k)
