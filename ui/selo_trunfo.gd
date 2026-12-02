extends Control
## P1b: selo do trunfo do aparelho da arte, junto do lutador (só com o foco num aparelho que tem trunfo; some nos outros).
## RITMO (pera): 10 tracinhos que sobem e caem. PEGADA (boneco): barra que enche em 1 min; cheia = brilho e "PEGADA CHEIA".
## CANELA (saco de chute): 3 marcas; com as 3, "PRÓXIMO: CHUTE RODADO" piscando. Só lê `GameState.trunfo_do_foco()`
## (uns 10 vezes por segundo) e não decide nada: o texto e os números vêm prontos da API.

const ALTURA := 23
const Y_LOCAL := 274.0  # na tela y 292: abaixo dos pés do lutador (y 272) e dos números, acima da barra de baixo
const CENTRO_X := 320.0  # meio da sala (lutador em 303 + aparelho em 336)
const PERIODO := 0.1

var _t: Dictionary = {}
var _tempo := 0.0
var _poll := 0.0
var _flash := 0.0  # clarão do CHUTE RODADO
var _largura := 90
var suprimido := false  # a Sala liga durante as cenas (a cena manda na sala)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	size = Vector2(_largura, ALTURA)
	UiTema.alinhar(self, "center_h")  # centrado na largura da sala (x = 320)


func _process(delta: float) -> void:
	_tempo += delta
	_flash = maxf(0.0, _flash - delta)
	_poll -= delta
	if _poll <= 0.0:
		_poll = PERIODO
		atualizar()
	if visible:
		queue_redraw()


## Relê o trunfo do foco: some sem trunfo, ajusta a largura (par, para ficar no meio sem meio pixel) e redesenha.
func atualizar() -> void:
	_t = GameState.trunfo_do_foco()
	visible = not _t.is_empty() and not suprimido
	if _t.is_empty():
		return
	var w := 90
	if str(_t.type) == "marks":
		w = int(ceil(UiTema.largura(_texto_pronto()) / 2.0)) * 2 + 14
	if w != _largura or size.y != ALTURA:
		_largura = w
		size = Vector2(w, ALTURA)
	var pai := get_parent() as Control
	var meio := pai.size.x / 2.0 if pai != null else CENTRO_X
	position = Vector2(roundf(meio - _largura / 2.0), Y_LOCAL)
	queue_redraw()


## O CHUTE RODADO saiu: o selo dá um clarão.
func disparar() -> void:
	_flash = 0.45


func _texto_pronto() -> String:
	return GameState.texto_ui("perk_marks_ready", "PRÓXIMO: CHUTE RODADO")


func _cor_tipo() -> Color:
	match str(_t.get("type", "")):
		"rhythm":
			return UiTema.R3
		"grip":
			return UiTema.B3
	return UiTema.BR3


func _draw() -> void:
	if _t.is_empty():
		return
	var acento := _cor_tipo()
	var w := _largura
	var cheio := bool(_t.get("full", false))
	var pisca := int(_tempo * 4.0) % 2 == 0  # 2 vezes por segundo
	var clarao := _flash > 0.0
	# Fundo escuro com borda de 1 px na cor do trunfo (acende quando cheio e no clarão).
	draw_rect(Rect2(0, 0, w, ALTURA), Color(UiTema.INK, 0.86))
	var borda := acento
	if clarao:
		borda = UiTema.WHITE
	elif cheio:
		borda = UiTema.Y1 if pisca else UiTema.Y2
	draw_rect(Rect2(0, 0, w, 1), borda)
	draw_rect(Rect2(0, ALTURA - 1, w, 1), borda)
	draw_rect(Rect2(0, 0, 1, ALTURA), borda)
	draw_rect(Rect2(w - 1, 0, 1, ALTURA), borda)
	# Linha de texto.
	var texto := str(_t.get("text", ""))
	var cor_texto := UiTema.WHITE
	if str(_t.type) == "marks" and not bool(_t.ready):
		texto = GameState.texto_trunfo(GameState.foco).split(":")[0]  # "CANELA"
	if cheio:
		cor_texto = UiTema.Y1 if pisca else UiTema.Y2
	UiTema.desenhar_texto_centro(self, Rect2(0, 2, w, 9), texto, cor_texto)
	# Medidor.
	match str(_t.type):
		"rhythm":
			_desenhar_tracinhos(acento)
		"grip":
			_desenhar_barra(acento, pisca)
		_:
			_desenhar_marcas(acento, pisca)


func _desenhar_tracinhos(acento: Color) -> void:
	var n := int(_t.max)
	var tw := 6
	var gap := 2
	var total := n * tw + (n - 1) * gap
	var x0 := int((_largura - total) / 2)
	for i in n:
		var cor := acento if i < int(_t.level) else UiTema.D2
		draw_rect(Rect2(x0 + i * (tw + gap), 14, tw, 5), cor)


func _desenhar_barra(acento: Color, pisca: bool) -> void:
	var bw := _largura - 12
	draw_rect(Rect2(6, 14, bw, 5), UiTema.D2)
	var cheio := bool(_t.full)
	var f := int(round(float(bw) * float(_t.frac)))
	if f > 0:
		draw_rect(Rect2(6, 14, f, 5), (UiTema.Y1 if pisca else UiTema.Y2) if cheio else acento)
	draw_rect(Rect2(6, 14, bw, 1), Color(UiTema.WHITE, 0.25))  # brilho no topo da barra


func _desenhar_marcas(acento: Color, pisca: bool) -> void:
	var n := int(_t.marks_max)
	var mw := 7
	var gap := 5
	var total := n * mw + (n - 1) * gap
	var x0 := int((_largura - total) / 2)
	for i in n:
		var x := x0 + i * (mw + gap)
		var acesa := i < int(_t.marks)
		var cor := UiTema.G1
		if acesa:
			cor = (UiTema.Y1 if pisca else UiTema.Y2) if bool(_t.ready) else acento
		draw_rect(Rect2(x + 1, 13, mw - 2, mw), cor)
		draw_rect(Rect2(x, 14, mw, mw - 2), cor)
		if not acesa:  # marca vazia = contorno (miolo escuro)
			draw_rect(Rect2(x + 2, 15, mw - 4, mw - 4), UiTema.D1)
