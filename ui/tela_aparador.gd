class_name TelaAparador
extends TelaTreino
## Polimento 2d: tela do Aparador (Muay Thai). Plano fechado: o lutador (esquerda) e o seu Osmar (direita) desenhados em escala 3, o Osmar
## levantando UM aparador por vez em 4 alturas. O jogador clica no aparador levantado antes que ele baixe: a tela mede onde caiu o clique
## (centro do alvo = manifest `minigame_layout.pads.targets.<id>.center`, raio = `pads.targets[].radius_px`) e manda `bater(id)` (dentro)
## ou `bater("")` (fora). Só lê `AparadorLogica.estado()` / `pegar_eventos()`; nenhuma regra mora aqui.
## Ordem de desenho: fundo, Osmar, lutador por cima, anel; o HUD fica em 1x por cima de tudo e não treme.
## O golpe sai na hora; no quadro de contato (`hit_frame`) o Osmar troca para a folha de impacto e saem o "+N", a tremida e o som.
## Um clique novo corta o golpe em andamento (o contato que ainda faltava acontece na hora).

const ESCALA := 3.0
const ESTICAR_ANEL := 0.6  # o anel começa em 1,6x o raio do clique e encolhe até o raio
const T_BALAO := 1.3
const FPS_UP := 14.0
## Onde os textos do golpe saem, em relação ao padrão (acima do anel): o meio e a canela vão para o espaço livre entre o lutador e o
## Osmar, nunca em cima da cabeça, do tronco ou do braço dele.
const DESLOC_TEXTO := {"mid": Vector2(-34, 0), "low": Vector2(-38, -60)}
const DESLOC_RASPAO := {"mid": Vector2(-58, -20), "low": Vector2(-45, -47)}

var _osmar: AnimSprite
var _jog: AnimSprite
var _anel: AnelAlvo
var _contador: Control
var _cont_caixa := Rect2()
var _cont_icone: TextureRect
var _cont_rotulo: Label
var _cont_texto := ""
var _ultimo_pontos := -1
var _combo_cartao: Panel
var _combo_rotulo: Label
var _combo_texto := ""
var _combo_tier := 0
var _marcas: Array = []
var _marcas_v := 0
var _marca_flash := 0.0
var _marca_idx := 0
var _balao: BalaoConvite
var _balao_t := 0.0
var _pend: Dictionary = {}  # contato do golpe que ainda não bateu: {ev, ug, t}
var _ult_alvo := ""  # o último aparador que esteve levantado (o "passou" baixa esse)
var _ult_ouro := false
var _dica_pronta := false
var _dica_placa: Panel


func _chave_layout() -> String:
	return "pads"


func _nome_fundo() -> String:
	return "pads_bg"


func _titulo() -> String:
	return ""  # o canto de cima à esquerda é da sequência; o nome do treino aparece no prêmio


func _dica_texto() -> String:
	return UiTema.txt("pads_tip", "")


# ---------------------------------------------------------------- mundo
func _montar_mundo() -> void:
	var L := layout()
	var pf: Array = L.get("osmar_feet", [405, 342])
	var jf: Array = L.get("fighter_feet", [237, 342])
	_osmar = AnimSprite.new()
	_osmar.position = Vector2(float(pf[0]), float(pf[1]))
	_osmar.scale = Vector2(ESCALA, ESCALA)
	_osmar.z_index = 10
	_mundo.add_child(_osmar)
	_jog = AnimSprite.new()
	_jog.position = Vector2(float(jf[0]), float(jf[1]))
	_jog.scale = Vector2(ESCALA, ESCALA)
	_jog.z_index = 20  # o lutador por cima: a luva cobre 1 px da face do aparador no contato
	_mundo.add_child(_jog)
	_anel = AnelAlvo.new()
	_anel.z_index = 30
	_anel.visible = false
	_mundo.add_child(_anel)
	_osmar_guarda()
	_jog_guarda()


## Folha do discípulo (com a luva e o visual dele); sem a folha "_disc" (John), a mesma sem o visual. "" = não existe.
func _folha_jogador(base: String) -> String:
	for nome in [UiTema.com_luva(base), base + GameState.sufixo_luva() + "_disc", base + "_disc", base]:
		if _existe(nome):
			return nome
	return ""


func _seq_todos(nome: String) -> Array:
	var seq: Array = []
	for i in int(UiTema.sprite(nome).get("frames", 1)):
		seq.append(i)
	return seq


func _jog_guarda() -> void:
	var nome := _folha_jogador(str(layout().get("fighter_idle", "fight_player_mt_idle")))
	if nome != "":
		_tocar_loop(_jog, nome, 5.0)
		UiTema.aplicar_visual_disc(_jog)


func _osmar_guarda() -> void:
	var nome := str(layout().get("osmar_guard", "pads_osmar_guard"))
	if _existe(nome):
		_tocar_loop(_osmar, nome, 4.0)


func _osmar_tocar(nome: String, seq: Array, fps: float, em_loop: bool, ao_fim: Callable = Callable()) -> void:
	if not _existe(nome):
		if ao_fim.is_valid():
			ao_fim.call()
		return
	_osmar.definir(nome)
	_osmar.tocar(seq, fps, em_loop, ao_fim)


func _nome_up(id: String, ouro: bool) -> String:
	return "pads_osmar_up_%s%s" % [id, "_gold" if ouro else ""]


## O Osmar levanta o aparador: 2 quadros subindo, depois parado em loop (quadros 2-3).
func _osmar_subir(id: String, ouro: bool) -> void:
	var nome := _nome_up(id, ouro)
	var fps := float(UiTema.sprite(nome).get("fps", FPS_UP))
	_osmar_tocar(nome, [0, 1], fps, false, func() -> void:
		_osmar.tocar([2, 3], fps, true))


## Baixa o aparador (a folha de subida ao contrário) e volta à guarda.
func _osmar_baixar(id: String, ouro: bool) -> void:
	var nome := _nome_up(id, ouro)
	_osmar_tocar(nome, [2, 1, 0], float(UiTema.sprite(nome).get("fps", FPS_UP)), false, _osmar_guarda)


# ---------------------------------------------------------------- HUD
func _montar_hud() -> void:
	var L := layout()
	_centro.position.y = 32.0  # PREPARAR / VAI! logo abaixo do HUD; a frase vem numa placa embaixo dele (sem encostar no anel do alvo alto, y 92)
	_montar_dica()
	_montar_combo(L)
	_montar_canelas(L)
	_cont_caixa = retangulo(L.get("counter_box", [264, 6, 112, 20]))
	UiTema.painel(_hud, "c_cartao", Rect2(_cont_caixa.position, _cont_caixa.size + Vector2(0, 2)))  # +2: a sombra do cartão
	_contador = Control.new()
	_contador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_contador, "center_h")
	_hud.add_child(_contador)
	_cont_icone = UiTema.textura_rect(_contador, "icon_aparador_16", 0, 0)
	_cont_rotulo = UiTema.rotulo(_contador, "", UiTema.INK, 20, 0)
	_reposicionar_contador("0")


## A frase da contagem sai do pé da tela e vai para o centro, numa placa igual às do HUD, com a fonte em escala 2.
func _montar_dica() -> void:
	var texto := _dica.text
	_dica.queue_free()
	var larg := UiTema.largura_visivel(texto) * 2.0 + 16.0
	if int(larg) % 2 != 0:
		larg += 1.0
	var caixa := Rect2(roundf((TELA.x - larg) / 2.0), 58.0, larg, 22.0)
	_dica_placa = UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	UiTema.alinhar(_dica_placa, "center_h")
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	_dica = UiTema.rotulo_centrado(_dica_placa, area, texto, UiTema.INK, 2, false, "center_h")


## Cartão da sequência, em cima à esquerda: o texto e a cor mudam nas faixas 5 e 10.
func _montar_combo(L: Dictionary) -> void:
	var cb := retangulo(L.get("combo_box", [8, 6, 104, 20]))
	_combo_cartao = UiTema.painel(_hud, "c_cartao", Rect2(cb.position, cb.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", cb.size + Vector2(0, 2))
	_combo_rotulo = UiTema.rotulo_centrado(_combo_cartao, area, "", UiTema.INK, 1, false, "center_h")


## As 3 marcas da canela (○○○, as mesmas do selo CANELA da sala) num cartão pequeno ao lado da sequência.
func _montar_canelas(L: Dictionary) -> void:
	var sm: Array = L.get("shin_marks", [120, 10])
	var passo := 14.0
	var n := 3
	var total := 11.0 * float(n) + (passo - 11.0) * float(n - 1)  # 11 de marca + folga
	var cw := total + 12.0
	if int(cw) % 2 != 0:
		cw += 1.0
	var caixa := Rect2(float(sm[0]) - 6.0, 6.0, cw, 20.0)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	var faixa := Control.new()
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.size = Vector2(total, 11)
	faixa.position = Vector2(roundf((caixa.size.x - total) / 2.0), UiTema.y_imagem(area, 11.0))
	UiTema.alinhar(faixa, "center_h")
	cartao.add_child(faixa)
	for i in n:
		_marcas.append(CartaoPassiva.marca_perna(faixa, passo * float(i), 0.0, 0))


## O grupo (ícone + texto) cresce com o número: largura par, centro igual ao do cartão, recalculado a cada texto novo.
func _reposicionar_contador(texto: String) -> void:
	var gw := 20.0 + UiTema.largura_visivel(texto)
	if int(gw) % 2 != 0:
		gw += 1.0
	var area := UiTema.area_nove("c_cartao", _cont_caixa.size + Vector2(0, 2))
	_contador.size = Vector2(gw, 16)
	_contador.position = Vector2(_cont_caixa.position.x + roundf(_cont_caixa.size.x / 2.0 - gw / 2.0),
		_cont_caixa.position.y + area.position.y + roundf((area.size.y - 16.0) / 2.0))
	_cont_icone.position = Vector2.ZERO
	_cont_rotulo.position = Vector2(20, UiTema.y_texto(Rect2(0, 0, gw, 16)))


# ---------------------------------------------------------------- dados do layout
func _alvo_info(id: String) -> Dictionary:
	var t = layout().get("targets", {}).get(id, {})
	return t if t is Dictionary else {}


func _centro_alvo(id: String) -> Vector2:
	var c: Array = _alvo_info(id).get("center", [320, 200])
	return Vector2(float(c[0]), float(c[1]))


## Raio do clique: o do `pads.targets[]` do data (via info do IR ou o próprio bloco); o do manifest é o mesmo.
func _raio(id: String) -> float:
	var lista: Array = info.get("targets", [])
	if lista.is_empty() and GameState.minigames.has("pads"):
		lista = GameState.minigames.pads.get("targets", [])
	for t in lista:
		if str(t.get("id", "")) == id:
			return float(t.get("radius_px", 20))
	return float(_alvo_info(id).get("click_radius_px", 20))


# ---------------------------------------------------------------- quadro a quadro
func _atualizar(e: Dictionary, delta: float) -> void:
	if e.is_empty():
		return
	var fase := str(e.fase)
	# Contador de pontos.
	var pontos := int(e.pontos)
	var texto := UiTema.txt("pads_count", "{n} DE {meta}", {"n": pontos, "meta": int(e.meta)})
	if texto != _cont_texto:
		_cont_texto = texto
		_cont_rotulo.text = texto
		_reposicionar_contador(texto)
		if _ultimo_pontos >= 0 and pontos > _ultimo_pontos:
			_cont_rotulo.modulate = Color(1.8, 1.8, 1.8)
			_cont_rotulo.create_tween().tween_property(_cont_rotulo, "modulate", Color.WHITE, 0.3)
		_ultimo_pontos = pontos
	_atualizar_combo(e)
	_atualizar_marcas(e, delta)
	# A frase fica na contagem e até o 1º aparador acabar (acerto, raspão ou passou); depois some.
	if int(e.acertos) + int(e.foras) + int(e.perdidos) > 0 or fase == "fim":
		_dica_pronta = true
	_dica.visible = not _dica_pronta
	_dica_placa.visible = not _dica_pronta
	# Alvo levantado: anel que encolhe.
	var alvo := str(e.alvo)
	if alvo != "":
		_ult_alvo = alvo
		_ult_ouro = bool(e.ouro)
		_anel.ler(_centro_alvo(alvo), _raio(alvo), float(e.alvo_frac), bool(e.ouro), bool(e.aula), delta)
	else:
		_anel.visible = false
	# Contato do golpe.
	if not _pend.is_empty():
		_pend.t = float(_pend.t) - delta
		if float(_pend.t) <= 0.0:
			_contato()
	UiTema.aplicar_visual_disc(_jog)
	if _balao != null:
		_balao_t -= delta
		if _balao_t <= 0.0:
			_balao.queue_free()
			_balao = null


func _atualizar_combo(e: Dictionary) -> void:
	var combo := int(e.combo)
	var tier := int(e.tier)
	var chave := "pads_combo" if tier == 0 else ("pads_combo_5" if tier == 1 else "pads_combo_10")
	var texto := UiTema.txt(chave, "SEQUÊNCIA {n}", {"n": combo})
	if texto == _combo_texto:
		return
	_combo_texto = texto
	_combo_rotulo.text = texto
	var cor := [UiTema.INK, UiTema.BR1, UiTema.R1][clampi(tier, 0, 2)] as Color
	UiTema.pintar(_combo_rotulo, cor)
	if tier > _combo_tier:  # entrou numa faixa nova: o selo bate
		_combo_rotulo.modulate = Color(2.0, 2.0, 2.0)
		_combo_rotulo.create_tween().tween_property(_combo_rotulo, "modulate", Color.WHITE, 0.4)
		sfx.selo()
	_combo_tier = tier


func _atualizar_marcas(e: Dictionary, delta: float) -> void:
	var n := int(e.marcas)
	if n > _marcas_v:
		_marca_flash = 0.2
		_marca_idx = n - 1
	_marcas_v = n
	_marca_flash = maxf(_marca_flash - delta, 0.0)
	for i in _marcas.size():
		var est := 1 if i < n else 0
		if i == _marca_idx and _marca_flash > 0.0 and i < n:
			est = 2
		CartaoPassiva.definir_marca_perna(_marcas[i], est)


# ---------------------------------------------------------------- entradas
## Onde caiu o clique decide tudo: dentro do raio do aparador levantado = acerto; qualquer outro lugar = de raspão.
func _ao_clique_mundo(p: Vector2) -> void:
	if jogo == null or janela != null:
		return
	var e: Dictionary = jogo.estado()
	var alvo := str(e.get("alvo", ""))
	var id := ""
	if alvo != "" and p.distance_to(_centro_alvo(alvo)) <= _raio(alvo):
		id = alvo
	jogo.bater(id)


# ---------------------------------------------------------------- eventos (juice)
func _evento(ev: String, e: Dictionary) -> void:
	match ev:
		"sobe":
			_ao_sobe(e)
		"acerto", "ouro", "rodado":
			_ao_acerto(ev, e)
		"fora":
			_ao_fora(e)
		"passou":
			_ao_passou()
		"fim":
			_flush_contato()
			_osmar_guarda()
			_jog_guarda()
			if not bool(jogo.saiu):
				sfx.sino_fim()


func _ao_sobe(e: Dictionary) -> void:
	_flush_contato()
	var alvo := str(e.alvo)
	if alvo == "":
		return
	_osmar_subir(alvo, bool(e.ouro))


func _ao_passou() -> void:
	if _ult_alvo != "":
		_osmar_baixar(_ult_alvo, _ult_ouro)


## O contato que ainda faltava acontece já (um clique novo, um aparador novo ou o fim cortaram o golpe).
func _flush_contato() -> void:
	if not _pend.is_empty():
		_contato()


func _hit_frame_t(nome: String) -> float:
	var s := UiTema.sprite(nome)
	return float(int(s.get("hit_frame", 0))) / maxf(float(s.get("fps", 16.0)), 0.1)


## Toca a folha de golpe do lutador (e volta à guarda no fim); devolve o tempo até o contato (-1 = sem folha).
func _jog_golpe(base: String) -> float:
	var nome := _folha_jogador("fight_player_" + base)
	if nome == "":
		return -1.0
	_jog.definir(nome)
	_jog.tocar(_seq_todos(nome), float(UiTema.sprite(nome).get("fps", 16.0)), false, _jog_guarda)
	UiTema.aplicar_visual_disc(_jog)
	return _hit_frame_t(nome)


func _ao_acerto(ev: String, e: Dictionary) -> void:
	_flush_contato()
	var ug: Dictionary = e.get("ultimo_golpe", {}).duplicate()
	var alvo := str(ug.get("target", ""))
	if alvo == "":
		return
	var base := str(layout().get("fighter_spin", "pads_spin")) if ev == "rodado" else str(_alvo_info(alvo).get("fighter", ""))
	var t := _jog_golpe(base)
	_pend = {"ev": ev, "ug": ug, "t": maxf(t, 0.0)}
	if t <= 0.0:
		_contato()


## O quadro de contato: o Osmar recebe, e saem o "+N", o nome do golpe, a tremida, o clarão e o som.
func _contato() -> void:
	var p := _pend
	_pend = {}
	if p.is_empty():
		return
	var ev := str(p.ev)
	var ug: Dictionary = p.ug
	var alvo := str(ug.target)
	var ouro := bool(ug.gold)
	var rodado := ev == "rodado"
	var pts := int(ug.pts)
	var c := _centro_alvo(alvo)
	var topo := c.y - roundf(_raio(alvo) * (1.0 + ESTICAR_ANEL)) - 4.0
	var d: Vector2 = DESLOC_TEXTO.get(alvo, Vector2.ZERO)
	var cx: float = c.x + d.x
	topo += d.y
	_limpar_textos()  # texto novo apaga o do golpe anterior: nada empilha
	# O Osmar recebe.
	if rodado:
		_osmar_tocar("pads_osmar_spin" + ("_gold" if ouro else ""), _seq_todos("pads_osmar_spin" + ("_gold" if ouro else "")),
			float(UiTema.sprite("pads_osmar_spin").get("fps", 10.0)), false, _osmar_guarda)
	else:
		var nome := str(_alvo_info(alvo).get("osmar_gold_hit" if ouro else "osmar_hit", ""))
		_osmar_tocar(nome, _seq_todos(nome), float(UiTema.sprite(nome).get("fps", 16.0)), false, func() -> void:
			_osmar_baixar(alvo, ouro))
	# "+N" e o rótulo.
	var cor_n := UiTema.Y1 if ouro else UiTema.Y2
	if rodado:
		_flutuar("+%d" % pts, cor_n, Vector2(cx, topo - 22.0), 3, 14.0, 1.0)
		_flutuar(UiTema.txt("pads_spin", "CHUTE RODADO!"), UiTema.Y2, Vector2(320, 36), 3, 0.0, 1.3)
	else:
		_flutuar("+%d" % pts, cor_n, Vector2(cx, topo - 18.0), 2, 12.0, 0.9)
		var rotulo := UiTema.txt("pads_gold_label", "OURO!") if ouro else UiTema.txt("pads_hit_" + alvo, "")
		_flutuar(rotulo, UiTema.Y1 if ouro else UiTema.WHITE, Vector2(cx, topo - 29.0), 1, 12.0, 0.9)
	# Peso do golpe: tremida, clarão e onda crescem com o golpe.
	var forte := str(ug.get("strike", "")) in ["knee", "low_kick"]
	var amp := 4 if rodado else (2 if forte else 1)
	if ouro:
		amp += 1
	_tremer(amp, 0.22 if rodado else 0.14)
	if rodado:
		_piscar(UiTema.Y2, 0.35, 0.3)
	elif ouro:
		_piscar(UiTema.Y1, 0.25, 0.22)
	else:
		_piscar(UiTema.WHITE, 0.07, 0.1)
	_onda(c, UiTema.Y1 if (ouro or rodado) else UiTema.WHITE, 46.0 if (ouro or rodado) else 30.0)
	sfx.golpe_luta(forte or rodado or ouro)
	if ouro:
		sfx.moeda()
	if rodado:
		sfx.selo()
		sfx.publico()
	# Balão do Osmar: "isso!" no ouro (o do rodado vale mais e ocupa o lugar).
	if rodado:
		_falar(GameState.texto_ui("pads_spin_shout", ""), alvo, 26.0)  # mais baixo: o letreiro grande ocupa o alto
	elif ouro:
		_falar(GameState.texto_ui("pads_gold_shout", ""), alvo)


## Apaga os textos que ainda sobem do golpe anterior (os flutuantes ficam em z 900 no mundo).
func _limpar_textos() -> void:
	for n in _mundo.get_children():
		if n is Label and n.z_index == 900:
			n.queue_free()


func _ao_fora(e: Dictionary) -> void:
	_flush_contato()
	var ug: Dictionary = e.get("ultimo_golpe", {})
	var alvo := str(ug.get("target", _ult_alvo))
	if alvo == "":
		return
	var ouro := bool(ug.get("gold", false))
	var info_a := _alvo_info(alvo)
	# O golpe sai de raspão (sem segurar o contato) e o Osmar baixa o aparador balançando a cabeça.
	_jog_golpe(str(info_a.get("fighter_graze", "")))
	var miss := str(info_a.get("osmar_miss", "")) + ("_gold" if ouro else "")
	_osmar_tocar(miss, _seq_todos(miss), float(UiTema.sprite(miss).get("fps", 12.0)), false, _osmar_guarda)
	var lista: Array = GameState.lista_ui("pads_miss")
	var foras := int(e.foras)
	var texto := str(lista[foras % lista.size()]) if not lista.is_empty() else UiTema.txt("pads_miss", "DE RASPÃO")
	var c := _centro_alvo(alvo)
	_limpar_textos()
	var dm: Vector2 = DESLOC_RASPAO.get(alvo, Vector2.ZERO)
	_flutuar(texto.to_upper(), UiTema.G3, Vector2(c.x + dm.x, c.y - roundf(_raio(alvo) * (1.0 + ESTICAR_ANEL)) - 14.0 + dm.y), 1, 8.0, 0.9)
	sfx.bloqueio()
	if foras % 3 == 1:  # raro: o 1º raspão e depois um a cada três
		var falas: Array = GameState.lista_ui("pads_miss_shout")
		if not falas.is_empty():
			_falar(str(falas[(foras / 3) % falas.size()]), alvo)


## Balão do Osmar preso à cabeça dele (a âncora de cabeça da folha de subida do alvo, em escala 3).
func _falar(texto: String, alvo: String, desce: float = 0.0) -> void:
	if texto == "":
		return
	if _balao != null:
		_balao.queue_free()
		_balao = null
	var nome := _nome_up(alvo, false)
	var ha: Array = UiTema.sprite(nome).get("head_anchor", [-5.0, -79.0])
	var pf: Array = layout().get("osmar_feet", [405, 342])
	var cabeca := Vector2(float(pf[0]) + float(ha[0]) * ESCALA - 4.0, float(pf[1]) + float(ha[1]) * ESCALA + desce)
	_balao = BalaoConvite.new()
	add_child(_balao)
	if not _balao.mostrar("coach", texto, cabeca, [], false):
		_balao.queue_free()
		_balao = null
		return
	_balao_t = T_BALAO
	_balao.z_index = 600


## Anel que abre e some no ponto do impacto.
func _onda(c: Vector2, cor: Color, raio_final: float) -> void:
	var o := Onda.new()
	o.position = c
	o.cor = cor
	o.z_index = 40
	_mundo.add_child(o)
	var tw := o.create_tween().set_parallel(true)
	tw.tween_property(o, "raio", raio_final, 0.22).from(6.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(o, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(o.queue_free)


# ---------------------------------------------------------------- peças desenhadas
## Anel claro em volta do aparador levantado: encolhe com `alvo_frac` de 1,6x o raio do clique até o raio. A aula (1º aparador) pulsa.
class AnelAlvo extends Node2D:
	var centro := Vector2.ZERO
	var raio := 20.0
	var frac := 1.0
	var ouro := false
	var aula := false
	var _t := 0.0

	func ler(c: Vector2, r: float, f: float, o: bool, a: bool, delta: float) -> void:
		centro = c
		raio = r
		frac = f
		ouro = o
		aula = a
		_t += delta
		visible = true
		queue_redraw()

	func _draw() -> void:
		var rr := roundf(raio * (1.0 + TelaAparador.ESTICAR_ANEL * frac))
		var cor := UiTema.Y1 if ouro else UiTema.WHITE
		if aula:
			rr += roundf(sin(_t * 9.0) * 2.0)
			cor.a = 0.75 + 0.25 * sin(_t * 9.0)
		draw_arc(centro, rr, 0.0, TAU, 72, Color(UiTema.INK, 0.75), 4.0)
		draw_arc(centro, rr, 0.0, TAU, 72, cor, 2.0)
		draw_arc(centro, raio, 0.0, TAU, 56, Color(cor, 0.3), 1.0)  # a zona do clique, bem fraca


class Onda extends Node2D:
	var raio := 6.0
	var cor := Color.WHITE

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, Color(UiTema.INK, 0.6), 4.0)
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, cor, 2.0)
