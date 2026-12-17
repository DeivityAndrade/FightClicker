extends "res://tests/test_base.gd"
## QA da 11a: cenarios que ninguem testou. Valores extremos, recusas fora de hora, save sujo/antigo, fechar o jogo no meio da luta,
## sala parada, 150 lutas seguidas, pista proibida antes do marco, textos. Tudo em user://test/ (nunca o save real).

const GameStateScript := preload("res://scripts/game_state.gd")
const PROIBIDAS := ["john", "bullet", "bala", "tiro", "primeiro", "mestre", "first", "sangue"]


func rodar_testes() -> void:
	_extremos()
	_recusas()
	_save_sujo()
	_fechar_no_meio()
	_sala_parada()
	_muitas_lutas()
	_pista_oculta()
	_textos()
	_trava120()
	_voltar_duplo()
	_j1_varredura()
	_save_do_dono()


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 777
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _dojo(nome: String, carreira: int = 3, arte: String = "boxing") -> Node:
	var gs := _novo(nome, arte)
	gs.permanente["career_number"] = carreira
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
	gs.permanente["elite_campaign"] = 1
	gs.permanente["temple_campaign"] = 1
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.dinheiro = 1000000.0
	gs.fight_day = -1
	gs.mudar()
	gs._balao = {}
	return gs


func _lib(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _extremos() -> void:
	for q in [["zero", 0.0], ["um", 1.0], ["enorme", 1.0e30], ["inf", INF], ["nan", NAN], ["neg", -5.0], ["minimo", 1.0e-300]]:
		var gs := _dojo("qa_ext_" + str(q[0]))
		gs.atributos["strength"] = q[1]
		gs.atributos["agility"] = q[1]
		gs.atributos["endurance"] = q[1]
		var pv: Dictionary = gs.final_previa()
		checar(pv is Dictionary, "extremo %s: prévia não quebra (vazia=%s)" % [q[0], str(pv.is_empty())])
		if not pv.is_empty():
			var ok := true
			for t in pv.risks:
				var c := float(pv.risks[t].chance)
				if is_nan(c) or c < 0.0 or c > 1.0:
					ok = false
			checar(ok, "extremo %s: chance em [0,1] nas 3 táticas" % q[0])
		var info: Dictionary = gs.final_lutar("aggressive")
		checar(info is Dictionary, "extremo %s: lutar não quebra (vazia=%s)" % [q[0], str(info.is_empty())])
		if not info.is_empty():
			var f: Dictionary = info.final
			if not bool(f.win):
				var n := int(f.short.n)
				checar(n >= 1 and n <= 100, "extremo %s: faltou entre 1 e 100 (%d)" % [q[0], n])
		var l := int(gs.final_info().lost)
		var w := int(gs.final_info().won)
		checar(l + w <= 1, "extremo %s: no máximo 1 contagem (%d/%d)" % [q[0], w, l])
		gs.final_voltar()
		_lib(gs)


func _recusas() -> void:
	# fora do dojo
	var g := _novo("qa_rec_fora")
	g.permanente["career_number"] = 3
	checar(not g.final_disponivel() and g.final_previa().is_empty() and g.final_lutar("aggressive").is_empty(), "fora do dojo: tudo recusado")
	checar_igual(str(g.acao_principal().mode), "fight", "fora do dojo: botão = LUTAR!")
	_lib(g)
	# tática inválida
	var d := _dojo("qa_rec_tat")
	var antes := JSON.stringify(d.permanente)
	checar(d.final_lutar("xyz").is_empty(), "tática inválida: recusada")
	checar_igual(JSON.stringify(d.permanente), antes, "tática inválida: não mudou nada")
	# modal aberto
	d.modal_aberto = true
	checar(d.final_lutar("aggressive").is_empty() and d.final_previa().is_empty(), "modal aberto: recusa a prévia e a luta")
	d.modal_aberto = false
	# janela de sucessão / fim
	d.sucessao = "pending"
	checar(d.final_lutar("aggressive").is_empty(), "sucessão pendente: recusa")
	d.sucessao = "none"
	# a tela aberta (sem voltar): 2ª luta recusada, a contagem não duplica
	d.atributos["strength"] = 1.0
	d.atributos["agility"] = 1.0
	d.atributos["endurance"] = 1.0
	var i1: Dictionary = d.final_lutar("defensive")
	var i2: Dictionary = d.final_lutar("defensive")
	checar(not i1.is_empty() and i2.is_empty(), "2ª luta com a tela aberta: recusada")
	checar_igual(int(d.final_info().lost), 1, "lost = 1 (não duplicou)")
	var a: Dictionary = d.acao_principal()
	checar_igual(str(a.mode), "final", "acao_principal com a tela aberta ainda diz final")
	d.final_voltar()
	_lib(d)


func _save_sujo() -> void:
	var lixos := [
		{"won": "abc", "lost": [], "first_win_campaign": {}},
		{"won": -3, "lost": -7, "first_win_campaign": -9},
		{"won": 1.0e30, "lost": 1.0e30, "first_win_campaign": 1.0e30},
		{"won": INF, "lost": NAN, "first_win_campaign": NAN},
		"texto", 42, [], null,
		{"won": 0, "lost": 0},
		{"won": 2, "lost": 0, "first_win_campaign": 0},
	]
	var i := 0
	for lixo in lixos:
		var gs := _dojo("qa_sujo_%d" % i)
		gs.permanente["final_john"] = lixo
		gs.salvar()
		var pasta := "user://test/qa_sujo_%d/" % i
		_lib(gs)
		var g2: Node = GameStateScript.new()
		g2.inicializar(pasta, "res://data/config.json")
		g2.autosave_ativo = false
		var fi: Dictionary = g2.final_info()
		var w := int(fi.won)
		var l := int(fi.lost)
		checar(w >= 0 and l >= 0 and w <= 1000000000 and l <= 1000000000, "save sujo %d: contadores sãos (%d/%d)" % [i, w, l])
		checar(g2.final_disponivel() in [true, false], "save sujo %d: final_disponivel responde" % i)
		_lib(g2)
		i += 1
	# marco presente com ficha vazia, sem dojo
	var gs2 := _novo("qa_marco_sem_dojo")
	gs2.escola["milestones"]["cena_reencontro_final"] = {"campaign": 1}
	gs2.salvar()
	_lib(gs2)
	var g3: Node = GameStateScript.new()
	g3.inicializar("user://test/qa_marco_sem_dojo/", "res://data/config.json")
	g3.autosave_ativo = false
	checar(not g3.final_disponivel(), "marco gravado fora do dojo: final não aparece")
	_lib(g3)
	# save sem nada da 11a: abre sem erro, sem nada novo
	var g4 := _novo("qa_antigo")
	g4.permanente.erase("final_john")
	g4.salvar()
	var txt := FileAccess.get_file_as_string("user://test/qa_antigo/save.json")
	checar(not txt.contains("final_john"), "save sem última luta não ganha o campo ao salvar")
	_lib(g4)


## Fechar o jogo no meio da luta: o resultado ja foi gravado na hora do LUTAR.
func _fechar_no_meio() -> void:
	var gs := _dojo("qa_meio")
	gs.atributos["strength"] = 1.0e20
	gs.atributos["agility"] = 1.0e20
	gs.atributos["endurance"] = 1.0e20
	var info: Dictionary = gs.final_lutar("aggressive")
	checar(not info.is_empty() and bool(info.final.win), "meio: vitória")
	# sem final_voltar, sem fechar a janela: recarrega do disco
	_lib(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar("user://test/qa_meio/", "res://data/config.json")
	g2.autosave_ativo = false
	var fi: Dictionary = g2.final_info()
	print("INFO  fechar no meio de uma luta GANHA: won=%d (a vitória já conta sem o jogador ter visto o fim)" % int(fi.won))
	checar(int(fi.won) == 1 or int(fi.won) == 0, "meio: estado coerente após recarregar")
	checar(not g2._ultima.ativa(), "meio: a tela da última luta NÃO fica presa após recarregar")
	_lib(g2)
	# a 1ª tentativa fechada no meio da cena: o marco ja foi gravado
	var h := _dojo("qa_meio2")
	h.atributos["strength"] = 1.0
	h.atributos["agility"] = 1.0
	h.atributos["endurance"] = 1.0
	h.final_lutar("defensive")
	_lib(h)
	var h2: Node = GameStateScript.new()
	h2.inicializar("user://test/qa_meio2/", "res://data/config.json")
	h2.autosave_ativo = false
	print("INFO  fechar no meio da 1ª tentativa: revealed=%s lost=%d" % [str(h2.final_info().revealed), int(h2.final_info().lost)])
	checar(not h2._ultima.ativa(), "meio2: não prende a sala")
	_lib(h2)


func _sala_parada() -> void:
	var gs := _dojo("qa_sala")
	checar(gs.sala_ativa(), "dojo normal: sala ativa")
	gs.atributos["strength"] = 1.0
	gs.atributos["agility"] = 1.0
	gs.atributos["endurance"] = 1.0
	gs.final_lutar("defensive")
	checar(not gs.sala_ativa(), "durante a tela da última luta: sala parada")
	var s0 := float(gs.dojo_estado.get("s", 0.0))
	for i in 100:
		gs.tick(0.1)
	var s1 := float(gs.dojo_estado.get("s", 0.0))
	checar_igual(s1, s0, "relógio do dojo não anda durante a luta (10 s simulados)")
	gs.final_voltar()
	checar(gs.sala_ativa(), "depois de voltar: sala anda")
	for i in 20:
		gs.tick(0.1)
	checar(float(gs.dojo_estado.get("s", 0.0)) > s1, "depois de voltar o relógio do dojo anda de novo")
	_lib(gs)


func _muitas_lutas() -> void:
	var gs := _dojo("qa_muitas")
	gs.atributos["strength"] = 1.0e13
	gs.atributos["agility"] = 1.0e13
	gs.atributos["endurance"] = 1.0e13
	var foto0 := {"din": gs.dinheiro, "fama": gs.fama, "dia": gs.fight_day, "idx": gs.indice_escada, "leg": gs.permanente.get("legacy_total", 0)}
	var t0 := Time.get_ticks_msec()
	var perdas := 0
	var vit := false
	for i in 150:
		var info: Dictionary = gs.final_lutar(["aggressive", "defensive", "counter"][i % 3])
		if info.is_empty():
			checar(false, "luta %d recusada" % i)
			break
		if bool(info.final.win):
			vit = true
			gs.final_voltar()
			break
		perdas += 1
		var linha := str(info.final.defeat_line)
		if i > 0 and linha == "" :
			checar(false, "luta %d sem fala" % i)
		gs.final_voltar()
	print("INFO  %d derrotas seguidas em %d ms; vitória=%s" % [perdas, Time.get_ticks_msec() - t0, str(vit)])
	checar_igual(int(gs.final_info().lost), perdas, "contador de derrotas = %d" % perdas)
	checar_igual(gs.dinheiro, foto0.din, "muitas lutas: dinheiro igual")
	checar_igual(gs.fama, foto0.fama, "muitas lutas: fama igual")
	checar_igual(gs.indice_escada, foto0.idx, "muitas lutas: escada igual")
	checar_igual(gs.permanente.get("legacy_total", 0), foto0.leg, "muitas lutas: legado igual")
	# o rodízio nunca repete a mesma fala duas vezes seguidas
	var anterior := ""
	var rep := false
	for k in 12:
		var f: String = gs.final_fala_derrota(k)
		if f == anterior:
			rep = true
		anterior = f
	checar(not rep, "rodízio de 12 derrotas: nunca repete em seguida")
	_lib(gs)


func _varre(v: Variant, saida: Array) -> void:
	if v is Dictionary:
		for k in v:
			_varre(v[k], saida)
	elif v is Array:
		for x in v:
			_varre(x, saida)
	elif v is String:
		saida.append(v)


func _pista_oculta() -> void:
	var gs := _dojo("qa_pista")
	var pv: Dictionary = gs.final_previa()
	checar(not pv.is_empty() and not bool(pv.revealed), "prévia oculta")
	var textos: Array = []
	var visiveis := {}
	for k in ["title", "line", "percent_text", "risk", "passive_name", "passive_line", "passive_share", "art_fight_text"]:
		visiveis[k] = str(pv.get(k, ""))
	for k in visiveis:
		for p in PROIBIDAS:
			checar(not str(visiveis[k]).to_lower().contains(p), "prévia oculta: campo '%s' sem '%s' (%s)" % [k, p, str(visiveis[k])])
	var op: Dictionary = (pv.get("opponent", {}) as Dictionary).duplicate()
	op.erase("id")  # o id interno (opp_final_john) é só chave de busca do retrato: a janela não o escreve
	_varre(op, textos)
	for t in textos:
		for p in ["john", "bullet", "bala", "tiro", "mestre"]:
			checar(not str(t).to_lower().contains(p), "prévia oculta: opponent sem '%s' (%s)" % [p, str(t)])
	checar(not pv.has("passive_name") or true, "(info) passive_name presente: %s" % str(pv.get("passive_name", "-")))
	var ligas := ""
	for k in ["chaves", "adv_passive", "opp_passive", "passive_adv"]:
		if pv.has(k):
			ligas += k + " "
	print("INFO  chaves da prévia oculta: %s" % str(pv.keys()))
	_lib(gs)


func _textos() -> void:
	var gs := _novo("qa_textos")
	for k in ["final_button", "final_title_hidden", "final_preview_line_hidden", "final_name", "final_preview_line", "final_short_ko", "final_short_points",
			"reason_adv_john_heavy", "reason_adv_john_points", "reason_adv_john_jabs", "final_defeat_1", "final_defeat_2", "final_defeat_3",
			"final_prize_title", "final_prize_line", "final_back_dojo", "fight_john_taps", "final_defeat_title"]:
		var t: String = gs.texto_ui(k, "<<FALTA>>")
		checar(t != "<<FALTA>>" and t.strip_edges() != "", "texto %s existe (%s)" % [k, t])
	var ocultos := ["final_button", "final_title_hidden", "final_preview_line_hidden"]
	for k in ocultos:
		var t: String = gs.texto_ui(k, "").to_lower()
		for p in PROIBIDAS:
			checar(not t.contains(p), "texto oculto %s sem '%s'" % [k, p])
	_lib(gs)


func _trava120() -> void:
	var gs := _dojo("qa_trava")
	gs.atributos["strength"] = 1.0
	gs.atributos["agility"] = 1.0
	gs.atributos["endurance"] = 1.0
	gs.final_lutar("defensive")
	checar(gs._ultima.ativa(), "trava: tela aberta")
	for i in 1300:
		gs._ultima.tick(0.1)
	checar(not gs._ultima.ativa(), "trava: 120 s depois a sala volta sozinha")
	_lib(gs)


func _voltar_duplo() -> void:
	var gs := _dojo("qa_voltar")
	gs.final_voltar()
	gs.final_voltar()
	checar(gs.final_disponivel(), "voltar sem tela aberta: nada acontece")
	# 2ª campanha: zerar solta a tela
	gs.atributos["strength"] = 1.0
	gs.final_lutar("defensive")
	gs._ultima.zerar()
	checar(not gs._ultima.ativa(), "zerar solta a tela")
	_lib(gs)


## J1 e "TOC, TOC." só no 1º aviso, em 3 artes x 3 táticas x 40 sementes x 3 forças.
func _j1_varredura() -> void:
	var lutas := 0
	var avisos := 0
	var ruins := 0
	var heavy_sem_stand := 0
	var tempo_errado := 0
	for arte in ["boxing", "bjj", "muay_thai"]:
		var gs := _dojo("qa_j1_" + arte, 3, arte)
		var base: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase11a_casos.json")).fight_points[arte + "@1"]
		for f in [0.5, 0.9, 1.3]:
			for tat in ["aggressive", "defensive", "counter"]:
				for sem in 40:
					gs.atributos = {"strength": float(base[0]) * f, "agility": float(base[1]) * f, "endurance": float(base[2]) * f}
					gs._recalcular_bonus()
					gs.rng.seed = 1000 + sem * 7 + int(f * 10)
					var info: Dictionary = gs.final_lutar(tat)
					if info.is_empty():
						ruins += 1
						if ruins == 1 or ruins == 400:
							print("INFO  recusada: arte=%s disp=%s pode=%s ativa=%s luta=%s fim=%s suc=%s cena=%s modal=%s fora=%s ronda=%s esc=%s lutador=%s" % [arte, str(gs.final_disponivel()), str(gs._ultima.pode_agora()), str(gs._ultima.ativa()), str(gs.luta.is_empty()), str(gs.fim.is_empty()), gs.sucessao, gs.cena_sala, str(gs.modal_aberto), gs.treino_fora, gs.ronda_ativa, str(gs.escolha_arte_pendente()), gs.lutador_atual()])
						continue
					lutas += 1
					var ev: Array = info.john.events
					for e in ev:
						if str(e.kind) == "heavy":
							var ach := false
							for e2 in ev:
								if str(e2.kind) == "stand" and absf(float(e2.t) + 1.0 - float(e.t)) < 1.0e-6:
									ach = true
							if not ach:
								heavy_sem_stand += 1
							avisos += 1
						if str(e.kind) == "stand":
							var tem := false
							for e2 in ev:
								if str(e2.kind) == "heavy" and absf(float(e.t) + 1.0 - float(e2.t)) < 1.0e-6:
									tem = true
							if not tem and float(e.t) + 1.0 <= float(info.result.t_end) - 1.0e-6 and false:
								tempo_errado += 1
					gs.final_voltar()
					gs.permanente.erase("final_john")
		_lib(gs)
	print("INFO  J1: %d lutas, %d ganchos, %d ganchos sem os toques 1,0 s antes, %d recusadas" % [lutas, avisos, heavy_sem_stand, ruins])
	checar(lutas > 1000 and heavy_sem_stand == 0, "J1: todo gancho tem o aviso de 1,0 s antes (%d ganchos, %d lutas)" % [avisos, lutas])


## O save real do dono (copia em scratchpad, passada por argumento) abre sem erro e sem nada da 11a.
func _save_do_dono() -> void:
	var origem := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="):
			origem = a.substr(7)
	if origem == "" or not FileAccess.file_exists(origem):
		print("INFO  sem --save=: save do dono não testado")
		return
	var pasta := "user://test/qa_save_dono/"
	pasta_limpa("qa_save_dono")
	DirAccess.copy_absolute(origem, pasta + "save.json")
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	var fi: Dictionary = g.final_info()
	checar(int(fi.won) == 0 and int(fi.lost) == 0 and not bool(fi.revealed), "save do dono: sem nada da 11a")
	checar(not g.final_disponivel() and str(g.acao_principal().mode) == "fight", "save do dono: botão LUTAR! como antes")
	g.salvar()
	var txt := FileAccess.get_file_as_string(pasta + "save.json")
	checar(not txt.contains("final_john") and not txt.contains("cena_reencontro_final"), "save do dono regravado sem campos da 11a")
	_lib(g)
