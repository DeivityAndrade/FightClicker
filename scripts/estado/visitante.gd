extends RefCounted
## Fase 10c1: o capítulo final da lenda, O VISITANTE (passiva BORRACHA, `adv_borracha`).
## Design: docs/fases/fase10c1-design.md; storyboard: fase10c1-storyboard.md; números: data/ronda.json -> nights.world.final
## (`hidden: true` = o jogo não lê nada do bloco).
## A BORRACHA não tem peça nova no motor: é a guarda por round do Nonato (`guard`) + a trava por jeito do Bento (`locks`), já validadas
## por `FightData._validar_passiva_adv` e aplicadas por `Luta`. O Visitante é um lutador da chave mundial (`_mundo.lutador(id)` o encontra,
## fora da lista `fighters`): a noite, a prévia, o LUTAR e o save (`permanent.black_cat.world.night_final`, a ficha de sempre) são os de
## `briga_beco.gd`. Aqui moram o destrave, a prévia de 500 sementes, o cartão próprio, os prêmios, as falas e os eventos de registro
## (BOING!/ESCORREGOU!, 1 aviso por vez). Sorteio: só `_rng_ronda`. Nenhum campo novo no save além da ficha.

var gs: EstadoJogo  # o GameState (autoload)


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


## Quantas sementes a prévia deste lutador usa (0 = as de sempre: não é o final).
func preview_n(quem: String) -> int:
	return int(lutador().get("preview_samples", 0)) if e_final(quem) else 0


func arena() -> String:
	return str(lutador().get("arena", "arena_brejo"))


# ---------------------------------------------------------------- destrave (DN5)
## O que falta: "" (aberto) | "won" (Cornélio ainda não vencido, ou a chave fechada) | "after_campaigns" (venceu nesta campanha: o disco
## ainda não chegou) | "unavailable" (bloco desligado). Vale em qualquer lugar (o lugar é `no_local`).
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
	return _t("world_final_lock") if falta() == "after_campaigns" else ""


## Aberto e no complexo/templo, com algo a fazer: ainda não vencido ou com o desafio pendente. Liga o capuz lá.
func tem_noite() -> bool:
	return aberto() and gs._mundo.no_local() and (not vencido() or desafio_pendente())


func pode_ir(quem: String) -> bool:
	return e_final(quem) and aberto() and gs._mundo.no_local() and (not vencido() or desafio_pendente())


## O cartão aparece (aberto, ou trancado "tem uma luz no céu")? Cornélio não vencido = nem aparece.
func cartao_visivel() -> bool:
	var f := falta()
	return f == "after_campaigns" or (f == "" and (not vencido() or desafio_pendente()))


# ---------------------------------------------------------------- o lutador e a prévia
## [F, A, R, passiva] com as pistas aplicadas (`pistas_n` -1 = as do save). Guarda +0,1 e travas +0,2 por pista, agilidade cortada (`com_pistas`).
func adv_final(pistas_n: int = -1) -> Array:
	var f := lutador()
	if f.is_empty():
		return []
	var n := gs._mundo.pistas(id()) if pistas_n < 0 else pistas_n
	return gs._beco._array(gs._mundo.com_pistas(f, n))


## Prévia honesta: sementes 1..n (500) da luta real. {chance, wins, n, cond_wins (desafio: venceu com a vida mínima)}.
func chance_final(jog: Array, tatica: String, n: int = 500, pistas_n: int = -1) -> Dictionary:
	var adv := adv_final(pistas_n)
	if adv.is_empty():
		return {"chance": 0.0, "wins": 0, "n": n, "cond_wins": 0}
	var mt: Luta = gs._linhagem.motor_para(adv, tatica, jog)  # 9a2: o plano B entra só se melhora (Boxe + 2ª arte Muay Thai)
	var det: Dictionary = mt.chance_detalhada(jog, adv, tatica, n, gs._beco._cond(lutador()))
	return {"chance": float(det.chance), "wins": int(det.wins), "n": int(det.n), "cond_wins": int(det.get("cond_wins", 0))}


# ---------------------------------------------------------------- quadro, resumo e Dossiê
func _dados_cartao() -> Dictionary:
	return bloco().get("card", {})


func _campos_cartao(base: Dictionary) -> void:
	var c := _dados_cartao()
	base["final"] = true
	base["steps_text"] = ""
	base["card_title"] = _t(str(c.get("title", "")))
	base["card_subtitle"] = _t(str(c.get("subtitle", "")))
	base["card_art"] = str(c.get("art", ""))


## O cartão CAPÍTULO FINAL (0 ou 1 item): trancado (TEM UMA LUZ NO CÉU), aberto (IR) ou só o DESAFIO.
func cartoes() -> Array:
	if not cartao_visivel():
		return []
	var base := {"night": "world", "world": true, "step": 4, "key": []}
	if falta() != "":
		base.merge({"locked": true, "hidden": false, "name": _t("node_sealed_name", "???"), "nickname": "", "profile": "", "passive": {}, "challenge": {},
			"challenge_text": "", "revenge": false, "challenge_only": false, "known": false, "portrait": "", "style": {}, "fighter": "",
			"missing": falta(), "missing_text": falta_texto()})
		_campos_cartao(base)
		return [base]
	base.merge(gs._mundo._cartao(lutador(), vencido()))
	_campos_cartao(base)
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
	return gs._mundo.entrada_dossie(lutador(), falta_texto() if not vencido() else "")


## O carimbo FIM DA LENDA da capa do álbum ({} até vencer).
func cover_stamp() -> Dictionary:
	var c: Dictionary = bloco().get("cover_stamp", {})
	if c.is_empty() or not vencido():
		return {}
	return {"id": str(c.id), "image": str(c.image), "text": _t(str(c.text))}


## As 2 páginas finais do álbum. Só existem (trancadas ou não) depois do Cornélio vencido; `todas` = para validar o save.
func paginas(todas: bool = false) -> Array:
	return bloco().get("comic_pages", []) if ligado() and (todas or falta() != "won") else []


## A arte do Gato Preto (10c2) é derivada da vitória; aqui só a pergunta (a tela da 10c1 não mostra nada).
func arte_do_gato_ganha() -> bool:
	return vencido()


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
## `seen_before`/`won_before`: o que valia ANTES desta noite (guardados no IR; na luta o save já foi gravado). A entrada longa (4 s) só na
## 1ª vez; a ida embora longa (3,8 s) só na 1ª vitória.
func _antes() -> Dictionary:
	var b: Dictionary = gs._beco._b
	var f := _ficha()
	return {"seen": bool(b.get("seen_before", int(f.won) + int(f.lost) > 0)), "won": bool(b.get("won_before", int(f.won) > 0))}


func extras(b: Dictionary) -> Dictionary:
	var m: Dictionary = (b.get("moment", {}) as Dictionary).duplicate()
	var antes := _antes()
	m["seen"] = antes.seen
	m["won_before"] = antes.won
	m["ufo_s_now"] = float(m.get("ufo_s_short", 1.5)) if antes.seen else float(m.get("ufo_s", 4.0))
	m["exit_s_now"] = float(m.get("exit_s_short", 1.3)) if antes.won else float(m.get("exit_s", 3.8))
	var linhas := {}
	for k in b.get("lines", {}):
		linhas[k] = _t(str(b.lines[k]), "")
	return {"final": true, "arena": arena(), "moment": m, "lines": linhas, "seen_before": antes.seen, "preview_n": int(b.get("preview_samples", 500))}


## Campos do prêmio só do final. `nota` = {id, n} do motivo da derrota pela passiva dele (n = % da vida que a borracha segurou no 1º round).
func premio(b: Dictionary, venceu: bool, primeira: bool, novo_desafio: bool, nota: Dictionary, melhor_tatica: String) -> Dictionary:
	var tr: Dictionary = b.trophy
	var r := {"final": true, "step_won": 0, "key_advanced": false, "steps_text": "", "line": "",
		"trophy_new": "rare" if novo_desafio else ("normal" if primeira else ""), "trophy": tr.duplicate(),
		"press_title_new": primeira, "press_title": _t(str(b.press_title)) if primeira else "",
		"menu_layer": str(b.menu_layer) if primeira else "",
		"comic_new": [], "comic_rare_new": "", "cover_stamp_new": primeira, "cover_stamp": cover_stamp() if primeira else {},
		"card_line": _t(str(b.lines.get("win" if venceu else "lose", "")), ""),
		"art_prize_new": primeira}  # 10c2: a arte do Gato Preto (derivada da vitória; a tela da 10c1 não mostra)
	if primeira:
		var aviso: Dictionary = gs._linhagem.aviso_arte()  # 10c2: 1 linha a mais na janela de prêmio; o marco grava aqui (nunca 2 vezes)
		if not aviso.is_empty():
			r["art_notice"] = str(aviso.text)
			r["art_notice_id"] = str(aviso.id)
			gs._linhagem.aviso_arte_visto(true)
		r["comic_new"] = paginas().map(func(p: Dictionary) -> String: return str(p.id))
	if novo_desafio:
		r["comic_rare_new"] = str(paginas()[0].id) if not paginas().is_empty() else ""
	if not venceu:
		r["reason_id"] = "final_rubber"
		r["reason_line"] = gs.preencher(_t("reason_final_rubber"), {"n": int(nota.get("n", 0))})
		r["reason_opp_id"] = str(nota.get("id", ""))
		r["tip_line"] = _t("tip_final_round1")
		r["tip_tactic"] = melhor_tatica
	return r


# ---------------------------------------------------------------- eventos de registro: BOING! e ESCORREGOU!, nunca 2 avisos juntos
## Anota os eventos da luta (a cópia da UI; o resultado já está decidido): `bounce` (acerto seu que a borracha quicou: guard), `slip` (a trava de
## agarrar mudou o acerto: opp_block), `mask_slip` (1º acerto que quica: a máscara escorrega, só imagem, 1 vez), `sign` ("" | "bounce" | "slip") e
## `sign_text` (o ÚNICO aviso de texto do evento) e `boing_ko` (a luta acabou antes de qualquer quique: o K.O. mostra o quadro boing).
## Regras do storyboard §3.1: BOING! no 1º quique e 1 a cada `bounce_text_every`; ESCORREGOU! em todo acerto travado; nunca 2 avisos a menos
## de `gap_s` um do outro; se caem juntos, ESCORREGOU! ganha (o BOING! que antecede um ESCORREGOU! dentro da janela sai). Devolve o resumo.
func anotar_eventos(eventos: Array, venceu: bool, ko: bool) -> Dictionary:
	var s: Dictionary = lutador().get("signal", {})
	var gap := float(s.get("gap_s", 1.2))
	var cada := maxi(1, int(s.get("bounce_text_every", 3)))
	var texto_b := _t(str(s.get("bounce_text", "")), "")
	var texto_s := _t(str(s.get("slip_text", "")), "")
	var n_b := 0
	var n_s := 0
	var textos_b := 0
	var textos_s := 0
	var ultimo := -1.0e9
	var primeiro_t := -1.0
	for i in eventos.size():
		var e: Dictionary = eventos[i]
		var meu: bool = int(e.who) == 0 and str(e.type) != "dodge"
		var quicou: bool = meu and bool(e.get("guard", false))
		var escorregou: bool = meu and bool(e.get("opp_block", false))
		e["bounce"] = quicou
		e["slip"] = escorregou
		e["mask_slip"] = false
		e["sign"] = ""
		e["sign_text"] = ""
		e["boing_ko"] = false
		var t := float(e.t)
		if quicou:
			n_b += 1
			if n_b == 1:
				primeiro_t = t
				e["mask_slip"] = str(s.get("mask_slip", "first_hit")) == "first_hit"
		if escorregou:
			n_s += 1
			if t - ultimo >= gap - 1.0e-9:
				e["sign"] = "slip"
				e["sign_text"] = texto_s
				ultimo = t
				textos_s += 1
		elif quicou and (n_b - 1) % cada == 0 and t - ultimo >= gap - 1.0e-9:
			var perde := false  # um ESCORREGOU! logo depois ganha do BOING!
			for j in range(i + 1, eventos.size()):
				var x: Dictionary = eventos[j]
				if float(x.t) - t >= gap - 1.0e-9:
					break
				if int(x.who) == 0 and str(x.type) != "dodge" and bool(x.get("opp_block", false)):
					perde = true
					break
			if not perde:
				e["sign"] = "bounce"
				e["sign_text"] = texto_b
				ultimo = t
				textos_b += 1
	var ko_boing := venceu and ko and n_b == 0 and not eventos.is_empty()
	if ko_boing:
		eventos[eventos.size() - 1]["boing_ko"] = true
	return {"bounces": n_b, "slips": n_s, "bounce_texts": textos_b, "slip_texts": textos_s, "first_bounce_t": primeiro_t, "boing_ko": ko_boing,
		"gap_s": gap}
