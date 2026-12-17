class_name PapelFim
extends Control
## Fase 11b: o papel que come a cor (passo `paper_wipe`). `ir("in", s)`: o branco cobre a imagem a partir das bordas (quadro 0 vazio -> 7 cheio);
## `ir("out", s)`: a cor volta. Duas versões da arte: a da tela inteira (640x360 x 8 quadros) e a da região da parede da garagem (192x136 x 8, a 2x no mundo).
## Só visual; nenhuma regra.

var _tex: TextureRect
var _atlas: AtlasTexture
var _folha := ""
var _quadros := 8
var _tw: Tween
var _quadro := 0.0


func _init(folha: String = "paper_wipe_screen") -> void:
	_folha = folha
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _ready() -> void:
	var q := UiTema.tamanho_quadro(_folha)
	_quadros = maxi(1, int(UiTema.sprite(_folha).get("frames", 8)))
	size = q
	_atlas = AtlasTexture.new()
	_atlas.atlas = UiTema.textura(_folha)
	_tex = TextureRect.new()
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex.texture = _atlas
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex.size = q
	UiTema.ignorar(_tex, "papel do paper_wipe: textura de borda a borda que cobre a imagem")
	add_child(_tex)
	_pintar(_quadro)


func _pintar(q: float) -> void:
	_quadro = q
	if _atlas == null:
		return
	var i := clampi(int(round(q)), 0, _quadros - 1)
	var s := UiTema.tamanho_quadro(_folha)
	_atlas.region = Rect2(float(i) * s.x, 0, s.x, s.y)
	visible = i > 0


## Cobre/descobre em `seg` s (0 = na hora).
func ir(direcao: String, seg: float) -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	var alvo := float(_quadros - 1) if direcao == "in" else 0.0
	if seg <= 0.0 or not is_inside_tree():
		_pintar(alvo)
		return
	_tw = create_tween()
	_tw.tween_method(_pintar, _quadro, alvo, seg)


func cheio() -> bool:
	return int(round(_quadro)) >= _quadros - 1
