extends RefCounted
## Estados do ui_audit.gd: Fase 9c2 (região TEMPLO na árvore do Legado e "começar mais à frente"). Mapa com a região fechada, aberta e completa
## (nomes de até 18 letras, descrições de até 45), cartões dos nós TEMPLO, cartões dos 2 degraus (a linha DEGRAU n DE 2 e "SÓ VALE NA PRÓXIMA CAMPANHA"),
## o degrau comprado com a campanha viva, e as campanhas que NASCEM adiantadas (academia e centro): cartão de início com a linha COMEÇA NA ACADEMIA,
## a sala no local certo e a fala do Osmar. Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd). Receitas: docs/fases/fase9c2-api.md.

const TODAS := ["boxing", "bjj", "muay_thai"]
const NOMES := [
	"f9c2_mapa_templo_fechado", "f9c2_mapa_templo", "f9c2_mapa_templo_completo",
	"f9c2_cartao_tpl_gate", "f9c2_cartao_tpl_steps", "f9c2_cartao_tpl_bell",
	"f9c2_degrau_academia", "f9c2_degrau_centro", "f9c2_degrau_comprado", "f9c2_degrau_mapa",
	"f9c2_inicio_academia", "f9c2_inicio_academia_fala", "f9c2_inicio_centro", "f9c2_inicio_centro_fala", "f9c2_inicio_so_degrau",
]
const BASE := ["body_jab", "gym_membership", "gym_league", "ctr_door", "ctr_metro_8"]
const ELITE := ["elt_catraca", "elt_laudo", "elt_vestiario", "elt_pico"]

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer_prefixo(p: String) -> bool:
	for n in NOMES:
		if n.begins_with(p) and au._quer(n):
			return true
	return false


func _rodar_fase9c2() -> void:
	if not _alguma():
		return
	await _mapa_templo()
	await _degraus()
	await _inicio()


func _aparelhos(arte: String) -> Array:
	match arte:
		"bjj":
			return ["treadmill", "jump_rope", "grappling_dummy"]
		"muay_thai":
			return ["treadmill", "jump_rope", "kick_bag"]
	return ["treadmill", "jump_rope", "speed_bag"]


## Linhagem avançada (todas as travas) com os nós dados comprados e a campanha viva na academia.
func _preparar(nos: Array, templo: bool = true, legado: int = 900000, ativos: bool = true) -> void:
	au._novo_jogo()
	au._academia("boxing", _aparelhos("boxing"), 800.0)
	au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		au.gs.permanente[k] = 1
	au.gs.permanente["center_reached"] = true
	au.gs.permanente["elite_reached"] = true
	au.gs.permanente["temple_reached"] = templo
	au.gs._escola._gravar_marco("temple_notice_seen", {}, false)  # o aviso único do templo não aparece na frente do mapa
	au._f54_f6a._com_nos54(nos, legado, ativos)


## O cartão do nó cabe na janela e as linhas cabem sem corte.
func _conferir_cartao(j: Node, id: String, nome: String) -> Control:
	j.ir_para(id)
	await au._esperar(0.5)
	j.mostrar_cartao(id)
	await au._esperar(0.3)
	var c: Control = j.painel.get_node_or_null("CartaoNo")
	au._exigir(c != null, nome, "o cartão do nó %s abre" % id)
	if c != null:
		au._exigir(j.painel.get_global_rect().encloses(c.get_global_rect()), nome, "o cartão cabe na janela: %s" % au._fmt(c.get_global_rect()))
		for l in c.find_children("*", "Label", true, false):
			var lab := l as Label
			au._exigir(lab.get_combined_minimum_size().y <= lab.size.y + 0.5, nome, "o texto '%s' cabe nas linhas do cartão" % lab.text.left(24))
	return c


func _textos(c: Control) -> String:
	var t := ""
	if c == null:
		return t
	for l in c.find_children("*", "Label", true, false):
		t += (l as Label).text + " | "
	return t


# ---------------------------------------------------------------------------------------------
# Região TEMPLO
# ---------------------------------------------------------------------------------------------

func _mapa_templo() -> void:
	if au._quer("f9c2_mapa_templo_fechado"):
		_preparar(BASE + ELITE, false, 100000)
		var j: Node = await au._f54_f6a._abrir_arvore()
		au._estado = "f9c2_mapa_templo_fechado"
		au._exigir(au._eh(j, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j, "JanelaMapa"):
			j.ir_para("elt_pico")
			await au._esperar(0.4)
			au._exigir(not ("tpl_gate" in j.nos_desenhados()), au._estado, "sem a 1ª subida ao templo a região TEMPLO não aparece")
			au._exigir(not ("temple" in j.placas_desenhadas()), au._estado, "a plaquinha TEMPLO não aparece fechada")
		await au._ver("f9c2_mapa_templo_fechado")
	for q in [["f9c2_mapa_templo", [], 100000], ["f9c2_mapa_templo_completo", ["tpl_gate", "tpl_steps", "tpl_bell"], 1000]]:
		if not au._quer(q[0]):
			continue
		_preparar(BASE + ELITE + q[1], true, int(q[2]))
		var j2: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		au._exigir(au._eh(j2, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j2, "JanelaMapa"):
			j2.ir_para("tpl_gate")
			await au._esperar(0.6)
			for id in (["tpl_gate"] if (q[1] as Array).is_empty() else ["tpl_gate", "tpl_steps", "tpl_bell"]):
				au._exigir(id in j2.nos_desenhados(), au._estado, "o nó %s está desenhado" % id)
			au._exigir("temple" in j2.placas_desenhadas(), au._estado, "a plaquinha da região TEMPLO aparece (%s)" % str(j2.placas_desenhadas()))
		await au._ver(q[0])
	for id in ["tpl_gate", "tpl_steps", "tpl_bell"]:
		var nome: String = "f9c2_cartao_" + id
		if not au._quer(nome):
			continue
		_preparar(BASE + ELITE + (["tpl_gate"] if id != "tpl_gate" else []), true, 100000)
		var j3: Node = await au._f54_f6a._abrir_arvore()
		au._estado = nome
		if au._eh(j3, "JanelaMapa"):
			var c: Control = await _conferir_cartao(j3, id, nome)
			var t: String = _textos(c)
			au._exigir(t.contains("LEGADO") or t.length() > 10, nome, "o cartão traz o texto do nó (%s)" % t)
		await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# Nós de degrau
# ---------------------------------------------------------------------------------------------

func _degraus() -> void:
	if not _quer_prefixo("f9c2_degrau_"):
		return
	for q in [["f9c2_degrau_academia", "ctr_start_gym", BASE + ELITE, "DEGRAU 1 DE 2", "ACADEMIA"], ["f9c2_degrau_centro", "elt_start_center", BASE + ELITE, "DEGRAU 2 DE 2", "CENTRO"]]:
		if not au._quer(q[0]):
			continue
		_preparar(q[2], true, 900000)
		var j: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		if au._eh(j, "JanelaMapa"):
			var item: Dictionary = j._por_id.get(q[1], {})
			au._exigir(item.has("start_step"), au._estado, "o item do mapa traz start_step")
			var c: Control = await _conferir_cartao(j, str(q[1]), str(q[0]))
			var t: String = _textos(c)
			au._exigir(t.contains(str(q[3])), au._estado, "o cartão diz %s (%s)" % [q[3], t])
			au._exigir(t.contains("PRÓXIMO"), au._estado, "a faixa diz que só vale no próximo (%s)" % t)
		await au._ver(q[0])
	if au._quer("f9c2_degrau_comprado"):
		_preparar(BASE + ELITE + ["ctr_start_gym"], true, 900000, false)
		var j2: Node = await au._f54_f6a._abrir_arvore()
		au._estado = "f9c2_degrau_comprado"
		au._exigir(au.gs.local_id == "gym", au._estado, "comprar o degrau com a campanha viva não muda o local agora (%s)" % au.gs.local_id)
		if au._eh(j2, "JanelaMapa"):
			var c2: Control = await _conferir_cartao(j2, "ctr_start_gym", "f9c2_degrau_comprado")
			var t2: String = _textos(c2)
			au._exigir(t2.contains("APRENDIDO"), au._estado, "o degrau comprado diz APRENDIDO (%s)" % t2)
			au._exigir(t2.contains("PRÓXIMO") or t2.contains("PRÓXIMA"), au._estado, "a faixa diz que vale no próximo (%s)" % t2)
		await au._ver("f9c2_degrau_comprado")
	if au._quer("f9c2_degrau_mapa"):
		_preparar(BASE + ELITE + ["ctr_start_gym"], true, 900000)
		var j3: Node = await au._f54_f6a._abrir_arvore()
		au._estado = "f9c2_degrau_mapa"
		if au._eh(j3, "JanelaMapa"):
			j3.ir_para("ctr_start_gym")
			await au._esperar(0.6)
			for id in ["ctr_start_gym", "elt_start_center"]:
				au._exigir(id in j3.nos_desenhados(), au._estado, "o nó de degrau %s está desenhado" % id)
		await au._ver("f9c2_degrau_mapa")


# ---------------------------------------------------------------------------------------------
# A campanha que NASCE adiantada
# ---------------------------------------------------------------------------------------------

## Linhagem com os degraus comprados e a campanha recomeçada (nasce no local do degrau). Abre a cena e mostra o cartão de início.
func _nascer(nivel: int, nos_extra: Array) -> bool:
	au._novo_jogo()
	au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
	for k in ["regional_belts", "national_belts", "world_belts"]:
		au.gs.permanente[k] = 1
	au.gs.permanente["center_reached"] = true
	au.gs.permanente["elite_reached"] = true
	au.gs.permanente["temple_reached"] = true
	au.gs.permanente["career_number"] = 4
	au.gs._escola._gravar_marco("temple_notice_seen", {}, false)
	au.gs._escola._gravar_marco("cena_primeira_academia", {}, false)  # a linhagem já passou pela 1ª chegada à academia: o Osmar está desenhado lá
	var nos: Array = nos_extra.duplicate()
	nos.append("ctr_start_gym")
	if nivel >= 2:
		nos.append("elt_start_center")
	au.gs.permanente["skill_nodes"] = nos
	au.gs.permanente["legacy_total"] = 900000
	au.gs.escola["lines_seen"] = {"cl_primeira_academia": 1, "cl_primeiro_centro": 2}  # a linhagem já viu as falas das 1ªs chegadas (o jogo real rearma a fala se faltar)
	au.gs._carreira._reiniciar_campanha()
	au.gs.escolher_arte("boxing", 1)
	await au._abrir()
	return au.gs.start_nivel == nivel


func _inicio() -> void:
	if not _quer_prefixo("f9c2_inicio_"):
		return
	for q in [["f9c2_inicio_academia", 1, "gym", "ACADEMIA", BASE], ["f9c2_inicio_centro", 2, "center", "CENTRO", BASE + ELITE], ["f9c2_inicio_so_degrau", 1, "gym", "ACADEMIA", []]]:
		var nome: String = q[0]
		if not (au._quer(nome) or au._quer(nome + "_fala")):
			continue
		var ok: bool = await _nascer(int(q[1]), q[4])
		au._estado = nome
		au._exigir(ok, nome, "a campanha nasceu no degrau %d (start_nivel %d)" % [int(q[1]), au.gs.start_nivel])
		au._exigir(au.gs.local_id == str(q[2]), nome, "o local é %s (%s)" % [q[2], au.gs.local_id])
		au._exigir(au.gs.cena_sala == "", nome, "sem cena de 1ª chegada (%s)" % au.gs.cena_sala)
		var dados: Dictionary = au.gs.cartao_inicio()
		au._exigir(int(dados.get("start_level", 0)) == int(q[1]) and str(dados.get("start_text", "")) != "", nome, "o cartão traz start_level e start_text (%s)" % str(dados))
		au._cena.get_node("Fluxo")._ao_nova_carreira_iniciada(dados)
		await au._esperar(0.4)
		var cartao: Node = au._cena.get_node("Fluxo").cartao
		au._exigir(cartao != null and is_instance_valid(cartao), nome, "o cartão de início abre")
		if cartao != null and is_instance_valid(cartao):
			var t: String = _textos(cartao)
			au._exigir(t.contains("COMEÇA") or t.contains("COMECA"), nome, "o cartão tem a linha COMEÇA NA... (%s)" % t)
			au._exigir(t.contains(str(q[3])), nome, "o cartão diz %s (%s)" % [q[3], t])
			au._exigir(Rect2(0, 0, 640, 360).encloses(cartao.get_global_rect()), nome, "o cartão cabe na tela: %s" % au._fmt(cartao.get_global_rect()))
		if au._quer(nome):
			await au._ver(nome)
		if au._quer(nome + "_fala"):
			au._estado = nome + "_fala"
			var fl: Node = au._cena.get_node("Fluxo")
			if fl.cartao != null and is_instance_valid(fl.cartao):
				fl.cartao.fechar()
			au.gs._ultimo_comentario = -1000.0  # o intervalo de 60 s entre comentários já passou (o jogo real espera por ele)
			au.gs.disparar_gatilho("start_ahead_first_" + str(q[2]))
			var guarda := 0.0
			while not au._balao().ativo() and guarda < 14.0:
				await au._esperar(0.2)
				guarda += 0.2
			au._exigir(au._balao().ativo(), au._estado, "o balão do Osmar abre na campanha adiantada")
			if au._balao().ativo():
				au._balao().completar()
				await au._esperar(0.3)
				au._exigir(str(au._balao().id) == ("cl_comeco_academia" if str(q[2]) == "gym" else "cl_comeco_centro"), au._estado, "a fala é a do começo adiantado (%s)" % str(au._balao().id))
				au._checar_balao(au._estado, "coach")
			await au._ver(nome + "_fala")
