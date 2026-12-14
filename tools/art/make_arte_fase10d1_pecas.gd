extends SceneTree
## Fase 10d1 (Diretor de Arte): as peças do TORNEIO DO NÃO CONSTA (storyboard docs/fases/fase10d1-storyboard.md §8.2).
## AMOSTRA para o dono aprovar: nada aqui está no manifest. Estilo e acabamento do hangar B e do urso v2.
##
## Grava (tudo 1x, paleta de 45, sem alfa parcial, sem modulate; folhas = quadros lado a lado, da esquerda para a direita):
##   assets/sprites/chave_mundial/hangar/hangar_bench.png            6 quadros 72x40: inteiro, quebra_a, quebra_b, destrocos, destrocos_2, destrocos_3
##   assets/sprites/temple/temple_obj_envelope_<hora>.png            2 quadros 13x10 (quieto, brilho) por hora, por cima da mala
##   assets/sprites/chave_mundial/pano/sheet_cover_urso_alto.png     6 quadros 176x144 (os da 10c2) no urso EM PÉ
##   assets/sprites/chave_mundial/pano/sheet_cover_urso_baixo.png    6 quadros 176x144 no urso DE 4
##   assets/sprites/chave_mundial/secreto/fx_urso_paw_trail.png      3 quadros 176x144: rastro da patada (pivô = pivô do urso)
##   assets/sprites/chave_mundial/secreto/fx_urso_claw.png           3 quadros 28x20: riscos do arranhão (pivô = hit_point)
##   assets/sprites/chave_mundial/secreto/fx_urso_dust.png           4 quadros 32x14: poeira das patas (desce, banco, K.O.)
##   assets/sprites/chave_mundial/secreto/fx_open_glint.png          3 quadros 9x9: brilho do número dourado (janela aberta)
##   assets/sprites/ui/icon_urso_stand.png                           16x16: ícone do aviso EM PÉ!
##   assets/sprites/chave_mundial/trophy_secret_perna.png / _rare    44x30: PERNA DE BANCO DOURADA (comum e ASSINADA)
##   tools/art/fase10d1_pecas.json                                   registro para o UI/UX (NÃO está no manifest)
##   docs/arte/mockups/fase10d1_pecas_amostra.png                    prancha das peças (1x e ampliadas)
##   docs/arte/mockups/fase10d1_pecas_em_cena.png                    as peças no hangar e no templo
##
## Lê (só leitura) as folhas do urso do Artista de Personagens (assets/sprites/opponents/opp_sec_urso/) para vestir o pano no
## corpo dele e para as cenas da prancha.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10d1_pecas.gd -- <repo> [--no-assets]

var L
var TL
var R := ""
var NO_ASSETS := false
var pecas := {}
var _cache := {}

const URSO := "assets/sprites/opponents/opp_sec_urso/"
const UFW := 176
const UFH := 144
const UPIV := Vector2i(95, 138)
const OUT_HANGAR := "assets/sprites/chave_mundial/hangar/"
const OUT_PANO := "assets/sprites/chave_mundial/pano/"
const OUT_SEC := "assets/sprites/chave_mundial/secreto/"
const OUT_TEMPLE := "assets/sprites/temple/"
const OUT_UI := "assets/sprites/ui/"
const OUT_TROPHY := "assets/sprites/chave_mundial/"

# banco: quadro 72x40, pivô (36,37) = chão no meio do banco. O assento fica 15 px acima do chão (o traseiro do bench_sit do
# Artista fica em y=123 do quadro dele = 15 px acima do pivô) e o meio do assento 32 px à direita do pivô do urso.
const BW := 72
const BH := 40
const BPIV := Vector2i(36, 37)
const BEAR_DX := -32
const BENCH_FRAMES := ["inteiro", "quebra_a", "quebra_b", "destrocos", "destrocos_2", "destrocos_3"]

const WOOD := ["br0", "br1", "br2", "br3", "y0"]
const GOLD := ["br2", "br3", "y0", "y1", "y2"]

# pano (cores e barra da 10c2)
const C_INK := "ink"
const C_BASE := "d1"
const C_FOLD := "d2"
const C_CREST := "g0"
const C_RIM := "g1"
const C_STENCIL := "g2"
const HEM := ["r0", "r1", "r2", "r3"]
const COVER_FRAMES := ["cai", "mexe_a", "mexe_b", "afunda", "levanta", "sombra"]
const GATO := ["X.....X", "XX...XX", "XXXXXXX", "X.XXX.X", "XXXXXXX", ".XXXXX."]
const GATO_P := ["X...X", "XXXXX", "X.X.X", ".XXX."]

const HORAS := ["dawn", "morning", "noon", "afternoon", "sunset", "night"]
const SUITCASE_POS := Vector2i(7, 159)
const ENV_OFF := Vector2i(7, -7)   # canto do envelope em relação ao canto da mala
const ENV_W := 13
const ENV_H := 10

# ================================================================================================ util
func png(rel: String) -> Image:
	if _cache.has(rel):
		return _cache[rel]
	var im: Image = null
	if FileAccess.file_exists(R + rel):
		im = Image.load_from_file(R + rel)
		im.convert(Image.FORMAT_RGBA8)
	_cache[rel] = im
	return im

func ufr(nome: String, i: int) -> Image:
	var s := png(URSO + nome + ".png")
	if s == null:
		print("AVISO falta ", nome)
		return L.blank(UFW, UFH)
	return s.get_region(Rect2i(i * UFW, 0, UFW, UFH))

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func bayer(x: int, y: int) -> float:
	return (float(L.BAYER[y & 3][x & 3]) + 0.5) / 16.0 - 0.5

func hsh(x: int, y: int, s: int) -> float:
	var h := (x * 374761393 + y * 668265263 + s * 2147483647) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h % 10007) / 10007.0

func cn(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func vazio(im: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or im.get_pixel(x, y).a == 0.0

func cheio(im: Image, x: int, y: int) -> bool:
	return not vazio(im, x, y)

func P(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, L.col(c))

## Contorno de 1 px (4 vizinhos) no próprio quadro.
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

## Camada própria com contorno, colada por cima (separa as peças umas das outras com a linha ink).
func peca(dst: Image, lay: Image) -> void:
	var o: Image = lay.duplicate()
	if MAT == "tinta":
		descasca(o, 77, 0.955)
	contorno(o)
	blit(dst, o, 0, 0)

func tinge(im: Image, x: int, y: int, c: String) -> void:
	if cheio(im, x, y) and not (cn(im.get_pixel(x, y)) in HEM):
		im.set_pixel(x, y, L.col(c))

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

func folha(frames: Array) -> Image:
	var f0: Image = frames[0]
	var s: Image = L.blank(f0.get_width() * frames.size(), f0.get_height())
	for i in frames.size():
		blit(s, frames[i], i * f0.get_width(), 0)
	return s

func salva(im: Image, rel: String) -> void:
	paleta_ok(im, rel)
	if NO_ASSETS and rel.begins_with("assets/"):
		return
	DirAccess.make_dir_recursive_absolute((R + rel).get_base_dir())
	im.save_png(R + rel)
	print("gravado ", rel, " ", im.get_size())

func registra(id: String, rel: String, fw: int, fh: int, n: int, piv: Vector2i, fps: float, note: String, extra := {}) -> void:
	var d := {"file": "res://" + rel, "frame_size": [fw, fh], "frames": n, "pivot": [piv.x, piv.y], "fps": fps, "note": note}
	for k in extra:
		d[k] = extra[k]
	pecas[id] = d

# ================================================================================================ madeira torneada
## Perfil da perna torneada (t = 0 no topo/espiga, 1 no pé): largura relativa.
func perfil(t: float) -> float:
	if t < 0.17:
		return 1.0
	if t < 0.21:
		return 0.68
	if t < 0.29:
		return 1.08
	if t < 0.34:
		return 0.70
	if t < 0.70:
		return 0.78 + 0.26 * sin(PI * (t - 0.34) / 0.36)
	if t < 0.85:
		return lerpf(0.74, 0.62, (t - 0.70) / 0.15)
	if t < 0.91:
		return 0.80
	return 0.60

## Perna torneada de a (topo) até b (pé), largura w. ramp = 5 nomes, escuro -> brilho. Luz de cima/esquerda.
## quebrada = o topo é lascado (a espiga arrancada). Desenha SEM contorno.
func perna(im: Image, a: Vector2, b: Vector2, w: float, ramp: Array, quebrada := false, seed := 0) -> void:
	var d := b - a
	var ln := d.length()
	var u := d / ln
	var n := Vector2(-u.y, u.x)
	# lado claro = o lado da normal que aponta para cima/esquerda
	var luz := Vector2(-0.6, -0.8)
	var sgn := 1.0 if n.dot(luz) > 0.0 else -1.0
	var x0 := int(floor(minf(a.x, b.x) - w))
	var x1 := int(ceil(maxf(a.x, b.x) + w))
	var y0 := int(floor(minf(a.y, b.y) - w))
	var y1 := int(ceil(maxf(a.y, b.y) + w))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5) - a
			var t := p.dot(u) / ln
			if t < 0.0 or t > 1.0:
				continue
			var s := p.dot(n)
			var hw := w * 0.5 * perfil(t)
			if quebrada and t < 0.10:
				# lascas: a ponta é um serrilhado de dentes
				var dente := hsh(int(s * 2.0 + 20.0), 0, seed + 3)
				if t * ln < dente * 3.0:
					continue
			if absf(s) > hw:
				continue
			var k := (s / hw) * sgn   # 1 = lado da luz
			var c: String = ramp[2]
			if k > 0.55:
				c = ramp[4]
			elif k > 0.1:
				c = ramp[3]
			elif k < -0.55:
				c = ramp[0]
			elif k < -0.15:
				c = ramp[1]
			# sulcos dos anéis: linha escura nas viradas do perfil
			for tt in [0.17, 0.21, 0.29, 0.34, 0.85, 0.91]:
				if absf(t - tt) * ln < 0.5 and k < 0.5:
					c = ramp[1] if k > -0.2 else ramp[0]
			P(im, x, y, c if (quebrada and t < 0.13) else mc(c))

## Tábua inclinada (assento ou metade dele): borda de cima de a até b, espessura th para baixo, topo visto de cima com
## `topo` px. quebra_a / quebra_b = a ponta de a / de b é lascada.
func tabua(im: Image, a: Vector2, b: Vector2, th: int, topo: int, quebra_a := false, quebra_b := false, seed := 0) -> void:
	var xa := int(round(minf(a.x, b.x)))
	var xb := int(round(maxf(a.x, b.x)))
	var esq := a if a.x <= b.x else b
	var dir := b if a.x <= b.x else a
	var qe := quebra_a if a.x <= b.x else quebra_b
	var qd := quebra_b if a.x <= b.x else quebra_a
	for x in range(xa, xb + 1):
		var t := 0.0 if xb == xa else float(x - xa) / float(xb - xa)
		var yt := int(round(lerpf(esq.y, dir.y, t)))
		var cut_top := 0
		var cut_bot := 0
		if qe and x - xa < 4:
			cut_top = int(hsh(x, 1, seed) * 3.0) if x - xa < 3 else 0
			cut_bot = int(hsh(x, 2, seed) * 3.0)
		if qd and xb - x < 4:
			cut_top = int(hsh(x, 3, seed) * 3.0) if xb - x < 3 else 0
			cut_bot = int(hsh(x, 4, seed) * 3.0)
		for j in range(cut_top, topo + th - cut_bot):
			var y := yt - topo + j
			var c := "br2"
			if j < topo:
				c = "br3" if j == 0 else ("br3" if hsh(x, y, seed + 9) > 0.25 else "br2")
				if j == 0 and hsh(x, 0, seed + 5) > 0.7:
					c = "y0"
			else:
				var jj := j - topo
				c = "br2"
				if jj == th - 1:
					c = "br1"
				elif jj == 0:
					c = "br1" if hsh(x, 7, seed) > 0.8 else "br2"
				# veio da madeira
				if jj > 0 and jj < th - 1 and hsh(x / 3, jj, seed + 11) > 0.78:
					c = "br1"
			var cru := (qe and x - xa < 3) or (qd and xb - x < 3)
			P(im, x, y, c if cru else mc(c))
	# nó escuro e prego
	var nx := int(lerpf(float(xa), float(xb), 0.3 + hsh(1, 1, seed) * 0.4))
	var nt := 0.0 if xb == xa else float(nx - xa) / float(xb - xa)
	var ny := int(round(lerpf(esq.y, dir.y, nt))) + 1
	if cheio(im, nx, ny) and cheio(im, nx + 1, ny):
		P(im, nx, ny, mc("br0"))
		P(im, nx + 1, ny, mc("br1"))

## Material: "madeira" (troféu, cru) ou "tinta" (o banco: verde velho, descascado, com a madeira aparecendo nas lascas).
var MAT := "madeira"
var SLOPE := 6.0
const TINTA := {"br0": "d2", "br1": "gr0", "br2": "gr1", "br3": "gr2", "y0": "gr3"}

func mc(c: String) -> String:
	if MAT == "tinta" and TINTA.has(c):
		return TINTA[c]
	return c

## Tinta descascada: alguns pixels de tinta viram madeira (lascas na quina e no meio).
func descasca(im: Image, seed: int, taxa := 0.9) -> void:
	for y in im.get_height():
		for x in im.get_width():
			var c := cn(im.get_pixel(x, y))
			if not (c in ["gr1", "gr2", "gr3"]):
				continue
			var borda := vazio(im, x, y - 1) or vazio(im, x - 1, y)
			var lim := taxa - (0.05 if borda else 0.0)
			if hsh(x, y, seed) > lim:
				im.set_pixel(x, y, L.col("br3" if c != "gr1" else "br2"))
				if hsh(x + 1, y, seed) > 0.5 and cn(im.get_pixel(mini(x + 1, im.get_width() - 1), y)) in ["gr1", "gr2"]:
					im.set_pixel(mini(x + 1, im.get_width() - 1), y, L.col("br2"))

func lasca(im: Image, x: int, y: int, ang: int) -> void:
	# farpa de 2-3 px clara com ponta escura
	var dirs := [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(1, 1)]
	var d: Vector2i = dirs[ang % dirs.size()]
	P(im, x, y, "br3")
	P(im, x + d.x, y + d.y, "y0" if ang % 2 == 0 else "br3")
	P(im, x + 2 * d.x, y + 2 * d.y, "br1")

func sombra_chao(im: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var e := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length()
			if e <= 1.0 and (e < 0.6 or bayer(x, y) < 0.5 - (e - 0.6) * 1.6):
				P(im, x, y, "ink")

## 10d1 B6: a ponta QUEBRADA de uma peça mostra a madeira crua (sem tinta): os pixels cheios perto de c viram madeira
## clara com veio, e alguns somem (o serrilhado da quebra). Pinta na camada, antes do contorno.
func quebra_crua(im: Image, c: Vector2, r: float, seed: int) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			if vazio(im, x, y):
				continue
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d > r:
				continue
			if d > r - 1.2 and hsh(x, y, seed + 1) < 0.30:
				continue
			var cc := "br3"
			if hsh(x, y, seed) > 0.62:
				cc = "y0"
			elif hsh(x, y, seed + 2) > 0.72:
				cc = "br2"
			if vazio(im, x, y + 1):
				cc = "br1"
			P(im, x, y, cc)
	# o serrilhado: tira 1-2 px soltos da borda da quebra
	for k in 3:
		var dx := int(round((hsh(k, 0, seed + 3) - 0.5) * r * 2.0))
		var dy := int(round((hsh(k, 1, seed + 3) - 0.5) * r * 2.0))
		var x := int(c.x) + dx
		var y := int(c.y) + dy
		if cheio(im, x, y) and (vazio(im, x - 1, y) or vazio(im, x + 1, y) or vazio(im, x, y - 1)):
			im.set_pixel(x, y, Color(0, 0, 0, 0))

# ================================================================================================ banco do córner
func bench_frame(q: String) -> Image:
	MAT = "tinta"
	var im: Image = L.blank(BW, BH)
	var fy := BPIV.y            # chão
	var cx := BPIV.x
	var sx0 := cx - 26          # assento: 53 px
	var sx1 := cx + 26
	var seat := fy - 15         # linha de cima do assento (onde senta)
	var DARK := ["ink", "br0", "br1", "br1", "br2"]
	match q:
		"inteiro":
			sombra_chao(im, cx, fy + 0.5, 29, 1.6)
			var back: Image = L.blank(BW, BH)
			perna(back, Vector2(sx0 + 9, seat + 3), Vector2(sx0 + 9, fy - 2), 4.0, DARK)
			perna(back, Vector2(sx1 - 6, seat + 3), Vector2(sx1 - 6, fy - 2), 4.0, DARK)
			peca(im, back)
			var tr: Image = L.blank(BW, BH)
			L.R(tr, sx0 + 6, fy - 8, sx1 - sx0 - 10, 2, "br1")
			L.R(tr, sx0 + 6, fy - 8, sx1 - sx0 - 10, 1, "br2")
			peca(im, tr)
			var fr: Image = L.blank(BW, BH)
			perna(fr, Vector2(sx0 + 4, seat + 3), Vector2(sx0 + 4, fy), 5.6, WOOD)
			perna(fr, Vector2(sx1 - 3, seat + 3), Vector2(sx1 - 3, fy), 5.6, WOOD)
			peca(im, fr)
			var s: Image = L.blank(BW, BH)
			tabua(s, Vector2(sx0, seat), Vector2(sx1, seat), 4, 3, false, false, 21)
			for y in range(seat - 2, seat + 4):
				P(s, sx0, y, mc("br1") if (y % 2) == 0 else mc("br2"))
			for px in [sx0 + 4, sx1 - 3]:
				P(s, px, seat + 1, "st3")
			for k in 3:
				P(s, cx + 6 + k, seat - 1 - k / 2, "br1")
			peca(im, s)
		"quebra_a":
			sombra_chao(im, cx, fy + 0.5, 30, 1.6)
			var back2: Image = L.blank(BW, BH)
			perna(back2, Vector2(sx0 + 10, seat + 4), Vector2(sx0 + 6, fy - 2), 4.0, DARK)
			perna(back2, Vector2(sx1 - 7, seat + 4), Vector2(sx1 - 3, fy - 2), 4.0, DARK)
			peca(im, back2)
			var tr2: Image = L.blank(BW, BH)
			L.line(tr2, sx0 + 6, fy - 8, cx - 1, fy - 5, "br1")
			L.line(tr2, cx + 2, fy - 5, sx1 - 4, fy - 9, "br1")
			peca(im, tr2)
			var fr2: Image = L.blank(BW, BH)
			perna(fr2, Vector2(sx0 + 5, seat + 5), Vector2(sx0, fy), 5.6, WOOD)
			perna(fr2, Vector2(sx1 - 4, seat + 5), Vector2(sx1 + 1, fy), 5.6, WOOD)
			peca(im, fr2)
			var s2: Image = L.blank(BW, BH)
			tabua(s2, Vector2(sx0, seat + 1), Vector2(cx, seat + 4), 4, 3, false, true, 22)
			tabua(s2, Vector2(cx + 1, seat + 4), Vector2(sx1, seat + 1), 4, 3, true, false, 23)
			peca(im, s2)
			for k in 4:
				P(im, cx, seat + k, "ink")
			lasca(im, cx - 1, seat - 1, 3)
			lasca(im, cx + 2, seat - 1, 1)
			lasca(im, cx + 4, seat - 3, 2)
		"quebra_b":
			sombra_chao(im, cx, fy + 0.5, 31, 1.6)
			var voa: Image = L.blank(BW, BH)
			perna(voa, Vector2(sx1 + 2, 5), Vector2(sx1 + 10, 14), 5.0, WOOD, true, 5)
			peca(im, voa)
			var back3: Image = L.blank(BW, BH)
			perna(back3, Vector2(sx0 + 13, seat + 7), Vector2(sx0 + 5, fy - 1), 4.0, DARK, true, 6)
			peca(im, back3)
			var fr3: Image = L.blank(BW, BH)
			perna(fr3, Vector2(sx0 + 9, seat + 7), Vector2(sx0 - 1, fy - 1), 5.6, WOOD, true, 7)
			perna(fr3, Vector2(sx1 - 2, seat + 8), Vector2(sx1 + 6, fy), 5.6, WOOD, true, 8)
			peca(im, fr3)
			var s3: Image = L.blank(BW, BH)
			tabua(s3, Vector2(sx0 - 1, seat + 2), Vector2(cx - 1, fy - 9), 4, 3, false, true, 24)
			tabua(s3, Vector2(cx + 2, fy - 9), Vector2(sx1 + 1, seat + 3), 4, 3, true, false, 25)
			peca(im, s3)
			for p in [[cx - 3, fy - 14, 3], [cx + 1, fy - 16, 2], [cx + 5, fy - 13, 1], [cx - 7, fy - 12, 4], [sx1 + 3, seat - 4, 1],
					[sx0 - 2, seat - 2, 4], [cx + 9, fy - 18, 2]]:
				lasca(im, p[0], p[1], p[2])
			P(im, cx - 10, seat - 6, "st3")
			P(im, cx - 10, seat - 5, "st1")
		_:
			# 10d1 B6 (Artista de Personagens): destroços que leem como MADEIRA QUEBRADA, não como um corpo deitado.
			# Antes: as 2 metades do assento quase alinhadas no chão + uma perna deitada embaixo + uma perna em pé na ponta
			# = uma massa verde comprida com "cabeça" (QA B6). Agora: 2 tábuas CURTAS e tortas que se apoiam uma na outra
			# (uma tenda baixa, Λ, com o vão no meio), pontas lascadas com a madeira CRUA aparecendo, um toco de perna ainda
			# em pé e uma perna SOLTA tombada de lado, separada da pilha. Nenhuma peça verde passa de ~26 px de comprimento.
			var nivel := 1
			if q == "destrocos_2":
				nivel = 2
			elif q == "destrocos_3":
				nivel = 3
			sombra_chao(im, cx + (2 if nivel > 1 else 0), fy + 0.5, 28 + nivel * 2, 1.6)
			# atrás: o toco de uma perna de trás, ainda em pé, com o topo arrancado
			var toco: Image = L.blank(BW, BH)
			perna(toco, Vector2(sx0 + 8, fy - 12), Vector2(sx0 + 8, fy - 2), 4.0, DARK, true, 41)
			peca(im, toco)
			if nivel >= 3:
				# 3ª vez: uma terceira tábua em pé, encostada na pilha por trás, ponta de cima lascada
				var b3: Image = L.blank(BW, BH)
				tabua(b3, Vector2(cx + 9, fy - 22), Vector2(cx + 15, fy - 6), 3, 2, true, false, 31)
				quebra_crua(b3, Vector2(cx + 10, fy - 22), 3.0, 31)
				peca(im, b3)
			# tábua da direita (metade do assento): cai da ponta de cima (a quebra) para o chão à direita
			var tb: Image = L.blank(BW, BH)
			tabua(tb, Vector2(cx + 1, fy - 13), Vector2(sx1 - 8, fy - 3), 4, 2, true, false, 27)
			quebra_crua(tb, Vector2(cx + 2, fy - 12), 3.5, 27)
			peca(im, tb)
			# tábua da esquerda (a outra metade): sobe do chão e para ANTES da da direita (vão de 2 px), a quebra em cima
			var ta: Image = L.blank(BW, BH)
			tabua(ta, Vector2(sx0 - 1, fy - 3), Vector2(cx - 3, fy - 11), 4, 2, false, true, 26)
			quebra_crua(ta, Vector2(cx - 4, fy - 10), 3.5, 26)
			peca(im, ta)
			# perna SOLTA, tombada de lado à direita, longe da pilha: o pé torneado lê como perna de móvel
			var pe: Image = L.blank(BW, BH)
			perna(pe, Vector2(sx1 - 3, fy - 9), Vector2(sx1 + 8, fy - 1), 4.6, WOOD, true, 9)
			peca(im, pe)
			if nivel >= 2:
				# 2ª vez: um pedaço curto de tábua no chão, na frente, as 2 pontas lascadas e cruas
				var b2: Image = L.blank(BW, BH)
				tabua(b2, Vector2(cx - 12, fy - 1), Vector2(cx + 1, fy - 3), 3, 2, true, true, 34)
				quebra_crua(b2, Vector2(cx - 12, fy - 2), 2.5, 34)
				quebra_crua(b2, Vector2(cx + 1, fy - 3), 2.5, 35)
				peca(im, b2)
			# farpas soltas no chão e na quebra, e os pregos que saltaram
			for p in [[cx - 2, fy - 14, 2], [cx + 3, fy - 16, 1], [cx - 6, fy - 13, 3], [sx0 + 7, fy - 14, 2], [cx + 13, fy - 1, 0],
					[sx0 + 1, fy - 1, 4]]:
				lasca(im, p[0], p[1], p[2])
			P(im, cx - 1, fy - 1, "st3")
			P(im, cx - 1, fy - 2, "st1")
			P(im, sx1 - 12, fy, "st2")
	MAT = "madeira"
	return im

# ================================================================================================ envelope na mala (templo)
func envelope_frame(hora: String, brilho: bool) -> Image:
	var im: Image = L.blank(ENV_W, ENV_H)
	# envelope de papel velho amarelado, de pé atrás da alça: 11x8, aba em V, selo vermelho no canto
	var e: Image = L.blank(ENV_W, ENV_H)
	for x in range(1, 12):
		for y in range(1, 9):
			var c := "y2"
			if y >= 6 or x >= 10:
				c = "cream"          # o lado de baixo/direita na sombra
			if y == 8:
				c = "g3"
			if hsh(x, y, 4) > 0.86:
				c = "cream" if c == "y2" else "g3"   # manchas de tempo
			P(e, x, y, c)
	# aba em V (a dobra de cima) em linha de sombra
	for k in 5:
		P(e, 1 + k, 1 + k / 2 + (1 if k > 2 else 0), "g3")
		P(e, 11 - k, 1 + k / 2 + (1 if k > 2 else 0), "g3")
	P(e, 6, 4, "g3")
	# mancha amarela de 30 anos
	P(e, 3, 6, "y1")
	P(e, 4, 7, "y1")
	# selo: borda branca serrilhada e miolo vermelho
	L.R(e, 8, 1, 3, 3, "white")
	P(e, 9, 2, "r2")
	P(e, 8, 2, "r1")
	P(e, 9, 1, "r1")
	contorno(e)
	blit(im, e, 0, 0)
	if brilho:
		P(im, 11, 0, "white")   # 1 px de brilho no canto do selo (V2)
	# a alça da mala por cima (copiada da mala da hora, para a luz bater igual)
	var mala := png(OUT_TEMPLE + "temple_obj_suitcase_%s.png" % hora)
	if mala != null:
		for y in range(0, 3):
			for x in range(9, 18):
				var c2 := mala.get_pixel(x, y)
				var lx := x - ENV_OFF.x
				var ly := y - ENV_OFF.y
				if c2.a > 0.5 and lx >= 0 and lx < ENV_W and ly < ENV_H:
					im.set_pixel(lx, ly, c2)
	# a mesma luz da hora (madrugada e noite escurecem; lampião acende)
	TL.set_hour(hora)
	TL.relight(im, SUITCASE_POS.x + ENV_OFF.x, SUITCASE_POS.y + ENV_OFF.y, true)
	return im

# ================================================================================================ o pano no urso
func mascara(src: Image, gordura := 1) -> Image:
	var m: Image = L.blank(src.get_width(), src.get_height())
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a > 0.5:
				m.set_pixel(x, y, Color.WHITE)
	for _i in gordura:
		var m2 := m.duplicate()
		for y in m.get_height():
			for x in m.get_width():
				if m.get_pixel(x, y).a > 0.0:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					if cheio(m, x + d.x, y + d.y):
						m2.set_pixel(x, y, Color.WHITE)
						break
		m = m2
	return m

## O mesmo pano da 10c2 (base d1, dobras d2, crista g0, luz g1, barra vermelha, gato a estêncil), pendurado na máscara.
func drape(fr: Image, piv: Vector2i, H: float, modo: String, ph := 0.0) -> Dictionary:
	var W := fr.get_width()
	var HH := fr.get_height()
	var yf := piv.y
	var top := PackedFloat32Array()
	top.resize(W)
	top.fill(1e9)
	for y in HH:
		for x in W:
			if fr.get_pixel(x, y).a > 0.5 and y < top[x]:
				top[x] = y
	var t1 := PackedFloat32Array()
	t1.resize(W)
	for x in W:
		var m := 1e9
		for dx in range(-3, 4):
			if x + dx >= 0 and x + dx < W:
				m = minf(m, top[x + dx] + (1.0 if absi(dx) == 3 else 0.0))
		t1[x] = m - 2.0
	var slope := SLOPE
	if modo == "cai":
		slope = 4.0
	elif modo == "levanta":
		slope = 3.2
	var t2 := PackedFloat32Array()
	var own := PackedInt32Array()
	t2.resize(W)
	own.resize(W)
	for x in W:
		var best := 1e9
		var bs := -1
		for s in W:
			if t1[s] < 1e8:
				var v := t1[s] + slope * absf(x - s)
				if v < best:
					best = v
					bs = s
		t2[x] = best
		own[x] = bs
	var t3 := PackedFloat32Array()
	t3.resize(W)
	for x in W:
		var soma := 0.0
		var n := 0
		for dx in range(-2, 3):
			if x + dx >= 0 and x + dx < W and t2[x + dx] < 1e8:
				soma += t2[x + dx]
				n += 1
		t3[x] = soma / n if n > 0 else 1e9
		t3[x] = maxf(t3[x], t2[x] - 1.0)
	t2 = t3
	var head_s := 0
	for x in W:
		if t1[x] < t1[head_s]:
			head_s = x
	var cx := float(piv.x)
	var im: Image = L.blank(W, HH)
	var hem := PackedInt32Array()
	hem.resize(W)
	for x in W:
		var h0: float
		match modo:
			"cai":
				h0 = yf - H * 0.36 + absf(x - cx) * 0.22 + sin(x * 0.42 + ph) * 2.2
			"levanta":
				h0 = yf - H * 0.40 - absf(x - cx) * 0.30 + sin(x * 0.5 + ph) * 2.0
			_:
				h0 = yf + 1
		var dh := h0 - t1[head_s] + 30.0
		var wh := (x - head_s) * 64.0 / dh + ph
		if sin(wh) > 0.45:
			h0 += 1
		hem[x] = int(h0)
	for x in W:
		if t2[x] > hem[x] - 3:
			continue
		var s := head_s
		var ys := t1[s]
		for y in range(int(ceil(t2[x])), hem[x] + 1):
			if y < 0 or y >= HH:
				continue
			var e := y - t2[x]
			var d := y - ys
			var w := (x - s) * 64.0 / (d + 30.0) + ph
			var amp := clampf(d / 14.0, 0.0, 1.0)
			var v := -0.2
			v += amp * (0.65 + 0.25 * sin(x * 0.37 + 1.3 + ph * 0.5)) * sin(w + 0.35 * sin(y * 0.11 + x * 0.05))
			v += clampf(-(x - s) / 22.0, -0.35, 0.3)
			if e < 4.0:
				v += 0.45 * (1.0 - e / 4.0)
			if hem[x] - y < 6:
				v -= 0.22
			v += bayer(x, y) * 0.14
			var c := C_BASE
			if v < -0.62:
				c = C_INK
			elif v < -0.05:
				c = C_BASE
			elif v < 0.4:
				c = C_FOLD
			elif v < 0.72:
				c = C_CREST
			else:
				c = C_RIM
			var k := hem[x] - y
			if modo == "levanta" and k >= 3 and k <= 5 and absf(x - cx) < H * 0.30:
				c = C_INK if k == 3 else C_BASE
			if k == 0:
				c = HEM[0]
			elif k == 1:
				c = HEM[1]
				if (x + int(ph * 3.0)) % 3 == 0:
					c = HEM[3] if modo == "chao" else HEM[2]
			elif k == 2:
				c = HEM[2] if sin(w) > -0.2 else HEM[1]
			elif k == 3 and modo != "levanta":
				c = C_INK if sin(w) < 0.3 else C_BASE
			im.set_pixel(x, y, L.col(c))
	var rim := []
	for y in HH:
		for x in W:
			var c0 := im.get_pixel(x, y)
			if c0.a == 0.0:
				continue
			if cn(c0) in HEM:
				continue
			if vazio(im, x, y - 1):
				rim.append([x, y, C_RIM if (x <= own[x] + 4 or y - t1[own[x]] < 6) else C_CREST])
			elif vazio(im, x - 1, y) and y < hem[x] - 3:
				rim.append([x, y, C_CREST])
			elif vazio(im, x, y - 2) and x < own[x]:
				rim.append([x, y, C_FOLD])
	for r in rim:
		im.set_pixel(r[0], r[1], L.col(r[2]))
	return {"im": im, "hem": hem, "t1": t1, "head_s": head_s}

func estencil(im: Image, sx: int, ytop: float, H: float) -> void:
	var g: Array = GATO if H >= 85 else GATO_P
	var gw: int = (g[0] as String).length()
	var gx := sx - gw / 2
	var gy := int(ytop) + int(maxf(H * 0.11, 8.0))
	for j in g.size():
		for i in gw + 2:
			if vazio(im, gx + i - 1, gy + j):
				return
	for j in g.size():
		for i in gw:
			if g[j][i] == "X":
				im.set_pixel(gx + i, gy + j, L.col(C_STENCIL if (i + j) % 5 != 0 else C_RIM))

func vinco(im: Image, a: Vector2, b: Vector2, claro := true) -> void:
	var n := int((b - a).length())
	for i in n:
		var t := float(i) / n
		var p := a.lerp(b, t)
		var x := int(round(p.x))
		var y := int(round(p.y))
		var lado := 1 if b.x >= a.x else -1
		if t < 0.12:
			tinge(im, x, y, C_RIM if claro else C_CREST)
		elif t < 0.75:
			tinge(im, x, y, C_CREST if claro else C_FOLD)
		elif bayer(x, y) > -0.1:
			tinge(im, x, y, C_FOLD)
		if t < 0.8:
			tinge(im, x + lado, y + 1, C_INK if t < 0.5 else C_BASE)

## A covinha do soco (lado do jogador = esquerda), na altura cy.
func afundado(im: Image, cy: int, H: float) -> void:
	var lx := 0
	while lx < im.get_width() and vazio(im, lx, cy):
		lx += 1
	var ry := maxf(H * 0.10, 6.0)
	var rx := maxf(H * 0.075, 5.0)
	var c := Vector2(lx + rx * 0.55, cy)
	for y in range(int(cy - ry), int(cy + ry) + 1):
		var dy := (y - cy) / ry
		var k := int(round(3.0 * (1.0 - dy * dy)))
		var x0 := 0
		while x0 < im.get_width() and vazio(im, x0, y):
			x0 += 1
		for i in k:
			if cheio(im, x0 + i, y) and not (cn(im.get_pixel(x0 + i, y)) in HEM):
				im.set_pixel(x0 + i, y, Color(0, 0, 0, 0))
	for y in range(int(cy - ry), int(cy + ry) + 1):
		for x in range(int(c.x - rx), int(c.x + rx) + 1):
			var nx := (x - c.x) / rx
			var ny := (y - cy) / ry
			var d2 := nx * nx + ny * ny
			if d2 > 1.0:
				continue
			var lado := nx * 0.5 + ny * 0.85
			var col := C_BASE
			if d2 < 0.35:
				col = C_INK if lado < 0.15 else C_BASE
			elif lado > 0.35:
				col = C_CREST if d2 > 0.7 else C_FOLD
			elif lado < -0.3:
				col = C_INK
			tinge(im, x, y, col)
	var hh := maxf(H, 80.0)
	var alvos := [Vector2(c.x + hh * 0.28, cy - hh * 0.16), Vector2(c.x + hh * 0.33, cy + hh * 0.06),
		Vector2(c.x + hh * 0.14, cy + minf(hh * 0.30, float(UPIV.y - cy - 6))), Vector2(c.x + hh * 0.04, cy - hh * 0.20)]
	for a in alvos:
		var dirv: Vector2 = (a - c).normalized()
		vinco(im, c + dirv * rx * 0.9, a, false)

## alto: o urso EM PÉ (folha stand); baixo: DE 4 (folha idle). O pano é largo e baixo no de 4, alto e estreito em pé.
func cover_frame(forma: String, quadro: String) -> Image:
	var alto := forma == "alto"
	var H := 118.0 if alto else 66.0
	var piv := UPIV
	var base_nome := "opp_sec_urso_stand" if alto else "opp_sec_urso_idle"
	if quadro == "sombra":
		var sh: Image = L.blank(UFW, UFH)
		var rx := 24 if alto else 46
		var cxs := piv.x - (6 if alto else 18)
		L.ellipse_dither(sh, cxs, piv.y + 1, rx, 3, "ink", 0)
		L.ellipse(sh, cxs, piv.y + 1, rx - 5, 2, "ink")
		return sh
	var src := ufr(base_nome, 0)
	var modo := "chao"
	var ph := 0.0
	var lump := Vector2.ZERO
	var lump_r := 0.0
	match quadro:
		"cai":
			modo = "cai"; ph = 0.9
		"mexe_a":
			ph = 0.35
			lump = Vector2(-46, -84) if alto else Vector2(-70, -26)
			lump_r = 7.0
		"mexe_b":
			src = ufr(base_nome, 1)
			ph = -0.45
			lump = Vector2(16, -78) if alto else Vector2(24, -62)
			lump_r = 7.0
		"afunda":
			ph = 0.15
		"levanta":
			modo = "levanta"; ph = 1.4
	var m := mascara(src, 1)
	var corte := UPIV.x - (30 if alto else 58)
	for y in UFH:
		for x in range(0, corte):
			m.set_pixel(x, y, Color(0, 0, 0, 0))
	if lump_r > 0.0:
		L.ellipse(m, piv.x + lump.x, piv.y + lump.y, lump_r, lump_r * 0.9, "white")
	SLOPE = 9.0 if alto else 6.0
	var d := drape(m, piv, H, modo, ph)
	var im: Image = d.im
	var t1: PackedFloat32Array = d.t1
	estencil(im, d.head_s, t1[d.head_s], H)
	var hem: PackedInt32Array = d.hem
	match quadro:
		"mexe_a", "mexe_b":
			var f := Vector2(piv.x + lump.x, piv.y + lump.y)
			var sgn := -1.0 if quadro == "mexe_a" else 1.0
			for k in [0.28, 0.10]:
				var xx := clampi(int(f.x - sgn * H * k * (1.6 if not alto else 1.0)), 0, UFW - 1)
				vinco(im, f + Vector2(-sgn * 2, 1), Vector2(xx, hem[xx] - 4))
			vinco(im, f + Vector2(-sgn * 3, -2), Vector2(d.head_s, t1[d.head_s] + 6), false)
		"afunda":
			afundado(im, int(piv.y - H * (0.62 if alto else 0.5)), H)
		"levanta":
			for k in 2:
				var yy := piv.y - H * (0.66 - k * 0.09) if alto else piv.y - H * (0.62 - k * 0.12)
				var hw := H * 0.30 if alto else 40.0
				for x in range(int(piv.x - hw), int(piv.x + hw)):
					var y := int(yy + sin(x * 0.35 + k) * 1.5)
					if (x + k) % 5 != 0:
						tinge(im, x, y, C_CREST)
						tinge(im, x, y + 1, C_INK)
	contorno(im)
	return im

# ================================================================================================ efeitos
## Rastro da patada (quadros 0-2, a partir do patada_b): o arco que fica no ar e some. No quadro do urso (pivô 95,138).
func paw_trail(f: int) -> Image:
	var im: Image = L.blank(UFW, UFH)
	var c := Vector2(UPIV.x - 12, UPIV.y - 62)
	var r := 49.0
	var a_top := deg_to_rad(262.0)
	var a_end := deg_to_rad(166.0 - f * 7.0)        # a pata segue descendo
	var ini: float = [0.0, 0.38, 0.66][f]              # a cauda vai sumindo
	var grossura: float = [8.0, 6.0, 4.0][f]
	for y in UFH:
		for x in UFW:
			var p := Vector2(x + 0.5, y + 0.5) - c
			var ang := atan2(p.y, p.x)
			if ang < 0.0:
				ang += TAU
			var s := (a_top - ang) / (a_top - a_end)   # 0 no alto, 1 na pata
			if s < ini or s > 1.0:
				continue
			var sl := (s - ini) / (1.0 - ini)
			var th := 1.0 + (grossura - 1.0) * pow(sl, 1.3)
			var dr := p.length() - r
			if dr > th * 0.5 or dr < -th * 0.5:
				continue
			var q := (dr + th * 0.5) / th        # 0 = lado de dentro, 1 = de fora
			var col := "b3"
			if q > 0.45 and sl > 0.25:
				col = "white"
			elif q < 0.3:
				col = "b2"
			if f == 1 and sl < 0.3 and bayer(x, y) > 0.0:
				continue
			if f == 2:
				if bayer(x, y) > -0.1 + sl * 0.4:
					continue
				col = "b3" if col == "white" else "b2"
			im.set_pixel(x, y, L.col(col))
	# linhas de velocidade curtas por fora do arco (só no 0 e no 1)
	if f < 2:
		for k in 3:
			var aa := deg_to_rad(200.0 - k * 14.0)
			var p0 := c + Vector2(cos(aa), sin(aa)) * (r + 6 + k % 2 * 2)
			var p1 := c + Vector2(cos(aa + 0.12), sin(aa + 0.12)) * (r + 6 + k % 2 * 2)
			L.line(im, int(p0.x), int(p0.y), int(p1.x), int(p1.y), "b3" if f == 0 else "b2")
	return im

## Riscos do arranhão: 3 garras que ficam no ar (pivô = o hit_point da pata). Para cima (chao_arranha): flip_v.
func claw(f: int) -> Image:
	var im: Image = L.blank(28, 20)
	var core: Image = L.blank(28, 20)
	for i in 3:
		var y0 := 4.0 + i * 4.0
		var comp: float = [22.0, 20.0, 16.0][f] - i * 1.5
		var x_ini := 25.0 - (0.0 if f == 0 else (3.0 if f == 1 else 7.0))
		for j in int(comp):
			var t := float(j) / comp
			var x := x_ini - j
			var y := y0 + 3.0 * sin(t * PI * 0.9) + t * 2.0
			var g := 1.0 + 1.2 * sin(t * PI)
			if f >= 1:
				g -= 0.6
			var col := "white" if (t > 0.25 and t < 0.75 and f == 0) else "cream"
			if f == 2:
				col = "g3"
				if bayer(int(x), int(y)) > 0.1:
					continue
			for k in range(0, int(round(g))):
				P(core, int(x), int(y) + k, col)
	if f < 2:
		var o: Image = core.duplicate()
		for y in 20:
			for x in 28:
				if core.get_pixel(x, y).a > 0.0 and vazio(core, x, y + 1):
					P(im, x, y + 1, "d2")    # sombra curta embaixo (lê no pano claro do ringue)
		blit(im, o, 0, 0)
	else:
		blit(im, core, 0, 0)
	return im

## Poeira das patas: abre para os lados e some em pontilhado (o estilo do fx_dust_fall, com mais volume).
func dust(f: int) -> Image:
	var im: Image = L.blank(32, 14)
	var cx := 16.0
	var by := 12.0
	var puffs := [[-8, 0, 4], [-3, -1, 5], [3, -1, 5], [8, 0, 4], [0, -3, 4]]
	var esp: float = [0.45, 0.8, 1.0, 1.15][f]
	var sobe: float = [0.0, 1.0, 2.0, 3.0][f]
	for p in puffs:
		var pxv: float = cx + p[0] * esp * 1.4
		var pyv: float = by + p[1] - sobe * (1.0 if p[1] < 0 else 0.6)
		var rr: float = p[2] * (0.55 + 0.35 * esp)
		for y in range(int(pyv - rr) - 1, int(pyv + rr) + 2):
			for x in range(int(pxv - rr * 1.3) - 1, int(pxv + rr * 1.3) + 2):
				var e := Vector2((x + 0.5 - pxv) / (rr * 1.3), (y + 0.5 - pyv) / rr).length()
				if e > 1.0 or y > 13:
					continue
				var luz := (pyv - y) / rr * 0.6 + (pxv - x) / rr * 0.2
				var col := "g3"
				if luz > 0.35:
					col = "cream"
				elif luz < -0.4:
					col = "g2"
				# dissolve: borda pontilhada, mais pontilhado a cada quadro
				var corte: float = [0.0, 0.15, 0.4, 0.75][f]
				if e > 0.7 - corte * 0.5 and bayer(x, y) < (e - 0.7 + corte) * 1.4 - 0.5:
					continue
				if f == 3 and bayer(x, y) > -0.05:
					continue
				P(im, x, y, col)
	return im

## Brilho do número dourado: estrelinha de 4 pontas que abre e fecha (3 quadros, 12 fps), no canto de cima do número.
func glint(f: int) -> Image:
	var im: Image = L.blank(9, 9)
	var rows: Array
	match f:
		0:
			rows = [".........", ".........", ".........", "....Y....", "...YWY...", "....Y....", ".........", ".........", "........."]
		1:
			rows = [".........", "....Y....", "....Y....", "...YLY...", ".YYLWLYY.", "...YLY...", "....Y....", "....Y....", "........."]
		_:
			rows = [".........", ".........", "..o...o..", "....Y....", "...YLY...", "....Y....", "..o...o..", ".........", "........."]
	var cmap := {"Y": "y1", "W": "white", "L": "y2", "o": "y0"}
	for y in 9:
		for x in 9:
			var ch: String = rows[y][x]
			if ch != ".":
				P(im, x, y, cmap[ch])
	contorno(im)
	return im

# ================================================================================================ ícone EM PÉ!
func icone_em_pe() -> Image:
	# o urso DE PÉ de perfil (virado para a esquerda, como na luta): orelhas redondas, focinho comprido, boca aberta,
	# as duas patas da frente erguidas para a frente com garras, de pé nas patas de trás. Luz de cima/esquerda.
	var rows := [
		"......aa..aa....",
		".....aCDaaBDa...",
		"....aCCCCCBBDa..",
		"..aaCCeCCCBBDa..",
		".aCCCCCCCCBBDa..",
		"akCCaaaCCCBBDa..",
		".aaraa.aCCBBBDa.",
		"..aa..aCCCBBBDa.",
		".aaa.aCCCCBBBDa.",
		"aCCCaCCCCCBBBDa.",
		"awCCCCCCCBBBDa..",
		".aaaCCCCCBBBDa..",
		"...aCCCCBBBBDa..",
		"...aCCDaaBBBDa..",
		"..aCCDa.aCBBDDa.",
		"..aaaaa.aaaaaaa.",
	]
	var cmap := {"a": "ink", "D": "br1", "B": "br2", "C": "br3", "e": "ink", "G": "br3", "n": "ink", "k": "br0",
		"W": "white", "r": "r1", "w": "cream"}
	var im: Image = L.blank(16, 16)
	for y in 16:
		for x in 16:
			var ch: String = rows[y][x]
			if ch != ".":
				P(im, x, y, cmap[ch])
	return im

# ================================================================================================ troféu
func trofeu(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	# pedestal de madeira com plaquinha (o mesmo dos outros troféus)
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	# a perna dourada deitada quase na horizontal: o pé à esquerda, o topo LASCADO à direita (arrancada do banco).
	# Dois calços de madeira escura seguram (como peça de museu).
	# o suporte de museu: um pino de latão saindo do pedestal até o meio da perna
	var pino: Image = L.blank(44, 30)
	L.R(pino, 24, 13, 2, 10, "y0")
	L.R(pino, 24, 13, 1, 10, "y1")
	contorno(pino)
	blit(im, pino, 0, 0)
	var lay: Image = L.blank(44, 30)
	perna(lay, Vector2(39, 4), Vector2(6, 21), 7.6, GOLD, true, 41)
	# lascas de madeira de verdade no topo quebrado (o dourado não cobriu) e o prego que ficou espetado
	for p in [[39, 2], [41, 4], [40, 6], [37, 2]]:
		P(lay, p[0], p[1], "br2")
	P(lay, 41, 2, "br3")
	P(lay, 42, 6, "st3")
	P(lay, 43, 7, "st2")
	contorno(lay)
	blit(im, lay, 0, 0)
	if rare:
		# ASSINADA: a PEGADA do urso carimbada em tinta escura no meio da perna + 3 riscos de garra no fim
		for q in [[15, 16], [16, 16], [17, 16], [18, 16], [15, 17], [16, 17], [17, 17], [18, 17], [16, 18], [17, 18],
				[14, 14], [16, 13], [18, 13], [20, 14]]:
			P(im, q[0], q[1], "br0")
		for k in 3:
			P(im, 27 + k, 9 + k * 2, "br1")
			P(im, 28 + k, 9 + k * 2, "br1")
		# halo pontilhado e brilhinhos (a regra dos raros)
		for y in range(1, 23):
			for x in 44:
				var e := Vector2((x - 22.0) / 21.0, (y - 12.0) / 11.0).length()
				if e > 0.88 and e < 1.12 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < -0.1:
					P(im, x, y, "y0")
		for q in [[6, 6], [33, 2], [38, 17], [11, 21]]:
			P(im, q[0], q[1] - 1, "y1")
			P(im, q[0] - 1, q[1], "y1")
			P(im, q[0] + 1, q[1], "y1")
			P(im, q[0], q[1] + 1, "y1")
			P(im, q[0], q[1], "white")
	else:
		P(im, 21, 11, "white")   # um brilho só no dourado
	return im

# ================================================================================================ gerar
func gerar() -> Dictionary:
	var art := {}
	# banco
	var bf := []
	for q in BENCH_FRAMES:
		bf.append(bench_frame(q))
	art.bench = bf
	var rel := OUT_HANGAR + "hangar_bench.png"
	salva(folha(bf), rel)
	registra("hangar_bench", rel, BW, BH, BENCH_FRAMES.size(), BPIV, 0.0,
		"Fase 10d1: o BANCO DO CÓRNER do urso (storyboard §2). Madeira pintada de verde velho e descascada (a madeira crua aparece nas lascas e nas quebras), pernas torneadas, pregos. Fica no córner da direita, dentro das cordas, ATRÁS do urso (z abaixo dele) e acima do chão do ringue. Pivô (36,37) = chão no meio do banco. Posição de amostra: pivô do banco em (478,318); o urso sentado fica com o pivô dele 32 px à ESQUERDA do pivô do banco (446,318), e o assento (15 px acima do chão) cai no traseiro do opp_sec_urso_bench_sit. Quadros: 0 inteiro (E1-E2), 1 quebra_a (E3, 0,2 s), 2 quebra_b (E3, 0,2 s; no mesmo quadro o urso troca para bench_wreck, 6 px mais baixo; o meio do V fica 9 px acima do chão), 3 destrocos (E4 em diante e a luta toda: fica no canto), 4 destrocos_2 e 5 destrocos_3 (opcional, a pilha da 2ª e da 3ª tentativa em diante). Parado: nada pisca na luta (U6).",
		{"frame_names": BENCH_FRAMES, "pos_amostra": [478, 318], "bear_pivot_dx": BEAR_DX, "seat_height": [15, 15, 12, 9, 9, 9]})
	# envelope
	art.env = {}
	for h in HORAS:
		var e0 := envelope_frame(h, false)
		var e1 := envelope_frame(h, true)
		art.env[h] = [e0, e1]
		var relh := OUT_TEMPLE + "temple_obj_envelope_%s.png" % h
		salva(folha([e0, e1]), relh)
		registra("temple_obj_envelope_" + h, relh, ENV_W, ENV_H, 2, Vector2i.ZERO, 0.0,
			"Fase 10d1: o ENVELOPE AMARELADO enfiado na alça da mala do Osmar (storyboard §1), hora %s. Desenhar em pos (canto de cima à esquerda), por cima do temple_obj_suitcase_%s (a alça da mala já vem desenhada por cima do envelope, com a luz da hora). Quadro 0 = quieto; quadro 1 = o brilho de 1 px no canto do selo (V2: mostrar o 1 por 0,15 s aos 0,30 s e aos 0,80 s, só na 1ª vez da linhagem). Some depois da vitória sobre o urso (D2). Hover/clique: retângulo do quadro + o da mala." % [h, h],
			{"pos": [SUITCASE_POS.x + ENV_OFF.x, SUITCASE_POS.y + ENV_OFF.y], "hover_rect": [SUITCASE_POS.x, SUITCASE_POS.y + ENV_OFF.y, 26, 18 - ENV_OFF.y]})
	# pano
	art.cover = {}
	for forma in ["alto", "baixo"]:
		var fr := []
		for q in COVER_FRAMES:
			fr.append(cover_frame(forma, q))
		art.cover[forma] = fr
		var relp := OUT_PANO + "sheet_cover_urso_%s.png" % forma
		salva(folha(fr), relp)
		var used: Rect2i = (fr[1] as Image).get_used_rect()
		registra("sheet_cover_urso_" + forma, relp, UFW, UFH, 6, UPIV, 0.0,
			("Fase 10d1: o pano O LENÇOL no URSO %s (o G genérico não serve). Mesmo quadro e pivô das folhas do urso (176x144, pivô 95,138): desenhar com o pivô do pano NO pivô dele. Mesmos 6 quadros e as mesmas regras do sheet_cover_p/m/g (0 cai, 1 mexe_a, 2 mexe_b, 3 afunda, 4 levanta, 5 sombra). Topo do pano %d px acima do pivô, largura %d px. " % [forma.to_upper(), UPIV.y - used.position.y, used.size.x]) +
			("Storyboard §3.6: o pano cai sobre ele EM PÉ (este, quadro 0 cai e depois 1 mexe_a por 0,1 s) e no quadro seguinte troca para o sheet_cover_urso_baixo (a patada morreu debaixo do pano)." if forma == "alto" else "Toda cobertura do urso de 4 usa este (e é para onde o alto afunda depois de 0,1 s). A saída (4 levanta) é deste."),
			{"frame_names": COVER_FRAMES, "body_height": 118 if forma == "alto" else 66})
	# efeitos
	var tr := []
	for f in 3:
		tr.append(paw_trail(f))
	art.trail = tr
	var relt := OUT_SEC + "fx_urso_paw_trail.png"
	salva(folha(tr), relt)
	registra("fx_urso_paw_trail", relt, UFW, UFH, 3, UPIV, 15.0,
		"Fase 10d1: o ARCO DA PATADA que fica no ar (storyboard §3.3). O arco do contato já vem desenhado no quadro patada_a do Artista (heavy 1); este é o rastro que continua: tocar 1 vez a 15 fps a partir do patada_b (T+0,1), por cima do urso e abaixo das cordas da frente. Pivô = o pivô do urso. Mesmo quando a patada erra (esquiva): o arco passa no vazio.")
	var cl := []
	for f in 3:
		cl.append(claw(f))
	art.claw = cl
	var relc := OUT_SEC + "fx_urso_claw.png"
	salva(folha(cl), relc)
	registra("fx_urso_claw", relc, 28, 20, 3, Vector2i(16, 10), 15.0,
		"Fase 10d1: os 3 RISCOS DO ARRANHÃO que ficam no ar (storyboard §3.4). O risco do contato já vem no arranha_b do Artista (jab 1); este é o resto que some: tocar 1 vez a 15 fps a partir do quadro 2 do jab, com o pivô no hit_point do jab. chao_arranha (ground_punch): flip_v e pivô no hit_point dele (riscos para cima). preso_arranha (clinch_scratch): igual ao jab.")
	var du := []
	for f in 4:
		du.append(dust(f))
	art.dust = du
	var reld := OUT_SEC + "fx_urso_dust.png"
	salva(folha(du), reld)
	registra("fx_urso_dust", reld, 32, 14, 4, Vector2i(16, 13), 12.0,
		"Fase 10d1: POEIRA das patas (storyboard D1 desce, E3 banco quebra, K.O.). 4 quadros a 12 fps, 1 vez. desce (heavy quadro 3): uma em cada pata da frente (pivô + hands[3].hand_front e hand_back, y no chão). Banco (quebra_b): uma em cada ponta do banco (pivô do banco ±18, 0). Sem contorno, como o fx_dust_fall.")
	var gl := []
	for f in 3:
		gl.append(glint(f))
	art.glint = gl
	var relg := OUT_SEC + "fx_open_glint.png"
	salva(folha(gl), relg)
	registra("fx_open_glint", relg, 9, 9, 3, Vector2i(4, 4), 12.0,
		"Fase 10d1: o brilho do NÚMERO DOURADO (janela aberta, storyboard D3). 1 vez a 12 fps no canto de cima à direita do número (centro do número + (meia largura + 2, -5)), junto com a cor open. Ajuda o dourado a não se confundir com o amarelo normal.")
	var ic := icone_em_pe()
	art.icon = ic
	var reli := OUT_UI + "icon_urso_stand.png"
	salva(ic, reli)
	registra("icon_urso_stand", reli, 16, 16, 1, Vector2i(8, 8), 0.0,
		"Fase 10d1: ícone 16x16 do aviso EM PÉ! (fight_urso_stand): a silhueta do urso de pé, boca aberta, patas para a frente. Vai à esquerda do texto, pelo caminho de sempre dos avisos.")
	var t0 := trofeu(false)
	var t1 := trofeu(true)
	art.trophy = [t0, t1]
	salva(t0, OUT_TROPHY + "trophy_secret_perna.png")
	salva(t1, OUT_TROPHY + "trophy_secret_perna_rare.png")
	registra("trophy_secret_perna", OUT_TROPHY + "trophy_secret_perna.png", 44, 30, 1, Vector2i(22, 29), 0.0,
		"Fase 10d1: troféu do urso (id do design urso_claw, nome em tela trophy_urso_name): a PERNA DE BANCO DOURADA, torneada, arrancada do banco (topo lascado com a madeira de verdade aparecendo e o prego espetado), deitada no pedestal de madeira com plaquinha. 44x30, pivô (22,29) como os outros troféus.")
	registra("trophy_secret_perna_rare", OUT_TROPHY + "trophy_secret_perna_rare.png", 44, 30, 1, Vector2i(22, 29), 0.0,
		"Fase 10d1: troféu RARO (desafio da Defensiva): a PERNA DE BANCO ASSINADA: a mesma perna com a PEGADA do urso carimbada e 3 riscos de garra, halo pontilhado dourado, brilhinhos e a plaquinha dourada. 44x30, pivô (22,29).")
	pecas["_cor_open"] = {"nome": "open", "fill": "y0", "hex": "#" + L.PAL_HEX["y0"], "contorno": "ink (a fonte de contorno de sempre)",
		"escala": "a normal (1x), não a de crítico", "note": "Número dourado da janela aberta (D3). Atenção: o número NORMAL do jogo hoje é Y1 (f5d26b), não branco como diz o storyboard; por isso o dourado é Y0 (e0a040, mais quente e escuro) + o fx_open_glint + o pop de 2 px a mais. Os outros: crítico R3 2x, contra-ataque B3 2x, bloqueado G3, guarda G2, coberto WHITE."}
	return art

# ================================================================================================ pranchas
func zoom(im: Image, k: int) -> Image:
	var s: Image = im.duplicate()
	s.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func fundo_quadro(im: Image, x: int, y: int, w: int, h: int, c := "g0") -> void:
	L.R(im, x, y, w, h, c)

func rot(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c)

func moldura(im: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(im, x - 1, y - 1, w + 2, 1, "g2")
	L.R(im, x - 1, y + h, w + 2, 1, "g2")
	L.R(im, x - 1, y, 1, h, "g2")
	L.R(im, x + w, y, 1, h, "g2")

func prancha_pecas(art: Dictionary) -> Image:
	var W := 1280
	var im: Image = L.blank(W, 1500)
	im.fill(L.col("d1"))
	L.text(im, "FASE 10D1 - AS PEÇAS DO TORNEIO DO NÃO CONSTA (AMOSTRA, NADA NO MANIFEST)", 16, 10, "y1", 2)
	L.text(im, "TUDO NA PALETA DE 45, SEM ALFA PARCIAL, SEM MODULATE. AMPLIADO EM 3X OU 4X; À DIREITA DE CADA UM, O TAMANHO REAL (1X).", 16, 30, "g3")
	var y := 52
	# --- banco
	rot(im, "1. BANCO DO CÓRNER  hangar_bench.png  6 QUADROS 72X40, PIVÔ 36,37 (EM AMARELO). 3X", 16, y, "y1")
	y += 12
	for i in BENCH_FRAMES.size():
		var x := 16 + i * 206
		fundo_quadro(im, x, y, 72 * 3, 40 * 3, "st1")
		var b: Image = art.bench[i]
		blit(im, zoom(b, 3), x, y)
		L.R(im, x + BPIV.x * 3, y + BPIV.y * 3, 3, 3, "y1")
		rot(im, BENCH_FRAMES[i].to_upper(), x, y + 124)
	y += 140
	# --- pano
	for forma in ["alto", "baixo"]:
		rot(im, "2. PANO O LENÇOL NO URSO %s  sheet_cover_urso_%s.png  6 QUADROS 176X144 (O QUADRO E O PIVÔ DO URSO). 1X E, EMBAIXO, O URSO QUE ELE COBRE" % [forma.to_upper(), forma], 16, y, "y1")
		y += 12
		for i in 6:
			var x2 := 16 + i * 206
			fundo_quadro(im, x2, y, UFW, UFH, "st1")
			var bear := ufr("opp_sec_urso_stand" if forma == "alto" else "opp_sec_urso_idle", 0)
			if i == 0:
				blit(im, bear, x2, y)    # no 'cai' ele ainda aparece por baixo
			blit(im, art.cover[forma][i], x2, y)
			L.R(im, x2 + UPIV.x, y + UPIV.y, 1, 1, "y1")
			rot(im, COVER_FRAMES[i].to_upper(), x2, y + UFH + 2)
		y += UFH + 14
	# --- efeitos
	rot(im, "3. EFEITOS (4X): RASTRO DA PATADA (3 QUADROS, NO QUADRO DO URSO, RECORTE), RISCOS DO ARRANHÃO (3), POEIRA (4), BRILHO DO DOURADO (3)", 16, y, "y1")
	y += 12
	var x3 := 16
	for f in 3:
		var tr: Image = art.trail[f]
		var cut := tr.get_region(Rect2i(16, 14, 80, 120))
		fundo_quadro(im, x3, y, 160, 240, "st2")
		blit(im, zoom(cut, 2), x3, y)
		x3 += 166
	for f in 3:
		fundo_quadro(im, x3, y, 28 * 4, 20 * 4, "st2")
		blit(im, zoom(art.claw[f], 4), x3, y)
		x3 += 28 * 4 + 6
	var y4 := y + 86
	var x4 := 16 + 3 * 166
	for f in 4:
		fundo_quadro(im, x4, y4, 32 * 4, 14 * 4, "st2")
		blit(im, zoom(art.dust[f], 4), x4, y4)
		x4 += 32 * 4 + 6
	var x5 := x3 + 8
	for f in 3:
		fundo_quadro(im, x5, y, 36, 36, "st2")
		blit(im, zoom(art.glint[f], 4), x5, y)
		x5 += 42
	rot(im, "O BAFO JÁ EXISTE (fx_urso_breath DO ARTISTA):", x3 + 8, y + 44, "g3")
	var bafo := png(URSO + "fx_urso_breath.png")
	if bafo != null:
		fundo_quadro(im, x3 + 8, y + 56, bafo.get_width() * 4, bafo.get_height() * 4, "st2")
		blit(im, zoom(bafo, 4), x3 + 8, y + 56)
	y += 250
	# --- cor do número
	rot(im, "4. NÚMERO DOURADO (open = Y0 + BRILHO). NO JOGO O NÚMERO NORMAL JÁ É Y1, NÃO BRANCO. 3X, SOBRE O PANO DO RINGUE", 16, y, "y1")
	y += 12
	fundo_quadro(im, 16, y, 1240, 76, "st2")
	var nums := [["NORMAL Y1", "64", "y1", false], ["ABERTO (OPEN) Y0", "96", "y0", true], ["CRÍTICO R3 2X", "210!", "r3", false],
		["BLOQUEADO G3", "12", "g3", false], ["COBERTO", "40", "white", false]]
	var nx := 30
	for q in nums:
		var tmp: Image = L.blank(60, 20)
		var sc := 2 if q[0].begins_with("CRÍTICO") else 1
		L.text(tmp, q[1], 3, 4, q[2], sc, null, "ink")
		blit(im, zoom(tmp, 3), nx, y + 2)
		if q[3]:
			var wn: int = L.text_w(q[1], 1)
			blit(im, zoom(art.glint[1], 3), nx + (3 + wn + 1) * 3, y - 6)
		rot(im, q[0], nx, y + 64, "ink")
		nx += 240
	y += 86
	# --- ícone e troféus
	rot(im, "5. ÍCONE EM PÉ! 16X16 (1X E 6X)       6. TROFÉU PERNA DE BANCO DOURADA: COMUM E ASSINADA (1X E 5X, NO NICHO 64X38 COMO OS OUTROS)", 16, y, "y1")
	y += 12
	fundo_quadro(im, 16, y, 130, 110, "d2")
	blit(im, art.icon, 24, y + 8)
	blit(im, zoom(art.icon, 6), 44, y + 8)
	# o ícone ao lado do texto, como no aviso
	var av: Image = L.blank(80, 20)
	blit(av, art.icon, 0, 2)
	L.text(av, "EM PÉ!", 19, 6, "y1", 1, null, "ink")
	fundo_quadro(im, 156, y, 260, 70, "st2")
	blit(im, zoom(av, 3), 160, y + 6)
	var tx := 430
	for i in 2:
		var t: Image = art.trophy[i]
		var nicho: Image = L.blank(64, 38)
		nicho.fill(L.col("br0"))
		L.R(nicho, 1, 1, 62, 36, "d1")
		blit(nicho, t, 10, 7)
		blit(im, nicho, tx, y)
		blit(im, zoom(t, 5), tx + 70, y)
		rot(im, "COMUM" if i == 0 else "ASSINADA (RARO)", tx, y + 42)
		tx += 70 + 44 * 5 + 20
	y += 160
	# --- envelope
	rot(im, "7. ENVELOPE NA MALA (TEMPLO): 6 HORAS, 2 QUADROS (QUIETO / BRILHO DE 1 PX). 6X, POR CIMA DA MALA DA HORA", 16, y, "y1")
	y += 12
	var ex := 16
	for h in HORAS:
		var mala := png(OUT_TEMPLE + "temple_obj_suitcase_%s.png" % h)
		for k in 2:
			var cmp: Image = L.blank(30, 28)
			if mala != null:
				blit(cmp, mala, 2, 9)
			blit(cmp, art.env[h][k], 2 + ENV_OFF.x, 9 + ENV_OFF.y)
			fundo_quadro(im, ex, y, 30 * 3, 28 * 3, "g1")
			blit(im, zoom(cmp, 3), ex, y)
			ex += 30 * 3 + 4
		rot(im, h.to_upper(), ex - 2 * 94, y + 86)
		ex += 10
	y += 100
	return im.get_region(Rect2i(0, 0, W, y + 10))

## Cena do hangar (a amostra B sem o urso, com o discípulo) + o urso numa pose + peças.
func cena_hangar(passo: String, art: Dictionary) -> Image:
	var bg := png("docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	var im: Image = bg.duplicate() if bg != null else L.blank(640, 360)
	var bx := 360
	var by := 318
	var bench_p := Vector2i(478, 318)
	var bench_q := 3
	var urso := ""
	var uf := 0
	var upos := Vector2i(bx, by)
	var fx := []
	match passo:
		"entra":
			bench_q = 0; urso = "opp_sec_urso_bench_sit"; upos = Vector2i(bench_p.x + BEAR_DX, by)
		"quebra":
			bench_q = 2; urso = "opp_sec_urso_bench_wreck"; upos = Vector2i(bench_p.x + BEAR_DX, by)
			fx.append(["dust", 1, bench_p + Vector2i(-20, 0)])
			fx.append(["dust", 1, bench_p + Vector2i(20, 0)])
		"destrocos":
			bench_q = 3; urso = "opp_sec_urso_bench_wreck"; upos = Vector2i(bench_p.x + BEAR_DX, by)
		"luta":
			bench_q = 3; urso = "opp_sec_urso_idle"
		"em_pe":
			urso = "opp_sec_urso_stand"
		"patada":
			urso = "opp_sec_urso_heavy"; uf = 2
			fx.append(["trail", 0, upos])
		"aberto":
			urso = "opp_sec_urso_open"
		"arranhao":
			urso = "opp_sec_urso_jab"; uf = 2
			fx.append(["claw", 0, upos + Vector2i(-66, -33)])
		"pano_alto":
			urso = ""
		"pano_baixo":
			urso = ""
	var b: Image = art.bench[bench_q]
	blit(im, b, bench_p.x - BPIV.x, bench_p.y - BPIV.y)
	if passo in ["luta", "em_pe", "patada", "aberto", "arranhao", "pano_alto", "pano_baixo"]:
		pass
	if urso != "":
		blit(im, ufr(urso, uf), upos.x - UPIV.x, upos.y - UPIV.y)
	if passo == "pano_alto":
		blit(im, art.cover.alto[5], bx - UPIV.x, by - UPIV.y)
		blit(im, art.cover.alto[1], bx - UPIV.x, by - UPIV.y)
	if passo == "pano_baixo":
		blit(im, art.cover.baixo[5], bx - UPIV.x, by - UPIV.y)
		blit(im, art.cover.baixo[3], bx - UPIV.x, by - UPIV.y)
	for f in fx:
		match f[0]:
			"dust":
				var d: Image = art.dust[f[1]]
				blit(im, d, f[2].x - 16, f[2].y - 13)
			"trail":
				blit(im, art.trail[f[1]], f[2].x - UPIV.x, f[2].y - UPIV.y)
			"claw":
				blit(im, art.claw[f[1]], f[2].x - 16, f[2].y - 10)
	if passo == "patada":
		# a poeira das patas no 'desce' logo depois (mostrada junto para ver o tamanho)
		pass
	if passo == "em_pe":
		var head := Vector2i(bx - 21, by - 106)
		var av: Image = L.blank(80, 20)
		blit(av, art.icon, 0, 2)
		L.text(av, "EM PÉ!", 19, 3, "y1", 2, null, "ink")
		blit(im, av, head.x - 36, head.y - 34)
	if passo == "aberto":
		var bafo := png(URSO + "fx_urso_breath.png")
		if bafo != null:
			var bw := bafo.get_width() / 3
			blit(im, bafo.get_region(Rect2i(bw, 0, bw, bafo.get_height())), bx - 67 - bw / 2, by - 11 - bafo.get_height() / 2)
		# número dourado + brilho, e um normal para comparar
		L.text(im, "96", bx - 56, by - 70, "y0", 1, null, "ink")
		blit(im, art.glint[1], bx - 56 + L.text_w("96") + 1, by - 78)
		L.text(im, "64", bx - 30, by - 86, "y1", 1, null, "ink")
	if passo == "destrocos":
		# E4: a linha pequena que sobe do papel da mesa do juiz (texto do Roteirista, secret_urso_bench_line)
		L.text_center(im, "BANCO DANIFICADO. ANOTADO.", 556, 322, "cream", 1, null, "ink")
	return im

func prancha_cena(art: Dictionary) -> Image:
	var passos := [["entra", "E1-E2: SENTA NO BANCO INTEIRO"], ["quebra", "E3: QUEBRA_B + POEIRA (ELE DESCE 6 PX)"],
		["destrocos", "E4: NOS DESTROÇOS + LINHA DA MESA"], ["luta", "LUTA: DESTROÇOS NO CANTO, URSO DE 4"],
		["em_pe", "S2-S3: EM PÉ! (ÍCONE + TEXTO, Y FIXO)"], ["patada", "P3: PATADA_B + RASTRO DO ARCO"],
		["aberto", "D2-D3: ABERTO, BAFO, NÚMERO DOURADO X NORMAL"], ["arranhao", "A3: RISCOS QUE FICAM NO AR"],
		["pano_alto", "PANO ALTO (MEXE_A), 0,1 S"], ["pano_baixo", "PANO BAIXO (AFUNDA)"]]
	var cw := 330
	var ch := 200
	var k := 2
	var cols := 2
	var W := cols * (cw * k + 16) + 16
	var rows := int(ceil(passos.size() / float(cols)))
	var H := 40 + rows * (ch * k + 30) + 400
	var im: Image = L.blank(W, H)
	im.fill(L.col("d1"))
	L.text(im, "FASE 10D1 - AS PEÇAS EM CENA (HANGAR B APROVADO, SEM MUDAR NADA DELE; RECORTES 2X)", 16, 10, "y1", 2)
	for i in passos.size():
		var c := cena_hangar(passos[i][0], art)
		var cut := c.get_region(Rect2i(256, 140, cw, ch))
		var x := 16 + (i % cols) * (cw * k + 16)
		var y := 40 + (i / cols) * (ch * k + 30)
		blit(im, zoom(cut, k), x, y)
		L.text(im, passos[i][1], x, y + ch * k + 6, "cream")
	# templo: envelope na mala, recorte 4x, de tarde e de noite
	var y2 := 40 + rows * (ch * k + 30)
	L.text(im, "TEMPLO: O ENVELOPE NA ALÇA DA MALA (RECORTE 4X DA CENA DA HORA). TARDE E NOITE", 16, y2, "y1")
	var xx := 16
	for h in ["afternoon", "night"]:
		var tp := png("docs/arte/mockups/fase9c1_templo_hora_%s.png" % h)
		var cena: Image = tp.duplicate() if tp != null else L.blank(640, 360)
		blit(cena, art.env[h][1 if h == "afternoon" else 0], SUITCASE_POS.x + ENV_OFF.x, SUITCASE_POS.y + ENV_OFF.y)
		var cut2 := cena.get_region(Rect2i(0, 130, 150, 80))
		blit(im, zoom(cut2, 4), xx, y2 + 14)
		xx += 600 + 16
	return im.get_region(Rect2i(0, 0, W, y2 + 14 + 320 + 10))

func encaixa(im: Image) -> void:
	for yy in im.get_height():
		for xx in im.get_width():
			var c2 := im.get_pixel(xx, yy)
			if c2.a < 1.0 or cn(c2) == "":
				var best := "ink"
				var bd := 1e9
				for k in L.PAL_HEX:
					var pc: Color = L.col(k)
					var dd := (pc.r - c2.r) ** 2 + (pc.g - c2.g) ** 2 + (pc.b - c2.b) ** 2
					if dd < bd:
						bd = dd
						best = k
				im.set_pixel(xx, yy, L.col(best))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = "--no-assets" in args
	L = load(R + "tools/art/pixel_lib.gd").new()
	TL = load(R + "tools/art/templo_lib.gd").new()
	TL.setup(R)
	var art := gerar()
	var js := FileAccess.open(R + "tools/art/fase10d1_pecas.json", FileAccess.WRITE)
	js.store_string(JSON.stringify({"_sobre": "Fase 10d1 (Diretor de Arte): registro das peças do TORNEIO DO NÃO CONSTA para o UI/UX copiar no manifest (sprites.<chave>) DEPOIS da aprovação do dono. Gerado por tools/art/make_arte_fase10d1_pecas.gd. NÃO foi registrado no manifest.", "sprites": pecas}, "\t", false))
	js.close()
	print("gravado tools/art/fase10d1_pecas.json (", pecas.size(), " peças)")
	DirAccess.make_dir_recursive_absolute(R + "docs/arte/mockups/")
	var p1 := prancha_pecas(art)
	encaixa(p1)
	p1.save_png(R + "docs/arte/mockups/fase10d1_pecas_amostra.png")
	var p2 := prancha_cena(art)
	encaixa(p2)
	p2.save_png(R + "docs/arte/mockups/fase10d1_pecas_em_cena.png")
	print("ok pranchas ", p1.get_size(), " ", p2.get_size())
	quit()
