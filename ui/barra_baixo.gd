class_name BarraBaixo
extends Control
## Faixa de baixo (6d2, 30 px): "+N /CLIQUE", os botões de foco numa linha, LUTAR! e PASSAR O POSTO (só o ícone, a descrição
## vem no balão). Os botões só pedem a ação (sinais): quem abre a prévia/confirmação é o Fluxo.
## Foco trancado: o clique não treina nem troca o foco; pede a compra (`compra_pedida`) e a garagem abre o painel no cartão dele.

signal lutar_pedido
signal aposentar_pedido
signal final_pedido  # 11a: ÚLTIMA LUTA (a prévia da luta final com o John)
signal compra_pedida(aparelho: String)  # clique no botão de foco trancado: a garagem abre o painel no cartão do aparelho

const ALTURA := 30.0
const Y0 := 330.0
const X_BOTOES := 92.0
const LARG_BOTAO := 86.0
const PASSO_BOTAO := 90.0
const ALTURA_BOTAO := 20.0
const Y_BOTAO := 5.0
const REGIAO_CLIQUE := 84.0  # largura de "+N /CLIQUE" (x 4..88)
const LUTAR := Rect2(507, 3, 102, 24)
const POSTO := Rect2(613, 4, 22, 22)
const X_SALVO := 430.0  # 6d3: o rótulo SALVO termina em 460, antes do botão SEGURAR (464); com 4 focos não há espaço e ele não aparece
const X_AJUDA := 488.0

var _por_clique: Label
var _sufixo: Label
var _dica: Label
var _salvo: Label
var _botoes: Dictionary = {}  # aparelho -> {botao, dono, trancado, estilo, id}
var _ajuda: Button
var _ids_botoes := ""  # aparelhos da carreira que têm botão agora (refaz os botões se a lista mudar)
var _fundo: Panel
var _focos: Control  # a fileira dos botões de foco (iguais entre si); LUTAR, PASSAR O POSTO e "?" têm tamanhos próprios
var _dica_aposentar := false  # a dica da academia está no ar: o botão de passar o posto "respira" em roxo
var _t_poll := 0.0
var _lutar: Button
var _lutar_texto: Label
var _posto_icone: TextureRect
var _aposentar: Button
var _posto: Button  # 10f2: no dojo o LUTAR! vira este botão grande (PASSAR O POSTO), no mesmo lugar e tamanho
var _posto_texto: Label
var _no_dojo := false
var _posto_destaque := false
var _final: Button  # 11a: no dojo com a última luta aberta o botão grande é este (destaque PARADO); o ícone do posto fica ao lado
var _final_texto: Label
var _modo_final := false
var _posto_pequeno_destaque := false  # 11a: o ícone do posto respira quando passou do tempo (acao_principal.secondary.highlight)
var _dica_ativa := false
var _janela_aberta := false
var _t := 0.0
var _ultimo := ""
var _pulso_foco := false
var _so_sala := false
var _dica_livre := true  # há largura para a dica da primeira vez depois dos botões de foco
var _tween_salvo: Tween
var _clique_mudou_em := -10000  # P1c: o "+N" do clique mudou quando; e o pisca da compra na árvore
var _pisca_ate := 0
var _tw_pisca: Tween


func _ready() -> void:
	GameState.no_aplicado.connect(_ao_no_aplicado)
	position = Vector2(0, Y0)
	z_index = 1200
	size = Vector2(640, ALTURA)
	mouse_filter = Control.MOUSE_FILTER_STOP  # a faixa segura o clique: nada por baixo (a sala) recebe
	_fundo = UiTema.painel(self, "c_barra", Rect2(0, 0, 640, ALTURA))
	UiTema.textura_rect(_fundo, "c_barra_faixa", 480, 0)  # a faixa diagonal vermelha atrás do LUTAR! e do POSTO

	# Tudo aqui está sobre o papel da barra: texto no segundo jogo de cores (tinta, sem sombra).
	_por_clique = UiTema.rotulo(self, "+1", UiTema.COL_TREINO_CLARO_G, 6, 4, 0, HORIZONTAL_ALIGNMENT_LEFT, false)  # txt_hero
	_por_clique.scale = Vector2(2, 2)
	UiTema.alinhar_motivo(_por_clique, "left", "número do clique em escala 2, colado à esquerda da barra (x 6); a largura do texto muda")
	_sufixo = UiTema.rotulo(self, UiTema.txt("per_click_short", "/CLIQUE"), UiTema.COL_TEXT_CLARO_2, 20, 13, 0, HORIZONTAL_ALIGNMENT_LEFT, false)
	UiTema.alinhar_motivo(_sufixo, "left", "cola no fim do número do clique (x = 6 + largura do +N + 2), por isso é calculado")
	_salvo = UiTema.rotulo(self, "", UiTema.COL_TEXT_CLARO_2, X_SALVO, UiTema.y_texto(Rect2(0, 0, 640, ALTURA)), 30, HORIZONTAL_ALIGNMENT_RIGHT, false)
	_salvo.modulate.a = 0.0
	UiTema.alinhar_motivo(_salvo, "right", "termina em x 460, logo antes do botão SEGURAR; some em 2 s")
	set_meta("ui_align_row", "free")
	set_meta("ui_align_motivo", "a barra mistura fileiras de tamanhos próprios (focos 86x20, '?' 16x16, LUTAR 102x24, POSTO 22x22)")
	_focos = Control.new()
	_focos.name = "Focos"
	_focos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focos.size = Vector2(640, ALTURA)
	add_child(_focos)
	_montar_ajuda()
	_reconstruir_botoes()

	# Dica da primeira vez (some no primeiro treino): ao lado dos botões, em até 2 linhas.
	_dica = UiTema.rotulo(self, "", UiTema.COL_TEXT_CLARO, 364, 5, 88, HORIZONTAL_ALIGNMENT_LEFT, false)
	UiTema.alinhar_motivo(_dica, "left", "começa 2 px depois do último botão de foco (x calculado em _posicionar_dica); o texto vem do aparelho em foco")
	_posicionar_dica()
	_montar_lutar()
	_montar_aposentar()
	_montar_posto_grande()
	_montar_final()

	GameState.clicou.connect(func(_g: float, _c: bool, _a: String, _b: String, _t2: String) -> void: _dica_ativa = false)
	GameState.salvo.connect(_ao_salvo)
	GameState.carreira_mudou.connect(_checar_dica)
	GameState.arte_mudou.connect(func(_a: String) -> void: atualizar())
	_checar_dica()
	atualizar()


## Texto "SALVO" discreto: acende ao salvar e some em ~2 s (o texto fixo com a hora saiu da tela).
func _ao_salvo(_hora: String) -> void:
	if X_SALVO < X_BOTOES + float(GameState.aparelhos_da_carreira().size()) * PASSO_BOTAO:
		return  # 4 focos: o rótulo bateria no último botão
	_salvo.text = UiTema.txt("saved_footer", "SALVO").replace("{HORA}", "").strip_edges()
	if _tween_salvo != null and _tween_salvo.is_valid():
		_tween_salvo.kill()
	_salvo.modulate.a = 1.0
	_tween_salvo = create_tween()
	_tween_salvo.tween_interval(1.4)
	_tween_salvo.tween_property(_salvo, "modulate:a", 0.0, 0.6)


## Refaz os botões de foco quando a lista de aparelhos da carreira muda (escolha da arte, NOVA CARREIRA): 3 ou 4 botões de 86 px.
func _reconstruir_botoes() -> void:
	var lista: Array = GameState.aparelhos_da_carreira()
	var ids: Array = lista.map(func(a: Dictionary) -> String: return str(a.id))
	var chave := ",".join(ids)
	if chave == _ids_botoes:
		return
	_ids_botoes = chave
	for id in _botoes:
		_botoes[id].botao.queue_free()
	_botoes.clear()
	var i := 0
	for ap in lista:
		_botoes[ap.id] = _montar_botao(ap, i)
		i += 1
	_ultimo = ""
	_posicionar_dica()


## B3: a dica da primeira vez fica depois do último botão e só até a "?" (x 460, antes do botão SEGURAR); sem 70 px livres (4 focos), ela não aparece.
func _posicionar_dica() -> void:
	if _dica == null:
		return
	var x_dica := X_BOTOES + float(GameState.aparelhos_da_carreira().size()) * PASSO_BOTAO + 2.0
	_dica.position.x = x_dica
	_dica_livre = 460.0 - x_dica >= 70.0
	_dica.custom_minimum_size.x = maxf(0.0, minf(88.0, 460.0 - x_dica))
	_dica.size.x = _dica.custom_minimum_size.x


func _montar_botao(ap: Dictionary, i: int) -> Dictionary:
	var x := X_BOTOES + float(i) * PASSO_BOTAO
	var b := UiTema.botao(_focos, Rect2(x, Y_BOTAO, LARG_BOTAO, ALTURA_BOTAO), "c_btn_normal")
	# Aparelho da arte: ícone da arte (art_boxing_9 / art_bjj_9) no lugar do ícone do atributo (ele treina os três).
	var arte_ap := str(ap.get("art", ""))
	var icone_foco := "art_%s_9" % arte_ap if arte_ap != "" else "icon_" + str(ap.attribute)
	if UiTema.sprite(icone_foco).is_empty():
		icone_foco = "icon_" + str(ap.attribute)
	var linhas: Array = ap.get("focus_label", ["", ""])
	var nome := str(linhas[1] if linhas.size() > 1 else linhas[0]).to_upper()
	# Aparelho comprado: ícone do atributo + nome, como grupo centralizado. O botão não tem texto próprio.
	var r_dono := UiTema.botao_conteudo(b, nome, UiTema.CREAM, 1, icone_foco, 4.0)
	var dono: Array = [r_dono, b.get_meta("icone")]
	# Aparelho que ainda não chegou: cadeado + nome (o preço e o motivo vêm no balão). Um segundo grupo, mesmo centro.
	var r_tr := UiTema.botao_conteudo(b, GameState.nome_curto_aparelho(str(ap.id)).to_upper(), UiTema.G3, 1, "mark_padlock", 4.0)
	var trancado: Array = [r_tr, b.get_meta("icone")]
	b.set_meta("icone", dono[1])
	var id: String = ap.id
	b.mouse_entered.connect(func() -> void: Dica.pedir(_texto_foco(id), b))
	b.mouse_exited.connect(func() -> void: Dica.limpar())
	b.pressed.connect(func() -> void:
		if GameState.aparelho_montado(id):
			GameState.definir_foco(id)
			atualizar()
		else:
			compra_pedida.emit(id)  # trancado: não troca o foco, só pede a compra no painel
	)
	return {"botao": b, "estilo": "c_btn_normal", "dono": dono, "trancado": trancado, "id": id,
		"m": UiTema.manifest().get("by_data_id", {}).get(str(GameState.desbloqueio(str(ap.id)).get("id", "")), {})}


## Dica do botão de foco de um aparelho que não está montado (preço, requisito, caixa).
func _texto_foco(id: String) -> String:
	var estado := GameState.estado_aparelho(id)
	if estado == "owned":
		return ""
	if estado == "boxed":
		return GameState.texto_ui("focus_boxed")
	var u: Dictionary = GameState.desbloqueio(id)
	var nome := GameState.nome_curto_aparelho(id)
	var req := str(u.get("requires", ""))
	var req_nome := GameState.nome_curto_aparelho(req).to_lower() if req != "" else ""
	var cost := float(u.get("cost", 0.0))
	match estado:
		"locked":
			return GameState.preencher(GameState.texto_ui("tape_locked_box" if GameState.tem_caixa(req) else "tape_locked"), {"nome": nome, "requisito": req_nome})
		"missing":
			return GameState.preencher(GameState.texto_ui("tape_short"), {"nome": nome, "n": NumberFormat.fmt(maxf(0.0, cost - GameState.treino))})
		"buyable":
			return GameState.preencher(GameState.texto_ui("tape_open"), {"nome": nome, "preco": NumberFormat.fmt(cost)})
	return ""


## "?" pequeno da faixa: as teclas (Espaço, Shift, 1 a 4, L, E, H, F11) aparecem no balão.
func _montar_ajuda() -> void:
	_ajuda = UiTema.botao(self, Rect2(X_AJUDA, 7, 16, 16))
	UiTema.botao_conteudo(_ajuda, "?", UiTema.CREAM, 1)
	_ajuda.mouse_entered.connect(func() -> void: Dica.pedir(GameState.texto_ui("hint_keys"), _ajuda))
	_ajuda.mouse_exited.connect(func() -> void: Dica.limpar())


func _montar_lutar() -> void:
	_lutar = UiTema.botao_estilizado(self, LUTAR, "c_lutar")
	_lutar_texto = UiTema.botao_conteudo(_lutar, UiTema.txt("fight_button", "LUTAR!"), UiTema.R0, 2)  # r0 sobre a chapa de papel, sombra ink
	_lutar.pressed.connect(func() -> void: lutar_pedido.emit())


## PASSAR O POSTO: só o ícone da luva que passa; o nome e o Legado que ele leva vêm no balão ao passar o mouse.
func _montar_aposentar() -> void:
	_aposentar = UiTema.botao(self, POSTO, "c_btn_normal")
	var a := UiTema.area_botao(_aposentar)
	var q := UiTema.tamanho_quadro("icon_pass_post")
	_posto_icone = UiTema.textura_rect(_aposentar, "icon_pass_post", roundf(a.position.x + (a.size.x - q.x) / 2.0), UiTema.y_imagem(a, q.y))
	_aposentar.pressed.connect(func() -> void: aposentar_pedido.emit())
	_aposentar.mouse_entered.connect(func() -> void: Dica.pedir(_texto_posto(), _aposentar))
	_aposentar.mouse_exited.connect(func() -> void: Dica.limpar())


## 11a: ÚLTIMA LUTA, o botão grande do dojo quando o John espera (mesmo lugar e tamanho do LUTAR!, destaque parado: não respira).
func _montar_final() -> void:
	_final = UiTema.botao_estilizado(self, LUTAR, "c_lutar")
	var texto := UiTema.txt("final_button", "ÚLTIMA LUTA")
	var esc := 2 if UiTema.largura(texto) * 2.0 <= LUTAR.size.x - 8.0 else 1
	_final_texto = UiTema.botao_conteudo(_final, texto, UiTema.R0, esc)
	_final.pressed.connect(func() -> void: final_pedido.emit())
	_final.visible = false


## 10f2: PASSAR O POSTO grande, o lugar do LUTAR! no dojo (lá não há luta). Abre a mesma confirmação do ícone: nunca passa num clique só.
## Calmo (estilo neutro) antes dos 10 min; em destaque (o "pronto" do LUTAR!, respirando) depois. A regra vem de GameState.acao_principal().
func _montar_posto_grande() -> void:
	_posto = UiTema.botao(self, LUTAR, "c_btn_normal")
	_posto_texto = UiTema.botao_conteudo(_posto, UiTema.txt("retire_button", "PASSAR O POSTO"), UiTema.CREAM, 1)
	_posto.pressed.connect(func() -> void: aposentar_pedido.emit())
	_posto.mouse_entered.connect(func() -> void: Dica.pedir(_texto_posto(), _posto))
	_posto.mouse_exited.connect(func() -> void: Dica.limpar())
	_posto.visible = false


## Troca LUTAR! <-> PASSAR O POSTO conforme a ação principal do lugar e pinta o estado (neutro, destaque, desabilitado).
func _atualizar_acao_principal() -> void:
	var acao: Dictionary = GameState.acao_principal()
	_no_dojo = str(acao.get("mode", "fight")) == "retire"
	_modo_final = str(acao.get("mode", "fight")) == "final"
	var sec: Dictionary = acao.get("secondary", {}) if acao.get("secondary", {}) is Dictionary else {}
	_posto_pequeno_destaque = _modo_final and bool(sec.get("highlight", false))
	var destaque := _no_dojo and bool(acao.get("highlight", false))
	_lutar.visible = not _no_dojo and not _modo_final
	_final.visible = _modo_final
	_posto.visible = _no_dojo
	_aposentar.visible = not _no_dojo and not _so_sala  # uma ação, um botão (na última luta: o ícone pequeno ao lado do ÚLTIMA LUTA)
	if _modo_final:
		var pode_f := GameState.pode_aposentar() and not _janela_aberta
		_final.disabled = not pode_f
		_final_texto.add_theme_color_override("font_color", UiTema.R0 if pode_f else UiTema.D2)
		if pode_f:
			_final_texto.add_theme_color_override("font_shadow_color", UiTema.INK)
		else:
			_final_texto.remove_theme_color_override("font_shadow_color")
			_final.modulate = Color.WHITE
	if not _posto_pequeno_destaque and not _dica_aposentar:
		_aposentar.modulate = Color.WHITE
	if not _no_dojo:
		return
	var pode := GameState.pode_aposentar() and not _janela_aberta
	_posto.disabled = not pode
	if destaque != _posto_destaque or not _posto.has_meta("estilo_ok"):
		_posto_destaque = destaque
		_posto.set_meta("estilo_ok", true)
		if destaque:
			_posto.add_theme_stylebox_override("normal", UiTema.estilo("c_lutar_normal"))
			_posto.add_theme_stylebox_override("hover", UiTema.estilo("c_lutar_hover"))
			_posto.add_theme_stylebox_override("pressed", UiTema.estilo("c_lutar_pressed"))
			_posto.add_theme_stylebox_override("disabled", UiTema.estilo("c_lutar_disabled"))
		else:
			UiTema.aplicar_estilo_botao(_posto, "c_btn_normal")
	if not pode:
		_posto.modulate = Color.WHITE
		_posto_texto.add_theme_color_override("font_color", UiTema.D2 if destaque else UiTema.G2)
		_posto_texto.remove_theme_color_override("font_shadow_color")
	elif destaque:
		_posto_texto.add_theme_color_override("font_color", UiTema.R0)
		_posto_texto.add_theme_color_override("font_shadow_color", UiTema.INK)
	else:
		_posto.modulate = Color.WHITE
		_posto_texto.add_theme_color_override("font_color", UiTema.CREAM)
		_posto_texto.remove_theme_color_override("font_shadow_color")


func _texto_posto() -> String:
	var texto := UiTema.txt("retire_button", "PASSAR O POSTO")
	var d: Dictionary = GameState.dica_aposentar()
	if bool(d.get("show", false)):
		texto += "\n" + str(d.get("text", "")).to_upper()
	return texto


func _checar_dica() -> void:
	var soma := 0.0
	for id in GameState.atributos:
		soma += float(GameState.atributos[id])
	_dica_ativa = soma <= 0.0


## Para o garçom da sala (seta que aponta o alvo).
func dica_ativa() -> bool:
	return _dica_ativa


## O Fluxo avisa quando uma janela (prévia, confirmação, vitória...) está aberta por cima.
func definir_janela_aberta(aberta: bool) -> void:
	_janela_aberta = aberta
	atualizar()


## Modo "só a sala": some tudo menos o LUTAR (e o Treino, que é do HUD).
func modo_so_sala(ativo: bool) -> void:
	_so_sala = ativo
	_fundo.visible = not ativo
	_por_clique.visible = not ativo
	_sufixo.visible = not ativo and _sufixo.visible
	_ajuda.visible = not ativo
	_aposentar.visible = not ativo and not _no_dojo
	for id in _botoes:
		_botoes[id].botao.visible = not ativo
	if not ativo:
		_ultimo = ""
		atualizar()


func atualizar() -> void:
	_reconstruir_botoes()
	# LUTAR! e PASSAR O POSTO só entre lutas: desabilitados durante a luta, com a tela de fim e depois do cinturão.
	var pode_lutar := GameState.pode_lutar() and not _janela_aberta
	var pode_aposentar := GameState.pode_aposentar() and not _janela_aberta
	_lutar.disabled = not pode_lutar
	_aposentar.disabled = not pode_aposentar
	UiTema.escurecer(_posto_icone, pode_aposentar)
	if not pode_lutar:
		_lutar.modulate = Color.WHITE  # o estado desabilitado já é uma peça própria (c_lutar_disabled)
	_lutar_texto.add_theme_color_override("font_color", UiTema.R0 if pode_lutar else UiTema.D2)
	_atualizar_acao_principal()
	if pode_lutar:
		_lutar_texto.add_theme_color_override("font_shadow_color", UiTema.INK)
	else:
		_lutar_texto.remove_theme_color_override("font_shadow_color")  # desabilitado: sem sombra

	var foco := GameState.foco
	var estados := ""
	for id in _botoes:
		estados += GameState.estado_aparelho(id).left(2) + ","  # o(wned) b(uyable) m(issing) l(ocked)
	var chave := "%s|%s|%s" % [NumberFormat.fmt(GameState.por_clique()), foco, estados]
	if chave != _ultimo:
		_ultimo = chave
		_atualizar_por_clique()
		for id in _botoes:
			_aplicar_botao(_botoes[id], foco)


## "+N" em 2x e "/CLIQUE" pequeno ao lado, na região x 4..88. Se o número é grande, o sufixo sai e, se ainda assim não cabe, o número vai a 1x.
# P1c: nó da árvore que vale na hora e mexeu no "+N" do clique: o número pisca 1 vez.
func _ao_no_aplicado(_id: String, efeito: Dictionary) -> void:
	if not bool(efeito.get("now", false)):
		return
	_pisca_ate = Time.get_ticks_msec() + 1000
	if Time.get_ticks_msec() - _clique_mudou_em < 500:
		_piscar_clique()


func _piscar_clique() -> void:
	_pisca_ate = 0
	if _tw_pisca != null and _tw_pisca.is_valid():
		_tw_pisca.kill()
	_por_clique.modulate = Color(2.0, 2.0, 1.4)
	_tw_pisca = create_tween()
	_tw_pisca.tween_property(_por_clique, "modulate", Color.WHITE, 0.25)
	_tw_pisca.tween_property(_por_clique, "modulate", Color(2.0, 2.0, 1.4), 0.0)
	_tw_pisca.tween_property(_por_clique, "modulate", Color.WHITE, 0.35)


func _atualizar_por_clique() -> void:
	var texto := "+%s" % NumberFormat.fmt(GameState.por_clique())
	if _por_clique.text != texto and _por_clique.text != "":
		_clique_mudou_em = Time.get_ticks_msec()
		if Time.get_ticks_msec() < _pisca_ate:
			_piscar_clique()
	_por_clique.text = texto
	var w2 := UiTema.largura_visivel(texto) * 2.0
	var ws := UiTema.largura_visivel(_sufixo.text)
	var escala := 2 if w2 <= REGIAO_CLIQUE else 1
	_por_clique.add_theme_color_override("font_color", UiTema.COL_TREINO_CLARO_G if escala == 2 else UiTema.COL_TREINO_CLARO)  # 4,0:1 só vale em 2x
	_por_clique.scale = Vector2(escala, escala)
	_por_clique.position = Vector2(6, UiTema.y_texto(Rect2(0, 0, 640, ALTURA), escala))
	var w := w2 if escala == 2 else UiTema.largura_visivel(texto)
	_sufixo.visible = not _so_sala and 6.0 + w + 2.0 + ws <= 6.0 + REGIAO_CLIQUE
	_sufixo.position.x = 6.0 + w + 2.0


## Botão de foco do aparelho: normal (montado) ou trancado (comprável / sem Treino / depois do anterior).
func _aplicar_botao(d: Dictionary, foco: String) -> void:
	var id: String = d.id
	var estado := GameState.estado_aparelho(id)
	var montado := estado == "owned"
	for n in d.dono:
		(n as CanvasItem).visible = montado
	for n in d.trancado:
		(n as CanvasItem).visible = not montado
	if montado:
		var ativo: bool = id == foco
		var estilo := "c_btn_foco" if ativo else "c_btn_normal"  # o atributo fica no ícone; a cor do tema é uma só (vermelho)
		(d.dono[0] as Label).add_theme_color_override("font_color", UiTema.CREAM)
		if estilo != d.estilo:
			d.estilo = estilo
			UiTema.aplicar_estilo_botao(d.botao, estilo)
		return
	_estilo_trancado(d, "locked" if estado == "boxed" else estado, false)


## Moldura do botão trancado: comprável = asfalto com texto dourado (pisca o tom a 3 fps para chamar a atenção);
## o resto (sem Treino, depois do anterior, na caixa) = desabilitado, texto g2 sem sombra. Clicar não "afunda":
## não treina nem troca foco, só pede a compra.
func _estilo_trancado(d: Dictionary, estado: String, pulso: bool) -> void:
	var compravel := estado == "buyable"
	var chave := ("pulso_" if pulso else "base_") + estado if compravel else estado
	var rotulo: Label = d.trancado[0]
	if compravel:
		rotulo.add_theme_color_override("font_color", UiTema.Y2 if pulso else UiTema.Y1)
		rotulo.add_theme_color_override("font_shadow_color", UiTema.INK)
	else:
		rotulo.add_theme_color_override("font_color", UiTema.G3)
		rotulo.remove_theme_color_override("font_shadow_color")
	if chave == d.estilo:
		return
	d.estilo = chave
	var base := "c_btn_normal" if compravel else "c_btn_desabilitado"
	UiTema.aplicar_estilo_botao(d.botao, base)
	d.botao.add_theme_stylebox_override("hover", UiTema.estilo("c_btn_foco" if compravel else base))
	d.botao.add_theme_stylebox_override("pressed", UiTema.estilo(base))


func _process(delta: float) -> void:
	_t += delta
	var ap := GameState.dados.aparelho(GameState.foco)
	_dica.visible = _dica_ativa and not _so_sala and _dica_livre
	_salvo.visible = not _dica.visible  # a dica da primeira vez ocupa o mesmo trecho da barra que o SALVO
	# A dica de passar o posto da academia depende de relógio (1 leitura por segundo).
	_t_poll += delta
	if _t_poll >= 1.0:
		_t_poll = 0.0
		_dica_aposentar = bool(GameState.dica_aposentar().get("show", false))
		_atualizar_acao_principal()
	if _no_dojo and _posto_destaque and not _posto.disabled:
		_posto.modulate = Color.WHITE.lerp(Color(1.1, 1.06, 1.06), 0.5 + 0.5 * sin(_t * 3.0))  # respira como o LUTAR!
	if _posto_pequeno_destaque and not _aposentar.disabled:
		_aposentar.modulate = Color.WHITE.lerp(Color(1.3, 1.15, 1.45), 0.5 + 0.5 * sin(_t * 4.0))  # 11a: depois do tempo, o posto pequeno respira
	elif _dica_aposentar and not _aposentar.disabled and not _no_dojo:
		_aposentar.modulate = Color.WHITE.lerp(Color(1.3, 1.15, 1.45), 0.5 + 0.5 * sin(_t * 4.0))  # respira em roxo
	if _dica_ativa:
		_dica.text = str(ap.get("first_hint", "")).to_upper()
		_dica.modulate.a = 0.65 + 0.35 * (0.5 + 0.5 * sin(_t * 5.0))
	# Botões de foco prontos para comprar piscam a borda (verde / verde claro, 3 fps).
	var pulso := int(_t * 3.0) % 2 == 1
	if pulso != _pulso_foco:
		_pulso_foco = pulso
		for id in _botoes:
			var d: Dictionary = _botoes[id]
			if GameState.estado_aparelho(id) == "buyable":
				_estilo_trancado(d, "buyable", pulso)
	# LUTAR! "respira" de leve quando está disponível (convite sem gritar).
	if not _lutar.disabled and _lutar.visible:
		var k := 0.5 + 0.5 * sin(_t * 3.0)
		_lutar.modulate = Color.WHITE.lerp(Color(1.1, 1.06, 1.06), k)
