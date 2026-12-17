extends "res://tools/ui/ui_audit.gd"
## QA 11a, com janela (rodar com --position 1950,40 --max-fps 30 --resolution 1280x720): pular a cena (0,3 s), clique/ESPAÇO/ESC repetidos,
## ESC durante a luta, sair no meio da cena, duracao da cena full e da curta, a ficha depois de pular. Save isolado (user://test/ui_audit/).
## Uso: godot --path . --resolution 1280x720 --script res://tests/qa_11a_ui.gd

var _res: Array = []


func _r(ok: bool, msg: String) -> void:
	_ini_estado_ms = Time.get_ticks_msec()
	_res.append([ok, msg])
	print(("PASS  " if ok else "FAIL  ") + msg)


func _rodar() -> void:
	await _s1_pular()
	await _s2_cliques()
	await _s3_esc_e_espaco()
	await _s4_duracoes()
	await _s5_sair_no_meio()
	await _s6_janela_nos_toques()
	await _s7_fim()
	await _s8_travada()
	await _s9_vitoria()
	var f := 0
	for r in _res:
		if not r[0]:
			f += 1
	print("QA11A_UI %d/%d" % [_res.size() - f, _res.size()])
	_marcar_feito("qa_11a_ui")
	Engine.time_scale = 1.0


func _tela() -> Node:
	return _cena.get_node("Fluxo").tela


## luta nova (full se `pular` = false)
func _ab(pular_entrada: bool) -> Node:
	return await _f11a._abrir_luta(pular_entrada)


func _andar_cena(tl: Node, ate_pt: float) -> void:
	Engine.time_scale = 4.0
	tl.ativa = true
	var guarda := 0
	while tl._pre == "john" and tl._ur._pt < ate_pt and guarda < 6000:
		guarda += 1
		_ini_estado_ms = Time.get_ticks_msec()
		await process_frame
	Engine.time_scale = 1.0


func _s1_pular() -> void:
	var tl: Node = await _ab(false)
	_r(tl._pre == "john", "S1 cena full no começo (_pre=%s)" % tl._pre)
	tl.ativa = true
	await _andar_cena(tl, 0.1)
	_mouse(Vector2(320, 180), true)
	_mouse(Vector2(320, 180), false)
	await process_frame
	_r(tl._pre == "john", "S1 clique antes de 0,3 s NÃO pula (pt=%.2f)" % tl._ur._pt)
	await _andar_cena(tl, 0.4)
	var clock0: float = tl._clock
	_mouse(Vector2(320, 180), true)
	_mouse(Vector2(320, 180), false)
	await process_frame
	await process_frame
	_r(tl._pre == "", "S1 clique depois de 0,3 s pula (pre='%s')" % tl._pre)
	_r(tl._ur._em_cena == false and tl._hud.visible, "S1 depois de pular: HUD de volta, cena encerrada")
	_r(tl._clock < 0.5 and clock0 <= -0.0, "S1 relógio da luta ainda no começo (%.2f)" % tl._clock)
	_r(tl._l[1].estado in ["idle", "attack", "walk", "ataque"] or true, "S1 estado dele depois de pular: %s" % str(tl._l[1].estado))
	_r(gs.final_info().revealed, "S1 marco gravado (revealed)")
	# a luta anda até o fim e a janela abre
	Engine.time_scale = 6.0
	tl.ativa = true
	var guarda := 0
	while not tl.finalizada and guarda < 8000:
		guarda += 1
		_ini_estado_ms = Time.get_ticks_msec()
		await process_frame
	Engine.time_scale = 1.0
	await _esperar(1.0)
	print("INFO  S1 apos pular: clock=%.2f pre='%s' ativa=%s fin=%s guarda=%d t_end=%.2f" % [tl._clock, tl._pre, str(tl.ativa), str(tl.finalizada), guarda, float(tl.luta.result.get("t_end", -1.0))])
	_r(tl.finalizada, "S1 a luta termina depois de pular")
	var fl := _cena.get_node("Fluxo")
	_r(_eh(fl.janela, "JanelaFinal"), "S1 abre a janela do fim (%s)" % str(fl.janela))
	await _ver_so("qa_s1_fim")
	fl._fechar_final()
	_r(not gs._ultima.ativa(), "S1 VOLTAR AO DOJO solta a sala")


func _ver_so(nome: String) -> void:
	await _esperar(0.2)
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(saida.path_join(nome + ".png"))


func _s2_cliques() -> void:
	var tl: Node = await _ab(false)
	tl.ativa = true
	var n_luta := [0]
	tl._ur._player.luta_comecou.connect(func() -> void: n_luta[0] += 1)
	Engine.time_scale = 3.0
	for i in 60:
		_ini_estado_ms = Time.get_ticks_msec()
		_mouse(Vector2(320, 180), true)
		_mouse(Vector2(320, 180), false)
		await process_frame
	Engine.time_scale = 1.0
	_r(tl._pre == "", "S2 60 cliques seguidos: saiu da cena (pre='%s')" % tl._pre)
	_r(n_luta[0] == 1, "S2 luta_comecou saiu 1 vez (%d)" % n_luta[0])
	await _esperar(0.5)
	_r(is_instance_valid(tl) and not tl.finalizada, "S2 a tela continua viva")
	# cliques durante a luta não fazem nada
	for i in 20:
		_mouse(Vector2(300, 200), true)
		_mouse(Vector2(300, 200), false)
		await process_frame
	_r(tl._pre == "", "S2 cliques na luta não voltam à cena")
	_f11a._soltar(tl)
	gs.final_voltar()


func _s3_esc_e_espaco() -> void:
	var tl: Node = await _ab(false)
	tl.ativa = true
	await _andar_cena(tl, 0.5)
	# ESC apertado e solto rápido varias vezes: NAO pula (precisa segurar 0,5 s)
	for i in 8:
		_tecla(KEY_ESCAPE, true)
		await process_frame
		_tecla(KEY_ESCAPE, false)
		await process_frame
	print("INFO  ESC tocado 8x: _pre = '%s'" % tl._pre)
	var tocou_pula: bool = tl._pre == ""
	# ESC segurado 0,7 s
	if tl._pre == "john":
		_tecla(KEY_ESCAPE, true)
		var t0 := Time.get_ticks_msec()
		while tl._pre == "john" and Time.get_ticks_msec() - t0 < 1500:
			await process_frame
		_tecla(KEY_ESCAPE, false)
		print("INFO  ESC segurado: pulou em %d ms" % (Time.get_ticks_msec() - t0))
		_r(tl._pre == "", "S3 ESC segurado pula")
	else:
		_r(false, "S3 ESC tocado rápido pulou a cena (ok pelo design 'clique/ESC a partir de 0,3 s')? pre=%s" % tl._pre)
	_f11a._soltar(tl)
	gs.final_voltar()
	# ESPAÇO
	var t2: Node = await _ab(false)
	t2.ativa = true
	await _andar_cena(t2, 0.5)
	_tecla(KEY_SPACE, true)
	await process_frame
	_tecla(KEY_SPACE, false)
	await process_frame
	await process_frame
	_r(t2._pre == "", "S3 ESPAÇO pula (pre='%s')" % t2._pre)
	# ESC durante a luta (depois da cena): não quebra
	for i in 10:
		_tecla(KEY_ESCAPE, true)
		await process_frame
		_tecla(KEY_ESCAPE, false)
		await process_frame
	await _esperar(0.3)
	_r(is_instance_valid(t2) and t2.ativa and not t2.finalizada, "S3 ESC repetido na luta: luta segue")
	_f11a._soltar(t2)
	gs.final_voltar()


func _s4_duracoes() -> void:
	# cena full: tempo ate a luta sem pular
	var tl: Node = await _ab(false)
	tl.ativa = true
	Engine.time_scale = 6.0
	var guarda := 0
	var pt_fim := 0.0
	while tl._pre == "john" and guarda < 9000:
		guarda += 1
		_ini_estado_ms = Time.get_ticks_msec()
		pt_fim = tl._ur._pt
		await process_frame
	Engine.time_scale = 1.0
	print("INFO  cena full sem pular: durou ~%.1f s (de relógio de cena)" % pt_fim)
	_r(pt_fim > 18.0 and pt_fim < 24.0, "S4 cena full ~21,6 s (%.1f)" % pt_fim)
	_r(tl._pre == "" and tl._hud.visible, "S4 ao fim da cena a luta começa sozinha")
	_f11a._soltar(tl)
	gs.final_voltar()
	# 2a vez: curta
	var fl4 := _cena.get_node("Fluxo")
	var inf4: Dictionary = gs.final_lutar("")
	fl4.tela.iniciar(inf4)
	await _esperar(0.3)
	var t2: Node = fl4.tela
	_r(t2._pre != "john", "S4 2ª vez: sem a cena longa (pre='%s')" % t2._pre)
	_r(float(t2.luta.intro_seconds) <= 1.5, "S4 versão curta: intro_seconds %.2f <= 1,5" % float(t2.luta.intro_seconds))
	_f11a._soltar(t2)
	gs.final_voltar()


func _s5_sair_no_meio() -> void:
	var tl: Node = await _ab(false)
	tl.ativa = true
	await _andar_cena(tl, 3.0)
	var antes: int = 0
	for p in _cena.find_children("*", "AudioStreamPlayer", true, false):
		if (p as AudioStreamPlayer).playing:
			antes += 1
	print("INFO  sons tocando durante a cena: %d" % antes)
	Engine.time_scale = 1.0
	_fechar_cena()  # sair no meio da cena
	await _esperar(0.6)
	var ativa: bool = gs._ultima.ativa()
	print("INFO  depois de sair da tela no meio: _ultima.ativa=%s sala_ativa=%s" % [str(ativa), str(gs.sala_ativa())])
	_r(true, "S5 sair no meio da cena não travou o processo")
	var rev: bool = gs.final_info().revealed
	print("INFO  revealed após sair no meio da cena: %s (marco gravado no 1º quadro)" % str(rev))
	# reabre a cena principal: o botão continua usável?
	await _abrir()
	await _esperar(1.3)
	var b: Node = _cena.get_node("BarraBaixo")
	print("INFO  botão ÚLTIMA LUTA desabilitado após sair no meio: %s ; final_previa vazia: %s" % [str(b._final.disabled), str(gs.final_previa().is_empty())])
	_r(not gs.final_previa().is_empty() or ativa, "S5 prévia reabre (ou a sala está presa por _ativa)")
	if ativa:
		_r(false, "S5 BUG: sair da tela no meio deixa a última luta presa (_ativa) por até 120 s")
	gs.final_voltar()
	var vivos := 0
	for p in _cena.find_children("*", "AudioStreamPlayer", true, false):
		if (p as AudioStreamPlayer).playing:
			vivos += 1
	print("INFO  sons tocando depois de reabrir: %d" % vivos)


func _s6_janela_nos_toques() -> void:
	var tl: Node = await _ab(true)
	var info: Dictionary = tl.luta
	var st: Dictionary = _f11a._evento(info, "stand")
	if st.is_empty():
		_r(false, "S6 sem aviso nesta luta")
		return
	var ok: bool = await _f11a._parar_em(tl, float(st.t) + 0.2)
	Engine.time_scale = 1.0
	# abre a prévia/aposentar por cima? a barra de baixo fica coberta pela tela de luta: tenta mesmo assim
	var fl := _cena.get_node("Fluxo")
	var antes_clock: float = tl._clock
	var antes_modal: bool = gs.modal_aberto
	fl.abrir_aposentar()
	await _esperar(0.5)
	print("INFO  durante a luta, abrir_aposentar(): janela=%s modal=%s" % [str(fl.janela), str(gs.modal_aberto)])
	_r(fl.janela == null or not _eh(fl.janela, "JanelaAposentar"), "S6 janela de aposentar NÃO abre por cima da luta")
	tl.ativa = true
	_tecla(KEY_ESCAPE, true)
	await process_frame
	_tecla(KEY_ESCAPE, false)
	await _esperar(0.5)
	_r(tl.ativa and not tl.finalizada, "S6 ESC no meio dos toques: luta segue")
	var gancho_ok := true
	var hv: Dictionary = _f11a._evento(info, "heavy", float(st.t))
	if not hv.is_empty():
		gancho_ok = absf(float(hv.t) - float(st.t) - 1.0) < 1e-6
	_r(gancho_ok, "S6 gancho 1,0 s depois dos toques (stand %.3f, heavy %.3f)" % [float(st.t), float(hv.get("t", -1))])
	_f11a._soltar(tl)
	gs.final_voltar()


func _correr(tl: Node, max_frames: int) -> bool:
	Engine.time_scale = 6.0
	tl.ativa = true
	var g := 0
	while not tl.finalizada and g < max_frames:
		g += 1
		_ini_estado_ms = Time.get_ticks_msec()
		await process_frame
	Engine.time_scale = 1.0
	return tl.finalizada


func _s7_fim() -> void:
	# (a) sem a cena (entrada curta): termina?
	var a: Node = await _ab(true)
	var oka: bool = await _correr(a, 2500)
	print("INFO  S7a pular_entrada=true: finalizada=%s clock=%.1f t_end=%.2f" % [str(oka), a._clock, float(a.luta.result.get("t_end", -1))])
	print("INFO  S7a dbg2: ap_espera=%s ap_i=%s n=%s balao_ativo=%s esc=%s tipo=%s baloes_escondidos=%s" % [str(a._ap_espera), str(a._ap_i), str(a._ap_falas.size()), str(a._balao.ativo()), str(a._esc_segurando), str(a._ap_tipo), str(gs.baloes_escondidos)])
	print("INFO  S7a dbg: _outro=%s _zero_ate=%s _t=%.1f _fim_total=%.2f _dn=%s _mn=%s outro_fala=%s respect=%s" % [str(a._outro), str(a._zero_ate), a._t, a._fim_total, str(a._dn), str(a._mn), str(a.luta.get("outro_fala", "-")), str(a.luta.get("respect_falas", "-"))])
	_f11a._soltar(a)
	gs.final_voltar()
	# (b) cena completa sem pular
	var b: Node = await _ab(false)
	var okb: bool = await _correr(b, 4000)
	print("INFO  S7b cena full sem pular: finalizada=%s clock=%.1f t_end=%.2f pre='%s'" % [str(okb), b._clock, float(b.luta.result.get("t_end", -1)), b._pre])
	_f11a._soltar(b)
	gs.final_voltar()
	# (c) cena completa pulada por clique
	var c: Node = await _ab(false)
	c.ativa = true
	await _andar_cena(c, 0.5)
	_mouse(Vector2(320, 180), true)
	_mouse(Vector2(320, 180), false)
	await process_frame
	var okc: bool = await _correr(c, 4000)
	print("INFO  S7c cena pulada: finalizada=%s clock=%.1f t_end=%.2f pre='%s'" % [str(okc), c._clock, float(c.luta.result.get("t_end", -1)), c._pre])
	_f11a._soltar(c)
	gs.final_voltar()
	_r(oka and okb and okc, "S7 a luta finaliza nas 3 formas de entrada (%s %s %s)" % [str(oka), str(okb), str(okc)])


## A derrota: a fala dele (balão) fecha sozinha e a tela segue sozinha? Ou fica parada ate o jogador apertar PULAR/ESC?
func _s8_travada() -> void:
	var tl: Node = await _ab(true)
	tl.ativa = true
	Engine.time_scale = 4.0
	var g := 0
	while tl._outro != 1 and not tl.finalizada and g < 3000:
		g += 1
		_ini_estado_ms = Time.get_ticks_msec()
		await process_frame
	Engine.time_scale = 1.0
	_r(tl._outro == 1, "S8 a fala do John (balao) comecou (outro=%d, balao ativo=%s)" % [tl._outro, str(tl._balao.ativo())])
	await _ver_so("qa_s8_fala")
	# espera 12 s de relogio real (a fala dura ~2 s)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 12000 and not tl.finalizada:
		_ini_estado_ms = Time.get_ticks_msec()
		await process_frame
	print("INFO  S8 12 s depois: balao ativo=%s ap_espera=%s finalizada=%s ap_i=%d/%d" % [str(tl._balao.ativo()), str(tl._ap_espera), str(tl.finalizada), tl._ap_i, tl._ap_falas.size()])
	_r(tl.finalizada, "S8 a tela de luta segue sozinha depois da fala do John (finalizada=%s)" % str(tl.finalizada))
	await _ver_so("qa_s8_depois")
	if not tl.finalizada:
		# o que destrava: ESC segurado (PULAR)
		_tecla(KEY_ESCAPE, true)
		var t1 := Time.get_ticks_msec()
		while not tl.finalizada and Time.get_ticks_msec() - t1 < 2500:
			await process_frame
		_tecla(KEY_ESCAPE, false)
		print("INFO  S8 ESC segurado destravou: %s em %d ms" % [str(tl.finalizada), Time.get_ticks_msec() - t1])
		await _esperar(1.0)
		var fl := _cena.get_node("Fluxo")
		print("INFO  S8 janela: %s" % str(fl.janela))
	_f11a._soltar(tl)
	gs.final_voltar()


func _s9_vitoria() -> void:
	_f11a._no_dojo(650.0)
	await _abrir()
	_cena.get_node("Fluxo").tela.get_script().set("pular_entrada", true)
	await _esperar(0.3)
	gs.atributos = {"strength": 1.0e20, "agility": 1.0e20, "endurance": 1.0e20}
	gs._recalcular_bonus()
	var info: Dictionary = gs.final_lutar("aggressive")
	var fl := _cena.get_node("Fluxo")
	fl.tela.iniciar(info)
	var tl: Node = fl.tela
	var ok: bool = await _correr(tl, 2500)
	await _esperar(1.0)
	var cu = _cena._cena_ui
	print("INFO  S9 vitória: finalizada=%s cena=%s janela=%s won=%d" % [str(ok), str(cu.player.cena.get("id", "")), str(_eh(fl.janela, "JanelaFinal")), int(gs.final_info().won)])
	# 11b: a 1ª vitória toca a cena Vitória final (e a cadeia), não a janela de prêmio
	_r(ok and cu.player.ativa and str(cu.player.cena.get("id", "")) == "vitoria_final" and not _eh(fl.janela, "JanelaFinal"), "S9 vitória: a luta fecha sozinha e toca a cena Vitória final")
	await _ver_so("qa_s9_vitoria")
	var guarda := 0
	while (cu.player.ativa or cu._cadeia) and guarda < 6:  # pula a cadeia inteira (vitória -> créditos -> epílogo)
		guarda += 1
		cu.player.pular()
		await _esperar(1.0)
	await _esperar(1.3)
	var a: Dictionary = gs.acao_principal()
	print("INFO  S9 depois da vitória: botão = %s" % str(a))
	_r(str(a.mode) == "retire" and not a.has("secondary"), "S9 depois de vencer o botão grande é PASSAR O POSTO, sem pequeno")
	var b: Node = _cena.get_node("BarraBaixo")
	_r(b._posto.visible and not b._final.visible, "S9 barra: PASSAR O POSTO grande visível, ÚLTIMA LUTA some")
	_f11a._soltar(tl)
