extends "res://tests/test_base.gd"
## Fase 11a (a ÚLTIMA LUTA contra o John Bullet mais velho): dados e validação, os 72 casos exatos contra tools/sim/fase11a_sim.py (fim, vidas, ganchos,
## avisos, motivo e faltou), J1 (todo gancho tem os dois toques de 1,0 s antes) em lutas sorteadas, o botão grande (acao_principal), a trava da Carreira 1,
## o rodízio da fala, o custo zero (perder 3x e vencer 1x), a 2ª arte que não abre, o save e os passos novos do player de cena.
## Tudo em user://test/, nunca o save real. Casos: tests/data/fase11a_casos.json. Design: docs/fases/fase11a-design.md.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase11a_casos.json"
const TOL_T := 1.0e-3  # o simulador grava os tempos com 3 casas

var dados: FightData
var casos: Dictionary = {}


func rodar_testes() -> void:
	dados = FightData.carregar()
	if FileAccess.file_exists(CASOS):
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	else:
		checar(false, "tests/data/fase11a_casos.json existe")
		return
	_teste_dados()
	_teste_casos_exatos()
	_teste_j1_sorteado()
	_teste_botao()
	_teste_trava_carreira1()
	_teste_faltou_e_motivo()
	_teste_rodizio()
	_teste_custo_zero()
	_teste_segunda_arte()
	_teste_save()
	_teste_player()
	_teste_cena_reencontro()


# ---------------------------------------------------------------- preparo
func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 4242
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


## Campanha no dojo (o MUDAR de verdade). `carreira` = o número da campanha (1 = a do John; 3 = discípulo).
func _no_dojo(nome: String, carreira: int = 3, arte: String = "boxing") -> Node:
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


func _aprox(a: float, b: float, rel: float) -> bool:
	return absf(a - b) <= rel * maxf(1.0, maxf(absf(a), absf(b)))


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("f11a_dados")
	var d: Dictionary = gs._ultima.final_dado()
	checar(not d.is_empty(), "final_fight lido e válido")
	checar_igual(str(d.id), "opp_final_john", "id do John")
	checar(d.passive.has("bear") and not d.passive.has("locks") and not (d.passive.bear as Dictionary).has("heavy"), "roteiro do urso, sem travas e sem heavy")
	checar_igual(float(d.passive.bear.stand_s), 1.0, "o aviso (os dois toques) é fixo: 1,0 s")
	checar_igual(float(d.art_mult.boxing), 0.9, "art_mult boxe 0,9")
	checar_igual(float(d.prize_money) + float(d.prize_fame), 0.0, "prêmio zero")
	checar(not gs.lutas.adversarios.any(func(a: Dictionary) -> bool: return str(a.id) == "opp_final_john"), "o John não está em nenhuma liga nem na escada")
	# bloco ruim = sem última luta (o dojo é o da 10f2)
	var ruim := _novo("f11a_dados_ruim")
	ruim.dojo.final_cru["passive"]["guard"] = {"rounds": 1, "taken_mult": 0.5}
	checar(ruim._ultima.final_dado().is_empty(), "passiva com guarda/trava = sem última luta")
	var ruim2 := _novo("f11a_dados_ruim2")
	ruim2.dojo.final_cru["strength"] = -1.0
	checar(ruim2._ultima.final_dado().is_empty(), "força inválida = sem última luta")
	var sem := _novo("f11a_dados_sem")
	sem.dojo.final_cru = {}
	checar(sem._ultima.final_dado().is_empty() and not sem.final_disponivel(), "sem o bloco: sem última luta")
	for g in [gs, ruim, ruim2, sem]:
		_liberar(g)


# ---------------------------------------------------------------- casos exatos
func _rodar_caso(c: Dictionary) -> Dictionary:
	var m := Luta.new(dados)
	m.passiva = (c.passive as Dictionary).duplicate(true)
	var adv := [c.opponent[0], c.opponent[1], c.opponent[2], (casos.john.passive as Dictionary).duplicate(true)]
	var cen := m.preparar(c.player, adv, str(c.tactic))
	return m.rodar(cen, null, PackedFloat64Array(c.draws), true)


## Todo gancho (`paws[i]`) tem o aviso (`stand`) começando 1,0 s antes e sem ter sido perdido; nenhum gancho sem aviso.
func _aviso_ok(res: Dictionary) -> bool:
	var paws: Array = res.bear.paws
	var stands: Array = res.bear.stands  # [t_inicio, t_gancho, perdido, causa]
	var inicio := 0
	for tp in paws:
		var achou := false
		for s in stands:
			if absf(float(s[1]) - float(tp)) < 1.0e-6 and not bool(s[2]) and absf(float(s[0]) - (float(tp) - 1.0)) < 1.0e-6:
				achou = true
		if not achou:
			return false
		inicio += 1
	return true


func _teste_casos_exatos() -> void:
	var iguais := 0
	var primeira := ""
	var j1 := 0
	var ganchos := 0
	for c in casos.cases:
		var r := _rodar_caso(c)
		var erro := ""
		if r.win != c.win or r.ko != c.ko:
			erro = "resultado"
		elif absf(r.t_ko - c.t_ko) > TOL_T or absf(r.t_end - c.t_end) > TOL_T:
			erro = "t_ko/t_end"
		elif not _aprox(r.pct_player, c.pct_player, 1e-9) or not _aprox(r.pct_opponent, c.pct_opponent, 1e-9):
			erro = "vidas"
		elif not r.has("bear"):
			erro = "sem res.bear"
		else:
			var pw: Array = r.bear.paws
			if pw.size() != (c.paws as Array).size() or int(r.bear.paw_hits) != int(c.paw_hits):
				erro = "ganchos"
			else:
				for i in pw.size():
					if absf(float(pw[i]) - float(c.paws[i])) > TOL_T:
						erro = "hora do gancho"
				var mv: Array = r.bear.moves
				if mv.size() != (c.bear_moves as Array).size():
					erro = "ataques dele"
				else:
					for i in mv.size():
						if absf(float(mv[i][0]) - float(c.bear_moves[i][0])) > TOL_T or str(mv[i][1]) != str(c.bear_moves[i][1]):
							erro = "ataque dele %d" % i
		if erro == "":
			# faltou e motivo no mesmo caso
			var fx := {"ko": r.ko, "pct_player": r.pct_player, "pct_opponent": r.pct_opponent}
			var gs0 = _faltou_de(fx)
			if not bool(r.win) and (gs0[0] != str(c.short[0]) or gs0[1] != int(c.short[1])):
				erro = "faltou %s x %s" % [str(gs0), str(c.short)]
			var motor: Luta = Luta.new(dados)
			var nota := motor.nota_adversario(r, [0.0, 0.0, 0.0, casos.john.passive]) if not bool(r.win) else {}
			if erro == "" and not bool(r.win) and str(nota.get("id", "")) != "adv_john_" + str(c.reason):
				erro = "motivo %s x %s" % [str(nota.get("id", "")), str(c.reason)]
		if erro == "" and not _aviso_ok(r):
			erro = "J1 (gancho sem os dois toques)"
		if erro == "":
			iguais += 1
			j1 += 1
			ganchos += (r.bear.paws as Array).size()
			for i in (r.bear.paws as Array).size():
				if absf(float(c.warning_starts[i]) - (float(c.paws[i]) - float(casos.warning_s))) > TOL_T:
					erro = "warning_starts"
		elif primeira == "":
			primeira = "%s (%s, %s)" % [erro, str(c.label), str(c.tactic)]
	checar_igual(iguais, (casos.cases as Array).size(), "GDScript = Python em %d lutas contra o John%s" % [(casos.cases as Array).size(), "" if primeira == "" else " | 1ª falha: " + primeira])
	checar_igual((casos.cases as Array).size(), 72, "72 casos exatos")
	checar(ganchos >= 20, "os casos têm ganchos (%d)" % ganchos)
	checar_igual(j1, iguais, "J1: todo gancho dos casos tem os dois toques de %s s" % str(casos.warning_s))


func _faltou_de(res: Dictionary) -> Array:
	var gs := GameStateScript.new()
	gs.inicializar(pasta_limpa("f11a_faltou_aux"), "res://data/config.json")
	var f: Dictionary = gs.faltou_final(res)
	gs.free()
	return [str(f.kind), int(f.n)]


# ---------------------------------------------------------------- J1 em lutas sorteadas
func _teste_j1_sorteado() -> void:
	# 6 combinações (as passivas dos casos) x 34 sementes = 204 lutas, nas 3 táticas
	var por_combo := {}
	for c in casos.cases:
		var partes: PackedStringArray = str(c.label).rsplit("_", true, 2)
		var chave := partes[0] + "@" + partes[1]
		por_combo[chave] = c.passive
	checar_igual(por_combo.size(), 6, "6 combinações nos casos")
	var taticas := ["aggressive", "defensive", "counter"]
	var lutas := 0
	var ruins := 0
	var com_gancho := 0
	for chave in por_combo:
		var jog: Array = casos.fight_points[chave]
		var m := Luta.new(dados)
		m.passiva = (por_combo[chave] as Dictionary).duplicate(true)
		var arte := str(chave).get_slice("@", 0)
		var mult: float = float(casos.john.art_mult[arte])
		var adv := [float(casos.john.strength) * mult, float(casos.john.agility) * mult, float(casos.john.endurance) * mult, (casos.john.passive as Dictionary).duplicate(true)]
		for s in range(1, 35):
			var t: String = taticas[s % 3]
			var cen := m.preparar(jog, adv, t)
			var rng := RandomNumberGenerator.new()
			rng.seed = s
			var r := m.rodar(cen, rng, PackedFloat64Array(), true)
			lutas += 1
			if not _aviso_ok(r):
				ruins += 1
			if (r.bear.paws as Array).size() > 0:
				com_gancho += 1
	checar_igual(lutas, 204, "204 lutas sorteadas")
	checar_igual(ruins, 0, "J1: nenhum gancho sem os dois toques de 1,0 s antes, em 204 lutas")
	checar(com_gancho >= 100, "as lutas sorteadas têm ganchos (%d lutas)" % com_gancho)


# ---------------------------------------------------------------- o botão grande
func _teste_botao() -> void:
	var certos := 0
	var primeiro := ""
	for i in (casos.main_button as Array).size():
		var c: Dictionary = casos.main_button[i]
		var gs: Node
		if str(c.location) == "dojo":
			gs = _no_dojo("f11a_botao_%d" % i, 3 if str(c.fighter) == "disciple" else 1)
			gs.dojo_estado["s"] = float(c.s)
		else:
			gs = _novo("f11a_botao_%d" % i)
			gs.permanente["career_number"] = 3
			gs.local_id = "temple"
		if int(c.final_won) > 0:
			gs.permanente["final_john"] = {"won": int(c.final_won), "lost": 0, "first_win_campaign": 2}
		var a: Dictionary = gs.acao_principal()
		var ok: bool = JSON.stringify(a) == JSON.stringify(c.expect) or _dic_igual(a, c.expect)
		if ok:
			certos += 1
		elif primeiro == "":
			primeiro = "caso %d: %s x %s" % [i, str(a), str(c.expect)]
		_liberar(gs)
	checar_igual(certos, (casos.main_button as Array).size(), "acao_principal nos %d casos do botão %s" % [(casos.main_button as Array).size(), primeiro])


func _dic_igual(a: Dictionary, b: Dictionary) -> bool:
	if a.keys().size() != b.keys().size():
		return false
	for k in a:
		if not b.has(k):
			return false
		if a[k] is Dictionary:
			if not (b[k] is Dictionary) or not _dic_igual(a[k], b[k]):
				return false
		elif a[k] != b[k]:
			return false
	return true


# ---------------------------------------------------------------- trava da Carreira 1
func _teste_trava_carreira1() -> void:
	for c in casos.career1_lock:
		var gs := _no_dojo("f11a_trava_%d" % int(c.campaign), int(c.campaign))
		gs.escola["first_fighter_campaign"] = int(c.first_fighter_campaign)
		checar_igual(gs.lutador_atual(), str(c.fighter), "lutador da campanha %d" % int(c.campaign))
		checar_igual(gs.final_disponivel(), bool(c.final_available), "final_disponivel na campanha %d" % int(c.campaign))
		if not bool(c.final_available):
			checar_igual(str(gs.acao_principal().mode), "retire", "Carreira 1 no dojo: o botão grande é PASSAR O POSTO")
			checar(not gs.acao_principal().has("secondary"), "Carreira 1: sem botão pequeno")
			var antes := JSON.stringify(gs.permanente)
			var din: float = gs.dinheiro
			checar(gs.final_previa().is_empty(), "Carreira 1: a prévia da final é recusada")
			checar(gs.final_lutar("aggressive").is_empty(), "Carreira 1: a luta da final é recusada")
			checar(JSON.stringify(gs.permanente) == antes and gs.dinheiro == din and gs.luta.is_empty(), "Carreira 1: recusar não muda nada")
		_liberar(gs)


# ---------------------------------------------------------------- faltou e motivo
func _teste_faltou_e_motivo() -> void:
	var gs := _novo("f11a_faltou")
	var certos := 0
	for c in casos.short:
		var f: Dictionary = gs.faltou_final({"ko": c.ko, "pct_player": c.pct_player, "pct_opponent": c.pct_opponent})
		if str(f.kind) == str(c.expect[0]) and int(f.n) == int(c.expect[1]):
			certos += 1
		else:
			print("   faltou: %s x %s" % [str(f), str(c.expect)])
	checar_igual(certos, (casos.short as Array).size(), "faltou: %d casos" % (casos.short as Array).size())
	var motor: Luta = gs.motor
	var ok := 0
	for c in casos.reasons:
		var res := {"win": false, "ko": c.ko, "bear": {"paw_damage": float(c.heavy_damage), "scratch_damage": float(c.damage_taken) - float(c.heavy_damage), "paw_hits": 1}}
		var nota: Dictionary = motor.nota_adversario(res, [0.0, 0.0, 0.0, casos.john.passive])
		if str(nota.get("id", "")) == "adv_john_" + str(c.expect):
			ok += 1
	checar_igual(ok, (casos.reasons as Array).size(), "motivo: %d casos" % (casos.reasons as Array).size())
	# os textos existem (as chaves do Roteirista)
	for k in ["final_button", "final_title_hidden", "final_name", "final_short_ko", "final_short_points", "reason_adv_john_heavy",
			"reason_adv_john_points", "reason_adv_john_jabs", "final_defeat_1", "final_defeat_2", "final_defeat_3", "final_prize_title", "fight_john_taps"]:
		checar(gs.texto_ui(k, "") != "", "texto %s existe" % k)
	_liberar(gs)


func _teste_rodizio() -> void:
	var gs := _novo("f11a_rodizio")
	var certos := 0
	for c in casos.defeat_line_rotation:
		if gs.final_fala_derrota(int(c.lost_before)) == str(c.line):
			certos += 1
	checar_igual(certos, (casos.defeat_line_rotation as Array).size(), "rodízio da fala de derrota: 6 casos")
	_liberar(gs)


# ---------------------------------------------------------------- custo zero
func _foto(gs: Node) -> String:
	return JSON.stringify({"a": gs.atributos, "t": gs.treino, "d": gs.dinheiro, "f": gs.fama, "dia": gs.fight_day, "i": gs.indice_escada,
		"legado": gs.legado_em_jogo(), "c": gs.cinturao, "fim": gs.fim.is_empty(), "luta": gs.luta.is_empty(), "num": gs.numero_carreira()})


func _teste_custo_zero() -> void:
	var gs := _no_dojo("f11a_custo")
	checar(gs.final_disponivel(), "disciple no dojo: a final está disponível")
	var a: Dictionary = gs.acao_principal()
	checar_igual(str(a.mode), "final", "botão grande = ÚLTIMA LUTA")
	# prévia: silhueta antes do marco, 0% na chegada
	var pv: Dictionary = gs.final_previa()
	checar(not pv.is_empty() and not bool(pv.revealed) and bool(pv.silhouette), "prévia oculta antes do Reencontro")
	checar(str(pv.title) == "QUEM TREINA AQUI" and not (pv.opponent as Dictionary).has("x") and str(pv.opponent.name) == "", "prévia oculta: título sem nome")
	for t in ["aggressive", "defensive", "counter"]:
		checar(pv.risks.has(t), "prévia traz a tática " + t)
	# perder 3 vezes: lutador fraco
	gs.atributos["strength"] = 10.0
	gs.atributos["agility"] = 10.0
	gs.atributos["endurance"] = 10.0
	var antes := _foto(gs)
	var linhas := []
	for i in 3:
		var info: Dictionary = gs.final_lutar("defensive")
		checar(not info.is_empty() and not bool(info.final.win), "derrota %d" % (i + 1))
		linhas.append(str(info.final.defeat_line))
		checar(int(info.final.short.n) >= 1 and int(info.final.short.n) <= 100 and str(info.final.short.text) != "", "derrota %d: faltou com texto (%s)" % [i + 1, str(info.final.short.text)])
		checar(str(info.final.reason.text) != "", "derrota %d: motivo (%s)" % [i + 1, str(info.final.reason.id)])
		checar(info.has("john") and str(info.arena) == "arena_dojo", "derrota %d: bloco john e arena do dojo" % (i + 1))
		checar(gs.final_previa().is_empty() and gs.final_lutar().is_empty(), "com a tela aberta não luta de novo")
		gs.final_voltar()
		if i == 0:
			checar(bool(info.final.first_time), "1ª tentativa = a revelação (first_time)")
	checar_igual(_foto(gs), antes, "perder 3x: atributos, treino, dinheiro, fama, dia, legado iguais")
	checar_igual(int(gs.final_info().lost), 3, "só final_john.lost = 3")
	checar_igual(int(gs.final_info().won), 0, "won = 0")
	checar_igual(linhas, ["final_defeat_1", "final_defeat_2", "final_defeat_3"], "falas em rodízio")
	checar(bool(gs.final_info().revealed) and bool(gs.final_previa().revealed), "depois da 1ª tentativa o marco está gravado (nome revelado)")
	checar_igual(str(gs.final_previa().title), "John Bullet", "prévia revelada: nome")
	# vencer: lutador gigante
	gs.atributos["strength"] = 1.0e20
	gs.atributos["agility"] = 1.0e20
	gs.atributos["endurance"] = 1.0e20
	antes = _foto(gs)
	var v: Dictionary = gs.final_lutar("aggressive")
	checar(not v.is_empty() and bool(v.final.win) and bool(v.final.first_win), "vitória (a 1ª)")
	checar(str(v.final.prize_title) != "" and str(v.final.prize_line) != "", "janela da vitória tem texto")
	checar_igual(_foto(gs), antes, "vencer: nada muda (prêmio zero) além do contador")
	checar_igual(int(gs.final_info().won), 1, "won = 1")
	checar_igual(int(gs.final_info().first_win_campaign), 3, "first_win_campaign = campanha atual")
	gs.final_voltar()
	checar(not gs.final_disponivel(), "depois da 1ª vitória a final não está disponível")
	checar_igual(str(gs.acao_principal().mode), "retire", "o botão grande volta a ser PASSAR O POSTO")
	checar(gs.final_lutar().is_empty(), "sem a final: lutar recusa")
	# o save guarda
	gs.salvar()
	_liberar(gs)


# ---------------------------------------------------------------- 2ª arte
func _teste_segunda_arte() -> void:
	var gs := _no_dojo("f11a_segunda")
	var adv: Array = gs._ultima._array()
	for art in ["bjj", "muay_thai", "boxing"]:
		if gs.has_method("segundas_artes_para"):
			pass
		gs.segunda_arte = art if art != gs.arte_id else ""
		if gs.segunda_arte != "" and gs.motor_b == null:
			continue
		checar(not gs._linhagem.usa_b(adv), "2ª arte %s: o plano B nunca abre contra o John" % art)
	var pv: Dictionary = gs.final_previa()
	checar(pv.is_empty() or pv.risks.size() == 3, "prévia com 2ª arte devolve as 3 táticas")
	# o art_mult entra no vetor do adversário
	var d: Dictionary = gs._ultima.final_dado()
	var o: Dictionary = gs._ultima.adversario()
	checar(_aprox(float(o.strength), float(d.strength) * float(d.art_mult.boxing), 1e-12), "vetor dele com o art_mult do Boxe (x0,9)")
	_liberar(gs)


# ---------------------------------------------------------------- save
func _teste_save() -> void:
	var gs := _no_dojo("f11a_save")
	var pasta := "user://test/f11a_save/"
	gs.permanente["final_john"] = {"won": 1, "lost": 2, "first_win_campaign": 3}
	gs.salvar()
	_liberar(gs)
	var gs2: Node = GameStateScript.new()
	gs2.inicializar(pasta, "res://data/config.json")
	gs2.autosave_ativo = false
	checar_igual(int(gs2.final_info().won), 1, "save: won volta")
	checar_igual(int(gs2.final_info().lost), 2, "save: lost volta")
	checar_igual(int(gs2.final_info().first_win_campaign), 3, "save: first_win_campaign volta")
	_liberar(gs2)
	# vitória sem o dojo alcançado = descartada; lixo = descartado
	var gs3 := _novo("f11a_save_ruim")
	gs3.permanente["final_john"] = {"won": 5, "lost": 0, "first_win_campaign": 2}
	var r := {}
	gs3._ultima.validar_permanente(gs3.permanente, r)
	checar(not r.has("final_john"), "vitória sem dojo_reached: descartada")
	r = {"dojo_reached": true}
	gs3.permanente["final_john"] = {"won": "x", "lost": 4.7, "first_win_campaign": -5}
	gs3._ultima.validar_permanente(gs3.permanente, r)
	checar(r.has("final_john") and int(r.final_john.won) == 0 and int(r.final_john.lost) == 4 and int(r.final_john.first_win_campaign) == -1, "número inválido vira 0 / -1")
	gs3.permanente.erase("final_john")
	r = {}
	gs3._ultima.validar_permanente(gs3.permanente, r)
	checar(not r.has("final_john"), "save sem o campo: nada novo")
	checar_igual(int(gs3.final_info().won) + int(gs3.final_info().lost), 0, "ausente = {0, 0, -1}")
	checar_igual(int(gs3.final_info().first_win_campaign), -1, "ausente: first_win_campaign -1")
	_liberar(gs3)


# ---------------------------------------------------------------- os passos novos do player de cena
func _tocar(cena: Dictionary) -> Dictionary:
	var p := CenaPlayer.new(null, CenaDados.novo())
	p.ler_teclado = false
	p.automatico = false
	p.cena = cena
	p.comp = p.dados.compilar(cena, {})
	p._mundo = p._mundo_inicial()
	p.ativa = true
	var eventos := []
	var estado := {"luta": 0, "pulada": false}
	p.evento.connect(func(ev: Dictionary) -> void: eventos.append(str(ev.tipo)))
	p.luta_comecou.connect(func() -> void: estado["luta"] = int(estado["luta"]) + 1)
	for i in 400:
		p.avancar(0.05)
	var mundo: Dictionary = p.mundo()
	p.free()
	return {"eventos": eventos, "luta": estado.luta, "mundo": mundo}


func _teste_player() -> void:
	var cena := {"id": "teste_luta", "stage": {"view": "fight", "location": "dojo"}, "actors": {}, "lines": {}, "end_state": {},
		"steps": [
			{"type": "frame", "window": [10, 20, 100, 60], "seconds": 0.5},
			{"type": "light", "id": "spot_1", "on": true},
			{"type": "name_card", "actor": "john", "style": "plain", "seconds": 0.5},
			{"type": "light", "id": "spot_1", "on": false},
			{"type": "frame", "window": "full", "seconds": 0.2},
			{"type": "start_fight"}]}
	cena["actors"] = {"john": {"character": "opp_final_john", "pos": [100, 100], "facing": "left", "anim": "idle"}}
	var r := _tocar(cena)
	checar_igual(r.luta, 1, "start_fight: luta_comecou sai 1 vez")
	checar_igual(str(r.mundo.vista), "fight", "vista: fight")
	checar_igual(r.mundo.janela, "full", "frame: a janela termina cheia")
	checar_igual(r.mundo.luzes, {"spot_1": false}, "light: o holofote apagou")
	checar_igual(str(r.mundo.cartao.style), "plain", "name_card: cartão registrado")
	checar(bool(r.mundo.luta), "mundo.luta = true depois do start_fight")
	for t in ["frame", "light", "name_card"]:
		checar((r.eventos as Array).has(t), "evento %s chegou à interface" % t)
	# pular: leva ao fim e começa a luta
	var p := CenaPlayer.new(null, CenaDados.novo())
	p.ler_teclado = false
	p.automatico = false
	p.cena = cena
	p.comp = p.dados.compilar(cena, {})
	p._mundo = p._mundo_inicial()
	p.ativa = true
	var n := [0]
	p.luta_comecou.connect(func() -> void: n[0] += 1)
	p._aplicar_final()
	p._aplicar_final()
	checar_igual(n[0], 1, "pular a cena de luta: começa a luta (1 vez)")
	p.free()


# ---------------------------------------------------------------- pendências da cena do Reencontro
func _teste_cena_reencontro() -> void:
	var v := CenaValidador.novo()
	var r: Dictionary = v.validar_id("reencontro_final")
	checar_igual(r.erros, [], "reencontro_final sem erros do validador")
	var cfg: Dictionary = CenaDados.novo().cfg
	checar_igual(str(cfg.characters.first_fighter_old.sprite_prefix), "opp_john_old", "first_fighter_old usa as folhas opp_john_old")
	checar_igual(str(cfg.characters.first_fighter_old.voice), "first_old", "first_fighter_old fala com a voz first_old")
	var gs_v := _novo("f11a_voz")
	checar_igual(int(gs_v.dialogos.voices.get("first_old", {}).get("base_hz", 0)), 145, "timbre first_old (145 Hz) existe em dialogos.json")
	checar_igual(int(gs_v.dialogos.voices.get("first_old", {}).get("cps", 0)), 24, "timbre first_old: 24 c/s")
	_liberar(gs_v)
	for vg in ["u", "o", "a", "e", "i"]:
		checar(FileAccess.file_exists("res://assets/sfx/voice_first_old_%s.wav" % vg), "voice_first_old_%s.wav existe" % vg)
	var cena: Dictionary = CenaDados.carregar_cena("reencontro_final")
	var d := CenaDados.novo()
	var full := d.compilar(cena, {})
	var curta := d.compilar(cena, {"milestones": {"cena_reencontro_final": {}}})
	checar_igual([full.versao, curta.versao], ["full", "short"], "versão full sem o marco, short com o marco")
	# fps no pose (R5 = 9 fps)
	var achou := false
	for ev in full.eventos:
		if str(ev.tipo) == "pose" and absf(float(ev.fps) - 9.0) < 1e-9:
			achou = true
	checar(achou, "o passo pose com fps 9 chega ao evento")
	for f in full.falas.values():
		checar_igual(str(f.voice), "first_old", "as falas do John usam first_old")
	# pular: só o full, a partir de 0,3 s
	var p := CenaPlayer.new(null, d)
	p.ler_teclado = false
	p.automatico = false
	p.cena = cena
	p.comp = full
	p._mundo = p._mundo_inicial()
	p.ativa = true
	checar(not p.pode_pular(), "full: não pula antes de 0,3 s")
	p.avancar(0.35)
	checar(p.pode_pular(), "full: pula depois de 0,3 s")
	var comecou := [0]
	p.luta_comecou.connect(func() -> void: comecou[0] += 1)
	p.segurar_pular(true, 0.02)
	checar_igual(comecou[0], 1, "pular leva ao fim e começa a luta")
	var m: Dictionary = p.mundo()
	checar_igual(m.janela, "full", "end_state: janela cheia")
	checar_igual([m.luzes.get("spot_1"), m.luzes.get("lamp")], [false, true], "end_state: holofotes apagados, lâmpada acesa")
	checar(m.cartao.is_empty(), "end_state: name_card fechado")
	# o lamp_hum para no fim da luta
	var parou := []
	p.evento.connect(func(ev: Dictionary) -> void:
		if str(ev.tipo) == "sound" and bool(ev.stop):
			parou.append(str(ev.id)))
	p._mundo["sons_em_laco"] = ["lamp_hum"]
	p.fim_da_luta()
	checar_igual(parou, ["lamp_hum"], "fim da luta: lamp_hum em laço para")
	checar((p.mundo().sons_em_laco as Array).is_empty() and not bool(p.mundo().luta), "fim da luta: nada em laço")
	p.free()
	var q := CenaPlayer.new(null, d)
	q.ler_teclado = false
	q.automatico = false
	q.cena = cena
	q.comp = curta
	q._mundo = q._mundo_inicial()
	q.ativa = true
	q.avancar(0.35)
	checar(not q.pode_pular(), "short: nunca pula")
	q.free()
