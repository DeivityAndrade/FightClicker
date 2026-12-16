extends RefCounted
## Fase 10d1: Torneio secreto (5ª liga da escada, depois do campeão mundial): o convite no templo, o urso ARMANDO PARDO, o prêmio, o troféu
## e o urso treinando no templo. Trabalha nas variáveis do GameState (`gs`); a API pública tem repasse no GameState.
## Dados: data/league_secret.json (lido pelo FightData; arquivo ausente = jogo da 10c2). Design: docs/fases/fase10d1-design.md.
## O roteiro do urso (patada, arranhões, janela aberta) mora no motor (`scripts/roteiro_urso.gd` + `scripts/luta.gd`); aqui só o estado em volta.

const MARCO_URSO := "secret_bear_won"
const MARCO_CIBORGUE := "secret_cyborg_won"  # 10d2: 1ª vitória da linhagem sobre A PRENSA (marco da escola/menu e o fecho da 10d)
const MARCO_MESTRE := "secret_master_won"  # 10e1: 1ª vitória da linhagem sobre O VIGIA (marco da escola/menu)
const MARCO_DONO := "secret_owner_won"  # 10e2: 1ª vitória da linhagem sobre o dono do torneio (título RECOMPENSA: PAGA, aviso do dojo, fala do Osmar, menu)

var gs: EstadoJogo  # o GameState (autoload)
var fala_pendente := false  # a fala do Osmar do convite espera uma vaga livre (desenho do world_league_opened)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- liga, degrau e convite
func existe() -> bool:
	return not liga().is_empty()


func liga() -> Dictionary:
	return gs.lutas.liga_por_id("secret")


func e_secreto(opp: Dictionary) -> bool:
	return str(opp.get("league", "")) == "secret"


## Qualquer adversário da liga com roteiro (`passive.bear`): o urso e o ciborgue.
func e_roteiro(opp: Dictionary) -> bool:
	return e_secreto(opp) and opp.get("passive", {}).has("bear")


## O sinal da trava com texto próprio do adversário (`block_texts`: tipo da passiva do jogador -> id de texto); "" se não tem.
func texto_trava(opp: Dictionary, tipo: String) -> String:
	var bt: Dictionary = opp.get("block_texts", {})
	return gs.texto_ui(str(bt[tipo]), "") if bt.has(tipo) else ""


## 10d2: o ciborgue A PRENSA: o roteiro com `heavy: "jam"` (a patada vira o EMPERRA, o arranhão vira o TIQUE).
func e_ciborgue(opp: Dictionary) -> bool:
	return e_roteiro(opp) and str(opp.passive.bear.get("heavy", "")) == "jam"


## 10e1: o vigia O VIGIA: o roteiro com `heavy: "echo"` (o golpe forte vem duas vezes: a sombra repete).
func e_mestre(opp: Dictionary) -> bool:
	return e_roteiro(opp) and str(opp.passive.bear.get("heavy", "")) == "echo"


## 10e2: o dono do torneio: o roteiro com `heavy: "soul"` (a fase 2, o demônio) ou `"draw"` (a fase 1, o caçador, quando a tela pergunta pela fase).
func e_dono(opp: Dictionary) -> bool:
	return e_roteiro(opp) and str(opp.passive.bear.get("heavy", "")) in ["soul", "draw"]


## O urso: o adversário da liga com roteiro de patada (sem `heavy`).
func e_urso(opp: Dictionary) -> bool:
	return e_roteiro(opp) and not e_ciborgue(opp) and not e_mestre(opp) and not e_dono(opp)


## 10e1: o último adversário da liga na escada (o fecho da escada só aparece nele).
func e_ultimo_da_liga(opp: Dictionary) -> bool:
	var ultimo := ""
	for a in gs.lutas.adversarios:
		if e_secreto(a):
			ultimo = str(a.id)
	return ultimo != "" and ultimo == str(opp.get("id", ""))


## Índice do 1º adversário da liga na escada (o urso): só com ele pela frente o envelope aparece (D2).
func _indice_primeiro() -> int:
	for i in gs.lutas.adversarios.size():
		if e_secreto(gs.lutas.adversarios[i]):
			return i
	return -1


## A liga está aberta nesta campanha: a escada passou do campeão mundial (o degrau zera com a campanha, como as ligas).
func aberto() -> bool:
	if not existe():
		return false
	var i: int = gs.lutas.indice_adversario(str(liga().after))
	return i >= 0 and gs.indice_escada > i


## O próximo da escada (em qualquer local) é do torneio secreto.
func pela_frente() -> bool:
	return aberto() and gs.indice_escada < gs.lutas.adversarios.size() and e_secreto(gs.lutas.adversarios[gs.indice_escada])


func no_local() -> bool:
	return existe() and gs.local_id == str(liga().location)


## O envelope está na mala: no templo e com o urso pela frente nesta campanha. Some com a vitória e volta na próxima chegada (D2).
func convite_visivel() -> bool:
	return no_local() and pela_frente() and gs.indice_escada == _indice_primeiro()  # 10d2: o ciborgue chega pela vitória e pelo calendário, sem envelope


## O que a tela do convite lê. {} sem a liga. `visible` = envelope na mala; `paper` = as 6 linhas do papel (com a data); `next_text` = HUD.
func convite() -> Dictionary:
	if not existe():
		return {}
	var inv: Dictionary = liga().get("invite", {})
	var dia := gs.fight_day
	var dias := gs.dias_para_luta()
	var papel: Array = []
	for id in inv.get("paper", []):
		papel.append(gs.preencher(gs.texto_ui(str(id), ""), {"n": dia, "d": maxi(dias, 0)}))
	return {"visible": convite_visivel(), "object": str(inv.get("object", "secret_invite")), "on_object": str(inv.get("on_object", "")),
		"title": gs.texto_ui(str(inv.get("title", "")), ""), "line": gs.preencher(gs.texto_ui(str(inv.get("line", "")), ""), {"n": dia}),
		"paper": papel, "hover": gs.texto_ui(str(inv.get("hover", "")), ""), "fight_day": dia, "days": dias,
		"next_text": proxima_texto(), "seen": gs.marco(str(inv.get("milestone", "secret_invite_seen"))),
		"coach_line": str(inv.get("coach_line", "")), "coach_pending": fala_pendente, "arena": str(liga().fight_arena),
		"arena_name": gs.texto_ui(str(liga().get("arena_name", "")), ""), "arena_line": gs.texto_ui(str(liga().get("arena_line", "")), ""),
		"arena_rules": gs.texto_ui(str(liga().get("arena_rules_hover", "")), "")}


## HUD: "PRÓXIMA LUTA SECRETA: {d} DIAS" enquanto o urso é o próximo e já está no templo; "" nos outros casos.
func proxima_texto() -> String:
	if not pela_frente() or gs.estado_escada() != "fight":
		return ""
	var dias := gs.dias_para_luta()
	if dias < 0:
		return ""
	var inv: Dictionary = liga().get("invite", {})
	return gs.preencher(gs.texto_ui(str(inv.get("next_label", "secret_next")), "PRÓXIMA LUTA SECRETA: {d} DIAS"), {"d": dias})


func _marco_convite() -> String:
	return str(liga().get("invite", {}).get("milestone", "secret_invite_seen"))


## Grava o marco do convite quando o envelope aparece (sem salvar: quem chama salva no mesmo save). true se gravou AGORA.
func _avaliar_convite() -> bool:
	if not convite_visivel():
		return false
	return gs._escola._gravar_marco(_marco_convite(), {}, false)


## Em `mudar()` (com o local já trocado): a chegada ao templo com o urso pela frente grava o marco. true se gravou agora.
func ao_mudar_para(_local: String) -> bool:
	var novo := _avaliar_convite()
	if novo:
		fala_pendente = true
	return novo


## Em `concluir_luta` (vitória, depois de somar a escada): quem venceu o Bento JÁ no templo (começo adiantado) vê o envelope na hora.
func ao_avancar() -> void:
	if _avaliar_convite():
		fala_pendente = true


## A fala do Osmar do convite sai na próxima vaga livre, só no templo (a de prioridade 9 não pode ganhar da chegada).
func tick_fala() -> void:
	if not fala_pendente or not gs._gatilhos_quadro.is_empty() or not gs._vaga.is_empty() or not gs._balao.is_empty():
		return
	if not convite_visivel():
		return
	fala_pendente = false
	gs.disparar_gatilho(_marco_convite())


## Ao carregar (depois de `_reiniciar_falas`): save parado no templo com o urso pela frente grava o marco; a fala nunca se perde.
func ao_carregar() -> void:
	if gs.marco(MARCO_CIBORGUE) and not gs.escola.lines_seen.has("cl_torneio_secreto_fim"):
		gs.disparar_gatilho("secret_10d_closed")  # 10d2: fechou o jogo antes da fala da juíza: ela nunca se perde
	if gs.marco(MARCO_DONO) and not gs.escola.lines_seen.has("cl_torneio_dono"):
		gs.disparar_gatilho(MARCO_DONO)  # 10e2: fechou o jogo antes da fala do Osmar sobre a alma: ela nunca se perde
	if not convite_visivel():
		return
	var id_fala := str(liga().get("invite", {}).get("coach_line", "cl_torneio_secreto"))
	if _avaliar_convite() or not gs.escola.lines_seen.has(id_fala):
		fala_pendente = true


# ---------------------------------------------------------------- textos (ids viram texto uma vez, ao carregar)
## Chamada em `inicializar`: os campos de texto do urso (que no JSON são ids de `ui_texts.json`) viram o texto pronto, no mesmo
## lugar que os dos outros adversários (`name`, `description`, `entry`...). Id sem texto fica como está.
func resolver_textos() -> void:
	for a in gs.lutas.adversarios:
		if not e_secreto(a):
			continue
		for chave in ["name", "description", "profile", "entry", "nick", "anon_name", "entry_anon", "fight_line", "bench_line", "clipping",
				"prize_title", "prize_line", "press_title", "menu_mark", "next_line", "close_line", "name_f2", "verso", "dojo_line", "osmar_line"]:
			if a.has(chave) and str(a[chave]) != "":
				a[chave] = gs.texto_ui(str(a[chave]), str(a[chave]))
		var w: Dictionary = a.get("wanted", {})  # 10e2: o cartaz PROCURA-SE e o carimbo
		for chave in w:
			w[chave] = gs.texto_ui(str(w[chave]), str(w[chave]))
		if a.has("phase1") and str(a.phase1.get("name", "")) != "":
			a.phase1["name"] = gs.texto_ui(str(a.phase1.name), str(a.phase1.name))
		var d: Dictionary = a.get("dossier", {})
		for chave in d:
			d[chave] = gs.texto_ui(str(d[chave]), str(d[chave]))
		var m: Dictionary = a.get("moment", {})
		for marco in m.get("full", []):
			if str(marco.get("judge_line", "")) != "":
				marco["judge_line"] = gs.texto_ui(str(marco.judge_line), str(marco.judge_line))
		var ch: Dictionary = a.get("challenge", {})
		if not ch.is_empty():
			ch["text_id"] = str(ch.text)
			ch["text"] = gs.texto_ui(str(ch.text), str(ch.text))
			ch["tip"] = gs.texto_ui(str(ch.text_id) + "_tip", "")
		var tr: Dictionary = a.get("trophy", {})
		for chave in ["name", "name_rare"]:
			if tr.has(chave):
				tr[chave] = gs.texto_ui(str(tr[chave]), str(tr[chave]))


# ---------------------------------------------------------------- a ficha do urso (permanent.secret)
func _ficha_bruta(id: String) -> Dictionary:
	var s = gs.permanente.get("secret", {})
	if s is Dictionary and s.get(id, null) is Dictionary:
		return s[id]
	return {}


## {won, lost, first_win_campaign, challenge} de um adversário do torneio (zeros se nunca lutou).
func ficha(id: String) -> Dictionary:
	var f := _ficha_bruta(id)
	return {"won": int(f.get("won", 0)), "lost": int(f.get("lost", 0)), "first_win_campaign": int(f.get("first_win_campaign", 0)),
		"challenge": int(f.get("challenge", 0))}


func _ficha_gravar(id: String) -> Dictionary:
	if not (gs.permanente.get("secret", null) is Dictionary):
		gs.permanente["secret"] = {}
	if not (gs.permanente.secret.get(id, null) is Dictionary):
		gs.permanente.secret[id] = {"won": 0, "lost": 0, "first_win_campaign": 0}
	return gs.permanente.secret[id]


func _urso_dado() -> Dictionary:
	for a in gs.lutas.adversarios:
		if e_urso(a):
			return a
	return {}


## O urso já foi vencido alguma vez na linhagem (o parceiro do templo e o nome em tela leem isto).
func urso_vencido() -> bool:
	var u := _urso_dado()
	return not u.is_empty() and int(ficha(str(u.id)).won) >= 1


## Primeira luta da linhagem contra ele (a vinheta do banco completa; o letreiro anônimo): nenhuma luta decidida ainda.
func primeira_vez(opp: Dictionary) -> bool:
	var f := ficha(str(opp.id))
	return int(f.won) + int(f.lost) == 0


## Troféus da linhagem (derivados do save): {common (venceu), rare (cumpriu o desafio alguma vez), sprite, sprite_rare, name, name_rare}.
## As chaves de cima são as do urso (a prateleira da 10d1 segue igual); `items` traz os de todos da liga, na ordem da escada (10d2: o 6º lugar é o parafuso).
func trofeus() -> Dictionary:
	var itens: Array = []
	for a in gs.lutas.adversarios:
		if e_roteiro(a) and not (a.get("trophy", {}) as Dictionary).is_empty():
			itens.append(_trofeu_de(a))
	if itens.is_empty():
		return {}
	var r: Dictionary = (itens[0] as Dictionary).duplicate()
	r["items"] = itens
	return r


func _trofeu_de(a: Dictionary) -> Dictionary:
	var f := ficha(str(a.id))
	var t: Dictionary = a.get("trophy", {})
	return {"id": str(t.get("id", "urso_claw")), "opponent": str(a.id), "common": int(f.won) >= 1, "rare": int(f.challenge) >= 1, "sprite": str(t.get("sprite", "")),
		"sprite_rare": str(t.get("sprite_rare", "")), "name": str(t.get("name", "")), "name_rare": str(t.get("name_rare", ""))}


## 10d1 (B2): as fichas do Dossiê do torneio secreto. SÓ as de quem já foi vencido (antes disso a lista é vazia: nem "???" nem vaga).
## Mesmo molde das fichas do Ringue (`fighter` = id do adversário); a 10d2 (o ciborgue) entra no laço quando existir no `_urso_dado`.
func dossie() -> Array:
	var r: Array = []
	for a in gs.lutas.adversarios:
		if not e_secreto(a):
			continue
		var id := str(a.id)
		var f := ficha(id)
		if int(f.won) < 1:
			continue
		var d: Dictionary = a.get("dossier", {})
		var pv: Dictionary = a.get("passive", {})
		var pid := str(pv.get("id", ""))
		r.append({"fighter": id, "known": true, "won": int(f.won), "lost": int(f.lost), "first_win_campaign": int(f.first_win_campaign),
			"challenge": int(f.challenge) >= 1, "name": str(a.get("name", "")), "nickname": str(a.get("nick", "")), "profile": str(a.get("profile", "")),
			"passive": {"id": pid, "name": gs.texto_ui("opp_passive_%s_name" % pid, pid.to_upper()), "icon": pid} if pid != "" else {},
			"rap_sheet": str(d.get("rap_sheet", "")), "headline": str(d.get("headline", "")), "witness": str(d.get("witness", "")),
			"clipping": str(a.get("clipping", "")), "challenge_text": str(a.get("challenge", {}).get("text", "")),
			"stamp": gs.preencher(gs.texto_ui("dossier_won_stamp", "VENCIDO NA {n}ª CAMPANHA"), {"n": int(f.first_win_campaign)})})
		if a.has("phase1"):  # 10e2: o dono tem 2 formas: o retrato do caçador e, depois da 1ª vitória, o do demônio (`_f2`)
			r[-1]["name_f2"] = str(a.get("name_f2", ""))
			r[-1]["portrait_f2"] = true
	return r


## 10e2: o cartaz PROCURA-SE do dono: aparece na janela de vitória do Vigia e no Dossiê. `paid` = o carimbo RECOMPENSA: PAGA (depois da 1ª vitória sobre o dono).
## {} se o dono não está no arquivo. `visible` = o Vigia já foi vencido alguma vez (o cartaz existe na linhagem).
func cartaz() -> Dictionary:
	var a := _dono_dado()
	if a.is_empty():
		return {}
	var w: Dictionary = a.get("wanted", {})
	var mes := _mestre_dado()
	var pago := gs.marco(MARCO_DONO)
	return {"visible": not mes.is_empty() and int(ficha(str(mes.id)).won) >= 1, "paid": pago, "title": str(w.get("title", "")), "reward": str(w.get("reward", "")),
		"stamp": str(w.get("paid", "")) if pago else "", "name": str(a.get("name", "")) if pago else str(a.get("anon_name", "")), "day": gs.fight_day}


## 10e2: o verso da ficha de inscrição (a letra miúda da alma): existe a partir da vitória sobre o Vigia. {visible, text}.
func verso_da_ficha() -> Dictionary:
	var a := _dono_dado()
	var mes := _mestre_dado()
	if a.is_empty() or mes.is_empty():
		return {"visible": false, "text": ""}
	return {"visible": int(ficha(str(mes.id)).won) >= 1, "text": str(a.get("verso", ""))}


## 10e2: o aviso "DOJO NO FIM DA REALIDADE LIBERADO" vale desde a 1ª vitória sobre o dono (derivado do marco; o dojo em si é da fase 10f).
func dojo_liberado() -> bool:
	return gs.marco(MARCO_DONO)


## 10f1: o dono do torneio foi vencido NESTA campanha (a escada passou do índice dele): o requisito `secret_owner` do MUDAR para o dojo.
func dono_vencido_na_campanha() -> bool:
	var a := _dono_dado()
	if a.is_empty():
		return false
	for i in gs.lutas.adversarios.size():
		if str(gs.lutas.adversarios[i].id) == str(a.id):
			return gs.indice_escada > i
	return false


func _dono_dado() -> Dictionary:
	for a in gs.lutas.adversarios:
		if e_dono(a):
			return a
	return {}


func _mestre_dado() -> Dictionary:
	for a in gs.lutas.adversarios:
		if e_mestre(a):
			return a
	return {}


## O urso treinando no canto do templo (só visual; nenhum número): {spot, idle, react, hover} ou {} (fora do templo ou nunca vencido).
func urso_no_templo() -> Dictionary:
	if not no_local() or not urso_vencido():
		return {}
	var tp: Dictionary = _urso_dado().get("temple_partner", {})
	if tp.is_empty():
		return {}
	return {"spot": str(tp.spot), "idle": str(tp.idle_anim), "react": str(tp.crit_anim), "hover": gs.texto_ui(str(tp.hover), str(tp.hover))}


## Estado do templo para a tela: envelope, data e o urso parceiro, num bloco só.
func estado_templo() -> Dictionary:
	if not no_local():
		return {"here": false}
	var c := convite()
	return {"here": true, "envelope": bool(c.get("visible", false)), "fight_day": gs.fight_day, "days": gs.dias_para_luta(),
		"next_text": str(c.get("next_text", "")), "partner": not urso_no_templo().is_empty(), "partner_info": urso_no_templo(),
		"seen": bool(c.get("seen", false)), "invite": c}


# ---------------------------------------------------------------- luta: o que a tela precisa (só apresentação)
## O desafio raro cumprido neste resultado? (`res.bear.paw_hits == 0`, venceu e terminou com `min_life` da vida.)
## 10d2: o do ciborgue (`ko_open`) vence antes do fim com o golpe final dentro de uma janela (`res.bear.jams` e `t_ko`).
func desafio_cumprido(opp: Dictionary, res: Dictionary) -> bool:
	var ch: Dictionary = opp.get("challenge", {})
	if ch.is_empty() or not res.has("bear"):
		return false
	if str(ch.get("type", "")) == "no_heavy":  # 10e1: o vigia: sem golpe forte, nem o dele nem o da sombra
		return Luta.desafio_sem_forte(res)
	if str(ch.get("type", "")) == "ko_soul":  # 10e2: o dono: o K.O. final dentro da janela da alma (fase 2)
		return Luta.desafio_ko_alma(res, float(opp.passive.bear.open_s))
	if str(ch.get("type", "")) == "ko_open":
		return Luta.desafio_ko_aberto(res, float(opp.passive.bear.open_s))
	return Luta.desafio_sem_patada(res, float(ch.min_life))


## Chaves extras da luta contra o urso ou o ciborgue (`luta_atual()`): letreiro (anônimo na 1ª vez), vinheta (completa só na 1ª vez), desafio.
func extras_luta(opp: Dictionary, ganhou: bool) -> Dictionary:
	if not e_roteiro(opp):
		return {}
	var primeira := primeira_vez(opp)
	var f := ficha(str(opp.id))
	var m: Dictionary = opp.get("moment", {})
	var r := {"secret": true, "first_time": primeira, "anon": int(f.won) == 0,
		"intro_line": str(opp.get("entry_anon", "")) if primeira else str(opp.get("entry", "")),
		"shown_name": str(opp.get("anon_name", "")) if int(f.won) == 0 else str(opp.name)}
	if not m.is_empty():
		var total := float(m.full_s) if primeira else float(m.short_s)
		r["moment"] = {"id": str(m.id), "full": primeira, "total_s": total, "skippable": bool(m.skippable), "skip_after_s": float(m.skip_after_s),
			"marks": (m.full as Array).duplicate(true) if primeira else [], "debris_stack_max": int(m.debris_stack_max), "bench_line": str(opp.get("bench_line", ""))}
	var ch: Dictionary = opp.get("challenge", {})
	if not ch.is_empty():
		r["challenge"] = {"type": str(ch.type), "min_life": float(ch.get("min_life", 0.0)), "text": str(ch.text), "tip": str(ch.get("tip", "")),
			"done_before": int(f.challenge) >= 1}
	if opp.has("cyborg_screen"):
		r["cyborg_screen"] = (opp.cyborg_screen as Dictionary).duplicate(true)
	if opp.has("mestre_screen"):
		r["mestre_screen"] = (opp.mestre_screen as Dictionary).duplicate(true)
	if opp.has("dono_screen"):  # 10e2: o dono: folhas, tempos, textos, cores e o sinal por cima do pano (só apresentação)
		r["dono_screen"] = (opp.dono_screen as Dictionary).duplicate(true)
		r["verso_line"] = str(opp.get("verso", ""))
	return r


## O bloco `bear` de `luta_atual()`: o roteiro pronto para a tela. `res` = resultado do motor (com `bear`), `salvo` = o resultado salvo.
## `events`: [{t, kind, ...}] em ordem de tempo, kind = stand (ele levanta; `until` = a patada) | arm (a pata vai para trás) | heavy (a PATADA)
## | open (a janela aberta começa) | close (a janela fecha) | claw (arranhão) | paw_lost (a patada não saiu: `cause` ground|clinch|cover).
## `screen` = os tempos da tela (`bear_screen` do dado); `stand_s`/`open_s` = os do roteiro; `defeat_reason` = fur|paw|down|claws (só na derrota).
func info_luta(opp: Dictionary, res: Dictionary, salvo: Dictionary, nota: Dictionary) -> Dictionary:
	if not res.has("bear"):
		return {}
	var b: Dictionary = res.bear
	var rot: Dictionary = opp.passive.bear
	var tela: Dictionary = opp.get("bear_screen", {})
	var stand_s := float(rot.stand_s)
	var open_s := float(rot.open_s)
	var fim := float(salvo.get("t_end", gs.lutas.combate.time_limit))
	var ev: Array = []
	for s in b.stands:
		var t0 := float(s[0])
		var tp := float(s[1])
		ev.append({"t": t0, "kind": "stand", "until": tp, "dur": stand_s})
		if bool(s[2]):
			ev.append({"t": tp, "kind": "paw_lost", "cause": str(s[3]), "from": t0})
		else:
			ev.append({"t": maxf(t0, tp - float(tela.get("arm_s", 0.15))), "kind": "arm"})
	if not (b.pending_stand as Array).is_empty():
		var p0 := float(b.pending_stand[0])
		if p0 < fim - 1.0e-9:  # a subida começou e a luta acabou antes da patada (K.O. ou tempo)
			ev.append({"t": p0, "kind": "stand", "until": float(b.pending_stand[1]), "dur": stand_s, "pending": true})
	for m in b.moves:
		var t := float(m[0])
		match str(m[1]):
			"paw":
				ev.append({"t": t, "kind": "heavy"})
				ev.append({"t": t + float(tela.get("land_s", 0.10)), "kind": "open", "until": t + open_s})
				ev.append({"t": t + open_s, "kind": "close"})
			"scratch":
				ev.append({"t": t, "kind": "claw"})
	ev.sort_custom(func(a: Dictionary, c2: Dictionary) -> bool: return float(a.t) < float(c2.t))
	var r := {"events": ev, "moves": (b.moves as Array).duplicate(true), "stands": (b.stands as Array).duplicate(true), "paws": (b.paws as Array).duplicate(),
		"paw_hits": int(b.paw_hits), "open_hits": int(b.open_hits), "stand_s": stand_s, "open_s": open_s, "open_mult": float(rot.open_mult),
		"screen": tela.duplicate(), "lost": int(b.lost), "challenge_done": desafio_cumprido(opp, {"win": salvo.get("win", false),
			"pct_player": salvo.get("pct_player", 0.0), "bear": b}), "defeat_reason": ""}
	if not bool(salvo.win) and not nota.is_empty():
		r["defeat_reason"] = str(nota.id).trim_prefix(str(opp.passive.id) + "_")
	return r


## 10d2: o bloco `cyborg` de `luta_atual()` (só contra A PRENSA): o roteiro pronto para a tela. `eventos` = os eventos da luta já montados
## (com `phase_after` e `clinch`), para saber em que pose ele está em cada hora (stand | ground | clinch).
## `events`: [{t, kind, state, anim, ...}] em ordem de tempo: tick (o direto da prensa; `anim` heavy | ground_punch | held_clinch; "tss" só no contato)
## | jam (a prensa trava, janela abre junto: `anim` jam_start/jam_ground_start/jam_clinch_start, `hold` o _hold, `until` = T + open_s) | open (a janela
## começa em T) | unlock (T + unlock_at_s: "plim", luz verde; `anim` _release) | close (a janela fecha em T + open_s). Eventos depois do fim da luta saem.
## `jams` = horas dos emperras; `screen` = `cyborg_screen` do dado; `defeat_reason` = metal | jam | tick | gears (só na derrota).
func info_cyborg(opp: Dictionary, res: Dictionary, salvo: Dictionary, nota: Dictionary, eventos: Array) -> Dictionary:
	if not res.has("bear"):
		return {}
	var b: Dictionary = res.bear
	var rot: Dictionary = opp.passive.bear
	var tela: Dictionary = opp.get("cyborg_screen", {})
	var folhas: Dictionary = tela.get("jam_sheets", {"stand": "jam", "ground": "jam_ground", "clinch": "jam_clinch"})
	var open_s := float(rot.open_s)
	var solta := float(tela.get("unlock_at_s", open_s))
	var fim := float(salvo.get("t_end", gs.lutas.combate.time_limit))
	var ev: Array = []
	for m in b.moves:
		var t := float(m[0])
		var estado := _pose_em(eventos, t)
		if str(m[1]) == "jam":
			var f := str(folhas.get(estado, "jam"))
			ev.append({"t": t, "kind": "jam", "state": estado, "anim": f + "_start", "hold": f + "_hold", "release": f + "_release", "until": t + open_s})
			ev.append({"t": t, "kind": "open", "state": estado, "until": t + open_s})
			if t + solta <= fim + 1.0e-9:
				ev.append({"t": t + solta, "kind": "unlock", "state": estado, "anim": f + "_release"})
			if t + open_s <= fim + 1.0e-9:
				ev.append({"t": t + open_s, "kind": "close", "state": estado})
		else:
			var anim := "heavy"
			if estado == "ground":
				anim = "ground_punch"
			elif estado == "clinch":
				anim = "held_clinch"
			ev.append({"t": t, "kind": "tick", "state": estado, "anim": anim})
	ev.sort_custom(func(a: Dictionary, c2: Dictionary) -> bool: return float(a.t) < float(c2.t))
	var r := {"events": ev, "moves": (b.moves as Array).duplicate(true), "jams": (b.jams as Array).duplicate(), "open_hits": int(b.open_hits),
		"open_s": open_s, "open_mult": float(rot.open_mult), "tick_s": float(rot.scratch_gap_s), "screen": tela.duplicate(true),
		"challenge_done": desafio_cumprido(opp, {"win": salvo.get("win", false), "ko": salvo.get("ko", false), "t_ko": salvo.get("t_ko", -1.0), "bear": b}),
		"defeat_reason": ""}
	if not bool(salvo.win) and not nota.is_empty():
		r["defeat_reason"] = str(nota.id).trim_prefix(str(opp.passive.id) + "_")
	return r


## Em que pose o adversário (quem 1) está na hora `t`, pelo último evento da luta até então: ground (de costas, Por cima/Finalização) | clinch | stand.
func _pose_em(eventos: Array, t: float) -> String:
	var estado := "stand"
	for e in eventos:
		if float(e.t) > t + 1.0e-9:
			break
		if bool(e.get("clinch", false)):
			estado = "clinch"
		elif str(e.get("phase_after", "standing")) == "ground":
			estado = "ground"
		else:
			estado = "stand"
	return estado


## 10e1: o bloco `mestre` de `luta_atual()` (só contra O VIGIA): o roteiro pronto para a tela. `eventos` = os eventos da luta (para a pose em cada hora).
## `events`: [{t, kind, state, ...}] em ordem de tempo: lantern (a lanterna acende e a sombra sobe; `until` = o forte) | heavy (o forte; `anim` = folha do
## estado) | echo (a sombra bate em t; `start` = quando a folha da sombra começa; `anim`) | open (a janela abre em t, `until` = t + open_s; ele de olhos
## fechados, a sombra deita) | close (a janela fecha; volta ao idle) | jab (sem lanterna, sem sombra). `state` = stand | ground | clinch na hora do evento.
## `lanterns`/`heavies`/`echoes` = as horas; `window_text_at` = os ecos (índices) onde sai o aviso `fight_mestre_open` (régua do design §3.6).
## `defeat_reason` = lock | window | echo | shadow (só na derrota).
func info_mestre(opp: Dictionary, res: Dictionary, salvo: Dictionary, nota: Dictionary, eventos: Array) -> Dictionary:
	if not res.has("bear"):
		return {}
	var b: Dictionary = res.bear
	var rot: Dictionary = opp.passive.bear
	var tela: Dictionary = opp.get("mestre_screen", {})
	var pesadas: Dictionary = tela.get("heavy_sheets", {"stand": "heavy", "ground": "ground_punch", "clinch": "clinch_punch"})
	var jabs: Dictionary = tela.get("jab_sheets", {"stand": "jab", "ground": "ground_jab", "clinch": "clinch_jab"})
	var ecos: Dictionary = tela.get("echo_sheets", {"stand": "sombra_echo", "ground": "sombra_echo_ground", "clinch": "sombra_echo_clinch"})
	var janelas: Dictionary = tela.get("window_sheets", {"stand": "window", "ground": "window_ground", "clinch": "window_clinch"})
	var open_s := float(rot.open_s)
	var lead_s := float(rot.lead_s)
	var antes := float(tela.get("echo_start_before_s", 0.1))
	var fim := float(salvo.get("t_end", gs.lutas.combate.time_limit))
	var ev: Array = []
	for m in b.moves:
		var t := float(m[0])
		var estado := _pose_em(eventos, t)
		match str(m[1]):
			"paw":
				ev.append({"t": t - lead_s, "kind": "lantern", "state": estado, "until": t})
				ev.append({"t": t, "kind": "heavy", "state": estado, "anim": str(pesadas.get(estado, "heavy"))})
			"echo":
				ev.append({"t": t, "kind": "echo", "state": estado, "anim": str(ecos.get(estado, "sombra_echo")), "start": t - antes})
				ev.append({"t": t, "kind": "open", "state": estado, "anim": str(janelas.get(estado, "window")), "until": t + open_s})
				if t + open_s <= fim + 1.0e-9:
					ev.append({"t": t + open_s, "kind": "close", "state": estado})
			_:
				ev.append({"t": t, "kind": "jab", "state": estado, "anim": str(jabs.get(estado, "jab"))})
	ev.sort_custom(func(a: Dictionary, c2: Dictionary) -> bool: return float(a.t) < float(c2.t))
	var avisos: Array = []  # ecos onde sai "BATA!": os `window_text_count` primeiros, a partir do `window_text_from`-ésimo, cujo aviso termina antes do letreiro do round
	var de := int(tela.get("window_text_from", 2))
	var qtd := int(tela.get("window_text_count", 2))
	var dur_aviso := float(tela.get("window_text_s", 0.8))
	var rl: float = gs.lutas.combate.round_length
	var i := 0
	for e in b.echoes:
		i += 1
		if avisos.size() >= qtd or i < de:
			continue
		var r_ja: float = floor((float(e) + 0.1) / rl) * rl  # B1 (QA): eco que já cai dentro do letreiro do round (de R até R + 1,1) não leva o BATA!
		if r_ja > 0.0 and float(e) < r_ja + 1.1:
			continue
		var r_prox: float = (floor(float(e) / rl + 1.0e-9) + 1.0) * rl  # o próximo letreiro de round depois do eco
		if float(e) + dur_aviso <= r_prox + 1.0e-9 and r_prox < float(gs.lutas.combate.time_limit) - 1.0e-9 or r_prox >= float(gs.lutas.combate.time_limit) - 1.0e-9:
			avisos.append(i - 1)
	var r := {"events": ev, "moves": (b.moves as Array).duplicate(true), "lanterns": (b.lanterns as Array).duplicate(), "heavies": (b.heavies as Array).duplicate(),
		"echoes": (b.echoes as Array).duplicate(), "echo_hits": int(b.echo_hits), "heavy_hits": int(b.heavy_hits), "open_hits": int(b.open_hits),
		"open_s": open_s, "open_mult": float(rot.open_mult), "lead_s": lead_s, "echo_s": float(rot.echo_s), "screen": tela.duplicate(true), "window_text_at": avisos,
		"challenge_done": desafio_cumprido(opp, {"win": salvo.get("win", false), "bear": b}), "defeat_reason": ""}
	if not bool(salvo.win) and not nota.is_empty():
		r["defeat_reason"] = str(nota.id).trim_prefix(str(opp.passive.id) + "_")
	return r


## 10e2: o bloco de UMA FASE do dono (`res` = o resultado dessa fase: `bear.draw` = fase 1, `bear.soul` = fase 2; `opp` = o lutador dessa fase).
## `events`: [{t, kind, state, anim, ...}] em ordem de tempo (t = tempo DENTRO da fase), `state` = stand | ground | clinch na hora do evento. Fase 1: draw_warn (a mão no
## coldre, de S a `until`; `anim` = a folha em loop; `signal_lead_s` = T - S; `over_sheet` = o brilho por cima do pano) | draw (o saque em T; `anim` = o quadro de contato) |
## draw_broken (o duelo cortado em t: você sacou primeiro) | open / close (janela x`open_mult`) | warn_lost (o aviso parou: preso, no chão ou coberto) | jab.
## Fase 2: soul_warn (a mão em brasa abre, de S a T) | grab (o agarrão em T; `taken` = acertou) | soul_out (a alma sai do seu peito em T: `damage` = o que a sua
## vida perdeu, `heal` = o que a barra dele subiu) | swallow (olhos fechados, T a T + open_s) | soul_back (a alma volta em t: `player_gain`, `opp_loss`) | soul_keep (a janela
## fechou sem golpe seu: a alma fica) | souls_return (K.O. final: as almas guardadas voltam todas) | punch (o direto).
func info_dono_fase(opp: Dictionary, res: Dictionary, salvo: Dictionary, nota: Dictionary, eventos: Array) -> Dictionary:
	if not res.has("bear"):
		return {}
	var b: Dictionary = res.bear
	var draw: bool = bool(b.get("draw", false))
	var rot: Dictionary = opp.passive.bear
	var tela: Dictionary = opp.get("dono_screen", {})
	var folhas_jab: Dictionary = tela.get("jab_sheets", {"stand": "cacador_jab", "ground": "cacador_ground_punch", "clinch": "cacador_clinch_punch"})
	var folhas_soco: Dictionary = tela.get("punch_sheets", {"stand": "heavy", "ground": "ground_punch", "clinch": "clinch_punch"})
	var draw_f: Dictionary = tela.get("draw_sheets", {})
	var soul_f: Dictionary = tela.get("soul_sheets", {})
	var sinal: Dictionary = (tela.get("signal_over_sheet", {}) as Dictionary).get("phase1" if draw else "phase2", {})
	var open_s := float(rot.open_s)
	var fim := float(salvo.get("t_end", gs.lutas.combate.time_limit))
	var ev: Array = []
	var cortes: Array = b.breaks
	var almas: Array = b.souls
	for w in b.warnings:
		var S := float(w[0])
		var T := float(w[1])
		var como := str(w[2])
		var ate := T
		if como == "lost":  # o aviso para na hora em que ele fica preso / no chão / coberto (o 1º evento seu fora do "em pé" depois de S)
			for e in eventos:
				if float(e.t) > S + 1.0e-9 and float(e.t) <= T + 1.0e-9 and _pose_em(eventos, float(e.t)) != "stand":
					ate = float(e.t)
					break
		if como == "broken":
			for q in cortes:
				if float(q) >= S - 1.0e-9 and float(q) <= T + 1.0e-9:
					ate = float(q)
					break
		var base := {"state": "stand", "until": ate, "signal_lead_s": T - S, "over_sheet": sinal.duplicate(), "outcome": como}
		if draw:
			var ev_w := base.duplicate()
			ev_w.merge({"t": S, "kind": "draw_warn", "anim": str(draw_f.get("warn_loop", "cacador_draw_warn")), "play": str(draw_f.get("draw", "cacador_heavy")),
				"warn_frames": int(draw_f.get("warn_frames", 8))})
			ev.append(ev_w)
			match como:
				"paw":
					ev.append({"t": T, "kind": "draw", "state": _pose_em(eventos, T), "anim": str(draw_f.get("draw", "cacador_heavy")), "hit_frame": int(draw_f.get("hit_frame", 8))})
				"broken":
					ev.append({"t": ate, "kind": "draw_broken", "state": "stand", "anim": str(draw_f.get("broken", "cacador_draw_broken")), "until": ate + open_s})
					ev.append({"t": ate, "kind": "open", "state": "stand", "until": ate + open_s})
					if ate + open_s <= fim + 1.0e-9:
						ev.append({"t": ate + open_s, "kind": "close", "state": "stand"})
				_:
					ev.append({"t": ate, "kind": "warn_lost", "state": _pose_em(eventos, ate)})
		else:
			var ev_s := base.duplicate()
			ev_s.merge({"t": S, "kind": "soul_warn", "anim": str(soul_f.get("warn_loop", "soul_warn")), "play": str(soul_f.get("grab", "soul_grab")),
				"warn_frames": int(soul_f.get("hit_frame", 8))})
			ev.append(ev_s)
			if como == "lost":
				ev.append({"t": ate, "kind": "warn_lost", "state": _pose_em(eventos, ate)})
			elif como == "paw":
				var alma := []
				for a in almas:
					if absf(float(a[0]) - T) < 1.0e-9:
						alma = a
				ev.append({"t": T, "kind": "grab", "state": "stand", "anim": str(soul_f.get("grab", "soul_grab")), "hit_frame": int(soul_f.get("hit_frame", 8)),
					"soul_frame": int(soul_f.get("soul_frame", 9)), "taken": not alma.is_empty()})
				if not alma.is_empty():
					ev.append({"t": T, "kind": "soul_out", "state": "stand", "damage": float(alma[1]), "heal": float(alma[2])})
					ev.append({"t": T, "kind": "swallow", "state": "stand", "anim": str(soul_f.get("swallow", "soul_swallow")), "until": T + open_s})
					if float(alma[3]) >= 0.0:
						ev.append({"t": float(alma[3]), "kind": "soul_back", "state": "stand", "player_gain": float(alma[1]), "opp_loss": float(alma[2])})
					elif T + open_s <= fim + 1.0e-9:
						ev.append({"t": T + open_s, "kind": "soul_keep", "state": "stand"})
					if T + open_s <= fim + 1.0e-9:
						ev.append({"t": T + open_s, "kind": "close", "state": "stand"})
	for m in b.moves:
		var t := float(m[0])
		if str(m[1]) in ["scratch", "lost"]:
			var estado := _pose_em(eventos, t)
			ev.append({"t": t, "kind": "jab" if draw else "punch", "state": estado, "anim": str((folhas_jab if draw else folhas_soco).get(estado, "jab" if draw else "heavy"))})
	if not draw and bool(salvo.get("win", false)) and bool(salvo.get("ko", false)):
		var presas := 0
		for a in almas:
			if float(a[3]) < 0.0:
				presas += 1
		if presas >= 1:
			ev.append({"t": float(salvo.get("t_ko", fim)), "kind": "souls_return", "state": "ground", "count": presas})
	ev.sort_custom(func(a: Dictionary, c2: Dictionary) -> bool: return float(a.t) < float(c2.t))
	var r := {"phase": 1 if draw else 2, "events": ev, "moves": (b.moves as Array).duplicate(true), "warnings": (b.warnings as Array).duplicate(true), "breaks": (b.breaks as Array).duplicate(),
		"souls": (b.souls as Array).duplicate(true), "draw_hits": int(b.draw_hits), "grabs": int(b.grabs), "open_hits": int(b.open_hits), "windows_hit": (b.windows_hit as Array).duplicate(),
		"stand_s": float(rot.stand_s), "open_s": open_s, "open_mult": float(rot.open_mult), "t_end": fim, "defeat_reason": ""}
	if not draw:
		r["soul_heal"] = float(rot.soul_heal)
		r["soul_max"] = int(rot.soul_max)
		r["souls_kept"] = (b.souls as Array).filter(func(a: Array) -> bool: return float(a[3]) < 0.0).size()
	if not bool(salvo.get("win", false)) and not nota.is_empty():
		r["defeat_reason"] = str(nota.id).trim_prefix(str(opp.passive.id) + "_")
	return r


## 10e2: a troca de fase (só tela). `t1` = o fim da fase 1 (o K.O. à vista, ou o fim do tempo), `primeira` = a 1ª luta da linhagem (3 s; depois 1 s).
## `suppress_round_sign` = o fim da fase 1 caiu no letreiro de um round: ele NÃO aparece (nada sob o letreiro, regra do B1).
func info_troca(opp: Dictionary, t1: float, primeira: bool, v2: float) -> Dictionary:
	var entre: Dictionary = opp.get("between", {})
	var tela: Dictionary = opp.get("dono_screen", {})
	var c: Dictionary = gs.lutas.combate
	var q: Dictionary = opp.phase1.passive.bear.get("quiet", {})
	var suprime := false
	var rl: float = c.round_length
	var kk := 1
	while float(kk) * rl < float(c.time_limit) - 1.0e-9:
		var R := float(kk) * rl
		if t1 >= R - 1.0e-9 and t1 < R + float(q.get("sign_s", 0.9)) + float(q.get("after_s", 0.2)) - 1.0e-9:
			suprime = true
		kk += 1
	var seg := float(entre.get("turn_s", 3.0)) if primeira else float(entre.get("turn_s_short", 1.0))
	var tempos: Array = tela.get("turn_times", [0.0, 0.5, 1.5, 2.25, 3.0])
	return {"start_t": t1, "seconds": seg, "short": not primeira, "skippable": true, "skip_after_s": float(entre.get("skip_after_s", 0.3)),
		"sheets": (tela.get("turn_sheets", []) as Array).duplicate(), "times": (tempos as Array).duplicate(), "pistol_sprite": str(tela.get("pistol_sprite", "")),
		"pistol_melt_at_s": float(tela.get("pistol_melt_at_s", 0.5)), "banner": str(tela.get("phase2_banner", "")),
		"banner_at_s": float(tempos[3]) if primeira and tempos.size() > 3 else 0.5, "suppress_round_sign": suprime,
		"arena_layer_f2": str(tela.get("arena_layer_f2", "")), "life_start_2": v2, "name_f2": str(opp.get("name_f2", "")),
		"overall_s": seg}


# ---------------------------------------------------------------- prévia
## Chamada no fim de `_liga.chaves_previa`: o urso (bloco `bear`, `bear_challenge`) e o ciborgue (bloco `cyborg`, `cyborg_challenge`).
## A linha da luta, os tempos do roteiro e a chance do desafio raro (200 sementes, por tática).
func ajustar_previa(opp: Dictionary, r: Dictionary) -> void:
	if not e_roteiro(opp) or r.is_empty():
		return
	var rot: Dictionary = opp.passive.bear
	var cib := e_ciborgue(opp)
	var mes := e_mestre(opp)
	var dono := e_dono(opp)
	r["secret"] = true
	r["fight_line"] = str(opp.get("fight_line", ""))
	if dono:  # 10e2: o dono: as 2 regras, a tirinha de 4 quadros e os números das 2 fases (a chance é a da luta inteira)
		var r1: Dictionary = opp.phase1.passive.bear if opp.has("phase1") else {}
		r["dono"] = {"phases": 2 if opp.has("phase1") else 1, "name_f2": str(opp.get("name_f2", "")),
			"phase1": {"stand_s": float(r1.get("stand_s", 0.0)), "open_s": float(r1.get("open_s", 0.0)), "open_mult": float(r1.get("open_mult", 1.0)),
				"paw_mult": float(r1.get("paw_mult", 1.0)), "break_recover_s": float(r1.get("break_recover_s", 0.0)), "break_tactics": (r1.get("break_tactics", []) as Array).duplicate()},
			"phase2": {"stand_s": float(rot.stand_s), "open_s": float(rot.open_s), "soul_heal": float(rot.soul_heal), "soul_max": int(rot.soul_max), "paw_dodge_add": float(rot.paw_dodge_add)},
			"strip": [gs.texto_ui("previa_dono_strip_1", ""), gs.texto_ui("previa_dono_strip_2", ""), gs.texto_ui("previa_dono_strip_3", ""), gs.texto_ui("previa_dono_strip_4", "")],
			"strip_frames": ["cacador_heavy:3", "cacador_draw_broken:1", "soul_warn:0", "soul_swallow:0"]}
	elif mes:  # 10e1: o bloco `mestre` da prévia (a tirinha de 3 quadros usa os textos previa_mestre_strip_1/2/3)
		r["mestre"] = {"heavy": "echo", "lead_s": float(rot.lead_s), "echo_s": float(rot.echo_s), "open_s": float(rot.open_s), "open_mult": float(rot.open_mult),
			"echo_mult": float(rot.echo_mult), "paw_mult": float(rot.paw_mult), "scratch_mult": float(rot.scratch_mult),
			"strip": [gs.texto_ui("previa_mestre_strip_1", ""), gs.texto_ui("previa_mestre_strip_2", ""), gs.texto_ui("previa_mestre_strip_3", "")]}
	elif cib:
		r["cyborg"] = {"heavy": "jam", "open_s": float(rot.open_s), "open_mult": float(rot.open_mult), "tick_s": float(rot.scratch_gap_s),
			"scratch_mult": float(rot.scratch_mult), "recover_s": float(rot.recover_s)}
	else:
		r["bear"] = {"stand_s": float(rot.stand_s), "open_s": float(rot.open_s), "open_mult": float(rot.open_mult), "paw_mult": float(rot.paw_mult),
			"scratch_mult": float(rot.scratch_mult)}
	var ch: Dictionary = opp.get("challenge", {})
	if ch.is_empty():
		return
	var jog: Array = gs._luta._atributos_array()
	var adv: Array = gs._luta._array_adversario(opp)
	var min_life := float(ch.get("min_life", 0.0))
	var open_s := float(rot.open_s)
	var cond := func(res: Dictionary) -> bool:
		if dono:
			return Luta.desafio_ko_alma(res, open_s)
		if mes:
			return Luta.desafio_sem_forte(res)
		return Luta.desafio_ko_aberto(res, open_s) if cib else Luta.desafio_sem_patada(res, min_life)
	var por_tatica := {}
	var passa1 := {}  # 10e2: "PASSA DA 1ª FASE" por tática (as mesmas sementes)
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)
		var cnt := [0]
		var cnd: Callable = cond
		if dono:
			cnd = func(res: Dictionary) -> bool:
				if int(res.get("phase_end", 1)) == 2:
					cnt[0] += 1
				return cond.call(res)
		var det: Dictionary = mt.chance_detalhada(jog, adv, str(t.id), 0, cnd)
		por_tatica[str(t.id)] = gs._textos._porcentagem(float(det.cond_wins) / float(det.n))
		passa1[str(t.id)] = gs._textos._porcentagem(float(cnt[0]) / float(det.n))
	if dono:
		var p1 := int(passa1.get(gs.tatica, 0))
		r["phase1_chance"] = {"percent": p1, "tactics": passa1, "text": gs.preencher(gs.texto_ui("previa_dono_phase1", "PASSA DA 1ª FASE: {n}%"), {"n": p1})}
	var bloco := {"type": str(ch.type), "min_life": min_life, "text": str(ch.text), "tip": str(ch.get("tip", "")),
		"percent": int(por_tatica.get(gs.tatica, 0)), "tactics": por_tatica, "done_before": int(ficha(str(opp.id)).challenge) >= 1}
	r["dono_challenge" if dono else ("mestre_challenge" if mes else ("cyborg_challenge" if cib else "bear_challenge"))] = bloco


# ---------------------------------------------------------------- vitória e derrota
## Chamada em `concluir_luta` (vitória, depois de somar a escada, antes do salvar). `snap` = a luta salva (`result.bear.paw_hits`).
## Devolve as chaves do resumo: {secret_won, secret_first_win, secret_trophy {id, rare, sprite, name}, secret_challenge, secret_rare_new,
## secret_prize_title, secret_prize_line, secret_press_title, secret_menu_mark (1ª vez), bear_partner (o urso aparece no templo)}.
## 10d2: o ciborgue devolve as mesmas chaves, sem `bear_partner`, e na 1ª vitória da linhagem traz `secret_close_line` (o fecho da 10d) e dispara
## a fala da juíza (`secret_10d_closed`). A vitória sobre o urso traz `secret_next_line` ("PRÓXIMO INSCRITO… DIA {n}") e `secret_next_name` (o nome anônimo
## do próximo até a 1ª vitória da linhagem sobre ele) para a janela de vitória, no lugar de CAMPANHA COMPLETA.
func ao_vencer(opp: Dictionary, snap: Dictionary) -> Dictionary:
	if not e_roteiro(opp):
		ao_avancar()
		return {}
	var cib := e_ciborgue(opp)
	var mes := e_mestre(opp)
	var dono := e_dono(opp)
	var f := _ficha_gravar(str(opp.id))
	var antes := int(f.won)
	var desafio_antes := int(f.get("challenge", 0))
	f["won"] = antes + 1
	if int(f.get("first_win_campaign", 0)) <= 0:
		f["first_win_campaign"] = gs.numero_carreira()
	var res: Dictionary = snap.result
	var cumpriu := desafio_cumprido(opp, {"win": true, "ko": res.get("ko", false), "t_ko": res.get("t_ko", -1.0), "pct_player": res.get("pct_player", 0.0),
		"bear": res.get("bear", {"paw_hits": 1})})
	if cumpriu:
		f["challenge"] = desafio_antes + 1
	var primeira := gs._escola._gravar_marco(MARCO_DONO if dono else (MARCO_MESTRE if mes else (MARCO_CIBORGUE if cib else MARCO_URSO)), {}, false)
	var t: Dictionary = opp.get("trophy", {})
	var r := {"secret_won": true, "secret_first_win": primeira, "secret_challenge": cumpriu, "secret_rare_new": cumpriu and desafio_antes == 0,
		"secret_trophy": {"id": str(t.get("id", "urso_claw")), "rare": cumpriu, "sprite": str(t.get("sprite_rare", "")) if cumpriu else str(t.get("sprite", "")),
			"name": str(t.get("name_rare", "")) if cumpriu else str(t.get("name", ""))},
		"secret_prize_title": str(opp.get("prize_title", "")), "secret_prize_line": str(opp.get("prize_line", "")),
		"secret_press_title": str(opp.get("press_title", ""))}
	if dono:  # 10e2: o último da liga: sem fecho, sem próximo, sem parceiro. 1ª vez: o título (carimbo sobre o cartaz), o aviso do dojo e a fala do Osmar
		if primeira:
			r["secret_title"] = str(opp.get("wanted", {}).get("paid", ""))
			r["secret_dojo_line"] = str(opp.get("dojo_line", ""))
			r["secret_osmar_line"] = str(opp.get("osmar_line", ""))
			gs.disparar_gatilho(MARCO_DONO)  # a fala do Osmar (uma vez, na próxima vaga livre)
	elif cib or mes:
		if primeira and e_ultimo_da_liga(opp):  # 10e1: o fecho da escada só aparece no último da liga (nada anuncia o dono do torneio)
			r["secret_close_line"] = str(opp.get("close_line", ""))
		if primeira and cib:
			gs.disparar_gatilho("secret_10d_closed")  # a fala do Osmar da 10d (uma vez, na próxima vaga livre), como antes
		if not e_ultimo_da_liga(opp):
			_chegada_do_proximo(r)  # a PRENSA: a linha do próximo inscrito (o vigia)
	else:
		r["bear_partner"] = true
		_chegada_do_proximo(r)
	if primeira:
		r["secret_menu_mark"] = str(opp.get("menu_mark", ""))
	return r


## A vitória acabou de somar a escada e pôr a data (`fight_day`): se o próximo é outro do torneio, o resumo ganha a linha de chegada dele.
func _chegada_do_proximo(r: Dictionary) -> void:
	if gs.escada_completa():
		return
	var prox: Dictionary = gs.lutas.adversarios[gs.indice_escada]
	if not e_secreto(prox) or str(prox.get("next_line", "")) == "":
		return
	var conhecido := int(ficha(str(prox.id)).won) >= 1
	r["secret_next_line"] = gs.preencher(str(prox.next_line), {"n": gs.fight_day})
	r["secret_next_name"] = str(prox.name) if conhecido else str(prox.get("anon_name", ""))
	r["secret_next_day"] = gs.fight_day
	if prox.has("wanted"):  # 10e2: o cartaz PROCURA-SE do dono (rosto do discípulo) na janela de vitória do Vigia, no lugar do fecho
		r["secret_wanted"] = {"title": str(prox.wanted.title), "reward": str(prox.wanted.reward), "day": gs.fight_day, "line": r.secret_next_line}


## Chamada em `concluir_luta` (derrota, antes de encerrar a carreira): soma a derrota na ficha (mesmo save do fim).
func ao_perder(opp: Dictionary) -> void:
	if not e_roteiro(opp):
		return
	var f := _ficha_gravar(str(opp.id))
	f["lost"] = int(f.lost) + 1


# ---------------------------------------------------------------- save (tudo opcional; ausente = padrão)
## permanent.secret {id: {won, lost, first_win_campaign, challenge}}: só ids do torneio, números inteiros >= 0, só entra com algo dentro.
## Vitória sem cinturão mundial na linhagem = descartada, com aviso (mesma regra do templo).
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	if not p.has("secret"):
		return
	var s = p.secret
	if not (s is Dictionary):
		gs._avisar("Ficha do torneio secreto inválida: removida.")
		return
	var ok := {}
	for id in s:
		var f = s[id]
		if not (f is Dictionary) or not _id_do_torneio(str(id)):
			continue
		var won := gs._inteiro_valido(f.get("won", 0), 1.0e9)
		var lost := gs._inteiro_valido(f.get("lost", 0), 1.0e9)
		var cap := gs._inteiro_valido(f.get("first_win_campaign", 0), 1.0e9)
		var ch := mini(gs._inteiro_valido(f.get("challenge", 0), 1.0e9), won)
		if won + lost <= 0:
			continue
		if won >= 1 and int(r.get("world_belts", 0)) < 1:
			gs._avisar("Vitória no torneio secreto sem o Cinturão Mundial na linhagem: descartada.")
			continue
		if won >= 1 and _e_ciborgue_id(str(id)) and not _urso_vencido_no_bruto(s):  # 10d2: o ciborgue só existe depois do urso
			gs._avisar("Vitória sobre A PRENSA sem o urso vencido na linhagem: descartada.")
			continue
		if won >= 1 and _e_mestre_id(str(id)) and not _ciborgue_vencido_no_bruto(s):  # 10e1: o vigia só existe depois da PRENSA
			gs._avisar("Vitória sobre O VIGIA sem A PRENSA vencida na linhagem: descartada.")
			continue
		if won >= 1 and _e_dono_id(str(id)) and not _mestre_vencido_no_bruto(s):  # 10e2: o dono só existe depois do vigia
			gs._avisar("Vitória sobre o dono do torneio sem O VIGIA vencido na linhagem: descartada.")
			continue
		var limpo := {"won": won, "lost": lost, "first_win_campaign": cap if won >= 1 else 0}
		if ch > 0:
			limpo["challenge"] = ch
		ok[str(id)] = limpo
	if not ok.is_empty():
		r["secret"] = ok


func _e_ciborgue_id(id: String) -> bool:
	for a in gs.lutas.adversarios:
		if str(a.id) == id and e_ciborgue(a):
			return true
	return false


func _e_dono_id(id: String) -> bool:
	for a in gs.lutas.adversarios:
		if str(a.id) == id and e_dono(a):
			return true
	return false


## O vigia tem `won >= 1` no bloco bruto do save (ainda não limpo).
func _mestre_vencido_no_bruto(s: Dictionary) -> bool:
	for a in gs.lutas.adversarios:
		if e_mestre(a) and s.get(str(a.id), null) is Dictionary:
			return gs._inteiro_valido((s[str(a.id)] as Dictionary).get("won", 0), 1.0e9) >= 1
	return false


func _e_mestre_id(id: String) -> bool:
	for a in gs.lutas.adversarios:
		if str(a.id) == id and e_mestre(a):
			return true
	return false


## A PRENSA tem `won >= 1` no bloco bruto do save (ainda não limpo).
func _ciborgue_vencido_no_bruto(s: Dictionary) -> bool:
	for a in gs.lutas.adversarios:
		if e_ciborgue(a) and s.get(str(a.id), null) is Dictionary:
			return gs._inteiro_valido((s[str(a.id)] as Dictionary).get("won", 0), 1.0e9) >= 1
	return false


## O urso tem `won >= 1` no bloco bruto do save (ainda não limpo).
func _urso_vencido_no_bruto(s: Dictionary) -> bool:
	for a in gs.lutas.adversarios:
		if e_urso(a) and s.get(str(a.id), null) is Dictionary:
			return gs._inteiro_valido((s[str(a.id)] as Dictionary).get("won", 0), 1.0e9) >= 1
	return false


func _id_do_torneio(id: String) -> bool:
	for a in gs.lutas.adversarios:
		if str(a.id) == id and e_secreto(a):
			return true
	return false
