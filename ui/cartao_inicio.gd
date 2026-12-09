class_name CartaoInicio
extends Control
## Cartão "CARREIRA N — O QUE VOCÊ TROUXE:" (Fase 4): lista os nós da árvore que estão valendo, com o efeito em número.
## Aparece no começo da carreira (some sozinho em 1,8 s ou com 1 clique, e depois não bloqueia o alvo) e, com o mesmo
## desenho, como "dica" ao passar o mouse no rótulo LEGADO: N NÓS da garagem (`montar`).
## O Fluxo chama `GameState.definir_modal(true)` enquanto o cartão está aberto (o Metrônomo pausa) e solta ao `fechou`.

signal fechou

const LARGURA := 260.0
const TEMPO_VISIVEL := 1.5
const TEMPO_SAIDA := 0.3

var _fechado := false


## Monta o cartão em `pai` na posição (x, y) e devolve o Control raiz (tamanho em `size`).
## dados = `GameState.cartao_inicio()`: {title, career, nodes:[{id, name, effect_text, icon}]}.
static func montar(pai: Node, dados: Dictionary, x: float, y: float) -> Control:
	var nos: Array = dados.get("nodes", [])
	if str(dados.get("start_text", "")) != "":  # 9c2: a linha COMEÇA NA... já diz o degrau: o nó dele não repete na lista
		nos = nos.filter(func(n) -> bool: return str(GameState.lutas.no_da_arvore(str(n.get("id", ""))).get("effect_type", "")) != "start_location")
	var arte_texto := str(dados.get("art_text", ""))  # Fase 5: "ARTE: BOXE" como 1ª linha
	var mural_texto := str(dados.get("mural_text", ""))  # 6c2: "O MURAL: +N% DE TREINO" (só com bônus)
	var inicio_texto := str(dados.get("start_text", ""))  # 9c2: "COMEÇA NA ACADEMIA" (só com a campanha nascida adiantada)
	var altura := 28.0 + 14.0 * (nos.size() + (1 if arte_texto != "" else 0) + (1 if mural_texto != "" else 0) + (1 if inicio_texto != "" else 0))  # 26 + 2 da sombra do c_cartao
	var c := Control.new()
	c.position = Vector2(x, y)
	c.size = Vector2(LARGURA, altura)
	pai.add_child(c)
	UiTema.nine_patch(c, "c_cartao", Rect2(0, 0, LARGURA, altura))
	var larg_int := LARGURA - 10.0
	# Faixa do título: [ícone do Legado + título] como grupo centralizado na faixa.
	UiTema.nine_patch(c, "c_chip", Rect2(5, 5, larg_int, 13))  # tema C: o título é o chip escuro (texto cream)
	# A fonte pixel não tem o travessão longo (—): o separador vira ":" (e o ":" final some, para não ficar dois).
	var titulo := str(dados.get("title", "")).to_upper().replace(" — ", ": ").replace("—", ":").trim_suffix(":")
	var area_t := UiTema.area_nove("c_chip", Vector2(larg_int, 13))
	var ic := UiTema.tamanho_quadro("icon_legacy")
	var grupo := ic.x + 4.0 + UiTema.largura_visivel(titulo)
	var gx := roundf(5.0 + area_t.position.x + (area_t.size.x - grupo) / 2.0)
	UiTema.textura_rect(c, "icon_legacy", gx, 5.0 + UiTema.y_imagem(Rect2(area_t.position, area_t.size), ic.y))
	UiTema.rotulo(c, titulo, UiTema.CREAM, gx + ic.x + 4.0, 5.0 + UiTema.y_texto(area_t))
	# Uma linha por nó: ícone 16x16 à esquerda, efeito na cor do ramo (Corpo vermelho, Carreira ouro).
	var yy := 21.0
	if arte_texto != "":
		var la := Control.new()
		la.mouse_filter = Control.MOUSE_FILTER_IGNORE
		la.position = Vector2(5, yy)
		la.size = Vector2(larg_int, 14)
		c.add_child(la)
		_fio(la, larg_int)
		UiTema.textura_rect(la, "art_" + str(dados.get("art", "")), 2, -1)
		UiTema.rotulo(la, arte_texto.to_upper(), UiTema.P0, 22, UiTema.y_texto(Rect2(0, 0, larg_int, 14)))
		yy += 14.0
	if mural_texto != "":
		var lm := Control.new()
		lm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lm.position = Vector2(5, yy)
		lm.size = Vector2(larg_int, 14)
		c.add_child(lm)
		_fio(lm, larg_int)
		UiTema.textura_rect(lm, "icon_honor_16", 2, -1)
		UiTema.rotulo(lm, mural_texto.to_upper(), UiTema.G0, 22, UiTema.y_texto(Rect2(0, 0, larg_int, 14)))
		yy += 14.0
	if inicio_texto != "":
		var li := Control.new()
		li.mouse_filter = Control.MOUSE_FILTER_IGNORE
		li.position = Vector2(5, yy)
		li.size = Vector2(larg_int, 14)
		c.add_child(li)
		_fio(li, larg_int)
		UiTema.textura_rect(li, "skill_start_ahead", 2, -1)
		UiTema.rotulo(li, inicio_texto.to_upper(), UiTema.BR1, 22, UiTema.y_texto(Rect2(0, 0, larg_int, 14)))
		yy += 14.0
	for n in nos:
		# Cada linha é um Control: o ícone de 16 px "encosta 1 px acima" (a arte pede) e não se sobrepõe ao da linha vizinha.
		var linha := Control.new()
		linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		linha.position = Vector2(5, yy)
		linha.size = Vector2(larg_int, 14)
		c.add_child(linha)
		_fio(linha, larg_int)
		UiTema.textura_rect(linha, str(n.get("icon", "")), 2, -1)
		var ramo := str(GameState.lutas.no_da_arvore(str(n.get("id", ""))).get("branch", ""))
		var cor := UiTema.R1 if ramo == "body" else UiTema.BR1  # texto sobre o papel: r1 e br1
		UiTema.rotulo(linha, str(n.get("effect_text", "")).to_upper(), cor, 22, UiTema.y_texto(Rect2(0, 0, larg_int, 14)))
		yy += 14.0
	return c


## Fio g3 embaixo de cada linha do cartão (a linha 1x14 de papel com a divisória).
static func _fio(linha: Control, larg: float) -> void:
	var f := ColorRect.new()
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.color = UiTema.G3
	f.position = Vector2(0, 13)
	f.size = Vector2(larg, 1)
	linha.add_child(f)


## Abre o cartão no meio de cima da sala e programa a saída (1,5 s parado + 0,3 s de fade = 1,8 s).
func abrir_com(dados: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var c := montar(self, dados, 0.0, 0.0)
	size = c.size
	position = Vector2(roundf((640.0 - size.x) / 2.0), 26.0)
	UiTema.alinhar(self, "center_h")
	z_index = 3
	modulate.a = 0.0
	position.y += 4.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate:a", 1.0, 0.12)
	tw.tween_property(self, "position:y", 26.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var sai := create_tween()
	sai.tween_interval(TEMPO_VISIVEL)
	sai.tween_property(self, "modulate:a", 0.0, TEMPO_SAIDA)
	sai.tween_callback(fechar)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		fechar()
		accept_event()


func fechar() -> void:
	if _fechado:
		return
	_fechado = true
	fechou.emit()
	queue_free()
