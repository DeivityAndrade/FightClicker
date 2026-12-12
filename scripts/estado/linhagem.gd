extends RefCounted
## Fase 9a2: segunda arte (plano B na luta), mentor que ensina, prévia honesta do plano B e save da 2ª arte.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas têm repasse no GameState. Dados: data/linhagem.json (`gs.linhagem`).
## Regra (docs/fases/fase9a-design.md §2.1): o plano B é só QUAL passiva vai para o motor. Sem conta nova na luta.

var gs: EstadoJogo  # o GameState (autoload)
var _cache: Dictionary = {}  # decisão por (atributos, adversário, tática, 2ª arte, força): true = plano B


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- liberação e força
## Dados lidos e a região LINHAGEM existe na árvore.
func ativa() -> bool:
	return gs.linhagem != null and gs.linhagem.ativo


## Nó `lin_mentor` comprado: a janela da arte oferece a 2ª arte (vale na próxima chegada à academia).
func segunda_arte_liberada() -> bool:
	return ativa() and gs._arvore.tem_no("lin_mentor")


## 10c2: a arte do Gato Preto (O LENÇOL) existe nos dados e o jogador já venceu O Visitante (`night_final.won >= requires`, derivado:
## nada gravado à parte). Sem isso a 3ª escolha não existe.
func gato_preto_liberada() -> bool:
	if not ativa() or gs.linhagem.black_cat.is_empty() or not gs._final.ligado():
		return false
	return int(gs._final._ficha().won) >= int(gs.linhagem.black_cat.won)


## O id da arte do Gato Preto ("" sem o bloco nos dados).
func id_gato() -> String:
	return str(gs.linhagem.black_cat.get("id", "")) if ativa() else ""


func e_gato(arte: String) -> bool:
	return arte != "" and arte == id_gato()


## A passiva 1 de uma arte para o plano B (a do Gato Preto vem de `black_cat_art`). {} se não existe.
func passiva_da_arte(arte: String) -> Dictionary:
	if e_gato(arte):
		return gs.linhagem.black_cat.passive.duplicate(true)
	var a := gs.academia.arte(arte)
	return a.get("passive", {}).duplicate(true) if not a.is_empty() else {}


## Aviso único `night_final_art_notice` (marco da escola). `aviso_arte()` = {id, text} enquanto a arte está liberada e o aviso
## não foi visto; {} depois. A janela de prêmio do FIM DA LENDA grava o marco na hora; o Esconderijo o mostra até `aviso_arte_visto()`.
func aviso_arte() -> Dictionary:
	if not gato_preto_liberada():
		return {}
	var id := str(gs.linhagem.black_cat.get("notice", ""))
	if id == "" or gs.marco(id):
		return {}
	return {"id": id, "text": gs.texto_ui(id, "")}


func aviso_arte_visto(salvar_agora: bool = true) -> void:
	var a := aviso_arte()
	if not a.is_empty():
		gs._escola._gravar_marco(str(a.id), {}, salvar_agora)


## Força do plano B: base + soma dos nós `plan_b_bonus` ativos, até o teto (0,6 -> 0,7 -> 0,8).
func mult_plano_b() -> float:
	return minf(gs.linhagem.max_mult, gs.linhagem.base_mult + gs._arvore._b("plan_b_bonus"))


## O motor do plano B (passiva 1 da 2ª arte, campos enfraquecidos; sem o extra dos nós de arte). null sem 2ª arte.
## Chamado por `_academia._atualizar_passiva()`.
func refazer_motor_b() -> void:
	_cache.clear()
	gs.motor_b = null
	if not ativa() or gs.segunda_arte == "" or gs.arte_id == "":
		return
	var P: Dictionary = passiva_da_arte(gs.segunda_arte)
	if P.is_empty():
		return
	var m := mult_plano_b()
	for campo in gs.linhagem.campos.get(str(P.type), []):
		if P.has(campo):
			P[campo] = float(P[campo]) * m
	var mb := Luta.new(gs.lutas)
	mb.passiva = P
	mb.extra_passiva = 0.0
	gs.motor_b = mb


# ---------------------------------------------------------------- a regra do plano B
## Trava ATIVA sobre o jeito `tipo`: a entrada existe E algum multiplicador dela é < 1 (um ×1,25 ajuda, não trava).
## A mesma função vale para o plano B, o "ATRAPALHA" da prévia e os sinais da luta.
func trava_ativa(pv: Variant, tipo: String) -> bool:
	if not (pv is Dictionary) or tipo == "":
		return false
	var locks = pv.get("locks", {})
	if not (locks is Dictionary) or not (locks.get(tipo, null) is Dictionary):
		return false
	for k in locks[tipo]:
		if float(locks[tipo][k]) < 1.0:
			return true
	return false


func _tem_entrada(pv: Variant, tipo: String) -> bool:
	return pv is Dictionary and pv.get("locks", {}) is Dictionary and pv.get("locks", {}).has(tipo)


func _passiva_dele(adv: Array) -> Dictionary:
	return adv[3] if adv.size() > 3 and adv[3] is Dictionary else {}


func _tipo_principal() -> String:
	return str(gs.motor.passiva.get("type", ""))


func _tipo_b() -> String:
	return str(gs.motor_b.passiva.get("type", "")) if gs.motor_b != null else ""


## Só a parte da trava: tem 2ª arte, ele trava o SEU jeito e não tem entrada nenhuma para o jeito do plano B.
func usa_b(adv: Array) -> bool:
	if gs.motor_b == null:
		return false
	var pv := _passiva_dele(adv)
	return _tipo_principal() != "" and trava_ativa(pv, _tipo_principal()) and not _tem_entrada(pv, _tipo_b())


## Ele trava os dois jeitos (campeão nacional, Açougueiro): o plano B não entra.
func trava_os_dois(adv: Array) -> bool:
	if gs.motor_b == null:
		return false
	var pv := _passiva_dele(adv)
	return trava_ativa(pv, _tipo_principal()) and _tem_entrada(pv, _tipo_b())


## O motor que vale contra `adv` na tática `tatica`: o plano B só com a trava E só se a chance dele (sementes da prévia) for MAIOR
## que a da principal (empate = principal). `jog` = atributos da conta (vazio = os da luta, com AQUECIDO).
func motor_para(adv: Array, tatica: String, jog: Array = []) -> Luta:
	if not usa_b(adv):
		return gs.motor
	if jog.is_empty():
		jog = gs._luta._atributos_array()
	var chave := "%s|%s|%s|%s|%s" % [str(jog), str(adv), tatica, gs.segunda_arte, str(mult_plano_b())]
	if not _cache.has(chave):
		if _cache.size() > 200:
			_cache.clear()
		_cache[chave] = gs.motor_b.chance(jog, adv, tatica) > gs.motor.chance(jog, adv, tatica)
	return gs.motor_b if _cache[chave] else gs.motor


## O motor de uma luta já gravada: o `plan_b` salvo manda (a regra pode ter mudado de lá para cá).
func motor_da_luta(luta: Dictionary) -> Luta:
	return gs.motor_b if bool(luta.get("plan_b", false)) and gs.motor_b != null else gs.motor


func tipo_da_luta(luta: Dictionary) -> String:
	return str(motor_da_luta(luta).passiva.get("type", ""))


## Resumo do plano B contra `adv` ({} sem 2ª arte ou quando nada se aplica): {art, type, name, mult, line, both_locked}.
## `both_locked` true = ele trava os dois jeitos (a linha vira "ELE TRAVA OS DOIS JEITOS").
func plano_b_info(adv: Array) -> Dictionary:
	if gs.motor_b == null:
		return {}
	if trava_os_dois(adv):
		return {"art": gs.segunda_arte, "both_locked": true, "line": gs.texto_ui("plan_b_both_locked", "ELE TRAVA OS DOIS JEITOS")}
	if not usa_b(adv):
		return {}
	var nome := gs.texto_ui("passive_%s_name" % gs.segunda_arte, str(gs.academia.arte(gs.segunda_arte).get("name", ""))).to_upper()
	return {"art": gs.segunda_arte, "type": _tipo_b(), "name": nome, "mult": mult_plano_b(), "both_locked": false,
		"line": gs.preencher(gs.texto_ui("plan_b_preview_line", "PLANO B: {passiva}"), {"passiva": nome})}


## Chaves da prévia (só com 2ª arte): plan_b (a tática escolhida usa o plano B), plan_b_art, plan_b_name, plan_b_line,
## plan_b_both_locked, plan_b_tactics ({tática: bool}), plan_b_win_line. `por_tatica` = {tática: true se o motor usado foi o B}.
func chaves_previa(adv: Array, por_tatica: Dictionary, tatica: String) -> Dictionary:
	if gs.segunda_arte == "" or gs.motor_b == null:
		return {}
	var info := plano_b_info(adv)
	var ligado := bool(por_tatica.get(tatica, false))
	var r := {"plan_b": ligado, "plan_b_art": gs.segunda_arte, "plan_b_tactics": por_tatica.duplicate(),
		"plan_b_both_locked": bool(info.get("both_locked", false)),
		"plan_b_line": str(info.get("line", "")) if (ligado or bool(info.get("both_locked", false))) else "",
		"plan_b_name": str(info.get("name", ""))}
	if ligado:
		r["art_fight_text"] = gs.texto_passiva(gs.segunda_arte, 1)  # o cartão da passiva é o do plano B
	return r


# ---------------------------------------------------------------- mentor e escolha da 2ª arte
## A entrada do roster que ensina `arte`: a de mais vitórias (empate: a mais recente). {} se nenhuma.
func mentor_da_arte(arte: String) -> Dictionary:
	var melhor := {}
	for e in gs.escola.get("roster", []):
		if str(e.get("art", "")) != arte or arte == "":
			continue
		if melhor.is_empty() or int(e.get("wins", -1)) >= int(melhor.get("wins", -1)):
			melhor = e
	return melhor.duplicate(true)


func _artes_com_mentor(arte_id: String) -> Array:
	var r: Array = []
	for a in gs.academia.artes:
		if a.id != arte_id and a.id in gs.permanente.get("arts_unlocked", []) and not a.get("passive", {}).is_empty() \
				and not mentor_da_arte(str(a.id)).is_empty():
			r.append(a)
	return r


## A 2ª arte pré-marcada para `arte_id`: a última escolhida, se ainda vale ("" = nenhuma).
func segunda_padrao(arte_id: String) -> String:
	var ultima := str(gs.permanente.get("last_second_art", ""))
	for a in _artes_com_mentor(arte_id):
		if a.id == ultima:
			return ultima
	if e_gato(ultima) and gato_preto_liberada():  # 10c2: a 3ª escolha também pode ser a pré-marcada
		return ultima
	return ""


## Opções da fileira "2ª ARTE" da janela da arte, para a principal `arte_id`: [{id, name, mentor_name, mentor_campaign, mentor_look,
## taught_by (texto "ENSINA: nome"), passive_name, selected}]. [] sem o nó, ou sem mentor de outra arte (a UI mostra `second_art_no_mentor`).
func segundas_artes_para(arte_id: String) -> Array:
	var r: Array = []
	if not segunda_arte_liberada():
		return r
	var padrao := segunda_padrao(arte_id)
	var dica: Dictionary = gs._templo.dica_da_escolha(arte_id)  # 9c1: etiqueta "CONTRA O POSTE" (só texto)
	for a in _artes_com_mentor(arte_id):
		var m := mentor_da_arte(str(a.id))
		r.append({"id": str(a.id), "name": str(a.name), "mentor_name": str(m.get("name", "")), "mentor_campaign": int(m.get("campaign", 0)),
			"mentor_look": m.get("look", null), "mentor_kind": str(m.get("kind", "")),
			"taught_by": gs.preencher(gs.texto_ui("second_art_taught_by", "ENSINA: {nome}"), {"nome": str(m.get("name", "")).to_upper()}),
			"passive_name": gs.texto_ui("passive_%s_name" % a.id, str(a.name)), "selected": a.id == padrao}.merged(
			{"bento_tip": true, "bento_tip_tag": gs._templo.texto_etiqueta()} if not dica.is_empty() and str(dica.art) == str(a.id) else {}))
	if gato_preto_liberada():  # 10c2: 3ª escolha, "ENSINA: O CAPUZ" (sem mentor do roster, sem fala)
		var b: Dictionary = gs.linhagem.black_cat
		r.append({"id": str(b.id), "name": gs.texto_ui(str(b.name_text), "GATO PRETO"), "mentor_name": gs.texto_ui(str(b.teacher_text), "O CAPUZ"),
			"mentor_campaign": 0, "mentor_look": null, "mentor_kind": "black_cat", "icon": str(b.icon), "black_cat": true,
			"taught_by": gs.preencher(gs.texto_ui("second_art_taught_by", "ENSINA: {nome}"), {"nome": gs.texto_ui(str(b.teacher_text), "O CAPUZ").to_upper()}),
			"passive_name": gs.texto_ui("passive_%s_name" % b.id, "O LENÇOL"), "selected": str(b.id) == padrao})
	return r


## Resolve o argumento `segunda` de `escolher_arte`: "auto" = a última válida, "" = nenhuma, id = essa. {ok, id}; ok false = inválida.
func resolver_segunda(arte_id: String, segunda: String) -> Dictionary:
	if segunda == "":
		return {"ok": true, "id": ""}
	if segunda == "auto":
		return {"ok": true, "id": segunda_padrao(arte_id) if segunda_arte_liberada() else ""}
	for o in segundas_artes_para(arte_id):
		if o.id == segunda:
			return {"ok": true, "id": segunda}
	return {"ok": false, "id": ""}


## Chamado por `escolher_arte` (já com a escolha aceita): grava a 2ª arte, lembra para a próxima e pede a fala do mentor (1ª vez da arte).
func aplicar_escolha(segunda_id: String) -> void:
	gs.segunda_arte = segunda_id
	if segunda_arte_liberada():
		gs.permanente["last_second_art"] = segunda_id


func _marco_fala(arte: String) -> String:
	return "second_art_%s_taught" % arte


## Arte cuja fala do mentor ainda não passou ("" = nada a mostrar). A UI mostra depois do ESCOLHER e chama `fala_mentor_dita(arte)`.
func fala_mentor_pendente() -> String:
	var a := gs.segunda_arte
	if a == "" or gs.marco(_marco_fala(a)) or not gs.linhagem.mentor_lines.has(a):
		return ""
	return a


## A fala passou (ou foi pulada): grava o marco e salva.
func fala_mentor_dita(arte: String) -> void:
	if arte != "":
		gs._escola._gravar_marco(_marco_fala(arte), {}, true)


## A fala do mentor: {art, mentor {name, campaign, kind, look}, lines [{id, text}], line_seconds, max_seconds, voice}. {} se a arte não tem mentor/falas.
func fala_mentor(arte: String) -> Dictionary:
	var m := mentor_da_arte(arte)
	var ids: Array = gs.linhagem.mentor_lines.get(arte, [])
	if m.is_empty() or ids.is_empty():
		return {}
	var falas: Array = []
	for id in ids:
		falas.append({"id": str(id), "text": gs.preencher(gs.texto_ui(str(id), ""), {"discipulo": gs.nome_lutador()})})
	return {"art": arte, "mentor": {"name": str(m.get("name", "")), "campaign": int(m.get("campaign", 0)), "kind": str(m.get("kind", "")),
		"look": m.get("look", null)}, "lines": falas, "line_seconds": gs.linhagem.mentor_line_seconds, "max_seconds": gs.linhagem.mentor_max_seconds,
		"voice": gs._honra.voz_do_mentor(str(m.get("kind", "disciple")), int(m.get("campaign", 0)))}


## Mural: a entrada que ensina a arte (só com o nó): {teaches: true, teaches_text: "ENSINA BOXE"}; {} nos outros casos.
func marca_do_mural(entrada: Dictionary) -> Dictionary:
	var arte := str(entrada.get("art", ""))
	if not segunda_arte_liberada() or arte == "":
		return {}
	var m := mentor_da_arte(arte)
	if m.is_empty() or int(m.get("campaign", -1)) != int(entrada.get("campaign", -2)):
		return {}
	return {"teaches": true, "teaches_text": gs.preencher(gs.texto_ui("mural_teaches", "ENSINA {ARTE}"), {"ARTE": gs.nome_arte(arte).to_upper()})}


# ---------------------------------------------------------------- save (tudo opcional)
## career.second_art, 1ª parte (antes da escola): arte conhecida, liberada, ≠ principal, com a principal e com o nó. Senão vira "" (aviso).
func validar_carreira(c: Dictionary) -> void:
	gs.segunda_arte = ""
	var bruto = c.get("second_art", "")
	if not (bruto is String) or bruto == "":
		return
	var s: String = bruto
	var arte_ok: bool = gato_preto_liberada() if e_gato(s) else (not gs.academia.arte(s).is_empty() and s in gs.permanente.get("arts_unlocked", []))  # 10c2: O LENÇOL só com o Visitante vencido
	if not ativa() or gs.arte_id == "" or s == gs.arte_id or not arte_ok \
			or not (bool(gs.permanente.get("skill_nodes", []).has("lin_mentor"))):
		gs._avisar("Segunda arte salva inválida ('%s'): removida." % s)
		return
	gs.segunda_arte = s


## 2ª parte (depois da escola): precisa de um mentor daquela arte no roster. Refaz o motor B.
func validar_mentor() -> void:
	if gs.segunda_arte != "" and not e_gato(gs.segunda_arte) and mentor_da_arte(gs.segunda_arte).is_empty():
		gs._avisar("Segunda arte salva sem mentor no mural ('%s'): removida." % gs.segunda_arte)
		gs.segunda_arte = ""
	gs._academia._atualizar_passiva()


## Vitórias sobre O Visitante em um `permanent` já validado (a validação roda antes de `gs.permanente` mudar).
func _won_final(p: Dictionary) -> int:
	var w = p.get("black_cat", {}).get("world", {}) if p.get("black_cat", {}) is Dictionary else {}
	var f = w.get("night_final", {}) if w is Dictionary else {}
	return int(f.get("won", 0)) if f is Dictionary else 0


## permanent.last_second_art: só entra com uma arte conhecida (senão a chave nem existe).
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var v = p.get("last_second_art", "")
	if v is String and v != "" and (not gs.academia.arte(v).is_empty() or (e_gato(v) and _won_final(r) >= int(gs.linhagem.black_cat.get("won", 1)))):
		r["last_second_art"] = v
