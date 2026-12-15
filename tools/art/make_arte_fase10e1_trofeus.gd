extends SceneTree
## Fase 10e1 (Artista de Personagens): os troféus do MESTRE IMPOSSÍVEL "O VIGIA E A SOMBRA" (design 10e1 §6 e §12.3:
## troféu mestre_lantern, sprites trophy_mestre e trophy_mestre_rare). Mesmo padrão e acabamento dos troféus do urso e da
## PRENSA (tools/art/make_arte_fase10d2_trofeus.gd): pedestal de madeira com plaquinha, peça dourada deitada em diagonal
## sobre pinos de latão, contorno ink de 1 px, luz de cima/esquerda; o raro ganha halo pontilhado, brilhinhos e plaquinha
## dourada.
##
## Grava (1x, paleta de 45, sem alfa parcial, sem modulate; 44x30, pivô (22,29), o mesmo tamanho dos outros troféus):
##   assets/sprites/chave_mundial/trophy_mestre.png        A LANTERNA DO VIGIA, DOURADA (apagada: vidro escuro)
##   assets/sprites/chave_mundial/trophy_mestre_rare.png   A LANTERNA ACESA, com a SOMBRA LILÁS pintada no corpo (o raro)
##   docs/arte/mockups/fase10e1_trofeus.png                prancha: os dois em 1x e 3x, ao lado dos troféus da PRENSA
##
## A lanterna: cabeça larga com a lente na frente (à esquerda, em cima), o cone que estreita, o corpo com o grip de
## anéis, o botão e a tampa do fundo.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10e1_trofeus.gd -- <repo> [<saida>]

const OUT := "assets/sprites/chave_mundial/"
const GOLD := ["br1", "br2", "br3", "y0", "y1", "y2"]   # escuro -> brilho

var L
var R := ""
var S := ""

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func bayer(x: int, y: int) -> float:
	return (float(L.BAYER[y & 3][x & 3]) + 0.5) / 16.0 - 0.5

func P(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, L.col(c))

func cn(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func contorno(im: Image, c := "ink") -> void:
	var w := im.get_width()
	var h := im.get_height()
	var marca := []
	for y in h:
		for x in w:
			if im.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and im.get_pixel(q.x, q.y).a > 0.0:
					marca.append(Vector2i(x, y))
					break
	for p in marca:
		im.set_pixelv(p, L.col(c))

func paleta_ok(im: Image, nome: String) -> int:
	var ruins := 0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.a < 1.0 or cn(c) == "" or cn(c) in ["f0", "f1", "f2"]:
				ruins += 1
	if ruins > 0:
		print("ERRO paleta/alfa em ", nome, ": ", ruins, " px")
	return ruins

# ================================================================================================ a lanterna
## eixo: da lente (A, em cima à esquerda) ao fundo (B, embaixo à direita). Raio por trecho (t = px a partir da lente).
var A := Vector2(7.0, 9.0)
var B := Vector2(38.0, 17.0)
const T_HEAD := 7.0      # cabeça cheia
const T_CONE := 11.0     # cone até o corpo
const T_TAIL := 28.5     # começa a tampa do fundo
const R_HEAD := 5.6
const R_BODY := 3.4
const R_TAIL := 3.9

func raio(t: float) -> float:
	if t < T_HEAD:
		return R_HEAD
	if t < T_CONE:
		return lerpf(R_HEAD, R_BODY, (t - T_HEAD) / (T_CONE - T_HEAD))
	if t < T_TAIL:
		return R_BODY
	return R_TAIL

func lanterna(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	var d := (B - A)
	var ln := d.length()
	var u := d / ln
	var n := u.orthogonal()          # aponta para cima/direita: s < 0 = lado de cima (luz)
	if n.y > 0:
		n = -n
	for y in 30:
		for x in 44:
			var p := Vector2(x + 0.5, y + 0.5) - A
			var t := p.dot(u)
			var s := p.dot(n)       # s > 0 = lado de cima
			if t < 0.0 or t > ln:
				continue
			var r := raio(t)
			if absf(s) > r:
				continue
			# volume: luz em cima, reflexo forte numa faixa perto do alto, sombra embaixo
			var v := 0.5 + 0.42 * (s / r)
			if s / r > 0.35 and s / r < 0.7:
				v += 0.22
			v += bayer(x, y) * 0.05
			var k := clampi(int(v * GOLD.size()), 0, GOLD.size() - 1)
			var c: String = GOLD[k]
			# divisões: aro da lente, fim do cone, grip de anéis, tampa do fundo
			if absf(t - 1.6) < 0.5 or absf(t - T_CONE) < 0.5 or absf(t - T_TAIL) < 0.5:
				c = "br1" if s / r < 0.3 else "br2"
			elif t > T_CONE + 2.0 and t < T_CONE + 11.0 and int(floor(t - T_CONE)) % 3 == 0:
				c = GOLD[maxi(k - 2, 0)]
			im.set_pixel(x, y, L.col(c))
	# a lente: a face da frente vista de lado (elipse fina na ponta da cabeça)
	for y in 30:
		for x in 44:
			var p := Vector2(x + 0.5, y + 0.5) - A
			var t := p.dot(u)
			var s := p.dot(n)
			var e := pow((t - 0.2) / 1.6, 2.0) + pow(s / (R_HEAD - 0.6), 2.0)
			if e <= 1.0:
				if rare:
					P(im, x, y, "white" if e < 0.35 else ("y2" if e < 0.75 else "y1"))
				else:
					P(im, x, y, "st1" if s > 1.2 else ("st0" if s > -1.5 else "b0"))
	if not rare:
		# reflexo do vidro apagado
		var g := A + n * 2.0 + u * 0.2
		P(im, int(g.x), int(g.y), "st3")
	# botão no corpo (de cima) e a argola da alça no fundo
	var bt := A + u * 16.0 + n * (R_BODY + 0.4)
	P(im, int(bt.x), int(bt.y), "y1")
	P(im, int(bt.x) + 1, int(bt.y), "br2")
	# a tampa do fundo: a face da tampa, mais escura (o fundo fica na sombra)
	for y in 30:
		for x in 44:
			var p2 := Vector2(x + 0.5, y + 0.5) - A
			var t2 := p2.dot(u)
			var s2 := p2.dot(n)
			if t2 > ln - 1.2 and t2 <= ln and absf(s2) <= R_TAIL - 0.5:
				P(im, x, y, "br2" if s2 > 0.5 else "br1")
	if rare:
		# a SOMBRA LILÁS pintada no corpo: o vigia de quepe, 7 px, de pé, em lilás com borda clara
		var fig := [
			".pp.",
			"pppp",
			".PP.",
			"PPPP",
			".PP.",
			".PP.",
			"P..P",
		]
		var base := A + u * 19.0 + n * 2.6
		for r in fig.size():
			for ci in (fig[r] as String).length():
				var ch := (fig[r] as String)[ci]
				if ch == ".":
					continue
				P(im, int(base.x) + ci - 1, int(base.y) + r - 3, "p2" if ch == "p" else "p1")
	return im

func trofeu(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	# pedestal de madeira com plaquinha (o mesmo dos outros troféus)
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	# dois pinos de latão (suporte de museu): um sob a cabeça e um sob o fundo
	var pino: Image = L.blank(44, 30)
	L.R(pino, 10, 15, 2, 8, "y0")
	L.R(pino, 10, 15, 1, 8, "y1")
	L.R(pino, 32, 20, 2, 3, "y0")
	L.R(pino, 32, 20, 1, 3, "y1")
	contorno(pino)
	blit(im, pino, 0, 0)
	var lay := lanterna(rare)
	contorno(lay)
	blit(im, lay, 0, 0)
	if rare:
		# a luz: facho curto saindo da lente para a esquerda/cima, pontilhado, e o halo dos raros
		for k in 12:
			var dv := Vector2.from_angle(PI + 0.45 + (float(k % 4) - 1.5) * 0.18)
			var q := A + dv * (3.0 + float(k / 4) * 2.0)
			if q.x >= 0 and q.y >= 0 and im.get_pixel(int(q.x), int(q.y)).a == 0.0:
				P(im, int(q.x), int(q.y), "y2" if k < 4 else "y1")
		for y in range(1, 23):
			for x in 44:
				var e := Vector2((x - 22.0) / 21.0, (y - 12.0) / 11.0).length()
				if e > 0.88 and e < 1.12 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < -0.1:
					P(im, x, y, "y0")
		for q in [[22, 3], [39, 9], [3, 19], [28, 21]]:
			P(im, q[0], q[1] - 1, "y1")
			P(im, q[0] - 1, q[1], "y1")
			P(im, q[0] + 1, q[1], "y1")
			P(im, q[0], q[1] + 1, "y1")
			P(im, q[0], q[1], "white")
	else:
		P(im, 20, 9, "white")   # um brilho só no dourado
	return im

# ================================================================================================ prancha
func zoom(im: Image, k: int) -> Image:
	var s: Image = im.duplicate()
	s.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func nicho(t: Image) -> Image:
	var ni: Image = L.blank(64, 38)
	ni.fill(L.col("br0"))
	L.R(ni, 1, 1, 62, 36, "d1")
	blit(ni, t, 10, 7)
	return ni

func carrega(rel: String) -> Image:
	if not FileAccess.file_exists(R + rel):
		return L.blank(44, 30)
	var im := Image.load_from_file(R + rel)
	im.convert(Image.FORMAT_RGBA8)
	return im

func prancha(tro: Array) -> Image:
	var W := 760
	var im: Image = L.blank(W, 420)
	im.fill(L.col("d1"))
	L.text(im, "FASE 10E1 - TROFEUS DO VIGIA (44X30, PIVO 22,29)", 12, 8, "y1", 2)
	L.text(im, "PALETA DE 45, SEM ALFA PARCIAL, SEM MODULATE. NICHO = TAMANHO REAL (1X) NA PRATELEIRA; AO LADO, 3X.", 12, 28, "g3")
	var cib := [carrega(OUT + "trophy_cib.png"), carrega(OUT + "trophy_cib_rare.png")]
	var linhas := [
		["A LANTERNA DO VIGIA (COMUM)", tro[0], "PARAFUSO DA PRENSA (COMUM)", cib[0]],
		["A LANTERNA ACESA + A SOMBRA LILAS (RARO)", tro[1], "PARAFUSO ASSINADO (PRENSA, RARO)", cib[1]],
	]
	var y := 48
	for ln in linhas:
		var x := 12
		for j in [0, 2]:
			L.text(im, ln[j], x, y, "cream")
			var t: Image = ln[j + 1]
			blit(im, nicho(t), x, y + 12)
			L.R(im, x + 72, y + 12, 44 * 3 + 4, 30 * 3 + 4, "br0")
			L.R(im, x + 73, y + 13, 44 * 3 + 2, 30 * 3 + 2, "d1")
			blit(im, zoom(t, 3), x + 74, y + 14)
			x += 380
		y += 120
	L.text(im, "NA PRATELEIRA (1X): URSO, PRENSA, VIGIA (COMUNS) E VIGIA RARO", 12, y, "y1")
	var sh: Image = L.blank(4 * 52 + 8, 40)
	sh.fill(L.col("br0"))
	L.R(sh, 1, 1, sh.get_width() - 2, 32, "d2")
	L.R(sh, 0, 33, sh.get_width(), 3, "br2")
	L.R(sh, 0, 36, sh.get_width(), 1, "br1")
	var ord := [carrega(OUT + "trophy_secret_perna.png"), cib[0], tro[0], tro[1]]
	for i in 4:
		blit(sh, ord[i], 6 + i * 52, 3)
	blit(im, sh, 12, y + 12)
	blit(im, zoom(sh, 2), 12 + sh.get_width() + 20, y + 12)
	y += 12 + 80 + 8
	return im.get_region(Rect2i(0, 0, W, y))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	S = R
	if args.size() > 1:
		S = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var tro := [trofeu(false), trofeu(true)]
	var nomes := ["trophy_mestre.png", "trophy_mestre_rare.png"]
	DirAccess.make_dir_recursive_absolute(S + OUT)
	for i in 2:
		paleta_ok(tro[i], nomes[i])
		tro[i].save_png(S + OUT + nomes[i])
		print("gravado ", OUT + nomes[i], " ", tro[i].get_size())
	DirAccess.make_dir_recursive_absolute(S + "docs/arte/mockups/")
	var pr := prancha(tro)
	paleta_ok(pr, "prancha")
	pr.save_png(S + "docs/arte/mockups/fase10e1_trofeus.png")
	print("ok prancha ", pr.get_size())
	quit()
