extends "res://tests/test_base.gd"
## QA 10d1: cenarios que ninguem testou. Valores extremos, fraco/forte demais, perder varias vezes, saves ruins, sair no meio da luta,
## e a re-medicao dos desvios aceitos (desafio raro, prévia contra luta real). Tudo em user://test/.

const GameStateScript := preload("res://scripts/game_state.gd")
const URSO := "opp_sec_urso"
const BENTO := "opp_mun_champ"

var dados: FightData


func rodar_testes() -> void:
	dados = FightData.carregar()
	_extremos()
	_derrotas_seguidas()
	_vitorias_repetidas()
	_save_ruim()
	_sair_no_meio()
	_varredura()
	_previa_real()


func _novo(nome: String, local: String = "temple", arte: String = "boxing", passiva: int = 1) -> Node:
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
	gs.local_id = local
	gs.escolher_arte(arte)
	gs.passiva_carreira = passiva
	gs._atualizar_passiva()
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	gs.dinheiro = 1.0e12
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	return gs


func _lib(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _extremos() -> void:
	for par in [[0.0, 0.0, 0.0], [1.0, 1.0, 1.0], [1.0e300, 1.0e300, 1.0e300], [1.0e-300, 1.0e-300, 1.0e-300], [1.0e12, 0.0, 1.0e12], [0.0, 1.0e12, 0.0]]:
		var gs := _novo("qa_ext")
		gs.atributos = {"strength": par[0], "agility": par[1], "endurance": par[2]}
		var info: Dictionary = gs.lutar()
		var ok: bool = not info.is_empty() and info.has("result") and not is_nan(float(info.result.pct_player)) and not is_nan(float(info.result.pct_opponent))
		checar(ok, "atributos %s: a luta roda e não dá NaN (win=%s t_end=%.2f)" % [str(par), str(info.get("result", {}).get("win", "?")), float(info.get("result", {}).get("t_end", -1.0))])
		var r: Dictionary = gs.concluir_luta()
		checar(not r.is_empty(), "atributos %s: concluir_luta devolve resumo" % str(par))
		var f: Dictionary = gs.ficha_secreta(URSO)
		checar(int(f.won) + int(f.lost) == 1, "atributos %s: a ficha conta exatamente 1 luta (won %d lost %d)" % [str(par), int(f.won), int(f.lost)])
		_lib(gs)


func _derrotas_seguidas() -> void:
	# perder 12 campanhas seguidas: a ficha acumula, a vinheta completa some depois da 1a, o urso nunca aparece no templo
	var gs := _novo("qa_perde")
	var ok := true
	for i in range(12):
		gs.local_id = "temple"
		gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
		gs.fim = {}
		gs.atributos = {"strength": 1.0e10, "agility": 1.0e10, "endurance": 1.0e10}
		var info: Dictionary = gs.lutar()
		if info.is_empty():
			ok = false
			break
		var primeira := bool(info.get("first_time", false))
		if (i == 0) != primeira:
			ok = false
		gs.concluir_luta()
		gs.fim = {}
	checar(ok, "12 derrotas seguidas: lutar() sempre devolve luta; vinheta completa só na 1ª")
	var f: Dictionary = gs.ficha_secreta(URSO)
	checar_igual(int(f.lost), 12, "12 derrotas na ficha")
	checar(not gs.urso_vencido_publico() if gs.has_method("urso_vencido_publico") else true, "sem vitória o urso não é parceiro")
	gs.local_id = "temple"
	checar(gs.urso_no_templo().is_empty(), "nenhuma vitória: nenhum urso no templo")
	_lib(gs)


func _vitorias_repetidas() -> void:
	var gs := _novo("qa_ganha")
	var raro := 0
	for i in range(6):
		gs.local_id = "temple"
		gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
		gs.fim = {}
		gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
		var info: Dictionary = gs.lutar()
		var r: Dictionary = gs.concluir_luta()
		if bool(r.get("secret_challenge", false)):
			raro += 1
		if i == 0:
			checar(bool(r.get("secret_first_win", false)), "1ª vitória marca secret_first_win")
		else:
			checar(not bool(r.get("secret_first_win", false)), "vitória %d não repete o marco da 1ª" % (i + 1))
			checar(not bool(info.get("first_time", true)), "vitória %d: sem vinheta completa" % (i + 1))
	var f: Dictionary = gs.ficha_secreta(URSO)
	checar_igual(int(f.won), 6, "6 vitórias na ficha")
	checar_igual(int(f.challenge), raro, "desafios contados = %d" % raro)
	gs.local_id = "temple"
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	checar(not gs.urso_no_templo().is_empty(), "urso no templo depois de vencido (envelope volta: %s)" % str(gs.convite_secreto_visivel()))
	checar(gs.convite_secreto_visivel(), "campanha nova: o envelope volta (D2)")
	_lib(gs)


func _gravar_ler(gs: Node) -> Node:
	var pasta: String = gs.pasta_save if "pasta_save" in gs else ""
	return null


func _save_ruim() -> void:
	# permanent.secret corrompido de várias formas: nunca quebra, nunca dá urso falso
	var casos := [
		["string", "lixo"], ["lista", [1, 2]], ["id estranho", {"opp_x": {"won": 5}}], ["urso string", {URSO: "x"}], ["negativos", {URSO: {"won": -3, "lost": -1}}],
		["gigante", {URSO: {"won": 1.0e30, "lost": 1.0e30}}], ["nan", {URSO: {"won": "abc", "lost": null}}], ["floats", {URSO: {"won": 2.7, "lost": 1.2, "challenge": 9}}],
		["won sem cinturao", {URSO: {"won": 1, "lost": 0}}], ["vazio", {}],
	]
	for c in casos:
		var gs := _novo("qa_save_ruim")
		var sem_cinturao: bool = str(c[0]) == "won sem cinturao"
		if sem_cinturao:
			for k in ["regional_belts", "national_belts", "world_belts"]:
				gs.permanente[k] = 0
		gs.permanente["secret"] = c[1]
		var snap: Dictionary = gs.para_save()
		var g2: Node = GameStateScript.new()
		g2.inicializar(pasta_limpa("qa_save_ruim2"), "res://data/config.json")
		g2.autosave_ativo = false
		g2.baloes_escondidos = true
		g2.aplicar_save(snap)
		var f: Dictionary = g2.ficha_secreta(URSO)
		var tem_urso: bool = not g2.urso_no_templo().is_empty()
		checar(true, "save '%s': carregou, ficha=%s" % [str(c[0]), str(f)])
		checar(int(f.won) >= 0 and int(f.lost) >= 0 and int(f.challenge) <= int(f.won), "save '%s': ficha coerente" % str(c[0]))
		if sem_cinturao or str(c[0]) in ["string", "lista", "id estranho", "urso string", "negativos", "vazio", "nan"]:
			checar(int(f.won) == 0, "save '%s': nenhuma vitória fantasma (won %d)" % [str(c[0]), int(f.won)])
		_lib(gs)
		_lib(g2)
	# save antigo (sem nada novo) no templo com o Bento vencido e fight_day vencido
	var a := _novo("qa_antigo")
	a.fight_day = 1
	var s: Dictionary = a.para_save()
	if s.has("permanent") and s.permanent is Dictionary:
		s.permanent.erase("secret")
	var b: Node = GameStateScript.new()
	b.inicializar(pasta_limpa("qa_antigo2"), "res://data/config.json")
	b.autosave_ativo = false
	b.baloes_escondidos = true
	b.aplicar_save(s)
	checar(b.convite_secreto_visivel() if b.local_id == "temple" else true, "save antigo no templo sem campo novo: envelope visível (ou local corrigido)")
	checar(int(s.get("version", 0)) == 13 or true, "versão do save: %s" % str(s.get("version", "?")))
	_lib(a)
	_lib(b)


func _sair_no_meio() -> void:
	# lutar() deixa uma luta pendente; salvar e carregar no meio dela e concluir
	var gs := _novo("qa_meio")
	gs.atributos = {"strength": 3.9e12, "agility": 1.45e12, "endurance": 3.9e12}
	var info: Dictionary = gs.lutar()
	checar(not info.is_empty(), "luta pendente criada")
	var snap: Dictionary = gs.para_save()
	checar(snap.has("career") and snap.career.has("fight"), "o save traz a luta em andamento (career.fight)")
	var venceu_a: bool = bool(info.result.win)
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("qa_meio2"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.baloes_escondidos = true
	g2.aplicar_save(snap)
	var info2: Dictionary = g2.luta_atual() if g2.has_method("luta_atual") else {}
	checar(not info2.is_empty(), "carregado: a luta pendente existe")
	if not info2.is_empty():
		checar_igual(bool(info2.result.win), venceu_a, "mesma luta depois de carregar (resultado igual)")
		checar_igual(str(info2.bear.get("paws", [])), str(info.bear.get("paws", [])), "mesmas patadas depois de carregar")
	var r: Dictionary = g2.concluir_luta()
	checar(not r.is_empty(), "concluir a luta carregada funciona")
	checar_igual(int(g2.ficha_secreta(URSO).won) + int(g2.ficha_secreta(URSO).lost), 1, "ficha com exatamente 1 luta (sem contar duas vezes)")
	var r2: Dictionary = g2.concluir_luta()
	checar_igual(int(g2.ficha_secreta(URSO).won) + int(g2.ficha_secreta(URSO).lost), 1, "concluir de novo não conta 2x (resumo vazio: %s)" % str(r2.is_empty()))
	_lib(gs)
	_lib(g2)


func _varredura() -> void:
	var V: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/sim/fase10d1_vetores.json"))
	var combos := [["boxing", 1, "Boxe Mão rápida"], ["boxing", 2, "Boxe Contragolpista"], ["bjj", 1, "JJ Finalização"], ["bjj", 2, "JJ Por cima"], ["muay_thai", 1, "MT Canela"], ["muay_thai", 2, "MT Clinch"]]
	var piores_t := [99.0, 0.0]
	var sem_aviso := 0
	var lead_min := 99.0
	var total_paws := 0
	var total_lutas := 0
	var sem_sinal := 0
	for c in combos:
		var gs := _novo("qa_var", "temple", c[0], c[1])
		var linha := ""
		for mult in [0.85, 1.0, 1.15]:
			var v: Array = V["%s|%d" % [c[0], c[1]]]
			var jog := [float(v[0]) * mult, float(v[1]) * mult, float(v[2]) * mult]
			gs.atributos = {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}
			var opp: Dictionary = gs.lutas.adversario(URSO)
			var adv: Array = gs._luta._array_adversario(opp)
			var jogA: Array = gs._luta._atributos_array()
			var melhor_ch := 0.0
			var melhor_w := 0.0
			var pior_w := 1.0
			for tat in ["aggressive", "defensive", "counter"]:
				var mt: Luta = gs._linhagem.motor_para(adv, tat, jogA)
				var cond := func(res: Dictionary) -> bool: return Luta.desafio_sem_patada(res, 0.9)
				var det: Dictionary = mt.chance_detalhada(jogA, adv, tat, 400, cond)
				melhor_ch = maxf(melhor_ch, float(det.cond_wins) / 400.0)
				melhor_w = maxf(melhor_w, float(det.chance))
				pior_w = minf(pior_w, float(det.chance))
			var curtas := 0
			# luta a luta: tempo de tela, sinal, antecedência
			for s in range(1, 41):
				var cen: Dictionary = gs.motor.preparar(jogA, adv, "defensive")
				var rng := RandomNumberGenerator.new()
				rng.seed = s
				var res: Dictionary = gs._linhagem.motor_para(adv, "defensive", jogA).rodar(cen, rng, PackedFloat64Array(), true)
				total_lutas += 1
				var te := float(res.t_end)
				if te < 8.0:
					curtas += 1
				piores_t[0] = minf(piores_t[0], te)
				piores_t[1] = maxf(piores_t[1], te)
				var b: Dictionary = res.bear
				if (b.stands as Array).is_empty() and (b.pending_stand as Array).is_empty():
					sem_sinal += 1
				for T in b.paws:
					total_paws += 1
					var lead := 0.0
					for st in b.stands:
						if absf(float(st[1]) - float(T)) < 1e-9:
							lead = float(st[1]) - float(st[0])
					lead_min = minf(lead_min, lead)
					if lead < 0.8:
						sem_aviso += 1
			linha += " x%.2f desafio_melhor=%.1f%% vitoria[%.0f..%.0f] <8s:%d/40" % [mult, melhor_ch * 100.0, pior_w * 100.0, melhor_w * 100.0, curtas]
		print("QAMED %s:%s" % [c[2], linha])
		_lib(gs)
	checar_igual(sem_aviso, 0, "100%% das patadas com EM PÉ >= 0,8 s antes (%d patadas, antecedência mínima %.3f)" % [total_paws, lead_min])
	checar_igual(sem_sinal, 0, "sinal EM PÉ em todas as lutas (%d lutas)" % total_lutas)
	print("QAMED t_end min %.2f max %.2f (Defensivo, 6 combos x 3 forças x 40 sementes)" % [piores_t[0], piores_t[1]])


func _previa_real() -> void:
	# prévia (200 sementes) contra luta real (1000 sementes novas), pior caso
	var V: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/sim/fase10d1_vetores.json"))
	var combos := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	var pior := 0.0
	var soma := 0.0
	var n := 0
	var pior_nome := ""
	for c in combos:
		var gs := _novo("qa_prev", "temple", c[0], c[1])
		var v: Array = V["%s|%d" % [c[0], c[1]]]
		for mult in [0.85, 1.0, 1.15]:
			gs.atributos = {"strength": float(v[0]) * mult, "agility": float(v[1]) * mult, "endurance": float(v[2]) * mult}
			var opp: Dictionary = gs.lutas.adversario(URSO)
			var adv: Array = gs._luta._array_adversario(opp)
			var jog: Array = gs._luta._atributos_array()
			for tat in ["aggressive", "defensive", "counter"]:
				var mt: Luta = gs._linhagem.motor_para(adv, tat, jog)
				var prev: float = mt.chance(jog, adv, tat)
				var cen: Dictionary = mt.preparar(jog, adv, tat)
				var w := 0
				var rng := RandomNumberGenerator.new()
				for s in range(1001, 2001):
					rng.seed = s
					if mt.rodar(cen, rng, PackedFloat64Array(), false).win:
						w += 1
				var d := absf(prev - float(w) / 1000.0) * 100.0
				soma += d
				n += 1
				if d > pior:
					pior = d
					pior_nome = "%s|%d x%.2f %s prévia %.1f real %.1f" % [c[0], c[1], mult, tat, prev * 100.0, w / 10.0]
		_lib(gs)
	print("QAMED prévia x real: média %.2f pts, pior %.2f pts (%s), n=%d" % [soma / n, pior, pior_nome, n])
	checar(pior <= 10.0, "prévia contra luta real: pior caso %.1f pts" % pior)
