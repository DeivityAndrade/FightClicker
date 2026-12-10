extends SceneTree
## QA 10b: lutas REAIS do chefe Cornelio (2 fases) pela cena principal, sem forcar evento.
## Uso: Godot --path . [--headless] --script res://tests/qa_10b_luta_real.gd -- [--blocos] [--real] [--escala=3] [--m=1.0] [--arte=boxing:1] [--semente=N]
## --blocos = T16 (varre sementes e tamanhos: lencol, sumico da fase 1, carta e JA VI! da fase 2, pela logica + eventos);
## --real   = luta(s) na cena: lencol na entrada, sumico/aviso, virada, vida que passa, carta, JA VI!, fim. Save so em user://test/.

const GS := preload("res://scripts/game_state.gd")
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const VAMPIRO := "opp_ringue_vampiro"
const PASTA := "user://test/qa10b_real/"
var ARTE := "boxing"
var PASSIVA := 1
var LENDA := 150
var SEM_GARAGEM := false
const SOMA2 := 46.5e12

var gs: Node
var cena: Node
var falhas := 0
var total := 0
var escala := 3.0
var M := 1.0
var SEMENTE := 3
var CAPTURAS := ""
var PULAR := false
var MUNDO := {}


func ok(c: bool, msg: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("OK     " if c else "FALHOU ") + msg)


func _vulto(m: float) -> Dictionary:
	var soma := SOMA2 * m
	return {"strength": 0.35 * soma, "agility": 0.3 * soma, "endurance": 0.35 * soma}


func _mundo_ate_w2() -> Dictionary:
	var d := OS.get_environment("QA10B_DESAFIO") != ""
	return {W1: {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": d, "clues": 0},
		W2: {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": d, "clues": 0}}


func _montar(local: String, mundo: Dictionary = {}) -> void:
	if cena != null:
		cena.queue_free()
		cena = null
		await process_frame
	gs.definir_assistido(false)
	if gs.ronda_ativa != "":
		gs.ronda_voltar()
		gs.ronda_ativa = ""
	gs.definir_modal(false)
	gs.inicializar(PASTA, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.rng.seed = 1
	gs.pular_abertura()
	gs.atributos = {"strength": 300.0, "agility": 60.0, "endurance": 200.0}
	gs.treino = 800.0
	gs.dinheiro = 0.0
	gs.fama = 0
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.permanente = {"legacy_total": 12, "career_number": 14, "careers_finished": 1, "best_wins": 2, "belts_won": 0, "arts_unlocked": ["boxing", "bjj", "muay_thai"], "last_art": "boxing"}
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.arte_id = ARTE
	gs.passiva_carreira = PASSIVA
	gs._atualizar_passiva()
	gs.aparelhos_montados_ids = ["punching_bag", "treadmill", "jump_rope", "speed_bag"]
	gs.foco = "punching_bag"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["first_regional_belt_campaign"] = 1
	gs.permanente["first_national_belt_campaign"] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	if local == "temple":
		gs.permanente["temple_reached"] = true
		gs.permanente["temple_campaign"] = 3
		gs._escola._gravar_marco("temple_arrival", {}, false)
		gs.escola["lines_seen"]["cl_primeiro_templo"] = 3
	gs._escola._gravar_marco("temple_notice_seen", {}, false)
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	if not SEM_GARAGEM:
		gs._gravar_marco("garage_saved", {}, false)
		gs._gravar_marco("garage_saved_seen", {}, false)
	gs._gravar_marco("regional_league_opened", {}, false)
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var bc := {"legend": LENDA, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(LENDA), "open_campaign": 3, "alley": alley,
		"boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false},
			VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}}}
	if not mundo.is_empty():
		bc["world"] = mundo
	gs.permanente["black_cat"] = bc
	gs.local_id = local
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs._recalcular_bonus()
	gs._ronda.atualizar_visivel()
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	await _esperar(0.6)


func _esperar(seg: float) -> void:
	await create_timer(seg, true, false, true).timeout


func _fluxo() -> Node:
	return cena.get_node("Fluxo")


func _capuz() -> bool:
	for _i in 420:
		if bool(gs.capuz_info().get("clickable", false)):
			return true
		gs.tick(1.0)
	return false


## Esconderijo -> IR -> aproximacao (pulada) -> previa. Devolve a previa.
func _ate_a_previa(lutador: String) -> Dictionary:
	ok(_capuz(), "capuz clicavel (%s)" % gs.local_id)
	cena.get_node("Sala").capuz_clicado.emit()
	await _esperar(0.8)
	var j = _fluxo().janela
	ok(j != null and j.get_script() != null and str(j.get_script().resource_path).ends_with("tela_esconderijo.gd"), "o capuz abre o Esconderijo (modo chave)")
	gs.set_process(false)
	j.ir_pedido.emit("world", lutador)
	await _esperar(0.6)
	ok(gs.ronda_ativa == "world", "IR abre a noite mundial")
	var jg = gs.ronda_jogo()
	jg.sustos = 1
	jg.vistos = 0
	jg.fase = "fim"
	gs.tick(0.01)
	for _i in 400:
		if str(gs.briga_estado().get("fase", "")) == "previa":
			break
		gs.tick(0.05)
	for _i in 60:
		var jn = _fluxo().janela
		if jn != null and str(jn.get_script().resource_path).ends_with("janela_previa_briga.gd"):
			break
		await _esperar(0.1)
	await _esperar(0.4)
	return gs.briga_previa()



const PASTA_BUSCA := "user://test/qa10b_busca/"


func _instancia(local: String, mundo: Dictionary) -> Node:
	for f in DirAccess.get_files_at(PASTA_BUSCA):
		DirAccess.remove_absolute(PASTA_BUSCA + f)
	DirAccess.make_dir_recursive_absolute(PASTA_BUSCA)
	var g: Node = GS.new()
	g.inicializar(PASTA_BUSCA, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.baloes_escondidos = true
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		g.permanente[k] = 1
	g.permanente["center_reached"] = true
	g.permanente["elite_reached"] = true
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.arte_id = ARTE
	g.passiva_carreira = PASSIVA
	g._atualizar_passiva()
	g.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var bc := {"legend": 150, "rounds": 30, "scares": 9, "shown_level": g.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": alley,
		"boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false},
			VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}}}
	if not mundo.is_empty():
		bc["world"] = mundo
	g.permanente["black_cat"] = bc
	g.local_id = local
	return g



func _fim_real(info: Dictionary) -> float:
	var r: Dictionary = info.result
	return float(r.t_ko) if bool(r.ko) else float(r.t_end)


func _initialize() -> void:
	var modo := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arte="):
			ARTE = a.substr(7).split(":")[0]
			PASSIVA = int(a.substr(7).split(":")[1])
		if a.begins_with("--escala="):
			escala = float(a.substr(9))
		if a.begins_with("--m="):
			M = float(a.substr(4))
		if a == "--pular":
			PULAR = true
		if a.begins_with("--capturas="):
			CAPTURAS = a.substr(11)
			DirAccess.make_dir_recursive_absolute(CAPTURAS)
		if a.begins_with("--semente="):
			SEMENTE = int(a.substr(10))
		if a in ["--blocos", "--real", "--lote", "--fechar", "--lencol"]:
			modo = a
	await process_frame
	gs = root.get_node("GameState")
	match modo:
		"--blocos":
			_t16_blocos()
		"--lote":
			await _lote()
		"--fechar":
			await _fechar_no_meio()
		"--lencol":
			await _lencol_briga()
			await _lencol_pontos()
		_:
			var rec := await _real(M, SEMENTE, true)
			_julgar(rec, false)
	print("RESUMO %d itens, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


# ------------------------------------------------------------------ T16 pela logica (sem tela): o que a tela mostra vem destes eventos
func _sumicos_fase1(ev: Array, venceu: bool) -> Array:
	var r: Array = []
	var n := 0
	var ko_t := -1.0
	for e in ev:
		var esq: bool = str(e.get("type", "")) == "dodge" or str(e.get("kind", "")) == "dodge"
		if esq:
			if int(e.target) == 1:
				r.append(["esquiva", float(e.t)])
		elif int(e.who) == 1 and not bool(e.get("blocked", false)):
			if n == 0 or n % 3 == 0:
				r.append(["ataque", float(e.t)])
			n += 1
		elif int(e.target) == 1 and bool(e.get("opp_block", false)):
			r.append(["trava", float(e.t)])
		if bool(e.get("ko", false)) and int(e.target) == 1:
			ko_t = float(e.t)
	if r.is_empty() and ko_t >= 0.0 and venceu:
		r.append(["queda", ko_t])
	return r


func _t16_blocos() -> void:
	## Cada luta e a REAL (briga_lutar, eventos formatados como a tela recebe), uma instancia nova por luta; 3 taticas.
	var gym := GymData.carregar()
	var n_sem := int(OS.get_environment("QA10B_SEM")) if OS.get_environment("QA10B_SEM") != "" else 10
	for m in [1.0, 1.2, 3.0, 6.0]:
		var n := 0
		var f1_ok := 0
		var f1_ataque := 0
		var f1_esq := 0
		var f1_queda := 0
		var f2 := 0
		var f2_ok := 0
		var f2_bloq := 0
		var vida_ok := 0
		var vit := 0
		var sem_sumico: Array = []
		for tat_i in 3:
			for sem in range(1, n_sem + 1):
				var info := _luta_chefe(m, tat_i, sem)
				if info.is_empty():
					continue
				n += 1
				var infos: Array = info.get("phase_infos", [])
				var ev1: Array = (infos[0] as Dictionary).events if not infos.is_empty() else info.events
				var venceu1 := int(info.phase_end) == 2
				var sm := _sumicos_fase1(ev1, venceu1)
				if not sm.is_empty():
					f1_ok += 1
					match str(sm[0][0]):
						"queda": f1_queda += 1
						"esquiva": f1_esq += 1
						_: f1_ataque += 1
				else:
					sem_sumico.append("t%d/s%d" % [tat_i, sem])
				if int(info.phase_end) == 2:
					f2 += 1
					var tem := false
					for e in info.events:
						if int(e.who) == 0 and str(e.get("type", "")) != "":
							tem = true
							break
					if tem:
						f2_ok += 1
					var p1: float = float((infos[0] as Dictionary).get("result", {}).get("pct_player", -1.0)) if not infos.is_empty() else -1.0
					if absf(float(info.life_start_2) - p1) < 1e-6:
						vida_ok += 1
				if bool(info.result.win) and int(info.phase_end) == 2:
					vit += 1
		print("T16 %s/%d x%.1f: lutas=%d vitoria=%d%% | fase1: sumico=%d/%d (ataque %d, esquiva %d, queda %d) | fase2: %d, golpe do vulto=%d, vida passa=%d | sem sumico: %s" % [ARTE, PASSIVA, m, n, vit * 100 / maxi(n, 1), f1_ok, n, f1_ataque, f1_esq, f1_queda, f2, f2_ok, vida_ok, str(sem_sumico)])
		ok(n > 0 and f1_ok == n, "T16 %s/%d x%.1f: sumico da fase 1 (ataque, esquiva, trava ou queda) em %d/%d" % [ARTE, PASSIVA, m, f1_ok, n])
		ok(f2_ok == f2, "T16 %s/%d x%.1f: o vulto golpeia na fase 2 (JA VI! no 1o golpe) em %d/%d" % [ARTE, PASSIVA, m, f2_ok, f2])
		ok(vida_ok == f2, "T7 %s/%d x%.1f: life_start_2 = pct_player do fim da fase 1 em %d/%d" % [ARTE, PASSIVA, m, vida_ok, f2])


## Uma luta real do chefe (so logica): instancia nova, capuz, aproximacao, atributos, LUTAR na tatica `tat_i` com a semente.
func _luta_chefe(m: float, tat_i: int, semente: int) -> Dictionary:
	var g := _instancia("temple", _mundo_ate_w2())
	var info := {}
	for _i in 420:
		if g.capuz_info().get("clickable", false):
			break
		g.tick(1.0)
	if not g.ronda_ir("world", W3).is_empty():
		var jg: RondaLogica = g.ronda_jogo()
		jg.sustos = 1
		jg.vistos = 0
		jg.fase = "fim"
		g.tick(0.01)
		g._rng_ronda.seed = semente
		g.atributos = _vulto(m)
		info = g.briga_lutar(str(g.lutas.taticas[tat_i].id))
	g.aguardar_motivo()
	g.free()
	return info


# ------------------------------------------------------------------ uma luta REAL na cena (fases, virada, carta, JA VI!)
func _real(m: float, semente: int, falar: bool, parar_em: String = "") -> Dictionary:
	MUNDO = _mundo_ate_w2()
	await _montar("temple", MUNDO)
	var rotulo := "%s/%d x%.2f s%d" % [ARTE, PASSIVA, m, semente]
	print("=== CORNELIO real %s ===" % rotulo)
	var prev := await _ate_a_previa(W3)
	ok(int(prev.get("phases", 0)) == 2, "%s: previa de 2 fases (numero %s%%)" % [rotulo, str(prev.get("percent", "?"))])
	gs._rng_ronda.seed = semente
	gs.atributos = _vulto(m)
	var tela = _fluxo().tela
	tela.visible = false
	_fluxo()._lutar_briga(str(gs.lutas.taticas[0].id))
	await process_frame
	tela = _fluxo().tela
	var info: Dictionary = tela.luta
	var rec := {"rotulo": rotulo, "fase1_warn": 0, "fase1_vanish": 0, "lencol_entrada": false, "lencol_meio": false, "cartas_ent": 0, "cartas_ja_vi": 0,
		"t_primeira_ja_vi": -1.0, "barra_f2": -1.0, "viu_fase2": false, "modos": [], "virada_real": 0.0, "carta_real": 0.0, "final": ""}
	var vistos := {}
	var ult_modo := ""
	var ult_spr := ""
	var t_modo := 0.0
	Engine.time_scale = escala
	var t0 := Time.get_ticks_msec()
	var terminou := false
	var fase_ant := 1
	var t_modo_ms := 0
	var pre_ms := 0
	var ult_cap := -1.0
	var n_cap := 0
	var hud_virada: Array = []
	while (Time.get_ticks_msec() - t0) / 1000.0 * escala < 160.0:
		await process_frame
		var mn = tela._mn
		if mn == null:
			continue
		var real := (Time.get_ticks_msec() - t0) / 1000.0
		var fase: int = int(mn.fase)
		var modo: String = str(mn._modo)
		var spr: String = str(tela._l[1].spr.nome_sprite)
		if fase == 1:
			if spr != ult_spr:
				if spr.find("warn") >= 0:
					rec.fase1_warn += 1
				if spr.find("vanish") >= 0:
					rec.fase1_vanish += 1
			if str(mn._camadas) == "arena_ringue":
				if tela._pre == "mundo" and tela._clock < 0.0:
					rec.lencol_entrada = true
				elif tela._pre == "" and tela._clock > 0.2:
					rec.lencol_meio = true
		ult_spr = spr
		if fase == 2 and not rec.viu_fase2:
			rec.viu_fase2 = true
			rec.barra_f2 = float(tela._barras[0].pct)
			rec["life_start_2"] = float(tela.luta.get("life_start_2", -1.0))
			rec["opp_f2"] = str(tela._opp_id)
		if modo != ult_modo:
			if ult_modo == "virada":
				rec.virada_real = (real - t_modo) * escala
			if ult_modo == "carta":
				rec.carta_real = (real - t_modo) * escala
			if modo != "":
				rec.modos.append(modo)
				t_modo = real
			ult_modo = modo
		if modo == "virada":
			hud_virada.append(str(tela._opp_id))
			if tela._hud_nome_o != null:
				rec["hud_nome_virada"] = (rec.get("hud_nome_virada", []) as Array) + [str(tela._hud_nome_o.text)]
				rec["hud_barra_virada"] = (rec.get("hud_barra_virada", []) as Array) + [float(tela._barras[1].pct)]
		if CAPTURAS != "" and (modo in ["virada", "carta"] or (fase == 2 and tela._pre == "" and tela._clock < 1.3 and tela._clock > 0.0)) and real - ult_cap >= 0.35:
			ult_cap = real
			var img: Image = root.get_viewport().get_texture().get_image()
			img.save_png("%s/%s_%02d_t%.2f_%s_f%d.png" % [CAPTURAS, "cap", n_cap, real, modo if modo != "" else "luta", fase])
			n_cap += 1
		for n in tela._mundo.get_children():
			if n is Node2D and n.z_index == 2600 and not vistos.has(n.get_instance_id()):
				vistos[n.get_instance_id()] = true
				if fase == 2 and modo == "carta":
					rec.cartas_ent += 1
				elif fase == 2:
					rec.cartas_ja_vi += 1
					if rec.t_primeira_ja_vi < 0.0:
						rec.t_primeira_ja_vi = float(tela._clock)
		if PULAR:
			if tela._pre == "mundo":
				if pre_ms == 0:
					pre_ms = Time.get_ticks_msec()
				elif Time.get_ticks_msec() - pre_ms > int(450.0 / escala):
					rec["pulos"] = int(rec.get("pulos", 0)) + 1
					tela._clique_geral()
					pre_ms = 0
			else:
				pre_ms = 0
		if parar_em == "fase1" and fase == 1 and tela._pre == "" and tela._clock > 1.5:
			break
		if parar_em == "virada" and modo == "virada" and (Time.get_ticks_msec() - t_modo_ms) > 400:
			break
		if parar_em == "fase2" and fase == 2 and tela._pre == "" and tela._clock > 0.6:
			break
		if modo == "virada" and t_modo_ms == 0:
			t_modo_ms = Time.get_ticks_msec()
		var jn = _fluxo().janela
		if jn != null and str(jn.get_script().resource_path).ends_with("janela_premio_briga.gd"):
			terminou = true
			rec["premio"] = jn
			break
	Engine.time_scale = 1.0
	rec["terminou"] = terminou
	rec["phase_end"] = int(gs.luta_atual().get("phase_end", info.get("phase_end", 0))) if false else int(info.get("phase_end", 0))
	rec["win"] = bool(info.get("result", {}).get("win", false)) if info.get("phase_end", 2) == 2 else false
	rec["hud_virada"] = hud_virada
	# o primeiro golpe do vulto na fase 2 (do resultado decidido)
	var f2: Dictionary = {}
	var d2: Variant = tela._dados_f2
	if d2 is Dictionary and not (d2 as Dictionary).is_empty():
		f2 = d2
	rec["f2_primeiro_golpe"] = -1.0
	if not f2.is_empty():
		for e in f2.events:
			if int(e.who) == 0:
				rec["f2_primeiro_golpe"] = float(e.t)
				break
	if falar:
		ok(terminou, "%s: a luta termina sozinha e abre a janela do premio" % rotulo)
	return rec


func _julgar(rec: Dictionary, esperado_f2: bool) -> void:
	var r: String = rec.rotulo
	ok(bool(rec.lencol_entrada), "%s: o LENCOL cobre o ringue na ENTRADA" % r)
	ok(not bool(rec.lencol_meio), "%s: nenhum lencol no meio da fase 1" % r)
	ok(int(rec.fase1_warn) + int(rec.fase1_vanish) >= 1, "%s: sumico do Magno na fase 1 (cartola treme %d, some na queda %d)" % [r, rec.fase1_warn, rec.fase1_vanish])
	if bool(rec.viu_fase2):
		if not PULAR and float(rec.virada_real) > 0.0 and M >= 1.0:
			ok(absf(float(rec.virada_real) - 5.0) < 0.6 * escala and float(rec.carta_real) > 1.0, "%s: virada LONGA (%.2f s, esperado ~5) e carta %.2f s na 1a vez" % [r, rec.virada_real, rec.carta_real])
		ok(rec.modos.has("virada"), "%s: houve a VIRADA (%s)" % [r, str(rec.modos)])
		ok(rec.modos.has("carta"), "%s: houve a CARTA da fase 2" % r)
		ok(int(rec.cartas_ent) >= 1, "%s: a carta aparece na entrada da fase 2 (%d)" % [r, rec.cartas_ent])
		ok(int(rec.cartas_ja_vi) >= 1, "%s: JA VI! (carta erguida) durante a fase 2 (%d vezes)" % [r, rec.cartas_ja_vi])
		var p: float = float(rec.t_primeira_ja_vi)
		var g: float = float(rec.f2_primeiro_golpe)
		ok(g < 0.0 or (p >= 0.0 and p - g <= 0.35 and p - g >= -0.1), "%s: o 1o JA VI! cai no 1o golpe do vulto (golpe %.2f s, carta %.2f s)" % [r, g, p])
		ok(absf(float(rec.barra_f2) - float(rec.life_start_2)) <= 0.02, "%s: a barra do vulto comeca na vida que sobrou (barra %.3f, life_start_2 %.3f)" % [r, rec.barra_f2, rec.life_start_2])
		ok(str(rec.opp_f2) == "night_w3", "%s: na fase 2 o adversario e o Cornelio (%s)" % [r, str(rec.opp_f2)])
	else:
		ok(esperado_f2, "%s: a luta acabou na fase 1 (%s)" % [r, str(rec.modos)])
	var hn: Array = rec.get("hud_nome_virada", [])
	if not hn.is_empty():
		print("  HUD na virada: nome %s -> %s, barra do adversario %.2f -> %.2f" % [hn[0], hn[-1], rec.hud_barra_virada[0], rec.hud_barra_virada[-1]])
		ok(str(hn[-1]).find("CARTOLA DE VERDADE") >= 0 and float(rec.hud_barra_virada[-1]) >= 0.99, "%s: o HUD vira o Cornelio (nome e barra cheia) ate o fim da virada" % r)
	print("  modos=%s virada=%.2fs carta=%.2fs hud_na_virada=%s" % [str(rec.modos), rec.virada_real, rec.carta_real, str(rec.hud_virada.slice(0, 1) + rec.hud_virada.slice(-1))])


func _lote() -> void:
	for m in [0.5, 1.2, 3.0, 6.0]:
		var rec := await _real(m, 5, true)
		_julgar(rec, m < 1.0)
		if m < 1.0:
			ok(rec.modos.has("final"), "%s: a derrota tem a cena final do coelho" % rec.rotulo)


func _fechar_no_meio() -> void:
	## T17 na cena real: fecha o jogo no meio da fase 1, da virada e da fase 2; reabre e confere que o resultado foi gravado 1 vez.
	for etapa in ["fase1", "virada", "fase2"]:
		MUNDO = _mundo_ate_w2()
		var rec := await _real(3.0, 5, false, etapa)
		var antes_f: Dictionary = (gs.permanente["black_cat"]["world"].get(W3, {}) as Dictionary).duplicate(true)
		var antes_leg: int = int(gs.permanente["black_cat"].get("legend", 0))
		var antes_rounds: int = int(gs.permanente["black_cat"].get("rounds", 0))
		var cap_antes: String = str(gs.capuz.open)
		ok(int(antes_f.get("won", 0)) == 1 and antes_leg > 150, "T17 %s: o resultado ja estava gravado (won %d, lenda %d)" % [etapa, int(antes_f.get("won", 0)), antes_leg])
		Engine.time_scale = 1.0
		cena.queue_free()
		cena = null
		await process_frame
		gs.definir_modal(false)
		gs.inicializar(PASTA, "res://data/config.json")
		gs.carregar_save()
		var f2: Dictionary = gs.permanente.get("black_cat", {}).get("world", {}).get(W3, {})
		ok(int(f2.get("won", 0)) == 1 and int(f2.get("lost", 0)) == 0 and bool(f2.get("phase2_seen", false)), "T17 %s: reabrir: won 1, lost 0, phase2_seen (ficha %s)" % [etapa, str(f2)])
		ok(int(gs.permanente["black_cat"].get("legend", 0)) == antes_leg and int(gs.permanente["black_cat"].get("rounds", 0)) == antes_rounds, "T17 %s: lenda e rounds iguais (sem duplicar nem perder)" % etapa)
		ok(str(gs.capuz.open) == "", "T17 %s: sem noite aberta depois de reabrir (capuz gasto)" % etapa)
		ok(gs.ronda_ativa == "", "T17 %s: sem ronda travada" % etapa)


## T20: com o chefe vencido, uma briga comum da noite (Magno Sumico, so desafio) termina com O LENCOL no golpe final (so visual).
func _lencol_briga() -> void:
	for venceu_chefe in [false, true]:
		var mundo := _mundo_ate_w2()
		if venceu_chefe:
			mundo[W3] = {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": false, "clues": 0, "phase2_seen": true}
		await _montar("temple", mundo)
		var prev := await _ate_a_previa(W1)
		gs._rng_ronda.seed = 9
		gs.atributos = _vulto(3.0)
		var tela = _fluxo().tela
		tela.visible = false
		_fluxo()._lutar_briga(str(gs.lutas.taticas[0].id))
		await process_frame
		tela = _fluxo().tela
		var info: Dictionary = tela.luta
		var marcados := 0
		for e in info.events:
			if bool(e.get("lencol", false)):
				marcados += 1
		var camada := 0
		Engine.time_scale = escala
		var t0 := Time.get_ticks_msec()
		var terminou := false
		while (Time.get_ticks_msec() - t0) / 1000.0 * escala < 60.0:
			await process_frame
			for n in tela._mundo.get_children():
				if n.has_method("parar") and str(n.get("nome_sprite")) == "vulto_lencol":
					camada += 1
			var jn = _fluxo().janela
			if jn != null and str(jn.get_script().resource_path).ends_with("janela_premio_briga.gd"):
				terminou = true
				break
		Engine.time_scale = 1.0
		var ko := bool(info.result.get("ko", false)) and bool(info.result.get("win", false)) and str(info.result.get("finish", "damage")) not in ["submission", "ground_stop"]
		ok(terminou, "T20 chefe vencido=%s: a briga termina" % str(venceu_chefe))
		if venceu_chefe and ko:
			ok(marcados == 1 and camada > 0, "T20: O LENCOL marca o golpe final (eventos marcados %d, quadros com a capa %d)" % [marcados, camada])
		elif not venceu_chefe:
			ok(marcados == 0 and camada == 0, "T20: sem vencer o chefe nao ha lencol (marcados %d, capa %d)" % [marcados, camada])
		else:
			print("INFO T20: a briga nao foi K.O. de dano (finish %s): sem lencol" % str(info.result.get("finish", "")))
		print("  T20 venceu_chefe=%s ko=%s win=%s fim=%.2f marcados=%d capa=%d" % [str(venceu_chefe), str(ko), str(info.result.win), _fim_real(info), marcados, camada])


## Vitoria por pontos com o chefe vencido: acha (m, tatica, semente) por logica e roda na cena: a capa tem de aparecer no gongo.
func _lencol_pontos() -> void:
	var achou := {}
	for m in [0.0016, 0.002, 0.0024, 0.0028, 0.0032, 0.004, 0.005]:
		for ti in 3:
			for sem in range(1, 25):
				var mundo := _mundo_ate_w2()
				mundo[W3] = {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": false, "clues": 0, "phase2_seen": true}
				var g := _instancia("temple", mundo)
				for _i in 420:
					if g.capuz_info().get("clickable", false):
						break
					g.tick(1.0)
				var info := {}
				if not g.ronda_ir("world", W1).is_empty():
					var jg: RondaLogica = g.ronda_jogo()
					jg.sustos = 1
					jg.vistos = 0
					jg.fase = "fim"
					g.tick(0.01)
					g._rng_ronda.seed = sem
					g.atributos = _vulto(m)
					info = g.briga_lutar(str(g.lutas.taticas[ti].id))
				g.aguardar_motivo()
				g.free()
				if not info.is_empty() and bool(info.result.win) and not bool(info.result.ko):
					achou = {"m": m, "ti": ti, "sem": sem}
					break
			if not achou.is_empty():
				break
		if not achou.is_empty():
			break
	ok(not achou.is_empty(), "T20 pontos: achei uma vitoria por pontos (%s)" % str(achou))
	if achou.is_empty():
		return
	var mundo2 := _mundo_ate_w2()
	mundo2[W3] = {"won": 1, "lost": 0, "first_win_campaign": 13, "challenge": false, "clues": 0, "phase2_seen": true}
	await _montar("temple", mundo2)
	await _ate_a_previa(W1)
	gs._rng_ronda.seed = int(achou.sem)
	gs.atributos = _vulto(float(achou.m))
	var tela = _fluxo().tela
	tela.visible = false
	_fluxo()._lutar_briga(str(gs.lutas.taticas[int(achou.ti)].id))
	await process_frame
	tela = _fluxo().tela
	var info2: Dictionary = tela.luta
	var camada := 0
	var gongo_visto := false
	Engine.time_scale = escala
	var t0 := Time.get_ticks_msec()
	var terminou := false
	while (Time.get_ticks_msec() - t0) / 1000.0 * escala < 90.0:
		await process_frame
		for n in tela._mundo.get_children():
			if n.has_method("parar") and str(n.get("nome_sprite")) == "vulto_lencol":
				camada += 1
		var jn = _fluxo().janela
		if jn != null and str(jn.get_script().resource_path).ends_with("janela_premio_briga.gd"):
			terminou = true
			break
	Engine.time_scale = 1.0
	ok(terminou, "T20 pontos: a luta termina e abre o premio")
	ok(bool(info2.result.win) and not bool(info2.result.ko), "T20 pontos: foi vitoria por pontos (fim %.2f)" % float(info2.result.t_end))
	ok(camada > 0, "T20 pontos: O LENCOL aparece no gongo (%d quadros com a capa)" % camada)
