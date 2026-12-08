extends RefCounted
## Estados do ui_audit.gd: Fase 8b2 (Complexo Pico Azul). Cartão da mudança no centro (sem cinturão nacional: não existe; sem dinheiro:
## apagado; pronto), a chegada (sem cena, 1 balão do Osmar, crachá), a sala do complexo vazia e cheia com cada arte, a aba EQUIPE com a
## Comissão técnica e os 5 reforços, o cartão do aparelho com a 6ª melhoria (à venda e no máximo), o cartaz do James assinado (antes e
## depois do respeito, com zoom), a dica da Comissão, o mapa com a região ELITE fechada e aberta, o respeito do James (5 balões, 3,5 s cada,
## pulável, <= 20 s) e a janela de vitória com o texto novo da vaga. Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES := [
	"f8b2_mudar_travado", "f8b2_mudar_faltando", "f8b2_mudar_pronto", "f8b2_chegada", "f8b2_chegada_falou",
	"f8b2_complexo_vazio_boxe", "f8b2_complexo_cheio_boxe", "f8b2_complexo_cheio_jj", "f8b2_complexo_cheio_mt",
	"f8b2_equipe_comissao", "f8b2_equipe_reforcos", "f8b2_aparelho_6a", "f8b2_aparelho_6a_maximo",
	"f8b2_cartaz_assinado", "f8b2_cartaz_assinado_zoom", "f8b2_sem_cartaz", "f8b2_comissao_dica",
	"f8b2_mapa_elite_fechado", "f8b2_mapa_elite_aberto", "f8b2_mapa_elite_completo",
	"f8b2_respeito_1", "f8b2_respeito_5", "f8b2_respeito_pular", "f8b2_respeito_tempo",
	"f8b2_vitoria_vaga",
]
const FALAS_RESPEITO := [
	"estudei a escola o ano\ninteiro. achei defeito.",
	"só que o defeito era eu.\nvocês aprendem rápido.",
	"eu vim aqui pra rir\nda raízes. não ri.",
	"a escola de vocês é\nde verdade. eu vi.",
	"continuo querendo ganhar.\nmas agora com respeito.",
]
const IDS_RESPEITO := ["rival_jn_respect_1", "rival_jn_respect_2", "rival_jn_respect_3", "rival_jn_respect_4", "rival_jn_respect_5"]
const IDS_REFORCOS := ["staff_up_1", "staff_up_2", "staff_up_3", "staff_up_4", "staff_up_5"]

var au


func _init(auditor) -> void:
	au = auditor


func _tema() -> GDScript:
	return load("res://ui/ui_tema.gd")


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


func _sala() -> Node:
	return au._cena.get_node("Sala")


func _aparelhos(arte: String) -> Array:
	match arte:
		"bjj":
			return ["treadmill", "jump_rope", "grappling_dummy"]
		"muay_thai":
			return ["treadmill", "jump_rope", "kick_bag"]
	return ["treadmill", "jump_rope", "speed_bag"]


func _foco(arte: String) -> String:
	match arte:
		"bjj":
			return "grappling_dummy"
		"muay_thai":
			return "kick_bag"
	return "punching_bag"


## Carreira que venceu o campeão nacional (escada completa), no centro ou no complexo, com a arte pedida.
## `comissao` = unidades da Comissão técnica; `treino` alto para a 6ª melhoria e os reforços serem compráveis.
func _montar(arte: String, local: String, dinheiro: float, comissao: int = 0, treino: float = 4.0e10, nacional: bool = true) -> void:
	au._novo_jogo()
	au._academia(arte, _aparelhos(arte), treino, _foco(arte), au.gs.lutas.adversarios.size() if nacional else 13)
	au.gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	au.gs.permanente["regional_belts"] = 1
	au.gs.permanente["first_regional_belt_campaign"] = 1
	au.gs.permanente["national_belts"] = 1 if nacional else 0
	au.gs.permanente["first_national_belt_campaign"] = 1 if nacional else 0
	au.gs.permanente["career_number"] = 3
	au.gs.permanente["center_reached"] = true
	au.gs.local_id = local
	if local == "elite":
		au.gs.permanente["elite_reached"] = true
	au.gs.dinheiro = dinheiro
	au.gs.risco_hud_ativo = false
	for g in au.gs.dados.geradores:
		au.gs.geradores[g.id] = 30
	au.gs.geradores["center_students"] = 12
	if comissao > 0:
		au.gs.geradores["elite_staff"] = comissao
	au.gs._academia._atualizar_passiva()
	au.gs._recalcular_bonus()


func _com_cinco_melhorias() -> void:
	for ap in au.gs.dados.todos_aparelhos():
		au.gs.niveis_melhoria[ap.id] = 5


func _com_reforcos(n: int) -> void:
	var lista: Array = []
	for i in n:
		lista.append(IDS_REFORCOS[i])
	au.gs.reforcos_comprados = lista


func _marco(id: String) -> void:
	au.gs._escola._gravar_marco(id, {}, false)


func _cartao_texto(j: Node) -> String:
	var t := ""
	for l in j.find_children("*", "Label", true, false):
		if l.visible and str(l.text) != "":
			t += str(l.text).replace("\n", " / ") + " | "
	return t


func _rodar_fase8b2() -> void:
	if not _alguma():
		return
	await _mudanca()
	await _chegada()
	await _sala_do_complexo()
	await _loja()
	await _cartaz()
	await _mapa()
	await _respeito()
	await _vitoria()


# ---------------------------------------------------------------------------------------------
# Cartão da mudança (centro -> complexo)
# ---------------------------------------------------------------------------------------------

func _mudanca() -> void:
	if au._quer("f8b2_mudar_travado"):
		# Centro, o campeão nacional ainda de pé: o MUDAR do complexo não existe (critério 7).
		_montar("boxing", "center", 500000.0, 0, 4.0e8, false)
		await au._abrir()
		au._estado = "f8b2_mudar_travado"
		au._exigir(au.gs.estado_mudanca() == "none" or au.gs.estado_mudanca() == "locked", au._estado, "sem o cinturão nacional o estado da mudança é travado (%s)" % au.gs.estado_mudanca())
		au._exigir(au._botao_mudar() == null, au._estado, "sem o cinturão nacional não existe botão MUDAR")
		await au._ver("f8b2_mudar_travado")
	for q in [["f8b2_mudar_faltando", 60000.0, "missing"], ["f8b2_mudar_pronto", 250000.0, "ready"]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "center", float(q[1]))
		await au._abrir()
		au._estado = q[0]
		var m: Dictionary = au.gs.mudanca()
		au._exigir(str(m.get("state", "")) == q[2], au._estado, "estado da mudança %s (esperava %s)" % [str(m.get("state", "")), q[2]])
		var b: Button = au._botao_mudar()
		au._exigir(b != null, au._estado, "o botão MUDAR do complexo existe")
		if b != null:
			au._exigir(b.disabled == (q[2] == "missing"), au._estado, "botão %s" % ("apagado" if q[2] == "missing" else "aceso"))
			var t := _cartao_texto(b.get_parent())
			au._exigir(t.contains("PICO AZUL") or t.contains("COMPLEXO"), au._estado, "o cartão diz o complexo: %s" % t)
			au._exigir(t.contains("COMISSÃO"), au._estado, "o cartão diz a comissão técnica: %s" % t)
			if q[2] == "missing":
				au._exigir(t.contains("FALTA"), au._estado, "o cartão apagado diz quanto falta: %s" % t)
			# O ícone do cartão é o crachá do complexo (icon_move_elite), não a caixa de papelão.
			var achou := false
			for tr in b.get_parent().find_children("*", "TextureRect", true, false):
				if tr.texture != null and tr.texture == _tema().textura("icon_move_elite"):
					achou = true
			au._exigir(achou, au._estado, "o cartão usa o crachá icon_move_elite")
		var bloco: Node = au._cena.get_node("PainelProxima")
		var tp := _cartao_texto(bloco)
		au._exigir(tp.contains("COMPLEXO") or tp.contains("PICO AZUL"), au._estado, "o título do HUD pede a mudança para o complexo: %s" % tp)
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Chegada
# ---------------------------------------------------------------------------------------------

func _chegada() -> void:
	if not (au._quer("f8b2_chegada") or au._quer("f8b2_chegada_falou")):
		return
	_montar("boxing", "center", 250000.0)
	await au._abrir()
	au._estado = "f8b2_chegada"
	au.gs._ultimo_comentario = -1000.0  # o intervalo de 60 s entre comentários não vale no teste
	var b: Button = au._botao_mudar()
	au._exigir(b != null and not b.disabled, au._estado, "o MUDAR está aceso")
	if b != null:
		b.pressed.emit()
	await au._esperar(0.45)
	au._exigir(au.gs.local_id == "elite", au._estado, "mudou para o complexo (%s)" % au.gs.local_id)
	au._exigir(au.gs.cena_sala == "", au._estado, "a chegada ao complexo não toca cena")
	au._exigir(au.gs.marco("elite_arrival"), au._estado, "o marco elite_arrival foi gravado")
	au._exigir(au.gs.dinheiro >= 149999.0 and au.gs.dinheiro <= 150001.0, au._estado, "pagou $100.000 (sobra %s)" % str(au.gs.dinheiro))
	var bm: Button = au._botao_mudar()
	au._exigir(bm == null or bm.disabled, au._estado, "depois da chegada o cartão da mudança some ou fica apagado (9c1: o próximo local é o templo, ainda trancado)")
	var sala := _sala()
	au._exigir(sala._cracha != null and sala._cracha.visible, au._estado, "o crachá da chegada aparece")
	if sala._cracha != null:
		var rc: Rect2 = sala._cracha.get_global_rect()
		au._exigir(Rect2(0, 0, 640, 360).encloses(rc), au._estado, "o crachá cabe na tela: %s" % au._fmt(rc))
	if au._quer("f8b2_chegada"):
		await au._esperar(0.25)
		await au._ver("f8b2_chegada")
	if au._quer("f8b2_chegada_falou"):
		au._estado = "f8b2_chegada_falou"
		var guarda := 0.0
		while not au._balao().ativo() and guarda < 14.0:
			await au._esperar(0.2)
			guarda += 0.2
		au._exigir(au._balao().ativo(), au._estado, "o Osmar fala na chegada (balão aberto)")
		if au._balao().ativo():
			au._balao().completar()
			await au._esperar(0.2)
			au._exigir(str(au._balao().speaker) == "coach", au._estado, "quem fala é o Osmar (%s)" % str(au._balao().speaker))
			au._checar_balao(au._estado, "coach")
		await au._ver("f8b2_chegada_falou")


# ---------------------------------------------------------------------------------------------
# A sala do complexo
# ---------------------------------------------------------------------------------------------

func _conferir_complexo(nome: String, comissao_visivel: bool) -> void:
	au._estado = nome
	var sala := _sala()
	au._exigir(str(sala._bg_nome) == "elite_bg", nome, "o fundo é o do complexo (%s)" % str(sala._bg_nome))
	au._exigir(not sala._lampada.visible, nome, "no complexo a lâmpada da garagem não aparece")
	var lista: Array = sala._pessoas.get("elite_staff", [])
	var vis := 0
	for d in lista:
		if bool(d.sprite.visible):
			vis += 1
	au._exigir(vis == (1 if comissao_visivel else 0), nome, "Comissão técnica %s (desenhadas: %d)" % ["na parede" if comissao_visivel else "ausente", vis])
	if comissao_visivel and not lista.is_empty():
		au._exigir(str(lista[0].sprite.nome_sprite) == "elite_staff", nome, "a área da Comissão é o sprite elite_staff")
		au._exigir(lista[0].sprite.position.is_equal_approx(Vector2(432, 219)), nome, "a Comissão está no ponto do manifest (432, 219): %s" % str(lista[0].sprite.position))
	au._exigir(au.gs.texto_hud_local() == "TREINO x8", nome, "HUD do treino: %s" % au.gs.texto_hud_local())
	for ap in au.gs.aparelhos_da_carreira():
		var id := str(ap.id)
		if au.gs.aparelho_montado(id):
			var a = sala._anim_do(id)
			if a != null and a.visible:
				au._exigir(str(a.nome_sprite).ends_with("_elite"), nome, "o aparelho %s usa a folha do complexo (%s)" % [id, str(a.nome_sprite)])


func _sala_do_complexo() -> void:
	if not _quer_prefixo("f8b2_complexo_"):
		return
	if au._quer("f8b2_complexo_vazio_boxe"):
		_montar("boxing", "elite", 500000.0, 0, 6.0e8)
		await au._abrir()
		_conferir_complexo("f8b2_complexo_vazio_boxe", false)
		await au._ver("f8b2_complexo_vazio_boxe")
	for q in [["f8b2_complexo_cheio_boxe", "boxing"], ["f8b2_complexo_cheio_jj", "bjj"], ["f8b2_complexo_cheio_mt", "muay_thai"]]:
		if not au._quer(q[0]):
			continue
		_montar(str(q[1]), "elite", 500000.0, 25)
		_com_cinco_melhorias()
		await au._abrir()
		_conferir_complexo(q[0], true)
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Loja: Comissão, reforços, 6ª melhoria
# ---------------------------------------------------------------------------------------------

func _painel() -> Node:
	return au._cena.get_node("PainelLoja")


func _loja() -> void:
	if not (_quer_prefixo("f8b2_equipe_") or _quer_prefixo("f8b2_aparelho_")):
		return
	if au._quer("f8b2_equipe_comissao"):
		_montar("boxing", "elite", 500000.0, 3, 6.0e9)
		_com_cinco_melhorias()
		await au._abrir()
		var p := _painel()
		var item: Dictionary = p._gens.get("elite_staff", {})
		if not item.is_empty():
			p._rolar_a(minf(float(item.cartao.position.y) - 6.0, float(p._rolagem_max)))  # a Comissão (e o reforço sob ela) no alto da janela
		await au._esperar(0.2)
		au._estado = "f8b2_equipe_comissao"
		au._exigir(not item.is_empty() and item.cartao.visible, au._estado, "o cartão da Comissão técnica aparece na aba EQUIPE")
		if not item.is_empty() and item.cartao.visible:
			au._exigir(str(item.qtd.text) == "X3", au._estado, "a quantidade é X3 (%s)" % str(item.qtd.text))
			au._exigir(item.preco.text != "", au._estado, "o custo está visível (%s)" % str(item.preco.text))
			var pr1: Dictionary = p._refs.get("staff_up_1", {})
			au._exigir(not pr1.is_empty() and pr1.cartao.visible, au._estado, "o 1º reforço (precisa de 1) aparece sob a Comissão")
		await au._ver("f8b2_equipe_comissao")
	if au._quer("f8b2_equipe_reforcos"):
		_montar("boxing", "elite", 500000.0, 15, 6.0e10)
		_com_cinco_melhorias()
		_com_reforcos(2)
		await au._abrir()
		var p2 := _painel()
		var it2: Dictionary = p2._gens.get("elite_staff", {})
		if not it2.is_empty():
			p2._rolar_a(minf(float(it2.cartao.position.y) - 6.0, float(p2._rolagem_max)))
		await au._esperar(0.2)
		au._estado = "f8b2_equipe_reforcos"
		var vis := 0
		for id in IDS_REFORCOS:
			var r: Dictionary = p2._refs.get(id, {})
			if not r.is_empty() and r.cartao.visible:
				vis += 1
		au._exigir(vis == 5, au._estado, "com 15 unidades os 5 reforços da Comissão aparecem (%d)" % vis)
		var r1: Dictionary = p2._refs.get("staff_up_1", {})
		if not r1.is_empty():
			au._exigir(r1.botao.disabled, au._estado, "o reforço já comprado fica apagado (COMPRADO)")
		var r3: Dictionary = p2._refs.get("staff_up_3", {})
		if not r3.is_empty():
			au._exigir(not r3.botao.disabled, au._estado, "o 3º reforço (8B) está à venda com o Treino que o jogador tem")
		await au._ver("f8b2_equipe_reforcos")
	if au._quer("f8b2_aparelho_6a") or au._quer("f8b2_aparelho_6a_maximo"):
		for nome in ["f8b2_aparelho_6a", "f8b2_aparelho_6a_maximo"]:
			if not au._quer(nome):
				continue
			var max_: bool = nome.ends_with("maximo")
			_montar("boxing", "elite", 500000.0, 5, 6.0e10)
			for ap in au.gs.dados.todos_aparelhos():
				au.gs.niveis_melhoria[ap.id] = 6 if max_ else 5
			await au._abrir()
			var p3 := _painel()
			p3._rolar_a(p3._rolagem_max)
			await au._esperar(0.2)
			au._estado = nome
			for ap in au.gs.dados.todos_aparelhos():
				var id := str(ap.id)
				if not au.gs.aparelho_montado(id):
					continue
				var it: Dictionary = p3._ups[id]
				au._exigir(it.cartao.visible, au._estado, "o cartão do aparelho %s está visível" % id)
				var total := (au.gs.melhorias_do_aparelho(id) as Array).size()
				au._exigir(total == 6, au._estado, "o aparelho %s tem 6 melhorias no complexo (%d)" % [id, total])
				au._exigir(str(it.nivel.text) == ("6/6" if max_ else "5/6"), au._estado, "o contador do %s diz %s (%s)" % [id, "6/6" if max_ else "5/6", str(it.nivel.text)])
				if max_:
					au._exigir(it.botao.disabled, au._estado, "no máximo o botão do %s fica apagado" % id)
			await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# Cartaz do James assinado e dica da Comissão
# ---------------------------------------------------------------------------------------------

func _cartaz() -> void:
	if not (_quer_prefixo("f8b2_cartaz_") or au._quer("f8b2_sem_cartaz") or au._quer("f8b2_comissao_dica")):
		return
	if au._quer("f8b2_sem_cartaz"):
		_montar("boxing", "elite", 500000.0, 5)
		await au._abrir()
		au._estado = "f8b2_sem_cartaz"
		au._exigir(not _sala()._assinado.visible, au._estado, "antes do respeito o cartaz assinado não existe")
		au._exigir(_sala()._assinado_rect.size == Vector2.ZERO, au._estado, "e não tem área de clique")
		await au._ver("f8b2_sem_cartaz")
	for q in [["f8b2_cartaz_assinado", false], ["f8b2_cartaz_assinado_zoom", true]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "elite", 500000.0, 5)
		_marco("rival_respect")
		await au._abrir()
		au._estado = q[0]
		var sala := _sala()
		au._exigir(sala._assinado.visible and sala._assinado.nome_sprite == "wall_poster_james_signed_elite", au._estado, "depois do respeito o cartaz assinado aparece (%s)" % str(sala._assinado.nome_sprite))
		au._exigir(sala._assinado.position.is_equal_approx(Vector2(340, 66)), au._estado, "no ponto do manifest (340, 66): %s" % str(sala._assinado.position))
		var tip: String = sala._texto_parede(sala._assinado_rect.get_center())
		au._exigir(tip.contains("CARTAZ ASSINADO") and tip.contains("RECONHECE"), au._estado, "o hover diz CARTAZ ASSINADO...: %s" % tip.replace("\n", " / "))
		if q[1]:
			sala._hover_em(sala._assinado_rect.get_center())
			await au._esperar(0.4)
			au._exigir(sala._assinado_zoom != null and sala._assinado_zoom.visible, au._estado, "o zoom do cartaz assinado aparece")
			if sala._assinado_zoom != null:
				var rz: Rect2 = sala._assinado_zoom.get_global_rect()
				au._exigir(Rect2(0, 0, 640, 360).encloses(rz), au._estado, "o zoom cabe na tela: %s" % au._fmt(rz))
				au._exigir(not rz.intersects(Rect2(310, 180, 52, 94)), au._estado, "o zoom não cobre a zona do alvo: %s" % au._fmt(rz))
		await au._ver(q[0])
	if au._quer("f8b2_comissao_dica"):
		_montar("boxing", "elite", 500000.0, 5)
		await au._abrir()
		au._estado = "f8b2_comissao_dica"
		var s2 := _sala()
		var pos: Vector2 = s2._pessoas["elite_staff"][0].sprite.position
		var tip2: String = s2._texto_parede(pos + Vector2(0, -40))
		au._exigir(tip2.contains("Comissão") or tip2.contains("COMISSÃO"), au._estado, "a dica da Comissão aparece sobre ela: %s" % tip2.replace("\n", " / "))
		s2._hover_em(pos + Vector2(0, -40))
		await au._esperar(0.4)
		await au._ver("f8b2_comissao_dica")


# ---------------------------------------------------------------------------------------------
# Mapa da árvore: região ELITE
# ---------------------------------------------------------------------------------------------

func _mapa() -> void:
	if not _quer_prefixo("f8b2_mapa_"):
		return
	var base := ["body_jab", "gym_membership", "gym_league", "ctr_door", "ctr_metro_8"]
	if au._quer("f8b2_mapa_elite_fechado"):
		_montar("boxing", "center", 500000.0)
		au.gs.permanente["elite_reached"] = false
		au._f54_f6a._com_nos54(base, 9000)
		var j: Node = await au._f54_f6a._abrir_arvore()
		au._estado = "f8b2_mapa_elite_fechado"
		au._exigir(au._eh(j, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j, "JanelaMapa"):
			au._exigir(not ("elt_catraca" in j.nos_desenhados()), au._estado, "antes da 1ª mudança a região ELITE não aparece")
			au._exigir(not ("elite" in j.placas_desenhadas()), au._estado, "a plaquinha ELITE não aparece fechada")
			j.ir_para("ctr_metro_8")
			await au._esperar(0.4)
		await au._ver("f8b2_mapa_elite_fechado")
	for q in [["f8b2_mapa_elite_aberto", [], 20000], ["f8b2_mapa_elite_completo", ["elt_catraca", "elt_laudo", "elt_vestiario", "elt_pico"], 3000]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "elite", 500000.0, 3)
		au._f54_f6a._com_nos54(base + (q[1] as Array), int(q[2]))
		var j2: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		au._exigir(au._eh(j2, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j2, "JanelaMapa"):
			j2.ir_para("elt_catraca")
			await au._esperar(0.5)
			# Aberta sem nada comprado só a raiz (Catraca) aparece; os outros nascem quando o vizinho é comprado.
			var esperados: Array = ["elt_catraca"] if (q[1] as Array).is_empty() else ["elt_catraca", "elt_laudo", "elt_vestiario", "elt_pico"]
			for id in esperados:
				au._exigir(id in j2.nos_desenhados(), au._estado, "o nó %s está desenhado" % id)
			au._exigir("elite" in j2.placas_desenhadas(), au._estado, "a plaquinha da região ELITE aparece (%s)" % str(j2.placas_desenhadas()))
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Respeito do James (5 balões, 3,5 s cada, pulável)
# ---------------------------------------------------------------------------------------------

func _falas_respeito() -> Array:
	var lista: Array = []
	for i in 5:
		var texto: String = FALAS_RESPEITO[i]
		var l: Dictionary = au.gs.dialogos.linha(IDS_RESPEITO[i])
		if not l.is_empty():
			texto = str(au.gs.dialogos.texto_balao(l))
		lista.append({"id": IDS_RESPEITO[i], "speaker": "rival", "text": texto})
	return lista


## Luta contra o James preparado (índice 12) vencida; deixa a tela de luta aberta perto do fim com a lista do respeito no lugar da fala de depois.
## Devolve a tela já na fala de depois (balão 1 aberto). Esta lê `respect_falas`/`respect_seconds` do `lutar()` (contrato do Programador).
func _abrir_respeito() -> Node:
	var f = au._f8a1
	f._montar("boxing", 12, 1)
	au.gs.local_id = "center"
	var achada: Dictionary = f._buscar(12, "aggressive", func(r: Dictionary) -> bool: return bool(r.win) and bool(r.ko))
	if achada.is_empty():
		achada = f._buscar(12, "aggressive", func(r: Dictionary) -> bool: return bool(r.win))
	if achada.is_empty():
		achada = {"atr": f._atr(f._adv(12), [2.0, 2.0, 2.0]), "k": 5}
	f._montar("boxing", 12, 1)
	au.gs.local_id = "center"
	au.gs.permanente["elite_reached"] = true
	au.gs.permanente["elite_campaign"] = 1  # o complexo foi alcançado numa campanha anterior (a atual é a 3ª)
	au.gs.atributos = achada.atr.duplicate()
	au.gs.definir_tatica("aggressive")
	await au._abrir()
	au.gs.rng.seed = int(achada.k)
	var fluxo: Node = au._cena.get_node("Fluxo")
	fluxo.abrir_previa()
	await au._esperar(0.3)
	fluxo.janela.lutar_pedido.emit()
	await au._esperar(0.25)
	var tela: Node = fluxo.tela
	await f._pular_pre(tela)
	au._exigir(not (tela.luta.get("respect_falas", []) as Array).is_empty(), "f8b2_respeito_1", "lutar() traz o respeito (respect_falas) na 1ª vitória sobre o James preparado")
	if (tela.luta.get("respect_falas", []) as Array).is_empty():
		tela.luta["respect_falas"] = _falas_respeito()  # sem o jogo entregar, o verificador põe a lista só para a tela ser conferida
		tela.luta["outro_fala"] = {}
	tela.set_process(true)
	tela._clock = float(tela._fim_total) + 0.05
	await au._esperar(0.4)
	var guarda := 0.0
	while not tela._balao.ativo() and guarda < 8.0:
		await au._esperar(0.1)
		guarda += 0.1
	return tela


func _respeito() -> void:
	if not _quer_prefixo("f8b2_respeito_"):
		return
	var f = au._f8a1
	if au._quer("f8b2_respeito_1") or au._quer("f8b2_respeito_5") or au._quer("f8b2_respeito_pular"):
		var tela: Node = await _abrir_respeito()
		au._estado = "f8b2_respeito_1"
		au._exigir(tela._outro == 1, au._estado, "o respeito toca antes da janela de fim (estado %d)" % int(tela._outro))
		au._exigir((tela._ap_falas as Array).size() == 5, au._estado, "são 5 balões (%d)" % (tela._ap_falas as Array).size())
		au._exigir(tela._botao_pular.visible and tela._chip_pular.visible, au._estado, "o botão PULAR e a dica ESC aparecem")
		au._exigir(au._cena.get_node("Fluxo").janela == null, au._estado, "nenhuma janela por cima enquanto ele fala")
		au._exigir(str(tela._balao.id) == "rival_jn_respect_1", au._estado, "o 1º balão é rival_jn_respect_1 (%s)" % str(tela._balao.id))
		au._exigir(absf(tela._balao.duracao() - 3.5) < 0.05, au._estado, "cada balão dura 3,5 s (%.2f)" % tela._balao.duracao())
		tela._balao.completar()
		await au._esperar(0.2)
		f._conferir_balao(au._estado, tela)
		if au._quer("f8b2_respeito_1"):
			await au._ver("f8b2_respeito_1")
		if au._quer("f8b2_respeito_5"):
			# Clique avança 1 balão: 4 cliques duplos chegam ao último.
			var guarda := 0
			while str(tela._balao.id) != "rival_jn_respect_5" and guarda < 40:
				tela._clique_geral()
				await au._esperar(0.25)
				tela._clique_geral()
				await au._esperar(0.9)
				guarda += 1
			au._estado = "f8b2_respeito_5"
			au._exigir(str(tela._balao.id) == "rival_jn_respect_5", au._estado, "o clique avança até o 5º balão (%s)" % str(tela._balao.id))
			tela._balao.completar()
			await au._esperar(0.2)
			f._conferir_balao(au._estado, tela)
			await au._ver("f8b2_respeito_5")
		if au._quer("f8b2_respeito_pular"):
			au._estado = "f8b2_respeito_pular"
			var tela2: Node = tela if not au._quer("f8b2_respeito_5") else await _abrir_respeito()
			au._exigir(tela2._botao_pular.visible, au._estado, "o PULAR está na tela durante o respeito")
			await au._ver("f8b2_respeito_pular")
			tela2._botao_pular.pressed.emit()
			await au._esperar(0.4)
			au._exigir(not tela2._balao.ativo() and tela2._outro == 2, au._estado, "PULAR fecha tudo na hora (estado %d)" % int(tela2._outro))
	if au._quer("f8b2_respeito_tempo"):
		# Sozinho, sem clicar: os 5 balões passam em até 20 s (design: 17,5 s).
		var tela3: Node = await _abrir_respeito()
		au._estado = "f8b2_respeito_tempo"
		var t0 := Time.get_ticks_msec()
		var vistas := 0
		var ultimo := ""
		var guarda3 := 0.0
		while tela3._outro == 1 and guarda3 < 40.0:
			await au._esperar(0.05)
			guarda3 += 0.05
			if tela3._balao.ativo() and str(tela3._balao.id) != ultimo:
				ultimo = str(tela3._balao.id)
				vistas += 1
		var seg := float(Time.get_ticks_msec() - t0) / 1000.0
		print("TEMPO respeito %.1f s, %d balões" % [seg, vistas])
		au._exigir(vistas == 5, au._estado, "os 5 balões passaram sozinhos (%d)" % vistas)
		au._exigir(seg <= 20.0, au._estado, "o respeito inteiro dura %.1f s (limite 20 s)" % seg)
		await au._ver("f8b2_respeito_tempo")


# ---------------------------------------------------------------------------------------------
# Vitória sobre o campeão: o aviso novo da vaga
# ---------------------------------------------------------------------------------------------

func _vitoria() -> void:
	if not au._quer("f8b2_vitoria_vaga"):
		return
	var jn: Node = await au._f8b1._vitoria_centro("f8b2_vitoria_vaga", "boxing", 13, 1, "aggressive")
	if jn == null:
		return
	au._estado = "f8b2_vitoria_vaga"
	var t := _cartao_texto(jn)
	# 9b: com a liga mundial no jogo, o aviso de baixo vira o convite dela (league_world_invite_title)
	au._exigir(t.contains("A VAGA NO COMPLEXO ESPERA VOCÊ") or t.contains("CONVITE: LIGA MUNDIAL"), au._estado, "o aviso diz A VAGA NO COMPLEXO ou o CONVITE da liga mundial: %s" % t)
	au._exigir(not t.contains("PRÓXIMA VERSÃO"), au._estado, "o aviso de versão saiu")
	await au._ver("f8b2_vitoria_vaga")
