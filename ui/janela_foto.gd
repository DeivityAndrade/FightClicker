class_name JanelaFoto
extends JanelaBase
## Fase 11b: a janela da foto nova (clicar na foto na parede): a foto em 3x, o hover dela (nome do discípulo e vitórias sobre o John) e VER OS CRÉDITOS
## (rever os créditos: não toca a cena de novo). Só lê `GameState.foto_final()`; nenhuma regra.

signal creditos_pedido
signal fechar_pedido

const LARG := 300.0
const ALT := 226.0


func abrir_com() -> void:
	var foto: Dictionary = GameState.foto_final()
	var x0 := roundf((640.0 - LARG) / 2.0)
	var y0 := roundf((360.0 - ALT) / 2.0)
	moldura("ui_window", Rect2(x0, y0, LARG, ALT))
	faixa_titulo("neutral", Rect2(x0 + 2, y0 + 2, LARG - 4, 16), UiTema.txt("mural_school_title", "ATÉ ONDE CHEGAMOS"))
	var tex := FotoFinal.textura(foto, false, true)
	if tex != null:
		var r := TextureRect.new()
		r.name = "FotoGrande"
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.texture = tex
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.size = tex.get_size() * 3.0
		r.position = Vector2(320.0 - r.size.x / 2.0, y0 + 30.0)
		UiTema.alinhar_motivo(r, "center_h", "a foto em 3x centrada na janela")
		painel.add_child(r)
	var y := y0 + 30.0 + 84.0 + 14.0
	for linha in str(foto.get("hover_text", "")).split("\n"):
		UiTema.rotulo_centro(painel, str(linha).to_upper(), UiTema.CREAM, 320.0, y)
		y += 13.0
	var larg := (LARG - 24.0 - 4.0) / 2.0
	var yb := y0 + ALT - 12.0 - 26.0
	var fechar := botao_texto(Rect2(x0 + 12.0, yb, larg, 26), UiTema.txt("photo_close", "FECHAR"))
	fechar.pressed.connect(func() -> void: fechar_pedido.emit())
	var ver := botao_texto(Rect2(x0 + 12.0 + larg + 4.0, yb, larg, 26), UiTema.txt("credits_view", "VER OS CRÉDITOS"), UiTema.Y2, "", 1, "ui_button_fight", true)
	ver.pressed.connect(func() -> void: creditos_pedido.emit())
	animar_entrada()
