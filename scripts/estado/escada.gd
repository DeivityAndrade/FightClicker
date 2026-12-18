extends RefCounted
## Fase 12a: a ESCADA DE PAPEL no dojo (docs/fases/fase12a-design.md), o RECORDE DA ESCOLA, o Legado do recorde e o nó repetível
## "Costume da casa" (doj_habit). Dados só em data/escada.json (arquivo ausente/ruim = jogo da 11b). O andar é montado por fórmulas de
## inteiros (sem `rng`): o mesmo andar dá o mesmo adversário em toda campanha. A luta é a de sempre (`motor_para`), fora de `gs.luta`,
## do `indice_escada` e dos dias. Perder não custa nada e não grava nada. Trabalha nas variáveis do GameState (`gs`).

const CAMINHO := "res://data/escada.json"
const CAMINHO_CORES := "res://data/escada_cores.json"
const _TETO := 1000000000
const _TRAVA_S := 120.0  # a tela esqueceu de chamar `escada_voltar()`: devolve a sala sozinho

var gs: EstadoJogo  # o GameState (autoload)
var caminho := CAMINHO  # os testes podem trocar
var _cores: Dictionary = {}
var _cores_lidas := false
var _carregado := false
var _cfg: Dictionary = {}  # data/escada.json validado ({} = sem escada)
var _m: Array = [0.0]  # cache de m(n): _m[n]
var _ativa := false  # a tela da luta está aberta (a sala não anda)
var _t_ativa := 0.0


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- dados
## O escada.json validado; {} se ausente ou inválido (com aviso). Campo ruim = tudo descartado.
func dado() -> Dictionary:
	if _carregado:
		return _cfg
	_carregado = true
	_cfg = {}
	if not FileAccess.file_exists(caminho):
		return _cfg
	var j = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not (j is Dictionary):
		push_warning("escada.json inválido: sem escada.")
		return _cfg
	var d: Dictionary = j
	for k in ["unlock", "reference", "curve", "profiles", "bodies", "tints", "traits", "names", "marked", "record_legacy", "repeat_node"]:
		if not d.has(k):
			push_warning("escada.json sem `%s`: sem escada." % k)
			return _cfg
	for t in d.traits:
		if _passiva_do_traco(str(t)).is_empty():
			push_warning("escada.json: traço %s não existe em nenhum adversário: sem escada." % str(t))
			return _cfg
	for c in d.marked.cycle:
		if gs.lutas.adversario(str(c.id)).is_empty():
			push_warning("escada.json: chefe %s não existe: sem escada." % str(c.id))
			return _cfg
	var ant := 0
	for b in d.curve.bands:
		if int(b[0]) < ant:
			push_warning("escada.json: `bands` fora de ordem: sem escada.")
			return _cfg
		ant = int(b[0])
	_cfg = d
	return _cfg


func existe() -> bool:
	return not dado().is_empty()


func _t(chave: String, padrao: String = "") -> String:
	return gs.texto_ui(chave, padrao)


## A passiva de um traço = a do 1º adversário que a tem, só com `id`, `guard` e `locks` (nunca `study`, `read` nem roteiro).
func _passiva_do_traco(id: String) -> Dictionary:
	for a in gs.lutas.adversarios:
		var pv = a.get("passive", {})
		if pv is Dictionary and str(pv.get("id", "")) == id:
			if pv.has("bear") or pv.has("read") or not (pv.has("guard") or pv.has("locks")):
				return {}
			var r := {"id": id}
			if pv.has("guard"):
				r["guard"] = (pv.guard as Dictionary).duplicate(true)
			if pv.has("locks"):
				r["locks"] = (pv.locks as Dictionary).duplicate(true)
			return r
	return {}


# ---------------------------------------------------------------- a montagem do andar (pura)
func _g(j: int) -> float:
	var r := 1.0
	for b in dado().curve.bands:
		if j >= int(b[0]):
			r = float(b[1])
	return r


## m(n): a força do andar em "Johns" (andar 1 = first_floor_mult; depois x g(j)).
func forca_do_andar(n: int) -> float:
	n = maxi(1, n)
	while _m.size() <= n:
		var j := _m.size()
		_m.append(float(dado().curve.first_floor_mult) if j == 1 else float(_m[j - 1]) * _g(j))
	return float(_m[n])


func e_marcado(n: int) -> bool:
	return n >= 1 and n % int(dado().marked.every) == 0


func legado_do_andar(n: int) -> int:
	var r: Dictionary = dado().record_legacy
	var v := int(r.per_floor) + int(r.per_floor_n) * n
	return v * int(r.marked_mult) if e_marcado(n) else v


func _mult_arte(arte: String) -> float:
	return float(dado().reference.art_mult.get(arte, 1.0))


## O andar `n` para a arte principal `arte`: {floor, marked, mult, record_legacy, vector [F, A, R], passive (dict), passive_id,
## e mais: marcado = boss (id) + boss_name; comum = body, profile, tint, trait, first, nick (chaves), epithet (chave ou ""), name (texto)}.
func escada_andar(n: int, arte: String = "") -> Dictionary:
	var d := dado()
	if d.is_empty() or n < 1:
		return {}
	var ref: Array = d.reference.vector
	var soma_ref := float(ref[0]) + float(ref[1]) + float(ref[2])
	var m := forca_do_andar(n)
	var am := _mult_arte(arte)
	var r := {"floor": n, "marked": e_marcado(n), "record_legacy": legado_do_andar(n)}
	if e_marcado(n):
		var ciclo: Array = d.marked.cycle
		var c: Dictionary = ciclo[(n / int(d.marked.every) - 1) % ciclo.size()]
		var opp: Dictionary = gs.lutas.adversario(str(c.id))
		var s := float(opp.strength) + float(opp.agility) + float(opp.endurance)
		var k := soma_ref * m * float(c.mult) * am / s
		var pv = opp.get("passive", {})
		var pas: Dictionary = {}
		if pv is Dictionary and not pv.is_empty():
			pas = (pv as Dictionary).duplicate(true)
			pas.erase("study")  # na escada ninguém estuda a escola
		r["boss"] = str(c.id)
		r["boss_name"] = str(opp.get("name", ""))
		r["mult"] = m * float(c.mult)
		r["vector"] = [float(opp.strength) * k, float(opp.agility) * k, float(opp.endurance) * k]
		r["passive"] = pas
		r["passive_id"] = str(pas.get("id", ""))
		return r
	var corpos: Array = d.bodies
	var corpo: Dictionary = corpos[(n * int(d.body_step) + n / 10 * int(d.body_block_add)) % corpos.size()]
	var perfil: Array = d.profiles[str(corpo.profile)]
	var b := (n - 1) / 10
	var i := (n - 1) % 10
	var tb: Dictionary = d.trait_block
	var inicio := (b * int(tb.start_mul) + int(tb.start_add)) % 9
	var passos: Array = tb.steps
	var passo := int(passos[(b * int(tb.step_mul) + int(tb.step_add)) % passos.size()])
	var traco := str(d.traits[(inicio + i * passo) % d.traits.size()])
	var tints: Array = d.tints
	var nm: Dictionary = d.names
	var rr := n % (nm.first as Array).size()
	var q := n / (nm.first as Array).size()
	var primeiro := str(nm.first[(rr * int(nm.first_step)) % (nm.first as Array).size()])
	var apelido := str(nm.nick[(rr * int(nm.nick_step) + q) % (nm.nick as Array).size()])
	var epiteto := ""
	if n >= int(nm.epithet_from):
		epiteto = str(nm.epithets[(n / 10) % (nm.epithets as Array).size()])
	r["body"] = str(corpo.id)
	r["profile"] = str(corpo.profile)
	r["tint"] = str(tints[(n * int(d.tint_step) + int(d.tint_add)) % tints.size()])
	r["tint_effective"] = tint_efetivo(str(corpo.id), str(r.tint))
	r["trait"] = traco
	r["first"] = primeiro
	r["nick"] = apelido
	r["epithet"] = epiteto
	r["mult"] = m
	r["vector"] = [float(ref[0]) * float(perfil[0]) * m * am, float(ref[1]) * float(perfil[1]) * m * am, float(ref[2]) * float(perfil[2]) * m * am]
	r["passive"] = _passiva_do_traco(traco)
	r["passive_id"] = traco
	r["name"] = nome_do_andar(primeiro, apelido, epiteto)
	return r


## A paleta que vale de fato para o corpo (data/escada_cores.json: evita a paleta quase igual à roupa original). Só visual.
func tint_efetivo(corpo: String, tint: String) -> String:
	if not _cores_lidas:
		_cores_lidas = true
		var j = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO_CORES)) if FileAccess.file_exists(CAMINHO_CORES) else null
		_cores = j if j is Dictionary else {}
	var b: Dictionary = _cores.get("bodies", {}).get(corpo, {})
	if str(b.get("same_as", "")) != "" and str(b.get("same_as", "")) == tint:
		return str(b.get("instead", tint))
	return tint


## Nome na tela (design §3.3): 1º nome + apelido (+ ", epíteto"); passando de 16 letras, só o apelido.
func nome_do_andar(primeiro: String, apelido: String, epiteto: String) -> String:
	var p := _t(primeiro, "")
	var a := _t(apelido, "")
	var nome := gs.preencher(_t("endless_name_full", "{first} {nick}"), {"first": p, "nick": a})
	if nome.length() > 16:
		nome = a
	if epiteto != "":
		nome = gs.preencher(_t("endless_name_epithet", "{name}, {epithet}"), {"name": nome, "epithet": _t(epiteto, "")})
	return nome


## O adversário do andar `n` no formato do jogo (o do motor): {id, name, profile, style, strength, agility, endurance, passive, ...}.
func adversario(n: int, arte: String = "") -> Dictionary:
	var a := escada_andar(n, arte)
	if a.is_empty():
		return {}
	var v: Array = a.vector
	var o: Dictionary
	if a.marked:
		o = (gs.lutas.adversario(str(a.boss)) as Dictionary).duplicate(true)
		o["name"] = str(a.boss_name)
		o["tint"] = ""
		o["tint_effective"] = ""
		o["body"] = str(a.boss)
	else:
		var corpo: Dictionary = gs.lutas.adversario(str(a.body))
		o = {"id": str(a.body), "name": str(a.name), "profile": str(corpo.get("profile", "EQUILIBRADO")), "style": str(corpo.get("style", "boxing")),
			"tint": str(a.tint), "tint_effective": str(a.tint_effective), "body": str(a.body)}
	o["strength"] = v[0]
	o["agility"] = v[1]
	o["endurance"] = v[2]
	o["passive"] = (a.passive as Dictionary).duplicate(true)
	o["belt"] = false
	o["prize_money"] = 0.0
	o["prize_fame"] = 0
	o["floor"] = n
	o["marked"] = bool(a.marked)
	o["endless"] = true
	o["signature_pose"] = false  # a escada não usa as poses de assinatura dos corpos (padlock, shake_head...)
	return o


func _array(n: int) -> Array:
	return gs._luta._array_adversario(adversario(n, gs.arte_id))


# ---------------------------------------------------------------- acesso
func _liberada() -> bool:
	return existe() and gs.marco(str(dado().unlock.milestone))


func _livre() -> bool:
	return not _ativa and not gs._ultima.ativa() and gs.luta.is_empty() and gs.fim.is_empty() and gs.sucessao == "none" \
		and gs.cena_sala == "" and not gs.modal_aberto and gs.treino_fora == "" and gs.ronda_ativa == "" and not gs.escolha_arte_pendente()


## A escada existe agora (design §2.1): no dojo, depois da vitória sobre o John, dados válidos e nenhuma janela/luta aberta.
func escada_disponivel() -> bool:
	return _liberada() and gs._dojo.no_dojo() and _livre()


## A escada pode ser aberta (ignora a tela da luta e janelas): botão visível.
func escada_visivel() -> bool:
	return _liberada() and gs._dojo.no_dojo()


# ---------------------------------------------------------------- sala parada durante a tela
func ativa() -> bool:
	return _ativa


func escada_voltar() -> void:
	_ativa = false
	_t_ativa = 0.0


func tick(delta: float) -> void:
	if not _ativa:
		return
	_t_ativa += delta
	if _t_ativa >= _TRAVA_S:
		escada_voltar()


func zerar() -> void:
	_ativa = false
	_t_ativa = 0.0
	gs.endless_floor = 0
	gs.endless_legacy = 0


# ---------------------------------------------------------------- recorde da escola
func _ficha() -> Dictionary:
	var e = gs.permanente.get("endless", {})
	if not (e is Dictionary):
		return {"record": 0, "record_campaign": -1, "record_art": "", "record_name": "", "record_look": {}, "marks": []}
	return {"record": int(e.get("record", 0)), "record_campaign": int(e.get("record_campaign", -1)), "record_art": str(e.get("record_art", "")),
		"record_name": str(e.get("record_name", "")), "record_look": e.get("record_look", {}), "marks": (e.get("marks", []) as Array).duplicate()}


func recorde() -> int:
	return int(_ficha().record)


## Os marcos do recorde que valem até `r` (design §4): a lista fixa e depois de `then_every` em `then_every`.
func marcos_ate(r: int) -> Array:
	var d := dado()
	var m: Array = []
	if d.is_empty():
		return m
	var rm: Dictionary = d.get("record_marks", {})
	var lista: Array = rm.get("list", [])
	for x in lista:
		if int(x) <= r:
			m.append(int(x))
	var passo := int(rm.get("then_every", 0))
	if passo > 0 and not lista.is_empty():
		var x := int(lista[lista.size() - 1]) + passo
		while x <= r:
			m.append(x)
			x += passo
	return m


## Resumo para a prévia e o mural: {floor (vencido nesta campanha), next_floor, record, record_campaign, record_art, record_name,
## record_look, next_marked_in (0 = o próximo já é marcado), legacy_next (Legado se vencer e for recorde, senão 0), legacy_campaign (no pote)}.
func escada_info() -> Dictionary:
	var f := _ficha()
	var prox := gs.endless_floor + 1
	var cada := int(dado().marked.every) if existe() else 10
	return {"floor": gs.endless_floor, "next_floor": prox, "record": f.record, "record_campaign": f.record_campaign, "record_art": f.record_art,
		"record_name": f.record_name, "record_look": f.record_look, "next_marked_in": (cada - prox % cada) % cada,
		"legacy_next": legado_do_andar(prox) if existe() and prox > int(f.record) else 0, "legacy_campaign": gs.endless_legacy,
		"marked_next": existe() and e_marcado(prox), "available": escada_disponivel()}


## Legado do recorde já no pote da campanha (entra em `legado_em_jogo()`).
func legado() -> int:
	return gs.endless_legacy


# ---------------------------------------------------------------- prévia
## A prévia do PRÓXIMO andar: o formato de sempre (3 táticas, 200 sementes) + `endless` {floor, marked, record, next_marked_in, legacy_line,
## record_line, climb_fast}. {} se não pode abrir agora.
func escada_previa() -> Dictionary:
	if not escada_disponivel():
		return {}
	var n := gs.endless_floor + 1
	var opp := adversario(n, gs.arte_id)
	var jog: Array = gs._luta._atributos_cru()
	var adv: Array = gs._luta._array_adversario(opp)
	var riscos := {}
	var passivas := {}
	var plano_b := {}
	var com_passiva: bool = not gs.motor.passiva.is_empty()
	var melhor := ""
	var mc := -1.0
	for t in gs.lutas.taticas:
		var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)
		var det: Dictionary = mt.chance_detalhada(jog, adv, str(t.id), int(dado().fight.get("preview_samples", 0)))
		riscos[t.id] = {"label": mt.rotulo(det.chance), "chance": det.chance, "percent": gs._textos._porcentagem(det.chance)}
		if com_passiva:
			passivas[t.id] = gs._textos.passiva_da_previa(mt.estado_passiva(jog, adv, t.id), det, t.id, mt)
		if gs.segunda_arte != "":
			plano_b[t.id] = mt == gs.motor_b
		if float(det.chance) > mc:
			mc = float(det.chance)
			melhor = str(t.id)
	var tatica := str(gs.tatica) if riscos.has(gs.tatica) else str(gs.lutas.tatica_padrao)
	var r := {"endless": true, "floor": n, "marked": bool(opp.marked), "title": gs.preencher(_t("endless_floor_title", "ANDAR {n}"), {"n": n}),
		"opponent": {"id": str(opp.id), "name": str(opp.name), "profile": str(opp.profile), "tint": str(opp.tint), "tint_effective": str(opp.tint_effective), "body": str(opp.body), "signature_pose": false, "strength": opp.strength,
			"agility": opp.agility, "endurance": opp.endurance},
		"you": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]},
		"tactic": tatica, "risks": riscos, "risk": str(riscos[tatica].label), "best_tactic": melhor, "best_chance": mc,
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
	r.merge(gs._liga.chaves_previa(opp))
	r.merge(gs._linhagem.chaves_previa(adv, plano_b, tatica))
	for k in ["coach_line", "coach_fala", "james_line", "james_fala", "legend_sign"]:  # as falas e a placa do Bento não valem na escada
		r.erase(k)
	var info := escada_info()
	var rec := int(info.record)
	var sobe: bool = n <= rec and mc >= float(dado().climb_fast.min_chance) and bool(dado().climb_fast.get("enabled", true))
	r["endless_info"] = {"floor": n, "marked": bool(opp.marked), "record": rec, "next_marked_in": info.next_marked_in,
		"record_line": gs.preencher(_t("endless_record_line", "RECORDE DA ESCOLA: ANDAR {r}"), {"r": rec}) if rec > 0 else _t("endless_record_none", ""),
		"next_marked_line": gs.preencher(_t("endless_marked_now", "ANDAR MARCADO: {name}"), {"name": str(opp.name)}) if bool(opp.marked) \
			else gs.preencher(_t("endless_next_marked", "PRÓXIMO MARCADO EM {k}"), {"k": int(info.next_marked_in)}),
		"legacy": info.legacy_next, "legacy_line": gs.preencher(_t("endless_legacy_line", "+{n} DE LEGADO NO POTE"), {"n": int(info.legacy_next)}) if int(info.legacy_next) > 0 else "",
		"climb_fast": sobe, "climb_fast_text": _t("endless_climb_fast", "SUBIR DIRETO") if sobe else ""}
	return r


# ---------------------------------------------------------------- lutar
## Luta o próximo andar (tática "" = a escolhida). Vitória: andar + 1 e, se for recorde, recorde novo + Legado no pote, tudo numa gravação só.
## Derrota: nada muda (nem grava). Devolve a info da tela (formato do `luta_atual()`) + `endless` {floor, win, new_record, legacy_gain,
## record_before, record, next_floor, name, marked, short_intro} e, na derrota, `faltou` e `reason`. {} se não pode.
func escada_lutar(tatica_id: String = "") -> Dictionary:
	if not escada_disponivel():
		return {}
	var tat := tatica_id if tatica_id != "" else str(gs.tatica)
	if gs.lutas.tatica(tat).is_empty():
		return {}
	var n := gs.endless_floor + 1
	var opp := adversario(n, gs.arte_id)
	var adv: Array = gs._luta._array_adversario(opp)
	var jog: Array = gs._luta._atributos_cru()
	var semente := int(gs.rng.randi())
	var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
	var res := mu.lutar(jog, adv, tat, semente, true)
	var venceu := bool(res.win)
	var rec_antes := recorde()
	var novo := false
	var ganho := 0
	if venceu:
		var v := registrar_vitoria(n)
		novo = bool(v.new_record)
		ganho = int(v.legacy_gain)
		gs.salvar()
	_ativa = true
	_t_ativa = 0.0
	var salvo: Dictionary = gs._luta._resultado_salvo(res)
	var luta_d := {"opponent": str(opp.id), "tactic": tat, "seed": semente, "player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}
	var info: Dictionary = gs._luta._montar_info_luta(opp, res, salvo, luta_d, mu)
	info["arena"] = str(dado().get("fight", {}).get("arena", "arena_dojo"))
	info["opp_passive"] = gs._liga.info_luta(opp, str(mu.passiva.get("type", "")))
	var fim := {"floor": n, "win": venceu, "new_record": novo, "legacy_gain": ganho, "record_before": rec_antes, "record": recorde(),
		"next_floor": gs.endless_floor + 1, "name": str(opp.name), "marked": bool(opp.marked), "short_intro": bool(dado().marked.get("short_intro", true)),
		"title": gs.preencher(_t("endless_win_title" if venceu else "endless_defeat_title", ""), {"n": n})}
	if not venceu:
		var nota := mu.nota_adversario(res, adv)
		fim["faltou"] = gs._ultima.faltou(res)
		fim["reason"] = gs._liga.textos_nota(nota, semente)
	info["endless"] = fim
	return info


## Vitória no andar n (sem salvar): o andar da campanha vira n; só andar ACIMA do recorde da escola paga Legado (no pote) e vira recorde.
## {new_record, legacy_gain}. Abaixo ou igual ao recorde: 0.
func registrar_vitoria(n: int) -> Dictionary:
	gs.endless_floor = mini(n, _TETO)
	if n <= recorde():
		return {"new_record": false, "legacy_gain": 0}
	var ganho := legado_do_andar(n)
	gs.endless_legacy = mini(gs.endless_legacy + ganho, _TETO)
	_gravar_recorde(n)
	return {"new_record": true, "legacy_gain": ganho}


func _gravar_recorde(n: int) -> void:
	var e := _ficha()
	e["record"] = n
	e["record_campaign"] = gs.numero_carreira()
	e["record_art"] = str(gs.arte_id)
	e["record_name"] = gs.limpar_nome(gs.nome_lutador())
	e["record_look"] = gs.visual_lutador()
	e["marks"] = marcos_ate(n)
	gs.permanente["endless"] = e


## SUBIR DIRETO (E1): resolve em sequência os andares até o recorde da escola, cada um com a melhor tática e chance >= `min_chance`
## (a luta é a de verdade, 1 semente por luta). Para na 1ª derrota, no 1º andar abaixo do mínimo ou no recorde. Grava 1 vez.
## {climbed, floor, stop ("record" | "hard" | "lost" | ""), steps [{floor, win, tactic, chance}]}; {} se não pode.
func escada_subir_direto() -> Dictionary:
	if not escada_disponivel():
		return {}
	var cd: Dictionary = dado().climb_fast
	var rec := recorde()
	if not bool(cd.get("enabled", true)) or gs.endless_floor + 1 > rec:
		return {}
	var passos: Array = []
	var parou := ""
	var subiu := 0
	var jog: Array = gs._luta._atributos_cru()
	while true:
		var n := gs.endless_floor + 1
		if n > rec:
			parou = "record"
			break
		var adv := _array(n)
		var melhor := ""
		var mc := -1.0
		for t in gs.lutas.taticas:
			var mt: Luta = gs._linhagem.motor_para(adv, str(t.id), jog)
			var p := mt.chance(jog, adv, str(t.id))
			if p > mc:
				mc = p
				melhor = str(t.id)
		if mc < float(cd.min_chance):
			parou = "hard"
			break
		var semente := int(gs.rng.randi())
		var mu: Luta = gs._linhagem.motor_para(adv, melhor, jog)
		var res := mu.lutar(jog, adv, melhor, semente, false)
		var ok := bool(res.win)
		passos.append({"floor": n, "win": ok, "tactic": melhor, "chance": mc})
		if not ok:
			parou = "lost"
			break
		gs.endless_floor = n
		subiu += 1
	if subiu > 0:
		gs.salvar()
	return {"climbed": subiu, "floor": gs.endless_floor, "stop": parou, "steps": passos}


# ---------------------------------------------------------------- nó repetível: Costume da casa
func _no() -> Dictionary:
	return dado().get("repeat_node", {})


func habito_nivel() -> int:
	var s = gs.permanente.get("skill_levels", {})
	return int(s.get("doj_habit", 0)) if s is Dictionary else 0


## O nó existe (marco da vitória sobre o John).
func habito_aberto() -> bool:
	return _liberada()


## Fator do treino: (1 + value)^nível (mult), 1 sem nível.
func habito_mult(nivel: int = -1) -> float:
	if not existe():
		return 1.0
	var v := float(_no().effect.value)
	return pow(1.0 + v, float(habito_nivel() if nivel < 0 else nivel))


## O que o nível rende em %: floor(100 x (mult - 1)).
func habito_pct(nivel: int = -1) -> int:
	return int(floor(100.0 * (habito_mult(nivel) - 1.0) + 1.0e-9))


## Custo do PRÓXIMO nível, dado o nível que já se tem.
func habito_custo(nivel: int = -1) -> int:
	if not existe():
		return 0
	var n := _no()
	var l := habito_nivel() if nivel < 0 else nivel
	var c: float = ceil(float(n.cost_base) * pow(float(n.cost_growth), float(l)) / 1000.0 - 1.0e-9) * 1000.0
	return int(minf(float(n.cost_cap), c))


func habito_pode_comprar() -> bool:
	return habito_aberto() and gs._arvore.pode_abrir_arvore() and gs._arvore.legado_disponivel() >= habito_custo()


## Compra 1 nível: desconta o Legado guardado, grava (1 save) e vale na hora.
func comprar_habito() -> bool:
	if not habito_pode_comprar():
		return false
	gs.permanente["legacy_total"] = maxi(0, int(gs.permanente.legacy_total) - habito_custo())
	var s: Dictionary = (gs.permanente.get("skill_levels", {}) as Dictionary).duplicate() if gs.permanente.get("skill_levels", {}) is Dictionary else {}
	s["doj_habit"] = habito_nivel() + 1
	gs.permanente["skill_levels"] = s
	gs.permanente["tree_last_node"] = str(_no().id)
	if not gs.fim.is_empty():
		gs.fim["legacy_total"] = int(gs.permanente.legacy_total)
	gs.salvar()
	gs.arvore_mudou.emit()
	gs.permanente_mudou.emit()
	return true


## O nó para o mapa da árvore (mesmas chaves de `arvore_mapa()` + `repeatable`, `level`, `cost`, `next_level_text`); {} antes do fim.
func no_do_mapa() -> Dictionary:
	if not habito_aberto():
		return {}
	var n := _no()
	var nivel := habito_nivel()
	var custo := habito_custo()
	var fx := gs.preencher(_t(str(n.effect_text), "TREINO +{n}%"), {"n": habito_pct()})
	return {"id": str(n.id), "region": str(n.region), "kind": "small", "pos": (n.pos as Array).duplicate(), "root": false, "lock": str(n.lock),
		"neighbors": (n.neighbors as Array).duplicate(), "cost": custo, "name": _t(str(n.name), ""), "description": _t(str(n.desc), ""),
		"effect_text": fx, "icon": "skill_doj_habit", "effect_type": "habit_training", "effect_value": float(n.effect.value),
		"state": "visible", "repeatable": true, "level": nivel, "level_text": gs.preencher(_t("doj_habit_level", "COSTUME DA CASA {n}"), {"n": nivel}),
		"buy_text": gs.preencher(_t("doj_habit_buy", "COMPRAR NÍVEL {n}"), {"n": nivel + 1}),
		"next_effect_text": gs.preencher(_t(str(n.effect_text), "TREINO +{n}%"), {"n": habito_pct(nivel + 1)}),
		"can_buy": habito_pode_comprar(), "affordable": gs._arvore.legado_disponivel() >= custo, "region_name": str(gs.lutas.regiao(str(n.region)).get("name", "")),
		"missing": maxi(0, custo - gs._arvore.legado_disponivel()), "active": nivel > 0, "next_campaign": false, "buy_now": true, "buy_tag": "", "buy_line": ""}


# ---------------------------------------------------------------- save
## permanent.endless: forma (a regra do marco vem depois, em `validar_depois`, porque a escola ainda não foi lida). Só entra com recorde > 0.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var e = p.get("endless", null)
	if e != null:
		if not (e is Dictionary):
			gs._avisar("Recorde da escada inválido: removido.")
		else:
			var rec := gs._inteiro_valido(e.get("record", 0), 1.0e9)
			if rec >= 1:
				var look = e.get("record_look", {})
				var marcas: Array = []
				var mb = e.get("marks", [])
				if mb is Array:
					for x in mb:
						if (typeof(x) == TYPE_INT or typeof(x) == TYPE_FLOAT) and is_finite(float(x)) and int(x) in marcos_ate(rec) and not (int(x) in marcas):
							marcas.append(int(x))
				marcas.sort()
				r["endless"] = {"record": rec, "record_campaign": maxi(1, gs._inteiro_valido(e.get("record_campaign", 1), 1.0e9)),
					"record_art": str(e.get("record_art", "")), "record_name": gs.limpar_nome(str(e.get("record_name", ""))),
					"record_look": gs.disciples.validar_look(look) if look is Dictionary else {}, "marks": marcas}
	var s = p.get("skill_levels", null)
	if s != null:
		var nivel := gs._inteiro_valido(s.get("doj_habit", 0), 1.0e6) if s is Dictionary else 0
		if nivel > 0:
			r["skill_levels"] = {"doj_habit": nivel}


## career.endless_floor / endless_legacy (inteiros >= 0; as regras do marco e do dojo vêm em `validar_depois`).
func ler_carreira(c: Dictionary) -> void:
	gs.endless_floor = gs._inteiro_valido(c.get("endless_floor", 0), 1.0e9)
	gs.endless_legacy = gs._inteiro_valido(c.get("endless_legacy", 0), 1.0e9)


## Depois da escola lida (marcos): sem o marco ou fora do dojo o andar e o pote da escada somem; recorde sem marco é descartado.
func validar_depois() -> void:
	var tem := _liberada()
	if not tem:
		if gs.permanente.has("endless"):
			gs._avisar("Recorde da escada sem a vitória sobre o John: descartado.")
			gs.permanente.erase("endless")
		if habito_nivel() > 0:
			gs._avisar("Costume da casa sem a vitória sobre o John: mantido.")
		if gs.endless_floor != 0 or gs.endless_legacy != 0:
			gs._avisar("Andar da escada sem a vitória sobre o John: zerado.")
		gs.endless_floor = 0
		gs.endless_legacy = 0
	elif not gs._dojo.no_dojo():
		gs.endless_floor = 0
		gs.endless_legacy = 0
	if tem and gs.endless_floor > recorde():
		gs.endless_floor = recorde()  # o andar da campanha nunca passa do recorde da escola


## Campos opcionais da carreira (só > 0).
func para_save() -> Dictionary:
	var r := {}
	if gs.endless_floor > 0:
		r["endless_floor"] = gs.endless_floor
	if gs.endless_legacy > 0:
		r["endless_legacy"] = gs.endless_legacy
	return r
