extends RefCounted
## Fase 9c1: Templo na Montanha (local 5, `temple`): mudança com o cinturão mundial, gerador de gente que sobe a serra e seus 4 reforços,
## 7ª melhoria dos aparelhos, anúncio e aviso único, objetos do Arco 5, dica de 2ª arte contra o Bento e o ciclo do dia (só visual).
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.
## Dados: data/temple.json (lido por TemploData; o local em locations.json). Design: docs/fases/fase9c1-design.md.
## Padrão do complexo (8b2): gerador e 7ª entram nas listas de `gs.centro` (location "temple"), os reforços em `gs.dados.reforcos`.
## Antes do 1º cinturão mundial nada daqui aparece.

var gs: EstadoJogo  # o GameState (autoload)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- dados e local
## Chamada em `inicializar` depois de ler temple.json: junta o conteúdo do templo ao do centro. Sem o complexo, sem templo.
func absorver() -> void:
	var t: TemploData = gs.templo
	if not t.ativo:
		return
	if not gs.elite.ativo:
		t.ativo = false
		return
	for g in t.geradores:
		gs.centro.geradores.append(g)
	for ap_id in t.melhorias:
		if not gs.centro.melhorias.has(ap_id):
			gs.centro.melhorias[ap_id] = []
		gs.centro.melhorias[ap_id].append_array(t.melhorias[ap_id])
	gs.dados.reforcos.append_array(t.reforcos)


func existe() -> bool:
	return gs.templo.ativo


func no_templo() -> bool:
	return gs.templo.ativo and gs.local_id == gs.templo.local


## Chamada por mudar() com o local já trocado: grava o marco `temple_arrival` e os campos do permanent (sem salvar: quem chama salva
## no mesmo save da mudança). true se chegou ao templo agora.
func ao_mudar_para(local: String) -> bool:
	if not gs.templo.ativo or local != gs.templo.local:
		return false
	if not bool(gs.permanente.get("temple_reached", false)):
		gs.permanente["temple_reached"] = true
		gs.permanente["temple_campaign"] = gs.numero_carreira()
	gs._escola._gravar_marco(_marco_chegada(), {}, false)
	gs._escola._gravar_marco(_marco_aviso(), {}, false)  # quem já subiu não precisa do aviso
	return true


func _marco_chegada() -> String:
	return str(gs.templo.chegada.get("milestone", "temple_arrival"))


func _marco_aviso() -> String:
	return str(gs.templo.anuncio.get("notice_milestone", "temple_notice_seen"))


## Dados da chegada para a tela: {first_lines (3 balões, ids em ordem), first_line, again_group, max_seconds, trigger}; {} sem o templo.
func chegada_info() -> Dictionary:
	if not gs.templo.ativo:
		return {}
	var c: Dictionary = gs.templo.chegada
	var ids: Array = []
	for id in c.get("first_lines", [c.get("first_line", "cl_primeiro_templo")]):
		if not gs.dialogos.linha(str(id)).is_empty():
			ids.append(str(id))
	return {"first_lines": ids, "first_line": str(c.get("first_line", "cl_primeiro_templo")), "again_group": str(c.get("again_group", "templo_volta")),
		"max_seconds": float(c.get("max_seconds", 15)), "trigger": str(c.get("trigger", "temple_arrival"))}


# ---------------------------------------------------------------- anúncio e aviso único
## Em `liga_mundial.ao_vencer` (vitória sobre o Bento, antes do salvar): na 1ª da linhagem acrescenta ao resumo `temple_unlocked`, os
## textos do anúncio e grava `temple_notice_seen` (o aviso do save antigo nunca sai depois). Vitórias seguintes: nada.
func ao_vencer_bento(r: Dictionary) -> void:
	if not gs.templo.ativo or not bool(r.get("first_world_belt", false)):
		return
	r["temple_unlocked"] = true
	r["temple_title"] = gs.texto_ui(str(gs.templo.anuncio.get("title_key", "temple_unlocked_title")))
	r["temple_line"] = gs.texto_ui(str(gs.templo.anuncio.get("line_key", "temple_unlocked_line")))
	gs._escola._gravar_marco(_marco_aviso(), {}, false)


## Aviso único do save antigo (cinturão mundial na linhagem, nunca viu o aviso): {title, line} ou {}. Sem efeito colateral.
## Com o Bento já vencido nesta campanha e o jogo parado no complexo a linha é `temple_notice_line_now`.
func aviso_pendente() -> Dictionary:
	if not gs.templo.ativo or int(gs.permanente.get("world_belts", 0)) < 1:
		return {}
	if gs._escola.marco(_marco_aviso()) or bool(gs.permanente.get("temple_reached", false)):
		return {}
	var a: Dictionary = gs.templo.anuncio
	var agora: bool = gs.cinturao_mundial() and gs._complexo.no_complexo() and not no_templo()
	var chave_linha := "notice_line_key"
	var padrao := "temple_notice_line"
	if agora:
		return {"title": gs.texto_ui(str(a.get("notice_title_key", "temple_notice_title"))),
			"line": gs.texto_ui(str(a.get("notice_line_key", padrao)) + "_now", gs.texto_ui(str(a.get(chave_linha, padrao))))}
	return {"title": gs.texto_ui(str(a.get("notice_title_key", "temple_notice_title"))), "line": gs.texto_ui(str(a.get(chave_linha, padrao)))}


## O aviso foi fechado: grava o marco e salva. false se não havia aviso.
func aviso_visto() -> bool:
	if aviso_pendente().is_empty():
		return false
	gs._escola._gravar_marco(_marco_aviso(), {}, false)
	gs.salvar()
	return true


# ---------------------------------------------------------------- objetos do Arco 5
## Objetos do cenário do templo: [{id, spot, sprite, hover, source_line}]; [] fora do templo. Só narrativa (sem clique, sem prêmio).
func objetos() -> Array:
	var r: Array = []
	if not no_templo():
		return r
	for o in gs.templo.objetos:
		r.append({"id": str(o.id), "spot": str(o.spot), "sprite": str(o.sprite), "source_line": str(o.source_line),
			"hover": gs.texto_ui(str(o.hover_key), "")})
	return r


# ---------------------------------------------------------------- ciclo do dia (só visual)
## O céu do templo (só visual): {phase (fase mostrada), next_phase, step (0 = parado na fase; 1..steps = degrau da troca em dither,
## `steps` = a próxima já cobre tudo), steps, index, fraction (0..1 dentro da parte), cycle (0..1 na volta), seconds}. A volta começa na
## `start_phase` (tarde) no 0 s da campanha e anda com `segundos_campanha` (só conta com a sala ativa). Não muda nenhum número do jogo.
func ciclo_do_dia() -> Dictionary:
	if not gs.templo.ativo:
		return {}
	var c: Dictionary = gs.templo.ciclo
	var fases: Array = c.phases
	var n := fases.size()
	var seg: float = c.seconds
	var parte := seg / float(n)
	var volta := fposmod(gs.segundos_campanha, seg) / seg
	var pos := volta * n
	var k := mini(int(floor(pos)), n - 1)
	var dentro := (pos - float(k)) * parte  # segundos dentro da parte
	var i := (k + maxi(0, fases.find(str(c.start_phase)))) % n
	var step := 0
	if dentro >= float(c.hold_seconds):
		step = clampi(int(floor((dentro - float(c.hold_seconds)) / float(c.step_seconds))) + 1, 1, int(c.steps))
	return {"phase": str(fases[i]), "next_phase": str(fases[(i + 1) % n]), "step": step, "steps": int(c.steps), "index": i,
		"fraction": pos - float(k), "cycle": volta, "seconds": seg}


# ---------------------------------------------------------------- dica de 2ª arte contra o Bento (só texto)
## Tipo da passiva (`fast_hands`, `shin`...) da arte e passiva dadas. "" sem arte.
func _tipo_de(arte_id: String, passiva: int) -> String:
	var a: Dictionary = gs.academia.arte(arte_id)
	if a.is_empty():
		return ""
	var p: Dictionary = a.passive_2 if passiva == 2 and not a.passive_2.is_empty() else a.get("passive", {})
	return str(p.get("type", ""))


## A dica da tabela para a arte principal (`passiva` 1|2): {art, art_name, weak, line} ou {} (sem tabela / sem arte).
func dica_para(arte_id: String, passiva: int = 1) -> Dictionary:
	if not gs.templo.ativo or gs.templo.dica_bento.is_empty():
		return {}
	var e: Dictionary = gs.templo.dica_bento.by_type.get(_tipo_de(arte_id, passiva), {})
	if e.is_empty():
		return {}
	var nome := str(gs.academia.arte(str(e.art)).get("name", "")).to_upper()
	var chave := str(gs.templo.dica_bento.line_weak_key) if bool(e.weak) else str(gs.templo.dica_bento.line_key)
	return {"art": str(e.art), "art_name": nome, "weak": bool(e.weak),
		"line": gs.preencher(gs.texto_ui(chave), {"ARTE": nome, "arte": nome})}


## A dica que vale AGORA (prévia do Bento e fim de carreira): a 2ª arte está liberada e a da carreira não é a da tabela
## (inclui "nenhuma"). {art, art_name, weak, line} ou {}. Nenhum número do jogo muda.
func dica_bento() -> Dictionary:
	if not gs._linhagem.segunda_arte_liberada() or gs.arte_id == "":
		return {}
	var d := dica_para(gs.arte_id, gs.passiva_carreira)
	if d.is_empty() or gs.segunda_arte == str(d.art):
		return {}
	return d


## A etiqueta "CONTRA O POSTE" da janela da arte vale para a arte principal `arte_id` (passiva `passiva`, 0 = a marcada por padrão)?
## Só com o marco `world_champ_seen` e dica não fraca. Devolve a dica ({} se não vale).
func dica_da_escolha(arte_id: String, passiva: int = 0) -> Dictionary:
	if not gs.templo.ativo or gs.templo.dica_bento.is_empty() or not gs._linhagem.segunda_arte_liberada():
		return {}
	var m := str(gs.templo.dica_bento.choice_requires_milestone)
	if m != "" and not gs._escola.marco(m):
		return {}
	var d := dica_para(arte_id, gs._academia.passiva_padrao(arte_id) if passiva == 0 else passiva)
	return {} if d.is_empty() or bool(d.weak) else d


## Texto da etiqueta da janela da arte.
func texto_etiqueta() -> String:
	return gs.texto_ui(str(gs.templo.dica_bento.get("choice_tag_key", "bento_tip_choice_tag")), "") if gs.templo.ativo else ""


## Em `previa()` do Bento: chaves `plan_b_tip_line` e `plan_b_tip_art` (só quando há dica).
func ajustar_previa(r: Dictionary) -> void:
	var d := dica_bento()
	if d.is_empty():
		return
	r["plan_b_tip_line"] = str(d.line)
	r["plan_b_tip_art"] = str(d.art)


## Em `textos_fim()` de uma derrota para o Bento: a 3ª dica (`bento_tip`), a mesma linha da prévia. A condição usa a carreira que acabou.
func dica_do_fim(f: Dictionary) -> String:
	if not gs.templo.ativo or gs.templo.dica_bento.is_empty() or f.get("kind", "") == "retire":
		return ""
	var opp = gs.lutas.adversario(str(f.get("opponent", "")))
	if opp.is_empty() or not gs._mundial.e_bento(opp):
		return ""
	var s: Dictionary = f.get("summary", {})
	var arte := str(s.get("art", gs.arte_id))
	var d := dica_para(arte, gs.passiva_carreira if arte == gs.arte_id else 1)
	if d.is_empty() or not gs._linhagem.segunda_arte_liberada():
		return ""
	var segunda := gs.segunda_arte if arte == gs.arte_id else ""
	return "" if segunda == str(d.art) else str(d.line)


# ---------------------------------------------------------------- save
## Save com career.location "temple" sem o cinturão mundial: volta para o complexo, com aviso (gerador e reforços do templo zerados,
## 7ª volta a 6). Fora do templo, reforço do templo sem o gerador é removido, com aviso.
func corrigir_local_sem_cinturao() -> void:
	if not gs.templo.ativo:
		return
	if gs.local_id == gs.templo.local and not gs.cinturao_mundial():
		var i := 0
		for k in gs.academia.locais.size():
			if gs.academia.locais[k].id == gs.local_id:
				i = k
		gs.local_id = str(gs.academia.locais[maxi(0, i - 1)].id)
		gs._avisar("Save no templo sem o Cinturão Mundial: voltou para '%s'." % gs.local_id)
		for g in gs.templo.geradores:
			gs.geradores.erase(g.id)
		for ap in gs.dados.todos_aparelhos():
			var teto: int = ap.upgrades.size() + gs._centro.extras_validas(str(ap.id)).size()
			gs.niveis_melhoria[ap.id] = mini(int(gs.niveis_melhoria.get(ap.id, 0)), teto)
		gs._academia._atualizar_passiva()
	if gs._reforcos.local_alcanca(gs.templo.local):
		return
	for r in gs.templo.reforcos:
		if r.id in gs.reforcos_comprados:
			gs.reforcos_comprados.erase(r.id)
			gs._avisar("Reforço do templo fora do templo: removido.")


## permanent.temple_reached e temple_campaign (só gravados quando verdadeiro). Sem cinturão mundial na linhagem = removido, com aviso.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	_validar_start_attrs(p, r)  # 9c2: independe do templo
	if not (typeof(p.get("temple_reached", false)) == TYPE_BOOL and p.get("temple_reached", false)):
		return
	if int(r.get("world_belts", 0)) < 1:
		gs._avisar("Templo alcançado sem o Cinturão Mundial na linhagem: descartado.")
		return
	r["temple_reached"] = true
	r["temple_campaign"] = maxi(1, gs._inteiro_valido(p.get("temple_campaign", 0), 1.0e9))


# ---------------------------------------------------------------- 9c2: começar mais à frente (efeito `start_location`)
## Dados: temple.json -> start_ahead (TemploData.inicio). Cada degrau comprado adianta um local (soma, limitada por max_level).
## A campanha nova começa no local com a mudança paga, os aparelhos básicos montados e parte da força do último discípulo.
func _degraus() -> Array:
	return gs.templo.inicio.get("locations", [])


func _degrau(nivel: int) -> Dictionary:
	var l := _degraus()
	return l[nivel - 1] if nivel >= 1 and nivel <= l.size() else {}


func _teto_degrau() -> int:
	return mini(int(gs.templo.inicio.get("max_level", 0)), _degraus().size())


## Degraus COMPRADOS na árvore (vale na próxima campanha). 0 sem os dados ou sem compra.
func degraus_comprados() -> int:
	if _degraus().is_empty():
		return 0
	var b: Dictionary = gs._arvore.bonus_de(gs.permanente.get("skill_nodes", []))
	return clampi(int(float(b.get("start_location", 0.0)) + 1.0e-6), 0, _teto_degrau())


## Degrau que a campanha NOVA vai usar (a foto dos nós: `nos_ativos_ids`, tirada ao começar a campanha).
func nivel_de_inicio() -> int:
	if _degraus().is_empty():
		return 0
	return clampi(int(gs._arvore._b("start_location") + 1.0e-6), 0, _teto_degrau())


## Atributos que a campanha recebe no degrau: `attr_share` x registro da linhagem (`permanent.start_attrs[local]`);
## sem registro, os atributos do adversário âncora. [F, A, R].
func atributos_do_degrau(d: Dictionary) -> Array:
	var base: Array = [0.0, 0.0, 0.0]
	var reg = gs.permanente.get("start_attrs", {}).get(str(d.location), null)
	if reg is Array and reg.size() == 3:
		base = reg
	else:
		var opp: Dictionary = gs.lutas.adversario(str(d.anchor_opponent))
		if not opp.is_empty():
			base = [float(opp.strength), float(opp.agility), float(opp.endurance)]
	var s := float(d.attr_share)
	return [float(base[0]) * s, float(base[1]) * s, float(base[2]) * s]


## Chamada por `_reiniciar_campanha` (depois de zerar e dos efeitos de início): põe a campanha no local do degrau.
## Sem cena, sem marco de 1ª chegada, sem dinheiro. Grava `gs.start_nivel` (vai para `career.start_level`).
func aplicar_inicio_adiantado() -> void:
	gs.start_nivel = 0
	var nivel := nivel_de_inicio()
	var d := _degrau(nivel)
	if d.is_empty() or gs.academia.local(str(d.location)).is_empty():
		return
	gs.start_nivel = nivel
	gs.local_id = str(d.location)
	if gs.permanente.arts_unlocked.is_empty() and not gs.academia.artes.is_empty():
		gs.permanente["arts_unlocked"] = gs.academia.ids_artes_iniciais()
	for ap in gs.dados.aparelhos:  # só os de toda carreira (o da arte entra na escolha da arte)
		if not gs.aparelho_montado(str(ap.id)):
			gs.aparelhos_montados_ids.append(str(ap.id))
		gs.niveis_melhoria[ap.id] = mini(int(d.apparatus_level), ap.upgrades.size())
	var a := atributos_do_degrau(d)
	gs.atributos["strength"] = a[0]
	gs.atributos["agility"] = a[1]
	gs.atributos["endurance"] = a[2]
	gs._reforcos.aplicar_chegada(false)  # Parceiros da academia (nó gym_sparring_crew) já no começo
	gs._academia._atualizar_passiva()
	gs._chave_melhor = ""


## Chamada por `escolher_arte`: no degrau com `art_apparatus`, o aparelho da arte já vem montado (nível 0, sem caixa nem foco novo).
func montar_aparelho_da_arte() -> void:
	var d := _degrau(gs.start_nivel)
	if d.is_empty() or not bool(d.art_apparatus):
		return
	for ap in gs.dados.aparelhos_arte:
		if str(ap.art) == gs.arte_id and not gs.aparelho_montado(str(ap.id)):
			gs.aparelhos_montados_ids.append(str(ap.id))


## Vitória sobre o adversário âncora de algum degrau: grava os atributos atuais (sem AQUECIDO) em `permanent.start_attrs[local]`.
## Sem salvar: quem chama salva no mesmo save da vitória. Sobrescreve a cada vitória.
func registrar_ancora(opp_id: String) -> void:
	for d in _degraus():
		if str(d.anchor_opponent) != opp_id:
			continue
		if not (gs.permanente.get("start_attrs", null) is Dictionary):
			gs.permanente["start_attrs"] = {}
		var a: Array = gs._luta._atributos_cru()
		gs.permanente["start_attrs"][str(d.location)] = [float(a[0]), float(a[1]), float(a[2])]


## `career.start_level` (opcional, 0..2): nunca passa do que os nós comprados dão (com aviso). Chamada ao carregar, com o permanent já pronto.
func validar_carreira(c: Dictionary) -> void:
	gs.start_nivel = 0
	var bruto = c.get("start_level", 0)
	if typeof(bruto) != TYPE_INT and typeof(bruto) != TYPE_FLOAT:
		return
	var n := int(bruto)
	if n <= 0:
		return
	var teto := degraus_comprados()
	if n > teto:
		gs._avisar("Campanha salva começou num degrau não comprado (%d): ajustado para %d." % [n, teto])
		n = teto
	gs.start_nivel = n


## `permanent.start_attrs`: {local: [F, A, R]}, números finitos >= 0, local conhecido. Entrada ruim é removida, com aviso; vazio nem é gravado.
func _validar_start_attrs(p: Dictionary, r: Dictionary) -> void:
	var bruto = p.get("start_attrs", null)
	if bruto == null:
		return
	var saida := {}
	if bruto is Dictionary:
		for k in bruto:
			var v = bruto[k]
			var ok: bool = v is Array and v.size() == 3 and not gs.academia.local(str(k)).is_empty()
			if ok:
				for x in v:
					if (typeof(x) != TYPE_FLOAT and typeof(x) != TYPE_INT) or not is_finite(float(x)) or float(x) < 0.0:
						ok = false
			if ok:
				saida[str(k)] = [float(v[0]), float(v[1]), float(v[2])]
			else:
				gs._avisar("Força de começo salva inválida ('%s'): removida." % str(k))
	else:
		gs._avisar("Força de começo salva inválida: removida.")
	if not saida.is_empty():
		r["start_attrs"] = saida


## `a` vem antes de `b` (ou é o mesmo) na ordem dos locais? Só vale para quem nasceu adiantado (`_local_permite` confere `start_nivel`).
func local_ate(a: String, b: String) -> bool:
	var i := -1
	var j := -1
	for k in gs.academia.locais.size():
		if gs.academia.locais[k].id == a:
			i = k
		if gs.academia.locais[k].id == b:
			j = k
	return i >= 0 and j >= 0 and i <= j


## O local atual está dentro do que a campanha adiantou (índice <= o do degrau)? Então ele vale mesmo sem o cinturão nesta campanha.
func local_adiantado(local: String) -> bool:
	var d := _degrau(gs.start_nivel)
	if d.is_empty():
		return false
	var i := -1
	var j := -1
	for k in gs.academia.locais.size():
		if gs.academia.locais[k].id == local:
			i = k
		if gs.academia.locais[k].id == d.location:
			j = k
	return i >= 0 and j >= 0 and i <= j


# ---------------------------------------------------------------- 9c2: leituras para a UI
## Degrau de um nó `start_location` (o n-ésimo desses nós na árvore = degrau n): {level, location, location_name, node_id, share_pct,
## apparatus_level, art_apparatus, anchor_opponent, anchor_name}; {} se não é nó de degrau.
func degrau_do_no(node_id: String) -> Dictionary:
	var k := 0
	for n in gs.lutas.arvore:
		if n.effect_type != "start_location":
			continue
		k += 1
		if str(n.id) == node_id:
			return _info_degrau(k, node_id)
	return {}


func _info_degrau(nivel: int, node_id: String) -> Dictionary:
	var d := _degrau(nivel)
	if d.is_empty():
		return {}
	var opp: Dictionary = gs.lutas.adversario(str(d.anchor_opponent))
	var reg = gs.permanente.get("start_attrs", {}).get(str(d.location), null)
	return {"level": nivel, "location": str(d.location), "location_name": str(gs.academia.local(str(d.location)).get("name", "")),
		"node_id": node_id, "share_pct": int(round(100.0 * float(d.attr_share))), "apparatus_level": int(d.apparatus_level),
		"art_apparatus": bool(d.art_apparatus), "anchor_opponent": str(d.anchor_opponent), "anchor_name": str(opp.get("name", "")),
		"has_record": reg is Array and reg.size() == 3, "attrs_next": atributos_do_degrau(d),
		"text": gs.texto_ui("start_ahead_card_" + str(d.location), ""), "bought": nivel <= degraus_comprados()}


## A escada inteira para a árvore: [{level, ...}] na ordem dos degraus (cada item como em `degrau_do_no`, com `bought`).
func degraus() -> Array:
	var r: Array = []
	var k := 0
	for n in gs.lutas.arvore:
		if n.effect_type != "start_location":
			continue
		k += 1
		var i := _info_degrau(k, str(n.id))
		if not i.is_empty():
			r.append(i)
	return r


## A campanha atual começou adiantada? {} se não; senão {level, max_level, location, location_name, share_pct, apparatus_level,
## art_apparatus, text ("COMEÇA NA ACADEMIA")}.
func comeco_adiantado() -> Dictionary:
	var d := _degrau(gs.start_nivel)
	if d.is_empty():
		return {}
	return {"level": gs.start_nivel, "max_level": _teto_degrau(), "location": str(d.location),
		"location_name": str(gs.academia.local(str(d.location)).get("name", "")), "share_pct": int(round(100.0 * float(d.attr_share))),
		"apparatus_level": int(d.apparatus_level), "art_apparatus": bool(d.art_apparatus),
		"text": gs.texto_ui("start_ahead_card_" + str(d.location), "")}
