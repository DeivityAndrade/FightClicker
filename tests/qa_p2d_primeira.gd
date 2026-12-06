extends SceneTree
## QA P2d, critério 1: AparadorLogica REAL, 1ª partida da vida, modelo de clique do QA.
## Jogador médio: vê o aparador subir, clica 0,25 s (reação) + 0,30 s (mão) depois; ponto = centro + erro normal σ 8 px (±3σ).
## Também: distraído (0,42+0,36, σ 11, 15% de lapso), afobado (clica a esmo a cada 0,15 s num aparador qualquer).
## godot --headless --path . --script res://tests/qa_p2d_primeira.gd
const N := 1000
const PASSO := 0.02


func _gauss(rng: RandomNumberGenerator, sigma: float) -> float:
	return clampf(rng.randfn(0.0, sigma), -3.0 * sigma, 3.0 * sigma)


func _jogar(mg: MinigamesData, nivel: int, primeira: bool, perfil: String, rng: RandomNumberGenerator) -> Dictionary:
	var j := AparadorLogica.new(mg.pads, nivel, rng, primeira)
	var raio := {}
	for t in mg.pads.targets:
		raio[str(t.id)] = float(t.radius_px)
	var ids: Array = []
	for t in mg.pads.targets:
		ids.append(str(t.id))
	var atraso := 0.55
	var sigma := 8.0
	var lapso := 0.0
	match perfil:
		"distraido":
			atraso = 0.78
			sigma = 11.0
			lapso = 0.15
	var clique_em := -1.0
	var primeiro_ok := -1
	var idx_visto := 0
	var t_real := 0.0
	var prox_esmo := 0.0
	var guard := 0
	while j.fase != "fim" and guard < 5000:
		guard += 1
		j.passo(PASSO)
		t_real += PASSO
		var ev := j.pegar_eventos()
		var e := j.estado()
		if perfil == "afobado":
			if e.fase == "jogando" and t_real >= prox_esmo:
				j.bater(ids[rng.randi() % ids.size()])
				prox_esmo = t_real + 0.15
			continue
		if "sobe" in ev:
			var a := atraso + (rng.randf_range(0.2, 0.5) if rng.randf() < lapso else 0.0)
			clique_em = j.tempo + a
			idx_visto = j.indice
		if clique_em >= 0.0 and j.tempo >= clique_em - 1e-9:
			clique_em = -1.0
			if e.momento == "alvo" and j.indice == idx_visto:
				var dx := _gauss(rng, sigma)
				var dy := _gauss(rng, sigma)
				var dentro := sqrt(dx * dx + dy * dy) <= float(raio[e.alvo])
				var r := j.bater(e.alvo if dentro else "")
				if idx_visto == 1:
					primeiro_ok = 1 if r != "fora" and r != "" else 0
	return {"acertos": j.acertos, "foras": j.foras, "pontos": j.pontos, "primeiro": primeiro_ok, "venceu": j.venceu(), "nota": j.nota(),
		"rodados": j.rodados, "ouros": j.ouros, "melhor": j.melhor, "perdidos": j.perdidos}


func _initialize() -> void:
	await process_frame
	var mg := MinigamesData.carregar()
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	for perfil in ["medio", "distraido", "afobado"]:
		for primeira in [true, false]:
			for nivel in [0, 2, 5]:
				var s := {"acertos": 0.0, "foras": 0.0, "pontos": 0.0, "p10": 0, "prim": 0, "venceu": 0, "nota": 0.0, "rodados": 0.0, "ouros": 0.0, "melhor": 0.0, "min": 999}
				for i in N:
					var r := _jogar(mg, nivel, primeira, perfil, rng)
					s.acertos += r.acertos
					s.foras += r.foras
					s.pontos += r.pontos
					s.nota += r.nota
					s.rodados += r.rodados
					s.ouros += r.ouros
					s.melhor += r.melhor
					s.min = mini(s.min, r.acertos)
					if r.acertos >= 10:
						s.p10 += 1
					if r.primeiro == 1:
						s.prim += 1
					if r.venceu:
						s.venceu += 1
				print("%-9s 1a_vez=%-5s nivel=%d  acertos %.1f (min %d)  >=10: %.1f%%  1o aparador: %.1f%%  foras %.1f  pontos %.1f  META %.1f%%  nota %.1f%%  rodados %.1f  ouros %.1f  melhor seq %.1f" % [
					perfil, str(primeira), nivel, s.acertos / N, s.min, 100.0 * s.p10 / N, 100.0 * s.prim / N, s.foras / N, s.pontos / N,
					100.0 * s.venceu / N, 100.0 * s.nota / N, s.rodados / N, s.ouros / N, s.melhor / N])
	quit(0)
