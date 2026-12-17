class_name LutaJohn
extends RefCounted
## Fase 11a: o que só a luta da ULTIMA LUTA (o John Bullet mais velho, no dojo) tem na tela. Tudo visual: o motor já decidiu a luta (`luta.john` = o roteiro do urso:
## events stand|arm|heavy|open|close|claw|paw_lost; `luta.final` = o fim, o "faltou", o motivo e a fala). Aqui só se escolhe a pose, o som e o efeito.
## Roteiro: docs/fases/fase11a-storyboard.md. As regras J1-J7:
##  J1/J2 os dois toques (pose `gesture_short`, som `tap_glove` x2 com 0,22 s, 2 faíscas creme) são o aviso; o texto TOC, TOC. é o último canal e só sai no 1º aviso;
##  J3 o gancho (`heavy_hook`) sai sempre 1,0 s depois do 1º toque (o motor garante); J4 o arco é curvo e creme; J5 golpe comum não interrompe o aviso (ele balança
##  e continua carregando); J6 o cenário não anda; J7 K.O. e derrota à vista, primeiro e sozinhos.
## A tela (`tela_luta.gd`) só chama `_ur.*` em poucos pontos (a mesma interface do urso). Nada aqui sorteia ou calcula resultado.
## O Reencontro (1ª vez do save) é a cena `reencontro_final` (data/cutscenes) tocada pelo CenaPlayer: a tela segura o relógio da luta em -intro_seconds (`_pre == "john"`).

const AVISO_VIDA := 0.7
const AVISO_INTERVALO := 1.2
const Z_PORTA_ATRAS := 319  # a porta na frente do John enquanto ele está atrás dela (R3)
const Z_PORTA_FUNDO := -40
const Z_FX := 420
const JANELA := Rect2(128, 52, 384, 272)
const MAX_CENA_S := 40.0

## Só para testes: outro id de cena (o arquivo precisa estar em data/cutscenes).
static var cena_id := "reencontro_final"

var t  # a TelaLuta
var j: Dictionary = {}  # luta.john
var fin: Dictionary = {}  # luta.final
var cfg: Dictionary = {}  # john.screen (tempos do aviso)
var fase := "guarda"  # guarda | stand (aviso e carga) | open (janela depois do gancho)
var preso := false
var _hud: Dictionary = {}  # manifest by_data_id.john_hud
var _sinal: AnimSprite
var _porta: AnimSprite
var _fx: Dictionary = {}
var _fx_i: Dictionary = {}
var _aviso: Control
var _subiu: Dictionary = {}  # chave do aviso -> true se ele começou (estava livre)
var _texto_dado := false
var _fim_real := 0.0
var _tween_pos: Tween
# --- a cena do Reencontro ---
var _player: CenaPlayer
var _em_cena := false
var _pt := 0.0
var _beams: Array = []  # 3 sprites (feixes brancos)
var _beams_on: Array = [false, false, false]
var _janela_rect := Rect2(0, 0, 640, 360)
var _barras: Control
var _barras_r: Array = []
var _tween_janela: Tween
var _cartao: Control
var _atores: Dictionary = {}  # id do ator da cena -> 0 (discípulo) | 1 (John)
var _loops: Dictionary = {}
var _props: Dictionary = {}
var _tween_move: Tween
var _tween_lampada: Tween
var _fala_id := ""
var _marco := "cena_reencontro_final"


func _init(tela_) -> void:
	t = tela_
	var l: Dictionary = t.luta
	j = l.get("john", {}) if l.get("john", {}) is Dictionary else {}
	fin = l.get("final", {}) if l.get("final", {}) is Dictionary else {}
	cfg = j.get("screen", {}) if j.get("screen", {}) is Dictionary else {}


## A luta é a da última luta? (o motor mandou o roteiro e o bloco do fim)
static func e_john(luta: Dictionary) -> bool:
	return luta.get("john", null) is Dictionary and not (luta.get("john") as Dictionary).is_empty() and luta.get("final", null) is Dictionary


func _l1() -> Dictionary:
	return t._l[1]


func _l0() -> Dictionary:
	return t._l[0]


func _num(chave: String, padrao: float) -> float:
	return float(cfg.get(chave, _hud.get(chave, padrao)))


func _toques() -> Array:
	var a = cfg.get("taps_at_s", _hud.get("taps_at_s", [0.11, 0.33]))
	return a if a is Array and a.size() >= 2 else [0.11, 0.33]


func _ponto(chave: String, padrao: Array) -> Vector2:
	var p: Array = _hud.get(chave, padrao)
	return Vector2(float(p[0]), float(p[1]))


## O nome do John no HUD (já em caixa alta pelo chamador): ele só é "John Bullet" depois do Reencontro, e a luta grava o marco antes de abrir a tela.
func nome_hud() -> String:
	return str(fin.get("name", "John Bullet"))


## Retrato do HUD: o retrato mais velho (nada de silhueta: a luta só abre depois da prévia, e o nome só some antes do Reencontro, na prévia).
func retrato_hud(info: Dictionary) -> String:
	return str(info.get("portrait", ""))


## A luta acabou: avisa o player da cena (para o zumbido em laço) e solta os sons nossos.
func fim_da_luta() -> void:
	for id in _loops.keys():
		_parar_laco(str(id))
	if _player != null and is_instance_valid(_player):
		_player.fim_da_luta()


# ---------------------------------------------------------------------------------------------- montagem

func montar() -> void:
	_hud = UiTema.manifest().get("by_data_id", {}).get("john_hud", {})
	_subiu.clear()
	_texto_dado = false
	_fx.clear()
	_fx_i.clear()
	_aviso = null
	_em_cena = false
	_beams.clear()
	_props.clear()
	_loops.clear()
	_barras = null
	_cartao = null
	_player = null
	fase = "guarda"
	preso = false
	var nome_sinal := str(_hud.get("sign", "arena_dojo_sign"))
	if not UiTema.sprite(nome_sinal).is_empty():
		_sinal = t._anim(nome_sinal, _ponto("sign_spot", [346, 318]), -30)
	var nome_porta := str(_hud.get("door", "final_door_pencil"))
	if not UiTema.sprite(nome_porta).is_empty():
		_porta = t._anim(nome_porta, _ponto("door_pos", [370, 150]), Z_PORTA_FUNDO)
		_porta.parar(int(_hud.get("door_quadro", 2)))
		_props["door"] = _porta
	for nome in [str(_hud.get("spark", "fx_tap_spark"))]:
		if UiTema.sprite(nome).is_empty():
			continue
		var lista: Array = []
		for i in 4:
			var a: AnimSprite = t._anim(nome, Vector2.ZERO, Z_FX)
			a.visible = false
			lista.append(a)
		_fx[nome] = lista
		_fx_i[nome] = 0
	var res: Dictionary = t.luta.get("result", {})
	_fim_real = float(res.get("t_ko", res.get("t_end", 0.0))) if bool(res.get("ko", false)) else float(res.get("t_end", 0.0))
	# a fala do John na derrota: o `outro_fala` de sempre (balão antes da janela), voz dele
	var rev_vitoria := bool(fin.get("win", false)) and str(fin.get("kind", "")) == "rematch" and str(fin.get("win_text", "")) != ""  # 11b: 1 fala curta na revanche vencida
	if rev_vitoria or (not bool(fin.get("win", false)) and str(fin.get("defeat_text", "")) != ""):
		t.luta["outro_fala"] = {"id": str(fin.get("win_line", "rematch_win")) if rev_vitoria else str(fin.get("defeat_line", "final_defeat")), "speaker": "first",
			"text": str(fin.win_text) if rev_vitoria else str(fin.defeat_text), "name": "john"}
		var timbre := "first_old" if GameState.dialogos.voices.has("first_old") else "first"
		t._cue(_fim_real + 0.05, func() -> void:
			t._balao.timbre_fala = timbre
			t._balao.fechou.connect(func(_i: String, _q: String) -> void: t._balao.timbre_fala = "", CONNECT_ONE_SHOT))


func _fx_tocar(nome: String, p: Vector2) -> void:
	if not _fx.has(nome):
		return
	var lista: Array = _fx[nome]
	var i: int = int(_fx_i[nome])
	_fx_i[nome] = (i + 1) % lista.size()
	var a: AnimSprite = lista[i]
	a.definir(nome)
	a.position = Vector2(roundf(p.x), roundf(p.y))
	a.visible = true
	var seq: Array = []
	for q in a.hframes:
		seq.append(q)
	a.tocar(seq, float(UiTema.sprite(nome).get("fps", 12.0)), false, func() -> void:
		if is_instance_valid(a):
			a.visible = false)


# ---------------------------------------------------------------------------------------------- pose e estado

## A pose parada dele agora (o `_repouso` da tela pergunta): guarda (idle = `guard`), carregando o gancho, janela aberta (braços baixos), preso.
func pose_repouso() -> String:
	if preso:
		return "held_clinch"
	match fase:
		"stand":
			return "heavy_wind"
		"open":
			return "stand_arms_low"
	return "idle"


## Depois de a tela pôr a folha de repouso: o aviso segura o quadro de carga, a guarda e a janela respiram em 2 quadros.
func ajustar_repouso(spr: AnimSprite) -> void:
	if preso:
		return
	match fase:
		"stand":
			spr.parar(2)
		_:
			spr.tocar([0, 1], 2.0, true)


## Filtro do `_tocar(1, acao)`: durante o aviso ele não esquiva nem bloqueia (J5): balança (`hit`) e continua carregando.
func filtrar_acao(acao: String) -> String:
	if fase == "stand" and not preso:
		if acao == "dodge":
			return ""
		if acao == "block":
			return "hit"
	return acao


## A animação do golpe DELE: o gancho (`paw`) é o `heavy_hook`; os curtos alternam `jab` e `cross_short`.
func anim_do_ataque(e: Dictionary, anim: String, no_chao: bool) -> String:
	if no_chao:
		return anim
	if str(e.get("bear_move", "")) == "paw":
		return "heavy_hook" if t._existe_anim(1, "heavy_hook") else anim
	if preso:
		return anim
	var curto := "cross_short" if int(roundf(float(e.get("t", 0.0)) * 100.0)) % 2 == 0 else "jab"
	return curto if t._existe_anim(1, curto) else anim


func reacao_do_golpe(_e: Dictionary, reacao: String) -> String:
	return reacao


## Um golpe seu entrou nele: derrubado ou preso, o aviso acaba (ele não está mais livre); golpe comum não interrompe (J5).
func ao_golpe_seu(e: Dictionary) -> void:
	if int(e.get("who", 0)) != 0:
		return
	preso = bool(e.get("clinch", preso)) and str(e.get("phase_after", "standing")) != "ground"
	if str(e.get("phase_after", "standing")) == "ground" or preso:
		fase = "guarda"


## O número deste golpe seu é dourado? (a janela de 1 s depois do gancho: o motor marca `posture == open`; a convenção do urso)
func dourado(e: Dictionary) -> bool:
	return int(e.get("who", 0)) == 0 and str(e.get("posture", "")) == "open"


## Nada de brilho dourado no John (storyboard §6.3): só o número dourado.
func brilho_do_numero(_origem: Vector2, _texto: String) -> void:
	pass


func nome_ko(nome: String) -> String:
	return nome


func _livre() -> bool:
	var l := _l1()
	if str(l.estado) in ["ko", "preso"] or preso:
		return false
	return t._fase_visual != "ground"


# ---------------------------------------------------------------------------------------------- a régua do aviso de texto

func aviso_livre() -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	return t._clock - float(t._aviso_t) >= AVISO_VIDA + AVISO_INTERVALO - 1.0e-6


func aviso_menor_livre() -> bool:
	return aviso_livre()


## TOC, TOC. sobe de cima da cabeça dele (y fixo) e some em 0,7 s. Só no 1º aviso de cada luta.
func _aviso_texto() -> void:
	var texto := str(j.get("first_warning_text", "")).to_upper()
	if texto == "":
		return
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var x := clampf(roundf(base.x - 5.0 - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y - 79.0 - 34.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := Control.new()
	a.name = "AvisoJohn"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(w, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	_aviso = a
	var placa := ColorRect.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(w + 6.0, 20)
	a.add_child(placa)
	var rot := UiTema.rotulo(a, texto, UiTema.CREAM, 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	t._aviso_t = t._clock
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, AVISO_VIDA * 0.3).set_delay(AVISO_VIDA * 0.7)
	tw.tween_callback(a.queue_free)


# ---------------------------------------------------------------------------------------------- agenda da luta

func _chave(tp: float) -> int:
	return int(roundf(tp * 1000.0))


## Os eventos do roteiro (`john.events`) viram quadros e sons. Chamado por `_agendar_tudo` depois dos eventos de luta.
func agendar() -> void:
	var gesto := _num("gesture_s", 0.44)
	var carga := _num("wind_from_s", 0.44)
	for e in j.get("events", []):
		var te := float(e.t)
		if te >= _fim_real - 1.0e-9 and str(e.kind) != "stand":
			continue
		match str(e.kind):
			"stand":
				var k := _chave(te)
				t._cue(te, func() -> void: _subir(k))
				for tp in _toques():
					t._cue(te + float(tp), func() -> void: _toque(k))
				t._cue(te + carga, func() -> void: _carregar(k))
				if te + gesto < _fim_real:
					pass
			"paw_lost":
				t._cue(te, func() -> void: _perdida())
			"open":
				t._cue(te, func() -> void: _abrir())
			"close":
				t._cue(te, func() -> void: _fechar())
	# A versão curta do Reencontro (C2): os dois toques da entrada, ANTES do LUTEM! (assinatura; J1 vale entre o LUTEM! e o fim).
	if not (tem_cena() and not TelaLuta.pular_entrada):
		var intro := float(t.luta.get("intro_seconds", 1.5))
		t._cue(-intro + 0.30, func() -> void: _gesto_de_entrada())
		for tp in _toques():
			t._cue(-intro + 0.30 + float(tp), func() -> void: _toque(-1))


func _gesto_de_entrada() -> void:
	if str(_l1().estado) == "ko":
		return
	t._tocar(1, "gesture_short")


func _subir(k: int) -> void:
	if not _livre():
		return  # não estava livre quando o aviso começaria: sem toques, sem texto, sem gancho (o motor já virou curto)
	_subiu[k] = true
	fase = "stand"
	_l1().estado = "idle"
	t._tocar(1, "gesture_short")
	if not _texto_dado:
		_texto_dado = true
		if aviso_livre():
			_aviso_texto()


func _toque(k: int) -> void:
	if k >= 0 and not _subiu.get(k, false):
		return
	if str(_l1().estado) == "ko":
		return
	t.sfx.tap_glove()
	var base: Vector2 = _l1().base
	_fx_tocar(str(_hud.get("spark", "fx_tap_spark")), base + _ponto("spark_at", [-16, -56]))


func _carregar(k: int) -> void:
	if not _subiu.get(k, false) or fase != "stand" or str(_l1().estado) == "ko":
		return
	var spr: AnimSprite = _l1().spr
	spr.definir(t._nome(1, "heavy_wind"))
	spr.tocar([0, 1, 2], float(UiTema.sprite(spr.nome_sprite).get("fps", 5.0)), false)
	t.sfx.john("wind")


func _perdida() -> void:
	if fase == "stand":
		fase = "guarda"


func _abrir() -> void:
	if str(_l1().estado) == "ko":
		return
	fase = "open"
	var spr: AnimSprite = _l1().spr
	if str(spr.nome_sprite) != t._nome(1, "heavy_hook") or not spr.esta_tocando():
		t._repouso(1)


func _fechar() -> void:
	if fase != "open":
		return
	fase = "guarda"
	var spr: AnimSprite = _l1().spr
	if str(_l1().estado) != "ko" and not spr.esta_tocando():
		t._repouso(1)


## Efeitos do ataque dele (chamado por `_agendar_evento` com o contato em `tc`): o gancho tem som, arco curvo creme, poeira do pé de trás.
func ao_agendar_ataque(_e: Dictionary, tc: float, antes: float, anim: String) -> void:
	if anim != "heavy_hook":
		return
	t._cue(tc - antes - 0.05, func() -> void: t.sfx.john("heavy"))
	t._cue(tc, func() -> void: _l1().spr.z_index = TelaLuta.Z_ATACANTE)
	t._cue(tc, func() -> void: _arco())
	t._cue(tc + 0.05, func() -> void: _poeira())


## O arco do gancho: 2 px, creme, curvo (J4), 0,1 s.
func _arco() -> void:
	if str(_l1().estado) == "ko":
		return
	var base: Vector2 = _l1().base
	var linha := Line2D.new()
	linha.width = 2.0
	linha.default_color = UiTema.CREAM
	linha.antialiased = false
	linha.z_index = Z_FX
	var pts := PackedVector2Array()
	for i in 9:
		var a := lerpf(PI * 1.05, PI * 1.85, float(i) / 8.0)
		pts.append(Vector2(roundf(base.x - 14.0 + cos(a) * 22.0), roundf(base.y - 52.0 + sin(a) * 18.0)))
	linha.points = pts
	t._mundo.add_child(linha)
	var tw: Tween = linha.create_tween()
	tw.tween_interval(0.06)
	tw.tween_property(linha, "modulate:a", 0.0, 0.06)
	tw.tween_callback(linha.queue_free)


func _poeira() -> void:
	var base: Vector2 = _l1().base
	t._tocar_fx("fx_dust_fall", base + Vector2(14, 0), true)


## X2 (derrota): ele não comemora: baixa a guarda nas marcas e olha (stand_arms_low). Sério.
func volta_ao_banco() -> void:
	var l := _l1()
	fase = "open"
	preso = false
	l.estado = "idle"
	t._repouso(1)


# ---------------------------------------------------------------------------------------------- a cena do Reencontro

func tem_cena() -> bool:
	return bool(fin.get("first_time", false)) and not CenaDados.carregar_cena(cena_id).is_empty()


## Começa a entrada (chamado por `_iniciar_pre`). Primeira vez do save: a cena `reencontro_final` (versão full, 21,6 s, pulável); depois: nada (a versão curta é
## só os dois toques da entrada, em `agendar`). true = a tela fica em `_pre == "john"` (o relógio da luta espera). Mesma semente = mesmo resultado.
func entrada() -> bool:
	if TelaLuta.pular_entrada or not tem_cena():
		_posicionar_final()
		return false
	_player = CenaPlayer.new(GameState)
	_player.ler_teclado = false
	t.add_child(_player)
	_player.evento.connect(_ao_evento)
	_player.luta_comecou.connect(_terminar_cena)
	_player.cena_terminada.connect(func(_p: bool) -> void: _terminar_cena())
	# O marco já foi gravado pela luta antes de a tela abrir: a versão full precisa ver o save "como antes" só para compilar.
	var marcos: Dictionary = GameState.escola.get("milestones", {})
	var tinha: Variant = marcos.get(_marco, null)
	if tinha != null:
		marcos.erase(_marco)
	var ok := _player.iniciar(cena_id)
	if tinha != null:
		marcos[_marco] = tinha
	if not ok:
		_player.queue_free()
		_player = null
		_posicionar_final()
		return false
	GameState.final_marcar_reencontro()
	_em_cena = true
	t._pre = "john"
	t._pre_t = 0.0
	_pt = 0.0
	_montar_barras()
	t._hud.visible = false
	var ini: Dictionary = _player.mundo().atores
	for id in ini:
		var a: Dictionary = ini[id]
		var i := 0 if str(a.get("personagem", "")) in ["current_player"] or str(id) == "player" else 1
		_atores[str(id)] = i
		if i == 1:
			_colocar(1, a.get("pos", [423, 256]))
			_mostrar(1, bool(a.get("visible", true)))
	_porta.parar(0)  # fechada
	_porta.z_index = Z_PORTA_ATRAS
	_tocar_folha(1, "stand_arms_low", true)
	t.sfx.publico(-16.0)
	return true


## O estado final (o do R10 / C3): John nas marcas de guarda, porta emperrada ao fundo, tela inteira.
func _posicionar_final() -> void:
	if _porta != null:
		_porta.parar(int(_hud.get("door_quadro", 2)))
		_porta.z_index = Z_PORTA_FUNDO


func _colocar(i: int, p: Variant) -> void:
	var l: Dictionary = t._l[i]
	var v := Vector2(float(p[0]), float(p[1]))
	l.spr.position = v
	l.sombra.position = v + Vector2(0, -1)


func _mostrar(i: int, sim: bool) -> void:
	var l: Dictionary = t._l[i]
	l.spr.visible = sim
	l.sombra.visible = sim


func _tocar_folha(i: int, anim: String, laco: bool, quadros: Array = [], fps: float = 0.0) -> void:
	var l: Dictionary = t._l[i]
	var nome: String = t._nome(i, anim)
	if UiTema.sprite(nome).is_empty() and anim.begins_with("old_"):
		nome = t._nome(i, anim.trim_prefix("old_"))
	if UiTema.sprite(nome).is_empty():
		return
	var spr: AnimSprite = l.spr
	spr.definir(nome)
	var seq: Array = []
	if quadros.size() == 2:
		for q in range(int(quadros[0]), int(quadros[1]) + 1):
			seq.append(q)
	else:
		for q in spr.hframes:
			seq.append(q)
	var f := fps if fps > 0.0 else float(UiTema.sprite(nome).get("fps", 8.0))
	spr.tocar(seq, f, laco)
	if seq.size() == 1:
		spr.parar(int(seq[0]))


func _montar_barras() -> void:
	_barras = Control.new()
	_barras.name = "JanelaDaCena"
	_barras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barras.z_index = 1000
	UiTema.ignorar(_barras, "pilares e faixas ink da janela da cena: ColorRects de borda a borda (a janela abre e fecha)")
	t.add_child(_barras)
	for i in 4:
		var c := ColorRect.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.color = UiTema.INK
		_barras.add_child(c)
		_barras_r.append(c)
	_pintar_janela(Rect2(0, 0, 640, 360))


func _pintar_janela(r: Rect2) -> void:
	_janela_rect = r
	if _barras == null or _barras_r.size() < 4:
		return
	var partes := [Rect2(0, 0, 640, r.position.y), Rect2(0, r.end.y, 640, 360.0 - r.end.y),
		Rect2(0, r.position.y, r.position.x, r.size.y), Rect2(r.end.x, r.position.y, 640.0 - r.end.x, r.size.y)]
	for i in 4:
		var c: ColorRect = _barras_r[i]
		var p: Rect2 = partes[i]
		c.position = p.position
		c.size = Vector2(maxf(p.size.x, 0.0), maxf(p.size.y, 0.0))
		c.visible = p.size.x > 0.5 and p.size.y > 0.5


func _janela(destino: Rect2, seg: float) -> void:
	if _tween_janela != null and _tween_janela.is_valid():
		_tween_janela.kill()
	if seg <= 0.0:
		_pintar_janela(destino)
		return
	var de := _janela_rect
	_tween_janela = t.create_tween()
	_tween_janela.tween_method(func(k: float) -> void:
		_pintar_janela(Rect2(de.position.lerp(destino.position, k), de.size.lerp(destino.size, k))), 0.0, 1.0, seg)


func _feixes(i: int, on: bool) -> void:
	if _beams.is_empty():
		var nome: String = str(_hud.get("beams", "arena_dojo_beams"))
		if UiTema.sprite(nome).is_empty():
			return
		var tex := UiTema.textura(nome)
		for k in 3:
			var x0: int = [0, 258, 386][k]
			var x1: int = [258, 386, 640][k]
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(x0, 0, x1 - x0, 360)
			var s := Sprite2D.new()
			s.centered = false
			s.texture = at
			s.position = Vector2(x0, 0)
			s.z_index = 900
			s.visible = false
			s.set_meta("x0", x0)
			t._mundo.add_child(s)
			_beams.append(s)
	if i >= 0 and i < _beams.size():
		(_beams[i] as Sprite2D).visible = on


func passo(delta: float) -> void:
	_pt += delta
	t._pre_t = _pt
	for k in _beams.size():
		var s: Sprite2D = _beams[k]
		if s.visible:
			s.position.x = float(s.get_meta("x0")) + roundf(sin(_pt * 3.2 + float(k) * 1.7) * 14.0)
	if _pt >= MAX_CENA_S:
		_terminar_cena()


## Clique, ESPAÇO ou ESC a partir de 0,3 s: corta para o estado do R10 e começa a luta. Não muda nada na luta.
func pular() -> void:
	if not _em_cena or _player == null:
		return
	if _player.pode_pular():
		_player.pular()


func _ao_evento(ev: Dictionary) -> void:
	match str(ev.get("tipo", "")):
		"ui":
			t._hud.visible = ev.get("hide", null) == null
		"light":
			_luz(str(ev.get("id", "")), bool(ev.get("on", false)))
		"name_card":
			_cartao_nome(ev)
		"frame":
			var w = ev.get("window", "full")
			_janela(JANELA if not (w is Array) else Rect2(float(w[0]), float(w[1]), float(w[2]), float(w[3])) if (w as Array).size() == 4 and not (float(w[2]) >= 640.0) else Rect2(0, 0, 640, 360), float(ev.get("seconds", 0.0)))
		"pose":
			_pose(ev)
		"move":
			_mover(ev)
		"show", "hide":
			var ator := str(ev.get("ator", ""))
			if _atores.has(ator):
				_mostrar(int(_atores[ator]), str(ev.tipo) == "show")
		"face":
			if str(ev.get("face", "")) == "head_up_1px" and _atores.has(str(ev.get("ator", ""))):
				var l: Dictionary = t._l[int(_atores[str(ev.ator)])]
				l.spr.position.y -= 1.0
		"prop":
			_prop(ev)
		"sound":
			_som(ev)
		"fx":
			_efeito(ev)
		"camera":
			_camera(ev)
		"shake":
			t._tremer(int(ev.get("px", 1)), float(ev.get("seconds", 0.1)))
		"say":
			_falar(ev)


func _luz(id: String, on: bool) -> void:
	if id.begins_with("spot_"):
		var i := int(id.trim_prefix("spot_")) - 1
		_feixes(i, on)
		if not on:
			t.sfx.john("spot_off")
	elif id == "lamp" and t._bg_spr != null:
		t._bg_spr.modulate = Color.WHITE if on else Color(0.62, 0.62, 0.62)


func _cartao_nome(ev: Dictionary) -> void:
	var chave := str(ev.get("text_key", ""))
	var texto := GameState.texto_ui(chave, str(fin.get("name", ""))) if chave != "" else str(fin.get("name", ""))
	var seg := float(ev.get("seconds", 1.5))
	if is_instance_valid(_cartao):
		_cartao.queue_free()
	if str(ev.get("style", "plain")) == "show":
		t._texto_banner(texto.to_upper(), UiTema.Y2, 2)
		t.sfx.john("drum")
		_depois(seg, func() -> void:
			if is_instance_valid(t) and t.ativa:
				t._esconder_banner())
		return
	var p: Array = ev.get("pos", [346, 331]) if ev.get("pos", []) is Array and (ev.get("pos", []) as Array).size() == 2 else [346, 331]
	var c := Control.new()
	c.name = "NomeDaCena"
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = 1010
	t.add_child(c)
	UiTema.rotulo_centrado(c, Rect2(float(p[0]) - 80.0, float(p[1]) - 3.0, 160.0, 9.0), texto.to_lower(), UiTema.CREAM, 1, false, "center_h")
	_cartao = c
	_depois(seg, func() -> void:
		if is_instance_valid(c):
			c.queue_free())


func _pose(ev: Dictionary) -> void:
	var ator := str(ev.get("ator", ""))
	if not _atores.has(ator):
		return
	var i := int(_atores[ator])
	var anim := str(ev.get("anim", ""))
	var quadros: Array = ev.get("frames", []) if ev.get("frames", []) is Array else []
	var fps := float(ev.get("fps", 0.0))
	if fps <= 0.0 and anim == "gesture_slow" and quadros.size() == 2 and int(quadros[0]) >= 5:
		fps = 9.0  # os toques do gesto lento: quadros 5-7 a 9 fps (0,22 s entre eles)
	if i == 1 and (anim == "walk" or anim == "stand_arms_low" or anim == "guard"):
		pass
	_tocar_folha(i, anim, bool(ev.get("loop", false)), quadros, fps)


func _mover(ev: Dictionary) -> void:
	var ator := str(ev.get("ator", ""))
	if not _atores.has(ator):
		return
	var i := int(_atores[ator])
	var l: Dictionary = t._l[i]
	var para: Array = ev.get("to", [0, 0])
	var seg := float(ev.get("seconds", 0.0))
	var alvo := Vector2(float(para[0]), float(para[1]))
	if i == 1:
		_porta.z_index = Z_PORTA_FUNDO  # ele já passou por baixo: a porta volta para trás
	if seg <= 0.0:
		_colocar(i, para)
		return
	_tocar_folha(i, str(ev.get("anim", "walk")), true)
	var de: Vector2 = l.spr.position
	if _tween_move != null and _tween_move.is_valid():
		_tween_move.kill()
	_tween_move = t.create_tween()
	_tween_move.tween_method(func(k: float) -> void: _colocar(i, de.lerp(alvo, k)), 0.0, 1.0, seg)


func _prop(ev: Dictionary) -> void:
	var id := str(ev.get("id", ""))
	var spr: AnimSprite = _props.get(id, null)
	if spr == null:
		return
	if ev.get("visible", null) != null:
		spr.visible = bool(ev.visible)
	var anim := str(ev.get("anim", ""))
	if anim != "":
		var mapa: Dictionary = UiTema.sprite(spr.nome_sprite).get("anim", {})
		if mapa.has(anim):
			var seq: Array = (mapa[anim] as Array).duplicate()
			var fps := float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0))
			if seq.size() == 1:
				spr.parar(int(seq[0]))
			else:
				spr.tocar(seq, fps, false)
	elif ev.get("frame", null) != null:
		spr.parar(int(ev.frame))


func _som(ev: Dictionary) -> void:
	var id := str(ev.get("id", ""))
	if id == "":
		return
	var vol := float(ev.get("volume", 1.0))
	if bool(ev.get("stop", false)):
		_parar_laco(id)
		return
	if bool(ev.get("loop", false)):
		_laco(id, vol)
		return
	if id == "relay_tuc":
		t.sfx.john("spot_off")  # o estalo do holofote: som proprio (a cena ainda cita o reserva)
	elif id == "tap_glove":
		t.sfx.tap_glove()
	else:
		t.sfx.por_id(id, vol)


func _laco(id: String, vol: float) -> void:
	if _loops.has(id):
		return
	var caminho := "res://assets/sfx/%s.wav" % id
	if not ResourceLoader.exists(caminho):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(caminho)
	p.volume_db = linear_to_db(maxf(vol, 0.01)) - 4.0
	p.finished.connect(func() -> void:
		if is_instance_valid(p):
			p.play())
	t.add_child(p)
	p.play()
	_loops[id] = p


func _parar_laco(id: String) -> void:
	if _loops.has(id):
		var p: AudioStreamPlayer = _loops[id]
		_loops.erase(id)
		if is_instance_valid(p):
			p.stop()
			p.queue_free()


func _efeito(ev: Dictionary) -> void:
	var nome := str(ev.get("sprite", ""))
	if UiTema.sprite(nome).is_empty():
		return
	var p := Vector2.ZERO
	var ator := str(ev.get("actor", ev.get("ator", "")))
	var off: Array = ev.get("offset", [0, 0]) if ev.get("offset", []) is Array else [0, 0]
	if _atores.has(ator):
		p = (t._l[int(_atores[ator])].base as Vector2) if int(_atores[ator]) == 0 else (_l1().spr.position)
		p += Vector2(float(off[0]), float(off[1]))
	elif ev.get("pos", []) is Array and (ev.get("pos", []) as Array).size() == 2:
		p = Vector2(float(ev.pos[0]), float(ev.pos[1]))
	var a: AnimSprite = t._anim(nome, p, Z_FX)
	var seq: Array = []
	for q in a.hframes:
		seq.append(q)
	a.tocar(seq, float(UiTema.sprite(nome).get("fps", 12.0)), false, func() -> void:
		if is_instance_valid(a):
			a.queue_free())


func _camera(ev: Dictionary) -> void:
	var esc := int(ev.get("scale", 1))
	if esc >= 2 and ev.get("rect", []) is Array and (ev.get("rect") as Array).size() == 4:
		var r: Array = ev.rect
		t._mundo.scale = Vector2(2, 2)
		t._mundo_pos0 = _janela_rect.position - Vector2(float(r[0]), float(r[1])) * 2.0
		t._mundo.position = t._mundo_pos0
	else:
		t._mundo.scale = Vector2.ONE
		t._mundo_pos0 = Vector2.ZERO
		t._mundo.position = Vector2.ZERO


func _falar(ev: Dictionary) -> void:
	var texto := str(ev.get("text", ""))
	if texto == "":
		return
	t._balao.modo_cena = true
	t._balao.zona = TelaLuta.ZONA_CABECA_JOGADOR
	t._balao.timbre_fala = "first_old" if GameState.dialogos.voices.has("first_old") else "first"
	t._balao.nome_fala = "john"
	_fala_id = "cena_" + str(ev.get("line", ""))
	var cab: Vector2 = t._ponto_cabeca(1)
	var ok: bool = t._balao.mostrar(_fala_id, "first", texto, cab, -1.0, [])
	t._balao.nome_fala = ""
	if ok:
		var id := _fala_id
		_depois(maxf(float(ev.get("seconds", 2.0)), 0.5), func() -> void:
			if is_instance_valid(t) and t._balao.ativo() and t._balao.id == id:
				t._balao.fechar_agora())


## A cena acabou (ou foi pulada): o estado do R10. Tela inteira, HUD de volta, John nas marcas de guarda, porta emperrada ao fundo.
func _terminar_cena() -> void:
	if not _em_cena:
		return
	_em_cena = false
	if _tween_move != null and _tween_move.is_valid():
		_tween_move.kill()
	if _tween_janela != null and _tween_janela.is_valid():
		_tween_janela.kill()
	_pintar_janela(Rect2(0, 0, 640, 360))
	t._mundo.scale = Vector2.ONE
	t._mundo_pos0 = Vector2.ZERO
	t._mundo.position = Vector2.ZERO
	if t._bg_spr != null:
		t._bg_spr.modulate = Color.WHITE
	for s in _beams:
		(s as Sprite2D).visible = false
	if is_instance_valid(_cartao):
		_cartao.queue_free()
	t._esconder_banner()
	t._banner_sub.visible = false
	t._balao.fechar_agora(false)
	t._balao.timbre_fala = ""
	for id in _loops.keys():
		_parar_laco(str(id))
	if _player != null and is_instance_valid(_player):
		_player.fim_da_luta()
	t._hud.visible = true
	_posicionar_final()
	for i in 2:
		var l: Dictionary = t._l[i]
		_mostrar(i, true)
		l.estado = "idle"
		l.spr.position = l.base
		l.sombra.position = (l.base as Vector2) + Vector2(0, -1)
		t._repouso(i)
	if t._pre == "john":
		t._pre = ""
	t._soltar_gesto()
	if is_instance_valid(_barras):
		_barras.queue_free()
	_barras_r.clear()
	_beams.clear()


## Chama `fn` daqui a `seg` segundos preso à tela (o tween morre com ela: nada de lambda com a tela já liberada).
func _depois(seg: float, fn: Callable) -> void:
	var tw: Tween = t.create_tween()
	tw.tween_interval(seg)
	tw.tween_callback(fn)


func tem_vinheta() -> bool:
	return _em_cena
