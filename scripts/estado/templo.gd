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
	if not (typeof(p.get("temple_reached", false)) == TYPE_BOOL and p.get("temple_reached", false)):
		return
	if int(r.get("world_belts", 0)) < 1:
		gs._avisar("Templo alcançado sem o Cinturão Mundial na linhagem: descartado.")
		return
	r["temple_reached"] = true
	r["temple_campaign"] = maxi(1, gs._inteiro_valido(p.get("temple_campaign", 0), 1.0e9))
