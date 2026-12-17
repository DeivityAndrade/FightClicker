class_name CenarioDojo
extends Node2D
## Fase 10f1: o que o Dojo no Fim da Realidade tem de próprio na sala (o fundo, o chão e os aparelhos `_dojo` vêm da sala, pelo manifest):
##  - O COMPASSO (gerador): um compasso de desenhista gigante que anda na agulha e traça a roda a lápis azul no chão. Aparece com 1+ unidade;
##    as rodas no chão chegam aos 1, 5, 12 e 25 (`pessoas_desenhadas`). De tempos em tempos traça (8 quadros); ao comprar, traça na hora.
##  - O SINAL do último desafio: a esteirinha gasta com o poste lascado. Só hover (1 linha), sem clique, sem marco, nunca muda.
##  - O RASGO do crítico: o papel atrás da sala rasga e fecha sozinho (4 quadros, `tear_s`), num dos 6 pontos fixos, só tela.
## Só lê o GameState (`quantidade_gerador`, `pessoas_desenhadas`, `sinal_do_dojo`, sinal `dojo_rasgo`); nenhuma regra de jogo aqui.

const GERADOR := "dojo_compass"
const Z_RODA := -30  # no chão, antes da ordem por y
const Z_RASGO := -90  # por cima do fundo (-100) e por baixo dos aparelhos de parede (-40) e da gente
const FOLHA_PARADO := "dojo_compass_idle"
const FOLHA_TRACA := "dojo_compass_draw"
const FOLHA_RODA := "dojo_compass_ring"
const FOLHA_SINAL := "dojo_sign"
const PAUSA_TRACO := 4.0  # segundos parado entre um traço e o próximo
const QUADROS_TRACO := [0, 1, 2, 3, 4, 5, 6, 7]

var _compasso: AnimSprite
var _rodas: Array[Sprite2D] = []
var _sinal: AnimSprite
var _sinal_rect := Rect2()
var _rasgo: Sprite2D
var _rasgo_tween: Tween
var _t := 0.0
var _tracando := false
var _qtd_visivel := -1
var _aceso := false
# --- 11b: o John mais velho na esteirinha (revanche) ---
signal john_clicado
const FOLHA_JOHN_TREINO := "john_old_room_train"
const FOLHA_JOHN_PARADO := "john_old_room_idle"
const FOLHA_JOHN_OLHA := "john_old_room_look"
const FOLHA_JOHN_PRONTO := "john_old_room_ready"
const FOLHA_JOHN_GESTO := "john_old_room_gesture_short"
var _john: AnimSprite
var _john_rect := Rect2()
var _john_estado := "parado"  # treino | pausa | gesto | olha | pronto | parado
var _john_t := 0.0
var _john_prox_gesto := 10.0
var _john_olhando := false
var _john_cena := false


func _ready() -> void:
	visible = false
	var ly: Dictionary = UiTema.manifest().get("layout", {})
	var info: Dictionary = UiTema.manifest().get("by_data_id", {}).get(GERADOR, {})
	_compasso = AnimSprite.new()
	_compasso.definir(FOLHA_PARADO)
	var p: Array = ly.get("dojo_compass_spot", [414, 241])
	_compasso.position = Vector2(float(p[0]), float(p[1]))
	_compasso.z_index = int(p[1])
	_compasso.visible = false
	add_child(_compasso)
	for rid in info.get("rings", []):
		var r: Array = ly.get(str(rid), [])
		if r.size() < 2 or UiTema.sprite(FOLHA_RODA).is_empty():
			continue
		var roda := Sprite2D.new()
		roda.centered = false
		roda.texture = UiTema.textura(FOLHA_RODA)
		roda.offset = -UiTema.pivo(FOLHA_RODA)
		roda.position = Vector2(float(r[0]), float(r[1]))
		roda.z_index = Z_RODA
		roda.visible = false
		add_child(roda)
		_rodas.append(roda)
	var fs: Dictionary = UiTema.sprite(FOLHA_SINAL)
	if not fs.is_empty():
		_sinal = AnimSprite.new()
		_sinal.definir(FOLHA_SINAL)
		var sp: Array = fs.get("spot", ly.get("dojo_sign_spot", [116, 247]))
		_sinal.position = Vector2(float(sp[0]), float(sp[1]))
		_sinal.z_index = int(fs.get("sort_y", sp[1]))
		_sinal.parar(0)
		add_child(_sinal)
		var hr: Array = fs.get("hover_rect", [])
		if hr.size() == 4:
			_sinal_rect = Rect2(float(hr[0]), float(hr[1]), float(hr[2]), float(hr[3]))
	_montar_john(ly)
	_rasgo = Sprite2D.new()
	_rasgo.centered = false
	_rasgo.z_index = Z_RASGO
	_rasgo.visible = false
	add_child(_rasgo)
	GameState.dojo_rasgo.connect(rasgar)
	atualizar()


## A sala liga/desliga o cenário do dojo (só existe no local `dojo`).
func ativar(sim: bool) -> void:
	visible = sim
	if not sim:
		_parar_rasgo()
	atualizar()
	atualizar_john()


## Confere as unidades do COMPASSO: o compasso e quantas rodas estão desenhados. `animar` = acabou de comprar (traça na hora).
func atualizar(animar: bool = false) -> void:
	if _compasso == null:
		return
	var n := GameState.pessoas_desenhadas(GERADOR) if visible else 0
	var tem := n > 0
	var unid := GameState.quantidade_gerador(GERADOR) if visible else 0
	_compasso.visible = tem
	for i in _rodas.size():
		_rodas[i].visible = n > i
	if tem and animar and unid > _qtd_visivel:
		_tracar()
	elif not tem:
		_compasso.parar(0)
		_tracando = false
	elif not _tracando and not _compasso.esta_tocando():
		_compasso.definir(FOLHA_PARADO)
		_compasso.tocar([0, 1], float(UiTema.sprite(FOLHA_PARADO).get("fps", 2.0)), true)
	_qtd_visivel = unid


func _tracar() -> void:
	_tracando = true
	_compasso.definir(FOLHA_TRACA)
	_compasso.tocar(QUADROS_TRACO, float(UiTema.sprite(FOLHA_TRACA).get("fps", 8.0)), false, func() -> void:
		_tracando = false
		_t = 0.0
		_compasso.definir(FOLHA_PARADO)
		_compasso.tocar([0, 1], float(UiTema.sprite(FOLHA_PARADO).get("fps", 2.0)), true))


func _process(delta: float) -> void:
	_processo_john(delta)
	if not visible or not _compasso.visible or _tracando:
		return
	_t += delta
	if _t >= PAUSA_TRACO:
		_t = 0.0
		_tracar()


# --- Sinal do último desafio ---

## O ponto (coordenadas da sala) está em cima do sinal? Só no dojo.
func sinal_em(p: Vector2) -> bool:
	return visible and _sinal != null and not john_visivel() and _sinal_rect.has_point(p)


## Hover de 1 linha do sinal (vem do GameState; nunca grava nada).
func texto_sinal() -> String:
	return str(GameState.sinal_do_dojo().get("hover", ""))


## Quadro 1 (brilho nas farpas) enquanto o mouse está em cima.
func sinal_hover(sobre: bool) -> void:
	if _sinal != null:
		_sinal.parar(1 if sobre else 0)


func retangulo_do_sinal() -> Rect2:
	return _sinal_rect


# --- Rasgo do crítico ---

## `info` vem do sinal `GameState.dojo_rasgo`: {frames, tear_s, spots, sprite, spot, index}. Um rasgo por vez: um crítico novo reinicia no ponto da vez.
func rasgar(info: Dictionary) -> void:
	if not visible or _rasgo == null:
		return
	var nome := str(info.get("sprite", "fx_dojo_tear"))
	var fs: Dictionary = UiTema.sprite(nome)
	if fs.is_empty():
		return
	var ponto: Array = UiTema.manifest().get("layout", {}).get(str(info.get("spot", "")), [])
	if ponto.size() < 2:
		return
	var quadros := maxi(2, int(info.get("frames", fs.get("frames", 4))))
	var total := clampf(float(info.get("tear_s", 0.8)), 0.1, 1.0)
	_parar_rasgo()
	_rasgo.texture = UiTema.textura(nome)
	_rasgo.hframes = quadros
	_rasgo.position = Vector2(float(ponto[0]), float(ponto[1]))
	_rasgo.flip_h = ponto.size() > 2 and int(ponto[2]) != 0
	_rasgo.frame = 0
	_rasgo.visible = true
	# Os tempos de cada quadro são os da arte (80, 300, 300, 250 ms), escalados para caber em `tear_s`.
	var durs: Array = fs.get("durations_ms", [])
	var soma := 0.0
	for d in durs:
		soma += float(d)
	_rasgo_tween = create_tween()
	for i in quadros:
		var q := i
		_rasgo_tween.tween_callback(func() -> void: _rasgo.frame = q)
		var dur := (float(durs[i]) / soma * total) if (durs.size() == quadros and soma > 0.0) else total / float(quadros)
		_rasgo_tween.tween_interval(dur)
	_rasgo_tween.tween_callback(func() -> void: _rasgo.visible = false)


func rasgo_aberto() -> bool:
	return _rasgo != null and _rasgo.visible


## Retângulo do rasgo AGORA (a linha de 62x92 dentro do quadro de 120x120; espelhada quando o ponto é espelhado), em coordenadas da sala.
func retangulo_do_rasgo() -> Rect2:
	if _rasgo == null or not _rasgo.visible:
		return Rect2()
	var x0 := 45.0 if _rasgo.flip_h else 14.0
	return Rect2(_rasgo.position + Vector2(x0, 14.0), Vector2(62, 92))


func _parar_rasgo() -> void:
	if _rasgo_tween != null and _rasgo_tween.is_valid():
		_rasgo_tween.kill()
	_rasgo_tween = null
	if _rasgo != null:
		_rasgo.visible = false


# --- 11b: o John na esteirinha ---

func _montar_john(ly: Dictionary) -> void:
	if UiTema.sprite(FOLHA_JOHN_TREINO).is_empty():
		return
	_john = AnimSprite.new()
	_john.definir(FOLHA_JOHN_TREINO)
	var sp: Array = ly.get("dojo_sign_spot", [116, 247])
	_john.position = Vector2(float(sp[0]), float(sp[1]))
	_john.z_index = int(sp[1]) + 1
	_john.visible = false
	add_child(_john)
	var piv := UiTema.pivo(FOLHA_JOHN_TREINO)
	_john_rect = Rect2(_john.position.x - 14.0, _john.position.y - piv.y + 2.0, 28.0, piv.y)
	_john_prox_gesto = _sortear_gesto()


func _sortear_gesto() -> float:
	var g: Array = GameState.john_na_esteirinha().get("gesture_every_s", [8.0, 14.0])
	return randf_range(float(g[0]), float(g[1]))  # só visual (randf da tela, não o rng do jogo)


func john_visivel() -> bool:
	return _john != null and _john.visible


## A sala liga/desliga o John enquanto uma cena toca (a cena tem o próprio John).
func ocultar_por_cena(sim: bool) -> void:
	_john_cena = sim
	atualizar_john()


## O John aparece em toda estadia no dojo com o marco da vitória (john_na_esteirinha() não vazio).
func atualizar_john() -> void:
	if _john == null:
		return
	var tem := visible and not _john_cena and not GameState.john_na_esteirinha().is_empty()
	if tem and not _john.visible:
		_john.visible = true
		_john_olhando = false
		_treinar()
	elif not tem:
		_john.visible = false
		_john_estado = "parado"


func john_em(p: Vector2) -> bool:
	return john_visivel() and _john_rect.has_point(p)


func john_clicavel() -> bool:
	return john_visivel() and bool(GameState.john_na_esteirinha().get("clickable", false))


func texto_john() -> String:
	return str(GameState.john_na_esteirinha().get("hover", ""))


func retangulo_do_john() -> Rect2:
	return _john_rect


func john_estado() -> String:
	return _john_estado


func _treinar() -> void:
	_john_estado = "treino"
	_john.definir(FOLHA_JOHN_TREINO)
	var n := int(UiTema.sprite(FOLHA_JOHN_TREINO).get("frames", 6))
	var seq: Array = []
	for i in n:
		seq.append(i)
	_john.tocar(seq, float(UiTema.sprite(FOLHA_JOHN_TREINO).get("fps", 6.0)), false, func() -> void:
		if _john_estado == "treino":
			_pausar())


func _pausar() -> void:
	_john_estado = "pausa"
	_john_t = randf_range(1.5, 3.0)
	_john.definir(FOLHA_JOHN_PARADO)
	_john.tocar([0, 1], float(UiTema.sprite(FOLHA_JOHN_PARADO).get("fps", 2.0)), true)


## Mouse em cima: ele vira a cabeça para o cursor (2 quadros); sair: volta ao laço.
func john_hover(sobre: bool) -> void:
	if _john == null or not _john.visible or sobre == _john_olhando:
		return
	_john_olhando = sobre and john_clicavel()
	if _john_olhando:
		_john_estado = "olha"
		_john.definir(FOLHA_JOHN_OLHA)
		_john.parar(1)
	elif _john_estado == "olha":
		_pausar()


## Clique: erguer a guarda (2 quadros, 0,25 s) e abrir a prévia da revanche.
func john_clique() -> void:
	if not john_clicavel():
		return
	_john_estado = "pronto"
	_john.definir(FOLHA_JOHN_PRONTO)
	_john.tocar([0, 1], float(UiTema.sprite(FOLHA_JOHN_PRONTO).get("fps", 8.0)), false, func() -> void:
		john_clicado.emit()
		_john_olhando = false
		_pausar())


func _processo_john(delta: float) -> void:
	if _john == null or not _john.visible:
		return
	match _john_estado:
		"pausa":
			_john_t -= delta
			_john_prox_gesto -= delta
			if _john_prox_gesto <= 0.0 and john_clicavel():  # nunca na frente de janela, luta, fala ou cena
				_john_prox_gesto = _sortear_gesto()
				_gesto()
			elif _john_t <= 0.0:
				_treinar()
		"treino":
			_john_prox_gesto -= delta


func _gesto() -> void:
	_john_estado = "gesto"
	_john.definir(FOLHA_JOHN_GESTO)
	var n := int(UiTema.sprite(FOLHA_JOHN_GESTO).get("frames", 4))
	var seq: Array = []
	for i in n:
		seq.append(i)
	_john.tocar(seq, float(UiTema.sprite(FOLHA_JOHN_GESTO).get("fps", 9.0)), false, func() -> void:
		if _john_estado == "gesto":
			_pausar())
