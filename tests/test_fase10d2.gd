extends "res://tests/test_base.gd"
## Fase 10d2 (Torneio secreto: o ciborgue A PRENSA): dados e validação (`heavy: "jam"`), os 100 casos exatos contra tools/sim/fase10d2_sim.py (T1),
## o emperra que não é golpe e nunca cai no letreiro do round (T2), o urso intacto sem `heavy` (T3), a escada (T4), o save antigo (T5), a derrota (T6),
## o desafio raro `ko_open` (T7), a vinheta (T8), roteiro inválido (T9), o envelope (T10), prêmio e fecho da 10d, prévia, API da tela e save.
## Tudo em user://test/, nunca o save real. Casos exatos: tests/data/fase10d2_casos.json. Design: docs/fases/fase10d2-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10d2_casos.json"
const CASOS_URSO := "res://tests/data/fase10d1_casos.json"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const BENTO := "opp_mun_champ"
const TOL_T := 1.0e-3  # o simulador grava os tempos com 3 casas (meia casa = 5e-4)
const FIM_PY := {"": "", "dano": "", "dano_dele": "", "por_cima": "ground_stop", "nocaute": "knockout", "finalizacao": "submission",
	"joelhada": "knee_ko", "chute_rodado": "spin_kick", "lencol_ko": "sheet_ko"}

var dados: FightData
var casos: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	else:
		checar(false, "tests/data/fase10d2_casos.json existe (rode tools/sim/fase10d2_sim.py exportar)")
	_teste_dados()
	_teste_python_exato()  # T1
	_teste_emperra_nao_e_golpe()  # T2
	_teste_urso_intacto()  # T3
	_teste_escada()  # T4
	_teste_save_antigo()  # T5
	_teste_derrota()  # T6
	_teste_desafio()  # T7
	_teste_vinheta()  # T8
	_teste_roteiro_invalido()  # T9
	_teste_envelope()  # T10
	_teste_vitoria_e_fecho()
	_teste_previa_e_tela()
	_teste_save()


# ---------------------------------------------------------------- preparo
## Estado no ponto certo: no templo, com o urso pela frente (`urso_vencido` false) ou o ciborgue (urso vencido nesta campanha).
func _novo(nome: String, urso_vencido: bool = false) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.local_id = "temple"
	gs.escolher_arte("boxing")
	var i_bento: int = gs.lutas.indice_adversario(BENTO)
	gs.indice_escada = i_bento + 1
	if urso_vencido:
		gs.indice_escada = gs.lutas.indice_adversario(CIB)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 13, "version": 1}
	gs.dinheiro = 1.0e12
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	return gs


func _forte(gs: Node, f: float = 1.0e15) -> void:
	gs.atributos = {"strength": f, "agility": f, "endurance": f}


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _aprox(a: float, b: float, rel: float) -> bool:
	return absf(a - b) <= rel * maxf(maxf(absf(a), absf(b)), 1.0e-12)


func _cib() -> Dictionary:
	return dados.adversario(CIB)


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var u := dados.adversario(URSO)
	var c := _cib()
	checar(not c.is_empty(), "o ciborgue entra na escada (data/league_secret.json)")
	checar_igual(dados.indice_adversario(URSO), 18, "o urso segue no índice 18")
	checar_igual(dados.indice_adversario(CIB), 19, "índice 19 = A PRENSA (depois do urso)")
	checar_igual(dados.adversarios.size(), 22, "a escada tem 22 (20 = o vigia da 10e1, 21 = o dono da 10e2, 22 = escada completa)")
	checar(str(c.league) == "secret" and str(c.location) == "temple", "liga secret, no templo")
	checar(absf(float(c.strength) - 12.0e12) < 1.0 and absf(float(c.agility) - 4.0e12) < 1.0 and absf(float(c.endurance) - 13.0e12) < 1.0, "força/agilidade/resistência 12T / 4T / 13T")
	checar(int(c.prize_money) == 1000000 and int(c.prize_fame) == 1500 and int(c.prep_days) == 8 and not bool(c.belt), "prêmio $1.000.000, 1.500 de fama, 8 dias, sem cinturão")
	var b: Dictionary = c.passive.bear
	checar(str(b.heavy) == "jam" and b.order == ["paw", "scratch", "scratch"] and float(b.stand_s) == 0.0 and float(b.open_s) == 1.0 and float(b.open_mult) == 2.0, "roteiro: heavy jam, emperra + 2 tiques, stand_s 0, janela 1 s x2,0")
	checar(float(b.on4_s) == 1.0 and float(b.recover_s) == 1.4 and float(b.scratch_gap_s) == 1.0 and float(b.scratch_mult) == 0.6, "tique 1,0 s x0,6; recupera em 1,4 s")
	checar(float(c.passive.locks.submission.sub_cap) == 0.5 and float(c.passive.locks.counter_punch.ko_cap) == 0.5, "travas: Finalização e Contragolpista 0,5")
	var comum := false  # critério 18: nenhum jeito em comum com o urso
	for tipo in c.passive.locks:
		comum = comum or u.passive.locks.has(tipo)
	checar(not comum, "nenhuma trava em comum com o urso (critério 18)")
	checar(str(c.challenge.type) == "ko_open", "desafio raro: ko_open")
	checar(str(c.moment.id) == "arm_jam_entrance" and absf(float(c.moment.full_s) - 4.0) < 1e-9 and absf(float(c.moment.short_s) - 1.2) < 1e-9, "vinheta: arm_jam_entrance, 4,0 s e 1,2 s")
	checar(c.has("cyborg_screen") and str(c.cyborg_screen.jam_sheets.ground) == "jam_ground" and float(c.cyborg_screen.unlock_at_s) == 1.0, "cyborg_screen lido (folhas jam, jam_ground, jam_clinch)")
	checar(str(c.trophy.id) == "cib_bolt" and not c.has("temple_partner"), "troféu cib_bolt; sem parceiro do templo (C4)")
	checar(c.has("block_texts") and str(c.block_texts.submission) == "opp_block_cib_sub", "sinais da trava próprios (block_texts)")
	var gs := _novo("f10d2_dados")
	for chave in ["secret_cib_name", "secret_cib_nick", "secret_cib_anon", "secret_cib_ficha", "secret_cib_next_line", "secret_cib_entrance", "secret_cib_entrance_anon",
			"secret_cib_judge_line", "opp_passive_adv_cib_name", "opp_passive_adv_cib_line", "opp_passive_adv_cib_jeito", "opp_cib_fight_line", "fight_cib_jam",
			"opp_block_cib_sub", "opp_block_cib_counter", "reason_opp_adv_cib_metal", "reason_opp_adv_cib_jam", "reason_opp_adv_cib_tick", "reason_opp_adv_cib_gears",
			"secret_cib_ch", "secret_cib_ch_tip", "secret_cib_rap", "secret_cib_headline", "secret_cib_witness", "secret_cib_clipping", "secret_cib_prize_title",
			"secret_cib_prize_line", "trophy_cib_name", "trophy_cib_rare_name", "secret_cib_trophy_rare", "secret_cib_menu_mark", "press_title_cib", "secret_10d_close_line"]:
		checar(gs.texto_ui(chave, "") != "", "texto %s existe" % chave)
	checar(gs.lista_ui("tip_opp_adv_cib").size() == 2, "dica tip_opp_adv_cib: 2 linhas")
	checar(gs.lutas.adversario(CIB).name == "A PRENSA", "o nome vira o texto pronto ('%s')" % gs.lutas.adversario(CIB).name)
	checar(gs.lutas.adversario(CIB).close_line == "LISTA CONFERIDA. NÃO CONSTA MAIS NADA.", "close_line vira o texto pronto")
	checar(not gs.dialogos.gatilho("secret_10d_closed").is_empty(), "tabela de gatilhos tem secret_10d_closed")
	checar(gs._secreto.e_ciborgue(c) and not gs._secreto.e_urso(c) and gs._secreto.e_urso(u) and not gs._secreto.e_ciborgue(u), "e_urso e e_ciborgue separam os dois")
	_liberar(gs)


# ---------------------------------------------------------------- T1: casos exatos
func _adv_do_caso(c: Dictionary) -> Array:
	# `c.passive` já vem com as travas aplicadas (o simulador exporta a passiva efetiva): o adversário do caso leva só o roteiro.
	return [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_cib", "bear": c.bear}]


func _rodar_caso(c: Dictionary, registro: bool = true) -> Dictionary:
	var m := Luta.new(dados)
	m.passiva = (c.passive as Dictionary).duplicate(true)
	var cen := m.preparar(c.player, _adv_do_caso(c), str(c.tactic))
	cen["life0"] = float(c.life0)
	return m.rodar(cen, null, PackedFloat64Array(c.draws), registro)


func _teste_python_exato() -> void:
	if casos.is_empty():
		return
	var lista: Array = casos.cases
	var iguais := 0
	var primeira := ""
	var desafios := 0
	for c in lista:
		var r := _rodar_caso(c)
		var erro := _comparar(r, c)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
		if bool(c.challenge):
			desafios += 1
	checar_igual(iguais, lista.size(), "GDScript = Python em %d lutas contra A PRENSA (T1)%s" % [lista.size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual(lista.size(), 100, "100 casos exatos")
	checar_igual(desafios, 7, "7 casos com o desafio cumprido")
	# as travas do dado, aplicadas à passiva da arte, dão a passiva efetiva que o simulador exportou
	var academia := GymData.carregar()
	var c0 := _cib()
	var adv: Array = [float(c0.strength), float(c0.agility), float(c0.endurance), c0.passive]
	var conferidos := 0
	var certos := 0
	for c in lista:
		var tipo := str(c.passive.type)
		if not (tipo in ["submission", "counter_punch"]):
			continue
		var original := {}
		for a in academia.artes:
			if str(a.passive.type) == tipo:
				original = a.passive
			if a.has("passive_2") and str(a.passive_2.type) == tipo:
				original = a.passive_2
		var m := Luta.new(dados)
		m.passiva = original.duplicate(true)
		var ef := m._passiva_ef(adv)
		conferidos += 1
		var ok := true
		for campo in casos.locks[tipo]:
			ok = ok and _aprox(float(ef[campo]), float(c.passive[campo]), 1e-12)
		if ok:
			certos += 1
	checar(conferidos >= 20 and certos == conferidos, "as travas do dado dão a passiva efetiva dos casos (%d de %d)" % [certos, conferidos])


func _comparar(r: Dictionary, c: Dictionary) -> String:
	if r.win != c.win or r.ko != c.ko or r.finish != c.finish:
		return "resultado (win/ko/finish: %s %s %s)" % [str(r.win), str(r.ko), str(r.finish)]
	if absf(r.t_ko - c.t_ko) > TOL_T or absf(r.t_end - c.t_end) > TOL_T:
		return "t_ko/t_end"
	if not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
		return "% de vida"
	if int(r.draws_used) > (c.draws as Array).size():
		return "sorteios consumidos %d x %d" % [r.draws_used, (c.draws as Array).size()]
	if not r.has("bear"):
		return "sem res.bear"
	var mv: Array = r.bear.moves
	var cm: Array = c.bear_moves
	if mv.size() != cm.size():
		return "número de ataques dele %d x %d" % [mv.size(), cm.size()]
	for i in mv.size():
		if absf(float(mv[i][0]) - float(cm[i][0])) > TOL_T or str(mv[i][1]) != str(cm[i][1]):
			return "ataque dele %d (%s x %s)" % [i, str(mv[i]), str(cm[i])]
	var jm: Array = r.bear.jams
	if jm.size() != (c.jams as Array).size():
		return "emperras"
	for i in jm.size():
		if absf(float(jm[i]) - float(c.jams[i])) > TOL_T:
			return "hora do emperra %d" % i
	if int(r.bear.dropped_counters) != int(c.counters_dropped):
		return "contragolpes dele que sumiram"
	if Luta.desafio_ko_aberto(r, float(c.bear.open_s)) != bool(c.challenge):
		return "desafio raro"
	var evs := (r.events as Array).filter(func(e: Dictionary) -> bool: return int(e.who) >= 0)
	var py := (c.events as Array).filter(func(e: Array) -> bool: return int(e[1]) >= 0)
	if evs.size() != py.size():
		return "número de eventos %d x %d" % [evs.size(), py.size()]
	for i in evs.size():
		var e: Dictionary = evs[i]
		var p: Array = py[i]
		if absf(e.t - p[0]) > TOL_T or int(e.who) != int(p[1]) or str(e.type) != str(p[2]) or bool(e.counter) != bool(p[3]):
			return "evento %d (tempo/quem/tipo)" % i
		if str(e.finish) != str(FIM_PY.get(str(p[6]), "?")):
			return "evento %d (fim %s x %s)" % [i, str(e.finish), str(p[6])]
		if e.type != "dodge" and (not _aprox(e.damage, p[4], 1e-7) or not _aprox(e.life_after, p[5], 1e-7)):
			return "dano/vida do evento %d" % i
	return ""


# ---------------------------------------------------------------- T2: o emperra não é golpe e nunca sob o letreiro do round
func _faixas(q: Dictionary) -> Array:
	var z: Array = [[-1.0e9, float(q.fight_sign_end_s) + float(q.after_s)]]
	var rl: float = dados.combate.round_length
	var k := 1
	while float(k) * rl < float(dados.combate.time_limit) - 1.0e-9:
		z.append([float(k) * rl - float(q.text_s), float(k) * rl + float(q.sign_s) + float(q.after_s)])
		k += 1
	return z


func _teste_emperra_nao_e_golpe() -> void:
	if casos.is_empty():
		return
	var zonas := _faixas(casos.bear.quiet)
	var sem_emperra := 0
	var gastaram := 0
	var no_letreiro := 0
	var primeiro_tarde := 0
	var primeiro_tique_antes := 0
	var janela_errada := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var b: Dictionary = r.bear
		var ataques := int(r.counts.player.attacks) + int(r.counts.opponent.attacks)
		if int(r.draws_used) != 4 * ataques:  # cada golpe (com arte) gasta exatamente 4 sorteios: o emperra não gasta nenhum
			gastaram += 1
		if (b.jams as Array).is_empty():
			sem_emperra += 1
		else:
			var t1 := float(b.jams[0])
			if t1 < 1.79 or t1 > 1.91:
				primeiro_tarde += 1
		for T in b.jams:
			for f in zonas:
				if float(f[0]) + 1.0e-6 < float(T) and float(T) < float(f[1]) - 1.0e-6:
					no_letreiro += 1
		# o 1º ataque dele nunca é um emperra antes de 1,8 s se caiu na faixa do LUTEM!: sai um tique primeiro
		var primeiro: Array = b.moves[0]
		if float(primeiro[0]) < 1.35 and str(primeiro[1]) == "jam":
			primeiro_tique_antes += 1
		# a janela é (T, T + 1,0]: seus golpes no intervalo saem `open`, fora dele não
		for e in r.events:
			if int(e.get("who", -1)) != 0:
				continue
			var dentro := false
			for T in b.jams:
				if float(T) + 1.0e-9 < float(e.t) and float(e.t) <= float(T) + 1.0 + 1.0e-9:
					dentro = true
			if dentro != (str(e.get("posture", "")) == "open"):
				janela_errada += 1
	checar_igual(sem_emperra, 0, "todo caso tem emperra antes do fim (T2)")
	checar_igual(gastaram, 0, "o emperra não gasta sorteio nem gera golpe (3 sorteios por golpe) (T2)")
	checar_igual(no_letreiro, 0, "nenhum emperra começa nas faixas do letreiro do round (T2)")
	checar_igual(primeiro_tarde, 0, "o 1º emperra sai aos 1,8-1,9 s (M3)")
	checar_igual(primeiro_tique_antes, 0, "nenhum emperra sob o LUTEM! (antes de 1,35 s)")
	checar_igual(janela_errada, 0, "golpes seus em (T, T+1,0] saem na postura `open`, e só eles")
	# o emperra em qualquer estado: casos com Por cima, Clinch e Finalização têm emperra no chão ou preso
	var m := Luta.new(dados)
	checar(m is Luta, "motor criado")


# ---------------------------------------------------------------- T3: sem `heavy` nada muda (o urso da 10d1)
func _teste_urso_intacto() -> void:
	if not FileAccess.file_exists(CASOS_URSO):
		checar(false, "tests/data/fase10d1_casos.json existe")
		return
	var antigos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CASOS_URSO))
	var iguais := 0
	var primeira := ""
	for c in antigos.cases:
		var m := Luta.new(dados)
		m.passiva = (c.passive as Dictionary).duplicate(true)
		var adv: Array = [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_urso", "bear": c.bear}]
		var cen := m.preparar(c.player, adv, str(c.tactic))
		cen["life0"] = float(c.life0)
		var r := m.rodar(cen, null, PackedFloat64Array(c.draws), true)
		var ok: bool = r.win == c.win and r.ko == c.ko and absf(r.t_end - c.t_end) <= TOL_T and _aprox(r.pct_player, c.pct_player, 1e-9) \
			and _aprox(r.pct_opponent, c.pct_opponent, 1e-9) and (r.bear.moves as Array).size() == (c.bear_moves as Array).size() \
			and (r.bear.paws as Array).size() == (c.paws as Array).size() and int(r.bear.paw_hits) == int(c.paw_hits) and not bool(r.bear.jam)
		if ok:
			iguais += 1
		elif primeira == "":
			primeira = str(c.label)
	checar_igual(iguais, (antigos.cases as Array).size(), "os %d casos do urso da 10d1 seguem idênticos sem `heavy` (T3)%s" % [(antigos.cases as Array).size(), "" if primeira == "" else " | 1ª falha: " + primeira])


# ---------------------------------------------------------------- T4: a escada
func _teste_escada() -> void:
	var gs := _novo("f10d2_escada")
	checar_igual(str(gs.proximo_adversario().id), URSO, "o urso é o próximo")
	_forte(gs)
	gs.lutar()
	gs.fight_day = gs.dia_campanha() + 3  # data qualquer: a vitória recalcula
	var hoje: int = gs.dia_campanha()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win) and bool(r.get("secret_won", false)), "vence o urso")
	checar_igual(gs.indice_escada, 19, "vencer o urso leva ao índice 19")
	checar_igual(str(gs.proximo_adversario().id), CIB, "o próximo é A PRENSA")
	checar_igual(gs.estado_escada(), "fight", "a escada continua (não é CAMPANHA COMPLETA)")
	checar_igual(gs.fight_day, hoje + 8, "a data é hoje + 8 dias (4 min)")
	checar(str(r.get("secret_next_line", "")) == "PRÓXIMO INSCRITO… DIA %d" % gs.fight_day, "janela de vitória do urso: 'PRÓXIMO INSCRITO… DIA n' ('%s')" % str(r.get("secret_next_line", "")))
	checar(str(r.get("secret_next_name", "")) == "O INSCRITO Nº 13" and int(r.get("secret_next_day", 0)) == gs.fight_day, "nome anônimo do próximo e o dia")
	checar(gs.proxima_secreta_texto().find("8") >= 0, "HUD: PRÓXIMA LUTA SECRETA com os dias ('%s')" % gs.proxima_secreta_texto())
	checar_igual(gs.arena_da_luta(CIB), "arena_hangar", "arena do hangar")
	checar(not gs.convite_secreto_visivel(), "o envelope não volta para o ciborgue (C2)")
	# vencer A PRENSA: escada completa
	_forte(gs)
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(bool(r2.win) and bool(r2.get("secret_won", false)), "vence A PRENSA")
	checar_igual(gs.indice_escada, 20, "vencer leva ao índice 20")
	checar_igual(gs.estado_escada(), "fight", "10e1: depois da PRENSA vem o vigia (fight)")
	checar(r2.has("secret_next_line") and not r2.has("secret_close_line"), "10e1: a PRENSA anuncia o próximo inscrito e não fecha a escada")
	_liberar(gs)


# ---------------------------------------------------------------- T5: save antigo
func _teste_save_antigo() -> void:
	# a) save no templo com a escada completa da 10d1 (índice 19, sem data), urso vencido: o 19 passa a ser A PRENSA e a data é nova
	var pasta := pasta_limpa("f10d2_antigo")
	var a: Node = GameStateScript.new()
	a.inicializar(pasta, "res://data/config.json")
	a.autosave_ativo = false
	a.risco_hud_ativo = false
	a.baloes_escondidos = true
	a.pular_abertura()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		a.permanente[k] = 1
	a.permanente["temple_reached"] = true
	a.permanente["temple_campaign"] = 1
	a.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}}
	a.local_id = "temple"
	a.indice_escada = 19
	a.fight_day = -1
	a.segundos_campanha = 2.0 * a._calendario._segundos_por_dia()
	a.salvar()
	a.free()
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	checar_igual(b.indice_escada, 19, "save da 10d1: o índice 19 carrega (agora é A PRENSA)")
	checar_igual(str(b.proximo_adversario().get("id", "")), CIB, "o ciborgue é o próximo")
	checar(b.fight_day > 0, "a luta ganha data nova (fight_day %d)" % b.fight_day)
	checar_igual(b.fight_day, b.dia_campanha() + 8, "a data é hoje + 8")
	checar_igual(b.ficha_secreta(URSO).won, 1, "a ficha do urso volta")
	_liberar(b)
	# b) save antes do urso (índice 18): nada muda
	var pasta2 := pasta_limpa("f10d2_antigo2")
	var c: Node = GameStateScript.new()
	c.inicializar(pasta2, "res://data/config.json")
	c.autosave_ativo = false
	c.risco_hud_ativo = false
	c.baloes_escondidos = true
	c.pular_abertura()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		c.permanente[k] = 1
	c.local_id = "temple"
	c.indice_escada = 18
	c.fight_day = c._calendario._data_da_proxima_luta()
	var data: int = c.fight_day
	c.salvar()
	c.free()
	var d: Node = GameStateScript.new()
	d.inicializar(pasta2, "res://data/config.json")
	d.autosave_ativo = false
	d.risco_hud_ativo = false
	d.baloes_escondidos = true
	checar_igual(str(d.proximo_adversario().get("id", "")), URSO, "antes do urso: o urso segue sendo o próximo")
	checar_igual(d.fight_day, data, "antes do urso: a data não mudou")
	checar(d.convite_secreto_visivel(), "antes do urso: o envelope aparece como na 10d1")
	_liberar(d)


# ---------------------------------------------------------------- T6: a derrota
func _teste_derrota() -> void:
	var gs := _novo("f10d2_derrota", true)
	gs.atributos = {"strength": 1.0e11, "agility": 1.0e11, "endurance": 1.0e11}
	var info: Dictionary = gs.lutar()
	checar(not info.is_empty() and not bool(info.result.win), "fraco: A PRENSA vence")
	checar(info.has("cyborg") and info.cyborg.has("events") and not info.has("bear"), "luta_atual traz o bloco `cyborg` (e não o `bear`)")
	gs.aguardar_motivo()
	var resumo: Dictionary = gs.concluir_luta()
	checar(not bool(resumo.win) and not resumo.fim.is_empty(), "derrota: fim de campanha")
	checar_igual(str(gs.fim.get("kind", "")), "defeat", "o fim é derrota de liga")
	checar_igual(int(gs.ficha_secreta(CIB).lost), 1, "a derrota entra na ficha de A PRENSA")
	checar_igual(int(gs.ficha_secreta(CIB).won), 0, "sem vitória na ficha")
	var nota: Dictionary = gs.fim.get("reason", {}).get("opp_note", {})
	checar(not nota.is_empty() and str(nota.id).begins_with("adv_cib_"), "motivo da derrota: %s" % str(nota.get("id", "")))
	checar(str(nota.get("id", "")) in ["adv_cib_metal", "adv_cib_jam", "adv_cib_tick", "adv_cib_gears"], "o motivo é um dos 4")
	var t: Dictionary = gs.textos_fim()
	checar(str(t.get("opp_note", "")) != "" and str(t.get("opp_note_tip", "")) != "", "a janela de fim traz a linha e a dica")
	_liberar(gs)
	# os 4 motivos, na ordem do design §4
	var c := _cib()
	var adv: Array = [float(c.strength), float(c.agility), float(c.endurance), c.passive]
	var m := Luta.new(dados)
	m.passiva = {"type": "submission"}  # a Finalização é travada por ele
	var com_golpe := {"win": false, "ko": true, "bear": {"paws": [1.8], "open_hits": 2}}
	checar_igual(str(m.nota_adversario(com_golpe, adv).get("id", "")), "adv_cib_metal", "jeito travado e sem plano B: metal")
	m.passiva = {"type": "fast_hands"}  # Mão rápida não é travada por ele
	checar_igual(str(m.nota_adversario({"win": false, "ko": true, "bear": {"paws": [1.8], "open_hits": 0}}, adv).get("id", "")), "adv_cib_jam", "emperrou e nenhum golpe na janela: jam")
	checar_igual(str(m.nota_adversario({"win": false, "ko": false, "bear": {"paws": [1.8], "open_hits": 2}}, adv).get("id", "")), "adv_cib_tick", "luta até o fim do tempo: tick")
	checar_igual(str(m.nota_adversario({"win": false, "ko": true, "bear": {"paws": [1.8], "open_hits": 2}}, adv).get("id", "")), "adv_cib_gears", "o resto: gears")
	checar_igual(m.nota_adversario({"win": true, "ko": true, "bear": {"paws": [1.8], "open_hits": 2}}, adv), {}, "vitória não tem motivo")


# ---------------------------------------------------------------- T7: desafio ko_open
func _teste_desafio() -> void:
	var base := {"win": true, "ko": true, "t_ko": 2.3, "bear": {"jams": [1.8, 8.2]}}
	checar(Luta.desafio_ko_aberto(base, 1.0), "golpe final dentro da janela (1,8 a 2,8): cumpre")
	checar(not Luta.desafio_ko_aberto({"win": true, "ko": true, "t_ko": 1.8, "bear": {"jams": [1.8]}}, 1.0), "no mesmo instante do emperra: fora (a janela é (T, ...])")
	checar(Luta.desafio_ko_aberto({"win": true, "ko": true, "t_ko": 2.8, "bear": {"jams": [1.8]}}, 1.0), "no fim da janela (T + 1,0): dentro")
	checar(not Luta.desafio_ko_aberto({"win": true, "ko": true, "t_ko": 2.9, "bear": {"jams": [1.8]}}, 1.0), "depois da janela: fora")
	checar(not Luta.desafio_ko_aberto({"win": true, "ko": false, "t_ko": -1.0, "bear": {"jams": [1.8]}}, 1.0), "luta que foi aos pontos: fora")
	checar(not Luta.desafio_ko_aberto({"win": false, "ko": true, "t_ko": 2.3, "bear": {"jams": [1.8]}}, 1.0), "derrota: fora")
	checar(not Luta.desafio_ko_aberto({"win": true, "ko": true, "t_ko": 2.3}, 1.0), "sem roteiro: fora")
	checar(not Luta.desafio_ko_aberto({"win": true, "ko": true, "t_ko": 5.0, "bear": {"jams": [1.8, 8.2]}}, 1.0), "entre duas janelas: fora")
	# nos casos exatos: o desafio bate com a regra (T1 já conferiu o número); aqui, que há casos de cada lado
	if not casos.is_empty():
		var sim := 0
		var nao := 0
		for c in casos.cases:
			if bool(c.challenge):
				sim += 1
			elif bool(c.win):
				nao += 1
		checar(sim == 7 and nao >= 50, "casos com e sem o desafio (%d e %d vitórias sem)" % [sim, nao])


# ---------------------------------------------------------------- T8: a vinheta é só apresentação
func _teste_vinheta() -> void:
	var a := _novo("f10d2_vinheta_a", true)
	a.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	a.rng.seed = 12345
	var ia: Dictionary = a.lutar()
	checar(bool(ia.first_time) and bool(ia.moment.full), "1ª luta: vinheta completa (first_time)")
	checar(absf(float(ia.moment.total_s) - 4.0) < 1e-9 and (ia.moment.marks as Array).size() == 10, "vinheta completa: 4,0 s e 10 marcos")
	checar(bool(ia.moment.skippable) and absf(float(ia.moment.skip_after_s) - 0.3) < 1e-9, "pulável depois de 0,3 s")
	checar(str(ia.intro_line) == a.texto_ui("secret_cib_entrance_anon"), "letreiro anônimo na 1ª vez")
	var com_juiza := 0
	for mk in ia.moment.marks:
		if str(mk.judge_line) != "":
			com_juiza += 1
	checar_igual(com_juiza, 1, "a juíza comenta o 1º tapa no cotovelo (uma linha)")
	checar(ia.has("cyborg_screen") and ia.has("challenge") and str(ia.challenge.type) == "ko_open", "extras da luta: cyborg_screen e desafio ko_open")
	var b := _novo("f10d2_vinheta_b", true)
	b.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	b.permanente["secret"][CIB] = {"won": 0, "lost": 1, "first_win_campaign": 0}
	b.rng.seed = 12345
	var ib: Dictionary = b.lutar()
	checar(not bool(ib.first_time) and not bool(ib.moment.full) and absf(float(ib.moment.total_s) - 1.2) < 1e-9, "depois da 1ª luta: vinheta curta de 1,2 s")
	checar(str(ib.intro_line) == b.texto_ui("secret_cib_entrance"), "letreiro com o nome depois da 1ª luta")
	checar_igual(int(ia.seed), int(ib.seed), "mesma semente")
	var mesmos: bool = ia.events.size() == ib.events.size() and bool(ia.result.win) == bool(ib.result.win) and absf(float(ia.result.pct_player) - float(ib.result.pct_player)) < 1e-12
	for i in mini(ia.events.size(), ib.events.size()):
		mesmos = mesmos and absf(float(ia.events[i].t) - float(ib.events[i].t)) < 1e-12 and absf(float(ia.events[i].damage) - float(ib.events[i].damage)) < 1e-6
	checar(mesmos, "mesma semente com e sem a vinheta completa: mesma luta (T8)")
	_liberar(a)
	_liberar(b)


# ---------------------------------------------------------------- T9: roteiro inválido
func _teste_roteiro_invalido() -> void:
	var bom: Dictionary = (_cib().passive as Dictionary).duplicate(true)
	var f := FightData.new()
	var r0 := f._validar_passiva_adv(bom, "t_bom")
	checar(r0.has("bear") and r0.has("locks") and str(r0.bear.heavy) == "jam" and r0.bear.jam_free_only == false, "roteiro bom: lido com heavy jam e as travas")
	var ruins := {
		"stand_s diferente de 0": {"stand_s": 1.0},
		"heavy desconhecido": {"heavy": "x"},
		"on4_s curto": {"on4_s": 0.2},
		"open_mult baixo": {"open_mult": 0.5},
		"recover_s < open_s": {"recover_s": 0.5},
		"order sem emperra": {"order": ["scratch", "scratch"]},
		"campo ausente": {"scratch_gap_s": null},
	}
	for nome in ruins:
		var p: Dictionary = bom.duplicate(true)
		for k in ruins[nome]:
			if ruins[nome][k] == null:
				p.bear.erase(k)
			else:
				p.bear[k] = ruins[nome][k]
		var r := f._validar_passiva_adv(p, "t_ruim")
		checar(not r.has("bear") and r.has("locks"), "roteiro inválido (%s): sem roteiro, com as travas (T9)" % nome)
	var q: Dictionary = bom.duplicate(true)
	q.bear.jam_free_only = true
	checar(f._validar_passiva_adv(q, "t_livre").bear.jam_free_only == true, "jam_free_only true é aceito")
	# o urso (sem heavy) segue valendo como era
	var urso: Dictionary = (dados.adversario(URSO).passive as Dictionary).duplicate(true)
	checar(f._validar_passiva_adv(urso, "t_urso").has("bear") and not f._validar_passiva_adv(urso, "t_urso").bear.has("heavy"), "o urso sem heavy segue lido")
	var urso2: Dictionary = urso.duplicate(true)
	urso2.bear.stand_s = 0.0
	checar(not f._validar_passiva_adv(urso2, "t_urso2").has("bear"), "urso com stand_s 0: inválido (a faixa 0,8-2,0 segue)")
	# luta contra adversário sem roteiro lido: sem `bear` no resultado
	var m := Luta.new(dados)
	var sem := f._validar_passiva_adv({"id": "adv_cib", "locks": bom.locks, "bear": {"heavy": "jam", "order": []}}, "t")
	var res := m.lutar([3.0e12, 3.0e12, 3.0e12], [12.0e12, 4.0e12, 13.0e12, sem], "defensive", 1, false)
	checar(not res.has("bear"), "ciborgue sem roteiro lido: luta normal, sem `bear`")


# ---------------------------------------------------------------- T10: o envelope
func _teste_envelope() -> void:
	var gs := _novo("f10d2_envelope")
	checar(gs.convite_secreto_visivel(), "urso pela frente no templo: envelope na mala")
	_forte(gs)
	gs.lutar()
	gs.concluir_luta()
	checar(not gs.convite_secreto_visivel(), "o envelope some depois do urso e não volta para o ciborgue (T10)")
	checar(not bool(gs.estado_templo_secreto().envelope), "estado do templo: sem envelope")
	checar(bool(gs.estado_templo_secreto().partner), "o urso parceiro aparece")
	# nova campanha: escada zerada até o Bento vencido, urso pela frente: o envelope volta
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	checar(gs.convite_secreto_visivel(), "campanha nova com o urso pela frente: o envelope volta")
	_liberar(gs)


# ---------------------------------------------------------------- prêmio, troféu, marco e o fecho da 10d
func _teste_vitoria_e_fecho() -> void:
	var gs := _novo("f10d2_premio", true)
	_forte(gs)
	var din0: float = gs.dinheiro
	var fama0: int = gs.fama
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	checar(absf(float(r.money) - 1000000.0 * (1.0 + gs._arvore._b("money_bonus"))) < 1.0, "prêmio em dinheiro: 1.000.000")
	checar(int(r.fame) == 1500 and gs.fama - fama0 == 1500 and gs.dinheiro > din0, "prêmio de fama: 1.500")
	checar(bool(r.secret_first_win) and str(r.secret_prize_title) == "PRENSA VENCIDA" and str(r.secret_press_title) == "QUEM TRAVOU A PRENSA", "1ª vitória: título e manchete")
	checar(str(r.get("secret_menu_mark", "")) == "UM PARAFUSO NA PRATELEIRA", "1ª vitória: marca do menu")
	checar(not r.has("secret_close_line"), "10e1: o fecho da 10d saiu da PRENSA (só o último da liga fecha)")
	checar(not r.has("bear_partner") and str(r.get("secret_next_line", "")) != "", "sem parceiro do templo; com o próximo inscrito (o vigia)")
	checar(gs.marco("secret_cyborg_won"), "marco secret_cyborg_won")
	checar(str(r.secret_trophy.id) == "cib_bolt" and not bool(r.secret_trophy.rare) and str(r.secret_trophy.name) == "PARAFUSO DA PRENSA DOURADO", "troféu comum cib_bolt")
	var disparou := false
	for g in gs._gatilhos_quadro:
		if str(g.id) == "secret_10d_closed":
			disparou = true
	checar(disparou, "a fala da juíza (secret_10d_closed) entra na fila")
	var t: Dictionary = gs.trofeus_secretos()
	checar(str(t.id) == "urso_claw" and (t.items as Array).size() == 4, "trofeus: as chaves do urso em cima e `items` com os 4")
	checar(str(t.items[1].id) == "cib_bolt" and bool(t.items[1].common) and not bool(t.items[1].rare) and bool(t.items[0].common), "troféu do ciborgue: comum (e o do urso vem da ficha)")
	checar(int(gs.ficha_secreta(CIB).won) == 1 and int(gs.ficha_secreta(CIB).first_win_campaign) == 14, "ficha: 1 vitória, campanha 14")
	checar(gs.urso_no_templo().is_empty() == false and not gs.urso_no_templo().has("x"), "o parceiro do templo continua sendo só o urso (C4)")
	# 2ª vitória da linhagem: sem fecho
	gs.indice_escada = gs.lutas.indice_adversario(CIB)
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs._gatilhos_quadro = []
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(not bool(r2.secret_first_win) and not r2.has("secret_close_line") and not r2.has("secret_menu_mark"), "2ª vitória: sem fecho nem marca nova")
	checar_igual(int(gs.ficha_secreta(CIB).won), 2, "ficha: 2 vitórias")
	_liberar(gs)
	# o desafio raro, direto no `ao_vencer` com um caso do simulador (golpe final dentro da janela)
	if not casos.is_empty():
		var caso := {}
		for c in casos.cases:
			if bool(c.challenge):
				caso = c
				break
		var g2 := _novo("f10d2_raro", true)
		var snap := {"result": {"win": true, "ko": true, "t_ko": float(caso.t_ko), "pct_player": float(caso.pct_player),
			"bear": {"paw_hits": 0, "paws": (caso.jams as Array).size(), "open_hits": 1, "jams": caso.jams}}}
		var rr: Dictionary = g2._secreto.ao_vencer(g2.lutas.adversario(CIB), snap)
		checar(bool(rr.secret_challenge) and bool(rr.secret_rare_new) and bool(rr.secret_trophy.rare) and str(rr.secret_trophy.name) == "PARAFUSO ASSINADO", "desafio raro cumprido: troféu raro (%s)" % str(rr))
		checar_igual(int(g2.ficha_secreta(CIB).challenge), 1, "a ficha guarda o desafio")
		checar(bool(g2.trofeus_secretos().items[1].rare), "troféu raro derivado do save")
		_liberar(g2)


# ---------------------------------------------------------------- prévia e o que a tela lê
func _teste_previa_e_tela() -> void:
	var gs := _novo("f10d2_previa", true)
	gs.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	var pv: Dictionary = gs.previa()
	checar(not pv.is_empty() and bool(pv.get("secret", false)), "prévia de A PRENSA (secret)")
	checar(str(pv.opp_passive_id) == "adv_cib" and str(pv.opp_passive_name) == "TIQUE E TRAVA", "prévia: passiva TIQUE E TRAVA")
	checar(pv.has("cyborg") and not pv.has("bear"), "prévia: bloco `cyborg` (sem `bear`)")
	checar(absf(float(pv.cyborg.open_s) - 1.0) < 1e-9 and absf(float(pv.cyborg.open_mult) - 2.0) < 1e-9 and absf(float(pv.cyborg.tick_s) - 1.0) < 1e-9, "prévia: janela 1 s x2,0 e tique de 1 s")
	checar(pv.has("cyborg_challenge") and (pv.cyborg_challenge.tactics as Dictionary).size() == 3 and int(pv.cyborg_challenge.percent) >= 0, "prévia: chance do desafio por tática")
	checar(str(pv.cyborg_challenge.type) == "ko_open" and str(pv.cyborg_challenge.text) == "DERRUBE-O COM O BRAÇO EMPERRADO", "prévia: texto do desafio")
	checar(str(pv.fight_line) == "NÃO CANSA. QUANDO O BRAÇO TRAVA, BATA", "prévia: linha da luta")
	checar(pv.opponent.name == "A PRENSA", "prévia: o nome em texto")
	# luta_atual: eventos da prensa
	gs.rng.seed = 4242
	var info: Dictionary = gs.lutar()
	var cb: Dictionary = info.cyborg
	checar(not (cb.events as Array).is_empty() and not (cb.jams as Array).is_empty(), "luta_atual().cyborg: eventos e emperras")
	var tipos := {}
	var ordenado := true
	for i in (cb.events as Array).size():
		tipos[str(cb.events[i].kind)] = true
		if i > 0:
			ordenado = ordenado and float(cb.events[i].t) >= float(cb.events[i - 1].t) - 1e-12
	checar(tipos.has("tick") and tipos.has("jam") and tipos.has("open"), "eventos: tick, jam e open")
	checar(ordenado, "eventos em ordem de tempo")
	var t1 := float(cb.jams[0])
	checar(t1 >= 1.79 and t1 <= 1.91, "o 1º emperra sai aos 1,8-1,9 s (%.2f)" % t1)
	var abre_junto := false
	for e in cb.events:
		if str(e.kind) == "jam" and absf(float(e.t) - t1) < 1e-9:
			abre_junto = true
	var open_ok := false
	for e in cb.events:
		if str(e.kind) == "open" and absf(float(e.t) - t1) < 1e-9 and absf(float(e.until) - (t1 + 1.0)) < 1e-9:
			open_ok = true
	checar(abre_junto and open_ok, "a janela abre junto com o gesto e dura 1,0 s")
	checar(float(cb.open_s) == 1.0 and float(cb.open_mult) == 2.0 and float(cb.tick_s) == 1.0 and cb.screen.has("jam_sheets"), "open_s, open_mult, tick_s e screen no bloco")
	checar(cb.has("challenge_done") and cb.has("defeat_reason"), "challenge_done e defeat_reason no bloco")
	var com_move := 0
	var com_postura := 0
	for e in info.events:
		if int(e.who) == 1 and str(e.bear_move) != "":
			com_move += 1
		if int(e.who) == 0 and str(e.posture) != "":
			com_postura += 1
	checar(com_move > 0 and com_postura > 0, "eventos trazem bear_move (dele) e posture (seu)")
	checar(info.has("arena") and str(info.arena) == "arena_hangar", "arena da luta: hangar")
	# poses: em pé, no chão e no clinch pelo último evento
	var fake := [{"t": 1.0, "phase_after": "standing", "clinch": false}, {"t": 2.0, "phase_after": "ground", "clinch": false},
		{"t": 4.0, "phase_after": "standing", "clinch": true}, {"t": 6.0, "phase_after": "standing", "clinch": false}]
	checar_igual(gs._secreto._pose_em(fake, 0.5), "stand", "pose antes de tudo: em pé")
	checar_igual(gs._secreto._pose_em(fake, 3.0), "ground", "pose depois da queda: no chão (de costas)")
	checar_igual(gs._secreto._pose_em(fake, 5.0), "clinch", "pose preso: clinch")
	checar_igual(gs._secreto._pose_em(fake, 7.0), "stand", "pose depois de soltar: em pé")
	_liberar(gs)
	# a luta com Por cima e com Clinch traz emperra no chão e no clinch (os casos exatos têm os dois)
	if not casos.is_empty():
		var chao := 0
		var preso := 0
		for c in casos.cases:
			var tipo := str(c.passive.type)
			if tipo != "top_control" and tipo != "thai_clinch":
				continue
			var r := _rodar_caso(c)
			var evs: Array = (r.events as Array).filter(func(e: Dictionary) -> bool: return int(e.who) >= 0)
			for T in r.bear.jams:
				var estado := "stand"
				for e in evs:
					if float(e.t) > float(T) + 1.0e-9:
						break
					estado = "clinch" if bool(e.get("clinch", false)) else ("ground" if bool(e.get("ground", false)) else "stand")
				if estado == "ground":
					chao += 1
				elif estado == "clinch":
					preso += 1
		checar(chao >= 1 and preso >= 1, "há emperra no chão (%d) e preso no clinch (%d) nos casos exatos (M4)" % [chao, preso])


# ---------------------------------------------------------------- save v13
func _teste_save() -> void:
	var pasta := pasta_limpa("f10d2_save")
	var a: Node = GameStateScript.new()
	a.inicializar(pasta, "res://data/config.json")
	a.autosave_ativo = false
	a.risco_hud_ativo = false
	a.baloes_escondidos = true
	a.pular_abertura()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		a.permanente[k] = 1
	a.permanente["secret"] = {URSO: {"won": 2, "lost": 1, "first_win_campaign": 9, "challenge": 1}, CIB: {"won": 1, "lost": 3, "first_win_campaign": 11, "challenge": 1}}
	a.salvar()
	var d = JSON.parse_string(FileAccess.get_file_as_string(pasta.path_join("save.json")))
	checar(d is Dictionary and int(d.get("version", 0)) == 13, "o save continua v13")
	checar(int(d.state.permanent.secret[CIB].won) == 1 and int(d.state.permanent.secret[CIB].lost) == 3, "permanent.secret gravado com o ciborgue")
	a.free()
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	var f: Dictionary = b.ficha_secreta(CIB)
	checar(int(f.won) == 1 and int(f.lost) == 3 and int(f.first_win_campaign) == 11 and int(f.challenge) == 1, "a ficha do ciborgue volta do save")
	_liberar(b)
	# ciborgue vencido sem o urso vencido: descartado, com aviso
	var sujo: Dictionary = d.duplicate(true)
	sujo.state.permanent.secret[URSO] = {"won": 0, "lost": 2, "first_win_campaign": 0}
	var pasta2 := pasta_limpa("f10d2_save2")
	FileAccess.open(pasta2.path_join("save.json"), FileAccess.WRITE).store_string(JSON.stringify(sujo))
	var c: Node = GameStateScript.new()
	c.inicializar(pasta2, "res://data/config.json")
	c.autosave_ativo = false
	checar_igual(int(c.ficha_secreta(CIB).won), 0, "vitória sobre A PRENSA sem o urso vencido: descartada")
	checar_igual(int(c.ficha_secreta(URSO).lost), 2, "a ficha do urso fica")
	_liberar(c)
	# luta pendente contra o ciborgue: os emperras sobrevivem ao salvar e carregar
	var g: Node = _novo("f10d2_save3", true)
	g.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	g.lutar()
	var jams_antes: Array = (g.luta.result.bear.jams as Array).duplicate()
	g.salvar()
	var pasta3: String = g.store.pasta if "pasta" in g.store else ""
	checar(jams_antes.size() >= 1, "a luta salva traz as horas dos emperras (%d)" % jams_antes.size())
	var js = JSON.parse_string(FileAccess.get_file_as_string(pasta3.path_join("save.json")))
	checar(js is Dictionary and js.state.career.fight.result.bear.has("jams"), "career.fight.result.bear.jams gravado")
	_liberar(g)
	# save sem os campos novos: carrega sem erro
	var antigo: Dictionary = d.duplicate(true)
	antigo.state.permanent.secret.erase(CIB)
	var pasta4 := pasta_limpa("f10d2_save4")
	FileAccess.open(pasta4.path_join("save.json"), FileAccess.WRITE).store_string(JSON.stringify(antigo))
	var h: Node = GameStateScript.new()
	h.inicializar(pasta4, "res://data/config.json")
	h.autosave_ativo = false
	checar(int(h.ficha_secreta(CIB).won) == 0 and int(h.ficha_secreta(URSO).won) == 2, "save da 10d1 (sem a ficha do ciborgue) carrega sem erro")
	_liberar(h)
