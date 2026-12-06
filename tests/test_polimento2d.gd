extends "res://tests/test_base.gd"
## Polimento 2d: Aparador (Muay Thai) e as vagas do sorteio dos convites.
## Referência: docs/fases/polimento2d-design.md §7 (casos A1-A5, B1-B5, P1-P14) e tools/sim/polimento2d_sim.py (`casos`).
## Tudo em pastas de user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const PASSO := 0.02

var mg: MinigamesData
var _seq: Array = []


func rodar_testes() -> void:
	mg = MinigamesData.carregar()
	# seq do design §7: [chest, high, low, mid, low*, high, low, chest, low, mid] x 10
	var base := [["chest", false], ["high", false], ["low", false], ["mid", false], ["low", true], ["high", false], ["low", false],
		["chest", false], ["low", false], ["mid", false]]
	for i in 10:
		for b in base:
			_seq.append({"target": b[0], "gold": b[1]})
	_teste_dados()
	_teste_tempo()
	_teste_pontos()
	_teste_sequencia()
	_teste_estado_e_eventos()
	_teste_sorteio_puro()
	_teste_identidade_com_a_main()
	_teste_elegibilidade_e_convites()
	_teste_premio()
	_teste_save()


# ---------------- ajuda ----------------
func _novo(nome: String, arte: String = "", garagem_salva: bool = true) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.dados.crit_chance = 0.0
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	if arte != "":
		gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
		gs.escolher_arte(arte)
	if garagem_salva:
		gs._gravar_marco("garage_saved", {}, false)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func _ap(nivel: int = 0, primeira: bool = false) -> AparadorLogica:
	return AparadorLogica.new(mg.pads, nivel, _rng(1), primeira, _seq)


# Roteiro [[passo, id]]: o bater() do passo k vem ANTES desse passo. Devolve [j, log, passos_de_subida].
func _roteiro(acoes: Array, nivel: int = 0, primeira: bool = false) -> Array:
	var j := _ap(nivel, primeira)
	var log: Array = []
	var subidas: Array = []
	var k := 0
	while j.fase != "fim" and k < 3000:
		for a in acoes:
			if int(a[0]) == k:
				var ev := j.bater(str(a[1]))
				log.append("%d:%s->%s" % [k, str(a[1]) if str(a[1]) != "" else "fora", ev if ev != "" else "ignorado"])
		j.passo(PASSO)
		if "sobe" in j.pegar_eventos():
			subidas.append([k, j.alvo_ate])
		k += 1
	return [j, log, subidas]


# B: bate no aparador certo `atraso` passos depois de ele subir; `fora_em` = índices (1-based) em que o clique cai fora.
func _atrasado(atraso: int, fora_em: Array = [], nivel: int = 0, primeira: bool = false) -> Array:
	var j := _ap(nivel, primeira)
	var det: Array = []
	var sub_k := -1
	var k := 0
	while j.fase != "fim" and k < 3000:
		if j.momento == "alvo" and sub_k < 0:
			sub_k = k
		if j.momento == "alvo" and sub_k >= 0 and k == sub_k + atraso:
			var i := j.indice
			var a: Dictionary = j.alvo.duplicate()
			var ev := j.bater("" if i in fora_em else str(a.target))
			det.append("#%d %s%s k%d c%d m%d p%d %s" % [i, a.target, "*" if a.gold else "", k, j.combo, j.marcas, j.pontos, ev])
		if j.momento != "alvo":
			sub_k = -1
		j.passo(PASSO)
		j.pegar_eventos()
		k += 1
	return [j, det]


func _resumo(j: AparadorLogica) -> Array:
	return [j.pontos, j.acertos, j.foras, j.perdidos, j.ouros, j.rodados, j.indice, j.melhor]


# ---------------- dados ----------------
func _teste_dados() -> void:
	checar(not mg.pads.is_empty() and not mg.vazio, "bloco pads carregado")
	checar_igual(mg.pads.targets.size(), 4, "4 alvos")
	checar_igual(mg.pads.tiers.size(), 3, "3 faixas de sequência")
	checar_igual(mg.pads.levels.size(), 6, "6 níveis")
	checar_igual(mg.pads.goal, 55, "meta 55")
	checar_igual(mg.invite.kinds.pads.art, "muay_thai", "o convite do Aparador é só do Muay Thai")
	checar_igual(mg.draw.slots.train.weight, 1.0, "vaga train com peso 1")
	checar_igual(mg.draw.kinds.pads.slot, "train", "pads na vaga train")
	checar(not mg.draw.kinds.demo.has("slot"), "demo sem vaga (é a sua própria)")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	DirAccess.make_dir_recursive_absolute("user://test/")
	var tmp := "user://test/minigames_p2d.json"
	d.pads.goal = 5000
	d.pads.gold_chance = 7.0
	d.pads.targets[0].radius_px = 1.0
	escrever(tmp, JSON.stringify(d))
	var r := MinigamesData.carregar(tmp)
	checar(r.pads.goal == 999 and r.pads.gold_chance == 1.0 and r.pads.targets[0].radius_px == 4.0, "números fora da faixa são recortados")
	d.pads.erase("goal")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.pads.is_empty() and not r.spar.is_empty() and not r.demo.is_empty(), "campo faltando desliga só o Aparador")
	d.pads = mg.pads.duplicate(true)
	d.pads.tiers[0].combo = 1
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).pads.is_empty(), "1ª faixa sem combo 0 desliga o Aparador")
	d.pads = mg.pads.duplicate(true)
	d.pads.first_pad.target = "cabeca"
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).pads.is_empty(), "first_pad com alvo desconhecido desliga o Aparador")
	d.pads = mg.pads.duplicate(true)
	d.invite.draw.erase("slots")
	d.invite.draw.kinds.pads.erase("slot")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.draw.slots.is_empty() and not r.draw.kinds.pads.has("slot"), "sem vagas no data: cada id é a sua vaga")


# ---------------- A: tempo ----------------
func _teste_tempo() -> void:
	var r := _roteiro([])
	var j: AparadorLogica = r[0]
	var sub: Array = r[2]
	checar_igual(sub.slice(0, 5).map(func(x): return x[0]), [124, 224, 297, 370, 443], "A1: passos de subida 124, 224, 297, 370, 443")
	checar(absf(float(sub[0][1]) - 2.10) < 1.0e-6 and absf(float(sub[1][1]) - 3.55) < 1.0e-6, "A1: o 1º baixa em 2,10 e o 2º em 3,55")
	checar_igual(_resumo(j), [0, 0, 0, 20, 0, 0, 20, 0], "A1: 20 sobem, 20 passam, pontos 0")
	checar(absf(j.nota() - 0.25) < 1.0e-9 and not j.venceu(), "A1: nota 0,25")
	r = _roteiro([], 0, true)
	sub = r[2]
	checar(sub[1][0] == 249 and absf(float(sub[0][1]) - 2.50) < 1.0e-6 and absf(float(sub[1][1]) - 4.3125) < 1.0e-6, "A1b: 1ª vez: 1º fica 2,0 s; 2º sobe no 249 e baixa em 4,3125")
	r = _roteiro([[150, "chest"]])
	j = r[0]
	checar(r[1] == ["150:chest->acerto"] and j.pontos == 1 and r[2].size() == 21 and absf(j.nota() - 0.2636) < 1.0e-4, "A2: acerta o peito no 150: 1 ponto, 21 sobem, nota 0,2636 %s" % str(r[1]))
	r = _roteiro([[150, "high"], [160, "chest"], [170, "chest"]])
	j = r[0]
	checar_igual(r[1], ["150:high->fora", "160:chest->ignorado", "170:chest->ignorado"], "A3: fora derruba o aparador; cliques seguintes ignorados")
	checar(j.pontos == 0 and j.foras == 1, "A3: pontos 0, 1 fora")
	r = _roteiro([[110, "chest"]])
	checar_igual(r[1], ["110:chest->ignorado"], "A4: clique antes de subir é ignorado")
	checar(r[0].foras == 0 and r[0].combo == 0, "A4: não pune")
	# A5: bate no mesmo passo em que vê o aparador
	j = _ap()
	var k := 0
	while j.fase != "fim" and k < 3000:
		if j.fase == "jogando" and j.momento == "alvo":
			j.bater(str(j.alvo.target))
		j.passo(PASSO)
		j.pegar_eventos()
		k += 1
	checar_igual([j.acertos, j.pontos, j.ouros, j.rodados], [111, 370, 11, 14], "A5: perfeito instantâneo: 111 acertos, 370 pontos, 11 ouros, 14 rodados")
	# clique fora de `jogando` (contagem) e depois do fim
	j = _ap()
	checar_igual(j.bater("chest"), "", "clique na contagem é ignorado")
	j.sair()
	checar(j.fase == "fim" and j.saiu, "SAIR na contagem encerra")
	checar_igual(j.bater("chest"), "", "clique depois do fim é ignorado")
	# o aparador levantado quando o tempo acaba não conta
	j = _ap()
	for i in 1600:
		j.passo(PASSO)
	checar(j.fase == "fim" and not j.saiu and j.pontos == 0, "30 s: fim sem SAIR")
	checar(j.estado().alvo == "", "no fim não sobra aparador")
	# o passo por delta grande vale o mesmo que vários passos pequenos
	var a := _ap()
	var b := _ap()
	for i in 700:
		a.passo(PASSO)
	b.passo(14.0)
	checar(absf(a.tempo - b.tempo) < 1.0e-9 and a.indice == b.indice, "passo(14,0) = 700 passos de 0,02")


# ---------------- B: pontos ----------------
func _teste_pontos() -> void:
	var r := _atrasado(25)
	var j: AparadorLogica = r[0]
	var det: Array = r[1]
	checar_igual(det.slice(0, 10), ["#1 chest k150 c1 m0 p1 acerto", "#2 high k195 c2 m0 p2 acerto", "#3 low k240 c3 m1 p3 acerto",
		"#4 mid k285 c4 m1 p4 acerto", "#5 low* k330 c5 m2 p8 ouro", "#6 high k371 c6 m2 p10 acerto", "#7 low k412 c7 m0 p14 rodado",
		"#8 chest k453 c8 m0 p16 acerto", "#9 low k494 c9 m1 p18 acerto", "#10 mid k535 c10 m1 p21 acerto"], "B1: os 10 primeiros acertos")
	checar_igual(_resumo(j).slice(0, 6), [119, 38, 0, 0, 4, 5], "B1: 119 pontos, 38 acertos, 4 ouros, 5 rodados")
	checar(j.venceu() and absf(j.nota() - 1.0) < 1.0e-9, "B1: META e nota 1")
	r = _atrasado(25, [6])
	j = r[0]
	det = r[1]
	checar(det[5] == "#6 high k371 c0 m0 p8 fora" and det[6] == "#7 low k431 c1 m1 p9 acerto", "B2: fora no 6º; o 7º sobe 0,70 s depois %s" % str(det.slice(5, 7)))
	checar_igual([j.pontos, j.acertos, j.foras, j.rodados, j.melhor], [99, 35, 1, 4, 30], "B2: 99 pontos, 35 acertos, 1 fora, 4 rodados, melhor 30")
	r = _atrasado(25, [], 5)
	checar_igual(r[0].pontos, 119, "B3: nível 5 igual ao 0 (0,50 s sempre cabe): 119")
	r = _atrasado(40, [], 5)
	j = r[0]
	checar_igual([j.pontos, j.acertos, j.perdidos, j.rodados, j.melhor], [33, 21, 4, 1, 5], "B4: nível 5 a 0,80 s: o 6º passa; 33 pontos")
	checar(absf(j.nota() - 0.70) < 1.0e-9 and not j.venceu(), "B4: nota 0,70, sem META")
	checar(not str(r[1]).contains("#6 "), "B4: o 6º não foi acertado")
	r = _atrasado(25, [], 0, true)
	j = r[0]
	checar_igual([j.pontos, j.acertos], [103, 34], "B5: 1ª vez: 103 pontos, 34 acertos")
	checar(r[1][1] == "#2 high k200 c2 m0 p2 acerto" and r[1][2].begins_with("#3 low k250"), "B5: #2 no k200, #3 no k250")
	# faixas
	var t := _ap()
	for c in [0, 4]:
		var x: Dictionary = t.tier(c)
		checar(x.life_mult == 1.0 and x.gap_s == 0.40 and x.bonus == 0, "tier(%d) = x1,00 / 0,40 / +0" % c)
	for c in [5, 9]:
		var x: Dictionary = t.tier(c)
		checar(absf(x.life_mult - 0.88) < 1.0e-9 and absf(x.gap_s - 0.32) < 1.0e-9 and x.bonus == 1, "tier(%d) = x0,88 / 0,32 / +1" % c)
	for c in [10, 30]:
		var x: Dictionary = t.tier(c)
		checar(absf(x.life_mult - 0.76) < 1.0e-9 and absf(x.gap_s - 0.26) < 1.0e-9 and x.bonus == 2, "tier(%d) = x0,76 / 0,26 / +2" % c)
	# nota
	for par in [[0, 0.25], [20, 0.5227], [40, 0.7955], [55, 1.0], [200, 1.0]]:
		t.pontos = par[0]
		checar(absf(t.nota() - float(par[1])) < 1.0e-4, "nota com %d pontos = %.4f" % [par[0], par[1]])
	t.pontos = 54
	checar(not t.venceu(), "54 pontos não é META")
	t.pontos = 55
	checar(t.venceu(), "55 pontos é META")


# ---------------- sequência sorteada ----------------
func _teste_sequencia() -> void:
	var al: Array = mg.pads.targets
	checar_igual(AparadorLogica.posicao_de(al, 0.00, "chest"), "high", "posição u1 0,00 após chest = high")
	checar_igual(AparadorLogica.posicao_de(al, 0.35, "chest"), "high", "posição u1 0,35 após chest = high")
	checar_igual(AparadorLogica.posicao_de(al, 0.99, "chest"), "low", "posição u1 0,99 após chest = low")
	checar_igual(AparadorLogica.posicao_de(al, 0.30, "high"), "chest", "posição u1 0,30 após high = chest")
	checar_igual(AparadorLogica.posicao_de(al, 0.50, "low"), "mid", "posição u1 0,50 após low = mid")
	var s1 := AparadorLogica.sequencia_de(mg.pads, _rng(7))
	var s2 := AparadorLogica.sequencia_de(mg.pads, _rng(7))
	checar_igual(s1, s2, "mesma semente, mesma sequência")
	checar_igual(s1.size(), 96, "96 aparadores sorteados")
	checar(s1[0].target == "chest" and not s1[0].gold, "o 1º é sempre o do peito, sem ouro")
	var repete := false
	var ouro_cedo := false
	var ouros := 0
	for i in range(1, s1.size()):
		repete = repete or s1[i].target == s1[i - 1].target
		ouro_cedo = ouro_cedo or (i < 3 and s1[i].gold)
		ouros += 1 if s1[i].gold else 0
	checar(not repete, "nunca o mesmo aparador duas vezes seguidas")
	checar(not ouro_cedo, "sem ouro nos 3 primeiros")
	var tot_ouro := 0
	var cont := {"high": 0, "mid": 0, "chest": 0, "low": 0}
	var rr := _rng(3)
	for n in 40:
		for x in AparadorLogica.sequencia_de(mg.pads, rr):
			tot_ouro += 1 if x.gold else 0
			cont[x.target] += 1
	checar(tot_ouro > 40 * 96 * 0.03 and tot_ouro < 40 * 96 * 0.09, "ouro por volta de 6%% (%d de %d)" % [tot_ouro, 40 * 96])
	checar(cont.low > cont.chest and cont.high > cont.mid, "a canela e o alto saem mais que o peito e o meio")
	# a partida criada com rng sorteia a própria sequência (mesma semente = mesma partida)
	var p1 := AparadorLogica.new(mg.pads, 2, _rng(11), false)
	var p2 := AparadorLogica.new(mg.pads, 2, _rng(11), false)
	for i in 400:
		p1.passo(PASSO)
		p2.passo(PASSO)
	checar(p1.alvo == p2.alvo and p1.indice == p2.indice and p1.indice >= 1, "determinístico com o mesmo rng")


# ---------------- estado e eventos ----------------
func _teste_estado_e_eventos() -> void:
	var j := _ap()
	var e: Dictionary = j.estado()
	checar(e.fase == "contagem" and absf(e.contagem - 2.0) < 1.0e-9 and e.alvo == "" and e.meta == 55 and e.marcas_max == 3, "estado na contagem")
	for i in 125:
		j.passo(PASSO)
	e = j.estado()
	checar(e.fase == "jogando" and e.alvo == "chest" and not e.ouro and e.aula and e.alvo_frac > 0.99, "1º aparador: peito, aula, anel cheio")
	checar("sobe" in j.pegar_eventos(), "evento sobe")
	for i in 40:
		j.passo(PASSO)
	checar(absf(j.estado().alvo_frac - (1.0 - 40.0 * PASSO / 1.6)) < 0.02, "o anel encolhe com o tempo")
	var ev := j.bater("chest")
	e = j.estado()
	checar(ev == "acerto" and e.pontos == 1 and e.combo == 1 and e.alvo == "" and not e.aula, "acerto: ponto, sequência, aparador some")
	checar(e.ultimo_golpe.target == "chest" and e.ultimo_golpe.strike == "knee" and e.ultimo_golpe.pts == 1 and not e.ultimo_golpe.fora, "ultimo_golpe do acerto")
	checar_igual(j.pegar_eventos(), ["acerto"], "evento acerto")
	checar_igual(j.bater("chest"), "", "clique duplo logo depois do acerto não pune")
	checar(j.estado().foras == 0, "sem fora no clique duplo")
	# ouro e rodado
	var r := _atrasado(25)
	checar_igual(r[0].ouros, 4, "ouros contados")
	j = _ap()
	var evs: Array = []
	var k := 0
	while j.fase != "fim" and k < 700:
		if j.fase == "jogando" and j.momento == "alvo":
			evs.append(j.bater(str(j.alvo.target)))
		j.passo(PASSO)
		k += 1
	checar_igual(evs.slice(0, 8), ["acerto", "acerto", "acerto", "acerto", "ouro", "acerto", "rodado", "acerto"], "eventos: ouro no 5º, rodado no 7º")
	j = _ap()
	j.passo(2.5)
	j.passo(0.5)
	var antes := j.pontos
	j.bater("high")
	checar(j.estado().ultimo_golpe.fora and j.estado().ultimo_golpe.pts == 0 and j.pontos == antes, "ultimo_golpe do fora: 0 ponto")
	checar_igual(j.pegar_eventos().filter(func(x): return x != "sobe"), ["fora"], "evento fora")
	j = _ap()
	j.passo(2.0 + 0.50)
	j.passo(2.0)
	checar("passou" in j.pegar_eventos(), "evento passou quando baixa sem acerto")
	j.passo(40.0)
	checar("fim" in j.pegar_eventos(), "evento fim")
	# canelas: outros alvos no meio não apagam as marcas; passou e fora apagam
	j = _ap()
	j.passo(2.0 + 0.5)  # sobe o peito (aula)
	j.bater("chest")
	checar_igual(j.marcas, 0, "peito não marca canela")


# ---------------- sorteio com vagas ----------------
func _teste_sorteio_puro() -> void:
	var g := _novo("p2d_sorteio", "muay_thai")
	var t := ["spar", "pads", "demo"]
	checar_igual(g.convite_sortear(t, "", 0, false, 0.24), "spar", "P1")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.26), "pads", "P2")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.49), "pads", "P3")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.51), "demo", "P4")
	checar_igual(g.convite_sortear(t, "pads", 1, false, 0.20), "spar", "P5")
	checar_igual(g.convite_sortear(t, "pads", 1, false, 0.30), "pads", "P6")
	checar_igual(g.convite_sortear(t, "demo", 2, false, 0.49), "spar", "P7")
	checar_igual(g.convite_sortear(t, "demo", 2, false, 0.51), "pads", "P8")
	checar_igual(g.convite_sortear(t, "", 0, true, 0.00), "demo", "P9: AQUECIDO tira os dois")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.30), "spar", "P10: S8")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.70), "pads", "P11: S8 com o Aparador")
	checar_igual(g.convite_sortear(t, "pads", 2, false, 0.40), "demo", "P12: a vaga de treino saiu 2 vezes")
	checar_igual(g.convite_sortear(t, "spar", 2, false, 0.10), "demo", "vaga de treino 2 vezes (Choque): sai o Aparador também")
	checar_igual(g.convite_sortear(["spar", "demo"], "spar", 1, false, 0.30), "spar", "P13 (= S3)")
	checar_igual(g.convite_sortear(["spar", "demo"], "spar", 1, false, 0.34), "demo", "P14 (= S4)")
	checar_igual(g.convite_vaga("spar"), "train", "vaga do Choque")
	checar_igual(g.convite_vaga("pads"), "train", "vaga do Aparador")
	checar_igual(g.convite_vaga("demo"), "demo", "a Demonstração é a sua vaga")
	checar_igual(g.convite_vaga(""), "", "sem último, sem vaga")
	_liberar(g)


# A regra da P2c (a da main), copiada aqui como referência.
func _sortear_main(eleg: Array, ultimo: String, seguidos: int, warm: bool, u: float) -> String:
	var kinds: Dictionary = mg.draw.kinds
	var lista := eleg.duplicate()
	if lista.is_empty():
		return ""
	if seguidos >= int(mg.draw.max_repeat):
		var sem := lista.filter(func(k): return str(k) != ultimo)
		if not sem.is_empty():
			lista = sem
	if warm and bool(mg.draw.warm_excludes):
		var sem2 := lista.filter(func(k): return not bool(kinds.get(str(k), {}).get("gives_warm", false)))
		if not sem2.is_empty():
			lista = sem2
	if lista.size() == 1:
		return str(lista[0])
	var pesos: Array = []
	var total := 0.0
	for k in lista:
		var w := float(kinds.get(str(k), {}).get("weight", 1.0))
		if str(k) == ultimo:
			w *= float(mg.draw.last_mult)
		pesos.append(w)
		total += w
	var x := u * total
	var acc := 0.0
	for i in lista.size():
		acc += float(pesos[i])
		if x < acc:
			return str(lista[i])
	return str(lista[-1])


func _teste_identidade_com_a_main() -> void:
	var g := _novo("p2d_ident", "boxing")
	var r := _rng(99)
	var iguais := 0
	var n := 20000
	var opcoes := [["spar", "demo"], ["spar"], ["demo"]]
	var ultimos := ["", "spar", "demo"]
	for i in n:
		var eleg: Array = opcoes[r.randi() % 3]
		var ult: String = ultimos[r.randi() % 3]
		var seg := r.randi() % 4 if ult != "" else 0
		var w := r.randf() < 0.5
		var u := r.randf()
		if g.convite_sortear(eleg, ult, seg, w, u) == _sortear_main(eleg, ult, seg, w, u):
			iguais += 1
	checar_igual(iguais, n, "quem não é do Muay Thai: sorteio idêntico ao da main em %d sorteios" % n)
	# Muay Thai: a VAGA que sai é a mesma da main (Aparador conta como Choque), mesmas u
	var mesmas := 0
	var total := 0
	for c in 2000:
		var ua := ""
		var sa := 0
		var ub := ""
		var sb := 0
		var w := false
		for i in 12:
			var u := r.randf()
			var ka := _sortear_main(["spar", "demo"], ua, sa, w, u)
			var kb: String = g.convite_sortear(["spar", "pads", "demo"], ub, sb, w, u)
			total += 1
			mesmas += 1 if ka == ("spar" if kb == "pads" else kb) else 0
			sa = sa + 1 if ka == ua else 1
			ua = ka
			sb = sb + 1 if (ub != "" and g.convite_vaga(kb) == g.convite_vaga(ub)) else 1
			ub = kb
			if ka == "spar" and r.randf() < 0.7:
				w = true
			elif w and r.randf() < 0.5:
				w = false
	checar_igual(mesmas, total, "Muay Thai: a mesma vaga que a main em %d convites" % total)
	_liberar(g)


# ---------------- elegibilidade, convites no jogo, ritmo ----------------
func _elegiveis(g: Node) -> Array:
	var e: Array = []
	for k in g.minigames.draw.kinds:
		if g._treino._elegivel(str(k)):
			e.append(str(k))
	return e


# Anda até o convite abrir e devolve [tipos, instantes de sala em que abriram].
func _abrir_n(g: Node, n: int) -> Array:
	var tipos: Array = []
	var quando: Array = []
	var visto := false
	var t := 0.0
	while tipos.size() < n and t < 20000.0:
		g.tick(0.1)
		g._balao = {}
		t += 0.1
		if g.convite.open != "" and not visto:
			tipos.append(g.convite.open)
			quando.append(snappedf(float(g.convite.room_s), 0.01))
			visto = true
		elif g.convite.open == "":
			visto = false
	return [tipos, quando]


func _teste_elegibilidade_e_convites() -> void:
	var g := _novo("p2d_eleg_mt", "muay_thai")
	checar_igual(_elegiveis(g), ["spar", "pads", "demo"], "Muay Thai: Choque, Aparador, Demonstração")
	var r := _abrir_n(g, 12)
	var seq: Array = r[0]
	var quando_mt: Array = r[1]
	checar("pads" in seq and "spar" in seq and "demo" in seq, "Muay Thai vê os três tipos %s" % str(seq))
	var tres := false
	for i in range(2, seq.size()):
		tres = tres or (g.convite_vaga(seq[i]) == g.convite_vaga(seq[i - 1]) and g.convite_vaga(seq[i]) == g.convite_vaga(seq[i - 2]))
	checar(not tres, "nunca 3 da mesma vaga seguidos %s" % str(seq))
	_liberar(g)
	for arte in ["boxing", "bjj"]:
		var h := _novo("p2d_eleg_" + arte, arte)
		checar_igual(_elegiveis(h), ["spar", "medida", "demo"] if arte == "boxing" else (["spar", "pegada", "demo"] if arte == "bjj" else ["spar", "demo"]), arte + ": sem Aparador (o Boxe tem o Na Medida, P2e)")
		var rb := _abrir_n(h, 12)
		checar(not ("pads" in rb[0]), arte + ": nunca recebe o convite do Aparador")
		if arte == "boxing":
			checar_igual(rb[1], quando_mt, "ritmo: os mesmos instantes de convite com e sem Muay Thai")
		_liberar(h)
	var s := _novo("p2d_eleg_sem", "")
	checar_igual(_elegiveis(s), ["demo"], "sem arte: só a Demonstração")
	_liberar(s)
	# o Aparador desligado nos dados: o convite volta a Choque/Demonstração
	var m := _novo("p2d_eleg_off", "muay_thai")
	m.minigames.pads = {}
	checar_igual(_elegiveis(m), ["spar", "demo"], "bloco pads vazio: Aparador não é elegível")
	_liberar(m)
	# IR
	var a := _novo("p2d_ir", "muay_thai")
	a.indice_escada = 4
	a.convite["open"] = "pads"
	a.convite["open_since"] = a.convite.room_s
	a.tick(0.01)
	a._balao = {}
	checar_igual(a.convite_visivel(), "pads", "balão do Aparador")
	var info: Dictionary = a.convite_ir()
	checar(info.kind == "pads" and info.variant == "pads" and info.level == 4 and info.countdown_s == 2.0 and info.duration_s == 30.0 and info.goal == 55, "IR devolve o minigame")
	checar(info.first_time and info.targets.size() == 4 and info.targets[0].id == "high" and info.targets[2].radius_px == 26, "IR traz alvos e a 1ª vez")
	checar(a.treino_jogo() is AparadorLogica and a.treino_fora == "pads", "treino_jogo é o Aparador")
	checar(absf(a.treino_jogo().estado().contagem - 2.0) < 1.0e-9, "contagem de 2 s")
	var prod_antes: float = a.treino
	for i in 30:
		a.tick(0.1)
	checar(a.treino_jogo().fase == "jogando" or a.treino_jogo().fase == "contagem", "o tick do GameState faz o tempo passar")
	checar(a.treino_jogo().tempo > 0.5, "o tick passou o tempo do minigame")
	_liberar(a)


# ---------------- prêmio ----------------
func _jogar_ate_fim(g: Node) -> void:
	var k := 0
	while g.treino_jogo().fase != "fim" and k < 1000:
		g.tick(0.1)
		k += 1


func _abrir_pads(g: Node) -> Dictionary:
	g.convite["open"] = "pads"
	g.convite["open_since"] = g.convite.room_s
	g.tick(0.01)
	g._balao = {}
	return g.convite_ir()


func _teste_premio() -> void:
	var g := _novo("p2d_premio", "muay_thai")
	g.indice_escada = 2
	_abrir_pads(g)
	var j: AparadorLogica = g.treino_jogo()
	j.pontos = 60
	j.acertos = 30
	var s0: float = g.treino
	_jogar_ate_fim(g)
	var ref: float = g.producao_total() + g.minigames.ref_clicks_per_s * g.por_clique()
	var p: Dictionary = g.treino_concluir()
	checar(p.kind == "pads" and p.venceu and p.pontos == 60 and p.meta == 55 and p.acertos == 30 and not p.saiu, "prêmio com META: campos")
	checar(absf(p.nota - 1.0) < 1.0e-9 and p.aquecido and not p.aquecido_ja and not p.sem_luta and p.fama == 0, "META: nota 1 e AQUECIDO novo")
	checar(absf(p.treino - 20.0 * ref) < 0.001 * maxf(1.0, p.treino) and p.treino > 0.0, "treino = 20 s x referência x nota")
	checar(not p.atributos.is_empty(), "atributos subiram (aparelho da arte)")
	checar(g.aquecido() and bool(g.convite.warm), "AQUECIDO guardado")
	checar_igual(g.treino_concluir(), p, "concluir de novo devolve o mesmo")
	checar_igual(g.partidas_jogadas("pads"), 1, "a partida conta em minigames_played.pads")
	g.treino_voltar()
	checar(g.treino_fora == "" and g.sala_ativa(), "VOLTAR devolve a sala")
	# 2ª partida: AQUECIDO já guardado, não acumula, e já não é a 1ª vez
	_abrir_pads(g)
	j = g.treino_jogo()
	checar(not j._primeira_vez, "2ª partida: sem o 1,25")
	j.pontos = 55
	_jogar_ate_fim(g)
	p = g.treino_concluir()
	checar(p.venceu and not p.aquecido and p.aquecido_ja and not p.sem_luta, "META com AQUECIDO guardado: já guardado, sem bônus a mais")
	checar(absf(g.mult_aquecido() - 1.03) < 1.0e-9, "o bônus continua 3%, um só")
	g.treino_voltar()
	# SAIR com META já batida leva o AQUECIDO; SAIR sem META só treina
	var h := _novo("p2d_premio_sair", "muay_thai")
	_abrir_pads(h)
	h.treino_jogo().pontos = 10
	p = h.treino_concluir()
	checar(p.saiu and not p.venceu and not p.aquecido and p.treino > 0.0 and not h.aquecido(), "SAIR sem META: treino pelos pontos, sem AQUECIDO")
	checar(absf(p.nota - (0.25 + 0.75 * 10.0 / 55.0)) < 1.0e-9, "nota do SAIR pelos pontos feitos")
	checar_igual(h.partidas_jogadas("pads"), 1, "o SAIR também conta a partida")
	h.treino_voltar()
	_abrir_pads(h)
	h.treino_jogo().pontos = 56
	p = h.treino_concluir()
	checar(p.saiu and p.venceu and p.aquecido and h.aquecido(), "SAIR com a META já batida: AQUECIDO")
	h.treino_voltar()
	# escada completa: sem luta marcada
	var e := _novo("p2d_premio_fim", "muay_thai")
	e.indice_escada = e.lutas.adversarios.size()
	if e.escada_completa():
		_abrir_pads(e)
		e.treino_jogo().pontos = 60
		p = e.treino_concluir()
		checar(p.venceu and p.sem_luta and not p.aquecido and not e.aquecido(), "escada completa: sem luta, sem AQUECIDO")
	else:
		checar(true, "escada completa: não montável neste teste")
	_liberar(e)
	_liberar(h)
	_liberar(g)
	# o minigame usa só o _rng_treino
	var r1 := _novo("p2d_rng_a", "muay_thai")
	var r2 := _novo("p2d_rng_b", "muay_thai")
	r1.rng.seed = 5
	r2.rng.seed = 5
	_abrir_pads(r1)
	for i in 100:
		r1.tick(0.1)
	checar_igual(r1.rng.state, r2.rng.state, "o Aparador nunca mexe no rng da luta")
	_liberar(r1)
	_liberar(r2)


# ---------------- save ----------------
func _teste_save() -> void:
	var pasta := pasta_limpa("p2d_save")
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.escolher_arte("muay_thai")
	g._gravar_marco("garage_saved", {}, false)
	g.convite["open"] = "pads"
	g.convite["last"] = "pads"
	g.convite["streak"] = 2
	g.convite["open_since"] = 0.0
	g.permanente["minigames_played"] = {"pads": 3}
	g.salvar()
	_liberar(g)
	var h: Node = GameStateScript.new()
	h.inicializar(pasta, "res://data/config.json")
	h.autosave_ativo = false
	h.risco_hud_ativo = false
	checar_igual(h.arte_id, "muay_thai", "save: arte voltou")
	checar(h.convite.open == "pads" and h.convite.last == "pads" and h.convite.streak == 2, "save: open/last 'pads' e streak voltam")
	checar_igual(h.partidas_jogadas("pads"), 3, "save: minigames_played.pads volta")
	# open "pads" sem Muay Thai vira ""
	var v: Dictionary = h._treino.validar({"open": "pads", "last": "pads", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "pads", "validar: Muay Thai mantém open 'pads'")
	h.arte_id = "boxing"
	v = h._treino.validar({"open": "pads", "last": "pads", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "" and v.last == "pads", "validar: sem Muay Thai o open 'pads' vira vazio")
	h.arte_id = "muay_thai"
	# save da main: last spar, streak 2: o próximo convite não é da vaga de treino
	h.convite["last"] = "spar"
	h.convite["streak"] = 2
	h.convite["warm"] = false
	checar_igual(h._treino._escolher(), "demo", "save da main com last spar x2: o próximo é a Demonstração")
	h.convite["last"] = "demo"
	h.convite["streak"] = 1
	checar(h._treino._escolher() in ["spar", "pads", "demo"], "escolher devolve um elegível")
	_liberar(h)
