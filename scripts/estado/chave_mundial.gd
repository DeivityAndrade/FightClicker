extends RefCounted
## Fase 10a: Chave mundial do Gato Preto (só no complexo e no templo): destrave (cinturão mundial + Vampiro + lenda 150), quadro, Dossiê,
## pistas do Capivarão, álbum de páginas de quadrinho, capuz que volta lá só para ela.
## Design: docs/fases/fase10a-design.md; API para a UI: docs/fases/fase10a-api.md; números: data/ronda.json -> nights.world.
## A noite em si (IR, aproximação, prévia, LUTAR com gravação única) é a da briga de beco (`briga_beco.gd`): o vilão entra no mesmo
## `alvo(id)`, já com as pistas aplicadas. Sorteio: só `_rng_ronda`. Save: `permanent.black_cat.world` e `world_seen` (opcionais).

var gs: EstadoJogo  # o GameState (autoload)
var _mapa_manifest: Dictionary = {}
var _quadros := 0  # contador do reenvio do gatilho da fala do Osmar (B5)
const FALA_OSMAR := "cl_ginasio_rua9"


func _init(g: EstadoJogo) -> void:
	gs = g


func noite() -> Dictionary:
	return gs.ronda_cfg.noites.get("world", {})


func lutadores() -> Array:
	return noite().get("fighters", [])


func _t(chave: String, padrao: String = "") -> String:
	return gs.texto_ui(chave, padrao)


func _ficha(id: String) -> Dictionary:
	return gs._beco._ficha(id)


func existe() -> bool:
	return not noite().is_empty() and bool(noite().get("disponivel", false))


## O vilão base (sem pistas) ou {} (o 3º degrau escondido não luta).
func lutador(id: String) -> Dictionary:
	if id == "":
		return {}
	for f in lutadores():
		if str(f.id) == id and not bool(f.get("hidden", false)):
			return f
	return {}


func e_mundo(id: String) -> bool:
	return not lutador(id).is_empty()


func pistas_max() -> int:
	return int(noite().get("clues", {}).get("max", 0))


func pistas(id: String) -> int:
	return clampi(int(_ficha(id).get("clues", 0)), 0, pistas_max())


## O vilão com as pistas aplicadas (passiva afrouxada só à noite; a mesma conta do simulador `com_pistas`). {} se o id não é da chave.
func alvo(id: String) -> Dictionary:
	var f := lutador(id)
	if f.is_empty():
		return {}
	return com_pistas(f, pistas(id))


func com_pistas(f: Dictionary, n: int) -> Dictionary:
	var g := f.duplicate(true)
	if n <= 0 or not (g.get("passive", {}) is Dictionary):
		return g
	var c: Dictionary = noite().clues
	var corte := float(g.get("clue", {}).get("agility_cut", 0.0))  # B3: cada pista tira esta fração da AGILIDADE (a conta de `magno_agil` do simulador)
	if corte > 0.0:
		g["agility"] = maxf(0.0, float(f.agility) * (1.0 - corte * n))
	var pv: Dictionary = g.passive
	if pv.has("guard"):
		pv.guard["taken_mult"] = minf(1.0, float(pv.guard.taken_mult) + n * float(c.guard_add))
	for tipo in pv.get("locks", {}):
		var campos: Dictionary = pv.locks[tipo]
		for k in campos:
			var ks := str(k)
			if ks.ends_with("_base") or ks.ends_with("_cap") or ks in ["ko_per_streak", "ko_per_charge", "spin_ko"]:
				campos[k] = minf(1.0, float(campos[k]) + n * float(c.lock_add))
	return g


# ---------------------------------------------------------------- save: permanent.black_cat.world / world_seen
func bloco_save() -> Dictionary:
	var d = gs.permanente.get("black_cat", {})
	var a = d.get("world", {}) if d is Dictionary else {}
	return a if a is Dictionary else {}


func _vistos() -> Array:
	var d = gs.permanente.get("black_cat", {})
	var a = d.get("world_seen", []) if d is Dictionary else []
	return a if a is Array else []


func _ids_fala_validos() -> Array:
	var ids: Array = noite().get("capivarao", {}).get("lines", {}).keys()
	for f in lutadores():
		if not bool(f.get("hidden", false)):
			ids.append("clue_" + str(f.id))
	for pg in noite().get("comic", {}).get("pages", []):
		ids.append("album:" + str(pg.id))
	return ids


## `world_seen` do save: só ids de fala conhecidos, sem repetir. Lixo removido.
func validar_vistos(v: Variant) -> Array:
	var r: Array = []
	if not (v is Array):
		return r
	var ok := _ids_fala_validos()
	for x in v:
		if x is String and x in ok and not (x in r):
			r.append(x)
	return r


# ---------------------------------------------------------------- onde e destrave
func no_local() -> bool:
	return existe() and gs.local_id in noite().locations


func cinturoes_mundiais() -> int:
	var n := int(gs.permanente.get("world_belts", 0))
	if gs.cinturao_mundial():
		n = maxi(n, 1)
	return n


## O que falta, na ordem do design (§3): "" (aberta e no lugar certo) | "world_belts_min" | "ringue_won" | "legend_min" |
## "city" (aberta, mas fora do complexo/templo) | "unavailable".
func falta() -> String:
	if not existe() or not gs._ronda.ronda_aberta():
		return "unavailable"
	var rq: Dictionary = noite().requires
	if cinturoes_mundiais() < int(rq.world_belts_min):
		return "world_belts_min"
	var rw := str(rq.ringue_won)
	if rw != "" and int(_ficha(rw).won) < 1:
		return "ringue_won"
	if int(gs._ronda.lenda().legend) < int(rq.legend_min):
		return "legend_min"
	if not no_local():
		return "city"
	return ""


## Destravada (as 3 travas), em qualquer lugar.
func aberta() -> bool:
	var f := falta()
	return f == "" or f == "city"


func falta_texto() -> String:
	match falta():
		"world_belts_min":
			return _t("world_lock_belt", "PRECISA DO CINTURÃO MUNDIAL")
		"ringue_won":
			var nome := _t(str(gs._beco.lutador_ringue(str(noite().requires.ringue_won)).get("nickname", "")), "???")
			return gs.preencher(_t("world_lock_ringue", "VENÇA O {nome} NO RINGUE"), {"nome": nome, "n": nome})
		"legend_min":
			return gs.preencher(_t("world_lock_legend", "PRECISA DE {n} DE LENDA"), {"n": int(noite().requires.legend_min)})
		"city":
			return _t("world_city_only", "SÓ NO COMPLEXO E NO TEMPLO")
	return ""


## Id do próximo vilão ainda não vencido ("" = os com lutador já foram vencidos; sobra o "???").
func proximo() -> String:
	for f in lutadores():
		if bool(f.get("hidden", false)):
			return ""
		if int(_ficha(str(f.id)).won) == 0:
			return str(f.id)
	return ""


func _desafio_pendente() -> bool:
	for f in lutadores():
		if not bool(f.get("hidden", false)) and gs._beco.so_desafio(str(f.id)):
			return true
	return false


func alguma_vitoria() -> bool:
	for f in lutadores():
		if not bool(f.get("hidden", false)) and int(_ficha(str(f.id)).won) > 0:
			return true
	return false


## Aberta, no complexo/templo e com algo a fazer (próximo degrau lutável ou desafio pendente). É o que liga o relógio do capuz lá.
func tem_noite() -> bool:
	return falta() == "" and (proximo() != "" or _desafio_pendente())


## O Esconderijo abre em "modo chave mundial" (o quadro só tem os cartões da chave)?
func modo_chave() -> bool:
	return no_local() and tem_noite()


func pode_ir(id: String) -> bool:
	return falta() == "" and e_mundo(id) and (id == proximo() or gs._beco.so_desafio(id))


## Degrau atual (1..3; o 3º é o "???" da 10b). Calculado do save.
func degrau() -> int:
	var id := proximo()
	if id != "":
		return int(lutador(id).step)
	var ls := lutadores()
	return int(ls[-1].step) if not ls.is_empty() else 1


func _passo_texto(n: int) -> String:
	return gs.preencher(_t("world_key_step", "DEGRAU {n} DE 3"), {"n": mini(n, 3)})


func _ultimo_visivel() -> int:
	var m := 0
	for f in lutadores():
		if not bool(f.get("hidden", false)):
			m = maxi(m, int(f.step))
	return m


# ---------------------------------------------------------------- quadro ESTA NOITE
func chave() -> Array:
	var r: Array = []
	var atual := degrau()
	for f in lutadores():
		var oculto := bool(f.get("hidden", false))
		var estado := "hidden"
		if not oculto:
			estado = "won" if int(_ficha(str(f.id)).won) > 0 else ("current" if int(f.step) == atual else "next")
		elif int(f.step) == atual:
			estado = "current"
		var op := str(f.id)
		r.append({"step": int(f.step), "id": op, "state": estado, "hidden": oculto, "portrait": "portrait_" + op if not oculto else "",
			"silhouette": "portrait_%s_silhouette" % op if not oculto else ""})
	return r


func visivel() -> bool:
	if not existe():
		return false
	if no_local():
		return tem_noite()
	return gs._ringue.aberto() or aberta() or alguma_vitoria()


func _cartao_base() -> Dictionary:
	return {"night": "world", "world": true, "steps_text": _passo_texto(degrau()), "step": degrau(), "key": chave()}


func _cartao(b: Dictionary, solo: bool) -> Dictionary:
	var id := str(b.id)
	var sabe: bool = int(_ficha(id).won) > 0
	var base: Dictionary = gs._beco._cartao(b, solo)
	base["night"] = "world"
	base["world"] = true
	base["fighter"] = id
	base["step"] = int(b.step)
	base["locked"] = false
	base["hidden"] = false
	base["name"] = _t(str(b.name), "???") if sabe else _t(str(b.anon), "???")
	base["portrait"] = "portrait_" + id if sabe else "portrait_%s_silhouette" % id
	base["clues"] = pistas(id)
	base["clues_max"] = pistas_max()
	base["missing_text"] = ""
	return base


## Os cartões da chave no quadro: o principal (trancado / "só no complexo" / degrau atual) e os DESAFIO dos vencidos sem desafio.
func cartoes() -> Array:
	var q: Array = []
	if not visivel():
		return q
	var k := _cartao_base()
	var f := falta()
	if f != "":
		k.merge({"locked": true, "hidden": false, "name": _t("node_sealed_name", "???"), "nickname": "", "profile": "", "passive": {}, "challenge": {},
			"challenge_text": "", "revenge": false, "challenge_only": false, "known": false, "portrait": "", "style": {}, "fighter": "",
			"missing": f, "missing_text": falta_texto()})
		q.append(k)
		return q
	var prox := proximo()
	if prox != "":
		k.merge(_cartao(lutador(prox), false))
		k["steps_text"] = _passo_texto(degrau())
		q.append(k)
	for b in lutadores():
		if not bool(b.get("hidden", false)) and gs._beco.so_desafio(str(b.id)):
			var d := _cartao_base()
			d.merge(_cartao(b, true))
			q.append(d)
	return q


## Monta o quadro final: no modo chave só há os cartões da chave e o resto vira "SÓ NA CIDADE" (sem IR); fora dele a chave vai no fim.
func quadro(q: Array) -> Array:
	if not existe():
		return q
	if modo_chave():
		var r: Array = cartoes()
		for c in q:
			var d: Dictionary = (c as Dictionary).duplicate()
			d["city_only"] = true
			d["city_text"] = _t("world_city_card", "SÓ NA CIDADE")
			r.append(d)
		return r
	q.append_array(cartoes())
	return q


## Um bloco só com o estado da chave para o Esconderijo.
func resumo() -> Dictionary:
	return {"visible": visivel(), "open": aberta(), "mode": modo_chave(), "locked": not aberta(), "missing": falta(), "missing_text": falta_texto(),
		"step": degrau(), "key": chave(), "dossier": dossie(), "album": album(), "cover": album_capa(), "ally": aliado(),
		"closed": proximo() == "" and not alguma_pendencia_de_luta()}


func alguma_pendencia_de_luta() -> bool:
	return proximo() != "" or _desafio_pendente()


# ---------------------------------------------------------------- Dossiê
func dossie() -> Array:
	var r: Array = []
	var ls := lutadores()
	var oculto := _t("fighter_name_hidden", "???")
	for i in ls.size():
		var b: Dictionary = ls[i]
		var id := str(b.id)
		if bool(b.get("hidden", false)):
			var tudo := true
			for x in ls:
				if not bool(x.get("hidden", false)) and int(_ficha(str(x.id)).won) == 0:
					tudo = false
			r.append({"fighter": id, "step": int(b.step), "hidden": true, "known": false, "won": 0, "lost": 0, "first_win_campaign": 0, "challenge": false,
				"style": {}, "style_unlocked": false, "portrait": "", "name": oculto, "nickname": oculto, "rap_sheet": "", "headline": "", "witness": "",
				"clipping": "", "profile": "", "passive": {}, "challenge_text": "", "stamp": "", "revenge": false, "clues": 0, "clue_line": "",
				"ally_clue": _t(str(noite().capivarao.lines.get("boss_clue", "")), "") if tudo else "",
				"missing_text": _t("world_champ_hidden", "") if tudo else gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"), {"nome": oculto, "n": oculto})})
			continue
		var f := _ficha(id)
		var sabe: bool = int(f.won) > 0
		var d: Dictionary = b.dossier
		var falta_t := ""
		if not sabe:
			if i == 0:
				falta_t = falta_texto() if falta() != "" else ""
			elif int(_ficha(str(ls[i - 1].id)).won) == 0:
				falta_t = gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"), {"nome": oculto, "n": oculto})
			elif falta() != "":
				falta_t = falta_texto()
		var cl: Array = b.get("clue_lines", [])
		r.append({"fighter": id, "step": int(b.step), "hidden": false, "known": sabe, "won": int(f.won), "lost": int(f.lost),
			"first_win_campaign": int(f.first_win_campaign), "challenge": bool(f.challenge), "style": b.style.duplicate(),
			"style_unlocked": gs._beco.estilo_liberado(str(b.style.get("id", ""))), "portrait": str(d.get("portrait", "")),
			"name": _t(str(b.name), oculto) if sabe else oculto, "nickname": _t(str(b.nickname), oculto) if sabe else oculto,
			"anon": _t(str(b.anon), oculto), "rap_sheet": _t(str(d.get("rap_sheet", "")), "") if sabe else "",
			"headline": _t(str(d.get("headline", "")), "") if sabe else "", "witness": _t(str(d.get("witness", "")), "") if sabe else "",
			"clipping": _t(str(b.clipping), "") if sabe else "", "profile": str(b.profile), "passive": gs._beco._passiva_info(b),
			"challenge_text": _t(str(b.challenge.get("text", "")), ""),
			"stamp": gs.preencher(_t("dossier_won_stamp", "VENCIDO NA {n}ª CAMPANHA"), {"n": int(f.first_win_campaign)}) if sabe else "",
			"revenge": gs._beco._revanche(id), "missing_text": falta_t, "clues": pistas(id), "clues_max": pistas_max(),
			"clue_label": _t("world_dossier_clue", "PISTA DO CAPIVARÃO:"), "clue_line": _t(str(cl[0]), "") if sabe and not cl.is_empty() else "",
			"comic_page": _pagina_de(id)})
	return r


# ---------------------------------------------------------------- álbum
func _pagina_de(lutador_id: String) -> String:
	for pg in noite().get("comic", {}).get("pages", []):
		if str(pg.fighter) == lutador_id:
			return str(pg.id)
	return ""


## A capa (só com a chave aberta): {id, image, title} ou {}.
func album_capa() -> Dictionary:
	var c: Dictionary = noite().get("comic", {}).get("cover", {})
	if c.is_empty() or not (aberta() or alguma_vitoria()):
		return {}
	return {"id": str(c.id), "image": str(c.image), "title": _t(str(c.title), "")}


## As páginas na ordem da chave: {id, fighter, image, rare, title, artist, caption, locked false} ou {id, fighter, locked true, title "???"}.
## Derivada do save: vilão vencido = página; desafio cumprido = a versão rara.
func album() -> Array:
	var r: Array = []
	for pg in noite().get("comic", {}).get("pages", []):
		var f := _ficha(str(pg.fighter))
		if int(f.won) < 1:
			r.append({"id": str(pg.id), "fighter": str(pg.fighter), "locked": true, "title": _t("comic_locked", "???")})
			continue
		var rara: bool = bool(f.challenge)
		r.append({"id": str(pg.id), "fighter": str(pg.fighter), "locked": false, "rare": rara,
			"image": str(pg.image_rare) if rara and str(pg.image_rare) != "" else str(pg.image), "title": _t(str(pg.title), ""),
			"artist": _t(str(pg.artist), ""), "caption": _t(str(pg.caption), "")})
	return r


# ---------------------------------------------------------------- Capivarão (aliado): falas fixas, derivadas do save
func aliado() -> Dictionary:
	var c: Dictionary = noite().get("capivarao", {})
	var p := fala_pendente()
	return {"name": _t("capi_name", "CAPIVARÃO"), "bust": str(c.get("bust", "")), "line_id": p, "line": fala_texto(p) if p != "" else ""}


func _visto(id: String) -> bool:
	return id in _vistos()


## Id da fala devida do Capivarão ("" = nenhuma): unlock, first (modo chave), win_N, clue_<id> (pista de onde) e boss_clue, na ordem.
## Só persistidas aqui; `loss`, `empty` e `album` são pontuais (ver `fala_texto`).
func fala_pendente() -> String:
	if not aberta():
		return ""
	var ls: Array = lutadores().filter(func(x: Dictionary) -> bool: return not bool(x.get("hidden", false)))
	var lines: Dictionary = noite().capivarao.lines
	if not _visto("unlock") and lines.has("unlock"):
		return "unlock"
	if modo_chave() and not _visto("first") and lines.has("first"):
		return "first"
	var anterior_ok := true
	for f in ls:
		var id := str(f.id)
		var venceu: bool = int(_ficha(id).won) > 0
		var chave_win := "win_%d" % int(f.step)
		if venceu:
			if lines.has(chave_win) and not _visto(chave_win):
				return chave_win
		elif anterior_ok and not _visto("clue_" + id) and not (f.get("clue_lines", []) as Array).is_empty():
			return "clue_" + id
		anterior_ok = venceu
	if anterior_ok and not ls.is_empty() and lines.has("boss_clue") and not _visto("boss_clue"):
		return "boss_clue"
	return ""


## O texto de uma fala (devida ou pontual: first, empty, unlock, win_N, loss, boss_clue, album, clue_<id>).
func fala_texto(id: String) -> String:
	if id.begins_with("clue_"):
		var cl: Array = lutador(id.substr(5)).get("clue_lines", [])
		return _t(str(cl[0]), "") if not cl.is_empty() else ""
	return _t(str(noite().get("capivarao", {}).get("lines", {}).get(id, "")), "")


## A UI mostrou a fala: grava como dita (e salva). "album" marca todas as páginas atuais como vistas. Id desconhecido = nada.
func fala_dita(id: String) -> void:
	var ditas: Array = _vistos().duplicate()
	if id == "album":
		for pg in album():
			if not bool(pg.locked) and not ("album:" + str(pg.id) in ditas):
				ditas.append("album:" + str(pg.id))
	elif id in _ids_fala_validos() and not (id in ditas) and not id.begins_with("album:"):
		ditas.append(id)
	else:
		return
	gs._ronda._bc_gravar({"world_seen": ditas})
	gs.salvar()


## A fala do álbum ("tem desenho novo na parede"): {id, text} se há página nova desde a última vez que o álbum foi aberto; senão {}.
func fala_album() -> Dictionary:
	var lines: Dictionary = noite().get("capivarao", {}).get("lines", {})
	if not lines.has("album"):
		return {}
	for pg in album():
		if not bool(pg.locked) and not _visto("album:" + str(pg.id)):
			return {"id": "album", "text": fala_texto("album")}
	return {}


# ---------------------------------------------------------------- marco e gatilho da fala do Osmar (cl_ginasio_rua9)
## Chamado todo quadro (barato): quando a chave abre pela 1ª vez grava o marco `world_key_opened` e dispara o gatilho dele.
func checar_abertura() -> void:
	if gs.ronda_ativa != "" or not gs.fim.is_empty() or not existe():
		return
	if gs.marco("world_key_opened"):
		# B5: a vaga de fala pode estar ocupada quando a chave abre e descartar o gatilho. O marco já existe, então o gatilho é
		# reenviado (a cada ~1 s) até a fala tocar (entrar em `lines_seen`). Nunca há mais de um na fila.
		if gs.escola.lines_seen.has(FALA_OSMAR):
			return
		_quadros += 1
		if _quadros >= 60 and aberta() and not gs._gatilhos_quadro.any(func(g: Dictionary) -> bool: return str(g.id) == "world_key_opened"):
			_quadros = 0
			gs.disparar_gatilho("world_key_opened")
		return
	if not aberta():
		return
	if gs._escola._gravar_marco("world_key_opened"):
		gs.disparar_gatilho("world_key_opened")


# ---------------------------------------------------------------- IR / prévia / luta: chaves extras e arte
## Chaves só da chave mundial (letreiro, arena, momento, sinais, pistas). {} para os outros.
func extras(b: Dictionary) -> Dictionary:
	var id := str(b.get("id", ""))
	if not e_mundo(id):
		return {}
	var n := noite()
	var sinal := {}
	for k in b.get("signal", {}):
		sinal[k] = _t(str(b.signal[k]), str(b.signal[k])) if str(k).ends_with("_text") else b.signal[k]
	return {"world": true, "fighter": id, "step": int(b.step), "steps_text": _passo_texto(int(b.step)),
		"entrance_banner": _t(str(b.entrance_banner), ""), "entrance_s": float(n.entrance_s),
		"opp_win_line": _t(id + "_win", ""), "opp_lose_line": _t(id + "_lose", ""),
		"arena": str(n.arena), "arena_name": _t("arena_noite_mundial_name", ""), "arena_sub": _t("arena_noite_mundial_sub", ""),
		"moment": b.get("moment", {}).duplicate(), "signal": sinal, "clues": pistas(id), "clues_max": pistas_max()}


## Da prévia: pistas e a linha do efeito (só com pista; honesta, a conta já usa a passiva afrouxada).
func previa_extra(b: Dictionary) -> Dictionary:
	var id := str(b.get("id", ""))
	if not e_mundo(id):
		return {}
	var n := pistas(id)
	var r := {"clues": n, "clues_max": pistas_max()}
	if n > 0:
		r["clue_line"] = gs.preencher(_t("world_clue_line", "PISTA DO CAPIVARÃO: {n}/2"), {"n": n, "max": pistas_max()})
		r["clue_effect_line"] = _t(id + "_clue_effect", "")
	return r


func _manifest() -> Dictionary:
	if _mapa_manifest.is_empty():
		var j = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/manifest.json"))
		_mapa_manifest = j if j is Dictionary else {"sprites": {}, "by_data_id": {}}
	return _mapa_manifest


## Mapa da arte da noite do vilão (mesmo formato do `arte_da_noite` do beco; sem transformação).
func arte(id: String) -> Dictionary:
	var m := _manifest()
	var vulto := str(m.get("by_data_id", {}).get("alley_fight", {}).get("vulto", "vulto_fight"))
	var acoes: Dictionary = m.get("by_data_id", {}).get(id, {}).get("actions", {})
	return {"opponent": id, "vulto": vulto, "arena": str(noite().get("arena", "arena_noite_mundial")), "portrait": "portrait_" + id,
		"silhouette": "portrait_%s_silhouette" % id, "entrance": str(acoes.get("entrance", "")), "transform": "", "peak_frame": 0,
		"entrance_frame": {"w": 128, "h": 136, "pivot": [64, 130]}, "hold_peak": false}


## Campos do prêmio só da chave mundial. `pista_nova` = a derrota deu 1 pista agora.
func premio_extra(b: Dictionary, venceu: bool, primeira: bool, novo_desafio: bool, pista_nova: bool) -> Dictionary:
	var id := str(b.id)
	var passo := int(b.step)
	var n := pistas(id)
	var pagina := _pagina_de(id)
	var cl: Array = b.get("clue_lines", [])
	var r := {"night": "world", "world": true, "fighter": id, "step": passo, "step_won": passo if primeira else 0, "key_advanced": primeira,
		"steps_text": _passo_texto(passo), "clue_new": 1 if pista_nova else 0, "clues": n, "clues_max": pistas_max(),
		"clue_new_line": _t("world_clue_new", "") if pista_nova else "",
		"clue_line": _t(str(cl[n]), "") if pista_nova and n < cl.size() else "",
		"comic_page_new": pagina if primeira else "", "comic_rare_new": pagina if novo_desafio else "",
		"opp_balloon": _t(id + ("_lose" if venceu else "_win"), ""), "ally_id": "", "ally_line": ""}
	if primeira:
		r["title"] = _t("world_win_title", "DEGRAU VENCIDO")
		r["line"] = _t("world_win_line_final" if passo >= _ultimo_visivel() else "world_win_line", "")
	elif not venceu:
		r["sub"] = _t("world_lose_sub", "")
	var pend := "loss" if not venceu else fala_pendente()
	if pend != "":
		r["ally_id"] = pend
		r["ally_line"] = fala_texto(pend)
	return r
