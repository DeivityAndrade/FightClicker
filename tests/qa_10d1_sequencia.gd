extends "res://tools/ui/ui_audit.gd"
## QA 10d1: captura a luta do urso EM MOVIMENTO (quadros em sequencia) e escreve um log de poses e avisos por quadro.
## Uso: Godot --position 1950,40 --max-fps 30 --path . --resolution 1280x720 --script res://tests/qa_10d1_sequencia.gd -- --saida <dir> --seed 5 --tatica defensive --forca 1.0 [--passo 0.4] [--plano_b] [--ate 20]
## Nao e teste automatico (nao comeca com test_): so serve ao QA.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seed_ := 5
	var tat := "defensive"
	var forca := 1.0
	var passo := 0.4
	var ate := 30.0
	var arte := "boxing"
	var skip_entrada := true
	var passiva := 1
	var i := 0
	while i < args.size():
		match args[i]:
			"--saida":
				saida = args[i + 1]
				i += 1
			"--seed":
				seed_ = int(args[i + 1])
				i += 1
			"--tatica":
				tat = args[i + 1]
				i += 1
			"--forca":
				forca = float(args[i + 1])
				i += 1
			"--passo":
				passo = float(args[i + 1])
				i += 1
			"--ate":
				ate = float(args[i + 1])
				i += 1
			"--arte":
				arte = args[i + 1]
				i += 1
			"--passiva":
				passiva = int(args[i + 1])
				i += 1
			"--entrada":
				skip_entrada = false
		i += 1
	DirAccess.make_dir_recursive_absolute(saida)
	gs = root.get_node("GameState")
	await process_frame
	pedidos = []
	_f10d1._preparar(arte, passiva)
	_f10d1._forte(3.0e12 * forca)
	var info: Dictionary = _f10d1._lutar(seed_, tat)
	var tl = await _f10d1._iniciar(info, skip_entrada)
	print("QA luta: win=%s t_end=%.2f stands=%s" % [info.result.win, float(info.result.get("t_end", -1.0)), str(info.bear.get("stands", []))])
	print("QA paws=%s moves=%s" % [str(info.bear.get("paws", [])), str(info.bear.get("moves", []))])
	Engine.time_scale = 0.3
	tl.ativa = true
	var n := 0
	var prox := -1.0
	var log_ := FileAccess.open(saida.path_join("log.txt"), FileAccess.WRITE)
	var fim_visto := 0.0
	while not tl.finalizada and tl.ativa and tl._clock < ate:
		if tl._clock >= prox:
			await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.save_png(saida.path_join("q%03d.png" % n))
			var avisos: PackedStringArray = []
			for nd in tl.find_children("*", "Control", true, false):
				if nd.name.begins_with("Aviso") and nd.is_visible_in_tree():
					avisos.append(nd.name)
			var pose := ""
			if tl._l.size() > 1 and tl._l[1].spr != null:
				pose = str(tl._l[1].spr.nome_sprite)
			var pj := str(tl._l[0].spr.nome_sprite) if tl._l[0].spr != null else ""
			log_.store_line("q%03d clock=%.2f urso=%s fase=%s disc=%s avisos=%s" % [n, tl._clock, pose, str(tl._ur.fase) if tl._ur != null else "-", pj, ",".join(avisos)])
			n += 1
			prox = tl._clock + passo
		await process_frame
	# resto do fim
	Engine.time_scale = 0.3
	for k in range(6):
		await _esperar(0.35)
		await RenderingServer.frame_post_draw
		var img2 := root.get_texture().get_image()
		img2.save_png(saida.path_join("q%03d.png" % n))
		log_.store_line("q%03d fim finalizada=%s" % [n, str(tl.finalizada)])
		n += 1
	log_.close()
	Engine.time_scale = 1.0
	print("QA quadros: %d" % n)
	quit(0)
