extends "res://tests/test_base.gd"
## Polimento 1, P1c: comprar nó da árvore no meio da campanha vale na hora (só o Legado guardado).
## Casos exatos em tests/data/polimento1c_casos.json. Tudo em pastas de user://test/, nunca o save real.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/polimento1c_casos.json"


func _novo(nome: String) -> Node:
	var gs: Node = GameStateScript.new()
	var pasta := pasta_limpa(nome)
	gs.inicializar(pasta, "res://data/config.json")
	gs.set_meta("pasta", pasta)
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.dados.crit_chance = 0.0
	return gs


func _abrir(pasta: String) -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta, "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	return gs


func _liberar(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func rodar_testes() -> void:
	var doc: Dictionary = JSON.parse_string(ler(CASOS))
	checar_igual(doc.casos.size(), 16, "16 casos no arquivo")
	checar_igual(doc.bloqueios.size(), 6, "6 bloqueios no arquivo")
	for c in doc.casos:
		await _caso(c)
	for b in doc.bloqueios:
		_bloqueio(b)
	_teste_save_carga()
	_teste_save_antigo()
	_teste_legado_em_jogo()


# Leva o estado do jogo novo até o `preparo` do caso.
func _preparar(gs: Node, p: Dictionary) -> void:
	if p.has("arts_unlocked"):
		gs.permanente["arts_unlocked"] = p.arts_unlocked.duplicate()
	if p.get("arte", "") != "":
		gs.escolher_arte(str(p.arte))
	var ativos: Array = p.get("active_nodes", [])
	if p.get("aposentar_antes", false) or p.has("sucessao"):
		# a campanha acaba (ou já recomeçou) com estes nós guardados
		gs.permanente["skill_nodes"] = p.get("skill_nodes", []).duplicate()
		gs.aposentar()
		if p.has("sucessao"):
			gs.receber_discipulo()
	gs.permanente["legacy_total"] = int(p.get("legacy_total", 0))
	gs.permanente["skill_nodes"] = p.get("skill_nodes", []).duplicate()
	if p.get("aposentar_antes", false):
		gs.fim["legacy_total"] = int(gs.permanente.legacy_total)
	gs.nos_ativos_ids = ativos.duplicate()
	gs._arvore._recalcular_bonus()
	gs._academia._atualizar_passiva()
	if p.has("geradores"):
		for g in p.geradores:
			gs.geradores[g] = int(p.geradores[g])
	if p.has("nivel_metronomo"):
		gs.nivel_metronomo = int(p.nivel_metronomo)
	if p.has("caixas"):
		gs.caixas_lista = p.caixas.duplicate(true)
	if p.has("fama"):
		gs.fama = int(p.fama)
	if p.has("cinturao"):
		gs.cinturao = bool(p.cinturao)
	if p.has("fight_day"):
		gs.fight_day = int(p.fight_day)
	if p.get("escada_completa", false):
		gs.indice_escada = gs.lutas.adversarios.size()
		gs.fight_day = -1
	if p.has("foco"):
		gs.definir_foco(str(p.foco))


func _caso(c: Dictionary) -> void:
	var nome: String = c.caso
	var e: Dictionary = c.espera
	var gs := _novo("p1c_" + nome)
	_preparar(gs, c.preparo)
	var id: String = c.get("no", "")
	var clique0: float = gs.por_clique()
	var prod0: float = gs.producao_total()
	var total0: int = int(gs.previa_aposentar().total)
	var sinais := {"metro": 0, "aparelho": "", "aplicado": []}
	gs.metronomo_mudou.connect(func(_n): sinais.metro += 1)
	gs.aparelho_comprado.connect(func(a): sinais.aparelho = a)
	gs.no_aplicado.connect(func(i, ef): sinais.aplicado.append([i, ef]))
	var previa: Dictionary = gs.efeito_se_comprar(id)
	var ok: bool = gs.comprar_no(id)
	checar_igual(ok, bool(e.compra), "%s: compra" % nome)
	if not ok:
		if e.has("legacy_total"):
			checar_igual(int(gs.permanente.legacy_total), int(e.legacy_total), "%s: Legado intacto" % nome)
		_conferir_comuns(gs, nome, e)
		_liberar(gs)
		return
	var ef: Dictionary = gs.ultimo_efeito_no()
	checar_igual(sinais.aplicado.size(), 1, "%s: sinal no_aplicado uma vez" % nome)
	if sinais.aplicado.size() == 1:
		checar(sinais.aplicado[0][0] == id and sinais.aplicado[0][1] == ef, "%s: sinal traz o mesmo efeito" % nome)
	checar_igual(previa.get("now"), ef.now, "%s: prévia = efeito (now)" % nome)
	checar_igual(previa.get("tag_key"), ef.tag_key, "%s: prévia = efeito (tag)" % nome)
	checar_igual(previa.get("line_key"), ef.line_key, "%s: prévia = efeito (linha)" % nome)
	checar_igual(ef.now, bool(e.agora), "%s: agora" % nome)
	checar_igual(ef.tag_key, str(e.tag), "%s: tag" % nome)
	checar_igual(ef.line_key, str(e.linha), "%s: linha" % nome)
	checar(ef.tag != "" and (ef.line != "" or ef.line_key == ""), "%s: textos preenchidos" % nome)
	_conferir_comuns(gs, nome, e)
	if e.has("ativo"):
		checar_igual(id in gs.nos_ativos(), bool(e.ativo), "%s: ativo" % nome)
	if e.has("legacy_total"):
		checar_igual(int(gs.permanente.legacy_total), int(e.legacy_total), "%s: Legado gasto exato" % nome)
	if e.has("por_clique_razao"):
		checar(absf(gs.por_clique() / clique0 - float(e.por_clique_razao)) < 1e-9, "%s: por_clique x%s" % [nome, str(e.por_clique_razao)])
	if e.has("producao_razao"):
		checar(absf(gs.producao_total() / prod0 - float(e.producao_razao)) < 1e-6, "%s: producao x%s" % [nome, str(e.producao_razao)])
	if e.has("next_campaign"):
		var item: Dictionary = gs.arvore_mapa().filter(func(x): return x.id == id)[0]
		checar_igual(item.next_campaign, bool(e.next_campaign), "%s: next_campaign" % nome)
	if e.has("nivel_metronomo"):
		checar_igual(gs.nivel_metronomo, int(e.nivel_metronomo), "%s: nível do Metrônomo" % nome)
	if e.has("sinal_metronomo_mudou"):
		checar_igual(sinais.metro, int(e.sinal_metronomo_mudou), "%s: sinal metronomo_mudou" % nome)
	if e.has("geradores"):
		for g in e.geradores:
			checar_igual(gs.quantidade_gerador(g), int(e.geradores[g]), "%s: %s" % [nome, g])
	if e.has("custo_proximo_vizinho"):
		var gd: Dictionary = gs.dados.geradores.filter(func(x): return x.id == "neighbor_kid")[0]
		checar(absf(gs.custo_gerador("neighbor_kid") - Economia.custo_gerador(gd.base_cost, gd.growth, 5)) < 1.0, "%s: preço do próximo segue a quantidade" % nome)
	if e.has("montado"):
		checar(gs.aparelho_montado(str(e.montado)), "%s: montado" % nome)
	if e.has("montado_nao"):
		checar(not gs.aparelho_montado(str(e.montado_nao)), "%s: não montado" % nome)
	if e.has("tem_caixa"):
		checar_igual(gs.tem_caixa("jump_rope"), bool(e.tem_caixa), "%s: caixa da corda" % nome)
	if e.has("foco"):
		checar_igual(gs.foco, str(e.foco), "%s: foco" % nome)
	if e.has("sinal_aparelho_comprado"):
		checar_igual(sinais.aparelho, str(e.sinal_aparelho_comprado), "%s: sinal aparelho_comprado" % nome)
	if e.has("fight_day"):
		checar_igual(gs.fight_day, int(e.fight_day), "%s: fight_day" % nome)
	if e.has("previa_aposentar_total_antes"):
		checar_igual(total0, int(e.previa_aposentar_total_antes), "%s: Legado da saída antes" % nome)
		checar_igual(int(gs.previa_aposentar().total), int(e.previa_aposentar_total), "%s: Legado da saída depois (+15%%)" % nome)
	if e.has("extra_passiva"):
		checar(absf(float(gs.motor.extra_passiva) - float(e.extra_passiva)) < 1e-9, "%s: extra_passiva do motor" % nome)
	if e.get("ativo_depois_da_nova_carreira", false):
		gs.nova_carreira()
		checar(id in gs.nos_ativos(), "%s: ativo depois da nova carreira" % nome)
	_liberar(gs)


func _conferir_comuns(gs: Node, nome: String, e: Dictionary) -> void:
	if e.has("legado_disponivel"):
		checar_igual(gs.legado_disponivel(), int(e.legado_disponivel), "%s: legado_disponivel" % nome)
	if e.has("legado_em_jogo"):
		checar_igual(gs.legado_em_jogo(), int(e.legado_em_jogo), "%s: legado_em_jogo" % nome)
	if e.has("nos_compraveis"):
		checar_igual(gs.nos_compraveis(), int(e.nos_compraveis), "%s: nos_compraveis" % nome)
	if e.has("mapa_info_legacy"):
		checar_igual(int(gs.arvore_mapa_info().legacy), int(e.mapa_info_legacy), "%s: arvore_mapa_info.legacy" % nome)


func _bloqueio(b: Dictionary) -> void:
	var nome: String = b.caso
	var gs := _novo("p1c_bloq_" + nome)
	gs.permanente["legacy_total"] = 100
	var p: Dictionary = b.preparo
	if p.has("arts_unlocked"):
		gs.permanente["arts_unlocked"] = p.arts_unlocked.duplicate()
	if p.has("luta"):
		gs.luta = p.luta.duplicate()
	if p.has("segundos_campanha"):
		gs.segundos_campanha = gs._alvo_relogio()
	if p.has("caixas"):
		gs.caixas_lista = p.caixas.duplicate(true)
	if p.has("treino_fora"):
		gs.treino_fora = str(p.treino_fora)
	if p.has("ronda_ativa"):
		gs.ronda_ativa = str(p.ronda_ativa)
	var arq: String = str(gs.get_meta("pasta")) + "save.json"
	var md5_antes := FileAccess.get_md5(arq)
	checar(not gs.comprar_no("body_jab"), "bloqueio %s: recusa" % nome)
	checar_igual(int(gs.permanente.legacy_total), 100, "bloqueio %s: Legado intacto" % nome)
	checar(gs.permanente.skill_nodes.is_empty() and gs.nos_ativos().is_empty(), "bloqueio %s: nada comprado nem ativo" % nome)
	checar_igual(FileAccess.get_md5(arq), md5_antes, "bloqueio %s: save não mudou" % nome)
	gs.luta = {}
	gs.treino_fora = ""
	gs.ronda_ativa = ""
	_liberar(gs)


func _teste_save_carga() -> void:
	var pasta := pasta_limpa("p1c_save")
	var gs := _abrir(pasta)
	gs.permanente["legacy_total"] = 20000
	var dia0: int = gs.fight_day
	var clique0: float = gs.por_clique()
	var cadeia := ["body_jab", "gar_tape", "gar_radio", "gar_crew_start", "career_purse", "camp_poster", "camp_sponsor", "camp_diary", "camp_extra_day"]
	var todas := true
	for id in cadeia:
		todas = gs.comprar_no(id) and todas
	checar(todas, "save: compra a cadeia (Jab, Turma de sempre, Um dia a mais...) no meio da campanha")
	var ativos: Array = gs.nos_ativos()
	var clique1: float = gs.por_clique()
	var ger: int = gs.quantidade_gerador("neighbor_kid")
	var dia1: int = gs.fight_day
	var metro: int = gs.nivel_metronomo
	checar_igual(ger, 5, "save: 5 Vizinhos na hora")
	checar_igual(dia1, dia0 + 1, "save: +1 dia na luta marcada")
	checar(clique1 > clique0, "save: clique subiu na hora")
	gs.salvar()
	gs.free()
	var g2 := _abrir(pasta)
	checar_igual(g2.nos_ativos(), ativos, "carga: mesmos nós ativos")
	checar(absf(g2.por_clique() - clique1) < 1e-9, "carga: mesmo por_clique")
	checar_igual(g2.quantidade_gerador("neighbor_kid"), ger, "carga: mesmos geradores")
	checar_igual(g2.fight_day, dia1, "carga: mesmo fight_day")
	checar_igual(g2.nivel_metronomo, metro, "carga: mesmo Metrônomo")
	g2.salvar()
	g2.free()
	var g3 := _abrir(pasta)
	checar(g3.nos_ativos() == ativos and g3.quantidade_gerador("neighbor_kid") == ger and g3.fight_day == dia1, "carga repetida: nada muda (nada é reaplicado)")
	g3.free()


func _teste_save_antigo() -> void:
	var pasta := pasta_limpa("p1c_antigo")
	var gs := _abrir(pasta)
	gs.free()
	var doc := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": {"career": {"active_nodes": ["body_jab"]},
		"permanent": {"legacy_total": 0, "career_number": 2, "skill_nodes": ["body_jab", "gar_tape"], "arts_unlocked": []}, "ending": null}}
	escrever(pasta + "save.json", JSON.stringify(doc))
	var g := _abrir(pasta)
	checar_igual(g.nos_ativos(), ["body_jab"], "save antigo: gar_tape continua fora dos ativos")
	var item: Dictionary = g.arvore_mapa().filter(func(x): return x.id == "gar_tape")[0]
	checar(item.next_campaign and not item.active, "save antigo: next_campaign true")
	var base := _novo("p1c_antigo_base")
	base.permanente["skill_nodes"] = ["body_jab"]
	base.nos_ativos_ids = ["body_jab"]
	base._arvore._recalcular_bonus()
	checar(absf(g.por_clique() - base.por_clique()) < 1e-9, "save antigo: por_clique igual ao de antes do P1c")
	g.aposentar()
	g.nova_carreira()
	checar("gar_tape" in g.nos_ativos(), "save antigo: depois da NOVA CAMPANHA o nó é ativo")
	_liberar(g)
	_liberar(base)


func _teste_legado_em_jogo() -> void:
	var gs := _novo("p1c_pote")
	gs.permanente["legacy_total"] = 0
	gs.fama = 100000
	gs.cinturao = true
	checar(gs.legado_em_jogo() > 0, "pote cheio")
	checar_igual(gs.nos_compraveis(), 0, "Legado em jogo nunca é gastável: 0 nós compráveis")
	checar(not gs.ha_no_compravel(), "Legado em jogo: botão sem brilho")
	checar_igual(int(gs.arvore_mapa_info().legacy), 0, "Legado em jogo: saldo da árvore 0")
	checar(not gs.comprar_no("body_jab") and not gs.comprar_no("career_purse"), "Legado em jogo: nenhuma compra")
	checar(gs.arvore_mapa_info().campaign_live, "campaign_live com a campanha viva")
	_liberar(gs)
