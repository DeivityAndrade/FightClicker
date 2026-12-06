extends RefCounted
## Estados do ui_audit.gd: Polimento 2e (Na Medida, Boxe). Balão do convite com o ícone da luva+ponteiro (garagem e academia), a contagem com a frase
## na placa e a aula parada, a 1ª partida (ponteiro chegando na aula), o verde perto das duas bordas, o verde estreito (nível 5, troca 3), o acerto
## no corpo e no rosto, o jab, o vermelho (bufando, com o "-1"), a finta (verde piscando) e o "caiu na finta", o DIRETO carregado, o DIRETO (quadro do
## contato) com a contagem do Osmar, o intervalo e o prêmio (AQUECIDO, já guardado, zero e SAIR), mais o "já guardado" no prêmio do Choque (D8).
## Usa o auditor `au` e os ajudantes do `estados_f7a2.gd` (`au._f7a2`: _preparar, _entrar, _checar_balao_convite, _semear_choque, _ir).
## O relógio do GameState fica parado: a lógica anda pelos `passo()` desta ferramenta; a tela só lê e reage. As capturas dos golpes saem no
## QUADRO DO CONTATO (lutador e parceiro parados no quadro do impacto), para a imagem provar o que o estado diz.

const NOMES := [
	"p2e_balao_garagem", "p2e_balao_academia", "p2e_contagem", "p2e_primeira",
	"p2e_verde_borda_esq", "p2e_verde_borda_dir", "p2e_verde_estreito",
	"p2e_acerto_corpo", "p2e_acerto_rosto", "p2e_jab", "p2e_bloqueio", "p2e_finta", "p2e_caiu_finta",
	"p2e_carregado", "p2e_direto", "p2e_contagem_osmar", "p2e_intervalo",
	"p2e_premio_aquecido", "p2e_premio_ja", "p2e_premio_zero", "p2e_premio_sair", "p2e_premio_choque_ja",
]
const ARTE := "boxing"
const ROSTO_LUTADOR := Rect2(244, 112, 60, 60)  # iguais aos da TelaMedida (sem citar a classe: ela usa o GameState, que o auditor ainda não conhece ao compilar)
const ROSTO_PARCEIRO := Rect2(332, 112, 56, 60)

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _rodar_p2e() -> void:
	if not _alguma():
		return
	await _baloes()
	await _telas()
	au.gs.set_process(true)
	await _premios()
	au.gs.set_process(true)


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

func _baloes() -> void:
	for c in [["p2e_balao_garagem", "garage"], ["p2e_balao_academia", "gym"]]:
		if not au._quer(c[0]):
			continue
		au._estado = c[0]
		au._f7a2._preparar(c[1], ARTE, "medida")
		await au._abrir()
		await au._esperar(0.4)
		au._f7a2._checar_balao_convite(c[0])
		var b: Node = au._cena._convite
		au._exigir(b.ativo() and b.kind == "medida" and b._icone == "icon_medida_16", c[0], "o convite do Na Medida mostra o ícone da luva com o ponteiro")
		await au._ver(c[0])


## Brecha da seq: {c, w, fu, c2}. `fu` 1 = sem finta (a finta exige fu menor que a chance do nível).
func _g(c: float, w: float, fu: float = 1.0, c2: float = -1.0) -> Dictionary:
	return {"c": c, "w": w, "fu": fu, "c2": c if c2 < 0.0 else c2, "fixa": false}


func _aula() -> Dictionary:
	return {"c": 0.6, "w": 0.3, "fu": 1.0, "c2": 0.6, "fixa": true}


## Entra no Na Medida pelo botão IR de verdade e troca a lógica por uma semeada (as brechas vêm de `seq`), para o estado ser sempre o mesmo.
func _entrar(nome: String, seq: Array, nivel: int = 0, primeira: bool = false, local: String = "garage") -> Node:
	var tela: Node = await au._f7a2._entrar(nome, local, ARTE, "medida")
	if tela == null:
		return null
	au._exigir(tela.has_method("_contato_direto"), nome, "IR do convite 'medida' abre a TelaMedida")
	if not tela.has_method("_contato_direto"):
		return null
	au._f7a2._checar_hud(nome, tela)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var j = load("res://scripts/minigame_medida.gd").new(au.gs.minigames.medida, nivel, r, primeira, seq)
	au.gs._treino_jogo = j
	tela.jogo = j
	au.gs.set_process(false)  # o relógio do GameState fica parado: a lógica anda só pelos passo() desta ferramenta
	await au._esperar(0.1)
	return tela


## Passa a contagem de 2 s: a troca 1 começa com o ponteiro na ponta esquerda.
func _comecar(j) -> void:
	j.passo(2.02)


## Clica pela entrada da tela (qualquer lugar vale) e espera o contato do golpe acontecer.
func _clicar(tela: Node) -> void:
	tela._ao_clique_mundo(Vector2(300, 150))
	await au._esperar(0.05)
	await _contato(tela)


## Espera tudo o que estava marcado para o contato (golpe do lutador, tapinha, sopro) acontecer.
func _contato(tela: Node) -> void:
	for i in 80:
		var pendente := false
		for it in tela._agenda:
			if str(it.id) in ["contato_verde", "contato_jab", "contato_direto", "puff"]:
				pendente = true
		if not pendente:
			break
		await au._esperar(0.02)
	await au._esperar(0.02)


## Para o lutador e o parceiro no quadro de contato (a captura prova o que o estado diz) e deixa o sopro à vista.
func _congelar(tela: Node, quadro_jog: int, quadro_parc: int) -> void:
	tela._jog.parar(quadro_jog)
	tela._parc.parar(quadro_parc)
	for n in tela._mundo.get_children():
		if n.has_method("parar") and str(n.get("nome_sprite")) == "medida_fx_puff":
			n.parar(1)
	await au._esperar(0.04)


## Vai à 2ª brecha (a da lista) ainda na troca 1: clica o verde da aula e deixa a pausa acabar. Espera os textos do golpe sumirem.
func _segunda_brecha(tela: Node) -> void:
	var j = tela.jogo
	_comecar(j)
	j.p = 0.6
	j.dir = 1
	await _clicar(tela)
	j.passo(0.34)
	await au._esperar(1.0)
	au._exigir(j.indice == 2 and j.momento == "brecha", "segunda_brecha", "a 2ª brecha está à vista (índice %d, momento %s)" % [j.indice, j.momento])


## Ponteiro a `d` da borda do verde (positivo = para dentro do verde, a partir do centro): `no_verde` põe no centro.
func _ponteiro_no_verde(j) -> void:
	j.p = float(j.b.c)
	j.dir = 1


## Textos que sobem no mundo (os "+N", os rótulos): dentro da tela, abaixo do HUD e longe dos rostos dos dois lutadores.
func _textos_no_lugar(nome: String, tela: Node, esperar_algum: bool = true) -> void:
	var vistos := 0
	for l in tela._mundo.find_children("*", "Label", true, false):
		if str(l.text) == "" or l.is_queued_for_deletion():
			continue
		vistos += 1
		var esc: float = l.scale.x
		var larg: float = (l as Label).get_minimum_size().x * esc
		var cx: float = l.global_position.x + l.size.x * esc / 2.0
		var gy: float = l.global_position.y + 2.0 * esc
		var r := Rect2(cx - larg / 2.0, gy, larg, 7.0 * esc)
		au._exigir(gy >= 34.0 and r.position.x >= 4.0 and r.end.x <= 636.0, nome, 'o texto "%s" sai da zona livre (centro %.0f, largura %.0f, topo %.0f)' % [str(l.text), cx, larg, gy])
		au._exigir(not r.intersects(ROSTO_LUTADOR) and not r.intersects(ROSTO_PARCEIRO), nome, 'o texto "%s" cobre um rosto (%s)' % [str(l.text), str(r)])
	if esperar_algum:
		au._exigir(vistos > 0, nome, "tinha texto subindo no impacto")


func _textos(tela: Node) -> Array:
	var lista: Array = []
	for l in tela._mundo.find_children("*", "Label", true, false):
		if str(l.text) != "" and not l.is_queued_for_deletion():
			lista.append(str(l.text))
	return lista


## A barra inteira dentro da faixa escura de baixo, centrada na tela, com o verde e o amarelo dentro dela.
func _barra_no_lugar(nome: String, tela: Node) -> void:
	var b: Control = tela._barra
	var r := b.get_global_rect()
	au._exigir(r.position.y >= 292.0 and r.end.y <= 360.0 and absf(r.get_center().x - 320.0) <= 1.0, nome, "a barra fica na faixa escura de baixo e no meio (%s)" % au._fmt(r))
	var e: Dictionary = tela.jogo.estado()
	au._exigir(float(e.brecha.c) - float(e.brecha.amarelo) >= -0.0001 and float(e.brecha.c) + float(e.brecha.amarelo) <= 1.0001, nome, "o amarelo não sai da barra (c %.3f, amarelo %.3f)" % [float(e.brecha.c), float(e.brecha.amarelo)])


func _telas() -> void:
	if au._quer("p2e_contagem"):
		var tela: Node = await _entrar("p2e_contagem", [_aula()])
		if tela != null:
			au._exigir(tela._centro.visible and tela._centro.text == au._txt("mini_ready"), "p2e_contagem", "a contagem mostra PREPARAR")
			au._exigir(tela._dica_placa.visible and tela._dica.text != "" and tela._dica.text == au._txt("medida_tip"), "p2e_contagem", "a frase da contagem aparece na placa do centro")
			var osmar := Rect2(458, 50, 70, 160)  # braço e cabeça do Osmar (a placa fica a mais de 8 px dele)
			au._exigir(not tela._dica_placa.get_global_rect().grow(8.0).intersects(osmar), "p2e_contagem", "a placa da frase não encosta no Osmar (%s)" % au._fmt(tela._dica_placa.get_global_rect()))
			au._exigir(absf(tela._dica_placa.get_global_rect().get_center().x - 320.0) <= 1.0, "p2e_contagem", "a placa da frase está no meio da tela")
			au._exigir(tela._cont_rotulo.text == "0 DE 58" and tela._rot_troca.text == "TROCA 1/3", "p2e_contagem", "HUD: 0 DE 58 e TROCA 1/3")
			au._exigir(bool(tela.jogo.estado().aula) and tela.jogo.fase == "contagem", "p2e_contagem", "a aula (verde grande) já está à vista na contagem")
			au._exigir(float(tela.jogo.estado().ponteiro) == 0.0, "p2e_contagem", "o ponteiro espera parado na ponta esquerda")
			au._exigir(tela._parc.nome_sprite == "spar_partner_box_open_head", "p2e_contagem", "o parceiro já abriu a guarda no rosto (%s)" % tela._parc.nome_sprite)
			_barra_no_lugar("p2e_contagem", tela)
			tela._ao_clique_mundo(Vector2(300, 200))  # um clique na contagem é ignorado
			au._exigir(tela.jogo.pontos == 0 and tela.jogo.bloqueios == 0, "p2e_contagem", "clique na contagem é ignorado")
			await au._ver("p2e_contagem")
	if au._quer("p2e_primeira"):
		var tela2: Node = await _entrar("p2e_primeira", [_aula()], 0, true)
		if tela2 != null:
			tela2.jogo.passo(2.0 + 0.40)
			await au._esperar(0.3)
			var e2: Dictionary = tela2.jogo.estado()
			au._exigir(bool(e2.primeira_vez) and bool(e2.aula) and float(e2.ponteiro) > 0.2 and float(e2.ponteiro) < 0.4, "p2e_primeira", "1ª vez: o ponteiro chega na aula (p %.2f)" % float(e2.ponteiro))
			au._exigir(tela2._dica_placa.visible, "p2e_primeira", "a frase continua nos primeiros segundos da 1ª partida")
			_barra_no_lugar("p2e_primeira", tela2)
			await au._ver("p2e_primeira")
	for par in [["p2e_verde_borda_esq", 0.22], ["p2e_verde_borda_dir", 0.78]]:
		if not au._quer(par[0]):
			continue
		var tela3: Node = await _entrar(par[0], [_aula(), _g(float(par[1]), 0.20)])
		if tela3 == null:
			continue
		await _segunda_brecha(tela3)
		var j3 = tela3.jogo
		j3.p = 0.5
		await au._esperar(0.15)
		var e3: Dictionary = j3.estado()
		au._exigir(absf(float(e3.brecha.c) - float(par[1])) < 0.001 and float(e3.brecha.w) > 0.24, par[0], "o verde fica na borda (c %.3f, w %.3f: largura da troca 1)" % [float(e3.brecha.c), float(e3.brecha.w)])
		_barra_no_lugar(par[0], tela3)
		await au._ver(par[0])
	if au._quer("p2e_verde_estreito"):
		var tela4: Node = await _entrar("p2e_verde_estreito", [_aula(), _g(0.55, 0.12)], 5)
		if tela4 != null:
			var j4 = tela4.jogo
			_comecar(j4)
			j4.troca = 3
			j4.relogio = 4.0
			j4.b["c"] = 0.55
			j4.b["w"] = 0.079
			j4.p = 0.40
			j4.dir = 1
			await au._esperar(0.3)
			au._exigir(int(j4.estado().nivel) == 5 and absf(float(j4.estado().brecha.w) - 0.079) < 0.001, "p2e_verde_estreito", "nível 5, troca 3, verde de 0,079")
			_barra_no_lugar("p2e_verde_estreito", tela4)
			await au._ver("p2e_verde_estreito")
	for par in [["p2e_acerto_corpo", 0.30, "NO CORPO!", "spar_partner_box_hit_body", "fight_player_body_shot"], ["p2e_acerto_rosto", 0.70, "GANCHO!", "spar_partner_box_hit_head", "fight_player_hook"]]:
		if not au._quer(par[0]):
			continue
		var tela5: Node = await _entrar(par[0], [_aula(), _g(float(par[1]), 0.20)])
		if tela5 == null:
			continue
		await _segunda_brecha(tela5)
		var j5 = tela5.jogo
		_ponteiro_no_verde(j5)
		await au._esperar(0.1)
		var antes: int = j5.pontos
		await _clicar(tela5)
		await _congelar(tela5, 4, 2)
		au._exigir(j5.pontos == antes + 2, par[0], "o verde vale +2")
		au._exigir(tela5._parc.nome_sprite == par[3], par[0], "o parceiro reage (%s)" % tela5._parc.nome_sprite)
		au._exigir(par[2] in _textos(tela5) and "+2" in _textos(tela5), par[0], "saem o %s e o +2 (%s)" % [par[2], str(_textos(tela5))])
		au._exigir(tela5._jog.nome_sprite.begins_with(par[4]), par[0], "o lutador solta o golpe certo (%s)" % tela5._jog.nome_sprite)
		_textos_no_lugar(par[0], tela5)
		await au._ver(par[0])
	if au._quer("p2e_jab"):
		var tela6: Node = await _entrar("p2e_jab", [_aula(), _g(0.30, 0.20)])
		if tela6 != null:
			await _segunda_brecha(tela6)
			var j6 = tela6.jogo
			j6.p = float(j6.b.c) + float(j6.b.w) / 2.0 + 0.03
			j6.dir = 1
			var antes6: int = j6.pontos
			await _clicar(tela6)
			await _congelar(tela6, 1, 1)
			au._exigir(j6.jabs == 1 and j6.pontos == antes6 + 1, "p2e_jab", "o amarelo é jab (+1)")
			au._exigir(tela6._parc.nome_sprite == "spar_partner_box_guard", "p2e_jab", "o jab bate na guarda fechada (%s)" % tela6._parc.nome_sprite)
			au._exigir("JAB" in _textos(tela6) and "+1" in _textos(tela6), "p2e_jab", "saem o JAB e o +1 (%s)" % str(_textos(tela6)))
			_textos_no_lugar("p2e_jab", tela6)
			await au._ver("p2e_jab")
	if au._quer("p2e_bloqueio"):
		var tela7: Node = await _entrar("p2e_bloqueio", [_aula(), _g(0.30, 0.20)])
		if tela7 != null:
			await _segunda_brecha(tela7)
			var j7 = tela7.jogo
			j7.pontos = 20  # com 0 pontos o "-1" não aparece (piso): aqui há ponto para perder
			j7.p = 0.95
			j7.dir = 1
			await _clicar(tela7)
			await _congelar(tela7, 0, 3)
			au._exigir(j7.bloqueios == 1 and j7.pontos == 19 and j7.perdidos == 1, "p2e_bloqueio", "o vermelho tira 1 ponto (pontos %d)" % j7.pontos)
			au._exigir(tela7._jog.nome_sprite.contains("medida_puff"), "p2e_bloqueio", "o lutador está bufando (%s)" % tela7._jog.nome_sprite)
			au._exigir(tela7._parc.nome_sprite == "spar_partner_box_block_tap", "p2e_bloqueio", "o parceiro bloqueou e deu o tapinha (%s)" % tela7._parc.nome_sprite)
			au._exigir("BLOQUEOU" in _textos(tela7) and "-1" in _textos(tela7), "p2e_bloqueio", "saem o BLOQUEOU e o -1 (%s)" % str(_textos(tela7)))
			au._exigir(tela7._cont_rotulo.text == "19 DE 58", "p2e_bloqueio", "o placar desce para 19 DE 58")
			_textos_no_lugar("p2e_bloqueio", tela7)
			await au._ver("p2e_bloqueio")
	if au._quer("p2e_finta") or au._quer("p2e_caiu_finta"):
		for nome in ["p2e_finta", "p2e_caiu_finta"]:
			if not au._quer(nome):
				continue
			var tela8: Node = await _entrar(nome, [_aula(), _g(0.40, 0.16, 0.0, 0.75)])
			if tela8 == null:
				continue
			var j8 = tela8.jogo
			j8.passo(2.0 + 10.0)  # a troca 1 nunca finta: a brecha da troca 2 sai no intervalo
			j8.passo(1.5)
			await au._esperar(0.9)  # o VAI! da troca 2 some antes da captura
			var guarda := 900
			while j8.momento != "finta" and guarda > 0:
				j8.passo(0.02)
				guarda -= 1
			await au._esperar(0.15)
			au._exigir(j8.momento == "finta" and bool(tela8._barra.piscando), nome, "o verde está piscando (finta)")
			au._exigir("FINTA!" in _textos(tela8), nome, "o aviso FINTA! saiu (%s)" % str(_textos(tela8)))
			au._exigir(tela8._parc.nome_sprite == "spar_partner_box_feint", nome, "o parceiro está na finta (%s)" % tela8._parc.nome_sprite)
			_barra_no_lugar(nome, tela8)
			if nome == "p2e_finta":
				_textos_no_lugar(nome, tela8)
				await au._ver(nome)
			else:
				j8.pontos = 20
				await au._esperar(1.0)  # o aviso sai da tela antes do clique
				await _clicar(tela8)
				tela8._jog.parar(0)  # só o lutador fica parado: o parceiro segue do tapinha para a risada
				au._exigir(j8.caiu_finta == 1 and j8.pontos == 19, nome, "clicar na piscada vale como vermelho (-1)")
				au._exigir("CAIU NA FINTA" in _textos(tela8) and "-1" in _textos(tela8), nome, "saem o CAIU NA FINTA e o -1 (%s)" % str(_textos(tela8)))
				_textos_no_lugar(nome, tela8)
				# B4: o parceiro, depois do tapinha, ri (laugh): a captura mostra a risada, diferente do p2e_bloqueio (tapinha).
				for i in 80:
					if tela8._parc.nome_sprite == "spar_partner_box_laugh":
						break
					await au._esperar(0.02)
				tela8._parc.parar(1)
				await au._esperar(0.04)
				au._exigir(tela8._parc.nome_sprite == "spar_partner_box_laugh", nome, "caiu na finta: o parceiro ri (%s)" % tela8._parc.nome_sprite)
				await au._ver(nome)
	if au._quer("p2e_carregado"):
		var tela9: Node = await _entrar("p2e_carregado", [_aula(), _g(0.30, 0.20)])
		if tela9 != null:
			await _segunda_brecha(tela9)
			tela9.jogo.marcas = 3
			tela9.jogo.p = 0.1
			await au._esperar(0.3)
			au._exigir(tela9._selo.visible and bool(tela9.jogo.estado().carregado) and tela9._selo_texto == "1", "p2e_carregado", "3 luvinhas acesas e o selo DIRETO CARREGADO aceso")
			tela9.jogo.marcas = 0
			await au._esperar(0.2)
			au._exigir(not tela9._selo.visible, "p2e_carregado", "sem as 3 marcas o selo some (o cartão fica vazio)")
			tela9.jogo.marcas = 3
			await au._esperar(0.2)
			await au._ver("p2e_carregado")
	if au._quer("p2e_direto") or au._quer("p2e_contagem_osmar"):
		var tela10: Node = await _entrar("p2e_direto", [_aula(), _g(0.30, 0.20)])
		if tela10 != null:
			await _segunda_brecha(tela10)
			var j10 = tela10.jogo
			j10.marcas = 3
			_ponteiro_no_verde(j10)
			await au._esperar(0.1)
			var antes10: int = j10.pontos
			tela10._ao_clique_mundo(Vector2(300, 150))
			await au._esperar(0.05)
			for i in 80:  # espera o quadro do contato (o contato do DIRETO começa a queda)
				if tela10._letreiro.visible:
					break
				await au._esperar(0.02)
			tela10._jog.parar(2)
			tela10._parc.parar(1)
			await au._esperar(0.04)
			au._exigir(j10.diretos == 1 and j10.pontos == antes10 + 8, "p2e_direto", "o DIRETO vale 8")
			au._exigir(tela10._letreiro.visible and tela10._letreiro.text == "DIRETO!", "p2e_direto", "o letreiro DIRETO! aparece")
			au._exigir(tela10._parc.nome_sprite == "spar_partner_box_knockdown", "p2e_direto", "o parceiro cai sentado (%s)" % tela10._parc.nome_sprite)
			au._exigir(tela10._jog.nome_sprite.begins_with("fight_player_heavy"), "p2e_direto", "o lutador está no golpe forte (%s)" % tela10._jog.nome_sprite)
			au._exigir(tela10._balao != null and tela10._osmar.nome_sprite == "medida_osmar_count", "p2e_direto", 'o Osmar agacha e conta "um..."')
			_textos_no_lugar("p2e_direto", tela10)
			if au._quer("p2e_direto"):
				await au._ver("p2e_direto")
			if au._quer("p2e_contagem_osmar"):
				au._estado = "p2e_contagem_osmar"
				tela10._agenda.clear()
				tela10._disparar("direto_dois", {})  # o "dois..." (0,5 s depois do contato), marcado à mão: a captura não depende do relógio
				tela10._parc.parar(4)  # e o parceiro tonto, de olhos girando
				tela10._osmar.parar(1)
				await au._esperar(0.04)
				au._exigir(tela10._balao != null and tela10._osmar.nome_sprite == "medida_osmar_count", "p2e_contagem_osmar", 'o Osmar diz "dois..."')
				au._exigir(tela10._letreiro.visible, "p2e_contagem_osmar", "o letreiro continua até a brecha seguinte")
				await au._ver("p2e_contagem_osmar")
				# A brecha seguinte sai: letreiro, balão e a contagem somem; o parceiro volta a abrir a guarda.
				j10.passo(1.6)
				await au._esperar(0.3)
				au._exigir(not tela10._letreiro.visible and tela10._balao == null, "p2e_contagem_osmar", "a brecha seguinte apaga o letreiro e o balão")
	if au._quer("p2e_intervalo"):
		var tela11: Node = await _entrar("p2e_intervalo", [_aula(), _g(0.30, 0.20)])
		if tela11 != null:
			var j11 = tela11.jogo
			j11.passo(2.0 + 10.0)
			await au._esperar(0.4)
			au._exigir(j11.fase == "intervalo" and tela11._respira.visible and tela11._rot_troca.text == "TROCA 2/3", "p2e_intervalo", "RESPIRA e TROCA 2/3")
			au._exigir(float(j11.estado().ponteiro) == 0.0 and not tela11._dica_placa.visible, "p2e_intervalo", "ponteiro parado na ponta esquerda e sem a frase")
			_barra_no_lugar("p2e_intervalo", tela11)
			await au._ver("p2e_intervalo")


func _premios() -> void:
	# Cada _entrar() para o relógio do GameState; os estados seguintes do auditor o querem de volta (o fim de _premios o devolve).
	if au._quer("p2e_premio_aquecido"):
		var tela: Node = await _entrar("p2e_premio_aquecido", [_aula(), _g(0.30, 0.20)])
		if tela != null:
			tela.jogo.pontos = 62  # 62 pontos com 19 verdes: números que a lógica pode produzir (17 verdes + 2 DIRETOS)
			tela.jogo.verdes = 19
			tela.jogo.jabs = 2
			tela.jogo.diretos = 2
			tela.jogo.passo(40.0)
			await au._esperar(0.8)
			au._exigir(tela.janela != null and bool(tela.premio.get("venceu", false)) and bool(tela.premio.get("aquecido", false)), "p2e_premio_aquecido", "bateu a meta: AQUECIDO novo")
			await au._ver("p2e_premio_aquecido")
	if au._quer("p2e_premio_ja"):
		var tela2: Node = await _entrar("p2e_premio_ja", [_aula(), _g(0.30, 0.20)])
		if tela2 != null:
			au.gs.convite["warm"] = true  # já tinha um AQUECIDO guardado (do Choque, por exemplo)
			tela2.jogo.pontos = 62
			tela2.jogo.verdes = 19
			tela2.jogo.diretos = 2
			tela2.jogo.passo(40.0)
			await au._esperar(0.8)
			au._exigir(tela2.janela != null and bool(tela2.premio.get("aquecido_ja", false)) and not bool(tela2.premio.get("aquecido", false)), "p2e_premio_ja", "AQUECIDO já guardado: não acumula")
			await au._ver("p2e_premio_ja")
	if au._quer("p2e_premio_zero"):
		var tela3: Node = await _entrar("p2e_premio_zero", [_aula()])
		if tela3 != null:
			tela3._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela3.janela != null and int(tela3.premio.get("pontos", 1)) == 0, "p2e_premio_zero", "SAIR sem nenhum ponto: O PARCEIRO NEM SUOU")
			await au._ver("p2e_premio_zero")
	if au._quer("p2e_premio_sair"):
		var tela4: Node = await _entrar("p2e_premio_sair", [_aula(), _g(0.30, 0.20)])
		if tela4 != null:
			tela4.jogo.passo(2.0 + 12.0)
			tela4.jogo.pontos = 30
			tela4.jogo.verdes = 11
			tela4.jogo.jabs = 3
			tela4.jogo.diretos = 1
			await au._esperar(0.2)
			tela4._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela4.janela != null and bool(tela4.premio.get("saiu", false)) and not bool(tela4.premio.get("venceu", true)), "p2e_premio_sair", "SAIR no meio leva os pontos até ali, sem AQUECIDO")
			await au._ver("p2e_premio_sair")
	if au._quer("p2e_premio_choque_ja"):
		# D8: o "AQUECIDO JÁ GUARDADO" também no prêmio do Choque.
		var tela5: Node = await au._f7a2._entrar("p2e_premio_choque_ja", "garage", ARTE, "spar")
		if tela5 != null:
			au.gs.convite["warm"] = true
			var j5 = au._f7a2._semear_choque(tela5, ARTE, 1)
			au._f7a2._ir(j5, 29.9)
			j5.barra = 0.0
			j5.pontos = 3
			j5.pontos_dele = 1
			j5.passo(0.5)
			await au._esperar(0.8)
			au._exigir(tela5.janela != null and bool(tela5.premio.get("aquecido_ja", false)) and not bool(tela5.premio.get("aquecido", false)), "p2e_premio_choque_ja", "Choque vencido com AQUECIDO guardado: não acumula")
			await au._ver("p2e_premio_choque_ja")
