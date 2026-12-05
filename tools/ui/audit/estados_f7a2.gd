extends RefCounted
## Estados do ui_audit.gd: Fase 7a2 (Treino fora de hora): balão do convite do Osmar nos dois locais (Choque e Demonstração, com o ícone do minigame), tela do
## Choque Boxe e Jiu-jitsu (começo, rajada, pausa, finta, fôlego baixo, ponto, prêmio), Demonstração (contagem, carregando, faixa perto do topo, acerto, erro cedo e
## tarde, tijolo, vulto, prêmios, 1ª vez), prévia e HUD com AQUECIDO e o recorte de jornal do vulto nos dois locais.
## Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd). O roteiro do minigame é semeado de novo depois do IR para o estado
## ser sempre o mesmo (o IR sorteia o roteiro com `randomize()`).

const NOMES := [
	"f7a2_balao_garagem_spar", "f7a2_balao_garagem_demo", "f7a2_balao_academia_spar", "f7a2_balao_academia_demo", "f7a2_balao_espera",
	"f7a2_choque_boxe_comeco", "f7a2_choque_boxe_rajada", "f7a2_choque_boxe_pausa", "f7a2_choque_boxe_finta", "f7a2_choque_boxe_folego",
	"f7a2_choque_boxe_ponto", "f7a2_choque_boxe_premio", "f7a2_choque_boxe_premio_derrota",
	"f7a2_choque_jj_comeco", "f7a2_choque_jj_rajada", "f7a2_choque_jj_pausa", "f7a2_choque_jj_finta", "f7a2_choque_jj_folego",
	"f7a2_choque_jj_ponto", "f7a2_choque_jj_premio",
	"f7a2_demo_comeco", "f7a2_demo_carregando", "f7a2_demo_faixa_alta", "f7a2_demo_acerto", "f7a2_demo_erro_cedo", "f7a2_demo_erro_tarde",
	"f7a2_demo_tijolo", "f7a2_demo_vulto", "f7a2_demo_premio", "f7a2_demo_premio_zero", "f7a2_demo_premio_tijolo", "f7a2_demo_primeira",
	"f7a2_previa_aquecido", "f7a2_hud_aquecido", "f7a2_recorte_garagem", "f7a2_recorte_academia",
]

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


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

## Põe a carreira no local com arte (ou sem) e marcos, e deixa o convite `tipo` aberto. Antes de _abrir().
func _preparar(local: String, arte: String, tipo: String) -> void:
	au._novo_jogo()
	if local == "gym":
		au._academia(arte if arte != "" else "boxing", ["treadmill", "jump_rope"], 800.0, "punching_bag", 4)
		au.gs._gravar_marco("cena_primeira_academia", {}, false)
	elif arte != "":
		au._garagem_arte(arte, ["treadmill", "jump_rope"], 800.0)
	au.gs._gravar_marco("garage_saved", {}, false)
	au.gs._gravar_marco("garage_saved_seen", {}, false)
	if tipo != "":
		au.gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": tipo, "open_since": 395.0, "last": tipo, "warm": false}
	au.gs._convite_local = au.gs.local_id  # chegar de outro local fecha o convite (MUDAR); aqui já estamos nele


## Abre a cena com o balão do convite, aperta IR pelo botão de verdade e devolve a tela do minigame (ou null).
func _entrar(nome: String, local: String, arte: String, tipo: String) -> Node:
	au._estado = nome
	_preparar(local, arte, tipo)
	await au._abrir()
	await au._esperar(0.3)
	var conv: Node = au._cena._convite
	au._exigir(conv.ativo() and conv.kind == tipo, nome, "o balão do convite deveria estar na tela (%s)" % tipo)
	if not conv.ativo():
		return null
	conv._botao.pressed.emit()
	await au._esperar(0.15)
	var tela: Node = au._cena.get_node("Fluxo").treino
	au._exigir(tela != null, nome, "IR deveria abrir a tela do minigame")
	return tela


## Troca o minigame por um com o roteiro semeado (k): o estado de cada captura é sempre o mesmo.
func _semear_choque(tela: Node, arte: String, k: int) -> Variant:
	var r := RandomNumberGenerator.new()
	r.seed = k
	var j = load("res://scripts/minigame_choque.gd").new(au.gs.minigames.spar, arte, au.gs.indice_escada, r)
	au.gs._treino_jogo = j
	tela.jogo = j
	return j


## Semente cujo roteiro tem rajada, pausa e finta depois dos 4 s (para as capturas do meio do jogo).
func _achar_roteiro(arte: String) -> int:
	for k in range(1, 400):
		var r := RandomNumberGenerator.new()
		r.seed = k
		var j = load("res://scripts/minigame_choque.gd").new(au.gs.minigames.spar, arte, au.gs.indice_escada, r)
		var tem := {"burst": false, "pause": false, "feint": false}
		for p in j.roteiro():
			if float(p.a) >= 4.0 and float(p.f) < 24.0:
				tem[str(p.tipo)] = true
		if tem.burst and tem.pause and tem.feint:
			return k
	return 1


func _padrao(j: Variant, tipo: String) -> Dictionary:
	for p in j.roteiro():
		if str(p.tipo) == tipo and float(p.a) >= 4.0:
			return p
	return {}


## Anda o jogo até o tempo `t` (a lógica anda em passos fixos; a UI não faz isto, só a ferramenta de captura).
func _ir(j: Variant, t: float) -> void:
	if j.fase == "contagem":
		j.passo(2.05)
	if j.tempo < t:
		j.passo(t - j.tempo)


func _checar_hud(nome: String, tela: Node) -> void:
	au._exigir(tela.visible and tela.get_global_rect().encloses(Rect2(Vector2.ZERO, Vector2(640, 360))), nome, "a tela do treino cobre a janela inteira")


# ---------------------------------------------------------------------------------------------
# Estados
# ---------------------------------------------------------------------------------------------

func _rodar_fase7a2() -> void:
	if not _alguma():
		return
	await _baloes()
	for par in [["boxing", "boxe"], ["bjj", "jj"]]:
		await _choque(par[0], par[1])
	await _demo()
	await _aquecido()
	await _recortes()


func _checar_balao_convite(nome: String) -> void:
	var b: Node = au._cena._convite
	au._exigir(b.ativo(), nome, "o balão do convite deveria estar na tela")
	if not b.ativo():
		return
	var r: Rect2 = b.retangulo_total()
	au._exigir(not r.intersects(au.NO_COVER_6A), nome, "o balão cobre a zona do alvo: %s" % au._fmt(r))
	au._exigir(au.UTIL_6A.encloses(r), nome, "o balão sai da sala: %s" % au._fmt(r))
	var sala: Node = au._cena.get_node("Sala")
	for e in sala.cabecas_a_evitar("coach"):
		au._exigir(not r.intersects(e), nome, "o balão cobre a cabeça de outro personagem: %s x %s" % [au._fmt(r), au._fmt(e)])
	var bt: Control = b._botao
	au._exigir(bt != null and r.encloses(bt.get_global_rect()), nome, "o botão IR fica dentro do balão")


func _baloes() -> void:
	var casos := [["f7a2_balao_garagem_spar", "garage", "spar"], ["f7a2_balao_garagem_demo", "garage", "demo"],
		["f7a2_balao_academia_spar", "gym", "spar"], ["f7a2_balao_academia_demo", "gym", "demo"]]
	for c in casos:
		if not au._quer(c[0]):
			continue
		au._estado = c[0]
		_preparar(c[1], "boxing", c[2])
		await au._abrir()
		await au._esperar(0.4)
		_checar_balao_convite(c[0])
		await au._ver(c[0])
	if au._quer("f7a2_balao_espera"):
		# A caixa de equipamento anima abrindo: o balão espera; terminou a animação, ele aparece.
		au._estado = "f7a2_balao_espera"
		_preparar("garage", "boxing", "spar")
		await au._abrir()
		await au._esperar(0.4)
		var sala: Node = au._cena.get_node("Sala")
		sala._revelar["speed_bag"] = true
		await au._esperar(0.25)
		au._exigir(not au._cena._convite.ativo(), "f7a2_balao_espera", "o balão deve esperar a caixa abrindo")
		sala._revelar.erase("speed_bag")
		await au._esperar(0.3)
		au._exigir(au._cena._convite.ativo(), "f7a2_balao_espera", "o balão volta quando a caixa termina")
		# Em cena, o balão não existe (convite escondido pelo estado, UI também).
		au._cena.cena_forcada = true
		await au._esperar(0.2)
		au._exigir(not au._cena._convite.ativo(), "f7a2_balao_espera", "em cena o balão do convite não aparece")
		au._cena.cena_forcada = false
		await au._esperar(0.2)
		await au._ver("f7a2_balao_espera")


func _choque(arte: String, tag: String) -> void:
	var p := "f7a2_choque_%s_" % tag
	if not _quer_prefixo(p):
		return
	var local := "gym"
	var k := 1
	# Começo: contagem PREPARAR.
	if au._quer(p + "comeco"):
		var tela: Node = await _entrar(p + "comeco", local, arte, "spar")
		if tela != null:
			_checar_hud(p + "comeco", tela)
			au._exigir(tela._centro.visible and tela._centro.text == au._txt("mini_ready"), p + "comeco", "a contagem mostra PREPARAR")
			au._exigir(tela._dica.text == au._txt("spar_tip_bjj" if arte == "bjj" else "spar_tip_boxing"), p + "comeco", "a dica de controle da arte")
			await au._ver(p + "comeco")
	# Meio do jogo: rajada, pausa, finta, fôlego baixo, ponto.
	for tipo in ["rajada", "pausa", "finta", "folego", "ponto"]:
		var nome: String = p + tipo
		if not au._quer(nome):
			continue
		var tela: Node = await _entrar(nome, local, arte, "spar")
		if tela == null:
			continue
		if k == 1:
			k = _achar_roteiro(arte)
		var j = _semear_choque(tela, arte, k)
		match tipo:
			"rajada":
				var r := _padrao(j, "burst")
				_ir(j, float(r.a) + 0.15 * (float(r.i) - float(r.a)))
				await au._esperar(0.05)
				au._exigir(tela._aviso_ico.visible and tela._aviso_txt.visible, nome, "o aviso da rajada aparece no parceiro")
				au._exigir(tela._aviso_txt.text == au._txt("spar_warn_pull" if arte == "bjj" else "spar_warn_burst"), nome, "texto do aviso da rajada")
			"pausa":
				var r := _padrao(j, "pause")
				_ir(j, float(r.i) + 0.12)
				await au._esperar(0.05)
				au._exigir(tela._x2.visible, nome, "o X2 aparece enquanto a pausa vale")
			"finta":
				var r := _padrao(j, "feint")
				_ir(j, float(r.a) + 0.62 * (float(r.i) - float(r.a)))
				await au._esperar(0.05)
				au._exigir(tela._aviso_ico.visible and tela._aviso_ico.nome_sprite == "ui_warn_feint", nome, "a finta usa o ícone dela")
			"folego":
				_ir(j, 0.0)
				if arte == "bjj":
					j.apertar()
					j.passo(5.5)  # segurando o tempo todo: o fôlego zera
				else:
					for i in 40:
						j.apertar()
						j.soltar()
						j.passo(0.05)
				await au._esperar(0.1)
				au._exigir(float(j.estado().folego) < 0.25, nome, "o fôlego ficou baixo (%.2f)" % float(j.estado().folego))
				au._exigir(tela._folego_frame == 2, nome, "a barra de fôlego fica vermelha")
			"ponto":
				_ir(j, 0.0)
				j.barra = 0.99
				j.apertar()
				j.soltar()
				j.barra = 1.3
				j.passo(0.04)
				await au._esperar(0.12)
				au._exigir(j.pontos >= 1, nome, "o jogador marcou um ponto")
		await au._ver(nome)
	# Prêmio: venceu (AQUECIDO) e, no Boxe, perdeu pelo SAIR.
	if au._quer(p + "premio"):
		var tela2: Node = await _entrar(p + "premio", local, arte, "spar")
		if tela2 != null:
			var j2 = _semear_choque(tela2, arte, 1)
			_ir(j2, 29.9)
			j2.barra = 0.0
			j2.pontos = 3
			j2.pontos_dele = 1
			j2.passo(0.5)
			await au._esperar(0.8)
			au._exigir(tela2.janela != null, p + "premio", "a tela de prêmio abre no fim")
			if tela2.janela != null:
				au._exigir(bool(tela2.premio.get("aquecido", false)), p + "premio", "vencer guarda o AQUECIDO")
			await au._ver(p + "premio")
	if tag == "boxe" and au._quer(p + "premio_derrota"):
		var tela3: Node = await _entrar(p + "premio_derrota", local, arte, "spar")
		if tela3 != null:
			var j3 = _semear_choque(tela3, arte, 1)
			_ir(j3, 6.0)
			j3.barra = 0.0
			j3.pontos = 1
			j3.pontos_dele = 2
			await au._esperar(0.1)
			tela3._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela3.janela != null and not bool(tela3.premio.get("venceu", true)), p + "premio_derrota", "SAIR leva o prêmio sem AQUECIDO")
			await au._ver(p + "premio_derrota")


## Troca o minigame por uma Demonstração com as faixas combinadas (centros) e devolve a lógica. `primeira` = 1ª partida da vida (mais lenta).
func _semear_demo(tela: Node, centros: Array = [0.7], primeira: bool = true) -> Variant:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var j = load("res://scripts/minigame_demo.gd").new(au.gs.minigames.demo, au.gs.indice_escada, r, primeira, centros)
	au.gs._treino_jogo = j
	tela.jogo = j
	return j


## Aperta, espera o ponteiro chegar ao meio da faixa e solta (acerto garantido).
func _acertar(j: Variant) -> void:
	j.apertar()
	for i in 400:
		if j.p >= (j.z0 + j.z1) / 2.0:
			break
		j.passo(0.02)
	j.soltar()


func _entrar_demo(nome: String) -> Node:
	var tela: Node = await _entrar(nome, "garage", "boxing", "demo")
	if tela != null:
		_checar_hud(nome, tela)
	return tela


## Entra, joga `n` acertos (um quadro de espera entre eles, para a tela ver cada um) e devolve [tela, lógica].
func _com_acertos(nome: String, n: int, centros: Array = [0.7]) -> Array:
	var tela: Node = await _entrar_demo(nome)
	if tela == null:
		return [null, null]
	var j = _semear_demo(tela, centros)
	_ir(j, 0.0)
	for i in n:
		_acertar(j)
		await au._esperar(0.04)
		j.passo(1.05)  # a pausa do golpe
		await au._esperar(0.04)
	return [tela, j]


func _demo() -> void:
	if not _quer_prefixo("f7a2_demo_"):
		return
	if au._quer("f7a2_demo_comeco"):
		var tela: Node = await _entrar_demo("f7a2_demo_comeco")
		if tela != null:
			au._exigir(tela._centro.visible and tela._centro.text == au._txt("mini_ready"), "f7a2_demo_comeco", "a contagem mostra PREPARAR")
			au._exigir(tela._dica.visible and tela._dica.text == au._txt("demo_tip"), "f7a2_demo_comeco", "a frase da contagem aparece")
			au._exigir(not tela._rot_hold.visible, "f7a2_demo_comeco", "CARREGANDO só aparece segurando")
			au._exigir((tela._vulto != null) == bool(tela.info.get("rumor_crowd", false)), "f7a2_demo_comeco", "o vulto só aparece na partida da pista")
			await au._ver("f7a2_demo_comeco")
	if au._quer("f7a2_demo_carregando"):
		var tela2: Node = await _entrar_demo("f7a2_demo_carregando")
		if tela2 != null:
			var j2 = _semear_demo(tela2)
			_ir(j2, 0.0)
			j2.apertar()
			j2.passo(1.2)
			await au._esperar(0.08)
			au._exigir(tela2._rot_hold.visible and tela2._rot_hold.text == au._txt("demo_hold"), "f7a2_demo_carregando", "CARREGANDO aparece enquanto segura")
			au._exigir(not tela2._dica.visible, "f7a2_demo_carregando", "a frase some depois do primeiro aperto")
			au._exigir(tela2._barra._p_atual > 0.3, "f7a2_demo_carregando", "o ponteiro subiu")
			await au._ver("f7a2_demo_carregando")
	if au._quer("f7a2_demo_faixa_alta"):
		var par: Array = await _com_acertos("f7a2_demo_faixa_alta", 1, [0.9])
		if par[0] != null:
			par[1].apertar()
			par[1].passo(0.9)
			await au._esperar(0.3)
			au._exigir(float(par[1].z1) >= 0.94 and par[0]._rot_hold.visible, "f7a2_demo_faixa_alta", "faixa perto do topo (z1 %.2f)" % float(par[1].z1))
			await au._ver("f7a2_demo_faixa_alta")
	if au._quer("f7a2_demo_acerto"):
		var tela3: Node = await _entrar_demo("f7a2_demo_acerto")
		if tela3 != null:
			var j3 = _semear_demo(tela3)
			_ir(j3, 0.0)
			_acertar(j3)
			await au._esperar(0.32)
			au._exigir(j3.acertos == 1 and tela3._quebra_t >= 0.0, "f7a2_demo_acerto", "a pilha quebra no acerto")
			au._exigir(tela3._cont_rotulo.text == "1 DE 11", "f7a2_demo_acerto", "contador 1 DE 11")
			await au._ver("f7a2_demo_acerto")
	for par2 in [["erro_cedo", 0.3], ["erro_tarde", 2.3]]:
		var nome: String = "f7a2_demo_" + par2[0]
		if not au._quer(nome):
			continue
		var tela4: Node = await _entrar_demo(nome)
		if tela4 == null:
			continue
		var j4 = _semear_demo(tela4)
		_ir(j4, 0.0)
		j4.apertar()
		j4.passo(float(par2[1]))
		j4.soltar()
		await au._esperar(0.4)
		au._exigir(j4.erros == 1 and j4.acertos == 0, nome, "o golpe errou (%s)" % par2[0])
		await au._ver(nome)
	if au._quer("f7a2_demo_tijolo"):
		var par3: Array = await _com_acertos("f7a2_demo_tijolo", 6)
		if par3[0] != null:
			_acertar(par3[1])
			await au._esperar(0.35)
			au._exigir(par3[1].acertos == 7 and str(par3[1].estado().quebrada.material) == "brick", "f7a2_demo_tijolo", "quebrou o 1º tijolo")
			au._exigir(par3[0]._publico.any(func(d: Dictionary) -> bool: return d.acao == "film"), "f7a2_demo_tijolo", "gente filmando o tijolo")
			await au._ver("f7a2_demo_tijolo")
	if au._quer("f7a2_demo_vulto"):
		var tela5: Node = await _entrar_demo("f7a2_demo_vulto")
		if tela5 != null:
			tela5.definir_info({"kind": "demo", "rumor_crowd": true, "rumor_text": au._txt("black_cat_rumor_demo")})
			await au._esperar(0.3)
			au._exigir(tela5._vulto != null and tela5._boato != null, "f7a2_demo_vulto", "vulto no fundo e o balão do Osmar")
			if tela5._vulto != null:
				var menor := 9999
				for d in tela5._publico:
					menor = mini(menor, d.no.z_index)
				au._exigir(tela5._vulto.z_index < menor, "f7a2_demo_vulto", "o vulto é desenhado antes de todo o público")
			await au._ver("f7a2_demo_vulto")
	if au._quer("f7a2_demo_premio"):
		var par4: Array = await _com_acertos("f7a2_demo_premio", 3)
		if par4[0] != null:
			par4[1].passo(40.0)
			await au._esperar(0.8)
			au._exigir(par4[0].janela != null and int(par4[0].premio.get("fama", 0)) > 0 and str(par4[0].premio.get("kind", "")) == "demo", "f7a2_demo_premio", "o prêmio mostra a FAMA")
			await au._ver("f7a2_demo_premio")
	if au._quer("f7a2_demo_premio_zero"):
		var tela6: Node = await _entrar_demo("f7a2_demo_premio_zero")
		if tela6 != null:
			tela6._botao_sair.pressed.emit()
			await au._esperar(0.8)
			au._exigir(tela6.janela != null and str(tela6.premio.get("titulo", "")) == "zero", "f7a2_demo_premio_zero", "nenhum quebrado: título da praça vazia")
			await au._ver("f7a2_demo_premio_zero")
	if au._quer("f7a2_demo_premio_tijolo"):
		var par5: Array = await _com_acertos("f7a2_demo_premio_tijolo", 8)
		if par5[0] != null:
			par5[1].passo(40.0)
			await au._esperar(0.8)
			au._exigir(par5[0].janela != null and str(par5[0].premio.get("titulo", "")) == "brick", "f7a2_demo_premio_tijolo", "chegou ao tijolo: título da praça inteira")
			await au._ver("f7a2_demo_premio_tijolo")
	if au._quer("f7a2_demo_primeira"):
		var tela7: Node = await _entrar_demo("f7a2_demo_primeira")
		if tela7 != null:
			var e0: Dictionary = tela7.jogo.estado()
			au._exigir(bool(e0.primeira_vez) and absf(float(e0.fill) - 1.95 * 1.25) < 0.01, "f7a2_demo_primeira", "1ª partida: 25%% mais lenta (fill %.2f)" % float(e0.fill))
			_ir(tela7.jogo, 0.0)
			tela7.jogo.apertar()
			tela7.jogo.passo(0.7)
			await au._esperar(0.1)
			au._exigir(tela7._barra._p_atual < 0.4, "f7a2_demo_primeira", "o ponteiro sobe devagar na 1ª vez (%.2f aos 0,7 s)" % float(tela7._barra._p_atual))
			await au._ver("f7a2_demo_primeira")


func _aquecido() -> void:
	if au._quer("f7a2_previa_aquecido"):
		au._estado = "f7a2_previa_aquecido"
		_preparar("gym", "boxing", "")
		au.gs.atributos = {"strength": 600.0, "agility": 450.0, "endurance": 500.0}
		au.gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": "", "open_since": 0.0, "last": "spar", "warm": true}
		await au._abrir()
		au._cena.get_node("Fluxo").abrir_previa()
		await au._esperar(0.5)
		var j: Node = au._cena.get_node("Fluxo").janela
		au._exigir(j != null and j._aquec != null, "f7a2_previa_aquecido", "a prévia mostra a linha do AQUECIDO")
		await au._ver("f7a2_previa_aquecido")
	if au._quer("f7a2_hud_aquecido"):
		au._estado = "f7a2_hud_aquecido"
		_preparar("gym", "boxing", "")
		au.gs.convite = {"room_s": 400.0, "next_at": 640.0, "open": "", "open_since": 0.0, "last": "spar", "warm": true}
		await au._abrir()
		await au._esperar(0.3)
		au._exigir(au._cena.get_node("Hud")._aquecido.visible, "f7a2_hud_aquecido", "o ícone do AQUECIDO aparece no HUD")
		await au._ver("f7a2_hud_aquecido")


func _recortes() -> void:
	for c in [["f7a2_recorte_garagem", "garage"], ["f7a2_recorte_academia", "gym"]]:
		if not au._quer(c[0]):
			continue
		au._estado = c[0]
		_preparar(c[1], "boxing", "")
		await au._abrir()
		await au._esperar(0.3)
		var sala: Node = au._cena.get_node("Sala")
		var r: Dictionary = au.gs.recorte_gato_preto()
		au._exigir(not r.is_empty(), c[0], "o recorte deveria existir (campanha 2+ com garage_saved)")
		au._exigir(sala._recorte.visible, c[0], "o recorte é desenhado na parede")
		if sala._recorte.visible:
			var ponto: Vector2 = sala._recorte_rect.get_center()
			sala._hover_em(ponto)
			var inst = au._dica_inst()
			inst.ancora_fixa = ponto + Vector2(30, 60)
			await au._esperar(0.15)
			au._exigir(sala._recorte_zoom != null and sala._recorte_zoom.visible, c[0], "a dica de zoom do recorte aparece")
		await au._ver(c[0])
		sala._sair_hover()
		au._sem_dica()
