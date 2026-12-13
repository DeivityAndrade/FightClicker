extends SceneTree
## Fase 10c2 (Diretor de Arte): arte FINAL do pano da passiva O LENÇOL (2ª arte do Gato Preto).
## Mesmo visual da amostra aprovada (tools/art/make_amostra_fase10c2.gd, docs/arte/mockups/fase10c2_pano_amostra.png).
##
## Grava (tudo 1x, paleta de 45, sem alfa parcial, sem modulate; folhas = quadros lado a lado, esquerda para a direita):
##   assets/sprites/chave_mundial/pano/sheet_cover_p.png / _m.png / _g.png   6 quadros: cai, mexe_a, mexe_b, afunda, levanta, sombra
##   assets/sprites/chave_mundial/pano/sheet_fly.png                         4 quadros 48x32: dobrado A, dobrado B, abrindo A, abrindo B
##   assets/sprites/chave_mundial/pano/sheet_floor.png                       1 quadro 36x14: o pano amassado no chão (opcional)
##   assets/sprites/ui/ui_sheet_pip.png                                       4 quadros 7x7: apagado, aceso, clarão, cheio-pisca
##   assets/sprites/ui/passive_sheet.png / _9.png / _locked.png              ícone do pano 16x16, 9x9 e 16x16 trancado
##   assets/sprites/ui/ui_sheet_banner.png / ui_sheet_banner_text.png        placa do aviso DEBAIXO DO PANO! (9-slice e pronta)
##   tools/art/fase10c2_pecas.json                                            registro (tamanhos, pivôs, quadros) para o UI/UX
##   docs/arte/mockups/fase10c2_pano_final.png                                prancha de conferência
##
## O pano é "pendurado" num corpo GENÉRICO em guarda (cabeça, ombros, 2 luvas, virado para a esquerda = para o jogador), um por
## tamanho, então a silhueta é de "alguém por baixo" sem ser de ninguém. Regra de cor (a da amostra): base d1, dobra d2, crista g0,
## fundo ink, borda de luz g1 em cima e à esquerda, barra vermelha costurada (r0/r1/r2 + pontos r3), gato a estêncil g2.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10c2.gd -- <repo>

var L
var P
var R := ""

const OUT := "assets/sprites/chave_mundial/pano/"
const OUT_UI := "assets/sprites/ui/"

# h = altura do corpo que o pano cobre (topo da cabeça até o pivô). Quadro e pivô de base (pés).
const SIZES := {
	"p": {"h": 74, "w": 104, "fh": 96, "piv": Vector2i(52, 90)},
	"m": {"h": 92, "w": 120, "fh": 112, "piv": Vector2i(60, 106)},
	"g": {"h": 116, "w": 144, "fh": 144, "piv": Vector2i(72, 138)},
}
const COVER_FRAMES := ["cai", "mexe_a", "mexe_b", "afunda", "levanta", "sombra"]

const C_INK := "ink"
const C_BASE := "d1"
const C_FOLD := "d2"
const C_CREST := "g0"
const C_RIM := "g1"
const C_STENCIL := "g2"
const HEM := ["r0", "r1", "r2", "r3"]

const GATO := [
	"X.....X",
	"XX...XX",
	"XXXXXXX",
	"X.XXX.X",
	"XXXXXXX",
	".XXXXX.",
]
const GATO_P := [
	"X...X",
	"XXXXX",
	"X.X.X",
	".XXX.",
]

var _cache := {}
var pecas := {}

# ================================================================================================ util
func png(rel: String) -> Image:
	if _cache.has(rel):
		return _cache[rel]
	var im: Image = null
	if FileAccess.file_exists(R + rel):
		im = P.load_png(R + rel)
	_cache[rel] = im
	return im

func fr_of(rel: String, fw: int, fh: int, i: int) -> Image:
	var s := png(rel)
	if s == null:
		print("AVISO falta ", rel)
		return L.blank(fw, fh)
	var n := maxi(1, s.get_width() / fw)
	return s.get_region(Rect2i((i % n) * fw, 0, fw, fh))

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func bayer(x: int, y: int) -> float:
	return (float(L.BAYER[y & 3][x & 3]) + 0.5) / 16.0 - 0.5

func cn(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func zoom(im: Image, k: int) -> Image:
	return P.scaled(im, k)

func layer(rel: String) -> Image:
	if rel == "":
		return null
	var s := png(rel)
	if s == null:
		return null
	return s.get_region(Rect2i(0, 0, 640, 360))

func vazio(im: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or im.get_pixel(x, y).a == 0.0

func cheio(im: Image, x: int, y: int) -> bool:
	return not vazio(im, x, y)

## Contorno ink de 1 px (4 vizinhos) nos pixels transparentes em volta do opaco.
func contorno(im: Image) -> void:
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
		im.set_pixelv(p, L.col(C_INK))

func setc(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, L.col(c))

## Pinta só por cima de pano (não cria pixel novo, não pisa na barra vermelha).
func tinge(im: Image, x: int, y: int, c: String) -> void:
	if cheio(im, x, y) and not (cn(im.get_pixel(x, y)) in HEM):
		im.set_pixel(x, y, L.col(c))

func paleta_ok(im: Image, nome: String) -> bool:
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.a < 1.0 or cn(c) == "":
				print("ERRO paleta/alfa em ", nome, " (", x, ",", y, ") ", c)
				return false
	return true

func salva(im: Image, rel: String) -> void:
	paleta_ok(im, rel)
	DirAccess.make_dir_recursive_absolute((R + rel).get_base_dir())
	im.save_png(R + rel)
	print("gravado ", rel, " ", im.get_size())

func registra(id: String, rel: String, fw: int, fh: int, n: int, piv: Vector2i, fps: float, note: String, extra := {}) -> void:
	var d := {"rel": rel, "frame_size": [fw, fh], "frames": n, "pivot": [piv.x, piv.y], "fps": fps, "note": note}
	for k in extra:
		d[k] = extra[k]
	pecas[id] = d

# ================================================================================================ o corpo genérico
func pt(sz: Dictionary, fx: float, fy: float) -> Vector2:
	var piv: Vector2i = sz.piv
	return Vector2(piv.x + fx * float(sz.h), piv.y - fy * float(sz.h))

func grosso(im: Image, a: Vector2, b: Vector2, r: float) -> void:
	var n := int((b - a).length()) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		L.ellipse(im, p.x, p.y, r, r, "white")

## Máscara do corpo debaixo do pano. pose: guarda | empurra_frente | empurra_tras | tranco | sobe
func corpo(sz: Dictionary, pose: String) -> Image:
	var im: Image = L.blank(sz.w, sz.fh)
	var H := float(sz.h)
	var hx := -0.03
	var hy := 0.89
	var ff := Vector2(-0.27, 0.78)     # luva da frente
	var fe := Vector2(-0.22, 0.62)     # cotovelo da frente
	var bf := Vector2(-0.10, 0.84)     # luva de trás (no queixo)
	var be := Vector2(0.02, 0.62)
	var lift := 0.0
	match pose:
		"empurra_frente":
			ff = Vector2(-0.38, 0.66); fe = Vector2(-0.26, 0.64); hx = -0.01
		"empurra_tras":
			bf = Vector2(0.31, 0.64); be = Vector2(0.20, 0.66); ff = Vector2(-0.24, 0.80); hx = -0.06
		"tranco":
			hx = 0.02; hy = 0.88; ff = Vector2(-0.20, 0.74); fe = Vector2(-0.16, 0.60); bf = Vector2(-0.04, 0.80)
		"sobe":
			lift = 0.05
	var r := 0.105 * H
	var hc := pt(sz, hx, hy + lift)
	L.ellipse(im, hc.x, hc.y, r, r * 1.05, "white")
	# pescoço, ombros, tronco
	var sl := pt(sz, -0.17, 0.76 + lift)
	var sr := pt(sz, 0.19, 0.76 + lift)
	grosso(im, pt(sz, hx * 0.5, 0.80 + lift), pt(sz, 0.0, 0.70 + lift), 0.07 * H)
	grosso(im, sl, sr, 0.055 * H)
	L.trap(im, int(sl.y), int(pt(sz, 0, 0.42).y), sl.x + 2, sr.x - 2, pt(sz, -0.14, 0).x, pt(sz, 0.15, 0).x, "white")
	# braços em guarda
	grosso(im, pt(sz, -0.14, 0.74 + lift), pt(sz, fe.x, fe.y + lift), 0.045 * H)
	grosso(im, pt(sz, fe.x, fe.y + lift), pt(sz, ff.x, ff.y + lift), 0.04 * H)
	L.ellipse(im, pt(sz, ff.x, ff.y + lift).x, pt(sz, ff.x, ff.y + lift).y, 0.07 * H, 0.068 * H, "white")
	grosso(im, pt(sz, 0.14, 0.74 + lift), pt(sz, be.x, be.y + lift), 0.045 * H)
	grosso(im, pt(sz, be.x, be.y + lift), pt(sz, bf.x, bf.y + lift), 0.04 * H)
	L.ellipse(im, pt(sz, bf.x, bf.y + lift).x, pt(sz, bf.x, bf.y + lift).y, 0.064 * H, 0.062 * H, "white")
	return im

# ================================================================================================ o pano vestido
## Pano pendurado na máscara `fr` (do tamanho do quadro, pivô `piv`).
## modo: "chao" (caído até o chão), "cai" (sino abrindo, a meio caminho), "levanta" (puxado pela barra, barra no alto).
## Devolve SEM contorno (quem chama acrescenta marcas e fecha o contorno).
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
	var slope := 6.0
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
				# sino caindo: a barra a meio caminho, as pontas um pouco mais baixas (ainda descendo pelos lados)
				h0 = yf - H * 0.36 + absf(x - cx) * 0.22 + sin(x * 0.42 + ph) * 2.2
			"levanta":
				# a barra subiu até a cintura; as pontas sobem mais (puxadas para cima e para fora)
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
				c = C_INK if k == 3 else C_BASE   # o avesso aparece: forro escuro logo acima da barra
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
	# borda de luz: em cima g1/g0, lado esquerdo g0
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

func estencil(im: Image, head_s: int, ytop: float, H: float) -> void:
	var g: Array = GATO if H >= 85 else GATO_P
	var gw: int = (g[0] as String).length()
	var gx := head_s - gw / 2
	var gy := int(ytop) + int(H * 0.11)
	for j in g.size():
		for i in gw + 2:
			if vazio(im, gx + i - 1, gy + j):
				return
	for j in g.size():
		for i in gw:
			if g[j][i] == "X":
				im.set_pixel(gx + i, gy + j, L.col(C_STENCIL if (i + j) % 5 != 0 else C_RIM))

## Vinco de tensão: o pano esticado de um ponto (luva que empurra) até a barra. Crista g0/g1 com sombra ink do lado de baixo.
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

## O afundado do soco: covinha do lado do jogador (esquerda), na altura do peito, com vincos saindo dela.
func afundado(im: Image, sz: Dictionary) -> void:
	var H := float(sz.h)
	var cy := int(pt(sz, 0, 0.60).y)
	var lx := 0
	while lx < im.get_width() and vazio(im, lx, cy):
		lx += 1
	var ry := H * 0.10
	var rx := H * 0.075
	var c := Vector2(lx + rx * 0.55, cy)
	# a borda da esquerda entra (o soco empurra o pano)
	for y in range(int(cy - ry), int(cy + ry) + 1):
		var dy := (y - cy) / ry
		var k := int(round(3.0 * (1.0 - dy * dy)))
		var x0 := 0
		while x0 < im.get_width() and vazio(im, x0, y):
			x0 += 1
		for i in k:
			if cheio(im, x0 + i, y) and not (cn(im.get_pixel(x0 + i, y)) in HEM):
				im.set_pixel(x0 + i, y, Color(0, 0, 0, 0))
	# covinha: fundo ink em cima/esquerda, d1 no meio, borda de baixo/direita clara (luz de cima-esquerda bate na parede de baixo)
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
	# vincos que saem da covinha (o pano puxado para dentro)
	var alvos := [Vector2(c.x + H * 0.28, cy - H * 0.20), Vector2(c.x + H * 0.33, cy + H * 0.08),
		Vector2(c.x + H * 0.14, cy + H * 0.36), Vector2(c.x + H * 0.02, cy - H * 0.24)]
	for a in alvos:
		var dirv: Vector2 = (a - c).normalized()
		vinco(im, c + dirv * rx * 0.9, a, false)

func cover_frame(sz: Dictionary, quadro: String) -> Image:
	var H := float(sz.h)
	var piv: Vector2i = sz.piv
	if quadro == "sombra":
		var sh: Image = L.blank(sz.w, sz.fh)
		var rx := int(H * 0.33) + 3
		L.ellipse_dither(sh, piv.x - 1, piv.y + 1, rx, 3, "ink", 0)
		L.ellipse(sh, piv.x - 1, piv.y + 1, rx - 5, 2, "ink")
		return sh
	var pose := "guarda"
	var modo := "chao"
	var ph := 0.0
	match quadro:
		"cai":
			modo = "cai"; ph = 0.9
		"mexe_a":
			pose = "empurra_frente"; ph = 0.35
		"mexe_b":
			pose = "empurra_tras"; ph = -0.45
		"afunda":
			pose = "tranco"; ph = 0.15
		"levanta":
			pose = "sobe"; modo = "levanta"; ph = 1.4
	var m := corpo(sz, pose)
	var d := drape(m, piv, H, modo, ph)
	var im: Image = d.im
	var t1: PackedFloat32Array = d.t1
	estencil(im, d.head_s, t1[d.head_s], H)
	var hem: PackedInt32Array = d.hem
	match quadro:
		"mexe_a":
			var f := pt(sz, -0.38, 0.66)
			vinco(im, f + Vector2(2, 1), Vector2(f.x + H * 0.30, hem[int(f.x + H * 0.30)] - 4))
			vinco(im, f + Vector2(1, 3), Vector2(f.x + H * 0.10, hem[int(f.x + H * 0.10)] - 4))
			vinco(im, f + Vector2(3, -2), pt(sz, -0.06, 0.86), false)
		"mexe_b":
			var f2 := pt(sz, 0.31, 0.64)
			vinco(im, f2 + Vector2(-2, 1), Vector2(f2.x - H * 0.32, hem[int(f2.x - H * 0.32)] - 4))
			vinco(im, f2 + Vector2(-1, 3), Vector2(f2.x - H * 0.08, hem[int(f2.x - H * 0.08)] - 4))
			vinco(im, f2 + Vector2(-3, -2), pt(sz, 0.0, 0.86), false)
		"afunda":
			afundado(im, sz)
		"levanta":
			# pano juntando no alto: 2 vincos horizontais curvos (franzido) logo abaixo dos ombros
			for k in 2:
				var yy := pt(sz, 0, 0.66 - k * 0.09).y
				for x in range(int(pt(sz, -0.30, 0).x), int(pt(sz, 0.30, 0).x)):
					var y := int(yy + sin(x * 0.35 + k) * 1.5)
					if (x + k) % 5 != 0:
						tinge(im, x, y, C_CREST)
						tinge(im, x, y + 1, C_INK)
	contorno(im)
	return im

# ================================================================================================ o pano voando
func pano_voando(im: Image, a0: Vector2, a1: Vector2, b0: Vector2, b1: Vector2, bojo: float, ph: float, amassa := 0.0) -> void:
	var tmp: Image = L.blank(im.get_width(), im.get_height())
	var ln := maxf((a0 - b0).length(), (a1 - b1).length())
	var wd := maxf((a0 - a1).length(), (b0 - b1).length())
	var NU := int(ln * 2.6) + 4
	var NV := int(wd * 2.6) + 4
	var lado := {}
	for iv in NV + 1:
		var v := float(iv) / NV
		for iu in NU + 1:
			var u := float(iu) / NU
			var a := a0.lerp(a1, v)
			var b := b0.lerp(b1, v)
			var dirv := (b - a).normalized()
			var nrm := Vector2(dirv.y, -dirv.x)
			if nrm.y > 0:
				nrm = -nrm
			var onda := sin(v * PI * (2.6 + amassa * 2.0) + ph) * (2.0 + amassa * 3.0) * u
			var pos := a.lerp(b, u) + nrm * (sin(PI * u) * bojo * (1.0 - 0.35 * absf(v - 0.5))) + dirv * onda
			pos += nrm * sin(u * PI * 3.0 + v * 2.0 + ph) * amassa * 3.0
			var x := int(round(pos.x))
			var y := int(round(pos.y))
			if x < 0 or y < 0 or x >= tmp.get_width() or y >= tmp.get_height():
				continue
			var f := sin(u * PI * 3.4 - v * 1.6 + ph)
			var val := 0.55 * f + (0.35 - v * 0.7) * 0.6 + bayer(x, y) * 0.22
			if u < 0.1:
				val -= 0.35
			var c := C_BASE
			if val < -0.45:
				c = C_INK
			elif val < 0.0:
				c = C_BASE
			elif val < 0.38:
				c = C_FOLD
			elif val < 0.7:
				c = C_CREST
			else:
				c = C_RIM
			var borda := u > 1.0 - 2.0 / ln or v < 1.5 / wd or v > 1.0 - 1.5 / wd
			if borda and u > 0.12:
				c = HEM[2] if val > 0.1 else HEM[1]
				if (iu + iv) % 9 == 0:
					c = HEM[3]
			tmp.set_pixel(x, y, L.col(c))
			lado[Vector2i(x, y)] = true
	var w := tmp.get_width()
	var h := tmp.get_height()
	var fura := []
	for k in lado:
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			var q: Vector2i = k + d
			var q2: Vector2i = k + d * 2
			if q2.x < w and q2.y < h and tmp.get_pixelv(q).a == 0.0 and tmp.get_pixelv(q2).a > 0.0:
				fura.append([q, tmp.get_pixelv(k)])
	for f in fura:
		tmp.set_pixelv(f[0], f[1])
	var rim := []
	for k in lado:
		if k.y > 0 and tmp.get_pixel(k.x, k.y - 1).a == 0.0 and not (cn(tmp.get_pixelv(k)) in HEM):
			rim.append(k)
	for k in rim:
		tmp.set_pixelv(k, L.col(C_RIM))
	contorno(tmp)
	blit(im, tmp, 0, 0)

## O pano dobrado (trouxa) girando: elipse torta com 2 calombos, dobras pela luz de cima-esquerda e a barra vermelha cruzando.
func trouxa(im: Image, c: Vector2, ang: float, a: float, b: float, ph: float) -> void:
	var tmp: Image = L.blank(im.get_width(), im.get_height())
	var ca := cos(ang)
	var sa := sin(ang)
	var lumps := [[Vector2(0, 0), 1.0], [Vector2(a * 0.55, -b * 0.35), 0.55], [Vector2(-a * 0.5, b * 0.3), 0.5]]
	for y in tmp.get_height():
		for x in tmp.get_width():
			var p := Vector2(x + 0.5, y + 0.5) - c
			var q := Vector2(p.x * ca + p.y * sa, -p.x * sa + p.y * ca)
			var dentro := false
			var nmax := 0.0
			for lp in lumps:
				var o: Vector2 = lp[0]
				var s: float = lp[1]
				var nx: float = (q.x - o.x) / (a * s)
				var ny: float = (q.y - o.y) / (b * s)
				var dd := nx * nx + ny * ny
				if dd <= 1.0:
					dentro = true
					nmax = maxf(nmax, 1.0 - dd)
			if not dentro:
				continue
			var luz := -(p.x * 0.6 + p.y * 0.8) / a
			var v := luz * 0.7 + 0.45 * sin(q.x * 0.9 + q.y * 0.5 + ph) + bayer(x, y) * 0.2 - 0.1
			var col := C_BASE
			if v < -0.55:
				col = C_INK
			elif v < 0.0:
				col = C_BASE
			elif v < 0.4:
				col = C_FOLD
			elif v < 0.75:
				col = C_CREST
			else:
				col = C_RIM
			# a barra vermelha enrolada: uma faixa em S pelo meio da trouxa
			var faixa := q.y - sin(q.x * 0.45 + ph) * b * 0.45
			if absf(faixa) < 1.2:
				col = HEM[2] if luz > 0.0 else HEM[1]
				if int(q.x + 20) % 4 == 0:
					col = HEM[3]
			elif absf(faixa - 1.6) < 0.6:
				col = HEM[0]
			tmp.set_pixel(x, y, L.col(col))
	contorno(tmp)
	blit(im, tmp, 0, 0)

func fly_frame(i: int) -> Image:
	var im: Image = L.blank(48, 32)
	match i:
		0:
			trouxa(im, Vector2(24, 16), -0.45, 11.0, 6.5, 0.0)
		1:
			# girou meio quarto e uma ponta já se solta para trás (à esquerda, de onde veio)
			pano_voando(im, Vector2(22, 11), Vector2(23, 23), Vector2(5, 6), Vector2(3, 18), 2.5, 1.2, 0.6)
			trouxa(im, Vector2(28, 17), 0.75, 10.0, 6.0, 1.7)
		2:
			# abrindo: a borda da frente (direita) solta, a de trás ainda enrolada
			pano_voando(im, Vector2(6, 22), Vector2(9, 28), Vector2(34, 3), Vector2(44, 19), 7.0, 0.4, 0.3)
			trouxa(im, Vector2(9, 24), 0.3, 5.5, 4.0, 2.4)
		3:
			# aberto em cima da cabeça dele, a onda passando de trás para a frente
			pano_voando(im, Vector2(3, 10), Vector2(6, 23), Vector2(31, 5), Vector2(45, 27), -5.0, 1.9, 0.6)
	return im

## O pano amassado no chão (36x14, pivô 18,13): montinho com 3 calombos, vincos, a barra vermelha aparecendo na frente.
func floor_frame() -> Image:
	var W := 36
	var Hh := 14
	var fy := 12
	var im: Image = L.blank(W, Hh)
	var alt := PackedFloat32Array()
	alt.resize(W)
	for x in W:
		var u := (x - 17.5) / 16.5
		var h := 0.0
		if absf(u) < 1.0:
			h = 4.0 * cos(u * PI * 0.5)
			h += 3.2 * exp(-pow((x - 12.0) / 4.0, 2.0))
			h += 2.2 * exp(-pow((x - 23.0) / 3.5, 2.0))
			h += 1.0 * exp(-pow((x - 30.0) / 2.0, 2.0))
		alt[x] = h
	for x in W:
		if alt[x] < 0.8:
			continue
		var top := fy - int(round(alt[x]))
		var incl := (alt[mini(x + 1, W - 1)] - alt[maxi(x - 1, 0)]) * 0.5
		for y in range(top, fy + 1):
			var e := y - top
			var v := incl * 0.9 - 0.15 + bayer(x, y) * 0.2
			if e == 0:
				v += 0.6
			var col := C_BASE
			if v < -0.5:
				col = C_INK
			elif v < 0.05:
				col = C_BASE
			elif v < 0.45:
				col = C_FOLD
			elif v < 0.8:
				col = C_CREST
			else:
				col = C_RIM
			# vale entre calombos: vinco escuro
			if x > 0 and x < W - 1 and alt[x] < alt[x - 1] and alt[x] < alt[x + 1] and e > 0:
				col = C_INK
			im.set_pixel(x, y, L.col(col))
	# a barra vermelha: sai por baixo na frente, ondulando, e uma ponta dobrada para cima à direita
	for x in range(5, 31):
		var y := fy - 1 - int(round(sin(x * 0.5) * 0.8 + 0.4))
		if cheio(im, x, y):
			setc(im, x, y, HEM[2] if x % 3 != 0 else HEM[3])
			setc(im, x, y + 1, HEM[1])
	for k in 4:
		setc(im, 27 + k, fy - 4 - k, HEM[2] if k % 2 == 0 else HEM[1])
		setc(im, 27 + k, fy - 3 - k, C_FOLD)
	contorno(im)
	return im

# ================================================================================================ HUD, ícones, placa
func mapa(rows: Array) -> Image:
	var leg := {"k": C_INK, "d": C_BASE, "f": C_FOLD, "g": C_CREST, "R": C_RIM, "s": C_STENCIL, "r": HEM[1], "y": HEM[3], "o": HEM[0], "e": HEM[2]}
	var im: Image = L.blank((rows[0] as String).length(), rows.size())
	for y in rows.size():
		for x in (rows[y] as String).length():
			var ch: String = rows[y][x]
			if leg.has(ch):
				im.set_pixel(x, y, L.col(leg[ch]))
	return im

func icone16() -> Image:
	return mapa([
		"................",
		"......kkkk......",
		".....kRRgdk.....",
		"....kRgdddkk....",
		"....kgdgfgdk....",
		"...kgdfsdsfdk...",
		"...kgdfsssddk...",
		"..kgddfddfdddk..",
		"..kgdfddddfddk..",
		"..kgdfddddfddk..",
		".kgdfdddddfdddk.",
		".kgdfddddfddddk.",
		".keeeeeeeeeeeek.",
		".kryryryryryrrk.",
		".kkkkkkkkkkkkkk.",
		"................",
	])

func icone9() -> Image:
	return mapa([
		"...kkk...",
		"..kRgdk..",
		"..kgfdk..",
		".kgdfddk.",
		".kgdfddk.",
		"kgdfdddk.",
		"keeeeeek.",
		"kryryryk.",
		"kkkkkkkk.",
	])

func trancado(src: Image) -> Image:
	var troca := {"d1": "d1", "d2": "d2", "g0": "g0", "g1": "g1", "g2": "g1", "r0": "d2", "r1": "g0", "r2": "g1", "r3": "g2"}
	var im: Image = src.duplicate()
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var n := cn(c)
			if troca.has(n):
				im.set_pixel(x, y, L.col(troca[n]))
	# cadeadinho no canto de baixo à direita (como os outros _locked: leitura de "ainda não")
	var cad := ["..kkk..", ".kg.gk.", "kkkkkkk", "kgcccgk", "kgcRcgk", "kkkkkkk"]
	for j in cad.size():
		for i in 7:
			var ch: String = cad[j][i]
			var col := ""
			match ch:
				"k": col = "ink"
				"g": col = "g2"
				"c": col = "g3"
				"R": col = "ink"
			if col != "":
				im.set_pixel(9 + i, 10 + j, L.col(col))
	return im

## Pontinho 7x7: 0 apagado (d2, borda g0), 1 aceso (vermelho do debrum, borda cream), 2 clarão, 3 cheio-pisca.
func pip_frame(i: int) -> Image:
	var im: Image = L.blank(7, 7)
	var borda := "g0" if i == 0 else "cream"
	for y in 7:
		for x in 7:
			var canto := (x == 0 or x == 6) and (y == 0 or y == 6)
			if canto:
				continue
			var ed := x == 0 or y == 0 or x == 6 or y == 6
			var c := borda
			if not ed:
				match i:
					0:
						c = "d2"
						if y == 5:
							c = "d1"
					1:
						c = "r2"
						if x == 1 and y == 1 or (x == 2 and y == 1) or (x == 1 and y == 2):
							c = "r3"
						elif y == 5 or x == 5:
							c = "r1"
					2:
						c = "white"
						if y == 5 or x == 5:
							c = "cream"
					3:
						c = "r3"
						if x <= 2 and y <= 2 and x + y <= 3:
							c = "white"
						elif y == 5 or x == 5:
							c = "r2"
			im.set_pixel(x, y, L.col(c))
	if i == 0:
		im.set_pixel(1, 1, L.col("g0"))
	return im

## Placa do aviso: 18x13, 9-slice 6/3/6/3 (meio 6 px = 2 períodos da costura de 3 px: usar axis_stretch TILE na horizontal).
func banner(w: int) -> Image:
	var im: Image = L.blank(w, 13)
	L.R(im, 0, 0, w, 13, "ink")
	L.R(im, 1, 1, w - 2, 11, "d1")
	L.R(im, 1, 1, w - 2, 1, "g0")
	L.R(im, 1, 9, w - 2, 1, "r0")
	L.R(im, 1, 10, w - 2, 2, "r1")
	for i in range(3, w - 3, 3):
		L.P(im, i, 10, "r3")
	# cantos chanfrados (1 px) para não parecer tarja de TV
	for p in [Vector2i(0, 0), Vector2i(w - 1, 0), Vector2i(0, 12), Vector2i(w - 1, 12)]:
		im.set_pixelv(p, Color(0, 0, 0, 0))
	return im

func banner_texto(s: String) -> Image:
	var tw: int = L.text_w(s, 1)
	var w := tw + 12
	var im := banner(w)
	L.text(im, s, 6, 2, "white")
	return im

# ================================================================================================ o capuz (cartão da 2ª arte)
func _tri(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var d1 := (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y)
	var d2 := (p.x - c.x) * (b.y - c.y) - (b.x - c.x) * (p.y - c.y)
	var d3 := (p.x - a.x) * (c.y - a.y) - (c.x - a.x) * (p.y - a.y)
	var neg := d1 < 0 or d2 < 0 or d3 < 0
	var pos := d1 > 0 or d2 > 0 or d3 > 0
	return not (neg and pos)

## O CAPUZ do Gato Preto: capuz breu com 2 orelhas de gato, a boca do capuz escura, a faixa vermelha no pescoço e a
## barra costurada embaixo. Desenhado em coordenadas normalizadas (vale para 28x30, 16x16 e 9x9).
## y0/y1 = faixa vertical que o capuz ocupa (0..1 da altura). prego = desenha o prego e a alça no alto.
func capuz(W: int, H: int, y0: float, y1: float, prego: bool) -> Image:
	var im: Image = L.blank(W, H)
	var cx := W / 2.0
	var hh := (y1 - y0) * H
	for y in H:
		for x in W:
			var u := (x + 0.5 - cx) / (W / 2.0)
			var v := (y + 0.5 - y0 * H) / hh
			if v < 0.0 or v > 1.0:
				continue
			var pp := Vector2(u, v)
			var cabeca := pow(u / 0.50, 2) + pow((v - 0.43) / 0.25, 2) <= 1.0
			var orelha := _tri(pp, Vector2(-0.52, 0.34), Vector2(-0.50, 0.0), Vector2(-0.12, 0.22)) or _tri(pp, Vector2(0.52, 0.34), Vector2(0.50, 0.0), Vector2(0.12, 0.22))
			var meia := lerpf(0.46, 0.94, clampf((v - 0.56) / 0.44, 0.0, 1.0))
			var capa := v >= 0.56 and absf(u) <= meia
			if not (cabeca or orelha or capa):
				continue
			var luz := -u * 0.55 - (v - 0.5) * 0.3 + bayer(x, y) * 0.25
			if capa and v > 0.72:
				luz += 0.35 * sin(u * 9.0 + 0.6)
			var c := C_BASE
			if luz < -0.42:
				c = C_INK
			elif luz < -0.02:
				c = C_BASE
			elif luz < 0.3:
				c = C_FOLD
			else:
				c = C_CREST
			if orelha and not cabeca:
				c = C_FOLD if u < 0 else C_BASE
				if _tri(pp, Vector2(-0.44, 0.27), Vector2(-0.44, 0.10), Vector2(-0.24, 0.22)) or _tri(pp, Vector2(0.44, 0.27), Vector2(0.44, 0.10), Vector2(0.24, 0.22)):
					c = HEM[0]   # o miolo da orelha
			# a boca do capuz (vazia: escuro com o forro d1 embaixo)
			var bo := pow(u / 0.28, 2) + pow((v - 0.46) / 0.15, 2)
			if bo <= 1.0:
				c = C_INK
				if v > 0.52 and bo > 0.35:
					c = C_BASE
			elif bo <= 1.7 and v < 0.46 and u < 0.05:
				c = C_CREST   # a beirada iluminada da boca
			# faixa vermelha no pescoço e barra costurada
			if capa and v >= 0.62 and v <= 0.71:
				c = HEM[2] if u < -0.1 else HEM[1]
			if capa and v > 1.0 - 1.6 / hh:
				c = HEM[1]
				if x % 3 == 1:
					c = HEM[3]
			im.set_pixel(x, y, L.col(c))
	var rim := []
	for y in H:
		for x in W:
			if cheio(im, x, y) and not (cn(im.get_pixel(x, y)) in HEM) and cn(im.get_pixel(x, y)) != C_INK:
				if (vazio(im, x - 1, y) or vazio(im, x, y - 1)) and x < cx:
					rim.append(Vector2i(x, y))
	for q in rim:
		im.set_pixelv(q, L.col(C_RIM))
	if prego:
		# a alça de barbante sai de trás das orelhas até o prego
		var ty := int(y0 * H)
		for k in range(1, ty + 1):
			setc(im, int(cx) - 1 - (k % 2), ty - k + 1, "g1")
		L.R(im, int(cx) - 2, 0, 3, 1, "g3")
		setc(im, int(cx) - 1, 1, "g2")
	contorno(im)
	if prego:
		# o prego por cima do contorno
		L.R(im, int(cx) - 2, 0, 3, 1, "g3")
		setc(im, int(cx) - 2, 0, "g2")
	return im

func capuz_9() -> Image:
	return mapa([
		".k.....k.",
		"kfk...kdk",
		"kgfkkkddk",
		"kgf.k.ddk".replace(".", "k"),
		"kgkkkkkdk",
		"kgdkkkddk",
		"keeeeeerk",
		"kgfdddddk",
		"kryryryrk",
	])

# ================================================================================================ gerar e registrar
func gerar() -> Dictionary:
	var out := {}
	for k in SIZES:
		var sz: Dictionary = SIZES[k]
		var sheet: Image = L.blank(sz.w * COVER_FRAMES.size(), sz.fh)
		var frames := []
		for i in COVER_FRAMES.size():
			var f := cover_frame(sz, COVER_FRAMES[i])
			frames.append(f)
			blit(sheet, f, i * sz.w, 0)
		out["cover_" + k] = frames
		var rel: String = OUT + "sheet_cover_%s.png" % k
		salva(sheet, rel)
		var piv: Vector2i = sz.piv
		var hem_w := 0
		var mexe: Image = frames[1]
		var used := mexe.get_used_rect()
		hem_w = used.size.x
		registra("sheet_cover_" + k, rel.trim_prefix("assets/sprites/"), sz.w, sz.fh, 6, piv, 0.0,
			"Fase 10c2: o pano O LENÇOL vestido no adversário, tamanho %s (cobre corpo de até %d px de altura; topo do pano %d px acima do pivô, largura na barra %d px). Pivô de base = o pivô dos pés do adversário: desenhar com o pivô do pano NO pivô dele. Com o pano em cena (de mexe_a até levanta) esconder o sprite e a sombra dele e desenhar o quadro 5 (sombra) atrás do pano. Mesmo pano de dia e de noite, sem modulate." % [k.to_upper(), int(sz.h) + 4, piv.y - used.position.y, hem_w],
			{"frame_names": COVER_FRAMES, "body_height": sz.h, "size_by_height": [78, 96, 124],
			"size_by_height_note": "Aceito pelo Produtor (2026-12-12): sheet_view.size_by_height = [78, 96, 124]. Altura de guarda do adversário <= 78 usa P, <= 96 usa M, o resto G (o maior hoje é o Visitante, 112).",
			"frames_note": "0 cai (L3 0,20-0,25 s: abrindo para baixo, o sprite dele ainda à vista por baixo), 1 mexe_a / 2 mexe_b (C2: alternar a 5 qps enquanto coberto; mexe_a = braço empurra para a frente/esquerda, mexe_b = para trás/direita), 3 afunda (C3: 1 quadro de 0,1 s a cada acerto seu, depois volta ao mexe da vez; a covinha fica do lado do jogador), 4 levanta (S1 1,50-1,60 s e a saída do K.O./gongo: a barra sobe até a cintura; o sprite dele no quadro dano aparece POR BAIXO e o pano por cima), 5 sombra (sombra própria no chão, atrás do pano, de cai até levanta)."})
	var fly: Image = L.blank(48 * 4, 32)
	var flys := []
	for i in 4:
		var f2 := fly_frame(i)
		flys.append(f2)
		blit(fly, f2, i * 48, 0)
	out["fly"] = flys
	salva(fly, OUT + "sheet_fly.png")
	registra("sheet_fly", "chave_mundial/pano/sheet_fly.png", 48, 32, 4, Vector2i(24, 16), 20.0,
		"Fase 10c2: o pano voando (L2 e S2), um tamanho só para P/M/G. Pivô no centro. Ida (L2, 0,10-0,20 s): quadros 0,1 no arco do ombro de trás do jogador até o alto da cabeça dele e 2,3 já em cima da cabeça (topo do pano coberto, pivô ~16 px acima do topo do sheet_cover). Volta (S2, 1,60-1,70 s): quadros 1,0 voltando ao ombro, espelhado (flip_h). Desenhar por cima do adversário e atrás das cordas da frente.",
		{"frame_names": ["dobrado_a", "dobrado_b", "abrindo_a", "abrindo_b"],
		"frames_note": "0 dobrado (trouxa com a barra vermelha enrolada), 1 dobrado girando com uma ponta soltando, 2 abrindo (borda da frente solta), 3 aberto com a onda. 20 qps = 4 quadros em 0,2 s; com só 0,1 s de voo, usar 0,1,2,3 a 40 qps ou pular para 1,3."})
	var fl := floor_frame()
	out["floor"] = fl
	salva(fl, OUT + "sheet_floor.png")
	registra("sheet_floor", "chave_mundial/pano/sheet_floor.png", 36, 14, 1, Vector2i(18, 12), 0.0,
		"Fase 10c2 (OPCIONAL): o pano amassado no chão, para quando o pano for arrancado no K.O. e a tela quiser deixá-lo caído atrás do jogador em vez de voltar ao ombro. Pivô = ponto do chão (pés). O storyboard padrão (S2) não usa.")
	var pips: Image = L.blank(28, 7)
	for i in 4:
		blit(pips, pip_frame(i), i * 7, 0)
	salva(pips, OUT_UI + "ui_sheet_pip.png")
	registra("ui_sheet_pip", "ui/ui_sheet_pip.png", 7, 7, 4, Vector2i(3, 3), 0.0,
		"Fase 10c2: os 3 pontinhos da passiva O LENÇOL ao lado da SUA vida, passo 9 px, depois do ícone passive_sheet_9 (como o Embalo). Evento sheet = quantos acesos (0-3).",
		{"step_px": 9, "count": 3, "frame_names": ["apagado", "aceso", "clarao", "cheio"],
		"frames_note": "0 apagado; 1 aceso; 2 clarão (1 quadro de 0,1 s quando acende, depois 1); 3 cheio (L1: os 3 alternam 1/3 uma vez; na espera de 'cheio sem tempo' alternam 1/3 a 2 qps). Coberto: apagam um por um (1 a cada 0,4 s) do último para o primeiro."})
	var i16 := icone16()
	var i9 := icone9()
	salva(i16, OUT_UI + "passive_sheet.png")
	salva(i9, OUT_UI + "passive_sheet_9.png")
	salva(trancado(i16), OUT_UI + "passive_sheet_locked.png")
	registra("passive_sheet", "ui/passive_sheet.png", 16, 16, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: ícone da passiva O LENÇOL (tipo sheet) 16x16: o pano dobrado com o gato a estêncil e a barra vermelha costurada. Sobe junto com o aviso DEBAIXO DO PANO! e vai na prévia/cartão da passiva.")
	registra("passive_sheet_9", "ui/passive_sheet_9.png", 9, 9, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: o mesmo pano 9x9 para o HUD (antes dos 3 pontinhos), a prévia e o motivo da derrota.")
	registra("passive_sheet_locked", "ui/passive_sheet_locked.png", 16, 16, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: o ícone 16x16 em cinza com cadeadinho, como os outros passive_*_locked.")
	var bn := banner(18)
	salva(bn, OUT_UI + "ui_sheet_banner.png")
	registra("ui_sheet_banner", "ui/ui_sheet_banner.png", 18, 13, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: placa do aviso DEBAIXO DO PANO! (fight_pano_banner). 9-slice margens 6/3/6/3 (esq/cima/dir/baixo), meio horizontal em TILE (a costura r3 tem período 3). Texto pela UI: white 1x, y 2, centralizado, 6 px de folga em cada lado. Altura 13. Sobe 8 px do alto do pano e some em 0,7 s, como os outros avisos.",
		{"patch_margins": [6, 3, 6, 3], "axis_stretch_h": "tile"})
	var bt := banner_texto("DEBAIXO DO PANO!")
	salva(bt, OUT_UI + "ui_sheet_banner_text.png")
	registra("ui_sheet_banner_text", "ui/ui_sheet_banner_text.png", bt.get_width(), 13, 1, Vector2i(bt.get_width() / 2, 13), 0.0,
		"Fase 10c2: a placa já escrita DEBAIXO DO PANO! (para usar se a UI preferir imagem pronta). Pivô no meio de baixo: colocar 4 px acima do topo do pano.")
	out["banner_text"] = bt
	var cap := capuz(28, 30, 0.12, 1.0, true)
	salva(cap, OUT_UI + "mural_portrait_capuz.png")
	registra("mural_portrait_capuz", "ui/mural_portrait_capuz.png", 28, 30, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: o CAPUZ do Gato Preto pendurado num prego, no lugar do busto do mentor na fileira 2ª ARTE (PLANO B) da janela de arte (3ª opção, gato_preto, ENSINA: O CAPUZ). Mesmo formato do busto (28x30, fundo transparente): a UI usa no mesmo lugar e na mesma escala do BustoMentor.rect (k 0,5 = 14x15, x 14, y 1); as formas são de 2 px para ler na metade. Capuz breu com orelhas de gato, boca vazia, faixa vermelha e barra costurada (a família do pano O LENÇOL).")
	var ic := capuz(16, 16, 0.0, 1.0, false)
	salva(ic, OUT_UI + "art_gato_preto.png")
	registra("art_gato_preto", "ui/art_gato_preto.png", 16, 16, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: ícone da arte O GATO PRETO (linhagem.black_cat_art.icon), no padrão art_boxing/art_muay_thai 16x16: o capuz de orelhas de gato com a faixa vermelha.")
	var ic9 := capuz_9()
	salva(ic9, OUT_UI + "art_gato_preto_9.png")
	registra("art_gato_preto_9", "ui/art_gato_preto_9.png", 9, 9, 1, Vector2i(0, 0), 0.0,
		"Fase 10c2: o mesmo capuz 9x9 (icon_9), como art_boxing_9.")
	out["capuz"] = [cap, ic, ic9]
	return out

# ================================================================================================ mockup de conferência
const PL := Vector2i(296, 318)
const OP := Vector2i(346, 318)
const TILE := Rect2i(222, 140, 212, 200)

const ARENAS := {
	"academia": {"bg": "assets/sprites/fight/arena_league_bg.png", "back": "assets/sprites/fight/arena_league_crowd_back.png",
		"front": "assets/sprites/fight/arena_league_crowd_front.png", "ropes": ""},
	"nacional": {"bg": "assets/sprites/fight/arena_nacional_bg.png", "back": "assets/sprites/fight/arena_nacional_crowd_back.png",
		"front": "assets/sprites/fight/arena_nacional_crowd_front.png", "ropes": "assets/sprites/fight/arena_nacional_ropes_side.png"},
	"brejo": {"bg": "assets/sprites/chave_mundial/brejo/arena_brejo_bg.png", "back": "assets/sprites/chave_mundial/brejo/arena_brejo_crowd_back.png",
		"front": "assets/sprites/chave_mundial/brejo/arena_brejo_crowd_front.png", "ropes": "assets/sprites/chave_mundial/brejo/arena_brejo_ropes_side.png"},
}

const OPPS := {
	"p": {"dir": "assets/sprites/opponents/opp_alley_tire/opp_alley_tire_", "fw": 112, "fh": 104, "piv": Vector2i(56, 98), "nome": "P: O DO PNEU (67 PX)"},
	"m": {"dir": "assets/sprites/opponents/opp_nac_2/opp_nac_2_", "fw": 112, "fh": 104, "piv": Vector2i(56, 98), "nome": "M: NACIONAL 2 (92 PX)"},
	"g": {"dir": "assets/sprites/opponents/night_w4/night_w4_", "fw": 128, "fh": 136, "piv": Vector2i(64, 130), "nome": "G: O VISITANTE (112 PX)"},
}

func opp(o: Dictionary, acao: String, i: int) -> Image:
	return fr_of(o.dir + acao + ".png", o.fw, o.fh, i)

func lutador(quem: String, acao: String, i: int) -> Image:
	if quem == "vulto":
		var f := fr_of("assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_body.png" % acao, 112, 104, i)
		var h := fr_of("assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_head_short.png" % acao, 112, 104, i)
		f.blend_rect(h, Rect2i(0, 0, 112, 104), Vector2i.ZERO)
		return f
	return fr_of("assets/sprites/fight/fight_player_%s.png" % acao, 112, 104, i)

func sombra_chao(im: Image, x: int, rx: int) -> void:
	L.ellipse_dither(im, x, PL.y + 1, rx, 3, "ink", 0)
	L.ellipse(im, x, PL.y + 1, rx - 4, 2, "ink")

func altura(fr: Image, pivy: int) -> int:
	for y in fr.get_height():
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.5:
				return pivy - y
	return 0

func numero(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "white", 2, "ink")

## passos: voa0, voa3, cai, coberto, afunda, mexe_b, levanta, volta, ko
func cena(ar: String, k: String, quem: String, passo: String, art: Dictionary) -> Image:
	var a: Dictionary = ARENAS[ar]
	var o: Dictionary = OPPS[k]
	var sz: Dictionary = SIZES[k]
	var im: Image = layer(a.bg)
	if im == null:
		im = L.blank(640, 360)
		L.R(im, 0, 0, 640, 360, "d1")
	var back := layer(a.back)
	if back != null:
		blit(im, back, 0, 0)
	var ox := OP.x - int(o.piv.x)
	var oy := OP.y - int(o.piv.y)
	var cvx := OP.x - int(sz.piv.x)
	var cvy := OP.y - int(sz.piv.y)
	var frames: Array = art["cover_" + k]
	var lut_acao := "idle"
	var lut_i := 0
	var opp_acao := "idle"
	var opp_i := 0
	var quadro := -1
	var mostra_opp := true
	match passo:
		"voa0":
			lut_acao = "heavy"; lut_i = 2
		"voa3":
			lut_acao = "heavy"; lut_i = 3
		"cai":
			quadro = 0
		"coberto":
			quadro = 1; mostra_opp = false; lut_acao = "jab"; lut_i = 0
		"afunda":
			quadro = 3; mostra_opp = false; lut_acao = "jab"; lut_i = 1
		"mexe_b":
			quadro = 2; mostra_opp = false; lut_acao = "heavy"; lut_i = 2
		"levanta":
			quadro = 4; opp_acao = "hit"; opp_i = 1
		"volta":
			opp_acao = "hit"; opp_i = 2
		"ko":
			opp_acao = "ko"; opp_i = 4
	var ofr := opp(o, opp_acao, opp_i)
	var oh := altura(opp(o, "idle", 0), int(o.piv.y))
	if quadro >= 1 or passo == "cai":
		blit(im, frames[5], cvx, cvy)
	else:
		sombra_chao(im, OP.x - 4, 22)
	sombra_chao(im, PL.x - 2, 18)
	if passo == "ko":
		blit(im, art.floor, PL.x - 84, PL.y - 11)
	if mostra_opp:
		blit(im, ofr, ox, oy)
	if quadro >= 0:
		blit(im, frames[quadro], cvx, cvy)
	blit(im, lutador(quem, lut_acao, lut_i), PL.x - 56, PL.y - 98)
	var fl: Array = art.fly
	var topo := OP.y - int(sz.h)
	match passo:
		"voa0":
			blit(im, fl[0], (PL.x + 30 + OP.x) / 2 - 24, topo - 30)
			blit(im, fl[1], OP.x - 30, topo - 34)
		"voa3":
			blit(im, fl[3], OP.x - 24, topo - 22)
		"volta":
			var fv: Image = fl[1].duplicate()
			fv.flip_x()
			blit(im, fv, (PL.x + OP.x) / 2 - 24, topo - 34)
	if passo == "afunda":
		var hp := Vector2i(PL.x + 31, PL.y - 61)
		var fx := fr_of("assets/sprites/fight/fx_fight_hit.png", 32, 32, 1)
		blit(im, fx, hp.x - 16, hp.y - 16)
		numero(im, "14", OP.x + int(sz.h * 0.36), OP.y - int(sz.h * 0.85))
	var ropes := layer(a.ropes)
	if ropes != null:
		blit(im, ropes, 0, 0)
	var front := layer(a.front)
	if front != null:
		blit(im, front, 0, 0)
	if passo == "coberto":
		var bt: Image = art.banner_text
		var i16 := icone16()
		var bx := OP.x - bt.get_width() / 2 + 9
		var by := OP.y - int(sz.h) - 8 - 13
		blit(im, i16, bx - 18, by - 2)
		blit(im, bt, bx, by)
	return im

func hud(im: Image, quem: String, o_nome: String, o_port: String, n: int, pip_f := 1) -> void:
	L.R(im, 0, 0, 640, 46, "ink")
	var pp := png("assets/sprites/ronda2a/vulto/portrait_vulto.png") if quem == "vulto" else png("assets/sprites/fight/portrait_player.png")
	L.panel(im, 5, 5, 36, 36, "d2", "g0", "ink")
	if pp != null:
		blit(im, pp.get_region(Rect2i(0, 0, mini(34, pp.get_width()), mini(34, pp.get_height()))), 6, 6)
	L.text(im, "O VULTO" if quem == "vulto" else "VOCÊ", 46, 6, "cream")
	L.panel(im, 46, 16, 236, 12, "d1", "d2", "ink")
	L.R(im, 48, 18, 150, 8, "gr2")
	L.R(im, 48, 18, 150, 2, "gr3")
	blit(im, icone9(), 46, 31)
	for i in 3:
		blit(im, pip_frame(pip_f if i < n else 0), 58 + i * 9, 32)
	L.text(im, "PLANO B: O LENÇOL", 88, 32, "g3")
	var op := png(o_port)
	L.panel(im, 599, 5, 36, 36, "d2", "g0", "ink")
	if op != null:
		blit(im, op.get_region(Rect2i(0, 0, mini(34, op.get_width()), mini(34, op.get_height()))), 600, 6)
	L.text_right(im, o_nome, 594, 6, "cream")
	L.panel(im, 358, 16, 236, 12, "d1", "d2", "ink")
	L.R(im, 360 + 232 - 120, 18, 120, 8, "r2")
	L.R(im, 360 + 232 - 120, 18, 120, 2, "r3")
	L.R(im, 292, 4, 56, 32, "d1")
	L.text_center(im, "41", 320, 14, "white", 2)

func moldura(im: Image, src: Image, x: int, y: int) -> void:
	L.R(im, x - 1, y - 1, src.get_width() + 2, src.get_height() + 2, "g0")
	blit(im, src, x, y)

func prancha(art: Dictionary) -> Image:
	var W := 1800
	var H := 4200
	var im: Image = L.blank(W, H)
	L.R(im, 0, 0, W, H, "d1")
	var y := 8
	L.text(im, "10C2 - ARTE FINAL DO PANO: A PASSIVA O LENÇOL (CONFERÊNCIA)", 12, y, "y1", 2)
	y += 20
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10c2.gd). PALETA DE 45, SEM ALFA PARCIAL, SEM MODULATE. REGISTRO: tools/art/fase10c2_pecas.json. LUTADORES, ARENAS E HUD SÃO AS PEÇAS DO JOGO.", 12, y, "g3")
	y += 18
	# ---------------------------------------------------------------- A: as 3 folhas, 3x
	var nomes := ["0 CAI", "1 MEXE_A", "2 MEXE_B", "3 AFUNDA", "4 LEVANTA", "5 SOMBRA"]
	for k in ["p", "m", "g"]:
		var sz: Dictionary = SIZES[k]
		L.text(im, "A%s - sheet_cover_%s.png  %dX%d POR QUADRO, PIVÔ %d,%d (2X; QUADRO EM CINZA, PIVÔ EM AMARELO)" % [k.to_upper(), k, sz.w, sz.fh, sz.piv.x, sz.piv.y], 12, y, "y1")
		y += 12
		var x := 12
		var fr: Array = art["cover_" + k]
		var kz := 2
		for i in 6:
			var card: Image = L.blank(sz.w, sz.fh)
			L.R(card, 0, 0, sz.w, sz.fh, "d2")
			if i < 5:
				blit(card, fr[5], 0, 0)
			blit(card, fr[i], 0, 0)
			var piv: Vector2i = sz.piv
			card.set_pixelv(piv, L.col("y1"))
			var z := zoom(card, kz)
			moldura(im, z, x, y)
			L.text(im, nomes[i], x, y + z.get_height() + 3, "cream")
			x += z.get_width() + 8
		y += int(sz.fh) * kz + 18
	# ---------------------------------------------------------------- B: voo, chão, pontinhos, ícones, placa
	L.text(im, "B - sheet_fly 48X32 X4 (4X), sheet_floor 36X14 (4X), ui_sheet_pip 7X7 X4 (6X), ÍCONES 16/9/TRANCADO (4X), PLACA 9-SLICE E PRONTA (2X)", 12, y, "y1")
	y += 12
	var bx := 12
	var fnames := ["0 DOBRADO", "1 GIRANDO", "2 ABRINDO", "3 ABERTO"]
	for i in 4:
		var c: Image = L.blank(48, 32)
		L.R(c, 0, 0, 48, 32, "b0")
		blit(c, art.fly[i], 0, 0)
		var z2 := zoom(c, 4)
		moldura(im, z2, bx, y)
		L.text(im, fnames[i], bx, y + 132, "cream")
		bx += 200
	var cf: Image = L.blank(36, 14)
	L.R(cf, 0, 0, 36, 14, "b0")
	blit(cf, art.floor, 0, 0)
	moldura(im, zoom(cf, 4), bx, y + 36)
	L.text(im, "CHÃO (OPCIONAL)", bx, y + 96, "cream")
	bx += 160
	var pn := ["APAGADO", "ACESO", "CLARÃO", "CHEIO"]
	for i in 4:
		var pc: Image = L.blank(9, 9)
		L.R(pc, 0, 0, 9, 9, "ink")
		blit(pc, pip_frame(i), 1, 1)
		moldura(im, zoom(pc, 6), bx, y + 30)
		L.text(im, pn[i], bx, y + 90, "cream")
		bx += 62
	y += 146
	bx = 12
	for ic in [icone16(), icone9(), trancado(icone16())]:
		var b2: Image = L.blank(ic.get_width() + 2, ic.get_height() + 2)
		L.R(b2, 0, 0, b2.get_width(), b2.get_height(), "d2")
		blit(b2, ic, 1, 1)
		moldura(im, zoom(b2, 4), bx, y)
		bx += b2.get_width() * 4 + 16
	var bn := banner(18)
	moldura(im, zoom(bn, 4), bx, y)
	L.text(im, "9-SLICE 6/3/6/3", bx, y + 58, "cream")
	bx += 96
	moldura(im, zoom(art.banner_text, 2), bx, y)
	# HUD 0/1/2/3 em 3x
	var hy := y + 40
	var hx := bx
	for n in 4:
		var hb: Image = L.blank(40, 11)
		L.R(hb, 0, 0, 40, 11, "ink")
		blit(hb, icone9(), 1, 1)
		for i in 3:
			blit(hb, pip_frame(1 if i < n else 0), 12 + i * 9, 2)
		moldura(im, zoom(hb, 3), hx, hy)
		L.text(im, "%d/3" % n, hx, hy + 36, "cream")
		hx += 132
	y += 104
	# ---------------------------------------------------------------- C: sequências na luta
	var seqs := [
		["C1 - P, DE DIA (ACADEMIA), VOCÊ JOGA", "academia", "p", "player"],
		["C2 - M, DE DIA (NACIONAL, CORDAS NA FRENTE)", "nacional", "m", "player"],
		["C3 - G, DE NOITE (BREJO), O VULTO JOGA NO VISITANTE", "brejo", "g", "vulto"],
	]
	var passos := [["voa0", "L2 VOA (FLY 0+1)"], ["voa3", "L2 ABRE (FLY 3)"], ["cai", "L3 CAI (Q0)"], ["coberto", "C1 COBRIU + PLACA (Q1)"],
		["afunda", "C3 AFUNDA + DANO (Q3)"], ["mexe_b", "C2 MEXE (Q2)"], ["levanta", "S1 LEVANTA, ELE NO DANO (Q4)"], ["ko", "K.O. À VISTA + CHÃO"]]
	for sq in seqs:
		L.text(im, sq[0], 12, y, "y1")
		y += 12
		var tx := 12
		for ps in passos:
			var sc := cena(sq[1], sq[2], sq[3], ps[0], art)
			moldura(im, sc.get_region(TILE), tx, y)
			L.text(im, ps[1], tx, y + TILE.size.y + 4, "cream")
			tx += TILE.size.x + 6
		y += TILE.size.y + 18
	# ---------------------------------------------------------------- D: tela inteira 2x
	L.text(im, "D - TELA INTEIRA (2X): DEBAIXO DO PANO NO VISITANTE, 3 PONTINHOS CHEIOS NO HUD, 1 AVISO SÓ", 12, y, "y1")
	y += 12
	var hero := cena("brejo", "g", "vulto", "coberto", art)
	hud(hero, "vulto", "O VISITANTE", "assets/sprites/opponents/portrait_night_w4.png", 3, 3)
	moldura(im, zoom(hero, 2), 12, y)
	y += 722
	L.text(im, "E - CARTÃO DA 2ª ARTE: mural_portrait_capuz 28X30 (4X E NA ESCALA DO CARTÃO, 0,5), art_gato_preto 16X16 E _9 (4X), E A LINHA DA OPÇÃO SIMULADA", 12, y, "y1")
	y += 12
	var cps: Array = art.capuz
	var ex := 12
	for ci in cps.size():
		var cimg: Image = cps[ci]
		var cb: Image = L.blank(cimg.get_width() + 2, cimg.get_height() + 2)
		L.R(cb, 0, 0, cb.get_width(), cb.get_height(), "d2")
		blit(cb, cimg, 1, 1)
		moldura(im, zoom(cb, 4), ex, y)
		ex += cb.get_width() * 4 + 16
	# a linha da opção (178x17) a 3x, com o busto do John ao lado para comparar
	for qual in 2:
		var ln: Image = L.blank(178, 17)
		L.R(ln, 0, 0, 178, 17, "g0")
		L.R(ln, 1, 1, 176, 15, "ink")
		var por: Image = cps[0] if qual == 0 else png("assets/sprites/characters/mural_portrait_john.png")
		var meio: Image = por.duplicate()
		meio.resize(14, 15, Image.INTERPOLATE_NEAREST)
		blit(ln, pip_frame(0), 4, 5)
		blit(ln, meio, 14, 1)
		L.text(ln, "GATO PRETO" if qual == 0 else "BOXE", 32, 5, "y1" if qual == 0 else "r2")
		L.text_right(ln, "ENSINA: O CAPUZ" if qual == 0 else "ENSINA: JOHN", 172, 5, "g3")
		moldura(im, zoom(ln, 3), ex, y + qual * 60)
	y += 136
	return im.get_region(Rect2i(0, 0, W, y + 8))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	var art := gerar()
	var js := FileAccess.open(R + "tools/art/fase10c2_pecas.json", FileAccess.WRITE)
	js.store_string(JSON.stringify(pecas, "\t", true))
	js.close()
	print("gravado tools/art/fase10c2_pecas.json (", pecas.size(), " peças)")
	var im := prancha(art)
	# a prancha usa peças do jogo (já na paleta); por garantia, encaixa qualquer mistura nas 45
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
	DirAccess.make_dir_recursive_absolute(R + "docs/arte/mockups/")
	im.save_png(R + "docs/arte/mockups/fase10c2_pano_final.png")
	print("ok prancha ", im.get_size())
	quit()
