extends SceneTree
## Fase 12a (Diretor de Arte): ESCADA DE PAPEL. PLACEHOLDER gerado por código, 100% original. Nada aprovado antes é tocado.
## Peças (paleta de 45 + a rampa pérola do dojo pe0..pe3; sem modulate):
##   dojo/endless/endless_page_card.png         112x64  folha do letreiro "ANDAR {n}" (o número é texto da UI, área em text_rect)
##   dojo/endless/endless_page_card_marked.png  112x64  a mesma folha do ANDAR MARCADO (fita vermelha no canto, margem dupla)
##   dojo/endless/endless_page_turn.png         4 x 112x64  a folha virando (só a folha que vira; a nova fica embaixo)
##   dojo/endless/endless_record_plaque.png     152x28   placa RECORDE DA ESCOLA (madeira + etiqueta de papel; texto da UI)
##   dojo/endless/icon_endless.png              16x16   botão ESCADA DE PAPEL (3 folhas em degrau)
##   dojo/endless/icon_endless_marked.png       16x16   marca do ANDAR MARCADO (folha com a fita vermelha)
##   dojo/endless/icon_endless_record.png       16x16   RECORDE DA ESCOLA (placa com a roseta vermelha)
##   ui/skill_doj_habit.png                     16x16   nó Costume da casa (caderno com os risquinhos do hábito)
## Cores dos adversários: data/escada_cores.json (troca exata; função de referência tools/art/escada_cores_lib.gd).
##
## Rodar de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase12a.gd -- <repo> [--no-assets]
## Grava as peças acima, tools/art/fase12a_sprites.json (registro, lido pelo manifest_12a.py) e
## docs/arte/mockups/fase12a_amostra.png (+ _x2) com 3 corpos x 6 paletas, as peças e a folha no lugar.

const PE_NAMES := ["pe0", "pe1", "pe2", "pe3"]
const PE_HEX := ["c4cbcc", "dadfdc", "eaece6", "f9f8f1"]
const CW := 112
const CH := 64

var L
var CL
var REPO := ""
var NO_ASSETS := false
var REG := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	REPO = args[0].replace("\\", "/")
	NO_ASSETS = "--no-assets" in args
	L = load(REPO + "/tools/art/pixel_lib.gd").new()
	L.add_ramp(PE_NAMES, PE_HEX)
	CL = load(REPO + "/tools/art/escada_cores_lib.gd")
	var card := page_card(false)
	var marked := page_card(true)
	var turn := page_turn()
	var plaque := record_plaque()
	var icons := {"icon_endless": icon_stairs(), "icon_endless_marked": icon_marked(), "icon_endless_record": icon_record()}
	var habit := icon_habit()
	if not NO_ASSETS:
		var d := REPO + "/assets/sprites/dojo/endless/"
		DirAccess.make_dir_recursive_absolute(d)
		save(card, d, "endless_page_card", [CW, CH], 1, 0, "Folha do letreiro ANDAR {n} (o número é texto da UI, centrado em text_rect, cor b1 'caneta azul').", {"text_rect": [20, 9, 78, 42], "text_center_x": 58})
		save(marked, d, "endless_page_card_marked", [CW, CH], 1, 0, "Folha do ANDAR MARCADO (a cada 10): fita vermelha no canto e margem dupla. Mesmo text_rect; nome do chefe na linha de baixo (y 44, r1).", {"text_rect": [20, 9, 78, 42], "text_center_x": 58})
		save(turn, d, "endless_page_turn", [CW, CH], 4, 14, "Virada de página: 4 quadros, só a folha que vira (eixo na espiral à esquerda). Desenhe a folha NOVA embaixo e toque isto por cima, sem loop.", {"loop": false})
		save(plaque, d, "endless_record_plaque", [152, 28], 1, 0, "Placa RECORDE DA ESCOLA (mural/prévia): madeira com etiqueta de papel; texto 'ATÉ AQUI: ANDAR {n}' da UI em text_rect, cor ink.", {"text_rect": [16, 7, 126, 11]})
		for k in icons:
			save(icons[k], d, k, [16, 16], 1, 0, {"icon_endless": "Botão ESCADA DE PAPEL no dojo (3 folhas em degrau).", "icon_endless_marked": "Marca do ANDAR MARCADO (prévia, lista da subida rápida).", "icon_endless_record": "RECORDE DA ESCOLA / RECORDE! (prévia, janela de vitória, mural)."}[k], {})
		save(habit, REPO + "/assets/sprites/ui/", "skill_doj_habit", [16, 16], 1, 0, "Ícone do nó repetível Costume da casa (doj_habit): caderno com os risquinhos do hábito. Use no lugar do skill_prep_day.", {})
		var f := FileAccess.open(REPO + "/tools/art/fase12a_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify({"_doc": "Fase 12a (Diretor de Arte): peças da ESCADA DE PAPEL. Gerador: tools/art/make_arte_fase12a.gd. Lido pelo manifest_12a.py.", "sprites": REG}, "\t", true) + "\n")
	prancha(card, marked, turn, plaque, icons, habit)
	quit()

func save(img: Image, dir: String, nome: String, fs: Array, frames: int, fps: int, nota: String, extra: Dictionary) -> void:
	img.save_png(dir + nome + ".png")
	var rel := dir.replace(REPO + "/assets/sprites/", "") + nome + ".png"
	var e := {"rel": rel, "frame_size": fs, "frames": frames, "fps": fps, "pivot": [0, 0], "notes": "Fase 12a: " + nota + " Gerador: tools/art/make_arte_fase12a.gd."}
	e.merge(extra)
	REG[nome] = e

# ================================================================ a folha
## Folha de caderno 108x60 (+ sombra de 3 px): papel pérola, pauta azul, margem vermelha, espiral à esquerda.
func page_card(marcado: bool) -> Image:
	var img: Image = L.blank(CW, CH)
	# sombra pontilhada (cai na cena; só ink)
	for y in range(3, CH):
		for x in range(3, CW):
			if (x >= CW - 4 or y >= CH - 4) and (x + y) % 2 == 0:
				L.P(img, x, y, "ink")
	sheet(img, 0, 0, CW - 4, CH - 4, marcado)
	return img

func sheet(img: Image, x0: int, y0: int, w: int, h: int, marcado: bool) -> void:
	L.R(img, x0, y0, w, h, "ink")
	L.R(img, x0 + 1, y0 + 1, w - 2, h - 2, "pe2")
	L.R(img, x0 + 1, y0 + 1, w - 2, 1, "pe3")
	L.R(img, x0 + 1, y0 + 1, 1, h - 2, "pe3")
	L.R(img, x0 + 1, y0 + h - 2, w - 2, 1, "pe0")
	L.R(img, x0 + w - 2, y0 + 1, 1, h - 2, "pe1")
	# pauta (azul claro) e cabeçalho
	L.R(img, x0 + 12, y0 + 7, w - 14, 1, "b2")
	var y := y0 + 15
	while y < y0 + h - 3:
		L.R(img, x0 + 12, y, w - 14, 1, "b3")
		y += 8
	# margem vermelha (dupla no marcado)
	L.R(img, x0 + 16, y0 + 1, 1, h - 3, "r2")
	if marcado:
		L.R(img, x0 + 18, y0 + 1, 1, h - 3, "r2")
	# espiral: furos e argolas de arame
	var yy := y0 + 5
	while yy < y0 + h - 4:
		L.P(img, x0 + 6, yy, "d2")
		L.P(img, x0 + 7, yy, "d2")
		L.P(img, x0 + 6, yy + 1, "d1")
		L.P(img, x0 + 7, yy + 1, "d1")
		L.P(img, x0 + 2, yy, "st3")
		L.P(img, x0 + 3, yy - 1, "st3")
		L.P(img, x0 + 4, yy - 1, "st2")
		L.P(img, x0 + 5, yy, "st1")
		L.P(img, x0 + 1, yy + 1, "st1")
		yy += 6
	if marcado:
		# fita vermelha atravessando o canto de cima à direita (adesivo de marcação)
		for i in range(0, 26):
			for t in range(0, 7):
				var px := x0 + w - 27 + i + t - 3
				var py := y0 + i - 3 + 0
				var qx := px
				var qy := py + 0
				if qx < x0 + 1 or qy < y0 + 1 or qx > x0 + w - 2 or qy > y0 + h - 2:
					continue
				var c := "r1"
				if t == 0:
					c = "r0"
				elif t == 1 or t == 2:
					c = "r2"
				elif t == 6:
					c = "r0"
				L.P(img, qx, qy, c)
		# brilho da fita
		for i in range(4, 22, 3):
			L.P(img, x0 + w - 27 + i - 2, y0 + i - 3, "r3")
		# pontinho de "carimbo" na margem: um círculo vermelho
		L.ring(img, x0 + 11, y0 + 9, 3.5, 3.5, 1.0, "r2")

## Virada: 4 quadros. 0 = o canto de cima levanta; 1 = folha a ~55%; 2 = folha a ~25% (verso aparece); 3 = fio, quase saindo.
func page_turn() -> Image:
	var strip: Image = L.blank(CW * 4, CH)
	var w := CW - 4
	var h := CH - 4
	# quadro 0: folha inteira com orelha
	var f0: Image = L.blank(CW, CH)
	sheet(f0, 0, 0, w, h, false)
	var dog := 22
	# o canto de cima à direita dobra para dentro: some o triângulo do canto e aparece a aba (verso) refletida na dobra
	for yv in dog:
		for x in range(w - dog, w):
			if (w - 1 - x) + yv < dog - 1:
				f0.set_pixel(x, yv, Color(0, 0, 0, 0))
	for yv in dog:
		for x in range(w - dog, w):
			var dx := x - (w - dog)
			if dx <= yv and (w - 1 - x) + yv >= dog - 1:
				var c := "pe1"
				if dx == 0 or yv == dog - 1 or (w - 1 - x) + yv == dog - 1:
					c = "ink"
				elif dx == yv:
					c = "pe0"
				L.P(f0, x, yv, c)
	# contorno da dobra no papel de baixo
	for i in dog:
		L.P(f0, w - dog + i, i, "ink")
	strip.blit_rect(f0, Rect2i(0, 0, CW, CH), Vector2i(0, 0))
	# quadros 1..3: a folha encurta na horizontal (gira no eixo da espiral) e levanta a ponta de fora
	var fr := [0.55, 0.25, 0.06]
	for k in 3:
		var img: Image = L.blank(CW, CH)
		var ww := maxi(int(round(w * float(fr[k]))), 3)
		var lift: int = [4, 7, 9][k]
		for x in ww:
			var t := float(x) / float(maxi(ww - 1, 1))
			var top := int(round(lift * t * t))
			var bot := h - 1 - int(round(lift * 0.4 * t))
			for yv in range(top, bot + 1):
				var c := "pe2" if k == 0 else "pe1"
				if k >= 1 and x > ww / 2:
					c = "pe0"
				if yv == top or yv == bot or x == 0 or x == ww - 1:
					c = "ink"
				elif k == 0 and (yv - top) % 8 == 7 and x > 6:
					c = "b3"
				elif k == 0 and x == mini(9, ww - 2):
					c = "r2"
				L.P(img, x, yv, c)
		# argolas da espiral continuam no lugar
		var yy := 5
		while yy < h - 4:
			L.P(img, 0, yy, "st2")
			L.P(img, 1, yy - 1, "st3")
			yy += 6
		strip.blit_rect(img, Rect2i(0, 0, CW, CH), Vector2i(CW * (k + 1), 0))
	return strip

# ================================================================ placa do recorde
func record_plaque() -> Image:
	var img: Image = L.blank(152, 28)
	L.R(img, 0, 0, 152, 28, "ink")
	L.R(img, 1, 1, 150, 26, "br2")
	L.R(img, 1, 1, 150, 1, "br3")
	L.R(img, 1, 1, 1, 26, "br3")
	L.R(img, 1, 26, 150, 1, "br0")
	L.R(img, 150, 1, 1, 26, "br1")
	# veio da madeira
	for x in range(3, 149, 7):
		L.P(img, x, 3 + (x % 3), "br1")
		L.P(img, x + 2, 23 - (x % 2), "br1")
	# etiqueta de papel
	L.R(img, 13, 5, 132, 18, "ink")
	L.R(img, 14, 6, 130, 16, "pe2")
	L.R(img, 14, 6, 130, 1, "pe3")
	L.R(img, 14, 21, 130, 1, "pe0")
	L.R(img, 14, 19, 130, 1, "b3")
	# pregos
	for p in [Vector2i(4, 4), Vector2i(147, 4), Vector2i(4, 23), Vector2i(147, 23)]:
		L.P(img, p.x, p.y, "st3")
		L.P(img, p.x + 1, p.y, "st1")
		L.P(img, p.x, p.y + 1, "st1")
		L.P(img, p.x + 1, p.y + 1, "d2")
	# roseta vermelha (sem ouro) na esquerda
	L.ellipse(img, 6.5, 13.5, 4.5, 4.5, "ink")
	L.ellipse(img, 6.5, 13.5, 3.5, 3.5, "r1")
	L.ellipse(img, 6.0, 13.0, 2.0, 2.0, "r2")
	L.P(img, 5, 12, "r3")
	L.P(img, 6, 13, "white")
	return img

# ================================================================ ícones 16x16 (contorno ink por fora, 3 tons, luz de cima)
func tiny_sheet(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x, y, w, h, "ink")
	L.R(img, x + 1, y + 1, w - 2, h - 2, "pe2")
	L.R(img, x + 1, y + 1, w - 2, 1, "pe3")
	L.R(img, x + 1, y + h - 2, w - 2, 1, "pe0")

func icon_stairs() -> Image:
	var img: Image = L.blank(16, 16)
	# 3 folhas em degrau subindo para a direita
	tiny_sheet(img, 0, 10, 8, 6)
	tiny_sheet(img, 4, 5, 8, 6)
	tiny_sheet(img, 8, 0, 8, 6)
	for s in [[0, 10], [4, 5], [8, 0]]:
		L.R(img, s[0] + 2, s[1] + 3, 5, 1, "b3")
		L.P(img, s[0] + 2, s[1] + 2, "r2")
	return img

func icon_marked() -> Image:
	var img: Image = L.blank(16, 16)
	tiny_sheet(img, 1, 1, 13, 15)
	for yv in [5, 8, 11]:
		L.R(img, 4, yv, 9, 1, "b3")
	L.R(img, 3, 2, 1, 12, "r2")
	# fita no canto
	for i in 7:
		L.P(img, 7 + i, 1 + i, "r0")
		L.P(img, 8 + i, 1 + i, "r2")
		L.P(img, 9 + i, 1 + i, "r1")
	L.P(img, 15, 7, "ink")
	L.P(img, 14, 8, "ink")
	return img

func icon_record() -> Image:
	var img: Image = L.blank(16, 16)
	L.R(img, 0, 3, 16, 11, "ink")
	L.R(img, 1, 4, 14, 9, "br2")
	L.R(img, 1, 4, 14, 1, "br3")
	L.R(img, 1, 12, 14, 1, "br0")
	L.R(img, 5, 6, 9, 5, "pe2")
	L.R(img, 5, 6, 9, 1, "pe3")
	L.R(img, 6, 9, 7, 1, "b3")
	# roseta e as duas fitas
	L.ellipse(img, 3.5, 7.5, 3.5, 3.5, "ink")
	L.ellipse(img, 3.5, 7.5, 2.5, 2.5, "r1")
	L.P(img, 3, 7, "r3")
	L.P(img, 2, 6, "r2")
	L.P(img, 2, 11, "r1"); L.P(img, 2, 12, "r1"); L.P(img, 2, 13, "r0"); L.P(img, 1, 14, "ink"); L.P(img, 2, 14, "r0")
	L.P(img, 4, 11, "r2"); L.P(img, 4, 12, "r1"); L.P(img, 5, 13, "r1"); L.P(img, 5, 14, "ink")
	return img

func icon_habit() -> Image:
	var img: Image = L.blank(16, 16)
	tiny_sheet(img, 2, 0, 13, 16)
	L.R(img, 5, 1, 1, 14, "r2")
	for yv in [4, 8, 12]:
		L.R(img, 6, yv, 7, 1, "b3")
	# espiral
	for yv in [2, 5, 8, 11, 14]:
		L.P(img, 1, yv, "st3")
		L.P(img, 2, yv, "st1")
	# risquinhos do hábito: |||| cortados, a lápis azul
	for x in [7, 9, 11, 13]:
		L.R(img, x, 5, 1, 5, "b1")
	L.line(img, 6, 9, 14, 5, "b0")
	# um traço novo começando embaixo
	L.R(img, 7, 11, 1, 3, "b1")
	return img

# ================================================================ prancha
func crop_box(imgs: Array) -> Rect2i:
	var r := Rect2i()
	var first := true
	for im in imgs:
		var u: Rect2i = (im as Image).get_used_rect()
		if u.size == Vector2i.ZERO:
			continue
		r = u if first else r.merge(u)
		first = false
	return r

func up(img: Image, k: int) -> Image:
	var c := img.duplicate() as Image
	c.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return c

func card_text(c: Image, n: String, sub: String, sub_c: String) -> void:
	# como a UI deve escrever: "ANDAR" pequeno em cima, o número grande no meio (caneta azul b1), sub-linha opcional
	L.text_center(c, "ANDAR", 58, 11, "b1")
	L.text_center(c, n, 58, 20, "b0", 3)
	if sub != "":
		L.text_center(c, sub, 58, 44, sub_c)

func prancha(card: Image, marked: Image, turn: Image, plaque: Image, icons: Dictionary, habit: Image) -> void:
	var cores: Dictionary = CL.carregar(REPO + "/data/escada_cores.json")
	var W := 800
	var H := 520
	var img: Image = L.blank(W, H)
	L.R(img, 0, 0, W, H, "pe1")
	for yv in range(24, H, 12):
		L.R(img, 0, yv, W, 1, "pe0")
	L.R(img, 0, 0, W, 18, "ink")
	L.text(img, "FASE 12A - ESCADA DE PAPEL - AMOSTRA (PLACEHOLDER DE CODIGO)", 6, 6, "pe3")
	# ---- corpos x paletas (esquerda)
	var bodies := [["opp_strong", "BRUTAO DO POSTO (FORTE)"], ["opp_gym_1", "TONHAO DO TATAME (DURO)"], ["opp_mun_3", "MARISOL MARE (EQUILIBRADO)"]]
	var root := REPO + "/assets/sprites/opponents/"
	var x0 := 8
	var y0 := 26
	var cols := ["ORIGINAL", "TINT 1", "TINT 2", "TINT 3", "TINT 4", "TINT 5", "TINT 6"]
	var cw := 66
	for c in 7:
		L.text_center(img, cols[c], x0 + c * cw + cw / 2, y0, "d1")
		if c > 0:
			var t: Dictionary = cores.tints["endless_tint_%d" % c]
			var i := 0
			for slot in ["m0", "m1", "m2", "m3", "a0", "a1", "a2"]:
				var sx := x0 + c * cw + 6 + i * 8 + (4 if i >= 4 else 0)
				L.R(img, sx, y0 + 9, 7, 6, "ink")
				img.fill_rect(Rect2i(sx + 1, y0 + 10, 5, 4), Color.html("#" + t[slot]))
				i += 1
	var ry := y0 + 22
	for b in bodies:
		var oid: String = b[0]
		var src := Image.load_from_file(root + oid + "/" + oid + "_idle.png")
		src.convert(Image.FORMAT_RGBA8)
		var fr: Image = src.get_region(Rect2i(0, 0, 112, 104))
		var vars := [fr]
		for k in range(1, 7):
			vars.append(CL.recolorir(fr, CL.mapa(cores, oid, "endless_tint_%d" % k)))
		var box := crop_box(vars)
		var bd: Dictionary = cores.bodies[oid]
		var note := ""
		if bd.same_as != "":
			note = "   (%s SAIRIA IGUAL: USA %s)" % [String(bd.same_as).replace("endless_tint_", "TINT "), String(bd.instead).replace("endless_tint_", "TINT ")]
		L.R(img, x0, ry - 1, 7 * cw, 10, "pe2")
		var tw: int = L.text(img, b[1], x0 + 2, ry, "d1")
		L.text(img, note, x0 + 2 + tw, ry, "g1")
		ry += 12
		for k in 7:
			var piece: Image = (vars[k] as Image).get_region(box)
			var px := x0 + k * cw + (cw - box.size.x) / 2
			L.R(img, x0 + k * cw + 6, ry + box.size.y, cw - 12, 1, "pe0")
			img.blend_rect(piece, Rect2i(Vector2i.ZERO, piece.get_size()), Vector2i(px, ry))
		ry += box.size.y + 10
	# ---- peças (direita)
	var rx := 480
	L.text(img, "LETREIRO DO ANDAR (FOLHA + TEXTO DA UI)", rx, 26, "d1")
	var c1 := card.duplicate() as Image
	card_text(c1, "12", "", "")
	img.blend_rect(c1, Rect2i(0, 0, CW, CH), Vector2i(rx, 38))
	var c2 := marked.duplicate() as Image
	card_text(c2, "20", "JAMES BLINDADO", "r1")
	img.blend_rect(c2, Rect2i(0, 0, CW, CH), Vector2i(rx + 124, 38))
	L.text(img, "COMUM", rx, 104, "g1")
	L.text(img, "MARCADO (A CADA 10)", rx + 124, 104, "g1")
	L.text(img, "VIRADA DE PAGINA (4 QUADROS, 14 FPS, SEM LOOP)", rx, 118, "d1")
	var c3 := card.duplicate() as Image
	card_text(c3, "13", "", "")
	for k in 4:
		var px := rx + (k % 2) * 124
		var py := 130 + (k / 2) * 68
		img.blend_rect(c3, Rect2i(0, 0, CW, CH), Vector2i(px, py))
		img.blend_rect(turn, Rect2i(k * CW, 0, CW, CH), Vector2i(px, py))
	L.text(img, "PLACA RECORDE DA ESCOLA (1X)", rx, 270, "d1")
	var pl := plaque.duplicate() as Image
	L.text_center(pl, "ATE AQUI: ANDAR 33", 76, 11, "ink")
	img.blend_rect(pl, Rect2i(Vector2i.ZERO, pl.get_size()), Vector2i(rx, 282))
	L.text(img, "ICONES 16X16 (1X E 3X)", rx, 320, "d1")
	var names := ["icon_endless", "icon_endless_marked", "icon_endless_record"]
	var lab := ["ESCADA", "MARCADO", "RECORDE", "COSTUME"]
	for i in 4:
		var ic: Image = habit if i == 3 else icons[names[i]]
		var bx := rx + i * 76
		img.blend_rect(ic, Rect2i(0, 0, 16, 16), Vector2i(bx, 332))
		img.blend_rect(up(ic, 3), Rect2i(0, 0, 48, 48), Vector2i(bx + 20, 332))
		L.text(img, lab[i], bx, 384, "g1")
	L.text(img, "BOTAO NO DOJO (EXEMPLO; LAYOUT E DA UI)", rx, 400, "d1")
	L.R(img, rx, 412, 150, 22, "ink")
	L.R(img, rx + 1, 413, 148, 20, "p0")
	L.R(img, rx + 1, 413, 148, 1, "p1")
	img.blend_rect(icons["icon_endless"], Rect2i(0, 0, 16, 16), Vector2i(rx + 6, 415))
	L.text(img, "ESCADA DE PAPEL", rx + 28, 420, "white")
	var notas := [
		"COR = TROCA EXATA DE PALETA SO NA ROUPA/FAIXAS (DATA/ESCADA_CORES.JSON). PELE, CABELO E CONTORNO NUNCA MUDAM.",
		"6 PALETAS: VERMELHO, AZUL, ROXO, ACO, COURO, PAPEL CRU. SEM VERDE (VISITANTE), SEM PRETO (MESTRE), SEM BRASA DOURADA (CREDOR).",
		"OS 10 CORPOS DA ESCADA TEM AS 26 POSES DO RIG COMUM; A TROCA VALE EM TODAS E NO RETRATO. SEM SANGUE, SEM ARMA.",
	]
	var ny := H - 40
	for n in notas:
		L.text(img, n, 8, ny, "d1")
		ny += 11
	var out := REPO + "/docs/arte/mockups/fase12a_amostra"
	img.save_png(out + ".png")
	up(img, 2).save_png(out + "_x2.png")
