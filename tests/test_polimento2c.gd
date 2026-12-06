extends "res://tests/test_base.gd"
## Polimento 2c: Demonstração na praça (no lugar da Panfletagem) e o sorteio dos convites do Osmar.
## Referência: docs/fases/polimento2c-design.md §7 (casos D1-D13 e S1-S10) e tools/sim/polimento2c_sim.py.
## Tudo em pastas de user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const PASSO := 0.02

var mg: MinigamesData
var _centros: Array = []


func rodar_testes() -> void:
	mg = MinigamesData.carregar()
	for i in 16:
		_centros.append_array([0.60, 0.80, 0.65, 0.75])
	_teste_dados()
	_teste_casos_demo()
	_teste_fama()
	_teste_primeira_vez()
	_teste_determinismo()
	_teste_sorteio_puro()
	_teste_convites_no_jogo()
	_teste_premio_e_pista()
	_teste_saves_antigos()
	_teste_save_novo()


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
		gs.permanente["arts_unlocked"] = ["boxing", "bjj"]
		gs.escolher_arte(arte)
	if garagem_salva:
		gs._gravar_marco("garage_saved", {}, false)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _andar(g: Node, s: float) -> void:
	for i in int(round(s / 0.1)):
		g.tick(0.1)
		g._balao = {}
		g._gesto = {}


func _rng(semente: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = semente
	return r


func _demo(nivel: int = 0, primeira: bool = false, bloco: Dictionary = {}) -> DemoLogica:
	return DemoLogica.new(bloco if not bloco.is_empty() else mg.demo, nivel, _rng(1), primeira, _centros)


# Roda `ate` passos (0-based) aplicando as ações [[passo, "a"|"s"|"x"]] antes do passo indicado. Devolve o próximo passo.
func _rodar(j: DemoLogica, de: int, ate: int, acoes: Array) -> int:
	var t := de
	while t < ate and j.fase != "fim":
		for a in acoes:
			if int(a[0]) == t:
				match str(a[1]):
					"a":
						j.apertar()
					"s":
						j.soltar()
					"x":
						j.sair()
		j.passo(PASSO)
		t += 1
	return t


func _fim(j: DemoLogica, acoes: Array) -> void:
	_rodar(j, 0, 3000, acoes)


# ---------------- dados ----------------
func _teste_dados() -> void:
	checar(not mg.demo.is_empty() and not mg.vazio, "bloco demo carregado")
	checar(not mg.invite.kinds.has("flyers") and mg.invite.kinds.has("demo"), "a Panfletagem saiu do convite; entrou a Demonstração")
	checar_igual(mg.demo.levels.size(), 6, "6 níveis")
	checar_igual(mg.demo.piles.size(), 9, "9 pilhas")
	checar_igual(mg.demo.goal, 11, "meta de 11 acertos")
	checar_igual(mg.draw.max_repeat, 2, "sorteio: nunca mais de 2 iguais")
	checar(absf(mg.draw.last_mult - 0.5) < 1.0e-12, "sorteio: o último vale x0,5")
	checar_igual(mg.draw.kinds.keys(), ["spar", "pads", "medida", "pegada", "demo"], "ordem do sorteio: spar, pads, medida, demo (P2d, P2e)")
	# faixa e campos
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MinigamesData.CAMINHO))
	d.demo.first_plank.width = 9.0
	d.demo.reward.floor = 7.0
	d.demo.zone_lo = 0.30
	DirAccess.make_dir_recursive_absolute("user://test/")
	var tmp := "user://test/minigames_p2c.json"
	escrever(tmp, JSON.stringify(d))
	var r := MinigamesData.carregar(tmp)
	checar(r.demo.first_plank.width == 1.0 and r.demo.reward.floor == 1.0, "números fora da faixa são recortados")
	d.demo.erase("goal")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.demo.is_empty() and not r.spar.is_empty(), "campo faltando desliga só a Demonstração")
	d.demo = mg.demo.duplicate(true)
	d.demo.piles[0].material = "ouro"
	escrever(tmp, JSON.stringify(d))
	checar(MinigamesData.carregar(tmp).demo.is_empty(), "material de pilha desconhecido desliga a Demonstração")
	d.demo = mg.demo.duplicate(true)
	d.invite.erase("draw")
	escrever(tmp, JSON.stringify(d))
	r = MinigamesData.carregar(tmp)
	checar(r.draw.max_repeat == 2 and r.draw.kinds.has("spar") and r.draw.kinds.has("demo"), "sem bloco draw: padrões do design")


# ---------------- casos D1 a D13 ----------------
func _teste_casos_demo() -> void:
	# D1: nada
	var j := _demo()
	_fim(j, [])
	checar(j.fase == "fim" and absf(j.tempo - 30.0) < 1.0e-6, "D1: acaba aos 30 s de jogo (%.2f)" % j.tempo)
	checar(j.acertos == 0 and j.erros == 0 and absf(j.nota() - 0.25) < 1.0e-12, "D1: 0 acertos, 0 erros, nota 0,25")
	checar_igual(j.fama(10.0), 1, "D1: FAMA Dudu = 1")
	checar_igual(j.fama(200.0), 13, "D1: FAMA Kid = 13")
	# D2: aperta no passo 0 e nunca solta
	j = _demo()
	j.apertar()
	var tardes: Array = []
	for k in 3000:
		if j.fase == "fim":
			break
		j.passo(PASSO)
		for e in j.pegar_eventos():
			if e == "tarde":
				tardes.append(j.tempo)
	checar(tardes.size() == 9 and absf(float(tardes[0]) - 1.96) < 1.0e-6 and absf(float(tardes[1]) - 5.12) < 1.0e-6, "D2: 1º TARDE aos 1,96 s, 2º aos 5,12 s, 9 no total (%s)" % str(tardes))
	checar(j.acertos == 0 and j.erros == 9 and j.tarde == 9 and j.cedo == 0, "D2: 9 erros, todos TARDE")
	# D3: 1ª tábua no meio
	j = _demo()
	var t := _rodar(j, 0, 169, [[101, "a"]])
	checar_igual(j.estado().estado, "carregando", "D3: carregando")
	checar(absf(j.p - 68.0 * PASSO / 1.95) < 1.0e-9 and absf(j.p - 0.6974) < 1.0e-4, "D3: p = 0,6974 (%.4f)" % j.p)
	_rodar(j, t, t + 1, [[169, "s"]])
	checar(j.acertos == 1 and j.erros == 0, "D3: acerto na 1ª tábua")
	checar(absf(j.nota() - 0.3182) < 1.0e-4, "D3: nota 0,3182")
	checar_igual(j.fama(200.0), 16, "D3: FAMA Kid = 16")
	# D4 / D5
	j = _demo()
	_rodar(j, 0, 148, [[101, "a"], [147, "s"]])
	checar(j.cedo == 1 and j.acertos == 0, "D4: solta no 147: CEDO (p 0,4718)")
	j = _demo()
	_rodar(j, 0, 192, [[101, "a"], [191, "s"]])
	checar(j.tarde == 1 and j.acertos == 0, "D5: solta no 191: TARDE (p 0,9231)")
	# D6
	j = _demo()
	var acoes6 := [[101, "a"], [169, "s"], [225, "a"], [283, "s"]]
	t = _rodar(j, 0, 225, acoes6)
	checar(absf(j.z0 - 0.67) < 1.0e-9 and absf(j.z1 - 0.93) < 1.0e-9 and absf(j.fill - 1.5) < 1.0e-9, "D6: 2ª faixa 0,67-0,93, fill 1,50 (%.4f-%.4f)" % [j.z0, j.z1])
	t = _rodar(j, t, 284, acoes6)
	checar(j.acertos == 2 and j.erros == 0, "D6: 2ª tentativa: p 0,7733 = acerto (%.4f)" % (58.0 * PASSO / 1.5))
	_rodar(j, t, 345, acoes6)
	checar(absf(j.z0 - 0.535) < 1.0e-9 and absf(j.z1 - 0.765) < 1.0e-9, "D6: 3ª faixa 0,535-0,765 (%.4f-%.4f)" % [j.z0, j.z1])
	# D7: aperta durante o golpe e não solta
	j = _demo()
	var tardes7: Array = []
	var ac7 := [[101, "a"], [169, "s"], [200, "a"]]
	for k in 3000:
		if j.fase == "fim":
			break
		_rodar(j, k, k + 1, ac7)
		for e in j.pegar_eventos():
			if e == "tarde":
				tardes7.append(j.tempo)
	checar(not tardes7.is_empty() and absf(float(tardes7[0]) - 3.88) < 1.0e-6, "D7: 1º TARDE aos 3,88 s (%s)" % str(tardes7.slice(0, 2)))
	checar(j.acertos == 1 and j.tarde == 10, "D7: 1 acerto e 10 TARDE (%d, %d)" % [j.acertos, j.tarde])
	# D8: SAIR no 300
	j = _demo()
	_fim(j, [[101, "a"], [169, "s"], [300, "x"]])
	checar(j.saiu and j.acertos == 1 and absf(j.nota() - 0.3182) < 1.0e-4 and j.fase == "fim", "D8: SAIR leva o que fez")
	# D9: SAIR na contagem
	j = _demo()
	_fim(j, [[10, "x"]])
	checar(j.saiu and absf(j.nota() - 0.25) < 1.0e-12 and j.acertos == 0, "D9: SAIR na contagem: piso 0,25")
	# D10: nível 5 nunca muda a 1ª tábua
	j = _demo(5)
	checar(absf(j.z0 - 0.48) < 1.0e-9 and absf(j.z1 - 0.92) < 1.0e-9 and absf(j.fill - 1.95) < 1.0e-9, "D10: nível 5: 1ª faixa 0,48-0,92, fill 1,95")
	# D11 está em _teste_primeira_vez
	# D12: nível 5, 2ª pilha com centro 0,80
	j = _demo(5)
	var ac12 := [[101, "a"], [169, "s"]]
	_rodar(j, 0, 345, ac12)
	checar(j.acertos == 1 and absf(j.z0 - 0.696) < 1.0e-9 and absf(j.z1 - 0.904) < 1.0e-9 and absf(j.fill - 1.25) < 1.0e-9, "D12: faixa 0,696-0,904, fill 1,25 (%.4f-%.4f, %.3f)" % [j.z0, j.z1, j.fill])
	# D13: borda superior
	var b: Dictionary = mg.demo.duplicate(true)
	b.first_plank.center = 0.90
	j = _demo(0, false, b)
	checar(absf(j.z1 - 0.95) < 1.0e-9 and absf(j.z0 - 0.68) < 1.0e-9, "D13: z1 recortado em zone_hi 0,95 (%.3f-%.3f)" % [j.z0, j.z1])
	# empate na borda conta como acerto: solta com p exatamente em z1
	j = _demo()
	j.passo(2.0)
	j.apertar()
	j.p = j.z1
	j.soltar()
	checar(j.acertos == 1, "p na borda da faixa conta como acerto")
	# estado e eventos
	j = _demo()
	var e0: Dictionary = j.estado()
	checar(e0.fase == "contagem" and e0.primeira_tabua and e0.pilha == {"material": "plank", "count": 1} and e0.meta == 11, "estado(): contagem, 1ª tábua, pilha 1 tábua, meta 11")
	_rodar(j, 0, 169, [[101, "a"], [169, "s"]])
	_rodar(j, 169, 170, [[169, "s"]])
	var e1: Dictionary = j.estado()
	checar(e1.pilha == {"material": "plank", "count": 2} and e1.quebrada == {"material": "plank", "count": 1} and e1.proxima_pilha == {"material": "plank", "count": 3}, "estado(): depois do acerto, pilha 2 tábuas")
	checar_igual(j.pegar_eventos(), ["acerto"], "pegar_eventos: acerto")
	checar_igual(j.pegar_eventos(), [], "pegar_eventos esvazia")


func _teste_fama() -> void:
	var casos := [[10, 0, 1], [10, 11, 5], [60, 3, 7], [120, 8, 24], [200, 0, 13], [200, 5, 30], [200, 11, 50], [200, 14, 50]]
	var ok := true
	for c in casos:
		var j := _demo()
		j.acertos = int(c[1])
		if j.fama(float(c[0])) != int(c[2]):
			ok = false
			print("  FAMA (%d, %d) = %d (esperado %d)" % [c[0], c[1], j.fama(float(c[0])), c[2]])
	checar(ok, "FAMA da tabela do design (8 casos)")
	# pisos e tetos por adversário iguais aos da Panfletagem
	var esperado := {10: [1, 5], 30: [2, 8], 60: [4, 15], 100: [6, 25], 120: [8, 30], 200: [13, 50]}
	var ok2 := true
	for pf in esperado:
		var j0 := _demo()
		var j1 := _demo()
		j1.acertos = 11
		if j0.fama(float(pf)) != esperado[pf][0] or j1.fama(float(pf)) != esperado[pf][1]:
			ok2 = false
	checar(ok2, "pisos (1/2/4/6/8/13) e tetos (5/8/15/25/30/50) como os da Panfletagem")


func _teste_primeira_vez() -> void:
	# D11
	var j := _demo(0, true)
	checar(absf(j.fill - 2.4375) < 1.0e-9, "D11: 1ª partida da vida: 1ª tábua com fill 2,4375")
	var j2 := _demo(0, true)
	_rodar(j2, 0, 101, [])
	j2.apertar()
	j2.p = 0.70
	j2.soltar()
	checar(j2.acertos == 1, "1ª vez: acerta a 1ª tábua no meio")
	_rodar(j2, 101, 301, [])
	checar(absf(j2.fill - 1.5 * 1.25) < 1.0e-9 and j2.acertos == 1, "D11: as outras tábuas: 1,50 x 1,25 (%.4f)" % j2.fill)
	# a 1ª partida não depende do nível na 1ª tábua e a janela da 1ª vez é maior
	checar(absf((_demo(3, true).z1 - _demo(3, true).z0) - 0.44) < 1.0e-9, "1ª tábua: largura 0,44 em qualquer nível")


func _teste_determinismo() -> void:
	var a := DemoLogica.new(mg.demo, 3, _rng(77), false)
	var b := DemoLogica.new(mg.demo, 3, _rng(77), false)
	var c := DemoLogica.new(mg.demo, 3, _rng(78), false)
	checar(a._centros == b._centros and a._centros != c._centros and a._centros.size() == 64, "centros: mesma semente = iguais; 64 sorteados")
	var ok := true
	for x in a._centros:
		if float(x) < 0.55 - 1.0e-9 or float(x) > 0.85 + 1.0e-9:
			ok = false
	checar(ok, "todos os centros ficam entre 0,55 e 0,85")


# ---------------- sorteio puro (S1 a S10) ----------------
func _teste_sorteio_puro() -> void:
	var g := _novo("p2c_sorteio", "", false)
	var sd := ["spar", "demo"]
	checar_igual(g.convite_sortear(sd, "", 0, false, 0.10), "spar", "S1")
	checar_igual(g.convite_sortear(sd, "", 0, false, 0.60), "demo", "S2")
	checar_igual(g.convite_sortear(sd, "spar", 1, false, 0.30), "spar", "S3: pesos 0,5 / 1")
	checar_igual(g.convite_sortear(sd, "spar", 1, false, 0.34), "demo", "S4")
	checar_igual(g.convite_sortear(sd, "spar", 2, false, 0.00), "demo", "S5: nunca 3 iguais")
	checar_igual(g.convite_sortear(sd, "demo", 2, false, 0.99), "spar", "S6")
	checar_igual(g.convite_sortear(sd, "", 0, true, 0.00), "demo", "S7: AQUECIDO tira o Choque")
	checar_igual(g.convite_sortear(sd, "demo", 2, true, 0.50), "spar", "S8: o 'nunca 3' vem antes do AQUECIDO")
	checar_igual(g.convite_sortear(["demo"], "", 0, false, 0.50), "demo", "S9")
	checar_igual(g.convite_sortear(["spar"], "", 0, false, 0.50), "spar", "S10")
	checar_igual(g.convite_sortear([], "", 0, false, 0.5), "", "ninguém elegível: nada")
	checar_igual(g.convite_sortear(["demo"], "demo", 5, false, 0.5), "demo", "só um elegível repetido: sai ele (nunca trava)")
	# varredura de u: as partes seguem os pesos
	var spar := 0
	for i in 1000:
		if g.convite_sortear(sd, "spar", 1, false, float(i) / 1000.0) == "spar":
			spar += 1
	checar(spar >= 330 and spar <= 336, "último oferecido: parte do Choque ~1/3 (%d de 1000)" % spar)
	# sementes
	checar_igual(g.convite_semente(1, 0), 1000020, "semente: campanha 1, 0 oferecidos")
	checar_igual(g.convite_semente(2, 0), 2000023, "semente: campanha 2, 0")
	checar_igual(g.convite_semente(2, 3), 2023780, "semente: campanha 2, 3")
	checar_igual(g.convite_semente(7, 12), 7095066, "semente: campanha 7, 12")
	_liberar(g)


# ---------------- convites no jogo ----------------
# Anda até o convite abrir (ignora e deixa sumir) e devolve a sequência dos `n` tipos.
func _sequencia(g: Node, n: int, warm: bool = false) -> Array:
	var seq: Array = []
	var visto := false
	var t := 0.0
	while seq.size() < n and t < 20000.0:
		if warm:
			g.convite["warm"] = true
		g.tick(0.1)
		g._balao = {}
		t += 0.1
		if g.convite.open != "" and not visto:
			seq.append(g.convite.open)
			visto = true
		elif g.convite.open == "":
			visto = false
	return seq


func _tres(seq: Array) -> bool:
	for i in range(2, seq.size()):
		if seq[i] == seq[i - 1] and seq[i] == seq[i - 2]:
			return true
	return false


func _teste_convites_no_jogo() -> void:
	var g := _novo("p2c_conv_a", "boxing")
	var seq := _sequencia(g, 14)
	checar(seq.size() == 14 and not _tres(seq), "14 convites: nunca 3 iguais seguidos %s" % str(seq))
	checar("spar" in seq and "demo" in seq, "os dois tipos saem")
	checar_igual(int(g.convite.offered), 14, "offered conta os convites oferecidos")
	checar(int(g.convite.streak) >= 1 and int(g.convite.streak) <= 2 and g.convite.last == seq[-1], "streak e last coerentes")
	_liberar(g)
	# mesma campanha e mesmo estado: a mesma sequência (reabrir o jogo não troca o convite)
	var h := _novo("p2c_conv_b", "boxing")
	var seq2 := _sequencia(h, 14)
	checar_igual(seq2, seq, "mesma campanha: a mesma sequência de convites")
	_liberar(h)
	# campanha 2 muda a semente
	var k := _novo("p2c_conv_c", "boxing")
	k.permanente["career_number"] = 2
	var seq3 := _sequencia(k, 14)
	checar(seq3 != seq and not _tres(seq3), "campanha 2: outra sequência, sem 3 iguais")
	_liberar(k)
	# fechar e abrir o jogo antes do convite: o mesmo tipo sai
	var pasta := pasta_limpa("p2c_reabrir")
	var m: Node = GameStateScript.new()
	m.inicializar(pasta, "res://data/config.json")
	m.autosave_ativo = false
	m.risco_hud_ativo = false
	m.lutas.calendario["seconds_per_day"] = 0.0
	m.pular_abertura()
	m.permanente["arts_unlocked"] = ["boxing"]
	m.escolher_arte("boxing")
	m._gravar_marco("garage_saved", {}, false)
	_andar(m, 100.0)
	m.salvar()
	_liberar(m)
	var n: Node = GameStateScript.new()
	n.inicializar(pasta, "res://data/config.json")
	n.autosave_ativo = false
	n.lutas.calendario["seconds_per_day"] = 0.0
	n.risco_hud_ativo = false
	var primeiro: Array = _sequencia(n, 1)
	checar(primeiro.size() == 1 and primeiro[0] == seq[0], "reabrir o jogo antes do convite: o mesmo tipo (%s)" % str(primeiro))
	_liberar(n)
	# AQUECIDO guardado o tempo todo: só a Demonstração
	var w := _novo("p2c_conv_warm", "boxing")
	var sw := _sequencia(w, 5, true)
	checar(sw.size() == 5 and sw[0] == "demo" and sw[1] == "demo" and not _tres(sw) and sw.count("demo") >= 3, "AQUECIDO guardado: Demonstração, e o Choque só entra no lugar do 3º igual (S8) %s" % str(sw))
	_liberar(w)
	# sem arte (1ª carreira, antes da arte): só a Demonstração
	var s := _novo("p2c_conv_semarte", "")
	var ss := _sequencia(s, 3)
	checar(ss.size() == 3 and ss.all(func(x): return x == "demo"), "sem arte: só Demonstração")
	_liberar(s)
	# o sorteio não toca nos outros sorteios do jogo
	var r1 := _novo("p2c_rng_a", "boxing")
	var r2 := _novo("p2c_rng_b", "boxing")
	r1.rng.seed = 5
	r2.rng.seed = 5
	_sequencia(r1, 4)
	_andar(r2, 10.0)
	var estado_a: int = r1.rng.state
	var estado_b: int = r2.rng.state
	checar_igual(estado_a, estado_b, "o convite nunca mexe no rng da luta")
	_liberar(r1)
	_liberar(r2)


# ---------------- prêmio, 1ª vez e pista ----------------
func _abrir(g: Node, tipo: String) -> void:
	g.convite["open"] = tipo
	g.convite["open_since"] = g.convite.room_s
	g.tick(0.01)
	g._balao = {}


func _teste_premio_e_pista() -> void:
	var g := _novo("p2c_premio", "boxing")
	g.indice_escada = 3
	_abrir(g, "demo")
	checar_igual(g.convite_visivel(), "demo", "balão da Demonstração")
	checar_igual(g.partidas_jogadas("demo"), 0, "nenhuma partida jogada ainda")
	var info: Dictionary = g.convite_ir()
	checar(info.kind == "demo" and info.variant == "demo" and info.level == 3 and info.countdown_s == 2.0 and info.duration_s == 30.0, "IR devolve o minigame")
	checar(info.first_time and not info.rumor_crowd and info.rumor_text == "", "1ª vez, campanha 1: sem vulto")
	var j = g.treino_jogo()
	checar(j is DemoLogica and absf(j.fill - 1.95 * 1.25) < 1.0e-9, "a 1ª partida da vida: 1ª tábua 25% mais lenta")
	checar_igual(g.partidas_jogadas("demo"), 0, "o IR sozinho não conta a partida")
	j.acertos = 7
	var f0: int = g.fama
	var p: Dictionary = g.treino_concluir()
	var pf: float = g.lutas.adversarios[3].prize_fame
	var nota := 0.25 + 0.75 * 7.0 / 11.0
	checar_igual(p.fama, maxi(1, int(floor(maxf(5.0, 0.25 * pf) * nota + 0.5))), "FAMA com 7 acertos pela conta da Panfletagem")
	checar_igual(g.fama, f0 + p.fama, "a FAMA entra no saldo")
	checar(p.kind == "demo" and p.acertos == 7 and p.titulo == "brick" and p.pilha_max.material == "brick" and p.meta == 11, "prêmio: kind, acertos, título do tijolo, pilha_max")
	checar_igual(g.treino_concluir(), p, "concluir de novo devolve o mesmo (nada em dobro)")
	checar_igual(g.partidas_jogadas("demo"), 1, "a partida entra em permanent.minigames_played")
	g.treino_voltar()
	checar(g.treino_fora == "" and g.sala_ativa(), "VOLTAR devolve a sala")
	# 2ª partida: já não é a 1ª vez
	_abrir(g, "demo")
	var info2: Dictionary = g.convite_ir()
	checar(not info2.first_time and absf(g.treino_jogo().fill - 1.95) < 1.0e-9, "2ª partida: velocidade normal")
	var p2: Dictionary = g.treino_concluir()  # SAIR sem fazer nada: piso e título "praça vazia"
	checar(p2.acertos == 0 and p2.titulo == "zero" and p2.saiu and p2.fama >= 1, "SAIR sem acerto: piso de FAMA, título zero")
	checar_igual(g.partidas_jogadas("demo"), 2, "o SAIR também conta a partida")
	g.treino_voltar()
	# a Demonstração nunca dá treino, atributo nem AQUECIDO
	checar(p.treino == 0.0 and p.atributos.is_empty() and not p.aquecido and not g.aquecido(), "a Demonstração só dá FAMA")
	_liberar(g)
	# pista do vulto: campanha 2, recorte visível, uma vez na vida
	var h := _novo("p2c_pista", "boxing")
	h.permanente["career_number"] = 2
	h.escola["first_fighter_campaign"] = 1
	_abrir(h, "spar")
	checar_igual(str(h.convite_ir().rumor_text), "", "o Choque nunca conta a pista")
	h.treino_concluir()
	h.treino_voltar()
	checar(not h.marco("black_cat_rumor_heard"), "o Choque não grava o marco")
	_abrir(h, "demo")
	var i3: Dictionary = h.convite_ir()
	checar(str(i3.rumor_text) == h.texto_ui("black_cat_rumor_demo") and str(i3.rumor_text) != "" and i3.rumor_crowd, "1ª Demonstração da campanha 2: fala do Osmar e vulto no público")
	checar(h.marco("black_cat_rumor_heard"), "grava o marco black_cat_rumor_heard (mesmo nome)")
	h.treino_concluir()
	h.treino_voltar()
	_abrir(h, "demo")
	var i4: Dictionary = h.convite_ir()
	checar(str(i4.rumor_text) == "" and not i4.rumor_crowd, "a pista sai uma vez só")
	h.treino_concluir()
	h.treino_voltar()
	_liberar(h)
	var k := _novo("p2c_pista1", "boxing")
	_abrir(k, "demo")
	checar(str(k.convite_ir().rumor_text) == "" and not k.marco("black_cat_rumor_heard"), "campanha 1: sem pista")
	k.treino_concluir()
	k.treino_voltar()
	_liberar(k)
	# textos novos existem e os da Panfletagem saíram
	var t := _novo("p2c_textos", "", false)
	var ok := true
	for chave in ["demo_name", "demo_tip", "demo_hold", "demo_hit_plank", "demo_hit_tile", "demo_hit_brick", "demo_next_tile", "demo_next_brick", "demo_miss_brick",
			"demo_count", "demo_reward_title", "demo_reward_title_zero", "demo_reward_title_brick", "demo_result_line", "demo_reward_fame",
			"black_cat_rumor_demo", "black_cat_crowd_tag"]:
		if t.texto_ui(chave, "") == "":
			ok = false
			print("  texto faltando: " + chave)
	for chave in ["invite_demo", "demo_cheer_plank", "demo_cheer_tile", "demo_cheer_brick", "demo_miss_early", "demo_miss_late", "demo_boo", "demo_reward_note"]:
		if t.lista_ui(chave).is_empty():
			ok = false
			print("  lista faltando: " + chave)
	checar(ok, "textos demo_* do Roteirista existem")
	var morreu := true
	for chave in ["flyers_name", "invite_flyers", "flyers_tip", "flyers_accepted", "flyers_refused", "flyers_count", "flyers_reward_title", "flyers_reward_fame", "black_cat_rumor"]:
		if t.texto_ui(chave, "") != "":
			morreu = false
			print("  texto antigo ainda existe: " + chave)
	checar(morreu, "textos da Panfletagem saíram do ui_texts.json")
	_liberar(t)


# ---------------- saves ----------------
func _invite_antigo(room: float, open: String, last: String) -> Dictionary:
	return {"room_s": room, "next_at": 540.0, "open": open, "open_since": 300.0, "last": last, "warm": false}


func _teste_saves_antigos() -> void:
	# 1) sem nível: campanha 1, garage_saved, Panfletagem aberta, sem streak/offered/minigames_played
	var g := _novo("p2c_antigo1", "")
	var est: Dictionary = g.para_save()
	est.career["training_invite"] = _invite_antigo(310.0, "flyers", "flyers")
	est.career["fame"] = 40
	est.permanent.erase("minigames_played")
	g.aplicar_save(est)
	checar(g.convite.open == "demo" and g.convite.last == "demo" and g.convite.streak == 1 and g.convite.offered == 0, "save antigo 1: flyers -> demo, streak 1, offered 0")
	checar(g.fama == 40 and g.nivel_treino() == g.indice_escada and g.partidas_jogadas("demo") == 0, "save antigo 1: FAMA e nível (= escada) intactos")
	checar(not g.permanente.has("minigames_played"), "save antigo 1: minigames_played só existe depois de jogar")
	# o balão que estava aberto continua aberto como Demonstração
	checar_igual(g.convite_visivel(), "demo", "save antigo 1: o balão aberto vira o da Demonstração")
	# Panfletagem a meio: ao abrir, na sala, sem prêmio (como antes)
	checar(g.treino_fora == "" and g.treino_jogo() == null and g.sala_ativa(), "Panfletagem a meio: abre na sala, sem prêmio")
	_liberar(g)
	# 2) com nível: campanha 2, escada 3, last = flyers, fama > 0, sem open
	var h := _novo("p2c_antigo2", "boxing")
	var est2: Dictionary = h.para_save()
	est2.career["training_invite"] = {"room_s": 900.0, "next_at": 1000.0, "open": "", "open_since": 0.0, "last": "flyers", "warm": false}
	est2.career["ladder_index"] = 3
	est2.career["fame"] = 120
	est2.permanent["career_number"] = 2
	h.aplicar_save(est2)
	checar(h.convite.last == "demo" and h.convite.streak == 1 and h.convite.open == "" and h.fama == 120 and h.nivel_treino() == 3, "save antigo 2: last demo, FAMA 120, nível 3")
	_liberar(h)
	# 3) com a pista: marco presente, não repete a fala
	var k := _novo("p2c_antigo3", "boxing")
	k.permanente["career_number"] = 2
	k.escola["first_fighter_campaign"] = 1
	k._gravar_marco("black_cat_rumor_heard", {}, false)
	var est3: Dictionary = k.para_save()
	est3.career["training_invite"] = _invite_antigo(310.0, "flyers", "spar")
	k.aplicar_save(est3)
	checar(k.convite.open == "demo" and k.convite.last == "spar" and k.convite.streak == 1, "save antigo 3: open demo, last spar")
	checar(k.marco("black_cat_rumor_heard"), "save antigo 3: o marco da pista continua")
	var info: Dictionary = k.convite_ir()
	checar(str(info.rumor_text) == "" and not info.rumor_crowd, "save antigo 3: quem já ouviu a pista não ouve de novo")
	k.treino_concluir()
	k.treino_voltar()
	_liberar(k)
	# sem o campo
	var m := _novo("p2c_antigo4", "boxing")
	var est4: Dictionary = m.para_save()
	est4.career.erase("training_invite")
	m.aplicar_save(est4)
	checar(m.convite.streak == 0 and m.convite.offered == 0 and m.convite.last == "", "sem o campo: padrões")
	_liberar(m)


func _teste_save_novo() -> void:
	var pasta := pasta_limpa("p2c_save_novo")
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["boxing"]
	g.escolher_arte("boxing")
	g._gravar_marco("garage_saved", {}, false)
	var estado0: Dictionary = g.para_save()
	checar(not estado0.permanent.has("minigames_played"), "ignorar os convites: permanent.minigames_played não existe")
	_abrir(g, "demo")
	g.convite["streak"] = 2
	g.convite["offered"] = 5
	g.convite["last"] = "demo"
	g.convite_ir()
	g.treino_jogo().acertos = 3
	g.treino_concluir()
	g.treino_voltar()
	g.salvar()
	checar_igual(int(JSON.parse_string(ler(g.store.caminho())).get("version", 0)), 13, "continua v13")
	_liberar(g)
	var h: Node = GameStateScript.new()
	h.inicializar(pasta, "res://data/config.json")
	h.autosave_ativo = false
	checar(h.convite.streak == 2 and h.convite.offered == 5 and h.convite.last == "demo", "streak, offered e last voltam do save")
	checar_igual(h.partidas_jogadas("demo"), 1, "minigames_played volta do save")
	# save sujo
	var sujo: Dictionary = h.para_save()
	sujo.career["training_invite"] = {"room_s": 10, "next_at": 50, "open": "", "open_since": 0, "last": "demo", "streak": 99, "offered": -4, "warm": false}
	sujo.permanent["minigames_played"] = {"demo": "x", "spar": -3, "tiro": 4}
	h.aplicar_save(sujo)
	checar(h.convite.streak == 2 and h.convite.offered == 0, "streak recortado no teto e offered negativo = 0")
	checar(h.permanente.get("minigames_played", {}) == {"demo": 0, "spar": 0}, "minigames_played: valor ruim = 0, chave desconhecida descartada")
	sujo.career["training_invite"] = {"room_s": 10, "next_at": 50, "open": "zzz", "open_since": 0, "last": 7, "streak": "a", "offered": "b", "warm": false}
	sujo.permanent["minigames_played"] = [1, 2]
	h.aplicar_save(sujo)
	checar(h.convite.open == "" and h.convite.last == "" and h.convite.streak == 0 and h.convite.offered == 0, "convite sujo: padrões")
	checar(not h.permanente.has("minigames_played"), "minigames_played do tipo errado: ausente")
	_liberar(h)
