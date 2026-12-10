extends SceneTree
## Fase 10a (Artista de Personagens): AMOSTRA dos dois vilões mundiais da noite (docs/fases/fase10a-propostas.md),
## para o dono aprovar ANTES da folha completa (como foi feito com o Bento). Só amostra: NÃO grava nada em assets/ nem
## no manifest. Gera a prancha docs/arte/mockups/fase10a_amostra.png (1x e 3x, mais ampliações de conferência).
##
##   MAGNO SUMIÇO (1C): mágico de cassino, magro e alto. Cartola com faixa roxa e estrela, casaca preta de cauda com o
##   FORRO ROXO de estrelas bordadas, peitilho branco, gravata-borboleta roxa, faixa de cintura roxa plissada, calça de
##   smoking com a listra de cetim, sapato de verniz, luvas brancas com os TRÊS ANÉIS de ouro por cima, bigodinho fino,
##   têmpora grisalha. Pose: guarda / o AVISO (a cartola treme 1 s antes de sumir) / o MOMENTO (tira o lençol da
##   cartola). E o COELHO: cinza, orelhas caídas, tamanho de adulto sentado, braços cruzados, olho de tédio.
##   SEU NONATO (2A): fantasma do campeão de 1961. Velho forte e magro, ombro largo, queixo quadrado, cabelo ralo
##   penteado, bigode fino; pele fria (rampa aço-azul) e contorno translúcido em 2 azuis com o halo frio; calção de
##   cetim azul-marinho comprido com a listra, FAIXA DE CAMPEÃO rasgada na cintura, luvas de couro de tira (o cadarço
##   amarrado no punho), bota alta com a meia branca dobrada. Pose: guarda
##   à moda antiga (sólido) / brilhante (a fase em que atravessa o soco) / o MOMENTO (faz a mesura para as cadeiras vazias
##   que aplaudem, as luzes do ginásio acendendo uma por uma).
##
## Processo = o do Bento aprovado (mundial_lib.gd): esqueleto no rig comum (IK, comprimentos fixos, contorno só na
## silhueta), roupa em cores-chave repintadas por VOLUME (campo de distância + luz única de cima/frente), anatomia e
## costuras em coordenadas do corpo; cabeças, cartola e o rosto do coelho desenhados à mão como dados.
## Quadro de trabalho 128x136, pivô (63,130) desenhado para a direita e espelhado (virado para a ESQUERDA como no jogo);
## a guarda cabe no quadro de luta 112x104 / pivô (56,98).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10a.gd -- <repo> [<saida>]

const FW := 128
const FH := 136
const PIV := Vector2(63, 130)
const PIV_FLIPX := 64
const PFW := 112
const PFH := 104
const PPIV := Vector2i(56, 98)
const LV := Vector2(0.55, -0.83)
const HALF := Vector2(0.5, 0.5)

var L
var P
var M
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ cores-chave e rampas
const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_SOCK := ["f0", "f1", "f2"]
const K_BAND := "b3"

const PRETO := ["ink", "d1", "d2", "g0"]                 # casaca, calça, cartola
const SKIN_MAG := ["br1", "sk0", "sk1", "sk2", "y2"]
const SKIN_NON := ["b0", "b1", "st1", "st2", "st3"]      # pele fria do fantasma
const CETIM := ["b0", "b0", "b1", "b1", "b2"]
const BOTA := ["ink", "d1", "d2", "g0", "g1"]
const PELO := ["d2", "g0", "g1", "g2", "g3"]              # coelho

# ================================================================================================ cabeças (à mão)
## MAGNO de perfil (para a direita), 15x16, âncora (7,7): cabelo preto de brilhantina com reflexo azulado (W), têmpora
## grisalha (g), sobrancelha arqueada fina, olho de canto (S embaixo da arcada), nariz fino comprido, bigodinho de lápis
## (o) só acima do lábio, queixo comprido e fino.
const HEAD_MAGNO := [
	"....HHHHHH.....",
	"..HHHhhhhhHH...",
	".HHHhhWWhhhhH..",
	"HHHHHHhhhhhHHl.",
	"HHHHHHHHHHssll.",
	"HHHHHHHsssssll.",
	"HHHgHsssSbbbbl.",
	"HHgEEsssSsbel..",
	".HgEcEssssssl..",
	".HHEcEsssssslL.",
	"..HEEsssssssll.",
	"..HSssssSoooo..",
	"...SsssssssxS..",
	"...SSsssssssS..",
	"....SSsssssS...",
	".....SSSSSS....",
]
const MAGNO_LEG := {"H": "d1", "h": "d2", "W": "st1", "g": "g2", "S": "sk0", "s": "sk1", "l": "sk2", "L": "y2",
	"E": "sk0", "c": "sk1", "b": "d1", "e": "ink", "o": "d1", "x": "br1"}

## Cartola (para a direita), 15x11, âncora (7,10) = meio da aba embaixo. Copa com o filete de luz na frente, faixa roxa
## com a estrela, aba com a face de cima pegando luz.
const HAT := [
	"..dddddddddd...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..KkkkkkkkLl...",
	"..PpppppppPP...",
	"..PpppppypPP...",
	"..KkkkkkkkLl...",
	"KKKkkkkkkkkkLLl",
	".KKKKKKKKKKKKK.",
]
const HAT_LEG := {"d": "g0", "K": "ink", "k": "d1", "L": "d2", "l": "g0", "P": "p0", "p": "p1", "y": "y1"}

## NONATO de perfil, 16x17, âncora (8,8): cabelo ralo penteado para trás (fios h sobre a pele), testa alta com duas
## rugas (D), sobrancelha branca fina, olho fundo, nariz reto de pugilista, orelha grande de velho, bigode fino branco,
## QUEIXO QUADRADO (a base do rosto reta e larga).
const HEAD_NONATO := [
	".....hhhhh......",
	"...hhHhHhhhh....",
	"..hHhHshHhsh....",
	".hHhHssssssssl..",
	".HhHsssssssssl..",
	"HHhssssssDsssl..",
	"HhsssssDDDDsll..",
	"HHSsssssbbbbll..",
	"HEESssssSDesl...",
	"EcEESsssssssll..",
	"EccESsssssssllL.",
	".EEESssssssSl...",
	".HSSsssssoooos..",
	".SSsssssssxxs...",
	"..SSssssssssS...",
	"..SSSsssssssS...",
	"....SSSSSSSS....",
]
const NONATO_LEG := {"H": "st1", "h": "white", "S": "b1", "s": "st2", "l": "st3", "L": "white", "D": "st1",
	"E": "st1", "c": "st2", "b": "white", "e": "b0", "o": "white", "x": "b0"}

# ================================================================================================ utilidades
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

func bayer(x: int, y: int) -> float:
	return M.bayer(x, y)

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

## Pose do jogador -> adversário (cópia de make_sprites_elenco.gd/opp_pose, sem a personalidade).
func tpose(d: Dictionary, base: Dictionary) -> Dictionary:
	var s: float = d.s
	var p: Dictionary = base.duplicate()
	var hip: Vector2 = p.hip
	var top: Vector2 = p.top
	var dn := (top - hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	var sf: Vector2 = p.get("sf", top + fr * 2.0 - dn * 3.0)
	var sb: Vector2 = p.get("sb", top - fr * 2.0 - dn * 2.0)
	var head: Vector2 = p.get("head", top + fr * 3.0 + dn * 10.0)
	var toef: Vector2 = p.toef
	var toeb: Vector2 = p.toeb
	var ln := Vector2(float(d.lean), 0.0)
	var cr := Vector2(0.0, float(d.get("crouch", 0.0)))
	hip += cr
	top += ln + cr
	sf += ln + cr
	sb += ln + cr
	head += ln + cr + (d.head_d as Vector2)
	toef.x += float(d.stance[0])
	toeb.x += float(d.stance[1])
	if d.toes and not p.has("shoeb"):
		p["shoeb"] = "ball"
	p["hip"] = hip * s
	p["top"] = top * s
	var ts: Vector2 = p.top
	p["sf"] = ts + (sf * s - ts) * float(d.shk)
	p["sb"] = ts + (sb * s - ts) * float(d.shk)
	p["head"] = ts + (head * s - ts) * float(d.neck_k)
	p["toef"] = Vector2(toef.x * s, toef.y if toef.y > -2.0 else toef.y * s)
	p["toeb"] = Vector2(toeb.x * s, toeb.y if toeb.y > -2.0 else toeb.y * s)
	return p

const IDLE0 := {"hip": Vector2(0, -37), "top": Vector2(2, -61), "toef": Vector2(15, -1), "toeb": Vector2(-3, -1), "head": Vector2(5, -71)}

## Listra no meio da perna (de linha em linha: o centro da faixa de pixels do id que tem a cor `src`).
func listra(id: int, src: Array, c_luz: String, c_somb: String) -> void:
	for y in P.ch:
		var x0 := -1
		var x1 := -1
		for x in P.cw:
			if M.idat(x, y) == id and M.cname(x, y) in src:
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 < 0 or x1 - x0 < 3:
			continue
		var xc := (x0 + x1) / 2
		P.put(xc, y, c_luz, id)
		if x1 - x0 >= 6:
			P.put(xc - 1, y, c_somb, id)

# ================================================================================================ MAGNO SUMIÇO
const MAGNO_DEF := {"s": 1.14, "lean": -1.0, "head_d": Vector2(0, -1), "neck_k": 1.08, "shk": 0.95, "stance": [2, -2], "toes": true}

func build_magno() -> Dictionary:
	var s := 1.14
	var sl := [[-0.2, -5.0, 3.6], [-0.1, -5.6, 4.2], [0.08, -5.4, 4.2], [0.3, -4.4, 3.8], [0.55, -5.0, 5.0],
		[0.75, -5.8, 6.0], [0.9, -5.6, 5.4], [1.0, -4.4, 4.0], [1.07, -3.0, 2.4]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 18.5 * s, "ls": 17.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_MAGNO, "head_anchor_side": Vector2i(7, 7),
		"faces_side": M.faces_of(HEAD_MAGNO, Vector2i(11, 7), Vector2i(11, 12)), "head_legend_extra": MAGNO_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_long": true, "sleeve_add": 0.9, "sleeve_add_fore": 0.6,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 0.5,
		"shoes": ["ink", "d1", "g0", "white", "d2"], "socks": "",
		"glove": "plain", "glove_ramp": ["g2", "g3", "white"],
		"sl_side": sl, "shoulder": 1.04, "hip_w": 0.86, "belly": -0.8,
		"arm_r": [2.8, 2.1, 2.3, 1.7], "leg_r": [3.6, 2.6, 2.5, 1.5]}
	return P.build(o)

## Caudas da casaca: duas pontas (a de dentro mais curta), o forro roxo virado na borda de trás com as estrelas.
func caudas(ctx: Dictionary, sw: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (top - hip).length()
	var W := hip + dn * ln * 0.30
	var down := -dn
	var pA := W + fr * -6.2
	var pE := W + down * 8.0 + fr * (-9.4 - sw * 0.4)
	var pT := W + down * 24.0 + fr * (-11.5 - sw)
	var poly := PackedVector2Array([pA, W + fr * 0.2, W + down * 16.0 + fr * (-3.6 - sw * 0.5),
		W + down * 12.5 + fr * (-7.0 - sw * 0.7), pT, pE])
	var bb := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bb = bb.expand(q)
	for y in range(int(bb.position.y) - 1, int(bb.end.y) + 2):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			var pt := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, poly):
				continue
			if M.idat(x, y) in [P.FAR_GLOVE, P.FAR_GLOVE_FRONT, P.FAR_FORE]:
				continue
			var q := pt - W
			var uu := q.dot(down)
			var ss := q.dot(fr)
			var k := clampf(uu / 24.0, 0.0, 1.0)
			var db := minf((pt - Geometry2D.get_closest_point_to_segment(pt, pA, pE)).length(),
				(pt - Geometry2D.get_closest_point_to_segment(pt, pE, pT)).length())
			var c := "d2" if (ss > -5.5 + k * -2.0 or hashf(x, y, 8) < 0.1) else "d1"
			if db < 1.2:
				c = "p0"
			elif db < 2.3:
				c = "p1"
				if int(uu) % 5 == 2:
					c = "y1"                    # estrela bordada no forro
				elif int(uu) % 5 == 3 and hashf(x, y, 3) < 0.5:
					c = "p2"
			elif ss > -1.2 and uu < 8.0:
				c = "g0"
			elif absf(ss - lerpf(-3.0, -7.5, k)) < 0.5 and uu > 5.0:
				c = "ink"                       # vinco entre as duas pontas
			P.put(x, y, c, 25)

func chapeu(at: Vector2, rot: float, id := 41) -> void:
	P.pmap(id, HAT, HAT_LEG, at, Vector2i(7, 10), rot)

func magno_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("tail_sw", 0.0))
	var hat: String = str(p.get("hat", "head"))
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		caudas(ctx, sw)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if hat == "head":
			var hd: Vector2 = ctx.hd
			chapeu(hd + P.rotv(V(0.0, -4.0), ctx.hrot) + hat_off, ctx.hrot)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		# pele (pescoço) e colarinho de ponta virada
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in SKIN_MAG:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			if t < 1.04:
				var ef: int = M.to_bg(x, y, fr, 8)
				return "white" if ef <= 3 else "g3"
			return null)
		M.volume([P.TORSO], SKIN_MAG, SKIN_MAG, 2.0, 0.0, 0.5)
		# casaca: volume no preto, braço de trás mais escuro
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE], K_TOP, PRETO, 4.0, 0.06, 0.55)
		M.volume([P.FAR_UP, P.FAR_FORE], K_TOP + ["ink"], PRETO, 3.0, -0.26, 0.45)
		# peitilho branco, lapela de cetim, botões, abotoadura da casaca e a gravata-borboleta roxa
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in PRETO:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 9)
			if t > 0.92 and ef <= 4:
				return "p2" if (ef <= 2 and t < 0.97) else "p1"      # gravata
			if t > 0.44 and ef <= 2:
				if ef == 1 and (absf(t - 0.58) < 0.025 or absf(t - 0.72) < 0.025):
					return "g2"
				return "white" if ef == 1 else "cream"
			var lw := 1.0 + (t - 0.44) * 5.0
			if t > 0.46 and ef >= 3 and float(ef) < 3.0 + lw:
				return "g0" if float(ef) < 3.0 + lw * 0.5 else "d2"
			if t > 0.29 and t < 0.44 and ef == 2 and absf(t - 0.37) < 0.03:
				return "g1"
			return null)
		# faixa de cintura roxa plissada (no lugar do cós)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			return "p1" if y % 2 == 0 else "p0")
		# calça de smoking com a listra de cetim
		M.volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_SHORTS, PRETO, 3.5, -0.14, 0.5)
		M.volume([P.FAR_THIGH, P.FAR_SHIN], K_SHORTS + ["ink"], PRETO, 3.0, -0.34, 0.45)
		listra(P.NEAR_THIGH, PRETO, "g0", "d2")
		listra(P.NEAR_SHIN, PRETO, "g0", "d2")
		listra(P.FAR_THIGH, PRETO, "d2", "d1")
		listra(P.FAR_SHIN, PRETO, "d2", "d1")
		# punho da camisa branco aparecendo entre a manga e a luva
		for pr in [[P.NEAR_FORE, P.NEAR_GLOVE, "white"], [P.FAR_FORE, P.FAR_GLOVE, "g3"], [P.FAR_FORE, P.FAR_GLOVE_FRONT, "g3"]]:
			var marca := []
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) != pr[0]:
						continue
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
						if M.idat(x + d.x, y + d.y) == pr[1]:
							marca.append(Vector2i(x, y))
							break
			for q in marca:
				P.put(q.x, q.y, pr[2], pr[0])
		# os três anéis de ouro por cima da luva da frente
		aneis(ctx.elf, ctx.hf)
		M.juntas_grossas(4.0)
		if hat == "hand":
			# cartola de boca para cima na mão erguida, e o lençol saindo dela
			var hf: Vector2 = ctx.hf
			chapeu(hf + V(0, -14), 180.0, 63)
			lencol(hf + V(0, -15), float(p.get("sheet_k", 1.0)))
		recorte()
	return p

## Luz de recorte no preto (casaca, calça, cartola): 1 px mais claro na borda do lado da luz, para o mágico não
## sumir no fundo escuro da arena (ele só some quando quer).
func recorte() -> void:
	var lista := []
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			if id == 0 or id == 80 or id == 81:
				continue
			var nm: String = M.cname(x, y)
			if not nm in ["ink", "d1", "d2"]:
				continue
			if M.idat(x + 1, y) == 0 or M.idat(x, y - 1) == 0 or M.idat(x + 1, y - 1) == 0:
				lista.append([x, y, id, {"ink": "st0", "d1": "st1", "d2": "st1"}[nm]])
	for e in lista:
		P.put(e[0], e[1], e[3], e[2])

func aneis(el: Vector2, hand: Vector2) -> void:
	var d := (hand - el).normalized()
	var n := Vector2(-d.y, d.x)
	var tip := -999.0
	for y in P.ch:
		for x in P.cw:
			if M.idat(x, y) == P.NEAR_GLOVE:
				tip = maxf(tip, (Vector2(x + 0.5, y + 0.5) - hand).dot(d))
	for y in P.ch:
		for x in P.cw:
			if M.idat(x, y) != P.NEAR_GLOVE:
				continue
			var q := Vector2(x + 0.5, y + 0.5) - hand
			var pr := q.dot(d)
			var la := q.dot(n)
			if pr > tip - 3.6 and pr < tip - 2.2:
				for k in [-2.0, 0.0, 2.0]:
					if absf(la - k) < 0.5:
						P.put(x, y, "y1" if la > -1.0 else "y0", P.NEAR_GLOVE)

## Lençol saindo da cartola: uma fita larga que sobe, faz a curva e desce para trás (para cobrir o ringue), com dobras.
func lencol(base: Vector2, k: float) -> void:
	var pts := []
	var n := 40
	var a := base
	var c1 := base + V(4, -30) * k
	var c2 := base + V(46, -38) * k
	var b := base + V(62, 2) * k
	for i in n + 1:
		var t := float(i) / float(n)
		var u := 1.0 - t
		pts.append(a * u * u * u + c1 * 3.0 * u * u * t + c2 * 3.0 * u * t * t + b * t * t * t)
	for i in n:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var t := float(i) / float(n)
		var w := 3.0 + 15.0 * pow(t, 0.7)
		var d := (p1 - p0).normalized()
		var nn := Vector2(-d.y, d.x)
		for y in range(int(minf(p0.y, p1.y) - w - 2), int(maxf(p0.y, p1.y) + w + 3)):
			for x in range(int(minf(p0.x, p1.x) - w - 2), int(maxf(p0.x, p1.x) + w + 3)):
				var q := Vector2(x + 0.5, y + 0.5) - p0
				var along := q.dot(d)
				if along < -0.6 or along > (p1 - p0).length() + 0.6:
					continue
				var s := q.dot(nn)
				# borda de baixo ondulada (o pano cai em dobras)
				var wl := w + (sin(t * 26.0 + float(x) * 0.15) * 2.0 * t if s > 0.0 else sin(t * 17.0 + 1.0) * 1.2 * t)
				if absf(s) > wl:
					continue
				var u2 := s / maxf(wl, 0.5)
				var fold := sin(u2 * 3.2 + t * 9.0)
				var c := "cream"
				if u2 < -0.55:
					c = "white"
				elif fold > 0.55:
					c = "white"
				elif fold < -0.6:
					c = "g3"
				if u2 > 0.82:
					c = "g2"
				if fold < -0.92 and t > 0.25:
					c = "g2"
				if s > wl - 1.0 and t > 0.15:
					c = "g2"                                   # bainha
				if M.idat(x, y) in [P.NEAR_GLOVE, 63]:
					continue
				P.put(x, y, c, 80)
	# estrelas roxas estampadas no lençol (é o lençol do número dele)
	for st in [[0.34, -0.2], [0.52, 0.35], [0.66, -0.4], [0.8, 0.2], [0.93, -0.3], [0.9, 0.55]]:
		var tt: float = st[0]
		var j := int(tt * n)
		var q0: Vector2 = pts[j]
		var q1: Vector2 = pts[mini(j + 1, n)]
		var dd := (q1 - q0).normalized()
		var nn2 := Vector2(-dd.y, dd.x)
		var w2 := 3.0 + 15.0 * pow(tt, 0.7)
		var c0: Vector2 = q0 + nn2 * w2 * float(st[1])
		for o in [[0, 0, "p1"], [1, 0, "p2"], [-1, 0, "p1"], [0, 1, "p1"], [0, -1, "p2"]]:
			var xx := int(c0.x) + int(o[0])
			var yy := int(c0.y) + int(o[1])
			if M.idat(xx, yy) == 80:
				P.put(xx, yy, o[2], 80)
	# estrelinhas de brilho em volta da boca da cartola
	for q in [V(-5, -3), V(6, -6), V(-2, -11), V(8, 1)]:
		var c2p: Vector2 = base + (q as Vector2)
		if M.idat(int(c2p.x), int(c2p.y)) == 0:
			P.put(int(c2p.x), int(c2p.y), "y2", 81)

func magno(p: Dictionary, tag: String, size := Vector2i(FW, FH), piv := PIV) -> Image:
	var b := build_magno()
	M.cfg(size, piv)
	magno_hooks(p)
	return P.fight_frame(b, p, tag, size, piv)

func magno_guarda(aviso := false) -> Image:
	var p := tpose(MAGNO_DEF, IDLE0)
	p["hf"] = V(20, -67)
	p["hb"] = V(13, -76)
	p["pf"] = V(-0.4, 1.0)
	if aviso:
		p["hat_off"] = V(1, -2)
	var im := magno(p, "Magno guarda" + (" aviso" if aviso else ""))
	if aviso:
		var hd: Vector2 = PIV + (p.head as Vector2)
		var c := hd + V(1, -10)
		var ticks := [[V(-9, -3), V(-11, -3)], [V(-9, 1), V(-12, 1)], [V(9, -5), V(11, -5)], [V(9, -1), V(12, -1)], [V(-1, -12), V(-1, -14)], [V(3, -12), V(3, -14)]]
		for tk in ticks:
			var a: Vector2 = c + (tk[0] as Vector2)
			var e: Vector2 = c + (tk[1] as Vector2)
			var nst := int(maxf(absf(e.x - a.x), absf(e.y - a.y)))
			for i in nst + 1:
				var q := a.lerp(e, float(i) / maxf(nst, 1))
				fx(im, int(q.x), int(q.y), "y2" if i == 0 else "y1")
	return flipped(im)

const CHAO_FORA := 224
const MOM_W := 176
const MOM_H := 168
const MOM_PIV := Vector2(96, 160)

func magno_momento() -> Image:
	var p := {"hip": V(0, -42), "top": V(-1.5, -70), "head": V(1, -82), "hrot": -6.0, "sf": V(0.5, -67), "sb": V(-4, -68),
		"hf": V(-5, -94), "hb": V(-24, -58), "pf": V(-1.0, -0.2), "pb": V(-0.3, 1.0), "toef": V(17, -1), "toeb": V(-9, -1),
		"shoeb": "ball", "kf": V(1.0, -0.1), "kb": V(1.0, 0.0), "hat": "hand", "tail_sw": 3.0, "face": "joy", "gkf": "up"}
	var im := magno(p, "Magno momento", Vector2i(MOM_W, MOM_H), MOM_PIV)
	# fumacinha no pé (ele vai sumir)
	for c in [[V(-14, -3), 4.0], [V(-6, -2), 3.0], [V(22, -2), 3.5], [V(-20, -1), 2.5]]:
		var o: Vector2 = MOM_PIV + (c[0] as Vector2)
		var r: float = c[1]
		for y in range(int(o.y - r), int(o.y + r) + 1):
			for x in range(int(o.x - r), int(o.x + r) + 1):
				var dd := Vector2(x + 0.5, y + 0.5) - o
				if dd.length() > r:
					continue
				if im.get_pixel(x, y).a > 0.0:
					continue
				var lit := dd.dot(LV) / r
				fx(im, x, y, "g3" if lit > 0.2 else "g2", 0.85)
	return flipped(im)

# ================================================================================================ O COELHO
## De frente, sentado, braços cruzados; corpo por elipses (partes com id), VOLUME pela luz única, rosto à mão.
## Tamanho de coelho GRANDE (36 px sentado, a pessoa sentada teria uns 55): o dono pediu menor que um adulto, e
## sentado de verdade numa cadeira da beira do ringue (coelho_na_cadeira).
func coelho() -> Image:
	P.canvas(28, 37)
	var put_ell := func(id: int, cx: float, cy: float, rx: float, ry: float, c: String) -> void:
		for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
			for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
				var dx := (x + 0.5 - cx) / rx
				var dy := (y + 0.5 - cy) / ry
				if dx * dx + dy * dy <= 1.0:
					P.put(x, y, c, id)
	var put_cap := func(id: int, a: Vector2, b: Vector2, ra: float, rb: float, c: String) -> void:
		var d := b - a
		var ln := d.length()
		for y in range(int(minf(a.y, b.y) - 4), int(maxf(a.y, b.y) + 5)):
			for x in range(int(minf(a.x, b.x) - 4), int(maxf(a.x, b.x) + 5)):
				var q := Vector2(x + 0.5, y + 0.5) - a
				var t := clampf(q.dot(d) / (ln * ln), 0.0, 1.0)
				if (q - d * t).length() <= lerpf(ra, rb, t):
					P.put(x, y, c, id)
	var cx := 14.0
	# corpo (pera), coxas, pés compridos virados para a frente
	put_ell.call(5, cx, 24.6, 7.8, 8.1, "g2")
	put_ell.call(5, cx, 18.0, 6.0, 2.6, "g2")
	put_ell.call(6, cx - 6, 30.0, 4.6, 3.9, "g2")
	put_ell.call(6, cx + 6, 30.0, 4.6, 3.9, "g2")
	put_ell.call(7, cx - 6, 34.2, 3.4, 1.8, "g2")
	put_ell.call(7, cx + 6, 34.2, 3.4, 1.8, "g2")
	# cabeça e o topete
	put_ell.call(10, cx, 10.8, 5.8, 5.1, "g2")
	put_ell.call(10, cx, 13.2, 5.5, 3.3, "g2")
	put_ell.call(10, cx, 6.2, 2.4, 1.3, "g2")
	# orelhas CAÍDAS até o ombro, encostadas na lateral da cabeça
	for sd in [-1.0, 1.0]:
		var id := 11 if sd < 0.0 else 12
		put_cap.call(id, V(cx + sd * 2.4, 6.0), V(cx + sd * 5.4, 5.2), 1.5, 1.8, "g2")
		put_cap.call(id, V(cx + sd * 5.4, 5.2), V(cx + sd * 7.3, 8.6), 1.8, 2.0, "g2")
		put_cap.call(id, V(cx + sd * 7.3, 8.6), V(cx + sd * 7.7, 15.6), 2.0, 2.2, "g2")
		put_cap.call(id, V(cx + sd * 7.7, 15.6), V(cx + sd * 7.2, 19.8), 2.2, 1.5, "g2")
	# braços cruzados
	put_cap.call(14, V(cx + 6.6, 19.2), V(cx - 4.8, 22.8), 2.0, 1.8, "g2")
	put_ell.call(14, cx - 5.4, 22.8, 1.9, 1.7, "g2")
	put_cap.call(15, V(cx - 6.6, 19.8), V(cx + 5.4, 21.9), 2.2, 1.9, "g2")
	put_ell.call(15, cx + 6.0, 21.9, 1.9, 1.6, "g2")
	# volume (luz de cima/direita aqui; espelhada no fim = de cima/esquerda, como os lutadores)
	M.volume([5], ["g2"], PELO, 4.0, 0.0, 0.5)
	M.volume([6, 7], ["g2"], PELO, 2.6, -0.04, 0.55)
	M.volume([10], ["g2"], PELO, 3.2, 0.06, 0.5)
	M.volume([11, 12], ["g2"], PELO, 1.8, -0.14, 0.6)
	M.volume([14, 15], ["g2"], PELO, 1.8, 0.0, 0.6)
	# barriga e focinho claros, a dobra da orelha, o peito do pé
	for y in P.ch:
		for x in P.cw:
			var id: int = M.idat(x, y)
			var dx: float = x + 0.5 - cx
			if id == 5:
				var e := Vector2(dx / 4.8, (y + 0.5 - 27.6) / 5.4).length()
				if e < 1.0:
					P.put(x, y, "white" if e < 0.55 else "cream", 5)
			if id == 10:
				var e2 := Vector2(dx / 3.6, (y + 0.5 - 14.0) / 2.3).length()
				if e2 < 1.0:
					P.put(x, y, "white" if e2 < 0.6 else "cream", 10)
			if id in [11, 12]:
				var sd := -1.0 if id == 11 else 1.0
				if y >= 8 and y <= 17 and absf(x + 0.5 - (cx + sd * 6.3)) < 0.6 and M.cname(x, y) in PELO:
					P.put(x, y, "g3", id)
			if id == 7 and y >= 34:
				P.put(x, y, "g3", 7)
	# ROSTO (1 px conta): pálpebra pesada (tédio), olho escuro, nariz, dentinhos, canto da boca caído
	var rosto := {}
	for e in [[10, 11], [16, 17]]:
		rosto[Vector2i(e[0], 9)] = "d2"
		rosto[Vector2i(e[1], 9)] = "d2"
		rosto[Vector2i(e[0], 10)] = "ink"
		rosto[Vector2i(e[1], 10)] = "ink"
	for q in [[13, 12, "sk1"], [14, 12, "sk1"], [12, 14, "g0"], [15, 14, "g0"], [13, 14, "white"], [14, 14, "white"]]:
		rosto[Vector2i(q[0], q[1])] = q[2]
	for q in rosto:
		P.put(q.x, q.y, rosto[q], 10)
	var img: Image = P.finish()
	# bigodes curtos (1 px, sem contorno)
	for wk in [[V(9, 13), V(7, 12)], [V(18, 13), V(20, 12)]]:
		var a: Vector2 = wk[0]
		var e: Vector2 = wk[1]
		for i in 3:
			var q := a.lerp(e, float(i) / 2.0)
			fx(img, int(round(q.x)), int(round(q.y)), "white" if i < 2 else "g3")
	return flipped(img)

## Cadeira dobrável de beira de ringue (de frente, 16 px), com a sombra no chão. x0 = canto esquerdo, fl = chão.
func cadeira_ringue(im: Image, x0: int, fl: int) -> void:
	for y in range(fl - 1, fl + 2):
		for x in range(x0 - 3, x0 + 19):
			var e := Vector2((x - x0 - 7.5) / 11.0, (y - fl) / 1.8).length()
			if e <= 1.0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), -2))
	# pernas de trás (mais escuras) e encosto
	for yy in range(fl - 10, fl + 1):
		fx(im, x0 + 2, yy, "st0")
		fx(im, x0 + 13, yy, "st0")
	L.R(im, x0, fl - 27, 16, 12, "ink")
	L.R(im, x0 + 1, fl - 26, 14, 10, "r0")
	L.R(im, x0 + 1, fl - 26, 14, 1, "r1")
	L.R(im, x0 + 2, fl - 24, 12, 1, "r1")
	for yy in range(fl - 16, fl - 10):
		fx(im, x0 + 1, yy, "st1")
		fx(im, x0 + 14, yy, "st0")
	# assento
	L.R(im, x0 - 1, fl - 12, 18, 4, "ink")
	L.R(im, x0, fl - 11, 16, 1, "st3")
	L.R(im, x0, fl - 10, 16, 1, "st2")
	# pernas da frente
	for yy in range(fl - 8, fl + 1):
		fx(im, x0, yy, "ink")
		fx(im, x0 + 1, yy, "st2")
		fx(im, x0 + 14, yy, "st1")
		fx(im, x0 + 15, yy, "ink")
	L.R(im, x0 + 1, fl - 3, 14, 1, "st0")   # travessa

## O coelho sentado na cadeira: a coxa apoiada no assento, os pés na beira, sombra de contato no assento.
func coelho_na_cadeira(im: Image, x0: int, fl: int, coe: Image) -> void:
	cadeira_ringue(im, x0, fl)
	var rx := x0 + 8 - coe.get_width() / 2
	var ry := fl - 11 - 34
	# sombra do coelho no assento (dos dois lados das coxas)
	for x in range(x0, x0 + 16):
		var c := im.get_pixel(x, fl - 11)
		im.set_pixel(x, fl - 11, L.shade(c, -1))
		im.set_pixel(x, fl - 10, L.shade(im.get_pixel(x, fl - 10), -1))
	blit(im, coe, rx, ry)

# ================================================================================================ SEU NONATO
const NONATO_DEF := {"s": 1.1, "lean": 0.0, "head_d": Vector2(1, -1), "neck_k": 1.02, "shk": 1.18, "stance": [1, -2], "toes": false}

func build_nonato() -> Dictionary:
	var s := 1.1
	var sl := [[-0.2, -5.4, 3.8], [-0.1, -6.0, 4.4], [0.08, -5.6, 4.4], [0.3, -4.4, 3.8], [0.55, -5.2, 5.4],
		[0.75, -6.8, 6.8], [0.9, -6.8, 6.0], [1.0, -5.0, 4.4], [1.07, -3.4, 2.6]]
	var o := {"lu": 12.0 * s, "lf": 13.0 * s, "lt": 17.5 * s, "ls": 16.5 * s,
		"skin": ["b1", "st2", "st3"], "hair": ["st1", "white"], "brow": "white",
		"head_side": HEAD_NONATO, "head_anchor_side": Vector2i(8, 8),
		"faces_side": M.faces_of(HEAD_NONATO, Vector2i(10, 8), Vector2i(10, 13)), "head_legend_extra": NONATO_LEG,
		"top": "none", "shirt": K_TOP,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.64, "pants_add": 1.2,
		"shoes": ["ink", "d1", "d2", "cream", "ink"], "socks": "", "shoe_maps": M.bota_box(),
		"sock_on": true, "sock_ramp": K_SOCK,
		"glove": "couro", "glove_ramp": ["br0", "br1", "br2"],
		"sl_side": sl, "shoulder": 1.18, "hip_w": 0.9, "belly": 0.1,
		"arm_r": [3.2, 2.3, 2.6, 1.8], "leg_r": [4.0, 2.8, 2.7, 1.6]}
	return P.build(o)

func nonato_hooks(p: Dictionary) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# as duas pontas rasgadas da faixa de campeão caindo atrás do quadril
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln: float = ((ctx.top as Vector2) - hip).length()
		var knot := hip + dn * ln * 0.27 - fr * 5.0
		var down := -dn
		P.limb(26, knot, knot + down * 11.0 - fr * 2.6, 1.7, 1.3, ["r0", "r1", "r1"])
		P.limb(27, knot + fr * 0.6, knot + down * 8.0 - fr * 0.6, 1.6, 1.1, ["r0", "r1", "r2"])
		P.joint(26, 27, knot, 3.0)
		for q in [knot + down * 11.5 - fr * 2.6, knot + down * 8.5 - fr * 0.4]:
			P.put(int(q.x), int(q.y) + 1, "cream", 28)
			P.put(int(q.x) - 1, int(q.y) + 2, "g3", 28)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		var dn: Vector2 = ctx.dn
		# pele fria (aço-azul) com volume; braço e perna de trás um tom abaixo
		var src := ["b0", "b1", "st1", "st2", "st3", "white"]
		M.volume([P.NEAR_UP, P.NEAR_FORE], src, SKIN_NON, 2.6, 0.0, 0.6)
		M.volume([P.FAR_UP, P.FAR_FORE], src, SKIN_NON, 2.6, -0.24, 0.5)
		M.volume([P.NEAR_THIGH, P.NEAR_SHIN], src, SKIN_NON, 3.0, 0.0, 0.55)
		M.volume([P.FAR_THIGH, P.FAR_SHIN], src, SKIN_NON, 3.0, -0.24, 0.5)
		M.volume([P.TORSO], src, SKIN_NON, 4.5, 0.0, 0.6)
		# anatomia de velho forte: clavícula, peitoral caído, costelas, pelo branco ralo no peito, vinco das costas
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in SKIN_NON:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 8)
			var eb: int = M.to_bg(x, y, -fr, 8)
			if t > 0.92 and t < 0.97 and ef >= 1 and ef <= 5:
				return M.shift(nm, SKIN_NON, 1)
			if t > 0.56 and t < 0.62 and ef >= 1 and ef <= 5:
				return M.shift(nm, SKIN_NON, -1)
			if t > 0.34 and t < 0.54 and ef >= 2 and ef <= 5 and fposmod(t * 42.0, 3.2) < 0.7:
				return M.shift(nm, SKIN_NON, -1)
			if t > 0.62 and t < 0.86 and ef >= 1 and ef <= 4 and hashf(x, y, 21) < 0.16:
				return "white"
			if t > 0.5 and t < 0.85 and eb == 3:
				return M.shift(nm, SKIN_NON, -1)
			return null)
		M.antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false, SKIN_NON, false)
		# calção de cetim azul-marinho comprido, cós branco, listra branca do lado
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			return "white" if (x + y) % 3 != 0 else "g3")
		M.volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, CETIM, 4.0, -0.08, 0.7)
		M.volume([P.FAR_THIGH], K_SHORTS + ["ink"], CETIM, 3.5, -0.3, 0.5)
		listra(P.NEAR_THIGH, CETIM, "white", "g3")
		listra(P.FAR_THIGH, CETIM, "g3", "g2")
		# FAIXA DE CAMPEÃO na cintura: vermelho desbotado, frisos dourados, o medalhão na frente, um rasgo
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			if t < 0.19 or t > 0.37:
				return null
			var ef: int = M.to_bg(x, y, fr, 9)
			var eb: int = M.to_bg(x, y, -fr, 9)
			if t < 0.215 or t > 0.345:
				return "y0" if ef > 2 else "y1"
			if ef >= 2 and ef <= 4 and t > 0.24 and t < 0.32:
				return "y1" if ef == 3 else "y0"
			if eb >= 4 and eb <= 5 and t > 0.25 and t < 0.31:
				return "r0"                          # o rasgo (mostra o forro escuro)
			if ef <= 1:
				return "r2"
			if eb <= 2:
				return "r0"
			return "r1" if (x * 2 + y) % 7 != 0 else "r0")
		# bota alta preta com a meia branca dobrada por cima do cano
		M.volume([P.NEAR_SHIN], K_SOCK, BOTA, 2.5, 0.0, 0.55)
		M.volume([P.FAR_SHIN], K_SOCK, BOTA, 2.5, -0.15, 0.5)
		for id in [P.NEAR_SHIN, P.FAR_SHIN]:
			var dobra := []
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) != id or not M.cname(x, y) in BOTA:
						continue
					if not M.cname(x, y - 2) in BOTA or M.idat(x, y - 2) != id:
						dobra.append(Vector2i(x, y))
			for q in dobra:
				P.put(q.x, q.y, (("white" if (q.x + q.y) % 3 != 0 else "g3") if id == P.NEAR_SHIN else "g2"), id)
		# luva de tira: o cadarço amarrado no punho, a ponta caindo
		var hf: Vector2 = ctx.hf
		var elf: Vector2 = ctx.elf
		var d := (hf - elf).normalized()
		var cuff := hf - d * 4.2
		for q in [V(0, 0), V(1, 0), V(0, 1), V(1, 2), V(1, 3)]:
			P.put(int(cuff.x + q.x), int(cuff.y + q.y), "cream" if q.y < 2 else "g3", 63)
		M.juntas_grossas(4.0)
	return p

func nonato(p: Dictionary, tag: String, size := Vector2i(FW, FH), piv := PIV) -> Image:
	var b := build_nonato()
	M.cfg(size, piv)
	nonato_hooks(p)
	return P.fight_frame(b, p, tag, size, piv)

## Fantasma: contorno translúcido em 2 azuis (o lado da luz mais claro) e o halo frio em volta. brilho = a fase em que
## ele atravessa o soco (tudo 1 tom acima, meio transparente, halo maior).
func fantasma(src: Image, brilho := false) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var im: Image = src.duplicate()
	var ink: Color = L.col("ink")
	var solid := func(x: int, y: int) -> bool:
		return x >= 0 and y >= 0 and x < w and y < h and src.get_pixel(x, y).a > 0.0
	for y in h:
		for x in w:
			var c := src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var borda := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not solid.call(x + d.x, y + d.y):
					borda = true
			if borda and c == ink:
				# luz de cima/esquerda (imagem já virada): a borda de cima/esquerda clareia
				var lit: bool = not solid.call(x - 1, y) or not solid.call(x, y - 1)
				im.set_pixel(x, y, L.col("b2" if lit else "b1"))
			elif brilho:
				im.set_pixel(x, y, L.shade(c, 1))
			if brilho:
				var p2 := im.get_pixel(x, y)
				var fade := 0.72 - 0.25 * clampf(float(y - (h - 22)) / 22.0, 0.0, 1.0)
				im.set_pixel(x, y, Color(p2.r, p2.g, p2.b, fade))
	# halo
	var rings := [0.42, 0.2, 0.08] if not brilho else [0.62, 0.36, 0.18, 0.08]
	var dist := PackedInt32Array()
	dist.resize(w * h)
	dist.fill(99)
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				dist[y * w + x] = 0
	for k in rings.size():
		for y in h:
			for x in w:
				if dist[y * w + x] != 99:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var qx: int = x + d.x
					var qy: int = y + d.y
					if qx >= 0 and qy >= 0 and qx < w and qy < h and dist[qy * w + qx] == k:
						dist[y * w + x] = k + 1
						break
	for y in h:
		for x in w:
			var dd: int = dist[y * w + x]
			if dd >= 1 and dd <= rings.size():
				var a: float = rings[dd - 1]
				if bayer(x, y) > 0.85 and dd > 1:
					a *= 0.5
				var cc: Color = L.col("b3" if dd == 1 else "b2")
				im.set_pixel(x, y, Color(cc.r, cc.g, cc.b, a))
	return im

func nonato_guarda(brilho := false) -> Image:
	var p := tpose(NONATO_DEF, IDLE0)
	p["hf"] = V(26, -66)
	p["hb"] = V(14, -73)
	p["pf"] = V(-0.2, 1.0)
	return fantasma(flipped(nonato(p, "Nonato guarda")), brilho)

func nonato_momento() -> Image:
	var p := {"hip": V(-1, -40), "top": V(5, -66), "head": V(12, -75), "hrot": 12.0, "sf": V(6, -63), "sb": V(2, -64),
		"hf": V(15, -46), "hb": V(-8, -45), "pf": V(-0.6, 1.0), "pb": V(-1.0, 0.2), "toef": V(13, -1), "toeb": V(-9, -1),
		"kf": V(1.0, 0.0), "kb": V(1.0, 0.0), "face": "normal"}
	return fantasma(flipped(nonato(p, "Nonato momento", Vector2i(MOM_W, MOM_H), MOM_PIV)), false)

# ================================================================================================ cenários das cenas
func player_idle() -> Image:
	return P.load_png(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, PFW, PFH))

func opp_idle(oid: String) -> Image:
	return P.load_png(R + "assets/sprites/opponents/%s/%s_idle.png" % [oid, oid]).get_region(Rect2i(0, 0, PFW, PFH))

## Cena do Magno: a arena mundial à noite e o lençol; o COELHO assiste sentado na fileira de cadeiras da beira do
## ringue (fora das cordas, do lado direito), entre duas cadeiras vazias.
func cena_magno(mom: Image, coe: Image) -> Image:
	var ar: Image = P.load_png(R + "assets/sprites/fight/arena_mundial_dark_bg.png")
	var crop: Image = ar.get_region(Rect2i(300, 112, 340, 232))
	var FLOOR := 206
	# sombra no chão do ringue e o mágico
	for y in range(FLOOR - 2, FLOOR + 3):
		for x in range(120 - 22, 120 + 23):
			var e := Vector2((x - 120) / 22.0, (y - FLOOR) / 2.5).length()
			if e <= 1.0 and (x + y) % 2 == 0:
				crop.set_pixel(x, y, L.shade(crop.get_pixel(x, y), -2))
	blit(crop, mom, 120 - (MOM_W - int(MOM_PIV.x)), FLOOR - int(MOM_PIV.y))
	# fileira da beira do ringue: vazia, o coelho, vazia
	var fl := CHAO_FORA
	cadeira_ringue(crop, 262, fl)
	coelho_na_cadeira(crop, 282, fl, coe)
	cadeira_ringue(crop, 302, fl)
	return crop

## Cena do Nonato: o ginásio que ninguém mostra no mapa. Luzes do telhado acendendo uma por uma (a última ainda
## apagada), a fileira de cadeiras de madeira vazias com os assentos batendo (as palmas).
func cena_nonato(mom: Image) -> Image:
	var W := 250
	var H := 160
	var im := painel(W, H, "d1")
	var FLOOR := 142
	# parede de tábua
	for y in range(14, FLOOR - 18):
		for x in W:
			var c := "d1"
			if x % 11 == 0:
				c = "ink"
			elif x % 11 == 1:
				c = "d2"
			if (x % 11) == 5 and hashf(x / 11, y / 3, 4) < 0.35:
				c = "d2"
			im.set_pixel(x, y, L.col(c))
	# rodapé
	for y in range(FLOOR - 18, FLOOR - 15):
		for x in W:
			im.set_pixel(x, y, L.col("br0" if y == FLOOR - 18 else "ink"))
	# telhado: tesoura de madeira
	L.R(im, 0, 0, W, 14, "ink")
	for x in W:
		fx(im, x, 12, "br0")
		fx(im, x, 13, "br1")
	for k in 6:
		var x0 := k * 60
		L.line(im, x0, 12, x0 + 30, 2, "br0")
		L.line(im, x0 + 30, 2, x0 + 60, 12, "br0")
	# faixa velha na parede
	L.R(im, 62, 22, 116, 13, "r0")
	L.R(im, 62, 34, 116, 1, "ink")
	L.text_center(im, "GINÁSIO DA RUA 9", 120, 25, "cream", 1)
	for x in range(62, 178):
		if hashf(x, 3, 9) < 0.12:
			fx(im, x, 22 + int(hashf(x, 1, 2) * 12.0), "r1")
	# cadeiras de madeira vazias, de frente, em fileira (assento batendo = palmas)
	var chairs_y := FLOOR - 12
	for k in 12:
		var x := 2 + k * 21
		var up: bool = k % 3 != 1
		cadeira(im, x, chairs_y, up, k)
	# chão de tábua corrida
	for y in range(FLOOR - 15, H):
		for x in W:
			var c := "br1"
			if (y - FLOOR) % 5 == 0:
				c = "br0"
			elif (x + (y / 5) * 17) % 37 == 0:
				c = "br0"
			elif y < FLOOR - 8:
				c = "br0" if (x + y) % 2 == 0 else "br1"
			if y >= FLOOR - 15 and y < FLOOR - 13 and c != "br0":
				c = "br0"
			im.set_pixel(x, y, L.col(c))
	for k in 12:
		var x := 2 + k * 21
		pernas_cadeira(im, x, chairs_y)
	# lâmpadas penduradas: 3 acesas, a 4ª ainda apagando/acendendo
	var lamps := [[30, true], [92, true], [158, true], [226, false]]
	for lp in lamps:
		lampada(im, lp[0], lp[1], FLOOR)
	# brilho frio no chão embaixo dele
	var nx := 120
	for y in range(FLOOR - 6, FLOOR + 8):
		for x in range(nx - 34, nx + 35):
			var e := Vector2((x - nx) / 34.0, (y - FLOOR) / 6.0).length()
			if e <= 1.0:
				fx(im, x, y, "b2", 0.32 * (1.0 - e) + (0.12 if bayer(x, y) > 0.5 else 0.0) * (1.0 - e))
	blit(im, mom, nx - (MOM_W - int(MOM_PIV.x)), FLOOR - int(MOM_PIV.y))
	return im

func cadeira(im: Image, x: int, y: int, up: bool, k: int) -> void:
	# encosto (2 ripas) e as hastes
	for yy in range(y - 26, y - 13):
		fx(im, x, yy, "ink")
		fx(im, x + 13, yy, "ink")
		fx(im, x + 1, yy, "br2")
		fx(im, x + 12, yy, "br1")
	for r in [y - 25, y - 19]:
		L.R(im, x, r - 1, 14, 6, "ink")
		L.R(im, x + 1, r, 12, 4, "br2")
		L.R(im, x + 1, r, 12, 1, "br3")
		L.R(im, x + 1, r + 3, 12, 1, "br1")
	if up:
		# assento levantado (batendo): de pé, colado no encosto, com o risco de movimento
		L.R(im, x + 1, y - 13, 12, 7, "ink")
		L.R(im, x + 2, y - 12, 10, 5, "br1")
		L.R(im, x + 2, y - 12, 10, 1, "br2")
		var cs := ["y2", "cream"]
		for s in [-1, 1]:
			var bx := x + (-3 if s < 0 else 16)
			fx(im, bx, y - 15, cs[0])
			fx(im, bx + s, y - 17, cs[1])
			fx(im, bx, y - 11, cs[0])
			fx(im, bx + s, y - 9, cs[1])
	else:
		# assento abaixado (acabou de bater)
		L.R(im, x - 1, y - 9, 16, 4, "ink")
		L.R(im, x, y - 8, 14, 2, "br3")
		fx(im, x + 6, y - 12, "cream")
		fx(im, x + 8, y - 13, "cream")

func pernas_cadeira(im: Image, x: int, y: int) -> void:
	for yy in range(y - 6, y + 2):
		fx(im, x + 1, yy, "ink")
		fx(im, x + 12, yy, "ink")
		fx(im, x + 2, yy, "br1")
		fx(im, x + 11, yy, "br0")

func lampada(im: Image, x: int, acesa: bool, floor_y: int) -> void:
	for yy in range(2, 18):
		fx(im, x, yy, "d2")
	# cúpula de lata
	for j in 5:
		for i in range(-2 - j, 3 + j):
			fx(im, x + i, 18 + j, "g1" if i < 0 else "g2")
	L.R(im, x - 7, 22, 15, 1, "ink")
	fx(im, x, 23, "y2" if acesa else "g1")
	fx(im, x - 1, 23, "y1" if acesa else "d2")
	fx(im, x + 1, 23, "y1" if acesa else "d2")
	if not acesa:
		# piscando: só o filamento
		fx(im, x, 24, "y0")
		return
	# cone de luz
	for y in range(24, floor_y + 2):
		var k := float(y - 24) / float(floor_y - 24)
		var half := 4.0 + k * 30.0
		for xx in range(int(x - half), int(x + half) + 1):
			var e := absf(xx - x) / half
			var a := 0.16 * (1.0 - e * e) * (1.0 - k * 0.4)
			if bayer(xx, y) < 0.35:
				a *= 0.6
			fx(im, xx, y, "y2", a)
	for y in range(floor_y - 4, floor_y + 6):
		for xx in range(x - 30, x + 31):
			var e := Vector2((xx - x) / 30.0, (y - floor_y) / 5.0).length()
			if e < 1.0:
				fx(im, xx, y, "y1", 0.2 * (1.0 - e))

# ================================================================================================ prancha
func cartao(fr: Image, pvx: int, pvy: int, w: int, h: int, floor_y: int) -> Image:
	var bg := painel(w, h)
	L.R(bg, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	bg.blend_rect(fr, Rect2i(Vector2i.ZERO, fr.get_size()), Vector2i(w / 2 - pvx, floor_y - pvy))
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

func zoom(im: Image, k: int, bgc := "b0") -> Image:
	var bb := bbox(im).grow(3)
	var zz := painel(bb.size.x, bb.size.y, bgc)
	zz.blend_rect(im, bb, Vector2i.ZERO)
	return P.scaled(zz, k)

func cabeca_zoom(rows: Array, leg: Dictionary, k: int, hat := false) -> Image:
	P.canvas(18, 30)
	P.pmap(40, rows, leg, Vector2(8, 18), Vector2i(7, 7) if rows == HEAD_MAGNO else Vector2i(8, 8))
	if hat:
		P.pmap(41, HAT, HAT_LEG, Vector2(8, 14), Vector2i(7, 10))
	var im: Image = P.finish()
	return zoom(flipped(im), k)

func prancha(fr: Dictionary) -> Image:
	var W := 2240
	var H := 4200
	var im := painel(W, H, "d1")
	titulo(im, "10A - AMOSTRA: MAGNO SUMIÇO (O MÁGICO DA PONTE) E SEU NONATO (O CAMPEÃO DE 1961) - PARA O DONO APROVAR", 14, 10, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_fase10a.gd) NO MESMO PROCESSO DO BENTO APROVADO: ESQUELETO NO RIG COMUM, VOLUME POR CAMPO DE DISTÂNCIA COM A LUZ ÚNICA, ROUPA E ANATOMIA POR CIMA; CABEÇAS, CARTOLA E O ROSTO DO COELHO À MÃO. VIRADOS PARA A ESQUERDA. NADA EM ASSETS NEM NO MANIFEST.", 14, 40, "g3", 1)
	var y := 62
	var cw := 120
	var chh := 116
	var floor_y := 110
	# 1. lado a lado em 3x
	titulo(im, "1. EM 3X, MESMO CHÃO: LUTADOR PADRÃO / BENTO (REFERÊNCIA) / MAGNO GUARDA / MAGNO AVISO (A CARTOLA TREME) / NONATO GUARDA / NONATO BRILHANTE", 14, y, 2)
	y += 26
	var cards := [
		[player_idle(), PPIV.x, PPIV.y, "LUTADOR (PADRÃO)"],
		[opp_idle("opp_mun_champ"), PPIV.x, PPIV.y, "BENTO (REFERÊNCIA)"],
		[fr.mg, PIV_FLIPX, int(PIV.y), "MAGNO: GUARDA"],
		[fr.ma, PIV_FLIPX, int(PIV.y), "MAGNO: AVISO"],
		[fr.ng, PIV_FLIPX, int(PIV.y), "NONATO: GUARDA"],
		[fr.nb, PIV_FLIPX, int(PIV.y), "NONATO: BRILHANTE"],
	]
	var x := 14
	for c in cards:
		var card := cartao(c[0], c[1], c[2], cw, chh, floor_y)
		var s3: Image = P.scaled(card, 3)
		blit(im, s3, x, y)
		for k2 in range(0, 11):
			var ry := y + (floor_y - k2 * 10) * 3
			if ry > y:
				L.R(im, x, ry, 6 if k2 % 5 == 0 else 3, 3, "g1")
		L.text(im, c[3], x + 6, y + 6, "white", 2, "ink")
		L.text(im, "%d PX" % altura(c[0], c[2]), x + 6, y + chh * 3 - 22, "y1", 2, "ink")
		x += s3.get_width() + 10
	y += chh * 3 + 16
	# 2. 1x e silhuetas
	titulo(im, "2. EM 1X (TAMANHO REAL) E A SILHUETA (TEM QUE LER SÓ PELO CONTORNO)", 14, y, 2)
	y += 26
	x = 14
	for c in cards:
		blit(im, cartao(c[0], c[1], c[2], cw, chh, floor_y), x, y)
		x += cw + 6
	x += 20
	for c in cards:
		var sc := painel(cw, chh, "cream")
		var f: Image = c[0]
		sc.blend_rect(silhueta(f), Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(cw / 2 - int(c[1]), floor_y - int(c[2])))
		blit(im, sc, x, y)
		x += cw + 6
	y += chh + 20
	# 3. momento do Magno
	titulo(im, "3. MOMENTO DO MAGNO (3X): TIRA O LENÇOL DA CARTOLA PARA COBRIR O RINGUE. O COELHO ASSISTE SENTADO NA CADEIRA DA BEIRA DO RINGUE, DE BRAÇOS CRUZADOS", 14, y, 2)
	y += 26
	var cm := cena_magno(fr.mm, fr.co)
	var cm3: Image = P.scaled(cm, 3)
	blit(im, cm3, 14, y)
	var dx := 14 + cm3.get_width() + 16
	L.text(im, "O COELHO NA CADEIRA (6X)", dx, y, "white", 2, "ink")
	var cc := painel(40, 54)
	L.R(cc, 0, 49, 40, 5, "d1")
	coelho_na_cadeira(cc, 12, 49, fr.co)
	var co6: Image = P.scaled(cc, 6)
	blit(im, co6, dx, y + 22)
	var lx := dx + maxi(co6.get_width(), L.text_w("O COELHO NA CADEIRA (6X)", 2)) + 24
	L.text(im, "LADO A LADO EM 3X", lx, y, "white", 2, "ink")
	var lado := painel(150, 120)
	L.R(lado, 0, 111, 150, 9, "d1")
	var mgf: Image = fr.mg
	lado.blend_rect(mgf, Rect2i(Vector2i.ZERO, mgf.get_size()), Vector2i(40 - PIV_FLIPX, 110 - int(PIV.y)))
	coelho_na_cadeira(lado, 98, 110, fr.co)
	blit(im, P.scaled(lado, 3), lx, y + 22)
	y += maxi(cm3.get_height(), co6.get_height() + 22) + 20
	# 4. momento do Nonato
	titulo(im, "4. MOMENTO DO NONATO (3X): O GINÁSIO QUE NINGUÉM MOSTRA NO MAPA. AS LUZES ACENDEM UMA POR UMA, AS CADEIRAS VAZIAS APLAUDEM (O ASSENTO BATE)", 14, y, 2)
	y += 26
	var cn := cena_nonato(fr.nm)
	var cn3: Image = P.scaled(cn, 3)
	blit(im, cn3, 14, y)
	var ex := 14 + cn3.get_width() + 16
	L.text(im, "NONATO SOLTO (4X)", ex, y, "white", 2, "ink")
	var nm4 := zoom(fr.nm, 4)
	blit(im, nm4, ex, y + 22)
	y += maxi(cn3.get_height(), nm4.get_height() + 22) + 20
	# 5. acabamento ampliado
	titulo(im, "5. ACABAMENTO AMPLIADO: MAGNO EM GUARDA (6X), NONATO EM GUARDA (6X), ROSTOS (8X)", 14, y, 2)
	y += 26
	var zx := 14
	var zh := 0
	for zi in [fr.mg, fr.ng]:
		var z6 := zoom(zi, 6)
		blit(im, z6, zx, y)
		zx += z6.get_width() + 16
		zh = maxi(zh, z6.get_height())
	var hz := [[cabeca_zoom(HEAD_MAGNO, MAGNO_LEG, 8, true), "MAGNO"], [cabeca_zoom(HEAD_MAGNO, MAGNO_LEG, 8), "SEM CARTOLA"],
		[cabeca_zoom(HEAD_NONATO, NONATO_LEG, 8), "NONATO"]]
	var hy := y
	for h2 in hz:
		var hi: Image = h2[0]
		if zx + hi.get_width() > W - 10:
			zx = 14 + zoom(fr.mg, 6).get_width() + zoom(fr.ng, 6).get_width() + 32
			hy += 300
		blit(im, hi, zx, hy)
		L.text(im, h2[1], zx + 4, hy + hi.get_height() + 4, "white", 2, "ink")
		zx += hi.get_width() + 14
	y += zh + 20
	# 6. notas
	titulo(im, "6. O QUE CADA UM MOSTRA", 14, y, 2)
	y += 26
	var notas := [
		"MAGNO SUMIÇO: MAGRO E ALTO (O MAIS COMPRIDO DO ELENCO, PERNA LONGA), RETO, NA PONTA DOS PÉS, QUEIXO ERGUIDO. CABELO DE BRILHANTINA COM A TÊMPORA GRISALHA, SOBRANCELHA ARQUEADA, NARIZ FINO, BIGODINHO DE LÁPIS, QUEIXO COMPRIDO. CARTOLA COM A FAIXA ROXA E A ESTRELA. CASACA PRETA DE CAUDA COM O FORRO ROXO VIRADO NA BORDA E AS ESTRELAS BORDADAS, PEITILHO BRANCO COM BOTÕES, LAPELA DE CETIM, GRAVATA-BORBOLETA E FAIXA DE CINTURA ROXAS, CALÇA DE SMOKING COM A LISTRA DE CETIM, SAPATO DE VERNIZ, O PUNHO DA CAMISA APARECENDO, LUVAS BRANCAS COM OS TRÊS ANÉIS DE OURO POR CIMA.",
		"AVISO (A MECÂNICA): 1 S ANTES DE SUMIR A CARTOLA SOBE E TREME (RISQUINHOS AMARELOS); QUEM VÊ, BATE NA VOLTA. MOMENTO: A CARTOLA DE BOCA PARA CIMA NA MÃO ERGUIDA, O LENÇOL SAINDO EM ARCO PARA COBRIR O RINGUE, A CAUDA DA CASACA BALANÇANDO, FUMACINHA NOS PÉS.",
		"O COELHO: CINZA, ORELHAS CAÍDAS ATÉ O OMBRO, BARRIGA E FOCINHO CLAROS, PÉS COMPRIDOS, BRAÇOS CRUZADOS, PÁLPEBRA PESADA PELA METADE (TÉDIO DE QUEM JÁ VIU), DENTINHOS, BIGODES. %d PX SENTADO: GRANDE PARA UM COELHO, MAS MENOR QUE UMA PESSOA (VER O LADO A LADO). FICA SENTADO DE VERDADE NA FILEIRA DE CADEIRAS DA BEIRA DO RINGUE, COM SOMBRA NO ASSENTO E NO CHÃO, ENTRE CADEIRAS VAZIAS: NINGUÉM EXPLICA O COELHO." % altura(fr.co, (fr.co as Image).get_height() - 1) + "",
		"SEU NONATO: VELHO FORTE E MAGRO, OMBRO LARGO E CINTURA FINA, RETO COMO SE LUTAVA EM 1961: GUARDA ALTA À MODA ANTIGA, O BRAÇO DA FRENTE ESTICADO MEDINDO, O PUNHO DE TRÁS NO QUEIXO. CABELO RALO PENTEADO, TESTA ALTA COM RUGAS, SOBRANCELHA E BIGODE FINOS BRANCOS, QUEIXO QUADRADO. PELE FRIA (AÇO-AZUL), CONTORNO TRANSLÚCIDO EM 2 AZUIS (MAIS CLARO DO LADO DA LUZ) E O HALO FRIO. CALÇÃO DE CETIM AZUL-MARINHO COMPRIDO COM A LISTRA BRANCA, FAIXA DE CAMPEÃO VERMELHA DESBOTADA COM FRISO E MEDALHÃO DOURADOS, RASGADA (AS PONTAS CAEM ATRÁS), LUVAS DE COURO MARROM COM O CADARÇO AMARRADO NO PUNHO, BOTA ALTA COM A MEIA BRANCA DOBRADA.",
		"BRILHANTE (A MECÂNICA): QUANDO BRILHA ELE FICA MEIO TRANSPARENTE, 1 TOM MAIS CLARO, O HALO CRESCE E OS PÉS SOMEM UM POUCO; O SOCO ATRAVESSA. QUANDO APAGA (GUARDA SÓLIDA) É A HORA DE BATER. FANTASMA NO ESTILO DO JOGO: SEM SANGUE, SEM ROSTO DE SUSTO; É UM VELHO EDUCADO QUE SÓ QUER UMA LUTA PONTUAL. MOMENTO: FAZ A MESURA À MODA ANTIGA (UMA LUVA NA FAIXA, A OUTRA NAS COSTAS) PARA AS CADEIRAS QUE APLAUDEM, EMBAIXO DAS LUZES QUE ACABARAM DE ACENDER.",
		"HOMENAGEM SÓ PELO TIPO (MÁGICO DE CASSINO; PUGILISTA DE FOTO ANTIGA). NENHUM NOME, ROSTO OU FIGURINO DE PESSOA REAL.",
		"ESCALA: LUTADOR %d PX; BENTO %d PX; MAGNO %d PX (COM A CARTOLA); NONATO %d PX. QUADRO DE TRABALHO 128X136 / PIVÔ (64,130); A GUARDA CABE NO QUADRO DE LUTA 112X104 / PIVÔ (56,98)." % [altura(player_idle(), PPIV.y), altura(opp_idle("opp_mun_champ"), PPIV.y), altura(fr.mg, int(PIV.y)), altura(fr.ng, int(PIV.y))],
		"AINDA PEDE PIXEL ARTIST HUMANO: OS ROSTOS EM 1X (CADA PIXEL CONTA), O PANO SOLTO (LENÇOL, CAUDA DA CASACA, PONTAS DA FAIXA) QUANDO VIRAR ANIMAÇÃO, E O ROSTO DO COELHO NAS POSES QUE NÃO SEJAM ESSA.",
	]
	for n in notas:
		y = _wrap(im, n, 14, y, W - 40, 2)
		y += 8
	y += 10
	return im.get_region(Rect2i(0, 0, W, y))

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
	for pair in [["MAGNO", HEAD_MAGNO], ["NONATO", HEAD_NONATO], ["HAT", HAT]]:
		var w0 := (pair[1][0] as String).length()
		for i in (pair[1] as Array).size():
			if (pair[1][i] as String).length() != w0:
				print("AVISO %s linha %d tem %d colunas (esperado %d)" % [pair[0], i, (pair[1][i] as String).length(), w0])
	var fr := {}
	fr["mg"] = magno_guarda(false)
	fr["ma"] = magno_guarda(true)
	fr["mm"] = magno_momento()
	fr["ng"] = nonato_guarda(false)
	fr["nb"] = nonato_guarda(true)
	fr["nm"] = nonato_momento()
	fr["co"] = coelho()
	for nm in ["mg", "ma", "mm", "ng", "nm"]:
		var im3: Image = fr[nm]
		var sobra := {}
		for yy in im3.get_height():
			for xx in im3.get_width():
				var c: String = M.cn(im3.get_pixel(xx, yy))
				if c in K_SHORTS + K_SOCK + [K_BAND, "f0"] or (c in K_TOP and nm.begins_with("n")):
					sobra[c] = true
		if not sobra.is_empty():
			print("AVISO %s: cor-chave sobrando %s" % [nm, sobra.keys()])
	DirAccess.make_dir_recursive_absolute(out + "docs/arte/mockups/")
	prancha(fr).save_png(out + "docs/arte/mockups/fase10a_amostra.png")
	for k in ["mg", "ng"]:
		var bb := bbox(fr[k])
		print("%s: altura %d px, caixa x %d..%d y %d..%d" % [k, int(PIV.y) - bb.position.y + 1, bb.position.x, bb.end.x - 1, bb.position.y, bb.end.y - 1])
	if conferir:
		for k in fr:
			zoom(fr[k], 8).save_png(out + "zoom8_%s.png" % k)
		P.scaled(cena_magno(fr.mm, fr.co), 3).save_png(out + "cena_magno3.png")
		P.scaled(cena_nonato(fr.nm), 3).save_png(out + "cena_nonato3.png")
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out)
	quit()
