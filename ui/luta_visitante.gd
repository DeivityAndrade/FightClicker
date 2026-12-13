class_name LutaVisitante
extends RefCounted
## Fase 10c1: o que só a luta do VISITANTE (o chefe final, o ET de borracha) tem na tela. Tudo visual (os eventos e o resultado são os de sempre);
## o roteiro, com os tempos, é docs/fases/fase10c1-storyboard.md. As 5 regras de clareza que o Naufrágio ensinou:
##  R1 o cenário NÃO anda durante a luta (o disco fica parado no alto, os postes apagados, o círculo no chão; só o povo de pijama mexe);
##  R2 um aviso de texto por vez, no máximo 2 tipos (BOING! e ESCORREGOU!; a máscara escorregando é só imagem; o motor já filtra: `e.sign`);
##  R3 a entrada termina no gongo: o nome dele vem no FIM, depois o 1º ROUND/LUTEM! de sempre;
##  R4 o K.O. é o K.O. de toda noite, primeiro e sozinho (APAGOU! + VITÓRIA, a máscara voa, 1 s parado); só depois a cena dele começa;
##  R5 a luz conta o resultado: vitória = os postes do bairro voltam a acender (a janela da Dona Neide por último); derrota = o bairro continua apagado.
## Camadas da arena (de baixo para cima): _bg > postes > janela da Neide > refletores > círculo > cone > escada > disco > povo de trás > lutadores > máscara
## > cordas > povo da frente. As luzes só mexem com o relógio parado (`t._pre == "mundo"`): entrada e ida embora.

const ARENA := "arena_brejo"
const ACESA := "arena_brejo_acesa"
const VITORIA_POVO := "arena_brejo_vitoria_crowd_back"
const PASSIVA := "adv_borracha"
const Z_POSTES := -99
const Z_NEIDE := -98
const Z_REFL := -97
const Z_CIRCULO := -96
const Z_CONE := -95
const Z_DISCO := -93
const Z_ESCADA := -40  # na frente do povo de trás (a escadinha desce até o chão do campo)
const Z_MASCARA := 322
const GUARDA_ENTRADA := 0.4  # quem vinha clicando não pula a entrada sem ver
const GUARDA_KO := 1.8  # o PULAR do K.O. só aparece 1,8 s depois do impacto
const GUARDA_DERROTA := 0.6
const CHAO_Y := 318.0

var t  # a TelaLuta (sem tipo: os membros são dela)
var mn  # o LutaMundo
var momento: Dictionary = {}
var _postes: AnimSprite
var _neide: AnimSprite
var _refl: AnimSprite
var _circ: AnimSprite
var _cone: AnimSprite
var _escada: AnimSprite
var _disco: AnimSprite
var _mascara: AnimSprite
var _modo := ""  # "" | "entrada" | "saida" | "derrota"
var _dur := 0.0
var _ult: Dictionary = {}  # o último estado aplicado de cada peça (só toca o som e troca o quadro quando muda)
var _pular_vis := false
var _pular_ok := 0.0
var _fim_feito := false
var _hold := 0.0
var _saida_pronta := false
var _banner_dado := false
var _mask_id := 0
var _mask_voou := false
var _ja := 0.0
var _pular_movido := false
var _ko_real := 0  # ms do relógio real no golpe do K.O. (a câmera lenta não conta)
var _venceu := false
var _ko := false
var _balao_ate := -1.0
var _balao_aberto := false
var _base := Vector2.ZERO


func _init(tela, mundo) -> void:
	t = tela
	mn = mundo
	momento = tela.luta.get("moment", {}) if tela.luta.get("moment", {}) is Dictionary else {}


# ---------------------------------------------------------------- arena
func _camada(nome: String, z: int) -> AnimSprite:
	var a := AnimSprite.new()
	a.definir(nome)
	a.position = UiTema.pos(nome)
	a.z_index = z
	a.visible = false
	t._mundo.add_child(a)
	return a


func _sky() -> Vector2:
	var p: Array = UiTema.sprite("ufo_disco").get("sky_pos", [320, 76])
	return Vector2(float(p[0]), float(p[1]))


func _low() -> Vector2:
	var p: Array = UiTema.sprite("ufo_disco").get("low_pos", [320, 122])
	return Vector2(float(p[0]), float(p[1]))


func _escotilha() -> Vector2:
	var p: Array = UiTema.sprite("ufo_disco").get("hatch", [0, 11])
	return Vector2(float(p[0]), float(p[1]))


## Depois que a tela montou as camadas da arena: a foto parada da luta (escura, círculo queimado) com o disco no alto. As luzes ficam escondidas.
func montar() -> void:
	_postes = _camada("brejo_postes", Z_POSTES)
	_postes.parar(6)
	_neide = _camada("brejo_janela_neide", Z_NEIDE)
	_neide.parar(0)
	_refl = _camada("brejo_refletores", Z_REFL)
	_refl.parar(2)
	_circ = _camada("brejo_circulo", Z_CIRCULO)
	_circ.parar(3)
	_cone = _camada("ufo_cone", Z_CONE)
	_escada = _camada("ufo_escada", Z_ESCADA)
	_escada.parar(0)
	_disco = _camada("ufo_disco", Z_DISCO)
	_disco.position = _sky()
	_disco.tocar([0, 1], float(UiTema.sprite("ufo_disco").get("fps", 2.0)), true)
	_disco.visible = true
	_mascara = null
	if not UiTema.sprite("night_w4_mascara_solta").is_empty():
		_mascara = AnimSprite.new()
		_mascara.definir("night_w4_mascara_solta")
		_mascara.z_index = Z_MASCARA
		_mascara.visible = false
		t._mundo.add_child(_mascara)
	_ult.clear()
	_modo = ""
	_fim_feito = false
	_saida_pronta = false
	_banner_dado = false
	_mask_voou = false
	_base = (t._l[1].base as Vector2)


## O estado da luta: a foto parada. `camadas` troca o fundo para o da luta.
func _arena_luta() -> void:
	mn.camadas(ARENA)
	_postes.visible = false
	_neide.visible = false
	_refl.visible = false
	_circ.visible = false
	_cone.visible = false
	_escada.visible = false
	_disco.position = _sky()
	_disco.visible = true


# ---------------------------------------------------------------- peças com mudança de estado (som só quando muda)
func _muda(chave: String, v: Variant) -> bool:
	if _ult.has(chave) and _ult[chave] == v:
		return false
	_ult[chave] = v
	return true


func _set_postes(f: int, neide_junto: bool = true) -> void:
	if not _muda("postes", f):
		return
	_postes.visible = true
	_postes.parar(f)
	if f >= 0 and f <= 6:
		t.sfx.por_id("relay_tuc", 0.5 + 0.06 * float(f))  # o "tuc" do relé de cada poste
	if neide_junto:  # na entrada a janela da Dona Neide apaga com o último poste; na ida embora ela é a última a acender
		_neide.visible = true
		_neide.parar(0 if f >= 6 else 2)


func _set_refl(q: int) -> void:  # -1 = escondido (o fundo aceso já tem os refletores apagados) | 1 piscada | 2 verde
	if not _muda("refl", q):
		return
	_refl.visible = q >= 0
	if q >= 0:
		_refl.parar(q)
	if q == 1:
		t.sfx.por_id("lamp_hum", 0.5)


func _set_circ(q: int) -> void:  # -1 | 0..2 pintando | 3 queimado
	if not _muda("circ", q):
		return
	_circ.visible = q >= 0
	if q >= 0:
		_circ.parar(q)
	if q == 0:
		t.sfx.por_id("ufo_beam", 0.6)


func _set_cone(q: int) -> void:  # -1 | 0 baixo | 1 alto
	if not _muda("cone", q):
		return
	_cone.visible = q >= 0
	if q >= 0:
		_cone.parar(q)


func _set_escada(q: int) -> void:  # -1 | 0 recolhida | 1 meio | 2 no chão
	var antes: Variant = _ult.get("escada", -1)
	if not _muda("escada", q):
		return
	_escada.visible = q >= 0
	if q >= 0:
		_escada.parar(q)
	if q == 2 or (q == 1 and antes == 2):  # 1 clank ao pousar no chão e 1 ao começar a recolher (não no meio da descida)
		t.sfx.por_id("ladder_clank", 0.5)


func _disco_em(p: Vector2) -> void:
	_disco.position = Vector2(roundf(p.x), roundf(p.y))
	_escada.position = Vector2(roundf(p.x), roundf(p.y)) + _escotilha()


func _suave(u: float) -> float:
	u = clampf(u, 0.0, 1.0)
	return 1.0 - pow(1.0 - u, 3.0)


func _corpo() -> AnimSprite:
	return t._l[1].spr


func _corpo_em(p: Vector2) -> void:
	var spr := _corpo()
	spr.position = Vector2(roundf(p.x), roundf(p.y))
	(t._l[1].sombra as Sprite2D).position = Vector2(roundf(p.x), CHAO_Y - 1.0)


func _pose(nome: String, quadro: int = -1, fps: float = 0.0, loop: bool = false) -> void:
	var s := _corpo()
	var folha: String = t._nome(1, nome)
	if UiTema.sprite(folha).is_empty():
		folha = t._nome(1, "idle")
	s.definir(folha)
	if quadro >= 0:
		s.parar(quadro)
	else:
		var seq: Array = []
		for q in s.hframes:
			seq.append(q)
		s.tocar(seq, fps if fps > 0.0 else float(UiTema.sprite(folha).get("fps", 6.0)), loop)


func _mostrar_pular(sim: bool) -> void:
	if _pular_vis == sim:
		return
	if sim and not _pular_movido and t._botao_pular != null:  # P6: nesta luta o PULAR sobe um pouco: a placa BREJO do canto fica livre
		_pular_movido = true
		t._botao_pular.position.y -= 28.0
		t._chip_pular.position.y -= 28.0
	_pular_vis = sim
	t._mostrar_pular(sim)


# ---------------------------------------------------------------- entrada
## O BAIRRO APAGA (storyboard §2): 4,0 s na 1ª vez (E1..E8) e 1,5 s depois (C1..C4); o nome vem no FIM; PULAR a partir de 0,4 s.
## `true` = a tela fica em "mundo" (o relógio da luta parado).
func entrada(_dados: Dictionary) -> bool:
	if TelaLuta.pular_entrada:
		_arena_luta()
		return false
	t._pre = "mundo"
	t._pre_t = 0.0
	_modo = "entrada"
	_ult.clear()
	_pular_vis = false
	_banner_dado = false
	_dur = float(momento.get("ufo_s_now", 4.0))
	t.sfx.publico(-16.0)
	mn.camadas(ACESA)  # o bairro com luz, a torcida conversando
	_postes.visible = true
	_postes.parar(0)
	_neide.visible = true
	_neide.parar(2)
	_refl.visible = false
	_circ.visible = false
	_cone.visible = false
	_escada.visible = false
	_disco.visible = false
	_corpo().visible = false
	(t._l[1].sombra as Sprite2D).visible = false
	_mostrar_pular(false)
	return true


func passo(delta: float) -> void:
	t._pre_t += delta
	var tt: float = t._pre_t
	match _modo:
		"entrada":
			if tt >= GUARDA_ENTRADA:
				_mostrar_pular(true)
			if bool(momento.get("seen", false)):
				_entrada_curta(tt)
			else:
				_entrada_longa(tt)
			if tt >= _dur:
				_entrada_fim()
		"saida":
			_passo_saida(tt)
		"derrota":
			_passo_derrota(tt)


func _banner_do_nome() -> void:
	if _banner_dado:
		return
	_banner_dado = true
	var chave := "night_final_entrance" if t._bandido_conhecido() else "night_final_entrance_anon"
	var texto := UiTema.txt(chave, str(t.luta.get("entrance_banner", ""))).to_upper()
	var linhas := texto.split("\n")
	t._texto_banner(linhas[0], UiTema.Y2, 2)
	if linhas.size() > 1:
		t._texto_sub(linhas[1], UiTema.CREAM)
	t.sfx.por_id("cymbal_short", 0.8)  # 1 batida de prato


func _entrada_longa(tt: float) -> void:
	# E1 0,00-0,15 aceso | E2 0,15-1,05 os 6 postes apagam, 1 a cada 0,15 s | E3 1,05-1,25 os refletores acendem verdes
	_set_postes(0 if tt < 0.15 else mini(int((tt - 0.15) / 0.15) + 1, 6))
	_set_refl(-1 if tt < 1.05 else (1 if tt < 1.15 else 2))
	# E4 1,25-1,95 o disco desce (freando) | E7 2,85-3,25 sobe de volta ao alto
	if tt < 1.25:
		_disco.visible = false
	else:
		_disco.visible = true
		if tt < 2.85:
			var u := _suave((tt - 1.25) / 0.7)
			_disco_em(Vector2(_sky().x, lerpf(-30.0, _low().y, u)))
			if _muda("hum", 1):
				t.sfx.por_id("ufo_hum", 0.7)
		else:
			var u2 := clampf((tt - 2.85) / 0.4, 0.0, 1.0)
			_disco_em(Vector2(_sky().x, lerpf(_low().y, _sky().y, u2 * u2 * (3.0 - 2.0 * u2))))
	# E5 1,95-2,25 a luz liga e pinta o círculo | o cone apaga em E7
	_set_cone(0 if (tt >= 1.95 and tt < 3.0) else -1)
	if tt < 1.95:
		_set_circ(-1)
	elif tt < 2.25:
		_set_circ(mini(int((tt - 1.95) / 0.1), 2))
	else:
		_set_circ(3)
	# E6 2,25-2,85 a escadinha cai e ele desce em 2 pulinhos, toca o chão e anda até o corner
	if tt < 2.25:
		_set_escada(-1)
	elif tt < 2.33:
		_set_escada(1)
	elif tt < 2.85:
		_set_escada(2)
	elif tt < 2.92:
		_set_escada(1)
	elif tt < 3.0:
		_set_escada(0)
	else:
		_set_escada(-1)
	var x0 := _sky().x
	if tt < 2.33:
		_corpo().visible = false
	elif tt < 2.68:
		_corpo().visible = true
		var u3 := (tt - 2.33) / 0.35
		_corpo_em(Vector2(x0, lerpf(150.0, CHAO_Y, u3 * u3)))
		if _muda("pose", "desce"):
			_pose("desce", 0)
		if tt >= 2.5 and _muda("desce_q", 1):
			_corpo().parar(1)
			t.sfx.por_id("rubber_step", 0.5)  # squik
	elif tt < 2.85:
		(t._l[1].sombra as Sprite2D).visible = true
		var u4 := (tt - 2.68) / 0.17
		_corpo_em(Vector2(lerpf(x0, _base.x, u4), CHAO_Y))
		if _muda("pose", "andando"):
			_pose("idle", -1, 6.0, true)
			t.sfx.por_id("rubber_step", 0.45)
	elif tt < 3.25:
		_corpo_em(_base)
		(t._l[1].sombra as Sprite2D).visible = true
		if _muda("pose", "aceno"):
			_pose("gravata_aceno", -1, 8.0, false)  # E7: ajeita a gravata e acena com a mão errada
			t.sfx.publico(-14.0)  # a torcida faz "ooh"
	else:
		if _muda("pose", "guarda"):
			_pose("idle", -1, 3.5, true)
		_corpo_em(_base)
	# E8 3,25-4,00 o nome (no fim)
	if tt >= 3.25:
		_banner_do_nome()


func _entrada_curta(tt: float) -> void:
	# C1 0,00-0,40 os postes apagam em 2 passos (3 + 3) e os refletores acendem no 2º | C2 0,40-0,80 o cone liga e o círculo pinta | C3 0,80-1,00 ele escorrega
	_set_postes(0 if tt < 0.0 else (3 if tt < 0.2 else 6))
	_set_refl(-1 if tt < 0.2 else 2)
	_disco.visible = tt >= 0.2
	_disco_em(_sky())
	_set_cone(1 if (tt >= 0.4 and tt < 1.0) else -1)
	_set_escada(-1)
	if tt < 0.4:
		_set_circ(-1)
	elif tt < 0.7:
		_set_circ(mini(int((tt - 0.4) / 0.1), 2))
	else:
		_set_circ(3)
	if tt < 0.8:
		_corpo().visible = false
	elif tt < 1.0:
		_corpo().visible = true
		(t._l[1].sombra as Sprite2D).visible = true
		var u := (tt - 0.8) / 0.2
		_corpo_em(Vector2(lerpf(_sky().x, _base.x, u), lerpf(CHAO_Y - 70.0, CHAO_Y, u)))
		if _muda("pose", "desce"):
			_pose("desce", 0)
			t.sfx.por_id("rubber_step", 0.5)
		if tt >= 0.9 and _muda("desce_q", 1):
			_corpo().parar(1)
	else:
		_corpo_em(_base)
		if _muda("pose", "guarda"):
			_pose("idle", -1, 3.5, true)
	if tt >= 1.0:
		_banner_do_nome()  # C4: o nome por 0,5 s


## Acabou (ou o clique/ESC pulou): a foto parada da luta, ele em guarda no corner, e entra o 1º ROUND de sempre.
func _entrada_fim() -> void:
	_modo = ""
	t._pre = ""
	t._esconder_banner()
	t._banner_sub.visible = false
	_mostrar_pular(false)
	_arena_luta()
	_corpo().visible = true
	_corpo().position = _base
	(t._l[1].sombra as Sprite2D).visible = true
	t._ajustar_sombra(1)
	t._guarda_fechada = t._guarda_do_adv()
	t._repouso(1)
	t._soltar_gesto()


func terminar() -> bool:
	match _modo:
		"entrada":
			if t._pre_t < GUARDA_ENTRADA:
				return true
			_entrada_fim()
		"saida":
			if t._pre_t < _pular_ok:
				return true
			_saida_pular()
		"derrota":
			if t._pre_t < _pular_ok:
				return true
			_final_fim()
		_:
			return false
	return true


# ---------------------------------------------------------------- durante a luta: BOING!, a máscara que escorrega e o ESCORREGOU!
## A pose dele quando o acerto quicou (`bounce`), escorregou (`slip`) ou é o K.O. antes de qualquer quique (`boing_ko`): a barriga faz onda (boing).
func reacao(e: Dictionary, _reac: String) -> String:
	if int(e.get("target", 1)) != 1:
		return ""
	if bool(e.get("bounce", false)) or bool(e.get("slip", false)) or bool(e.get("boing_ko", false)):
		return "boing" if t._existe_anim(1, "boing") else ""
	return ""


## O golpe do K.O. bateu (relógio real: os tempos do storyboard valem em tempo real, não no relógio da luta em câmera lenta).
func marcar_ko() -> void:
	_ko_real = Time.get_ticks_msec()


## Vitória por pontos (B2): ele cansa, a máscara escorrega e ele não arruma; o letreiro é o dele (ELE DESISTIU / E VOLTOU PRO DISCO), não o do beco.
func pontos() -> void:
	t._estado(1, "tired")
	_corpo().definir(t._nome(1, "mascara"))
	_corpo().parar(0)
	t._texto_banner(UiTema.txt("world_final_points_banner", "ELE DESISTIU").to_upper(), UiTema.Y2, 2)
	t._texto_sub(UiTema.txt("world_final_points_sub", "E VOLTOU PRO DISCO").to_upper(), UiTema.CREAM)


## Um acerto seu nele (chamado por `_acertou`). O motor já decidiu tudo: `bounce` (número cinza), `mask_slip` (1ª vez), `sign` (o ÚNICO aviso de texto) e `boing_ko`.
func quica(e: Dictionary) -> void:
	if int(e.get("target", 1)) != 1:
		return
	if bool(e.get("boing_ko", false)):
		t._tocar(1, "boing")  # a luta acabou antes de qualquer quique: o K.O. mostra o quadro boing no impacto
	if bool(e.get("mask_slip", false)):
		_mascara_escorrega()
	if bool(e.get("bounce", false)):
		t.sfx.boing(str(e.get("sign", "")) == "bounce")  # o quique: BOING! (com o aviso de texto, mais alto)
	var sinal := str(e.get("sign", ""))
	var texto := str(e.get("sign_text", ""))
	if sinal != "" and texto != "" and t._clock - float(t._aviso_t) < 1.2:
		texto = ""  # 10c2: a régua dos avisos de texto (>= 1,2 s entre um e outro)
	if sinal != "" and texto != "" and not bool(e.get("ko", false)):  # B4: no golpe do K.O. nenhum aviso cobre a queda
		_aviso(texto, UiTema.G3 if sinal == "bounce" else UiTema.WHITE)


func _aviso(texto: String, cor: Color) -> void:
	t._numero_aviso(texto.to_upper(), cor)
	var arte := PASSIVA
	if UiTema.sprite(arte).is_empty():
		return
	var sp := Sprite2D.new()
	sp.texture = UiTema.textura(arte)
	sp.z_index = TelaLuta.ZSINAL_OPP
	var p: Vector2 = t._ponto_cabeca(1) + Vector2(0, -34)
	sp.position = Vector2(roundf(p.x), roundf(p.y))
	t._mundo.add_child(sp)
	var tw: Tween = sp.create_tween()
	tw.tween_property(sp, "position:y", sp.position.y - 8.0, 0.7)
	tw.parallel().tween_property(sp, "modulate:a", 0.0, 0.7).set_delay(0.35)
	tw.tween_callback(sp.queue_free)


## O momento da borracha (1 vez por luta, só imagem): boing 0,15 s -> a máscara escorrega e aparece a pele verde, 0,45 s -> ele arruma, 0,2 s -> guarda.
## Se ele atacar no meio, o golpe dele troca a pose e o resto deste roteiro se cancela sozinho (a tela nunca atrasa um evento).
func _mascara_escorrega() -> void:
	_mask_id += 1
	var meu := _mask_id
	var passos := [[0.15, "mascara"], [0.60, "arruma"]]
	for p in passos:
		t._apos(float(p[0]), func() -> void: _passo_mascara(meu, str(p[1])))
	t._apos(0.80, func() -> void:
		if _mascara_ok(meu):
			t._repouso(1))


func _mascara_ok(id: int) -> bool:
	if id != _mask_id or t._outro != 0 or t._pre != "" or str(t._l[1].estado) != "idle":
		return false
	var nome := str(_corpo().nome_sprite)
	return nome.ends_with("_boing") or nome.ends_with("_mascara") or nome.ends_with("_arruma")


func _passo_mascara(id: int, pose: String) -> void:
	if not _mascara_ok(id):
		return
	_corpo().definir(t._nome(1, pose))
	_corpo().parar(0)
	if pose == "mascara":
		t.sfx.por_id("mask_fwip", 0.5)


## O corpo dele cai (K.O.): quando o quadro `mask_off_frame` chega, a máscara solta voa num arco de ~24 px para trás e cai virada no chão.
func cair(nome_ko: String) -> void:
	if _mascara == null:
		return
	var folha: String = t._nome(1, nome_ko)
	var s := UiTema.sprite(folha)
	var fps := maxf(float(s.get("fps", 10.0)), 1.0)
	var off := int(s.get("mask_off_frame", 1))
	var at: Array = s.get("mask_at", [4, -89])
	var de: Vector2 = (t._l[1].base as Vector2) + Vector2(float(at[0]), float(at[1]))
	_mascara.visible = false
	_mask_voou = true
	t._apos(float(off) / fps, func() -> void: _mascara_voa(de))


func _mascara_voa(de: Vector2) -> void:
	if _mascara == null or not is_instance_valid(_mascara):
		return
	var ate := Vector2(de.x + 24.0, (t._l[1].base as Vector2).y - 6.0)
	_mascara.position = de
	_mascara.visible = true
	_mascara.tocar([0, 1, 2], 12.0, true)
	t.sfx.por_id("mask_fwip", 0.6)  # o assobio da máscara
	var tw := _mascara.create_tween()
	tw.tween_method(func(u: float) -> void:
		_mascara.position = Vector2(roundf(lerpf(de.x, ate.x, u)), roundf(lerpf(de.y, ate.y, u * u) - sin(u * PI) * 14.0)), 0.0, 1.0, 0.7)
	tw.tween_callback(func() -> void:
		_mascara.parar(int(UiTema.sprite("night_w4_mascara_solta").get("floor_frame", 3)))
		_mascara.position = Vector2(roundf(ate.x), roundf(ate.y)))


## O corpo bate no chão (K3): VITÓRIA embaixo do APAGOU!, e a torcida de pijama levanta.
func chao(i: int) -> void:
	if i != 1:
		return
	if bool(t.luta.result.get("win", false)):
		t._texto_sub(UiTema.txt("world_victory_sub", "VITÓRIA").to_upper(), UiTema.CREAM)


## O sinal da passiva (BOING!/ESCORREGOU! saem pelo `quica`; GUARDA FECHADA/ABRIU não existem aqui). `true` = tratado.
func sinal(_chave: String) -> bool:
	return true


# ---------------------------------------------------------------- o fim da luta
## A tela chama quando a luta acabou. `true` = a cena dele tomou a vez (e chama `_finalizar` no fim).
func fim_da_luta() -> bool:
	if _fim_feito:
		return false
	_fim_feito = true
	var res: Dictionary = t.luta.result
	_venceu = bool(res.get("win", false))
	_ko = bool(res.get("ko", false))
	t._pre = "mundo"
	t._pre_t = 0.0
	t._mundo.position = Vector2.ZERO
	t._shake_t = 0.0
	var t_fim := float(res.get("t_ko", res.get("t_end", 0.0))) if _ko else float(res.get("t_end", 0.0))
	_ja = maxf(float(t._clock) - t_fim, 0.0)
	if _ko and _ko_real > 0:
		_ja = float(Time.get_ticks_msec() - _ko_real) / 1000.0
	_pular_vis = false
	_ult.clear()
	if _venceu:
		_modo = "saida"
		_hold = maxf(2.2 - _ja, 0.5)  # K4: o quadro que o jogador tem que ver (nada se mexe)
		_pular_ok = maxf(GUARDA_KO - _ja, 0.3)
		_saida_pronta = false
		t.sfx.publico(-14.0)
		if not _ko:
			# vitória por pontos: ele já cansou, a máscara escorregou e o letreiro saiu em `pontos()`; aqui só segura a pose
			_hold = maxf(1.6 - _ja, 0.5)
			_pular_ok = 0.6
			_corpo().definir(t._nome(1, "mascara"))
			_corpo().parar(0)
		elif not _mask_voou:
			_mascara_cai_parada()  # finalização: não há queda, a máscara só cai ao lado dele
	else:
		_modo = "derrota"
		_pular_ok = GUARDA_DERROTA
		_dur = 2.4
	return true


## Sem a queda do K.O. (finalização): a máscara aparece caída ao lado da cabeça dele.
func _mascara_cai_parada() -> void:
	if _mascara == null:
		return
	_mask_voou = true
	_mascara.position = (t._l[1].base as Vector2) + Vector2(60.0, -8.0)
	_mascara.parar(int(UiTema.sprite("night_w4_mascara_solta").get("floor_frame", 3)))
	_mascara.visible = true


## A arena escura vira o estado "acesa, mas apagada": a base do bairro com luz + os postes apagados + o círculo queimado + os refletores verdes (igual à foto
## da luta), para os postes poderem acender um a um.
func _saida_prep() -> void:
	_saida_pronta = true
	mn.camadas(ACESA)
	_postes.visible = true
	_postes.parar(6)
	_neide.visible = true
	_neide.parar(0)
	_refl.visible = true
	_refl.parar(2)
	_circ.visible = true
	_circ.parar(3)
	_cone.visible = false
	_escada.visible = false
	_disco.visible = true
	_disco_em(_sky())
	_ult["postes"] = 6


func _passo_saida(tt: float) -> void:
	if tt >= _pular_ok:
		_mostrar_pular(true)
	if tt < _hold:
		return
	if not _saida_pronta:
		_saida_prep()
	var s := tt - _hold
	if bool(momento.get("won_before", false)):
		_saida_curta(s)
		if s >= float(momento.get("exit_s_now", 1.3)):
			_final_fim()
	else:
		_saida_longa(s)
		if s >= float(momento.get("exit_s_now", 3.8)):
			_final_fim()


func _balao_fala(chave: String, onde: Vector2) -> void:
	var texto := str((t.luta.get("lines", {}) as Dictionary).get(chave, ""))
	if texto == "":
		return
	t._balao.modo_cena = true
	t._balao.zona = TelaLuta.ZONA_CABECA_JOGADOR
	t._balao.timbre_fala = "visitor"  # 10c1-sons: voz própria dele (não a do rival)
	t._balao.nome_fala = str(t._dados_bandido().get("name", "???")).to_lower()  # B8: a mesma regra do HUD (apelido se conhecido, senão o anônimo)
	_balao_aberto = t._balao.mostrar("final_" + chave, "rival", texto, onde, 46.0, [])
	t._balao.nome_fala = ""
	t._balao.timbre_fala = ""


func _fechar_balao() -> void:
	if _balao_aberto:
		_balao_aberto = false
		t._balao.fechar_agora(false)


func _saida_longa(s: float) -> void:
	var x0 := _base.x - 30.0  # onde o disco desce e a escadinha cai: ao lado dele
	# V1 0,00-0,80: ele senta, pega a máscara e põe torta; balão "vou contar lá em cima."
	if s < 1.3:
		if _muda("pose", "senta"):
			_pose("senta_mascara", 0)
			_corpo().position = _base
			if _mascara != null:
				_mascara.visible = false  # a máscara está na mão dele
			t._apagar_letreiros_do_fim()  # B1: nada cobre a fala (APAGOU!/VITÓRIA saem quando o balão entra)
			_balao_fala("win", _base + Vector2(-16.0, -60.0))
		if s >= 0.4 and _muda("senta_q", 1):
			_corpo().parar(1)
			t.sfx.por_id("whoosh", 0.4)
	# V2 0,80-1,30: o disco desce baixo de novo e a escadinha cai ao lado dele
	if s >= 0.8:
		_disco_em(Vector2(lerpf(_sky().x, x0, _suave((s - 0.8) / 0.4)), lerpf(_sky().y, _low().y, _suave((s - 0.8) / 0.4))) if s < 2.3 else _disco.position)
		if _muda("hum", 1):
			t.sfx.por_id("ufo_hum", 0.7)
	if s >= 1.05 and s < 2.2:  # B1: depois de 2.2 quem manda na escada é o recolher (V4), senão os dois brigam a cada quadro
		_set_escada(1 if s < 1.15 else 2)
	# V3 1,30-2,10: ele sobe a escadinha de costas e, no alto, acena com a mão errada
	if s >= 1.3 and s < 1.9:
		_fechar_balao()
		if _muda("pose", "sobe"):
			_pose("sobe", 0)
		var u := clampf((s - 1.4) / 0.5, 0.0, 1.0)
		var topo := _disco.position + _escotilha() + Vector2(0.0, 36.0)
		var px := lerpf(_base.x, x0, clampf((s - 1.3) / 0.1, 0.0, 1.0))
		_corpo_em(Vector2(px, lerpf(CHAO_Y, topo.y, u)))
		if s >= 1.65 and _muda("sobe_q", 1):
			_corpo().parar(1)
			t.sfx.por_id("rubber_step", 0.5)
	elif s >= 1.9 and s < 2.3:
		if _muda("pose", "aceno"):
			_pose("gravata_aceno", -1, 8.0, false)
			t.sfx.publico(-12.0)
	# V4 2,10-2,60: o disco recolhe a escada e sobe até sair da tela; os refletores verdes apagam
	if s >= 2.2:
		_set_escada(1 if s < 2.3 else (0 if s < 2.4 else -1))
	if s >= 2.3:
		_corpo().visible = false
		(t._l[1].sombra as Sprite2D).visible = false
		_disco_em(Vector2(x0, lerpf(_low().y, -60.0, clampf((s - 2.3) / 0.3, 0.0, 1.0))))
		if _muda("refl_off", 1):
			_refl.visible = false
	# V5 2,60-3,50: os postes voltam a acender em onda, do campo até a caixa-d'água; a torcida comemora
	if s >= 2.6:
		var k := mini(int((s - 2.6) / 0.15) + 1, 6)
		_set_postes(6 - k, false)
		if _muda("povo", 1):
			_povo_vitoria()
	# V6 3,50-3,80: a última luz é a janela da Dona Neide
	if s >= 3.5:
		var q := 1 if s < 3.6 else (0 if s < 3.7 else 2)
		if _muda("neide", q):
			_neide.parar(q)
			t.sfx.por_id("ring_clink", 0.6)


func _saida_curta(s: float) -> void:
	# V1c 0,00-0,40: o disco (já no alto) liga o cone sobre ele e ele é puxado para cima, de máscara na mão
	if _mascara != null:
		_mascara.visible = false
	if s < 0.5:
		_set_cone(1)
	else:
		_set_cone(-1)
	if s < 0.6:
		if _muda("pose", "puxado"):
			_pose("senta_mascara", 1)
			t.sfx.por_id("whoosh", 0.6)
		var u := clampf(s / 0.5, 0.0, 1.0)
		_corpo_em(Vector2(_base.x, lerpf(CHAO_Y, _sky().y + 30.0, u * u)))
	else:
		_corpo().visible = false
		(t._l[1].sombra as Sprite2D).visible = false
	# V2c 0,40-0,80: o disco sobe e sai; os refletores apagam
	if s >= 0.4:
		_disco_em(Vector2(_sky().x, lerpf(_sky().y, -60.0, clampf((s - 0.4) / 0.4, 0.0, 1.0))))
		if _muda("refl_off", 1):
			_refl.visible = false
	# V3c 0,80-1,30: os postes acendem em 2 passos (3 + 3) e a janela da Dona Neide junto
	if s >= 0.8:
		_set_postes(3 if s < 1.0 else 0, false)
		if _muda("povo", 1):
			_povo_vitoria()
		if s >= 1.0 and _muda("neide", 2):
			_neide.parar(2)


func _povo_vitoria() -> void:
	t._publico_tras.definir(VITORIA_POVO)
	t._publico_tras.position = UiTema.pos(VITORIA_POVO)
	t._publico_tras.tocar([0, 1], float(UiTema.sprite(VITORIA_POVO).get("fps", 4.0)), true)
	t._publico_cheer(false)
	t.sfx.publico(-10.0)


## PULAR na ida embora: vai direto ao quadro final (o bairro aceso, sem ele e sem o disco; APAGOU! + VITÓRIA ficam) e sai. O resultado já foi gravado.
func _saida_pular() -> void:
	if not _saida_pronta:
		_saida_prep()
	_fechar_balao()
	_disco.visible = false
	_cone.visible = false
	_escada.visible = false
	_refl.visible = false
	_postes.parar(0)
	_neide.parar(2)
	_corpo().visible = false
	(t._l[1].sombra as Sprite2D).visible = false
	if _mascara != null:
		_mascara.visible = false
	_povo_vitoria()
	_final_fim()


## A derrota do jogador (storyboard §5): ele ajeita a gravata e acena com a mão errada; a máscara fica no lugar; o bairro continua apagado e o disco fica.
func _passo_derrota(tt: float) -> void:
	if tt >= _pular_ok:
		_mostrar_pular(true)
	if _muda("pose", "aceno"):
		_pose("gravata_aceno", -1, 5.0, false)  # D2
		t.sfx.publico(-14.0)  # a torcida faz "ooh"
	if tt >= 0.6 and _muda("fala", 1):
		t._apagar_letreiros_do_fim()  # D3: a fala lê limpa
		_balao_fala("lose", _base + Vector2(-5.0, -92.0))
	if tt >= 2.0:
		_fechar_balao()
	if tt >= _dur:
		_final_fim()


func _final_fim() -> void:
	_fechar_balao()
	if _modo == "derrota":
		t._estado(1, "victory")
	_modo = ""
	t._pre = ""
	t._mostrar_pular(false)
	_pular_vis = false
	t._finalizar()
