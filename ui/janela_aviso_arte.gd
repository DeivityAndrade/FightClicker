class_name JanelaAvisoArte
extends JanelaBase
## Fase 10c2: o aviso único da arte nova do Gato Preto ("O CAPUZ APRENDEU UM JEITO"), para quem já tinha vencido o Visitante antes da arte existir.
## Abre 1 vez por cima do Esconderijo (quem vence o Visitante agora vê a linha dele na janela de prêmio do FIM DA LENDA). Só desenha: o texto vem de
## `GameState.esconderijo().art_notice` e quem abre chama `GameState.aviso_arte_visto()` (grava o marco e salva).

signal fechou


func abrir_com(a: Dictionary) -> void:
	var alt := 124.0
	var y0 := roundf((360.0 - alt) / 2.0)
	moldura("ui_window", Rect2(150, y0, 340, alt))
	faixa_titulo("victory", Rect2(156, y0 + 6, 328, 22), str(a.get("text", "")).to_upper(), UiTema.Y1, 1)
	var info: Dictionary = UiTema.manifest().get("by_data_id", {}).get("gato_preto", {})
	var icone := UiTema.textura_rect(painel, str(info.get("icon", "art_gato_preto")), 312, y0 + 26)
	icone.set_meta("ui_pos", "center_h")
	var nome := "%s - %s" % [UiTema.txt("art_gato_preto_name", "GATO PRETO"), UiTema.txt("passive_gato_preto_name", "O LENÇOL")]
	UiTema.rotulo_centro(painel, nome.to_upper(), UiTema.INK, 320.0, y0 + 48.0)
	UiTema.rotulo_centro(painel, UiTema.txt("second_art_title", "2ª ARTE (PLANO B)").to_upper(), UiTema.G2, 320.0, y0 + 60.0)
	var b := botao_texto(Rect2(240, y0 + alt - 40.0, 160, 28), UiTema.txt("victory_continue", "CONTINUAR"), UiTema.WHITE, "ui_button_normal", 1, "", true)
	b.name = "Continuar"
	b.pressed.connect(func() -> void: fechou.emit())
	animar_entrada()
