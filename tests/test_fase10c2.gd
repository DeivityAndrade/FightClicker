extends "res://tests/test_base.gd"
## Fase 10c2 (A arte do Gato Preto: O LENÇOL): dados, o 7º laço do motor (casos exatos contra tools/sim/fase10c2_sim.py), a regra do plano B
## (Soberano, Açougueiro e Magno travam os dois jeitos), a 3ª escolha de 2ª arte (derivada de night_final.won), save sujo, aviso único,
## minigame (fator 1), prévia/motivo e o que a tela lê. Tudo em user://test/, nunca o save real.
## Casos exatos: tests/data/fase10c2_casos.json (gerado por `fase10c2_sim.py exportar`). Design: docs/fases/fase10c2-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10c2_casos.json"
const FIM := "night_final"
const TIPOS := ["fast_hands", "counter_punch", "submission", "top_control", "shin", "thai_clinch"]
const TATICAS := ["aggressive", "defensive", "counter"]
const FIM_PY := {"": "", "dano": "", "dano_dele": "", "lencol_ko": "sheet_ko"}

var dados: FightData
var casos: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	else:
		checar(false, "tests/data/fase10c2_casos.json existe (rode tools/sim/fase10c2_sim.py exportar)")
	_teste_dados()
	_teste_python_exato()
	_teste_regra_do_plano_b()
	_teste_nada_muda()
	_teste_escolha()
	_teste_save()
	_teste_aviso()
	_teste_minigame()
	_teste_previa_e_motivo()
	_teste_info_da_tela()
	_teste_pano_cai()


# ---------------------------------------------------------------- preparo
func _novo(nome: String, venceu_final: bool = true, com_no: bool = true) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	var mundo := {}
	for k in ["night_w1", "night_w2", "night_w3"]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo["night_w3"]["phase2_seen"] = true
	if venceu_final:
		mundo[FIM] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3,
		"alley": {}, "world": mundo}
	if com_no:
		gs.permanente["skill_nodes"] = ["lin_mentor"]
		gs.nos_ativos_ids = ["lin_mentor"]
		gs._arvore._recalcular_bonus()
	gs.local_id = "temple"
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _motor_sheet(mult: float = 1.0) -> Luta:
	var m := Luta.new(dados)
	m.passiva = casos.passive.duplicate(true)
	if mult != 1.0:
		for campo in casos.plan_b_fields:
			m.passiva[campo] = float(m.passiva[campo]) * mult
	return m


func _aprox(a: float, b: float, rel: float) -> bool:
	return absf(a - b) <= rel * maxf(maxf(absf(a), absf(b)), 1.0e-12)


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("f10c2_dados")
	var bc: Dictionary = gs.linhagem.black_cat
	checar(not bc.is_empty() and str(bc.id) == "gato_preto" and int(bc.won) == 1, "linhagem.json: black_cat_art lida (gato_preto, 1 vitória do Visitante)")
	var P: Dictionary = bc.passive
	checar(str(P.type) == "sheet" and int(P.hits_to_fill) == 3 and absf(float(P.cover_s) - 1.2) < 1e-9 and absf(float(P.damage_mult) - 0.8) < 1e-9
		and absf(float(P.ko_life_max) - 0.4) < 1e-9 and absf(float(P.ko_base) - 0.3) < 1e-9 and absf(float(P.ko_cap) - 0.45) < 1e-9,
		"passiva O LENÇOL: 3 golpes, cobertura 1,2 s, dano x0,8, K.O. abaixo de 40%, 0,30 / 0,45")
	checar(gs.linhagem.campos.get("sheet", []) == ["ko_base", "ko_cap"], "plan_b.fields.sheet = ko_base, ko_cap")
	checar(int(bc.sheet_view.pips) == int(P.hits_to_fill) and absf(float(bc.sheet_view.ko_out_s) - 0.15) < 1e-9, "sheet_view: pips = hits_to_fill, saída do K.O. 0,15 s")
	# o dado da passiva do simulador é o mesmo
	var igual := true
	for k in casos.passive:
		if k == "tactics":
			continue
		igual = igual and _aprox(float(casos.passive[k]), float(P[k]), 1e-12) if typeof(casos.passive[k]) != TYPE_STRING else igual and str(casos.passive[k]) == str(P[k])
	checar(igual, "a passiva dos dados = a do simulador (casos exatos)")
	# travas E6 e study E9
	for id in ["opp_nac_champ"]:
		checar(dados.adversario(id).passive.locks.has("sheet"), "Soberano tem locks.sheet (E6)")
	var noites: Dictionary = gs.ronda_cfg.noites
	var campeao := {}
	for f in noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			campeao = f
	checar(campeao.passive.locks.has("sheet"), "Açougueiro tem locks.sheet (E6)")
	var magno := {}
	for f in noites.world.fighters:
		if str(f.id) == "night_w1":
			magno = f
	checar(magno.passive.locks.has("sheet"), "Magno tem locks.sheet (E6)")
	var tem_study := false
	for a in dados.adversarios:
		if a.get("passive", {}).get("id", "") == "adv_blindado_study":
			tem_study = a.passive.study.has("sheet")
	checar(tem_study, "James preparado: study.sheet (E9)")
	for chave in ["art_gato_preto_name", "art_gato_preto_teacher", "passive_gato_preto_name", "passive_gato_preto_line", "art_card_gato_preto_fight",
			"fight_pano_banner", "reason_passive_pano_short", "reason_passive_pano_held", "reason_passive_pano_never_hurt", "night_final_art_notice"]:
		checar(gs.texto_ui(chave, "") != "", "texto %s existe" % chave)
	_liberar(gs)


# ---------------------------------------------------------------- casos exatos do simulador
func _adv_do_caso(c: Dictionary) -> Array:
	var a: Array = [c.opponent[0], c.opponent[1], c.opponent[2]]
	if c.guard != null:
		a.append({"id": "guarda_teste", "guard": {"rounds": int(c.guard.rounds), "taken_mult": float(c.guard.taken_mult)}})
	return a


func _teste_python_exato() -> void:
	if casos.is_empty():
		return
	var lista: Array = casos.exatos
	var iguais := 0
	var primeira := ""
	var fins := {}
	var com_pano := 0
	var esperou := 0
	var sem_tempo := 0
	for c in lista:
		var m := Luta.new(dados)
		m.passiva = (c.passive as Dictionary).duplicate(true)
		var adv := _adv_do_caso(c)
		var cen := m.preparar(c.player, adv, str(c.tactic))
		cen["life0"] = float(c.life0)
		var r := m.rodar(cen, null, PackedFloat64Array(c.draws), true)
		var erro := _comparar(m, r, c, adv)
		fins[str(r.finish)] = true
		if not (r.covers as Array).is_empty():
			com_pano += 1
		for cv in r.covers:
			if cv[3]:
				esperou += 1
				break
		if r.full_no_time:
			sem_tempo += 1
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
	checar_igual(iguais, lista.size(), "GDScript = Python em %d lutas do 7º laço%s" % [lista.size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual(lista.size(), 128, "128 casos exatos")
	checar(fins.has("sheet_ko") and fins.has("damage") and fins.has("points"), "os casos cobrem K.O. do pano, dano e pontos")
	checar(com_pano >= 100 and esperou >= 1 and sem_tempo >= 1, "casos com pano (%d), com espera do round (%d) e com pano cheio sem tempo (%d)" % [com_pano, esperou, sem_tempo])


func _comparar(m: Luta, r: Dictionary, c: Dictionary, adv: Array) -> String:
	if r.win != c.win or r.ko != c.ko or r.finish != c.finish:
		return "resultado (win/ko/finish: %s %s %s)" % [str(r.win), str(r.ko), str(r.finish)]
	if absf(r.t_ko - c.t_ko) > 1e-6 or absf(r.t_end - c.t_end) > 1e-6:
		return "t_ko/t_end"
	if not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
		return "% de vida"
	if int(r.draws_used) != (c.draws as Array).size():
		return "sorteios consumidos %d x %d" % [r.draws_used, (c.draws as Array).size()]
	if int(r.attempts) != int(c.attempts) or bool(r.full_no_time) != bool(c.full_no_time):
		return "tentativas / pano cheio sem tempo"
	if (r.covers as Array).size() != (c.covers as Array).size():
		return "número de panos"
	for i in (r.covers as Array).size():
		var a: Array = r.covers[i]
		var b: Array = c.covers[i]
		if absf(a[0] - b[0]) > 1e-6 or absf(a[1] - b[1]) > 1e-6 or absf(a[2] - b[2]) > 1e-6 or bool(a[3]) != bool(b[3]):
			return "pano %d" % i
	if (r.events as Array).size() != (c.events as Array).size():
		return "número de eventos %d x %d" % [(r.events as Array).size(), (c.events as Array).size()]
	for i in (r.events as Array).size():
		var e: Dictionary = r.events[i]
		var p: Array = c.events[i]
		if absf(e.t - p[0]) > 1e-6 or int(e.who) != int(p[1]) or str(e.type) != str(p[2]) or bool(e.counter) != bool(p[3]):
			return "evento %d (tempo/quem/tipo)" % i
		if int(e.who) == -1:
			if absf(float(e.until) - float(p[5])) > 1e-6:
				return "fim do pano no evento %d" % i
			continue
		if int(e.sheet) != int(p[6]) or bool(e.covered) != bool(p[7]) or str(e.finish) != str(FIM_PY.get(str(p[8]), "?")):
			return "evento %d (pontinhos/coberto/fim)" % i
		if e.type != "dodge" and (not _aprox(e.damage, p[4], 1e-7) or not _aprox(e.life_after, p[5], 1e-7)):
			return "dano/vida do evento %d" % i
	var est := m.estado_passiva(c.player, adv, str(c.tactic))
	for k in c.est:
		if typeof(c.est[k]) == TYPE_STRING or typeof(c.est[k]) == TYPE_BOOL:
			continue
		if not _aprox(float(est[k]), float(c.est[k]), 1e-9):
			return "estado da prévia (%s)" % k
	return ""


# ---------------------------------------------------------------- regra do plano B
func _teste_regra_do_plano_b() -> void:
	if casos.is_empty():
		return
	var gs := _novo("f10c2_regra")
	var certos := 0
	for r in casos.rule:
		gs.motor.passiva = {"type": str(r.main_type)}
		gs.motor_b = _motor_sheet(0.6)
		var pv: Dictionary = (r.opp_passive as Dictionary).duplicate(true)
		pv["id"] = str(r.opp)
		if gs._linhagem.usa_b([1.0, 1.0, 1.0, pv]) == bool(r.uses_b):
			certos += 1
	checar_igual(certos, (casos.rule as Array).size(), "usa_b com o tipo sheet: %d casos da regra" % (casos.rule as Array).size())
	gs.motor_b = null
	_liberar(gs)


# ---------------------------------------------------------------- Soberano, Açougueiro e Magno: nada muda
func _adv_dos_dados(gs: Node) -> Dictionary:
	var r := {}
	var s := dados.adversario("opp_nac_champ")
	r["soberano"] = [s.strength, s.agility, s.endurance, s.passive]
	for f in gs.ronda_cfg.noites.ringue.fighters:
		if str(f.id) == "opp_ringue_campeao":
			r["acougueiro"] = [f.strength, f.agility, f.endurance, f.passive]
	for f in gs.ronda_cfg.noites.world.fighters:
		if str(f.id) == "night_w1":
			r["magno"] = [f.strength, f.agility, f.endurance, f.passive]
	return r


func _teste_nada_muda() -> void:
	var gs := _novo("f10c2_nada")
	var advs := _adv_dos_dados(gs)
	var gym := GymData.carregar()
	var arte_tipo := {"boxing": ["fast_hands", "counter_punch"], "bjj": ["submission", "top_control"], "muay_thai": ["shin", "thai_clinch"]}
	var ok := true
	var n := 0
	for nome in advs:
		for arte in arte_tipo:
			for k in 2:
				gs.arte_id = arte
				gs.passiva_carreira = 1 + k
				gs.motor.passiva = (gym.arte(arte).passive if k == 0 else gym.arte(arte).passive_2).duplicate(true)
				gs.segunda_arte = "gato_preto"
				gs._linhagem.refazer_motor_b()
				for t in TATICAS:
					n += 1
					# plano B nunca entra: motor_para devolve o principal e a luta é a mesma de quem não tem 2ª arte
					if gs._linhagem.motor_para(advs[nome], t, [3.0e9, 3.0e9, 3.0e9]) != gs.motor:
						ok = false
	checar(ok and n == 54, "Soberano, Açougueiro e Magno: o plano B O LENÇOL nunca entra (%d de 54 combinações)" % n)
	# a luta é idêntica com e sem 2ª arte (mesma semente)
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs.motor.passiva = gym.arte("boxing").passive.duplicate(true)
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()
	var igual := true
	for nome in advs:
		var m: Luta = gs._linhagem.motor_para(advs[nome], "aggressive", [3.0e9, 3.0e9, 3.0e9])
		for s in range(1, 21):
			var a: Dictionary = m.lutar([3.0e9, 3.0e9, 3.0e9], advs[nome], "aggressive", s, false)
			var b: Dictionary = gs.motor.lutar([3.0e9, 3.0e9, 3.0e9], advs[nome], "aggressive", s, false)
			igual = igual and a.win == b.win and a.t_end == b.t_end and a.pct_player == b.pct_player and a.pct_opponent == b.pct_opponent
	checar(igual, "lutas idênticas com e sem O LENÇOL contra os três que travam tudo")
	# contra quem trava só o seu jeito (Queixo de ferro), o plano B pode entrar
	var bigorna := {"id": "adv_iron_chin", "locks": {"fast_hands": {"ko_per_streak": 0.0, "ko_cap": 0.0}}}
	checar(gs._linhagem.usa_b([1.0, 1.0, 1.0, bigorna]), "contra quem trava só o Boxe, a regra deixa o plano B O LENÇOL abrir")
	_liberar(gs)


# ---------------------------------------------------------------- escolha (3ª arte)
func _teste_escolha() -> void:
	var gs := _novo("f10c2_escolha")
	checar(gs.gato_preto_liberada() and gs.segunda_arte_liberada(), "Visitante vencido + lin_mentor: a 3ª escolha existe")
	var lista: Array = gs.segundas_artes_para("boxing")
	var ids := lista.map(func(o): return str(o.id))
	checar(ids == ["gato_preto"], "sem mentor no roster, só O CAPUZ aparece (%s)" % str(ids))
	var o: Dictionary = lista[0]
	checar(str(o.taught_by) == "ENSINA: O CAPUZ" and str(o.passive_name) == "O LENÇOL" and bool(o.black_cat), "cartão: ENSINA: O CAPUZ, passiva O LENÇOL")
	# mais as de mentor
	gs.escola["roster"] = [{"campaign": 3, "kind": "disciple", "name": "BETO", "look": null, "end": "retire", "wins": 2, "art": "bjj"}]
	ids = gs.segundas_artes_para("boxing").map(func(x): return str(x.id))
	checar(ids == ["bjj", "gato_preto"], "3 cartões na fileira: Jiu-jitsu e O CAPUZ (%s)" % str(ids))
	gs.escola["roster"] = []
	# sem o Visitante vencido ou sem o nó não aparece
	var g2 := _novo("f10c2_escolha2", false, true)
	checar(not g2.gato_preto_liberada() and g2.segundas_artes_para("boxing").is_empty(), "sem o Visitante vencido: nada novo na fileira")
	_liberar(g2)
	var g3 := _novo("f10c2_escolha3", true, false)
	checar(g3.gato_preto_liberada() and g3.segundas_artes_para("boxing").is_empty(), "sem o lin_mentor: a fileira não existe (como as outras 2ªs artes)")
	_liberar(g3)
	# escolher
	gs.arte_id = ""
	gs.permanente["last_art"] = ""
	checar(gs.escolher_arte("boxing", 1, "gato_preto"), "escolher_arte com a 2ª arte gato_preto")
	checar(gs.segunda_arte == "gato_preto" and gs.motor_b != null and str(gs.motor_b.passiva.type) == "sheet", "motor B = O LENÇOL")
	checar(absf(float(gs.motor_b.passiva.ko_base) - 0.18) < 1e-9 and absf(float(gs.motor_b.passiva.ko_cap) - 0.27) < 1e-9
		and int(gs.motor_b.passiva.hits_to_fill) == 3 and absf(float(gs.motor_b.passiva.cover_s) - 1.2) < 1e-9, "plano B x0,6: ko_base 0,18 / ko_cap 0,27; contador e tempo ficam inteiros")
	checar(str(gs.permanente.get("last_second_art", "")) == "gato_preto", "a última 2ª arte lembra gato_preto")
	checar(gs.fala_mentor_pendente() == "", "sem fala de mentor para O CAPUZ")
	# a 3ª escolha não estraga a resolução automática
	checar(gs._linhagem.resolver_segunda("boxing", "auto").id == "gato_preto" and gs._linhagem.resolver_segunda("boxing", "xyz").ok == false, "'auto' lembra a última; id inventado é recusado")
	_liberar(gs)


# ---------------------------------------------------------------- save
func _teste_save() -> void:
	checar(SaveStore.VERSAO_ATUAL == 13, "o save continua v13")
	var gs := _novo("f10c2_save")
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs.segunda_arte = "gato_preto"
	gs._academia._atualizar_passiva()
	gs.fim = {}
	gs.sucessao = "none"
	gs.luta = {}
	var j: Dictionary = gs.para_save()
	checar(str(j.career.get("second_art", "")) == "gato_preto", "para_save grava second_art gato_preto")
	var vol := j.duplicate(true)
	gs.aplicar_save(vol)
	checar(gs.segunda_arte == "gato_preto" and gs.motor_b != null, "carga válida: a 2ª arte O LENÇOL volta")
	var ruim := j.duplicate(true)
	ruim.permanent.black_cat.world.erase(FIM)
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "sem a vitória no Visitante: a 2ª arte gato_preto é removida")
	ruim = j.duplicate(true)
	ruim.permanent.black_cat.world[FIM].won = 0
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "" and gs.motor_b == null, "won 0: removida e sem motor B")
	ruim = j.duplicate(true)
	ruim.permanent.skill_nodes = []
	ruim.career.active_nodes = []
	gs.aplicar_save(ruim)
	checar(gs.segunda_arte == "", "sem o lin_mentor: removida")
	ruim = j.duplicate(true)
	ruim.permanent["last_second_art"] = "gato_preto"
	gs.aplicar_save(ruim)
	checar(str(gs.permanente.get("last_second_art", "")) == "gato_preto" and gs.segunda_arte == "gato_preto", "last_second_art aceita gato_preto com a vitória")
	ruim = j.duplicate(true)
	ruim.permanent["last_second_art"] = "gato_preto"
	ruim.permanent.black_cat.world.erase(FIM)
	gs.aplicar_save(ruim)
	checar(not gs.permanente.has("last_second_art") or str(gs.permanente.last_second_art) != "gato_preto", "last_second_art gato_preto sem a vitória é descartada")
	# finish "sheet_ko" na luta salva só vale com a passiva sheet e vitória por K.O.
	var com_luta := j.duplicate(true)
	var opp: Dictionary = gs.lutas.adversarios[0]
	com_luta.career["fight"] = {"opponent": str(opp.id), "tactic": "aggressive", "seed": 7, "plan_b": true,
		"player": {"strength": 1.0e9, "agility": 1.0e9, "endurance": 1.0e9},
		"result": {"win": true, "ko": true, "t_ko": 5.0, "t_end": 5.0, "round": 2, "pct_player": 0.5, "pct_opponent": 0.0, "finish": "sheet_ko"}}
	gs.aplicar_save(com_luta)
	checar(str(gs.luta.get("result", {}).get("finish", "")) == "sheet_ko", "luta salva com finish sheet_ko e plan_b: mantida")
	com_luta.career.fight.erase("plan_b")
	gs.aplicar_save(com_luta)
	checar(not gs.luta.is_empty() and not gs.luta.result.has("finish"), "sheet_ko sem plan_b (a principal não é sheet): descartado")
	_liberar(gs)


# ---------------------------------------------------------------- aviso único
func _teste_aviso() -> void:
	var gs := _novo("f10c2_aviso")
	var a: Dictionary = gs.aviso_arte()
	checar(str(a.get("id", "")) == "night_final_art_notice" and str(a.get("text", "")) == "O CAPUZ APRENDEU UM JEITO", "quem já venceu antes: aviso pendente")
	checar(gs._beco.esconderijo().has("art_notice"), "o Esconderijo traz art_notice enquanto não foi visto")
	gs.aviso_arte_visto()
	checar(gs.aviso_arte().is_empty() and not gs._beco.esconderijo().has("art_notice"), "depois de visto, nunca mais")
	checar(gs.marco("night_final_art_notice"), "o marco night_final_art_notice foi gravado")
	var g2 := _novo("f10c2_aviso2", false)
	checar(g2.aviso_arte().is_empty() and not g2._beco.esconderijo().has("art_notice"), "sem o Visitante vencido não há aviso (nem a chave existe)")
	# prêmio do FIM DA LENDA: 1 linha a mais e o marco já gravado
	var b: Dictionary = g2._mundo.lutador(FIM)
	g2.permanente.black_cat.world[FIM] = {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": false, "clues": 0}
	var premio: Dictionary = g2._final.premio(b, true, true, false, {}, "")
	checar(str(premio.get("art_notice", "")) == "O CAPUZ APRENDEU UM JEITO" and g2.marco("night_final_art_notice"), "vencer o Visitante: o prêmio traz a linha e grava o marco")
	var depois: Dictionary = g2._final.premio(b, true, false, false, {}, "")
	checar(not depois.has("art_notice") and g2.aviso_arte().is_empty(), "o aviso não se repete")
	_liberar(g2)
	_liberar(gs)


# ---------------------------------------------------------------- minigame
func _teste_minigame() -> void:
	var gs := _novo("f10c2_minigame")
	gs.arte_id = "boxing"
	var com_arte := ""
	var da_outra := ""
	for k in gs.minigames.invite.kinds:
		var art := str(gs._treino._kind_cfg(str(k)).get("art", ""))
		if art == "boxing" and com_arte == "":
			com_arte = str(k)
		if art == "bjj" and da_outra == "":
			da_outra = str(k)
	checar(com_arte != "", "existe um minigame do Boxe para o teste")
	gs.segunda_arte = ""
	checar(absf(gs._treino._fator_arte(com_arte) - 1.0) < 1e-12, "sem 2ª arte: fator 1")
	gs.segunda_arte = "gato_preto"
	checar(absf(gs._treino._fator_arte(com_arte) - 1.0) < 1e-12, "2ª arte O LENÇOL (sem minigame): o minigame da principal fica com fator 1 (sorteio idêntico)")
	gs.segunda_arte = "bjj"
	checar(absf(gs._treino._fator_arte(com_arte) - (1.0 - gs.linhagem.split)) < 1e-12 and absf(gs._treino._fator_arte(da_outra) - gs.linhagem.split) < 1e-12,
		"2ª arte com minigame (Jiu-jitsu): a divisão de sempre (0,5 / 0,5)")
	_liberar(gs)


# ---------------------------------------------------------------- prévia e motivo
func _teste_previa_e_motivo() -> void:
	var gs := _novo("f10c2_previa")
	var gym := GymData.carregar()
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs.motor.passiva = gym.arte("boxing").passive.duplicate(true)
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()
	var bigorna := {"id": "adv_iron_chin", "locks": {"fast_hands": {"ko_per_streak": 0.0, "ko_cap": 0.0}}}
	var adv: Array = [2.0e9, 2.0e9, 2.0e9, bigorna]
	var info: Dictionary = gs._linhagem.plano_b_info(adv)
	checar(str(info.get("name", "")) == "O LENÇOL" and str(info.get("line", "")) == "PLANO B: O LENÇOL", "prévia: PLANO B: O LENÇOL (1 linha)")
	var soberano := dados.adversario("opp_nac_champ")
	var info2: Dictionary = gs._linhagem.plano_b_info([soberano.strength, soberano.agility, soberano.endurance, soberano.passive])
	checar(bool(info2.get("both_locked", false)) and str(info2.line) == "ELE TRAVA OS DOIS JEITOS", "Soberano: ELE TRAVA OS DOIS JEITOS")
	var jog := [2.0e9, 2.0e9, 2.0e9]
	var det: Dictionary = gs.motor_b.chance_detalhada(jog, adv, "aggressive")
	var est: Dictionary = gs.motor_b.estado_passiva(jog, adv, "aggressive")
	var bloco: Dictionary = gs._textos.passiva_da_previa(est, det, "aggressive", gs.motor_b)
	checar(str(bloco.get("kind", "")) == "sheet" and str(bloco.name) == "O LENÇOL" and "1,2" in str(bloco.line) and "40%" in str(bloco.line) and str(bloco.line).begins_with("A CADA 3 GOLPES"),
		"linha da passiva na prévia: 3 golpes, 1,2 s, 40%% (%s)" % str(bloco.get("line", "")))
	checar(bloco.state.has("fill_s") and float(bloco.state.fill_s) > 0.0 and float(bloco.state.ko_chance) <= 0.27 + 1e-9, "estado da prévia: enche em N s, K.O. <= 27% no plano B")
	checar(gs.texto_passiva("gato_preto", 1).begins_with("O LENÇOL: LEVOU 3"), "texto do cartão da passiva (art_card_gato_preto_fight)")
	# vitórias pelo pano contam em wins_passive
	checar(int(det.wins_passive) >= 0 and int(det.wins) >= int(det.wins_passive), "chance_detalhada conta os K.O. do pano (wins_passive)")
	# motivo da derrota
	var m := _motor_sheet(0.6)
	var ids := {}
	var short_ok := true
	for s in range(1, 400):
		var r := m.lutar([1.0e9, 1.0e9, 1.0e9], [3.0e9, 3.0e9, 3.0e9], "aggressive", s, true)
		if not r.win:
			var nota := m.nota_passiva(r, "aggressive")
			ids[str(nota.id)] = true
			if str(nota.id) == "pano_short":
				short_ok = short_ok and int(nota.n) >= 0 and int(nota.n) <= 3 and (r.covers as Array).is_empty()
	checar(short_ok, "pano_short: nunca cobriu, n = pontinhos")
	checar(ids.has("pano_short") or ids.has("pano_held") or ids.has("pano_never_hurt"), "o motivo da derrota usa um dos 3 ids do pano (%s)" % str(ids.keys()))
	var tx: Dictionary = gs._textos.passiva_nota_textos({"id": "pano_short", "n": 2, "r": 0}, 1)
	checar("2 DE 3" in str(tx.get("text", "")), "texto do motivo: SÓ 2 DE 3 GOLPES")
	_liberar(gs)


# ---------------------------------------------------------------- o que a tela lê
func _teste_info_da_tela() -> void:
	var gs := _novo("f10c2_info")
	var gym := GymData.carregar()
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs.motor.passiva = gym.arte("boxing").passive.duplicate(true)
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()
	var opp := dados.adversario("opp_nac_champ")
	var alvo := {"id": str(opp.id), "style": "boxing", "location": "center"}
	# luta com pano e K.O. debaixo do pano: procura uma semente
	var jog := [2.0e9, 1.0e9, 3.0e9]
	var adv := [4.0e9, 1.0e9, 1.0e9]
	var visto := {"pano": false, "ko_debaixo": false, "limpo": true}
	for s in range(1, 120):
		var r: Dictionary = gs.motor_b.lutar(jog, adv, "aggressive", s, true)
		var salvo: Dictionary = gs._luta._resultado_salvo(r)
		var info: Dictionary = gs._luta._montar_info_luta(alvo, r, salvo, {"opponent": str(opp.id), "tactic": "aggressive", "seed": s,
			"player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}, gs.motor_b)
		if not info.has("sheet") or str(info.passive) != "sheet":
			visto["limpo"] = false
			break
		for e in info.events:
			if int(e.who) < 0 or not e.has("sheet") or not e.has("covered"):
				visto["limpo"] = false
		var sh: Dictionary = info.sheet
		if not (sh.covers as Array).is_empty():
			visto["pano"] = true
			var cv: Dictionary = sh.covers[0]
			if not (cv.launch_t <= cv.cover_t and cv.cover_t <= cv.end_t and absf(cv.cover_t - cv.launch_t - 0.3) < 1e-6):
				visto["limpo"] = false
		if bool(sh.ko_under_cover):
			visto["ko_debaixo"] = true
			if absf(float(sh.ko_out_s) - 0.15) > 1e-9:
				visto["limpo"] = false
		elif float(sh.ko_out_s) != 0.0:
			visto["limpo"] = false
	checar(visto.limpo and visto.pano, "info da luta: info.sheet (pontinhos, panos com lançar/cobrir/sair), eventos só de lutadores, `sheet` e `covered` em cada um")
	checar(visto.ko_debaixo, "alguma luta termina em K.O. debaixo do pano: ko_under_cover e ko_out_s 0,15 (K.O. espera o pano sair)")
	# lutas sem a passiva do pano não ganham chaves novas
	var r2: Dictionary = gs.motor.lutar(jog, adv, "aggressive", 3, true)
	var info2: Dictionary = gs._luta._montar_info_luta(alvo, r2, gs._luta._resultado_salvo(r2), {"opponent": str(opp.id), "tactic": "aggressive", "seed": 3,
		"player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}, gs.motor)
	var sem_chave := not info2.has("sheet")
	for e in info2.events:
		sem_chave = sem_chave and not e.has("sheet") and not e.has("covered")
	checar(sem_chave, "luta de outra passiva: nenhuma chave nova (sheet/covered)")
	_liberar(gs)


# ---------------------------------------------------------------- o pano cai (critério 13) e o motor não quebra
func _teste_pano_cai() -> void:
	var m := _motor_sheet(0.6)
	var adv := [3.0e9, 2.0e9, 2.0e9]
	var jog := [2.0e9, 2.0e9, 3.0e9]
	var com := 0
	var n := 300
	for s in range(1, n + 1):
		var r := m.lutar(jog, adv, "aggressive", s, false)
		if not (r.covers as Array).is_empty():
			com += 1
	checar(float(com) / float(n) >= 0.9, "o pano cai em >= 90%% das lutas contra quem bate forte (%d de %d)" % [com, n])
	# determinismo: mesma semente, mesmo resultado
	var a := m.lutar(jog, adv, "aggressive", 77, true)
	var b := m.lutar(jog, adv, "aggressive", 77, true)
	checar(a.finish == b.finish and a.t_end == b.t_end and (a.events as Array).size() == (b.events as Array).size(), "mesma semente, mesma luta")
	# a cobertura nunca atravessa o gongo de um round
	var corta := true
	for s in range(1, 200):
		var r := m.lutar(jog, adv, "defensive", s, false)
		for cv in r.covers:
			var rl := float(dados.combate.round_length)
			corta = corta and floor(cv[1] / rl + 1e-9) == floor((cv[2] - 1e-9) / rl + 1e-9)
	checar(corta, "a cobertura nunca atravessa o gongo do round (round_length %s)" % str(dados.combate.round_length))
