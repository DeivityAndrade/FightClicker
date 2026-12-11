class_name LutaNaufragio
extends RefCounted
## Fase 10c1: o que só a luta do CAPITÃO NAUFRÁGIO (o capítulo final) tem na tela. Tudo visual: os eventos e o resultado já vêm decididos de `luta_atual()`
## (`wave`, `wave_hit`, `tide_level` e `low_tide` em cada evento; `moment.river_s_now`; `signal`; `lines`).
## - ENTRADA (relógio parado, pulável): o ringue parado no convés (semáforo piscando), A AVENIDA VIRA RIO (8 quadros: bueiros, água subindo, amarras
##   estourando, o navio desencalha) e o corte para o navio navegando. "rio à vista!" no quadro 5.
## - LUTA: o fundo anda em 5 camadas com paralaxe (céu parado, cidade 0,3x, fachadas 1x, água 1x, viaduto 1,2x, navio parado); o viaduto passa e o mastro
##   abaixa ("abaixa o mastro!"). A água do convés sobe como régua (3 degraus) e a régua da maré (3 quadrados) mostra o degrau.
## - SINAIS: MARÉ SOBE! (1º ataque dele, ou a queda se ele cai antes), ONDA! (ele chama a maré e ergue a âncora 1 s antes; a onda varre a avenida) e MARÉ BAIXA
##   (ele puxa a âncora de volta, a água desce).
## - CAMADAS DO CAPITÃO: a âncora (224x200, mesmo chão do corpo) e o pombo (16x14, preso por `pombo_at`/`pombo_frame` do quadro) seguem o corpo todo quadro.
## - FIM: a vela vira lençol e cobre o navio, o vulto some, a água desce pelos bueiros e o navio assenta na frente da padaria; na derrota o navio dá meia-volta
##   e reencalha. Nada de regra: só imagem e tempo (a tela, `TelaLuta`, chama os ganchos pelo `LutaMundo`).

const ARENA := "arena_naufragio"
const P := "arena_naufragio_"
const NIVEIS_ALTURA := [14.0, 28.0, 44.0]  # a água do convés (px) em cada degrau da maré
const COR_AGUA := Color(0.30, 0.55, 0.80, 0.34)
const COR_ESPUMA := Color(0.82, 0.93, 1.0, 0.55)
const Z_AGUA := 321
const Z_CAMADA := 319  # âncora e pombo: acima do corpo (318), pelo z do próprio corpo na hora

var t  # a TelaLuta (sem tipo: os membros são dela)
var lm  # o LutaMundo que me criou
var momento: Dictionary = {}
var sinais: Dictionary = {}
var linhas: Dictionary = {}
var _cfg: Dictionary = {}  # fight_layout.arenas.arena_naufragio
var _arena := ""  # parada | rio | nav | vitoria
var _modo := ""  # "" | entrada | final
var _fim_feito := false
# peças da arena
var _semaf: AnimSprite
var _rio: AnimSprite
var _cidade: Array = []
var _fach: Array = []
var _agua_nav: Array = []
var _viaduto: AnimSprite
var _navio: AnimSprite
var _nav_nos: Array = []
# camadas do capitão
var _ancora: AnimSprite
var _pombo: AnimSprite
var _ov_ent: AnimSprite  # a folha de entrada dele (aponta o rumo) no quadro 5
var _vela: AnimSprite
var _corpo_oculto := false
# água e régua
var _agua: ColorRect
var _espuma: ColorRect
var _varrida: ColorRect
var _regua: Node2D
var _regua_seg: Array = []
var _nivel := 0
# andar
var _nav_x := 0.0
var _vel := 1.0
var _vel_alvo := 1.0
var _rel := 0.0
var _k_visto := -1
# entrada
var _dur := 6.0
var _pre_s := 1.8
var _visto := false
var _seq: Array = []
var _fdt := 0.5
var _q_ult := -1
# falas, letreiros
var _fala_id := 0
var _let_id := 0
var _etapa := 0
var _q_final := 5.6
var _venceu := true


func _init(tela, mundo) -> void:
	t = tela
	lm = mundo
	momento = tela.luta.get("moment", {}) if tela.luta.get("moment", {}) is Dictionary else {}
	sinais = tela.luta.get("signal", {}) if tela.luta.get("signal", {}) is Dictionary else {}
	linhas = tela.luta.get("lines", {}) if tela.luta.get("lines", {}) is Dictionary else {}
	_cfg = UiTema.manifest().get("fight_layout", {}).get("arenas", {}).get(ARENA, {})


## A tela já refez a cena: monta as peças da arena (todas escondidas) e escolhe a de partida. Sem entrada, ela já começa navegando.
func montar() -> void:
	_semaf = null
	_rio = null
	_viaduto = null
	_navio = null
	_ancora = null
	_pombo = null
	_ov_ent = null
	_vela = null
	_agua = null
	_regua = null
	_cidade = []
	_fach = []
	_agua_nav = []
	_regua_seg = []
	_nav_nos = []
	_nav_x = 0.0
	_vel = 1.0
	_vel_alvo = 1.0
	_k_visto = -1
	_nivel = 0
	_corpo_oculto = false
	_fim_feito = false
	_modo = ""
	if UiTema.sprite(P + "semaforo").is_empty() or UiTema.sprite(P + "nav_navio").is_empty():
		return
	_semaf = _peca(P + "semaforo", -70)
	_semaf.tocar([0, 1], float(UiTema.sprite(P + "semaforo").get("fps", 1.5)), true)
	_rio = _peca(P + "rio_sobe", -99)
	_cidade = _par(P + "nav_cidade", -99)
	_fach = _par(P + "nav_fachadas", -98)
	_agua_nav = _par(P + "nav_agua", -97)
	_viaduto = _peca(P + "nav_viaduto", -96)
	_navio = _peca(P + "nav_navio", -95)
	_nav_nos = _cidade + _fach + _agua_nav + [_viaduto, _navio]
	_ancora = _peca("night_w4_idle_anchor", Z_CAMADA)
	_pombo = _peca("night_w4_pombo", Z_CAMADA + 1)
	_montar_agua()
	var com_entrada := not TelaLuta.pular_entrada and float(momento.get("river_s_now", 0.0)) > 0.0 and str(t.luta.get("entrance_banner", "")) != ""
	_modo_arena("parada" if com_entrada else "nav")
	if not com_entrada:
		_nivel_agua(0, false)
		_regua_set(0, false)


func _peca(nome: String, z: int) -> AnimSprite:
	var a := AnimSprite.new()
	a.definir(nome)
	a.position = UiTema.pos(nome)
	a.z_index = z
	a.visible = false
	t._mundo.add_child(a)
	return a


## Duas cópias lado a lado (laço do fundo que anda).
func _par(nome: String, z: int) -> Array:
	return [_peca(nome, z), _peca(nome, z)]


func _montar_agua() -> void:
	_agua = ColorRect.new()
	_agua.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_agua.color = COR_AGUA
	_agua.position = Vector2(0, 360)
	_agua.size = Vector2(640, 0)
	_agua.z_index = Z_AGUA
	_agua.visible = false
	t._mundo.add_child(_agua)
	_espuma = ColorRect.new()
	_espuma.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_espuma.color = COR_ESPUMA
	_espuma.size = Vector2(640, 1)
	_agua.add_child(_espuma)
	_varrida = ColorRect.new()
	_varrida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_varrida.color = COR_ESPUMA
	_varrida.size = Vector2(220, 10)
	_varrida.position = Vector2(640, 206)
	_varrida.z_index = -94  # a onda varre a avenida (atrás do navio)
	_varrida.visible = false
	t._mundo.add_child(_varrida)
	# a régua da maré: 3 quadrados no céu da esquerda (o degrau da água do convés)
	_regua = Node2D.new()
	_regua.position = Vector2(10, 54)
	_regua.z_index = 600
	_regua.visible = false
	t._mundo.add_child(_regua)
	UiTema.rotulo(_regua, UiTema.txt("world_mare_regua", "MARÉ"), UiTema.B3, 0, 0, 0.0, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	for i in 3:
		var borda := ColorRect.new()
		borda.mouse_filter = Control.MOUSE_FILTER_IGNORE
		borda.color = UiTema.INK
		borda.size = Vector2(14, 10)
		borda.position = Vector2(0, 12 + (2 - i) * 11)
		_regua.add_child(borda)
		var miolo := ColorRect.new()
		miolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		miolo.color = UiTema.D2
		miolo.size = Vector2(12, 8)
		miolo.position = Vector2(1, 1)
		borda.add_child(miolo)
		_regua_seg.append(miolo)


# ---------------------------------------------------------------- as 4 arenas
## parada (o convés encalhado) | rio (os 8 quadros) | nav (navegando, 5 camadas) | vitoria (o navio assentado na frente da padaria).
func _modo_arena(modo: String) -> void:
	_arena = modo
	if _semaf == null:
		return
	t._bg_spr.visible = modo != "rio"
	match modo:
		"parada":
			t._bg_spr.texture = UiTema.textura(P + "bg")
		"nav":
			t._bg_spr.texture = UiTema.textura(P + "nav_ceu")
		"vitoria":
			t._bg_spr.texture = UiTema.textura(P + "vitoria_bg")
	_rio.visible = modo == "rio"
	_semaf.visible = modo == "parada"
	for n in _nav_nos:
		(n as AnimSprite).visible = modo == "nav"
	_navio.parar(0)
	var tras := P + ("crowd_back" if modo == "parada" else "nav_crowd_back")
	var frente := P + ("nav_crowd_front" if modo == "nav" else "crowd_front")
	_publico(tras, frente)
	_agua.visible = modo == "nav"
	_regua.visible = modo == "nav"
	if modo == "nav":
		_atualizar_nav()


func _publico(tras: String, frente: String) -> void:
	for par in [[t._publico_tras, tras], [t._publico_frente, frente]]:
		var a: AnimSprite = par[0]
		var nome: String = par[1]
		if UiTema.sprite(nome).is_empty():
			continue
		a.definir(nome)
		a.position = UiTema.pos(nome)
		a.tocar([0, 1], float(UiTema.sprite(nome).get("fps", 2.0)), true)


# ---------------------------------------------------------------- água e régua
func _nivel_agua(n: int, animar: bool = true) -> void:
	_nivel = clampi(n, 0, 2)
	var h: float = NIVEIS_ALTURA[_nivel]
	_agua.visible = _arena == "nav"
	if animar:
		var tw := _agua.create_tween().set_parallel(true)
		tw.tween_property(_agua, "size:y", h, 0.3)
		tw.tween_property(_agua, "position:y", 360.0 - h, 0.3)
	else:
		_agua.size.y = h
		_agua.position.y = 360.0 - h


## Régua da maré: `n`+1 quadrados acesos (n 0 a 2 = degraus 1 a 3). `onda` = vermelhos (a ONDA).
func _regua_set(n: int, onda: bool) -> void:
	for i in _regua_seg.size():
		var c: ColorRect = _regua_seg[i]
		if i <= n:
			c.color = UiTema.R2 if onda else UiTema.B2
		else:
			c.color = UiTema.D2


# ---------------------------------------------------------------- andar (todo quadro)
func passo_arena(delta: float) -> void:
	if _semaf == null:
		return
	_rel += delta
	_vel = move_toward(_vel, _vel_alvo, delta * 2.0)
	if _arena == "nav":
		_nav_x += delta * float(_cfg.get("sail", {}).get("speed", 90.0)) * _vel
		_atualizar_nav()
	_sync_camadas()


func _atualizar_nav() -> void:
	var qf := int(_rel * 6.0) % 4
	for i in 2:
		(_cidade[i] as AnimSprite).position.x = floorf(-fposmod(_nav_x * 0.3, 640.0)) + 640.0 * float(i)
		var x2 := floorf(-fposmod(_nav_x, 1280.0)) + 1280.0 * float(i)
		(_fach[i] as AnimSprite).position.x = x2
		var a: AnimSprite = _agua_nav[i]
		a.position.x = x2
		a.parar(qf)
	_viaduto_e_mastro()


## O viaduto: entra pela direita a 1,2x o fundo; o mastro abaixa quando ele está a ~200 px de entrar e sobe quando ele sai.
func _viaduto_e_mastro() -> void:
	var sl: Dictionary = _cfg.get("sail", {})
	var v := float(sl.get("speed", 90.0))
	var per := float(sl.get("viaduct_every_s", 28.0))
	var s := _nav_x / v - float(sl.get("viaduct_first_s", 1.0))
	var k := floori(s / per)
	var local := s - float(k) * per
	var x := float(sl.get("viaduct_lower_x", 840)) - float(sl.get("viaduct_speed_mult", 1.2)) * v * local
	var presente := s >= 0.0 and x > float(sl.get("viaduct_clear_x", -280))
	if presente:
		_viaduto.position.x = floorf(x)
		_viaduto.visible = x < 640.0
		_navio.parar(1)
	else:
		_viaduto.visible = false
		_navio.parar(0)
	if presente and k > _k_visto:
		_k_visto = k
		if _modo == "":
			_fala(str(linhas.get("bridge", "")), 1.4)


# ---------------------------------------------------------------- âncora e pombo (camadas do capitão)
func _corpo() -> AnimSprite:
	if _ov_ent != null and is_instance_valid(_ov_ent) and _ov_ent.visible:
		return _ov_ent
	return t._l[1].spr


func _sync_camadas() -> void:
	if _ancora == null or t._l.size() < 2:
		return
	var spr: AnimSprite = _corpo()
	if _corpo_oculto or spr == null or not is_instance_valid(spr) or not spr.visible or spr.nome_sprite == "":
		_ancora.visible = false
		_pombo.visible = false
		return
	var s := UiTema.sprite(spr.nome_sprite)
	var capa := str(s.get("anchor_layer", ""))
	if capa != "" and not UiTema.sprite(capa).is_empty():
		_ancora.definir(capa)
		_ancora.position = spr.position
		_ancora.frame = clampi(spr.frame, 0, _ancora.hframes - 1)
		_ancora.z_index = spr.z_index + 1
		_ancora.modulate = spr.modulate
		_ancora.visible = true
	else:
		_ancora.visible = false
	var pf: Array = s.get("pombo_frame", [])
	var pa: Array = s.get("pombo_at", [])
	var q := clampi(spr.frame, 0, maxi(pf.size() - 1, 0))
	if pf.size() > q and pa.size() > q and int(pf[q]) >= 0:
		_pombo.position = spr.position + Vector2(float(pa[q][0]), float(pa[q][1]))
		_pombo.frame = clampi(int(pf[q]), 0, _pombo.hframes - 1)
		_pombo.z_index = spr.z_index + 2
		_pombo.modulate = spr.modulate
		_pombo.visible = true
	else:
		_pombo.visible = false


# ---------------------------------------------------------------- falas e letreiros
func _fala(texto: String, dur: float = 1.3) -> void:
	if texto == "":
		return
	_fala_id += 1
	var id := _fala_id
	t._texto_sub(texto.replace("\n", " "), UiTema.CREAM)
	t._apos(dur, func() -> void:
		if id == _fala_id:
			t._banner_sub.visible = false)


func _letreiro(texto: String, cor: Color, dur: float = 0.7) -> void:
	if texto == "":
		return
	_let_id += 1
	var id := _let_id
	t._texto_banner(texto.to_upper(), cor, 2)
	t._apos(dur, func() -> void:
		if id == _let_id and t._pre == "":
			t._esconder_banner())


# ---------------------------------------------------------------- a entrada
## A AVENIDA VIRA RIO. `true` = a tela fica em "mundo" (relógio parado) até acabar ou pular.
func entrada(_dados: Dictionary) -> bool:
	if _semaf == null or TelaLuta.pular_entrada or float(momento.get("river_s_now", 0.0)) <= 0.0 or _arena != "parada":
		return false
	t._pre = "mundo"
	t._pre_t = 0.0
	_modo = "entrada"
	_q_ult = -1
	_dur = float(momento.get("river_s_now", 6.0))
	_visto = bool(momento.get("seen", false))
	_pre_s = 0.2 if _visto else minf(1.8, _dur * 0.3)
	if _visto:
		_seq = [0, 3, 5, 7]
		_fdt = (_dur - _pre_s) / 4.0
	else:
		_seq = [0, 1, 2, 3, 4, 5, 6, 7]
		_fdt = (_dur - _pre_s - 0.3) / 7.0
	t.sfx.publico(-16.0)
	if not _visto:
		var ls := str(t.luta.get("entrance_banner", "")).to_upper().split("\n")
		t._texto_banner(ls[0], UiTema.Y2, 2)
		if ls.size() > 1:
			t._texto_sub(ls[1], UiTema.CREAM)
	t._mostrar_pular(true)
	return true


func passo(delta: float) -> void:
	t._pre_t += delta
	var tt: float = t._pre_t
	match _modo:
		"entrada":
			_passo_entrada(tt)
		"final":
			_passo_final(tt)


func _passo_entrada(tt: float) -> void:
	if tt < _pre_s:
		if tt >= _pre_s - 0.35 and not _visto:
			_semaf.parar(2)  # o semáforo fica verde um instante antes (o 1º quadro do momento já tem o verde desenhado)
		return
	if _arena != "rio":
		_modo_arena("rio")
		if not _visto:
			t._esconder_banner()
			t._banner_sub.visible = false
		t.sfx.por_id("lamp_hum", 0.6)
	var u := tt - _pre_s
	var idx := _seq.size() - 1
	for i in _seq.size():
		if i == _seq.size() - 1 or u < float(i + 1) * _fdt:
			idx = i
			break
	var q := int(_seq[idx])
	_rio.parar(q)
	if q != _q_ult:
		_q_ult = q
		_quadro_do_rio(q)
	if tt >= _dur:
		terminar()


func _quadro_do_rio(q: int) -> void:
	match q:
		1:
			t.sfx.por_id("metal_bump", 0.7)
		2, 3:
			t.sfx.por_id("tube_start", 0.5)
			t._tremer(1, 0.2)
		4:
			t.sfx.por_id("strap_rip", 0.7)  # a amarra da esquerda estoura
			t._tremer(1, 0.3)
			_publico(P + "nav_crowd_back", P + "nav_crowd_front")
		5:
			t.sfx.por_id("strap_rip", 0.7)  # a da direita
			t.sfx.por_id("chain_creak", 0.5)
			t._tremer(2, 0.3)
			_capitao_aponta()
			_fala(str(linhas.get("enter", "")), 1.2)
		7:
			t.sfx.por_id("whoosh", 0.8)
			t._flash_tela(0.3)
			t._tremer(2, 0.3)
			t.sfx.publico(-10.0)


## No quadro 5 ele aponta o rumo e grita (a folha de entrada, de pé no convés).
func _capitao_aponta() -> void:
	var folha := str(t._arte_noite.get("entrance", ""))
	if folha == "" or UiTema.sprite(folha).is_empty():
		return
	(t._l[1].spr as AnimSprite).visible = false
	_ov_ent = AnimSprite.new()
	_ov_ent.definir(folha)
	_ov_ent.position = t._l[1].base
	_ov_ent.z_index = TelaLuta.Z_LUTADOR
	t._mundo.add_child(_ov_ent)
	_ov_ent.tocar([0, 1], float(UiTema.sprite(folha).get("fps", 3.0)), true)


## Fim da entrada (ou o clique que pulou): o navio navegando, a água no degrau 1, ele em guarda. Também pula a cena do fim.
func terminar() -> bool:
	if _modo == "entrada":
		_modo = ""
		_modo_arena("nav")
		_nivel_agua(0, false)
		_regua_set(0, false)
		if _ov_ent != null and is_instance_valid(_ov_ent):
			_ov_ent.queue_free()
		_ov_ent = null
		(t._l[1].spr as AnimSprite).visible = true
		t._pre = ""
		t._esconder_banner()
		_fala_id += 1  # a fala do quadro 5 não apaga o que vier depois
		t._banner_sub.visible = false
		t._mostrar_pular(false)
		t._guarda_fechada = t._guarda_do_adv()
		t._repouso(1)
		t._soltar_gesto()
		return true
	if _modo == "final":
		_final_fim()
		return true
	return false


# ---------------------------------------------------------------- os eventos da luta: nível da água, MARÉ SOBE!, ONDA!, MARÉ BAIXA
func agendar() -> void:
	if _semaf == null:
		return
	var primeiro := true
	var ko_t := -1.0
	var tell := float(sinais.get("tell_s", 1.0))
	var low_s := 1.8 + (1.5 if int(t.luta.get("clues", 0)) >= 2 else 0.0)  # a pista 2 alonga a maré baixa (a tela só espelha)
	for e in t.luta.events:
		if bool(e.get("ko", false)) and int(e.target) == 1:
			ko_t = float(e.t)
		if int(e.who) != 1:
			continue
		var lv := int(e.get("tide_level", -1))
		if lv < 0:
			continue
		var te := float(e.t)
		if primeiro:
			primeiro = false
			t._cue(maxf(te - 0.25, 0.0), func() -> void:
				if t._outro == 0:
					_letreiro(str(sinais.get("rise_text", "MARÉ SOBE!")), UiTema.B3, 0.8))
		t._cue(maxf(te - 0.25, 0.0), func() -> void:
			if t._outro == 0:
				_subir(lv))
		if bool(e.get("wave", false)):
			_agendar_onda(te, e, tell, low_s)
	if primeiro and bool(sinais.get("fall_wave", true)) and ko_t >= 0.0:
		# R5: ele cai antes de atacar: a queda levanta uma onda que lava o convés
		t._cue(ko_t, func() -> void:
			_letreiro(str(sinais.get("rise_text", "MARÉ SOBE!")), UiTema.B3, 0.8)
			_subir(1)
			_varrer(0.5)
			t._tremer(2, 0.3))


func _subir(lv: int) -> void:
	if _agua == null:
		return
	_nivel_agua(lv)
	_regua_set(lv, false)
	if lv > 0:
		t.sfx.por_id("rope_1", 0.4)


func _agendar_onda(te: float, e: Dictionary, tell: float, low_s: float) -> void:
	var t0 := maxf(te - tell, 0.0)
	t._cue(t0, func() -> void: _pose_do_aviso("tide_call", 8.0))
	t._cue(maxf(te - 0.5, t0 + 0.25), func() -> void: _pose_do_aviso("wave_rise", 12.0))
	t._cue(maxf(te - 0.9, 0.0), func() -> void: _varrer(0.9))
	t._cue(te, func() -> void: _onda_bate(e))
	t._cue(te + 0.45, func() -> void: _mare_baixa(low_s - 0.45))


## O aviso: a pose que chama a maré / ergue a âncora (segura no último quadro). Só se ele ainda está de pé e a luta anda.
func _pose_do_aviso(acao: String, fps: float) -> void:
	if t._outro != 0 or t._pre != "" or t._mm_ativo or not t._existe_anim(1, acao):
		return
	if str(t._l[1].estado) in ["ko", "preso"]:
		return
	var spr: AnimSprite = t._l[1].spr
	spr.definir(t._nome(1, acao))
	spr.tocar(range(spr.hframes), fps, false)


## A onda varre a avenida (uma faixa de espuma que cruza a água de lado a lado) e chega no casco no instante do golpe.
func _varrer(dur: float) -> void:
	if _varrida == null or _arena != "nav":
		return
	_varrida.visible = true
	_varrida.position = Vector2(640, 206)
	var tw := _varrida.create_tween()
	tw.tween_property(_varrida, "position:x", -220.0, dur)
	tw.tween_callback(func() -> void: _varrida.visible = false)


func _onda_bate(e: Dictionary) -> void:
	if t._outro != 0 or _agua == null:
		return
	var acertou := bool(e.get("wave_hit", false))
	_regua_set(2, true)
	_nivel_agua(2)
	_letreiro(str(sinais.get("wave_text", "ONDA!")), UiTema.R3, 0.8)
	t._tremer(3 if acertou else 1, 0.3)
	t._flash_tela(0.3 if acertou else 0.1)
	t.sfx.por_id("hit_heavy", 0.9)


func _mare_baixa(dur: float) -> void:
	if t._outro != 0 or _agua == null:
		return
	_letreiro(str(sinais.get("low_text", "MARÉ BAIXA")), UiTema.Y1, 0.8)
	_nivel_agua(0)
	_regua_set(0, false)
	t.sfx.por_id("rope_2", 0.6)
	if t._pre != "" or not t._existe_anim(1, "low_tide") or str(t._l[1].estado) in ["ko", "preso"]:
		return
	var spr: AnimSprite = t._l[1].spr
	spr.definir(t._nome(1, "low_tide"))
	spr.tocar([0, 1], 5.0, false, func() -> void:
		if is_instance_valid(spr) and str(spr.nome_sprite).ends_with("_low_tide"):
			spr.tocar([2, 3, 4, 5], 5.0, true))
	t._cue(t.tempo() + maxf(dur, 0.4), func() -> void:
		if is_instance_valid(spr) and str(spr.nome_sprite).ends_with("_low_tide") and str(t._l[1].estado) == "idle" and t._outro == 0:
			t._repouso(1))


## O golpe dele na ONDA é a folha `wave_break` (a âncora crava no asfalto; o contato é o hit_frame dela).
func anim_do_golpe(quem: int, e: Dictionary, anim: String) -> String:
	if quem == 1 and bool(e.get("wave", false)) and t._existe_anim(1, "wave_break"):
		return "wave_break"
	return anim


# ---------------------------------------------------------------- o fim
func fim_da_luta() -> bool:
	if _fim_feito or _semaf == null:
		return false
	_fim_feito = true
	_venceu = bool(t.luta.result.get("win", false))
	_modo = "final"
	_etapa = 0
	t._pre = "mundo"
	t._pre_t = 0.0
	t._apagar_letreiros_do_fim()
	t._mostrar_pular(true)
	_q_final = 5.6 if _venceu else 3.8
	if _venceu:
		_corpo_oculto = true  # a vela cobre o navio: o capitão vira a folha da vela
		(t._l[1].spr as AnimSprite).visible = false
		(t._l[1].sombra as Sprite2D).visible = false
		_vela = AnimSprite.new()
		_vela.definir("night_w4_sail")
		_vela.position = t._l[1].base
		_vela.z_index = TelaLuta.Z_LUTADOR + 2
		t._mundo.add_child(_vela)
		_vela.parar(0)
		t.sfx.por_id("whoosh", 0.7)
		_vel_alvo = 0.0  # o navio vai parando
	else:
		_vel_alvo = -1.6  # meia-volta
	return true


func _passo_final(tt: float) -> void:
	if _venceu:
		var q := mini(int(tt / 0.34), 7)
		if _vela != null and is_instance_valid(_vela):
			_vela.parar(q)
		if _etapa == 0 and q >= 3:
			_etapa = 1
			t._tremer(1, 0.2)
			t.sfx.por_id("strap_open", 0.6)
		if _etapa == 1 and q >= 4:
			_etapa = 2  # é aqui que o vulto some
			(t._l[0].spr as AnimSprite).visible = false
			(t._l[0].sombra as Sprite2D).visible = false
			t._flash_tela(0.45)
			t.sfx.por_id("lamp_hum", 0.6)
		if _etapa == 2 and tt >= 2.9:
			_etapa = 3  # a água desce pelos bueiros e o navio assenta na frente da padaria
			_modo_arena("vitoria")
			_agua.visible = true
			var tw := _agua.create_tween().set_parallel(true)
			tw.tween_property(_agua, "size:y", 0.0, 0.9)
			tw.tween_property(_agua, "position:y", 360.0, 0.9)
			t.sfx.por_id("crate_down", 0.9)
			t._tremer(2, 0.3)
			t._publico_cheer(false)
		if _etapa == 3 and tt >= 3.7:
			_etapa = 4
			_fala(str(linhas.get("win", "")), 1.6)
	else:
		if _etapa == 0 and tt >= 0.3:
			_etapa = 1
			_fala(str(linhas.get("lose", "")), 2.4)
		if _etapa == 1 and tt >= 2.1:
			_etapa = 2  # reencalha onde estava
			_modo_arena("parada")
			t._flash_tela(0.2)
			t._tremer(2, 0.3)
			t.sfx.por_id("crate_down", 0.9)
	if tt >= _q_final:
		_final_fim()


func _final_fim() -> void:
	_modo = ""
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	t._mostrar_pular(false)
	t._finalizar()
