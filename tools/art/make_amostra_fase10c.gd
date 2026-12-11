extends SceneTree
## Fase 10c (Artista de Personagens): AMOSTRA do chefe final da lenda do Gato Preto, o CAPITÃO NAUFRÁGIO, "O da âncora
## que encalhou" (docs/fases/fase10a-propostas.md, proposta 2C). Só amostra: NÃO grava nada em assets/ nem no manifest.
## Gera a prancha docs/arte/mockups/fase10c_naufragio_amostra.png (1x, 3x e ampliado, com o vulto e o Cornélio ao lado).
##
##   CAPITÃO NAUFRÁGIO: velho capitão enorme e CURVADO (corcunda de convés, barriga de barril, pernas de marujo abertas),
##   casaco de capitão azul-marinho desbotado e molhado, comprido até o joelho, com os botões e o galão dourados, a dragona
##   de franja no ombro, o punho virado com o galão, REMENDOS de lona nas costas e a barra rasgada; camisa creme aberta, lenço
##   vermelho no pescoço, cinto largo com a fivela de TIMÃO e a luneta enfiada; calça de lona e GALOCHAS verdes de pescador.
##   Cabeça desenhada à mão: tapa-olho com um OLHO PINTADO por cima (o olho de verdade está tapado: ele "olha" pelo
##   desenho), sobrancelha de espuma, nariz de vento (vermelho de sol e sal), anzol de brinco, barba branca de sal com as
##   DUAS TRANÇAS amarradas com BOIAS de pesca (vermelho e branco). Chapéu de três pontas RASGADO, com um furo na copa e
##   uma ESTRELA-DO-MAR grudada. Mãos enroladas em CORDA de cais (as "luvas" dele).
##   A ÂNCORA (40 kg) é desenhada por campo de distância (gira sem serrilhar): ferro com ferrugem, cracas e alga pendurada;
##   a CORRENTE tem elos alternados (de frente / de lado) numa curva com peso.
##
## O que mostra: guarda / ONDA SOBE (antecipação, âncora no alto) / ONDA QUEBRA (o golpe, âncora no asfalto) /
##   MARÉ CHAMA (o gesto: os braços sobem a maré) / MARÉ BAIXA (a janela: apoiado na âncora, ofegante), mais a proposta
##   visual da passiva (a água da poça sobe com a maré e avisa o golpe) e o momento na avenida, com o navio encalhado.
##
## Processo = o do Cornélio aprovado (make_amostra_fase10b.gd): esqueleto no rig comum (IK, comprimentos fixos, contorno só
## na silhueta), roupa em cores-chave repintadas por VOLUME (campo de distância + luz única), detalhes em coordenadas do
## corpo; cabeça, chapéu, galocha, dragona e boia desenhados à mão como dados. Virado para a ESQUERDA.
## QUADRO PROPOSTO: 192x176, pivô (119,168) depois de espelhar (o golpe da âncora pede espaço à frente e em cima).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10c.gd -- <repo> [<saida>]

const FW := 224
const FH := 200
const PIV := Vector2(84, 192)
const PIV_FLIPX := 139
## Escala do corpo sobre as poses (as poses foram escritas para 1,0) e da âncora.
const KS := 1.15
const AS := 1.15
const PFW := 112
const PFH := 104
const PPIV := Vector2i(56, 98)
const CFW := 128
const CFH := 136
const CPIV := Vector2i(64, 130)
const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)

var L
var P
var M
var R := ""
var _b := {}
var _ancora := {}     # tag -> ponto da coroa da âncora no quadro (antes de espelhar)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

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
	"..HhhhHTssspPWWWPPpssll..",
	"..HhhHHAAsspPWWOPPpsslNN.",
	"..HhhHAaaAspPPWWPPpsslNNN",
	"..HhHHAaaAsspPPPPpssSlNVN",
	"...HHHAAAsssspppps.SSNNNn",
	"...HhHHAJsssssssssSSnNNnn",
	"...HHDdJdssssssSSddccnnn.",
	"....DdddDdssSSddcckkkkcc.",
	"....DddcddDDdcckkkcckkkcd",
	"....DdcccdcccckkcMMMMcckd",
	"....DddcckcckcccccMMcckd.",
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
	"D": "g1", "d": "g2", "c": "g3", "k": "cream", "M": "r0"}
const NAU_ANCHOR := Vector2i(14, 7)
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
		d = minf(d, _sd_poly(q, PackedVector2Array([b0, b1, tip])))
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
func build_naufragio() -> Dictionary:
	var s := 1.45 * KS
	var sl := [[-0.2, -7.0, 6.0], [-0.1, -8.0, 8.0], [0.08, -8.0, 9.5], [0.3, -7.6, 10.5], [0.5, -8.6, 9.8],
		[0.7, -10.6, 8.4], [0.85, -11.2, 7.6], [0.97, -9.2, 6.0], [1.07, -6.0, 3.8]]
	var o := {"lu": 12.0 * s, "lf": 12.5 * s, "lt": 14.8 * s, "ls": 15.6 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["g2", "g3"], "brow": "cream",
		"head_side": HEAD_NAU, "head_anchor_side": NAU_ANCHOR,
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
	var hem := PIV.y - 19.0 + float(ctx.get("hem_add", 0.0))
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
		var yy := int(hem + 2.0)
		for j in 3:
			if M.idat(int(fx0), yy + j - 1) != 0 or j == 0:
				P.put(int(fx0) + (j % 2), yy + j, "b0", 18)

## Aba da frente (lado de perto): cobre o quadril e a metade de trás da coxa; o casaco aberto mostra a coxa na frente.
func aba_frente(ctx: Dictionary, sw: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := ((ctx.top as Vector2) - (ctx.hip as Vector2)).length()
	var hem := hip.y + 17.0 + float(ctx.get("hem_add", 0.0))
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
			for i in [-1, 0, 1]:
				var cc: String = ["g2", "g3", "cream"][posmod(i + j + k, 3)]
				if i == -1 and posmod(j, 3) == 0:
					cc = "g1"
				P.put(int(round(cx)) + i, int(cy), cc, 43 + k)
			end = V(cx, cy)
		P.pmap(43 + k, BOIA, BOIA_LEG, end + V(0, 1), Vector2i(2, 0))

## Chapéu com a estrela-do-mar.
func chapeu(ctx: Dictionary, off: Vector2, rot: float) -> void:
	var hd: Vector2 = ctx.hd
	var hr: float = float(ctx.hrot) + rot
	var hp: Vector2 = hd + P.rotv(V(-1.0, -6.0), float(ctx.hrot)) + off
	P.pmap(41, HAT_NAU, HAT_NAU_LEG, hp, Vector2i(14, 9), hr)
	P.pmap(42, ESTRELA_MAR, ESTRELA_MAR_LEG, hp + P.rotv(V(-6, -5), hr), Vector2i(2, 2), hr + 15.0)

func pombo(ctx: Dictionary, modo: String) -> void:
	if modo == "":
		return
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var pe := top + dn * 0.5 + fr * -8.0
	if modo == "voando":
		pe = (ctx.hd as Vector2) + V(-17, -22)
		P.pmap(47, POMBO_VOA, POMBO_LEG, pe, Vector2i(5, 8))
		for pn in [V(-9, -10), V(5, -16), V(-4, -18)]:
			P.put(int(pe.x + pn.x), int(pe.y + pn.y), "g3", 47)
			P.put(int(pe.x + pn.x) + 1, int(pe.y + pn.y) + 1, "g2", 47)
	else:
		P.pmap(47, POMBO, POMBO_LEG, pe, Vector2i(4, 8))

func naufragio_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("coat_sw", 0.0))
	var bsw := float(p.get("braid_sw", 0.0))
	var an: Dictionary = p.get("anchor", {})
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	var hat_rot: float = p.get("hat_rot", 0.0)
	var tag: String = p.get("tag", "")
	var desenha_ancora := func(O: Vector2, ctx: Dictionary, id: int) -> void:
		if an.is_empty():
			return
		var pos: Vector2 = O + (an.pos as Vector2)
		var ang: float = an.ang
		ancora(pos, ang, id, float(an.get("alga", 1.0)), int(O.y) + int(an.get("crava", 0)))
		_ancora[tag] = pos + P.rotv(V(0, 36) * AS, ang)
		var hand: Vector2 = ctx.get(str(an.get("hand", "hb")), ctx.hb)
		corrente(hand + (an.get("hoff", Vector2.ZERO) as Vector2), pos + P.rotv(V(0, -2.5) * AS, ang), float(an.get("sag", 6.0)) * KS, id + 1)
		# a corrente dá uma volta no antebraço
		if an.get("wrap", false):
			var el: Vector2 = ctx.elb if str(an.get("hand", "hb")) == "hb" else ctx.get("elf", ctx.elb)
			for t in [0.55, 0.7]:
				var q := el.lerp(hand, t)
				var dv := (hand - el).normalized()
				var nv := Vector2(-dv.y, dv.x)
				for s in range(-4, 5):
					var c := q + nv * float(s) * 0.9 + dv * float(s) * 0.25
					P.put(int(round(c.x)), int(round(c.y)), "st3" if s < 0 else "st1", id + 1)
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		ctx["hem_add"] = p.get("hem_add", 0.0)
		if str(an.get("layer", "back")) == "back":
			desenha_ancora.call(O, ctx, 16)
		aba_tras(ctx, sw)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		chapeu(ctx, hat_off, hat_rot)
		trancas(ctx, bsw)
		pombo(ctx, str(p.get("pombo", "pousado")))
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
		# galochas: o cano alto sobe pela canela (borracha molhada com o brilho) e a dobra de cima
		var fl := int(PIV.y)
		for sid in [P.NEAR_SHIN, P.FAR_SHIN]:
			var farr: bool = sid == P.FAR_SHIN
			M.each([sid], func(x: int, y: int, id: int):
				var h := fl - y
				if h > 20:
					return null
				if h > 17:
					return "gr1" if farr else "gr2"                   # dobra do cano
				var lit: bool = M.idat(x + 1, y) == 0 or M.idat(x + 1, y) == id + 1
				if farr:
					return "gr0"
				if lit and hashf(x, y, 41) < 0.7:
					return "gr3" if h % 4 == 0 else "gr2"
				return "gr1")
		# dragona no ombro da frente
		var sf: Vector2 = ctx.sf
		P.pmap(65, DRAGONA, DRAGONA_LEG, sf + V(0, -1), Vector2i(5, 2), float(p.get("drag_rot", 8.0)))
		M.juntas_grossas(4.5)
		if str(an.get("layer", "back")) == "front":
			desenha_ancora.call(O, ctx, 66)
		recorte()
	return p

## Escala as posições da pose (escritas para o corpo 1,0) pelo KS, a partir do pivô.
func escala(p: Dictionary) -> Dictionary:
	for k in ["hip", "top", "head", "sf", "sb", "hf", "hb", "toef", "toeb", "hat_off"]:
		if p.has(k):
			p[k] = (p[k] as Vector2) * KS
	if p.has("toef"):
		p["toef"] = V(p.toef.x, -1)
	if p.has("toeb"):
		p["toeb"] = V(p.toeb.x, -1)
	if p.has("anchor"):
		var an: Dictionary = (p.anchor as Dictionary).duplicate()
		an["pos"] = (an.pos as Vector2) * KS
		p["anchor"] = an
	return p

func naufragio(p: Dictionary, tag: String) -> Image:
	p = escala(p)
	_b = build_naufragio()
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

## GUARDA: curvado, pernas de marujo, punho de corda da frente alto; a âncora descansa no chão atrás, presa pela
## corrente enrolada no antebraço de trás.
func p_guarda() -> Dictionary:
	return pose(NAU_BASE, {"hf": V(41, -79), "hb": V(-7, -52), "pb": V(-1.0, 0.3), "shoeb": "ball", "coat_sw": 1.0, "braid_sw": -1.0,
		"anchor": {"pos": V(-30, -40), "ang": 16.0, "layer": "back", "hand": "hb", "sag": 4.0, "wrap": true, "crava": 1}})

## ONDA SOBE (antecipação): joga o corpo para trás, as duas mãos acima da cabeça na corrente, a âncora lá em cima
## atrás dele, de boca para baixo. O pé da frente sobe na ponta.
func p_sobe() -> Dictionary:
	return pose(NAU_BASE, {"hip": V(-2, -44), "top": V(-12, -80), "head": V(-2, -90), "hrot": -10.0, "sf": V(-9, -76),
		"sb": V(-17, -78), "hf": V(-17, -110), "hb": V(-25, -108), "pf": V(1.0, -0.2), "pb": V(1.0, -0.2), "gkf": "up", "gkb": "up",
		"toef": V(26, -1), "toeb": V(-15, -1), "shoef": "ball", "coat_sw": -3.0, "braid_sw": -3.0, "face": "grito",
		"hat_off": V(-1, -1), "hat_rot": -6.0, "pombo": "voando",
		"anchor": {"pos": V(-32, -118), "ang": 135.0, "layer": "back", "hand": "hb", "sag": -2.0}})

## ONDA QUEBRA (o golpe): o corpo inteiro cai para a frente, as duas mãos embaixo, a âncora crava no asfalto à frente.
func p_quebra() -> Dictionary:
	return pose(NAU_BASE, {"hip": V(10, -40), "top": V(32, -71), "head": V(45, -77), "hrot": 18.0, "sf": V(33, -67),
		"sb": V(24, -70), "hf": V(59, -47), "hb": V(52, -51), "pf": V(-0.2, 1.0), "pb": V(-0.2, 1.0),
		"toef": V(44, -1), "toeb": V(-4, -1), "shoeb": "ball", "coat_sw": 7.0, "braid_sw": 4.0, "face": "grito",
		"kf": V(1.0, -0.1), "hem_add": -1.0, "pombo": "voando",
		"anchor": {"pos": V(70, -29), "ang": -52.0, "layer": "front", "hand": "hf", "sag": 1.5, "alga": 0.7, "crava": 2}})

## MARÉ CHAMA (o gesto da passiva): ereto, inclinado para trás, os dois braços abertos subindo devagar como quem puxa a
## maré; a âncora fica de pé no chão, presa pela corrente frouxa.
func p_chama() -> Dictionary:
	return pose(NAU_BASE, {"hip": V(-1, -44), "top": V(2, -82), "head": V(10, -95), "hrot": -16.0, "sf": V(5, -78),
		"sb": V(-5, -80), "hf": V(32, -100), "hb": V(-22, -96), "pf": V(0.0, 1.0), "pb": V(0.0, 1.0),
		"toef": V(25, -1), "toeb": V(-14, -1), "coat_sw": 2.0, "braid_sw": -2.0, "face": "grito",
		"anchor": {"pos": V(-38, -37), "ang": 0.0, "layer": "back", "hand": "hb", "sag": 14.0}})

## MARÉ BAIXA (a janela): curvado sobre a âncora de pé à frente, as duas mãos no cepo, ofegante: guarda aberta.
func p_baixa() -> Dictionary:
	return pose(NAU_BASE, {"hip": V(-2, -41), "top": V(14, -74), "head": V(27, -80), "hrot": 14.0, "sf": V(16, -70),
		"sb": V(7, -73), "hf": V(39, -49), "hb": V(34, -52), "pf": V(-0.3, 1.0), "pb": V(-0.3, 1.0),
		"toef": V(24, -1), "toeb": V(-14, -1), "shoeb": "ball", "coat_sw": 0.0, "braid_sw": 1.0, "face": "cansado",
		"gkf": "diagdown", "gkb": "diagdown",
		"anchor": {"pos": V(42, -42), "ang": 0.0, "layer": "front", "hand": "hf", "sag": 1.0, "alga": 1.0}})

func quadro(p: Dictionary, tag: String) -> Image:
	return flipped(naufragio(p, tag))

# ================================================================================================ peças do jogo (só leitura)
func vulto(acao: String, i: int) -> Image:
	var body: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_body.png" % acao)
	var head: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_head_short.png" % acao)
	var f := body.get_region(Rect2i(i * PFW, 0, PFW, PFH))
	f.blend_rect(head.get_region(Rect2i(i * PFW, 0, PFW, PFH)), Rect2i(0, 0, PFW, PFH), Vector2i.ZERO)
	return f

func cornelio(acao := "idle", i := 0) -> Image:
	return P.load_png(R + "assets/sprites/opponents/night_w3/night_w3_%s.png" % acao).get_region(Rect2i(i * CFW, 0, CFW, CFH))

# ================================================================================================ água (a passiva)
## Água da maré na frente do chão de um cartão/cena: faixa ondulada do chão até `nivel` px, transparente por pontilhado
## (o corpo aparece atrás, mais escuro e azulado), crista de espuma e o brilho da luz.
func agua(im: Image, x0: int, x1: int, chao: int, nivel: float, fase := 0.0, fundo := 6) -> void:
	if nivel <= 0.0:
		return
	for x in range(maxi(x0, 0), mini(x1, im.get_width())):
		var crista := float(chao) - nivel + sin(float(x) * 0.21 + fase) * 1.6 + sin(float(x) * 0.07 + fase * 0.5) * 1.0
		for y in range(int(crista), mini(chao + fundo, im.get_height())):
			var b := im.get_pixel(x, y)
			var dy := float(y) - crista
			if dy < 1.0:
				im.set_pixel(x, y, L.col("white" if hashf(x, 3, 1) < 0.7 else "b3"))
				continue
			if dy < 2.0 and posmod(x, 3) != 0:
				im.set_pixel(x, y, L.col("b3"))
				continue
			var c := b.lerp(L.col("b1"), 0.55)
			if M.bayer(x, y) < 0.25:
				c = b.lerp(L.col("b2"), 0.5)
			if posmod(int(float(x) + dy * 2.0 + fase * 3.0), 11) == 0 and dy < nivel * 0.6:
				c = L.col("b3")
			im.set_pixel(x, y, c)

# ================================================================================================ cena: a avenida
const CW := 360
const CH := 200
const CFL := 172

func cena_avenida(fr: Dictionary) -> Image:
	var im := painel(CW, CH, "ink")
	# céu: noite com o degradê pontilhado e as estrelas; lua minguante
	for y in CFL:
		for x in CW:
			var t := float(y) / float(CFL)
			var c := "ink"
			if t > 0.45:
				c = "d1"
			if t > 0.45 and t < 0.6 and M.bayer(x, y) > (t - 0.45) / 0.15:
				c = "ink"
			if t > 0.7:
				c = "b0" if M.bayer(x, y) < (t - 0.7) / 0.2 else "d1"
			fx(im, x, y, c)
			if hashf(x, y, 3) < 0.004 and y < 90:
				fx(im, x, y, "g3" if hashf(x, y, 4) < 0.6 else "white")
	for y in range(14, 36):
		for x in range(292, 316):
			var d1 := Vector2(x - 304, y - 25).length()
			var d2 := Vector2(x - 309, y - 22).length()
			if d1 < 9.5 and d2 > 8.0:
				fx(im, x, y, "y2" if d1 < 8.0 else "y1")
	# prédios do fundo com janelas acesas
	var bx := 0
	var i := 0
	while bx < CW:
		var w := 22 + int(hashf(i, 0, 5) * 26.0)
		var h := 50 + int(hashf(i, 1, 5) * 60.0)
		var top := CFL - 34 - h
		for y in range(top, CFL - 30):
			for x in range(bx, mini(bx + w, CW)):
				fx(im, x, y, "ink" if x == bx else "d1")
		for wy in range(top + 5, CFL - 36, 8):
			for wx in range(bx + 4, bx + w - 4, 6):
				var hv := hashf(wx, wy, 6)
				if hv < 0.22:
					L.R(im, wx, wy, 3, 4, "y0" if hv < 0.1 else "br2")
				elif hv < 0.5:
					L.R(im, wx, wy, 3, 4, "d2")
		bx += w + 2
		i += 1
	# calçada do fundo e o meio-fio
	L.R(im, 0, CFL - 30, CW, 4, "g0")
	L.R(im, 0, CFL - 26, CW, 1, "g1")
	L.R(im, 0, CFL - 25, CW, 2, "d2")
	# asfalto
	for y in range(CFL - 23, CH):
		for x in CW:
			var c := "d1" if hashf(x, y, 8) < 0.82 else "d2"
			if y > CFL and hashf(x, y, 9) < 0.1:
				c = "ink"
			fx(im, x, y, c)
	for x in range(0, CW, 22):
		L.R(im, x, CFL - 13, 12, 1, "y0")
	# poste com a luz amarela no chão
	poste(im, 54)
	semaforo(im, 348)
	placa(im, 44)
	# O NAVIO encalhado no meio da avenida, atravessado, adernado
	navio(im, V(215, CFL - 12))
	# a poça da maré (água por cima do asfalto, com o reflexo do poste)
	for y in range(CFL - 6, CH):
		for x in CW:
			var e := absf(float(x) - 200.0) / 190.0 + absf(float(y) - float(CFL + 10)) / 30.0
			if e > 1.0:
				continue
			var b := im.get_pixel(x, y)
			var c2 := b.lerp(L.col("b0"), 0.6)
			if posmod(int(float(x) * 0.5 + sin(float(y)) * 3.0), 9) == 0 and M.bayer(x, y) < 0.5:
				c2 = L.col("b1")
			if absf(float(x) - 52.0) < 8.0 and posmod(y, 2) == 0 and hashf(x, y, 12) < 0.6:
				c2 = L.col("y0")
			im.set_pixel(x, y, c2)
	# lutadores
	var vx := 74
	var nx := 258
	sombra(im, vx, CFL, 16)
	sombra(im, nx, CFL, 28)
	blit(im, vulto("dodge", 1), vx - PPIV.x, CFL - PPIV.y)
	var nq: Image = fr.quebra
	blit(im, nq, nx - PIV_FLIPX, CFL - int(PIV.y))
	# o impacto: a coroa da âncora (espelhada para a cena)
	var a: Vector2 = _ancora["quebra"]
	var ip := V(nx - PIV_FLIPX + (FW - 1 - a.x), CFL - PIV.y + a.y)
	impacto(im, ip)
	# a água da maré sobe por cima dos pés (o aviso da passiva)
	agua(im, 0, CW, CFL + 4, 7.0, 1.0, 26)
	return im

## Semáforo da calçada do fundo, no verde ("segue", para ele).
func semaforo(im: Image, x: int) -> void:
	for y in range(CFL - 74, CFL - 27):
		fx(im, x, y, "st0")
		fx(im, x + 1, y, "st1")
	L.R(im, x - 3, CFL - 92, 8, 19, "ink")
	L.R(im, x - 2, CFL - 91, 6, 17, "d1")
	for k in 3:
		var cy := CFL - 88 + k * 5
		var c := "d2" if k < 2 else "gr3"
		L.R(im, x - 1, cy, 4, 3, c)
	for y in range(CFL - 82, CFL - 60):
		for xx in range(x - 6, x + 9):
			if M.bayer(xx, y) < 0.1:
				var b := im.get_pixel(xx, y)
				im.set_pixel(xx, y, b.lerp(L.col("gr2"), 0.4))

## Placa verde de estrada torta: ZONA PORTUÁRIA 38 KM.
func placa(im: Image, x: int) -> void:
	for y in range(CFL - 70, CFL - 27):
		fx(im, x + int((CFL - 27 - y) * 0.06), y, "st0")
	var tw: int = L.text_w("ZONA PORTUÁRIA", 1)
	var x0: int = x - tw / 2 - 3
	L.R(im, x0, CFL - 88, tw + 6, 21, "ink")
	L.R(im, x0 + 1, CFL - 87, tw + 4, 19, "gr0")
	L.R(im, x0 + 1, CFL - 87, tw + 4, 1, "gr1")
	L.text(im, "ZONA PORTUÁRIA", x0 + 3, CFL - 85, "white", 1)
	L.text(im, "38 KM", x - L.text_w("38 KM", 1) / 2, CFL - 76, "y2", 1)

func poste(im: Image, x: int) -> void:
	for y in range(CFL - 120, CFL - 22):
		fx(im, x, y, "st0")
		fx(im, x + 1, y, "st1")
	for k in 14:
		fx(im, x + 1 + k, CFL - 120 - int(k * 0.2), "st1")
	L.R(im, x + 11, CFL - 121, 8, 3, "st0")
	L.R(im, x + 12, CFL - 118, 6, 1, "y2")
	for y in range(CFL - 117, CFL - 4):
		var t := float(y - (CFL - 117)) / 113.0
		var hw := 3.0 + t * 26.0
		for xx in range(int(x + 15 - hw), int(x + 15 + hw)):
			if xx < 0 or xx >= CW:
				continue
			if M.bayer(xx, y) < 0.16 * (1.0 - absf(float(xx) - float(x + 15)) / hw):
				var b := im.get_pixel(xx, y)
				im.set_pixel(xx, y, b.lerp(L.col("y1"), 0.4))

## O navio de madeira atravessado, de lado, com o casco adernado no asfalto rachado, o mastro quebrado, a vela rasgada,
## as vigias acesas, o nome na proa, o escovém vazio (a âncora está com ele) e as cracas na linha d'água.
func navio(im: Image, base: Vector2) -> void:
	var ad := deg_to_rad(-4.0)
	var hull := PackedVector2Array()
	for k in 41:
		var t := float(k) / 40.0
		var x := lerpf(-120.0, 112.0, t)
		var bot := 10.0 - 4.0 * sin(t * PI)
		hull.append(V(x, bot))
	hull.append(V(128, -64))      # popa alta
	hull.append(V(96, -56))
	hull.append(V(-90, -48))
	hull.append(V(-140, -60))     # proa
	var rot := func(v: Vector2) -> Vector2:
		return base + v.rotated(ad)
	var hp := PackedVector2Array()
	for v in hull:
		hp.append(rot.call(v))
	var bb := Rect2(hp[0], Vector2.ZERO)
	for q in hp:
		bb = bb.expand(q)
	for y in range(int(bb.position.y), int(bb.end.y) + 1):
		for x in range(int(bb.position.x), int(bb.end.x) + 1):
			var pt := V(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, hp):
				continue
			if y >= CFL - 4:
				continue
			var q := (pt - base).rotated(-ad)
			var plank := posmod(int(q.y + 60.0), 5)
			var c := "br1"
			if plank == 0:
				c = "br0"
			elif plank == 1 and hashf(int(q.x / 9.0), int(q.y / 5.0), 2) < 0.5:
				c = "br2"
			if posmod(int(q.x + int(q.y / 5.0) * 13), 23) == 0 and plank != 0:
				c = "br0"
			if q.y < -38.0 and q.y > -42.0:
				c = "y0" if q.y > -29.0 else "br3"                    # friso amarelo
			if q.y > 0.0:
				c = "br0" if hashf(x, y, 13) < 0.7 else "gr0"         # casco sujo de alga na linha d'água
			if hashf(x, y, 14) < 0.03 and q.y > -4.0:
				c = "cream"                                         # cracas
			fx(im, x, y, c)
	# contorno do casco
	for i in hp.size():
		var a: Vector2 = hp[i]
		var b2: Vector2 = hp[(i + 1) % hp.size()]
		for k in 40:
			var q2 := a.lerp(b2, float(k) / 40.0)
			if q2.y < CFL - 4:
				fx(im, int(q2.x), int(q2.y), "ink")
	# vigias acesas
	for vx2 in [-60.0, -30.0, 0.0, 30.0, 60.0, 88.0]:
		var c0: Vector2 = rot.call(V(vx2, -24))
		for yy in range(-3, 4):
			for xx in range(-3, 4):
				var r := Vector2(xx, yy).length()
				if r <= 3.2:
					fx(im, int(c0.x) + xx, int(c0.y) + yy, "st1" if r > 2.2 else ("y1" if vx2 != 0.0 else "d2"))
	# escovém (o buraco da âncora) com a ponta da corrente partida
	var ec: Vector2 = rot.call(V(-118, -44))
	for yy in range(-2, 3):
		for xx in range(-2, 3):
			if Vector2(xx, yy).length() < 2.4:
				fx(im, int(ec.x) + xx, int(ec.y) + yy, "ink")
	for k in 4:
		fx(im, int(ec.x) + (k % 2), int(ec.y) + 3 + k * 2, "st2")
		fx(im, int(ec.x) + (k % 2), int(ec.y) + 4 + k * 2, "st1")
	# nome na popa
	var np: Vector2 = rot.call(V(56, -36))
	L.text(im, "MARÉ MANSA", int(np.x), int(np.y), "br3", 1)
	# gurupés da proa
	var g0: Vector2 = rot.call(V(-138, -60))
	for k in 30:
		fx(im, int(g0.x) - k, int(g0.y) - int(k * 0.35), "br2")
		fx(im, int(g0.x) - k, int(g0.y) - int(k * 0.35) + 1, "br0")
	# mastro quebrado e a vela rasgada
	var m0: Vector2 = rot.call(V(-10, -48))
	var mt := V(m0.x + 6, m0.y - 74)
	for k in 80:
		var q3 := m0.lerp(mt, float(k) / 80.0)
		fx(im, int(q3.x), int(q3.y), "br1")
		fx(im, int(q3.x) + 1, int(q3.y), "br2")
		fx(im, int(q3.x) - 1, int(q3.y), "ink")
	for k in 26:
		fx(im, int(mt.x) + k - 2, int(mt.y) + 2 + int(k * 0.15), "br1")     # verga torta
	var vela := PackedVector2Array([V(mt.x + 2, mt.y + 4), V(mt.x + 24, mt.y + 7), V(mt.x + 30, mt.y + 36), V(mt.x + 20, mt.y + 30),
		V(mt.x + 14, mt.y + 48), V(mt.x + 6, mt.y + 34), V(mt.x + 2, mt.y + 40)])
	var vb := Rect2(vela[0], Vector2.ZERO)
	for q in vela:
		vb = vb.expand(q)
	for y in range(int(vb.position.y), int(vb.end.y) + 1):
		for x in range(int(vb.position.x), int(vb.end.x) + 1):
			var pt := V(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, vela):
				continue
			if hashf(x, y, 15) < 0.04:
				continue                                            # furinhos
			var c := "g3"
			var f := sin((x - mt.x) * 0.5 + (y - mt.y) * 0.15)
			if f < -0.4:
				c = "g2"
			elif f > 0.6:
				c = "cream"
			fx(im, x, y, c)
	# cabos do mastro até o convés
	# a bandeira dele no topo do mastro: a âncora com o ponto de interrogação
	for yy in range(int(mt.y) - 16, int(mt.y)):
		fx(im, int(mt.x), yy, "br2")
	var bimg := Image.create_empty(20, 12, false, Image.FORMAT_RGBA8)
	for j in BANDEIRA.size():
		var row: String = BANDEIRA[j]
		for i2 in row.length():
			if row[i2] != ".":
				var wv := int(round(sin(float(i2) * 0.5) * 1.0))
				fx(im, int(mt.x) + 1 + i2, int(mt.y) - 16 + j + wv, BANDEIRA_LEG[row[i2]])
	for tgt in [V(-60, -48), V(40, -50)]:
		var t2: Vector2 = rot.call(tgt)
		for k in 60:
			var q4 := mt.lerp(t2, float(k) / 60.0)
			if posmod(k, 2) == 0:
				fx(im, int(q4.x), int(q4.y), "br3")
	# o asfalto rachado embaixo do casco
	for k in 9:
		var sx := base.x - 110.0 + float(k) * 27.0
		var dx := (hashf(k, 2, 16) - 0.5) * 2.0
		var x := sx
		for y in range(CFL - 4, CFL + 14):
			x += dx + (hashf(k, y, 17) - 0.5)
			fx(im, int(x), y, "ink")

func sombra(im: Image, x: int, fl: int, rx: int) -> void:
	for y in range(fl - 1, fl + 3):
		for xx in range(x - rx, x + rx + 1):
			var e := Vector2(float(xx - x) / float(rx), float(y - fl - 1) / 2.2).length()
			if e <= 1.0 and xx >= 0 and xx < im.get_width() and y < im.get_height():
				if e < 0.7 or (xx + y) % 2 == 0:
					im.set_pixel(xx, y, L.shade(im.get_pixel(xx, y), -1))

## O impacto da âncora no asfalto: rachaduras em estrela, lascas de asfalto voando, o leque de água subindo e as gotas.
func impacto(im: Image, p: Vector2) -> void:
	for k in 7:
		var a := PI + float(k) / 6.0 * PI + (hashf(k, 0, 18) - 0.5) * 0.3
		var ln := 10.0 + hashf(k, 1, 18) * 14.0
		for j in int(ln):
			var q := p + Vector2(cos(a) * j, sin(a) * j * 0.3 + 1.0)
			fx(im, int(q.x), int(q.y) + 2, "ink")
	# leque de água: arcos de gotas subindo dos dois lados
	for k in 44:
		var sd := -1.0 if k % 2 == 0 else 1.0
		var t := float(k) / 26.0
		var ang := deg_to_rad(lerpf(20.0, 80.0, hashf(k, 3, 19)))
		var r := 10.0 + hashf(k, 4, 19) * 40.0
		var q := p + Vector2(cos(ang) * r * sd * 1.2, -sin(ang) * r)
		var big := hashf(k, 5, 19) < 0.4
		fx(im, int(q.x), int(q.y), "white")
		fx(im, int(q.x), int(q.y) + 1, "b3")
		if big:
			fx(im, int(q.x) + 1, int(q.y), "b3")
			fx(im, int(q.x), int(q.y) - 1, "white")
	# coroa de água (a parede da onda)
	for x in range(int(p.x) - 28, int(p.x) + 29):
		var e := absf(float(x) - p.x) / 28.0
		var h := int((1.0 - e * e) * 20.0 * (0.55 + 0.45 * hashf(x, 0, 20)))
		for j in h:
			var y := int(p.y) + 1 - j
			if posmod(x, 2) == 0 or j < 3:
				var b := im.get_pixel(x, y)
				im.set_pixel(x, y, b.lerp(L.col("b3" if j < h - 2 else "white"), 0.75))
	# lascas de asfalto
	for k in 7:
		var q := p + V((hashf(k, 6, 20) - 0.5) * 40.0, -6.0 - hashf(k, 7, 20) * 16.0)
		fx(im, int(q.x), int(q.y), "d2")
		fx(im, int(q.x) + 1, int(q.y), "g0")
		fx(im, int(q.x), int(q.y) + 1, "ink")

# ================================================================================================ prancha
func cartao(fr: Image, pvx: int, pvy: int, w: int, h: int, floor_y: int, cx := -1) -> Image:
	var bg := painel(w, h)
	L.R(bg, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	if cx < 0:
		cx = w / 2
	bg.blend_rect(fr, Rect2i(Vector2i.ZERO, fr.get_size()), Vector2i(cx - pvx, floor_y - pvy))
	return bg

func silhueta(fr: Image, c := "d1") -> Image:
	var s: Image = fr.duplicate()
	for y in s.get_height():
		for x in s.get_width():
			if s.get_pixel(x, y).a > 0.5:
				s.set_pixel(x, y, L.col(c))
			else:
				s.set_pixel(x, y, Color(0, 0, 0, 0))
	return s

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")

func _wrap(im: Image, s: String, x: int, y: int, maxw: int, k := 1) -> int:
	var line := ""
	for w in s.split(" "):
		var t: String = w if line == "" else line + " " + w
		if L.text_w(t, k) > maxw and line != "":
			L.text(im, line, x, y, "white", k, "ink")
			y += 11 * k
			line = "   " + w
		else:
			line = t
	if line != "":
		L.text(im, line, x, y, "white", k, "ink")
		y += 11 * k
	return y

## Cartões no mesmo chão (k vezes), com régua de 10 px, altura e água opcional ([img, pvx, pvy, nome, largura, agua]).
func fileira(im: Image, cards: Array, x: int, y: int, chh: int, floor_y: int, k := 3) -> int:
	for c in cards:
		var w: int = c[4]
		var card := cartao(c[0], c[1], c[2], w, chh, floor_y, c[6] if c.size() > 6 else -1)
		if c.size() > 5 and float(c[5]) > 0.0:
			agua(card, 0, w, floor_y + 2, float(c[5]), float(w), 8)
		var s3: Image = P.scaled(card, k)
		blit(im, s3, x, y)
		for k2 in range(0, 18):
			var ry := y + (floor_y - k2 * 10) * k
			if ry > y:
				L.R(im, x, ry, 6 if k2 % 5 == 0 else 3, k, "g1")
		L.text(im, c[3], x + 8, y + 6, "white", 2, "ink")
		L.text(im, "%d PX" % altura(c[0], c[2]), x + 8, y + chh * k - 22, "y1", 2, "ink")
		x += s3.get_width() + 10
	return x

func fileira_1x(im: Image, cards: Array, x: int, y: int, chh: int, floor_y: int) -> void:
	for c in cards:
		var w: int = c[4]
		blit(im, cartao(c[0], c[1], c[2], w, chh, floor_y), x, y)
		x += w + 6
	x += 20
	for c in cards:
		var w: int = c[4]
		var sc := painel(w, chh, "cream")
		var f: Image = c[0]
		sc.blend_rect(silhueta(f), Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(w / 2 - int(c[1]), floor_y - int(c[2])))
		blit(im, sc, x, y)
		x += w + 6

func cabeca_zoom(k: int, chapeu_ := true, face := {}) -> Image:
	P.canvas(44, 48)
	var rows: Array = HEAD_NAU.duplicate()
	for r in face:
		rows[int(r)] = face[r]
	var lg: Dictionary = P.head_legend(_b)
	P.pmap(40, rows, lg, Vector2(20, 26), NAU_ANCHOR)
	if chapeu_:
		var hp := Vector2(19, 20)
		P.pmap(41, HAT_NAU, HAT_NAU_LEG, hp, Vector2i(14, 9))
		P.pmap(42, ESTRELA_MAR, ESTRELA_MAR_LEG, hp + V(-6, -5), Vector2i(2, 2), 15.0)
	trancas({"hd": Vector2(20, 26), "hrot": 0.0}, -1.0, 10)
	var im: Image = P.finish()
	return zoom(flipped(im), k)

func ancora_zoom(k: int) -> Image:
	P.canvas(56, 60)
	ancora(V(28, 10), 0.0, 16)
	corrente(V(8, 2), V(28, 7.5), 3.0, 17)
	return zoom(flipped(P.finish()), k)

func prancha(fr: Dictionary) -> Image:
	var W := 2000
	var H := 8000
	var im := painel(W, H, "d1")
	titulo(im, "10C - AMOSTRA DO CHEFE FINAL DA LENDA: CAPITÃO NAUFRÁGIO, O DA ÂNCORA QUE ENCALHOU (PROPOSTA 2C)", 14, 10, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_fase10c.gd) NO MESMO PROCESSO DO CORNÉLIO APROVADO: ESQUELETO NO RIG COMUM, VOLUME COM A LUZ ÚNICA, CABEÇA, CHAPÉU, POMBO, GALOCHA, DRAGONA E BOIA À MÃO, ÂNCORA POR CAMPO DE DISTÂNCIA. MESMA PALETA DE 45 CORES, SEM MODULATE. VIRADO PARA A ESQUERDA COMO NO JOGO. NADA EM ASSETS NEM NO MANIFEST.", 14, 40, "g3", 1)
	var y := 62
	var chh := 204
	var floor_y := 194
	var vul := vulto("idle", 0)
	L.R(im, 0, y, W, 4, "b2")
	y += 14
	titulo(im, "1. ESCALA (3X, MESMO CHÃO): O VULTO (JOGADOR) / O CORNÉLIO (CHEFE DA 10B) / O NAUFRÁGIO EM GUARDA", 14, y, 2)
	y += 26
	var cards1 := [
		[vul, PPIV.x, PPIV.y, "VULTO (JOGADOR)", 100],
		[cornelio(), CPIV.x, CPIV.y, "CORNÉLIO (10B)", 130],
		[fr.guarda, PIV_FLIPX, int(PIV.y), "NAUFRÁGIO: GUARDA", 200, 0.0, 84],
	]
	var x1 := fileira(im, cards1, 14, y, chh, floor_y)
	var hz := cabeca_zoom(8)
	blit(im, hz, x1 + 10, y)
	L.text(im, "CABEÇA (8X): O OLHO PINTADO NO TAPA-OLHO", x1 + 14, y + hz.get_height() + 4, "white", 2, "ink")
	var hz2 := cabeca_zoom(6, false, FACE_GRITO)
	blit(im, hz2, x1 + 10, y + hz.get_height() + 30)
	L.text(im, "SEM O CHAPÉU, GRITANDO (6X)", x1 + 14, y + hz.get_height() + 30 + hz2.get_height() + 4, "white", 2, "ink")
	var pz := pombo_zoom(8)
	var px := x1 + 10 + maxi(hz.get_width(), hz2.get_width()) + 20
	blit(im, pz, px, y)
	L.text(im, "O \"PAPAGAIO\" (8X)", px + 4, y + pz.get_height() + 4, "white", 2, "ink")
	y += chh * 3 + 18
	titulo(im, "2. O GOLPE: ONDA SOBE (O AVISO, A ÂNCORA LÁ EM CIMA) / ONDA QUEBRA (A ÂNCORA CRAVA NO ASFALTO)", 14, y, 2)
	y += 26
	var cards2 := [
		[fr.sobe, PIV_FLIPX, int(PIV.y), "ONDA SOBE", 224],
		[fr.quebra, PIV_FLIPX, int(PIV.y), "ONDA QUEBRA", 224],
	]
	var x2 := fileira(im, cards2, 14, y, chh, floor_y)
	var az := ancora_zoom(6)
	blit(im, az, x2 + 10, y)
	L.text(im, "A ÂNCORA (6X): FERRO, FERRUGEM, CRACAS, ALGA", x2 + 14, y + az.get_height() + 4, "white", 2, "ink")
	var bz := bandeira_zoom(6)
	blit(im, bz, x2 + 10, y + az.get_height() + 34)
	L.text(im, "A BANDEIRA DELE (6X): ONDE É O PORTO?", x2 + 14, y + az.get_height() + 34 + bz.get_height() + 4, "white", 2, "ink")
	y += chh * 3 + 18
	titulo(im, "3. A MARÉ (A PASSIVA): ONDAS DE 3. CADA ATAQUE SOBE A ÁGUA UM DEGRAU; O 3º É A ONDA, AVISADA ANTES; DEPOIS, A MARÉ BAIXA", 14, y, 2)
	y += 26
	var cards3 := [
		[fr.guarda, PIV_FLIPX, int(PIV.y), "1-2 ATAQUES: A ÁGUA SOBE", 190, 4.0, 80],
		[fr.chama, PIV_FLIPX, int(PIV.y), "AVISO: CHAMA A MARÉ", 190, 8.0, 82],
		[fr.sobe, PIV_FLIPX, int(PIV.y), "3 A ONDA SOBE", 190, 12.0, 76],
		[fr.quebra, PIV_FLIPX, int(PIV.y), "ONDA QUEBRA", 236, 3.0, 128],
		[fr.baixa, PIV_FLIPX, int(PIV.y), "MARÉ BAIXA: ABERTO", 190, 0.0, 100],
	]
	fileira(im, cards3, 14, y, chh, floor_y, 2)
	y += chh * 2 + 18
	titulo(im, "4. EM 1X (TAMANHO REAL) E A SILHUETA (TEM QUE LER SÓ PELO CONTORNO)", 14, y, 2)
	y += 26
	var cards4 := [
		[vul, PPIV.x, PPIV.y, "", 100],
		[cornelio(), CPIV.x, CPIV.y, "", 130],
		[fr.guarda, PIV_FLIPX, int(PIV.y), "", 224],
		[fr.sobe, PIV_FLIPX, int(PIV.y), "", 224],
		[fr.quebra, PIV_FLIPX, int(PIV.y), "", 224],
		[fr.chama, PIV_FLIPX, int(PIV.y), "", 224],
		[fr.baixa, PIV_FLIPX, int(PIV.y), "", 224],
	]
	fileira_1x(im, cards4.slice(0, 4), 14, y, chh, floor_y)
	y += chh + 10
	fileira_1x(im, cards4.slice(4, 7), 14, y, chh, floor_y)
	y += chh + 20
	titulo(im, "5. O MOMENTO (3X): NA AVENIDA DO RIO, O NAVIO ENCALHADO ATRÁS. A ONDA QUEBRA: A ÂNCORA CRAVA NO ASFALTO E O VULTO ESCAPA", 14, y, 2)
	y += 26
	var cn := cena_avenida(fr)
	blit(im, P.scaled(cn, 3), 14, y)
	var cx1 := 14 + CW * 3 + 16
	L.text(im, "EM 1X", cx1, y, "white", 2, "ink")
	blit(im, cn, cx1, y + 24)
	y += CH * 3 + 20
	titulo(im, "6. ACABAMENTO AMPLIADO: GUARDA (5X) E ONDA QUEBRA (4X)", 14, y, 2)
	y += 26
	var zg := zoom(fr.guarda, 5)
	blit(im, zg, 14, y)
	var zq := zoom(fr.quebra, 4)
	blit(im, zq, 14 + zg.get_width() + 16, y)
	y += maxi(zg.get_height(), zq.get_height()) + 24
	titulo(im, "O QUE ELE MOSTRA", 14, y, 2)
	y += 26
	var notas := [
		"QUEM É: UM VELHO CAPITÃO ENORME E CURVADO: %d PX COM O CHAPÉU MESMO CURVADO (O CORNÉLIO TEM %d, O VULTO %d) E QUASE O DOBRO DA LARGURA DO CORNÉLIO: CORCUNDA DE CONVÉS, BARRIGA DE BARRIL, PERNAS DE MARUJO ABERTAS. CASACO DE CAPITÃO AZUL-MARINHO DESBOTADO ATÉ O JOELHO, COM GALÃO E BOTÕES DOURADOS, DRAGONA DE FRANJA, PUNHO VIRADO, REMENDOS DE LONA E A BARRA RASGADA COM FIAPOS. CAMISA CREME ABERTA, LENÇO VERMELHO, CINTO COM A FIVELA DE TIMÃO, CALÇA DE LONA, GALOCHAS VERDES DE PESCADOR. AS MÃOS SÃO ENROLADAS EM CORDA DE CAIS." % [altura(fr.guarda, int(PIV.y)), altura(cornelio(), CPIV.y), altura(vul, PPIV.y)],
		"CABEÇA: TAPA-OLHO COM UM OLHO PINTADO POR CIMA (O DE VERDADE ESTÁ TAPADO; ELE OLHA PELO DESENHO, MEIO TORTO), SOBRANCELHA DE ESPUMA, NARIZ VERMELHO DE SOL E SAL, ANZOL DE BRINCO, BARBA BRANCA DE SAL EM DUAS TRANÇAS AMARRADAS COM BOIAS DE PESCA. CHAPÉU DE TRÊS PONTAS RASGADO, COM UM FURO NA COPA E UMA ESTRELA-DO-MAR GRUDADA. NO OMBRO, O \"PAPAGAIO\": UM POMBO DE PRAÇA CINZA DE PESCOÇO FURTA-COR; NO GOLPE ELE SE ASSUSTA E VOA (OS 3 QUADROS DO CONCEITO: POUSADO, ASSUSTADO, VOANDO).",
		"ÂNCORA (40 KG): DESENHADA POR CAMPO DE DISTÂNCIA, ENTÃO GIRA EM QUALQUER ÂNGULO SEM SERRILHAR. FERRO COM LUZ ÚNICA, FERRUGEM PRESA NO CORPO DELA, CRACAS E ALGA QUE CAI PARA BAIXO DE VERDADE; NO GOLPE ELA ENTRA NO ASFALTO (O QUE PASSA DO CHÃO NÃO É DESENHADO). A CORRENTE TEM ELOS ALTERNADOS (DE FRENTE E DE LADO) NUMA CURVA COM PESO E DÁ UMA VOLTA NO ANTEBRAÇO NA GUARDA. A BANDEIRA: A ÂNCORA COM O PONTO DE INTERROGAÇÃO, NO MASTRO QUEBRADO.",
		"A MARÉ (COMO O CONCEITO PEDE): A ÁGUA DA ARENA É A RÉGUA. ATAQUES 1 E 2: A ÁGUA SOBE UM DEGRAU A CADA UM. AVISO DA ONDA (CERCA DE 1 S): ELE ABRE OS BRAÇOS E CHAMA A MARÉ, A ÁGUA PASSA DA GALOCHA. A ONDA: ERGUE A ÂNCORA (LENTO E BEM VISÍVEL, O POMBO FOGE) E CRAVA NO ASFALTO COM O LEQUE DE ÁGUA. MARÉ BAIXA (CERCA DE 1,5 S): A ÁGUA SOME, ELE FICA CURVADO SOBRE A ÂNCORA, OFEGANTE, A SOBRANCELHA CAI SOBRE O OLHO PINTADO = ABERTO, HORA DE BATER. O POMBO VOLTA PARA O OMBRO.",
		"QUADRO PROPOSTO: 224X200 (O DOS VILÕES DA NOITE É 128X136), PIVÔ NO PÉ EM (139,192) DEPOIS DE ESPELHAR. O CORPO SOZINHO CABE EM 160X150; O QUE PEDE O QUADRO MAIOR É A ÂNCORA: ELA SOBE ATÉ %d PX NO AVISO E CRAVA CERCA DE 75 PX À FRENTE NO GOLPE. SE O PROGRAMADOR PREFERIR, A ÂNCORA E A CORRENTE VÃO NUMA CAMADA SEPARADA E O CORPO FICA EM 160X150." % altura(fr.sobe, int(PIV.y)),
		"ORIGINALIDADE: NADA DE CAVEIRA, GANCHO, PERNA DE PAU, PAPAGAIO DE VERDADE NEM CHAPÉU COM OSSOS. O QUE É DELE: O OLHO PINTADO NO TAPA-OLHO, AS TRANÇAS COM BOIAS, A ESTRELA-DO-MAR NO CHAPÉU, O POMBO-PAPAGAIO, AS MÃOS DE CORDA, AS GALOCHAS, A BANDEIRA DA ÂNCORA COM INTERROGAÇÃO E O NAVIO NO ASFALTO (O NOME 'MARÉ MANSA' NA POPA É PROVISÓRIO, FICA COM O ROTEIRISTA).",
		"AINDA PEDE RETOQUE (PIXEL ARTIST HUMANO): O ROSTO EM 1X (O OLHO PINTADO E A BOCA NA BARBA SÃO 2 OU 3 PIXELS CADA); A ÂNCORA GIRADA EM ÂNGULO FECHADO (AS PATAS AFINAM); A ÁGUA DA MARÉ, A ONDA NA AVENIDA E O NAVIO FLUTUANDO QUANDO VIRAREM ANIMAÇÃO (AQUI SÃO QUADROS PARADOS POR CÓDIGO); AS TRANÇAS, A ABA DO CASACO E O POMBO PRECISAM DE ATRASO QUADRO A QUADRO (COMO A CAPA DO CORNÉLIO) NA FOLHA FINAL; A ARENA DO CONVÉS É DO DIRETOR DE ARTE (AQUI É SÓ O FUNDO DO MOMENTO).",
	]
	for n in notas:
		y = _wrap(im, n, 14, y, W - 40, 2)
		y += 8
	y += 10
	return im.get_region(Rect2i(0, 0, W, y))

func pombo_zoom(k: int) -> Image:
	P.canvas(40, 24)
	P.pmap(47, POMBO, POMBO_LEG, V(8, 18), Vector2i(4, 8))
	P.pmap(48, POMBO_VOA, POMBO_LEG, V(26, 18), Vector2i(5, 8))
	return zoom(flipped(P.finish()), k)

## A bandeira: pano escuro rasgado na ponta, a âncora clara e o ponto de interrogação ao lado.
const BANDEIRA := [
	"MMMMMMMMMMMMMMMMMM.",
	"MMMMMwMMMMMMwwwMMMM",
	"MMMMwMwMMMMMMMMwMM.",
	"MMMMMwMMMMMMMMMwMMM",
	"MMMwwwwwMMMMMMwMMM.",
	"MMMMMwMMMMMMMwMMMMM",
	"MMMMMwMMMMMMMwMMMM.",
	"MMwMMwMMwMMMMMMMMMM",
	"MMMwwwwwMMMMMMwMMM.",
	"MMMMMMMMMMMMMMMMMMM",
	"mmmmmmmmmmmmmmmmm..",
]
const BANDEIRA_LEG := {"M": "d2", "m": "d1", "w": "cream"}

func bandeira_zoom(k: int) -> Image:
	P.canvas(26, 16)
	P.pmap(49, BANDEIRA, BANDEIRA_LEG, V(3, 2), Vector2i(0, 0))
	for yy in range(1, 15):
		P.put(2, yy, "br2", 50)
	return zoom(P.finish(), k)

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	var conferir := false
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
		conferir = true
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	M = load(R + "tools/art/mundial_lib.gd").new(L, P, R)
	var fr := {}
	fr["guarda"] = quadro(p_guarda(), "guarda")
	fr["sobe"] = quadro(p_sobe(), "sobe")
	fr["quebra"] = quadro(p_quebra(), "quebra")
	fr["chama"] = quadro(p_chama(), "chama")
	fr["baixa"] = quadro(p_baixa(), "baixa")
	for k in fr:
		var im3: Image = fr[k]
		var sobra := {}
		var corte := false
		for yy in im3.get_height():
			for xx in im3.get_width():
				var c3 := im3.get_pixel(xx, yy)
				if c3.a < 0.5:
					continue
				if xx == 0 or yy == 0 or xx == im3.get_width() - 1:
					corte = true
				var c: String = M.cn(c3)
				if c in K_SHORTS + K_TOP + [K_BAND] or c == "":
					sobra[c] = true
		if not sobra.is_empty():
			print("AVISO %s: cor fora da paleta/chave sobrando %s" % [k, sobra.keys()])
		if corte:
			print("AVISO %s: encosta na borda do quadro" % k)
		print(k, " altura ", altura(im3, int(PIV.y)))
	DirAccess.make_dir_recursive_absolute(out + "docs/arte/mockups/")
	prancha(fr).save_png(out + "docs/arte/mockups/fase10c_naufragio_amostra.png")
	if conferir:
		for k in fr:
			zoom(fr[k], 5).save_png(out + "z_%s.png" % k)
		P.scaled(cena_avenida(fr), 3).save_png(out + "cena.png")
		cabeca_zoom(10).save_png(out + "cabeca.png")
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out)
	quit()
