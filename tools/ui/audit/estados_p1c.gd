extends RefCounted
## Estados do ui_audit.gd: Polimento 1, P1c (zoom e arrastar na árvore): zoom mínimo (árvore inteira), zoom máximo, o mapa
## arrastado até cada borda (com zoom máximo), os botões + - = (inclusive desabilitados nos extremos), zoom no cursor pela roda
## e arrasto curto que continua sendo clique. Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES_COMPRA := [
	"p1c_nota_viva", "p1c_botao_selo", "p1c_botao_selo_dica", "p1c_dica_centralizar",
	"p1c_cartao_agora_min", "p1c_cartao_agora_max", "p1c_cartao_proximo_min", "p1c_cartao_proximo_max",
	"p1c_selo_longo_min", "p1c_selo_longo_max", "p1c_compra_selo_min", "p1c_compra_selo_max",
]
const NOMES := [
	"p1c_zoom_min", "p1c_zoom_max", "p1c_borda_noroeste", "p1c_borda_nordeste", "p1c_borda_sudoeste", "p1c_borda_sudeste",
	"p1c_botoes_meio", "p1c_botoes_max", "p1c_zoom_cartao",
]

var au


func _init(auditor) -> void:
	au = auditor


func _quer_p1c() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _mapa_cheio() -> Node:
	au._novo_jogo()
	au._garagem_arte("boxing", [], 800.0)
	au.gs.crew_click_comprado = true
	au._f54_f6a._com_nos54(au._f54_f6a._todos_os_nos(), 0)
	return await au._f54_f6a._abrir_arvore()


func _clicar_botao(j: Node, nome: String) -> void:
	var b: Button = j.find_child(nome, true, false)
	au._exigir(b != null and not b.disabled, au._estado, "o botão %s deveria existir e estar ativo" % nome)
	if b != null:
		b.pressed.emit()
	await au._esperar(0.15)


func _quer_compra() -> bool:
	for n in NOMES_COMPRA:
		if au._quer(n):
			return true
	return false


## Mapa no meio da campanha: alguns nós aprendidos, Legado guardado para comprar, campanha viva (sem tela de fim).
func _mapa_meio() -> Node:
	au._novo_jogo()
	au._garagem_arte("boxing", [], 800.0)
	au.gs.crew_click_comprado = true
	au._f54_f6a._com_nos54(au._f54_f6a._meio54(), 400)
	return await au._f54_f6a._abrir_arvore()


## Um nó à vista com o selo pedido. Se o dado de hoje não tem um assim, força o texto real (só para medir o cartão).
func _no_com_selo(j: Node, agora: bool, tag: String = "", linha: String = "") -> String:
	var achado := ""
	for it in au.gs.arvore_mapa():
		if str(it.state) == "visible" and bool(it.buy_now) == agora and str(it.buy_tag) != "" and (linha == "" or str(it.buy_line) != ""):
			achado = str(it.id)
			break
	if achado == "":
		for it in au.gs.arvore_mapa():
			if str(it.state) == "visible":
				achado = str(it.id)
				break
	au._exigir(achado != "" and j._por_id.has(achado), au._estado, "deveria haver um nó à vista no mapa do meio da campanha")
	if tag != "" or linha != "":
		j._por_id[achado]["buy_now"] = agora
		j._por_id[achado]["buy_tag"] = tag
		j._por_id[achado]["buy_line"] = linha
	return achado


func _cartao_no_zoom(j: Node, nome: String, zoom_max: bool, agora: bool, tag: String = "", linha: String = "") -> void:
	au._estado = nome
	await _clicar_botao_ate(j, "BotaoMais" if zoom_max else "BotaoMenos", j.niveis_zoom().size() - 1 if zoom_max else 0)
	var id := _no_com_selo(j, agora, tag, linha)
	j.ir_para(id)
	await au._esperar(0.2)
	j.mostrar_cartao(id)
	await au._esperar(0.15)
	var c: Node = j.find_child("CartaoNo", true, false)
	au._exigir(c != null, nome, "o cartão do nó deveria estar aberto")
	if c != null:
		var faixa: Node = c.find_child("FaixaAgora" if agora else "FaixaProxima", true, false)
		au._exigir(faixa != null, nome, "o cartão deveria mostrar o selo %s" % ("VALE AGORA" if agora else "VALE NO PRÓXIMO DISCÍPULO"))
	await au._ver(nome)


func _rodar_compra() -> void:
	if not _quer_compra():
		return
	if au._quer("p1c_botao_selo") or au._quer("p1c_botao_selo_dica"):
		au._novo_jogo()
		au._garagem_arte("boxing", [], 800.0)
		au._f54_f6a._com_nos54(au._f54_f6a._meio54(), 400)
		await au._abrir()
		var b: Node = au._cena.get_node("BotaoMapa")
		var n: int = au.gs.nos_compraveis()
		au._estado = "p1c_botao_selo"
		au._exigir(n > 0 and b._selo.visible, au._estado, "com nó comprável o botão do mapa deveria ter o selo com o número")
		au._exigir(b.texto_dica().contains("AGORA"), au._estado, "a dica do botão deveria dizer NÓS PARA COMPRAR AGORA")
		if au._quer("p1c_botao_selo"):
			await au._ver("p1c_botao_selo")
		if au._quer("p1c_botao_selo_dica"):
			au._dica_em(b.texto_dica(), Vector2(143, 33))
			await au._esperar(0.2)
			await au._ver("p1c_botao_selo_dica")
			au._sem_dica()

	if au._quer("p1c_nota_viva") or au._quer("p1c_dica_centralizar") or au._quer("p1c_cartao_agora_min") or au._quer("p1c_cartao_agora_max") 			or au._quer("p1c_cartao_proximo_min") or au._quer("p1c_cartao_proximo_max") or au._quer("p1c_selo_longo_min") 			or au._quer("p1c_selo_longo_max") or au._quer("p1c_compra_selo_min") or au._quer("p1c_compra_selo_max"):
		var j: Node = await _mapa_meio()
		au._exigir(bool(au.gs.arvore_mapa_info().get("campaign_live", false)), "p1c_nota_viva", "o mapa do meio da campanha deveria estar com a campanha viva")
		au._exigir(j._legado_nota.visible, "p1c_nota_viva", "na campanha viva a nota do Legado em jogo deveria aparecer")
		if au._quer("p1c_nota_viva"):
			au._estado = "p1c_nota_viva"
			await au._ver("p1c_nota_viva")
		if au._quer("p1c_dica_centralizar"):
			au._estado = "p1c_dica_centralizar"
			await _clicar_botao_ate(j, "BotaoMais", 1)
			var bc: Button = j.find_child("BotaoCentro", true, false)
			au._dica_em(au.gs.texto_ui("map_zoom_center", "CENTRALIZAR"), bc.get_global_rect().get_center() + Vector2(0, 0))
			await au._esperar(0.2)
			await au._ver("p1c_dica_centralizar")
			au._sem_dica()
		for def in [["p1c_cartao_agora_min", false, true, "", ""], ["p1c_cartao_agora_max", true, true, "", ""],
				["p1c_cartao_proximo_min", false, false, au.gs.texto_ui("tree_tag_next", "VALE NO PRÓXIMO DISCÍPULO"), au.gs.texto_ui("tree_line_have", "VOCÊ JÁ TEM ISSO AGORA")],
				["p1c_cartao_proximo_max", true, false, au.gs.texto_ui("tree_tag_next", "VALE NO PRÓXIMO DISCÍPULO"), au.gs.texto_ui("tree_line_have", "VOCÊ JÁ TEM ISSO AGORA")],
				["p1c_selo_longo_min", false, false, au.gs.texto_ui("tree_tag_next", "VALE NO PRÓXIMO DISCÍPULO"), au.gs.texto_ui("tree_line_no_fights", "NÃO HÁ MAIS LUTAS NESTA CAMPANHA")],
				["p1c_selo_longo_max", true, false, au.gs.texto_ui("tree_tag_next", "VALE NO PRÓXIMO DISCÍPULO"), au.gs.texto_ui("tree_line_no_fights", "NÃO HÁ MAIS LUTAS NESTA CAMPANHA")]]:
			if au._quer(def[0]):
				await _cartao_no_zoom(j, def[0], def[1], def[2], def[3], def[4])
		for def in [["p1c_compra_selo_min", false], ["p1c_compra_selo_max", true]]:
			if au._quer(def[0]):
				au._estado = def[0]
				await _clicar_botao_ate(j, "BotaoMais" if def[1] else "BotaoMenos", j.niveis_zoom().size() - 1 if def[1] else 0)
				var alvo := ""
				au.gs.permanente["legacy_total"] = 400
				for it in au.gs.arvore_mapa():
					if bool(it.can_buy):
						alvo = str(it.id)
						break
				au._exigir(alvo != "", def[0], "deveria haver um nó para comprar")
				if alvo == "":
					continue
				j.ir_para(alvo)
				await au._esperar(0.2)
				j.clicar_no(alvo)
				await au._esperar(0.3)
				var cc: Node = j.find_child("CartaoNo", true, false)
				au._exigir(cc != null and (cc.find_child("FaixaAgora", true, false) != null or cc.find_child("FaixaProxima", true, false) != null), def[0],
					"depois de comprar, o cartão do nó deveria ficar com o selo por ~2 s")
				await au._ver(def[0])
				await au._esperar(2.0)
				au._exigir(j.find_child("CartaoNo", true, false) == null or j.cartao_aberto() != alvo, def[0], "o selo deveria sumir depois de ~2 s")


func _rodar_p1c() -> void:
	if _quer_compra():
		await _rodar_compra()
	if not _quer_p1c():
		return
	var j: Node = await _mapa_cheio()
	var niveis: Array = j.niveis_zoom()
	au._exigir(niveis.size() >= 3 and float(niveis[0]) < 1.0, "p1c_zoom_min", "o zoom mínimo deveria afastar além de 1x (níveis %s)" % str(niveis))

	if au._quer("p1c_zoom_min"):
		au._estado = "p1c_zoom_min"
		await _clicar_botao_ate(j, "BotaoMenos", 0)
		var lim: Rect2 = j._limites()
		var vista: Vector2 = j._vista()
		au._exigir(vista.x >= lim.size.x - 1.0 and vista.y >= lim.size.y - 1.0, "p1c_zoom_min", "no zoom mínimo a árvore inteira deveria caber na janela (vista %s, árvore %s)" % [str(vista), str(lim.size)])
		var f: Array = j.folgas_vista()
		au._exigir(absf(float(f[0]) - float(f[1])) <= 2.0 and absf(float(f[2]) - float(f[3])) <= 2.0, "p1c_zoom_min",
			"no zoom mínimo a árvore deveria ficar centrada na vista (folgas esq/dir/cima/baixo %s)" % str(f))
		await au._ver("p1c_zoom_min")

	if au._quer("p1c_zoom_max"):
		await _clicar_botao_ate(j, "BotaoMais", niveis.size() - 1)
		au._exigir(is_equal_approx(j.zoom(), float(niveis[niveis.size() - 1])), "p1c_zoom_max", "o zoom máximo deveria ser %s" % str(niveis[niveis.size() - 1]))
		j.ir_para("gar_tape")
		await au._esperar(0.2)
		await au._ver("p1c_zoom_max")

	for def in [["p1c_borda_noroeste", -9999, -9999], ["p1c_borda_nordeste", 9999, -9999],
			["p1c_borda_sudoeste", -9999, 9999], ["p1c_borda_sudeste", 9999, 9999]]:
		if au._quer(def[0]):
			await _clicar_botao_ate(j, "BotaoMais", niveis.size() - 1)
			j.mover_camera(Vector2i(def[1], def[2]))
			await au._esperar(0.2)
			var lim2: Rect2 = j._limites(90.0 / maxf(j.zoom(), 1.0))
			var c: Vector2i = j.camera()
			au._exigir(c.x >= int(floor(lim2.position.x)) and c.y >= int(floor(lim2.position.y)) \
					and c.x + j._vista().x <= lim2.end.x + 1.0 and c.y + j._vista().y <= lim2.end.y + 1.0,
				def[0], "o arrasto deveria parar nos limites da árvore (câmera %s, limites %s)" % [str(c), str(lim2)])
			await au._ver(def[0])

	if au._quer("p1c_botoes_meio"):
		await _clicar_botao_ate(j, "BotaoMenos", 0)
		await _clicar_botao(j, "BotaoMais")  # um passo: + e - ativos, = ativo
		au._estado = "p1c_botoes_meio"
		await au._ver("p1c_botoes_meio")

	if au._quer("p1c_botoes_max"):
		await _clicar_botao_ate(j, "BotaoMais", niveis.size() - 1)
		au._estado = "p1c_botoes_max"
		var mais: Button = j.find_child("BotaoMais", true, false)
		au._exigir(mais.disabled, "p1c_botoes_max", "no zoom máximo o + deveria estar desabilitado")
		await au._ver("p1c_botoes_max")

	if au._quer("p1c_zoom_cartao"):
		# Roda no cursor + arrasto curto continua sendo clique + cartão no zoom.
		await _clicar_botao_ate(j, "BotaoMenos", 0)
		au._estado = "p1c_zoom_cartao"
		var alvo := ""  # o nó mais perto do meio da árvore: longe das bordas, a câmera não é empurrada pelos limites
		var melhor := INF
		for id in j.nos_desenhados():
			var d: float = (j._vis[id].centro as Vector2).distance_to(j._centro_nos())
			if d < melhor:
				melhor = d
				alvo = str(id)
		var antes: Vector2 = j.centro_na_tela(alvo)
		au._exigir(antes.x >= 0.0, "p1c_zoom_cartao", "o nó do meio deveria estar à vista no zoom mínimo")
		var local: Vector2 = antes - j.VP.position
		j.mudar_zoom(1, local)
		j.mudar_zoom(1, local)
		await au._esperar(0.1)
		var depois: Vector2 = j.centro_na_tela(alvo)
		au._exigir(depois.distance_to(antes) <= 6.0, "p1c_zoom_cartao", "o zoom no cursor deveria manter o nó no lugar (%s -> %s)" % [str(antes), str(depois)])
		j.mostrar_cartao(alvo)
		await au._esperar(0.15)
		await au._ver("p1c_zoom_cartao")


func _clicar_botao_ate(j: Node, nome: String, indice: int) -> void:
	for _i in 8:
		if j._indice_zoom() == indice:
			break
		var b: Button = j.find_child(nome, true, false)
		if b == null or b.disabled:
			break
		b.pressed.emit()
	await au._esperar(0.15)
