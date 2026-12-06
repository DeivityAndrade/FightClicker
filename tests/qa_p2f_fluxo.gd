extends SceneTree
## QA P2f: Pegada PELO FLUXO REAL (balão "pegada" -> IR -> partida -> prêmio -> VOLTAR), mouse sintético (aperta e solta de verdade), janela 1280x720.
## Save de teste em user://test/qa_p2f_fluxo/ (nunca o real).
## Uso: godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --audio-driver Dummy --script res://tests/qa_p2f_fluxo.gd -- <cenario>
## Cenarios: cheio (robô com mouse, aperta/solta), segurado (aperta e NUNCA solta: a faixa tem de subir de novo quando a rodada volta),
##   sair (SAIR no meio), aquecido (2 a 0, 6 pontos), virada (2 a 1, [3,1,3]), ja (aquecido já guardado), zero (0 a 2), choque_ja_jj, ignorar
const OUT := "C:/Users/deivi/AppData/Local/Temp/claude/829f68833cb03d26/e876ea21-a4b9-4ff3-b949-c4ee97513abc/scratchpad/p2f/"
var gs: Node
var cena: Node
var falhas := 0
var cenario := "cheio"
var rng := RandomNumberGenerator.new()
var apertado := false


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		falhas += 1


func esperar(s: float) -> void:
	await create_timer(s).timeout


func foto(nome: String) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	root.get_texture().get_image().save_png(OUT + "fluxo_%s_%s.png" % [cenario, nome])


func botao(p: Vector2, pr: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pr
	ev.position = p * 2.0
	ev.global_position = p * 2.0
	Input.parse_input_event(ev)
	apertado = pr
	await process_frame


func _gauss(sigma: float) -> float:
	return clampf(rng.randfn(0.0, sigma), -3.0 * sigma, 3.0 * sigma)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		cenario = a
	rng.seed = 555
	await process_frame
	gs = root.get_node("GameState")
	var pasta := "user://test/qa_p2f_fluxo/"
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + f)
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["last_art"] = "bjj"
	gs.arte_id = "bjj"
	gs.local_id = "garage"
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	gs.dados.crit_chance = 0.0
	var tipo := "spar" if cenario == "choque_ja_jj" else "pegada"
	gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": tipo, "open_since": 395.0, "last": "demo", "warm": cenario in ["ja", "choque_ja_jj"], "streak": 0, "offered": 3}
	gs._convite_local = gs.local_id
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await esperar(1.0)
	var conv: Node = cena._convite
	ck(conv.ativo() and conv.kind == tipo, "balão do %s na tela (kind=%s)" % [tipo, str(conv.kind)])
	foto("balao")
	if cenario == "ignorar":
		var rs0: float = gs.convite.room_s
		await esperar(1.0)
		ck(gs.convite.room_s > rs0, "ignorar: relógio da sala anda")
		quit(0 if falhas == 0 else 1)
		return
	var antes_jogadas: int = gs.partidas_jogadas(tipo)
	var fama0: int = gs.fama
	conv._botao.pressed.emit()
	await esperar(0.4)
	var fluxo: Node = cena.get_node("Fluxo")
	var tela: Node = fluxo.treino
	ck(tela != null and gs.treino_fora == tipo, "IR abriu a tela (treino_fora=%s)" % gs.treino_fora)
	if tela == null:
		quit(1)
		return
	var j = gs.treino_jogo()
	if tipo == "pegada":
		ck(j is PegadaLogica, "jogo é PegadaLogica")
		ck(bool(j.estado().primeira_vez), "1ª vez da vida")
	await _jogar(tela, j)
	await esperar(0.8)
	foto("premio")
	var prem: Dictionary = gs._treino_premio
	print("INFO  premio=", prem)
	ck(tela.janela != null, "janela de prêmio aberta")
	ck(gs.partidas_jogadas(tipo) == antes_jogadas + 1, "partida contada UMA vez (%d)" % gs.partidas_jogadas(tipo))
	ck(gs.fama == fama0, "FAMA não muda")
	print("INFO  aquecido_agora=%s ja=%s warm_estado=%s" % [str(prem.get("aquecido", null)), str(prem.get("aquecido_ja", null)), str(gs.convite.get("warm"))])
	match cenario:
		"aquecido":
			ck(bool(prem.venceu) and bool(prem.aquecido) and not bool(prem.aquecido_ja) and gs.convite.warm, "2 a 0: AQUECIDO novo")
			ck(int(prem.vitorias) == 2 and int(prem.derrotas) == 0 and int(prem.pontos) == 6, "2 a 0, 6 pontos")
		"virada":
			ck(bool(prem.venceu) and bool(prem.aquecido) and int(prem.vitorias) == 2 and int(prem.derrotas) == 1, "virada 2 a 1: venceu, AQUECIDO novo")
			ck(int(prem.pontos) == 7 and is_equal_approx(float(prem.nota), 1.0), "virada: 7 pontos, nota 1")
		"ja", "choque_ja_jj":
			ck(bool(prem.venceu) and bool(prem.aquecido_ja) and not bool(prem.aquecido) and gs.convite.warm, "venceu com warm guardado: JÁ GUARDADO, sem acumular")
			ck(_acha_texto(tela.janela, "GUARDADO"), "janela mostra 'AQUECIDO JÁ GUARDADO'")
		"zero":
			ck(int(prem.pontos) == 0 and not bool(prem.venceu) and not bool(prem.aquecido), "zero: 0 pontos, sem AQUECIDO")
			ck(is_equal_approx(float(prem.nota), 0.25), "zero: nota 0,25")
	if tela.janela != null:
		tela.janela.voltar_pedido.emit()
	else:
		gs.treino_voltar()
	await esperar(0.5)
	ck(gs.treino_fora == "" and fluxo.treino == null, "VOLTAR: sala de volta")
	ck(gs.sala_ativa(), "sala ativa")
	var rs: float = gs.convite.room_s
	await esperar(1.0)
	ck(gs.convite.room_s > rs, "relógio da sala andando")
	print("RESULTADO cenario=%s falhas=%d" % [cenario, falhas])
	cena.queue_free()
	await process_frame
	quit(1 if falhas > 0 else 0)


func _acha_texto(n: Node, trecho: String) -> bool:
	if n is Label and trecho in (n as Label).text.to_upper():
		return true
	for c in n.get_children():
		if _acha_texto(c, trecho):
			return true
	return false


func _forcar_fim(j, vit: int, der: int, melhor: Array, res: Array) -> void:
	j.vitorias = vit
	j.derrotas = der
	j.melhor_rod = melhor
	j.resultado_rod = res
	j.fase = "fim"


func _jogar(tela: Node, j) -> void:
	var t0 := Time.get_ticks_msec()
	match cenario:
		"cheio", "segurado":
			await esperar(0.5)
			foto("contagem")
			var hist: Array = []  # [ms, m, centro, v]
			var seg := false
			var prox := 0
			var sube_no_intervalo := {"viu_intervalo": false, "y_r2_max": 0.0, "segurando_r2": false, "faixa_subiu_r2": false}
			var raspou_foto := false
			var subiu_foto := false
			var P := {"reac": 0.22, "pred": 0.7, "kp": 3.2, "sig": 0.03, "toque": 0.08}
			var ruido := 0.0
			var ruido_ate := 0
			var raspou_vistas := 0
			var cliques := 0
			if cenario == "segurado":
				await botao(Vector2(320, 180), true)
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 70000:
				var e: Dictionary = j.estado()
				var agora := Time.get_ticks_msec()
				if cenario == "segurado":
					if e.fase == "intervalo":
						sube_no_intervalo.viu_intervalo = true
					if sube_no_intervalo.viu_intervalo and e.fase == "jogando" and int(e.rodada) >= 2:
						sube_no_intervalo.segurando_r2 = bool(e.segurando) or sube_no_intervalo.segurando_r2
						sube_no_intervalo.y_r2_max = maxf(sube_no_intervalo.y_r2_max, float(e.faixa.y))
						if float(e.faixa.y) > 0.05:
							sube_no_intervalo.faixa_subiu_r2 = true
							break
				elif e.fase == "jogando":
					hist.append([agora, float(e.encaixe), float(e.faixa.y) + float(e.faixa.h) / 2.0, float(e.faixa.v)])
					if agora >= prox:
						var alvo_t: int = agora - int(P.reac * 1000.0)
						var i := 0
						for k in range(hist.size() - 1, -1, -1):
							if int(hist[k][0]) <= alvo_t:
								i = k
								break
						var i2 := i
						for k in range(i, -1, -1):
							if int(hist[k][0]) <= int(hist[i][0]) - 100:
								i2 = k
								break
						var vm := 0.0
						if i != i2:
							vm = (float(hist[i][1]) - float(hist[i2][1])) / (float(int(hist[i][0]) - int(hist[i2][0])) / 1000.0)
						if agora >= ruido_ate:
							ruido = _gauss(P.sig)
							ruido_ate = agora + 250
						var alvo: float = float(hist[i][1]) + P.pred * vm * P.reac + ruido
						var ik := 0
						for k in range(hist.size() - 1, -1, -1):
							if int(hist[k][0]) <= agora - int(P.reac * 500.0):
								ik = k
								break
						var vdes: float = P.pred * vm + P.kp * (alvo - float(hist[ik][2]))
						var quer: bool = float(hist[ik][3]) < vdes
						if quer != apertado:
							await botao(Vector2(rng.randf_range(20, 620), rng.randf_range(60, 300)), quer)  # QUALQUER lugar
							cliques += 1
							prox = agora + int(P.toque * 1000.0)
				else:
					hist.clear()
				if not subiu_foto and int(e.subidas) > 0 and str(e.momento) == "passou":
					subiu_foto = true
					foto("subiu")
				if not raspou_foto and int(e.raspadas) > 0 and str(e.momento) == "raspou":
					raspou_foto = true
					foto("raspou")
				if e.fase == "intervalo" and not (cenario == "segurado"):
					pass
				await process_frame
			if cenario == "segurado":
				print("INFO  segurado: ", sube_no_intervalo, " rodada ", j.rodada, " fase ", j.fase)
				ck(sube_no_intervalo.viu_intervalo, "chegou a um intervalo (rodada 1 acabou por tempo, dele)")
				ck(sube_no_intervalo.segurando_r2, "rodada 2: segurar(true) reaplicado pela tela (segurando=true)")
				ck(sube_no_intervalo.faixa_subiu_r2, "rodada 2: a faixa SOBE com o botão ainda apertado (y max %.2f)" % sube_no_intervalo.y_r2_max)
				if apertado:
					await botao(Vector2(320, 180), false)
				tela._botao_sair.pressed.emit()
				await esperar(0.3)
			else:
				if apertado:
					await botao(Vector2(320, 180), false)
				print("INFO  cheio: trocas de botão=%d, 2 a %d, pontos %d, subidas %d raspadas %d finalizações %d" % [cliques, j.derrotas, j.pontos(), j.subidas, j.raspadas, j.finalizacoes])
				ck(j.subidas > 0, "subiu de posição ao menos uma vez")
				print("INFO  robô com mouse (30 fps de janela): %d x %d, venceu=%s" % [j.vitorias, j.derrotas, str(j.venceu())])
				await esperar(2.5)
		"sair":
			await esperar(0.5)
			await botao(Vector2(300, 150), true)
			while j.t < 6.0 and j.fase != "fim":
				await process_frame
			await botao(Vector2(300, 150), false)
			print("INFO  antes do SAIR: pontos %d t %.1f raspadas %d subidas %d" % [j.pontos(), j.t, j.raspadas, j.subidas])
			var pts: int = j.pontos()
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
			ck(j.saiu and j.fase == "fim", "SAIR: saiu=true")
			ck(int(gs._treino_premio.pontos) == pts, "prêmio leva os pontos feitos (%d)" % pts)
		"aquecido":
			await esperar(1.0)
			_forcar_fim(j, 2, 0, [3, 3, 0], ["sua", "sua", ""])
			await esperar(2.5)
		"virada":
			await esperar(1.0)
			_forcar_fim(j, 2, 1, [3, 1, 3], ["sua", "dele", "sua"])
			await esperar(2.5)
		"ja", "choque_ja_jj":
			await esperar(1.0)
			if cenario == "choque_ja_jj":
				j.pontos = 99999
				tela._botao_sair.pressed.emit()
			else:
				_forcar_fim(j, 2, 0, [3, 3, 0], ["sua", "sua", ""])
			await esperar(2.5)
		"zero":
			await esperar(1.0)
			_forcar_fim(j, 0, 2, [0, 0, 0], ["dele", "dele", ""])
			await esperar(2.5)
	ck(j.fase == "fim" or cenario == "choque_ja_jj", "partida terminou em %.1f s reais" % ((Time.get_ticks_msec() - t0) / 1000.0))
