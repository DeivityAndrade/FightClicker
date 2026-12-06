extends RefCounted
## Estados do ui_audit.gd: Polimento 2d (Aparador do Muay Thai). Balão do convite com o ícone do aparador (garagem e academia), a contagem com a
## frase (1ª vez), o 1º aparador (a aula, o peito), o alvo nas 4 alturas (o alto perto da borda de cima), o acerto, o ouro com "ISSO!", o CHUTE
## RODADO, o raspão, a sequência 5 e 10 e o prêmio (com AQUECIDO, com "já guardado" e sem acerto).
## Usa o auditor `au` e os ajudantes do `estados_f7a2.gd` (`au._f7a2`: _preparar, _entrar, _checar_balao_convite). O relógio do GameState
## fica parado: a lógica anda pelos `passo()` desta ferramenta; a tela só lê e reage.

const NOMES := [
	"p2d_balao_garagem", "p2d_balao_academia", "p2d_contagem", "p2d_primeira",
	"p2d_alvo_high", "p2d_alvo_mid", "p2d_alvo_chest", "p2d_alvo_low", "p2d_alvo_ouro",
	"p2d_acerto_high", "p2d_acerto_low", "p2d_ouro", "p2d_rodado", "p2d_raspao",
	"p2d_sequencia_5", "p2d_sequencia_10",
	"p2d_premio_aquecido", "p2d_premio_ja", "p2d_premio_zero",
]
const ARTE := "muay_thai"

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _rodar_p2d() -> void:
	if not _alguma():
		return
	await _baloes()
	await _telas()


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

func _baloes() -> void:
	for c in [["p2d_balao_garagem", "garage"], ["p2d_balao_academia", "gym"]]:
		if not au._quer(c[0]):
			continue
		au._estado = c[0]
		au._f7a2._preparar(c[1], ARTE, "pads")
		await au._abrir()
		await au._esperar(0.4)
		au._f7a2._checar_balao_convite(c[0])
		var b: Node = au._cena._convite
		au._exigir(b.ativo() and b.kind == "pads" and b._icone == "icon_aparador_16", c[0], "o convite do aparador mostra o ícone do aparador")
		await au._ver(c[0])


## Entra no Aparador pelo botão IR de verdade. `seq` = os aparadores da partida [{target, gold}] (o 1º é o "da aula", 1,6 s parado);
## a lógica é trocada por uma semeada para o estado ser sempre o mesmo.
func _entrar(nome: String, seq: Array, local: String = "garage", primeira: bool = true) -> Node:
	var tela: Node = await au._f7a2._entrar(nome, local, ARTE, "pads")
	if tela == null:
		return null
	au._exigir(tela.has_method("_centro_alvo"), nome, "IR do convite 'pads' abre a TelaAparador")
	au._f7a2._checar_hud(nome, tela)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var j = load("res://scripts/minigame_aparador.gd").new(au.gs.minigames.pads, au.gs.indice_escada, r, primeira, seq)
	au.gs._treino_jogo = j
	tela.jogo = j
	return tela


func _alvo(id: String, ouro: bool = false) -> Dictionary:
	return {"target": id, "gold": ouro}


## Passa a contagem e deixa o aparador subir (a tela vê o "sobe" e o Osmar levanta o aparador).
func _levantar(tela: Node) -> void:
	var j = tela.jogo
	if j.fase == "contagem":
		j.passo(2.05)
	var guarda := 400
	while j.momento != "alvo" and j.fase == "jogando" and guarda > 0:
		j.passo(0.02)
		guarda -= 1
	await au._esperar(0.3)


## Clica no meio do aparador levantado (como o mouse de verdade: pela entrada da tela).
func _clicar_alvo(tela: Node) -> void:
	var id := str(tela.jogo.estado().alvo)
	tela._ao_clique_mundo(tela._centro_alvo(id))


## Alvo, clique e a gente espera o gap até o próximo subir.
func _jogada(tela: Node) -> void:
	await _levantar(tela)
	_clicar_alvo(tela)
	await au._esperar(0.25)


## Textos que sobem no mundo da tela (os "+N" e os rótulos) ficam longe do HUD de cima e da borda.
func _textos_no_lugar(nome: String, tela: Node) -> void:
	var vistos := 0
	for l in tela._mundo.find_children("*", "Label", true, false):
		if str(l.text) == "":
			continue
		vistos += 1
		var esc: float = l.scale.x
		var larg: float = (l as Label).get_minimum_size().x * esc
		var cx: float = l.global_position.x + l.size.x * esc / 2.0  # o rótulo é uma faixa larga com o texto centralizado
		var gy: float = l.global_position.y + 2.0 * esc  # o glifo começa 2 px (x escala) abaixo do topo do rótulo
		au._exigir(gy >= 34.0 and cx - larg / 2.0 >= 4.0 and cx + larg / 2.0 <= 636.0, nome, 'o texto "%s" sai da zona livre (centro %.0f, largura %.0f, topo %.0f)' % [str(l.text), cx, larg, gy])
	au._exigir(vistos > 0, nome, "tinha texto subindo no impacto")


## Nenhum texto do mundo cruza o Osmar (cabeça, tronco e braço): caixa dele em tela, x 362-440, y 112-345.
func _textos_livres_do_osmar(nome: String, tela: Node) -> void:
	var osmar := Rect2(362, 112, 78, 233)
	for l in tela._mundo.find_children("*", "Label", true, false):
		if str(l.text) == "" or l.is_queued_for_deletion():
			continue
		var esc: float = l.scale.x
		var larg: float = (l as Label).get_minimum_size().x * esc
		var cx: float = l.global_position.x + l.size.x * esc / 2.0
		var gy: float = l.global_position.y + 2.0 * esc
		var r := Rect2(cx - larg / 2.0, gy, larg, 7.0 * esc)
		au._exigir(not r.intersects(osmar), nome, 'o texto "%s" cobre o Osmar (%s)' % [str(l.text), str(r)])


func _telas() -> void:
	if au._quer("p2d_contagem"):
		var tela: Node = await _entrar("p2d_contagem", [_alvo("chest")])
		if tela != null:
			au._exigir(tela._centro.visible and tela._centro.text == au._txt("mini_ready"), "p2d_contagem", "a contagem mostra PREPARAR")
			au._exigir(tela._dica.visible and tela._dica.text == au._txt("pads_tip"), "p2d_contagem", "a frase da contagem aparece")
			au._exigir(not tela._anel.visible, "p2d_contagem", "nenhum aparador levantado na contagem")
			au._exigir(tela._combo_rotulo.text == "SEQUÊNCIA 0", "p2d_contagem", "a sequência começa em 0")
			au._exigir(tela._cont_rotulo.text == "0 DE 55", "p2d_contagem", "contador 0 DE 55")
			# Um clique na contagem é ignorado e não muda nada.
			tela._ao_clique_mundo(Vector2(300, 200))
			au._exigir(tela.jogo.foras == 0 and tela.jogo.pontos == 0, "p2d_contagem", "clique na contagem é ignorado")
			await au._ver("p2d_contagem")
	if au._quer("p2d_primeira"):
		var tela2: Node = await _entrar("p2d_primeira", [_alvo("chest")])
		if tela2 != null:
			await _levantar(tela2)
			var e: Dictionary = tela2.jogo.estado()
			au._exigir(bool(e.primeira_vez) and bool(e.aula) and str(e.alvo) == "chest", "p2d_primeira", "1ª vez: o aparador da aula é o do peito")
			au._exigir(tela2._anel.visible and tela2._anel.aula, "p2d_primeira", "o anel da aula pulsa")
			au._exigir(tela2._dica.visible, "p2d_primeira", "a frase continua nos primeiros segundos")
			au._exigir(tela2._osmar.nome_sprite.begins_with("pads_osmar_up_chest"), "p2d_primeira", "o Osmar levantou o aparador do peito (%s)" % tela2._osmar.nome_sprite)
			await au._ver("p2d_primeira")
	for id in ["high", "mid", "chest", "low"]:
		var nome: String = "p2d_alvo_" + id
		if not au._quer(nome):
			continue
		var tela3: Node = await _entrar(nome, [_alvo(id)])
		if tela3 == null:
			continue
		await _levantar(tela3)
		au._exigir(tela3._anel.visible and str(tela3.jogo.estado().alvo) == id, nome, "o aparador %s está levantado com o anel" % id)
		var c: Vector2 = tela3._centro_alvo(id)
		var rr: float = tela3._raio(id) * (1.0 + 0.6)
		au._exigir(c.y - rr >= 56.0 and c.y + rr <= 344.0 and c.x - rr >= 16.0 and c.x + rr <= 624.0, nome, "o anel cheio (raio %.0f) fica a 16 px do HUD e da borda (centro %s)" % [rr, str(c)])
		au._exigir(tela3._dica_placa.visible and tela3._dica_placa.get_global_rect().end.y <= c.y - rr - 2.0 or id != "high", nome, "a placa da frase não encosta no anel do alvo alto")
		au._exigir(tela3._osmar.nome_sprite == "pads_osmar_up_" + id, nome, "o Osmar sobe o aparador certo (%s)" % tela3._osmar.nome_sprite)
		await au._ver(nome)
	if au._quer("p2d_alvo_ouro"):
		var tela4: Node = await _entrar("p2d_alvo_ouro", [_alvo("chest"), _alvo("mid", true)])
		if tela4 != null:
			await _jogada(tela4)
			tela4.jogo.passo(0.5)
			await au._esperar(0.4)
			var e4: Dictionary = tela4.jogo.estado()
			au._exigir(str(e4.alvo) == "mid" and bool(e4.ouro) and tela4._anel.ouro, "p2d_alvo_ouro", "o aparador de ouro está levantado com o anel dourado")
			au._exigir(tela4._osmar.nome_sprite == "pads_osmar_up_mid_gold", "p2d_alvo_ouro", "o Osmar levanta a folha dourada (%s)" % tela4._osmar.nome_sprite)
			await au._ver("p2d_alvo_ouro")
	if au._quer("p2d_acerto_high"):
		var tela5: Node = await _entrar("p2d_acerto_high", [_alvo("high")])
		if tela5 != null:
			await _levantar(tela5)
			_clicar_alvo(tela5)
			await au._esperar(0.2)
			au._exigir(tela5.jogo.acertos == 1 and tela5.jogo.pontos == 1, "p2d_acerto_high", "o clique no centro do aparador acerta (+1)")
			au._exigir(tela5._osmar.nome_sprite.begins_with("pads_osmar_hit_high"), "p2d_acerto_high", "o Osmar recebeu o soco (%s)" % tela5._osmar.nome_sprite)
			_textos_no_lugar("p2d_acerto_high", tela5)
			au._exigir(not tela5._dica.visible, "p2d_acerto_high", "a frase some depois do primeiro golpe")
			await au._ver("p2d_acerto_high")
	if au._quer("p2d_acerto_low"):
		var tela6: Node = await _entrar("p2d_acerto_low", [_alvo("low")])
		if tela6 != null:
			await _levantar(tela6)
			_clicar_alvo(tela6)
			await au._esperar(0.3)
			au._exigir(tela6._marcas_v == 1 and ((tela6._marcas[0] as TextureRect).texture as AtlasTexture).region.position.x == 11.0, "p2d_acerto_low", "a canela acendeu uma marca")
			_textos_no_lugar("p2d_acerto_low", tela6)
			_textos_livres_do_osmar("p2d_acerto_low", tela6)
			await au._ver("p2d_acerto_low")
	if au._quer("p2d_ouro"):
		var tela7: Node = await _entrar("p2d_ouro", [_alvo("chest"), _alvo("high", true)])
		if tela7 != null:
			await _jogada(tela7)
			tela7.jogo.passo(0.5)
			await _levantar(tela7)
			_clicar_alvo(tela7)
			await au._esperar(0.3)
			au._exigir(tela7.jogo.ouros == 1 and int(tela7.jogo.estado().ultimo_golpe.pts) == 3, "p2d_ouro", "o ouro vale 3")
			au._exigir(tela7._balao != null, "p2d_ouro", 'o Osmar solta o balão "isso!"')
			_textos_no_lugar("p2d_ouro", tela7)
			await au._ver("p2d_ouro")
	if au._quer("p2d_rodado"):
		var tela8: Node = await _entrar("p2d_rodado", [_alvo("chest"), _alvo("low"), _alvo("low"), _alvo("low")])
		if tela8 != null:
			for k in 3:
				await _jogada(tela8)
				tela8.jogo.passo(0.5)
			await _levantar(tela8)
			_clicar_alvo(tela8)
			# Espera o QUADRO DE CONTATO (a perna no aparador de baixo) e congela os dois nele para a captura provar o que diz.
			for i in 60:
				await au._esperar(0.02)
				if tela8._pend.is_empty():
					break
			tela8._jog.parar(4)
			tela8._osmar.parar(2)
			await au._esperar(0.05)
			au._exigir(tela8.jogo.rodados == 1 and tela8._marcas_v == 0, "p2d_rodado", "3 canelas sem errar: o CHUTE RODADO e as marcas zeram")
			au._exigir(tela8._osmar.nome_sprite.begins_with("pads_osmar_spin"), "p2d_rodado", "o Osmar recebe o rodado (%s)" % tela8._osmar.nome_sprite)
			au._exigir(tela8._jog.nome_sprite.contains("pads_spin") and tela8._jog.frame == 4, "p2d_rodado", "o lutador está no quadro de contato do rodado (%s, quadro %d)" % [tela8._jog.nome_sprite, tela8._jog.frame])
			_textos_livres_do_osmar("p2d_rodado", tela8)
			_textos_no_lugar("p2d_rodado", tela8)
			await au._ver("p2d_rodado")
	if au._quer("p2d_raspao"):
		var tela9: Node = await _entrar("p2d_raspao", [_alvo("chest"), _alvo("mid")])
		if tela9 != null:
			await _jogada(tela9)
			tela9.jogo.passo(0.5)
			await _levantar(tela9)
			tela9._ao_clique_mundo(Vector2(120, 150))  # longe de qualquer aparador
			await au._esperar(0.25)
			au._exigir(tela9.jogo.foras == 1 and tela9.jogo.combo == 0, "p2d_raspao", "clique fora = de raspão, sequência zera")
			au._exigir(tela9._osmar.nome_sprite.begins_with("pads_osmar_miss_mid"), "p2d_raspao", "o Osmar baixa e balança a cabeça (%s)" % tela9._osmar.nome_sprite)
			au._exigir(tela9._jog.nome_sprite.contains("graze"), "p2d_raspao", "o golpe sai de raspão (%s)" % tela9._jog.nome_sprite)
			_textos_no_lugar("p2d_raspao", tela9)
			_textos_livres_do_osmar("p2d_raspao", tela9)
			var vivos := 0
			for l in tela9._mundo.find_children("*", "Label", true, false):
				if str(l.text) != "" and not l.is_queued_for_deletion():
					vivos += 1
			au._exigir(vivos == 1, "p2d_raspao", "só o texto do raspão fica na tela (%d textos)" % vivos)
			await au._ver("p2d_raspao")
	for par in [["p2d_sequencia_5", 5, "NO EMBALO 5"], ["p2d_sequencia_10", 10, "SEM PARAR 10"]]:
		if not au._quer(par[0]):
			continue
		var tela10: Node = await _entrar(par[0], [_alvo("chest"), _alvo("high"), _alvo("high")])
		if tela10 == null:
			continue
		await _jogada(tela10)
		tela10.jogo.passo(0.5)
		tela10.jogo.combo = int(par[1]) - 1
		await _levantar(tela10)
		await au._esperar(0.2)
		au._exigir(tela10._combo_rotulo.text in ["SEQUÊNCIA 4", "NO EMBALO 9"], par[0], "selo da sequência antes do acerto (%s)" % tela10._combo_rotulo.text)
		_clicar_alvo(tela10)  # o acerto que completa a faixa
		await au._esperar(0.3)
		au._exigir(tela10._combo_rotulo.text == par[2], par[0], "o selo muda para %s (era: %s)" % [par[2], tela10._combo_rotulo.text])
		await au._ver(par[0])
	if au._quer("p2d_premio_aquecido"):
		var tela11: Node = await _entrar("p2d_premio_aquecido", [_alvo("chest"), _alvo("high")])
		if tela11 != null:
			await _jogada(tela11)
			tela11.jogo.acertos = 31  # 58 pontos com 31 acertos: números que a lógica pode produzir
			tela11.jogo.pontos = 58
			tela11.jogo.passo(40.0)
			await au._esperar(0.8)
			au._exigir(tela11.janela != null and bool(tela11.premio.get("venceu", false)) and bool(tela11.premio.get("aquecido", false)), "p2d_premio_aquecido", "bateu a meta: AQUECIDO novo")
			await au._ver("p2d_premio_aquecido")
	if au._quer("p2d_premio_ja"):
		var tela12: Node = await _entrar("p2d_premio_ja", [_alvo("chest"), _alvo("high")])
		if tela12 != null:
			au.gs.convite["warm"] = true  # já tinha um AQUECIDO guardado (do Choque, por exemplo)
			await _jogada(tela12)
			tela12.jogo.acertos = 31
			tela12.jogo.pontos = 58
			tela12.jogo.passo(40.0)
			await au._esperar(0.8)
			au._exigir(tela12.janela != null and bool(tela12.premio.get("aquecido_ja", false)) and not bool(tela12.premio.get("aquecido", false)), "p2d_premio_ja", "AQUECIDO já guardado: não acumula")
			await au._ver("p2d_premio_ja")
	if au._quer("p2d_premio_zero"):
		var tela13: Node = await _entrar("p2d_premio_zero", [_alvo("chest")])
		if tela13 != null:
			tela13._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela13.janela != null and int(tela13.premio.get("acertos", 1)) == 0, "p2d_premio_zero", "SAIR sem nenhum acerto: O APARADOR SOBREVIVEU")
			await au._ver("p2d_premio_zero")
