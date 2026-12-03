extends RefCounted
## Polimento 1 P1d: mais coisa para comprar. Reforços de equipe, Escolinha (aula e material), Megafone (melhoria do Grito),
## Metrônomo 6-8 (teto e local), dinheiro inicial, chegada com Parceiros e dinheiro da noite da Ronda.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.
## Dados: shop.json (school_gear, school_class, crew_click.upgrades, metronome.levels[].min_location), generators.json
## (gym_sparring, crew_upgrades), nós da árvore (tipos novos de FightData.TIPOS_EFEITO). Design: docs/fases/polimento1-p1d-design.md.

const METRONOMO_PADRAO := 5  # níveis do Metrônomo vendidos sem nó (a loja de sempre)

var gs: EstadoJogo  # o GameState (autoload)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- local (garagem < academia < centro)
## Posição do local na lista de locais (garagem 0, academia 1, centro 2). Desconhecido = -1.
func posto_do_local(id: String) -> int:
	for i in gs.academia.locais.size():
		if str(gs.academia.locais[i].id) == id:
			return i
	return -1


## O local atual é `minimo` ou depois dele? "" = qualquer local; local mínimo desconhecido = nunca.
func local_alcanca(minimo: String) -> bool:
	if minimo == "":
		return true
	var m := posto_do_local(minimo)
	return m >= 0 and posto_do_local(gs.local_id) >= m


# ---------------------------------------------------------------- Metrônomo 6-8
## Nível máximo do Metrônomo à venda no centro (padrão 5; os nós ctr_metro_6/7/8 sobem). Nunca passa do número de níveis.
func metronomo_cap() -> int:
	return clampi(maxi(METRONOMO_PADRAO, int(gs._arvore._b("metronome_cap"))), 1, maxi(1, gs._loja.metronomo_niveis()))


## O nível está à venda agora? (local mínimo cumprido e, acima do 5, o nó que libera.)
func metronomo_a_venda(nivel_def: Dictionary) -> bool:
	if nivel_def.is_empty() or not local_alcanca(str(nivel_def.get("min_location", ""))):
		return false
	var n := int(nivel_def.get("level", 0))
	return n <= METRONOMO_PADRAO or n <= metronomo_cap()


# ---------------------------------------------------------------- Grito: Megafone
## Soma dos segundos de equipe das melhorias do Grito já compradas.
func grito_extra() -> float:
	var total := 0.0
	var lista: Array = gs.lutas.crew_click.get("upgrades", [])
	for i in mini(gs.grito_melhorias, lista.size()):
		total += float(lista[i].share)
	return total


## Próxima melhoria do Grito à venda ({} sem o Grito, fora do local certo ou já com todas).
func grito_melhoria_proxima() -> Dictionary:
	var lista: Array = gs.lutas.crew_click.get("upgrades", [])
	if not gs.crew_click_comprado or gs.grito_melhorias >= lista.size():
		return {}
	var m: Dictionary = lista[gs.grito_melhorias]
	return m if local_alcanca(str(m.min_location)) else {}


func pode_comprar_grito_melhoria() -> bool:
	var m := grito_melhoria_proxima()
	return not m.is_empty() and gs.loja_estado(float(m.cost)) == "ok"


func comprar_grito_melhoria() -> bool:
	if gs.acoes_bloqueadas() or not pode_comprar_grito_melhoria():
		return false
	gs._gastar_dinheiro(float(grito_melhoria_proxima().cost))
	gs.grito_melhorias += 1
	gs.crew_click_mudou.emit(true)
	gs.economia_mudou.emit()
	return true


# ---------------------------------------------------------------- Escolinha: material (em $) e aula (em Treino)
func _bloco(tipo: String) -> Dictionary:
	return gs.lutas.school_gear if tipo == "gear" else gs.lutas.school_class


func _quantos(tipo: String) -> int:
	return gs.material_escolinha if tipo == "gear" else gs.aulas_escolinha


## Custo da próxima unidade: base x crescimento^n (3 dígitos significativos, como os geradores). INF se o bloco não existe.
func _custo(tipo: String) -> float:
	var b := _bloco(tipo)
	return Economia.custo_gerador(float(b.base_cost), float(b.growth), _quantos(tipo)) if not b.is_empty() else INF


## Legado que a escolinha soma ao pote do fim da campanha: aulas x legado da aula + material x legado do material.
func legado_da_escolinha() -> int:
	var total := 0
	if not gs.lutas.school_class.is_empty():
		total += gs.aulas_escolinha * int(gs.lutas.school_class.legacy)
	if not gs.lutas.school_gear.is_empty():
		total += gs.material_escolinha * int(gs.lutas.school_gear.legacy)
	return total


# Cartão de um dos dois itens: {} se o bloco não existe ou o local ainda não vende.
func _info(tipo: String) -> Dictionary:
	var b := _bloco(tipo)
	if b.is_empty() or not local_alcanca(str(b.min_location)):
		return {}
	var custo := _custo(tipo)
	var n := _quantos(tipo)
	var estado := "ok"
	if tipo == "gear":
		estado = gs.loja_estado(custo)
	elif not Economia.pode_pagar(gs.treino, custo):
		estado = "money"
	return {"id": b.id, "name": b.name, "description": b.description, "effect_text": b.effect_text, "icon": b.icon,
		"appears_as": b.appears_as, "cost": custo, "count": n, "legacy_each": int(b.legacy), "legacy_total": n * int(b.legacy),
		"state": estado, "can_buy": estado == "ok" and not gs.acoes_bloqueadas(), "currency": "money" if tipo == "gear" else "training"}


## Material da escolinha (loja em $): {id, name, description, effect_text, icon, cost, count, legacy_each, legacy_total, state, can_buy, currency}.
func material_info() -> Dictionary:
	return _info("gear")


func comprar_material() -> bool:
	var i := _info("gear")
	if gs.acoes_bloqueadas() or i.is_empty() or i.state != "ok":
		return false
	gs._gastar_dinheiro(float(i.cost))
	gs.material_escolinha += 1
	gs.escolinha_mudou.emit()
	gs.economia_mudou.emit()
	return true


## Aula na escolinha (em Treino): mesmas chaves do material, `currency` "training".
func aula_info() -> Dictionary:
	return _info("class")


func dar_aula() -> bool:
	var i := _info("class")
	if gs.acoes_bloqueadas() or i.is_empty() or i.state != "ok":
		return false
	gs._gastar(float(i.cost))
	gs.aulas_escolinha += 1
	gs.escolinha_mudou.emit()
	gs.economia_mudou.emit()
	return true


# ---------------------------------------------------------------- reforços de equipe (em Treino)
## Multiplicador total de um gerador: nó (crew_tier_mult) x reforços comprados. 1 se nada se aplica.
func mult_gerador(gerador_id: String) -> float:
	var m := float(gs._tier_mult.get(gerador_id, 1.0))
	for id in gs.reforcos_comprados:
		var r: Dictionary = gs.dados.reforco(str(id))
		if not r.is_empty() and str(r.generator) == gerador_id:
			m *= float(r.mult)
	return m


## Reforços de um gerador, na ordem do arquivo: [{id, name, description, effect_text, icon, cost, need, mult, owned, shown, can_buy, state}].
## `shown` = o gerador já chegou na quantidade (a UI mostra a linha); `owned` = comprado.
func reforcos_do_gerador(gerador_id: String) -> Array:
	var r: Array = []
	for d in gs.dados.reforcos:
		if str(d.generator) != gerador_id:
			continue
		var tem: bool = d.id in gs.reforcos_comprados
		var qtd: int = gs._loja.quantidade_gerador(gerador_id)
		var pago: bool = Economia.pode_pagar(gs.treino, float(d.cost))
		r.append({"id": d.id, "name": d.name, "description": d.description, "effect_text": d.effect_text, "icon": d.icon,
			"cost": float(d.cost), "need": int(d.need), "mult": float(d.mult), "owned": tem, "shown": qtd >= int(d.need),
			"state": "owned" if tem else ("money" if not pago else "ok"),
			"can_buy": not tem and qtd >= int(d.need) and pago and not gs.acoes_bloqueadas()})
	return r


func pode_comprar_reforco(id: String) -> bool:
	var d: Dictionary = gs.dados.reforco(id)
	if d.is_empty() or id in gs.reforcos_comprados:
		return false
	return gs._loja.quantidade_gerador(str(d.generator)) >= int(d.need) and Economia.pode_pagar(gs.treino, float(d.cost))


func comprar_reforco(id: String) -> bool:
	if gs.acoes_bloqueadas() or not pode_comprar_reforco(id):
		return false
	gs._gastar(float(gs.dados.reforco(id).cost))
	gs.reforcos_comprados.append(id)
	gs.reforco_comprado.emit(id)
	gs.economia_mudou.emit()
	return true


# ---------------------------------------------------------------- Parceiros na chegada, dinheiro do começo e da noite
## Gerador de chegada (nó arrival_generator): ao mudar para a academia (ou comprar o nó já lá), qtd = max(qtd, valor).
## `emitir` = avisa a UI. true se algo mudou.
func aplicar_chegada(emitir: bool = true) -> bool:
	var mudou := false
	for id in gs.nos_ativos_ids:
		var n: Dictionary = gs.lutas.no_da_arvore(str(id))
		if n.is_empty() or n.effect_type != "arrival_generator" or not gs.geradores.has(n.effect_target):
			continue
		var g: Dictionary = gs.dados.gerador(str(n.effect_target))
		if g.is_empty() or not local_alcanca(str(g.min_location)):
			continue
		var alvo := int(n.effect_value)
		if alvo > int(gs.geradores[n.effect_target]):
			gs.geradores[n.effect_target] = alvo
			mudou = true
			if emitir:
				gs.gerador_mudou.emit(str(n.effect_target), alvo)
	return mudou


## Começo da campanha: o dinheiro dos nós start_money (uma vez só por campanha).
func aplicar_inicio() -> void:
	var v := gs._arvore._b("start_money")
	if v > 0.0 and not gs.dinheiro_inicial_dado:
		gs.dinheiro = clampf(gs.dinheiro + v, 0.0, gs.VALOR_MAXIMO)
		gs.dinheiro_inicial_dado = true


## Nó start_money comprado com a campanha viva: dá os $ se a campanha ainda não recebeu. Devolve o que deu (0 se já tinha).
func completar_dinheiro_inicial() -> float:
	var v := gs._arvore._b("start_money")
	if v <= 0.0 or gs.dinheiro_inicial_dado:
		return 0.0
	gs.dinheiro = clampf(gs.dinheiro + v, 0.0, gs.VALOR_MAXIMO)
	gs.dinheiro_inicial_dado = true
	gs.dinheiro_mudou.emit(gs.dinheiro)
	return v


## Fim de uma noite da Ronda (lenda gravada): paga o night_money. Devolve o valor pago (0 sem o nó). Quem chama salva em seguida.
func pagar_noite() -> float:
	var v := gs._arvore._b("night_money")
	if v <= 0.0:
		return 0.0
	gs.dinheiro = clampf(gs.dinheiro + v, 0.0, gs.VALOR_MAXIMO)
	gs.dinheiro_ganho += v
	gs.dinheiro_mudou.emit(gs.dinheiro)
	return v


# ---------------------------------------------------------------- trunfo, Luva Dourada e patrocínio
## Bônus do nó perk_bonus para o aparelho: só vale se o aparelho é da arte jogada. (O nó já é filtrado pela arte em bonus_de.)
func perk_extra(aparelho_id: String) -> float:
	var art := str(gs.dados.aparelho(aparelho_id).get("art", ""))
	return gs._arvore._b("perk_bonus") if art != "" and art == gs.arte_id else 0.0


## Duração do FRENESI: a de data/training.json + nós frenzy_bonus.
func duracao_frenesi() -> float:
	return gs.FRENESI_DURACAO + gs._arvore._b("frenzy_bonus")


## Cinturões regionais que o patrocínio pede agora: o do dado menos o nó sponsor_early (nunca abaixo de 0).
func cinturoes_para_patrocinio(pedido: int) -> int:
	return maxi(0, pedido - int(gs._arvore._b("sponsor_early")))


# ---------------------------------------------------------------- save
## Lê os campos novos de `career` (todos opcionais): tudo zerado se faltar ou for ruim.
func ler_save(c: Dictionary) -> void:
	gs.reforcos_comprados = []
	var bruto = c.get("crew_upgrades", [])
	if bruto is Array:
		for id in bruto:
			if id is String and not gs.dados.reforco(id).is_empty() and not (id in gs.reforcos_comprados):
				gs.reforcos_comprados.append(id)
			else:
				gs._avisar("Reforço de equipe desconhecido ou repetido no save: descartado.")
	elif c.has("crew_upgrades"):
		gs._avisar("Reforços de equipe inválidos no save: zerados.")
	gs.aulas_escolinha = gs._inteiro_valido(c.get("school_classes", 0), 1.0e6)
	gs.material_escolinha = gs._inteiro_valido(c.get("school_gear", 0), 1.0e6)
	var lista: Array = gs.lutas.crew_click.get("upgrades", [])
	gs.grito_melhorias = mini(gs._inteiro_valido(c.get("crew_click_upgrades", 0), 1.0e6), lista.size())
	if gs.grito_melhorias > 0 and not gs.crew_click_comprado:
		gs.grito_melhorias = 0
		gs._avisar("Melhoria do Grito sem o Grito: zerada.")
	var dado = c.get("start_money_given", false)
	gs.dinheiro_inicial_dado = typeof(dado) == TYPE_BOOL and dado


## Campos novos de `career` para o save.
func para_save() -> Dictionary:
	return {"crew_upgrades": gs.reforcos_comprados.duplicate(), "school_classes": gs.aulas_escolinha, "school_gear": gs.material_escolinha,
		"crew_click_upgrades": gs.grito_melhorias, "start_money_given": gs.dinheiro_inicial_dado}


## Nova campanha: tudo isto é da campanha.
func zerar() -> void:
	gs.reforcos_comprados = []
	gs.aulas_escolinha = 0
	gs.material_escolinha = 0
	gs.grito_melhorias = 0
	gs.dinheiro_inicial_dado = false
