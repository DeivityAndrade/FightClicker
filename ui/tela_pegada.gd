class_name TelaPegada
extends TelaTreino
## Polimento 2f: tela da Pegada (Jiu-jitsu). Os dois no chão, de lado, tudo em escala 2 (fundo 320x180 ampliado x2 e folhas de PAR 176x100 x2, o
## lutador e o sparring sempre no mesmo quadro); o seu Osmar de joelhos, de juiz. À direita, na faixa lisa, a BARRA: uma corda vertical com a SUA faixa
## (o nó branco) e o ENCAIXE (a manga azul); ao lado dela a barra fina da posição e, à esquerda, os 3 degraus (GUARDA, PASSAGEM, MONTADA).
## Segurar o botão esquerdo (em qualquer lugar, fora do SAIR) sobe a faixa; soltar, ela cai. Quem decide é a lógica (`PegadaLogica`): aqui só se lê
## `estado()` / `pegar_eventos()`, se chama `segurar(bool)` e se mostra.
## Ordem de desenho: fundo, Osmar, parceiro, lutador (mesmo quadro), efeitos (números, onda); o HUD fica em 1x por cima e não treme.
## O ritmo das poses vem do manifest (fps, contact_frames, loop_count, hold_last): nenhuma duração é constante da tela. O contato (número, tremida,
## som) acontece no quadro de contato da folha. Fila de textos (lição P2d): subida ou raspada nova apaga o texto anterior; o letreiro some no fim do intervalo.

const ESCALA := 2.0
const ANCORA_TEXTO := Vector2(330, 126)  # centro dos avisos: na parede, acima das cabeças (a mais alta da dupla fica em y ~180)
const ANCORA_RASPOU := Vector2(250, 148)  # o rótulo da raspada: escala 2, logo acima da dupla (fundo do texto em y ~165, as cabeças começam em y ~180)
const TETO_TEXTO := 34.0
const CHAO_TEXTO := 172.0  # nenhum texto do mundo desce além disto
const CABECAS := Rect2(140, 176, 290, 70)  # para a conferência: a dupla (as cabeças) e o Osmar
const OSMAR := Rect2(-10, 150, 130, 150)
const DEGRAU_X := 474.0
const DEGRAU_L := 62.0
const DEGRAU_A := 20.0
const DEGRAU_Y := [150.0, 176.0, 202.0]  # de cima para baixo: MONTADA, PASSAGEM, GUARDA
const VOLTAS_TEMPO := 2  # quantas voltas do braço no ar se esperam antes do prêmio quando a partida acaba no relógio

var _osmar: AnimSprite
var _parc: AnimSprite
var _jog: AnimSprite
var _par_acao := ""
var _ocupado := ""  # "" | "subindo" | "raspando" | "final" | "tempo" | "getup": uma pose de um golpe está tocando
var _agenda: Array = []  # [{t, id, d}]
var _botao := false  # o botão esquerdo está apertado (a tela lembra: o intervalo solta o botão na lógica)
var _fase_ant := ""
var _espera_fim := 0.0  # o prêmio espera a pose do fim (tapinhas, braço no ar) acabar
var _tap_k := 0
var _corda: Corda
var _posbarra: PosBarra
var _rot_rodada: Label
var _bolinhas: Bolinhas
var _degraus: Array = []
var _dica_placa: Panel
var _dica_linhas: Array = []
var _dica_pronta := false
var _letreiro: Label
var _respira: Label
var _balao: BalaoConvite
var _vigia_t := 0.0  # a escapada espera a manga sair de dentro da faixa
var _encaixou_ant := false
var _ult: Dictionary = {}


func _chave_layout() -> String:
	return "pegada"


func _nome_fundo() -> String:
	return "pegada_bg"


func _titulo() -> String:
	return ""  # o canto de cima à esquerda é da RODADA; o nome do treino aparece no prêmio


func _dica_texto() -> String:
	return UiTema.txt("pegada_tip", "")


func _caixa_do_tempo() -> Array:
	return [296, 6, 48, 20]


# ---------------------------------------------------------------- mundo
func _ator(pes: Array, z: int) -> AnimSprite:
	var a := AnimSprite.new()
	a.position = Vector2(float(pes[0]), float(pes[1]))
	a.scale = Vector2(ESCALA, ESCALA)
	a.z_index = z
	_mundo.add_child(a)
	return a


func _montar_mundo() -> void:
	var L := layout()
	(_mundo.get_child(0) as Sprite2D).scale = Vector2(ESCALA, ESCALA)  # fundo 320x180 nativo: x2, o mesmo pixel dos personagens
	_osmar = _ator(L.get("osmar_feet", [72, 284]), 10)
	_parc = _ator(L.get("pair_feet", [248, 296]), 20)
	_jog = _ator(L.get("pair_feet", [248, 296]), 30)
	_osmar_idle()
	_par_loop("guard")


## Folha do lutador (com a luva e o visual do discípulo); "" = não existe.
func _folha_jogador(base: String) -> String:
	for nome in [UiTema.com_luva(base), base + GameState.sufixo_luva() + "_disc", base + "_disc", base]:
		if _existe(nome):
			return nome
	return ""


func _seq_todos(nome: String, voltas: int = 1) -> Array:
	var seq: Array = []
	for v in voltas:
		for i in int(UiTema.sprite(nome).get("frames", 1)):
			seq.append(i)
	return seq


func _nome_parc(acao: String) -> String:
	return str(layout().get("pairs", {}).get(acao, {}).get("partner", "spar_partner_jj_pegada_" + acao))


func _fps(acao: String) -> float:
	return float(UiTema.sprite(_nome_parc(acao)).get("fps", 6.0))


func _voltas(acao: String) -> int:
	return maxi(1, int(UiTema.sprite(_nome_parc(acao)).get("loop_count", 1)))


## Duração da pose (quadros / fps x voltas): vem do manifest.
func _duracao(acao: String) -> float:
	var n := float(int(UiTema.sprite(_nome_parc(acao)).get("frames", 1)))
	return n * float(_voltas(acao)) / maxf(_fps(acao), 0.1)


## Quando acontece o contato (s depois do início da pose, no 1º contato) e onde (ponto na tela).
func _contato(acao: String) -> Dictionary:
	var s := UiTema.sprite(_nome_parc(acao))
	var cf: Array = s.get("contact_frames", [0])
	var cp: Array = s.get("contact_point", [0, 0])
	var pes: Array = layout().get("pair_feet", [248, 296])
	return {"t": float(int(cf[0])) / maxf(_fps(acao), 0.1), "ponto": Vector2(float(pes[0]) + float(cp[0]) * ESCALA, float(pes[1]) + float(cp[1]) * ESCALA)}


## Toca o par (parceiro e lutador, o mesmo quadro ao mesmo tempo).
func _tocar_par(acao: String, seq: Array, em_loop: bool, ao_fim: Callable = Callable()) -> void:
	_par_acao = acao
	var fps := _fps(acao)
	var np := _nome_parc(acao)
	if _existe(np):
		_parc.definir(np)
		_parc.tocar(seq, fps, em_loop)
	var nj := _folha_jogador(str(layout().get("pairs", {}).get(acao, {}).get("fighter", "fight_player_pegada_" + acao)))
	if nj != "":
		_jog.definir(nj)
		_jog.tocar(seq, fps, em_loop, ao_fim)
		UiTema.aplicar_visual_disc(_jog)
	elif ao_fim.is_valid():
		ao_fim.call()


func _par_loop(acao: String) -> void:
	_tocar_par(acao, _seq_todos(_nome_parc(acao)), true)


func _par_uma_vez(acao: String, ao_fim: Callable = Callable(), voltas: int = 1) -> void:
	_tocar_par(acao, _seq_todos(_nome_parc(acao), voltas), false, ao_fim)


func _par_parar(quadro_jog: int, quadro_parc: int) -> void:
	_jog.parar(quadro_jog)
	_parc.parar(quadro_parc)


# ---- Osmar
func _osmar_idle() -> void:
	var nome := str(layout().get("osmar_actions", {}).get("idle", "pegada_osmar_idle"))
	if _existe(nome):
		_tocar_loop(_osmar, nome, 2.0)


func _osmar_isso() -> void:
	var nome := str(layout().get("osmar_actions", {}).get("isso", "pegada_osmar_isso"))
	if not _existe(nome):
		return
	_osmar.definir(nome)
	_osmar.tocar(_seq_todos(nome), float(UiTema.sprite(nome).get("fps", 8.0)), false)  # fica no último quadro até a rodada seguinte


# ---------------------------------------------------------------- HUD
func _montar_hud() -> void:
	_centro.position.y = 55.0  # PREPARAR / VAI! na parede lisa; a frase vem numa placa logo abaixo
	_montar_dica()
	_montar_rodada()
	_montar_barra()
	_montar_degraus()
	_letreiro = UiTema.rotulo_centrado(_hud, Rect2(0, 56, TELA.x, 28), UiTema.txt("pegada_finish", "FINALIZOU!"), UiTema.Y2, 3, true, "center_h")
	_letreiro.visible = false
	_respira = UiTema.rotulo_centrado(_hud, Rect2(0, 90, TELA.x, 20), UiTema.txt("pegada_break", "RESPIRA"), UiTema.Y2, 2, true, "center_h")
	_respira.visible = false


## A frase (2 linhas curtas) numa placa no centro, em escala 1, abaixo do PREPARAR e acima das cabeças e do Osmar.
func _montar_dica() -> void:
	var linhas := _dica.text.split("\n")
	_dica.queue_free()
	var maior := 0.0
	for l in linhas:
		maior = maxf(maior, UiTema.largura_visivel(l))
	var larg := maior + 16.0
	if int(larg) % 2 != 0:
		larg += 1.0
	var alt := 11.0 * float(linhas.size()) + 6.0
	var caixa := Rect2(roundf((TELA.x - larg) / 2.0), 90.0, larg, alt)
	_dica_placa = UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	UiTema.alinhar(_dica_placa, "center_h")
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	var topo := area.position.y + roundf((area.size.y - 11.0 * float(linhas.size())) / 2.0)
	for i in linhas.size():
		_dica_linhas.append(UiTema.rotulo_centrado(_dica_placa, Rect2(area.position.x, topo + 11.0 * float(i), area.size.x, 11.0), str(linhas[i]), UiTema.INK, 1, false, "center_h"))
	_dica = _dica_linhas[0]


## Em cima à esquerda: "RODADA 1/3" e as 3 bolinhas (sua, dele, a atual, a vir).
func _montar_rodada() -> void:
	var c1 := Rect2(8, 6, 80, 20)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(c1.position, c1.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", c1.size + Vector2(0, 2))
	_rot_rodada = UiTema.rotulo_centrado(cartao, area, "", UiTema.INK, 1, false, "center_h")
	var c2 := Rect2(92, 6, 45, 20)
	var cartao2 := UiTema.painel(_hud, "c_cartao", Rect2(c2.position, c2.size + Vector2(0, 2)))
	var area2 := UiTema.area_nove("c_cartao", c2.size + Vector2(0, 2))
	_bolinhas = Bolinhas.new()
	_bolinhas.size = Vector2(29, 7)
	_bolinhas.position = Vector2(roundf((c2.size.x - 29.0) / 2.0), UiTema.y_imagem(area2, 7.0))
	_bolinhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_bolinhas, "center_h")
	cartao2.add_child(_bolinhas)


func _montar_barra() -> void:
	var b: Dictionary = layout().get("bar", {})
	var pb := retangulo(b.get("position_bar", [580, 64, 6, 240]))
	_corda = Corda.new()
	_corda.position = Corda.ORIGEM
	_corda.size = Corda.TAMANHO
	_corda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_corda)
	_posbarra = PosBarra.new()
	_posbarra.position = pb.position
	_posbarra.size = pb.size
	_posbarra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_posbarra)


## Os 3 degraus ao lado esquerdo da corda: o atual aceso (dourado), os outros apagados mas legíveis.
func _montar_degraus() -> void:
	for i in 3:
		var pos := 2 - i  # de cima para baixo: montada (2), passagem (1), guarda (0)
		var caixa := Rect2(DEGRAU_X, float(DEGRAU_Y[i]), DEGRAU_L, DEGRAU_A)
		var cartao := UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
		var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
		UiTema.rotulo_centrado(cartao, area, UiTema.txt("pegada_pos_%d" % pos, ""), UiTema.INK, 1, false, "center_h")
		_degraus.append({"pos": pos, "cartao": cartao})


# ---------------------------------------------------------------- quadro a quadro
func _atualizar(e: Dictionary, delta: float) -> void:
	if e.is_empty():
		return
	_ult = e
	var fase := str(e.fase)
	var rod := UiTema.txt("pegada_round", "RODADA {n}/{t}", {"n": int(e.rodada), "t": int(e.rodadas)})
	if _rot_rodada.text != rod:
		_rot_rodada.text = rod
	_bolinhas.definir(e.resultado_rod, int(e.rodada), int(e.rodadas), fase == "fim")
	_corda.ler(float(e.faixa.y), float(e.faixa.h), float(e.encaixe), bool(e.encaixou))
	_posbarra.ler(float(e.barra), bool(e.encaixou), str(e.momento) != "luta")
	for d in _degraus:
		var aceso: bool = int(d.pos) == int(e.posicao)
		(d.cartao as Panel).modulate = Color(1.0, 0.88, 0.6) if aceso else Color(0.62, 0.62, 0.66)
	# O botão continua apertado depois do intervalo (ou da contagem): a lógica soltou, a tela aperta de novo.
	if _botao and fase == "jogando" and not bool(e.segurando) and janela == null:
		jogo.segurar(true)
	# Frase: na contagem; na 1ª partida da vida também na aula, até a 1ª subida.
	if int(e.subidas) > 0 or int(e.raspadas) > 0 or fase == "intervalo" or fase == "fim":
		_dica_pronta = true
	var ver_dica := fase == "contagem" or (bool(e.primeira_vez) and bool(e.aula) and not _dica_pronta)
	_dica_placa.visible = ver_dica
	_respira.visible = fase == "intervalo"
	if fase != _fase_ant:
		if _fase_ant == "intervalo" and fase == "jogando":
			_ao_rodada_nova()
		_fase_ant = fase
	if bool(e.encaixou) and not _encaixou_ant:
		sfx.foco()
	_encaixou_ant = bool(e.encaixou)
	if _ocupado in ["subindo", "raspando"] and str(e.momento) == "luta" and fase == "jogando":
		_ocupado = ""
	_segurar_pose(e)
	if _vigia_t > 0.0:
		_vigia_t -= delta
		if not bool(e.dentro):
			_vigia_t = 0.0
			_limpar_textos()
			_flutuar(UiTema.txt("pegada_escape", "ESCAPOU!"), UiTema.Y1, ANCORA_TEXTO + Vector2(0, 14), 1, 8.0, 0.8)
	if _espera_fim > 0.0:
		_espera_fim = maxf(_espera_fim - delta, 0.0)
	_rodar_agenda(delta)
	UiTema.aplicar_visual_disc(_jog)


## O par fica na posição de baixo enquanto nada acontece (guarda, cem quilos, montada).
func _segurar_pose(e: Dictionary) -> void:
	if _ocupado != "" or str(e.fase) in ["intervalo", "fim"] or str(e.momento) != "luta":
		return
	var acao: String = ["guard", "side", "mounted"][clampi(int(e.posicao), 0, 2)]
	if _par_acao != acao:
		_par_loop(acao)


## A rodada seguinte começou: some o letreiro e o balão; quem finalizou levanta (getup), quem perdeu no relógio volta à guarda num corte.
func _ao_rodada_nova() -> void:
	_letreiro.visible = false
	_apagar_balao()
	_osmar_idle()
	if _ocupado == "final":
		_ocupado = "getup"
		_par_uma_vez("getup", func() -> void: _ocupado = "")
	elif _ocupado == "tempo":
		_ocupado = ""


# ---------------------------------------------------------------- agenda
func _agendar(t: float, id: String, dados: Dictionary = {}) -> void:
	_agenda.append({"t": t, "id": id, "d": dados})


func _rodar_agenda(delta: float) -> void:
	if _agenda.is_empty():
		return
	var pronto: Array = []
	var resto: Array = []
	for it in _agenda:
		it.t = float(it.t) - delta
		if float(it.t) <= 0.0:
			pronto.append(it)
		else:
			resto.append(it)
	_agenda = resto
	for it in pronto:
		_disparar(str(it.id), it.d)


## Faz já tudo o que ainda estava marcado (um evento novo ou o fim cortaram a pose).
func _descarregar_agenda() -> void:
	var resto := _agenda.duplicate()
	_agenda.clear()
	for it in resto:
		_disparar(str(it.id), it.d)


func _disparar(id: String, d: Dictionary) -> void:
	match id:
		"contato_subiu":
			_contato_subiu(d)
		"contato_raspou":
			_contato_raspou(d)
		"contato_final":
			_contato_final(d)
		"contato_tap":
			_contato_tap(d)


# ---------------------------------------------------------------- entradas
## Apertou o botão esquerdo em qualquer lugar (fora do SAIR): segura a faixa. Só a lógica sabe se vale (fora de "jogando" é ignorado).
func _ao_clique_mundo(_p: Vector2) -> void:
	if jogo == null or janela != null:
		return
	_botao = true
	jogo.segurar(true)


func _ao_soltar() -> void:
	_botao = false
	if jogo != null:
		jogo.segurar(false)


func _sair() -> void:
	_espera_fim = 0.0
	_agenda.clear()
	super._sair()


## O prêmio espera a pose do fim (os 3 tapinhas, o braço no ar) acabar; o SAIR não espera.
func _concluir() -> void:
	if janela != null or jogo == null:
		return
	if _espera_fim > 0.0:
		return
	_descarregar_agenda()
	_letreiro.visible = false
	_respira.visible = false
	_apagar_balao()
	_dica_placa.visible = false
	super._concluir()


# ---------------------------------------------------------------- eventos (juice)
func _evento(ev: String, _e: Dictionary) -> void:
	var e: Dictionary = jogo.estado()  # sempre o estado de agora
	match ev:
		"subiu":
			_ao_subiu(e)
		"raspou":
			_ao_raspou(e)
		"finalizou":
			_ao_finalizou(e)
		"tempo":
			_ao_tempo(e)
		"escapada":
			_vigia_t = 1.5 if bool(_ult.get("dentro", false)) else 0.0  # só vale se a manga estava dentro da faixa quando disparou


func _ao_subiu(e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	_ocupado = "subindo"
	var acao := "pass" if int(e.posicao) == 1 else "mount"
	_par_uma_vez(acao)
	var c := _contato(acao)
	_agendar(float(c.t), "contato_subiu", {"pos": int(e.posicao), "ponto": c.ponto})


func _contato_subiu(d: Dictionary) -> void:
	_limpar_textos()
	var texto := UiTema.txt("pegada_passed" if int(d.pos) == 1 else "pegada_mounted", "")
	_flutuar(texto, UiTema.Y2, ANCORA_TEXTO, 2, 10.0, 0.9)
	_flutuar("+1", UiTema.Y1, ANCORA_TEXTO + Vector2(0, 24), 1, 8.0, 0.8)
	_tremer(2, 0.14)
	_piscar(UiTema.WHITE, 0.06, 0.1)
	_onda(d.ponto, UiTema.WHITE, 28.0)
	sfx.golpe_luta(false)


func _ao_raspou(e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	_ocupado = "raspando"
	_par_uma_vez("swept")  # quadro 0 e depois segura o 1 (a pausa da lógica = hold_last do manifest)
	var c := _contato("swept")
	_agendar(float(c.t), "contato_raspou", {"i": int(e.raspadas) - 1, "ponto": c.ponto})


func _contato_raspou(d: Dictionary) -> void:
	_limpar_textos()
	var l: Array = GameState.lista_ui("pegada_swept")
	var texto := str(l[int(d.i) % l.size()]) if not l.is_empty() else UiTema.txt("pegada_swept", "RASPOU!")
	_flutuar(texto, UiTema.WHITE, ANCORA_RASPOU, 2, 6.0, 0.9)
	_tremer(1, 0.1)
	_onda(d.ponto, UiTema.G3, 20.0)
	sfx.queda()


func _ao_finalizou(_e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	_ocupado = "final"
	_tap_k = 0
	_letreiro.text = UiTema.txt("pegada_finish", "FINALIZOU!")
	_par_uma_vez("finish", _tocar_tap)
	var c := _contato("finish")
	_agendar(float(c.t), "contato_final", {"ponto": c.ponto})
	_espera_fim = _duracao("finish") + _duracao("tap")


func _contato_final(d: Dictionary) -> void:
	_letreiro.text = UiTema.txt("pegada_finish", "FINALIZOU!")
	_letreiro.visible = true
	_tremer(4, 0.26)
	_piscar(UiTema.Y1, 0.28, 0.25)
	_onda(d.ponto, UiTema.Y1, 44.0)
	sfx.golpe_luta(true)
	sfx.selo()
	sfx.publico()
	_osmar_isso()
	_falar(UiTema.txt("pegada_osmar_finish", "isso! bateu."))


## Os 3 tapinhas no tatame: o 1º contato no quadro marcado do manifest em cada volta; o 3º é o da finalização.
func _tocar_tap() -> void:
	_par_uma_vez("tap", Callable(), _voltas("tap"))
	_par_acao = "tap"
	var c := _contato("tap")
	var volta := float(UiTema.sprite(_nome_parc("tap")).get("frames", 3)) / maxf(_fps("tap"), 0.1)
	for k in _voltas("tap"):
		_agendar(float(c.t) + volta * float(k), "contato_tap", {"k": k, "ponto": c.ponto})


func _contato_tap(d: Dictionary) -> void:
	_tap_k = int(d.k) + 1
	_tremer(1, 0.08)
	_onda(d.ponto, UiTema.G3, 14.0)
	sfx.tap_glove()


func _ao_tempo(_e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	_ocupado = "tempo"
	_par_loop("time")
	_letreiro.text = UiTema.txt("pegada_time", "TEMPO!")
	_letreiro.visible = true
	sfx.sino_fim()
	_espera_fim = _duracao("time") * float(VOLTAS_TEMPO)


# ---------------------------------------------------------------- textos, balão e efeitos
## Apaga os textos que ainda sobem do golpe anterior (os flutuantes ficam em z 900 no mundo).
func _limpar_textos() -> void:
	for n in _mundo.get_children():
		if n is Label and n.z_index == 900:
			n.queue_free()


func _apagar_balao() -> void:
	if _balao != null:
		_balao.queue_free()
		_balao = null


## Balão do Osmar preso à cabeça dele (a âncora de cabeça da folha "isso", em escala 2).
func _falar(texto: String) -> void:
	if texto == "":
		return
	_apagar_balao()
	var nome := str(layout().get("osmar_actions", {}).get("isso", "pegada_osmar_isso"))
	var ha: Array = UiTema.sprite(nome).get("head_anchor", [0.0, -70.0])
	var pf: Array = layout().get("osmar_feet", [72, 284])
	var cabeca := Vector2(float(pf[0]) + float(ha[0]) * ESCALA, float(pf[1]) + float(ha[1]) * ESCALA)
	_balao = BalaoConvite.new()
	add_child(_balao)
	if not _balao.mostrar("coach", texto, cabeca, [], false):
		_balao.queue_free()
		_balao = null
		return
	_balao.z_index = 600


## Anel que abre e some no ponto do contato.
func _onda(c: Vector2, cor: Color, raio_final: float) -> void:
	var o := Onda.new()
	o.position = c
	o.cor = cor
	o.z_index = 45
	_mundo.add_child(o)
	var tw := o.create_tween().set_parallel(true)
	tw.tween_property(o, "raio", raio_final, 0.22).from(6.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(o, "modulate:a", 0.0, 0.22)
	tw.chain().tween_callback(o.queue_free)


# ---------------------------------------------------------------- peças desenhadas
## A corda vertical (a faixa preta pendurada), a SUA faixa (o nó branco, 9-slice vertical) e o ENCAIXE (a manga azul). Tudo em escala 2, posições
## pares (pixel nítido). 0 = pé (y 300), 1 = topo (y 68). O nó ganha a borda clara e a manga brilha quando "encaixou" (a posição está enchendo).
class Corda extends Control:
	const ORIGEM := Vector2(536, 56)
	const TAMANHO := Vector2(40, 256)
	const TRILHA := Rect2(544, 64, 24, 240)
	const PE := 300.0
	const COMPR := 232.0
	const CENTRO_X := 556.0
	var faixa_y := 0.0
	var faixa_h := 0.31
	var encaixe := 0.5
	var firme := false
	var _trilha: Texture2D
	var _no: Texture2D
	var _manga: Texture2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_trilha = UiTema.textura("pegada_bar_track")
		_no = UiTema.textura("pegada_bar_band")
		_manga = UiTema.textura("pegada_bar_sleeve")

	func ler(y_: float, h_: float, m_: float, f_: bool) -> void:
		if y_ != faixa_y or h_ != faixa_h or m_ != encaixe or f_ != firme:
			faixa_y = y_
			faixa_h = h_
			encaixe = m_
			firme = f_
			queue_redraw()

	static func par(v: float) -> float:
		return roundf(v / 2.0) * 2.0

	func _draw() -> void:
		draw_texture_rect(_trilha, Rect2(TRILHA.position - ORIGEM, TRILHA.size), false)
		var base := par(PE - faixa_y * COMPR)
		var topo := par(PE - (faixa_y + faixa_h) * COMPR)
		var alt := maxf(base - topo, 30.0)
		var q := 16.0 if firme else 0.0
		var lx := CENTRO_X - 16.0 - ORIGEM.x
		var ty := topo - ORIGEM.y
		draw_texture_rect_region(_no, Rect2(lx, ty, 32, 14), Rect2(q, 0, 16, 7))
		draw_texture_rect_region(_no, Rect2(lx, ty + 14.0, 32, alt - 28.0), Rect2(q, 7, 16, 26))
		draw_texture_rect_region(_no, Rect2(lx, ty + alt - 14.0, 32, 14), Rect2(q, 33, 16, 7))
		var cy := par(PE - encaixe * COMPR)
		draw_texture_rect_region(_manga, Rect2(CENTRO_X - 14.0 - ORIGEM.x, cy - 10.0 - ORIGEM.y, 28, 24), Rect2(14.0 if firme else 0.0, 0, 14, 12))


## A barra fina da posição: enche de baixo para cima; dourada enquanto "encaixou", verde normal, vermelha quando está quase vazia.
class PosBarra extends Control:
	var cheia := 0.4
	var firme := false
	var pausa := false

	func ler(c: float, f: bool, p: bool) -> void:
		if c != cheia or f != firme or p != pausa:
			cheia = c
			firme = f
			pausa = p
			queue_redraw()

	func _draw() -> void:
		var alt := size.y
		draw_rect(Rect2(0, 0, size.x, alt), UiTema.INK)
		draw_rect(Rect2(1, 1, size.x - 2.0, alt - 2.0), UiTema.G0)
		var h := roundf(clampf(cheia, 0.0, 1.0) * (alt - 2.0))
		var cor := UiTema.GR2
		if firme:
			cor = UiTema.Y1
		elif cheia < 0.25:
			cor = UiTema.R2
		if pausa:
			cor = cor.lerp(UiTema.INK, 0.45)
		draw_rect(Rect2(1, alt - 1.0 - h, size.x - 2.0, h), cor)


## As 3 bolinhas da RODADA: sua (dourada), dele (vermelha), a atual (clara) e a que vem (apagada).
class Bolinhas extends Control:
	var resultado: Array = []
	var rodada := 1
	var total := 3
	var fim := false

	func definir(r: Array, rod: int, n: int, f: bool) -> void:
		if r != resultado or rod != rodada or n != total or f != fim:
			resultado = r.duplicate()
			rodada = rod
			total = n
			fim = f
			queue_redraw()

	func _draw() -> void:
		for i in total:
			var x := 11.0 * float(i)
			var cor := UiTema.G1
			var dono := str(resultado[i]) if i < resultado.size() else ""
			if dono == "sua":
				cor = UiTema.Y1
			elif dono == "dele":
				cor = UiTema.R2
			elif i + 1 == rodada and not fim:
				cor = UiTema.WHITE
			draw_rect(Rect2(x, 0, 7, 7), UiTema.INK)
			draw_rect(Rect2(x + 1.0, 1, 5, 5), cor)


class Onda extends Node2D:
	var raio := 6.0
	var cor := Color.WHITE

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, Color(UiTema.INK, 0.6), 4.0)
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, cor, 2.0)
