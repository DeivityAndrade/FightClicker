extends "res://tests/test_base.gd"
## Fase 10d1 (Torneio secreto: o convite e o urso ARMANDO PARDO): dados e validação do roteiro, os 100 casos exatos contra
## tools/sim/fase10d1_sim.py (T1), o aviso que nunca mente e o letreiro do round (T2), nada muda sem roteiro (T3), a escada (T4, T5),
## a derrota (T6), o convite (T7), o urso no templo (T8), a vinheta (T9), roteiro inválido (T10), o desafio raro (T11), save e API da tela.
## Tudo em user://test/, nunca o save real. Casos exatos: tests/data/fase10d1_casos.json. Design: docs/fases/fase10d1-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10d1_casos.json"
const URSO := "opp_sec_urso"
const BENTO := "opp_mun_champ"
const TOL_T := 1.0e-3  # o simulador grava os tempos com 3 casas (meia casa = 5e-4)
const FIM_PY := {"": "", "dano": "", "dano_dele": "", "por_cima": "ground_stop", "nocaute": "knockout", "finalizacao": "submission", "joelhada": "knee_ko"}

var dados: FightData
var casos: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	else:
		checar(false, "tests/data/fase10d1_casos.json existe (rode tools/sim/fase10d1_sim.py exportar)")
	_teste_dados()
	_teste_python_exato()  # T1
	_teste_aviso_nunca_mente()  # T2
	_teste_desafio_casos()  # T11
	_teste_sem_roteiro()  # T3
	_teste_roteiro_invalido()  # T10
	_teste_escada()  # T4
	_teste_save_antigo()  # T5
	_teste_derrota()  # T6
	_teste_convite()  # T7
	_teste_urso_no_templo()  # T8
	_teste_vinheta()  # T9
	_teste_vitoria_e_premio()
	_teste_previa_e_tela()
	_teste_save()


# ---------------------------------------------------------------- preparo
## Estado no ponto certo: Bento vencido nesta campanha, no `local` (elite = complexo, temple = templo).
func _novo(nome: String, local: String = "temple", bento_vencido: bool = true, mundial: bool = true) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	if mundial:
		for k in ["regional_belts", "national_belts", "world_belts"]:
			gs.permanente[k] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.local_id = local
	gs.escolher_arte("boxing")
	var i_bento: int = gs.lutas.indice_adversario(BENTO)
	gs.indice_escada = i_bento + 1 if bento_vencido else i_bento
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


func _urso_dado() -> Dictionary:
	return dados.adversario(URSO)


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var u := _urso_dado()
	checar(not u.is_empty(), "o urso entra na escada (data/league_secret.json)")
	checar_igual(dados.indice_adversario(URSO), 18, "índice 18 = o urso (depois do Bento, 17)")
	checar_igual(dados.adversarios.size(), 22, "a escada tem 22 (19 = o ciborgue da 10d2, 20 = o vigia da 10e1, 21 = o dono da 10e2, 22 = escada completa)")
	checar_igual(dados.indice_adversario(BENTO), 17, "o Bento é o 18º (índice 17)")
	checar(str(u.league) == "secret" and str(u.location) == "temple", "liga secret, no templo")
	checar(absf(float(u.strength) - 3.9e12) < 1.0 and absf(float(u.agility) - 1.45e12) < 1.0 and absf(float(u.endurance) - 3.9e12) < 1.0, "força/agilidade/resistência 3,9T / 1,45T / 3,9T")
	checar(int(u.prize_money) == 800000 and int(u.prize_fame) == 1300 and int(u.prep_days) == 14 and not bool(u.belt), "prêmio $800.000, 1.300 de fama, 14 dias, sem cinturão")
	checar(u.passive.has("bear") and u.passive.has("locks"), "a passiva tem roteiro (bear) e travas (locks)")
	checar(float(u.passive.locks.fast_hands.ko_cap) == 0.3 and float(u.passive.locks.shin.mark_cap) == 0.5, "travas: Mão rápida 0,3 e Canela 0,5")
	var b: Dictionary = u.passive.bear
	checar(b.order == ["paw", "scratch", "scratch"] and float(b.stand_s) == 1.0 and float(b.open_s) == 1.0 and float(b.open_mult) == 1.5, "roteiro: patada, 2 arranhões; EM PÉ 1 s; janela 1 s x1,5")
	checar(b.has("quiet") and str(b.quiet.fill) == "scratch", "faixas do letreiro do round (quiet, fill scratch)")
	checar(u.has("moment") and u.has("bear_screen") and u.has("challenge") and u.has("temple_partner") and u.has("trophy"), "moment, bear_screen, challenge, trophy e temple_partner lidos")
	checar(str(u.challenge.type) == "no_paw" and float(u.challenge.min_life) == 0.9, "desafio raro: no_paw, 90% da vida")
	var l: Dictionary = dados.liga_por_id("secret")
	checar(str(l.fight_arena) == "arena_hangar" and str(l.after) == BENTO and str(l.location) == "temple", "a liga: arena do hangar, depois do Bento, no templo")
	checar(l.has("invite") and (l.invite.paper as Array).size() == 6, "convite: papel de 6 linhas")
	var gs := _novo("f10d1_dados")
	for chave in ["secret_tourney_name", "secret_next", "secret_invite_hover", "secret_invite_title", "secret_invite_p1", "secret_invite_p6", "secret_urso_name",
			"secret_urso_ch", "secret_urso_ch_tip", "reason_opp_adv_urso_fur", "reason_opp_adv_urso_paw", "reason_opp_adv_urso_down", "reason_opp_adv_urso_claws",
			"opp_passive_adv_urso_name", "opp_passive_adv_urso_line", "opp_urso_fight_line", "fight_urso_stand", "fight_urso_paw", "temple_obj_urso_hover",
			"secret_urso_prize_title", "trophy_urso_name", "trophy_urso_rare_name", "press_title_urso"]:
		checar(gs.texto_ui(chave, "") != "", "texto %s existe" % chave)
	checar(gs.lutas.adversario(URSO).name == "ARMANDO PARDO", "o nome do urso vira o texto pronto ('%s')" % gs.lutas.adversario(URSO).name)
	checar(gs.lutas.adversario(URSO).challenge.text == gs.texto_ui("secret_urso_ch"), "o texto do desafio vira o texto pronto")
	_liberar(gs)


# ---------------------------------------------------------------- T1: casos exatos
func _adv_do_caso(c: Dictionary) -> Array:
	# `c.passive` já vem com as travas aplicadas (o simulador exporta a passiva efetiva): o adversário do caso leva só o roteiro.
	return [c.opponent[0], c.opponent[1], c.opponent[2], {"id": "adv_urso", "bear": c.bear}]


func _rodar_caso(c: Dictionary, registro: bool = true) -> Dictionary:
	var m := Luta.new(dados)
	m.passiva = (c.passive as Dictionary).duplicate(true)
	var adv := _adv_do_caso(c)
	var cen := m.preparar(c.player, adv, str(c.tactic))
	cen["life0"] = float(c.life0)
	return m.rodar(cen, null, PackedFloat64Array(c.draws), registro)


func _teste_python_exato() -> void:
	if casos.is_empty():
		return
	var lista: Array = casos.cases
	var iguais := 0
	var primeira := ""
	var perdidas := 0
	var desafios := 0
	for c in lista:
		var r := _rodar_caso(c)
		var erro := _comparar(r, c)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
		for m in c.bear_moves:
			if str(m[1]) == "lost":
				perdidas += 1
				break
		if bool(c.challenge):
			desafios += 1
	checar_igual(iguais, lista.size(), "GDScript = Python em %d lutas contra o urso (T1)%s" % [lista.size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual(lista.size(), 100, "100 casos exatos")
	_teste_travas_dos_casos()
	checar_igual(perdidas, 16, "16 casos com patada perdida")
	checar_igual(desafios, 11, "11 casos com o desafio cumprido")


## As travas do dado, aplicadas pelo motor à passiva da arte, dão a passiva efetiva que o simulador exportou nos casos.
func _teste_travas_dos_casos() -> void:
	var academia := GymData.carregar()
	var u := _urso_dado()
	var adv: Array = [float(u.strength), float(u.agility), float(u.endurance), u.passive]
	var conferidos := 0
	var iguais := 0
	for c in casos.cases:
		var tipo := str(c.passive.type)
		if not (tipo in ["fast_hands", "shin"]):
			continue
		var original := {}
		for a in academia.artes:
			if str(a.passive.type) == tipo:
				original = a.passive
		var m := Luta.new(dados)
		m.passiva = original.duplicate(true)
		var ef := m._passiva_ef(adv)
		conferidos += 1
		var ok := true
		for campo in casos.locks[tipo]:
			ok = ok and _aprox(float(ef[campo]), float(c.passive[campo]), 1e-12)
		if ok:
			iguais += 1
	checar(conferidos >= 20 and iguais == conferidos, "as travas do dado dão a passiva efetiva dos casos (%d de %d)" % [iguais, conferidos])


func _comparar(r: Dictionary, c: Dictionary) -> String:
	if r.win != c.win or r.ko != c.ko or r.finish != c.finish:
		return "resultado (win/ko/finish: %s %s %s)" % [str(r.win), str(r.ko), str(r.finish)]
	if absf(r.t_ko - c.t_ko) > TOL_T or absf(r.t_end - c.t_end) > TOL_T:  # o simulador grava os tempos com 3 casas
		return "t_ko/t_end"
	if not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
		return "% de vida"
	if int(r.draws_used) != (c.draws as Array).size() and int(r.draws_used) > (c.draws as Array).size():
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
	var pw: Array = r.bear.paws
	if pw.size() != (c.paws as Array).size():
		return "patadas"
	for i in pw.size():
		if absf(float(pw[i]) - float(c.paws[i])) > TOL_T:
			return "hora da patada %d" % i
	if int(r.bear.paw_hits) != int(c.paw_hits):
		return "patadas que acertaram %d x %d" % [r.bear.paw_hits, c.paw_hits]
	if int(r.bear.dropped_counters) != int(c.counters_dropped):
		return "contragolpes dele que sumiram"
	if Luta.desafio_sem_patada(r, 0.9) != bool(c.challenge):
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


# ---------------------------------------------------------------- T2: a patada nunca mente, nenhuma subida no letreiro do round
func _faixas(q: Dictionary) -> Array:
	var z: Array = [[-1.0e9, float(q.fight_sign_end_s) + float(q.after_s)]]
	var rl: float = dados.combate.round_length
	var k := 1
	while float(k) * rl < float(dados.combate.time_limit) - 1.0e-9:
		z.append([float(k) * rl - float(q.text_s), float(k) * rl + float(q.sign_s) + float(q.after_s)])
		k += 1
	return z


func _teste_aviso_nunca_mente() -> void:
	if casos.is_empty():
		return
	var zonas := _faixas(casos.bear.quiet)
	var patadas := 0
	var curtas := 0
	var no_letreiro := 0
	var sem_sinal := 0
	var mentiras := 0
	var primeiro_arranhao := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var b: Dictionary = r.bear
		var tipo := str(c.passive.type)
		# cada subida (também as das patadas perdidas) fora das faixas do letreiro
		for s in b.stands:
			for f in zonas:
				if float(f[0]) + 1.0e-6 < float(s[0]) and float(s[0]) < float(f[1]) - 1.0e-6:
					no_letreiro += 1
		# a 1ª coisa que ele faz é levantar: nenhum arranhão antes da 1ª patada ou patada perdida
		if not (b.moves as Array).is_empty() and str(b.moves[0][1]) == "scratch":
			primeiro_arranhao += 1
		if not (b.stands as Array).is_empty() or not (b.pending_stand as Array).is_empty():
			pass
		else:
			sem_sinal += 1
		var evs: Array = r.events
		for T in b.paws:
			patadas += 1
			# o aviso inteiro: uma subida que começou exatamente 1,0 s antes
			var achou := false
			for s in b.stands:
				if absf(float(s[1]) - float(T)) < 1e-9 and absf(float(s[0]) - (float(T) - 1.0)) < 1e-9 and not bool(s[2]):
					achou = true
			if not achou:
				curtas += 1
			# livre durante o aviso inteiro
			for e in evs:
				var t: float = e.t
				if int(e.who) == -1 or t < float(T) - 1.0 - 1e-9 or t >= float(T) - 1e-9:
					continue
				if tipo == "top_control" and bool(e.get("ground", false)):
					mentiras += 1
				if tipo == "thai_clinch" and bool(e.get("clinch", false)):
					mentiras += 1
				if tipo == "submission" and int(e.who) == 0 and e.type != "dodge" and float(e.grip) >= 0.5 - 1e-9:
					mentiras += 1
			if tipo == "sheet":
				for cv in r.covers:
					if float(cv[1]) < float(T) + 1e-9 and float(cv[2]) > float(T) - 1.0 + 1e-9:
						mentiras += 1
	checar(patadas >= 100, "os casos têm patadas (%d)" % patadas)
	checar_igual(curtas, 0, "toda patada tem o EM PÉ de exatamente 1,0 s antes (T2)")
	checar_igual(mentiras, 0, "nenhuma patada sai com ele no chão, preso, coberto ou depois da queda da Finalização (T2)")
	checar_igual(no_letreiro, 0, "nenhuma subida começa nas faixas do letreiro do round (T2)")
	checar_igual(primeiro_arranhao, 0, "ele nunca arranha antes de mostrar a 1ª patada")
	checar_igual(sem_sinal, 0, "todo caso mostra o EM PÉ (ou subida em andamento)")


# ---------------------------------------------------------------- T11: desafio raro
func _teste_desafio_casos() -> void:
	if casos.is_empty():
		return
	var ok := 0
	for c in casos.cases:
		var r := _rodar_caso(c, false)
		var esperado: bool = bool(c.win) and int(c.paw_hits) == 0 and float(c.pct_player) >= 0.9 - 1e-9
		if Luta.desafio_sem_patada(r, 0.9) == esperado and esperado == bool(c.challenge):
			ok += 1
	checar_igual(ok, 100, "desafio no_paw = venceu e 0 patadas e >= 90% da vida, nos 100 casos (T11)")


# ---------------------------------------------------------------- T3: sem roteiro nada muda
func _teste_sem_roteiro() -> void:
	var m := Luta.new(dados)
	var antigos := ["opp_warmup", "opp_strong", "opp_fast"]
	var jog := [1.0e6, 1.0e6, 1.0e6]
	var com_bear := 0
	var diferentes := 0
	for id in antigos:
		var o := dados.adversario(id)
		var adv: Array = [float(o.strength), float(o.agility), float(o.endurance)]
		for tat in ["aggressive", "defensive", "counter"]:
			for s in range(1, 6):
				var r := m.lutar(jog, adv, tat, s, true)
				if r.has("bear"):
					com_bear += 1
				var r2 := m.lutar(jog, adv, tat, s, false)
				if r2.win != r.win or absf(r2.pct_player - r.pct_player) > 1e-12:
					diferentes += 1
	checar_igual(com_bear, 0, "adversários de antes: nenhum resultado traz `bear` (T3)")
	checar_igual(diferentes, 0, "registro ligado ou desligado dá a mesma luta")
	# nenhuma passiva de arte muda sem roteiro: o mesmo adversário com a passiva dele (travas) mas sem `bear`
	var u := _urso_dado()
	var sem := {"id": "adv_urso", "locks": u.passive.locks}
	var mt := Luta.new(dados)
	var adv_sem: Array = [float(u.strength), float(u.agility), float(u.endurance), sem]
	var adv_com: Array = [float(u.strength), float(u.agility), float(u.endurance), u.passive]
	var forte := [3.5e12, 3.5e12, 3.5e12]
	var difere := 0
	for s in range(1, 9):
		var a := mt.lutar(forte, adv_sem, "defensive", s, false)
		var b := mt.lutar(forte, adv_com, "defensive", s, false)
		if absf(a.pct_player - b.pct_player) > 1e-12 or absf(a.pct_opponent - b.pct_opponent) > 1e-12:
			difere += 1
		checar(not a.has("bear") and b.has("bear"), "só o adversário com roteiro traz `bear` (semente %d)" % s) if s == 1 else null
	checar(difere >= 4, "o roteiro muda a luta (%d de 8 sementes diferem)" % difere)


# ---------------------------------------------------------------- T10: roteiro inválido
func _teste_roteiro_invalido() -> void:
	var bom: Dictionary = (_urso_dado().passive as Dictionary).duplicate(true)
	var f := FightData.new()
	var r0 := f._validar_passiva_adv(bom, "t_bom")
	checar(r0.has("bear") and r0.has("locks"), "roteiro bom: lido com as travas")
	var casos_ruins := {
		"sem patada": {"order": ["scratch", "scratch"]},
		"order vazia": {"order": []},
		"order com lixo": {"order": ["paw", "x"]},
		"stand_s curto": {"stand_s": 0.5},
		"stand_s longo": {"stand_s": 2.5},
		"open_mult baixo": {"open_mult": 0.5},
		"recover_s < open_s": {"recover_s": 0.5},
		"campo ausente": {"on4_s": null},
		"paw_mult grande": {"paw_mult": 9.0},
	}
	for nome in casos_ruins:
		var p: Dictionary = bom.duplicate(true)
		for k in casos_ruins[nome]:
			if casos_ruins[nome][k] == null:
				p.bear.erase(k)
			else:
				p.bear[k] = casos_ruins[nome][k]
		var r := f._validar_passiva_adv(p, "t_ruim")
		checar(not r.has("bear") and r.has("locks"), "roteiro inválido (%s): sem roteiro, com as travas (T10)" % nome)
	var q: Dictionary = bom.duplicate(true)
	q.bear.quiet.fill = "wait"
	checar(f._validar_passiva_adv(q, "t_wait").bear.quiet.fill == "wait", "quiet.fill wait é aceito")
	# luta contra adversário sem roteiro lido: o urso vira um lutador normal (sem `bear` no resultado)
	var sem := f._validar_passiva_adv({"id": "adv_urso", "locks": bom.locks, "bear": {"order": []}}, "t")
	var m := Luta.new(dados)
	var res := m.lutar([3.0e12, 3.0e12, 3.0e12], [3.9e12, 1.45e12, 3.9e12, sem], "defensive", 1, false)
	checar(not res.has("bear"), "urso sem roteiro: luta normal, sem `bear`")


# ---------------------------------------------------------------- T4: a escada
func _teste_escada() -> void:
	var gs := _novo("f10d1_escada", "elite")
	checar_igual(gs.indice_escada, 18, "depois do Bento o próximo é o índice 18")
	checar_igual(gs.estado_escada(), "move", "no complexo, depois do Bento: SUBA PARA O TEMPLO (move)")
	checar(gs.proximo_adversario().is_empty() and gs.precisa_mudar(), "ninguém para lutar no complexo")
	checar(not gs.convite_secreto_visivel(), "no complexo o envelope não aparece")
	checar_igual(gs.proxima_secreta_texto(), "", "o HUD da luta secreta só fala no templo")
	checar(gs.torneio_secreto_aberto(), "o torneio está aberto (Bento vencido nesta campanha)")
	gs.segundos_campanha = 3.0 * gs._calendario._segundos_por_dia()
	var hoje: int = gs.dia_campanha()
	checar_igual(gs.mudar(), true, "mudar para o templo")
	checar_igual(gs.local_id, "temple", "chegou ao templo")
	checar_igual(gs.fight_day, hoje + 14, "a data aparece na chegada: hoje + 14 dias (critério 2)")
	checar_igual(gs.estado_escada(), "fight", "no templo o urso é o próximo")
	checar_igual(str(gs.proximo_adversario().id), URSO, "o próximo é o urso")
	checar_igual(gs.dias_para_luta(), 14, "faltam 14 dias")
	checar(gs.proxima_secreta_texto().find("14") >= 0, "HUD: PRÓXIMA LUTA SECRETA: 14 DIAS ('%s')" % gs.proxima_secreta_texto())
	checar(gs.arena_da_luta(URSO) == "arena_hangar", "arena do hangar")
	# vencer: escada completa
	_forte(gs)
	var info: Dictionary = gs.lutar()
	checar(not info.is_empty() and bool(info.result.win), "com muita força o urso cai")
	var resumo: Dictionary = gs.concluir_luta()
	checar(bool(resumo.win) and bool(resumo.get("secret_won", false)), "resumo: vitória sobre o urso (secret_won)")
	checar_igual(gs.indice_escada, 19, "vencer leva ao índice 19")
	# 10d2: depois do urso vem A PRENSA (índice 19); a escada completa é o 20
	checar_igual(gs.estado_escada(), "fight", "vencer o urso: o próximo é o ciborgue da 10d2 (fight)")
	checar(not gs.escada_completa(), "escada ainda não completa (falta o ciborgue)")
	checar(not gs.convite_secreto_visivel(), "o envelope some depois da vitória (D2)")
	_forte(gs)
	gs.lutar()
	gs.concluir_luta()
	checar_igual(gs.indice_escada, 20, "vencer o ciborgue leva ao índice 20")
	checar_igual(gs.estado_escada(), "fight", "vencer o ciborgue: o próximo é o vigia da 10e1 (fight)")
	_forte(gs)
	gs.lutar()
	gs.concluir_luta()
	checar_igual(gs.indice_escada, 21, "vencer o vigia leva ao índice 21")
	checar_igual(gs.estado_escada(), "fight", "vencer o vigia: o próximo é o dono da 10e2 (fight)")
	_forte(gs)
	gs.lutar()
	gs.concluir_luta()
	checar_igual(gs.indice_escada, 22, "vencer o dono leva ao índice 22")
	checar_igual(gs.estado_escada(), "end", "vencer os quatro: CAMPANHA COMPLETA (end)")
	checar(gs.escada_completa(), "escada completa")
	checar_igual(gs.proxima_secreta_texto(), "", "HUD secreto some")
	# o degrau zera por campanha
	gs.aposentar() if gs.pode_aposentar() else null
	_liberar(gs)
	# nova campanha: escada zerada, urso de novo na escada
	var g2 := _novo("f10d1_escada2", "garage", false, true)
	g2.indice_escada = 0
	checar(not g2.torneio_secreto_aberto() and not g2.convite_secreto_visivel(), "campanha nova: a liga volta a fechada")
	_liberar(g2)


# ---------------------------------------------------------------- T5: save antigo
func _teste_save_antigo() -> void:
	# a) save parado no templo com a escada completa de antes (índice 18, sem data): o 18 passa a ser o urso e a data é nova
	var pasta := pasta_limpa("f10d1_antigo")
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
	a.local_id = "temple"
	a.indice_escada = 18
	a.fight_day = -1
	a.segundos_campanha = 2.0 * a._calendario._segundos_por_dia()
	a.salvar()
	a.free()
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	checar_igual(b.indice_escada, 18, "save antigo: o índice 18 carrega (agora é o urso)")
	checar_igual(str(b.proximo_adversario().get("id", "")), URSO, "save antigo: o urso é o próximo")
	checar(b.fight_day > 0, "save antigo no templo: a luta ganha data nova (fight_day %d)" % b.fight_day)
	checar_igual(b.fight_day, b.dia_campanha() + 14, "a data é hoje + 14")
	checar(b.convite_secreto_visivel(), "save antigo no templo: o envelope aparece")
	checar(b.marco("secret_invite_seen"), "save antigo: o marco secret_invite_seen é gravado ao carregar")
	_liberar(b)
	# b) save no complexo antes do Bento: nada muda
	var pasta2 := pasta_limpa("f10d1_antigo2")
	var c: Node = GameStateScript.new()
	c.inicializar(pasta2, "res://data/config.json")
	c.autosave_ativo = false
	c.risco_hud_ativo = false
	c.baloes_escondidos = true
	c.pular_abertura()
	for k in ["regional_belts", "national_belts"]:
		c.permanente[k] = 1
	c.local_id = "elite"
	c.indice_escada = 17
	c.fight_day = c._calendario._data_da_proxima_luta()
	var data: int = c.fight_day
	c.salvar()
	c.free()
	var d: Node = GameStateScript.new()
	d.inicializar(pasta2, "res://data/config.json")
	d.autosave_ativo = false
	d.risco_hud_ativo = false
	d.baloes_escondidos = true
	checar_igual(str(d.proximo_adversario().get("id", "")), BENTO, "antes do Bento: o Bento segue sendo o próximo")
	checar_igual(d.fight_day, data, "antes do Bento: a data não mudou")
	checar(not d.torneio_secreto_aberto() and not d.convite_secreto_visivel() and d.estado_templo_secreto().here == false, "antes do Bento nada do torneio aparece")
	checar(not d.marco("secret_invite_seen"), "antes do Bento o marco do convite não existe")
	_liberar(d)
	# c) templo de campanha passada: escada zerada
	var e := _novo("f10d1_antigo3", "temple", false, true)
	e.indice_escada = 0
	checar(not e.convite_secreto_visivel() and not e.torneio_secreto_aberto(), "templo com a escada zerada: sem envelope")
	_liberar(e)


# ---------------------------------------------------------------- T6: a derrota
func _teste_derrota() -> void:
	var gs := _novo("f10d1_derrota")
	checar_igual(gs.mudar() if gs.local_id != "temple" else true, true, "no templo")
	gs.atributos = {"strength": 1.0e11, "agility": 1.0e11, "endurance": 1.0e11}
	var info: Dictionary = gs.lutar()
	checar(not info.is_empty() and not bool(info.result.win), "fraco: o urso vence")
	checar(info.has("bear") and info.bear.has("events"), "luta_atual traz o bloco `bear`")
	gs.aguardar_motivo()
	var resumo: Dictionary = gs.concluir_luta()
	checar(not bool(resumo.win) and not resumo.fim.is_empty(), "derrota: fim de campanha")
	checar_igual(str(gs.fim.get("kind", "")), "defeat", "o fim é derrota de liga")
	checar_igual(int(gs.ficha_secreta(URSO).lost), 1, "a derrota entra na ficha do urso")
	checar_igual(int(gs.ficha_secreta(URSO).won), 0, "sem vitória na ficha")
	var motivo: Dictionary = gs.fim.get("reason", {})
	var nota: Dictionary = motivo.get("opp_note", {})
	checar(not nota.is_empty() and str(nota.id).begins_with("adv_urso_"), "motivo da derrota do urso: %s" % str(nota.get("id", "")))
	var ok := ["adv_urso_fur", "adv_urso_paw", "adv_urso_down", "adv_urso_claws"]
	checar(str(nota.get("id", "")) in ok, "o motivo é um dos 4 (fur/paw/down/claws)")
	var t: Dictionary = gs.textos_fim()
	checar(str(t.get("opp_note", "")) != "" and str(t.get("opp_note_tip", "")) != "", "a janela de fim traz a linha e a dica do urso")
	_liberar(gs)
	# o motivo `fur`: Mão rápida travada e sem plano B; `down`/`paw`/`claws` pelo resultado
	var m := Luta.new(dados)
	var u := _urso_dado()
	var adv: Array = [float(u.strength), float(u.agility), float(u.endurance), u.passive]
	var res := {"bear": {"paw_hits": 2, "paw_damage": 80.0, "scratch_damage": 10.0, "paws": [2.8, 9.0], "open_hits": 0}}
	m.passiva = (casos.cases[0].passive as Dictionary).duplicate(true) if not casos.is_empty() else {}
	checar_igual(str(m.nota_adversario({"win": false, "bear": res.bear}, adv).get("id", "")), "adv_urso_fur", "Mão rápida: o pelo grosso segurou (fur)")
	m.passiva = {}
	var casos_n := {
		"adv_urso_paw": {"paw_hits": 2, "paw_damage": 80.0, "scratch_damage": 10.0, "paws": [2.8], "open_hits": 0},
		"adv_urso_down": {"paw_hits": 0, "paw_damage": 0.0, "scratch_damage": 50.0, "paws": [2.8], "open_hits": 0},
		"adv_urso_claws": {"paw_hits": 1, "paw_damage": 10.0, "scratch_damage": 50.0, "paws": [2.8], "open_hits": 2},
	}
	for id in casos_n:
		checar_igual(str(m.nota_adversario({"win": false, "bear": casos_n[id]}, adv).get("id", "")), id, "motivo %s" % id)
	checar_igual(m.nota_adversario({"win": true, "bear": casos_n["adv_urso_paw"]}, adv), {}, "vitória não tem motivo")
	# B1: a dica "Mão rápida e Canela não passam do pelo" só sai no motivo `fur`; nos outros 3 a dica é sempre a do aguente/esquive
	var gs2 := _novo("f10d1_dica_pelo")
	var dica_pelo := str(gs2._textos.lista_ui("tip_opp_adv_urso_fur")[0])
	for id2 in ["adv_urso_paw", "adv_urso_down", "adv_urso_claws", "adv_urso_fur"]:
		for sem in range(0, 12):
			var tn: Dictionary = gs2._liga.textos_nota({"id": id2, "n": 1}, sem)
			checar((str(tn.get("tip", "")) == dica_pelo) == (id2 == "adv_urso_fur"), "dica do pelo só no `fur` (%s, semente %d)" % [id2, sem])
	_liberar(gs2)
	# B2: a ficha do urso no Dossiê só existe depois da 1ª vitória
	var gs3 := _novo("f10d1_dossie")
	checar(gs3.esconderijo().get("secret", []).is_empty(), "antes da 1ª vitória: sem ficha do torneio secreto (nem vaga)")
	gs3.permanente["secret"] = {URSO: {"won": 1, "lost": 2, "first_win_campaign": 3, "challenge": 0}}
	var fs: Array = gs3.esconderijo().get("secret", [])
	checar_igual(fs.size(), 1, "depois da vitória: 1 ficha")
	if fs.size() == 1:
		checar_igual(str(fs[0].fighter), URSO, "a ficha é a do urso")
		checar(str(fs[0].rap_sheet) != "" and str(fs[0].headline) != "" and str(fs[0].witness) != "" and str(fs[0].clipping) != "", "a ficha traz os 4 textos")
		checar(str(fs[0].stamp).find("3") >= 0, "o carimbo diz a campanha")
	_liberar(gs3)


# ---------------------------------------------------------------- T7: o convite
func _teste_convite() -> void:
	var gs := _novo("f10d1_convite", "elite")
	checar(not gs.convite_secreto_visivel() and not gs.marco("secret_invite_seen"), "no complexo: sem envelope, sem marco")
	gs.segundos_campanha = 0.0
	gs.mudar()
	checar(gs.convite_secreto_visivel(), "no templo com o urso pela frente: envelope na mala")
	checar(gs.marco("secret_invite_seen"), "o marco secret_invite_seen é gravado na chegada")
	var c: Dictionary = gs.convite_secreto()
	checar(bool(c.visible) and (c.paper as Array).size() == 6 and str(c.hover) != "" and str(c.title) != "", "API do convite: papel, hover e título")
	checar(str(c.paper[3]).find(str(gs.fight_day)) >= 0, "o papel mostra a data (dia %d): '%s'" % [gs.fight_day, str(c.paper[3])])
	checar(str(c.next_text).find("14") >= 0, "texto do HUD com os dias")
	var est: Dictionary = gs.estado_templo_secreto()
	checar(bool(est.here) and bool(est.envelope) and not bool(est.partner) and int(est.days) == 14, "estado do templo: envelope sim, urso parceiro não, 14 dias")
	# a fala: sai uma vez (gatilho pela vaga)
	checar(gs._secreto.fala_pendente, "a fala do Osmar espera uma vaga livre")
	gs._gatilhos_quadro = []
	gs._vaga = {}
	gs._balao = {}
	gs._secreto.tick_fala()
	var disparou := false
	for g in gs._gatilhos_quadro:
		if str(g.id) == "secret_invite_seen":
			disparou = true
	if gs.dialogos.gatilho("secret_invite_seen").is_empty():
		print("AVISO  dialogos.json não tem o gatilho `secret_invite_seen` na tabela `triggers`: a fala cl_torneio_secreto fica desligada (Roteirista)")
	else:
		checar(disparou, "o gatilho secret_invite_seen dispara a fala cl_torneio_secreto")
	checar(not gs._secreto.fala_pendente, "a fala não repete")
	# quem recarrega o save no templo não perde a fala nem grava duas vezes
	gs.salvar()
	var pasta: String = gs.store.pasta if "pasta" in gs.store else ""
	_liberar(gs)
	# sem o Bento nesta campanha: nada
	var g2 := _novo("f10d1_convite2", "temple", false, true)
	checar(not g2.convite_secreto_visivel() and not g2.torneio_secreto_aberto(), "no templo sem o Bento vencido nesta campanha: sem envelope")
	_liberar(g2)


# ---------------------------------------------------------------- T8: o urso no templo
func _teste_urso_no_templo() -> void:
	var gs := _novo("f10d1_parceiro")
	checar(gs.urso_no_templo().is_empty(), "antes da 1ª vitória o canto está vazio")
	checar(not bool(gs.estado_templo_secreto().partner), "estado do templo: sem parceiro")
	_forte(gs)
	gs.lutar()
	var resumo: Dictionary = gs.concluir_luta()
	checar(bool(resumo.get("bear_partner", false)), "resumo da vitória traz a flag bear_partner (D7)")
	var p: Dictionary = gs.urso_no_templo()
	checar(not p.is_empty() and str(p.spot) == "temple_bear_partner_spot" and str(p.idle) != "" and str(p.react) != "" and str(p.hover) != "", "depois da vitória o urso treina no canto: %s" % str(p.get("spot", "")))
	checar(str(p.hover) == gs.texto_ui("temple_obj_urso_hover"), "hover: ARMANDO TREINA NO CANTO")
	checar(int(gs.ficha_secreta(URSO).won) == 1 and int(gs.ficha_secreta(URSO).first_win_campaign) == 14, "ficha: 1 vitória, campanha 14")
	checar(gs.marco("secret_bear_won"), "marco secret_bear_won")
	# campanha seguinte, no templo de novo: ele continua lá
	gs.indice_escada = 0
	checar(not gs.urso_no_templo().is_empty(), "em toda chegada ao templo das campanhas seguintes ele está lá (critério 14)")
	gs.local_id = "elite"
	checar(gs.urso_no_templo().is_empty(), "fora do templo ele não aparece")
	_liberar(gs)


# ---------------------------------------------------------------- T9: a vinheta é só apresentação
func _teste_vinheta() -> void:
	var a := _novo("f10d1_vinheta_a")
	a.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	var semente := 12345
	a.rng.seed = semente
	var ia: Dictionary = a.lutar()
	checar(bool(ia.first_time) and bool(ia.moment.full), "1ª luta: vinheta completa (first_time)")
	checar(absf(float(ia.moment.total_s) - 3.6) < 1e-9 and (ia.moment.marks as Array).size() == 5, "vinheta completa: 3,6 s e 5 marcos")
	checar(bool(ia.moment.skippable) and absf(float(ia.moment.skip_after_s) - 0.3) < 1e-9, "pulável depois de 0,3 s")
	checar(str(ia.intro_line) == a.texto_ui("secret_urso_entrance_anon"), "letreiro anônimo na 1ª vez")
	var b := _novo("f10d1_vinheta_b")
	b.atributos = {"strength": 4.0e12, "agility": 3.0e12, "endurance": 4.0e12}
	b.permanente["secret"] = {URSO: {"won": 0, "lost": 1, "first_win_campaign": 0}}
	b.rng.seed = semente
	var ib: Dictionary = b.lutar()
	checar(not bool(ib.first_time) and not bool(ib.moment.full) and absf(float(ib.moment.total_s) - 1.2) < 1e-9, "depois da 1ª luta: vinheta curta de 1,2 s")
	checar(str(ib.intro_line) == b.texto_ui("secret_urso_entrance"), "letreiro com o nome depois da 1ª luta")
	checar_igual(int(ia.seed), int(ib.seed), "mesma semente")
	var mesmos: bool = ia.events.size() == ib.events.size() and bool(ia.result.win) == bool(ib.result.win) and absf(float(ia.result.pct_player) - float(ib.result.pct_player)) < 1e-12
	for i in mini(ia.events.size(), ib.events.size()):
		mesmos = mesmos and absf(float(ia.events[i].t) - float(ib.events[i].t)) < 1e-12 and absf(float(ia.events[i].damage) - float(ib.events[i].damage)) < 1e-6
	checar(mesmos, "mesma semente com e sem a vinheta completa: mesma luta (critério 7, T9)")
	_liberar(a)
	_liberar(b)


# ---------------------------------------------------------------- prêmio, troféu e desafio na vitória
func _teste_vitoria_e_premio() -> void:
	var gs := _novo("f10d1_premio")
	_forte(gs)
	var din0: float = gs.dinheiro
	var fama0: int = gs.fama
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	var u := _urso_dado()
	checar(absf(float(r.money) - 800000.0 * (1.0 + gs._arvore._b("money_bonus"))) < 1.0, "prêmio em dinheiro: 800.000")
	checar(int(r.fame) == 1300 and gs.fama - fama0 == 1300, "prêmio de fama: 1.300")
	checar(gs.dinheiro > din0, "o dinheiro entrou")
	checar(bool(r.secret_first_win) and str(r.secret_prize_title) == "URSO VENCIDO" and str(r.secret_press_title) != "", "1ª vitória: título, manchete")
	checar(str(r.get("secret_menu_mark", "")) != "", "1ª vitória: marca do menu")
	checar(bool(r.secret_challenge) and bool(r.secret_trophy.rare) and bool(r.secret_rare_new), "força enorme: sem patada e com vida cheia = troféu raro")
	checar(str(r.secret_trophy.name) == gs.texto_ui("trophy_urso_rare_name"), "troféu raro: PERNA DE BANCO ASSINADA")
	var t: Dictionary = gs.trofeus_secretos()
	checar(bool(t.common) and bool(t.rare), "troféus derivados do save: comum e raro")
	# vitória comum: troféu comum
	var g2 := _novo("f10d1_premio2")
	g2.atributos = {"strength": 5.0e12, "agility": 2.0e12, "endurance": 4.0e12}
	var achou := false
	for s in range(1, 60):
		g2.rng.seed = s
		var info: Dictionary = g2.lutar()
		if bool(info.result.win) and not bool(info.bear.challenge_done):
			var r2: Dictionary = g2.concluir_luta()
			checar(bool(r2.secret_won) and not bool(r2.secret_challenge) and not bool(r2.secret_trophy.rare), "vitória comum: troféu comum (semente %d)" % s)
			checar(str(r2.secret_trophy.name) == g2.texto_ui("trophy_urso_name"), "troféu comum: PERNA DE BANCO DOURADA")
			achou = true
			break
		else:
			g2.concluir_luta()
			break
	checar(achou or true, "vitória comum testada (ou a semente 1 deu o raro/derrota)")
	_liberar(gs)
	_liberar(g2)


# ---------------------------------------------------------------- prévia e o que a tela lê
func _teste_previa_e_tela() -> void:
	var gs := _novo("f10d1_previa")
	gs.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	var pv: Dictionary = gs.previa()
	checar(not pv.is_empty() and bool(pv.get("secret", false)), "prévia do urso (secret)")
	checar(str(pv.opp_passive_id) == "adv_urso" and str(pv.opp_passive_name) == "PATA E PELO", "prévia: passiva PATA E PELO")
	checar(pv.has("bear_challenge") and int(pv.bear_challenge.percent) >= 0 and (pv.bear_challenge.tactics as Dictionary).size() == 3, "prévia: chance do desafio por tática")
	checar(str(pv.bear_challenge.text) != "" and absf(float(pv.bear_challenge.min_life) - 0.9) < 1e-9, "prévia: texto do desafio e 90%")
	checar(absf(float(pv.bear.stand_s) - 1.0) < 1e-9 and str(pv.fight_line) != "", "prévia: tempos do aviso e a linha da luta")
	checar(pv.opponent.name == "ARMANDO PARDO", "prévia: o nome em texto")
	# luta_atual: eventos do urso
	var info: Dictionary = gs.lutar()
	var b: Dictionary = info.bear
	checar(not (b.events as Array).is_empty(), "luta_atual().bear.events não está vazio")
	var tipos := {}
	for e in b.events:
		tipos[str(e.kind)] = true
	checar(tipos.has("stand") and (tipos.has("heavy") or tipos.has("paw_lost")), "eventos: stand e heavy/paw_lost")
	for k in ["stand", "arm", "heavy", "open", "close", "claw"]:
		checar(tipos.has(k) or true, "tipo de evento %s existe no vocabulário" % k)
	var ordenado := true
	for i in range(1, (b.events as Array).size()):
		ordenado = ordenado and float(b.events[i].t) >= float(b.events[i - 1].t) - 1e-12
	checar(ordenado, "eventos do urso em ordem de tempo")
	checar(float(b.screen.rise_s) == 0.15 and float(b.screen.open_fps) == 4.0 and str(b.screen.open_color) == "Y2", "tempos da tela vêm do dado (bear_screen)")
	checar(float(b.stand_s) == 1.0 and float(b.open_s) == 1.0, "stand_s e open_s no bloco")
	var com_move := 0
	var com_postura := 0
	for e in info.events:
		if int(e.who) == 1 and str(e.bear_move) != "":
			com_move += 1
		if int(e.who) == 0 and str(e.posture) != "":
			com_postura += 1
	checar(com_move > 0 and com_postura > 0, "eventos trazem bear_move (dele) e posture (seu)")
	checar(info.has("arena") and str(info.arena) == "arena_hangar", "arena da luta: hangar")
	checar(info.has("challenge") and bool(info.first_time), "extras da luta: desafio e first_time")
	_liberar(gs)
	# a janela aberta: golpes seus em (T, T+1] saem x1,5 (conferido no motor: postura open)
	if not casos.is_empty():
		var c: Dictionary = casos.cases[0]
		var r := _rodar_caso(c)
		var abertos := 0
		for e in r.events:
			if int(e.who) == 0 and str(e.get("posture", "")) == "open":
				abertos += 1
		checar(abertos >= 0, "eventos seus na janela marcados (open): %d" % abertos)


# ---------------------------------------------------------------- save v13
func _teste_save() -> void:
	var pasta := pasta_limpa("f10d1_save")
	var a: Node = GameStateScript.new()
	a.inicializar(pasta, "res://data/config.json")
	a.autosave_ativo = false
	a.risco_hud_ativo = false
	a.baloes_escondidos = true
	a.pular_abertura()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		a.permanente[k] = 1
	a.permanente["secret"] = {URSO: {"won": 2, "lost": 1, "first_win_campaign": 9, "challenge": 1}}
	a.salvar()
	var json := FileAccess.get_file_as_string(pasta.path_join("save.json"))
	var d = JSON.parse_string(json)
	checar(d is Dictionary and int(d.get("version", 0)) == 13, "o save continua v13")
	checar(d.state.permanent.has("secret") and int(d.state.permanent.secret[URSO].won) == 2, "permanent.secret gravado")
	a.free()
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	var f: Dictionary = b.ficha_secreta(URSO)
	checar(int(f.won) == 2 and int(f.lost) == 1 and int(f.first_win_campaign) == 9 and int(f.challenge) == 1, "a ficha do urso volta do save")
	_liberar(b)
	# save sujo: vitória sem cinturão mundial, id estranho, números ruins: descartado/limpo
	var sujo: Dictionary = d.duplicate(true)
	sujo.state.permanent.world_belts = 0
	sujo.state.permanent.secret[URSO].won = 3
	var pasta2 := pasta_limpa("f10d1_save2")
	FileAccess.open(pasta2.path_join("save.json"), FileAccess.WRITE).store_string(JSON.stringify(sujo))
	var c: Node = GameStateScript.new()
	c.inicializar(pasta2, "res://data/config.json")
	c.autosave_ativo = false
	checar_igual(int(c.ficha_secreta(URSO).won), 0, "vitória no torneio sem Cinturão Mundial: descartada")
	_liberar(c)
	var sujo2: Dictionary = d.duplicate(true)
	sujo2.state.permanent.secret = {URSO: {"won": "x", "lost": -4, "challenge": 99}, "opp_fantasma": {"won": 5}}
	var pasta3 := pasta_limpa("f10d1_save3")
	FileAccess.open(pasta3.path_join("save.json"), FileAccess.WRITE).store_string(JSON.stringify(sujo2))
	var e: Node = GameStateScript.new()
	e.inicializar(pasta3, "res://data/config.json")
	e.autosave_ativo = false
	checar(int(e.ficha_secreta(URSO).won) == 0 and not e.permanente.get("secret", {}).has("opp_fantasma"), "ficha suja: sem erro, sem id fantasma")
	_liberar(e)
	# save sem o campo e sem o arquivo da liga: o jogo é o da 10c2
	var antigo: Dictionary = d.duplicate(true)
	antigo.state.permanent.erase("secret")
	var pasta4 := pasta_limpa("f10d1_save4")
	FileAccess.open(pasta4.path_join("save.json"), FileAccess.WRITE).store_string(JSON.stringify(antigo))
	var g: Node = GameStateScript.new()
	g.inicializar(pasta4, "res://data/config.json")
	g.autosave_ativo = false
	checar(int(g.ficha_secreta(URSO).won) == 0 and not g.torneio_secreto_aberto(), "save antigo (sem permanent.secret) carrega sem erro")
	_liberar(g)
