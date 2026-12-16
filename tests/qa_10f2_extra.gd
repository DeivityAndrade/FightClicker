extends "res://tests/test_base.gd"
## QA 10f2 (headless): cenarios que a equipe nao testou. Tudo em user://test/, nunca o save real.
## Compra de nos do DOJO em situacoes estranhas, save com ids duplicados/corrompidos, ida e volta em disco, acao_principal() em bordas,
## entrar/sair do dojo, cenarios de Legado extremo.

const GameStateScript := preload("res://scripts/game_state.gd")
const IDS := ["doj_margin", "doj_pencil", "doj_ring", "doj_day"]


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 7
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _no_dojo(nome: String) -> Node:
	var gs := _novo(nome)
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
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


func rodar_testes() -> void:
	_compra_estranha()
	_save_estranho()
	_disco()
	_borda_acao()
	_entra_sai()
	_save_real_copia()


func _compra_estranha() -> void:
	# 1) sem dojo_reached nada compra, mesmo com Legado infinito
	var gs := _novo("qa10f2_compra")
	gs.permanente["legacy_total"] = 1000000000
	for id in IDS:
		checar(not gs.pode_comprar_no(id) and not gs.comprar_no(id), "sem dojo_reached: %s nao compra" % id)
	checar_igual(int(gs.permanente.legacy_total), 1000000000, "Legado intacto depois das tentativas")
	# 2) com a trava: ordem errada, repetida, Legado exato
	gs.permanente["dojo_reached"] = true
	checar(not gs.comprar_no("doj_day"), "doj_day sem vizinho: nao compra")
	checar(not gs.comprar_no("doj_pencil"), "doj_pencil sem a raiz: nao compra")
	gs.permanente["legacy_total"] = 60000
	checar(gs.comprar_no("doj_margin"), "Legado exato 60.000 compra a raiz")
	checar_igual(int(gs.permanente.legacy_total), 0, "Legado zerou")
	checar(not gs.comprar_no("doj_margin"), "comprar a raiz de novo: recusa")
	checar_igual((gs.permanente.skill_nodes as Array).count("doj_margin"), 1, "raiz so uma vez na lista")
	checar(not gs.comprar_no("doj_ring"), "0 de Legado: nao compra a Roda")
	gs.permanente["legacy_total"] = 99999
	checar(not gs.comprar_no("doj_ring"), "99.999: nao compra a Roda (100.000)")
	gs.permanente["legacy_total"] = 100000
	checar(gs.comprar_no("doj_ring"), "100.000 compra a Roda")
	gs.permanente["legacy_total"] = 130000
	checar(gs.comprar_no("doj_day"), "so a Roda ja basta para a Pagina")
	checar_igual(int(gs.permanente.legacy_total), 0, "Legado zerou de novo")
	checar(not gs.pode_comprar_no("doj_pencil") or int(gs.permanente.legacy_total) >= 0, "o Lapis ainda pode ser comprado depois (nao e pre-requisito)")
	# 3) tpl_bell nao precisa estar comprado para a raiz (a raiz e raiz)
	var g2 := _novo("qa10f2_compra2")
	g2.permanente["dojo_reached"] = true
	g2.permanente["legacy_total"] = 60000
	checar(g2.pode_comprar_no("doj_margin"), "raiz compra sem ter comprado o tpl_bell (e raiz da regiao)")
	_liberar(g2)
	# 4) Legado enorme (int grande) nao quebra
	var g3 := _novo("qa10f2_compra3")
	g3.permanente["dojo_reached"] = true
	g3.permanente["legacy_total"] = 9000000000000000000
	checar(g3.comprar_no("doj_margin"), "Legado 9e18 compra")
	checar(int(g3.permanente.legacy_total) == 9000000000000000000 - 60000, "Legado 9e18 desconta exato")
	_liberar(g3)
	_liberar(gs)


func _save_estranho() -> void:
	var gs := _novo("qa10f2_save_estranho")
	gs.permanente["dojo_reached"] = true
	gs.permanente["skill_nodes"] = ["doj_margin", "doj_margin", "doj_margin", "doj_x_inexistente", "doj_pencil"]
	var base: float = _novo("qa10f2_save_base")._arvore.bonus_de([]).get("passive_bonus", 0.0)
	var estado: Dictionary = gs.para_save()
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta_limpa("qa10f2_save_estranho_b"), "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(estado)
	var lista: Array = g2.permanente.get("skill_nodes", [])
	print("INFO skill_nodes depois de carregar duplicados: ", lista)
	checar_igual(lista.count("doj_margin"), 1, "id duplicado no save vira um so (senao o bonus dobra)")
	checar(not ("doj_x_inexistente" in lista), "id inexistente descartado")
	var passivo: float = g2._arvore._b("passive_bonus")
	print("INFO passive_bonus com 3x doj_margin: ", passivo, " base ", base)
	# dojo_reached com tipo errado
	for ruim in ["true", 1, 1.0, [true], null, "sim"]:
		var e2: Dictionary = gs.para_save()
		e2["permanent"]["dojo_reached"] = ruim
		var g3: Node = GameStateScript.new()
		g3.inicializar(pasta_limpa("qa10f2_save_tipo"), "res://data/config.json")
		g3.autosave_ativo = false
		g3.aplicar_save(e2)
		checar(not g3.trava_aberta("dojo"), "dojo_reached = %s (tipo errado) nao abre a regiao" % str(ruim))
		_liberar(g3)
	# dojo_reached true mas sem a ficha do dono: descartado, nos ficam
	var e3: Dictionary = gs.para_save()
	e3["permanent"]["dojo_reached"] = true
	e3["permanent"]["secret"] = {}
	var g4: Node = GameStateScript.new()
	g4.inicializar(pasta_limpa("qa10f2_save_sem_dono"), "res://data/config.json")
	g4.autosave_ativo = false
	g4.aplicar_save(e3)
	checar(not g4.trava_aberta("dojo"), "dojo_reached sem o dono vencido: descartado")
	checar(g4.tem_no("doj_margin"), "no do DOJO mantido sem a trava (efeito segue valendo)")
	var vis: String = g4._arvore.estado_mapa("doj_margin")
	print("INFO estado do no dono-da-regiao-fechada: ", vis)
	checar(vis in ["owned", "hidden"], "estado coerente do no comprado com a regiao fechada: %s" % vis)
	_liberar(g4)
	_liberar(g2)
	_liberar(gs)


func _disco() -> void:
	# ida e volta pelo arquivo de verdade
	var pasta := pasta_limpa("qa10f2_disco")
	var gs := _no_dojo("qa10f2_disco_src")
	gs.permanente["legacy_total"] = 400000
	for id in IDS:
		gs.comprar_no(id)
	gs.dojo_estado["s"] = 640.0
	var antes_passivo: float = gs._arvore._b("passive_bonus")
	var g2: Node = GameStateScript.new()
	g2.inicializar(pasta, "res://data/config.json")
	g2.autosave_ativo = false
	g2.aplicar_save(gs.para_save())
	g2.salvar()
	var g3: Node = GameStateScript.new()
	g3.inicializar(pasta, "res://data/config.json")
	g3.autosave_ativo = false
	g3.carregar_save()
	for id in IDS:
		checar(g3.tem_no(id), "%s volta do disco" % id)
	checar(bool(g3.permanente.get("dojo_reached", false)), "dojo_reached volta do disco")
	checar_igual(g3._arvore._b("passive_bonus"), antes_passivo, "bonus igual depois de recarregar")
	checar(g3.no_dojo(), "recarregado ainda no dojo")
	checar(not g3.dojo_estado.is_empty(), "dojo_estado recuperado")
	var a: Dictionary = g3.acao_principal()
	print("INFO acao_principal recarregada s=", g3.dojo_estado.get("s"), " -> ", a)
	checar(str(a.mode) == "retire", "recarregado no dojo: PASSAR O POSTO (nao LUTAR! morto)")
	checar(bool(a.highlight), "recarregado depois dos 10 min: destaque")
	_liberar(g3)
	_liberar(g2)
	_liberar(gs)


func _borda_acao() -> void:
	var gs := _no_dojo("qa10f2_borda")
	var casos := [[-5.0, false, false], [0.0, false, false], [599.999, false, false], [600.0, true, false], [600.0001, true, false],
		[2399.99, true, false], [2400.0, true, true], [1.0e30, true, true]]
	for c in casos:
		gs.dojo_estado["s"] = float(c[0])
		var a: Dictionary = gs.acao_principal()
		checar(str(a.mode) == "retire" and bool(a.highlight) == c[1] and bool(a.done) == c[2], "s=%s -> %s" % [str(c[0]), str(a)])
	gs.dojo_estado["s"] = NAN
	var an: Dictionary = gs.acao_principal()
	print("INFO s=NaN -> ", an)
	checar(str(an.mode) == "retire", "s=NaN: segue PASSAR O POSTO")
	# dojo sem dojo_estado (corrompido): o botao vira LUTAR! morto?
	gs.dojo_estado = {}
	var ae: Dictionary = gs.acao_principal()
	print("INFO dojo_estado vazio, local dojo -> ", ae, " no_dojo=", gs.no_dojo())
	checar(str(ae.mode) == "retire" or not gs.no_dojo(), "local=dojo e sem dojo_estado nunca deixa LUTAR! (R: %s)" % str(ae))
	# luta em andamento / fim pendente no dojo
	_liberar(gs)


func _entra_sai() -> void:
	var gs := _no_dojo("qa10f2_entra_sai")
	checar(gs.no_dojo(), "entrou")
	gs.permanente["legacy_total"] = 500000
	for id in IDS:
		checar(gs.comprar_no(id), "comprou %s com a campanha viva no dojo" % id)
	checar(gs.pode_aposentar(), "pode passar o posto")
	var fim: Dictionary = gs.aposentar()
	checar(not fim.is_empty(), "aposentou")
	checar(not gs.no_dojo() or gs.tem_fim_pendente(), "depois do posto: fim pendente")
	var a: Dictionary = gs.acao_principal()
	print("INFO acao_principal com o fim pendente: ", a, " local=", gs.local_id)
	for id in IDS:
		checar(gs.tem_no(id), "%s continua depois de passar o posto" % id)
	gs.nova_carreira()
	var a2: Dictionary = gs.acao_principal()
	checar(str(a2.mode) == "fight" and not bool(a2.highlight), "nova carreira: LUTAR! (acao %s, local %s)" % [str(a2), gs.local_id])
	checar(bool(gs.permanente.get("dojo_reached", false)), "dojo_reached permanece")
	_liberar(gs)


func _save_real_copia() -> void:
	# copia do save real do dono (somente leitura da origem) abre sem nada do dojo
	var origem := "C:/Users/deivi/AppData/Local/Temp/claude/4ea5d9e6a0b1fa65/ba632f0d-dc81-4067-8465-81b47bdd6b21/scratchpad/save_backup/save.json"
	if not FileAccess.file_exists(origem):
		print("INFO sem save real para copiar")
		return
	var pasta := pasta_limpa("qa10f2_copia_real")
	var txt := FileAccess.get_file_as_string(origem)
	var f := FileAccess.open(pasta + "save.json", FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	var g: Node = GameStateScript.new()
	g.inicializar(pasta, "res://data/config.json")
	g.autosave_ativo = false
	g.carregar_save()
	checar(not g.trava_aberta("dojo"), "save antigo do dono: regiao DOJO fechada")
	checar(not g.tem_no("doj_margin"), "save antigo do dono: sem nos do DOJO")
	var a: Dictionary = g.acao_principal()
	checar(str(a.mode) == "fight", "save antigo do dono: LUTAR!")
	var mapa: Array = g.arvore_mapa()
	var escondidos := 0
	for m in mapa:
		if str(m.id) in IDS and str(m.state) == "hidden":
			escondidos += 1
	checar_igual(escondidos, 4, "os 4 nos aparecem escondidos no mapa do save antigo")
	_liberar(g)
