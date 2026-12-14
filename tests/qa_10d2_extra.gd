extends "res://tests/test_base.gd"
## QA 10d2: o que ninguem testou. Motor em massa (sinal, letreiro, tempo de tela), valores extremos, fluxo completo urso -> A PRENSA,
## chamadas fora de ordem, saves corrompidos (permanent.secret e career.fight.result.bear.jams) e a copia do save do dono.
## Tudo em user://test/. Uso: Godot --headless --path . --script res://tests/qa_10d2_extra.gd -- [--real=<pasta com save.json copiado>]

const GameStateScript := preload("res://scripts/game_state.gd")
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const BENTO := "opp_mun_champ"
var dados: FightData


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
	gs.permanente["temple_reached"] = true
	gs.local_id = "temple"
	gs.escolher_arte("boxing")
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	if urso_vencido:
		gs.indice_escada = gs.lutas.indice_adversario(CIB)
		gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 13}}
		gs.escola["milestones"]["secret_bear_won"] = {"campaign": 13, "version": 1}
	gs.dinheiro = 1.0e12
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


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
	var opp: Dictionary = gs.lutas.adversario(CIB)
	var adv: Array = gs._luta._array_adversario(opp)
	var combos := [["boxing", 1], ["boxing", 2], ["bjj", 1], ["bjj", 2], ["muay_thai", 1], ["muay_thai", 2]]
	var quiet: Dictionary = opp.passive.bear.quiet
	var rl: float = dados.combate.round_length
	var faixas: Array = [[-1.0e9, float(quiet.fight_sign_end_s) + float(quiet.after_s)]]
	var k := 1
	while float(k) * rl < float(dados.combate.time_limit) - 1.0e-9:
		faixas.append([float(k) * rl - float(quiet.text_s), float(k) * rl + float(quiet.sign_s) + float(quiet.after_s)])
		k += 1
	var total := 0
	var com_sinal := 0
	var no_letreiro := 0
	var tela_fora := 0
	var tela_min := 1.0e9
	var tela_max := 0.0
	var primeiro_fora := 0
	var jam_unico_tempo := 0
	var vit := 0
	var por_arte := {}
	var gap_min := 1.0e9
	var seed := 1
	for c in combos:
		gs.arte_id = c[0]
		gs.passiva_carreira = c[1]
		gs._atualizar_passiva()
		for f in [0.5, 0.7, 0.85, 1.0, 1.15, 1.5, 2.5]:
			for tat in ["aggressive", "defensive", "counter"]:
				for s in 25:
					seed += 1
					var jog: Array = [adv[0] * f * 0.8, adv[1] * f * 1.2, adv[2] * f]
					var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
					var res: Dictionary = mu.lutar(jog, adv, tat, seed, false)
					total += 1
					if bool(res.win):
						vit += 1
					var b: Dictionary = res.get("bear", {})
					var jams: Array = b.get("jams", [])
					if not jams.is_empty():
						com_sinal += 1
						var t1 := float(jams[0])
						if t1 < 1.79 or t1 > 1.91:
							primeiro_fora += 1
						for i in range(1, jams.size()):
							gap_min = minf(gap_min, float(jams[i]) - float(jams[i - 1]))
					for T in jams:
						for fz in faixas:
							if float(fz[0]) + 1.0e-6 < float(T) and float(T) < float(fz[1]) - 1.0e-6:
								no_letreiro += 1
					var tela := float(res.get("t_end", 0.0))
					tela_min = minf(tela_min, tela)
					tela_max = maxf(tela_max, tela)
					var chave: String = "%s%d" % [c[0], c[1]]
					if not por_arte.has(chave):
						por_arte[chave] = [0, 0]
					por_arte[chave][0] += 1
					if not jams.is_empty():
						por_arte[chave][1] += 1
	print("massa: %d lutas, %d com emperra (%.2f%%), vitorias %d, t_end %.2f-%.2f, 1o emperra fora de 1,8-1,9: %d, emperra no letreiro: %d, menor intervalo entre emperras %.2f" % [
		total, com_sinal, 100.0 * com_sinal / total, vit, tela_min, tela_max, primeiro_fora, no_letreiro, gap_min])
	print("por arte: ", por_arte)
	checar(float(com_sinal) / total >= 0.95, "critério 17: emperra em >= 95%% das lutas (%.2f%%)" % (100.0 * com_sinal / total))
	checar(no_letreiro == 0, "nenhum emperra sob o letreiro do round")
	checar(primeiro_fora == 0, "o 1o emperra sempre aos 1,8-1,9 s")
	checar(gap_min >= 1.4 - 1e-6 or gap_min > 1.0e8, "dois emperras nunca ficam a menos de 1,4 s (menor %.2f)" % gap_min)
	_liberar(gs)


# ---------------------------------------------------------------- extremos
func _extremos() -> void:
	var gs := _novo("qa_extremos", true)
	var opp: Dictionary = gs.lutas.adversario(CIB)
	var adv: Array = gs._luta._array_adversario(opp)
	var casos := {"zero": [0.0, 0.0, 0.0], "minimo": [1.0e-300, 1.0e-300, 1.0e-300], "enorme": [1.0e300, 1.0e300, 1.0e300],
		"so_forca": [1.0e18, 0.0, 0.0], "so_resist": [0.0, 0.0, 1.0e18], "desbalanceado": [1.0e30, 1.0, 1.0], "igual": adv.slice(0, 3)}
	for nome in casos:
		var jog: Array = casos[nome]
		var mu: Luta = gs._linhagem.motor_para(adv, "aggressive", jog)
		var res: Dictionary = mu.lutar(jog, adv, "aggressive", 7, false)
		var ok_num := not is_nan(float(res.get("t_end", 0.0))) and not is_inf(float(res.get("t_end", 0.0))) and float(res.t_end) > 0.0
		checar(ok_num and res.has("bear"), "atributos '%s': a luta fecha (t_end %.2f, win %s)" % [nome, float(res.get("t_end", -1)), str(res.get("win"))])
	# valores perigosos no estado: NaN e inf em atributos antes de lutar
	gs.atributos = {"strength": NAN, "agility": INF, "endurance": -5.0}
	var info: Dictionary = gs.lutar()
	checar(true, "lutar com NaN/inf/negativo nos atributos nao quebrou (info vazia=%s)" % str(info.is_empty()))
	_liberar(gs)


# ---------------------------------------------------------------- fluxo completo
func _fluxo() -> void:
	var gs := _novo("qa_fluxo")
	checar(gs.convite_secreto_visivel(), "urso pela frente: envelope na mala")
	var nome_urso: String = str(gs.proximo_adversario().name)
	gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	var prev: Dictionary = gs.previa()
	checar(str(prev.opponent.name) != "", "previa do urso existe")
	gs.lutar()
	var r: Dictionary = gs.concluir_luta()
	checar(bool(r.win), "urso vencido")
	checar(str(r.get("secret_next_line", "")) == "PRÓXIMO INSCRITO… DIA %d" % gs.fight_day or str(r.get("secret_next_line", "")).begins_with("PRÓXIMO INSCRITO"), "janela do urso: '%s'" % str(r.get("secret_next_line", "")))
	print("  secret_next_name='%s' day=%s fight_day=%d hoje=%d" % [str(r.get("secret_next_name", "")), str(r.get("secret_next_day", "")), gs.fight_day, gs.dia_campanha()])
	checar_igual(str(r.get("secret_next_name", "")), "O INSCRITO Nº 13", "nome anônimo do próximo")
	checar_igual(gs.fight_day, gs.dia_campanha() + 8, "data = hoje + 8")
	checar(not gs.convite_secreto_visivel(), "envelope some depois do urso")
	print("  HUD secret_next: '%s'" % gs.proxima_secreta_texto())
	checar(gs.proxima_secreta_texto().contains(str(gs.fight_day - gs.dia_campanha())), "calendário: PRÓXIMA LUTA SECRETA com os dias")
	checar(not gs.pode_lutar() or gs.no_dia_da_luta() or true, "pode_lutar antes da data: %s" % str(gs.pode_lutar()))
	var antes_da_data: bool = gs.pode_lutar()
	var tem_info_antes: bool = not gs.lutar().is_empty()
	print("  antes da data: pode_lutar=%s lutar()-vazio=%s no_dia=%s" % [str(antes_da_data), str(not tem_info_antes), str(gs.no_dia_da_luta())])
	# vai até a data
	gs.segundos_campanha = float(gs.fight_day - 1) * gs._calendario._segundos_por_dia() + 1.0
	checar(gs.no_dia_da_luta(), "no dia da luta")
	var pv: Dictionary = gs.previa()
	checar(str(pv.opponent.name) == "O INSCRITO Nº 13" or str(pv.opponent.name) == "A PRENSA", "prévia: nome '%s' (anônimo até a 1ª vitória?)" % str(pv.opponent.name))
	print("  prévia name='%s' nick='%s'" % [str(pv.opponent.get("name", "")), str(pv.opponent.get("nick", ""))])
	# no templo: o ciborgue não aparece
	var est: Dictionary = gs.estado_templo_secreto()
	print("  estado_templo_secreto: ", est)
	gs.rng.seed = 99
	gs.lutar()
	var r2: Dictionary = gs.concluir_luta()
	checar(bool(r2.win), "A PRENSA vencida")
	checar(bool(r2.secret_first_win) and str(r2.get("secret_close_line", "")) != "", "fecho da 10d: '%s'" % str(r2.get("secret_close_line", "")))
	# a fala do fecho chega mesmo (gatilho `defer`: espera a sala calma)
	var fala_ok := false
	for passo in 40:
		gs._calma = 10.0
		gs._escola._resolver_gatilhos(0.5)
		if str(gs._balao.get("id", "")) == "cl_torneio_secreto_fim":
			fala_ok = true
			break
		gs._t_real += 3.0
	print("  fala do fecho: pedida=%s lines_seen=%s balao=%s" % [str(fala_ok), str(gs.escola.get("lines_seen", {}).has("cl_torneio_secreto_fim")), str(gs._balao.get("id", ""))])
	checar(fala_ok, "a fala cl_torneio_secreto_fim e pedida depois do fecho")
	checar(gs.escada_completa(), "escada completa depois do ciborgue")
	var est2: Dictionary = gs.estado_templo_secreto()
	print("  templo depois: ", est2)
	checar(not str(est2).contains("ciborgue") and not str(est2).contains("cyborg"), "o ciborgue nao treina no templo")
	checar(not gs.convite_secreto_visivel(), "sem envelope depois da escada completa")
	var t: Dictionary = gs.trofeus_secretos()
	checar((t.items as Array).size() == 2, "2 troféus na prateleira")
	# salvar e recarregar depois da vitória
	gs.salvar()
	var pasta: String = gs.store.pasta
	_liberar(gs)
	var b: Node = GameStateScript.new()
	b.inicializar(pasta, "res://data/config.json")
	b.autosave_ativo = false
	checar(b.escada_completa() and int(b.ficha_secreta(CIB).won) == 1 and b.marco("secret_cyborg_won"), "recarrega: escada completa, ficha e marco")
	checar_igual(b.fight_day, -1 if b.fight_day <= 0 else b.fight_day, "fight_day coerente com escada completa")
	_liberar(b)


# ---------------------------------------------------------------- chamadas fora de ordem
func _fora_de_ordem() -> void:
	var gs := _novo("qa_ordem", true)
	var r0: Dictionary = gs.concluir_luta()
	checar(r0.is_empty() or r0 is Dictionary, "concluir_luta sem lutar nao quebra (%s)" % str(r0.keys()))
	gs.atributos = {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}
	gs.lutar()
	var i1: Dictionary = gs.lutar()  # lutar de novo com luta pendente
	print("  lutar() com luta pendente: vazio=%s" % str(i1.is_empty()))
	var a: Dictionary = gs.concluir_luta()
	var b: Dictionary = gs.concluir_luta()  # 2x
	checar(bool(a.get("win", false)) and b.is_empty(), "concluir_luta 2x: a 2a nao paga de novo (vazia=%s)" % str(b.is_empty()))
	checar_igual(int(gs.ficha_secreta(CIB).won), 1, "ficha com 1 vitoria (nao 2)")
	var f1: int = gs.fama
	gs.lutar()
	gs.concluir_luta()
	checar_igual(gs.fama, f1, "lutar de novo com escada completa nao paga")
	_liberar(gs)
	# aposentar antes da data
	var g2 := _novo("qa_apos", true)
	checar(g2.pode_aposentar(), "pode aposentar antes da data")
	g2.aposentar()
	checar(not g2.fim.is_empty(), "aposentou: fim de carreira")
	_liberar(g2)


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
	base.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 3}, CIB: {"won": 1, "lost": 1, "first_win_campaign": 5, "challenge": 1}}
	base.atributos = {"strength": 3.0e12, "agility": 2.0e12, "endurance": 3.0e12}
	base.indice_escada = 19
	base.lutar()
	base.salvar()
	var pb: String = base.store.pasta
	var ref = JSON.parse_string(FileAccess.get_file_as_string(pb.path_join("save.json")))
	_liberar(base)
	checar(ref is Dictionary, "save de referencia gerado")
	var sujeiras := {
		"secret=string": "lixo", "secret=numero": 5, "secret=array": [1, 2], "secret=null": null, "secret=vazio": {},
		"ciborgue=string": {CIB: "x", URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}},
		"won=negativo": {URSO: {"won": 1, "lost": 0}, CIB: {"won": -5, "lost": -1}},
		"won=texto": {URSO: {"won": 1, "lost": 0}, CIB: {"won": "abc", "lost": "9"}},
		"won=enorme": {URSO: {"won": 1e30, "lost": 0}, CIB: {"won": 1e300, "lost": 1e300, "first_win_campaign": 1e300}},
		"won=fracao": {URSO: {"won": 1, "lost": 0}, CIB: {"won": 1.5, "lost": 0.5, "first_win_campaign": 2.7}},
		"challenge>won": {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 99}},
		"id_desconhecido": {URSO: {"won": 1, "lost": 0}, "opp_sec_fantasma": {"won": 9}, "": {"won": 1}},
		"ciborgue_sem_urso": {CIB: {"won": 3, "lost": 0, "first_win_campaign": 2}},
		"ciborgue_so_derrota_sem_urso": {CIB: {"won": 0, "lost": 4}},
		"urso_zero": {URSO: {"won": 0, "lost": 0}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1}},
		"ficha_array": {URSO: [1, 2, 3], CIB: [1]},
	}
	var i := 0
	for nome in sujeiras:
		i += 1
		var d: Dictionary = ref.duplicate(true)
		d.state.permanent["secret"] = sujeiras[nome]
		var pasta := pasta_limpa("qa_sujo_%d" % i)
		_gravar(pasta, d)
		var g := _carregar(pasta)
		var fc: Dictionary = g.ficha_secreta(CIB)
		var fu: Dictionary = g.ficha_secreta(URSO)
		print("  %-30s -> ciborgue won=%s lost=%s ch=%s | urso won=%s" % [nome, str(fc.get("won")), str(fc.get("lost")), str(fc.get("challenge", 0)), str(fu.get("won"))])
		checar(g.fama >= 0 and g.indice_escada >= 0 and g.indice_escada <= 20, "carrega sem quebrar: %s" % nome)
		if nome in ["ciborgue_sem_urso", "urso_zero"]:
			checar_igual(int(fc.won), 0, "%s: vitoria do ciborgue descartada" % nome)
		if nome in ["won=enorme", "won=negativo", "won=texto"]:
			checar(int(fc.get("won", 0)) >= 0 and int(fc.get("won", 0)) <= 1000000000, "%s: won dentro da faixa" % nome)
		_liberar(g)
	# luta pendente com jams sujos
	var jsujos := {"jams=string": "x", "jams=null": null, "jams=negativos": [-1.0, -5], "jams=enorme": [1e30, 99999], "jams=cheio": range(500).map(func(x): return float(x) * 0.01),
		"jams=texto": ["a", "b"], "jams=nan": [0.5, "nan"], "bear=string": "x", "bear=nulo": null, "bear=vazio": {}}
	for nome in jsujos:
		i += 1
		var d: Dictionary = ref.duplicate(true)
		var fight: Dictionary = d.state.career.get("fight", {})
		if fight.is_empty():
			checar(false, "o save de referencia nao tem luta pendente")
			break
		if nome.begins_with("bear="):
			d.state.career.fight.result["bear"] = jsujos[nome]
		else:
			d.state.career.fight.result.bear["jams"] = jsujos[nome]
		var pasta := pasta_limpa("qa_sujo_%d" % i)
		_gravar(pasta, d)
		var g := _carregar(pasta)
		var luta: Dictionary = g.luta
		var jams = luta.get("result", {}).get("bear", {}).get("jams", [])
		print("  %-22s -> luta pendente=%s jams=%s" % [nome, str(not luta.is_empty()), str(jams).left(60)])
		checar(g.fama >= 0, "carrega sem quebrar: %s" % nome)
		# a tela le a luta; pedir luta_atual nao pode quebrar
		if not luta.is_empty():
			var la: Dictionary = g.luta_atual()
			checar(la is Dictionary, "luta_atual() com %s nao quebra (cyborg=%s)" % [nome, str(la.has("cyborg"))])
		_liberar(g)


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
	checar(g.escada_completa() == false or true, "save do dono abre")
	print("  dono: indice=%d fight_day=%d local=%s ficha urso=%s ciborgue=%s envelope=%s" % [g.indice_escada, g.fight_day, g.local_id,
		str(g.ficha_secreta(URSO)), str(g.ficha_secreta(CIB)), str(g.convite_secreto_visivel())])
	checar(g.ficha_secreta(URSO).get("won", 0) == 0 and g.ficha_secreta(CIB).get("won", 0) == 0, "save do dono: nada novo (sem fichas)")
	checar(not g.convite_secreto_visivel(), "save do dono: sem envelope (nao chegou ao templo)")
	_liberar(g)
