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
	if gs._final.e_final(id):  # 10c1: o Capitão Naufrágio vive fora da lista `fighters`, mas luta e salva como os outros
		return gs._final.lutador()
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
	if g.get("passive", {}) is Dictionary and (g.passive as Dictionary).has("read"):
		return _com_leitura(g, f, n)
	if (g.get("passive", {}) is Dictionary) and (g.passive as Dictionary).has("tide"):  # 10c1: A MARÉ CHEIA: a pista vira passo da maré (o `preparar` resolve)
		g.passive.tide["clues"] = clampi(n, 0, pistas_max())
		g.passive.tide["steps"] = (f.get("clue", {}) as Dictionary).get("steps", []).duplicate(true)
		return g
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


## 10b: o JÁ VI ISSO do Cornélio. `locks = {tipo do SEU jeito principal: read[tipo]}` (a conta do Bento, sem guarda); cada pista soma `lock_add` a
## TODOS os campos da leitura (teto 1, inclusive o `damage_mult`) e corta a agilidade dele. Sem arte (ou jeito que ele não lê): só `{id}`.
func _com_leitura(g: Dictionary, f: Dictionary, n: int) -> Dictionary:
	var c: Dictionary = noite().clues
	var corte := float(g.get("clue", {}).get("agility_cut", 0.0))
	if corte > 0.0 and n > 0:
		g["agility"] = maxf(0.0, float(f.agility) * (1.0 - corte * n))
	var lido: Dictionary = f.passive.read
	var r := {"id": str(f.passive.id)}
	var tipo := gs._nacional.tipo_do_jogador()
	if tipo != "" and lido.has(tipo):
		var campos: Dictionary = (lido[tipo] as Dictionary).duplicate()
		for k in campos:
			campos[k] = minf(1.0, float(campos[k]) + n * float(c.lock_add))
		r["locks"] = {tipo: campos}
	g["passive"] = r
	return g


# ---------------------------------------------------------------- 10b: o chefe de 2 fases
## Id do vilão que luta em 2 fases ("" = nenhum, ou ainda escondido).
func chefe_id() -> String:
	for f in lutadores():
		if not bool(f.get("hidden", false)) and not (f.get("phase1", {}) as Dictionary).is_empty():
			return str(f.id)
	return ""


func duas_fases(id: String) -> bool:
	return id != "" and id == chefe_id()


## O lutador de uma fase (1 = Magno "com tudo", sem pistas; 2 = o próprio chefe com as pistas e a leitura). `pistas_n` -1 = as do save.
func adv_fase(fase: int, pistas_n: int = -1, id: String = "") -> Dictionary:
	var cid := id if id != "" else chefe_id()
	var f := lutador(cid)
	if f.is_empty():
		return {}
	var n := pistas(cid) if pistas_n < 0 else pistas_n
	if fase == 2:
		return com_pistas(f, n)
	var p1: Dictionary = f.phase1
	var base := lutador(str(p1.passive_from))
	return {"id": str(p1.id), "name": str(p1.name), "nickname": str(p1.nickname), "profile": str(p1.profile), "strength": p1.strength,
		"agility": p1.agility, "endurance": p1.endurance, "passive": (base.get("passive", {}) as Dictionary).duplicate(true), "look": str(p1.look),
		"signal": base.get("signal", {}).duplicate(true), "moment": base.get("moment", {}).duplicate(true)}


## A virada: longa (5 s, carta 1,2 s) enquanto o coelho não tinha sido visto ANTES desta luta; curta depois. `visto` = o `phase2_seen` de antes
## (no `lutar`, o de antes de gravar: a vitória já gravada não pode encurtar a 1ª virada).
func turn_info(id: String, visto: bool) -> Dictionary:
	var f := lutador(id)
	var entre: Dictionary = f.between
	var carta: Dictionary = f.get("moment", {})
	return {"turn_s": float(entre.turn_s_short) if visto else float(entre.turn_s), "banner": _t(str(entre.banner), ""),
		"card_s": float(carta.get("card_s_short", 0.6)) if visto else float(carta.get("card_s", 1.2)),
		"card_icon": gs.arte_id if not gs.motor.passiva.is_empty() else "", "card_type": str(gs.motor.passiva.get("type", "")), "plan_b_card": false}


func _entre(id: String) -> Dictionary:
	return lutador(id).get("between", {"carry_life": true, "heal": 0.0})


## A luta inteira com os motores e a semente (o mesmo `rng` segue da fase 1 para a 2). Sem registro de eventos se `registro` falso.
## Devolve {win, phase_end (1|2), life_start_2 (0 se não houve), pct_player (final; sem carry = 1 - vida perdida somada), phases [r1, r2?], final}.
func luta_inteira(m1: Luta, m2: Luta, cen1: Dictionary, cen2: Dictionary, rng: RandomNumberGenerator, carry: bool, heal: float, registro: bool) -> Dictionary:
	var sem := PackedFloat64Array()
	var r1 := m1.rodar(cen1, rng, sem, registro)
	if not bool(r1.win):
		return {"win": false, "phase_end": 1, "life_start_2": 0.0, "pct_player": 0.0, "phases": [r1], "final": r1}
	var v := clampf(float(r1.pct_player) + heal, 0.0, 1.0) if carry else 1.0
	var c2 := cen2.duplicate()
	c2["life0"] = v
	var r2 := m2.rodar(c2, rng, sem, registro)
	var pct := 0.0
	if bool(r2.win):
		pct = float(r2.pct_player) if carry else maxf(0.0, 1.0 - ((1.0 - float(r1.pct_player)) + (1.0 - float(r2.pct_player))))
	return {"win": bool(r2.win), "phase_end": 2, "life_start_2": v, "pct_player": pct, "phases": [r1, r2], "final": r2}


## Luta inteira do chefe com 1 semente. `opc`: id, pistas, carry (bool), heal. `jog` = atributos crus. Motores escolhidos com a vida cheia (9a).
func chefe_fases(jog: Array, tatica: String, semente: int, registro: bool = false, opc: Dictionary = {}) -> Dictionary:
	var id := str(opc.get("id", chefe_id()))
	var n := int(opc.get("pistas", pistas(id)))
	var a1: Array = gs._beco._array(adv_fase(1, n, id))
	var a2: Array = gs._beco._array(adv_fase(2, n, id))
	var m1: Luta = gs._linhagem.motor_para(a1, tatica, jog)
	var m2: Luta = gs._linhagem.motor_para(a2, tatica, jog)
	var entre := _entre(id)
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var r := luta_inteira(m1, m2, m1.preparar(jog, a1, tatica), m2.preparar(jog, a2, tatica), rng, bool(opc.get("carry", entre.carry_life)),
		float(opc.get("heal", entre.heal)), registro)
	var tem_b: bool = gs.motor_b != null
	r["plan_b_1"] = tem_b and m1 == gs.motor_b
	r["plan_b_2"] = tem_b and m2 == gs.motor_b
	r["motors"] = [m1, m2]
	r["adv"] = [a1, a2]
	return r


## A prévia: sementes 1..n da luta inteira. {chance, wins, n, phase1, phase2 (condicional), phase1_wins, cond_wins (desafio), life1_mean}.
func chance_chefe(jog: Array, tatica: String, n: int = 200, opc: Dictionary = {}) -> Dictionary:
	var id := str(opc.get("id", chefe_id()))
	var np := int(opc.get("pistas", pistas(id)))
	var a1: Array = gs._beco._array(adv_fase(1, np, id))
	var a2: Array = gs._beco._array(adv_fase(2, np, id))
	var m1: Luta = gs._linhagem.motor_para(a1, tatica, jog)
	var m2: Luta = gs._linhagem.motor_para(a2, tatica, jog)
	var c1 := m1.preparar(jog, a1, tatica)
	var c2 := m2.preparar(jog, a2, tatica)
	var entre := _entre(id)
	var carry := bool(opc.get("carry", entre.carry_life))
	var heal := float(opc.get("heal", entre.heal))
	var ml := float(lutador(id).get("challenge", {}).get("min_life", 0.0))
	var rng := RandomNumberGenerator.new()
	var w := 0
	var w1 := 0
	var cw := 0
	var vsoma := 0.0
	for s in range(1, n + 1):
		rng.seed = s
		var r := luta_inteira(m1, m2, c1, c2, rng, carry, heal, false)
		if int(r.phase_end) == 2:
			w1 += 1
			vsoma += float(r.life_start_2)
		if bool(r.win):
			w += 1
			if float(r.pct_player) >= ml - 1.0e-9:
				cw += 1
	return {"chance": float(w) / float(n), "wins": w, "n": n, "phase1": float(w1) / float(n), "phase1_wins": w1,
		"phase2": (float(w) / float(w1)) if w1 > 0 else 0.0, "cond_wins": cw, "life1_mean": (vsoma / float(w1)) if w1 > 0 else 0.0}


func fase2_vista(id: String) -> bool:
	var d = bloco_save().get(id, {})
	return d is Dictionary and bool(d.get("phase2_seen", false)) or int(_ficha(id).won) > 0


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
	for pg in (noite().get("comic", {}).get("pages", []) as Array) + gs._final.paginas(true):
		ids.append("album:" + str(pg.id))
	ids.append_array(gs._final.ids_fala())
	return ids


## As páginas do álbum, na ordem: as da chave e (10c1) as 2 últimas, do capítulo final.
func paginas() -> Array:
	return (noite().get("comic", {}).get("pages", []) as Array) + gs._final.paginas()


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
	return falta() == "" and (proximo() != "" or _desafio_pendente() or gs._final.tem_noite())


## O Esconderijo abre em "modo chave mundial" (o quadro só tem os cartões da chave)?
func modo_chave() -> bool:
	return no_local() and tem_noite()


func pode_ir(id: String) -> bool:
	if gs._final.e_final(id):
		return falta() == "" and gs._final.pode_ir(id)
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
		return tem_noite() or (aberta() and gs._final.cartao_visivel())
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
	q.append_array(gs._final.cartoes())  # 10c1: o cartão CAPÍTULO FINAL (depois do Cornélio, não é degrau)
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
		"closed": proximo() == "" and not alguma_pendencia_de_luta(), "final": gs._final.resumo()}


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
		var falta_t := ""
		if int(_ficha(id).won) == 0:
			if i == 0:
				falta_t = falta_texto() if falta() != "" else ""
			elif int(_ficha(str(ls[i - 1].id)).won) == 0:
				falta_t = gs.preencher(_t("dossier_missing_prev", "VENÇA {nome} PRIMEIRO"), {"nome": oculto, "n": oculto})
			elif falta() != "":
				falta_t = falta_texto()
		r.append(entrada_dossie(b, falta_t))
	var fim: Dictionary = gs._final.dossie_entrada()  # 10c1: a ficha do Capitão Naufrágio, depois dos 3 degraus
	if not fim.is_empty():
		r.append(fim)
	return r


## Uma ficha do Dossiê de um lutador visível (`falta_t` = o que falta, se não foi vencido).
func entrada_dossie(b: Dictionary, falta_t: String) -> Dictionary:
	var id := str(b.id)
	var oculto := _t("fighter_name_hidden", "???")
	var f := _ficha(id)
	var sabe: bool = int(f.won) > 0
	var d: Dictionary = b.dossier
	var cl: Array = b.get("clue_lines", [])
	return {"fighter": id, "step": int(b.step), "hidden": false, "known": sabe, "won": int(f.won), "lost": int(f.lost),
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
		"comic_page": _pagina_de(id)}


# ---------------------------------------------------------------- álbum
func _pagina_de(lutador_id: String) -> String:
	for pg in paginas():
		if str(pg.fighter) == lutador_id:
			return str(pg.id)
	return ""


## A capa (só com a chave aberta): {id, image, title} ou {}.
func album_capa() -> Dictionary:
	var c: Dictionary = noite().get("comic", {}).get("cover", {})
	if c.is_empty() or not (aberta() or alguma_vitoria()):
		return {}
	var r := {"id": str(c.id), "image": str(c.image), "title": _t(str(c.title), "")}
	var carimbo: Dictionary = gs._final.cover_stamp()  # 10c1: FIM DA LENDA depois de vencer o Naufrágio
	if not carimbo.is_empty():
		r["stamp"] = carimbo
	return r


## As páginas na ordem da chave: {id, fighter, image, rare, title, artist, caption, locked false} ou {id, fighter, locked true, title "???"}.
## Derivada do save: vilão vencido = página; desafio cumprido = a versão rara.
func album() -> Array:
	var r: Array = []
	for pg in paginas():
		var f := _ficha(str(pg.fighter))
		if int(f.won) < 1:
			r.append({"id": str(pg.id), "fighter": str(pg.fighter), "locked": true, "title": _t("comic_locked", "???")})
			continue
		var rara: bool = bool(f.challenge) and str(pg.image_rare) != ""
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
		elif anterior_ok and duas_fases(id) and bool(bloco_save().get(id, {}).get("phase2_seen", false)) and lines.has("w3_seen") and not _visto("w3_seen"):
			return "w3_seen"  # 10b: a 1ª vez que viu o coelho lutar
		elif anterior_ok and not _visto("clue_" + id) and not (f.get("clue_lines", []) as Array).is_empty():
			return "clue_" + id
		anterior_ok = venceu
	if anterior_ok and not ls.is_empty() and lines.has("boss_clue") and not _visto("boss_clue"):
		return "boss_clue"
	return gs._final.fala_pendente()  # 10c1


## O texto de uma fala (devida ou pontual: first, empty, unlock, win_N, loss, boss_clue, album, clue_<id>).
func fala_texto(id: String) -> String:
	if id.begins_with("final_"):
		return gs._final.fala_texto(id)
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
	gs._final.checar_osmar()  # 10c1: a fala do Osmar sobre o rio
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
	var r := {"world": true, "fighter": id, "step": int(b.step), "steps_text": _passo_texto(int(b.step)),
		"entrance_banner": _t(str(b.entrance_banner), ""), "entrance_s": float(n.entrance_s),
		"opp_win_line": _t(id + "_win", ""), "opp_lose_line": _t(id + "_lose", ""),
		"arena": str(n.arena), "arena_name": _t("arena_noite_mundial_name", ""), "arena_sub": _t("arena_noite_mundial_sub", ""),
		"moment": b.get("moment", {}).duplicate(), "signal": sinal, "clues": pistas(id), "clues_max": pistas_max()}
	if duas_fases(id):
		r.merge(_extras_fases(id))
	if gs._final.e_final(id):
		r.merge(gs._final.extras(b), true)
	return r


## 10b: o que a tela precisa do chefe de 2 fases (só texto e tempos; o resultado já está decidido).
func _extras_fases(id: String) -> Dictionary:
	var f := lutador(id)
	var p1 := adv_fase(1, 0, id)
	var entre: Dictionary = f.between
	var sinal1 := {}
	for k in p1.signal:
		sinal1[k] = _t(str(p1.signal[k]), str(p1.signal[k])) if str(k).ends_with("_text") else p1.signal[k]
	var linhas := {}
	for k in f.lines:
		linhas[k] = _t(str(f.lines[k]), "")
	var visto := fase2_vista(id)
	return {"phases": 2, "phase2_seen": visto, "opp_phase1": {"id": p1.id, "name": _t(str(p1.name), ""), "nickname": _t(str(p1.nickname), ""),
			"look": p1.look, "profile": p1.profile, "passive": gs._beco._passiva_info(p1), "signal": sinal1, "moment": p1.moment},
		"turn": turn_info(id, visto),
		"phase2_banner": _t(str(f.phase2_banner), ""), "card_lines": linhas, "carry_life": bool(entre.carry_life), "life_heal": float(entre.heal),
		"night_move": (f.night_move as Dictionary).duplicate()}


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
	if gs._final.e_final(id):
		r.merge(gs._final.previa_extra(b, n), true)
	if duas_fases(id):
		r["phases"] = 2
		r["phase2_seen"] = fase2_vista(id)
		r["two_phases_line"] = _t("world_boss_two_phases", "2 FASES")
		r["carry_line"] = _t("world_boss_carry_line", "") if bool(_entre(id).carry_life) else ""
	return r


## Prévia do chefe: chaves por fase da tática escolhida (`det` = o `chance_chefe` dela). Antes de ver o coelho: "FASE 2: ???".
func previa_fases(id: String, det: Dictionary, por_tatica: Dictionary) -> Dictionary:
	var a := int(round(100.0 * float(det.phase1)))
	var b := int(round(100.0 * float(det.phase2)))
	var visto := fase2_vista(id)
	return {"phase1_chance": a, "phase2_chance": b, "phases_by_tactic": por_tatica,
		"phase_line": gs.preencher(_t("world_boss_phase_line", "FASE 1: {a}% · FASE 2: {b}%"), {"a": a, "b": b}) if visto else _t("world_boss_phase2_hidden", "FASE 2: ???")}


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
	return {"opponent": id, "vulto": vulto, "arena": gs._final.ARENA if gs._final.e_final(id) else str(noite().get("arena", "arena_noite_mundial")), "portrait": "portrait_" + id,
		"silhouette": "portrait_%s_silhouette" % id, "entrance": str(acoes.get("entrance", "")), "transform": "", "peak_frame": 0,
		"entrance_frame": {"w": 128, "h": 136, "pivot": [64, 130]}, "hold_peak": false}


## Campos do prêmio só da chave mundial. `pista_nova` = a derrota deu 1 pista agora.
func premio_extra(b: Dictionary, venceu: bool, primeira: bool, novo_desafio: bool, pista_nova: bool, fases: Dictionary = {}, res: Dictionary = {}, melhor_tatica: String = "") -> Dictionary:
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
	if duas_fases(id) and not fases.is_empty():
		r.merge(_premio_fases(b, venceu, primeira, novo_desafio, fases))
	if gs._final.e_final(id):
		r["comic_page_new"] = ""  # no final são 2 páginas: `comic_new`
		r.merge(gs._final.premio(b, venceu, primeira, novo_desafio, res, melhor_tatica), true)
		r["title"] = _t("world_win_title", "DEGRAU VENCIDO") if primeira else r.get("title", "")
	var pend := "loss" if not venceu else fala_pendente()
	if not venceu and gs._final.e_final(id) and noite().final.capivarao_lines.has("loss"):
		pend = "final_loss"
	if not venceu and duas_fases(id) and noite().capivarao.lines.has("loss_3"):
		pend = "loss_3"
	if pend != "":
		r["ally_id"] = pend
		r["ally_line"] = fala_texto(pend)
	return r


## 10b: o prêmio do chefe de 2 fases: onde acabou, o motivo, troféu, título, camada do menu, golpe da noite, `phase2_seen` novo.
## `fases` = {phase_end, life_start_2, phase2_seen_before, note {id, n}}.
func _premio_fases(b: Dictionary, venceu: bool, primeira: bool, novo_desafio: bool, fases: Dictionary) -> Dictionary:
	var fim := int(fases.phase_end)
	var r := {"phases": 2, "phase_end": fim, "life_start_2": float(fases.life_start_2),
		"phase2_seen_new": fim == 2 and not bool(fases.phase2_seen_before),
		"trophy_new": "rare" if novo_desafio else ("normal" if primeira else ""), "trophy": (b.trophy as Dictionary).duplicate(),
		"press_title_new": primeira, "press_title": _t(str(b.press_title), "") if primeira else "",
		"menu_layer": str(b.menu_layer) if primeira else "", "night_move_new": primeira, "night_move": (b.night_move as Dictionary).duplicate(),
		"card_line": _t(str(b.lines.get("win" if venceu else ("lose" if fim == 2 else "phase1_loss"), "")), "")}
	if not venceu:
		r["reason_id"] = "w3_fell_p%d" % fim
		r["reason_line"] = gs.preencher(_t("reason_w3_fell_p%d" % fim, ""), {"n": int(round(100.0 * float(fases.life_start_2)))})
		var nota: Dictionary = fases.get("note", {})
		if not nota.is_empty():
			r["reason_opp_id"] = str(nota.id)
			r["reason_opp_line"] = _t("reason_opp_%s" % str(nota.id), "")
			r["reason_tips"] = gs.lista_ui("tip_opp_%s" % str(nota.id))
	return r
