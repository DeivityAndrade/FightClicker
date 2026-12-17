extends RefCounted
## Fase 11a: a ÚLTIMA LUTA no dojo (docs/fases/fase11a-design.md). O John Bullet mais velho luta com o roteiro do urso (10d1) da `final_fight` de
## data/dojo.json: os dois toques são o aviso fixo (`stand_s`), o gancho é a patada. Fora da escada e da campanha: não usa `gs.luta`, nem
## `indice_escada`, nem dias de preparo. Perder não custa nada (só `permanent.final_john.lost`); vencer não paga nada (só `won`).
## Fase 11b: depois da 1ª vitória, foto (`permanent.final_john.photo`), cena Vitória final (marco `cena_vitoria_final`), créditos, o John na
## esteirinha e a REVANCHE (prêmio zero; ele também treina: `k = max(1, S_jog / (ratio x S_J))`). Design: docs/fases/fase11b-design.md.
## Trabalha nas variáveis do GameState (`gs`); a API pública tem repasse no GameState.

const _TETO := 1000000000
const _TRAVA_S := 120.0  # a tela esqueceu de chamar `final_voltar()`: devolve a sala sozinho

var gs: EstadoJogo  # o GameState (autoload)
var _validado := false
var _cfg: Dictionary = {}  # `final_fight` validado ({} = sem a última luta)
var _ativa := false  # a tela da última luta está aberta (a sala não anda, como numa luta normal)
var _t_ativa := 0.0


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- dados
## O bloco `final_fight` validado; {} se ausente ou inválido (o dojo é o da 10f2). Campo ruim = tudo descartado, com aviso.
func final_dado() -> Dictionary:
	if _validado:
		return _cfg
	_validado = true
	_cfg = {}
	var b: Dictionary = gs.dojo.final_cru
	if b.is_empty():
		return _cfg
	var id := str(b.get("id", ""))
	if id == "":
		push_warning("final_fight sem `id`: sem última luta.")
		return _cfg
	var f := b.duplicate(true)
	for k in ["strength", "agility", "endurance"]:
		var v = b.get(k, null)
		if (typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT) or not is_finite(float(v)) or float(v) <= 0.0:
			push_warning("final_fight.%s inválido: sem última luta." % k)
			return _cfg
		f[k] = float(v)
	var am := {}
	var bruto = b.get("art_mult", {})
	if bruto is Dictionary:
		for k in bruto:
			var m = bruto[k]
			if (typeof(m) != TYPE_FLOAT and typeof(m) != TYPE_INT) or not is_finite(float(m)) or float(m) <= 0.0:
				push_warning("final_fight.art_mult.%s inválido: sem última luta." % str(k))
				return _cfg
			am[str(k)] = float(m)
	f["art_mult"] = am
	var passiva: Dictionary = gs.lutas._validar_passiva_adv(b.get("passive", null), id)
	if passiva.is_empty() or not passiva.has("bear") or passiva.has("locks") or passiva.has("guard"):
		push_warning("final_fight.passive inválida (precisa de `bear` e nenhuma trava): sem última luta.")
		return _cfg
	f["passive"] = passiva
	_cfg = f
	return _cfg


func _t(chave: String, padrao: String = "") -> String:
	return gs.texto_ui(chave, padrao)


# ---------------------------------------------------------------- ficha (permanent.final_john)
func _ficha() -> Dictionary:
	var f = gs.permanente.get("final_john", {})
	if not (f is Dictionary):
		return {"won": 0, "lost": 0, "first_win_campaign": -1}
	return {"won": int(f.get("won", 0)), "lost": int(f.get("lost", 0)), "first_win_campaign": int(f.get("first_win_campaign", -1))}


## A ficha como está no permanent (cópia; inclui `photo`). {} se não existe.
func _ficha_crua() -> Dictionary:
	var f = gs.permanente.get("final_john", {})
	return (f as Dictionary).duplicate(true) if f is Dictionary else {}


## {revealed, won, lost, first_win_campaign}: a prévia e o histórico. `revealed` = o marco do Reencontro já foi gravado (antes: silhueta).
func final_info() -> Dictionary:
	var f := _ficha()
	return {"revealed": revelado(), "won": f.won, "lost": f.lost, "first_win_campaign": f.first_win_campaign}


func revelado() -> bool:
	var d := final_dado()
	return not d.is_empty() and gs.marco(str(d.get("reveal_milestone", "cena_reencontro_final")))


## Grava o marco do Reencontro (o 1º quadro da cena chama). Devolve true se gravou agora.
func marcar_reencontro() -> bool:
	var d := final_dado()
	if d.is_empty() or not final_disponivel():
		return false
	return gs._escola._gravar_marco(str(d.get("reveal_milestone", "cena_reencontro_final")))


## A final existe agora? No dojo, lutador da campanha != John (trava da Carreira 1), escola ainda sem vencer, dados válidos.
func final_disponivel() -> bool:
	if final_dado().is_empty() or not gs._dojo.no_dojo():
		return false
	if gs.lutador_atual() == "first":
		return false
	return int(_ficha().won) == 0


## Pode abrir a prévia/lutar agora: disponível, nenhuma luta/fim/sucessão/modal e a tela da última luta fechada.
func pode_agora() -> bool:
	return final_disponivel() and not _ativa and gs.luta.is_empty() and gs.fim.is_empty() and gs.sucessao == "none" \
		and gs.cena_sala == "" and not gs.modal_aberto and gs.treino_fora == "" and gs.ronda_ativa == "" and not gs.escolha_arte_pendente()


## 11b: a tela da última luta/revanche/cena está aberta ou já pode ser aberta (sem luta, fim, sucessão, cena, janela, treino fora, ronda, escolha de arte).
func _livre() -> bool:
	return not _ativa and gs.luta.is_empty() and gs.fim.is_empty() and gs.sucessao == "none" \
		and gs.cena_sala == "" and not gs.modal_aberto and gs.treino_fora == "" and gs.ronda_ativa == "" and not gs.escolha_arte_pendente()


# ---------------------------------------------------------------- sala parada durante a tela
func ativa() -> bool:
	return _ativa


## A tela fechou a janela da última luta (VOLTAR AO DOJO): a sala volta a andar.
func voltar() -> void:
	_ativa = false
	_t_ativa = 0.0


func tick(delta: float) -> void:
	if not _ativa:
		return
	_t_ativa += delta
	if _t_ativa >= _TRAVA_S:
		voltar()


func zerar() -> void:
	_ativa = false
	_t_ativa = 0.0


# ---------------------------------------------------------------- o adversário
func _mult_da_arte() -> float:
	return float(final_dado().get("art_mult", {}).get(gs.arte_id, 1.0))


## O John já com o `art_mult` da arte principal do lutador (o vetor vale em toda parte: prévia, luta).
func adversario(k: float = 1.0) -> Dictionary:
	var d := final_dado()
	if d.is_empty():
		return {}
	var m := _mult_da_arte() * maxf(k, 1.0)  # 11b: `k` > 1 na revanche (ele também treina)
	return {"id": str(d.id), "name": _t(str(d.get("name", "")), ""), "strength": float(d.strength) * m, "agility": float(d.agility) * m,
		"endurance": float(d.endurance) * m, "passive": (d.passive as Dictionary).duplicate(true), "style": str(d.get("style", "john_old")),
		"profile": str(d.get("profile", "FORTE")), "belt": false, "prize_money": 0.0, "prize_fame": 0, "bear_screen": {}}


func _array(k: float = 1.0) -> Array:
	var o := adversario(k)
	return [o.strength, o.agility, o.endurance, o.passive]


# ---------------------------------------------------------------- faltou e motivo
## "Quanto faltou" da derrota (design §5.1): {kind: "ko" | "points", n 1..100}. K.O.: o que sobrou da vida dele; pontos: a vantagem dele no sino.
func faltou(res: Dictionary) -> Dictionary:
	if bool(res.get("ko", false)):
		return {"kind": "ko", "n": clampi(int(ceil(100.0 * float(res.get("pct_opponent", 0.0)) - 1.0e-9)), 1, 100)}
	var dif := float(res.get("pct_opponent", 0.0)) - float(res.get("pct_player", 0.0))
	return {"kind": "points", "n": clampi(int(ceil(100.0 * dif - 1.0e-9)), 1, 100)}


func _texto_faltou(f: Dictionary) -> String:
	var d := final_dado()
	var chave := str(d.get("short", {}).get(f.kind, "final_short_ko" if f.kind == "ko" else "final_short_points"))
	return gs.preencher(_t(chave, ""), {"n": int(f.n)})


## A fala do John depois da derrota: rodízio pelo número de derrotas ANTES desta (sem sorteio).
func fala_da_derrota(lost_antes: int) -> String:
	var l: Array = final_dado().get("defeat_lines", [])
	if l.is_empty():
		return ""
	return str(l[posmod(lost_antes, l.size())])


# ---------------------------------------------------------------- prévia
## Prévia da última luta: 3 táticas com as sementes de sempre, vetor do John já com o `art_mult`. {} se não pode.
## revealed false = silhueta (título e linha ocultos); depois do marco: nome, retrato, linha.
func previa() -> Dictionary:
	return _previa(false)


func _previa(revanche: bool) -> Dictionary:
	if not (revanche_pode_agora() if revanche else pode_agora()):
		return {}
	var d := final_dado()
	var jog: Array = gs._luta._atributos_cru()
	var k := revanche_fator() if revanche else 1.0
	var adv := _array(k)
	var opp := adversario(k)
	var riscos := {}
	var passivas := {}
	var com_passiva: bool = not gs.motor.passiva.is_empty()
	var melhor := ""
	var mc := -1.0
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)
		var det: Dictionary = mt.chance_detalhada(jog, adv, str(t.id))
		riscos[t.id] = {"label": mt.rotulo(det.chance), "chance": det.chance, "percent": gs._textos._porcentagem(det.chance)}
		if com_passiva:
			passivas[t.id] = gs._textos.passiva_da_previa(mt.estado_passiva(jog, adv, t.id), det, t.id, mt)
		if float(det.chance) > mc:
			mc = float(det.chance)
			melhor = str(t.id)
	var tatica := str(gs.tatica) if riscos.has(gs.tatica) else str(gs.lutas.tatica_padrao)
	var rev := revelado()
	var f := _ficha()
	var r := {"final": true, "revealed": rev, "silhouette": not rev,
		"title": _t(str(d.get("name", "")), "") if rev else _t(str(d.get("anon_name", "")), ""),
		"line": _t(str(d.get("preview_line", "")), "") if rev else _t(str(d.get("preview_line_hidden", "")), ""),
		"first_time": not rev, "won": f.won, "lost": f.lost,
		"opponent": {"id": str(opp.id), "name": str(opp.name) if rev else "", "profile": str(opp.profile), "strength": opp.strength,
			"agility": opp.agility, "endurance": opp.endurance},
		"you": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]},
		"tactic": tatica, "risks": riscos, "risk": str(riscos[tatica].label), "best_tactic": melhor,
		"show_percent": true, "percent": int(riscos[tatica].percent),
		"percent_text": gs.preencher(_t("preview_percent", "{n}%"), {"n": int(riscos[tatica].percent)}),
		"lead": gs.motor.destaque(jog, adv), "art": gs.arte_id, "art_fight_text": gs.texto_passiva(gs.arte_id, gs.passiva_carreira),
		"art_passive": gs.passiva_carreira if gs.arte_id != "" else 0}
	if com_passiva:
		var atual: Dictionary = passivas.get(tatica, {})
		r["passive_name"] = atual.get("name", "")
		r["passive_line"] = atual.get("line", "")
		r["passive_state"] = atual.get("state", {})
		r["passive_share"] = atual.get("share", "")
		r["passive_share_n"] = atual.get("share_n", 0)
		r["passive_tactics"] = passivas
	if rev:
		r.merge(gs._liga.chaves_previa(opp))  # a passiva dele (DOIS TOQUES): só depois do Reencontro (antes entrega o roteiro)
	if revanche:  # 11b §5.4: título REVANCHE, "SEM PRÊMIO", contagem e (com k > 1) "ELE TAMBÉM TREINOU."
		var rc := rematch_dado()
		r["rematch"] = true
		r["k"] = k
		r["trained"] = k > 1.0
		r["trained_text"] = _t(str(rc.preview_trained), "") if k > 1.0 else ""
		r["rematch_title"] = _t(str(rc.title), "")
		r["rematch_line"] = _t(str(rc.line), "")
		r["rematch_count"] = gs.preencher(_t(str(rc.count), ""), {"n": int(f.won)})
		r["title"] = _t(str(d.get("name", "")), "")
	return r


# ---------------------------------------------------------------- a luta
## Luta a última luta na tática dada ("" = a escolhida). Grava tudo numa gravação só (a ficha) e devolve a info da tela (formato do
## `luta_atual()`) com o bloco `john` (roteiro: eventos, toques, janela) e `final` (fim, faltou, motivo, fala, prêmio). {} se não pode.
func lutar(tatica_id: String = "") -> Dictionary:
	return _lutar(tatica_id, false)


func _lutar(tatica_id: String, revanche: bool) -> Dictionary:
	if not (revanche_pode_agora() if revanche else pode_agora()):
		return {}
	var tat := tatica_id if tatica_id != "" else str(gs.tatica)
	if gs.lutas.tatica(tat).is_empty():
		return {}
	var d := final_dado()
	var jog: Array = gs._luta._atributos_cru()
	var k := revanche_fator() if revanche else 1.0
	var adv := _array(k)
	var opp := adversario(k)
	var semente := int(gs.rng.randi())
	var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)  # sem travas: sempre o principal (o plano B nunca abre)
	var res := mu.lutar(jog, adv, tat, semente, true)
	var venceu := bool(res.win)
	var primeira_vez := not revelado()
	var antes := _ficha()
	# ---- gravação única: só a ficha (e o marco do Reencontro, se ainda não foi gravado pela cena)
	var nova := _ficha_crua()  # cópia inteira: a `photo` nunca se perde (a revanche não troca a foto)
	nova["won"] = int(antes.won)
	nova["lost"] = int(antes.lost)
	nova["first_win_campaign"] = int(antes.first_win_campaign)
	if venceu:
		nova["won"] = mini(int(antes.won) + 1, _TETO)
		if int(antes.won) == 0:
			nova["first_win_campaign"] = gs.numero_carreira()
			nova["win_kind"] = tipo_da_vitoria(res)  # 11b: ko | submission | points
			nova["photo"] = _foto_nova()  # 11b: o discípulo que venceu, no mesmo salvar() do `won`
	else:
		nova["lost"] = mini(int(antes.lost) + 1, _TETO)
	gs.permanente["final_john"] = nova
	gs._escola._gravar_marco(str(d.get("reveal_milestone", "cena_reencontro_final")), {}, false)
	gs.salvar()
	_ativa = true
	_t_ativa = 0.0
	# ---- o que a tela mostra
	var salvo: Dictionary = gs._luta._resultado_salvo(res)
	var luta_d := {"opponent": str(opp.id), "tactic": tat, "seed": semente, "player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}
	var info: Dictionary = gs._luta._montar_info_luta(opp, res, salvo, luta_d, mu)
	info["arena"] = str(d.get("arena", "arena_dojo"))
	var nota := {} if venceu else mu.nota_adversario(res, adv)
	var bloco: Dictionary = gs._secreto.info_luta(opp, res, salvo, nota)
	bloco["screen"] = (d.get("john_screen", {}) as Dictionary).duplicate(true)
	bloco["first_warning_text"] = _t(str(d.get("john_screen", {}).get("first_warning_text", "fight_john_taps")), "")
	info["john"] = bloco
	var fim := {"win": venceu, "first_time": primeira_vez, "revealed": true, "name": _t(str(d.get("name", "")), ""),
		"won_before": int(antes.won), "lost_before": int(antes.lost), "first_win": venceu and int(antes.won) == 0,
		"won": int(nova.won), "lost": int(nova.lost), "kind": "rematch" if revanche else "final"}
	if venceu and revanche:  # 11b §5.5: janela REVANCHE VENCIDA + 1 fala curta em rodízio (aprovação do dono); nenhum número de prêmio
		var rc := rematch_dado()
		var falas: Array = rc.win_lines
		fim["win_title"] = _t(str(rc.win_title), "")
		fim["win_count_text"] = gs.preencher(_t(str(rc.count), ""), {"n": int(nova.won)})
		fim["win_line"] = str(falas[posmod(int(antes.won) - 1, falas.size())]) if not falas.is_empty() else ""
		fim["win_text"] = _t(str(fim.win_line), "") if str(fim.win_line) != "" else ""
	elif venceu:
		fim["prize_title"] = _t(str(d.get("prize_title", "final_prize_title")), "")
		fim["prize_line"] = _t(str(d.get("prize_line", "final_prize_line")), "")
		fim["victory_scene"] = true  # 11b: a 1ª vitória vai para a cena Vitória final no lugar da janela de prêmio
	else:
		var f := faltou(res)
		fim["short"] = {"kind": f.kind, "n": f.n, "text": _texto_faltou(f)}
		var sufixo := str(nota.get("id", "")).trim_prefix("adv_john_")
		var modelo := str(d.get("reasons", {}).get("text", "reason_adv_john_{id}"))
		fim["reason"] = {"id": sufixo, "n": int(nota.get("n", 0)), "text": _t(modelo.replace("{id}", sufixo), "")}
		var dicas := gs.lista_ui("tip_opp_adv_john")
		fim["tip"] = str(dicas[semente % dicas.size()]) if not dicas.is_empty() else ""
		if revanche:  # 11b D4: a revanche perdida não tem fala do John (só faltou, motivo e dica)
			fim["defeat_line"] = ""
			fim["defeat_text"] = ""
		else:
			fim["defeat_line"] = fala_da_derrota(int(antes.lost))
			fim["defeat_text"] = _t(str(fim.defeat_line), "")
	if revanche:
		fim["k"] = k
	info["final"] = fim
	return info


# ---------------------------------------------------------------- 11b: revanche ("ele também treina")
## O bloco `final_fight.rematch` validado ({} = sem revanche, com aviso; o jogo é o da 11a).
func rematch_dado() -> Dictionary:
	var d := final_dado()
	if d.is_empty():
		return {}
	var b = d.get("rematch", null)
	if not (b is Dictionary):
		return {}
	for k in ["ratio", "floor"]:
		var v = b.get(k, null)
		if (typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT) or not is_finite(float(v)) or float(v) <= 0.0:
			push_warning("final_fight.rematch.%s inválido: sem revanche." % k)
			return {}
	var r: Dictionary = (b as Dictionary).duplicate(true)
	r["ratio"] = float(b.ratio)
	r["floor"] = maxf(1.0, float(b.floor))
	for k in ["win_title", "preview_trained", "title", "line", "count", "hover"]:
		r[k] = str(b.get(k, ""))
	var wl = b.get("win_lines", [])
	r["win_lines"] = wl if wl is Array else []
	return r


## `k` e o vetor do John da revanche para os atributos `jog` ([F, A, R]) e a arte principal (design §5.2). Puro: sem estado.
## k = max(floor, S_jog / (ratio x S_J)); John = [F, A, R] x art_mult x k. Arte desconhecida = art_mult 1.
func revanche_para(jog: Array, arte: String) -> Dictionary:
	var d := final_dado()
	var rc := rematch_dado()
	if d.is_empty() or rc.is_empty():
		return {}
	var m := float(d.get("art_mult", {}).get(arte, 1.0))
	var sj := (float(d.strength) + float(d.agility) + float(d.endurance)) * m
	var sjog := 0.0
	for x in jog:
		sjog += float(x)
	var k := maxf(float(rc.floor), sjog / (float(rc.ratio) * sj))
	return {"k": k, "john": [float(d.strength) * m * k, float(d.agility) * m * k, float(d.endurance) * m * k]}


## `k` de agora (os atributos crus do lutador e a arte principal). 1 = o John da 1ª luta.
func revanche_fator() -> float:
	var r := revanche_para(gs._luta._atributos_cru(), gs.arte_id)
	return float(r.get("k", 1.0))


## A revanche existe agora: no dojo, lutador != John (Carreira 1), 1ª vitória dada, cena Vitória final já gravada, dados válidos.
func revanche_disponivel() -> bool:
	if rematch_dado().is_empty() or not gs._dojo.no_dojo() or gs.lutador_atual() == "first":
		return false
	return int(_ficha().won) >= 1 and gs.marco(victory_marco())


## Pode abrir a prévia/lutar agora: disponível e a sala livre (nenhuma luta, fim, sucessão, cena, janela, treino fora, ronda, escolha de arte).
func revanche_pode_agora() -> bool:
	return revanche_disponivel() and _livre()


func victory_marco() -> String:
	return str(final_dado().get("victory_milestone", "cena_vitoria_final"))


func revanche_previa() -> Dictionary:
	return _previa(true)


func revanche_lutar(tatica_id: String = "") -> Dictionary:
	return _lutar(tatica_id, true)


## O John na esteirinha do dojo: {spot, hover, clickable} com a revanche disponível; {} senão (a sala mostra o sinal da 10f1).
func john_na_esteirinha() -> Dictionary:
	if not revanche_disponivel():
		return {}
	var rc := rematch_dado()
	return {"spot": str(gs.dojo.sinal.get("spot", "dojo_sign_spot")), "hover": _t(str(rc.hover), ""), "clickable": revanche_pode_agora(),
		"gesture_every_s": (rc.get("gesture_every_s", [8.0, 14.0]) as Array).duplicate()}


# ---------------------------------------------------------------- 11b: cena Vitória final (marco e pendência)
## A 1ª vitória foi dada e a cena ainda não gravou o marco (fechou entre o K.O. e o 1º quadro, ou o save veio assim): a UI toca a cena ao
## abrir o jogo, mesmo fora do dojo, antes de qualquer outra fala.
func vitoria_final_pendente() -> bool:
	if final_dado().is_empty() or int(_ficha().won) < 1:
		return false
	return not gs.marco(victory_marco())


## "ko" | "submission" | "points" a partir do `finish` do resultado da luta (qualquer outro fim por golpe = ko).
func tipo_da_vitoria(res: Dictionary) -> String:
	var f := str(res.get("finish", ""))
	if f == "submission" or f == "points":
		return f
	return "ko"


## O tipo da 1ª vitória guardado na ficha ("ko" se falta, por ser save antigo ou sem vitória).
func tipo_da_primeira_vitoria() -> String:
	var k := str(_ficha_crua().get("win_kind", "ko"))
	return k if k in ["ko", "submission", "points"] else "ko"


## Grava o marco no 1º QUADRO da cena e segura a sala parada até `vitoria_final_terminou()` (trava de 120 s). true se gravou agora.
func marcar_vitoria_final() -> bool:
	if final_dado().is_empty() or int(_ficha().won) < 1:
		return false
	_ativa = true
	_t_ativa = 0.0
	return gs._escola._gravar_marco(victory_marco())


## Fim do bloco (cena + créditos + volta ao dojo, ou pulo): a sala volta a andar.
func vitoria_final_terminou() -> void:
	voltar()


# ---------------------------------------------------------------- 11b: a foto
func _foto_nova() -> Dictionary:
	return {"campaign": gs.numero_carreira(), "name": gs.limpar_nome(gs.nome_lutador()), "look": gs.visual_lutador(), "art": str(gs.arte_id)}


## {campaign, name, look, art, won, hover_text} da foto do discípulo que venceu o John; {} antes da 1ª vitória.
func foto_final() -> Dictionary:
	var f := _ficha()
	var ph = _ficha_crua().get("photo", null)
	if int(f.won) < 1 or not (ph is Dictionary):
		return {}
	var txt := gs.preencher(_t("final_photo_hover", ""), {"disciple_name": str(ph.get("name", "")).to_upper(), "n": int(f.won)})
	return {"campaign": int(ph.get("campaign", f.first_win_campaign)), "name": str(ph.get("name", "")), "look": ph.get("look", null),
		"art": str(ph.get("art", "")), "won": int(f.won), "hover_text": txt}


## A foto pendurada no local atual: {spot [x, y] ([] = ponto ainda sem arte), spot_name, object_text (já preenchido), hover_text}; {} antes
## do marco ou em local sem ponto. Clicar nela abre a janela da foto (VER OS CRÉDITOS).
func foto_final_na_sala() -> Dictionary:
	var cfg = gs.escola_cfg.get("final_photo", {})
	var foto := foto_final()
	if not (cfg is Dictionary) or cfg.is_empty() or foto.is_empty() or not gs.marco(str(cfg.get("requires", victory_marco()))):
		return {}
	var spots = cfg.get("spot_by_location", {})
	if not (spots is Dictionary) or not spots.has(gs.local_id):
		return {}
	var nome := str(spots[gs.local_id])
	return {"spot": gs._casa._cena_dados_pontos().ponto_caminho(nome), "spot_name": nome, "object_text": str(foto.hover_text),
		"hover_text": str(foto.hover_text), "object_key": str(cfg.get("object_text", "final_photo_hover"))}


## `photo` da ficha: campanha = a da 1ª vitória (corrigida, com aviso), nome limpo, visual válido (ou null). {} se não é um dicionário.
func _foto_limpa(v: Variant, cap: int) -> Dictionary:
	if not (v is Dictionary):
		return {}
	var camp := gs._inteiro_valido(v.get("campaign", cap), 1.0e9)
	if camp != cap:
		gs._avisar("Foto da última luta de outra campanha (%d): corrigida para %d." % [camp, cap])
	var look = v.get("look", null)
	var lk = null
	if look is Dictionary:
		lk = gs.disciples.validar_look(look)
	elif look != null:
		lk = gs.disciples.validar_look(look)
	var arte := str(v.get("art", ""))
	if arte != "" and gs.academia.arte(arte).is_empty():
		arte = ""
	return {"campaign": cap, "name": gs.limpar_nome(str(v.get("name", ""))), "look": lk, "art": arte}


## Chamada ao carregar (escola e discípulo já validados): vitória sem `photo` (saves da QA da 11a) = refeita do roster, senão do discípulo
## atual, senão uma foto sem nome (a tela desenha o visual padrão), com aviso.
func completar_foto() -> void:
	var f = gs.permanente.get("final_john", null)
	if not (f is Dictionary) or int(f.get("won", 0)) < 1 or f.get("photo", null) is Dictionary:
		return
	var cap := int(f.get("first_win_campaign", 1))
	for e in gs.escola.get("roster", []):
		if int(e.get("campaign", 0)) == cap:
			var look = e.get("look", null)
			f["photo"] = {"campaign": cap, "name": gs.limpar_nome(str(e.get("name", ""))), "look": gs.disciples.validar_look(look) if look is Dictionary else null,
				"art": str(e.get("art", ""))}
			return
	if gs.numero_carreira() == cap and gs.lutador_atual() == "disciple":
		f["photo"] = _foto_nova()
		return
	f["photo"] = {"campaign": cap, "name": "", "look": null, "art": ""}
	gs._avisar("Vitória sobre o John sem a foto e sem o discípulo: foto sem nome.")


# ---------------------------------------------------------------- 11b: créditos
func credits_dado() -> Dictionary:
	var b = final_dado().get("credits", null)
	if not (b is Dictionary):
		return {}
	for k in ["intro_s", "page_s", "person_s", "tool_s", "end_s"]:
		var v = b.get(k, null)
		if (typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT) or not is_finite(float(v)) or float(v) < 0.0:
			push_warning("final_fight.credits.%s inválido: sem créditos." % k)
			return {}
	return (b as Dictionary).duplicate(true)


## Paginação das fotos (design §6.3): {generations, page_size, pages, seconds} para `n` gerações. n < 1 conta como 1.
func creditos_para(n: int) -> Dictionary:
	var c := credits_dado()
	if c.is_empty():
		return {}
	n = maxi(1, n)
	var maximo := maxi(1, int(c.get("max_pages", 6)))
	var tam := int(c.get("page_size", 6)) if n <= int(c.get("grow_from", 36)) else int(ceil(float(n) / float(maximo)))
	var pags := int(ceil(float(n) / float(tam)))
	var seg := float(c.intro_s) + float(c.page_s) * pags + float(c.person_s) * (c.get("people", []) as Array).size() + float(c.tool_s) + float(c.end_s)
	return {"generations": n, "page_size": tam, "pages": pags, "seconds": snappedf(seg, 0.01)}


## As gerações reais do save, em ordem: o John (Carreira 1), cada entrada do `school.roster`, e por último quem está lutando agora (se ainda
## não entrou no roster) e/ou o discípulo da foto. Cada uma: {campaign, name, look, art, kind, beat_john}.
func _geracoes() -> Array:
	var foto := foto_final()
	var camp_vitoria := int(foto.get("campaign", -1)) if not foto.is_empty() else -1
	var lista: Array = []
	var vistas := {}
	var roster: Array = gs.escola.get("roster", [])
	var tem_john := false
	for e in roster:
		if str(e.get("kind", "")) == "first":
			tem_john = true
	if not tem_john:
		lista.append({"campaign": int(gs.escola.get("first_fighter_campaign", 1)), "name": str(gs.dialogos.cast.get("first", {}).get("name", "John Bullet")),
			"look": null, "art": "", "kind": "first", "beat_john": false})
		vistas[int(gs.escola.get("first_fighter_campaign", 1))] = true
	for e in roster:
		var c := int(e.get("campaign", 0))
		vistas[c] = true
		lista.append({"campaign": c, "name": str(e.get("name", "")), "look": e.get("look", null), "art": str(e.get("art", "")),
			"kind": str(e.get("kind", "disciple")), "beat_john": c == camp_vitoria})
	if gs.lutador_atual() == "disciple" and not vistas.has(gs.numero_carreira()):
		var atual := gs.numero_carreira() == camp_vitoria
		lista.append({"campaign": gs.numero_carreira(), "name": foto.name if atual else gs.nome_lutador(), "look": foto.look if atual else gs.visual_lutador(),
			"art": foto.art if atual else str(gs.arte_id), "kind": "disciple", "beat_john": atual})
		vistas[gs.numero_carreira()] = true
	if camp_vitoria > 0 and not vistas.has(camp_vitoria):
		lista.append({"campaign": camp_vitoria, "name": foto.name, "look": foto.look, "art": foto.art, "kind": "disciple", "beat_john": true})
	return lista


## Os créditos (design §6): {generations [...], page_size, pages, blocks [...], seconds, school_text, title}. {} sem a vitória ou sem os dados.
## Blocos: intro, page (entries), person (name, role), tool, end (text = ATÉ ONDE CHEGAMOS, thanks).
func creditos() -> Dictionary:
	var c := credits_dado()
	if c.is_empty() or int(_ficha().won) < 1:
		return {}
	var ger := _geracoes()
	var pag := creditos_para(ger.size())
	var blocos: Array = [{"kind": "intro", "seconds": float(c.intro_s)}]
	for i in int(pag.pages):
		blocos.append({"kind": "page", "index": i, "seconds": float(c.page_s),
			"entries": ger.slice(i * int(pag.page_size), mini((i + 1) * int(pag.page_size), ger.size()))})
	for pe in c.get("people", []):
		blocos.append({"kind": "person", "seconds": float(c.person_s), "name": _t(str(pe.get("name", "")), ""), "role": _t(str(pe.get("role", "")), "")})
	blocos.append({"kind": "tool", "seconds": float(c.tool_s), "text": _t(str(c.get("tool", "")), "")})
	blocos.append({"kind": "end", "seconds": float(c.end_s), "text": _t(str(c.get("end", "")), ""), "thanks": _t(str(c.get("thanks", "")), "")})
	var chave_escola := str(c.get("school", "credits_school")) if ger.size() != 1 else str(c.get("school_one", "credits_school_one"))
	return {"generations": ger, "page_size": int(pag.page_size), "pages": int(pag.pages), "blocks": blocos, "seconds": float(pag.seconds),
		"school_text": gs.preencher(_t(chave_escola, ""), {"school_name": gs.dialogos.school_name.to_upper(), "n": ger.size()}), "title": _t(str(c.get("end", "")), "")}


# ---------------------------------------------------------------- save
## permanent.final_john {won, lost, first_win_campaign (-1 = nunca)}: só entra com algo dentro. Vitória sem o dojo alcançado = descartada.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	if not p.has("final_john"):
		return
	var f = p.final_john
	if not (f is Dictionary):
		gs._avisar("Ficha da última luta inválida: removida.")
		return
	var won := gs._inteiro_valido(f.get("won", 0), 1.0e9)
	var lost := gs._inteiro_valido(f.get("lost", 0), 1.0e9)
	var cap_bruto = f.get("first_win_campaign", -1)
	var cap := -1
	if (typeof(cap_bruto) == TYPE_INT or typeof(cap_bruto) == TYPE_FLOAT) and is_finite(float(cap_bruto)) and float(cap_bruto) >= 1.0:
		cap = mini(int(cap_bruto), int(1.0e9))
	if won + lost <= 0:
		return
	if won >= 1 and not bool(r.get("dojo_reached", false)):
		gs._avisar("Última luta vencida sem o dojo alcançado na linhagem: descartada.")
		return
	if won >= 1 and cap < 1:
		cap = 1
	var ficha := {"won": won, "lost": lost, "first_win_campaign": cap if won >= 1 else -1}
	if won >= 1 and str(f.get("win_kind", "")) in ["ko", "submission", "points"]:  # 11b: campo opcional (save v13)
		ficha["win_kind"] = str(f.win_kind)
	if f.has("photo"):  # 11b: a foto do discípulo que venceu (só com vitória; sem foto, `completar_foto` refaz depois)
		if won < 1:
			gs._avisar("Foto da última luta sem vitória: descartada.")
		else:
			var foto := _foto_limpa(f.photo, cap)
			if foto.is_empty():
				gs._avisar("Foto da última luta inválida: será refeita.")
			else:
				ficha["photo"] = foto
	r["final_john"] = ficha
