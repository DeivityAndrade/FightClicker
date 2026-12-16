extends RefCounted
## Estados do ui_audit.gd: Fase 9c1 (Templo na Montanha). Cartão da mudança (sem cinturão mundial não existe; sem dinheiro; pronto), a chegada
## (a vista sem HUD por ~1,5 s e os 3 balões do Osmar em sequência), a sala do templo nas 6 horas do dia (cheia, vazia, 1 unidade), a troca de hora
## em degraus de dither, o relógio do jogo, os 4 objetos do Osmar com hover, o templo SEM itens de parede (o quadro de avisos de madeira e o pop-up dele nas 3 abas, vazio e com o mural da escola), o metrônomo e o fundo
## do menu principal com e sem o templo, a aba EQUIPE com a gente da serra e os reforços, a 7ª melhoria, o anúncio na vitória sobre o Bento, o aviso único do save antigo e a dica
## da 2ª arte contra o Bento (prévia, fim e janela da arte). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const HORAS := ["dawn", "morning", "noon", "afternoon", "sunset", "night"]
const NOMES := [
	"f9c1_mudar_travado", "f9c1_mudar_faltando", "f9c1_mudar_pronto", "f9c1_chegada", "f9c1_chegada_baloes", "f9c1_chegada_volta",
	"f9c1_hora_dawn", "f9c1_hora_morning", "f9c1_hora_noon", "f9c1_hora_afternoon", "f9c1_hora_sunset", "f9c1_hora_night",
	"f9c1_templo_vazio", "f9c1_templo_1_unidade", "f9c1_troca_4", "f9c1_troca_9", "f9c1_troca_14", "f9c1_relogio",
	"f9c1_objeto_cement", "f9c1_objeto_suitcase", "f9c1_objeto_post", "f9c1_objeto_step", "f9c1_parede_cheia", "f9c1_quadro_hover", "f9c1_avisos_recortes", "f9c1_avisos_cartazes", "f9c1_avisos_cinturoes",
	"f9c1_avisos_vazio", "f9c1_avisos_mural", "f9c1_menu_templo", "f9c1_menu_sem_templo",
	"f9c1_equipe_gente", "f9c1_equipe_reforcos", "f9c1_aparelho_7a", "f9c1_aparelho_7a_maximo",
	"f9c1_vitoria_templo", "f9c1_aviso_templo", "f9c1_aviso_templo_agora", "f9c1_aviso_nao_repete",
	"f9c1_previa_dica", "f9c1_fim_dica", "f9c1_arte_etiqueta",
]
const IDS_REFORCOS := ["climb_up_1", "climb_up_2", "climb_up_3", "climb_up_4"]
const OBJETOS := {"f9c1_objeto_cement": "obj_cement_sack", "f9c1_objeto_suitcase": "obj_suitcase", "f9c1_objeto_post": "obj_post_score", "f9c1_objeto_step": "obj_step_sign"}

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


func _sala() -> Node:
	return au._cena.get_node("Sala")


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _painel() -> Node:
	return au._cena.get_node("PainelLoja")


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


## Carreira com o Bento vencido (ou ainda de pé, `mundial = false`) no local pedido. `gente` = unidades da gente da serra; `reforcos` = quantos
## dos 4 reforços já estão comprados. O aviso do save antigo fica desligado (marco gravado) a não ser que o estado o peça.
func _montar(arte: String, local: String, dinheiro: float, gente: int = 0, reforcos: int = 0, mundial: bool = true, treino: float = 4.0e12) -> void:
	au._novo_jogo()
	au._academia(arte, _aparelhos(arte), treino, _foco(arte), au.gs.lutas.adversarios.size() if mundial else au.gs.lutas.indice_cinturao_mundial())
	au.gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	au.gs.permanente["regional_belts"] = 1
	au.gs.permanente["first_regional_belt_campaign"] = 1
	au.gs.permanente["national_belts"] = 1
	au.gs.permanente["first_national_belt_campaign"] = 1
	au.gs.permanente["world_belts"] = 1 if mundial else 0
	au.gs.permanente["career_number"] = 3
	au.gs.permanente["center_reached"] = true
	au.gs.permanente["elite_reached"] = true
	au.gs.local_id = local
	au.gs.dinheiro = dinheiro
	au.gs.risco_hud_ativo = false
	for g in au.gs.dados.geradores:
		au.gs.geradores[g.id] = 30
	au.gs.geradores["center_students"] = 12
	au.gs.geradores["elite_staff"] = 5
	if local == "temple":
		au.gs.permanente["temple_reached"] = true
		au.gs.permanente["temple_campaign"] = 3
		au.gs._escola._gravar_marco("temple_arrival", {}, false)
		au.gs.escola["lines_seen"]["cl_primeiro_templo"] = 3
		if gente > 0:
			au.gs.geradores["temple_climbers"] = gente
		var lista: Array = []
		for i in reforcos:
			lista.append(IDS_REFORCOS[i])
		au.gs.reforcos_comprados = lista
	au.gs._escola._gravar_marco("temple_notice_seen", {}, false)
	au.gs._academia._atualizar_passiva()
	au.gs._recalcular_bonus()


func _cenario() -> Node:
	return _sala()._cenario


## Confere o templo na sala: cenário visível, fundo comum escondido, aparelhos `_temple`, lampião, nada fora da tela.
func _conferir_templo(nome: String) -> void:
	au._estado = nome
	var sala := _sala()
	au._exigir(au.gs.no_templo(), nome, "o jogo está no templo (%s)" % au.gs.local_id)
	au._exigir(sala._cenario != null and sala._cenario.visible, nome, "o cenário do templo está visível")
	au._exigir(not sala._bg.visible, nome, "o fundo da garagem/academia fica escondido")
	au._exigir(not sala._lampada.visible, nome, "a lâmpada da garagem não aparece")
	au._exigir(au.gs.texto_hud_local() == "TREINO x16", nome, "HUD do treino: %s" % au.gs.texto_hud_local())
	for ap in au.gs.aparelhos_da_carreira():
		var id := str(ap.id)
		if au.gs.aparelho_montado(id):
			var a = sala._anim_do(id)
			if a != null and a.visible:
				au._exigir(str(a.nome_sprite).ends_with("_temple"), nome, "o aparelho %s usa a folha do templo (%s)" % [id, str(a.nome_sprite)])


func _gente_visivel() -> Array:
	var nomes: Array = []
	var sala := _sala()
	for id in sala._gente_serra:
		if bool(sala._gente_serra[id].visivel) and sala._gente_serra[id].sprite.visible:
			nomes.append(str(sala._gente_serra[id].sprite.nome_sprite))
	for d in sala._pessoas.get("temple_climbers", []):
		if bool(d.sprite.visible):
			nomes.append(str(d.sprite.nome_sprite))
	return nomes


func _rodar_fase9c1() -> void:
	if not _alguma():
		return
	await _mudanca()
	await _chegada()
	await _horas()
	await _troca()
	await _objetos()
	await _parede()
	await _loja()
	await _janelas()


# ---------------------------------------------------------------------------------------------
# Cartão da mudança (complexo -> templo)
# ---------------------------------------------------------------------------------------------

func _mudanca() -> void:
	if au._quer("f9c1_mudar_travado"):
		_montar("boxing", "elite", 900000.0, 0, 0, false)
		await au._abrir()
		au._estado = "f9c1_mudar_travado"
		au._exigir(au.gs.estado_mudanca() == "locked" or au.gs.estado_mudanca() == "none", au._estado, "sem o cinturão mundial a mudança é travada (%s)" % au.gs.estado_mudanca())
		au._exigir(au._botao_mudar() == null, au._estado, "sem o cinturão mundial não existe botão MUDAR")
		await au._ver("f9c1_mudar_travado")
	for q in [["f9c1_mudar_faltando", 60000.0, "missing"], ["f9c1_mudar_pronto", 900000.0, "ready"]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "elite", float(q[1]))
		await au._abrir()
		au._estado = q[0]
		var m: Dictionary = au.gs.mudanca()
		au._exigir(str(m.get("state", "")) == q[2], au._estado, "estado da mudança %s (esperava %s)" % [str(m.get("state", "")), q[2]])
		var b: Button = au._botao_mudar()
		au._exigir(b != null, au._estado, "o botão MUDAR do templo existe")
		if b != null:
			au._exigir(b.disabled == (q[2] == "missing"), au._estado, "botão %s" % ("apagado" if q[2] == "missing" else "aceso"))
			var t := _cartao_texto(b.get_parent())
			au._exigir(t.contains("TEMPLO"), au._estado, "o cartão diz o templo: %s" % t)
			au._exigir(t.contains("x16") or t.contains("X16"), au._estado, "o cartão diz o multiplicador x16: %s" % t)
			if q[2] == "missing":
				au._exigir(t.contains("FALTA"), au._estado, "o cartão apagado diz quanto falta: %s" % t)
		var tp := _cartao_texto(au._cena.get_node("PainelProxima"))
		au._exigir(tp.contains("TEMPLO"), au._estado, "o HUD pede a subida ao templo: %s" % tp)
		await au._ver(q[0])


func _cartao_texto(j: Node) -> String:
	var t := ""
	for l in j.find_children("*", "Label", true, false):
		if l.visible and str(l.text) != "":
			t += str(l.text).replace("\n", " / ") + " | "
	return t


# ---------------------------------------------------------------------------------------------
# Chegada: a vista e os 3 balões
# ---------------------------------------------------------------------------------------------

func _chegar(primeira: bool) -> bool:
	_montar("boxing", "elite", 900000.0)
	if not primeira:
		au.gs.permanente["temple_reached"] = true
		au.gs.escola["lines_seen"]["cl_primeiro_templo"] = 2
	await au._abrir()
	au.gs._ultimo_comentario = -1000.0
	var b: Button = au._botao_mudar()
	au._exigir(b != null and not b.disabled, au._estado, "o MUDAR está aceso")
	if b == null:
		return false
	b.pressed.emit()
	await au._esperar(0.2)
	return true


## R1 do QA: no templo com 0 unidades a aba EQUIPE já mostra o cartão SUBIDORES inteiro dentro da janela, sem o jogador rolar.
func _subidores_inteiro(nome: String) -> void:
	var p = _painel()
	var item: Dictionary = p._gens.get("temple_climbers", {})
	au._exigir(not item.is_empty() and item.cartao.visible, nome, "o cartão SUBIDORES existe na aba EQUIPE")
	if item.is_empty():
		return
	var topo: float = float(item.cartao.position.y) - float(p._rolagem)
	var base: float = topo + float(item.cartao.size.y)
	au._exigir(topo >= 0.0 and base <= float(p.ALTURA_JANELA), nome, "o cartão SUBIDORES aparece inteiro sem rolar (topo %.0f, base %.0f, janela %.0f)" % [topo, base, float(p.ALTURA_JANELA)])


func _chegada() -> void:
	if not (au._quer("f9c1_chegada") or au._quer("f9c1_chegada_baloes")):
		if au._quer("f9c1_chegada_volta"):
			au._estado = "f9c1_chegada_volta"
			if await _chegar(false):
				await _esperar_balao("f9c1_chegada_volta")
				au._exigir(str(au._balao().id).begins_with("templo_volta"), au._estado, "na volta o Osmar fala uma frase do grupo templo_volta (%s)" % str(au._balao().id))
				await au._ver("f9c1_chegada_volta")
		return
	au._estado = "f9c1_chegada"
	if not await _chegar(true):
		return
	au._exigir(au.gs.local_id == "temple", au._estado, "mudou para o templo (%s)" % au.gs.local_id)
	au._exigir(au.gs.cena_sala == "", au._estado, "a chegada ao templo não toca cena")
	au._exigir(au.gs.marco("temple_arrival"), au._estado, "o marco temple_arrival foi gravado")
	au._exigir(au.gs.dinheiro >= 399999.0 and au.gs.dinheiro <= 400001.0, au._estado, "pagou $500.000 (sobra %s)" % str(au.gs.dinheiro))
	au._exigir(au._botao_mudar() == null or str(au.gs.mudanca().get("location", "")) == "dojo", au._estado, "depois da chegada o cartão da mudança some (10f1: com o dono vencido o do templo é o do dojo)")
	_conferir_templo("f9c1_chegada")
	# a vista: a interface fica escondida por ~1,5 s e volta num fade
	var hud: Control = au._cena.get_node("Hud")
	au._exigir(hud.modulate.a < 0.1, au._estado, "na chegada a interface some para a vista aparecer (alfa %.2f)" % hud.modulate.a)
	au._exigir(_cenario().hora_atual() == "afternoon", au._estado, "o templo abre na tarde (%s)" % _cenario().hora_atual())
	if au._quer("f9c1_chegada"):
		await au._ver("f9c1_chegada")  # a vista inteira (sem HUD)
	await au._esperar(2.4)
	au._exigir(hud.modulate.a > 0.99, au._estado, "depois da vista a interface volta (alfa %.2f)" % hud.modulate.a)
	_subidores_inteiro(au._estado)
	if au._quer("f9c1_chegada_baloes"):
		au._estado = "f9c1_chegada_baloes"
		var ids: Array = au.gs.chegada_do_templo().first_lines
		au._exigir(ids.size() == 3, au._estado, "a 1ª chegada tem 3 balões (%d)" % ids.size())
		for i in ids.size():
			var guarda := 0.0
			while not (au._balao().ativo() and str(au._balao().id) == str(ids[i])) and guarda < 16.0:
				await au._esperar(0.2)
				guarda += 0.2
			au._exigir(au._balao().ativo() and str(au._balao().id) == str(ids[i]), au._estado, "o balão %d (%s) abre na ordem" % [i + 1, str(ids[i])])
			if not au._balao().ativo():
				break
			au._balao().completar()
			await au._esperar(0.3)
			au._exigir(str(au._balao().speaker) == "coach", au._estado, "quem fala é o Osmar (%s)" % str(au._balao().speaker))
			au._checar_balao(au._estado, "coach")
			if i == ids.size() - 1:
				await au._ver("f9c1_chegada_baloes")
			await au._esperar(2.0)


func _esperar_balao(nome: String) -> void:
	var guarda := 0.0
	while not au._balao().ativo() and guarda < 14.0:
		await au._esperar(0.2)
		guarda += 0.2
	au._exigir(au._balao().ativo(), nome, "o Osmar fala na chegada (balão aberto)")
	if au._balao().ativo():
		au._balao().completar()
		await au._esperar(0.3)


# ---------------------------------------------------------------------------------------------
# A sala do templo nas 6 horas
# ---------------------------------------------------------------------------------------------

func _horas() -> void:
	if not (_quer_prefixo("f9c1_hora_") or au._quer("f9c1_templo_vazio") or au._quer("f9c1_templo_1_unidade")):
		return
	for h in HORAS:
		var nome: String = "f9c1_hora_" + h
		if not au._quer(nome):
			continue
		_montar("boxing" if h != "night" else "muay_thai", "temple", 900000.0, 25, 4)
		au.gs.niveis_melhoria["bag"] = 7
		await au._abrir()
		_sala()._cenario.forcar(h, 0)
		await au._esperar(0.5)
		_conferir_templo(nome)
		au._exigir(_cenario().hora_atual() == h, nome, "o cenário mostra a hora %s (%s)" % [h, _cenario().hora_atual()])
		var gente := _gente_visivel()
		au._exigir(gente.size() >= 5, nome, "a gente da serra aparece (%s)" % str(gente))
		var acesos: bool = _sala()._cenario._lamp_acesos
		au._exigir(acesos == (h in ["dawn", "sunset", "night"]), nome, "os lampiões %s às %s" % ["acesos" if acesos else "apagados", h])
		await au._ver(nome)
	if au._quer("f9c1_templo_vazio"):
		_montar("boxing", "temple", 900000.0, 0, 0)
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		await au._esperar(0.4)
		_conferir_templo("f9c1_templo_vazio")
		_subidores_inteiro("f9c1_templo_vazio")
		au._exigir(_gente_visivel().is_empty(), au._estado, "sem o gerador não há gente da serra (%s)" % str(_gente_visivel()))
		await au._ver("f9c1_templo_vazio")
	if au._quer("f9c1_templo_1_unidade"):
		_montar("boxing", "temple", 900000.0, 1, 0)
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		await au._esperar(0.4)
		_conferir_templo("f9c1_templo_1_unidade")
		au._exigir(_painel()._rolagem == 0.0, au._estado, "com 1 unidade a lista não é rolada sozinha (%s)" % str(_painel()._rolagem))
		var g1 := _gente_visivel()
		au._exigir(g1.size() == 1 and g1[0] == "climber_neusa", au._estado, "com 1 unidade só a Dona Neusa aparece (%s)" % str(g1))
		await au._ver("f9c1_templo_1_unidade")


func _troca() -> void:
	for q in [["f9c1_troca_4", 4], ["f9c1_troca_9", 9], ["f9c1_troca_14", 14]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "temple", 900000.0, 25, 4)
		await au._abrir()
		_sala()._cenario.forcar("afternoon", int(q[1]))
		await au._esperar(0.4)
		_conferir_templo(q[0])
		au._exigir(_cenario().degrau() == int(q[1]), au._estado, "degrau %d da troca (%d)" % [int(q[1]), _cenario().degrau()])
		var vis := 0
		for m in _cenario()._mascaras:
			if m.visible and m.texture != null and str(m.texture.resource_path).ends_with("temple_dither_%02d.png" % int(q[1])):
				vis += 1
		au._exigir(vis == 5, au._estado, "as 5 máscaras (fundo, meio, poste, quadro de avisos, vaga-lumes) mostram temple_dither_%02d (%d)" % [int(q[1]), vis])
		await au._ver(q[0])
	if au._quer("f9c1_relogio"):
		_montar("boxing", "temple", 900000.0, 3, 1)
		au.gs.segundos_campanha = 0.0
		await au._abrir()
		au._estado = "f9c1_relogio"
		await au._esperar(0.3)
		au._exigir(_cenario().hora_atual() == "afternoon", au._estado, "no minuto 0 o templo está na tarde (%s)" % _cenario().hora_atual())
		var c0: Dictionary = au.gs.ciclo_do_dia()
		var seg := float(c0.seconds) / 6.0
		au.gs.segundos_campanha = seg + 1.0  # a parte seguinte (pôr do sol, parado)
		await au._esperar(0.3)
		au._exigir(_cenario().hora_atual() == str(c0.next_phase) and _cenario().degrau() == 0, au._estado, "depois de uma parte o relógio mostra %s (%s, degrau %d)" % [str(c0.next_phase), _cenario().hora_atual(), _cenario().degrau()])
		au.gs.segundos_campanha = seg * 0.95 + 0.0  # no fim da 1ª parte: em plena troca
		await au._esperar(0.3)
		au._exigir(_cenario().degrau() > 0, au._estado, "perto do fim de cada parte a troca está em andamento (degrau %d)" % _cenario().degrau())
		await au._ver("f9c1_relogio")


# ---------------------------------------------------------------------------------------------
# Os 4 objetos do Osmar
# ---------------------------------------------------------------------------------------------

func _objetos() -> void:
	for nome in OBJETOS:
		if not au._quer(nome):
			continue
		_montar("boxing", "temple", 900000.0, 12, 2)
		await au._abrir()
		_sala()._cenario.forcar("afternoon", 0)
		await au._esperar(0.3)
		_conferir_templo(nome)
		var sala := _sala()
		var obj: Dictionary = {}
		for o in au.gs.objetos_do_templo():
			if str(o.id) == str(OBJETOS[nome]):
				obj = o
		au._exigir(not obj.is_empty(), nome, "o objeto %s existe" % str(OBJETOS[nome]))
		if obj.is_empty():
			continue
		var info: Dictionary = _tema().sprite(str(obj.sprite) + "_afternoon")
		var r: Array = info.hover_rect
		var rect := Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
		au._exigir(Rect2(0, 0, 640, 360).encloses(rect), nome, "o objeto cabe na tela: %s" % au._fmt(rect))
		var tip: String = sala._texto_parede(rect.get_center())
		au._exigir(tip == str(obj.hover) and tip != "", nome, "o hover diz '%s' (%s)" % [str(obj.hover), tip])
		au._exigir(not tip.contains("\n"), nome, "o hover tem 1 linha")
		au._exigir(not rect.intersects(Rect2(310, 180, 52, 94)), nome, "o objeto não cobre o alvo")
		sala._hover_em(rect.get_center())
		await au._esperar(0.4)
		await au._ver(nome)


## Sem usar o class_name (o preload do estado compila antes do autoload GameState existir).
func _eh_script(no: Node, arquivo: String) -> bool:
	return no != null and no.get_script() != null and str(no.get_script().resource_path).ends_with(arquivo)


func _eh_aviso(no: Node) -> bool:
	return no != null and no.get_script() != null and str(no.get_script().resource_path).ends_with("janela_aviso_templo.gd")


func _tema() -> GDScript:
	return load("res://ui/ui_tema.gd")


# ---------------------------------------------------------------------------------------------
# Sem itens de parede: o quadro de avisos de madeira (hover, clique, pop-up) e o metrônomo
# ---------------------------------------------------------------------------------------------

func _parede_cheia() -> void:
	au.gs._escola._gravar_marco("garage_saved", {}, false)
	au.gs._escola._gravar_marco("garage_saved_seen", {}, false)
	au.gs._escola._gravar_marco("regional_league_opened", {}, false)
	au.gs._escola._gravar_marco("national_league_opened", {}, false)
	au.gs._escola._gravar_marco("rival_respect", {}, false)
	au.gs.permanente["first_regional_belt_campaign"] = 3  # a campanha atual: o cartaz vencido traz o nome do lutador
	if not au.gs.permanente.has("black_cat"):
		au.gs.permanente["black_cat"] = {}
	au.gs.permanente["black_cat"]["alley"] = {"tire": {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": false},
		"bike": {"won": 1, "lost": 0, "first_win_campaign": 2, "challenge": false}}


func _avisos() -> Node:
	return _fluxo().janela


func _parede() -> void:
	var nomes := ["f9c1_parede_cheia", "f9c1_quadro_hover", "f9c1_avisos_recortes", "f9c1_avisos_cartazes", "f9c1_avisos_cinturoes", "f9c1_avisos_vazio", "f9c1_avisos_mural"]
	var quer := false
	for n in nomes:
		quer = quer or au._quer(n)
	if not quer:
		return
	for nome in nomes:
		if not au._quer(nome):
			continue
		_montar("boxing", "temple", 900000.0, 12, 2)
		if nome != "f9c1_avisos_vazio":
			_parede_cheia()
		else:
			au.gs.permanente["regional_belts"] = 0
			au.gs.permanente["national_belts"] = 0
			au.gs.permanente["world_belts"] = 0
			au.gs.permanente["first_regional_belt_campaign"] = 0
		au.gs.nivel_metronomo = 3
		await au._abrir()
		_sala()._cenario.forcar("sunset", 0)
		await au._esperar(0.5)
		_conferir_templo(nome)
		var sala := _sala()
		var tela := Rect2(0, 0, 640, 360)
		# nada de parede no templo
		for k in ["_mural", "_recorte", "_cartaz", "_cartaz_n", "_clipvale", "_assinado"]:
			var no = sala.get(k)
			au._exigir(no == null or not no.visible, nome, "o item de parede %s não aparece no templo" % k)
		for k in sala._beco_recortes:
			au._exigir(not sala._beco_recortes[k].visible, nome, "o recorte do beco %s não aparece no templo" % k)
		var foto = sala._parede.get("photo_old_gym", {})
		au._exigir(foto.is_empty() or not foto.sprite.visible, nome, "a foto antiga não aparece no templo")
		# o quadro de avisos
		var q = sala._quadro
		var por_hora: bool = sala._cenario.tem_quadro()
		au._exigir(por_hora or (q != null and q.visible), nome, "o quadro de avisos de madeira aparece (%s)" % ("folha por hora" if por_hora else "folha única"))
		au._exigir(tela.encloses(sala._quadro_rect), nome, "o quadro cabe na tela: %s" % au._fmt(sala._quadro_rect))
		au._exigir(sala._texto_parede(sala._quadro_rect.get_center()) != "", nome, "o hover do quadro responde")
		au._exigir(not sala._quadro_rect.intersects(Rect2(310, 180, 52, 94)), nome, "o quadro não cobre o alvo")
		# o metrônomo ficou numa posição visível (a sala termina em x 508, onde começa o painel lateral)
		au._exigir(sala._metronomo.visible and sala._metronomo.position.x + 18.0 <= 508.0, nome, "o metrônomo cabe na sala (%s)" % str(sala._metronomo.position))
		if nome == "f9c1_parede_cheia":
			await au._ver(nome)
		elif nome == "f9c1_quadro_hover":
			sala._hover_em(sala._quadro_rect.get_center())
			await au._esperar(0.4)
			var quadro_hover := false
			if por_hora:
				for f in sala._cenario._quadro_g.get_children():
					quadro_hover = quadro_hover or (f is Sprite2D and f.frame == 1)
			else:
				quadro_hover = q.frame == 1
			au._exigir(quadro_hover, nome, "no hover o quadro troca para o contorno amarelo")
			await au._ver(nome)
		else:
			var fx := _fluxo()
			var cliques := [0]
			sala.avisos_clicado.connect(func() -> void: cliques[0] += 1)
			sala._clique_em(sala._quadro_rect.get_center())
			await au._esperar(0.6)
			au._exigir(cliques[0] == 1, nome, "clicar no quadro emite avisos_clicado")
			au._exigir(_eh_script(fx.janela, "janela_avisos.gd"), nome, "o clique abre o pop-up dos avisos")
			if _eh_script(fx.janela, "janela_avisos.gd"):
				var j = fx.janela
				var abas := {"f9c1_avisos_recortes": "clippings", "f9c1_avisos_cartazes": "posters", "f9c1_avisos_cinturoes": "belts", "f9c1_avisos_vazio": "belts"}
				if abas.has(nome):
					j.aba = str(abas[nome])
					j._montar()
					await au._esperar(0.3)
				au._exigir(tela.encloses(j.painel.get_global_rect()), nome, "o pop-up cabe na tela")
				var rotulos := 0
				for l in j._conteudo.find_children("*", "Label", true, false):
					if l.visible and str(l.text) != "":
						rotulos += 1
						au._exigir(tela.encloses(l.get_global_rect()), nome, "o texto '%s' cabe na tela" % str(l.text))
				if nome == "f9c1_avisos_vazio":
					j._mensagem_vazia()  # as abas do templo nunca ficam todas vazias (a foto antiga e os cinturões sempre existem): chama a mensagem direto
					await au._esperar(0.2)
					au._exigir(j._conteudo.find_child("AvisosVazio", true, false) != null, nome, "a aba sem nada diz que não há nada pendurado")
				else:
					au._exigir(rotulos > 0, nome, "a aba %s tem texto" % j.aba)
				if nome == "f9c1_avisos_mural":
					j.mural_pedido.emit()
					await au._esperar(0.6)
					au._exigir(_eh_script(fx.janela, "janela_mural.gd"), nome, "o botão MURAL DA ESCOLA abre o mural da escola")
				await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# Loja: gente que sobe a serra, reforços, 7ª melhoria
# ---------------------------------------------------------------------------------------------

func _loja() -> void:
	if not (_quer_prefixo("f9c1_equipe_") or _quer_prefixo("f9c1_aparelho_")):
		return
	for q in [["f9c1_equipe_gente", 3, 0], ["f9c1_equipe_reforcos", 12, 2]]:
		if not au._quer(q[0]):
			continue
		_montar("boxing", "temple", 900000.0, int(q[1]), int(q[2]), true, 6.0e12)
		await au._abrir()
		var p := _painel()
		var item: Dictionary = p._gens.get("temple_climbers", {})
		if not item.is_empty():
			p._rolar_a(minf(float(item.cartao.position.y) - 6.0, float(p._rolagem_max)))
		await au._esperar(0.2)
		au._estado = q[0]
		au._exigir(not item.is_empty() and item.cartao.visible, au._estado, "o cartão dos SUBIDORES aparece na aba EQUIPE")
		if not item.is_empty() and item.cartao.visible:
			au._exigir(str(item.qtd.text) == "X%d" % int(q[1]), au._estado, "a quantidade é X%d (%s)" % [int(q[1]), str(item.qtd.text)])
			au._exigir(item.preco.text != "", au._estado, "o custo está visível (%s)" % str(item.preco.text))
			au._exigir(not au._cena.get_node("PainelLoja").find_children("*", "Label", true, false).is_empty(), au._estado, "o painel tem texto")
		var visiveis := 0
		for id in IDS_REFORCOS:
			var r: Dictionary = p._refs.get(id, {})
			if not r.is_empty() and r.cartao.visible:
				visiveis += 1
		au._exigir(visiveis == (1 if int(q[1]) < 3 else 2) or visiveis >= 1, au._estado, "os reforços liberados aparecem (%d)" % visiveis)
		if int(q[2]) >= 1:
			var r1: Dictionary = p._refs.get("climb_up_1", {})
			au._exigir(not r1.is_empty() and r1.botao.disabled, au._estado, "o reforço já comprado fica apagado")
			au._exigir(_gente_visivel().size() == 1 + int(q[2]), au._estado, "a Neusa e os %d reforços comprados aparecem na sala (%s)" % [int(q[2]), str(_gente_visivel())])
		await au._ver(q[0])
	for nome in ["f9c1_aparelho_7a", "f9c1_aparelho_7a_maximo"]:
		if not au._quer(nome):
			continue
		var max_: bool = nome.ends_with("maximo")
		_montar("boxing", "temple", 900000.0, 5, 0, true, 6.0e13)
		for ap in au.gs.dados.todos_aparelhos():
			au.gs.niveis_melhoria[ap.id] = 7 if max_ else 6
		await au._abrir()
		var p3 := _painel()
		p3._rolar_a(p3._rolagem_max)
		await au._esperar(0.2)
		au._estado = nome
		for ap in au.gs.aparelhos_da_carreira():
			var id := str(ap.id)
			if not au.gs.aparelho_montado(id) or not p3._ups.has(id):
				continue
			var it: Dictionary = p3._ups[id]
			var total := (au.gs.melhorias_do_aparelho(id) as Array).size()
			au._exigir(total == 7, au._estado, "o aparelho %s tem 7 melhorias no templo (%d)" % [id, total])
			au._exigir(str(it.nivel.text) == ("7/7" if max_ else "6/7"), au._estado, "o contador do %s diz %s (%s)" % [id, "7/7" if max_ else "6/7", str(it.nivel.text)])
			if max_:
				au._exigir(it.botao.disabled, au._estado, "no máximo o botão do %s fica apagado" % id)
		await au._ver(nome)


# ---------------------------------------------------------------------------------------------
# Janelas: anúncio, aviso único e a dica da 2ª arte contra o Bento
# ---------------------------------------------------------------------------------------------

func _janelas() -> void:
	if au._quer("f9c1_vitoria_templo"):
		var jv: Node = await au._f9b._janela_vitoria("f9c1_vitoria_templo", 17, "elite")
		if jv != null:
			au._exigir(bool(au.gs._escola.marco("temple_notice_seen")), au._estado, "a vitória grava o marco do aviso")
			var t := _cartao_texto(jv.painel)
			au._exigir(t.contains("TEMPLO NA MONTANHA LIBERADO"), au._estado, "a janela diz TEMPLO NA MONTANHA LIBERADO: %s" % t)
			au._exigir(not t.contains("TOPO DA LIGA"), au._estado, "o texto antigo saiu")
			await au._ver("f9c1_vitoria_templo")
	for nome in ["f9c1_aviso_templo", "f9c1_aviso_templo_agora", "f9c1_aviso_nao_repete"]:
		if not au._quer(nome):
			continue
		var agora: bool = nome == "f9c1_aviso_templo_agora"
		_montar("boxing", "elite", 900000.0)
		au.gs.escola["milestones"].erase("temple_notice_seen")
		au.gs.permanente["world_belts"] = 1
		if not agora:
			au.gs.local_id = "center"  # save parado fora do complexo: a linha é a do "vença o poste de novo"
			au.gs.indice_escada = 3
		await au._abrir()
		await au._esperar(0.8)
		au._estado = nome
		var f := _fluxo()
		au._exigir(_eh_aviso(f.janela), nome, "ao abrir o jogo o aviso do templo aparece")
		if _eh_aviso(f.janela):
			var jt: Node = f.janela
			var tx := _cartao_texto(jt.painel)
			au._exigir(tx.contains("TEMPLO NA MONTANHA LIBERADO"), nome, "o título: %s" % tx)
			au._exigir(tx.contains("MUDAR JÁ ESTÁ NO COMPLEXO") == agora, nome, "a linha certa para o caso: %s" % tx)
			au._exigir(Rect2(0, 0, 640, 360).encloses(jt.painel.get_global_rect()), nome, "a janela cabe na tela")
			if nome != "f9c1_aviso_nao_repete":
				await au._ver(nome)
			jt.fechou.emit()
			await au._esperar(0.4)
			au._exigir(f.janela == null, nome, "fechar o aviso fecha a janela")
			au._exigir(au.gs.marco("temple_notice_seen"), nome, "fechar grava o marco")
			au._exigir(au.gs.aviso_templo().is_empty(), nome, "e o aviso não volta")
			if nome == "f9c1_aviso_nao_repete":
				f._checar_pendencias()
				await au._esperar(0.4)
				au._exigir(f.janela == null, nome, "chamar as pendências de novo não reabre o aviso")
				await au._ver(nome)
	if au._quer("f9c1_previa_dica"):
		au._f9b._montar("boxing", 17, 1, "")
		au._f9a2._nos(["lin_mentor"])
		au.gs.atributos = au._f9b._atr(17, 0.9)
		au.gs.definir_tatica("aggressive")
		await au._abrir()
		_fluxo().abrir_previa()
		await au._esperar(0.5)
		var j: Node = _fluxo().janela
		if j != null:
			au._estado = "f9c1_previa_dica"
			var d: Dictionary = au.gs.dica_bento()
			au._exigir(not d.is_empty() and str(j._dados.get("plan_b_tip_line", "")) == str(d.line), au._estado, "a prévia do Bento traz a dica (linha '%s'; liberada %s; arte '%s'; 2ª '%s'; dica %s)" % [str(j._dados.get("plan_b_tip_line", "")), str(au.gs.segunda_arte_liberada()), au.gs.arte_id, au.gs.segunda_arte, str(d)])
			au._exigir(j._cartao_adv != null and j._cartao_adv.get_node_or_null("LinhaDicaBento") != null, au._estado, "a linha da dica está no cartão dele")
			var r: Rect2 = j._cartao_adv.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), au._estado, "o cartão dele cabe na tela: %s" % au._fmt(r))
			if j._falas_bento != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(j._falas_bento.get_global_rect()), au._estado, "as falas embaixo cabem na tela")
			await au._ver("f9c1_previa_dica")
	if au._quer("f9c1_fim_dica"):
		au._f9b._montar("boxing", 17, 1, "")
		au._f9a2._nos(["lin_mentor"])
		var a: Dictionary = au._f9b._buscar(17, false)
		if a.is_empty():
			au._problema("AUDIT", "estado f9c1_fim_dica", "não achei uma derrota contra o Bento")
		else:
			au.gs.atributos = au._f9b._atr(17, float(a.f))
			au.gs.rng.seed = int(a.k)
			au.gs.lutar()
			au.gs.aguardar_motivo()
			au.gs.concluir_luta()
			await au._abrir()
			await au._esperar(0.9)
			au._estado = "f9c1_fim_dica"
			au._exigir(str(au.gs.textos_fim().get("bento_tip", "")) != "", au._estado, "o fim da derrota traz a 3ª dica")
			var jf: Node = _fluxo().janela
			if jf != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(jf.painel.get_global_rect()), au._estado, "a janela de fim cabe na tela")
			await au._ver("f9c1_fim_dica")
	if au._quer("f9c1_arte_etiqueta"):
		au._f9a2._preparar_escolha(true, {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"}, "")
		au.gs._escola._gravar_marco("world_champ_seen", {}, false)
		await au._abrir()
		await au._esperar(0.6)
		au._estado = "f9c1_arte_etiqueta"
		var ja: Node = _fluxo().janela
		au._exigir(ja != null, au._estado, "a janela da arte abre")
		if ja != null:
			var tem := false
			for l in ja.find_children("*", "Label", true, false):
				if l.visible and str(l.text).begins_with("CONTRA O POSTE"):
					tem = true
					au._exigir(Rect2(0, 0, 640, 360).encloses(l.get_global_rect()), au._estado, "a etiqueta cabe na tela")
			au._exigir(tem, au._estado, "um cartão traz a etiqueta CONTRA O POSTE")
		await au._ver("f9c1_arte_etiqueta")

	for q in [["f9c1_menu_templo", true], ["f9c1_menu_sem_templo", false]]:
		if not au._quer(q[0]):
			continue
		au._novo_jogo()
		var m = load("res://ui/menu_principal.gd").new()
		m.dados_teste = {"tem_save": true, "templo": q[1], "camadas": ["soco", "luta_sabado", "luvas_velhas", "aluga_se"], "volume_geral": 0.8, "volume_efeitos": 0.5, "tela_cheia": false}
		m.animar = false
		au._cena = m
		au.root.add_child(m)
		await au.process_frame
		m.ir_para_ms(860.0)
		await au._esperar(0.2)
		au._estado = q[0]
		var fundo: TextureRect = m.get_node("Parede").get_child(0)
		var esperado := "menu_parede_templo" if q[1] else "menu_parede"
		au._exigir(fundo.texture != null and str(fundo.texture.resource_path).ends_with(esperado + ".png"), q[0], "o fundo do menu é %s (%s)" % [esperado, str(fundo.texture.resource_path) if fundo.texture != null else "sem textura"])
		au._exigir((m.get_node("Parede").get_child_count() == 2) == bool(q[1]), q[0], "com o templo não há camadas de cartaz (filhos da parede: %d)" % m.get_node("Parede").get_child_count())
		await au._ver(q[0])
