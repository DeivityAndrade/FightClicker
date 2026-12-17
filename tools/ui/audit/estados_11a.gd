extends RefCounted
## Estados do ui_audit.gd: Fase 11a (a ÚLTIMA LUTA com o John Bullet mais velho). Botões do dojo (<10 min e >=10 min), a prévia (silhueta e revelada),
## o Reencontro (R1, R4, R7), a luta (guarda, os dois toques com faíscas, o gancho, a janela aberta) e o fim (derrota K.O., derrota por pontos, vitória).
## A renda é a REAL do robô (Boxe Mão rápida, ~2×10¹¹/s: o `_montar` da 10f2). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES := [
	"f11a_dojo_0min", "f11a_dojo_10min", "f11a_previa_oculta", "f11a_previa_revelada",
	"f11a_cena_r1", "f11a_cena_r4", "f11a_cena_r7",
	"f11a_luta_guarda", "f11a_luta_toques", "f11a_luta_gancho", "f11a_luta_janela",
	"f11a_derrota_ko", "f11a_derrota_pontos", "f11a_vitoria", "f11a_derrota_jogada",
]
const NOS_DOJO := ["doj_margin", "doj_pencil", "doj_ring", "doj_day"]

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _barra() -> Node:
	return au._cena.get_node("BarraBaixo")


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


## Dojo com a renda real, disciple (carreira 3), a final aberta e `segundos` de tempo de sala.
func _no_dojo(segundos: float) -> void:
	au._f10f2._montar(NOS_DOJO, segundos)
	au.gs.permanente["career_number"] = 3
	au.gs.final_voltar()  # solta a tela da última luta da rodada anterior (senão a próxima prévia/luta não abre)


func _rodar_fase11a() -> void:
	if not _alguma():
		return
	await _botoes()
	await _previas()
	await _cena()
	await _luta()
	await _fim()


# ---------------------------------------------------------------------------------------------- botões e prévia

func _botoes() -> void:
	for q in [["f11a_dojo_0min", 60.0, false], ["f11a_dojo_10min", 650.0, true]]:
		if not au._quer(q[0]):
			continue
		_no_dojo(float(q[1]))
		await au._abrir()
		await au._esperar(1.3)  # a barra relê a ação principal a cada 1 s
		au._estado = q[0]
		var a: Dictionary = au.gs.acao_principal()
		au._exigir(str(a.mode) == "final" and bool(a.highlight), au._estado, "ação principal: ÚLTIMA LUTA em destaque (%s)" % str(a))
		au._exigir(bool(a.secondary.highlight) == bool(q[2]), au._estado, "PASSAR O POSTO pequeno: destaque = %s" % str(q[2]))
		var b = _barra()
		au._exigir(b._final.visible and not b._lutar.visible and not b._posto.visible, au._estado, "só o ÚLTIMA LUTA grande aparece")
		au._exigir(b._aposentar.visible, au._estado, "o ícone pequeno do posto fica ao lado")
		au._exigir(b._final.get_global_rect() == b._lutar.get_global_rect(), au._estado, "ÚLTIMA LUTA no lugar do LUTAR!")
		au._exigir(not b._final.disabled, au._estado, "ÚLTIMA LUTA habilitado")
		await au._ver(q[0])


func _previas() -> void:
	for q in [["f11a_previa_oculta", false], ["f11a_previa_revelada", true]]:
		if not au._quer(q[0]):
			continue
		_no_dojo(650.0)
		if bool(q[1]):
			au.gs.escola["milestones"]["cena_reencontro_final"] = {"t": 1}
		await au._abrir()
		await au._esperar(0.4)
		var fl := _fluxo()
		fl.abrir_previa_final()
		await au._esperar(0.6)
		au._estado = q[0]
		au._exigir(au._eh(fl.janela, "JanelaPreviaFinal"), au._estado, "a prévia da última luta abre")
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------- a luta

## Abre a arena do dojo com a luta pronta. `pular`: sem o Reencontro (intro curto). Devolve a TelaLuta.
func _abrir_luta(pular: bool) -> Node:
	_no_dojo(650.0)
	await au._abrir()
	_fluxo().tela.get_script().set("pular_entrada", pular)
	await au._esperar(0.3)
	var fl := _fluxo()
	var info: Dictionary = {}
	var base: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase11a_casos.json")).fight_points["boxing@1"]
	for f in [0.7, 0.8, 0.6, 0.9, 1.0]:  # a primeira luta que dura até depois da janela aberta (aviso, gancho E janela): determinístico (semente fixa)
		for sem in range(1, 15):
			au.gs.atributos = {"strength": float(base[0]) * f, "agility": float(base[1]) * f, "endurance": float(base[2]) * f}
			au.gs._recalcular_bonus()
			au.gs.rng.seed = sem
			info = au.gs.final_lutar("")
			if not info.is_empty() and not _evento(info, "open").is_empty() and float(info.result.get("t_end", 0.0)) > float(_evento(info, "open").t) + 0.8 and float(info.result.get("t_end", 0.0)) < 8.0 and float(info.john.events[0].t) < 3.0:
				break
			au.gs.final_voltar()
			info = {}
		if not info.is_empty():
			break
	fl.tela.iniciar(info)
	await au._esperar(0.2)
	return fl.tela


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
		tl.get_script().set("pular_entrada", false)
		tl.ativa = false


## Primeiro evento do roteiro do John com esse `kind` (depois de `desde`).
func _evento(info: Dictionary, kind: String, desde: float = 0.0) -> Dictionary:
	for e in info.john.events:
		if str(e.kind) == kind and float(e.t) >= desde:
			return e
	return {}


func _luta() -> void:
	if not (au._quer("f11a_luta_guarda") or au._quer("f11a_luta_toques") or au._quer("f11a_luta_gancho") or au._quer("f11a_luta_janela")):
		return
	var tl = await _abrir_luta(true)
	var info: Dictionary = tl.luta
	var st := _evento(info, "stand")
	au._exigir(not st.is_empty(), "f11a_luta_guarda", "a luta tem um aviso dos dois toques (%s)" % str(info.john.events.slice(0, 3)))
	if st.is_empty():
		_soltar(tl)
		return
	var ts := float(st.t)
	var hv := _evento(info, "heavy", ts)
	var op := _evento(info, "open", ts)
	var casos := [["f11a_luta_guarda", maxf(ts - 0.8, 0.3)], ["f11a_luta_toques", ts + 0.135], ["f11a_luta_gancho", float(hv.get("t", ts + 1.0)) + 0.02],
		["f11a_luta_janela", float(op.get("t", ts + 1.4)) + 0.3]]
	for q in casos:
		if not au._quer(q[0]):
			continue
		var ok: bool = await _parar_em(tl, float(q[1]))
		au._exigir(ok, q[0], "a luta chegou em %.2f (relógio %.2f)" % [float(q[1]), tl._clock])
		au._estado = q[0]
		match q[0]:
			"f11a_luta_toques":
				au._exigir(str(tl._l[1].spr.nome_sprite).ends_with("gesture_short") or str(tl._l[1].spr.nome_sprite).ends_with("heavy_wind"), q[0], "a pose é o gesto dos toques (%s)" % tl._l[1].spr.nome_sprite)
				var faiscas := 0
				for f in tl._ur._fx["fx_tap_spark"]:
					if f.visible:
						faiscas += 1
						pass
				au._exigir(faiscas > 0, q[0], "há faísca na tela")
				for f in tl._ur._fx["fx_tap_spark"]:
					if f.visible:
						f.parar(1)  # congela o quadro grande da faísca: a captura sempre mostra o toque (a animação anda sozinha entre a pausa e a foto)
				au._exigir(tl._ur._aviso != null and is_instance_valid(tl._ur._aviso), q[0], "TOC, TOC. na tela (1º aviso)")
			"f11a_luta_janela":
				au._exigir(tl._ur.fase == "open", q[0], "a janela está aberta (%s)" % tl._ur.fase)
		await au._ver(q[0])
	_soltar(tl)


# ---------------------------------------------------------------------------------------------- o Reencontro

func _cena() -> void:
	for q in [["f11a_cena_r1", 0.6], ["f11a_cena_r4", 6.0], ["f11a_cena_r7", 12.0]]:
		if not au._quer(q[0]):
			continue
		var tl = await _abrir_luta(false)
		au._estado = q[0]
		au._exigir(tl._pre == "john", au._estado, "o Reencontro segura o relógio (_pre = %s)" % tl._pre)
		if tl._pre == "john":
			Engine.time_scale = 6.0
			tl.ativa = true
			var guarda := 0
			while tl._ur._pt < float(q[1]) - 0.3 and tl._pre == "john" and guarda < 4000:
				guarda += 1
				await au.process_frame
			Engine.time_scale = 0.2
			while tl._ur._pt < float(q[1]) and tl._pre == "john" and guarda < 8000:
				guarda += 1
				await au.process_frame
			Engine.time_scale = 0.05
			tl.ativa = false
		await au._ver(q[0])
		_soltar(tl)


# ---------------------------------------------------------------------------------------------- o fim

## Procura uma luta perdida do tipo pedido ("ko" | "points") variando os atributos (frações dos dele) e a semente; devolve a info da tela ou {}.
func _perdida(tipo: String) -> Dictionary:
	_no_dojo(650.0)
	if tipo == "points":  # a derrota por pontos só acontece no JJ Finalização, tática Defensiva (vetor bjj@1 x 0,85, semente 1: confirmado em tests/test_fase11a_pontos.gd)
		au.gs.arte_id = "bjj"
		au.gs.permanente["last_art"] = "bjj"
		au.gs.passiva_carreira = 1
		au.gs._atualizar_passiva()
		var b: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase11a_casos.json")).fight_points["bjj@1"]
		for sem in [1, 2, 3, 4, 5, 6]:
			au.gs.atributos = {"strength": float(b[0]) * 0.85, "agility": float(b[1]) * 0.85, "endurance": float(b[2]) * 0.85}
			au.gs._recalcular_bonus()
			au.gs.rng.seed = sem
			var inf: Dictionary = au.gs.final_lutar("defensive")
			if not inf.is_empty() and not bool(inf.final.win) and str(inf.final.short.kind) == "points":
				return inf
			au.gs.final_voltar()
		return {}
	var base: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase11a_casos.json")).fight_points["boxing@1"]  # o vetor real de uma luta apertada
	var n := 0
	for f in [0.3, 0.6, 0.8, 1.0, 1.2, 1.5, 2.0]:
		for sem in [3, 5, 7, 11, 13, 17]:
			n += 1
			au.gs.atributos = {"strength": float(base[0]) * f, "agility": float(base[1]) * f, "endurance": float(base[2]) * f}
			au.gs._recalcular_bonus()
			au.gs.rng.seed = sem * n
			var info: Dictionary = au.gs.final_lutar(["aggressive", "defensive", "counter"][n % 3])
			if info.is_empty():
				return {}
			if tipo == "win" and bool(info.final.win):
				return info
			if not bool(info.final.win) and str(info.final.get("short", {}).get("kind", "")) == tipo:
				return info
			au.gs.final_voltar()
	return {}


func _fim() -> void:
	for q in [["f11a_derrota_ko", "ko"], ["f11a_derrota_pontos", "points"]]:
		if not au._quer(q[0]):
			continue
		var info := await _perdida(q[1])
		au._estado = q[0]
		au._exigir(not info.is_empty(), au._estado, "existe uma derrota do tipo %s" % q[1])
		if info.is_empty():
			continue
		await au._abrir()
		await au._esperar(0.3)
		var fl := _fluxo()
		fl._abrir_final(info.final, false)
		await au._esperar(0.6)
		au._exigir(au._eh(fl.janela, "JanelaFinal"), au._estado, "a janela do fim abre")
		await au._ver(q[0])
		fl._fechar_final()
		au._exigir(au.gs.no_dojo() and au.gs.final_disponivel(), au._estado, "voltar ao dojo: a final continua disponível (custo zero)")
	if au._quer("f11a_derrota_jogada"):  # R2: a luta perdida inteira, ate a janela do fim aparecer (pega trava da fala do John, balao sem continuar)
		var inf := await _perdida("ko")
		au._estado = "f11a_derrota_jogada"
		au._exigir(not inf.is_empty(), au._estado, "existe uma derrota K.O. para jogar")
		if not inf.is_empty():
			await au._abrir()
			await au._esperar(0.3)
			var tl = _fluxo().tela
			tl.get_script().set("pular_entrada", true)
			tl.iniciar(inf)
			await au._esperar(0.2)
			Engine.time_scale = 6.0
			tl.ativa = true
			var guarda := 0
			while not au._eh(_fluxo().janela, "JanelaFinal") and guarda < 3000:
				guarda += 1
				if tl._balao.ativo() and tl._falando_apresentacao():
					tl._clique_geral()
				await au.process_frame
			Engine.time_scale = 1.0
			au._exigir(au._eh(_fluxo().janela, "JanelaFinal"), au._estado, "a luta perdida chega na janela do fim (%d quadros)" % guarda)
			await au._ver("f11a_derrota_jogada")
			_soltar(tl)
	if au._quer("f11a_vitoria"):
		var info: Dictionary = await _perdida("win")
		au._estado = "f11a_vitoria"
		au._exigir(not info.is_empty() and bool(info.final.win), au._estado, "a luta com atributos enormes é vitória")
		if not info.is_empty():
			await au._abrir()
			await au._esperar(0.3)
			var fl := _fluxo()
			fl._abrir_final(info.final, true)
			await au._esperar(0.6)
			await au._ver("f11a_vitoria")
