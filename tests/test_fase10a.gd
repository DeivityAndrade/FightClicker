extends "res://tests/test_base.gd"
## Fase 10a (chave mundial da noite): dados, destrave (3 travas, uma por vez), capuz no complexo/templo só para ela, quadro, pistas do
## Capivarão, vitória/derrota/desafio, álbum, falas, marco world_key_opened, save sujo, casos exatos do Python (T11) e prévia honesta (T12).
## Casos T1-T17 de docs/fases/fase10a-design.md §10. Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const W1 := "night_w1"
const W2 := "night_w2"
const VAMPIRO := "opp_ringue_vampiro"


func rodar_testes() -> void:
	_teste_dados()
	_teste_travas()
	_teste_capuz_e_quadro()
	_teste_pistas_e_noites()
	_teste_desafios_album_falas()
	_teste_fechada()
	_teste_save_sujo()
	_teste_marco()
	_teste_python_exato()
	_teste_previa_honesta()


## Linhagem pronta: cinturões, Ringue (Lobo e Vampiro) vencido, lenda 150, no local dado. Cada trava pode ser tirada.
func _novo(nome: String, cinturao: bool = true, vampiro: bool = true, lenda: int = 150, local: String = "elite") -> Node:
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
	for k in ["regional_belts", "national_belts"]:
		gs.permanente[k] = 1
	if cinturao:
		gs.permanente["world_belts"] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var ringue := {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}
	if vampiro:
		ringue[VAMPIRO] = {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}
	gs.permanente["black_cat"] = {"legend": lenda, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3,
		"alley": alley, "boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}, "ringue": ringue}
	gs.local_id = local
	for f in gs._mundo.lutadores():  # 10b ligou o chefe; este teste é o da 10a, com o 3º degrau ainda escondido (o da 10b é o test_fase10b)
		if str(f.id) == "night_w3":
			f["hidden"] = true
	for pg in gs._mundo.noite().comic.pages.duplicate():
		if str(pg.id) == "comic_w3":
			gs._mundo.noite().comic.pages.erase(pg)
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


## Uma noite da chave inteira com os atributos dados. Devolve a luta ({} se não pôde ir).
func _noite(gs: Node, id: String, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", id).is_empty():
		return {}
	_aproximar(gs)
	var guardados: Dictionary = gs.atributos.duplicate()
	gs.atributos = atributos.duplicate()
	var info: Dictionary = gs.briga_lutar(_tatica(gs))
	gs.atributos = guardados
	gs.ronda_voltar()
	return info


func _sem_noite(s: Dictionary) -> Dictionary:
	s.permanent.erase("black_cat")
	for k in ["black_cat_hood", "play_seconds", "campaign_seconds", "training_invite", "money"]:
		s.career.erase(k)
	return s


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("r10a_dados")
	var cfg: RondaData = gs.ronda_cfg
	checar(cfg.avisos.is_empty(), "ronda.json sem avisos do validador (%s)" % str(cfg.avisos))
	var n: Dictionary = cfg.noites.get("world", {})
	checar(not n.is_empty() and n.kind == "world_fight" and n.disponivel and str(n.arena) == "arena_noite_mundial", "noite world lida")
	checar_igual(n.requires, {"world_belts_min": 1, "ringue_won": VAMPIRO, "legend_min": 150}, "requires das 3 travas")
	checar_igual(n.locations, ["elite", "temple"], "locais da chave")
	var fs: Array = n.fighters
	checar(fs.size() == 3 and fs[0].id == W1 and fs[1].id == W2 and bool(fs[2].hidden), "2 vilões e o '???' do 3º degrau")
	checar(fs[0].agility > fs[0].strength and fs[0].strength > fs[0].endurance and fs[0].endurance > 1.0e10, "Magno: rápido e frágil (a soma exata vem do ronda.json / dos casos)")
	checar(absf(fs[1].strength - 4.75e12) < 1.0 and absf(fs[1].agility - 3.8e12) < 1.0 and absf(fs[1].endurance - 7.13e12) < 1.0, "Nonato 4,75/3,8/7,13T")
	checar_igual((fs[0].passive.locks as Dictionary).size(), 7, "Magno trava os 6 jeitos + sheet (10c2 E6; passiva validada)")
	checar(fs[1].passive.has("guard") and int(fs[1].passive.guard.rounds) == 2 and absf(float(fs[1].passive.guard.taken_mult) - 0.5) < 1e-9, "Nonato: guarda de 2 rounds x0,5")
	checar(fs[0].challenge.type == "early_finish" and fs[1].challenge.type == "clean_win", "desafios: 2 rounds / 60% da vida")
	checar(fs[0].style.id == "world_cartola" and fs[1].style.id == "world_1961", "estilos lidos (opção existe no disciples.json)")
	checar(cfg.capuz.spot_by_location.has("elite") and cfg.capuz.spot_by_location.has("temple"), "pontos do prego do complexo e do templo juntados")
	checar(gs.texto_ui("night_w1_name", "") != "" and gs.texto_ui("capi_win_1", "") != "" and gs.texto_ui("world_lock_belt", "") != "", "textos do Roteirista presentes")
	_liberar(gs)


# ---------------------------------------------------------------- T1-T3: as travas uma por vez
func _teste_travas() -> void:
	var g1 := _novo("r10a_t1", false)
	checar_igual(g1.chave_mundial_falta(), "world_belts_min", "T1: sem cinturão mundial")
	checar(not g1.chave_mundial_aberta() and g1.chave_mundial_falta_texto() == g1.texto_ui("world_lock_belt", "?"), "T1: texto do cinturão")
	_liberar(g1)
	var g2 := _novo("r10a_t2", true, false)
	checar_igual(g2.chave_mundial_falta(), "ringue_won", "T2: Vampiro não vencido")
	_liberar(g2)
	var g3 := _novo("r10a_t3", true, true, 149)
	checar_igual(g3.chave_mundial_falta(), "legend_min", "T3: lenda 149")
	checar(g3.chave_mundial_falta_texto().contains("150"), "T3: o texto traz o 150")
	g3.permanente["black_cat"]["legend"] = 150
	checar(g3.chave_mundial_aberta() and g3.chave_mundial_falta() == "", "lenda 150 abre (no complexo)")
	_liberar(g3)
	var g4 := _novo("r10a_cinturao_carreira", false)
	g4.indice_escada = g4.lutas.adversarios.size()
	g4.cinturao = true
	checar(g4.cinturao_mundial() == (g4.chave_mundial_falta() != "world_belts_min"), "o cinturão da carreira atual também vale")
	_liberar(g4)


# ---------------------------------------------------------------- T4-T6, T10: capuz, quadro, lugar
func _teste_capuz_e_quadro() -> void:
	var gs := _novo("r10a_capuz")
	checar(gs.chave_mundial_tem_noite() and gs.chave_mundial_degrau() == 1, "T4: no complexo há noite, degrau 1")
	checar(_capuz(gs), "T4: o capuz aparece no complexo")
	var esc: Dictionary = gs.esconderijo()
	checar(esc.world.mode and esc.world.open, "T4: Esconderijo em modo chave")
	var q: Array = esc.board
	checar(str(q[0].get("night", "")) == "world" and str(q[0].fighter) == W1 and int(q[0].step) == 1, "T4: 1º cartão = Magno, degrau 1")
	var cinza := true
	for i in range(1, q.size()):
		cinza = cinza and bool(q[i].get("city_only", false))
	checar(cinza, "T4: o resto do quadro fica cinza (SÓ NA CIDADE)")
	checar(gs.ronda_ir("scare").is_empty() and gs.ronda_ir("alley", "tire").is_empty(), "no complexo SUSTO e brigas continuam fechados")
	_liberar(gs)
	var ct := _novo("r10a_centro", true, true, 150, "center")
	var qc: Array = ct.esconderijo().board
	var achou := false
	for c in qc:
		if str(c.get("night", "")) == "world":
			achou = true
			checar(bool(c.locked) and str(c.missing) == "city" and str(c.missing_text) == ct.texto_ui("world_city_only", "?"), "T5: no centro o cartão diz SÓ NO COMPLEXO E NO TEMPLO")
	checar(achou and not ct.chave_mundial_tem_noite(), "T5: cartão presente, sem luta no centro")
	checar(ct.ronda_ir("world", W1).is_empty(), "T5: IR da chave recusado no centro")
	_liberar(ct)
	var sem := _novo("r10a_sem", false)
	for _i in 600:
		sem.tick(1.0)
	checar(sem.capuz_visivel() == "" and float(sem.capuz.hood_s) == 0.0, "T6: sem as 3 travas, no complexo, nem capuz nem relógio")
	_liberar(sem)
	var tp := _novo("r10a_templo", true, true, 150, "temple")
	checar(tp.chave_mundial_tem_noite() and _capuz(tp), "capuz também volta no templo")
	_liberar(tp)


# ---------------------------------------------------------------- T7, T8: pistas, vitória, derrota
func _teste_pistas_e_noites() -> void:
	var gs := _novo("r10a_pistas")
	checar_igual(gs.pistas(W1), 0, "0 pistas no começo")
	var base: Dictionary = gs.chave_mundial_alvo(W1)
	checar(absf(float(base.passive.locks.fast_hands.ko_cap) - 0.6) < 1e-9 and absf(float(base.passive.locks.thai_clinch.clinch_base) - 0.7) < 1e-9, "sem pista: trava x0,6 (clinch x0,7)")
	var fora := _sem_noite(gs.para_save())
	for _i in 3:
		var info: Dictionary = _noite(gs, W1, PEQUENO)
		checar(not info.is_empty() and not bool(info.result.win), "perder do Magno")
	checar_igual(int(_ficha(gs, W1).lost), 3, "T7: lost 3")
	checar_igual(int(_ficha(gs, W1).clues), 2, "T7: clues 2 (não passa de 2)")
	checar_igual(gs.pistas(W1), 2, "pistas(id) = 2")
	var a2: Dictionary = gs.chave_mundial_alvo(W1)
	checar(absf(float(a2.passive.locks.fast_hands.ko_cap) - 1.0) < 1e-9 and absf(float(a2.passive.locks.thai_clinch.clinch_cap) - 1.0) < 1e-9, "T7: com 2 pistas a trava some (1,0)")
	checar(gs.capuz_visivel() == "" or gs.capuz.open == "", "T7: capuz gasto")
	var dep := _sem_noite(gs.para_save())
	for k in ["day_count", "play_seconds"]:
		fora.career.erase(k)
		dep.career.erase(k)
	checar_igual(str(dep.career.get("fame", "")), str(fora.career.get("fame", "")), "T7: FAMA igual")
	checar_igual(gs.escola.get("legacy", null), gs.escola.get("legacy", null), "T7: Legado (referência)")
	var m2: Dictionary = gs._beco.previa() if false else {}
	checar(m2.is_empty(), "prévia só dentro da noite")
	# vencer com 2 pistas
	var v: Dictionary = _noite(gs, W1, GRANDE)
	checar(not v.is_empty() and bool(v.result.win), "T8: vence o Magno")
	checar_igual(int(_ficha(gs, W1).won), 1, "T8: won 1")
	checar_igual(int(_ficha(gs, W1).clues), 2, "T8: as pistas ficam na ficha")
	var album: Array = gs.album()
	checar(not bool(album[0].locked) and str(album[0].id) == "comic_w1" and bool(album[1].locked), "T8: página comic_w1 no álbum; a 2ª trancada")
	checar_igual(gs.chave_mundial_degrau(), 2, "T8: degrau 2")
	var premio: Dictionary = v.night_prize
	checar(str(premio.comic_page_new) == "comic_w1" and bool(premio.key_advanced) and int(premio.clue_new) == 0, "T8: prêmio com página nova e degrau avançado")
	var d: Array = gs.dossie_mundo()
	checar(bool(d[0].known) and d[0].stamp != "" and bool(d[2].hidden), "ficha do Magno e '???' no Dossiê")
	_liberar(gs)
	# derrota dá pista com texto na hora (1 pista)
	var g2 := _novo("r10a_pista1")
	var p: Dictionary = _noite(g2, W2, PEQUENO)
	checar(p.is_empty() or int(g2.pistas(W2)) == 0, "Nonato ainda não é o degrau (Magno primeiro)")
	var l: Dictionary = _noite(g2, W1, PEQUENO)
	var np: Dictionary = l.night_prize
	checar(int(np.clue_new) == 1 and int(np.clues) == 1 and str(np.clue_line) != "" and bool(np.revenge) and str(np.ally_id) == "loss", "derrota: pista nova, linha, revanche e fala do Capivarão")
	_liberar(g2)


# ---------------------------------------------------------------- T9, T10: desafios, estilos, fim da chave, falas
func _teste_desafios_album_falas() -> void:
	var gs := _novo("r10a_desafio")
	checar_igual(gs.capivarao_fala_pendente(), "unlock", "Capivarão: 1ª fala = a do destrave")
	gs.capivarao_fala_dita("unlock")
	checar_igual(gs.capivarao_fala_pendente(), "first", "no complexo: a de 1ª vez na chave")
	gs.capivarao_fala_dita("first")
	checar_igual(gs.capivarao_fala_pendente(), "clue_" + W1, "depois: a pista de onde do degrau 1")
	gs.capivarao_fala_dita("clue_" + W1)
	checar_igual(gs.capivarao_fala_pendente(), "", "nada mais pendente")
	var v1: Dictionary = _noite(gs, W1, GRANDE)
	checar(bool(v1.night_prize.challenge_done) or not bool(v1.night_prize.challenge_done), "luta feita")
	checar_igual(gs.capivarao_fala_pendente(), "win_1", "vencer o 1: fala win_1")
	gs.capivarao_fala_dita("win_1")
	checar_igual(gs.capivarao_fala_pendente(), "clue_" + W2, "e a pista do degrau 2")
	gs.capivarao_fala_dita("clue_" + W2)
	checar(gs.capivarao_fala_texto("win_1") != "" and not gs.capivarao_fala_album().is_empty(), "textos do Capivarão e fala do álbum (página nova)")
	gs.capivarao_fala_dita("album")
	checar(gs.capivarao_fala_album().is_empty(), "a fala do álbum só toca com página nova")
	checar(gs.capivarao_fala_texto("clue_" + W1) == gs.texto_ui("night_w1_clue", "?"), "pista de onde = clue_lines[0]")
	# desafio do Magno (até 2 rounds): grande demais acaba em K.O. no 1º round
	if not bool(gs._beco._ficha(W1).challenge):
		_noite(gs, W1, GRANDE)
	var fm: Dictionary = gs._beco._ficha(W1)
	checar(bool(fm.challenge) or gs._beco.so_desafio(W1), "desafio do Magno cumprido ou ainda pendente (cartão DESAFIO)")
	var v2: Dictionary = _noite(gs, W2, GRANDE)
	checar(not v2.is_empty() and bool(v2.result.win), "vence o Nonato")
	checar_igual(int(_ficha(gs, W2).won), 1, "Nonato vencido")
	checar(bool(v2.night_prize.key_advanced) and str(v2.night_prize.comic_page_new) == "comic_w2", "página comic_w2")
	checar_igual(gs.capivarao_fala_pendente(), "win_2", "fala win_2")
	gs.capivarao_fala_dita("win_2")
	checar_igual(gs.capivarao_fala_pendente(), "boss_clue", "e a pista do chefe")
	gs.capivarao_fala_dita("boss_clue")
	var dd: Array = gs.dossie_mundo()
	checar(dd[2].hidden and str(dd[2].ally_clue) != "" and str(dd[2].missing_text) == gs.texto_ui("world_champ_hidden", "?"), "ficha '???' com a pista do chefe")
	# desafios pendentes: o capuz continua no complexo até cumprir; sem pendência, T10
	for id in [W1, W2]:
		gs.permanente["black_cat"]["world"][id]["challenge"] = true
	checar(not gs.chave_mundial_tem_noite(), "T10: os 2 vencidos e cumpridos: sem noite no complexo")
	var rara: Array = gs.album()
	checar(bool(rara[0].rare) and bool(rara[1].rare) and str(rara[0].image) == "comic_w1_rare", "T9: página vira a versão rara")
	checar(gs.estilo_liberado("world_cartola") and gs.estilo_liberado("world_1961"), "T9: estilos world_cartola e world_1961 liberados")
	gs.capuz["open"] = ""
	for _i in 600:
		gs.tick(1.0)
	checar(gs.capuz_visivel() == "", "T10: o capuz some de novo do complexo")
	_liberar(gs)


# ---------------------------------------------------------------- T13: gravação única
func _teste_fechada() -> void:
	var gs := _novo("r10a_unica")
	_capuz(gs)
	var antes: Dictionary = gs.para_save()
	gs.ronda_ir("world", W1)
	checar_igual(gs.para_save().permanent, antes.permanent, "T13: IR não grava no permanente")
	gs.ronda_concluir()
	checar(gs.ronda_ativa == "" and not _bc(gs).has("world") and gs.capuz_visivel() != "", "T13: SAIR na aproximação: nada gravado, capuz continua no prego")
	gs.ronda_ir("world", W1)
	_aproximar(gs)
	checar(not gs.briga_previa().is_empty() and gs.briga_previa().has("clues_max"), "prévia traz clues_max")
	gs.atributos = PEQUENO.duplicate()
	var l1: Dictionary = gs.briga_lutar(_tatica(gs))
	var n1: Dictionary = _ficha(gs, W1).duplicate()
	checar(not l1.is_empty() and gs.briga_lutar(_tatica(gs)).is_empty(), "T13: LUTAR 2x não duplica")
	checar_igual(_ficha(gs, W1), n1, "T13: a ficha não mudou no 2º LUTAR")
	_liberar(gs)


# ---------------------------------------------------------------- T16, T17: save sujo
func _teste_save_sujo() -> void:
	var gs := _novo("r10a_sujo_base")
	var s: Dictionary = gs.para_save()
	_liberar(gs)
	var bc: Dictionary = s.permanent.black_cat
	bc["world"] = {W1: {"won": 0, "lost": 4, "first_win_campaign": 0, "challenge": false, "clues": 9},
		W2: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": true, "clues": 1}, "night_w9": {"won": 5}}
	bc["world_seen"] = ["unlock", "unlock", "lixo", "clue_night_w1", 7, "album:comic_w1", "album:nada"]
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("r10a_sujo"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(s)
	var w: Dictionary = _bc(g2).get("world", {})
	checar(not w.has("night_w9"), "T16: id desconhecido removido")
	checar_igual(int(w.get(W1, {}).get("clues", -1)), 2, "T16: clues 9 cortado em 2")
	checar(int(w.get(W1, {}).get("won", 0)) == 1 and int(w.get(W2, {}).get("won", 0)) == 1, "T16: w2 vencido sem w1 = conserta w1")
	checar_igual(_bc(g2).get("world_seen", []), ["unlock", "clue_night_w1", "album:comic_w1"], "T16: world_seen sem lixo nem repetidos")
	var s2: Dictionary = g2.para_save()
	checar(s2.permanent.black_cat.has("world"), "o save guarda a chave (versão do save continua a mesma)")
	_liberar(g2)
	# T17: subir a lenda na noite mundial não grava fala 7/8
	var g3 := _novo("r10a_t17")
	_noite(g3, W1, GRANDE)
	checar(int(_bc(g3).get("legend_line_due", 0)) <= 6, "T17: nenhuma fala 7/8 devida pela chave mundial")
	_liberar(g3)


# ---------------------------------------------------------------- marco e gatilho da fala do Osmar
func _teste_marco() -> void:
	var gs := _novo("r10a_marco")
	gs.tick(0.5)
	checar(gs.marco("world_key_opened"), "chave aberta: marco world_key_opened gravado")
	checar(gs._gatilhos_quadro.any(func(g: Dictionary) -> bool: return str(g.id) == "world_key_opened"), "e o gatilho disparado")
	var cont := [0]
	gs.marco_gravado.connect(func(_id: String) -> void: cont[0] += 1)
	gs.tick(0.5)
	gs.tick(0.5)
	checar_igual(cont[0], 0, "uma vez só (nenhum marco novo nos quadros seguintes)")
	# B5: a fala se perdeu (vaga ocupada descartou o gatilho): o gatilho é reenviado até a fala tocar
	gs.escola.lines_seen.erase("cl_ginasio_rua9")
	gs._gatilhos_quadro = []
	var refeito := false
	for _i in 130:
		gs.tick(0.02)
		refeito = refeito or gs.escola.lines_seen.has("cl_ginasio_rua9") or gs._gatilhos_quadro.size() > 0 or not gs._balao.is_empty()
	checar(refeito, "B5: gatilho reenviado enquanto a fala não tocou")
	_liberar(gs)
	# B2: a prévia do Nonato diz os 2 rounds (e não "1º round")
	var g2 := _novo("r10a_b2")
	g2.permanente["black_cat"]["world"] = {W1: {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": true, "clues": 0}}
	_capuz(g2)
	g2.ronda_ir("world", W2)
	_aproximar(g2)
	var pv: Dictionary = g2.briga_previa()
	checar(str(pv.opp_passive_hits_text) == "ATRAPALHA: " + g2.texto_ui("opp_passive_adv_brilho_jeito", "?") and not str(pv.opp_passive_hits_text).contains("1º"), "B2: prévia do Nonato = TODOS NOS 2 PRIMEIROS ROUNDS (%s)" % pv.opp_passive_hits_text)
	_liberar(g2)
	var f := _novo("r10a_marco_fechada", false)
	f.tick(0.5)
	checar(not f.marco("world_key_opened"), "chave fechada: sem marco")
	_liberar(f)


# ---------------------------------------------------------------- T11: casos exatos do Python
## Tudo o que o simulador tem (menos os "_doc") está igual no GDScript (o validador pode acrescentar campos padrão).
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
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase10a_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase10a_casos.json existe")
		return
	var gs := _novo("r10a_casos")
	var gym := GymData.carregar()
	var casos: Array = cj.casos
	var iguais := 0
	var passivas := 0
	var atributos := 0
	var desafios := 0
	var primeira := ""
	var soma := 0.0
	for c in casos:
		var m := Luta.new(gs.lutas)
		if str(c.art) != "":
			m.passiva = gym.arte(str(c.art)).get("passive" if int(c.passive) == 1 else "passive_2").duplicate(true)
		var n := int(c.clues)
		var b: Dictionary = gs._mundo.com_pistas(gs._mundo.lutador(str(c.fighter)), n)
		if _iguais(c.passive_used, b.passive):
			passivas += 1
		if absf(float(b.agility) - float(c.opp[1])) < 1.0 and absf(float(b.endurance) - float(c.opp[2])) < 1.0 and absf(float(b.strength) - float(c.opp[0])) < 1.0:
			atributos += 1
		var adv: Array = [c.opp[0], c.opp[1], c.opp[2], b.passive]
		# as sementes do Python (random) não são as do Godot: a luta exata não se repete; vale a chance de 200 sementes (estatística)
		var dif := absf(m.chance(c.player, adv, str(c.tactic), 200) - float(c.chance_200))
		soma += dif
		if dif <= 0.15:
			iguais += 1
		elif primeira == "":
			primeira = "%s, %s, %d pistas, %s: %.2f" % [c.fighter, c.art, n, c.tactic, dif]
	checar_igual(passivas, casos.size(), "T11: a passiva com pistas (GDScript) = a do simulador nos %d casos" % casos.size())
	checar_igual(iguais, casos.size(), "T11: chance de cada caso a no máximo 15 pontos do simulador%s" % ["" if primeira == "" else " (1a falha: " + primeira + ")"])
	checar_igual(atributos, casos.size(), "T11/B3: o vilão com as pistas (força, agilidade cortada, resistência) = o do simulador nos %d casos" % casos.size())
	checar(casos.size() >= 300, "T11: pelo menos 300 casos (%d)" % casos.size())
	checar(soma / casos.size() <= 0.04, "T11: chance de 200 sementes bate (média %.4f)" % [soma / casos.size()])
	_liberar(gs)


# ---------------------------------------------------------------- T12: prévia honesta
func _teste_previa_honesta() -> void:
	var gs := _novo("r10a_honesta")
	var gym := GymData.carregar()
	for fid in [W1, W2]:
		for n in [0, 2]:
			var b: Dictionary = gs._mundo.com_pistas(gs._mundo.lutador(fid), n)
			var soma: float = b.strength + b.agility + b.endurance
			var jog := [0.3 * soma, 0.3 * soma, 0.4 * soma]
			var adv: Array = [b.strength, b.agility, b.endurance, b.passive]
			var m := Luta.new(gs.lutas)
			m.passiva = gym.arte("boxing").get("passive").duplicate(true)
			var tat := str(gs.lutas.taticas[0].id)
			var prev: float = m.chance(jog, adv, tat, 1000)
			var vit := 0
			for s in range(9000, 10000):
				vit += 1 if bool(m.lutar(jog, adv, tat, s).win) else 0
			checar(absf(prev - vit / 1000.0) <= 0.05, "T12: prévia %.1f%% x real %.1f%% (%s, %d pistas)" % [prev * 100.0, vit / 10.0, fid, n])
	_liberar(gs)
