class_name JanelaFalaMentor
extends JanelaBase
## Fase 9a2: a fala do mentor que ensina a 2ª arte. Aparece uma vez por arte (1ª vez na linhagem), logo depois do ESCOLHER da janela da arte.
## 2 balões de 4 s cada (`line_seconds`), no máximo 15 s no total (`max_seconds`), com a voz do mentor (o John ou o discípulo), pulável:
## clique completa o texto e depois passa ao próximo balão; PULAR (ou Esc) encerra. Sem cena e sem câmera: é só uma janela pequena.
## Só lê `GameState.fala_mentor(arte)` e avisa `GameState.fala_mentor_dita(arte)` quando acaba; nenhuma regra aqui.

signal terminou

const JANELA := Rect2(120, 102, 400, 152)
const MOLDURA_X := 134.0
const MOLDURA_Y := 130.0
const BALAO := Rect2(212, 138, 284, 44)
const PASSO_LINHA := 9.0

var _arte := ""
var _dados: Dictionary = {}
var _linhas_texto: Array = []
var _i := -1
var _t := 0.0
var _total_t := 0.0
var _rotulos: Array[Label] = []
var _chars: Array = []
var _visivel := 0
var _total_chars := 0
var _segundos := 4.0
var _fim := false
var _contador: Label
var _player: AudioStreamPlayer
var _timbre := "first"
var _mult := 1.0
var _cps := 28.0
var _balao_painel: Control
var _blip_n := 0
var _rng := RandomNumberGenerator.new()


## `arte` = a arte cuja fala vai passar (`GameState.fala_mentor_pendente()`).
func abrir_com(arte: String) -> void:
	_arte = arte
	_dados = GameState.fala_mentor(arte)
	_rng.randomize()
	moldura("ui_window", JANELA)
	var titulo := UiTema.txt("mural_teaches", "ENSINA {ARTE}", {"ARTE": GameState.nome_arte(arte).to_upper()})
	faixa_titulo("neutral", JANELA, titulo)
	var m: Dictionary = _dados.get("mentor", {})
	# O retrato do mentor numa moldura de mural, com o nome embaixo (centrado na largura da moldura).
	var moldura_t := UiTema.textura_rect(painel, "c_mural_moldura", MOLDURA_X, MOLDURA_Y)
	UiTema.textura_rect(moldura_t, "c_mural_fundo", 3, 3)
	var busto := BustoMentor.rect(moldura_t, str(m.get("kind", "disciple")), int(m.get("campaign", 0)), m.get("look", null), 3.0, 3.0, 2.0)
	UiTema.ignorar(busto, "o busto fica empilhado de propósito sobre o fundo c_mural_fundo dentro do furo da moldura (3,3)")
	var faixa_nome := Control.new()
	faixa_nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa_nome.position = Vector2(MOLDURA_X - 8.0, MOLDURA_Y + 70.0)
	faixa_nome.size = Vector2(78, 10)
	painel.add_child(faixa_nome)
	UiTema.rotulo_centrado(faixa_nome, Rect2(Vector2.ZERO, faixa_nome.size), str(m.get("name", "")).to_upper(), UiTema.WHITE)
	_balao_painel = Control.new()
	_balao_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_balao_painel.size = TELA
	painel.add_child(_balao_painel)
	UiTema.nine_patch(_balao_painel, "c_balao", BALAO)
	_contador = UiTema.rotulo(painel, "", UiTema.G2, 0, BALAO.end.y + 6.0)
	# O botão PULAR no meio da base da janela.
	var larg := 64.0
	var b := UiTema.botao(painel, Rect2(320.0 - larg / 2.0, JANELA.end.y - 28.0, larg, 18), "c_btn_papel_normal")
	b.name = "Pular"
	UiTema.botao_conteudo(b, UiTema.txt("skip_button", "PULAR"), UiTema.INK, 1)
	b.set_meta("ui_pos", "center_h")
	b.pressed.connect(_encerrar)
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_config_voz()
	animar_entrada()
	_proximo()


## Timbre e velocidade da voz do mentor (a mesma conta do Balao: o discípulo usa o timbre "disciple" mais grave).
func _config_voz() -> void:
	var v: Dictionary = _dados.get("voice", {})
	var m: Dictionary = _dados.get("mentor", {})
	_cps = maxf(float(v.get("cps", 26.0)), 1.0)
	if str(m.get("kind", "")) == "first":
		_timbre = "first"
		_mult = 1.0
	else:
		_timbre = "disciple"
		_mult = float(v.get("base_hz", 200.0)) / maxf(1.0, float(GameState.dialogos.voices.get("disciple", {}).get("base_hz", 260.0)))
	_segundos = float(_dados.get("line_seconds", 4.0))


func total_baloes() -> int:
	return (_dados.get("lines", []) as Array).size()


## Mostra o balão `_i + 1` (ou encerra se acabaram, ou se passou do teto de segundos).
func _proximo() -> void:
	var falas: Array = _dados.get("lines", [])
	_i += 1
	if _i >= falas.size() or _total_t >= float(_dados.get("max_seconds", 15.0)):
		_encerrar()
		return
	for l in _rotulos:
		l.queue_free()
	_rotulos.clear()
	_chars.clear()
	var texto := str(falas[_i].get("text", ""))
	_linhas_texto = texto.split("\n")
	_total_chars = 0
	var topo := BALAO.position.y + floorf((BALAO.size.y - PASSO_LINHA * float(_linhas_texto.size())) / 2.0) - 1.0
	for k in _linhas_texto.size():
		var l := UiTema.rotulo(_balao_painel, str(_linhas_texto[k]), UiTema.INK, BALAO.position.x + 10.0, topo + PASSO_LINHA * float(k), 0.0, HORIZONTAL_ALIGNMENT_LEFT, false)
		UiTema.alinhar_motivo(l, "left", "a fala do mentor escreve letra a letra, alinhada à esquerda no balão")
		l.visible_characters = 0
		_rotulos.append(l)
		_chars.append(str(_linhas_texto[k]).length())
		_total_chars += str(_linhas_texto[k]).length()
	_visivel = 0
	_t = 0.0
	_blip_n = 0
	_atualizar_contador()


func _atualizar_contador() -> void:
	_contador.text = "%d/%d" % [_i + 1, total_baloes()]
	_contador.position.x = roundf(BALAO.end.x - UiTema.largura(_contador.text) + 1.0)


func _process(delta: float) -> void:
	if _fim or _i < 0:
		return
	_t += delta
	_total_t += delta
	var alvo := mini(int(floor(_t * _cps)), _total_chars)
	while _visivel < alvo:
		_visivel += 1
		_blip_n += 1
		if _blip_n % 2 == 1:
			_blip(_visivel - 1)
	var resto := _visivel
	for k in _rotulos.size():
		_rotulos[k].visible_characters = clampi(resto, 0, int(_chars[k]))
		resto -= int(_chars[k])
	if _t >= _segundos or _total_t >= float(_dados.get("max_seconds", 15.0)):
		_proximo()


## O som da letra `i` (sem as quebras de linha): a vogal dela (ou a da próxima letra), no timbre do mentor.
func _blip(i: int) -> void:
	var plano := "".join(PackedStringArray(_linhas_texto))
	if i < 0 or i >= plano.length() or not Balao._eh_letra(plano[i]):
		return
	var v := Balao._vogal(plano[i])
	var j := i + 1
	while v == "" and j < plano.length():
		v = Balao._vogal(plano[j])
		j += 1
	if v == "":
		v = "a"
	var f := Balao._som(_timbre, v)
	if f == null:
		return
	_player.stream = f
	_player.volume_db = float(GameState.dialogos.typing.get("blip_volume_db", -8.0))
	_player.pitch_scale = _mult * (1.0 + _rng.randf_range(-0.03, 0.03))
	_player.play()


## Clique: completa o texto do balão; com ele completo, passa ao próximo.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		avancar()
		accept_event()


func avancar() -> void:
	if _fim:
		return
	if _visivel < _total_chars:
		_visivel = _total_chars
		_t = maxf(_t, float(_total_chars) / _cps)
		for k in _rotulos.size():
			_rotulos[k].visible_characters = int(_chars[k])
	else:
		_proximo()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_encerrar()
		get_viewport().set_input_as_handled()


## Fim (acabou ou foi pulada): grava o marco (a fala não repete nesta linhagem) e avisa o Fluxo.
func _encerrar() -> void:
	if _fim:
		return
	_fim = true
	if _player != null:
		_player.stop()
	GameState.fala_mentor_dita(_arte)
	terminou.emit()
