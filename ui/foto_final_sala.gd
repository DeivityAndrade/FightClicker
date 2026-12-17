class_name FotoFinalSala
extends Node2D
## Fase 11b: a foto nova pendurada na parede da sala, ao lado da foto antiga (garagem, academia, centro, complexo, templo) e no dojo. Aparece com o marco da vitória
## final; o ponto vem de `GameState.foto_final_na_sala()` (ponto sem arte no manifest = não desenha). Hover = `hover_text`; clique abre a janela da foto.
## Só lê o GameState; nada de regra.

const Z := -44
var _spr: Sprite2D
var _rect := Rect2()
var _texto := ""


func _ready() -> void:
	_spr = Sprite2D.new()
	_spr.centered = false
	_spr.z_index = Z
	_spr.visible = false
	add_child(_spr)
	atualizar()


func atualizar() -> void:
	if _spr == null:
		return
	var f: Dictionary = GameState.foto_final_na_sala()
	var spot: Array = f.get("spot", []) if f.get("spot", []) is Array else []
	_rect = Rect2()
	_texto = ""
	_spr.visible = false
	if f.is_empty() or spot.size() < 2:
		return
	var compacta := GameState.local_id == "gym"
	var tex := FotoFinal.textura(GameState.foto_final(), compacta, true)
	if tex == null:
		return
	_spr.texture = tex
	_spr.position = Vector2(float(spot[0]), float(spot[1]))
	_spr.visible = true
	_rect = Rect2(_spr.position, tex.get_size())
	_texto = str(f.get("hover_text", ""))


func em(p: Vector2) -> bool:
	return _spr != null and _spr.visible and _rect.has_point(p)


func texto() -> String:
	return _texto


func retangulo() -> Rect2:
	return _rect
