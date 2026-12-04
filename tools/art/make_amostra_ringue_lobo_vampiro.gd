extends SceneTree
## 8b3 (Artista de Personagens): AMOSTRA DOS DOIS LUTADORES DA CHAVE DO RINGUE DA LUA, para o dono aprovar antes do
## elenco completo. Nomes do Roteirista (docs/fases/fase8b3-textos.md):
##  - CLÓVIS BARRETO, "O LOBO DO CONDOMÍNIO": síndico de dia (camisa social, colete de tricô, crachá, calça social).
##    Entra andando como um homem comum e, no começo da luta, se transforma num LOBISOMEM EM PÉ, curvado, feio de
##    verdade (pelo ralo com sarna, costelas, focinho torto, baba, pernas de bicho). A roupa rasga; sobra o crachá.
##  - LÚCIO VESPERTINO, "O POETA DO SERENO": chega voando como morcego, vira um vampiro de capa, emo gótico, uns 50
##    anos (rugas, olheira, delineador), cabelo PRETO comprido com mecha caída. Presas e olhos vermelhos, SEM sangue.
## A transformação é só visual (um "momento" curto na entrada, como o apagão do Apagão).
## Rig dos adversários (personagem_lib.gd) com corpo próprio; cabeças, mãos, patas, capa e morcego desenhados como
## mapas de pixels. Quadro de trabalho 128x136, pivô (64,130). Desenhado virado para a DIREITA e espelhado como os
## adversários. Padrão: skill padrao-personagem. Paleta de 45. Base de primitivas/arena copiada de
## make_amostra_ringue_acougueiro.gd (que fica como está).
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_amostra_ringue_lobo_vampiro.gd -- <repo> <saida>
## <saida> = docs/arte/mockups/. Grava fase8b3_amostra_lobo_vampiro.png e fase8b3_pecas/*.png.

const FW := 128
const FH := 136
const PIV := Vector2(64, 130)
const PIV_FLIPX := 63

var L
var P
var R := ""
var NAME := {}
var _hd := Vector2.ZERO
var _hf := Vector2.ZERO

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func shoes_of(flat: Array, ball: Array, tf: Vector2i, af: Vector2i, tb: Vector2i, ab: Vector2i) -> Dictionary:
	return {"flat": {"rows": flat, "toe": tf, "ankle": af, "ang": 0.0},
		"ball": {"rows": ball, "toe": tb, "ankle": ab, "ang": 0.0},
		"up": {"rows": flat, "toe": tf, "ankle": af, "ang": -90.0}}
# ================================================================================================ peças (primitivas)
## Elipse sombreada (luz de cima/frente, igual ao rig). ramp = [sombra, base, luz, (brilho)]. ang em graus.
func blob(id: int, c: Vector2, rx: float, ry: float, ramp: Array, ang := 0.0) -> void:
	var m := int(ceil(maxf(rx, ry))) + 1
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			var u := q.x / rx
			var v := q.y / ry
			var r2 := u * u + v * v
			if r2 > 1.0:
				continue
			var nw: Vector2 = P.rotv(Vector2(u, v), ang)
			var lv := nw.dot(P.LD)
			var col = ramp[1]
			if lv > 0.3:
				col = ramp[2]
			elif lv < -0.3:
				col = ramp[0]
			if ramp.size() > 3 and lv > 0.62 and r2 > 0.3:
				col = ramp[3]
			P.put(x, y, col, id)

## Fio/cabo de 1 px em curva (bezier quadrática com barriga para baixo).
func wire(id: int, a: Vector2, b: Vector2, sag: float, col, col2 = null) -> void:
	var mid := (a + b) * 0.5 + Vector2(0, sag)
	var n := int((a - b).length() * 1.6) + 4
	var last := Vector2i(-999, -999)
	for i in range(n + 1):
		var t := float(i) / float(n)
		var p := a.lerp(mid, t).lerp(mid.lerp(b, t), t)
		var pi := Vector2i(int(floor(p.x)), int(floor(p.y)))
		if pi == last:
			continue
		last = pi
		P.put(pi.x, pi.y, col, id)
		if col2 != null:
			P.put(pi.x, pi.y + 1, col2, id)

## Retângulo girado (caixa) com 3 tons: sombra no lado de trás/baixo, luz em cima.
func box(id: int, c: Vector2, w: float, h: float, ang: float, ramp: Array) -> void:
	var m := int(ceil(maxf(w, h)))
	for y in range(int(floor(c.y)) - m, int(ceil(c.y)) + m + 1):
		for x in range(int(floor(c.x)) - m, int(ceil(c.x)) + m + 1):
			var q: Vector2 = P.rotv(Vector2(x + 0.5, y + 0.5) - c, -ang)
			if absf(q.x) > w * 0.5 or absf(q.y) > h * 0.5:
				continue
			var col = ramp[1]
			if q.y < -h * 0.5 + 1.5:
				col = ramp[2]
			elif q.x < -w * 0.5 + 1.6 or q.y > h * 0.5 - 1.2:
				col = ramp[0]
			P.put(x, y, col, id)

## Pinta só sobre os pixels de um id (roupa por cima do tronco): fn(x, y) -> cor ou null.
func over_id(id: int, rect: Rect2i, fn: Callable) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if x < 0 or y < 0 or x >= P.cw or y >= P.ch or P.ids[y * P.cw + x] != id:
				continue
			var c = fn.call(x, y)
			if c != null:
				P.put(x, y, c, id)

# ================================================================================================ FX (sem contorno)
func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

func bayer(x: int, y: int) -> float:
	return (float(BAY[y % 4][x % 4]) + 0.5) / 16.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
const SW := 320
const SH := 180
const FLOOR := 160

## Chuva: traços finos inclinados. front = menos e mais claros (passam na frente).
func chuva(im: Image, seed_: int, n: int, c) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var x := rng.randi_range(0, SW + 20)
		var y := rng.randi_range(0, FLOOR + 10)
		for k in 3:
			fx(im, x - k / 2, y + k, c)

## Sombra no chão (elipse em dither) sob o pivô.
func sombra(im: Image, cx: int, rx: int) -> void:
	for y in range(FLOOR - 2, FLOOR + 3):
		for x in range(cx - rx, cx + rx + 1):
			var e := Vector2((x - cx) / float(rx), (y - FLOOR) / 2.5).length()
			if e <= 1.0 and (x + y) % 2 == 0:
				im.set_pixel(x, y, L.col("ink"))

func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func _is_col(c: Color, names: Array) -> bool:
	for n in names:
		if c.is_equal_approx(L.col(n)):
			return true
	return false
# ================================================================================================ RINGUE: estado
var _lens := Vector2.ZERO
var _flag_top := Vector2.ZERO
var _bc := {}
const VFW2 := 112
const VPIV2 := Vector2i(56, 98)
# ================================================================================================ arena: RINGUE DA LUA
## Telhado à noite (320x180, chão dos lutadores em y 160): céu, lua enorme, cidade, caixa-d'água, platibanda, ringue
## improvisado de lona azul com corda vermelha amarrada em postes de cano, público só nos cantos.
## kind: "" normal | "A" corte de lata | "C" bandeiraço | "R" mato alto
func ringue(kind: String) -> Image:
	var im: Image = L.blank(SW, SH)
	var moon := V(214, 44)
	var mr := 30.0
	# céu: d1 em cima, b0 no meio, b1 em dither perto do horizonte (luz da cidade)
	for y in range(0, 132):
		for x in SW:
			var c = "d1"
			if y > 30 + 20 * bayer(x, y):
				c = "b0"
			if y > 96 + 24 * bayer(x, y):
				c = "b1"
			var dm := (V(x, y) - moon).length()
			if dm < mr + 14.0 and dm > mr and (dm - mr) / 14.0 < bayer(x, y) * 0.9:
				c = "b1" if c != "b1" else "b2"   # halo da lua
			im.set_pixel(x, y, L.col(c))
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	for i in 46:
		var sx := rng.randi_range(0, SW - 1)
		var sy := rng.randi_range(0, 80)
		if (V(sx, sy) - moon).length() < mr + 16.0:
			continue
		fx(im, sx, sy, "cream" if i % 4 else "white")
	# lua enorme: creme, mares em g3, borda de cima/direita branca, borda de baixo/esquerda em g3
	for y in range(int(moon.y - mr) - 1, int(moon.y + mr) + 2):
		for x in range(int(moon.x - mr) - 1, int(moon.x + mr) + 2):
			var q := V(x + 0.5, y + 0.5) - moon
			var r := q.length() / mr
			if r > 1.0:
				continue
			var c = "cream"
			var nrm := q / mr
			if nrm.dot(V(0.6, -0.8)) > 0.62:
				c = "white"
			elif nrm.dot(V(-0.6, 0.8)) > 0.7 and bayer(x, y) > 0.3:
				c = "g3"
			for m in [[V(-9, -6), 7.0], [V(6, 8), 9.0], [V(-4, 14), 4.0], [V(12, -10), 4.5], [V(-16, 8), 3.0]]:
				var dm: float = (q - m[0]).length()
				if dm < m[1] and (dm < m[1] - 1.5 or bayer(x, y) > 0.5):
					c = "g3"
			im.set_pixel(x, y, L.col(c))
	# cidade ao fundo: prédios em d1/d2 com janelas acesas
	var bx := 0
	rng.seed = 41
	while bx < SW:
		var w := rng.randi_range(14, 30)
		var h := rng.randi_range(22, 58)
		var top := 132 - h
		var far := rng.randf() < 0.4
		var cb = "d2" if far else "d1"
		L.R(im, bx, top, w, 132 - top, cb)
		if not far:
			L.R(im, bx + w - 1, top, 1, 132 - top, "b0")        # quina pegando a lua (direita)
		for wy in range(top + 4, 128, 6):
			for wx in range(bx + 3, bx + w - 3, 5):
				if rng.randf() < 0.22:
					L.R(im, wx, wy, 2, 3, "y0" if rng.randf() < 0.7 else "y1")
		if rng.randf() < 0.35:
			L.R(im, bx + w / 2, top - 7, 1, 7, "d1")              # antena
		bx += w + rng.randi_range(0, 3)
	# caixa-d'água em pé (esquerda), sobre estrutura de cano
	var tx := 16
	for k in [0, 34]:
		L.R(im, tx + 4 + k, 84, 3, 48, "st0")
		L.R(im, tx + 6 + k, 84, 1, 48, "st1")
	L.line(im, tx + 6, 96, tx + 38, 120, "st0")
	L.line(im, tx + 38, 96, tx + 6, 120, "st0")
	for y in range(48, 88):
		for x in range(tx, tx + 46):
			var u := float(x - tx) / 45.0
			var c = "st1"
			if u > 0.72:
				c = "st2" if u < 0.9 else "st3"                  # lado da lua
			elif u < 0.18:
				c = "st0"
			if (y - 48) % 9 == 0:
				c = L.shade(L.col(c), -1)                         # aros
			im.set_pixel(x, y, c if c is Color else L.col(c))
	L.R(im, tx - 1, 44, 48, 4, "st0")
	L.R(im, tx + 1, 42, 44, 2, "st2")
	L.R(im, tx + 20, 39, 6, 3, "st1")
	for ly in range(50, 132, 4):
		L.R(im, tx + 40, ly, 4, 1, "g1")                          # escada
	L.R(im, tx + 40, 50, 1, 82, "g0")
	L.R(im, tx + 43, 50, 1, 82, "g0")
	L.text(im, "500L", tx + 12, 64, "st0")
	# bandeirão do Brejo atravessando o fundo (momento do Capivarão), atrás da platibanda
	if kind == "C":
		for x in range(60, 300):
			var wv := 4.0 * sin(x * 0.07)
			var lit := cos(x * 0.07)
			for j in 20:
				var y := int(104 + wv + j)
				var stripe := (j / 5) % 2 == 0
				var c = "r2" if stripe else "cream"
				if lit < -0.55:
					c = "r1" if stripe else "g3"
				elif lit > 0.75:
					c = "r3" if stripe else "white"
				var sc := V(x - 180, (j - 10) * 1.6)
				if sc.length() < 12.0:
					c = "gr1" if sc.length() > 5.0 else "y1"
				im.set_pixel(x, y, L.col(c))
	# platibanda (mureta do telhado)
	L.R(im, 0, 126, SW, 18, "g0")
	L.R(im, 0, 126, SW, 2, "g2")
	L.R(im, 0, 128, SW, 1, "g1")
	for x in range(0, SW, 2):
		if bayer(x, 133) > 0.6:
			im.set_pixel(x, 133 + (x / 2) % 3, L.col("d2"))
	# chão: laje de concreto (g0/d2) com emendas de piche; lona azul do ringue (trapézio)
	for y in range(144, SH):
		for x in SW:
			var c = "g0"
			if bayer(x, y) < 0.35:
				c = "d2"
			if (x + (y - 144) * 2) % 41 == 0:
				c = "d1"
			# lona
			var t := float(y - 144) / float(SH - 144)
			var xl := lerpf(54.0, -6.0, t)
			var xr := lerpf(266.0, 326.0, t)
			if x >= xl and x <= xr:
				c = "b1"
				var lv := 1.0 - absf(x - 172.0) / 130.0 - t * 0.3
				if lv > 0.62 + 0.3 * (bayer(x, y) - 0.5):
					c = "b2"
				if (x + y * 3) % 37 == 0 or (x - y * 2) % 53 == 0:
					c = "b0"                                       # vinco da lona
				if x - xl < 1.5 or xr - x < 1.5:
					c = "b0"
			im.set_pixel(x, y, L.col(c))
	L.R(im, 0, 144, SW, 1, "d1")
	# mato alto (momento do Roçador): capim nas emendas e na base da mureta
	if kind == "R":
		var g := RandomNumberGenerator.new()
		g.seed = 77
		for i in 320:
			var x := g.randi_range(0, SW - 1)
			var y := g.randi_range(144, SH - 1) if g.randf() < 0.7 else 144
			if x > 92 and x < 238 and y > 150:
				continue                                           # deixa o miolo do ringue livre
			var h0 := g.randi_range(5, 15)
			for bl in 3:
				var h := h0 - absi(bl - 1) * 3
				var lean := (bl - 1) * 0.35 + g.randf_range(-0.15, 0.15)
				for k in h:
					var c = "gr0" if k < h / 3 else ("gr1" if k < h - 2 else "gr2")
					fx(im, int(round(x + bl - 1 + lean * k)), y - k, c)
		# capim subindo pela mureta e pelo pé da caixa-d'água
		for x in range(0, SW, 3):
			if bayer(x, 1) > 0.45:
				var h := 4 + int(bayer(x, 3) * 12)
				for k in h:
					fx(im, x, 143 - k, "gr1" if k < h - 1 else "gr2")
	# postes do ringue (cano de ferro) e cordas vermelhas: fundo
	for px in [52, 268]:
		L.R(im, px - 1, 100, 4, 46, "st0")
		L.R(im, px, 100, 1, 46, "st2")
		L.R(im, px - 2, 99, 6, 2, "st1")
	for ry in [110, 118, 126]:
		L.R(im, 52, ry, 217, 1, "r1")
		for x in range(52, 269):
			if x % 7 == 0:
				im.set_pixel(x, ry, L.col("r2"))
	# cordas laterais (do poste de trás para o poste da frente, fora da tela)
	for k in 3:
		var ry: int = 110 + k * 8
		L.line(im, 52, ry, -6, ry + 54, "r1")
		L.line(im, 268, ry, 326, ry + 54, "r1")
	# público: silhuetas nos cantos, de costas para a lua (borda direita pega luz b2)
	var cr := RandomNumberGenerator.new()
	cr.seed = 5
	for side in [[2, 46], [278, 318]]:
		var x0: int = side[0]
		while x0 < side[1]:
			var hy := cr.randi_range(102, 116)
			L.ellipse(im, x0 + 5, hy, 4, 4, "d1")
			L.R(im, x0, hy + 4, 11, 60, "d1")
			L.R(im, x0 + 9, hy + 2, 1, 6, "b1")
			x0 += cr.randi_range(9, 13)
	return im

## sobrepõe com contorno (canvas do rig) e devolve
func overlay(im: Image, draw: Callable) -> void:
	P.canvas(SW, SH)
	draw.call()
	var o: Image = P.finish()
	im.blend_rect(o, Rect2i(0, 0, SW, SH), Vector2i.ZERO)

func vulto_idle() -> Image:
	var body: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_body.png")
	var head: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_head_short.png")
	var f := body.get_region(Rect2i(0, 0, VFW2, 104))
	f.blend_rect(head.get_region(Rect2i(0, 0, VFW2, 104)), Rect2i(0, 0, VFW2, 104), Vector2i.ZERO)
	return f
# ================================================================================================ prancha
func painel(w: int, h: int) -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col("b0"))
	return im

## Quadro sobre fundo noturno liso, linha do chão; corta o topo vazio (cut) e amplia k vezes. Virado como no jogo.
func cartao(fr: Image, k: int, cut := 0) -> Image:
	var bg := painel(FW, FH - cut)
	L.R(bg, 0, int(PIV.y) + 1 - cut, FW, FH, "d1")
	var f := flipped(fr)
	bg.blend_rect(f, Rect2i(0, cut, FW, FH - cut), Vector2i(0, 0))
	return P.scaled(bg, k)

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")
# ================================================================================================ utilidades
func hsh(x: float, y: float, s := 0.0) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233 + s * 37.719) * 43758.5453, 1.0)

func cn(c: Color) -> String:
	return NAME.get(c.to_html(false), "")

func idat(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
		return -1
	return P.ids[y * P.cw + x]

## Troca cores de um id por um mapa {nome: nome}; cond(x, y) opcional.
func recolor(id: int, mp: Dictionary, cond = null) -> void:
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != id:
				continue
			var k := cn(P.img.get_pixel(x, y))
			if not mp.has(k):
				continue
			if cond != null and not (cond as Callable).call(x, y):
				continue
			P.put(x, y, mp[k], id)

## Extensão do tronco (costas, frente) na altura t, medida em fr a partir do quadril.
func torso_ext(hip: Vector2, dn: Vector2, fr: Vector2, ln: float, t0: float) -> Vector2:
	var mn := 99.0
	var mx := -99.0
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != P.TORSO:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hip
			if absf(q.dot(dn) / ln - t0) > 0.04:
				continue
			mn = minf(mn, q.dot(fr))
			mx = maxf(mx, q.dot(fr))
	return Vector2(mn, mx)

func max_x_of(id: int) -> int:
	var m := -1
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] == id:
				m = maxi(m, x)
	return m

## Polígono preenchido (ids próprios, contorno vem do finish). fn(x, y) -> cor ou null; sem fn usa col.
func poly_fill(id: int, pts: PackedVector2Array, col, fn = null) -> void:
	var r := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	for y in range(int(floor(r.position.y)), int(ceil(r.end.y)) + 1):
		for x in range(int(floor(r.position.x)), int(ceil(r.end.x)) + 1):
			if not Geometry2D.is_point_in_polygon(V(x + 0.5, y + 0.5), pts):
				continue
			var c = col
			if fn != null:
				c = (fn as Callable).call(x, y)
				if c == null:
					continue
			P.put(x, y, c, id)

func pts_of(O: Vector2, arr: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for a in arr:
		out.append(O + a)
	return out

# ================================================================================================ CLÓVIS (humano)
## Cabeça de perfil (direita): cabelo repartido com têmpora grisalha (G), sobrancelha grossa emendada (B, a dica do
## bicho), costeleta grande descendo pela bochecha, nariz largo, bigodão de síndico (M). 15x15, âncora (7,7).
const HEAD_CL := [
	"....HHHHHHH....",
	"..HHHhhhhhhH...",
	".HHHhhhhhhhhH..",
	".HHHHHHhhhhhhH.",
	"HHHHHHHHHssslH.",
	"HHGGHHHsssslll.",
	"HGGHHHssBBBBBl.",
	"HGEEHHsssssesl.",
	"HHESEHsssssslll",
	".HEEHHssssssssS",
	".HHHHHsssMMMMM.",
	"..HHHHsssssmmS.",
	"...HHSSssssss..",
	"....SSSsssss...",
	".....SSSSSS....",
]
const HEAD_CL_LEG := {"H": "br0", "h": "br1", "G": "g1", "S": "sk0", "s": "sk1", "l": "sk2", "E": "sk0", "e": "ink",
	"B": "br0", "M": "br0", "m": "sk0", "Y": "y1"}
const CL_ANCHOR := Vector2i(7, 7)

## Meio-lobo (rasgando): cabelo eriçado, orelha pontuda subindo atrás, pelo tomando a bochecha, maxilar que já
## avança com os dentes para fora, nariz escurecendo, olho amarelo. 18x16, âncora (7,8).
const HEAD_HALF := [
	"..F...............",
	".FmF..............",
	".FmmF.HHH.........",
	"FmEmFHhhhHH.......",
	"FmEHhhhhhhhH......",
	"FfHHHHHhhhhHf.....",
	"FfHHHHfffsBBBB....",
	"FffEEffsssseYsl...",
	"FffEsffssssssslNN.",
	".FfEEffsssssssNNN.",
	".FffffffssWsWsWS..",
	"..FffffffooooooS..",
	"..FffffsWsWsWsS...",
	"...FfffSsssssS....",
	"....FfSSSSSS......",
	".....FF...........",
]
const HALF_LEG := {"F": "d1", "f": "d2", "m": "g0", "E": "sk0", "H": "br0", "h": "br1", "S": "sk0", "s": "sk1",
	"l": "sk2", "B": "br0", "Y": "y1", "e": "ink", "N": "d1", "W": "cream", "o": "ink"}

# ================================================================================================ LOBISOMEM
## Cabeça de lobo de perfil quase 3/4 (direita), rosnando: orelhas altas, testa baixa com a sobrancelha pesada por
## cima do olho amarelo (o outro olho aparece do outro lado do focinho), focinho comprido com o lábio arreganhado,
## dentes à mostra (W), boca escura (o), sem vermelho. F/f/m/l = pelo (sombra, base, meio, luz). 24x19, âncora (10,10).
const HEAD_W := [
	"..F......F............",
	"..FF....FF............",
	".FmF...FmmF...........",
	".FEmF..FEmF...........",
	".FEEmFFmEEmF..........",
	"FfEEmmmmEEmmF.........",
	"FffmmmmmmmmmmF........",
	"FfffmmmmmmmmmlF.......",
	"FfffmmmmmmBBBllFF.....",
	"FffffmmmmBYyyBlllFF...",
	"FffffmmmmmBBBmmlllllF.",
	"fFfffffmmmmmmmmmmmlNNN",
	"ffFfffffmmmmmmmmmmmNNN",
	"f.FfffffmmmmmmsmsmmmF.",
	"ff.FffffmmmmWmmmmmmW..",
	".f.FffffmmmmWooooooW..",
	"...FFffffmmmoWmWmmmF..",
	"....fFFffffmmmmmmF....",
	".....f.FFFFFFFFF......",
]
## Rugido (boca escancarada): troca só as linhas da boca.
const HEAD_W_ROAR := {14: "ff.FffffmmmmWmmmmmmW..", 15: ".f.FfffmmmWooooooooW..", 16: "...FFffmmmooooooooo...",
	17: "....fFfmmmWoWoWoWmF...", 18: ".....fFFffmmmmmmF.....", 19: ".......FFFFFFF........"}
const HEAD_W_LEG := {"F": "d1", "f": "d1", "m": "br0", "l": "g0", "E": "d2", "B": "ink", "Y": "y1", "y": "y2",
	"N": "ink", "s": "d1", "W": "cream", "w": "g3", "o": "ink"}
const W_ANCHOR := Vector2i(9, 11)

func wolf_head(roar: bool) -> Array:
	var rows: Array = HEAD_W.duplicate()
	if roar:
		for k in HEAD_W_ROAR:
			while rows.size() <= k:
				rows.append("")
			rows[k] = HEAD_W_ROAR[k]
	return rows

## Mãos de lobo, grandes, dedos abertos com garra creme. Escolhidas pela direção do antebraço, como as luvas.
const CLAW_UP := [
	".C..C..C...",
	".cC.cC.cC..",
	".ff.ff.ffC.",
	".ff.ff.ffc.",
	"Fffmffmffml",
	"Fffffffffml",
	"Ffffffffmml",
	"FFfffffmml.",
	".FFffffmm..",
	"..FFFfff...",
]
const CLAW_SIDE := [
	"...mmmlll....",
	".FffmmmmmllC.",
	"Fffffmmmm...c",
	"Ffffffffmmm..",
	"FfffffffmmmlC",
	".Ffffffff...c",
	"..FFfffmmmlC.",
	"....FFF....c.",
]
const CLAW_DOWN := [
	"..FFffm...",
	".Fffffmml.",
	"Fffffffmml",
	"Fffffffmml",
	"FFffffffml",
	".Ff.ff.fmm",
	".ff.ff.fm.",
	".f..f..fl.",
	".C..C..CC.",
	"..c..c..c.",
]
const CLAWS := {"up": [CLAW_UP, Vector2i(4, 6)], "side": [CLAW_SIDE, Vector2i(3, 3)], "down": [CLAW_DOWN, Vector2i(4, 2)]}

func garra(id: int, el: Vector2, hand: Vector2, far: bool, force := "") -> void:
	var kf: Array = P.glove_kind(el, hand)
	var k: String = kf[0]
	var flip: bool = kf[1]
	if force != "":
		var parts := force.split(":")
		k = parts[0]
		flip = parts.size() > 1 and parts[1] == "f"
	var mk := {"up": "up", "diag": "up", "side": "side", "diagdown": "down", "down": "down"}[k] as String
	var lg := {"F": "d1", "f": "br0", "m": "br0", "l": "g0", "L": "g0", "C": "cream", "c": "g3"}
	if far:
		lg = {"F": "ink", "f": "d1", "m": "d1", "l": "br0", "L": "br0", "C": "g3", "c": "g2"}
	P.pmap(id, CLAWS[mk][0], lg, hand, CLAWS[mk][1], 0.0, flip)

## Pata digitígrada (o "sapato" do rig): o tornozelo do rig vira o JARRETE, alto e atrás; o metatarso grosso desce
## em diagonal até os dedos com garra. D/M/L pelo, w garra, c almofada. Ponta (11,12), jarrete (1,0).
const PAW := [
	"DMML.........",
	"DMMML........",
	".DMMML.......",
	".DMMML.......",
	"..DMMML......",
	"..DMMML......",
	"...DMMML.....",
	"...DMMMLL....",
	"...DDMMMMLL..",
	"..DDMMMMMMMw.",
	"..DMMMMMMMMMw",
	"..DMMwMMwMMMw",
	"...ccccccccc.",
]
const PAW_BALL := [
	"DMML.........",
	".DMMML.......",
	"..DMMML......",
	"...DMMML.....",
	"....DMMMLL...",
	".....DMMMMLLw",
	".....DDMMMMMMw",
	"......DMwMMwMw",
	".......ccccccc",
]
## Sapato social (preto) e o mesmo estourando com as garras para fora (T2).
const SAPATO := ["..DMM......", ".DMMMLL....", "DMMMMMMMLD.", "DMMMMMMMMMD", "ccccccccccc"]
const SAPATO_ROTO := ["..DMM.......", ".DMMMLL.....", "DMMMMMMDww..", "DMMMMMMDcccw", "cccccccccc.."]
const CALCA := ["st0", "st1", "st2"]
const CALCA_W := ["d1", "st0", "st1"]

func build_clovis() -> Dictionary:
	var s := 1.05
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "top": "tshirt", "sleeve_t": 0.55, "shirt": ["g3", "cream", "white"],
		"shirt_detail": "social", "bottom": "pants", "shorts": CALCA, "band": "st0", "pants_add": 0.7,
		"belt": ["ink", "d1", "d2", "st2"],
		"shoes": ["d1", "d2", "g0", "g2", "ink"], "shoe_maps": shoes_of(SAPATO, SAPATO, Vector2i(10, 4), Vector2i(3, 0), Vector2i(10, 4), Vector2i(3, 0)),
		"glove": "open", "shoulder": 1.12, "hip_w": 1.12, "belly": 3.0,
		"arm_r": [3.4, 2.6, 2.8, 2.0], "leg_r": [4.6, 3.3, 3.0, 1.9]}
	return P.build(o)

const WOLF_SL := [[-0.2, -6.0, 5.0], [-0.05, -7.0, 6.0], [0.12, -7.0, 6.4], [0.3, -6.6, 6.0], [0.5, -7.6, 7.6],
	[0.7, -9.4, 9.4], [0.85, -10.6, 9.0], [0.97, -9.0, 7.0], [1.08, -6.0, 4.0]]

## k = quanto já virou bicho (0 humano .. 1 lobo). Mede tudo entre o Clóvis e o lobo.
func build_wolf(k: float, paw: bool, roto := false) -> Dictionary:
	var o := {"lu": lerpf(12.6, 19.0, k), "lf": lerpf(13.6, 20.0, k), "lt": lerpf(18.4, 19.5, k), "ls": lerpf(17.3, 15.0, k),
		"skin": ["d1", "br0", "g0"] if k >= 0.6 else ["sk0", "sk1", "sk2"],
		"top": "none" if k >= 0.95 else "tshirt", "sleeve_t": lerpf(0.55, 0.3, k), "shirt": ["g3", "cream", "white"],
		"shirt_detail": "social", "bottom": "pants" if k < 0.6 else "shorts", "shorts": CALCA_W if k >= 0.6 else CALCA, "band": "d1",
		"shorts_t": 0.38, "pants_add": 0.7, "belt": ["ink", "d1", "d2", "st2"],
		"glove": "none", "shoulder": lerpf(1.12, 1.35, k), "hip_w": lerpf(1.12, 1.0, k), "belly": lerpf(3.0, 0.0, k),
		"sl_side": WOLF_SL if k >= 0.6 else P.SL_SIDE,
		"arm_r": [lerpf(3.4, 6.6, k), lerpf(2.6, 4.8, k), lerpf(2.8, 5.2, k), lerpf(2.0, 3.4, k)],
		"leg_r": [lerpf(4.6, 7.2, k), lerpf(3.3, 5.0, k), lerpf(3.0, 4.4, k), lerpf(1.9, 3.0, k)]}
	if paw:
		o["shoes"] = ["d1", "br0", "g0", "cream", "d1"]
		o["shoe_maps"] = shoes_of(PAW, PAW_BALL, Vector2i(11, 12), Vector2i(1, 0), Vector2i(12, 8), Vector2i(1, 0))
	elif roto:
		o["shoes"] = ["d1", "d2", "g0", "cream", "ink"]
		o["shoe_maps"] = shoes_of(SAPATO_ROTO, SAPATO_ROTO, Vector2i(10, 4), Vector2i(3, 0), Vector2i(10, 4), Vector2i(3, 0))
	else:
		o["shoes"] = ["d1", "d2", "g0", "g2", "ink"]
		o["shoe_maps"] = shoes_of(SAPATO, SAPATO, Vector2i(10, 4), Vector2i(3, 0), Vector2i(10, 4), Vector2i(3, 0))
	return P.build(o)

## Perfil do tronco em 24 faixas de t: [costas, frente] (para roupa por cima e rasgos).
func torso_prof(hip: Vector2, dn: Vector2, fr: Vector2, ln: float) -> Array:
	var out := []
	for i in 24:
		out.append(Vector2(99, -99))
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != P.TORSO:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var i := clampi(int((t + 0.2) / 1.3 * 24.0), 0, 23)
			var s := q.dot(fr)
			out[i] = Vector2(minf(out[i].x, s), maxf(out[i].y, s))
	return out

func prof_at(pr: Array, t: float) -> Vector2:
	return pr[clampi(int((t + 0.2) / 1.3 * 24.0), 0, 23)]

const FUR := ["d1", "br0", "d2", "g0", "g1"]
const FUR_IDS := [10, 11, 12, 20, 21, 22, 30, 34, 35, 40, 50, 51, 52, 60, 61, 62]

## Músculos do tronco do lobo em formas grandes (nada de ruído): costas em sombra, peitoral claro com a sombra
## embaixo, abdômen em blocos, serrátil na lateral. Só nos pixels de pelo do tronco.
func musculos(hip: Vector2, dn: Vector2, fr: Vector2, ln: float, pr: Array) -> void:
	over_id(P.TORSO, Rect2i(0, 0, FW, FH), func(x: int, y: int):
		if not (cn(P.img.get_pixel(x, y)) in FUR):
			return null
		var q := Vector2(x + 0.5, y + 0.5) - hip
		var t := q.dot(dn) / ln
		var s := q.dot(fr)
		var e: Vector2 = prof_at(pr, t)
		var w := maxf(e.y - e.x, 1.0)
		var u := (s - e.x) / w
		var c = "br0"
		if u < 0.2:
			c = "d1"
		if t > 0.62 and t < 0.93 and u > 0.52:
			c = "g0"
			if u > 0.86 and t > 0.7:
				c = "g1"                                     # bico do peitoral pegando luz
		elif t > 0.57 and t <= 0.62 and u > 0.5:
			c = "d1"                                         # sombra embaixo do peitoral
		elif t > 0.28 and t < 0.57 and u > 0.6:
			var r := fposmod((t - 0.28) * ln, 4.0)
			c = "d1" if r < 1.0 else ("g0" if u > 0.74 else "br0")
			if absf(u - 0.74) < 0.04:
				c = "d1"
		elif t > 0.42 and t < 0.66 and u > 0.3 and u < 0.56 and fposmod(t * ln + s * 0.7, 3.4) < 1.0:
			c = "d1"                                         # serrátil
		if t > 0.82 and u < 0.45 and u > 0.12:
			c = "g0" if c == "br0" else c                    # trapézio alto
		return c)

## Crina eriçada: mechas compridas e irregulares da nuca até o meio das costas, deitadas para trás (pelo, não
## espinho): cada mecha é um fio de 2-3 px que afina, com a ponta clara; tamanhos alternados.
func crina(hd: Vector2, top: Vector2, hip: Vector2, dn: Vector2, fr: Vector2, ln: float, pr: Array, size := 1.0) -> void:
	var e6: Vector2 = prof_at(pr, 0.6)
	var e9: Vector2 = prof_at(pr, 0.92)
	var pts := [hd + V(-8, -5), top + fr * (e9.x * 0.55) + dn * 3.0, hip + dn * ln * 0.86 + fr * (e9.x + 0.5), hip + dn * ln * 0.58 + fr * (e6.x + 2.0)]
	var n := 16
	for i in n:
		var t := float(i) / float(n - 1)
		var seg := t * 3.0
		var si := mini(int(seg), 2)
		var b: Vector2 = (pts[si] as Vector2).lerp(pts[si + 1], seg - si)
		var dirv := (-fr * 0.7 - dn * (0.35 + 0.4 * t) + V(0, -0.25)).normalized()
		var big := 1.0 - absf(t - 0.35) * 1.1
		var ln2 := (6.0 + 6.0 * big * (0.6 + 0.4 * hsh(float(i), 1.0, 3.0)) + (2.0 if i % 3 == 1 else 0.0)) * size
		var nrm := V(-dirv.y, dirv.x)
		var bend := (hsh(float(i), 2.0, 4.0) - 0.3) * 0.5
		var ww := 1.7 + 0.6 * big
		for j in int(ln2 * 2.0) + 1:
			var u := float(j) / (ln2 * 2.0)
			var c := b + dirv * (u * ln2) + nrm * (bend * u * u * ln2)
			var w := ww * (1.0 - u * 0.85)
			var col = "d1" if u < 0.35 else ("br0" if u < 0.75 else "g0")
			for k2 in range(-2, 3):
				var q := c + nrm * (k2 * 0.5)
				if absf(k2 * 0.5) <= w:
					P.put(int(floor(q.x)), int(floor(q.y)), col, 34)

## Tufo de pelo no cotovelo (aponta para trás).
func tufo(id: int, p: Vector2, dirv: Vector2, ln2: float) -> void:
	var n := V(-dirv.y, dirv.x)
	poly_fill(id, PackedVector2Array([p - n * 2.2, p + n * 2.2, p + dirv * ln2]), "d1", func(x: int, y: int):
		return "br0" if (V(x + 0.5, y + 0.5) - p).dot(dirv) > ln2 * 0.4 else "d1")

## Acabamento do pelo: poucos tufos de 1-2 px na silhueta e a LUZ DA LUA (aço frio) no contorno de cima/de trás.
func pelagem(amt: float) -> void:
	var W: int = P.cw
	var H: int = P.ch
	var cur: PackedInt32Array = P.ids.duplicate()
	var cimg: Image = P.img.duplicate()
	var isfur := func(x: int, y: int) -> bool:
		if x < 0 or y < 0 or x >= W or y >= H:
			return false
		return cur[y * W + x] in FUR_IDS and cn(cimg.get_pixel(x, y)) in FUR
	for y in H:
		for x in W:
			if cur[y * W + x] != 0:
				continue
			for d in [Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 1)]:
				if isfur.call(x + d.x, y + d.y):
					if hsh(x, y, 7.0) < 0.16 * amt:
						P.put(x, y, "d1" if hsh(x, y, 9.0) < 0.6 else "br0", cur[(y + d.y) * W + x + d.x])
					break
	# luz da lua: contorno de cima e de trás
	cur = P.ids.duplicate()
	cimg = P.img.duplicate()
	for y in H:
		for x in W:
			if not isfur.call(x, y):
				continue
			var up: bool = y == 0 or cur[(y - 1) * W + x] == 0
			var bk: bool = x == 0 or cur[y * W + x - 1] == 0
			if not (up or bk):
				continue
			var id: int = cur[y * W + x]
			if amt < 0.99 and hsh(x, y, 5.0) > amt:
				continue
			if up and bk:
				P.put(x, y, "st2", id)
			elif up and hsh(x, y, 6.0) < 0.75:
				P.put(x, y, "st1", id)
			elif bk and hsh(x, y, 8.0) < 0.5:
				P.put(x, y, "st0", id)

## Crachá do condomínio no cordão azul: cordão da nuca ao peito, cartão branco com faixa azul e fotinho.
func cracha(a: Vector2, b: Vector2, c: Vector2, id: int) -> void:
	wire(id, a, c, 1.0, "b2")
	wire(id, b, c, 0.5, "b1")
	var cp := c + V(0, 1)
	for yy in 5:
		for xx in 4:
			var col = "white"
			if yy == 0:
				col = "b2"
			elif xx == 0 or yy == 4:
				col = "g3"
			if yy == 2 and xx == 1:
				col = "br1"
			if yy == 3 and xx == 2:
				col = "g2"
			P.put(int(cp.x) - 1 + xx, int(cp.y) + yy, col, id)

## Farrapo solto no ar (pano rasgado voando).
func farrapo(c: Vector2, ang: float, w: float, h: float, ramp: Array, id: int) -> void:
	var pts := PackedVector2Array()
	for v in [V(-w, -h * 0.4), V(w, -h * 0.5), V(w * 0.6, h * 0.5), V(-w * 0.3, h * 0.6), V(-w * 0.9, h * 0.1)]:
		pts.append(c + P.rotv(v, ang))
	poly_fill(id, pts, ramp[1], func(x: int, y: int):
		var q: Vector2 = P.rotv(V(x + 0.5, y + 0.5) - c, -ang)
		return ramp[2] if q.y < -h * 0.2 else (ramp[0] if q.y > h * 0.25 else ramp[1]))

func wolf_hooks(p: Dictionary, st: String, k: float) -> Dictionary:
	var colete := st in ["humano", "t1", "t2"]
	var camisa := st in ["humano", "t1", "t2", "t3"]
	var claws := k >= 0.4
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if claws:
			garra(22, ctx.elb, ctx.hb, true, p.get("ckb", ""))
		if k >= 0.6:
			tufo(20, ctx.elb, V(-1, 0.5).normalized(), 4.0)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var pr := torso_prof(hip, dn, fr, ln)
		var hd: Vector2 = ctx.hd
		if k >= 0.6:
			musculos(hip, dn, fr, ln, pr)
		if camisa:
			over_id(P.TORSO, Rect2i(0, 0, FW, FH), func(x: int, y: int):
				var q := Vector2(x + 0.5, y + 0.5) - hip
				var t := q.dot(dn) / ln
				var s := q.dot(fr)
				var e: Vector2 = prof_at(pr, t)
				var k0 := cn(P.img.get_pixel(x, y))
				var cloth: bool = k0 in ["g3", "cream", "white", "ink", "d1", "d2", "st3"] and t > 0.26
				if k >= 0.6:
					cloth = k0 in ["g3", "cream", "white", "st3"] and t > 0.26
				if not cloth:
					return null
				var hv := hsh(x, y, 4.0)
				if st == "t2" and t > 0.36 and t < 0.98 and s < e.x + 3.5 + 1.5 * sin(t * 23.0) + hv * 1.5:
					return "g0" if s > e.x + 1.5 else "d2"
				if st == "t3":
					var keep := s > e.y - 3.5 - 2.0 * hsh(float(int(t * 14.0)), 0.0, 5.0) and t > 0.5
					if t > 0.9 and s > e.x + 2.0:
						keep = true
					if not keep:
						return "d2" if hv > 0.3 else "d1"
				if colete and t > 0.26 and t < 0.9:
					var front := e.y
					if s > front - 1.4 and t > 0.55:
						return null
					if st == "t2" and s < e.x + 4.5 + hv * 2.0:
						return null
					var c = "gr1"
					if s < e.x + 1.8:
						c = "gr0"
					elif s > front - 3.0 and t > 0.5 and t < 0.85:
						c = "gr2"
					if posmod(int(floor(s + 30.0)), 2) == 0 and c == "gr1" and t < 0.85:
						c = "gr0" if hv < 0.5 else c
					if t < 0.31:
						c = "gr0"
					return c
				return null)
		if k >= 0.6:
			var ang := rad_to_deg(atan2(dn.x, -dn.y))
			crina(hd, top, hip, dn, fr, ln, pr, 1.0 if k >= 0.95 else 0.7)
			# pescoço grosso ligando o dorso à cabeça
			blob(35, top.lerp(hd, 0.45) + fr * 0.5, 7.5, 6.5, ["d1", "br0", "g0"], ang)
		match st:
			"humano":
				P.pmap(P.HEAD, HEAD_CL, HEAD_CL_LEG, hd, CL_ANCHOR, ctx.hrot)
			"t1":
				var rows: Array = HEAD_CL.duplicate()
				rows[7] = "HGEEHHsssssYsl."
				rows[6] = "HGGHHHsBBBBBBl."
				rows[11] = "..HHHHssssWmWS."
				var lg: Dictionary = HEAD_CL_LEG.duplicate()
				lg["W"] = "cream"
				P.pmap(P.HEAD, rows, lg, hd, CL_ANCHOR, ctx.hrot)
			"t2":
				P.pmap(P.HEAD, HEAD_HALF, HALF_LEG, hd, Vector2i(7, 8), ctx.hrot)
			"t4":
				P.pmap(P.HEAD, wolf_head(true), HEAD_W_LEG, hd, W_ANCHOR, -42.0)
			"sig":
				P.pmap(P.HEAD, wolf_head(true), HEAD_W_LEG, hd, W_ANCHOR, ctx.hrot)
			_:
				P.pmap(P.HEAD, wolf_head(false), HEAD_W_LEG, hd, W_ANCHOR, ctx.hrot)
		_hd = hd
		# crachá: cordão da nuca e da frente do pescoço até o peito
		var na := top - fr * 2.5 + dn * 1.0
		var nb := top + fr * 2.0 + dn * 0.5
		if k >= 0.6:
			na = top.lerp(hd, 0.35) - fr * 3.0
			nb = top.lerp(hd, 0.35) + fr * 4.0 - dn * 2.0
		var e6: Vector2 = prof_at(pr, 0.62)
		var cc := hip + dn * ln * 0.6 + fr * (e6.y - 1.5)
		if st in ["t1", "t3", "guard", "sig"]:
			cc = V(maxf(cc.x, nb.x + 1.0), maxf(cc.y, nb.y + 9.0))
		if st == "t4":
			cc = nb + V(3, 9)
		cracha(na, nb, cc, 36)
		if k >= 0.95:
			wire(37, na + V(0, 1), nb + V(0, 1), 1.5, "cream", "g3")
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_hf = ctx.hf
		if k >= 0.6:
			tufo(60, ctx.elf, V(-1, 0.6).normalized(), 4.5)
		if claws:
			garra(62, ctx.elf, ctx.hf, false, p.get("ckf", ""))
		if k >= 0.6:
			# barra da calça social rasgada em franjas, com pelo saindo
			for id in [P.NEAR_THIGH, P.FAR_THIGH]:
				var ym := -1
				for y in P.ch:
					for x in P.cw:
						if P.ids[y * P.cw + x] == id and cn(P.img.get_pixel(x, y)) in ["st0", "st1"]:
							ym = maxi(ym, y)
				if ym < 0:
					continue
				for y in range(ym - 4, ym + 1):
					for x in P.cw:
						if P.ids[y * P.cw + x] == id and cn(P.img.get_pixel(x, y)) in ["st0", "st1"]:
							if hsh(x, 0.0, 12.0 + id) * 5.0 > float(ym - y) + 0.5 or (x % 3 == 0 and y > ym - 2):
								P.put(x, y, "br0", id)
		if k >= 0.4:
			pelagem(clampf((k - 0.3) / 0.7, 0.0, 1.0))
		if st == "t2":
			var hp: Vector2 = ctx.hip
			farrapo(hp + V(-14, -26), 30.0, 3.0, 2.0, ["gr0", "gr1", "gr2"], 91)
			farrapo(hp + V(-20, -14), -20.0, 2.5, 1.6, ["g3", "cream", "white"], 92)
			farrapo(hp + V(-9, -36), 60.0, 2.0, 1.5, ["g3", "cream", "white"], 93)
			P.put(int(hp.x) + 16, int(hp.y) - 34, "g3", 94)
			P.put(int(hp.x) + 19, int(hp.y) - 28, "g3", 95)
		if st == "t3":
			var hp: Vector2 = ctx.hip
			farrapo(hp + V(-20, -34), 20.0, 3.5, 2.2, ["g3", "cream", "white"], 91)
			farrapo(hp + V(-26, -20), -40.0, 3.0, 1.8, ["gr0", "gr1", "gr2"], 92)
			farrapo(hp + V(-12, -48), 70.0, 2.4, 1.6, ["g3", "cream", "white"], 93)
			farrapo(hp + V(-24, 6), 10.0, 2.6, 1.8, CALCA, 94)
			farrapo(hp + V(28, 14), -30.0, 2.2, 1.5, CALCA, 95)
	return p

## Os quadros do Clóvis/lobo. Coordenadas relativas ao pivô (entre os pés, na sola), virado para a direita.
func frames_wolf() -> Dictionary:
	P.skip_head = true
	var out := {}
	var bc := build_clovis()
	out["humano"] = P.fight_frame(bc, wolf_hooks({"hip": V(0, -41), "top": V(2, -69), "head": V(7, -78), "hrot": -8.0,
		"toef": V(10, -1), "toeb": V(-6, -1), "shoeb": "ball", "hf": V(-5, -40), "hb": V(9, -41), "gkf": "down", "gkb": "down",
		"pf": V(-0.2, 1.0), "pb": V(0.3, 1.0)}, "humano", 0.0), "humano", Vector2i(FW, FH), PIV)
	out["hh"] = _hd
	var b1 := build_wolf(0.15, false)
	b1.glove = "open"
	out["t1"] = P.fight_frame(b1, wolf_hooks({"hip": V(-2, -35), "top": V(9, -60), "head": V(17, -64), "hrot": 28.0,
		"toef": V(12, -1), "toeb": V(-9, -1), "shoeb": "ball", "hf": V(19, -62), "hb": V(11, -44), "gkf": "up", "gkb": "side",
		"pf": V(0.2, 1.0), "pb": V(0.0, 1.0)}, "t1", 0.15), "t1", Vector2i(FW, FH), PIV)
	var b2 := build_wolf(0.45, false, true)
	out["t2"] = P.fight_frame(b2, wolf_hooks({"hip": V(-2, -38), "top": V(5, -67), "head": V(14, -74), "hrot": -12.0,
		"toef": V(13, -1), "toeb": V(-10, -1), "shoeb": "ball", "hf": V(24, -50), "hb": V(-14, -52),
		"pf": V(0.0, 1.0), "pb": V(-0.5, 1.0), "ckf": "side", "ckb": "side:f"}, "t2", 0.45), "t2", Vector2i(FW, FH), PIV)
	var b3 := build_wolf(0.75, true)
	b3.sleeve_t = 0.16
	out["t3"] = P.fight_frame(b3, wolf_hooks({"hip": V(-3, -40), "top": V(10, -68), "head": V(24, -70),
		"toef": V(16, -1), "toeb": V(-11, -1), "hf": V(32, -52), "hb": V(-16, -58),
		"pf": V(0.0, 1.0), "pb": V(-0.4, -1.0), "ckf": "side", "ckb": "up:f"}, "t3", 0.75), "t3", Vector2i(FW, FH), PIV)
	var bw := build_wolf(1.0, true)
	out["t4"] = P.fight_frame(bw, wolf_hooks({"hip": V(-3, -45), "top": V(4, -81), "head": V(13, -91),
		"toef": V(15, -1), "toeb": V(-8, -1), "hf": V(18, -44), "hb": V(-8, -44),
		"pf": V(0.6, 0.3), "pb": V(-0.8, 0.3), "ckf": "down", "ckb": "down"}, "t4", 1.0), "t4", Vector2i(FW, FH), PIV)
	out["guard"] = P.fight_frame(bw, wolf_hooks({"hip": V(-5, -43), "top": V(12, -76), "head": V(29, -76),
		"toef": V(16, -1), "toeb": V(-12, -1), "hf": V(29, -38), "hb": V(21, -42),
		"pf": V(0.3, 1.0), "pb": V(0.2, 1.0), "ckf": "down", "ckb": "down"}, "guard", 1.0), "guard", Vector2i(FW, FH), PIV)
	out["head"] = _hd
	out["sig"] = P.fight_frame(bw, wolf_hooks({"hip": V(-6, -36), "top": V(9, -66), "head": V(25, -67), "hrot": -6.0,
		"toef": V(20, -1), "toeb": V(-16, -1), "shoeb": "ball", "hf": V(40, -56), "hb": V(-8, -86),
		"pf": V(0.0, 1.0), "pb": V(-1.0, 0.2), "ckf": "side", "ckb": "up"}, "sig", 1.0), "sig", Vector2i(FW, FH), PIV)
	P.skip_head = false
	return out


# ================================================================================================ LÚCIO (vampiro)
## Cabeça de perfil (direita): cabelo PRETO comprido até o ombro com reflexo roxo (P), franja emo varrida para a frente
## cobrindo a testa e metade do olho, orelha pontuda saindo do cabelo (E), rosto pálido e seco de 50 e poucos: olheira
## roxa (O), delineador (k), olho vermelho (e), sulco do nariz até a boca (w), nariz comprido e adunco, lábio escuro
## (m) e a ponta da presa (F). 17x19, âncora (7,9).
const HEAD_V := [
	"......hhhhh.......",
	"....hhhPPhhhh.....",
	"...hhhhhhPPhhhh...",
	"..HhhhhhhhhhPhhh..",
	".HHhhhhhhhhhhhhhh.",
	".HHHhhhhhhhhhhhhhs",
	"HHHHHhhhhhhhhhhhls",
	"HHHHHHhhhhhhhhslls",
	"HHHHHHEhhhhhhkkels",
	"HHHHHEESshhsssOOls",
	"HHHHHHESsssssssslln",
	"HHHHHHHSsSsssssslnn",
	"HHHHHHHSSwssssssS",
	"HHHHHHHHSswsssmmm",
	"HHHHHHHHSSswsssF",
	".HHHHHHHHSSsssss",
	".HHHHHHH..SSSss",
	"..HHHHHH",
	"..HHHHH",
	"...HHH",
]
const HEAD_V_LEG := {"H": "d1", "h": "d2", "P": "p1", "S": "g2", "s": "g3", "l": "cream", "E": "g3", "k": "ink",
	"e": "r2", "O": "p0", "w": "g2", "n": "g2", "m": "d1", "F": "white", "o": "ink", "R": "r3"}
## Boca aberta (declama/sibila): duas presas e o escuro da boca; o olho acende. Linhas trocadas.
const HEAD_V_OPEN := {13: "HHHHHHHHSswsssFoF", 14: "HHHHHHHHSSswssooo", 15: ".HHHHHHHHSSsssFs", 8: "HHHHHHEhhhhhhkkRls"}

func vamp_head(open: bool) -> Array:
	var rows: Array = HEAD_V.duplicate()
	if open:
		for k in HEAD_V_OPEN:
			rows[k] = HEAD_V_OPEN[k]
	return rows

## Bota gótica de plataforma com fivelas (w).
const BOTA_G := ["..DMw......", ".DMMw......", ".DMMw......", ".DMMwL.....", ".DMMMML....", "DMMMMMMLL..", "DMMMMMMMMMD", "ccccccccccc", "ccccccccccc"]
const BOTA_G_BALL := [".DMw.......", ".DMMw......", ".DMMwL.....", "..DMMwL....", "..DDMMMML..", "....DMMMMMD", ".....cccccc", ".....cccccc"]

func build_vamp(glove := "fist") -> Dictionary:
	var s := 1.1
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["g2", "g3", "cream"], "top": "tshirt", "sleeve_long": true, "shirt": ["d1", "r0", "r1"], "trim": "d1",
		"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "pants_add": 0.2,
		"belt": ["ink", "d1", "d2", "st3"],
		"shoes": ["d1", "d2", "g0", "st3", "ink"], "shoe_maps": shoes_of(BOTA_G, BOTA_G_BALL, Vector2i(10, 8), Vector2i(3, 2), Vector2i(10, 7), Vector2i(2, 1)),
		"glove": glove, "shoulder": 1.02, "hip_w": 0.92, "belly": -1.0,
		"arm_r": [3.0, 2.2, 2.4, 1.7], "leg_r": [4.0, 2.8, 2.6, 1.6]}
	return P.build(o)

var _vctx := {}

func vamp_hooks(p: Dictionary, st: String) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hip: Vector2 = ctx.hip
		var top: Vector2 = ctx.top
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		var pr := torso_prof(hip, dn, fr, ln)
		# lenço vinho franzido no pescoço (jabô), caindo pela frente da camisa
		var j0 := top + fr * 2.0 + dn * 0.5
		for i in 7:
			var c := j0 - dn * float(i) + fr * (0.6 * sin(i * 1.7))
			var w := 2.4 - i * 0.18
			blob(38, c, w, 1.2, ["g2", "g3", "cream"])
		# cinto de tachinhas
		over_id(P.TORSO, Rect2i(0, 0, FW, FH), func(x: int, y: int):
			var q := Vector2(x + 0.5, y + 0.5) - hip
			var t := q.dot(dn) / ln
			var s := q.dot(fr)
			if absf(t - 0.25) < 0.025 and posmod(int(floor(s + 30.0)), 3) == 0:
				return "st3"
			return null)
		# corrente pendurada do cinto até o bolso de trás
		var e2: Vector2 = prof_at(pr, 0.25)
		wire(39, hip + dn * ln * 0.24 + fr * (e2.y - 2.0), hip + dn * ln * 0.2 + fr * (e2.x + 1.0), 4.0, "st2")
		var hd: Vector2 = ctx.hd
		P.pmap(P.HEAD, vamp_head(st in ["sig", "t4"]), HEAD_V_LEG, hd, Vector2i(10, 10), ctx.hrot)
		_hd = hd
		_vctx = ctx.duplicate()
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_hf = ctx.hf
		_vctx["hf"] = ctx.hf
		_vctx["elf"] = ctx.elf
		# unhas pretas e anel de prata (mão da frente)
		var hf: Vector2 = ctx.hf
		var n := 0
		for y in range(int(hf.y) - 4, int(hf.y) + 5):
			for x in range(int(hf.x) - 4, int(hf.x) + 5):
				if idat(x, y) == P.NEAR_GLOVE and cn(P.img.get_pixel(x, y)) == "cream" and n < 3 and hsh(x, y, 2.0) < 0.6:
					P.put(x, y, "d1", P.NEAR_GLOVE)
					n += 1
	return p

## Capa: camada própria (atrás do corpo, ou por cima quando ele está enrolado). Pano preto com brilho roxo, forro
## vinho na borda que vira, pregas verticais, barra recortada em pontas de asa; gola alta pontuda atrás da cabeça.
func capa(mode: String) -> Image:
	P.canvas(FW, FH)
	var c := _vctx
	var O := PIV
	var top: Vector2 = c.top - O
	var hip: Vector2 = c.hip - O
	var hd: Vector2 = c.hd - O
	var outer := []
	var lining := []
	match mode:
		"guard":
			outer = [top + V(3, -1), top + V(-5, -3), V(-14, -60), V(-20, -34), V(-25, -12), V(-21, -15), V(-17, -9), V(-12, -14), V(-7, -8), V(-2, -13), V(1, -20), hip + V(2, -6), top + V(2, 6)]
			lining = [V(-20, -34), V(-25, -12), V(-21, -15), V(-17, -9), V(-17, -22)]
		"sig":
			outer = [top + V(3, -1), top + V(-6, -4), V(-22, -78), V(-34, -64), V(-40, -40), V(-36, -42), V(-33, -32), V(-28, -36), V(-24, -24), V(-19, -30), V(-14, -18), V(-9, -24), V(-4, -14), V(0, -22), hip + V(2, -4), top + V(2, 6)]
			lining = [V(-22, -78), V(-34, -64), V(-40, -40), V(-36, -42), V(-33, -32), V(-28, -36), V(-24, -24), V(-19, -30), V(-16, -50)]
		"open":
			var hb: Vector2 = c.hb - O
			var hf: Vector2 = c.hf - O
			outer = [top + V(3, -1), top + V(-6, -4), hb + V(-2, -4), hb + V(-12, 6), V(-30, -34), V(-24, -34), V(-22, -22), V(-16, -28), V(-12, -16), V(-6, -22), V(-1, -12), V(6, -20), V(12, -12), V(18, -22), V(24, -16), V(28, -30), hf + V(4, 6), hf + V(2, -2), top + V(4, 4)]
			lining = [hb + V(-2, -4), hb + V(-12, 6), V(-30, -34), V(-24, -34), V(-22, -22), V(-16, -28), V(-12, -16), V(-6, -22), V(-1, -12), V(6, -20), V(12, -12), V(18, -22), V(24, -16), V(28, -30), hf + V(4, 6), hf + V(2, -2), top + V(4, 6), hip + V(4, 0), hip + V(-6, 2)]
		"wrap":
			outer = [hd + V(-9, 3), hd + V(-4, 6), hd + V(4, 7), hd + V(8, 9), V(18, -36), V(20, -18), V(18, -4), V(14, -1), V(9, -5), V(4, 0), V(-1, -4), V(-6, 0), V(-11, -4), V(-16, 0), V(-18, -12), V(-16, -30), V(-12, -44)]
	var po := pts_of(O, outer)
	var anc := top + O + V(-2, -2)
	poly_fill(70, po, "d2", func(x: int, y: int):
		var q := V(x + 0.5, y + 0.5) - anc
		var r := q.length()
		var a := atan2(q.x, q.y)
		var ph := fposmod(a * r * 0.21 + 0.6 * sin(r * 0.15), 5.0)
		var col = "d2"
		if ph < 0.9:
			col = "p0"
		elif ph > 3.2:
			col = "d1"
		elif ph > 2.6 and bayer(x, y) < 0.5:
			col = "d1"
		return col)
	if lining.size() >= 3:
		var pl := pts_of(O, lining)
		poly_fill(71, pl, "r0", func(x: int, y: int):
			if not Geometry2D.is_point_in_polygon(V(x + 0.5, y + 0.5), po):
				return null
			var q := V(x + 0.5, y + 0.5) - anc
			var r := q.length()
			var ph := fposmod(atan2(q.x, q.y) * r * 0.21 + 0.6 * sin(r * 0.15), 5.0)
			return "r1" if ph < 0.9 else ("p0" if ph > 3.4 else "r0"))
	# gola alta pontuda atrás da cabeça (forro vinho por dentro)
	if mode != "wrap":
		var g := pts_of(O, [top + V(2, 0), top + V(-7, 0), hd + V(-12, -3), hd + V(-8, 1), hd + V(-7, -4), hd + V(-3, 3), top + V(3, -3)])
		var hda := hd + O
		poly_fill(72, g, "d1", func(x: int, y: int):
			var q := V(x + 0.5, y + 0.5)
			return "r0" if (q - hda).x > -6.5 else ("p0" if (x + y) % 5 == 0 else "d1"))
	return P.finish()

## Junta capa e corpo: capa atrás (ou na frente, enrolado).
func com_capa(body: Image, mode: String, na_frente := false) -> Image:
	var cp := capa(mode)
	if na_frente:
		var im: Image = body.duplicate()
		im.blend_rect(cp, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
		return im
	cp.blend_rect(body, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
	return cp

## Morcego (de frente, asas abertas): meia-figura espelhada. M membrana, m dedo da asa, B/b corpo, E orelha,
## r olho vermelho, W presinha.
const BAT_UP_HALF := [
	"m................",
	"mM...............",
	".mMM.............",
	".mMMM.......E....",
	"..mMMMM.....EE...",
	"..mMMMMMM...BBBBB",
	"...mMmMMMMMBBbBBB",
	"...mMMmMMMMBBBrBB",
	"....mMMMmMMMBBBBB",
	"....m.MMMMmMMBBWB",
	".......m.MMMmBBBB",
	"..........m..mBBB",
	"...............BB",
]
const BAT_DN_HALF := [
	"............E....",
	"............EE...",
	"...........BBBBBB",
	"......MMMMMBBbBBB",
	"...MMMMMMMMBBBrBB",
	".MMMmMMMMMMMBBBBB",
	"MMMmMMMMmMMMBBBWB",
	"MMm.MMMmMMMMMBBBB",
	"Mm..MMm.MMMmMBBBB",
	"m...Mm..MMm..mBBB",
	"....m...Mm.....BB",
	"........m........",
]
const BAT_LEG := {"M": "p0", "m": "d1", "B": "d2", "b": "g0", "E": "d2", "r": "r2", "W": "white"}
const BATLET_HALF := ["m...", "mm.B", ".mmB", "...B"]
const BATLET2_HALF := ["....", "...B", "mmmB", "m..B"]

func mirror_rows(half: Array) -> Array:
	var out := []
	for r in half:
		var s: String = r
		var rev := ""
		for i in range(s.length() - 2, -1, -1):
			rev += s[i]
		out.append(s + rev)
	return out

func bat_img(up: bool) -> Image:
	P.canvas(40, 20)
	P.pmap(1, mirror_rows(BAT_UP_HALF if up else BAT_DN_HALF), BAT_LEG, V(20, 9), Vector2i(16, 6))
	return P.finish()

## Revoada: n morceguinhos espalhados numa elipse (cx, cy, rx, ry) em volta de um ponto, com semente.
func revoada(im: Image, c: Vector2, rx: float, ry: float, n: int, seed_: int, dark := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	P.canvas(im.get_width(), im.get_height())
	for i in n:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf())
		var p := c + V(cos(a) * rx * r, sin(a) * ry * r)
		var rows := mirror_rows(BATLET_HALF if rng.randf() < 0.5 else BATLET2_HALF)
		P.pmap(100 + i, rows, {"m": "d1" if dark else "p0", "B": "d2"}, p, Vector2i(3, 1))
	var o: Image = P.finish()
	im.blend_rect(o, Rect2i(Vector2i.ZERO, o.get_size()), Vector2i.ZERO)

func frames_vamp() -> Dictionary:
	P.skip_head = true
	var out := {}
	var bv := build_vamp("fist")
	var bo := build_vamp("open")
	var g: Image = P.fight_frame(bv, vamp_hooks({"hip": V(0, -43), "top": V(3, -73), "head": V(9, -83),
		"toef": V(14, -1), "toeb": V(-4, -1), "hf": V(17, -65), "hb": V(12, -70), "pf": V(0.3, 1.0), "pb": V(0.0, 1.0)}, "guard"), "V guard", Vector2i(FW, FH), PIV)
	out["head"] = _hd
	out["guard"] = com_capa(g, "guard")
	var s: Image = P.fight_frame(bo, vamp_hooks({"hip": V(-1, -42), "top": V(0, -72), "head": V(5, -83), "hrot": -14.0,
		"toef": V(12, -1), "toeb": V(-6, -1), "hf": V(25, -89), "hb": V(9, -60), "gkf": "up", "gkb": "side",
		"pf": V(0.6, 0.6), "pb": V(-0.2, 1.0)}, "sig"), "V sig", Vector2i(FW, FH), PIV)
	out["sig"] = com_capa(s, "sig")
	out["hs"] = _hd
	var t4: Image = P.fight_frame(bo, vamp_hooks({"hip": V(-1, -41), "top": V(-1, -71), "head": V(3, -82), "hrot": -20.0,
		"toef": V(13, -1), "toeb": V(-8, -1), "hf": V(26, -72), "hb": V(-20, -74), "gkf": "side", "gkb": "side:f",
		"pf": V(0.0, -1.0), "pb": V(0.0, -1.0)}, "t4"), "V t4", Vector2i(FW, FH), PIV)
	out["t4"] = com_capa(t4, "open")
	var t3: Image = P.fight_frame(bv, vamp_hooks({"hip": V(-4, -26), "top": V(6, -50), "head": V(14, -57), "hrot": 14.0,
		"toef": V(14, -1), "toeb": V(-12, -1), "shoeb": "ball", "hf": V(15, -44), "hb": V(11, -46), "pf": V(0.3, 1.0), "pb": V(0.0, 1.0)}, "t3"), "V t3", Vector2i(FW, FH), PIV)
	out["t3_body"] = t3
	out["t3"] = com_capa(t3, "wrap", true)
	P.skip_head = false
	return out

# ================================================================================================ quadros do morcego
## Quadro 128x136 (mesmo pivô) com o morcego no ar.
func card_bat(kind: String, frs: Dictionary) -> Image:
	var im: Image = L.blank(FW, FH)
	match kind:
		"voo":
			var b1 := bat_img(true)
			var b2 := bat_img(false)
			im.blend_rect(b2, Rect2i(0, 0, 40, 20), Vector2i(66, 22))
			im.blend_rect(b1, Rect2i(0, 0, 40, 20), Vector2i(34, 46))
			revoada(im, V(96, 70), 10, 6, 3, 11)
		"mergulho":
			for k in 4:
				for j in 5:
					fx(im, 92 - k * 9 - j, 34 + k * 14 + j * 2, "d2")
			var b2 := bat_img(false)
			im.blend_rect(b2, Rect2i(0, 0, 40, 20), Vector2i(40, 96))
			revoada(im, V(84, 60), 14, 18, 6, 12)
			for x in range(40, 90):
				if hsh(x, 0.0, 3.0) < 0.5:
					fx(im, x, int(PIV.y) - int(hsh(x, 1.0, 4.0) * 3.0), "d2")
		"revoada":
			var sil: Image = (frs.t3 as Image).duplicate()
			for y in FH:
				for x in FW:
					var c := sil.get_pixel(x, y)
					if c.a > 0.5:
						var eye := cn(c) in ["r2", "r3"]
						sil.set_pixel(x, y, L.col("r3" if eye else ("ink" if hsh(x, y, 2.0) < 0.5 else "d1")))
			im.blend_rect(sil, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
			revoada(im, V(62, 86), 26, 40, 34, 21)
			revoada(im, V(60, 40), 18, 14, 8, 22, true)
		"envolto":
			im.blend_rect(frs.t3, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
			revoada(im, V(40, 40), 22, 16, 7, 23)
		"abre":
			im.blend_rect(frs.t4, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
			revoada(im, V(30, 26), 18, 10, 4, 24)
	return im

# ================================================================================================ momentos (arena)
func champ_at(im: Image, fr: Image, ox: int) -> void:
	sombra(im, ox, 18)
	im.blend_rect(flipped(fr), Rect2i(0, 0, FW, FH), Vector2i(ox - PIV_FLIPX, FLOOR - int(PIV.y)))

## Lobo: a lua cheia "acende" (halo maior, céu mais claro em volta), ele uiva; farrapos da roupa no chão.
func momento_lobo(w: Dictionary) -> Image:
	var im := ringue("")
	var moon := V(214, 44)
	for y in range(0, 120):
		for x in range(140, 300):
			var dm := (V(x, y) - moon).length()
			if dm > 31.0 and dm < 58.0 and bayer(x, y) < (1.0 - (dm - 31.0) / 27.0) * 0.55:
				var k := cn(im.get_pixel(x, y))
				if k in ["d1", "b0"]:
					im.set_pixel(x, y, L.col("b1"))
				elif k == "b1":
					im.set_pixel(x, y, L.col("b2"))
	var vx := 104
	sombra(im, vx, 13)
	im.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(vx - VPIV2.x, FLOOR - VPIV2.y))
	champ_at(im, w.t4, 196)
	overlay(im, func():
		farrapo(V(170, 168), 15.0, 3.5, 2.0, ["g3", "cream", "white"], 1)
		farrapo(V(226, 170), -25.0, 3.0, 1.8, ["gr0", "gr1", "gr2"], 2)
		farrapo(V(150, 172), 40.0, 2.6, 1.6, CALCA, 3))
	return im

## Vampiro: morcegos cruzam a lua e rodam em volta dele enquanto a capa abre.
func momento_vamp(v: Dictionary) -> Image:
	var im := ringue("")
	revoada(im, V(214, 44), 40, 24, 10, 31, true)
	var vx := 104
	sombra(im, vx, 13)
	im.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(vx - VPIV2.x, FLOOR - VPIV2.y))
	champ_at(im, v.t4, 200)
	revoada(im, V(206, 96), 46, 34, 12, 32)
	return im

# ================================================================================================ prancha
func bbox(im: Image) -> Rect2i:
	var r := Rect2i()
	var first := true
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.5:
				if first:
					r = Rect2i(x, y, 1, 1)
					first = false
				else:
					r = r.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	return r

## Cartão 2x: quadro sobre o fundo noturno com o chão; corta o topo vazio.
func card2(fr: Image, label: String, cut: int) -> Image:
	var bg := painel(FW, FH - cut)
	L.R(bg, 0, int(PIV.y) + 1 - cut, FW, FH, "d1")
	bg.blend_rect(flipped(fr), Rect2i(0, cut, FW, FH - cut), Vector2i.ZERO)
	var c: Image = P.scaled(bg, 2)
	L.text(c, label, 5, 5, "g3", 1, "ink")
	return c

func prancha(w: Dictionary, v: Dictionary) -> Image:
	var W := 1880
	var im: Image = L.blank(W, 2400)
	im.fill(L.col("d1"))
	titulo(im, "8B3 - RINGUE DA LUA: AMOSTRA DOS DOIS LUTADORES DA CHAVE (PARA O DONO APROVAR)", 16, 12, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_ringue_lobo_vampiro.gd). RIG DOS ADVERSÁRIOS COM CORPO PRÓPRIO, CABEÇA/MÃOS/PATAS/CAPA/MORCEGO DESENHADOS COMO MAPAS DE PIXEL. PALETA DE 45. VIRADOS PARA A ESQUERDA COMO NO JOGO. NADA FOI PARA O JOGO.", 16, 44, "g2", 1)
	var y := 64
	# 1. escala
	titulo(im, "1. ESCALA EM 3X E 1X, MESMO CHÃO: VULTO / CLÓVIS (HUMANO) / O LOBO (GUARDA) / LÚCIO (GUARDA)", 16, y)
	y += 24
	var cut := 26
	var lw := 440
	var lh := FH - cut
	var line := painel(lw, lh)
	L.R(line, 0, int(PIV.y) + 1 - cut, lw, lh, "d1")
	var gy := int(PIV.y) - cut
	var xs := [60, 160, 270, 380]
	line.blend_rect(vulto_idle(), Rect2i(0, 0, VFW2, 104), Vector2i(xs[0] - VPIV2.x, gy - VPIV2.y))
	var lst := [w.humano, w.guard, v.guard]
	for i in 3:
		line.blend_rect(flipped(lst[i]), Rect2i(0, 0, FW, FH), Vector2i(xs[i + 1] - PIV_FLIPX, gy - int(PIV.y)))
	var l3: Image = P.scaled(line, 3)
	im.blend_rect(l3, Rect2i(Vector2i.ZERO, l3.get_size()), Vector2i(16, y))
	im.blend_rect(line, Rect2i(Vector2i.ZERO, line.get_size()), Vector2i(16 + l3.get_width() + 16, y + l3.get_height() - lh))
	var labs := ["VULTO", "CLÓVIS", "O LOBO", "LÚCIO"]
	for i in 4:
		L.text_center(im, labs[i], 16 + xs[i] * 3, y + l3.get_height() - 22, "white", 2, "ink")
	var nx := 16 + l3.get_width() + 16
	var ny := y + 6
	for ln in ["O LOBO É O MAIOR DO JOGO ATÉ AQUI: CURVADO, OMBROS E DORSO", "ENORMES, BRAÇOS ATÉ O JOELHO. MESMO CURVADO,",
			"A CABEÇA FICA NA ALTURA DA DO VULTO (DÁ PRA SOCAR).", "", "LÚCIO É ALTO E MAGRO; A CAPA AUMENTA A SILHUETA",
			"PARA TRÁS, NUNCA PARA A FRENTE (NÃO TAPA O GOLPE).", "", "QUADRO DE TRABALHO 128X136. NO JOGO: VER NOTA NO FIM."]:
		L.text(im, ln, nx, ny, "cream", 1, "ink")
		ny += 12
	y += l3.get_height() + 22
	var secs := [
		{"nome": "2. CLÓVIS BARRETO", "sub": "O LOBO DO CONDOMÍNIO - SÍNDICO DE DIA, LOBO DE LUA CHEIA",
			"cards": [[w.humano, "HUMANO: ENTRA DE CRACHÁ"], [w.t1, "T1: A LUA PEGA (DOR)"], [w.t2, "T2: A ROUPA RASGA"],
				[w.t3, "T3: CRESCE E CURVA"], [w.t4, "T4: UIVA PARA A LUA"], [w.guard, "FORMA FINAL: GUARDA"], [w.sig, "ASSINATURA: O BOTE"]],
			"mom": momento_lobo(w), "momt": "O MOMENTO NO RINGUE (2X): A LUA CHEIA ACENDE, ELE UIVA, A ROUPA DE SÍNDICO FICA NO CHÃO",
			"fala": "\"AGORA EU ESTOU DE FOLGA.\"",
			"linhas": ["HUMANO: SÍNDICO COMUM DE 40 E POUCOS - CAMISA SOCIAL DE MANGA CURTA, COLETE DE TRICÔ VERDE, CALÇA SOCIAL CINZA,",
				"SAPATO PRETO, BIGODÃO, COSTELETA GROSSA, SOBRANCELHA EMENDADA E A TÊMPORA GRISALHA (AS DICAS DO BICHO). CRACHÁ NO CORDÃO AZUL.",
				"LOBO: EM PÉ E CURVADO PARA A FRENTE, DORSO E OMBROS ENORMES COM CRINA ERIÇADA DEITADA PARA TRÁS, BRAÇOS COMPRIDOS ATÉ O",
				"JOELHO COM GARRAS ABERTAS, PERNA DE LOBO (JOELHO PARA TRÁS / DIGITÍGRADA), FOCINHO COMPRIDO COM OS DENTES À MOSTRA,",
				"ORELHAS EM PÉ, OLHO AMARELO ACESO. PELAGEM MARROM-PRETA EM 3 TONS + CONTORNO FRIO DE LUZ DA LUA NAS COSTAS E NA CABEÇA.",
				"SOBRA DA ROUPA: A CALÇA SOCIAL VIROU BERMUDA EM FARRAPO (É O CALÇÃO RASGADO DO DISCÍPULO), A GOLA E O CRACHÁ PENDURADO.",
				"SEM SANGUE: BOCA ESCURA, DENTES CREME, GARRAS CREME. NADA VERMELHO NELE."]},
		{"nome": "3. LÚCIO VESPERTINO", "sub": "O POETA DO SERENO - CHEGA VOANDO, DECLAMA E SÓ LUTA DEPOIS DO TERCEIRO VERSO",
			"cards": [[card_bat("voo", v), "MORCEGO: CHEGA VOANDO"], [card_bat("mergulho", v), "T1: MERGULHA NO TELHADO"],
				[card_bat("revoada", v), "T2: VIRA REVOADA"], [card_bat("envolto", v), "T3: ENVOLTO NA CAPA"],
				[card_bat("abre", v), "T4: ABRE A CAPA"], [v.guard, "FORMA FINAL: GUARDA"], [v.sig, "ASSINATURA: DECLAMA"]],
			"mom": momento_vamp(v), "momt": "O MOMENTO NO RINGUE (2X): OS MORCEGOS CRUZAM A LUA E RODAM EM VOLTA DELE ENQUANTO A CAPA ABRE",
			"fala": "\"A NOITE É LONGA, MAS EU SOU PIOR.\"",
			"linhas": ["UNS 50 E POUCOS: ROSTO PÁLIDO E SECO, SULCO DO NARIZ À BOCA, OLHEIRA ROXA, DELINEADOR PRETO, NARIZ COMPRIDO.",
				"CABELO PRETO (NUNCA BRANCO) COMPRIDO ATÉ O OMBRO COM REFLEXO ROXO E A FRANJA EMO VARRIDA COBRINDO A TESTA ATÉ O OLHO.",
				"OLHO VERMELHO, PRESAS SÓ QUANDO ABRE A BOCA. CAMISA VINHO DE MANGA LONGA, JABÔ CREME (O POETA), CALÇA PRETA JUSTA,",
				"CINTO DE TACHINHAS COM CORRENTE, BOTA DE PLATAFORMA COM FIVELAS, UNHAS PRETAS. CAPA PRETA COM BRILHO ROXO, FORRO VINHO",
				"E GOLA ALTA ATRÁS DA CABEÇA; A BARRA RECORTADA LEMBRA ASA DE MORCEGO. O MORCEGO É O PRÓPRIO LÚCIO: ROXO-ESCURO, OLHO VERMELHO.",
				"SEM SANGUE: O VERMELHO DELE É O VINHO DA ROUPA E O OLHO. NADA DE CONDE, NADA DE PERSONAGEM CONHECIDO."]},
	]
	var cutc := 18
	for sc in secs:
		titulo(im, String(sc.nome), 16, y, 3)
		L.text(im, String(sc.sub), 16 + L.text_w(String(sc.nome), 3) + 12, y + 8, "g3", 2)
		y += 32
		var ch := 0
		var cards: Array = sc.cards
		for i in cards.size():
			var c2 := card2(cards[i][0], cards[i][1], cutc)
			var x0 := 16 + i * (c2.get_width() + 8)
			im.blend_rect(c2, Rect2i(Vector2i.ZERO, c2.get_size()), Vector2i(x0, y))
			# 1x no canto
			var c1 := painel(FW, FH - cutc)
			L.R(c1, 0, int(PIV.y) + 1 - cutc, FW, FH, "d1")
			c1.blend_rect(flipped(cards[i][0]), Rect2i(0, cutc, FW, FH - cutc), Vector2i.ZERO)
			var small := c1.get_region(Rect2i(32, 30, 64, FH - cutc - 30))
			im.blend_rect(small, Rect2i(Vector2i.ZERO, small.get_size()), Vector2i(x0 + c2.get_width() - 66, y + c2.get_height() - small.get_height() - 2))
			ch = c2.get_height()
		y += ch + 14
		titulo(im, String(sc.momt), 16, y, 2, "y2")
		y += 22
		var m2: Image = P.scaled(sc.mom, 2)
		im.blend_rect(m2, Rect2i(Vector2i.ZERO, m2.get_size()), Vector2i(16, y))
		var tx := 16 + m2.get_width() + 20
		var ty := y + 4
		L.text(im, "FALA AO TRANSFORMAR:", tx, ty, "g3", 2, "ink")
		ty += 22
		L.text(im, String(sc.fala), tx, ty, "y1", 2, "ink")
		ty += 34
		for ln in sc.linhas:
			L.text(im, ln, tx, ty, "cream", 1, "ink")
			ty += 13
		y += m2.get_height() + 22
	var notas := ["A TRANSFORMAÇÃO É SÓ VISUAL (UM MOMENTO CURTO NA ENTRADA, COMO O APAGÃO DO APAGÃO) E NÃO MEXE NA LUTA. AS 4 POSES SÃO QUADROS-CHAVE: NO ELENCO VIRAM 6-8 QUADROS.",
		"ESCALA NO JOGO: OS QUADROS AQUI SÃO 128X136 (PIVÔ 64,130). " + String(w.nota) + " " + String(v.nota),
		"PRECISA DE PIXEL ARTIST HUMANO NA VERSÃO FINAL: ROSTO DO LÚCIO EM 1X, PELO DO LOBO QUADRO A QUADRO, A ROUPA RASGANDO E A CAPA/REVOADA ANIMADAS."]
	for ln in notas:
		L.text(im, ln, 16, y, "g3", 1, "ink")
		y += 13
	return im.get_region(Rect2i(0, 0, W, y + 12))

## Cabe no contrato de luta 112x104 com pivô (56,98)? Devolve o texto da nota.
func cabe(nome: String, frs: Array) -> String:
	var up := 0
	var lft := 0
	var rgt := 0
	for f in frs:
		var r := bbox(f)
		up = maxi(up, int(PIV.y) - r.position.y)
		rgt = maxi(rgt, r.end.x - int(PIV.x))
		lft = maxi(lft, int(PIV.x) - r.position.x)
	var ok := up <= 98 and rgt <= 56 and lft <= 56
	print("%s: altura %d, frente %d, costas %d -> %s" % [nome, up, rgt, lft, "cabe" if ok else "NAO cabe"])
	return "%s: ALTURA %d PX, %d À FRENTE E %d ATRÁS DO PIVÔ - %s." % [nome, up, rgt, lft, "CABE NO 112X104" if ok else "PEDE QUADRO MAIOR NO MANIFEST"]

# ================================================================================================ debug
func debug_sheet(frs: Array, k := 4) -> Image:
	var im: Image = L.blank(FW * k * frs.size() + 8 * frs.size(), FH * k)
	im.fill(L.col("d1"))
	var vul := vulto_idle()
	for i in frs.size():
		var bg := painel(FW, FH)
		L.R(bg, 0, int(PIV.y) + 1, FW, FH, "d1")
		bg.blend_rect(vul.get_region(Rect2i(0, 0, 50, 104)), Rect2i(0, 0, 50, 104), Vector2i(-24, int(PIV.y) - 98))
		bg.blend_rect(flipped(frs[i]), Rect2i(0, 0, FW, FH), Vector2i(0, 0))
		var s: Image = P.scaled(bg, k)
		im.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(i * (FW * k + 8), 0))
	return im

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir: String = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	for k in L.PAL_HEX:
		NAME[String(L.PAL_HEX[k]).to_lower()] = k
	for pair in [[HEAD_CL, "HEAD_CL"], [HEAD_HALF, "HEAD_HALF"], [HEAD_W, "HEAD_W"]]:
		var w0: int = (pair[0][0] as String).length()
		for i in (pair[0] as Array).size():
			if (pair[0][i] as String).length() != w0:
				print("AVISO %s linha %d tem %d colunas (esperado %d)" % [pair[1], i, (pair[0][i] as String).length(), w0])
	var w := frames_wolf()
	var mode: String = args[2] if args.size() > 2 else "debug"
	if mode == "final":
		var vv := frames_vamp()
		w["nota"] = cabe("O LOBO (GUARDA E ASSINATURA)", [w.guard, w.sig])
		vv["nota"] = cabe("LÚCIO (GUARDA E ASSINATURA)", [vv.guard, vv.sig])
		prancha(w, vv).save_png(out_dir + "fase8b3_amostra_lobo_vampiro.png")
	if mode == "debug":
		debug_sheet([w.humano, w.t1]).save_png(out_dir + "dbg_l1.png")
		debug_sheet([w.t2, w.t3]).save_png(out_dir + "dbg_l2.png")
		debug_sheet([w.t4, w.guard]).save_png(out_dir + "dbg_l3.png")
		debug_sheet([w.sig]).save_png(out_dir + "dbg_l4.png")
		var v := frames_vamp()
		debug_sheet([v.guard, v.sig]).save_png(out_dir + "dbg_v1.png")
		debug_sheet([v.t4, v.t3]).save_png(out_dir + "dbg_v2.png")
		var bi: Image = L.blank(100, 30)
		bi.fill(L.col("b0"))
		bi.blend_rect(bat_img(true), Rect2i(0, 0, 40, 20), Vector2i(2, 4))
		bi.blend_rect(bat_img(false), Rect2i(0, 0, 40, 20), Vector2i(50, 4))
		revoada(bi, V(50, 15), 40, 10, 6, 3)
		P.scaled(bi, 4).save_png(out_dir + "dbg_bat.png")
		var z: Image = L.blank(40 * 4, 40)
		z.fill(L.col("b0"))
		var cs := [[flipped(v.guard), v.head], [flipped(w.guard), w.head], [flipped(w.humano), w.hh], [flipped(v.sig), v.hs]]
		for i in cs.size():
			var hd2: Vector2 = cs[i][1]
			var cx := FW - 1 - int(hd2.x)
			z.blend_rect(cs[i][0], Rect2i(cx - 20, int(hd2.y) - 20, 40, 40), Vector2i(i * 40, 0))
		P.scaled(z, 8).save_png(out_dir + "dbg_heads.png")
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out_dir)
	quit()
