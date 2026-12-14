class_name LutaUrso
extends RefCounted
## Fase 10d1: o que só a luta do URSO (ARMANDO PARDO, torneio secreto, Hangar do Dirigível Parado) tem na tela. Tudo visual: o motor já decidiu a luta
## (`luta.bear`: events stand|arm|heavy|open|close|claw|paw_lost; eventos com `bear_move` e `posture`); aqui só se escolhe a pose e o efeito.
## Roteiro: docs/fases/fase10d1-storyboard.md. As 6 regras do urso (U1-U6):
##  U1 em pé = patada vem (ele só fica em 2 patas no aviso e na patada); U2 de 4 = arranhão ou nada; U3 o aviso tem 3 canais (pose, som, texto) e o texto
##  é o último (a régua pode calar o texto, a pose e o som ficam); U4 aberto = números dourados (cor Y0 + brilho) na janela de 1 s depois da patada;
##  U5 K.O. e derrota à vista, primeiro e sozinhos; U6 o cenário não anda (os destroços do banco ficam parados no canto; só a torcida mexe).
## A tela (`tela_luta.gd`) só chama `_ur.*` em poucos pontos (montar, entrada, agendar, filtros de pose e de golpe, número dourado, K.O., volta ao banco).
## Nada aqui sorteia ou calcula resultado; o relógio da luta só espera durante a vinheta (`_pre == "urso"`), como nas outras entradas.

const Z_BANCO := 316  # atrás do urso (318) e acima do chão do ringue
const Z_FX := 326  # acima dos lutadores (318/320), abaixo das cordas da frente (330)
const AVISO_VIDA := 0.7  # o aviso de texto sobe 8 px e some em 0,7 s
const AVISO_INTERVALO := 1.2  # folga entre o fim de um aviso e o começo do próximo (régua do storyboard §4)
const ENTRADA_X := 760.0  # o urso entra de 4 pela direita da tela
const PASSO_S := 0.25  # um passo pesado a cada 0,25 s (2 por ciclo de 4 quadros a 8 qps)
const LEVANTA_S := 0.2  # bench_rise: 2 quadros a 10 qps
const VOLTA_S := 0.55  # do canto dos destroços ao pivô de luta (e de volta, na derrota: 0,8 s)
const BAFO_QUADROS := 3

var t  # a TelaLuta (sem tipo: os membros são dela)
var b: Dictionary = {}  # luta.bear
var tela: Dictionary = {}  # bear_screen (os tempos da tela)
var momento: Dictionary = {}
var fase := "de4"  # de4 (guarda) | stand (aviso e patada) | open (janela aberta)
var preso := false  # clinch do jogador (ele é de 4, cabeça presa)
var _banco: AnimSprite
var _fx: Dictionary = {}
var _fx_i: Dictionary = {}
var _aviso: Control
var _em_pe_dado: Dictionary = {}  # hora da patada (ms) -> o texto EM PÉ! dessa patada saiu
var _stands: Array = []  # horas de início de cada subida (a régua guarda a vaga do EM PÉ!)
var _pt := 0.0  # tempo da vinheta
var _passos := 0
var _marcos: Dictionary = {}  # passo da vinheta -> instante (do dado `moment.marks`)
var _feitos: Dictionary = {}
var _completa := false
var _na_banco := false  # ele está sentado nos destroços (a entrada acabou e o LUTEM! ainda não veio)
var _fim_real := 0.0
var _linha_juiz: Control
var _tween_pos: Tween
var _tentativa := 0


func _init(tela_) -> void:
	t = tela_
	var l: Dictionary = t.luta
	b = l.get("bear", {}) if l.get("bear", {}) is Dictionary else {}
	tela = b.get("screen", {}) if b.get("screen", {}) is Dictionary else {}
	momento = l.get("moment", {}) if l.get("moment", {}) is Dictionary else {}


## A luta é do urso? (o motor mandou o roteiro e o bloco de extras)
static func e_urso(luta: Dictionary) -> bool:
	return bool(luta.get("secret", false)) and luta.get("bear", {}) is Dictionary and not (luta.get("bear", {}) as Dictionary).is_empty()


func _info() -> Dictionary:
	return UiTema.manifest().get("by_data_id", {}).get("urso_hud", {})


func _l1() -> Dictionary:
	return t._l[1]


func _nome_efeito(chave: String, padrao: String) -> String:
	return str(_info().get(chave, padrao))


func _canto() -> Vector2:  # onde o banco fica (e o urso senta): o banco do córner, dentro das cordas, à direita
	var p: Array = _info().get("bench_pos", [478, 318])
	return Vector2(float(p[0]), float(p[1]))


func _sentado() -> Vector2:
	return _canto() + Vector2(float(_info().get("bench_bear_dx", -32)), 0.0)


# ---------------------------------------------------------------------------------------------- montagem

func montar() -> void:
	_feitos.clear()
	_em_pe_dado.clear()
	_stands.clear()
	fase = "de4"
	preso = false
	_na_banco = false
	_pt = 0.0
	_passos = 0
	_modo_limpar()
	var info := _info()
	var base: Vector2 = _l1().base
	_tentativa = _tentativas_anteriores()
	_completa = bool(momento.get("full", false)) and float(momento.get("total_s", 0.0)) > 0.0
	_banco = t._anim(str(info.get("bench", "hangar_bench")), _canto(), Z_BANCO)
	_banco.parar(_quadro_destrocos())
	for nome in [_nome_efeito("paw_trail", "fx_urso_paw_trail"), _nome_efeito("claw", "fx_urso_claw"), _nome_efeito("dust", "fx_urso_dust"),
			_nome_efeito("glint", "fx_open_glint"), _nome_efeito("breath", "fx_urso_breath")]:
		if UiTema.sprite(nome).is_empty():
			continue
		var lista: Array = []
		for i in 4:
			var a: AnimSprite = t._anim(nome, Vector2.ZERO, Z_FX)
			a.visible = false
			lista.append(a)
		_fx[nome] = lista
		_fx_i[nome] = 0
	# o urso começa de 4 no pivô de luta (a entrada o move para a direita quando a vinheta roda)
	_l1().sombra.position = base + Vector2(0, -1)
	for e in b.get("events", []):
		if str(e.kind) == "stand":
			_stands.append(float(e.t))
	var res: Dictionary = t.luta.get("result", {})
	_fim_real = float(res.get("t_ko", res.get("t_end", 0.0))) if bool(res.get("ko", false)) else float(res.get("t_end", 0.0))
	for m in momento.get("marks", []):
		_marcos[str(m.step)] = float(m.t)


func _modo_limpar() -> void:
	if _tween_pos != null and _tween_pos.is_valid():
		_tween_pos.kill()
	_tween_pos = null
	_aviso = null
	_linha_juiz = null
	_fx.clear()
	_fx_i.clear()
	_marcos.clear()


## Quantas vezes ele já foi enfrentado na linhagem (a pilha de destroços cresce: 1 banco quebrado a mais por tentativa, até 3).
func _tentativas_anteriores() -> int:
	var id := str(t._opp_id)
	var f: Dictionary = GameState.ficha_do_torneio_secreto(id) if GameState.has_method("ficha_do_torneio_secreto") else {}
	if f.is_empty() and GameState.get("_secreto") != null:
		f = GameState._secreto.ficha(id)
	return int(f.get("won", 0)) + int(f.get("lost", 0))


func _quadro_destrocos() -> int:
	var maximo := int(momento.get("debris_stack_max", 3))
	var n := clampi(_tentativa, 0, maxi(maximo - 1, 0))
	var frames: int = _banco.hframes if _banco != null else 6
	return mini(3 + n, frames - 1)


func _fx_tocar(nome: String, p: Vector2, flip_v: bool = false) -> void:
	if not _fx.has(nome):
		return
	var lista: Array = _fx[nome]
	var i: int = int(_fx_i[nome])
	_fx_i[nome] = (i + 1) % lista.size()
	var a: AnimSprite = lista[i]
	a.definir(nome)
	a.flip_v = flip_v
	a.position = Vector2(roundf(p.x), roundf(p.y))
	a.visible = true
	var seq: Array = []
	for q in a.hframes:
		seq.append(q)
	a.tocar(seq, float(UiTema.sprite(nome).get("fps", 12.0)), false, func() -> void:
		if is_instance_valid(a):
			a.visible = false)


# ---------------------------------------------------------------------------------------------- pose e estado

## A pose parada dele agora (o `_repouso` da tela pergunta). Em pé só no aviso e na patada (U1); de 4 fora disso; cabeça baixa na janela aberta (U4).
func pose_repouso() -> String:
	if preso:
		return "held_clinch"
	match fase:
		"stand":
			return "stand"
		"open":
			return "open"
	return "idle"


## Filtro do `_tocar(1, acao)`: em pé ele nunca esquiva e nunca "desce" ao apanhar (U1); apanha em pé na pose própria. "" = não toca.
func filtrar_acao(acao: String) -> String:
	if fase == "stand" and not preso:
		if acao in ["dodge", "block"]:
			return "" if acao == "dodge" else "hit_stand"
		if acao.begins_with("hit") and acao != "hit_stand" and acao != "hit_clinch":
			return "hit_stand"
	elif acao.begins_with("hit") and acao not in ["hit", "hit_stand", "hit_clinch"]:
		return "hit"
	return acao


## A animação do golpe DELE (o motor diz `bear_move`): a patada é o `heavy`; o arranhão sai sempre de 4 (`jab`), de baixo no chão (`ground_punch`) e preso (`clinch_scratch`).
func anim_do_ataque(e: Dictionary, anim: String, no_chao: bool) -> String:
	if no_chao:
		return anim
	if preso:
		return "clinch_scratch"
	if str(e.get("bear_move", "")) == "paw":
		return "heavy"
	return "jab"


## A reação dele a um golpe seu, pela postura que o motor marcou: em pé (aviso) ele balança de pé; de 4 e aberto, o `hit` de 4.
func reacao_do_golpe(e: Dictionary, reacao: String) -> String:
	var post := str(e.get("posture", ""))
	if reacao in ["fall", "takedown"]:
		return "fall_stand" if post == "stand" else "fall"
	if reacao in ["hit", "hit_head", "hit_body", "hit_up", "hit_leg", "hit_spin", "block", "signature"]:
		return "hit_stand" if post == "stand" else "hit"
	return reacao


## Um golpe seu entrou nele (`_acertou`): derrubado ou preso, a subida do aviso acaba (ele não está mais livre).
func ao_golpe_seu(e: Dictionary) -> void:
	if int(e.get("who", 0)) != 0:
		return
	var estava := preso
	preso = bool(e.get("clinch", preso)) and str(e.get("phase_after", "standing")) != "ground"
	if str(e.get("phase_after", "standing")) == "ground" or preso:
		fase = "de4"
	if estava != preso:
		_estreitar(false)


## O número deste golpe seu é dourado? (a janela aberta de 1 s depois da patada, o motor marca `posture == open`)
func dourado(e: Dictionary) -> bool:
	return int(e.get("who", 0)) == 0 and str(e.get("posture", "")) == "open"


func _livre() -> bool:
	var l := _l1()
	if str(l.estado) in ["ko", "preso"] or preso:
		return false
	if t._fase_visual == "ground":
		return false
	return not (t._pn != null and t._pn.em_cena())


func _estreitar(em_pe: bool) -> void:
	var s: Sprite2D = _l1().sombra
	s.scale.x = 0.62 if em_pe else 1.0  # a sombra no chão estreita quando ele levanta


## K.O. no meio do aviso: ele cai de pé para trás, alto e lento (`ko_stand`); senão tomba de lado de 4 (`ko`).
func nome_ko(nome: String) -> String:
	for e in t.luta.get("events", []):
		if bool(e.get("ko", false)) and int(e.get("who", 0)) == 0 and str(e.get("posture", "")) == "stand":
			return "ko_stand" if t._existe_anim(1, "ko_stand") else nome
	return nome


# ---------------------------------------------------------------------------------------------- a régua dos avisos de texto

## Pode sair um aviso de texto agora? Um por vez, ≥ 1,2 s depois do anterior, e nunca com o letreiro do round na tela (o aviso espera... ou é descartado).
func aviso_livre() -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	return t._clock - float(t._aviso_t) >= AVISO_VIDA + AVISO_INTERVALO - 1.0e-6


## Um aviso MENOR (trava, DEBAIXO DO PANO!) só sai se o próximo EM PÉ! ainda couber depois dele (começa ≥ 1,2 s depois do fim do menor).
func aviso_menor_livre() -> bool:
	if not aviso_livre():
		return false
	var agora: float = t._clock
	for s in _stands:
		if float(s) > agora and float(s) < agora + AVISO_VIDA + AVISO_INTERVALO:
			return false
	return true


func _chave(tp: float) -> int:
	return int(roundf(tp * 1000.0))


## O aviso (ícone 16x16 + texto 2x) sobe de cima da cabeça dele EM PÉ (y fixo) e some em 0,7 s. `chave` = id do texto; `icone` = a silhueta (EM PÉ!) ou "".
func _aviso_texto(chave: String, padrao: String, icone: String) -> void:
	var texto := UiTema.txt(chave, padrao)
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var tem_icone := icone != "" and not UiTema.sprite(icone).is_empty()
	var grupo := w + (19.0 if tem_icone else 0.0)
	var base: Vector2 = _l1().base
	var cab: Array = _info().get("stand_head", [-21, -106])
	var x := clampf(roundf(base.x + float(cab[0]) - grupo / 2.0), 4.0, 636.0 - grupo)
	var y := maxf(roundf(base.y + float(cab[1]) - 34.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := Control.new()
	a.name = "AvisoUrso"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(grupo, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	_aviso = a
	var placa := ColorRect.new()  # fundo escuro: o aviso lê limpo sobre o fundo claro do hangar
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(grupo + 6.0, 20)
	a.add_child(placa)
	if tem_icone:
		UiTema.textura_rect(a, icone, 0, 1)
	var rot := UiTema.rotulo(a, texto, UiTema.Y1, 19.0 if tem_icone else 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, grupo + 8.0, 34.0))  # o aviso lê limpo: nenhum número de dano por baixo
	t._aviso_t = t._clock
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, AVISO_VIDA * 0.3).set_delay(AVISO_VIDA * 0.7)
	tw.tween_callback(a.queue_free)


# ---------------------------------------------------------------------------------------------- agenda da luta

## Os eventos do roteiro (`bear.events`) viram quadros e sons. Chamado por `_agendar_tudo` depois dos eventos de luta.
func agendar() -> void:
	# no LUTEM! ele sai dos destroços direto para 4 patas
	t._cue(-0.7, func() -> void: _levantar_dos_destrocos())
	for e in b.get("events", []):
		var te := float(e.t)
		if te >= _fim_real - 1.0e-9 and str(e.kind) != "stand":
			continue  # a patada que o K.O. ou o gongo impediu não sai
		match str(e.kind):
			"stand":
				t._cue(te, func() -> void: _subir(e))
			"arm":
				t._cue(te, func() -> void: _armar())
			"open":
				t._cue(te, func() -> void: _abrir(e))
				var ate := float(e.get("until", te + 1.0))
				var cada := float(tela.get("breath_every_s", 0.4))
				var k := 0
				while te + cada * float(k) < ate - 0.2:
					var tb := te + cada * float(k)
					t._cue(tb, func() -> void: _bafo(k == 0))
					k += 1
			"close":
				t._cue(te, func() -> void: _fechar())
			"paw_lost":
				t._cue(te - 0.12, func() -> void: _perdida())


func _subir(e: Dictionary) -> void:
	var l := _l1()
	if not _livre():
		return  # ele não estava livre quando o aviso começaria: não levanta (sem pose, sem som, sem texto)
	fase = "stand"
	_estreitar(true)
	t._tocar(1, "stand_up")
	t.sfx.urso("stand")
	var tp := float(e.get("until", 0.0))
	if aviso_livre():
		_aviso_texto("fight_urso_stand", "EM PÉ!", str(_info().get("stand_icon", "icon_urso_stand")))
		_em_pe_dado[_chave(tp)] = true
	l.estado = "idle"


func _armar() -> void:
	if fase == "stand" and str(_l1().estado) != "ko":
		t._tocar(1, "arm")


func _abrir(_e: Dictionary) -> void:
	if str(_l1().estado) == "ko":
		return
	fase = "open"
	_estreitar(false)
	if str(_l1().spr.nome_sprite) != t._nome(1, "heavy") or not _l1().spr.esta_tocando():
		t._repouso(1)


func _bafo(primeiro: bool) -> void:
	if fase != "open" or str(_l1().estado) == "ko":
		return
	var s := UiTema.sprite(t._nome(1, "open"))
	var pontos: Array = s.get("breath_at", [[-67, -12]])
	var p: Array = pontos[0]
	var base: Vector2 = _l1().base
	_fx_tocar(_nome_efeito("breath", "fx_urso_breath"), base + Vector2(float(p[0]), float(p[1])))
	if primeiro:
		t.sfx.urso("breath")


func _fechar() -> void:
	if fase != "open":
		return
	fase = "de4"
	if str(_l1().estado) != "ko":
		t._tocar(1, "close")


func _perdida() -> void:
	# a patada não saiu (ele foi derrubado, preso ou coberto no meio do aviso): o arranhão sai de onde ele está, de 4
	if fase == "stand":
		fase = "de4"
		_estreitar(false)


## Efeitos do ataque dele (chamado por `_agendar_evento` com o contato em `tc` e a antecipação `antes`): som, arco da patada, riscos do arranhão, poeira da descida.
func ao_agendar_ataque(e: Dictionary, tc: float, antes: float, anim: String) -> void:
	var l := _l1()
	if anim == "heavy":
		t._cue(tc - antes, func() -> void: t.sfx.urso("paw"))
		t._cue(tc + 0.1, func() -> void: _arco())
		t._cue(tc + 0.2, func() -> void: _poeira())
		t._cue(tc, func() -> void: _patada_reserva(tc))
	else:
		t._cue(tc - antes, func() -> void: t.sfx.urso("scratch"))
		t._cue(tc + 0.083, func() -> void: _riscos(anim))


func _patada_reserva(tp: float) -> void:
	# PATADA! só como reserva: o EM PÉ! dessa patada não saiu e a régua deixa agora
	if _em_pe_dado.has(_chave(tp)) or str(_l1().estado) == "ko":
		return
	if aviso_livre():
		_aviso_texto("fight_urso_paw", "PATADA!", "")


func _arco() -> void:
	if str(_l1().estado) == "ko":
		return
	var spr: AnimSprite = _l1().spr
	_fx_tocar(_nome_efeito("paw_trail", "fx_urso_paw_trail"), spr.position)


func _poeira() -> void:
	if str(_l1().estado) == "ko":
		return
	t.sfx.urso("land")
	var hs: Array = UiTema.sprite(t._nome(1, "heavy")).get("hands", [])
	var base: Vector2 = _l1().spr.position
	var qual := mini(3, hs.size() - 1)
	if qual < 0:
		_fx_tocar(_nome_efeito("dust", "fx_urso_dust"), base)
		return
	for chave in ["hand_front", "hand_back"]:
		var h: Array = hs[qual].get(chave, [-30, -3])
		_fx_tocar(_nome_efeito("dust", "fx_urso_dust"), Vector2(base.x + float(h[0]), base.y))


func _riscos(anim: String) -> void:
	if str(_l1().estado) == "ko":
		return
	var s := UiTema.sprite(t._nome(1, anim))
	var hp: Array = s.get("hit_point", [-66, -33])
	var base: Vector2 = _l1().spr.position
	_fx_tocar(_nome_efeito("claw", "fx_urso_claw"), base + Vector2(float(hp[0]), float(hp[1])), anim == "ground_punch")


## O número dourado ganha um brilho no canto de cima à direita (1 vez, 12 qps). `origem` = onde o número nasceu; `texto` = o que ele diz.
func brilho_do_numero(origem: Vector2, texto: String) -> void:
	var meia := UiTema.largura(texto) * UiTema.escala_numero(false) / 2.0
	_fx_tocar(_nome_efeito("glint", "fx_open_glint"), origem + Vector2(meia + 2.0, -5.0))


# ---------------------------------------------------------------------------------------------- a entrada (a vinheta do banco)

func tem_vinheta() -> bool:
	return float(momento.get("total_s", 0.0)) > 0.0


## Começa a entrada (chamado por `_iniciar_pre`). Completa (1ª luta da linhagem): anda de 4, senta, o banco quebra, o juiz anota, o nome. Curta: ele já está nos destroços.
## true = a tela fica em `_pre == "urso"` (o relógio da luta espera). Mesma semente = mesmo resultado com e sem vinheta.
func entrada() -> bool:
	if TelaLuta.pular_entrada or not tem_vinheta():
		_posicionar_final()
		return false
	t._pre = "urso"
	t._pre_t = 0.0
	_pt = 0.0
	_passos = 0
	_feitos.clear()
	t.sfx.publico(-16.0)
	if _completa:
		_banco.parar(0)  # o banco inteiro
		_colocar(Vector2(ENTRADA_X, _l1().base.y))
		_tocar_folha("walk", true)
	else:
		_posicionar_final()
	return true


func _colocar(p: Vector2) -> void:
	var l := _l1()
	p = Vector2(roundf(p.x), roundf(p.y))
	l.spr.position = p
	l.sombra.position = p + Vector2(0, -1)


func _tocar_folha(acao: String, loop: bool) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(t._nome(1, acao))
	var seq: Array = []
	for q in spr.hframes:
		seq.append(q)
	spr.tocar(seq, float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), loop)


## O estado final da entrada (e o da entrada curta): sentado nos destroços no córner, o banco quebrado.
func _posicionar_final() -> void:
	_na_banco = true
	_banco.parar(_quadro_destrocos())
	_colocar(_sentado())
	_tocar_folha("bench_wreck", true)
	_estreitar(false)


func _marco(passo: String, padrao: float) -> float:
	return float(_marcos.get(passo, padrao))


func passo(delta: float) -> void:
	_pt += delta
	t._pre_t = _pt
	var total := float(momento.get("total_s", 3.6))
	var l := _l1()
	if _completa:
		var t_sit := _marco("sit", 1.0)
		var t_quebra := _marco("break", 1.6)
		var t_quieto := _marco("sit_still", 2.0)
		var t_nome := _marco("name", 2.8)
		if _pt < t_sit:
			var k := clampf(_pt / maxf(t_sit, 0.01), 0.0, 1.0)
			_colocar(Vector2(lerpf(ENTRADA_X, _sentado().x, k), l.base.y))
			var n := int(floor(_pt / PASSO_S))
			if n > _passos:
				_passos = n
				t.sfx.urso("step")
		elif not _feitos.has("sit"):
			_feitos["sit"] = true
			_colocar(_sentado())
			_tocar_folha("bench_sit", false)
			t.sfx.urso("creak")
		if _pt >= t_quebra and not _feitos.has("quebra_a"):
			_feitos["quebra_a"] = true
			_banco.parar(1)
			t.sfx.urso("creak")
		if _pt >= t_quebra + 0.2 and not _feitos.has("quebra_b"):
			_feitos["quebra_b"] = true
			_banco.parar(2)
			_tocar_folha("bench_wreck", true)  # ele desce 6 px no mesmo quadro (já desenhado na folha)
			t.sfx.urso("break")
			t._tremer(1, 0.2)
			var c := _canto()
			_fx_tocar(_nome_efeito("dust", "fx_urso_dust"), c + Vector2(-18, 0))
			_fx_tocar(_nome_efeito("dust", "fx_urso_dust"), c + Vector2(18, 0))
		if _pt >= t_quieto and not _feitos.has("quieto"):
			_feitos["quieto"] = true
			_banco.parar(_quadro_destrocos())
			_linha_do_juiz()
			t.sfx.urso("cough")
		if _pt >= t_nome and not _feitos.has("nome"):
			_feitos["nome"] = true
			_letreiro_do_nome()
	elif _pt >= 0.5 and not _feitos.has("nome"):
		_feitos["nome"] = true
		_letreiro_do_nome()
	if _pt >= total:
		_terminar_entrada()


## E4: uma linha pequena sobe do papel da mesa do juiz (sem caixa grande, 0,8 s).
func _linha_do_juiz() -> void:
	var texto := str(momento.get("bench_line", ""))
	if texto == "":
		return
	var w := roundf(UiTema.largura(texto))
	var x := roundf(630.0 - w)  # encostada na borda direita, em cima da mesa do juiz (o urso fica à esquerda dela)
	var topo := 296.0
	var grupo := Control.new()
	grupo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grupo.position = Vector2(0, topo + 8.0)
	grupo.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(grupo)
	var placa := ColorRect.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(x - 3.0, -1.0)
	placa.size = Vector2(w + 6.0, 13.0)
	grupo.add_child(placa)
	UiTema.rotulo(grupo, texto, UiTema.CREAM, x, 0.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_linha_juiz = grupo
	var tw: Tween = grupo.create_tween()
	tw.tween_property(grupo, "position:y", topo, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(grupo, "modulate:a", 0.0, 0.15)
	tw.tween_callback(grupo.queue_free)


## E5: o letreiro do nome, 2 linhas (1ª vez: O INSCRITO Nº 12 / PROFISSÃO: URSO; depois ARMANDO PARDO / PEGA O BANCO E SENTA), mais uma batida de tambor.
func _letreiro_do_nome() -> void:
	var linhas := str(t.luta.get("intro_line", "")).to_upper().split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	t.sfx.urso("drum")
	t._tremer(1, 0.15)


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


func _levantar_dos_destrocos() -> void:
	if not _na_banco:
		return
	_na_banco = false
	var l := _l1()
	if str(l.estado) == "ko":
		return
	_tocar_folha("bench_rise", false)
	var base: Vector2 = l.base
	var de := _sentado()
	if _tween_pos != null and _tween_pos.is_valid():
		_tween_pos.kill()
	_tween_pos = t.create_tween()
	_tween_pos.tween_interval(LEVANTA_S)
	_tween_pos.tween_callback(func() -> void:
		_tocar_folha("walk", true)
		t.sfx.urso("step"))
	_tween_pos.tween_method(func(k: float) -> void: _colocar(de.lerp(base, k)), 0.0, 1.0, VOLTA_S)
	_tween_pos.tween_callback(func() -> void:
		_colocar(base)
		if str(l.estado) != "ko":
			t._repouso(1))


## X2 (derrota): o urso volta de 4 ao canto e senta nos destroços. Sério: nenhum rugido, nenhuma pose em pé.
func volta_ao_banco() -> void:
	var l := _l1()
	fase = "de4"
	preso = false
	_estreitar(false)
	l.estado = "idle"
	_tocar_folha("walk", true)
	var de: Vector2 = l.spr.position
	var para := _sentado()
	if _tween_pos != null and _tween_pos.is_valid():
		_tween_pos.kill()
	_tween_pos = t.create_tween()
	_tween_pos.tween_method(func(k: float) -> void: _colocar(de.lerp(para, k)), 0.0, 1.0, 0.8)
	_tween_pos.tween_callback(func() -> void:
		_colocar(para)
		_tocar_folha("bench_wreck", true))
	t.sfx.urso("step")
