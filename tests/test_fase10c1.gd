extends "res://tests/test_base.gd"
## Fase 10c1 (Capitão Naufrágio, A MARÉ CHEIA): dados, a passiva no motor (os 6 laços), identidade sem `tide`, conta da maré, maré baixa,
## táticas e jeitos, destrave (Cornélio vencido + 1 campanha), prévia de 500 sementes, pistas, desafio, prêmios, save sujo e os casos exatos do
## simulador. Casos de lógica de docs/fases/fase10c1-design.md §13 (os de tela ficam com o QA). Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const GRANDE := {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
const PEQUENO := {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const FIM := "night_final"
const VAMPIRO := "opp_ringue_vampiro"
const ARTES := [["", 0], ["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]


func rodar_testes() -> void:
	_teste_dados()
	_teste_hidden()
	_teste_destrave()
	_teste_identidade()
	_teste_conta_e_mare_baixa()
	_teste_taticas_e_jeitos()
	_teste_plano_b()
	_teste_derrotas_e_pistas()
	_teste_vitoria_e_desafio()
	_teste_save_sujo()
	_teste_python_exato()
	_teste_previa_honesta()


## `w3`: ficha do Cornélio (campanha da 1ª vitória; 0 = não vencido). Campanha atual = 14.
func _novo(nome: String, w3_campanha: int = 12, local: String = "temple") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs._rng_evento.seed = 11
	gs._rng_fala.seed = 22
	gs._rng_sucessao.seed = 33
	gs._rng_treino.seed = 44
	gs.pular_abertura()
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var mundo := {}
	for k in [W1, W2]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}  # desafios feitos: só o final puxa o capuz
	if w3_campanha > 0:
		mundo[W3] = {"won": 1, "lost": 0, "first_win_campaign": w3_campanha, "challenge": true, "clues": 0, "phase2_seen": true}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3,
		"alley": alley, "boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}},
		"ringue": {"opp_ringue_lobo": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false},
			VAMPIRO: {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": false}}, "world": mundo}
	gs.permanente["black_cat"]["world_seen"] = ["unlock", "first", "win_1", "win_2", "win_3", "boss_clue", "w3_seen", "clue_" + W1, "clue_" + W2, "clue_" + W3]  # falas da chave já ditas
	gs.local_id = local
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _bc(gs: Node) -> Dictionary:
	return gs.permanente.get("black_cat", {})


func _ficha(gs: Node) -> Dictionary:
	return _bc(gs).get("world", {}).get(FIM, {})


func _capuz(gs: Node) -> bool:
	for _i in 420:
		if gs.capuz_info().get("clickable", false):
			return true
		gs.tick(1.0)
	return false


func _aproximar(gs: Node) -> void:
	var j: RondaLogica = gs.ronda_jogo()
	j.sustos = 0
	j.vistos = 0
	j.fase = "fim"
	gs.tick(0.01)


func _tatica(gs: Node) -> String:
	return str(gs.lutas.taticas[0].id)


func _passiva(gym: GymData, art: String, n: int) -> Dictionary:
	return {} if art == "" else gym.arte(art).get("passive" if n == 1 else "passive_2").duplicate(true)


## Atributos em múltiplos do Naufrágio (soma 90T): 36% força, 30% agilidade, 34% resistência.
func _vet(m: float) -> Dictionary:
	var soma := 90.0e12 * m
	return {"strength": 0.36 * soma, "agility": 0.30 * soma, "endurance": 0.34 * soma}


## Até a prévia da noite do Naufrágio. {} se não pôde ir.
func _ate_previa(gs: Node, atributos: Dictionary) -> Dictionary:
	if not _capuz(gs):
		return {}
	if gs.ronda_ir("world", FIM).is_empty():
		return {}
	_aproximar(gs)
	gs.atributos = atributos.duplicate()
	return gs.briga_previa()


func _noite(gs: Node, atributos: Dictionary, tatica: String = "") -> Dictionary:
	if _ate_previa(gs, atributos).is_empty():
		return {}
	var info: Dictionary = gs.briga_lutar(tatica if tatica != "" else _tatica(gs))
	gs.ronda_voltar()
	return info


## Repete a noite (restaurando o save) até o desfecho pedido: "win", "lose", "win_ch" (venceu e fez o desafio) ou "win_sem" (venceu sem desafio).
func _ate_desfecho(gs: Node, atributos: Dictionary, quer: String, tatica: String = "") -> Dictionary:
	for _i in 80:
		var antes: Dictionary = _bc(gs).duplicate(true)
		var info := _noite(gs, atributos, tatica)
		if info.is_empty():
			return {}
		var p: Dictionary = info.night_prize
		var venceu := bool(p.win)
		if (quer == "win" and venceu) or (quer == "lose" and not venceu) or (quer == "win_ch" and venceu and bool(p.challenge_done)) \
				or (quer == "win_sem" and venceu and not bool(p.challenge_done)):
			return info
		gs.permanente["black_cat"] = antes
		gs.capuz["next_at"] = 0.0
	return {}


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("r10c1_dados")
	var f: Dictionary = gs._final.lutador()
	checar(not f.is_empty() and not bool(f.hidden) and str(f.id) == FIM, "T0: o Naufrágio está ligado (hidden falso)")
	checar(gs._mundo.lutadores().size() == 3 and not gs._mundo.e_mundo(FIM) == false, "T0: fora de `fighters` (3 degraus), mas luta como lutador da chave")
	checar(absf(float(f.strength) - 40.0e12) < 1.0 and absf(float(f.agility) - 18.0e12) < 1.0 and absf(float(f.endurance) - 32.0e12) < 1.0, "40T / 18T / 32T")
	checar(str(f.passive.id) == "adv_mare_cheia" and f.passive.has("tide"), "passiva adv_mare_cheia com o bloco tide validado")
	var t: Dictionary = f.passive.tide
	checar(int(t.start) == 1 and int(t.every) == 3 and absf(float(t.wave_mult) - 2.5) < 1e-9 and absf(float(t.low_s) - 1.8) < 1e-9, "tide: start 1, every 3, ONDA 2,5, maré baixa 1,8 s")
	checar(str(f.challenge.type) == "no_wave" and int(f.preview_samples) == 500 and int(f.step) == 4, "desafio no_wave, prévia de 500, degrau 4")
	checar(float(f.clue.steps[0].wave_mult) == -1.0 and float(f.clue.steps[1].low_s) == 1.5, "pistas: ONDA -1,0 e maré baixa +1,5 s")
	checar(str(f.style.id) == "world_vela" and str(f.trophy.id) == "ancora_interrogacao" and int(f.trophy.slot) == 3, "estilo world_vela e troféu no lugar 3")
	checar(gs._mundo.pistas_max() == 2, "pistas até 2")
	var rq: Dictionary = gs._final.bloco().requires
	checar(str(rq.won) == W3 and int(rq.after_campaigns) == 1, "destrave: Cornélio vencido + 1 campanha")
	_liberar(gs)


# ---------------------------------------------------------------- T1: bloco hidden = jogo de hoje
func _teste_hidden() -> void:
	var gs := _novo("r10c1_hidden")
	gs.ronda_cfg.noites.world["final"] = {}  # o que o RondaData faz com `hidden: true`
	checar(not gs._final.ligado() and gs._final.falta() == "unavailable" and not gs.final_aberto(), "T1: hidden = capítulo desligado")
	checar(gs._mundo.lutador(FIM).is_empty() and not gs._mundo.e_mundo(FIM), "T1: o Naufrágio nem existe como lutador")
	checar(gs._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false))).is_empty(), "T1: nenhum cartão novo")
	checar(gs._mundo.album().size() == 3 and gs._mundo.dossie().size() == 3 and not gs._mundo.resumo().final.visible, "T1: álbum e Dossiê com 3 (como antes)")
	var v: Dictionary = gs._beco.validar_mundo({FIM: {"won": 1, "lost": 0}}, {"career_number": 14, "world_belts": 1}, {VAMPIRO: {"won": 1}}, 150)
	checar(not v.has(FIM), "T1: ficha do final no save é ignorada com o bloco desligado")
	_liberar(gs)
	var g2 := RondaData.carregar()
	checar(not (g2.noites.world.final as Dictionary).is_empty(), "o ronda.json de hoje liga o capítulo final")


# ---------------------------------------------------------------- T2, T3: destrave
func _teste_destrave() -> void:
	var g1 := _novo("r10c1_t2", 0)
	checar(g1._final.falta() == "won" and not g1._final.cartao_visivel(), "T2: Cornélio não vencido = sem cartão CAPÍTULO FINAL")
	checar(g1._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false))).is_empty(), "T2: nenhum cartão do final no quadro")
	checar(g1._mundo.album().size() == 3, "T2: o álbum ainda tem 3 páginas")
	_liberar(g1)
	var g2 := _novo("r10c1_t3", 14)  # venceu o Cornélio NESTA campanha
	checar(g2._final.falta() == "after_campaigns" and not g2.final_aberto(), "T3: Cornélio vencido nesta campanha = trancado (o navio ainda sobe o rio)")
	var cs: Array = g2._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false)))
	checar(cs.size() == 1 and bool(cs[0].locked) and str(cs[0].missing) == "after_campaigns" and str(cs[0].missing_text) == g2.texto_ui("world_final_lock_river"),
		"T3: cartão trancado com world_final_lock_river")
	checar(not g2._mundo.pode_ir(FIM) and g2._ronda.ronda_ir("world", FIM).is_empty(), "T3: sem IR")
	checar(not g2._mundo.tem_noite(), "T3: sem noite no capuz (a chave está fechada e o final trancado)")
	_liberar(g2)
	var g3 := _novo("r10c1_t3b", 13)  # campanha seguinte
	checar(g3._final.falta() == "" and g3.final_aberto() and g3._mundo.pode_ir(FIM), "T3: na campanha seguinte abre")
	checar(g3._mundo.tem_noite() and g3._mundo.modo_chave(), "T3: o capuz volta (por vencer)")
	var cs3: Array = g3._mundo.cartoes().filter(func(x: Dictionary) -> bool: return bool(x.get("final", false)))
	checar(cs3.size() == 1 and not bool(cs3[0].locked) and str(cs3[0].fighter) == FIM and str(cs3[0].card_title) == "CAPÍTULO FINAL", "T3: cartão aberto com o título do capítulo")
	checar(g3._mundo.album().size() == 5 and bool(g3._mundo.album()[4].locked), "álbum: 5 páginas, as 2 novas trancadas")
	checar(g3._mundo.dossie().size() == 4 and str(g3._mundo.dossie()[3].fighter) == FIM and not bool(g3._mundo.dossie()[3].known), "Dossiê: 4ª ficha (ainda desconhecido)")
	checar(g3.capivarao_fala_pendente() == "final_unlock" and g3.capivarao_fala_texto("final_unlock") == g3.texto_ui("capi_final_unlock"), "Capivarão: fala do cartão que abre")
	g3.permanente["black_cat"].world[W3].first_win_campaign = 12
	checar(g3._final.falta() == "", "campanhas depois também abre")
	# campo ausente (Cornélio vencido) no local errado
	g3.local_id = "gym"
	checar(not g3._mundo.pode_ir(FIM) and g3.final_aberto(), "fora do complexo/templo: aberto, mas sem IR")
	_liberar(g3)


# ---------------------------------------------------------------- T5: identidade
func _teste_identidade() -> void:
	var gs := _novo("r10c1_ident")
	var gym := GymData.carregar()
	var jog := [3.0e13, 2.5e13, 3.2e13]
	var neutra := {"id": "adv_mare_cheia", "tide": {"start": 1, "every": 3, "wave_mult": 1.0, "wave_dodge_mult": 1.0, "low_s": 1.8, "low_mult": 1.0}}
	var adv_com: Array = [4.0e13, 1.8e13, 3.2e13, neutra]
	var adv_sem: Array = [4.0e13, 1.8e13, 3.2e13]
	var iguais := 0
	var total := 0
	for ap in ARTES:
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(ap[0]), int(ap[1]))
		for t in gs.lutas.taticas:
			var c1 := m.preparar(jog, adv_com, str(t.id))
			var c2 := m.preparar(jog, adv_sem, str(t.id))
			checar(c1.has("tide") and not c2.has("tide"), "preparar: só quem tem tide ganha o cenário da maré (%s %s)" % [str(ap[0]), str(t.id)]) if int(ap[1]) == 0 else null
			for s in [1, 2, 3, 7, 40, 99, 123]:
				var r1 := RandomNumberGenerator.new()
				r1.seed = s
				var r2 := RandomNumberGenerator.new()
				r2.seed = s
				var a := m.rodar(c1, r1, PackedFloat64Array(), true)
				var b := m.rodar(c2, r2, PackedFloat64Array(), true)
				for k in ["win", "ko", "t_end", "pct_player", "pct_opponent", "round", "draws_used"]:
					pass
				total += 1
				var ok: bool = a.win == b.win and a.ko == b.ko and absf(float(a.pct_player) - float(b.pct_player)) < 1e-12 and absf(float(a.pct_opponent) - float(b.pct_opponent)) < 1e-12 \
					and a.events.size() == b.events.size() and a.draws_used == b.draws_used
				if ok:
					iguais += 1
	checar_igual(iguais, total, "T5: tide com todos os mult 1 = sem tide nas mesmas sementes (%d lutas, os 6 laços)" % total)
	_liberar(gs)


# ---------------------------------------------------------------- T6, T7: a conta da maré e a maré baixa (no registro)
func _teste_conta_e_mare_baixa() -> void:
	var gs := _novo("r10c1_conta")
	var gym := GymData.carregar()
	var jog := [3.6e13, 3.0e13, 3.4e13]
	var adv: Array = gs._final.adv_final(0)
	var ordem_ok := 0
	var luta_n := 0
	var baixa_ok := 0
	var baixa_n := 0
	var ondas_vistas := 0
	var contra_dele := 0
	for ap in ARTES:
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(ap[0]), int(ap[1]))
		for t in gs.lutas.taticas:
			var cen := m.preparar(jog, adv, str(t.id))
			var low_s := float(cen.tide.low_s)
			for s in [1, 2, 3, 4, 5, 6]:
				var rng := RandomNumberGenerator.new()
				rng.seed = s
				var r := m.rodar(cen, rng, PackedFloat64Array(), true)
				luta_n += 1
				var k := 0
				var ondas_t: Array[float] = []
				var bom := true
				for e in r.events:
					if int(e.who) == 1 and not bool(e.counter):
						k += 1
						var deve := (k + 1) % 3 == 0
						if bool(e.wave) != deve:
							bom = false
						if bool(e.wave):
							ondas_t.append(float(e.t))
					elif int(e.who) == 1 and bool(e.counter):
						contra_dele += 1
						if bool(e.wave):
							bom = false
				if bom:
					ordem_ok += 1
				ondas_vistas += ondas_t.size()
				if int(r.waves) != ondas_t.size():
					bom = false
				var ok_baixa := true
				for e in r.events:
					if int(e.who) != 0 or str(e.type) == "dodge":
						continue
					var dentro := false
					for tw in ondas_t:
						if float(e.t) > tw and float(e.t) <= tw + low_s:
							dentro = true
					if bool(e.low_tide) != dentro:
						ok_baixa = false
				baixa_n += 1
				if ok_baixa:
					baixa_ok += 1
	checar_igual(ordem_ok, luta_n, "T6: a ONDA é o 2º, 5º, 8º ataque normal dele; contragolpe não conta (%d lutas, %d ondas, %d contragolpes dele)" % [luta_n, ondas_vistas, contra_dele])
	checar_igual(baixa_ok, baixa_n, "T7: low_tide só nos golpes seus que acertam entre a ONDA e a ONDA + low_s")
	checar(ondas_vistas > 0, "houve ONDAS nas lutas medidas")
	_liberar(gs)


# ---------------------------------------------------------------- T8, T9: táticas e jeitos (o tide resolvido, exato)
func _mare(gs: Node, art: String, n: int, tatica: String, pistas_n: int = 0) -> Dictionary:
	var gym := GymData.carregar()
	var m := Luta.new(gs.lutas)
	m.passiva = _passiva(gym, art, n)
	return m.preparar([3.0e13, 3.0e13, 3.0e13], gs._final.adv_final(pistas_n), tatica).tide


func _perto(a: float, b: float) -> bool:
	return absf(a - b) < 1e-9


func _teste_taticas_e_jeitos() -> void:
	var gs := _novo("r10c1_taticas")
	var d := _mare(gs, "", 0, "defensive")
	checar(_perto(d.wave_mult, 1.25) and _perto(d.low_mult, 1.0) and _perto(d.wave_dodge, 0.35), "T8: DEFENSIVO aguenta (ONDA x1,25, maré baixa x1)")
	var c := _mare(gs, "", 0, "counter")
	checar(_perto(c.wave_mult, 2.5) and _perto(c.low_mult, 2.0) and _perto(c.wave_dodge, 0.7), "T8: CONTRA-ATAQUE esquiva a ONDA (x0,7) e pune (x2)")
	var a := _mare(gs, "", 0, "aggressive")
	checar(_perto(a.wave_mult, 2.5) and _perto(a.low_mult, 2.0) and _perto(a.wave_dodge, 0.35) and _perto(a.low_s, 1.8), "T8: AGRESSIVO leva a ONDA inteira e aposta na maré baixa")
	var ca := _mare(gs, "muay_thai", 1, "aggressive")
	checar(_perto(ca.wave_mult, 1.5) and _perto(ca.low_mult, 2.4), "T9: Canela AGR: ONDA x1,5, maré baixa x2,4")
	var cg := _mare(gs, "boxing", 2, "counter")
	checar(_perto(cg.wave_mult, 2.75) and _perto(cg.low_mult, 2.4) and _perto(cg.wave_dodge, 0.56), "T9: Contragolpista CON: x2,75, x2,4, esquiva 0,28 x 2")
	checar(_perto(_mare(gs, "boxing", 2, "aggressive").wave_dodge, 0.28), "T9: Contragolpista AGR: esquiva 0,28")
	var cl := _mare(gs, "muay_thai", 2, "aggressive")
	var pc := _mare(gs, "bjj", 2, "aggressive")
	checar(_perto(cl.wave_mult, 3.25) and _perto(pc.wave_mult, 2.875), "T9: Clinch x1,3 e Por cima x1,15 na ONDA")
	checar(_perto(_mare(gs, "boxing", 1, "aggressive").wave_mult, 2.5) and _perto(_mare(gs, "bjj", 1, "aggressive").wave_mult, 2.5), "T9: Mão rápida e Finalização = os de base")
	# pistas (T12, números)
	var p1 := _mare(gs, "", 0, "aggressive", 1)
	checar(_perto(p1.wave_mult, 1.5) and _perto(p1.low_s, 1.8), "pista 1: ONDA 2,5 -> 1,5")
	var p2 := _mare(gs, "", 0, "aggressive", 2)
	checar(_perto(p2.wave_mult, 1.5) and _perto(p2.low_s, 3.3), "pista 2: maré baixa 1,8 -> 3,3 s")
	var p3 := _mare(gs, "muay_thai", 1, "defensive", 2)
	checar(p3.wave_mult >= 0.5 - 1e-9 and _perto(p3.wave_mult, 1.0 * 0.5), "piso: ONDA antes da tática nunca abaixo de 1 (Canela 1,5-1 = 0,5 -> piso 1; DEF x0,5)")
	_liberar(gs)


# ---------------------------------------------------------------- T15: plano B nunca entra
func _teste_plano_b() -> void:
	var gs := _novo("r10c1_planob")
	var gym := GymData.carregar()
	gs.motor.passiva = gym.arte("boxing").get("passive").duplicate(true)
	gs.segunda_arte = "muay_thai"
	gs.motor_b = Luta.new(gs.lutas)
	gs.motor_b.passiva = gym.arte("muay_thai").get("passive").duplicate(true)
	var adv: Array = gs._final.adv_final(1)
	checar(not gs._linhagem.usa_b(adv) and not gs._linhagem.trava_os_dois(adv), "T15: ele não trava: o plano B nunca entra")
	var jog := [3.6e13, 3.0e13, 3.4e13]
	for t in gs.lutas.taticas:
		checar(gs._linhagem.motor_para(adv, str(t.id), jog) == gs.motor, "T15: a luta e a prévia usam o motor principal (%s)" % str(t.id))
	gs.motor.passiva = {}
	gs.segunda_arte = ""
	gs.motor_b = null
	_liberar(gs)


# ---------------------------------------------------------------- T12: perder, pistas e prévia
func _teste_derrotas_e_pistas() -> void:
	var gs := _novo("r10c1_perder", 12)
	var gym := GymData.carregar()
	gs.motor.passiva = gym.arte("muay_thai").get("passive").duplicate(true)
	var previa0: Dictionary = _ate_previa(gs, PEQUENO)
	checar(not previa0.is_empty() and int(previa0.preview_n) == 500 and previa0.has("tide_line") and str(previa0.night) == "world", "prévia: 500 sementes e a linha da maré")
	var t: Dictionary = previa0.tide_by_tactic
	checar(t.size() == 3 and _perto(float(t.aggressive.wave_mult), 1.5) and _perto(float(t.aggressive.low_mult), 2.4), "prévia: as 3 táticas lado a lado (Canela AGR 1,5 / 2,4)")
	checar(not bool(previa0.river_seen) and bool(previa0.moment.river_s_now == 6.0), "a 1ª vez: entrada longa (6 s)")
	gs.ronda_concluir()  # SAIR: nada gravado
	checar(gs.ronda_ativa == "" and _ficha(gs).is_empty(), "SAIR da prévia fecha a noite sem gravar")
	var info := {}
	for i in 3:
		gs.capuz["next_at"] = 0.0
		info = _noite(gs, PEQUENO)
		checar(not info.is_empty() and not bool(info.night_prize.win), "derrota %d" % (i + 1))
		if i == 0:
			checar(int(info.night_prize.clue_new) == 1 and int(_ficha(gs).clues) == 1 and str(info.night_prize.reason_id) == "final_wave", "1ª derrota: 1 pista e o motivo da ONDA")
			checar(str(info.night_prize.ally_id) == "final_loss" or str(info.night_prize.ally_id) != "", "o Capivarão fala na derrota")
		if i == 2:
			checar(int(_ficha(gs).clues) == 2 and int(info.night_prize.clue_new) == 0, "3ª derrota: pistas ficam em 2")
	checar(int(_ficha(gs).lost) == 3 and int(_ficha(gs).won) == 0, "ficha: 3 derrotas, nenhuma vitória")
	var pv: Dictionary = _ate_previa(gs, PEQUENO)
	checar(_perto(float(pv.tide_by_tactic.aggressive.low_s), 3.3) and _perto(float(pv.tide_by_tactic.aggressive.wave_mult), 1.0), "T12: 2 pistas na prévia (maré baixa 3,3 s; ONDA 0,5 -> piso 1)")
	checar(str(pv.clue_effect_line) == gs.texto_ui("night_final_clue_effect_2") and bool(pv.river_seen), "T12: efeito da pista na prévia; a entrada já é a curta")
	checar(_perto(float(pv.moment.river_s_now), 2.0), "entrada curta (2 s) depois da 1ª luta")
	gs.ronda_concluir()
	gs.motor.passiva = {}
	_liberar(gs)
	# T17: SAIR não grava
	var g2 := _novo("r10c1_sair")
	var antes := str(_bc(g2).world)
	if _capuz(g2) and not g2.ronda_ir("world", FIM).is_empty():
		_aproximar(g2)
		g2.ronda_concluir()
	checar(str(_bc(g2).world) == antes, "T17: sair antes do LUTAR não grava nada")
	_liberar(g2)


# ---------------------------------------------------------------- T13, T14: vencer, prêmios e desafio
func _teste_vitoria_e_desafio() -> void:
	var gs := _novo("r10c1_vitoria", 12)
	var info := _ate_desfecho(gs, _vet(1.6), "win_sem")
	checar(not info.is_empty(), "venceu sem cumprir o desafio (alguma ONDA acertou)")
	if not info.is_empty():
		var p: Dictionary = info.night_prize
		checar(int(_ficha(gs).won) == 1 and int(_ficha(gs).first_win_campaign) == 14 and not bool(_ficha(gs).challenge), "ficha: 1 vitória na campanha 14, sem desafio")
		checar(int(info.wave_hits) > 0 and int(p.wave_hits) == int(info.wave_hits), "o resultado traz waves e wave_hits")
		checar(p.comic_new == ["comic_w4", "comic_final"] and bool(p.cover_stamp_new) and str(p.cover_stamp.text) == "FIM DA LENDA", "prêmio: 2 páginas e o carimbo FIM DA LENDA")
		checar(str(p.trophy_new) == "normal" and int(p.trophy.slot) == 3 and bool(p.press_title_new) and str(p.menu_layer) == "mastro_vela", "prêmio: troféu normal no lugar 3, título e camada do menu")
		var al: Array = gs._mundo.album()
		checar(al.size() == 5 and not bool(al[3].locked) and not bool(al[4].locked) and str(al[4].id) == "comic_final" and not bool(al[3].rare), "álbum: comic_w4 e comic_final liberadas; a final é a última")
		checar(str(gs._mundo.album_capa().get("stamp", {}).get("id", "")) == "fim_da_lenda", "a capa ganha o carimbo")
		var tr: Array = gs._beco.esconderijo().trophies
		checar(str(tr[3].state) == "normal" and str(tr[3].id) == "ancora_interrogacao", "prateleira: âncora no lugar 3")
		checar(not gs._beco.estilo_liberado("world_vela"), "sem o desafio, o estilo world_vela não abre")
		checar(gs._mundo.tem_noite() and gs._beco.so_desafio(FIM), "T13: só com o desafio pendente o capuz continua")
		checar(bool(gs._mundo.dossie()[3].known) and int(gs._mundo.dossie()[3].won) == 1, "Dossiê: ficha conhecida")
		checar(gs._final.fala_pendente() != "", "Capivarão: há fala do final pendente depois da vitória")
		checar(not gs.marco("night_final_fought") == false, "marco da 1ª luta (fala do Osmar) gravado")
		for k in ["final_unlock", "clue_" + FIM, "final_seen", "final_win", "final_album_end"]:
			gs.capivarao_fala_dita(k)
		checar(gs._final.fala_pendente() == "", "falas ditas: nenhuma pendente")
		# T14: desafio
		var r := _ate_desfecho(gs, _vet(2.5), "win_ch")
		checar(not r.is_empty() and bool(_ficha(gs).challenge) and int(_ficha(gs).won) == 2, "T14: vencer com wave_hits 0 cumpre o desafio")
		if not r.is_empty():
			checar(str(r.night_prize.trophy_new) == "rare" and str(r.night_prize.comic_rare_new) == "comic_w4" and int(r.night_prize.wave_hits) == 0, "T14: troféu raro e página rara")
			checar(gs._beco.estilo_liberado("world_vela") and str(gs._beco.esconderijo().trophies[3].state) == "rare", "T14: estilo world_vela e âncora dourada")
			checar(bool(gs._mundo.album()[3].rare), "T14: comic_w4 vira a versão rara")
			checar(not gs._mundo.tem_noite(), "T13: vencido com desafio: o capuz não volta mais por ele")
	_liberar(gs)
	# vitória com GRANDE: nenhuma ONDA acerta (ele cai antes) = desafio na hora
	var g2 := _novo("r10c1_grande", 12)
	var i2 := _noite(g2, GRANDE)
	checar(not i2.is_empty() and bool(i2.night_prize.win) and bool(i2.night_prize.challenge_done) and int(i2.wave_hits) == 0, "vencer antes de qualquer ONDA = desafio")
	_liberar(g2)


# ---------------------------------------------------------------- T16: save sujo
func _teste_save_sujo() -> void:
	var gs := _novo("r10c1_sujo", 0)
	var rr := {"career_number": 14, "world_belts": 1}
	var v: Dictionary = gs._beco.validar_mundo({FIM: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false, "clues": 9}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(v.has(FIM) and int(v[FIM].clues) == 2, "T16: clues 9 = 2")
	checar(v.has(W3) and int(v[W3].won) == 1 and v.has(W2) and int(v[W2].won) == 1 and v.has(W1) and int(v[W1].won) == 1, "T16: final vencido sem w3: conserta w3, w2 e w1")
	var v2: Dictionary = gs._beco.validar_mundo({FIM: {"won": "x", "lost": [], "clues": "muitas", "challenge": "sim"}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(not v2.has(FIM) or (int(v2[FIM].won) == 0 and not bool(v2[FIM].challenge)), "T16: tipos errados = padrão")
	var v3: Dictionary = gs._beco.validar_mundo({FIM: {"won": 0, "lost": 2, "clues": 1, "challenge": true}}, rr, {VAMPIRO: {"won": 1}}, 150)
	checar(v3.has(FIM) and not bool(v3[FIM].challenge), "T16: desafio sem vitória é descartado")
	var f: Dictionary = gs._beco._ficha(FIM)
	checar(f.keys().size() == 5 and f.has("clues"), "a ficha é a de sempre ({won, lost, first_win_campaign, challenge, clues})")
	_liberar(gs)


# ---------------------------------------------------------------- T4: casos exatos do simulador
func _iguais(a: Variant, b: Variant) -> bool:
	if a is Dictionary and b is Dictionary:
		for k in a:
			if str(k) != "_doc" and (not b.has(k) or not _iguais(a[k], b[k])):
				return false
		return true
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 1e-9
	return a == b


func _teste_python_exato() -> void:
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase10c1_casos.json"))
	if not (cj is Dictionary):
		checar(false, "tests/data/fase10c1_casos.json existe")
		return
	var gs := _novo("r10c1_casos")
	var gym := GymData.carregar()
	var casos: Array = cj.casos
	var ok_tide := 0
	var ok_ch := 0
	var ok_tot := 0
	var soma := 0.0
	var soma_ch := 0.0
	var primeira := ""
	var rng := RandomNumberGenerator.new()
	for c in casos:
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(c.art), int(c.passive))
		gs.motor.passiva = m.passiva
		var adv: Array = gs._final.adv_final(int(c.clues))
		var tat := str(c.tactic)
		var cen := m.preparar(c.player, adv, tat)
		var td: Dictionary = c.tide
		var ta: Dictionary = td.tactics.get(tat, {})
		var t: Dictionary = cen.tide
		var bom: bool = absf(float(adv[0]) - float(c.opp[0])) < 1.0 and absf(float(adv[1]) - float(c.opp[1])) < 1.0 and absf(float(adv[2]) - float(c.opp[2])) < 1.0 \
			and _perto(t.wave_mult, float(td.wave_mult) * float(ta.get("wave_mult", 1.0))) and _perto(t.low_mult, float(td.low_mult) * float(ta.get("low_mult", 1.0))) \
			and _perto(t.wave_dodge, float(td.wave_dodge_mult) * float(ta.get("wave_dodge_mult", 1.0))) and _perto(t.low_s, float(td.low_s)) \
			and int(t.start) == int(td.start) and int(t.every) == int(td.every)
		if bom:
			ok_tide += 1
		elif primeira == "":
			primeira = "tide %s %d/%s %d pistas %s: %s vs %s" % [str(c.art), int(c.passive), tat, int(c.clues), str(c.type), str(t), str(td)]
		var w := 0
		var cw := 0
		for s in range(1, 201):
			rng.seed = s
			var r := m.rodar(cen, rng, PackedFloat64Array(), false)
			if bool(r.win):
				w += 1
				if int(r.wave_hits) == 0:
					cw += 1
		var d1 := absf(float(w) / 200.0 - float(c.chance_200))
		var d2 := absf(float(cw) / 200.0 - float(c.challenge_200))
		soma += d1
		soma_ch += d2
		if d1 <= 0.15:
			ok_tot += 1
		elif primeira == "":
			primeira = "%s %d %s %d pistas: chance %.2f" % [str(c.art), int(c.passive), tat, int(c.clues), d1]
		if d2 <= 0.15:
			ok_ch += 1
	gs.motor.passiva = {}
	checar_igual(ok_tide, casos.size(), "T4: o `tide` resolvido (GDScript) = o do simulador nos %d casos%s" % [casos.size(), "" if primeira == "" else " (1a falha: " + primeira + ")"])
	checar_igual(ok_tot, casos.size(), "T4: chance_200 a no máximo 15 pontos em cada caso")
	checar_igual(ok_ch, casos.size(), "T4: challenge_200 a no máximo 15 pontos em cada caso")
	checar(soma / float(casos.size()) <= 0.04 and soma_ch / float(casos.size()) <= 0.04, "T4: diferença média %.3f (chance) e %.3f (desafio), no máximo 0,04" % [soma / float(casos.size()), soma_ch / float(casos.size())])
	_liberar(gs)


# ---------------------------------------------------------------- T10: prévia honesta (500 sementes contra 1.000 lutas novas)
func _teste_previa_honesta() -> void:
	var gs := _novo("r10c1_honesta")
	var gym := GymData.carregar()
	var jog := [0.36 * 84.0e12, 0.30 * 84.0e12, 0.34 * 84.0e12]
	var pior := 0.0
	var rng := RandomNumberGenerator.new()
	var piores := ""
	for ap in ARTES:
		if int(ap[1]) == 0:
			continue
		var m := Luta.new(gs.lutas)
		m.passiva = _passiva(gym, str(ap[0]), int(ap[1]))
		gs.motor.passiva = m.passiva
		var melhor := ""
		var mp := -1.0
		for t in gs.lutas.taticas:
			var pv: Dictionary = gs.chance_final(jog, str(t.id), 500, 0)
			if float(pv.chance) > mp:
				mp = float(pv.chance)
				melhor = str(t.id)
		var adv: Array = gs.adv_final(0)
		var cen := m.preparar(jog, adv, melhor)
		var w := 0
		for s in range(100001, 101001):
			rng.seed = s
			if bool(m.rodar(cen, rng, PackedFloat64Array(), false).win):
				w += 1
		var dif := absf(float(w) / 1000.0 - mp)
		if dif > pior:
			pior = dif
			piores = "%s %d %s: prévia %.3f real %.3f" % [str(ap[0]), int(ap[1]), melhor, mp, float(w) / 1000.0]
		checar(mp > 0.05 and mp < 0.95, "T10: prévia plausível (%s %d: %.0f%%, %s)" % [str(ap[0]), int(ap[1]), 100.0 * mp, melhor])
	gs.motor.passiva = {}
	checar(pior <= 0.05, "T10: prévia de 500 a no máximo 5 pontos da luta real (pior: %s)" % piores)
	_liberar(gs)
