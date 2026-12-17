class_name PalcoFim
extends Control
## Fase 11b: o palco próprio das cenas `vitoria_final` e `creditos` (a arena do dojo, o corte para a parede da garagem, a página em branco). A sala real fica por baixo,
## parada; aqui só se desenha o que o CenaPlayer manda (eventos pose/move/face/show/hide/prop/camera/frame/stage_cut/photo/paper_wipe/shake): atores com as folhas de
## luta (o discípulo em camadas pelo visual dele, o John mais velho `opp_john_old_*`), adereços, a janela da cena (pilares ink), a câmera 2x e o papel.
## Nenhuma regra de jogo: o look e a foto vêm do GameState.

signal clique

const TELA := Vector2(640, 360)
const Z_PAREDE := -80
const Z_CHAO := -30
## A região da parede da garagem que a arte do `paper_wipe_garage` e da foto cobre (V7/V8, 2x): o corte da cena usa esta.
const REGIAO_GARAGEM := Rect2(172, 48, 192, 136)

var _vista: Control  # a janela da cena (corta o que passa)
var _mundo: Node2D
var _barras: Array = []
var _janela := Rect2(0, 0, 640, 360)
var _escala := 1
var _rect_cam := Rect2()
var _visao := "fight"
var _local := ""
var _atores: Dictionary = {}
var _props: Dictionary = {}
var _cenario: Array = []
var _personagens: Dictionary = {}
var _papel_garagem: PapelFim
var _papel_tela: PapelFim
var _foto: Sprite2D
var _foto_spot := Vector2.ZERO
var _tw_janela: Tween
var _tw_tremor: Tween
var _ativo := false
var _pos_garagem := Vector2.ZERO


func _ready() -> void:
	size = TELA
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 0
	visible = false
	var fundo := ColorRect.new()
	fundo.color = UiTema.INK
	fundo.size = TELA
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.ignorar(fundo, "fundo ink do palco da cena (borda a borda)")
	add_child(fundo)
	_vista = Control.new()
	_vista.z_index = 500  # os adereços de parede (z negativo) ficam acima do fundo ink do palco
	_vista.clip_contents = true
	_vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.ignorar(_vista, "janela da cena: recorta o mundo (o tamanho muda com o passo frame)")
	add_child(_vista)
	_mundo = Node2D.new()
	_vista.add_child(_mundo)
	_papel_garagem = PapelFim.new("paper_wipe_garage")
	_mundo.add_child(_papel_garagem)
	_papel_garagem.z_index = 250
	_papel_garagem.position = REGIAO_GARAGEM.position
	_papel_tela = PapelFim.new("paper_wipe_screen")
	_papel_tela.z_index = 900
	add_child(_papel_tela)
	for i in 4:
		var c := ColorRect.new()
		c.color = UiTema.INK
		c.z_index = 800
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiTema.ignorar(c, "pilares e faixas ink da janela da cena (borda a borda)")
		add_child(c)
		_barras.append(c)
	_pintar_janela(_janela)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clique.emit()
		accept_event()


func ativo() -> bool:
	return _ativo


func _process(_d: float) -> void:
	if _ativo:
		_reposicionar()


# ---------------------------------------------------------------------------------------------- montagem
## `cena` = a cena em cartaz; `resolvidos` = CenaPlayer.mundo().atores; `personagens` = cena_player.json > characters.
func montar(cena: Dictionary, resolvidos: Dictionary, personagens: Dictionary) -> void:
	limpar()
	_ativo = true
	visible = true
	_personagens = personagens
	var palco: Dictionary = cena.get("stage", {})
	_visao = str(palco.get("view", "fight"))
	_local = str(palco.get("location", ""))
	var w = palco.get("window", [0, 0, 640, 360])
	_janela = Rect2(float(w[0]), float(w[1]), float(w[2]), float(w[3])) if w is Array and (w as Array).size() == 4 else Rect2(0, 0, 640, 360)
	_pintar_janela(_janela)
	_escala = 1
	_rect_cam = Rect2()
	_montar_cenario()
	var props: Dictionary = palco.get("props", {})
	for id in props:
		_montar_prop(str(id), props[id])
	var atores: Dictionary = cena.get("actors", {})
	for id in atores:
		_montar_ator(str(id), atores[id], resolvidos.get(str(id), {}))
	_reposicionar()


func limpar() -> void:
	_ativo = false
	visible = false
	for n in _cenario:
		(n as Node).queue_free()
	_cenario.clear()
	for id in _props:
		var p = _props[id]
		if p.get("sp", null) != null:
			(p.sp as Node).queue_free()
	_props.clear()
	for id in _atores:
		(_atores[id].sp as Node).queue_free()
		(_atores[id].sombra as Node).queue_free()
	_atores.clear()
	if _foto != null:
		_foto.queue_free()
		_foto = null
	_papel_garagem.ir("out", 0.0)
	_papel_tela.ir("out", 0.0)
	_escala = 1


func _ponto(v: Variant) -> Vector2:
	return Vector2(float(v[0]), float(v[1])) if v is Array and (v as Array).size() >= 2 else Vector2.ZERO


func _novo(nome: String, pos: Vector2, z: int) -> AnimSprite:
	var s := AnimSprite.new()
	s.definir(nome)
	s.position = pos
	s.z_index = z
	_mundo.add_child(s)
	return s


## O fundo do palco: a arena do dojo (vista de luta) ou a parede da garagem (vista de sala) com os objetos que o save tem.
func _montar_cenario() -> void:
	for n in _cenario:
		(n as Node).queue_free()
	_cenario.clear()
	if _visao == "fight":
		_cenario.append(_novo("arena_dojo_bg", Vector2.ZERO, -100))
		return
	if _local == "garage" and not UiTema.sprite("garage_bg").is_empty():
		_cenario.append(_novo("garage_bg", Vector2.ZERO, -100))
		var man: Dictionary = UiTema.manifest().get("by_data_id", {}).get("garage_story_wall", {}).get("objects", {})
		var salva := GameState.marco("garage_saved_seen")
		for k in man:
			var o: Dictionary = man[k]
			var ver := true
			match str(k):
				"notice_debt":
					ver = not salva
				"clipping":
					ver = GameState.marco("first_school_win")
				"photo_team", "school_symbol":
					ver = salva
			var nome := str(o.get("sprite", ""))
			if str(k) == "form":
				nome = str(o.get("sprite_after" if salva else "sprite_before", ""))
			if not ver or nome == "" or UiTema.sprite(nome).is_empty():
				continue
			var s := _novo(nome, _ponto(o.get("pos", [0, 0])), -45)
			s.parar(0)
			_cenario.append(s)


func _montar_prop(id: String, d: Dictionary) -> void:
	var nome := str(d.get("sprite", ""))
	if nome == "" or UiTema.sprite(nome).is_empty():
		return
	var fs: Dictionary = UiTema.sprite(nome)
	var pos := _ponto(d.get("pos", [0, 0]))
	if fs.get("spot", null) is Array:
		pos = _ponto(fs.spot)
	elif id != "hand":
		pos += UiTema.pivo(nome)  # o `pos` da cena é o canto de cima; o AnimSprite pendura pelo pivô
	var z := int(d.get("sort_y", pos.y))
	match str(d.get("layer", "sorted")):
		"wall":
			z = Z_PAREDE
		"floor":
			z = Z_CHAO + _props.size()
	if id == "hand":
		z = 300
	var sp := _novo(nome, pos, z)
	sp.visible = bool(d.get("visible", true))
	_props[id] = {"sp": sp, "dados": d}
	if d.get("frame", null) != null:
		sp.parar(int(d.frame))
	if str(d.get("anim", "")) != "":
		_anim_prop(sp, str(d.anim))


func _anim_prop(sp: AnimSprite, anim: String) -> void:
	var mapa: Dictionary = UiTema.sprite(sp.nome_sprite).get("anim", {})
	if not mapa.has(anim):
		return
	var seq: Array = (mapa[anim] as Array).duplicate()
	if seq.size() == 1:
		sp.parar(int(seq[0]))
	else:
		sp.tocar(seq, float(UiTema.sprite(sp.nome_sprite).get("fps", 8.0)), false)


# ---------------------------------------------------------------------------------------------- atores
func _montar_ator(id: String, d: Dictionary, r: Dictionary) -> void:
	var sombra := Sprite2D.new()
	sombra.texture = UiTema.textura("floor_shadow")
	_mundo.add_child(sombra)
	var sp := AnimSprite.new()
	_mundo.add_child(sp)
	var personagem := str(r.get("personagem", ""))
	if personagem == "":
		personagem = str(d.get("character", ""))
	var a := {"id": id, "char": personagem, "sp": sp, "sombra": sombra, "pos": _ponto(r.get("pos", d.get("pos", [0, 0]))),
		"facing": str(r.get("facing", d.get("facing", "right"))), "nome": "", "visivel": bool(r.get("visible", d.get("visible", true))), "mov": null}
	_atores[id] = a
	_pose(a, str(r.get("anim", d.get("anim", "idle"))), true, [])
	_posicionar(a)


## A folha do manifest para (personagem, pose): o discípulo = `player_fight` (com a luva e o visual dele); o John velho = `opp_final_john.actions`.
func _folha(char_id: String, anim: String) -> String:
	var by: Dictionary = UiTema.manifest().get("by_data_id", {})
	var cand: Array = []
	if char_id == "current_player":
		cand.append("fight_player_%s%s_disc" % [anim, GameState.sufixo_luva()])  # a luva equipada (glove_lN), com o visual do discípulo
		cand.append("fight_player_%s_disc" % anim)
		cand.append(UiTema.com_luva(str(by.get("player_fight", {}).get("actions", {}).get(anim, "fight_player_" + anim))))
	elif char_id == "first_fighter_old":
		cand.append(str(by.get("opp_final_john", {}).get("actions", {}).get(anim.trim_prefix("old_"), "")))
		cand.append("opp_john_old_" + anim.trim_prefix("old_"))
	cand.append(str(_personagens.get(char_id, {}).get("sprite_prefix", "")) + "_" + anim)
	cand.append(anim)
	for c in cand:
		if str(c) != "" and not UiTema.sprite(str(c)).is_empty():
			return str(c)
	return ""


func _pose(a: Dictionary, anim: String, em_laco: bool, faixa: Array, fps: float = 0.0) -> void:
	var nome := _folha(str(a.char), anim)
	if nome == "":
		push_warning("PalcoFim: sem folha para %s/%s (a pose anterior continua)" % [a.char, anim])
		return
	var sp: AnimSprite = a.sp
	sp.definir(nome)
	a.nome = nome
	_flip(a)
	var s := UiTema.sprite(nome)
	var n := int(s.get("frames", 1))
	var f := fps if fps > 0.0 else float(s.get("fps", 8.0))
	var seq: Array = []
	if faixa.size() == 2:
		for i in range(int(faixa[0]), int(faixa[1]) + 1):
			seq.append(mini(i, n - 1))
	else:
		for i in n:
			seq.append(i)
	if seq.size() <= 1:
		sp.parar(int(seq[0]))
	else:
		sp.tocar(seq, f, em_laco)


func _flip(a: Dictionary) -> void:
	var sp: AnimSprite = a.sp
	var nome := str(a.nome)
	var piv := UiTema.pivo(nome)
	var natural := "left" if str(UiTema.sprite(nome).get("facing", "direita")) == "esquerda" else "right"
	var vira: bool = str(a.facing) != natural
	sp.flip_h = vira
	if vira:
		var pm = UiTema.sprite(nome).get("pivot_mirrored", null)
		var px: float = float(pm[0]) if pm is Array else UiTema.tamanho_quadro(nome).x - 1.0 - piv.x
		sp.offset = Vector2(-px, -piv.y)
	else:
		sp.offset = -piv


func _posicionar(a: Dictionary) -> void:
	var p: Vector2 = a.pos
	var sp: AnimSprite = a.sp
	sp.position = p
	sp.z_index = int(p.y) + (1 if str(a.char) == "current_player" else 0)  # o discípulo por cima do John nas poses de mão dada
	var sb: Sprite2D = a.sombra
	sb.position = p + Vector2(0, -1)
	sb.z_index = int(p.y) - 1
	sp.visible = bool(a.visivel) and _visao == "fight"
	sb.visible = sp.visible


func ator_visivel(id: String) -> bool:
	return _atores.has(id) and bool((_atores[id].sp as AnimSprite).visible)


## Ponto na TELA logo acima da cabeça (head_anchor da folha atual).
func cabeca_do_ator(id: String) -> Vector2:
	if not _atores.has(id):
		return Vector2.ZERO
	var a: Dictionary = _atores[id]
	var h: Array = UiTema.sprite(str(a.nome)).get("head_anchor", [1, -65])
	var natural := "left" if str(UiTema.sprite(str(a.nome)).get("facing", "direita")) == "esquerda" else "right"
	var hx := float(h[0]) * (-1.0 if str(a.facing) != natural else 1.0)
	return _para_tela(Vector2(a.pos) + Vector2(hx, float(h[1])))


func cabecas_a_evitar(excluir: String) -> Array:
	var r: Array = []
	for id in _atores:
		if id == excluir or not ator_visivel(str(id)):
			continue
		var h := cabeca_do_ator(str(id))
		r.append(Rect2(h.x - 9.0, h.y, 18.0, 18.0))
	return r


func _para_tela(p: Vector2) -> Vector2:
	return _vista.position + _mundo.position + p * float(_escala)


# ---------------------------------------------------------------------------------------------- janela e câmera
func _pintar_janela(r: Rect2) -> void:
	_janela = r
	if _vista == null:
		return
	_vista.position = r.position
	_vista.size = r.size
	var partes := [Rect2(0, 0, 640, r.position.y), Rect2(0, r.end.y, 640, 360.0 - r.end.y),
		Rect2(0, r.position.y, r.position.x, r.size.y), Rect2(r.end.x, r.position.y, 640.0 - r.end.x, r.size.y)]
	for i in 4:
		var c: ColorRect = _barras[i]
		var p: Rect2 = partes[i]
		c.position = p.position
		c.size = Vector2(maxf(p.size.x, 0.0), maxf(p.size.y, 0.0))
		c.visible = p.size.x > 0.5 and p.size.y > 0.5


func _reposicionar() -> void:
	_mundo.scale = Vector2(_escala, _escala)
	if _rect_cam.size == Vector2.ZERO:
		_mundo.position = (-_janela.position).round() if _escala == 1 else Vector2.ZERO
	else:
		_mundo.position = (-_rect_cam.position * float(_escala)).round()


func _camera(escala: int, rect: Variant) -> void:
	_escala = maxi(1, escala)
	if rect is Array and (rect as Array).size() == 4:
		var r := Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))
		# a arte da foto e do papel da garagem foi feita para a região (172,48,192,136): o corte 2x da parede usa ela
		if _visao == "room" and _local == "garage" and _escala == 2 and r.size == REGIAO_GARAGEM.size and r.position.x < 200.0 and r.position.y > 0.0:
			r = REGIAO_GARAGEM
		_rect_cam = r
	else:
		_rect_cam = Rect2()
	_reposicionar()


func _janela_para(r: Rect2, seg: float) -> void:
	if _tw_janela != null and _tw_janela.is_valid():
		_tw_janela.kill()
	if seg <= 0.0 or not is_inside_tree():
		_pintar_janela(r)
		return
	var de := _janela
	_tw_janela = create_tween()
	_tw_janela.tween_method(func(k: float) -> void:
		_pintar_janela(Rect2(de.position.lerp(r.position, k), de.size.lerp(r.size, k))), 0.0, 1.0, seg)


func _tremer(px: int, seg: float) -> void:
	if _tw_tremor != null and _tw_tremor.is_valid():
		_tw_tremor.kill()
	_mundo.skew = 0.0
	var base := _vista.position
	_tw_tremor = create_tween()
	for i in maxi(2, int(seg * 30.0)):
		_tw_tremor.tween_property(_vista, "position", base + Vector2(float((i % 2) * 2 - 1) * px, 0), 1.0 / 30.0)
	_tw_tremor.tween_property(_vista, "position", base, 0.01)


# ---------------------------------------------------------------------------------------------- eventos
func evento(ev: Dictionary) -> void:
	if not _ativo:
		return
	var tipo := str(ev.get("tipo", ""))
	var aid := str(ev.get("ator", ""))
	var a: Dictionary = _atores.get(aid, {})
	match tipo:
		"pose":
			if not a.is_empty():
				if str(ev.get("facing", "")) != "":
					a.facing = str(ev.facing)
				var fr: Array = ev.get("frames", []) if ev.get("frames", []) is Array else []
				_pose(a, str(ev.get("anim", "idle")), bool(ev.get("loop", false)), fr, float(ev.get("fps", 0.0)))
		"move":
			if not a.is_empty():
				if str(ev.get("facing", "")) != "":
					a.facing = str(ev.facing)
				var para := _ponto(ev.get("to", [0, 0]))
				var seg := float(ev.get("seconds", 0.0))
				if str(ev.get("anim", "")) != "":
					_pose(a, str(ev.anim), true, [])
				if seg <= 0.0:
					a.pos = para
					_posicionar(a)
				else:
					var de: Vector2 = a.pos
					var tw := create_tween()
					tw.tween_method(func(k: float) -> void:
						a.pos = de.lerp(para, k).round()
						_posicionar(a), 0.0, 1.0, seg)
		"face":
			if not a.is_empty() and str(ev.get("facing", "")) != "":
				a.facing = str(ev.facing)
				_flip(a)
		"show", "hide":
			if not a.is_empty():
				a.visivel = tipo == "show"
				_posicionar(a)
		"prop":
			_prop(ev)
		"camera":
			_camera(int(ev.get("scale", 1)), ev.get("rect", []))
		"frame":
			var w = ev.get("window", "full")
			var alvo := Rect2(0, 0, 640, 360)
			if w is Array and (w as Array).size() == 4:
				alvo = Rect2(float(w[0]), float(w[1]), float(w[2]), float(w[3]))
			_janela_para(alvo, float(ev.get("seconds", 0.0)))
		"stage_cut":
			_visao = str(ev.get("view", _visao))
			_local = str(ev.get("location", _local))
			for id in _props.keys():  # B3: os adereços da arena (lâmpada, porta, esteirinha) não seguem para a parede da garagem; só a mão do Osmar
				if id != "hand":
					(_props[id].sp as Node).queue_free()
					_props.erase(id)
			_montar_cenario()
			for id in _atores:
				_posicionar(_atores[id])
			var cam = ev.get("camera", null)
			if cam is Dictionary:
				_camera(int(cam.get("scale", 1)), cam.get("rect", []))
		"photo":
			_pendurar_foto(ev)
		"paper_wipe":
			var seg2 := float(ev.get("seconds", 0.0))
			if _escala >= 2 and _visao == "room":
				_papel_garagem.ir(str(ev.get("dir", "in")), seg2)
			else:
				_papel_tela.ir(str(ev.get("dir", "in")), seg2)
		"shake":
			_tremer(int(ev.get("px", 1)), float(ev.get("seconds", 0.1)))


func _prop(ev: Dictionary) -> void:
	var id := str(ev.get("id", ""))
	if not _props.has(id):
		return
	var sp: AnimSprite = _props[id].sp
	if ev.get("visible", null) != null:
		sp.visible = bool(ev.visible)
		if id == "hand" and sp.visible:
			_posicionar_mao(sp)
			_foto_na_mao()
	var anim := str(ev.get("anim", ""))
	if anim != "":
		_anim_prop(sp, anim)
	elif ev.get("frame", null) != null:
		sp.parar(int(ev.frame))


func _spot_garagem() -> Vector2:
	var p: Array = UiTema.manifest().get("layout", {}).get("garage_final_photo_spot", [193, 75])
	return Vector2(float(p[0]), float(p[1]))


## A mão do Osmar: o pivô da folha é o percevejo da foto já presa (meio da moldura 40 px, no topo).
func _posicionar_mao(sp: AnimSprite) -> void:
	sp.position = _spot_garagem() + Vector2(20, 0)


## Antes de prender: a foto vem na mão, 10 px acima do lugar dela.
func _foto_na_mao() -> void:
	if _foto != null:
		return
	var tex := FotoFinal.textura(GameState.foto_final(), false, false)
	if tex == null:
		return
	_foto = Sprite2D.new()
	_foto.centered = false
	_foto.texture = tex
	_foto.z_index = 200
	_foto.position = _spot_garagem() + Vector2(0, -10)
	_mundo.add_child(_foto)


## O passo `photo`: a foto fica no ponto dela (a moldura com o percevejo).
func _pendurar_foto(ev: Dictionary) -> void:
	var slot := str(ev.get("slot", "garage_final_photo_spot"))
	var p: Array = UiTema.manifest().get("layout", {}).get(slot, [])
	var pos := Vector2(float(p[0]), float(p[1])) if p.size() >= 2 else _spot_garagem()
	var tex := FotoFinal.textura(GameState.foto_final(), false, true)
	if _foto == null:
		_foto = Sprite2D.new()
		_foto.centered = false
		_foto.z_index = 200
		_mundo.add_child(_foto)
	_foto.texture = tex
	_foto.position = pos


## Fala sem ninguém à vista (a voz fora do quadro na foto da parede): o balão sai ao lado da foto, sem cobri-la.
func ponto_da_foto() -> Vector2:
	var p := _para_tela(_spot_garagem() + Vector2(78.0, 36.0))
	var r := Rect2(_vista.position, _vista.size).grow(-24.0)  # o balão fica dentro da janela da câmera
	return Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))


func retangulo_da_foto() -> Rect2:
	var s := _para_tela(_spot_garagem())
	return Rect2(s, Vector2(40.0, 28.0) * float(_escala))


func foto_visivel() -> bool:
	return _foto != null


func camera_atual() -> Dictionary:
	return {"escala": _escala, "rect": _rect_cam, "janela": _janela, "visao": _visao, "local": _local}
