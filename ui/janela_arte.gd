class_name JanelaArte
extends JanelaBase
## Janela "QUE TIPO DE LUTADOR VOCÊ QUER SER?" (Fase 5): as duas artes lado a lado, cada uma com o ícone do aparelho, o nome,
## a frase de tom (`tagline`), a regra em número (`rule_text`), a passiva de luta (`art_card_*_fight`, 3 linhas), "VALE A CARREIRA INTEIRA" e o
## botão ESCOLHER. Abre na 1ª chegada à academia, no começo de toda carreira (com as artes liberadas) e ao reabrir o jogo sem
## ter escolhido (`GameState.escolha_arte_pendente()`). Sem X: enquanto não escolhe, o jogo fica travado. 1 clique escolhe
## (no botão ESCOLHER ou em qualquer ponto do cartão). A arte da carreira anterior vem com a borda dourada e o selo
## "ÚLTIMA: BOXE". Só lê `artes_para_escolha()` e chama `escolher_arte()`; nenhuma regra aqui.
## Geometria: manifest.by_data_id.art_window (janela 420x268 em 110,34; 2 cartões de 190x220).

signal escolheu(arte: String)

# 7b2: cada cartão ganhou as 2 opções de passiva (1ª e 2ª) e ficou mais alto (190x288); a janela cresce junto e continua no meio (14..346).
const JANELA := Rect2(110, 14, 420, 332)
const CARTOES := [Rect2(124, 48, 190, 288), Rect2(326, 48, 190, 288)]
# 7b1: com a 3ª arte (Muay Thai) os 3 cartões de 190x220 ficam lado a lado numa janela mais larga (604 px, margem 11 px dos dois lados).
const JANELA_3 := Rect2(18, 14, 604, 332)
const CARTOES_3 := [Rect2(29, 48, 190, 288), Rect2(225, 48, 190, 288), Rect2(421, 48, 190, 288)]
# 7b2: as 2 caixas de passiva dentro do cartão (coordenadas do cartão).
const OPC_X := 6.0
const OPC_LARG := 178.0
const OPC_ALT := 52.0
const OPC_Y := [138.0, 194.0]
const LARG_BOTAO := 120.0
const ALT_BOTAO := 20.0
# 9a2: o cartão compacto (sem a ilustração) com a fileira da 2ª arte; coordenadas do cartão.
const C_TAGLINE_Y := 28.0
const C_REGRA_Y := 50.0
const C_OPC_Y := [74.0, 128.0]
const C_VALE_Y := 183.0
const SEG_TITULO_Y := 194.0
const SEG_DICA_Y := 209.0
const SEG_LINHA_Y := [221.0, 240.0]
const SEG_ALT := 17.0
# 10c2: com a 3ª escolha (O LENÇOL, o capuz) a fileira ganha uma linha e a janela inteira cresce 20 px (continua no meio: 4 px de sobra em cima e embaixo).
const SEG_LINHA_Y3 := [221.0, 240.0, 259.0]
const MAIS_ALTA := 20.0
const JANELA_L := Rect2(110, 4, 420, 352)
const CARTOES_L := [Rect2(124, 38, 190, 308), Rect2(326, 38, 190, 308)]
const JANELA_3L := Rect2(18, 4, 604, 352)
const CARTOES_3L := [Rect2(29, 38, 190, 308), Rect2(225, 38, 190, 308), Rect2(421, 38, 190, 308)]

var sfx: Sfx
var _cartoes: Array[Dictionary] = []  # {id, area, fundo, ultima, container, botao, hover}
var _escolhida := ""
var _sel: Dictionary = {}  # arte -> passiva marcada (1 ou 2); a que vale quando o cartão é clicado
var _opcoes: Dictionary = {}  # arte -> [{n, borda, fundo, botao, nome, estrela, trancada, cor}]
var _t := 0.0
# 9a2: fileira "2ª ARTE (PLANO B)" (só com o nó lin_mentor). Sem a ilustração do aparelho o cartão ganha 58 px para ela.
var _com_segunda := false
var _tres_linhas := false  # 10c2: algum cartão tem 3 opções de 2ª arte (as 2 de sempre + O LENÇOL): todos os cartões ficam mais altos
var _seg: Dictionary = {}  # arte principal -> id da 2ª arte marcada ("" = NENHUMA)
var _seg_opcoes: Dictionary = {}  # arte principal -> [{id, borda, fundo, nome, cor, botao}] (id "" = NENHUMA)


func abrir_com() -> void:
	sfx = Sfx.new()
	add_child(sfx)
	var artes: Array = GameState.artes_para_escolha()
	_com_segunda = GameState.segunda_arte_liberada()
	_tres_linhas = false
	if _com_segunda:
		for a in artes:
			if GameState.segundas_artes_para(str(a.id)).size() >= 3:
				_tres_linhas = true
	var info: Dictionary = UiTema.manifest().get("by_data_id", {}).get("art_window", {})
	var tres := artes.size() >= 3
	var janela := JANELA_3 if tres else JANELA
	var posicoes: Array = CARTOES_3 if tres else CARTOES
	if _tres_linhas:
		janela = JANELA_3L if tres else JANELA_L
		posicoes = CARTOES_3L if tres else CARTOES_L
	moldura("ui_window", janela)
	faixa_titulo("retire", Rect2(janela.position.x + 6.0, janela.position.y + 6.0, janela.size.x - 12.0, 16), UiTema.txt("art_title", "QUE TIPO DE LUTADOR VOCÊ QUER SER?"))
	UiTema.rotulo_centro(painel, GameState.subtitulo_escolha_arte().to_upper(), UiTema.G3, 320.0, janela.position.y + 22.0)
	# Camadas: fundos dos cartões, a área clicável de cada cartão e, por cima, o conteúdo (rótulos e botões ESCOLHER).
	var fundos := Control.new()
	fundos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundos.size = TELA
	painel.add_child(fundos)
	var cliques := Control.new()
	cliques.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cliques.size = TELA
	UiTema.fileira_livre(cliques, "os cartões (2 ou 3) ficam lado a lado e a área clicável de cada um tem o tamanho do cartão")
	painel.add_child(cliques)
	var conteudo := Control.new()
	conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteudo.size = TELA
	painel.add_child(conteudo)
	var n := mini(artes.size(), posicoes.size())
	# Com uma arte só (não acontece hoje) o cartão fica no meio da janela.
	for i in n:
		var r: Rect2 = posicoes[i]
		if n == 1:
			r.position.x = 320.0 - r.size.x / 2.0
		_cartoes.append(_montar_cartao(artes[i], r, fundos, cliques, conteudo, info))
	animar_entrada()
	# Os cartões entram um depois do outro (pop de baixo para cima).
	for i in _cartoes.size():
		var c: Control = _cartoes[i].container
		var f: Control = _cartoes[i].fundo
		var y0 := c.position.y
		c.modulate.a = 0.0
		f.modulate.a = 0.0
		c.position.y = y0 + 8.0
		f.position.y += 8.0
		var tw := create_tween().set_parallel(true)
		tw.tween_interval(0.06 * i)
		tw.chain().tween_property(c, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(f, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(c, "position:y", y0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(f, "position:y", f.position.y - 8.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _montar_cartao(arte: Dictionary, r: Rect2, fundos: Control, cliques: Control, conteudo: Control, info: Dictionary) -> Dictionary:
	var id := str(arte.id)
	var ultima := bool(arte.get("last", false))
	var por_id: Dictionary = UiTema.manifest().get("by_data_id", {}).get(id, {})
	var nome_normal := "c_cartao"  # tema C: o cartão é papel; a arte da última carreira leva o selo ÚLTIMA e o hover clareia
	var base := Control.new()  # cada cartão tem o próprio Control do tamanho dele (não é uma "janela" solta na tela cheia)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.position = r.position
	base.size = r.size
	fundos.add_child(base)
	var fundo := UiTema.nine_patch(base, nome_normal, Rect2(Vector2.ZERO, r.size))

	# Área clicável do cartão (por baixo do conteúdo: o botão ESCOLHER continua clicável por cima).
	var area := Button.new()
	area.focus_mode = Control.FOCUS_NONE
	area.flat = true
	area.position = r.position + Vector2(0, 6)  # a área clicável começa na faixa do nome: os 6 px de cima são do selo ÚLTIMA (sem botão por baixo do texto dele)
	area.size = r.size - Vector2(0, 6)
	for e in ["normal", "hover", "pressed", "disabled", "focus"]:
		area.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	area.pressed.connect(func() -> void: _escolher(id))
	cliques.add_child(area)

	# Conteúdo: um Control do tamanho do cartão (coordenadas locais do cartão).
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = r.position
	c.size = r.size
	conteudo.add_child(c)

	# Faixa do nome: ícone da arte à esquerda e o nome em 2x, centralizado na faixa.
	var cab_nome := str(por_id.get("card_header", "ui_art_card_header_" + id))
	var cab := UiTema.nine_patch(c, cab_nome, Rect2(6, 6, 178, 20))
	cab.set_meta("ui_pos", "center_h")
	cab.set_meta("ui_fundo_escuro", true)  # a faixa do nome é colorida: texto claro
	UiTema.textura_rect(cab, str(por_id.get("icon", "art_" + id)), 3, 1)
	UiTema.rotulo_centrado(cab, UiTema.area_nove(cab_nome, Vector2(178, 20)), str(arte.name).to_upper(), UiTema.WHITE, 2, false, "center_h")

	# Ilustração do aparelho (72x56) no meio do cartão. Com a 2ª arte liberada ela sai: o espaço vira a fileira do plano B.
	var dy_tag := 90.0
	var dy_regra := 114.0
	var opc_y: Array = OPC_Y
	var y_vale := 250.0
	if _com_segunda:
		dy_tag = C_TAGLINE_Y
		dy_regra = C_REGRA_Y
		opc_y = C_OPC_Y
		y_vale = C_VALE_Y
	else:
		var ilus := UiTema.textura_rect(c, str(por_id.get("card_art", "art_card_" + id)), floorf((r.size.x - 72.0) / 2.0), 28)
		ilus.set_meta("ui_pos", "center_h")

	# Textos: tagline, regra, traço de luta, "vale a carreira inteira". Cada um centralizado, até 2 linhas em 174 px.
	_texto(c, str(arte.tagline).to_upper(), UiTema.CREAM, dy_tag, r.size.x)
	_texto(c, str(arte.rule_text).to_upper(), UiTema.P2, dy_regra, r.size.x)
	# 7b2: as 2 opções de passiva (a 2ª trancada mostra o cadeado e a meta "N/3"). Clicar numa opção só a marca;
	# a arte é escolhida pelo ESCOLHER ou pelo resto do cartão, com a passiva marcada.
	var passivas: Array = arte.get("passives", [])
	_sel[id] = int(arte.get("passive_default", 1))
	_opcoes[id] = []
	for k in mini(passivas.size(), opc_y.size()):
		_opcoes[id].append(_montar_opcao(c, id, passivas[k], float(opc_y[k]), por_id))
	_pintar(id)
	_texto(c, UiTema.txt("art_whole_career", "VALE A CARREIRA INTEIRA"), UiTema.G2, y_vale, r.size.x)
	if _com_segunda:
		_montar_segunda(c, id)

	# Botão ESCOLHER, centralizado no cartão.
	var b := UiTema.botao(c, Rect2(floorf((r.size.x - LARG_BOTAO) / 2.0), 262.0 + (MAIS_ALTA if _tres_linhas else 0.0), LARG_BOTAO, ALT_BOTAO), "c_btn_foco")
	UiTema.botao_conteudo(b, UiTema.txt("art_choose", "ESCOLHER"), UiTema.CREAM, 1)
	b.set_meta("ui_pos", "center_h")
	b.pressed.connect(func() -> void: _escolher(id))

	# Selo "ÚLTIMA: BOXE" sobre a borda de cima, do lado direito.
	if ultima:
		var texto := str(arte.get("last_text", "")).to_upper()
		var w := roundf(UiTema.largura_visivel(texto)) + 10.0
		if int(w) % 2 != 0:
			w += 1.0
		var tag := UiTema.nine_patch(c, str(info.get("tag_last", "ui_art_tag_last")), Rect2(r.size.x - w - 10.0, -7, w, 13))
		var a := UiTema.area_nove("ui_art_tag_last", Vector2(w, 13))
		var l := UiTema.rotulo(tag, texto, Sala.BR0, roundf(a.position.x + (a.size.x - UiTema.largura_visivel(texto)) / 2.0),
			UiTema.y_texto(a), 0, HORIZONTAL_ALIGNMENT_LEFT, false)
		UiTema.alinhar_motivo(l, "left", "texto do selo ÚLTIMA sobre a borda do cartão")
	return {"id": id, "area": area, "fundo": fundo, "ultima": ultima, "container": c, "botao": b, "rect": r,
		"normal": nome_normal, "hover": str(info.get("card", {}).get("hover", "ui_art_card_hover")), "aceso": false}


## Uma caixa de passiva: ícone 16x16 + nome (linha de cima) e, embaixo, a frase da passiva ou, se trancada, "N/3 META" + barra.
func _montar_opcao(c: Control, id: String, p: Dictionary, y: float, por_id: Dictionary) -> Dictionary:
	var trancada := bool(p.get("locked", false))
	var cor := _cor_arte(id)
	var borda := ColorRect.new()
	borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borda.position = Vector2(OPC_X, y)
	borda.size = Vector2(OPC_LARG, OPC_ALT)
	borda.set_meta("ui_fundo_escuro", true)  # a caixa da passiva é escura (ink): texto claro dentro
	c.add_child(borda)
	var fundo := ColorRect.new()
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.position = Vector2(1, 1)
	fundo.size = Vector2(OPC_LARG - 2.0, OPC_ALT - 2.0)
	borda.add_child(fundo)
	# Ícone: a 1ª usa o ícone da arte; a 2ª, o ícone próprio (a versão cinza com cadeado enquanto trancada).
	var icone := str(por_id.get("icon", "art_" + id)) if int(p.n) == 1 else str(p.get("icon", ""))
	if trancada and icone != "":
		icone += "_locked"
	if icone != "" and not UiTema.sprite(icone).is_empty():
		UiTema.textura_rect(borda, icone, 4, 2)
	var nome := UiTema.rotulo(borda, str(p.name).to_upper(), UiTema.G2 if trancada else cor, 24, 5, 0.0, HORIZONTAL_ALIGNMENT_LEFT)
	UiTema.alinhar_motivo(nome, "left", "nome da passiva ao lado do ícone, na caixa da passiva")
	var marca: Control = null
	var texto_label: Label = null
	var largura_texto := OPC_LARG - 10.0
	if trancada:
		# Cadeado à direita do nome; embaixo a meta e a barra.
		marca = _quadro(borda, "ui_passive_lock", 9, 12, 0, OPC_LARG - 14.0, 2.0)
		var prog: Dictionary = p.get("progress", {})
		var l := UiTema.rotulo(borda, str(prog.get("text", "")).to_upper(), UiTema.Y1, 5, 21, largura_texto, HORIZONTAL_ALIGNMENT_LEFT)
		UiTema.alinhar_motivo(l, "left", "texto da passiva ao lado do ícone, na caixa da passiva")
		_barra_meta(borda, 5.0, 36.0, largura_texto, int(prog.get("n", 0)), int(prog.get("m", 3)))
	else:
		marca = _quadro(borda, "ui_passive_goal_pip", 7, 7, 0, OPC_LARG - 13.0, 5.0)
		var l := UiTema.rotulo(borda, str(p.fight_text).to_upper(), UiTema.CREAM, 5, 19, largura_texto, HORIZONTAL_ALIGNMENT_LEFT)
		UiTema.alinhar_motivo(l, "left", "texto da passiva em até 3 linhas, na caixa da passiva")
		l.size = Vector2(largura_texto, 32)
		texto_label = l
	# Botão invisível sobre a caixa: marca a opção (a trancada só treme o cadeado).
	var botao := Button.new()
	botao.focus_mode = Control.FOCUS_NONE
	botao.flat = true
	botao.position = Vector2(OPC_X, y)
	botao.size = Vector2(OPC_LARG, OPC_ALT)
	for e in ["normal", "hover", "pressed", "disabled", "focus"]:
		botao.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	var n := int(p.n)
	botao.pressed.connect(func() -> void: _marcar(id, n))
	c.add_child(botao)
	return {"n": n, "borda": borda, "fundo": fundo, "botao": botao, "nome": nome, "marca": marca, "trancada": trancada, "cor": cor, "texto": texto_label}


## 9a2: a fileira "2ª ARTE (PLANO B)" do cartão: título + NENHUMA na mesma linha, a dica e até 2 opções (retrato do mentor, a arte e
## "ENSINA: nome"). Vem marcada com a última escolha válida (`selected`); sem mentor de outra arte mostra `second_art_no_mentor`.
func _montar_segunda(c: Control, id: String) -> void:
	var opcoes: Array = GameState.segundas_artes_para(id)
	_seg[id] = ""
	for o in opcoes:
		if bool(o.get("selected", false)):
			_seg[id] = str(o.id)
	_seg_opcoes[id] = []
	var titulo := UiTema.rotulo(c, UiTema.txt("second_art_title", "2ª ARTE (PLANO B)"), UiTema.GR3, OPC_X + 2.0, SEG_TITULO_Y + 3.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT)
	UiTema.alinhar_motivo(titulo, "left", "título da fileira da 2ª arte, colado à esquerda da linha, com o chip NENHUMA à direita")
	if opcoes.is_empty():
		_texto(c, UiTema.txt("second_art_no_mentor", "NENHUM MENTOR LUTOU OUTRA ARTE"), UiTema.G2, SEG_DICA_Y + 4.0, c.size.x)
		return
	# Chip NENHUMA, encostado à direita da linha do título.
	var texto_n := UiTema.txt("second_art_none", "NENHUMA")
	var w := roundf(UiTema.largura_visivel(texto_n)) + 12.0
	if int(w) % 2 != 0:
		w += 1.0
	var chip := _caixa_segunda(c, Rect2(OPC_X + OPC_LARG - w, SEG_TITULO_Y, w, 13.0))
	var area := Rect2(1, 1, w - 2.0, 11.0)
	var nome_n := UiTema.rotulo_centrado(chip.borda, area, texto_n, UiTema.G3)
	nome_n.name = "Nenhuma"
	chip["nome"] = nome_n
	chip["id"] = ""
	chip["cor"] = UiTema.G3
	chip["botao"] = _botao_segunda(c, chip.borda, id, "")
	_seg_opcoes[id].append(chip)
	# A dica de quando o plano B entra, centrada na linha de baixo.
	# 9c1: o cartão cuja 2ª arte ajuda contra o Bento troca a dica genérica pela etiqueta "CONTRA O POSTE: {ARTE}" (só texto; não marca nada)
	var etiqueta := ""
	for o in opcoes:
		if bool(o.get("bento_tip", false)) and str(o.get("bento_tip_tag", "")) != "":
			etiqueta = "%s: %s" % [str(o.bento_tip_tag), str(o.name)]
	if etiqueta != "":
		_texto(c, etiqueta.to_upper(), UiTema.Y1, SEG_DICA_Y, c.size.x)
	else:
		_texto(c, UiTema.txt("second_art_hint", "ENTRA QUANDO TRAVAM O SEU JEITO"), UiTema.G2, SEG_DICA_Y, c.size.x)
	var linhas_y: Array = SEG_LINHA_Y3 if _tres_linhas else SEG_LINHA_Y
	for k in mini(opcoes.size(), linhas_y.size()):
		var o: Dictionary = opcoes[k]
		var linha := _caixa_segunda(c, Rect2(OPC_X, float(linhas_y[k]), OPC_LARG, SEG_ALT))
		linha["id"] = str(o.id)
		linha["cor"] = _cor_arte(str(o.id))
		linha["marca"] = _quadro(linha.borda, "ui_passive_goal_pip", 7, 7, 0, 4.0, 6.0)
		BustoMentor.rect(linha.borda, str(o.get("mentor_kind", "disciple")), int(o.get("mentor_campaign", 0)), o.get("mentor_look", null), 14.0, 1.0, 0.5)
		# Uma linha só: retrato do mentor, o nome da arte à esquerda e "ENSINA: nome" encostado à direita (centrados na altura da opção).
		var area_l := Rect2(0, 0, OPC_LARG, SEG_ALT)
		var nome := UiTema.rotulo(linha.borda, str(o.name).to_upper(), linha.cor, 32.0, UiTema.y_texto(area_l), 0.0, HORIZONTAL_ALIGNMENT_LEFT)
		UiTema.alinhar_motivo(nome, "left", "nome da 2ª arte ao lado do retrato do mentor, na linha da opção")
		var texto_e := str(o.taught_by).to_upper()
		var ensina := UiTema.rotulo(linha.borda, texto_e, UiTema.G3, OPC_LARG / 2.0, UiTema.y_texto(area_l), OPC_LARG / 2.0 - 6.0, HORIZONTAL_ALIGNMENT_RIGHT)
		UiTema.alinhar_motivo(ensina, "right", "quem ensina, encostado à direita na linha da opção")
		# 10c2: nome longo + "ENSINA: O CAPUZ" não cabem lado a lado com folga: sobra só o professor ("O CAPUZ"), sem o prefixo
		if 32.0 + float(UiTema.largura(nome.text)) + 8.0 + float(UiTema.largura(texto_e)) > OPC_LARG - 6.0 and ": " in texto_e:
			ensina.text = texto_e.get_slice(": ", 1)
		linha["ensina"] = ensina
		linha["nome"] = nome
		linha["botao"] = _botao_segunda(c, linha.borda, id, str(o.id))
		_seg_opcoes[id].append(linha)
	_pintar_segunda(id)


## Caixa de uma opção da 2ª arte: borda 1 px + fundo escuro (o texto dentro é claro). Devolve {borda, fundo}.
func _caixa_segunda(c: Control, r: Rect2) -> Dictionary:
	var borda := ColorRect.new()
	borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	borda.position = r.position
	borda.size = r.size
	borda.set_meta("ui_fundo_escuro", true)
	c.add_child(borda)
	var fundo := ColorRect.new()
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.position = Vector2(1, 1)
	fundo.size = r.size - Vector2(2, 2)
	borda.add_child(fundo)
	return {"borda": borda, "fundo": fundo}


func _botao_segunda(c: Control, sobre: Control, id: String, segunda: String) -> Button:
	var botao := Button.new()
	botao.focus_mode = Control.FOCUS_NONE
	botao.flat = true
	botao.position = sobre.position
	botao.size = sobre.size
	for e in ["normal", "hover", "pressed", "disabled", "focus"]:
		botao.add_theme_stylebox_override(e, StyleBoxEmpty.new())
	botao.set_meta("segunda", segunda)
	botao.pressed.connect(func() -> void: _marcar_segunda(id, segunda))
	c.add_child(botao)
	return botao


## Quadro `q` de uma folha horizontal (cada quadro lw x lh).
func _quadro(pai: Control, nome: String, lw: int, lh: int, q: int, x: float, y: float) -> Control:
	if UiTema.sprite(nome).is_empty():
		var cr := ColorRect.new()
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cr.color = UiTema.Y2
		cr.position = Vector2(x, y)
		cr.size = Vector2(lw, lh)
		pai.add_child(cr)
		return cr
	var t := TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var at := AtlasTexture.new()
	at.atlas = UiTema.textura(nome)
	at.region = Rect2(float(lw * q), 0, lw, lh)
	t.texture = at
	t.stretch_mode = TextureRect.STRETCH_KEEP
	t.position = Vector2(x, y)
	t.size = Vector2(lw, lh)
	UiTema.ignorar(t, "quadro de folha de sprites (pip/cadeado) em posição livre dentro da caixa da passiva")
	pai.add_child(t)
	return t


static func _definir_quadro(t: Control, lw: int, q: int) -> void:
	if t is TextureRect and (t as TextureRect).texture is AtlasTexture:
		var at := (t as TextureRect).texture as AtlasTexture
		at.region = Rect2(float(lw * q), at.region.position.y, at.region.size.x, at.region.size.y)


## Barra da meta: moldura 9-slice + enchimento (n/m do interior) + uma divisória em cada 1/m.
func _barra_meta(pai: Control, x: float, y: float, larg: float, n: int, m: int) -> void:
	var interior := larg - 4.0
	if not UiTema.sprite("ui_passive_progress_bar").is_empty():
		UiTema.ignorar(UiTema.nine_patch(pai, "ui_passive_progress_bar", Rect2(x, y, larg, 8)), "moldura da barra de meta, em posição livre dentro da caixa da passiva")
	else:
		var q := ColorRect.new()
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		q.color = UiTema.D2
		q.position = Vector2(x, y)
		q.size = Vector2(larg, 8)
		pai.add_child(q)
	var w := roundf(interior * float(n) / float(maxi(m, 1)))
	if w >= 1.0:
		var t := TextureRect.new()
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not UiTema.sprite("ui_passive_progress_fill").is_empty():
			var at := AtlasTexture.new()
			at.atlas = UiTema.textura("ui_passive_progress_fill")
			at.region = Rect2(4.0 if n >= m else 0.0, 0, 4, 4)
			t.texture = at
		else:
			var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
			img.fill(UiTema.Y2)
			t.texture = ImageTexture.create_from_image(img)
		t.stretch_mode = TextureRect.STRETCH_TILE
		t.position = Vector2(x + 2.0, y + 2.0)
		t.size = Vector2(w, 4)
		UiTema.ignorar(t, "enchimento da barra de meta, dentro da moldura")
		pai.add_child(t)
	for k in range(1, m):
		var tick := ColorRect.new()
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.color = UiTema.G2
		tick.position = Vector2(x + 2.0 + roundf(interior * float(k) / float(m)), y + 2.0)
		tick.size = Vector2(1, 4)
		UiTema.ignorar(tick, "divisória da barra de meta, em posição livre dentro da moldura")
		pai.add_child(tick)


## Marca uma opção (a trancada não marca: o cadeado treme).
func _marcar(id: String, n: int) -> void:
	if _escolhida != "":
		return
	for o in _opcoes.get(id, []):
		if int(o.n) != n:
			continue
		if bool(o.trancada):
			var cad: Control = o.marca
			var x0 := cad.position.x
			var tw := create_tween()
			tw.tween_property(cad, "position:x", x0 - 2.0, 0.04)
			tw.tween_property(cad, "position:x", x0 + 2.0, 0.06)
			tw.tween_property(cad, "position:x", x0, 0.04)
			return
		_sel[id] = n
		_pintar(id)
		return


## 9a2: marca a 2ª arte (ou NENHUMA) da arte principal `id`; vale para o ESCOLHER dela.
func _marcar_segunda(id: String, segunda: String) -> void:
	if _escolhida != "":
		return
	_seg[id] = segunda
	_pintar_segunda(id)


func _pintar_segunda(id: String) -> void:
	for o in _seg_opcoes.get(id, []):
		var marcada: bool = str(o.id) == str(_seg.get(id, ""))
		(o.borda as ColorRect).color = UiTema.Y2 if marcada else UiTema.G1
		(o.fundo as ColorRect).color = UiTema.D2.lightened(0.1) if marcada else UiTema.INK
		(o.nome as Label).add_theme_color_override("font_color", UiTema.WHITE if marcada else o.cor)
		if o.has("ensina"):
			(o.ensina as Label).add_theme_color_override("font_color", UiTema.CREAM if marcada else UiTema.G3)
		if o.has("marca"):
			_definir_quadro(o.marca, 7, 1 if marcada else 0)
			(o.marca as Control).modulate = Color.WHITE if marcada else Color(1, 1, 1, 0.6)


## Seleção clara: a marcada tem borda dourada, fundo mais claro, nome branco e a estrela cheia; as outras ficam apagadas.
func _pintar(id: String) -> void:
	for o in _opcoes.get(id, []):
		var marcada: bool = int(o.n) == int(_sel.get(id, 1)) and not bool(o.trancada)
		(o.borda as ColorRect).color = UiTema.Y2 if marcada else UiTema.G1
		(o.fundo as ColorRect).color = UiTema.D2.lightened(0.1) if marcada else UiTema.INK
		if not bool(o.trancada):
			(o.nome as Label).add_theme_color_override("font_color", UiTema.WHITE if marcada else o.cor)
			_definir_quadro(o.marca, 7, 1 if marcada else 0)
			(o.marca as Control).modulate = Color.WHITE if marcada else Color(1, 1, 1, 0.6)


## Cor da arte no texto da passiva: Boxe vermelho, Jiu-jitsu azul, Muay Thai laranja de couro (7b1).
func _cor_arte(id: String) -> Color:
	if id == "gato_preto":
		return UiTema.P2  # 10c2: a 3ª escolha (o capuz) tem cor própria
	return UiTema.R3 if id == "boxing" else (UiTema.BR3 if id == "muay_thai" else UiTema.B3)


## Linha de texto centralizada no cartão (até 2 linhas de 174 px, quebra por palavra).
func _texto(c: Control, texto: String, cor: Color, y: float, largura_cartao: float) -> void:
	var l := UiTema.rotulo(c, texto, cor, 8.0, y, largura_cartao - 16.0, HORIZONTAL_ALIGNMENT_CENTER)
	UiTema.alinhar(l, "center_h")


func _escolher(id: String) -> void:
	if _escolhida != "":
		return
	var segunda := str(_seg.get(id, "")) if _com_segunda else "auto"
	if not GameState.escolher_arte(id, int(_sel.get(id, 0)), segunda):
		return
	_escolhida = id
	sfx.no_aprendido()
	# Feedback: o cartão escolhido brilha e dá um pulo; o outro apaga. A janela fecha logo depois.
	for c in _cartoes:
		var escolhido: bool = c.id == id
		var alvo: Control = c.container
		if escolhido:
			c.fundo.modulate = Color(1.9, 1.9, 1.6)
			alvo.modulate = Color(1.6, 1.6, 1.4)
			create_tween().tween_property(c.fundo, "modulate", Color.WHITE, 0.2)
			create_tween().tween_property(alvo, "modulate", Color.WHITE, 0.2)
		else:
			create_tween().tween_property(alvo, "modulate:a", 0.35, 0.15)
			create_tween().tween_property(c.fundo, "modulate:a", 0.35, 0.15)
		(c.area as Button).disabled = true
		(c.botao as Button).disabled = true
		for o in _opcoes.get(c.id, []):
			(o.botao as Button).disabled = true
	var tw := create_tween()
	tw.tween_interval(0.22)
	tw.tween_callback(func() -> void: escolheu.emit(id))


func _process(delta: float) -> void:
	_t += delta
	# Hover do cartão inteiro (a área clicável fica por baixo do botão ESCOLHER, que tem o próprio hover).
	if _escolhida != "":
		return
	var mouse := get_local_mouse_position()
	for c in _cartoes:
		var dentro: bool = Rect2(c.rect).has_point(mouse)
		if dentro == bool(c.aceso):
			continue
		c.aceso = dentro
		c.fundo.modulate = Color(1.15, 1.12, 1.0) if dentro else Color.WHITE  # hover: o papel clareia
