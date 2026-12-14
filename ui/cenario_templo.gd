class_name CenarioTemplo
extends Node2D
## Fase 9c1: o cenário do Templo na Montanha, em camadas por hora do dia (direcao-visual.md 48). Só visual: lê `GameState.ciclo_do_dia()`
## ({phase, next_phase, step 0..steps}) e desenha a hora atual; a próxima entra por cima, recortada pela máscara Bayer
## `temple_dither_<k>` (k = step) com clip_children = CLIP_CHILDREN_ONLY, sem modulate. As duas pilhas usam o mesmo relógio de animação,
## então a cachoeira e as bandeiras não pulam. Nenhuma regra de jogo aqui.
##
## Camadas (z relativo ao mundo da sala): fundo+terraço -95 (um nó só: ordem de árvore), lampiões -38, bandeirolas/bandeira -36,
## o poste do placar na ordem por y (238), vaga-lumes 650. Cada grupo tem a sua máscara (uma máscara só vale para um z).

const Z_TRAS := -95
const Z_LAMPIAO := -38
const Z_MEIO := -36
const Z_POSTE := 238
const Z_VAGALUME := 650
const HORAS_COM_LAMPIAO := ["dawn", "sunset", "night"]
const OBJ_FUNDO := ["temple_obj_cement_sack", "temple_obj_suitcase", "temple_obj_step_sign"]
const OBJ_POSTE := "temple_obj_post_score"
const OBJ_QUADRO := "temple_notice_board"  # estrutura de madeira em pé no terraço: uma folha por hora, na ordem por y (sort_y da folha)
const Z_QUADRO_PADRAO := 240
const FASE_INICIAL := "afternoon"

var _t := 0.0
var _anims: Array = []  # {sp, fps, frames, seq}
var _cirros: Array = []  # {a, b, vel}
var _hora := ""
var _prox := ""
var _k := 0
var _forcado: Dictionary = {}  # {phase, step} para o verificador de telas; vazio = relógio do jogo
var _tras: Node2D
var _meio: Node2D
var _poste: Node2D
var _fogo: Node2D
var _quadro_g: Node2D
var _quadro_p: Node2D
var _quadro_sobre := false
var _tras_p: Node2D
var _meio_p: Node2D
var _poste_p: Node2D
var _fogo_p: Node2D
var _mascaras: Array[Sprite2D] = []
var _lampioes: Array[Sprite2D] = []
var _lamp_acesos := false
var _env_visivel := false  # 10d1: o envelope amarelado na alça da mala do Osmar (o torneio secreto)
var _env_sprites: Array = []
var _env_t0 := -100.0  # quando ele apareceu (o brilho de 1 px sai aos 0,30 s e aos 0,80 s, só na 1ª vez)
var _env_brilha := false
var sim_sem_estado := false  # ferramentas sem GameState pronto


func _ready() -> void:
	_tras = _grupo(Z_TRAS, false)
	_tras_p = _grupo(Z_TRAS, true)
	_lampioes = _montar_lampioes()
	_meio = _grupo(Z_MEIO, false)
	_meio_p = _grupo(Z_MEIO, true)
	_poste = _grupo(Z_POSTE, false)
	_poste_p = _grupo(Z_POSTE, true)
	var zq := int(UiTema.sprite(OBJ_QUADRO + "_afternoon").get("sort_y", Z_QUADRO_PADRAO))
	_quadro_g = _grupo(zq, false)
	_quadro_p = _grupo(zq, true)
	_fogo = _grupo(Z_VAGALUME, false)
	_fogo_p = _grupo(Z_VAGALUME, true)
	set_process(false)


## Cria o grupo de uma camada: o nó plano da hora atual ou o da próxima (filho de uma máscara de recorte).
func _grupo(z: int, proxima: bool) -> Node2D:
	var g := Node2D.new()
	g.z_index = z
	if not proxima:
		add_child(g)
		return g
	var m := Sprite2D.new()
	m.centered = false
	m.z_index = z
	m.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	m.visible = false
	add_child(m)
	m.add_child(g)
	g.z_index = 0  # dentro da máscara tudo no mesmo z: a ordem é a da árvore
	_mascaras.append(m)
	return g


func _montar_lampioes() -> Array[Sprite2D]:
	var r: Array[Sprite2D] = []
	var info: Dictionary = UiTema.sprite("temple_lamp")
	var posicoes: Dictionary = info.get("positions", {})
	for k in posicoes:
		var s := Sprite2D.new()
		s.centered = false
		s.texture = UiTema.textura("temple_lamp")
		s.hframes = int(info.get("frames", 3))
		s.position = Vector2(float(posicoes[k][0]), float(posicoes[k][1]))
		s.z_index = Z_LAMPIAO
		add_child(s)
		r.append(s)
	return r


func ativar(sim: bool) -> void:
	visible = sim
	set_process(sim)
	if sim:
		_hora = ""
		_prox = ""
		_k = 0
		_atualizar(true)


## Verificador de telas: fixa a hora e o degrau da troca. `forcar("")` volta ao relógio do jogo.
func forcar(fase: String, degrau: int = 0) -> void:
	_forcado = {} if fase == "" else {"phase": fase, "step": degrau}
	_atualizar(true)


## O quadro de avisos de madeira tem folha por hora (a arte nova)? Senão a sala usa a folha única de antes.
func tem_quadro() -> bool:
	return not UiTema.sprite(OBJ_QUADRO + "_afternoon").is_empty()


## Área clicável do quadro (coordenadas da tela base) lida da folha da tarde; vazio sem a folha por hora.
func quadro_rect() -> Rect2:
	var r: Array = UiTema.sprite(OBJ_QUADRO + "_afternoon").get("click_rect", [])
	return Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])) if r.size() == 4 else Rect2()


## Hover: o quadro 1 da folha (contorno amarelo) nas duas pilhas, a da hora e a da próxima.
func quadro_hover(sobre: bool) -> void:
	_quadro_sobre = sobre
	for g in [_quadro_g, _quadro_p]:
		for f in g.get_children():
			if f is Sprite2D:
				f.frame = mini(1 if sobre else 0, f.hframes - 1)


func hora_atual() -> String:
	return _hora


func degrau() -> int:
	return _k


func _process(delta: float) -> void:
	_t += delta
	_atualizar(false)
	_animar()


func _ciclo() -> Dictionary:
	if not _forcado.is_empty():
		var fases: Array = ["dawn", "morning", "noon", "afternoon", "sunset", "night"]
		var i := fases.find(str(_forcado.phase))
		return {"phase": str(_forcado.phase), "next_phase": str(fases[(maxi(i, 0) + 1) % fases.size()]), "step": int(_forcado.step), "steps": 16}
	var c: Dictionary = GameState.ciclo_do_dia()
	if c.is_empty():
		return {"phase": FASE_INICIAL, "next_phase": FASE_INICIAL, "step": 0, "steps": 16}
	return c


func _atualizar(forte: bool) -> void:
	var c := _ciclo()
	var fase := str(c.phase)
	var prox := str(c.next_phase)
	var k := clampi(int(c.step), 0, int(c.get("steps", 16)))
	var env := GameState.convite_secreto_visivel() if not sim_sem_estado else false
	if env != _env_visivel:
		_env_visivel = env
		forte = true
		_env_t0 = _t
		_env_brilha = env and bool(GameState.convite_secreto().get("coach_pending", false))
	if forte or fase != _hora:
		_hora = fase
		_montar_hora(_hora, false)
		_limpar_proxima()
		_prox = ""  # a próxima é refeita abaixo
	if k > 0 and (_prox != prox or forte):
		_prox = prox
		_montar_hora(_prox, true)
	elif k == 0 and _prox != "":
		_prox = ""
		_limpar_proxima()
	if k != _k or forte:
		_k = k
		for m in _mascaras:
			m.visible = k > 0
			if k > 0:
				m.texture = UiTema.textura("temple_dither_%02d" % k)
	_lampioes_estado(k)


func _limpar_proxima() -> void:
	for g in [_tras_p, _meio_p, _poste_p, _quadro_p, _fogo_p]:
		_esvaziar(g)
	_podar_anims()


func _esvaziar(g: Node2D) -> void:
	for f in g.get_children():
		g.remove_child(f)
		f.queue_free()


## Remove das listas de animação quem já saiu da árvore.
func _podar_anims() -> void:
	_anims = _anims.filter(func(d: Dictionary) -> bool: return is_instance_valid(d.sp) and d.sp.is_inside_tree())
	_cirros = _cirros.filter(func(d: Dictionary) -> bool: return is_instance_valid(d.a) and d.a.is_inside_tree())


func _montar_hora(hora: String, proxima: bool) -> void:
	var tras := _tras_p if proxima else _tras
	var meio := _meio_p if proxima else _meio
	var poste := _poste_p if proxima else _poste
	var fogo := _fogo_p if proxima else _fogo
	var quadro := _quadro_p if proxima else _quadro_g
	for g in [tras, meio, poste, quadro, fogo]:
		_esvaziar(g)
	_podar_anims()
	_adicionar(tras, "temple_sky_" + hora)
	var cirro := "temple_cirrus_" + hora
	if not UiTema.sprite(cirro).is_empty():
		var a := _adicionar(tras, cirro, false)
		var b := _adicionar(tras, cirro, false)
		_cirros.append({"a": a, "b": b, "vel": float(UiTema.sprite(cirro).get("scroll_px_per_s", 1.25))})
	for camada in ["temple_vista_", "temple_fall_", "temple_mist_", "temple_birds_", "temple_terrace_"]:
		_adicionar(tras, camada + hora)
	for obj in OBJ_FUNDO:
		_adicionar(tras, "%s_%s" % [obj, hora])
		if obj == "temple_obj_suitcase" and _env_visivel:
			var es := _adicionar(tras, "temple_obj_envelope_" + hora, false)
			if es != null and not proxima:
				_env_sprites = _env_sprites.filter(func(x: Sprite2D) -> bool: return is_instance_valid(x) and x.is_inside_tree())
				_env_sprites.append(es)
	_adicionar(meio, "temple_bunting_" + hora)
	_adicionar(meio, "temple_banner_" + hora)
	_adicionar(poste, "%s_%s" % [OBJ_POSTE, hora])
	var qs := _adicionar(quadro, "%s_%s" % [OBJ_QUADRO, hora], false)
	if qs != null and _quadro_sobre:
		qs.frame = mini(1, qs.hframes - 1)
	_adicionar(fogo, "temple_fireflies_" + hora)


## Cria o sprite de uma folha do templo (se existir para a hora) e registra a animação.
func _adicionar(pai: Node2D, nome: String, animado: bool = true) -> Sprite2D:
	var info: Dictionary = UiTema.sprite(nome)
	if info.is_empty():
		return null
	var s := Sprite2D.new()
	s.centered = false
	s.texture = UiTema.textura(nome)
	var n := int(info.get("frames", 1))
	s.hframes = maxi(n, 1)
	var p: Array = info.get("top_left", info.get("pos", [0, 0]))  # folha com pivô nos pés (quadro de avisos) traz o canto de cima em top_left
	s.position = Vector2(float(p[0]), float(p[1]))
	pai.add_child(s)
	if animado and n > 1:
		var seq: Array = info.get("anim", {}).get("idle", [])
		_anims.append({"sp": s, "fps": float(info.get("fps", 0.0)), "frames": n, "seq": seq})
	return s


func _animar() -> void:
	if _env_visivel and _env_brilha:
		var dt := _t - _env_t0
		var on := (dt >= 0.30 and dt < 0.45) or (dt >= 0.80 and dt < 0.95)
		for e in _env_sprites:
			if is_instance_valid(e):
				e.frame = mini(1 if on else 0, e.hframes - 1)
	for d in _anims:
		var seq: Array = d.seq
		var i := int(floor(_t * float(d.fps)))
		d.sp.frame = int(seq[i % seq.size()]) if not seq.is_empty() else i % int(d.frames)
	for d in _cirros:
		var off := fposmod(_t * float(d.vel), 640.0)
		if d.a != null:
			d.a.position.x = roundf(off)
		if d.b != null:
			d.b.position.x = roundf(off) - 640.0


func _lampioes_estado(k: int) -> void:
	var hora := _prox if k >= 8 and _prox != "" else _hora
	var acesos := hora in HORAS_COM_LAMPIAO
	var info: Dictionary = UiTema.sprite("temple_lamp")
	var seq: Array = info.get("anim", {}).get("on", [1])
	for s in _lampioes:
		s.frame = int(seq[int(floor(_t * float(info.get("fps", 8.0)))) % seq.size()]) if acesos else 0
	_lamp_acesos = acesos
