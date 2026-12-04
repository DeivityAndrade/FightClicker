extends RefCounted
## Fase 8b3: Ringue da Lua (chave de 3 degraus no Telhado da Caixa): destrave, quadro, Dossiê, arte da entrada/transformação.
## Design: docs/fases/fase8b3-design.md; API para a tela: docs/fases/fase8b3-api.md; números: data/ronda.json -> nights.ringue.
## A noite em si (IR, aproximação, prévia, LUTAR com gravação única) é a da briga de beco (`briga_beco.gd`): o lutador do Ringue entra no
## mesmo `alvo(id)`. Sorteio: só `_rng_ronda`. Save: `permanent.black_cat.ringue` (opcional).

var gs: EstadoJogo  # o GameState (autoload)
var _mapa_manifest: Dictionary = {}  # cache do manifest (sprites das folhas de entrada/transformação)


func _init(g: EstadoJogo) -> void:
	gs = g


func _noite() -> Dictionary:
	return gs.ronda_cfg.noites.get("ringue", {})


func _lutadores() -> Array:
	return _noite().get("fighters", [])


func _t(chave: String, padrao: String = "") -> String:
	return gs.texto_ui(chave, padrao)


func _ficha(id: String) -> Dictionary:
	return gs._beco._ficha(id)


func existe() -> bool:
	return not _noite().is_empty() and bool(_noite().get("disponivel", false))


# ---------------------------------------------------------------- destrave (3 travas, uma por vez)
## O que falta, na ordem do design (§3): "" (aberto) | "legend_level" | "boss_won" | "national_belts_min" | "elite" (complexo) | "unavailable".
func falta() -> String:
	if gs._complexo.no_complexo():
		return "elite"  # o local é checado antes das 3 travas
	if not existe() or not gs._ronda.ronda_aberta():
		return "unavailable"
	var rq: Dictionary = _noite().requires
	if gs._ronda.nivel_lenda() < int(rq.legend_level):
		return "legend_level"
	var chefe := str(rq.boss_won)
	if chefe != "" and int(gs._beco._boss_save().get(chefe, {}).get("won", 0)) < 1:
		return "boss_won"
	if cinturoes_nacionais() < int(rq.national_belts_min):
		return "national_belts_min"
	return ""


## Cinturões nacionais da linhagem (o da carreira atual já entra em `permanent.national_belts` ao vencer; o teste do MUDAR vale também).
func cinturoes_nacionais() -> int:
	var n := int(gs.permanente.get("national_belts", 0))
	if gs.cinturao_nacional():
		n = maxi(n, 1)
	return n


func aberto() -> bool:
	return falta() == ""


func falta_texto() -> String:
	match falta():
		"legend_level":
			return gs.preencher(_t("ringue_lock_legend", "UM TELHADO TE ESPERA. PRECISA DA LENDA {n}"), {"n": int(_noite().requires.legend_level)})
		"boss_won":
			return _t("ringue_lock_apagao", "VENÇA O APAGÃO")
		"national_belts_min":
			return _t("ringue_lock_belt", "O TELHADO SÓ RECEBE QUEM É CAMPEÃO NACIONAL")
		"":
			return _t("ringue_open", "A LUA SUBIU. O RINGUE ESPERA")
	return ""


## O cartão do Ringue entra no quadro só depois que o Apagão abre (ou se algum degrau já foi vencido), nunca no complexo.
func visivel() -> bool:
	if not existe() or gs._complexo.no_complexo():
		return false
	return gs._beco.chefe_aberto() or alguma_vitoria()


func alguma_vitoria() -> bool:
	for f in _lutadores():
		if not bool(f.hidden) and int(_ficha(str(f.id)).won) > 0:
			return true
	return false


## Id do próximo degrau com lutador ainda não vencido ("" = os com lutador já foram vencidos: sobra o "???").
func proximo() -> String:
	for f in _lutadores():
		if bool(f.hidden):
			return ""
		if int(_ficha(str(f.id)).won) == 0:
			return str(f.id)
	return ""


## Degrau atual da chave (1..3). Calculado do save: nunca grava "degrau 2" sem o 1.
func degrau() -> int:
	var id := proximo()
	if id != "":
		return int(gs._beco.lutador_ringue(id).step)
	return int(_lutadores()[-1].step) if not _lutadores().is_empty() else 1


func pode_ir(id: String) -> bool:
	return aberto() and gs._beco.e_ringue(id) and (id == proximo() or gs._beco.so_desafio(id))


# ---------------------------------------------------------------- quadro ESTA NOITE
## A chave para o topo do cartão: [{step, id, state "won"|"current"|"next"|"hidden", portrait, silhouette}].
func chave() -> Array:
	var r: Array = []
	var atual := degrau()
	for f in _lutadores():
		var passo := int(f.step)
		var estado := "hidden"
		if not bool(f.hidden):
			estado = "won" if int(_ficha(str(f.id)).won) > 0 else ("current" if passo == atual else "next")
		elif passo == atual:
			estado = "current"
		var op := str(f.id)
		r.append({"step": passo, "id": op, "state": estado, "hidden": bool(f.hidden), "portrait": "portrait_" + op if not bool(f.hidden) else "",
			"silhouette": "portrait_%s_silhouette" % op if not bool(f.hidden) else ""})
	return r


func _cartao_base() -> Dictionary:
	return {"night": "ringue", "ringue": true, "steps_text": gs.preencher(_t("ringue_key_step", "DEGRAU {n} DE 3"), {"n": degrau()}),
		"step": degrau(), "key": chave()}


## Os cartões do Ringue no quadro: o principal (trancado / degrau atual / "???") e os DESAFIO dos já vencidos sem desafio.
func cartoes() -> Array:
	var q: Array = []
	if not visivel():
		return q
	var k := _cartao_base()
	var prox := proximo()
	if not aberto():
		k.merge({"locked": true, "hidden": false, "name": _t("node_sealed_name", "???"), "nickname": "", "profile": "", "passive": {}, "challenge": {},
			"challenge_text": "", "revenge": false, "challenge_only": false, "known": false, "portrait": "", "style": {}, "fighter": "",
			"missing": falta(), "missing_text": falta_texto()})
		q.append(k)
		return q
	if prox == "":  # o 3º degrau "???": o campeão é da 8b4
		k.merge({"locked": true, "hidden": true, "name": _t("fighter_name_hidden", "???"), "nickname": _t("fighter_name_hidden", "???"), "profile": "",
			"passive": {}, "challenge": {}, "challenge_text": "", "revenge": false, "challenge_only": false, "known": false, "portrait": "", "style": {},
			"fighter": "", "missing": "", "missing_text": _t("ringue_champ_hidden", "")})
		q.append(k)
	else:
		var b: Dictionary = gs._beco.lutador_ringue(prox)
		k.merge(_cartao(b, false))
		k["missing_text"] = ""
		q.append(k)
	for f in _lutadores():
		if not bool(f.hidden) and gs._beco.so_desafio(str(f.id)):
			var d := _cartao_base()
			d.merge(_cartao(f, true))
			q.append(d)
	return q


## Cartão de um lutador (anônimo até vencer).
func _cartao(b: Dictionary, solo: bool) -> Dictionary:
	var id := str(b.id)
	var sabe: bool = int(_ficha(id).won) > 0
	var base: Dictionary = gs._beco._cartao(b, solo)
	base["night"] = "ringue"
	base["fighter"] = id
	base["step"] = int(b.step)
	base["locked"] = false
	base["hidden"] = false
	base["name"] = _t(str(b.name), "???") if sabe else _t(str(b.anon), "???")
	base["portrait"] = "portrait_" + id if sabe else "portrait_%s_silhouette" % id
	return base


## Um bloco só com o estado do Ringue para o Esconderijo.
func resumo() -> Dictionary:
	return {"visible": visivel(), "open": aberto(), "locked": not aberto(), "missing": falta(), "missing_text": falta_texto(), "step": degrau(),
		"key": chave(), "dossier": dossie()}


# ---------------------------------------------------------------- Dossiê do Ringue
## 3 fichas na ordem da chave. O que ainda não foi vencido vem vazio ("???"). A 3ª é a ficha fechada do campeão (8b4).
func dossie() -> Array:
	var r: Array = []
	var ls := _lutadores()
	var oculto := _t("fighter_name_hidden", "???")
	for i in ls.size():
		var b: Dictionary = ls[i]
		var id := str(b.id)
		if bool(b.hidden):
			var ant: Dictionary = ls[i - 1] if i > 0 else {}
			var ant_ok: bool = not ant.is_empty() and int(_ficha(str(ant.id)).won) > 0
			var tudo: bool = true
			for x in ls:
				if not bool(x.hidden) and int(_ficha(str(x.id)).won) == 0:
					tudo = false
			r.append({"fighter": id, "step": int(b.step), "hidden": true, "known": false, "won": 0, "lost": 0, "first_win_campaign": 0, "challenge": false,
				"style": {}, "style_unlocked": false, "portrait": "", "name": oculto, "nickname": oculto, "rap_sheet": "", "headline": "", "witness": "",
				"clipping": "", "profile": "", "passive": {}, "challenge_text": "", "stamp": "", "revenge": false,
				"missing_text": _t("ringue_champ_hidden", "") if tudo else gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"),
					{"nome": oculto, "n": oculto})})
			continue
		var f := _ficha(id)
		var sabe: bool = int(f.won) > 0
		var d: Dictionary = b.dossier
		var falta_t := ""
		if not sabe:
			if i == 0:
				falta_t = falta_texto() if not aberto() else ""
			elif int(_ficha(str(ls[i - 1].id)).won) == 0:
				var an: Dictionary = ls[i - 1]
				falta_t = gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"), {"nome": oculto, "n": oculto}) if int(_ficha(str(an.id)).won) == 0 else ""
			elif not aberto():
				falta_t = falta_texto()
		r.append({"fighter": id, "step": int(b.step), "hidden": false, "known": sabe, "won": int(f.won), "lost": int(f.lost),
			"first_win_campaign": int(f.first_win_campaign), "challenge": bool(f.challenge), "style": b.style.duplicate(),
			"style_unlocked": gs._beco.estilo_liberado(str(b.style.get("id", ""))), "portrait": str(d.get("portrait", "")),
			"name": _t(str(b.name), oculto) if sabe else oculto, "nickname": _t(str(b.nickname), oculto) if sabe else oculto,
			"anon": _t(str(b.anon), oculto), "rap_sheet": _t(str(d.get("rap_sheet", "")), "") if sabe else "",
			"headline": _t(str(d.get("headline", "")), "") if sabe else "", "witness": _t(str(d.get("witness", "")), "") if sabe else "",
			"clipping": _t(str(b.clipping), "") if sabe else "", "profile": str(b.profile), "passive": gs._beco._passiva_info(b),
			"challenge_text": _t(str(b.challenge.get("text", "")), ""),
			"stamp": gs.preencher(_t("dossier_won_stamp", "VENCIDO NA {n}ª CAMPANHA"), {"n": int(f.first_win_campaign)}) if sabe else "",
			"revenge": gs._beco._revanche(id), "missing_text": falta_t})
	return r


# ---------------------------------------------------------------- IR / luta: chaves extras e arte
## Chaves só do Ringue (letreiro de entrada, balão de transformação, arena, folhas da entrada). {} para os outros.
func extras(b: Dictionary) -> Dictionary:
	if not gs._beco.e_ringue(str(b.get("id", ""))):
		return {}
	var id := str(b.id)
	var noite := _noite()
	return {"ringue": true, "fighter": id, "step": int(b.step), "steps_text": gs.preencher(_t("ringue_key_step", "DEGRAU {n} DE 3"), {"n": int(b.step)}),
		"entrance_banner": _t(str(b.entrance_banner), ""), "entrance_s": float(noite.entrance_s), "transform_line": _t(str(b.transform_line), ""),
		"opp_win_line": _t(id.replace("opp_", "") + "_win", ""), "opp_lose_line": _t(id.replace("opp_", "") + "_lose", ""),
		"arena": str(noite.arena), "arena_name": _t("arena_ringue_name", ""), "arena_sub": _t("arena_ringue_sub", ""),
		"transform": transformacao(id)}


func _manifest() -> Dictionary:
	if _mapa_manifest.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
		_mapa_manifest = j if j is Dictionary else {"sprites": {}, "by_data_id": {}}
	return _mapa_manifest


## A transformação (só visual): o lutador entra "humano" (`entrance`, loop) e vira na 2ª metade do `entrance_s`; a tela SEGURA o
## `peak_frame` do `transform` enquanto o balão `transform_line` está na tela. Folha maior que a da luta (128x136, pivô 64,130).
func transformacao(id: String) -> Dictionary:
	var m := _manifest()
	var acoes: Dictionary = m.get("by_data_id", {}).get(id, {}).get("actions", {})
	var spr: Dictionary = m.get("sprites", {})
	var ent: Dictionary = spr.get(str(acoes.get("entrance", "")), {})
	var tra: Dictionary = spr.get(str(acoes.get("transform", "")), {})
	return {"entrance": str(acoes.get("entrance", "")), "entrance_frames": int(ent.get("frames", 0)), "entrance_fps": float(ent.get("fps", 0.0)),
		"transform": str(acoes.get("transform", "")), "transform_frames": int(tra.get("frames", 0)), "transform_fps": float(tra.get("fps", 0.0)),
		"peak_frame": int(tra.get("peak_frame", 0)), "hold_peak": true, "frame_size": [128, 136], "pivot": [64, 130],
		"start_at": 0.5}  # fração do entrance_s em que a transformação começa


## Mapa da arte da noite do Ringue (mesmo formato do `arte_da_noite` do beco).
func arte(id: String) -> Dictionary:
	var m := _manifest()
	var vulto := str(m.get("by_data_id", {}).get("alley_fight", {}).get("vulto", "vulto_fight"))
	var t := transformacao(id)
	return {"opponent": id, "vulto": vulto, "arena": str(_noite().get("arena", "arena_ringue")), "portrait": "portrait_" + id,
		"silhouette": "portrait_%s_silhouette" % id, "entrance": t.entrance, "transform": t.transform, "peak_frame": t.peak_frame,
		"entrance_frame": {"w": 128, "h": 136, "pivot": [64, 130]}, "hold_peak": true}
