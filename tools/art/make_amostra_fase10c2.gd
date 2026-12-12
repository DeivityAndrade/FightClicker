extends SceneTree
## Fase 10c2 (Diretor de Arte): AMOSTRA do pano da passiva O LENÇOL (arte do Gato Preto), para o dono aprovar ANTES da
## folha completa (escopo §4 e critério 20). Só amostra: NÃO grava nada em assets/ nem no manifest.
## Saída: docs/arte/mockups/fase10c2_pano_amostra.png
##
## O PANO (regra de cor, para a folha final):
##   - tecido BREU: base d1, dobra d2, crista g0, sombra funda ink; borda de luz g1 (lua/refletor) em cima e à esquerda;
##   - BARRA VERMELHA costurada (r0/r1/r2 + pontos r3), a cor da faixa do vulto: é a assinatura do capuz;
##   - estêncil do gato do bairro (cabeça com orelhas, g2) no alto do pano, como o grafite da Ronda;
##   - contorno ink só por fora. Mesmas cores de dia e de noite. Sem alfa parcial, sem modulate.
##   Diferente do lençol do Magno (10a: creme, faixas, estrelas roxas, borda em onda, cobre o ringue) e do golpe O LENÇOL
##   (10b: lona cinza da capa, remendo azul, cobre o VULTO). Este é escuro, de barra reta vermelha e veste o ADVERSÁRIO.
##
## Forma: o pano não é um retângulo colado. Ele é "pendurado" no corpo do adversário: o topo de cada coluna do sprite
## (dilatado) vira apoio, e o pano cai dos apoios em rampa (tenda), então a cabeça, o ombro e a luva estendida marcam o
## volume por baixo, com dobras que nascem nos apoios e abrem até a barra. Serve para qualquer tamanho de quadro.
## A silhueta mexe por baixo porque o pano é recalculado do quadro de pose do adversário (guarda, apanhando).
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10c2.gd -- <repo> [<pasta_debug>]

var L
var P
var R := ""

const PL := Vector2i(296, 318)   # pivô do jogador na tela de luta
const OP := Vector2i(346, 318)   # pivô do adversário
const TILE := Rect2i(222, 150, 212, 190)   # recorte das sequências (1x)
const PAD := 26

# ------------------------------------------------------------------------------------------------ cores do pano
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

const OPPS := {
	"pequeno": {"dir": "assets/sprites/opponents/opp_fast/opp_fast_", "fw": 112, "fh": 104, "piv": Vector2i(56, 98), "ko": 4,
		"nome": "PEQUENO: O LIGEIRO (REGIONAL)"},
	"medio": {"dir": "assets/sprites/opponents/opp_reg_1/opp_reg_1_", "fw": 112, "fh": 104, "piv": Vector2i(56, 98), "ko": 4,
		"nome": "MÉDIO: REGIONAL 1"},
	"largo": {"dir": "assets/sprites/opponents/opp_tank/opp_tank_", "fw": 112, "fh": 104, "piv": Vector2i(56, 98), "ko": 4,
		"nome": "LARGO: O TANQUE"},
	"grande": {"dir": "assets/sprites/opponents/night_w4/night_w4_", "fw": 128, "fh": 136, "piv": Vector2i(64, 130), "ko": 4,
		"nome": "GRANDE: O VISITANTE (128x136)"},
}

const ARENAS := {
	"academia": {"bg": "assets/sprites/fight/arena_league_bg.png", "back": "assets/sprites/fight/arena_league_crowd_back.png",
		"front": "assets/sprites/fight/arena_league_crowd_front.png", "ropes": ""},
	"nacional": {"bg": "assets/sprites/fight/arena_nacional_bg.png", "back": "assets/sprites/fight/arena_nacional_crowd_back.png",
		"front": "assets/sprites/fight/arena_nacional_crowd_front.png", "ropes": "assets/sprites/fight/arena_nacional_ropes_side.png"},
	"brejo": {"bg": "assets/sprites/chave_mundial/brejo/arena_brejo_bg.png", "back": "assets/sprites/chave_mundial/brejo/arena_brejo_crowd_back.png",
		"front": "assets/sprites/chave_mundial/brejo/arena_brejo_crowd_front.png", "ropes": "assets/sprites/chave_mundial/brejo/arena_brejo_ropes_side.png"},
	"ringue": {"bg": "assets/sprites/ringue/arena_ringue_bg.png", "back": "assets/sprites/ringue/arena_ringue_crowd_back.png",
		"front": "assets/sprites/ringue/arena_ringue_crowd_front.png", "ropes": "assets/sprites/ringue/arena_ringue_ropes_side.png"},
}

var _cache := {}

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

func opp(o: Dictionary, acao: String, i: int) -> Image:
	return fr_of(o.dir + acao + ".png", o.fw, o.fh, i)

func vulto(acao: String, i: int) -> Image:
	var f := fr_of("assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_body.png" % acao, 112, 104, i)
	var h := fr_of("assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_head_short.png" % acao, 112, 104, i)
	f.blend_rect(h, Rect2i(0, 0, 112, 104), Vector2i.ZERO)
	return f

func jogador(acao: String, i: int) -> Image:
	return fr_of("assets/sprites/fight/fight_player_%s.png" % acao, 112, 104, i)

func lutador(quem: String, acao: String, i: int) -> Image:
	return vulto(acao, i) if quem == "vulto" else jogador(acao, i)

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
	var s := png(rel)
	if s == null or rel == "":
		return null
	return s.get_region(Rect2i(0, 0, 640, 360))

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

func vazio(im: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height() or im.get_pixel(x, y).a == 0.0

# ================================================================================================ o pano vestido
## Pano pendurado no corpo do quadro `fr` (pivô `piv`). `drop` 1 = caído até o chão; < 1 = ainda descendo (sino aberto).
## Devolve uma imagem do tamanho do quadro + PAD (esquerda, direita e cima) + 6 embaixo; o canto (0,0) fica em
## (quadro.x - PAD, quadro.y - PAD).
func drape(fr: Image, piv: Vector2i, drop := 1.0, ph := 0.0, emblema := true) -> Image:
	var W := fr.get_width() + PAD * 2
	var H := fr.get_height() + PAD + 6
	var yf := piv.y + PAD
	var top := PackedFloat32Array()
	top.resize(W)
	top.fill(1e9)
	for y in fr.get_height():
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.5 and y + PAD < top[x + PAD]:
				top[x + PAD] = y + PAD
	# dilata o perfil (o pano tem espessura e folga sobre o corpo)
	var t1 := PackedFloat32Array()
	t1.resize(W)
	for x in W:
		var m := 1e9
		for dx in range(-3, 4):
			if x + dx >= 0 and x + dx < W:
				m = minf(m, top[x + dx] + (1.0 if absi(dx) == 3 else 0.0))
		t1[x] = m - 2.0
	# tenda: o pano cai dos apoios em rampa. Caindo, a rampa é mais aberta (sino).
	var slope := lerpf(2.2, 6.0, clampf(drop, 0.0, 1.0))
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
	# arredonda os degraus (ombro, luva): média de 5 colunas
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
	# o apoio mais alto (cabeça) recebe o estêncil
	var head_s := 0
	for x in W:
		if t1[x] < t1[head_s]:
			head_s = x
	var im: Image = L.blank(W, H)
	var hem := PackedInt32Array()
	hem.resize(W)
	for x in W:
		var s := own[x]
		var h0: float
		if drop >= 1.0:
			h0 = yf + 1
		else:
			h0 = t2[x] + (yf + 1 - t2[x]) * drop + sin(x * 0.45 + ph) * 2.0
			h0 = maxf(h0, t2[x] + 8)
		# dobra na altura da barra: a crista desce 1 px (a barra ondula com as dobras)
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
			if y < 0 or y >= H:
				continue
			var e := y - t2[x]
			var d := y - ys
			var w := (x - s) * 64.0 / (d + 30.0) + ph
			var amp := clampf(d / 14.0, 0.0, 1.0)
			var v := -0.2
			v += amp * (0.65 + 0.25 * sin(x * 0.37 + 1.3)) * sin(w + 0.35 * sin(y * 0.11 + x * 0.05))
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
			# barra vermelha costurada (3 px)
			var k := hem[x] - y
			if k == 0:
				c = HEM[0]
			elif k == 1:
				c = HEM[1]
				if (x + int(ph * 3.0)) % 3 == 0:
					c = HEM[3] if drop >= 1.0 else HEM[2]
			elif k == 2:
				c = HEM[2] if sin(w) > -0.2 else HEM[1]
			elif k == 3:
				c = C_INK if sin(w) < 0.3 else C_BASE
			im.set_pixel(x, y, L.col(c))
	# borda de luz: em cima de tudo g1/g0; lado esquerdo g0 (luz da frente-esquerda)
	var rim := []
	for y in H:
		for x in W:
			var c0 := im.get_pixel(x, y)
			if c0.a == 0.0:
				continue
			var nm := cn(c0)
			if nm in HEM:
				continue
			if vazio(im, x, y - 1):
				rim.append([x, y, C_RIM if (x <= own[x] + 4 or y - t1[own[x]] < 6) else C_CREST])
			elif vazio(im, x - 1, y) and y < hem[x] - 3:
				rim.append([x, y, C_CREST])
			elif vazio(im, x, y - 2) and x < own[x]:
				rim.append([x, y, C_FOLD])
	for r in rim:
		im.set_pixel(r[0], r[1], L.col(r[2]))
	# estêncil do gato do bairro
	if emblema:
		var gx := head_s - 3
		var gy := int(t1[head_s]) + 11
		var cabe := true
		for j in GATO.size():
			for i in 7:
				if vazio(im, gx + i - 1, gy + j) or vazio(im, gx + i + 1, gy + j):
					cabe = false
		if cabe:
			for j in GATO.size():
				for i in 7:
					if GATO[j][i] == "X":
						im.set_pixel(gx + i, gy + j, L.col(C_STENCIL if (i + j) % 5 != 0 else C_RIM))
	contorno(im)
	return im

# ================================================================================================ o pano voando
## Pano aberto no ar: `a0..a1` é a ponta presa (mão), `b0..b1` a borda da frente; `bojo` arqueia o pano (px, + = para cima
## da linha mão->frente). `amassa` aumenta a onda (saindo). Desenha em `im` (coordenadas da tela).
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
			var borda := u > 1.0 - 3.0 / ln or v < 2.5 / wd or v > 1.0 - 2.5 / wd
			if borda and u > 0.12:
				c = HEM[2] if val > 0.1 else HEM[1]
				if (iu + iv) % 9 == 0:
					c = HEM[3]
			tmp.set_pixel(x, y, L.col(c))
			lado[Vector2i(x, y)] = true
	# fecha furinhos de 1 px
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
	# borda de luz em cima
	var rim := []
	for k in lado:
		if k.y > 0 and tmp.get_pixel(k.x, k.y - 1).a == 0.0 and not (cn(tmp.get_pixelv(k)) in HEM):
			rim.append(k)
	for k in rim:
		tmp.set_pixelv(k, L.col(C_RIM))
	contorno(tmp)
	blit(im, tmp, 0, 0)

## Rastro de vento (3 riscos curtos, g0/g1) atrás do pano voando.
func rastro(im: Image, de: Vector2, para: Vector2) -> void:
	var dv := (para - de).normalized()
	var nv := Vector2(dv.y, -dv.x)
	for i in 3:
		var o := de + nv * (i - 1) * 7.0 - dv * i * 3.0
		for t in 7 - i * 2:
			var p := o + dv * t
			L.P(im, int(p.x), int(p.y), "g1" if t > 2 else "g0")

## Pano amassado no chão (some depois; aqui, aos pés de quem jogou, no K.O.).
func pano_chao(im: Image, cx: int, fy: int) -> void:
	var tmp: Image = L.blank(im.get_width(), im.get_height())
	for x in range(-11, 12):
		var hh := int(round(5.0 * cos(x / 11.0 * PI * 0.5) + sin(x * 0.9) * 1.2))
		for y in range(fy - hh, fy + 1):
			var c := C_BASE
			if y == fy - hh:
				c = C_RIM if x < 0 else C_CREST
			elif sin(x * 1.3 + y * 0.6) > 0.5:
				c = C_FOLD
			if y >= fy - 1:
				c = HEM[1] if (x % 4 != 0) else HEM[2]
			L.P(tmp, cx + x, y, c)
	contorno(tmp)
	blit(im, tmp, 0, 0)

# ================================================================================================ HUD, ícones, letreiro
func icone16() -> Image:
	var rows := [
		"................",
		"......kkkk......",
		".....kRggdk.....",
		"....kRgdddkk....",
		"....kgdgfgdk....",
		"...kgdfddfddk...",
		"...kgdfddfddk...",
		"..kgddfddfdddk..",
		"..kgdfddddfddk..",
		"..kgdfddddfddk..",
		".kgdfdddddfdddk.",
		".kgdfddddfddddk.",
		".krrrrrrrrrrrrk.",
		".kRrRrRrRrRrRrk.",
		".kkkkkkkkkkkkkk.",
		"................",
	]
	return mapa(rows)

func icone9() -> Image:
	var rows := [
		"...kkk...",
		"..kRgdk..",
		"..kgfdk..",
		".kgdfddk.",
		".kgdfddk.",
		"kgdfdddk.",
		"krrrrrrk.",
		"kRrRrRrk.",
		"kkkkkkkk.",
	]
	return mapa(rows)

func mapa(rows: Array) -> Image:
	var leg := {"k": C_INK, "d": C_BASE, "f": C_FOLD, "g": C_CREST, "R": C_RIM, "s": C_STENCIL, "r": HEM[1], "y": HEM[2]}
	var im: Image = L.blank((rows[0] as String).length(), rows.size())
	for y in rows.size():
		for x in (rows[y] as String).length():
			var ch: String = rows[y][x]
			if leg.has(ch):
				im.set_pixel(x, y, L.col(leg[ch]))
	# a barra de baixo alterna r1/r2 (costura)
	return im

## Os 4 pontinhos do pano (5x5 cada, passo 7). `n` cheios; `pisca` = o 4º acendendo (branco).
func pontinhos(im: Image, x: int, y: int, n: int, pisca := false) -> void:
	for i in 4:
		var px := x + i * 7
		var cheio := i < n
		var dot := [".kkk.", "kxxxk", "kxxxk", "kxxxk", ".kkk."]
		for j in 5:
			for k in 5:
				var ch: String = dot[j][k]
				if ch == "k":
					L.P(im, px + k, y + j, "g0" if not cheio else "ink")
				elif ch == "x":
					var c := "ink"
					if cheio:
						c = "r2"
						if j == 1 and k == 1:
							c = "r3"
						elif j == 3:
							c = "r1"
						if pisca and n == 4:
							c = "white" if (j == 1 and k == 1) else ("r3" if j < 3 else "r2")
					L.P(im, px + k, y + j, c)

func letreiro(im: Image, s: String, cx: int, y: int) -> void:
	var w: int = L.text_w(s, 1)
	var x0 := cx - w / 2 - 5
	var bw := w + 10
	L.R(im, x0, y, bw, 13, "ink")
	L.R(im, x0 + 1, y + 1, bw - 2, 11, "d1")
	L.R(im, x0 + 1, y + 1, bw - 2, 1, "g0")
	L.R(im, x0 + 1, y + 10, bw - 2, 2, "r1")
	for i in range(x0 + 2, x0 + bw - 2, 3):
		L.P(im, i, y + 10, "r3")
	L.text(im, s, cx - w / 2, y + 2, "white")

func hud(im: Image, quem: String, o_nome: String, o_port: String, n: int, pisca := false) -> void:
	L.R(im, 0, 0, 640, 46, "ink")
	var pp := png("assets/sprites/ronda2a/vulto/portrait_vulto.png") if quem == "vulto" else png("assets/sprites/fight/portrait_player.png")
	L.panel(im, 5, 5, 36, 36, "d2", "g0", "ink")
	if pp != null:
		blit(im, pp.get_region(Rect2i(0, 0, mini(34, pp.get_width()), mini(34, pp.get_height()))), 6, 6)
	L.text(im, "O VULTO" if quem == "vulto" else "VOCÊ", 46, 6, "cream")
	L.panel(im, 46, 16, 236, 12, "d1", "d2", "ink")
	L.R(im, 48, 18, 150, 8, "gr2")
	L.R(im, 48, 18, 150, 2, "gr3")
	# a passiva O LENÇOL (2ª arte): ícone 9x9 + 4 pontinhos
	blit(im, icone9(), 46, 31)
	pontinhos(im, 58, 33, n, pisca)
	L.text(im, "PLANO B: O LENÇOL", 90, 33, "g3")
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

# ================================================================================================ cenas
func sombra(im: Image, x: int, rx: int) -> void:
	L.ellipse_dither(im, x, PL.y + 1, rx, 3, "ink", 0)
	L.ellipse(im, x, PL.y + 1, rx - 4, 2, "ink")

## Uma cena 640x360 no passo `passo` da sequência do pano.
## passos: "voa", "cai", "golpe", "mexe", "sai", "ko", "parado"
func cena(ar: String, o: Dictionary, quem: String, passo: String) -> Image:
	var a: Dictionary = ARENAS[ar]
	var im: Image = layer(a.bg)
	if im == null:
		im = L.blank(640, 360)
		L.R(im, 0, 0, 640, 360, "d1")
	var back := layer(a.back)
	if back != null:
		blit(im, back, 0, 0)
	var ox := OP.x - int(o.piv.x)
	var oy := OP.y - int(o.piv.y)
	var px := PL.x - 56
	var py := PL.y - 98
	# poses
	var lut_acao := "idle"
	var lut_i := 0
	var opp_acao := "idle"
	var opp_i := 0
	var cobre := false
	var drop := 1.0
	match passo:
		"voa":
			lut_acao = "heavy"; lut_i = 2
		"cai":
			lut_acao = "heavy"; lut_i = 3
			cobre = true; drop = 0.55
		"golpe":
			lut_acao = "jab"; lut_i = 1
			cobre = true
		"mexe":
			lut_acao = "heavy"; lut_i = 2
			opp_acao = "hit"; opp_i = 1
			cobre = true
		"sai":
			lut_acao = "idle"; lut_i = 0
			opp_acao = "hit"; opp_i = 2
		"ko":
			lut_acao = "idle"; lut_i = 1
			opp_acao = "ko"; opp_i = int(o.ko)
		"parado":
			cobre = true
	var ofr := opp(o, opp_acao, opp_i)
	sombra(im, OP.x - 4, 22 if not cobre else 26)
	sombra(im, PL.x - 2, 18)
	if passo == "ko":
		pano_chao(im, PL.x - 30, PL.y + 1)
	if cobre:
		if drop < 1.0:
			blit(im, ofr, ox, oy)
		var dp := drape(ofr, o.piv, drop, 0.7 if passo == "mexe" else 0.0)
		blit(im, dp, ox - PAD, oy - PAD)
	else:
		blit(im, ofr, ox, oy)
	if passo != "parado":
		blit(im, lutador(quem, lut_acao, lut_i), px, py)
	var oh := altura(ofr, int(o.piv.y))
	if passo == "voa":
		var hand := Vector2(PL.x + 36, PL.y - 62)
		var topo := OP.y - oh
		pano_voando(im, hand + Vector2(-2, -3), hand + Vector2(1, 3),
			Vector2(OP.x - 4, topo - 26), Vector2(OP.x + 34, topo - 4), 14.0, 0.4)
		rastro(im, hand + Vector2(-16, 6), hand + Vector2(-6, -2))
	elif passo == "sai":
		var hand2 := Vector2(PL.x + 12, PL.y - 61)
		var topo2 := OP.y - oh
		pano_voando(im, hand2 + Vector2(-1, -2), hand2 + Vector2(1, 2),
			Vector2(OP.x - 18, topo2 - 30), Vector2(OP.x + 6, topo2 - 16), -8.0, 1.9, 0.8)
		rastro(im, Vector2(OP.x + 14, topo2 - 4), Vector2(OP.x + 4, topo2 - 14))
	if passo == "golpe" or passo == "mexe":
		var hp := Vector2i(PL.x + (31 if passo == "golpe" else 36), PL.y - (61 if passo == "golpe" else 62))
		var fx := fr_of("assets/sprites/fight/fx_fight_hit.png", 32, 32, 1 if passo == "golpe" else 2)
		blit(im, fx, hp.x - 16, hp.y - 16)
	var ropes := layer(a.ropes)
	if ropes != null:
		blit(im, ropes, 0, 0)
	var front := layer(a.front)
	if front != null:
		blit(im, front, 0, 0)
	if passo == "golpe":
		letreiro(im, "DEBAIXO DO PANO!", OP.x - 2, OP.y - oh - 34)
	return im

func altura(fr: Image, pivy: int) -> int:
	for y in fr.get_height():
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.5:
				return pivy - y
	return 0

# ================================================================================================ prancha
func titulo(im: Image, s: String, x: int, y: int, k := 1, c := "y1") -> void:
	L.text(im, s, x, y, c, k)

func moldura(im: Image, src: Image, x: int, y: int) -> void:
	L.R(im, x - 1, y - 1, src.get_width() + 2, src.get_height() + 2, "g0")
	blit(im, src, x, y)

func prancha() -> Image:
	var W := 1320
	var H := 3600
	var im: Image = L.blank(W, H)
	L.R(im, 0, 0, W, H, "d1")
	var y := 8
	titulo(im, "10C2 - AMOSTRA DO PANO: A PASSIVA O LENÇOL (ARTE DO GATO PRETO)", 12, y, 2)
	y += 20
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_fase10c2.gd). PALETA DE 45, SEM ALFA PARCIAL, SEM MODULATE. LUTADORES, ARENAS E HUD SÃO AS PEÇAS DO JOGO; O PANO, OS PONTINHOS, OS ÍCONES E O LETREIRO SÃO NOVOS.", 12, y, "g3")
	y += 10
	L.text(im, "NADA GRAVADO EM assets/. O PANO É O MESMO DE DIA E DE NOITE (DECISÃO E2). O PANO COBRE O ADVERSÁRIO INTEIRO; O GOLPE FINAL O LENÇOL (10B) CONTINUA COBRINDO O VULTO.", 12, y, "g3")
	y += 18

	# ---------------------------------------------------------------- A: lado a lado com os panos que já existem
	titulo(im, "A - LADO A LADO: O PANO NOVO NÃO PARECE O LENÇOL DO MAGNO NEM A LONA DO VULTO", 12, y, 1, "y1")
	y += 12
	var mag := png("assets/sprites/chave_mundial/fx_world_sheet.png")
	var ax := 12
	if mag != null:
		var mc: Image = mag.get_region(Rect2i(0, 10, 260, 124))
		var bgm: Image = L.blank(260, 124)
		L.R(bgm, 0, 0, 260, 124, "b0")
		blit(bgm, mc, 0, 0)
		moldura(im, bgm, ax, y)
		L.text(im, "10A MAGNO (1X): CREME, FAIXAS, ESTRELAS ROXAS,", ax, y + 130, "cream")
		L.text(im, "BORDA EM ONDA. COBRE O RINGUE INTEIRO.", ax, y + 140, "cream")
	ax += 280
	var vl := png("assets/sprites/ronda2a/vulto/vulto_lencol.png")
	if vl != null:
		var bgv: Image = L.blank(112, 62)
		L.R(bgv, 0, 0, 112, 62, "b0")
		blit(bgv, vl.get_region(Rect2i(112, 42, 112, 62)), 0, 0)
		moldura(im, zoom(bgv, 2), ax, y)
		L.text(im, "10B GOLPE O LENÇOL (2X): LONA CINZA", ax, y + 130, "cream")
		L.text(im, "DA CAPA, REMENDO AZUL. COBRE O VULTO.", ax, y + 140, "cream")
	ax += 244
	# o pano novo: aberto no ar e vestido, 2x, no mesmo fundo
	var novo: Image = L.blank(250, 62)
	L.R(novo, 0, 0, 250, 62, "b0")
	pano_voando(novo, Vector2(8, 40), Vector2(10, 46), Vector2(70, 6), Vector2(104, 34), 10.0, 0.4)
	var om: Dictionary = OPPS.medio
	var dm := drape(opp(om, "idle", 0), om.piv)
	blit(novo, dm.get_region(Rect2i(PAD + 26, PAD + 36, 120, 62)), 120, 0)
	moldura(im, zoom(novo, 2), ax, y)
	L.text(im, "10C2 O PANO (2X): BREU d1/d2, BORDA DE LUZ g1, BARRA VERMELHA", ax, y + 130, "y1")
	L.text(im, "RETA E COSTURADA (A COR DA FAIXA DO VULTO), GATO A ESTÊNCIL.", ax, y + 140, "y1")
	L.text(im, "VESTE O CORPO DO ADVERSÁRIO: NÃO É LENÇOL DE MÁGICO NEM CAPA.", ax, y + 150, "y1")
	y += 170

	# ---------------------------------------------------------------- B: parado, 4 corpos
	titulo(im, "B - PARADO: O MESMO PANO EM 4 CORPOS (1X EMBAIXO, 3X EM CIMA). SEM PANO SOBRANDO NEM PÉ DE FORA; A SILHUETA DIZ QUEM ESTÁ POR BAIXO", 12, y, 1, "y1")
	y += 12
	var bx := 12
	var maxh := 0
	for key in ["pequeno", "medio", "largo", "grande"]:
		var o: Dictionary = OPPS[key]
		var fr := opp(o, "idle", 0)
		var dp := drape(fr, o.piv)
		var cw: int = dp.get_width()
		var chh: int = dp.get_height()
		var card: Image = L.blank(cw * 2 + 4, chh)
		L.R(card, 0, 0, card.get_width(), chh, "d2")
		blit(card, fr, PAD, PAD)
		blit(card, dp, cw + 4, 0)
		var ur: Rect2i = dp.get_used_rect().grow(4)
		var z: Image = L.blank(ur.size.x * 2 + 8, ur.size.y)
		L.R(z, 0, 0, z.get_width(), z.get_height(), "d2")
		blit(z, card.get_region(Rect2i(ur.position.x, ur.position.y, ur.size.x, ur.size.y)), 0, 0)
		blit(z, dp.get_region(ur), ur.size.x + 8, 0)
		var big := zoom(card, 3)
		var cut := Rect2i(0, 0, mini(big.get_width(), 316), big.get_height())
		if key == "grande":
			cut = Rect2i(0, 0, mini(big.get_width(), 316), big.get_height())
		# 3x: só o vestido (o original fica em 1x embaixo)
		var big2 := zoom(dp.get_region(dp.get_used_rect().grow(2)), 3)
		moldura(im, big2, bx, y)
		var by := y + big2.get_height() + 6
		moldura(im, z, bx, by)
		L.text(im, str(o.nome), bx, by + z.get_height() + 4, "cream")
		maxh = maxi(maxh, by + z.get_height() + 16 - y)
		bx += maxi(big2.get_width(), z.get_width()) + 24
	y += maxh + 4
	# os mesmos 4 em 1x sobre a arena mais escura e a mais clara
	titulo(im, "B2 - LEITURA EM 1X SOBRE FUNDO ESCURO (BREJO, NOITE) E CLARO (ACADEMIA, DIA): A BORDA g1 E A BARRA VERMELHA SEGURAM O CONTORNO NO ESCURO", 12, y, 1, "y1")
	y += 12
	var strip_x := 12
	for ar in ["brejo", "academia"]:
		var bgi := layer(ARENAS[ar].bg)
		var st: Image = bgi.get_region(Rect2i(162, 176, 316, 168))
		var cxs := {"pequeno": 44, "medio": 118, "largo": 196, "grande": 272}
		for key in ["pequeno", "medio", "largo", "grande"]:
			var sx: int = cxs[key] - int(OPPS[key].piv.x) - PAD
			var o2: Dictionary = OPPS[key]
			var dp2 := drape(opp(o2, "idle", 0), o2.piv)
			var oy2 := 160 - int(o2.piv.y)
			L.ellipse_dither(st, sx + int(o2.piv.x) + PAD - 4, 161, 24, 3, "ink", 0)
			blit(st, dp2, sx, oy2 - PAD)
		moldura(im, zoom(st, 2), strip_x, y)
		strip_x += st.get_width() * 2 + 16
	y += 168 * 2 + 10

	# ---------------------------------------------------------------- C: sequências
	var seqs := [
		["C1 - PEQUENO, DE DIA (ACADEMIA). QUEM JOGA É VOCÊ (A 2ª ARTE VALE DE DIA)", "academia", "pequeno", "player"],
		["C2 - MÉDIO, DE DIA (ARENA NACIONAL, RINGUE COM CORDAS NA FRENTE)", "nacional", "medio", "player"],
		["C3 - GRANDE, DE NOITE (BREJO): O VULTO JOGA O PANO NO VISITANTE", "brejo", "grande", "vulto"],
	]
	var passos := [["voa", "1 VOA (0,0 S)"], ["cai", "2 CAI (0,1 S)"], ["golpe", "3 COBRIU + LETREIRO (0,3 S)"],
		["mexe", "4 APANHA, MEXE POR BAIXO"], ["sai", "5 SAI (1,2 S)"], ["ko", "6 K.O. À VISTA (E3)"]]
	for sq in seqs:
		titulo(im, sq[0], 12, y, 1, "y1")
		y += 12
		var tx := 12
		for ps in passos:
			var sc := cena(sq[1], OPPS[sq[2]], sq[3], ps[0])
			var tile: Image = sc.get_region(TILE)
			moldura(im, tile, tx, y)
			L.text(im, ps[1], tx, y + TILE.size.y + 4, "cream")
			tx += TILE.size.x + 8
		y += TILE.size.y + 18

	# ---------------------------------------------------------------- D: tela inteira 2x
	titulo(im, "D - TELA DE LUTA INTEIRA (2X): O VULTO BATE DEBAIXO DO PANO NO VISITANTE. 4 PONTINHOS CHEIOS NO HUD, 1 AVISO SÓ", 12, y, 1, "y1")
	y += 12
	var hero := cena("brejo", OPPS.grande, "vulto", "golpe")
	hud(hero, "vulto", "O VISITANTE", "assets/sprites/opponents/portrait_night_w4.png", 4, true)
	moldura(im, zoom(hero, 2), 12, y)
	# ao lado: HUD em 4x e ícones
	var rx := 12 + 1280 + 16
	y += 1440 / 2 + 1  # (a tela 2x tem 720 de altura)
	y += 4
	L.text(im, "O PANO SAI DO HUD DA PASSIVA: 1 PONTINHO POR GOLPE QUE VOCÊ LEVA; NO 4º ELE PISCA E O PANO VOA.", 12, y, "g3")
	y += 16

	# ---------------------------------------------------------------- E: pontinhos e ícones
	titulo(im, "E - OS 4 PONTINHOS (4X) E OS ÍCONES 16X16 E 9X9 (4X)", 12, y, 1, "y1")
	y += 12
	var ex := 12
	for n in 5:
		var hb: Image = L.blank(40, 11)
		L.R(hb, 0, 0, 40, 11, "ink")
		blit(hb, icone9(), 1, 1)
		pontinhos(hb, 12, 3, n, n == 4)
		moldura(im, zoom(hb, 4), ex, y)
		L.text(im, "%d/4%s" % [n, " (PISCA)" if n == 4 else ""], ex, y + 48, "cream")
		ex += 176
	var i16 := icone16()
	var ib: Image = L.blank(18, 18)
	L.R(ib, 0, 0, 18, 18, "d2")
	blit(ib, i16, 1, 1)
	moldura(im, zoom(ib, 4), ex, y - 10)
	L.text(im, "16X16", ex, y + 66, "cream")
	ex += 90
	var i9b: Image = L.blank(11, 11)
	L.R(i9b, 0, 0, 11, 11, "d2")
	blit(i9b, icone9(), 1, 1)
	moldura(im, zoom(i9b, 4), ex, y)
	L.text(im, "9X9", ex, y + 48, "cream")
	ex += 64
	var i1: Image = L.blank(32, 18)
	L.R(i1, 0, 0, 32, 18, "d2")
	blit(i1, i16, 1, 1)
	blit(i1, icone9(), 20, 5)
	moldura(im, i1, ex, y + 4)
	L.text(im, "1X", ex, y + 26, "cream")
	y += 84

	# ---------------------------------------------------------------- notas
	var notas := [
		"ESCOLHAS: (1) COR: BREU (d1 BASE, d2 DOBRA, g0 CRISTA, ink FUNDO) PARA LER COMO 'TRUQUE DA NOITE', NUNCA CREME/BRANCO (MAGNO) NEM CINZA-LONA (CAPA DO GOLPE FINAL).",
		"(2) LEITURA NO ESCURO: CONTORNO ink POR FORA + BORDA DE LUZ g1 NO ALTO E g0 À ESQUERDA (A LUZ DE SEMPRE, DE CIMA/FRENTE-ESQUERDA) + BARRA VERMELHA DE 3 PX EMBAIXO. NO BREJO O PANO SE DESTACA PELA BORDA E PELA BARRA.",
		"(3) FORMA: O PANO É PENDURADO NO CORPO (CABEÇA, OMBRO E LUVA VIRAM APOIOS; DOBRAS NASCEM NELES E ABREM ATÉ A BARRA). TAMANHO QUALQUER, DO LIGEIRO AO VISITANTE 128X136, SEM AJUSTE À MÃO.",
		"(4) A BARRA É RETA E COSTURADA (PONTOS r3), NÃO EM ONDA COMO A DO MAGNO. O GATO A ESTÊNCIL (g2) É A MARCA DO CAPUZ; SÓ APARECE QUANDO CABE (NO PEQUENO PODE SUMIR).",
		"(5) MOVIMENTO: VOA EM ARCO DA MÃO DE TRÁS (QUADRO DE CONTATO DO GOLPE FORTE), CAI EM SINO E VESTE EM <= 0,3 S; A SILHUETA MUDA COM A POSE (GUARDA / APANHANDO); SAI VOLTANDO PARA QUEM JOGOU.",
		"(6) K.O. (E3): O PANO SAI PRIMEIRO E FICA AMASSADO NO CHÃO ATRÁS DE QUEM JOGOU; O CORPO CAI À VISTA. 1 AVISO SÓ (DEBAIXO DO PANO!), NO PADRÃO DE PLACA ESCURA COM A BARRA VERMELHA DO PANO.",
		"PEDE ARTISTA HUMANO NA VERSÃO FINAL: DOBRAS DESENHADAS À MÃO POR QUADRO (O CÓDIGO FAZ DOBRAS PLAUSÍVEIS, NÃO AUTORAIS), O PANO VOANDO COM 3-4 QUADROS DE ONDA, O AMASSADO DO CHÃO.",
	]
	for nt in notas:
		L.text(im, nt, 12, y, "g3")
		y += 10
	return im.get_region(Rect2i(0, 0, W, y + 8))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var dbg := ""
	if args.size() > 1:
		dbg = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	for key in OPPS:
		var o: Dictionary = OPPS[key]
		print(key, " altura ", altura(opp(o, "idle", 0), int(o.piv.y)))
	var im := prancha()
	# conferência de paleta: nenhuma cor fora das 45 (fora as peças do jogo, que já são da paleta)
	var fora := {}
	for yy in im.get_height():
		for xx in im.get_width():
			var c := im.get_pixel(xx, yy)
			if c.a < 1.0:
				fora["alfa"] = true
			elif cn(c) == "":
				fora[c.to_html(false)] = true
	if not fora.is_empty():
		print("aviso: ", fora.size(), " cores de mistura das pecas do jogo; encaixando na paleta")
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
	im.save_png(R + "docs/arte/mockups/fase10c2_pano_amostra.png")
	if dbg != "":
		DirAccess.make_dir_recursive_absolute(dbg)
		for key in OPPS:
			var o: Dictionary = OPPS[key]
			zoom(drape(opp(o, "idle", 0), o.piv), 4).save_png(dbg + "dp_%s.png" % key)
		zoom(cena("brejo", OPPS.grande, "vulto", "voa").get_region(TILE), 3).save_png(dbg + "voa3.png")
	print("ok ", im.get_size())
	quit()
