class_name TelaDemo
extends TelaTreino
## Polimento 2c: tela da Demonstração na praça (no lugar da Panfletagem). Praça de dia, o lutador ao lado de uma pilha de tábuas, telhas
## e tijolos sobre dois blocos, o público em semicírculo e uma barra de força vertical. Segurar (mouse ou Espaço) carrega o ponteiro;
## soltar na faixa verde quebra a pilha. Só lê `DemoLogica.estado()` / `pegar_eventos()` e manda `apertar()` / `soltar()`.
## Poses e pontos fixos do Diretor de Arte: manifest `minigame_layout.demo` (lutador 72x88 pivô 24,83; pilha 64x48 pivô 32,44;
## público 48x76 pivô 24,71 e 23,71 espelhado; vulto no fundo). A barra é nossa: 28x168, centrada em x 320, longe do público.

const BARRA := Rect2(306, 150, 28, 168)  # sem cobrir ninguém do público (o mockup a punha em 314, em cima do braço do estudante)
const BARRA_FOLGA := 6.0  # a barra desenha as setas do ponteiro fora dela
const T_ACERTO := 2.0 / 14.0  # o quadro do golpe que bate (hit_frame 2 a 14 fps): aí a pilha quebra
const T_SOBE := 0.55  # a pilha nova começa a subir
const T_REACAO := 1.0  # o público volta a olhar depois disto
const ORDEM_FALAS := [1, 5, 0, 6, 2]  # vagas que falam, em rodízio (esquerda e direita; nunca a do meio)
const PARADOS_NO_APLAUSO := [1, 5]  # 2 vagas seguem olhando (não vira coreografia)
const FILMAM := [3, 5]  # vagas que filmam o tijolo (c1 e r2)

var _jog: AnimSprite
var _pilha: AnimSprite
var _barra: BarraForca
var _rot_hold: Label
var _contador: Control
var _cont_caixa := Rect2()
var _cont_icone: TextureRect
var _cont_rotulo: Label
var _cont_texto := ""
var _ultimo_acertos := -1
var _publico: Array = []  # {no, tipo, flip, acao, t, atraso, i}
var _vulto: AnimSprite
var _vulto_tag: Label
var _osmar: AnimSprite
var _boato: BalaoConvite
var _boato_t := 0.0
# lutador
var _chave_jog := ""
var _golpe := ""  # "strike" | "early" | "late" enquanto dura a pausa do golpe
var _v_acertos := 0
var _v_cedo := 0
var _v_tarde := 0
# pilha
var _pilha_chave := ""
var _quebra_t := -1.0  # segundos desde o acerto; -1 = sem animação
var _quebra_de := {}  # a pilha que quebrou
var _quebra_para := {}  # a pilha que sobe
var _quebra_fase := 0
var _tip_pronta := false  # a frase some no primeiro aperto
var _falas := 0
var _vozes := 0


func _chave_layout() -> String:
	return "demo"


func _nome_fundo() -> String:
	return "demo_bg"


func _titulo() -> String:
	return UiTema.txt("demo_name", "DEMONSTRAÇÃO")


func _dica_texto() -> String:
	return UiTema.txt("demo_tip", "")


func _caixa_do_tempo() -> Array:
	return [584, 6, 48, 18]


# ---------------------------------------------------------------- mundo
func _montar_mundo() -> void:
	var L := layout()
	var fs: Array = L.get("fighter_spot", [262, 318])
	var ps: Array = L.get("pile_spot", [281, 321])
	_montar_publico(L)
	_jog = AnimSprite.new()
	_jog.position = Vector2(float(fs[0]), float(fs[1]))
	_jog.z_index = int(fs[1])
	_mundo.add_child(_jog)
	_pilha = AnimSprite.new()
	_pilha.position = Vector2(float(ps[0]), float(ps[1]))
	_pilha.z_index = int(ps[1])  # a pilha passa na frente das canelas dele
	_mundo.add_child(_pilha)
	_pose("idle", {})


func _montar_publico(L: Dictionary) -> void:
	var vagas: Array = L.get("crowd_slots", [])
	for i in vagas.size():
		var v: Dictionary = vagas[i]
		var feet: Array = v.get("feet", [0, 0])
		var no := AnimSprite.new()
		no.position = Vector2(float(feet[0]), float(feet[1]))
		no.z_index = int(feet[1])
		_mundo.add_child(no)
		var d := {"no": no, "tipo": str(v.get("tipo", "")), "flip": bool(v.get("flip", false)), "acao": "", "t": 0.0, "atraso": 0.0, "i": i}
		_publico.append(d)
		_publico_acao(d, "watch")


func _publico_acao(d: Dictionary, acao: String) -> void:
	var mapa: Dictionary = layout().get("crowd_actions", {})
	var nome := str(mapa.get(acao, "")).replace("{tipo}", str(d.tipo))
	if nome == "" or not _existe(nome):
		return
	d.acao = acao
	d.t = 0.0
	var no: AnimSprite = d.no
	no.definir(nome)
	no.flip_h = bool(d.flip)
	var pv: Array = layout().get("crowd_pivot_flipped", [23, 71]) if bool(d.flip) else layout().get("crowd_pivot", [24, 71])
	no.offset = -Vector2(float(pv[0]), float(pv[1]))
	var n := int(UiTema.sprite(nome).get("frames", 1))
	var seq: Array = []
	for k in n:
		seq.append((k + int(d.i)) % n)  # cada um começa num quadro (ninguém se mexe junto)
	no.tocar(seq, float(UiTema.sprite(nome).get("fps", 6.0)), true)


## Folha do discípulo (com a luva e o visual dele); sem a folha "_disc" (John), a mesma sem o visual.
func _folha_jogador(base: String) -> String:
	for nome in [UiTema.com_luva(base), base + GameState.sufixo_luva() + "_disc", base + "_disc"]:
		if _existe(nome):
			return nome
	return ""


## Põe a pose do lutador: "idle" (loop), "charge" (quadro pelo ponteiro), "strike", "early" (n = unidades), "late". Troca só quando muda.
func _pose(chave: String, e: Dictionary) -> void:
	var mapa: Dictionary = layout().get("fighter_actions", {})
	var base := ""
	match chave:
		"idle", "charge", "late":
			base = str(mapa.get({"idle": "idle", "charge": "charge", "late": "miss_late"}[chave], ""))
		"strike":
			base = str(mapa.get("hit", ""))
		"early":
			base = str(mapa.get("miss_early", "")).replace("{n}", str(int(e.get("pilha", {}).get("count", 1))))
	var cheia := chave + base
	if chave == "charge":
		var q := mini(int(floor(clampf(float(e.get("p", 0.0)), 0.0, 1.0) * 3.0)), 2)
		if cheia != _chave_jog:
			_chave_jog = cheia
			var nome_c := _folha_jogador(base)
			if nome_c != "":
				_jog.definir(nome_c)
		_jog.parar(q)
		UiTema.aplicar_visual_disc(_jog)
		return
	if cheia == _chave_jog:
		UiTema.aplicar_visual_disc(_jog)
		return
	_chave_jog = cheia
	var nome := _folha_jogador(base)
	if nome == "":
		return
	_jog.definir(nome)
	var n := int(UiTema.sprite(nome).get("frames", 1))
	var seq: Array = []
	for i in n:
		seq.append(i)
	_jog.tocar(seq, float(UiTema.sprite(nome).get("fps", 8.0)), chave == "idle")
	UiTema.aplicar_visual_disc(_jog)


# ---------------------------------------------------------------- HUD
func _montar_hud() -> void:
	var L := layout()
	_cont_caixa = retangulo(L.get("counter_box", [264, 6, 112, 20]))
	UiTema.painel(_hud, "c_cartao", Rect2(_cont_caixa.position, _cont_caixa.size + Vector2(0, 2)))  # +2: a sombra do cartão
	_contador = Control.new()
	_contador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_contador, "center_h")
	_hud.add_child(_contador)
	_cont_icone = UiTema.textura_rect(_contador, "icon_demo_16", 0, 0)
	_cont_rotulo = UiTema.rotulo(_contador, "", UiTema.INK, 20, 0)
	_reposicionar_contador("0")
	# Barra de força: o centro da tela. Fica no HUD (não treme com o mundo).
	_barra = BarraForca.new()
	_barra.position = BARRA.position - Vector2(BARRA_FOLGA, 0)
	_barra.size = BARRA.size + Vector2(BARRA_FOLGA * 2.0, 0)
	_hud.add_child(_barra)
	# CARREGANDO: só enquanto segura, logo acima da barra.
	_rot_hold = UiTema.rotulo_centrado(_hud, Rect2(260, BARRA.position.y - 13.0, 120, 10), UiTema.txt("demo_hold", "CARREGANDO"), UiTema.CREAM, 1, true, "center_h")
	_rot_hold.visible = false
	_centro.position.y = 58.0  # PREPARAR / VAI! no céu, acima da faixa da escola: não cobre a barra nem o CARREGANDO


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


# ---------------------------------------------------------------- partida da pista: vulto no fundo e boato do Osmar
func _ao_info() -> void:
	if not bool(info.get("rumor_crowd", false)) or _vulto != null:
		return
	var L := layout()
	var vs: Array = L.get("vulto_spot", [386, 230])
	_vulto = AnimSprite.new()
	_vulto.position = Vector2(float(vs[0]), float(vs[1]))
	_vulto.z_index = int(vs[1])  # menor que a vaga mais ao fundo (254): desenhado antes de todo o público
	_mundo.add_child(_vulto)
	_tocar_loop(_vulto, str(L.get("vulto_sprite", "demo_crowd_vulto_idle")), 3.0)
	if bool(L.get("vulto_flip", false)):
		_vulto.flip_h = true
	# Legenda centrada acima da cabeça dele, só enquanto o balão do Osmar fala (some junto); entre a barra e o poste da direita.
	var tag_txt := UiTema.txt("black_cat_crowd_tag", "")
	var tag_x := maxf(BARRA.end.x + 4.0, float(vs[0]) - roundf(UiTema.largura_visivel(tag_txt) / 2.0))
	_vulto_tag = UiTema.rotulo(_mundo, tag_txt, UiTema.WHITE, tag_x, float(vs[1]) - 80.0, 0, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_vulto_tag.z_index = 900
	var texto := str(info.get("rumor_text", ""))
	if texto == "" or _boato != null:
		if _boato == null:
			_vulto_tag.visible = false
		return
	_osmar = AnimSprite.new()
	_osmar.position = Vector2(604, 326)
	_osmar.z_index = 326
	_mundo.add_child(_osmar)
	_tocar_loop(_osmar, "coach_idle", 3.0)
	_boato = BalaoConvite.new()
	add_child(_boato)
	if not _boato.mostrar("rumor", texto, Vector2(605, 263), [], false):
		_boato.queue_free()
		_boato = null
		return
	_boato_t = 4.5
	_boato.z_index = 600


# ---------------------------------------------------------------- quadro a quadro
func _atualizar(e: Dictionary, delta: float) -> void:
	if e.is_empty():
		return
	var fase := str(e.fase)
	var est := str(e.estado)
	# Contador.
	var acertos := int(e.acertos)
	var texto := UiTema.txt("demo_count", "{n} DE {goal}", {"n": acertos, "goal": int(e.meta)})
	if texto != _cont_texto:
		_cont_texto = texto
		_cont_rotulo.text = texto
		_reposicionar_contador(texto)
		if _ultimo_acertos >= 0 and acertos > _ultimo_acertos:
			_cont_rotulo.modulate = Color(1.8, 1.8, 1.8)
			_cont_rotulo.create_tween().tween_property(_cont_rotulo, "modulate", Color.WHITE, 0.3)
		_ultimo_acertos = acertos
	# A frase da contagem fica até o primeiro aperto; depois some (só o contador e o tempo ficam escritos).
	if bool(e.segurando) or acertos + int(e.erros) > 0 or fase == "fim":
		_tip_pronta = true
	_dica.visible = not _tip_pronta
	# Barra e rótulo.
	_barra.ler(e, delta)
	_rot_hold.visible = fase == "jogando" and est == "carregando"
	# Boato do Osmar.
	if _boato != null:
		_boato_t -= delta
		if _boato_t <= 0.0:
			_boato.queue_free()
			_boato = null
	# Golpe novo (pelos contadores: vale também quando o estado é forçado).
	if acertos > _v_acertos:
		_golpe = "strike"
		_iniciar_quebra(e)
	elif int(e.cedo) > _v_cedo:
		_golpe = "early"
	elif int(e.tarde) > _v_tarde:
		_golpe = "late"
	_v_acertos = acertos
	_v_cedo = int(e.cedo)
	_v_tarde = int(e.tarde)
	if est != "golpe":
		_golpe = ""
	if fase == "jogando" and est == "carregando":
		_pose("charge", e)
	elif fase == "jogando" and est == "golpe" and _golpe != "":
		_pose(_golpe, e)
	else:
		_pose("idle", e)
	_atualizar_pilha(e, delta)
	_atualizar_publico(delta)
	if _vulto_tag != null:
		_vulto_tag.visible = _boato != null  # a legenda só vive junto com o balão do Osmar (4,5 s)


func _chave_pilha(p: Dictionary) -> String:
	return "%s_%d" % [str(p.get("material", "plank")), int(p.get("count", 1))]


func _iniciar_quebra(e: Dictionary) -> void:
	_quebra_t = 0.0
	_quebra_fase = 0
	_quebra_de = e.get("quebrada", {})
	_quebra_para = e.get("pilha", {})
	_parada(_quebra_de)


func _parada(p: Dictionary) -> void:
	var chave := _chave_pilha(p)
	var nome := "demo_pile_" + chave
	if not _existe(nome):
		return
	_pilha_chave = chave
	_pilha.definir(nome)
	_pilha.parar(0)


## Pilha: parada (a que está para quebrar), quebra no quadro do golpe que bate e a nova sobe. Sem animação, só segue o estado.
func _atualizar_pilha(e: Dictionary, delta: float) -> void:
	if _quebra_t < 0.0:
		if _chave_pilha(e.pilha) != _pilha_chave:
			_parada(e.pilha)
		return
	_quebra_t += delta
	if _quebra_fase == 0 and _quebra_t >= T_ACERTO:
		_quebra_fase = 1
		var nome := "demo_pile_%s_break" % _chave_pilha(_quebra_de)
		if _existe(nome):
			_pilha.definir(nome)
			_pilha.tocar([0, 1, 2], float(UiTema.sprite(nome).get("fps", 10.0)), false)
	elif _quebra_fase == 1 and _quebra_t >= T_SOBE:
		_quebra_fase = 2
		var nome2 := "demo_pile_%s_rise" % _chave_pilha(_quebra_para)
		if _existe(nome2):
			_pilha.definir(nome2)
			_pilha.tocar([0, 1, 2], float(UiTema.sprite(nome2).get("fps", 12.0)), false, func() -> void:
				_quebra_t = -1.0)
		else:
			_quebra_t = -1.0
	elif _quebra_fase == 2 and _quebra_t >= T_SOBE + 0.5:
		_quebra_t = -1.0  # rede de segurança: a subida sempre acaba


func _atualizar_publico(delta: float) -> void:
	for d in _publico:
		if str(d.acao) == "watch":
			continue
		d.atraso = float(d.atraso) - delta
		if float(d.atraso) > 0.0:
			continue
		d.t = float(d.t) + delta
		if float(d.t) >= T_REACAO:
			_publico_acao(d, "watch")


## Todos reagem com um pequeno atraso por vaga (ninguém bate palma no mesmo quadro).
func _reagir(acao: String, quem: Array = [], parados: Array = []) -> void:
	for d in _publico:
		var i := int(d.i)
		var a := acao
		if parados.has(i):
			continue
		if quem.has(i):
			a = "film"
		d.atraso = 0.04 * float(i)
		_publico_acao(d, a)


# ---------------------------------------------------------------- entradas
func _ao_clique_mundo(_p: Vector2) -> void:
	_apertar()


func _ao_tecla(event: InputEventKey) -> void:
	if event.echo:
		return
	if event.pressed:
		_apertar()
	else:
		_ao_soltar()


func _apertar() -> void:
	if jogo != null and janela == null:
		jogo.apertar()


func _ao_soltar() -> void:
	if jogo != null:
		jogo.soltar()


# ---------------------------------------------------------------- eventos (juice)
func _evento(ev: String, e: Dictionary) -> void:
	match ev:
		"acerto":
			_ao_acerto(e)
		"cedo", "tarde":
			_ao_erro(ev, e)
		"fim":
			if not bool(jogo.saiu):
				sfx.sino_fim()


func _item(chave: String, i: int) -> String:
	var lista: Array = GameState.lista_ui(chave)
	return "" if lista.is_empty() else str(lista[i % lista.size()])


func _ao_acerto(e: Dictionary) -> void:
	var q: Dictionary = e.get("quebrada", {})
	var mat := str(q.get("material", "plank"))
	var n := int(e.acertos)
	_flutuar(UiTema.txt("demo_hit_" + mat, ""), UiTema.Y2, Vector2(262, 214), 2, 14.0, 0.9)
	_fala(_item("demo_cheer_" + mat, n - 1), UiTema.CREAM, n - 1)
	_tremer({"plank": 1, "tile": 2, "brick": 3}.get(mat, 1), 0.14)
	_piscar(UiTema.Y2, 0.22, 0.18)
	_barra.piscar()
	_reagir("clap", FILMAM if str(e.get("pilha", {}).get("material", "")) == "brick" or mat == "brick" else [], PARADOS_NO_APLAUSO)
	sfx.golpe_luta(mat != "plank")
	sfx.moeda()
	sfx.publico()
	var nova := str(e.get("pilha", {}).get("material", mat))
	if nova != mat and nova in ["tile", "brick"]:
		get_tree().create_timer(0.7).timeout.connect(func() -> void:
			if is_inside_tree() and janela == null:
				_flutuar(UiTema.txt("demo_next_" + nova, ""), UiTema.Y2, Vector2(320, 46), 2, 0.0, 1.5))


func _ao_erro(ev: String, e: Dictionary) -> void:
	var erros := int(e.erros)
	var chave := "demo_miss_early"
	var idx := int(e.cedo) - 1
	if ev == "tarde":
		chave = "demo_miss_brick" if str(e.get("pilha", {}).get("material", "")) == "brick" else "demo_miss_late"
		idx = int(e.tarde) - 1
	var texto := _item(chave, idx)
	if texto == "":
		texto = UiTema.txt(chave, "")
	_flutuar_lado(texto, UiTema.G3, Vector2(190, 214), 12.0)
	_fala(_item("demo_boo", erros - 1), UiTema.WHITE, erros)
	_reagir("ooh")
	sfx.bloqueio()


## Fala de alguém do público: a vaga gira (esquerda e direita), o texto fica acima da cabeça e nunca invade a barra.
func _fala(texto: String, cor: Color, indice: int) -> void:
	if texto == "":
		return
	var vagas: Array = layout().get("crowd_slots", [])
	if vagas.is_empty():
		return
	var v: Dictionary = vagas[int(ORDEM_FALAS[indice % ORDEM_FALAS.size()]) % vagas.size()]
	var feet: Array = v.get("feet", [200, 280])
	_flutuar_lado(texto.to_upper(), cor, Vector2(float(feet[0]), float(feet[1]) - 84.0), 10.0)


## Texto que sobe e some, deslocado para não passar por cima da barra (esquerda: termina antes dela; direita: começa depois).
func _flutuar_lado(texto: String, cor: Color, p: Vector2, subida: float) -> void:
	var w := UiTema.largura_visivel(texto)
	var cx := p.x
	if p.x < 320.0:
		cx = minf(cx, BARRA.position.x - 4.0 - w / 2.0)
	else:
		cx = maxf(cx, BARRA.end.x + 4.0 + w / 2.0)
	cx = clampf(cx, w / 2.0 + 6.0, 634.0 - w / 2.0)
	_flutuar(texto, cor, Vector2(roundf(cx), p.y), 1, subida, 1.0)


# ---------------------------------------------------------------- barra de força
## Barra vertical alta e larga: 0 embaixo, 1 em cima. Moldura escura, miolo neutro (nunca vermelho: "cedo" não é perigo), faixa verde com
## borda clara e o ponteiro ouro com linha branca e setas dos dois lados. A faixa nova entra deslizando em 0,2 s.
## Montada com retângulos de cor (sem texto, sem ignore): o verificador de alinhamento enxerga a barra como qualquer outra peça.
class BarraForca extends Control:
	const FOLGA := 6.0
	const TRANSICAO := 0.2

	var _z := Vector2(0.48, 0.92)  # faixa mostrada (z0, z1); a da 1ª tábua, até o primeiro estado chegar
	var _alvo := Vector2(-1, -1)
	var _de := Vector2.ZERO
	var _t := 1.0
	var _piscar := 0.0
	var _pronto := false
	var _enche: ColorRect
	var _borda: ColorRect
	var _miolo: ColorRect
	var _ponteiro: ColorRect
	var _inner := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _cor(pai: Node, x: float, y: float, w: float, h: float, c: Color) -> ColorRect:
		var r := ColorRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.position = Vector2(x, y)
		r.size = Vector2(w, h)
		r.color = c
		pai.add_child(r)
		return r

	func montar() -> void:
		var bw := size.x - FOLGA * 2.0
		var h := size.y
		_inner = h - 2.0
		var moldura := _cor(self, FOLGA, 0, bw, h, UiTema.INK)
		var fundo := _cor(moldura, 1, 1, bw - 2.0, h - 2.0, UiTema.D2)
		_enche = _cor(fundo, 0, h - 2.0, bw - 2.0, 0, UiTema.G0)
		for i in range(1, 10):
			_cor(fundo, 0, roundf(_inner - float(i) * 0.1 * _inner), 5.0 if i == 5 else 3.0, 1, UiTema.G1)
		_borda = _cor(fundo, 1, 0, bw - 4.0, 3, UiTema.GR3)
		_miolo = _cor(_borda, 1, 1, bw - 6.0, 1, UiTema.GR2)
		_ponteiro = _cor(moldura, 0, 0, bw - 2.0, 3, UiTema.Y1)
		_ponteiro.z_index = 2
		_cor(_ponteiro, 0, 1, bw - 2.0, 1, UiTema.WHITE)
		# Setas dos dois lados (contorno escuro por baixo), apontando para a barra.
		for lado in [0, 1]:
			for contorno in [true, false]:
				for k in 4:
					var rx := (bw - 2.0 + 2.0 + float(k)) if lado == 1 else (-3.0 - float(k))
					if contorno:
						_cor(_ponteiro, rx - 1.0, 1.0 - float(k) - 1.0, 3, float(2 * k + 3), UiTema.INK)
					else:
						_cor(_ponteiro, rx, 1.0 - float(k), 1, float(2 * k + 1), UiTema.Y1)
		_atualizar(0.0)

	func piscar() -> void:
		_piscar = 0.25

	func ler(e: Dictionary, delta: float) -> void:
		if _enche == null:
			montar()
		var est := str(e.get("estado", "pronto"))
		var p := clampf(float(e.get("p", 0.0)), 0.0, 1.0) if est != "pronto" and str(e.get("fase", "")) == "jogando" else 0.0
		var alvo := Vector2(float(e.get("z0", 0.0)), float(e.get("z1", 0.0)))
		if not _pronto:
			_pronto = true
			_z = alvo
			_alvo = alvo
		elif alvo != _alvo:
			_de = _z
			_alvo = alvo
			_t = 0.0
		if _t < 1.0:
			_t = minf(_t + delta / TRANSICAO, 1.0)
			_z = _de.lerp(_alvo, _t)
		_piscar = maxf(_piscar - delta, 0.0)
		_p_atual = p
		_atualizar(delta)

	var _p_atual := 0.0

	func _atualizar(_delta: float) -> void:
		var y_p := roundf(_inner - _p_atual * _inner)  # y dentro do miolo (0 = topo)
		_enche.position.y = y_p
		_enche.size.y = _inner - y_p
		_enche.visible = _p_atual > 0.0
		var zt := roundf(_inner - _z.y * _inner)
		var zb := roundf(_inner - _z.x * _inner)
		var zh := maxf(zb - zt, 3.0)
		_borda.position.y = zt
		_borda.size.y = zh
		_miolo.size.y = maxf(zh - 2.0, 1.0)
		_miolo.color = UiTema.GR3 if _piscar > 0.0 else UiTema.GR2
		_ponteiro.position = Vector2(1, y_p)  # relativo à moldura: o miolo começa 1 px abaixo, então o ponteiro (3 px) fica centrado na linha
