class_name JanelaAvisos
extends JanelaBase
## Fase 9c1: o pop-up do QUADRO DE AVISOS de madeira do templo (no lugar dos itens de parede: o templo não tem parede).
## Três abas: RECORTES (jornal do Vale, do vulto e dos bandidos, mais a foto antiga), CARTAZES (Liga Regional, convite da Nacional,
## o cartaz assinado do James) e CINTURÕES (Vale, Nacional, Mundial). Embaixo o botão MURAL DA ESCOLA abre a janela de sempre.
## Só lê o estado (GameState.recorte_do_vale(), recorte_gato_preto(), dossie(), cartaz_do_james(), foto_antiga(), marco()) e
## nunca decide nada: aba sem nada pendurado mostra "NADA PENDURADO AINDA". Nenhuma regra aqui.
## Layout (base 640x360): janela 520x312 no meio; faixa do título, 3 abas iguais, área das notas (488 de largura), botão no pé.

signal fechar_pedido
signal mural_pedido

const JANELA := Rect2(60, 24, 520, 312)
const NOTAS_X := 76.0
const NOTAS_LARG := 488.0
const NOTAS_Y := 86.0
const NOTAS_FIM := 288.0
const ABAS := ["clippings", "posters", "belts"]
const ABA_W := 120.0
const ABA_GAP := 8.0

var sfx: Sfx
var aba := "clippings"
var _conteudo: Control


func abrir_com(aba_inicial: String = "") -> void:
	sfx = Sfx.new()
	add_child(sfx)
	moldura("ui_window", JANELA)
	faixa_titulo("neutral", Rect2(62, 26, 516, 22), UiTema.txt("notice_board_title", "QUADRO DE AVISOS"), UiTema.WHITE, 2)
	var x := UiTema.botao_estilizado(painel, Rect2(JANELA.end.x - 28.0, JANELA.position.y + 9.0, 16, 16), "c_mapa_fechar")
	x.name = "Fechar"
	x.pressed.connect(func() -> void: fechar_pedido.emit())
	_conteudo = Control.new()
	_conteudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conteudo.size = TELA
	painel.add_child(_conteudo)
	aba = aba_inicial if aba_inicial in ABAS else _primeira_aba_cheia()
	var mural := botao_texto(Rect2(240, JANELA.end.y - 34.0, 160, 22), UiTema.txt("notice_board_school_mural", "MURAL DA ESCOLA"), UiTema.WHITE, "ui_button_normal", 1, "", false)
	mural.name = "MuralDaEscola"
	mural.pressed.connect(func() -> void: mural_pedido.emit())
	_montar()
	animar_entrada()


func _primeira_aba_cheia() -> String:
	for a in ABAS:
		if not _notas(a).is_empty():
			return a
	return ABAS[0]


func _montar() -> void:
	for c in _conteudo.get_children():
		_conteudo.remove_child(c)
		c.queue_free()
	_abas()
	var notas: Array = _notas(aba)
	if aba == "belts":
		_cinturoes(notas)
	elif notas.is_empty():
		_mensagem_vazia()
	else:
		_notas_texto(notas)


## "NADA PENDURADO AINDA" no meio da área das notas (aba sem nada).
func _mensagem_vazia() -> void:
	var area := Control.new()
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.position = Vector2(NOTAS_X, NOTAS_Y + 70.0)
	area.size = Vector2(NOTAS_LARG, 12)
	_conteudo.add_child(area)
	var vazio := UiTema.rotulo_centrado(area, Rect2(Vector2.ZERO, area.size), UiTema.txt("notice_board_empty", "NADA PENDURADO AINDA"), UiTema.G2)
	vazio.name = "AvisosVazio"


func _abas() -> void:
	var nomes := {"clippings": UiTema.txt("notice_tab_clippings", "RECORTES"), "posters": UiTema.txt("notice_tab_posters", "CARTAZES"),
		"belts": UiTema.txt("notice_tab_belts", "CINTURÕES")}
	var total := ABA_W * 3.0 + ABA_GAP * 2.0
	var x0 := roundf(320.0 - total / 2.0)
	for i in ABAS.size():
		var id: String = ABAS[i]
		var sel := id == aba
		var b := UiTema.botao(_conteudo, Rect2(x0 + (ABA_W + ABA_GAP) * float(i), 56, ABA_W, 20), "c_btn_foco" if sel else "c_btn_papel_normal")
		b.name = "Aba_" + id
		UiTema.botao_conteudo(b, str(nomes[id]), UiTema.CREAM if sel else UiTema.INK)
		b.pressed.connect(func() -> void:
			if aba != id:
				aba = id
				sfx.foco()
				call_deferred("_montar"))


# --- Conteúdo (só lê o estado) ---

## Notas de uma aba: [{titulo, linhas: [..]}] (CINTURÕES: [{texto, icone}]).
func _notas(qual: String) -> Array:
	var r: Array = []
	match qual:
		"clippings":
			var rv: Dictionary = GameState.recorte_do_vale()
			if not rv.is_empty():
				r.append({"titulo": str(rv.clipping.title), "linhas": [str(rv.clipping.text), str(rv.clipping.footer)]})
			var gp: Dictionary = GameState.recorte_gato_preto()
			if not gp.is_empty():
				r.append({"titulo": GameState.texto_ui(str(gp.get("object_text", "black_cat_clipping")), ""), "linhas": []})
			for d in GameState.dossie():
				if bool(d.known) and str(d.clipping) != "":
					r.append({"titulo": str(d.clipping), "linhas": [str(d.stamp)] if str(d.stamp) != "" else []})
			var foto: Dictionary = GameState.foto_antiga()
			if not foto.is_empty():
				r.append({"titulo": UiTema.txt("notice_old_photo", "A FOTO ANTIGA"), "linhas": [GameState.dialogos.texto_objeto(str(foto.object_text))]})
		"posters":
			var vale: Dictionary = GameState.recorte_do_vale()
			var dc: DialogosData = GameState.dialogos
			if not vale.is_empty():
				var l: Array = [str(vale.poster.text)]
				if str(vale.poster.sponsor_line) != "":
					l.append(str(vale.poster.sponsor_line))
				r.append({"titulo": str(vale.poster.title), "linhas": l})
			elif GameState.marco("regional_league_opened"):
				r.append({"titulo": dc.texto_objeto("regional_poster", "title"), "linhas": [dc.texto_objeto("regional_poster")]})
			if GameState.marco("national_league_opened"):
				r.append({"titulo": GameState.texto_ui("national_poster_hover", "CONVITE: LIGA NACIONAL"), "linhas": []})
			var cj: Dictionary = GameState.cartaz_do_james()
			if not cj.is_empty():
				r.append({"titulo": str(cj.get("hover", "")), "linhas": [str(cj.get("text", ""))]})
		"belts":
			var p: Dictionary = GameState.permanente
			var lista := [["regional_belts", GameState.cinturao_regional(), "notice_belt_regional", "CINTURÃO DO VALE", "icon_belt_regional_9"],
				["national_belts", GameState.cinturao_nacional(), "notice_belt_national", "CINTURÃO NACIONAL", "icon_belt_national_9"],
				["world_belts", GameState.cinturao_mundial(), "notice_belt_world", "CINTURÃO MUNDIAL", "icon_belt_world_9"]]
			for q in lista:
				var n := maxi(int(p.get(q[0], 0)), 1 if bool(q[1]) else 0)
				if n > 0:
					r.append({"texto": "%s  X%d" % [UiTema.txt(str(q[2]), str(q[3])), n], "icone": str(q[4])})
	return r


func _notas_texto(notas: Array) -> void:
	var y := NOTAS_Y
	for i in notas.size():
		var n: Dictionary = notas[i]
		var tit: Array = _quebrar_texto(str(n.titulo))
		var linhas: Array = []
		for t in n.linhas:
			linhas.append_array(_quebrar_texto(str(t)))
		var alt := 9.0 * float(tit.size() + linhas.size())
		if y + alt > NOTAS_FIM:
			break
		for t in tit:
			UiTema.alinhar_motivo(UiTema.rotulo(_conteudo, str(t), UiTema.R1, NOTAS_X, y), "left", "lista de avisos: título à esquerda da área das notas")
			y += 9.0
		for t in linhas:
			UiTema.alinhar_motivo(UiTema.rotulo(_conteudo, str(t), UiTema.INK, NOTAS_X, y), "left", "lista de avisos: texto à esquerda da área das notas")
			y += 9.0
		y += 4.0
		if i < notas.size() - 1:
			var d := ColorRect.new()
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			d.color = UiTema.G3
			d.position = Vector2(NOTAS_X, y)
			d.size = Vector2(NOTAS_LARG, 1)
			_conteudo.add_child(d)
		y += 5.0


## Cinturões: uma fileira por cinturão (ícone + nome + quantidade), cada fileira centralizada na área das notas.
func _cinturoes(notas: Array) -> void:
	if notas.is_empty():
		_mensagem_vazia()
		return
	var y := NOTAS_Y + 24.0
	for n in notas:
		var texto := str(n.texto).to_upper()
		var grupo := 9.0 + 4.0 + UiTema.largura_visivel(texto)
		var x0 := roundf(320.0 - grupo / 2.0)
		UiTema.textura_rect(_conteudo, str(n.icone), x0, y)
		UiTema.rotulo(_conteudo, texto, UiTema.INK, x0 + 13.0, y)
		y += 26.0


## Respeita as quebras de linha do texto (cartazes) e quebra o resto por palavras na largura da área.
func _quebrar_texto(texto: String) -> Array:
	var r: Array = []
	for parte in texto.to_upper().split("\n", false):
		r.append_array(_quebrar(parte, NOTAS_LARG))
	return r


## Quebra por palavras na largura medida da fonte.
func _quebrar(texto: String, largura_max: float) -> Array:
	var r: Array = []
	var atual := ""
	for palavra in texto.split(" ", false):
		var teste: String = palavra if atual == "" else atual + " " + palavra
		if atual != "" and UiTema.largura_visivel(teste) > largura_max:
			r.append(atual)
			atual = palavra
		else:
			atual = teste
	if atual != "":
		r.append(atual)
	return r
