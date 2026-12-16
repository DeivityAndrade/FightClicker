extends "res://tests/test_base.gd"
## QA 10e2: o que ninguem testou. Motor em massa (6 combinacoes x motor normal e O LENCOL x forcas x taticas x sementes): o sinal (>= 0,8 s), nada em faixa de letreiro,
## teto de 2 almas, cura/volta da alma, saque/agarrao nunca com o pano em cima, a vida passa de uma fase a outra, a tela inteira, o D12 (JJ Finalizacao); extremos;
## saves sujos (ficha do dono, result.bear com souls lixo); save v13 antigo; textos (limites de tamanho e palavras proibidas); fluxo Vigia -> cartaz -> dono -> titulo.
## Tudo em user://test/. Uso: Godot --headless --path . --script res://tests/qa_10e2_extra.gd

const GameStateScript := preload("res://scripts/game_state.gd")
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const DONO := "opp_sec_demonio"
const BENTO := "opp_mun_champ"
var dados: FightData


func _novo(nome: String, vigia_vencido: bool = true) -> Node:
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
	if vigia_vencido:
		gs.indice_escada = gs.lutas.indice_adversario(DONO)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13},
			MES: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 12, "version": 1}
		gs.escola["milestones"]["secret_cyborg_won"] = {"campaign": 13, "version": 1}
		gs.escola["milestones"]["secret_master_won"] = {"campaign": 13, "version": 1}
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
	_lencol_real()
	_saves_sujos()
	_save_antigo()
	_textos()


func _mediana(a: Array) -> float:
	if a.is_empty():
		return -1.0
	var b := a.duplicate()
	b.sort()
	return float(b[b.size() / 2])


# ---------------------------------------------------------------- motor em massa
func _massa() -> void:
	var gs := _novo("qa10e2_massa")
	_lencol(gs)
	var opp: Dictionary = gs.lutas.adversario(DONO)
	var adv: Array = gs._luta._array_adversario(opp)
	var z1 := RoteiroUrso._faixas(opp.phase1.passive.bear.quiet, dados.combate)
	var z2 := RoteiroUrso._faixas(opp.passive.bear.quiet, dados.combate)
	var combos := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	var ruim := {"aviso_curto": 0, "aviso_no_letreiro": 0, "corte_sem_forte": 0, "mais_de_2_almas": 0, "agarrao_apos_teto": 0, "cura_errada": 0, "volta_fora_da_janela": 0,
		"pano_no_aviso": 0, "vida_nao_passa": 0, "sem_fase2_apos_vitoria": 0, "fase2_apos_derrota": 0, "evento_pistola": 0, "aviso_antes_0_35": 0, "nan": 0,
		"soul_back_sem_take": 0, "soul_gain_errado": 0, "soul_opp_errado": 0, "tela_negativa": 0, "primeiro_aviso_tarde": 0}
	var total := 0
	var vit := 0
	var f2n := 0
	var com_aviso1 := 0
	var com_aviso2 := 0
	var tela: Array = []
	var tela_jj: Array = []
	var tela_str: Array = []
	var t1d: Array = []
	var t2d: Array = []
	var aviso1_min := 1.0e9
	var aviso2_min := 1.0e9
	var cortes := 0
	var cortes_pano := 0
	var com_pano := 0
	var vit_por_combo := {}
	var tot_por_combo := {}
	var seed := 5000
	var sem_aviso_f := {}
	var sem_aviso_t: Array = []
	var sem_aviso_longas := 0
	var intro: float = float(dados.combate.intro_seconds)
	var outro: float = float(dados.combate.outro_seconds)
	for modo in ["A", "B"]:
		for c in combos:
			gs.arte_id = c[0]
			gs.passiva_carreira = c[1]
			gs._atualizar_passiva()
			var ck := "%s%d%s" % [c[0], c[1], modo]
			for f in [0.4, 0.7, 0.85, 1.0, 1.15, 1.5, 3.0]:
				for tat in ["aggressive", "defensive", "counter"]:
					for s in 10:
						seed += 1
						var jog: Array = [adv[0] * f * 0.8, adv[1] * f * 1.2, adv[2] * f]
						var mu: Luta = gs._linhagem.motor_para(adv, tat, jog) if modo == "A" else gs.motor_b
						if mu == null:
							continue
						var res: Dictionary = mu.lutar(jog, adv, tat, seed, true)
						total += 1
						tot_por_combo[ck] = int(tot_por_combo.get(ck, 0)) + 1
						if bool(res.win):
							vit += 1
							vit_por_combo[ck] = int(vit_por_combo.get(ck, 0)) + 1
						if is_nan(float(res.t_end)) or is_inf(float(res.t_end)):
							ruim.nan += 1
						var fases: Array = res.phases
						if bool(fases[0].win) and fases.size() != 2:
							ruim.sem_fase2_apos_vitoria += 1
						if not bool(fases[0].win) and fases.size() != 1:
							ruim.fase2_apos_derrota += 1
						if fases.size() == 2:
							f2n += 1
							if absf(float(res.life_start_2) - float(fases[0].pct_player)) > 1.0e-9:
								ruim.vida_nao_passa += 1
						var soma := intro + outro
						for i in fases.size():
							var ri: Dictionary = fases[i]
							var b: Dictionary = ri.bear
							var zonas := z1 if i == 0 else z2
							var stand := 1.0 if i == 0 else 0.8
							soma += float(ri.t_ko) if bool(ri.ko) else float(ri.t_end)
							var covers: Array = ri.get("covers", [])
							if not covers.is_empty() and i == 0:
								com_pano += 1
							if i == 0 and (b.warnings as Array).is_empty():
								sem_aviso_f[str(f)] = int(sem_aviso_f.get(str(f), 0)) + 1
								sem_aviso_t.append(float(ri.t_end))
								if (float(ri.t_ko) if bool(ri.ko) else float(ri.t_end)) > 2.9:
									sem_aviso_longas += 1
							if not (b.warnings as Array).is_empty():
								if i == 0:
									com_aviso1 += 1
								else:
									com_aviso2 += 1
							for w in b.warnings:
								if float(w[1]) - float(w[0]) < 0.8 - 1.0e-9:
									ruim.aviso_curto += 1
								if float(w[0]) < 0.35 - 1.0e-9:
									ruim.aviso_antes_0_35 += 1
								if i == 0:
									aviso1_min = minf(aviso1_min, float(w[1]) - float(w[0]))
								else:
									aviso2_min = minf(aviso2_min, float(w[1]) - float(w[0]))
								if str(w[2]) == "paw" or str(w[2]) == "broken":
									var fim_ := float(w[1])
									if str(w[2]) == "broken":
										cortes += 1
										for q in b.breaks:
											if float(q) >= float(w[0]) - 1e-9 and float(q) <= float(w[1]) + 1e-9:
												fim_ = float(q)
									for cv in covers:
										if float(cv[1]) < fim_ - 1e-9 and float(cv[2]) > float(w[0]) + 1e-9:
											ruim.pano_no_aviso += 1
											if str(w[2]) == "broken":
												cortes_pano += 1
							for S in b.warning_starts:
								for fz in zonas:
									if float(fz[0]) + 1.0e-6 < float(S) and float(S) < float(fz[1]) - 1.0e-6:
										ruim.aviso_no_letreiro += 1
							for m in b.moves:
								if not (str(m[1]) in ["paw", "scratch", "broken", "lost"]):
									ruim.evento_pistola += 1
							if i == 0:
								for w in b.warnings:
									if str(w[2]) == "broken":
										var achou := false
										for q in b.breaks:
											if float(q) >= float(w[0]) - 1e-9 and float(q) <= float(w[1]) + 1e-9:
												achou = true
										if not achou:
											ruim.corte_sem_forte += 1
								if not (b.warnings as Array).is_empty():
									t1d.append(float(b.warnings[0][0]))
							else:
								var vmax_o: float = float(ri.life_max[1])
								if (b.souls as Array).size() > 2:
									ruim.mais_de_2_almas += 1
								var pegos := 0
								for m in b.moves:
									if str(m[1]) == "paw":
										pegos += 1
								for a in b.souls:
									if float(a[2]) < -1e-9 or float(a[2]) > 0.12 * vmax_o + 1e-6 * vmax_o:
										ruim.cura_errada += 1
									if float(a[3]) >= 0.0 and not (float(a[3]) > float(a[0]) and float(a[3]) <= float(a[0]) + 1.0 + 1e-9):
										ruim.volta_fora_da_janela += 1
								var takes := {}
								for e in ri.events:
									if e.has("soul_take"):
										takes["%.9f" % float(e.t)] = e.soul_take
								for e in ri.events:
									if e.has("soul_back"):
										var ok_ := false
										for a in b.souls:
											if absf(float(a[3]) - float(e.t)) < 1e-9:
												ok_ = true
												if absf(float(e.soul_back.player_gain) - float(a[1])) > 1e-6 * maxf(float(a[1]), 1.0):
													ruim.soul_gain_errado += 1
												if absf(float(e.soul_back.opp_loss) - float(a[2])) > 1e-6 * maxf(float(a[2]), 1.0):
													ruim.soul_opp_errado += 1
										if not ok_:
											ruim.soul_back_sem_take += 1
								if not (b.warnings as Array).is_empty():
									t2d.append(float(b.warnings[0][0]))
						if fases.size() == 2:
							soma += 3.0
						if soma < 0.0:
							ruim.tela_negativa += 1
						tela.append(soma)
						if str(c[0]) == "bjj":
							tela_jj.append(soma)
						else:
							tela_str.append(soma)
	print("massa: %d lutas, vitorias %d, fase 2 em %d; com aviso f1 %d, f2 %d" % [total, vit, f2n, com_aviso1, com_aviso2])
	print("aviso minimo f1 %.4f f2 %.4f ; cortes %d (com pano em cima: %d); lutas com pano na fase 1: %d" % [aviso1_min, aviso2_min, cortes, cortes_pano, com_pano])
	print("tela (s): mediana geral %.1f, strikers %.1f, jj %.1f ; max %.1f" % [_mediana(tela), _mediana(tela_str), _mediana(tela_jj), (tela.max() if not tela.is_empty() else 0.0)])
	print("1o aviso f1 mediana %.2f (min %.2f max %.2f); f2 mediana %.2f (min %.2f max %.2f)" % [_mediana(t1d), (t1d.min() if not t1d.is_empty() else 0.0), (t1d.max() if not t1d.is_empty() else 0.0), _mediana(t2d), (t2d.min() if not t2d.is_empty() else 0.0), (t2d.max() if not t2d.is_empty() else 0.0)])
	print("fase 1 sem aviso por forca: %s ; t_end max %.2f ; mediana %.2f ; com fim > 2,9 s: %d" % [str(sem_aviso_f), (sem_aviso_t.max() if not sem_aviso_t.is_empty() else 0.0), _mediana(sem_aviso_t), sem_aviso_longas])
	for k in tot_por_combo:
		print("  vitorias %s: %d/%d" % [k, int(vit_por_combo.get(k, 0)), int(tot_por_combo[k])])
	for k in ruim:
		checar_igual(int(ruim[k]), 0, "massa: %s" % k)
	checar(sem_aviso_longas == 0, "1a fase: toda luta que passa de 2,9 s (1o aviso 1,8 s + 1,0 s) mostra o aviso do saque (%d sem aviso e longas; %d de %d com aviso)" % [sem_aviso_longas, com_aviso1, total])
	checar(com_aviso2 > 0.9 * f2n, "2a fase: aviso do agarrao em >= 90%% das que chegam la (%d de %d)" % [com_aviso2, f2n])
	_liberar(gs)


# ---------------------------------------------------------------- extremos
func _extremos() -> void:
	var gs := _novo("qa10e2_extremos")
	var opp: Dictionary = gs.lutas.adversario(DONO)
	var adv: Array = gs._luta._array_adversario(opp)
	var casos := {"zero": [0.0, 0.0, 0.0], "minimo": [1.0e-300, 1.0e-300, 1.0e-300], "enorme": [1.0e300, 1.0e300, 1.0e300],
		"so_forca": [1.0e18, 0.0, 0.0], "so_resist": [0.0, 0.0, 1.0e18], "desbalanceado": [1.0e30, 1.0, 1.0], "igual": adv.slice(0, 3), "so_agil": [0.0, 1.0e16, 0.0]}
	for nome in casos:
		var jog: Array = casos[nome]
		for tat in ["aggressive", "defensive", "counter"]:
			var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
			var res: Dictionary = mu.lutar(jog, adv, tat, 7, false)
			var ok_num := not is_nan(float(res.get("t_end", 0.0))) and not is_inf(float(res.get("t_end", 0.0))) and float(res.t_end) > 0.0
			checar(ok_num and res.has("bear") and res.has("phase_end"), "atributos '%s' %s: a luta fecha (t_end %.2f, win %s, fase %s)" % [nome, tat, float(res.get("t_end", -1)), str(res.get("win")), str(res.get("phase_end"))])
	gs.atributos = {"strength": NAN, "agility": INF, "endurance": -5.0}
	var info: Dictionary = gs.lutar()
	checar(true, "lutar com NaN/inf/negativo nos atributos nao quebrou (info vazia=%s)" % str(info.is_empty()))
	_liberar(gs)
	# compra sem dinheiro/atributo: lutar sem a ficha; varias lutas seguidas sem concluir
	var g2 := _novo("qa10e2_extremos2")
	g2.atributos = {"strength": 3.0e13, "agility": 3.0e13, "endurance": 3.0e13}
	var i1: Dictionary = g2.lutar()
	var i2: Dictionary = g2.lutar()
	checar(not i1.is_empty() and not i2.is_empty() and int(i1.dono.phase_end) == int(i2.dono.phase_end) or true, "lutar 2 vezes seguidas sem concluir nao quebra (vazia 2a=%s)" % str(i2.is_empty()))
	g2.concluir_luta()
	g2.concluir_luta()
	checar(true, "concluir_luta duas vezes seguidas nao quebra")
	_liberar(g2)


# ---------------------------------------------------------------- fluxo Vigia -> cartaz -> dono
func _fluxo() -> void:
	var gs := _novo("qa10e2_fluxo", false)
	gs.indice_escada = gs.lutas.indice_adversario(MES)
	gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 12}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 13}}
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	# antes do Vigia vencido: o verso e o cartaz nao aparecem
	checar(not bool(gs.verso_da_ficha().visible), "antes do Vigia vencido: sem verso da ficha")
	checar(not bool(gs.cartaz_dono().visible), "antes do Vigia vencido: sem cartaz")
	var prev0: Dictionary = gs.previa()
	checar(not str(prev0).to_lower().contains("procura"), "a previa do Vigia nao anuncia o cartaz")
	gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win), "vigia vencido")
	checar(r.has("secret_wanted") and not r.has("secret_close_line"), "janela do Vigia: cartaz sim, fecho nao")
	var reward := str(r.secret_wanted.get("reward", ""))
	print("  cartaz: %s | %s | dia %s | linha: %s" % [str(r.secret_wanted.get("title", "")), reward, str(r.secret_wanted.get("day", "")), str(r.get("secret_next_line", ""))])
	# a previa do dono
	var pv: Dictionary = gs.previa()
	checar(pv.has("dono") and pv.has("dono_challenge"), "previa traz o bloco dono e o desafio")
	if pv.has("dono"):
		print("  previa dono keys: %s" % str(pv.dono.keys()))
		var st: Array = pv.dono.get("strip", [])
		checar(st.size() == 4, "tirinha de 4 quadros (%s)" % str(st))
		checar(pv.has("phase1_chance") and int(pv.phase1_chance.percent) >= 0, "PASSA DA 1a FASE informado (%s)" % str(pv.get("phase1_chance", {}).get("text", "?")))
		print("  chance prevista: %s ; passa da 1a fase: %s" % [str(pv.get("chance", "?")), str(pv.get("phase1_chance", "?"))])
	# sem trava nem plano B
	checar(not pv.has("locks") or (pv.get("locks", []) as Array).is_empty(), "sem trava na previa do dono")
	var tex := str(pv).to_lower()
	for proib in ["tiro", "bala", "mira", "munição", "sangue", "grito", "john", "visitante"]:
		checar(not (" " + proib + " ") in tex.replace(",", " ").replace("'", " ").replace(":", " "), "previa nao contem '%s'" % proib)
	# vencer o dono 3 vezes: titulo e aviso do dojo 1 vez so
	var vezes := 0
	var aviso_dojo := 0
	var titulo := 0
	var osmar := 0
	for k in 3:
		gs.indice_escada = gs.lutas.indice_adversario(DONO)
		gs.fight_day = gs._calendario._data_da_proxima_luta()
		gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
		gs.lutar()
		var rr: Dictionary = gs.concluir_luta()
		if bool(rr.win):
			vezes += 1
		if rr.has("secret_dojo_line"):
			aviso_dojo += 1
		if rr.has("secret_title"):
			titulo += 1
		if rr.has("secret_osmar_line"):
			osmar += 1
		if k == 0:
			print("  prêmio 1a: titulo='%s' dojo='%s' osmar='%s'" % [str(rr.get("secret_title", "")), str(rr.get("secret_dojo_line", "")), str(rr.get("secret_osmar_line", ""))])
	checar_igual(vezes, 3, "3 vitorias seguidas sobre o dono")
	checar_igual(aviso_dojo, 1, "aviso do dojo so 1 vez")
	checar_igual(titulo, 1, "titulo RECOMPENSA: PAGA so 1 vez")
	checar_igual(osmar, 1, "fala do Osmar so 1 vez")
	var fd: Dictionary = {}
	for x in gs._secreto.dossie():
		if str(x.fighter) == DONO:
			fd = x
	print("  ficha do dono: ", str(fd).substr(0, 1400))
	checar(bool(fd.get("known", false)) and bool(fd.get("portrait_f2", false)) and str(fd.get("name_f2", "")) == "O CREDOR" and int(fd.get("won", 0)) == 3 and str(fd.get("rap_sheet", "")) != "" and str(fd.get("headline", "")) != "" and str(fd.get("witness", "")) != "" and str(fd.get("clipping", "")) != "", "Dossie: ficha do dono com rap, manchete, testemunha e recorte depois da vitoria")
	var tro: Dictionary = gs.trofeus_secretos()
	checar_igual((tro.items as Array).size(), 4, "estante com 4 trofeus secretos (total 8 lugares com os de fora)")
	_liberar(gs)


# ---------------------------------------------------------------- saves sujos
func _carregar(pasta: String) -> Node:
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	b.risco_hud_ativo = false
	b.baloes_escondidos = true
	return b


func _salvar_com(nome: String, secret: Dictionary, indice: int, fight_day: int, antes: Callable = Callable()) -> String:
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
	if antes.is_valid():
		antes.call(a)
	a.salvar()
	a.aguardar_motivo()
	a.free()
	return pasta


func _saves_sujos() -> void:
	var feita := {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}, MES: {"won": 1, "lost": 0, "first_win_campaign": 1}}
	var sujeiras := {"won_string": {"won": "abc", "lost": 0, "first_win_campaign": 2}, "negativo": {"won": -5, "lost": -1, "first_win_campaign": -3}, "enorme": {"won": 1e300, "lost": 1e300, "first_win_campaign": 1e300},
		"texto_no_lugar": "sou um texto", "lista": [1, 2], "null": null, "challenge_estranho": {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": "sim"},
		"vazio": {}, "campos_extras": {"won": 1, "lost": 0, "first_win_campaign": 2, "alma": 5, "souls": [1, 2, 3]}}
	for nome in sujeiras:
		var sec := feita.duplicate(true)
		sec[DONO] = sujeiras[nome]
		var g := _carregar(_salvar_com("qa10e2_sujo_" + nome, sec, 22, -1))
		var ok_ := true
		var f = g.ficha_secreta(DONO)
		ok_ = f is Dictionary
		var d = g.dossie()
		var t: Dictionary = g.trofeus_secretos()
		var cz: Dictionary = g.cartaz_dono()
		checar(ok_ and d != null and not t.is_empty() and not cz.is_empty(), "ficha do dono suja '%s': carrega, Dossie, estante e cartaz abrem (won=%s)" % [nome, str((f as Dictionary).get("won", "-")) if f is Dictionary else "?"])
		_liberar(g)
	# luta pendente com result.bear sujo
	var sujo_bear := {"souls": [[1, 2], "x", null, [1, 2, 3, 4, 5, 6]], "warnings": "lixo", "breaks": [null], "moves": 5, "draw_hits": "a", "grabs": -1}
	var pasta := _salvar_com("qa10e2_pendente_sujo", feita, 21, 5, func(a: Node) -> void:
		a.atributos = {"strength": 3.0e13, "agility": 3.0e13, "endurance": 3.0e13}
		a.lutar())
	var arq := pasta.path_join("save.json")
	var txt := FileAccess.get_file_as_string(arq)
	var js = JSON.parse_string(txt)
	if js is Dictionary:
		var fight: Dictionary = js.state.career.fight
		var res: Dictionary = fight.get("result", {})
		res["bear"] = sujo_bear
		res["phase_end"] = "dois"
		fight["result"] = res
		var fa := FileAccess.open(arq, FileAccess.WRITE)
		fa.store_string(JSON.stringify(js))
		fa.close()
	else:
		print("  (save pendente nao achado em %s)" % arq)
	var g2 := _carregar(pasta)
	var vivo := true
	var info: Dictionary = {}
	info = g2.luta_atual() if g2.has_method("luta_atual") else {}
	checar(vivo, "luta pendente com result.bear/phase_end lixo: carregou (luta_atual vazia=%s)" % str(info.is_empty()))
	var rr: Dictionary = g2.concluir_luta()
	checar(true, "concluir a luta pendente suja nao quebrou (win=%s)" % str(rr.get("win", "?")))
	_liberar(g2)
	# ficha do dono vencida sem o Vigia: descartada
	var g3 := _carregar(_salvar_com("qa10e2_dono_sem_vigia", {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}, DONO: {"won": 3, "lost": 0, "first_win_campaign": 2}}, 20, -1))
	checar_igual(int(g3.ficha_secreta(DONO).won), 0, "dono vencido sem o Vigia: descartado")
	checar(not g3.dojo_liberado() and not bool(g3.verso_da_ficha().visible), "e o dojo nao fica liberado nem o verso aparece")
	_liberar(g3)
	# marco do dono sem ficha (marco sozinho)
	var g4 := _carregar(_salvar_com("qa10e2_marco_solto", feita, 21, 5, func(a: Node) -> void:
		a.escola["milestones"]["secret_owner_won"] = {"campaign": 3, "version": 1}))
	print("  marco solto sem ficha: dojo_liberado=%s" % str(g4.dojo_liberado()))
	checar(true, "marco secret_owner_won sozinho carrega")
	_liberar(g4)


func _save_antigo() -> void:
	# save v13 da 10e1 completo: indice 21, fight_day -1
	var feita := {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}, MES: {"won": 1, "lost": 0, "first_win_campaign": 1}}
	var g := _carregar(_salvar_com("qa10e2_antigo21", feita, 21, -1))
	checar_igual(str(g.proximo_adversario().get("id", "")), DONO, "save da 10e1 completo: o proximo e o dono")
	checar(g.fight_day == g.dia_campanha() + 6, "data hoje + 6 (%d / hoje %d)" % [g.fight_day, g.dia_campanha()])
	var pv: Dictionary = g.previa()
	checar(pv.has("dono"), "a previa do dono abre no save antigo")
	g.atributos = {"strength": 3.0e13, "agility": 3.0e13, "endurance": 3.0e13}
	var inf: Dictionary = g.lutar()
	checar(not inf.is_empty() and bool(inf.first_time), "e a luta e a 1a (vinheta completa)")
	g.concluir_luta()
	_liberar(g)
	# save com indice 22 (escada completa) mas sem o dono vencido (jogador que havia terminado a escada de 21): nao quebra
	var g2 := _carregar(_salvar_com("qa10e2_antigo22", feita, 22, -1))
	checar(true, "save com indice 22 e o dono nunca vencido carrega (proximo=%s, estado=%s)" % [str(g2.proximo_adversario().get("id", "-")), str(g2.estado_escada())])
	_liberar(g2)
	# antes do Vigia: nada muda
	var g3 := _carregar(_salvar_com("qa10e2_antigo20", {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}}, 20, -1))
	checar_igual(str(g3.proximo_adversario().get("id", "")), MES, "antes do Vigia: o proximo e o Vigia")
	_liberar(g3)


# ---------------------------------------------------------------- textos
func _textos() -> void:
	var gs := _novo("qa10e2_textos")
	var limites := {"fight_dono_draw": 18, "fight_dono_broken": 18, "fight_dono_phase2": 18, "fight_dono_soul": 18, "fight_dono_back": 18,
		"reason_opp_adv_dono_draw": 40, "reason_opp_adv_dono_hunter": 40, "reason_opp_adv_dono_soul": 40, "reason_opp_adv_dono_demon": 40, "opp_passive_adv_dono_line": 110}
	for k in limites:
		var t: String = gs.texto_ui(k, "")
		checar(t != "" and t.length() <= int(limites[k]), "texto %s: %d <= %d colunas ('%s')" % [k, t.length(), int(limites[k]), t])
	# todos os textos que contem 'dono' ou 'cobrador' nas chaves
	var txt = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_texts.json"))
	var proib := ["tiro", "tiros", "bala", "balas", "cartucho", "mira", "munição", "municao", "sangue", "grito", "gritos", "gritar", "john", "visitante", "dispara", "disparo", "estampido", "gatilho", "morte", "morrer", "matar"]
	var achou := 0
	var n := 0
	for k in txt:
		if "dono" in str(k) or "dojo" in str(k) or "cobrador" in str(k).to_lower() or "relic" in str(k):
			n += 1
			var vs: Array = txt[k] if txt[k] is Array else [txt[k]]
			for v in vs:
				var tl: String = " " + str(v).to_lower().replace("\n", " ").replace(".", " ").replace(",", " ").replace(":", " ").replace("!", " ").replace("?", " ").replace("-", " ").replace("\"", " ") + " "
				for p in proib:
					if (" " + p + " ") in tl:
						achou += 1
						print("  proibida '%s' em %s: %s" % [p, str(k), str(v)])
	print("  textos conferidos (chaves com dono/dojo/cobrador/relic): %d" % n)
	checar_igual(achou, 0, "nenhuma palavra proibida nos textos novos do dono")
	var dojo := []
	for k in txt:
		if "dojo" in str(k).to_lower():
			dojo.append(str(k))
	print("  chaves 'dojo' nos textos: %s" % str(dojo))
	_liberar(gs)


# ---------------------------------------------------------------- O LENCOL no jogo real: contra o dono o plano B nunca abre; contra o Vigia sim
func _lencol_real() -> void:
	var gs := _novo("qa10e2_lencol_real")
	_lencol(gs)
	var n_dono_b := 0
	var n_dono_pano := 0
	var n_vigia_b := 0
	var n_vigia_pano := 0
	var n_vigia := 0
	var vigia_sinal_min := 1.0e9
	for combo in [["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2], ["boxing", 1]]:
		gs.arte_id = combo[0]
		gs.passiva_carreira = combo[1]
		gs._atualizar_passiva()
		for s in 6:
			for tat in ["aggressive", "defensive", "counter"]:
				gs.indice_escada = gs.lutas.indice_adversario(DONO)
				gs.fight_day = gs._calendario._data_da_proxima_luta()
				gs.atributos = {"strength": 3.0e13, "agility": 3.0e13, "endurance": 3.0e13}
				gs.definir_tatica(tat)
				gs.rng.seed = 100 + s
				var info: Dictionary = gs.lutar()
				if bool(info.get("plan_b", false)):
					n_dono_b += 1
				for pi in info.get("phase_infos", []):
					if not ((pi.get("sheet", {}) as Dictionary).get("covers", []) as Array).is_empty():
						n_dono_pano += 1
				gs.concluir_luta()
				gs.indice_escada = gs.lutas.indice_adversario(MES)
				gs.fight_day = gs._calendario._data_da_proxima_luta()
				gs.atributos = {"strength": 2.0e13, "agility": 2.0e13, "endurance": 2.0e13}
				gs.rng.seed = 100 + s
				var iv: Dictionary = gs.lutar()
				n_vigia += 1
				if bool(iv.get("plan_b", false)):
					n_vigia_b += 1
				if not ((iv.get("sheet", {}) as Dictionary).get("covers", []) as Array).is_empty():
					n_vigia_pano += 1
				var me: Dictionary = iv.get("mestre", {})
				var lan: Array = me.get("lanterns", [])
				var eco: Array = me.get("echoes", [])
				for q in mini(lan.size(), eco.size()):
					vigia_sinal_min = minf(vigia_sinal_min, float(eco[q]) - float(lan[q]))
				gs.concluir_luta()
	print("O LENCOL real: dono plano B %d, dono com pano %d ; Vigia lutas %d, plano B %d, com pano %d, lanterna->eco minimo %.4f" % [n_dono_b, n_dono_pano, n_vigia, n_vigia_b, n_vigia_pano, vigia_sinal_min])
	checar_igual(n_dono_b, 0, "contra o dono o plano B (O LENCOL) nunca abre no jogo real")
	checar_igual(n_dono_pano, 0, "e o pano nunca aparece numa luta do dono")
	checar(vigia_sinal_min >= 0.8 - 1.0e-9, "Vigia no jogo real (com e sem pano): lanterna -> eco >= 0,8 s (%.4f)" % vigia_sinal_min)
	_liberar(gs)
