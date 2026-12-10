extends SceneTree
## Fase 10b (Artista de Personagens): AMOSTRA dos 2 chefes candidatos da chave mundial (docs/fases/fase10b-propostas.md,
## propostas A e B), para o dono escolher. Só amostra: NÃO grava nada em assets/ nem no manifest. Gera a prancha
## docs/arte/mockups/fase10b_personagens.png (1x e 3x, com o vulto do jogador ao lado para a escala).
##
##   A  CORNÉLIO, o coelho que era o mágico de verdade: o mesmo coelho cinza de orelha caída da 10a, agora DE PÉ e do
##      tamanho de um lutador grande (mais alto que o Magno): peito de barril, coxa de salto, pé comprido de coelho,
##      luvas brancas de mágico (as do Magno), colete vermelho de picadeiro com botões de latão, gravata-borboleta preta,
##      capa de veludo vermelho com o forro amarelo-lua e a gola alta, cartola amassada e torta com a carta presa na faixa
##      e a LUA TORTA (meia-lua de latão) no broche da capa. Mesma pálpebra pesada de tédio do coelhinho.
##      Mostra: o coelhinho sentado ao lado da forma de luta / guarda / golpe / o momento em que guarda o Magno na cartola.
##   B  O VISITANTE: um ser de fora numa fantasia de borracha de "terráqueo" mal feita. Comprido e magro demais, pescoço
##      comprido com as dobras da borracha, pele de látex rosada com brilho, máscara de sorriso fixo, olho vazado (lá dentro
##      um brilho verde), bigode de cabeça para baixo, zíper nas costas da nuca, chapéu de feltro com a ANTENA furando a copa,
##      camisa social de manga curta com gravata vermelha, calção de boxe xadrez puxado alto com cinto de fivela grande,
##      meia social preta até o joelho, sapato de verniz, luvas de borracha de 3 dedos.
##      Mostra: guarda / o soco quicando (BOING!) / a máscara escorregando com o rosto verde aparecendo.
##
## Processo = o do Bento/Magno aprovados (mundial_lib.gd): esqueleto no rig comum (IK, comprimentos fixos, contorno só na
## silhueta), roupa em cores-chave repintadas por VOLUME (campo de distância + luz única), detalhes em coordenadas do corpo;
## cabeças, cartolas, chapéu e pés desenhados à mão como dados. Quadro 128x136, pivô (64,130), virado para a ESQUERDA.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10b.gd -- <repo> [<saida>]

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
var _boca := Vector2.ZERO

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

const K_TOP := ["p0", "p1", "p2"]
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_BAND := "b3"

const PELO := ["d2", "g0", "g1", "g2", "g3"]
const PELO_ESC := ["d1", "d2", "g0", "g1", "g2"]
const VELUDO := ["r0", "r0", "r1", "r1", "r2"]
const COLETE := ["r0", "r1", "r1", "r2", "r3"]
const PRETO := ["ink", "d1", "d2", "g0"]
const LATEX := ["br1", "sk0", "sk1", "sk2", "y2"]
const CAMISA := ["g2", "g3", "cream", "white", "white"]
const XADREZ := ["b0", "b1", "b1", "b2", "b2"]

# ================================================================================================ CORNÉLIO: cabeça (à mão)
## Coelho de perfil (para a direita), 20x20, âncora (10,8). Orelha CAÍDA da frente (F) pendurada sobre a lateral da cabeça
## até o ombro, a dobra da orelha pegando luz no alto (f), a ponta interna rosada aparecendo na dobra (i); focinho comprido
## claro (c), nariz (n), dentinhos (w), PÁLPEBRA PESADA (k = a linha da pálpebra baixa sobre o olho: o tédio do coelhinho).
const HEAD_CORN := [
	".......SSSSSSS........",
	".....SSSssslllll......",
	"....ssEfffffiillll....",
	"...SsEfffffiissssll...",
	"..SsEfFFFffESsssssll..",
	"..SsEFFFffESssssssll..",
	"..SEFFFffESsssllsssll.",
	"..SEFFFffESssskkkksll.",
	"..SEGFFffESsssseeWsll.",
	"..SEGFFffESssssSSSslll",
	"..SEGFFffESsssssssslln",
	"..SEGFFfFESsssssscccnn",
	"...EGFFfFESssssscdcckc",
	"...EGFFfFESssssccdckc.",
	"...EGFFfFESsccccckww..",
	"...EGFFfFESscccccccc..",
	"...EGFFfFEScccccccc...",
	"...EGFFFFESccccSS.....",
	"..EGFFFFFESSSSS.......",
	"..EGFFFFFE............",
	"..EGFFFFFE............",
	"..EGFFFFFE............",
	"...EFFFFE.............",
	"....EEEE..............",
]
const CORN_LEG := {"S": "g1", "s": "g2", "l": "g3", "L": "cream", "E": "g0", "F": "g1", "f": "g2", "G": "d2", "i": "sk1",
	"k": "d2", "K": "d2", "e": "ink", "c": "cream", "w": "white", "n": "sk1", "W": "white", "d": "g1"}

## Cartola do Cornélio (para a direita), 16x12, âncora (8,11): mais alta que a do Magno, AMASSADA (o vinco torto no meio da
## copa, que é a "lua torta" do circo), faixa vermelha com a meia-lua de latão e a CARTA presa atrás (copas).
const HAT_C := [
	"....dddddddddd....",
	"....Kkkkkkkklll...",
	"....KkkkkkkLkll...",
	"....KkkkkkkLkll...",
	".....KkkkkkkLll...",
	"...WWKkkkkkkLll...",
	"...WRWkkkkkkkll...",
	"...WWWkkkkkkkll...",
	"...WWPpppppppPP...",
	"....PpppyyppPPP...",
	"....KkkkkkkkkkLl..",
	"..KKKkkkkkkkkkkLl.",
	"KKKKkkkkkkkkkkkLLl",
	".KKKKKKKKKKKKKKKK.",
]
const HAT_C_LEG := {"d": "g0", "K": "ink", "k": "d1", "L": "d2", "l": "g0", "P": "r0", "p": "r1", "y": "y1",
	"W": "white", "R": "r2"}

## Pé de coelho (comprido, almofada escura embaixo), legenda do rig D/M/L/w/c.
const PE_COE_FLAT := [
	"DM..............",
	"DMM.............",
	".DMML...........",
	".DMMLLL.........",
	"..DMMLLLLL......",
	"..DMMMMLLLLLw...",
	"...DMMMMMMLLLww.",
	"....cccccccccccc",
]
const PE_COE_BALL := [
	"DM............",
	"DMM...........",
	".DMM..........",
	".DMML.........",
	"..DMMLL.......",
	"..DMMMLLL.....",
	"...DMMMMLLLw..",
	"....DMMMMMLLww",
	".....ccccccccc",
]
func pe_coelho() -> Dictionary:
	return {"flat": {"rows": PE_COE_FLAT, "toe": Vector2i(15, 6), "ankle": Vector2i(1, 0), "ang": 0.0},
		"ball": {"rows": PE_COE_BALL, "toe": Vector2i(13, 7), "ankle": Vector2i(1, 0), "ang": 0.0},
		"up": {"rows": PE_COE_FLAT, "toe": Vector2i(15, 6), "ankle": Vector2i(1, 0), "ang": -90.0},
		"kneel": {"rows": PE_COE_FLAT, "toe": Vector2i(15, 6), "ankle": Vector2i(1, 0), "ang": 180.0}}

# ================================================================================================ VISITANTE: cabeça (à mão)
## Máscara de borracha de perfil (para a direita), 15x17, âncora (7,8). Lisa demais e redonda demais, com BRILHO de látex (y),
## sobrancelha pintada (b), o OLHO VAZADO da máscara (o buraco escuro O com o brilho verde G lá dentro), nariz de boneco,
## sorriso fixo pintado (x), o BIGODE DE CABEÇA PARA BAIXO (m: as pontas viradas para cima, embaixo do lábio), a costura
## lateral (j) e o ZÍPER nas costas da nuca (z = dentes, Z = puxador). Cabelo pintado (H) sob o chapéu.
const HEAD_VIS := [
	"....HHHHHH.....",
	"..HHHhhhhhHH...",
	".HHHhhhhhhhhH..",
	"zHHHHHHHssslll.",
	"zSHHHssssyylll.",
	"zSssssbbbbblll.",
	"zSsssssOOsslll.",
	"ZSjsssOGOssllll",
	"zSjssssOsssslll",
	"zSjsssssssslllL",
	"zSjssssssssslll",
	".SjsssssxxxxxS.",
	".SSsssssssxsmm.",
	"..SssssssmmmmS.",
	"...SSsssssssS..",
	"....SSSSSSSS...",
]
const VIS_LEG := {"H": "br0", "h": "br1", "S": "sk0", "s": "sk1", "l": "sk2", "L": "y2", "y": "y2", "b": "br0",
	"O": "ink", "G": "gr3", "x": "r0", "m": "br0", "j": "sk0", "z": "st2", "Z": "st3"}

## A máscara ESCORREGOU para trás (o 1º golpe): o rosto pintado foi parar na nuca (olho vazado vazio e o sorriso tortos),
## a borda enrolada da borracha (R) e, na frente, a PELE VERDE de verdade (v/V/u) com o olho redondo amarelo de pupila
## deitada (Y/e) e as pintas que brilham (g). Nada de cabeça cinza de olho preto: é um verde-limo de bicho de brejo.
const HEAD_VIS_SLIP := [
	"..HHHHHH.......",
	"HHHhhhhhHH.....",
	"HHhhhhhhhHR....",
	"HHHHHHHHsRuuu..",
	"SHHHssyysRvvVV.",
	"SbbbbbsssRvgvVV",
	"OOsssssssRvYYvV",
	"GOssssssRvYeYvV",
	"OsssssssRvvYYvV",
	"ssssssssRvvvvvV",
	"sssssxxxRvgvvVV",
	"xxxxx.ssRvvvvV.",
	"sxsmm.ssRuvvvV.",
	"smmmmsssRuuvV..",
	".SSsssssRuuu...",
	"..SSSSSSSS.....",
]
const VIS_SLIP_LEG := {"H": "br0", "h": "br1", "S": "sk0", "s": "sk1", "l": "sk2", "y": "y2", "b": "br0", "O": "ink",
	"G": "gr3", "x": "r0", "m": "br0", "R": "br1", "u": "gr0", "v": "gr1", "V": "gr2", "g": "gr3", "Y": "y1", "e": "ink"}

## Chapéu de feltro (para a direita), 17x7, âncora (8,6): copa com o vinco, fita escura, aba curta; a antena sai da copa.
const HAT_V := [
	"....kkkkkkkk.....",
	"...kKkkkkKkkl....",
	"...kkkkkkkkkll...",
	"...ffffffffffl...",
	"..kkkkkkkkkkkll..",
	"KKKKKKKKKKKKKKKll",
	".KKKKKKKKKKKKKKK.",
]
const HAT_V_LEG := {"k": "br1", "K": "br0", "l": "br2", "f": "d1"}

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

## Luz de recorte: 1 px mais claro no escuro, na borda do lado da luz (o preto não some no fundo da noite).
func recorte(ids_skip := []) -> void:
	var lista := []
	var mapa := {"ink": "st0", "d1": "st1", "d2": "st1", "r0": "r1", "br0": "br1"}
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

## Polígono preenchido só no vazio (fica ATRÁS de tudo o que já foi desenhado): fn(pt) -> cor ou null.
func poly_atras(poly: PackedVector2Array, id: int, fn: Callable, atras := true) -> void:
	var bb := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		bb = bb.expand(q)
	for y in range(int(bb.position.y) - 1, int(bb.end.y) + 2):
		for x in range(int(bb.position.x) - 1, int(bb.end.x) + 2):
			var pt := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(pt, poly):
				continue
			if atras and M.idat(x, y) != 0 and M.idat(x, y) != id:
				continue
			var c = fn.call(pt, x, y)
			if c != null:
				P.put(x, y, c, id)

# ================================================================================================ CORNÉLIO
func build_cornelio() -> Dictionary:
	var s := 1.3
	var sl := [[-0.2, -6.0, 4.6], [-0.1, -6.8, 5.8], [0.08, -6.8, 7.0], [0.3, -6.0, 8.0], [0.55, -6.0, 8.2],
		[0.75, -6.8, 7.8], [0.9, -7.0, 6.8], [1.0, -5.6, 4.8], [1.07, -3.6, 3.0]]
	var o := {"lu": 11.5 * s, "lf": 12.0 * s, "lt": 15.5 * s, "ls": 17.5 * s,
		"skin": ["g1", "g2", "g3"], "hair": ["g1", "g2"], "brow": "d2",
		"head_side": HEAD_CORN, "head_anchor_side": Vector2i(11, 9),
		"faces_side": M.faces_of(HEAD_CORN, Vector2i(15, 8), Vector2i(19, 13)), "head_legend_extra": CORN_LEG,
		"top": "tank", "shirt": K_TOP,
		"bottom": "pants", "shorts": K_SHORTS, "band": K_BAND, "pants_add": 0.3,
		"shoes": ["g0", "g1", "g2", "g3", "d2"], "socks": "", "shoe_maps": pe_coelho(),
		"glove": "plain", "glove_ramp": ["g2", "g3", "white"],
		"sl_side": sl, "shoulder": 1.2, "hip_w": 1.05, "belly": 0.6,
		"arm_r": [3.8, 3.0, 3.0, 2.3], "leg_r": [6.6, 4.2, 3.0, 1.9]}
	return P.build(o)

## Capa de veludo: presa na gola alta atrás do pescoço, cai pelas costas até a canela e abre para trás (sw = balanço).
## Fora vermelho-escuro com volume; o forro AMARELO-LUA aparece na borda virada de trás.
func capa(ctx: Dictionary, sw: float, aberta := 0.0) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var down := -dn
	var ln := (top - hip).length()
	var A := top + fr * -1.0 + down * 0.5
	var pts := PackedVector2Array([
		A + fr * 2.0,
		A + fr * -6.0 + down * 2.0,
		A + fr * (-10.0 - sw * 0.3) + down * (ln * 0.7),
		A + fr * (-15.0 - sw - aberta) + down * (ln * 1.5),
		A + fr * (-18.0 - sw * 1.4 - aberta) + down * (ln * 2.15),
		A + fr * (-9.0 - sw * 0.8 - aberta * 0.5) + down * (ln * 2.25),
		A + fr * (-2.0 - sw * 0.3) + down * (ln * 2.2),
		A + fr * 1.0 + down * (ln * 1.2),
	])
	var lin_a: Vector2 = pts[3]
	var lin_b: Vector2 = pts[4]
	var lin_c: Vector2 = pts[5]
	poly_atras(pts, 18, func(pt: Vector2, x: int, y: int):
		var q := pt - A
		var uu := q.dot(down) / (ln * 2.2)
		var ss := q.dot(fr)
		var db := minf((pt - Geometry2D.get_closest_point_to_segment(pt, lin_a, lin_b)).length(),
			(pt - Geometry2D.get_closest_point_to_segment(pt, lin_b, lin_c)).length())
		if db < 1.3 and uu > 0.45:
			return "y1" if db < 0.7 else "y0"
		# dobras verticais do veludo
		var fold := sin(ss * 0.9 + uu * 2.0)
		var c := "r1"
		if fold > 0.6 and uu > 0.15:
			c = "r2" if hashf(x, y, 5) < 0.35 else "r1"
		elif fold < -0.55:
			c = "r0"
		if ss > -3.0:
			c = "r0"
		return c)

func gola(ctx: Dictionary) -> void:
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var hd: Vector2 = ctx.hd
	# gola alta atrás da nuca: sobe do ombro até a altura da orelha, abre para trás
	var b0 := top + fr * -2.0 + dn * 1.0
	var poly := PackedVector2Array([b0 + fr * 3.0, b0 + fr * -6.0, b0 + fr * -9.0 + dn * 9.0, b0 + fr * -5.0 + dn * 12.0,
		b0 + fr * -1.5 + dn * 7.0])
	poly_atras(poly, 17, func(pt: Vector2, x: int, y: int):
		var q := pt - b0
		var ss := q.dot(fr)
		var uu := q.dot(dn)
		if ss < -6.5 + uu * -0.2:
			return "y1"
		if ss > -2.5:
			return "y0"
		return "r1" if uu > 5.0 else "r0")

func cornelio_hooks(p: Dictionary) -> Dictionary:
	var sw := float(p.get("cape_sw", 0.0))
	var ab := float(p.get("cape_open", 0.0))
	var hat: String = str(p.get("hat", "head"))
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	var hat_rot: float = p.get("hat_rot", 0.0)
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		capa(ctx, sw, ab)
		gola(ctx)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if hat == "head":
			var hd: Vector2 = ctx.hd
			P.pmap(41, HAT_C, HAT_C_LEG, hd + P.rotv(V(0.0, -6.0), ctx.hrot) + hat_off, Vector2i(9, 13), float(ctx.hrot) - 7.0 + hat_rot)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		# pelo: volume no corpo, braços e pernas (perto mais claro, longe mais escuro)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.NEAR_THIGH, P.NEAR_SHIN, P.NEAR_SHOE], ["g0", "g1", "g2", "g3", "d2"] + K_SHORTS + K_TOP + [K_BAND], PELO, 4.5, 0.02, 0.55)
		M.volume([P.FAR_UP, P.FAR_FORE, P.FAR_THIGH, P.FAR_SHIN, P.FAR_SHOE], ["g0", "g1", "g2", "g3", "d2"] + K_SHORTS + K_TOP + [K_BAND], PELO_ESC, 3.5, -0.05, 0.5)
		# almofada escura embaixo do pé comprido (a sola de coelho)
		for sid in [P.NEAR_SHOE, P.FAR_SHOE]:
			M.each([sid], func(x: int, y: int, id: int):
				if M.idat(x, y + 1) == 0 and M.idat(x, y - 1) == sid:
					return "d2" if sid == P.NEAR_SHOE else "d1"
				return null)
		# colete vermelho (do peito à cintura, aberto na frente mostrando o peito claro) + gravata-borboleta preta
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 10)
			if t > 1.0:
				return null
			if t > 0.9 and ef <= 4:
				return "ink" if (ef <= 2) else "d1"                     # gravata-borboleta
			if t > 0.22 and t < 0.95 and ef <= 3:
				var e2 := Vector2(float(ef) / 3.0, (t - 0.55) / 0.4).length()
				return "white" if e2 < 0.6 else "cream"                 # peito claro de coelho
			if t > 0.12 and t < 0.92:
				var nm: String = M.cname(x, y)
				var k := PELO.find(nm)
				var c: String = COLETE[clampi(k, 0, 4)]
				if ef == 4 and int(t * 40.0) % 5 == 0:
					return "y1"                                         # botões de latão
				if ef == 4:
					return "r0"                                         # borda do colete
				if t < 0.16:
					return "r0"                                         # barra do colete (pontas)
				return c
			return null)
		# barriga clara entre o colete e a coxa
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 10)
			if t <= 0.12 and ef <= 4:
				return "cream" if ef > 1 else "g3"
			return null)
		M.juntas_grossas(4.5)
		if hat == "hand":
			var hf: Vector2 = ctx.hf
			cartola_na_mao(hf)
			_boca = V(FW - 1 - (hf.x + 13.0), hf.y - 1.0)
		# rabinho redondo de algodão aparecendo atrás, abaixo da capa
		recorte([18, 17])
	return p

func cornelio(p: Dictionary, tag: String, size := Vector2i(FW, FH), piv := PIV) -> Image:
	var b := build_cornelio()
	M.cfg(size, piv)
	cornelio_hooks(p)
	return P.fight_frame(b, p, tag, size, piv)

const CORN_BASE := {"hip": Vector2(0, -46), "top": Vector2(3, -78), "head": Vector2(9, -91), "hrot": 0.0,
	"sf": Vector2(5, -75), "sb": Vector2(-1, -76), "toef": Vector2(22, -1), "toeb": Vector2(-9, -1),
	"kf": Vector2(1.0, 0.2), "kb": Vector2(1.0, 0.2), "pf": Vector2(-0.4, 1.0), "pb": Vector2(-0.3, 1.0), "face": "normal"}

func pose(base: Dictionary, o: Dictionary) -> Dictionary:
	var d := base.duplicate()
	for k in o:
		d[k] = o[k]
	return d

func cornelio_guarda() -> Image:
	var p := pose(CORN_BASE, {"hf": V(29, -77), "hb": V(24, -87), "shoeb": "ball", "cape_sw": 1.0})
	return flipped(cornelio(p, "Cornelio guarda"))

func cornelio_soco() -> Image:
	var p := pose(CORN_BASE, {"hip": V(3, -44), "top": V(12, -74), "head": V(19, -86), "hrot": 8.0, "sf": V(15, -72), "sb": V(6, -74),
		"hf": V(47, -78), "hb": V(22, -78), "toef": V(28, -1), "toeb": V(-12, -1), "shoeb": "ball", "cape_sw": 5.0, "cape_open": 5.0,
		"pf": V(-0.2, 1.0), "face": "normal"})
	return flipped(cornelio(p, "Cornelio soco"))

# ================================================================================================ VISITANTE
func build_visitante() -> Dictionary:
	var s := 1.12
	var sl := [[-0.2, -4.6, 3.4], [-0.1, -5.0, 3.8], [0.08, -4.8, 3.8], [0.3, -4.0, 3.6], [0.55, -4.4, 4.2],
		[0.75, -5.0, 4.8], [0.9, -5.0, 4.6], [1.0, -4.0, 3.6], [1.07, -2.8, 2.2]]
	var o := {"lu": 13.5 * s, "lf": 14.5 * s, "lt": 19.0 * s, "ls": 18.5 * s,
		"skin": ["sk0", "sk1", "sk2"], "hair": ["br0", "br1"], "brow": "br0",
		"head_side": HEAD_VIS, "head_anchor_side": Vector2i(7, 8),
		"faces_side": {"normal": {}}, "head_legend_extra": VIS_LEG,
		"top": "tshirt", "shirt": K_TOP, "sleeve_long": false, "sleeve_t": 0.55,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.5,
		"shoes": ["br0", "br1", "br2", "y2", "ink"], "socks": "d1",
		"glove": "plain", "glove_ramp": ["sk0", "sk1", "sk2"],
		"sl_side": sl, "shoulder": 0.92, "hip_w": 0.9, "belly": -0.4,
		"arm_r": [2.4, 1.9, 2.0, 1.6], "leg_r": [3.2, 2.4, 2.2, 1.5]}
	return P.build(o)

func visitante_hooks(p: Dictionary) -> Dictionary:
	var slip: bool = p.get("slip", false)
	var hat_off: Vector2 = p.get("hat_off", Vector2.ZERO)
	var hat_rot: float = p.get("hat_rot", 0.0)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var hd: Vector2 = ctx.hd
		var hp: Vector2 = hd + P.rotv(V(0.0, -6.0), ctx.hrot) + hat_off
		var hr: float = float(ctx.hrot) + hat_rot
		# antena furando a copa: haste fina torta e a bolinha que brilha
		var base: Vector2 = hp + P.rotv(V(1, -6), hr)
		var pts := [base, base + P.rotv(V(1, -3), hr), base + P.rotv(V(3, -6), hr), base + P.rotv(V(4, -8), hr)]
		for i in 3:
			var a: Vector2 = pts[i]
			var e: Vector2 = pts[i + 1]
			for k in 5:
				var q := a.lerp(e, float(k) / 4.0)
				P.put(int(q.x), int(q.y), "st3" if i < 2 else "st2", 42)
		var tip: Vector2 = pts[3]
		for o in [[0, 0, "y2"], [1, 0, "gr3"], [0, -1, "gr3"], [1, -1, "gr2"], [-1, 0, "gr2"], [0, 1, "gr2"], [1, 1, "gr1"]]:
			P.put(int(tip.x) + int(o[0]), int(tip.y) + int(o[1]), o[2], 42)
		P.pmap(41, HAT_V, HAT_V_LEG, hp, Vector2i(8, 6), hr)
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		var fr: Vector2 = ctx.fr
		var dn: Vector2 = ctx.dn
		# látex: volume com brilho (a borracha brilha mais que pele)
		M.volume([P.TORSO, P.NEAR_UP, P.NEAR_FORE, P.NEAR_THIGH, P.NEAR_SHIN], ["sk0", "sk1", "sk2"], LATEX, 3.0, 0.02, 0.7)
		M.volume([P.FAR_UP, P.FAR_FORE, P.FAR_THIGH, P.FAR_SHIN], ["sk0", "sk1", "sk2", "br0"], LATEX, 2.5, -0.2, 0.6)
		# camisa social branca, gravata vermelha comprida, bolso
		M.volume([P.TORSO, P.NEAR_UP], K_TOP, CAMISA, 4.0, 0.0, 0.55)
		M.volume([P.FAR_UP], K_TOP + ["ink"], ["g1", "g2", "g3", "cream"], 3.0, -0.1, 0.5)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in CAMISA:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			var ef: int = M.to_bg(x, y, fr, 9)
			if ef <= 2 and t > 0.28 and t < 1.0:
				if t > 0.93:
					return "r0"                                  # nó
				return "r2" if (ef == 1 and int(t * 30.0) % 4 != 0) else "r1"
			if ef == 3 and t > 0.3 and int(t * 40.0) % 6 == 0:
				return "g2"                                      # botões
			return null)
		# calção xadrez puxado alto + cinto com fivela grande
		M.volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, XADREZ, 3.5, 0.0, 0.5)
		M.volume([P.FAR_THIGH], K_SHORTS + ["ink"], ["ink", "b0", "b0", "b1"], 3.0, -0.1, 0.5)
		# xadrez: faixas largas mais claras nas duas direções e o fio amarelo cruzando (tecido de loja barata)
		M.each([P.TORSO, P.NEAR_THIGH, P.FAR_THIGH], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in XADREZ + ["ink"] or nm == "ink" and id == P.TORSO:
				return null
			var far: bool = id == P.FAR_THIGH
			var bx: bool = posmod(x, 6) < 2
			var by: bool = posmod(y, 6) < 2
			if posmod(x, 6) == 4 and posmod(y, 6) == 4:
				return "b1" if far else "y0"
			if bx and by:
				return "b2" if far else "b3"
			if bx or by:
				return M.shift(nm, XADREZ, 1) if not far else "b1"
			return null)
		M.each([P.TORSO], func(x: int, y: int, id: int):
			if M.cname(x, y) != K_BAND:
				return null
			var ef: int = M.to_bg(x, y, fr, 9)
			if ef <= 3:
				return "y1" if ef == 2 else "y0"
			return "br1")
		# luvas de borracha da fantasia: cor do látex, brilho, e os TRÊS dedos (2 vincos na frente do punho)
		for pr in [[P.NEAR_GLOVE, ctx.elf, ctx.hf, false], [P.FAR_GLOVE, ctx.elb, ctx.hb, true], [P.FAR_GLOVE_FRONT, ctx.elb, ctx.hb, true]]:
			var gid: int = pr[0]
			M.each([gid], func(x: int, y: int, id: int):
				var nm: String = M.cname(x, y)
				var k := ["sk0", "g1", "sk1", "g3", "sk2", "white"].find(nm)
				if k < 0:
					return null
				return ["sk0", "sk0", "sk1", "sk0", "sk2", "sk2"][k] if pr[3] else ["sk0", "sk0", "sk1", "sk0", "sk2", "y2"][k])
			var el: Vector2 = pr[1]
			var hand: Vector2 = pr[2]
			var d := (hand - el).normalized()
			var n := Vector2(-d.y, d.x)
			var tip := -999.0
			for y in P.ch:
				for x in P.cw:
					if M.idat(x, y) == gid:
						tip = maxf(tip, (Vector2(x + 0.5, y + 0.5) - hand).dot(d))
			if tip < -900.0:
				continue
			M.each([gid], func(x: int, y: int, id: int):
				var q := Vector2(x + 0.5, y + 0.5) - hand
				var prj := q.dot(d)
				var la := q.dot(n)
				if prj > tip - 4.5 and prj < tip - 0.2:
					for kk in [-1.3, 1.3]:
						if absf(la - kk) < 0.5:
							return "br1" if pr[3] else "sk0"
				if prj > tip - 6.0 and prj < tip - 4.6 and absf(la) < 3.0:
					return null
				return null)
		# pescoço comprido de borracha: as DOBRAS (anéis) e a costura
		var hd: Vector2 = ctx.hd
		M.each([P.TORSO], func(x: int, y: int, id: int):
			var nm: String = M.cname(x, y)
			if not nm in LATEX:
				return null
			var t: float = M.tcoord(x, y, ctx).x
			if t > 1.02 and posmod(y, 3) == 0:
				return M.shift(nm, LATEX, -1)
			return null)
		# brilho de látex: 1 px quase branco no alto do ombro e do joelho (borracha brilha diferente de pele)
		M.each([P.NEAR_UP, P.NEAR_SHIN, P.NEAR_FORE], func(x: int, y: int, id: int):
			if M.cname(x, y) == "sk2" and hashf(x, y, 11) < 0.22:
				return "y2"
			return null)
		M.juntas_grossas(3.5)
		recorte()
	return p

func visitante(p: Dictionary, tag: String, size := Vector2i(FW, FH), piv := PIV) -> Image:
	var b := build_visitante()
	if p.get("slip", false):
		b["head_side"] = HEAD_VIS_SLIP
		b["head_legend_extra"] = VIS_SLIP_LEG
	M.cfg(size, piv)
	visitante_hooks(p)
	return P.fight_frame(b, p, tag, size, piv)

const VIS_BASE := {"hip": Vector2(0, -44), "top": Vector2(1, -71), "head": Vector2(5, -89), "hrot": 0.0,
	"sf": Vector2(3, -68), "sb": Vector2(-2, -69), "toef": Vector2(17, -1), "toeb": Vector2(-6, -1),
	"kf": Vector2(1.0, 0.1), "kb": Vector2(1.0, 0.1), "pf": Vector2(0.4, 1.0), "pb": Vector2(0.3, 1.0), "face": "normal"}

func visitante_guarda() -> Image:
	var p := pose(VIS_BASE, {"hf": V(24, -70), "hb": V(16, -78)})
	return flipped(visitante(p, "Visitante guarda"))

func visitante_slip() -> Image:
	var p := pose(VIS_BASE, {"hip": V(-2, -44), "top": V(-5, -70), "head": V(-3, -88), "hrot": -14.0, "slip": true,
		"hf": V(-8, -79), "hb": V(16, -58), "pf": V(1.0, 0.3), "pb": V(0.2, 1.0), "hat_off": V(-3, -2), "hat_rot": -18.0,
		"toef": V(13, -1), "toeb": V(-9, -1), "shoef": "ball"})
	return flipped(visitante(p, "Visitante mascara"))

# ================================================================================================ CORNÉLIO: o momento
## Guarda o Magno na cartola: agachado, a cartola de BOCA PARA A FRENTE na luva da frente (segura pela copa), a luva de trás
## no alto fazendo o gesto, a capa aberta pelo vento do truque. Sem cartola na cabeça: as raízes das orelhas aparecem.
func cornelio_momento() -> Image:
	var p := pose(CORN_BASE, {"hip": V(-2, -40), "top": V(4, -70), "head": V(9, -83), "hrot": 4.0, "sf": V(7, -67), "sb": V(-1, -68),
		"hf": V(30, -52), "hb": V(-6, -100), "pb": V(-1.0, 0.2), "toef": V(24, -1), "toeb": V(-14, -1), "shoeb": "ball",
		"kf": V(1.0, -0.2), "cape_sw": 7.0, "cape_open": 9.0, "hat": "hand", "gkb": "up"})
	return flipped(cornelio(p, "Cornelio momento"))

## A cartola deitada na mão (boca para a frente) e a boca escura com o brilho do truque. Chamado no fim do quadro.
func cartola_na_mao(hf: Vector2) -> void:
	var hm := hf + V(9, -1)
	P.pmap(63, HAT_C, HAT_C_LEG, hm, Vector2i(9, 13), -90.0)
	# boca: elipse escura e o forro roxo lá dentro, com a borda iluminada
	for y in range(int(hm.y) - 10, int(hm.y) + 11):
		for x in range(int(hm.x) - 2, int(hm.x) + 6):
			var e := Vector2((x + 0.5 - (hm.x + 1.5)) / 3.0, (y + 0.5 - hm.y) / 8.4).length()
			if e > 1.0:
				continue
			var c := "ink"
			if e > 0.8:
				c = "y2" if y < int(hm.y) - 2 else ("y1" if y < int(hm.y) + 3 else "y0")
			elif e > 0.55:
				c = "p1" if y < int(hm.y) else "p0"
			elif e < 0.3:
				c = "p0"
			P.put(x, y, c, 64)

const ESTRELA := [[0, 0, "y2"], [1, 0, "y1"], [-1, 0, "y1"], [0, 1, "y1"], [0, -1, "y1"]]

## Puxa o Magno caído para dentro da cartola: cada pixel de destino busca a fonte mais longe da boca (comprime e gira em
## espiral para dentro); perto da boca some. h = boca da cartola, r = alcance do truque.
func sugar(src: Image, h: Vector2, r: float, giro: float) -> Image:
	var w := src.get_width()
	var hh := src.get_height()
	var out := Image.create_empty(w, hh, false, Image.FORMAT_RGBA8)
	for y in hh:
		for x in w:
			var q := Vector2(x + 0.5, y + 0.5) - h
			var d := q.length()
			var k := clampf(d / r, 0.0, 1.0)
			if d < 5.0:
				continue
			var s := lerpf(0.3, 1.0, k * k * (3.0 - 2.0 * k))
			var a := (1.0 - k) * (1.0 - k) * giro
			var pq := h + q.rotated(-a) / s
			var sx := int(floor(pq.x))
			var sy := int(floor(pq.y))
			if sx < 0 or sy < 0 or sx >= w or sy >= hh:
				continue
			var c := src.get_pixel(sx, sy)
			if c.a < 0.5:
				continue
			# perto da boca o corpo esfria e escurece (entrando na sombra da cartola)
			if k < 0.35:
				c = L.shade(c, -1)
			out.set_pixel(x, y, c)
	return out

## Linhas do redemoinho: arcos que entram em espiral na boca da cartola (pontilhado, branco e roxo) + cartas voando.
func redemoinho(im: Image, h: Vector2, r: float) -> void:
	# o funil de luz: cone pontilhado que sai da boca e abre até o Magno (mais denso perto da boca)
	for y in range(int(h.y) - 40, int(h.y) + 40):
		for x in range(int(h.x) - 110, int(h.x)):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			var t := (h.x - float(x)) / 110.0
			var hw := 7.0 + t * 30.0
			var ed := absf(float(y) - h.y + t * 6.0) / hw
			if ed > 1.0:
				continue
			var dens := (1.0 - t) * 0.55 * (1.0 - ed * ed)
			if M.bayer(x, y) < dens:
				var b := im.get_pixel(x, y)
				im.set_pixel(x, y, b.lerp(L.col("p2" if ed > 0.5 else "y2"), 0.45))
	for i in 5:
		var a0 := float(i) * TAU / 5.0 + 0.4
		for k in 60:
			var t := float(k) / 60.0
			var rr := lerpf(r, 6.0, t)
			var a := a0 + t * 3.2
			var q := h + Vector2(cos(a) * rr * 1.25, sin(a) * rr * 0.55)
			if q.x > h.x + 2.0:
				continue
			if k % 6 > 3:
				continue
			var c := "white" if t > 0.55 else ("y2" if i % 2 == 0 else "p2")
			var px := int(q.x)
			var py := int(q.y)
			if px >= 0 and py >= 0 and px < im.get_width() and py < im.get_height():
				var b := im.get_pixel(px, py)
				fx(im, px, py, c, 0.9 if b.a > 0.0 else 1.0)
	# cartas voando para dentro (brancas com o naipe vermelho), girando
	for cd in [[V(-40, -26), 20.0], [V(-58, -8), -30.0], [V(-26, 6), 60.0], [V(-70, -30), 10.0]]:
		var c0: Vector2 = h + (cd[0] as Vector2)
		var ang: float = deg_to_rad(cd[1])
		for yy in range(-3, 4):
			for xx in range(-2, 3):
				var q := c0 + Vector2(xx, yy).rotated(ang)
				var c := "white"
				if absi(xx) == 2 or absi(yy) == 3:
					c = "g3"
				if xx == 0 and yy == 0:
					c = "r2"
				fx(im, int(round(q.x)), int(round(q.y)), c)
	for st in [V(-12, -14), V(-30, 12), V(-48, -20), V(-6, 10), V(-66, 4)]:
		var c1: Vector2 = h + st
		for o in ESTRELA:
			fx(im, int(c1.x) + int(o[0]), int(c1.y) + int(o[1]), o[2])

# ================================================================================================ VISITANTE: o soco quica
## Leva o soco na barriga de borracha: o tronco cede para trás, os braços abrem, o chapéu pula (a antena treme).
func visitante_quica() -> Image:
	var p := pose(VIS_BASE, {"hip": V(-3, -44), "top": V(-7, -70), "head": V(-4, -88), "hrot": -6.0,
		"hf": V(10, -99), "hb": V(-12, -93), "pf": V(-1.0, 0.0), "pb": V(-1.0, 0.2), "gkb": "up", "hat_off": V(1, -7), "hat_rot": 16.0,
		"toef": V(15, -1), "toeb": V(-8, -1), "shoeb": "ball", "gkf": "up"})
	return flipped(visitante(p, "Visitante quica"))

# ================================================================================================ peças do jogo (só leitura)
func vulto(acao: String, i: int) -> Image:
	var body: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_body.png" % acao)
	var head: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_%s_disc_head_short.png" % acao)
	var f := body.get_region(Rect2i(i * PFW, 0, PFW, PFH))
	f.blend_rect(head.get_region(Rect2i(i * PFW, 0, PFW, PFH)), Rect2i(0, 0, PFW, PFH), Vector2i.ZERO)
	return f

func magno(acao: String, i: int) -> Image:
	return P.load_png(R + "assets/sprites/opponents/night_w1/night_w1_%s.png" % acao).get_region(Rect2i(i * FW, 0, FW, FH))

func coelhinho() -> Image:
	return P.load_png(R + "assets/sprites/opponents/night_w1/night_w1_rabbit.png").get_region(Rect2i(0, 0, 32, 56))

# ================================================================================================ cenas
const LUA_CROP := Rect2i(120, 150, 330, 196)
const LUA_CHAO := 168

## A: no Circo Lua Torta (a arena da 10a). O Magno caído é puxado para dentro da cartola; o vulto assiste do canto.
func cena_cartola(fr: Dictionary) -> Image:
	var ar: Image = P.load_png(R + "assets/sprites/chave_mundial/arena_noite_mundial_bg.png")
	var im: Image = ar.get_region(LUA_CROP)
	var fl := LUA_CHAO
	# vulto à esquerda, no canto dele
	var vx := 52
	sombra(im, vx, fl, 15)
	blit(im, vulto("idle", 0), vx - PPIV.x, fl - PPIV.y)
	# Cornélio à direita (virado para a esquerda), a cartola de boca para o Magno
	var cx := 262
	var co: Image = fr.cm
	sombra(im, cx, fl, 22)
	# boca da cartola na tela (o quadro foi espelhado): pivô do quadro 64 -> cx
	var hm: Vector2 = fr.cm_boca
	var boca := V(cx - PIV_FLIPX + hm.x, fl - PIV.y + hm.y)
	# o Magno caído entre os dois, puxado para a boca
	var mg := magno("ko", 4)
	var camada := Image.create_empty(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8)
	camada.blend_rect(mg, Rect2i(0, 0, FW, FH), Vector2i(150 - 64, fl + 1 - 130))
	var sug := sugar(camada, boca, 120.0, 1.3)
	sombra(im, 150, fl, 26)
	blit(im, sug, 0, 0)
	blit(im, co, cx - PIV_FLIPX, fl - int(PIV.y))
	redemoinho(im, boca, 70.0)
	return im

## B: o soco quica. Campinho à noite, o disco parado lá no alto com a luz de baixo acesa.
func cena_boing(fr: Dictionary) -> Image:
	var W := 250
	var H := 170
	var fl := 150
	var im := painel(W, H, "b0")
	# céu com degradê pontilhado e estrelas
	for y in fl:
		for x in W:
			var t := float(y) / float(fl)
			var c := "ink" if t < 0.35 else ("d1" if t < 0.7 else "b0")
			if t >= 0.3 and t < 0.4 and M.bayer(x, y) > (t - 0.3) / 0.1:
				c = "ink"
			elif t >= 0.65 and t < 0.75 and M.bayer(x, y) > (t - 0.65) / 0.1:
				c = "d1"
			fx(im, x, y, c)
			if hashf(x, y, 3) < 0.004 and y < 80:
				fx(im, x, y, "g3" if hashf(x, y, 4) < 0.5 else "white")
	# o disco voador parado no alto, com a luz verde de baixo
	disco(im, V(200, 26))
	# morro com as casas apagadas e o alambrado
	for x in W:
		var hy := int(118.0 - 10.0 * sin(float(x) * 0.02 + 0.6) - 4.0 * sin(float(x) * 0.07))
		for y in range(hy, fl):
			fx(im, x, y, "ink")
	for cs in [[14, 108, 14, 10], [36, 104, 10, 12], [58, 110, 16, 9], [120, 112, 12, 9], [150, 106, 14, 12]]:
		L.R(im, cs[0], cs[1], cs[2], cs[3], "d1")
		fx(im, cs[0] + 3, cs[1] + 4, "d2")
		fx(im, cs[0] + 4, cs[1] + 4, "d2")
	# grama e o anel queimado da luz do disco
	for y in range(fl - 22, H):
		for x in W:
			var c2 := "gr0" if (hashf(x, y, 9) < 0.7 or y > fl) else "d2"
			if y < fl - 16 and M.bayer(x, y) < 0.5:
				c2 = "d1"
			fx(im, x, y, c2)
	for x in range(30, 230):
		var e := absf((float(x) - 130.0) / 100.0)
		var yy := fl - 4 + int(e * e * 2.0)
		fx(im, x, yy, "gr1" if x % 3 != 0 else "gr2")
	# alambrado na frente (losangos de arame, poste)
	for x in W:
		for y in range(fl - 34, fl - 20):
			if (x + y) % 6 == 0 or (x - y + 300) % 6 == 0:
				var b := im.get_pixel(x, y)
				fx(im, x, y, "st0", 0.55 if b.a > 0.0 else 1.0)
	# os dois lutadores
	var vx := 70
	var sx := 113
	sombra(im, vx, fl, 15)
	sombra(im, sx, fl, 18)
	var vis: Image = fr.vq
	blit(im, vis, sx - PIV_FLIPX, fl - int(PIV.y))
	blit(im, vulto("jab", 1), vx - PPIV.x, fl - PPIV.y)
	# ponto do contato: a frente da luva do vulto no quadro do jab (mão da frente 31,-61)
	var ct := V(vx + 31 + 7, fl - 61)
	ondas(im, ct, vis, sx)
	# o rastro do quique: arcos de volta atrás da luva
	for i in 3:
		var r0 := 8.0 + float(i) * 5.0
		for k in 14:
			var a := PI * 0.55 + float(k) / 13.0 * PI * 0.9
			var q := ct + V(-6, 0) + Vector2(cos(a) * r0, sin(a) * r0 * 0.7)
			if k % 4 == 3:
				continue
			fx(im, int(q.x), int(q.y), "white" if i == 0 else "st3")
	boing(im, 56, 12)
	return im

func sombra(im: Image, x: int, fl: int, rx: int) -> void:
	for y in range(fl - 1, fl + 3):
		for xx in range(x - rx, x + rx + 1):
			var e := Vector2(float(xx - x) / float(rx), float(y - fl - 1) / 2.2).length()
			if e <= 1.0 and xx >= 0 and xx < im.get_width() and y < im.get_height():
				if e < 0.7 or (xx + y) % 2 == 0:
					im.set_pixel(xx, y, L.shade(im.get_pixel(xx, y), -1))

## Ondas na borracha: anéis claros/escuros em volta do contato, só por cima do corpo do Visitante.
func ondas(im: Image, ct: Vector2, vis: Image, sx: int) -> void:
	for y in range(int(ct.y) - 14, int(ct.y) + 15):
		for x in range(int(ct.x) - 4, int(ct.x) + 18):
			var vx := x - (sx - PIV_FLIPX)
			var vy := y - (150 - int(PIV.y))
			if vx < 0 or vy < 0 or vx >= vis.get_width() or vy >= vis.get_height():
				continue
			var c := vis.get_pixel(vx, vy)
			if c.a < 0.5 or c == L.col("ink"):
				continue
			var d := Vector2(x + 0.5 - ct.x, (y + 0.5 - ct.y) * 1.2).length()
			var ring := fmod(d, 4.0)
			if d < 2.0:
				im.set_pixel(x, y, L.shade(c, -2))
			elif d < 14.0 and ring < 1.0:
				im.set_pixel(x, y, L.shade(c, -2))
			elif d < 14.0 and ring < 2.0:
				im.set_pixel(x, y, L.col("white") if y < int(ct.y) + 2 else L.shade(c, 1))

## "BOING!" em letras de gibi: cada letra pula numa altura (a onda do quique), amarelo com contorno e sombra.
func boing(im: Image, x: int, y: int) -> void:
	var s := "BOING!"
	var xx := x
	for i in s.length():
		var ch := s[i]
		var dy := int(round(sin(float(i) * 1.3) * 4.0))
		L.text(im, ch, xx, y + dy, "y1", 2, "r0", "ink")
		xx += L.text_w(ch, 2) + 2
	# risquinhos de impacto em volta
	for tk in [[V(-4, 2), V(-8, 0)], [V(-3, 10), V(-8, 12)], [V(60, 0), V(65, -3)], [V(62, 10), V(67, 12)]]:
		var a: Vector2 = V(x, y) + (tk[0] as Vector2)
		var e: Vector2 = V(x, y) + (tk[1] as Vector2)
		for k in 6:
			var q := a.lerp(e, float(k) / 5.0)
			fx(im, int(q.x), int(q.y), "y2")

func disco(im: Image, c: Vector2) -> void:
	# cone de luz verde pontilhado até o chão
	for y in range(int(c.y) + 4, 150):
		var t := (float(y) - c.y) / (150.0 - c.y)
		var hw := 8.0 + t * 34.0
		for x in range(int(c.x - hw), int(c.x + hw) + 1):
			if x < 0 or x >= im.get_width():
				continue
			var ed := absf(float(x) - c.x) / hw
			if M.bayer(x, y) < 0.22 * (1.0 - ed) + 0.05 * (1.0 - t):
				var b := im.get_pixel(x, y)
				im.set_pixel(x, y, b.lerp(L.col("gr3"), 0.35))
	# casco: elipse prateada com a faixa de janelinhas, cúpula de vidro, luz de baixo
	for y in range(int(c.y) - 8, int(c.y) + 6):
		for x in range(int(c.x) - 22, int(c.x) + 23):
			var dx := (float(x) + 0.5 - c.x)
			var dy := (float(y) + 0.5 - c.y)
			var e := Vector2(dx / 21.0, dy / 4.6).length()
			var dome := Vector2(dx / 8.0, (dy + 4.0) / 5.0).length() <= 1.0 and dy < -2.0
			if e <= 1.0:
				var col := "st2"
				if dy < -1.5:
					col = "st3" if dx < 4.0 else "st2"
				elif dy > 1.5:
					col = "st1"
				if dy > 2.5:
					col = "st0"
				if absf(dy) < 0.8 and posmod(x, 5) == 0:
					col = "y1"
				if e > 0.88:
					col = "d2" if dy > 0.0 else "st1"
				fx(im, x, y, col)
			elif dome:
				var lit := dx < -2.0 and dy < -5.0
				fx(im, x, y, "white" if lit else ("gr2" if dy < -4.0 else "gr1"))
	for x in range(int(c.x) - 6, int(c.x) + 7):
		fx(im, x, int(c.y) + 5, "gr3")
	for x in range(int(c.x) - 4, int(c.x) + 5):
		fx(im, x, int(c.y) + 6, "y2")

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

func cabeca_zoom(rows: Array, leg: Dictionary, anchor: Vector2i, k: int, hat: Array = [], hat_leg := {}, hat_anchor := Vector2i.ZERO, hat_at := Vector2.ZERO, hat_rot := 0.0) -> Image:
	P.canvas(34, 44)
	P.pmap(40, rows, leg, Vector2(15, 24), anchor)
	if hat.size() > 0:
		P.pmap(41, hat, hat_leg, Vector2(15, 24) + hat_at, hat_anchor, hat_rot)
	var im: Image = P.finish()
	return zoom(flipped(im), k)

## Fileira de cartões no mesmo chão (3x), com régua e altura de cada um.
func fileira(im: Image, cards: Array, x: int, y: int, cw: int, chh: int, floor_y: int) -> int:
	for c in cards:
		var w: int = c[4] if c.size() > 4 else cw
		var card := cartao(c[0], c[1], c[2], w, chh, floor_y)
		var s3: Image = P.scaled(card, 3)
		blit(im, s3, x, y)
		for k2 in range(0, 13):
			var ry := y + (floor_y - k2 * 10) * 3
			if ry > y:
				L.R(im, x, ry, 6 if k2 % 5 == 0 else 3, 3, "g1")
		L.text(im, c[3], x + 6, y + 6, "white", 2, "ink")
		L.text(im, "%d PX" % altura(c[0], c[2]), x + 6, y + chh * 3 - 22, "y1", 2, "ink")
		x += s3.get_width() + 10
	return x

func fileira_1x(im: Image, cards: Array, x: int, y: int, cw: int, chh: int, floor_y: int) -> void:
	for c in cards:
		var w: int = c[4] if c.size() > 4 else cw
		blit(im, cartao(c[0], c[1], c[2], w, chh, floor_y), x, y)
		x += w + 6
	x += 20
	for c in cards:
		var w: int = c[4] if c.size() > 4 else cw
		var sc := painel(w, chh, "cream")
		var f: Image = c[0]
		sc.blend_rect(silhueta(f), Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(w / 2 - int(c[1]), floor_y - int(c[2])))
		blit(im, sc, x, y)
		x += w + 6

func prancha(fr: Dictionary) -> Image:
	var W := 1800
	var H := 6400
	var im := painel(W, H, "d1")
	titulo(im, "10B - AMOSTRA DOS 2 CHEFES: A) CORNÉLIO, O COELHO MÁGICO / B) O VISITANTE - PARA O DONO ESCOLHER", 14, 10, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_fase10b.gd) NO MESMO PROCESSO DO BENTO E DO MAGNO APROVADOS: ESQUELETO NO RIG COMUM, VOLUME COM A LUZ ÚNICA, CABEÇAS, CARTOLA, CHAPÉU E PÉS À MÃO. MESMA PALETA DE 45 CORES, SEM MODULATE. VIRADOS PARA A ESQUERDA COMO NO JOGO. NADA EM ASSETS NEM NO MANIFEST.", 14, 40, "g3", 1)
	var y := 62
	var cw := 128
	var chh := 130
	var floor_y := 122
	var vul := vulto("idle", 0)
	# ---------------------------------------------------------------- A
	L.R(im, 0, y, W, 4, "y0")
	y += 12
	titulo(im, "A) CORNÉLIO - O COELHO QUE TIRA O MÁGICO DA CARTOLA (CHEFE DE 2 FASES)", 14, y, 3, "y2")
	y += 40
	titulo(im, "A1. EM 3X, MESMO CHÃO: O VULTO (JOGADOR) / O COELHINHO DA 10A, SENTADO / CORNÉLIO DE PÉ: GUARDA / GOLPE (DIRETO) / O MAGNO (REFERÊNCIA)", 14, y, 2)
	y += 26
	var cad := painel(40, 60, "b0")
	cad = Image.create_empty(40, 60, false, Image.FORMAT_RGBA8)
	blit(cad, coelhinho(), 4, 0)
	var cards_a := [
		[vul, PPIV.x, PPIV.y, "VULTO (JOGADOR)", 100],
		[cad, 20, 52, "COELHINHO (10A)", 70],
		[fr.cg, PIV_FLIPX, int(PIV.y), "CORNÉLIO: GUARDA"],
		[fr.cs, PIV_FLIPX + 14, int(PIV.y), "CORNÉLIO: DIRETO", 150],
		[magno("idle", 0), 64, 130, "MAGNO (REFERÊNCIA)"],
	]
	fileira(im, cards_a, 14, y, cw, chh, floor_y)
	y += chh * 3 + 16
	titulo(im, "A2. EM 1X (TAMANHO REAL) E A SILHUETA (TEM QUE LER SÓ PELO CONTORNO)", 14, y, 2)
	y += 26
	fileira_1x(im, cards_a, 14, y, cw, chh, floor_y)
	y += chh + 20
	titulo(im, "A3. O MOMENTO (3X), NO CIRCO LUA TORTA: O MAGNO CAI, O COELHO SE LEVANTA E GUARDA O MÁGICO NA CARTOLA (O TRUQUE AO CONTRÁRIO)", 14, y, 2)
	y += 26
	var cc := cena_cartola(fr)
	var cc3: Image = P.scaled(cc, 3)
	blit(im, cc3, 14, y)
	var dx := 14 + cc3.get_width() + 16
	L.text(im, "O MOMENTO SOLTO (4X)", dx, y, "white", 2, "ink")
	var cm4 := zoom(fr.cm, 4)
	blit(im, cm4, dx, y + 22)
	y += maxi(cc3.get_height(), cm4.get_height() + 22) + 20
	titulo(im, "A4. ACABAMENTO AMPLIADO: GUARDA (6X), DIRETO (5X), CABEÇA COM E SEM CARTOLA (8X)", 14, y, 2)
	y += 26
	var zx := 14
	var zh := 0
	for zi in [[fr.cg, 6], [fr.cs, 5]]:
		var z6 := zoom(zi[0], zi[1])
		blit(im, z6, zx, y)
		zx += z6.get_width() + 16
		zh = maxi(zh, z6.get_height())
	var h1 := cabeca_zoom(HEAD_CORN, corn_leg_final(), Vector2i(11, 9), 8, HAT_C, HAT_C_LEG, Vector2i(9, 13), V(0, -6), -7.0)
	blit(im, h1, zx, y)
	L.text(im, "COM A CARTOLA", zx + 4, y + h1.get_height() + 4, "white", 2, "ink")
	var h2 := cabeca_zoom(HEAD_CORN, corn_leg_final(), Vector2i(11, 9), 8)
	blit(im, h2, zx, y + h1.get_height() + 30)
	L.text(im, "SEM (AS ORELHAS CAÍDAS)", zx + 4, y + h1.get_height() + 30 + h2.get_height() + 4, "white", 2, "ink")
	zh = maxi(zh, h1.get_height() + h2.get_height() + 60)
	y += zh + 24
	# ---------------------------------------------------------------- B
	L.R(im, 0, y, W, 4, "gr2")
	y += 12
	titulo(im, "B) O VISITANTE - O HOMEM QUE VEIO DE CIMA FANTASIADO DE HOMEM (O ESPELHO DO CAPIVARÃO)", 14, y, 3, "gr3")
	y += 40
	titulo(im, "B1. EM 3X, MESMO CHÃO: O VULTO (JOGADOR) / VISITANTE: GUARDA / LEVA O SOCO (O SOCO QUICA) / A MÁSCARA ESCORREGA", 14, y, 2)
	y += 26
	var cards_b := [
		[vul, PPIV.x, PPIV.y, "VULTO (JOGADOR)", 100],
		[fr.vg, PIV_FLIPX, int(PIV.y), "VISITANTE: GUARDA"],
		[fr.vq, PIV_FLIPX, int(PIV.y), "BOING!"],
		[fr.vs, PIV_FLIPX, int(PIV.y), "MÁSCARA ESCORREGOU"],
	]
	fileira(im, cards_b, 14, y, cw, chh, floor_y)
	y += chh * 3 + 16
	titulo(im, "B2. EM 1X (TAMANHO REAL) E A SILHUETA", 14, y, 2)
	y += 26
	fileira_1x(im, cards_b, 14, y, cw, chh, floor_y)
	y += chh + 20
	titulo(im, "B3. O SOCO QUICA (3X): NO CAMPINHO DO BREJO F.C., O DISCO PARADO LÁ NO ALTO. A BORRACHA FAZ ONDA E A LUVA VOLTA", 14, y, 2)
	y += 26
	var cb := cena_boing(fr)
	var cb3: Image = P.scaled(cb, 3)
	blit(im, cb3, 14, y)
	dx = 14 + cb3.get_width() + 16
	L.text(im, "A MÁSCARA ESCORREGOU (5X)", dx, y, "white", 2, "ink")
	var vs5 := zoom(fr.vs, 5)
	blit(im, vs5, dx, y + 22)
	y += maxi(cb3.get_height(), vs5.get_height() + 22) + 20
	titulo(im, "B4. ACABAMENTO AMPLIADO: GUARDA (6X), CABEÇA (8X): A MÁSCARA E O QUE TEM POR BAIXO", 14, y, 2)
	y += 26
	zx = 14
	var zg := zoom(fr.vg, 6)
	blit(im, zg, zx, y)
	zx += zg.get_width() + 16
	var hv1 := cabeca_zoom(HEAD_VIS, VIS_LEG, Vector2i(7, 8), 8, HAT_V, HAT_V_LEG, Vector2i(8, 6), V(0, -6), 0.0)
	blit(im, hv1, zx, y)
	L.text(im, "A MÁSCARA", zx + 4, y + hv1.get_height() + 4, "white", 2, "ink")
	var hv2 := cabeca_zoom(HEAD_VIS_SLIP, VIS_SLIP_LEG, Vector2i(7, 8), 8)
	blit(im, hv2, zx + hv1.get_width() + 16, y)
	L.text(im, "ESCORREGOU", zx + hv1.get_width() + 20, y + hv2.get_height() + 4, "white", 2, "ink")
	y += maxi(zg.get_height(), hv1.get_height() + 30) + 24
	# ---------------------------------------------------------------- notas
	titulo(im, "O QUE CADA UM MOSTRA", 14, y, 2)
	y += 26
	var notas := [
		"A) CORNÉLIO: O MESMO COELHO CINZA DA 10A (ORELHA CAÍDA ATÉ O OMBRO, PÁLPEBRA PESADA DE TÉDIO, FOCINHO E PEITO CLAROS, DENTINHOS), AGORA DE PÉ E MAIOR QUE O MAGNO: %d PX COM A CARTOLA (O MAGNO TEM %d, O VULTO %d). PEITO DE BARRIL, COXA GROSSA DE SALTO, PÉ COMPRIDO DE COELHO COM O CALCANHAR NO AR, LUVAS BRANCAS DE MÁGICO (AS MESMAS DO MAGNO). COLETE VERMELHO DE PICADEIRO COM BOTÕES DE LATÃO E GRAVATA-BORBOLETA, CAPA DE VELUDO VERMELHO COM O FORRO AMARELO-LUA E A GOLA ALTA, CARTOLA AMASSADA E TORTA COM A MEIA-LUA DE LATÃO NA FAIXA E A CARTA DE COPAS PRESA. NÃO FALA: O ROSTO NÃO MUDA (É A GRAÇA)." % [altura(fr.cg, int(PIV.y)), altura(magno("idle", 0), 130), altura(vul, PPIV.y)],
		"MOMENTO: AGACHADO, A CARTOLA DE BOCA PARA A FRENTE NA LUVA DA FRENTE, A LUVA DE TRÁS NO ALTO FAZENDO O GESTO, A CAPA ABERTA PELO VENTO DO TRUQUE. O MAGNO CAÍDO (O QUADRO REAL DE K.O. DA 10A) É PUXADO EM ESPIRAL PARA DENTRO DA BOCA DA CARTOLA, COM AS CARTAS E AS ESTRELINHAS ENTRANDO JUNTO.",
		"B) O VISITANTE: COMPRIDO E MAGRO DEMAIS (%d PX COM A ANTENA), PESCOÇO LONGO COM AS DOBRAS DA BORRACHA, PELE DE LÁTEX ROSADA COM BRILHO, MÁSCARA DE SORRISO PINTADO E SOBRANCELHA PINTADA, O OLHO VAZADO DA MÁSCARA COM UM BRILHO VERDE LÁ DENTRO, BIGODE DE CABEÇA PARA BAIXO (EMBAIXO DO LÁBIO), ZÍPER NAS COSTAS DA NUCA, CHAPÉU DE FELTRO COM A ANTENA FURANDO A COPA, CAMISA SOCIAL DE MANGA CURTA E GRAVATA VERMELHA, CALÇÃO DE BOXE XADREZ PUXADO ALTO COM A FIVELA GRANDE, MEIA SOCIAL PRETA ATÉ O JOELHO, MOCASSIM MARROM, LUVA DE BORRACHA DE 3 DEDOS. ELE ACHA QUE ESTÁ DISFARÇADO." % altura(fr.vg, int(PIV.y)),
		"BOING!: O SOCO DO VULTO ENTRA NA BARRIGA DE BORRACHA, A BORRACHA FAZ ONDA EM ANÉIS, A LUVA VOLTA (OS ARCOS DO QUIQUE) E O CHAPÉU PULA DA CABEÇA. MÁSCARA: NO 1º GOLPE A MÁSCARA DESLIZA PARA TRÁS (O ROSTO PINTADO VAI PARAR NA NUCA, TORTO) E NA FRENTE APARECE A PELE VERDE-LIMO DE VERDADE, COM O OLHO REDONDO AMARELO DE PUPILA DEITADA E AS PINTAS QUE BRILHAM; ELE SEGURA A MÁSCARA PELA NUCA PARA ARRUMAR.",
		"ORIGINALIDADE: NENHUM COELHO, MÁGICO OU ALIENÍGENA CONHECIDO. O COELHO É O DA 10A (ORELHA CAÍDA, TÉDIO). O VISITANTE NÃO TEM CABEÇA GRANDE CINZA NEM OLHO PRETO AMENDOADO NEM ROUPA DE AGENTE: É UM BICHO VERDE DE BREJO DENTRO DE UMA FANTASIA DE LOJA COM ZÍPER (O ESPELHO DO CAPIVARÃO).",
		"QUADRO: OS DOIS CABEM NO QUADRO DOS VILÕES DA NOITE (128X136, PIVÔ 64,130, O MESMO DO MAGNO), VIRADOS PARA A ESQUERDA. É SÓ AMOSTRA: NADA FOI GRAVADO EM ASSETS NEM NO MANIFEST.",
		"AINDA PEDE PIXEL ARTIST HUMANO: O ROSTO DO COELHO NOS QUADROS DE DOR E K.O. (A ORELHA CAÍDA PRECISA BALANÇAR À MÃO), A CAPA SOLTA QUANDO VIRAR ANIMAÇÃO, O REDEMOINHO DO MOMENTO (AQUI É DEFORMAÇÃO POR CÓDIGO DO SPRITE DO MAGNO; NA FOLHA FINAL VIRAM 4 A 6 QUADROS DESENHADOS), E O ROSTO VERDE DO VISITANTE EM 1X (CADA PIXEL CONTA).",
	]
	for n in notas:
		y = _wrap(im, n, 14, y, W - 40, 2)
		y += 8
	y += 10
	return im.get_region(Rect2i(0, 0, W, y))

func corn_leg_final() -> Dictionary:
	var lg := {"S": "g1", "s": "g2", "l": "g3", "e": "ink", "b": "d2", "E": "g0", "m": "g1", "x": "ink", "o": "g2"}
	for k in CORN_LEG:
		lg[k] = CORN_LEG[k]
	return lg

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
	for pair in [["CORN", HEAD_CORN], ["HATC", HAT_C], ["VIS", HEAD_VIS], ["VISS", HEAD_VIS_SLIP], ["HATV", HAT_V]]:
		var w0 := (pair[1][0] as String).length()
		for i in (pair[1] as Array).size():
			if (pair[1][i] as String).length() != w0:
				print("AVISO %s linha %d tem %d colunas (esperado %d)" % [pair[0], i, (pair[1][i] as String).length(), w0])
	var fr := {}
	fr["cg"] = cornelio_guarda()
	fr["cs"] = cornelio_soco()
	fr["cm"] = cornelio_momento()
	fr["cm_boca"] = _boca
	fr["vg"] = visitante_guarda()
	fr["vq"] = visitante_quica()
	fr["vs"] = visitante_slip()
	for k in fr:
		if fr[k] is Image:
			var im3: Image = fr[k]
			var sobra := {}
			for yy in im3.get_height():
				for xx in im3.get_width():
					var c: String = M.cn(im3.get_pixel(xx, yy))
					if c in K_SHORTS + K_TOP + [K_BAND]:
						sobra[c] = true
			if not sobra.is_empty():
				print("AVISO %s: cor-chave sobrando %s" % [k, sobra.keys()])
			print(k, " altura ", altura(im3, int(PIV.y)))
	DirAccess.make_dir_recursive_absolute(out + "docs/arte/mockups/")
	prancha(fr).save_png(out + "docs/arte/mockups/fase10b_personagens.png")
	if conferir:
		for k in fr:
			if fr[k] is Image:
				zoom(fr[k], 6).save_png(out + "z_%s.png" % k)
		P.scaled(cena_cartola(fr), 3).save_png(out + "cena_a3.png")
		P.scaled(cena_boing(fr), 3).save_png(out + "cena_b3.png")
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out)
	quit()
