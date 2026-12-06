extends SceneTree
## QA P2f: casos exatos do design §7 (T1, T2, C1-C3, R1-R3) + valores extremos na PegadaLogica REAL.
## godot --headless --path . --script res://tests/qa_p2f_casos.gd
var erros := 0
var mg: MinigamesData


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		erros += 1


func _seq_casos() -> Array:
	var base := [[0.80, 0.0, 1.0], [0.30, 0.5, 1.0], [0.75, 1.0, 0.0], [0.20, 0.0, 1.0], [0.60, 0.5, 1.0], [0.15, 1.0, 1.0]]
	var s: Array = []
	for i in 128:
		var b: Array = base[i % 6]
		s.append({"ut": b[0], "ud": b[1], "ux": b[2]})
	return s


func _novo(nivel: int = 0, primeira: bool = false) -> PegadaLogica:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return PegadaLogica.new(mg.pegada, nivel, rng, primeira, _seq_casos())


## roda ate o fim com uma politica Callable(j, k) -> bool (segurar); devolve {evs: {k: [eventos]}, passos}
func _rodar(j: PegadaLogica, pol: Callable, max_k: int = 5000) -> Dictionary:
	var evs := {}
	var k := 0
	while j.fase != "fim" and k < max_k:
		if j.fase == "jogando":
			j.segurar(bool(pol.call(j, k)))
		j.passo(0.02)
		var e := j.pegar_eventos()
		if not e.is_empty():
			evs[k] = e
		k += 1
	return {"evs": evs, "passos": k}


func _ks(evs: Dictionary, nome: String) -> Array:
	var r: Array = []
	for k in evs:
		if nome in evs[k]:
			r.append(k)
	return r


func _initialize() -> void:
	await process_frame
	mg = MinigamesData.carregar()
	ck(not mg.pegada.is_empty(), "bloco pegada carregado")
	# ---------- T1: nada ----------
	var j := _novo()
	var r := _rodar(j, func(_j, _k): return false)
	var rasp := _ks(r.evs, "raspou")
	print("  T1 raspou em ", rasp.slice(0, 6), " tempo em ", _ks(r.evs, "tempo"), " passos ", r.passos)
	ck(rasp.size() > 2 and rasp[0] == 142, "T1: 1o raspou no passo 142 (veio %s)" % str(rasp.slice(0, 1)))
	ck(rasp[1] - rasp[0] == 72 and rasp[2] - rasp[1] == 72, "T1: depois raspa a cada 72 passos")
	ck(_ks(r.evs, "tempo")[0] == 699, "T1: rodada 1 acaba (TEMPO) no passo 699")
	ck(r.passos == 1375, "T1: fim em 1375 passos (veio %d)" % r.passos)
	ck(j.vitorias == 0 and j.derrotas == 2, "T1: 0 a 2")
	ck(j.raspadas == 16, "T1: 16 raspadas (veio %d)" % j.raspadas)
	ck(j.pontos() == 0 and is_equal_approx(j.nota(), 0.25), "T1: 0 pontos nota 0,25")
	j = _novo()
	var k := 0
	var prim_jogando_r2 := -1
	while j.fase != "fim" and k < 3000:
		j.passo(0.02)
		if j.rodada == 2 and j.fase == "jogando" and prim_jogando_r2 < 0:
			prim_jogando_r2 = k
		k += 1
	print("  T1 rodada 2 jogando a partir do passo ", prim_jogando_r2)
	ck(prim_jogando_r2 == 773 or prim_jogando_r2 == 774, "T1: intervalo ate ~774 (veio %d)" % prim_jogando_r2)
	# ---------- T2: segura do 100 ao 129 ----------
	j = _novo()
	var amostras := {}
	for kk in 142:
		if j.fase == "jogando":
			j.segurar(kk >= 100 and kk <= 129)
		j.passo(0.02)
		if kk in [99, 100, 105, 110, 129, 130, 140]:
			amostras[kk] = [j.y, j.v, j.m, j.barra]
	var esp := {99: [0.295, 0.0, 0.45, 0.40], 100: [0.2974, 0.12, 0.45, 0.40], 105: [0.3454, 0.72, 0.45, 0.40], 110: [0.4510, 1.20, 0.45, 0.3875],
		129: [0.69, 0.0, 0.45, 0.15], 130: [0.688, -0.10, 0.45, 0.1375], 140: [0.558, -1.10, 0.45, 0.0125]}
	for kk in esp:
		var a: Array = amostras[kk]
		var e: Array = esp[kk]
		var ok := absf(a[0] - e[0]) < 6e-4 and absf(a[1] - e[1]) < 6e-3 and absf(a[2] - e[2]) < 1e-3 and absf(a[3] - e[3]) < 6e-4
		ck(ok, "T2 k%d: y %.4f v %.3f m %.3f barra %.4f (esp %s)" % [kk, a[0], a[1], a[2], a[3], str(e)])
	# ---------- C2: segura sempre ----------
	j = _novo()
	r = _rodar(j, func(_j, _k): return true)
	rasp = _ks(r.evs, "raspou")
	print("  C2 raspou ", rasp.slice(0, 3), " placar ", j.vitorias, "x", j.derrotas, " raspadas ", j.raspadas)
	ck(rasp[0] == 141, "C2: 1o raspou k141 (veio %d)" % rasp[0])
	ck(rasp[1] == 213, "C2: 2o raspou k213 (veio %d)" % rasp[1])
	# O design diz 15: vale para "apertou uma vez no passo 100 e nunca mais" (a lógica solta ao trocar de rodada). Segurar de verdade
	# (reaplicando segurar(true) quando a rodada volta, como a tela faz) dá 16.
	ck(j.vitorias == 0 and j.derrotas == 2 and j.raspadas == 16 and is_equal_approx(j.nota(), 0.25), "C2 (segurando de verdade): 0 a 2, 16 raspadas, nota 0,25 (raspadas %d)" % j.raspadas)
	var j2 := _novo()
	for kk in 1400:
		if kk == 100:
			j2.segurar(true)
		if j2.fase == "fim":
			break
		j2.passo(0.02)
	ck(j2.vitorias == 0 and j2.derrotas == 2 and j2.raspadas == 15, "C2 (apertou uma vez no 100): 15 raspadas como no design (veio %d)" % j2.raspadas)
	# ---------- C3: segura 100..111 ----------
	j = _novo()
	r = _rodar(j, func(_j, kk): return kk >= 100 and kk <= 111)
	rasp = _ks(r.evs, "raspou")
	ck(rasp[0] == 153, "C3: 1o raspou k153 (veio %d)" % rasp[0])
	ck(j.vitorias == 0 and j.derrotas == 2 and j.raspadas == 16, "C3: 0 a 2, 16 raspadas (veio %d)" % j.raspadas)
	# ---------- C1: eventos ----------
	j = _novo()
	r = _rodar(j, func(_j, _k): return false, 460)
	ck(_ks(r.evs, "raspou").slice(0, 3) == [142, 214, 286], "C1: raspou 142/214/286 (veio %s)" % str(_ks(r.evs, "raspou").slice(0, 3)))
	ck(399 in _ks(r.evs, "escapada"), "C1: escapada no k399 (veio %s)" % str(_ks(r.evs, "escapada")))
	# ---------- R1/R2/R3 ----------
	var robo := func(jj, _k): return (jj.m - (jj.y + jj.h / 2.0)) - 0.25 * jj.v > -0.02
	j = _novo(0, false)
	r = _rodar(j, robo)
	var sub := _ks(r.evs, "subiu")
	var fin := _ks(r.evs, "finalizou")
	print("  R1 subiu ", sub, " finalizou ", fin, " raspou ", _ks(r.evs, "raspou"), " t ", j.t, " dentro ", j.dentro_s)
	ck(sub.slice(0, 2) == [161, 248] and fin == [373, 758], "R1: subiu 161,248; finalizou 373 e 758")
	ck(_ks(r.evs, "raspou") == [480], "R1: raspou 480")
	ck(j.vitorias == 2 and j.derrotas == 0 and j.pontos() == 6 and j.subidas == 6 and j.raspadas == 1 and j.venceu() and is_equal_approx(j.nota(), 1.0), "R1: 2 a 0, 6 pontos, 6 subidas, 1 raspada, META, nota 1")
	ck(absf(j.t - 11.68) < 0.03 and absf(j.dentro_s - 7.98) < 0.05, "R1: t %.2f dentro %.2f (esp 11,68 / 7,98)" % [j.t, j.dentro_s])
	j = _novo(5, false)
	r = _rodar(j, robo)
	print("  R2 subiu ", _ks(r.evs, "subiu"), " finalizou ", _ks(r.evs, "finalizou"), " raspadas ", j.raspadas, " t ", j.t)
	ck(_ks(r.evs, "finalizou") == [539, 937] and j.raspadas == 0 and absf(j.t - 15.26) < 0.03, "R2: finalizou 539 e 937, 0 raspadas, t 15,26")
	j = _novo(0, true)
	r = _rodar(j, robo)
	print("  R3 subiu ", _ks(r.evs, "subiu"), " finalizou ", _ks(r.evs, "finalizou"), " t ", j.t)
	ck(_ks(r.evs, "finalizou") == [335, 652] and absf(j.t - 9.56) < 0.03, "R3: finalizou 335 e 652, t 9,56")
	# ---------- contas de apoio ----------
	ck(is_equal_approx(PegadaLogica.centro_de(mg.pegada, 0.0, -1.0), 0.10) and is_equal_approx(PegadaLogica.centro_de(mg.pegada, 1.0, -1.0), 0.90), "centro_de sem anterior 0,10 / 0,90")
	ck(is_equal_approx(PegadaLogica.centro_de(mg.pegada, 0.5, 0.45), 0.875) and is_equal_approx(PegadaLogica.centro_de(mg.pegada, 0.0, 0.45), 0.85), "centro_de (0,5; ant 0,45)=0,875; (0; ant 0,45)=0,85")
	ck(absf(PegadaLogica.centro_de(mg.pegada, 0.99, 0.45) - 0.8995) < 1e-3 and is_equal_approx(PegadaLogica.centro_de(mg.pegada, 0.5, 0.80), 0.25), "centro_de (0,99; 0,45)=0,8995; (0,5; 0,80)=0,25")
	var jn := _novo()
	for pts in [[0, 0.25], [2, 0.50], [3, 0.625], [5, 0.875], [6, 1.0]]:
		jn.melhor_rod = [pts[0], 0, 0]
		ck(is_equal_approx(jn.nota(), pts[1]), "nota(%d pontos) = %.3f" % [pts[0], pts[1]])
	# ---------- extremos ----------
	j = _novo()
	j.segurar(true)
	ck(not j.segurando, "segurar() na contagem e ignorado")
	var y0 := j.y
	j.passo(0.5)
	ck(j.fase == "contagem" and j.y == y0, "contagem: nada se move")
	j.sair()
	ck(j.fase == "fim" and j.saiu and is_equal_approx(j.nota(), 0.25) and j.pontos() == 0, "sair() na contagem: nota 0,25, saiu")
	j.segurar(true)
	j.passo(5.0)
	ck(j.fase == "fim" and not j.segurando, "depois do fim nada muda")
	for delta in [1e9, INF, NAN, -3.0, 0.0, 1e-9]:
		j = _novo()
		j.passo(delta)
		ck(true, "passo(%s) nao quebra (fase %s t %.2f)" % [str(delta), j.fase, j.t])
	j = _novo()
	j.passo(1e5)
	ck(j.fase == "fim" and j.derrotas == 2, "passo(1e5): acaba 0 a 2 sem travar")
	for nv in [99, -3]:
		j = _novo(nv)
		j.passo(1e3)
		ck(j.fase == "fim" and j.nivel >= 0 and j.nivel <= 5, "nivel %d vira %d e roda" % [nv, j.nivel])
	# 300 jogos com cliques e deltas aleatorios: invariantes
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var viol := 0
	for g in 300:
		var jr := PegadaLogica.new(mg.pegada, g % 6, rng, g % 4 == 0)
		var seg := false
		var nxt := 0.0
		var tt := 0.0
		var n := 0
		while jr.fase != "fim" and n < 4000:
			if tt >= nxt:
				seg = rng.randf() < 0.5
				nxt = tt + rng.randf_range(0.02, 1.0)
			jr.segurar(seg)
			jr.passo(rng.randf_range(0.005, 0.12))
			tt += 0.05
			n += 1
			var e := jr.estado()
			if e.faixa.y < -1e-9 or e.faixa.y > 1.0 - e.faixa.h + 1e-9 or e.barra < -1e-6 or e.barra > 1.0 + 1e-6 or e.encaixe < 0.0 or e.encaixe > 1.0:
				viol += 1
			if e.fase == "intervalo" and absf(e.faixa.y) > 1e-9:
				viol += 1
			jr.pegar_eventos()
	ck(viol == 0, "faixa em [0,1-h], barra em [0,1], encaixe em [0,1], faixa no pe no intervalo (violacoes %d)" % viol)
	# raspar: volta 1 posicao e a rodada segue; na guarda fica na guarda
	j = _novo()
	j.fase = "jogando"
	j.m_estado = "parado"
	j.m_ate = 999.0
	j.m = 0.9
	j.y = 0.0
	j.pos = 1
	j.barra = 0.005
	j.passo(0.02)
	var ev := j.pegar_eventos()
	ck("raspou" in ev and j.pos == 0 and j.momento == "raspou" and j.fase == "jogando" and j.rodada == 1 and is_equal_approx(j.barra, 0.40), "raspou na passagem: volta a guarda, rodada segue, barra 0,40")
	j.passo(0.82)
	ck(j.momento == "luta" and j.rodada == 1 and j.fase == "jogando", "depois de 0,8 s volta a luta")
	var pts_antes := j.pontos()
	j.pos = 0
	j.barra = 0.005
	j.y = 0.0
	j.m = 0.9
	j.m_estado = "parado"
	j.m_ate = 999.0
	j.passo(0.02)
	ck(j.pos == 0 and j.pegar_eventos().has("raspou") and j.pontos() == pts_antes and j.derrotas == 0, "raspou na guarda: fica na guarda, sem perder rodada nem ponto")
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
