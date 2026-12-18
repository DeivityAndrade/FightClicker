extends RefCounted
## Árvore de Legado: bônus, nós, mapa e compra.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.

var gs: EstadoJogo  # o GameState (autoload)


func _init(g: EstadoJogo) -> void:
	gs = g


# Soma, por tipo, dos efeitos dos nós ATIVOS da campanha (aditivo dentro do tipo; ver design §3.5).
# Fase 5.4: lê `nos_ativos_ids` (a foto), nunca `skill_nodes`; nó com `requires_art` só vale jogando aquela arte.
func _recalcular_bonus() -> void:
	var ids: Array = gs.nos_ativos_ids
	gs._bonus = bonus_de(ids, gs.arte_id)
	# Fase 5: nós ESTILO valem só para a arte deles (`requires_art`).
	gs._estilo = {}
	gs._tier_mult = {}  # P1d: crew_tier_mult multiplica por gerador (não soma)
	for id in ids:
		var n: Dictionary = gs.lutas.no_da_arvore(str(id))
		if not n.is_empty() and n.effect_type == "art_rule_bonus" and n.requires_art != "":
			gs._estilo[n.requires_art] = float(gs._estilo.get(n.requires_art, 0.0)) + float(n.effect_value)
		if not n.is_empty() and n.effect_type == "crew_tier_mult":
			for g in n.effect_targets:
				gs._tier_mult[g] = float(gs._tier_mult.get(g, 1.0)) * float(n.effect_value)


## Bônus (por tipo de efeito) de uma lista de ids de nós. Tipos: somas (click, passive, money, fame, defeat_share,
## crew_click, gym_training, art_fight, legacy, prep_days, art_rule, P1d: frenzy, sponsor_early, start_money, perk, night_money) e
## maior valor (metronome_start, preview_percent, rope_installed, metronome_cap, arrival_generator). crew_tier_mult multiplica (`gs._tier_mult`). `arte` "*" = sem filtro de arte; senão só entram nós sem `requires_art` ou da arte dada.
func bonus_de(ids: Array, arte: String = "*") -> Dictionary:
	var b := {}
	for t in FightData.TIPOS_EFEITO:
		if not (t in FightData.TIPOS_EFEITO_9A):  # 9a2: só entram quando algum nó deles vale
			b[t] = 0.0
	for id in ids:
		var n: Dictionary = gs.lutas.no_da_arvore(str(id))
		if n.is_empty():
			continue
		if arte != "*" and n.requires_art != "" and n.requires_art != arte:
			continue
		var t: String = n.effect_type
		if t == "start_generator" or t == "crew_tier_mult":
			continue  # lidos por _aplicar_inicio_da_arvore e por `gs._tier_mult` (_recalcular_bonus)
		if t == "metronome_start" or t == "preview_percent" or t == "rope_installed" or t == "metronome_cap" or t == "arrival_generator":
			b[t] = maxf(float(b[t]), float(n.effect_value))
		else:
			b[t] = float(b.get(t, 0.0)) + float(n.effect_value)
	return b


## Efeitos que agem no começo da campanha (depois de zerar): corda montada e geradores de saída.
func _aplicar_inicio_da_arvore() -> void:
	if _b("rope_installed") > 0.0 and not gs.dados.aparelho("jump_rope").is_empty() and not gs.aparelho_montado("jump_rope"):
		gs.aparelhos_montados_ids.append("jump_rope")  # sem caixa e sem foco novo
	for id in gs.nos_ativos_ids:
		var n: Dictionary = gs.lutas.no_da_arvore(str(id))
		if n.is_empty() or n.effect_type != "start_generator" or not gs.geradores.has(n.effect_target):
			continue
		gs.geradores[n.effect_target] = maxi(int(gs.geradores[n.effect_target]), int(n.effect_value))


func _b(tipo: String) -> float:
	return float(gs._bonus.get(tipo, 0.0))


## Bônus ativos da carreira em andamento (cópia, para a UI e os testes).
func bonus_ativos() -> Dictionary:
	return gs._bonus.duplicate()


func nos_comprados() -> Array:
	return gs.permanente.get("skill_nodes", []).duplicate()


func tem_no(id: String) -> bool:
	return id in gs.permanente.get("skill_nodes", [])


func legado_disponivel() -> int:
	return int(gs.permanente.get("legacy_total", 0))


## Estado de um nó para a tela ANTIGA (abas): "owned", "buyable", "missing" (falta Legado) ou "locked" (escondido no mapa).
## Id inexistente: "". O mapa novo usa `estado_mapa`.
func estado_no(id: String) -> String:
	var e := estado_mapa(id)
	if e == "" or e == "owned":
		return e
	if e == "hidden" or e == "sealed":  # "sealed" (nó do GATO PRETO sem a lenda) é só do mapa: na aba antiga fica trancado
		return "locked"
	return "buyable" if legado_disponivel() >= int(gs.lutas.no_da_arvore(id).cost) else "missing"


## Fase 5.4: estado de um nó no mapa: "owned" (comprado), "visible" (à vista: raiz ou vizinho de comprado, trava aberta)
## ou "hidden". Calculado de skill_nodes + travas (não vai para o save). Id inexistente: "".
func estado_mapa(id: String) -> String:
	var n: Dictionary = gs.lutas.no_da_arvore(id)
	if n.is_empty():
		return ""
	if tem_no(id):
		return "owned"
	if not trava_aberta(str(n.lock)):
		# Ronda: nó do GATO PRETO ao alcance mas sem a lenda no nível aparece LACRADO (silhueta, sem preço). Só para `black_cat:N`.
		if str(n.lock).begins_with("black_cat:") and trava_aberta(str(gs.lutas.regiao(n.region).get("lock", ""))):
			if n.root:
				return "sealed"
			for v in n.neighbors:
				if tem_no(str(v)):
					return "sealed"
		return "hidden"
	if n.root:
		return "visible"
	for v in n.neighbors:
		if tem_no(str(v)):
			return "visible"
	return "hidden"


## Trava de região/nó: "" sempre; "gym" com alguma arte liberada (um discípulo já chegou à academia); "art:<id>" com a arte liberada.
func trava_aberta(trava: String) -> bool:
	if trava == "":
		return true
	if trava == "gym":
		return not gs.permanente.get("arts_unlocked", []).is_empty()
	if trava == "center":  # 8a2: aberta na 1ª mudança da linhagem para o centro
		return bool(gs.permanente.get("center_reached", false))
	if trava == "lineage":  # 9a2: 1º cinturão nacional da linhagem (ou o da campanha viva)
		return int(gs.permanente.get("national_belts", 0)) > 0 or gs.cinturao_nacional()
	if trava == "temple":  # 9c2: aberta na 1ª subida da linhagem ao templo
		return bool(gs.permanente.get("temple_reached", false))
	if trava == "dojo":  # 10f2: aberta na 1ª chegada da linhagem ao dojo
		return bool(gs.permanente.get("dojo_reached", false))
	if trava == "elite":  # 8b2: aberta na 1ª mudança da linhagem para o complexo
		return bool(gs.permanente.get("elite_reached", false))
	if trava.begins_with("black_cat:"):  # Ronda: nível da lenda do Gato Preto >= N
		return gs._ronda.nivel_lenda() >= int(trava.substr(10))
	if trava.begins_with("art:"):
		return trava.substr(4) in gs.permanente.get("arts_unlocked", [])
	return false


## Lista de nós na ordem do arquivo. Cada item: {id, branch, branch_name, requires, requires_name, cost, name,
## description, effect_text (já com número), icon, effect_type, effect_value, state, missing (Legado que falta, 0 se nenhum)}.
## Fase 5: ramos que a aba mostra ([{id, name}]). O ramo ESTILO só aparece com alguma arte liberada.
func arvore_ramos() -> Array:
	var r: Array = []
	for b in gs.lutas.ramos:
		if not b.requires_arts_unlocked or not gs.artes_liberadas().is_empty():
			r.append({"id": b.id, "name": b.name})
	return r


func arvore_nos() -> Array:
	var lista: Array = []
	var visiveis: Array = arvore_ramos().map(func(b): return b.id)
	for n in gs.lutas.arvore:
		if not (n.branch in visiveis):
			continue
		var item: Dictionary = n.duplicate()
		# Fase 5: nó de arte diz "SÓ VALE JOGANDO DE BOXE"
		item["art_only_text"] = gs.preencher(gs.texto_ui("tree_style_art_only", "SÓ VALE JOGANDO DE {nome}"),
			{"nome": str(gs.academia.arte(n.requires_art).get("name", "")).to_upper()}) if n.requires_art != "" else ""
		item["branch_name"] = str(gs.lutas.ramo(n.branch).get("name", n.branch))
		item["requires_name"] = str(gs.lutas.no_da_arvore(n.requires).get("name", "")) if n.requires != "" else ""
		item["effect_text"] = gs.texto_efeito_no(n)
		item["state"] = estado_no(n.id)
		item["missing"] = maxi(0, int(n.cost) - legado_disponivel()) if item.state == "missing" else 0
		lista.append(item)
	return lista


## Fase 5.4: a árvore abre em qualquer momento, menos na luta, no dia da luta, na escolha da arte e com caixa
## no meio da abertura (já tem batida). Com a tela de fim pendente abre sempre.
func pode_abrir_arvore() -> bool:
	if not gs.luta.is_empty():
		return false
	if not gs.fim.is_empty():
		return true
	if gs.treino_fora != "" or gs.ronda_ativa != "":  # P1c: minigame e Ronda/briga congelam o jogo
		return false
	if gs.no_dia_da_luta() or gs.escolha_arte_pendente():
		return false
	for b in gs.caixas_lista:
		if int(b.hits) > 0:
			return false
	return true


## Compat: "a árvore está aberta" (mesma regra de `pode_abrir_arvore`).
func arvore_aberta() -> bool:
	return pode_abrir_arvore()


## À vista, com Legado para pagar e mapa aberto.
func pode_comprar_no(id: String) -> bool:
	return pode_abrir_arvore() and pode_pagar_no(id)


## Igual a `pode_comprar_no`, sem olhar se o mapa está aberto (o brilho do botão usa isto).
func pode_pagar_no(id: String) -> bool:
	return estado_mapa(id) == "visible" and legado_disponivel() >= int(gs.lutas.no_da_arvore(id).cost)


## true se existe nó à vista que o Legado paga: o botão da sala brilha (mesmo com o mapa fechado).
func ha_no_compravel() -> bool:
	if gs._escada.habito_aberto() and gs._escada.habito_custo() <= legado_disponivel():
		return true
	for n in gs.lutas.arvore:
		if pode_pagar_no(n.id):
			return true
	return false


## Quantos nós à vista o Legado paga agora ("{n} NÓS PARA COMPRAR").
func nos_compraveis() -> int:
	var c := 1 if gs._escada.habito_aberto() and gs._escada.habito_custo() <= legado_disponivel() else 0
	for n in gs.lutas.arvore:
		if pode_pagar_no(n.id):
			c += 1
	return c


func _ids_a_vista() -> Array:
	var r: Array = []
	for n in gs.lutas.arvore:
		if estado_mapa(n.id) != "hidden":
			r.append(n.id)
	return r


## Compra o nó: desconta o Legado exato (só o GUARDADO), grava o nó e salva (um save só). Recusa (nada muda) com o
## mapa fechado, nó já comprado, escondido ou Legado insuficiente. P1c: com a campanha viva (sem tela de fim) o nó
## entra em `nos_ativos_ids` e vale na hora; com a tela de fim pendente vale só no próximo discípulo.
func comprar_no(id: String) -> bool:
	if id == "doj_habit":  # 12a: nó repetível (Costume da casa)
		return gs._escada.comprar_habito()
	if not pode_comprar_no(id):
		return false
	var n: Dictionary = gs.lutas.no_da_arvore(id)
	var antes := _ids_a_vista()
	gs.permanente["legacy_total"] = maxi(0, int(gs.permanente.legacy_total) - int(n.cost))
	var nos: Array = gs.permanente.get("skill_nodes", [])
	nos.append(id)
	gs.permanente["skill_nodes"] = nos
	gs.permanente["tree_last_node"] = id
	# O `fim` pendente mostra o Legado total: mantém igual ao disponível.
	if not gs.fim.is_empty():
		gs.fim["legacy_total"] = int(gs.permanente.legacy_total)
	var efeito: Dictionary
	if gs.fim.is_empty():
		efeito = _aplicar_no_agora(n, false)
	else:
		efeito = _efeito(n, false, "tree_tag_next", "")
	gs._ultimo_efeito = efeito
	var novos: Array = []
	for x in _ids_a_vista():
		if not (x in antes):
			novos.append(x)
	gs.salvar()
	gs.arvore_mudou.emit()
	gs.permanente_mudou.emit()
	if not novos.is_empty():
		gs.no_revelado.emit(novos)
	gs.no_aplicado.emit(id, efeito.duplicate(true))
	return true


## P1c: efeito da última compra (cópia). {} se ainda não comprou nada.
func ultimo_efeito_no() -> Dictionary:
	return gs._ultimo_efeito.duplicate(true)


## P1c: o que a compra do nó daria agora, sem mudar nada (a prévia do selo). {} se o id não existe.
func efeito_se_comprar(id: String) -> Dictionary:
	var n: Dictionary = gs.lutas.no_da_arvore(id)
	if n.is_empty():
		return {}
	if not gs.fim.is_empty():
		return _efeito(n, false, "tree_tag_next", "")
	return _aplicar_no_agora(n, true)


# Monta o dicionário do efeito: {id, now, tag_key, tag, line_key, line} com os textos já preenchidos.
func _efeito(n: Dictionary, agora: bool, tag_key: String, line_key: String, vars: Dictionary = {}) -> Dictionary:
	var tag := gs.texto_ui(tag_key, "VALE AGORA" if agora else "VALE NO PRÓXIMO DISCÍPULO")
	var linha := ""
	if line_key == "tree_style_art_only":
		linha = gs.preencher(gs.texto_ui(line_key, "SÓ VALE JOGANDO DE {nome}"), vars)
	elif line_key != "":
		linha = gs.preencher(gs.texto_ui(line_key, ""), vars)
	return {"id": str(n.id), "now": agora, "tag_key": tag_key, "tag": tag, "line_key": line_key, "line": linha}


func _agora(n: Dictionary, line_key: String = "", vars: Dictionary = {}) -> Dictionary:
	return _efeito(n, true, "tree_tag_now", line_key, vars)


func _proximo(n: Dictionary, line_key: String = "", vars: Dictionary = {}) -> Dictionary:
	return _efeito(n, false, "tree_tag_next", line_key, vars)


# Índice da próxima luta da liga a partir da escada (-1 se não há).
func _proxima_luta_da_liga() -> int:
	for i in range(gs.indice_escada, gs.lutas.adversarios.size()):
		if str(gs.lutas.adversarios[i].get("league", "")) != "":
			return i
	return -1


## P1c: aplica o efeito do nó na campanha viva (tabela do design §1.1). Com `so_calcula` só descreve, sem mudar nada.
## Quem chama já garantiu a campanha viva (sem `fim`).
func _aplicar_no_agora(n: Dictionary, so_calcula: bool) -> Dictionary:
	var t: String = n.effect_type
	var valor := float(n.effect_value)
	# Nó de outra arte (ou sem arte escolhida): vale no próximo discípulo; a foto ainda recebe o nó.
	var fora_da_arte: bool = str(n.requires_art) != "" and str(n.requires_art) != gs.arte_id
	var efeito: Dictionary = {}
	var acao := ""  # o que fazer no mundo (só sem `so_calcula`)
	var alvo := 0
	if fora_da_arte:
		efeito = _proximo(n, "tree_style_art_only", {"nome": str(gs.academia.arte(n.requires_art).get("name", "")).to_upper()})
	else:
		match t:
			"metronome_start":
				alvo = mini(int(valor), gs.metronomo_niveis())
				if alvo > gs.nivel_metronomo:
					efeito = _agora(n, "tree_line_metronome", {"n": alvo})
					acao = "metronomo"
				else:
					efeito = _proximo(n, "tree_line_have")
			"start_generator":
				var g := str(n.effect_target)
				alvo = int(valor)
				if gs.geradores.has(g) and alvo > int(gs.geradores[g]):
					var nome := gs.texto_ui("tree_crew_name_" + g, g.to_upper())
					efeito = _agora(n, "tree_line_crew", {"n": alvo, "nome": nome})
					acao = "gerador"
				else:
					efeito = _proximo(n, "tree_line_have")
			"rope_installed":
				if gs.dados.aparelho("jump_rope").is_empty() or gs.aparelho_montado("jump_rope"):
					efeito = _proximo(n, "tree_line_have")
				elif gs.tem_caixa("jump_rope"):
					efeito = _proximo(n, "tree_line_rope_box")
				else:
					efeito = _agora(n, "tree_line_rope")
					acao = "corda"
			"prep_days_bonus":
				if gs.estado_escada() == "end" or not gs._calendario.calendario_ligado():
					efeito = _proximo(n, "tree_line_no_fights")
				else:
					efeito = _agora(n, "tree_line_prep", {"n": int(valor)})
					acao = "dias"
			"second_art":  # 9a2: a escolha é na chegada à academia: vale na próxima
				efeito = _proximo(n)
			"start_location":  # 9c2: o local do começo só muda na campanha seguinte (o nó fica fora da foto desta)
				efeito = _proximo(n)
			"league_prep_days_bonus":
				if _proxima_luta_da_liga() < 0:
					efeito = _proximo(n, "tree_line_no_fights")
				else:
					efeito = _agora(n, "tree_line_league")
					acao = "dias_liga"
			"legacy_bonus":
				efeito = _agora(n, "tree_line_legacy", {"pct": int(round(valor * 100.0))})
			"gym_training_bonus":
				efeito = _agora(n, "tree_line_outside_garage" if gs.local_id == gs.academia.local_padrao else "")
			"crew_click_bonus":
				efeito = _agora(n, "" if gs.crew_click_comprado else "tree_line_needs_shout")
			"start_money":  # P1d: dá os $ uma vez por campanha (completa o que a campanha ainda não recebeu)
				if gs.dinheiro_inicial_dado:
					efeito = _proximo(n, "tree_line_have")
				else:
					efeito = _agora(n)
					acao = "dinheiro"
			"arrival_generator":  # P1d: academia aberta = vale agora (qtd = max); garagem = vale ao mudar
				var g_ch := str(n.effect_target)
				if not gs.local_alcanca("gym"):
					efeito = _agora(n, "tree_line_outside_garage")
				elif gs.geradores.has(g_ch) and int(valor) > int(gs.geradores[g_ch]):
					efeito = _agora(n)
					acao = "chegada"
				else:
					efeito = _proximo(n, "tree_line_have")
			_:
				efeito = _agora(n)
	if so_calcula:
		return efeito
	# Aplica: a foto ganha o nó, os bônus e a passiva do motor são refeitos.
	if not (str(n.id) in gs.nos_ativos_ids) and t != "start_location":  # 9c2: o degrau só vale na campanha seguinte
		gs.nos_ativos_ids.append(str(n.id))
	_recalcular_bonus()
	gs._academia._atualizar_passiva()
	match acao:
		"metronomo":
			gs.nivel_metronomo = alvo
			gs._acc_metronomo = 0.0
			gs.metronomo_mudou.emit(gs.nivel_metronomo)
			gs._aparelhos._atualizar_estado_assist()
		"gerador":
			var g2 := str(n.effect_target)
			gs.geradores[g2] = alvo
			gs.gerador_mudou.emit(g2, alvo)
		"corda":
			gs.aparelhos_montados_ids.append("jump_rope")  # sem caixa e sem mudar o foco
			gs.aparelho_comprado.emit("jump_rope")
		"dias":
			if gs.fight_day > 0 and gs.estado_escada() == "fight":
				gs.fight_day += int(valor)
		"dias_liga":
			if gs.fight_day > 0 and gs.estado_escada() == "fight" and gs.indice_escada == _proxima_luta_da_liga():
				gs.fight_day += int(valor)
		"dinheiro":
			gs._reforcos.completar_dinheiro_inicial()
		"chegada":
			gs._reforcos.aplicar_chegada()
	gs._chave_melhor = ""
	gs.economia_mudou.emit()
	gs.carreira_mudou.emit()
	return efeito


## Nós que valem na campanha atual (a foto de `career.active_nodes`).
func nos_ativos() -> Array:
	return gs.nos_ativos_ids.duplicate()


## Mapa inteiro para a UI (o `docs/fases/fase5.4-api.md` descreve cada chave). A UI desenha só o que não é "hidden".
func arvore_mapa() -> Array:
	var lista: Array = []
	for n in gs.lutas.arvore:
		if n.region == "" or gs.lutas.regiao(n.region).is_empty():
			continue  # nó antigo sem região (arquivo v1)
		var estado := estado_mapa(n.id)
		var item: Dictionary = n.duplicate(true)
		item["state"] = estado
		item["region_name"] = str(gs.lutas.regiao(n.region).get("name", ""))
		item["effect_text"] = gs.texto_efeito_no(n)
		item["can_buy"] = pode_comprar_no(n.id)
		item["affordable"] = pode_pagar_no(n.id)
		item["missing"] = maxi(0, int(n.cost) - legado_disponivel()) if estado == "visible" else 0
		item["active"] = n.id in gs.nos_ativos_ids
		item["next_campaign"] = estado == "owned" and not (n.id in gs.nos_ativos_ids)  # etiqueta VALE NO PRÓXIMO DISCÍPULO
		# P1c: selo da prévia (só nó à vista): o que a compra vai dar
		var previa: Dictionary = efeito_se_comprar(n.id) if estado == "visible" else {}
		item["buy_now"] = bool(previa.get("now", false))
		item["buy_tag"] = str(previa.get("tag", ""))
		item["buy_line"] = str(previa.get("line", ""))
		item["sealed_name"] = gs.texto_ui("node_sealed_name", "???") if estado == "sealed" else ""
		item["sealed_text"] = gs.preencher(gs.texto_ui("node_sealed", "PRECISA DA LENDA NÍVEL {n}"), {"n": str(n.lock).substr(10)}) if estado == "sealed" else ""
		if n.effect_type == "start_location":
			item["start_step"] = gs._templo.degrau_do_no(str(n.id))  # 9c2: o degrau da escada (a chave só existe nos nós de degrau)
		item["needs_shout"] = n.effect_type == "crew_click_bonus" and not gs.crew_click_comprado
		item["art_only_text"] = gs.preencher(gs.texto_ui("tree_style_art_only", "SÓ VALE JOGANDO DE {nome}"),
			{"nome": str(gs.academia.arte(n.requires_art).get("name", "")).to_upper()}) if n.requires_art != "" else ""
		lista.append(item)
	var habito: Dictionary = gs._escada.no_do_mapa()  # 12a: Costume da casa (só depois do fim)
	if not habito.is_empty():
		lista.append(habito)
	return lista


## Dados gerais do mapa: {unit_px, regions: [{id, name, icon, lock, open}], last_node, legacy, open, can_buy_count}.
func arvore_mapa_info() -> Dictionary:
	var regs: Array = []
	for r in gs.lutas.regioes:
		regs.append({"id": r.id, "name": r.name, "icon": r.icon, "lock": r.lock, "open": trava_aberta(str(r.lock))})
	var ultimo := str(gs.permanente.get("tree_last_node", ""))
	return {"unit_px": float(gs.lutas.mapa_arvore.get("unit_px", 40.0)), "regions": regs, "last_node": ultimo,
		"legacy": legado_disponivel(), "open": pode_abrir_arvore(), "can_buy_count": nos_compraveis(),
		"campaign_live": gs.fim.is_empty()}
