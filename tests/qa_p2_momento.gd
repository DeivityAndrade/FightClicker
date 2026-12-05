extends "res://tools/ui/ui_audit.gd"
## QA P2b: mede, quadro a quadro, onde ficam o Acougueiro e o jogador no MOMENTO (luz apaga), e o que o pulo (clique/ESC) faz.
## Janela no 2o monitor, APPDATA de teste:
##   godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --audio-driver Dummy --script res://tests/qa_p2_momento.gd -- --saida <pasta>
## Cenarios: A = sem pular (amostra a cada quadro de tela); B = pular antes do quadro 1 (+0.10 s); C = pular depois do quadro 1 (+0.5 s).


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--saida" and i + 1 < args.size():
			saida = args[i + 1]
	DirAccess.make_dir_recursive_absolute(saida)
	gs = root.get_node("GameState")
	await process_frame
	var f8b4 = _f8b4
	var b = f8b4._b()
	for cen in ["A", "B", "C"]:
		f8b4._montar(f8b4._dois())
		f8b4._cv().teste_ganhou = 1
		f8b4._cv().teste_ligado = 1
		f8b4._dv().limpar()
		var tl = await f8b4._lutar("qa_momento_" + cen, f8b4.FORCA)
		var base1: Vector2 = tl._l[1].base
		var base0: Vector2 = tl._l[0].base
		print("== cenario %s: bases antes: ele %s, jogador %s; closer_px=%s" % [cen, str(base1), str(base0), str(f8b4._ut().sprite(tl._nome(1, "transform")).get("closer_px", -1))])
		tl._clique_geral()  # pula a entrada
		for _k in 400:
			if tl._mm_ativo:
				break
			await process_frame
		var t0 := Time.get_ticks_msec()
		var pulou := false
		var quadro_prev := -1
		var n := 0
		while tl._mm_ativo or n < 12:
			var t := (Time.get_ticks_msec() - t0) / 1000.0
			if not tl._mm_ativo:
				n += 1
			var fr := int(tl._mm_ov.frame) if tl._mm_ov != null else -1
			var ele_vis: bool = (tl._l[1].spr as Node2D).visible
			var linha := "t=%.2f q=%d ov=%s ele_spr=%s(%s) jog_spr=%s | base ele %s jog %s | veu=%s" % [t, fr,
				str(tl._mm_ov.position) if tl._mm_ov != null else "-", str((tl._l[1].spr as Node2D).position), "vis" if ele_vis else "oculto",
				str((tl._l[0].spr as Node2D).position), str(tl._l[1].base), str(tl._l[0].base), "%.2f" % (tl._mm_veu.color.a if tl._mm_veu != null else -1.0)]
			if cen == "A" or fr != quadro_prev or not tl._mm_ativo:
				print(linha)
			if cen == "A" and fr != quadro_prev and fr >= 0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/mm_A_q%d.png" % [saida, fr])
			quadro_prev = fr
			if cen == "B" and not pulou and t >= 0.10:
				print(">> CLIQUE (antes do quadro 1) t=%.2f q=%d" % [t, fr])
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/mm_B_antes.png" % saida)
				tl._clique_geral()
				pulou = true
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/mm_B_depois.png" % saida)
			if cen == "C" and not pulou and t >= 0.50:
				print(">> CLIQUE (depois do quadro 1) t=%.2f q=%d" % [t, fr])
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/mm_C_antes.png" % saida)
				tl._clique_geral()
				pulou = true
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/mm_C_depois.png" % saida)
			await process_frame
		await au_esperar(0.8)
		var e1: Vector2 = tl._l[1].base
		var e0: Vector2 = tl._l[0].base
		var es1: Vector2 = (tl._l[1].spr as Node2D).position
		var es0: Vector2 = (tl._l[0].spr as Node2D).position
		print("-- FIM cenario %s: ele base %s spr %s | jogador base %s spr %s | distancia %s -> %s | ele visivel=%s ov=%s veu=%s" % [cen, str(e1), str(es1), str(e0), str(es0),
			str(base1.x - base0.x), str(e1.x - e0.x), str((tl._l[1].spr as Node2D).visible), str(tl._mm_ov), str(tl._mm_veu)])
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/mm_%s_fim.png" % [saida, cen])
		f8b4._fim()
	quit(0)


func au_esperar(seg: float) -> void:
	await _esperar(seg)
