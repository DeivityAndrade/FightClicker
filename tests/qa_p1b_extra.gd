extends "res://tests/test_base.gd"
## QA do P1b: cenarios fora do teste do Programador (trocar de aparelho cheio, Metronomo, frenesi, cena, sucessao, extremos).

const GameStateScript := preload("res://scripts/game_state.gd")


func _novo(nome: String, arte: String, aparelho: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.escolher_arte(arte)
	for a in ["speed_bag", "grappling_dummy", "kick_bag", "punching_bag"]:
		if not gs.aparelhos_montados_ids.has(a):
			gs.aparelhos_montados_ids.append(a)
	if aparelho != "":
		gs.foco = aparelho
	gs.dados.crit_chance = 0.0
	return gs


func rodar_testes() -> void:
	# 1. pera cheia, trocar de aparelho -> zera; voltar -> vazio
	var gs := _novo("qa_pera", "boxing", "speed_bag")
	for i in 15:
		gs.clicar()
	checar(gs.ritmo == 10, "pera: ritmo 10 depois de 15 cliques (ritmo=%d)" % gs.ritmo)
	gs.foco = "punching_bag"
	checar(gs.mult_trunfo(false) == 1.0 and gs.trunfo_do_foco().is_empty(), "pera: trocar para o saco zera e some o selo")
	gs.foco = "speed_bag"
	checar(gs.ritmo == 0 and gs.mult_trunfo(false) == 1.0, "pera: voltar = vazio (ritmo=%d)" % gs.ritmo)
	# troca com ritmo > 0 sem ler antes (so no soco)
	for i in 6:
		gs.clicar()
	gs.foco = "punching_bag"
	var base_saco: float = gs.por_clique()
	gs.clicar()
	gs.foco = "speed_bag"
	checar(gs.ritmo == 0, "pera: troca e clique no saco sem ler API, voltar = 0 (ritmo=%d)" % gs.ritmo)
	# 2. Metronomo com pera: auto-soco nao sobe ritmo
	gs.ritmo = 0
	for i in 30:
		gs.auto_socar()
	checar(gs.ritmo == 0, "pera: auto-soco nao sobe o ritmo (ritmo=%d)" % gs.ritmo)
	gs.ritmo = 10
	checar(is_equal_approx(gs.por_auto_soco(), gs._loja._base_soco()), "pera: auto-soco sem bonus do ritmo")
	# ritmo cai por tempo
	gs.ritmo = 10
	gs.ritmo_t = 0.0
	gs.tick(0.65)
	checar(gs.ritmo == 9, "pera: 0,65 s parado cai 1 nivel (ritmo=%d)" % gs.ritmo)
	gs.tick(100.0)
	checar(gs.ritmo == 0, "pera: tick longo zera, sem negativo (ritmo=%d)" % gs.ritmo)
	gs.tick(0.0)
	gs.tick(-5.0)
	gs.tick(NAN)
	gs.tick(INF)
	checar(gs.ritmo == 0 and gs.ritmo_t >= 0.0, "pera: delta invalido nao quebra")
	_liberar(gs)

	# 3. boneco: pegada cheia, vale no auto, troca zera
	gs = _novo("qa_boneco", "bjj", "grappling_dummy")
	var b0: float = gs._loja._base_soco()
	for i in 700:
		gs.tick(0.1)
	checar(is_equal_approx(gs.pegada_s, 60.0), "boneco: 70 s de sala enche (%s)" % str(gs.pegada_s))
	checar(is_equal_approx(gs.por_auto_soco(), b0 * 1.65), "boneco: auto-soco x1,65")
	var r: Dictionary = gs.auto_socar()
	checar(not r.is_empty() and is_equal_approx(float(r.ganho), b0 * 1.65), "boneco: Metronomo ganha x1,65")
	gs.foco = "punching_bag"
	gs.tick(0.1)
	gs.foco = "grappling_dummy"
	checar(gs.pegada_s == 0.0, "boneco: trocar zera pegada (%s)" % str(gs.pegada_s))
	# pegada nao enche na cena da sala
	gs.cena_sala = "primeira_academia"
	gs.tick(30.0)
	checar(gs.pegada_s == 0.0, "boneco: cena da academia nao enche (%s)" % str(gs.pegada_s))
	gs.cena_sala = ""
	gs.sucessao = "scene_1"
	gs.tick(30.0)
	checar(gs.pegada_s == 0.0, "boneco: sucessao nao enche (%s)" % str(gs.pegada_s))
	gs.sucessao = "none"
	# modal aberto (dt?)
	gs.tick(10.0)
	var p10: float = gs.pegada_s
	checar(p10 > 0.0, "boneco: volta a encher depois (%s)" % str(p10))
	# salvar e carregar no meio
	gs.salvar()
	var foco_antes: String = gs.foco
	gs.pegada_s = 50.0
	gs.carregar_save()
	checar(gs.pegada_s == 0.0 and gs.foco == foco_antes, "boneco: salvar/carregar zera pegada, foco igual (%s, %s)" % [str(gs.pegada_s), gs.foco])
	var estado_txt := JSON.stringify(gs._save.montar_estado()) if gs._save.has_method("montar_estado") else ""
	if estado_txt != "":
		checar(not ("pegada" in estado_txt or "ritmo" in estado_txt or "marcas" in estado_txt), "save nao tem chaves do trunfo")
	_liberar(gs)

	# 4. saco de chute: 3 marcas, troca zera; rodado + frenesi; Metronomo nao marca
	gs = _novo("qa_saco", "muay_thai", "kick_bag")
	gs.dados.crit_chance = 1.0
	var a: Dictionary = gs.academia.arte("muay_thai")
	a.rule["chance_add"] = 0.0
	for i in 3:
		gs.clicar()
	checar(gs.marcas == 3, "saco: 3 criticos = 3 marcas (%d)" % gs.marcas)
	gs.foco = "punching_bag"
	gs.tick(0.016)
	gs.foco = "kick_bag"
	checar(gs.marcas == 0 and not gs.trunfo_do_foco().ready, "saco: trocar com 3 marcas zera")
	for i in 3:
		gs.clicar()
	gs.frenesi_restante = 5.0
	var esp: float = gs.por_clique() * 12.0 * 7.0
	var tesouro0: float = gs.treino_total if "treino_total" in gs else 0.0
	var rr: Dictionary = gs.clicar()
	checar(bool(rr.get("rodado", false)) and is_equal_approx(float(rr.ganho), esp) and rr.critico, "saco: rodado com frenesi = x12 x7 (%s vs %s)" % [str(rr.get("ganho")), str(esp)])
	checar(gs.marcas == 0, "saco: marcas zeradas depois do rodado")
	# auto-soco com marcas=3 nao dispara rodado
	gs.frenesi_restante = 0.0
	gs.marcas = 3
	var ra: Dictionary = gs.auto_socar()
	checar(not bool(ra.get("rodado", true)) and gs.marcas == 3, "saco: Metronomo nao gasta o rodado")
	# crit sempre: 2 cliques seguidos apos rodado nao tem rodado
	var r1: Dictionary = gs.clicar()
	var r2: Dictionary = gs.clicar()
	checar(bool(r1.rodado) and not bool(r2.rodado) and gs.marcas == 1, "saco: depois do rodado recomeca (marcas=%d)" % gs.marcas)
	# marcas inconsistentes (> max) nao quebram
	gs.marcas = 99
	var r3: Dictionary = gs.clicar()
	checar(bool(r3.rodado) and gs.marcas == 0, "saco: marcas absurdas viram 1 rodado")
	_liberar(gs)

	# 5. aparelho comum / sem arte
	gs = _novo("qa_comum", "", "punching_bag")
	checar(gs.trunfo_do_foco().is_empty() and gs.mult_trunfo(false) == 1.0 and gs.texto_trunfo("punching_bag") == "", "comum: sem selo, sem texto")
	gs.clicar()
	checar(gs.ritmo == 0 and gs.marcas == 0, "comum: clique nao mexe no trunfo")
	checar(gs.texto_trunfo("speed_bag") != "" and gs.texto_trunfo("grappling_dummy") != "" and gs.texto_trunfo("kick_bag") != "", "cartoes: linha do trunfo nos 3 (mesmo sem arte): %s | %s | %s" % [gs.texto_trunfo("speed_bag"), gs.texto_trunfo("grappling_dummy"), gs.texto_trunfo("kick_bag")])
	_liberar(gs)

	# 6. nova carreira zera
	gs = _novo("qa_carr", "boxing", "speed_bag")
	for i in 12:
		gs.clicar()
	gs._zerar_carreira()
	checar(gs.ritmo == 0 and gs.marcas == 0 and gs.pegada_s == 0.0, "carreira nova zera o trunfo")
	_liberar(gs)


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()
