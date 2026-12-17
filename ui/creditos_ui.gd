class_name CreditosUi
extends Control
## Fase 11b: o passo `credits` da cena `creditos` (storyboard §3): o FIO DAS GERAÇÕES a lápis sobre a página em branco, e os textos parados na faixa de baixo
## (y >= 290, centrados em x 320). Só desenha `ev.dados` (= GameState.creditos()) e as `lines` do passo (key/sub/at/seconds/style, logo "menu", from_data "school_text").
## Fio: 1 fileira até 16 gerações, 2 até 40, 3 acima; até a foto nova leva `pan.until` s a no máximo `pan.max_px_s` px/s (pixel inteiro). Nunca some geração.
## Nenhuma regra de jogo: números e nomes vêm prontos.

const TELA := Vector2(640, 360)
const FAIXA_Y := 296.0  # o texto nunca fica em cima de rosto: abaixo do fio
const MAX_FIO_PX := 1296.0  # 72 px/s x 18 s

var _dados: Dictionary = {}
var _linhas: Array = []
var _pan: Dictionary = {}
var _t := 0.0
var _nomes: Control
var _fio: Control  # o mundo que anda (só o fundo anda)
var _cam0 := 0.0
var _cam1 := 0.0
var _textos: Array = []  # [{no, at, fim}]
var _ativo := false
var fio_largura := 0.0  # para o verificador
var fileiras := 1
var posicao_final := Vector2.ZERO  # centro da foto nova no mundo do fio


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = TELA
	set_process(false)


## `passo` = o evento do `credits` ({dados, lines, pan, seconds}). `t0` = por onde começar (verificador).
func iniciar(passo: Dictionary, t0: float = 0.0) -> void:
	limpar()
	_dados = passo.get("dados", {}) if passo.get("dados", {}) is Dictionary else {}
	_linhas = passo.get("lines", []) if passo.get("lines", []) is Array else []
	_pan = passo.get("pan", {}) if passo.get("pan", {}) is Dictionary else {}
	_t = t0
	_montar_fio()
	_montar_textos()
	_ativo = true
	set_process(true)
	_aplicar()


func limpar() -> void:
	_ativo = false
	set_process(false)
	for c in get_children():
		c.queue_free()
		remove_child(c)
	_textos.clear()


func tempo() -> float:
	return _t


func _process(delta: float) -> void:
	if not _ativo:
		return
	_t += delta
	_aplicar()


## Verificador: põe o relógio num instante.
func ir_para(t: float) -> void:
	_t = t
	_aplicar()


func _aplicar() -> void:
	var ate := maxf(float(_pan.get("until", 18.0)), 0.1)
	var k := clampf(_t / ate, 0.0, 1.0)
	if _fio != null:
		_fio.position.x = -roundf(lerpf(_cam0, _cam1, k))
		_nomes.position.x = _fio.position.x
	for d in _textos:
		var no: Control = d.no
		var dentro: bool = _t >= float(d.at) and _t < float(d.at) + float(d.seg)
		no.visible = dentro
		if dentro:
			var a := minf(minf((_t - float(d.at)) / 0.3, (float(d.at) + float(d.seg) - _t) / 0.3), 1.0)
			no.modulate.a = clampf(a, 0.0, 1.0)


# ---------------------------------------------------------------------------------------------- o fio
func _montar_fio() -> void:
	var papel := ColorRect.new()
	papel.name = "Papel"
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	papel.color = Color("f8f6ee")
	papel.size = TELA
	add_child(papel)
	var pagina := TextureRect.new()
	pagina.name = "Pagina"
	pagina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pagina.texture = UiTema.textura("credits_page_tile")
	pagina.stretch_mode = TextureRect.STRETCH_TILE
	pagina.size = TELA
	UiTema.ignorar(pagina, "a página em branco (papel) que cobre a tela de borda a borda")
	add_child(pagina)
	_fio = Control.new()
	_fio.name = "Fio"
	_fio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.ignorar(_fio, "o fio das gerações anda sozinho (a câmera dos créditos): só arte (fios, molduras, bustos, luz), posição calculada pelo pan em pixel inteiro")
	add_child(_fio)
	_nomes = Control.new()
	_nomes.name = "Nomes"
	_nomes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nomes.size = Vector2(4000, 300)
	var recorte := Control.new()
	recorte.name = "RecorteNomes"
	recorte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recorte.clip_contents = true
	recorte.size = TELA
	add_child(recorte)
	recorte.add_child(_nomes)
	var ger: Array = _dados.get("generations", [])
	var n := ger.size()
	fileiras = 1 if n <= 16 else (2 if n <= 40 else 3)
	var por_fila := int(ceil(float(maxi(n, 1)) / float(fileiras)))
	var compacto := fileiras > 1
	var quadro := "credits_portrait_frame_old" if compacto else "credits_portrait_frame"
	var qt := UiTema.tamanho_quadro(quadro)
	var pitch := qt.x + (6.0 if compacto else 10.0)
	var inicio := 70.0
	# O fio leva no máximo 18 s x 72 px/s até a foto nova.
	var extensao := float(por_fila) * pitch
	if extensao > MAX_FIO_PX:
		pitch = floorf(MAX_FIO_PX / float(por_fila))
		extensao = float(por_fila) * pitch
	var ys: Array = [150.0] if fileiras == 1 else ([110.0, 212.0] if fileiras == 2 else [78.0, 158.0, 238.0])
	# a foto nova: 3x, no fim da fileira do meio, sob a lâmpada
	var foto_x := inicio + extensao + 70.0
	var foto_y: float = ys[(ys.size() - 1) / 2] if ys.size() % 2 == 1 else (float(ys[0]) + float(ys[1])) / 2.0
	posicao_final = Vector2(foto_x, foto_y)
	fio_largura = foto_x + 200.0
	# fios de lápis
	for y in ys:
		var fio := TextureRect.new()
		fio.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fio.texture = UiTema.textura("credits_thread")
		fio.stretch_mode = TextureRect.STRETCH_TILE
		fio.position = Vector2(0, float(y) - qt.y * 0.5 - 6.0)
		fio.size = Vector2(foto_x + 120.0, 3)
		_fio.add_child(fio)
	# a foto antiga (a lápis) e os retratos
	var foto_antiga := UiTema.textura_rect(_fio, "credits_old_photo_pencil", 10.0, float(ys[0]) - qt.y * 0.5 - 6.0 + 4.0)
	foto_antiga.name = "FotoAntiga"
	for i in n:
		var g: Dictionary = ger[i]
		var f := i / por_fila
		var c := i % por_fila
		var x := inicio + float(c) * pitch
		var y: float = ys[mini(f, ys.size() - 1)]
		_retrato(g, x, y, quadro, qt, compacto)
	# a luz da lâmpada e a foto nova (a única colorida)
	var luz := UiTema.textura_rect(_fio, "credits_lamp_light", foto_x - 120.0, 0.0)
	luz.name = "LuzDaLampada"
	var foto: Dictionary = GameState.foto_final()
	var tex := FotoFinal.textura(foto, false, true)
	if tex != null:
		var r := TextureRect.new()
		r.name = "FotoNova"
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.texture = tex
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		var tam := tex.get_size() * 3.0
		r.size = tam
		r.position = Vector2(roundf(foto_x - tam.x * 0.5), roundf(foto_y - tam.y * 0.5))
		_fio.add_child(r)
	# a câmera
	var cam1 := foto_x - 320.0
	var cam0 := 0.0  # a foto antiga entra à esquerda
	var viagem := cam1 - cam0
	var vmax := float(_pan.get("max_px_s", 72)) * maxf(float(_pan.get("until", 18.0)), 0.1)
	if viagem > vmax:
		cam0 = cam1 - vmax
	if viagem < 40.0:
		cam0 = cam1 - 40.0
	_cam0 = cam0
	_cam1 = cam1


func _retrato(g: Dictionary, x: float, y: float, quadro: String, qt: Vector2, compacto: bool) -> void:
	var topo := y - qt.y * 0.5 - 6.0
	var moldura := UiTema.textura_rect(_fio, quadro, x, topo)
	moldura.name = "Retrato_%d" % int(g.get("campaign", 0))
	var tex: Texture2D
	var e := {"kind": str(g.get("kind", "disciple")), "look": g.get("look", null)}
	if str(e.kind) == "first":
		tex = UiTema.textura("credits_john_young_pencil")
	else:
		var look: Variant = e.look
		var lk: Dictionary = GameState.disciples.validar_look(look) if look is Dictionary else GameState.disciples.look_padrao.duplicate()
		tex = DiscVisual.textura("mural_portrait_disc", lk, false)
	if tex != null:
		var b := TextureRect.new()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.texture = tex
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b.stretch_mode = TextureRect.STRETCH_SCALE
		if str(e.kind) == "first":
			b.size = tex.get_size()
			b.position = ((qt - b.size) * 0.5).floor()
		elif compacto:
			b.size = Vector2(28, 30)
			b.position = Vector2(floorf((qt.x - 28.0) * 0.5), 3.0)
		else:
			b.size = Vector2(56, 60)
			b.position = Vector2(3, 3)
		UiTema.ignorar(b, "o busto fica dentro do furo da moldura de papel do retrato (empilhado de propósito)")
		moldura.add_child(b)
	var nome := str(g.get("name", "")).to_upper()
	if fileiras > 2:
		nome = "C%d" % int(g.get("campaign", 0))
	var cel := Control.new()
	cel.name = "Nome_%d" % int(g.get("campaign", 0))
	cel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cel.position = Vector2(x - 4.0, topo + qt.y + 1.0)
	cel.size = Vector2(qt.x + 8.0, 9.0)
	_nomes.add_child(cel)
	var l := UiTema.rotulo_centrado(cel, Rect2(Vector2.ZERO, cel.size), nome, UiTema.INK)
	if UiTema.largura_visivel(nome) > qt.x + 8.0:
		l.text = _cortar(nome, qt.x + 8.0)


static func _cortar(texto: String, largura: float) -> String:
	var t := texto
	while t.length() > 1 and UiTema.largura_visivel(t) > largura:
		t = t.substr(0, t.length() - 1)
	return t


# ---------------------------------------------------------------------------------------------- os textos
func _montar_textos() -> void:
	var caixa := Control.new()  # uma só caixa ignorada para todas as faixas de texto (um registro no placar)
	caixa.name = "Textos"
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.size = TELA
	UiTema.ignorar(caixa, "faixas de texto dos créditos (entram e saem por tempo): cada uma cobre a tela para centrar em x 320", true)
	add_child(caixa)
	for ln in _linhas:
		if not (ln is Dictionary):
			continue
		var no := Control.new()
		no.mouse_filter = Control.MOUSE_FILTER_IGNORE
		no.size = TELA
		no.visible = false
		caixa.add_child(no)
		var estilo := str(ln.get("style", "small"))
		var texto := ""
		if str(ln.get("from_data", "")) != "":
			texto = str(_dados.get(str(ln.from_data), ""))
		if texto == "" and str(ln.get("key", "")) != "":
			texto = UiTema.txt(str(ln.key), "")
		texto = texto.to_upper()
		match estilo:
			"logo":
				UiTema.rotulo_centrado(no, Rect2(0, FAIXA_Y - 6.0, 640, 30), "FIGHTCLICKER", UiTema.INK, 3)
			"person":
				UiTema.rotulo_centrado(no, Rect2(0, FAIXA_Y, 640, 16), texto, UiTema.INK, 2)
				var sub := UiTema.txt(str(ln.get("sub", "")), "").to_upper()
				if sub != "":
					UiTema.rotulo_centrado(no, Rect2(0, FAIXA_Y + 22.0, 640, 10), sub, UiTema.G1)
			"title_2x":
				UiTema.rotulo_centrado(no, Rect2(0, FAIXA_Y + 2.0, 640, 16), texto, UiTema.INK, 2)
			_:
				UiTema.rotulo_centrado(no, Rect2(0, FAIXA_Y + 8.0, 640, 10), texto, UiTema.G1)
		_textos.append({"no": no, "at": float(ln.get("at", 0.0)), "seg": float(ln.get("seconds", 2.0))})
