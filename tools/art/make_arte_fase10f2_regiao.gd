extends SceneTree
## Fase 10f2 (Diretor de Arte): a região DOJO no mapa da árvore. PLACEHOLDER gerado por código, 100% original.
## Mesmo padrão do TEMPLO (9c1 + 9c2): ícone 16x16 da região, ícone 9x9 da plaquinha, plaquinha 9-slice 16x13 e ladrilho 32x32.
## Tema: papel com uma roda a lápis (a página em branco do dojo). Nada do sinal do dojo (poste na tábua).
## Paleta: 45 cores + rampa pérola (pe0..pe3), a mesma do dojo. Sem modulate.
##
## Rodar de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10f2_regiao.gd -- <repo> [--no-assets]
## Grava:
##   assets/sprites/dojo/icon_region_dojo.png            (16x16, region_icons.dojo; como temple/icon_region_temple.png)
##   assets/sprites/ui/icon_region_dojo_9.png            (9x9, plaquinha; como ui/icon_region_temple_9.png)
##   assets/sprites/ui/map/ui_map_region_label_dojo.png  (plaquinha 9-slice 16x13)
##   assets/sprites/ui/map/map_tile_dojo_region.png      (ladrilho 32x32: papel quadriculado à noite)
##   docs/arte/mockups/fase10f2_regiao_dojo.png          (prancha 8x, ao lado das outras regiões, na plaquinha e no ladrilho)
##   docs/arte/mockups/fase10f2_rasgo_pontos.png         (os 6 pontos novos do rasgo, quadro 2, sobre o dojo_bg)

const PE_NAMES := ["pe0", "pe1", "pe2", "pe3"]
const PE_HEX := ["c4cbcc", "dadfdc", "eaece6", "f9f8f1"]
## §8.2 do fase10f2-design.md: [x, y, espelhado]
const SPOTS := [[136, 20, 0], [430, 36, 0], [40, 40, 0], [410, 100, 1], [100, 110, 1], [480, 40, 0]]
const R_BOX := Rect2i(214, 110, 48, 48)      # "R" (222-253 x 118-149) + 8 px de folga
const ALVO := Rect2i(273, 150, 98, 142)
const NUMS := Rect2i(330, 85, 96, 81)        # números do clique na amostra (x ~330-425, y ~85-165)
const PILARES := [Rect2i(160, 34, 16, 186), Rect2i(464, 34, 16, 186)]  # medidos no dojo_bg (madeira escura + base)
const CHAO_Y := 222                          # primeira linha do chão de tábuas no canto (medido)
const PAINEL_X := 506                        # a loja fixada cobre a sala de x 506 em diante (fase10f_dojo_sprites.json)
## proposta do Diretor de Arte para o ponto 6 (só se o dono/Designer aceitar trocar): topo da parede, entre o "R" e os números
const ALT_6 := [251, 0, 0]

var L
var R := ""
var NO_ASSETS := false
var PAL := {}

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

func save(img: Image, rel: String) -> void:
	var bad := off_palette(img)
	if bad > 0:
		print("AVISO fora da paleta: ", rel, " = ", bad)
	if not NO_ASSETS:
		img.save_png(R + "assets/sprites/" + rel)
	print("ok ", rel, " ", img.get_size())

func box(img: Image, r: Rect2i, c, t := 1) -> void:
	L.R(img, r.position.x, r.position.y, r.size.x, t, c)
	L.R(img, r.position.x, r.end.y - t, r.size.x, t, c)
	L.R(img, r.position.x, r.position.y, t, r.size.y, c)
	L.R(img, r.end.x - t, r.position.y, t, r.size.y, c)

# ------------------------------------------------------------------ roda a lápis
## traço de grafite em volta de (cx, cy); falta o pedaço [gap0, gap1] (radianos), onde o lápis ainda está.
func pencil_ring(img: Image, cx: float, cy: float, r: float, gap0: float, gap1: float, c_dark: String, c_light: String) -> void:
	var seen := {}
	for i in 360:
		var t := float(i) / 360.0 * TAU
		if t > gap0 and t < gap1:
			continue
		var x := int(floor(cx + cos(t) * r))
		var y := int(floor(cy + sin(t) * r))
		var k := Vector2i(x, y)
		if seen.has(k):
			continue
		seen[k] = true
		# metade de baixo/direita mais forte (o lápis aperta ao voltar), metade de cima mais leve
		P(img, x, y, c_dark if sin(t) > -0.35 else c_light)

# ------------------------------------------------------------------ ícone 16x16
func icon16() -> Image:
	var m: Image = L.blank(16, 16)
	# a folha: pérola, luz no topo, sombra no pé e na direita, orelha dobrada no canto de cima à direita
	L.R(m, 2, 1, 12, 14, "pe3")
	L.R(m, 2, 1, 9, 1, "white")
	L.R(m, 13, 4, 1, 11, "pe1")
	L.R(m, 2, 14, 12, 1, "pe1")
	P(m, 13, 14, "pe0")
	# orelha: tira o canto e dobra para dentro
	for p in [Vector2i(11, 1), Vector2i(12, 1), Vector2i(13, 1), Vector2i(12, 2), Vector2i(13, 2), Vector2i(13, 3)]:
		m.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
	P(m, 11, 2, "pe0")
	P(m, 11, 3, "pe1")
	P(m, 12, 3, "pe0")
	P(m, 10, 1, "pe2")
	# a roda a lápis: círculo 10x10 de traço fino (x 3..12, y 4..13), mais forte embaixo, leve em cima.
	# Falta o pedaço de cima à direita: é onde o lápis está fechando a roda.
	var rows := [[3, 4, 5, 6], [1, 2, 7], [1], [0, 9], [0, 9], [0, 9], [0, 9], [1, 8], [1, 2, 7, 8], [3, 4, 5, 6]]
	for r in rows.size():
		for o in rows[r]:
			P(m, 3 + o, 4 + r, "g1" if r >= 4 else "g2")
	# o lápis deitado na diagonal, ponta no buraco da roda, saindo da folha pelo canto
	P(m, 11, 6, "g0")       # grafite
	P(m, 11, 5, "cream")    # madeira apontada
	P(m, 12, 5, "br3")
	P(m, 12, 4, "y1")       # corpo amarelo (luz em cima, sombra embaixo)
	P(m, 13, 4, "y0")
	P(m, 13, 3, "y1")
	P(m, 14, 3, "y0")
	P(m, 14, 2, "y1")
	P(m, 15, 2, "y0")
	P(m, 15, 1, "st2")      # anel de metal
	P(m, 14, 1, "st3")
	P(m, 15, 0, "r2")       # borracha
	var big: Image = L.blank(18, 18)
	big.blit_rect(m, Rect2i(0, 0, 16, 16), Vector2i(1, 1))
	return L.outlined(big).get_region(Rect2i(2, 2, 16, 16))

# ------------------------------------------------------------------ ícone 9x9 (plaquinha)
func icon9() -> Image:
	var m: Image = L.blank(9, 9)
	L.R(m, 0, 0, 9, 9, "pe3")
	L.R(m, 0, 0, 7, 1, "white")
	L.R(m, 0, 8, 9, 1, "pe1")
	L.R(m, 8, 2, 1, 6, "pe1")
	# orelha
	m.set_pixel(8, 0, Color(0, 0, 0, 0))
	m.set_pixel(7, 0, Color(0, 0, 0, 0))
	m.set_pixel(8, 1, Color(0, 0, 0, 0))
	P(m, 7, 1, "pe0")
	# a roda (círculo 7x7 de traço fino, aberta em cima à direita)
	var ring := [Vector2i(3, 1), Vector2i(4, 1), Vector2i(2, 2), Vector2i(1, 3), Vector2i(1, 4), Vector2i(1, 5),
		Vector2i(2, 6), Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 6), Vector2i(7, 5), Vector2i(7, 4)]
	for p in ring:
		P(m, p.x, p.y, "g1" if p.y >= 4 else "g2")
	# ponta do lápis fechando a roda
	P(m, 6, 2, "g0")
	P(m, 7, 2, "y1")
	return m

# ------------------------------------------------------------------ plaquinha 16x13 (9-slice)
func label() -> Image:
	var lb: Image = L.blank(16, 13)
	L.R(lb, 0, 0, 16, 13, "ink")
	L.R(lb, 1, 1, 14, 11, "d1")
	L.R(lb, 1, 1, 14, 1, "d2")
	# tira da esquerda = a borda da folha (pérola) com a margem azul do caderno
	L.R(lb, 1, 1, 3, 11, "pe1")
	L.R(lb, 1, 1, 3, 1, "pe3")
	L.R(lb, 3, 1, 1, 11, "b2")
	return lb

# ------------------------------------------------------------------ ladrilho 32x32
func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

func tile() -> Image:
	## a página quadriculada à noite: fundo escuro (o mapa é escuro), grade azul apagada de 8 px, grão de grafite
	var t: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			var c := "d1"
			var r := hsh(x, y, 7)
			if r < 0.06:
				c = "d2"
			elif r > 0.992:
				c = "g0"
			if x % 8 == 3 or y % 8 == 3:
				c = "b1" if hsh(x, y, 9) < 0.55 else "b0"
			if (x % 16 == 3 and y % 16 == 3):
				c = "b1"
			P(t, x, y, c)
	return t

# ------------------------------------------------------------------ prancha da região
func board(i16: Image, i9: Image, lb: Image, tl: Image) -> void:
	var b: Image = L.blank(900, 400)
	L.R(b, 0, 0, 900, 400, "d1")
	L.text(b, "REGIAO DOJO: ICONE 16X16, ICONE 9X9, PLAQUINHA E LADRILHO (6X)", 8, 6, "y1", 1)
	var z := 6
	var x := 8
	for rid in ["elite", "lineage"]:
		blend(b, scaled(load_png(R + "assets/sprites/ui/icon_region_%s.png" % rid), z), x, 22)
		L.text(b, rid.to_upper(), x, 22 + 16 * z + 3, "cream", 1)
		x += 16 * z + 10
	blend(b, scaled(load_png(R + "assets/sprites/temple/icon_region_temple.png"), z), x, 22)
	L.text(b, "TEMPLO", x, 22 + 16 * z + 3, "cream", 1)
	x += 16 * z + 10
	L.R(b, x - 4, 18, 16 * z + 8, 16 * z + 8, "y1")
	L.R(b, x - 3, 19, 16 * z + 6, 16 * z + 6, "d1")
	blend(b, scaled(i16, z), x, 22)
	L.text(b, "DOJO (NOVO)", x, 22 + 16 * z + 3, "y1", 1)
	# 9x9
	var y9 := 150
	x = 8
	for p in [["TEMPLO", "ui/icon_region_temple_9.png"], ["LINHAGEM", "ui/icon_region_lineage_9.png"], ["ELITE", "ui/icon_region_elite_9.png"]]:
		blend(b, scaled(load_png(R + "assets/sprites/" + p[1]), z), x, y9)
		L.text(b, p[0], x, y9 + 9 * z + 3, "cream", 1)
		x += 9 * z + 12
	L.R(b, x - 4, y9 - 4, 9 * z + 8, 9 * z + 8, "y1")
	L.R(b, x - 3, y9 - 3, 9 * z + 6, 9 * z + 6, "d1")
	blend(b, scaled(i9, z), x, y9)
	L.text(b, "DOJO 9X9", x, y9 + 9 * z + 3, "y1", 1)
	# ladrilho 2x2 (64x64) em 2x e a plaquinha na frente, como no mapa
	var mapa: Image = L.blank(160, 96)
	for ty in 3:
		for tx in 5:
			blend(mapa, tl, tx * 32, ty * 32)
	var tmp_lb := nine(lb, 21 + L.text_w("DOJO"), 13)
	blend(mapa, tmp_lb, 50, 30)
	blend(mapa, i9, 55, 32)
	L.text(mapa, "DOJO", 67, 33, "white", 1)
	# um nó qualquer para escala (anel cinza 24px)
	L.ring(mapa, 74, 66, 11, 11, 2, "g2")
	L.ellipse(mapa, 74, 66, 9, 9, "d2")
	blend(mapa, i16, 66, 58)
	var tm: Image = L.blank(160, 96)
	var tt := load_png(R + "assets/sprites/ui/map/map_tile_temple_region.png")
	for ty in 3:
		for tx in 5:
			blend(tm, tt, tx * 32, ty * 32)
	var tlb := nine(load_png(R + "assets/sprites/ui/map/ui_map_region_label_temple.png"), 21 + L.text_w("TEMPLO"), 13)
	blend(tm, tlb, 40, 30)
	blend(tm, load_png(R + "assets/sprites/ui/icon_region_temple_9.png"), 45, 32)
	L.text(tm, "TEMPLO", 57, 33, "white", 1)
	L.text(b, "NO MAPA (2X): TEMPLO EM CIMA, DOJO EMBAIXO", 568, 6, "cream", 1)
	blend(b, scaled(tm, 2), 568, 18)
	blend(b, scaled(mapa, 2), 568, 18 + 96 * 2 + 6)
	# plaquinha crua em 6x
	blend(b, scaled(lb, z), 8, 270)
	L.text(b, "PLAQUINHA 16X13 (9-SLICE)", 8, 270 + 13 * z + 3, "cream", 1)
	blend(b, scaled(tl, 3), 160, 270)
	L.text(b, "LADRILHO 32X32 (3X)", 160, 270 + 96 + 3, "cream", 1)
	blend(b, scaled(load_png(R + "assets/sprites/ui/map/map_tile_temple_region.png"), 3), 270, 270)
	L.text(b, "TEMPLO (3X)", 270, 270 + 96 + 3, "cream", 1)
	b.save_png(R + "docs/arte/mockups/fase10f2_regiao_dojo.png")

## 9-slice simples (borda 4 px) para a prévia
func nine(src: Image, w: int, h: int) -> Image:
	var o: Image = L.blank(w, h)
	var sw := src.get_width()
	var sh := src.get_height()
	var e := 4
	for y in h:
		var sy := y if y < e else (sh - (h - y) if y >= h - e else e + (y - e) % (sh - 2 * e))
		for x in w:
			var sx := x if x < e else (sw - (w - x) if x >= w - e else e + (x - e) % (sw - 2 * e))
			o.set_pixel(x, y, src.get_pixel(sx, sy))
	return o

# ------------------------------------------------------------------ rasgo: os 6 pontos
func tear_check() -> void:
	var bg := load_png(R + "assets/sprites/dojo/dojo_bg.png")
	var sheet := load_png(R + "assets/sprites/dojo/dojo_tear.png")
	var f2: Image = sheet.get_region(Rect2i(120, 0, 120, 120))   # quadro 2 (aberto)
	var W := 640
	var H := 360
	var lista: Array = SPOTS.duplicate()
	lista.append(ALT_6)
	var b: Image = L.blank(W * 3 + 16, 24 + (H + 30) * 3)
	L.R(b, 0, 0, b.get_width(), b.get_height(), "d1")
	L.text(b, "RASGO DO CRITICO: OS 6 PONTOS NOVOS (QUADRO 2, ABERTO) SOBRE O DOJO_BG. VERMELHO = CAIXA DO R (+8). AMARELO = ALVO. AZUL = NUMEROS. VERDE = RETANGULO DA LINHA. ROXO = BORDA DA LOJA FIXADA (X 506).", 8, 6, "y1", 1)
	for i in lista.size():
		var s: Array = lista[i]
		var flip := int(s[2]) != 0
		var fr: Image = f2.duplicate()
		if flip:
			fr.flip_x()
		var pos := Vector2i(int(s[0]), int(s[1]))
		var rr := Rect2i(pos + Vector2i(45 if flip else 14, 14), Vector2i(62, 92))
		var img: Image = bg.duplicate()
		blend(img, fr, pos.x, pos.y)
		# medidas
		var lin_on_pilar := 0
		var lin_total := 0
		var lin_max_y := 0
		var lin_wood := 0
		var lin_painel := 0
		for y in 120:
			for x in 120:
				if fr.get_pixel(x, y).a <= 0.0:
					continue
				var gx := pos.x + x
				var gy := pos.y + y
				lin_total += 1
				lin_max_y = maxi(lin_max_y, gy)
				if gx >= PAINEL_X:
					lin_painel += 1
				for pr in PILARES:
					if (pr as Rect2i).has_point(Vector2i(gx, gy)):
						lin_on_pilar += 1
				if gx >= 0 and gy >= 0 and gx < W and gy < H:
					var c := bg.get_pixel(gx, gy)
					if c.r > c.b + 0.12:
						lin_wood += 1
		var ok_r := not rr.intersects(R_BOX)
		var ok_a := not rr.intersects(ALVO)
		var ok_n := not rr.intersects(NUMS)
		var ok_c := lin_max_y < CHAO_Y
		var ok_t := rr.position.y >= 18   # abaixo da faixa do HUD
		var nome := "ponto %d" % (i + 1) if i < SPOTS.size() else "alternativa 6"
		print("%s %s ret=%s R:%s alvo:%s nums:%s chao:%s (ultima linha y=%d) pilar:%d/%d px madeira:%d px sob a loja fixada:%d px (%d%%)" % [
			nome, str(s), str(rr), ok_r, ok_a, ok_n, ok_c, lin_max_y, lin_on_pilar, lin_total, lin_wood, lin_painel, 100 * lin_painel / lin_total])
		L.R(img, PAINEL_X, 0, 1, H, "p2")
		box(img, R_BOX, "r2")
		box(img, ALVO, "y1")
		box(img, NUMS, "b2")
		box(img, rr, "gr2")
		var cx := 8 + (i % 3) * (W + 0)
		var cy := 24 + (i / 3) * (H + 30)
		b.blit_rect(img, Rect2i(0, 0, W, H), Vector2i(cx - (i % 3) * 4, cy))
		var tag := "%s [%d,%d,%d]  R %s  ALVO %s  NUM %s  CHAO %s  SOB A LOJA FIXADA %d%%" % [nome.to_upper(), s[0], s[1], s[2],
			"OK" if ok_r else "CRUZA", "OK" if ok_a else "CRUZA", "OK" if ok_n else "CRUZA", "OK" if ok_c else "CRUZA", 100 * lin_painel / lin_total]
		var bom := ok_r and ok_a and ok_n and ok_c and lin_painel * 5 < lin_total
		L.text(b, tag, cx - (i % 3) * 4, cy + H + 4, "y1" if bom else "r3", 1)
	b.save_png(R + "docs/arte/mockups/fase10f2_rasgo_pontos.png")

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
	var i16 := icon16()
	var i9 := icon9()
	var lb := label()
	var tl := tile()
	save(i16, "dojo/icon_region_dojo.png")
	save(i9, "ui/icon_region_dojo_9.png")
	save(lb, "ui/map/ui_map_region_label_dojo.png")
	save(tl, "ui/map/map_tile_dojo_region.png")
	board(i16, i9, lb, tl)
	tear_check()
	quit()
