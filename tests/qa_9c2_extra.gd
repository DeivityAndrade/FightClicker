extends "res://tests/test_base.gd"
## QA 9c2: tentar quebrar a regiao TEMPLO e "comecar mais a frente" (degraus): compra com campanha viva, limite de 2, nascimento da
## campanha (local, aparelhos, forca, Parceiros), escada de lutas igual, saves (antigo, rebaixado, invalido, sem cinturao), fala do Osmar
## (marco da academia e intervalo de 60 s), regiao TEMPLO.
## godot --headless --path . --script res://tests/qa_9c2_extra.gd   (com APPDATA temporario: usa o save do dono so como COPIA)

const GameStateScript := preload("res://scripts/game_state.gd")
const COPIA_REAL := "res://tests/data/qa_9c2_save_real.json"  # nao existe: o caminho real vem do argumento --real=
var caminho_real := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--real="):
			caminho_real = a.substr(7)
	super._initialize()


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 77
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


## Linhagem que ja chegou longe, com os nos dados; recomeca a campanha.
func _com_nos(nome: String, nos: Array, arte: String = "") -> Node:
	var gs := _novo(nome, "")
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["skill_nodes"] = nos.duplicate()
	gs._carreira._reiniciar_campanha()
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


## GameState carregado de uma COPIA do save real do dono (com nos extras), em pasta de teste.
func _do_real(nome: String, nos_extra: Array, legado: int = -1) -> Node:
	var pasta := pasta_limpa(nome)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho_real))
	var st: Dictionary = doc.state
	for n in nos_extra:
		if not (n in st.permanent.skill_nodes):
			st.permanent.skill_nodes.append(n)
	if legado >= 0:
		st.permanent["legacy_total"] = legado
	escrever(pasta + "save.json", JSON.stringify(doc))
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 5
	return gs


func rodar_testes() -> void:
	_campanha_viva()
	_limite_de_2()
	_nascimento_da_campanha()
	_escada_igual()
	_save_antigo_e_real()
	_start_level_rebaixado()
	_start_attrs_invalido()
	_centro_sem_cinturao()
	_regiao_templo()
	_extremos()
	if caminho_real != "":
		_fala_do_osmar()
	else:
		checar(false, "faltou --real=<save.json copia> para o teste da fala")


# --------------------------------------------------------------- degraus comprados durante a campanha
func _campanha_viva() -> void:
	var gs := _com_nos("qa92_viva", ["ctr_metro_8", "elt_pico"], "boxing")
	gs.permanente["legacy_total"] = 500000
	checar_igual(gs.local_id, "garage", "campanha viva comeca na garagem")
	checar(gs.comprar_no("ctr_start_gym"), "comprar degrau 1 com a campanha viva funciona")
	checar_igual(gs.local_id, "garage", "...o local nao muda")
	checar_igual(gs.start_nivel, 0, "...start_nivel segue 0")
	checar(not gs.nos_ativos_ids.has("ctr_start_gym"), "...o no fica fora da foto da campanha")
	checar(gs.comprar_no("elt_start_center"), "comprar degrau 2 tambem")
	checar_igual(gs.local_id, "garage", "...local ainda garagem")
	checar_igual(gs.degraus_comprados(), 2, "2 degraus contam para a proxima")
	# salvar/carregar com a campanha viva: continua na garagem
	var s: Dictionary = gs.para_save()
	checar(not s.career.has("start_level"), "save da campanha viva (garagem) nao tem start_level")
	gs.aplicar_save(s.duplicate(true))
	checar_igual(gs.local_id, "garage", "recarregar: garagem")
	checar_igual(gs.degraus_comprados(), 2, "recarregar: 2 degraus")
	# fim da campanha e nova: agora nasce no centro
	gs.indice_escada = 3
	var fim: Dictionary = gs.aposentar()
	checar(not fim.is_empty(), "aposentar funciona")
	checar(gs.nova_carreira(), "nova_carreira")
	checar(gs.local_id == "center" and gs.start_nivel == 2, "a campanha seguinte nasce no centro (nivel 2)")
	# registro ancora so quando venceu: sem registro usa o adversario
	checar(gs.atributos.strength > 0.0, "centro: atributos > 0 (adversario Soberano x25%%, sem registro)")
	# comprar de novo (nada mais a comprar) e outra nova carreira: segue no centro
	gs.indice_escada = 2
	gs.aposentar()
	gs.nova_carreira()
	checar(gs.local_id == "center" and gs.start_nivel == 2, "2a campanha adiantada tambem nasce no centro")
	# comprando o degrau no meio da campanha adiantada nada muda no local
	_liberar(gs)


func _limite_de_2() -> void:
	var gs := _com_nos("qa92_lim", ["ctr_start_gym", "elt_start_center", "ctr_start_gym", "elt_start_center", "ctr_start_gym"])
	checar_igual(gs.degraus_comprados(), 2, "ids repetidos no skill_nodes: degraus_comprados nunca passa de 2")
	checar(gs.local_id == "center" and gs.start_nivel == 2, "...a campanha nasce no centro e nao alem")
	checar(gs.start_nivel <= gs.comeco_adiantado().get("max_level", 0), "start_nivel <= max_level")
	# bonus_de somado (mesmo com repeticao) nunca vira local 3
	var b: Dictionary = gs._arvore.bonus_de(["ctr_start_gym", "elt_start_center", "ctr_start_gym"])
	checar(int(b.start_location) >= 2, "bonus_de soma (pode passar de 2 cru)...")
	checar_igual(gs.degraus_comprados(), 2, "...mas o nivel e limitado")
	checar_igual(gs.nivel_de_inicio_publico() if gs.has_method("nivel_de_inicio_publico") else gs._templo.nivel_de_inicio(), 2, "nivel_de_inicio limitado a 2")
	# o maior local possivel e o centro (nunca complexo/templo)
	checar(not (gs.local_id in ["elite", "temple"]), "nunca comeca no complexo nem no templo")
	_liberar(gs)
	# so o no 2 comprado: degrau 1 (soma)
	var g2 := _com_nos("qa92_lim2", ["elt_start_center"])
	checar(g2.local_id == "gym" and g2.start_nivel == 1, "so o no 2: soma 1 = academia")
	_liberar(g2)


# --------------------------------------------------------------- a campanha nasce certa
func _nascimento_da_campanha() -> void:
	var base := _com_nos("qa92_base", [], "boxing")
	var g1 := _com_nos("qa92_g1", ["ctr_start_gym", "gym_sparring_crew"], "boxing")
	var g2 := _com_nos("qa92_g2", ["ctr_start_gym", "elt_start_center", "gym_sparring_crew"], "boxing")
	# comparacao com quem chegou pelo MUDAR (ids de aparelhos e geradores)
	var mu := _novo("qa92_mudou", "")
	mu.permanente["skill_nodes"] = ["gym_sparring_crew"]
	mu._carreira._reiniciar_campanha()
	mu.escolher_arte("boxing", 1)
	mu.cinturao = true
	mu.dinheiro = 1.0e9
	var ok_gym: bool = mu.mudar()
	checar(ok_gym and mu.local_id == "gym", "controle: MUDAR leva a academia")
	checar_igual(g1.local_id, "gym", "degrau 1: local gym")
	checar_igual(g1.mult_local(), mu.mult_local(), "degrau 1: mult_local igual ao de quem mudou")
	checar_igual(g1.quantidade_gerador("gym_sparring"), mu.quantidade_gerador("gym_sparring"), "degrau 1: Parceiros iguais (no Fila do sparring = 5)")
	checar_igual(g1.quantidade_gerador("gym_sparring"), 5, "degrau 1: 5 Parceiros")
	checar_igual(base.quantidade_gerador("gym_sparring"), 0, "controle: garagem tem 0 Parceiros")
	for id in ["punching_bag", "treadmill", "jump_rope"]:
		checar(g1.aparelho_montado(id), "degrau 1: %s montado" % id)
		checar_igual(int(g1.niveis_melhoria[id]), 1, "degrau 1: %s nivel 1" % id)
		checar_igual(int(g2.niveis_melhoria[id]), 2, "degrau 2: %s nivel 2" % id)
	# aparelho da arte
	checar(not g1.aparelho_montado("speed_bag"), "degrau 1: aparelho da arte nao montado")
	checar(g2.aparelho_montado("speed_bag"), "degrau 2: aparelho da arte (boxe) montado")
	# renda por tick: a campanha adiantada rende mais que a da garagem no segundo 1
	var r0: float = base.treino_por_segundo() if base.has_method("treino_por_segundo") else 0.0
	var r1: float = g1.treino_por_segundo() if g1.has_method("treino_por_segundo") else 0.0
	var r2: float = g2.treino_por_segundo() if g2.has_method("treino_por_segundo") else 0.0
	checar(r1 >= r0 and r2 >= r1, "renda: garagem <= academia <= centro (%s %s %s)" % [r0, r1, r2])
	# centro: Alunos e 5a melhoria disponiveis, como no MUDAR
	var geradores2: Array = g2.geradores_do_local().map(func(x): return str(x.id))
	checar(geradores2.has("center_students") or geradores2.any(func(i): return i.contains("student") or i.contains("alun")),
			"centro: os Alunos aparecem na lista de geradores do local (%s)" % str(geradores2))
	var ups: Array = g2.melhorias_do_aparelho("punching_bag") if g2.has_method("melhorias_do_aparelho") else g2._centro.melhorias_do_aparelho("punching_bag")
	checar_igual(ups.size(), 5, "centro: o saco tem 5 melhorias disponiveis")
	var ups1: Array = g1._centro.melhorias_do_aparelho("punching_bag")
	checar_igual(ups1.size(), 4, "academia: o saco tem so 4 melhorias")
	# dinheiro 0, sem cena, sem marco novo
	checar(is_equal_approx(g1.dinheiro, 0.0) and is_equal_approx(g2.dinheiro, 0.0), "dinheiro 0 nas duas")
	checar(g1.cena_sala == "" and g2.cena_sala == "", "sem cena de chegada")
	checar(not g1.marco("cena_primeira_academia") and not g1.marco("center_arrival"), "sem marco novo (a escola de teste nao os tinha)")
	# arte escolhida no comeco
	checar(g1.arte_id == "boxing" and g2.arte_id == "boxing", "escolha da arte funciona no comeco adiantado")
	# o cartao
	var c1: Dictionary = g1.cartao_inicio()
	checar(not c1.is_empty() and c1.start_level == 1 and c1.start_text == "COMEÇA NA ACADEMIA", "cartao de inicio: COMECA NA ACADEMIA")
	var c2: Dictionary = g2.cartao_inicio()
	checar(c2.start_level == 2 and c2.start_text == "COMEÇA NO CENTRO", "cartao de inicio: COMECA NO CENTRO")
	checar(not base.cartao_inicio().has("start_level"), "garagem: cartao sem start_level")
	# Parceiros sem o no Fila: degrau 1 nasce com 0 Parceiros? (mesmo que MUDAR sem o no)
	var g1b := _com_nos("qa92_g1b", ["ctr_start_gym"], "boxing")
	checar_igual(g1b.quantidade_gerador("gym_sparring"), 0, "sem o no Fila do sparring: 0 Parceiros (igual ao MUDAR)")
	# forca: 50% e 25% do adversario (sem registro) -> numeros
	var james: Dictionary = g1.lutas.adversario("opp_james")
	checar(is_equal_approx(g1.atributos.strength, float(james.strength) * 0.5), "degrau 1: F = 50%% do James (%s)" % str(g1.atributos.strength))
	checar(is_equal_approx(g1.atributos.agility, float(james.agility) * 0.5) and is_equal_approx(g1.atributos.endurance, float(james.endurance) * 0.5), "degrau 1: A e R = 50%")
	var sob: Dictionary = g2.lutas.adversario("opp_nac_champ")
	checar(is_equal_approx(g2.atributos.strength, float(sob.strength) * 0.25), "degrau 2: F = 25%% do Soberano")
	# nova campanha na garagem de quem NAO comprou continua sem nada
	checar(base.local_id == "garage" and base.atributos.strength == 0.0 and not base.aparelho_montado("treadmill"), "garagem sem degrau: nada montado, forca 0")
	for g in [base, g1, g2, mu, g1b]:
		_liberar(g)


# --------------------------------------------------------------- escada de lutas igual
func _caminhar_escada(gs: Node, tentativas: int = 60) -> Array:
	var ids: Array = []
	gs.atributos["strength"] = 9.0e30
	gs.atributos["agility"] = 9.0e30
	gs.atributos["endurance"] = 9.0e30
	var vazios := 0
	for i in tentativas:
		var opp: Dictionary = gs.proximo_adversario()
		if opp.is_empty():
			break
		gs.fight_day = -1
		var r: Dictionary = gs.lutar()
		if r.is_empty():
			vazios += 1
			if vazios > 3:
				break
			continue
		ids.append(str(opp.id))
		gs.concluir_luta()
		if not gs.fim.is_empty():
			ids.append("FIM:" + str(gs.fim.get("kind", "")))
			break
		# a liga/mudanca: se o proximo exige mudar, para
		if gs.estado_escada() == "move":
			gs.dinheiro = 1.0e12
			var antes_local: String = gs.local_id
			if not gs.mudar():
				ids.append("MOVE")
				break
			if gs.cena_sala != "":
				gs.cena_sala_terminou()
			ids.append("MUDOU:" + str(gs.local_id))
			gs.atributos["strength"] = 9.0e30
			gs.atributos["agility"] = 9.0e30
			gs.atributos["endurance"] = 9.0e30
	return ids


func _escada_igual() -> void:
	var a := _com_nos("qa92_e0", [], "boxing")
	var b := _com_nos("qa92_e1", ["ctr_start_gym"], "boxing")
	var c := _com_nos("qa92_e2", ["ctr_start_gym", "elt_start_center"], "boxing")
	checar_igual(a.lutas.adversarios.size(), c.lutas.adversarios.size(), "a escada tem o mesmo tamanho")
	var ids0: Array = a.lutas.adversarios.map(func(o): return str(o.id))
	var ids2: Array = c.lutas.adversarios.map(func(o): return str(o.id))
	checar_igual(ids0, ids2, "mesmos adversarios, mesma ordem")
	checar_igual(b.indice_escada, 0, "degrau 1: escada comeca no indice 0")
	checar_igual(c.indice_escada, 0, "degrau 2: escada comeca no indice 0")
	checar_igual(c.proximo_adversario().get("id", ""), a.proximo_adversario().get("id", "x"), "1o adversario igual")
	for i in ids0.size():
		var o0: Dictionary = a.lutas.adversarios[i]
		var o2: Dictionary = c.lutas.adversarios[i]
		var igual: bool = is_equal_approx(float(o0.strength), float(o2.strength)) and is_equal_approx(float(o0.agility), float(o2.agility)) \
				and is_equal_approx(float(o0.endurance), float(o2.endurance)) and bool(o0.get("belt", false)) == bool(o2.get("belt", false))
		if not igual:
			checar(false, "adversario %s igual nos atributos" % o0.id)
	# caminhar de verdade com atributos enormes, nas 3 campanhas
	var wa: Array = _caminhar_escada(a)
	var wb: Array = _caminhar_escada(b)
	var wc: Array = _caminhar_escada(c)
	print("INFO escada garagem: ", wa.size(), " lutas; ultimo=", wa.back() if wa.size() > 0 else "")
	checar(wa.size() >= 3, "controle: a campanha da garagem luta (>= 3 lutas)")
	var so_lutas := func(l: Array) -> Array: return l.filter(func(x): return not str(x).begins_with("MUDOU") and x != "MOVE")
	checar_igual(so_lutas.call(wb), so_lutas.call(wa), "a escada de quem comecou na academia e identica (adversarios na ordem)")
	checar_igual(so_lutas.call(wc), so_lutas.call(wa), "a escada de quem comecou no centro e identica (adversarios na ordem; se parar em 'MOVE' e a TRAVA)")
	print("INFO escadas: garagem=", wa, " academia=", wb, " centro=", wc)
	checar_igual(c.cinturao_regional(), a.cinturao_regional(), "cinturao regional igual depois da escada")
	checar_igual(c.cinturao_nacional(), a.cinturao_nacional(), "cinturao nacional igual")
	# registro da ancora gravado nas vitorias
	checar(c.permanente.has("start_attrs") == a.permanente.has("start_attrs"), "registro da ancora igual em quem lutou")
	for g in [a, b, c]:
		_liberar(g)


# --------------------------------------------------------------- saves
func _save_antigo_e_real() -> void:
	if caminho_real == "":
		return
	var doc0: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(caminho_real))
	var gs := _do_real("qa92_real", [])
	var s: Dictionary = gs.para_save()
	checar(not s.permanent.has("start_attrs") and not s.career.has("start_level"), "save real do dono (copia): abre sem start_attrs nem start_level")
	checar_igual(gs.start_nivel, 0, "...start_nivel 0")
	checar(gs.comeco_adiantado().is_empty(), "...comeco_adiantado vazio")
	checar_igual(gs.degraus_comprados(), 0, "...0 degraus")
	checar_igual(gs.local_id, str(doc0.state.career.location), "...mesmo local do save (%s)" % gs.local_id)
	checar(gs.avisos.is_empty(), "...sem avisos (%s)" % str(gs.avisos))
	var regs: Array = gs.arvore_mapa_info().regions.filter(func(r): return r.id == "temple")
	checar(regs.size() == 1 and not bool(regs[0].open), "...regiao TEMPLO existe mas fechada")
	for id in ["ctr_start_gym", "elt_start_center", "tpl_gate", "tpl_steps", "tpl_bell"]:
		var it: Dictionary = gs.arvore_mapa().filter(func(n): return n.id == id)[0]
		checar(it.state in ["hidden", "locked"], "...no %s escondido/travado (%s)" % [id, it.state])
	# jogar um pouco e salvar: nenhum campo novo aparece sem vitoria sobre a ancora
	for i in 100:
		gs.tick(0.5)
	gs.salvar()
	var s2: Dictionary = gs.para_save()
	checar(not s2.permanent.has("start_attrs") and not s2.career.has("start_level"), "...depois de jogar: nada novo no save")
	_liberar(gs)
	# save antigo sem nada novo e com o centro: venceu o James numa campanha, gravou start_attrs na hora (via luta real)
	var g3 := _novo("qa92_old_v13", "boxing")
	var s3: Dictionary = g3.para_save()
	checar(s3.permanent.keys().all(func(k): return k != "start_attrs"), "save novo da 9c2 sem vitoria: sem start_attrs")
	_liberar(g3)


func _start_level_rebaixado() -> void:
	var gs := _com_nos("qa92_reb", ["ctr_start_gym", "elt_start_center"], "boxing")
	var s: Dictionary = gs.para_save()
	checar_igual(int(s.career.start_level), 2, "base: start_level 2 gravado")
	# 2 -> so 1 degrau comprado
	var a: Dictionary = s.duplicate(true)
	a.permanent.skill_nodes = ["ctr_start_gym"]
	gs.aplicar_save(a)
	checar(gs.start_nivel == 1 and gs.local_id == "gym", "start_level 2 com 1 degrau: rebaixado para 1, na academia")
	# 2 -> nenhum degrau comprado
	var b: Dictionary = s.duplicate(true)
	b.permanent.skill_nodes = []
	gs.aplicar_save(b)
	checar(gs.start_nivel == 0, "start_level 2 sem degrau: 0")
	checar(gs.local_id in ["garage", "gym"], "...local volta a um valido (%s)" % gs.local_id)
	checar(not gs.cinturao_regional(), "...nenhum cinturao de graca")
	checar(gs.avisos.size() > 0, "...com aviso")
	# start_level absurdo
	for v in [99, -3, 1.0e30, 2.5, "2", null, true, [2], {"a": 1}]:
		var c: Dictionary = s.duplicate(true)
		c.career["start_level"] = v
		gs.aplicar_save(c)
		checar(gs.start_nivel >= 0 and gs.start_nivel <= 2, "start_level %s: fica entre 0 e 2 (%d)" % [str(v), gs.start_nivel])
	# e depois de cada um dos acima o jogo continua funcional
	for i in 20:
		gs.tick(0.5)
	checar(is_finite(gs.treino), "jogo segue depois dos saves estranhos")
	_liberar(gs)


func _start_attrs_invalido() -> void:
	var gs := _com_nos("qa92_sa", ["ctr_start_gym", "elt_start_center"], "boxing")
	var s: Dictionary = gs.para_save()
	var casos := {
		"negativo": {"gym": [-1.0, 1.0, 1.0]},
		"curto": {"gym": [1.0, 1.0]},
		"longo": {"gym": [1.0, 1.0, 1.0, 1.0]},
		"texto": {"gym": ["a", "b", "c"]},
		"nulo": {"gym": [null, 1.0, 1.0]},
		"local_lixo": {"lua": [1.0, 1.0, 1.0]},
		"dicionario_no_lugar": {"gym": {"f": 1.0}},
		"nao_dic": [1.0, 2.0, 3.0],
		"string": "abc",
		"numero": 5,
		"nan_texto": {"gym": ["nan", 1.0, 1.0]},
		"enorme": {"gym": [1.0e300, 1.0e300, 1.0e300]},
		"bool": {"gym": [true, false, true]},
	}
	for k in casos:
		var c: Dictionary = s.duplicate(true)
		c.permanent["start_attrs"] = casos[k]
		gs.aplicar_save(c)
		var sa = gs.permanente.get("start_attrs", {})
		var valido: bool = sa is Dictionary
		if valido:
			for loc in sa:
				for x in sa[loc]:
					if not is_finite(float(x)) or float(x) < 0.0:
						valido = false
		checar(valido, "start_attrs '%s': nada invalido sobrevive (%s)" % [k, str(sa)])
		# a campanha seguinte ainda nasce com numeros finitos
		gs._carreira._reiniciar_campanha()
		checar(is_finite(gs.atributos.strength) and is_finite(gs.atributos.agility) and is_finite(gs.atributos.endurance) \
				and gs.atributos.strength >= 0.0, "start_attrs '%s': campanha nova com atributos finitos (%s)" % [k, str(gs.atributos.strength)])
		if k in ["negativo", "curto", "longo", "texto", "nulo", "local_lixo", "dicionario_no_lugar", "nao_dic", "string", "numero", "nan_texto", "bool"]:
			checar(not gs.permanente.has("start_attrs") or gs.permanente.start_attrs.is_empty() or not gs.permanente.start_attrs.has("gym"),
					"start_attrs '%s': entrada ruim removida" % k)
	# 1e300 e valido e finito: a campanha pega 50% e a producao nao explode para NaN
	var c2: Dictionary = s.duplicate(true)
	c2.permanent["start_attrs"] = {"gym": [1.0e300, 1.0e300, 1.0e300], "center": [1.0e300, 1.0e300, 1.0e300]}
	gs.aplicar_save(c2)
	gs._carreira._reiniciar_campanha()
	for i in 20:
		gs.tick(0.5)
	checar(is_finite(gs.treino) and is_finite(gs.atributos.strength), "start_attrs 1e300: jogo continua finito")
	# 1e308 x 0.25 e 0.5 nao vira inf
	c2.permanent["start_attrs"] = {"center": [1.7e308, 1.7e308, 1.7e308]}
	gs.aplicar_save(c2)
	gs._carreira._reiniciar_campanha()
	checar(is_finite(gs.atributos.strength), "start_attrs 1.7e308: atributos finitos")
	_liberar(gs)


func _centro_sem_cinturao() -> void:
	var gs := _com_nos("qa92_cs", ["ctr_start_gym", "elt_start_center"], "boxing")
	gs.permanente["regional_belts"] = 0
	gs.permanente["national_belts"] = 0
	gs.permanente["world_belts"] = 0
	checar(gs.local_id == "center" and not gs.cinturao_regional(), "centro sem nenhum cinturao")
	# disco de verdade
	gs.salvar()
	var pasta: String = gs.store.pasta
	for i in 5:
		gs.tick(1.0)
	checar_igual(gs.local_id, "center", "centro sem cinturao: apos 5 ticks continua no centro")
	gs.carregar_save()
	checar(gs.local_id == "center" and gs.start_nivel == 2, "recarregar do disco: segue no centro, nivel 2")
	gs.carregar_save()
	checar(gs.local_id == "center", "2a recarga: segue no centro")
	checar(gs.avisos.is_empty(), "sem aviso de local corrigido (%s)" % str(gs.avisos))
	# o nivel 2 comprado com o campo start_level, depois vencendo o James: tudo certo
	# sem o cinturao nacional o complexo continua fechado
	checar_igual(gs.estado_mudanca(), "locked", "MUDAR para o complexo segue travado")
	# nivel 1 com location center (save adulterado): volta para academia
	var s: Dictionary = gs.para_save()
	var a: Dictionary = s.duplicate(true)
	a.career["start_level"] = 1
	a.permanent.skill_nodes = ["ctr_start_gym"]
	gs.aplicar_save(a)
	checar_igual(gs.local_id, "gym", "start_level 1 + location center sem cinturao: volta para a academia")
	# nivel 2 com location elite sem cinturao: volta para o centro
	var b: Dictionary = s.duplicate(true)
	b.career.location = "elite"
	gs.aplicar_save(b)
	checar_igual(gs.local_id, "center", "start_level 2 + location elite sem Soberano: volta para o centro")
	# nivel 2 com location temple sem cinturao
	var c: Dictionary = s.duplicate(true)
	c.career.location = "temple"
	gs.aplicar_save(c)
	checar(gs.local_id in ["center", "elite", "gym"], "location temple sem cinturao: fica num local valido (%s)" % gs.local_id)
	checar(gs.local_id != "temple", "...nunca no templo sem o cinturao mundial")
	# sem o campo start_level (save do mesmo jogo sem o campo): volta para a academia (regra antiga)
	var d: Dictionary = s.duplicate(true)
	d.career.erase("start_level")
	gs.aplicar_save(d)
	checar(gs.local_id == "gym", "sem start_level e sem cinturao: academia (regra antiga mantida)")
	# academia sem cinturao com start 1 continua na academia
	var e: Dictionary = s.duplicate(true)
	e.career["start_level"] = 1
	e.career.location = "gym"
	gs.aplicar_save(e)
	checar_igual(gs.local_id, "gym", "start 1 na academia: segue na academia")
	# jogar um dia inteiro no centro sem cinturao: nada o expulsa
	gs.aplicar_save(s.duplicate(true))
	for i in 600:
		gs.tick(0.5)
	checar_igual(gs.local_id, "center", "300 s de jogo no centro sem cinturao: continua no centro")
	_liberar(gs)


func _regiao_templo() -> void:
	var gs := _com_nos("qa92_tpl", ["elt_pico"], "boxing")
	gs.permanente["legacy_total"] = 1000000
	gs.permanente["temple_reached"] = false
	var info0: Array = gs.arvore_mapa_info().regions.filter(func(r): return r.id == "temple")
	checar(info0.size() == 1 and not bool(info0[0].open), "sem a subida: regiao TEMPLO existe fechada")
	checar(not gs.pode_comprar_no("tpl_gate"), "sem a subida: nao compra tpl_gate")
	checar(not gs.comprar_no("tpl_gate"), "sem a subida: comprar_no falha")
	checar(gs.estado_no("tpl_gate") in ["locked", "hidden"], "sem a subida: tpl_gate nao esta a venda (%s)" % gs.estado_no("tpl_gate"))
	# depois da 1a mudanca (flag gravada): jogo novo com a flag (o mapa guarda o estado em cache enquanto a flag muda "por fora")
	var mapa_velho: Array = gs.arvore_mapa().filter(func(n): return n.id == "tpl_gate")
	checar(mapa_velho[0].state in ["locked", "hidden"], "(sem a subida) mapa: tpl_gate escondido (%s)" % mapa_velho[0].state)
	_liberar(gs)
	gs = _com_nos("qa92_tpl_b", ["elt_pico"], "boxing")
	gs.permanente["legacy_total"] = 1000000
	var info1: Array = gs.arvore_mapa_info().regions.filter(func(r): return r.id == "temple")
	checar(bool(info1[0].open), "com temple_reached: TEMPLO aberta")
	checar(gs.pode_comprar_no("tpl_gate"), "pode comprar tpl_gate (vizinho elt_pico comprado)")
	checar(not gs.pode_comprar_no("tpl_bell"), "tpl_bell exige tpl_gate")
	var antes: float = gs.mult_clique() if gs.has_method("mult_clique") else 0.0
	checar(gs.comprar_no("tpl_gate") and gs.comprar_no("tpl_steps") and gs.comprar_no("tpl_bell"), "compra os 3 nos")
	checar_igual(int(gs.permanente.legacy_total), 1000000 - 25000 - 30000 - 40000, "custos 25k + 30k + 40k descontados")
	checar(not gs.comprar_no("tpl_gate"), "nao compra duas vezes")
	# sem Legado
	gs.permanente["legacy_total"] = 10
	gs.permanente["skill_nodes"] = ["elt_pico"]
	gs._arvore._recalcular_bonus()
	checar(not gs.pode_comprar_no("tpl_gate") and not gs.comprar_no("tpl_gate"), "sem Legado: nao compra")
	checar_igual(int(gs.permanente.legacy_total), 10, "...Legado intacto")
	# nenhum no antigo mudou: custos/efeitos dos nos antigos iguais ao data/skill_tree.json
	var arv: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/skill_tree.json"))
	var diferentes := 0
	for n in arv.nodes:
		var d: Dictionary = gs.lutas.no_da_arvore(str(n.id))
		if d.is_empty() or int(d.cost) != int(n.cost) or d.effect_type != n.effect.type or not is_equal_approx(float(d.effect_value), float(n.effect.value)):
			diferentes += 1
	checar_igual(diferentes, 0, "nenhum no antigo mudou de custo ou efeito")
	_liberar(gs)
	# o que TEMPLO da: +50% equipe, +50% clique, +50% treino fora da garagem
	var g2 := _com_nos("qa92_tpl2", ["tpl_gate", "tpl_steps", "tpl_bell"], "boxing")
	var g0 := _com_nos("qa92_tpl0", [], "boxing")
	var bn: Dictionary = g2.bonus_ativos()
	checar(is_equal_approx(float(bn.get("passive_bonus", 0.0)), 0.5) and is_equal_approx(float(bn.get("click_bonus", 0.0)), 0.5), "bonus ativos: equipe e clique +0,5")
	checar(g2.mult_local() >= g0.mult_local(), "mult_local com TEMPLO >= sem")
	_liberar(g2)
	_liberar(g0)


func _extremos() -> void:
	# comprar sem Legado, ids lixo
	var gs := _com_nos("qa92_ext", ["ctr_metro_8", "elt_pico"], "boxing")
	gs.permanente["legacy_total"] = 0
	checar(not gs.comprar_no("ctr_start_gym") and not gs.comprar_no("elt_start_center"), "degraus sem Legado: recusa")
	checar(not gs.comprar_no("") and not gs.comprar_no("nao_existe"), "ids lixo recusados")
	gs.permanente["legacy_total"] = 39999
	checar(not gs.comprar_no("ctr_start_gym"), "39.999 nao compra o degrau 1 (40.000)")
	gs.permanente["legacy_total"] = 40000
	checar(gs.comprar_no("ctr_start_gym"), "40.000 compra o degrau 1")
	checar_igual(int(gs.permanente.legacy_total), 0, "...Legado 0")
	checar(not gs.pode_comprar_no("elt_start_center") or int(gs.permanente.legacy_total) >= 75000, "degrau 2 sem Legado")
	# nodes sem trava: elt_start_center sem elite_reached
	var g2 := _novo("qa92_ext2", "")
	g2.permanente["legacy_total"] = 1000000
	g2.permanente["skill_nodes"] = ["elt_pico"]
	g2.permanente["elite_reached"] = false
	checar(not g2.comprar_no("elt_start_center"), "degrau 2 sem a trava elite: recusa")
	g2.permanente["skill_nodes"] = []
	g2.permanente["center_reached"] = true
	checar(not g2.comprar_no("ctr_start_gym"), "degrau 1 sem ctr_metro_8: recusa")
	# 30 campanhas seguidas adiantadas
	var g3 := _com_nos("qa92_ext3", ["ctr_start_gym", "elt_start_center"], "boxing")
	for i in 30:
		g3.indice_escada = 2
		g3.aposentar()
		g3.nova_carreira()
		g3.escolher_arte("boxing", 1)
	checar(g3.local_id == "center" and g3.start_nivel == 2, "30 campanhas seguidas: sempre no centro")
	checar(is_finite(g3.atributos.strength) and g3.atributos.strength > 0.0, "30 campanhas: forca finita")
	checar(is_finite(g3.dinheiro) and g3.dinheiro < 1.0e6, "30 campanhas: dinheiro nao herdado")
	for g in [gs, g2, g3]:
		_liberar(g)


# --------------------------------------------------------------- fala do Osmar (save de uma linhagem real)
func _simular_falas(gs: Node, segundos: float, falas: Array, escolher_em: float = 3.0) -> void:
	var t := 0.0
	var escolheu: bool = not gs.escolha_arte_pendente()
	while t < segundos:
		if not escolheu and t >= escolher_em:
			gs.escolher_arte("boxing", 1)
			escolheu = true
		gs.tick(0.1)
		t += 0.1
		falas.append([t, gs._balao.get("id", "") if not gs._balao.is_empty() else ""])


func _fala_do_osmar() -> void:
	for lv in [1, 2]:
		var nos: Array = ["ctr_metro_8", "ctr_start_gym"] if lv == 1 else ["ctr_metro_8", "ctr_start_gym", "elt_pico", "elt_start_center"]
		var gs := _do_real("qa92_fala%d" % lv, nos, 500000)
		if lv == 2:
			gs.permanente["elite_reached"] = true
			gs.permanente["national_belts"] = 1
		var marco_antes: bool = gs.marco("cena_primeira_academia")
		checar(marco_antes, "linhagem real: marco cena_primeira_academia presente")
		var marcos0: Array = gs.escola.milestones.keys()
		var pedidas: Array = []
		gs.fala_pedida.connect(func(q: String, t: String, id: String) -> void: pedidas.append([gs._t_real, id]))
		gs.indice_escada = 3
		gs.aposentar()
		gs.nova_carreira()
		var local := "gym" if lv == 1 else "center"
		checar_igual(gs.local_id, local, "[%d] real: nasce em %s" % [lv, local])
		checar(gs.cena_sala == "", "[%d] sem cena" % lv)
		var t_ini: float = gs._t_real
		var falas: Array = []
		_simular_falas(gs, 200.0, falas)
		print("INFO [%d] falas pedidas (t, id): %s" % [lv, str(pedidas.map(func(p): return [snappedf(p[0] - t_ini, 0.1), p[1]]))])
		var ids: Array = pedidas.map(func(p): return p[1])
		var id_esp := "cl_comeco_academia" if lv == 1 else "cl_comeco_centro"
		checar(ids.count(id_esp) == 1, "[%d] a fala %s sai exatamente 1 vez em 200 s (%s)" % [lv, id_esp, str(ids)])
		checar(not ids.has("cl_primeira_academia"), "[%d] nenhuma 'primeira academia' repetida" % lv)
		checar(not ids.has("cl_primeiro_centro") or lv == 1, "[%d] nenhuma 'primeiro centro' repetida" % lv)
		checar_igual(gs.marco("cena_primeira_academia"), true, "[%d] marco cena_primeira_academia continua" % lv)
		checar_igual(gs.escola.milestones.keys().size(), marcos0.size() + (0), "[%d] nenhum marco novo" % lv)
		# intervalo de 60 s entre falas (prioridade < 9)
		var tempos: Array = pedidas.map(func(p): return float(p[0]))
		var ok := true
		for i in range(1, tempos.size()):
			if tempos[i] - tempos[i - 1] < 59.9:
				ok = false
		checar(ok, "[%d] intervalo >= 60 s entre falas (%s)" % [lv, str(tempos.map(func(x): return snappedf(x - t_ini, 0.1)))])
		# 2a campanha adiantada: a fala do Osmar NAO repete (once)
		gs.indice_escada = 3
		gs.aposentar()
		gs.nova_carreira()
		var p2: Array = []
		gs.fala_pedida.connect(func(q: String, t: String, id: String) -> void: p2.append(id))
		var falas2: Array = []
		_simular_falas(gs, 200.0, falas2)
		checar(not p2.has(id_esp), "[%d] 2a campanha adiantada: %s nao repete (%s)" % [lv, id_esp, str(p2)])
		_liberar(gs)
	# lineage SEM o marco da academia (save de debug): o Osmar nao esta desenhado na academia -> a fala se perde?
	var g3 := _do_real("qa92_fala_semmarco", ["ctr_metro_8", "ctr_start_gym"], 500000)
	g3.escola.milestones.erase("cena_primeira_academia")
	var p3: Array = []
	g3.fala_pedida.connect(func(q: String, t: String, id: String) -> void: p3.append(id))
	g3.indice_escada = 3
	g3.aposentar()
	g3.nova_carreira()
	var f3: Array = []
	_simular_falas(g3, 150.0, f3)
	print("INFO sem marco da academia: falas=", str(p3), " coach_presente=", g3.coach_presente())
	checar(true, "INFO (sem checagem): lineage sem marco cena_primeira_academia: falas %s" % str(p3))
	_liberar(g3)
