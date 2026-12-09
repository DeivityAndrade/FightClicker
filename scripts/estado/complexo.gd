extends RefCounted
## Fase 8b2: Complexo Pico Azul (local 4, `elite`): mudança com o cinturão nacional, Comissão técnica e seus 5 reforços, 6ª melhoria dos
## aparelhos, região ELITE da árvore, respeito do James (fim do Arco 4) e cartaz assinado.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.
## Dados: data/elite.json (lido por EliteData; o local em locations.json; a região e os nós da árvore pelo FightData). Design: docs/fases/fase8b2-design.md.
## Padrão do centro (8a2): os geradores e as melhorias do complexo entram nas listas de `gs.centro` (location "elite"), os reforços em
## `gs.dados.reforcos`; assim loja, produção, save e textos de sempre já os conhecem. Antes do 1º cinturão nacional nada daqui existe.

var gs: EstadoJogo  # o GameState (autoload)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- dados e local
## Chamada em `inicializar` depois de ler center.json e elite.json: junta o conteúdo do complexo ao do centro. Sem o centro, sem complexo.
func absorver() -> void:
	var e: EliteData = gs.elite
	if not e.ativo:
		return
	if not gs.centro.ativo:
		e.ativo = false
		return
	for g in e.geradores:
		gs.centro.geradores.append(g)
	for ap_id in e.melhorias:
		if not gs.centro.melhorias.has(ap_id):
			gs.centro.melhorias[ap_id] = []
		gs.centro.melhorias[ap_id].append_array(e.melhorias[ap_id])
	gs.dados.reforcos.append_array(e.reforcos)


## 9c1: "do complexo em diante" (o templo também não tem Ronda nem Ringue: o complexo e o templo são a volta da vitória).
func no_complexo() -> bool:
	return gs.elite.ativo and gs._reforcos.local_alcanca(gs.elite.local)


## Chamada por mudar() com o local já trocado: na chegada ao complexo abre a região ELITE (1ª vez da linhagem) e grava o marco
## `elite_arrival` (sem salvar: quem chama salva no mesmo save da mudança). true se chegou ao complexo agora.
func ao_mudar_para(local: String) -> bool:
	if not gs.elite.ativo or local != gs.elite.local:
		return false
	if not bool(gs.permanente.get("elite_reached", false)):
		gs.permanente["elite_reached"] = true
		gs.permanente["elite_campaign"] = gs.numero_carreira()
	gs._escola._gravar_marco("elite_arrival", {}, false)
	return true


# ---------------------------------------------------------------- respeito do James (§5)
func _cfg() -> Dictionary:
	return gs.elite.respeito if gs.elite.ativo else {}


## O James já reconheceu a escola (marco gravado)? Falas `rival_jr_*` e cartaz assinado valem a partir daí.
func respeitado() -> bool:
	var c := _cfg()
	return not c.is_empty() and gs._escola.marco(str(c.milestone))


## O respeito sai AGORA se a escola vencer o James preparado? (complexo já alcançado numa campanha ANTERIOR, marco ainda não gravado.)
func respeito_devido(opp: Dictionary) -> bool:
	var c := _cfg()
	if c.is_empty() or respeitado() or not bool(gs.permanente.get("elite_reached", false)):
		return false
	if str(opp.get("id", "")) != str(c.opponent):
		return false
	return gs.numero_carreira() > int(gs.permanente.get("elite_campaign", 0))


## Dados fixos do respeito para a tela: {lines [ids], falas [{id, speaker, text}], balloon_seconds, max_seconds} ({} sem o dado).
func respeito_info() -> Dictionary:
	var c := _cfg()
	if c.is_empty():
		return {}
	var falas: Array = []
	for id in c.lines:
		var l: Dictionary = gs.dialogos.linha(str(id))
		if not l.is_empty():
			falas.append({"id": str(l.id), "speaker": str(l.speaker), "text": gs.dialogos.texto_balao(l)})
	return {"lines": falas.map(func(f: Dictionary) -> String: return str(f.id)), "falas": falas,
		"balloon_seconds": float(c.balloon_seconds), "max_seconds": float(c.max_seconds)}


## Em lutar() (vitória sobre o James preparado, ANTES do salvar): grava o marco e `escola.rival.respect_campaign` AGORA (fechar o jogo
## no meio dos balões não repete) e devolve o respeito para a tela. {} se não é a hora.
func gravar_respeito(opp: Dictionary) -> Dictionary:
	if not respeito_devido(opp):
		return {}
	var info := respeito_info()
	if info.is_empty() or info.falas.is_empty():
		return {}
	gs._escola._gravar_marco(str(_cfg().milestone), {}, false)
	if not gs.escola.has("rival"):
		gs.escola["rival"] = {"met": 0, "school_wins": 0, "james_wins": 0}
	gs.escola["rival"]["respect_campaign"] = gs.numero_carreira()
	return info


## Cartaz assinado do complexo: {spot, text, hover} depois do respeito; {} antes.
func cartaz_do_james() -> Dictionary:
	if not respeitado():
		return {}
	var p: Dictionary = _cfg().poster
	return {"spot": str(p.spot), "text": gs.dialogos.texto_objeto(str(p.text_key)), "hover": gs.dialogos.texto_objeto(str(p.hover_key))}


# Grupos de fala: antes do respeito os de sempre; depois, `rival_jr_*` (nacional e regional).
## Prefixo da apresentação do James NACIONAL. `situacao` = first | studied | changed.
func prefixo_intro_nacional(situacao: String) -> String:
	if not respeitado():
		return "rival_jn_intro_" + situacao
	return "rival_jr_intro_studied" if situacao == "studied" else "rival_jr_intro"


## Prefixo da apresentação do James REGIONAL (`padrao` = o de sempre).
func prefixo_intro_regional(padrao: String) -> String:
	return "rival_jr_intro" if respeitado() else padrao


## Id da fala de depois com respeito ("" se ainda não há respeito ou a linha não existe). `ganhou` = o jogador venceu; `primeira` = 1º encontro.
func id_depois_respeito(ganhou: bool, primeira: bool) -> String:
	if not respeitado():
		return ""
	var id := "rival_jr_after_%s%s_1" % ["lose" if ganhou else "win", "" if primeira else "_many"]
	return id if not gs.dialogos.linha(id).is_empty() else ""


# ---------------------------------------------------------------- save
## Save com career.location "elite" sem o cinturão nacional (escada antes do fim): volta para o centro, com aviso; Comissão zerada,
## reforços dela descartados e a 6ª melhoria volta a 5 (o complexo não existe para esse save).
func corrigir_local_sem_cinturao() -> void:
	if not gs.elite.ativo or gs.local_id != gs.elite.local or gs.cinturao_nacional() or gs._templo.local_adiantado(gs.local_id):  # 9c2: idem
		return
	var i := 0
	for k in gs.academia.locais.size():
		if gs.academia.locais[k].id == gs.local_id:
			i = k
	gs.local_id = str(gs.academia.locais[maxi(0, i - 1)].id)
	gs._avisar("Save no complexo sem o Cinturão Nacional: voltou para '%s'." % gs.local_id)
	for g in gs.elite.geradores:
		gs.geradores.erase(g.id)
	for r in gs.elite.reforcos:
		gs.reforcos_comprados.erase(r.id)
	for ap in gs.dados.todos_aparelhos():
		var teto: int = ap.upgrades.size() + gs._centro.extras_validas(str(ap.id)).size()
		gs.niveis_melhoria[ap.id] = mini(int(gs.niveis_melhoria.get(ap.id, 0)), teto)
	gs._academia._atualizar_passiva()


## permanent.elite_reached e elite_campaign (só gravados quando verdadeiro). Nó `elt_*` comprado liga o campo mesmo que ele tenha se perdido.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var chegou: bool = typeof(p.get("elite_reached", false)) == TYPE_BOOL and p.get("elite_reached", false)
	for id in r.get("skill_nodes", []):
		if str(gs.lutas.no_da_arvore(str(id)).get("lock", "")) == "elite":
			chegou = true
	if chegou:
		r["elite_reached"] = true
		r["elite_campaign"] = gs._inteiro_valido(p.get("elite_campaign", 0), 1.0e9)


## school.rival.respect_campaign (plano; só gravado quando > 0). `b` = bruto do save, `rv` = o validado, que recebe o campo.
func validar_rival(b: Variant, rv: Dictionary) -> void:
	var c: int = gs._inteiro_valido(b.get("respect_campaign", 0), 1.0e9) if b is Dictionary else 0
	if c > 0:
		rv["respect_campaign"] = c
