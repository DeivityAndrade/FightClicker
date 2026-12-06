class_name TelaMedida
extends TelaTreino
## Polimento 2e: tela do Na Medida (Boxe). Os dois de lado, como na luta (lutador à esquerda, o sparring do Choque à direita), tudo em escala 2
## (fundo pintado em 320x180 ampliado x2 e folhas 112x104 x2); o seu Osmar fora das cordas, ao fundo. Embaixo, na faixa escura, a BARRA: um
## ponteiro vai e volta e a brecha na guarda é o trecho verde (amarelo em volta, o resto vermelho). Qualquer clique (fora do SAIR) chama `bater()`:
## quem decide verde, amarelo, vermelho ou finta é a lógica (`MedidaLogica`). Aqui só se lê `estado()` / `pegar_eventos()` e se mostra.
## Ordem de desenho: fundo, Osmar, cordas, parceiro, lutador, efeitos (sopro, números); o HUD fica em 1x por cima e não treme.
## Fila de textos (lição da P2d): golpe novo apaga os textos flutuantes do anterior; o letreiro e os balões do DIRETO somem quando a brecha seguinte sai.
## O golpe sai na hora e o contato (números, tremida, som, reação do parceiro) acontece no quadro de impacto da folha do golpe.

const ESCALA := 2.0
const BARRA := Rect2(128, 292, 384, 40)  # controle da barra: a barra de 20 px fica em y 304 (local 12), a luva do ponteiro sobe até y 292
const ANCORA_TEXTO := Vector2(412, 90)  # centro dos textos do golpe: ao lado da cabeça do parceiro, nunca sobre o rosto
const TAP_FRAME := 3  # quadro do tapinha no spar_partner_box_block_tap (o manifest traz hit_frame 0; a nota da arte diz 3)
const COR_MENOS := Color("c08078")  # o "-1": cinza-avermelhado, nunca verde, nunca grande
const ROSTO_LUTADOR := Rect2(244, 112, 60, 60)  # para a conferência: nenhum texto do mundo cobre estes rostos
const ROSTO_PARCEIRO := Rect2(332, 112, 56, 60)

var _osmar: AnimSprite
var _parc: AnimSprite
var _jog: AnimSprite
var _acao_parc := false  # o parceiro está numa reação (acerto, guarda, bloqueio, risada, queda) e não segue a brecha
var _jog_puff := false
var _ult: Dictionary = {}
var _agenda: Array = []  # [{t, id, ug}]: contatos e quadros marcados no tempo
var _pend_contato := false
var _barra: Barra
var _rot_troca: Label
var _bolinhas: Bolinhas
var _contador: Control
var _cont_caixa := Rect2()
var _cont_icone: TextureRect
var _cont_rotulo: Label
var _cont_texto := ""
var _ultimo_pontos := -1
var _luvas: Array = []
var _selo: Label
var _selo_cartao: Panel
var _selo_texto := ""
var _letreiro: Label
var _respira: Label
var _dica_placa: Panel
var _dica2: Label
var _dica_pronta := false
var _balao: BalaoConvite
var _balao_t := 0.0
var _marcas_v := 0
var _t_luva := 0.0


func _chave_layout() -> String:
	return "medida"


func _nome_fundo() -> String:
	return "medida_bg"


func _titulo() -> String:
	return ""  # o canto de cima à esquerda é da TROCA; o nome do treino aparece no prêmio


func _dica_texto() -> String:
	return UiTema.txt("medida_tip", "")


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
	(_mundo.get_child(0) as Sprite2D).scale = Vector2(ESCALA, ESCALA)  # o fundo é 320x180 nativo: x2, o mesmo pixel dos personagens
	_osmar = _ator(L.get("osmar_feet", [480, 208]), 10)
	if _existe(str(L.get("ropes", "medida_ropes"))):
		var cordas := Sprite2D.new()
		cordas.centered = false
		cordas.texture = UiTema.textura(str(L.get("ropes", "medida_ropes")))
		cordas.scale = Vector2(ESCALA, ESCALA)
		cordas.z_index = 15  # as cordas passam na frente do Osmar: ele fica "fora das cordas"
		_mundo.add_child(cordas)
	_parc = _ator(L.get("partner_feet", [368, 280]), 20)
	_jog = _ator(L.get("fighter_feet", [268, 280]), 30)
	_osmar_idle()
	_jog_guarda()
	_parc_pose(_ult_ou_vazio())


func _ult_ou_vazio() -> Dictionary:
	return jogo.estado() if jogo != null else {}


## Folha do discípulo (com a luva e o visual dele); sem a folha "_disc" (John), a mesma sem o visual. "" = não existe.
func _folha_jogador(base: String) -> String:
	for nome in [UiTema.com_luva(base), base + GameState.sufixo_luva() + "_disc", base + "_disc", base]:
		if _existe(nome):
			return nome
	return ""


func _seq_todos(nome: String) -> Array:
	var seq: Array = []
	for i in int(UiTema.sprite(nome).get("frames", 1)):
		seq.append(i)
	return seq


func _acao_nome(tabela: String, chave: String, padrao: String) -> String:
	return str(layout().get(tabela, {}).get(chave, padrao))


func _fps(nome: String, padrao: float) -> float:
	return float(UiTema.sprite(nome).get("fps", padrao))


func _hit_t(nome: String) -> float:
	var s := UiTema.sprite(nome)
	return float(int(s.get("hit_frame", 0))) / maxf(float(s.get("fps", 16.0)), 0.1)


# ---- lutador
func _jog_guarda() -> void:
	_jog_puff = false
	var nome := _folha_jogador(str(layout().get("fighter_idle", "fight_player_idle")))
	if nome != "":
		_tocar_loop(_jog, nome, 5.0)
		UiTema.aplicar_visual_disc(_jog)


## Toca a folha de golpe do lutador e volta à guarda no fim; devolve o tempo até o contato (-1 = sem folha).
func _jog_golpe(strike: String) -> float:
	var nome := _folha_jogador("fight_player_" + strike)
	if nome == "":
		return -1.0
	_jog_puff = false
	_jog.definir(nome)
	_jog.tocar(_seq_todos(nome), _fps(nome, 16.0), false, _jog_guarda)
	UiTema.aplicar_visual_disc(_jog)
	return _hit_t(nome)


# ---- parceiro
## Folha do parceiro por ação ("idle", "hit_body", "knockdown"...).
func _parc_folha(acao: String) -> String:
	return _acao_nome("partner_actions", acao, "spar_partner_box_" + acao)


func _parc_idle_ou_abrir(e: Dictionary) -> void:
	var fase := str(e.get("fase", "contagem"))
	var abre := fase != "fim" and str(e.get("momento", "brecha")) == "brecha" and not bool(e.get("piscando", false))
	if not abre:
		_tocar_loop(_parc, _parc_folha("idle"), 6.0)
		return
	var nome := _parc_folha("open_body" if float(e.brecha.c) < 0.5 else "open_head")
	if _parc.nome_sprite == nome:
		return  # já aberta (ou abrindo): segura o quadro 1
	_parc.definir(nome)
	_parc.tocar([0, 1], _fps(nome, 12.0), false)


## O parceiro segue a brecha: abre a guarda no corpo (c < 0,5) ou no rosto (c >= 0,5); sem brecha, fica na guarda.
func _parc_pose(e: Dictionary) -> void:
	if e.is_empty():
		_tocar_loop(_parc, _parc_folha("idle"), 6.0)
		return
	_parc_idle_ou_abrir(e)


func _parc_reagir(acao: String, ao_fim: Callable = Callable()) -> void:
	var nome := _parc_folha(acao)
	if not _existe(nome):
		_acao_parc = false
		return
	_acao_parc = true
	_parc.definir(nome)
	_parc.tocar(_seq_todos(nome), _fps(nome, 12.0), false, func() -> void:
		if ao_fim.is_valid():
			ao_fim.call()
		else:
			_acao_parc = false)


## DIRETO: os joelhos cedem, senta na lona (quadros 0-2) e fica tonto, olhos girando (quadros 3-6 em loop) até levantar.
func _parc_cair() -> void:
	var nome := _parc_folha("knockdown")
	if not _existe(nome):
		_acao_parc = false
		return
	_acao_parc = true
	var fps := _fps(nome, 10.0)
	_parc.definir(nome)
	_parc.tocar([0, 1, 2], fps, false, func() -> void: _parc.tocar([3, 4, 5, 6], fps, true))


# ---- Osmar
func _osmar_idle() -> void:
	var nome := _acao_nome("osmar_actions", "idle", "medida_osmar_idle")
	if _existe(nome):
		_tocar_loop(_osmar, nome, 4.0)


func _osmar_conta(quadro: int) -> void:
	var nome := _acao_nome("osmar_actions", "count", "medida_osmar_count")
	if not _existe(nome):
		return
	_osmar.definir(nome)
	_osmar.parar(quadro)


# ---------------------------------------------------------------- HUD
func _montar_hud() -> void:
	_centro.position.y = 55.0  # PREPARAR / VAI! na parede lisa, logo abaixo da lâmpada; a frase vem numa placa embaixo dele
	_montar_dica()
	_montar_troca()
	_montar_contador()
	_montar_barra()
	_montar_luvas()
	_montar_selo()
	_letreiro = UiTema.rotulo_centrado(_hud, Rect2(0, 56, TELA.x, 28), UiTema.txt("medida_direto", "DIRETO!"), UiTema.Y2, 3, true, "center_h")
	_letreiro.visible = false
	_respira = UiTema.rotulo_centrado(_hud, Rect2(0, 52, TELA.x, 28), UiTema.txt("medida_break", "RESPIRA"), UiTema.Y2, 2, true, "center_h")
	_respira.visible = false


## A frase fica no centro, numa placa igual às do HUD, em escala 2 e em duas linhas (cabe na parede lisa e fica longe do Osmar).
func _montar_dica() -> void:
	var texto := _dica.text
	_dica.queue_free()
	var partes := _partir_em_duas(texto)
	var larg := 0.0
	for s in partes:
		larg = maxf(larg, UiTema.largura_visivel(s) * 2.0)
	larg += 12.0
	if int(larg) % 2 != 0:
		larg += 1.0
	var alt := 42.0
	var caixa := Rect2(roundf((TELA.x - larg) / 2.0), 76.0, larg, alt)
	_dica_placa = UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	UiTema.alinhar(_dica_placa, "center_h")
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	var y0 := roundf(area.position.y + (area.size.y - 32.0) / 2.0)  # duas linhas de 14 px com 4 de espaço
	_dica = UiTema.rotulo_centrado(_dica_placa, Rect2(area.position.x, y0, area.size.x, 14.0), partes[0], UiTema.INK, 2, false, "center_h")
	_dica2 = UiTema.rotulo_centrado(_dica_placa, Rect2(area.position.x, y0 + 18.0, area.size.x, 14.0), partes[1], UiTema.INK, 2, false, "center_h")


## Parte a frase no espaço mais perto do meio (o Roteirista escreve uma frase só; a quebra é da tela).
static func _partir_em_duas(texto: String) -> Array:
	var meio := texto.length() / 2
	var melhor := -1
	for i in texto.length():
		if texto[i] == " " and (melhor < 0 or absi(i - meio) < absi(melhor - meio)):
			melhor = i
	if melhor < 0:
		return [texto, ""]
	return [texto.substr(0, melhor), texto.substr(melhor + 1)]


## Em cima à esquerda: "TROCA 1/3" e as 3 bolinhas (feita, atual, a vir).
func _montar_troca() -> void:
	var c1 := Rect2(8, 6, 80, 20)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(c1.position, c1.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", c1.size + Vector2(0, 2))
	_rot_troca = UiTema.rotulo_centrado(cartao, area, "", UiTema.INK, 1, false, "center_h")
	var c2 := Rect2(92, 6, 45, 20)
	var cartao2 := UiTema.painel(_hud, "c_cartao", Rect2(c2.position, c2.size + Vector2(0, 2)))
	var area2 := UiTema.area_nove("c_cartao", c2.size + Vector2(0, 2))
	_bolinhas = Bolinhas.new()
	_bolinhas.size = Vector2(29, 7)
	_bolinhas.position = Vector2(roundf((c2.size.x - 29.0) / 2.0), UiTema.y_imagem(area2, 7.0))
	_bolinhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_bolinhas, "center_h")
	cartao2.add_child(_bolinhas)


## Em cima à direita: o ícone e "N DE 58".
func _montar_contador() -> void:
	_cont_caixa = Rect2(520, 6, 112, 20)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(_cont_caixa.position, _cont_caixa.size + Vector2(0, 2)))
	_contador = Control.new()
	_contador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_contador, "center_h")
	cartao.add_child(_contador)  # filho do cartão: o grupo se centraliza no cartão, não na tela
	_cont_icone = UiTema.textura_rect(_contador, "icon_medida_16", 0, 0)
	_cont_rotulo = UiTema.rotulo(_contador, "", UiTema.INK, 20, 0)
	_reposicionar_contador("0")


## O grupo (ícone + texto) cresce com o número: largura par, centro igual ao do cartão, recalculado a cada texto novo.
func _reposicionar_contador(texto: String) -> void:
	var gw := 20.0 + UiTema.largura_visivel(texto)
	if int(gw) % 2 != 0:
		gw += 1.0
	var area := UiTema.area_nove("c_cartao", _cont_caixa.size + Vector2(0, 2))
	_contador.size = Vector2(gw, 16)
	_contador.position = Vector2(roundf(_cont_caixa.size.x / 2.0 - gw / 2.0), area.position.y + roundf((area.size.y - 16.0) / 2.0))
	_cont_icone.position = Vector2.ZERO
	_cont_rotulo.position = Vector2(20, UiTema.y_texto(Rect2(0, 0, gw, 16)))


func _montar_barra() -> void:
	_barra = Barra.new()
	_barra.position = BARRA.position
	_barra.size = BARRA.size
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTema.alinhar(_barra, "center_h")
	_hud.add_child(_barra)


## As 3 luvinhas do DIRETO, ao lado esquerdo da barra.
func _montar_luvas() -> void:
	var caixa := Rect2(8, 302, 112, 24)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	var total := 3.0 * 14.0 + 2.0 * 8.0
	var faixa := Control.new()
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.size = Vector2(total, 12)
	faixa.position = Vector2(roundf((caixa.size.x - total) / 2.0), UiTema.y_imagem(area, 12.0))
	UiTema.alinhar(faixa, "center_h")
	cartao.add_child(faixa)
	for i in 3:
		var m := MarcaLuva.new()
		m.size = Vector2(14, 12)
		m.position = Vector2(22.0 * float(i), 0)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		faixa.add_child(m)
		_luvas.append(m)


## O selo "DIRETO CARREGADO", ao lado direito da barra: apagado até as 3 luvinhas acenderem.
func _montar_selo() -> void:
	var caixa := Rect2(520, 302, 112, 24)
	var cartao := UiTema.painel(_hud, "c_cartao", Rect2(caixa.position, caixa.size + Vector2(0, 2)))
	var area := UiTema.area_nove("c_cartao", caixa.size + Vector2(0, 2))
	_selo_cartao = cartao
	_selo = UiTema.rotulo_centrado(cartao, area, UiTema.txt("medida_charged", "DIRETO CARREGADO"), UiTema.G1, 1, false, "center_h")


# ---------------------------------------------------------------- quadro a quadro
func _atualizar(e: Dictionary, delta: float) -> void:
	if e.is_empty():
		return
	_ult = e
	var fase := str(e.fase)
	# HUD: troca, bolinhas, pontos.
	var troca := UiTema.txt("medida_round", "TROCA {n}/{t}", {"n": int(e.troca), "t": int(e.trocas)})
	if _rot_troca.text != troca:
		_rot_troca.text = troca
	_bolinhas.definir(int(e.troca), int(e.trocas), fase == "fim")
	var pontos := int(e.pontos)
	var texto := UiTema.txt("medida_count", "{n} DE {meta}", {"n": pontos, "meta": int(e.meta)})
	if texto != _cont_texto:
		_cont_texto = texto
		_cont_rotulo.text = texto
		_reposicionar_contador(texto)
		if _ultimo_pontos >= 0 and pontos > _ultimo_pontos:  # o ponto perdido só desce, sem animação especial
			_cont_rotulo.modulate = Color(1.8, 1.8, 1.8)
			_cont_rotulo.create_tween().tween_property(_cont_rotulo, "modulate", Color.WHITE, 0.3)
		_ultimo_pontos = pontos
	# Barra.
	var b: Dictionary = e.brecha
	_barra.ler(float(b.c), float(b.w), float(b.amarelo), float(e.ponteiro), bool(e.piscando), str(e.momento) in ["pausa", "queda"] or fase == "fim", delta)
	# Luvinhas e selo.
	var marcas := int(e.marcas)
	var carregado := bool(e.carregado)
	_t_luva += delta
	for i in _luvas.size():
		(_luvas[i] as MarcaLuva).definir(i < marcas, carregado, _t_luva)
	_marcas_v = marcas
	var chave_selo := "1" if carregado else "0"
	if chave_selo != _selo_texto:
		_selo_texto = chave_selo
		UiTema.pintar(_selo, UiTema.R1 if carregado else UiTema.G1)  # no papel claro do cartão: aceso = vermelho escuro; apagado = cinza
		_selo_cartao.modulate = Color(1.0, 0.88, 0.6) if carregado else Color.WHITE  # o cartão esquenta: DIRETO CARREGADO acende
		_selo.set_meta("ui_desabilitado", not carregado)  # apagado de propósito: fora da regra de contraste
	# Frase: na contagem e, na 1ª partida da vida, até o 1º golpe ou o fim da troca 1.
	if int(e.verdes) + int(e.jabs) + int(e.bloqueios) > 0 or fase == "intervalo" or fase == "fim":
		_dica_pronta = true
	var ver_dica := fase == "contagem" or (bool(e.primeira_vez) and not _dica_pronta)
	_dica_placa.visible = ver_dica
	_dica.visible = ver_dica
	_dica2.visible = ver_dica
	_respira.visible = fase == "intervalo"
	# Parceiro: segue a brecha quando não está numa reação.
	if not _acao_parc:
		_parc_pose(e)
	# Agenda: contatos e quadros marcados no tempo.
	_rodar_agenda(delta)
	UiTema.aplicar_visual_disc(_jog)
	if _balao != null:
		_balao_t -= delta
		if _balao_t <= 0.0:
			_balao.queue_free()
			_balao = null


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


## Faz já tudo o que ainda estava marcado (a brecha nova ou o fim cortaram o golpe).
func _descarregar_agenda() -> void:
	var resto := _agenda.duplicate()
	_agenda.clear()
	for it in resto:
		if str(it.id) in ["contato_verde", "contato_jab", "contato_direto"]:
			_disparar(str(it.id), it.d)


func _disparar(id: String, d: Dictionary) -> void:
	match id:
		"contato_verde":
			_contato_verde(d)
		"contato_jab":
			_contato_jab(d)
		"contato_direto":
			_contato_direto(d)
		"direto_dois":
			_osmar_conta(1)
			_falar(_lista_osmar(1))
		"direto_tres":
			_falar(_lista_osmar(2))  # o Osmar segue agachado (frame 2 dedos) até a brecha seguinte: o balão continua sobre a cabeça dele
			_parc_reagir("getup", func() -> void: _acao_parc = false)
		"puff":
			_bufar()
		"puff2":
			_sopro()


func _lista_osmar(i: int) -> String:
	var l: Array = GameState.lista_ui("medida_count_osmar")
	return str(l[i]) if i < l.size() else ""


# ---------------------------------------------------------------- entradas
## Qualquer clique na área de jogo (fora do SAIR) é uma batida: a tela não mede lugar nenhum, só o ponteiro decide.
func _ao_clique_mundo(_p: Vector2) -> void:
	if jogo == null or janela != null:
		return
	jogo.bater()


# ---------------------------------------------------------------- eventos (juice)
func _evento(ev: String, _e: Dictionary) -> void:
	var e: Dictionary = jogo.estado()  # sempre o estado de agora (o do começo do quadro pode ser anterior ao evento)
	match ev:
		"brecha":
			_ao_brecha(e)
		"verde", "carregou":
			_ao_verde(e, ev == "carregou")
		"jab":
			_ao_jab(e)
		"direto":
			_ao_direto(e)
		"bloqueio":
			_ao_erro(e, false)
		"fintou":
			_ao_erro(e, true)
		"finta":
			_ao_finta(e)
		"reaparece":
			_acao_parc = false
			_parc_pose(e)
		"fim_troca":
			sfx.sino_fim()
		"fim":
			_descarregar_agenda()
			_acao_parc = false
			_parc_pose(e)
			_jog_guarda()
			_osmar_idle()


## Brecha nova: o golpe anterior acabou. O letreiro e o balão do DIRETO somem, o lutador sai do bufando, o parceiro abre a guarda.
func _ao_brecha(e: Dictionary) -> void:
	_descarregar_agenda()
	_letreiro.visible = false
	_apagar_balao()
	_acao_parc = false
	if _jog_puff:
		_jog_guarda()
	if _osmar.nome_sprite.ends_with("_count"):
		_osmar_idle()
	_parc_pose(e)


func _ao_verde(e: Dictionary, carregou: bool) -> void:
	_descarregar_agenda()
	_limpar_textos()
	var ug: Dictionary = e.get("ultimo_golpe", {}).duplicate()
	ug["carregou"] = carregou
	var t := _jog_golpe(str(ug.get("strike", "hook")))
	_barra.pulso(UiTema.WHITE)
	_agendar(maxf(t, 0.0), "contato_verde", ug)
	if t <= 0.0:
		_descarregar_agenda()


func _contato_verde(ug: Dictionary) -> void:
	var corpo := float(ug.get("c", 0.5)) < 0.5
	_parc_reagir("hit_body" if corpo else "hit_head")
	_limpar_textos()
	_flutuar("+%d" % int(ug.get("pts", 2)), UiTema.Y2, ANCORA_TEXTO + Vector2(0, 14), 2, 12.0, 0.9)
	_flutuar(UiTema.txt("medida_hit_body" if corpo else "medida_hit_head", ""), UiTema.WHITE, ANCORA_TEXTO, 1, 10.0, 0.9)
	_tremer(2 if corpo else 1, 0.14)
	_piscar(UiTema.WHITE, 0.07, 0.1)
	_onda(_ponto_impacto(str(ug.get("strike", "hook"))), UiTema.WHITE, 30.0)
	sfx.golpe_luta(bool(ug.get("carregou", false)))
	if bool(ug.get("carregou", false)):
		sfx.selo()


func _ao_jab(e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	var ug: Dictionary = e.get("ultimo_golpe", {}).duplicate()
	var t := _jog_golpe(str(ug.get("strike", "jab")))
	_barra.pulso(UiTema.Y1)
	_agendar(maxf(t, 0.0), "contato_jab", ug)
	if t <= 0.0:
		_descarregar_agenda()


func _contato_jab(ug: Dictionary) -> void:
	_parc_reagir("guard")  # o jab bate na guarda fechada: o parceiro nem se mexe
	_limpar_textos()
	_flutuar("+%d" % int(ug.get("pts", 1)), UiTema.Y1, ANCORA_TEXTO + Vector2(0, 12), 1, 8.0, 0.8)
	_flutuar(UiTema.txt("medida_jab", ""), UiTema.G3, ANCORA_TEXTO, 1, 8.0, 0.8)
	_tremer(1, 0.08)
	_onda(_ponto_impacto("jab"), UiTema.G3, 20.0)
	sfx.golpe_luta(false, true)


func _ao_direto(e: Dictionary) -> void:
	_descarregar_agenda()
	_limpar_textos()
	var ug: Dictionary = e.get("ultimo_golpe", {}).duplicate()
	var t := _jog_golpe(str(ug.get("strike", "heavy")))
	_barra.pulso(UiTema.Y2)
	_agendar(maxf(t, 0.0), "contato_direto", ug)
	if t <= 0.0:
		_descarregar_agenda()


## O DIRETO bate: o parceiro senta (olhos girando), o Osmar conta "um... dois..." e o parceiro levanta rindo, tudo nos 1,5 s da queda.
func _contato_direto(ug: Dictionary) -> void:
	_limpar_textos()
	_parc_cair()
	_letreiro.visible = true
	_flutuar("+%d" % int(ug.get("pts", 8)), UiTema.Y2, ANCORA_TEXTO + Vector2(0, 18), 3, 14.0, 1.1)
	_tremer(4, 0.26)
	_piscar(UiTema.Y1, 0.3, 0.25)
	_onda(_ponto_impacto("heavy"), UiTema.Y1, 46.0)
	sfx.golpe_luta(true)
	sfx.selo()
	sfx.publico()
	_osmar_conta(0)
	_falar(_lista_osmar(0))
	_agendar(0.5, "direto_dois")
	_agendar(1.0, "direto_tres")


func _ao_erro(e: Dictionary, fintou: bool) -> void:
	_descarregar_agenda()
	_limpar_textos()
	var ug: Dictionary = e.get("ultimo_golpe", {}).duplicate()
	# O soco sai sem acertar nada (o parceiro fecha a guarda e devolve um tapinha): o lutador joga o jab e, no tapinha, passa a bufar.
	var nome := _folha_jogador("fight_player_jab")
	if nome != "":
		_jog_puff = false
		_jog.definir(nome)
		_jog.tocar([0, 1, 2, 3], _fps(nome, 14.0), false)
		UiTema.aplicar_visual_disc(_jog)
	_barra.pulso(UiTema.R2)
	_parc_reagir("block_tap", func() -> void:
		if fintou and str(jogo.estado().get("momento", "")) == "pausa":
			var ri := _parc_folha("laugh")
			if _existe(ri):
				_acao_parc = true
				_tocar_loop(_parc, ri, 8.0)
				return
		_acao_parc = false)
	_agendar(float(TAP_FRAME) / maxf(_fps(_parc_folha("block_tap"), 12.0), 0.1), "puff")
	# Rótulo cinza + o ponto perdido em número pequeno cinza-avermelhado, na linha de baixo (sem número quando não havia ponto).
	_flutuar(UiTema.txt("medida_feinted" if fintou else "medida_block", ""), UiTema.G3, ANCORA_TEXTO, 1, 8.0, 0.9)
	if int(ug.get("pts", 0)) < 0:
		_flutuar(UiTema.txt("medida_penalty", "-{n}", {"n": -int(ug.pts)}), COR_MENOS, ANCORA_TEXTO + Vector2(0, 12), 1, 8.0, 0.9)
	_tremer(1, 0.08)
	sfx.bloqueio()


func _ao_finta(_e: Dictionary) -> void:
	_acao_parc = true
	var nome := _parc_folha("feint")
	if _existe(nome):
		_parc.definir(nome)
		_parc.tocar(_seq_todos(nome), _fps(nome, 12.0), false, func() -> void: _acao_parc = false)
	else:
		_acao_parc = false
	_limpar_textos()
	_flutuar(UiTema.txt("medida_feint", ""), UiTema.Y1, ANCORA_TEXTO, 1, 8.0, 0.8)


## O lutador bufa (bochecha cheia, ombros caídos) e solta o sopro da boca.
func _bufar() -> void:
	var nome := _folha_jogador(str(layout().get("fighter_actions", {}).get("puff", "fight_player_medida_puff")))
	if nome == "":
		return
	_jog_puff = true
	_tocar_loop(_jog, nome, 5.0)
	UiTema.aplicar_visual_disc(_jog)
	_sopro()
	_agendar(0.3, "puff2")


func _sopro() -> void:
	if not _existe("medida_fx_puff") or not _jog_puff:
		return
	var nome := _folha_jogador(str(layout().get("fighter_actions", {}).get("puff", "fight_player_medida_puff")))
	var boca: Array = UiTema.sprite(nome).get("mouth_point", [[13, -64]])
	var q: Array = boca[0] if boca[0] is Array else boca
	var pes: Array = layout().get("fighter_feet", [268, 280])
	var s := AnimSprite.new()
	s.position = Vector2(float(pes[0]) + float(q[0]) * ESCALA, float(pes[1]) + float(q[1]) * ESCALA)
	s.scale = Vector2(ESCALA, ESCALA)
	s.z_index = 40
	_mundo.add_child(s)
	s.definir("medida_fx_puff")
	s.tocar([0, 1, 2], _fps("medida_fx_puff", 10.0), false, s.queue_free)


## Ponto do impacto na tela (a mão do golpe), pelo hit_point da folha do lutador.
func _ponto_impacto(strike: String) -> Vector2:
	var nome := _folha_jogador("fight_player_" + strike)
	var hp: Array = UiTema.sprite(nome).get("hit_point", [31, -61])
	var pes: Array = layout().get("fighter_feet", [268, 280])
	return Vector2(float(pes[0]) + float(hp[0]) * ESCALA, float(pes[1]) + float(hp[1]) * ESCALA)


## Apaga os textos que ainda sobem do golpe anterior (os flutuantes ficam em z 900 no mundo).
func _limpar_textos() -> void:
	for n in _mundo.get_children():
		if n is Label and n.z_index == 900:
			n.queue_free()


# ---------------------------------------------------------------- balão do Osmar
func _apagar_balao() -> void:
	if _balao != null:
		_balao.queue_free()
		_balao = null


## Balão do Osmar preso à cabeça dele (a âncora de cabeça da folha de contagem, em escala 2). Cada balão substitui o anterior.
func _falar(texto: String) -> void:
	if texto == "":
		return
	_apagar_balao()
	var ha: Array = UiTema.sprite(_acao_nome("osmar_actions", "count", "medida_osmar_count")).get("head_anchor", [-7.0, -65.0])
	var pf: Array = layout().get("osmar_feet", [480, 208])
	var cabeca := Vector2(float(pf[0]) + float(ha[0]) * ESCALA, float(pf[1]) + float(ha[1]) * ESCALA)
	_balao = BalaoConvite.new()
	add_child(_balao)
	if not _balao.mostrar("coach", texto, cabeca, [], false):
		_balao.queue_free()
		_balao = null
		return
	_balao_t = 99.0  # some quando a brecha seguinte sai (ou quando o próximo balão chega)
	_balao.z_index = 600


## Anel que abre e some no ponto do impacto.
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
## A barra: vermelho no fundo, amarelo em volta do verde, verde com listras (para quem não distingue cor) e o ponteiro (traço de 4 px com uma
## luva em cima). Posições sempre inteiras (pixel nítido). Na pausa do golpe as cores ficam mais fracas: não dá para bater agora.
class Barra extends Control:
	const TOPO := 12.0  # a barra começa aqui (acima fica a luva do ponteiro)
	const ALT := 20.0
	const DENTRO_X := 2.0
	const DENTRO_W := 380.0
	var c := 0.5
	var w := 0.2
	var amarelo := 0.27
	var ponteiro := 0.0
	var piscando := false
	var fraca := false
	var _t := 0.0
	var _pulso_cor := Color.WHITE
	var _pulso_a := 0.0

	func ler(c_: float, w_: float, am: float, p: float, pisc: bool, fr: bool, delta: float) -> void:
		c = c_
		w = w_
		amarelo = am
		ponteiro = p
		piscando = pisc
		fraca = fr
		_t += delta
		queue_redraw()

	func pulso(cor: Color) -> void:
		_pulso_cor = cor
		_pulso_a = 0.55
		create_tween().tween_method(func(a: float) -> void: _pulso_a = a, 0.55, 0.0, 0.18)

	func _x(v: float) -> float:
		return DENTRO_X + roundf(clampf(v, 0.0, 1.0) * DENTRO_W)

	func _draw() -> void:
		var fr := 0.55 if fraca else 1.0
		draw_rect(Rect2(0, TOPO, 384, ALT), UiTema.INK)
		draw_rect(Rect2(1, TOPO + 1, 382, ALT - 2), UiTema.G1)
		var y := TOPO + 2.0
		var h := ALT - 4.0
		draw_rect(Rect2(DENTRO_X, y, DENTRO_W, h), UiTema.R1.lerp(UiTema.INK, 1.0 - fr))
		# Pontinhos escuros no vermelho (textura própria do "não bate").
		var xx := DENTRO_X + 3.0
		while xx < DENTRO_X + DENTRO_W:
			draw_rect(Rect2(xx, y + 3.0, 2, 2), Color(UiTema.R0, 0.6))
			draw_rect(Rect2(xx + 4.0, y + 11.0, 2, 2), Color(UiTema.R0, 0.6))
			xx += 8.0
		var ya0 := _x(c - amarelo)
		var ya1 := _x(c + amarelo)
		draw_rect(Rect2(ya0, y, ya1 - ya0, h), UiTema.Y0.lerp(UiTema.INK, 1.0 - fr))
		var xg0 := _x(c - w / 2.0)
		var xg1 := _x(c + w / 2.0)
		var branco := piscando and fmod(_t, 0.18) < 0.09  # a finta: o verde pisca verde e branco
		var base := UiTema.WHITE if branco else UiTema.GR2.lerp(UiTema.INK, 1.0 - fr)
		var listra := UiTema.CREAM if branco else UiTema.GR3.lerp(UiTema.INK, 1.0 - fr)
		draw_rect(Rect2(xg0, y, xg1 - xg0, h), base)
		var lx := xg0 + 2.0
		while lx < xg1 - 1.0:  # listras de 2 px a cada 6 px: o verde tem textura, não só cor
			draw_rect(Rect2(lx, y, minf(2.0, xg1 - lx), h), listra)
			lx += 6.0
		draw_rect(Rect2(xg0, y, xg1 - xg0, 2), UiTema.WHITE)  # filete claro em cima e embaixo
		draw_rect(Rect2(xg0, y + h - 2.0, xg1 - xg0, 2), UiTema.WHITE)
		draw_rect(Rect2(xg0, y, 1, h), UiTema.INK)
		draw_rect(Rect2(xg1 - 1.0, y, 1, h), UiTema.INK)
		if _pulso_a > 0.0:
			draw_rect(Rect2(DENTRO_X, y, DENTRO_W, h), Color(_pulso_cor, _pulso_a))
		# Ponteiro: traço de 4 px com contorno e uma luva em cima.
		var px := DENTRO_X + roundf(clampf(ponteiro, 0.0, 1.0) * DENTRO_W)
		draw_rect(Rect2(px - 3.0, TOPO - 5.0, 6, ALT + 10.0), UiTema.INK)
		draw_rect(Rect2(px - 2.0, TOPO - 4.0, 4, ALT + 8.0), UiTema.WHITE)
		draw_rect(Rect2(px - 5.0, TOPO - 13.0, 10, 9), UiTema.INK)
		draw_rect(Rect2(px - 4.0, TOPO - 12.0, 8, 7), UiTema.R2)
		draw_rect(Rect2(px - 3.0, TOPO - 11.0, 3, 2), UiTema.R3)
		draw_rect(Rect2(px - 4.0, TOPO - 6.0, 8, 1), UiTema.R1)


## As 3 bolinhas da TROCA: feita (clara), a atual (dourada) e a que vem (apagada).
class Bolinhas extends Control:
	var troca := 1
	var total := 3
	var fim := false

	func definir(t: int, n: int, f: bool) -> void:
		if t != troca or n != total or f != fim:
			troca = t
			total = n
			fim = f
			queue_redraw()

	func _draw() -> void:
		for i in total:
			var x := 11.0 * float(i)
			var cor := UiTema.G1
			if i + 1 < troca or fim:
				cor = UiTema.G3
			elif i + 1 == troca:
				cor = UiTema.Y1
			draw_rect(Rect2(x, 0, 7, 7), UiTema.INK)
			draw_rect(Rect2(x + 1.0, 1, 5, 5), cor)


## Uma luvinha do DIRETO: vazia (cinza) ou cheia (vermelha); com as 3 cheias ela pulsa dourada.
class MarcaLuva extends Control:
	var cheia := false
	var carregada := false
	var _t := 0.0

	func definir(c: bool, car: bool, t: float) -> void:
		var mudou := c != cheia or car != carregada or car  # carregada pulsa: redesenha todo quadro
		cheia = c
		carregada = car
		_t = t
		if mudou:
			queue_redraw()

	func _draw() -> void:
		var borda := UiTema.Y1 if (carregada and fmod(_t, 0.5) < 0.25) else UiTema.INK
		var miolo := UiTema.R2 if cheia else UiTema.D2
		var luz := UiTema.R3 if cheia else UiTema.G0
		draw_rect(Rect2(2, 0, 10, 12), borda)  # a luva: corpo e polegar
		draw_rect(Rect2(0, 4, 3, 5), borda)
		draw_rect(Rect2(3, 1, 8, 10), miolo)
		draw_rect(Rect2(1, 5, 3, 3), miolo)
		draw_rect(Rect2(4, 2, 3, 2), luz)
		draw_rect(Rect2(3, 8, 8, 1), UiTema.R1 if cheia else UiTema.G1)


class Onda extends Node2D:
	var raio := 6.0
	var cor := Color.WHITE

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, Color(UiTema.INK, 0.6), 4.0)
		draw_arc(Vector2.ZERO, raio, 0.0, TAU, 48, cor, 2.0)
