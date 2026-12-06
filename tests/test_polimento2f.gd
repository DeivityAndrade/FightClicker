extends "res://tests/test_base.gd"
## Polimento 2f: Pegada (Jiu-jitsu) e o sorteio com a Pegada na vaga de treino.
## Referência: docs/fases/polimento2f-design.md §7 (T1-T2, C1-C3, R1-R3, G1-G10) e tools/sim/polimento2f_sim.py (`casos`).
## Tudo em pastas de user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const PASSO := 0.02

var mg: MinigamesData


func rodar_testes() -> void:
	mg = MinigamesData.carregar()
	_teste_dados()
	_teste_centro_e_movimentos()
	_teste_tempo_e_faixa()
	_teste_casos()
	_teste_robos()
	_teste_estado_e_eventos()
	_teste_entradas()
	_teste_receitas_do_verificador()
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


# 6 movimentos do design §7 repetidos até 128: (ut, ud, ux).
func _seq_casos() -> Array:
	var base := [[0.80, 0.0, 1.0], [0.30, 0.5, 1.0], [0.75, 1.0, 0.0], [0.20, 0.0, 1.0], [0.60, 0.5, 1.0], [0.15, 1.0, 1.0]]
	var s: Array = []
	while s.size() < 128:
		for x in base:
			s.append({"ut": x[0], "ud": x[1], "ux": x[2]})
	return s.slice(0, 128)


func _pg(nivel: int = 0, primeira: bool = false) -> PegadaLogica:
	return PegadaLogica.new(mg.pegada, nivel, _rng(1), primeira, _seq_casos())


# Roteiro: `segura` = lista de [ini, fim): segurar(true) antes do passo ini, segurar(false) antes do passo fim (o passo k é a k-ésima
# chamada de passo(0.02), contada de 0). Devolve [j, eventos "nome@k", passos].
func _roteiro(segura: Array, nivel: int = 0, primeira: bool = false, limite: int = 6000) -> Array:
	var j := _pg(nivel, primeira)
	var ev: Array = []
	var k := 0
	while j.fase != "fim" and k < limite:
		for par in segura:
			if k == int(par[0]):
				j.segurar(true)
			if k == int(par[1]):
				j.segurar(false)
		j.passo(PASSO)
		for e in j.pegar_eventos():
			ev.append("%s@%d" % [e, k])
		k += 1
	return [j, ev, k]


# Robô exato do design (R1): segura se (encaixe - centro da faixa) - 0,25 x v > -0,02, em todo passo jogando.
func _robo(nivel: int = 0, primeira: bool = false) -> Array:
	var j := _pg(nivel, primeira)
	var ev: Array = []
	var k := 0
	while j.fase != "fim" and k < 6000:
		if j.fase == "jogando":
			j.segurar((j.m - (j.y + j.h / 2.0)) - 0.25 * j.v > -0.02)
		j.passo(PASSO)
		for e in j.pegar_eventos():
			if e != "escapada":
				ev.append("%s@%d" % [e, k])
		k += 1
	return [j, ev, k]


func _perto(a: float, b: float, tol: float = 1.0e-4) -> bool:
	return absf(a - b) <= tol


# ---------------- dados ----------------
func _teste_dados() -> void:
	checar(not mg.pegada.is_empty() and not mg.vazio, "bloco pegada carregado")
	checar_igual(mg.pegada.levels.size(), 6, "6 níveis")
	checar_igual([mg.pegada.rounds, mg.pegada.wins_needed, mg.pegada.goal, mg.pegada.positions, mg.pegada.moves_drawn], [3, 2, 6, 3, 128], "rounds, wins_needed, goal, positions, moves_drawn")
	checar_igual(mg.pegada.pos_speed, [1.0, 1.1, 1.2], "pos_speed")
	checar(_perto(float(mg.pegada.grip_s), 0.30, 1.0e-9) and _perto(float(mg.pegada.sweep_s), 0.80, 1.0e-9), "grip_s 0,30 e sweep_s 0,80")
	checar_igual(mg.invite.kinds.pegada.art, "bjj", "o convite da Pegada é só do Jiu-jitsu")
	checar_igual(mg.draw.kinds.pegada.slot, "train", "pegada na vaga train")
	checar(mg.draw.kinds.pegada.gives_warm, "pegada dá AQUECIDO")
	checar_igual(mg.draw.kinds.keys(), ["spar", "pads", "medida", "pegada", "demo"], "ordem do sorteio: spar, pads, medida, pegada, demo")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	DirAccess.make_dir_recursive_absolute("user://test/")
	var tmp := "user://test/minigames_p2f.json"
	d.pegada.goal = 5000
	d.pegada.v_max = 99.0
	d.pegada.levels[0].band_h = 0.0
	d.pegada.wins_needed = 7
	escrever(tmp, JSON.stringify(d))
	var r := MinigamesData.carregar(tmp)
	checar(r.pegada.goal == 99 and r.pegada.v_max == 10.0 and r.pegada.levels[0].band_h == 0.05 and r.pegada.wins_needed == 3, "números fora da faixa são recortados (wins_needed até rounds)")
	d.pegada = mg.pegada.duplicate(true)
	d.pegada.erase("grip_s")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.pegada.is_empty() and not r.spar.is_empty() and not r.demo.is_empty() and not r.pads.is_empty() and not r.medida.is_empty(), "campo faltando desliga só a Pegada")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.pegada.m_min = 0.95
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).pegada.is_empty(), "m_min >= m_max desliga a Pegada")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.pegada.pos_speed = [1.0]
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).pegada.is_empty(), "pos_speed com menos linhas que positions desliga a Pegada")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.pegada.erase("aula")
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).pegada.is_empty(), "sem aula desliga a Pegada")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.pegada.fill_s = 0.0
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(not r.pegada.is_empty() and r.pegada.fill_s > 0.0, "fill_s nunca é 0")
	# B6: tempos absurdos voltam ao padrão (não viram 0 nem 120 s)
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.pegada.round_s = 0.0
	d.pegada.countdown_s = 1.0e9
	d.pegada.break_s = -3.0
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(not r.pegada.is_empty() and r.pegada.round_s == 12.0 and r.pegada.countdown_s == 2.0 and r.pegada.break_s == 1.5, "B6: round_s 0, countdown 1e9 e break negativo voltam ao padrão")
	d.pegada.round_s = 30.0
	d.pegada.countdown_s = 3.0
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.pegada.round_s == 30.0 and r.pegada.countdown_s == 3.0, "B6: valores razoáveis são mantidos")
	d = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.erase("pegada")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.pegada.is_empty() and not r.spar.is_empty(), "sem o bloco, a Pegada some e o resto fica")


# ---------------- centro_de e movimentos sorteados ----------------
func _teste_centro_e_movimentos() -> void:
	var G: Dictionary = mg.pegada
	checar(_perto(PegadaLogica.centro_de(G, 0.0, -1.0), 0.10, 1.0e-9), "centro_de(0, sem anterior) = 0,10")
	checar(_perto(PegadaLogica.centro_de(G, 1.0, -1.0), 0.90, 1.0e-9), "centro_de(1, sem anterior) = 0,90")
	checar(_perto(PegadaLogica.centro_de(G, 0.5, 0.45), 0.875, 1.0e-9), "centro_de(0,5, ant 0,45) = 0,875")
	checar(_perto(PegadaLogica.centro_de(G, 0.0, 0.45), 0.85, 1.0e-9), "centro_de(0, ant 0,45) = 0,85")
	checar(_perto(PegadaLogica.centro_de(G, 0.99, 0.45), 0.8995, 1.0e-4), "centro_de(0,99, ant 0,45) = 0,8995")
	checar(_perto(PegadaLogica.centro_de(G, 0.5, 0.80), 0.25, 1.0e-9), "centro_de(0,5, ant 0,80) = 0,25")
	var s1 := PegadaLogica.movimentos_de(G, _rng(7))
	var s2 := PegadaLogica.movimentos_de(G, _rng(7))
	checar_igual(s1, s2, "mesma semente, mesmos movimentos")
	checar_igual(s1.size(), 128, "128 movimentos sorteados")
	var ok := true
	for g in s1:
		ok = ok and g.ut >= 0.0 and g.ut < 1.0 and g.ud >= 0.0 and g.ud < 1.0 and g.ux >= 0.0 and g.ux < 1.0
	checar(ok, "ut, ud, ux em [0, 1)")
	# 3 randf() por movimento
	var ra := _rng(3)
	var rb := _rng(3)
	PegadaLogica.movimentos_de(G, ra)
	for i in 128 * 3:
		rb.randf()
	checar_igual(ra.state, rb.state, "exatamente 3 randf() por movimento")
	var p1 := PegadaLogica.new(G, 2, _rng(11), false)
	var p2 := PegadaLogica.new(G, 2, _rng(11), false)
	for i in 900:
		p1.segurar(i % 40 < 20)
		p2.segurar(i % 40 < 20)
		p1.passo(PASSO)
		p2.passo(PASSO)
	checar(p1.m == p2.m and p1.y == p2.y and p1.indice == p2.indice and p1.indice >= 1, "determinístico com o mesmo rng")


# ---------------- T: tempo e faixa ----------------
func _teste_tempo_e_faixa() -> void:
	# T1: sem entrada
	var r := _roteiro([])
	var j: PegadaLogica = r[0]
	var ev: Array = r[1]
	var raspou: Array = ev.filter(func(e): return str(e).begins_with("raspou@"))
	checar_igual(r[2], 1375, "T1: a partida acaba em 1.375 passos")
	checar_igual(raspou[0], "raspou@142", "T1: 1º raspou no passo 142 (a faixa caiu da aula)")
	var dif := true
	for i in range(1, 8):
		dif = dif and int(str(raspou[i]).split("@")[1]) - int(str(raspou[i - 1]).split("@")[1]) == 72
	checar(dif, "T1: raspa a cada 72 passos (0,64 s de barra + 0,8 s de pausa)")
	checar("tempo@699" in ev and "rodada_dele@699" in ev, "T1: rodada 1 acaba no passo 699 (TEMPO, dele) %s" % str(ev.filter(func(e): return str(e).begins_with("tempo"))))
	checar(j.vitorias == 0 and j.derrotas == 2 and j.raspadas == 16 and j.pontos() == 0 and j.subidas == 0, "T1: 0 a 2, 16 raspadas, 0 pontos")
	checar(_perto(j.nota(), 0.25, 1.0e-9) and not j.venceu() and not j.saiu, "T1: nota 0,25")
	# marcos de fase
	var m := _pg()
	var marcos: Array = []
	var k := 0
	while m.fase != "fim" and k < 3000:
		var f0 := m.fase
		var r0 := m.rodada
		m.passo(PASSO)
		if m.fase != f0 or m.rodada != r0:
			marcos.append("k%d %s>%s r%d" % [k, f0, m.fase, m.rodada])
		k += 1
	checar_igual(marcos.slice(0, 4), ["k99 contagem>jogando r1", "k699 jogando>intervalo r2", "k774 intervalo>jogando r2", "k1374 jogando>fim r2"], "T1: marcos (contagem 99, rodada 1 até 699, intervalo até 774, fim no 1.374: 1.375 passos)")
	# T2: segura do passo 100 ao 129; (pé da faixa, velocidade, encaixe, barra)
	var q := _pg()
	var esperado := {99: [0.295, 0.0, 0.45, 0.40], 100: [0.2974, 0.12, 0.45, 0.40], 105: [0.3454, 0.72, 0.45, 0.40],
		110: [0.4510, 1.20, 0.45, 0.3875], 129: [0.69, 0.0, 0.45, 0.15], 130: [0.688, -0.10, 0.45, 0.1375], 140: [0.558, -1.10, 0.45, 0.0125]}
	var visto := {}
	for kk in 141:
		q.segurar(kk >= 100 and kk < 130)
		q.passo(PASSO)
		if esperado.has(kk):
			visto[kk] = [q.y, q.v, q.m, q.barra]
	for kk in esperado:
		var a: Array = esperado[kk]
		var b: Array = visto[kk]
		checar(_perto(a[0], b[0]) and _perto(a[1], b[1]) and _perto(a[2], b[2]) and _perto(a[3], b[3]), "T2: depois do passo %d (pé, v, encaixe, barra) = %s, veio %s" % [kk, str(a), str(b)])
	# a faixa nunca sai de [0, 1 - h]
	var z := _pg(5)
	var fora := false
	for kk in 1200:
		z.segurar((kk / 37) % 2 == 0)
		z.passo(PASSO)
		fora = fora or z.y < -1.0e-12 or z.y > 1.0 - z.h + 1.0e-12
	checar(not fora, "a faixa nunca sai de [0, 1 - h]")
	# passo(14,0) = 700 passos de 0,02
	var a1 := _pg()
	var b1 := _pg()
	for i in 700:
		a1.passo(PASSO)
	b1.passo(14.0)
	checar(absf(a1.t - b1.t) < 1.0e-9 and a1.raspadas == b1.raspadas and absf(a1.y - b1.y) < 1.0e-9 and a1.rodada == b1.rodada, "passo(14,0) = 700 passos de 0,02")
	# 1ª vez mais lenta; nível 5 mais estreito e rápido
	checar(_perto(_pg(0)._vel_m(false), 0.45, 1.0e-9) and _perto(_pg(5)._vel_m(false), 0.48, 1.0e-9), "velocidade do encaixe por nível")
	checar(_perto(_pg(0, true)._vel_m(false), 0.45 / 1.25, 1.0e-9), "1ª partida da vida: encaixe 25% mais lento")
	checar(_perto(_pg(0)._vel_m(true), 0.45 * 1.7, 1.0e-9), "escapada x1,7")
	checar(_perto(_pg(0).h, 0.31, 1.0e-9) and _perto(_pg(5).h, 0.30, 1.0e-9), "faixa 0,31 -> 0,30")


# ---------------- C e eventos ----------------
func _teste_casos() -> void:
	var r := _roteiro([])
	var ev: Array = r[1]
	checar("raspou@142" in ev and "raspou@214" in ev and "raspou@286" in ev, "C1: raspou nos passos 142, 214, 286")
	checar("escapada@399" in ev, "C1: escapada no passo 399")
	# C1 detalhes do estado nos raspou
	var j := _pg()
	var k := 0
	var detalhe := {}
	while j.fase != "fim" and k < 300:
		j.passo(PASSO)
		for e in j.pegar_eventos():
			if e == "raspou":
				detalhe[k] = [j.y, j.y + j.h, j.m]
		k += 1
	checar(detalhe.has(142) and _perto(detalhe[142][0], 0.0) and _perto(detalhe[142][1], 0.31) and _perto(detalhe[142][2], 0.45), "C1: k142 raspou, faixa 0-0,31, encaixe 0,45")
	checar(detalhe.has(214) and _perto(detalhe[214][2], 0.738, 1.0e-3), "C1: k214 raspou, encaixe 0,738")
	checar(detalhe.has(286) and _perto(detalhe[286][2], 0.795, 1.0e-3), "C1: k286 raspou, encaixe 0,795")
	# C2: segura sempre
	r = _roteiro([[100, 99999]])
	j = r[0]
	checar("raspou@141" in r[1] and "raspou@213" in r[1], "C2: raspou no 141 e no 213")
	checar(j.vitorias == 0 and j.derrotas == 2 and j.raspadas == 15 and _perto(j.nota(), 0.25, 1.0e-9), "C2: 0 a 2, 15 raspadas, nota 0,25")
	j = _pg()
	k = 0
	while k < 214:
		j.segurar(true)
		j.passo(PASSO)
		if k == 141:
			checar(_perto(j.y, 0.69) and _perto(j.y + j.h, 1.0) and _perto(j.m, 0.45), "C2: k141 faixa 0,69-1,0, encaixe 0,45")
		if k == 213:
			checar(_perto(j.m, 0.322, 1.0e-3), "C2: k213 encaixe 0,322 (fugiu para baixo)")
		k += 1
	# C3: segura do 100 ao 111
	r = _roteiro([[100, 112]])
	j = r[0]
	checar("raspou@153" in r[1], "C3: raspou no passo 153 (subiu e desceu de novo)")
	checar(j.vitorias == 0 and j.derrotas == 2 and j.raspadas == 16, "C3: 0 a 2, 16 raspadas")
	j = _pg()
	k = 0
	while k < 154:
		j.segurar(k >= 100 and k < 112)
		j.passo(PASSO)
		if k == 153:
			checar(_perto(j.y, 0.019, 2.0e-3) and _perto(j.y + j.h, 0.329, 2.0e-3), "C3: k153 faixa 0,019-0,329")
		k += 1


func _teste_robos() -> void:
	var r := _robo(0)
	var j: PegadaLogica = r[0]
	var ev: Array = r[1]
	checar_igual(ev.filter(func(e): return str(e).begins_with("subiu") or str(e).begins_with("finalizou") or str(e).begins_with("raspou")).slice(0, 8),
		["subiu@161", "subiu@248", "finalizou@373", "raspou@480", "subiu@584", "subiu@671", "finalizou@758"], "R1: sequência do robô exato")
	checar(j.vitorias == 2 and j.derrotas == 0 and j.pontos() == 6 and j.subidas == 6 and j.raspadas == 1 and j.venceu(), "R1: 2 a 0, 6 pontos, 6 subidas, 1 raspada, META")
	checar(_perto(j.nota(), 1.0, 1.0e-9) and _perto(j.t, 11.68, 0.015) and _perto(j.dentro_s, 7.98, 0.015) and r[2] == 759, "R1: nota 1, t 11,68, dentro 7,98 s, fim no passo 758")
	r = _robo(5)
	j = r[0]
	var sf: Array = r[1].filter(func(e): return str(e).begins_with("subiu") or str(e).begins_with("finalizou") or str(e).begins_with("raspou"))
	checar_igual(sf, ["subiu@161", "subiu@248", "finalizou@539", "subiu@712", "subiu@799", "finalizou@937"], "R2: nível 5")
	checar(j.vitorias == 2 and j.derrotas == 0 and j.raspadas == 0 and _perto(j.t, 15.26, 0.015), "R2: 2 a 0, 0 raspadas, t 15,26")
	r = _robo(0, true)
	j = r[0]
	sf = r[1].filter(func(e): return str(e).begins_with("subiu") or str(e).begins_with("finalizou") or str(e).begins_with("raspou"))
	checar_igual(sf, ["subiu@161", "subiu@248", "finalizou@335", "subiu@478", "subiu@565", "finalizou@652"], "R3: nível 0, 1ª partida da vida")
	checar(j.vitorias == 2 and _perto(j.t, 9.56, 0.015), "R3: fim com t 9,56")


func _teste_estado_e_eventos() -> void:
	var j := _pg()
	var e: Dictionary = j.estado()
	checar(e.fase == "contagem" and e.aula and e.encaixe_estado == "aula" and _perto(e.encaixe, 0.45) and _perto(e.faixa.y, 0.295) and _perto(e.faixa.h, 0.31), "criação: aula, encaixe em 0,45 e faixa em volta dele")
	checar(e.dentro and e.posicao == 0 and e.posicoes == 3 and _perto(e.barra, 0.40) and e.rodada == 1 and e.rodadas == 3 and e.meta == 2, "criação: dentro, guarda, barra 0,40, rodada 1/3, meta 2")
	checar(not e.encaixou and e.momento == "luta" and e.ultimo_dono == "" and e.rodada_fechada == 0, "criação: ainda não encaixou")
	checar_igual(j.pegar_eventos(), [], "sem eventos na criação")
	# a aula: encaixe parado até 2,5 s; faixa cai e o encaixe sai
	j.passo(1.9)
	checar(j.fase == "contagem", "contagem de 2 s")
	j.passo(0.6)
	e = j.estado()
	checar(e.fase == "jogando" and e.aula and _perto(e.encaixe, 0.45), "VAI: a aula segue com o encaixe parado")
	# encaixou: só com firme >= grip_s seguidos dentro; então a barra enche (o robô exato prende o encaixe antes da 1ª subida)
	var q := _pg()
	var visto_encaixou := false
	var antes_ok := true
	for kk in 161:
		if q.fase == "jogando":
			q.segurar((q.m - (q.y + q.h / 2.0)) - 0.25 * q.v > -0.02)
		q.passo(PASSO)
		var eq: Dictionary = q.estado()
		antes_ok = antes_ok and (not eq.encaixou or q.firme >= 0.30 - 1.0e-6)
		visto_encaixou = visto_encaixou or (eq.encaixou and eq.barra > 0.40)
	checar(visto_encaixou and antes_ok, "encaixou só com firme >= grip_s, e então a barra enche")
	# raspou: pose, pausa e depois volta; evento
	var s := _pg()
	s.passo(143 * PASSO)
	checar(s.momento == "raspou" and s.estado().momento == "raspou" and s.raspadas == 1 and s.pos == 0 and _perto(s.barra, 0.40), "raspou: pausa, na guarda fica na guarda, barra a 0,40")
	checar("raspou" in s.pegar_eventos(), "evento raspou")
	var y0 := s.y
	var m0 := s.m
	s.segurar(true)
	s.passo(0.5)
	checar(s.y == y0 and s.m == m0, "na pausa da raspada tudo fica parado")
	s.passo(0.4)
	checar(s.momento == "luta", "a pausa da raspada acaba (0,8 s)")
	# subiu: pausa de 0,5 s
	var u: PegadaLogica = _robo(0)[0]
	checar(u.vitorias == 2, "robô vence (base para os próximos)")
	var w := _pg()
	var ks := 0
	while ks < 400:
		w.segurar((w.m - (w.y + w.h / 2.0)) - 0.25 * w.v > -0.02 if w.fase == "jogando" else false)
		w.passo(PASSO)
		if "subiu" in w.pegar_eventos():
			break
		ks += 1
	checar_igual(ks, 161, "subiu no passo 161")
	e = w.estado()
	checar(e.momento == "passou" and e.posicao == 1 and _perto(e.barra, 0.40) and e.subidas == 1 and e.pontos == 1, "subiu: passagem, posição 1, barra 0,40, 1 ponto")
	w.passo(0.52)
	checar(w.momento == "luta", "a pausa da passagem acaba (0,5 s)")
	# rodada nova: faixa no pé, posição e barra zeradas, encaixe sai andando; o letreiro da rodada anterior
	var x := _roteiro([], 0, false, 703)
	var ji: PegadaLogica = x[0]
	var ei: Dictionary = ji.estado()
	checar(ei.fase == "intervalo" and ei.rodada == 2 and ei.resultado_rod[0] == "dele" and ei.rodada_fechada == 1 and ei.ultimo_dono == "dele", "intervalo depois do TEMPO: rodada 2, rodada 1 dele")
	checar(ei.faixa.y == 0.0 and ei.posicao == 0 and _perto(ei.barra, 0.40) and not ei.segurando and ei.derrotas == 1, "intervalo: faixa no pé, guarda, barra 0,40")
	checar(_perto(ei.intervalo, 1.5 - 3 * PASSO, 0.005), "RESPIRA de 1,5 s")
	# melhor_rod conta a maior posição e a finalização vale 3
	var rb: PegadaLogica = _robo(0)[0]
	checar_igual(rb.melhor_rod, [3, 3, 0], "melhor_rod: finalizou = 3 por rodada")
	checar_igual(rb.resultado_rod, ["sua", "sua", ""], "resultado_rod")
	checar(rb.finalizacoes == 2 and rb.estado().ultimo_dono == "sua" and rb.estado().rodada_fechada == 2, "estado final: 2 finalizações, última rodada sua")
	var ev2: Array = _robo(0)[1].filter(func(e2): return str(e2).begins_with("rodada") or str(e2).begins_with("fim"))
	checar_igual(ev2, ["rodada_sua@373", "rodada_sua@758", "fim@758"], "eventos de rodada e fim")
	# resultado
	var res := rb.resultado()
	checar(res.pontos == 6 and res.meta == 2 and res.vitorias == 2 and res.venceu and not res.saiu and _perto(res.nota, 1.0, 1.0e-9), "resultado()")
	# ponto = maior posição, mesmo raspando (não perde ponto)
	var vf := _pg()
	vf.melhor_rod[0] = 2
	vf.pos = 1
	vf.barra = 0.01
	vf.momento = "luta"
	vf.fase = "jogando"
	vf.m = 0.9
	vf.m_estado = "parado"
	vf.m_ate = 99.0
	vf.y = 0.0
	vf.passo(0.04)
	checar(vf.raspadas == 1 and vf.pos == 0 and vf.pontos() == 2, "raspar não tira ponto (maior posição alcançada fica)")
	# raspar na guarda fica na guarda
	vf = _pg()
	vf.fase = "jogando"
	vf.barra = 0.01
	vf.m = 0.9
	vf.m_estado = "parado"
	vf.m_ate = 99.0
	vf.y = 0.0
	vf.passo(0.04)
	checar(vf.pos == 0 and vf.raspadas == 1 and vf.fase == "jogando", "raspou na guarda: continua na guarda, rodada segue")
	# nota por pontos
	var t := _pg()
	for par in [[0, 0.25], [2, 0.50], [3, 0.625], [5, 0.875], [6, 1.0], [7, 1.0]]:
		t.melhor_rod = [par[0], 0, 0]
		checar(_perto(t.nota(), float(par[1]), 1.0e-9), "nota com %d pontos = %.3f" % [par[0], par[1]])
	# perder a melhor de 3 com muitos pontos: nota 1 sem META
	t.melhor_rod = [3, 2, 2]
	t.vitorias = 1
	checar(_perto(t.nota(), 1.0, 1.0e-9) and not t.venceu(), "7 pontos e 1 vitória: nota 1, sem META")


func _teste_entradas() -> void:
	# segurar() fora de jogando não move nada
	var j := _pg()
	j.segurar(true)
	checar(not j.segurando, "segurar() na contagem é ignorado")
	j.passo(1.0)
	checar(_perto(j.y, 0.295, 1.0e-9) and j.v == 0.0, "contagem: a faixa não anda")
	var k := _roteiro([], 0, false, 8)
	checar(k[0].fase == "contagem", "nenhum passo sem entrada muda a contagem")
	# SAIR na contagem
	j = _pg()
	j.sair()
	checar(j.fase == "fim" and j.saiu and _perto(j.nota(), 0.25, 1.0e-9) and not j.venceu() and j.pontos() == 0, "SAIR na contagem: nota 0,25 e saiu")
	checar("fim" in j.pegar_eventos(), "SAIR gera o evento fim")
	j.segurar(true)
	j.passo(5.0)
	checar(j.fase == "fim" and j.t == 0.0, "depois do fim nada anda")
	# tempo no intervalo: segurar ignorado, relógio não corre
	var x := _roteiro([], 0, false, 703)
	var q: PegadaLogica = x[0]
	var rel := q.relogio
	q.segurar(true)
	q.passo(0.5)
	checar(not q.segurando and q.relogio == rel and q.fase == "intervalo", "intervalo: segurar ignorado e relógio parado")
	# SAIR no meio vale o que já fez
	var s: PegadaLogica = _robo(0)[0]
	checar(s.pontos() == 6, "(robô) pontos")
	var m := _pg()
	m.melhor_rod[0] = 2
	m.sair()
	checar(_perto(m.nota(), 0.25 + 0.75 * 2.0 / 6.0, 1.0e-9) and m.saiu, "SAIR leva os pontos de até ali")
	# encaixe nunca passa de [m_min, m_max] depois de sair da aula, em muitas partidas
	var dentro := true
	for sem in 20:
		var p := PegadaLogica.new(mg.pegada, 5, _rng(900 + sem), false)
		for i in 1500:
			p.segurar((i / 25) % 2 == 0)
			p.passo(PASSO)
			dentro = dentro and p.m >= 0.10 - 1.0e-9 and p.m <= 0.90 + 1.0e-9
	checar(dentro, "o encaixe fica em [0,10, 0,90]")
	# foge da faixa: cada alvo a pelo menos 0,40 do centro da faixa na hora
	var p2 := PegadaLogica.new(mg.pegada, 3, _rng(5), false)
	var longe := true
	var n_mov := 0
	var ult := p2.indice
	for i in 3000:
		p2.segurar((i / 31) % 2 == 0)
		p2.passo(PASSO)
		if p2.indice != ult:
			ult = p2.indice
			n_mov += 1
			var centro_antes: float = p2.y + p2.h / 2.0
			# o alvo saiu há um passo; a faixa andou no máximo 0,024 desde então
			# (centro da faixa em 0,50 exato não tem trecho livre: a conta usa a faixa toda, como o Na Medida)
			longe = longe and (absf(centro_antes - 0.5) < 0.03 or absf(float(p2.mov.alvo) - centro_antes) >= 0.40 - 0.03)
	checar(n_mov > 5 and longe, "o encaixe foge da faixa (alvo a >= 0,40 do centro da faixa na hora, %d movimentos)" % n_mov)


# ---------------- receitas de docs/fases/polimento2f-api.md (forçar estados para o verificador) ----------------
# Põe a partida em `jogando` com o encaixe parado em `m` e a faixa centrada nele (dentro), na posição `pos`.
func _preparar(pos: int = 0, m: float = 0.5) -> PegadaLogica:
	var j := _pg()
	j.fase = "jogando"
	j.m_estado = "parado"
	j.m_ate = 999.0
	j.m = m
	j.y = clampf(m - j.h / 2.0, 0.0, 1.0 - j.h)
	j.pos = pos
	j.barra = 0.40
	return j


func _teste_receitas_do_verificador() -> void:
	# subiu para a passagem e para a montada: barra quase cheia, dentro, um passo
	for par in [[0, "passou"], [1, "passou"]]:
		var j := _preparar(par[0])
		j.firme = 1.0
		j.barra = 0.99
		j.passo(PASSO)
		checar(j.pos == par[0] + 1 and j.momento == "passou" and "subiu" in j.pegar_eventos(), "receita: subiu da posição %d" % par[0])
		j.passo(0.52)
		checar(j.momento == "luta", "receita: a pausa da passagem acaba")
	# finalizou: posição 2 cheia -> rodada sua, intervalo, resultado_rod[0] = sua
	var f := _preparar(2)
	f.firme = 1.0
	f.barra = 0.99
	f.passo(PASSO)
	var ef: Dictionary = f.estado()
	checar(ef.fase == "intervalo" and ef.resultado_rod[0] == "sua" and ef.ultimo_dono == "sua" and ef.rodada_fechada == 1 and ef.finalizacoes == 1 and ef.rodada == 2, "receita: finalizou (rodada sua, intervalo)")
	checar_igual(f.pegar_eventos(), ["finalizou", "rodada_sua"], "receita: eventos da finalização")
	# raspou: barra quase vazia, encaixe longe da faixa
	var r := _preparar(1, 0.9)
	r.y = 0.0
	r.barra = 0.005
	r.passo(PASSO)
	checar(r.momento == "raspou" and r.pos == 0 and r.raspadas == 1 and "raspou" in r.pegar_eventos(), "receita: raspou (volta uma posição)")
	r.passo(0.82)
	checar(r.momento == "luta" and r.fase == "jogando", "receita: levanta (a pausa de 0,8 s acaba)")
	# tempo: relógio no fim da rodada 1 -> rodada dele, intervalo
	var t := _preparar(0)
	t.relogio = 11.99
	t.passo(PASSO)
	var et: Dictionary = t.estado()
	checar(et.fase == "intervalo" and et.resultado_rod[0] == "dele" and et.ultimo_dono == "dele" and "tempo" in t.pegar_eventos(), "receita: tempo (rodada dele)")
	# faixa no topo e no pé, nada cortado
	var a := _preparar(0, 0.9)
	a.y = 1.0 - a.h
	checar(a.estado().dentro and _perto(a.estado().faixa.y + a.estado().faixa.h, 1.0, 1.0e-9), "receita: faixa no topo com o encaixe em m_max")
	var b := _preparar(0, 0.1)
	b.y = 0.0
	checar(b.estado().dentro and b.estado().faixa.y == 0.0, "receita: faixa no pé com o encaixe em m_min")


# ---------------- sorteio com a Pegada ----------------
func _teste_sorteio_puro() -> void:
	var g := _novo("p2f_sorteio", "bjj")
	var t := ["spar", "pegada", "demo"]
	checar_igual(g.convite_sortear(t, "", 0, false, 0.24), "spar", "G1")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.26), "pegada", "G2")
	checar_igual(g.convite_sortear(t, "", 0, false, 0.51), "demo", "G3")
	checar_igual(g.convite_sortear(t, "pegada", 1, false, 0.20), "spar", "G4")
	checar_igual(g.convite_sortear(t, "pegada", 1, false, 0.30), "pegada", "G5")
	checar_igual(g.convite_sortear(t, "", 0, true, 0.00), "demo", "G6: AQUECIDO tira os dois")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.30), "spar", "G7: S8 por vaga")
	checar_igual(g.convite_sortear(t, "demo", 2, true, 0.70), "pegada", "G8")
	checar_igual(g.convite_sortear(t, "pegada", 2, false, 0.40), "demo", "G9: a vaga de treino saiu 2 vezes")
	checar_igual(g.convite_sortear(t, "spar", 1, false, 0.40), "demo", "G10")
	checar_igual(g.convite_vaga("pegada"), "train", "vaga da Pegada")
	# P1-P14 e M1-M10 seguem iguais (Aparador e Na Medida)
	checar_igual(g.convite_sortear(["spar", "pads", "demo"], "", 0, false, 0.26), "pads", "o Aparador segue como na P2d")
	checar_igual(g.convite_sortear(["spar", "medida", "demo"], "", 0, false, 0.26), "medida", "o Na Medida segue como na P2e")
	_liberar(g)


# A regra da P2c (a da main), copiada como referência.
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
	var g := _novo("p2f_ident", "bjj")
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
	checar_igual(iguais, n, "quem não é do Jiu-jitsu (ou sem Pegada na lista): sorteio idêntico ao da main em %d sorteios" % n)
	# JJ: a VAGA que sai é a mesma da main (Pegada conta como Choque), com as mesmas u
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
			var kb: String = g.convite_sortear(["spar", "pegada", "demo"], ub, sb, w, u)
			total += 1
			mesmas += 1 if ka == ("spar" if kb == "pegada" else kb) else 0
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
	checar_igual(mesmas, total, "Jiu-jitsu: a mesma vaga que a main em %d convites" % total)
	checar_igual(tres, 0, "Jiu-jitsu: nunca 3 da mesma vaga seguidos")
	var cs := 0
	var cp := 0
	for i in 10000:
		var k: String = g.convite_sortear(["spar", "pegada", "demo"], "", 0, false, r.randf())
		cs += 1 if k == "spar" else 0
		cp += 1 if k == "pegada" else 0
	checar(absi(cs - cp) < 400 and cs > 2000, "Choque e Pegada ~22%% cada (%d / %d de 10000)" % [cs, cp])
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


func _vaga_ou_id(g: Node, k: String) -> String:
	return g.convite_vaga(k)


func _teste_elegibilidade_e_convites() -> void:
	var h := _novo("p2f_eleg_jj", "bjj")
	checar_igual(_elegiveis(h), ["spar", "pegada", "demo"], "Jiu-jitsu: Choque, Pegada, Demonstração")
	var rj := _abrir_n(h, 12)
	var seq: Array = rj[0]
	checar("pegada" in seq and "spar" in seq and "demo" in seq, "JJ vê os três tipos %s" % str(seq))
	checar(not ("medida" in seq) and not ("pads" in seq), "JJ nunca recebe os convites das outras artes")
	var tres := false
	for i in range(2, seq.size()):
		tres = tres or (h.convite_vaga(seq[i]) == h.convite_vaga(seq[i - 1]) and h.convite_vaga(seq[i]) == h.convite_vaga(seq[i - 2]))
	checar(not tres, "nunca 3 da mesma vaga seguidos %s" % str(seq))
	_liberar(h)
	var bx := _novo("p2f_eleg_bx", "boxing")
	checar_igual(_elegiveis(bx), ["spar", "medida", "demo"], "Boxe: igual à P2e")
	var rb := _abrir_n(bx, 12)
	checar(not ("pegada" in rb[0]), "Boxe nunca recebe a Pegada")
	_liberar(bx)
	var mt := _novo("p2f_eleg_mt", "muay_thai")
	checar_igual(_elegiveis(mt), ["spar", "pads", "demo"], "Muay Thai: igual à P2d")
	_liberar(mt)
	var s := _novo("p2f_eleg_sem", "")
	checar_igual(_elegiveis(s), ["demo"], "sem arte: só a Demonstração")
	_liberar(s)
	# ritmo: mesmos instantes com JJ sem a Pegada (main) e com ela; e mesmas vagas
	var a := _novo("p2f_ritmo_a", "bjj")
	var b := _novo("p2f_ritmo_b", "bjj")
	b.minigames.pegada = {}
	checar_igual(_elegiveis(b), ["spar", "demo"], "bloco pegada vazio: JJ volta a Choque e Demonstração (como a main)")
	var ra := _abrir_n(a, 12)
	var rbb := _abrir_n(b, 12)
	checar_igual(ra[1], rbb[1], "ritmo: os mesmos instantes de convite com e sem a Pegada")
	checar_igual(ra[0].map(func(x): return _vaga_ou_id(a, str(x))), rbb[0].map(func(x): return _vaga_ou_id(b, str(x))), "mesmas vagas que a main nos 12 convites")
	_liberar(a)
	_liberar(b)
	# IR
	var c := _novo("p2f_ir", "bjj")
	c.indice_escada = 4
	c.convite["open"] = "pegada"
	c.convite["open_since"] = c.convite.room_s
	c.tick(0.01)
	c._balao = {}
	checar_igual(c.convite_visivel(), "pegada", "balão da Pegada")
	var info: Dictionary = c.convite_ir()
	checar(info.kind == "pegada" and info.variant == "pegada" and info.level == 4 and info.countdown_s == 2.0 and info.rounds == 3 and info.round_s == 12.0 and info.wins_needed == 2, "IR devolve o minigame")
	checar(info.first_time and absf(float(info.duration_s) - 41.0) < 1.0e-9 and info.rumor_text == "", "IR: 1ª vez, 41 s no máximo, sem boato")
	checar(c.treino_jogo() is PegadaLogica and c.treino_fora == "pegada", "treino_jogo é a Pegada")
	checar(absf(c.treino_jogo().estado().contagem - 2.0) < 1.0e-9 and c.treino_jogo().estado().primeira_vez, "contagem de 2 s e primeira_vez")
	for i in 30:
		c.tick(0.1)
	checar(c.treino_jogo().t > 0.5, "o tick do GameState passou o tempo do minigame")
	checar(not c.sala_ativa(), "durante a partida a sala não anda")
	_liberar(c)


# ---------------- prêmio ----------------
func _jogar_ate_fim(g: Node) -> void:
	var k := 0
	while g.treino_jogo().fase != "fim" and k < 1000:
		g.tick(0.1)
		k += 1


func _abrir_pegada(g: Node) -> Dictionary:
	g.convite["open"] = "pegada"
	g.convite["open_since"] = g.convite.room_s
	g.tick(0.01)
	g._balao = {}
	return g.convite_ir()


# Dá a vitória (2 a 0) direto no estado e fecha a partida.
func _vencer(g: Node) -> void:
	var j: PegadaLogica = g.treino_jogo()
	j.vitorias = 2
	j.melhor_rod = [3, 3, 0]
	j.resultado_rod = ["sua", "sua", ""]
	j.fase = "fim"


func _teste_premio() -> void:
	var g := _novo("p2f_premio", "bjj")
	g.indice_escada = 2
	_abrir_pegada(g)
	var j: PegadaLogica = g.treino_jogo()
	j.vitorias = 2
	j.derrotas = 1
	j.melhor_rod = [3, 1, 3]
	j.resultado_rod = ["sua", "dele", "sua"]
	j.subidas = 8
	j.raspadas = 2
	j.finalizacoes = 2
	j.fase = "fim"
	var ref: float = g.producao_total() + g.minigames.ref_clicks_per_s * g.por_clique()
	var p: Dictionary = g.treino_concluir()
	checar(p.kind == "pegada" and p.venceu and p.pontos == 7 and p.meta == 2 and p.vitorias == 2 and p.derrotas == 1 and not p.saiu, "prêmio com META: campos")
	checar(p.subidas == 8 and p.raspadas == 2 and p.finalizacoes == 2 and p.resultado_rod == ["sua", "dele", "sua"], "prêmio traz subidas, raspadas, finalizacoes, resultado_rod")
	checar(absf(p.nota - 1.0) < 1.0e-9 and p.aquecido and not p.aquecido_ja and not p.sem_luta and p.fama == 0, "META: nota 1 e AQUECIDO novo")
	checar(absf(p.treino - 20.0 * ref) < 0.001 * maxf(1.0, p.treino) and p.treino > 0.0, "treino = 20 s x referência x nota")
	checar(not p.atributos.is_empty(), "atributos subiram (aparelho da arte)")
	checar(g.aquecido() and bool(g.convite.warm), "AQUECIDO guardado")
	checar_igual(g.treino_concluir(), p, "concluir de novo devolve o mesmo")
	checar_igual(g.partidas_jogadas("pegada"), 1, "a partida conta em minigames_played.pegada")
	g.treino_voltar()
	checar(g.treino_fora == "" and g.sala_ativa(), "VOLTAR devolve a sala")
	# 2ª partida: AQUECIDO já guardado e já não é a 1ª vez
	_abrir_pegada(g)
	j = g.treino_jogo()
	checar(not j.estado().primeira_vez, "2ª partida: sem o 1,25")
	_vencer(g)
	p = g.treino_concluir()
	checar(p.venceu and not p.aquecido and p.aquecido_ja and not p.sem_luta, "META com AQUECIDO guardado: já guardado, sem bônus a mais")
	checar(absf(g.mult_aquecido() - 1.03) < 1.0e-9, "o bônus continua 3%, um só")
	g.treino_voltar()
	# perder a melhor de 3: treino pelos pontos, sem AQUECIDO
	var h := _novo("p2f_premio_perde", "bjj")
	_abrir_pegada(h)
	var jh: PegadaLogica = h.treino_jogo()
	jh.derrotas = 2
	jh.melhor_rod = [2, 1, 0]
	jh.resultado_rod = ["dele", "dele", ""]
	jh.fase = "fim"
	p = h.treino_concluir()
	checar(not p.venceu and not p.aquecido and p.pontos == 3 and absf(p.nota - 0.625) < 1.0e-9 and p.treino > 0.0 and not h.aquecido(), "perdeu 0 a 2: treino pela nota, sem AQUECIDO")
	h.treino_voltar()
	# SAIR sem META só treina; com META já batida leva o AQUECIDO
	_abrir_pegada(h)
	h.treino_jogo().melhor_rod[0] = 2
	p = h.treino_concluir()
	checar(p.saiu and not p.venceu and not p.aquecido and p.treino > 0.0 and not h.aquecido(), "SAIR sem META: treino pelos pontos, sem AQUECIDO")
	checar(absf(p.nota - (0.25 + 0.75 * 2.0 / 6.0)) < 1.0e-9, "nota do SAIR pelos pontos feitos")
	checar_igual(h.partidas_jogadas("pegada"), 2, "o SAIR também conta a partida")
	h.treino_voltar()
	_abrir_pegada(h)
	h.treino_jogo().vitorias = 2
	p = h.treino_concluir()
	checar(p.saiu and p.venceu and p.aquecido and h.aquecido(), "SAIR com a META já batida: AQUECIDO")
	h.treino_voltar()
	# escada completa: sem luta
	var e := _novo("p2f_premio_fim", "bjj")
	e.indice_escada = e.lutas.adversarios.size()
	if e.escada_completa():
		_abrir_pegada(e)
		_vencer(e)
		p = e.treino_concluir()
		checar(p.venceu and p.sem_luta and not p.aquecido and not e.aquecido(), "escada completa: sem luta, sem AQUECIDO")
	else:
		checar(true, "escada completa: não montável neste teste")
	_liberar(e)
	_liberar(h)
	_liberar(g)
	# o minigame usa só o _rng_treino
	var r1 := _novo("p2f_rng_a", "bjj")
	var r2 := _novo("p2f_rng_b", "bjj")
	r1.rng.seed = 5
	r2.rng.seed = 5
	_abrir_pegada(r1)
	for i in 100:
		r1.tick(0.1)
	checar_igual(r1.rng.state, r2.rng.state, "a Pegada nunca mexe no rng da luta")
	_liberar(r1)
	_liberar(r2)


# ---------------- save ----------------
func _teste_save() -> void:
	var pasta := pasta_limpa("p2f_save")
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.escolher_arte("bjj")
	g._gravar_marco("garage_saved", {}, false)
	g.convite["open"] = "pegada"
	g.convite["last"] = "pegada"
	g.convite["streak"] = 2
	g.convite["open_since"] = 0.0
	g.permanente["minigames_played"] = {"pegada": 3}
	g.salvar()
	var salvo = JSON.parse_string(FileAccess.get_file_as_string(pasta.path_join("save.json")))
	checar(salvo is Dictionary and int(salvo.get("version", 0)) == 13, "o save continua v13")
	_liberar(g)
	var h: Node = GameStateScript.new()
	h.inicializar(pasta, "res://data/config.json")
	h.autosave_ativo = false
	h.risco_hud_ativo = false
	checar_igual(h.arte_id, "bjj", "save: arte voltou")
	checar(h.convite.open == "pegada" and h.convite.last == "pegada" and h.convite.streak == 2, "save: open/last 'pegada' e streak voltam")
	checar_igual(h.partidas_jogadas("pegada"), 3, "save: minigames_played.pegada volta")
	var v: Dictionary = h._treino.validar({"open": "pegada", "last": "pegada", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "pegada", "validar: Jiu-jitsu mantém open 'pegada'")
	h.arte_id = "boxing"
	v = h._treino.validar({"open": "pegada", "last": "pegada", "streak": 1, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "" and v.last == "pegada", "validar: sem Jiu-jitsu o open 'pegada' vira vazio")
	h.arte_id = "muay_thai"
	v = h._treino.validar({"open": "pegada", "last": "", "streak": 0, "room_s": 10.0, "open_since": 1.0})
	checar(v.open == "", "validar: Muay Thai também não tem Pegada")
	h.arte_id = "bjj"
	# save da main de JJ: last spar, streak 2 -> o próximo não é da vaga de treino
	h.convite["last"] = "spar"
	h.convite["streak"] = 2
	h.convite["warm"] = false
	checar_igual(h._treino._escolher(), "demo", "save da main com last spar x2: o próximo é a Demonstração")
	h.convite["last"] = "pegada"
	h.convite["streak"] = 2
	checar_igual(h._treino._escolher(), "demo", "last pegada x2: o próximo é a Demonstração")
	h.convite["last"] = "demo"
	h.convite["streak"] = 1
	checar(h._treino._escolher() in ["spar", "pegada", "demo"], "escolher devolve um elegível")
	# chave do minigames_played de arte desconhecida é descartada, pegada vale
	var pr := {}
	h._treino.validar_permanente({"minigames_played": {"pegada": 2, "xis": 4}}, pr)
	checar(pr.minigames_played == {"pegada": 2}, "minigames_played: pegada fica, id desconhecido sai")
	_liberar(h)


# ---------------- textos ----------------
func _teste_textos() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_texts.json"))
	for k in ["pegada_name", "pegada_tip", "pegada_round", "pegada_break", "pegada_pos_0", "pegada_pos_1", "pegada_pos_2", "pegada_passed",
			"pegada_mounted", "pegada_finish", "pegada_time", "pegada_escape", "pegada_osmar_finish", "pegada_reward_title",
			"pegada_reward_title_meta", "pegada_reward_title_zero", "pegada_result_line"]:
		checar(t.has(k) and str(t[k]) != "", "texto " + k)
	checar(t.get("invite_pegada", null) is Array and t.invite_pegada.size() == 3, "lista de 3: invite_pegada")
	checar(t.get("pegada_swept", null) is Array and t.pegada_swept.size() == 3, "lista de 3: pegada_swept")
	checar(not str(t.get("pegada_result_line", "")).to_upper().contains("PEGADA"), "pegada_result_line sem a palavra PEGADA")
