class_name JanelaAlbum
extends JanelaBase
## Fase 10a: o ÁLBUM DO ESCONDERIJO (as páginas de quadrinho da chave mundial). Capa, 1 página por vilão vencido (normal ou rara, com o
## selo VERSÃO RARA) e a moldura vazia com "???" para as que faltam. Só lê `GameState.album()` e `GameState.album_capa()`;
## abrir marca as páginas como vistas (`capivarao_fala_dita("album")`). Sem regra aqui.

signal fechar_pedido

const TOPO := 22.0
const ALTURA := 316.0
const PAGINA := Vector2(176, 232)
const X_PAGINA := 116.0
const X_TEXTO := 308.0
const L_TEXTO := 216.0

var _paginas: Array = []  # [{id, locked, rare, image, title, artist, caption, cover}]
var _i := 0
var _conteudo: Control
var _ant: Button
var _prox: Button


func abrir_com(_dados: Dictionary = {}) -> void:
	var capa: Dictionary = GameState.album_capa()
	if not capa.is_empty():
		_paginas.append({"cover": true, "image": str(capa.get("image", "")), "title": str(capa.get("title", "")), "stamp": capa.get("stamp", {})})
	for p in GameState.album():
		_paginas.append(p)
	GameState.capivarao_fala_dita("album")  # as páginas de agora já foram vistas
	moldura("ui_window", Rect2(100, TOPO, 440, ALTURA))
	faixa_titulo("neutral", Rect2(102, TOPO + 2.0, 436, 16), UiTema.txt("comic_album_title", "ÁLBUM DO ESCONDERIJO"))
	_conteudo = Control.new()
	_conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conteudo.size = TELA
	painel.add_child(_conteudo)
	var yb := TOPO + ALTURA - 12.0 - 24.0
	_ant = botao_texto(Rect2(200, yb, 76, 24), "<")
	_ant.pressed.connect(func() -> void: _ir(_i - 1))
	var fechar := botao_texto(Rect2(282, yb, 76, 24), UiTema.txt("album_close", "FECHAR"), UiTema.Y2, "c_btn_foco")
	fechar.pressed.connect(func() -> void: fechar_pedido.emit())
	_prox = botao_texto(Rect2(364, yb, 76, 24), ">")
	_prox.pressed.connect(func() -> void: _ir(_i + 1))
	_ir(0)
	animar_entrada()


func _ir(idx: int) -> void:
	if _paginas.is_empty():
		return
	_i = clampi(idx, 0, _paginas.size() - 1)
	for c in _conteudo.get_children():
		c.queue_free()
		_conteudo.remove_child(c)
	_ant.disabled = _i <= 0
	_prox.disabled = _i >= _paginas.size() - 1
	var p: Dictionary = _paginas[_i]
	var y0 := TOPO + 22.0
	var travada := bool(p.get("locked", false))
	var nome := "comic_page_missing" if travada else str(p.get("image", ""))
	if UiTema.sprite(nome).is_empty():
		nome = "comic_page_missing"
	UiTema.ignorar(UiTema.textura_rect(_conteudo, nome, X_PAGINA, y0), "página de quadrinho: arte pronta 176x232")
	if bool(p.get("cover", false)):
		_etiqueta_da_capa(str(p.get("title", "")), y0)
		_carimbo_da_capa(p.get("stamp", {}), y0)
	var y := y0 + 8.0
	if bool(p.get("cover", false)):
		y = _bloco(UiTema.txt("comic_album_title", "ÁLBUM DO ESCONDERIJO").to_upper(), UiTema.INK, y)
		y += 6.0
		var paginas := _paginas.size() - 1
		var vistas := 0
		for q in _paginas:
			if not bool(q.get("cover", false)) and not bool(q.get("locked", false)):
				vistas += 1
		_bloco(UiTema.txt("album_count", "PÁGINAS: {a} DE {b}", {"a": vistas, "b": paginas}).to_upper(), UiTema.G0, y)
	elif travada:
		_bloco(UiTema.txt("comic_locked", "???"), UiTema.G0, y)
	else:
		y = _bloco(str(p.get("title", "")).to_upper(), UiTema.INK, y)
		y += 4.0
		y = _bloco(str(p.get("artist", "")).to_upper(), UiTema.R1, y)
		y += 6.0
		y = _bloco(str(p.get("caption", "")).to_upper(), UiTema.G0, y)
		if bool(p.get("rare", false)):
			y += 8.0
			var selo := UiTema.txt("comic_rare_label", "VERSÃO RARA").to_upper()
			var w := roundf(UiTema.largura_visivel(selo)) + 14.0
			if int(w) % 2 != 0:
				w += 1.0
			var c := UiTema.nine_patch(_conteudo, "c_carimbo_moldura", Rect2(X_TEXTO, y, w, 16))
			UiTema.rotulo_centrado(c, UiTema.area_nove("c_carimbo_moldura", Vector2(w, 16)), selo, UiTema.R1)
	var n := UiTema.txt("album_page_n", "{a}/{b}", {"a": _i + 1, "b": _paginas.size()})
	var ln := UiTema.rotulo(_conteudo, n, UiTema.G0, X_TEXTO, y0 + PAGINA.y - 9.0)
	UiTema.fixar_direita(ln, X_TEXTO + L_TEXTO, "número da página encostado na borda direita do texto, no pé da página")


## Texto quebrado na coluna da direita; devolve o y de baixo.
func _bloco(texto: String, cor: Color, y: float) -> float:
	var fonte := UiTema.fonte()
	var tam := fonte.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, L_TEXTO, UiTema.TAMANHO_FONTE)
	var linhas := maxi(1, int(roundf(tam.y / fonte.get_height(UiTema.TAMANHO_FONTE))))
	var l := UiTema.rotulo(_conteudo, texto, cor, X_TEXTO, y, L_TEXTO)
	l.size.y = 9.0 * float(linhas)
	l.set_meta("ui_texto_dinamico", true)
	UiTema.alinhar(l, "left")
	return y + 9.0 * float(linhas)


## 10c1: o carimbo FIM DA LENDA na capa (depois de vencer o Visitante): a arte pronta no `cover_pos` da própria arte.
func _carimbo_da_capa(carimbo: Variant, y0: float) -> void:
	if not (carimbo is Dictionary) or (carimbo as Dictionary).is_empty():
		return
	var nome := str((carimbo as Dictionary).get("image", ""))
	if UiTema.sprite(nome).is_empty():
		return
	var cp: Array = UiTema.sprite(nome).get("cover_pos", [30, 156])
	UiTema.ignorar(UiTema.textura_rect(_conteudo, nome, X_PAGINA + float(cp[0]), y0 + float(cp[1])), "carimbo FIM DA LENDA: arte pronta posicionada pelo cover_pos")


## A capa tem a etiqueta creme em branco (`label_rect`): o título vai escrito nela, escuro.
func _etiqueta_da_capa(titulo: String, y0: float) -> void:
	var lr: Array = UiTema.sprite("comic_world_cover").get("label_rect", [27, 29, 130, 28])
	var area := Rect2(X_PAGINA + float(lr[0]), y0 + float(lr[1]), float(lr[2]), float(lr[3]))
	var texto := titulo.to_upper()
	var fonte := UiTema.fonte()
	var tam := fonte.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 8.0, UiTema.TAMANHO_FONTE)
	var linhas := maxi(1, int(roundf(tam.y / fonte.get_height(UiTema.TAMANHO_FONTE))))
	var l := UiTema.rotulo(_conteudo, texto, UiTema.INK, area.position.x + 4.0, area.position.y + roundf((area.size.y - 9.0 * float(linhas)) / 2.0) - 1.0, area.size.x - 8.0, HORIZONTAL_ALIGNMENT_CENTER, false)
	l.size.y = 9.0 * float(linhas)
	l.set_meta("ui_texto_dinamico", true)
	UiTema.ignorar(l, "título escrito na etiqueta da capa (a arte define o retângulo)", true)
