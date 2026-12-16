extends RefCounted
## Estados do ui_audit.gd: Fase 10e1 (O VIGIA, o 3º do torneio secreto: "a sombra repete"). A vinheta da ronda (completa e curta), a luta (a lanterna acesa com a sombra
## subindo, o eco em pé / no chão / preso, a janela com número dourado e BATA!, o jab sem sinal, os avisos de trava), as 4 derrotas, a vitória sobre a PRENSA com o próximo
## inscrito, o prêmio (com e sem o fecho da escada), a estante com 3 troféus, a prévia com a tirinha, o cartão e o Dossiê.
## As lutas são as do motor real: a semente e o jeito de lutar são escolhidos para dar o caso. Reaproveita as ferramentas do `estados_10d1.gd` e do `estados_10d2.gd`. Usa o auditor `au`.

const NOMES := [
	"f10e1_entrada_escuro", "f10e1_entrada_ronda", "f10e1_entrada_cumprimento", "f10e1_entrada_demo_lanterna", "f10e1_entrada_demo_eco", "f10e1_entrada_nome", "f10e1_entrada_curta",
	"f10e1_luta_lanterna", "f10e1_luta_eco", "f10e1_eco_numero", "f10e1_luta_janela", "f10e1_luta_jab", "f10e1_luta_lanterna_chao", "f10e1_luta_eco_chao", "f10e1_luta_janela_chao",
	"f10e1_luta_eco_preso", "f10e1_luta_janela_preso", "f10e1_trava_td", "f10e1_trava_clinch", "f10e1_tap_out", "f10e1_ko_vigia",
	"f10e1_fim_lock", "f10e1_fim_window", "f10e1_fim_echo", "f10e1_fim_shadow",
	"f10e1_vitoria_prensa", "f10e1_premio", "f10e1_premio_fecho", "f10e1_premio_raro", "f10e1_estante",
	"f10e1_previa_anon", "f10e1_previa_nome", "f10e1_previa_planob", "f10e1_cartao",
	"f10e1_ficha_aba", "f10e1_ficha_ler",
]
const BENTO := "opp_mun_champ"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const TAT := "counter"
const F := 4.0  # o discípulo de 12T = 3T x 4 (perto da força de quem chega ao Vigia)
const FICHA := {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}

var au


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


func _d1():
	return au._f10d1


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _rodar_fase10e1() -> void:
	if not _alguma():
		return
	await _entradas()
	await _luta()
	await _eco_numero()
	await _casos()
	await _derrotas()
	await _vitorias()
	await _previas()
	await _fichas()
	Engine.time_scale = 1.0
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


# ---------------------------------------------------------------------------------------------
# Montagem e ajudas
# ---------------------------------------------------------------------------------------------

## O templo com a PRENSA vencida (o Vigia é o próximo, a luta secreta em 6 dias). `ficha` = a ficha do Vigia ({} = nunca enfrentado).
func _preparar(arte: String = "boxing", passiva: int = 1, ficha: Dictionary = {}) -> void:
	var d = _d1()
	d._preparar(arte, passiva, FICHA.duplicate())
	var gs = au.gs
	gs.permanente["secret"][CIB] = FICHA.duplicate()
	gs._escola._gravar_marco("secret_cyborg_won", {}, false)
	if not ficha.is_empty():
		gs.permanente["secret"][MES] = ficha
		gs._escola._gravar_marco("secret_master_won", {}, false)
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 3
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs._recalcular_bonus()


func _achar(pred: Callable, forcas: Array, taticas: Array, sementes: int) -> Dictionary:
	var fs: Array = []
	for f in forcas:
		fs.append(float(f) * F)
	return _d1()._achar(pred, fs, taticas, sementes)


func _pose(tl: Node) -> String:
	return str(tl._l[1].spr.nome_sprite).trim_prefix("opp_sec_mestre_")


func _camada(tl: Node) -> String:
	var sh = tl._ur._sh
	return str(sh.nome_sprite).trim_prefix("opp_sec_mestre_") if sh != null else ""


func _evs(info: Dictionary, quem: int) -> Array:
	return _d1()._evs(info, quem)


## O índice do próximo evento `kind` no estado `estado`, depois de `depois` e com folga antes do fim; o evento ou {}.
func _ev(info: Dictionary, kind: String, estado: String, depois: float = 1.0, folga: float = 1.3, idx_aviso: bool = false) -> Dictionary:
	var fim := float(info.result.get("t_end", 0.0))
	var n_abre := 0
	for e in info.mestre.events:
		var ok_idx := true
		if str(e.kind) == "open":
			ok_idx = not idx_aviso or (n_abre in info.mestre.window_text_at)
			n_abre += 1
		if str(e.kind) == kind and str(e.state) == estado and float(e.t) >= depois and float(e.t) + folga < fim and ok_idx:
			return e
	return {}


## Um golpe seu (que acerta) caiu dentro da janela que abriu em `t0` (o número sai dourado).
func _golpe_na_janela(info: Dictionary, t0: float, de: float = 0.0, ate: float = 0.5) -> float:
	for e in _evs(info, 0):
		if str(e.get("posture", "")) == "open" and str(e.type) != "dodge" and str(e.kind) not in ["crit", "counter"] and float(e.t) > t0 + de and float(e.t) < t0 + ate:
			return float(e.t)
	return -1.0


func _dourados(tl: Node) -> int:
	var n_d := 0
	for n in tl._numeros:
		if n.ativo and n._principal.get_theme_color("font_color") == load("res://ui/ui_tema.gd").Y0:
			n_d += 1
	return n_d


func _lilas(tl: Node) -> int:
	var n_l := 0
	for n in tl._numeros:
		if n.ativo and n._principal.get_theme_color("font_color") == load("res://ui/ui_tema.gd").P2:
			n_l += 1
	return n_l


## O SUPER do jogador sai entre `de` e `ate` (o letreiro dele cobriria o aviso da captura).
func _com_especial(info: Dictionary, de: float, ate: float) -> bool:
	var cont := 0  # a mesma conta da tela: o SUPER sai a cada `golpes_especial` golpes seus que acertam (a barra cai pela metade quando ele acerta)
	for e in info.events:
		if str(e.type) == "dodge" or bool(e.get("blocked", false)):
			continue
		if int(e.who) == 0:
			cont += 1
			if cont >= int(au.gs.lutas.golpes_especial) and not bool(e.ko):
				cont = 0
				if float(e.t) > de and float(e.t) < ate:
					return true
		else:
			cont /= 2
	return false


## Nenhum golpe seu perto da hora `t` (a reação dele a um golpe cobriria a pose).
func _sem_golpe_perto(info: Dictionary, t: float, antes: float = 0.35, depois: float = 0.35) -> bool:
	for e in _evs(info, 0):
		if float(e.t) > t - antes and float(e.t) < t + depois:
			return false
	return true


# ---------------------------------------------------------------------------------------------
# A vinheta da ronda
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if _quer(["f10e1_entrada_escuro", "f10e1_entrada_ronda", "f10e1_entrada_cumprimento", "f10e1_entrada_demo_lanterna", "f10e1_entrada_demo_eco", "f10e1_entrada_nome"]):
		_preparar()
		_d1()._forte(3.0e12 * F)
		var info: Dictionary = _d1()._lutar(5)
		au._exigir(bool(info.get("first_time", false)) and float(info.moment.total_s) > 4.5, "f10e1_entrada_escuro", "1ª luta: a vinheta completa (4,8 s)")
		var tl = await _d1()._iniciar(info, false)
		au._exigir(tl._pre == "urso", "f10e1_entrada_escuro", "a tela espera na vinheta (%s)" % tl._pre)
		for q in [["f10e1_entrada_escuro", 0.4], ["f10e1_entrada_ronda", 1.1], ["f10e1_entrada_cumprimento", 2.3], ["f10e1_entrada_demo_lanterna", 3.15],
				["f10e1_entrada_demo_eco", 3.85], ["f10e1_entrada_nome", 4.5]]:
			if not au._quer(q[0]):
				continue
			await _d1()._parar_pre(tl, float(q[1]))
			var vm = tl._ur
			match str(q[0]):
				"f10e1_entrada_escuro":
					au._exigir(vm._penumbra != null, q[0], "as luzes baixaram (a penumbra)")
				"f10e1_entrada_ronda":
					au._exigir(tl._l[1].spr.visible and _pose(tl) == "entrance" and tl._l[1].spr.position.x > tl._l[1].base.x + 5.0, q[0], "ele faz a ronda andando (%s, x %.0f)" % [_pose(tl), tl._l[1].spr.position.x])
				"f10e1_entrada_cumprimento":
					au._exigir(_camada(tl) in ["sombra_rise", "sombra_hold", "sombra_bow"], q[0], "a sombra se levanta e cumprimenta primeiro (%s)" % _camada(tl))
					au._exigir(vm._linha_juiz != null, q[0], "a juíza fala (FICHA: UM INSCRITO)")
				"f10e1_entrada_demo_lanterna":
					au._exigir(_pose(tl) in ["heavy", "echo_wait"], q[0], "ele acende a lanterna e bate no ar (%s)" % _pose(tl))
					au._exigir(_camada(tl) in ["sombra_hold", "sombra_rise", "sombra_bow"], q[0], "a sombra já está de pé (%s)" % _camada(tl))
				"f10e1_entrada_demo_eco":
					au._exigir(_camada(tl) == "sombra_echo", q[0], "a sombra repete o direto (%s)" % _camada(tl))
				"f10e1_entrada_nome":
					au._exigir(tl._banner.visible and tl._banner.text.contains("INSCRITO"), q[0], "o letreiro O INSCRITO Nº 14 (%s)" % tl._banner.text)
					au._exigir(_pose(tl) == "window", q[0], "ele fecha os olhos, a sombra deitou (%s | %s)" % [_pose(tl), _camada(tl)])
			await au._ver(q[0])
		_d1()._soltar(tl)
	if au._quer("f10e1_entrada_curta"):
		_preparar("boxing", 1, FICHA.duplicate())
		_d1()._forte(3.0e12 * F)
		var inf: Dictionary = _d1()._lutar(5)
		au._exigir(not bool(inf.get("first_time", true)) and float(inf.moment.total_s) < 1.5, "f10e1_entrada_curta", "a 2ª vez a vinheta é a curta (1,3 s)")
		var tl2 = await _d1()._iniciar(inf, false)
		await _d1()._parar_pre(tl2, 0.95)
		au._exigir(_pose(tl2) == "land", "f10e1_entrada_curta", "ele para e cumprimenta (%s)" % _pose(tl2))
		await au._ver("f10e1_entrada_curta")
		_d1()._soltar(tl2)


# ---------------------------------------------------------------------------------------------
# A luta: lanterna, eco, janela e jab (em pé)
# ---------------------------------------------------------------------------------------------

func _luta() -> void:
	if not _quer(["f10e1_luta_lanterna", "f10e1_luta_eco", "f10e1_luta_janela", "f10e1_luta_jab"]):
		return
	_preparar()
	var info: Dictionary = _achar(func(i: Dictionary) -> bool:
		var op := _ev(i, "open", "stand", 4.0, 1.5, true)
		if op.is_empty():
			return false
		return _golpe_na_janela(i, float(op.t), 0.1, 0.45) > 0.0 and not _ev(i, "jab", "stand", 1.0, 1.0).is_empty() and not _com_especial(i, float(op.t) - 1.5, float(op.t) + 1.2),
		[1.0, 1.4, 0.7, 2.0, 0.5], [TAT, "defensive", "aggressive"], 200)
	au._exigir(not info.is_empty(), "f10e1_luta_eco", "há uma luta com lanterna, eco, janela com golpe seu e jab em pé")
	if info.is_empty():
		return
	var tl = await _d1()._iniciar(info)
	var lt := _ev(info, "lantern", "stand", 1.0, 1.0)
	if au._quer("f10e1_luta_lanterna") and not lt.is_empty():
		await _d1()._ver_luta("f10e1_luta_lanterna", tl, float(lt.t) + 0.15, func() -> void:
			au._exigir(_pose(tl) == "heavy", "f10e1_luta_lanterna", "o quadro da lanterna acesa (%s)" % _pose(tl))
			au._exigir(_camada(tl) in ["sombra_rise", "sombra_hold"], "f10e1_luta_lanterna", "a sombra descolou do chão (%s)" % _camada(tl)))
	var op := _ev(info, "open", "stand", 4.0, 1.5, true)
	var t_eco := float(op.t)
	if au._quer("f10e1_luta_eco"):
		await _d1()._ver_luta("f10e1_luta_eco", tl, t_eco + 0.03, func() -> void:
			au._exigir(_camada(tl) == "sombra_echo", "f10e1_luta_eco", "a sombra bate (%s)" % _camada(tl))
			au._exigir(tl._ur.fase == "janela", "f10e1_luta_eco", "a janela abriu"))
	if au._quer("f10e1_luta_janela"):
		await _d1()._ver_luta("f10e1_luta_janela", tl, clampf(_golpe_na_janela(info, t_eco, 0.1, 0.45) + 0.06, t_eco + 0.14, t_eco + 0.45), func() -> void:
			au._exigir(_pose(tl) in ["window", "hit"], "f10e1_luta_janela", "olhos fechados, guarda aberta (%s)" % _pose(tl))
			au._exigir(tl.find_child("AvisoVigia", true, false) != null, "f10e1_luta_janela", "BATA! está em tela")
			au._exigir(_dourados(tl) >= 1, "f10e1_luta_janela", "os números do jogador saem dourados (%d)" % _dourados(tl)))
	var jb := _ev(info, "jab", "stand", t_eco + 0.6, 1.0)
	if au._quer("f10e1_luta_jab") and not jb.is_empty():
		await _d1()._ver_luta("f10e1_luta_jab", tl, float(jb.t) + 0.02, func() -> void:
			au._exigir(_pose(tl) in ["jab", "hit"], "f10e1_luta_jab", "o jab (%s)" % _pose(tl))
			au._exigir(_camada(tl) in ["sombra_idle", "sombra_idle_ground"], "f10e1_luta_jab", "a sombra continua deitada: o jab não tem sinal (%s)" % _camada(tl)))
	_d1()._soltar(tl)


## O eco que ACERTA (não foi esquivado): o número sai em lilás.
func _eco_numero() -> void:
	if not au._quer("f10e1_eco_numero"):
		return
	_preparar()
	var info: Dictionary = _achar(func(i: Dictionary) -> bool: return _eco_que_acerta(i) > 0.0,
		[0.7, 0.5, 1.0, 0.35, 0.25], ["defensive", "aggressive", TAT], 120)
	au._exigir(not info.is_empty(), "f10e1_eco_numero", "há uma luta em que o eco acerta em pé")
	if info.is_empty():
		return
	var te := _eco_que_acerta(info)
	var tl = await _d1()._iniciar(info)
	await _d1()._ver_luta("f10e1_eco_numero", tl, te + 0.1, func() -> void:
		au._exigir(_lilas(tl) >= 1, "f10e1_eco_numero", "o número do eco sai em lilás (%d)" % _lilas(tl))
		au._exigir(_camada(tl) in ["sombra_echo", "sombra_sink"], "f10e1_eco_numero", "a sombra acabou de bater (%s)" % _camada(tl)))
	_d1()._soltar(tl)


func _eco_que_acerta(info: Dictionary) -> float:
	var fim := float(info.result.get("t_end", 0.0))
	for e in _evs(info, 1):
		if str(e.get("bear_move", "")) == "echo" and str(e.type) != "dodge" and not bool(e.get("blocked", false)) and float(e.t) > 1.5 and float(e.t) < fim - 1.0 \
				and str(e.get("phase", "standing")) != "ground" and not bool(e.ko):
			return float(e.t)
	return -1.0


func _casos() -> void:
	# o eco e a janela no chão (jiu-jitsu) e preso (muay thai)
	for q in [["ground", "bjj", 1], ["clinch", "muay_thai", 2]]:
		var estado := str(q[0])
		var n_eco := "f10e1_luta_eco_chao" if estado == "ground" else "f10e1_luta_eco_preso"
		var n_jan := "f10e1_luta_janela_chao" if estado == "ground" else "f10e1_luta_janela_preso"
		var n_lan := "f10e1_luta_lanterna_chao"
		var quer_lan: bool = estado == "ground" and au._quer(n_lan)
		if not (au._quer(n_eco) or au._quer(n_jan) or quer_lan):
			continue
		_preparar(str(q[1]), int(q[2]))
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			var op := _ev(i, "open", estado, 2.0, 1.2)
			if op.is_empty():
				return false
			var lt := _ev(i, "lantern", estado, 1.5, 1.2)
			return not lt.is_empty() and float(lt.t) < float(op.t) and float(op.t) - float(lt.t) < 0.9,
			[1.0, 2.0, 0.5, 0.25, 4.0], [TAT, "defensive", "aggressive"], 160)
		au._exigir(not info.is_empty(), n_eco, "há uma luta com o eco %s" % estado)
		if info.is_empty():
			continue
		var tl = await _d1()._iniciar(info)
		var op := _ev(info, "open", estado, 2.0, 1.2)
		var lt := _ev(info, "lantern", estado, 1.5, 1.2)
		if quer_lan:
			await _d1()._ver_luta(n_lan, tl, float(lt.t) + 0.12, func() -> void:
				au._exigir(_camada(tl) in ["sombra_echo_ground", "sombra_echo_clinch", "sombra_idle_ground", "sombra_rise_ground", "sombra_rise_clinch", "sombra_hold_ground", "sombra_hold_clinch"], n_lan, "a sombra do chão se ergue (%s)" % _camada(tl)))
		if au._quer(n_eco):
			await _d1()._ver_luta(n_eco, tl, float(op.t) + 0.04, func() -> void:
				au._exigir(_camada(tl).begins_with("sombra_echo"), n_eco, "a sombra bate no %s (%s)" % [estado, _camada(tl)])
				au._exigir(_pose(tl).begins_with("window") or _pose(tl) in ["hit", "ground_hit", "hit_clinch", "ground_bottom_idle", "held_clinch"], n_eco, "ele fecha os olhos (%s; sem window_ground/window_clinch a faixa mais próxima)" % _pose(tl)))
		if au._quer(n_jan):
			await _d1()._ver_luta(n_jan, tl, float(op.t) + 0.3, func() -> void:
				au._exigir(tl._ur.fase == "janela", n_jan, "a janela está aberta"))
		_d1()._soltar(tl)
	# as travas: NÃO MONTA! (Por cima) e SÃO DOIS! (Clinch)
	for q in [["f10e1_trava_td", "bjj", 2, "NÃO MONTA"], ["f10e1_trava_clinch", "muay_thai", 2, "SÃO DOIS"]]:
		if not au._quer(q[0]):
			continue
		_preparar(str(q[1]), int(q[2]))
		var achou: Dictionary = _achar(func(i: Dictionary) -> bool: return _bloqueio(i) > 0.0, [1.0, 2.0, 0.5, 4.0, 0.25, 8.0], [TAT, "defensive", "aggressive"], 400)
		au._exigir(not achou.is_empty(), q[0], "há uma luta com o jeito travado")
		if achou.is_empty():
			continue
		var tb := _bloqueio(achou)
		var tl2 = await _d1()._iniciar(achou)
		await _d1()._ver_luta(q[0], tl2, tb, func() -> void:
			var av: Node = tl2.find_child("AvisoTrava", true, false)
			au._exigir(av != null, q[0], "o aviso da trava está em tela (%s)" % str(tl2._opp_pass.get("block_text", "")))
			if av != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(Rect2(av.global_position, av.size)), q[0], "o aviso da trava cabe na tela")
				au._exigir(str(tl2._opp_pass.get("block_text", "")).contains(str(q[3])), q[0], "o texto é o do Vigia (%s)" % str(tl2._opp_pass.get("block_text", ""))))
		_d1()._soltar(tl2)
	if au._quer("f10e1_tap_out"):
		var achou2: Dictionary = {}
		for cmb in [["bjj", 1], ["bjj", 2]]:
			_preparar(str(cmb[0]), int(cmb[1]))
			achou2 = _achar(func(i: Dictionary) -> bool: return str(i.result.get("finish", "")) == "submission" and bool(i.result.win), [1.0, 2.0, 4.0], [TAT, "defensive", "aggressive"], 160)
			if not achou2.is_empty():
				break
		au._exigir(not achou2.is_empty(), "f10e1_tap_out", "há uma luta que acaba em desistência")
		if not achou2.is_empty():
			var tl5 = await _d1()._iniciar(achou2)
			var t_fim := float(achou2.result.get("t_ko", achou2.result.get("t_end", 0.0)))
			await _d1()._ver_luta("f10e1_tap_out", tl5, t_fim + 0.9, func() -> void:
				var p0 := str(tl5._l[0].spr.nome_sprite)
				var p1 := str(tl5._l[1].spr.nome_sprite)
				au._exigir(p0.contains("tap_out") or p1.contains("tap_out"), "f10e1_tap_out", "alguém bate no chão (%s | %s)" % [p0, p1]))
			_d1()._soltar(tl5)
	if au._quer("f10e1_ko_vigia"):
		_preparar()
		var inf: Dictionary = _achar(func(i: Dictionary) -> bool: return bool(i.result.win) and bool(i.result.ko), [2.0, 4.0, 1.0, 0.5], [TAT, "aggressive", "defensive"], 240)
		au._exigir(not inf.is_empty(), "f10e1_ko_vigia", "há um K.O. dele")
		if not inf.is_empty():
			var tl3 = await _d1()._iniciar(inf)
			await _d1()._ver_luta("f10e1_ko_vigia", tl3, float(inf.result.get("t_ko", 0.0)) + 0.9, func() -> void:
				au._exigir(_camada(tl3) in ["sombra_idle", "sombra_idle_ground"], "f10e1_ko_vigia", "a sombra fica deitada (%s)" % _camada(tl3)))
			_d1()._soltar(tl3)


## A hora de um bloqueio da trava (golpe seu que a passiva segurou) para a captura: 0,25 s depois, longe de qualquer aviso do Vigia.
func _bloqueio(info: Dictionary) -> float:
	var fim := float(info.result.get("t_end", 0.0))
	for e in _evs(info, 0):
		if not bool(e.get("opp_block", false)) or float(e.t) < 1.0 or float(e.t) > fim - 1.0:
			continue
		var tb := float(e.t)
		var perto := false
		for rr in [5.33, 10.67]:
			if tb > float(rr) - 0.5 and tb < float(rr) + 2.0:
				perto = true  # o letreiro do round (e o nome) cobririam o aviso
		for me in info.mestre.events:
			if str(me.kind) in ["lantern", "open"] and float(me.t) > tb - 0.5 and float(me.t) < tb + 0.7:
				perto = true
		if not perto:
			return tb + 0.25
	return -1.0


# ---------------------------------------------------------------------------------------------
# As derrotas e as vitórias
# ---------------------------------------------------------------------------------------------

func _derrotas() -> void:
	for q in [["f10e1_fim_lock", "lock"], ["f10e1_fim_window", "window"], ["f10e1_fim_echo", "echo"], ["f10e1_fim_shadow", "shadow"]]:
		if not au._quer(q[0]):
			continue
		var inf: Dictionary = {}
		var combos := [["bjj", 2], ["muay_thai", 2]] if q[1] == "lock" else [["boxing", 1], ["bjj", 1], ["muay_thai", 1], ["boxing", 2]]
		for cmb in combos:
			_preparar(str(cmb[0]), int(cmb[1]))
			inf = _achar(func(i: Dictionary) -> bool: return not bool(i.result.win) and str(i.mestre.defeat_reason) == str(q[1]),
				[1.5, 1.2, 0.9, 0.7, 0.5, 0.4, 0.3, 0.25, 0.2, 0.15, 0.1, 0.05], ["defensive", "aggressive", TAT], 80)
			if not inf.is_empty():
				break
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
			var textos := ""
			for l in jf.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			au._exigir(textos.contains("SOMBRA") or textos.contains("TRAVOU"), q[0], "o motivo é o do Vigia (%s)" % textos.left(160))
		await au._ver(q[0])


func _abrir_vitoria(nome: String, resumo: Dictionary) -> void:
	await au._abrir()
	au._estado = nome
	var fl := _fluxo()
	fl._fechar_tudo()
	fl._abrir_vitoria(resumo, false)
	await au._esperar(1.0)
	var jv: Node = fl.janela
	au._exigir(jv != null and au._eh(jv, "JanelaVitoria"), nome, "a janela de vitória abre")
	if jv != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(jv.painel.get_global_rect()), nome, "a janela cabe na tela")
	await au._ver(nome)


func _vitorias() -> void:
	if au._quer("f10e1_vitoria_prensa"):
		_preparar()
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2  # a PRENSA é a próxima
		au.gs.permanente["secret"].erase(CIB)
		au.gs.fight_day = au.gs._calendario._data_da_proxima_luta()
		var info: Dictionary = _achar(func(i: Dictionary) -> bool: return bool(i.result.win), [1.0, 2.0, 4.0, 0.5], ["aggressive", "counter", "defensive"], 240)
		au._exigir(not info.is_empty(), "f10e1_vitoria_prensa", "há uma vitória sobre a PRENSA")
		if not info.is_empty():
			var resumo: Dictionary = au.gs.concluir_luta()
			au._exigir(str(resumo.get("secret_next_line", "")) != "", "f10e1_vitoria_prensa", "a vitória sobre a PRENSA traz PRÓXIMO INSCRITO… DIA n (%s)" % str(resumo.get("secret_next_line", "")))
			au._exigir(str(resumo.get("secret_close_line", "")) == "", "f10e1_vitoria_prensa", "o fecho da escada não aparece mais aqui")
			await _abrir_vitoria("f10e1_vitoria_prensa", resumo)
	for q in [["f10e1_premio", false, true], ["f10e1_premio_fecho", false, false], ["f10e1_premio_raro", true, true]]:
		if not au._quer(q[0]):
			continue
		# q[2]: o Vigia já foi vencido antes (sem a linha de fecho)
		_preparar("boxing", 1, FICHA.duplicate() if q[2] else {})
		var info2: Dictionary = _achar(func(i: Dictionary) -> bool:
			return bool(i.result.win) and bool(i.mestre.challenge_done) == bool(q[1]), [1.0, 2.0, 4.0, 0.5], [TAT, "aggressive", "defensive"], 300)
		au._exigir(not info2.is_empty(), q[0], "há uma vitória sobre o Vigia %s" % ("com o desafio" if q[1] else ""))
		if info2.is_empty():
			continue
		var resumo2: Dictionary = au.gs.concluir_luta()
		au._exigir(bool(resumo2.get("secret_won", false)), q[0], "o resumo é de vitória secreta")
		au._exigir(str(resumo2.get("secret_close_line", "")) == "" and not (resumo2.get("secret_wanted", {}) as Dictionary).is_empty(), q[0], "10e2: o fecho cedeu o lugar ao cartaz PROCURA-SE do dono")
		await _abrir_vitoria(q[0], resumo2)
	if au._quer("f10e1_estante"):
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate(), MES: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 1}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 4
		var j = await au._f10a._esconderijo_direto("f10e1_estante")
		if j != null:
			j._ir_pagina("beco")
			await au._esperar(0.5)
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			au._exigir(textos.contains("LANTERNA"), "f10e1_estante", "a prateleira lista a LANTERNA")
			au._exigir(textos.contains("PARAFUSO") and textos.contains("PERNA DE BANCO"), "f10e1_estante", "e continua com o PARAFUSO e a PERNA DE BANCO")
		await au._ver("f10e1_estante")
		au._f10a._fim()


func _abrir_previa(nome: String) -> Node:
	await au._abrir()
	au._estado = nome
	var fl := _fluxo()
	fl._fechar_tudo()
	fl.abrir_previa(false)
	await au._esperar(0.8)
	var j: Node = fl.janela
	au._exigir(j != null and au._eh(j, "JanelaPrevia"), nome, "a prévia abre")
	if j != null:
		au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), nome, "a prévia cabe na tela")
	return j


func _previas() -> void:
	for q in [["f10e1_previa_anon", {}], ["f10e1_previa_nome", FICHA]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, q[1].duplicate())
		_d1()._forte(3.0e12 * F)
		var j: Node = await _abrir_previa(q[0])
		if j != null:
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			var anon: bool = q[1].is_empty()
			au._exigir(textos.contains("O INSCRITO Nº 14") == anon, q[0], "o nome %s" % ("anônimo" if anon else "verdadeiro"))
			au._exigir(textos.contains("O VIGIA") == (not anon), q[0], "O VIGIA só depois da vitória")
			au._exigir(textos.contains("A SOMBRA REPETE"), q[0], "a passiva A SOMBRA REPETE no cartão")
			au._exigir(textos.contains("LANTERNA") and textos.contains("ECO") and textos.contains("BATA!"), q[0], "a tirinha de 3 quadros (LANTERNA / ECO / BATA!)")
			au._exigir(textos.contains("DESAFIO") or textos.contains("%"), q[0], "o desafio raro aparece no cartão dele")
		await au._ver(q[0])
	if au._quer("f10e1_previa_planob"):
		_preparar("bjj", 2)
		_d1()._forte(3.0e12 * F)
		var j3: Node = await _abrir_previa("f10e1_previa_planob")
		if j3 != null:
			var t3 := ""
			for l in j3.find_children("*", "Label", true, false):
				t3 += str(l.text) + "|"
			au._exigir(t3.contains("TRAVA") or t3.contains("POR CIMA"), "f10e1_previa_planob", "a prévia avisa da trava (%s)" % t3.left(200))
		await au._ver("f10e1_previa_planob")
	if au._quer("f10e1_cartao"):
		_preparar()
		_d1()._forte(3.0e12 * F)
		var j2: Node = await _abrir_previa("f10e1_cartao")
		if j2 != null and j2._cartao_adv != null:
			var r: Rect2 = j2._cartao_adv.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10e1_cartao", "o cartão do Vigia cabe na tela %s" % au._fmt(r))
			au._exigir(j2._cartao_adv.find_child("TirinhaQuadro3", true, false) != null, "f10e1_cartao", "a tirinha tem os 3 quadros")
		else:
			au._exigir(false, "f10e1_cartao", "o cartão dele existe")
		await au._ver("f10e1_cartao")


## A ficha do Vigia no Dossiê (aba SECRETO) depois da 1ª vitória, e a janela LER.
func _fichas() -> void:
	for q in ["f10e1_ficha_aba", "f10e1_ficha_ler"]:
		if not au._quer(q):
			continue
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate(), MES: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": 0}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 4
		var dos: Array = au.gs._secreto.dossie()
		var ids: Array = []
		for f in dos:
			ids.append(str(f.fighter))
		au._exigir(ids.has(MES), q, "o dossiê traz a ficha do Vigia (%s)" % str(ids))
		var j = await au._f10a._esconderijo_direto(q)
		if j != null:
			au._exigir(j._abas.has("secreto"), q, "a aba SECRETO existe")
			j._ir_pagina("secreto")
			await au._esperar(0.5)
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			au._exigir(textos.contains("VIGIA"), q, "a ficha do Vigia aparece na aba")
			if q == "f10e1_ficha_ler":
				j.ficha_pedida.emit(MES)
				await au._esperar(0.8)
				var fl := _fluxo()
				au._exigir(fl.janela != null and au._eh(fl.janela, "JanelaFicha"), q, "a janela da ficha abre")
				if fl.janela != null:
					var t2 := ""
					for l in fl.janela.find_children("*", "Label", true, false):
						t2 += str(l.text) + "|"
					au._exigir(t2.contains("SOMBRA") or t2.contains("VIGIA"), q, "a ficha tem o texto do Vigia (rap/headline)")
		await au._ver(q)
		au._f10a._fim()
