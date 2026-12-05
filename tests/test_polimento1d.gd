extends "res://tests/test_base.gd"
## Polimento 1, P1d: mais coisa para comprar (12 nós, loja, equipe, Metrônomo 6-8, limiar do Apagão).
## Casos exatos em tests/data/polimento1d_casos.json. Tudo em pastas de user://test/, nunca o save real.
## Custos de gerador, aula e material passam por Economia.custo_gerador (3 dígitos significativos, arredonda PARA CIMA):
## o caso exato do simulador vale como piso e o jogo pode passar até 1%.

const GameStateScript := preload("res://scripts/game_state.gd")
const CASOS := "res://tests/data/polimento1d_casos.json"

var casos: Dictionary = {}


func _novo(nome: String) -> Node:
	var gs: Node = GameStateScript.new()
	var pasta := pasta_limpa(nome)
	gs.inicializar(pasta, "res://data/config.json")
	gs.set_meta("pasta", pasta)
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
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


# Põe os nós como ativos da campanha (a foto) e refaz o bônus.
func _nos(gs: Node, ids: Array) -> void:
	gs.nos_ativos_ids = ids.duplicate()
	gs._arvore._recalcular_bonus()


func _perto(a: float, b: float, tol: float = 1e-6) -> bool:
	return absf(a - b) <= tol * maxf(1.0, absf(b))


# Custo do jogo = o do simulador arredondado para cima em 3 dígitos (nunca abaixo, no máximo 1% acima).
func _custo_ok(jogo: float, sim: float) -> bool:
	return jogo >= sim * (1.0 - 1e-9) and jogo <= sim * 1.01 + 1.0


func rodar_testes() -> void:
	casos = JSON.parse_string(ler(CASOS))
	_teste_arvore_dados()
	_teste_metronomo()
	_teste_grito()
	_teste_luva_dourada()
	_teste_trunfo()
	_teste_sparring()
	_teste_reforcos()
	_teste_escolinha()
	_teste_chegada()
	_teste_mutirao()
	_teste_dinheiro_inicial()
	_teste_noite()
	_teste_patrocinio()
	_teste_chefe()
	_teste_save()


# ---------------------------------------------------------------- dados dos nós
func _teste_arvore_dados() -> void:
	var gs := _novo("p1d_dados")
	var esperados := {
		"body_second_wind": ["frenzy_bonus", 3, "body_heavy_hands", 1500], "career_agent": ["sponsor_early", 1, "career_purse_2", 2500],
		"gar_mutirao": ["crew_tier_mult", 2, "gar_shoes", 1200], "camp_bank": ["start_money", 800, "camp_extra_day", 2500],
		"gym_sparring_crew": ["arrival_generator", 5, "gym_partner", 3000], "box_tempo": ["perk_bonus", 0.35, "box_bell", 3000],
		"bjj_mount": ["perk_bonus", 0.25, "bjj_patience", 3000], "mt_spin": ["perk_bonus", 4, "mt_oil", 3000],
		"ctr_metro_6": ["metronome_cap", 6, "ctr_door", 6000], "ctr_metro_7": ["metronome_cap", 7, "ctr_metro_6", 9000],
		"ctr_metro_8": ["metronome_cap", 8, "ctr_metro_7", 13000], "cat_lantern": ["night_money", 2000, "cat_watch", 12000]}
	for id in esperados:
		var n: Dictionary = gs.lutas.no_da_arvore(id)
		var e: Array = esperados[id]
		checar(not n.is_empty(), "nó %s existe" % id)
		if n.is_empty():
			continue
		checar_igual(n.effect_type, e[0], "%s: tipo" % id)
		checar(_perto(float(n.effect_value), float(e[1])), "%s: valor" % id)
		checar_igual(int(n.cost), e[3], "%s: custo" % id)
		var viz: Dictionary = gs.lutas.no_da_arvore(e[2])
		checar(id in viz.neighbors and e[2] in n.neighbors, "%s: aresta nos dois sentidos com %s" % [id, e[2]])
		checar(n.name != "" and n.effect_text != "" and n.icon != "", "%s: nome, texto e ícone" % id)
	checar_igual(gs.lutas.no_da_arvore("gar_mutirao").effect_targets, ["neighbor_kid", "retired_uncle"], "mutirão: alvos")
	checar_igual(gs.lutas.no_da_arvore("gym_sparring_crew").effect_target, "gym_sparring", "fila do sparring: alvo")
	checar_igual(gs.lutas.no_da_arvore("ctr_metro_7").kind, "small", "ctr_metro_7 é small")
	for id in ["box_tempo", "bjj_mount", "mt_spin"]:
		checar(gs.lutas.no_da_arvore(id).requires_art != "", "%s pede a arte" % id)
	# posições não se repetem
	var vistos := {}
	var repetiu := false
	for n in gs.lutas.arvore:
		if n.region == "":
			continue
		var k := "%s,%s" % [n.pos.x, n.pos.y]
		repetiu = repetiu or vistos.has(k)
		vistos[k] = true
	checar(not repetiu, "nenhum nó novo cai em cima de outro")
	for t in ["frenzy_bonus", "sponsor_early", "crew_tier_mult", "start_money", "arrival_generator", "perk_bonus", "metronome_cap", "night_money"]:
		checar(t in FightData.TIPOS_EFEITO, "tipo de efeito %s registrado" % t)
	_liberar(gs)


# ---------------------------------------------------------------- Metrônomo 6-8
func _teste_metronomo() -> void:
	var gs := _novo("p1d_metro")
	var M: Dictionary = casos.metronomo
	for c in M.niveis:
		var d: Dictionary = gs.lutas.metronomo.levels[int(c.nivel) - 1]
		checar(_perto(float(d.interval), float(c.interval)) and _perto(float(d.cost), float(c.custo)), "Metrônomo %d: intervalo e custo" % c.nivel)
		checar(_perto(1.0 / float(d.interval), float(c.socos_s), 1e-5), "Metrônomo %d: socos/s" % c.nivel)
		checar_igual(str(d.min_location) == "center", bool(c.so_no_centro), "Metrônomo %d: só no centro" % c.nivel)
	checar(_perto(gs.lutas.metronomo.levels[7].interval, FightData.METRONOMO_INTERVALO_MIN), "nível 8 = intervalo mínimo permitido")
	for v in M.venda:
		gs.local_id = str(v.local)
		_nos(gs, v.nos)
		var maior := 0
		for d in gs.lutas.metronomo.levels:
			if gs._reforcos.metronomo_a_venda(d):
				maior = maxi(maior, int(d.level))
		checar_igual(maior, int(v.nivel_maximo_a_venda), "Metrônomo à venda em %s com %s" % [v.local, str(v.nos)])
		# o fluxo da loja: comprando um a um, o próximo some no teto
		gs.nivel_metronomo = int(v.nivel_maximo_a_venda) - 1
		checar(not gs.proximo_metronomo().is_empty(), "%s %s: o nível %d está à venda" % [v.local, str(v.nos), v.nivel_maximo_a_venda])
		gs.nivel_metronomo = int(v.nivel_maximo_a_venda)
		checar(gs.proximo_metronomo().is_empty(), "%s %s: depois do teto não há próximo" % [v.local, str(v.nos)])
	# compra de verdade no centro
	gs.local_id = "center"
	_nos(gs, ["ctr_metro_6"])
	gs.nivel_metronomo = 5
	gs.dinheiro = 9999.0
	checar(not gs.comprar_metronomo(), "Metrônomo 6 recusado com $9.999")
	gs.dinheiro = 10000.0
	checar(gs.comprar_metronomo() and gs.nivel_metronomo == 6 and gs.dinheiro == 0.0, "Metrônomo 6 comprado por $10.000")
	checar(gs.proximo_metronomo().is_empty(), "sem o nó 7 o 7 não está à venda")
	checar_igual(gs.metronomo_cap(), 6, "metronomo_cap = 6")
	_nos(gs, [])
	checar_igual(gs.metronomo_cap(), 5, "metronomo_cap padrão = 5")
	_liberar(gs)


# ---------------------------------------------------------------- Grito + Megafone
func _teste_grito() -> void:
	var gs := _novo("p1d_grito")
	var up: Array = gs.lutas.crew_click.upgrades
	checar(up.size() == 1 and up[0].id == "crew_click_2" and _perto(up[0].cost, 10000.0) and _perto(up[0].share, 0.5), "crew_click_2: $10.000, +0,5 s")
	checar_igual(str(up[0].min_location), "center", "Megafone só no centro")
	for c in casos.grito:
		gs.crew_click_comprado = true
		gs.grito_melhorias = int(c.megafones)
		gs.geradores["neighbor_kid"] = 1000
		gs._bonus["crew_click_bonus"] = float(c.crew_click_bonus)
		checar(_perto(gs.producao_total(), float(c.producao_s)), "Grito: equipe %s/s" % c.producao_s)
		checar(_perto(gs.crew_share_efetivo(), float(c.share)), "Grito: share %s (nó %s, megafones %s)" % [c.share, c.crew_click_bonus, c.megafones])
		checar(_perto(gs.bonus_crew_click(), float(c.grito_por_clique)), "Grito: %s por clique" % c.grito_por_clique)
	# compra
	gs.grito_melhorias = 0
	gs.local_id = "gym"
	gs.dinheiro = 50000.0
	checar(gs.grito_melhoria_proxima().is_empty() and not gs.comprar_grito_melhoria(), "Megafone não se vende na academia")
	gs.local_id = "center"
	gs.crew_click_comprado = false
	checar(gs.grito_melhoria_proxima().is_empty(), "Megafone não se vende sem o Grito")
	gs.crew_click_comprado = true
	checar(gs.comprar_grito_melhoria() and gs.grito_melhorias == 1 and gs.dinheiro == 40000.0, "Megafone comprado no centro")
	checar(gs.grito_melhoria_proxima().is_empty() and not gs.comprar_grito_melhoria(), "só um Megafone")
	_liberar(gs)


# ---------------------------------------------------------------- Luva Dourada
func _teste_luva_dourada() -> void:
	var gs := _novo("p1d_luva")
	for c in casos.luva_dourada:
		_nos(gs, ["body_second_wind"] if int(c.frenzy_bonus) > 0 else [])
		checar(_perto(gs.duracao_frenesi(), float(c.frenzy_seconds)), "FRENESI dura %s s com bônus %s" % [c.frenzy_seconds, c.frenzy_bonus])
		checar(_perto(gs.dados.golden_wait_min, float(c.wait_min)) and _perto(gs.dados.golden_wait_max, float(c.wait_max)), "espera da luva não muda")
		gs.frenesi_restante = 0.0
		gs.evento_dourado_tipo = "frenzy"
		gs.evento_dourado_restante = 5.0
		checar(gs.pegar_evento_dourado() and _perto(gs.frenesi_restante, float(c.frenzy_seconds)), "pegar a luva liga %s s" % c.frenzy_seconds)
	_liberar(gs)


# ---------------------------------------------------------------- trunfos com perk_bonus
func _arte(gs: Node, arte: String, aparelho: String, nos: Array) -> void:
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.arte_id = arte
	if not (aparelho in gs.aparelhos_montados_ids):
		gs.aparelhos_montados_ids.append(aparelho)
	gs.foco = aparelho
	gs._trunfo_zerar()
	_nos(gs, nos)


func _teste_trunfo() -> void:
	var gs := _novo("p1d_trunfo")
	gs.dados.crit_chance = TrainingData.carregar().crit_chance  # o padrão do jogo (o _novo zera para ser determinístico)
	for c in casos.trunfo.ritmo:
		_arte(gs, "boxing", "speed_bag", ["box_tempo"] if c.no else [])
		gs.ritmo = int(c.nivel)
		checar(_perto(gs.mult_trunfo(false), float(c.mult)), "ritmo nível %s com nó %s = x%s" % [c.nivel, c.no, c.mult])
	for c in casos.trunfo.pegada:
		_arte(gs, "bjj", "grappling_dummy", ["bjj_mount"] if c.no else [])
		gs.pegada_s = float(c.segundos)
		checar(_perto(gs.mult_trunfo(false), float(c.mult)), "pegada %s s com nó %s = x%s" % [c.segundos, c.no, c.mult])
	for c in casos.trunfo.rodado:
		_arte(gs, "muay_thai", "kick_bag", ["mt_spin"] if c.no else [])
		gs._estilo["muay_thai"] = float(c.estilo)
		var spin: float = float(gs._aparelhos._perk("kick_bag").spin_mult) + gs._reforcos.perk_extra("kick_bag")
		checar(_perto(spin, float(c.spin_mult)), "chute rodado x%s com nó %s" % [c.spin_mult, c.no])
		var cc: Dictionary = gs.bonus_arte_critico()
		checar(_perto(float(cc.chance), float(c.crit_chance)) and _perto(float(cc.mult), float(c.crit_mult)), "crítico do clique (estilo %s) não muda" % c.estilo)
	# o nó de uma arte não vale em outra
	_arte(gs, "boxing", "speed_bag", ["bjj_mount", "mt_spin"])
	gs.ritmo = 10
	checar(_perto(gs.mult_trunfo(false), 1.5), "nós de outra arte não mexem na pera")
	# o rodado de verdade usa o spin novo
	_arte(gs, "muay_thai", "kick_bag", ["mt_spin"])
	gs.marcas = 3
	gs.tempo_jogo = 0.0
	checar(gs._aparelhos.rodado_pronto(), "marcas cheias: rodado pronto")
	var antes: float = gs.por_clique()
	var r: Dictionary = gs.clicar()
	checar(r.get("rodado", false) and _perto(float(r.ganho), antes * 16.0 * gs.mult_frenesi()), "o clique rodado rende x16")
	_liberar(gs)


# ---------------------------------------------------------------- Parceiro de sparring
func _teste_sparring() -> void:
	var gs := _novo("p1d_sparring")
	var S: Dictionary = casos.sparring
	var d: Dictionary = gs.dados.gerador("gym_sparring")
	checar(not d.is_empty() and _perto(float(d.production), float(S.producao)), "gym_sparring produz 40/s")
	checar(_perto(float(d.growth), 1.25) and _perto(float(d.base_cost), 100000.0), "gym_sparring: $100.000, x1,25")
	for l in ["garage", "gym", "center"]:
		gs.local_id = l
		var tem: bool = false
		for g in gs.geradores_do_local():
			tem = tem or g.id == "gym_sparring"
		checar_igual(tem, bool(S.a_venda[l]), "Parceiro aparece na lista de %s: %s" % [l, S.a_venda[l]])
		gs.treino = 1.0e12
		checar_igual(gs.pode_comprar_gerador("gym_sparring"), bool(S.a_venda[l]), "Parceiro comprável em %s: %s" % [l, S.a_venda[l]])
		gs.geradores["gym_sparring"] = 3
		checar_igual(gs.producao_gerador("gym_sparring") > 0.0, bool(S.a_venda[l]), "Parceiro produz em %s: %s" % [l, S.a_venda[l]])
	gs.local_id = "gym"
	for c in S.custos:
		gs.geradores["gym_sparring"] = int(c.tem)
		checar(_custo_ok(gs.custo_gerador("gym_sparring"), float(c.custo)), "Parceiro nº %d custa ~%s" % [int(c.tem) + 1, str(c.custo)])
	gs.geradores["gym_sparring"] = 0
	gs.treino = 100000.0
	var p0: float = gs.producao_total()
	checar(gs.comprar_gerador("gym_sparring") and gs.quantidade_gerador("gym_sparring") == 1 and gs.treino == 0.0, "comprou o 1º Parceiro por 100.000 de Treino")
	checar(_perto(gs.producao_total() - p0, 40.0 * gs._loja._fator_equipe()), "o Parceiro soma 40/s (x o fator da equipe)")
	_liberar(gs)


# ---------------------------------------------------------------- reforços
func _teste_reforcos() -> void:
	var gs := _novo("p1d_reforcos")
	for c in casos.reforcos:
		var r: Dictionary = gs.dados.reforco(c.id)
		checar(not r.is_empty() and r.generator == c.gerador and int(r.need) == int(c.precisa) and _perto(float(r.cost), float(c.custo)) and _perto(float(r.mult), float(c.mult)),
			"reforço %s bate com o caso" % c.id)
		checar(r.name != "" and r.effect_text != "", "reforço %s tem texto" % c.id)
	# Vizinho e Tio
	gs.local_id = "gym"
	for par in [["crew_up_neighbor", "neighbor_kid"], ["crew_up_uncle", "retired_uncle"]]:
		var id: String = par[0]
		var g: String = par[1]
		var r: Dictionary = gs.dados.reforco(id)
		gs.geradores[g] = int(r.need) - 1
		gs.treino = float(r.cost)
		var linha: Dictionary = gs.reforcos_do_gerador(g).filter(func(x): return x.id == id)[0]
		checar(not linha.shown and not linha.can_buy and not gs.comprar_reforco(id), "%s: escondido com %d" % [id, int(r.need) - 1])
		gs.geradores[g] = int(r.need)
		linha = gs.reforcos_do_gerador(g).filter(func(x): return x.id == id)[0]
		checar(linha.shown and linha.can_buy, "%s: aparece com %d" % [id, int(r.need)])
		gs.treino = float(r.cost) - 1.0
		checar(not gs.comprar_reforco(id), "%s: falta Treino" % id)
		gs.treino = float(r.cost)
		var p0: float = gs.producao_gerador(g)
		var sinais := []
		gs.reforco_comprado.connect(func(x): sinais.append(x))
		checar(gs.comprar_reforco(id) and gs.treino == 0.0 and sinais == [id], "%s comprado" % id)
		checar(_perto(gs.producao_gerador(g), p0 * 2.0), "%s: o gerador rende x2" % id)
		checar(not gs.comprar_reforco(id) and gs.reforcos_do_gerador(g)[0].owned, "%s: compra única" % id)
	# Alunos: x2 e x4
	gs.local_id = "center"
	gs.geradores["center_students"] = 20
	var p1: float = gs.producao_gerador("center_students")
	checar(p1 > 0.0, "Alunos produzem no centro")
	gs.treino = 1.0e12
	checar(gs.comprar_reforco("crew_up_students"), "Turma da manhã")
	checar(_perto(gs.producao_gerador("center_students"), p1 * 2.0), "Alunos x2")
	checar(gs.comprar_reforco("crew_up_students_2"), "Turma da noite")
	checar(_perto(gs.producao_gerador("center_students"), p1 * 4.0), "Alunos x4 com os dois")
	var linhas: Array = gs.reforcos_do_gerador("center_students")
	checar(linhas.size() == 2 and linhas[0].owned and linhas[1].owned, "os dois reforços dos Alunos comprados")
	# a 2ª só com 20
	var gs2 := _novo("p1d_reforcos2")
	gs2.local_id = "center"
	gs2.geradores["center_students"] = 19
	gs2.treino = 1.0e12
	checar(not gs2.comprar_reforco("crew_up_students_2") and gs2.comprar_reforco("crew_up_students"), "Turma da noite só com 20 Alunos; a da manhã com 10")
	_liberar(gs2)
	# zera na campanha seguinte
	gs.permanente["skill_nodes"] = []
	gs.aposentar()
	gs.nova_carreira()
	checar(gs.reforcos_comprados.is_empty() and gs.aulas_escolinha == 0 and gs.material_escolinha == 0, "os reforços são da campanha")
	_liberar(gs)


# ---------------------------------------------------------------- escolinha
func _teste_escolinha() -> void:
	var gs := _novo("p1d_escola")
	var E: Dictionary = casos.escolinha
	var Mt: Dictionary = casos.material
	var cls: Dictionary = gs.lutas.school_class
	var gear: Dictionary = gs.lutas.school_gear
	checar(_perto(cls.base_cost, 500000.0) and _perto(cls.growth, 1.15) and cls.legacy == int(E.legado_por_aula), "Aula: 500.000 x1,15^n, +15 Legado")
	checar(_perto(gear.base_cost, 2000.0) and _perto(gear.growth, 1.5) and gear.legacy == int(Mt.legado_por_unidade), "Material: $2.000 x1,5^n, +25 Legado")
	for l in ["garage", "gym", "center"]:
		gs.local_id = l
		checar_igual(not gs.aula_info().is_empty(), bool(E.a_venda[l]), "Aula à venda em %s: %s" % [l, E.a_venda[l]])
		checar_igual(not gs.material_info().is_empty(), bool(Mt.a_venda[l]), "Material à venda em %s: %s" % [l, Mt.a_venda[l]])
	gs.local_id = "gym"
	for c in E.aulas:
		gs.aulas_escolinha = int(c.ja_deu)
		var i: Dictionary = gs.aula_info()
		checar(_custo_ok(float(i.cost), float(c.custo_da_proxima)), "aula depois de %d custa ~%s" % [c.ja_deu, str(c.custo_da_proxima)])
		checar_igual(int(i.legacy_total), int(c.legado_no_pote), "aulas %d: Legado no pote" % c.ja_deu)
		checar_igual(gs.legado_da_escolinha(), int(c.legado_no_pote), "legado_da_escolinha com %d aulas" % c.ja_deu)
	gs.aulas_escolinha = 0
	for c in Mt.compras:
		gs.material_escolinha = int(c.ja_comprou)
		var i: Dictionary = gs.material_info()
		checar(_custo_ok(float(i.cost), float(c.custo_da_proxima)), "material depois de %d custa ~%s" % [c.ja_comprou, str(c.custo_da_proxima)])
		checar_igual(gs.legado_da_escolinha(), int(c.legado_no_pote), "legado_da_escolinha com %d materiais" % c.ja_comprou)
	# pote: fama x2 + cinturão + 15 x aulas + 25 x material (o legacy_bonus vem depois, por cima)
	for ex in [E.pote_exemplo, Mt.pote_exemplo]:
		var g2 := _novo("p1d_pote")
		g2.local_id = "gym"
		g2.fama = int(ex.fama)
		g2.cinturao = bool(ex.cinturao)
		g2.aulas_escolinha = int(ex.aulas)
		g2.material_escolinha = int(ex.get("material", 0))
		checar_igual(g2.legado_em_jogo(), int(ex.pote), "pote %d (fama %d, aulas %d, material %d)" % [ex.pote, ex.fama, ex.aulas, int(ex.get("material", 0))])
		checar_igual(int(g2.previa_aposentar().pote), int(ex.pote), "a prévia de aposentar usa o mesmo pote")
		_liberar(g2)
	# comprar e dar aula
	gs.aulas_escolinha = 0
	gs.material_escolinha = 0
	gs.treino = 499999.0
	checar(not gs.dar_aula(), "aula recusada com 499.999")
	gs.treino = 500000.0
	var sinais := [0]
	gs.escolinha_mudou.connect(func(): sinais[0] += 1)
	checar(gs.dar_aula() and gs.aulas_escolinha == 1 and gs.treino == 0.0 and sinais[0] == 1, "aula dada: 500.000 de Treino")
	gs.dinheiro = 1999.0
	checar(not gs.comprar_material(), "material recusado com $1.999")
	gs.dinheiro = 2000.0
	checar(gs.comprar_material() and gs.material_escolinha == 1 and gs.dinheiro == 0.0 and sinais[0] == 2, "material comprado: $2.000")
	gs.local_id = "garage"
	gs.treino = 1.0e12
	gs.dinheiro = 1.0e9
	checar(not gs.dar_aula() and not gs.comprar_material(), "na garagem não se vende escolinha")
	_liberar(gs)


# ---------------------------------------------------------------- chegada na academia
func _teste_chegada() -> void:
	for c in casos.chegada_academia:
		var gs := _novo("p1d_chegada")
		gs.local_id = "gym"
		_nos(gs, ["gym_sparring_crew"] if c.no else [])
		gs.geradores["gym_sparring"] = int(c.tem_antes)
		gs._reforcos.aplicar_chegada()
		checar_igual(gs.quantidade_gerador("gym_sparring"), int(c.tem_depois), "chegada: nó %s, tinha %d, fica com %d" % [c.no, c.tem_antes, c.tem_depois])
		_liberar(gs)
	# na garagem o nó espera; comprando o nó na academia vale na hora
	var g := _novo("p1d_chegada2")
	g.permanente["skill_nodes"] = ["gym_partner"]
	g.permanente["legacy_total"] = 10000
	g.permanente["arts_unlocked"] = ["boxing"]
	g.arte_id = "boxing"  # arte já escolhida (senão a janela de escolha trava a árvore)
	checar(g.efeito_se_comprar("gym_sparring_crew").line_key == "tree_line_outside_garage", "na garagem o selo diz VALE FORA DA GARAGEM")
	g.local_id = "gym"
	var prev: Dictionary = g.efeito_se_comprar("gym_sparring_crew")
	checar(prev.now, "na academia a prévia diz VALE AGORA")
	var sinal := [0]
	g.gerador_mudou.connect(func(id, q): if id == "gym_sparring": sinal[0] = q)
	checar(g.comprar_no("gym_sparring_crew") and g.quantidade_gerador("gym_sparring") == 5 and sinal[0] == 5, "comprar o nó na academia dá 5 Parceiros na hora")
	checar(g.ultimo_efeito_no().now, "o efeito do nó vale agora")
	_liberar(g)
	# a mudança de verdade (MUDAR) usa o mesmo gancho: o código chama aplicar_chegada ao trocar o local
	var m := _novo("p1d_chegada3")
	_nos(m, ["gym_sparring_crew"])
	checar_igual(m.quantidade_gerador("gym_sparring"), 0, "na garagem o Parceiro não vem")
	m.local_id = "gym"
	m._reforcos.aplicar_chegada(false)
	checar_igual(m.quantidade_gerador("gym_sparring"), 5, "ao chegar na academia vêm 5")
	_liberar(m)


# ---------------------------------------------------------------- mutirão
func _teste_mutirao() -> void:
	var gs := _novo("p1d_mutirao")
	var M: Dictionary = casos.mutirao
	var ex: Dictionary = M.exemplo
	gs.geradores["neighbor_kid"] = int(ex.vizinhos)
	gs.geradores["retired_uncle"] = int(ex.tios)
	var f: float = gs._loja._fator_equipe()
	checar(_perto(gs.producao_total() / f, float(ex.producao_antes)), "antes do mutirão: %s/s" % ex.producao_antes)
	_nos(gs, ["gar_mutirao"])
	checar(_perto(gs.producao_total() / f, float(ex.producao_depois)), "com o mutirão: %s/s" % ex.producao_depois)
	gs.geradores["gym_sparring"] = 2
	gs.local_id = "gym"
	var com: float = gs.producao_gerador("gym_sparring")
	checar(_perto(com, 80.0 * gs._loja._fator_equipe()), "o mutirão não mexe no Parceiro")
	_liberar(gs)


# ---------------------------------------------------------------- dinheiro do começo
func _teste_dinheiro_inicial() -> void:
	var gs := _novo("p1d_inicio")
	gs.permanente["skill_nodes"] = ["camp_bank"]
	gs.aposentar()
	gs.nova_carreira()
	checar(gs.dinheiro == float(casos.inicio.start_money) and gs.dinheiro_inicial_dado, "campanha nova com Vaquinha: $800")
	gs.dinheiro = 100.0
	gs.permanente["skill_nodes"] = ["camp_bank"]
	gs.aposentar()
	gs.nova_carreira()
	checar(gs.dinheiro == 800.0, "na campanha seguinte são $800 de novo (não soma)")
	_liberar(gs)
	# sem o nó
	var g0 := _novo("p1d_inicio0")
	g0.aposentar()
	g0.nova_carreira()
	checar(g0.dinheiro == 0.0 and not g0.dinheiro_inicial_dado, "sem o nó: $0")
	# comprar com a campanha viva: dá uma vez
	g0.permanente["skill_nodes"] = ["camp_extra_day"]
	g0.permanente["legacy_total"] = 5000
	checar(g0.efeito_se_comprar("camp_bank").now, "a prévia diz VALE AGORA")
	checar(g0.comprar_no("camp_bank") and g0.dinheiro == 800.0 and g0.dinheiro_inicial_dado, "comprar a Vaquinha no meio da campanha dá $800")
	var g1 := _novo("p1d_inicio1")
	g1.dinheiro_inicial_dado = true
	g1.dinheiro = 5.0
	_nos(g1, ["camp_bank"])
	checar(g1._reforcos.completar_dinheiro_inicial() == 0.0 and g1.dinheiro == 5.0, "já recebeu: nunca duas vezes")
	_liberar(g1)
	_liberar(g0)


# ---------------------------------------------------------------- dinheiro da noite
func _teste_noite() -> void:
	var gs := _novo("p1d_noite")
	checar(gs._reforcos.pagar_noite() == 0.0 and gs.dinheiro == 0.0, "sem a lanterna a noite não paga")
	_nos(gs, ["cat_lantern"])
	var ganho0: float = gs.dinheiro_ganho
	checar(gs._reforcos.pagar_noite() == float(casos.noite.night_money) and gs.dinheiro == 2000.0, "a noite paga $2.000")
	checar(gs.dinheiro_ganho == ganho0 + 2000.0, "o dinheiro da noite conta no total ganho")
	_liberar(gs)


# ---------------------------------------------------------------- patrocínio cedo
func _teste_patrocinio() -> void:
	for c in casos.patrocinio:
		var gs := _novo("p1d_patro")
		gs.permanente["regional_belts"] = int(c.cinturoes_regionais)
		gs.permanente["career_number"] = 5
		_nos(gs, ["career_agent"] if c.no else [])
		gs.fama = int(c.fama)
		gs._centro.avaliar_oferta()
		checar_igual(gs.patrocinio_estado == "offered", bool(c.oferta), "patrocínio: nó %s, %d cinturões, fama %d: oferta %s" % [c.no, c.cinturoes_regionais, c.fama, c.oferta])
		_liberar(gs)


# ---------------------------------------------------------------- limiar do Apagão
func _teste_chefe() -> void:
	var cfg: Dictionary = casos.chefe
	var gs0 := _novo("p1d_chefe_cfg")
	var rq: Dictionary = gs0._beco._chefe().requires
	checar_igual(rq.legend_level, int(cfg.requires.legend_level), "chefe: lenda nível 5")
	checar_igual(rq.regional_belts_min, int(cfg.requires.regional_belts_min), "chefe: 1 cinturão")
	checar_igual(rq.legend_min, int(cfg.requires.legend_min), "chefe: legend_min 110")
	_liberar(gs0)
	for ex in cfg.exemplos:
		var gs := _novo("p1d_chefe")
		gs.permanente["regional_belts"] = int(ex.cinturoes)
		var lenda: int = int(ex.lenda)
		var alley := {}
		for i in ["tire", "bike", "gate"]:
			alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": false}
		gs.permanente["black_cat"] = {"legend": lenda, "rounds": 9, "scares": 5, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley}
		var falta: String = gs.chefe_falta()
		checar_igual(falta == "", bool(ex.abre), "Apagão com %d cinturões e lenda %d: abre %s (falta '%s')" % [ex.cinturoes, lenda, ex.abre, falta])
		if not bool(ex.abre):
			checar(falta == "legend_min" and gs.chefe_falta_texto() == "PRECISA DE 110 DE LENDA", "falta só a lenda: texto 'PRECISA DE 110 DE LENDA'")
		_liberar(gs)
	# a ordem: nível da lenda, bandidos, cinturão, e por último o número da lenda
	var g := _novo("p1d_chefe_ordem")
	g.permanente["regional_belts"] = 0
	g.permanente["black_cat"] = {"legend": 64, "rounds": 9, "scares": 5, "shown_level": 5, "open_campaign": 3}
	checar_igual(g.chefe_falta(), "bandits", "sem bandidos, falta 'bandits' antes do número da lenda")
	_liberar(g)


# ---------------------------------------------------------------- save
func _teste_save() -> void:
	var pasta := pasta_limpa("p1d_save")
	var gs := _abrir(pasta)
	gs.crew_click_comprado = true
	gs.reforcos_comprados = ["crew_up_neighbor", "crew_up_students"]
	gs.aulas_escolinha = 4
	gs.material_escolinha = 7
	gs.grito_melhorias = 1
	gs.dinheiro_inicial_dado = true
	gs.salvar()
	gs.free()
	var g2 := _abrir(pasta)
	checar_igual(g2.reforcos_comprados, ["crew_up_neighbor", "crew_up_students"], "save: reforços voltam")
	checar(g2.aulas_escolinha == 4 and g2.material_escolinha == 7 and g2.grito_melhorias == 1 and g2.dinheiro_inicial_dado, "save: aulas, material, Megafone e dinheiro inicial voltam")
	var doc: Dictionary = g2.para_save()
	checar_igual(int(JSON.parse_string(ler(pasta + "save.json")).version), SaveStore.VERSAO_ATUAL, "o save continua na versão atual")
	checar(doc.career.has("crew_upgrades") and doc.career.has("school_classes") and doc.career.has("school_gear") and doc.career.has("crew_click_upgrades") and doc.career.has("start_money_given"), "para_save traz os 5 campos")
	g2.free()
	# save antigo (sem os campos): tudo zerado
	var antigo := pasta_limpa("p1d_save_antigo")
	var g0 := _abrir(antigo)
	g0.free()
	var d := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": {"career": {"money": 10.0}, "permanent": {"legacy_total": 0, "career_number": 2, "skill_nodes": [], "arts_unlocked": []}, "ending": null}}
	escrever(antigo + "save.json", JSON.stringify(d))
	var g3 := _abrir(antigo)
	checar(g3.reforcos_comprados.is_empty() and g3.aulas_escolinha == 0 and g3.material_escolinha == 0 and g3.grito_melhorias == 0 and not g3.dinheiro_inicial_dado, "save antigo: tudo zerado")
	checar(g3.dinheiro == 10.0, "save antigo: o resto abre normal")
	g3.free()
	# B3 do Polimento 1: Metrônomo 8 num save da garagem sem nós volta ao que a loja venderia (5)
	var metro := pasta_limpa("p1d_save_metro")
	var gm := _abrir(metro)
	gm.free()
	var dm := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": {"career": {"money": 10.0, "metronome_level": 8, "location": "garage"},
		"permanent": {"legacy_total": 0, "career_number": 2, "skill_nodes": [], "arts_unlocked": []}, "ending": null}}
	escrever(metro + "save.json", JSON.stringify(dm))
	var gm2 := _abrir(metro)
	checar(gm2.nivel_metronomo <= 5 and gm2.nivel_metronomo <= gm2.metronomo_cap(), "B3: Metrônomo 8 na garagem sem nós volta a no máximo 5 (veio %d)" % gm2.nivel_metronomo)
	gm2.free()
	# B3: caminhos LEGÍTIMOS nunca perdem o Metrônomo comprado (centro e complexo, recarregar, sem lista de nós ativos no save)
	var pastas_legit := {}
	for caso in [["center", 8, ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]], ["elite", 8, ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]],
			["center", 6, ["ctr_metro_6"]], ["gym", 5, []], ["garage", 5, []]]:
		var pl := pasta_limpa("p1d_metro_legit_%s_%d" % [caso[0], caso[1]])
		pastas_legit["%s_%d" % [caso[0], caso[1]]] = pl
		var gl := _abrir(pl)
		gl.permanente["regional_belts"] = 1
		gl.permanente["national_belts"] = 1
		gl.permanente["center_reached"] = true
		gl.permanente["skill_nodes"] = caso[2].duplicate()
		gl.indice_escada = gl.lutas.adversarios.size()  # escada completa: centro e complexo existem de verdade
		gl.cinturao = true
		gl.local_id = str(caso[0])
		_nos(gl, caso[2])
		gl.nivel_metronomo = int(caso[1])
		gl.salvar()
		gl.free()
		var gl2 := _abrir(pl)
		checar_igual(gl2.nivel_metronomo, int(caso[1]), "B3 legítimo: Metrônomo %d em %s volta igual (local %s)" % [caso[1], caso[0], gl2.local_id])
		gl2.salvar()
		gl2.free()
		var gl3 := _abrir(pl)  # recarregar de novo (segunda vez) também não perde
		checar_igual(gl3.nivel_metronomo, int(caso[1]), "B3 legítimo: e na 2ª recarga (%s)" % caso[0])
		gl3.free()
	# save de antes dos nós ativos (sem a lista `active_nodes`): vale o que a linhagem comprou
	var pa: String = pastas_legit["center_8"] if pastas_legit.has("center_8") else ""
	var doc_a: Dictionary = JSON.parse_string(ler(pa + "save.json"))
	doc_a.state.career.erase("active_nodes")
	escrever(pa + "save.json", JSON.stringify(doc_a))
	var ga2 := _abrir(pa)
	checar_igual(ga2.nivel_metronomo, 8, "B3 legítimo: save sem active_nodes mantém o Metrônomo 8 da linhagem")
	ga2.free()
	# save sujo: ids desconhecidos, repetidos, números ruins, Megafone sem Grito
	var sujo := pasta_limpa("p1d_save_sujo")
	var g4 := _abrir(sujo)
	g4.free()
	var d2 := {"version": SaveStore.VERSAO_ATUAL, "saved_at_unix": 1730000000, "state": {"career": {"money": 10.0,
		"crew_upgrades": ["nao_existe", "crew_up_uncle", "crew_up_uncle", 7], "school_classes": -3, "school_gear": "x", "crew_click_upgrades": 1, "start_money_given": "sim"},
		"permanent": {"legacy_total": 0, "career_number": 2, "skill_nodes": [], "arts_unlocked": []}, "ending": null}}
	escrever(sujo + "save.json", JSON.stringify(d2))
	var g5 := _abrir(sujo)
	checar_igual(g5.reforcos_comprados, ["crew_up_uncle"], "save sujo: só o id conhecido, sem repetição")
	checar(g5.aulas_escolinha == 0 and g5.material_escolinha == 0, "save sujo: números ruins viram 0")
	checar(g5.grito_melhorias == 0 and not g5.dinheiro_inicial_dado, "save sujo: Megafone sem o Grito e flag que não é bool viram padrão")
	g5.free()
