extends RefCounted
## Ronda 2a1: brigas de beco (Esconderijo, Dossiê, aproximação, prévia, luta da noite, estilos).
## Design: docs/fases/ronda2a-design.md; contrato com a UI: docs/fases/ronda2a-contrato.md; números: data/ronda.json -> nights.alley.
## Trabalha nas variáveis do GameState (`gs`); as funções públicas continuam em GameState como repasses.
## Sorteio: SÓ `_rng_ronda` (ciclos da aproximação e a semente da luta). Nunca `rng`, `_rng_evento`, `_rng_fala`, `_rng_sucessao`, `_rng_treino`.
## Save: só `permanent.black_cat.alley` (opcional) e a lenda/contadores que a Ronda já grava. Tudo numa gravação só, ao apertar LUTAR.

const _TETO := 1000000000

var gs: EstadoJogo  # o GameState (autoload)
var _mapa_arte: Dictionary = {}  # cache de by_data_id.alley_fight
var _b: Dictionary = {}  # noite de briga em andamento (só em memória): {bandit, fase, approach, challenge_only, revenge, previa}


func _init(g: EstadoJogo) -> void:
	gs = g


func _cfg() -> RondaData:
	return gs.ronda_cfg


func _noite() -> Dictionary:
	return _cfg().noites.get("alley", {})


func _bandidos() -> Array:
	return _noite().get("bandits", [])


func bandido(id: String) -> Dictionary:
	for b in _bandidos():
		if str(b.id) == id:
			return b
	return {}


# ---------------------------------------------------------------- o chefe (2a2): mesmo formato do bandido, com extras
func _chefe() -> Dictionary:
	return _noite().get("boss", {})


func chefe_id() -> String:
	return str(_chefe().get("id", ""))


## Bandido ou chefe pelo id ({} se não existe). O resto do módulo trata os dois do mesmo jeito.
func alvo(id: String) -> Dictionary:
	var b := bandido(id)
	if b.is_empty() and id != "" and id == chefe_id():
		return _chefe()
	if b.is_empty():
		var rg := lutador_ringue(id)  # 8b3: o Ringue da Lua usa a mesma noite
		return rg if not rg.is_empty() else gs._mundo.alvo(id)  # 10a: a chave mundial também (com as pistas aplicadas)
	return b


# ---------------------------------------------------------------- o Ringue da Lua (8b3): lutadores da chave
func _ringue_noite() -> Dictionary:
	return _cfg().noites.get("ringue", {})


## O bloco de dados da noite pelo tipo ("ringue" | "world" | "alley").
func _noite_de(tipo: String) -> Dictionary:
	return _ringue_noite() if tipo == "ringue" else (gs._mundo.noite() if tipo == "world" else _noite())


## O lutador do Ringue ({} se não existe; o 3º degrau escondido não luta, então também é {}).
func lutador_ringue(id: String) -> Dictionary:
	if id == "":
		return {}
	for f in _ringue_noite().get("fighters", []):
		if str(f.id) == id and not bool(f.get("hidden", false)):
			return f
	return {}


func e_ringue(id: String) -> bool:
	return not lutador_ringue(id).is_empty()


func e_mundo(id: String) -> bool:
	return gs._mundo.e_mundo(id)


## O tipo da noite de um lutador: "ringue" | "world" | "alley" (o chefe também é "alley").
func tipo_noite(id: String) -> String:
	return "ringue" if e_ringue(id) else ("world" if e_mundo(id) else "alley")


## Em que bloco do save mora a ficha: "ringue" | "world" | "boss" | "alley".
func _chave_save(id: String) -> String:
	return "ringue" if e_ringue(id) else ("world" if e_mundo(id) else ("boss" if e_chefe(id) else "alley"))


## permanent.black_cat.ringue (8b3): {lutador: {won, lost, first_win_campaign, challenge}}, opcional.
func _ringue_save() -> Dictionary:
	var d = gs.permanente.get("black_cat", {})
	var a = d.get("ringue", {}) if d is Dictionary else {}
	return a if a is Dictionary else {}


func _bloco_save(id: String) -> Dictionary:
	match _chave_save(id):
		"ringue":
			return _ringue_save()
		"world":
			return gs._mundo.bloco_save()
		"boss":
			return _boss_save()
	return _alley()


func e_chefe(id: String) -> bool:
	return id != "" and id == chefe_id()


func zerar() -> void:
	_b = {}


## VOLTAR (fim da tela de prêmio ou trava de 120 s): a noite acabou.
func encerrar() -> void:
	var havia := not _b.is_empty()
	_b = {}
	if havia:
		gs.briga_mudou.emit("")


func _t(chave: String, padrao: String = "") -> String:
	return gs.texto_ui(chave, padrao)


# ---------------------------------------------------------------- save: permanent.black_cat.alley
func _alley() -> Dictionary:
	var d = gs.permanente.get("black_cat", {})
	var a = d.get("alley", {}) if d is Dictionary else {}
	return a if a is Dictionary else {}


## permanent.black_cat.boss (2a2): {chefe: {won, lost, first_win_campaign, challenge}}, opcional.
func _boss_save() -> Dictionary:
	var d = gs.permanente.get("black_cat", {})
	var a = d.get("boss", {}) if d is Dictionary else {}
	return a if a is Dictionary else {}


## Ficha de um bandido (sempre completa): {won, lost, first_win_campaign, challenge}.
func _ficha(id: String) -> Dictionary:
	var f = _bloco_save(id).get(id, {})
	if not (f is Dictionary):
		f = {}
	var r := {"won": int(f.get("won", 0)), "lost": int(f.get("lost", 0)), "first_win_campaign": int(f.get("first_win_campaign", 0)),
		"challenge": bool(f.get("challenge", false))}
	if e_mundo(id):  # 10a: as pistas do Capivarão ficam na ficha do vilão
		r["clues"] = clampi(int(f.get("clues", 0)), 0, int(gs._mundo.pistas_max()))
		if gs._mundo.duas_fases(id):  # 10b: já viu o coelho lutar (vencer = viu)
			r["phase2_seen"] = (typeof(f.get("phase2_seen", false)) == TYPE_BOOL and bool(f.get("phase2_seen", false))) or int(r.won) > 0
	return r


## permanent.black_cat.alley do save: devolve o bloco validado (só bandidos com won + lost > 0). `r` = o permanent já validado.
func validar(v: Variant, r: Dictionary, do_chefe: bool = false, do_ringue: bool = false, do_mundo: bool = false) -> Dictionary:
	var saida := {}
	if not (v is Dictionary):
		return saida
	var campanha: int = maxi(1, int(r.get("career_number", 1)))
	for k in v:
		var id := str(k)
		var conhecido: bool = e_mundo(id) if do_mundo else (e_ringue(id) if do_ringue else (e_chefe(id) if do_chefe else not bandido(id).is_empty()))
		if not conhecido:
			gs._avisar("Briga de beco salva com %s desconhecido (%s): ignorado." % ["lutador da chave mundial" if do_mundo else ("lutador do Ringue" if do_ringue else ("chefe" if do_chefe else "bandido")), id])
			continue
		var f = v[k]
		if not (f is Dictionary):
			continue
		var won: int = gs._inteiro_valido(f.get("won", 0), float(_TETO))
		var lost: int = gs._inteiro_valido(f.get("lost", 0), float(_TETO))
		var desafio: bool = typeof(f.get("challenge", false)) == TYPE_BOOL and f.get("challenge", false)
		if desafio and won == 0:
			gs._avisar("Desafio de %s salvo sem vitória: descartado." % id)
			desafio = false
		var fw: int = gs._inteiro_valido(f.get("first_win_campaign", 0), 999.0)
		if won > 0:
			fw = clampi(fw if fw > 0 else campanha, 1, campanha)
		else:
			fw = 0
		if won + lost > 0:
			saida[id] = {"won": won, "lost": lost, "first_win_campaign": fw, "challenge": desafio}
			if do_mundo:  # 10a: pistas do Capivarão, 0..max (fora = corta)
				saida[id]["clues"] = clampi(gs._inteiro_valido(f.get("clues", 0), 99.0), 0, int(gs._mundo.pistas_max()))
				if gs._mundo.duas_fases(id) and ((typeof(f.get("phase2_seen", false)) == TYPE_BOOL and bool(f.get("phase2_seen", false))) or won > 0):
					saida[id]["phase2_seen"] = true  # 10b: opcional, só gravado verdadeiro (texto ou lixo = falso; vencido = verdadeiro)
	if do_ringue or do_mundo:  # degrau nunca volta: vencer o seguinte sem o anterior conserta o anterior para "vencido"
		var lutadores: Array = (gs._mundo.lutadores() if do_mundo else _ringue_noite().get("fighters", [])).filter(func(x: Dictionary) -> bool: return not bool(x.get("hidden", false)))
		if do_mundo and gs._final.ligado() and not lutadores.is_empty():  # 10c1: o Visitante vencido sem o Cornélio conserta o Cornélio (e o resto, em cascata)
			var fid := gs._final.id()
			var ult := str(lutadores[-1].id)
			if int(saida.get(fid, {}).get("won", 0)) > 0 and int(saida.get(ult, {}).get("won", 0)) == 0:
				gs._avisar("Capítulo final vencido sem vencer %s: ele passa a vencido." % ult)
				var v0: Dictionary = saida.get(ult, {"lost": 0, "challenge": false, "clues": 0})
				saida[ult] = {"won": 1, "lost": int(v0.lost), "first_win_campaign": int(saida[fid].first_win_campaign), "challenge": false, "clues": int(v0.get("clues", 0))}
		for i in range(lutadores.size() - 1, 0, -1):
			var ant := str(lutadores[i - 1].id)
			if int(saida.get(str(lutadores[i].id), {}).get("won", 0)) > 0 and int(saida.get(ant, {}).get("won", 0)) == 0:
				gs._avisar("Degrau %s vencido sem vencer o anterior: o anterior passa a vencido." % lutadores[i].id)
				var velho: Dictionary = saida.get(ant, {"lost": 0, "challenge": false, "clues": 0})
				saida[ant] = {"won": 1, "lost": int(velho.lost), "first_win_campaign": int(saida[str(lutadores[i].id)].first_win_campaign), "challenge": false}
				if do_mundo:
					saida[ant]["clues"] = int(velho.get("clues", 0))
		return saida
	var anterior_venceu := true
	for b in ([] if do_chefe else _bandidos()):
		var w: int = int(saida.get(str(b.id), {}).get("won", 0))
		if w > 0 and not anterior_venceu:
			gs._avisar("Bandido %s vencido sem vencer o anterior: mantido (já foi ganho)." % b.id)
		anterior_venceu = w > 0
	return saida


## permanent.black_cat.boss do save (2a2). Chefe vencido sem os requisitos (save sujo) = mantido, com aviso. `beco` = o alley já validado.
func validar_chefe(v: Variant, r: Dictionary, beco: Dictionary) -> Dictionary:
	var saida := validar(v, r, true)
	for id in saida:
		if int(saida[id].won) > 0:
			var todos := true
			for b in _bandidos():
				if int(beco.get(str(b.id), {}).get("won", 0)) == 0:
					todos = false
			if not todos or int(r.get("regional_belts", 0)) < int(_chefe().get("requires", {}).get("regional_belts_min", 0)):
				gs._avisar("Chefe %s vencido sem os requisitos: mantido (já foi ganho)." % id)
	return saida


## permanent.black_cat.ringue do save (8b3). Ringue vencido sem as 3 travas (save sujo) = mantido, com aviso. `nivel` = nível da lenda do save.
func validar_ringue(v: Variant, r: Dictionary, boss: Dictionary, nivel: int) -> Dictionary:
	var saida := validar(v, r, false, true)
	var rq: Dictionary = _ringue_noite().get("requires", {})
	for id in saida:
		if int(saida[id].won) > 0:
			var bw := str(rq.get("boss_won", ""))
			if nivel < int(rq.get("legend_level", 0)) or (bw != "" and int(boss.get(bw, {}).get("won", 0)) == 0) 					or int(r.get("national_belts", 0)) < int(rq.get("national_belts_min", 0)):
				gs._avisar("Ringue %s vencido sem as travas: mantido (já foi ganho)." % id)
				break
	return saida


## permanent.black_cat.world do save (10a). Vencido sem as 3 travas (save sujo) = mantido, com aviso. `ringue` = o bloco do Ringue já validado.
func validar_mundo(v: Variant, r: Dictionary, ringue: Dictionary, lenda_cru: int) -> Dictionary:
	var saida := validar(v, r, false, false, true)
	var rq: Dictionary = gs._mundo.noite().get("requires", {})
	for id in saida:
		if int(saida[id].won) > 0:
			var rw := str(rq.get("ringue_won", ""))
			if int(r.get("world_belts", 0)) < int(rq.get("world_belts_min", 0)) or (rw != "" and int(ringue.get(rw, {}).get("won", 0)) == 0) \
					or lenda_cru < int(rq.get("legend_min", 0)):
				gs._avisar("Chave mundial %s vencida sem as travas: mantida (já foi ganha)." % id)
				break
	return saida


# ---------------------------------------------------------------- destrave e ordem
## A briga de beco está disponível (lenda no nível pedido, marco da liga, Ronda aberta)?
func aberta() -> bool:
	var n := _noite()
	if n.is_empty() or not bool(n.get("disponivel", false)) or not gs._ronda.ronda_aberta():
		return false
	var rq: Dictionary = n.requires
	if gs._ronda.nivel_lenda() < int(rq.get("legend_level", 0)):
		return false
	var m := str(rq.get("milestone", ""))
	return m == "" or gs.marco(m)


## O capuz abre o Esconderijo (e não o SUSTO direto)?
func esconderijo_ativo() -> bool:
	return (str(_cfg().capuz.get("hideout_from", "")) == "alley" and aberta()) or gs._mundo.modo_chave()  # 10a: no complexo/templo, só a chave


## Id do 1º bandido ainda não vencido ("" = os 3 já foram vencidos).
func proximo() -> String:
	for b in _bandidos():
		if int(_ficha(str(b.id)).won) == 0:
			return str(b.id)
	return ""


## Já venceu, mas falta o desafio (e ele existe): o cartão "DESAFIO" volta ao quadro.
func so_desafio(id: String) -> bool:
	var b := alvo(id)
	var f := _ficha(id)
	return not b.is_empty() and int(f.won) > 0 and not bool(f.challenge) and not b.challenge.is_empty()


func pode_ir(id: String) -> bool:
	if e_mundo(id):
		return gs._mundo.pode_ir(id)
	if e_ringue(id):
		return gs._ringue.pode_ir(id)
	if e_chefe(id):
		return chefe_aberto() and (int(_ficha(id).won) == 0 or so_desafio(id))
	return aberta() and not bandido(id).is_empty() and (id == proximo() or so_desafio(id))


## O que falta para o chefe, na ordem do design (§2): "legend" | "bandits" | "belt" | "" (nada falta).
func chefe_falta() -> String:
	var c := _chefe()
	var rq: Dictionary = c.get("requires", {})
	if gs._ronda.nivel_lenda() < int(rq.get("legend_level", 0)):
		return "legend"
	if bool(rq.get("all_bandits", false)):
		for b in _bandidos():
			if int(_ficha(str(b.id)).won) == 0:
				return "bandits"
	if int(gs.permanente.get("regional_belts", 0)) < int(rq.get("regional_belts_min", 0)):
		return "belt"
	if int(gs._ronda.lenda().legend) < int(rq.get("legend_min", 0)):  # P1d: lenda (o número) mínima, a última a faltar
		return "legend_min"
	return ""


## O chefe está aberto (lenda, os 3 bandidos e o Cinturão do Vale; Ronda e briga abertas)?
func chefe_aberto() -> bool:
	var c := _chefe()
	return not c.is_empty() and bool(c.get("disponivel", false)) and aberta() and chefe_falta() == ""


func chefe_falta_texto() -> String:
	match chefe_falta():
		"legend":
			return gs.preencher(_t("dossier_missing_legend", "PRECISA DA LENDA {n}"), {"n": int(_chefe().requires.legend_level)})
		"legend_min":  # P1d
			return gs.preencher(_t("dossier_missing_legend_min", "PRECISA DE {n} DE LENDA"), {"n": int(_chefe().requires.get("legend_min", 0))})
		"bandits":
			return _t("dossier_missing_bandits", "VENÇA OS 3 DO BECO")
		"belt":
			return _t("dossier_missing_belt", "PRECISA DO CINTURÃO DO VALE")
	return ""


## "black_cat_style:<id>" liberado? (quem pergunta é o DisciplesData, pela opção com `requires`)
func requisito_liberado(req: String) -> bool:
	if req.begins_with("black_cat_style:"):
		return estilo_liberado(req.substr(16))
	return false


func estilo_liberado(estilo_id: String) -> bool:
	var todos: Array = _bandidos().duplicate()
	if not _chefe().is_empty():
		todos.append(_chefe())
	for f in _ringue_noite().get("fighters", []):
		if not bool(f.get("hidden", false)):
			todos.append(f)
	for f in gs._mundo.lutadores():
		if not bool(f.get("hidden", false)):
			todos.append(f)
	if gs._final.ligado():
		todos.append(gs._final.lutador())  # 10c1: world_disco
	for b in todos:
		if str(b.style.get("id", "")) == estilo_id and bool(_ficha(str(b.id)).challenge):
			return true
	return false


# ---------------------------------------------------------------- Esconderijo, quadro e Dossiê
func _passiva_info(b: Dictionary) -> Dictionary:
	var pv = b.get("passive", {})
	if not (pv is Dictionary) or pv.is_empty():
		return {}
	var id := str(pv.id)
	return {"id": id, "name": _t("opp_passive_%s_name" % id, id.to_upper()), "icon": id}


func _revanche(id: String) -> bool:
	var f := _ficha(id)
	return int(f.lost) >= 1 and int(f.won) == 0


func _cartao(b: Dictionary, so_desafio_: bool) -> Dictionary:
	var id := str(b.id)
	return {"night": "alley", "bandit": id, "name": _t(str(b.name), "???") if int(_ficha(id).won) > 0 else _t("fighter_name_hidden", "???"),
		"nickname": _t(str(b.nickname), ""), "profile": str(b.profile), "passive": _passiva_info(b),
		"challenge": {"type": str(b.challenge.get("type", "")), "text": _t(str(b.challenge.get("text", "")), "")},
		"challenge_text": _t(str(b.challenge.get("text", "")), ""), "revenge": _revanche(id), "challenge_only": so_desafio_,
		"style": b.style.duplicate(), "portrait": str(b.dossier.get("portrait", "")), "known": int(_ficha(id).won) > 0}


## O quadro ESTA NOITE: SUSTO, o próximo bandido (ou o cartão quieto) e os cartões DESAFIO.
func quadro_noite() -> Array:
	var l := gs._ronda.lenda()
	var q: Array = [{"night": "scare", "name": _t("hideout_scare_card", "RONDA NO BAIRRO"), "level": int(l.level), "legend": int(l.legend)}]
	var prox := proximo()
	var c := _chefe()
	var chefe_na_vez: bool = prox == "" and not c.is_empty() and bool(c.get("disponivel", false)) and int(_ficha(chefe_id()).won) == 0
	if prox != "":
		q.append(_cartao(bandido(prox), false))
	elif chefe_na_vez:
		q.append(_cartao_chefe(false))
	else:
		q.append({"night": "quiet", "text": _t("hideout_quiet", "O BECO ESTÁ QUIETO. POR ENQUANTO.")})
	for b in _bandidos():
		if so_desafio(str(b.id)):
			q.append(_cartao(b, true))
	if not c.is_empty() and so_desafio(chefe_id()):
		q.append(_cartao_chefe(true))
	q.append_array(gs._ringue.cartoes())  # 8b3: o cartão do Ringue (trancado, degrau atual ou "???") e os DESAFIO dele
	return gs._mundo.quadro(q)  # 10a: chave mundial (no complexo/templo o quadro só tem ela; o resto fica cinza)


## Cartão do chefe no quadro: trancado (silhueta, "???" e o que falta) ou aberto; ou o DESAFIO depois de vencer.
func _cartao_chefe(so_desafio_: bool) -> Dictionary:
	var c := _chefe()
	var k := _cartao(c, so_desafio_)
	k["night"] = "boss"
	k["boss"] = chefe_id()
	k["locked"] = not so_desafio_ and not chefe_aberto()
	k["missing_text"] = chefe_falta_texto() if k.locked else ""
	return k


func _falta_texto(b: Dictionary, i: int) -> String:
	var n := _noite()
	var rq: Dictionary = n.get("requires", {})
	if gs._ronda.nivel_lenda() < int(rq.get("legend_level", 0)):
		return gs.preencher(_t("dossier_missing_legend", "PRECISA DA LENDA {n}"), {"n": int(rq.get("legend_level", 0))})
	var m := str(rq.get("milestone", ""))
	if m != "" and not gs.marco(m):
		return _t("dossier_missing_league", "ENTRE NA LIGA REGIONAL")
	if i > 0:
		var ant: Dictionary = _bandidos()[i - 1]
		if int(_ficha(str(ant.id)).won) == 0:
			return gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"), {"nome": _t(str(ant.nickname), "???"), "n": _t(str(ant.nickname), "???")})
	return ""


## Uma ficha por bandido, na ordem dos dados. O que o jogador ainda não ganhou vem vazio ("???" nos nomes).
func dossie() -> Array:
	var r: Array = []
	var bs := _bandidos()
	for i in bs.size():
		var b: Dictionary = bs[i]
		var id := str(b.id)
		var f := _ficha(id)
		var sabe: bool = int(f.won) > 0
		var d: Dictionary = b.dossier
		var oculto := _t("fighter_name_hidden", "???")
		r.append({"bandit": id, "known": sabe, "won": int(f.won), "lost": int(f.lost), "first_win_campaign": int(f.first_win_campaign),
			"challenge": bool(f.challenge), "style": b.style.duplicate(), "style_unlocked": estilo_liberado(str(b.style.get("id", ""))),
			"portrait": str(d.get("portrait", "")), "name": _t(str(b.name), oculto) if sabe else oculto,
			"nickname": _t(str(b.nickname), oculto) if sabe else oculto,
			"rap_sheet": _t(str(d.get("rap_sheet", "")), "") if sabe else "", "headline": _t(str(d.get("headline", "")), "") if sabe else "",
			"witness": _t(str(d.get("witness", "")), "") if sabe else "", "clipping": _t(str(b.clipping), "") if sabe else "",
			"profile": str(b.profile), "passive": _passiva_info(b), "challenge_text": _t(str(b.challenge.get("text", "")), ""),
			"stamp": gs.preencher(_t("dossier_won_stamp", "VENCIDO NA {n}ª CAMPANHA"), {"n": int(f.first_win_campaign)}) if sabe else "",
			"revenge": _revanche(id), "missing_text": "" if sabe else _falta_texto(b, i)})
	return r


## Tudo do Esconderijo de uma vez (ver o contrato).
func esconderijo() -> Dictionary:
	var rq: Dictionary = _noite().get("requires", {})
	var r := {"open": aberta(), "legend": gs._ronda.lenda(), "board": quadro_noite(), "dossier": dossie(),
		"boss": _ficha_chefe(), "trophies": _prateleira(), "requires": rq.duplicate(), "ringue": gs._ringue.resumo(), "world": gs._mundo.resumo(),
		"secret": gs._secreto.dossie()}  # 10d1: fichas do torneio secreto (vazio até a 1ª vitória; a aba só existe com ficha)
	# 10c2: quem já venceu o Visitante antes da arte existir vê o aviso 1 vez (a UI chama `aviso_arte_visto()` ao mostrar)
	var aviso_arte: Dictionary = gs._linhagem.aviso_arte()
	if not aviso_arte.is_empty():
		r["art_notice"] = aviso_arte
	return r


## A ficha do chefe do Esconderijo. "???" e textos vazios até vencer. Sem chefe nos dados = a silhueta "LENDA 5" da 2a1.
func _ficha_chefe() -> Dictionary:
	var c := _chefe()
	if c.is_empty():
		return {"known": false, "missing_text": gs.preencher(_t("dossier_missing_legend", "PRECISA DA LENDA {n}"), {"n": 5})}
	var id := chefe_id()
	var f := _ficha(id)
	var sabe: bool = int(f.won) > 0
	var d: Dictionary = c.dossier
	var oculto := _t("fighter_name_hidden", "???")
	var aberto := chefe_aberto()
	return {"id": id, "known": sabe, "won": int(f.won), "lost": int(f.lost), "first_win_campaign": int(f.first_win_campaign),
		"challenge": bool(f.challenge), "open": aberto, "missing_text": "" if sabe or aberto else chefe_falta_texto(),
		"portrait": str(d.get("portrait", "")), "name": _t(str(c.name), oculto) if sabe else oculto,
		"nickname": _t(str(c.nickname), oculto) if sabe else oculto,
		"rap_sheet": _t(str(d.get("rap_sheet", "")), "") if sabe else "", "headline": _t(str(d.get("headline", "")), "") if sabe else "",
		"witness": _t(str(d.get("witness", "")), "") if sabe else "", "clipping": _t(str(c.clipping), "") if sabe else "",
		"press_title": _t(str(c.press_title), "") if sabe else "", "profile": str(c.profile), "passive": _passiva_info(c),
		"challenge_text": _t(str(c.challenge.get("text", "")), ""),
		"stamp": gs.preencher(_t("dossier_won_stamp", "VENCIDO NA {n}ª CAMPANHA"), {"n": int(f.first_win_campaign)}) if sabe else "",
		"revenge": _revanche(id), "style": c.style.duplicate(), "style_unlocked": estilo_liberado(str(c.style.get("id", "")))}


## A prateleira do Esconderijo: 4 lugares [{slot, id, state "empty"|"normal"|"rare", sprite, name}]. Derivada do save.
func _prateleira() -> Array:
	var l: Array = []
	for i in 4:
		l.append({"slot": i, "id": "", "state": "empty", "sprite": "", "name": ""})
	var donos: Array = []
	if not _chefe().is_empty():
		donos.append(_chefe())
	if not gs._ringue.campeao().is_empty():
		donos.append(gs._ringue.campeao())  # 8b4: o gancho do campeão do Ringue (lugar 1)
	if gs._final.ligado() and not (gs._final.lutador().get("trophy", {}) as Dictionary).is_empty():
		donos.append(gs._final.lutador())  # 10c1: a bola chamuscada do Brejo (lugar 3)
	for c in donos:
		var t: Dictionary = c.trophy
		var f := _ficha(str(c.id))
		var estado := "rare" if bool(f.challenge) and int(f.won) > 0 else ("normal" if int(f.won) > 0 else "empty")
		l[int(t.slot)] = {"slot": int(t.slot), "id": str(t.id), "state": estado,
			"sprite": str(t.sprite_rare) if estado == "rare" else (str(t.sprite) if estado == "normal" else ""),
			"name": _t(str(t.name_rare) if estado == "rare" else str(t.name), "") if estado != "empty" else ""}
	return l


# ---------------------------------------------------------------- IR e a aproximação
## Clicou IR de um cartão do Esconderijo. Congela o jogo, NÃO grava. {} se não pode.
func ir(bandido_id: String) -> Dictionary:
	if not gs._ronda._clicavel() or not pode_ir(bandido_id):
		return {}
	var b := alvo(bandido_id)
	var ringue := e_ringue(bandido_id)
	var tipo := tipo_noite(bandido_id)  # 10a: "ringue" | "world" | "alley"
	var noite := _noite_de(tipo)
	gs.ronda_ativa = tipo
	gs._ronda_premio = {}
	gs._ronda_fim_t = 0.0
	gs._rng_ronda.randomize()
	gs._ronda_jogo = RondaLogica.new(_cfg().cfg_aproximacao(bandido_id), gs._rng_ronda)
	var solo := so_desafio(bandido_id)
	var f0 := _ficha(bandido_id)
	_b = {"bandit": bandido_id, "fase": "aproximacao", "approach": "", "challenge_only": solo, "revenge": _revanche(bandido_id), "previa": {}, "boss": e_chefe(bandido_id),
		"night": tipo, "seen_before": int(f0.won) + int(f0.lost) > 0, "won_before": int(f0.won) > 0}  # 10c1: a entrada/saída do Visitante são longas só na 1ª vez
	var nivel: int = gs._ronda.nivel_lenda()
	var nome_oc := _t(str(b.approach.get("name", "")), "")
	if (e_chefe(bandido_id) or ringue or tipo == "world") and int(_ficha(bandido_id).won) == 0:  # antes de vencer é "o da caixa de luz" / "o homem do crachá"
		nome_oc = _t(str(b.approach.get("name", "")) + "_anon", nome_oc)
	var info := {"night": tipo, "kind": "%s_fight" % tipo, "bandit": bandido_id,
		"name": _t(str(noite.name), "RINGUE DA LUA" if ringue else ("NOITE MUNDIAL" if tipo == "world" else "BRIGA NO BECO")),
		"tip": _t(str(noite.tip), ""), "countdown_s": noite.countdown_s, "approach_s": noite.approach_s, "night_s": noite.approach_s,
		"level": nivel, "legend": int(gs._ronda.lenda().legend), "layers": gs._ronda._ruas(), "occurrences": [str(b.approach.id)],
		"occurrence_names": [nome_oc if nome_oc != "" else str(b.approach.id).to_upper()],
		"challenge": {"type": str(b.challenge.get("type", "")), "text": _t(str(b.challenge.get("text", "")), "")},
		"challenge_only": solo, "revenge": _b.revenge, "nickname": _t(str(b.nickname), ""), "profile": str(b.profile),
		"hold_hint_s": noite.hold_hint_s, "spot": str(b.approach.get("spot", ""))}
	info.merge(_extras_chefe(b))
	info.merge(gs._ringue.extras(b))
	info.merge(gs._mundo.extras(b))
	gs.capuz_mudou.emit("")
	gs._capuz_vis = ""
	gs.ronda_mudou.emit(str(_b.night))
	gs.briga_mudou.emit("aproximacao")
	return info


## 8b4: a fala do Osmar do campeão (7 na 1ª vitória, 8 no desafio) vira devida no mesmo salvar, se o lugar da fala está livre.
## Se uma subida de nível já a ocupa, a do Ringue espera (a pendência dela é derivada do save: `_ringue.osmar_devida()`).
func _osmar_do_campeao(b: Dictionary, subiu: bool, primeira: bool, novo_desafio: bool) -> Dictionary:
	if not e_ringue(str(b.id)) or not b.has("osmar_lines") or subiu or _bc_due() != 0:
		return {}
	var ol: Dictionary = b.osmar_lines
	if primeira and int(ol.win) > 0 and not (int(ol.win) in gs._ronda.lenda_falas_ditas()):
		return {"legend_line_due": int(ol.win)}
	if novo_desafio and int(ol.challenge) > 0 and not (int(ol.challenge) in gs._ronda.lenda_falas_ditas()):
		return {"legend_line_due": int(ol.challenge)}
	return {}


func _bc_due() -> int:
	return gs._ronda._bc_num("legend_line_due")


## {fase "aproximacao"|"previa"|"luta"|"", bandit, approach "scare"|"seen"|"time"|"", challenge_only, revenge}.
## Chaves só do chefe (letreiro de entrada, arena, apagão); {} para bandido.
func _extras_chefe(b: Dictionary) -> Dictionary:
	if not e_chefe(str(b.id)):
		return {}
	return {"boss": true, "entrance_banner": _t(str(b.entrance_banner), ""), "entrance_s": float(b.entrance_s), "arena": str(b.arena),
		"blackout": {"after_round": int(b.blackout.after_round), "dark_s": float(b.blackout.dark_s)}}


func estado() -> Dictionary:
	if _b.is_empty():
		return {"fase": "", "bandit": "", "approach": "", "challenge_only": false, "revenge": false, "boss": false, "night": ""}
	return {"fase": str(_b.fase), "bandit": str(_b.bandit), "approach": str(_b.approach), "challenge_only": bool(_b.challenge_only),
		"revenge": bool(_b.revenge), "boss": bool(_b.get("boss", false)), "night": str(_b.get("night", "alley"))}


## Chamado pelo tick no lugar de TUDO enquanto `ronda_ativa == "alley"`.
func tick(delta: float) -> void:
	var j = gs._ronda_jogo
	if j == null or _b.is_empty():
		return
	if str(_b.fase) == "aproximacao":
		j.avancar(delta)
		if j.fase == "fim":  # SUSTO, VISTO ou TEMPO: os três levam à luta
			_b["approach"] = "scare" if j.sustos > 0 else ("seen" if j.vistos > 0 else "time")
			_b["fase"] = "previa"
			gs.briga_mudou.emit("previa")
	elif str(_b.fase) == "luta":
		gs._ronda_fim_t += delta
		if gs._ronda_fim_t > gs._ronda._TEMPO_MAX_PREMIO:
			gs._ronda.ronda_voltar()


## SAIR (aproximação ou prévia): nada gravado, o capuz continua no prego, a sala volta. Depois do LUTAR devolve o prêmio.
func sair() -> Dictionary:
	if not gs._ronda_premio.is_empty():
		return gs._ronda_premio
	_b = {}
	gs.ronda_ativa = ""
	gs._ronda_jogo = null
	gs._ronda_fim_t = 0.0
	gs.ronda_mudou.emit("")
	gs.briga_mudou.emit("")
	return {"left": true}


# ---------------------------------------------------------------- a luta da noite
func _opp(b: Dictionary) -> Dictionary:
	return {"id": str(b.id), "strength": b.strength, "agility": b.agility, "endurance": b.endurance, "passive": b.passive.duplicate(true),
		"style": "boxing", "name": str(b.name), "profile": str(b.profile)}


func _array(b: Dictionary) -> Array:
	return gs._luta._array_adversario(_opp(b))


## O desafio da noite foi cumprido? `res` = resultado do motor; `aproximacao` = "scare" | "seen" | "time".
func _cumpriu(b: Dictionary, res: Dictionary, aproximacao: String) -> bool:
	if not bool(res.win):
		return false
	var ch: Dictionary = b.challenge
	match str(ch.get("type", "")):
		"surprise":
			return aproximacao == "scare"
		"early_finish":
			return bool(res.ko) and int(res.round) <= int(ch.max_round)
		"clean_win":
			return float(res.pct_player) >= float(ch.min_life) - 1.0e-9
		"surprise_early":  # 2a2: SUSTO na aproximação E K.O./finalização até o fim do round max_round
			return aproximacao == "scare" and bool(res.ko) and int(res.round) <= int(ch.max_round)
	return false


## Condição por luta para a chance do desafio (contada nas mesmas sementes da chance de vencer). `surprise` não tem porcentagem.
func _cond(b: Dictionary, aproximacao: String = "") -> Callable:
	var ch: Dictionary = b.challenge
	var tipo := str(ch.get("type", ""))
	if tipo == "surprise_early":  # sem SUSTO o desafio já está perdido (sem porcentagem)
		tipo = "early_finish" if aproximacao == "scare" else ""
	match tipo:
		"early_finish":
			var mr := int(ch.max_round)
			return func(r: Dictionary) -> bool: return bool(r.win) and bool(r.ko) and int(r.round) <= mr
		"clean_win":
			var ml := float(ch.min_life)
			return func(r: Dictionary) -> bool: return bool(r.win) and float(r.pct_player) >= ml - 1.0e-9
	return Callable()


## A prévia da noite (só depois da aproximação). Mesmo formato do `previa()` da carreira, com o bandido no lugar do adversário.
func previa() -> Dictionary:
	if _b.is_empty() or str(_b.fase) != "previa":
		return {}
	var b := alvo(str(_b.bandit))
	if _b.previa.is_empty():
		_b["previa"] = _calcular_previa(b)
	var r: Dictionary = (_b.previa as Dictionary).duplicate(true)
	var ch: Dictionary = r.challenge
	var feito: bool = str(_b.approach) == "scare"
	if str(ch.get("type", "")) == "surprise":
		ch["done"] = feito
	elif str(ch.get("type", "")) == "surprise_early":
		ch["done"] = false  # só se cumpre no resultado da luta
		ch["lost"] = not feito  # sem SUSTO: "DESAFIO: PERDIDO" (by_tactic vem vazio)
	r["approach"] = {"result": str(_b.approach), "text": _t("alley_approach_%s" % str(_b.approach), "")}
	return r


func _calcular_previa(b: Dictionary) -> Dictionary:
	var jog: Array = gs._luta._atributos_cru()
	var adv := _array(b)
	var opp := _opp(b)
	var com_passiva: bool = not gs.motor.passiva.is_empty()
	var cond := _cond(b, str(_b.approach))
	var riscos := {}
	var passivas := {}
	var por_tatica := {}
	var linhas := {}
	var plano_b := {}
	var duas: bool = e_mundo(str(b.id)) and gs._mundo.duas_fases(str(b.id))  # 10b: a luta inteira (2 fases, 1 semente) numa conta só
	var fases_t := {}
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)  # 9a2: plano B só contra quem trava (e onde melhora)
		var det: Dictionary
		if duas:
			var cc: Dictionary = gs._mundo.chance_chefe(jog, str(t.id), int(gs.motor.dados.risco.samples))
			det = mt.chance_detalhada(jog, adv, str(t.id), cc.n)  # números da passiva: os da fase 2
			det["chance"] = cc.chance
			det["wins"] = cc.wins
			det["n"] = cc.n
			det["cond_wins"] = cc.cond_wins
			fases_t[str(t.id)] = cc
		else:
			det = mt.chance_detalhada(jog, adv, str(t.id), gs._final.preview_n(str(b.id)), cond)  # 10c1: o Visitante usa 500 sementes (os outros, 0 = as de sempre)
		riscos[t.id] = {"label": mt.rotulo(det.chance), "chance": det.chance, "percent": gs._textos._porcentagem(det.chance)}
		if com_passiva:
			passivas[t.id] = gs._textos.passiva_da_previa(mt.estado_passiva(jog, adv, t.id), det, t.id, mt)
		if gs.segunda_arte != "":
			plano_b[t.id] = mt == gs.motor_b
		if det.has("cond_wins"):
			var pct: int = gs._textos._porcentagem(float(det.cond_wins) / float(det.n))
			por_tatica[t.id] = pct
			linhas[t.id] = gs.preencher(_t("challenge_chance_line", "CHANCE DO DESAFIO: {n}%"), {"n": pct})
			if pct == 0 and (e_ringue(str(b.id)) or e_mundo(str(b.id))) and int(det.cond_wins) == 0:  # 8b4: 0 de 200 no Ringue = só texto
				linhas[t.id] = _t("world_ch_come_back" if e_mundo(str(b.id)) else "ringue_ch_come_back", "VOLTE MAIS FORTE")
	var tatica := str(gs.tatica) if riscos.has(gs.tatica) else str(gs.lutas.tatica_padrao)
	var id := str(b.id)
	var f := _ficha(id)
	var oculto := _t("alley_apagao_anon", "???") if e_chefe(id) else (_t(str(b.get("anon", "")), "???") if (e_ringue(id) or e_mundo(id)) else _t("fighter_name_hidden", "???"))
	var r := {
		"night": str(_b.get("night", "alley")), "bandit": id, "boss": e_chefe(id),
		"opponent": {"id": id, "name": _t(str(b.name), oculto) if (e_chefe(id) or e_ringue(id) or e_mundo(id)) and int(f.won) > 0 else oculto, "nickname": _t(str(b.nickname), ""), "profile": str(b.profile),
			"strength": b.strength, "agility": b.agility, "endurance": b.endurance},
		"you": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]},
		"tactic": tatica, "risks": riscos, "risk": str(riscos[tatica].label), "lead": gs.motor.destaque(jog, adv),
		"show_percent": true, "percent": int(riscos[tatica].percent),
		"percent_text": gs.preencher(_t("preview_percent", "{n}%"), {"n": int(riscos[tatica].percent)}),
		"revenge": int(f.lost) >= 1 and int(f.won) == 0,
		"art": gs.arte_id, "art_fight_text": gs.texto_passiva(gs.arte_id, gs.passiva_carreira),
		"art_passive": gs.passiva_carreira if gs.arte_id != "" else 0,
		"challenge": {"type": str(b.challenge.get("type", "")), "text": _t(str(b.challenge.get("text", "")), ""), "by_tactic": por_tatica,
			"line_by_tactic": linhas},
	}
	if com_passiva:
		var atual: Dictionary = passivas.get(tatica, {})
		r["passive_name"] = atual.get("name", "")
		r["passive_line"] = atual.get("line", "")
		r["passive_state"] = atual.get("state", {})
		r["passive_share"] = atual.get("share", "")
		r["passive_share_n"] = atual.get("share_n", 0)
		r["passive_tactics"] = passivas
	r.merge(gs._liga.chaves_previa(opp))  # a passiva dele (ícone, nome, linha, se atrapalha o seu jeito)
	r.merge(gs._linhagem.chaves_previa(adv, plano_b, tatica))  # 9a2: PLANO B (só com 2ª arte)
	r.merge(_extras_chefe(b))
	r.merge(gs._ringue.extras(b))
	r.merge(gs._mundo.extras(b))
	r.merge(gs._mundo.previa_extra(b))
	if duas:
		var por_fases := {}
		for k in fases_t:
			por_fases[k] = {"phase1": int(round(100.0 * float(fases_t[k].phase1))), "phase2": int(round(100.0 * float(fases_t[k].phase2)))}
		r.merge(gs._mundo.previa_fases(str(b.id), fases_t[tatica], por_fases))
	r.erase("blackout")  # a prévia não sabe do "momento" do campeão
	return r


## Mapa da arte da noite (manifest by_data_id.alley_fight): {opponent (by_data_id do bandido), vulto (by_data_id), arena (prefixo), portrait}.
## Lido do manifest uma vez; sem o mapa, devolve os ids por convenção (opp_alley_<id>, vulto_fight, arena_alley).
func arte_da_noite(bandido_id: String) -> Dictionary:
	if e_mundo(bandido_id):
		return gs._mundo.arte(bandido_id)
	if e_ringue(bandido_id):
		return gs._ringue.arte(bandido_id)
	if _mapa_arte.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
		var m = j.get("by_data_id", {}).get("alley_fight", {}) if j is Dictionary else {}
		_mapa_arte = m if m is Dictionary and not m.is_empty() else {"bandits": {}, "vulto": "vulto_fight", "arena": "arena_alley"}
	var opp := str(_mapa_arte.get("bandits", {}).get(bandido_id, "opp_alley_%s" % bandido_id))
	return {"opponent": opp, "vulto": str(_mapa_arte.get("vulto", "vulto_fight")), "arena": str(_mapa_arte.get("arena", "arena_alley")),
		"portrait": "portrait_" + opp}


## LUTAR: sorteia a semente, luta e grava TUDO numa gravação só. {} se não está na prévia ou a tática não existe.
func lutar(tatica_id: String) -> Dictionary:
	if _b.is_empty() or str(_b.fase) != "previa" or gs.lutas.tatica(tatica_id).is_empty():
		return {}
	var b := alvo(str(_b.bandit))
	var id := str(b.id)
	var chefe := e_chefe(id)
	var ringue := e_ringue(id)
	var mundo := e_mundo(id)
	var noite := _noite_de(tipo_noite(id))
	var jog: Array = gs._luta._atributos_cru()
	var semente := int(gs._rng_ronda.randi())
	var duas: bool = mundo and gs._mundo.duas_fases(id)  # 10b: 2 fases, 1 semente
	var final_: bool = gs._final.e_final(id)  # 10c1
	var chefe_r := {}
	var mu: Luta
	var res: Dictionary
	if duas:
		chefe_r = gs._mundo.chefe_fases(jog, tatica_id, semente, true)
		res = (chefe_r.final as Dictionary).duplicate()
		res["win"] = chefe_r.win
		res["pct_player"] = chefe_r.pct_player
		mu = chefe_r.motors[int(chefe_r.phase_end) - 1]
	else:
		mu = gs._linhagem.motor_para(_array(b), tatica_id, jog)  # 9a2: o mesmo motor da prévia
		res = mu.lutar(jog, _array(b), tatica_id, semente, true)
	var venceu := bool(res.win)
	var sustou := str(_b.approach) == "scare"
	var feito := _cumpriu(b, res, str(_b.approach))
	# ---- a gravação única
	var f := _ficha(id)
	var ja_viu: bool = bool(f.get("phase2_seen", false))
	var tinha: bool = bool(f.challenge)
	var primeira: bool = venceu and int(f.won) == 0
	if venceu:
		f["won"] = mini(int(f.won) + 1, _TETO)
		if int(f.first_win_campaign) == 0:
			f["first_win_campaign"] = gs.numero_carreira()
	else:
		f["lost"] = mini(int(f.lost) + 1, _TETO)
	var pista_nova := false  # 10a: derrota para vilão ainda não vencido = 1 pista do Capivarão (até o máximo)
	if mundo and not venceu and int(f.won) == 0 and int(f.clues) < int(gs._mundo.pistas_max()):
		f["clues"] = int(f.clues) + 1
		pista_nova = true
	f["challenge"] = tinha or (venceu and feito)
	if duas:
		if ja_viu or int(chefe_r.phase_end) == 2:
			f["phase2_seen"] = true
		else:
			f.erase("phase2_seen")
	var al := _bloco_save(id).duplicate(true)  # 2a2: o chefe vive em `boss`; 8b3: o Ringue em `ringue`; os bandidos em `alley`
	al[id] = f
	var L: Dictionary = noite.legend
	var antes := gs._ronda.lenda()
	var ganho: int = int(L.floor) + (int(L.per_scare) if sustou else 0) + (int(L.win) if venceu else 0)
	var nova: int = mini(int(antes.legend) + ganho, _TETO)
	var nivel: int = _cfg().nivel_de(nova)
	var subiu: bool = nivel > int(antes.shown_level)
	var abre: int = int(gs._ronda._bc_num("open_campaign"))
	gs._ronda._bc_gravar({"legend": nova, "rounds": mini(int(antes.rounds) + 1, _TETO),
		"scares": mini(int(antes.scares) + (1 if sustou else 0), _TETO), "shown_level": maxi(nivel, int(antes.shown_level)),
		"open_campaign": abre if abre > 0 else gs._ronda.campanha_de_abertura(), _chave_save(id): al}.merged(
			gs._ronda.campos_lenda_devida(nivel, subiu)).merged(_osmar_do_campeao(b, subiu, primeira, venceu and feito and not tinha)))
	gs.capuz["open"] = ""
	gs.capuz["next_at"] = float(gs.capuz.hood_s) + float(_cfg().capuz.interval_s)
	var dinheiro_noite: float = gs._reforcos.pagar_noite()  # P1d: nó Lanterna do gato (no mesmo salvar)
	gs.salvar()
	# ---- o que a UI mostra
	var novo_desafio: bool = venceu and feito and not tinha
	var estilo: Dictionary = b.style if novo_desafio else {}
	var trofeu := ""  # 2a2: "" | "normal" | "rare" (o raro troca o normal no mesmo lugar)
	if chefe and novo_desafio:
		trofeu = "rare"
	elif chefe and primeira:
		trofeu = "normal"
	var linhas_nivel := gs.lista_ui("ronda_level_up_line")
	var premio := {"night": tipo_noite(id), "bandit": id, "win": venceu, "ko": bool(res.ko), "finish": str(res.get("finish", "damage" if bool(res.ko) else "points")),
		"night_money": dinheiro_noite, "round": int(res.round), "approach": str(_b.approach), "scare": sustou, "legend_gain": ganho, "legend": nova,
		"level_before": int(antes.level), "level": nivel, "level_up": subiu,
		"level_up_line": str(linhas_nivel[nivel - 1]) if subiu and nivel >= 1 and nivel - 1 < linhas_nivel.size() else "",
		"max_level": nivel >= _cfg().niveis.size(), "next_level_at": gs._ronda.lenda().next_level_at,
		"scares_total": gs._ronda._bc_num("scares"),  # no nível 5 a janela mostra OCORRÊNCIAS: N (o mesmo número do prêmio da Ronda)
		"challenge_done": novo_desafio, "challenge_ever": bool(f.challenge), "style_unlocked": str(estilo.get("id", "")), "style": estilo.duplicate(),
		"style_text": gs.preencher(_t("alley_style_unlocked", "ESTILO NOVO: {estilo}"),
			{"estilo": _t("disc_opt_%s_%s" % [estilo.get("field", ""), estilo.get("option", "")], str(estilo.get("id", "")).to_upper())}) if novo_desafio else "",
		"dossier_new": primeira, "clipping_new": primeira, "revenge": not venceu and int(f.won) == 0,
		"title": _t("alley_prize_title", "BRIGA GANHA") if venceu else _t("alley_lose_title", "NOITE PERDIDA"),
		"line": _t("alley_win_line", "") if venceu else _t("alley_lose_line", "SAIU MANCANDO"),
		"sub": "" if venceu else _t("alley_lose_sub", ""),
		"headline": _t(str(b.dossier.get("headline", "")), "") if primeira else "", "clipping_text": _t(str(b.clipping), "") if primeira else "",
		"dossier_line": _t("alley_dossier_new", "") if primeira else "", "clipping_line": _t("alley_clipping_new", "") if primeira else "",
		"challenge_line": _t("alley_challenge_cleared", "") if novo_desafio else ""}
	if ringue:
		premio["fighter"] = id
		premio["step"] = int(b.step)
		premio["step_won"] = int(b.step) if primeira else 0
		premio["key_advanced"] = primeira
		premio["steps_text"] = gs.preencher(_t("ringue_key_step", "DEGRAU {n} DE 3"), {"n": int(b.step)})
		premio["opp_balloon"] = _t(str(b.get("id", "")).replace("opp_", "") + ("_win" if not venceu else "_lose"), "")  # fala dele (vitória dele se você perdeu)
		if primeira:
			premio["title"] = _t("ringue_win_title", "DEGRAU VENCIDO")
			premio["line"] = _t("ringue_win_line_final" if int(b.step) >= 3 else "ringue_win_line", "")  # 8b4: no degrau 3 a chave fecha
		elif not venceu:
			premio["sub"] = _t("ringue_lose_sub", "")
	premio.merge(gs._ringue.premio_extra(b, primeira, novo_desafio) if ringue else {})  # 8b4: troféu, título, marco e capuz do campeão
	if mundo:
		var fases_p := {}
		if duas:
			var fim_f := int(chefe_r.phase_end)
			fases_p = {"phase_end": fim_f, "life_start_2": chefe_r.life_start_2, "phase2_seen_before": ja_viu,
				"note": mu.nota_adversario(res, chefe_r.adv[fim_f - 1]) if not venceu else {}}
		var melhor := ""
		if final_:  # 10c1: a tática de maior chance na prévia (a dica da derrota)
			var rk: Dictionary = (_b.get("previa", {}) as Dictionary).get("risks", {})
			var mc := -1.0
			for k in rk:
				if float(rk[k].chance) > mc:
					mc = float(rk[k].chance)
					melhor = str(k)
		var nota_f: Dictionary = mu.nota_adversario(res, _array(b)) if final_ and not venceu else {}
		premio.merge(gs._mundo.premio_extra(b, venceu, primeira, novo_desafio, pista_nova, fases_p, nota_f, melhor))  # 10a: degrau, pista, página do álbum, fala do aliado
	if chefe:
		premio["boss"] = true
		premio["title"] = _t("alley_boss_prize_title", "O BECO ACENDEU") if venceu else _t("alley_lose_title", "NOITE PERDIDA")
		premio["trophy_new"] = trofeu
		premio["press_title_new"] = primeira
		premio["poster_new"] = primeira
		premio["trophy_line"] = _t("alley_trophy_new", "") if primeira else ""
		premio["trophy_rare_line"] = _t("alley_trophy_rare", "") if novo_desafio else ""  # na 1ª vitória com desafio vêm as duas linhas
		premio["press_title_line"] = gs.preencher(_t("alley_press_title_new", ""), {"titulo": _t(str(b.press_title), "")}) if primeira else ""
		premio["poster_line"] = _t("alley_poster_new", "") if primeira else ""
		premio["press_title"] = _t(str(b.press_title), "") if primeira else ""
	gs._ronda_premio = premio
	gs._ronda_fim_t = 0.0
	_b["fase"] = "luta"
	# ---- a luta para a tela (formato do luta_atual(), sem passar por GameState.luta)
	var salvo: Dictionary = gs._luta._resultado_salvo(res)
	var luta := {"opponent": id, "tactic": tatica_id, "seed": semente, "player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}
	var opp_fim := _opp(b)
	if duas and int(chefe_r.phase_end) == 1:
		opp_fim = _opp(gs._mundo.adv_fase(1))
	var info: Dictionary = gs._luta._montar_info_luta(opp_fim, res, salvo, luta, mu)
	if duas:  # 10b: o topo da info é a última fase lutada; `phase_infos` traz as duas (a 1ª com o oponente Magno)
		var infos: Array = []
		for i in (chefe_r.phases as Array).size():
			var ri: Dictionary = chefe_r.phases[i]
			var oi := _opp(gs._mundo.adv_fase(i + 1))
			infos.append(gs._luta._montar_info_luta(oi, ri, gs._luta._resultado_salvo(ri), luta, chefe_r.motors[i]))
		info["phase_infos"] = infos
		info["phase_end"] = chefe_r.phase_end
		info["life_start_2"] = chefe_r.life_start_2
		info["plan_b_2"] = chefe_r.plan_b_2
	info["arena"] = str(noite.get("arena", "arena_ringue")) if (ringue or mundo) else (str(b.arena) if chefe else "arena_alley")
	if final_:
		info["arena"] = gs._final.arena()
		info["signal_summary"] = gs._final.anotar_eventos(info.events, venceu, bool(res.ko))  # 10c1: bounce/slip/sign por evento, 1 aviso por vez
	info["art"] = arte_da_noite(id)
	info["night"] = tipo_noite(id)
	info["bandit"] = id
	info["fighter_name"] = (_t(str(b.name), "???") if int(_ficha(id).won) > 0 else _t(str(b.anon), "???")) if (ringue or mundo) else _t("fighter_name_hidden", "???")
	info.merge(_extras_chefe(b))
	info.merge(gs._ringue.extras(b))
	info.merge(gs._mundo.extras(b))
	if duas:
		info["phase2_seen"] = ja_viu
		info["turn"] = gs._mundo.turn_info(id, ja_viu)  # a virada longa vale na 1ª vez (o `ja_viu` é o de antes de gravar)
		info["turn"]["plan_b_card"] = bool(chefe_r.plan_b_2)
	if chefe:
		# O apagão é só visual: na virada do round `after_round` para o seguinte, se a luta ainda não acabou. Nada do resultado muda.
		var t_apagao := float(b.blackout.after_round) * float(gs.motor.c.round_length)
		info["blackout"] = {"t": t_apagao, "dark_s": float(b.blackout.dark_s)} if float(res.t_end) > t_apagao else {}
	elif ringue and b.has("blackout"):  # 8b4: o "momento" do campeão (só visual)
		var bo: Dictionary = gs._ringue.blackout(b)
		var t_mom := float(bo.after_round) * float(gs.motor.c.round_length)
		bo["t"] = t_mom
		info["blackout"] = bo if float(res.t_end) > t_mom else {}
	info["ko_banner"] = _t("alley_ko_banner", "APAGOU!")
	info["points_banner"] = _t("alley_points_win", "SAIU TONTO E FUGIU")
	info["lose_line"] = _t("alley_lose_line", "SAIU MANCANDO")
	info["night_prize"] = premio
	gs.briga_mudou.emit("luta")
	gs.dossie_mudou.emit()
	if nivel != int(antes.level):
		gs.lenda_mudou.emit(nivel)
	gs.permanente_mudou.emit()
	return info
