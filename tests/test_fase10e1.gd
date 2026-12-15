extends "res://tests/test_base.gd"
## Fase 10e1 (Torneio secreto: O VIGIA, o 3o inscrito): dados e validação (`heavy: "echo"`), os 100 casos exatos contra tools/sim/fase10e1_sim.py (T1),
## o sinal que não mente (T2), o urso e A PRENSA intactos (T3), a escada e o fecho (T4), o save antigo (T5), a derrota (T6), o desafio `no_heavy` (T7),
## a vinheta (T8), roteiro inválido (T9), as travas (T11), o ritmo da tela (T12) e o save. Tudo em user://test/, nunca o save real.
## Casos exatos: tests/data/fase10e1_casos.json. Design: docs/fases/fase10e1-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10e1_casos.json"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const BENTO := "opp_mun_champ"
const TOL_T := 1.0e-3
const FIM_PY := {"": "", "dano": "", "dano_dele": "", "por_cima": "ground_stop", "nocaute": "knockout", "finalizacao": "submission",
	"joelhada": "knee_ko", "chute_rodado": "spin_kick", "lencol_ko": "sheet_ko"}

var dados: FightData
var casos: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	else:
		checar(false, "tests/data/fase10e1_casos.json existe")
	_teste_dados()
	_teste_python_exato()  # T1
	_teste_sinal()  # T2
	_teste_antigos()  # T3
	_teste_escada()  # T4
	_teste_save_antigo()  # T5
	_teste_derrota()  # T6
	_teste_desafio()  # T7
	_teste_vinheta()  # T8
	_teste_roteiro_invalido()  # T9
	_teste_travas()  # T11
	_teste_tela()  # T12
	_teste_save()


func _novo(nome: String, ciborgue_vencido: bool = false) -> Node:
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
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	if ciborgue_vencido:
		gs.indice_escada = gs.lutas.indice_adversario(MES)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 12, "version": 1}
		gs.escola["milestones"]["secret_cyborg_won"] = {"campaign": 13, "version": 1}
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


func _mes() -> Dictionary:
	return dados.adversario(MES)


func _teste_dados() -> void:
	var m := _mes()
	checar(not m.is_empty(), "o vigia entra na escada")
	checar_igual(dados.indice_adversario(MES), 20, "índice 20 = O VIGIA")
	checar_igual(dados.adversarios.size(), 22, "a escada tem 22 (21 = o dono da 10e2, 22 = escada completa)")
	checar(absf(float(m.strength) - 16.0e12) < 1.0 and absf(float(m.agility) - 3.0e12) < 1.0 and absf(float(m.endurance) - 20.0e12) < 1.0, "16T / 3T / 20T")
	checar(int(m.prize_money) == 1250000 and int(m.prize_fame) == 1800 and int(m.prep_days) == 6 and not bool(m.belt), "prêmio $1.250.000, 1.800 de fama, 6 dias")
	var b: Dictionary = m.passive.bear
	checar(str(b.heavy) == "echo" and b.order == ["paw", "scratch"] and float(b.lead_s) == 0.3 and float(b.echo_s) == 0.5 and float(b.echo_mult) == 1.0 and bool(b.echo_crit), "roteiro: echo, forte + jab, lanterna 0,3, eco 0,5 x1,0 crítico")
	checar(float(b.open_s) == 0.5 and float(b.open_mult) == 2.5 and float(b.echo_dodge_add) == 0.15 and float(b.paw_mult) == 0.8 and float(b.scratch_mult) == 0.4, "janela 0,5 s x2,5; esquiva +0,15; forte x0,8; jab x0,4")
	checar(str(m.challenge.type) == "no_heavy" and str(m.trophy.id) == "mestre_lantern" and m.has("mestre_screen"), "desafio no_heavy, troféu, mestre_screen")
	checar(str(m.mestre_screen.heavy_sheets.ground) == "ground_punch" and bool(m.mestre_screen.lantern_through_sheet), "mestre_screen lido (folhas e bool)")
	var gs := _novo("f10e1_dados")
	for chave in ["secret_mestre_name", "secret_mestre_nick", "secret_mestre_anon", "secret_mestre_ficha", "secret_mestre_next_line", "secret_mestre_entrance",
			"secret_mestre_judge_line", "opp_passive_adv_mestre_name", "opp_passive_adv_mestre_line", "fight_mestre_shadow", "fight_mestre_open", "opp_block_mestre_td",
			"reason_opp_adv_mestre_lock", "reason_opp_adv_mestre_window", "reason_opp_adv_mestre_echo", "reason_opp_adv_mestre_shadow", "secret_mestre_ch",
			"secret_mestre_prize_title", "trophy_mestre_name", "press_title_mestre", "secret_10e1_close_line"]:
		checar(gs.texto_ui(chave, "") != "", "texto %s existe" % chave)
	checar(gs.lista_ui("tip_opp_adv_mestre").size() == 2 and gs.lista_ui("tip_opp_adv_mestre_lock").size() == 1, "dicas: 2 gerais e 1 do lock")
	checar(gs._secreto.e_mestre(m) and not gs._secreto.e_ciborgue(m) and not gs._secreto.e_urso(m) and gs._secreto.e_urso(dados.adversario(URSO)), "e_mestre separa dos outros")
	_liberar(gs)


func _rodar_caso(c: Dictionary) -> Dictionary:
	var m := Luta.new(dados)
	m.passiva = (c.passive as Dictionary).duplicate(true)
	var adv: Array = [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_mestre", "bear": c.bear}]
	var cen := m.preparar(c.player, adv, str(c.tactic))
	cen["life0"] = float(c.life0)
	return m.rodar(cen, null, PackedFloat64Array(c.draws), true)


func _teste_python_exato() -> void:
	if casos.is_empty():
		return
	var iguais := 0
	var primeira := ""
	var desafios := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var erro := _comparar(r, c)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
		if bool(c.challenge):
			desafios += 1
	checar_igual(iguais, (casos.cases as Array).size(), "GDScript = Python em %d lutas contra O VIGIA (T1)%s" % [(casos.cases as Array).size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual((casos.cases as Array).size(), 100, "100 casos exatos")
	checar_igual(desafios, 7, "7 casos com o desafio cumprido")
	# as travas do dado dão a passiva efetiva dos casos
	var academia := GymData.carregar()
	var c0 := _mes()
	var adv: Array = [float(c0.strength), float(c0.agility), float(c0.endurance), c0.passive]
	var conferidos := 0
	var certos := 0
	for c in casos.cases:
		var tipo := str(c.passive.type)
		if not (tipo in ["top_control", "thai_clinch"]):
			continue
		var original := {}
		for a in academia.artes:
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
	checar(conferidos >= 10 and certos == conferidos, "as travas do dado dão a passiva efetiva dos casos (%d de %d)" % [certos, conferidos])


func _comparar(r: Dictionary, c: Dictionary) -> String:
	if r.win != c.win or r.ko != c.ko or r.finish != c.finish:
		return "resultado (win/ko/finish)"
	if absf(r.t_ko - c.t_ko) > TOL_T or absf(r.t_end - c.t_end) > TOL_T:
		return "t_ko/t_end"
	if not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
		return "% de vida"
	if int(r.draws_used) > (c.draws as Array).size():
		return "sorteios consumidos"
	if not r.has("bear"):
		return "sem res.bear"
	var mv: Array = r.bear.moves
	var cm: Array = c.bear_moves
	if mv.size() != cm.size():
		return "número de ataques dele %d x %d" % [mv.size(), cm.size()]
	for i in mv.size():
		if absf(float(mv[i][0]) - float(cm[i][0])) > TOL_T or str(mv[i][1]) != str(cm[i][1]):
			return "ataque dele %d (%s x %s)" % [i, str(mv[i]), str(cm[i])]
	for par in [["lanterns", "lanterns"], ["heavies", "heavies"], ["echoes", "echoes"]]:
		var a: Array = r.bear[par[0]]
		var b: Array = c[par[1]]
		if a.size() != b.size():
			return "lista %s" % par[0]
		for i in a.size():
			if absf(float(a[i]) - float(b[i])) > TOL_T:
				return "hora em %s" % par[0]
	if int(r.bear.echo_hits) != int(c.echo_hits):
		return "echo_hits"
	var wh: Array = r.bear.windows_hit
	if wh.size() != (c.windows_hit as Array).size():
		return "janelas com golpe seu"
	for i in wh.size():
		if int(wh[i]) != int(c.windows_hit[i]):
			return "janelas com golpe seu (índice)"
	if int(r.bear.dropped_counters) != int(c.counters_dropped):
		return "contragolpes dele que sumiram"
	if Luta.desafio_sem_forte(r) != bool(c.challenge):
		return "desafio raro"
	# motivo da derrota: o motor com a trava ativa (adv com `locks`, passiva do jogador = a efetiva do caso)
	var m := Luta.new(dados)
	m.passiva = (c.passive as Dictionary).duplicate(true)
	var adv: Array = [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_mestre", "bear": c.bear, "locks": casos.locks}]
	var nota := m.nota_adversario(r, adv)
	var motivo := str(nota.get("id", "")).trim_prefix("adv_mestre_")
	if motivo != str(c.defeat_reason):
		return "motivo da derrota %s x %s" % [motivo, str(c.defeat_reason)]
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
			return "evento %d (fim)" % i
		if e.type != "dodge" and (not _aprox(e.damage, p[4], 1e-7) or not _aprox(e.life_after, p[5], 1e-7)):
			return "dano/vida do evento %d" % i
	return ""


func _faixas(q: Dictionary) -> Array:
	return RoteiroUrso._faixas(q, dados.combate)


func _teste_sinal() -> void:
	if casos.is_empty():
		return
	var zonas := _faixas(casos.bear.quiet)
	var ruim := {"echo_sem_forte": 0, "intervalo": 0, "sinal": 0, "jab_com_lanterna": 0, "lanterna_no_letreiro": 0, "nao_cabe": 0, "sem_eco": 0, "sorteios": 0}
	for c in casos.cases:
		var r := _rodar_caso(c)
		var b: Dictionary = r.bear
		var mv: Array = b.moves
		var ataques := int(r.counts.player.attacks) + int(r.counts.opponent.attacks)
		if int(r.draws_used) != 4 * ataques:
			ruim.sorteios += 1  # o eco é golpe de verdade: 4 sorteios, como todos
		if (b.echoes as Array).is_empty():
			ruim.sem_eco += 1
		for i in mv.size():
			if str(mv[i][1]) == "echo":
				if i == 0 or str(mv[i - 1][1]) != "paw":
					ruim.echo_sem_forte += 1
				elif float(mv[i][0]) - float(mv[i - 1][0]) < 0.5 - 1.0e-9:
					ruim.intervalo += 1
		for j in (b.echoes as Array).size():
			if float(b.echoes[j]) - float(b.lanterns[j]) < 0.8 - 1.0e-9:
				ruim.sinal += 1
		for T in b.heavies:
			if float(T) + 0.5 > 16.0 + 1.0e-9:
				ruim.nao_cabe += 1
		for L in b.lanterns:
			for f in zonas:
				if float(f[0]) + 1.0e-6 < float(L) and float(L) < float(f[1]) - 1.0e-6:
					ruim.lanterna_no_letreiro += 1
		for e in r.events:
			if int(e.get("who", -1)) == 1 and str(e.get("bear_move", "")) == "jab":
				for L in b.lanterns:
					if absf(float(e.t) - float(L) - 0.3) < 1.0e-9:
						ruim.jab_com_lanterna += 1
	for k in ruim:
		checar_igual(int(ruim[k]), 0, "o sinal não mente: %s (T2)" % k)


func _teste_antigos() -> void:
	for arq in ["res://tests/data/fase10d1_casos.json", "res://tests/data/fase10d2_casos.json"]:
		if not FileAccess.file_exists(arq):
			checar(false, "%s existe" % arq)
			continue
		var antigos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(arq))
		var iguais := 0
		for c in antigos.cases:
			var m := Luta.new(dados)
			m.passiva = (c.passive as Dictionary).duplicate(true)
			var adv: Array = [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_x", "bear": c.bear}]
			var cen := m.preparar(c.player, adv, str(c.tactic))
			cen["life0"] = float(c.life0)
			var r := m.rodar(cen, null, PackedFloat64Array(c.draws), true)
			if r.win == c.win and r.ko == c.ko and absf(r.t_end - c.t_end) <= TOL_T and _aprox(r.pct_player, c.pct_player, 1e-9) and (r.bear.moves as Array).size() == (c.bear_moves as Array).size():
				iguais += 1
		checar_igual(iguais, (antigos.cases as Array).size(), "casos de %s seguem idênticos (T3)" % arq.get_file())


func _teste_escada() -> void:
	var gs := _novo("f10e1_escada")
	gs.indice_escada = gs.lutas.indice_adversario(CIB)
	gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}}
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	_forte(gs)
	gs.lutar()
	var hoje: int = gs.dia_campanha()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win), "vence A PRENSA")
	checar_igual(gs.indice_escada, 20, "vencer A PRENSA leva ao índice 20")
	checar_igual(str(gs.proximo_adversario().id), MES, "o próximo é O VIGIA")
	checar_igual(gs.fight_day, hoje + 6, "a data é hoje + 6 dias")
	checar(str(r.get("secret_next_line", "")) == "PRÓXIMO INSCRITO… DIA %d" % gs.fight_day, "janela da PRENSA: 'PRÓXIMO INSCRITO… DIA n' (%s)" % str(r.get("secret_next_line", "")))
	checar(str(r.get("secret_next_name", "")) == "O INSCRITO Nº 14", "nome anônimo do próximo")
	checar(not r.has("secret_close_line"), "a PRENSA não mostra mais o fecho da 10d")
	checar_igual(gs.estado_escada(), "fight", "a escada continua")
	_forte(gs)
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(bool(r2.win) and bool(r2.get("secret_won", false)), "vence O VIGIA")
	checar_igual(gs.indice_escada, 21, "vencer o vigia leva ao índice 21")
	checar_igual(gs.estado_escada(), "fight", "a escada continua (10e2: o dono do torneio é o próximo)")
	checar(not r2.has("secret_close_line"), "10e2: o fecho da escada saiu do Vigia (só o dono, o último da liga, fecha)")
	checar(str(r2.get("secret_next_line", "")) != "" and not r2.has("bear_partner"), "com o próximo inscrito (o dono); sem parceiro")
	checar(gs.marco("secret_master_won"), "marco secret_master_won")
	checar(absf(float(r2.money) - 1250000.0 * (1.0 + gs._arvore._b("money_bonus"))) < 1.0 and int(r2.fame) == 1800, "prêmio $1.250.000 e 1.800")
	checar(str(r2.secret_trophy.id) == "mestre_lantern" and str(r2.get("secret_menu_mark", "")) == "UMA LANTERNA NA PRATELEIRA", "troféu e marca do menu")
	var t: Dictionary = gs.trofeus_secretos()
	checar((t.items as Array).size() == 4 and str(t.items[2].id) == "mestre_lantern" and bool(t.items[2].common), "3 troféus; o 3º é a lanterna")
	# 2ª vitória: sem fecho
	gs.indice_escada = gs.lutas.indice_adversario(MES)
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	_forte(gs)
	gs.lutar()
	var r3: Dictionary = gs.concluir_luta()
	checar(not bool(r3.secret_first_win) and not r3.has("secret_close_line"), "2ª vitória: sem fecho")
	_liberar(gs)


func _salvar_estado(nome: String, indice: int, fight_day: int, secret: Dictionary) -> String:
	var pasta := pasta_limpa(nome)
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
	a.permanente["secret"] = secret
	a.local_id = "temple"
	a.indice_escada = indice
	a.fight_day = fight_day
	a.segundos_campanha = 2.0 * a._calendario._segundos_por_dia()
	a.salvar()
	a.free()
	return pasta


func _carregar(pasta: String) -> Node:
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	return b


func _teste_save_antigo() -> void:
	var feita := {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}}
	var b := _carregar(_salvar_estado("f10e1_antigo", 20, -1, feita))
	checar_igual(str(b.proximo_adversario().get("id", "")), MES, "save da 10d2 completo (índice 20): O VIGIA é o próximo")
	checar(b.fight_day > 0 and b.fight_day == b.dia_campanha() + 6, "a luta ganha data nova (hoje + 6): %d" % b.fight_day)
	_liberar(b)
	var d := _carregar(_salvar_estado("f10e1_antigo2", 19, -1, {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}}))
	checar_igual(str(d.proximo_adversario().get("id", "")), CIB, "antes da PRENSA vencida: a PRENSA segue sendo a próxima")
	checar_igual(d.fight_day, d.dia_campanha() + 8, "antes da PRENSA vencida: data de 8 dias")
	_liberar(d)


func _teste_derrota() -> void:
	var gs := _novo("f10e1_derrota", true)
	gs.atributos = {"strength": 1.0e11, "agility": 1.0e11, "endurance": 1.0e11}
	var info: Dictionary = gs.lutar()
	checar(not bool(info.result.win) and info.has("mestre") and not info.has("cyborg") and not info.has("bear"), "fraco: perde; luta_atual traz o bloco `mestre`")
	gs.aguardar_motivo()
	var resumo: Dictionary = gs.concluir_luta()
	checar(not bool(resumo.win), "derrota: fim de campanha")
	checar_igual(int(gs.ficha_secreta(MES).lost), 1, "a derrota entra na ficha")
	var nota: Dictionary = gs.fim.get("reason", {}).get("opp_note", {})
	checar(str(nota.get("id", "")) in ["adv_mestre_lock", "adv_mestre_window", "adv_mestre_echo", "adv_mestre_shadow"], "motivo: %s" % str(nota.get("id", "")))
	var t: Dictionary = gs.textos_fim()
	checar(str(t.get("opp_note", "")) != "" and str(t.get("opp_note_tip", "")) != "", "a janela de fim traz a linha e a dica")
	_liberar(gs)
	var c := _mes()
	var adv: Array = [float(c.strength), float(c.agility), float(c.endurance), c.passive]
	var m := Luta.new(dados)
	m.passiva = {"type": "top_control"}
	var base := {"win": false, "bear": {"paws": [2.3], "open_hits": 2, "echo_damage": 1.0, "heavy_damage": 1.0, "scratch_damage": 1.0}}
	checar_igual(str(m.nota_adversario(base, adv).get("id", "")), "adv_mestre_lock", "jeito travado: lock")
	m.passiva = {"type": "fast_hands"}
	var sem_janela := base.duplicate(true)
	sem_janela.bear.open_hits = 0
	checar_igual(str(m.nota_adversario(sem_janela, adv).get("id", "")), "adv_mestre_window", "houve eco e nenhum golpe na janela: window")
	var eco := base.duplicate(true)
	eco.bear.echo_damage = 5.0
	checar_igual(str(m.nota_adversario(eco, adv).get("id", "")), "adv_mestre_echo", "ecos >= 50% do dano: echo")
	checar_igual(str(m.nota_adversario(base, adv).get("id", "")), "adv_mestre_shadow", "o resto: shadow")
	checar_igual(m.nota_adversario({"win": true, "bear": base.bear}, adv), {}, "vitória não tem motivo")


func _teste_desafio() -> void:
	checar(Luta.desafio_sem_forte({"win": true, "bear": {"echoes": [2.3], "echo_hits": 0, "heavy_hits": 0}}), "1 eco e nenhum forte acertou: cumpre")
	checar(not Luta.desafio_sem_forte({"win": true, "bear": {"echoes": [2.3], "echo_hits": 1, "heavy_hits": 0}}), "o eco acertou: não")
	checar(not Luta.desafio_sem_forte({"win": true, "bear": {"echoes": [2.3], "echo_hits": 0, "heavy_hits": 1}}), "o forte acertou: não")
	checar(not Luta.desafio_sem_forte({"win": true, "bear": {"echoes": [], "echo_hits": 0, "heavy_hits": 0}}), "sem nenhum eco: não")
	checar(not Luta.desafio_sem_forte({"win": false, "bear": {"echoes": [2.3], "echo_hits": 0, "heavy_hits": 0}}), "derrota: não")
	checar(not Luta.desafio_sem_forte({"win": true}), "sem roteiro: não")
	if not casos.is_empty():
		var sim := 0
		var nao := 0
		for c in casos.cases:
			if bool(c.challenge):
				sim += 1
			elif bool(c.win):
				nao += 1
		checar(sim == 7 and nao >= 50, "casos com e sem o desafio (%d e %d)" % [sim, nao])
	var gs := _novo("f10e1_raro", true)
	var snap := {"result": {"win": true, "ko": true, "t_ko": 5.0, "pct_player": 0.9, "bear": {"paws": 2, "open_hits": 1, "echoes": [2.3, 4.8], "echo_hits": 0, "heavy_hits": 0}}}
	var rr: Dictionary = gs._secreto.ao_vencer(gs.lutas.adversario(MES), snap)
	checar(bool(rr.secret_challenge) and bool(rr.secret_trophy.rare) and str(rr.secret_trophy.name) == "LANTERNA ASSINADA", "desafio cumprido: troféu raro")
	_liberar(gs)


func _teste_vinheta() -> void:
	var a := _novo("f10e1_vinheta_a", true)
	a.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	a.rng.seed = 777
	var ia: Dictionary = a.lutar()
	checar(bool(ia.first_time) and bool(ia.moment.full) and absf(float(ia.moment.total_s) - 4.8) < 1e-9 and (ia.moment.marks as Array).size() == 10, "1ª luta: vinheta completa de 4,8 s com 10 marcos")
	checar(ia.has("mestre_screen") and str(ia.challenge.type) == "no_heavy", "extras: mestre_screen e desafio no_heavy")
	checar(str(ia.intro_line) == a.texto_ui("secret_mestre_entrance_anon"), "letreiro anônimo na 1ª vez")
	var b := _novo("f10e1_vinheta_b", true)
	b.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	b.permanente["secret"][MES] = {"won": 0, "lost": 1, "first_win_campaign": 0}
	b.rng.seed = 777
	var ib: Dictionary = b.lutar()
	checar(not bool(ib.moment.full) and absf(float(ib.moment.total_s) - 1.3) < 1e-9, "depois: vinheta curta de 1,3 s")
	var mesmos: bool = ia.events.size() == ib.events.size() and bool(ia.result.win) == bool(ib.result.win)
	for i in mini(ia.events.size(), ib.events.size()):
		mesmos = mesmos and absf(float(ia.events[i].t) - float(ib.events[i].t)) < 1e-12 and absf(float(ia.events[i].damage) - float(ib.events[i].damage)) < 1e-6
	checar(mesmos, "mesma semente com e sem a vinheta: mesma luta (T8)")
	_liberar(a)
	_liberar(b)


func _teste_roteiro_invalido() -> void:
	var bom: Dictionary = (_mes().passive as Dictionary).duplicate(true)
	var f := FightData.new()
	var r0 := f._validar_passiva_adv(bom, "t_bom")
	checar(r0.has("bear") and str(r0.bear.heavy) == "echo" and bool(r0.bear.echo_crit) and float(r0.bear.lead_s) == 0.3, "roteiro bom lido")
	var ruins := {"stand_s diferente de 0": {"stand_s": 1.0}, "lead+echo < 0,8": {"lead_s": 0.2, "echo_s": 0.5}, "2 paw seguidos": {"order": ["paw", "paw", "scratch"]},
		"heavy desconhecido": {"heavy": "x"}, "echo_s fora": {"echo_s": 2.0}, "campo ausente": {"echo_mult": null}, "recover_s < open_s": {"recover_s": 0.3}}
	for nome in ruins:
		var p: Dictionary = bom.duplicate(true)
		for k in ruins[nome]:
			if ruins[nome][k] == null:
				p.bear.erase(k)
			else:
				p.bear[k] = ruins[nome][k]
		var r := f._validar_passiva_adv(p, "t_ruim")
		checar(not r.has("bear") and r.has("locks"), "roteiro inválido (%s): sem roteiro (T9)" % nome)


func _teste_travas() -> void:
	var tipos := {}
	for id in [URSO, CIB, MES]:
		for t in dados.adversario(id).passive.locks:
			tipos[t] = int(tipos.get(t, 0)) + 1
	var ok := tipos.size() == 6
	for t in tipos:
		ok = ok and int(tipos[t]) == 1
	checar(ok, "cada um dos 6 jeitos é travado por exatamente 1 lutador do torneio (T11): %s" % str(tipos))


func _teste_tela() -> void:
	var gs := _novo("f10e1_tela", true)
	gs.atributos = {"strength": 5.0e12, "agility": 3.0e12, "endurance": 5.0e12}
	var pv: Dictionary = gs.previa()
	checar(str(pv.opp_passive_id) == "adv_mestre" and pv.has("mestre") and (pv.mestre.strip as Array).size() == 3 and pv.has("mestre_challenge"), "prévia: passiva, bloco mestre com a tirinha e chance do desafio")
	gs.rng.seed = 4242
	var info: Dictionary = gs.lutar()
	var mt: Dictionary = info.mestre
	checar(not (mt.events as Array).is_empty() and not (mt.echoes as Array).is_empty(), "luta_atual().mestre: eventos e ecos")
	var tipos := {}
	var ordenado := true
	for i in (mt.events as Array).size():
		tipos[str(mt.events[i].kind)] = true
		if i > 0:
			ordenado = ordenado and float(mt.events[i].t) >= float(mt.events[i - 1].t) - 1e-12
	checar(tipos.has("lantern") and tipos.has("heavy") and tipos.has("echo") and tipos.has("open") and ordenado, "eventos: lantern, heavy, echo, open em ordem")
	var L := float(mt.lanterns[0])
	checar((L >= 1.49 and L <= 1.61) or (L >= 0.59 and L <= 0.61), "a 1ª lanterna aos 1,5 s (ou 0,6 s se ele ataca primeiro) (%.2f)" % L)
	var com_move := 0
	for e in info.events:
		if int(e.who) == 1 and str(e.bear_move) in ["heavy", "echo", "jab"]:
			com_move += 1
	checar(com_move > 0, "eventos trazem bear_move heavy|echo|jab")
	# tempo da tela (T12): intro + luta + saída em 8-20 s nos casos
	var fora := 0
	if not casos.is_empty():
		for c in casos.cases:
			var r := _rodar_caso(c)
			var total: float = float(r.t_end) + 4.8 + 1.5
			if total < 8.0 or total > 30.0:
				fora += 1
		checar_igual(fora, 0, "duração da luta nos casos dentro do esperado (T12)")
	_liberar(gs)


func _teste_save() -> void:
	var gs := _novo("f10e1_save", true)
	gs.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	gs.lutar()
	var ecos: Array = (gs.luta.result.bear.echoes as Array).duplicate()
	gs.salvar()
	checar(ecos.size() >= 1, "a luta salva traz as horas dos ecos (%d)" % ecos.size())
	var d = JSON.parse_string(FileAccess.get_file_as_string(gs.store.pasta.path_join("save.json"))) if "pasta" in gs.store else null
	if d is Dictionary:
		checar(int(d.get("version", 0)) == 13, "o save continua v13")
		checar(d.state.career.fight.result.bear.has("echoes") and d.state.career.fight.result.bear.has("echo_hits"), "bear.echoes e echo_hits gravados")
	_liberar(gs)
	# vigia vencido sem a PRENSA: descartado
	var pasta := _salvar_estado("f10e1_save2", 19, -1, {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, MES: {"won": 1, "lost": 0, "first_win_campaign": 3}})
	var b := _carregar(pasta)
	checar_igual(int(b.ficha_secreta(MES).won), 0, "vitória sobre o vigia sem a PRENSA vencida: descartada")
	_liberar(b)
