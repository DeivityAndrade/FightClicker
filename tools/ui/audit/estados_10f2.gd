extends RefCounted
## Estados do ui_audit.gd: Fase 10f2 (a região DOJO e o fim da Fase 10). A árvore com a região DOJO (0 e 4 nós), o botão PASSAR O POSTO no lugar
## do LUTAR! (calmo, aviso dos 10 min, volta completa, com a confirmação aberta) e os 6 pontos novos do rasgo do crítico.
## Os estados com renda usam o estado REAL do robô (tests/data/fase10f2_casos.json -> engine_states, Boxe Mão rápida: ~2×10¹¹/s na chegada),
## não os 14 bi/s da 10f1. Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES := [
	"f10f2_arvore_dojo_0", "f10f2_arvore_dojo_4", "f10f2_posto_calmo", "f10f2_posto_aviso", "f10f2_posto_completo", "f10f2_posto_janela",
	"f10f2_rasgo_1", "f10f2_rasgo_2", "f10f2_rasgo_3", "f10f2_rasgo_4", "f10f2_rasgo_5", "f10f2_rasgo_6",
]
const CASOS := "res://tests/data/fase10f2_casos.json"
const COMBO := "boxing@1"  # Boxe Mão rápida: o primeiro estado real do §5.3
const POTE := 64780
const NOS_DOJO := ["doj_margin", "doj_pencil", "doj_ring", "doj_day"]
const CAIXA_R := Rect2(214, 110, 48, 48)  # o "R" azul do dojo_bg com 8 px de folga
const ALVO := Rect2(273, 150, 98, 142)

var au
var casos: Dictionary


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _tela() -> Rect2:
	return Rect2(0, 0, 640, 360)


func _barra() -> Node:
	return au._cena.get_node("BarraBaixo")


## Carreira no dojo com o estado real do robô (renda, clique, aparelhos, reforços) + os nós extras da árvore; `segundos` = tempo de sala.
func _montar(extras: Array, segundos: float, legado: int = 1000000) -> void:
	if casos.is_empty():
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	var e: Dictionary = casos.engine_states.combos[COMBO].state
	au._novo_jogo()
	var gs = au.gs
	gs.risco_hud_ativo = false
	au._academia(str(e.art), (e.apparatus_owned as Array).duplicate(), float(e.training), str(e.art_apparatus), gs.lutas.adversarios.size())
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached", "dojo_reached"]:
		gs.permanente[k] = true
	gs.permanente["career_number"] = 3
	gs.permanente["legacy_total"] = legado
	gs.permanente["dojo_campaign"] = 3
	var nos: Array = (e.skill_nodes as Array).duplicate()
	for id in ["tpl_bell"] + extras:
		if not (id in nos):
			nos.append(id)
	gs.permanente["skill_nodes"] = nos
	gs.permanente["tree_last_node"] = str(nos.back())
	gs.nos_ativos_ids = nos.duplicate()
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "dojo"
	gs._escola._gravar_marco("dojo_arrival", {}, false)
	gs.escola["lines_seen"]["cl_primeiro_dojo"] = 3
	var hall_ids: Array = []
	for n in gs.hall_cfg.get("hall", {}).get("nodes", []):
		hall_ids.append(str(n.id))
	gs.escola["hall_nodes"] = hall_ids if bool(e.hall_full) else []
	var roster: Array = []
	for i in int(e.portraits_counted):
		roster.append({"honor": 1, "kind": "disciple"})
	gs.escola["roster"] = roster
	gs.aparelhos_montados_ids = (e.apparatus_owned as Array).duplicate() if e.has("apparatus_owned") else gs.aparelhos_montados_ids
	gs.foco = str(e.art_apparatus)
	gs.niveis_melhoria = {}
	for k in e.apparatus_levels:
		gs.niveis_melhoria[str(k)] = int(e.apparatus_levels[k])
	gs.geradores = {}
	for k in e.generators:
		if int(e.generators[k]) > 0:
			gs.geradores[str(k)] = int(e.generators[k])
	gs.geradores_pagos = {}
	for k in e.paid_generators:
		gs.geradores_pagos[str(k)] = int(e.paid_generators[k])
	gs.reforcos_comprados = (e.crew_upgrades as Array).duplicate()
	gs.grito_melhorias = int(e.megaphone)
	gs.aulas_escolinha = int(e.school_lessons)
	gs.material_escolinha = int(e.school_material)
	gs.nivel_metronomo = int(e.metronome_level)
	gs.nivel_luva = int(e.glove_level)
	gs.crew_click_comprado = int(e.crew_click) > 0
	gs.atributos = {"strength": float(e.attributes[0]), "agility": float(e.attributes[1]), "endurance": float(e.attributes[2])}
	gs.treino = float(e.training)
	gs.dinheiro = float(e.money_after_move)
	gs.dojo_estado = {"base": POTE, "s": segundos}
	gs._atualizar_passiva()
	gs._recalcular_bonus()


# ---------------------------------------------------------------------------------------------

func _rodar_fase10f2() -> void:
	if not _alguma():
		return
	await _arvore()
	await _posto()
	await _rasgo()


func _arvore() -> void:
	for q in [["f10f2_arvore_dojo_0", []], ["f10f2_arvore_dojo_4", NOS_DOJO]]:
		if not au._quer(q[0]):
			continue
		_montar(q[1], 30.0)
		var j: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		au._exigir(au._eh(j, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j, "JanelaMapa"):
			j.ir_para("doj_pencil" if (q[1] as Array).size() == 4 else "doj_margin")
			await au._esperar(0.6)
			var vistos: Array = j.nos_desenhados()
			for id in (NOS_DOJO if (q[1] as Array).size() == 4 else ["doj_margin"]):  # com 0 nós só a raiz da região está à vista
				au._exigir(id in vistos, au._estado, "o nó %s está desenhado" % id)
			au._exigir("dojo" in j.placas_desenhadas(), au._estado, "a plaquinha da região DOJO aparece (%s)" % str(j.placas_desenhadas()))
		await au._ver(q[0])


func _posto() -> void:
	var casos_posto := [["f10f2_posto_calmo", 60.0, false, false], ["f10f2_posto_aviso", 650.0, true, false],
		["f10f2_posto_completo", 2400.0, true, false], ["f10f2_posto_janela", 650.0, true, true]]
	for q in casos_posto:
		if not au._quer(q[0]):
			continue
		_montar(NOS_DOJO, float(q[1]))
		# desde a 11a a ÚLTIMA LUTA é o botão grande até a 1ª vitória; aqui vale a campanha seguinte (vitória de outra carreira): PASSAR O POSTO é o grande, sem o destaque fixo da 11b
		au.gs.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": 2}
		await au._abrir()
		await au._esperar(1.3)  # a barra relê a ação principal a cada 1 s
		au._estado = q[0]
		var gs = au.gs
		var acao: Dictionary = gs.acao_principal()
		au._exigir(str(acao.mode) == "retire" and bool(acao.highlight) == bool(q[2]), au._estado, "ação principal: %s" % str(acao))
		var b = _barra()
		au._exigir(not b._lutar.visible, au._estado, "no dojo o LUTAR! some")
		au._exigir(b._posto.visible, au._estado, "no dojo o PASSAR O POSTO grande aparece")
		au._exigir(not b._aposentar.visible, au._estado, "o ícone pequeno do canto fica escondido (uma ação, um botão)")
		au._exigir(b._posto.get_global_rect() == b._lutar.get_global_rect(), au._estado, "o botão está no lugar e no tamanho do LUTAR!")
		au._exigir(b._posto_texto.text == "PASSAR O POSTO", au._estado, "o texto é PASSAR O POSTO (%s)" % b._posto_texto.text)
		if bool(q[3]):
			b.definir_janela_aberta(true)
			au._exigir(b._posto.disabled, au._estado, "com janela aberta o botão apaga")
			b.definir_janela_aberta(false)
			var fluxo: Node = au._cena.get_node("Fluxo")
			b._posto.pressed.emit()
			await au._esperar(0.5)
			au._exigir(fluxo.janela != null, au._estado, "o clique abre a confirmação, não passa o posto")
			au._exigir(gs.no_dojo(), au._estado, "um clique só nunca passa o posto")
			au._exigir(b._posto.disabled, au._estado, "com a confirmação aberta o botão fica apagado")
		else:
			au._exigir(not b._posto.disabled, au._estado, "o botão está habilitado")
		await au._ver(q[0])
	if au._quer("f10f2_posto_calmo"):
		# fora do dojo: LUTAR! como hoje
		au._novo_jogo()
		await au._abrir()
		au._estado = "f10f2_posto_calmo"
		var b2 = _barra()
		au._exigir(b2._lutar.visible and not b2._posto.visible and b2._aposentar.visible, au._estado, "fora do dojo o LUTAR! e o ícone do canto ficam como hoje")


func _ponto(k: int) -> Array:
	if casos.is_empty():
		casos = JSON.parse_string(FileAccess.get_file_as_string(CASOS))
	for c in casos.tear_spots:
		if str(c.spot) == "dojo_tear_spot_%d" % k:
			return c.value
	return [0, 0, 0]


func _rasgo() -> void:
	for k in range(1, 7):
		var nome := "f10f2_rasgo_%d" % k
		if not au._quer(nome):
			continue
		_montar(NOS_DOJO, 30.0)
		await au._abrir()
		await au._esperar(0.4)
		au._estado = nome
		var sala = au._cena.get_node("Sala")
		var d = sala._dojo
		sala._clique_em(Vector2(336, 222))
		sala._clique_em(Vector2(340, 222))
		await au._esperar(0.1)
		var numeros: Array[Rect2] = []
		for n in sala._numeros:
			var r0: Rect2 = n.retangulo()
			if r0.size != Vector2.ZERO:
				numeros.append(r0)
		d._parar_rasgo()
		au.gs._dojo._rasgo_n = k - 1  # o rodízio: o ponto k é o da vez (os cliques acima podem ter criticado e andado o contador)
		au.gs._dojo.ao_critico_do_clique({"critico": true, "critico_real": true})
		await au._esperar(0.12)
		au._exigir(d.rasgo_aberto(), nome, "o rasgo está aberto")
		var r: Rect2 = d.retangulo_do_rasgo()
		var ponto: Array = _ponto(k)
		var x0 := 45.0 if int(ponto[2]) == 1 else 14.0
		au._exigir(r.position == Vector2(float(ponto[0]) + x0, float(ponto[1]) + 14.0), nome, "o ponto %d é o do design %s (%s)" % [k, str(ponto), au._fmt(r)])
		au._exigir(not r.intersects(CAIXA_R), nome, "o rasgo não cruza o R com 8 px de folga (%s)" % au._fmt(r))
		au._exigir(not r.intersects(ALVO), nome, "o rasgo não cobre o alvo")
		au._exigir(_tela().encloses(r), nome, "o rasgo cabe na tela")
		for nr in numeros:
			au._exigir(not r.intersects(nr.grow(2.0)), nome, "o rasgo não cobre os números do clique")
		au._exigir(d._rasgo.frame == 1, nome, "o quadro aberto do rasgo está na tela (quadro %d)" % d._rasgo.frame)
		await au._ver(nome)
