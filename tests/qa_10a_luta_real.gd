extends SceneTree
## QA 10a: lutas REAIS e longas da chave mundial pela cena principal (sem forcar evento): Magno Sumico (aviso 1 s antes do SUMIU!, lenco,
## troca de arena, coelho na cadeira) e Seu Nonato (brilho nos 2 primeiros rounds, glow_off, O BRILHO APAGOU, fim do ginasio).
## Uso: Godot --path . [--headless | --position 1950,40 --max-fps 30] --script res://tests/qa_10a_luta_real.gd [-- --escala=2.0]
## Save so em user://test/ (nunca o real). Imprime "OK"/"FALHOU" por item e um resumo.

const GS := preload("res://scripts/game_state.gd")
const W1 := "night_w1"
const W2 := "night_w2"
const VAMPIRO := "opp_ringue_vampiro"
const PASTA := "user://test/qa10a_real/"
var ARTE := "boxing"
var PASSIVA := 1
var LENDA := 150
var SEM_GARAGEM := false
const PASTA_BUSCA := "user://test/qa10a_busca/"

var gs: Node
var cena: Node
var falhas := 0
var total := 0
var escala := 2.0


func ok(c: bool, msg: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("OK     " if c else "FALHOU ") + msg)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--arte="):
			ARTE = a.substr(7).split(":")[0]
			PASSIVA = int(a.substr(7).split(":")[1])
		if a.begins_with("--escala="):
			escala = float(a.substr(9))
	await process_frame
	gs = root.get_node("GameState")
	for a in OS.get_cmdline_user_args():
		if a == "--capuz":
			await _capuz_x_painel()
			quit(0)
			return
		if a == "--osmar":
			await _osmar()
			quit(0)
			return
		if a == "--blocos":
			_estatistica_blocos()
			quit(0)
			return
	for combo in [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]:
		ARTE = combo[0]
		PASSIVA = combo[1]
		await _magno_b3("%s/%d" % [combo[0], combo[1]], 1.0, 3)
	ARTE = "bjj"
	PASSIVA = 2
	await _nonato()
	await _derrota_com_pista()
	Engine.time_scale = 1.0
	print("RESUMO %d itens, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


# ------------------------------------------------------------------ montagem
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


# ------------------------------------------------------------------ busca de uma luta com as propriedades certas (instancias novas)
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


func _luta_de_busca(local: String, mundo: Dictionary, lutador: String, atr: Dictionary, semente: int) -> Dictionary:
	var g := _instancia(local, mundo)
	var info := {}
	for _i in 420:
		if g.capuz_info().get("clickable", false):
			break
		g.tick(1.0)
	if not g.ronda_ir("world", lutador).is_empty():
		var jg: RondaLogica = g.ronda_jogo()
		jg.sustos = 1
		jg.vistos = 0
		jg.fase = "fim"
		g.tick(0.01)
		g._rng_ronda.seed = semente
		g.atributos = atr.duplicate()
		info = g.briga_lutar(str(g.lutas.taticas[0].id))
	g.aguardar_motivo()
	g.free()
	return info


func _fim_real(info: Dictionary) -> float:
	var r: Dictionary = info.result
	return float(r.t_ko) if bool(r.ko) else float(r.t_end)


func _blocos(info: Dictionary) -> Array:
	var r: Array = []
	for e in info.events:
		if int(e.get("target", 0)) == 1 and bool(e.get("opp_block", false)):
			r.append(float(e.t))
	return r


## Procura (escala, semente) cuja luta atenda `criterio`. Devolve {atr, semente, info} ou {}.
func _buscar(local: String, mundo: Dictionary, lutador: String, base: Array, escalas: Array, criterio: Callable) -> Dictionary:
	for f in escalas:
		for s in range(1, 25):
			var atr := {"strength": base[0] * f, "agility": base[1] * f, "endurance": base[2] * f}
			var info := _luta_de_busca(local, mundo, lutador, atr, s)
			if not info.is_empty() and OS.get_environment("QA10A_DEBUG") != "":
				print("  busca f=%s s=%d blocos=%s fim=%.2f win=%s opp_blocks=%s passiva=%s art=%s" % [str(f), s, str(_blocos(info)), _fim_real(info), str(info.result.win), str(info.get("opp_blocks")), str(info.get("passive", info.get("player_passive", "?"))), str(info.get("art", {}).get("player", "?"))])
			if not info.is_empty() and criterio.call(info):
				return {"atr": atr, "semente": s, "info": info, "f": f}
	return {}


# ------------------------------------------------------------------ rodar a luta real e gravar a linha do tempo
func _rodar_luta(lutador: String, atr: Dictionary, semente: int, pular_entrada: bool, amostra: Callable) -> Dictionary:
	var prev := await _ate_a_previa(lutador)
	ok(not prev.is_empty() and str(prev.get("night", "")) == "world", "previa da chave mundial abre (pistas %s)" % str(prev.get("clues")))
	gs._rng_ronda.seed = semente
	gs.atributos = atr.duplicate()
	var tela = _fluxo().tela
	tela.visible = false
	_fluxo()._lutar_briga(str(gs.lutas.taticas[0].id))
	await process_frame
	tela = _fluxo().tela
	var info: Dictionary = tela.luta
	var tl := {"info": info, "tela": tela, "log": [], "amostras": []}
	var ultimo_spr := ""
	var ultimo_pre := ""
	var ultima_cam := "<ini>"
	var ultimo_guarda := true
	var terminou := false
	Engine.time_scale = escala
	var t_max := 40.0
	var t0 := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - t0) / 1000.0 * escala < t_max:
		await process_frame
		if pular_entrada and tela._pre == "mundo" and tela._pre_t > 0.3:
			tela._clique_geral()
		var spr: String = str(tela._l[1].spr.nome_sprite)
		var pre: String = str(tela._pre)
		var cam: String = str(tela._mn._camadas) if tela._mn != null else "?"
		var g: bool = bool(tela._guarda_fechada)
		var t: float = float(tela._clock)
		if spr != ultimo_spr:
			tl.log.append({"t": t, "k": "spr", "v": spr, "real": (Time.get_ticks_msec() - t0) / 1000.0})
			ultimo_spr = spr
		if pre != ultimo_pre:
			tl.log.append({"t": t, "k": "pre", "v": pre})
			ultimo_pre = pre
		if cam != ultima_cam:
			tl.log.append({"t": t, "k": "camadas", "v": cam})
			ultima_cam = cam
		if g != ultimo_guarda:
			tl.log.append({"t": t, "k": "guarda", "v": str(g)})
			ultimo_guarda = g
		if amostra.is_valid():
			amostra.call(tela, tl)
		var jn = _fluxo().janela
		if jn != null and str(jn.get_script().resource_path).ends_with("janela_premio_briga.gd"):
			terminou = true
			tl["premio_t"] = t
			break
	Engine.time_scale = 1.0
	ok(terminou, "a luta termina sozinha e abre a janela do premio")
	tl["terminou"] = terminou
	return tl


func _log_str(tl: Dictionary, filtro: String = "") -> String:
	var s := ""
	for e in tl.log:
		if filtro == "" or e.k == filtro:
			s += "  t=%.2f %s=%s\n" % [e.t, e.k, e.v]
	return s


# ------------------------------------------------------------------ Magno
## Reteste B3: luta real do Magno (122B) na cena; o lencol tem de cobrir na ENTRADA e os sumicos (1o ataque, a cada 3, esquivas, trava) ter o aviso.
func _magno_b3(rotulo: String, f: float, semente: int) -> void:
	print("=== MAGNO (B3) %s f=%s ===" % [rotulo, str(f)])
	var base := [3.66e10, 6.1e10, 2.44e10]
	var atr := {"strength": base[0] * f, "agility": base[1] * f, "endurance": base[2] * f}
	await _montar("elite", {})
	var seen := {"coelho": false, "arena": "", "lencol_na_entrada": false}
	var amostra := func(tela, tl: Dictionary) -> void:
		var mn = tela._mn
		if mn == null:
			return
		if mn._coelho != null and mn._coelho.visible:
			seen["coelho"] = true
		if tela._pre == "mundo" and str(mn._camadas) == "arena_ringue":
			seen["lencol_na_entrada"] = true
		seen["arena"] = str(tela._arena_pre)
		var sx: float = tela._l[1].spr.scale.x
		if not seen.has("sx0"):
			seen["sx0"] = sx
		elif signf(sx) != signf(float(seen.sx0)) and tela._pre == "":
			seen["flips"] = int(seen.get("flips", 0)) + 1
	var tl := await _rodar_luta(W1, atr, semente, false, amostra)
	var info: Dictionary = tl.info
	ok(str(info.get("fighter", "")) == W1 and tl.tela._mundo_noite, "%s: luta mundial do Magno" % rotulo)
	ok(seen.lencol_na_entrada, "%s: o LENCOL cobre o ringue na ENTRADA (arena troca durante o letreiro)" % rotulo)
	var troca_no_meio := false
	for e in tl.log:
		if e.k == "camadas" and str(e.v) == "arena_ringue" and float(e.t) > -1.4:
			troca_no_meio = true
	ok(not troca_no_meio, "%s: nenhum lencol no meio da luta" % rotulo)
	# sumicos esperados (a mesma regra do design 13.2, lida dos eventos)
	var esperados: Array = []
	var n := 0
	for e in info.events:
		var esq: bool = str(e.get("type", "")) == "dodge" or str(e.get("kind", "")) == "dodge"
		if esq:
			if int(e.target) == 1:
				esperados.append(float(e.t))
		elif int(e.who) == 1 and not bool(e.get("blocked", false)):
			if n == 0 or n % 3 == 0:
				esperados.append(float(e.t))
			n += 1
		elif int(e.target) == 1 and bool(e.get("opp_block", false)):
			esperados.append(float(e.t))
	esperados.sort()
	var inicios: Array = []
	for e in tl.log:
		if e.k == "spr" and str(e.v) == "night_w1_warn":
			inicios.append(float(e.t))
	var casados := 0
	for ts in esperados:
		var alvo := maxf(float(ts) - 1.0, 0.0)
		for w in inicios:
			if absf(float(w) - alvo) <= 0.45 or (alvo <= 0.0 and float(w) <= 0.45):
				casados += 1
				break
	print("  fim %.2f s, win=%s; sumicos esperados %s; avisos (cartola treme) em %s; casados %d/%d" % [_fim_real(info), str(info.result.win), str(esperados), str(inicios), casados, esperados.size()])
	ok(not esperados.is_empty() and not inicios.is_empty(), "%s: o SUMIU! e a cartola tremendo aparecem nesta luta (%d sumicos, %d avisos)" % [rotulo, esperados.size(), inicios.size()])
	ok(esperados.is_empty() or casados * 10 >= esperados.size() * 6, "%s: o aviso cai ~1 s antes dos sumicos (%d/%d)" % [rotulo, casados, esperados.size()])
	# truque do outro lado: o sprite do Magno espelha por 0,25 s (ver log de posicao)
	ok(int(seen.get("flips", 0)) > 0, "%s: o truque do outro lado aparece (Magno espelhado em %d quadros)" % [rotulo, int(seen.get("flips", 0))])
	ok(seen.coelho, "%s: o coelho esta na cadeira" % rotulo)
	ok(str(seen.arena) == "arena_noite_mundial", "%s: arena do circo (%s)" % [rotulo, str(seen.arena)])
	ok(_fluxo().janela != null, "%s: premio abre" % rotulo)


func _magno(rotulo: String, crit: Callable) -> void:
	print("=== MAGNO SUMICO (luta real) %s ===" % rotulo)
	var base := [3.4e10, 5.7e10, 2.3e10]
	var achou := _buscar("elite", {}, W1, base, [0.9, 1.0, 1.15, 1.3, 1.6], crit)
	ok(not achou.is_empty(), "%s: achei uma luta natural do Magno (f=%s semente=%s)" % [rotulo, str(achou.get("f")), str(achou.get("semente"))])
	if achou.is_empty():
		return
	var info0: Dictionary = achou.info
	print("busca: blocos nos tempos %s; fim %.2f; win=%s ko=%s" % [str(_blocos(info0)), _fim_real(info0), str(info0.result.win), str(info0.result.ko)])
	await _montar("elite", {})
	var seen := {"coelho": false, "coelho_pos": Vector2.ZERO, "coelho_vis_pre": false, "arena_pre": "", "camadas_lencol": false, "lencol_vis_t": []}
	var amostra := func(tela, tl: Dictionary) -> void:
		var mn = tela._mn
		if mn == null:
			return
		if mn._coelho != null and mn._coelho.visible:
			seen["coelho"] = true
			seen["coelho_pos"] = mn._coelho.position
			if tela._pre == "mundo":
				seen["coelho_vis_pre"] = true
		if mn._lencol != null and mn._lencol.visible:
			if tl.amostras.is_empty() or tl.amostras[-1] != "lencol":
				tl.amostras.append("lencol")
				tl["lencol_ini"] = float(tela._clock)
		seen["arena_pre"] = str(tela._arena_pre)
	var tl := await _rodar_luta(W1, achou.atr, int(achou.semente), false, amostra)
	var tela = tl.tela
	print(_log_str(tl, "spr"))
	print(_log_str(tl, "camadas"))
	print(_log_str(tl, "pre"))
	ok(tela._mundo_noite and tela._mn != null, "a tela trata como luta mundial")
	ok(str(seen.arena_pre) == "arena_noite_mundial", "arena do circo (%s)" % str(seen.arena_pre))
	ok(seen.coelho, "o coelho aparece na cadeira durante a luta real")
	ok(seen.coelho_vis_pre, "o coelho ja esta na cadeira durante o letreiro de entrada")
	print("coelho em %s" % str(seen.coelho_pos))
	# aviso: night_w1_warn comeca ~1,0 s antes de cada bloco
	var blocos := _blocos(tl.info)
	var inicios_warn: Array = []
	for e in tl.log:
		if e.k == "spr" and str(e.v) == "night_w1_warn":
			inicios_warn.append(float(e.t))
	if blocos.is_empty():
		print("INFO sem SUMIU! nesta luta: aviso nao testado aqui")
	else:
		ok(inicios_warn.size() >= 1, "night_w1_warn toca na luta real (%d vezes; %d blocos %s)" % [inicios_warn.size(), blocos.size(), str(blocos)])
	var pares_ok := blocos.size() if blocos.is_empty() else 0
	for b in blocos:
		var achou_par := false
		for w in inicios_warn:
			# o aviso nasce em b - tell_s (1,0); a tela pode seguir o golpe com ate ~0,35 s de folga (a queda empurra)
			if absf((float(b) - 1.0) - float(w)) <= 0.35:
				achou_par = true
		if achou_par:
			pares_ok += 1
		print("  bloco em %.2f -> aviso esperado em %.2f; achado=%s" % [float(b), float(b) - 1.0, str(achou_par)])
	ok(pares_ok == blocos.size(), "todo SUMIU! tem o aviso 1 s antes (%d/%d)" % [pares_ok, blocos.size()])
	# lencol: na virada do 1o round (5,33 s), arena troca para arena_ringue e volta
	var viu_troca := false
	var voltou := false
	var t_troca := -1.0
	for e in tl.log:
		if e.k == "camadas" and str(e.v) == "arena_ringue":
			viu_troca = true
			t_troca = float(e.t)
		if e.k == "camadas" and viu_troca and str(e.v) == "":
			voltou = true
	if _fim_real(tl.info) < 6.9:
		print("INFO luta de %.2f s: o lencol (5,33 s) nao entra; nao testado aqui" % _fim_real(tl.info))
		print("final: win=%s ko=%s fim=%.2f" % [str(tl.info.result.win), str(tl.info.result.ko), _fim_real(tl.info)])
		return
	ok(viu_troca, "o lenço cobre o ringue e a arena troca para a do Ringue da Lua (t=%.2f; esperado ~5,5)" % t_troca)
	ok(viu_troca and absf(t_troca - 5.33) < 1.0, "o lençol cai na virada do 1o round (t=%.2f)" % t_troca)
	ok(voltou or _fim_real(tl.info) < t_troca + 1.5, "a arena volta ao circo depois do lencol")
	var premio = _fluxo().janela
	ok(premio != null, "janela do premio aberta depois da luta real")
	print("final: win=%s ko=%s fim=%.2f" % [str(tl.info.result.win), str(tl.info.result.ko), _fim_real(tl.info)])


# ------------------------------------------------------------------ Nonato
func _nonato() -> void:
	print("=== SEU NONATO (luta real) ===")
	var base := [4.75e12, 3.8e12, 7.13e12]
	var mundo := {W1: {"won": 1, "lost": 0, "first_win_campaign": 14, "challenge": true, "clues": 0}}
	var crit := func(info: Dictionary) -> bool:
		return _fim_real(info) >= 12.5
	var achou := _buscar("temple", mundo, W2, base, [0.6, 0.8, 1.0, 1.3, 1.7, 2.2], crit)
	ok(not achou.is_empty(), "achei uma luta natural do Nonato com >= 12,5 s (f=%s semente=%s)" % [str(achou.get("f")), str(achou.get("semente"))])
	if achou.is_empty():
		return
	var info0: Dictionary = achou.info
	print("busca: fim %.2f; win=%s ko=%s guard_until=%s" % [_fim_real(info0), str(info0.result.win), str(info0.result.ko), str(info0.get("opp_passive", {}).get("guard_until"))])
	await _montar("temple", mundo.duplicate(true))
	var amostra := func(tela, tl: Dictionary) -> void:
		var mn = tela._mn
		if mn == null:
			return
		if tela._pre == "mundo" and mn._ginasio and not tl.has("ginasio_t"):
			tl["ginasio_t"] = float(tela._clock)
			tl["ginasio_dur"] = mn._dur
		if mn._aplauso and not tl.has("aplauso"):
			tl["aplauso"] = true
		var pn := str(tela._l[1].spr.nome_sprite)
		if pn == "night_w2_glow" and not tl.has("glow_t"):
			tl["glow_t"] = float(tela._clock)
		if tl.has("glow_t") and not tl.has("glow_sum") and tela._guarda_fechada:
			tl["glow_sum"] = tl.get("glow_sum", 0)
	var tl := await _rodar_luta(W2, achou.atr, int(achou.semente), false, amostra)
	print(_log_str(tl))
	var tela = tl.tela
	var ga := float(tl.info.get("opp_passive", {}).get("guard_until", 0.0))
	ok(ga > 10.0 and ga < 11.2, "guard_until do Nonato = 2 rounds (%.2f s)" % ga)
	ok(tl.has("ginasio_t"), "entrada do ginasio da rua 9 rodou (momento lights_1961)")
	ok(tl.get("aplauso", false), "as cadeiras vazias aplaudem (5 luzes acesas)")
	# fim da entrada
	var fim_ent := -1.0
	for e in tl.log:
		if e.k == "pre" and str(e.v) == "" and fim_ent < 0.0:
			fim_ent = float(e.t)
	# glow
	var t_glow := -1.0
	var t_off := -1.0
	var t_apos_off_idle := -1.0
	for e in tl.log:
		if e.k == "spr":
			if str(e.v) == "night_w2_glow" and t_glow < 0.0:
				t_glow = float(e.t)
			if str(e.v) == "night_w2_glow_off" and t_off < 0.0:
				t_off = float(e.t)
	ok(t_glow >= 0.0, "o Nonato brilha (night_w2_glow) na luta real (t=%.2f)" % t_glow)
	ok(t_off >= 0.0, "glow_off toca na luta real (t=%.2f)" % t_off)
	ok(t_off >= 0.0 and absf(t_off - ga) < 0.6, "glow_off cai quando a guarda abre (%.2f vs %.2f)" % [t_off, ga])
	# o brilho nao volta depois de apagar
	var glow_depois := false
	for e in tl.log:
		if e.k == "spr" and str(e.v) == "night_w2_glow" and t_off >= 0.0 and float(e.t) > t_off:
			glow_depois = true
	ok(not glow_depois, "depois do glow_off o brilho nao volta")
	# guarda fechada marcada de t_glow ate ga
	var t_g_aberta := -1.0
	for e in tl.log:
		if e.k == "guarda" and str(e.v) == "false" and t_g_aberta < 0.0:
			t_g_aberta = float(e.t)
	ok(t_g_aberta >= 0.0 and absf(t_g_aberta - ga) < 0.6, "a guarda abre aos %.2f s (%.2f)" % [ga, t_g_aberta])
	var premio = _fluxo().janela
	ok(premio != null, "janela do premio aberta")
	print("final: win=%s ko=%s fim=%.2f" % [str(tl.info.result.win), str(tl.info.result.ko), _fim_real(tl.info)])


# ------------------------------------------------------------------ derrota -> pista -> prêmio mostra
func _derrota_com_pista() -> void:
	print("=== DERROTA -> PISTA (luta real) ===")
	await _montar("elite", {})
	var tl := await _rodar_luta(W1, {"strength": 1.0e9, "agility": 1.0e9, "endurance": 1.0e9}, 3, true, Callable())
	var info: Dictionary = tl.info
	ok(not bool(info.result.win), "o jogador fraco perde")
	var np: Dictionary = info.get("night_prize", {})
	ok(int(np.get("clue_new", 0)) == 1 and int(np.get("clues", 0)) == 1, "derrota: 1 pista (%s)" % str(np.get("clues")))
	ok(str(np.get("ally_id", "")) == "loss", "fala do Capivarao na derrota: loss (%s)" % str(np.get("ally_line", "")))
	var j = _fluxo().janela
	ok(j != null and str(j.get_script().resource_path).ends_with("janela_premio_briga.gd"), "janela do premio abre depois da derrota")
	await _esperar(1.0)
	print("premio: titulo=%s sub=%s clue_line=%s" % [str(np.get("title", "")), str(np.get("sub", "")), str(np.get("clue_line", ""))])


## Quantos SUMIU! (acertos que a trava segurou) uma luta REAL do Magno tem, por tamanho do jogador e por arte/passiva.
func _estatistica_blocos() -> void:
	## Reteste B3: em quantas lutas reais (so a simulacao, sem tela) o Magno tem >=1 SUMIU! pela regra do design 13.2.
	var base := [3.66e10, 6.1e10, 2.44e10]
	for arte in [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]:
		for f in [0.9, 1.0, 1.3, 2.0, 4.0]:
			var n := 0
			var com1 := 0
			var com2 := 0
			var vit := 0
			var soma := 0.0
			for sem in range(1, 41):
				var g := _instancia("elite", {})
				g.arte_id = arte[0]
				g.passiva_carreira = arte[1]
				g._atualizar_passiva()
				for _i in 420:
					if g.capuz_info().get("clickable", false):
						break
					g.tick(1.0)
				g.ronda_ir("world", W1)
				var jg: RondaLogica = g.ronda_jogo()
				jg.sustos = 1
				jg.vistos = 0
				jg.fase = "fim"
				g.tick(0.01)
				g._rng_ronda.seed = sem
				g.atributos = {"strength": base[0] * f, "agility": base[1] * f, "endurance": base[2] * f}
				var info: Dictionary = g.briga_lutar(str(g.lutas.taticas[0].id))
				if info.is_empty():
					continue
				n += 1
				if bool(info.result.win):
					vit += 1
				soma += _fim_real(info)
				var k := 0
				var m := 0
				for e in info.events:
					var esq: bool = str(e.get("type", "")) == "dodge" or str(e.get("kind", "")) == "dodge"
					if esq:
						if int(e.target) == 1:
							k += 1
					elif int(e.who) == 1 and not bool(e.get("blocked", false)):
						if m == 0 or m % 3 == 0:
							k += 1
						m += 1
					elif int(e.target) == 1 and bool(e.get("opp_block", false)):
						k += 1
				if k >= 1:
					com1 += 1
				if k >= 2:
					com2 += 1
				g.free()
			print("SUMICOS %s/%d f=%s: lutas=%d vitoria=%d%% fim_medio=%.1fs com>=1 SUMIU=%d%% com>=2=%d%%" % [arte[0], arte[1], str(f), n, vit * 100 / maxi(n, 1), soma / maxf(n, 1), com1 * 100 / maxi(n, 1), com2 * 100 / maxi(n, 1)])


func _osmar() -> void:
	LENDA = 149
	SEM_GARAGEM = OS.get_environment("QA10A_SEMGAR") != ""
	await _montar("garage", {})
	gs.baloes_escondidos = false
	gs.set_process(true)
	Engine.time_scale = 4.0
	for _i in 30:
		await process_frame
	ok(not gs.marco("world_key_opened"), "lenda 149: sem marco")
	gs.permanente["black_cat"]["legend"] = 150
	var visto := false
	var quando := -1.0
	var t0 := Time.get_ticks_msec()
	var falante := ""
	var ultimo_b := "<ini>"
	while (Time.get_ticks_msec() - t0) / 1000.0 * 4.0 < 90.0:
		await process_frame
		var b: Dictionary = gs._balao
		if str(b.get("id", "")) != ultimo_b:
			ultimo_b = str(b.get("id", ""))
			print("  balao mudou: '%s' (visto cl_ginasio_rua9: %s; gatilhos: %s)" % [ultimo_b, str(gs.escola.get("lines_seen", {}).has("cl_ginasio_rua9")), str(gs._gatilhos_quadro.size())])
		if str(b.get("id", "")) == "cl_ginasio_rua9":
			visto = true
			quando = (Time.get_ticks_msec() - t0) / 1000.0 * 4.0
			falante = str(b.get("speaker", b.get("falante", "?")))
			print("balao: %s" % str(b))
			break
	Engine.time_scale = 1.0
	print("INFO balao final='%s' lines_seen_tem=%s milestones=%s" % [str(gs._balao.get("id", "")), str(gs.escola.get("lines_seen", {}).has("cl_ginasio_rua9")), str(gs.escola.get("milestones", {}).has("world_key_opened"))])
	ok(gs.marco("world_key_opened"), "lenda 150: marco gravado na cena real")
	ok(visto, "o balao do Osmar (cl_ginasio_rua9) aparece (%.1f s de jogo depois)" % quando)
	var nos: Array = cena.find_children("*", "Control", true, false).filter(func(n: Node) -> bool: return n is Control and n.visible and str(n.get_script().resource_path if n.get_script() != null else "").ends_with("balao.gd"))
	print("INFO nos de balao visiveis: %d" % nos.size())
	print("RESUMO %d itens, %d falhas" % [total, falhas])


## O capuz do complexo/templo fica escondido atras do painel da loja (aberto por padrao)?
func _capuz_x_painel() -> void:
	for local in ["garage", "elite", "temple"]:
		LENDA = 150
		await _montar(local, {})
		var sala = cena.get_node("Sala")
		_capuz()
		await _esperar(0.5)
		var cap = sala._capuz
		var painel: Control = cena.get_node("PainelLoja")
		var info: Dictionary = gs.capuz_info()
		var r: Rect2 = sala._capuz_rect
		print("INFO %s: capuz_info.spot=%s visivel=%s rect_sala=%s painel_rect=%s painel_visivel=%s" % [local, str(info.get("spot")), str(cap.visible if cap != null else null), str(r), str(painel.get_global_rect()), str(painel.visible)])
		var coberto := painel.visible and painel.get_global_rect().intersects(r)
		ok(not coberto or local == "garage" and false, "%s: o capuz NAO fica atras do painel da loja (cobertura=%s)" % [local, str(coberto)])
		# painel fechado
		painel.definir_estado(false, false)
		await _esperar(0.6)
		print("INFO %s com painel fechado: painel_rect=%s" % [local, str(painel.get_global_rect())])
	print("RESUMO %d itens, %d falhas" % [total, falhas])
