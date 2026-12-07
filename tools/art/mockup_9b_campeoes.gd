extends SceneTree
## 9b (Artista de Personagens): MOCKUP das 3 propostas de CAMPEÃO MUNDIAL (docs/fases/fase9b-conceito.md), para o dono
## escolher. Só mockup: NÃO gera folha de jogo, NÃO mexe no manifest.
##   A  Ladislau Prumo, "O Poste"     : muito alto e reto, ombros estreitos, camiseta chumbo, fita zebrada na cintura.
##                                      Momento: o estádio apaga e só um facho de "lâmpada de rua" fica nele.
##   B  Genésio Escala, "O Mesmo Cara": magro, bronzeado, sorriso de quem já te viu, jaqueta de couro com remendos de
##                                      bandeiras inventadas, mala velha. Momento: carimbo de passaporte na tela.
##   C  Cirilo Traço, "A Massa"       : largo, mãos enormes de lona com pó branco, bigode de gesso, macacão cortado,
##                                      capacete pendurado. Momento: nuvem de pó de cimento, o ringue fica cinza.
## Corpo no rig comum (personagem_lib.gd), cabeças desenhadas à mão como dados, adereços por ganchos de pose.
## Quadro 112x128, pivô (56,122): a guarda cabe no contrato de luta 112x104 / pivô (56,98) (o Poste tem 98 px: sobra 1 px em cima).
## Desenhado virado para a DIREITA e espelhado (adversário olha para a esquerda), como no jogo.
## Arena: a da Liga Nacional (assets/sprites/fight/arena_nacional_bg.png) como PROVISÓRIA; o Estádio das Mil
## Bandeiras é cenário do Diretor de Arte.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/mockup_9b_campeoes.gd -- <repo>
## Grava: docs/arte/mockups/fase9b_campeoes.png, fase9b_campeao_A.png, _B.png, _C.png.

const FW := 112
const FH := 128
const PIV := Vector2(56, 122)
const PIV_FLIPX := 55
const PFW := 112
const PFH := 104
const PPIV := Vector2i(56, 98)
const FLOOR_Y := 318              # chão da arena (pés)
const POS_J := 296                # x do pivô do lutador na arena
const POS_O := 350                # x do pivô do adversário
const CROP := Rect2i(188, 178, 270, 150)

var L
var P
var R := ""
var _ctx := {}                    # âncoras do último quadro (para FX)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ calçados (dados)
## Bota de trabalho (Massa): cano alto, bico largo. Mesmo formato de âncora do rig.
const BOTA_FLAT := ["..DMw......", ".DMMw......", ".DMMw......", ".DMMwL.....", ".DMMMwL....", "DMMMMMMLL..", "DMMMMMMMMMD", "ccccccccccc"]
const BOTA_BALL := [".DMw.......", ".DMMw......", ".DMMwL.....", "..DMMwL....", "..DDMMMML..", "....DMMMMMD", ".....cccccc"]
## Bota de boxe antiga, cano médio, cadarço (Poste).
const BOXE_FLAT := ["..DMw.....", ".DMwM.....", ".DMMw.....", ".DMwML....", "DMMMMMLL..", "DMMMMMMMMD", "cccccccccc"]
const BOXE_BALL := [".DMw......", ".DMwM.....", "..DMwML...", "..DMMMMLL.", "...DDMMMMD", ".....ccccc"]

func shoes_of(flat: Array, ball: Array, tf: Vector2i, af: Vector2i, tb: Vector2i, ab: Vector2i) -> Dictionary:
	return {"flat": {"rows": flat, "toe": tf, "ankle": af, "ang": 0.0},
		"ball": {"rows": ball, "toe": tb, "ankle": ab, "ang": 0.0},
		"up": {"rows": flat, "toe": tf, "ankle": af, "ang": -90.0}}

# ================================================================================================ cabeças (dados)
## A, O POSTE: senhor de uns 60, rosto comprido e estreito, cabelo grisalho cortado reto em cima (o "topo do poste"),
## orelha grande, olho fundo sob a sobrancelha reta, nariz comprido, boca em linha reta, queixo comprido. 14x16, âncora (7,8).
const HEAD_A := [
	"..HHHHHHHHh...",
	".HHhhhhhhhhh..",
	".HHHHHHHHssl..",
	".HHHHHsssssl..",
	".HHHHssbbbbl..",
	".HHEEssssesl..",
	".HHEsEsssssl..",
	".HHEEsssssll..",
	".HHHsssssssss.",
	"..HSssssssss..",
	"..HSssssssl...",
	"...SsssxxxS...",
	"...SSssssss...",
	"....SSsssss...",
	".....SSSSs....",
]
## B, O MESMO CARA: cabelo preto penteado para trás com topete, óculos escuros de aviador no alto da testa (G/g),
## olho apertado de quem lembra de você, bigodinho (o), sorriso largo de dentes (T) com um dente de ouro (Y). 14x15, âncora (7,7).
const HEAD_B := [
	"...HHHHHHh....",
	"..HHhhhhhhH...",
	".HHHHHHhhhHHh.",
	"HHHHHHHHHHHHh.",
	"HHHHHHGGgggG..",
	"HHHHHHssbbbl..",
	"HHHEEssssxel..",
	"HHHEsEsssssl..",
	".HHEEssssssll.",
	".HHHsssssssss.",
	"..HSssssooooo.",
	"..HSsssxTTYTx.",
	"...SSsssxxxs..",
	"....SSsssss...",
	".....SSSss....",
]
## C, A MASSA: cabeça larga e baixa, cabelo grisalho empoeirado (h = pó), sobrancelha grossa branca de gesso (W),
## nariz largo, BIGODÃO de gesso caído (W/w), queixo quadrado. 15x15, âncora (7,7).
const HEAD_C := [
	"....HHHHHH.....",
	"..HHhhHhhhHH...",
	".HHhHhhhhhhHH..",
	".HHHHHHHHHHHHl.",
	"HHHHHHHHsssll..",
	"HHHHHHHWWWWWl..",
	"HHHEEsssssesl..",
	"HHHEsEssssssl..",
	"HHHEEssssssllS.",
	".HHHsssssssssl.",
	".HHSsssWWWWWWW.",
	"..SSssWWwwWWWw.",
	"..SSssssxxxss..",
	"..SSSssssssss..",
	"...SSSSsssss...",
]

# ================================================================================================ primitivas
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
			P.put(x, y, col, id)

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

## Pinta só sobre os pixels de um id: fn(x, y, cor_atual) -> cor ou null.
func over_id(id: int, fn: Callable) -> void:
	for y in P.ch:
		for x in P.cw:
			if P.ids[y * P.cw + x] != id:
				continue
			var c = fn.call(x, y, P.img.get_pixel(x, y))
			if c != null:
				P.put(x, y, c, id)

## Coordenadas do tronco: t (0 quadril .. 1 pescoço) e s (para a frente) de um pixel.
func tcoord(x: int, y: int, ctx: Dictionary) -> Vector2:
	var hip: Vector2 = ctx.hip
	var top: Vector2 = ctx.top
	var ln := (top - hip).length()
	var q := Vector2(x + 0.5, y + 0.5) - hip
	return Vector2(q.dot(ctx.dn) / ln, q.dot(ctx.fr))

func is_col(c: Color, names: Array) -> bool:
	for n in names:
		if c.is_equal_approx(L.col(n)):
			return true
	return false

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[y % 4][x % 4]) + 0.5) / 16.0

func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

# ================================================================================================ A: O POSTE
func build_a() -> Dictionary:
	var o := {"lu": 15.0, "lf": 16.0, "lt": 23.0, "ls": 22.0,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["g1", "g2"], "brow": "g0",
		"head_side": HEAD_A, "head_anchor_side": Vector2i(7, 8), "faces_side": {}, "head_legend_extra": {},
		"top": "tshirt", "sleeve_t": 0.5, "shirt": ["st0", "st1", "st2"], "trim": "st0",
		"bottom": "shorts", "shorts": ["d1", "d2", "g0"], "band": "d2", "shorts_t": 0.4,
		"shoes": ["d1", "d2", "g0", "g2", "ink"], "socks": "g2",
		"shoe_maps": shoes_of(BOXE_FLAT, BOXE_BALL, Vector2i(9, 6), Vector2i(3, 2), Vector2i(9, 5), Vector2i(2, 1)),
		"glove": "couro", "glove_ramp": ["br0", "br1", "br2"],
		"shoulder": 0.82, "hip_w": 0.9, "belly": 0.0,
		"arm_r": [2.9, 2.1, 2.3, 1.7], "leg_r": [3.9, 2.8, 2.5, 1.6]}
	return P.build(o)

## Fita de sinalização zebrada (amarelo/preto) amarrada na cintura, nó atrás com as duas pontas caídas.
func a_hooks(p: Dictionary) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_ctx = ctx
		over_id(P.TORSO, func(x: int, y: int, c: Color):
			var ts := tcoord(x, y, ctx)
			if ts.x > 0.2 and ts.x < 0.31:
				return "y1" if (x + y) % 4 < 2 else "d1"
			return null)
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := ((ctx.top as Vector2) - hip).length()
		var knot: Vector2 = hip + dn * ln * 0.25 - fr * 4.5
		P.put(int(knot.x) - 1, int(knot.y), "y0", 31)
		P.put(int(knot.x) - 1, int(knot.y) + 1, "y1", 31)
		var tails := [[V(-3, 7), "y1"], [V(-1, 9), "y0"]]
		for tl in tails:
			var e: Vector2 = knot + (tl[0] as Vector2)
			wire(31, knot + V(-1, 1), e, 1.0, tl[1])
			P.put(int(e.x), int(e.y), "d1", 31)
	return p

func frames_a() -> Dictionary:
	var b := build_a()
	var out := {}
	# guarda: coluna reta, base estreita, mão da frente estendida (mede a distância), a de trás no queixo
	var g := a_hooks({"hip": V(0, -48), "top": V(1, -78), "head": V(3, -88), "toef": V(13, -1), "toeb": V(-6, -1),
		"hf": V(31, -71), "hb": V(12, -73), "pf": V(0.2, 1.0), "pb": V(0.3, 1.0), "gkf": "side", "gkb": "up"})
	out["guard"] = P.fight_frame(b, g, "A guarda", Vector2i(FW, FH), PIV)
	# golpe: direto de trás, comprido como uma vara; o corpo NÃO anda (só gira o ombro e sobe o calcanhar)
	var s := a_hooks({"hip": V(1, -48), "top": V(4, -78), "head": V(6, -88), "toef": V(13, -1), "toeb": V(-6, -1),
		"shoeb": "ball", "tw": 1.6, "sb": V(6, -76), "sf": V(4, -75),
		"hf": V(13, -76), "hb": V(36, -77), "pf": V(0.3, 1.0), "pb": V(0.0, 1.0), "gkf": "up", "gkb": "side"})
	out["hit"] = P.fight_frame(b, s, "A direto", Vector2i(FW, FH), PIV)
	return out

# ================================================================================================ B: O MESMO CARA
func build_b() -> Dictionary:
	var o := {"lu": 12.5, "lf": 13.5, "lt": 18.0, "ls": 17.0,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["d1", "d2"], "brow": "d1",
		"head_side": HEAD_B, "head_anchor_side": Vector2i(7, 7), "faces_side": {},
		"head_legend_extra": {"G": "d1", "g": "b1", "T": "white", "Y": "y1", "o": "br0"},
		"top": "tshirt", "sleeve_long": true, "shirt": ["d1", "br0", "br1"], "trim": "br1", "shirt_detail": "zip",
		"bottom": "shorts", "shorts": ["b0", "b1", "b2"], "band": "cream", "shorts_t": 0.46,
		"shoes": ["br0", "br1", "br2", "cream", "d1"], "socks": "",
		"glove": "marca", "glove_ramp": ["r0", "r1", "r2"],
		"shoulder": 1.0, "hip_w": 0.88, "belly": 0.0,
		"arm_r": [3.6, 2.8, 2.9, 1.8], "leg_r": [4.0, 2.9, 2.6, 1.6]}
	return P.build(o)

## Remendos de bandeiras INVENTADAS na jaqueta (cada uma 4x3: duas faixas e um símbolo de 1 px).
const FLAGS := [["r2", "white", "y1"], ["gr2", "y1", "r1"], ["b2", "white", "r2"], ["p1", "y1", "white"], ["y0", "b1", "white"]]
func flag_patch(id: int, at: Vector2, k: int) -> void:
	var f: Array = FLAGS[k % FLAGS.size()]
	for yy in 3:
		for xx in 4:
			var c: String = f[0] if (yy < 2 if k % 2 == 0 else xx < 2) else f[1]
			P.put(int(at.x) + xx, int(at.y) + yy, c, id)
	P.put(int(at.x) + 1, int(at.y) + 1, f[2], id)

func b_hooks(p: Dictionary) -> Dictionary:
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_ctx = ctx
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := ((ctx.top as Vector2) - hip).length()
		# gola levantada da jaqueta atrás do pescoço
		blob(P.TORSO, (ctx.top as Vector2) + dn * 1.0 - fr * 3.0, 2.2, 3.4, ["br0", "br1", "br2"], rad_to_deg(atan2(dn.x, -dn.y)))
		# 3 remendos: peito, costas, barra
		flag_patch(P.TORSO, hip + dn * ln * 0.72 + fr * 0.5 + V(-1, -1), 0)
		flag_patch(P.TORSO, hip + dn * ln * 0.55 - fr * 5.0 + V(-1, -1), 1)
		flag_patch(P.TORSO, hip + dn * ln * 0.36 + fr * 0.0 + V(-1, -1), 2)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# remendo no ombro da frente (por cima da manga)
		var sf: Vector2 = ctx.sf
		var el: Vector2 = ctx.elf
		flag_patch(P.NEAR_UP, sf.lerp(el, 0.4) + V(-2, -1), 3)
	return p

func frames_b() -> Dictionary:
	var b := build_b()
	var out := {}
	# guarda solta de quem já viu tudo: peso atrás, tronco um pouco para trás, mão da frente BAIXA, a de trás no queixo
	var g := b_hooks({"hip": V(-1, -37), "top": V(-2, -62), "head": V(2, -72), "toef": V(15, -1), "toeb": V(-7, -1),
		"hf": V(17, -43), "hb": V(10, -63), "pf": V(-0.2, 1.0), "pb": V(0.3, 1.0), "gkf": "diag", "gkb": "up"})
	out["guard"] = P.fight_frame(b, g, "B guarda", Vector2i(FW, FH), PIV)
	# golpe: jab de baixo para cima saindo da mão baixa (o "estilo da casa" muda, o sorriso não)
	var s := b_hooks({"hip": V(1, -37), "top": V(5, -61), "head": V(8, -71), "toef": V(16, -1), "toeb": V(-7, -1),
		"shoeb": "ball", "tw": 1.2, "sf": V(7, -59), "sb": V(2, -59),
		"hf": V(31, -63), "hb": V(10, -57), "pf": V(0.0, 1.0), "pb": V(0.3, 1.0), "gkf": "side", "gkb": "up"})
	out["hit"] = P.fight_frame(b, s, "B jab", Vector2i(FW, FH), PIV)
	return out

## A mala velha (no chão, encostada na corda): couro marrom, cantoneiras, alça, adesivos de bandeiras que não existem.
func mala(im: Image, x0: int, y1: int) -> void:
	var w := 26
	var h := 17
	var y0 := y1 - h
	for y in range(y0, y1):
		for x in range(x0, x0 + w):
			var c := "br2"
			if y == y0 or x == x0 or x == x0 + w - 1 or y == y1 - 1:
				c = "ink"
			elif y < y0 + 3:
				c = "br3"
			elif x > x0 + w - 4 or y > y1 - 4:
				c = "br1"
			if y == y0 + 7 and c != "ink":
				c = "br0"                                   # costura do meio
			fx(im, x, y, c)
	for cx in [x0 + 1, x0 + w - 3]:                         # cantoneiras
		for cy in [y0 + 1, y1 - 3]:
			L.R(im, cx, cy, 2, 2, "st2")
	# alça
	for x in range(x0 + 9, x0 + 17):
		fx(im, x, y0 - 3, "ink")
	fx(im, x0 + 8, y0 - 2, "ink"); fx(im, x0 + 8, y0 - 1, "ink"); fx(im, x0 + 17, y0 - 2, "ink"); fx(im, x0 + 17, y0 - 1, "ink")
	for x in range(x0 + 9, x0 + 17):
		fx(im, x, y0 - 2, "br1")
	# adesivos
	var st := [[3, 3, 0], [12, 9, 1], [18, 3, 2], [5, 10, 3], [20, 11, 4]]
	for s in st:
		var f: Array = FLAGS[s[2]]
		for yy in 3:
			for xx in 5:
				fx(im, x0 + s[0] + xx, y0 + s[1] + yy, f[0] if yy != 1 else f[1])
		fx(im, x0 + s[0] + 2, y0 + s[1] + 1, f[2])

# ================================================================================================ C: A MASSA
func build_c() -> Dictionary:
	var o := {"lu": 12.5, "lf": 12.5, "lt": 16.5, "ls": 15.0,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["g1", "g3"], "brow": "white",
		"head_side": HEAD_C, "head_anchor_side": Vector2i(7, 7), "faces_side": {},
		"head_legend_extra": {"W": "white", "w": "g3"},
		"top": "tank", "shirt": ["g3", "cream", "white"],
		"bottom": "shorts", "shorts": ["b0", "b1", "b2"], "band": "b1", "shorts_t": 0.55,
		"shoes": ["br0", "br1", "br2", "g3", "d1"], "socks": "",
		"shoe_maps": shoes_of(BOTA_FLAT, BOTA_BALL, Vector2i(10, 7), Vector2i(3, 3), Vector2i(10, 6), Vector2i(2, 1)),
		"glove": "lona", "glove_ramp": ["g1", "g2", "g3"],
		"shoulder": 1.6, "hip_w": 1.45, "belly": 6.0,
		"arm_r": [5.0, 4.0, 4.6, 3.4], "leg_r": [6.2, 4.8, 4.4, 3.0]}
	return P.build(o)

## Mão enorme: luva de lona GRANDE desenhada à mão (14x14 de pé / 15x11 de lado, contra 10x11 da luva comum), escolhida
## pela direção do antebraço como a do rig. D/M/L = lona sombra/base/luz, c/g = punho, W = pó.
const BIG_UP := [
	"....MMMMMM....",
	"..MMMMMMLLLM..",
	".MMMMMMMMLLLM.",
	"MMMMMMMMMMLLLM",
	"MMMMMMMMMMMLLM",
	"MMWMMMMMMMMMLM",
	"DMMMMMMMMMMMMM",
	"DMMDDDDMMMMMMM",
	"DMMMMMMDMMMMMD",
	"DMMMMMMMDMMMMD",
	".DDMMMMMMMMMD.",
	"..DDMMMMMMDD..",
	"..gccccccccg..",
	"..gccccccccg..",
	"..gggggggggg..",
]
const BIG_SIDE := [
	"....MMMMMMMM...",
	"...MMMMMMLLLLM.",
	"gccMMMMMMMMLLLM",
	"gccMMMMMMMMMLLM",
	"gccMWMMMMMMMMLM",
	"gccMMMMMMMMMMMM",
	"gccMMDDDMMMMMMD",
	"gccMMMMMDMMMMMD",
	"gccDMMMMMDMMMMD",
	"..DDMMMMMMMMMD.",
	"....DDDDDDDDD..",
]
func big_hand(b: Dictionary, id: int, el: Vector2, hand: Vector2, far: bool) -> void:
	var kf: Array = P.glove_kind(el, hand)
	var k: String = kf[0]
	var flip: bool = kf[1]
	var ramp: Array = ["g1", "g2", "g3"] if far else ["g2", "g3", "cream"]
	var lg := {"D": ramp[0], "M": ramp[1], "L": ramp[2], "c": "b0" if far else "b1", "g": "d1" if far else "b0", "W": "white"}
	var d := (hand - el).normalized()
	if k in ["up", "diag"]:
		P.pmap(id, BIG_UP, lg, hand + d * 1.5, Vector2i(7, 8), 0.0, flip)
	else:
		P.pmap(id, BIG_SIDE, lg, hand + d * 1.5, Vector2i(7, 5), 0.0, flip)

## Capacete de obra: cúpula com a luz de cima, friso no meio e a aba reta embaixo.
func helmet(id: int, c: Vector2) -> void:
	for y in range(int(c.y) - 6, int(c.y) + 1):
		for x in range(int(c.x) - 7, int(c.x) + 8):
			var u := (x + 0.5 - c.x) / 6.5
			var v := (y + 0.5 - c.y) / 6.0
			if u * u + v * v > 1.0:
				continue
			var col := "y1"
			if u < -0.45 or v > -0.2 and u < -0.1:
				col = "y0"
			elif u > 0.15 and v < -0.45:
				col = "y2"
			if absi(x - int(c.x)) == 0 and v < -0.2:
				col = "y0"
			P.put(x, y, col, id)
	for x in range(int(c.x) - 8, int(c.x) + 9):
		P.put(x, int(c.y) + 1, "y0", id)

## Pó de cimento: respingos brancos/creme fixos (hash por pixel) sobre luvas, antebraços, canelas e botas.
func dust(ids_: Array, dens: float, seed_: int) -> void:
	for y in P.ch:
		for x in P.cw:
			var id: int = P.ids[y * P.cw + x]
			if not id in ids_:
				continue
			if hashf(x, y, seed_) < dens:
				var c: Color = P.img.get_pixel(x, y)
				P.put(x, y, "white" if not is_col(c, ["g1", "g0", "d1", "d2", "br0", "b0"]) else "g3", id)

func c_hooks(b: Dictionary, p: Dictionary) -> Dictionary:
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		big_hand(b, P.FAR_GLOVE, ctx.elb, ctx.hb, true)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_ctx = ctx
		var hip: Vector2 = ctx.hip
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := ((ctx.top as Vector2) - hip).length()
		# macacão de obra: peitilho (bib) de brim na frente da regata, bolso, e a alça subindo até o ombro
		over_id(P.TORSO, func(x: int, y: int, c: Color):
			var ts := tcoord(x, y, ctx)
			if ts.x > 0.2 and ts.x < 0.74:
				var col := "b1"
				if ts.y < -4.0:
					col = "b0"
				elif ts.x > 0.6 and ts.x < 0.64:
					col = "b0"                               # costura de cima do peitilho
				elif is_col(c, ["cream", "white"]):
					col = "b2"
				if ts.x > 0.44 and ts.x < 0.58 and ts.y > 1.0 and ts.y < 5.0:
					col = "b0" if ts.x < 0.46 else col       # bolso
				return col
			return null)
		var strap_a: Vector2 = hip + dn * ln * 0.72 + fr * 0.5
		var strap_b: Vector2 = hip + dn * ln * 1.0 - fr * 3.0
		wire(P.TORSO, strap_a, strap_b, 0.0, "b1", "b0")
		P.put(int(strap_a.x), int(strap_a.y), "y1", P.TORSO)    # botão da alça
		# capacete amarelo pendurado na cintura pelo cinto (lado de fora do quadril)
		var hc: Vector2 = hip + dn * ln * 0.12 - fr * 8.0 + V(0, 6)
		helmet(55, hc)
		wire(55, hip + dn * ln * 0.22 - fr * 3.0, hc + V(0, -5), 0.0, "br0")   # correia no cinto
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		big_hand(b, P.NEAR_GLOVE, ctx.elf, ctx.hf, false)
		dust([P.NEAR_GLOVE, P.FAR_GLOVE, P.FAR_GLOVE_FRONT], 0.1, 3)
		dust([P.NEAR_FORE, P.FAR_FORE], 0.14, 5)
		dust([P.NEAR_SHOE, P.FAR_SHOE], 0.2, 7)
		dust([P.NEAR_SHIN, P.FAR_SHIN], 0.06, 8)
		dust([P.NEAR_THIGH, P.FAR_THIGH, P.TORSO], 0.03, 9)
	return p

func frames_c() -> Dictionary:
	var b := build_c()
	var out := {}
	# guarda: base larga e baixa, tronco à frente, as duas mãos enormes na frente do peito como dois sacos
	var g := c_hooks(b, {"hip": V(0, -35), "top": V(5, -63), "head": V(10, -72), "toef": V(18, -1), "toeb": V(-6, -1),
		"hf": V(25, -55), "hb": V(19, -61), "pf": V(0.2, 1.0), "pb": V(0.2, 1.0), "gkf": "up", "gkb": "up"})
	out["guard"] = P.fight_frame(b, g, "C guarda", Vector2i(FW, FH), PIV)
	# golpe: a "pá de cimento", soco de cima para baixo com o corpo todo; o pé de trás empurra
	var s := c_hooks(b, {"hip": V(3, -34), "top": V(12, -60), "head": V(17, -67), "toef": V(19, -1), "toeb": V(-6, -1),
		"shoeb": "ball", "tw": 2.0, "sf": V(14, -57), "sb": V(9, -59),
		"hf": V(37, -50), "hb": V(16, -50), "pf": V(0.0, -1.0), "pb": V(0.2, 1.0), "gkf": "diagdown", "gkb": "up"})
	out["hit"] = P.fight_frame(b, s, "C pá", Vector2i(FW, FH), PIV)
	return out

# ================================================================================================ arena e momentos
func arena() -> Image:
	var im: Image = P.load_png(R + "assets/sprites/fight/arena_nacional_bg.png")
	return im

func player_idle() -> Image:
	var s: Image = P.load_png(R + "assets/sprites/fight/fight_player_idle_disc.png")
	return s.get_region(Rect2i(0, 0, PFW, PFH))

## Sombra no chão em dither.
func floor_shadow(im: Image, cx: int, rx: int) -> void:
	for y in range(FLOOR_Y - 2, FLOOR_Y + 3):
		for x in range(cx - rx, cx + rx + 1):
			var e := Vector2((x - cx) / float(rx), (y - FLOOR_Y) / 2.5).length()
			if e <= 1.0 and (x + y) % 2 == 0:
				var c := im.get_pixel(x, y)
				im.set_pixel(x, y, L.shade(c, -2))

func put_fighters(im: Image, champ: Image, shadow_rx: int) -> void:
	floor_shadow(im, POS_J, 13)
	floor_shadow(im, POS_O, shadow_rx)
	im.blend_rect(player_idle(), Rect2i(0, 0, PFW, PFH), Vector2i(POS_J - PPIV.x, FLOOR_Y - PPIV.y))
	var fl := flipped(champ)
	im.blend_rect(fl, Rect2i(0, 0, FW, FH), Vector2i(POS_O - PIV_FLIPX, FLOOR_Y - int(PIV.y)))

func shade_all(im: Image, n: int, rect := Rect2i()) -> void:
	var r := rect if rect.size != Vector2i.ZERO else Rect2i(Vector2i.ZERO, im.get_size())
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := im.get_pixel(x, y)
			if c.a > 0.0:
				im.set_pixel(x, y, L.shade(c, n))

## A: o estádio apaga (tudo 3 tons abaixo); um facho de "poste" cai de cima sobre ele, com a cúpula da lâmpada
## pendurada lá no alto (sai da treliça do telão) e a poça de luz no chão. O lutador fica na penumbra.
func moment_a(champ: Image) -> Image:
	var lit := arena()
	put_fighters(lit, champ, 10)
	var dark: Image = lit.duplicate()
	shade_all(dark, -3)
	var lx := POS_O + 2
	var top_y := 36
	var im: Image = dark.duplicate()
	for y in range(top_y + 6, 360):
		var t := float(y - top_y) / float(FLOOR_Y - top_y)
		var half := 4.0 + 40.0 * t
		for x in range(int(lx - half - 3), int(lx + half + 4)):
			if x < 0 or x >= 640:
				continue
			var e := absf(x + 0.5 - lx) / half
			if y > FLOOR_Y + 6:
				break
			if e <= 0.86 or (e <= 1.0 and bayer(x, y) > (e - 0.86) / 0.14):
				# o facho é ar iluminado: 2 tons acima do escuro (o fundo não "acende" inteiro)
				var cc: Color = L.shade(dark.get_pixel(x, y), 2 if e < 0.6 else 1)
				if bayer(x, y) < 0.3 * (1.0 - e) + 0.04:
					cc = L.col("y2" if e < 0.5 else "cream")
				im.set_pixel(x, y, cc)
	# poça de luz no chão
	for y in range(FLOOR_Y - 8, FLOOR_Y + 9):
		for x in range(lx - 52, lx + 53):
			var e := Vector2((x - lx) / 50.0, (y - FLOOR_Y) / 8.0).length()
			if e <= 1.0 and bayer(x, y) > e * 0.9:
				var c := lit.get_pixel(x, y)
				im.set_pixel(x, y, L.shade(c, 1))
	# redesenha os lutadores por cima (o adversário aceso, o lutador na penumbra)
	var pl := player_idle()
	var pd: Image = pl.duplicate()
	shade_all(pd, -2)
	im.blend_rect(pd, Rect2i(0, 0, PFW, PFH), Vector2i(POS_J - PPIV.x, FLOOR_Y - PPIV.y))
	im.blend_rect(flipped(champ), Rect2i(0, 0, FW, FH), Vector2i(POS_O - PIV_FLIPX, FLOOR_Y - int(PIV.y)))
	# lâmpada: haste, cúpula, bulbo aceso e o "pisca" (raios curtos)
	for y in range(0, top_y):
		fx(im, lx, y, "d2")
	for x in range(lx - 7, lx + 8):
		fx(im, x, top_y, "ink")
	for x in range(lx - 6, lx + 7):
		fx(im, x, top_y + 1, "g0" if x < lx else "g1")
		fx(im, x, top_y + 2, "g1" if x < lx + 3 else "g2")
	fx(im, lx - 7, top_y + 2, "ink"); fx(im, lx + 7, top_y + 2, "ink")
	for x in range(lx - 2, lx + 3):
		fx(im, x, top_y + 3, "y2")
	fx(im, lx - 1, top_y + 4, "y1"); fx(im, lx, top_y + 4, "white"); fx(im, lx + 1, top_y + 4, "y1")
	for d in [V(-10, 4), V(-12, 6), V(10, 4), V(12, 6), V(-6, 8), V(6, 8)]:
		fx(im, lx + int(d.x), top_y + int(d.y), "y1")
	return im

## Carimbo de passaporte (B): moldura dupla arredondada, texto, data inventada e tinta falhada. Gira com vizinho mais próximo.
func stamp_img(word: String, sub: String, c: String, seed_: int) -> Image:
	var k := 4
	var w: int = L.text_w(word, k) + 28
	var h := 70
	var s: Image = L.blank(w, h)
	for y in h:
		for x in w:
			var edge := mini(mini(x, w - 1 - x), mini(y, h - 1 - y))
			var corner := (x < 4 or x > w - 5) and (y < 4 or y > h - 5)
			if corner and edge <= 1:
				continue
			if edge <= 2 or edge == 5:
				s.set_pixel(x, y, L.col(c))
	L.text(s, word, 14, 13, c, k)
	L.R(s, 10, 50, w - 20, 1, c)
	L.text_center(s, sub, w / 2, 55, c, 1)
	# tinta falhada (borrifo irregular)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for y in h:
		for x in w:
			if s.get_pixel(x, y).a > 0.0 and (rng.randf() < 0.07 or hashf(x / 4, y / 4, seed_) < 0.05):
				s.set_pixel(x, y, Color(0, 0, 0, 0))
	# borda escura de 1 px para o carimbo ler por cima da torcida
	var o: Image = s.duplicate()
	var dk: Color = L.shade(L.col(c), -2)
	for y in h:
		for x in w:
			if s.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and s.get_pixel(q.x, q.y).a > 0.0:
					o.set_pixel(x, y, dk)
					break
	return o

func rot_blit(dst: Image, src: Image, center: Vector2, ang_deg: float) -> void:
	var a := deg_to_rad(ang_deg)
	var sw := src.get_width()
	var sh := src.get_height()
	var rr := int(Vector2(sw, sh).length() / 2.0) + 2
	for y in range(int(center.y) - rr, int(center.y) + rr):
		for x in range(int(center.x) - rr, int(center.x) + rr):
			if x < 0 or y < 0 or x >= dst.get_width() or y >= dst.get_height():
				continue
			var q := Vector2(x + 0.5, y + 0.5) - center
			var u := q.rotated(-a) + Vector2(sw, sh) / 2.0
			var ix := int(floor(u.x))
			var iy := int(floor(u.y))
			if ix < 0 or iy < 0 or ix >= sw or iy >= sh:
				continue
			var c := src.get_pixel(ix, iy)
			if c.a > 0.0:
				dst.set_pixel(x, y, c)

func moment_b(champ: Image) -> Image:
	var im := arena()
	mala(im, 396, FLOOR_Y + 1)
	put_fighters(im, champ, 11)
	# o SAÍDA velho, desbotado, por baixo; o ENTRADA novo, vermelho, batido agora
	rot_blit(im, stamp_img("SAÍDA", "3 PAÍSES ATRÁS", "b3", 3), V(236, 150), -8.0)
	rot_blit(im, stamp_img("ENTRADA", "LIGA MUNDIAL - DE PASSAGEM", "r2", 9), V(392, 178), 7.0)
	return im

## C: nuvem de pó de cimento subindo do chão em volta dele; o ringue e o estádio ficam cinza (só os lutadores mantêm cor).
const GRAYS := ["ink", "d1", "d2", "g0", "g1", "g2", "g3", "cream", "white"]
func to_gray(c: Color) -> Color:
	var lum := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
	var best: Color = L.col("ink")
	var bd := 9.0
	for n in GRAYS:
		var g: Color = L.col(n)
		var gl := g.r * 0.3 + g.g * 0.59 + g.b * 0.11
		if absf(gl - lum) < bd:
			bd = absf(gl - lum)
			best = g
	return best

func moment_c(champ: Image) -> Image:
	var im := arena()
	for y in 360:
		for x in 640:
			im.set_pixel(x, y, to_gray(im.get_pixel(x, y)))
	# pó no ar (fundo): véu claro em dither por todo o ringue
	for y in range(150, 360):
		for x in 640:
			if bayer(x, y) < 0.12:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), 1))
	put_fighters(im, champ, 16)
	# nuvem: bolhas de pó subindo dos pés dele (mais densas embaixo), por cima dos dois
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var puffs := []
	for i in 34:
		var px := POS_O + rng.randi_range(-80, 70)
		var py := FLOOR_Y + 2 - rng.randi_range(0, 70) + absi(px - POS_O) / 5
		var r := rng.randf_range(9.0, 20.0) * (1.0 - float(FLOOR_Y - py) / 140.0)
		puffs.append([px, py, maxf(r, 6.0)])
	puffs.sort_custom(func(a, b): return a[1] < b[1])
	for pf in puffs:
		var c := Vector2(pf[0], pf[1])
		var r: float = pf[2]
		for y in range(int(c.y - r), int(c.y + r) + 1):
			for x in range(int(c.x - r * 1.3), int(c.x + r * 1.3) + 1):
				if x < 0 or y < 0 or x >= 640 or y >= 360:
					continue
				var e := Vector2((x - c.x) / (r * 1.3), (y - c.y) / r).length()
				if e > 1.0:
					continue
				var dens := 1.05 - e * 0.55 - float(FLOOR_Y - c.y) / 150.0
				if bayer(x, y) < dens:
					var ly := (y - c.y) / r - (x - c.x) / (r * 2.6)
					var col := "g2"
					if ly < -0.35:
						col = "cream"
					elif ly < 0.1:
						col = "g3"
					elif ly > 0.6:
						col = "g1"
					im.set_pixel(x, y, L.col(col))
	# grãos soltos subindo
	for i in 70:
		var x := POS_O + rng.randi_range(-110, 90)
		var y := FLOOR_Y - rng.randi_range(10, 120)
		fx(im, x, y, "g3" if i % 3 else "white")
	return im

func normal_scene(champ: Image, shadow_rx: int) -> Image:
	var im := arena()
	put_fighters(im, champ, shadow_rx)
	return im

# ================================================================================================ pranchas
func painel(w: int, h: int, c := "b0") -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col(c))
	return im

## Cartão de quadro: fundo escuro, linha do chão, virado como no jogo, corta o topo (cut) e amplia k.
func cartao(fr: Image, k: int, cut := 20) -> Image:
	var bg := painel(FW, FH - cut)
	L.R(bg, 0, int(PIV.y) + 1 - cut, FW, FH, "d1")
	bg.blend_rect(flipped(fr), Rect2i(0, cut, FW, FH - cut), Vector2i.ZERO)
	return P.scaled(bg, k)

## Lutador + campeão no mesmo chão (escala real), fundo liso. k = ampliação.
func dupla(champ: Image, k: int, cut := 20) -> Image:
	var w := 150
	var bg := painel(w, FH - cut)
	L.R(bg, 0, int(PIV.y) + 1 - cut, w, FH, "d1")
	var px := 44
	var ox := 102
	bg.blend_rect(player_idle(), Rect2i(0, 0, PFW, PFH), Vector2i(px - PPIV.x, int(PIV.y) - cut - PPIV.y))
	bg.blend_rect(flipped(champ), Rect2i(0, 0, FW, FH), Vector2i(ox - PIV_FLIPX, -cut))
	# régua de altura: 1 traço a cada 10 px a partir do chão
	for i in range(0, 11):
		var y := int(PIV.y) - cut - i * 10
		if y >= 0:
			L.R(bg, 0, y, 3 if i % 5 else 6, 1, "g1")
	return P.scaled(bg, k)

func silhouette(fr: Image, c := "ink") -> Image:
	var s: Image = flipped(fr)
	for y in s.get_height():
		for x in s.get_width():
			if s.get_pixel(x, y).a > 0.0:
				s.set_pixel(x, y, L.col(c))
	return s

func altura(fr: Image) -> int:
	for y in FH:
		for x in FW:
			if fr.get_pixel(x, y).a > 0.0:
				return int(PIV.y) - y + 1
	return 0

const INFO := {
	"A": {"nome": "LADISLAU PRUMO", "apelido": "O POSTE", "golpe": "GOLPE: O DIRETO DE VARA (O CORPO NÃO ANDA)",
		"momento": "MOMENTO: O ESTÁDIO APAGA E SÓ O FACHO DO POSTE FICA NELE (PISCA 1 VEZ)",
		"linhas": ["MUITO ALTO E RETO: COLUNA, OMBROS ESTREITOS, NENHUM BALANÇO. BASE ESTREITA, PÉS PLANTADOS.",
			"CAMISETA CINZA-CHUMBO, CALÇÃO SEM MARCA, BOTA DE BOXE ANTIGA COM MEIA. SÓ A FITA ZEBRADA AMARELA NA CINTURA (NÓ ATRÁS).",
			"GUARDA: MÃO DA FRENTE ESTICADA MEDINDO A DISTÂNCIA, A DE TRÁS NO QUEIXO. ROSTO PARADO, BOCA RETA.",
			"O MAIS ALTO DO JOGO: 1,22 DO LUTADOR, CABE NO QUADRO DA LUTA 112X104 (98 PX, SOBRA 1 PX EM CIMA). LUVA DE COURO VELHA."]},
	"B": {"nome": "GENÉSIO ESCALA", "apelido": "O MESMO CARA", "golpe": "GOLPE: O JAB QUE SOBE DA MÃO BAIXA",
		"momento": "MOMENTO: CARIMBO DE PASSAPORTE (SAÍDA / ENTRADA) NA TELA; A MALA FICA NA CORDA",
		"linhas": ["MAGRO, BRONZEADO DE VIAGEM, SORRISO LARGO COM DENTE DE OURO, BIGODINHO, ÓCULOS DE AVIADOR NA TESTA.",
			"JAQUETA DE COURO COM REMENDOS DE BANDEIRAS QUE NÃO EXISTEM (PEITO, COSTAS, BARRA E OMBRO), CALÇÃO AZUL.",
			"GUARDA SOLTA DE QUEM JÁ VIU TUDO: PESO ATRÁS, MÃO DA FRENTE BAIXA. MALA VELHA COM OS MESMOS ADESIVOS.",
			"ALTURA COMUM (~1,0 DO LUTADOR): QUEM LÊ É O CASACO E O SORRISO, NÃO O TAMANHO."]},
	"C": {"nome": "CIRILO TRAÇO", "apelido": "A MASSA", "golpe": "GOLPE: A PÁ DE CIMENTO (DE CIMA PARA BAIXO, CORPO TODO)",
		"momento": "MOMENTO: NUVEM DE PÓ DE CIMENTO SOBE DO CHÃO E O RINGUE FICA CINZA (1 S)",
		"linhas": ["LARGO E BAIXO: OMBRO E QUADRIL LARGOS, BARRIGA, PERNA CURTA E GROSSA, BASE BEM ABERTA.",
			"MÃOS ENORMES DE LUVA DE LONA COBERTAS DE PÓ BRANCO; PÓ NOS ANTEBRAÇOS, CANELAS E BOTAS. BIGODÃO DE GESSO.",
			"MACACÃO DE BRIM CORTADO COMO CALÇÃO (PEITILHO, BOLSO, ALÇA), REGATA ENCARDIDA, CAPACETE AMARELO NA CINTURA.",
			"PARECE O 'TANQUE' (SEU MURALHA, JEQUITIBÁ) NA LARGURA; O QUE SEPARA É O BRANCO DO PÓ E AS MÃOS."]},
}

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")

func prancha_um(id: String, fr: Dictionary, mom: Image, normal: Image) -> Image:
	var inf: Dictionary = INFO[id]
	var W := 1200
	var H := 1360
	var im := painel(W, H, "d1")
	titulo(im, "9B - CAMPEÃO MUNDIAL, PROPOSTA %s: %s, \"%s\"" % [id, inf.nome, inf.apelido], 10, 8, 3)
	L.text(im, "MOCKUP (NÃO É FOLHA DE JOGO, NADA NO MANIFEST). GERADO POR tools/art/mockup_9b_campeoes.gd NO RIG COMUM (personagem_lib.gd). VIRADO PARA A ESQUERDA COMO NO JOGO.", 10, 36, "g3", 1)
	var y := 52
	titulo(im, "1. ESCALA: LUTADOR X %s (MESMO CHÃO, 3X)   GUARDA (3X)   %s (3X)" % [inf.apelido, "GOLPE"], 10, y, 1, "y1")
	y += 14
	var d3 := dupla(fr.guard, 3)
	im.blend_rect(d3, Rect2i(Vector2i.ZERO, d3.get_size()), Vector2i(10, y))
	var gx := 10 + d3.get_width() + 12
	var c1 := cartao(fr.guard, 3)
	im.blend_rect(c1, Rect2i(Vector2i.ZERO, c1.get_size()), Vector2i(gx, y))
	var c2 := cartao(fr.hit, 3)
	im.blend_rect(c2, Rect2i(Vector2i.ZERO, c2.get_size()), Vector2i(gx + c1.get_width() + 12, y))
	L.text(im, "ALTURA: LUTADOR %d PX  -  %s %d PX" % [altura_player(), inf.apelido, altura(fr.guard)], 14, y + 4, "white", 1, "ink")
	L.text(im, inf.golpe, gx + c1.get_width() + 16, y + 4, "white", 1, "ink")
	y += d3.get_height() + 10
	titulo(im, "2. EM 1X (TAMANHO REAL)  E A SILHUETA (TEM QUE LER SÓ PELO CONTORNO)", 10, y, 1, "y1")
	y += 14
	var d1 := dupla(fr.guard, 1)
	im.blend_rect(d1, Rect2i(Vector2i.ZERO, d1.get_size()), Vector2i(10, y))
	var x1 := 10 + d1.get_width() + 8
	for k in ["guard", "hit"]:
		var c := cartao(fr[k], 1)
		im.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(x1, y))
		x1 += c.get_width() + 8
	for k in ["guard", "hit"]:
		var sbg := painel(FW, FH - 20, "g2")
		var s := silhouette(fr[k])
		sbg.blend_rect(s, Rect2i(0, 20, FW, FH - 20), Vector2i.ZERO)
		im.blend_rect(sbg, Rect2i(Vector2i.ZERO, sbg.get_size()), Vector2i(x1, y))
		x1 += FW + 8
	var tx: int = x1 + 10
	var ty := y - 2
	titulo(im, "QUEM É", tx, ty, 1, "y1")
	ty += 12
	for ln in inf.linhas:
		ty = _wrap(im, ln, tx, ty, W - tx - 10)
		ty += 2
	y += (FH - 20) + 16
	titulo(im, "3. NA ARENA, GUARDA (2X)", 10, y, 1, "y1")
	titulo(im, "O MOMENTO, TELA INTEIRA 640X360 (1X)", 10 + CROP.size.x * 2 + 12, y, 1, "y1")
	y += 14
	var n2: Image = P.scaled(normal.get_region(CROP), 2)
	im.blend_rect(n2, Rect2i(Vector2i.ZERO, n2.get_size()), Vector2i(10, y))
	im.blend_rect(mom, Rect2i(0, 0, 640, 360), Vector2i(10 + n2.get_width() + 12, y))
	L.text(im, inf.momento, 10 + n2.get_width() + 12, y + 364, "white", 1)
	y += 384
	titulo(im, "4. O MOMENTO EM 2X (RECORTE)", 10, y, 1, "y1")
	y += 14
	var mr := Rect2i(170, 140, 300, 190)
	var m2: Image = P.scaled(mom.get_region(mr), 2)
	im.blend_rect(m2, Rect2i(Vector2i.ZERO, m2.get_size()), Vector2i(10, y))
	tx = 10 + m2.get_width() + 16
	ty = y + 4
	titulo(im, "AINDA PEDE PIXEL ARTIST", tx, ty, 1, "y1")
	ty += 14
	for ln in ["ROSTO EM 1X (2 A 4 PX ESCOLHIDOS À MÃO) E AS MÃOS/LUVAS DO GOLPE.",
		"O MOMENTO ANIMADO QUADRO A QUADRO (AQUI É 1 QUADRO PARADO).",
		"ARENA: A NACIONAL, PROVISÓRIA. O ESTÁDIO DAS MIL BANDEIRAS É DO DIRETOR DE ARTE.",
		"SE FOR O ESCOLHIDO: FOLHA COMPLETA NO RIG (9 AÇÕES + REAÇÕES), RETRATO 32X32 E SILHUETA, NO QUADRO 112X104 / PIVÔ (56,98)."]:
		ty = _wrap(im, ln, tx, ty, W - tx - 10)
		ty += 4
	return im

func _sil_card(fr: Image) -> Image:
	var bg := painel(FW, FH - 20, "cream")
	bg.blend_rect(silhouette(fr, "d1"), Rect2i(0, 20, FW, FH - 20), Vector2i.ZERO)
	return bg

func _wrap(im: Image, s: String, x: int, y: int, maxw: int) -> int:
	var words := s.split(" ")
	var line := ""
	for w in words:
		var t := w if line == "" else line + " " + w
		if L.text_w(t, 1) > maxw and line != "":
			L.text(im, line, x, y, "white", 1)
			y += 11
			line = w
		else:
			line = t
	if line != "":
		L.text(im, line, x, y, "white", 1)
		y += 11
	return y

var _ph := -1
func altura_player() -> int:
	if _ph >= 0:
		return _ph
	var p := player_idle()
	for y in PFH:
		for x in PFW:
			if p.get_pixel(x, y).a > 0.0:
				_ph = PPIV.y - y + 1
				return _ph
	return 0

func prancha_tres(all: Dictionary, moms: Dictionary) -> Image:
	var W := 1060
	var H := 1060
	var im := painel(W, H, "d1")
	titulo(im, "9B - CAMPEÃO MUNDIAL: AS 3 PROPOSTAS LADO A LADO", 10, 8, 3)
	L.text(im, "MOCKUP. GUARDA EM 2X NO MESMO CHÃO, COM O LUTADOR À ESQUERDA PARA A ESCALA. ABAIXO: 1X, SILHUETA E O MOMENTO DE CADA UM. NADA FOI PARA O JOGO.", 10, 36, "g3", 1)
	var y := 66
	var cw := 250
	var x0 := 10
	# lutador (referência)
	var cut := 20
	var colh := (FH - cut) * 2
	var pbg := painel(FW, FH - cut)
	L.R(pbg, 0, int(PIV.y) + 1 - cut, FW, FH, "d1")
	pbg.blend_rect(player_idle(), Rect2i(0, 0, PFW, PFH), Vector2i(56 - PPIV.x, int(PIV.y) - cut - PPIV.y))
	var p2: Image = P.scaled(pbg, 2)
	L.text(im, "LUTADOR", x0 + 4, y, "g3", 2, "ink")
	L.text(im, "(REFERÊNCIA)", x0 + 4, y + 20, "g2", 1)
	im.blend_rect(p2, Rect2i(Vector2i.ZERO, p2.get_size()), Vector2i(x0, y + 44))
	var x: int = x0 + p2.get_width() + 14
	for id in ["A", "B", "C"]:
		var inf: Dictionary = INFO[id]
		L.text(im, "%s. %s" % [id, inf.nome], x, y, "y1", 2, "ink")
		L.text(im, "\"%s\"" % inf.apelido, x, y + 20, "white", 2, "ink")
		var c := cartao(all[id].guard, 2, cut)
		im.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(x, y + 44))
		L.text(im, "%d PX (LUTADOR %d)" % [altura(all[id].guard), altura_player()], x + 4, y + 44 + colh + 4, "g3", 1)
		x += cw
	y += 44 + colh + 22
	titulo(im, "1X, GOLPE EM 1X E SILHUETA", 10, y, 1, "y1")
	y += 14
	x = 10 + p2.get_width() + 14
	var pc := pbg.duplicate()
	im.blend_rect(pc, Rect2i(Vector2i.ZERO, pc.get_size()), Vector2i(10 + 50, y))
	for id in ["A", "B", "C"]:
		var g1 := cartao(all[id].guard, 1, cut)
		im.blend_rect(g1, Rect2i(Vector2i.ZERO, g1.get_size()), Vector2i(x - 4, y))
		var h1 := cartao(all[id].hit, 1, cut)
		var hh := h1.get_region(Rect2i(30, 0, 82, h1.get_height()))
		im.blend_rect(hh, Rect2i(Vector2i.ZERO, hh.get_size()), Vector2i(x + 74, y))
		x += cw
	y += FH - cut + 6
	x = 10 + p2.get_width() + 14
	var ps := painel(FW, FH - cut, "cream")
	ps.blend_rect(silhouette(flipped(player_idle()), "d1"), Rect2i(0, 0, PFW, PFH), Vector2i(0, int(PIV.y) - cut - PPIV.y))
	im.blend_rect(ps, Rect2i(Vector2i.ZERO, ps.get_size()), Vector2i(10 + 50, y))
	for id in ["A", "B", "C"]:
		var s := _sil_card(all[id].guard)
		im.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x - 4, y))
		var sh := _sil_card(all[id].hit).get_region(Rect2i(30, 0, 82, FH - cut))
		im.blend_rect(sh, Rect2i(Vector2i.ZERO, sh.get_size()), Vector2i(x + 74, y))
		x += cw
	y += FH - cut + 18
	titulo(im, "O MOMENTO DE CADA UM (RECORTE DA TELA EM 1X)", 10, y, 1, "y1")
	y += 14
	x = 10
	var rc := Rect2i(170, 20, 340, 330)
	for id in ["A", "B", "C"]:
		var m: Image = moms[id].get_region(rc)
		im.blend_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i(x, y))
		L.text(im, "%s. %s" % [id, INFO[id].apelido], x + 4, y + 4, "white", 1, "ink")
		x += rc.size.x + 10
	y += rc.size.y + 8
	var notas := ["A, O POSTE (RECOMENDADO NO CONCEITO): A SILHUETA MAIS DIFERENTE DE TODO O ELENCO (UMA COLUNA ALTA E FINA). O FACHO É SÓ LUZ.",
		"B, O MESMO CARA: ALTURA COMUM; LÊ PELA JAQUETA DE REMENDOS, A MÃO BAIXA E O SORRISO. O CARIMBO É UI POR CIMA, NÃO MEXE NA LUTA.",
		"C, A MASSA: LARGO E BAIXO COM MÃOS GIGANTES BRANCAS DE PÓ. É O QUE MAIS SE PARECE COM OS 'TANQUES' NA LARGURA."]
	for n in notas:
		L.text(im, n, 10, y, "white", 1)
		y += 12
	return im

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir := R + "docs/arte/mockups/"
	if args.size() > 1:
		out_dir = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	for pair in [["A", HEAD_A, 14], ["B", HEAD_B, 14], ["C", HEAD_C, 15]]:
		for i in (pair[1] as Array).size():
			if (pair[1][i] as String).length() != pair[2]:
				print("AVISO HEAD_%s linha %d tem %d colunas" % [pair[0], i, (pair[1][i] as String).length()])
	var all := {"A": frames_a(), "B": frames_b(), "C": frames_c()}
	var moms := {"A": moment_a(all.A.guard), "B": moment_b(all.B.guard), "C": moment_c(all.C.guard)}
	var rx := {"A": 10, "B": 11, "C": 16}
	for id in ["A", "B", "C"]:
		var n := normal_scene(all[id].guard, rx[id])
		if id == "B":
			n = arena()
			mala(n, 396, FLOOR_Y + 1)
			put_fighters(n, all.B.guard, 11)
		prancha_um(id, all[id], moms[id], n).save_png(out_dir + "fase9b_campeao_%s.png" % id)
	prancha_tres(all, moms).save_png(out_dir + "fase9b_campeoes.png")
	if args.size() > 1:   # conferência (só fora do projeto): guarda e golpe em 6x
		for id in ["A", "B", "C"]:
			var z := painel(FW * 2 + 4, FH - 20)
			z.blend_rect(flipped(all[id].guard), Rect2i(0, 20, FW, FH - 20), Vector2i.ZERO)
			z.blend_rect(flipped(all[id].hit), Rect2i(0, 20, FW, FH - 20), Vector2i(FW + 4, 0))
			P.scaled(z, 5).save_png(out_dir + "zoom_%s.png" % id)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out_dir)
	quit()
