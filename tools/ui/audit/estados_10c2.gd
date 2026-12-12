extends RefCounted
## Estados do ui_audit.gd: Fase 10c2 (O LENÇOL, a 3ª escolha de 2ª arte do Gato Preto). A luta (HUD com 0/1/3 pontinhos, o pano voando, coberto em P/M/G de dia e de
## noite, o aviso DEBAIXO DO PANO!, o soco que afunda o pano com o número ao lado, a saída, o K.O. debaixo do pano à vista, o gongo, "cheio sem tempo"), a academia
## com o 3º cartão (o capuz no prego), a prévia com o PLANO B e o aviso único (Esconderijo e prêmio do FIM DA LENDA). Roda com o auditor `au`.
## As lutas do dia são montadas pelo motor real da 2ª arte (`motor_b`) com a semente escolhida para dar o caso pedido; as da noite passam pelo capítulo final.

const NOMES := [
	"f10c2_hud_0", "f10c2_hud_1", "f10c2_hud_3",
	"f10c2_voo", "f10c2_aviso", "f10c2_pano_p", "f10c2_pano_m", "f10c2_afunda", "f10c2_saida",
	"f10c2_noite_voo", "f10c2_noite_pano", "f10c2_noite_afunda",
	"f10c2_ko_coberto", "f10c2_ko_noite", "f10c2_gongo", "f10c2_cheio_sem_tempo", "f10c2_sem_arte",
	"f10c2_cartao_tres", "f10c2_cartao_dois", "f10c2_cartao_marcado", "f10c2_previa", "f10c2_aviso_unico", "f10c2_premio_aviso",
]
const FIM := "night_final"
const TAT := "aggressive"

var au
var _alturas: Dictionary = {}
var _est: Dictionary = {}


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer(lista: Array) -> bool:
	for n in lista:
		if au._quer(n):
			return true
	return false


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _rodar_fase10c2() -> void:
	if not _alguma():
		return
	await _lutas_dia()
	await _lutas_noite()
	await _academia()
	await _previa()
	await _avisos()
	Engine.time_scale = 1.0


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

func _ficha_final() -> Dictionary:
	return {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}


## Garante o Visitante vencido no save de teste (a 3ª escolha só existe com ele).
func _liberar_gato() -> void:
	var bc: Dictionary = au.gs.permanente.get("black_cat", {})
	if bc.is_empty():
		bc = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": au.gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}}
	var mundo: Dictionary = bc.get("world", {})
	for k in ["night_w1", "night_w2", "night_w3"]:
		if not mundo.has(k):
			mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo[FIM] = _ficha_final()
	bc["world"] = mundo
	au.gs.permanente["black_cat"] = bc


## O jogo de teste com O LENÇOL já escolhida como 2ª arte (Boxe), no Templo, com o Visitante vencido.
func _preparar() -> void:
	au._f10c1._montar(_ficha_final(), 12, "temple")
	au._f9a2._nos(["lin_mentor"])
	au.gs.arte_id = "boxing"
	au.gs.passiva_carreira = 1
	au.gs._atualizar_passiva()
	au.gs.segunda_arte = "gato_preto"
	au.gs._linhagem.refazer_motor_b()
	au._exigir(au.gs.motor_b != null and str(au.gs.motor_b.passiva.get("type", "")) == "sheet", au._estado, "o motor B é O LENÇOL")


func _preparar_dia() -> void:
	_preparar()


func _preparar_noite() -> void:
	_preparar()


## Todas as alturas (em guarda) dos adversários do dia: escolhe um de cada tamanho do pano.
func _escolher_opp(tam: String) -> String:
	if _alturas.is_empty():
		for a in au.gs.lutas.adversarios:
			var by: Dictionary = load("res://ui/ui_tema.gd").manifest().get("by_data_id", {}).get(str(a.id), {})
			var acao := str(by.get("actions", {}).get("idle", str(a.id) + "_idle"))
			_alturas[str(a.id)] = load("res://ui/luta_pano.gd").altura_do_sprite(acao)
	var lim: Array = au.gs.linhagem.black_cat.get("sheet_view", {}).get("size_by_height", [78, 96, 124])
	var melhor := ""
	for id in _alturas:
		var h := float(_alturas[id])
		var cat := "p" if h <= float(lim[0]) else ("m" if h <= float(lim[1]) else "g")
		if cat == tam and (melhor == "" or (tam == "p" and h < float(_alturas[melhor])) or (tam == "g" and h > float(_alturas[melhor])) or (tam == "m" and absf(h - 88.0) < absf(float(_alturas[melhor]) - 88.0))):
			melhor = str(id)
	return melhor


## A luta do dia: o motor da 2ª arte com a semente do caso (`quer`): "coberto" | "ko" | "gongo" | "cheio" | "espera". A busca é rápida (sem registro de eventos).
func _info_dia(opp_id: String, quer: String) -> Dictionary:
	var gs = au.gs
	var opp: Dictionary = gs.lutas.adversario(opp_id)
	var alvo := {"id": opp_id, "style": str(opp.get("style", "boxing")), "location": str(opp.get("location", "gym"))}
	var combos: Array = []
	for r in [1.0, 0.6, 0.35, 0.2]:
		for re in [1.0, 4.0, 12.0, 30.0]:
			combos.append([[3.0e9, 1.0e9, 3.0e9], [3.0e9 * r, 1.0e9, 1.0e9 * re]])
	for c in combos:
		var jog: Array = c[0]
		var adv: Array = c[1]
		for s in range(1, 160):
			var r0: Dictionary = gs.motor_b.lutar(jog, adv, TAT, s, false)
			if not _serve_motor(r0, quer, float(gs.motor_b.passiva.cover_s)):
				continue
			var r: Dictionary = gs.motor_b.lutar(jog, adv, TAT, s, true)
			var salvo: Dictionary = gs._luta._resultado_salvo(r)
			var info: Dictionary = gs._luta._montar_info_luta(alvo, r, salvo, {"opponent": opp_id, "tactic": TAT, "seed": s,
				"player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]}}, gs.motor_b)
			if _serve(info, quer):
				return info
	return {}


## "Cheio sem tempo" (só o fim do último round faz isso; no motor é raro e só aparece com sorteios escolhidos a dedo, provado pelo caso 126 do simulador):
## parte de uma luta com pano e faz o que o motor entrega nesse caso: nenhum pano cai e os eventos dele mostram os 3 pontinhos cheios do 3º golpe em diante.
func _info_cheio_sem_tempo(opp_id: String) -> Dictionary:
	var info := _info_dia(opp_id, "coberto")
	if info.is_empty():
		return info
	var sh: Dictionary = info.sheet
	var t3 := float((sh.covers as Array)[0].hit_t)
	sh["covers"] = []
	sh["full_no_time"] = true
	sh["ko_under_cover"] = false
	sh["ko_out_s"] = 0.0
	for e in info.events:
		if float(e.t) >= t3 - 1.0e-9 and e.has("sheet"):
			e["sheet"] = 3
		e["covered"] = false
	return info


## O mesmo teste, direto no resultado do motor (antes de montar a luta).
func _serve_motor(r: Dictionary, quer: String, cover_s: float) -> bool:
	var cv: Array = r.get("covers", [])
	match quer:
		"cheio":
			return bool(r.get("full_no_time", false))
		"gongo":
			return cv.size() >= 1 and float(cv[0][2]) - float(cv[0][1]) < cover_s - 1.0e-9 and not bool(r.ko) and float(cv[0][1]) > 3.0
		"espera":
			return cv.size() >= 1 and bool(cv[0][3])
	return true


func _serve(info: Dictionary, quer: String) -> bool:
	if not info.has("sheet"):
		return false
	var sh: Dictionary = info.sheet
	var cv: Array = sh.covers
	var res: Dictionary = info.result
	var ko_c := bool(sh.ko_under_cover)
	match quer:
		"coberto":
			return cv.size() >= 1 and not ko_c and not bool(cv[0].cut) and not bool(cv[0].waited) and float(cv[0].end_t) < float(res.get("t_end", 0.0)) - 2.0 and float(cv[0].cover_t) > 3.0
		"ko":
			return ko_c and cv.size() >= 1 and not bool(cv[-1].cut) and float(cv[-1].cover_t) > 3.0 and float(res.get("t_ko", 0.0)) - float(cv[-1].cover_t) > 0.5
		"gongo":
			return cv.size() >= 1 and bool(cv[0].cut) and not ko_c and not bool(res.ko) and float(cv[0].cover_t) > 3.0
		"cheio":
			return bool(sh.full_no_time)
		"espera":
			return cv.size() >= 1 and bool(cv[0].waited) and not ko_c
		"mais":
			return cv.size() >= 2 and not ko_c and not bool(cv[0].cut)
	return false


## Abre a arena com a luta pronta. `tela` é a TelaLuta do Fluxo.
func _iniciar(info: Dictionary) -> Node:
	await au._abrir()
	var fl := _fluxo()
	if fl.ronda != null:
		fl.ronda.visible = false
	var tl = fl.tela
	tl.iniciar(info)
	return tl


## Corre a luta até o relógio dela chegar em `alvo` (devagar nos últimos 0,4 s) e PARA: o relógio, as animações escalonadas e os tweens ficam parados para a captura.
func _parar_em(tl: Node, alvo: float) -> bool:
	while tl._clock < alvo - 0.4 and not tl.finalizada and tl.ativa:
		await au.process_frame
	Engine.time_scale = 0.2
	while tl._clock < alvo and not tl.finalizada and tl.ativa:
		await au.process_frame
	tl.ativa = false
	Engine.time_scale = 0.05
	return tl._clock >= alvo - 0.001


func _soltar(tl: Node) -> void:
	Engine.time_scale = 1.0
	if tl != null:
		tl.ativa = false


## O 1º evento dele (quem == 1) com `sheet` >= n e o instante.
func _t_pontinho(info: Dictionary, n: int) -> float:
	for e in info.events:
		if int(e.who) == 1 and int(e.get("sheet", 0)) >= n and str(e.type) != "dodge":
			return float(e.t)
	return -1.0


func _t_soco_coberto(info: Dictionary, depois: float) -> float:
	for e in info.events:
		if int(e.who) == 0 and bool(e.get("covered", false)) and str(e.type) != "dodge" and float(e.t) >= depois and not bool(e.get("ko", false)):
			return float(e.t)
	return -1.0


func _pano(tl: Node):
	return tl._pn


# ---------------------------------------------------------------------------------------------
# A luta do dia
# ---------------------------------------------------------------------------------------------

func _lutas_dia() -> void:
	if _quer(["f10c2_hud_0", "f10c2_hud_1", "f10c2_hud_3", "f10c2_voo", "f10c2_aviso", "f10c2_pano_m", "f10c2_afunda", "f10c2_saida"]):
		_preparar_dia()
		var opp := _escolher_opp("m")
		au._exigir(opp != "", "f10c2_pano_m", "há um adversário de tamanho M (%s)" % str(_alturas))
		var info := _info_dia(opp, "coberto")
		au._exigir(not info.is_empty(), "f10c2_pano_m", "há uma semente com o pano coberto e solto")
		if not info.is_empty():
			await _estados_do_pano_dia(info, opp)
	for q in [["f10c2_pano_p", "p"]]:
		if not au._quer(q[0]):
			continue
		_preparar_dia()
		var o := _escolher_opp(str(q[1]))
		au._exigir(o != "", q[0], "há um adversário de tamanho %s (%s)" % [str(q[1]).to_upper(), str(_alturas)])
		var inf := _info_dia(o, "coberto")
		au._exigir(not inf.is_empty(), q[0], "há uma semente com o pano")
		if inf.is_empty():
			continue
		var tl = await _iniciar(inf)
		var cv: Dictionary = inf.sheet.covers[0]
		await _parar_em(tl, float(cv.cover_t) + 0.6)
		au._exigir(_pano(tl) != null and _pano(tl).tam == str(q[1]), q[0], "o pano é do tamanho %s (%s)" % [str(q[1]).to_upper(), _pano(tl).tam if _pano(tl) != null else "?"])
		_conferir_coberto(tl, q[0])
		await au._ver(q[0])
		_soltar(tl)
	if au._quer("f10c2_ko_coberto"):
		_preparar_dia()
		var inf2 := _info_dia(_escolher_opp("m"), "ko")
		au._exigir(not inf2.is_empty(), "f10c2_ko_coberto", "há uma semente com K.O. debaixo do pano")
		if not inf2.is_empty():
			var tl2 = await _iniciar(inf2)
			var t_ko := float(inf2.result.t_ko)
			var cv2: Dictionary = inf2.sheet.covers[-1]
			au._exigir(float(inf2.sheet.ko_out_s) > 0.0 and t_ko - float(cv2.cover_t) > 0.5, "f10c2_ko_coberto", "ko_out_s %s" % str(inf2.sheet.ko_out_s))
			await _parar_em(tl2, t_ko - 0.3)  # ainda coberto, o K.O. vem aí
			au._exigir(_pano(tl2).em_cena() and not (tl2._l[1].spr as Node2D).visible, "f10c2_ko_coberto", "antes do K.O. ele está debaixo do pano")
			tl2.ativa = true
			Engine.time_scale = 1.0
			var viu: bool = await _ate(func() -> bool: return tl2._banner_ko.visible or tl2._banner.visible, 25.0, tl2)
			tl2.ativa = false
			Engine.time_scale = 0.05
			au._exigir(viu, "f10c2_ko_coberto", "o K.O. aparece")
			au._exigir((tl2._l[1].spr as Node2D).visible and (tl2._l[1].sombra as Node2D).visible and not _pano(tl2).em_cena(), "f10c2_ko_coberto", "com o letreiro do K.O. o corpo está à vista, sem pano")
			au._exigir(not _pano(tl2)._pano.visible, "f10c2_ko_coberto", "o pano não está mais em cena")
			await au._ver("f10c2_ko_coberto")
			_soltar(tl2)
	if au._quer("f10c2_gongo"):
		_preparar_dia()
		var inf3 := _info_dia(_escolher_opp("m"), "gongo")
		au._exigir(not inf3.is_empty(), "f10c2_gongo", "há uma semente com o pano cortado pelo gongo")
		if not inf3.is_empty():
			var tl3 = await _iniciar(inf3)
			var cv3: Dictionary = inf3.sheet.covers[0]
			await _parar_em(tl3, float(cv3.end_t) - 0.04)  # o pano já saiu antes do gongo (ko_out_s antes)
			au._exigir(not _pano(tl3).em_cena() and (tl3._l[1].spr as Node2D).visible, "f10c2_gongo", "no gongo ele já está à vista")
			await au._ver("f10c2_gongo")
			_soltar(tl3)
	if au._quer("f10c2_cheio_sem_tempo"):
		_preparar_dia()
		var inf4 := _info_cheio_sem_tempo(_escolher_opp("m"))
		au._exigir(not inf4.is_empty(), "f10c2_cheio_sem_tempo", "há uma semente com o pano cheio sem tempo")
		if not inf4.is_empty():
			var tl4 = await _iniciar(inf4)
			var t3 := _t_pontinho(inf4, 3)
			await _parar_em(tl4, t3 + 0.6)
			au._exigir(_pano(tl4)._acesos == 3 and not _pano(tl4).em_cena() and not _pano(tl4)._pano.visible, "f10c2_cheio_sem_tempo", "3 pontinhos cheios e o pano não cai")
			au._exigir(_pano(tl4)._pisca != null, "f10c2_cheio_sem_tempo", "os pontinhos piscam (t3 %.2f, relogio %.2f, acesos %d, tween %s)" % [t3, tl4._clock, _pano(tl4)._acesos, str(_pano(tl4)._pisca)])
			await au._ver("f10c2_cheio_sem_tempo")
			_soltar(tl4)
	if au._quer("f10c2_sem_arte"):
		au._f9a2._montar("boxing", "")
		var gs = au.gs
		var opp5 := _escolher_opp("m")
		var alvo5 := {"id": opp5, "style": "boxing", "location": "gym"}
		var r5: Dictionary = gs.motor.lutar([2.0e9, 1.0e9, 3.0e9], [4.0e9, 1.0e9, 1.0e9], TAT, 5, true)
		var info5: Dictionary = gs._luta._montar_info_luta(alvo5, r5, gs._luta._resultado_salvo(r5), {"opponent": opp5, "tactic": TAT, "seed": 5,
			"player": {"strength": 2.0e9, "agility": 1.0e9, "endurance": 3.0e9}}, gs.motor)
		var tl5 = await _iniciar(info5)
		await _parar_em(tl5, 3.0)
		au._exigir(tl5._pn == null and not info5.has("sheet"), "f10c2_sem_arte", "luta sem a arte: nenhuma camada do pano, nenhum pontinho")
		au._exigir(tl5.find_child("PipPano0", true, false) == null, "f10c2_sem_arte", "sem pontinhos no HUD")
		await au._ver("f10c2_sem_arte")
		_soltar(tl5)


func _ate(cond: Callable, max_s: float, tl: Node) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and float(Time.get_ticks_msec() - t0) / 1000.0 < max_s:
		await au.process_frame
	return cond.call()


func _conferir_coberto(tl: Node, nome: String) -> void:
	var pn = _pano(tl)
	au._exigir(pn != null and pn.em_cena(), nome, "o pano está em cena")
	au._exigir(not (tl._l[1].spr as Node2D).visible and not (tl._l[1].sombra as Node2D).visible, nome, "o sprite e a sombra dele estão escondidos")
	au._exigir(pn._pano.visible and pn._sombra.visible, nome, "o pano e a sombra do pano estão desenhados")
	au._exigir(pn._acesos >= 0 and pn._pips.size() == 3, nome, "3 pontinhos no HUD")
	var topo: float = (tl._l[1].base as Vector2).y - float(pn._topo())
	au._exigir(topo >= 50.0, nome, "o topo do pano (y %.0f) fica abaixo do HUD de cima" % topo)


func _estados_do_pano_dia(info: Dictionary, opp: String) -> void:
	var cv: Dictionary = info.sheet.covers[0]
	var tl = await _iniciar(info)
	var tc := float(cv.cover_t)
	var t1 := _t_pontinho(info, 1)
	var t3 := float(cv.hit_t)
	# HUD com 0 / 1 / 3 pontinhos
	if au._quer("f10c2_hud_0"):
		await _parar_em(tl, 0.4)
		au._exigir(_pano(tl)._acesos == 0 and _pano(tl)._pips.size() == 3, "f10c2_hud_0", "3 pontinhos apagados no começo")
		au._exigir(tl.find_child("IconePano", true, false) != null, "f10c2_hud_0", "o ícone do pano está no HUD")
		await au._ver("f10c2_hud_0")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_hud_1"):
		await _parar_em(tl, t1 + 0.35)
		au._exigir(_pano(tl)._acesos == int(_primeiro_sheet(info, t1)), "f10c2_hud_1", "o pontinho acendeu (%d)" % _pano(tl)._acesos)
		await au._ver("f10c2_hud_1")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_hud_3"):
		await _parar_em(tl, t3 + 0.07)
		au._exigir(_pano(tl)._acesos == 3 and _pano(tl)._pisca != null, "f10c2_hud_3", "os 3 pontinhos acesos piscando (%d)" % _pano(tl)._acesos)
		await au._ver("f10c2_hud_3")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_voo"):
		await _parar_em(tl, tc - 0.15)
		au._exigir(_pano(tl)._voo.visible and not _pano(tl).em_cena(), "f10c2_voo", "o pano voa e o adversário ainda está à vista")
		au._exigir((tl._l[1].spr as Node2D).visible, "f10c2_voo", "o sprite dele ainda está à vista no voo")
		await au._ver("f10c2_voo")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_aviso"):
		await _parar_em(tl, tc + 0.25)
		var aviso: Control = tl._mundo.get_node_or_null("AvisoPano")
		au._exigir(aviso != null, "f10c2_aviso", "o aviso DEBAIXO DO PANO! está em cena")
		if aviso != null:
			var r := aviso.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10c2_aviso", "o aviso cabe na tela %s" % au._fmt(r))
			au._exigir(r.position.y >= 49.0, "f10c2_aviso", "o aviso não encosta no HUD de cima (y %.0f)" % r.position.y)
		_conferir_coberto(tl, "f10c2_aviso")
		await au._ver("f10c2_aviso")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_pano_m"):
		await _parar_em(tl, tc + 0.62)
		au._exigir(_pano(tl).tam == "m", "f10c2_pano_m", "o pano é do tamanho M (%s: %s)" % [_pano(tl).tam, opp])
		_conferir_coberto(tl, "f10c2_pano_m")
		await au._ver("f10c2_pano_m")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_afunda"):
		var ts := _t_soco_coberto(info, tc + 0.1)
		au._exigir(ts > 0.0, "f10c2_afunda", "há um soco seu debaixo do pano")
		await _parar_em(tl, ts + 0.04)
		au._exigir(_pano(tl)._pano.frame == 3, "f10c2_afunda", "o pano afunda onde o soco bate (quadro %d)" % _pano(tl)._pano.frame)
		var ns := 0
		for n in tl._numeros:
			if n.ativo:
				ns += 1
		au._exigir(ns >= 1, "f10c2_afunda", "o número de dano está na tela")
		await au._ver("f10c2_afunda")
		tl.ativa = true
		Engine.time_scale = 1.0
	if au._quer("f10c2_saida"):
		var te := float(cv.end_t)
		await _parar_em(tl, te + 0.05)
		au._exigir(not _pano(tl).em_cena() and (tl._l[1].spr as Node2D).visible, "f10c2_saida", "o pano sai e ele reaparece")
		au._exigir(_pano(tl)._pano.frame == 4, "f10c2_saida", "o pano levanta pela barra (quadro %d)" % _pano(tl)._pano.frame)
		await au._ver("f10c2_saida")
	_soltar(tl)


func _primeiro_sheet(info: Dictionary, t: float) -> int:
	for e in info.events:
		if int(e.who) == 1 and absf(float(e.t) - t) < 1.0e-6:
			return int(e.get("sheet", 0))
	return 0


# ---------------------------------------------------------------------------------------------
# A noite: o vulto
# ---------------------------------------------------------------------------------------------

func _vulto(m: float) -> Dictionary:
	return au._f10c1._vulto(m)


## Acha o poder do vulto e a semente em que o Visitante é lutado com O LENÇOL (plano B) e a luta serve ao caso `quer`: "coberto" | "ko".
func _semente_noite(quer: String) -> bool:
	var adv: Array = au.gs._final.adv_final()
	var tat := str(au.gs.lutas.taticas[0].id)
	for m in [0.55, 0.65, 0.75, 0.85, 1.0, 1.15, 1.3, 1.5, 1.8, 2.2]:
		au.gs.atributos = _vulto(float(m))
		var jog: Array = au.gs._luta._atributos_cru()
		var mt: Luta = au.gs._linhagem.motor_para(adv, tat, jog)
		if str(mt.passiva.get("type", "")) != "sheet":
			continue
		for k in range(1, 900):
			au.gs._rng_ronda.seed = k
			var s := int(au.gs._rng_ronda.randi())
			var r: Dictionary = mt.lutar(jog, adv, tat, s, true)
			var cv: Array = r.get("covers", [])
			var ok := false
			match quer:
				"coberto":
					ok = cv.size() >= 1 and float(cv[0][1]) > 3.0 and float(cv[0][2]) - float(cv[0][1]) > 1.19
				"ko":
					ok = bool(r.ko) and bool(r.win) and cv.size() >= 1 and str(r.get("finish", "")) == "sheet_ko" and float(r.get("t_ko", 0.0)) - float(cv[-1][1]) > 0.5
			if ok:
				au.gs._rng_ronda.seed = k
				return true
	return false


func _lutar_noite(nome: String, quer: String) -> Node:
	au._exigir(au._f10a._capuz(), nome, "o capuz fica clicável")
	var jp = await au._f10c1._ate_a_previa(nome)
	var achou := _semente_noite(quer)
	au._exigir(achou, nome, "há semente do Visitante com O LENÇOL (%s)" % quer)
	if not achou:
		return null
	var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
	au._exigir(not info.is_empty() and str(info.get("passive", "")) == "sheet" and info.has("sheet"), nome, "a luta da noite é com O LENÇOL (plano B)")
	if info.is_empty() or not info.has("sheet"):
		return null
	if jp != null:
		jp.queue_free()
		_fluxo().janela = null
	_fluxo().ronda.visible = false
	var tl = _fluxo().tela
	tl.iniciar(info)
	return tl


func _lutas_noite() -> void:
	if _quer(["f10c2_noite_voo", "f10c2_noite_pano", "f10c2_noite_afunda"]):
		_preparar_noite()
		var tl = await _lutar_noite("f10c2_noite_pano", "coberto")
		if tl != null:
			await au._f10c1._ate(func() -> bool: return tl._pre == "", 30.0)
			var cv: Dictionary = tl.luta.sheet.covers[0]
			var tc := float(cv.cover_t)
			au._exigir(tl._mundo_noite and _pano(tl) != null, "f10c2_noite_pano", "a luta é a da noite, com o pano")
			if au._quer("f10c2_noite_voo"):
				await _parar_em(tl, tc - 0.15)
				au._exigir(_pano(tl)._voo.visible, "f10c2_noite_voo", "o pano voa do ombro de trás do vulto")
				await au._ver("f10c2_noite_voo")
				tl.ativa = true
				Engine.time_scale = 1.0
			await _parar_em(tl, tc + 0.62)
			au._exigir(_pano(tl).tam in ["m", "g"], "f10c2_noite_pano", "o pano da noite mede o Visitante (tamanho %s)" % _pano(tl).tam)
			_conferir_coberto(tl, "f10c2_noite_pano")
			await au._ver("f10c2_noite_pano")
			if au._quer("f10c2_noite_afunda"):
				tl.ativa = true
				Engine.time_scale = 1.0
				var ts := _t_soco_coberto(tl.luta, tc + 0.1)
				au._exigir(ts > 0.0, "f10c2_noite_afunda", "há um soco do vulto debaixo do pano")
				if ts > 0.0:
					await _parar_em(tl, ts + 0.04)
					au._exigir(_pano(tl)._pano.frame == 3, "f10c2_noite_afunda", "o pano afunda no soco do vulto")
					await au._ver("f10c2_noite_afunda")
			_soltar(tl)
	if au._quer("f10c2_ko_noite"):
		_preparar_noite()
		var tl3 = await _lutar_noite("f10c2_ko_noite", "ko")
		if tl3 != null:
			await au._f10c1._ate(func() -> bool: return tl3._pre == "", 30.0)
			var t_ko := float(tl3.luta.result.get("t_ko", 0.0))
			await _parar_em(tl3, t_ko - 0.3)
			tl3.ativa = true
			Engine.time_scale = 1.0
			var viu: bool = await _ate(func() -> bool: return tl3._banner.visible and tl3._banner.text != "", 25.0, tl3)
			tl3.ativa = false
			Engine.time_scale = 0.05
			au._exigir(viu, "f10c2_ko_noite", "o K.O. aparece")
			au._exigir((tl3._l[1].spr as Node2D).visible and not _pano(tl3).em_cena(), "f10c2_ko_noite", "o corpo está à vista (sem pano) quando o letreiro aparece")
			await au._ver("f10c2_ko_noite")
			_soltar(tl3)


# ---------------------------------------------------------------------------------------------
# Academia: a 3ª escolha
# ---------------------------------------------------------------------------------------------

func _roster(mentores: Dictionary) -> void:
	au._f9a2._roster(mentores)


func _escolha(nome: String, mentores: Dictionary, ultima: String = "") -> Node:
	au._f9a2._preparar_escolha(true, mentores, ultima)
	_liberar_gato()
	au.gs.permanente["last_second_art"] = ultima
	return await au._f9a2._abrir_escolha(nome)


func _academia() -> void:
	if au._quer("f10c2_cartao_tres"):
		var f: Node = await _escolha("f10c2_cartao_tres", {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
		if f != null:
			au._exigir(f._tres_linhas, "f10c2_cartao_tres", "os cartões ganham a 3ª linha")
			for c in f._cartoes:
				var linhas: Array = f._seg_opcoes.get(c.id, [])
				au._exigir(linhas.size() == 4, "f10c2_cartao_tres", "NENHUMA + 3 opções no cartão %s (%d)" % [str(c.id), linhas.size()])
				var tem_capuz := false
				for o in linhas:
					if str(o.id) == "gato_preto":
						tem_capuz = true
						au._exigir(str(o.nome.text).length() > 0 and str(o.ensina.text).to_upper().contains("CAPUZ"), "f10c2_cartao_tres", "GATO PRETO / ENSINA: O CAPUZ")
				au._exigir(tem_capuz, "f10c2_cartao_tres", "o cartão %s oferece o capuz" % str(c.id))
				# as 3 linhas e o botão ESCOLHER cabem no cartão, sem se tocar
				var b: Control = c.botao
				var ult := Rect2((linhas[-1].borda as Control).position, (linhas[-1].borda as Control).size)
				au._exigir(ult.end.y + 2.0 <= b.position.y, "f10c2_cartao_tres", "a última linha (y %.0f) termina antes do botão (y %.0f)" % [ult.end.y, b.position.y])
			var painel_r: Rect2 = f.painel.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(painel_r), "f10c2_cartao_tres", "a janela cabe na tela %s" % au._fmt(painel_r))
		await au._ver("f10c2_cartao_tres")
	if au._quer("f10c2_cartao_dois"):
		var f2: Node = await _escolha("f10c2_cartao_dois", {"boxing": "ANA"})
		if f2 != null:
			au._exigir(not f2._tres_linhas, "f10c2_cartao_dois", "com 1 mentor só o cartão não cresce")
			au._exigir(f2._seg_opcoes["muay_thai"].size() == 3 and f2._seg_opcoes["boxing"].size() == 2, "f10c2_cartao_dois", "NENHUMA + 2 no Muay Thai, NENHUMA + 1 (o capuz) no Boxe")
		await au._ver("f10c2_cartao_dois")
	if au._quer("f10c2_cartao_marcado"):
		var f3: Node = await _escolha("f10c2_cartao_marcado", {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"}, "gato_preto")
		if f3 != null:
			au._exigir(str(f3._seg.get("boxing", "")) == "gato_preto", "f10c2_cartao_marcado", "O LENÇOL vem marcado (a última 2ª arte)")
		await au._ver("f10c2_cartao_marcado")


# ---------------------------------------------------------------------------------------------
# Prévia: PLANO B: O LENÇOL
# ---------------------------------------------------------------------------------------------

func _previa() -> void:
	if not au._quer("f10c2_previa"):
		return
	au._estado = "f10c2_previa"
	_preparar()
	var tipo := str(au.gs.academia.arte("boxing").passive.type)
	var achada := {}
	for a in au.gs.lutas.adversarios:
		var pv = a.get("passive", {})
		if not (pv is Dictionary and pv.get("locks", {}) is Dictionary and pv.get("locks", {}).has(tipo) and not pv.has("study") and str(a.get("league", "")) != ""):
			continue
		au.gs.local_id = str(a.get("location", "gym"))
		au.gs.indice_escada = au.gs.lutas.indice_adversario(str(a.id))
		au.gs.luta = {}
		au.gs.fight_day = 1
		au.gs.segundos_campanha = 1.0e9
		var bs := [float(a.strength), float(a.agility), float(a.endurance)]
		for esc in [0.55, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.1, 1.2]:
			au.gs.atributos = {"strength": bs[0] * esc, "agility": bs[1] * esc, "endurance": bs[2] * esc}
			var adv: Array = au.gs._luta._array_adversario(a)
			for t in au.gs.lutas.taticas:
				if achada.is_empty() and au.gs.motor_para(adv, str(t.id)) == au.gs.motor_b:
					achada = {"opp": a, "esc": esc, "tatica": str(t.id), "idx": au.gs.indice_escada, "local": au.gs.local_id}
		if not achada.is_empty():
			break
	au._exigir(not achada.is_empty(), "f10c2_previa", "há um adversário em que O LENÇOL entra como plano B")
	if achada.is_empty():
		return
	var o: Dictionary = achada.opp
	au.gs.local_id = str(achada.local)
	au.gs.indice_escada = int(achada.idx)
	au.gs.luta = {}
	au.gs.fight_day = 1
	au.gs.segundos_campanha = 1.0e9
	var esc2 := float(achada.esc)
	au.gs.atributos = {"strength": float(o.strength) * esc2, "agility": float(o.agility) * esc2, "endurance": float(o.endurance) * esc2}
	au.gs.definir_tatica(str(achada.tatica))
	var j: Node = await au._f9a2._abrir_previa("f10c2_previa")
	if j != null:
		au._f9a2._conferir_cartao_adv("f10c2_previa", j)
		au._exigir(au.gs._linhagem.plano_b_info(au.gs._luta._array_adversario(o)).get("line", "") == "PLANO B: O LENÇOL", "f10c2_previa", "a prévia diz PLANO B: O LENÇOL")
	await au._ver("f10c2_previa")


# ---------------------------------------------------------------------------------------------
# O aviso único
# ---------------------------------------------------------------------------------------------

func _avisos() -> void:
	if au._quer("f10c2_aviso_unico"):
		au._estado = "f10c2_aviso_unico"
		var f := _ficha_final()
		au._f10a._montar("temple", {"night_w1": au._f10c1._ficha(1, 0, 10, true), "night_w2": au._f10c1._ficha(1, 0, 11, true), "night_w3": au._f10c1._ficha(1, 0, 12, false), FIM: f})
		au._exigir(not au.gs.aviso_arte().is_empty(), "f10c2_aviso_unico", "quem venceu antes tem o aviso pendente")
		var j = await au._f10a._esconderijo_direto("f10c2_aviso_unico")
		if j != null:
			await au._esperar(0.5)
			var av: Node = j.get_node_or_null("AvisoArte")
			au._exigir(av != null, "f10c2_aviso_unico", "o aviso O CAPUZ APRENDEU UM JEITO abre por cima do Esconderijo")
			au._exigir(au.gs.aviso_arte().is_empty(), "f10c2_aviso_unico", "mostrou = visto: o marco foi gravado (1 vez)")
			if av != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses((av.painel as Control).get_global_rect()), "f10c2_aviso_unico", "a janela cabe na tela")
		await au._ver("f10c2_aviso_unico")
		if j != null and j.get_node_or_null("AvisoArte") != null:
			(j.get_node("AvisoArte") as Node).fechou.emit()
			await au._esperar(0.3)
		au._exigir(str(au.gs.esconderijo().get("art_notice", "")) == "" or au.gs.esconderijo().get("art_notice", {}).is_empty(), "f10c2_aviso_unico", "depois de visto o Esconderijo não traz o aviso")
		au._f10c1._fim()
	if au._quer("f10c2_premio_aviso"):
		au._estado = "f10c2_premio_aviso"
		au._f10c1._montar({}, 12, "temple")
		au._exigir(au._f10a._capuz(), "f10c2_premio_aviso", "o capuz fica clicável")
		var jp = await au._f10c1._ate_a_previa("f10c2_premio_aviso")
		au._exigir(au._f10c1._semente_para(au._f10c1._vulto(1.0), "win"), "f10c2_premio_aviso", "há semente de vitória")
		var info: Dictionary = au.gs.briga_lutar(str(au.gs.lutas.taticas[0].id))
		if jp != null:
			jp.queue_free()
			_fluxo().janela = null
		_fluxo().ronda.visible = false
		var premio: Dictionary = info.get("night_prize", {})
		au._exigir(str(premio.get("art_notice", "")) != "", "f10c2_premio_aviso", "o prêmio do FIM DA LENDA traz a linha da arte nova")
		_fluxo()._abrir_premio_briga(premio)
		await au._esperar(0.9)
		var jw = _fluxo().janela
		au._exigir(jw != null and au._eh(jw, "JanelaPremioBriga"), "f10c2_premio_aviso", "a janela do prêmio abre")
		if jw != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(jw.painel.get_global_rect()), "f10c2_premio_aviso", "a janela cabe na tela %s" % au._fmt(jw.painel.get_global_rect()))
			au._exigir(jw.painel.find_child("AvisoArte", true, false) != null, "f10c2_premio_aviso", "a linha O CAPUZ APRENDEU UM JEITO está na janela")
		await au._ver("f10c2_premio_aviso")
		au._f10c1._fim()
