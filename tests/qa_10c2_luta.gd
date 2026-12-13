extends SceneTree
## QA 10c2: luta REAL do dia com o plano B O LENCOL pela cena principal (GameState.lutar -> TelaLuta), com capturas em sequencia.
## Uso: Godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --script res://tests/qa_10c2_luta.gd -- --opp=<id> --f=<fator> [--tat=aggressive] [--sem=N]
##      [--out=<pasta>] [--local=gym] [--escala=0.1] [--max=3]  (max = quantos panos capturar em sequencia)
## Mede por quadro (relogio da luta, pontinhos, pano, sprite dele, avisos) e grava capturas nas janelas dos panos. Save so em user://test/.

const GS := preload("res://scripts/game_state.gd")
const PASTA := "user://test/qa10c2_luta/"

var gs: Node
var cena: Node
var OPP := ""
var F := 1.0
var TAT := "aggressive"
var SEM := 1
var OUT := ""
var LOCAL := "temple"
var ESCALA := 0.1
var MAXP := 3
var ARTE := "boxing"
var PASSIVA := 1
var falhas := 0
var log_linhas: PackedStringArray = []
var FPSMODE := false
var frames_fps: Array = []
var _last_us := 0


func ok(c: bool, msg: String) -> void:
	if not c:
		falhas += 1
	print(("OK     " if c else "FALHOU ") + msg)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--opp="): OPP = a.substr(6)
		if a.begins_with("--f="): F = float(a.substr(4))
		if a.begins_with("--tat="): TAT = a.substr(6)
		if a.begins_with("--sem="): SEM = int(a.substr(6))
		if a.begins_with("--out="): OUT = a.substr(6)
		if a.begins_with("--local="): LOCAL = a.substr(8)
		if a.begins_with("--escala="): ESCALA = float(a.substr(9))
		if a.begins_with("--max="): MAXP = int(a.substr(6))
		if a.begins_with("--arte="):
			ARTE = a.substr(7).split(":")[0]
			PASSIVA = int(a.substr(7).split(":")[1])
	FPSMODE = OS.get_cmdline_user_args().has('--fps')
	DirAccess.make_dir_recursive_absolute(OUT)
	await process_frame
	gs = root.get_node("GameState")
	await _montar()
	await _lutar()
	quit(1 if falhas > 0 else 0)


func _esperar(seg: float) -> void:
	await create_timer(seg, true, false, true).timeout


func _montar() -> void:
	gs.definir_assistido(false)
	gs.definir_modal(false)
	gs.inicializar(PASTA, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.rng.seed = SEM
	gs.pular_abertura()
	gs.permanente = {"legacy_total": 12, "career_number": 14, "careers_finished": 1, "best_wins": 2, "belts_won": 0,
		"arts_unlocked": ["boxing", "bjj", "muay_thai"], "last_art": ARTE, "passives_unlocked": ["boxing", "bjj", "muay_thai"]}
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	var mundo := {}
	for k in ["night_w1", "night_w2", "night_w3"]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo["night_final"] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}, "world": mundo}
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	gs.local_id = LOCAL
	gs.arte_id = ARTE
	gs.passiva_carreira = PASSIVA
	gs._atualizar_passiva()
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = not OS.get_cmdline_user_args().has('--baloes')
	gs.permanente["temple_reached"] = true
	gs.permanente["temple_campaign"] = 3
	gs._escola._gravar_marco("temple_arrival", {}, false)
	gs._escola._gravar_marco("temple_notice_seen", {}, false)
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	gs._gravar_marco("regional_league_opened", {}, false)
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var idx := -1
	for i in gs.lutas.adversarios.size():
		if str(gs.lutas.adversarios[i].id) == OPP:
			idx = i
	ok(idx >= 0, "adversario %s existe (indice %d)" % [OPP, idx])
	gs.indice_escada = idx
	gs.cinturao = false
	var opp: Dictionary = gs.lutas.adversarios[idx]
	var adv: Array = gs._luta._array_adversario(opp)
	gs.atributos = {"strength": adv[0] * F, "agility": adv[1] * F, "endurance": adv[2] * F}
	gs.definir_tatica(TAT)
	var jog: Array = gs._luta._atributos_array()
	var mu: Luta = gs._linhagem.motor_para(adv, TAT, jog)
	ok(mu == gs.motor_b, "o plano B O LENCOL entra (motor_para = motor_b) contra %s a x%.2f" % [OPP, F])
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	await _esperar(0.6)


func _dados_pano(tl: Node) -> Dictionary:
	var pn = tl._pn
	var l1: Dictionary = tl._l[1]
	return {"clock": tl._clock, "acesos": pn._acesos if pn != null else -1, "voo": pn != null and pn._voo.visible,
		"pano": pn != null and pn._pano.visible, "em_cena": pn != null and pn.em_cena(),
		"spr": (l1.spr as Node2D).visible, "sombra": (l1.sombra as Node2D).visible, "aviso_t": tl._aviso_t}


func _lutar() -> void:
	var info: Dictionary = gs.lutar()
	ok(not info.is_empty(), "GameState.lutar() devolveu a luta")
	if info.is_empty():
		return
	var sh: Dictionary = info.get("sheet", {})
	var covers: Array = sh.get("covers", [])
	var res: Dictionary = info.result
	print("RESULTADO win=%s ko=%s t_end=%.2f t_ko=%.2f finish=%s covers=%d full_no_time=%s ko_under_cover=%s plan_b=%s opp=%s" % [
		str(res.win), str(res.ko), float(res.t_end), float(res.t_ko), str(res.get("finish", "")), covers.size(), str(sh.get("full_no_time", false)),
		str(sh.get("ko_under_cover", false)), str(gs.luta.get("plan_b", false)), OPP])
	for c in covers:
		print("  pano: acerto %.3f cobre %.3f sai %.3f espera=%s cortado=%s lanca %.3f" % [float(c.hit_t), float(c.cover_t), float(c.end_t), str(c.waited), str(c.cut), float(c.launch_t)])
	var tl = cena.get_node("Fluxo").tela
	ok(tl.ativa and tl._pn != null, "a TelaLuta abriu com o pano (_pn)")
	if tl._pn == null:
		return
	print("PANO tamanho=%s altura=%.0f" % [tl._pn.tam, tl._pn._altura_do_adversario()])
	# janelas de captura em torno de cada pano
	var janelas: Array = []
	for c in covers:
		janelas.append([float(c.hit_t) - 0.25, float(c.end_t) + 0.5])
	var n_pano := 0
	var ultimo_aviso := -100.0
	var avisos_t: Array = []
	var q := 0
	var prev_acesos := -1
	var prev_pano := false
	var prev_voo := false
	var voo_ini := -1.0
	var cobre_ini := -1.0
	var tempo_real := 0.0
	var _t0 := Time.get_ticks_msec()
	while tl.ativa and not tl.finalizada and tl._clock < float(res.t_end) + 3.0:
		var dentro := false
		var qual := -1
		for k in janelas.size():
			if tl._clock >= float(janelas[k][0]) and tl._clock <= float(janelas[k][1]) and k < MAXP:
				dentro = true
				qual = k
		Engine.time_scale = ESCALA if dentro else 1.0
		if tl._pre != "" and Engine.get_process_frames() % 20 == 0:
			if tl._pre == 'falas':
				tl._fim_falas()
			else:
				tl._clique_geral()
		await process_frame
		var _now := Time.get_ticks_usec()
		if FPSMODE and _last_us > 0:
			frames_fps.append([tl._clock, (_now - _last_us) / 1000.0, Engine.get_frames_per_second()])
		_last_us = _now
		if Engine.get_process_frames() % 90 == 0 and not FPSMODE:
			print('  .. clock=%.2f ativa=%s fin=%s scale=%s pre=%s' % [tl._clock, str(tl.ativa), str(tl.finalizada), str(Engine.time_scale), str(tl._pre)])
		var d := _dados_pano(tl)
		if d.aviso_t != ultimo_aviso:
			ultimo_aviso = d.aviso_t
			avisos_t.append(float(d.clock))
		if d.voo and not prev_voo:
			voo_ini = float(d.clock)
		if d.em_cena and not prev_pano:
			cobre_ini = float(d.clock)
			print("TEMPO voo->coberto = %.3f s (voo em %.3f, coberto em %.3f)" % [cobre_ini - voo_ini, voo_ini, cobre_ini])
		prev_pano = d.em_cena
		prev_voo = d.voo
		if dentro:
			var linha := "t=%.3f acesos=%d voo=%s pano=%s em_cena=%s spr=%s sombra=%s" % [d.clock, d.acesos, str(d.voo), str(d.pano), str(d.em_cena), str(d.spr), str(d.sombra)]
			# nada de fora: coberto => sprite dele e sombra escondidos; fora do pano => sprite visivel
			if d.em_cena and (d.spr or d.sombra):
				ok(false, "NADA DE FORA: coberto mas o sprite/sombra dele aparece " + linha)
			if (not d.em_cena) and (not d.spr) and not tl._l[1].estado == "ko" and not d.pano:
				ok(false, "SUMIU: sem pano em cena e sprite escondido " + linha)
			log_linhas.append(linha)
			if not FPSMODE:
				var img := root.get_texture().get_image()
				img.save_png("%s/p%d_%04d_t%.2f.png" % [OUT, qual + 1, q, d.clock])
			q += 1
	Engine.time_scale = 1.0
	var l1: Dictionary = tl._l[1]
	print("FIM da luta: sprite dele visivel=%s sombra=%s em_cena=%s pano.visible=%s estado=%s" % [str((l1.spr as Node2D).visible), str((l1.sombra as Node2D).visible), str(tl._pn.em_cena()), str(tl._pn._pano.visible), str(l1.estado)])
	await _esperar(0.3)
	var img2 := root.get_texture().get_image()
	img2.save_png("%s/zz_fim.png" % OUT)
	print("AVISOS (relogio de cada aviso de texto): ", str(avisos_t))
	var min_gap := 1000.0
	for i in range(1, avisos_t.size()):
		min_gap = minf(min_gap, float(avisos_t[i]) - float(avisos_t[i - 1]))
	print("MENOR intervalo entre inicios de avisos = %.2f s (precisa >= 1,9 = 0,7 de vida + 1,2 de folga)" % min_gap)
	var f := FileAccess.open("%s/log.txt" % OUT, FileAccess.WRITE)
	f.store_string("\n".join(log_linhas))
	f.close()
	if FPSMODE:
		var cv2: Array = covers
		var fases := {"antes": [], "voo": [], "cobertura": [], "saida": [], "resto": []}
		for fr in frames_fps:
			var c: float = fr[0]
			var fz := "resto"
			for cc in cv2:
				if c >= float(cc.hit_t) - 2.0 and c < float(cc.cover_t) - 0.2: fz = "antes"
				if c >= float(cc.cover_t) - 0.2 and c < float(cc.cover_t): fz = "voo"
				if c >= float(cc.cover_t) and c < float(cc.end_t) - 0.2: fz = "cobertura"
				if c >= float(cc.end_t) - 0.2 and c < float(cc.end_t) + 0.3: fz = "saida"
			fases[fz].append(fr)
		for k in fases:
			var arr: Array = fases[k]
			if arr.is_empty(): continue
			var soma := 0.0
			var mx := 0.0
			var pic := 0
			for fr in arr:
				soma += fr[1]
				mx = maxf(mx, fr[1])
				if fr[1] > 33.4: pic += 1
			print("FPS %-10s quadros=%d media=%.2f ms (%.0f fps) max=%.1f ms picos>33ms=%d" % [k, arr.size(), soma / arr.size(), 1000.0 * arr.size() / soma, mx, pic])
		for fr in frames_fps:
			if fr[1] > 33.4 and fr[0] > 0.0:
				print("PICO t=%.3f dt=%.1f ms fps_motor=%d" % [fr[0], fr[1], fr[2]])
	print("RESUMO falhas=%d" % falhas)

