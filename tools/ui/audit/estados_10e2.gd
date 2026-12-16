extends RefCounted
## Estados do ui_audit.gd: Fase 10e2 (O DONO DO TORNEIO: O COBRADOR na fase 1, a troca e O CREDOR na fase 2). A vinheta da ronda (a juíza recebe a pistola), o aviso do saque,
## o duelo cortado, a troca de fase (cai, brasa, levanta, nome), a alma (aviso, fio de ida, janela, fio de volta, relicário), as 2 derrotas, o sinal por cima do pano (o dono
## e o Vigia), a prévia com as 2 fases, o cartaz PROCURA-SE na vitória sobre o Vigia, o prêmio, a estante e o Dossiê.
## As lutas são as do motor real. Reaproveita as ferramentas do `estados_10d1.gd`. Usa o auditor `au`.

const NOMES := [
	"f10e2_entrada_sol", "f10e2_entrada_mao", "f10e2_entrada_verso", "f10e2_entrada_demo", "f10e2_entrada_nome", "f10e2_entrada_curta",
	"f10e2_luta_saque", "f10e2_luta_cortado", "f10e2_troca_cai", "f10e2_troca_brasa", "f10e2_troca_levanta", "f10e2_troca_nome", "f10e2_troca_curta",
	"f10e2_luta_alma_aviso", "f10e2_luta_alma_sai", "f10e2_luta_janela", "f10e2_luta_alma_volta", "f10e2_luta_relicario",
	"f10e2_fim_f1", "f10e2_fim_f2",
	"f10e2_coldre_pano", "f10e2_brasa_pano", "f10e1_lanterna_pano",
	"f10e2_previa_anon", "f10e2_previa_nome", "f10e2_cartao",
	"f10e2_cartaz_vigia", "f10e2_premio", "f10e2_premio_raro", "f10e2_estante",
	"f10e2_ficha_aba", "f10e2_ficha_ler",
]
const BENTO := "opp_mun_champ"
const URSO := "opp_sec_urso"
const CIB := "opp_sec_ciborgue"
const MES := "opp_sec_mestre"
const DONO := "opp_sec_demonio"
const TAT := "counter"
const F := 10.0  # o discípulo de 30T = 3T x 10 (perto da força de quem chega ao dono)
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


func _rodar_fase10e2() -> void:
	if not _alguma():
		return
	await _entradas()
	await _luta()
	await _troca()
	await _alma()
	await _fins()
	await _panos()
	await _previas()
	await _vitorias()
	await _fichas()
	Engine.time_scale = 1.0
	au.gs.set_process(true)
	au.gs.baloes_escondidos = false


# ---------------------------------------------------------------------------------------------
# Montagem e ajudas
# ---------------------------------------------------------------------------------------------

## O templo com o Vigia vencido (o dono é o próximo). `ficha` = a ficha do dono ({} = nunca enfrentado).
func _preparar(arte: String = "boxing", passiva: int = 1, ficha: Dictionary = {}) -> void:
	var d = _d1()
	d._preparar(arte, passiva, FICHA.duplicate())
	var gs = au.gs
	gs.permanente["secret"][CIB] = FICHA.duplicate()
	gs.permanente["secret"][MES] = FICHA.duplicate()
	for m in ["secret_cyborg_won", "secret_master_won"]:
		gs._escola._gravar_marco(m, {}, false)
	if not ficha.is_empty():
		gs.permanente["secret"][DONO] = ficha
	gs.indice_escada = gs.lutas.indice_adversario(DONO)
	gs.fight_day = gs._calendario._data_da_proxima_luta()
	gs._recalcular_bonus()


func _achar(pred: Callable, forcas: Array, taticas: Array, sementes: int) -> Dictionary:
	var fs: Array = []
	for f in forcas:
		fs.append(float(f) * F)
	return _d1()._achar(pred, fs, taticas, sementes)


func _pose(tl: Node) -> String:
	return str(tl._l[1].spr.nome_sprite).trim_prefix("opp_sec_demonio_")


func _evs(info: Dictionary, quem: int) -> Array:
	return _d1()._evs(info, quem)


func _f1(info: Dictionary) -> Dictionary:
	return (info.phase_infos[0] as Dictionary).dono


func _f2(info: Dictionary) -> Dictionary:
	return (info.phase_infos[1] as Dictionary).dono if info.phase_infos.size() > 1 else {}


## O 1º evento `kind` do bloco de fase `d`, depois de `depois`, com folga antes do fim da fase. Aceita o `outcome` pedido ("" = qualquer).
func _ev(d: Dictionary, kind: String, depois: float = 1.0, folga: float = 1.3, outcome: String = "", fim: float = 99.0) -> Dictionary:
	for e in d.events:
		if str(e.kind) == kind and float(e.t) >= depois and float(e.t) + folga < fim and (outcome == "" or str(e.get("outcome", "")) == outcome):
			return e
	return {}


func _diag() -> void:
	for f in [1.0, 3.0, 10.0]:
		for s in [3, 5, 8]:
			_d1()._forte(3.0e12 * f)
			var i: Dictionary = _d1()._lutar(s, "aggressive")
			var ks := []
			for e in (_f1(i).events as Array):
				ks.append("%s@%.1f/%s" % [e.kind, float(e.t), str(e.get("outcome", ""))])
			print("DIAG f=%s s=%d pe=%s win=%s ko=%s ev=%s" % [f, s, str(i.get("phase_end")), str(i.result.win), str(i.phase_infos[0].result.ko), str(ks).left(300)])


func _fim_fase(info: Dictionary, n: int) -> float:
	var r: Dictionary = (info.phase_infos[n - 1] as Dictionary).result
	return float(r.get("t_ko", r.get("t_end", 0.0))) if bool(r.get("ko", false)) else float(r.get("t_end", 0.0))


func _com_especial(info: Dictionary, de: float, ate: float) -> bool:
	var cont := 0
	for e in (info.phase_infos[0] as Dictionary).events:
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


func _dourados(tl: Node) -> int:
	var n_d := 0
	for n in tl._numeros:
		if n.ativo and n._principal.get_theme_color("font_color") == load("res://ui/ui_tema.gd").Y2:
			n_d += 1
	return n_d


## Salta direto para a fase 2 (a tela monta o Credor sem esperar a fase 1 inteira): só para a auditoria.
func _ir_fase2(tl: Node) -> void:
	tl._dn.continua = true
	tl._dn._ts = 0.0
	tl._dn.fim_da_fase()


func _texto_de(no: Node) -> String:
	var s := ""
	for l in no.find_children("*", "Label", true, false):
		s += str(l.text) + "|"
	return s


func _abrir_vitoria(nome: String, resumo: Dictionary) -> Node:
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
	return jv


# ---------------------------------------------------------------------------------------------
# A vinheta da ronda (a juíza recebe a pistola)
# ---------------------------------------------------------------------------------------------

func _entradas() -> void:
	if _quer(["f10e2_entrada_sol", "f10e2_entrada_mao", "f10e2_entrada_verso", "f10e2_entrada_demo", "f10e2_entrada_nome"]):
		_preparar()
		_d1()._forte(3.0e12 * F)
		var info: Dictionary = _d1()._lutar(5)
		au._exigir(bool(info.get("first_time", false)) and float(info.moment.total_s) > 4.5, "f10e2_entrada_sol", "1ª luta: a vinheta completa (4,8 s)")
		var tl = await _d1()._iniciar(info, false)
		au._exigir(tl._pre == "urso", "f10e2_entrada_sol", "a tela espera na vinheta (%s)" % tl._pre)
		for q in [["f10e2_entrada_sol", 0.5], ["f10e2_entrada_mao", 1.95], ["f10e2_entrada_verso", 2.6], ["f10e2_entrada_demo", 3.7], ["f10e2_entrada_nome", 4.5]]:
			if not au._quer(q[0]):
				continue
			await _d1()._parar_pre(tl, float(q[1]))
			var vm = tl._ur
			match str(q[0]):
				"f10e2_entrada_sol":
					au._exigir(vm._penumbra != null, q[0], "as luzes baixaram (a penumbra) e o sol da porta entra")
				"f10e2_entrada_mao":
					au._exigir(tl._l[1].spr.visible and _pose(tl) in ["cacador_land", "cacador_entrance"], q[0], "ele entrega a pistola (%s)" % _pose(tl))
					au._exigir(vm._linha_juiz != null, q[0], "a juíza recebe a pistola")
				"f10e2_entrada_verso":
					au._exigir(vm._linha_juiz != null, q[0], "a juíza lê o verso da ficha")
				"f10e2_entrada_demo":
					au._exigir(vm.estado_aviso and _pose(tl) == "cacador_draw_warn", q[0], "a demonstração do aviso: a mão no coldre vazio (%s)" % _pose(tl))
				"f10e2_entrada_nome":
					au._exigir(tl._banner.visible and tl._banner.text.contains("ORGANIZADOR"), q[0], "o letreiro O ORGANIZADOR (%s)" % tl._banner.text)
			await au._ver(q[0])
		_d1()._soltar(tl)
	if au._quer("f10e2_entrada_curta"):
		_preparar("boxing", 1, FICHA.duplicate())
		_d1()._forte(3.0e12 * F)
		var inf: Dictionary = _d1()._lutar(5)
		au._exigir(not bool(inf.get("first_time", true)) and float(inf.moment.total_s) < 1.5, "f10e2_entrada_curta", "a 2ª vez a vinheta é a curta (1,3 s)")
		var tl2 = await _d1()._iniciar(inf, false)
		await _d1()._parar_pre(tl2, 0.95)
		await au._ver("f10e2_entrada_curta")
		_d1()._soltar(tl2)


# ---------------------------------------------------------------------------------------------
# A fase 1: o saque e o duelo cortado
# ---------------------------------------------------------------------------------------------

func _luta() -> void:
	if not _quer(["f10e2_luta_saque", "f10e2_luta_cortado"]):
		return
	_preparar("boxing", 1, FICHA.duplicate())
	var forcas := [0.8, 0.7, 0.9, 0.6, 1.0, 0.5, 1.2]
	var tats := ["aggressive", TAT, "defensive"]
	if au._quer("f10e2_luta_saque"):
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			var w := _ev(_f1(i), "draw_warn", 0.8, 1.6, "paw", _fim_fase(i, 1))
			return not w.is_empty(), forcas, tats, 200)
		au._exigir(not info.is_empty(), "f10e2_luta_saque", "há uma luta com o saque que sai")
		if info.is_empty():
			_diag()
		else:
			var tl = await _d1()._iniciar(info)
			var w := _ev(_f1(info), "draw_warn", 0.8, 1.6, "paw", _fim_fase(info, 1))
			await _d1()._ver_luta("f10e2_luta_saque", tl, float(w.t) + 0.1, func() -> void:
				au._exigir(_pose(tl) == "cacador_draw_warn", "f10e2_luta_saque", "a mão no coldre (%s)" % _pose(tl)))
			_d1()._soltar(tl)
	if au._quer("f10e2_luta_cortado"):
		var info2: Dictionary = _achar(func(i: Dictionary) -> bool:
			var b := _ev(_f1(i), "draw_broken", 0.8, 2.0, "", _fim_fase(i, 1))
			return not b.is_empty() and float(b.t) > 1.0, forcas, tats, 200)
		au._exigir(not info2.is_empty(), "f10e2_luta_cortado", "há uma luta com o duelo cortado")
		if not info2.is_empty():
			var tl2 = await _d1()._iniciar(info2)
			var b := _ev(_f1(info2), "draw_broken", 0.8, 2.0, "", _fim_fase(info2, 1))
			await _d1()._ver_luta("f10e2_luta_cortado", tl2, float(b.t) + 0.35, func() -> void:
				au._exigir(_pose(tl2) in ["cacador_draw_broken", "cacador_hit"], "f10e2_luta_cortado", "o duelo cortado (%s)" % _pose(tl2))
				au._exigir(tl2._ur.janela, "f10e2_luta_cortado", "a janela está aberta"))
			_d1()._soltar(tl2)


# ---------------------------------------------------------------------------------------------
# A troca de fase
# ---------------------------------------------------------------------------------------------

func _troca() -> void:
	if not _quer(["f10e2_troca_cai", "f10e2_troca_brasa", "f10e2_troca_levanta", "f10e2_troca_nome", "f10e2_troca_curta"]):
		return
	for primeira in [true, false]:
		if primeira and not _quer(["f10e2_troca_cai", "f10e2_troca_brasa", "f10e2_troca_levanta", "f10e2_troca_nome"]):
			continue
		if not primeira and not au._quer("f10e2_troca_curta"):
			continue
		_preparar("boxing", 1, {} if primeira else FICHA.duplicate())
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			return int(i.phase_end) == 2 and bool(i.phase_infos[0].result.ko) and not bool(i.dono.turn.suppress_round_sign) and float(i.dono.turn.start_t) > 4.0,
			[1.0, 2.0, 4.0, 0.5], ["aggressive", TAT, "defensive"], 120)
		au._exigir(not info.is_empty(), "f10e2_troca_cai", "há uma luta com a fase 1 vencida por K.O. fora do letreiro do round")
		if info.is_empty():
			continue
		var tr: Dictionary = info.dono.turn
		var tl = await _d1()._iniciar(info)
		var ts: float = float(tl._dn._ts)
		var q: Array = [["f10e2_troca_cai", 0.28, "troca_cai"], ["f10e2_troca_brasa", 0.95, "troca_brasa"], ["f10e2_troca_levanta", 1.8, "troca_levanta"], ["f10e2_troca_nome", 2.5, "troca_levanta"]]
		if not primeira:
			q = [["f10e2_troca_curta", 0.6, "troca_levanta"]]
		for x in q:
			if not au._quer(x[0]):
				continue
			await _d1()._ver_luta(x[0], tl, ts + float(x[1]), func() -> void:
				au._exigir(_pose(tl).begins_with(str(x[2])) or _pose(tl) == "troca_cai_chao", x[0], "a pose da troca (%s)" % _pose(tl))
				if str(x[0]) in ["f10e2_troca_brasa", "f10e2_troca_levanta", "f10e2_troca_nome"]:
					au._exigir(tl._dn._pistola.frame == 1, x[0], "a pistola derreteu")
				if str(x[0]) == "f10e2_troca_nome":
					au._exigir(tl._banner.visible and tl._banner.text.contains("CREDOR"), x[0], "o letreiro 2ª FASE: O CREDOR (%s)" % tl._banner.text))
		_d1()._soltar(tl)
		au._exigir(float(tr.seconds) == (3.0 if primeira else 1.0), "f10e2_troca_cai", "a troca tem %.1f s" % float(tr.seconds))


# ---------------------------------------------------------------------------------------------
# A fase 2: a alma
# ---------------------------------------------------------------------------------------------

func _alma() -> void:
	if not _quer(["f10e2_luta_alma_aviso", "f10e2_luta_alma_sai", "f10e2_luta_janela", "f10e2_luta_alma_volta", "f10e2_luta_relicario"]):
		return
	_preparar("boxing", 1, FICHA.duplicate())
	var info: Dictionary = _achar(func(i: Dictionary) -> bool:
		if int(i.phase_end) != 2:
			return false
		var d := _f2(i)
		var f := float((i.phase_infos[1] as Dictionary).result.get("t_end", 0.0))
		var so := _ev(d, "soul_out", 2.5, 2.5, "", f)
		if so.is_empty():
			return false
		var sb := _ev(d, "soul_back", float(so.t), 0.5, "", f)
		return not sb.is_empty() and float(sb.t) - float(so.t) < 1.6,
		[1.0, 0.5, 2.0, 0.25, 4.0], ["aggressive", TAT, "defensive"], 240)
	au._exigir(not info.is_empty(), "f10e2_luta_alma_aviso", "há uma luta em que ele leva a alma e ela volta")
	if info.is_empty():
		return
	var tl = await _d1()._iniciar(info)
	_ir_fase2(tl)
	await au._esperar(0.2)
	var d := _f2(info)
	var f2 := float((info.phase_infos[1] as Dictionary).result.get("t_end", 0.0))
	var so := _ev(d, "soul_out", 2.5, 2.5, "", f2)
	var sb := _ev(d, "soul_back", float(so.t), 0.5, "", f2)
	var sw := _ev(d, "soul_warn", 0.5, 0.0, "paw", float(so.t))
	var gb := _ev(d, "grab", float(so.t) - 0.01, 0.0)
	if au._quer("f10e2_luta_alma_aviso") and not sw.is_empty():
		await _d1()._ver_luta("f10e2_luta_alma_aviso", tl, float(sw.t) + 0.3, func() -> void:
			au._exigir(_pose(tl) in ["soul_warn", "soul_grab"], "f10e2_luta_alma_aviso", "a mão de brasa aberta (%s)" % _pose(tl)))
	if au._quer("f10e2_luta_alma_sai"):
		await _d1()._ver_luta("f10e2_luta_alma_sai", tl, float(so.t) + 0.14, func() -> void:
			au._exigir(tl.find_child("FioAlma", true, false) != null, "f10e2_luta_alma_sai", "o fio dourado saiu do peito"))
	if au._quer("f10e2_luta_janela"):
		await _d1()._ver_luta("f10e2_luta_janela", tl, float(so.t) + 0.45, func() -> void:
			au._exigir(_pose(tl) in ["soul_swallow", "hit"], "f10e2_luta_janela", "ele engole de olhos fechados (%s)" % _pose(tl))
			au._exigir(tl._dn.janela and tl._dn.almas >= 1, "f10e2_luta_janela", "a janela está aberta e o relicário acendeu (%d)" % tl._dn.almas))
	if au._quer("f10e2_luta_alma_volta"):
		await _d1()._ver_luta("f10e2_luta_alma_volta", tl, float(sb.t) + 0.14, func() -> void:
			au._exigir(tl.find_child("FioAlma", true, false) != null, "f10e2_luta_alma_volta", "o fio volta ao peito"))
	if au._quer("f10e2_luta_relicario"):
		tl._dn.almas = 2
		await au._esperar(0.1)
		au._exigir(tl._dn._relic != null and tl._dn._relic.frame == 2, "f10e2_luta_relicario", "o relicário com 2 luzes")
		await au._ver("f10e2_luta_relicario")
	_d1()._soltar(tl)


# ---------------------------------------------------------------------------------------------
# As derrotas e as telas de fim
# ---------------------------------------------------------------------------------------------

func _fins() -> void:
	for q in [["f10e2_fim_f1", 1], ["f10e2_fim_f2", 2]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, FICHA.duplicate())
		var info: Dictionary = _achar(func(i: Dictionary) -> bool:
			return not bool(i.result.win) and int(i.phase_end) == int(q[1]),
			[0.3, 0.15, 0.5, 1.0, 0.08], ["defensive", TAT, "aggressive"], 120)
		au._exigir(not info.is_empty(), q[0], "há uma derrota na fase %d" % int(q[1]))
		if info.is_empty():
			continue
		au.gs.aguardar_motivo()
		au.gs.concluir_luta()
		await au._abrir()
		au._estado = q[0]
		await au._esperar(0.8)
		var fl := _fluxo()
		var j: Node = fl.janela
		au._exigir(j != null and au._eh(j, "JanelaFim"), q[0], "a tela de fim abre")
		if j != null:
			var t := _texto_de(j)
			au._exigir(t.contains("CAIU NA %dª FASE" % int(q[1])), q[0], "o motivo diz em que fase caiu (%s)" % t.left(160))
			au._exigir(t.contains("ALMA DEVOLVIDA") == (int(q[1]) == 2), q[0], "a linha da alma devolvida só na 2ª fase")
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# O sinal por cima do pano
# ---------------------------------------------------------------------------------------------

## O motor quase nunca põe o pano caindo com ele em pé: a cobertura é posta à mão (só a apresentação; `_manual`) na hora do sinal.
func _pano_a_mao(sheet: Dictionary, t0: float) -> void:
	sheet["covers"] = [{"hit_t": t0 - 1.2, "launch_t": t0 - 0.7, "cover_t": t0 - 0.2, "end_t": t0 + 1.4, "waited": false, "cut": false}]


func _panos() -> void:
	if _quer(["f10e2_coldre_pano", "f10e2_brasa_pano"]):
		for q in [["f10e2_coldre_pano", 1], ["f10e2_brasa_pano", 2]]:
			if not au._quer(q[0]):
				continue
			au._f10c2._preparar()
			au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate(), MES: FICHA.duplicate(), DONO: FICHA.duplicate()}
			au.gs.indice_escada = au.gs.lutas.indice_adversario(DONO)
			au.gs.fight_day = au.gs._calendario._data_da_proxima_luta()
			au.gs.dinheiro = 1.0e12
			_d1()._plano_b = true
			var n: int = int(q[1])
			var kind := "draw_warn" if n == 1 else "soul_warn"
			var info: Dictionary = _achar(func(i: Dictionary) -> bool:
				if int(i.phase_end) != 2 or not (i.phase_infos[n - 1] as Dictionary).has("sheet"):
					return false
				return not _ev(_f1(i) if n == 1 else _f2(i), kind, 2.0, 1.0, "paw").is_empty(),
				[1.0, 2.0, 0.5, 4.0], ["aggressive", TAT, "defensive"], 160)
			au._exigir(not info.is_empty(), q[0], "há uma luta com o sinal do dono e o pano do jogador")
			if info.is_empty():
				continue
			var d := _f1(info) if n == 1 else _f2(info)
			var w := _ev(d, kind, 2.0, 1.0, "paw")
			_pano_a_mao((info.phase_infos[n - 1] as Dictionary).sheet, float(w.t))
			info["_manual"] = true
			var tl = await _d1()._iniciar(info)
			if n == 2:
				_ir_fase2(tl)
			await _d1()._ver_luta(q[0], tl, float(w.t) + 0.1, func() -> void:
				au._exigir(tl._pn != null and tl._pn.em_cena(), q[0], "o pano cobre o dono")
				au._exigir(tl._dn._sinal.visivel(), q[0], "o brilho do sinal aparece por cima do pano"))
			_d1()._soltar(tl)
	if au._quer("f10e1_lanterna_pano"):
		au._f10c2._preparar()
		au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate()}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(BENTO) + 3
		au.gs.fight_day = au.gs._calendario._data_da_proxima_luta()
		au.gs.dinheiro = 1.0e12
		_d1()._plano_b = true
		var info2: Dictionary = _achar(func(i: Dictionary) -> bool:
			if not i.has("sheet") or not i.has("mestre"):
				return false
			for e in i.mestre.events:
				if str(e.kind) == "lantern" and float(e.t) > 2.0 and float(e.t) < float(i.result.get("t_end", 0.0)) - 1.5:
					return true
			return false,
			[0.5, 0.3, 1.0, 0.2], ["defensive", "aggressive", TAT], 160)
		au._exigir(not info2.is_empty(), "f10e1_lanterna_pano", "há uma luta com a lanterna do Vigia e o pano do jogador")
		if info2.is_empty():
			return
		var lt: Dictionary = {}
		for e in info2.mestre.events:
			if str(e.kind) == "lantern" and float(e.t) > 2.0:
				lt = e
				break
		_pano_a_mao(info2.sheet, float(lt.t))
		info2["_manual"] = true
		var tl2 = await _d1()._iniciar(info2)
		await _d1()._ver_luta("f10e1_lanterna_pano", tl2, float(lt.t) + 0.3, func() -> void:
			au._exigir(tl2._pn != null and tl2._pn.em_cena(), "f10e1_lanterna_pano", "o pano cobre o Vigia")
			au._exigir(tl2._ur._sinal.visivel(), "f10e1_lanterna_pano", "o brilho da lanterna aparece por cima do pano"))
		_d1()._soltar(tl2)


# ---------------------------------------------------------------------------------------------
# Prévia, cartão, vitória, estante, Dossiê
# ---------------------------------------------------------------------------------------------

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
	for q in [["f10e2_previa_anon", {}], ["f10e2_previa_nome", FICHA]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, q[1].duplicate())
		_d1()._forte(3.0e12 * F)
		var j: Node = await _abrir_previa(q[0])
		if j != null:
			var textos := _texto_de(j)
			var anon: bool = q[1].is_empty()
			au._exigir(textos.contains("O COBRADOR") == (not anon) or anon, q[0], "o nome do dono")
			au._exigir(textos.contains("BATA PRIMEIRO") and textos.contains("CORTADO") and textos.contains("ESQUIVE"), q[0], "a tirinha das 4 regras (%s)" % textos.left(300))
			au._exigir(textos.contains("PASSA DA 1ª FASE"), q[0], "a chance de passar da 1ª fase")
		await au._ver(q[0])
	if au._quer("f10e2_cartao"):
		_preparar()
		_d1()._forte(3.0e12 * F)
		var j2: Node = await _abrir_previa("f10e2_cartao")
		if j2 != null and j2._cartao_adv != null:
			var r: Rect2 = j2._cartao_adv.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), "f10e2_cartao", "o cartão do dono cabe na tela %s" % au._fmt(r))
			au._exigir(j2._cartao_adv.find_child("TirinhaDonoQuadro4", true, false) != null, "f10e2_cartao", "a tirinha tem os 4 quadros")
		else:
			au._exigir(false, "f10e2_cartao", "o cartão dele existe")
		await au._ver("f10e2_cartao")


func _vitorias() -> void:
	if au._quer("f10e2_cartaz_vigia"):
		_preparar()
		au.gs.indice_escada = au.gs.lutas.indice_adversario(MES)
		au.gs.permanente["secret"].erase(MES)
		au.gs.fight_day = au.gs._calendario._data_da_proxima_luta()
		var info: Dictionary = _achar(func(i: Dictionary) -> bool: return bool(i.result.win), [1.0, 2.0, 4.0, 0.5], ["aggressive", "counter", "defensive"], 240)
		au._exigir(not info.is_empty(), "f10e2_cartaz_vigia", "há uma vitória sobre o Vigia")
		if not info.is_empty():
			var resumo: Dictionary = au.gs.concluir_luta()
			au._exigir(resumo.get("secret_wanted", {}) is Dictionary and not (resumo.get("secret_wanted", {}) as Dictionary).is_empty(), "f10e2_cartaz_vigia", "a vitória traz o cartaz")
			var jv = await _abrir_vitoria("f10e2_cartaz_vigia", resumo)
			if jv != null:
				au._exigir(jv.find_child("CartazDono", true, false) != null, "f10e2_cartaz_vigia", "o cartaz PROCURA-SE está na janela")
			await au._ver("f10e2_cartaz_vigia")
	for q in [["f10e2_premio", false], ["f10e2_premio_raro", true]]:
		if not au._quer(q[0]):
			continue
		_preparar("boxing", 1, FICHA.duplicate())
		var info2: Dictionary = _achar(func(i: Dictionary) -> bool:
			return bool(i.result.win) and bool(i.dono.challenge_done) == bool(q[1]), [1.0, 2.0, 4.0, 0.5, 8.0], ["aggressive", TAT, "defensive"], 200)
		au._exigir(not info2.is_empty(), q[0], "há uma vitória sobre o dono %s" % ("com o desafio" if q[1] else ""))
		if info2.is_empty():
			continue
		var resumo2: Dictionary = au.gs.concluir_luta()
		au._exigir(bool(resumo2.get("secret_won", false)), q[0], "o resumo é de vitória secreta")
		var jv2 = await _abrir_vitoria(q[0], resumo2)
		if jv2 != null:
			var t2 := _texto_de(jv2)
			au._exigir(jv2.find_child("CarimboPago", true, false) != null and t2.contains("DOJO NO FIM"), q[0], "o carimbo RECOMPENSA: PAGA e o aviso do dojo (%s)" % t2.left(200))
		await au._ver(q[0])
	if au._quer("f10e2_estante"):
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate(), MES: FICHA.duplicate(), DONO: {"won": 1, "lost": 0, "first_win_campaign": 1, "challenge": 1}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(DONO) + 1
		var j = await au._f10a._esconderijo_direto("f10e2_estante")
		if j != null:
			j._ir_pagina("beco")
			await au._esperar(0.5)
			var textos := _texto_de(j)
			au._exigir(textos.contains("PARAFUSO") and textos.contains("PERNA DE BANCO") and textos.contains("LANTERNA"), "f10e2_estante", "a prateleira segue com os 3 anteriores")
		await au._ver("f10e2_estante")
		au._f10a._fim()


func _fichas() -> void:
	for q in ["f10e2_ficha_aba", "f10e2_ficha_ler"]:
		if not au._quer(q):
			continue
		au._f10a._montar("temple", {})
		au.gs.permanente["secret"] = {URSO: FICHA.duplicate(), CIB: FICHA.duplicate(), MES: FICHA.duplicate(), DONO: {"won": 1, "lost": 0, "first_win_campaign": 3, "challenge": 0}}
		au.gs.indice_escada = au.gs.lutas.indice_adversario(DONO) + 1
		var j = await au._f10a._esconderijo_direto(q)
		if j != null:
			au._exigir(j._abas.has("secreto"), q, "a aba SECRETO existe")
			j._ir_pagina("secreto")
			await au._esperar(0.5)
			au._exigir(_texto_de(j).contains("COBRADOR") or _texto_de(j).contains("CREDOR"), q, "a ficha do dono aparece na aba")
			if q == "f10e2_ficha_ler":
				j.ficha_pedida.emit(DONO)
				await au._esperar(0.8)
				var fl := _fluxo()
				au._exigir(fl.janela != null and au._eh(fl.janela, "JanelaFicha"), q, "a janela da ficha abre")
		await au._ver(q)
		au._f10a._fim()
