extends RefCounted
## Estados do ui_audit.gd: Fase 10d1 (o torneio secreto e o urso ARMANDO PARDO). As capturas Q1-Q20 do storyboard (docs/fases/fase10d1-storyboard.md §9):
## o templo (envelope e a data no mesmo quadro da chegada, a fala do Osmar, o papel, sem envelope no ponto errado, o urso treinando no canto), a entrada
## do banco (E1-E5, a curta, o nome com o letreiro), a luta (de 4, EM PÉ!, patada, aberto com número dourado, arranhão, derrubado, preso, pano alto e baixo, K.O.
## de 4 e em pé, pontos, a volta ao banco na derrota), as 4 derrotas, o prêmio (comum e raro), o troféu na estante, a prévia e o cartão.
## As lutas são as do motor real: a semente e o jeito de lutar são escolhidos para dar o caso pedido. Usa o auditor `au`.

const NOMES := [
	"f10d1_templo_chegada", "f10d1_templo_fala", "f10d1_templo_segunda", "f10d1_papel", "f10d1_templo_sem_envelope", "f10d1_templo_urso", "f10d1_templo_urso_reage",
	"f10d1_entrada_e1", "f10d1_entrada_e2", "f10d1_entrada_e3", "f10d1_entrada_e4", "f10d1_entrada_e5", "f10d1_entrada_curta", "f10d1_entrada_lutem",
	"f10d1_luta_de4", "f10d1_luta_sobe", "f10d1_luta_em_pe", "f10d1_luta_arma", "f10d1_luta_patada", "f10d1_luta_aberto", "f10d1_luta_arranha",
	"f10d1_luta_chao", "f10d1_luta_preso", "f10d1_luta_pano_alto", "f10d1_luta_pano_baixo",
	"f10d1_ko_de4", "f10d1_ko_em_pe", "f10d1_pontos", "f10d1_derrota_banco",
	"f10d1_fim_fur", "f10d1_fim_paw", "f10d1_fim_down", "f10d1_fim_claws",
	"f10d1_premio", "f10d1_premio_raro", "f10d1_estante", "f10d1_estante_raro", "f10d1_ficha_aba", "f10d1_ficha_ler",
	"f10d1_previa_anon", "f10d1_previa_nome", "f10d1_cartao",
]
const BENTO := "opp_mun_champ"
const URSO := "opp_sec_urso"
const TAT := "defensive"

var au
var _ult: Dictionary = {}
var _plano_b := false  # a luta sai pelo motor da 2ª arte (O LENÇOL)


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


func _sala() -> Node:
	return au._cena.get_node("Sala")


func _rodar_fase10d1() -> void:
	if not _alguma():
		return
	await _templo()
	await _entradas()
	await _corpo_da_luta()
	await _casos_especiais()
	await _kos_e_fins()
	await _premios()
	await _fichas()
	await _previas()
	Engine.time_scale = 1.0
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

## Linhagem no templo com o Bento vencido nesta campanha (o urso é o próximo) e a luta secreta daqui a 14 dias. `ficha` = a ficha do urso no save ({won, lost, ...}).
func _preparar(arte: String = "boxing", passiva: int = 1, ficha: Dictionary = {}, local: String = "temple", bento_vencido: bool = true) -> void:
	_plano_b = false
	au._novo_jogo()
	au._academia(arte, ["treadmill", "jump_rope", "speed_bag"], 800.0, "punching_bag", au.gs.lutas.adversarios.size())
	var gs = au.gs
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["first_regional_belt_campaign"] = 1
	gs.permanente["first_national_belt_campaign"] = 1
	gs.permanente["career_number"] = 14
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["temple_campaign"] = 3
	gs._escola._gravar_marco("temple_arrival", {}, false)
	gs._escola._gravar_marco("temple_notice_seen", {}, false)
	gs.escola["lines_seen"]["cl_primeiro_templo"] = 3
	gs._gravar_marco("garage_saved", {}, false)
	gs._gravar_marco("garage_saved_seen", {}, false)
	gs._gravar_marco("regional_league_opened", {}, false)
	if not ficha.is_empty():
		gs.permanente["secret"] = {URSO: ficha}
	gs.local_id = local
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.passiva_carreira = passiva
	gs._atualizar_passiva()
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + (1 if bento_vencido else 0)
	gs.dinheiro = 1.0e12
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs._recalcular_bonus()


func _forte(f: float = 3.0e12) -> void:
	au.gs.atributos = {"strength": f, "agility": f * 0.67, "endurance": f}


## A luta do urso com a semente e o jeito de lutar pedidos (sem o motivo em segundo plano): o mesmo caminho do `lutar()`, só que a busca fica barata.
func _lutar(seed_: int, tatica: String = TAT, so_res: bool = false) -> Dictionary:
	var gs = au.gs
	gs.tatica = tatica
	var opp: Dictionary = gs.proximo_adversario()
	var jog: Array = gs._luta._atributos_array()
	var adv: Array = gs._luta._array_adversario(opp)
	var mu = gs.motor_b if (_plano_b and gs.motor_b != null) else gs._linhagem.motor_para(adv, tatica, jog)
	var res: Dictionary = mu.lutar(jog, adv, tatica, seed_, false)
	if so_res:
		return res
	gs.luta = {"opponent": opp.id, "tactic": tatica, "seed": seed_, "player": {"strength": jog[0], "agility": jog[1], "endurance": jog[2]},
		"result": gs._luta._resultado_salvo(res)}
	if gs.motor_b != null and mu == gs.motor_b:
		gs.luta["plan_b"] = true
	gs._motivo_cache = {}
	return gs._luta.luta_atual()


## Procura uma semente (e jeito de lutar) que dê o caso: `pre` olha só o resultado do motor (barato; recebe `res`), `pred` olha a luta montada.
func _achar(pred: Callable, forcas: Array = [1.0], taticas: Array = [TAT, "aggressive", "counter"], sementes: int = 120, pre: Callable = Callable()) -> Dictionary:
	for f in forcas:
		_forte(3.0e12 * float(f))
		for tat in taticas:
			for s in range(1, sementes):
				if pre.is_valid() and not bool(pre.call(_lutar(s, str(tat), true))):
					continue
				var info := _lutar(s, str(tat))
				if pred.call(info):
					_ult = {"forca": f, "tatica": tat, "seed": s}
					return info
	return {}


func _evs(info: Dictionary, quem: int) -> Array:
	var r: Array = []
	for e in info.events:
		if int(e.who) == quem:
			r.append(e)
	return r


func _primeiro(info: Dictionary, kind: String, depois: float = 0.0) -> Dictionary:
	for e in info.bear.events:
		if str(e.kind) == kind and float(e.t) >= depois - 1.0e-9:
			return e
	return {}


## O 1º golpe dele que é a patada de verdade (sai, e não foi esquivada nem segurada) e a hora.
func _patada(info: Dictionary, que: String = "acerta") -> Dictionary:
	for e in _evs(info, 1):
		if str(e.bear_move) != "paw":
			continue
		var esq := str(e.type) == "dodge"
		match que:
			"acerta":
				if not esq and not bool(e.blocked):
					return e
			"guarda":
				if not esq and not bool(e.blocked) and str(e.kind) != "crit":
					return e
			"esquiva":
				if esq:
					return e
	return {}


func _t_aberto(info: Dictionary) -> float:
	for e in _evs(info, 0):
		if str(e.posture) == "open" and str(e.type) != "dodge":
			return float(e.t)
	return -1.0


## Abre a arena com a luta pronta. `tela` é a TelaLuta do Fluxo.
func _iniciar(info: Dictionary, pular_entrada: bool = true) -> Node:
	var guardada: Dictionary = au.gs.luta.duplicate(true)
	au.gs.luta = {}  # a cena nova conclui sozinha uma luta pendente (carga do save): a luta só entra depois dela abrir
	await au._abrir()
	au.gs.luta = guardada
	if not bool(info.get("_manual", false)):
		info = au.gs._luta.luta_atual()
	var fl := _fluxo()
	if fl.ronda != null:
		fl.ronda.visible = false
	var tl = fl.tela
	tl.iniciar(info)
	if pular_entrada and tl._pre == "urso":
		tl._ur._terminar_entrada()
		tl._pre_t = 0.0
	return tl


## Corre a luta até o relógio dela chegar em `alvo` (devagar nos últimos 0,4 s) e PARA.
func _parar_em(tl: Node, alvo: float) -> bool:
	Engine.time_scale = 1.0
	tl.ativa = true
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


func _urso(tl: Node):
	return tl._ur


func _pose(tl: Node) -> String:
	return str(tl._l[1].spr.nome_sprite).trim_prefix("opp_sec_urso_")


func _ver_luta(nome: String, tl: Node, alvo: float, conferir: Callable = Callable()) -> void:
	var ok: bool = await _parar_em(tl, alvo)
	au._exigir(ok, nome, "a luta chegou em %.2f (relógio %.2f)" % [alvo, tl._clock])
	if conferir.is_valid():
		conferir.call()
	await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# A luta de 4 patas, EM PÉ!, a patada, o aberto, o arranhão
# ---------------------------------------------------------------------------------------------

func _corpo_da_luta() -> void:
	if not _quer(["f10d1_luta_de4", "f10d1_luta_sobe", "f10d1_luta_em_pe", "f10d1_luta_arma", "f10d1_luta_patada", "f10d1_luta_aberto", "f10d1_luta_arranha",
			"f10d1_luta_sem_texto"]):
		return
	_preparar()
	var info := _achar(func(i: Dictionary) -> bool:
		var p := _patada(i)
		var s := _primeiro(i, "stand")
		return not p.is_empty() and not s.is_empty() and _t_aberto(i) > 0.0 and float(p.t) < _t_aberto(i) and float(s.t) < 2.5 and not _primeiro(i, "claw", float(p.t) + 1.0).is_empty() and bool(i.result.win))
	au._exigir(not info.is_empty(), "f10d1_luta_de4", "há uma luta com subida, patada que acerta, janela aberta e arranhão")
	if info.is_empty():
		return
	var stand := _primeiro(info, "stand")
	var tp := float(stand.until)
	var p := _patada(info)
	var tl = await _iniciar(info)
	if au._quer("f10d1_luta_de4"):
		await _ver_luta("f10d1_luta_de4", tl, maxf(0.3, float(stand.t) - 0.3), func() -> void:
			au._exigir(_pose(tl) == "idle" and _urso(tl).fase == "de4", "f10d1_luta_de4", "guarda de 4 (pose %s)" % _pose(tl))
			au._exigir(tl.find_child("AvisoUrso", true, false) == null, "f10d1_luta_de4", "nenhum aviso em tela"))
	if au._quer("f10d1_luta_sobe"):
		await _ver_luta("f10d1_luta_sobe", tl, float(stand.t) + 0.1, func() -> void:
			au._exigir(_urso(tl).fase == "stand", "f10d1_luta_sobe", "ele levantou (S1)"))
	if au._quer("f10d1_luta_em_pe"):
		await _ver_luta("f10d1_luta_em_pe", tl, float(stand.t) + 0.45, func() -> void:
			au._exigir(_pose(tl) in ["stand", "hit_stand"], "f10d1_luta_em_pe", "em pé (pose %s)" % _pose(tl))
			var av: Control = tl.find_child("AvisoUrso", true, false)
			au._exigir(av != null, "f10d1_luta_em_pe", "o aviso EM PÉ! está em tela")
			if av != null:
				var r := av.get_global_rect()
				au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10d1_luta_em_pe", "o aviso cabe na tela %s" % au._fmt(r))
				au._exigir(r.position.y >= 49.0, "f10d1_luta_em_pe", "o aviso não encosta no HUD de cima (y %.0f)" % r.position.y))
	if au._quer("f10d1_luta_arma"):
		await _ver_luta("f10d1_luta_arma", tl, tp - 0.08, func() -> void:
			au._exigir(_pose(tl) in ["arm", "heavy"], "f10d1_luta_arma", "o braço vai para trás (%s)" % _pose(tl)))
	if au._quer("f10d1_luta_patada"):
		await _ver_luta("f10d1_luta_patada", tl, float(p.t) + 0.14, func() -> void:
			au._exigir(_pose(tl) == "heavy", "f10d1_luta_patada", "a patada (%s)" % _pose(tl)))
	var ta := _t_aberto(info)
	if au._quer("f10d1_luta_aberto") and ta > 0.0:
		await _ver_luta("f10d1_luta_aberto", tl, ta + 0.2, func() -> void:
			au._exigir(_urso(tl).fase == "open", "f10d1_luta_aberto", "ele está aberto (cabeça baixa)")
			var n_dourado := 0
			for n in tl._numeros:
				if n.ativo and n._principal.get_theme_color("font_color") == load("res://ui/ui_tema.gd").Y0:
					n_dourado += 1
			au._exigir(n_dourado >= 1, "f10d1_luta_aberto", "há número dourado em tela (%d)" % n_dourado))
	var c := _primeiro(info, "claw", float(p.t) + 1.0)
	if au._quer("f10d1_luta_arranha") and not c.is_empty():
		await _ver_luta("f10d1_luta_arranha", tl, float(c.t) + 0.1, func() -> void:
			au._exigir(_pose(tl) in ["jab"] and _urso(tl).fase == "de4", "f10d1_luta_arranha", "o arranhão sai de 4 (%s)" % _pose(tl)))
	_soltar(tl)


# ---------------------------------------------------------------------------------------------
# A entrada do banco
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if not _quer(["f10d1_entrada_e1", "f10d1_entrada_e2", "f10d1_entrada_e3", "f10d1_entrada_e4", "f10d1_entrada_e5", "f10d1_entrada_lutem"]):
		return
	_preparar()
	_forte()
	var info := _lutar(5)
	au._exigir(bool(info.get("first_time", false)) and float(info.moment.total_s) > 3.0, "f10d1_entrada_e1", "1ª luta: a vinheta completa (3,6 s)")
	var tl = await _iniciar(info, false)
	au._exigir(tl._pre == "urso", "f10d1_entrada_e1", "a tela espera na vinheta do urso (%s)" % tl._pre)
	for q in [["f10d1_entrada_e1", 0.6], ["f10d1_entrada_e2", 1.3], ["f10d1_entrada_e3", 1.9], ["f10d1_entrada_e4", 2.4], ["f10d1_entrada_e5", 3.2]]:
		if not au._quer(q[0]):
			continue
		await _parar_pre(tl, float(q[1]))
		await au._ver(q[0])
	if au._quer("f10d1_entrada_lutem"):
		tl._ur._terminar_entrada()
		tl.ativa = true
		Engine.time_scale = 1.0
		await _parar_em(tl, 0.0)
		au._exigir(_pose(tl) in ["idle", "walk", "bench_rise"], "f10d1_entrada_lutem", "no sino ele sai dos destroços direto para 4 patas (%s)" % _pose(tl))
		au._exigir(_pose(tl) != "stand", "f10d1_entrada_lutem", "nunca em pé no sino")
		await au._ver("f10d1_entrada_lutem")
	_soltar(tl)


## Avança o relógio da vinheta até `seg` e para (o relógio da luta fica parado em -intro_seconds durante ela).
func _parar_pre(tl: Node, seg: float) -> void:
	Engine.time_scale = 1.0
	tl.ativa = true
	while tl._ur._pt < seg - 0.3 and tl._pre == "urso":
		await au.process_frame
	Engine.time_scale = 0.2
	while tl._ur._pt < seg and tl._pre == "urso":
		await au.process_frame
	tl.ativa = false
	Engine.time_scale = 0.05


## O 1º `paw_lost` dele com a causa pedida (ground | clinch | cover).
func _perda(info: Dictionary, causa: String) -> Dictionary:
	for e in info.bear.events:
		if str(e.kind) == "paw_lost" and str(e.get("cause", "")) == causa:
			return e
	return {}


func _em_pe_em(info: Dictionary, tt: float) -> bool:
	for e in info.bear.events:
		if str(e.kind) == "stand" and float(e.t) <= tt and tt < float(e.get("until", 0.0)):
			return true
	return false


func _casos_especiais() -> void:
	if _quer(["f10d1_luta_chao", "f10d1_luta_preso"]):
		for q in [["f10d1_luta_chao", "ground"], ["f10d1_luta_preso", "clinch"]]:
			if not au._quer(q[0]):
				continue
			_preparar("bjj" if q[1] == "ground" else "muay_thai", 1 if q[1] == "ground" else 2)
			var info := _achar(func(i: Dictionary) -> bool: return not _perda(i, str(q[1])).is_empty(), [1.0, 0.3, 0.1], [TAT, "aggressive", "counter"], 160)
			if info.is_empty():
				_diagnostico()
			au._exigir(not info.is_empty(), q[0], "há uma luta com a patada perdida por %s" % q[1])
			if info.is_empty():
				continue
			var pe := _perda(info, str(q[1]))
			var tl = await _iniciar(info)
			await _ver_luta(q[0], tl, float(pe.t) + 0.35)
			_soltar(tl)
	if _quer(["f10d1_luta_pano_alto", "f10d1_luta_pano_baixo"]):
		_preparar_pano()
		for q in [["f10d1_luta_pano_alto", true], ["f10d1_luta_pano_baixo", false]]:
			if not au._quer(q[0]):
				continue
			var alto: bool = q[1]
			var info := _achar(func(i: Dictionary) -> bool:
				if not i.has("sheet") or i.sheet.covers.is_empty():
					return false
				var cv: Dictionary = i.sheet.covers[0]
				return not _em_pe_em(i, float(cv.cover_t) - 0.3) and float(cv.cover_t) > 2.5 and float(cv.end_t) < float(i.result.get("t_end", 0.0)) - 0.8,
				[0.5, 0.3, 0.2, 0.15, 0.12, 0.8, 0.4], [TAT, "aggressive", "counter"], 400)
			au._exigir(not info.is_empty(), q[0], "há uma luta com o lençol cobrindo o urso")
			if alto and not info.is_empty():
				# o motor quase nunca põe o pano a cair com ele em pé: a subida é posta à mão (só a apresentação) para ver o pano alto
				var ct := float(info.sheet.covers[0].cover_t)
				var ev: Array = (info.bear.events as Array).filter(func(x: Dictionary) -> bool: return float(x.t) < ct - 1.6 or float(x.t) > ct + 1.6)
				ev.append({"t": ct - 0.6, "kind": "stand", "until": ct + 0.4, "dur": 1.0})
				ev.append({"t": ct + 0.4, "kind": "paw_lost", "cause": "cover", "from": ct - 0.6})
				ev.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.t) < float(b.t))
				info.bear["events"] = ev
				info["_manual"] = true
			if info.is_empty():
				continue
			var tl = await _iniciar(info)
			var cv: Dictionary = info.sheet.covers[0]
			await _ver_luta(q[0], tl, float(cv.cover_t) + (-0.09 if alto else 0.6), func() -> void:
				au._exigir(tl._pn != null and (tl._pn.em_cena() or alto), q[0], "o pano está em cena")
				au._exigir(str(tl._pn._pano.nome_sprite).ends_with("alto") == alto, q[0], "o pano é o %s (%s)" % ["alto" if alto else "baixo", str(tl._pn._pano.nome_sprite)]))
			_soltar(tl)


## O Templo com O LENÇOL como 2ª arte e o urso como o próximo.
func _preparar_pano() -> void:
	au._f10c2._preparar()
	_plano_b = true
	var gs = au.gs
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 1
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs.dinheiro = 1.0e12


func _ko_em(info: Dictionary) -> float:
	return float(info.result.get("t_ko", 0.0))


func _kos_e_fins() -> void:
	if _quer(["f10d1_ko_de4", "f10d1_ko_em_pe", "f10d1_pontos"]):
		_preparar()
		for q in [["f10d1_ko_de4", 0], ["f10d1_ko_em_pe", 1], ["f10d1_pontos", 2]]:
			if not au._quer(q[0]):
				continue
			var modo: int = q[1]
			var info := _achar(func(i: Dictionary) -> bool:
				var r: Dictionary = i.result
				if not bool(r.win):
					return false
				if modo == 2:
					return not bool(r.ko)
				return bool(r.ko) and _ko_em(i) > 3.0 and _em_pe_em(i, _ko_em(i) - 0.05) == (modo == 1),
				[1.0, 0.5, 2.0], [TAT, "aggressive", "counter"], 160)
			au._exigir(not info.is_empty(), q[0], "há uma luta para o caso %s" % q[0])
			if info.is_empty():
				continue
			var tl = await _iniciar(info)
			var alvo := (_ko_em(info) + 0.9) if modo < 2 else (float(info.result.get("t_end", 0.0)) + 0.3)
			await _ver_luta(q[0], tl, alvo)
			_soltar(tl)
	if au._quer("f10d1_derrota_banco"):
		_preparar()
		var info := _achar(func(i: Dictionary) -> bool: return not bool(i.result.win), [0.02, 0.05, 0.1], [TAT], 40)
		au._exigir(not info.is_empty(), "f10d1_derrota_banco", "há uma derrota")
		if not info.is_empty():
			var tl = await _iniciar(info)
			await _ver_luta("f10d1_derrota_banco", tl, float(info.result.get("t_end", 0.0)) + 1.3)
			_soltar(tl)
	for q in [["f10d1_fim_fur", "fur"], ["f10d1_fim_paw", "paw"], ["f10d1_fim_down", "down"], ["f10d1_fim_claws", "claws"]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing" if q[1] == "fur" else "bjj", 1)  # o pelo trava a Mão Rápida e a Canela; o jiu-jitsu passa e mostra as outras 3 notas
		var inf := _achar(func(i: Dictionary) -> bool: return not bool(i.result.win) and str(i.bear.defeat_reason) == str(q[1]),
			[0.9, 0.7, 0.5, 0.4, 0.3, 0.25, 0.2, 0.15, 0.1, 0.05], [TAT, "aggressive", "counter"], 120)
		au._exigir(not inf.is_empty(), q[0], "há uma derrota pelo motivo %s" % q[1])
		if inf.is_empty():
			continue
		au.gs.aguardar_motivo()
		au.gs.concluir_luta()
		await au._abrir()
		au._estado = q[0]
		await au._esperar(0.8)
		var jf: Node = _fluxo().janela
		au._exigir(jf != null and au._eh(jf, "JanelaFim"), q[0], "a tela de fim abre")
		if jf != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(jf.painel.get_global_rect()), q[0], "a tela cabe na janela")
		await au._ver(q[0])
	if au._quer("f10d1_entrada_curta"):
		_preparar("boxing", 1, {"won": 1, "lost": 0})
		_forte()
		var info := _lutar(5)
		au._exigir(not bool(info.get("first_time", true)), "f10d1_entrada_curta", "a 2ª vez a vinheta é a curta")
		var tl = await _iniciar(info, false)
		await _parar_pre(tl, 0.9)
		await au._ver("f10d1_entrada_curta")
		_soltar(tl)


## Vence a luta (semente achada) com o urso como o próximo e devolve o resumo de `concluir_luta()`; `raro` = com o desafio cumprido (sem patada).
func _vencer(raro: bool) -> Dictionary:
	var info := _achar(func(i: Dictionary) -> bool:
		return bool(i.result.win) and bool(i.bear.challenge_done) == raro, [1.0, 0.5, 2.0, 4.0], [TAT, "aggressive", "counter"], 120)
	if info.is_empty():
		return {}
	return au.gs.concluir_luta()


func _premios() -> void:
	for q in [["f10d1_premio", false], ["f10d1_premio_raro", true]]:
		if not au._quer(q[0]):
			continue
		_preparar()
		var resumo := _vencer(q[1])
		au._exigir(not resumo.is_empty() and bool(resumo.get("secret_won", false)), q[0], "há uma vitória sobre o urso %s" % ("com o desafio" if q[1] else ""))
		if resumo.is_empty():
			continue
		au._exigir(bool(resumo.secret_trophy.rare) == q[1], q[0], "o troféu é o %s" % ("assinado" if q[1] else "comum"))
		await au._abrir()
		au._estado = q[0]
		var fl := _fluxo()
		fl._fechar_tudo()
		fl._abrir_vitoria(resumo, false)
		await au._esperar(1.0)
		var jv: Node = fl.janela
		au._exigir(jv != null and au._eh(jv, "JanelaVitoria"), q[0], "a janela de vitória abre")
		if jv != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(jv.painel.get_global_rect()), q[0], "a janela cabe na tela")
		await au._ver(q[0])
	for q in [["f10d1_estante", 0], ["f10d1_estante_raro", 1]]:
		if not au._quer(q[0]):
			continue
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": q[1]}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2
		var j = await au._f10a._esconderijo_direto(q[0])
		if j != null:
			j._ir_pagina("beco")
			await au._esperar(0.5)
			var achou := false
			for l in j.find_children("*", "Label", true, false):
				if str(l.text).contains("PERNA DE BANCO"):
					achou = true
			au._exigir(achou, q[0], "a prateleira lista a PERNA DE BANCO")
		await au._ver(q[0])
		au._f10a._fim()


## B2: a aba NÃO CONSTA do Esconderijo com a ficha do urso (só depois da 1ª vitória) e a janela LER.
func _fichas() -> void:
	for q in ["f10d1_ficha_aba", "f10d1_ficha_ler"]:
		if not au._quer(q):
			continue
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2
		var j = await au._f10a._esconderijo_direto(q)
		if j != null:
			au._exigir(j._abas.has("secreto"), q, "a aba NÃO CONSTA existe com o urso vencido")
			j._ir_pagina("secreto")
			await au._esperar(0.5)
			if q == "f10d1_ficha_ler":
				j.ficha_pedida.emit(URSO)
				await au._esperar(0.8)
				var fl := _fluxo()
				au._exigir(fl.janela != null and au._eh(fl.janela, "JanelaFicha"), q, "a janela da ficha abre")
		await au._ver(q)
		au._f10a._fim()


func _previas() -> void:
	for q in [["f10d1_previa_anon", {}], ["f10d1_previa_nome", {"won": 1, "lost": 0, "first_win_campaign": 1}]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, q[1])
		_forte()
		await au._abrir()
		au._estado = q[0]
		var fl := _fluxo()
		fl._fechar_tudo()
		fl.abrir_previa(false)
		await au._esperar(0.8)
		var j: Node = fl.janela
		au._exigir(j != null and au._eh(j, "JanelaPrevia"), q[0], "a prévia abre")
		if j != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), q[0], "a prévia cabe na tela")
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			var anon: bool = q[1].is_empty()
			au._exigir(textos.contains("O INSCRITO Nº 12") == anon, q[0], "o nome %s" % ("anônimo" if anon else "verdadeiro"))
			au._exigir(textos.contains("ARMANDO PARDO") == (not anon), q[0], "ARMANDO PARDO só depois da vitória")
			au._exigir(textos.contains("DESAFIO") or textos.contains("%"), q[0], "o desafio raro aparece no cartão dele")
		await au._ver(q[0])
	if au._quer("f10d1_cartao"):
		_preparar()
		_forte()
		await au._abrir()
		au._estado = "f10d1_cartao"
		var fl2 := _fluxo()
		fl2._fechar_tudo()
		fl2.abrir_previa(false)
		await au._esperar(0.8)
		var j2: Node = fl2.janela
		if j2 != null and j2._cartao_adv != null:
			var r: Rect2 = j2._cartao_adv.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10d1_cartao", "o cartão do urso cabe na tela %s" % au._fmt(r))
		else:
			au._exigir(false, "f10d1_cartao", "o cartão dele existe")
		await au._ver("f10d1_cartao")


func _templo() -> void:
	if not _quer(["f10d1_templo_chegada", "f10d1_templo_fala", "f10d1_templo_segunda", "f10d1_papel", "f10d1_templo_sem_envelope", "f10d1_templo_urso", "f10d1_templo_urso_reage"]):
		return
	if au._quer("f10d1_templo_chegada") or au._quer("f10d1_templo_fala") or au._quer("f10d1_papel"):
		_preparar()
		au.gs._secreto.ao_mudar_para("temple")
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		au._estado = "f10d1_templo_chegada"
		await au._esperar(0.45)  # o 1º brilho de 1 px do selo (0,30 a 0,45 s)
		var cen = _sala()._cenario
		au._exigir(cen._env_visivel and not cen._env_sprites.is_empty(), "f10d1_templo_chegada", "o envelope está na alça da mala")
		au._exigir(_sala()._convite_rect().size != Vector2.ZERO, "f10d1_templo_chegada", "o envelope tem a área de clique")
		au._exigir(au.gs.estado_templo_secreto().envelope, "f10d1_templo_chegada", "o estado diz que há envelope")
		if au._quer("f10d1_templo_chegada"):
			await au._ver("f10d1_templo_chegada")
		if au._quer("f10d1_templo_fala"):
			au.gs.baloes_escondidos = false
			for _k in 60:
				au.gs.tick(0.5)
				if au.gs.tem_balao():
					break
			await au._esperar(0.5)
			au._estado = "f10d1_templo_fala"
			au._exigir(au.gs.tem_balao(), "f10d1_templo_fala", "a fala do Osmar sobre o convite sai")
			await au._ver("f10d1_templo_fala")
		if au._quer("f10d1_papel"):
			var fl := _fluxo()
			fl._fechar_tudo()
			_sala().convite_clicado.emit()
			await au._esperar(0.8)
			au._estado = "f10d1_papel"
			var j: Node = fl.janela
			au._exigir(j != null and au._eh(j, "JanelaConviteSecreto"), "f10d1_papel", "clicar no envelope abre o papel")
			if j != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), "f10d1_papel", "o papel cabe na tela")
			await au._ver("f10d1_papel")
	if au._quer("f10d1_templo_segunda"):
		_preparar()
		au.gs._secreto.ao_mudar_para("temple")
		au.gs._secreto.fala_pendente = false
		au.gs.escola["lines_seen"]["cl_torneio_secreto"] = 3
		await au._abrir()
		_sala()._cenario.forcar("night", 0)
		await au._esperar(1.2)
		au._estado = "f10d1_templo_segunda"
		au._exigir(not _sala()._cenario._env_brilha, "f10d1_templo_segunda", "a partir da 2ª vez o envelope não brilha")
		await au._ver("f10d1_templo_segunda")
	if au._quer("f10d1_templo_sem_envelope"):
		_preparar("boxing", 1, {"won": 1, "lost": 0, "first_win_campaign": 1})
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		await au._esperar(0.5)
		au._estado = "f10d1_templo_sem_envelope"
		au._exigir(not _sala()._cenario._env_visivel, "f10d1_templo_sem_envelope", "depois da vitória o envelope some")
		await au._ver("f10d1_templo_sem_envelope")
	if au._quer("f10d1_templo_urso") or au._quer("f10d1_templo_urso_reage"):
		_preparar("boxing", 1, {"won": 1, "lost": 0, "first_win_campaign": 1})
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		await au._esperar(0.6)
		au._estado = "f10d1_templo_urso"
		var sa = _sala()
		au._exigir(sa._urso_parc != null and sa._urso_parc.visible, "f10d1_templo_urso", "o urso treina no canto do templo")
		if sa._urso_parc != null and sa._urso_parc.visible:
			var rr: Rect2 = sa._urso_rect
			au._exigir(Rect2(0, 0, 640, 360).encloses(rr), "f10d1_templo_urso", "o urso cabe na tela %s" % au._fmt(rr))
		au._exigir(sa._texto_objeto_templo(sa._urso_rect.get_center()) != "", "f10d1_templo_urso", "o hover do urso tem texto")
		if au._quer("f10d1_templo_urso"):
			await au._ver("f10d1_templo_urso")
		if au._quer("f10d1_templo_urso_reage"):
			sa._urso_reage()
			var antes: float = sa._urso_ultimo
			sa._urso_reage()
			au._exigir(sa._urso_ultimo == antes, "f10d1_templo_urso_reage", "uma 2ª reação em menos de 1,5 s é ignorada")
			await au._esperar(0.12)
			au._estado = "f10d1_templo_urso_reage"
			au._exigir(str(sa._urso_parc.nome_sprite) == "bear_partner_react", "f10d1_templo_urso_reage", "o urso reage ao crítico")
			await au._ver("f10d1_templo_urso_reage")


func _diagnostico() -> void:
	var gs = au.gs
	var cont := {}
	_forte(3.0e12 * 0.2)
	for s in range(1, 60):
		var i := _lutar(s, TAT)
		var k := "%s|%s" % [str(gs.motor.passiva.get("type", "?")), str(gs.motor_b.passiva.get("type", "?")) if gs.motor_b != null else "-"]
		k += "|sheet=%s covers=%d win=%s" % [str(i.has("sheet")), (i.sheet.covers.size() if i.has("sheet") else -1), str(i.result.win)]
		for e in i.bear.events:
			k += "|" + str(e.kind) + str(e.get("cause", ""))
		cont[k] = int(cont.get(k, 0)) + 1
	print("DBG diag arte=%s passiva=%d plano_b=%s: %s" % [gs.arte_id, gs.passiva_carreira, str(gs.motor_b != null), str(cont)])
