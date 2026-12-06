extends RefCounted
## Estados do ui_audit.gd: Polimento 2f (Pegada, Jiu-jitsu). Balão do convite com o ícone da mão na faixa (garagem e academia), a contagem com a frase na
## placa e a aula (a manga parada dentro da faixa), a 1ª partida (a faixa caindo da aula), a faixa no topo e no pé, o encaixe firme, cada posição parada,
## a subida (passagem e montada, no quadro do contato), a finalização (chave) e o 3º tapinha, a raspada (você de pernas para cima) e o levantar, a escapada,
## o tempo (rodada dele), o intervalo, a faixa estreita (nível 5) e o prêmio (AQUECIDO, virada, já guardado, zero e SAIR).
## Usa o auditor `au` e os ajudantes do `estados_f7a2.gd` (`au._f7a2`: _preparar, _entrar, _checar_balao_convite, _checar_hud).
## O relógio do GameState fica parado: a lógica anda pelos `passo()` desta ferramenta; a tela só lê e reage. As capturas dos golpes saem no QUADRO DO
## CONTATO (par parado no quadro marcado no manifest), para a imagem provar o que o estado diz. Receitas: docs/fases/polimento2f-api.md.

const NOMES := [
	"p2f_balao_garagem", "p2f_balao_academia", "p2f_contagem", "p2f_primeira",
	"p2f_faixa_topo", "p2f_faixa_pe", "p2f_encaixou", "p2f_guarda", "p2f_passagem", "p2f_montada",
	"p2f_subiu_passagem", "p2f_subiu_montada", "p2f_finalizou", "p2f_tapinha",
	"p2f_raspou", "p2f_raspou_levanta", "p2f_escapada", "p2f_tempo", "p2f_intervalo", "p2f_faixa_estreita",
	"p2f_premio_aquecido", "p2f_premio_virada", "p2f_premio_ja", "p2f_premio_zero", "p2f_premio_sair",
]
const ARTE := "bjj"
const CABECAS := Rect2(140, 176, 290, 70)  # a dupla (as cabeças) e o Osmar, iguais aos da TelaPegada (sem citar a classe: ela usa o GameState)
const OSMAR := Rect2(-10, 150, 130, 150)
const FAIXA_LISA := Rect2(472, 0, 168, 360)

var au


func _init(auditor) -> void:
	au = auditor


## Captura sem o "VAI!" que sobra quando o estado é forçado direto para "jogando" (no jogo de verdade ele já sumiu antes do primeiro golpe).
func _ver(nome: String) -> void:
	var t: Node = au._cena.get_node("Fluxo").treino if au._cena != null and au._cena.has_node("Fluxo") else null
	if t != null and t.has_method("_contato_tap") and t._centro.text == au._txt("mini_go"):
		t._centro.visible = false
	await au._ver(nome)


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _rodar_p2f() -> void:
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
	for c in [["p2f_balao_garagem", "garage"], ["p2f_balao_academia", "gym"]]:
		if not au._quer(c[0]):
			continue
		au._estado = c[0]
		au._f7a2._preparar(c[1], ARTE, "pegada")
		await au._abrir()
		await au._esperar(0.4)
		au._f7a2._checar_balao_convite(c[0])
		var b: Node = au._cena._convite
		au._exigir(b.ativo() and b.kind == "pegada" and b._icone == "icon_pegada_16", c[0], "o convite da Pegada mostra o ícone da mão na faixa")
		await _ver(c[0])


## Seis movimentos do encaixe (os do design §7), repetidos: o estado de cada captura é sempre o mesmo.
func _seq() -> Array:
	var r: Array = []
	for g in [[0.80, 0.0, 1.0], [0.30, 0.5, 1.0], [0.75, 1.0, 0.0], [0.20, 0.0, 1.0], [0.60, 0.5, 1.0], [0.15, 1.0, 1.0]]:
		r.append({"ut": g[0], "ud": g[1], "ux": g[2]})
	return r


## Entra na Pegada pelo botão IR de verdade e troca a lógica por uma semeada.
func _entrar(nome: String, nivel: int = 0, primeira: bool = false, seq: Array = [], local: String = "garage") -> Node:
	var tela: Node = await au._f7a2._entrar(nome, local, ARTE, "pegada")
	if tela == null:
		return null
	au._exigir(tela.has_method("_contato_tap"), nome, "IR do convite 'pegada' abre a TelaPegada")
	if not tela.has_method("_contato_tap"):
		return null
	au._f7a2._checar_hud(nome, tela)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	var j = load("res://scripts/minigame_pegada.gd").new(au.gs.minigames.pegada, nivel, r, primeira, _seq() if seq.is_empty() else seq)
	au.gs._treino_jogo = j
	tela.jogo = j
	au.gs.set_process(false)  # o relógio do GameState fica parado: a lógica anda só pelos passo() desta ferramenta
	await au._esperar(0.1)
	return tela


## "Parada em jogo": a manga em M, a faixa em volta dela, a posição P e a barra em `barra`.
func _base(j, m: float, p: int, barra: float = 0.40) -> void:
	j.fase = "jogando"
	j.m_estado = "parado"
	j.m_ate = 999.0
	j.m = m
	j.y = clampf(m - j.h / 2.0, 0.0, 1.0 - j.h)
	j.v = 0.0
	j.pos = p
	j.barra = barra


## Espera tudo o que estava marcado no tempo (contatos) acontecer. `ids` vazio = qualquer um.
func _agenda_vazia(tela: Node, ids: Array) -> bool:
	for it in tela._agenda:
		if ids.is_empty() or str(it.id) in ids:
			return false
	return true


func _esperar_contato(tela: Node, ids: Array) -> void:
	for i in 120:
		if _agenda_vazia(tela, ids):
			break
		await au._esperar(0.02)


func _textos(tela: Node) -> Array:
	var lista: Array = []
	for l in tela._mundo.find_children("*", "Label", true, false):
		if str(l.text) != "" and not l.is_queued_for_deletion():
			lista.append(str(l.text))
	return lista


## Textos que sobem no mundo: dentro da tela, na parede (acima de y 172) e longe das cabeças da dupla e do Osmar.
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
		au._exigir(gy >= 34.0 and r.end.y <= 172.0 and r.position.x >= 4.0 and r.end.x <= 636.0, nome, 'o texto "%s" sai da parede livre (centro %.0f, topo %.0f, fundo %.0f)' % [str(l.text), cx, gy, r.end.y])
		au._exigir(not r.intersects(CABECAS) and not r.intersects(OSMAR), nome, 'o texto "%s" cobre uma cabeça (%s)' % [str(l.text), str(r)])
	if esperar_algum:
		au._exigir(vistos > 0, nome, "tinha texto subindo no contato")


## A corda, a faixa e a barra da posição inteiras dentro da faixa lisa; a faixa e a manga dentro da corda (nada cortado); os 3 degraus ao lado.
func _barra_no_lugar(nome: String, tela: Node) -> void:
	var c: Control = tela._corda
	var pb: Control = tela._posbarra
	au._exigir(FAIXA_LISA.encloses(c.get_global_rect()) and FAIXA_LISA.encloses(pb.get_global_rect()), nome, "a corda e a barra da posição ficam na faixa lisa (%s, %s)" % [au._fmt(c.get_global_rect()), au._fmt(pb.get_global_rect())])
	au._exigir(not c.get_global_rect().intersects(pb.get_global_rect()), nome, "a corda não encosta na barra da posição")
	var e: Dictionary = tela.jogo.estado()
	var base: float = c.par(300.0 - float(e.faixa.y) * 232.0)
	var topo: float = c.par(300.0 - (float(e.faixa.y) + float(e.faixa.h)) * 232.0)
	au._exigir(topo >= 64.0 and base <= 304.0, nome, "a faixa fica dentro da corda (topo %.0f, pé %.0f)" % [topo, base])
	var cy: float = c.par(300.0 - float(e.encaixe) * 232.0)
	au._exigir(cy - 10.0 >= 64.0 and cy + 14.0 <= 304.0, nome, "a manga fica dentro da corda (y %.0f)" % cy)
	for d in tela._degraus:
		var r: Rect2 = (d.cartao as Control).get_global_rect()
		au._exigir(FAIXA_LISA.encloses(r) and not r.intersects(c.get_global_rect()), nome, "os degraus ficam na faixa lisa, ao lado da corda (%s)" % au._fmt(r))
	for i in range(1, tela._degraus.size()):
		var a: Rect2 = (tela._degraus[i - 1].cartao as Control).get_global_rect()
		var b: Rect2 = (tela._degraus[i].cartao as Control).get_global_rect()
		au._exigir(is_equal_approx(a.size.x, b.size.x) and is_equal_approx(a.size.y, b.size.y) and is_equal_approx(b.position.y - a.end.y, 4.0) and is_equal_approx(a.position.x, b.position.x), nome, "os degraus são iguais e alinhados")


## O degrau aceso é o da posição de verdade (os outros apagados).
func _degrau_aceso(nome: String, tela: Node, pos: int) -> void:
	for d in tela._degraus:
		var aceso: bool = (d.cartao as Control).modulate.r > 0.9
		au._exigir(aceso == (int(d.pos) == pos), nome, "só o degrau da posição %d está aceso" % pos)


func _telas() -> void:
	if au._quer("p2f_contagem"):
		var tela: Node = await _entrar("p2f_contagem")
		if tela != null:
			var j = tela.jogo
			au._exigir(tela._centro.visible and tela._centro.text == au._txt("mini_ready"), "p2f_contagem", "a contagem mostra PREPARAR")
			var frase := ""
			for l in tela._dica_linhas:
				frase += ("\n" if frase != "" else "") + str(l.text)
			au._exigir(tela._dica_placa.visible and frase == au._txt("pegada_tip") and frase != "", "p2f_contagem", "a frase da contagem aparece na placa do centro")
			var pr: Rect2 = tela._dica_placa.get_global_rect()
			au._exigir(not pr.grow(8.0).intersects(CABECAS) and not pr.grow(8.0).intersects(OSMAR), "p2f_contagem", "a placa da frase tem 8 px de margem das cabeças e do Osmar (%s)" % au._fmt(pr))
			au._exigir(pr.end.y <= 170.0 and absf(pr.get_center().x - 320.0) <= 1.0, "p2f_contagem", "a placa fica acima de y 170 e no meio da tela")
			au._exigir(tela._rot_rodada.text == "RODADA 1/3", "p2f_contagem", "HUD: RODADA 1/3")
			var e: Dictionary = j.estado()
			au._exigir(bool(e.aula) and str(e.fase) == "contagem", "p2f_contagem", "a aula (manga parada) já está à vista na contagem")
			au._exigir(absf(float(e.encaixe) - (float(e.faixa.y) + float(e.faixa.h) / 2.0)) <= float(e.faixa.h) / 2.0 and bool(e.dentro), "p2f_contagem", "a faixa já está em volta da manga")
			au._exigir(tela._par_acao == "guard" and tela._parc.nome_sprite == "spar_partner_jj_pegada_guard", "p2f_contagem", "o par começa na guarda (%s)" % tela._par_acao)
			au._exigir(tela._jog.nome_sprite.begins_with("fight_player_pegada_guard"), "p2f_contagem", "o lutador está na guarda (%s)" % tela._jog.nome_sprite)
			_degrau_aceso("p2f_contagem", tela, 0)
			_barra_no_lugar("p2f_contagem", tela)
			tela._ao_clique_mundo(Vector2(300, 200))  # apertar na contagem não move nada (a lógica ignora)
			au._exigir(not bool(j.estado().segurando) and j.subidas == 0, "p2f_contagem", "segurar na contagem é ignorado")
			tela._ao_soltar()
			tela._par_parar(0, 0)
			await _ver("p2f_contagem")
	if au._quer("p2f_primeira"):
		var tela2: Node = await _entrar("p2f_primeira", 0, true)
		if tela2 != null:
			var j2 = tela2.jogo
			j2.passo(2.0 + 0.3)
			await au._esperar(0.3)
			var e2: Dictionary = j2.estado()
			au._exigir(bool(e2.primeira_vez) and bool(e2.aula) and float(e2.faixa.v) < 0.0 and not bool(e2.dentro), "p2f_primeira", "1ª vez: a faixa cai da aula e sai de cima da manga (y %.2f)" % float(e2.faixa.y))
			au._exigir(tela2._dica_placa.visible, "p2f_primeira", "a frase continua nos primeiros segundos da 1ª partida")
			_barra_no_lugar("p2f_primeira", tela2)
			tela2._par_parar(0, 0)
			await _ver("p2f_primeira")
	for par in [["p2f_faixa_topo", 0.90, true], ["p2f_faixa_pe", 0.10, false]]:
		if not au._quer(par[0]):
			continue
		var tela3: Node = await _entrar(par[0])
		if tela3 == null:
			continue
		var j3 = tela3.jogo
		_base(j3, float(par[1]), 0)
		j3.y = 1.0 - j3.h if bool(par[2]) else 0.0
		await au._esperar(0.3)
		var e3: Dictionary = j3.estado()
		au._exigir(absf(float(e3.faixa.y) - (1.0 - float(e3.faixa.h) if bool(par[2]) else 0.0)) < 0.001, par[0], "a faixa encostada no %s" % ("topo" if bool(par[2]) else "pé"))
		_barra_no_lugar(par[0], tela3)
		tela3._par_parar(0, 0)
		await _ver(par[0])
	if au._quer("p2f_encaixou"):
		var tela4: Node = await _entrar("p2f_encaixou")
		if tela4 != null:
			var j4 = tela4.jogo
			_base(j4, 0.50, 0, 0.60)
			j4.firme = 0.35
			await au._esperar(0.3)
			au._exigir(bool(j4.estado().encaixou) and tela4._corda.firme and absf(tela4._posbarra.cheia - 0.60) < 0.001, "p2f_encaixou", "borda clara na faixa e a barra da posição enchendo (%.2f)" % tela4._posbarra.cheia)
			_barra_no_lugar("p2f_encaixou", tela4)
			tela4._par_parar(0, 0)
			await _ver("p2f_encaixou")
	for par in [["p2f_guarda", 0, "guard"], ["p2f_passagem", 1, "side"], ["p2f_montada", 2, "mounted"]]:
		if not au._quer(par[0]):
			continue
		var tela5: Node = await _entrar(par[0])
		if tela5 == null:
			continue
		_base(tela5.jogo, 0.55, int(par[1]))
		await au._esperar(0.3)
		au._exigir(tela5._par_acao == par[2] and tela5._parc.nome_sprite == "spar_partner_jj_pegada_" + par[2], par[0], "o par está na posição certa (%s)" % tela5._par_acao)
		_degrau_aceso(par[0], tela5, int(par[1]))
		_barra_no_lugar(par[0], tela5)
		tela5._par_parar(0, 0)
		await _ver(par[0])
	for par in [["p2f_subiu_passagem", 0, "pass", "PASSOU!"], ["p2f_subiu_montada", 1, "mount", "MONTOU!"]]:
		if not au._quer(par[0]):
			continue
		var tela6: Node = await _entrar(par[0])
		if tela6 == null:
			continue
		var j6 = tela6.jogo
		_base(j6, 0.55, int(par[1]))
		j6.firme = 1.0
		j6.barra = 0.99
		j6.passo(0.02)
		await au._esperar(0.1)
		await _esperar_contato(tela6, ["contato_subiu"])
		tela6._par_parar(2, 2)  # o quadro do contato (contact_frames do manifest)
		await au._esperar(0.04)
		au._exigir(j6.pos == int(par[1]) + 1 and str(j6.momento) == "passou", par[0], "subiu de posição (pos %d)" % j6.pos)
		au._exigir(tela6._par_acao == par[2] and tela6._parc.nome_sprite == "spar_partner_jj_pegada_" + par[2], par[0], "o par toca a passagem certa (%s)" % tela6._par_acao)
		au._exigir(par[3] in _textos(tela6) and "+1" in _textos(tela6), par[0], "saem o %s e o +1 (%s)" % [par[3], str(_textos(tela6))])
		au._exigir(not tela6._dica_placa.visible, par[0], "a frase some na 1ª subida")
		_textos_no_lugar(par[0], tela6)
		_degrau_aceso(par[0], tela6, int(par[1]) + 1)
		await _ver(par[0])
	if au._quer("p2f_finalizou") or au._quer("p2f_tapinha") or au._quer("p2f_intervalo"):
		for nome in ["p2f_finalizou", "p2f_tapinha", "p2f_intervalo"]:
			if not au._quer(nome):
				continue
			var tela7: Node = await _entrar(nome)
			if tela7 == null:
				continue
			var j7 = tela7.jogo
			_base(j7, 0.55, 2)
			j7.firme = 1.0
			j7.barra = 0.99
			j7.passo(0.02)
			await au._esperar(0.1)
			au._exigir(j7.fase == "intervalo" and j7.resultado_rod[0] == "sua" and j7.finalizacoes == 1, nome, "finalizou: rodada 1 é sua e o intervalo começou")
			if nome == "p2f_finalizou":
				await _esperar_contato(tela7, ["contato_final"])
				tela7._par_parar(2, 2)
				await au._esperar(0.04)
				au._exigir(tela7._par_acao == "finish" and tela7._parc.nome_sprite == "spar_partner_jj_pegada_finish", nome, "o par está na chave de braço (%s)" % tela7._par_acao)
				au._exigir(tela7._letreiro.visible and tela7._letreiro.text == au._txt("pegada_finish"), nome, "o letreiro FINALIZOU! aparece")
				au._exigir(tela7._balao != null and tela7._osmar.nome_sprite == "pegada_osmar_isso", nome, 'o Osmar diz "isso! bateu."')
				au._exigir(tela7._respira.visible, nome, "RESPIRA no intervalo")
				_textos_no_lugar(nome, tela7, false)
			elif nome == "p2f_tapinha":
				for i in 200:
					if tela7._tap_k >= 3:
						break
					await au._esperar(0.02)
				tela7._par_parar(2, 2)
				await au._esperar(0.04)
				au._exigir(tela7._tap_k == 3 and tela7._par_acao == "tap" and tela7._parc.nome_sprite == "spar_partner_jj_pegada_tap", nome, "3º tapinha no tatame (tapinhas %d, %s)" % [tela7._tap_k, tela7._par_acao])
				au._exigir(tela7._letreiro.visible, nome, "o letreiro continua até o fim do intervalo")
			else:
				await au._esperar(0.7)
				tela7._par_parar(2, 2)
				var e7: Dictionary = j7.estado()
				au._exigir(tela7._respira.visible and tela7._rot_rodada.text == "RODADA 2/3", nome, "RESPIRA e RODADA 2/3")
				au._exigir(float(e7.faixa.y) == 0.0 and int(e7.posicao) == 0 and absf(float(e7.barra) - 0.40) < 0.001, nome, "faixa no pé, guarda e barra a 0,40")
				au._exigir(not tela7._dica_placa.visible, nome, "sem a frase no intervalo")
				_degrau_aceso(nome, tela7, 0)
				_barra_no_lugar(nome, tela7)
			await _ver(nome)
	for par in [["p2f_raspou", 1, "RASPOU!"], ["p2f_raspou_levanta", 2, ""]]:
		if not au._quer(par[0]):
			continue
		var tela8: Node = await _entrar(par[0])
		if tela8 == null:
			continue
		var j8 = tela8.jogo
		_base(j8, 0.90, int(par[1]))
		j8.y = 0.0
		j8.barra = 0.005
		j8.passo(0.02)
		await au._esperar(0.1)
		au._exigir(j8.raspadas == 1 and j8.pos == int(par[1]) - 1 and str(j8.momento) == "raspou", par[0], "ele raspou: volta uma posição (pos %d)" % j8.pos)
		if par[0] == "p2f_raspou":
			await _esperar_contato(tela8, ["contato_raspou"])
			tela8._par_parar(1, 1)  # o quadro do contato: você de pernas para cima, ele por cima, rindo
			await au._esperar(0.04)
			au._exigir(tela8._par_acao == "swept" and tela8._parc.nome_sprite == "spar_partner_jj_pegada_swept", par[0], "o par está na raspada (%s)" % tela8._par_acao)
			au._exigir(par[2] in _textos(tela8), par[0], "sai o rótulo cinza RASPOU! (%s)" % str(_textos(tela8)))
			_textos_no_lugar(par[0], tela8)
			for l in tela8._mundo.find_children("*", "Label", true, false):
				if str(l.text) == par[2] and not l.is_queued_for_deletion():
					au._exigir(l.scale.x == 2.0, par[0], "o RASPOU! é grande (escala 2)")
					var rl := Rect2(l.global_position.x + l.size.x - (l as Label).get_minimum_size().x, l.global_position.y + 4.0, (l as Label).get_minimum_size().x * 2.0, 14.0)
					au._exigir(rl.end.y >= 150.0 and not rl.grow(6.0).intersects(CABECAS), par[0], "o RASPOU! fica perto dos corpos, a 6 px ou mais das cabeças (%s)" % str(rl))
		else:
			j8.passo(0.82)
			await au._esperar(0.3)
			au._exigir(str(j8.momento) == "luta" and tela8._ocupado == "" and tela8._par_acao == "side", par[0], "levantou: volta à posição de baixo (%s, %s)" % [str(j8.momento), tela8._par_acao])
			tela8._par_parar(0, 0)
			_degrau_aceso(par[0], tela8, 1)
		_barra_no_lugar(par[0], tela8)
		await _ver(par[0])
	if au._quer("p2f_escapada"):
		var tela9: Node = await _entrar("p2f_escapada", 0, false, [{"ut": 0.9, "ud": 0.0, "ux": 0.0}])
		if tela9 != null:
			var j9 = tela9.jogo
			_base(j9, 0.45, 0)
			j9.m_ate = 0.0  # o encaixe sai agora, em escapada (ux 0 < dart_chance)
			j9.passo(0.02)
			await au._esperar(0.1)
			au._exigir(j9.escapadas == 1 and bool(tela9._vigia_t > 0.0), "p2f_escapada", "a escapada disparou com a manga dentro da faixa")
			j9.passo(0.4)
			await au._esperar(0.15)
			au._exigir(not bool(j9.estado().dentro) and au._txt("pegada_escape") in _textos(tela9), "p2f_escapada", "a manga saiu de dentro: ESCAPOU! (%s)" % str(_textos(tela9)))
			_textos_no_lugar("p2f_escapada", tela9)
			_barra_no_lugar("p2f_escapada", tela9)
			tela9._par_parar(0, 0)
			await _ver("p2f_escapada")
	if au._quer("p2f_tempo"):
		var tela10: Node = await _entrar("p2f_tempo")
		if tela10 != null:
			var j10 = tela10.jogo
			_base(j10, 0.55, 1)
			j10.relogio = 11.99
			j10.passo(0.02)
			await au._esperar(0.15)
			tela10._par_parar(1, 1)
			await au._esperar(0.04)
			au._exigir(j10.fase == "intervalo" and j10.resultado_rod[0] == "dele" and j10.derrotas == 1, "p2f_tempo", "o tempo acabou: rodada dele")
			au._exigir(tela10._par_acao == "time" and tela10._parc.nome_sprite == "spar_partner_jj_pegada_time", "p2f_tempo", "o par está sentado, braço no ar (%s)" % tela10._par_acao)
			au._exigir(tela10._letreiro.visible and tela10._letreiro.text == au._txt("pegada_time"), "p2f_tempo", "o letreiro TEMPO!")
			au._exigir(tela10._respira.visible, "p2f_tempo", "RESPIRA no intervalo")
			await _ver("p2f_tempo")
	if au._quer("p2f_faixa_estreita"):
		var tela11: Node = await _entrar("p2f_faixa_estreita", 5)
		if tela11 != null:
			var j11 = tela11.jogo
			_base(j11, 0.55, 2)
			await au._esperar(0.3)
			au._exigir(int(j11.estado().nivel) == 5 and absf(float(j11.estado().faixa.h) - 0.30) < 0.001, "p2f_faixa_estreita", "nível 5: faixa de 0,30")
			_barra_no_lugar("p2f_faixa_estreita", tela11)
			tela11._par_parar(0, 0)
			await _ver("p2f_faixa_estreita")


func _premios() -> void:
	# Cada _entrar() para o relógio do GameState; os estados seguintes do auditor o querem de volta (o fim de _premios o devolve).
	var casos := [
		["p2f_premio_aquecido", 2, 0, [3, 3, 0], ["sua", "sua", ""], 2, 1, "venceu 2 a 0: AQUECIDO novo", false],
		["p2f_premio_virada", 2, 1, [3, 1, 3], ["sua", "dele", "sua"], 2, 4, "virada 2 a 1: AQUECIDO novo", false],
		["p2f_premio_ja", 2, 0, [3, 3, 0], ["sua", "sua", ""], 2, 0, "AQUECIDO já guardado: não acumula", true],
		["p2f_premio_zero", 0, 2, [0, 0, 0], ["dele", "dele", ""], 0, 16, "zero pontos: ESCORREGADIO DEMAIS", false],
	]
	for c in casos:
		if not au._quer(c[0]):
			continue
		var tela: Node = await _entrar(c[0])
		if tela == null:
			continue
		var j = tela.jogo
		if bool(c[8]):
			au.gs.convite["warm"] = true
		j.vitorias = int(c[1])
		j.derrotas = int(c[2])
		j.melhor_rod = (c[3] as Array).duplicate()
		j.resultado_rod = (c[4] as Array).duplicate()
		j.finalizacoes = int(c[5])
		j.raspadas = int(c[6])
		j.rodada = 2 if int(c[1]) + int(c[2]) < 3 else 3
		j.fase = "fim"
		await au._esperar(0.8)
		var p: Dictionary = tela.premio
		au._exigir(tela.janela != null, c[0], "a janela do prêmio abriu")
		match c[0]:
			"p2f_premio_aquecido", "p2f_premio_virada":
				au._exigir(bool(p.get("venceu", false)) and bool(p.get("aquecido", false)), c[0], str(c[7]))
			"p2f_premio_ja":
				au._exigir(bool(p.get("aquecido_ja", false)) and not bool(p.get("aquecido", false)), c[0], str(c[7]))
			_:
				au._exigir(int(p.get("pontos", 1)) == 0 and not bool(p.get("venceu", true)), c[0], str(c[7]))
		await _ver(c[0])
	if au._quer("p2f_premio_sair"):
		var tela2: Node = await _entrar("p2f_premio_sair")
		if tela2 != null:
			var j2 = tela2.jogo
			j2.passo(2.0 + 5.0)
			j2.melhor_rod = [2, 0, 0]
			j2.raspadas = 3
			await au._esperar(0.2)
			tela2._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela2.janela != null and bool(tela2.premio.get("saiu", false)) and not bool(tela2.premio.get("venceu", true)) and int(tela2.premio.get("pontos", 0)) == 2, "p2f_premio_sair", "SAIR no meio leva os pontos até ali, sem AQUECIDO")
			await _ver("p2f_premio_sair")
