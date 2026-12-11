extends RefCounted
## Fase 10c (Artista de Personagens): BIBLIOTECA do CAPITÃO NAUFRÁGIO (night_w4), o chefe final da lenda do Gato Preto.
## Corpo portado da amostra aprovada pelo dono (tools/art/make_amostra_fase10c.gd -> docs/arte/mockups/fase10c_naufragio_amostra.png),
## com os retoques que a amostra pedia:
##   - ROSTO EM 1X: o olho pintado no tapa-olho ganhou pupila escura de 1 px com a íris azul ao lado e o contorno do couro
##     fechado (antes era um borrão branco em 1x); a boca na barba é uma linha vermelha-escura de 4 px com a sombra embaixo.
##   - PATAS DA ÂNCORA em ângulo fechado: a pata (unha) tem espessura mínima garantida no campo de distância (dilatada
##     0,45 px e com a ponta romba), então não some nem serrilha quando a âncora gira 50 a 140 graus.
##   - CINTURA DE TRÁS CARREGADA na guarda: o peso vai para a perna de trás (quadril 2 px para trás, joelho de trás mais
##     dobrado) e o casaco faz as dobras de compressão na cintura de trás (chave de pose "waist_load").
##   - GALOCHA pela distância até o pé (não pela altura do chão): funciona sentado e deitado.
##   - BARRA DO CASACO relativa à cintura (presa no chão só quando ele está de pé): funciona sentado e deitado.
##   - O POMBO em 3 desenhos (pousado, assustado, voando) e posição livre (a folha calcula o atraso quadro a quadro).
## Uso: make_sprites_fase10c.gd (as folhas, os retratos e a prancha). Desenho virado para a DIREITA (a folha espelha).
## Quadro de desenho 224x200, pivô (84,192) = entre os pés, na sola.
##
## Chaves de pose (espaço do corpo 1,0, multiplicado por KS aqui dentro), além das do rig (hip, top, head, hrot, sf, sb,
## hf, hb, toef, toeb, kf, kb, pf, pb, gkf, gkb, shoef, shoeb, face, tw, legs_swap):
##   coat_sw (balanço da aba, + = para trás), braid_sw (tranças, + = para a frente), hem_add, waist_load (0..1),
##   hat_off, hat_rot, hat ("head" | "none" | "fly": hat_pos/hat_rot absolutos), drag_rot,
##   pombo ("pousado" | "assustado" | "voando" | "chapeu" | "joelho" | ""), pombo_pos (absoluto, já escalado; voando),
##   anchor {pos, ang, layer back|front, hand hf|hb|none, end (ponta solta da corrente), sag, wrap, crava, alga},
##   fx_impact (1 = o impacto da âncora no asfalto no quadro), sweat (gotas de cansaço)

const FW := 224
const FH := 200
const PIV := Vector2(84, 192)
const KS := 1.11   # 10c: 1,15 na amostra; 1,11 para o corpo caber no quadro de chefe 128x136 (DN4) sem mudar as poses
const AS := 1.15
const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)
## ids da âncora, da corrente e do impacto (o que vai para a camada separada no modo "split")
const ANCHOR_IDS := [16, 17, 66, 67, 68]

var L
var P
var M
var R := ""
var _b := {}
var antes := false   # true = desenha como a amostra (sem os retoques), só para o antes/depois da prancha
var _b_antes := {}
var _b_cur := {}
var last := {}     # dados do último quadro: hf, hb (canvas), ombro do pombo, coroa da âncora, cabeça

func _init(l, p, root := "") -> void:
	L = l
	P = p
	R = root
	M = load(R + "tools/art/mundial_lib.gd").new(L, P, R)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func cn(c: Color) -> String:
	return M.cn(c)

const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["f0", "f1", "f2"]
const K_BAND := "f2"

const CASACO := ["ink", "b0", "b1", "b1", "b2"]
const CASACO_ESC := ["ink", "ink", "b0", "b0", "b1"]
const CAMISA := ["g2", "g3", "cream", "cream", "white"]
const CALCA := ["br0", "br1", "br1", "br2", "br3"]
const CALCA_ESC := ["ink", "br0", "br0", "br1", "br1"]
const CORDA := ["br0", "br1", "br2", "br3", "y0"]
const FERRO := ["st0", "st1", "st1", "st2", "st3"]

# ================================================================================================ cabeça (à mão)
## Perfil para a direita, 25x24, âncora (14,7) = o olho pintado. H/h cabelo de sal (atrás), S/s/l pele curtida,
## T tira do tapa-olho, P/p tapa-olho (couro preto e a borda gasta), W/O o OLHO PINTADO (branco e a pupila azul, torta de
## propósito), Y sobrancelha de espuma, N/n/V nariz de vento (vermelho de sol, sombra, brilho), A/a orelha, J anzol,
## D/d/c/k barba de sal (sombra, base, luz, fio claro), M a boca escondida na barba.
const HEAD_NAU := [
	".......HHHhhhhh..........",
	".....HHhhhhhhhhss........",
	"....HhhhhhhhhssssslL.....",
	"...HhhhhhhTTsssssslll....",
	"...HhhhhhTTssYYYYYYlll...",
	"..HhhhhHTssspPPPPpYYYYl..",
	"..HhhhHTssspPWWWWPpssll..",
	"..HhhHHAAsspPWOEWPpsslNN.",
	"..HhhHAaaAspPPWWPPpsslNNN",
	"..HhHHAaaAsspPPPPpssSlNVN",
	"...HHHAAAsssspppps.SSNNNn",
	"...HhHHAJsssssssssSSnNNnn",
	"...HHDdJdssssssSSddccnnn.",
	"....DdddDdssSSddcckkkkcc.",
	"....DddcddDDdcckkkcckkkcd",
	"....DdcccdcccckkcMMMMcckd",
	"....DddcckcckcccccmmmckD.",
	".....DdcckcckcckcccccdD..",
	".....DddckcckcckccccdD...",
	"......DdcckcckckcccdD....",
	"......DDdcckcckccddD.....",
	".......DDdcckcckcdD......",
	"........DDddcckddD.......",
	"..........DDDDDD.........",
]
const NAU_LEG := {"H": "g2", "h": "g3", "S": "sk0", "s": "sk1", "l": "sk2", "L": "y2", "T": "d1", "P": "ink", "p": "d2",
	"W": "white", "O": "b1", "Y": "cream", "N": "r3", "n": "r2", "V": "sk2", "A": "sk0", "a": "br1", "J": "st3",
	"D": "g1", "d": "g2", "c": "g3", "k": "cream", "M": "r0", "E": "ink", "m": "g1"}
const NAU_ANCHOR := Vector2i(14, 7)
## As 3 linhas da amostra antes do retoque do rosto (para o antes/depois).
const HEAD_NAU_ANTES_ROWS := {6: "..HhhhHTssspPWWWPPpssll..", 7: "..HhhHHAAsspPWWOPPpsslNN.", 16: "....DddcckcckcccccMMcckd."}
func head_antes() -> Array:
	var r: Array = HEAD_NAU.duplicate()
	for k in HEAD_NAU_ANTES_ROWS:
		r[k] = HEAD_NAU_ANTES_ROWS[k]
	return r
## Rostos: grito (a boca abre na barba) e cansado (a sobrancelha cai sobre o olho pintado, boca de fôlego).
const FACE_GRITO := {15: "....DdcccdcccckkMMMMMcckd", 16: "....DddcckcckcccMrrrMcckd.", 17: ".....DdcckcckcckcMMMcdD.."}
const FACE_CANSADO := {4: "...HhhhhhTTssssYYYYYYll..", 5: "..HhhhhHTssspPYYYYYYYYl..", 15: "....DdcccdcccckkccMMMcckd",
	16: "....DddcckcckccccMMMMckd."}

## Chapéu de três pontas (para a direita), 28x10, âncora (14,9): copa com o FURO (o fundo aparece), aba virada para cima
## na frente e atrás (a silhueta de um casco), galão dourado gasto na borda (G/g), copa iluminada de cima (k/l).
const HAT_NAU := [
	"...........kkkkkk...........",
	".........kKKKKKKkkl.........",
	"........kKKKKKKKKKll........",
	"Gg......KKKKK..KKKKl......gG",
	"gKg....kKKKKK..KKKKKl....gKg",
	".gKKg..KKKKKKKKKKKKKKl..gKKg",
	"..gKKKgKKKKKKKKKKKKKKKggKKKg",
	"...gKKKKKKKKKKKKKKKKKKKKKKg.",
	"....ggKKKKKKKKKKKKKKKKKKgg..",
	"......gggg.ggggggg.gggg.....",
]
const HAT_NAU_LEG := {"k": "d2", "K": "d1", "l": "g0", "G": "y1", "g": "y0"}
## Estrela-do-mar grudada na copa (5x5).
const ESTRELA_MAR := ["..o..", "ooOoo", ".oOo.", ".o.o.", "o...o"]
const ESTRELA_MAR_LEG := {"o": "br3", "O": "y1"}

## Galocha de pescador (cano alto, borracha verde), legenda do rig D/M/L/w/c.
const GALOCHA_FLAT := [
	"..DMMLw.........",
	"..DMMLw.........",
	"..DMMMLw........",
	".DMMMMMLw.......",
	".DMMMMMMLL......",
	"DMMMMMMMMMLLw...",
	"DMMMMMMMMMMMMLw.",
	"DMMMMMMMMMMMMMMD",
	"cccccccccccccccc",
]
const GALOCHA_BALL := [
	".DMLw...........",
	".DMMLw..........",
	"..DMMMLw........",
	"..DMMMMMLw......",
	"...DMMMMMMLLw...",
	"....DMMMMMMMMLw.",
	".....DMMMMMMMMMD",
	"......cccccccccc",
]
func galocha() -> Dictionary:
	return {"flat": {"rows": GALOCHA_FLAT, "toe": Vector2i(15, 7), "ankle": Vector2i(4, 0), "ang": 0.0},
		"ball": {"rows": GALOCHA_BALL, "toe": Vector2i(15, 6), "ankle": Vector2i(3, 0), "ang": 0.0},
		"up": {"rows": GALOCHA_FLAT, "toe": Vector2i(15, 7), "ankle": Vector2i(4, 0), "ang": -90.0},
		"kneel": {"rows": GALOCHA_FLAT, "toe": Vector2i(15, 7), "ankle": Vector2i(4, 0), "ang": 180.0}}

## Dragona de franja dourada (ombro da frente), 10x7, âncora (5,2).
const DRAGONA := [
	"..wYYYYy..",
	".wYYYYYYy.",
	"yYYyyyyYYy",
	"y.y.y.y.yy",
	"y.y.y.y.y.",
	".y.y.y.y..",
	"..y...y...",
]
const DRAGONA_LEG := {"w": "y2", "Y": "y1", "y": "y0"}

## Boia de pesca na ponta da trança, 5x6, âncora (2,0).
const BOIA := [".tt..", ".RRr.", "RwRRr", "RRRRr", "WWWWg", ".WWg.", "..g.."]
const BOIA_LEG := {"t": "br1", "R": "r2", "r": "r1", "w": "r3", "W": "white", "g": "g3"}

## O "PAPAGAIO": um pombo de praça pousado no ombro (para a direita), 10x9, âncora (4,8) = os pés. Cinza com o pescoço
## furta-cor (verde e roxo), as duas barras escuras na asa, olho laranja, bico claro, pé vermelho.
const POMBO := [
	"......hh..",
	".....hHeb.",
	".....nNh..",
	"..wwwnNn..",
	".wWWWWWWg.",
	"wWWddWWWg.",
	".WWWWWWgg.",
	"..gggg....",
	"...f.f....",
]
## Assustado (no golpe): as asas abertas para cima, o corpo sobe do ombro, as penas soltas.
const POMBO_VOA := [
	"ww......ww..",
	".ww....ww...",
	"..www.www...",
	"...wwWww.hh.",
	"...WWWWWhHeb",
	"..WWWdWWnN..",
	".gWWWWWWNn..",
	"gg.gWWWgg...",
	"....f..f....",
]
## Assustado (o susto antes de fugir): as asas meio abertas, o pescoço esticado, ainda no ombro.
const POMBO_SUSTO := [
	"..w....hh.",
	".ww...hHeb",
	".wWw..nNh.",
	"..wWWnNn..",
	".wWWWWWWg.",
	"wWWddWWWg.",
	".WWWWWWgg.",
	"..gggg....",
	"...f.f....",
]
const POMBO_LEG := {"h": "g2", "H": "g3", "e": "y0", "b": "cream", "n": "gr1", "N": "gr2", "w": "g1", "W": "g2", "d": "d2",
	"g": "g1", "f": "r2"}


# ================================================================================================ utilidades (da 10b)
func flipped(im: Image) -> Image:
	var o: Image = im.duplicate()
	o.flip_x()
	return o

func fx(img: Image, x: int, y: int, c, a := 1.0) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var col: Color = L.col(c)
	if a >= 0.999:
		img.set_pixel(x, y, col)
	else:
		var b := img.get_pixel(x, y)
		if b.a == 0.0:
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
		else:
			img.set_pixel(x, y, Color(lerpf(b.r, col.r, a), lerpf(b.g, col.g, a), lerpf(b.b, col.b, a), maxf(b.a, a)))

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

func painel(w: int, h: int, c := "b0") -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col(c))
	return im

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.3:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func altura(fr: Image, pivy: int) -> int:
	for y in fr.get_height():
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.5:
				return pivy - y + 1
	return 0

func zoom(im: Image, k: int, bgc := "b0") -> Image:
	var bb := bbox(im).grow(3)
	var zz := painel(bb.size.x, bb.size.y, bgc)
	zz.blend_rect(im, bb, Vector2i.ZERO)
	return P.scaled(zz, k)

func recorte(ids_skip := []) -> void:
	var lista := []
	var mapa := {"ink": "st0", "d1": "st1", "d2": "st1", "r0": "r1", "br0": "br1", "b0": "b1"}
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			if id == 0 or id in ids_skip:
				continue
			var nm: String = M.cname(x, y)
			if not mapa.has(nm):
				continue
			if M.idat(x + 1, y) == 0 or M.idat(x, y - 1) == 0 or M.idat(x + 1, y - 1) == 0:
				lista.append([x, y, id, mapa[nm]])
	for e in lista:
		P.put(e[0], e[1], e[3], e[2])

## Polígono preenchido: fn(pt, x, y) -> cor ou null. atras = só no vazio; keep = ids que nunca são cobertos.
func poly(pl: PackedVector2Array, id: int, fn: Callable, atras := true, keep := []) -> void:
	var bb := Rect2(pl[0], Vector2.ZERO)
	for q in pl:
		bb = bb.expand(q)
	for y in range(int(bb.position.y) - 1, int(bb.end.y) + 2):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			var pt := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, pl):
				continue
			var cur: int = M.idat(x, y)
			if atras and cur != 0 and cur != id:
				continue
			if cur in keep:
				continue
			var c = fn.call(pt, x, y)
			if c != null:
				P.put(x, y, c, id)

# ================================================================================================ âncora (campo de distância)
func _sd_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	return (p - Geometry2D.get_closest_point_to_segment(p, a, b)).length()

func _sd_poly(p: Vector2, pl: PackedVector2Array) -> float:
	var d := 999.0
	for i in pl.size():
		d = minf(d, _sd_seg(p, pl[i], pl[(i + 1) % pl.size()]))
	return -d if Geometry2D.is_point_in_polygon(p, pl) else d

const AN_C := Vector2(0, 19)
const AN_R := 14.0
func _arm_pt(a_deg: float, r: float) -> Vector2:
	var a := deg_to_rad(a_deg)
	return AN_C + Vector2(cos(a), sin(a)) * r

## Distância assinada da âncora no espaço dela (argola em 0,0; a haste desce em +y; coroa em 0,34).
func sd_ancora(q: Vector2) -> float:
	var d := absf(q.length() - 3.0) - 1.15                                 # argola
	d = minf(d, _sd_seg(q, V(0, 3), V(0, 32)) - lerpf(2.0, 2.7, clampf(q.y / 32.0, 0.0, 1.0)))   # haste
	d = minf(d, _sd_seg(q, V(-12, 7.5), V(12, 7.5)) - 1.5)                  # cepo
	d = minf(d, (q - V(-12.5, 7.5)).length() - 2.2)
	d = minf(d, (q - V(12.5, 7.5)).length() - 2.2)
	# braços: arco de baixo, de 18 a 162 graus, mais grosso no meio
	var w := q - AN_C
	var ang := rad_to_deg(atan2(w.y, w.x))
	if ang >= 18.0 and ang <= 162.0:
		var th := lerpf(1.7, 2.6, sin(deg_to_rad(ang)))
		d = minf(d, absf(w.length() - AN_R) - th)
	for sg in [1.0, -1.0]:
		var a0 := 18.0 if sg > 0.0 else 162.0
		var dd := 1.0 if sg > 0.0 else -1.0
		# pata (unha) em forma de pá, apontando para cima e para fora
		var b0 := _arm_pt(a0 + 22.0 * dd, AN_R - 3.6)
		var b1 := _arm_pt(a0 + 22.0 * dd, AN_R + 3.8)
		var tip := _arm_pt(a0 - 14.0 * dd, AN_R + 1.2)
		d = minf(d, _sd_poly(q, PackedVector2Array([b0, b1, tip])) - (0.0 if antes else 0.45))   # retoque: espessura mínima da pata
	d = minf(d, _sd_poly(q, PackedVector2Array([V(-3, 31), V(3, 31), V(0, 36.5)])))   # coroa
	return d

## Desenha a âncora: argola em pos (canvas), girada ang graus (0 = de pé, argola em cima). Ferro com volume pela luz
## única, ferrugem por manchas presas no corpo dela, cracas e alga (a alga cai para baixo de verdade).
func ancora(pos: Vector2, ang: float, id: int, alga := 1.0, chao := 9999) -> void:
	var rr := 52
	var cs := []
	for y in range(int(pos.y) - rr, mini(int(pos.y) + rr + 1, chao + 1)):
		for x in range(int(pos.x) - rr, int(pos.x) + rr + 1):
			var pf := Vector2(x + 0.5, y + 0.5) - pos
			var q: Vector2 = P.rotv(pf, -ang) / AS
			var d := sd_ancora(q)
			if d > 0.0:
				continue
			var gx := sd_ancora(q + V(0.5, 0)) - sd_ancora(q - V(0.5, 0))
			var gy := sd_ancora(q + V(0, 0.5)) - sd_ancora(q - V(0, 0.5))
			var g: Vector2 = P.rotv(V(gx, gy), ang)
			var lam := 0.0
			if g.length() > 0.001:
				lam = g.normalized().dot(LV)
			var e := clampf(1.0 + d / 2.4, 0.0, 1.0)
			var v: float = 0.5 + 0.55 * lam * e + (M.bayer(x, y) - 0.5) * 0.12
			var c: String = FERRO[clampi(int(v * 5.0), 0, 4)]
			# ferrugem: manchas presas no corpo da âncora (giram com ela), mais embaixo
			var n := hashf(int(floor(q.x / 2.0)), int(floor(q.y / 2.0)), 7)
			var n2 := hashf(int(floor(q.x)), int(floor(q.y)), 9)
			var bias := clampf((q.y - 8.0) / 30.0, 0.0, 1.0)
			if n < 0.18 + 0.32 * bias and n2 < 0.8:
				c = "br2" if v > 0.62 else ("br1" if v > 0.3 else "br0")
			if v > 0.92 and d > -1.2:
				c = "white" if hashf(x, y, 3) < 0.4 else "st3"
			cs.append([x, y, c])
	for e2 in cs:
		P.put(e2[0], e2[1], e2[2], id)
	# cracas: grupinhos claros presos nos braços e na coroa
	for cr in [V(-9, 30.5), V(-6.5, 32.5), V(7, 31.8), V(10.5, 29), V(-12.5, 25.5), V(2, 34), V(1.5, 22), V(-1.5, 15)]:
		var c0: Vector2 = pos + P.rotv(cr * AS, ang)
		if c0.y > chao - 1:
			continue
		P.put(int(c0.x), int(c0.y), "cream", id)
		P.put(int(c0.x) + 1, int(c0.y), "g3", id)
		P.put(int(c0.x), int(c0.y) - 1, "white", id)
	# alga: fios pendurados (gravidade da tela), balançando
	if alga > 0.0:
		var k := 0
		for al in [V(-13.5, 21), V(13.5, 21), V(0, 35.5), V(-5, 33), V(12.5, 7.5)]:
			var a0: Vector2 = pos + P.rotv(al * AS, ang)
			if a0.y > chao - 2:
				k += 1
				continue
			var ln := int((6.0 + 4.0 * hashf(k, 1, 4)) * alga)
			for j in mini(ln, chao - int(a0.y)):
				var xx: float = a0.x + sin(float(j) * 0.8 + float(k)) * 1.1
				var c2 := "gr1" if j < ln - 2 else "gr0"
				if j % 3 == 0:
					c2 = "gr2"
				P.put(int(xx), int(a0.y) + j, c2, id)
			k += 1

## Corrente de a (mão) até b (argola) com flecha `sag` px para baixo. Elos alternados: de frente (anel com o furo) e de
## lado (barrinha). O contorno do quadro fecha o furo de cada elo.
func corrente(a: Vector2, b: Vector2, sag: float, id: int) -> void:
	var mid := (a + b) * 0.5 + V(0, sag)
	var pts := []
	var n := 80
	for i in n + 1:
		var t := float(i) / float(n)
		pts.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
	var acc := 0.0
	var k := 0
	var last: Vector2 = pts[0]
	for i in range(1, pts.size()):
		var p: Vector2 = pts[i]
		acc += (p - last).length()
		last = p
		if acc < 2.7:
			continue
		acc = 0.0
		var dv := ((pts[mini(i + 1, n)] as Vector2) - (pts[maxi(i - 1, 0)] as Vector2)).normalized()
		var nv := Vector2(-dv.y, dv.x)
		if k % 2 == 0:
			# elo de frente: anel 5x3 ao longo da corrente
			for yy in range(-4, 5):
				for xx in range(-4, 5):
					var q := V(xx, yy)
					var u := q.dot(dv) / 2.4
					var w := q.dot(nv) / 1.55
					var r := Vector2(u, w).length()
					if r <= 1.0 and r > 0.42:
						var lit := q.dot(LV) > 0.0
						P.put(int(round(p.x + xx)), int(round(p.y + yy)), "st3" if lit else "st1", id)
		else:
			for s in range(-2, 3):
				var q2 := p + dv * float(s)
				P.put(int(round(q2.x)), int(round(q2.y)), "st2", id)
		k += 1

# ================================================================================================ NAUFRÁGIO: corpo
func build_naufragio(head: Array) -> Dictionary:
	var s := 1.45 * KS
	var sl := [[-0.2, -7.0, 6.0], [-0.1, -8.0, 8.0], [0.08, -8.0, 9.5], [0.3, -7.6, 10.5], [0.5, -8.6, 9.8],
		[0.7, -10.6, 8.4], [0.85, -11.2, 7.6], [0.97, -9.2, 6.0], [1.07, -6.0, 3.8]]
	var o := {"lu": 12.0 * s, "lf": 12.5 * s, "lt": 14.8 * s, "ls": 15.6 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["g2", "g3"], "brow": "cream",
		"head_side": head, "head_anchor_side": NAU_ANCHOR,
		"faces_side": {"normal": {}, "grito": FACE_GRITO, "cansado": FACE_CANSADO}, "head_legend_extra": NAU_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_long": true, "sleeve_add": 1.2, "sleeve_add_fore": 1.0,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 0.5,
		"shoes": ["gr0", "gr1", "gr2", "gr3", "d1"], "socks": "", "shoe_maps": galocha(),
		"glove": "plain", "glove_ramp": ["br1", "br2", "br3"],
		"sl_side": sl, "shoulder": 1.25 * KS, "hip_w": 1.08 * KS, "belly": 1.6 * KS,
		"arm_r": [4.4 * KS, 3.4 * KS, 3.4 * KS, 2.6 * KS], "leg_r": [6.4 * KS, 4.4 * KS, 3.8 * KS, 2.8 * KS]}
	return P.build(o)

## Frente do tronco em t (px a partir do eixo), pelas fatias do personagem.
func frente(t: float) -> float:
	return P._interp_slices(_b.sl_side_eff, t).y

func costas(t: float) -> float:
	return P._interp_slices(_b.sl_side_eff, t).x

## Aba de trás do casaco: sai da cintura e cai até o joelho pela gravidade (não pelo eixo do tronco), abre para trás com
## o balanço (sw). Remendo de lona, barra rasgada com os fiapos, a fenda das costas.
func aba_tras(ctx: Dictionary, sw: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := ((ctx.top as Vector2) - (ctx.hip as Vector2)).length()
	var wb := hip + dn * ln * 0.14 + fr * (costas(0.14) + 0.5)
	var wf := hip + dn * ln * 0.14 + fr * 3.0
	var hem := minf(wb.y + 36.0, PIV.y - 19.0) + float(ctx.get("hem_add", 0.0))
	hem = minf(hem, PIV.y - 4.0)
	if hem < wb.y + 8.0:
		hem = minf(wb.y + 14.0, PIV.y - 1.0)
	var pl := PackedVector2Array([wf, wb, wb + V(-3.5 - sw * 0.4, 9), V(wb.x - 9.0 - sw * 1.3, hem + 1.0), V(wb.x - 2.0 - sw * 0.6, hem + 3.0),
		V(wb.x + 3.0 - sw * 0.3, hem - 1.0), V(hip.x + 3.0, hem + 2.0), V(hip.x + 6.0, hip.y + 6.0)])
	var vx := wb.x + 2.0 - sw * 0.4
	poly(pl, 18, func(pt: Vector2, x: int, y: int):
		var u := clampf((pt.y - wb.y) / maxf(hem - wb.y, 1.0), 0.0, 1.0)
		# barra rasgada: alguns pixels somem no fim
		if pt.y > hem - 1.0 and hashf(x, 0, 21) < 0.35:
			return null
		var fold := sin((pt.x - wb.x) * 0.75 + u * 1.5)
		var c := "b1"
		if fold > 0.55:
			c = "b2" if u < 0.7 else "b1"
		elif fold < -0.5:
			c = "b0"
		if absf(pt.x - vx) < 0.6 and u > 0.45:
			c = "ink"                                           # fenda das costas
		if pt.y > hem - 2.5:
			c = "y0" if hashf(x, 1, 22) < 0.6 else "br2"        # galão gasto da barra
		# remendo de lona com pesponto
		var rp := pt - (wb + V(1.5, 6.0))
		if absf(rp.x) < 3.2 and absf(rp.y) < 2.7:
			c = "br2" if rp.y < 0.0 else "br1"
			if (absf(rp.x) > 2.4 or absf(rp.y) > 1.9) and (x + y) % 2 == 0:
				c = "cream"
		return c, false, [P.FAR_UP, P.FAR_FORE, P.FAR_GLOVE, P.FAR_GLOVE_FRONT, 16])
	# fiapos pendurados da barra rasgada
	for fx0 in [wb.x - 4.0 - sw, wb.x + 2.0, hip.x + 1.0]:
		var yy := mini(int(hem + 2.0), int(PIV.y) - 3)
		for j in 3:
			if M.idat(int(fx0), yy + j - 1) != 0 or j == 0:
				P.put(int(fx0) + (j % 2), yy + j, "b0", 18)

## Aba da frente (lado de perto): cobre o quadril e a metade de trás da coxa; o casaco aberto mostra a coxa na frente.
func aba_frente(ctx: Dictionary, sw: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := ((ctx.top as Vector2) - (ctx.hip as Vector2)).length()
	var hem := minf(hip.y + 17.0 + float(ctx.get("hem_add", 0.0)), PIV.y - 4.0)
	var a := hip + dn * ln * 0.16 + fr * 3.0
	var b := hip + dn * ln * 0.16 + fr * -8.0
	var pl := PackedVector2Array([a, b, V(b.x - 1.0 - sw * 0.6, hem + 2.0), V(b.x + 4.0 - sw * 0.4, hem + 3.0), V(hip.x + 1.0 - sw * 0.3, hem), V(a.x - 0.5 - sw * 0.2, hip.y + 6.0)])
	var edge_a := a
	var edge_b := V(hip.x + 1.0 - sw * 0.3, hem)
	poly(pl, 53, func(pt: Vector2, x: int, y: int):
		var u := clampf((pt.y - a.y) / maxf(hem - a.y, 1.0), 0.0, 1.0)
		if pt.y > hem - 0.5 and hashf(x, 0, 23) < 0.3:
			return null
		var de := _sd_seg(pt, edge_a, edge_b)
		if de < 1.0:
			return "y1" if pt.y < hip.y + 4.0 else "y0"          # galão da borda aberta
		var fold := sin((pt.x - b.x) * 0.9 + u * 1.2)
		var c := "b1"
		if fold > 0.5 and u < 0.85:
			c = "b2"
		elif fold < -0.45:
			c = "b0"
		if pt.y > hem - 2.0:
			c = "y0" if hashf(x, 2, 24) < 0.55 else "br2"
		# bolso com aba
		var bp := pt - (hip + V(-2.5, 7.0))
		if absf(bp.x) < 3.0 and absf(bp.y) < 0.6:
			return "b0"
		if absf(bp.x) < 3.0 and bp.y > -1.6 and bp.y < -0.6:
			return "b2"
		return c, false)

## Tranças da barba: duas tranças de fio de sal que pendem do queixo com o balanço, amarradas com boia de pesca.
func trancas(ctx: Dictionary, sw: float, ln := 12) -> void:
	var hd: Vector2 = ctx.hd
	var hr: float = ctx.hrot
	for k in 2:
		var st: Vector2 = hd + P.rotv(V(-3.0 + 4.0 * k, 16.0), hr)
		var ll := ln - 2 * k
		var end := st
		for j in ll:
			var t := float(j) / float(ll)
			var cx := st.x + sw * t * t + sin(t * 3.0 + k) * 0.6
			var cy := st.y + j
			# no chão: a trança deita no convés (vai para o lado do corpo) em vez de atravessar o chão
			var lim := PIV.y - 8.0
			if cy > lim:
				var dirx := 1.0 if float(ctx.get("hip", hd).x) >= hd.x else -1.0
				cx += (cy - lim) * dirx
				cy = lim
			for i in [-1, 0, 1]:
				var cc: String = ["g2", "g3", "cream"][posmod(i + j + k, 3)]
				if i == -1 and posmod(j, 3) == 0:
					cc = "g1"
				P.put(int(round(cx)) + i, int(cy), cc, 43 + k)
			end = V(cx, cy)
		P.pmap(43 + k, BOIA, BOIA_LEG, end + V(0, 1), Vector2i(2, 0))

## Chapéu com a estrela-do-mar. modo "head" (na cabeça, com off/rot), "fly" (solto no ar: pos absoluta no canvas, rot
## absoluta), "none" (sem chapéu).
func chapeu(ctx: Dictionary, off: Vector2, rot: float, modo := "head", pos_abs := Vector2.ZERO) -> void:
	if modo == "none":
		return
	var hd: Vector2 = ctx.hd
	var hr: float = float(ctx.hrot) + rot
	var hp: Vector2 = hd + P.rotv(V(-1.0, -6.0), float(ctx.hrot)) + off
	if modo == "fly":
		hp = pos_abs
		hr = rot
	P.pmap(41, HAT_NAU, HAT_NAU_LEG, hp, Vector2i(14, 9), hr)
	P.pmap(42, ESTRELA_MAR, ESTRELA_MAR_LEG, hp + P.rotv(V(-6, -5), hr), Vector2i(2, 2), hr + 15.0)
	last["chapeu_topo"] = hp + P.rotv(V(1, -9), hr)

## Onde o pombo pousa no ombro (o ombro de trás, em cima da corcunda).
func ombro_pombo(ctx: Dictionary) -> Vector2:
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	return top + dn * 0.5 + fr * -8.0

## O pombo: "pousado" / "assustado" no ombro, "chapeu" em cima do chapéu, "joelho" (pos dada), "voando" na posição dada
## (a folha calcula o atraso). Os de pé vão no gancho do tronco; o voando vai por cima de tudo (pombo_voando).
func pombo(ctx: Dictionary, modo: String, pos_abs: Vector2) -> void:
	var pe := ombro_pombo(ctx)
	last["ombro"] = pe
	match modo:
		"pousado":
			P.pmap(47, POMBO, POMBO_LEG, pe, Vector2i(4, 8))
		"assustado":
			P.pmap(47, POMBO_SUSTO, POMBO_LEG, pe + V(0, -1), Vector2i(4, 8))
		"chapeu":
			P.pmap(47, POMBO, POMBO_LEG, (last.get("chapeu_topo", pe) as Vector2) + V(-1, 1), Vector2i(4, 8))
		"joelho":
			P.pmap(47, POMBO, POMBO_LEG, pos_abs, Vector2i(4, 8))

func pombo_voando(pos_abs: Vector2, fase: int) -> void:
	var pe := pos_abs
	if fase % 2 == 0:
		P.pmap(47, POMBO_VOA, POMBO_LEG, pe, Vector2i(5, 8))
	else:
		P.pmap(47, POMBO_SUSTO, POMBO_LEG, pe + V(0, -1), Vector2i(4, 8))
	# penas soltas atrás do voo
	for k in 2:
		var pn := V(-8 - 5 * k, 3 + 4 * k + (fase % 3))
		P.put(int(pe.x + pn.x), int(pe.y + pn.y), "g3", 47)
		P.put(int(pe.x + pn.x) + 1, int(pe.y + pn.y) + 1, "g2", 47)

## Impacto da âncora no asfalto (id 68, vai na camada da âncora): rachaduras, lascas, o leque de água baixo e as gotas.
func impacto(p0: Vector2, k: int) -> void:
	var chao := int(PIV.y)
	for r in 5:
		var a := PI + float(r + 1) / 6.0 * PI
		var ln := 6.0 + 7.0 * hashf(r, 1, 18) + 3.0 * k
		for j in int(ln):
			var q := p0 + Vector2(cos(a) * j, 0.0)
			if hashf(int(q.x), r, 5) < 0.8:
				P.put(int(q.x), chao - (1 if j < 3 else 0), "ink", 68)
	var n := 26 if k == 0 else 34
	for i in n:
		var sd := -1.0 if i % 2 == 0 else 1.0
		var ang := deg_to_rad(lerpf(25.0, 80.0, hashf(i, 3, 19)))
		var rr := (6.0 + hashf(i, 4, 19) * 22.0) * (1.0 if k == 0 else 1.2)
		var q2 := p0 + Vector2(cos(ang) * rr * sd * 1.15, -sin(ang) * rr - (0.0 if k == 0 else 4.0))
		if q2.y > chao - 1:
			continue
		P.put(int(q2.x), int(q2.y), "white" if hashf(i, 5, 19) < 0.5 else "b3", 68)
		if hashf(i, 6, 19) < 0.45:
			P.put(int(q2.x), int(q2.y) + 1, "b2", 68)
	for i in 5:
		var q3 := p0 + V((hashf(i, 6, 20) - 0.5) * 30.0, -4.0 - hashf(i, 7, 20) * (10.0 + 6.0 * k))
		P.put(int(q3.x), int(q3.y), "d2", 68)
		P.put(int(q3.x) + 1, int(q3.y), "g0", 68)

func naufragio_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("coat_sw", 0.0))
	var bsw := float(p.get("braid_sw", 0.0))
	var an: Dictionary = p.get("anchor", {})
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	var hat_rot: float = p.get("hat_rot", 0.0)
	var desenha_ancora := func(O: Vector2, ctx: Dictionary, id: int) -> void:
		if an.is_empty():
			return
		var pos: Vector2 = O + (an.pos as Vector2)
		var ang: float = an.ang
		ancora(pos, ang, id, float(an.get("alga", 1.0)), int(O.y) + int(an.get("crava", 0)))
		last["coroa"] = pos + P.rotv(V(0, 36) * AS, ang) - O
		var hn := str(an.get("hand", "hb"))
		var ring: Vector2 = pos + P.rotv(V(0, -2.5) * AS, ang)
		var hand: Vector2
		if hn == "none":
			hand = O + (an.get("end", Vector2(0, -2)) as Vector2)
		else:
			hand = ctx.get(hn, ctx.hb)
			hand += an.get("hoff", Vector2.ZERO) as Vector2
		last["olhal"] = ring - O
		last["anchor_z"] = str(an.get("layer", "back"))
		var sag := float(an.get("sag", -999.0))
		if sag < -900.0:
			# flecha automática: corrente de comprimento fixo, quanto mais perto, mais pendurada
			var lc := float(an.get("len", 44.0)) * KS
			var d: float = (hand - ring).length()
			sag = clampf(0.5 * sqrt(maxf(lc * lc - d * d, 0.0)), 1.0, 22.0)
		else:
			sag *= KS
		if hn == "none":
			# corrente solta no chão: deitada, com uma dobra
			sag = minf(sag, maxf(O.y - maxf(hand.y, ring.y) - 1.0, 0.0))
		corrente(hand, ring, sag, id + 1)
		# a corrente dá uma volta no antebraço
		if an.get("wrap", false) and hn != "none":
			var el: Vector2 = ctx.elb if hn == "hb" else ctx.get("elf", ctx.elb)
			for t in [0.55, 0.7]:
				var q := el.lerp(hand, t)
				var dv := (hand - el).normalized()
				var nv := Vector2(-dv.y, dv.x)
				for s in range(-4, 5):
					var c := q + nv * float(s) * 0.9 + dv * float(s) * 0.25
					P.put(int(round(c.x)), int(round(c.y)), "st3" if s < 0 else "st1", id + 1)
		if int(p.get("fx_impact", -1)) >= 0:
			impacto(pos + P.rotv(V(0, 36) * AS, ang), int(p.fx_impact))
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		ctx["hem_add"] = p.get("hem_add", 0.0)
		if str(an.get("layer", "back")) == "back":
			desenha_ancora.call(O, ctx, 16)
		aba_tras(ctx, sw)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		chapeu(ctx, hat_off, hat_rot, str(p.get("hat", "head")), O + (p.get("hat_pos", Vector2.ZERO) as Vector2))
		trancas(ctx, bsw, int(p.get("braid_len", 12)))
		pombo(ctx, str(p.get("pombo", "pousado")), O + (p.get("pombo_pos", Vector2.ZERO) as Vector2))
		last["hd"] = (ctx.hd as Vector2) - O
	p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		ctx["hem_add"] = p.get("hem_add", 0.0)
		aba_frente(ctx, sw)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		var top: Vector2 = ctx.top
		var hip: Vector2 = ctx.hip
		var ln := (top - hip).length()
		# casaco: volume no tronco e nas mangas (perto mais claro, longe mais escuro)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE], K_TOP, CASACO, 5.0, 0.0, 0.6)
		M.volume([P.FAR_UP, P.FAR_FORE], K_TOP + ["ink"], CASACO_ESC, 4.0, 0.0, 0.5)
		# calça de lona
		M.volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_SHORTS, CALCA, 4.0, 0.0, 0.55)
		M.volume([P.FAR_THIGH, P.FAR_SHIN], K_SHORTS + ["ink"], CALCA_ESC, 3.5, 0.0, 0.5)
		# camisa aberta, galão, botões, lenço, cinto com o timão
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var tc: Vector2 = M.tcoord(x, y, ctx)
			var t := tc.x
			var nm: String = M.cname(x, y)
			if t < -0.05:
				return null
			var ef := frente(t) - tc.y
			if t > 0.025 and t < 0.13:
				if ef < 4.0 and t > 0.04 and t < 0.12:
					var bq := Vector2(ef - 2.0, (t - 0.08) * ln)
					if bq.length() < 0.8:
						return "d1"
					if absf(bq.x) < 0.6 or absf(bq.y) < 0.6:
						return "y0"
					return "y1"                                       # fivela de timão
				return "br1" if (t > 0.115 or nm in ["b2", "b1"]) else "br0"
			if t > 0.9 and ef < 6.5:
				if ef < 3.0 and t < 1.0:
					return "r1" if (x + y) % 3 == 0 else "r2"          # nó do lenço
				return "r1" if ef < 5.0 else "r0"
			var op := lerpf(5.5, 2.2, clampf((t - 0.15) / 0.75, 0.0, 1.0))
			if t > 0.13 and t < 0.92:
				var k := CASACO.find(nm)
				if ef < op:
					var cc: String = CAMISA[clampi(k + 1, 0, 4)]
					if t > 0.72 and hashf(x, y, 31) < 0.25:
						return "g1"                                   # pelo de peito grisalho
					if ef > op - 1.0:
						return "g2"                                   # sombra da borda do casaco
					return cc
				if ef < op + 1.0:
					return "y1" if k >= 3 else "y0"                   # galão da borda
				if ef >= op + 2.0 and ef < op + 3.0 and posmod(int(t * ln), 5) == 0:
					return "y1"                                       # botões
				if ef >= op + 2.0 and ef < op + 3.0 and posmod(int(t * ln), 5) == 4:
					return "y0"
			# remendo nas costas
			var dbk := tc.y - costas(t)
			if t > 0.45 and t < 0.6 and dbk > 1.5 and dbk < 6.5:
				var c2 := "br2" if t > 0.52 else "br1"
				if (dbk < 2.5 or dbk > 5.5 or t < 0.47 or t > 0.58) and (x + y) % 2 == 0:
					c2 = "cream"
				return c2
			return null)
		# mangas: punho virado com galão, rasgo no cotovelo da manga de trás
		for pr in [[P.NEAR_FORE, ctx.elf, ctx.hf, false], [P.FAR_FORE, ctx.elb, ctx.hb, true]]:
			var far: bool = pr[3]
			M.faixa(pr[0], pr[1], pr[2], 0.5, 0.95, func(u: float, s: float, x: int, y: int):
				if u < 0.14:
					return "y0" if far else "y1"
				if u > 0.42 and u < 0.56:
					return "br3" if far else "y0"
				if far:
					return "b0" if s < 0.0 else "b1"
				return "b1" if s < 0.0 else "b2")
		# luvas de corda: a trama torcida enrolada na mão
		for gid in [P.NEAR_GLOVE, P.FAR_GLOVE, P.FAR_GLOVE_FRONT]:
			var far2: bool = gid != P.NEAR_GLOVE
			M.each([gid], func(x: int, y: int, id: int):
				var nm: String = M.cname(x, y)
				var k := ["br0", "br1", "br2", "br3", "y0", "g1", "g3", "g0", "g2", "cream", "d2"].find(nm)
				if k < 0:
					return null
				var base: int = [0, 1, 2, 3, 3, 1, 2, 0, 1, 2, 0][k]
				if far2:
					base -= 1
				if posmod(x + y * 2, 4) == 0:
					base -= 1
				elif posmod(x + y * 2, 4) == 1 and base >= 2:
					base += 1
				return CORDA[clampi(base, 0, 4)])
		# galochas: o cano alto sobe pela canela (borracha molhada com o brilho) e a dobra de cima. Retoque 10c: a altura do
		# cano é a DISTÂNCIA ATÉ O PÉ (não a altura do chão), então a galocha fica certa sentado e deitado.
		for par in [[P.NEAR_SHIN, P.NEAR_SHOE], [P.FAR_SHIN, P.FAR_SHOE]]:
			var sid: int = par[0]
			var farr: bool = sid == P.FAR_SHIN
			var pe_px := []
			for yy in P.ch:
				for xx in P.cw:
					if P.ids[yy * P.cw + xx] == par[1]:
						pe_px.append(Vector2(xx, yy))
			if pe_px.is_empty():
				continue
			M.each([sid], func(x: int, y: int, id: int):
				var dmin := 9999.0
				for q in pe_px:
					dmin = minf(dmin, (q - Vector2(x, y)).length_squared())
				var h := sqrt(dmin) + 3.0
				if h > 20.0:
					return null
				if h > 17.0:
					return "gr1" if farr else "gr2"                   # dobra do cano
				var lit: bool = M.idat(x + 1, y) == 0 or M.idat(x + 1, y) == id + 1
				if farr:
					return "gr0"
				if lit and hashf(x, y, 41) < 0.7:
					return "gr3" if int(h) % 4 == 0 else "gr2"
				return "gr1")
		# cintura de trás carregada (retoque 10c): dobras de compressão do casaco na cintura de trás
		var wl := 0.0 if antes else float(p.get("waist_load", 0.0))
		if wl > 0.0:
			M.each([P.TORSO], func(x: int, y: int, id: int):
				var tc: Vector2 = M.tcoord(x, y, ctx)
				var t := tc.x
				if t < 0.06 or t > 0.06 + 0.24 * wl:
					return null
				var dbk := tc.y - costas(t)
				if dbk < 0.0 or dbk > 4.5:
					return null
				var ph := posmod(int(round(t * ln * 0.85 - dbk * 0.6)), 4)
				if ph == 0:
					return "ink" if dbk < 1.2 else "b0"
				if ph == 1 and dbk > 1.0:
					return "b2"
				return null)
		# dragona no ombro da frente
		var sf: Vector2 = ctx.sf
		P.pmap(65, DRAGONA, DRAGONA_LEG, sf + V(0, -1), Vector2i(5, 2), float(p.get("drag_rot", 8.0)))
		M.juntas_grossas(4.5)
		if str(an.get("layer", "back")) == "front":
			desenha_ancora.call(O, ctx, 66)
		last["hf"] = (ctx.hf as Vector2) - O
		last["hb"] = (ctx.hb as Vector2) - O
		# suor de cansaço (gotas que saltam da testa)
		if int(p.get("sweat", -1)) >= 0:
			var hd2: Vector2 = ctx.hd
			var k2 := int(p.sweat)
			for g in [V(6, -6 - k2 % 2), V(10 + k2 % 3, -2)]:
				P.put(int(hd2.x + g.x), int(hd2.y + g.y), "white", 46)
				P.put(int(hd2.x + g.x), int(hd2.y + g.y) + 1, "b3", 46)
		if str(p.get("pombo", "")) == "voando":
			pombo_voando(O + (p.get("pombo_pos", Vector2.ZERO) as Vector2), int(p.get("pombo_fase", 0)))
		recorte()
	return p

## Escala as posições da pose (escritas para o corpo 1,0) pelo KS, a partir do pivô.
func escala(p: Dictionary) -> Dictionary:
	for k in ["hip", "top", "head", "sf", "sb", "hf", "hb", "toef", "toeb", "hat_off", "hat_pos", "eb", "ef"]:
		if p.has(k):
			p[k] = (p[k] as Vector2) * KS
	# no chão (y >= -2) a ponta do pé fica na sola; acima disso (sentado, deitado, chute) a altura também escala
	for k in ["toef", "toeb"]:
		if p.has(k):
			var t: Vector2 = p[k]
			p[k] = V(t.x, -1) if t.y > -2.0 * KS else t
	if p.has("anchor"):
		var an: Dictionary = (p.anchor as Dictionary).duplicate()
		an["pos"] = (an.pos as Vector2) * KS
		if an.has("end"):
			an["end"] = (an.end as Vector2) * KS
		p["anchor"] = an
	return p

## Desenha um quadro (virado para a DIREITA, 224x200, pivô PIV). Depois da chamada: P.ids tem os ids do quadro e
## `last` tem as mãos, o ombro do pombo, o topo do chapéu e a coroa da âncora (relativos ao pivô, já escalados).
func naufragio(p: Dictionary, tag: String) -> Image:
	p = escala(p)
	last = {}
	if antes:
		if _b_antes.is_empty():
			_b_antes = build_naufragio(head_antes())
		_b = _b_antes
	else:
		if _b_cur.is_empty():
			_b_cur = build_naufragio(HEAD_NAU)
		_b = _b_cur
	M.cfg(Vector2i(FW, FH), PIV)
	p["tag"] = tag
	naufragio_hooks(p)
	return P.fight_frame(_b, p, tag, Vector2i(FW, FH), PIV)

const NAU_BASE := {"hip": Vector2(0, -43), "top": Vector2(13, -80), "head": Vector2(25, -89), "hrot": 6.0,
	"sf": Vector2(15, -76), "sb": Vector2(4, -79), "toef": Vector2(29, -1), "toeb": Vector2(-10, -1),
	"kf": Vector2(1.0, 0.1), "kb": Vector2(1.0, 0.2), "pf": Vector2(-0.4, 1.0), "pb": Vector2(-0.3, 1.0), "face": "normal"}

func pose(base: Dictionary, o: Dictionary) -> Dictionary:
	var d := base.duplicate()
	for k in o:
		d[k] = o[k]
	return d
