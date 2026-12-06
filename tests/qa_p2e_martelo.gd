extends SceneTree
## QA P2e: quem martela o botão (clique a cada X s, sem olhar) em vários ritmos: pontos, META, nota. MedidaLogica real.
## godot --headless --path . --script res://tests/qa_p2e_martelo.gd -- [N]
var N := 500


func _initialize() -> void:
	await process_frame
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			N = int(a)
	var mg := MinigamesData.carregar()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	for primeira in [true, false]:
		for nivel in [0, 5]:
			for dt in [0.033, 0.066, 0.1, 0.15, 0.3, 0.6]:
				var soma := 0.0
				var meta := 0
				var maxp := 0
				var nota := 0.0
				var bl := 0.0
				for i in N:
					var j := MedidaLogica.new(mg.medida, nivel, rng, primeira)
					var prox := 0.0
					var tmp := 0.0
					var guard := 0
					while j.fase != "fim" and guard < 4000:
						guard += 1
						if j.fase == "jogando" and tmp >= prox:
							j.bater()
							prox = tmp + dt
						j.passo(0.02)
						tmp += 0.02
					soma += j.pontos
					nota += j.nota()
					bl += j.bloqueios
					maxp = maxi(maxp, j.pontos)
					if j.venceu():
						meta += 1
				print("1a=%-5s nivel=%d clique a cada %.3f s: pontos %.1f (max %d)  META %.1f%%  nota %.1f%%  bloqueios %.1f" % [str(primeira), nivel, dt, soma / N, maxp, 100.0 * meta / N, 100.0 * nota / N, bl / N])
	quit(0)
