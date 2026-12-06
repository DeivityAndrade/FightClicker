extends "res://tests/test_base.gd"
## Polimento 2e: Na Medida (Boxe) e o sorteio com três tipos.
## Referência: docs/fases/polimento2e-design.md §7 (T1-T2, C2-C6, F1-F7, D1-D3, M1-M10) e tools/sim/polimento2e_sim.py (`casos`).
## Tudo em pastas de user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const PASSO := 0.02

var mg: MinigamesData


func rodar_testes() -> void:
	mg = MinigamesData.carregar()
	_teste_dados()
	_teste_brechas()
	_teste_tempo()
	_teste_cores_e_pontos()
	_teste_finta()
	_teste_direto()
	_teste_estado_e_eventos()
	_teste_sorteio_puro()
	_teste_identidade_com_a_main()
	_teste_elegibilidade_e_convites()
	_teste_premio()
	_teste_save()
	_teste_textos()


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


# Brechas fixas do design §7: a aula e 9 repetidas até 96. (c, w, fu, c2)
func _seq_casos() -> Array:
	var base := [[0.30, 0.20, 1.0, 0.30], [0.70, 0.16, 1.0, 0.70], [0.40, 0.12, 0.0, 0.75], [0.75, 0.18, 1.0, 0.75],
		[0.25, 0.14, 1.0, 0.25], [0.55, 0.20, 1.0, 0.55], [0.22, 0.12, 1.0, 0.22], [0.78, 0.16, 1.0, 0.78], [0.50, 0.14, 1.0, 0.50]]
	var s: Array = [{"c": 0.60, "w": 0.30, "fu": 1.0, "c2": 0.60, "fixa": true}]
	while s.size() < 96:
		for x in base:
			s.append({"c": x[0], "w": x[1], "fu": x[2], "c2": x[3], "fixa": false})
	return s.slice(0, 96)


# A aula, depois uma com finta (c 0,40 w 0,16 -> c2 0,75), depois as 9 de _seq_casos repetidas.
func _seq_finta() -> Array:
	var q: Array = [{"c": 0.60, "w": 0.30, "fu": 1.0, "c2": 0.60, "fixa": true}, {"c": 0.40, "w": 0.16, "fu": 0.0, "c2": 0.75, "fixa": false}]
	var base := _seq_casos().slice(1, 10)
	while q.size() < 96:
		for g in base:
			q.append(g.duplicate())
	return q.slice(0, 96)


func _md(nivel: int = 0, primeira: bool = false, seq: Array = []) -> MedidaLogica:
	return MedidaLogica.new(mg.medida, nivel, _rng(1), primeira, seq if not seq.is_empty() else _seq_casos())


# Roteiro [passo]: o bater() do passo k vem ANTES desse passo. Devolve [j, log, eventos de finta ("finta@k", "reaparece@k")].
func _roteiro(cliques: Array, nivel: int = 0, primeira: bool = false, seq: Array = []) -> Array:
	var j := _md(nivel, primeira, seq)
	var log: Array = []
	var fintas: Array = []
	var k := 0
	while j.fase != "fim" and k < 5000:
		if k in cliques:
			var ev := j.bater()
			log.append("k%d %.4f %s" % [k, j.p, ev if ev != "" else "ignorado"])
		j.passo(PASSO)
		for e in j.pegar_eventos():
			if e == "finta" or e == "reaparece":
				fintas.append("%s@%d" % [e, k])
		k += 1
	return [j, log, fintas, k]


# Robô exato: clica no 1º passo com a brecha à vista e |p - c| <= meio passo. Nunca clica na piscada.
func _no_centro(nivel: int = 0, primeira: bool = false) -> Array:
	var j := _md(nivel, primeira)
	var det: Array = []
	var k := 0
	while j.fase != "fim" and k < 5000:
		if j.fase == "jogando" and j.momento == "brecha":
			var passo: float = j._vel() * PASSO
			if absf(j.p - float(j.b.c)) <= passo / 2.0 + 1.0e-9:
				var c: float = j.b.c
				var ev := j.bater()
				det.append("#%d k%d c%.2f %s m%d p%d" % [j.indice, k, c, ev, j.marcas, j.pontos])
		j.passo(PASSO)
		j.pegar_eventos()
		k += 1
	return [j, det]


# ---------------- dados ----------------
func _teste_dados() -> void:
	checar(not mg.medida.is_empty() and not mg.vazio, "bloco medida carregado")
	checar_igual(mg.medida.levels.size(), 6, "6 níveis")
	checar_igual(mg.medida.round_cfg.size(), 3, "3 linhas de troca")
	checar_igual(mg.medida.goal, 58, "meta 58")
	checar_igual(mg.medida.block_penalty, 1, "vermelho perde 1 ponto (D5)")
	checar(absf(float(mg.medida.block_s) - 0.60) < 1.0e-9, "block_s 0,60")
	checar_igual(mg.invite.kinds.medida.art, "boxing", "o convite do Na Medida é só do Boxe")
	checar_igual(mg.draw.kinds.medida.slot, "train", "medida na vaga train")
	checar(mg.draw.kinds.medida.gives_warm, "medida dá AQUECIDO")
	checar_igual(mg.draw.kinds.keys(), ["spar", "pads", "medida", "pegada", "demo"], "ordem do sorteio: spar, pads, medida, demo")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	DirAccess.make_dir_recursive_absolute("user://test/")
	var tmp := "user://test/minigames_p2e.json"
	d.medida.goal = 5000
	d.medida.yellow_pad = 7.0
	d.medida.levels[0].sweep_s = 0.0
	escrever(tmp, JSON.stringify(d))
	var r := MinigamesData.carregar(tmp)
	checar(r.medida.goal == 999 and r.medida.yellow_pad == 1.0 and r.medida.levels[0].sweep_s == 0.1, "números fora da faixa são recortados")
	d.medida = mg.medida.duplicate(true)
	d.medida.erase("goal")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.medida.is_empty() and not r.spar.is_empty() and not r.demo.is_empty() and not r.pads.is_empty(), "campo faltando desliga só o Na Medida")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.medida.round_cfg.pop_back()
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).medida.is_empty(), "menos linhas de troca que rounds desliga o Na Medida")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.medida.center_min = 0.9
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).medida.is_empty(), "center_min >= center_max desliga o Na Medida")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.medida.erase("block_penalty")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(not r.medida.is_empty() and r.medida.block_penalty == 0, "block_penalty ausente = 0")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.medida.erase("first_gap")
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).medida.is_empty(), "sem first_gap desliga o Na Medida")


# ---------------- brechas sorteadas ----------------
func _teste_brechas() -> void:
	var M: Dictionary = mg.medida
	checar(absf(MedidaLogica.centro_de(M, 0.0, -1.0) - 0.22) < 1.0e-9, "centro_de(0, sem anterior) = 0,22")
	checar(absf(MedidaLogica.centro_de(M, 1.0, -1.0) - 0.78) < 1.0e-9, "centro_de(1, sem anterior) = 0,78")
	checar(absf(MedidaLogica.centro_de(M, 0.5, 0.60) - 0.285) < 1.0e-9, "centro_de(0,5, ant 0,60) = 0,285")
	checar(absf(MedidaLogica.centro_de(M, 0.0, 0.60) - 0.22) < 1.0e-9, "centro_de(0, ant 0,60) = 0,22")
	checar(absf(MedidaLogica.centro_de(M, 0.99, 0.60) - 0.3487) < 1.0e-4, "centro_de(0,99, ant 0,60) = 0,3487")
	checar(absf(MedidaLogica.centro_de(M, 0.5, 0.30) - 0.665) < 1.0e-9, "centro_de(0,5, ant 0,30) = 0,665")
	var s1 := MedidaLogica.brechas_de(M, _rng(7))
	var s2 := MedidaLogica.brechas_de(M, _rng(7))
	checar_igual(s1, s2, "mesma semente, mesmas brechas")
	checar_igual(s1.size(), 96, "96 brechas sorteadas")
	checar(s1[0].c == 0.60 and s1[0].w == 0.30 and s1[0].fu == 1.0, "a 1ª é sempre a aula fixa")
	var longe := true
	var dentro := true
	var largura := true
	for i in range(1, s1.size()):
		longe = longe and absf(float(s1[i].c) - float(s1[i - 1].c)) >= 0.25 - 1.0e-9 and absf(float(s1[i].c2) - float(s1[i].c)) >= 0.25 - 1.0e-9
		dentro = dentro and s1[i].c >= 0.22 - 1.0e-9 and s1[i].c <= 0.78 + 1.0e-9
		largura = largura and s1[i].w >= 0.12 - 1.0e-9 and s1[i].w <= 0.22 + 1.0e-9
	checar(longe, "cada centro a pelo menos 0,25 do anterior (e o da finta longe do verde)")
	checar(dentro, "centros em [0,22, 0,78]")
	checar(largura, "larguras em [0,12, 0,22]")
	# 4 randf() por brecha: 95 x 4 sorteios
	var ra := _rng(3)
	var rb := _rng(3)
	MedidaLogica.brechas_de(M, ra)
	for i in 95 * 4:
		rb.randf()
	checar_igual(ra.state, rb.state, "exatamente 4 randf() por brecha (da 2ª em diante)")
	var p1 := MedidaLogica.new(M, 2, _rng(11), false)
	var p2 := MedidaLogica.new(M, 2, _rng(11), false)
	for i in 900:
		p1.passo(PASSO)
		p2.passo(PASSO)
	checar(p1.b == p2.b and p1.indice == p2.indice and p1.indice >= 2, "determinístico com o mesmo rng")


# ---------------- T: tempo ----------------
func _teste_tempo() -> void:
	var j := _md()
	var marcos: Array = []
	var pos := {}
	var k := 0
	while j.fase != "fim" and k < 3000:
		var f0 := j.fase
		var tr0 := j.troca
		j.passo(PASSO)
		if j.fase != f0 or j.troca != tr0:
			marcos.append("k%d %s>%s t%d" % [k, f0, j.fase, j.troca])
		if k in [99, 100, 110, 124, 154, 155, 160, 209]:
			pos[k] = snappedf(j.p, 0.0001)
		k += 1
	checar_igual(marcos, ["k99 contagem>jogando t1", "k599 jogando>intervalo t2", "k674 intervalo>jogando t2", "k1174 jogando>intervalo t3",
		"k1249 intervalo>jogando t3", "k1749 jogando>fim t3"], "T1: marcos da partida")
	checar_igual(k, 1750, "T1: 1.750 passos (35 s)")
	checar_igual([j.indice, j.pontos], [3, 0], "T1: 3 brechas saem, 0 pontos")
	checar(absf(j.nota() - 0.25) < 1.0e-9 and not j.venceu() and not j.saiu, "T1: nota 0,25")
	checar_igual(pos, {99: 0.0, 100: 0.0182, 110: 0.2, 124: 0.4545, 154: 1.0, 155: 0.9818, 160: 0.8909, 209: 0.0}, "T2: ponteiro ida e volta de 2,20 s")
	# a 1ª brecha fica à vista, parada, na contagem; o ponteiro começa na ponta esquerda
	var e: Dictionary = _md().estado()
	checar(e.fase == "contagem" and e.ponteiro == 0.0 and e.brecha.c == 0.60 and absf(e.brecha.w - 0.30) < 1.0e-9 and e.aula, "aula já à vista na contagem")
	# o intervalo: ponteiro parado em 0, brecha da troca seguinte já à vista
	j = _md()
	j.passo(600 * PASSO)
	e = j.estado()
	checar(e.fase == "intervalo" and e.troca == 2 and e.ponteiro == 0.0 and absf(e.brecha.c - 0.30) < 1.0e-9 and e.intervalo > 1.0, "intervalo: RESPIRA com a brecha da troca 2 parada")
	checar("fim_troca" in j.pegar_eventos(), "evento fim_troca")
	# passo com delta grande vale o mesmo que vários pequenos
	var a := _md()
	var b := _md()
	for i in 700:
		a.passo(PASSO)
	b.passo(14.0)
	checar(absf(a.t - b.t) < 1.0e-9 and a.indice == b.indice and absf(a.p - b.p) < 1.0e-9, "passo(14,0) = 700 passos de 0,02")
	# nível 5 e troca 3 mais rápidos; 1ª vez mais lento
	checar(absf(_md(0)._vel() - 1.0 / 1.10) < 1.0e-9 and absf(_md(5)._vel() - 1.0 / 0.88) < 1.0e-9, "velocidade do ponteiro por nível")
	checar(absf(_md(0, true)._vel() - 1.0 / (1.10 * 1.25)) < 1.0e-9, "1ª partida da vida: ponteiro 25% mais lento")
	j = _md(5)
	j.passo(1300 * PASSO)
	checar(absf(j._vel() - 1.0 / (0.88 * 0.92)) < 1.0e-9, "troca 3: ponteiro 8% mais rápido")


# ---------------- C: cores, pontos, vermelho ----------------
func _teste_cores_e_pontos() -> void:
	var r := _roteiro([50])
	checar_igual(r[1], ["k50 0.0000 ignorado"], "C2: clique na contagem é ignorado")
	r = _roteiro([130, 131])
	var j: MedidaLogica = r[0]
	checar_igual(r[1], ["k130 0.5455 verde", "k131 0.5636 ignorado"], "C3: verde da aula e depois ignorado na pausa")
	checar(j.pontos == 2 and j.verdes == 1 and j.por_troca[0] == 2, "C3: +2 pontos, marca 1")
	r = _roteiro([122])
	j = r[0]
	checar(r[1] == ["k122 0.4000 jab"] and j.pontos == 1 and j.jabs == 1 and j.acertos() == 1, "C4: amarelo da aula é jab (+1) %s" % str(r[1]))
	r = _roteiro([105, 115, 160])
	j = r[0]
	checar_igual(r[1], ["k105 0.0909 bloqueio", "k115 0.2727 ignorado", "k160 0.9091 bloqueio"], "C5: dois bloqueios, o do meio ignorado (bufando)")
	checar(j.bloqueios == 2 and j.pontos == 0 and j.perdidos == 0, "C5: com 0 pontos o vermelho não tira nada (piso 0)")
	r = _roteiro([130, 160])
	j = r[0]
	checar_igual(r[1], ["k130 0.5455 verde", "k160 0.9091 bloqueio"], "C6: verde e depois vermelho")
	checar(j.pontos == 1 and j.perdidos == 1 and j.marcas == 0 and j.bloqueios == 1 and j.por_troca[0] == 1, "C6: o vermelho tira 1 ponto: 1 ponto, perdidos 1, marcas 0")
	var eg: Dictionary = j.estado()
	checar(eg.perdidos == 1 and eg.ultimo_golpe.zona == "vermelho" and eg.ultimo_golpe.pts == -1 and eg.ultimo_golpe.strike == "jab", "C6: ultimo_golpe do vermelho (-1, jab)")
	# a ponta seguinte: o vermelho zera as marcas, inclusive a carga do DIRETO
	j = _md()
	j.passo(130 * PASSO)
	j.bater()
	checar_igual(j.marcas, 1, "verde marca 1")
	# bloqueio já na troca 2 com pontos da troca 1: o ponto sai da troca do erro (por_troca pode ficar negativo), o total não
	r = _roteiro([130, 725])
	j = r[0]
	checar_igual(r[1], ["k130 0.5455 verde", "k725 0.9091 bloqueio"], "vermelho na troca 2")
	checar(j.pontos == 1 and j.por_troca == [2, -1, 0], "o ponto perdido sai da troca em que o erro aconteceu: %s" % str(j.por_troca))
	# 2 vermelhos seguidos com 1 ponto: o total nunca fica negativo
	j = _md()
	j.passo(130 * PASSO)
	j.bater()  # +2
	j.passo(160 * PASSO - 130 * PASSO)
	j.bater()  # vermelho -1
	checar_igual([j.pontos, j.perdidos], [1, 1], "um vermelho: 2 - 1")
	j.passo(0.7)
	var ant := j.pontos
	var safe := 0
	while j.pontos > 0 and safe < 400:
		if j.momento == "brecha" and j._zona() == "vermelho":
			j.bater()
		j.passo(PASSO)
		safe += 1
	checar(j.pontos == 0 and j.perdidos == 2 and ant == 1, "vários vermelhos: 2 pontos feitos, 2 perdidos, total em 0 (perdidos %d)" % j.perdidos)
	var safe2 := 0
	var perdidos_antes := j.perdidos
	while j.perdidos == perdidos_antes and safe2 < 800:
		if j.momento == "brecha" and j._zona() == "vermelho":
			j.bater()
			break
		j.passo(PASSO)
		safe2 += 1
	checar(j.pontos == 0 and j.perdidos == perdidos_antes, "com 0 pontos, o vermelho não passa de 0 nem soma perdidos")
	# block_penalty vem do dado
	var m2: Dictionary = mg.medida.duplicate(true)
	m2.block_penalty = 0
	var z := MedidaLogica.new(m2, 0, _rng(1), false, _seq_casos())
	z.passo(130 * PASSO)
	z.bater()
	z.passo(30 * PASSO)
	z.bater()
	checar(z.pontos == 2 and z.perdidos == 0 and z.bloqueios == 1, "block_penalty 0: o vermelho não tira ponto")
	# SAIR
	j = _md()
	checar_igual(j.bater(), "", "clique na contagem ignorado")
	j.sair()
	checar(j.fase == "fim" and j.saiu, "SAIR na contagem encerra")
	checar_igual(j.bater(), "", "clique depois do fim é ignorado")
	# nota e META
	var t := _md()
	for par in [[0, 0.25], [20, 0.5086], [40, 0.7672], [58, 1.0], [200, 1.0]]:
		t.pontos = par[0]
		checar(absf(t.nota() - float(par[1])) < 1.0e-4, "nota com %d pontos = %.4f" % [par[0], par[1]])
	t.pontos = 57
	checar(not t.venceu(), "57 pontos não é META")
	t.pontos = 58
	checar(t.venceu(), "58 pontos é META")


# ---------------- F: finta ----------------
func _teste_finta() -> void:
	var r := _roteiro([], 0, false, _seq_finta())
	checar_igual(r[2].slice(0, 2), ["finta@742", "reaparece@760"], "F1: finta depois do passo 742, reaparece depois do 760")
	var j: MedidaLogica = r[0]
	r = _roteiro([743], 0, false, _seq_finta())
	j = r[0]
	checar(r[1] == ["k743 0.7636 fintou"] and j.caiu_finta == 1 and j.bloqueios == 1 and j.pontos == 0 and j.perdidos == 0, "F2: clicar piscando = caiu na finta, 0 pontos (piso) %s" % str(r[1]))
	r = _roteiro([750], 0, false, _seq_finta())
	checar_igual(r[1], ["k750 0.6364 fintou"], "F2b: no 750 também (p 0,6364)")
	r = _roteiro([741], 0, false, _seq_finta())
	j = r[0]
	checar(r[1] == ["k741 0.8000 bloqueio"] and j.fintas == 0 and j.caiu_finta == 0, "F3: um passo antes da finta é vermelho e a finta não acontece")
	r = _roteiro([825], 0, false, _seq_finta())
	j = r[0]
	checar(r[1] == ["k825 0.7273 verde"] and j.pontos == 2 and j.por_troca[1] == 2, "F4: verde no lugar novo (+2)")
	r = _roteiro([790], 0, false, _seq_finta())
	checar_igual(r[1], ["k790 0.0909 bloqueio"], "F5: o lugar velho já é vermelho")
	r = _roteiro([825, 850], 0, false, _seq_finta())
	j = r[0]
	checar_igual(r[1], ["k825 0.7273 verde", "k850 0.8182 bloqueio"], "F6: verde e vermelho")
	checar(j.pontos == 1 and j.perdidos == 1 and j.por_troca == [0, 1, 0], "F6: 2 - 1 = 1 ponto (troca 2: 1)")
	r = _roteiro([825, 870], 0, false, _seq_finta())
	j = r[0]
	checar_igual(r[1], ["k825 0.7273 verde", "k870 0.4545 jab"], "F7: verde e jab")
	checar(j.pontos == 3 and j.jabs == 1, "F7: 3 pontos")
	# caiu na finta com pontos: tira 1 e zera as marcas
	j = _md(0, false, _seq_finta())
	j.passo(825 * PASSO)
	checar(j.bater() == "verde" and j.pontos == 2, "finta: verde no 825")
	# na 1ª partida da vida a finta acontece no máximo 1 vez, em qualquer nível
	var maximo := 0
	for nivel in [0, 5]:
		for s in 30:
			var jj := MedidaLogica.new(mg.medida, nivel, _rng(100 + s), true)
			jj.passo(40.0)
			maximo = maxi(maximo, jj.fintas)
	checar(maximo <= 1, "1ª partida da vida: no máximo 1 finta (maior visto: %d)" % maximo)
	# troca 1 nunca finta
	var cedo := 0
	for s in 40:
		var jj := MedidaLogica.new(mg.medida, 5, _rng(500 + s), false)
		jj.passo(9.9)
		cedo += jj.fintas
	checar_igual(cedo, 0, "a troca 1 nunca finta (aula e fintas só da troca 2 em diante)")


# ---------------- D: DIRETO ----------------
func _teste_direto() -> void:
	var r := _no_centro(0)
	var j: MedidaLogica = r[0]
	checar_igual(r[1].slice(0, 4), ["#1 k133 c0.60 verde m1 p2", "#2 k193 c0.30 verde m2 p4", "#3 k248 c0.70 carregou m3 p6", "#4 k298 c0.40 direto m0 p14"], "D1: o ciclo verde, verde, carregou, DIRETO = 14")
	checar(r[1][4].begins_with("#5 k389 c0.75 verde m1 p16"), "D1: o 5º depois da queda de 1,5 s: %s" % r[1][4])
	checar(j.pontos == 98 and j.por_troca == [28, 32, 38] and j.verdes == 28 and j.diretos == 7 and j.fintas == 0 and j.indice == 30 and j.venceu() and absf(j.nota() - 1.0) < 1.0e-9, "D1: 98 pontos (28/32/38), 7 DIRETOS, 30 brechas, META %s" % str([j.pontos, j.por_troca, j.verdes, j.diretos, j.fintas, j.indice]))
	r = _no_centro(5)
	j = r[0]
	checar_igual(r[1][3], "#4 k258 c0.40 direto m0 p14", "D2: nível 5, DIRETO no 258")
	checar(j.pontos == 98 and j.por_troca == [28, 32, 38] and j.verdes == 28 and j.diretos == 7 and j.fintas == 1 and j.indice == 29, "D2: nível 5: 98 pontos, 7 DIRETOS, 1 finta lida, 29 brechas %s" % str([j.pontos, j.fintas, j.indice]))
	r = _no_centro(0, true)
	j = r[0]
	checar_igual(r[1][3], "#4 k347 c0.40 direto m0 p14", "D3: 1ª vez, DIRETO no 347")
	checar(j.pontos == 70 and j.por_troca == [20, 22, 28] and j.verdes == 20 and j.diretos == 5 and j.fintas == 1 and j.indice == 22, "D3: 1ª vez: 70 pontos (20/22/28), 5 DIRETOS, 1 finta %s" % str([j.pontos, j.por_troca, j.diretos, j.fintas, j.indice]))
	# o DIRETO vale 8, a queda dura 1,5 s e o relógio da troca corre
	j = _md()
	var k := 0
	var ev := ""
	var passos_queda := 0
	while j.fase != "fim" and k < 2000:
		if j.fase == "jogando" and j.momento == "brecha" and absf(j.p - float(j.b.c)) <= j._vel() * PASSO / 2.0 + 1.0e-9:
			ev = j.bater()
			if ev == "direto":
				break
		j.passo(PASSO)
		j.pegar_eventos()
		k += 1
	checar(ev == "direto" and j.momento == "queda" and j.pontos == 14 and j.ultimo_golpe.pts == 8 and j.ultimo_golpe.strike == "heavy" and j.ultimo_golpe.zona == "direto", "DIRETO: 8 pontos, queda, golpe heavy")
	var t0 := j.t
	while j.momento == "queda" and passos_queda < 200:
		if passos_queda == 10:
			checar_igual(j.bater(), "", "na queda o clique é ignorado")
		j.passo(PASSO)
		passos_queda += 1
	checar(absf((j.t - t0) - 1.5) < 0.03, "a queda dura 1,5 s e o relógio da troca corre (%.2f s)" % (j.t - t0))
	# amarelo e vermelho apagam a carga ("3 verdes seguidos")
	j = _md()
	j.passo(130 * PASSO)
	j.bater()
	j.bater()
	checar_igual(j.marcas, 1, "uma marca")
	j.passo(30 * PASSO)  # ponteiro em 0,9091 (vermelho)
	j.bater()
	checar_igual(j.marcas, 0, "o vermelho apaga as marcas")
	j = _md()
	j.passo(122 * PASSO)
	j.marcas = 3
	j.bater()  # jab com carga cheia
	checar(j.marcas == 0 and j.diretos == 0 and j.jabs == 1, "o jab apaga a carga cheia (sem DIRETO)")
	# as marcas passam de uma troca para a outra
	j = _md()
	j.marcas = 2
	j.passo(620 * PASSO)
	checar_igual(j.marcas, 2, "as marcas passam pelo intervalo")


# ---------------- estado e eventos ----------------
func _teste_estado_e_eventos() -> void:
	var j := _md()
	checar_igual(j.pegar_eventos(), ["brecha"], "evento brecha na criação")
	j.passo(130 * PASSO)
	var ev := j.bater()
	var e: Dictionary = j.estado()
	checar(ev == "verde" and e.pontos == 2 and e.marcas == 1 and e.marcas_max == 3 and e.momento == "pausa" and not e.carregado, "verde: estado")
	checar(e.ultimo_golpe.zona == "verde" and e.ultimo_golpe.strike == "hook" and e.ultimo_golpe.pts == 2 and absf(e.ultimo_golpe.c - 0.60) < 1.0e-9, "ultimo_golpe do verde (c 0,60 = gancho)")
	checar_igual(j.pegar_eventos(), ["verde"], "evento verde")
	j.passo(0.5)
	e = j.estado()
	checar(e.momento == "brecha" and not e.aula and e.fase == "jogando" and e.troca == 1 and e.trocas == 3 and e.meta == 58, "depois da pausa sai a brecha seguinte")
	checar("brecha" in j.pegar_eventos(), "evento brecha")
	# golpe do corpo: brecha na metade esquerda
	j = _md()
	# via robô: o 2º verde é c 0,30
	var r := _no_centro(0)
	checar(str(r[1][1]).contains("c0.30 verde"), "o 2º verde é o de c 0,30")
	j = _md()
	var k := 0
	var visto := false
	while k < 400 and not visto:
		if j.fase == "jogando" and j.momento == "brecha" and absf(j.p - float(j.b.c)) <= j._vel() * PASSO / 2.0 + 1.0e-9:
			j.bater()
			if j.verdes == 2:
				visto = true
				checar(j.ultimo_golpe.strike == "body_shot", "brecha na metade esquerda: body_shot")
		j.passo(PASSO)
		k += 1
	# amarelo = jab; piscando no estado
	j = _md(0, false, _seq_finta())
	j.passo(743 * PASSO)
	checar(j.estado().piscando and j.estado().momento == "finta", "estado: verde piscando na finta")
	checar("finta" in j.pegar_eventos(), "evento finta")
	j.passo(0.40)
	checar(not j.estado().piscando and absf(j.estado().brecha.c - 0.75) < 1.0e-9, "o verde reaparece em c2")
	checar("reaparece" in j.pegar_eventos(), "evento reaparece")
	# fim
	j = _md()
	j.passo(40.0)
	checar("fim" in j.pegar_eventos() and j.fase == "fim", "evento fim")
	var res := j.resultado()
	checar(res.pontos == 0 and res.meta == 58 and not res.venceu and absf(res.nota - 0.25) < 1.0e-9 and res.por_troca == [0, 0, 0] and res.has("perdidos"), "resultado()")


# ---------------- sorteio com três tipos ----------------
func _teste_sorteio_puro() -> void:
	var g := _novo("p2e_sorteio", "boxing")
	var t := ["spar", "medida", "demo"]
	checar_igual(g.convite_sortear(t, "", 0, false, 0.24), "spar", "M1")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.26), "medida", "M2")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.51), "demo", "M3")
	checar_igual(g.convite_sortear(t, "medida", 1, false, 0.20), "spar", "M4")
	checar_igual(g.convite_sortear(t, "medida", 1, false, 0.30), "medida", "M5")
	checar_igual(g.convite_sortear(t, "", 0, true, 0.00), "demo", "M6: AQUECIDO tira os dois")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.30), "spar", "M7: S8 por vaga")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.70), "medida", "M8")
	checar_igual(g.convite_sortear(t, "medida", 2, false, 0.40), "demo", "M9: a vaga de treino saiu 2 vezes")
	checar_igual(g.convite_sortear(t, "spar", 1, false, 0.40), "demo", "M10")
	checar_igual(g.convite_sortear(t, "spar", 2, false, 0.10), "demo", "vaga de treino 2 vezes (Choque): a Na Medida também sai")
	checar_igual(g.convite_vaga("medida"), "train", "vaga da Na Medida")
	var tp := ["spar", "pads", "demo"]
	checar_igual(g.convite_sortear(tp, "", 0, false, 0.26), "pads", "o Aparador do Muay Thai segue como na P2d")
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
	var g := _novo("p2e_ident", "bjj")
	var r := _rng(99)
	var iguais := 0
	var n := 30000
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
	checar_igual(iguais, n, "quem não é do Boxe: sorteio idêntico ao da main em %d sorteios" % n)
	# Boxe: a VAGA que sai é a mesma da main (Na Medida conta como Choque), com as mesmas u
	var mesmas := 0
	var total := 0
	var tres := 0
	for c in 2000:
		var ua := ""
		var sa := 0
		var ub := ""
		var sb := 0
		var w := false
		var hist: Array = []
		for i in 12:
			var u := r.randf()
			var ka := _sortear_main(["spar", "demo"], ua, sa, w, u)
			var kb: String = g.convite_sortear(["spar", "medida", "demo"], ub, sb, w, u)
			total += 1
			mesmas += 1 if ka == ("spar" if kb == "medida" else kb) else 0
			sa = sa + 1 if ka == ua else 1
			ua = ka
			sb = sb + 1 if (ub != "" and g.convite_vaga(kb) == g.convite_vaga(ub)) else 1
			ub = kb
			hist.append(kb)
			if hist.size() >= 3:
				var v3: Array = hist.slice(-3).map(func(x): return g.convite_vaga(str(x)))
				if v3[0] == v3[1] and v3[1] == v3[2]:
					tres += 1
			if ka == "spar" and r.randf() < 0.7:
				w = true
			elif w and r.randf() < 0.5:
				w = false
	checar_igual(mesmas, total, "Boxe: a mesma vaga que a main em %d convites" % total)
	checar_igual(tres, 0, "Boxe: nunca 3 da mesma vaga seguidos (S8)")
	# Choque e Na Medida dividem a vaga meio a meio
	var cs := 0
	var cm := 0
	for i in 10000:
		var k: String = g.convite_sortear(["spar", "medida", "demo"], "", 0, false, r.randf())
		cs += 1 if k == "spar" else 0
		cm += 1 if k == "medida" else 0
	checar(absi(cs - cm) < 400 and cs > 2000, "Choque e Na Medida ~22%% cada (%d / %d de 10000)" % [cs, cm])
	_liberar(g)


# ---------------- elegibilidade, convites no jogo, ritmo ----------------
func _elegiveis(g: Node) -> Array:
	var e: Array = []
	for k in g.minigames.draw.kinds:
		if g._treino._elegivel(str(k)):
			e.append(str(k))
	return e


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
	var g := _novo("p2e_eleg_bx", "boxing")
	checar_igual(_elegiveis(g), ["spar", "medida", "demo"], "Boxe: Choque, Na Medida, Demonstração")
	var r := _abrir_n(g, 12)
	var seq: Array = r[0]
	var quando_bx: Array = r[1]
	checar("medida" in seq and "spar" in seq and "demo" in seq, "Boxe vê os três tipos %s" % str(seq))
	checar(not ("pads" in seq), "Boxe nunca recebe o Aparador")
	var tres := false
	for i in range(2, seq.size()):
		tres = tres or (g.convite_vaga(seq[i]) == g.convite_vaga(seq[i - 1]) and g.convite_vaga(seq[i]) == g.convite_vaga(seq[i - 2]))
	checar(not tres, "nunca 3 da mesma vaga seguidos %s" % str(seq))
	_liberar(g)
	var h := _novo("p2e_eleg_jj", "bjj")
	checar_igual(_elegiveis(h), ["spar", "pegada", "demo"], "Jiu-jitsu: Choque, Pegada (P2f), sem Aparador e sem Na Medida")
	var rj := _abrir_n(h, 12)
	checar(not ("medida" in rj[0]) and not ("pads" in rj[0]), "JJ nunca recebe os convites das artes")
	checar_igual(rj[1], quando_bx, "ritmo: os mesmos instantes de convite com e sem Boxe")
	# a vaga que sai é a mesma (Na Medida = Choque)
	checar_igual(seq.map(func(x): return g_vaga(str(x))), rj[0].map(func(x): return g_vaga(str(x))), "mesmas vagas que o Jiu-jitsu (a main) nos 12 convites")
	_liberar(h)
	var mt := _novo("p2e_eleg_mt", "muay_thai")
	checar_igual(_elegiveis(mt), ["spar", "pads", "demo"], "Muay Thai: Choque, Aparador, Demonstração")
	_liberar(mt)
	var s := _novo("p2e_eleg_sem", "")
	checar_igual(_elegiveis(s), ["demo"], "sem arte: só a Demonstração")
	_liberar(s)
	var m := _novo("p2e_eleg_off", "boxing")
	m.minigames.medida = {}
	checar_igual(_elegiveis(m), ["spar", "demo"], "bloco medida vazio: Na Medida não é elegível (como a main)")
	_liberar(m)
	# IR
	var a := _novo("p2e_ir", "boxing")
	a.indice_escada = 4
	a.convite["open"] = "medida"
	a.convite["open_since"] = a.convite.room_s
	a.tick(0.01)
	a._balao = {}
	checar_igual(a.convite_visivel(), "medida", "balão do Na Medida")
	var info: Dictionary = a.convite_ir()
	checar(info.kind == "medida" and info.variant == "medida" and info.level == 4 and info.countdown_s == 2.0 and info.rounds == 3 and info.round_s == 10.0 and info.goal == 58, "IR devolve o minigame")
	checar(info.first_time and info.duration_s == 30.0 and info.rumor_text == "", "IR: 1ª vez, 30 s, sem boato")
	checar(a.treino_jogo() is MedidaLogica and a.treino_fora == "medida", "treino_jogo é o Na Medida")
	checar(absf(a.treino_jogo().estado().contagem - 2.0) < 1.0e-9, "contagem de 2 s")
	checar(a.treino_jogo().estado().primeira_vez, "1ª partida da vida: primeira_vez")
	for i in 30:
		a.tick(0.1)
	checar(a.treino_jogo().t > 0.5, "o tick do GameState passou o tempo do minigame")
	checar(not a.sala_ativa(), "durante a partida a sala não anda")
	_liberar(a)


func g_vaga(k: String) -> String:
	return "train" if k == "spar" or k == "medida" or k == "pads" or k == "pegada" else k


# ---------------- prêmio ----------------
func _jogar_ate_fim(g: Node) -> void:
	var k := 0
	while g.treino_jogo().fase != "fim" and k < 1000:
		g.tick(0.1)
		k += 1


func _abrir_medida(g: Node) -> Dictionary:
	g.convite["open"] = "medida"
	g.convite["open_since"] = g.convite.room_s
	g.tick(0.01)
	g._balao = {}
	return g.convite_ir()


func _teste_premio() -> void:
	var g := _novo("p2e_premio", "boxing")
	g.indice_escada = 2
	_abrir_medida(g)
	var j: MedidaLogica = g.treino_jogo()
	j.pontos = 60
	j.verdes = 22
	j.diretos = 3
	_jogar_ate_fim(g)
	var ref: float = g.producao_total() + g.minigames.ref_clicks_per_s * g.por_clique()
	var p: Dictionary = g.treino_concluir()
	checar(p.kind == "medida" and p.venceu and p.pontos == 60 and p.meta == 58 and p.verdes == 22 and p.diretos == 3 and not p.saiu, "prêmio com META: campos")
	checar(p.has("jabs") and p.has("bloqueios") and p.has("perdidos") and p.has("fintas") and p.has("caiu_finta") and p.has("por_troca"), "prêmio traz jabs, bloqueios, perdidos, fintas, caiu_finta, por_troca")
	checar(absf(p.nota - 1.0) < 1.0e-9 and p.aquecido and not p.aquecido_ja and not p.sem_luta and p.fama == 0, "META: nota 1 e AQUECIDO novo")
	checar(absf(p.treino - 20.0 * ref) < 0.001 * maxf(1.0, p.treino) and p.treino > 0.0, "treino = 20 s x referência x nota")
	checar(not p.atributos.is_empty(), "atributos subiram (aparelho da arte)")
	checar(g.aquecido() and bool(g.convite.warm), "AQUECIDO guardado")
	checar_igual(g.treino_concluir(), p, "concluir de novo devolve o mesmo")
	checar_igual(g.partidas_jogadas("medida"), 1, "a partida conta em minigames_played.medida")
	g.treino_voltar()
	checar(g.treino_fora == "" and g.sala_ativa(), "VOLTAR devolve a sala")
	# 2ª partida: AQUECIDO já guardado, não acumula, e já não é a 1ª vez
	_abrir_medida(g)
	j = g.treino_jogo()
	checar(not j.estado().primeira_vez, "2ª partida: sem o 1,25")
	j.pontos = 58
	_jogar_ate_fim(g)
	p = g.treino_concluir()
	checar(p.venceu and not p.aquecido and p.aquecido_ja and not p.sem_luta, "META com AQUECIDO guardado: já guardado, sem bônus a mais")
	checar(absf(g.mult_aquecido() - 1.03) < 1.0e-9, "o bônus continua 3%, um só")
	g.treino_voltar()
	# SAIR sem META só treina; com META já batida leva o AQUECIDO
	var h := _novo("p2e_premio_sair", "boxing")
	_abrir_medida(h)
	h.treino_jogo().pontos = 10
	p = h.treino_concluir()
	checar(p.saiu and not p.venceu and not p.aquecido and p.treino > 0.0 and not h.aquecido(), "SAIR sem META: treino pelos pontos, sem AQUECIDO")
	checar(absf(p.nota - (0.25 + 0.75 * 10.0 / 58.0)) < 1.0e-9, "nota do SAIR pelos pontos feitos")
	checar_igual(h.partidas_jogadas("medida"), 1, "o SAIR também conta a partida")
	h.treino_voltar()
	_abrir_medida(h)
	h.treino_jogo().pontos = 59
	p = h.treino_concluir()
	checar(p.saiu and p.venceu and p.aquecido and h.aquecido(), "SAIR com a META já batida: AQUECIDO")
	h.treino_voltar()
	# o vermelho tirou pontos: o prêmio vê o total já descontado
	var k := _novo("p2e_premio_perdidos", "boxing")
	_abrir_medida(k)
	var jk: MedidaLogica = k.treino_jogo()
	jk.passo(2.5)
	jk.pontos = 2
	jk.b["c"] = 0.2
	jk.b["w"] = 0.1
	jk.p = 0.9
	checar_igual(jk.bater(), "bloqueio", "vermelho forçado")
	p = k.treino_concluir()
	checar(p.pontos == 1 and p.perdidos == 1 and p.bloqueios == 1 and absf(p.nota - (0.25 + 0.75 / 58.0)) < 1.0e-9, "prêmio com o vermelho: 1 ponto, perdidos 1")
	_liberar(k)
	# escada completa: sem luta
	var e := _novo("p2e_premio_fim", "boxing")
	e.indice_escada = e.lutas.adversarios.size()
	if e.escada_completa():
		_abrir_medida(e)
		e.treino_jogo().pontos = 60
		p = e.treino_concluir()
		checar(p.venceu and p.sem_luta and not p.aquecido and not e.aquecido(), "escada completa: sem luta, sem AQUECIDO")
	else:
		checar(true, "escada completa: não montável neste teste")
	_liberar(e)
	_liberar(h)
	_liberar(g)
	# o minigame usa só o _rng_treino
	var r1 := _novo("p2e_rng_a", "boxing")
	var r2 := _novo("p2e_rng_b", "boxing")
	r1.rng.seed = 5
	r2.rng.seed = 5
	_abrir_medida(r1)
	for i in 100:
		r1.tick(0.1)
	checar_igual(r1.rng.state, r2.rng.state, "o Na Medida nunca mexe no rng da luta")
	_liberar(r1)
	_liberar(r2)


# ---------------- save ----------------
func _teste_save() -> void:
	var pasta := pasta_limpa("p2e_save")
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.escolher_arte("boxing")
	g._gravar_marco("garage_saved", {}, false)
	g.convite["open"] = "medida"
	g.convite["last"] = "medida"
	g.convite["streak"] = 2
	g.convite["open_since"] = 0.0
	g.permanente["minigames_played"] = {"medida": 3}
	g.salvar()
	var json_ok := FileAccess.get_file_as_string(pasta.path_join("save.json"))
	var salvo = JSON.parse_string(json_ok)
	checar(salvo is Dictionary and int(salvo.get("version", 0)) == 13, "o save continua v13")
	_liberar(g)
	var h: Node = GameStateScript.new()
	h.inicializar(pasta, "res://data/config.json")
	h.autosave_ativo = false
	h.risco_hud_ativo = false
	checar_igual(h.arte_id, "boxing", "save: arte voltou")
	checar(h.convite.open == "medida" and h.convite.last == "medida" and h.convite.streak == 2, "save: open/last 'medida' e streak voltam")
	checar_igual(h.partidas_jogadas("medida"), 3, "save: minigames_played.medida volta")
	var v: Dictionary = h._treino.validar({"open": "medida", "last": "medida", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "medida", "validar: Boxe mantém open 'medida'")
	h.arte_id = "bjj"
	v = h._treino.validar({"open": "medida", "last": "medida", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "" and v.last == "medida", "validar: sem Boxe o open 'medida' vira vazio")
	h.arte_id = "muay_thai"
	v = h._treino.validar({"open": "medida", "last": "", "streak": 0, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "", "validar: Muay Thai também não tem Na Medida")
	h.arte_id = "boxing"
	# save da main de Boxe: last spar, streak 2 -> o próximo não é da vaga de treino
	h.convite["last"] = "spar"
	h.convite["streak"] = 2
	h.convite["warm"] = false
	checar_igual(h._treino._escolher(), "demo", "save da main com last spar x2: o próximo é a Demonstração")
	h.convite["last"] = "medida"
	h.convite["streak"] = 2
	checar_igual(h._treino._escolher(), "demo", "last medida x2: o próximo é a Demonstração")
	h.convite["last"] = "demo"
	h.convite["streak"] = 1
	checar(h._treino._escolher() in ["spar", "medida", "demo"], "escolher devolve um elegível")
	_liberar(h)


# ---------------- textos ----------------
func _teste_textos() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_texts.json"))
	for k in ["medida_name", "medida_tip", "medida_round", "medida_break", "medida_count", "medida_charged", "medida_hit_body", "medida_hit_head",
			"medida_jab", "medida_block", "medida_penalty", "medida_feint", "medida_feinted", "medida_direto", "medida_reward_title",
			"medida_reward_title_meta", "medida_reward_title_zero", "medida_result_line", "warm_kept", "pads_warm_kept"]:
		checar(t.has(k) and str(t[k]) != "", "texto " + k)
	for k in ["invite_medida", "medida_count_osmar", "medida_block_shout"]:
		checar(t.get(k, null) is Array and t[k].size() == 3, "lista de 3: " + k)
	checar_igual(t.medida_penalty, "-{n}", "medida_penalty é só o número")
	checar_igual(t.warm_kept, t.pads_warm_kept, "warm_kept é alias de pads_warm_kept")
	checar_igual(t.medida_count_osmar[0], "um...", "contagem do Osmar começa em 'um...'")
