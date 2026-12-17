extends "res://tools/ui/ui_audit.gd"
## QA 11b: toca a cadeia em TEMPO REAL (sem avancar manual) e captura em instantes fixos: V5 (balao), V6 (lampada), V7 (foto na garagem e balao), V8 (papel).
## Uso: godot --path . --position 1950,40 --max-fps 30 --resolution 1280x720 --script res://tests/qa_11b_real.gd -- --estados f11b_botao_destaque --saida <pasta>

func _rodar() -> void:
	_f11b._pos_vitoria(1, "ko", false)
	await _abrir()
	var cu = _cena._cena_ui
	var t0 := Time.get_ticks_msec()
	var marcos := [[2.5, "v2"], [4.5, "v3"], [7.0, "v4"], [10.2, "v5"], [12.0, "v6a"], [13.1, "v6b"], [13.9, "v7_a"], [15.0, "v7_b"], [16.1, "v7_c"], [17.2, "v8_a"], [18.4, "v8_b"]]
	var i := 0
	var t_ini := -1.0
	while i < marcos.size():
		await process_frame
		_ini_estado_ms = Time.get_ticks_msec()
		if t_ini < 0.0:
			if cu.player.ativa and str(cu.player.cena.get("id", "")) == "vitoria_final":
				t_ini = Time.get_ticks_msec() / 1000.0
			continue
		var t := Time.get_ticks_msec() / 1000.0 - t_ini
		if t >= float(marcos[i][0]):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(saida.path_join("real_%s.png" % marcos[i][1]))
			print("INFO  captura %s em t=%.2f (cena t=%.2f) balao=%s" % [marcos[i][1], t, float(cu.player._t), str(cu.balao.ativo())])
			i += 1
	_marcar_feito("qa_11b_real")
