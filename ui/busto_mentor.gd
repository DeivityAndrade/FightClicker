class_name BustoMentor
extends RefCounted
## 9a2: busto 28x30 de um mentor (o John ou um discípulo do mural), o mesmo do MURAL DA ESCOLA, para a fileira da 2ª arte e a fala do mentor.
## Só lê o visual (`look`) que o GameState entrega; nenhuma regra aqui.


## `tipo` = "first" | "disciple"; `campanha` = número da campanha do mentor; `look` = o visual salvo (ou null).
static func textura(tipo: String, campanha: int, look: Variant) -> Texture2D:
	if tipo == "black_cat":  # 10c2: a 3ª escolha de 2ª arte não tem mentor: o capuz pendurado no prego ocupa o lugar do busto (mesmo 28x30)
		return UiTema.textura("mural_portrait_capuz")
	if tipo == "first":
		return UiTema.textura("mural_portrait_john")
	var lk: Dictionary = GameState.disciples.validar_look(look) if look is Dictionary else GameState.disciples.look_padrao.duplicate()
	var simbolo := GameState.simbolo_na_entrada({"campaign": campanha, "kind": tipo})
	return DiscVisual.textura("mural_portrait_disc", lk, simbolo)


## TextureRect do busto na escala `k` (1 = 28x30, 2 = 56x60, ou 0,5 = 14x15), filtro vizinho.
static func rect(pai: Node, tipo: String, campanha: int, look: Variant, x: float, y: float, k: float) -> TextureRect:
	var t := TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture = textura(tipo, campanha, look)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.position = Vector2(x, y)
	t.size = Vector2(roundf(28.0 * k), roundf(30.0 * k))
	pai.add_child(t)
	return t
