extends RefCounted
## Fase 12a (Diretor de Arte): troca de paleta da ESCADA DE PAPEL. Referência para o Programador: a mesma conta vale no jogo.
## Troca EXATA de cor (RGB igual, alfa mantido). Só as cores listadas em data/escada_cores.json -> bodies[id].map mudam.

const DATA := "res://data/escada_cores.json"

static func carregar(caminho: String = DATA) -> Dictionary:
	var f := FileAccess.open(caminho, FileAccess.READ)
	if f == null:
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

## Paleta que vale de fato para o corpo (aplica o same_as -> instead).
static func tint_efetivo(cores: Dictionary, corpo: String, tint: String) -> String:
	var b: Dictionary = cores.get("bodies", {}).get(corpo, {})
	if b.get("same_as", "") != "" and b.get("same_as", "") == tint:
		return b.get("instead", tint)
	return tint

## Mapa hex de origem -> Color de destino para (corpo, tint).
static func mapa(cores: Dictionary, corpo: String, tint: String) -> Dictionary:
	var out := {}
	var b: Dictionary = cores.get("bodies", {}).get(corpo, {})
	var t: Dictionary = cores.get("tints", {}).get(tint_efetivo(cores, corpo, tint), {})
	if b.is_empty() or t.is_empty():
		return out
	var m: Dictionary = b.get("map", {})
	for src in m:
		var slot: String = m[src]
		if t.has(slot):
			out[String(src).to_lower()] = Color.html("#" + String(t[slot]))
	return out

## Devolve uma cópia da imagem com as cores trocadas.
static func recolorir(src: Image, troca: Dictionary) -> Image:
	var img := src.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if troca.is_empty():
		return img
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var h := c.to_html(false)
			if troca.has(h):
				var n: Color = troca[h]
				n.a = c.a
				img.set_pixel(x, y, n)
	return img
