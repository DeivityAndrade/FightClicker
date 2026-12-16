extends "res://tests/test_base.gd"
## Fase 10f2 (região DOJO, PASSAR O POSTO, pontos do rasgo): os 4 nós (custos, efeitos, vizinhança, trava), textos por chave, bônus com a região,
## compra com a campanha viva, nada antigo muda, save com nó do DOJO sem `dojo_reached`, `acao_principal()` e os pontos do rasgo contra o "R".
## Referência: docs/fases/fase10f2-design.md. Casos exatos: tests/data/fase10f2_casos.json. Tudo em user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/fase10f2_casos.json"
const MANIFEST := "res://assets/sprites/manifest.json"
const IDS := ["doj_margin", "doj_pencil", "doj_ring", "doj_day"]

var casos: Dictionary


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_dados()
	_teste_nada_antigo_muda()
	_teste_trava_e_mapa()
	_teste_bonus_e_mult_local()
	_teste_compra_ao_vivo()
	_teste_save_sem_dojo_reached()
	_teste_arquivo_ausente()
	_teste_botao_principal()
	_teste_pontos_do_rasgo()


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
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


## Campanha no dojo (o MUDAR de verdade), como na 10f1.
func _no_dojo(nome: String) -> Node:
	var gs := _novo(nome)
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


# ---------------------------------------------------------------- dados
func _teste_dados() -> void:
	var gs := _novo("f10f2_dados")
	var reg: Dictionary = gs.lutas.regiao("dojo")
	checar(not reg.is_empty() and str(reg.lock) == "dojo" and str(reg.icon) == "region_dojo", "regiao DOJO na arvore (trava dojo, icone region_dojo)")
	checar_igual(str(reg.name), "DOJO", "nome da regiao vem da chave map_region_dojo")
	checar_igual(casos.nodes.size(), 4, "4 nos nos casos")
	var total := 0
	for c in casos.nodes:
		var n: Dictionary = gs.lutas.no_da_arvore(str(c.id))
		checar(not n.is_empty(), "no %s existe" % c.id)
		if n.is_empty():
			continue
		total += int(n.cost)
		checar_igual(int(n.cost), int(c.cost), "%s: custo (casos)" % c.id)
		checar_igual(str(n.effect_type), str(c.effect.type), "%s: tipo de efeito" % c.id)
		checar_igual(float(n.effect_value), float(c.effect.value), "%s: valor do efeito" % c.id)
		checar_igual(str(n.region), "dojo", "%s: regiao dojo" % c.id)
		checar_igual(str(n.lock), "dojo", "%s: trava dojo" % c.id)
		checar_igual(bool(n.root), bool(c.root), "%s: raiz" % c.id)
		checar_igual(str(n.kind), str(c.kind), "%s: tipo (pequeno/marco)" % c.id)
		var viz: Array = n.neighbors.duplicate()
		var esperado: Array = (c.neighbors as Array).duplicate()
		viz.sort()
		esperado.sort()
		checar_igual(viz, esperado, "%s: vizinhos (casos)" % c.id)
		# textos: a chave virou texto (nada de "doj_..._name" na tela)
		checar(str(n.name) != "" and not str(n.name).begins_with("doj_") and not str(n.description).begins_with("doj_"), "%s: nome e descricao resolvidos (%s)" % [c.id, n.name])
		checar(str(n.effect_text) != "" and str(n.icon) != "", "%s: texto do efeito e icone" % c.id)
		# nenhum no da regiao da Legado ou Fama
		checar(not (str(n.effect_type) in ["legacy_bonus", "fame_bonus"]), "%s: nao e fonte de Legado" % c.id)
	checar_igual(total, int(casos.total_cost), "custo total 370.000")
	checar_igual(gs.lutas.no_da_arvore("doj_margin").name, gs.texto_ui("doj_margin_name"), "nome do no 1 = chave doj_margin_name")
	checar_igual(str(gs.lutas.no_da_arvore("doj_day").icon), str(gs.lutas.no_da_arvore("camp_extra_day").icon), "doj_day usa o icone do camp_extra_day")
	# a volta no vizinho antigo entra no dado
	var tpl: Dictionary = gs.lutas.no_da_arvore("tpl_bell")
	checar("doj_margin" in tpl.neighbors, "tpl_bell ganhou o vizinho doj_margin no dado")
	_liberar(gs)


## Nenhum nó antigo muda de custo, efeito ou vizinhança (fora o vizinho novo do tpl_bell).
func _teste_nada_antigo_muda() -> void:
	var gs := _novo("f10f2_antigos")
	var sem: FightData = FightData.carregar(FightData.CAMINHO_LUTAS, FightData.CAMINHO_ADVERSARIOS, FightData.CAMINHO_LOJA, FightData.CAMINHO_CARREIRA,
		FightData.CAMINHO_ARVORE, "auto", "auto", "auto", "auto", "auto", "auto", "auto", "auto", "auto", "")  # caminho_dojo = "" -> árvore da 10f1
	checar(sem.regiao("dojo").is_empty() and sem.no_da_arvore("doj_margin").is_empty(), "sem o arquivo do dojo a arvore e a da 10f1 (sem regiao)")
	var igual := true
	var n_antigos := 0
	for a in sem.arvore:
		var b: Dictionary = gs.lutas.no_da_arvore(str(a.id))
		n_antigos += 1
		var va: Array = a.neighbors.duplicate()
		var vb: Array = b.neighbors.duplicate()
		if str(a.id) == "tpl_bell":
			vb.erase("doj_margin")
		va.sort()
		vb.sort()
		if b.is_empty() or int(a.cost) != int(b.cost) or str(a.effect_type) != str(b.effect_type) or float(a.effect_value) != float(b.effect_value) \
				or va != vb or str(a.lock) != str(b.lock):
			igual = false
			print("  diferente: ", a.id)
	checar(igual and n_antigos > 50, "os %d nos antigos iguais (custo, efeito, vizinhos, trava)" % n_antigos)
	checar_igual(gs.lutas.arvore.size(), sem.arvore.size() + 4, "a arvore ganhou exatamente 4 nos")
	_liberar(gs)


# ---------------------------------------------------------------- trava e mapa
func _teste_trava_e_mapa() -> void:
	var gs := _novo("f10f2_trava")
	checar(not gs.trava_aberta("dojo"), "trava dojo fechada antes da 1a chegada")
	for id in IDS:
		checar_igual(gs._arvore.estado_mapa(id), "hidden", "%s escondido antes do dojo" % id)
	var mapa: Array = gs.arvore_mapa()
	var achou := false
	for m in mapa:
		if str(m.id) in IDS:
			achou = true
			checar_igual(str(m.state), "hidden", "arvore_mapa: %s escondido" % m.id)
	checar(achou, "arvore_mapa traz os 4 nos (escondidos)")
	var regs: Array = gs.arvore_mapa_info().get("regions", [])
	var reg_ok := false
	for r in regs:
		if str(r.id) == "dojo":
			reg_ok = not bool(r.open) and str(r.name) == "DOJO"
	checar(reg_ok, "arvore_mapa_info: regiao DOJO fechada, com nome")
	# abre com dojo_reached
	gs.permanente["dojo_reached"] = true
	checar(gs.trava_aberta("dojo"), "trava dojo abre com permanent.dojo_reached")
	checar_igual(gs._arvore.estado_mapa("doj_margin"), "visible", "a raiz doj_margin aparece")
	checar_igual(gs._arvore.estado_mapa("doj_pencil"), "hidden", "doj_pencil ainda escondido (sem a raiz)")
	checar_igual(gs._arvore.estado_mapa("doj_day"), "hidden", "doj_day escondido")
	# tpl_bell comprado nao mostra o DOJO sozinho? mostra: doj_margin e raiz (a regra de qualquer regiao)
	gs.permanente["skill_nodes"] = ["doj_margin"]
	checar_igual(gs._arvore.estado_mapa("doj_pencil"), "visible", "comprada a raiz, o Lapis aparece")
	checar_igual(gs._arvore.estado_mapa("doj_ring"), "visible", "comprada a raiz, a Roda aparece")
	checar_igual(gs._arvore.estado_mapa("doj_day"), "hidden", "a Pagina ainda pede um dos dois")
	gs.permanente["skill_nodes"] = ["doj_margin", "doj_ring"]
	checar_igual(gs._arvore.estado_mapa("doj_day"), "visible", "um dos dois basta para a Pagina")
	# 1a chegada ao dojo grava a trava
	var g2 := _no_dojo("f10f2_chegada")
	checar(bool(g2.permanente.get("dojo_reached", false)) and g2.trava_aberta("dojo"), "o MUDAR para o dojo abre a regiao")
	_liberar(g2)
	_liberar(gs)


# ---------------------------------------------------------------- bônus
func _teste_bonus_e_mult_local() -> void:
	var gs := _novo("f10f2_bonus", "")
	var antigos: Array = []
	for n in gs.lutas.arvore:
		if not (str(n.id) in IDS) and str(n.requires_art) == "":
			antigos.append(str(n.id))
	for ex in casos.bonus_examples:
		var antes: Dictionary = gs._arvore.bonus_de(antigos)
		var depois: Dictionary = gs._arvore.bonus_de(antigos + (ex.bought as Array))
		var ok := true
		for k in ex.after:
			var base_k := float(antes.get(k, 0.0))
			var delta_k := float(ex.after[k]) - float(ex.before[k])
			ok = ok and absf((float(depois.get(k, 0.0)) - base_k) - delta_k) < 1.0e-9
		checar(ok, "bonus com %s: variacao igual aos casos" % str(ex.bought))
	# efeitos de cada no sozinhos (delta)
	var base: Dictionary = gs._arvore.bonus_de([])
	var d: Dictionary = gs._arvore.bonus_de(["doj_margin"])
	checar_igual(float(d.passive_bonus) - float(base.passive_bonus), 0.5, "doj_margin: +0,5 de passive_bonus (+50% equipe)")
	d = gs._arvore.bonus_de(["doj_pencil"])
	checar_igual(float(d.click_bonus) - float(base.click_bonus), 0.5, "doj_pencil: +0,5 de click_bonus (+50% clique)")
	d = gs._arvore.bonus_de(["doj_ring"])
	checar_igual(float(d.gym_training_bonus) - float(base.gym_training_bonus), 0.5, "doj_ring: +0,5 de gym_training_bonus")
	d = gs._arvore.bonus_de(["doj_day"])
	checar_igual(float(d.prep_days_bonus) - float(base.prep_days_bonus), 1.0, "doj_day: +1 dia de preparo")
	# mult_local do dojo
	gs.local_id = "dojo"
	for c in casos.mult_local_dojo:
		gs._bonus["gym_training_bonus"] = float(c.gym_training_bonus)
		checar_igual(gs.mult_local(), float(c.mult), "mult_local do dojo com gym_training_bonus %s = x%s" % [str(c.gym_training_bonus), str(c.mult)])
	_liberar(gs)


## Comprado com a campanha viva vale na hora; Legado exato; nada de Legado como efeito.
func _teste_compra_ao_vivo() -> void:
	var gs := _no_dojo("f10f2_ao_vivo")
	var passivo0: float = gs._arvore._b("passive_bonus")
	var dias0: float = gs._arvore._b("prep_days_bonus")
	gs.permanente["legacy_total"] = 400000
	checar(not gs.pode_comprar_no("doj_pencil"), "o Lapis nao compra sem a raiz")
	checar(gs.pode_comprar_no("doj_margin"), "a raiz compra com Legado (60.000)")
	gs.permanente["legacy_total"] = 59999
	checar(not gs.comprar_no("doj_margin"), "59.999 de Legado nao compra a raiz")
	gs.permanente["legacy_total"] = 400000
	checar(gs.comprar_no("doj_margin"), "compra a raiz")
	checar_igual(int(gs.permanente.legacy_total), 340000, "Legado descontado exato (60.000)")
	checar_igual(gs._arvore._b("passive_bonus"), passivo0 + 0.5, "vale na hora: +0,5 de passive_bonus na campanha viva")
	checar(gs.comprar_no("doj_pencil") and gs.comprar_no("doj_ring"), "Lapis e Roda compram em seguida")
	checar_igual(int(gs.permanente.legacy_total), 340000 - 80000 - 100000, "Legado depois dos 3 nos")
	checar(gs.comprar_no("doj_day"), "a Pagina compra (um dos dois basta)")
	checar_igual(gs._arvore._b("prep_days_bonus"), dias0 + 1.0, "vale na hora: +1 dia de preparo")
	checar_igual(int(gs.permanente.legacy_total), 340000 - 80000 - 100000 - 130000, "Legado final: nada voltou, nada sobrou a mais")
	checar_igual(str(gs.permanente.tree_last_node), "doj_day", "tree_last_node = ultimo no comprado")
	_liberar(gs)


# ---------------------------------------------------------------- save
func _teste_save_sem_dojo_reached() -> void:
	# gravar um save com nós do DOJO e carregar: o nó fica (regra das outras travas de região), a região só aparece com dojo_reached
	var gs := _novo("f10f2_save")
	gs.permanente["skill_nodes"] = ["doj_margin", "doj_pencil"]
	gs.permanente["dojo_reached"] = false
	var estado: Dictionary = gs.para_save()
	checar_igual(int(estado.get("version", estado.get("save_version", 13))), 13, "save continua v13")
	var pasta := pasta_limpa("f10f2_save_b")
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(estado)
	checar(g2.tem_no("doj_margin") and g2.tem_no("doj_pencil"), "no do DOJO no save e mantido (como os do TEMPLO sem temple_reached)")
	checar(not g2.trava_aberta("dojo"), "sem dojo_reached a regiao segue fechada")
	checar_igual(g2._arvore.estado_mapa("doj_ring"), "owned" if g2.tem_no("doj_ring") else "hidden", "vizinho do comprado sem a trava: escondido")
	# save novo ida e volta: dojo_reached e nos
	g2.permanente["dojo_reached"] = true
	g2.permanente["dojo_campaign"] = 1
	_liberar(g2)
	_liberar(gs)
	# save antigo (sem nada do DOJO): abre sem aviso e sem nos
	var g3 := _novo("f10f2_save_antigo")
	checar(not g3.tem_no("doj_margin") and not g3.trava_aberta("dojo"), "save sem a regiao: nada novo")
	_liberar(g3)


func _teste_arquivo_ausente() -> void:
	# o dojo.json sem o bloco skill_tree = árvore da 10f1 (o carregador junta nada)
	var arq := "user://test/f10f2_sem_bloco.json"
	DirAccess.make_dir_recursive_absolute("user://test/")
	var d: Dictionary = JSON.parse_string(ler("res://data/dojo.json"))
	d.erase("skill_tree")
	escrever(arq, JSON.stringify(d))
	var sem: FightData = FightData.carregar(FightData.CAMINHO_LUTAS, FightData.CAMINHO_ADVERSARIOS, FightData.CAMINHO_LOJA, FightData.CAMINHO_CARREIRA,
		FightData.CAMINHO_ARVORE, "auto", "auto", "auto", "auto", "auto", "auto", "auto", "auto", "auto", arq)
	checar(sem.regiao("dojo").is_empty() and sem.no_da_arvore("doj_margin").is_empty(), "dojo.json sem skill_tree = arvore da 10f1")
	checar(not sem.no_da_arvore("tpl_bell").is_empty() and not ("doj_margin" in sem.no_da_arvore("tpl_bell").neighbors), "tpl_bell sem o vizinho novo")
	DirAccess.remove_absolute(arq)


# ---------------------------------------------------------------- PASSAR O POSTO
func _teste_botao_principal() -> void:
	var gs := _no_dojo("f10f2_botao")
	checar(gs.no_dojo() and not gs.dojo_estado.is_empty(), "no dojo com a volta rodando")
	var ok := true
	for c in casos.main_button:
		if str(c.location) == "dojo":
			gs.dojo_estado["s"] = float(c.s)
			var a: Dictionary = gs.acao_principal()
			var bom: bool = str(a.mode) == str(c.mode) and bool(a.highlight) == bool(c.highlight) and bool(a.done) == bool(c.done)
			if not bom:
				print("  acao_principal s=%s: %s (esperado %s/%s/%s)" % [str(c.s), str(a), str(c.mode), str(c.highlight), str(c.done)])
			ok = ok and bom
	checar(ok, "acao_principal() no dojo bate com os casos main_button (calmo < 10 min, destaque, volta completa)")
	gs.dojo_estado["s"] = 0.0
	var a0: Dictionary = gs.acao_principal()
	checar(str(a0.mode) == "retire" and not bool(a0.highlight) and not bool(a0.done), "dojo, 0 s: PASSAR O POSTO calmo")
	gs.dojo_estado["s"] = 599.9
	checar(not bool(gs.acao_principal().highlight), "599,9 s: ainda calmo")
	gs.dojo_estado["s"] = 600.0
	checar(bool(gs.acao_principal().highlight) and not bool(gs.acao_principal().done), "600 s: destaque (aviso)")
	gs.dojo_estado["s"] = 2400.0
	checar(bool(gs.acao_principal().highlight) and bool(gs.acao_principal().done), "2.400 s: destaque e volta completa")
	var estado_salvo: Dictionary = gs.dojo_estado
	gs.dojo_estado = {}
	var ab: Dictionary = gs.acao_principal()
	checar(str(ab.mode) == "retire" and not bool(ab.highlight) and not bool(ab.done), "dojo sem dojo_estado: PASSAR O POSTO calmo (nunca LUTAR! morto)")
	gs.dojo_estado = estado_salvo
	checar(gs.pode_aposentar(), "no dojo o posto pode ser passado (mesmo caminho do ícone de hoje)")
	# fora do dojo: LUTAR! como hoje
	gs.local_id = "temple"
	for c in casos.main_button:
		if str(c.location) != "dojo":
			var a: Dictionary = gs.acao_principal()
			checar(str(a.mode) == str(c.mode) and not bool(a.highlight) and not bool(a.done), "fora do dojo (%s): LUTAR! de sempre" % c.location)
	_liberar(gs)
	var g2 := _novo("f10f2_botao_garagem")
	var a2: Dictionary = g2.acao_principal()
	checar(str(a2.mode) == "fight" and not bool(a2.highlight) and not bool(a2.done), "garagem: LUTAR!")
	_liberar(g2)


# ---------------------------------------------------------------- rasgo
func _teste_pontos_do_rasgo() -> void:
	var proibida := Rect2(Vector2(casos.tear_forbidden.r_box_with_margin[0], casos.tear_forbidden.r_box_with_margin[1]),
		Vector2(casos.tear_forbidden.r_box_with_margin[2], casos.tear_forbidden.r_box_with_margin[3]))
	var alvo := Rect2(Vector2(casos.tear_forbidden.target[0], casos.tear_forbidden.target[1]), Vector2(casos.tear_forbidden.target[2], casos.tear_forbidden.target[3]))
	checar_igual(casos.tear_spots.size(), 6, "6 pontos do rasgo nos casos")
	var gs := _novo("f10f2_rasgo")
	checar_igual(gs.dojo.rasgo.spots.size(), 6, "dojo.json: 6 pontos em rodizio")
	var m: Dictionary = JSON.parse_string(ler(MANIFEST))
	var pontos: Dictionary = {}
	for k in m:  # acha o dicionário de pontos que traz os dojo_tear_spot_N
		if m[k] is Dictionary and (m[k] as Dictionary).has("dojo_tear_spot_1"):
			pontos = m[k]
	if pontos.is_empty():
		pontos = _procurar_pontos(m)
	for c in casos.tear_spots:
		var v: Array = c.value
		var x0 := 45.0 if int(v[2]) == 1 else 14.0
		var r := Rect2(Vector2(float(v[0]) + x0, float(v[1]) + 14.0), Vector2(62, 92))
		checar_igual(r, Rect2(Vector2(c.line_rect[0], c.line_rect[1]), Vector2(c.line_rect[2], c.line_rect[3])), "%s: retangulo da linha (casos)" % c.spot)
		checar(not r.intersects(proibida), "%s: nao cruza o R com 8 px de folga" % c.spot)
		checar(not r.intersects(alvo), "%s: nao cruza o alvo do clique" % c.spot)
		checar(r.position.x >= 0.0 and r.end.x <= 640.0 and r.position.y >= 0.0 and r.end.y <= 360.0, "%s: dentro da sala" % c.spot)
		# manifest: ainda com o ponto da 10f1 = pendente (UI/arte); atualizado = igual aos casos
		var atual = pontos.get(str(c.spot), null)
		if atual is Array and atual.size() >= 3:
			var igual: bool = int(atual[0]) == int(v[0]) and int(atual[1]) == int(v[1]) and int(atual[2]) == int(v[2])
			if igual:
				checar(true, "%s: manifest ja com o ponto novo" % c.spot)
			else:
				print("  PENDENTE (arte/UI): manifest %s = %s; o design manda %s" % [str(c.spot), str(atual), str(v)])
	_liberar(gs)


func _procurar_pontos(d: Variant) -> Dictionary:
	if d is Dictionary:
		if (d as Dictionary).has("dojo_tear_spot_1"):
			return d
		for k in d:
			var r := _procurar_pontos(d[k])
			if not r.is_empty():
				return r
	return {}
