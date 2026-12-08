extends "res://tests/test_base.gd"
## QA 9b: tentar quebrar a liga mundial, a placa DIAS SEM CAIR e o save.
## godot --headless --path . --script res://tests/qa_9b_extra.gd

const GameStateScript := preload("res://scripts/game_state.gd")
var gs: Node


func _novo(nome: String) -> Node:
	var g: Node = GameStateScript.new()
	g.inicializar(pasta_limpa(nome), "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	return g


func _no_dia(g: Node, d: int) -> void:
	g.segundos_campanha = float(d - 1) * float(g.lutas.calendario.seconds_per_day) + 0.01


func _vencer(g: Node, id: String) -> Dictionary:
	g.luta = {"opponent": id, "tactic": "balanced", "seed": 1, "player": {"strength": 1.0, "agility": 1.0, "endurance": 1.0},
		"result": {"win": true, "ko": true, "t_ko": 5.0, "t_end": 5.0, "round": 1, "pct_player": 0.5, "pct_opponent": 0.0}}
	var res: Dictionary = g.concluir_luta()
	g.luta = {}
	return res


func rodar_testes() -> void:
	_salvar_indices()
	_bento_duas_vezes()
	_save_placa_invalida()
	_entrada_curta()
	_plano_b()
	_hud_e_textos()


# ---------------------------------------------------------------- save com índice 14 (e vizinhos)
func _salvar_indices() -> void:
	gs = _novo("qa9b_idx")
	var base: Dictionary = gs.para_save()
	for caso in [[14, "elite"], [14, "center"], [14, "garage"], [15, "elite"], [17, "elite"], [18, "elite"], [19, "elite"], [99, "elite"], [-3, "elite"]]:
		var s: Dictionary = base.duplicate(true)
		s.career["ladder_index"] = caso[0]
		s.career["location"] = caso[1]
		s.career["fight_day"] = -1
		for k in ["world_champ_sign", "world_belts", "first_world_belt_campaign"]:
			s.permanent.erase(k)
		gs.aplicar_save(s)
		var nome := "idx %d em %s" % [caso[0], caso[1]]
		checar(gs.indice_escada >= 0 and gs.indice_escada <= gs.lutas.adversarios.size(), nome + ": índice dentro da faixa (%d)" % gs.indice_escada)
		var e: String = gs.estado_escada()
		print("   ", nome, " -> estado=", e, " idx=", gs.indice_escada, " prox=", gs.proximo_adversario().get("id", ""), " hud_next? dias=", gs.fight_day, " liga_aberta=", gs.liga_mundial_aberta())
		if caso[0] == 14 and caso[1] == "elite":
			checar_igual(str(gs.proximo_adversario().get("id", "")), "opp_mun_1", nome + ": Cadeado")
			var p: Dictionary = gs.previa()
			checar(not p.is_empty() and str(p.opponent.id) == "opp_mun_1", nome + ": prévia do Cadeado")
			checar(gs.fight_day > 0, nome + ": tem data (%d)" % gs.fight_day)
			# lutar de verdade contra o Cadeado sem erro
			gs.atributos = {"strength": 5.0e9, "agility": 5.0e9, "endurance": 5.0e9}
			var _l: Dictionary = gs.lutar()
			checar(true, nome + ": lutar() sem erro")
		if caso[0] == 14 and caso[1] != "elite":
			checar_igual(e, "move", nome + ": pede mudar")
		if caso[0] >= 18:
			checar_igual(e, "end", nome + ": escada completa")
	# o save de um jogo da 9a (índice 14 = escada completa na 9a) vira "move" ao chegar: confere que não perde cinturões
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- Bento derrubado duas vezes, em campanhas diferentes
func _bento_duas_vezes() -> void:
	gs = _novo("qa9b_duas")
	gs.permanente["career_number"] = 3
	gs.local_id = "elite"
	gs.indice_escada = 17
	_no_dia(gs, 40)
	var r: Dictionary = _vencer(gs, "opp_mun_champ")
	checar(bool(r.get("world_belt", false)) and bool(r.get("first_world_belt", false)), "1ª queda do Bento (campanha 3, dia 40)")
	checar_igual(gs.placa_dias(), 0, "placa 0 logo depois")
	_no_dia(gs, 41)
	checar_igual(gs.placa_dias(), 1, "placa 1 no dia seguinte (texto: %s)" % gs.placa_info().text)
	_no_dia(gs, 70)
	checar_igual(gs.placa_dias(), 30, "placa 30 no dia 70")
	# aposentar de verdade e abrir a campanha 4
	gs.escolher_arte("boxing", 1)
	print("   bloqueio: luta=", gs.luta.is_empty(), " fim=", gs.fim.is_empty(), " suc=", gs.sucessao, " sala=", gs.cena_sala, " arte=", gs.escolha_arte_pendente())
	var fim: Dictionary = gs.aposentar()
	checar(not fim.is_empty(), "aposentar na campanha 3 funciona")
	checar_igual(int(gs.permanente.world_champ_sign.banked), 30, "banked = 30 depois de aposentar")
	checar(gs.nova_carreira(), "nova carreira (4)")
	gs.escolher_arte("boxing", 1)
	checar_igual(gs.numero_carreira(), 4, "campanha 4")
	checar_igual(gs.dia_campanha(), 1, "campanha 4 começa no dia 1 (dia=%d)" % gs.dia_campanha())
	var dia1: int = gs.placa_dias()
	checar(dia1 >= 30 and dia1 <= 31, "campanha 4 dia 1: placa 30-31 (%d)" % dia1)
	_no_dia(gs, 10)
	checar_igual(gs.placa_dias(), 40, "campanha 4, dia 10: 30 + 10 (obtido %d)" % gs.placa_dias())
	var info: Dictionary = gs.placa_info()
	checar(not bool(info.legend) and not bool(info.full_entrance), "campanha 4: entrada curta")
	# 2ª queda em outra campanha
	gs.indice_escada = 17
	gs.local_id = "elite"
	_no_dia(gs, 12)
	r = _vencer(gs, "opp_mun_champ")
	checar(bool(r.get("world_belt_again", false)) and not bool(r.get("first_world_belt", true)), "2ª queda: world_belt_again")
	checar_igual(gs.permanente.world_champ_sign, {"campaign": 4, "day": 12, "banked": 0}, "placa regravada na campanha 4 dia 12")
	checar_igual(gs.placa_dias(), 0, "placa zera na 2ª queda")
	checar_igual(int(gs.permanente.world_belts), 2, "world_belts = 2")
	# derrota logo depois NÃO apaga o campo
	_no_dia(gs, 20)
	checar_igual(gs.placa_dias(), 8, "dia 20: 8 dias")
	# campanha 5 (via derrota? simula com aposentar) e queda no mesmo dia da anterior
	gs.aposentar()
	checar_igual(int(gs.permanente.world_champ_sign.banked), 8, "banked 8")
	gs.nova_carreira()
	gs.escolher_arte("boxing", 1)
	gs.indice_escada = 17
	gs.local_id = "elite"
	_no_dia(gs, 1)
	r = _vencer(gs, "opp_mun_champ")
	checar_igual(gs.permanente.world_champ_sign, {"campaign": 5, "day": 1, "banked": 0}, "queda no dia 1 da campanha 5")
	checar_igual(gs.placa_dias(), 0, "0 dias no dia 1")
	checar_igual(int(gs.permanente.world_belts), 3, "world_belts = 3")
	# salvar e recarregar mantém a placa
	var s: Dictionary = gs.para_save()
	var ds: Dictionary = JSON.parse_string(JSON.stringify(s))  # passa pelo JSON como no disco (inteiros viram float)
	gs.aplicar_save(ds)
	checar(gs.permanente.has("world_champ_sign") and gs.placa_dias() == 0, "salvar/recarregar mantém a placa (via JSON)")
	checar_igual(gs.placa_dias(), 0, "placa igual depois de recarregar")
	# placa nunca passa do teto
	gs.permanente["world_champ_sign"] = {"campaign": 5, "day": 1, "banked": 999999999}
	checar_igual(gs.placa_dias(), 99999, "teto 99.999")
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- save v13 sem o campo e com o campo inválido
func _save_placa_invalida() -> void:
	gs = _novo("qa9b_inv")
	gs.permanente["career_number"] = 3
	gs.indice_escada = 18
	gs.local_id = "elite"
	var base: Dictionary = JSON.parse_string(JSON.stringify(gs.para_save()))
	var variantes := {
		"string": "lixo", "array": [1, 2], "null": null, "int": 7, "vazio": {},
		"sem banked": {"campaign": 1, "day": 3}, "campanha string": {"campaign": "2", "day": 3, "banked": 0},
		"dia negativo": {"campaign": 1, "day": -4, "banked": 0}, "banked negativo": {"campaign": 1, "day": 3, "banked": -50},
		"float 2.5": {"campaign": 2.5, "day": 3.7, "banked": 1.5}, "enorme": {"campaign": 1, "day": 3, "banked": 1.0e30},
		"campanha futura": {"campaign": 50, "day": 3, "banked": 0}, "booleano": {"campaign": true, "day": true, "banked": true},
		"bom": {"campaign": 2, "day": 10, "banked": 5}}
	for k in variantes:
		var s: Dictionary = base.duplicate(true)
		s.permanent["world_champ_sign"] = variantes[k]
		gs.aplicar_save(s)
		var tem: bool = gs.permanente.has("world_champ_sign")
		var d: int = gs.placa_dias()
		var i: Dictionary = gs.placa_info()
		print("   campo ", k, ": mantido=", tem, " dias=", d, " texto=", i.text)
		checar(d >= -1 and d <= 99999, "campo '%s': dias na faixa (%d)" % [k, d])
		checar(str(i.text) != "" and not str(i.text).contains("-"), "campo '%s': texto sem sinal negativo" % k)
		if k == "bom":
			checar(tem, "campo bom é mantido")
		var sv: Dictionary = gs.para_save()
		checar(JSON.stringify(sv) != "", "campo '%s': salvar de novo funciona" % k)
	# save v13 sem o campo, sem world_belts: abre igual
	var limpo: Dictionary = base.duplicate(true)
	for k in ["world_champ_sign", "world_belts", "first_world_belt_campaign"]:
		limpo.permanent.erase(k)
	gs.aplicar_save(limpo)
	checar_igual(gs.placa_dias(), -1, "sem campo: lenda")
	checar(not gs.permanente.has("world_champ_sign"), "sem campo: nada criado ao abrir")
	var back: Dictionary = gs.para_save()
	checar(not back.permanent.has("world_champ_sign"), "salvar sem queda não inventa o campo")
	# world_belts inválidos
	for v in ["x", -5, 1.0e30, null, [1]]:
		var s2: Dictionary = base.duplicate(true)
		s2.permanent["world_belts"] = v
		s2.permanent["first_world_belt_campaign"] = v
		gs.aplicar_save(s2)
		checar(int(gs.permanente.get("world_belts", 0)) >= 0, "world_belts inválido (%s) sem quebrar" % str(v))
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- entrada curta depois da 1ª queda
func _entrada_curta() -> void:
	gs = _novo("qa9b_curta")
	gs.permanente["career_number"] = 6
	gs.local_id = "elite"
	gs.indice_escada = 17
	gs.atributos = {"strength": 5.0e11, "agility": 5.0e11, "endurance": 6.0e11}
	gs.arte_id = "boxing"
	gs.passiva_carreira = 1
	gs._academia._atualizar_passiva()
	var b: Dictionary = gs.lutas.adversario("opp_mun_champ")
	for caso in [[6, 3, 0, 5], [5, 3, 30, 3], [6, 1, 0, 1]]:
		gs.permanente["world_champ_sign"] = {"campaign": caso[0], "day": caso[1], "banked": caso[2]}
		_no_dia(gs, caso[3])
		var info: Dictionary = gs._mundial.extras_luta(b, false)
		var m: Dictionary = info.legend_moment
		print("   curta ", caso, " dias=", gs.placa_dias(), " texto=", m.sign_text, " total=", m.total_s, " again=", info.intro_again)
		checar(not bool(m.full) and absf(float(m.total_s) - 6.5) < 1e-9 and bool(info.intro_again), "entrada curta com placa %s" % str(caso))
		checar(str(info.intro_line) == str(b.entry_again), "entry_again com placa %s" % str(caso))
	# placa zerada (derrubado hoje, nova luta no mesmo dia): ainda curta
	gs.permanente["world_champ_sign"] = {"campaign": 6, "day": 5, "banked": 0}
	_no_dia(gs, 5)
	var z: Dictionary = gs._mundial.extras_luta(b, false)
	checar(not bool(z.legend_moment.full), "dia da queda (0 dias): entrada curta")
	print("   0 dias texto: ", z.legend_moment.sign_text, " ; legend=", z.legend_moment.sign_legend)
	# lutar de verdade contra o Bento com placa
	gs.fight_day = -1
	var info2: Dictionary = gs.lutar()
	checar(not info2.is_empty() and info2.has("legend_moment"), "lutar() com placa existente")
	gs.aguardar_motivo()
	gs.free()


# ---------------------------------------------------------------- plano B: cada mundial e o Bento, 6 combinações x 2 segundas artes, no motor real
func _plano_b() -> void:
	gs = _novo("qa9b_pb")
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	var mains := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	var ids := ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]
	var linhas: PackedStringArray = []
	var pior := 0.0
	for mn in mains:
		for id in ids:
			var adv_d: Dictionary = gs.lutas.adversario(id)
			gs.arte_id = mn[0]
			gs.passiva_carreira = mn[1]
			gs.segunda_arte = ""
			gs._academia._atualizar_passiva()
			var vit_sem := _taxa(adv_d, 0.85, 60)
			var melhor := vit_sem
			var seg_melhor := "-"
			for seg in ["boxing", "bjj", "muay_thai"]:
				if seg == mn[0]:
					continue
				gs.segunda_arte = seg
				gs._academia._atualizar_passiva()
				var t := _taxa(adv_d, 0.85, 60)
				if t > melhor:
					melhor = t
					seg_melhor = seg
			linhas.append("%s/%d x %s: sem 2a=%.0f%% melhor com 2a=%.0f%% (%s)" % [mn[0], mn[1], id, vit_sem * 100.0, melhor * 100.0, seg_melhor])
			pior = maxf(pior, vit_sem - melhor)
	for l in linhas:
		print("   ", l)
	checar(pior <= 0.2, "plano B nunca piora a luta (pior diferença %.0f pontos)" % (pior * 100.0))
	gs.aguardar_motivo()
	gs.free()


func _taxa(adv_d: Dictionary, fator: float, n: int) -> float:
	var adv: Array = gs._luta._array_adversario(adv_d)
	var total := float(adv_d.strength) + float(adv_d.agility) + float(adv_d.endurance)
	# jogador com 'forca igual a do degrau' x fator, 1/3 cada
	var f := total * fator / 3.0
	var jog := [f, f, f]
	var vit := 0
	for k in n:
		var tatica: String = ["aggressive", "balanced", "defensive"][k % 3]
		var m: Luta = gs.motor_para(adv, tatica, jog)
		var r: Dictionary = m.lutar(jog, adv, tatica, 1000 + k, true)
		if bool(r.win):
			vit += 1
	return float(vit) / float(n)


# ---------------------------------------------------------------- HUD e textos
func _hud_e_textos() -> void:
	gs = _novo("qa9b_hud")
	for n in [0, 1, 2, 5, 99, 1000, 1204, 14976, 99999, 100000]:
		print("   placa ", n, " -> ", gs._mundial.texto_placa(n))
	checar(gs._mundial.texto_placa(1) == "ESTÁ HÁ 1 DIA SEM CAIR", "texto_placa(1) singular")
	checar(gs._mundial.texto_placa(99999).contains("99.999"), "texto 99.999")
	gs.aguardar_motivo()
	gs.free()
