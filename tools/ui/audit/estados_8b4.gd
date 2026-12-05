extends RefCounted
## Estados do ui_audit.gd: Fase 8b4 (o campeão do Ringue da Lua, O AÇOUGUEIRO). Degrau 3 da chave (silhueta O HOMEM DA VISEIRA, retrato + fita
## CAMPEÃO, chave fechada, recorte do James), prateleira (gancho normal e corrente rara no mesmo lugar), prévia (com a CÂMARA FRIA e VOLTE MAIS
## FORTE), a ficha, a entrada (letreiro e balão), o MOMENTO da virada do round 1 (escuro, luz só nele, ele mais perto, pulo), o capuz de viseira
## (luta, aproximação, retrato), o prêmio (normal e raro), o marco no menu, a linha CAPUZ da personalização e o balão do Osmar 7.
## Usa o auditor `au` e os ajudantes do `estados_8b3.gd` (`au._f8b3`). O relógio do GameState fica pausado: a lógica anda por `tick()`.

const NOMES := [
	"r4_chave_silhueta", "r4_chave_campeao", "r4_chave_fechada", "r4_chave_james",
	"r4_prateleira_gancho", "r4_prateleira_corrente", "r4_ficha_campeao",
	"r4_previa_campeao", "r4_previa_volte",
	"r4_entrada_letreiro", "r4_entrada_balao", "r4_momento_escuro", "r4_momento_luz", "r4_momento_perto", "r4_momento_pulo", "r4_luta_viseira",
	"r4_aproximacao_viseira", "r4_premio_campeao", "r4_premio_raro", "r4_menu_marco", "r4_personalizacao_capuz", "r4_osmar_7", "r4_ko_campeao",
]
const LOBO := "opp_ringue_lobo"
const VAMPIRO := "opp_ringue_vampiro"
const CAMP := "opp_ringue_campeao"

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


func _b() -> Object:
	return au._f8b3


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _fim() -> void:
	_cv().teste_ganhou = -1
	_cv().teste_ligado = -1
	_cv().esquecer()
	_dv().limpar()
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


func _lenda() -> int:
	return int(au.gs.ronda_cfg.niveis[5])


func _ficha(venceu: int, camp: int, desafio: bool) -> Dictionary:
	return {"won": venceu, "lost": 0, "first_win_campaign": camp, "challenge": desafio}


func _montar(ringue: Dictionary) -> void:
	_b()._montar(_lenda(), true, true, ringue)


## Lobo e Vampiro vencidos (o campeão é o degrau atual).
func _dois() -> Dictionary:
	return {LOBO: _ficha(1, 9, true), VAMPIRO: _ficha(1, 10, true)}


func _tres(desafio: bool) -> Dictionary:
	var r := _dois()
	r[CAMP] = _ficha(1, 16, desafio)
	return r


func _rodar_fase8b4() -> void:
	if not _alguma():
		return
	_cv().teste_ganhou = -1
	_cv().teste_ligado = -1
	await _esconderijos()
	await _previas()
	await _noite()
	await _premios()
	await _menu_e_personalizacao()
	await _osmar()
	_fim()


# ---------------------------------------------------------------------------------------------
# Esconderijo
# ---------------------------------------------------------------------------------------------

func _esconderijos() -> void:
	var casos := [
		["r4_chave_silhueta", _dois(), "ringue", 3],
		["r4_chave_campeao", _tres(false), "ringue", 4],
		["r4_chave_fechada", _tres(true), "ringue", 4],
		["r4_prateleira_gancho", _tres(false), "beco", 4],
		["r4_prateleira_corrente", _tres(true), "beco", 4],
	]
	for c in casos:
		if not au._quer(c[0]):
			continue
		_montar(c[1])
		var j = await _b()._esconderijo_ringue(c[0], c[2])
		var e: Dictionary = au.gs.esconderijo()
		au._exigir(au.gs.ringue_degrau() == int(c[3]), c[0], "degrau da chave %d (esperado %d)" % [au.gs.ringue_degrau(), int(c[3])])
		match c[0]:
			"r4_chave_silhueta":
				var achou := false
				for k in e.board:
					if str(k.get("night", "")) == "ringue" and str(k.get("fighter", "")) == CAMP:
						achou = true
						au._exigir(str(k.get("name", "")) != "???" and not bool(k.get("hidden", false)), c[0], "o cartão do campeão já é o anônimo (%s)" % str(k.get("name", "")))
				au._exigir(achou, c[0], "o quadro tem o cartão do campeão (degrau 3)")
			"r4_chave_campeao":
				au._exigir(bool(e.ringue.get("key", [{}, {}, {}])[2].get("state", "") == "won"), c[0], "o degrau 3 está vencido")
			"r4_chave_fechada":
				au._exigir(bool(e.ringue.get("closed", false)), c[0], "a chave está fechada (os 3 vencidos e os 3 desafios)")
			"r4_prateleira_gancho", "r4_prateleira_corrente":
				var estado := "rare" if c[0] == "r4_prateleira_corrente" else "normal"
				var t1: Dictionary = e.trophies[1]
				au._exigir(str(t1.get("state", "")) == estado, c[0], "o lugar 1 da prateleira está '%s' (%s)" % [estado, str(t1.get("state", ""))])
				au._exigir(str(e.trophies[0].get("state", "")) != "empty", c[0], "o capacete do Apagão continua no lugar 0")
		au._exigir(j != null, c[0], "o Esconderijo abre")
		await au._ver(c[0])
		_fim()
	if au._quer("r4_chave_james"):
		_montar(_tres(true))
		au.gs.permanente["black_cat"]["james_ringue_said"] = true
		var jj = await _b()._esconderijo_ringue("r4_chave_james")
		var rc: Dictionary = au.gs.esconderijo().ringue.get("james_clipping", {})
		au._exigir(not rc.is_empty(), "r4_chave_james", "o recorte do James está no Dossiê (%s)" % str(rc))
		au._exigir(jj != null, "r4_chave_james", "o Esconderijo abre")
		await au._ver("r4_chave_james")
		_fim()
	if au._quer("r4_ficha_campeao"):
		_montar(_tres(true))
		var jf = await _b()._esconderijo_ringue("r4_ficha_campeao")
		if jf != null:
			jf.ficha_pedida.emit(CAMP)
			await au._esperar(0.5)
			au._exigir(_fluxo().janela != null and au._eh(_fluxo().janela, "JanelaFicha"), "r4_ficha_campeao", "LER abre a ficha do campeão")
			await au._ver("r4_ficha_campeao")
		_fim()


# ---------------------------------------------------------------------------------------------
# Prévia
# ---------------------------------------------------------------------------------------------

func _previas() -> void:
	for q in [["r4_previa_campeao", {"strength": 2.4e9, "agility": 2.1e9, "endurance": 2.5e9}], ["r4_previa_volte", {"strength": 1.0, "agility": 1.0, "endurance": 1.0}]]:
		if not au._quer(q[0]):
			continue
		_montar(_dois())
		au.gs.atributos = (q[1] as Dictionary).duplicate()
		await _b()._ate_a_previa(CAMP, q[0])
		var jp = _fluxo().janela
		au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), q[0], "a prévia do campeão abre")
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			au._exigir(str(jp._dados.get("fighter", "")) == CAMP, q[0], "a prévia é a do campeão")
			au._exigir(Rect2(0, 0, 640, 360).encloses(jp.painel.get_global_rect()), q[0], "a janela cabe na tela")
			au._exigir(str(jp._dados.get("opp_passive_id", "")) == "adv_acougueiro", q[0], "a prévia traz a passiva CÂMARA FRIA (%s)" % str(jp._dados.get("opp_passive_id", "")))
			if q[0] == "r4_previa_volte":
				au._exigir(jp._desafio.text == au.gs.texto_ui("ringue_ch_come_back", "VOLTE MAIS FORTE").to_upper(), q[0], "desafio 0%% = VOLTE MAIS FORTE ('%s')" % jp._desafio.text)
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		_fim()


# ---------------------------------------------------------------------------------------------
# A noite: entrada, momento, capuz
# ---------------------------------------------------------------------------------------------

## Vai até a luta contra o campeão (jogador quase do tamanho dele: a luta passa de 5,33 s) e devolve a tela de luta com a entrada começando.
func _lutar(nome: String, atributos: Dictionary, dark_s: float = 0.0) -> Node:
	await _b()._ate_a_previa(CAMP, nome)
	var jp = _fluxo().janela
	au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), nome, "a aproximação do campeão acaba na prévia")
	au.gs.atributos = atributos.duplicate()
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and str(info.get("night", "")) == "ringue", nome, "LUTAR devolve a luta do Ringue")
	au._exigir(not (info.get("blackout", {}) as Dictionary).is_empty(), nome, "a luta traz o momento (blackout) no info: %s" % str(info.get("blackout", {})))
	if dark_s > 0.0 and info.get("blackout", {}) is Dictionary and not (info.blackout as Dictionary).is_empty():
		info.blackout["dark_s"] = dark_s  # só para a captura: quadros mais longos (o verificador tira a foto no quadro certo)
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	var tl = _fluxo().tela
	_fluxo().ronda.visible = false
	tl.iniciar(info)
	await au._esperar(0.3)
	return tl


const FORCA := {"strength": 2.77e9, "agility": 1.54e9, "endurance": 3.39e9}


func _noite() -> void:
	if au._quer("r4_aproximacao_viseira"):
		_montar(_dois())
		_cv().teste_ganhou = 1
		_cv().teste_ligado = 1
		_cv().esquecer()
		_dv().limpar()
		_cv().teste_ligado = 1
		await _b()._entrar(CAMP, "r4_aproximacao_viseira")
		await au._esperar(1.2)
		au._exigir(_fluxo().ronda != null and _fluxo().ronda.visible, "r4_aproximacao_viseira", "a tela da aproximação está aberta")
		await au._ver("r4_aproximacao_viseira")
		_fim()
	if _quer(["r4_entrada_letreiro", "r4_entrada_balao", "r4_momento_escuro", "r4_momento_luz", "r4_momento_perto", "r4_luta_viseira"]):
		_montar(_dois())
		_cv().teste_ganhou = 1
		_cv().teste_ligado = 1
		_dv().limpar()
		var tl = await _lutar("r4_entrada_letreiro", FORCA, 3.0)
		au._exigir(tl._pre == "ringue" and tl._rg_fase == "humano", "r4_entrada_letreiro", "a entrada do campeão começa (pre %s, fase %s)" % [tl._pre, tl._rg_fase])
		au._exigir(tl._e_momento(), "r4_entrada_letreiro", "a tela sabe que é o campeão com o momento")
		au._exigir(tl._rg_ov != null and not (tl._l[1].spr as Node2D).visible, "r4_entrada_letreiro", "a folha de entrada está no lugar dele")
		au._exigir(tl._banner.visible, "r4_entrada_letreiro", "o letreiro de entrada está na tela")
		var base0: Vector2 = tl._l[1].base
		var base0j: Vector2 = tl._l[0].base
		await au._ver("r4_entrada_letreiro")
		for _i in 60:
			if tl._rg_fase == "pico":
				break
			await au._esperar(0.1)
		await au._esperar(0.4)
		au._exigir(tl._rg_fase == "pico" and tl._pre == "falas", "r4_entrada_balao", "o balão de entrada dele fala (fase %s, pre %s)" % [tl._rg_fase, tl._pre])
		au._exigir(tl._rg_ov != null and str(tl._rg_ov.nome_sprite).ends_with("_entrance"), "r4_entrada_balao", "a folha de entrada continua (ele não se transforma)")
		for _j in 80:
			if tl._balao.texto_completo():
				break
			await au._esperar(0.1)
		await au._ver("r4_entrada_balao")
		tl._encerrar_falas()
		await au._esperar(1.0)
		au._exigir(tl._rg_ov == null and (tl._l[1].spr as Node2D).visible and tl._pre == "", "r4_entrada_balao", "a entrada acabou: ele voltou ao idle")
		au._exigir(str(tl._l[1].spr.nome_sprite).begins_with("opp_ringue_campeao"), "r4_entrada_balao", "ele usa as folhas opp_ringue_campeao (%s)" % str(tl._l[1].spr.nome_sprite))
		if au._quer("r4_luta_viseira"):
			var tv = tl._l[0].spr.texture
			_cv().teste_ligado = 0
			_dv().limpar()
			_cv().teste_ligado = 0
			_ut().aplicar_visual_disc(tl._l[0].spr)
			var sem = tl._l[0].spr.texture
			_cv().teste_ligado = 1
			_ut().aplicar_visual_disc(tl._l[0].spr)
			au._exigir(tv != null and sem != tl._l[0].spr.texture, "r4_luta_viseira", "o vulto da luta troca o corte da cabeça com a viseira ligada")
			await au._ver("r4_luta_viseira")
		# o momento: espera ele começar (virada do round 1)
		for _k in 200:
			if tl._mm_ativo:
				break
			await au._esperar(0.1)
		au._exigir(tl._mm_ativo, "r4_momento_escuro", "o momento começa na virada do round 1")
		for _k in 60:
			if tl._mm_ov != null and int(tl._mm_ov.frame) >= 2:
				break
			await au._esperar(0.05)
		au._exigir(tl._mm_veu != null and tl._mm_veu.color.a > 0.3, "r4_momento_escuro", "a arena escurece nos quadros 1 a 4 (véu %s)" % str(tl._mm_veu.color.a if tl._mm_veu != null else -1.0))
		au._exigir(tl._mm_chains != null, "r4_momento_escuro", "as correntes descem atrás dele")
		au._exigir(not (tl._l[1].spr as Node2D).visible, "r4_momento_escuro", "o sprite de luta dele fica escondido sob a folha do momento")
		await _barras_quietas(tl)
		await au._ver("r4_momento_escuro")
		for _k in 80:
			if tl._mm_ov != null and int(tl._mm_ov.frame) >= 5:
				break
			await au._esperar(0.05)
		await au._esperar(0.05)
		au._exigir(tl._mm_cone != null and tl._mm_veu.color.a > 0.3, "r4_momento_luz", "no quadro 5 a arena segue escura e a luz é só nele")
		await _barras_quietas(tl)
		await au._ver("r4_momento_luz")
		for _k in 100:
			if not tl._mm_ativo:
				break
			await au._esperar(0.05)
		await au._esperar(0.6)
		au._exigir(not tl._mm_ativo and (tl._l[1].spr as Node2D).visible, "r4_momento_perto", "o momento acabou e ele voltou ao idle")
		var perto := float(_ut().sprite(tl._nome(1, "transform")).get("closer_px", 18))
		au._exigir((tl._l[1].base as Vector2).is_equal_approx(base0 + Vector2(-perto, 0)), "r4_momento_perto", "ele luta %d px mais perto de quem joga (%s -> %s)" % [int(perto), str(base0), str(tl._l[1].base)])
		au._exigir((tl._l[0].base as Vector2).is_equal_approx(base0j + Vector2(-perto, 0)), "r4_momento_perto", "o jogador recua os mesmos %d px (%s -> %s)" % [int(perto), str(base0j), str(tl._l[0].base)])
		var dist0 := base0.x - base0j.x
		var dist1: float = (tl._l[1].base as Vector2).x - (tl._l[0].base as Vector2).x
		au._exigir(is_equal_approx(dist0, dist1), "r4_momento_perto", "a sobreposição dos corpos não passa da luta normal (distância %s -> %s)" % [str(dist0), str(dist1)])
		au._exigir((tl._l[0].base as Vector2).x > 140.0, "r4_momento_perto", "o jogador segue dentro do ringue, longe do poste da esquerda (x %s)" % str((tl._l[0].base as Vector2).x))
		au._exigir(tl._mm_veu == null, "r4_momento_perto", "a luz da arena voltou")
		await _barras_quietas(tl)
		await au._ver("r4_momento_perto")
		_fim()
	if au._quer("r4_ko_campeao"):
		_montar(_dois())
		var tk = await _lutar("r4_ko_campeao", FORCA)
		tk._clique_geral()  # pula a entrada
		for _k in 200:
			if tk._mm_ativo:
				break
			await au._esperar(0.1)
		await au._esperar(0.4)
		tk._clique_geral()  # pula o momento
		tk._cair(1)  # monta direto na queda do K.O. (a luta real depende do sorteio; aqui o resultado é forçado)
		tk._chao(1)
		await au._esperar(0.2)
		au._exigir(str(tk._l[1].estado) == "ko", "r4_ko_campeao", "o Açougueiro cai no K.O. (estado dele %s, do jogador %s)" % [str(tk._l[1].estado), str(tk._l[0].estado)])
		await au._esperar(0.7)
		await _barras_quietas(tk)
		await au._ver("r4_ko_campeao")
		_fim()
	if au._quer("r4_momento_pulo"):
		_montar(_dois())
		var tp = await _lutar("r4_momento_pulo", FORCA)
		tp._clique_geral()  # pula a entrada
		for _k in 200:
			if tp._mm_ativo:
				break
			await au._esperar(0.1)
		au._exigir(tp._mm_ativo, "r4_momento_pulo", "o momento começou")
		await au._esperar(0.4)
		tp._clique_geral()
		au._exigir(not tp._mm_ativo, "r4_momento_pulo", "o clique pula o momento")
		au._exigir((tp._l[1].spr as Node2D).visible and tp._mm_ov == null, "r4_momento_pulo", "ele já aparece no idle, no lugar novo")
		au._exigir(absf((tp._l[1].base as Vector2).x - tp._l[1].spr.position.x) < 0.01, "r4_momento_pulo", "o sprite está no ponto de luta dele")
		au.estados_feitos += 1
		_fim()


# ---------------------------------------------------------------------------------------------
# Prêmio
# ---------------------------------------------------------------------------------------------

func _premio(raro: bool) -> Dictionary:
	var p: Dictionary = au._ronda2a._premio_base(true)
	p["night"] = "ringue"
	p["bandit"] = CAMP
	p["fighter"] = CAMP
	p["champion"] = true
	p["title"] = au.gs.texto_ui("ringue_win_title", "DEGRAU VENCIDO").to_upper()
	p["line"] = au.gs.texto_ui("ringue_win_line_final", "O TELHADO FICOU QUIETO. A CHAVE FECHOU.").to_upper()
	p["step_won"] = 3
	p["key_advanced"] = true
	p["dossier_new"] = true
	p["clipping_new"] = true
	p["dossier_line"] = au.gs.texto_ui("alley_dossier_new", "FICHA NOVA NO DOSSIÊ").to_upper()
	p["clipping_line"] = au.gs.texto_ui("alley_clipping_new", "RECORTE NA PAREDE").to_upper()
	p["headline"] = au.gs.texto_ui("ringue_campeao_headline", "O AÇOUGUEIRO FECHOU MAIS CEDO.").to_upper()
	p["trophy_new"] = "rare" if raro else "normal"
	p["trophy_line"] = au.gs.texto_ui("alley_trophy_new", "TROFÉU NOVO NA PRATELEIRA").to_upper()
	p["menu_mark_new"] = true
	p["menu_mark_text"] = au.gs.texto_ui("ringue_menu_mark", "FECHOU O AÇOUGUE DA LUA").to_upper()
	p["trophy_rare_line"] = au.gs.texto_ui("ringue_trophy_rare", "TROFÉU RARO: CORRENTE DO BALCÃO").to_upper() if raro else ""
	p["press_title_new"] = true
	p["press_title_line"] = au.gs.preencher(au.gs.texto_ui("alley_press_title_new", ""), {"titulo": au.gs.texto_ui("press_title_ringue", "")}).to_upper()
	p["hood_new"] = raro
	p["hood_line"] = au.gs.preencher(au.gs.texto_ui("ringue_hood_new", ""), {"nome": au.gs.texto_ui("ringue_hood_viseira", "")}).to_upper() if raro else ""
	p["challenge_done"] = raro
	p["challenge_ever"] = raro
	p["challenge_line"] = au.gs.texto_ui("alley_challenge_cleared", "DESAFIO CUMPRIDO").to_upper()
	p["legend_gain"] = 4
	p["legend"] = 128
	p["level_before"] = 6
	p["level"] = 6
	p["max_level"] = true
	return p


func _premios() -> void:
	for q in [["r4_premio_campeao", false], ["r4_premio_raro", true]]:
		if not au._quer(q[0]):
			continue
		_montar(_tres(q[1]))
		await au._abrir()
		au._estado = q[0]
		au.gs.set_process(false)
		_fluxo()._abrir_premio_briga(_premio(q[1]))
		await au._esperar(0.9)
		var j = _fluxo().janela
		au._exigir(j != null and au._eh(j, "JanelaPremioBriga"), q[0], "a janela do prêmio do campeão abre")
		if j != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
		_fim()


# ---------------------------------------------------------------------------------------------
# Menu, personalização e Osmar
# ---------------------------------------------------------------------------------------------

func _menu_e_personalizacao() -> void:
	if au._quer("r4_menu_marco"):
		_montar(_tres(false))
		var camadas: Array = au.gs.parede_menu()
		au._exigir("ringue" in camadas, "r4_menu_marco", "com o campeão vencido a parede do menu tem o marco 'ringue' (%s)" % str(camadas))
		await au._menu._menu(true, au._menu.MEIO + ["apagao", "ringue"])
		await au._ver("r4_menu_marco")
	if au._quer("r4_personalizacao_capuz"):
		au._f6b1_fim("Tati Gancho", true)
		au.gs.permanente["black_cat"] = {"legend": 128, "shown_level": 6, "scares": 10, "rounds": 10, "open_campaign": 3,
			"alley": {"tire": _ficha(1, 5, true), "bike": _ficha(1, 6, true), "gate": _ficha(1, 7, true)},
			"boss": {"apagao": _ficha(1, 9, true)}, "ringue": _tres(true)}
		await au._abrir()
		au._estado = "r4_personalizacao_capuz"
		au._exigir(not (au.gs.capuz_viseira_opcao() as Dictionary).is_empty(), "r4_personalizacao_capuz", "o desafio do campeão cumprido dá a opção do capuz (%s)" % str(au.gs.capuz_viseira_opcao()))
		au._exigir(au.gs.receber_discipulo() and au.gs.sucessao_estado() == "creating", "r4_personalizacao_capuz", "a sucessão abre na criação")
		var tela: Node = await au._f6b1_janela_criar()
		au._exigir(tela != null, "r4_personalizacao_capuz", "a tela de criação abre")
		if tela != null:
			var linha: Dictionary = {}
			for c in tela._campos:
				if str(c.campo) == "hood":
					linha = c
			au._exigir(not linha.is_empty(), "r4_personalizacao_capuz", "a linha CAPUZ está na tela")
			if not linha.is_empty():
				au._exigir((linha.contador as Label).text == "VISEIRA", "r4_personalizacao_capuz", "padrão ligado ao ganhar ('%s')" % (linha.contador as Label).text)
				await au._ver("r4_personalizacao_capuz")
				(linha.dir as Button).pressed.emit()
				await au._esperar(0.3)
				au._exigir((linha.contador as Label).text == "COMUM" and not au.gs.capuz_viseira_ligado(), "r4_personalizacao_capuz", "a seta liga/desliga ('%s')" % (linha.contador as Label).text)
				(linha.dir as Button).pressed.emit()
				await au._esperar(0.3)
				au._exigir((linha.contador as Label).text == "VISEIRA" and au.gs.capuz_viseira_ligado(), "r4_personalizacao_capuz", "ligou de volta")
		_fim()


func _osmar() -> void:
	if not au._quer("r4_osmar_7"):
		return
	_montar(_tres(false))
	au.gs.baloes_escondidos = false
	await au._abrir()
	au._estado = "r4_osmar_7"
	au.gs.permanente["black_cat"]["legend_line_due"] = 7
	await au._esperar(1.0)
	var garagem: Node = au._cena
	au._exigir(garagem._lenda_n == 7 and garagem._balao.ativo(), "r4_osmar_7", "o balão do Osmar 7 está na tela (%s)" % str(garagem._lenda_n))
	var guarda := 0.0
	while not garagem._balao.texto_completo() and guarda < 12.0:
		await au._esperar(0.25)
		guarda += 0.25
	au._exigir(garagem._balao.texto_completo(), "r4_osmar_7", "o balão do Osmar 7 terminou de escrever a frase inteira")
	await au._ver("r4_osmar_7")
	_fim()


## As classes de tela (CapuzViseira, DiscVisual) usam o autoload GameState: carregadas na hora (o verificador compila antes dos autoloads).
func _cv() -> GDScript:
	return load("res://ui/capuz_viseira.gd")


func _dv() -> GDScript:
	return load("res://ui/disc_visual.gd")


func _ut() -> GDScript:
	return load("res://ui/ui_tema.gd")


## Espera a barra do especial (tween de 0,12 s a cada golpe) parar: a foto não pega a largura no meio da animação.
func _barras_quietas(tl: Node) -> void:
	for _i in 20:
		if tl._tween_esp == null or not tl._tween_esp.is_valid() or not tl._tween_esp.is_running():
			return
		await au._esperar(0.05)
