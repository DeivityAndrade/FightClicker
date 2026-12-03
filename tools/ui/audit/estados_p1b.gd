extends RefCounted
## Estados do ui_audit.gd: Polimento 1, P1b (trunfo dos aparelhos das artes): o selo na sala (RITMO, PEGADA, CANELA; vazio e cheio),
## o CHUTE RODADO (selo pronto e o momento do golpe), o selo na garagem, na academia e no centro, e a linha do trunfo na dica do
## aparelho (à venda e trancado). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).

const NOMES := [
	"p1b_selo_ritmo_vazio", "p1b_selo_ritmo_cheio", "p1b_selo_pegada_vazia", "p1b_selo_pegada_meio", "p1b_selo_pegada_cheia",
	"p1b_selo_canela_vazia", "p1b_selo_canela_2", "p1b_selo_canela_pronta", "p1b_rodado_momento",
	"p1b_selo_garagem_ritmo", "p1b_selo_centro_pegada", "p1b_selo_centro_canela",
	"p1b_selo_some", "p1b_cartao_pera", "p1b_cartao_trancado",
]

# nome -> [arte, aparelhos, foco, local, ajuste]
const CASOS := {
	"p1b_selo_ritmo_vazio": ["boxing", ["treadmill", "jump_rope", "speed_bag"], "speed_bag", "gym", "ritmo0"],
	"p1b_selo_ritmo_cheio": ["boxing", ["treadmill", "jump_rope", "speed_bag"], "speed_bag", "gym", "ritmo10"],
	"p1b_selo_pegada_vazia": ["bjj", ["treadmill", "jump_rope", "grappling_dummy"], "grappling_dummy", "gym", "pegada0"],
	"p1b_selo_pegada_meio": ["bjj", ["treadmill", "jump_rope", "grappling_dummy"], "grappling_dummy", "gym", "pegada30"],
	"p1b_selo_pegada_cheia": ["bjj", ["treadmill", "jump_rope", "grappling_dummy"], "grappling_dummy", "gym", "pegada60"],
	"p1b_selo_canela_vazia": ["muay_thai", ["treadmill", "jump_rope", "kick_bag"], "kick_bag", "gym", "marcas0"],
	"p1b_selo_canela_2": ["muay_thai", ["treadmill", "jump_rope", "kick_bag"], "kick_bag", "gym", "marcas2"],
	"p1b_selo_canela_pronta": ["muay_thai", ["treadmill", "jump_rope", "kick_bag"], "kick_bag", "gym", "marcas3"],
	"p1b_rodado_momento": ["muay_thai", ["treadmill", "jump_rope", "kick_bag"], "kick_bag", "gym", "rodado"],
	"p1b_selo_garagem_ritmo": ["boxing", ["treadmill", "jump_rope", "speed_bag"], "speed_bag", "garage", "ritmo6"],
	"p1b_selo_centro_pegada": ["bjj", ["treadmill", "jump_rope", "grappling_dummy"], "grappling_dummy", "center", "pegada60"],
	"p1b_selo_centro_canela": ["muay_thai", ["treadmill", "jump_rope", "kick_bag"], "kick_bag", "center", "marcas3"],
	"p1b_selo_some": ["boxing", ["treadmill", "jump_rope", "speed_bag"], "punching_bag", "gym", "sem"],
}

var au


func _init(auditor) -> void:
	au = auditor


func _quer_p1b() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _ui() -> Object:
	return load("res://ui/ui_tema.gd")


func _rodar_p1b() -> void:
	if not _quer_p1b():
		return
	for nome in CASOS:
		if au._quer(nome):
			await _selo(nome, CASOS[nome])
	await _cartoes()


func _selo(nome: String, c: Array) -> void:
	au._novo_jogo()
	var local: String = c[3]
	if local == "garage":
		au._garagem_arte(c[0], c[1], 3000.0, c[2])
	else:
		au._academia(c[0], c[1], 3000.0, c[2])
		if local == "center":
			au.gs.local_id = "center"
			au.gs.permanente["center_reached"] = true
	au.gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	au.gs.dados.crit_chance = 0.0
	await au._abrir()
	await au._esperar(0.4)
	au._estado = nome
	var sala: Node = au._cena.get_node("Sala")
	var selo: Control = sala._selo
	var g: Node = au.gs
	g.trunfo_foco = g.foco
	var aj: String = c[4]
	if aj.begins_with("ritmo"):
		g.ritmo = int(aj.substr(5))
		g.ritmo_t = 0.0
	elif aj.begins_with("pegada"):
		g.pegada_s = float(aj.substr(6))
	elif aj.begins_with("marcas"):
		g.marcas = int(aj.substr(6))
	elif aj == "rodado":
		g.marcas = 3
	selo.atualizar()
	if aj == "sem":
		au._exigir(not selo.visible, nome, "aparelho sem trunfo: o selo some")
		await au._ver(nome)
		return
	var t: Dictionary = g.trunfo_do_foco()
	au._exigir(selo.visible, nome, "o selo aparece com o foco no aparelho do trunfo")
	au._exigir(str(t.text) != "" or aj.begins_with("marcas0") or aj.begins_with("marcas2") or aj.begins_with("marcas1"), nome, "o selo tem o texto da API")
	_conferir_posicao(nome, sala, selo)
	if aj == "rodado":
		await _golpe_rodado(nome, sala, selo)
		return
	await au._ver(nome)


## O selo fica no meio da sala, abaixo do lutador e do aparelho (não tapa o lutador, o aparelho nem a zona dos números).
func _conferir_posicao(nome: String, sala: Node, selo: Control) -> void:
	var r: Rect2 = selo.get_global_rect()
	var area: Rect2 = Rect2(0, 18, 640, 312)
	au._exigir(area.encloses(r), nome, "o selo cabe na sala: %s" % str(r))
	var meio := r.position.x + r.size.x / 2.0
	au._exigir(absf(meio - 320.0) <= 1.0, nome, "o selo está no meio da sala (%.1f)" % meio)
	var lut: Node = sala._lutador
	var ui = _ui()
	var rl := Rect2(lut.position - ui.pivo(lut.nome_sprite), ui.tamanho_quadro(lut.nome_sprite))
	au._exigir(not r.intersects(rl), nome, "o selo não cobre o lutador: selo %s lutador %s" % [str(r), str(rl)])
	var alvo = sala._anim_do(au.gs.foco)
	var ra := Rect2(alvo.position - ui.pivo(alvo.nome_sprite), ui.tamanho_quadro(alvo.nome_sprite))
	au._exigir(not r.intersects(ra), nome, "o selo não cobre o aparelho: selo %s aparelho %s" % [str(r), str(ra)])
	au._exigir(r.position.y >= 284.0, nome, "o selo fica abaixo dos pés e da zona dos números (y %.0f)" % r.position.y)


## Saco de chute com as 3 marcas: o próximo clique é o CHUTE RODADO (número grande, letreiro, selo pisca).
func _golpe_rodado(nome: String, sala: Node, selo: Control) -> void:
	var g: Node = au.gs
	g.clicar()
	await au._esperar(0.22)
	var achou_letreiro := false
	var achou_numero := false
	for n in sala._numeros:
		if not n.ativo:
			continue
		var tx := str(n._principal.text)
		if tx == "CHUTE RODADO!":
			achou_letreiro = true
			au._exigir(bool(n.grande) and float(n._principal.scale.x) >= 2.0, nome, "o letreiro do rodado sai grande")
		elif tx.begins_with("+") and bool(n.grande):
			achou_numero = true
		elif bool(n._extra.visible) and str(n._extra.text) == "CHUTE RODADO!":
			au._exigir(false, nome, "a frasezinha do rodado não pode repetir o letreiro")
	au._exigir(achou_letreiro, nome, "o letreiro CHUTE RODADO! aparece")
	au._exigir(achou_numero, nome, "o número do rodado (crítico) sai grande")
	au._exigir(int(g.trunfo_do_foco().marks) == 0, nome, "o rodado gasta as marcas")
	au._exigir(sala._shake_amp >= 3, nome, "o rodado treme a sala mais que o crítico comum")
	await au._ver(nome)


## Dica do aparelho: à venda (cartão aberto) e trancado (cartão recolhido) levam a linha do trunfo.
func _cartoes() -> void:
	if au._quer("p1b_cartao_pera"):
		au._novo_jogo()
		au._academia("boxing", ["treadmill", "jump_rope"], 9000.0, "punching_bag")
		await au._abrir()
		await au._esperar(0.4)
		au._estado = "p1b_cartao_pera"
		var p: Node = au._cena.get_node("PainelLoja")
		var item: Dictionary = p._unl["speed_bag"]
		au._exigir(item.cartao.visible, au._estado, "o cartão da pera está na aba TREINO")
		var b: Control = item.botao
		var inst = au._dica_inst()
		inst.ancora_fixa = b.get_global_rect().get_center()
		p._sobre("a:speed_bag")
		await au._esperar(0.1)
		au._exigir(inst.visible and inst.texto_atual().contains("RITMO"), au._estado, "a dica da pera tem a linha do RITMO")
		await au._ver("p1b_cartao_pera")
		p._sobre("")
		inst.ancora_fixa = Vector2(-1, -1)
	if au._quer("p1b_cartao_trancado"):
		au._novo_jogo()
		au._academia("bjj", ["treadmill"], 100.0, "punching_bag")
		await au._abrir()
		await au._esperar(0.4)
		au._estado = "p1b_cartao_trancado"
		var p2: Node = au._cena.get_node("PainelLoja")
		var item2: Dictionary = p2._unl["grappling_dummy"]
		au._exigir(item2.cartao.visible, au._estado, "o cartão do boneco está na aba TREINO")
		var inst2 = au._dica_inst()
		inst2.ancora_fixa = item2.cartao.get_global_rect().get_center()
		item2.hover.mouse_entered.emit()
		await au._esperar(0.1)
		au._exigir(inst2.visible and inst2.texto_atual().contains("PEGADA"), au._estado, "a dica do boneco trancado tem a linha da PEGADA")
		await au._ver("p1b_cartao_trancado")
		item2.hover.mouse_exited.emit()
		inst2.ancora_fixa = Vector2(-1, -1)
