extends "res://tests/test_base.gd"
## Fase 8b3 (Ringue da Lua: a chave): dados e textos, nível 6 da lenda, 3 travas (uma por vez), quadro e Dossiê, noite (IR, prévia, LUTAR com
## gravação única), degraus, prêmios e estilos, falas do Osmar (cl_lenda_1..6) por canal próprio, save sujo/antigo, casos exatos do Python (T13),
## prévia honesta (T14), "quem vai ao Ringue = quem só faz SUSTO" (T18) e a camada de rua da lenda 6.
## Casos T1-T20 de docs/fases/fase8b3-design.md §12 (T17 é a foto: tools/refatoracao/foto.gd). Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const LOBO := "opp_ringue_lobo"
const VAMPIRO := "opp_ringue_vampiro"
const CAMPEAO := "opp_ringue_campeao"
const RNGS := ["rng", "_rng_evento", "_rng_fala", "_rng_sucessao", "_rng_treino"]


func rodar_testes() -> void:
	_teste_dados_e_textos()
	_teste_lenda_6()
	_teste_travas()
	_teste_quadro_e_dossie()
	_teste_perder_e_degraus()
	_teste_desafios_e_estilos()
	_teste_previa_honesta()
	_teste_python_exato()
	_teste_gravacao_unica()
	_teste_osmar()
	_teste_save()
	_teste_quem_vai_ao_ringue_igual()


func _LV(i: int) -> int:
	return int(RondaData.carregar().niveis[i])


## Linhagem pronta: lenda 6 (120), os 3 bandidos e o Apagão vencidos, cinturão do Vale e cinturão nacional. Cada trava pode ser tirada.
func _novo(nome: String, lenda: int = -1, apagao: bool = true, nacional: int = 1) -> Node:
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
	gs.permanente["career_number"] = 12
	gs.permanente["regional_belts"] = 1
	if nacional > 0:
		gs.permanente["national_belts"] = nacional
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	gs.escola.milestones["regional_league_opened"] = {"campaign": 8, "version": 1}
	if lenda < 0:
		lenda = _LV(5)
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var bc := {"legend": lenda, "rounds": 20, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley}
	if apagao:
		bc["boss"] = {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	gs.permanente["black_cat"] = bc
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _capuz(gs: Node) -> bool:
	for _i in 420:
		if gs.capuz_info().get("clickable", false):
			return true
		gs.tick(1.0)
	return false


func _aproximar(gs: Node, como: String) -> void:
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 1 if como == "scare" else 0
	j.vistos = 1 if como == "seen" else 0
	j.fase = "fim"
	gs.tick(0.01)


func _tatica(gs: Node) -> String:
	return str(gs.lutas.taticas[0].id)


func _bc(gs: Node) -> Dictionary:
	return gs.permanente.get("black_cat", {})


func _ficha(gs: Node, id: String) -> Dictionary:
	return _bc(gs).get("ringue", {}).get(id, {})


func _sem_tempo(s: Dictionary) -> Dictionary:
	s.permanent.erase("black_cat")
	for k in ["black_cat_hood", "play_seconds", "campaign_seconds", "training_invite"]:
		s.career.erase(k)
	return s


## Uma noite do Ringue inteira com os atributos dados (restaura os da carreira). Devolve a luta ({} se não pôde ir).
func _noite(gs: Node, id: String, como: String, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("ringue", id).is_empty():
		return {}
	_aproximar(gs, como)
	var guardados: Dictionary = gs.atributos.duplicate()
	gs.atributos = atributos.duplicate()
	var info: Dictionary = gs.briga_lutar(_tatica(gs))
	gs.atributos = guardados
	gs.ronda_voltar()
	return info


# ---------------------------------------------------------------- dados e textos
func _teste_dados_e_textos() -> void:
	var gs := _novo("r8b3_dados")
	var cfg: RondaData = gs.ronda_cfg
	checar(cfg.avisos.is_empty(), "ronda.json sem avisos do validador (%s)" % str(cfg.avisos))
	checar_igual(str(cfg.ordem), str(["scare", "alley", "ringue", "world"]), "night_order: scare, alley, ringue, world (10a)")
	var n: Dictionary = cfg.noites.ringue
	checar(n.kind == "ringue_fight" and n.disponivel and n.arena == "arena_ringue" and float(n.entrance_s) == 1.5, "noite ringue lida")
	checar_igual(n.requires, {"legend_level": 6, "boss_won": "apagao", "national_belts_min": 1}, "requires das 3 travas")
	var fs: Array = n.fighters
	checar(fs.size() == 3 and fs[0].id == LOBO and fs[1].id == VAMPIRO and fs[2].id == CAMPEAO and not bool(fs[2].hidden) and not bool(fs[0].hidden), "3 degraus; o 3o (campeão) ligado na 8b4")
	checar_igual([fs[0].step, fs[1].step, fs[2].step], [1, 2, 3], "ordem da chave = step")
	checar(fs[0].strength == 2.0e9 and fs[0].agility == 1.0e9 and fs[0].endurance == 3.0e9, "Lobo 2,0/1,0/3,0B")
	checar(absf(fs[1].strength - 1.225e9) < 1.0 and absf(fs[1].agility - 2.45e9) < 1.0 and absf(fs[1].endurance - 2.275e9) < 1.0, "Vampiro 1,225/2,45/2,275B")
	checar_igual(str(fs[0].passive.id), "adv_wide_base", "Lobo: Base larga")
	checar_igual(str(fs[1].passive.id), "adv_blindado", "Vampiro: Blindado")
	checar(fs[0].challenge.type == "early_finish" and fs[0].challenge.max_round == 2, "desafio do Lobo: 2 rounds")
	checar(fs[1].challenge.type == "clean_win" and absf(float(fs[1].challenge.min_life) - 0.7) < 1.0e-9, "desafio do Vampiro: 70% da vida")
	checar(fs[0].style.id == "ringue_rasgado" and fs[1].style.id == "ringue_vinho", "estilos do Ringue lidos (opção existe no disciples.json)")
	checar_igual(str(cfg.noites.alley.legend), str(n.legend), "lenda da noite = a da briga (1 a 4)")
	checar(int(n.legend.floor) + int(n.legend.per_scare) + int(n.legend.win) == 4, "melhor noite do Ringue = 4 (nunca passa dos 5 do SUSTO)")
	var vistos := 0
	for f in fs:
		if bool(f.hidden):
			continue
		for k in ["name", "nickname", "anon", "entrance_banner", "transform_line"]:
			vistos += 1 if gs.texto_ui(str(f[k]), "") != "" else 0
		for k in ["rap_sheet", "headline", "witness"]:
			vistos += 1 if gs.texto_ui(str(f.dossier[k]), "") != "" else 0
		vistos += 1 if gs.texto_ui(str(f.clipping), "") != "" else 0
		vistos += 1 if gs.texto_ui(str(f.challenge.text), "") != "" else 0
		vistos += 1 if gs.texto_ui(str(f.approach.name), "") != "" else 0
	checar_igual(vistos, 3 * 11, "todos os textos dos 3 lutadores existem")
	for k in ["ringue_name", "arena_ringue_name", "ringue_lock_legend", "ringue_lock_apagao", "ringue_lock_belt", "ringue_open", "ringue_champ_hidden",
			"ringue_win_title", "ringue_win_line", "ringue_lose_sub", "ringue_key_step", "disc_opt_shorts_color_ringue_rasgado", "disc_opt_headband_color_ringue_vinho",
			"black_cat_clipping_6", "cl_lenda_1", "cl_lenda_2", "cl_lenda_3", "cl_lenda_4", "cl_lenda_5", "cl_lenda_6"]:
		checar(gs.texto_ui(k, "") != "", "texto %s existe" % k)
	checar(gs.texto_ui("ringue_lobo_entrance").contains("\n") and gs.texto_ui("ringue_vampiro_entrance").contains("\n"), "letreiros de 2 linhas")
	# critério 17: nenhuma palavra proibida nos dados de texto
	var proibido := false
	for arq in ["res://data/ui_texts.json", "res://data/ronda.json", "res://data/dialogos.json", "res://data/disciples.json"]:
		var t := ler(arq).to_lower()
		for w in ["morcego", "batman", "gotham"]:
			proibido = proibido or t.contains(w)
	checar(not proibido, "criterio 17: sem 'morcego', 'batman' nem 'gotham' nos textos do jogo (data/)")
	_liberar(gs)


# ---------------------------------------------------------------- lenda 6
func _teste_lenda_6() -> void:
	var gs := _novo("r8b3_lenda6", _LV(5) - 1)
	var cfg: RondaData = gs.ronda_cfg
	checar_igual(cfg.niveis.size(), 6, "6 niveis da lenda")
	checar_igual(int(cfg.niveis[5]), 120, "nivel 6 = lenda 120")
	checar(cfg.nivel_de(119) == 5 and cfg.nivel_de(120) == 6 and cfg.nivel_de(999) == 6, "nivel_de: 119 = 5, 120 = 6")
	var l: Dictionary = gs.lenda()
	checar(l.level == 5 and l.next_level_at == 120 and l.max_level == 6, "lenda 119: nivel 5, proximo em 120, maximo 6")
	checar(gs.texto_ui(cfg.chave_recorte(6)) == gs.texto_ui("black_cat_clipping_6") and gs.texto_ui("black_cat_clipping_6").contains("LUA"), "recorte do nivel 6 = black_cat_clipping_6")
	checar(cfg.chave_recorte(6) != cfg.chave_recorte(5), "o recorte do 6 e outro texto")
	var ruas: Array = cfg.camadas[6]
	checar_igual(ruas, ["graffiti", "banner", "kid_ears", "whole_street", "moon_vigil"], "rua do nivel 6: as do 5 + moon_vigil")
	checar_igual(cfg.camadas[5], ["graffiti", "banner", "kid_ears", "whole_street"], "rua do nivel 5 continua igual")
	checar_igual(gs._ronda._ruas().size(), 4, "com o nivel 5 a noite usa 4 camadas")
	gs.permanente["black_cat"]["legend"] = 120
	gs.permanente["black_cat"]["shown_level"] = 6
	checar_igual(gs._ronda._ruas(), ruas, "com o nivel 6 a noite usa as 5 camadas")
	var layers: Dictionary = JSON.parse_string(ler("res://assets/sprites/manifest.json")).get("minigame_layout", {}).get("ronda", {}).get("layers", {})
	checar(layers.has("moon_vigil"), "manifest conhece a camada moon_vigil")
	_liberar(gs)


# ---------------------------------------------------------------- T1-T7: as 3 travas, uma coisa por vez
func _teste_travas() -> void:
	var a := _novo("r8b3_t1", _LV(5) - 1)
	checar(not a.ringue_aberto() and a.ringue_falta() == "legend_level", "T1: lenda 119: falta legend_level")
	checar_igual(a.ringue_falta_texto(), a.texto_ui("ringue_lock_legend").replace("{n}", "6"), "T1: 'PRECISA DA LENDA 6'")
	checar(a.ringue_falta_texto().contains("LENDA 6"), "T1: o texto traz o nivel 6")
	checar(a.ronda_ir("ringue", LOBO).is_empty() and a.ronda_ativa == "", "T1: trancado: ronda_ir devolve {}")
	var b := _novo("r8b3_t2", -1, false)
	checar(b.chefe_aberto() and not b.ringue_aberto() and b.ringue_falta() == "boss_won", "T2: Apagao aberto e nao vencido: falta boss_won")
	checar_igual(b.ringue_falta_texto(), b.texto_ui("ringue_lock_apagao"), "T2: texto do Apagao")
	var c := _novo("r8b3_t3", -1, true, 0)
	checar(not c.ringue_aberto() and c.ringue_falta() == "national_belts_min", "T3: so cinturao regional: falta national_belts_min")
	checar_igual(c.ringue_falta_texto(), c.texto_ui("ringue_lock_belt"), "T3: texto do cinturao")
	# a ordem: sem as 3 mostra a lenda primeiro; sem Apagao e cinturao, o Apagao
	var o := _novo("r8b3_ordem", _LV(5) - 1, false, 0)
	checar(o.ringue_falta() == "legend_level", "ordem: lenda antes de tudo")
	o.permanente["black_cat"]["legend"] = _LV(5)
	checar(o.ringue_falta() == "boss_won", "ordem: depois o Apagao")
	o.permanente["black_cat"]["boss"] = {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	checar(o.ringue_falta() == "national_belts_min", "ordem: por ultimo o cinturao")
	o.permanente["national_belts"] = 1
	checar(o.ringue_falta() == "" and o.ringue_aberto(), "as 3 juntas: aberto")
	checar_igual(o.ringue_falta_texto(), o.texto_ui("ringue_open"), "aberto: ringue_open")
	var d := _novo("r8b3_t4")
	checar(d.ringue_aberto() and d.ringue_degrau() == 1, "T4: as 3 juntas: aberto, degrau 1")
	var q: Array = d.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q.size() == 1 and q[0].fighter == LOBO and not q[0].locked and q[0].steps_text == "DEGRAU 1 DE 3", "T4: cartao do Lobo, DEGRAU 1 DE 3")
	checar(q[0].name == d.texto_ui("ringue_lobo_anon") and q[0].key.size() == 3 and q[0].key[0].state == "current" and q[0].key[1].state == "next" and q[0].key[2].state == "next", "T4: anonimo (O HOMEM DO CRACHA) e a chave com o degrau 1 marcado")
	# T5: no complexo nem capuz, nem Esconderijo, nem Ringue
	d.local_id = d.elite.local
	checar(d.no_complexo() and d.ringue_falta() == "elite" and not d.ringue_aberto(), "T5: no complexo o Ringue esta fechado (local checado antes das travas)")
	checar(d.ronda_ir("ringue", LOBO).is_empty(), "T5: ronda_ir no complexo devolve {}")
	checar(d.quadro_noite().all(func(x: Dictionary) -> bool: return x.night != "ringue"), "T5: sem cartao do Ringue no complexo")
	checar(d.capuz_visivel() == "" and d.lenda_fala_pendente() == 0, "T5: sem capuz e sem fala devida no complexo")
	# T6: chave desconhecida no requires
	var ruim: Dictionary = JSON.parse_string(ler("res://data/ronda.json"))
	ruim.nights.ringue.requires["inventada"] = 1
	var caminho := pasta_limpa("r8b3_t6") + "ronda_ruim.json"
	escrever(caminho, JSON.stringify(ruim))
	var r := RondaData.carregar(caminho)
	checar(not r.noites.ringue.disponivel and r.avisos.any(func(x): return str(x).contains("inventada")), "T6: chave desconhecida: Ringue indisponivel, com aviso")
	var e := _novo("r8b3_t6b")
	e.ronda_cfg = r
	checar(not e.ringue_aberto() and e.ringue_falta() == "unavailable" and e.ronda_ir("ringue", LOBO).is_empty(), "T6: indisponivel no jogo")
	# T7: Apagao trancado = nenhum cartao do Ringue
	var f := _novo("r8b3_t7", 100, false, 0)
	checar(not f.chefe_aberto() and f.quadro_noite().all(func(x: Dictionary) -> bool: return x.night != "ringue"), "T7: Apagao trancado: nenhum cartao do Ringue no quadro")
	checar(f.esconderijo().ringue.visible == false, "T7: esconderijo().ringue.visible = false")
	var g := _novo("r8b3_trancado", _LV(5) - 1)
	var qt: Array = g.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(qt.size() == 1 and qt[0].locked and qt[0].name == g.texto_ui("node_sealed_name") and qt[0].missing_text == g.ringue_falta_texto(), "Apagao aberto, Ringue trancado: RINGUE DA LUA '???' + a 1a trava")
	# o cartao do Ringue entra no quadro mesmo sem o capuz de hoje? (so o quadro) e nao depende do discipulo
	var h := _novo("r8b3_discipulo")
	h.atributos = {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	checar(h.ringue_aberto(), "o Ringue nao depende do discipulo atual (discipulo fraco tambem abre)")
	for gg in [a, b, c, o, d, e, f, g, h]:
		_liberar(gg)


# ---------------------------------------------------------------- quadro, Esconderijo, Dossiê
func _teste_quadro_e_dossie() -> void:
	var gs := _novo("r8b3_dossie")
	var dz: Array = gs.dossie_ringue()
	checar(dz.size() == 3 and dz[0].fighter == LOBO and not dz[0].known and dz[0].name == "???" and dz[0].rap_sheet == "", "Dossie: 3 fichas, a 1a fechada")
	checar(dz[1].missing_text.contains("???") and not dz[2].hidden and dz[2].missing_text.contains("???"), "Dossie: 2a e 3a 'VENCA ??? PRIMEIRO' (campeao ligado na 8b4)")
	var es: Dictionary = gs.esconderijo()
	checar(es.ringue.visible and es.ringue.open and es.ringue.step == 1 and es.ringue.dossier.size() == 3 and es.ringue.key.size() == 3, "esconderijo().ringue completo")
	# vence o Lobo: ficha aberta e a chave passa ao 2
	gs.permanente.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false}}
	dz = gs.dossie_ringue()
	checar(dz[0].known and dz[0].name == "CLÓVIS BARRETO" and dz[0].nickname == "O LOBO DO CONDOMÍNIO" and dz[0].rap_sheet.contains("SÍNDICO") and dz[0].stamp.contains("12"), "ficha do Lobo aberta com carimbo")
	checar(dz[0].headline != "" and dz[0].witness != "" and dz[0].clipping != "", "ficha: manchete, testemunha e recorte curto")
	checar(gs.ringue_degrau() == 2 and gs.esconderijo().ringue.key[0].state == "won" and gs.esconderijo().ringue.key[1].state == "current", "chave: Lobo vencido, Vampiro atual")
	var q: Array = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q.size() == 2 and q[0].fighter == VAMPIRO and q[0].steps_text == "DEGRAU 2 DE 3" and q[1].challenge_only and q[1].fighter == LOBO, "quadro: Vampiro (DEGRAU 2 DE 3) e o DESAFIO do Lobo")
	# T12: vence os 2
	gs.permanente.black_cat["ringue"][VAMPIRO] = {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": true}
	gs.permanente.black_cat["ringue"][LOBO]["challenge"] = true
	q = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q.size() == 1 and not q[0].hidden and not q[0].locked and q[0].fighter == CAMPEAO and q[0].step == 3 and q[0].steps_text == "DEGRAU 3 DE 3", "T12: Lobo e Vampiro vencidos e cumpridos: so o cartao do campeao (8b4)")
	checar(gs.ringue_degrau() == 3, "T12: degrau 3")
	dz = gs.dossie_ringue()
	checar(not dz[2].hidden and not dz[2].known and dz[2].missing_text == "" and dz[1].known and dz[1].name == "LÚCIO VESPERTINO", "T12: 3a ficha ainda anonima; Vampiro aberto")
	_liberar(gs)


# ---------------------------------------------------------------- T8, T9, T11: perder e degraus
func _teste_perder_e_degraus() -> void:
	var gs := _novo("r8b3_perder")
	var antes: Dictionary = _sem_tempo(gs.para_save())
	var hood: float = 0.0
	checar(_capuz(gs), "capuz no prego")
	var estados := {}
	for k in RNGS:
		estados[k] = gs.get(k).state
	var antes2: Dictionary = _sem_tempo(gs.para_save())  # depois do relogio andar: so a carreira que nao tem a ver com a noite
	hood = gs.capuz.hood_s
	var salvos := [0]
	gs.salvo.connect(func(_t): salvos[0] += 1)
	var info: Dictionary = gs.ronda_ir("ringue", LOBO)
	checar(not info.is_empty() and info.night == "ringue" and info.kind == "ringue_fight" and info.fighter == LOBO and info.step == 1 and gs.ronda_ativa == "ringue", "IR: noite ringue, congelada")
	checar(info.entrance_banner.contains("\n") and absf(float(info.entrance_s) - 1.5) < 1.0e-9 and info.arena == "arena_ringue" and info.spot == "telhado_caixa", "IR: letreiro de 2 linhas, entrance_s 1,5, arena e ponto do telhado")
	checar(info.occurrences.size() == 1 and info.occurrence_names[0] == gs.texto_ui("ringue_occ_lobo_anon") and info.transform_line != "", "IR: 1 ocorrencia (anonima) e a fala da transformacao")
	var tr: Dictionary = info.transform
	checar(tr.entrance == "opp_ringue_lobo_entrance" and tr.transform == "opp_ringue_lobo_transform" and tr.peak_frame == 5 and tr.hold_peak and tr.frame_size == [128, 136] and tr.pivot == [64, 130], "IR: folhas de entrada/transformacao, peak_frame 5, 128x136 pivo 64,130")
	checar_igual(gs.briga_estado().night, "ringue", "briga_estado().night")
	gs.tick(5.0)  # o relogio da sala nao anda
	checar(absf(float(gs.capuz.hood_s) - hood) < 1.0e-9, "relogio parado durante o Ringue")
	_aproximar(gs, "time")
	checar(gs.briga_estado().fase == "previa", "aproximacao acabou: previa")
	var p: Dictionary = gs.briga_previa()
	checar(p.night == "ringue" and p.opponent.name == gs.texto_ui("ringue_lobo_anon") and p.opp_passive_id == "adv_wide_base" and p.challenge.type == "early_finish", "previa: anonimo, passiva e desafio do Lobo")
	checar(p.challenge.by_tactic.size() == gs.lutas.taticas.size(), "previa: chance do desafio por tatica")
	gs.atributos = PEQUENO.duplicate()
	var luta: Dictionary = gs.briga_lutar(_tatica(gs))
	checar_igual(salvos[0], 1, "T8: uma gravacao so")
	var pr: Dictionary = luta.night_prize
	checar(not pr.win and pr.night == "ringue" and pr.revenge and pr.sub == gs.texto_ui("ringue_lose_sub") and pr.legend_gain == 1 and not pr.step_won, "T8: perdeu: saiu mancando, REVANCHE, lenda +1")
	checar(luta.night == "ringue" and luta.arena == "arena_ringue" and luta.art.opponent == LOBO and luta.art.entrance == "opp_ringue_lobo_entrance", "luta: arena e arte do Ringue")
	gs.ronda_voltar()
	var f := _ficha(gs, LOBO)
	checar(int(f.lost) == 1 and int(f.won) == 0 and gs.ringue_degrau() == 1, "T8: lost +1, degrau 1")
	checar(gs.capuz.open == "" and absf(float(gs.capuz.next_at) - (hood + float(gs.ronda_cfg.capuz.interval_s))) < 1.0e-6, "T8: capuz gasto, proximo em +intervalo")
	var q: Array = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q[0].revenge and q[0].fighter == LOBO, "T8: REVANCHE no cartao")
	var depois: Dictionary = _sem_tempo(gs.para_save())
	checar(JSON.stringify(depois.career.get("fight_day", 0)) == JSON.stringify(antes2.career.get("fight_day", 0)) and depois.career.get("fame", 0) == antes2.career.get("fame", 0), "T8: dias e FAMA iguais")
	checar(not gs.aquecido() and depois.permanent.get("legacy", 0) == antes2.permanent.get("legacy", 0), "T8: Legado e AQUECIDO iguais")
	for k in ["_rng_evento", "_rng_fala", "_rng_sucessao", "_rng_treino"]:
		checar(gs.get(k).state == estados[k], "T8: o Ringue nao mexe em %s" % k)
	checar(antes.permanent == depois.permanent, "T8: permanente igual fora do Gato Preto")
	# T9: vence o Lobo sem o desafio (desafio impossivel nesta copia dos dados)
	gs.ronda_cfg.noites.ringue.fighters[0].challenge["max_round"] = 0
	var l9: Dictionary = _noite(gs, LOBO, "time", GRANDE)
	var p9: Dictionary = l9.night_prize
	checar(p9.win and p9.step_won == 1 and p9.key_advanced and p9.dossier_new and p9.title == gs.texto_ui("ringue_win_title") and p9.line == gs.texto_ui("ringue_win_line"), "T9: venceu o Lobo: DEGRAU VENCIDO, ficha, chave avanca")
	checar(not p9.challenge_done and p9.style_unlocked == "" and not gs.estilo_liberado("ringue_rasgado"), "T9: sem o desafio, sem estilo")
	checar(gs.ringue_degrau() == 2 and gs.dossie_ringue()[0].known and int(_ficha(gs, LOBO).first_win_campaign) == 12, "T9: degrau 2 e ficha aberta (campanha 12)")
	var q9: Array = gs.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue")
	checar(q9.size() == 2 and q9[0].fighter == VAMPIRO and q9[1].challenge_only and q9[1].fighter == LOBO and p9.legend_gain == 3, "T9: cartao do Vampiro + cartao DESAFIO do Lobo (lenda +3)")
	# T11: perder do Vampiro: degrau continua 2
	_noite(gs, VAMPIRO, "time", PEQUENO)
	checar(gs.ringue_degrau() == 2 and int(_ficha(gs, VAMPIRO).lost) == 1 and int(_ficha(gs, VAMPIRO).won) == 0 and int(_ficha(gs, LOBO).won) == 1, "T11: perder do Vampiro: degrau 2, Lobo continua vencido")
	# nunca mais que 4 de lenda, nem menos que 1
	var l_antes := int(gs.lenda().legend)
	var l12: Dictionary = _noite(gs, VAMPIRO, "scare", GRANDE)
	checar(l12.night_prize.legend_gain == 4 and int(gs.lenda().legend) == l_antes + 4, "vitoria com SUSTO: lenda +4 (maximo)")
	checar(gs.ringue_degrau() == 3, "venceu os dois: degrau 3 (o '???')")
	_liberar(gs)


# ---------------------------------------------------------------- T10: desafios e estilos
func _teste_desafios_e_estilos() -> void:
	var gs := _novo("r8b3_estilos")
	checar(not gs.estilo_liberado("ringue_rasgado") and not gs.estilo_liberado("ringue_vinho"), "estilos fechados no comeco")
	checar(not gs.disciples.opcoes_ativas("shorts_color").has("ringue_rasgado") and not gs.disciples.opcoes_ativas("headband_color").has("ringue_vinho"), "opcoes do calcao/faixa sem os estilos do Ringue")
	var l1: Dictionary = _noite(gs, LOBO, "seen", GRANDE)
	checar(l1.night_prize.win and l1.night_prize.challenge_done and l1.night_prize.style_unlocked == "ringue_rasgado", "T10: K.O. cedo cumpre o desafio do Lobo: CALCAO RASGADO")
	checar(l1.night_prize.style_text.contains("CALÇÃO RASGADO") and bool(_ficha(gs, LOBO).challenge), "T10: texto do estilo e ficha com desafio")
	checar(gs.estilo_liberado("ringue_rasgado") and gs.disciples.opcoes_ativas("shorts_color")[-1] == "ringue_rasgado", "T10: liberado e no fim da lista do proximo discipulo")
	checar(gs.disciples._opcao("shorts_color", "ringue_rasgado").get("mark", "") == "cat", "T10: com o gato")
	# Vampiro: vencer cumpre o desafio so com 70% da vida: com vida cheia (atributos enormes) cumpre
	var l2: Dictionary = _noite(gs, VAMPIRO, "time", GRANDE)
	checar(l2.night_prize.challenge_done and l2.night_prize.style_unlocked == "ringue_vinho" and gs.estilo_liberado("ringue_vinho"), "FAIXA VINHO liberada ao vencer com vida cheia")
	checar(gs.disciples.opcoes_ativas("headband_color")[-1] == "ringue_vinho", "FAIXA VINHO no fim da lista")
	# o sorteio do discipulo nao muda: as 2 opcoes novas tem `requires`
	var d := DiscipulosData.carregar()
	d.liberado = func(_r: String) -> bool: return true
	var d0 := DiscipulosData.carregar()
	var r1 := RandomNumberGenerator.new()
	var r2 := RandomNumberGenerator.new()
	r1.seed = 77
	r2.seed = 77
	checar_igual(JSON.stringify(d.sortear(r1, [])), JSON.stringify(d0.sortear(r2, [])), "sucessao com os estilos do Ringue liberados: o rascunho e o mesmo")
	# vencer de novo sem cumprir nao tira; cumprir depois libera
	var gs2 := _novo("r8b3_estilos2")
	gs2.ronda_cfg.noites.ringue.fighters[0].challenge["max_round"] = 0
	_noite(gs2, LOBO, "time", GRANDE)
	checar(not gs2.estilo_liberado("ringue_rasgado"), "T9b: vencer sem cumprir nao libera")
	gs2.ronda_cfg.noites.ringue.fighters[0].challenge["max_round"] = 2
	var q: Array = gs2.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue" and x.challenge_only)
	checar(q.size() == 1 and q[0].fighter == LOBO, "T9b: cartao DESAFIO do Lobo no quadro")
	var l3: Dictionary = _noite(gs2, LOBO, "time", GRANDE)
	checar(l3.night_prize.challenge_done and not l3.night_prize.dossier_new and gs2.estilo_liberado("ringue_rasgado") and l3.night_prize.title != gs2.texto_ui("ringue_win_title"), "T10: cumprir depois (degrau ja vencido) libera o estilo; sem ficha nova")
	checar(gs2.quadro_noite().filter(func(x: Dictionary) -> bool: return x.night == "ringue" and x.challenge_only).is_empty(), "cumprido: o cartao DESAFIO some")
	_liberar(gs)
	_liberar(gs2)


# ---------------------------------------------------------------- T14: prévia honesta
func _teste_previa_honesta() -> void:
	for id in [LOBO, VAMPIRO]:
		var gs := _novo("r8b3_previa")
		gs.permanente.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": true}} if id == VAMPIRO else {}
		var b: Dictionary = gs._beco.lutador_ringue(id)
		var adv: Array = [b.strength, b.agility, b.endurance, b.passive]
		var tat := _tatica(gs)
		# 3 jogadores com chance de 30 a 70% (a previa usa 200 sementes: o erro de uma so e ~3 pontos)
		var escolhidos: Array = []
		for i in range(1, 61):
			var esc: float = 0.04 * i
			var j: Array = [b.strength * esc, b.agility * esc, b.endurance * esc]
			var ch: float = gs.motor.chance_detalhada(j, adv, tat).chance
			if ch >= 0.3 and ch <= 0.7 and (escolhidos.is_empty() or esc - float(escolhidos[-1][3]) >= 0.08):
				escolhidos.append([j[0], j[1], j[2], esc])
			if escolhidos.size() >= 3:
				break
		checar(escolhidos.size() >= 1, "%s: achei jogadores com chance de 30 a 70%%" % id)
		_capuz(gs)
		gs.ronda_ir("ringue", id)
		_aproximar(gs, "scare")
		var soma := 0.0
		for e in escolhidos:
			var jog: Array = [e[0], e[1], e[2]]
			gs.atributos = {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}
			gs._beco._b["previa"] = {}
			var p: Dictionary = gs.briga_previa()
			var det: Dictionary = gs.motor.chance_detalhada(jog, adv, tat)
			checar(absf(float(p.risks[tat].chance) - float(det.chance)) < 1.0e-12, "%s (x%.2f): a previa e a chance_detalhada do motor com o array dele" % [id, e[3]])
			var ganhou := 0
			for s in range(1001, 2001):
				if bool(gs.motor.lutar(jog, adv, tat, s).win):
					ganhou += 1
			var real: float = float(ganhou) / 1000.0
			soma += absf(real - float(p.risks[tat].chance))
			print("  previa %s x%.2f: previa %.1f%% real %.1f%%" % [id, e[3], float(p.risks[tat].chance) * 100.0, real * 100.0])
		checar(soma / maxf(1.0, float(escolhidos.size())) <= 0.05, "T14 %s: vitoria real (1000 lutas) a +-5 pontos da previa, em media (%.1f pontos)" % [id, 100.0 * soma / maxf(1.0, float(escolhidos.size()))])
		gs.ronda_concluir()
		gs.ronda_voltar()
		_liberar(gs)


# ---------------------------------------------------------------- T13: lutas exatas do Python
func _teste_python_exato() -> void:
	var cj: Variant = JSON.parse_string(ler("res://tests/data/fase8b3_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase8b3_casos.json existe (rode fase8b3_sim.py exportar)")
		return
	var gs := _novo("r8b3_casos")
	var gym := GymData.carregar()
	var lutadores := {}
	for f in gs.ronda_cfg.noites.ringue.fighters:
		lutadores[str(f.id)] = f
	checar_igual(int(cj.l6), int(gs.ronda_cfg.niveis[5]), "T13: o simulador usou a lenda 6 do ronda.json")
	var casos: Array = cj.exatos
	var iguais := 0
	var primeira := ""
	var soma := 0.0
	var desafios_ok := 0
	for c in casos:
		var m := Luta.new(gs.lutas)
		if str(c.arte) != "":
			m.passiva = gym.arte(str(c.arte)).get("passive" if int(c.passiva) == 1 else "passive_2").duplicate(true)
		var b: Dictionary = lutadores[str(c.lutador)]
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
	checar_igual(iguais, casos.size(), "T13: GDScript = Python em %d lutas (2 lutadores x 7 regras x 3 atributos x taticas)%s" % [casos.size(), "" if primeira == "" else " | 1a falha: " + primeira])
	checar(casos.size() >= 100, "T13: pelo menos 100 casos (%d)" % casos.size())
	checar(soma / casos.size() <= 0.04, "T13: chance de 200 sementes bate com o Python (media %.4f)" % [soma / casos.size()])
	checar_igual(desafios_ok, casos.size(), "T13: a condicao do desafio (2 rounds / 70% da vida) bate com o simulador nas mesmas lutas")
	_liberar(gs)


# ---------------------------------------------------------------- T15: gravação única
func _teste_gravacao_unica() -> void:
	var gs := _novo("r8b3_unica")
	# fechar na aproximacao ou na previa: nada gravado
	_capuz(gs)
	var antes: Dictionary = gs.para_save()
	gs.ronda_ir("ringue", LOBO)
	checar_igual(gs.para_save().permanent, antes.permanent, "IR nao grava no permanente")
	gs.ronda_concluir()  # SAIR da aproximacao
	checar(gs.ronda_ativa == "" and not _bc(gs).has("ringue") and gs.capuz_visivel() != "", "SAIR na aproximacao: nada gravado, o capuz continua no prego")
	gs.ronda_ir("ringue", LOBO)
	_aproximar(gs, "scare")
	gs.atributos = GRANDE.duplicate()
	var salvos := [0]
	gs.salvo.connect(func(_t): salvos[0] += 1)
	var rr := RandomNumberGenerator.new()
	gs._rng_ronda.seed = 99
	rr.seed = 99
	var info: Dictionary = gs.briga_lutar(_tatica(gs))
	checar(int(info.seed) == int(rr.randi()), "a semente da luta sai do _rng_ronda")
	checar_igual(salvos[0], 1, "T15: uma gravacao so no LUTAR")
	checar(gs.luta.is_empty() and gs.luta_atual().is_empty(), "GameState.luta intocada")
	var f: Dictionary = _ficha(gs, LOBO)
	checar(int(f.won) == 1 and int(f.lost) == 0, "T15: ficha gravada")
	checar(gs.briga_lutar(_tatica(gs)).is_empty(), "T15: lutar de novo na mesma noite: {}")
	# fechar o jogo depois do LUTAR e abrir de novo: nada duplicado nem perdido
	var s: Dictionary = gs.para_save()
	gs.aplicar_save(s)
	checar(int(_ficha(gs, LOBO).won) == 1 and gs.ronda_ativa == "", "T15: carregar o save depois: ficha igual, noite fechada")
	gs.ronda_voltar()
	checar(int(_ficha(gs, LOBO).won) == 1, "T15: VOLTAR nao duplica")
	_liberar(gs)


# ---------------------------------------------------------------- T16/T20: o Osmar desconfia, sem sorteio
## O nivel 6 so se alcanca numa noite que ja existe (SUSTO, briga, chefe): o Ringue so abre DEPOIS dele.
func _noite_susto(gs: Node, sustos: int) -> Dictionary:
	if not _capuz(gs):
		return {}
	gs.ronda_ir()
	gs.ronda_jogo().sustos = sustos
	gs.ronda_jogo().fase = "fim"
	var pr: Dictionary = gs.ronda_concluir()
	gs.ronda_voltar()
	return pr


func _subir_de_nivel(gs: Node, voltar_dita: bool) -> void:
	gs.permanente.black_cat["legend"] = _LV(5) - 2
	gs.permanente.black_cat["shown_level"] = 5
	_noite_susto(gs, 3)
	if voltar_dita:
		var n: int = gs.lenda_fala_pendente()
		if n > 0:
			gs.lenda_fala_dita(n)


func _teste_osmar() -> void:
	var a := _novo("r8b3_osmar_a")
	var b := _novo("r8b3_osmar_b")
	_subir_de_nivel(a, false)
	checar_igual(int(_bc(a).get("legend_line_due", 0)), 6, "T16: subir de nivel grava legend_line_due = 6 (mesmo salvar)")
	checar_igual(a.lenda_fala_pendente(), 6, "T16: na volta a sala, 1 balao cl_lenda_6 devido")
	checar_igual(a.lenda_fala_texto(6), a.texto_ui("cl_lenda_6"), "T16: o texto e o cl_lenda_6")
	_subir_de_nivel(b, true)
	checar(b.lenda_fala_pendente() == 0 and _bc(b).get("legend_lines_said", []) == [6] and int(_bc(b).get("legend_line_due", 0)) == 0, "T16: dita: lista [6], pendencia zerada")
	for k in RNGS:
		checar(a.get(k).state == b.get(k).state, "T16: %s igual com e sem o balao" % k)
	checar_igual(JSON.stringify(a.escola.get("lines_seen", {})), JSON.stringify(b.escola.get("lines_seen", {})), "T16: school.lines_seen igual")
	checar_igual(JSON.stringify(_sem_tempo(a.para_save())), JSON.stringify(_sem_tempo(b.para_save())), "T16: o resto do save igual (so legend_lines_said muda)")
	# 2a vez no mesmo nivel: nada
	b.permanente.black_cat["legend"] = _LV(5) + 40
	_noite_susto(b, 3)
	checar(b.lenda_fala_pendente() == 0, "T16: 2a vez no mesmo nivel: nada")
	# durante a noite e o premio a fala espera
	var c := _novo("r8b3_osmar_c")
	c.permanente.black_cat["legend"] = _LV(5) - 2
	c.permanente.black_cat["shown_level"] = 5
	_capuz(c)
	c.ronda_ir()
	c.ronda_jogo().sustos = 3
	c.ronda_jogo().fase = "fim"
	c.ronda_concluir()
	checar(c.ronda_ativa != "" and c.lenda_fala_pendente() == 0, "T16: com a janela do premio aberta, o balao espera")
	c.ronda_voltar()
	checar_igual(c.lenda_fala_pendente(), 6, "T16: depois que a janela fecha, o balao vem")
	# SUSTO tambem (qualquer noite)
	var d := _novo("r8b3_osmar_d", 63)
	d.permanente.black_cat["shown_level"] = 4
	_capuz(d)
	d.ronda_ir()
	d.ronda_jogo().sustos = 3
	d.ronda_jogo().fase = "fim"
	var pr: Dictionary = d.ronda_concluir()
	d.ronda_voltar()
	checar(pr.level_up and pr.level == 5 and d.lenda_fala_pendente() == 5 and d.lenda_fala_texto(5).contains("busão"), "T16: SUSTO que sobe para o nivel 5 deixa o balao cl_lenda_5")
	# T20: save antigo com lenda >= 120: nivel 6 na carga, subida mostrada 1 vez
	var e := _novo("r8b3_antigo")
	var s: Dictionary = e.para_save()
	s.permanent.black_cat["legend"] = 130
	s.permanent.black_cat["shown_level"] = 5
	e.aplicar_save(s)
	checar(e.lenda().level == 6 and e.lenda().shown_level == 5 and e.lenda_fala_pendente() == 0, "T20: save antigo com lenda 130: nivel 6 na carga, sem balao retroativo")
	_capuz(e)
	e.ronda_ir()
	e.ronda_jogo().sustos = 1
	e.ronda_jogo().fase = "fim"
	var p1: Dictionary = e.ronda_concluir()
	e.ronda_voltar()
	checar(p1.level_up and p1.level == 6 and p1.max_level and e.lenda().shown_level == 6, "T20: a subida aparece no proximo premio (1 vez)")
	_capuz(e)
	e.ronda_ir()
	e.ronda_jogo().sustos = 1
	e.ronda_jogo().fase = "fim"
	var p2: Dictionary = e.ronda_concluir()
	e.ronda_voltar()
	checar(not p2.level_up, "T20: na seguinte nao repete")
	for g in [a, b, c, d, e]:
		_liberar(g)


# ---------------------------------------------------------------- T19: save sujo
func _teste_save() -> void:
	var gs := _novo("r8b3_sujo")
	var base: Dictionary = gs.para_save()
	var s1: Dictionary = base.duplicate(true)
	s1.permanent.black_cat["ringue"] = {LOBO: {"won": "x", "lost": -3, "challenge": true}, "fantasma": {"won": 1, "lost": 0}, CAMPEAO: {"won": 1, "lost": 0},
		VAMPIRO: {"won": 1.0e30, "lost": 2, "first_win_campaign": 99, "challenge": "sim"}}
	s1.permanent.black_cat["legend_line_due"] = 9
	s1.permanent.black_cat["legend_lines_said"] = [1, 1, 9, "a", 3, 0, 2.5, 6]
	gs.aplicar_save(s1)
	var r: Dictionary = _bc(gs).get("ringue", {})
	checar(not r.has("fantasma") and r.has(CAMPEAO) and gs.avisos.any(func(x): return str(x).contains("fantasma")), "T19: id desconhecido removido, com aviso; o campeao (8b4) vale")
	checar(int(r.get(VAMPIRO, {}).get("won", 0)) == 1000000000 and int(r[VAMPIRO].first_win_campaign) == 12 and not bool(r[VAMPIRO].challenge), "T19: gigante = teto, campanha > atual = atual, desafio nao-booleano = false")
	checar(int(r.get(LOBO, {}).get("won", 0)) == 1, "T19: Vampiro vencido sem o Lobo: o Lobo vira vencido")
	checar(gs.avisos.any(func(x): return str(x).contains("sem vencer o anterior")), "T19: aviso do degrau consertado")
	checar(not _bc(gs).has("legend_line_due") and _bc(gs).get("legend_lines_said", []) == [1, 3, 6], "T19: legend_line_due 9 some; legend_lines_said so inteiros 1..6 sem repetir")
	# ringue vencido sem as travas: mantido, com aviso
	var gs2 := _novo("r8b3_sujo2", 50, false, 0)
	var s2: Dictionary = gs2.para_save()
	s2.permanent.black_cat["ringue"] = {LOBO: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false}}
	gs2.aplicar_save(s2)
	checar(int(_ficha(gs2, LOBO).won) == 1 and gs2.avisos.any(func(x): return str(x).contains("sem as travas")), "T19: vencido sem as travas: mantido, com aviso")
	# ida e volta no disco
	var gs3 := _novo("r8b3_disco")
	var s3: Dictionary = gs3.para_save()
	s3.permanent.black_cat["ringue"] = {LOBO: {"won": 2, "lost": 1, "first_win_campaign": 5, "challenge": true}}
	gs3.aplicar_save(s3)
	checar_igual(gs3.para_save().permanent.black_cat.ringue, {LOBO: {"won": 2, "lost": 1, "first_win_campaign": 5, "challenge": true}}, "campo valido volta igual")
	var s4: Dictionary = gs3.para_save()
	s4.permanent.black_cat.erase("ringue")
	gs3.aplicar_save(s4)
	checar(not _bc(gs3).has("ringue") and gs3.dossie_ringue().all(func(f: Dictionary) -> bool: return not f.known), "save sem o campo: tudo fechado")
	for g in [gs, gs2, gs3]:
		_liberar(g)


# ---------------------------------------------------------------- T18: quem vai ao Ringue = quem só faz SUSTO
func _corrida(nome: String, ringue: bool) -> Dictionary:
	var gs := _novo(nome)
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
	var e: Dictionary = _sem_tempo(gs.para_save())
	var r := {"save": JSON.stringify(e, "", true), "rounds": int(gs.lenda().rounds), "ringue": _bc(gs).get("ringue", {}).duplicate(true)}
	for k in RNGS:
		r[k] = gs.get(k).state
	_liberar(gs)
	return r


func _teste_quem_vai_ao_ringue_igual() -> void:
	var a := _corrida("r8b3_igual_a", false)
	var b := _corrida("r8b3_igual_b", true)
	checar(not b.ringue.is_empty() and int(b.rounds) > 20, "T18: B foi ao Ringue (%d fichas) e A so em SUSTOs" % b.ringue.size())
	checar(a.ringue.is_empty(), "T18: A nao foi")
	checar(a.save == b.save, "T18: mesma campanha so com SUSTO ou indo ao Ringue (ganhando e perdendo): save igual campo a campo (sem black_cat e capuz)")
	for k in RNGS:
		checar(a[k] == b[k], "T18: sorteio %s igual" % k)
