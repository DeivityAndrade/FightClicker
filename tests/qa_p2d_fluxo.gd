extends SceneTree
## QA P2d, item 6: Aparador PELO FLUXO REAL (balão "pads" -> IR -> partida -> prêmio -> VOLTAR), cliques de mouse sintéticos,
## numa janela de 1280x720 (cada pixel da base 640x360 vale 2 na janela). Save de teste em user://test/qa_p2d_fluxo/ (nunca o real).
## Uso: godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --audio-driver Dummy --script res://tests/qa_p2d_fluxo.gd -- <cenario>
## Cenarios: cheio (robo médio joga a partida toda), perfeito, fora, esmo, sair, fim_golpe, rodado, ouro, warm_novo, warm_ja, zero
const OUT := "C:/Users/deivi/AppData/Local/Temp/claude/829f68833cb03d26/e876ea21-a4b9-4ff3-b949-c4ee97513abc/scratchpad/p2d/"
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
	var img := root.get_texture().get_image()
	img.save_png(OUT + "fluxo_%s_%s.png" % [cenario, nome])


## clique de mouse real na posição da base 640x360
func clicar(p: Vector2) -> void:
	for pr in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pr
		ev.position = p * 2.0
		ev.global_position = p * 2.0
		Input.parse_input_event(ev)
		await process_frame


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		cenario = a
	rng.seed = 777
	await process_frame
	gs = root.get_node("GameState")
	var pasta := "user://test/qa_p2d_fluxo/"
	DirAccess.make_dir_recursive_absolute(pasta)
	for f in DirAccess.get_files_at(pasta):
		DirAccess.remove_absolute(pasta + f)
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["last_art"] = "muay_thai"
	gs.arte_id = "muay_thai"
	gs.local_id = "garage"
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	gs.dados.crit_chance = 0.0
	gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": "pads", "open_since": 395.0, "last": "pads", "warm": cenario == "warm_ja", "streak": 1, "offered": 3}
	gs._convite_local = gs.local_id
	cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(cena)
	await esperar(1.0)
	var conv: Node = cena._convite
	ck(conv.ativo() and conv.kind == "pads", "balão do Aparador na tela (kind=%s)" % str(conv.kind))
	foto("balao")
	var antes_fama: int = gs.fama
	var antes_jogadas: int = gs.partidas_jogadas("pads")
	conv._botao.pressed.emit()
	await esperar(0.4)
	var fluxo: Node = cena.get_node("Fluxo")
	var tela: Node = fluxo.treino
	ck(tela != null and gs.treino_fora == "pads", "IR abriu a tela do Aparador (treino_fora=%s)" % gs.treino_fora)
	if tela == null:
		quit(1)
		return
	var j = gs.treino_jogo()
	ck(j is AparadorLogica, "jogo é AparadorLogica")
	ck(bool(j.estado().primeira_vez), "1ª vez da vida")
	await _jogar(tela, j)
	await esperar(0.8)
	foto("premio")
	ck(j.fase == "fim", "partida terminou")
	var prem: Dictionary = gs._treino_premio
	print("INFO  premio=", prem)
	print("INFO  acertos=%d foras=%d perdidos=%d pontos=%d ouros=%d rodados=%d melhor=%d" % [j.acertos, j.foras, j.perdidos, j.pontos, j.ouros, j.rodados, j.melhor])
	ck(tela.janela != null or not prem.is_empty(), "janela/prêmio presente")
	ck(gs.partidas_jogadas("pads") == antes_jogadas + 1, "partida contada UMA vez (%d)" % gs.partidas_jogadas("pads"))
	print("INFO  aquecido_agora=%s warm_estado=%s" % [str(prem.get("aquecido", null)), str(gs.convite.get("warm"))])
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


func _alvo(id: String, ouro: bool = false) -> Dictionary:
	return {"target": id, "gold": ouro}


func _centro(tela: Node, id: String) -> Vector2:
	return tela._centro_alvo(id)


func _raio(tela: Node, id: String) -> float:
	return tela._raio(id)


## Robô: vê o aparador subir, clica reação+mão depois, com erro σ. Sem hacks.
func _robo(tela: Node, j, atraso: float, sigma: float, ate_s: float) -> void:
	var t0 := Time.get_ticks_msec()
	var idx := 0
	var clique_em := -1.0
	var alvo_idx := 0
	while j.fase != "fim" and (Time.get_ticks_msec() - t0) < ate_s * 1000.0:
		var e: Dictionary = j.estado()
		if e.fase == "jogando" and e.alvo != "" and j.indice != idx:
			idx = j.indice
			alvo_idx = idx
			clique_em = j.tempo + atraso
		if clique_em >= 0.0 and j.tempo >= clique_em and e.alvo != "" and j.indice == alvo_idx:
			clique_em = -1.0
			var c := _centro(tela, e.alvo)
			var off := Vector2(clampf(rng.randfn(0, sigma), -3 * sigma, 3 * sigma), clampf(rng.randfn(0, sigma), -3 * sigma, 3 * sigma))
			await clicar(c + off)
			continue
		await process_frame


func _jogar(tela: Node, j) -> void:
	var t0 := Time.get_ticks_msec()
	match cenario:
		"cheio":
			await esperar(1.0)
			foto("contagem")
			await _robo(tela, j, 0.55, 8.0, 40.0)
			ck(j.acertos >= 10, "robô médio fez >= 10 acertos (%d)" % j.acertos)
		"perfeito", "warm_novo", "warm_ja", "rodado", "ouro":
			# sequência montada: chest, depois o que o cenário pede; o robô acerta o centro sempre, sem esperar muito
			if cenario == "rodado":
				j._seq = [_alvo("chest"), _alvo("low"), _alvo("high"), _alvo("low"), _alvo("low"), _alvo("low"), _alvo("mid"), _alvo("low")]
			elif cenario == "ouro":
				j._seq = [_alvo("chest"), _alvo("high"), _alvo("mid"), _alvo("low", true), _alvo("high", true), _alvo("chest")]
			else:
				var base := ["chest", "high", "low", "mid", "low", "high", "low", "chest", "low", "mid"]
				var s: Array = []
				for i in 10:
					for b in base:
						s.append(_alvo(b))
				j._seq = s
			await esperar(1.0)
			var visto := 0
			var rodado_visto := false
			var ouro_visto := false
			var fotografado := false
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 45000:
				var e: Dictionary = j.estado()
				if e.fase == "jogando" and e.alvo != "" and j.indice != visto:
					visto = j.indice
					await esperar(0.22)
					var e2: Dictionary = j.estado()
					if e2.alvo != "":
						await clicar(_centro(tela, e2.alvo))
						await process_frame
						if j.rodados > 0 and not rodado_visto:
							rodado_visto = true
							foto("rodado")
							print("INFO  rodado: tela=", tela._osmar.nome_sprite, " jog=", tela._jog.nome_sprite if tela._jog != null else "")
						if j.ouros > 0 and not ouro_visto:
							ouro_visto = true
							foto("ouro")
						if cenario in ["rodado", "ouro"] and visto >= j._seq.size():
							break
				else:
					await process_frame
				if cenario in ["rodado"] and j.rodados >= 1 and not fotografado:
					fotografado = true
					await esperar(0.15)
					foto("rodado2")
					for k in 6:
						await esperar(0.12)
						foto("rodado_t%d" % k)
			if cenario == "rodado":
				ck(j.rodados >= 1, "CHUTE RODADO saiu (3 canelas seguidas) rodados=%d" % j.rodados)
				ck(j.estado().marcas < 3, "marcas zeraram")
			if cenario == "ouro":
				ck(j.ouros >= 1, "ouro acertado (ouros=%d) pts=%d" % [j.ouros, j.pontos])
			if cenario in ["perfeito", "warm_novo", "warm_ja"]:
				ck(j.venceu(), "META batida (pontos %d)" % j.pontos)
			if cenario in ["rodado", "ouro"]:
				j.sair()  # encerra o resto do tempo; o prêmio sai do mesmo jeito
				await esperar(0.3)
		"fora":
			await esperar(2.7)
			var e3: Dictionary = j.estado()
			ck(e3.alvo == "chest", "1º aparador (peito) levantado (alvo=%s)" % e3.alvo)
			var longe := _centro(tela, "chest") + Vector2(100, 0)
			var t_fora: float = j.tempo
			await clicar(longe)
			var e4: Dictionary = j.estado()
			ck(e4.foras == 1 and e4.pontos == 0 and e4.alvo == "", "clique fora: 0 ponto, foras=1, o alvo caiu (alvo='%s')" % e4.alvo)
			foto("fora")
			# o próximo só sobe >= 0,70 s depois
			var sub := -1.0
			while j.estado().alvo == "" and (j.tempo - t_fora) < 3.0:
				await process_frame
			sub = j.tempo - t_fora
			ck(sub >= 0.68, "o próximo sobe só %.2f s depois (>= 0,70)" % sub)
			# clique dentro de um aparador NÃO levantado = fora
			var alvo_atual: String = j.estado().alvo
			var outro := "low" if alvo_atual != "low" else "high"
			await clicar(_centro(tela, outro))
			ck(j.foras == 2, "clicar num aparador que não está levantado = fora (foras=%d)" % j.foras)
			# clique na espera é ignorado
			var f0: int = j.foras
			await clicar(Vector2(300, 200))
			ck(j.foras == f0, "clique sem aparador levantado é ignorado")
			j.sair()
			await esperar(0.3)
		"esmo":
			await esperar(1.0)
			var cliques := 0
			while j.fase != "fim" and (Time.get_ticks_msec() - t0) < 45000:
				await clicar(Vector2(rng.randf_range(0, 640), rng.randf_range(30, 360)))
				cliques += 1
			print("INFO  esmo: %d cliques, acertos %d foras %d pontos %d nota %.2f" % [cliques, j.acertos, j.foras, j.pontos, j.nota()])
			ck(j.fase == "fim", "partida acabou sozinha com o martelo")
		"sair":
			await _robo(tela, j, 0.55, 5.0, 9.0)
			print("INFO  antes do SAIR: acertos %d pontos %d tempo %.1f" % [j.acertos, j.pontos, j.tempo])
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
			ck(j.saiu and j.fase == "fim", "SAIR: saiu=true")
		"zero":
			await esperar(1.0)
			tela._botao_sair.pressed.emit()
			await esperar(0.3)
			ck(j.saiu and j.acertos == 0, "SAIR sem jogar")
		"fim_golpe":
			# adianta o relógio (hack de teste) para 29,6 s e acerta um aparador no instante em que o tempo acaba
			await esperar(1.0)
			j.tempo = 28.5
			var guard := 0
			while j.fase != "fim" and guard < 600:
				guard += 1
				var e5: Dictionary = j.estado()
				if e5.alvo != "":
					await esperar(0.1)
					await clicar(_centro(tela, e5.alvo))
					await clicar(_centro(tela, "low"))
				else:
					await process_frame
			ck(j.fase == "fim", "fim chegou (acertos %d, foras %d)" % [j.acertos, j.foras])
		_:
			pass
	var seg := (Time.get_ticks_msec() - t0) / 1000.0
	ck(j.fase == "fim", "partida terminou em %.1f s reais" % seg)
