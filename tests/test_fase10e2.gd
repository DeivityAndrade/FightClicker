extends "res://tests/test_base.gd"
## Fase 10e2 (Torneio secreto: o DONO DO TORNEIO, O COBRADOR e O CREDOR, luta de 2 fases): dados e validação (`heavy: "draw"` e `"soul"`), os 100 casos
## exatos contra tools/sim/fase10e2_sim.py (T1), o sinal que não mente (T2), os 3 anteriores intactos (T3), a escada e o cartaz (T4), a troca (T5), a alma (T6),
## nada sai da luta (T7), a derrota (T8), o desafio `ko_soul` (T9), a vinheta (T10), roteiro inválido (T11), as travas (T12), os textos (T13), o sinal por cima
## do pano (T14) e o save. Tudo em user://test/, nunca o save real. Casos exatos: tests/data/fase10e2_casos.json. Design: docs/fases/fase10e2-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10e2_casos.json"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const DONO := "opp_sec_demonio"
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
		checar(false, "tests/data/fase10e2_casos.json existe")
	_teste_dados()
	_teste_python_exato()  # T1
	_teste_sinal()  # T2
	_teste_antigos()  # T3
	_teste_escada()  # T4
	_teste_troca()  # T5
	_teste_alma()  # T6
	_teste_nada_sai()  # T7
	_teste_derrota()  # T8
	_teste_desafio()  # T9
	_teste_vinheta()  # T10
	_teste_roteiro_invalido()  # T11
	_teste_travas()  # T12
	_teste_textos()  # T13
	_teste_sinal_pano()  # T14
	_teste_save()


func _novo(nome: String, mestre_vencido: bool = false) -> Node:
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
	if mestre_vencido:
		gs.indice_escada = gs.lutas.indice_adversario(DONO)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13},
			MES: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 12, "version": 1}
		gs.escola["milestones"]["secret_cyborg_won"] = {"campaign": 13, "version": 1}
		gs.escola["milestones"]["secret_master_won"] = {"campaign": 13, "version": 1}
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


func _dono() -> Dictionary:
	return dados.adversario(DONO)


func _teste_dados() -> void:
	var m := _dono()
	checar(not m.is_empty(), "o dono entra na escada")
	checar_igual(dados.indice_adversario(DONO), 21, "índice 21 = o dono do torneio")
	checar_igual(dados.adversarios.size(), 22, "a escada tem 22 (22 = escada completa)")
	checar(absf(float(m.strength) - 36.0e12) < 1.0 and absf(float(m.agility) - 5.0e12) < 1.0 and absf(float(m.endurance) - 20.0e12) < 1.0, "fase 2: 36T / 5T / 20T")
	checar(m.has("phase1") and absf(float(m.phase1.strength) - 22.0e12) < 1.0 and absf(float(m.phase1.agility) - 12.0e12) < 1.0 and absf(float(m.phase1.endurance) - 20.0e12) < 1.0, "fase 1: 22T / 12T / 20T")
	checar(int(m.prize_money) == 2000000 and int(m.prize_fame) == 2500 and int(m.prep_days) == 6 and not bool(m.belt), "prêmio $2.000.000, 2.500 de fama, 6 dias")
	var b2: Dictionary = m.passive.bear
	var b1: Dictionary = m.phase1.passive.bear
	checar(str(b2.heavy) == "soul" and b2.order == ["paw", "scratch", "scratch"] and float(b2.stand_s) == 0.8 and float(b2.soul_heal) == 0.12 and int(b2.soul_max) == 2, "fase 2: soul, aviso 0,8 s, alma 12%, no máximo 2")
	checar(str(b1.heavy) == "draw" and float(b1.stand_s) == 1.0 and float(b1.open_s) == 1.8 and float(b1.open_mult) == 1.5 and float(b1.break_recover_s) == 2.2 and b1.break_tactics == ["aggressive"], "fase 1: draw, aviso 1,0 s, janela 1,8 s x1,5, volta em 2,2 s, o Agressivo corta")
	checar(float(m.between.turn_s) == 3.0 and float(m.between.turn_s_short) == 1.0 and bool(m.between.carry_life) and float(m.between.heal) == 0.0, "troca: 3 s / 1 s, a vida passa, sem cura")
	checar(not m.passive.has("locks") and not m.phase1.passive.has("locks"), "o dono não trava nenhum jeito")
	checar(str(m.challenge.type) == "ko_soul" and str(m.trophy.id) == "dono_relicario" and m.has("dono_screen") and m.has("wanted"), "desafio ko_soul, troféu, dono_screen e cartaz lidos")
	var gs := _novo("f10e2_dados")
	for chave in ["secret_dono_name", "secret_dono_name_f2", "secret_dono_nick", "secret_dono_anon", "secret_dono_ficha", "secret_dono_next_line", "secret_dono_entrance",
			"secret_dono_judge_line", "secret_dono_verso_line", "secret_ficha_verso", "opp_passive_adv_dono_name", "opp_passive_adv_dono_line", "fight_dono_draw", "fight_dono_broken",
			"fight_dono_phase2", "fight_dono_soul", "fight_dono_back", "reason_opp_adv_dono_draw", "reason_opp_adv_dono_hunter", "reason_opp_adv_dono_soul", "reason_opp_adv_dono_demon",
			"defeat_phase_1", "defeat_phase_2", "defeat_soul_returned", "secret_dono_ch", "secret_dono_prize_title", "trophy_dono_name", "press_title_dono", "secret_dojo_unlocked",
			"secret_dono_osmar_line", "secret_dono_title", "secret_dono_wanted_title", "secret_dono_wanted_reward", "previa_dono_phase1", "secret_dono_trophy_rare"]:
		checar(gs.texto_ui(chave, "") != "", "texto %s existe" % chave)
	checar(gs.lista_ui("tip_opp_adv_dono").size() >= 1, "dicas do dono")
	checar(gs._secreto.e_dono(gs.lutas.adversario(DONO)) and not gs._secreto.e_mestre(gs.lutas.adversario(DONO)) and not gs._secreto.e_urso(gs.lutas.adversario(DONO)) and gs._secreto.e_urso(gs.lutas.adversario(URSO)), "e_dono separa dos outros")
	checar(gs._secreto.e_ultimo_da_liga(gs.lutas.adversario(DONO)) and not gs._secreto.e_ultimo_da_liga(gs.lutas.adversario(MES)), "o dono é o último da liga; o Vigia deixou de ser")
	_liberar(gs)


# ---------------------------------------------------------------- T1
func _adv_caso() -> Array:
	var f1: Array = [casos.phase1_opp[0], casos.phase1_opp[1], casos.phase1_opp[2], {"id": "adv_dono", "bear": casos.phase1_bear}]
	return [casos.phase2_opp[0], casos.phase2_opp[1], casos.phase2_opp[2], {"id": "adv_dono", "bear": casos.phase2_bear},
		{"phase1": f1, "carry": bool(casos.between.carry_life), "heal": float(casos.between.heal)}]


func _rodar_caso(c: Dictionary) -> Dictionary:
	var m := Luta.new(dados)
	m.passiva = (c.player_passive as Dictionary).duplicate(true)
	var cen := m.preparar(c.player, _adv_caso(), str(c.tactic))
	return m.rodar(cen, null, PackedFloat64Array(c.draws), true)


func _teste_python_exato() -> void:
	if casos.is_empty():
		return
	var iguais := 0
	var primeira := ""
	var desafios := 0
	var cortes := 0
	var almas := 0
	var voltaram := 0
	var fase2 := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var erro := _comparar(r, c)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
		if bool(c.challenge):
			desafios += 1
		cortes += (c.phase1.breaks as Array).size()
		if c.phase2 != null:
			fase2 += 1
			for s in c.phase2.souls:
				almas += 1
				if float(s[3]) >= 0.0:
					voltaram += 1
	checar_igual(iguais, (casos.cases as Array).size(), "GDScript = Python em %d lutas contra o dono, 2 fases (T1)%s" % [(casos.cases as Array).size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual((casos.cases as Array).size(), 100, "100 casos exatos")
	checar_igual(desafios, 5, "5 casos com o desafio cumprido")
	checar_igual(fase2, 73, "73 casos chegam à fase 2")
	checar_igual(cortes, 55, "55 duelos cortados")
	checar_igual(almas, 37, "37 almas")
	checar_igual(voltaram, 29, "29 almas voltaram")


func _comparar_fase(r: Dictionary, c: Dictionary, quem: String) -> String:
	if r.win != c.win or r.ko != c.ko or r.finish != c.finish:
		return "%s: resultado (win/ko/finish)" % quem
	if absf(r.t_ko - c.t_ko) > TOL_T or absf(r.t_end - c.t_end) > TOL_T:
		return "%s: t_ko/t_end" % quem
	if not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
		return "%s: %% de vida" % quem
	if not r.has("bear"):
		return "%s: sem res.bear" % quem
	var b: Dictionary = r.bear
	var mv: Array = b.moves
	var cm: Array = c.bear_moves
	if mv.size() != cm.size():
		return "%s: número de ataques dele %d x %d" % [quem, mv.size(), cm.size()]
	for i in mv.size():
		if absf(float(mv[i][0]) - float(cm[i][0])) > TOL_T or str(mv[i][1]) != str(cm[i][1]):
			return "%s: ataque dele %d (%s x %s)" % [quem, i, str(mv[i]), str(cm[i])]
	var av: Array = b.warnings
	if av.size() != (c.warnings as Array).size():
		return "%s: avisos" % quem
	for i in av.size():
		if absf(float(av[i][0]) - float(c.warnings[i][0])) > TOL_T or absf(float(av[i][1]) - float(c.warnings[i][1])) > TOL_T or str(av[i][2]) != str(c.warnings[i][2]):
			return "%s: aviso %d" % [quem, i]
	var qs: Array = b.breaks
	if qs.size() != (c.breaks as Array).size():
		return "%s: duelos cortados" % quem
	for i in qs.size():
		if absf(float(qs[i]) - float(c.breaks[i])) > TOL_T:
			return "%s: hora do corte" % quem
	var wh: Array = b.windows_hit
	if wh.size() != (c.windows_hit as Array).size():
		return "%s: janelas com golpe seu" % quem
	for i in wh.size():
		if int(wh[i]) != int(c.windows_hit[i]):
			return "%s: janelas com golpe seu (índice)" % quem
	if int(b.draw_hits) != int(c.draw_hits) or int(b.grabs) != int(c.grabs):
		return "%s: saques que acertaram / agarrões" % quem
	var al: Array = b.souls
	if al.size() != (c.souls as Array).size():
		return "%s: almas" % quem
	for i in al.size():
		var x: Array = al[i]
		var y: Array = c.souls[i]
		if absf(float(x[0]) - float(y[0])) > TOL_T or not _aprox(float(x[1]), float(y[1]), 1e-7) or not _aprox(float(x[2]), float(y[2]), 1e-7) or absf(float(x[3]) - float(y[3])) > TOL_T:
			return "%s: alma %d" % [quem, i]
	if int(b.dropped_counters) != int(c.counters_dropped):
		return "%s: contragolpes dele que sumiram" % quem
	var evs := (r.events as Array).filter(func(e: Dictionary) -> bool: return int(e.who) >= 0)
	var py := (c.events as Array).filter(func(e: Array) -> bool: return int(e[1]) >= 0)
	if evs.size() != py.size():
		return "%s: número de eventos %d x %d" % [quem, evs.size(), py.size()]
	for i in evs.size():
		var e: Dictionary = evs[i]
		var p: Array = py[i]
		if absf(e.t - p[0]) > TOL_T or int(e.who) != int(p[1]) or str(e.type) != str(p[2]) or bool(e.counter) != bool(p[3]):
			return "%s: evento %d (tempo/quem/tipo)" % [quem, i]
		if str(e.finish) != str(FIM_PY.get(str(p[6]), "?")):
			return "%s: evento %d (fim)" % [quem, i]
		if e.type != "dodge" and (not _aprox(e.damage, p[4], 1e-7) or not _aprox(e.life_after, p[5], 1e-7)):
			return "%s: dano/vida do evento %d" % [quem, i]
	return ""


func _comparar(r: Dictionary, c: Dictionary) -> String:
	if bool(r.win) != bool(c.win) or int(r.phase_end) != int(c.phase_end):
		return "luta inteira (win/phase_end)"
	if absf(float(r.life_start_2) - float(c.life_start_2)) > 1.0e-9:
		return "vida com que a fase 2 começa"
	if not _aprox(r.pct_player, c.pct_player, 1e-9):
		return "% de vida final"
	if int(r.draws_used) > (c.draws as Array).size():
		return "sorteios consumidos"
	var erro := _comparar_fase(r.phases[0], c.phase1, "fase 1")
	if erro != "":
		return erro
	if c.phase2 != null:
		if (r.phases as Array).size() != 2:
			return "faltou a fase 2"
		erro = _comparar_fase(r.phases[1], c.phase2, "fase 2")
		if erro != "":
			return erro
	elif (r.phases as Array).size() != 1:
		return "sobrou a fase 2"
	if Luta.desafio_ko_alma(r, float(casos.phase2_bear.open_s)) != bool(c.challenge):
		return "desafio raro"
	var m := Luta.new(dados)
	m.passiva = (c.player_passive as Dictionary).duplicate(true)
	var nota := m.nota_adversario(r, _adv_caso())
	var motivo := str(nota.get("id", "")).trim_prefix("adv_dono_")
	if motivo != str(c.defeat_reason):
		return "motivo da derrota %s x %s" % [motivo, str(c.defeat_reason)]
	return ""


# ---------------------------------------------------------------- T2
func _teste_sinal() -> void:
	if casos.is_empty():
		return
	var z1 := RoteiroUrso._faixas(casos.phase1_bear.quiet, dados.combate)
	var z2 := RoteiroUrso._faixas(casos.phase2_bear.quiet, dados.combate)
	var ruim := {"aviso_curto": 0, "corte_sem_golpe_forte": 0, "aviso_no_letreiro": 0, "agarrao_apos_teto": 0, "saque_sem_aviso": 0, "sem_sinal": 0}
	var tats := {}
	for t in dados.taticas:
		tats[str(t.id)] = true
	for c in casos.cases:
		var r := _rodar_caso(c)
		for i in (r.phases as Array).size():
			var b: Dictionary = r.phases[i].bear
			var zonas := z1 if i == 0 else z2
			var stand := float((casos.phase1_bear if i == 0 else casos.phase2_bear).stand_s)
			var visto := false
			for w in b.warnings:
				visto = true
				if float(w[1]) - float(w[0]) < 0.8 - 1.0e-9:
					ruim.aviso_curto += 1
				if absf(float(w[1]) - float(w[0]) - stand) > 1.0e-6:
					ruim.aviso_curto += 1
			for S in b.warning_starts:
				for f in zonas:
					if float(f[0]) + 1.0e-6 < float(S) and float(S) < float(f[1]) - 1.0e-6:
						ruim.aviso_no_letreiro += 1
			if i == 0:
				for w in b.warnings:
					if str(w[2]) == "broken":
						var achou := false
						for q in b.breaks:
							if float(q) >= float(w[0]) - 1.0e-9 and float(q) <= float(w[1]) + 1.0e-9:
								achou = true
						if not achou:
							ruim.corte_sem_golpe_forte += 1
				if (b.moves as Array).size() >= 1 and not visto and float(r.phases[i].t_end) > 3.0:
					ruim.sem_sinal += 1
			else:
				var n := 0
				for m in b.moves:
					if str(m[1]) == "paw":
						n += 1
				if n > int(casos.phase2_bear.soul_max) + 3:
					ruim.agarrao_apos_teto += 1
				if (b.souls as Array).size() > int(casos.phase2_bear.soul_max):
					ruim.agarrao_apos_teto += 1
			for m in b.moves:
				if not (str(m[1]) in ["paw", "scratch", "broken", "lost"]):
					ruim.saque_sem_aviso += 1  # nenhum move de pistola: a pistola nunca dispara
	for k in ruim:
		checar_igual(int(ruim[k]), 0, "o sinal não mente: %s (T2)" % k)
	# quem tem golpe forte seu no aviso: só o Agressivo (qualquer golpe), ou crítico / contragolpe
	var cortes_ok := 0
	var cortes := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var b: Dictionary = r.phases[0].bear
		for q in b.breaks:
			cortes += 1
			for e in r.phases[0].events:
				if absf(float(e.t) - float(q)) < 1.0e-9 and int(e.who) == 0 and (str(e.type) == "crit" or bool(e.counter) or str(c.tactic) == "aggressive"):
					cortes_ok += 1
	checar_igual(cortes_ok, cortes, "todo duelo cortado foi por golpe forte seu (crítico, contragolpe ou Agressivo)")


# ---------------------------------------------------------------- T3
func _teste_antigos() -> void:
	for arq in ["res://tests/data/fase10d1_casos.json", "res://tests/data/fase10d2_casos.json", "res://tests/data/fase10e1_casos.json"]:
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
	var gs := _novo("f10e2_escada")
	gs.indice_escada = gs.lutas.indice_adversario(MES)
	gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13}}
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	_forte(gs)
	gs.lutar()
	var hoje: int = gs.dia_campanha()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win), "vence O VIGIA")
	checar_igual(gs.indice_escada, 21, "vencer o Vigia leva ao índice 21")
	checar_igual(str(gs.proximo_adversario().id), DONO, "o próximo é o dono do torneio")
	checar_igual(gs.fight_day, hoje + 6, "a data é hoje + 6 dias")
	checar(str(r.get("secret_next_line", "")) == "PROCURA-SE. DIA %d" % gs.fight_day, "janela do Vigia: 'PROCURA-SE. DIA n' (%s)" % str(r.get("secret_next_line", "")))
	checar(str(r.get("secret_next_name", "")) == "O ORGANIZADOR", "nome anônimo do próximo: O ORGANIZADOR")
	checar(not r.has("secret_close_line"), "o fecho do Vigia some (o dono é o último da liga)")
	checar(r.has("secret_wanted") and str(r.secret_wanted.title) == "PROCURA-SE" and int(r.secret_wanted.day) == gs.fight_day and str(r.secret_wanted.reward) != "", "a janela do Vigia traz o cartaz PROCURA-SE (título, recompensa, dia)")
	checar_igual(gs.estado_escada(), "fight", "a escada continua")
	var cz: Dictionary = gs.cartaz_dono()
	checar(bool(cz.visible) and not bool(cz.paid) and str(cz.name) == "O ORGANIZADOR", "cartaz derivado: visível, ainda não pago")
	var vs: Dictionary = gs.verso_da_ficha()
	checar(bool(vs.visible) and str(vs.text) == "EM CASO DE DERROTA, A ALMA FICA COM A ORGANIZAÇÃO.", "o verso da ficha existe depois do Vigia vencido")
	checar(not gs.dojo_liberado() and not gs.marco("secret_owner_won"), "o dojo ainda não foi liberado")
	# vencer o dono
	_forte(gs)
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(bool(r2.win) and bool(r2.get("secret_won", false)), "vence o dono do torneio")
	checar_igual(gs.indice_escada, 22, "vencer o dono leva ao índice 22")
	checar_igual(gs.estado_escada(), "end", "CAMPANHA COMPLETA")
	checar(str(r2.get("secret_title", "")) == "RECOMPENSA: PAGA", "1ª vitória: o título RECOMPENSA: PAGA (%s)" % str(r2.get("secret_title", "")))
	checar(str(r2.get("secret_dojo_line", "")) == "DOJO NO FIM DA REALIDADE LIBERADO", "1ª vitória: o aviso do dojo")
	checar(str(r2.get("secret_osmar_line", "")) != "", "1ª vitória: a fala do Osmar")
	checar(not r2.has("secret_close_line") and not r2.has("secret_next_line") and not r2.has("bear_partner") and not r2.has("secret_wanted"), "sem fecho, sem próximo, sem parceiro")
	checar(gs.marco("secret_owner_won") and gs.dojo_liberado(), "marco secret_owner_won; dojo liberado (só o aviso)")
	checar(absf(float(r2.money) - 2000000.0 * (1.0 + gs._arvore._b("money_bonus"))) < 1.0 and int(r2.fame) == 2500, "prêmio $2.000.000 e 2.500")
	checar(str(r2.secret_trophy.id) == "dono_relicario" and str(r2.get("secret_menu_mark", "")) == "UM RELICÁRIO NA PRATELEIRA", "troféu e marca do menu")
	var t: Dictionary = gs.trofeus_secretos()
	checar((t.items as Array).size() == 4 and str(t.items[3].id) == "dono_relicario" and bool(t.items[3].common), "4 troféus; o 4º é o relicário")
	checar(bool(gs.cartaz_dono().paid) and str(gs.cartaz_dono().stamp) == "RECOMPENSA: PAGA", "cartaz com o carimbo RECOMPENSA: PAGA")
	# 2ª vitória: sem título nem aviso
	gs.indice_escada = gs.lutas.indice_adversario(DONO)
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	_forte(gs)
	gs.lutar()
	var r3: Dictionary = gs.concluir_luta()
	checar(not bool(r3.secret_first_win) and not r3.has("secret_title") and not r3.has("secret_dojo_line") and not r3.has("secret_osmar_line"), "2ª vitória: sem título, sem aviso do dojo, sem fala")
	_liberar(gs)


## Uma luta com o dono em que você passa da fase 1 (força `f`); devolve {gs, info} (sem concluir).
func _luta_dono(nome: String, f: float, semente: int, vencido_antes: bool = false) -> Dictionary:
	var gs := _novo(nome, true)
	if vencido_antes:
		gs.permanente["secret"][DONO] = {"won": 0, "lost": 1, "first_win_campaign": 0}
	gs.atributos = {"strength": f, "agility": f, "endurance": f}
	gs.rng.seed = semente
	return {"gs": gs, "info": gs.lutar()}


func _teste_troca() -> void:
	var a := _luta_dono("f10e2_troca_a", 3.0e13, 1)
	var ia: Dictionary = a.info
	checar(ia.has("dono") and ia.has("phase_infos") and (ia.phase_infos as Array).size() == 2 and int(ia.dono.phase_end) == 2, "luta forte: passa da fase 1 e luta a fase 2 (phase_infos de 2)")
	var turn: Dictionary = ia.dono.turn
	checar(absf(float(turn.seconds) - 3.0) < 1e-9 and not bool(turn.short) and bool(turn.skippable), "1ª troca: 3,0 s, pulável")
	checar(float(turn.seconds) <= 3.0 + 1e-9, "a troca dura <= 3,0 s na 1ª vez (T5)")
	checar(str(turn.pistol_sprite) == "opp_sec_demonio_pistola" and absf(float(turn.pistol_melt_at_s) - 0.5) < 1e-9 and str(turn.banner) == "fight_dono_phase2", "a troca traz a pistola (derrete aos 0,5 s) e o letreiro da fase 2")
	checar(absf(float(turn.banner_at_s) - 2.25) < 1e-9, "letreiro da fase 2 aos 2,25 s")
	var p1: Dictionary = ia.phase_infos[0].result
	checar(absf(float(ia.life_start_2) - float(p1.pct_player)) < 1e-9, "a vida do jogador na fase 2 começa em pct_player da fase 1 (%.4f)" % float(ia.life_start_2))
	checar(str(ia.dono.names[0]) == "O COBRADOR" and str(ia.dono.names[1]) == "O CREDOR" and str(ia.dono.name_f2) == "O CREDOR", "nomes: O COBRADOR na fase 1, O CREDOR na fase 2")
	var t1: float = float(p1.t_ko) if bool(p1.ko) else float(p1.t_end)
	var esperado := float(dados.combate.intro_seconds) + float(dados.combate.outro_seconds) + t1 + float(turn.seconds) + float(ia.phase_infos[1].result.t_end)
	checar(absf(float(ia.screen_seconds) - esperado) < 1e-6, "screen_seconds = intro + fase 1 + troca + fase 2 + saída")
	var kinds := {}
	for e in ia.dono.events:
		kinds[str(e.kind)] = true
	checar(kinds.has("turn") and kinds.has("draw_warn") and kinds.has("soul_warn"), "eventos: aviso do saque, troca e aviso do agarrão")
	# depois da 1ª vez: 1,0 s
	var b := _luta_dono("f10e2_troca_b", 3.0e13, 1, true)
	checar(absf(float(b.info.dono.turn.seconds) - 1.0) < 1e-9 and bool(b.info.dono.turn.short), "depois da 1ª vez: troca de 1,0 s")
	checar(bool(ia.result.win) == bool(b.info.result.win) and absf(float(ia.result.t_end) - float(b.info.result.t_end)) < 1e-9 and int(ia.dono.phase_end) == int(b.info.dono.phase_end), "mesma semente, troca longa ou curta: mesmo resultado")
	# o fim da fase 1 no letreiro de um round: o letreiro não aparece
	var gs: Node = a.gs
	var op: Dictionary = gs.lutas.adversario(DONO)
	var rl: float = dados.combate.round_length
	checar(bool(gs._secreto.info_troca(op, rl + 0.3, true, 1.0).suppress_round_sign), "fim da fase 1 em R + 0,3 s: o letreiro do round não aparece")
	checar(not bool(gs._secreto.info_troca(op, rl - 0.5, true, 1.0).suppress_round_sign) and not bool(gs._secreto.info_troca(op, rl + 1.3, true, 1.0).suppress_round_sign), "fora da faixa do letreiro: aparece como sempre")
	# perder na fase 1: sem troca
	var f := _luta_dono("f10e2_troca_c", 2.0e12, 99)
	checar(not bool(f.info.result.win) and int(f.info.dono.phase_end) == 1 and (f.info.dono.turn as Dictionary).is_empty() and (f.info.phase_infos as Array).size() == 1, "caiu na fase 1: não há troca nem fase 2")
	for x in [a, b, f]:
		_liberar(x.gs)


func _teste_alma() -> void:
	# o motor puro: a alma sai, a barra dele sobe e a alma volta no 1º golpe da janela (T6)
	var bear: Dictionary = (_dono().passive.bear as Dictionary).duplicate(true)
	var c := dados.combate
	var u := RoteiroUrso.new(bear, c)
	var prox := [0.0, 0.0]
	u.ataque(0.9, prox, 1.8, true, 0.0)  # o 1º ataque só abre o aviso
	prox[1] = 2.6
	u.ataque(2.6, prox, 1.8, true, 0.0)  # o agarrão
	checar_igual(str(u.cur), "paw", "o agarrão sai com ele livre desde o aviso")
	var vmax := [1000.0, 1000.0]
	var vida := [700.0, 950.0]
	u.acerto(1, 2.6, 120.0, false, false, "aggressive", vida, vmax)
	checar(absf(float(vida[1]) - 1000.0) < 1e-9, "a barra dele sobe só o que falta (950 -> 1000; teto: cheia)")
	checar_igual(u.almas.size(), 1, "uma alma guardada")
	checar(absf(float(u.almas[0].heal) - 50.0) < 1e-9, "a cura gravada é a que ele ganhou de fato (50)")
	u.numeros(0, 3.0, [100.0, 0.1, 0.1], [{"dodge_mult": 1.0}, {}], prox, true, 0.0)
	checar_igual(str(u.postura), "open", "um golpe seu dentro de 1 s do agarrão cai na janela")
	vida[0] = 580.0  # (700 - 120)
	u.acerto(0, 3.0, 100.0, false, false, "aggressive", vida, vmax)
	checar(absf(float(vida[0]) - 700.0) < 1e-9, "a alma volta: a sua vida sobe exatamente o que o agarrão tirou (580 + 120)")
	checar(absf(float(vida[1]) - 950.0) < 1e-9, "e a dele desce exatamente o que subiu (1000 - 50)")
	checar(float(u.almas[0].back) == 3.0, "a hora da volta fica gravada")
	u.numeros(0, 3.4, [100.0, 0.1, 0.1], [{"dodge_mult": 1.0}, {}], prox, true, 0.0)
	var v0: float = vida[0]
	u.acerto(0, 3.4, 100.0, false, false, "aggressive", vida, vmax)
	checar(absf(float(vida[0]) - v0) < 1e-9, "a alma volta uma vez só")
	# janela que fecha sem golpe: a alma fica
	var u2 := RoteiroUrso.new(bear, c)
	u2.ataque(0.9, prox, 1.8, true, 0.0)
	prox[1] = 2.6
	u2.ataque(2.6, prox, 1.8, true, 0.0)
	var vida2 := [700.0, 500.0]
	u2.acerto(1, 2.6, 120.0, false, false, "aggressive", vida2, vmax)
	u2.numeros(0, 3.7, [100.0, 0.1, 0.1], [{"dodge_mult": 1.0}, {}], prox, true, 0.0)
	checar_igual(str(u2.postura), "guard", "depois de 1 s não é mais janela")
	u2.acerto(0, 3.7, 100.0, false, false, "aggressive", vida2, vmax)
	checar(float(u2.almas[0].back) < 0.0 and absf(float(vida2[0]) - 700.0) < 1e-9 and absf(float(vida2[1]) - 620.0) < 1e-9, "sem golpe na janela ele fica com a alma (a sua vida não volta, a dele fica 620)")
	# o teto: no máximo 2 almas por luta
	var u3 := RoteiroUrso.new(bear, c)
	u3.ataque(0.9, prox, 1.8, true, 0.0)
	var vida3 := [900.0, 100.0]
	var t := 2.6
	var grabs := 0
	for i in 8:
		prox[1] = t
		u3.ataque(t, prox, 1.8, true, 0.0)
		if u3.cur == "paw":
			grabs += 1
			u3.acerto(1, t, 10.0, false, false, "aggressive", vida3, vmax)
		t += 4.0
	checar(u3.almas.size() == 2 and grabs == 2, "no máximo 2 almas por luta (depois, só diretos): %d agarrões" % grabs)
	# nos 100 casos: toda alma tem a cura certa e a volta cai dentro da janela
	var ruim := 0
	if not casos.is_empty():
		for cs in casos.cases:
			if cs.phase2 == null:
				continue
			for al in cs.phase2.souls:
				var heal := float(al[2])
				var vm: float = float(cs.phase2.vmax[1])
				if heal < -1e-9 or heal > 0.12 * vm + 1e-3:
					ruim += 1
				if float(al[3]) >= 0.0 and not (float(al[3]) > float(al[0]) and float(al[3]) <= float(al[0]) + 1.0 + 1e-9):
					ruim += 1
	checar_igual(ruim, 0, "nos casos: cura <= 12% da vida dele e volta dentro de 1 s do agarrão")


func _teste_nada_sai() -> void:
	var a := _luta_dono("f10e2_nada_a", 3.0e13, 1)
	var gs: Node = a.gs
	var antes: Dictionary = (gs.atributos as Dictionary).duplicate()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win), "a luta forte vence")
	var json := JSON.stringify(gs.para_save())
	checar(not ("souls" in json) and not ("phase_end" in json) and not ("soul_" in json), "nada da alma nem da fase fica no save depois da luta (T7)")
	checar(gs.atributos == antes and gs.luta.is_empty(), "os atributos não mudam com a alma; a luta pendente some")
	_liberar(gs)
	var b := _luta_dono("f10e2_nada_b", 2.0e12, 99)
	var gb: Node = b.gs
	var rb: Dictionary = gb.concluir_luta()
	checar(not bool(rb.win), "o fraco perde")
	var jb := JSON.stringify(gb.para_save())
	checar(not ("souls" in jb), "na derrota também não sobra nada da alma no save")
	_liberar(gb)


func _luta_perdida_na_fase2() -> Dictionary:
	# varre sementes com a força que passa da fase 1 e cai na 2
	for f in [2.0e13, 1.8e13, 2.2e13, 1.5e13]:
		for s in range(1, 40):
			var gs := _novo("f10e2_varre", true)
			gs.atributos = {"strength": f, "agility": f, "endurance": f}
			gs.rng.seed = s
			var info: Dictionary = gs.lutar()
			if not bool(info.result.win) and int(info.dono.phase_end) == 2:
				return {"gs": gs, "info": info}
			_liberar(gs)
	return {}


func _teste_derrota() -> void:
	var a := _luta_dono("f10e2_derrota_a", 2.0e12, 99)
	var gs: Node = a.gs
	var info: Dictionary = a.info
	checar(not bool(info.result.win) and info.has("dono") and not info.has("mestre") and not info.has("bear") and int(info.dono.defeat_phase) == 1, "fraco: perde na 1ª fase; luta_atual traz o bloco `dono`")
	gs.aguardar_motivo()
	var resumo: Dictionary = gs.concluir_luta()
	checar(not bool(resumo.win), "derrota: fim de campanha")
	checar_igual(int(gs.ficha_secreta(DONO).lost), 1, "a derrota entra na ficha")
	var nota: Dictionary = gs.fim.get("reason", {}).get("opp_note", {})
	checar(str(nota.get("id", "")) in ["adv_dono_draw", "adv_dono_hunter"], "motivo da fase 1: %s" % str(nota.get("id", "")))
	checar_igual(int(gs.fim.get("reason", {}).get("defeat_phase", 0)), 1, "o motivo guarda a fase em que caiu")
	var t: Dictionary = gs.textos_fim()
	checar(str(t.get("opp_note", "")) != "" and str(t.get("opp_note_tip", "")) != "" and str(t.get("defeat_phase_text", "")) == "CAIU NA 1ª FASE" and str(t.get("defeat_soul_text", "x")) == "", "a janela de fim: a linha, a dica e 'CAIU NA 1ª FASE'")
	_liberar(gs)
	# caiu na fase 2
	var v := _luta_perdida_na_fase2()
	if v.is_empty():
		checar(false, "achou uma luta que passa da fase 1 e perde na fase 2")
	else:
		var g2: Node = v.gs
		var i2: Dictionary = v.info
		checar(not bool(i2.result.win) and int(i2.dono.phase_end) == 2 and int(i2.dono.defeat_phase) == 2 and str(i2.dono.soul_returned_line) == "ALMA DEVOLVIDA: REGULAMENTO", "caiu na 2ª fase: 'ALMA DEVOLVIDA: REGULAMENTO'")
		g2.aguardar_motivo()
		g2.concluir_luta()
		var n2: Dictionary = g2.fim.get("reason", {}).get("opp_note", {})
		checar(str(n2.get("id", "")) in ["adv_dono_soul", "adv_dono_demon"], "motivo da fase 2: %s" % str(n2.get("id", "")))
		var t2: Dictionary = g2.textos_fim()
		checar(str(t2.get("defeat_phase_text", "")) == "CAIU NA 2ª FASE" and str(t2.get("defeat_soul_text", "")) == "ALMA DEVOLVIDA: REGULAMENTO", "a janela de fim: 'CAIU NA 2ª FASE' + alma devolvida")
		_liberar(g2)
	# o motor: os 4 motivos
	var m := Luta.new(dados)
	var adv: Array = [36.0e12, 5.0e12, 20.0e12, _dono().passive]
	var f1 := {"win": false, "bear": {"draw": true, "draw_hits": 2, "draw_damage": 50.0, "damage_taken": 100.0, "souls": []}}
	checar_igual(str(m.nota_adversario(f1, adv).get("id", "")), "adv_dono_draw", "fase 1, saques >= 40% do dano: draw")
	f1.bear.draw_damage = 10.0
	checar_igual(str(m.nota_adversario(f1, adv).get("id", "")), "adv_dono_hunter", "fase 1, o resto: hunter")
	var f2 := {"win": false, "bear": {"draw": false, "souls": [[2.0, 10.0, 5.0, -1.0]]}}
	checar_igual(str(m.nota_adversario(f2, adv).get("id", "")), "adv_dono_soul", "fase 2, alma guardada: soul")
	f2.bear.souls = [[2.0, 10.0, 5.0, 2.4]]
	checar_igual(str(m.nota_adversario(f2, adv).get("id", "")), "adv_dono_demon", "fase 2, o resto: demon")
	checar_igual(m.nota_adversario({"win": true, "bear": f2.bear}, adv), {}, "vitória não tem motivo")


func _teste_desafio() -> void:
	var b := {"win": true, "ko": true, "t_ko": 5.0, "bear": {"souls": [[4.3, 10.0, 5.0, -1.0]]}}
	checar(Luta.desafio_ko_alma(b, 1.0), "K.O. 0,7 s depois do agarrão (dentro de 1 s): cumpre")
	b.t_ko = 5.4
	checar(not Luta.desafio_ko_alma(b, 1.0), "K.O. 1,1 s depois: não")
	b.t_ko = 4.3
	checar(not Luta.desafio_ko_alma(b, 1.0), "K.O. no mesmo instante do agarrão (antes da janela): não")
	b.t_ko = 5.4
	b.bear.souls = [[4.3, 10.0, 5.0, -1.0], [5.0, 10.0, 5.0, -1.0]]
	checar(Luta.desafio_ko_alma(b, 1.0), "vale qualquer das almas da luta")
	checar(not Luta.desafio_ko_alma({"win": false, "ko": true, "t_ko": 4.5, "bear": {"souls": [[4.3, 1.0, 1.0, -1.0]]}}, 1.0), "derrota: não")
	checar(not Luta.desafio_ko_alma({"win": true, "ko": false, "t_ko": -1.0, "bear": {"souls": [[4.3, 1.0, 1.0, -1.0]]}}, 1.0), "vitória por pontos: não")
	checar(not Luta.desafio_ko_alma({"win": true, "ko": true, "t_ko": 4.5}, 1.0), "sem roteiro: não")
	if not casos.is_empty():
		var sim := 0
		for c in casos.cases:
			if bool(c.challenge):
				sim += 1
		checar_igual(sim, 5, "os casos marcados com o desafio são exatamente os 5")
	var gs := _novo("f10e2_raro", true)
	var snap := {"result": {"win": true, "ko": true, "t_ko": 5.0, "pct_player": 0.9, "bear": {"paw_hits": 0, "paws": 3, "open_hits": 1, "souls": [[4.3, 10.0, 5.0, -1.0]]}}}
	var rr: Dictionary = gs._secreto.ao_vencer(gs.lutas.adversario(DONO), snap)
	checar(bool(rr.secret_challenge) and bool(rr.secret_trophy.rare) and str(rr.secret_trophy.name) == "RELICÁRIO ACESO" and str(rr.secret_trophy.sprite) == "trophy_dono_rare", "desafio cumprido: troféu raro (relicário aceso)")
	_liberar(gs)


func _teste_vinheta() -> void:
	var a := _novo("f10e2_vinheta_a", true)
	a.atributos = {"strength": 4.0e13, "agility": 3.0e13, "endurance": 4.0e13}
	a.rng.seed = 777
	var ia: Dictionary = a.lutar()
	checar(bool(ia.first_time) and bool(ia.moment.full) and absf(float(ia.moment.total_s) - 4.8) < 1e-9 and (ia.moment.marks as Array).size() == 7, "1ª luta: vinheta completa de 4,8 s com 7 marcos")
	checar(ia.has("dono_screen") and str(ia.challenge.type) == "ko_soul" and str(ia.verso_line) != "", "extras: dono_screen, desafio ko_soul e a fala do verso")
	checar(str(ia.intro_line) == a.texto_ui("secret_dono_entrance_anon"), "letreiro anônimo na 1ª vez")
	var b := _novo("f10e2_vinheta_b", true)
	b.atributos = {"strength": 4.0e13, "agility": 3.0e13, "endurance": 4.0e13}
	b.permanente["secret"][DONO] = {"won": 0, "lost": 1, "first_win_campaign": 0}
	b.rng.seed = 777
	var ib: Dictionary = b.lutar()
	checar(not bool(ib.moment.full) and absf(float(ib.moment.total_s) - 1.3) < 1e-9, "depois: vinheta curta de 1,3 s")
	var mesmos: bool = ia.events.size() == ib.events.size() and bool(ia.result.win) == bool(ib.result.win)
	for i in mini(ia.events.size(), ib.events.size()):
		mesmos = mesmos and absf(float(ia.events[i].t) - float(ib.events[i].t)) < 1e-12 and absf(float(ia.events[i].damage) - float(ib.events[i].damage)) < 1e-6
	checar(mesmos, "mesma semente com e sem a vinheta: mesma luta (T10)")
	_liberar(a)
	_liberar(b)


func _teste_roteiro_invalido() -> void:
	var bom: Dictionary = (_dono().passive as Dictionary).duplicate(true)
	var bom1: Dictionary = (_dono().phase1.passive as Dictionary).duplicate(true)
	var f := dados
	var r0 := f._validar_passiva_adv(bom, "t_bom")
	checar(r0.has("bear") and str(r0.bear.heavy) == "soul" and int(r0.bear.soul_max) == 2 and float(r0.bear.soul_heal) == 0.12, "roteiro da fase 2 lido")
	var r1 := f._validar_passiva_adv(bom1, "t_bom1")
	checar(r1.has("bear") and str(r1.bear.heavy) == "draw" and r1.bear.break_tactics == ["aggressive"] and float(r1.bear.break_recover_s) == 2.2, "roteiro da fase 1 lido")
	var ruins2 := {"stand_s < 0,8": {"stand_s": 0.7}, "soul_max 0": {"soul_max": 0}, "soul_max 4": {"soul_max": 4}, "soul_max 1,5": {"soul_max": 1.5}, "soul_heal 0,5": {"soul_heal": 0.5},
		"recover_s < open_s": {"recover_s": 0.5}, "open_s fora": {"open_s": 2.5}, "sem paw": {"order": ["scratch"]}, "soul_heal ausente": {"soul_heal": null}}
	for nome in ruins2:
		var p: Dictionary = bom.duplicate(true)
		for k in ruins2[nome]:
			if ruins2[nome][k] == null:
				p.bear.erase(k)
			else:
				p.bear[k] = ruins2[nome][k]
		checar(not f._validar_passiva_adv(p, "t_ruim").has("bear"), "fase 2 inválida (%s): sem roteiro (T11)" % nome)
	var ruins1 := {"stand_s < 0,8": {"stand_s": 0.5}, "break_recover_s < open_s": {"break_recover_s": 1.0}, "break_recover_s < stand_s": {"open_s": 0.5, "break_recover_s": 0.9},
		"tática desconhecida": {"break_tactics": ["xx"]}, "break_recover_s ausente": {"break_recover_s": null}}
	for nome in ruins1:
		var p: Dictionary = bom1.duplicate(true)
		for k in ruins1[nome]:
			if ruins1[nome][k] == null:
				p.bear.erase(k)
			else:
				p.bear[k] = ruins1[nome][k]
		checar(not f._validar_passiva_adv(p, "t_ruim1").has("bear"), "fase 1 inválida (%s): sem roteiro (T11)" % nome)
	# phase1 inválida: o dono luta só a fase 2, com aviso
	var item: Dictionary = {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12, "phase1": {"strength": 0.0, "agility": 1, "endurance": 1, "passive": bom1}}
	var a := {}
	f._campos_dono(a, item, "t_dono")
	checar(not a.has("phase1"), "phase1 com força 0: descartada (o dono luta só a fase 2)")
	item.phase1 = {"strength": 1.0e12, "agility": 1.0e12, "endurance": 1.0e12, "passive": bom1}
	var a2 := {}
	f._campos_dono(a2, item, "t_dono")
	checar(a2.has("phase1") and a2.has("between") and float(a2.between.turn_s) <= 3.0 and float(a2.between.turn_s_short) <= 1.0, "phase1 válida: lida, com a troca (<= 3 s e <= 1 s)")


func _teste_travas() -> void:
	var tipos := {}
	for id in [URSO, CIB, MES]:
		for t in dados.adversario(id).passive.locks:
			tipos[t] = int(tipos.get(t, 0)) + 1
	var ok := tipos.size() == 6
	for t in tipos:
		ok = ok and int(tipos[t]) == 1
	checar(ok, "cada um dos 6 jeitos é travado por exatamente 1 lutador do torneio (T12): %s" % str(tipos))
	var m := _dono()
	checar(not m.passive.has("locks") and not m.phase1.passive.has("locks") and not m.passive.has("read"), "o dono não trava nenhum jeito: plano B nunca abre contra ele")


func _teste_textos() -> void:
	var gs := _novo("f10e2_textos")
	var proibidas := ["tiro", "bala", "cartucho", "mira", "munição", "municao", "o primeiro", "sangue", "grito", "john"]
	var ids := ["secret_dono_name", "secret_dono_name_f2", "secret_dono_nick", "secret_dono_anon", "secret_dono_ficha", "secret_dono_entrance", "secret_dono_entrance_anon",
		"secret_dono_next_line", "secret_dono_wanted_title", "secret_dono_wanted_reward", "secret_ficha_verso", "secret_dono_judge_line", "secret_dono_verso_line", "opp_dono_fight_line",
		"opp_passive_adv_dono_name", "opp_passive_adv_dono_line", "previa_dono_strip_1", "previa_dono_strip_2", "previa_dono_strip_3", "previa_dono_strip_4", "previa_dono_phase1",
		"fight_dono_draw", "fight_dono_broken", "fight_dono_phase2", "fight_dono_soul", "fight_dono_back", "reason_opp_adv_dono_draw", "reason_opp_adv_dono_hunter",
		"reason_opp_adv_dono_soul", "reason_opp_adv_dono_demon", "defeat_phase_1", "defeat_phase_2", "defeat_soul_returned", "secret_dono_ch", "secret_dono_ch_tip", "secret_dono_rap",
		"secret_dono_headline", "secret_dono_witness", "secret_dono_clipping", "trophy_dono_name", "trophy_dono_rare_name", "secret_dono_prize_title", "secret_dono_prize_line",
		"secret_dono_title", "secret_dojo_unlocked", "secret_dono_osmar_line", "press_title_dono", "secret_dono_menu_mark"]
	var achadas := 0
	for id in ids:
		var tl: String = " " + gs.texto_ui(str(id), "").to_lower().replace("\n", " ").replace(".", " ").replace(",", " ").replace(":", " ").replace("-", " ") + " "
		for p in proibidas:
			if (" " + p + " ") in tl:
				achadas += 1
				print("  proibida '%s' em %s" % [p, id])
	checar_igual(achadas, 0, "nenhuma palavra proibida (tiro, bala, cartucho, mira, munição, o primeiro, sangue, grito, John) nos textos novos (T13)")
	var cd := 0
	for d in gs.lista_ui("tip_opp_adv_dono"):
		var tl: String = " " + str(d).to_lower().replace("\n", " ").replace(".", " ").replace(",", " ") + " "
		for p in proibidas:
			if (" " + p + " ") in tl:
				cd += 1
	checar_igual(cd, 0, "nem nas dicas")
	var dojo := 0
	var txt = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_texts.json"))
	for k in txt:
		if "dojo" in str(k).to_lower():
			dojo += 1
	checar(dojo >= 1 and txt.has("secret_dojo_unlocked"), "o aviso `secret_dojo_unlocked` segue nos textos (os textos do dojo em si chegaram na 10f1)")
	_liberar(gs)


func _teste_sinal_pano() -> void:
	# o dado: todo chefe com sinal tem a regra `signal_over_sheet` {anchor, glow, sound} (R1)
	var mes := dados.adversario(MES)
	var s_m: Dictionary = mes.mestre_screen.get("signal_over_sheet", {})
	checar(str(s_m.get("anchor", "")) == "lantern" and str(s_m.get("glow", "")) == "fx_signal_lantern" and str(s_m.get("sound", "")) == "mestre_lantern_on" and bool(mes.mestre_screen.lantern_through_sheet), "Vigia: signal_over_sheet (a lanterna) e o campo antigo aceito como sinônimo")
	var dn := _dono()
	var s1: Dictionary = dn.dono_screen.signal_over_sheet.phase1
	var s2: Dictionary = dn.dono_screen.signal_over_sheet.phase2
	checar(str(s1.anchor) == "hand_front" and str(s1.glow) == "fx_signal_holster" and str(s1.sound) == "dono_spur", "dono, fase 1: mão no coldre por cima do pano")
	checar(str(s2.anchor) == "hand_front" and str(s2.glow) == "fx_signal_ember" and str(s2.sound) == "dono_soul_warn", "dono, fase 2: mão em brasa por cima do pano")
	# o motor: com o pano em cima, o saque e o agarrão NÃO saem (só saem livres desde o começo do aviso) e o sinal tem >= 0,8 s antes
	var c10: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase10c2_casos.json"))
	var jog: Array = [3.0e13, 3.0e13, 3.0e13]
	var cobertos := 0
	var avisos := 0
	var ruins := 0
	var lutas_com_pano := 0
	var vigia_ruim := 0
	for k in 3:
		for s in range(1, 41):
			var m := Luta.new(dados)
			m.passiva = (c10.passive as Dictionary).duplicate(true)
			var fator: float = [0.5, 1.0, 2.0][k]
			var j := [float(jog[0]) * fator, float(jog[1]) * fator, float(jog[2]) * fator]
			var adv: Array = [36.0e12, 5.0e12, 20.0e12, _dono().passive, {"phase1": [22.0e12, 12.0e12, 20.0e12, _dono().phase1.passive], "carry": true, "heal": 0.0}]
			var r := m.lutar(j, adv, "aggressive", s, true)
			for i in (r.phases as Array).size():
				var ri: Dictionary = r.phases[i]
				var covers: Array = ri.get("covers", [])
				if not covers.is_empty():
					lutas_com_pano += 1
				for w in ri.bear.warnings:
					avisos += 1
					if float(w[1]) - float(w[0]) < 0.8 - 1.0e-9:
						ruins += 1
					if str(w[2]) == "paw" or str(w[2]) == "broken":
						var fim_ := float(w[1])
						if str(w[2]) == "broken":
							for q in ri.bear.breaks:
								if float(q) >= float(w[0]) - 1e-9 and float(q) <= float(w[1]) + 1e-9:
									fim_ = float(q)
						for cv in covers:
							if float(cv[1]) < fim_ - 1e-9 and float(cv[2]) > float(w[0]) + 1e-9:
								cobertos += 1  # pano em cima dele durante um aviso que virou saque / corte
			# o Vigia com o pano: a lanterna acende >= 0,8 s antes do eco
			var adv_m: Array = [16.0e12, 3.0e12, 20.0e12, {"id": "adv_mestre", "bear": mes.passive.bear}]
			var rm := m.lutar(j, adv_m, "aggressive", s, true)
			var bm: Dictionary = rm.bear
			for q in (bm.echoes as Array).size():
				if float(bm.echoes[q]) - float(bm.lanterns[q]) < 0.8 - 1.0e-9:
					vigia_ruim += 1
	checar(lutas_com_pano > 20, "o teste teve fases com o pano de O LENÇOL (%d)" % lutas_com_pano)
	checar(avisos > 100, "e avisos do dono (%d)" % avisos)
	checar_igual(cobertos, 0, "nenhum saque / agarrão / corte com o pano em cima durante o aviso (T14)")
	checar_igual(ruins, 0, "todo sinal do dono tem >= 0,8 s (T14)")
	checar_igual(vigia_ruim, 0, "toda lanterna do Vigia acende >= 0,8 s antes do eco, com e sem pano (T14)")


func _teste_save() -> void:
	var gs := _novo("f10e2_save", true)
	gs.atributos = {"strength": 6.0e13, "agility": 6.0e13, "endurance": 6.0e13}
	gs.rng.seed = 4242
	gs.lutar()
	gs.salvar()
	var d = JSON.parse_string(FileAccess.get_file_as_string(gs.store.pasta.path_join("save.json"))) if "pasta" in gs.store else null
	if d is Dictionary:
		checar(int(d.get("version", 0)) == 13, "o save continua v13")
		var rs: Dictionary = d.state.career.fight.result
		checar(int(rs.phase_end) >= 1 and rs.has("bear"), "career.fight.result grava phase_end e o bloco bear")
	_liberar(gs)
	# o dono vencido sem o Vigia: descartado
	var pasta := _salvar_estado("f10e2_save2", 20, -1, {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}, DONO: {"won": 1, "lost": 0, "first_win_campaign": 3}})
	var b := _carregar(pasta)
	checar_igual(int(b.ficha_secreta(DONO).won), 0, "vitória sobre o dono sem O VIGIA vencido: descartada")
	_liberar(b)
	# save da 10e1 completo (índice 21, fight_day -1): o dono vira o próximo, com data nova (hoje + 6)
	var feita := {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}, MES: {"won": 1, "lost": 0, "first_win_campaign": 1}}
	var c := _carregar(_salvar_estado("f10e2_antigo", 21, -1, feita))
	checar_igual(str(c.proximo_adversario().get("id", "")), DONO, "save da 10e1 completo (índice 21): o dono é o próximo")
	checar(c.fight_day > 0 and c.fight_day == c.dia_campanha() + 6, "a luta ganha data nova (hoje + 6): %d" % c.fight_day)
	_liberar(c)
	var e := _carregar(_salvar_estado("f10e2_antigo2", 20, -1, {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}}))
	checar_igual(str(e.proximo_adversario().get("id", "")), MES, "antes do Vigia vencido: o Vigia segue sendo o próximo")
	_liberar(e)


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
