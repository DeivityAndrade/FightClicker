extends SceneTree
## QA P2f: robos na PegadaLogica REAL (modelo do design §2.6/§2.7).
## Perfis que olham (controle com atraso): qa, bom, medio, novato, distraido.
## Perfis que NAO olham: parado (soltar sempre), segurar, afobado (7 por s), aleatorio (0,1-1,0 s), ritmo (64 ritmos fixos).
## Confere: criterio 1 (1a subida <= 3 s depois do VAI, >= 1 rodada), medio vence >= 1 rodada em >= 67%, sem-olhar nunca bate a META,
## duracao de tela <= 41 s, raspar volta 1 posicao e a rodada segue.
## godot --headless --path . --script res://tests/qa_p2f_robos.gd -- [N]
var N := 300
const PASSO := 0.02
var erros := 0
var viol_raspou := 0
var viol_tempo := 0


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		erros += 1


func _gauss(rng: RandomNumberGenerator, sigma: float) -> float:
	return clampf(rng.randfn(0.0, sigma), -3.0 * sigma, 3.0 * sigma)


## Perfis do design (tools/sim/polimento2f_sim.py, PERFIS): reac, sigma, pred, kp, toque, lapso (/s), lapso_s
const PERF := {
	"distraido": {"reac": 0.34, "sigma": 0.06, "pred": 0.3, "kp": 2.5, "toque": 0.10, "lapso": 0.35, "lapso_s": 0.45},
	"novato": {"reac": 0.30, "sigma": 0.05, "pred": 0.4, "kp": 2.8, "toque": 0.09, "lapso": 0.18, "lapso_s": 0.40},
	"medio": {"reac": 0.25, "sigma": 0.04, "pred": 0.6, "kp": 3.0, "toque": 0.08, "lapso": 0.10, "lapso_s": 0.35},
	"bom": {"reac": 0.20, "sigma": 0.03, "pred": 0.8, "kp": 3.5, "toque": 0.07, "lapso": 0.04, "lapso_s": 0.30},
	"qa": {"reac": 0.22, "sigma": 0.03, "pred": 0.7, "kp": 3.2, "toque": 0.08, "lapso": 0.0, "lapso_s": 0.0},
}


## devolve dict com resultados. ritmo = [apertado, solto] para perfil "ritmo" (começa apertado no VAI)
func _jogar(mg: MinigamesData, nivel: int, primeira: bool, perfil: String, rng: RandomNumberGenerator, ritmo: Array = []) -> Dictionary:
	var j := PegadaLogica.new(mg.pegada, nivel, rng, primeira)
	var olha := PERF.has(perfil)
	var P: Dictionary = PERF.get(perfil, {})
	var hist: Array = []  # [m, centro, v] por passo de jogo
	var ruido := 0.0
	var ruido_ate := -1.0
	var prox_troca := 0.0
	var lapso_ate := -1.0
	var ciclo0 := -1.0
	var n := 0
	var vai_n := -1
	var prim_sub := -1
	var raspou_antes_sub := false
	var viu_sub := false
	var guard := 0
	while j.fase != "fim" and guard < 4000:
		guard += 1
		if j.fase == "jogando":
			if vai_n < 0:
				vai_n = n
			if olha:
				hist.append([j.m, j.y + j.h / 2.0, j.v])
				if j.t < lapso_ate:
					pass
				elif float(P.lapso) > 0.0 and rng.randf() < float(P.lapso) * PASSO:
					lapso_ate = j.t + float(P.lapso_s)
				elif j.t >= prox_troca - 1e-9:
					var k := int(float(P.reac) / PASSO + 0.4999)  # round() do Python (meio-par): 0,25/0,02 = 12,5 -> 12
					var i := maxi(0, hist.size() - 1 - k)
					var i2 := maxi(0, i - 5)
					var vm: float = (hist[i][0] - hist[i2][0]) / (PASSO * maxi(1, i - i2))
					if j.t >= ruido_ate:
						ruido = _gauss(rng, float(P.sigma)) if float(P.sigma) > 0.0 else 0.0
						ruido_ate = j.t + 0.25
					var alvo: float = hist[i][0] + float(P.pred) * vm * float(P.reac) + ruido
					var kc := maxi(0, hist.size() - 1 - k / 2)
					var c2: float = hist[kc][1]
					var v2: float = hist[kc][2]
					var vdes: float = float(P.pred) * vm + float(P.kp) * (alvo - c2)
					var quer := v2 < vdes
					if quer != j.segurando:
						j.segurar(quer)
						prox_troca = j.t + float(P.toque)
			else:
				match perfil:
					"segurar":
						j.segurar(true)
					"parado":
						pass
					"afobado", "ritmo":
						var a := 0.07 if perfil == "afobado" else float(ritmo[0])
						var b := 0.08 if perfil == "afobado" else float(ritmo[1])
						if ciclo0 < 0.0:
							ciclo0 = j.t
						j.segurar(fposmod(j.t - ciclo0, a + b) < a - 1e-9)
					"aleatorio":
						if j.t >= prox_troca - 1e-9:
							j.segurar(not j.segurando)
							prox_troca = j.t + rng.randf_range(0.1, 1.0)
		else:
			hist = []
			if j.fase == "intervalo":
				ciclo0 = -1.0
		var pos0 := j.pos
		var rod0 := j.rodada
		j.passo(PASSO)
		n += 1
		var evs: Array = j.pegar_eventos()
		if "subiu" in evs or "finalizou" in evs:
			if not viu_sub:
				viu_sub = true
				prim_sub = n - vai_n
		if "raspou" in evs:
			if not viu_sub:
				raspou_antes_sub = true
			var ok := j.pos == maxi(0, pos0 - 1) and j.momento == "raspou" and j.fase == "jogando" and j.rodada == rod0 and is_equal_approx(j.barra, 0.40)
			if not ok:
				viol_raspou += 1
	var dur := n * PASSO
	if dur > 41.0 + 0.05:
		viol_tempo += 1
	var rod_v := j.vitorias
	return {"rod": rod_v, "venceu": j.venceu(), "raspadas": j.raspadas, "pontos": j.pontos(), "nota": j.nota(), "dur": dur,
		"prim_sub": float(prim_sub) * PASSO if prim_sub >= 0 else -1.0, "aula": viu_sub and not raspou_antes_sub, "vence1": rod_v >= 1}


func _linha(mg: MinigamesData, nivel: int, primeira: bool, perfil: String, rng: RandomNumberGenerator, n: int, ritmo: Array = []) -> Dictionary:
	var s := {"rod": 0.0, "v1": 0, "meta": 0, "rasp": 0.0, "pts": 0.0, "nota": 0.0, "dur": 0.0, "dmax": 0.0, "g1": 0.0, "g1max": 0.0, "g1n": 0, "aula": 0, "maxrod": 0, "g1_ok3": 0}
	for i in n:
		var r := _jogar(mg, nivel, primeira, perfil, rng, ritmo)
		s.rod += r.rod
		s.v1 += 1 if r.vence1 else 0
		s.meta += 1 if r.venceu else 0
		s.rasp += r.raspadas
		s.pts += r.pontos
		s.nota += r.nota
		s.dur += r.dur
		s.dmax = maxf(s.dmax, r.dur)
		s.maxrod = maxi(s.maxrod, r.rod)
		if r.prim_sub >= 0.0:
			s.g1 += r.prim_sub
			s.g1max = maxf(s.g1max, r.prim_sub)
			s.g1n += 1
			if r.prim_sub <= 3.0:
				s.g1_ok3 += 1
		if r.aula:
			s.aula += 1
	s.n = n
	return s


func _print(perfil: String, primeira: bool, nivel: int, s: Dictionary) -> void:
	var n: int = s.n
	print("%-9s 1a=%-5s nivel=%d  rodadas %.2f (max %d)  vence>=1 %.1f%%  META %.1f%%  raspadas %.1f  pontos %.1f  nota %.0f%%  dur %.1fs (max %.1f)  1a subida %.2fs (max %.2f)  aula %.0f%%  1a<=3s %.0f%%" % [
		perfil, str(primeira), nivel, s.rod / n, s.maxrod, 100.0 * s.v1 / n, 100.0 * s.meta / n, s.rasp / n, s.pts / n, 100.0 * s.nota / n,
		s.dur / n, s.dmax, s.g1 / maxf(s.g1n, 1), s.g1max, 100.0 * s.aula / n, 100.0 * s.g1_ok3 / n])


func _initialize() -> void:
	await process_frame
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			N = int(a)
	var mg := MinigamesData.carregar()
	ck(not mg.pegada.is_empty(), "bloco pegada carregado")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261206
	# 1) quem olha
	var res := {}
	for linha in [["qa", true, [0, 2, 5]], ["qa", false, [0, 5]], ["bom", false, [0, 5]], ["medio", true, [0, 5]], ["medio", false, [0, 1, 2, 3, 4, 5]],
			["novato", false, [0, 5]], ["distraido", false, [0, 5]]]:
		for nivel in linha[2]:
			var s := _linha(mg, nivel, linha[1], linha[0], rng, N)
			res["%s_%s_%d" % [linha[0], str(linha[1]), nivel]] = s
			_print(linha[0], linha[1], nivel, s)
	# 2) quem nao olha
	var sem_meta := true
	var sem_rodada_fixa := true
	for perfil in ["parado", "segurar", "afobado", "aleatorio"]:
		for pr in [false, true]:
			for nivel in [0, 2, 5]:
				var s := _linha(mg, nivel, pr, perfil, rng, maxi(N, 200))
				_print(perfil, pr, nivel, s)
				if s.meta > 0:
					sem_meta = false
				if s.v1 > 0:
					sem_rodada_fixa = false
				res["%s_%s_%d" % [perfil, str(pr), nivel]] = s
	ck(sem_meta, "parado/segurar/afobado/aleatorio: ZERO partidas vencidas (META) em todos os niveis")
	print("  (rodada isolada em sem-olhar: %s)" % ("0 em todos" if sem_rodada_fixa else "alguma ocorreu, ver linhas acima"))
	# 3) ritmo fixo: 8 x 8 ritmos
	var tot := {0: [0, 0, 0, 0], 2: [0, 0, 0, 0], 5: [0, 0, 0, 0]}
	var pior := {0: 0.0, 2: 0.0, 5: 0.0}
	var meta_ritmo := 0
	var maxrod_ritmo := 0
	var per_ritmo := maxi(N / 3, 40)
	for nivel in [0, 2, 5]:
		for a in 8:
			for b in 8:
				var rit := [0.08 + a * 0.1029, 0.08 + b * 0.1029]
				var s := _linha(mg, nivel, false, "ritmo", rng, per_ritmo, rit)
				tot[nivel][0] += s.n
				tot[nivel][1] += s.v1
				tot[nivel][2] += s.rod
				meta_ritmo += s.meta
				maxrod_ritmo = maxi(maxrod_ritmo, s.maxrod)
				pior[nivel] = maxf(pior[nivel], 100.0 * s.v1 / s.n)
		print("ritmo fixo nivel %d: %d partidas, vence>=1 %.2f%%, pior ritmo %.1f%%" % [nivel, tot[nivel][0], 100.0 * tot[nivel][1] / tot[nivel][0], pior[nivel]])
	ck(meta_ritmo == 0, "ritmo fixo: ZERO partidas vencidas (META); max rodadas numa partida = %d" % maxrod_ritmo)
	# 4) criterios
	var r_qa0: Dictionary = res["qa_true_0"]
	var r_qa5: Dictionary = res["qa_true_5"]
	for r in [r_qa0, r_qa5]:
		ck(100.0 * r.v1 / r.n >= 95.0, "criterio 1: robo QA 1a partida vence >= 1 rodada em %.1f%% (>= 95%%)" % (100.0 * r.v1 / r.n))
		ck(100.0 * r.g1_ok3 / r.n >= 95.0, "criterio 1: 1a subida <= 3 s depois do VAI em %.1f%% (>= 95%%)" % (100.0 * r.g1_ok3 / r.n))
		ck(100.0 * r.aula / r.n >= 95.0, "aula: 1a posicao sem raspar em %.1f%%" % (100.0 * r.aula / r.n))
	for nivel in 6:
		var rm: Dictionary = res["medio_false_%d" % nivel]
		ck(100.0 * rm.v1 / rm.n >= 67.0, "medio (partidas seguintes) nivel %d vence >= 1 rodada em %.1f%% (>= 67%%)" % [nivel, 100.0 * rm.v1 / rm.n])
	for nivel in [0, 5]:
		var rm: Dictionary = res["medio_true_%d" % nivel]
		ck(100.0 * rm.v1 / rm.n >= 67.0, "medio (1a partida) nivel %d vence >= 1 rodada em %.1f%%" % [nivel, 100.0 * rm.v1 / rm.n])
	ck(viol_tempo == 0, "duracao de tela <= 41 s em todas as partidas (violacoes %d)" % viol_tempo)
	ck(viol_raspou == 0, "raspou: volta 1 posicao, rodada segue, barra 0,40, momento raspou (violacoes %d)" % viol_raspou)
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
