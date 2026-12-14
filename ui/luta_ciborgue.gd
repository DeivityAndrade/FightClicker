class_name LutaCiborgue
extends RefCounted
## Fase 10d2: o que só a luta da PRENSA (o ciborgue do torneio secreto, Hangar do Dirigível Parado) tem na tela. Tudo visual: o motor já decidiu a luta
## (`luta.cyborg`: events tick|jam|open|unlock|close, cada um com o estado stand|ground|clinch); aqui só se escolhe a pose e o efeito.
## Mesma interface do `LutaUrso` (a `tela_luta.gd` guarda o controlador em `_ur` e chama os mesmos ganchos; `_pre == "urso"` é a vinheta).
## As regras (luta clara, o dono precisa ler na hora):
##  C1 o TIQUE é sempre o mesmo direto da prensa, um por segundo, com o "tss" SÓ no contato (heavy / ground_punch, quadro 1; C6);
##  C2 o EMPERRA começa no MESMO quadro do gesto: jam_start (a prensa para no meio do soco), halo VERMELHO na luz-piloto, faísca, o aviso EMPERROU! e o servo;
##  C3 na janela de 1 s a mão de gente bate no cotovelo aos 0,3 e aos 0,7 s (quadro 1 do jam_hold, som de lata) e os números do jogador saem dourados;
##  C4 o "plim" fecha a janela: jam_release, halo VERDE, vapor. Tudo igual em pé, no chão (jam_ground_*) e preso no clinch (jam_clinch_*);
##  C5 ele não cansa, não levanta, não ruge: o cenário não anda (só a torcida); K.O. e derrota sempre à vista.
## Nada aqui sorteia ou calcula resultado; o relógio da luta só espera durante a vinheta (`_pre == "urso"`), como nas outras entradas.

const Z_EFEITO := 880  # abaixo dos números de dano (900+), acima dos lutadores e das cordas
const Z_PENUMBRA := 317  # a penumbra da vinheta: atrás dos lutadores (318), na frente do fundo e da torcida
const AVISO_VIDA := 0.7
const AVISO_INTERVALO := 1.2
const TAPA_S := 0.1  # o quadro do tapa dura 0,1 s

var t  # a TelaLuta (sem tipo: os membros são dela)
var c: Dictionary = {}  # luta.cyborg
var tela: Dictionary = {}  # cyborg_screen (os tempos da tela)
var momento: Dictionary = {}
var fase := "livre"  # livre | jam (a janela do emperra: entre T e o "plim")
var preso := false  # clinch do jogador (ele é preso, cabeça baixa)
var _aviso: Control
var _aviso_tr: Control  # B1 da 10d2: o aviso da trava (NÃO DOBRA!/TRAVOU!), num lugar só dele (mais alto que o EMPERROU!)
var _trava_t := -100.0
var _halo: Control
var _jams: Array = []  # horas dos emperras (a régua guarda a vaga do EMPERROU!)
var _jam_t := -1.0  # hora do emperra em andamento (quem não bate com ela, não anima mais)
var _jam_estado := "stand"
var _pt := 0.0  # tempo da vinheta
var _marcos: Array = []
var _proximo := 0
var _completa := false
var _fim_real := 0.0
var _penumbra: ColorRect
var _linha: Control
var _linha_juiz: Control
var _tween_queda: Tween
var _tap_s: Dictionary = {}  # o que da vinheta já foi feito


func _init(tela_) -> void:
	t = tela_
	var l: Dictionary = t.luta
	c = l.get("cyborg", {}) if l.get("cyborg", {}) is Dictionary else {}
	tela = c.get("screen", {}) if c.get("screen", {}) is Dictionary else {}
	momento = l.get("moment", {}) if l.get("moment", {}) is Dictionary else {}


## A luta é da PRENSA? (o motor mandou o bloco `cyborg`)
static func e_ciborgue(luta: Dictionary) -> bool:
	return bool(luta.get("secret", false)) and luta.get("cyborg", {}) is Dictionary and not (luta.get("cyborg", {}) as Dictionary).is_empty()


func _info() -> Dictionary:
	return UiTema.manifest().get("by_data_id", {}).get("cyborg_hud", {})


func _l1() -> Dictionary:
	return t._l[1]


func _ponto(chave: String, estado: String, padrao: Array) -> Vector2:
	var d: Dictionary = _info().get(chave, {})
	var p: Array = d.get(estado, padrao)
	return Vector2(float(p[0]), float(p[1]))


## Onde ele está agora, pelo que se vê (e não pelo que o motor marcou): chão (de costas), preso ou em pé.
func _estado_visual() -> String:
	if preso:
		return "clinch"
	if t._fase_visual == "ground" and t._pose_chao_ok():
		return "ground"
	return "stand"


func _folha(estado: String) -> String:
	var f: Dictionary = tela.get("jam_sheets", {"stand": "jam", "ground": "jam_ground", "clinch": "jam_clinch"})
	return str(f.get(estado, "jam"))


# ---------------------------------------------------------------------------------------------- montagem

func montar() -> void:
	_modo_limpar()
	fase = "livre"
	preso = false
	_pt = 0.0
	_proximo = 0
	_jam_t = -1.0
	_tap_s.clear()
	_jams.clear()
	_completa = bool(momento.get("full", false)) and float(momento.get("total_s", 0.0)) > 0.0
	for e in c.get("events", []):
		if str(e.kind) == "jam":
			_jams.append(float(e.t))
	var res: Dictionary = t.luta.get("result", {})
	_fim_real = float(res.get("t_ko", res.get("t_end", 0.0))) if bool(res.get("ko", false)) else float(res.get("t_end", 0.0))
	_marcos = (momento.get("marks", []) as Array).duplicate(true)
	_marcos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.t) < float(b.t))
	var base: Vector2 = _l1().base
	_l1().sombra.position = base + Vector2(0, -1)


func _modo_limpar() -> void:
	if _tween_queda != null and _tween_queda.is_valid():
		_tween_queda.kill()
	_tween_queda = null
	_aviso = null
	_aviso_tr = null
	_trava_t = -100.0
	_halo = null
	_penumbra = null
	_linha = null
	_linha_juiz = null


# ---------------------------------------------------------------------------------------------- pose e estado

## A pose parada dele (o `_repouso` da tela pergunta): guarda, ou preso no clinch. No chão a tela já usa a pose de chão.
func pose_repouso() -> String:
	return "held_clinch" if preso else "idle"


## Filtro do `_tocar(1, acao)`: na janela do emperra ele continua batendo no cotovelo (nenhuma reação a golpe troca a pose; o golpe só balança 1 px);
## fora dela, as reações com nome de cabeça/corpo caem no `hit` (a folha só tem o `hit`, o `hit_clinch` e o `ground_hit`). "" = não toca.
func filtrar_acao(acao: String) -> String:
	if fase == "jam" and (acao.begins_with("hit") or acao in ["dodge", "block", "ground_hit", "hit_clinch"]):
		_balanco()
		return ""
	if acao.begins_with("hit") and acao not in ["hit", "hit_clinch"]:
		return "hit"
	return acao


## A animação do golpe DELE (o motor diz `bear_move`; só existe o TIQUE): o direto da prensa em pé, a subida reta no chão, a prensa pendurada preso.
func anim_do_ataque(_e: Dictionary, anim: String, no_chao: bool) -> String:
	if no_chao:
		return anim
	if preso:
		return "held_clinch"
	return "heavy"


## A reação dele a um golpe seu: a folha tem só `hit`.
func reacao_do_golpe(_e: Dictionary, reacao: String) -> String:
	if reacao in ["hit_head", "hit_body", "hit_up", "hit_leg", "hit_spin", "block", "signature"]:
		return "hit"
	return reacao


## Um golpe seu entrou nele (`_acertou`): derrubado ou preso muda a pose de repouso.
func ao_golpe_seu(e: Dictionary) -> void:
	if int(e.get("who", 0)) != 0:
		return
	preso = bool(e.get("clinch", preso)) and str(e.get("phase_after", "standing")) != "ground"


## O número deste golpe seu é dourado? (a janela do emperra: o motor marca `posture == open`)
func dourado(e: Dictionary) -> bool:
	return int(e.get("who", 0)) == 0 and str(e.get("posture", "")) == "open"


func _vivo() -> bool:
	if str(_l1().estado) == "ko":
		return false
	return not (t._pn != null and t._pn.em_cena())


func nome_ko(nome: String) -> String:
	return nome


func _balanco() -> void:
	var spr: AnimSprite = _l1().spr
	if not is_instance_valid(spr):
		return
	var p0: Vector2 = spr.position
	var tw: Tween = spr.create_tween()
	tw.tween_property(spr, "position:x", p0.x + 1.0, 0.03)
	tw.tween_property(spr, "position:x", p0.x, 0.05)


# ---------------------------------------------------------------------------------------------- a régua dos avisos de texto

func aviso_livre() -> bool:
	if t._banner.visible or t._banner_sub.visible:
		return false
	return t._clock - float(t._aviso_t) >= AVISO_VIDA + AVISO_INTERVALO - 1.0e-6


## Um aviso MENOR (NÃO DOBRA!, TRAVOU!) só sai se o próximo EMPERROU! ainda couber depois dele.
func aviso_menor_livre() -> bool:
	if not aviso_livre():
		return false
	var agora: float = t._clock
	for j in _jams:
		if float(j) > agora and float(j) < agora + AVISO_VIDA + AVISO_INTERVALO:
			return false
	return true


## B1 da 10d2: o sinal da trava NÃO disputa a régua do EMPERROU!: tem lugar próprio (22 px acima dele), então os dois podem estar na tela juntos sem se cobrir.
## Só espera 1,2 s do aviso de trava anterior (um por vez).
func aviso_trava(texto: String) -> bool:
	if texto == "" or t._clock - _trava_t < AVISO_INTERVALO:
		return false
	_trava_t = t._clock
	if is_instance_valid(_aviso_tr):
		_aviso_tr.queue_free()
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var x := clampf(roundf(base.x - 10.0 - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y - 98.0 - 34.0 - 24.0), 30.0)
	var a := Control.new()
	a.name = "AvisoTrava"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(w, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	_aviso_tr = a
	var placa := ColorRect.new()
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(w + 6.0, 20)
	a.add_child(placa)
	var rot := UiTema.rotulo(a, texto, UiTema.WHITE, 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, 0.15).set_delay(AVISO_VIDA * 0.9)  # a trava fica um pouco mais: pode coincidir com o EMPERROU!
	tw.tween_callback(a.queue_free)
	return true


func _aviso_texto(chave: String, padrao: String) -> void:
	var texto := UiTema.txt(chave, padrao)
	var esc := 2
	var w := roundf(UiTema.largura(texto)) * float(esc)
	var base: Vector2 = _l1().base
	var cab := Vector2(-10.0, -98.0)  # a cabeça dele em guarda (head_at do idle)
	var x := clampf(roundf(base.x + cab.x - w / 2.0), 4.0, 636.0 - w)
	var y := maxf(roundf(base.y + cab.y - 34.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := Control.new()
	a.name = "AvisoPrensa"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y + 8.0)
	a.size = Vector2(w, 18)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	_aviso = a
	var placa := ColorRect.new()  # fundo escuro: o aviso lê limpo sobre o fundo claro do hangar
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placa.color = Color(UiTema.INK, 0.72)
	placa.position = Vector2(-3, -1)
	placa.size = Vector2(w + 6.0, 20)
	a.add_child(placa)
	var rot := UiTema.rotulo(a, texto, UiTema.Y1, 0.0, 2.0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	rot.scale = Vector2(esc, esc)
	t._limpar_numeros_em(Rect2(x - 4.0, y - 8.0, w + 8.0, 34.0))  # o aviso lê limpo: nenhum número de dano por baixo
	t._aviso_t = t._clock
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, AVISO_VIDA * 0.3).set_delay(AVISO_VIDA * 0.7)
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


## Faísca: pontinhos amarelos e brancos que saem do cotovelo e somem em 0,25 s.
func _faisca(p: Vector2, n: int) -> void:
	var cores := [UiTema.Y2, UiTema.WHITE, UiTema.Y1]
	for i in n:
		var ang := (TAU / float(n)) * float(i) + 0.5
		var dist := 7.0 + float((i * 5) % 7)
		var r := _quadrado(p, Vector2(2, 2), cores[i % cores.size()])
		var alvo := r.position + Vector2(cos(ang), sin(ang) - 0.4) * dist
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position", Vector2(roundf(alvo.x), roundf(alvo.y)), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.1).set_delay(0.14)
		tw.tween_callback(r.queue_free)


## Vapor: 3 quadradinhos claros que sobem 10 px em 0,4 s.
func _vapor(p: Vector2) -> void:
	for i in 3:
		var r := _quadrado(p + Vector2(float(i * 3 - 3), 0.0), Vector2(3, 3), Color(UiTema.CREAM, 0.8))
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position:y", r.position.y - 10.0 - float(i * 2), 0.4)
		tw.parallel().tween_property(r, "modulate:a", 0.0, 0.25).set_delay(0.15)
		tw.tween_callback(r.queue_free)


func _poeira(p: Vector2) -> void:
	for i in 6:
		var lado := -1.0 if i % 2 == 0 else 1.0
		var r := _quadrado(p + Vector2(0, -2), Vector2(3, 3), Color(UiTema.CREAM, 0.7))
		var tw: Tween = r.create_tween()
		tw.tween_property(r, "position", r.position + Vector2(lado * (6.0 + float(i) * 3.0), -3.0 - float(i % 3) * 2.0), 0.3)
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


## A luz-piloto: um halo em volta da luz pintada na folha (vermelho piscando na janela; verde no "plim"). `estado` = stand | ground | clinch.
func _luz_on(estado: String) -> void:
	_luz_off()
	var spr: AnimSprite = _l1().spr
	var p := spr.position + _ponto("light_at", estado, [-7, -82])
	var g := Control.new()
	g.name = "LuzPrensa"
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.position = Vector2(roundf(p.x), roundf(p.y))
	g.z_index = Z_EFEITO
	t._mundo.add_child(g)
	var halo := ColorRect.new()
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halo.color = Color(UiTema.R3, 0.55)
	halo.position = Vector2(-4, -4)
	halo.size = Vector2(9, 9)
	g.add_child(halo)
	var nucleo := ColorRect.new()
	nucleo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nucleo.color = UiTema.R3
	nucleo.position = Vector2(-1, -1)
	nucleo.size = Vector2(3, 3)
	g.add_child(nucleo)
	_halo = g
	var tw: Tween = g.create_tween().set_loops()
	tw.tween_callback(func() -> void:
		if not is_instance_valid(halo):
			return
		if str(_l1().estado) == "ko":
			_luz_off()
			return
		halo.visible = not halo.visible)
	tw.tween_interval(0.125)


func _luz_off() -> void:
	if is_instance_valid(_halo):
		_halo.queue_free()
	_halo = null


## O "plim": a luz fica verde por um instante e some.
func _luz_verde() -> void:
	if not is_instance_valid(_halo):
		return
	var g := _halo
	_halo = null
	for ch in g.get_children():
		(ch as ColorRect).visible = true
	(g.get_child(0) as ColorRect).color = Color(UiTema.G3, 0.55)
	(g.get_child(1) as ColorRect).color = UiTema.G3
	var tw: Tween = g.create_tween()
	tw.tween_interval(0.3)
	tw.tween_callback(g.queue_free)


func _tocar_folha(acao: String, loop: bool, ao_fim: Callable = Callable()) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(t._nome(1, acao))
	var seq: Array = []
	for q in spr.hframes:
		seq.append(q)
	spr.tocar(seq, float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), loop, ao_fim)


func _quadro(acao: String, q: int) -> void:
	var spr: AnimSprite = _l1().spr
	spr.definir(t._nome(1, acao))
	spr.parar(q)


func _cotovelo(estado: String) -> Vector2:
	return (_l1().spr as AnimSprite).position + _ponto("elbow_at", estado, [-22, -74])


# ---------------------------------------------------------------------------------------------- agenda da luta

## Os eventos do roteiro (`cyborg.events`) viram quadros e sons. Chamado por `_agendar_tudo` depois dos eventos de luta.
func agendar() -> void:
	var taps: Array = _info().get("taps", [0.3, 0.7])
	var inicio := float(tela.get("jam_start_s", 0.2))
	t._cue(_fim_real + 0.02, func() -> void: _luz_off())  # K.O. ou gongo no meio da janela: a luz apaga
	for e in c.get("events", []):
		var te := float(e.t)
		if te >= _fim_real - 1.0e-9:
			continue  # o emperra que o K.O. ou o gongo impediu não sai
		match str(e.kind):
			"jam":
				t._cue(te, func() -> void: _travar(te))
				t._cue(te + inicio, func() -> void: _segurar(te, 0))
				for tp in taps:
					var ti := float(tp)
					t._cue(te + ti, func() -> void: _tapa(te))
					t._cue(te + ti + TAPA_S, func() -> void: _segurar(te, 0))
			"unlock":
				t._cue(te, func() -> void: _destravar(te - float(tela.get("unlock_at_s", 1.0))))
			"close":
				t._cue(te, func() -> void: _fechar())


func _travar(te: float) -> void:
	fase = "jam"
	if not _vivo():
		_jam_t = -1.0
		return
	_jam_t = te
	_jam_estado = _estado_visual()
	var f := _folha(_jam_estado)
	_tocar_folha(f + "_start", false)
	t.sfx.cib("jam")
	t.sfx.cib("spark")
	_faisca(_cotovelo(_jam_estado), 6)
	_vapor(_cotovelo(_jam_estado) + Vector2(-2, -4))
	_luz_on(_jam_estado)
	var spr: AnimSprite = _l1().spr
	spr.modulate = Color(1.7, 0.75, 0.75)  # o clarão vermelho do travamento
	spr.create_tween().tween_property(spr, "modulate", Color.WHITE, 0.2)
	t._tremer(1, 0.12)
	_aviso_texto("fight_cib_jam", "EMPERROU!")  # B2 da 10d2: o EMPERROU! nunca é coberto (nem por banner nem pela régua)


## O mesmo emperra ainda é o de agora e a pose de lá é a de cá (se ele caiu ou foi preso no meio da janela, a pose de queda manda).
func _mesmo(te: float) -> bool:
	return fase == "jam" and absf(_jam_t - te) < 1.0e-6 and _vivo() and _estado_visual() == _jam_estado


func _segurar(te: float, q: int) -> void:
	if _mesmo(te):
		_quadro(_folha(_jam_estado) + "_hold", q)


func _tapa(te: float) -> void:
	if not _mesmo(te):
		return
	_quadro(_folha(_jam_estado) + "_hold", 1)
	t.sfx.cib("slap")
	_faisca(_cotovelo(_jam_estado), 3)


func _destravar(te: float) -> void:
	if not (fase == "jam" and absf(_jam_t - te) < 1.0e-6):
		_luz_off()
		return
	var estado := _jam_estado
	fase = "livre"
	_jam_t = -1.0
	_luz_verde()
	if not _vivo() or _estado_visual() != estado:
		return
	t.sfx.cib("plim")
	_vapor(_cotovelo(estado))
	_tocar_folha(_folha(estado) + "_release", false, func() -> void:
		if str(_l1().estado) != "ko":
			t._repouso(1))


func _fechar() -> void:
	fase = "livre"


## Efeitos do ataque dele (chamado por `_agendar_evento` com o contato em `tc`): o "tss" do compressor só no contato do direto (C6).
func ao_agendar_ataque(_e: Dictionary, tc: float, _antes: float, anim: String) -> void:
	var folhas: Array = _info().get("tss_sheets", ["heavy", "ground_punch"])
	if anim in folhas:
		t._cue(tc, func() -> void:
			if str(_l1().estado) == "ko":
				return
			t.sfx.cib("tss")
			_vapor(_cotovelo("ground" if anim == "ground_punch" else "stand")))


# ---------------------------------------------------------------------------------------------- a entrada (a vinheta do teto)

func tem_vinheta() -> bool:
	return float(momento.get("total_s", 0.0)) > 0.0


## Começa a entrada (chamado por `_iniciar_pre`). Completa (1ª luta da linhagem): a luz apaga, a linha vermelha varre, ele cai do teto, aterrissa, levanta,
## a prensa trava, ele bate no cotovelo, destrava, o nome. Curta: ele já entra dando o tapa no cotovelo. true = a tela fica em `_pre == "urso"`.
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
	if _completa:
		_l1().spr.visible = false
		_l1().sombra.visible = false
		_colocar(Vector2(_l1().base.x, float(_info().get("fall_from_y", -30.0))))
	else:
		_colocar(_l1().base)
		_l1().spr.visible = true
		_l1().sombra.visible = true
		_travar_vinheta(false)
	return true


func _colocar(p: Vector2) -> void:
	var l := _l1()
	p = Vector2(roundf(p.x), roundf(p.y))
	l.spr.position = p
	l.sombra.position = Vector2(p.x, l.base.y - 1.0)


func _travar_vinheta(com_start: bool) -> void:
	_jam_estado = "stand"
	fase = "jam"
	_jam_t = 0.0
	if com_start:
		_tocar_folha("jam_start", false)
	else:
		_quadro("jam_hold", 0)
	t.sfx.cib("jam")
	_faisca(_cotovelo("stand"), 6)
	_luz_on("stand")


func passo(delta: float) -> void:
	_pt += delta
	t._pre_t = _pt
	var total := float(momento.get("total_s", 4.0))
	if _completa:
		while _proximo < _marcos.size() and _pt >= float((_marcos[_proximo] as Dictionary).t) - 1.0e-9:
			_marco(_marcos[_proximo])
			_proximo += 1
		_acompanhar()
	else:
		_curta()
	if _pt >= total:
		_terminar_entrada()


func _marco(m: Dictionary) -> void:
	var l := _l1()
	match str(m.step):
		"dark_line":
			_penumbra = ColorRect.new()
			_penumbra.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_penumbra.color = Color(UiTema.INK, 0.72)
			_penumbra.position = Vector2.ZERO
			_penumbra.size = Vector2(640, 360)
			_penumbra.z_index = Z_PENUMBRA
			t._mundo.add_child(_penumbra)
			UiTema.ignorar(_penumbra, "penumbra da vinheta: cobre a arena inteira (640x360) por 1 s", true)
			_linha = Control.new()
			_linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_linha.position = Vector2(-4, 70)
			_linha.z_index = Z_PENUMBRA + 1
			t._mundo.add_child(_linha)
			UiTema.ignorar(_linha, "linha vermelha que varre a arena da esquerda para a direita (some sozinha)", true)
			var fio := ColorRect.new()
			fio.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fio.color = UiTema.R3
			fio.size = Vector2(2, 250)
			_linha.add_child(fio)
			var rastro := ColorRect.new()
			rastro.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rastro.color = Color(UiTema.R3, 0.25)
			rastro.position = Vector2(-8, 0)
			rastro.size = Vector2(8, 250)
			_linha.add_child(rastro)
			var tw: Tween = _linha.create_tween()
			tw.tween_property(_linha, "position:x", 644.0, 0.5)
			tw.tween_callback(_linha.queue_free)
			t.sfx.cib("jam")
		"drop":
			l.spr.visible = true
			_tocar_folha("entrance", true)
			t.sfx.cib("drop")
			if _penumbra != null:
				_penumbra.create_tween().tween_property(_penumbra, "color:a", 0.4, 0.4)
			var de := float(_info().get("fall_from_y", -30.0))
			var para: float = l.base.y
			if _tween_queda != null and _tween_queda.is_valid():
				_tween_queda.kill()
			_tween_queda = t.create_tween()
			var dur := maxf(_marco_t("land", 1.0) - _pt, 0.2)
			_tween_queda.tween_method(func(y: float) -> void: _colocar(Vector2(l.base.x, y)), de, para, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"land":
			if _tween_queda != null and _tween_queda.is_valid():
				_tween_queda.kill()
			l.spr.visible = true
			l.sombra.visible = true
			_colocar(l.base)
			_quadro("land", 0)
			t.sfx.cib("land")
			t._tremer(2, 0.2)
			_poeira(l.base + Vector2(-26, 0))
			_poeira(l.base + Vector2(10, 0))
			if _penumbra != null:
				var tw2: Tween = _penumbra.create_tween()
				tw2.tween_property(_penumbra, "color:a", 0.0, 0.5)
		"pose":
			var spr: AnimSprite = l.spr
			spr.definir(t._nome(1, "land"))
			spr.tocar([1, 2], float(UiTema.sprite(spr.nome_sprite).get("fps", 8.0)), false)
		"arm_lock":
			_travar_vinheta(true)
			_tap_s["arm"] = _pt
		"elbow_tap":
			_quadro("jam_hold", 1)
			t.sfx.cib("slap")
			_faisca(_cotovelo("stand"), 3)
			_tap_s["tap"] = _pt
			if str(m.get("judge_line", "")) != "":
				_linha_do_juiz(str(m.judge_line))
		"unlock":
			_vinheta_destravar()
		"name":
			_letreiro_do_nome()


func _marco_t(passo_: String, padrao: float) -> float:
	for m in _marcos:
		if str(m.step) == passo_:
			return float(m.t)
	return padrao


## Entre os marcos: depois do jam_start (0,2 s) a mão de gente espera no quadro 0; o tapa dura 0,1 s e volta ao 0.
func _acompanhar() -> void:
	if fase != "jam":
		return
	if _tap_s.has("tap") and _pt >= float(_tap_s["tap"]) + TAPA_S:
		_tap_s.erase("tap")
		_quadro("jam_hold", 0)
	elif _tap_s.has("arm") and _pt >= float(_tap_s["arm"]) + float(tela.get("jam_start_s", 0.2)):
		_tap_s.erase("arm")
		_quadro("jam_hold", 0)


## A vinheta curta: ele já entra com a prensa travada, dá 2 tapas (0,3 e 0,7 s), destrava em 0,9 e o nome sai em 0,5.
func _curta() -> void:
	var taps: Array = _info().get("taps", [0.3, 0.7])
	for i in taps.size():
		var k := "tap%d" % i
		if _pt >= float(taps[i]) and not _tap_s.has(k):
			_tap_s[k] = true
			_quadro("jam_hold", 1)
			t.sfx.cib("slap")
			_faisca(_cotovelo("stand"), 3)
		elif _pt >= float(taps[i]) + TAPA_S and not _tap_s.has(k + "b"):
			_tap_s[k + "b"] = true
			_quadro("jam_hold", 0)
	if _pt >= 0.9 and not _tap_s.has("solta"):
		_tap_s["solta"] = true
		_vinheta_destravar()
	if _pt >= 0.5 and not _tap_s.has("nome"):
		_tap_s["nome"] = true
		_letreiro_do_nome()


func _vinheta_destravar() -> void:
	fase = "livre"
	_jam_t = -1.0
	_luz_verde()
	t.sfx.cib("plim")
	_vapor(_cotovelo("stand"))
	_tocar_folha("jam_release", false, func() -> void:
		if t._pre == "urso" or str(_l1().estado) != "ko":
			t._repouso(1))


## E4: o comentário da juíza sobe do papel da mesa dela (2 linhas, sem caixa grande, 0,9 s).
func _linha_do_juiz(chave: String) -> void:
	var texto := chave.to_upper()  # o dado já traz o texto resolvido (a fight_data lê o id)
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
	tw.tween_interval(0.6)
	tw.tween_property(grupo, "modulate:a", 0.0, 0.15)
	tw.tween_callback(grupo.queue_free)


## E5: o letreiro do nome, 2 linhas (1ª vez: O INSCRITO Nº 13 / PROFISSÃO: PRENSISTA; depois A PRENSA / O BRAÇO É DA USINA), mais uma batida de tambor.
func _letreiro_do_nome() -> void:
	var linhas := str(t.luta.get("intro_line", "")).to_upper().split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	t.sfx.cib("drum")
	t._tremer(1, 0.15)


## O estado final da entrada (e o da entrada curta): em guarda no pivô de luta, a luz apagada, a penumbra fora.
func _posicionar_final() -> void:
	var l := _l1()
	if _tween_queda != null and _tween_queda.is_valid():
		_tween_queda.kill()
	for no in [_penumbra, _linha, _linha_juiz]:
		if is_instance_valid(no):
			no.queue_free()
	_penumbra = null
	_linha = null
	_linha_juiz = null
	_luz_off()
	fase = "livre"
	_jam_t = -1.0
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


## Ele vence (derrota do jogador): a prensa no alto, o grito e o vapor (a pose de vitória); a luz já está apagada. Sério: nenhum texto, nenhum ruído novo.
func volta_ao_banco() -> void:
	fase = "livre"
	preso = false
	_luz_off()
	t._estado(1, "victory")
