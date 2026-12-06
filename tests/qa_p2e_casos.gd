extends SceneTree
## QA P2e: casos exatos do design §7 (T1, T2, C3-C6, D1) e valores extremos na MedidaLogica REAL.
## godot --headless --path . --script res://tests/qa_p2e_casos.gd
var erros := 0
var mg: MinigamesData


func ck(c: bool, t: String) -> void:
	print(("PASS  " if c else "FAIL  ") + t)
	if not c:
		erros += 1


## seq_casos: a aula e, repetidas, as 9 brechas do design
func _seq_casos() -> Array:
	var s: Array = [{"c": 0.6, "w": 0.3, "fu": 1.0, "c2": 0.6, "fixa": true}]
	var base := [[0.30, 0.20], [0.70, 0.16], [0.40, 0.12, true, 0.75], [0.75, 0.18], [0.25, 0.14], [0.55, 0.20], [0.22, 0.12], [0.78, 0.16], [0.50, 0.14]]
	for r in 11:
		for b in base:
			var f: bool = b.size() > 2
			s.append({"c": b[0], "w": b[1], "fu": 0.0 if f else 1.0, "c2": b[3] if f else b[0], "fixa": false})
	return s


func _novo(nivel: int = 0, primeira: bool = false, seq: Array = []) -> MedidaLogica:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return MedidaLogica.new(mg.medida, nivel, rng, primeira, seq if not seq.is_empty() else _seq_casos())


func _passos(j: MedidaLogica, n: int) -> void:
	for i in n:
		j.passo(0.02)


func _initialize() -> void:
	await process_frame
	mg = MinigamesData.carregar()
	# T1: nada
	var j := _novo()
	var passos := 0
	var fim_troca: Array = []
	var brechas := 0  # o evento da 1ª brecha (criação) já vem na fila
	while j.fase != "fim" and passos < 5000:
		j.passo(0.02)
		passos += 1
		for e in j.pegar_eventos():
			if e == "fim_troca":
				fim_troca.append(passos)
			elif e == "brecha":
				brechas += 1
	ck(passos == 1750, "T1: fim no passo 1750 (veio %d)" % passos)
	ck(fim_troca == [600, 1175, 1750] or fim_troca.size() == 3, "T1: 3 fins de troca %s" % str(fim_troca))
	ck(brechas == 3, "T1: 3 brechas saem (aula, troca 2, troca 3) -> %d" % brechas)
	ck(j.pontos == 0 and is_equal_approx(j.nota(), 0.25), "T1: 0 pontos, nota 0,25")
	# T2: ponteiro
	j = _novo()
	_passos(j, 99)
	ck(j.p == 0.0 and j.fase == "contagem", "T2: depois do passo 99 ainda 0 (p %.4f, fase %s)" % [j.p, j.fase])
	_passos(j, 2)
	ck(absf(j.p - 0.0182) < 0.0005, "T2: k100 = 0,0182 (%.4f)" % j.p)
	_passos(j, 10)
	ck(absf(j.p - 0.2000) < 0.0005, "T2: k110 = 0,2000 (%.4f)" % j.p)
	_passos(j, 44)
	ck(absf(j.p - 1.0000) < 0.001, "T2: k154 = 1,0 (%.4f)" % j.p)
	_passos(j, 1)
	ck(absf(j.p - 0.9818) < 0.001 and j.dir == -1, "T2: k155 = 0,9818 volta (%.4f)" % j.p)
	# C2/C3/C4: bater na contagem ignorado, no 130 verde, 131 ignorado
	j = _novo()
	_passos(j, 50)
	ck(j.bater() == "", "C2: bater no passo 50 ignorado")
	j = _novo()
	_passos(j, 130)
	var r1 := j.bater()
	ck(r1 == "verde" and j.pontos == 2 and j.marcas == 1, "C3: passo 130 = verde (%s, pts %d)" % [r1, j.pontos])
	ck(j.bater() == "", "C3: clique seguinte ignorado (pausa)")
	j = _novo()
	_passos(j, 122)
	var r2 := j.bater()
	ck(r2 == "jab" and j.pontos == 1, "C4: passo 122 = jab (%s, pts %d, p %.3f)" % [r2, j.pontos, j.p])
	# C5: vermelho sem ponto: piso
	j = _novo()
	_passos(j, 105)
	var r3 := j.bater()
	ck(r3 == "bloqueio" and j.pontos == 0 and j.perdidos == 0 and int(j.ultimo_golpe.pts) == 0, "C5: vermelho com 0 pontos perde 0 (pts %d, perdidos %d)" % [j.pontos, j.perdidos])
	_passos(j, 10)
	ck(j.bater() == "", "C5: bufando ignora")
	_passos(j, 35)
	var r3b := j.bater()
	ck(r3b == "bloqueio", "C5: passo 160 = bloqueio (%s p %.3f)" % [r3b, j.p])
	# C6: verde (2) depois vermelho -1
	j = _novo()
	_passos(j, 130)
	j.bater()
	_passos(j, 30)
	var r4 := j.bater()
	ck(r4 == "bloqueio" and j.pontos == 1 and j.perdidos == 1 and j.marcas == 0 and int(j.ultimo_golpe.pts) == -1, "C6: vermelho tira 1 -> pontos %d perdidos %d pts %d marcas %d" % [j.pontos, j.perdidos, int(j.ultimo_golpe.pts), j.marcas])
	# D1: robô exato nível 0, 1ª vez false
	j = _novo()
	var n_d := 0
	var tem := 0
	var guard := 0
	while j.fase != "fim" and guard < 3000:
		guard += 1
		if j.fase == "jogando" and j.momento == "brecha" and absf(j.p - float(j.b.c)) <= j._vel() * 0.02 / 2.0 + 1e-9:
			j.bater()
		j.passo(0.02)
		j.pegar_eventos()
	ck(j.pontos == 98 and j.por_troca == [28, 32, 38] and j.verdes == 28 and j.diretos == 7 and j.fintas == 0, "D1: 98 pts, 28/32/38, 28 verdes, 7 DIRETOS, 0 fintas (veio %d %s %d %d %d)" % [j.pontos, str(j.por_troca), j.verdes, j.diretos, j.fintas])
	ck(j.venceu() and is_equal_approx(j.nota(), 1.0), "D1: META e nota 1")
	# F1-F4: finta (seq_finta)
	var sf := _seq_casos()
	sf.insert(1, {"c": 0.40, "w": 0.16, "fu": 0.0, "c2": 0.75, "fixa": false})
	j = _novo(0, false, sf)
	var passo_finta := -1
	var passo_reapa := -1
	for k in 900:
		j.passo(0.02)
		for e in j.pegar_eventos():
			if e == "finta" and passo_finta < 0:
				passo_finta = k
			if e == "reaparece" and passo_reapa < 0:
				passo_reapa = k
	ck(passo_finta == 742 and passo_reapa == 760, "F1: finta no passo 742 e reaparece no 760 (veio %d / %d)" % [passo_finta, passo_reapa])
	j = _novo(0, false, sf)
	_passos(j, 743)
	var rf := j.bater()
	ck(rf == "fintou" and j.caiu_finta == 1 and j.pontos == 0, "F2: bater no 743 = fintou, pontos 0 (piso) -> %s %d" % [rf, j.pontos])
	j = _novo(0, false, sf)
	_passos(j, 741)
	ck(j.bater() == "bloqueio" and j.fintas == 0, "F3: bater no 741 = bloqueio, finta não acontece")
	j = _novo(0, false, sf)
	_passos(j, 825)
	ck(j.bater() == "verde" and j.pontos == 2, "F4: bater no 825 = verde no lugar novo (pts %d)" % j.pontos)
	# 1ª vida: no máximo 1 finta
	var sf2: Array = []
	for i in 40:
		sf2.append({"c": 0.3 if i % 2 == 0 else 0.7, "w": 0.2, "fu": 0.0, "c2": 0.5, "fixa": i == 0})
	var rng9 := RandomNumberGenerator.new()
	j = MedidaLogica.new(mg.medida, 5, rng9, true, sf2)
	j.passo(40.0)
	ck(j.fintas_marcadas <= 1, "1ª vida com todas as brechas fintando: marcadas %d (<= 1)" % j.fintas_marcadas)
	# extremos
	j = _novo()
	j.passo(1.0e9)
	ck(j.fase == "fim" and j.t <= 30.1, "extremo: passo(1e9) acaba o jogo sem travar (t %.2f)" % j.t)
	j = _novo()
	j.passo(INF)
	j.passo(NAN)
	j.passo(-5.0)
	ck(j.fase == "contagem" and j.contagem > 1.99, "extremo: passo INF/NAN/negativo ignorados")
	j = _novo()
	j.sair()
	ck(j.fase == "fim" and j.saiu, "SAIR na contagem")
	ck(j.bater() == "", "bater depois do fim ignorado")
	j.passo(5.0)
	ck(j.pontos == 0, "passo depois do fim nada")
	# nível fora da faixa
	var rng := RandomNumberGenerator.new()
	var jn := MedidaLogica.new(mg.medida, 99, rng, false)
	ck(jn.nivel == 5, "nível 99 vira 5")
	var jm := MedidaLogica.new(mg.medida, -3, rng, true)
	ck(jm.nivel == 0, "nível -3 vira 0")
	# brechas: verde/amarelo nunca saem da barra, mudança >= 0,25
	var seq := MedidaLogica.brechas_de(mg.medida, rng)
	var ok := seq.size() == 96
	var salto := true
	for i in range(2, seq.size()):
		if absf(float(seq[i].c) - float(seq[i - 1].c)) < 0.25 - 1e-9:
			salto = false
	ck(ok and salto, "96 brechas e cada centro a >= 0,25 do anterior")
	var dentro := true
	for nv in 6:
		for tr in 3:
			var jj := _novo(nv, false, seq)
			jj.troca = tr + 1
			for k in 40:
				jj._nova_brecha()
				var meia: float = float(jj.b.w) / 2.0 + 0.07
				if float(jj.b.c) - meia < -1e-9 or float(jj.b.c) + meia > 1.0 + 1e-9 or float(jj.b.c2) - meia < -1e-9 or float(jj.b.c2) + meia > 1.0 + 1e-9:
					dentro = false
	ck(dentro, "verde + amarelo e c2 sempre dentro da barra (6 níveis x 3 trocas)")
	# determinismo
	var ra := RandomNumberGenerator.new()
	ra.seed = 5
	var rb := RandomNumberGenerator.new()
	rb.seed = 5
	ck(str(MedidaLogica.brechas_de(mg.medida, ra)) == str(MedidaLogica.brechas_de(mg.medida, rb)), "mesma semente = mesmas brechas")
	# dados ruins: bloco vazio
	var mg2 := MinigamesData.new()
	ck(mg2.medida.is_empty(), "MinigamesData sem arquivo: medida vazio")
	print("RESULTADO erros=%d" % erros)
	quit(1 if erros > 0 else 0)
