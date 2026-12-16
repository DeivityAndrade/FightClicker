class_name LutaPano
extends RefCounted
## Fase 10c2: O LENÇOL na luta (só visual). A 2ª arte do Gato Preto (plano B, tipo `sheet`): a cada 3 golpes que o jogador leva o pano escuro sai do
## ombro de trás dele, voa e cobre o adversário; debaixo do pano ele não ataca nem esquiva e o jogador bate livre; o pano sai e volta ao ombro.
## O motor já decidiu tudo (`luta.sheet`: `covers`, `full_no_time`, `ko_under_cover`, `ko_out_s`; eventos com `sheet` e `covered`); aqui só se desenha,
## com os tempos do storyboard (docs/fases/fase10c2-storyboard.md): voo 0,10 s, cobre em 0,10 s, 5 qps mexendo, afunda 0,10 s por soco, sai em 0,20 s.
## Não é cena: o relógio da luta não para e nenhum evento muda de instante. Nada aqui sorteia ou calcula resultado.
##
## Regras da tela (P1-P6 do storyboard): o sprite e a sombra dele ficam escondidos de "cobre" até "sai" (nada de fora por erro); um aviso de texto por vez
## (DEBAIXO DO PANO!, ≥ 1,2 s depois do anterior); o K.O. e o gongo nunca acontecem com o pano em cena (ele sai em `ko_out_s` antes); o cenário e a
## câmera não mexem.

const Z_PANO := 317  # atrás do jogador (318) e acima do adversário escondido; o golpe do jogador (320) passa por cima
const Z_SOMBRA := 6
const Z_VOO := 325  # acima dos lutadores e abaixo das cordas da frente (330)
const OMBRO := Vector2(-14, -62)  # o ombro de trás do jogador (virado para a direita), relativo ao pivô dele
const AVISO_VIDA := 0.7  # sobe 8 px e some em 0,7 s (como os outros avisos)
const AVISO_INTERVALO := 1.2  # segundos de folga entre o fim de um aviso e o começo do próximo (régua do storyboard §4)
const PIP_PASSO := 9.0

var t  # a TelaLuta
var d: Dictionary = {}  # luta.sheet
var vista: Dictionary = {}  # luta.sheet.view (os tempos da tela)
var tam := "m"

var _icone: TextureRect
var _pips: Array = []
var _acesos := 0
var _pisca: Tween
var _pano: AnimSprite
var _sombra: AnimSprite
var _voo: AnimSprite
var _em_cena := false  # o adversário está escondido debaixo do pano (nesta janela os socos afundam o pano)
var _afunda_id := 0
var _mascara_pendente := false  # o momento da borracha que caiu debaixo do pano espera o 1º quique à vista (storyboard §3)
var _aviso: Control
var _escondido := false
var _urso_alto := false  # 10d1: o pano caiu sobre o urso EM PÉ (sheet_cover_urso_alto); no quadro seguinte a silhueta afunda para a de 4 (_baixo)


func _init(tela) -> void:
	t = tela
	d = tela.luta.get("sheet", {}) if tela.luta.get("sheet", {}) is Dictionary else {}
	vista = d.get("view", {}) if d.get("view", {}) is Dictionary else {}


func _info() -> Dictionary:
	return UiTema.manifest().get("by_data_id", {}).get("sheet_hud", {})


## O nome da folha do pano: P/M/G pela altura dele; no urso, alto (em pé) ou baixo (de 4).
func _nome_do_pano() -> String:
	var info := _info()
	if tam == "u":
		var u: Dictionary = info.get("cover_urso", {})
		return str(u.get("alto" if _urso_alto else "baixo", "sheet_cover_urso_baixo"))
	return str(info.get("cover", {}).get(tam, "sheet_cover_" + tam))


func _chave_medida() -> String:
	return ("alto" if _urso_alto else "baixo") if tam == "u" else tam


func em_cena() -> bool:
	return _em_cena


## O soco que cai com o pano em cena (afunda o pano; o número sai ao lado; o som é abafado).
func coberto() -> bool:
	return _em_cena


# ---------------------------------------------------------------------------------------------- montagem

## A altura do adversário em guarda (do pivô ao topo do 1º quadro do idle): escolhe o tamanho P, M ou G (`size_by_height`).
func _altura_do_adversario() -> float:
	return altura_do_sprite(t._nome(1, "idle"))


## Altura de um sprite parado: do pivô até a 1ª linha com pixel (1º quadro). 96 se o sprite não existe ou não dá para ler.
static func altura_do_sprite(nome: String) -> float:
	var s := UiTema.sprite(nome)
	var tex: Texture2D = UiTema.textura(nome)
	if s.is_empty() or tex == null:
		return 96.0
	var img := tex.get_image()
	if img == null or img.is_empty():
		return 96.0
	var fq: Array = s.get("frame_size", [112, 104])
	var fw := mini(int(fq[0]), img.get_width())
	var fh := mini(int(fq[1]), img.get_height())
	var piv: Array = s.get("pivot", [56, 98])
	for y in fh:
		for x in fw:
			if img.get_pixel(x, y).a > 0.1:
				return float(piv[1]) - float(y)
	return 96.0


func _escolher_tamanho() -> String:
	if t._ur is LutaUrso:
		return "u"  # 10d1: o urso tem pano próprio (alto em pé, baixo de 4); o P/M/G não serve
	var lim: Array = vista.get("size_by_height", [78, 96, 124])
	var forcado := str(t._opp_pass.get("sheet_size", ""))  # gancho de dados: um adversário pode forçar o tamanho
	if forcado in ["p", "m", "g"]:
		return forcado
	var h := _altura_do_adversario()
	if h <= float(lim[0]):
		return "p"
	if h <= float(lim[1]):
		return "m"
	return "g"


## As camadas do mundo (o pano, a sombra dele e o pano voando); tudo escondido até o 1º pano.
func montar() -> void:
	var info := _info()
	tam = _escolher_tamanho()
	var nome := _nome_do_pano()
	var base: Vector2 = t._l[1].base
	_sombra = t._anim(nome, base, Z_SOMBRA + 1)
	_sombra.parar(5)
	_sombra.visible = false
	_pano = t._anim(nome, base, Z_PANO)
	_pano.parar(0)
	_pano.visible = false
	_voo = t._anim(str(info.get("fly", "sheet_fly")), Vector2.ZERO, Z_VOO)
	_voo.parar(0)
	_voo.visible = false
	_acesos = 0
	_pips.clear()
	_em_cena = false
	_escondido = false
	_mascara_pendente = false


## O HUD: o ícone 9x9 do pano e os 3 pontinhos ao lado da SUA vida (a ponta de baixo da barra, x 282), como o Embalo do Boxe.
func montar_hud(hud: Control, y_tatica: float) -> void:
	var info := _info()
	var n := int(d.get("pips", info.get("count", 3)))
	var passo := float(info.get("step_px", PIP_PASSO))
	var x0 := 282.0 - (passo * float(n) - 2.0)
	_icone = UiTema.textura_rect(hud, str(info.get("icon_9", "passive_sheet_9")), x0 - 12.0, y_tatica - 1.0)
	_icone.name = "IconePano"
	for i in n:
		var p := CartaoPassiva.pip_pano(hud, x0 + passo * float(i), y_tatica + 1.0, 0)
		p.name = "PipPano%d" % i
		_pips.append(p)


# ---------------------------------------------------------------------------------------------- os pontinhos

func _quadro_todos(q: int) -> void:
	for p in _pips:
		if is_instance_valid(p):
			CartaoPassiva.definir_pip_pano(p, q)


## Acende até `n` (o que acabou de acender dá 1 quadro de clarão); `n` menor apaga. Sem animação de cheio: quem chama decide.
func _definir_pips(n: int, clarao: bool = false) -> void:
	n = clampi(n, 0, _pips.size())
	var subiu := n > _acesos
	_acesos = n
	for i in _pips.size():
		var p: Control = _pips[i]
		if i < n:
			if clarao and subiu and i == n - 1:
				CartaoPassiva.definir_pip_pano(p, 2)
				var tw: Tween = t.create_tween()
				tw.tween_interval(0.1)
				tw.tween_callback(func() -> void:
					if is_instance_valid(p) and _acesos > i and _pisca == null:
						CartaoPassiva.definir_pip_pano(p, 1))
			else:
				CartaoPassiva.definir_pip_pano(p, 1)
		else:
			CartaoPassiva.definir_pip_pano(p, 0)


func _parar_pisca() -> void:
	if _pisca != null and _pisca.is_valid():
		_pisca.kill()
	_pisca = null


## Os 3 cheios alternam o quadro 1 e o 3: rápido enquanto o pano voa (L1), a 2 qps quando o pano espera o round ou não vai mais cair.
func _piscar(fps: float) -> void:
	_parar_pisca()
	var meio := 0.5 / maxf(fps, 0.5)
	_pisca = t.create_tween().set_loops()
	_pisca.tween_callback(func() -> void: _quadro_todos(3))
	_pisca.tween_interval(meio)
	_pisca.tween_callback(func() -> void: _quadro_todos(1))
	_pisca.tween_interval(meio)


## Um golpe DELE chegou (chamado por `_acertou` no instante do evento): os pontinhos vão para o `sheet` do evento. Cheio = pisca.
func evento(e: Dictionary) -> void:
	if _pips.is_empty() or int(e.get("who", 0)) != 1:
		return
	var n := int(e.get("sheet", 0))
	var cheio := n >= _pips.size()
	if n == _acesos and not (cheio and _pisca == null):
		return
	_definir_pips(n, not cheio)
	if not cheio:
		_parar_pisca()
		return
	var espera := false
	var tem_pano := false
	for c in d.get("covers", []):
		if absf(float(c.hit_t) - float(e.get("t", -1.0))) < 1.0e-6:
			tem_pano = true
			espera = bool(c.waited)
	var lento := espera or not tem_pano  # esperando o round (ou sem tempo para cair): 2 qps; senão o piscar rápido do L1
	_piscar(float(vista.get("full_blink_fps", 2.0)) if lento else 8.0)


# ---------------------------------------------------------------------------------------------- agenda

func agendar() -> void:
	var covers: Array = d.get("covers", [])
	if covers.is_empty() or _pano == null:
		return
	var res: Dictionary = t.luta.result
	var voo_s := float(vista.get("fly_s", 0.1))
	var cai_s := float(vista.get("cover_s", 0.1))
	var saida_s := float(vista.get("out_s", 0.2))
	var ko_s := maxf(float(d.get("ko_out_s", 0.15)), 0.05)
	var gota := float(vista.get("pip_drain_s", 0.4))
	for i in covers.size():
		var c: Dictionary = covers[i]
		var tc := float(c.cover_t)
		var te := float(c.end_t)
		var ko_aqui: bool = bool(d.get("ko_under_cover", false)) and i == covers.size() - 1
		var sai := te
		var dur := saida_s
		if ko_aqui:  # o K.O. nunca acontece debaixo do pano: ele sai em `ko_out_s` antes do golpe que decide (e antes do golpe final da noite)
			sai = float(res.get("t_ko", te)) - ko_s
			dur = ko_s
			if t._lc != null:
				sai = minf(sai, t._lc.inicio_do_golpe_final() - ko_s)
		elif bool(c.cut):  # o gongo: o pano sai em `ko_out_s`, antes do letreiro
			sai = te - ko_s
			dur = ko_s
		var t_voo := tc - voo_s - cai_s
		var t_cai := tc - cai_s
		var t_cobre := tc - cai_s * 0.5
		if sai <= t_cobre + 0.1:  # sem tempo para o pano aparecer (K.O. logo depois de cobrir): só os pontinhos se apagam
			t._cue(tc, func() -> void:
				_parar_pisca()
				_definir_pips(0))
			continue
		t._cue(t_voo, func() -> void: _voar_ida(voo_s))
		t._cue(t_cai, func() -> void: _cai())
		t._cue(t_cobre, func() -> void: _cobre())
		t._cue(tc, func() -> void: _coberto_agora())
		for k in range(1, int(_pips.size()) + 1):
			var t_k := tc + gota * float(k)
			if t_k < sai - 1.0e-6:
				var resta: int = _pips.size() - k
				t._cue(t_k, func() -> void: _definir_pips(mini(resta, _acesos)))
		t._cue(sai, func() -> void: _sair(dur))
		t._cue(sai + dur * 0.5, func() -> void: _voltar(dur * 0.5))
		t._cue(sai + dur, func() -> void: _fim_da_saida())


func _ombro() -> Vector2:
	return (t._l[0].base as Vector2) + OMBRO


func _topo() -> float:
	return float(_info().get("cover_top", {}).get(_chave_medida(), 95))


func _alto_da_cabeca() -> Vector2:
	var b: Vector2 = t._l[1].base
	return Vector2(b.x, b.y - _topo() - 16.0)


## L2: o pano dobrado sai do ombro de trás dele e cruza o ringue em arco alto (4 quadros em 0,10 s).
func _voar_ida(seg: float) -> void:
	if str(t._l[1].estado) == "idle":
		t._repouso(1)  # corta o resto do golpe dele: volta à guarda no pivô (o pano cai ali)
	_voo.flip_h = false
	_voo.visible = true
	var de := _ombro()
	var para := _alto_da_cabeca()
	_voo.position = Vector2(roundf(de.x), roundf(de.y))
	_voo.tocar([0, 1, 2, 3], 4.0 / maxf(seg, 0.04), false)
	t.sfx.pano(false)
	var tw: Tween = t.create_tween()
	tw.tween_method(_mover_voo.bind(de, para, 26.0), 0.0, 1.0, seg)


## L3: o pano abre para baixo (o sprite dele ainda aparece por baixo); a sombra própria do pano entra no chão.
func _cai() -> void:
	_voo.visible = false
	if t._ur is LutaUrso:
		_urso_alto = t._ur.fase == "stand"  # em pé no aviso: o pano cai sobre a silhueta alta; de 4: sobre a larga
		_pano.definir(_nome_do_pano())
		_sombra.definir(_nome_do_pano())
		_sombra.parar(5)
	_sombra.visible = true
	_pano.visible = true
	_pano.parar(0)


## No quadro seguinte o pano chegou ao chão: o sprite e a sombra dele somem (só a silhueta coberta) e ele se debate (2 quadros a 5 qps).
func _cobre() -> void:
	var l: Dictionary = t._l[1]
	if str(l.estado) == "ko":
		return
	(l.spr as AnimSprite).visible = false
	(l.sombra as Sprite2D).visible = false
	_escondido = true
	_em_cena = true
	_avisar_chefe(true)
	if t._ur is LutaUrso and _urso_alto:
		_pano.parar(1)  # 0,1 s com o pano alto (mexe_a) e a silhueta afunda para a de 4: a patada morreu debaixo do pano
		t._ur.fase = "de4"
		t._apos(0.1, _virar_baixo)
		return
	_pano.tocar([1, 2], float(vista.get("wiggle_fps", 5)), true)


## O pano alto vira o baixo (a silhueta de 4, larga): 1 vez por cobertura, no quadro seguinte.
func _virar_baixo() -> void:
	if not _urso_alto or not is_instance_valid(_pano):
		return
	_urso_alto = false
	_pano.definir(_nome_do_pano())
	_sombra.definir(_nome_do_pano())
	_sombra.parar(5)
	if _em_cena:
		_pano.tocar([1, 2], float(vista.get("wiggle_fps", 5)), true)


## Coberto de verdade (o motor diz): os 3 pontinhos cheios (sem piscar) e o aviso.
func _coberto_agora() -> void:
	_parar_pisca()
	_definir_pips(_pips.size())
	_mostrar_aviso()


## C3: o soco do jogador afunda o pano 1 quadro (0,10 s) e volta ao mexe da vez.
func afundar() -> void:
	if not _em_cena:
		return
	_afunda_id += 1
	var meu := _afunda_id
	if _urso_alto:
		_virar_baixo()
	_pano.parar(3)
	t._apos(float(vista.get("sink_s", 0.1)), func() -> void:
		if meu == _afunda_id and _em_cena and is_instance_valid(_pano):
			_pano.tocar([1, 2], float(vista.get("wiggle_fps", 5)), true))


## S1: o pano levanta pela barra e ele reaparece no quadro de dano; os pontinhos que sobraram se apagam juntos.
func _sair(_dur: float) -> void:
	_em_cena = false
	_afunda_id += 1
	_parar_pisca()
	_definir_pips(0)
	_pano.parar(4)
	revelar()
	if str(t._l[1].estado) != "ko":
		t._tocar(1, "hit")
	t.sfx.pano(true)


## S2: o pano voa de volta e some atrás do ombro dele (1 quadro dobrado, espelhado).
func _voltar(seg: float) -> void:
	_pano.visible = false
	_sombra.visible = false
	var de := _alto_da_cabeca()
	var para := _ombro()
	_voo.flip_h = true
	_voo.visible = true
	_voo.position = Vector2(roundf(de.x), roundf(de.y))
	_voo.tocar([1, 0], 2.0 / maxf(seg, 0.04), false)
	var tw: Tween = t.create_tween()
	tw.tween_method(_mover_voo.bind(de, para, 18.0), 0.0, 1.0, seg)


## O pano voando: reta de `de` a `para` com uma barriga para cima (`alto` px no meio), pixel inteiro a cada quadro.
func _mover_voo(k: float, de: Vector2, para: Vector2, alto: float) -> void:
	if not is_instance_valid(_voo):
		return
	var p := de.lerp(para, k)
	p.y -= alto * sin(PI * k)
	_voo.position = Vector2(roundf(p.x), roundf(p.y))


func _fim_da_saida() -> void:
	_voo.visible = false
	_voo.flip_h = false


## 10e2 (R1): o chefe com sinal por cima do pano (o Vigia, o dono) ouve quando o pano cobre e quando sai.
func _avisar_chefe(coberto: bool) -> void:
	if t._ur != null and t._ur.has_method("ao_pano"):
		t._ur.ao_pano(coberto)


## Mostra o adversário de novo (o sprite e a sombra). Também é a rede de segurança: a queda do K.O. e o gongo chamam isto.
func revelar() -> void:
	if not _escondido:
		return
	_escondido = false
	_avisar_chefe(false)
	var l: Dictionary = t._l[1]
	(l.spr as AnimSprite).visible = true
	(l.sombra as Sprite2D).visible = true


# ---------------------------------------------------------------------------------------------- aviso DEBAIXO DO PANO!

## Um aviso de texto por vez, ≥ 1,2 s depois do anterior (a régua do storyboard §4). Barrado: o pano cobre sem texto (o pano é a leitura).
func _mostrar_aviso() -> void:
	if t._banner.visible:  # o letreiro do round ("2º ROUND") tem a vez: o aviso espera ele sair (só se ainda está coberto)
		if _em_cena:
			t._apos(0.15, _mostrar_aviso)
		return
	if t._clock - float(t._aviso_t) < AVISO_VIDA + AVISO_INTERVALO:
		return
	if t._ur != null and not t._ur.aviso_menor_livre():
		return  # 10d1: o aviso menor só sai se o próximo EM PÉ! ainda couber (o pano cobre sem texto: o pano é a leitura)
	var info := _info()
	var texto := UiTema.txt("fight_pano_banner", "DEBAIXO DO PANO!").to_upper()
	var icone := str(info.get("icon", "passive_sheet"))
	var tem_icone := not UiTema.sprite(icone).is_empty()
	var w := roundf(UiTema.largura_visivel(texto)) + 12.0
	if int(w) % 2 != 0:
		w += 1.0
	var grupo := w + (18.0 if tem_icone else 0.0)
	var base: Vector2 = t._l[1].base
	var x := clampf(roundf(base.x - grupo / 2.0), 4.0, 636.0 - grupo)
	var topo := base.y - _topo()
	var y := maxf(roundf(topo - 20.0), 54.0)
	if is_instance_valid(_aviso):
		_aviso.queue_free()
	var a := Control.new()
	a.name = "AvisoPano"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.position = Vector2(x, y)
	a.size = Vector2(grupo, 16)
	a.z_index = TelaLuta.ZSINAL_OPP
	t._mundo.add_child(a)
	_aviso = a
	if tem_icone:
		UiTema.textura_rect(a, icone, 0, 0)
	var placa := UiTema.nine_patch(a, str(info.get("banner", "ui_sheet_banner")), Rect2(grupo - w, 1, w, 13))
	placa.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE  # a costura r3 tem período 3
	placa.set_meta("ui_fundo_escuro", true)
	UiTema.rotulo_centrado(placa, UiTema.area_nove(str(info.get("banner", "ui_sheet_banner")), Vector2(w, 13)), texto, UiTema.WHITE, 1)
	t._aviso_t = t._clock
	a.position.y = y + 8.0
	var tw: Tween = a.create_tween()
	tw.tween_property(a, "position:y", y, AVISO_VIDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(a, "modulate:a", 0.0, AVISO_VIDA * 0.5).set_delay(AVISO_VIDA * 0.5)
	tw.tween_callback(a.queue_free)


# ---------------------------------------------------------------------------------------------- o que a luta pede

## O número de dano de um soco coberto sai AO LADO do pano (à direita, na área livre), não por cima dele.
func origem_do_numero(contato: Vector2) -> Vector2:
	var metade := float(_info().get("cover_half", {}).get(_chave_medida(), {"p": 38, "m": 46, "g": 58, "u": 79}.get(tam, 46)))
	var b: Vector2 = t._l[1].base
	return Vector2(roundf(b.x + metade + 12.0), contato.y - 6.0)


## BOING! e o momento da máscara (Visitante) mudos debaixo do pano: o aviso já é o do pano; o momento da borracha fica para o 1º quique à vista.
func filtrar_quique(e: Dictionary) -> Dictionary:
	if _em_cena:
		var c := e.duplicate()
		if bool(e.get("mask_slip", false)):
			_mascara_pendente = true
		c["mask_slip"] = false
		c["sign"] = ""
		c["sign_text"] = ""
		return c
	if _mascara_pendente and bool(e.get("bounce", false)) and not bool(e.get("ko", false)):
		var c2 := e.duplicate()
		c2["mask_slip"] = true
		_mascara_pendente = false
		return c2
	return e
