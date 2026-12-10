extends RefCounted
## Estados do ui_audit.gd: Fase 10b (o chefe CORNÉLIO, 2 fases na mesma luta). A prévia (antes e depois de ver o coelho: "2 FASES", o número único,
## "FASE 2: ???" e "FASE 1 · FASE 2", a vida que continua), a fase 1 (lençol de entrada, Magno dourado e o coelho na cadeira), a VIRADA (o Magno sugado pela
## cartola, a lona subindo, a Lua Torta acendendo), a carta da fase 2, a fase 2 (arena sem lona, barra do vulto na vida que sobrou, JÁ VI! e a carta no 1º
## golpe), o fim (a lua de verdade volta; a derrota na fase 1 e na 2), O LENÇOL do vulto, os prêmios, a prateleira (lugar 2), o álbum e o menu com a Lua Torta.
## As lutas são as do motor real: a semente é escolhida para dar o desfecho pedido (vence tudo / cai na fase 1 / cai na fase 2). Usa o auditor `au`.

const NOMES := [
	"f10b_previa_antes", "f10b_previa_depois",
	"f10b_fase1_entrada", "f10b_fase1_lencol", "f10b_fase1_luta",
	"f10b_virada_sugado", "f10b_virada_lona", "f10b_virada_lua", "f10b_virada_curta",
	"f10b_fase2_carta", "f10b_fase2_luta", "f10b_fase2_ja_vi", "f10b_fase2_carta_plano_b",
	"f10b_fim_vitoria_lua", "f10b_fim_vitoria_bravo", "f10b_fim_derrota_f2", "f10b_fim_derrota_f1",
	"f10b_lencol_vulto", "f10b_lencol_pontos",
	"f10b_premio_vitoria", "f10b_premio_vitoria_raro", "f10b_premio_derrota_f1", "f10b_premio_derrota_f2",
	"f10b_esc_degrau3", "f10b_esc_trofeu", "f10b_esc_trofeu_raro", "f10b_album_w3", "f10b_album_w3_rara",
	"f10b_menu_lua_torta",
]
const W1 := "night_w1"
const W2 := "night_w2"
const W3 := "night_w3"
const SOMA_BASE := 46.5e12  # o Cornélio: 17,7T + 13T + 15,8T (o tamanho do vulto vem em múltiplos dele)

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer(lista: Array) -> bool:
	for n in lista:
		if au._quer(n):
			return true
	return false


func _f() -> Object:
	return au._f10a


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _ficha(venceu: int, perdeu: int, camp: int, desafio: bool, pistas: int = 0, viu: bool = false) -> Dictionary:
	var f := {"won": venceu, "lost": perdeu, "first_win_campaign": camp, "challenge": desafio, "clues": pistas}
	if viu:
		f["phase2_seen"] = true
	return f


## O vulto com `m` vezes o tamanho do Cornélio (35% força, 30% agilidade, 35% resistência).
func _vulto(m: float) -> Dictionary:
	var soma := SOMA_BASE * m
	return {"strength": 0.35 * soma, "agility": 0.3 * soma, "endurance": 0.35 * soma}


## Templo com a chave aberta até o 3º degrau (w1 e w2 vencidos); `w3` = a ficha do chefe, se houver.
func _montar(w3: Dictionary = {}, local: String = "temple") -> void:
	var mundo := {W1: _ficha(1, 0, 14, true), W2: _ficha(1, 0, 15, true)}
	if not w3.is_empty():
		mundo[W3] = w3
	_f()._montar(local, mundo)


func _fim() -> void:
	_f()._fim()


## Acha uma semente (do sorteio da noite) que dê o desfecho pedido para estes atributos e a deixa pronta: `briga_lutar` vai sortear exatamente ela.
## quer: "win" (vence as 2 fases) | "p1" (cai na fase 1) | "p2" (cai na fase 2).
func _semente_para(atributos: Dictionary, quer: String, plano_b: bool = false) -> bool:
	au.gs.atributos = atributos.duplicate()
	var jog: Array = au.gs._luta._atributos_cru()
	var tat := str(au.gs.lutas.taticas[0].id)
	for k in range(1, 600):
		au.gs._rng_ronda.seed = k
		var s := int(au.gs._rng_ronda.randi())
		var r: Dictionary = au.gs._mundo.chefe_fases(jog, tat, s, false)
		var fim := int(r.phase_end)
		var ok: bool = (quer == "win" and bool(r.win)) or (quer == "p1" and not bool(r.win) and fim == 1) or (quer == "p2" and not bool(r.win) and fim == 2)
		if ok and (not plano_b or bool(r.get("plan_b_2", false))):
			au.gs._rng_ronda.seed = k
			return true
	return false


func _ate_a_previa(nome: String) -> Node:
	await _f()._ate_a_previa(W3, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação do Cornélio acaba na prévia")
	return jp


## Da prévia à arena com o desfecho pedido. Devolve a tela (a luta já começou).
func _lutar(nome: String, atributos: Dictionary, quer: String, plano_b: bool = false) -> Node:
	var jp = await _ate_a_previa(nome)
	var achou := _semente_para(atributos, quer, plano_b)
	au._exigir(achou, nome, "há semente para o desfecho '%s'" % quer)
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and int(info.get("phases", 1)) == 2, nome, "LUTAR devolve a luta do chefe de 2 fases")
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	var tl = _fluxo().tela
	tl.iniciar(info)
	return tl


func _ate(cond: Callable, max_s: float = 40.0) -> bool:
	return await _f()._esperar_ate(cond, max_s)


func _rodar_fase10b() -> void:
	if not _alguma():
		return
	await _previas()
	await _luta_completa()
	await _fins()
	await _lencol()
	await _premios()
	await _telas()
	_fim()


# ---------------------------------------------------------------------------------------------
# Prévia
# ---------------------------------------------------------------------------------------------

func _previas() -> void:
	for q in [["f10b_previa_antes", {}], ["f10b_previa_depois", _ficha(0, 1, 0, false, 1, true)]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		au.gs.atributos = _vulto(1.08)
		au._exigir(_f()._capuz(), q[0], "o capuz fica clicável")
		var jp = await _ate_a_previa(q[0])
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			var d: Dictionary = jp._dados
			au._exigir(int(d.get("phases", 1)) == 2 and str(d.get("two_phases_line", "")) != "", q[0], "a prévia diz 2 FASES")
			au._exigir(bool(d.get("phase2_seen", false)) == (q[0] == "f10b_previa_depois"), q[0], "phase2_seen = %s" % str(d.get("phase2_seen")))
			au._exigir(jp._linha_fases != null, q[0], "a linha das fases está na janela")
			if jp._linha_fases != null:
				var t: String = jp._linha_fases.text
				if q[0] == "f10b_previa_antes":
					au._exigir(t.begins_with("FASE 2: ???"), q[0], "antes de ver o coelho: FASE 2: ??? ('%s')" % t)
				else:
					au._exigir(t.begins_with("FASE 1:") and t.contains("FASE 2:") and not t.contains("???"), q[0], "depois: FASE 1 · FASE 2 ('%s')" % t)
			au._exigir(str(d.get("carry_line", "")) != "", q[0], "a linha da vida que continua aparece")
			au._exigir(not str(d.get("night", "")).is_empty() and Rect2(0, 0, 640, 360).encloses(jp.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()


# ---------------------------------------------------------------------------------------------
# A luta inteira: fase 1, virada, carta, fase 2
# ---------------------------------------------------------------------------------------------

func _luta_completa() -> void:
	if _quer(["f10b_fase1_entrada", "f10b_fase1_lencol", "f10b_fase1_luta", "f10b_virada_sugado", "f10b_virada_lona", "f10b_virada_lua",
			"f10b_fase2_carta", "f10b_fase2_luta", "f10b_fase2_ja_vi"]):
		_montar()
		au._exigir(_f()._capuz(), "f10b_fase1_entrada", "o capuz fica clicável")
		var tl = await _lutar("f10b_fase1_entrada", _vulto(1.08), "win")
		await au._esperar(0.3)
		au._exigir(tl._mundo_noite and tl._mn != null and tl._mn.chefe and tl._mn.fase == 1, "f10b_fase1_entrada", "a luta é a do chefe, fase 1")
		au._exigir(str(tl._opp_id) == "night_w3_p1", "f10b_fase1_entrada", "o adversário da fase 1 é o Magno dourado (%s)" % tl._opp_id)
		au._exigir(tl._pre == "mundo", "f10b_fase1_entrada", "a entrada começa (pre %s)" % tl._pre)
		au._exigir(tl._mn._coelho != null and tl._mn._coelho.visible, "f10b_fase1_entrada", "o coelho está sentado na cadeira")
		au._exigir(tl._banner.visible and tl._banner.text.begins_with("O MAGNO VEIO"), "f10b_fase1_entrada", "o letreiro da entrada: %s" % tl._banner.text)
		await au._ver("f10b_fase1_entrada")
		var l1: bool = await _ate(func() -> bool: return tl._mn._lencol != null and tl._mn._lencol.visible and tl._mn._lencol.frame == 1, 8.0)
		au._exigir(l1, "f10b_fase1_lencol", "o lençol do Magno cobre o ringue na entrada")
		await au._ver("f10b_fase1_lencol")
		await _ate(func() -> bool: return tl._pre == "", 8.0)
		au._exigir(tl._pre == "", "f10b_fase1_luta", "a entrada acaba e a fase 1 começa")
		await au._esperar(1.2)
		au._exigir(tl._barras[1].pct > 0.0 and str(tl._l[1].spr.nome_sprite).begins_with("night_w3_p1_"), "f10b_fase1_luta", "o Magno luta (%s)" % tl._l[1].spr.nome_sprite)
		await au._ver("f10b_fase1_luta")
		# a virada
		var v: bool = await _ate(func() -> bool: return tl._mn._modo == "virada", 40.0)
		au._exigir(v, "f10b_virada_sugado", "o Magno cai e a virada começa")
		au._exigir(v and tl._pre == "mundo", "f10b_virada_sugado", "o relógio da luta fica parado na virada")
		if v:
			await _ate(func() -> bool: return tl._pre_t >= tl._mn._q_dur * 0.18, 6.0)
			au._exigir(tl._mn._ov_t != null and str(tl._mn._ov_t.nome_sprite) == "night_w3_transform", "f10b_virada_sugado", "a folha do momento está em cena")
			await au._ver("f10b_virada_sugado")
			await _ate(func() -> bool: return tl._pre_t >= tl._mn._q_dur * 0.46, 6.0)
			au._exigir(tl._mn._lona != null and tl._mn._lona.frame >= 2, "f10b_virada_lona", "a lona está subindo (quadro %s)" % (str(tl._mn._lona.frame) if tl._mn._lona != null else "?"))
			await au._ver("f10b_virada_lona")
			await _ate(func() -> bool: return tl._pre_t >= tl._mn._q_dur * 0.9, 6.0)
			au._exigir(tl._mn._lua != null and tl._mn._lua.frame == 3, "f10b_virada_lua", "a Lua Torta está acesa")
			au._exigir(tl._banner.visible, "f10b_virada_lua", "o letreiro da virada está na tela")
			await au._ver("f10b_virada_lua")
		# a carta
		var c: bool = await _ate(func() -> bool: return tl._mn._modo == "carta" and tl._mn._etapa >= 1, 12.0)
		au._exigir(c, "f10b_fase2_carta", "a carta da fase 2 aparece")
		au._exigir(tl._mn.fase == 2 and str(tl._opp_id) == "night_w3", "f10b_fase2_carta", "agora o adversário é o Cornélio (%s)" % tl._opp_id)
		au._exigir(tl._arena_pre == "arena_noite_mundial" and tl._mn._camadas == "arena_noite_mundial_f2", "f10b_fase2_carta", "a arena é a da fase 2 (sem lona)")
		au._exigir(tl._pre == "mundo", "f10b_fase2_carta", "a carta acontece com o relógio parado")
		await au._esperar(0.2)
		await au._ver("f10b_fase2_carta")
		# a fase 2
		await _ate(func() -> bool: return tl._pre == "", 6.0)
		await au._esperar(0.5)
		var v0 := float(tl.luta.get("life_start_2", 1.0))
		au._exigir(absf(float(tl._barras[0].pct) - v0) < 0.05 or float(tl._barras[0].pct) <= v0, "f10b_fase2_luta", "a barra do vulto começa na vida que sobrou (%.2f, barra %.2f)" % [v0, tl._barras[0].pct])
		au._exigir(v0 < 1.0, "f10b_fase2_luta", "o Magno tirou vida do vulto (%.2f)" % v0)
		au._exigir(tl._clock >= -0.75, "f10b_fase2_luta", "o relógio da fase 2 anda")
		await au._ver("f10b_fase2_luta")
		var j: bool = await _ate(func() -> bool: return tl._mn._carta_ate > 0.0, 20.0)
		au._exigir(j, "f10b_fase2_ja_vi", "o 1º golpe do vulto mostra a carta e o JÁ VI!")
		await au._esperar(0.2)
		await au._ver("f10b_fase2_ja_vi")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 60.0)
		await au._esperar(0.5)
		_fim()
	if au._quer("f10b_virada_curta"):
		_montar(_ficha(1, 0, 16, false, 0, true))
		au._exigir(_f()._capuz(), "f10b_virada_curta", "o capuz fica clicável")
		var t2 = await _lutar("f10b_virada_curta", _vulto(1.08), "win")
		var v2: bool = await _ate(func() -> bool: return t2._mn._modo == "virada", 40.0)
		au._exigir(v2 and absf(t2._mn._q_dur - 2.0) < 0.01, "f10b_virada_curta", "depois da 1ª vitória a virada dura 2,0 s (%.1f)" % t2._mn._q_dur)
		if v2:
			await _ate(func() -> bool: return t2._pre_t >= 1.0, 3.0)
			await au._ver("f10b_virada_curta")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 60.0)
		_fim()
	if au._quer("f10b_fase2_carta_plano_b"):
		_montar()
		au.gs.segunda_arte = "muay_thai"  # o plano B: a 2ª arte do vulto escapa da leitura do coelho
		au.gs._academia._atualizar_passiva()
		au._exigir(_f()._capuz(), "f10b_fase2_carta_plano_b", "o capuz fica clicável")
		var ok_b := true
		if ok_b:
			var t3 = await _lutar("f10b_fase2_carta_plano_b", _vulto(1.08), "win", true)
			var c3: bool = await _ate(func() -> bool: return t3._mn._modo == "carta" and t3._mn._etapa >= 1, 60.0)
			au._exigir(c3, "f10b_fase2_carta_plano_b", "a carta da fase 2 aparece")
			if c3:
				await au._esperar(0.3)
				await au._ver("f10b_fase2_carta_plano_b")
			await _ate(func() -> bool: return t3.finalizada or _fluxo().janela != null, 60.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O fim: a lua de verdade volta; as duas derrotas
# ---------------------------------------------------------------------------------------------

func _fins() -> void:
	if _quer(["f10b_fim_vitoria_lua", "f10b_fim_vitoria_bravo"]):
		_montar()
		au._exigir(_f()._capuz(), "f10b_fim_vitoria_lua", "o capuz fica clicável")
		var tl = await _lutar("f10b_fim_vitoria_lua", _vulto(1.08), "win")
		var f: bool = await _ate(func() -> bool: return tl._mn._modo == "final" and tl._mn._final_tipo == "vitoria" and tl._pre_t >= 1.5, 90.0)
		au._exigir(f, "f10b_fim_vitoria_lua", "o fim da vitória começa")
		if f:
			au._exigir(tl._mn._lua_real != null and tl._mn._lua_real.visible, "f10b_fim_vitoria_lua", "a lua de verdade sobe da cartola")
			await au._ver("f10b_fim_vitoria_lua")
			await _ate(func() -> bool: return tl._pre_t >= 3.0, 6.0)
			au._exigir(tl._mn._lua_ceu != null and tl._mn._lua_ceu.frame == 1, "f10b_fim_vitoria_bravo", "a lua de verdade voltou ao céu")
			au._exigir(tl._banner_sub.visible and tl._banner_sub.text == "bravo.", "f10b_fim_vitoria_bravo", "a carta diz bravo. ('%s')" % tl._banner_sub.text)
			await au._ver("f10b_fim_vitoria_bravo")
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if au._quer("f10b_fim_derrota_f2"):
		_montar()
		au._exigir(_f()._capuz(), "f10b_fim_derrota_f2", "o capuz fica clicável")
		var t2 = await _lutar("f10b_fim_derrota_f2", _vulto(1.08), "p2")
		var f2: bool = await _ate(func() -> bool: return t2._mn._modo == "final" and t2._mn._final_tipo == "derrota" and t2._pre_t >= 0.8, 90.0)
		au._exigir(f2, "f10b_fim_derrota_f2", "o fim da derrota na fase 2 começa")
		if f2:
			await au._ver("f10b_fim_derrota_f2")
		await _ate(func() -> bool: return t2.finalizada or _fluxo().janela != null, 30.0)
		_fim()
	if au._quer("f10b_fim_derrota_f1"):
		_montar()
		au._exigir(_f()._capuz(), "f10b_fim_derrota_f1", "o capuz fica clicável")
		var t3 = await _lutar("f10b_fim_derrota_f1", _vulto(0.55), "p1")
		var f3: bool = await _ate(func() -> bool: return t3._mn._modo == "final" and t3._mn._final_tipo == "nao_ainda" and t3._pre_t >= 1.8, 90.0)
		au._exigir(f3, "f10b_fim_derrota_f1", "o coelho se levanta e mostra 'ainda não.'")
		if f3:
			au._exigir(t3._dados_f2.is_empty(), "f10b_fim_derrota_f1", "não há fase 2 quando cai na fase 1")
			await au._ver("f10b_fim_derrota_f1")
		await _ate(func() -> bool: return t3.finalizada or _fluxo().janela != null, 30.0)
		_fim()


# ---------------------------------------------------------------------------------------------
# O LENÇOL do vulto (golpe da noite) numa vitória da briga da cidade (chefe vencido)
# ---------------------------------------------------------------------------------------------

func _lencol() -> void:
	for nome in ["f10b_lencol_vulto", "f10b_lencol_pontos"]:
		if au._quer(nome):
			await _lencol_um(nome, nome == "f10b_lencol_pontos")


func _lencol_um(nome: String, pontos: bool) -> void:
	_f()._montar("temple", {W1: _ficha(0, 0, 0, false), W3: _ficha(1, 0, 16, false, 0, true)})
	au._exigir(_f()._capuz(), nome, "o capuz fica clicável")
	var mutar := Callable()
	if pontos:  # a luta vira vitória por pontos (o gongo): sem K.O. nos eventos
		mutar = func(info: Dictionary) -> void:
			info.result["ko"] = false
			info.result["finish"] = "points"
			for e in info.events:
				e["ko"] = false
	var tl = await _f()._lutar(W1, nome, {"strength": 1.0e15, "agility": 1.0e15, "endurance": 1.0e15}, mutar)
	au._exigir(tl._lc != null and tl._lc.liberado(), nome, "O LENÇOL está liberado (o Cornélio já foi vencido)")
	if pontos:
		var ok2: bool = await _ate(func() -> bool: return tl._outro != 0 or tl._clock > 5.0, 25.0)
		var oculto: bool = await _ate(func() -> bool: return not tl._l[0].spr.visible, 90.0)
		au._exigir(oculto, nome, "no gongo a capa cobre o vulto (ele some por baixo)")
		var volta: bool = await _ate(func() -> bool: return tl._l[0].spr.visible and str(tl._l[0].estado) == "victory", 10.0)
		au._exigir(volta, nome, "ele reaparece no corner dele comemorando")
		await au._ver(nome)
		await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 40.0)
		_fim()
		return
	var marcado := false
	for e in tl.luta.events:
		if bool(e.get("lencol", false)):
			marcado = true
	au._exigir(marcado, nome, "o golpe final do vulto é O LENÇOL")
	var ok: bool = await _ate(func() -> bool: return not tl._l[0].spr.visible or tl._clock > 6.0, 25.0)
	au._exigir(ok and not tl._l[0].spr.visible, nome, "a capa cobre o vulto (ele some por baixo)")
	await au._ver(nome)
	await _ate(func() -> bool: return tl.finalizada or _fluxo().janela != null, 40.0)
	_fim()


# ---------------------------------------------------------------------------------------------
# Prêmios (a luta real; o prêmio é o que o GameState devolveu)
# ---------------------------------------------------------------------------------------------

func _premio(nome: String, w3: Dictionary, atributos: Dictionary, quer: String) -> void:
	_montar(w3)
	au._exigir(_f()._capuz(), nome, "o capuz fica clicável")
	var jp = await _ate_a_previa(nome)
	au._exigir(_semente_para(atributos, quer), nome, "há semente para o desfecho '%s'" % quer)
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	_fluxo()._abrir_premio_briga(info.get("night_prize", {}))
	await au._esperar(0.9)
	var j = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaPremioBriga"), nome, "a janela do prêmio abre")
	if j != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), nome, "a janela do prêmio cabe na tela (%s)" % str(j.painel.get_global_rect()))
	await au._ver(nome)
	_fim()


func _premios() -> void:
	if au._quer("f10b_premio_vitoria"):
		await _premio("f10b_premio_vitoria", {}, _vulto(1.08), "win")
	if au._quer("f10b_premio_vitoria_raro"):
		await _premio("f10b_premio_vitoria_raro", {}, _vulto(1.6), "win")
	if au._quer("f10b_premio_derrota_f1"):
		await _premio("f10b_premio_derrota_f1", {}, _vulto(0.55), "p1")
	if au._quer("f10b_premio_derrota_f2"):
		await _premio("f10b_premio_derrota_f2", _ficha(0, 1, 0, false, 1, true), _vulto(1.08), "p2")


# ---------------------------------------------------------------------------------------------
# Esconderijo (prateleira), álbum e menu
# ---------------------------------------------------------------------------------------------

func _telas() -> void:
	for q in [["f10b_esc_degrau3", {}, false], ["f10b_esc_trofeu", _ficha(1, 0, 16, false, 0, true), true], ["f10b_esc_trofeu_raro", _ficha(1, 0, 16, true, 0, true), true]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		if not bool(q[2]):
			au._exigir(_f()._capuz(), q[0], "o capuz fica clicável")
		var j = null
		if bool(q[2]):
			j = await _f()._esconderijo_direto(q[0])
		else:
			j = await _f()._esconderijo(q[0])
		if j != null:
			j._ir_pagina("mundo")
			await au._esperar(0.4)
		au._exigir(j != null and (bool(q[2]) or j._aba == "mundo"), q[0], "o Esconderijo abre na chave mundial")
		if bool(q[2]) and j != null:
			var tem := false
			for t in j._trofeus():
				if str(t.get("id", "")) == "cartola_lua" and str(t.get("state", "empty")) != "empty":
					tem = (str(t.state) == "rare") == (q[0] == "f10b_esc_trofeu_raro")
			au._exigir(tem, q[0], "a cartola da Lua Torta está na prateleira (lugar 2)")
		_f()._conferir_janela(j, q[0])
		await au._ver(q[0])
		_fim()
	for q in [["f10b_album_w3", _ficha(1, 0, 16, false, 0, true)], ["f10b_album_w3_rara", _ficha(1, 0, 16, true, 0, true)]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1])
		var j = await _f()._esconderijo_direto(q[0])
		if j != null:
			j.album_pedido.emit()
			await au._esperar(0.6)
		var a = _fluxo().janela
		au._exigir(a != null and au._eh(a, "JanelaAlbum"), q[0], "o ÁLBUM abre")
		if a != null and au._eh(a, "JanelaAlbum"):
			a._ir(3)
			await au._esperar(0.4)
			_f()._conferir_janela(a, q[0])
			await au._ver(q[0])
			a.fechar_pedido.emit()
			await au._esperar(0.3)
		_fim()
	if au._quer("f10b_menu_lua_torta"):
		_montar(_ficha(1, 0, 16, false, 0, true))
		var ids: Array = au.gs.parede_menu()
		au._exigir(ids.has("lua_torta"), "f10b_menu_lua_torta", "o menu entende o requisito da Lua Torta (%s)" % str(ids))
		var m = await au._menu._menu(true, ids)
		au._exigir(m != null, "f10b_menu_lua_torta", "o menu abre com a parede do save")
		await au._ver("f10b_menu_lua_torta")
		_fim()
