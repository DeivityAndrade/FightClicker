class_name LutaLencol
extends RefCounted
## Fase 10b: O LENÇOL, o golpe da noite (só visual). Em toda VITÓRIA por K.O. da noite (briga, Ringue, chave mundial) de quem já venceu o Cornélio, o
## golpe final do vulto é O LENÇOL: a capa cinza (camada `vulto_lencol`, por cima do vulto) sobe por trás, cobre, o vulto some, a capa é arrancada e ele
## aparece já no quadro de contato do golpe. Não muda evento, dano, sorteio nem resultado: o golpe final cai no mesmo `t`. A camada nunca é espelhada.
## O vulto reaparece no próprio lugar (a camada não pode virar, então o "outro lado" fica de fora).

const ANIM := "vulto_lencol"

var t  # a TelaLuta


func _init(tela) -> void:
	t = tela


## O golpe está liberado nesta luta? O chefe da chave vencido (a ficha dele no Dossiê) e esta não é a 1ª vitória dele (o golpe chega depois do prêmio).
func liberado() -> bool:
	if UiTema.sprite(ANIM).is_empty():
		return false
	var premio: Dictionary = t.luta.get("night_prize", {}) if t.luta.get("night_prize", {}) is Dictionary else {}
	if bool(premio.get("night_move_new", false)):
		return false
	for f in GameState.dossie_mundo():
		if str(f.get("fighter", "")) == "night_w3":
			return bool(f.get("known", false))
	return false


## Marca o golpe final do vulto (`e["lencol"]`): só vitória por K.O. de dano (finalização e juiz têm a cena deles).
func marcar(eventos: Array) -> void:
	var res: Dictionary = t.luta.result
	if not bool(res.get("win", false)) or not bool(res.get("ko", false)) or str(res.get("finish", "damage")) in ["submission", "ground_stop"]:
		return
	if not liberado():
		return
	for i in range(eventos.size() - 1, -1, -1):
		var e: Dictionary = eventos[i]
		if int(e.who) == 0 and bool(e.get("ko", false)):
			e["lencol"] = true
			return


## 10c2: quando começa a cena do golpe final da noite (a capa que cobre o vulto), ou `INF` se o golpe final não é O LENÇOL. O pano do Gato Preto sai ANTES disso
## (os dois panos nunca estão em cena juntos).
func inicio_do_golpe_final() -> float:
	var s := UiTema.sprite(ANIM)
	if s.is_empty():
		return INF
	var fps := maxf(float(s.get("fps", 12.0)), 1.0)
	var mostra := int(s.get("show_body_frame", 7))
	for e in t.luta.events:
		if int(e.who) == 0 and bool(e.get("lencol", false)):
			var ini := float(e.t) - float(mostra) / fps
			return ini if ini >= 0.15 else INF
	return INF


## Agenda a camada e o golpe; `true` = o lençol tomou o lugar do golpe normal. Sem tempo para a cena (golpe nos primeiros instantes) = `false`.
func golpe(t_contato: float, anim: String, _antes: float) -> bool:
	var s := UiTema.sprite(ANIM)
	if s.is_empty():
		return false
	var fps := maxf(float(s.get("fps", 12.0)), 1.0)
	var frames := int(s.get("frames", 10))
	var mostra := int(s.get("show_body_frame", 7))
	var esconde: Array = s.get("hide_body", [2, 6])
	var ini := t_contato - float(mostra) / fps
	if ini < 0.15:
		return false
	t._cue(ini, func() -> void:
		if t._outro != 0 or str(t._l[0].estado) == "ko":
			return
		var corpo: AnimSprite = t._l[0].spr
		var cam := AnimSprite.new()
		cam.definir(ANIM)
		cam.position = corpo.position
		cam.z_index = TelaLuta.Z_ATACANTE + 1
		t._mundo.add_child(cam)
		cam.tocar(range(frames), fps, false, func() -> void: cam.queue_free())
		t.sfx.por_id("strap_rip", 0.5))
	t._cue(ini + float(int(esconde[0])) / fps, func() -> void:
		if t._outro == 0:
			(t._l[0].spr as AnimSprite).visible = false)
	t._cue(t_contato, func() -> void:
		var corpo2: AnimSprite = t._l[0].spr
		corpo2.visible = true
		corpo2.definir(t._nome(0, anim))
		corpo2.z_index = TelaLuta.Z_ATACANTE
		t._ajustar_sombra(0)
		var sa := UiTema.sprite(corpo2.nome_sprite)
		var q0 := clampi(int(sa.get("hit_frame", 1)), 0, maxi(corpo2.hframes - 1, 0))
		corpo2.tocar(range(q0, corpo2.hframes), float(sa.get("fps", 12.0)), false, func() -> void: t._repouso(0)))
	return true


## Vitória por pontos (design §8.1): no gongo a capa cobre o vulto, ele some e aparece no corner dele comemorando. `true` = agendou (a tela não chama `_comemorar`).
func pontos(t_gongo: float) -> bool:
	var res: Dictionary = t.luta.result
	if not bool(res.get("win", false)) or bool(res.get("ko", false)) or not liberado():
		return false
	var s := UiTema.sprite(ANIM)
	var fps := maxf(float(s.get("fps", 12.0)), 1.0)
	var frames := int(s.get("frames", 10))
	var mostra := int(s.get("show_body_frame", 7))
	var esconde: Array = s.get("hide_body", [2, 6])
	var ini := t_gongo + 0.2
	t._cue(ini, func() -> void:
		var corpo: AnimSprite = t._l[0].spr
		var cam := AnimSprite.new()
		cam.definir(ANIM)
		cam.position = corpo.position
		cam.z_index = TelaLuta.Z_ATACANTE + 1
		t._mundo.add_child(cam)
		cam.tocar(range(frames), fps, false, func() -> void: cam.queue_free())
		t.sfx.por_id("strap_rip", 0.5))
	t._cue(ini + float(int(esconde[0])) / fps, func() -> void:
		(t._l[0].spr as AnimSprite).visible = false)
	t._cue(ini + float(mostra) / fps, func() -> void:
		var l: Dictionary = t._l[0]
		l.base = (l.base as Vector2) + Vector2(-40.0 * float(l.dir), 0.0)  # o corner dele
		(l.spr as AnimSprite).visible = true
		t._comemorar(0))
	return true
