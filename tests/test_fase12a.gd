extends "res://tests/test_fase11a.gd"
## Fase 12a (ESCADA DE PAPEL, recorde da escola, Legado do recorde, Costume da casa). Casos exatos: tests/data/fase12a_casos.json
## (72 andares, 18 lutas com sorteios, Legado do recorde, custos do nó). Reaproveita os ajudantes do test_fase11a.gd. Tudo em user://test/.

const CASOS_A := "res://tests/data/fase12a_casos.json"
const MARCO := "cena_vitoria_final"
const ARTES := ["boxing", "bjj", "muay_thai"]
var ca: Dictionary = {}
var gym: GymData


func rodar_testes() -> void:
	dados = FightData.carregar()
	gym = GymData.carregar()
	if not FileAccess.file_exists(CASOS_A):
		checar(false, "tests/data/fase12a_casos.json existe")
		return
	ca = JSON.parse_string(FileAccess.get_file_as_string(CASOS_A))
	_teste_montagem()
	_teste_mesmo_andar()
	_teste_lutas_exatas()
	_teste_legado_do_recorde()
	_teste_custo_zero_e_vitoria()
	_teste_no()
	_teste_acesso()
	_teste_subir_direto()
	_teste_save()


func _com_marco(gs: Node) -> void:
	gs._escola._gravar_marco(MARCO, {}, false)


func _escada_pronta(nome: String, arte: String = "boxing") -> Node:
	var gs := _no_dojo(nome, 3, arte)
	_com_marco(gs)
	gs.atributos = {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	return gs


func _forte(gs: Node) -> void:
	gs.atributos = {"strength": 1.0e30, "agility": 1.0e30, "endurance": 1.0e30}


# ---------------------------------------------------------------- 1) a montagem (72 andares x 3 artes)
func _teste_montagem() -> void:
	var gs := _novo("f12a_montagem")
	checar(gs._escada.existe(), "escada.json lido e válido")
	var ok := 0
	var primeira := ""
	for f in ca.floors:
		var n := int(f.floor)
		for arte in ARTES:
			var a: Dictionary = gs.escada_andar(n, arte)
			var erro := _comparar_andar(a, f, arte)
			if erro == "":
				ok += 1
			elif primeira == "":
				primeira = "andar %d %s: %s" % [n, arte, erro]
	checar_igual(ok, ca.floors.size() * 3, "montagem = simulador em %d andares x 3 artes%s" % [ca.floors.size(), "" if primeira == "" else " | " + primeira])
	checar_igual(ca.floors.size(), 72, "72 andares")
	_liberar(gs)


func _comparar_andar(a: Dictionary, f: Dictionary, arte: String) -> String:
	if a.is_empty():
		return "vazio"
	if bool(a.marked) != bool(f.marked) or str(a.passive_id) != str(f.passive_id) or int(a.record_legacy) != int(f.record_legacy):
		return "marked/passiva/legado"
	if not _aprox(float(a.mult), float(f.mult), 1.0e-9):
		return "mult"
	if bool(f.marked):
		if str(a.boss) != str(f.boss):
			return "chefe"
	else:
		for k in ["body", "profile", "tint", "trait", "first", "nick", "epithet"]:
			if str(a[k]) != str(f[k]):
				return k
	var v: Array = f.vector[arte]
	for i in 3:
		if not _aprox(float(a.vector[i]), float(v[i]), 1.0e-9):
			return "vetor %d" % i
	return ""


# ---------------------------------------------------------------- 2) mesmo andar, mesmo adversário em toda campanha
func _teste_mesmo_andar() -> void:
	var a := _novo("f12a_mesmo_a", "boxing")
	var b := _novo("f12a_mesmo_b", "muay_thai")
	b.permanente["career_number"] = 7
	var iguais := 0
	for n in range(1, 41):
		var x: Dictionary = a.escada_andar(n, "boxing")
		var y: Dictionary = b.escada_andar(n, "muay_thai")
		var mesmo: bool = str(x.get("body", x.get("boss", ""))) == str(y.get("body", y.get("boss", ""))) and str(x.get("tint", "")) == str(y.get("tint", "")) \
			and str(x.passive_id) == str(y.passive_id) and str(x.get("first", "")) == str(y.get("first", "")) and str(x.get("nick", "")) == str(y.get("nick", "")) \
			and _aprox(float(x.mult), float(y.mult), 1.0e-12)
		for i in 3:  # o vetor só difere pelo art_mult
			mesmo = mesmo and _aprox(float(x.vector[i]) / 0.9, float(y.vector[i]) / 1.15, 1.0e-9)
		if mesmo:
			iguais += 1
	checar_igual(iguais, 40, "andares 1-40 iguais entre campanhas e artes (só o art_mult muda o vetor)")
	_liberar(a)
	_liberar(b)


# ---------------------------------------------------------------- 3) as 18 lutas exatas
func _teste_lutas_exatas() -> void:
	var casos: Array = ca.cases
	var iguais := 0
	var primeira := ""
	for c in casos:
		var m := Luta.new(dados)
		var arte := gym.arte(str(c.art))
		var pv: Dictionary = arte.passive
		if str(pv.get("type", "")) != str(c.player_passive.type):
			pv = arte.passive_2
		m.passiva = pv.duplicate(true)
		var adv: Array = [c.opponent[0], c.opponent[1], c.opponent[2]]
		adv.append(c.opp_passive)
		var r := m.lutar_com_sorteios(c.player, adv, str(c.tactic), PackedFloat64Array(c.draws), true)
		var erro := _comparar_luta(r, c)
		if erro == "":
			iguais += 1
		elif primeira == "":
			primeira = "%s (%s)" % [erro, c.label]
	checar_igual(iguais, casos.size(), "GDScript = Python em %d lutas da escada%s" % [casos.size(), "" if primeira == "" else " | 1a falha: " + primeira])
	checar_igual(casos.size(), 18, "18 casos exatos")
	# o adversário que o jogo monta para o andar é o mesmo do caso
	var gs := _novo("f12a_lutas_montagem")
	var bate := 0
	for c in casos:
		var a: Dictionary = gs.escada_andar(int(c.floor), str(c.art))
		var ok: bool = true
		for i in 3:
			ok = ok and _aprox(float(a.vector[i]), float(c.opponent[i]), 1.0e-9)
		ok = ok and str(a.passive_id) == str(c.opp_passive.id) and JSON.stringify(a.passive.get("locks", {})) == JSON.stringify(c.opp_passive.get("locks", {}))
		if ok:
			bate += 1
	checar_igual(bate, casos.size(), "vetor e passiva montados = os do caso")
	_liberar(gs)


func _comparar_luta(r: Dictionary, c: Dictionary) -> String:
	if bool(r.win) != bool(c.win) or bool(r.ko) != bool(c.ko):
		return "win/ko"
	if str(r.get("finish", "damage" if r.ko else "points")) != str(c.finish):
		return "finish"
	if absf(float(r.t_end) - float(c.t_end)) > 1.0e-9:
		return "t_end"
	if not _aprox(float(r.pct_player), float(c.pct_player), 1.0e-9) or not _aprox(float(r.pct_opponent), float(c.pct_opponent), 1.0e-9):
		return "vidas"
	if r.events.size() != c.events.size():
		return "número de eventos"
	for i in r.events.size():
		var e: Dictionary = r.events[i]
		var p: Array = c.events[i]
		if absf(float(e.t) - float(p[0])) > 6.0e-4 or int(e.who) != int(p[1]) or str(e.type) != str(p[2]) or bool(e.counter) != bool(p[3]):
			return "evento %d" % i
		if str(e.type) != "dodge" and (not _aprox(float(e.damage), float(p[4]), 1.0e-7) or not _aprox(float(e.life_after), float(p[5]), 1.0e-7)):
			return "dano/vida do evento %d" % i
	return ""


# ---------------------------------------------------------------- 4) Legado do recorde, sem fazenda
func _teste_legado_do_recorde() -> void:
	var ok := 0
	for c in ca.record_legacy_cases:
		var gs := _escada_pronta("f12a_legado")
		if int(c.record_before) > 0:
			gs.permanente["endless"] = {"record": int(c.record_before), "record_campaign": 1, "record_art": "boxing", "record_name": "X", "record_look": {}, "marks": []}
		var pote = gs.legado_em_jogo()
		for f in c.won_floors:
			gs._escada.registrar_vitoria(int(f))
		var paga: int = gs.legado_em_jogo() - pote
		if paga == int(c.legacy) and gs._escada.recorde() == int(c.record_after) and gs.endless_legacy == int(c.legacy):
			ok += 1
		_liberar(gs)
	checar_igual(ok, ca.record_legacy_cases.size(), "Legado do recorde e recorde novo = simulador (%d casos)" % ca.record_legacy_cases.size())
	# sem fazenda: vencer andar <= recorde de novo não muda o pote
	var g := _escada_pronta("f12a_fazenda")
	g.permanente["endless"] = {"record": 20, "record_campaign": 1, "record_art": "boxing", "record_name": "X", "record_look": {}, "marks": []}
	var antes = g.legado_em_jogo()
	for rep in 5:
		for n in range(1, 21):
			g._escada.registrar_vitoria(n)
	checar_igual(g.legado_em_jogo(), antes, "sem fazenda: andares até o recorde pagam 0, quantas vezes forem")
	checar_igual(g._escada.recorde(), 20, "recorde não anda com andar abaixo")
	_liberar(g)
	# andar marcado paga x3
	var gm := _novo("f12a_marcado")
	checar_igual(gm._escada.legado_do_andar(10), 2400, "legado do andar marcado 10")
	checar_igual(gm._escada.legado_do_andar(9), 760, "legado do andar 9")
	_liberar(gm)


# ---------------------------------------------------------------- 5) custo zero (perder) e vitória de verdade
func _estado_de_custo(gs: Node) -> String:
	return JSON.stringify([gs.atributos, gs.treino, gs.dinheiro, gs.fama, gs.fight_day, gs.indice_escada, gs.endless_floor, gs.legado_em_jogo(), gs.permanente])


func _teste_custo_zero_e_vitoria() -> void:
	var gs := _escada_pronta("f12a_custo")
	checar(gs.escada_disponivel(), "no dojo, depois do marco: a escada está disponível")
	var antes := _estado_de_custo(gs)
	var perdeu := 0
	for i in 3:
		var info: Dictionary = gs.escada_lutar("")
		if not info.is_empty() and not bool(info.endless.win):
			perdeu += 1
		checar(gs._escada.ativa() == not info.is_empty(), "sala parada durante a tela")
		gs.escada_voltar()
	checar_igual(perdeu, 3, "perdeu 3x com atributos mínimos")
	checar_igual(_estado_de_custo(gs), antes, "perder 3x: atributos, treino, dinheiro, fama, dia, andar, Legado e permanente iguais")
	_forte(gs)
	var pote = gs.legado_em_jogo()
	var info: Dictionary = gs.escada_lutar("")
	checar(not info.is_empty() and bool(info.endless.win) and bool(info.endless.new_record), "vitória no andar 1 = recorde novo")
	checar_igual(int(info.endless.legacy_gain), 440, "Legado do andar 1 = 440")
	checar_igual(gs.endless_floor, 1, "andar da campanha = 1")
	checar_igual(gs.legado_em_jogo() - pote, 440, "pote do fim +440")
	checar_igual(gs._escada.recorde(), 1, "recorde da escola = 1")
	checar(gs.escada_lutar("").is_empty(), "com a tela aberta não luta de novo")
	gs.escada_voltar()
	var prev: Dictionary = gs.escada_previa()
	checar(not prev.is_empty() and int(prev.floor) == 2 and prev.risks.size() == 3, "prévia do andar 2 com as 3 táticas")
	checar_igual(int(prev.endless_info.legacy), 480, "prévia: +480 de Legado (andar 2 acima do recorde)")
	# 10 andares seguidos: o 10 é o marcado (Kid Navalha) e paga x3
	var rec10 := 0
	for i in 9:
		gs.escada_lutar("")
		gs.escada_voltar()
	var i10: Dictionary = gs.escada_info()
	checar_igual(int(i10.floor), 10, "10 andares vencidos")
	checar(bool(gs.escada_andar(10, "boxing").marked), "andar 10 é marcado")
	checar_igual(int(gs.escada_info().record), 10, "recorde 10")
	rec10 = gs.endless_legacy
	var soma := 0
	for n in range(1, 11):
		soma += gs._escada.legado_do_andar(n)
	checar_igual(rec10, soma, "Legado do pote = soma dos andares 1..10")
	_liberar(gs)


# ---------------------------------------------------------------- 6) o nó Costume da casa
func _teste_no() -> void:
	var gs := _escada_pronta("f12a_no")
	var ok := 0
	for c in ca.node_costs:
		var nivel := int(c.level_owned)
		if gs._escada.habito_custo(nivel) == int(c.cost_next) and _aprox(gs._escada.habito_mult(nivel + 1), float(c.training_mult_after), 1.0e-9) \
				and gs._escada.habito_pct(nivel + 1) == int(c.text_pct_after):
			ok += 1
	checar_igual(ok, ca.node_costs.size(), "custos, multiplicador e pct do nó = simulador (%d níveis)" % ca.node_costs.size())
	checar_igual(gs._escada.habito_custo(100), 60000, "teto de 60.000 para sempre")
	# treino: o nível multiplica o clique
	var base: float = gs.por_clique()
	gs.permanente["legacy_total"] = 200000
	var no: Dictionary = {}
	for n in gs.arvore_mapa():
		if str(n.id) == "doj_habit":
			no = n
	checar(not no.is_empty() and bool(no.repeatable) and int(no.level) == 0 and int(no.cost) == 20000, "nó no mapa: repetível, nível 0, 20.000")
	checar(gs.comprar_no("doj_habit"), "compra o nível 1 por comprar_no")
	checar_igual(gs.habito_nivel(), 1, "nível 1")
	checar_igual(int(gs.permanente.legacy_total), 180000, "20.000 de Legado gastos")
	checar(_aprox(gs.por_clique(), base * 1.1, 1.0e-9), "vale na hora: treino x1,10")
	gs.comprar_no("doj_habit")
	checar_igual(int(gs.permanente.legacy_total), 155000, "nível 2 custa 25.000")
	checar(_aprox(gs.por_clique(), base * 1.21, 1.0e-9), "dois níveis: x1,21")
	# critério 10: uma campanha que chegou ao dojo (>= 159k) sempre tem nível comprável, em qualquer nível
	var sempre := true
	for nivel in range(0, 200):
		sempre = sempre and gs._escada.habito_custo(nivel) <= 159000
	checar(sempre, "custo nunca passa de 159k: sempre comprável no fim de uma campanha que chegou ao dojo")
	gs.permanente["legacy_total"] = 100
	checar(not gs.comprar_no("doj_habit"), "sem Legado: recusa")
	_liberar(gs)
	# antes do fim: nada
	var antes := _no_dojo("f12a_no_antes", 3)
	antes.permanente["legacy_total"] = 999999
	var tem := false
	for n in antes.arvore_mapa():
		tem = tem or str(n.id) == "doj_habit"
	checar(not tem and not antes.comprar_no("doj_habit") and antes.habito_nivel() == 0, "sem o marco: o nó não existe nem compra")
	checar_igual(antes.mult_escola(), 1.0, "sem nível o treino é o de sempre")
	_liberar(antes)


# ---------------------------------------------------------------- 7) acesso
func _teste_acesso() -> void:
	var sem := _no_dojo("f12a_sem_marco", 3)
	checar(not sem.escada_disponivel() and sem.escada_lutar("").is_empty() and sem.escada_previa().is_empty(), "sem o marco: nada")
	checar_igual(sem.endless_floor, 0, "sem o marco: andar 0")
	var fora := _novo("f12a_fora")
	_com_marco(fora)
	checar(not fora.escada_disponivel() and fora.escada_lutar("").is_empty(), "fora do dojo: nada")
	var gs := _escada_pronta("f12a_acesso")
	gs.modal_aberto = true
	checar(not gs.escada_disponivel() and gs.escada_visivel(), "janela aberta: sem luta, mas visível")
	gs.modal_aberto = false
	checar(gs.escada_disponivel(), "janela fechada: disponível")
	var j = gs.escada_info()
	checar_igual(int(j.next_floor), 1, "próximo andar 1")
	checar_igual(int(j.next_marked_in), 9, "próximo marcado em 9 (andar 1 -> 10)")
	for g in [sem, fora, gs]:
		_liberar(g)


# ---------------------------------------------------------------- 8) subir direto (E1)
func _teste_subir_direto() -> void:
	var gs := _escada_pronta("f12a_subir")
	checar(gs.escada_subir_direto().is_empty(), "sem recorde: nada para subir direto")
	gs.permanente["endless"] = {"record": 5, "record_campaign": 1, "record_art": "boxing", "record_name": "X", "record_look": {}, "marks": []}
	_forte(gs)
	var pote = gs.legado_em_jogo()
	var r: Dictionary = gs.escada_subir_direto()
	checar(int(r.climbed) == 5 and str(r.stop) == "record" and gs.endless_floor == 5, "subiu até o recorde (5 andares)")
	checar_igual(gs.legado_em_jogo(), pote, "subir direto não paga Legado")
	checar(not gs._escada.ativa(), "subir direto não para a sala")
	gs.atributos = {"strength": 1.0, "agility": 1.0, "endurance": 1.0}
	gs.endless_floor = 0
	var f: Dictionary = gs.escada_subir_direto()
	checar(str(f.stop) == "hard" and int(f.climbed) == 0, "sem força: para no 1º andar difícil")
	_liberar(gs)


# ---------------------------------------------------------------- 9) save
func _teste_save() -> void:
	var gs := _escada_pronta("f12a_save")
	_forte(gs)
	gs.escada_lutar("")
	gs.escada_voltar()
	gs.permanente["legacy_total"] = 50000
	gs.comprar_no("doj_habit")
	gs.salvar()
	var pasta := "user://test/f12a_save/"
	_liberar(gs)
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	checar_igual(g2.endless_floor, 1, "save: andar volta")
	checar_igual(g2.endless_legacy, 440, "save: Legado do recorde volta")
	checar_igual(g2._escada.recorde(), 1, "save: recorde volta")
	checar_igual(g2.habito_nivel(), 1, "save: nível do Costume volta")
	var js = JSON.parse_string(FileAccess.get_file_as_string(pasta + "save.json"))
	checar_igual(int(js.version) if js.has("version") else 13, 13, "save continua v13")
	_liberar(g2)
	# lixo e save sem o marco
	var g3 := _novo("f12a_save_ruim")
	var r := {}
	g3.permanente["endless"] = {"record": "x", "marks": [10, 999, "a"]}
	g3._escada.validar_permanente(g3.permanente, r)
	checar(not r.has("endless"), "recorde inválido: descartado")
	g3.permanente["endless"] = {"record": 60, "record_campaign": 2, "marks": [10, 25, 50, 51, 60, 100]}
	g3._escada.validar_permanente(g3.permanente, r)
	checar_igual(r.endless.marks, [10, 25, 50], "marcas só as do recorde e da lista")
	g3.permanente["endless"] = r.endless
	g3.endless_floor = 7
	g3._escada.validar_depois()
	checar(not g3.permanente.has("endless") and g3.endless_floor == 0, "sem o marco: recorde e andar descartados")
	_liberar(g3)
