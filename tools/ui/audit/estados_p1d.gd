extends RefCounted
## Estados do ui_audit.gd: Polimento 1, P1d (mais coisa para comprar). Aba EQUIPE com o Parceiro de sparring, as linhas de reforço sob o
## gerador (comprável, sem Treino, comprado) e a Aula na escolinha; aba LOJA com o Material da escolinha, o Megafone (só no centro) e o
## Metrônomo 6-8; as dicas desses cartões; a linha "+$" do prêmio da Ronda e da briga de beco; a tela de aposentar com o pote da escolinha;
## e o mapa da árvore com os 12 nós novos (zoom mínimo e máximo, cantos). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES := [
	"p1d_equipe_parceiro", "p1d_equipe_reforco", "p1d_equipe_reforco_falta", "p1d_equipe_reforco_comprado", "p1d_equipe_aula",
	"p1d_equipe_centro_cheio", "p1d_equipe_centro_fundo",
	"p1d_loja_garagem", "p1d_loja_academia", "p1d_loja_centro", "p1d_loja_centro_fundo", "p1d_loja_megafone_comprado",
	"p1d_loja_metro_6", "p1d_loja_metro_8", "p1d_loja_metro_max",
	"p1d_dica_reforco", "p1d_dica_aula", "p1d_dica_material", "p1d_dica_megafone",
	"p1d_premio_ronda_dinheiro", "p1d_premio_briga_dinheiro", "p1d_aposentar_escola",
	"p1d_arvore_zoom_min", "p1d_arvore_zoom_max_metro", "p1d_arvore_zoom_max_gato", "p1d_arvore_borda_leste", "p1d_arvore_borda_norte",
	"p1d_arvore_cartao_novo",
]

var au


func _init(auditor) -> void:
	au = auditor


func _quer_algum(prefixo: String) -> bool:
	for n in NOMES:
		if n.begins_with(prefixo) and au._quer(n):
			return true
	return false


func _loja() -> Node:
	return au._cena.get_node("PainelLoja")


## Academia ("gym") ou centro ("center") com Treino e dinheiro; `qtds` = quantidade de cada gerador; `nos` = nós ativos na campanha.
func _montar(local: String, treino: float, dinheiro: float, qtds: Dictionary, nos: Array = []) -> void:
	au._f8a2._montar("boxing", local, dinheiro, 0, treino)
	for k in qtds:
		au.gs.geradores[k] = int(qtds[k])
	au.gs.crew_click_comprado = true
	if not nos.is_empty():
		au.gs.nos_ativos_ids = nos.duplicate()
	au.gs._recalcular_bonus()


func _abrir_aba(aba: String) -> Node:
	au.painel_modo = "fixo"
	await au._abrir()
	var loja := _loja()
	loja.abrir(aba, false)
	await au._esperar(0.4)
	return loja


func _hover(loja: Node, chave: String, item: Dictionary, nome: String) -> void:
	var inst = au._dica_inst()
	var b: Control = item.botao
	var cursor := b.get_global_rect().get_center()
	inst.ancora_fixa = cursor
	loja._sobre(chave)
	await au._esperar(0.15)
	au._exigir(inst.visible, nome, "o balão do cartão deveria aparecer")
	au._exigir(Rect2(0, 0, 640, 360).encloses(inst.retangulo()), nome, "o balão cabe na tela: %s" % au._fmt(inst.retangulo()))
	await au._ver(nome)
	loja._sobre("")
	inst.ancora_fixa = Vector2(-1, -1)


# ---------------------------------------------------------------------------------------------
# Aba EQUIPE
# ---------------------------------------------------------------------------------------------

func _rodar_equipe() -> void:
	if not (_quer_algum("p1d_equipe_")):
		return
	var pequena := {"neighbor_kid": 3, "retired_uncle": 2, "gym_sparring": 3}
	if au._quer("p1d_equipe_parceiro") or au._quer("p1d_equipe_aula"):
		_montar("gym", 3.0e6, 0.0, pequena)
		au.gs.aulas_escolinha = 5 if au._quer("p1d_equipe_aula") else 0
		var loja := await _abrir_aba("treino")
		au._estado = "p1d_equipe_parceiro"
		var par: Dictionary = loja._gens["gym_sparring"]
		au._exigir(par.cartao.visible, au._estado, "o Parceiro de sparring aparece na aba EQUIPE da academia")
		au._exigir(str(par.qtd.text) == "X3", au._estado, "o Parceiro mostra X3 (%s)" % str(par.qtd.text))
		au._exigir(loja._aula.cartao.visible, au._estado, "a Aula na escolinha aparece na academia")
		for id in loja._refs:
			au._exigir(not loja._refs[id].cartao.visible, au._estado, "o reforço %s só aparece quando o gerador chega na quantidade" % id)
		loja._rolar_para(loja._aula.cartao)
		await au._esperar(0.3)
		if au._quer("p1d_equipe_parceiro"):
			await au._ver("p1d_equipe_parceiro")
		if au._quer("p1d_equipe_aula"):
			au._estado = "p1d_equipe_aula"
			au._exigir(str(loja._aula.qtd.text) == "5 AULAS", au._estado, "a Aula mostra 5 AULAS (%s)" % str(loja._aula.qtd.text))
			au._exigir(str(loja._aula.efeito.text) == "+15 LEGADO NO FIM", au._estado, "a Aula mostra +15 LEGADO NO FIM (%s)" % str(loja._aula.efeito.text))
			au._exigir(bool(loja._aula.pode), au._estado, "com 3M de Treino dá para dar a aula")
			loja._comprar_aula()
			await au._esperar(0.3)
			au._exigir(str(loja._aula.qtd.text) == "6 AULAS", au._estado, "depois de dar a aula: 6 AULAS (%s)" % str(loja._aula.qtd.text))
			await au._ver("p1d_equipe_aula")
	if au._quer("p1d_equipe_reforco") or au._quer("p1d_equipe_reforco_falta") or au._quer("p1d_equipe_reforco_comprado"):
		for def in [["p1d_equipe_reforco", 3.0e6], ["p1d_equipe_reforco_falta", 100.0], ["p1d_equipe_reforco_comprado", 3.0e6]]:
			if not au._quer(def[0]):
				continue
			_montar("gym", float(def[1]), 0.0, {"neighbor_kid": 25, "retired_uncle": 3, "gym_sparring": 2})
			var loja2 := await _abrir_aba("treino")
			au._estado = def[0]
			var r: Dictionary = loja2._refs["crew_up_neighbor"]
			au._exigir(r.cartao.visible, au._estado, "com 25 vizinhos o reforço dos Vizinhos de colete aparece")
			au._exigir(not loja2._refs["crew_up_uncle"].cartao.visible, au._estado, "o reforço dos Tios (25) ainda não aparece com 3 tios")
			au._exigir(r.cartao.position.y > loja2._gens["neighbor_kid"].cartao.position.y, au._estado, "o reforço fica logo sob o gerador dele")
			if def[0] == "p1d_equipe_reforco_comprado":
				au._exigir(au.gs.comprar_reforco("crew_up_neighbor"), au._estado, "comprou o reforço")
				loja2.atualizar()
				await au._esperar(0.3)
				au._exigir(r.botao.disabled, au._estado, "o reforço comprado fica com o botão apagado")
			elif def[0] == "p1d_equipe_reforco":
				au._exigir(bool(r.pode) and not r.botao.disabled, au._estado, "com 3M de Treino o reforço (300K) dá para comprar")
			else:
				au._exigir(not bool(r.pode) and r.botao.disabled, au._estado, "sem Treino o botão do reforço fica apagado")
			loja2._rolar_a(20.0)  # o título MELHORIAS não pode ficar cortado pela borda da janela
			await au._esperar(0.3)
			await au._ver(def[0])
	if au._quer("p1d_equipe_centro_cheio") or au._quer("p1d_equipe_centro_fundo"):
		_montar("center", 6.0e9, 0.0, {"neighbor_kid": 25, "retired_uncle": 25, "gym_sparring": 10, "center_students": 20})
		au.gs.aulas_escolinha = 12
		var loja3 := await _abrir_aba("treino")
		au._estado = "p1d_equipe_centro_cheio"
		for id in ["crew_up_neighbor", "crew_up_uncle", "crew_up_students", "crew_up_students_2"]:
			au._exigir(loja3._refs[id].cartao.visible, au._estado, "no centro cheio o reforço %s aparece" % id)
		if au._quer("p1d_equipe_centro_cheio"):
			await au._ver("p1d_equipe_centro_cheio")
		if au._quer("p1d_equipe_centro_fundo"):
			au._estado = "p1d_equipe_centro_fundo"
			loja3._rolar_a(loja3._refs["crew_up_students_2"].cartao.position.y - 1.0)  # cartão no topo da janela (sem cartão cortado em cima)
			await au._esperar(0.3)
			await au._ver("p1d_equipe_centro_fundo")


# ---------------------------------------------------------------------------------------------
# Aba LOJA
# ---------------------------------------------------------------------------------------------

func _rodar_loja() -> void:
	if not (_quer_algum("p1d_loja_") or _quer_algum("p1d_dica_")):
		return
	if au._quer("p1d_loja_garagem"):
		au._novo_jogo()
		au.gs.dinheiro = 5000.0
		var l0: Node = await au._abrir_loja(true)
		au._estado = "p1d_loja_garagem"
		au._exigir(not l0._material.cartao.visible, au._estado, "na garagem o Material da escolinha não é vendido")
		au._exigir(not l0._mega.cartao.visible, au._estado, "na garagem o Megafone não aparece")
		await au._ver("p1d_loja_garagem")
	if au._quer("p1d_loja_academia"):
		_montar("gym", 1000.0, 50000.0, {"neighbor_kid": 3})
		au.gs.material_escolinha = 3
		var l1 := await _abrir_aba("loja")
		au._estado = "p1d_loja_academia"
		au._exigir(l1._material.cartao.visible, au._estado, "na academia o Material da escolinha aparece")
		au._exigir(str(l1._material.qtd.text) == "3 COMPRADOS", au._estado, "o Material mostra 3 COMPRADOS (%s)" % str(l1._material.qtd.text))
		au._exigir(str(l1._material.efeito.text) == "+25 LEGADO NO FIM", au._estado, "o Material mostra +25 LEGADO NO FIM (%s)" % str(l1._material.efeito.text))
		au._exigir(not l1._mega.cartao.visible, au._estado, "na academia o Megafone ainda não é vendido")
		l1._rolar_a(9999.0)
		await au._esperar(0.3)
		await au._ver("p1d_loja_academia")
	if au._quer("p1d_loja_centro") or au._quer("p1d_loja_centro_fundo") or au._quer("p1d_loja_megafone_comprado"):
		_montar("center", 1000.0, 100000.0, {"neighbor_kid": 3})
		var l2 := await _abrir_aba("loja")
		au._estado = "p1d_loja_centro"
		au._exigir(l2._mega.cartao.visible and bool(l2._mega.pode), au._estado, "no centro, com o Grito, o Megafone aparece e dá para comprar")
		au._exigir(l2._material.cartao.visible, au._estado, "no centro o Material da escolinha aparece")
		if au._quer("p1d_loja_centro"):
			await au._ver("p1d_loja_centro")
		if au._quer("p1d_loja_centro_fundo"):
			au._estado = "p1d_loja_centro_fundo"
			l2._rolar_a(9999.0)
			await au._esperar(0.3)
			await au._ver("p1d_loja_centro_fundo")
		if au._quer("p1d_loja_megafone_comprado"):
			au._estado = "p1d_loja_megafone_comprado"
			l2._comprar_mega()
			await au._esperar(0.3)
			au._exigir(l2._mega.botao.disabled, au._estado, "o Megafone comprado fica com o botão apagado")
			l2._rolar_para(l2._mega.cartao)
			await au._esperar(0.3)
			await au._ver("p1d_loja_megafone_comprado")
	for def in [["p1d_loja_metro_6", 5, ["ctr_metro_6"]], ["p1d_loja_metro_8", 7, ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]],
			["p1d_loja_metro_max", 8, ["ctr_metro_6", "ctr_metro_7", "ctr_metro_8"]]]:
		if au._quer(def[0]):
			_montar("center", 1000.0, 200000.0, {"neighbor_kid": 3}, def[2])
			au.gs.nivel_metronomo = int(def[1])
			var l3 := await _abrir_aba("loja")
			au._estado = def[0]
			l3._rolar_para(l3._metro.cartao)
			await au._esperar(0.3)
			var tx := str(l3._metro.nivel.text)
			if def[0] == "p1d_loja_metro_6":
				au._exigir(tx == "6/6", au._estado, "o Metrônomo mostra 6/6 com o nó do nível 6 (%s)" % tx)
			elif def[0] == "p1d_loja_metro_8":
				au._exigir(tx == "8/8", au._estado, "o Metrônomo mostra 8/8 (%s)" % tx)
			else:
				au._exigir(l3._metro.botao.disabled, au._estado, "no nível 8 o Metrônomo fica MÁXIMO")
			await au._ver(def[0])
	if au._quer("p1d_dica_reforco"):
		_montar("gym", 3.0e6, 0.0, {"neighbor_kid": 25, "gym_sparring": 2})
		var l4 := await _abrir_aba("treino")
		l4._rolar_a(20.0)
		await au._esperar(0.2)
		await _hover(l4, "r:crew_up_neighbor", l4._refs["crew_up_neighbor"], "p1d_dica_reforco")
	if au._quer("p1d_dica_aula"):
		_montar("gym", 3.0e6, 0.0, {"neighbor_kid": 3, "retired_uncle": 2, "gym_sparring": 2})
		var l4b := await _abrir_aba("treino")
		await _hover(l4b, "au", l4b._aula, "p1d_dica_aula")
	if au._quer("p1d_dica_material") or au._quer("p1d_dica_megafone"):
		_montar("center", 1000.0, 100000.0, {"neighbor_kid": 3})
		var l5 := await _abrir_aba("loja")
		if au._quer("p1d_dica_megafone"):
			l5._rolar_para(l5._mega.cartao)
			await au._esperar(0.2)
			await _hover(l5, "mg", l5._mega, "p1d_dica_megafone")
		if au._quer("p1d_dica_material"):
			l5._rolar_a(9999.0)
			await au._esperar(0.2)
			await _hover(l5, "mt", l5._material, "p1d_dica_material")


# ---------------------------------------------------------------------------------------------
# Prêmio da noite com dinheiro e tela de aposentar
# ---------------------------------------------------------------------------------------------

func _rodar_premios() -> void:
	if au._quer("p1d_premio_ronda_dinheiro"):
		au._ronda._montar("garage", 12)
		au.gs.nos_ativos_ids = ["cat_lantern"]
		au.gs._recalcular_bonus()
		await au._abrir()
		au._estado = "p1d_premio_ronda_dinheiro"
		var t = await au._ronda._entrar()
		var j = au.gs.ronda_jogo()
		j.sustos = 2
		j.fase = "fim"
		await au._esperar(0.9)
		au._exigir(t != null and t.janela != null, au._estado, "a tela de prêmio abre quando a noite acaba")
		if t != null and t.janela != null:
			au._exigir(float(t.premio.get("night_money", 0.0)) > 0.0, au._estado, "com a Lanterna do gato o prêmio traz o dinheiro da noite")
			au._exigir(Rect2(0, 0, 640, 360).encloses(t.janela.painel.get_global_rect()), au._estado, "a janela do prêmio cabe na tela")
		await au._ver("p1d_premio_ronda_dinheiro")
		au._ronda._rodar_fim()
	if au._quer("p1d_premio_briga_dinheiro"):
		var p: Dictionary = au._ronda2a._premio_base(true)
		p["night_money"] = 2000.0
		p["dossier_new"] = true
		p["clipping_new"] = true
		p["dossier_line"] = au._ronda2a._t("alley_dossier_new", "FICHA NOVA NO DOSSIÊ")
		p["clipping_line"] = au._ronda2a._t("alley_clipping_new", "RECORTE NA PAREDE")
		p["headline"] = au._ronda2a._t("alley_tire_headline", "GATO PRETO APAGA O CHAVE DE RODA. ESTEPES DORMEM EM PAZ")
		await au._ronda2a._com_premio("p1d_premio_briga_dinheiro", p)
	if au._quer("p1d_aposentar_escola"):
		au._novo_jogo()
		au.gs.fama = 80
		au.gs.indice_escada = 2
		au.gs.aulas_escolinha = 6
		au.gs.material_escolinha = 4
		await au._abrir()
		au._cena.get_node("Fluxo").abrir_aposentar()
		await au._esperar(0.4)
		au._estado = "p1d_aposentar_escola"
		au._exigir(int(au.gs.previa_aposentar().pote) >= 6 * 15 + 4 * 25, au._estado, "o pote da prévia soma as aulas e o material")
		await au._ver("p1d_aposentar_escola")


# ---------------------------------------------------------------------------------------------
# Mapa da árvore com os 12 nós novos
# ---------------------------------------------------------------------------------------------

func _mapa_novo() -> Node:
	au._novo_jogo()
	au._garagem_arte("boxing", [], 800.0)
	au.gs.crew_click_comprado = true
	au.gs.permanente["center_reached"] = true
	var ids: Array = []
	for it in au.gs.arvore_mapa():
		ids.append(str(it.id))
	au._f54_f6a._com_nos54(ids, 0)
	return await au._f54_f6a._abrir_arvore()


func _rodar_arvore() -> void:
	if not _quer_algum("p1d_arvore_"):
		return
	var j: Node = await _mapa_novo()
	var niveis: Array = j.niveis_zoom()
	var ult := niveis.size() - 1
	for n in ["body_second_wind", "career_agent", "gar_mutirao", "camp_bank", "gym_sparring_crew", "box_tempo", "bjj_mount", "mt_spin",
			"ctr_metro_6", "ctr_metro_7", "ctr_metro_8", "cat_lantern"]:
		au._exigir(j._por_id.has(n), "p1d_arvore_zoom_min", "o nó novo %s deveria estar no mapa" % n)
		if j._por_id.has(n):
			print("ICONE  %s -> %s" % [n, j._icone(j._por_id[n])])  # o nome do ícone que o mapa usa (fallback = icon_legacy_16)
	if au._quer("p1d_arvore_zoom_min"):
		au._estado = "p1d_arvore_zoom_min"
		await _clicar_ate(j, "BotaoMenos", 0)
		var lim: Rect2 = j._limites()
		var vista: Vector2 = j._vista()
		au._exigir(vista.x >= lim.size.x - 1.0 and vista.y >= lim.size.y - 1.0, au._estado,
			"no zoom mínimo a árvore inteira cabe na janela (vista %s, árvore %s, níveis %s)" % [str(vista), str(lim.size), str(niveis)])
		var f: Array = j.folgas_vista()
		au._exigir(absf(float(f[0]) - float(f[1])) <= 2.0 and absf(float(f[2]) - float(f[3])) <= 2.0, au._estado,
			"no zoom mínimo a árvore fica centrada na vista (folgas esq/dir/cima/baixo %s)" % str(f))
		await au._ver("p1d_arvore_zoom_min")
	for def in [["p1d_arvore_zoom_max_metro", "ctr_metro_8"], ["p1d_arvore_zoom_max_gato", "cat_lantern"]]:
		if au._quer(def[0]):
			au._estado = def[0]
			await _clicar_ate(j, "BotaoMais", ult)
			j.ir_para(def[1])
			await au._esperar(0.3)
			au._exigir(is_equal_approx(j.zoom(), float(niveis[ult])), au._estado, "o zoom máximo deveria ser %s" % str(niveis[ult]))
			var tela: Vector2 = j.centro_na_tela(def[1])
			au._exigir(tela.x >= 0.0, au._estado, "o nó %s deveria estar à vista no zoom máximo" % def[1])
			await au._ver(def[0])
	for def in [["p1d_arvore_borda_leste", 9999, 0], ["p1d_arvore_borda_norte", 0, -9999]]:
		if au._quer(def[0]):
			au._estado = def[0]
			await _clicar_ate(j, "BotaoMais", ult)
			j.mover_camera(Vector2i(def[1], def[2]))
			await au._esperar(0.2)
			var c: Vector2i = j.camera()
			var vr := Rect2(Vector2(c), j._vista())
			var visiveis := 0
			for it in j._nos:
				if j._estado(it) != "hidden" and vr.has_point(it.wp):
					visiveis += 1
			au._exigir(visiveis > 0, au._estado, "a tela ficou vazia no canto (câmera %s)" % str(c))
			await au._ver(def[0])
	if au._quer("p1d_arvore_cartao_novo"):
		au._estado = "p1d_arvore_cartao_novo"
		await _clicar_ate(j, "BotaoMais", 2)
		j.ir_para("ctr_metro_7")
		await au._esperar(0.2)
		j.mostrar_cartao("ctr_metro_7")
		await au._esperar(0.2)
		au._exigir(j.find_child("CartaoNo", true, false) != null, au._estado, "o cartão do nó deveria estar aberto")
		await au._ver("p1d_arvore_cartao_novo")


func _clicar_ate(j: Node, nome: String, indice: int) -> void:
	for _i in 8:
		if j._indice_zoom() == indice:
			break
		var b: Button = j.find_child(nome, true, false)
		if b == null or b.disabled:
			break
		b.pressed.emit()
	await au._esperar(0.15)


func _rodar_p1d() -> void:
	await _rodar_equipe()
	await _rodar_loja()
	await _rodar_premios()
	await _rodar_arvore()
