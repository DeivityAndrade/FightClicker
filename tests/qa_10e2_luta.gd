extends SceneTree
## QA 10e2: luta REAL do DONO DO TORNEIO pela cena principal (GameState.lutar -> TelaLuta), EM MOVIMENTO, por quadro.
## Registra por quadro: relogio, fase, folha/quadro dele, aviso, janela, almas, fio dourado (largura em px), brilho por cima do pano, letreiro, pano, vinheta, e a troca de fase.
## Captura: a cada 0,5 s; a cada quadro enquanto o fio dourado existe; a cada 0,1 s perto de cada sinal; a cada 0,25 s na troca e na vinheta.
## Uso: Godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --script res://tests/qa_10e2_luta.gd -- --arte=boxing --f=1.0 --tat=aggressive --sem=1 --out=<pasta>
##      [--primeira] (1a luta: vinheta completa + troca de 3 s) [--lencol] [--sem-fotos] [--pas=1|2]
## Save so em user://test/ (e APPDATA apontado para uma pasta temporaria pelo chamador).

const PASTA := "user://test/qa10e2_luta/"
const DONO := "opp_sec_demonio"

var gs: Node
var cena: Node
var ARTE := "boxing"
var F := 1.0
var TAT := "aggressive"
var SEM := 1
var OUT := ""
var FOTOS := true
var PRIMEIRA := false
var PULAR := false
var PAS := 1
var falhas := 0
var linhas: PackedStringArray = []


func ok(c: bool, msg: String) -> void:
	if not c:
		falhas += 1
	print(("OK     " if c else "FALHOU ") + msg)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arte="): ARTE = a.substr(7)
		if a.begins_with("--f="): F = float(a.substr(4))
		if a.begins_with("--tat="): TAT = a.substr(6)
		if a.begins_with("--sem="): SEM = int(a.substr(6))
		if a.begins_with("--out="): OUT = a.substr(6)
		if a.begins_with("--pas="): PAS = int(a.substr(6))
	FOTOS = not OS.get_cmdline_user_args().has("--sem-fotos")
	PRIMEIRA = OS.get_cmdline_user_args().has("--primeira")
	PULAR = OS.get_cmdline_user_args().has("--pular")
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
	gs.permanente = {"legacy_total": 12, "career_number": 14, "careers_finished": 1, "best_wins": 2, "belts_won": 3,
		"arts_unlocked": ["boxing", "bjj", "muay_thai"], "last_art": ARTE, "passives_unlocked": ["boxing", "bjj", "muay_thai"]}
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["temple_campaign"] = 3
	var sec := {"opp_sec_urso": {"won": 1, "lost": 0, "first_win_campaign": 13}, "opp_sec_ciborgue": {"won": 1, "lost": 0, "first_win_campaign": 14},
		"opp_sec_mestre": {"won": 1, "lost": 0, "first_win_campaign": 14}}
	if not PRIMEIRA:
		sec[DONO] = {"won": 0, "lost": 1, "first_win_campaign": 0}
	gs.permanente["secret"] = sec
	gs.local_id = "temple"
	gs.arte_id = ARTE
	gs.passiva_carreira = PAS
	gs._atualizar_passiva()
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	if OS.get_cmdline_user_args().has("--lencol"):
		var mundo := {}
		for k in ["night_w1", "night_w2", "night_w3"]:
			mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
		mundo["night_final"] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
		gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}, "world": mundo}
		gs.permanente["skill_nodes"] = ["lin_mentor"]
		gs.nos_ativos_ids = ["lin_mentor"]
		gs._arvore._recalcular_bonus()
		gs.segunda_arte = "gato_preto"
		gs._linhagem.refazer_motor_b()
	gs._escola._gravar_marco("temple_arrival", {}, false)
	gs._escola._gravar_marco("temple_notice_seen", {}, false)
	gs.escola["milestones"]["secret_bear_won"] = {"campaign": 13, "version": 1}
	var idx: int = gs.lutas.indice_adversario(DONO)
	ok(idx >= 0, "adversario %s existe (indice %d)" % [DONO, idx])
	gs.indice_escada = idx
	gs.cinturao = false
	var opp: Dictionary = gs.lutas.adversarios[idx]
	var adv: Array = gs._luta._array_adversario(opp)
	var fase2: Array = adv
	gs.atributos = {"strength": float(fase2[0]) * F, "agility": float(fase2[1]) * F, "endurance": float(fase2[2]) * F}
	gs.definir_tatica(TAT)
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	await _esperar(0.6)


var _vistos_som := {}
var sons_log: PackedStringArray = []


func _sons(n: Node, clock: float) -> void:
	if n is AudioStreamPlayer:
		var p := n as AudioStreamPlayer
		if p.playing and p.stream != null:
			var pos := p.get_playback_position()
			var k := p.get_instance_id()
			var ult: float = float(_vistos_som.get(k, 99.0))
			if pos < ult - 1.0e-6 or not _vistos_som.has(k):
				var cam := str(p.stream.resource_path).get_file()
				sons_log.append("%.3f %s" % [clock, cam])
			_vistos_som[k] = pos
		else:
			_vistos_som.erase(p.get_instance_id())
	for c in n.get_children():
		_sons(c, clock)


func _nome_spr(tl: Node) -> String:
	var spr = tl._l[1].spr
	return "%s#%d/%d" % [str(spr.nome_sprite).replace("opp_sec_demonio_", ""), int(spr.frame), int(spr.hframes)]


func _fio(tl: Node) -> float:
	var n := tl.find_child("FioAlma", true, false)
	if n == null or not (n is Control):
		return -1.0
	return (n as Control).size.x


func _lutar() -> void:
	var info: Dictionary = gs.lutar()
	ok(not info.is_empty(), "GameState.lutar() devolveu a luta")
	if info.is_empty():
		return
	var res: Dictionary = info.result
	var dn: Dictionary = info.get("dono", {})
	print("RESULTADO arte=%s pas=%d f=%.2f tat=%s sem=%d win=%s ko=%s t_end=%.2f phase_end=%s screen_seconds=%.2f first_time=%s" % [ARTE, PAS, F, TAT, SEM, str(res.win), str(res.ko),
		float(res.t_end), str(dn.get("phase_end", "?")), float(info.get("screen_seconds", -1)), str(info.get("first_time", ""))])
	for e in dn.get("events", []):
		print("  EV f%s t=%.3f %s %s %s" % [str(e.get("phase", "")), float(e.t), str(e.kind), str(e.get("state", "")), str(e.get("anim", ""))])
	var tr: Dictionary = dn.get("turn", {})
	if not tr.is_empty():
		print("  TROCA seconds=%s short=%s skippable=%s banner_at=%s suppress=%s times=%s" % [str(tr.get("seconds")), str(tr.get("short")), str(tr.get("skippable")), str(tr.get("banner_at_s")), str(tr.get("suppress_round_sign")), str(tr.get("times"))])
	for pi in range((info.get("phase_infos", []) as Array).size()):
		var shc: Array = (info.phase_infos[pi].get("sheet", {}) as Dictionary).get("covers", [])
		print("  PANOS fase %d = %d %s" % [pi + 1, shc.size(), str(shc.map(func(c): return [snappedf(float(c.cover_t), 0.01), snappedf(float(c.end_t), 0.01)]))])
	var tl = cena.get_node("Fluxo").tela
	ok(tl.ativa, "TelaLuta abriu")
	ok(tl._dn != null and str(tl._dn.get_script().resource_path).ends_with("luta_dono.gd"), "o controlador da tela e LutaDono")
	if not tl.ativa or tl._dn == null:
		return
	var dd = tl._dn
	var prox_foto := 0.0
	var teve_pre := false
	var cap := 0
	var capv := 0
	var ultima_pre := 0
	var t0 := Time.get_ticks_msec()
	var sobre_letreiro := 0
	var fio_max := 0.0
	var fio_frames := 0
	var turn_ini := -1.0
	var turn_fim := -1.0
	var fase_ant := 1
	var glow_frames := 0
	var ultima_troca_foto := -1.0
	var pulou := false
	while tl.ativa and not tl.finalizada and Time.get_ticks_msec() - t0 < 90000:
		if tl._pre != "":
			teve_pre = true
			if (Time.get_ticks_msec() - t0) > (9000 if PRIMEIRA else 1500):
				if tl._pre == "falas":
					tl._fim_falas()
				else:
					tl._clique_geral()
		await process_frame
		var clock: float = tl._clock
		var av: bool = is_instance_valid(dd._aviso) and dd._aviso.is_inside_tree() and dd._aviso.modulate.a > 0.05
		var avt: bool = is_instance_valid(dd._aviso_tr) and dd._aviso_tr.is_inside_tree() and dd._aviso_tr.modulate.a > 0.05
		var ban: bool = tl._banner.visible or tl._banner_sub.visible
		if ban and (av or avt):
			sobre_letreiro += 1
		var pano: bool = tl._pn != null and tl._pn.em_cena()
		var glow: bool = dd._sinal != null and dd._sinal.visivel()
		if glow:
			glow_frames += 1
		var nm := _nome_spr(tl)
		var fio := _fio(tl)
		if fio >= 0.0:
			fio_frames += 1
			fio_max = maxf(fio_max, fio)
		var troca: bool = dd.troca_ativa()
		if PULAR and troca and not pulou and clock - float(dd._ts) > 0.6:
			pulou = true
			print("PULANDO a troca em clock %.3f (inicio da troca %.3f)" % [clock, float(dd._ts)])
			dd.pular_troca()
			if FOTOS:
				await process_frame
				root.get_texture().get_image().save_png("%s/pulo_0.png" % OUT)
				await create_timer(0.3, true, false, true).timeout
				root.get_texture().get_image().save_png("%s/pulo_1.png" % OUT)
		if troca and turn_ini < 0.0:
			turn_ini = float(Time.get_ticks_msec() - t0) / 1000.0
		if turn_ini >= 0.0 and not troca and turn_fim < 0.0:
			turn_fim = float(Time.get_ticks_msec() - t0) / 1000.0
		linhas.append("%.3f | ms=%d | fase=%d | %s | aviso=%s janela=%s almas=%d | fio=%.1f | glow=%s | txt=%s txtTr=%s | banner=%s | pano=%s | pre=%s | troca=%s | estado=%s | vida=%.3f/%.3f" % [clock, Time.get_ticks_msec() - t0, dd.fase, nm,
			str(dd.estado_aviso), str(dd.janela), int(dd.almas), fio, str(glow), str(av), str(avt), str(ban), str(pano), str(tl._pre), str(troca), str(tl._l[1].estado),
			float(tl._barras[0].pct), float(tl._barras[1].pct)])
		if FOTOS and tl._pre != "" and Time.get_ticks_msec() - ultima_pre >= 250:
			ultima_pre = Time.get_ticks_msec()
			root.get_texture().get_image().save_png("%s/v%03d_ms%d.png" % [OUT, capv, Time.get_ticks_msec() - t0])
			capv += 1
		_sons(root, clock)
		if FOTOS and tl._pre == "":
			var perto := false
			for e in dn.get("events", []):
				if int(e.get("phase", 1)) == dd.fase and str(e.kind) in ["draw_warn", "draw_broken", "soul_warn", "soul_out", "swallow", "soul_back", "open"] and clock >= float(e.t) - 0.1 and clock <= float(e.t) + 0.3:
					perto = true
			var foto := false
			if fio >= 0.0 or troca or glow:
				foto = true
			elif perto and clock >= prox_foto:
				foto = true
				prox_foto = clock + 0.1
			elif clock >= prox_foto + 0.4:
				foto = true
				prox_foto = clock + 0.5
			if foto:
				root.get_texture().get_image().save_png("%s/c%03d_f%d_t%.2f.png" % [OUT, cap, dd.fase, clock])
				cap += 1
	await _esperar(0.4)
	if FOTOS:
		root.get_texture().get_image().save_png("%s/zz_fim.png" % OUT)
	print("QUADROS: %d ; vinheta vista=%s ; quadros com aviso sobre letreiro=%d ; fio: %d quadros, largura max %.1f px ; glow por cima do pano: %d quadros" % [linhas.size(), str(teve_pre), sobre_letreiro, fio_frames, fio_max, glow_frames])
	print("TROCA na tela: de %.2f s a %.2f s (duracao %.2f s)" % [turn_ini, turn_fim, turn_fim - turn_ini if turn_ini >= 0.0 and turn_fim >= 0.0 else -1.0])
	ok(sobre_letreiro == 0, "nenhum aviso de texto sobre o letreiro do round")
	var fs := FileAccess.open("%s/sons.txt" % OUT, FileAccess.WRITE)
	fs.store_string("\n".join(sons_log))
	fs.close()
	var f := FileAccess.open("%s/log.txt" % OUT, FileAccess.WRITE)
	f.store_string("\n".join(linhas))
	f.close()
	print("RESUMO falhas=%d" % falhas)
