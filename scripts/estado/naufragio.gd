extends RefCounted
## Fase 10c1: o capítulo final, o CAPITÃO NAUFRÁGIO (passiva A MARÉ CHEIA, `adv_mare_cheia`).
## Design: docs/fases/fase10c1-design.md; números: data/ronda.json -> nights.world.final (`hidden: true` = o jogo não lê nada).
## Ele é um lutador da chave mundial (`_mundo.lutador(id)` o encontra, fora da lista `fighters`): a noite, a prévia, o LUTAR e o save
## (`permanent.black_cat.world.night_final`, mesma ficha da 10a) são os de `briga_beco.gd`. Aqui moram o destrave, a prévia de 500 sementes,
## o cartão próprio, o prêmio e as falas. Sorteio: só `_rng_ronda` (como a briga). Nenhum campo novo no save além da ficha.

var gs: EstadoJogo  # o GameState (autoload)
var _quadros := 0  # reenvio do gatilho da fala do Osmar (como o B5 da 10a)
const FALA_OSMAR := "osmar_rio"
const MARCO_LUTA := "night_final_fought"
const ARENA := "arena_naufragio"


func _init(g: EstadoJogo) -> void:
	gs = g


func _t(chave: String, padrao: String = "@@") -> String:
	return gs.texto_ui(chave, chave if padrao == "@@" else padrao)


func bloco() -> Dictionary:
	return gs._mundo.noite().get("final", {})


## O capítulo está ligado nos dados (`hidden: false`, lutador válido) e a chave mundial existe?
func ligado() -> bool:
	return not bloco().is_empty() and gs._mundo.existe()


func lutador() -> Dictionary:
	return bloco().get("fighter", {}) if ligado() else {}


func id() -> String:
	return str(lutador().get("id", ""))


func e_final(quem: String) -> bool:
	return quem != "" and quem == id()


func _ficha() -> Dictionary:
	return gs._beco._ficha(id())


func vencido() -> bool:
	return ligado() and int(_ficha().won) > 0


func desafio_pendente() -> bool:
	return ligado() and gs._beco.so_desafio(id())


func preview_n(quem: String) -> int:
	return int(lutador().get("preview_samples", 0)) if e_final(quem) else 0


# ---------------------------------------------------------------- destrave (DN1)
## O que falta: "" (aberto) | "won" (Cornélio ainda não vencido, ou a chave fechada) | "after_campaigns" (venceu nesta campanha; o navio ainda sobe o
## rio) | "unavailable" (bloco desligado). Vale em qualquer lugar (o lugar é `no_local`).
func falta() -> String:
	if not ligado():
		return "unavailable"
	var rq: Dictionary = bloco().requires
	if not gs._mundo.aberta():
		return "won"
	var w := str(rq.get("won", ""))
	if w != "":
		var f: Dictionary = gs._beco._ficha(w)
		if int(f.won) < 1:
			return "won"
		if gs.numero_carreira() < maxi(1, int(f.first_win_campaign)) + int(rq.get("after_campaigns", 0)):
			return "after_campaigns"
	return ""


func aberto() -> bool:
	return falta() == ""


func falta_texto() -> String:
	return _t("world_final_lock_river") if falta() == "after_campaigns" else ""


## Aberto e no complexo/templo, com algo a fazer: ainda não vencido ou com o desafio pendente. Liga o capuz lá.
func tem_noite() -> bool:
	return aberto() and gs._mundo.no_local() and (not vencido() or desafio_pendente())


func pode_ir(quem: String) -> bool:
	return e_final(quem) and aberto() and gs._mundo.no_local() and (not vencido() or desafio_pendente())


## O cartão aparece (aberto, ou trancado "o navio ainda sobe o rio")? Cornélio não vencido = nem aparece.
func cartao_visivel() -> bool:
	var f := falta()
	return f == "after_campaigns" or (f == "" and (not vencido() or desafio_pendente()))


# ---------------------------------------------------------------- o lutador, a prévia e a conta da maré
## [F, A, R, passiva] com as pistas aplicadas (`pistas_n` -1 = as do save).
func adv_final(pistas_n: int = -1) -> Array:
	var f := lutador()
	if f.is_empty():
		return []
	var n := gs._mundo.pistas(id()) if pistas_n < 0 else pistas_n
	return gs._beco._array(gs._mundo.com_pistas(f, n))


## Prévia honesta: sementes 1..n (500) da luta real. {chance, wins, n, cond_wins (desafio: venceu sem ONDA acertar), waves_mean}.
func chance_final(jog: Array, tatica: String, n: int = 500, pistas_n: int = -1) -> Dictionary:
	var adv := adv_final(pistas_n)
	if adv.is_empty():
		return {"chance": 0.0, "wins": 0, "n": n, "cond_wins": 0, "waves_mean": 0.0}
	var mt: Luta = gs._linhagem.motor_para(adv, tatica, jog)
	var cen := mt.preparar(jog, adv, tatica)
	var rng := RandomNumberGenerator.new()
	var sem := PackedFloat64Array()
	var w := 0
	var cw := 0
	var ondas := 0
	for s in range(1, n + 1):
		rng.seed = s
		var r := mt.rodar(cen, rng, sem, false)
		ondas += int(r.get("waves", 0))
		if bool(r.win):
			w += 1
			if int(r.get("wave_hits", 0)) == 0:
				cw += 1
	return {"chance": float(w) / float(n), "wins": w, "n": n, "cond_wins": cw, "waves_mean": float(ondas) / float(n)}


## As 3 táticas lado a lado (a lição): o `tide` resolvido de cada uma para o seu jeito e as pistas de agora.
func tide_por_tatica(jog: Array) -> Dictionary:
	var adv := adv_final()
	var r := {}
	if adv.is_empty():
		return r
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)
		r[str(t.id)] = mt.preparar(jog, adv, str(t.id)).get("tide", {})
	return r


# ---------------------------------------------------------------- quadro, resumo e Dossiê
func _dados_cartao() -> Dictionary:
	return bloco().get("card", {})


## O cartão CAPÍTULO FINAL (0 ou 1 item): trancado (O NAVIO AINDA ESTÁ SUBINDO O RIO), aberto (IR) ou só o DESAFIO.
func cartoes() -> Array:
	if not cartao_visivel():
		return []
	var c := _dados_cartao()
	var base := {"night": "world", "world": true, "final": true, "step": 4, "steps_text": "", "key": [],
		"card_title": _t(str(c.get("title", ""))), "card_subtitle": _t(str(c.get("subtitle", ""))), "card_art": str(c.get("art", ""))}
	if falta() != "":
		base.merge({"locked": true, "hidden": false, "name": _t("node_sealed_name", "???"), "nickname": "", "profile": "", "passive": {}, "challenge": {},
			"challenge_text": "", "revenge": false, "challenge_only": false, "known": false, "portrait": "", "style": {}, "fighter": "",
			"missing": falta(), "missing_text": falta_texto()})
		return [base]
	var solo := vencido()
	base.merge(gs._mundo._cartao(lutador(), solo))
	base["final"] = true
	base["steps_text"] = ""
	base["card_title"] = _t(str(c.get("title", "")))
	base["card_subtitle"] = _t(str(c.get("subtitle", "")))
	base["card_art"] = str(c.get("art", ""))
	return [base]


func resumo() -> Dictionary:
	var f := falta()
	return {"visible": cartao_visivel(), "state": "off" if f == "unavailable" else ("hidden" if f == "won" else ("locked" if f == "after_campaigns" else ("challenge" if vencido() else "open"))),
		"missing": f, "missing_text": falta_texto(), "won": vencido(), "challenge_pending": desafio_pendente(), "fighter": id(),
		"stamp": cover_stamp()}


## A entrada do Dossiê (ou {} se o capítulo está desligado ou o Cornélio ainda não foi vencido).
func dossie_entrada() -> Dictionary:
	if not ligado() or falta() == "won":
		return {}
	var b := lutador()
	return gs._mundo.entrada_dossie(b, falta_texto() if not vencido() else "")


## O carimbo FIM DA LENDA da capa do álbum ({} até vencer).
func cover_stamp() -> Dictionary:
	var c: Dictionary = bloco().get("cover_stamp", {})
	if c.is_empty() or not vencido():
		return {}
	return {"id": str(c.id), "image": str(c.image), "text": _t(str(c.text))}


## As 2 páginas finais do álbum. Só existem (trancadas ou não) depois do Cornélio vencido; `todas` = para validar o save.
func paginas(todas: bool = false) -> Array:
	return bloco().get("comic_pages", []) if ligado() and (todas or falta() != "won") else []


# ---------------------------------------------------------------- falas do Capivarão
func _visto(chave: String) -> bool:
	return chave in gs._mundo._vistos()


func ids_fala() -> Array:
	if not ligado():
		return []
	var r: Array = ["clue_" + id()]
	for k in bloco().get("capivarao_lines", {}):
		r.append("final_" + str(k))
	return r


## A fala devida do aliado sobre o final ("" = nenhuma): unlock, pista de onde, seen (depois da 1ª luta), win, album_end.
func fala_pendente() -> String:
	if not aberto():
		return ""
	var lin: Dictionary = bloco().capivarao_lines
	var f := _ficha()
	if lin.has("unlock") and not _visto("final_unlock"):
		return "final_unlock"
	if not vencido() and not (lutador().get("clue_lines", []) as Array).is_empty() and not _visto("clue_" + id()):
		return "clue_" + id()
	if lin.has("seen") and int(f.won) + int(f.lost) > 0 and not _visto("final_seen"):
		return "final_seen"
	if vencido():
		if lin.has("win") and not _visto("final_win"):
			return "final_win"
		if lin.has("album_end") and not _visto("final_album_end"):
			return "final_album_end"
	return ""


func fala_texto(chave: String) -> String:
	return _t(str(bloco().get("capivarao_lines", {}).get(chave.substr(6), "")), "")


# ---------------------------------------------------------------- a noite (chaves extras da IR, da prévia e da luta)
## `river_seen`: já lutou com ele antes desta noite (a entrada longa só na 1ª vez; na luta vale o valor de antes de gravar).
func river_visto() -> bool:
	var b: Dictionary = gs._beco._b
	if b.has("river_seen"):
		return bool(b.river_seen)
	return int(_ficha().won) + int(_ficha().lost) > 0


func extras(b: Dictionary) -> Dictionary:
	var m: Dictionary = (b.get("moment", {}) as Dictionary).duplicate()
	var visto := river_visto()
	m["seen"] = visto
	m["river_s_now"] = float(m.get("river_s_short", 2.0)) if visto else float(m.get("river_s", 6.0))
	var linhas := {}
	for k in b.get("lines", {}):
		linhas[k] = _t(str(b.lines[k]), "")
	return {"final": true, "arena": ARENA, "moment": m, "lines": linhas, "river_seen": visto, "preview_n": int(b.get("preview_samples", 500)),
		"tide_levels": int(b.get("signal", {}).get("levels", 3))}


## Da prévia: a linha da maré (as 3 táticas lado a lado) e o efeito da pista de agora.
func previa_extra(b: Dictionary, n_pistas: int) -> Dictionary:
	var r := {"tide_line": _t("night_final_tide_line"), "preview_n": int(b.get("preview_samples", 500)), "river_seen": river_visto(),
		"tide_by_tactic": tide_por_tatica(gs._luta._atributos_cru()),
		"tide_by_tactic_text": {"defensive": _t("night_final_tide_def"), "counter": _t("night_final_tide_con"), "aggressive": _t("night_final_tide_agr")}}
	if n_pistas > 0:
		r["clue_effect_line"] = _t("night_final_clue_effect_%d" % n_pistas, "")
	return r


## Campos do prêmio só do final. `res` = resultado do motor (waves, wave_hits). `antes` = a ficha antes de gravar.
func premio(b: Dictionary, venceu: bool, primeira: bool, novo_desafio: bool, res: Dictionary, melhor_tatica: String) -> Dictionary:
	var tr: Dictionary = b.trophy
	var r := {"final": true, "waves": int(res.get("waves", 0)), "wave_hits": int(res.get("wave_hits", 0)),
		"trophy_new": "rare" if novo_desafio else ("normal" if primeira else ""), "trophy": tr.duplicate(),
		"press_title_new": primeira, "press_title": _t(str(b.press_title)) if primeira else "",
		"menu_layer": str(b.menu_layer) if primeira else "", "menu_mark_text": _t("world_menu_mark_final") if primeira else "",
		"comic_new": [], "comic_rare_new": "", "cover_stamp_new": primeira, "cover_stamp": cover_stamp() if primeira else {},
		"card_line": _t(str(b.lines.get("win" if venceu else "lose", "")), ""), "final_trophy_rare_line": _t("world_trophy_final_rare") if novo_desafio else ""}
	if primeira:
		r["comic_new"] = paginas().map(func(p: Dictionary) -> String: return str(p.id))
	if novo_desafio:
		r["comic_rare_new"] = str(paginas()[0].id) if not paginas().is_empty() else ""
	if not venceu:
		r["reason_id"] = "final_wave"
		r["reason_line"] = gs.preencher(_t("reason_final_wave"), {"n": int(res.get("wave_hits", 0))})
		var tat := gs.lutas.tatica(melhor_tatica)
		r["tip_line"] = gs.preencher(_t("tip_final_tactic"), {"tática": _t(str(tat.get("name", melhor_tatica)), melhor_tatica), "tatica": _t(str(tat.get("name", melhor_tatica)), melhor_tatica)})
		r["tip_tactic"] = melhor_tatica
	return r


# ---------------------------------------------------------------- Osmar (escola): uma fala, depois da 1ª luta
## Chamado dentro do LUTAR, antes do `salvar()` (gravação única): marca que lutou (sem salvar à parte).
func marcar_luta() -> bool:
	return gs._escola._gravar_marco(MARCO_LUTA, {}, false)


## Chamado todo quadro pela chave mundial: reenvia o gatilho até a fala tocar (nunca mais de um na fila).
func checar_osmar() -> void:
	if not ligado() or not gs.marco(MARCO_LUTA) or gs.escola.lines_seen.has(FALA_OSMAR):
		return
	_quadros += 1
	if _quadros >= 60 and not gs._gatilhos_quadro.any(func(g: Dictionary) -> bool: return str(g.id) == MARCO_LUTA):
		_quadros = 0
		gs.disparar_gatilho(MARCO_LUTA)
