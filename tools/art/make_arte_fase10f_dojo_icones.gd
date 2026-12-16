extends SceneTree
## Fase 10f1 (Diretor de Arte): as 2 peças pequenas que faltavam no DOJO NO FIM DA REALIDADE ("Página em branco").
## PLACEHOLDER gerado por código, 100% original. A arte aprovada do dojo (make_arte_fase10f_dojo.gd) não é tocada.
##   icon_location_dojo  9x9   ícone de local do HUD (folha de papel com a sala de madeira a lápis), como os icon_location_*
##   ui_move_card_dojo(_ready|_dim) 20x20  cartão da mudança, no padrão dos ui_move_card_temple*: o Compasso sobre a página
## Paleta: 45 cores + rampa pérola (pe0..pe3). Sem modulate.
##
## Rodar de uma pasta temporária com project.godot vazio, sem nada em segundo plano:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10f_dojo_icones.gd -- <repo> [--no-assets]
## Grava:
##   assets/sprites/dojo/icon_location_dojo.png, ui_move_card_dojo.png, ui_move_card_dojo_ready.png, ui_move_card_dojo_dim.png
##   tools/art/fase10f_dojo_icones.json   registro (lido pelo manifest_10f1.py)
##   docs/arte/mockups/fase10f_dojo_icones.png  prévia (8x, ao lado dos ícones e cartões dos outros locais, e no HUD)

const PE_NAMES := ["pe0", "pe1", "pe2", "pe3"]
const PE_HEX := ["c4cbcc", "dadfdc", "eaece6", "f9f8f1"]

var L
var R := ""
var NO_ASSETS := false
var PAL := {}
var REG := {}

func P(img: Image, x: int, y: int, c) -> void:
	L.P(img, x, y, c)

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func off_palette(img: Image) -> int:
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0 and not PAL.has(c.to_html(false).to_lower()):
				n += 1
	return n

func outline_keep(src: Image) -> Image:
	## contorno ink por dentro da borda (mesmo acabamento do icon_location_gym/garage)
	var big: Image = L.blank(src.get_width() + 2, src.get_height() + 2)
	big.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(1, 1))
	var o: Image = L.outlined(big)
	return o.get_region(Rect2i(2, 2, src.get_width(), src.get_height()))

func save(id: String, img: Image, note: String) -> void:
	var bad := off_palette(img)
	if bad > 0:
		print("AVISO fora da paleta: ", id, " = ", bad)
	if not NO_ASSETS:
		img.save_png(R + "assets/sprites/dojo/" + id + ".png")
	REG[id] = {"rel": "dojo/" + id + ".png", "frame_size": [img.get_width(), img.get_height()], "frames": 1, "fps": 0.0,
		"pivot": [0, 0], "notes": "Fase 10f1: " + note + " Gerador: tools/art/make_arte_fase10f_dojo_icones.gd."}

# ------------------------------------------------------------------ ícone do local (9x9)
func icon_location() -> Image:
	## a folha em branco com a orelha dobrada e a sala de madeira em pé nela (viga + 2 pilares + chão a lápis)
	var m: Image = L.blank(9, 9)
	L.R(m, 0, 1, 9, 8, "pe3")
	L.R(m, 0, 1, 7, 1, "white")
	L.R(m, 0, 8, 9, 1, "pe1")            # sombra da página no pé
	P(m, 7, 1, "pe0")                    # orelha dobrada
	P(m, 8, 2, "pe1")
	m.set_pixel(8, 1, Color(0, 0, 0, 0))
	# viga do telhado (madeira) e o beiral
	L.R(m, 1, 2, 6, 1, "br3")
	L.R(m, 1, 3, 6, 1, "br1")
	# pilares
	L.R(m, 2, 4, 1, 3, "br2")
	L.R(m, 5, 4, 1, 3, "br2")
	# piso a lápis e a pontinha azul da grade
	L.R(m, 1, 7, 6, 1, "g2")
	P(m, 7, 7, "g3")
	P(m, 4, 5, "b3")
	return outline_keep(m)

# ------------------------------------------------------------------ cartão da mudança (20x20)
func card(ready: bool, dim: bool) -> Image:
	var c: Image = L.blank(20, 20)
	L.R(c, 0, 0, 20, 20, "ink")
	# a página: pérola, linhas de caderno azul bem leves (claro quando dá para pagar; cinza sem dinheiro)
	var base := "pe2" if not ready else "pe3"
	var line := "pe0" if not ready else "b3"
	if dim:
		base = "d2"
		line = "d1"
	L.R(c, 1, 1, 18, 18, base)
	for y in range(5, 19, 4):
		L.R(c, 1, y, 18, 1, line)
	L.R(c, 1, 1, 18, 1, ("white" if ready else "pe3") if not dim else "g0")
	# a roda a lápis que o compasso está traçando (falta um pedaço)
	var ring := "b2" if not dim else "g0"
	for a in range(0, 40):
		var t := float(a) / 48.0 * TAU + 0.9
		P(c, int(round(10.0 + cos(t) * 8.0)), int(round(15.5 + sin(t) * 2.5)), ring)
	# o Compasso (o mesmo icon_dojo_compass 16x16 do botão MUDAR)
	var ic := load_png(R + "assets/sprites/ui/icon_dojo_compass.png")
	if dim:
		var sw := {"st1": "g0", "st2": "g1", "st3": "g1", "br2": "g1", "br3": "g1", "g1": "g0"}
		for y in ic.get_height():
			for x in ic.get_width():
				var px := ic.get_pixel(x, y)
				var n: String = PAL.get(px.to_html(false).to_lower(), "")
				if px.a > 0.0 and sw.has(n):
					ic.set_pixel(x, y, L.col(sw[n]))
	blend(c, ic, 2, 2)
	return c

# ------------------------------------------------------------------ prévia
func board(icons: Dictionary) -> void:
	var z := 8
	var b: Image = L.blank(640, 360)
	L.R(b, 0, 0, 640, 360, "d1")
	L.text(b, "DOJO: ICONE DO LOCAL (9X9) E CARTAO DA MUDANCA (20X20). 8X, AO LADO DOS OUTROS LOCAIS.", 8, 6, "y1", 1)
	var locs := [["GARAGEM", "ui/icon_location_garage.png"], ["ACADEMIA", "ui/icon_location_gym.png"],
		["TEMPLO", "temple/icon_location_temple.png"]]
	var x := 8
	for l in locs:
		blend(b, scaled(load_png(R + "assets/sprites/" + l[1]), z), x, 22)
		L.text(b, l[0], x, 22 + 9 * z + 3, "cream", 1)
		x += 9 * z + 10
	L.R(b, x - 4, 20, 9 * z + 8, 9 * z + 4, "y1")
	L.R(b, x - 3, 21, 9 * z + 6, 9 * z + 2, "d1")
	blend(b, scaled(icons["icon_location_dojo"], z), x, 22)
	L.text(b, "DOJO (NOVO)", x, 22 + 9 * z + 3, "y1", 1)
	# cartões
	var y0 := 120
	var cx := 8
	for id in ["ui_move_card_temple", "ui_move_card_temple_ready", "ui_move_card_temple_dim"]:
		blend(b, scaled(load_png(R + "assets/sprites/temple/" + id + ".png"), 5), cx, y0)
		cx += 20 * 5 + 6
	L.text(b, "TEMPLO (NORMAL / PAGA / SEM DINHEIRO)", 8, y0 + 104, "cream", 1)
	cx = 330
	for id in ["ui_move_card_dojo", "ui_move_card_dojo_ready", "ui_move_card_dojo_dim"]:
		blend(b, scaled(icons[id], 5), cx, y0)
		cx += 20 * 5 + 6
	L.text(b, "DOJO (NORMAL / PAGA / SEM DINHEIRO)", 330, y0 + 104, "y1", 1)
	# no HUD em 1x e 3x (faixa de cima, com o fundo do dojo atrás)
	var hud: Image = L.blank(320, 18)
	var bg := load_png(R + "assets/sprites/dojo/dojo_bg.png")
	hud.blit_rect(bg, Rect2i(320, 0, 320, 18), Vector2i.ZERO)
	L.R(hud, 0, 0, 320, 18, "d1")
	L.R(hud, 0, 17, 320, 1, "ink")
	var txt := "DOJO NO FIM DA REALIDADE: TREINO X32"
	L.text_right(hud, txt, 314, 5, "y1", 1)
	blend(hud, icons["icon_location_dojo"], 314 - L.text_w(txt) - 12, 4)
	L.text(b, "NO HUD (1X E 2X):", 8, 250, "cream", 1)
	blend(b, hud, 8, 262)
	blend(b, scaled(hud, 2), 0, 290)
	b.save_png(R + "docs/arte/mockups/fase10f_dojo_icones.png")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	L = load(R + "tools/art/pixel_lib.gd").new()
	L.add_ramp(["st2", "st3", "pe0", "pe1", "pe2", "pe3"], ["", "", PE_HEX[0], PE_HEX[1], PE_HEX[2], PE_HEX[3]])
	for k in L.PAL_HEX:
		PAL[str(L.PAL_HEX[k]).to_lower()] = k
	for i in 4:
		PAL[PE_HEX[i]] = PE_NAMES[i]
	var out := {}
	out["icon_location_dojo"] = icon_location()
	save("icon_location_dojo", out["icon_location_dojo"], "ícone 9x9 do local DOJO (a folha em branco com a sala de madeira a lápis; no lugar do icon_location_gym).")
	for v in [["ui_move_card_dojo", false, false, ""], ["ui_move_card_dojo_ready", true, false, " (dá para pagar: página mais clara, linhas azuis)"],
			["ui_move_card_dojo_dim", false, true, " (sem dinheiro: cinza)"]]:
		out[v[0]] = card(v[1], v[2])
		save(v[0], out[v[0]], "cartão da mudança para o dojo (20x20): o Compasso traçando a roda na página%s." % v[3])
	if not NO_ASSETS:
		var fj := FileAccess.open(R + "tools/art/fase10f_dojo_icones.json", FileAccess.WRITE)
		fj.store_string(JSON.stringify({"_doc": "Fase 10f1 (Diretor de Arte): ícone do local e cartão da mudança do dojo. Gerador: tools/art/make_arte_fase10f_dojo_icones.gd. Lido pelo manifest_10f1.py.", "sprites": REG}, "\t"))
		fj.close()
	board(out)
	print("10f1 dojo ícones: ", REG.size(), " peças", " (não gravadas)" if NO_ASSETS else "")
	quit()
