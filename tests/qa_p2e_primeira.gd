extends SceneTree
## QA P2e, critérios 1 e de "clicar sem olhar": MedidaLogica REAL, modelo de tempo do design §2.7.
## Perfis que olham: QA (0,25 s, sigma 0,04, sem lapso, lê finta 100%), medio, distraido. Perfis que NÃO olham: afobado (0,15 s), aleatorio (0,2-1,0 s), meio (toda vez que o ponteiro passa em 0,5).
## Confere junto: vermelho tira 1 com piso 0 (pontos nunca < 0; pts do último golpe só < 0 quando tirou), finta <= 1 na 1ª partida, DIRETO = +8 e a troca continua.
## godot --headless --path . --script res://tests/qa_p2e_primeira.gd -- [N]
var N := 1000
const PASSO := 0.02
var erros := 0


func ck(c: bool, t: String) -> void:
	if not c:
		erros += 1
		print("FAIL  " + t)


func _gauss(rng: RandomNumberGenerator, sigma: float) -> float:
	return clampf(rng.randfn(0.0, sigma), -3.0 * sigma, 3.0 * sigma)


## segundos até o ponteiro estar em c, a partir de agora, não antes de tau0 (onda triangular, velocidade atual)
func _quando(j: MedidaLogica, c: float, tau0: float) -> float:
	var v: float = j._vel()
	var u0: float = j.p if j.dir > 0 else 2.0 - j.p
	var u := u0 + v * tau0
	var x1 := fposmod(c - u, 2.0)
	var x2 := fposmod((2.0 - c) - u, 2.0)
	return tau0 + minf(x1, x2) / v


func _jogar(mg: MinigamesData, nivel: int, primeira: bool, perfil: String, rng: RandomNumberGenerator) -> Dictionary:
	var j := MedidaLogica.new(mg.medida, nivel, rng, primeira)
	var reacao := 0.25
	var sigma := 0.04
	var lapso := 0.0
	var le := 1.0
	match perfil:
		"medio":
			reacao = 0.30; sigma = 0.045; lapso = 0.05; le = 0.6
		"distraido":
			reacao = 0.45; sigma = 0.070; lapso = 0.15; le = 0.3
	var olha := perfil in ["qa", "medio", "distraido"]
	var plano := -1.0  # j.t do clique planejado
	var plano_indice := -1
	var lia_finta := false
	var primeiro_golpe := -1.0
	var aula_ok := -1
	var t_vaI := -1.0
	var proximo_clique := 0.0
	var tmp := 0.0  # tempo corrido (para afobado/aleatorio)
	var p_ant := 0.0
	var guard := 0
	var viol := 0
	while j.fase != "fim" and guard < 4000:
		guard += 1
		# ---- decide o clique deste passo (antes do passo, como no design) ----
		var e: Dictionary = j.estado()
		var clicou := false
		if olha:
			if plano >= 0.0 and j.fase == "jogando" and j.t >= plano - 1e-9:
				plano = -1.0
				clicou = true
		elif perfil == "afobado":
			if j.fase == "jogando" and tmp >= proximo_clique:
				clicou = true
				proximo_clique = tmp + 0.15
		elif perfil == "aleatorio":
			if j.fase == "jogando" and tmp >= proximo_clique:
				clicou = true
				proximo_clique = tmp + rng.randf_range(0.2, 1.0)
		elif perfil == "meio":
			if j.fase == "jogando" and (p_ant - 0.5) * (e.ponteiro - 0.5) < 0.0:
				clicou = true
		p_ant = e.ponteiro
		if clicou:
			var pts0: int = j.pontos
			var fase0: String = j.fase
			var marcas0: int = j.marcas
			var mom0: String = j.momento
			var tr0: int = j.troca
			var ev: String = j.bater()
			if ev != "":
				if primeiro_golpe < 0.0:
					primeiro_golpe = j.t
				if plano_indice == 1 and aula_ok < 0:
					aula_ok = 1 if ev in ["verde", "carregou", "direto", "jab"] else 0
				var g: Dictionary = j.ultimo_golpe
				ck(j.pontos >= 0, "pontos nunca negativos (%d)" % j.pontos)
				if ev in ["bloqueio", "fintou"]:
					var perda := mini(1, pts0)
					ck(j.pontos == pts0 - perda, "vermelho tira 1 com piso 0 (antes %d depois %d)" % [pts0, j.pontos])
					ck(int(g.pts) == -perda, "pts do ultimo_golpe = -%d (veio %d)" % [perda, int(g.pts)])
					ck(j.marcas == 0, "vermelho zera marcas")
				if ev == "direto":
					ck(marcas0 >= 3 and j.pontos == pts0 + 8, "DIRETO +8 (%d -> %d)" % [pts0, j.pontos])
					ck(j.fase == "jogando" and j.momento == "queda", "DIRETO: troca continua (fase %s)" % j.fase)
				if ev in ["verde", "carregou"]:
					ck(j.pontos == pts0 + 2, "verde +2")
				if ev == "jab":
					ck(j.pontos == pts0 + 1, "jab +1")
		# ---- passo ----
		j.passo(PASSO)
		tmp += PASSO
		var evs: Array = j.pegar_eventos()
		if olha:
			for ev2 in evs:
				if ev2 == "brecha" or ev2 == "reaparece":
					plano_indice = j.indice
					var tau0 := maxf(reacao - (j.t - j.vista_desde), 0.0)
					if j.fase != "jogando":
						tau0 = reacao  # contagem/intervalo: a reação começa quando a troca começa (o relógio de j.t só anda jogando)
					var tau := _quando(j, j.b.c, tau0)
					if rng.randf() < lapso:
						tau = _quando(j, j.b.c, tau + 0.05)
					plano = j.t + tau + _gauss(rng, sigma)
					if j.fase == "contagem" or j.fase == "intervalo":
						plano = j.t + tau + _gauss(rng, sigma)
					plano = maxf(plano, j.t + 0.02)
				elif ev2 == "finta":
					lia_finta = rng.randf() < le
					if plano >= 0.0 and lia_finta and plano - j.t >= reacao - 0.0:
						plano = -1.0  # cancela e espera o verde reaparecer
					elif plano < 0.0:
						pass
				elif ev2 == "fim_troca":
					pass
	var r := {"acertos": j.acertos(), "verdes": j.verdes, "jabs": j.jabs, "bloq": j.bloqueios, "pontos": j.pontos, "diretos": j.diretos,
		"venceu": j.venceu(), "nota": j.nota(), "fintas": j.fintas, "caiu": j.caiu_finta, "primeiro": primeiro_golpe, "aula": aula_ok,
		"perdidos": j.perdidos, "t": j.t}
	return r


func _initialize() -> void:
	await process_frame
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			N = int(a)
	var mg := MinigamesData.carregar()
	ck(not mg.medida.is_empty(), "bloco medida carregado")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260506
	var plano := [
		["qa", true, [0, 2, 5]], ["qa", false, [0, 5]], ["medio", true, [0, 5]], ["distraido", true, [0, 5]],
		["afobado", true, [0, 5]], ["aleatorio", true, [0, 5]], ["meio", true, [0, 2, 5]],
		["afobado", false, [0, 5]], ["aleatorio", false, [0, 5]], ["meio", false, [0, 5]],
	]
	for linha in plano:
		var perfil: String = linha[0]
		var primeira: bool = linha[1]
		for nivel in linha[2]:
			var s := {"ac": 0.0, "ve": 0.0, "bl": 0.0, "pt": 0.0, "di": 0.0, "venc": 0, "nota": 0.0, "min": 999, "p10": 0, "max_pt": 0, "fintas": 0.0, "maxf": 0, "g1": 0.0, "g1max": 0.0, "aula": 0, "mf": 0}
			for i in N:
				var r := _jogar(mg, nivel, primeira, perfil, rng)
				s.ac += r.acertos; s.ve += r.verdes; s.bl += r.bloq; s.pt += r.pontos; s.di += r.diretos
				s.nota += r.nota; s.min = mini(s.min, r.acertos); s.max_pt = maxi(s.max_pt, r.pontos)
				s.fintas += r.fintas; s.maxf = maxi(s.maxf, r.fintas)
				if primeira and r.fintas > 1:
					s.mf += 1
				if r.acertos >= 10:
					s.p10 += 1
				if r.venceu:
					s.venc += 1
				if r.primeiro >= 0.0:
					s.g1 += r.primeiro
					s.g1max = maxf(s.g1max, r.primeiro)
				if r.aula == 1:
					s.aula += 1
			print("%-9s 1a=%-5s nivel=%d  acertos %.1f (min %d) >=10: %.1f%%  verdes %.1f  bloq %.1f  pontos %.1f (max %d)  diretos %.2f  META %.1f%%  nota %.1f%%  fintas %.2f (max %d, >1: %d)  1o golpe %.2fs (max %.2f)  aula ok %.1f%%" % [
				perfil, str(primeira), nivel, s.ac / N, s.min, 100.0 * s.p10 / N, s.ve / N, s.bl / N, s.pt / N, s.max_pt, s.di / N,
				100.0 * s.venc / N, 100.0 * s.nota / N, s.fintas / N, s.maxf, s.mf, s.g1 / N, s.g1max, 100.0 * s.aula / N])
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
