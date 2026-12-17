extends RefCounted
## Fase 11a: a ÚLTIMA LUTA no dojo (docs/fases/fase11a-design.md). O John Bullet mais velho luta com o roteiro do urso (10d1) da `final_fight` de
## data/dojo.json: os dois toques são o aviso fixo (`stand_s`), o gancho é a patada. Fora da escada e da campanha: não usa `gs.luta`, nem
## `indice_escada`, nem dias de preparo. Perder não custa nada (só `permanent.final_john.lost`); vencer não paga nada (só `won`).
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
func adversario() -> Dictionary:
	var d := final_dado()
	if d.is_empty():
		return {}
	var m := _mult_da_arte()
	return {"id": str(d.id), "name": _t(str(d.get("name", "")), ""), "strength": float(d.strength) * m, "agility": float(d.agility) * m,
		"endurance": float(d.endurance) * m, "passive": (d.passive as Dictionary).duplicate(true), "style": str(d.get("style", "john_old")),
		"profile": str(d.get("profile", "FORTE")), "belt": false, "prize_money": 0.0, "prize_fame": 0, "bear_screen": {}}


func _array() -> Array:
	var o := adversario()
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
	if not pode_agora():
		return {}
	var d := final_dado()
	var jog: Array = gs._luta._atributos_cru()
	var adv := _array()
	var opp := adversario()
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
	return r


# ---------------------------------------------------------------- a luta
## Luta a última luta na tática dada ("" = a escolhida). Grava tudo numa gravação só (a ficha) e devolve a info da tela (formato do
## `luta_atual()`) com o bloco `john` (roteiro: eventos, toques, janela) e `final` (fim, faltou, motivo, fala, prêmio). {} se não pode.
func lutar(tatica_id: String = "") -> Dictionary:
	if not pode_agora():
		return {}
	var tat := tatica_id if tatica_id != "" else str(gs.tatica)
	if gs.lutas.tatica(tat).is_empty():
		return {}
	var d := final_dado()
	var jog: Array = gs._luta._atributos_cru()
	var adv := _array()
	var opp := adversario()
	var semente := int(gs.rng.randi())
	var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)  # sem travas: sempre o principal (o plano B nunca abre)
	var res := mu.lutar(jog, adv, tat, semente, true)
	var venceu := bool(res.win)
	var primeira_vez := not revelado()
	var antes := _ficha()
	# ---- gravação única: só a ficha (e o marco do Reencontro, se ainda não foi gravado pela cena)
	var nova := antes.duplicate()
	if venceu:
		nova["won"] = mini(int(antes.won) + 1, _TETO)
		if int(antes.won) == 0:
			nova["first_win_campaign"] = gs.numero_carreira()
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
		"won": int(nova.won), "lost": int(nova.lost)}
	if venceu:
		fim["prize_title"] = _t(str(d.get("prize_title", "final_prize_title")), "")
		fim["prize_line"] = _t(str(d.get("prize_line", "final_prize_line")), "")
	else:
		var f := faltou(res)
		fim["short"] = {"kind": f.kind, "n": f.n, "text": _texto_faltou(f)}
		var sufixo := str(nota.get("id", "")).trim_prefix("adv_john_")
		var modelo := str(d.get("reasons", {}).get("text", "reason_adv_john_{id}"))
		fim["reason"] = {"id": sufixo, "n": int(nota.get("n", 0)), "text": _t(modelo.replace("{id}", sufixo), "")}
		var dicas := gs.lista_ui("tip_opp_adv_john")
		fim["tip"] = str(dicas[semente % dicas.size()]) if not dicas.is_empty() else ""
		fim["defeat_line"] = fala_da_derrota(int(antes.lost))
		fim["defeat_text"] = _t(str(fim.defeat_line), "")
	info["final"] = fim
	return info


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
	r["final_john"] = {"won": won, "lost": lost, "first_win_campaign": cap if won >= 1 else -1}
