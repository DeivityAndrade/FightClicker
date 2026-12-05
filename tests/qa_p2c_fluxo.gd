extends SceneTree
## QA P2c, item 7: joga a Demonstração PELO FLUXO REAL (balão -> IR -> partida -> prêmio -> VOLTAR) numa janela, com teclado
## sintético. Save de teste em user://test/qa_p2c_fluxo/ (nunca o real).
## Uso: godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --script res://tests/qa_p2c_fluxo.gd -- <cenario>
## Cenários: cheio (robô joga a partida inteira), sair (SAIR no meio), segurar (segura o espaço até o fim), martelo (clica muito rápido),
##           fim_na_quebra (o tempo acaba no meio de uma quebra), vulto (campanha 2: pista).
const OUT := "C:/Users/deivi/AppData/Local/Temp/claude/829f68833cb03d26/e876ea21-a4b9-4ff3-b949-c4ee97513abc/scratchpad/qa/"
var gs: Node
var cena: Node
var falhas := 0
var cenario := "cheio"


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		falhas += 1


func tecla(pressionada: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_SPACE
	ev.physical_keycode = KEY_SPACE
	ev.pressed = pressionada
	Input.parse_input_event(ev)


func esperar(s: float) -> void:
	await create_timer(s).timeout


func foto(nome: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(OUT + "fluxo_%s_%s.png" % [cenario, nome])


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		cenario = a
	await process_frame
	gs = root.get_node("GameState")
	var pasta := "user://test/qa_p2c_fluxo/"
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + f)
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj"]
	gs.permanente["last_art"] = "boxing"
	gs.arte_id = "boxing"
	gs.local_id = "garage"
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	if cenario == "vulto":
		gs.permanente["career_number"] = 2
		gs.escola["first_fighter_campaign"] = 1
	gs.dados.crit_chance = 0.0
	gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": "demo", "open_since": 395.0, "last": "demo", "warm": false, "streak": 1, "offered": 3}
	gs._convite_local = gs.local_id
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await esperar(1.0)
	var conv: Node = cena._convite
	ck(conv.ativo() and conv.kind == "demo", "balão da Demonstração na tela")
	var fama0: int = gs.fama
	conv._botao.pressed.emit()
	await esperar(0.3)
	var fluxo: Node = cena.get_node("Fluxo")
	var tela: Node = fluxo.treino
	ck(tela != null and gs.treino_fora == "demo", "IR abriu a tela e treino_fora = demo")
	if tela == null:
		quit(1)
		return
	var j = gs.treino_jogo()
	ck(j is DemoLogica, "jogo é DemoLogica")
	ck(bool(j.estado().primeira_vez), "1ª vez da vida (mais lenta)")
	if cenario == "vulto":
		ck(tela._vulto != null and tela._boato != null, "partida da pista: vulto e balão do Osmar")
		ck(gs.marco("black_cat_rumor_heard"), "marco gravado no IR")
	await _jogar(tela, j)
	# fim: prêmio
	await esperar(0.6)
	foto("premio")
	ck(j.fase == "fim", "partida terminou")
	var prem: Dictionary = gs._treino_premio
	ck(not prem.is_empty() or tela.janela != null, "prêmio gerado (janela %s)" % str(tela.janela != null))
	print("INFO  premio=", prem, " fama ", fama0, " -> ", gs.fama, " acertos ", j.acertos, " erros ", j.erros)
	ck(gs.fama >= fama0, "FAMA não caiu")
	if cenario in ["cheio", "fim_na_quebra", "sair"]:
		ck(gs.fama > fama0, "FAMA subiu com o que foi feito (SAIR leva também)")
	ck(gs.partidas_jogadas("demo") == 1, "partida contada uma vez")
	if tela.janela != null:
		tela.janela.voltar_pedido.emit()
	else:
		gs.treino_voltar()
	await esperar(0.5)
	ck(gs.treino_fora == "" and fluxo.treino == null, "VOLTAR: sala de volta, tela fechada")
	ck(gs.sala_ativa(), "sala ativa")
	foto("sala")
	var rs: float = gs.convite.room_s
	await esperar(1.0)
	ck(gs.convite.room_s > rs, "relógio da sala voltou a andar")
	print("RESULTADO falhas=%d" % falhas)
	cena.queue_free()
	await process_frame
	quit(1 if falhas > 0 else 0)


func _jogar(tela: Node, j: DemoLogica) -> void:
	var t0 := Time.get_ticks_msec()
	var banners := {}
	var fotografou := 0
	var vistos_hit := 0
	match cenario:
		"sair":
			await esperar(2.0)
			# faz 2 tentativas rápidas com o robô e sai no meio da 3ª
			while j.acertos < 2 and (Time.get_ticks_msec() - t0) < 20000:
				await _robo_um(j)
			tecla(true)
			await esperar(0.3)
			tela._botao_sair.pressed.emit()
			tecla(false)
			await esperar(0.3)
			ck(j.saiu and j.fase == "fim", "SAIR encerra com saiu=true (acertos %d)" % j.acertos)
			return
		"segurar":
			await esperar(1.0)
			tecla(true)
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 45000:
				await esperar(0.5)
			tecla(false)
			ck(j.acertos == 0 and j.tarde >= 5, "segurar até o fim: só TARDE automático (acertos %d tarde %d)" % [j.acertos, j.tarde])
			return
		"martelo":
			await esperar(1.0)
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 45000:
				tecla(true)
				await process_frame
				tecla(false)
				await process_frame
			ck(true, "martelo: clicou ~%d vezes sem quebrar" % (j.cedo + j.acertos + j.tarde))
			return
		"fim_na_quebra":
			# robô joga até faltar ~1 s e então força um acerto exatamente quando o tempo acaba
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 45000:
				var e: Dictionary = j.estado()
				if e.fase == "jogando" and e.restante < 3.0 and e.estado == "pronto":
					break
				await _robo_um(j)
			# carrega até a faixa e solta quando restante < 0.15 (o fim cai durante a quebra)
			j.apertar()
			while j.fase != "fim":
				var e2: Dictionary = j.estado()
				if e2.restante <= 0.25 or e2.p >= e2.z0 + (e2.z1 - e2.z0) * 0.5:
					j.soltar()
					break
				await process_frame
			var guard := 0
			while j.fase != "fim" and guard < 400:
				await process_frame
				guard += 1
			ck(j.fase == "fim", "fim chegou durante/depois da quebra")
			return
		_:
			pass
	while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 60000:
		await _robo_um(j)
		var e: Dictionary = j.estado()
		var b := str(tela._centro.text) if tela._centro.visible else ""
		if j.acertos >= 3 and fotografou == 0:
			fotografou = 1
			foto("tabuas")
	ck(j.fase == "fim", "partida chegou ao fim sozinha em %.1f s reais" % ((Time.get_ticks_msec() - t0) / 1000.0))


# Um ciclo do robô "médio": espera pronto, aperta, solta no centro da faixa (com a latência de 0,25 s).
func _robo_um(j: DemoLogica) -> void:
	var e: Dictionary = j.estado()
	if e.fase != "jogando":
		await process_frame
		return
	if e.estado == "pronto":
		await esperar(0.35)
		if j.fase == "fim":
			return
		tecla(true)
		await process_frame
		await process_frame
		var alvo: float = (float(j.z0) + float(j.z1)) / 2.0 - 0.25 / float(j.fill)
		var guard := 0
		while j.fase != "fim" and j.estado()["estado"] == "carregando" and float(j.p) < alvo and guard < 600:
			await process_frame
			guard += 1
		tecla(false)
		await process_frame
	else:
		await process_frame
