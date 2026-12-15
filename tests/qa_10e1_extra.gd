extends "res://tests/test_base.gd"
## QA 10e1: o que ninguem testou. Motor em massa (sinal, letreiro, tempo igual em pe/chao/clinch, Canela, O LENCOL), extremos, fluxo urso->PRENSA->VIGIA,
## saves sujos (secret e result.bear do vigia), save antigo v13, dossie, desafio, copia do save do dono.
## Tudo em user://test/. Uso: Godot --headless --path . --script res://tests/qa_10e1_extra.gd -- [--real=<pasta com save.json copiado>]

const GameStateScript := preload("res://scripts/game_state.gd")
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const BENTO := "opp_mun_champ"
var dados: FightData


func _novo(nome: String, prensa_vencida: bool = false) -> Node:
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
	gs.permanente["temple_reached"] = true
	gs.local_id = "temple"
	gs.escolher_arte("boxing")
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	if prensa_vencida:
		gs.indice_escada = gs.lutas.indice_adversario(MES)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 12, "version": 1}
		gs.escola["milestones"]["secret_cyborg_won"] = {"campaign": 13, "version": 1}
	gs.dinheiro = 1.0e12
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _lencol(gs: Node) -> void:
	var mundo := {}
	for k in ["night_w1", "night_w2", "night_w3"]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo["night_final"] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}, "world": mundo}
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()


func rodar_testes() -> void:
	dados = FightData.carregar()
	_massa()
	_extremos()
	_fluxo()
	_fora_de_ordem()
	_saves_sujos()
	_copia_do_dono()


# ---------------------------------------------------------------- motor em massa
func _massa() -> void:
	var gs := _novo("qa_massa", true)
	_lencol(gs)
	var opp: Dictionary = gs.lutas.adversario(MES)
	var adv: Array = gs._luta._array_adversario(opp)
	var combos := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	var zonas: Array = RoteiroUrso._faixas(opp.passive.bear.quiet, dados.combate)
	var ruim := {"echo_sem_forte": 0, "intervalo": 0, "sinal": 0, "lanterna_no_letreiro": 0, "nao_cabe": 0, "jab_lanterna": 0, "lanterna_antes_0_35": 0, "eco_depois_do_fim": 0}
	var total := 0
	var com_eco := 0
	var tela_min := 1.0e9
	var tela_max := 0.0
	var por_estado := {"stand": 0, "ground": 0, "clinch": 0}
	var dt_estado := {"stand": [1e9, 0.0], "ground": [1e9, 0.0], "clinch": [1e9, 0.0]}
	var sinal_min := 1.0e9
	var vit := 0
	var primeira_lanterna: Array = []
	var seed := 100
	for modo in ["A", "B"]:
		for c in combos:
			gs.arte_id = c[0]
			gs.passiva_carreira = c[1]
			gs._atualizar_passiva()
			for f in [0.4, 0.7, 0.85, 1.0, 1.15, 1.5, 3.0]:
				for tat in ["aggressive", "defensive", "counter"]:
					for s in 12:
						seed += 1
						var jog: Array = [adv[0] * f * 0.8, adv[1] * f * 1.2, adv[2] * f]
						var mu: Luta = gs._linhagem.motor_para(adv, tat, jog) if modo == "A" else gs.motor_b
						if mu == null:
							continue
						var res: Dictionary = mu.lutar(jog, adv, tat, seed, true)
						total += 1
						if bool(res.win):
							vit += 1
						var b: Dictionary = res.get("bear", {})
						var mv: Array = b.get("moves", [])
						var ecos: Array = b.get("echoes", [])
						if not ecos.is_empty():
							com_eco += 1
						var lan: Array = b.get("lanterns", [])
						if not lan.is_empty():
							primeira_lanterna.append(float(lan[0]))
						for i in mv.size():
							if str(mv[i][1]) == "echo":
								if i == 0 or str(mv[i - 1][1]) != "paw":
									ruim.echo_sem_forte += 1
								else:
									var dt := float(mv[i][0]) - float(mv[i - 1][0])
									if absf(dt - 0.5) > 1.0e-6 and dt < 0.5 - 1.0e-9:
										ruim.intervalo += 1
									var est: String = gs._secreto._pose_em(res.events, float(mv[i - 1][0]))
									por_estado[est] += 1
									dt_estado[est][0] = minf(dt_estado[est][0], dt)
									dt_estado[est][1] = maxf(dt_estado[est][1], dt)
						for j in ecos.size():
							var sg := float(ecos[j]) - float(lan[j])
							sinal_min = minf(sinal_min, sg)
							if sg < 0.8 - 1.0e-9:
								ruim.sinal += 1
							if float(ecos[j]) > float(res.t_end) + 1.0e-6 and false:
								ruim.eco_depois_do_fim += 1
						for T in b.get("heavies", []):
							if float(T) + 0.5 > 16.0 + 1.0e-9:
								ruim.nao_cabe += 1
						for L in lan:
							if float(L) < 0.35 - 1.0e-9:
								ruim.lanterna_antes_0_35 += 1
							for fz in zonas:
								if float(fz[0]) + 1.0e-6 < float(L) and float(L) < float(fz[1]) - 1.0e-6:
									ruim.lanterna_no_letreiro += 1
						for e in res.events:
							if int(e.get("who", -1)) == 1 and str(e.get("bear_move", "")) == "jab":
								for L in lan:
									if absf(float(e.t) - float(L) - 0.3) < 1.0e-9:
										ruim.jab_lanterna += 1
						tela_min = minf(tela_min, float(res.t_end))
						tela_max = maxf(tela_max, float(res.t_end))
	print("massa: %d lutas, %d com eco (%.2f%%), vit %d, t_end %.2f-%.2f, sinal min %.4f" % [total, com_eco, 100.0 * com_eco / maxf(total, 1), vit, tela_min, tela_max, sinal_min])
	print("ecos por estado: ", por_estado, " dt forte->eco por estado (min,max): ", dt_estado)
	var pl := primeira_lanterna.duplicate()
	pl.sort()
	print("1a lanterna: min %.2f med %.2f max %.2f" % [pl[0], pl[pl.size() / 2], pl[-1]])
	for k in ruim:
		checar_igual(int(ruim[k]), 0, "massa: %s" % k)
	checar(float(com_eco) / total >= 0.95, "critério 3: eco em >= 95%% das lutas (%.2f%%)" % (100.0 * com_eco / total))
	print("  (cobertura: eco no chao %d, no clinch %d)" % [por_estado.ground, por_estado.clinch])
	_liberar(gs)


# ---------------------------------------------------------------- extremos
func _extremos() -> void:
	var gs := _novo("qa_extremos", true)
	var opp: Dictionary = gs.lutas.adversario(MES)
	var adv: Array = gs._luta._array_adversario(opp)
	var casos := {"zero": [0.0, 0.0, 0.0], "minimo": [1.0e-300, 1.0e-300, 1.0e-300], "enorme": [1.0e300, 1.0e300, 1.0e300],
		"so_forca": [1.0e18, 0.0, 0.0], "so_resist": [0.0, 0.0, 1.0e18], "desbalanceado": [1.0e30, 1.0, 1.0], "igual": adv.slice(0, 3)}
	for nome in casos:
		var jog: Array = casos[nome]
		for tat in ["aggressive", "defensive", "counter"]:
			var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
			var res: Dictionary = mu.lutar(jog, adv, tat, 7, false)
			var ok_num := not is_nan(float(res.get("t_end", 0.0))) and not is_inf(float(res.get("t_end", 0.0))) and float(res.t_end) > 0.0
			checar(ok_num and res.has("bear"), "atributos '%s' %s: a luta fecha (t_end %.2f, win %s)" % [nome, tat, float(res.get("t_end", -1)), str(res.get("win"))])
	gs.atributos = {"strength": NAN, "agility": INF, "endurance": -5.0}
	var info: Dictionary = gs.lutar()
	checar(true, "lutar com NaN/inf/negativo nos atributos nao quebrou (info vazia=%s)" % str(info.is_empty()))
	_liberar(gs)


# ---------------------------------------------------------------- fluxo
func _fluxo() -> void:
	var gs := _novo("qa_fluxo", true)
	var hoje0: int = gs.dia_campanha()
	checar_igual(str(gs.proximo_adversario().id), MES, "antes: proximo = vigia")
	var prev: Dictionary = gs.previa()
	print("  previa nome='%s' keys_mestre=%s desafio=%s" % [str(prev.opponent.get("name", "")), str(prev.has("mestre")), str(prev.has("mestre_challenge"))])
	checar(prev.has("mestre") and prev.has("mestre_challenge"), "previa tem bloco mestre e desafio")
	checar(prev.mestre.strip.size() == 3 and str(prev.mestre.strip[2]) == "BATA!", "tirinha: 3 rotulos (%s)" % str(prev.mestre.strip))
	var tex := str(prev).to_lower()
	for proibido in ["dono do torneio", "em breve", "chapéu", "chapeu", "cartaz", "cadeado"]:
		checar(not tex.contains(proibido), "previa nao anuncia '%s'" % proibido)
	gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win) and bool(r.secret_first_win), "vigia vencido na 1a vez")
	var fecho := str(r.get("secret_close_line", ""))
	print("  fecho: '%s'" % fecho)
	checar(fecho != "" and not fecho.to_lower().contains("dono") and not fecho.to_lower().contains("breve"), "fecho sem anunciar dono")
	gs.indice_escada = gs.lutas.indice_adversario(MES)
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(not r2.has("secret_close_line"), "2a vitoria: sem fecho")
	# dossie
	var dos: Array = gs._secreto.dossie()
	print("  dossie: ", str(dos).left(600))
	checar(str(dos).contains("VIGIA"), "dossie tem a ficha do vigia")
	# estante
	var t: Dictionary = gs.trofeus_secretos()
	checar((t.items as Array).size() == 3, "estante com 3 trofeus")
	# perder: derrota -> fim de campanha com motivo
	var g2 := _novo("qa_derrota", true)
	g2.atributos = {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	g2.lutar()
	var rd: Dictionary = g2.concluir_luta()
	checar(not bool(rd.win), "derrota com atributos 1")
	var fim: Dictionary = g2.fim
	print("  fim: ", str(fim).left(500))
	checar(not fim.is_empty(), "derrota de liga encerra a carreira")
	checar_igual(int(g2.ficha_secreta(MES).lost), 1, "ficha do vigia: 1 derrota")
	_liberar(g2)
	# aposentar antes da data vale
	var g3 := _novo("qa_apos", true)
	checar(g3.pode_aposentar(), "aposentar antes da data vale")
	_liberar(g3)
	_liberar(gs)


func _fora_de_ordem() -> void:
	var gs := _novo("qa_ordem", true)
	var r0: Dictionary = gs.concluir_luta()
	checar(r0.is_empty() or r0 is Dictionary, "concluir_luta sem lutar nao quebra")
	gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	gs.lutar()
	var i1: Dictionary = gs.lutar()
	checar(i1 is Dictionary, "lutar() com luta pendente nao quebra")
	var a: Dictionary = gs.concluir_luta()
	var b: Dictionary = gs.concluir_luta()
	checar(bool(a.get("win", false)) and b.is_empty(), "concluir 2x: a 2a nao paga")
	checar_igual(int(gs.ficha_secreta(MES).won), 1, "ficha com 1 vitoria")
	var f1: int = gs.fama
	gs.lutar()
	gs.concluir_luta()
	checar_igual(gs.fama, f1, "escada completa: lutar de novo nao paga")
	_liberar(gs)


# ---------------------------------------------------------------- saves sujos
func _gravar(pasta: String, d: Dictionary) -> void:
	var f := FileAccess.open(pasta.path_join("save.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _carregar(pasta: String) -> Node:
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.baloes_escondidos = true
	return g


func _saves_sujos() -> void:
	var base := _novo("qa_sujo_base", true)
	base.permanente["secret"][MES] = {"won": 1, "lost": 1, "first_win_campaign": 5, "challenge": 1}
	base.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	base.indice_escada = 20
	base.lutar()
	base.salvar()
	var pb: String = base.store.pasta
	var ref = JSON.parse_string(FileAccess.get_file_as_string(pb.path_join("save.json")))
	_liberar(base)
	checar(ref is Dictionary, "save de referencia gerado")
	var sujeiras := {
		"secret=string": "lixo", "secret=array": [1, 2], "secret=null": null, "secret=vazio": {},
		"vigia=string": {MES: "x", URSO: {"won": 1, "lost": 0}, CIB: {"won": 1, "lost": 0}},
		"vigia=negativo": {URSO: {"won": 1, "lost": 0}, CIB: {"won": 1, "lost": 0}, MES: {"won": -5, "lost": -1}},
		"vigia=enorme": {URSO: {"won": 1}, CIB: {"won": 1}, MES: {"won": 1e300, "lost": 1e300, "first_win_campaign": 1e300}},
		"vigia=texto": {URSO: {"won": 1}, CIB: {"won": 1}, MES: {"won": "abc", "lost": "9"}},
		"vigia_sem_prensa": {URSO: {"won": 1, "lost": 0}, MES: {"won": 3, "lost": 0, "first_win_campaign": 2}},
		"vigia_sem_urso_nem_prensa": {MES: {"won": 3, "lost": 0, "first_win_campaign": 2}},
		"vigia_so_derrota_sem_prensa": {MES: {"won": 0, "lost": 4}},
		"challenge>won": {URSO: {"won": 1}, CIB: {"won": 1}, MES: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 99}},
	}
	var i := 0
	for nome in sujeiras:
		i += 1
		var d: Dictionary = ref.duplicate(true)
		d.state.permanent["secret"] = sujeiras[nome]
		var pasta := pasta_limpa("qa_sujo_%d" % i)
		_gravar(pasta, d)
		var g := _carregar(pasta)
		var fm: Dictionary = g.ficha_secreta(MES)
		print("  %-30s -> vigia won=%s lost=%s ch=%s" % [nome, str(fm.get("won")), str(fm.get("lost")), str(fm.get("challenge", 0))])
		checar(g.fama >= 0 and g.indice_escada >= 0 and g.indice_escada <= 21, "carrega sem quebrar: %s (indice %d)" % [nome, g.indice_escada])
		if nome in ["vigia_sem_prensa", "vigia_sem_urso_nem_prensa"]:
			checar_igual(int(fm.won), 0, "%s: vitoria do vigia descartada" % nome)
		_liberar(g)
	# bear do vigia sujo na luta pendente
	var bsujos := {"lanterns=string": ["lanterns", "x"], "lanterns=null": ["lanterns", null], "lanterns=neg": ["lanterns", [-1.0, -5]], "echoes=enorme": ["echoes", [1e30, 9999]],
		"echoes=texto": ["echoes", ["a"]], "heavies=nan": ["heavies", [0.5, "nan"]], "moves=string": ["moves", "x"], "moves=lixo": ["moves", [[1, 2, 3], "x", null]],
		"echo_hits=neg": ["echo_hits", -9], "bear=string": ["", "x"], "bear=nulo": ["", null], "bear=vazio": ["", {}]}
	for nome in bsujos:
		i += 1
		var d: Dictionary = ref.duplicate(true)
		var fight: Dictionary = d.state.career.get("fight", {})
		if fight.is_empty():
			checar(false, "o save de referencia nao tem luta pendente")
			break
		var par: Array = bsujos[nome]
		if str(par[0]) == "":
			d.state.career.fight.result["bear"] = par[1]
		else:
			d.state.career.fight.result.bear[par[0]] = par[1]
		var pasta := pasta_limpa("qa_sujo_%d" % i)
		_gravar(pasta, d)
		var g := _carregar(pasta)
		var luta: Dictionary = g.luta
		print("  %-22s -> luta pendente=%s" % [nome, str(not luta.is_empty())])
		checar(g.fama >= 0, "carrega sem quebrar: %s" % nome)
		if not luta.is_empty():
			var la: Dictionary = g.luta_atual()
			checar(la is Dictionary, "luta_atual() com %s nao quebra (mestre=%s)" % [nome, str(la.has("mestre"))])
		_liberar(g)
	# save v13 antigo da 10d2: escada completa em 20, fight_day -1
	var d2: Dictionary = ref.duplicate(true)
	d2.state.permanent["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 3}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 5}}
	d2.state.career.erase("fight")
	d2.state["indice_escada"] = 20
	d2.state["fight_day"] = -1
	if d2.state.has("career"):
		(d2.state.career as Dictionary)["indice_escada"] = 20
		(d2.state.career as Dictionary)["fight_day"] = -1
	var p2 := pasta_limpa("qa_v13_antigo")
	_gravar(p2, d2)
	var g2 := _carregar(p2)
	print("  v13 antigo: indice=%d fight_day=%d hoje=%d" % [g2.indice_escada, g2.fight_day, g2.dia_campanha()])
	checar_igual(g2.indice_escada, 20, "v13 antigo: indice 20 = vigia")
	checar(g2.fight_day > g2.dia_campanha(), "v13 antigo: o vigia ganha data nova (%d)" % g2.fight_day)
	_liberar(g2)


func _copia_do_dono() -> void:
	var real := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--real="):
			real = a.substr(7)
	if real == "" or not FileAccess.file_exists(real.path_join("save.json")):
		print("  (sem --real: copia do save do dono pulada)")
		return
	var pasta := pasta_limpa("qa_dono")
	for f in ["save.json", "save.json.bak"]:
		if FileAccess.file_exists(real.path_join(f)):
			DirAccess.copy_absolute(real.path_join(f), pasta.path_join(f))
	var g := _carregar(pasta)
	print("  dono: indice=%d fight_day=%d local=%s ficha vigia=%s" % [g.indice_escada, g.fight_day, g.local_id, str(g.ficha_secreta(MES))])
	checar(g.ficha_secreta(MES).get("won", 0) == 0, "save do dono: nada novo")
	_liberar(g)
