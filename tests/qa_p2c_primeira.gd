extends SceneTree
## QA P2c, critério 1: a 1ª tábua da 1ª vez, com o DemoLogica de verdade, para "jogadores médios".
## Reação 0,25 s; erro de +-0,08 na barra (uniforme). Três jeitos de mirar (o jogador só leu a frase):
##   A) mira no CENTRO da faixa e solta 0,25 s depois de ver o ponteiro chegar lá (atraso puro, sem antecipar)
##   B) solta 0,25 s depois de o ponteiro ENTRAR no verde ("solte na faixa")
##   C) antecipa a reação e mira no centro (compensa os 0,25 s)  [o robô do Designer]
## godot --headless --path . --script res://tests/qa_p2c_primeira.gd
const N := 20000


func _initialize() -> void:
	await process_frame
	var mg := MinigamesData.carregar()
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for primeira in [true, false]:
		var res := {"A": 0, "B": 0, "C": 0, "tarde_A": 0, "cedo_A": 0}
		for i in N:
			for modo in ["A", "B", "C"]:
				var j := DemoLogica.new(mg.demo, 0, rng, primeira)
				var e: Dictionary = j.estado()
				var z0: float = e.z0
				var z1: float = e.z1
				var fill: float = e.fill
				var lead := 0.25 / fill
				var alvo: float
				match modo:
					"A":
						alvo = (z0 + z1) / 2.0 + lead
					"B":
						alvo = z0 + lead
					_:
						alvo = (z0 + z1) / 2.0
				alvo += rng.randf_range(-0.08, 0.08)
				# contagem e começo
				for k in 120:
					j.passo(0.02)
				j.apertar()
				var guard := 0
				while j.p < alvo and j.fase != "fim" and guard < 5000:
					j.passo(0.02)
					guard += 1
					if j.estado().estado != "carregando":
						break
				j.soltar()
				var ev := j.pegar_eventos()
				if "acerto" in ev:
					res[modo] += 1
				elif modo == "A":
					if "tarde" in ev:
						res["tarde_A"] += 1
					else:
						res["cedo_A"] += 1
		print("1a vez=%s  1a tabua  z=[%.2f,%.2f] fill=%.4f s | A (atraso puro, mira no centro): %.1f%% (tarde %.1f%%, cedo %.1f%%) | B (solta ao ENTRAR no verde + 0,25 s): %.1f%% | C (compensa a reacao): %.1f%%" % [
			str(primeira), 0.55, 0.85, 1.95 * (1.25 if primeira else 1.0), 100.0 * res.A / N, 100.0 * res.tarde_A / N, 100.0 * res.cedo_A / N,
			100.0 * res.B / N, 100.0 * res.C / N])
	quit(0)
