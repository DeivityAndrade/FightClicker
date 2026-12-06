extends SceneTree
## QA P2e: Na Medida PELO FLUXO REAL (balão "medida" -> IR -> partida -> prêmio -> VOLTAR), cliques de mouse sintéticos, janela 1280x720.
## Save de teste em user://test/qa_p2e_fluxo/ (nunca o real).
## Uso: godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --audio-driver Dummy --script res://tests/qa_p2e_fluxo.gd -- <cenario>
## Cenarios: cheio (robô QA com mouse, cliques em qualquer lugar), esmo (clica a esmo todo quadro), sair (SAIR no meio, pontos já feitos),
##   aquecido (SAIR com 62 pontos), ja (convite.warm já true, SAIR com 62), zero (SAIR na contagem), choque_ja (Choque do Boxe vence com warm: "já guardado")
const OUT := "C:/Users/deivi/AppData/Local/Temp/claude/829f68833cb03d26/e876ea21-a4b9-4ff3-b949-c4ee97513abc/scratchpad/p2e/"
var gs: Node
var cena: Node
var falhas := 0
var cenario := "cheio"
var rng := RandomNumberGenerator.new()


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		falhas += 1


func esperar(s: float) -> void:
	await create_timer(s).timeout


func foto(nome: String) -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	root.get_texture().get_image().save_png(OUT + "fluxo_%s_%s.png" % [cenario, nome])


func clicar(p: Vector2) -> void:
	for pr in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pr
		ev.position = p * 2.0
		ev.global_position = p * 2.0
		Input.parse_input_event(ev)
		await process_frame


func _gauss(sigma: float) -> float:
	return clampf(rng.randfn(0.0, sigma), -3.0 * sigma, 3.0 * sigma)


func _quando(j, c: float, tau0: float) -> float:
	var v: float = j._vel()
	var u0: float = j.p if j.dir > 0 else 2.0 - j.p
	var u := u0 + v * tau0
	return tau0 + minf(fposmod(c - u, 2.0), fposmod((2.0 - c) - u, 2.0)) / v


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		cenario = a
	rng.seed = 555
	await process_frame
	gs = root.get_node("GameState")
	var pasta := "user://test/qa_p2e_fluxo/"
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + f)
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["last_art"] = "boxing"
	gs.arte_id = "boxing"
	gs.local_id = "garage"
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	gs.dados.crit_chance = 0.0
	var tipo := "spar" if cenario == "choque_ja" else "medida"
	gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": tipo, "open_since": 395.0, "last": "demo", "warm": cenario in ["ja", "choque_ja"], "streak": 0, "offered": 3}
	gs._convite_local = gs.local_id
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await esperar(1.0)
	var conv: Node = cena._convite
	ck(conv.ativo() and conv.kind == tipo, "balão do %s na tela (kind=%s)" % [tipo, str(conv.kind)])
	foto("balao")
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
	if tipo == "medida":
		ck(j is MedidaLogica, "jogo é MedidaLogica")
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
	if cenario == "aquecido":
		ck(bool(prem.venceu) and bool(prem.aquecido) and not bool(prem.aquecido_ja) and gs.convite.warm, "SAIR com 62: AQUECIDO novo")
	if cenario in ["ja", "choque_ja"]:
		ck(bool(prem.venceu) and bool(prem.aquecido_ja) and not bool(prem.aquecido) and gs.convite.warm, "venceu com warm guardado: JÁ GUARDADO, sem acumular")
		ck(_acha_texto(tela.janela, "GUARDADO"), "janela mostra 'AQUECIDO JÁ GUARDADO'")
	if cenario == "zero":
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


func _jogar(tela: Node, j) -> void:
	var t0 := Time.get_ticks_msec()
	match cenario:
		"cheio":
			await esperar(0.5)
			foto("contagem")
			var plano := -1.0
			var visto_idx := 0
			var ult_mom := "brecha"
			var n_cliques := 0
			var aula_ok := -1
			var fotos := {"direto": false, "carregado": false, "bloq": false, "finta": false}
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 60000:
				var e: Dictionary = j.estado()
				var novo: bool = (j.indice != visto_idx) or (ult_mom == "finta" and e.momento == "brecha")
				if novo:
					visto_idx = j.indice
					var tau0 := 0.25 if j.fase != "jogando" else maxf(0.25 - (j.t - j.vista_desde), 0.0)
					plano = j.t + _quando(j, j.b.c, tau0) + _gauss(0.04)
					plano = maxf(plano, j.t + 0.02)
				if e.momento == "finta" and ult_mom != "finta" and plano >= 0.0 and plano - j.t >= 0.25:
					plano = -1.0
				ult_mom = str(e.momento)
				if plano >= 0.0 and e.fase == "jogando" and j.t >= plano:
					plano = -1.0
					var antes_pts: int = j.pontos
					var idx_antes: int = j.indice
					await clicar(Vector2(rng.randf_range(20, 620), rng.randf_range(100, 260)))  # QUALQUER lugar
					n_cliques += 1
					if idx_antes == 1 and aula_ok < 0:
						aula_ok = 1 if j.pontos > antes_pts else 0
					if j.diretos > 0 and not fotos.direto:
						fotos.direto = true
						foto("direto")
					elif j.bloqueios > 0 and not fotos.bloq:
						fotos.bloq = true
						foto("bloqueio")
					elif j.estado().carregado and not fotos.carregado:
						fotos.carregado = true
						foto("carregado")
					continue
				if e.momento == "finta" and not fotos.finta:
					fotos.finta = true
					foto("finta")
				await process_frame
			print("INFO  cliques=%d acertos=%d verdes=%d jabs=%d bloq=%d perdidos=%d diretos=%d pontos=%d fintas=%d caiu=%d aula_ok=%d" % [n_cliques, j.acertos(), j.verdes, j.jabs, j.bloqueios, j.perdidos, j.diretos, j.pontos, j.fintas, j.caiu_finta, aula_ok])
			ck(j.acertos() >= 10, "robô com mouse fez >= 10 acertos (%d)" % j.acertos())
			ck(aula_ok == 1, "1º clique acertou a aula")
			ck(j.pontos >= 0, "pontos >= 0")
		"esmo":
			await esperar(0.5)
			var cliques := 0
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 60000:
				await clicar(Vector2(rng.randf_range(20, 620), rng.randf_range(100, 260)))
				cliques += 1
			print("INFO  esmo: %d cliques, verdes %d jabs %d bloq %d pontos %d nota %.2f" % [cliques, j.verdes, j.jabs, j.bloqueios, j.pontos, j.nota()])
			ck(j.fase == "fim" and j.pontos < 58 and not j.venceu(), "martelar não bate a meta (pontos %d)" % j.pontos)
			ck(j.pontos >= 0, "pontos >= 0")
		"sair":
			await esperar(0.5)
			while j.t < 9.0 and j.fase != "fim":
				await process_frame
				if j.indice > 0 and j.momento == "brecha" and absf(j.p - float(j.b.c)) < 0.03 and j.fase == "jogando":
					await clicar(Vector2(320, 180))
			print("INFO  antes do SAIR: pontos %d t %.1f" % [j.pontos, j.t])
			var pts: int = j.pontos
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
			ck(j.saiu and j.fase == "fim", "SAIR: saiu=true")
			ck(int(gs._treino_premio.pontos) == pts, "prêmio leva os pontos feitos (%d)" % pts)
		"aquecido", "ja", "choque_ja":
			await esperar(1.0)
			if cenario == "choque_ja":
				j.pontos = 99999
			else:
				j.pontos = 62
				j.verdes = 19
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
		"zero":
			await esperar(1.0)
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
			ck(j.saiu and j.pontos == 0, "SAIR sem jogar")
	ck(j.fase == "fim", "partida terminou em %.1f s reais" % ((Time.get_ticks_msec() - t0) / 1000.0))
