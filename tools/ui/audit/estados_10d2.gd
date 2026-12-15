extends RefCounted
## Estados do ui_audit.gd: Fase 10d2 (A PRENSA, o ciborgue do torneio secreto). A vinheta do teto (completa e curta), a luta (o tique em pé e no chão, o emperra
## em pé, no chão e preso, a janela com número dourado, o "plim", NÃO DOBRA!/TRAVOU!, K.O. dentro da janela, o pano), as 4 derrotas, o prêmio (com e sem fecho da 10d),
## a chegada na vitória do urso, a estante com 2 troféus, a prévia e o cartão. As lutas são as do motor real: a semente e o jeito de lutar são escolhidos para dar o caso.
## Reaproveita as ferramentas do `estados_10d1.gd` (montagem do templo, busca de semente, parar o relógio da luta). Usa o auditor `au`.

const NOMES := [
	"f10d2_entrada_escuro", "f10d2_entrada_queda", "f10d2_entrada_pouso", "f10d2_entrada_trava", "f10d2_entrada_tapa", "f10d2_entrada_nome", "f10d2_entrada_curta",
	"f10d2_luta_tique", "f10d2_luta_tique_chao", "f10d2_luta_emperra", "f10d2_luta_tapa", "f10d2_luta_plim",
	"f10d2_luta_emperra_chao", "f10d2_luta_emperra_preso", "f10d2_trava_sub", "f10d2_trava_contra", "f10d2_trava_junto", "f10d2_tap_out",
	"f10d2_ko_aberto", "f10d2_luta_pano",
	"f10d2_fim_metal", "f10d2_fim_jam", "f10d2_fim_tick", "f10d2_fim_gears",
	"f10d2_vitoria_urso", "f10d2_premio", "f10d2_premio_fecho", "f10d2_premio_raro", "f10d2_estante",
	"f10d2_previa_anon", "f10d2_previa_nome", "f10d2_cartao",
	"f10d2_ficha_aba", "f10d2_ficha_ler",
]
const BENTO := "opp_mun_champ"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const TAT := "aggressive"
const F := 4.0  # o discípulo de 12T (a força da PRENSA) = 3T x 4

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


func _rodar_fase10d2() -> void:
	if not _alguma():
		return
	await _entradas()
	await _luta()
	await _casos()
	await _derrotas()
	await _vitorias()
	await _previas()
	await _fichas()
	Engine.time_scale = 1.0
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

## O templo com o urso vencido (a PRENSA é a próxima, a luta secreta em 8 dias). `ficha` = a ficha da PRENSA ({} = nunca enfrentada).
func _preparar(arte: String = "boxing", passiva: int = 1, ficha: Dictionary = {}) -> void:
	var d = _d1()
	d._preparar(arte, passiva, {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0})
	var gs = au.gs
	if not ficha.is_empty():
		gs.permanente["secret"][CIB] = ficha
		gs._escola._gravar_marco("secret_cyborg_won", {}, false)
	gs.indice_escada = gs.lutas.indice_adversario(BENTO) + 2
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs._recalcular_bonus()


## A busca de semente do 10d1 com as forças em múltiplos do discípulo de 12T (a força da PRENSA).
func _achar(pred: Callable, forcas: Array, taticas: Array, sementes: int) -> Dictionary:
	var fs: Array = []
	for f in forcas:
		fs.append(float(f) * F)
	return _d1()._achar(pred, fs, taticas, sementes)


func _forca(m: float = 1.0) -> void:
	_d1()._forte(3.0e12 * F * m)


func _pose(tl: Node) -> String:
	return str(tl._l[1].spr.nome_sprite).trim_prefix("opp_sec_ciborgue_")


func _quadro(tl: Node) -> int:
	return int(tl._l[1].spr.frame)


func _evs(info: Dictionary, quem: int) -> Array:
	return _d1()._evs(info, quem)


func _jam(info: Dictionary, estado: String = "stand", depois: float = 1.5) -> Dictionary:
	var fim := float(info.result.get("t_end", 0.0))
	for e in info.cyborg.events:
		if str(e.kind) == "jam" and str(e.state) == estado and float(e.t) >= depois and float(e.t) + 1.2 < fim:
			return e
	return {}


## Um golpe seu (que acerta) caiu dentro da janela do emperra que começou em `t0` (o número sai dourado).
func _golpe_na_janela(info: Dictionary, t0: float, de: float = 0.0, ate: float = 0.9) -> float:
	for e in _evs(info, 0):
		if str(e.get("posture", "")) == "open" and str(e.type) != "dodge" and str(e.kind) not in ["crit", "counter"] and float(e.t) > t0 + de and float(e.t) < t0 + ate:
			return float(e.t)
	return -1.0


func _tique(info: Dictionary, estado: String, depois: float = 2.0) -> Dictionary:
	for e in info.cyborg.events:
		if str(e.kind) == "tick" and str(e.state) == estado and float(e.t) >= depois and float(e.t) < float(info.result.get("t_end", 0.0)) - 0.5 and _sem_golpe_perto(info, float(e.t)):
			return e
	return {}


## Nenhum golpe seu perto da hora `t` (a reação dele a um golpe cobriria a pose do tique).
func _sem_golpe_perto(info: Dictionary, t: float) -> bool:
	for e in _evs(info, 0):
		if absf(float(e.t) - t) < 0.35:
			return false
	return true


## Um tique no chão com a queda já longe (a pose de chão já assentou: ≥ 1,2 s depois do último golpe seu que levou ao chão).
func _tique_chao(info: Dictionary) -> Dictionary:
	var t_chao := -9.0
	for e in info.events:
		if str(e.get("phase_after", "standing")) == "ground" and float(e.t) > t_chao:
			if t_chao < 0.0 or str(e.get("phase", "standing")) != "ground":
				t_chao = float(e.t)
	for e in info.cyborg.events:
		if str(e.kind) == "tick" and str(e.state) == "ground" and t_chao > 0.0 and float(e.t) > t_chao + 1.2 and float(e.t) < float(info.result.get("t_end", 0.0)) - 0.5:
			return e
	return {}


## A hora de um bloqueio da trava (golpe seu que a passiva segurou) para a captura. `junto` = o EMPERROU! começa 0,3 a 0,6 s depois (os dois avisos na tela ao mesmo tempo);
## senão, nenhum emperra por perto (o aviso da trava sozinho). Devolve a hora da captura (0,25 s depois do bloqueio, ou 0,1 s depois do EMPERROU!) ou -1.
func _bloqueio(info: Dictionary, junto: bool) -> float:
	var fim := float(info.result.get("t_end", 0.0))
	for e in _evs(info, 0):
		if not bool(e.get("opp_block", false)) or float(e.t) < 1.0 or float(e.t) > fim - 1.0:
			continue
		var tb := float(e.t)
		var jam_depois := -1.0
		var jam_perto := false
		for je in info.cyborg.events:
			if str(je.kind) != "jam":
				continue
			if float(je.t) > tb + 0.3 and float(je.t) < tb + 0.6:
				jam_depois = float(je.t)
			if float(je.t) > tb - 0.8 and float(je.t) < tb + 0.9:
				jam_perto = true
		if junto and jam_depois > 0.0:
			return jam_depois + 0.03
		if not junto and not jam_perto:
			return tb + 0.25
	return -1.0


func _dourados(tl: Node) -> int:
	var n_d := 0
	for n in tl._numeros:
		if n.ativo and n._principal.get_theme_color("font_color") == load("res://ui/ui_tema.gd").Y0:
			n_d += 1
	return n_d


# ---------------------------------------------------------------------------------------------
# A entrada do teto
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if _quer(["f10d2_entrada_escuro", "f10d2_entrada_queda", "f10d2_entrada_pouso", "f10d2_entrada_trava", "f10d2_entrada_tapa", "f10d2_entrada_nome"]):
		_preparar()
		_forca()
		var info: Dictionary = _d1()._lutar(5)
		au._exigir(bool(info.get("first_time", false)) and float(info.moment.total_s) > 3.5, "f10d2_entrada_escuro", "1ª luta: a vinheta completa (4,0 s)")
		var tl = await _d1()._iniciar(info, false)
		au._exigir(tl._pre == "urso", "f10d2_entrada_escuro", "a tela espera na vinheta (%s)" % tl._pre)
		for q in [["f10d2_entrada_escuro", 0.3], ["f10d2_entrada_queda", 0.8], ["f10d2_entrada_pouso", 1.05], ["f10d2_entrada_trava", 2.0],
				["f10d2_entrada_tapa", 2.46], ["f10d2_entrada_nome", 3.8]]:
			if not au._quer(q[0]):
				continue
			await _d1()._parar_pre(tl, float(q[1]))
			var cb = tl._ur
			match str(q[0]):
				"f10d2_entrada_escuro":
					au._exigir(cb._penumbra != null and cb._linha != null, q[0], "a luz apagou e a linha vermelha varre")
				"f10d2_entrada_queda":
					au._exigir(tl._l[1].spr.visible and tl._l[1].spr.position.y < tl._l[1].base.y - 20.0, q[0], "ele está caindo do teto (y %.0f)" % tl._l[1].spr.position.y)
				"f10d2_entrada_pouso":
					au._exigir(_pose(tl) == "land" and absf(tl._l[1].spr.position.y - tl._l[1].base.y) < 1.5, q[0], "ele pousou (%s, y %.0f)" % [_pose(tl), tl._l[1].spr.position.y])
				"f10d2_entrada_trava":
					au._exigir(_pose(tl) in ["jam_start", "jam_hold"] and cb._halo != null, q[0], "a prensa travou, a luz vermelha acesa (%s)" % _pose(tl))
				"f10d2_entrada_tapa":
					au._exigir(_pose(tl) == "jam_hold" and _quadro(tl) == 1, q[0], "o 1º tapa no cotovelo (%s q%d)" % [_pose(tl), _quadro(tl)])
					au._exigir(cb._linha_juiz != null, q[0], "a juíza comenta (BRAÇO EMPERRADO)")
				"f10d2_entrada_nome":
					au._exigir(tl._banner.visible and tl._banner.text.contains("INSCRITO"), q[0], "o letreiro O INSCRITO Nº 13 (%s)" % tl._banner.text)
					au._exigir(cb._halo == null, q[0], "a luz já apagou (destravou)")
			await au._ver(q[0])
		_d1()._soltar(tl)
	if au._quer("f10d2_entrada_curta"):
		_preparar("boxing", 1, {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0})
		_forca()
		var inf: Dictionary = _d1()._lutar(5)
		au._exigir(not bool(inf.get("first_time", true)) and float(inf.moment.total_s) < 1.5, "f10d2_entrada_curta", "a 2ª vez a vinheta é a curta (1,2 s)")
		var tl2 = await _d1()._iniciar(inf, false)
		await _d1()._parar_pre(tl2, 0.34)
		au._exigir(_pose(tl2) == "jam_hold" and _quadro(tl2) == 1, "f10d2_entrada_curta", "já entra dando o tapa no cotovelo (%s q%d)" % [_pose(tl2), _quadro(tl2)])
		await au._ver("f10d2_entrada_curta")
		_d1()._soltar(tl2)


# ---------------------------------------------------------------------------------------------
# A luta: o tique, o emperra, a janela, o plim
# ---------------------------------------------------------------------------------------------

func _luta() -> void:
	if not _quer(["f10d2_luta_tique", "f10d2_luta_emperra", "f10d2_luta_tapa", "f10d2_luta_plim"]):
		return
	_preparar()
	var info: Dictionary = _achar(func(i: Dictionary) -> bool:
		var j := _jam(i)
		return not j.is_empty() and _golpe_na_janela(i, float(j.t), 0.05, 0.3) > 0.0 and not _tique(i, "stand", float(j.t) + 1.3).is_empty(),
		[1.0, 1.4, 0.7, 2.0, 0.4], [TAT, "defensive", "counter"], 200)
	au._exigir(not info.is_empty(), "f10d2_luta_emperra", "há uma luta com tique, emperra em pé e golpe seu na janela")
	if info.is_empty():
		return
	var j := _jam(info)
	var t0 := float(j.t)
	var tl = await _d1()._iniciar(info)
	if au._quer("f10d2_luta_emperra"):
		await _d1()._ver_luta("f10d2_luta_emperra", tl, t0 + 0.04, func() -> void:
			au._exigir(_pose(tl) == "jam_start" and _quadro(tl) == 0, "f10d2_luta_emperra", "o aviso começa no MESMO quadro do gesto (%s q%d, relógio %.2f, T %.2f, fase %s)" % [_pose(tl), _quadro(tl), tl._clock, t0, tl._ur.fase])
			au._exigir(tl.find_child("AvisoPrensa", true, false) != null, "f10d2_luta_emperra", "EMPERROU! está em tela")
			au._exigir(tl._ur._halo != null, "f10d2_luta_emperra", "a luz vermelha acesa"))
	if au._quer("f10d2_luta_tapa"):
		await _d1()._ver_luta("f10d2_luta_tapa", tl, t0 + 0.34, func() -> void:
			au._exigir(_pose(tl) == "jam_hold" and _quadro(tl) == 1, "f10d2_luta_tapa", "o tapa no cotovelo aos 0,3 s (%s q%d)" % [_pose(tl), _quadro(tl)])
			au._exigir(_dourados(tl) >= 1, "f10d2_luta_tapa", "os números do jogador saem dourados (%d)" % _dourados(tl)))
	if au._quer("f10d2_luta_plim"):
		await _d1()._ver_luta("f10d2_luta_plim", tl, t0 + 1.05, func() -> void:
			au._exigir(_pose(tl) in ["jam_release", "idle"], "f10d2_luta_plim", "a prensa destravou (%s)" % _pose(tl))
			au._exigir(tl._ur.fase == "livre", "f10d2_luta_plim", "a janela fechou"))
	var tq := _tique(info, "stand", t0 + 1.3)
	if au._quer("f10d2_luta_tique") and not tq.is_empty():
		await _d1()._ver_luta("f10d2_luta_tique", tl, float(tq.t) + 0.02, func() -> void:
			au._exigir(_pose(tl) == "heavy", "f10d2_luta_tique", "o direto da prensa (%s)" % _pose(tl))
			au._exigir(tl._ur.fase == "livre", "f10d2_luta_tique", "a janela está fechada"))
	_d1()._soltar(tl)


func _casos() -> void:
	# o tique no chão e o emperra no chão (jiu-jitsu) e preso (muay thai)
	for q in [["f10d2_luta_tique_chao", "ground", "bjj", 1], ["f10d2_luta_emperra_chao", "ground", "bjj", 1], ["f10d2_luta_emperra_preso", "clinch", "muay_thai", 2]]:
		if not au._quer(q[0]):
			continue
		_preparar(str(q[2]), int(q[3]))
		var estado := str(q[1])
		var tique: bool = q[0] == "f10d2_luta_tique_chao"
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			if tique:
				return not _tique_chao(i).is_empty()
			var jm := _jam(i, estado, 1.0)
			return not jm.is_empty() and (estado == "clinch" or _golpe_na_janela(i, float(jm.t), 0.0, 0.3) > 0.0),
			[1.0, 2.0, 0.5, 0.25, 4.0], [TAT, "defensive", "counter"], 160)
		au._exigir(not info.is_empty(), q[0], "há uma luta com %s %s" % ["o tique" if tique else "o emperra", estado])
		if info.is_empty():
			continue
		var tl = await _d1()._iniciar(info)
		if tique:
			var tk := _tique_chao(info)
			await _d1()._ver_luta(q[0], tl, float(tk.t) + 0.02, func() -> void:
				au._exigir(_pose(tl) == "ground_punch", q[0], "a prensa sobe reta no chão (%s)" % _pose(tl)))
		else:
			var jm := _jam(info, estado, 1.0)
			var folha := "jam_ground" if estado == "ground" else "jam_clinch"
			await _d1()._ver_luta(q[0], tl, float(jm.t) + 0.34, func() -> void:
				au._exigir(_pose(tl).begins_with(folha), q[0], "o mesmo gesto no %s (%s q%d)" % [estado, _pose(tl), _quadro(tl)])
				au._exigir(tl._ur._halo != null, q[0], "a luz acesa também aqui")
				au._exigir(estado == "clinch" or _dourados(tl) >= 1, q[0], "números dourados (%d)" % _dourados(tl)))
		_d1()._soltar(tl)
	# as travas: NÃO DOBRA! (Finalização) e TRAVOU! (Contragolpista); `junto` = o bloqueio cai com o EMPERROU! ainda na tela (B1: cada um sai de um lado)
	for q in [["f10d2_trava_sub", "bjj", "NÃO DOBRA", false], ["f10d2_trava_contra", "boxing", "TRAVOU", false], ["f10d2_trava_junto", "bjj", "NÃO DOBRA", true]]:
		if not au._quer(q[0]):
			continue
		var junto: bool = q[3]
		var achou: Dictionary = {}
		var combo := [[1, 0.5], [2, 0.5]] if q[1] == "bjj" else [[2, 0.5]]
		for cmb in combo:
			_preparar(str(q[1]), int(cmb[0]))
			achou = _achar(func(i: Dictionary) -> bool: return _bloqueio(i, junto) > 0.0, [1.0, 2.0, 0.5, 4.0], [TAT, "defensive", "counter"], 300)
			if not achou.is_empty():
				break
		au._exigir(not achou.is_empty(), q[0], "há uma luta com o jeito travado%s" % (" e o bloqueio dentro do EMPERROU!" if junto else ""))
		if achou.is_empty():
			continue
		var te := _bloqueio(achou, junto) - 0.25
		var tl2 = await _d1()._iniciar(achou)
		await _d1()._ver_luta(q[0], tl2, te + 0.25, func() -> void:
			var av: Node = tl2.find_child("AvisoTrava", true, false)
			au._exigir(av != null, q[0], "o aviso da trava está em tela")
			if av != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(Rect2(av.global_position, av.size)), q[0], "o aviso da trava cabe na tela")
			if junto:
				var ap: Node = tl2.find_child("AvisoPrensa", true, false)
				au._exigir(ap != null, q[0], "o EMPERROU! continua em tela")
				if av != null and ap != null:
					au._exigir(not Rect2(av.global_position, av.size).intersects(Rect2(ap.global_position, ap.size)), q[0], "os dois avisos não se cobrem"))
		_d1()._soltar(tl2)
	if au._quer("f10d2_tap_out"):
		var achou2: Dictionary = {}
		for cmb in [["bjj", 1], ["bjj", 2]]:
			_preparar(str(cmb[0]), int(cmb[1]))
			achou2 = _achar(func(i: Dictionary) -> bool: return str(i.result.get("finish", "")) == "submission" and bool(i.result.win), [1.0, 2.0, 4.0], [TAT, "defensive", "counter"], 160)
			if not achou2.is_empty():
				break
		au._exigir(not achou2.is_empty(), "f10d2_tap_out", "há uma luta que acaba em desistência")
		if not achou2.is_empty():
			var tl5 = await _d1()._iniciar(achou2)
			var t_fim := float(achou2.result.get("t_ko", achou2.result.get("t_end", 0.0)))
			await _d1()._ver_luta("f10d2_tap_out", tl5, t_fim + 0.9, func() -> void:
				var p0 := str(tl5._l[0].spr.nome_sprite)
				var p1 := str(tl5._l[1].spr.nome_sprite)
				au._exigir(p0.contains("tap_out") or p1.contains("tap_out"), "f10d2_tap_out", "alguém bate no chão (%s | %s)" % [p0, p1]))
			_d1()._soltar(tl5)
	if au._quer("f10d2_ko_aberto"):
		_preparar()
		var inf: Dictionary = _achar(func(i: Dictionary) -> bool:
			return bool(i.cyborg.challenge_done) and bool(i.result.win) and bool(i.result.ko), [1.0, 2.0, 4.0, 0.5], [TAT, "counter", "defensive"], 240)
		au._exigir(not inf.is_empty(), "f10d2_ko_aberto", "há um K.O. dentro da janela (o desafio raro)")
		if not inf.is_empty():
			var tl3 = await _d1()._iniciar(inf)
			await _d1()._ver_luta("f10d2_ko_aberto", tl3, float(inf.result.get("t_ko", 0.0)) + 0.9, func() -> void:
				au._exigir(tl3._ur._halo == null, "f10d2_ko_aberto", "a luz apagou com o K.O."))
			_d1()._soltar(tl3)
	if au._quer("f10d2_luta_pano"):
		_d1()._preparar_pano()
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 2
		au.gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}}
		au.gs.fight_day = au.gs._calendario._data_da_proxima_luta()
		var ip: Dictionary = _achar(func(i: Dictionary) -> bool:
			if not i.has("sheet") or i.sheet.covers.is_empty():
				return false
			var cv: Dictionary = i.sheet.covers[0]
			return float(cv.cover_t) > 2.5 and float(cv.end_t) < float(i.result.get("t_end", 0.0)) - 0.8,
			[2.0, 1.2, 0.8, 0.6, 0.4, 3.2, 1.6], [TAT, "defensive", "counter"], 300)
		au._exigir(not ip.is_empty(), "f10d2_luta_pano", "há uma luta com o lençol cobrindo a PRENSA")
		if not ip.is_empty():
			var tl4 = await _d1()._iniciar(ip)
			var cv: Dictionary = ip.sheet.covers[0]
			await _d1()._ver_luta("f10d2_luta_pano", tl4, float(cv.cover_t) + 0.6, func() -> void:
				au._exigir(tl4._pn != null and tl4._pn.em_cena(), "f10d2_luta_pano", "o pano está em cena (%s)" % str(tl4._pn._pano.nome_sprite)))
			_d1()._soltar(tl4)


# ---------------------------------------------------------------------------------------------
# As derrotas e as vitórias
# ---------------------------------------------------------------------------------------------

func _derrotas() -> void:
	for q in [["f10d2_fim_metal", "metal"], ["f10d2_fim_jam", "jam"], ["f10d2_fim_tick", "tick"], ["f10d2_fim_gears", "gears"]]:
		if not au._quer(q[0]):
			continue
		var inf: Dictionary = {}
		for cmb in [["bjj", 1], ["bjj", 2], ["boxing", 1], ["boxing", 2], ["muay_thai", 1], ["muay_thai", 2]]:
			_preparar(str(cmb[0]), int(cmb[1]))
			inf = _achar(func(i: Dictionary) -> bool: return not bool(i.result.win) and str(i.cyborg.defeat_reason) == str(q[1]),
				[1.5, 1.2, 0.9, 0.7, 0.5, 0.4, 0.3, 0.25, 0.2, 0.15, 0.1, 0.05], ["defensive", TAT, "counter"], 80)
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
	if au._quer("f10d2_vitoria_urso"):
		au._f10d1._preparar()
		var resumo: Dictionary = au._f10d1._vencer(false)
		au._exigir(not resumo.is_empty() and str(resumo.get("secret_next_line", "")) != "", "f10d2_vitoria_urso", "a vitória sobre o urso traz PRÓXIMO INSCRITO… DIA n")
		if not resumo.is_empty():
			await _abrir_vitoria("f10d2_vitoria_urso", resumo)
	for q in [["f10d2_premio", false, true], ["f10d2_premio_fecho", false, false], ["f10d2_premio_raro", true, true]]:
		if not au._quer(q[0]):
			continue
		# q[2]: a PRENSA já foi vencida antes (sem a linha de fecho)
		_preparar("boxing", 1, {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0} if q[2] else {})
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			return bool(i.result.win) and bool(i.cyborg.challenge_done) == bool(q[1]), [1.0, 2.0, 4.0, 0.5], [TAT, "counter", "defensive"], 240)
		au._exigir(not info.is_empty(), q[0], "há uma vitória sobre a PRENSA %s" % ("com o desafio" if q[1] else ""))
		if info.is_empty():
			continue
		var resumo2: Dictionary = au.gs.concluir_luta()
		au._exigir(bool(resumo2.get("secret_won", false)), q[0], "o resumo é de vitória secreta")
		au._exigir(str(resumo2.get("secret_close_line", "")) == "", q[0], "10e1: A PRENSA não é mais a última da liga: sem o fecho (ele passou para o Vigia)")
		au._exigir(str(resumo2.get("secret_next_line", "")) != "", q[0], "10e1: a vitória traz a chegada do próximo inscrito (o Vigia)")
		await _abrir_vitoria(q[0], resumo2)
	if au._quer("f10d2_estante"):
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 1}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 3
		var j = await au._f10a._esconderijo_direto("f10d2_estante")
		if j != null:
			j._ir_pagina("beco")
			await au._esperar(0.5)
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			au._exigir(textos.contains("PARAFUSO"), "f10d2_estante", "a prateleira lista o PARAFUSO DA PRENSA")
			au._exigir(textos.contains("PERNA DE BANCO"), "f10d2_estante", "e continua com a PERNA DE BANCO")
		await au._ver("f10d2_estante")
		au._f10a._fim()


func _previas() -> void:
	for q in [["f10d2_previa_anon", {}], ["f10d2_previa_nome", {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, q[1])
		_forca()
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
			au._exigir(textos.contains("O INSCRITO Nº 13") == anon, q[0], "o nome %s" % ("anônimo" if anon else "verdadeiro"))
			au._exigir(textos.contains("A PRENSA") == (not anon), q[0], "A PRENSA só depois da vitória")
			au._exigir(textos.contains("TIQUE E TRAVA"), q[0], "a passiva TIQUE E TRAVA no cartão")
			au._exigir(textos.contains("DESAFIO") or textos.contains("%"), q[0], "o desafio raro aparece no cartão dele")
		await au._ver(q[0])
	if au._quer("f10d2_cartao"):
		_preparar()
		_forca()
		await au._abrir()
		au._estado = "f10d2_cartao"
		var fl2 := _fluxo()
		fl2._fechar_tudo()
		fl2.abrir_previa(false)
		await au._esperar(0.8)
		var j2: Node = fl2.janela
		if j2 != null and j2._cartao_adv != null:
			var r: Rect2 = j2._cartao_adv.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10d2_cartao", "o cartão da PRENSA cabe na tela %s" % au._fmt(r))
		else:
			au._exigir(false, "f10d2_cartao", "o cartão dele existe")
		await au._ver("f10d2_cartao")


## A ficha da PRENSA no Dossiê (aba SECRETO) depois da 1ª vitória, e a janela LER.
func _fichas() -> void:
	for q in ["f10d2_ficha_aba", "f10d2_ficha_ler"]:
		if not au._quer(q):
			continue
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 0}, CIB: {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": 0}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 3
		var dos: Array = au.gs._secreto.dossie()
		var ids: Array = []
		for f in dos:
			ids.append(str(f.fighter))
		au._exigir(ids.has(CIB), q, "o dossiê traz a ficha da PRENSA (%s)" % str(ids))
		var j = await au._f10a._esconderijo_direto(q)
		if j != null:
			au._exigir(j._abas.has("secreto"), q, "a aba SECRETO existe")
			j._ir_pagina("secreto")
			await au._esperar(0.5)
			var textos := ""
			for l in j.find_children("*", "Label", true, false):
				textos += str(l.text) + "|"
			au._exigir(textos.contains("A PRENSA") or textos.contains("PRENSA"), q, "a ficha da PRENSA aparece na aba")
			if q == "f10d2_ficha_ler":
				j.ficha_pedida.emit(CIB)
				await au._esperar(0.8)
				var fl := _fluxo()
				au._exigir(fl.janela != null and au._eh(fl.janela, "JanelaFicha"), q, "a janela da ficha abre")
				if fl.janela != null:
					var t2 := ""
					for l in fl.janela.find_children("*", "Label", true, false):
						t2 += str(l.text) + "|"
					au._exigir(t2.contains("PRENSISTA") or t2.contains("COTOVELO"), q, "a ficha tem o texto da PRENSA (rap/headline)")
		await au._ver(q)
		au._f10a._fim()
