extends RefCounted
## Estados do ui_audit.gd: Polimento 1, P1c (zoom e arrastar na árvore): zoom mínimo (árvore inteira), zoom máximo, o mapa
## arrastado até cada borda (com zoom máximo), os botões + - = (inclusive desabilitados nos extremos), zoom no cursor pela roda
## e arrasto curto que continua sendo clique. Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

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


func _rodar_p1c() -> void:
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
			var d: float = (j._vis[id].centro as Vector2).distance_to(j._limites().get_center())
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
		au._exigir(depois.distance_to(antes) <= 4.0, "p1c_zoom_cartao", "o zoom no cursor deveria manter o nó no lugar (%s -> %s)" % [str(antes), str(depois)])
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
