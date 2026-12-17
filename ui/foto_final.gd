class_name FotoFinal
extends RefCounted
## Fase 11b: a foto nova (o discípulo que venceu o John + o John mais velho) montada por código, como o retrato do mural. Nunca lê regra: só desenha
## o que `GameState.foto_final()` guardou (nome, visual, arte). Ordem (manifest by_data_id.final_photo): fundo -> discípulo -> busto do John -> moldura.
## Moldura 40x28 (furo 34x22 em (3,3)); na parede apertada da academia a compacta 36x26 (furo 32x22 em (2,2), recorte x 1..32).
## O cartaz do menu usa a mesma foto dentro de `menu_item_foto_final` (em (8,4)).

static var _cache: Dictionary = {}


static func limpar() -> void:
	_cache.clear()


static func _info() -> Dictionary:
	return UiTema.manifest().get("by_data_id", {}).get("final_photo", {})


static func _imagem(nome: String, quadro: int = -1) -> Image:
	var tex := UiTema.textura(nome)
	if tex == null:
		return null
	var im := tex.get_image()
	if im == null:
		return null
	im.convert(Image.FORMAT_RGBA8)
	if quadro >= 0:
		var q := UiTema.tamanho_quadro(nome)
		return im.get_region(Rect2i(quadro * int(q.x), 0, int(q.x), int(q.y)))
	return im


## O discípulo do retrato do mural (28x30) para o recorte da foto. Visual nulo/ inválido = o visual padrão.
static func _busto_discipulo(foto: Dictionary) -> Image:
	var look: Variant = foto.get("look", null)
	var lk: Dictionary = GameState.disciples.validar_look(look) if look is Dictionary else GameState.disciples.look_padrao.duplicate()
	var tex := DiscVisual.textura("mural_portrait_disc", lk, false)
	if tex == null:
		return null
	var im := tex.get_image()
	im.convert(Image.FORMAT_RGBA8)
	return im


## Textura da foto com o visual de `foto` ({look, name, art}). `compacta` = a variante 36x26; `pino` = o quadro da moldura com o percevejo.
static func textura(foto: Dictionary, compacta: bool = false, pino: bool = true) -> Texture2D:
	var chave := "%s|%s|%s" % [var_to_str(foto.get("look", null)), compacta, pino]
	if _cache.has(chave):
		return _cache[chave]
	var info := _info()
	var moldura_id := str(info.get("frame_compact" if compacta else "frame", ""))
	var quadro_m := UiTema.tamanho_quadro(moldura_id)
	if info.is_empty() or UiTema.sprite(moldura_id).is_empty():
		return null
	var dentro: Array = info.get("compact_inner_at" if compacta else "inner_at", [3, 3])
	var im := Image.create(int(quadro_m.x), int(quadro_m.y), false, Image.FORMAT_RGBA8)
	var corte := Rect2i(1, 0, 32, 22) if compacta else Rect2i(0, 0, 34, 22)  # a compacta perde 1 px de cada lado do furo
	var onde := Vector2i(int(dentro[0]), int(dentro[1]))
	var fundo := _imagem(str(info.get("bg", "final_photo_bg")))
	if fundo != null:
		im.blend_rect(fundo, corte, onde)
	var disc := _busto_discipulo(foto)
	if disc != null:
		_blend_cortado(im, disc, corte, onde, 0, 1)
	var john := _imagem(str(info.get("john_bust", "final_photo_john")))
	if john != null:
		im.blend_rect(john, corte, onde)
	var moldura := _imagem(moldura_id, 0 if pino else 1)
	if moldura != null:
		im.blend_rect(moldura, Rect2i(Vector2i.ZERO, moldura.get_size()), Vector2i.ZERO)
	var t := ImageTexture.create_from_image(im)
	_cache[chave] = t
	return t


## Desenha `fonte` (já na coordenada do furo, deslocada de (dx, dy)) só na janela `corte` do furo.
static func _blend_cortado(destino: Image, fonte: Image, corte: Rect2i, onde: Vector2i, dx: int, dy: int) -> void:
	var camada := Image.create(34, 22, false, Image.FORMAT_RGBA8)
	camada.blend_rect(fonte, Rect2i(0, 0, fonte.get_width(), fonte.get_height()), Vector2i(dx, dy))
	destino.blend_rect(camada, corte, onde)


## O cartaz do menu: o cartão 56x54 com a foto (moldura 40x28, sem percevejo) por cima, em (8,4). Nulo se a arte falta.
static func textura_cartaz(foto: Dictionary) -> Texture2D:
	var chave := "cartaz|" + var_to_str(foto.get("look", null))
	if _cache.has(chave):
		return _cache[chave]
	var info := _info()
	var cartao := _imagem(str(info.get("menu_card", "menu_item_foto_final")))
	var f := textura(foto, false, true)
	if cartao == null or f == null:
		return null
	var im := cartao.duplicate() as Image
	var p: Array = UiTema.sprite(str(info.get("menu_card", "menu_item_foto_final"))).get("photo_at", [8, 4])
	var fi := f.get_image()
	fi.convert(Image.FORMAT_RGBA8)
	im.blend_rect(fi, Rect2i(0, 0, fi.get_width(), fi.get_height()), Vector2i(int(p[0]), int(p[1])))
	var t := ImageTexture.create_from_image(im)
	_cache[chave] = t
	return t
