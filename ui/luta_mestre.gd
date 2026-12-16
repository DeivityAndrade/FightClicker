class_name LutaMestre
extends RefCounted
## Fase 10e1: o que só a luta do VIGIA (o 3º do torneio secreto, "a sombra repete") tem na tela. Tudo visual: o motor já decidiu a luta
## (`luta.mestre`: events lantern|heavy|echo|open|close|jab, cada um com o estado stand|ground|clinch); aqui só se escolhe a pose, a sombra e o efeito.
## Mesma interface do `LutaCiborgue` (a `tela_luta.gd` guarda o controlador em `_ur` e chama os mesmos ganchos; `_pre == "urso"` é a vinheta).
## As regras (luta clara, o dono precisa ler na hora):
##  M1 a LANTERNA acende 0,3 s antes do forte e a sombra descola do chão junto (rise -> hold): é o único sinal; o jab NUNCA acende nem levanta nada;
##  M2 o forte é dele; o ECO é a sombra batendo no mesmo ponto 0,5 s depois (o número sai em lilás, a cor da sombra);
##  M3 a JANELA (E a E + 0,5 s): a sombra deita (sink), ele fecha os olhos (window) e os números do jogador saem dourados; "BATA!" em 2 janelas por luta;
##  M4 a sombra é uma camada própria, filha do sprite dele (mesmo pivô, atrás: `show_behind_parent`); fora dos golpes ela segue a faixa dele (`shadow_layer`);
##  M5 K.O. e derrota sempre à vista: a lanterna apaga, a sombra fica deitada.
## Nada aqui sorteia ou calcula resultado; o relógio da luta só espera durante a vinheta (`_pre == "urso"`), como nas outras entradas.

const Z_EFEITO := 880
const Z_PENUMBRA := 317
const AVISO_VIDA := 0.7
const AVISO_INTERVALO := 1.2
const PREFIXO := "opp_sec_mestre_"

var t  # a TelaLuta (sem tipo: os membros são dela)
var c: Dictionary = {}  # luta.mestre
var tela: Dictionary = {}  # mestre_screen
var momento: Dictionary = {}
var fase := "livre"  # livre | wait (lanterna acesa, o eco ainda vem) | janela (olhos fechados)
var preso := false
var _sh: AnimSprite  # a sombra: filha do sprite dele, desenhada atrás
var _modo := "auto"  # auto (segue a faixa dele) | manual (os sinais de lanterna, eco e janela mandam)
var _tok := 0
var _aviso: Control
var _aviso_tr: Control
var _trava_t := -100.0
var _janelas := 0  # quantas janelas já abriram (índice do eco, para o aviso BATA!)
var _pt := 0.0
var _marcos: Array = []
var _proximo := 0
var _completa := false
var _fim_real := 0.0
var _penumbra: ColorRect
var _linha_juiz: Control
var _tween_ronda: Tween
var _tap_s: Dictionary = {}
var _ligado := false
var _sinal: LutaSinalPano  # 10e2 (R1): a lanterna por cima do pano
var _sh_pano: AnimSprite  # 10e2 (R1): a sombra se ergue atras do volume do pano (copia da camada dela, so com o pano em cima)
var _coberto := false
const LANTERNA_PONTO := Vector2(-14, -64)  # a lanterna do cinto, relativa ao pivo (a ancora `lantern` do dado; o registro nao traz o ponto)


func _init(tela_) -> void:
	t = tela_
	var l: Dictionary = t.luta
	c = l.get("mestre", {}) if l.get("mestre", {}) is Dictionary else {}
	tela = c.get("screen", {}) if c.get("screen", {}) is Dictionary else {}
	momento = l.get("moment", {}) if l.get("moment", {}) is Dictionary else {}


## A luta é do VIGIA? (o motor mandou o bloco `mestre`)
static func e_mestre(luta: Dictionary) -> bool:
	return bool(luta.get("secret", false)) and luta.get("mestre", {}) is Dictionary and not (luta.get("mestre", {}) as Dictionary).is_empty()


func _l1() -> Dictionary:
	return t._l[1]


func _nome(sheet: String) -> String:
	return t._nome(1, sheet)


## Onde ele está agora, pelo que se vê: chão (de costas), preso ou em pé.
func _estado_visual() -> String:
	if preso:
		return "clinch"
	if t._fase_visual == "ground" and t._pose_chao_ok():
		return "ground"
	return "stand"


func _vivo() -> bool:
	if str(_l1().estado) == "ko":
		return false
	return not (t._pn != null and t._pn.em_cena())


# ---------------------------------------------------------------------------------------------- montagem e a sombra

func montar() -> void:
	_modo_limpar()
	fase = "livre"
	preso = false
	_pt = 0.0
	_proximo = 0
	_janelas = 0
	_modo = "auto"
	_tok += 1
	_tap_s.clear()
	_coberto = false
	_sinal = LutaSinalPano.new(t)
	_completa = bool(momento.get("full", false)) and float(momento.get("total_s", 0.0)) > 0.0
	var res: Dictionary = t.luta.get("result", {})
	_fim_real = float(res.get("t_ko", res.get("t_end", 0.0))) if bool(res.get("ko", false)) else float(res.get("t_end", 0.0))
	_marcos = (momento.get("marks", []) as Array).duplicate(true)
	_marcos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.t) < float(b.t))
	var l := _l1()
	l.sombra.position = l.base + Vector2(0, -1)
	_montar_sombra()


func _modo_limpar() -> void:
	if _tween_ronda != null and _tween_ronda.is_valid():
		_tween_ronda.kill()
	_tween_ronda = null
	_aviso = null
	_aviso_tr = null
	_trava_t = -100.0
	_penumbra = null
	_linha_juiz = null
	_sh = null


## A camada da sombra: um AnimSprite filho do sprite dele (herda posição, escala, visibilidade e o clarão), `show_behind_parent` o põe atrás.
## O pivô é o mesmo das faixas dele (100,146), então o quadro da sombra casa com o do mestre.
func _montar_sombra() -> void:
	var spr: AnimSprite = _l1().spr
	_sh = AnimSprite.new()
	_sh.name = "SombraVigia"
	_sh.show_behind_parent = true
	spr.add_child(_sh)
	_sh.definir(_nome("sombra_idle"))
	_sh.parar(0)
	_sh_pano = t._anim(_nome("sombra_idle"), Vector2.ZERO, 316)  # logo atras do pano (317)
	_sh_pano.name = "SombraSobPano"
	_sh_pano.visible = false
	if not _ligado:
		_ligado = true
		t.get_tree().process_frame.connect(_acompanhar_sombra)


func _acompanhar_sombra() -> void:
	if t == null or not is_instance_valid(t) or not t.is_inside_tree():
		if t != null and is_instance_valid(t) and t.get_tree() != null and t.get_tree().process_frame.is_connected(_acompanhar_sombra):
			t.get_tree().process_frame.disconnect(_acompanhar_sombra)
		_ligado = false
		return
	if _sh == null or not is_instance_valid(_sh) or not is_instance_valid(_l1().spr):
		if t.get_tree().process_frame.is_connected(_acompanhar_sombra):
			t.get_tree().process_frame.disconnect(_acompanhar_sombra)  # outra luta tomou o lugar: este controlador sai do relógio
		_ligado = false
		return
	var spr: AnimSprite = _l1().spr
	_sh.flip_h = spr.flip_h
	if _sh_pano != null and is_instance_valid(_sh_pano):
		var ver := _coberto and fase != "livre" and str(_l1().estado) != "ko"
		_sh_pano.visible = ver
		if ver:
			_sh_pano.definir(_sh.nome_sprite)
			_sh_pano.parar(_sh.frame)
			_sh_pano.flip_h = spr.flip_h
			_sh_pano.offset = _sh.offset
			_sh_pano.position = spr.position
	if str(_l1().estado) == "ko":
		_modo = "auto"
	if _modo != "auto":
		return
	var camada := _camada_de(spr.nome_sprite)
	_sh.definir(camada)
	_sh.parar(spr.frame % maxi(_sh.hframes, 1))


## A sombra que fica por baixo quando nada acontece: a do estado dele (deitada). Nos golpes, na espera e na janela ela fica deitada
## (quem a levanta é a lanterna, por `_subir`); nas outras faixas vale o `shadow_layer` do registro.
func _camada_de(nome_faixa: String) -> String:
	var curto := nome_faixa.trim_prefix(PREFIXO)
	if curto in ["heavy", "jab", "echo_wait", "window", "window_ground", "window_clinch", "ground_jab", "clinch_jab", "idle", "hit", "dodge", "entrance", "land", "victory"]:
		return _nome("sombra_idle")
	if curto in ["ground_punch", "ground_bottom_idle", "ground_hit", "fall", "tap_out"]:
		return _nome("sombra_idle_ground")
	if curto in ["clinch_punch", "held_clinch", "hit_clinch"]:
		return _nome("sombra_idle_clinch")
	var camada := str(UiTema.sprite(nome_faixa).get("shadow_layer", ""))
	return camada if camada != "" and not UiTema.sprite(camada).is_empty() else _nome("sombra_idle")


func _sombra_tocar(sheet: String, seq: Array, fps: float, loop: bool, ao_fim: Callable = Callable()) -> void:
	if _sh == null or not is_instance_valid(_sh):
		return
	_modo = "manual"
	_tok += 1
	var meu := _tok
	_sh.definir(_nome(sheet))
	_sh.tocar(seq, fps, loop, func() -> void:
		if meu == _tok and ao_fim.is_valid():
			ao_fim.call())
	if seq.size() == 1:
		_sh.parar(int(seq[0]))


func _sombra_auto() -> void:
	_tok += 1
	_modo = "auto"


func _seq(sheet: String, de: int = 0, ate: int = -1) -> Array:
	var n := maxi(1, int(UiTema.sprite(_nome(sheet)).get("frames", 1)))
	var fim := n - 1 if ate < 0 else mini(ate, n - 1)
	var r: Array = []
	for q in range(de, fim + 1):
		r.append(q)
	return r


func _fps(sheet: String) -> float:
	return float(UiTema.sprite(_nome(sheet)).get("fps", 10.0))


# ---------------------------------------------------------------------------------------------- pose e estado

## A pose parada dele (o `_repouso` da tela pergunta): guarda, espera do eco (lanterna acesa), janela (olhos fechados) ou preso no clinch.
func pose_repouso() -> String:
	if preso:
		return "window_clinch" if fase == "janela" else "held_clinch"
	if fase == "wait":
		return "echo_wait"
	if fase == "janela":
		return "window"
	return "idle"


## A tela repõe a pose de repouso com 4 quadros em loop; nas folhas de 2 quadros (espera e janela) ela fica em 0,1,1,1. Aqui o loop vira o da folha.
func ajustar_repouso(spr: AnimSprite) -> void:
	if spr.hframes >= 4 or not spr.esta_tocando():
		return
	var seq: Array = []
	for q in spr.hframes:
		seq.append(q)
	spr.tocar(seq, float(UiTema.sprite(spr.nome_sprite).get("fps", 6.0)), true)


## Filtro do `_tocar(1, acao)`: a sombra não troca a pose dele (ela tem faixa própria); a folha só tem o `hit`, o `hit_clinch` e o `ground_hit`. "" = não toca.
func filtrar_acao(acao: String) -> String:
	if acao.begins_with("sombra_"):
		return ""
	if acao.begins_with("hit") and acao not in ["hit", "hit_clinch"]:
		return "hit"
	return acao


## A animação do golpe DELE (o motor diz `bear_move` heavy | echo | jab): o forte (direto, soco de baixo, gancho preso), o jab (sem lanterna) ou o da sombra
## (o eco: o `_tocar` ignora, só o tempo do contato vem da folha da sombra).
func anim_do_ataque(e: Dictionary, anim: String, no_chao: bool) -> String:
	var estado := "ground" if no_chao else ("clinch" if preso else "stand")
	var folhas: Dictionary
	match str(e.get("bear_move", "")):
		"echo":
			folhas = tela.get("echo_sheets", {})
			return str(folhas.get(estado, "sombra_echo"))
		"jab":
			folhas = tela.get("jab_sheets", {})
			return str(folhas.get(estado, "jab"))
		_:
			folhas = tela.get("heavy_sheets", {})
			return str(folhas.get(estado, "heavy"))


## A reação dele a um golpe seu: a folha tem só `hit`.
func reacao_do_golpe(_e: Dictionary, reacao: String) -> String:
	if reacao in ["hit_head", "hit_body", "hit_up", "hit_leg", "hit_spin", "block", "signature"]:
		return "hit"
	return reacao


func ao_golpe_seu(e: Dictionary) -> void:
	if int(e.get("who", 0)) != 0:
		return
	preso = bool(e.get("clinch", preso)) and str(e.get("phase_after", "standing")) != "ground"


## O número deste golpe seu é dourado? (a janela: o motor marca `posture == open`)
func dourado(e: Dictionary) -> bool:
	return int(e.get("who", 0)) == 0 and str(e.get("posture", "")) == "open"


## O número deste golpe é o do ECO (golpe dele que veio da sombra)? Sai em lilás.
func eco(e: Dictionary) -> bool:
	return int(e.get("who", 0)) == 1 and str(e.get("bear_move", "")) == "echo"


func nome_ko(nome: String) -> String:
	return nome


# ---------------------------------------------------------------------------------------------- a régua dos avisos de texto

func aviso_livre() -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	return t._clock - float(t._aviso_t) >= AVISO_VIDA + AVISO_INTERVALO - 1.0e-6


func aviso_menor_livre() -> bool:
	return aviso_livre()


## O aviso da trava (NÃO MONTA! / SÃO DOIS!) tem lugar próprio (mais alto que os avisos da sombra): os dois podem estar juntos na tela sem se cobrir.
func aviso_trava(texto: String) -> bool:
	if texto == "" or t._clock - _trava_t < AVISO_INTERVALO:
		return false
	if t._banner.visible or t._banner_sub.visible:
		return false  # nunca sobre um letreiro (ROUND, nome)
	_trava_t = t._clock
	if is_instance_valid(_aviso_tr):
		_aviso_tr.queue_free()
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var x := clampf(roundf(base.x - 2.0 - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y - 99.0 - 34.0 - 24.0), 30.0)
	var a := _placa(texto, UiTema.WHITE, x, y, "AvisoTrava", w, esc)
	_aviso_tr = a
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, 0.15).set_delay(AVISO_VIDA * 0.9)
	tw.tween_callback(a.queue_free)
	return true


func _placa(texto: String, cor: Color, x: float, y: float, nome: String, w: float, esc: int) -> Control:
	var a := Control.new()
	a.name = nome
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(w, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	var placa := ColorRect.new()  # fundo escuro: o aviso lê limpo sobre o fundo claro do hangar
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(w + 6.0, 20)
	a.add_child(placa)
	var rot := UiTema.rotulo(a, texto, cor, 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	return a


## Aviso de texto sobre a cabeça dele (A SOMBRA REPETE! na 1ª lanterna, BATA! na janela). `alto` = mais acima (a janela tem os números dourados embaixo).
func _aviso_texto(chave: String, padrao: String, cor: Color, janela: bool, estado: String = "stand") -> void:
	var texto := UiTema.txt(chave, padrao)
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var x := clampf(roundf(base.x - 2.0 - w / 2.0), 4.0, 636.0 - w)
	var cab := Vector2(-2.0, -99.0)  # a cabeça dele na pose (de pé, no chão, preso): o aviso fica sempre 34 px acima dela
	if janela:
		var ha: Variant = UiTema.sprite(_nome({"ground": "window_ground", "clinch": "window_clinch"}.get(estado, "window"))).get("head_at", [])
		if ha is Array and not (ha as Array).is_empty():
			cab = Vector2(float(((ha as Array)[0] as Array)[0]), float(((ha as Array)[0] as Array)[1]))
		x = clampf(roundf(base.x + cab.x - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y + cab.y - 34.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := _placa(texto, cor, x, y, "AvisoVigia", w, esc)
	_aviso = a
	if not janela:
		t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	t._aviso_t = t._clock
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, 0.15 if janela else AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# B4: o BATA! fica opaco a janela inteira (0,5 s) e só depois esmaece; A SOMBRA REPETE! como sempre
	tw.parallel().tween_property(a, "modulate:a", 0.0, 0.15 if janela else AVISO_VIDA * 0.3).set_delay(0.55 if janela else AVISO_VIDA * 0.7)
	tw.tween_callback(a.queue_free)


# ---------------------------------------------------------------------------------------------- efeitos de código (sem arte nova)

func _quadrado(p: Vector2, tam: Vector2, cor: Color) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = cor
	r.position = Vector2(roundf(p.x), roundf(p.y))
	r.size = tam
	r.z_index = Z_EFEITO
	t._mundo.add_child(r)
	return r


## Faíscas lilás (o contato do eco): pontinhos que saem do ponto do golpe e somem em 0,25 s.
func _faisca_lilas(p: Vector2, n: int) -> void:
	var cores := [UiTema.P2, UiTema.WHITE, UiTema.P1]
	for i in n:
		var ang := (TAU / float(n)) * float(i) + 0.4
		var dist := 6.0 + float((i * 5) % 7)
		var r := _quadrado(p, Vector2(2, 2), cores[i % cores.size()])
		var alvo := r.position + Vector2(cos(ang), sin(ang) - 0.3) * dist
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position", Vector2(roundf(alvo.x), roundf(alvo.y)), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.1).set_delay(0.14)
		tw.tween_callback(r.queue_free)


func _poeira(p: Vector2) -> void:
	for i in 4:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var r := _quadrado(p + Vector2(0, -2), Vector2(3, 3), Color(UiTema.CREAM, 0.7))
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position", r.position + Vector2(lado * (5.0 + float(i) * 3.0), -2.0 - float(i % 3) * 2.0), 0.3)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.2).set_delay(0.1)
		tw.tween_callback(r.queue_free)


## O brilho do número dourado (um pontinho em cruz, 1 vez) no canto de cima à direita.
func brilho_do_numero(origem: Vector2, texto: String) -> void:
	var meia := UiTema.largura(texto) * UiTema.escala_numero(false) / 2.0
	var p := origem + Vector2(meia + 2.0, -5.0)
	for d in [Vector2(0, 0), Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		var r := _quadrado(p + d, Vector2(1, 1), UiTema.WHITE if d == Vector2.ZERO else UiTema.Y2)
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "modulate:a", 0.0, 0.25)
		tw.tween_callback(r.queue_free)


func _tocar_folha(acao: String, loop: bool, ao_fim: Callable = Callable()) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome(acao))
	spr.tocar(_seq(acao), float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), loop, ao_fim)


func _quadro(acao: String, q: int) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(_nome(acao))
	spr.parar(q)


## A pose dele agora é uma das "livres" (as que a espera e a janela podem trocar)? Reação a golpe, esquiva, queda e K.O. nunca são trocadas.
func _pose_livre() -> bool:
	var curto := str(_l1().spr.nome_sprite).trim_prefix(PREFIXO)
	return curto in ["idle", "echo_wait", "window", "window_ground", "window_clinch", "heavy", "ground_punch", "clinch_punch", "held_clinch", "ground_bottom_idle"]


# ---------------------------------------------------------------------------------------------- agenda da luta

## Os eventos do roteiro (`mestre.events`) viram pose, sombra, sons e avisos. Chamado por `_agendar_tudo` depois dos eventos de luta.
func agendar() -> void:
	var primeira := true
	var abre := 0
	t._cue(_fim_real + 0.02, func() -> void: _ko_visual())
	for e in c.get("events", []):
		var te := float(e.t)
		if te >= _fim_real - 1.0e-9:
			continue  # o que o K.O. ou o gongo impediu não sai
		match str(e.kind):
			"lantern":
				var estreia := primeira
				primeira = false
				t._cue(te, func() -> void: _lanterna(e, estreia))
				var fim_sinal := _fim_real
				for e2 in c.get("events", []):  # R1: o sinal vai de L até o `close` seguinte (a janela do eco)
					if str(e2.kind) == "close" and float(e2.t) > te:
						fim_sinal = float(e2.t)
						break
				_sinal.armar(te, fim_sinal, (_l1().base as Vector2) + LANTERNA_PONTO, "fx_signal_lantern")
			"echo":
				_agendar_eco(e)
			"open":
				var idx := abre
				abre += 1
				t._cue(te, func() -> void: _abrir(e, idx))
			"close":
				t._cue(te, func() -> void: _fechar(e))


## 10e2 (R1): a LutaPano avisa que o pano cobriu / saiu: o brilho da lanterna aparece por cima do pano e a sombra se ergue atras dele.
func ao_pano(coberto: bool) -> void:
	_coberto = coberto
	if _sinal != null:
		_sinal.ao_pano(coberto)


## L: a lanterna acende e a sombra descola do chão (o único sinal). Em pé o direto dele já começa aqui (a folha `heavy` quadro 0); no chão e preso ele fica no quadro 0.
func _lanterna(e: Dictionary, estreia: bool) -> void:
	fase = "wait"
	if not _vivo():
		return
	var estado := str(e.state)
	t.sfx.mestre("lantern_on")
	t.sfx.mestre("shadow_rise")
	var spr: AnimSprite = _l1().spr
	spr.modulate = Color(1.5, 1.4, 1.0)  # o clarão da lanterna
	spr.create_tween().tween_property(spr, "modulate", Color.WHITE, 0.2)
	_subir(estado)
	if estado != "stand" and _estado_visual() == estado and _pose_livre():
		_quadro("clinch_punch" if estado == "clinch" else "ground_punch", 0)
	if estreia:
		_aviso_texto(str(tela.get("first_lantern_text", "fight_mestre_shadow")), "A SOMBRA REPETE!", UiTema.Y1, false)


## A sombra sobe: em pé `sombra_rise` e depois `sombra_hold` (de pé, em loop); no chão e preso, os quadros de erguer da própria folha do eco, parada em pé.
func _subir(estado: String) -> void:
	var rise := _do_estado(str(tela.get("rise_sheet", "sombra_rise")), estado)
	var hold := _do_estado(str(tela.get("hold_sheet", "sombra_hold")), estado)
	_sombra_tocar(rise, _seq(rise), _fps(rise), false, func() -> void: _sombra_tocar(hold, _seq(hold), _fps(hold), true))


## B2 (QA): a faixa da sombra do estado certo (`sombra_rise_ground`, `sombra_sink_clinch`...); sem ela, a de pé.
func _do_estado(folha: String, estado: String) -> String:
	if estado != "stand" and not UiTema.sprite(_nome(folha + "_" + estado)).is_empty():
		return folha + "_" + estado
	return folha


func _folha_eco(estado: String) -> String:
	var folhas: Dictionary = tela.get("echo_sheets", {})
	return str(folhas.get(estado, "sombra_echo"))


## E: a sombra bate. A folha começa para que o contato (`hit_frame`) caia exatamente em E; depois ela deita (em pé: `sombra_sink`, no fim da janela).
func _agendar_eco(e: Dictionary) -> void:
	var te := float(e.t)
	var estado := str(e.state)
	var folha := str(e.get("anim", _folha_eco(estado)))
	var hf := int(UiTema.sprite(_nome(folha)).get("hit_frame", 1))
	var fps := _fps(folha)
	var de := maxi(hf - 1, 0) if hf >= 2 else 0
	var inicio := te - float(hf - de) / maxf(fps, 1.0)
	t._cue(inicio, func() -> void:
		if str(_l1().estado) == "ko":
			return
		_sombra_tocar(folha, _seq(folha, de), fps, false))
	if true:
		var fim_eco := te + float(int(UiTema.sprite(_nome(folha)).get("frames", 3)) - hf - 1) / maxf(fps, 1.0)
		var sink := _do_estado(str(tela.get("sink_sheet", "sombra_sink")), estado)
		var dur := maxf(te + float(tela.get("sink_s", 0.5)) - fim_eco, 0.2)
		t._cue(fim_eco, func() -> void:
			if str(_l1().estado) == "ko":
				return
			_sombra_tocar(sink, _seq(sink), float(_seq(sink).size()) / dur, false, func() -> void: _sombra_auto()))


## E: a janela abre (ele fecha os olhos; o aviso BATA! só em 2 janelas por luta, pela lista do motor).
func _abrir(e: Dictionary, idx: int) -> void:
	fase = "janela"
	_janelas = idx + 1
	if not _vivo():
		return
	var estado := str(e.state)
	var folhas: Dictionary = tela.get("window_sheets", {})
	var janela := str(folhas.get(estado, "window"))
	if _estado_visual() == estado and _pose_livre():
		_tocar_folha(janela, true)
	if idx in c.get("window_text_at", []) and not (t._banner.visible or t._banner_sub.visible):  # nunca sobre o letreiro (ROUND)
		_aviso_texto(str(tela.get("window_text", "fight_mestre_open")), "BATA!", UiTema.Y1, true, estado)


## E + 0,5: a sombra tocou o chão, a janela fechou: ele volta à guarda (lanterna apagada).
func _fechar(e: Dictionary) -> void:
	fase = "livre"
	_sombra_auto()
	if not _vivo():
		return
	t.sfx.mestre("shadow_land")
	var curto := str(_l1().spr.nome_sprite).trim_prefix(PREFIXO)
	if curto in ["window", "window_ground", "window_clinch", "echo_wait"]:
		t._repouso(1)


## K.O. ou gongo: a lanterna apaga e a sombra fica deitada.
func _ko_visual() -> void:
	if str(_l1().estado) != "ko":
		return
	fase = "livre"
	_sombra_auto()
	t.sfx.mestre("lantern_off")


## Efeitos do ataque dele (chamado por `_agendar_evento` com o contato em `tc`): o eco bate com som abafado e faíscas lilás no ponto do golpe da sombra.
func ao_agendar_ataque(e: Dictionary, tc: float, _antes: float, anim: String) -> void:
	if str(e.get("bear_move", "")) != "echo":
		return
	var spr_def: Dictionary = UiTema.sprite(_nome(anim))
	var hp: Array = spr_def.get("hit_point", [-60, -83])
	t._cue(tc, func() -> void:
		if str(_l1().estado) == "ko":
			return
		t.sfx.mestre("echo_hit")
		var p: Vector2 = (_l1().spr as AnimSprite).position + Vector2(float(hp[0]), float(hp[1]))
		_faisca_lilas(p, 6))


# ---------------------------------------------------------------------------------------------- a entrada (a vinheta da ronda)

func tem_vinheta() -> bool:
	return float(momento.get("total_s", 0.0)) > 0.0


## Começa a entrada (chamado por `_iniciar_pre`). Completa (1ª luta da linhagem): as luzes baixam, ele faz a ronda, para, a sombra cumprimenta, e antes do sino
## ele DEMONSTRA a regra (lanterna, direto no ar, eco, a sombra deita, ele fecha os olhos). Curta: entra andando, a sombra cumprimenta e deita. true = a tela fica em `_pre == "urso"`.
func entrada() -> bool:
	if TelaLuta.pular_entrada or not tem_vinheta():
		_posicionar_final()
		return false
	t._pre = "urso"
	t._pre_t = 0.0
	_pt = 0.0
	_proximo = 0
	_tap_s.clear()
	t.sfx.publico(-16.0)
	var l := _l1()
	if _completa:
		l.spr.visible = false
		l.sombra.visible = false
	else:
		_colocar(Vector2(l.base.x + 90.0, l.base.y))
		l.spr.visible = true
		l.sombra.visible = true
		_andar(Vector2(l.base.x, l.base.y), 0.6)
		_tocar_folha("entrance", true)
	return true


func _colocar(p: Vector2) -> void:
	var l := _l1()
	p = Vector2(roundf(p.x), roundf(p.y))
	l.spr.position = p
	l.sombra.position = Vector2(p.x, l.base.y - 1.0)


## Ele anda até `alvo` em `dur` s (a ronda): o sprite e a sombra do chão vão juntos (a camada da sombra dele é filha e acompanha sozinha).
func _andar(alvo: Vector2, dur: float) -> void:
	if _tween_ronda != null and _tween_ronda.is_valid():
		_tween_ronda.kill()
	var de: Vector2 = _l1().spr.position
	_tween_ronda = t.create_tween()
	_tween_ronda.tween_method(func(f: float) -> void: _colocar(de.lerp(alvo, f)), 0.0, 1.0, maxf(dur, 0.1))


func passo(delta: float) -> void:
	_pt += delta
	t._pre_t = _pt
	var total := float(momento.get("total_s", 4.0))
	if _completa:
		while _proximo < _marcos.size() and _pt >= float((_marcos[_proximo] as Dictionary).t) - 1.0e-9:
			_marco(_marcos[_proximo])
			_proximo += 1
		_acompanhar_demo()
	else:
		_curta()
	if _pt >= total:
		_terminar_entrada()


func _marco(m: Dictionary) -> void:
	var l := _l1()
	match str(m.step):
		"lights_low":
			_penumbra = ColorRect.new()
			_penumbra.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_penumbra.color = Color(UiTema.INK, 0.62)
			_penumbra.position = Vector2.ZERO
			_penumbra.size = Vector2(640, 360)
			_penumbra.z_index = Z_PENUMBRA
			t._mundo.add_child(_penumbra)
			UiTema.ignorar(_penumbra, "penumbra da vinheta: cobre a arena inteira (640x360) enquanto ele faz a ronda", true)
			t.sfx.mestre("keys")
		"rounds":
			l.spr.visible = true
			l.sombra.visible = true
			_colocar(Vector2(l.base.x + 300.0, l.base.y))
			_tocar_folha("entrance", true)
			_andar(Vector2(l.base.x, l.base.y), maxf(_marco_t("land", 1.5) - _pt, 0.3))
			t.sfx.mestre("keys")
		"land":
			if _tween_ronda != null and _tween_ronda.is_valid():
				_tween_ronda.kill()
			l.spr.visible = true
			l.sombra.visible = true
			_colocar(l.base)
			_quadro("land", 0)
			_poeira(l.base + Vector2(-8, 0))
			if _penumbra != null:
				_penumbra.create_tween().tween_property(_penumbra, "color:a", 0.0, 0.6)
		"shadow_bow":
			_subir("stand")
			t.sfx.mestre("shadow_rise")
			_tap_s["bow"] = _pt
			if str(m.get("judge_line", "")) != "":
				_linha_do_juiz(str(m.judge_line))
		"cap_tip":
			var spr: AnimSprite = l.spr
			spr.definir(_nome("land"))
			spr.tocar([0, 1], 4.0, false)
		"demo_lantern":
			_tap_s.erase("bow")
			var hold_d := str(tela.get("hold_sheet", "sombra_hold"))  # B3 (QA): o cumprimento acabou; a demonstração volta à faixa de pé
			_sombra_tocar(hold_d, _seq(hold_d), _fps(hold_d), true)
			_tocar_folha("heavy", false, func() -> void:
				if t._pre == "urso":
					fase = "wait"
					_tocar_folha("echo_wait", true))
			fase = "wait"
			t.sfx.mestre("lantern_on")
			var spr2: AnimSprite = l.spr
			spr2.modulate = Color(1.5, 1.4, 1.0)
			spr2.create_tween().tween_property(spr2, "modulate", Color.WHITE, 0.2)
			_tap_s["lantern"] = _pt
		"demo_heavy":
			t.sfx.mestre("whoosh")
		"demo_echo":
			t.sfx.mestre("echo_hit")
		"demo_sink":
			fase = "janela"
			_tocar_folha("window", true)
			var sink := str(tela.get("sink_sheet", "sombra_sink"))
			_sombra_tocar(sink, _seq(sink), _fps(sink), false, func() -> void: _sombra_auto())
			t.sfx.mestre("shadow_land")
		"name":
			_letreiro_do_nome()


func _marco_t(passo_: String, padrao: float) -> float:
	for m in _marcos:
		if str(m.step) == passo_:
			return float(m.t)
	return padrao


## Entre os marcos: a sombra que cumprimentou passa ao `sombra_bow` (2 quadros) quando termina de subir; o eco da demonstração começa 0,1 s antes do contato (3,8 s).
func _acompanhar_demo() -> void:
	if _tap_s.has("bow") and _pt >= float(_tap_s["bow"]) + 0.4:
		_tap_s.erase("bow")
		_sombra_tocar("sombra_bow", _seq("sombra_bow"), float(UiTema.sprite(_nome("sombra_bow")).get("fps", 4.0)), true)
	var t_eco := _marco_t("demo_echo", 3.8) - 0.1
	if _tap_s.has("lantern") and _pt >= t_eco:
		_tap_s.erase("lantern")
		var folha := _folha_eco("stand")
		_sombra_tocar(folha, _seq(folha), _fps(folha), false)


## A vinheta curta: ele entra andando (0,6 s), para e leva a mão ao quepe com a sombra cumprimentando (0,6 s), a sombra deita (1,1 s) e o nome sai em 0,5 s.
func _curta() -> void:
	if _pt >= 0.5 and not _tap_s.has("nome"):
		_tap_s["nome"] = true
		_letreiro_do_nome()
	if _pt >= 0.6 and not _tap_s.has("para"):
		_tap_s["para"] = true
		_quadro("land", 0)
		_subir("stand")
		t.sfx.mestre("shadow_rise")
		var spr: AnimSprite = _l1().spr
		spr.definir(_nome("land"))
		spr.tocar([0, 1], 4.0, false)
	if _pt >= 0.8 and not _tap_s.has("bow"):
		_tap_s["bow"] = true
		_sombra_tocar("sombra_bow", _seq("sombra_bow"), float(UiTema.sprite(_nome("sombra_bow")).get("fps", 4.0)), true)
	if _pt >= 1.1 and not _tap_s.has("deita"):
		_tap_s["deita"] = true
		var sink := str(tela.get("sink_sheet", "sombra_sink"))
		_sombra_tocar(sink, _seq(sink), _fps(sink), false, func() -> void: _sombra_auto())
		t.sfx.mestre("shadow_land")


## A fala da juíza sobe do papel da mesa dela (2 linhas, sem caixa grande, 0,9 s).
func _linha_do_juiz(chave: String) -> void:
	var texto := chave.to_upper()
	if texto == "":
		return
	var linhas := texto.split("\n")
	var w := 0.0
	for ln in linhas:
		w = maxf(w, roundf(UiTema.largura(str(ln))))
	var x := roundf(630.0 - w)
	var topo := 284.0
	var grupo := Control.new()
	grupo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grupo.position = Vector2(0, topo + 8.0)
	grupo.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(grupo)
	var placa := ColorRect.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(x - 3.0, -1.0)
	placa.size = Vector2(w + 6.0, 10.0 * float(linhas.size()) + 3.0)
	grupo.add_child(placa)
	var y := 0.0
	for ln in linhas:
		UiTema.rotulo(grupo, str(ln), UiTema.CREAM, x, y, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		y += 10.0
	_linha_juiz = grupo
	var tw: Tween = grupo.create_tween()
	tw.tween_property(grupo, "position:y", topo, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.9)
	tw.tween_property(grupo, "modulate:a", 0.0, 0.15)
	tw.tween_callback(grupo.queue_free)


## O letreiro do nome, 2 linhas (1ª vez: O INSCRITO Nº 14 / PROFISSÃO: VIGIA; depois O VIGIA / A SOMBRA APRENDEU), mais uma batida de tambor.
func _letreiro_do_nome() -> void:
	var linhas := str(t.luta.get("intro_line", "")).to_upper().split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	t.sfx.mestre("drum")
	t._tremer(1, 0.15)


## O estado final da entrada (e o da entrada curta): em guarda no pivô de luta, a sombra deitada, a penumbra fora.
func _posicionar_final() -> void:
	var l := _l1()
	if _tween_ronda != null and _tween_ronda.is_valid():
		_tween_ronda.kill()
	for no in [_penumbra, _linha_juiz]:
		if is_instance_valid(no):
			no.queue_free()
	_penumbra = null
	_linha_juiz = null
	fase = "livre"
	_sombra_auto()
	l.spr.visible = true
	l.sombra.visible = true
	_colocar(l.base)
	l.estado = "idle"
	t._repouso(1)


func _terminar_entrada() -> void:
	if t._pre != "urso":
		return
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	_posicionar_final()
	t._soltar_gesto()


## Clique, ESPAÇO ou ESC a partir de `skip_after_s`: corta para o estado final e entra o 1º ROUND. Não muda nada na luta.
func pular() -> void:
	if t._pre != "urso" or _pt < float(momento.get("skip_after_s", 0.3)):
		return
	_terminar_entrada()


## Ele vence (derrota do jogador): a pose de vitória séria (aponta a lanterna para a sombra deitada); nenhum texto, nenhum ruído novo.
func volta_ao_banco() -> void:
	fase = "livre"
	preso = false
	_sombra_auto()
	t._estado(1, "victory")
