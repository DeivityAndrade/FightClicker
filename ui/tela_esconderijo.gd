class_name TelaEsconderijo
extends JanelaBase
## Ronda 2a1: o Esconderijo do Gato Preto (tela cheia no tema C, asfalto). À esquerda o quadro ESTA NOITE (cartões SUSTO, BRIGA, DESAFIO,
## REVANCHE ou "o beco está quieto"), à direita a parede do Dossiê (uma ficha por bandido: obtida, com o motivo do que falta, com o carimbo
## de vencido), embaixo a prateleira de troféus (vazia na 2a1, com os 4 lugares marcados). Só lê `GameState.esconderijo()`; os botões IR
## e VOLTAR só emitem sinais: quem congela o jogo e abre a noite é o Fluxo (`GameState.ronda_ir`). VOLTAR não grava nada.
## Esconderijo travado (`open` falso): o cartão da briga vira o motivo e o IR dele fica desabilitado; o SUSTO segue valendo.
## Ronda 2a2: o chefe Apagão entra como cartão CHEFE no quadro (trancado com o que falta, aberto com IR, ou DESAFIO depois de vencido), como 4ª
## ficha da parede (silhueta e "???" até vencer) e como o capacete da prateleira (normal, ou o raro aceso no mesmo lugar). Com o chefe no quadro
## os cartões ficam mais baixos (modo compacto) para tudo caber acima da prateleira.

signal ir_pedido(noite: String, bandido: String)
signal voltar_pedido
signal ficha_pedida(bandido: String)
signal album_pedido

const COL_E := 12.0
const LARG_E := 296.0
const COL_D := 324.0
const LARG_D := 304.0
const Y0 := 44.0
const ALT_SUSTO := 28.0
const ALT_BRIGA := 62.0
const ALT_DESAFIO := 38.0
const ALT_DESAFIO_C := 34.0  # compacto (com o chefe no quadro)
const ALT_CHEFE_TRANCADO := 36.0
const ALT_CHEFE := 52.0
const Y_PRATELEIRA := 250.0
const ALTURA_QUADRO := 204.0  # do topo dos cartões (Y0) até a prateleira, sem o último respiro
const ALT_FICHA := 44.0
const GAP := 4.0
const ALT_RINGUE := 68.0  # 8b3: cartão do próximo degrau do Ringue
const ALT_RINGUE_TRANC := 52.0
const ALT_RINGUE_OCULTO := 56.0
const ALT_FICHA_R := 68.0
const Y_FICHAS := 242.0

var sfx: Sfx
var _d: Dictionary = {}
var _compacto := false  # o chefe está no quadro: cartões mais baixos e respiro de 2 px
var _pagina: Control  # 8b3: o conteúdo da página ativa (BECO ou RINGUE DA LUA); a troca de aba refaz tudo aqui
var _aba := "beco"
var _abas: Dictionary = {}  # "beco" | "ringue" | "mundo" -> botão da aba
var _fala_label: Label  # 10a: a fala do Capivarão (escreve letra a letra; o clique termina)
var _fala_tween: Tween


func abrir_com(dados: Dictionary = {}) -> void:
	texto_em_papel = false  # fundo asphalt: cada texto escolhe a cor (ink no papel dos cartões, cream no escuro)
	sfx = Sfx.new()
	add_child(sfx)
	_d = dados if not dados.is_empty() else GameState.esconderijo()
	var f := TextureRect.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.texture = UiTema.textura("c_tela_fundo")
	f.stretch_mode = TextureRect.STRETCH_KEEP
	f.size = TELA
	f.set_meta("ui_fundo_escuro", true)
	_dim.add_child(f)
	UiTema.rotulo_centrado(painel, Rect2(0, 8, 640, 14), UiTema.txt("hideout_title", "ESCONDERIJO"), UiTema.CREAM, 2, false, "center_h").set_meta("ui_fundo_escuro", true)
	_montar_abas()
	var rg: Dictionary = _d.get("ringue", {})
	_aba = "ringue" if bool(rg.get("open", false)) else "beco"
	if bool(_d.get("world", {}).get("mode", false)) and _abas.has("mundo"):
		_aba = "mundo"  # 10a: o capuz do complexo/templo abre direto na chave mundial
	_montar_pagina()
	var b := botao_texto(Rect2(260, 318, 120, 22), UiTema.txt("hideout_back", "VOLTAR"))
	b.pressed.connect(func() -> void: voltar_pedido.emit())
	animar_entrada()
	var aviso: Variant = _d.get("art_notice", {})
	if aviso is Dictionary and not (aviso as Dictionary).is_empty():
		_mostrar_aviso_arte(aviso)  # 10c2: o aviso único da arte nova do Gato Preto (quem já tinha vencido o Visitante)


## 10c2: O CAPUZ APRENDEU UM JEITO, 1 vez por cima do Esconderijo. Mostrou = visto (o marco grava e salva); CONTINUAR fecha.
func _mostrar_aviso_arte(aviso: Dictionary) -> void:
	var j := JanelaAvisoArte.new()
	j.name = "AvisoArte"
	add_child(j)
	j.abrir_com(aviso)
	GameState.aviso_arte_visto()
	j.fechou.connect(j.queue_free)


## 8b3: com o Ringue à vista (o Apagão já abriu) o Esconderijo ganha 2 abas no alto: BECO (a tela de sempre) e RINGUE DA LUA.
func _texto_aba(k: String) -> String:
	match k:
		"ringue":
			return UiTema.txt("hideout_tab_ringue", "RINGUE")
		"mundo":
			return UiTema.txt("hideout_tab_world", "MUNDIAL")
		"secreto":
			return UiTema.txt("hideout_tab_secret", "SECRETO")
	return UiTema.txt("hideout_tab_alley", "BECO")


func _montar_abas() -> void:
	var mundo_visivel := bool(_d.get("world", {}).get("visible", false))
	var secreto_visivel := not (_d.get("secret", []) as Array).is_empty()
	if not bool(_d.get("ringue", {}).get("visible", false)) and not mundo_visivel and not secreto_visivel:
		return
	var x := 12.0
	var w := 0.0  # as abas têm a mesma largura (a do texto mais comprido)
	var ids: Array = ["beco", "ringue"]
	if mundo_visivel:
		ids.append("mundo")  # 10a: a 3ª aba, a chave mundial
	if secreto_visivel:
		ids.append("secreto")  # 10d1: a aba só nasce com a 1ª ficha (nada de "???" antes)
	for k in ids:
		w = maxf(w, roundf(UiTema.largura_visivel(_texto_aba(k))) + (12.0 if ids.size() > 3 else 20.0))  # 4 abas: folga menor para não encostar no título
	if int(w) % 2 != 0:
		w += 1.0
	for k in ids:
		var texto := _texto_aba(k)
		var b := UiTema.botao(painel, Rect2(x, 4, w, 20), "c_btn_normal")
		UiTema.botao_conteudo(b, texto, UiTema.CREAM)
		var chave: String = k
		b.pressed.connect(func() -> void:
			sfx.foco()
			_ir_pagina(chave))
		_abas[k] = b
		x += w + 4.0


func _ir_pagina(aba: String) -> void:
	if aba == _aba or not _abas.has(aba):
		return
	_aba = aba
	_montar_pagina()


func _montar_pagina() -> void:
	if _pagina != null:
		_pagina.queue_free()
		_pagina.get_parent().remove_child(_pagina)
	_pagina = Control.new()
	_pagina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pagina.size = TELA
	painel.add_child(_pagina)
	for k in _abas:
		UiTema.aplicar_estilo_botao(_abas[k], "c_btn_foco" if k == _aba else "c_btn_normal")
	if _aba == "ringue":
		_montar_ringue()
	elif _aba == "mundo":
		_montar_mundo()
	elif _aba == "secreto":
		_montar_secreto()
	else:
		_montar_quadro()
		_montar_dossie()
		_montar_prateleira()


# ---------------------------------------------------------------- peças
func _chip(pai: Node, texto: String, x: float, y: float) -> NinePatchRect:
	var w := roundf(UiTema.largura_visivel(texto)) + 14.0
	var c := UiTema.nine_patch(pai, "c_chip", Rect2(x, y, w, 13))
	c.set_meta("ui_fundo_escuro", true)
	UiTema.rotulo_centrado(c, UiTema.area_nove("c_chip", Vector2(w, 13)), texto, UiTema.CREAM)
	return c


## Cabeçalho de coluna: chip escuro com o título, colado na esquerda da coluna.
func _cabecalho(texto: String, x: float) -> void:
	_chip(_pagina, texto, x, 28.0)


func _cartao(x: float, y: float, w: float, h: float) -> Panel:
	return UiTema.painel(_pagina, "c_cartao", Rect2(x, y, w, h + 2.0))  # +2: a sombra do cartão


## Texto de 1 linha dentro de um cartão; `gy` = topo do glifo (o rótulo sobe 2 px).
func _txt(pai: Node, texto: String, cor: Color, x: float, gy: float) -> Label:
	return UiTema.rotulo(pai, texto, cor, x, gy - 2.0)


## Cadeado de 7x8 px (arco + corpo), canto de cima à esquerda em (x, gy).
func _cadeado(pai: Node, x: float, gy: float) -> void:
	var partes := [[Rect2(1, 0, 5, 1), UiTema.R1], [Rect2(1, 1, 1, 2), UiTema.R1], [Rect2(5, 1, 1, 2), UiTema.R1], [Rect2(0, 3, 7, 5), UiTema.R1],
		[Rect2(3, 5, 1, 2), UiTema.CREAM]]
	for p in partes:
		var c := ColorRect.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.color = p[1]
		c.position = Vector2(x, gy) + (p[0] as Rect2).position
		c.size = (p[0] as Rect2).size
		c.set_meta("ui_align", "ignore")
		pai.add_child(c)


func _retrato(pai: Node, bandido: String, x: float, y: float, conhecido: bool, chefe: bool = false) -> void:
	var info: Dictionary = UiTema.manifest().get("by_data_id", {}).get("opp_alley_" + bandido, {})
	var q := UiTema.textura_rect(pai, "c_retrato_moldura_ouro" if chefe else "c_retrato_moldura", x, y)
	var sil := str(info.get("portrait_silhouette", ""))
	if chefe and not conhecido and sil != "" and not UiTema.sprite(sil).is_empty():
		UiTema.textura_rect(q, sil, 2, 2)  # o chefe é silhueta feita à mão até vencer
		return
	var t := UiTema.textura_rect(q, str(info.get("portrait", "")), 2, 2)
	if not conhecido:
		t.modulate = UiTema.INK  # silhueta


## Texto do desafio que cabe no cartão: o do chefe é longo e tem uma versão curta.
func _desafio_txt(c: Dictionary, chefe: bool) -> String:
	var t := str(c.get("challenge_text", ""))
	if chefe:
		t = UiTema.txt("alley_ch_apagao_short", t)
	return t.to_upper()


func _botao_ir(card: Control, x: float, y: float, habilitado: bool, ao_clicar: Callable) -> void:
	var b := UiTema.botao(card, Rect2(x, y, 40, 20), "c_btn_foco")
	UiTema.botao_conteudo(b, UiTema.txt("hideout_go", "IR"), UiTema.CREAM)
	b.disabled = not habilitado
	b.pressed.connect(func() -> void:
		sfx.foco()
		ao_clicar.call())


# ---------------------------------------------------------------- quadro ESTA NOITE
## 10a: no modo chave mundial (capuz do complexo/templo) os cartões da cidade vêm marcados `city_only`; a página mostra UM cartão cinza no lugar deles.
func _sem_cidade(board: Array, pagina: String) -> Array:
	var r: Array = []
	var cidade := {}
	for c in board:
		if bool(c.get("city_only", false)):
			if cidade.is_empty():
				cidade = {"night": "city", "page": pagina, "city_text": str(c.get("city_text", UiTema.txt("world_city_card", "SÓ NA CIDADE")))}
			continue
		if str(c.get("night", "")) == "world":
			continue  # os cartões da chave ficam na aba CHAVE MUNDIAL
		r.append(c)
	if not cidade.is_empty():
		r.append(cidade)
	return r


func _cartao_cidade(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_SUSTO)
	var chip := _chip(card, _texto_aba(str(c.get("page", "beco"))), 6, 6)
	var l := UiTema.rotulo(card, str(c.get("city_text", "")).to_upper(), UiTema.R1, 6.0 + chip.size.x + 6.0, 7.0)
	l.set_meta("ui_texto_dinamico", true)
	UiTema.alinhar(l, "left")
	return ALT_SUSTO + 2.0


func _altura_do(c: Dictionary, aberta: bool) -> float:
	match str(c.get("night", "")):
		"city":
			return ALT_SUSTO + 2.0
		"scare", "quiet":
			return ALT_SUSTO + 2.0
		"alley":
			if not aberta:
				return ALT_SUSTO + 10.0
			if bool(c.get("challenge_only", false)):
				return (ALT_DESAFIO_C if _compacto else ALT_DESAFIO) + 2.0
			return ALT_BRIGA + 2.0
		"boss":
			if bool(c.get("challenge_only", false)):
				return ALT_DESAFIO_C + 2.0
			return (ALT_CHEFE_TRANCADO if bool(c.get("locked", false)) else ALT_CHEFE) + 2.0
	return 0.0


func _montar_quadro() -> void:
	_cabecalho(UiTema.txt("hideout_board_title", "ESTA NOITE"), COL_E)
	var aberta := bool(_d.get("open", false))
	var board: Array = _sem_cidade(_d.get("board", []), "beco")
	_compacto = false
	for c in board:
		if str(c.get("night", "")) == "boss":
			_compacto = true
	var gap := 2.0 if _compacto else GAP
	# Sem espaço, o cartão "o beco está quieto" cede o lugar (os DESAFIO e o chefe têm o que mostrar).
	var soma := 0.0
	var visto_alley := false
	for c in board:
		var k := str(c.get("night", ""))
		if k == "alley" and not aberta:
			if visto_alley:
				continue
			visto_alley = true
		if k == "boss" and not aberta:
			continue
		soma += _altura_do(c, aberta) + gap
	var sem_quieto := soma - gap > ALTURA_QUADRO
	var y := Y0
	var primeiro_bandido := true
	for c in board:
		match str(c.get("night", "")):
			"scare":
				y += _cartao_susto(c, y) + gap
			"alley":
				if not aberta:
					if primeiro_bandido:
						y += _cartao_travado(y) + gap
					primeiro_bandido = false
					continue
				primeiro_bandido = false
				if bool(c.get("challenge_only", false)):
					y += _cartao_desafio(c, y) + gap
				else:
					y += _cartao_briga(c, y) + gap
			"boss":
				if not aberta:
					continue
				if bool(c.get("challenge_only", false)):
					y += _cartao_desafio(c, y, true) + gap
				elif bool(c.get("locked", false)):
					y += _cartao_chefe_trancado(c, y) + gap
				else:
					y += _cartao_chefe(c, y) + gap
			"quiet":
				if not sem_quieto:
					y += _cartao_quieto(c, y) + gap
			"city":
				y += _cartao_cidade(c, y) + gap


func _cartao_susto(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_SUSTO)
	var chip := _chip(card, UiTema.txt("hideout_kind_scare", "SUSTO"), 6, 6)
	var x := 6.0 + chip.size.x + 6.0
	_txt(card, str(c.get("name", "")).to_upper(), UiTema.INK, x, 9.0)
	var nivel := UiTema.txt("ronda_level_label", "NÍVEL {n}", {"n": int(c.get("level", 0))})
	var l := UiTema.rotulo(card, nivel, UiTema.G0, LARG_E - 6.0 - 40.0 - 6.0 - 70.0, 7.0, 70.0, HORIZONTAL_ALIGNMENT_RIGHT)
	UiTema.alinhar(l, "right")  # nível da lenda à esquerda do botão IR
	_botao_ir(card, LARG_E - 6.0 - 40.0, 4.0, true, func() -> void: ir_pedido.emit("scare", ""))
	return ALT_SUSTO + 2.0


func _cartao_travado(y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_SUSTO + 8.0)
	var chip := _chip(card, UiTema.txt("hideout_kind_fight", "BRIGA"), 6, 6)
	var falta := ""
	for f in _d.get("dossier", []):
		if str(f.get("missing_text", "")) != "":
			falta = str(f.missing_text)
			break
	_txt(card, falta.to_upper(), UiTema.R1, 6.0 + chip.size.x + 6.0, 9.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 8.0, false, func() -> void: pass)
	return ALT_SUSTO + 10.0


func _cartao_quieto(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_SUSTO)
	var l := UiTema.rotulo_centrado(card, UiTema.area_nove("c_cartao", Vector2(LARG_E, ALT_SUSTO + 2.0)), str(c.get("text", "")).to_upper(), UiTema.G0, 1, false, "center_h")
	l.set_meta("ui_texto_dinamico", true)
	return ALT_SUSTO + 2.0


## Nome da passiva dele com o ícone 9x9: "[ícone] BASE LARGA".
func _passiva_linha(pai: Node, p: Dictionary, x: float, gy: float) -> float:
	if p.is_empty():
		return x
	var ic := str(UiTema.info_passiva_adv(str(p.get("id", ""))).get("icon_9", ""))
	if ic != "" and not UiTema.sprite(ic).is_empty():
		UiTema.textura_rect(pai, ic, x, gy - 1.0)
		x += 12.0
	var nome := str(p.get("name", "")).to_upper()
	_txt(pai, nome, UiTema.G0, x, gy)
	return x + UiTema.largura(nome)


func _cartao_briga(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_BRIGA)
	var revenge := bool(c.get("revenge", false))
	_retrato(card, str(c.get("bandit", "")), 6, 12, bool(c.get("known", false)))
	var x := 48.0
	if revenge:
		_carimbo(card, UiTema.txt("hideout_kind_revenge", "REVANCHE"), x, 6.0)
	else:
		_chip(card, UiTema.txt("hideout_kind_fight", "BRIGA"), x, 6)
	var larg_marca := (UiTema.largura_visivel(UiTema.txt("hideout_kind_revenge", "REVANCHE")) + 14.0) if revenge else (UiTema.largura_visivel(UiTema.txt("hideout_kind_fight", "BRIGA")) + 14.0)
	_txt(card, str(c.get("nickname", "")).to_upper(), UiTema.INK, x + roundf(larg_marca) + 6.0, 10.0 if not revenge else 12.0)
	var perfil := str(c.get("profile", "")).to_upper()
	_txt(card, perfil, UiTema.G0, x, 29.0)
	_passiva_linha(card, c.get("passive", {}), x + UiTema.largura(perfil) + 8.0, 29.0)
	_txt(card, str(c.get("challenge_text", "")).to_upper(), UiTema.R1, x, 41.0)
	var bandido := str(c.get("bandit", ""))
	_botao_ir(card, LARG_E - 6.0 - 40.0, 21.0, true, func() -> void: ir_pedido.emit("alley", bandido))
	return ALT_BRIGA + 2.0


func _cartao_desafio(c: Dictionary, y: float, chefe: bool = false) -> float:
	var alt := ALT_DESAFIO_C if _compacto else ALT_DESAFIO
	var card := _cartao(COL_E, y, LARG_E, alt)
	var chip := _chip(card, UiTema.txt("hideout_kind_challenge", "DESAFIO"), 6, 5 if _compacto else 6)
	_txt(card, str(c.get("nickname", "")).to_upper(), UiTema.INK, 6.0 + chip.size.x + 6.0, 8.0 if _compacto else 9.0)
	_txt(card, _desafio_txt(c, chefe), UiTema.R1, 6.0, 21.0 if _compacto else 26.0)
	var bandido := str(c.get("fighter", c.get("bandit", "")))
	var noite := "alley"
	if str(c.get("night", "")) in ["ringue", "world"]:
		noite = str(c.get("night", ""))  # 10a: a chave mundial também tem cartão DESAFIO
	_botao_ir(card, LARG_E - 6.0 - 40.0, 7.0 if _compacto else 9.0, true, func() -> void: ir_pedido.emit(noite, bandido))
	return alt + 2.0


## Cartão do chefe trancado: "???" e o que falta (lenda, os 3 do beco ou o cinturão). IR apagado.
func _cartao_chefe_trancado(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_CHEFE_TRANCADO)
	var chip := _chip(card, UiTema.txt("hideout_kind_boss", "CHEFE"), 6, 5)
	_txt(card, UiTema.txt("fighter_name_hidden", "???"), UiTema.G0, 6.0 + chip.size.x + 6.0, 8.0)
	_cadeado(card, 6.0, 21.0)
	_txt(card, str(c.get("missing_text", "")).to_upper(), UiTema.R1, 16.0, 22.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 8.0, false, func() -> void: pass)
	return ALT_CHEFE_TRANCADO + 2.0


## Cartão do chefe aberto: silhueta com a moldura dourada, o que se sabe (perfil, passiva) e o desafio; IR.
func _cartao_chefe(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_CHEFE)
	var revenge := bool(c.get("revenge", false))
	var sabe := bool(c.get("known", false))
	_retrato(card, str(c.get("boss", "apagao")), 6, 8, sabe, true)
	var x := 48.0
	var rotulo := UiTema.txt("hideout_kind_revenge", "REVANCHE") if revenge else UiTema.txt("hideout_kind_boss", "CHEFE")
	if revenge:
		_carimbo(card, rotulo, x, 6.0)
	else:
		_chip(card, rotulo, x, 6)
	var larg_marca := UiTema.largura_visivel(rotulo) + 14.0
	var apelido := str(c.get("nickname", "")) if sabe else UiTema.txt("alley_apagao_anon", str(c.get("nickname", "")))
	_txt(card, apelido.to_upper(), UiTema.INK, x + roundf(larg_marca) + 6.0, 10.0 if not revenge else 12.0)
	var perfil := str(c.get("profile", "")).to_upper()
	_txt(card, perfil, UiTema.G0, x, 24.0)
	_passiva_linha(card, c.get("passive", {}), x + UiTema.largura(perfil) + 8.0, 24.0)
	_txt(card, _desafio_txt(c, true), UiTema.R1, x, 36.0)
	var id := str(c.get("boss", "apagao"))
	_botao_ir(card, LARG_E - 6.0 - 40.0, 16.0, true, func() -> void: ir_pedido.emit("alley", id))
	return ALT_CHEFE + 2.0


## Carimbo REVANCHE (moldura dupla falhada, texto r2: carimbo fica fora da regra de contraste).
func _carimbo(pai: Node, texto: String, x: float, y: float) -> void:
	var w := roundf(UiTema.largura_visivel(texto)) + 14.0
	var c := UiTema.nine_patch(pai, "c_carimbo_moldura", Rect2(x, y - 2.0, w, 16))
	UiTema.rotulo_centrado(c, UiTema.area_nove("c_carimbo_moldura", Vector2(w, 16)), texto, UiTema.R1)


# ---------------------------------------------------------------- parede do Dossiê
func _montar_dossie() -> void:
	_cabecalho(UiTema.txt("hideout_dossier_title", "DOSSIÊ"), COL_D)
	var y := Y0
	for f in _d.get("dossier", []):
		_ficha(f, y)
		y += ALT_FICHA + 2.0 + GAP
	_ficha_chefe(_d.get("boss", {}), y)


func _ficha(f: Dictionary, y: float, chefe: bool = false) -> void:
	var card := _cartao(COL_D, y, LARG_D, ALT_FICHA)
	var sabe := bool(f.get("known", false))
	var id := str(f.get("id", "")) if chefe else str(f.get("bandit", ""))
	_retrato(card, id, 4, 4, sabe, chefe)
	var x := 44.0
	var nome := str(f.get("name", "")).to_upper()
	_txt(card, nome, UiTema.INK if sabe else UiTema.G0, x, 7.0)
	if sabe:
		_txt(card, str(f.get("nickname", "")).to_upper(), UiTema.R1, x + UiTema.largura(nome) + 8.0, 7.0)
		_txt(card, str(f.get("stamp", "")).to_upper(), UiTema.G0, x, 18.0)
	elif chefe and str(f.get("missing_text", "")) == "":  # chefe aberto, ainda sem vencer: só diz o que ele é
		_txt(card, UiTema.txt("hideout_kind_boss", "CHEFE"), UiTema.R1, x, 18.0)
	else:
		_cadeado(card, x, 16.0)  # o cadeado diz que a ficha está trancada
		var falta := str(f.get("missing_text", ""))
		if falta == "":  # liberado e ainda não vencido: sem esta linha o cadeado ficava sozinho (BUG-2 da 2a2)
			falta = UiTema.txt("dossier_not_faced", "AINDA NÃO ENFRENTADO")
		_txt(card, falta.to_upper(), UiTema.R1, x + 10.0, 18.0)
	# B3: desafio feito = selo dourado com o gato aceso e texto escuro; por fazer = ícone e texto apagados.
	var feito := bool(f.get("challenge", false))
	if feito:
		for k in 2:  # moldura de tinta (11x11) e miolo dourado (9x9)
			var selo := ColorRect.new()
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			selo.color = UiTema.INK if k == 0 else UiTema.Y1
			selo.position = Vector2(x - 1.0 + float(k), 26.0 + float(k))
			selo.size = Vector2(11 - 2 * k, 11 - 2 * k)
			selo.set_meta("ui_align", "ignore")
			card.add_child(selo)
	var ic := UiTema.textura_rect(card, "icon_region_black_cat_9", x, 27.0)
	ic.modulate = Color.WHITE if feito else Color(1, 1, 1, 0.3)
	_txt(card, _desafio_txt(f, chefe), UiTema.INK if feito else Color(UiTema.G0, 0.55), x + 14.0, 29.0)
	if sabe:
		var b := UiTema.botao(card, Rect2(LARG_D - 6.0 - 36.0, 6.0, 36, 16), "c_btn_papel_normal")
		UiTema.botao_conteudo(b, UiTema.txt("hideout_read", "LER"), UiTema.INK)
		b.pressed.connect(func() -> void:
			sfx.foco()
			ficha_pedida.emit(id))


## A 4ª ficha: o chefe (silhueta, "???" e o que falta até vencer; depois, a ficha de verdade com LER).
func _ficha_chefe(boss: Dictionary, y: float) -> void:
	_ficha(boss, y, true)


# ---------------------------------------------------------------- 8b3: página RINGUE DA LUA
## Quantas linhas o texto ocupa na largura `w` (o rótulo quebra por palavra).
func _n_linhas(texto: String, w: float) -> int:
	if texto == "":
		return 0
	var fonte := UiTema.fonte()
	var tam := fonte.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, w, UiTema.TAMANHO_FONTE)
	return maxi(1, int(roundf(tam.y / fonte.get_height(UiTema.TAMANHO_FONTE))))


## Texto que quebra em várias linhas (cor, posição do glifo `gy`, largura `w`); devolve o rótulo.
func _txt_quebra(pai: Node, texto: String, cor: Color, x: float, gy: float, w: float) -> Label:
	var fonte := UiTema.fonte()
	while w > 60.0 and fonte.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, w, UiTema.TAMANHO_FONTE).x > w - 4.0:
		w -= 2.0  # a linha mais larga precisa de 4 px de folga (um caractere a mais não pode quebrar o texto)
	var l := UiTema.rotulo(pai, texto, cor, x, gy - 2.0, w)
	l.size.y = 9.0 * float(_n_linhas(texto, w))
	l.set_meta("ui_texto_dinamico", true)
	UiTema.alinhar(l, "left")
	return l


func _arte_ringue() -> Dictionary:
	var r = UiTema.manifest().get("by_data_id", {}).get("ringue_lua", {})
	return r if r is Dictionary else {}


## Retrato 32x32 do lutador do Ringue na moldura 36x36: a silhueta feita à mão até a 1ª vitória.
func _retrato_ringue(pai: Node, lutador: String, x: float, y: float, conhecido: bool, ouro: bool = false) -> void:
	var info: Dictionary = UiTema.manifest().get("by_data_id", {}).get(lutador, {})
	var q := UiTema.textura_rect(pai, "c_retrato_moldura_ouro" if ouro else "c_retrato_moldura", x, y)
	var sil := str(info.get("portrait_silhouette", ""))
	if sil == "":
		sil = "portrait_%s_silhouette" % lutador  # a silhueta feita à mão existe para todo lutador do Ringue
	if conhecido or UiTema.sprite(sil).is_empty():
		var t := UiTema.textura_rect(q, str(info.get("portrait", "")), 2, 2)
		if not conhecido:
			t.modulate = UiTema.INK
	else:
		UiTema.textura_rect(q, sil, 2, 2)


func _montar_ringue() -> void:
	var rg: Dictionary = _d.get("ringue", {})
	_cabecalho(UiTema.txt("hideout_board_title", "ESTA NOITE"), COL_E)
	_cabecalho(UiTema.txt("ringue_name", "RINGUE DA LUA"), COL_D)
	var y := Y0
	for c in _sem_cidade(_d.get("board", []), "ringue"):
		match str(c.get("night", "")):
			"city":
				y += _cartao_cidade(c, y) + GAP
			"scare":
				y += _cartao_susto(c, y) + GAP
			"ringue":
				if bool(c.get("challenge_only", false)):
					y += _cartao_desafio(c, y) + GAP
				elif bool(c.get("hidden", false)):
					y += _cartao_ringue_oculto(c, y) + GAP
				elif bool(c.get("locked", false)):
					y += _cartao_ringue_trancado(c, y) + GAP
				else:
					y += _cartao_ringue(c, y) + GAP
	_montar_chave(rg)
	var f: Array = rg.get("dossier", [])
	var w := roundf((616.0 - 2.0 * GAP * 2.0) / 3.0)
	for i in f.size():
		_ficha_ringue(f[i], 12.0 + float(i) * (w + GAP * 2.0), Y_FICHAS, w, ALT_FICHA_R)


func _cartao_ringue_trancado(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_RINGUE_TRANC)
	var chip := _chip(card, UiTema.txt("hideout_kind_ringue", "RINGUE"), 6, 5)
	_txt(card, str(c.get("name", UiTema.txt("node_sealed_name", "???"))).to_upper(), UiTema.G0, 6.0 + chip.size.x + 6.0, 8.0)
	_cadeado(card, 6.0, 23.0)
	_txt_quebra(card, str(c.get("missing_text", "")).to_upper(), UiTema.R1, 18.0, 23.0, 224.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 6.0, false, func() -> void: pass)
	return ALT_RINGUE_TRANC + 2.0


func _cartao_ringue_oculto(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_RINGUE_OCULTO)
	var q := UiTema.textura_rect(card, "c_retrato_moldura_ouro", 6, 10)
	UiTema.textura_rect(q, str(_arte_ringue().get("bracket", {}).get("mystery", "ui_ringue_slot_mystery")), 2, 2)
	var chip := _chip(card, UiTema.txt("hideout_kind_ringue", "RINGUE"), 48, 6)
	_txt(card, str(c.get("steps_text", UiTema.txt("ringue_key_step", "DEGRAU {n} DE 3", {"n": 3}))).to_upper(), UiTema.G0, 48.0 + chip.size.x + 6.0, 9.0)
	_txt_quebra(card, str(c.get("hidden_text", c.get("missing_text", ""))).to_upper(), UiTema.R1, 48.0, 25.0, 190.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 18.0, false, func() -> void: pass)
	return ALT_RINGUE_OCULTO + 2.0


func _cartao_ringue(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_RINGUE)
	var revenge := bool(c.get("revenge", false))
	var sabe := bool(c.get("known", false))
	var lutador := str(c.get("fighter", ""))
	_retrato_ringue(card, lutador, 6, 16, sabe, true)
	var x := 48.0
	var rotulo := UiTema.txt("hideout_kind_revenge", "REVANCHE") if revenge else UiTema.txt("hideout_kind_ringue", "RINGUE")
	if revenge:
		_carimbo(card, rotulo, x, 6.0)
	else:
		_chip(card, rotulo, x, 6)
	var larg_marca := UiTema.largura_visivel(rotulo) + 14.0
	var nome := str(c.get("nickname", "")) if sabe else str(c.get("name", ""))
	_txt(card, nome.to_upper(), UiTema.INK, x + roundf(larg_marca) + 6.0, 10.0 if not revenge else 12.0)
	var perfil := str(c.get("profile", "")).to_upper()
	_txt(card, perfil, UiTema.G0, x, 29.0)
	_passiva_linha(card, c.get("passive", {}), x + UiTema.largura(perfil) + 8.0, 29.0)
	_txt(card, str(c.get("challenge_text", "")).to_upper(), UiTema.R1, x, 41.0)
	UiTema.alinhar(_txt(card, str(c.get("steps_text", "")).to_upper(), UiTema.G0, x, 53.0), "left")  # DEGRAU n DE 3 colado na coluna do texto
	_botao_ir(card, LARG_E - 6.0 - 40.0, 24.0, true, func() -> void: ir_pedido.emit("ringue", lutador))
	return ALT_RINGUE + 2.0


## A chave de 3 degraus (arte `ui_ringue_bracket` 300x160): retrato, "VENCIDO", cadeado e a plaquinha com o nome.
func _montar_chave(rg: Dictionary) -> void:
	var br: Dictionary = _arte_ringue().get("bracket", {})
	if br.is_empty() or UiTema.sprite(str(br.get("sprite", ""))).is_empty():
		return
	var x0 := COL_D + roundf((LARG_D - 300.0) / 2.0)
	var y0 := Y0
	var base := UiTema.textura_rect(_pagina, str(br.sprite), x0, y0)
	UiTema.ignorar(base, "quadro de arte pronta (300x160) com vagas em posições fixas do manifest")
	var key: Array = rg.get("key", [])
	var dossie: Array = rg.get("dossier", [])
	var slots: Array = br.get("slots", [])
	var passos: Array = _arte_ringue().get("steps", [])
	var po: Array = br.get("portrait_offset", [2, 2])
	var wo: Array = br.get("won_offset", [-6, 0])
	var no: Array = br.get("name_plate_offset", [-17, 39])
	var ns: Array = br.get("name_plate_size", [70, 11])
	var champ: Dictionary = _arte_ringue().get("champion_art", {}) if _arte_ringue().get("champion_art", {}) is Dictionary else {}
	for i in mini(3, slots.size()):
		var sl := Vector2(float(slots[i][0]) + x0, float(slots[i][1]) + y0)
		var k: Dictionary = key[i] if i < key.size() else {}
		var estado := str(k.get("state", "hidden" if i == 2 else "next"))
		var passo: Dictionary = passos[i] if i < passos.size() else {}
		var atual := estado == "current" and not bool(rg.get("locked", false))
		var spr := ""
		if bool(k.get("hidden", false)):
			estado = "hidden"  # o 3º degrau é "???" mesmo quando é o atual
		match estado:
			"won":
				spr = str(passo.get("portrait", k.get("portrait", "")))
				if i == 2 and not champ.is_empty():  # 8b4: degrau 3 vencido = o retrato do campeão (no lugar do ???)
					spr = str(champ.get("portrait", spr))
			"hidden":
				spr = str(br.get("mystery", "ui_ringue_slot_mystery"))
			_:
				spr = str(passo.get("portrait_silhouette", k.get("silhouette", "")))
		if spr != "" and not UiTema.sprite(spr).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, spr, sl.x + float(po[0]), sl.y + float(po[1])), "retrato dentro da vaga fixa da chave")
		var sobre := str(champ.get("slot_won_overlay", br.get("won_overlay", ""))) if i == 2 and not champ.is_empty() else str(br.get("won_overlay", ""))  # fita CAMPEÃO no degrau 3
		var sobre_off: Array = champ.get("won_offset", wo) if i == 2 and not champ.is_empty() else wo
		if estado == "won" and not UiTema.sprite(sobre).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, sobre, sl.x + float(sobre_off[0]), sl.y + float(sobre_off[1])), "carimbo VENCIDO (ou fita CAMPEÃO) sobre a vaga")
		var trancado := estado == "next" or (bool(rg.get("locked", false)) and estado != "hidden")
		if trancado and not UiTema.sprite(str(br.get("lock_overlay", ""))).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, str(br.lock_overlay), sl.x, sl.y), "cadeado sobre a vaga")
		var ovs: Array = br.get("current_overlays", [])
		if atual and i < ovs.size() and not UiTema.sprite(str(ovs[i])).is_empty():  # ouro só no degrau atual
			UiTema.ignorar(UiTema.textura_rect(_pagina, str(ovs[i]), x0, y0), "moldura e rótulo dourados do degrau atual (arte pronta 300x160)")
		# Plaquinha: o nome (1ª palavra) de quem já caiu; "???" para o resto.
		var nome := "???"
		if estado == "won" and i < dossie.size():
			nome = str(dossie[i].get("name", "???")).get_slice(" ", 0)
		var pr := Rect2(sl.x + float(no[0]), sl.y + float(no[1]), float(ns[0]), float(ns[1]))
		var plaq := UiTema.nine_patch(_pagina, "c_chip", pr)
		plaq.set_meta("ui_fundo_escuro", true)
		UiTema.rotulo_centrado(plaq, UiTema.area_nove("c_chip", pr.size), nome.to_upper(), UiTema.CREAM)
	var jc: Dictionary = rg.get("james_clipping", {}) if rg.get("james_clipping", {}) is Dictionary else {}
	if not jc.is_empty():  # 8b4: o recorte do James (1 fala, só com o respeito dele e o campeão vencido): nunca diz quem é o vulto
		var rc := _cartao(COL_D, Y0 + 161.0, LARG_D, 35.0)
		var manchete := str(jc.get("headline", "")).to_upper()
		var l1 := _txt_quebra(rc, manchete, UiTema.R1, 6.0, 3.0, LARG_D - 12.0)
		_txt_quebra(rc, str(jc.get("source", "")).to_upper(), UiTema.G0, 6.0, 3.0 + l1.size.y + 1.0, LARG_D - 12.0)
	elif bool(rg.get("open", false)) and not bool(rg.get("closed", false)):
		var card := _cartao(COL_D, Y0 + 160.0 + 6.0, LARG_D, 24.0)
		var l := UiTema.rotulo_centrado(card, UiTema.area_nove("c_cartao", Vector2(LARG_D, 26.0)), str(rg.get("missing_text", "")).to_upper(), UiTema.G0, 1, false, "center_h")
		l.set_meta("ui_texto_dinamico", true)


## Ficha do Dossiê do Ringue (a parede de baixo): obtida (carimbo e LER), com o que falta ou a ficha fechada do 3º degrau.
func _ficha_ringue(f: Dictionary, x: float, y: float, w: float, h: float) -> void:
	var card := _cartao(x, y, w, h)
	var sabe := bool(f.get("known", false))
	var oculta := bool(f.get("hidden", false))
	var id := str(f.get("fighter", ""))
	if oculta:
		var q := UiTema.textura_rect(card, "c_retrato_moldura_ouro", 4, 10)
		UiTema.textura_rect(q, str(_arte_ringue().get("bracket", {}).get("mystery", "ui_ringue_slot_mystery")), 2, 2)
	else:
		_retrato_ringue(card, id, 4, 10, sabe)
	var tx := 44.0
	var nome := str(f.get("name", "???")).to_upper()
	if sabe and str(f.get("name_f2", "")) != "":  # 10e2: o dono tem 2 rostos (O COBRADOR e O CREDOR): o 2º retrato ao lado do 1º e os dois nomes na linha
		var q2 := UiTema.textura_rect(card, "c_retrato_moldura", 42, 10)
		q2.name = "RetratoFase2"
		var inf2: Dictionary = UiTema.manifest().get("by_data_id", {}).get(id, {})
		UiTema.textura_rect(q2, str(inf2.get("portrait_f2", "")), 2, 2)
		tx = 82.0
		nome += " / " + str(f.get("name_f2", "")).to_upper()
	_txt(card, nome, UiTema.INK if sabe else UiTema.G0, tx, 7.0)
	if sabe:
		_txt(card, str(f.get("nickname", "")).to_upper(), UiTema.R1, tx, 17.0)
		_txt(card, str(f.get("stamp", "")).to_upper(), UiTema.G0, tx, 27.0)
	else:
		_cadeado(card, tx, 17.0)
		var falta := str(f.get("missing_text", ""))
		if falta == "":
			falta = UiTema.txt("dossier_not_faced", "AINDA NÃO ENFRENTADO")
		_txt_quebra(card, falta.to_upper(), UiTema.R1, tx + 10.0, 17.0, w - tx - 10.0 - 6.0)
	if oculta:
		return
	var feito := bool(f.get("challenge", false))
	var cy := 41.0 if sabe else 53.0  # o texto do que falta pode ocupar 3 linhas: o desafio desce
	if feito:
		for k in 2:
			var selo := ColorRect.new()
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			selo.color = UiTema.INK if k == 0 else UiTema.Y1
			selo.position = Vector2(tx - 1.0 + float(k), cy - 3.0 + float(k))
			selo.size = Vector2(11 - 2 * k, 11 - 2 * k)
			selo.set_meta("ui_align", "ignore")
			card.add_child(selo)
	var ic := UiTema.textura_rect(card, "icon_region_black_cat_9", tx, cy - 2.0)
	ic.modulate = Color.WHITE if feito else Color(1, 1, 1, 0.3)
	_txt(card, str(f.get("challenge_text", "")).to_upper(), UiTema.INK if feito else Color(UiTema.G0, 0.55), tx + 14.0, cy)
	if sabe:
		var b := UiTema.botao(card, Rect2(w - 6.0 - 36.0, 6.0, 36, 16), "c_btn_papel_normal")
		UiTema.botao_conteudo(b, UiTema.txt("hideout_read", "LER"), UiTema.INK)
		b.pressed.connect(func() -> void:
			sfx.foco()
			ficha_pedida.emit(id))


# ---------------------------------------------------------------- 10d1: página NÃO CONSTA (Dossiê do torneio secreto)
const ALT_FICHA_S := 52.0
## Uma ficha por vencido (`esconderijo().secret`, só quem já caiu: nada de "???"), no molde das fichas do Ringue. À esquerda o recorte do
## jornal da última ficha. A 10d2 só acrescenta a ficha do ciborgue na lista de dados: esta página não muda.
func _montar_secreto() -> void:
	_compacto = false
	var fichas: Array = _d.get("secret", [])
	_cabecalho(UiTema.txt("secret_tourney_name", "TORNEIO DO NÃO CONSTA"), COL_E)
	_cabecalho(UiTema.txt("hideout_dossier_title", "DOSSIÊ"), COL_D)
	var y := Y0
	var ey := Y0
	for f in fichas:
		_ficha_ringue(f, COL_D, y, LARG_D, ALT_FICHA_S)
		y += ALT_FICHA_S + 2.0 + GAP
		var recorte := str(f.get("clipping", "")).to_upper()
		if recorte != "":
			var n := _n_linhas(recorte, LARG_E - 12.0)
			var card := _cartao(COL_E, ey, LARG_E, 9.0 * float(n) + 12.0)
			_txt_quebra(card, recorte, UiTema.INK, 6.0, 6.0, LARG_E - 12.0)
			ey += 9.0 * float(n) + 12.0 + 2.0 + GAP
	# 10e2: o verso da ficha de inscrição (a letra miúda da alma), pregado na coluna da esquerda desde a vitória sobre o Vigia
	var verso: Dictionary = GameState.verso_da_ficha()
	if bool(verso.get("visible", false)) and str(verso.get("text", "")) != "":
		var info_v: Dictionary = UiTema.sprite("secret_ficha_verso")
		var fs: Array = info_v.get("frame_size", [128, 88])
		var vx := COL_E + roundf((LARG_E - float(fs[0])) / 2.0)
		var papel := UiTema.textura_rect(_pagina, "secret_ficha_verso", vx, ey + 2.0)
		papel.name = "VersoDaFicha"
		var fp: Array = info_v.get("fine_print_rect", [10, 52, 108, 26])
		var lv := UiTema.rotulo(papel, str(verso.text).to_upper(), UiTema.BR1, float(fp[0]) - 4.0, float(fp[1]) - 1.0, float(fp[2]) + 8.0, HORIZONTAL_ALIGNMENT_LEFT, false)
		lv.size.y = float(fp[3]) + 4.0
		lv.add_theme_constant_override("line_spacing", -3)
		UiTema.alinhar_motivo(lv, "left", "letra miúda do verso da ficha: texto corrido à esquerda dentro do retângulo fine_print_rect do sprite")


# ---------------------------------------------------------------- 10a: página CHAVE MUNDIAL
const ALT_MUNDO := 68.0
const ALT_MUNDO_TRANC := 52.0
const Y_CAPI := 240.0
const POSES_CAPI := {"normal": 0, "susto": 1, "bebendo": 2, "pensando": 3, "costas": 4}
## Que pose do busto combina com cada fala (as sugestões do Diretor de Arte).
const POSE_DA_FALA := {"first": "susto", "loss": "susto", "empty": "bebendo", "win_2": "bebendo", "boss_clue": "pensando", "album": "pensando"}


func _arte_mundo() -> Dictionary:
	var r = UiTema.manifest().get("by_data_id", {}).get("chave_mundial", {})
	return r if r is Dictionary else {}


func _montar_mundo() -> void:
	_compacto = false
	var w: Dictionary = _d.get("world", {})
	_cabecalho(UiTema.txt("hideout_board_title", "ESTA NOITE"), COL_E)
	var titulo := UiTema.txt("world_name", "CHAVE MUNDIAL")
	var chip := _chip(_pagina, titulo, COL_D, 28.0)
	var icone := str(_arte_mundo().get("key_icon_9", ""))
	if icone != "" and not UiTema.sprite(icone).is_empty():
		UiTema.textura_rect(_pagina, icone, COL_D + chip.size.x + 4.0, 30.0)
	var y := Y0
	var n := 0
	for c in _d.get("board", []):
		if str(c.get("night", "")) != "world":
			continue
		n += 1
		if bool(c.get("challenge_only", false)):
			y += _cartao_desafio(c, y) + GAP
		elif bool(c.get("locked", false)):
			y += (_cartao_final_trancado(c, y) if bool(c.get("final", false)) else _cartao_mundo_trancado(c, y)) + GAP
		else:
			y += _cartao_mundo(c, y) + GAP
	if n == 0:  # a chave está aberta, mas nada a fazer agora
		var card := _cartao(COL_E, y, LARG_E, ALT_SUSTO + 8.0)
		var l := UiTema.rotulo_centrado(card, UiTema.area_nove("c_cartao", Vector2(LARG_E, ALT_SUSTO + 10.0)), UiTema.txt("world_open", "A CHAVE ESPERA").to_upper(), UiTema.G0, 1, false, "center_h")
		l.set_meta("ui_texto_dinamico", true)
	_montar_chave_mundo(w)
	_montar_capivarao(w)


## Panfletos das vagas de pista (cheio = pista ganha, tracejado = a que falta), com o rótulo à esquerda, colados na direita do cartão.
func _pistas_do_cartao(card: Control, c: Dictionary, gy: float) -> void:
	var cheio := UiTema.sprite("icon_world_clue_9")
	var vazio := UiTema.sprite("icon_world_clue_empty_9")
	var vagas := int(c.get("clues_max", 2))
	var n := int(c.get("clues", 0))
	var gx := LARG_E - 6.0
	if not cheio.is_empty() and not vazio.is_empty():
		gx -= float(vagas) * 12.0 - 3.0
		for i in vagas:
			UiTema.textura_rect(card, "icon_world_clue_9" if i < n else "icon_world_clue_empty_9", gx + float(i) * 12.0, gy - 1.0)
		gx -= 6.0
	var l := _txt(card, UiTema.txt("world_dossier_clue", "PISTA DO CAPIVARÃO:").to_upper(), UiTema.G0, 0.0, gy)
	UiTema.fixar_direita(l, gx, "rótulo das vagas de pista: termina onde começam os panfletos, na direita do cartão")


func _cartao_mundo(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_MUNDO)
	var revenge := bool(c.get("revenge", false))
	var sabe := bool(c.get("known", false))
	var lutador := str(c.get("fighter", ""))
	_retrato_ringue(card, lutador, 6, 16, sabe, true)
	var x := 48.0
	var rotulo := UiTema.txt("hideout_kind_revenge", "REVANCHE") if revenge else (str(c.get("card_title", "")) if bool(c.get("final", false)) else UiTema.txt("hideout_kind_world", "CHAVE"))  # 10c1: CAPÍTULO FINAL
	if revenge:
		_carimbo(card, rotulo, x, 6.0)
	else:
		_chip(card, rotulo, x, 6)
	var larg_marca := UiTema.largura_visivel(rotulo) + 14.0
	var nome := str(c.get("nickname", "")) if sabe else str(c.get("name", ""))
	_txt(card, nome.to_upper(), UiTema.INK, x + roundf(larg_marca) + 6.0, 10.0 if not revenge else 12.0)
	var perfil := str(c.get("profile", "")).to_upper()
	_txt(card, perfil, UiTema.G0, x, 29.0)
	_passiva_linha(card, c.get("passive", {}), x + UiTema.largura(perfil) + 8.0, 29.0)
	_txt(card, str(c.get("challenge_text", "")).to_upper(), UiTema.R1, x, 41.0)
	var ic := str(_arte_mundo().get("key_icon_9", ""))
	if not bool(c.get("final", false)):  # o capítulo final não é degrau da chave: sem "DEGRAU n DE 3"
		if ic != "" and not UiTema.sprite(ic).is_empty():
			UiTema.textura_rect(card, ic, x, 52.0)
		UiTema.alinhar(_txt(card, str(c.get("steps_text", "")).to_upper(), UiTema.G0, x + 12.0, 53.0), "left")
	_pistas_do_cartao(card, c, 53.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 24.0, true, func() -> void: ir_pedido.emit("world", lutador))
	return ALT_MUNDO + 2.0


func _cartao_mundo_trancado(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, ALT_MUNDO_TRANC)
	var chip := _chip(card, UiTema.txt("hideout_kind_world", "CHAVE"), 6, 5)
	var ic := str(_arte_mundo().get("key_icon_9", ""))
	var x := 6.0 + chip.size.x + 6.0
	if ic != "" and not UiTema.sprite(ic).is_empty():
		UiTema.textura_rect(card, ic, x, 6.0)
		x += 12.0
	_txt(card, UiTema.txt("world_name", "CHAVE MUNDIAL").to_upper(), UiTema.G0, x, 8.0)
	if bool(_d.get("world", {}).get("closed", false)):  # QA B4: chave feita, nada a fazer: sem aviso de lugar e sem IR cinza
		_txt_quebra(card, UiTema.txt("world_closed_card", "CHAVE COMPLETA").to_upper(), UiTema.G0, 6.0, 23.0, 240.0)
		return ALT_MUNDO_TRANC + 2.0
	_cadeado(card, 6.0, 23.0)
	_txt_quebra(card, str(c.get("missing_text", "")).to_upper(), UiTema.R1, 18.0, 23.0, 224.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 6.0, false, func() -> void: pass)
	return ALT_MUNDO_TRANC + 2.0


## 10c1: o cartão CAPÍTULO FINAL trancado: chip, o nome escondido e "TEM UMA LUZ NO CÉU" com o cadeado; IR apagado.
func _cartao_final_trancado(c: Dictionary, y: float) -> float:
	var card := _cartao(COL_E, y, LARG_E, 36.0)
	var chip := _chip(card, str(c.get("card_title", "")), 6, 5)
	_txt(card, UiTema.txt("fighter_name_hidden", "???"), UiTema.G0, 6.0 + chip.size.x + 6.0, 8.0)
	_cadeado(card, 6.0, 23.0)
	_txt_quebra(card, str(c.get("missing_text", "")).to_upper(), UiTema.R1, 18.0, 23.0, 224.0)
	_botao_ir(card, LARG_E - 6.0 - 40.0, 6.0, false, func() -> void: pass)
	return 36.0 + 2.0


## 10c1: o quadro de cortiça do CAPÍTULO FINAL (arte pronta 300x160, o disco e o desenho do cone) no lugar da chave de 3 degraus: o título e a linha de baixo vão
## escritos na etiqueta em branco (`label_rect`). Trancado, a cortiça fica apagada.
func _montar_quadro_final(c: Dictionary) -> void:
	var arte := str(c.get("card_art", ""))
	if arte == "" or UiTema.sprite(arte).is_empty():
		return
	var x0 := COL_D + roundf((LARG_D - 300.0) / 2.0)
	var base := UiTema.textura_rect(_pagina, arte, x0, Y0)
	UiTema.ignorar(base, "quadro de arte pronta (300x160) com a etiqueta em posição fixa do manifest")
	var trancado := bool(c.get("locked", false))
	if trancado:
		base.modulate = Color(0.55, 0.55, 0.6)
	var lr: Array = UiTema.sprite(arte).get("label_rect", [10, 10, 136, 30])
	var area := Rect2(float(lr[0]), float(lr[1]), float(lr[2]), float(lr[3]))
	var titulo := UiTema.rotulo(base, str(c.get("card_title", "")).to_upper(), UiTema.INK, area.position.x + 4.0, area.position.y + 4.0, area.size.x - 8.0, HORIZONTAL_ALIGNMENT_CENTER, false)
	titulo.set_meta("ui_texto_dinamico", true)
	UiTema.ignorar(titulo, "título escrito na etiqueta do quadro (a arte define o retângulo)", true)
	var sub := UiTema.rotulo(base, str(c.get("card_subtitle", "")).to_upper(), UiTema.R1, area.position.x + 4.0, area.position.y + 16.0, area.size.x - 8.0, HORIZONTAL_ALIGNMENT_CENTER, false)
	sub.set_meta("ui_texto_dinamico", true)
	UiTema.ignorar(sub, "linha de baixo escrita na etiqueta do quadro (a arte define o retângulo)", true)


## A chave de 3 degraus (arte `ui_world_bracket` 300x160, o 3º é o "???" da 10b): retrato, VENCIDO, cadeado, degrau atual dourado e a plaquinha.
func _montar_chave_mundo(w: Dictionary) -> void:
	for c in _d.get("board", []):  # 10c1: com o CAPÍTULO FINAL no quadro, a cortiça dele ocupa o lugar da chave (já vencida)
		if bool(c.get("final", false)):
			_montar_quadro_final(c)
			return
	var arte := _arte_mundo()
	var br: Dictionary = arte.get("bracket", {})
	if br.is_empty() or UiTema.sprite(str(br.get("sprite", ""))).is_empty():
		return
	var x0 := COL_D + roundf((LARG_D - 300.0) / 2.0)
	var y0 := Y0
	var base := UiTema.textura_rect(_pagina, str(br.sprite), x0, y0)
	UiTema.ignorar(base, "quadro de arte pronta (300x160) com vagas em posições fixas do manifest")
	var key: Array = w.get("key", [])
	var dossie: Array = w.get("dossier", [])
	var slots: Array = br.get("slots", [])
	var po: Array = br.get("portrait_offset", [2, 2])
	var wo: Array = br.get("won_offset", [-6, 0])
	var no: Array = br.get("name_plate_offset", [-17, 39])
	var ns: Array = br.get("name_plate_size", [70, 11])
	var trancada := bool(w.get("locked", false))
	for i in mini(3, slots.size()):
		var sl := Vector2(float(slots[i][0]) + x0, float(slots[i][1]) + y0)
		var k: Dictionary = key[i] if i < key.size() else {}
		var estado := str(k.get("state", "hidden" if i == 2 else "next"))
		if bool(k.get("hidden", false)):
			estado = "hidden"
		var spr := ""
		match estado:
			"won":
				spr = str(k.get("portrait", ""))
			"hidden":
				spr = str(br.get("mystery", ""))
			_:
				spr = str(k.get("silhouette", ""))
		if spr != "" and not UiTema.sprite(spr).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, spr, sl.x + float(po[0]), sl.y + float(po[1])), "retrato dentro da vaga fixa da chave")
		var sobre := str(br.get("won_overlay", ""))
		if estado == "won" and not UiTema.sprite(sobre).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, sobre, sl.x + float(wo[0]), sl.y + float(wo[1])), "carimbo VENCIDO sobre a vaga")
		var tranc := estado == "next" or (trancada and estado != "hidden")
		if tranc and not UiTema.sprite(str(br.get("lock_overlay", ""))).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, str(br.lock_overlay), sl.x, sl.y), "cadeado sobre a vaga")
		var ovs: Array = br.get("current_overlays", [])
		if estado == "current" and not trancada and i < ovs.size() and not UiTema.sprite(str(ovs[i])).is_empty():
			UiTema.ignorar(UiTema.textura_rect(_pagina, str(ovs[i]), x0, y0), "moldura e rótulo dourados do degrau atual (arte pronta 300x160)")
		var nome := "???"
		if estado == "won" and i < dossie.size():
			nome = str(dossie[i].get("name", "???")).get_slice(" ", 0)
		var pr := Rect2(sl.x + float(no[0]), sl.y + float(no[1]), float(ns[0]), float(ns[1]))
		var plaq := UiTema.nine_patch(_pagina, "c_chip", pr)
		plaq.set_meta("ui_fundo_escuro", true)
		UiTema.rotulo_centrado(plaq, UiTema.area_nove("c_chip", pr.size), nome.to_upper(), UiTema.CREAM)
	var texto := ""
	if trancada:
		texto = str(w.get("missing_text", ""))
	elif bool(w.get("closed", false)):
		texto = UiTema.txt("world_champ_hidden", "")
	if texto != "":
		var card := _cartao(COL_D, Y0 + 166.0, LARG_D, 24.0)
		var l := UiTema.rotulo_centrado(card, UiTema.area_nove("c_cartao", Vector2(LARG_D, 26.0)), texto.to_upper(), UiTema.G0, 1, false, "center_h")
		l.set_meta("ui_texto_dinamico", true)


## Busto do Capivarão com a fala devida (escreve letra a letra; o clique termina) e o botão do ÁLBUM.
func _montar_capivarao(w: Dictionary) -> void:
	var arte := _arte_mundo()
	var ally: Dictionary = w.get("ally", {})
	var id := str(ally.get("line_id", ""))
	var texto := str(ally.get("line", ""))
	if id == "":
		var fa: Dictionary = GameState.capivarao_fala_album()
		if not fa.is_empty():
			id = "album"
			texto = str(fa.get("text", ""))
	if id == "":
		id = "empty"
		texto = GameState.capivarao_fala_texto("empty")
	elif id != "album":
		GameState.capivarao_fala_dita(id)  # a UI mostrou: grava como dita
	var qf := str(arte.get("bust_frame", ""))
	if qf != "" and not UiTema.sprite(qf).is_empty():
		UiTema.ignorar(UiTema.textura_rect(_pagina, qf, 12.0, Y_CAPI), "retalho de cortiça atrás do busto (arte pronta 72x72)")
	var bust := str(arte.get("bust", ""))
	if bust != "" and not UiTema.sprite(bust).is_empty():
		var a := AnimSprite.new()
		a.definir(bust)
		a.position = Vector2(16.0, Y_CAPI + 4.0)
		_pagina.add_child(a)
		a.parar(int(POSES_CAPI.get(str(POSE_DA_FALA.get(id, "normal")), 0)))
		UiTema.ignorar(a, "busto do Capivarão (arte pronta 64x64) dentro da moldura de cortiça")
	var card := _cartao(92.0, Y_CAPI + 4.0, 396.0, 60.0)
	var chip := _chip(card, UiTema.txt("capi_name", "CAPIVARÃO"), 6, 6)
	chip.set_meta("ui_pos", "left")
	var l := _txt_quebra(card, texto.to_upper(), UiTema.INK, 6.0, 26.0, 380.0)
	_fala_label = l
	var total := l.text.length()
	l.visible_characters = 0
	_fala_tween = create_tween()
	_fala_tween.tween_property(l, "visible_characters", total, 0.03 * float(total))
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and _fala_label != null:
			if _fala_tween != null and _fala_tween.is_valid():
				_fala_tween.kill()
			_fala_label.visible_characters = -1)
	if not (w.get("cover", {}) as Dictionary).is_empty():
		var b := UiTema.botao(_pagina, Rect2(500.0, Y_CAPI + 20.0, 128.0, 28.0), "c_btn_foco")
		UiTema.botao_conteudo(b, UiTema.txt("hideout_album", "ÁLBUM"), UiTema.CREAM, 1, str(arte.get("album_icon", "")), 4.0)
		b.pressed.connect(func() -> void:
			sfx.foco()
			album_pedido.emit())


# ---------------------------------------------------------------- prateleira de troféus
func _montar_prateleira() -> void:
	var altura := 70.0 if _trofeus().size() >= 8 else 56.0  # 10e2: com 8 lugares a lista de nomes ganha 4 linhas
	var card := _cartao(12, Y_PRATELEIRA, 616, altura)
	var chip := _chip(card, UiTema.txt("hideout_shelf_title", "TROFÉUS"), 6, 6)
	var tem: Array = _trofeus()
	var nomes: Array = []
	for t in tem:
		if str(t.get("state", "empty")) != "empty" and str(t.get("name", "")) != "":
			nomes.append(str(t.name).to_upper())
	if nomes.is_empty():
		var l := _txt(card, UiTema.txt("hideout_shelf_empty", "AINDA VAZIA"), UiTema.G0, 6, 32.0)
		UiTema.alinhar(l, "left")  # embaixo do chip TROFÉUS, colada na esquerda
	else:
		_txt_quebra(card, "\n".join(nomes) if nomes.size() <= 2 else ", ".join(nomes), UiTema.G0, 6, 26.0, 228.0)  # 8b4: um nome por linha, nichos mais à direita (10c1: com 4 lugares a linha larga ganha folga)
	# 4 lugares (nicho ink com o filete de cima em d2), no meio da prateleira; o troféu fica em (10,7) do nicho.
	var n := maxi(4, tem.size())  # 10d1: 5 lugares com o troféu do urso
	var w := 64.0
	var gap := 12.0
	if n >= 6:
		w = 56.0  # 10d2: com 6 lugares os nichos encolhem e ficam colados à direita, para os 3 nomes caberem na esquerda
		gap = 6.0
	if n >= 8:
		w = 44.0  # 10e2: com 8 lugares (o troféu do dono) os nichos têm a largura do troféu e quase se encostam
		gap = 2.0
	elif n >= 7:
		w = 48.0  # 10e1: com 7 lugares (o troféu do Vigia) os nichos encolhem de novo; o troféu de 44 px ainda cabe
		gap = 4.0
	var larg_nichos := float(n) * w + float(n - 1) * gap
	var x0 := roundf((616.0 - larg_nichos) / 2.0)
	if not nomes.is_empty():
		x0 = roundf(190.0 + (610.0 - 190.0 - larg_nichos) / 2.0)  # no espaço à direita dos nomes
		if n >= 6:
			x0 = roundf(610.0 - larg_nichos)
	for i in n:
		var nicho := ColorRect.new()
		nicho.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nicho.color = UiTema.INK
		nicho.position = Vector2(x0 + float(i) * (w + gap), 9.0 + roundf((altura - 56.0) / 2.0))
		nicho.size = Vector2(w, 38)
		nicho.set_meta("ui_fundo_escuro", true)
		card.add_child(nicho)
		var luz := ColorRect.new()
		luz.mouse_filter = Control.MOUSE_FILTER_IGNORE
		luz.color = UiTema.D2
		luz.size = Vector2(w, 1)
		nicho.add_child(luz)
		var t: Dictionary = tem[i] if i < tem.size() else {}
		var spr := str(t.get("sprite", ""))
		if str(t.get("state", "empty")) != "empty" and spr != "" and not UiTema.sprite(spr).is_empty():
			var img := UiTema.textura_rect(nicho, spr, roundf((w - 44.0) / 2.0), 7)
			if str(t.state) == "rare":
				_piscar_raro(img, spr)
	chip.visible = true


## 10b: a prateleira do estado + o troféu do chefe da chave mundial (a cartola do Cornélio, lugar 2) quando o estado ainda não o lista: ele sai da ficha
## da chave (venceu / desafio) e da configuração do lutador. Só preenche um lugar vazio.
func _trofeus() -> Array:
	var tem: Array = (_d.get("trophies", []) as Array).duplicate(true)
	var fichas: Array = _d.get("world", {}).get("dossier", []) if _d.get("world", {}) is Dictionary else []
	for b in (GameState.ronda_cfg.noites.get("world", {}).get("fighters", []) as Array):
		var tr: Variant = b.get("trophy", {})
		if not (tr is Dictionary) or (tr as Dictionary).is_empty() or bool(b.get("hidden", false)):
			continue
		var slot := int(tr.get("slot", -1))
		if slot < 0 or slot >= tem.size() or str((tem[slot] as Dictionary).get("state", "empty")) != "empty":
			continue
		for f in fichas:
			if str(f.get("fighter", "")) == str(b.id) and int(f.get("won", 0)) > 0:
				var raro := bool(f.get("challenge", false))
				tem[slot] = {"slot": slot, "id": str(tr.get("id", "")), "state": "rare" if raro else "normal",
					"sprite": str(tr.get("sprite_rare" if raro else "sprite", "")), "name": UiTema.txt(str(tr.get("name_rare" if raro else "name", "")), "")}
	# 10d1: a PERNA DE BANCO do urso (comum ou assinada) ganha o 5º lugar da prateleira; só depois de vencido.
	var secretos: Dictionary = GameState.trofeus_secretos()
	var lista_s: Array = secretos.get("items", [secretos]) if not secretos.is_empty() else []  # 10d2: o urso e A PRENSA (o 6º lugar), na ordem da escada
	for urso in lista_s:
		if not bool(urso.get("common", false)):
			continue
		var rara := bool(urso.get("rare", false))
		var nm := str(urso.get("name_rare" if rara else "name", ""))
		tem.append({"slot": tem.size(), "id": str(urso.get("id", "")), "state": "rare" if rara else "normal",
			"sprite": str(urso.get("sprite_rare" if rara else "sprite", "")), "name": UiTema.txt(nm, nm)})
	return tem


## O capacete raro pisca: a lâmpada fraca por um instante a cada ~2 s (só se a arte do quadro fraco existir).
func _piscar_raro(img: TextureRect, spr: String) -> void:
	var fraco := spr + "_dim"
	if UiTema.sprite(fraco).is_empty():
		return
	var aceso: Texture2D = img.texture
	var apagado: Texture2D = UiTema.textura(fraco)
	var tw := img.create_tween().set_loops()
	tw.tween_interval(1.9)
	tw.tween_callback(func() -> void: img.texture = apagado)
	tw.tween_interval(0.15)
	tw.tween_callback(func() -> void: img.texture = aceso)
