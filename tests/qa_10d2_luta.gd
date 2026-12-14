extends SceneTree
## QA 10d2: luta REAL da PRENSA pela cena principal (GameState.lutar -> TelaLuta), EM MOVIMENTO.
## Registra por quadro (relogio, folha e quadro do sprite dele, fase do emperra, luz, aviso, estado, golpes) e captura a cada ~0,35 s
## (e a cada 0,1 s ao redor de cada emperra). Mede o atraso entre a hora do emperra (evento do motor) e o 1o quadro jam_*_start.
## Uso: Godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --script res://tests/qa_10d2_luta.gd -- --arte=boxing --f=1.0 --tat=aggressive --sem=1 --out=<pasta>
##      [--primeira] (1a luta: vinheta completa) [--curta] [--sem-fotos]
## Save so em user://test/ (e APPDATA apontado para uma pasta temporaria pelo chamador).

const PASTA := "user://test/qa10d2_luta/"
const CIB := "opp_sec_ciborgue"

var gs: Node
var cena: Node
var ARTE := "boxing"
var F := 1.0
var TAT := "aggressive"
var SEM := 1
var OUT := ""
var FOTOS := true
var PRIMEIRA := false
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
	var sec := {"opp_sec_urso": {"won": 1, "lost": 0, "first_win_campaign": 13}}
	if not PRIMEIRA:
		sec[CIB] = {"won": 0, "lost": 1, "first_win_campaign": 0}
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
	var idx: int = gs.lutas.indice_adversario(CIB)
	ok(idx >= 0, "adversario %s existe (indice %d)" % [CIB, idx])
	gs.indice_escada = idx
	gs.cinturao = false
	var opp: Dictionary = gs.lutas.adversarios[idx]
	var adv: Array = gs._luta._array_adversario(opp)
	gs.atributos = {"strength": adv[0] * F, "agility": adv[1] * F, "endurance": adv[2] * F}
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
	return "%s#%d/%d" % [str(spr.nome_sprite).replace("opp_sec_ciborgue_", ""), int(spr.frame), int(spr.hframes)]


func _lutar() -> void:
	var info: Dictionary = gs.lutar()
	ok(not info.is_empty(), "GameState.lutar() devolveu a luta")
	if info.is_empty():
		return
	var res: Dictionary = info.result
	var cy: Dictionary = info.get("cyborg", {})
	var evs: Array = cy.get("events", [])
	var jams: Array = []
	for e in evs:
		if str(e.kind) == "jam":
			jams.append({"t": float(e.t), "estado": str(e.get("state", "?"))})
	print("RESULTADO arte=%s f=%.2f tat=%s sem=%d win=%s ko=%s t_end=%.2f t_ko=%.2f finish=%s jams=%d" % [ARTE, F, TAT, SEM, str(res.win), str(res.ko),
		float(res.t_end), float(res.t_ko), str(res.get("finish", "")), jams.size()])
	for j in jams:
		print("  EMPERRA t=%.3f estado=%s" % [j.t, j.estado])
	var shc: Array = info.get("sheet", {}).get("covers", [])
	print("  PANOS=%d plan_b=%s %s" % [shc.size(), str(gs.luta.get("plan_b", false)), str(shc.map(func(c): return [snappedf(float(c.cover_t), 0.01), snappedf(float(c.end_t), 0.01)]))])
	print("  eventos cyborg: ", str(evs.size()), " ; tipos: ", str(evs.slice(0, 12)))
	var tl = cena.get_node("Fluxo").tela
	ok(tl.ativa, "TelaLuta abriu")
	ok(tl._ur != null and str(tl._ur.get_script().resource_path).ends_with("luta_ciborgue.gd"), "o controlador da tela e LutaCiborgue")
	if not tl.ativa or tl._ur == null:
		return
	var ur = tl._ur
	var q := 0
	var prox_foto := 0.0
	var vistos: Dictionary = {}  # hora do emperra -> {primeiro quadro jam_*_start, aviso, halo}
	var aviso_anterior := false
	var teve_pre := false
	var cap := 0
	var capv := 0
	var ultima_pre := 0
	var t0 := Time.get_ticks_msec()
	while tl.ativa and not tl.finalizada and Time.get_ticks_msec() - t0 < 60000:
		if tl._pre != "":
			teve_pre = true
			# vinheta: pular so depois de ver um pouco (em --primeira deixa rodar; simples: clique geral apos 6 s)
			if (Time.get_ticks_msec() - t0) > (6500 if PRIMEIRA else 1500):
				if tl._pre == "falas":
					tl._fim_falas()
				else:
					tl._clique_geral()
		await process_frame
		var clock: float = tl._clock
		var folha := _nome_spr(tl)
		var halo: bool = is_instance_valid(ur._halo)
		var av: bool = is_instance_valid(ur._aviso) and ur._aviso.is_inside_tree() and ur._aviso.visible
		linhas.append("%.3f | %s | fase=%s | halo=%s | aviso=%s | estado=%s | pre=%s | avt=%.2f | banner=%s" % [clock, folha, ur.fase, str(halo), str(av), str(tl._l[1].estado), str(tl._pre), float(tl._aviso_t), str(tl._banner.visible or tl._banner_sub.visible)])
		# o 1o quadro de cada emperra
		for j in jams:
			var k := "%.3f" % j.t
			if not vistos.has(k) and clock >= j.t - 1.0e-6 and folha.contains("jam") and folha.contains("start"):
				vistos[k] = {"clock": clock, "atraso": clock - j.t, "folha": folha, "halo": halo, "aviso": av}
			elif vistos.has(k) and not vistos[k].aviso and av:
				vistos[k].aviso = true
				vistos[k]["aviso_clock"] = clock
		# capturas
		if FOTOS and tl._pre != "" and Time.get_ticks_msec() - ultima_pre >= 250:
			ultima_pre = Time.get_ticks_msec()
			root.get_texture().get_image().save_png("%s/v%03d_ms%d.png" % [OUT, capv, Time.get_ticks_msec() - t0])
			capv += 1
		_sons(root, clock)
		var perto := false
		for j in jams:
			if clock >= j.t - 0.25 and clock <= j.t + 1.5:
				perto = true
		var passo := 0.1 if perto else 0.35
		if FOTOS and tl._pre == "" and clock >= prox_foto:
			prox_foto = clock + passo
			var img := root.get_texture().get_image()
			img.save_png("%s/c%03d_t%.2f.png" % [OUT, cap, clock])
			cap += 1
		q += 1
	await _esperar(0.4)
	if FOTOS:
		root.get_texture().get_image().save_png("%s/zz_fim.png" % OUT)
	var avs: Array = []
	for l in linhas:
		var v := float(l.get_slice("avt=", 1).get_slice(" ", 0))
		if v > 0.0 and not avs.has(v):
			avs.append(v)
	print("AVISOS_T (aviso de texto, relogio): ", str(avs))
	print("QUADROS: %d ; vinheta vista=%s" % [q, str(teve_pre)])
	var com_sinal := 0
	for j in jams:
		var k := "%.3f" % j.t
		if vistos.has(k):
			com_sinal += 1
			var v: Dictionary = vistos[k]
			print("  EMPERRA %s: 1o quadro jam_start em clock=%.3f (atraso %.3f s) folha=%s halo=%s aviso=%s" % [k, v.clock, v.atraso, v.folha, str(v.halo), str(v.aviso)])
			ok(v.atraso <= 0.07, "emperra %s: o gesto comecou no mesmo quadro (atraso %.3f <= 0,07)" % [k, v.atraso])
		else:
			ok(false, "emperra %s NAO apareceu como jam_*_start" % k)
	ok(jams.size() >= 1, "a luta tem >= 1 emperra (tem %d)" % jams.size())
	var fs := FileAccess.open("%s/sons.txt" % OUT, FileAccess.WRITE)
	fs.store_string("\n".join(sons_log))
	fs.close()
	var f := FileAccess.open("%s/log.txt" % OUT, FileAccess.WRITE)
	f.store_string("\n".join(linhas))
	f.close()
	print("RESUMO falhas=%d" % falhas)
