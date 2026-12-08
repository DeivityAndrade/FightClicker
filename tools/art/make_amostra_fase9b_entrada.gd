extends SceneTree
## 9b (Diretor de Arte): AMOSTRA da ENTRADA do campeão mundial Bento Arrimo, "O Poste do Cais", só o que passa no TELÃO.
## Conceito: docs/fases/fase9b-conceito-v2.md, Conceito 1 (§1.1 linha homenagem x cópia, §1.2 brief de arte).
##
## Tudo no tamanho do vidro do telão (178x56, o glass_rect da arena nacional em 231,57), paleta de 45, fonte 5x7 do jogo:
##   a. madrugada no cais: sobe correndo a ESCADA DE PEDRA DO PORTO, guindastes atrás, sol nascendo no mar (contraluz);
##   b. armazém frio: soca a pilha de SACOS DE CAFÉ no palete, bafo de frio, luz fria da janela alta;
##   c. café da manhã: a mão quebra OVO CRU no COPO AMERICANO (marmita e bandeja de ovos na mesa, guindaste na janela);
##   placa de fábrica amarela e preta "ESTÁ HÁ 14.976 DIAS SEM CAIR" e a zerada "0 DIAS SEM CAIR" (as plaquinhas velhas
##   foram tiradas: fica a marca limpa onde elas ficaram 41 anos e uma plaquinha nova, com o 0 em vermelho).
## O 4º quadro (no alto do cais) foi cortado pelo dono em 2026-12-07: a montagem tem 3 quadros.
## Bento pintado pixel a pixel (mapas MAP_A e MAP_B), sem rosto (contraluz ou de 3/4 de costas). Nada de escadaria de museu, carne, música ou frase de filme.
##
## Saída em <repo>/assets/sprites/world/ (um arquivo por peça, 1x):
##   telao_bento_montagem_a..c.png (178x56)    telao_bento_placa_14976.png / telao_bento_placa_zero.png (178x56)
##   telao_bento_placa_base_1.png = a mesma base com "DIA SEM CAIR" (singular, para 1 dia).
##   telao_bento_placa_base.png (placa sem as plaquinhas, com "ESTÁ HÁ" e "DIAS SEM CAIR": para a contagem das campanhas
##   seguintes) + telao_bento_placa_digitos.png (11 plaquinhas 14x18: 0..9 em preto e o 0 vermelho no índice 10).
##   Montagem da contagem: fileira em y 18, plaquinha 14x18, folga 2, ponto = 4 px de largura (quadrado 2x2 no pé), centrada em x.
##   telao_fita_granulado.png (2 quadros 178x56, transparente): granulado de fita velha para alternar por cima da montagem.
## E a prancha <repo>/docs/arte/mockups/fase9b_amostra_entrada.png (coluna única, 4x, para ver no celular).
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_amostra_fase9b_entrada.gd -- <repo>

const W := 178
const H := 56
const PLATE_W := 14
const PLATE_H := 18
const PLATE_GAP := 2
const DOT_W := 4
const ROW_Y := 18
const GLASS := Vector2i(231, 57)

var L
var R := ""
var report: Array = []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func bay(x: int, y: int) -> float:
	return (float(L.BAYER[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

func cname(c: Color) -> String:
	for k in L.PAL_HEX:
		if L.C[k] == c:
			return k
	return ""

## Degradê vertical em faixas, com dither só na troca de faixa.
func grad(im: Image, x0: int, y0: int, w: int, h: int, cols: Array) -> void:
	var n := cols.size() - 1
	for y in range(y0, y0 + h):
		var t := float(y - y0) / float(maxi(h - 1, 1)) * n
		var i := int(floor(t))
		var f := t - i
		if i >= n:
			i = n - 1
			f = 1.0
		f = clampf((f - 0.5) * 2.5 + 0.5, 0.0, 1.0)
		for x in range(x0, x0 + w):
			L.P(im, x, y, cols[i] if f < bay(x, y) else cols[i + 1])

func disc(im: Image, c: Vector2, r: float, col) -> void:
	for y in range(int(floor(c.y - r)) - 1, int(ceil(c.y + r)) + 2):
		for x in range(int(floor(c.x - r)) - 1, int(ceil(c.x + r)) + 2):
			if (Vector2(x + 0.5, y + 0.5) - c).length() <= r + 0.15:
				L.P(im, x, y, col)

func limb(im: Image, a: Vector2, b: Vector2, ra: float, rb: float, col) -> void:
	var n := int((b - a).length() * 3.0) + 1
	for i in n + 1:
		var t := float(i) / n
		disc(im, a.lerp(b, t), lerpf(ra, rb, t), col)

# ================================================================================================ o Bento pequeno
## Corpo de carregador em miniatura: costas de muro curvadas para a frente, cabeça baixa e à frente, braços compridos,
## antebraço mais grosso que a canela, pernas curtas, botina. Virado para a DIREITA. Unidades: ~1 px em s = 1, pés em (0,0).
## cols: near (braço/perna da frente e tronco), far (lado de trás), legs, skin, hair, fist, boot.
func bento(pose: Dictionary, s: float, cols: Dictionary) -> Image:
	var im: Image = L.blank(72, 64)
	var O := V(36, 60)
	var p := {}
	for k in pose:
		p[k] = O + (pose[k] as Vector2) * s
	# lado de trás (mais escuro)
	limb(im, p.sh + V(-1.5, 0.5) * s, p.eb, 1.4 * s, 1.3 * s, cols.far)
	limb(im, p.eb, p.hb, 1.4 * s, 1.6 * s, cols.far)
	disc(im, p.hb, 1.7 * s, cols.get("fist_far", cols.far))
	limb(im, p.hip, p.kb, 1.8 * s, 1.4 * s, cols.legs_far)
	limb(im, p.kb, p.fb, 1.4 * s, 1.1 * s, cols.legs_far)
	limb(im, p.fb + V(-0.5, -0.4) * s, p.fb + V(2.2, -0.4) * s, 0.9 * s, 0.9 * s, cols.boot)
	# tronco: quadril estreito, costas enormes (corcova) e ombro baixo na frente
	limb(im, p.hip, p.sh, 2.4 * s, 2.8 * s, cols.near)
	var hump: Vector2 = p.hip.lerp(p.sh, 0.62) + V(-1.6, -0.6) * s
	disc(im, hump, 3.4 * s, cols.near)
	# cabeça: cabelo branco rente atrás e em cima, rosto na sombra (sem feições)
	disc(im, p.hd + V(-0.6, -0.6) * s, 2.1 * s, cols.hair)
	disc(im, p.hd + V(0.4, 0.3) * s, 1.9 * s, cols.skin)
	limb(im, p.sh, p.hd + V(-0.5, 1.2) * s, 1.4 * s, 1.2 * s, cols.skin)
	# lado da frente
	limb(im, p.hip, p.kf, 1.9 * s, 1.5 * s, cols.legs)
	limb(im, p.kf, p.ff, 1.5 * s, 1.1 * s, cols.legs)
	limb(im, p.ff + V(-0.5, -0.4) * s, p.ff + V(2.4, -0.4) * s, 1.0 * s, 1.0 * s, cols.boot)
	limb(im, p.sh, p.ef, 1.6 * s, 1.4 * s, cols.near)
	limb(im, p.ef, p.hf, 1.5 * s, 1.8 * s, cols.get("forearm", cols.near))
	disc(im, p.hf, 1.9 * s, cols.fist)
	return im

## Contraluz: borda do boneco vira cor de luz onde o vizinho (na cena) é claro. Usado nos quadros de silhueta.
func rim_from_bg(scene: Image, fig: Image, at: Vector2i, rim_c: String, bright: Array, min_y := 0) -> void:
	var w := fig.get_width()
	var h := fig.get_height()
	var marks := []
	for y in range(min_y, h):
		for x in w:
			if fig.get_pixel(x, y).a <= 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				var inside: bool = q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and fig.get_pixel(q.x, q.y).a > 0.0
				if inside:
					continue
				var s: Vector2i = at + q
				if s.x < 0 or s.y < 0 or s.x >= scene.get_width() or s.y >= scene.get_height():
					continue
				if cname(scene.get_pixel(s.x, s.y)) in bright:
					marks.append(Vector2i(x, y))
					break
	scene.blend_rect(fig, Rect2i(0, 0, w, h), at)
	for m in marks:
		L.P(scene, at.x + m.x, at.y + m.y, rim_c)

func put_fig(scene: Image, fig: Image, feet: Vector2i) -> Vector2i:
	var at := feet - Vector2i(36, 60)
	return at

# ================================================================================================ cais
func crane(im: Image, x: int, base_y: int, h: int, boom: int, c: String) -> void:
	var top := base_y - h
	L.R(im, x, top, 1, h, c)
	L.R(im, x + 8, top, 1, h, c)
	L.line(im, x, base_y - 1, x + 8, top + 3, c)
	L.line(im, x + 8, base_y - 1, x, top + 3, c)
	L.R(im, x - 1, top - 3, 11, 3, c)           # casa de máquinas
	L.R(im, x - 7, top - 1, boom + 7, 1, c)      # lança sobre o mar
	L.R(im, x + 4, top - 9, 1, 6, c)             # mastro
	L.line(im, x + 4, top - 9, x - 7, top - 1, c)
	L.line(im, x + 4, top - 9, x + boom, top - 1, c)
	L.R(im, x + boom - 5, top, 1, 3, c)          # cabo e gancho
	L.R(im, x + boom - 6, top + 3, 3, 1, c)

func gull(im: Image, x: int, y: int, c: String) -> void:
	for d in [V(-2, 0), V(-1, -1), V(0, 0), V(1, -1), V(2, 0)]:
		L.P(im, x + int(d.x), y + int(d.y), c)

func sea(im: Image, hz: int, y1: int, sun_x: int, sun_w: float) -> void:
	for y in range(hz, y1):
		var k := y - hz
		for x in W:
			var c := "b1"
			if k < 2:
				c = "b2"
			elif posmod(x * 3 + y * 11, 29) < 4:
				c = "b2"
			elif posmod(x * 5 + y * 7, 37) < 2:
				c = "b0"
			L.P(im, x, y, c)
		# reflexo do sol: tracinhos que abrem para perto
		var w := sun_w * (0.55 + k * 0.08)
		for x in range(int(sun_x - w), int(sun_x + w) + 1):
			var e := absf(x - sun_x) / maxf(w, 1.0)
			if posmod(x + k * 3, 4) == 0 and e < 1.0:
				continue
			if (k % 2 == 0) or e < 0.35:
				L.P(im, x, y, "y2" if e < 0.3 else ("y1" if e < 0.7 else "r3"))

func stone(im: Image, x: int, y: int, top_y: int, dark := false) -> void:
	var k := y - top_y
	var c := "g0" if not dark else "d2"
	if k == 0:
		c = "g3" if not dark else "g0"
	elif k == 1:
		c = "g1" if not dark else "d2"
	else:
		var row := int(floor((y - 2) / 5.0))
		if posmod(y - 2, 5) == 4 or posmod(x + (row % 2) * 6, 12) == 0:
			c = "d2" if not dark else "d1"
		elif posmod(x * 7 + y * 13, 31) == 0:
			c = "g1" if not dark else "g0"
	L.P(im, x, y, c)

## a. Madrugada no cais: escada de pedra subindo para a direita, sol nascendo no mar, guindastes do outro lado.
func quadro_a() -> Image:
	var im: Image = L.blank(W, H)
	var hz := 24
	grad(im, 0, 0, W, hz, ["b0", "p0", "p1", "r2", "r3", "y1"])
	var sun := V(152, hz)
	disc(im, sun, 11.0, "y1")
	disc(im, sun, 8.0, "y2")
	disc(im, sun, 5.0, "white")
	sea(im, hz, H, int(sun.x), 7.0)
	# outra margem do porto: armazéns baixos e dois guindastes, tudo na cor da distância
	L.R(im, 0, hz - 2, 112, 2, "p0")
	for b in [[4, 4, 18], [26, 3, 14], [44, 5, 20], [70, 3, 12], [86, 4, 16]]:
		L.R(im, b[0], hz - 2 - b[1], b[2], b[1], "p0")
	crane(im, 14, hz - 2, 11, 36, "d1")
	crane(im, 60, hz - 2, 9, 28, "d1")
	gull(im, 110, 8, "p0")
	gull(im, 118, 11, "p0")
	# escada de pedra do porto: degrau de 10 de piso e 2 de espelho, até o patamar do cais (y 34)
	for x in W:
		var top: int = maxi(34, 54 - 2 * int(x / 10))
		for y in range(top, H):
			stone(im, x, y, top)
		if x % 10 == 0 and top > 34:
			L.P(im, x, top, "d2")
			L.P(im, x, top + 1, "d2")
	# beirada do cais com cabeço de amarração e a corda
	L.R(im, 158, 27, 7, 7, "st0")
	L.R(im, 163, 27, 2, 7, "st1")
	L.R(im, 156, 26, 11, 2, "st1")
	L.R(im, 156, 26, 11, 1, "st2")
	L.line(im, 165, 31, 177, 36, "br2")
	L.line(im, 165, 32, 177, 37, "br1")
	# o Bento subindo correndo (contraluz), pintado pixel a pixel (MAP_A): pé de trás no degrau de x 70..79 (y 40), pé da
	# frente no degrau de x 90..99 (y 36). Luz do sol pela direita: borda quente e o cabelo branco acendendo.
	var fig := pinta(MAP_A, RAMP_CONTRALUZ, true)
	var at := Vector2i(68, 3)
	rim_from_bg(im, fig, at, "y0", ["y1", "y2", "white", "r3", "r2"])
	# bafo do frio da madrugada
	L.ellipse_dither(im, at.x + 31, at.y + 8, 2.0, 1.2, "g3")
	L.P(im, at.x + 34, at.y + 6, "g2")
	report.append("a: guindastes e armazéns em p0, sol em (152,24), escada até y 34, Bento (MAP_A 36x38) com o canto em (68,3)")
	return im

## Bento pintado pixel a pixel. Cada letra é uma parte do corpo com a sua rampa [sombra, base, luz]; pinta() acende a
## borda virada para a luz e escurece a do lado oposto (e onde uma parte passa na frente de outra), e o volume sai daí.
## Corpo coerente com o redesenho do Artista: costas de muro curvadas, peito de barril, antebraço enorme, moletom cinza
## no treino, cinta de carga, calção de lona de saco de café, botina de cais. Sem rosto: de lado no contraluz, de 3/4 de
## costas no armazém. Virado para a DIREITA. Quem trocar a arte final troca só esses mapas.
##   h cabelo branco  s pele  e orelha de couve-flor  m moletom  a manga de perto  n lado de longe  g manga arregaçada
##   S/Q antebraço (perto/longe)  f/F fita nas mãos  c cinta  K fivela  l/J calção de lona  k/j canela  b/B botina
##   t capuz caído  M perna de perto (moletom)
const MAP_A := [
	"....................................",
	"....................................",
	"....................................",
	"....................................",
	".....................hhh............",
	"....................hhhhh...........",
	"...................hhhhhhh..........",
	"...................hhhhhhhs.........",
	".............ttttt..hhhhhsss........",
	"............tttttttmhehhsssss.......",
	"............tttttttmmesssss..FF.....",
	"...........mtaaaattmmmsss...FFFF....",
	"...........aaaaaatmmmmmm...nFFFFF...",
	".........aaaaaaaammmmmmm..nnFFFF....",
	".......aaaaaaaaaammmmmmm..nnnFFF....",
	".......aaaaaaaammmmmmmmmnnnnnnn.....",
	"......aaaaaaammmmmmmmmmmmnnnnn......",
	"......aaaaammmmmmmmmmmmmmnnnn.......",
	".....aaaaa.mmmmmmmmmmmmmnnnn........",
	".....aaaaa.mmmMMmmmmmmmmnnnn........",
	"....affaaa.mmMMMMMMmmm.nnnn.........",
	"....ffffa.ccMMMMMMMMMM..............",
	"....ffffa.ccMMMMMMMMMMMM............",
	"....ffff..mmmMMMMMMMMMMM............",
	".....ff..nmmmmMMMMMMMMMM............",
	".........nnmmmmmm.MMMMMM............",
	"........nnnnmmmm....MMMM............",
	"........nnnnn.......MMMM............",
	".......nnnnn........MMMM............",
	"......nnnnn..........MMM............",
	".....nnnnn...........MMM...B........",
	".....nnnn...........BBBBBBBB........",
	"....nnnnn...........BBBBBBBB........",
	"...nnnnn............................",
	"...nnnn.............................",
	"...bbbb.............................",
	"..bbbbbb............................",
	"....................................",
]

const MAP_B := [
	"........................................",
	"........................................",
	"........................................",
	"........................................",
	".......................hh...............",
	".....................hhhhhh.............",
	".....................hhhhhh.............",
	"....................hhhhhhhh............",
	"....................hhhhhhhhs...........",
	"...................mmhhhhhhss...........",
	".................mmmmhhehhhss...........",
	".............mmmmmmmmmsssssss...........",
	"...........mmmmmmmaaassssssss...........",
	"..........mmmmmmmaaaaaaaaggSSSSSSSS.....",
	"..........mmmmmmaaaaaaaaaggSSSSSSSffff..",
	".........mmmmmmmaaaaaaaaSggSSSSSSSfffff.",
	".........mmmmmmmmaaaaaaaSggSSSSSSffffff.",
	".........mmmmmmmmmaaaaaaaggSSSSSSSfffff.",
	".........mmmmmmmmmmmmmmmmggSSSSSSSffff..",
	"..........mmmmmmmmmmmmmmmggQ.....SS.....",
	"..........mmmmmmmmmmmmmmmmQ.............",
	"...........mmmmmmmmmmmmmmm..............",
	".........lcccccccccccmmmQ...............",
	"........llcccccllllKcc..................",
	"........llllllllllllcll.................",
	"........lllllllllllllll.................",
	"........lllllllllllllll.................",
	".........llllllllllllll.................",
	"........JJJmmmmlllllllll................",
	".......jjjjJJmmmmllllkkkk...............",
	".......jjjjJJ.....lllkkkkl..............",
	"......jjjjjJ.......llkkkkk..............",
	"......jjjjj..........kkkkk..............",
	".....jjjjj............kkkk..............",
	".....jjjj.............kkkkk.............",
	"....jjjjj..............kkkk.............",
	"....jjjj...............kkkk.............",
	"..bbbbbbbb............BBBBBBBBB.........",
	"..bbbbbbbb............BBBBBBBBB.........",
	"..bbbbbbbb............BBBBBBBBB.........",
]

## Armazém: luz fria da janela alta pela esquerda.
const RAMP_ARMAZEM := {
	"h": ["g2", "g3", "white"], "s": ["sk0", "sk1", "sk2"], "e": ["br1", "sk0", "sk1"], "m": ["g0", "g1", "g2"],
	"a": ["g0", "g1", "g2"], "n": ["d2", "g0", "g1"], "g": ["g1", "g2", "g3"], "S": ["sk0", "sk1", "sk2"],
	"Q": ["br1", "sk0", "sk1"], "f": ["g3", "cream", "white"], "F": ["g2", "g3", "cream"], "c": ["br0", "br0", "br1"],
	"K": ["y0", "y1", "y2"], "l": ["br1", "br2", "br3"], "J": ["br0", "br1", "br2"], "k": ["sk0", "sk1", "sk2"],
	"j": ["br1", "sk0", "sk1"], "b": ["ink", "br0", "br1"], "B": ["br0", "br1", "br2"],
}
## Contraluz (sol baixo atrás, à direita): tudo perto do preto, um tom de volume e o cabelo/capuz um pouco acima.
const RAMP_CONTRALUZ := {
	"h": ["d2", "g0", "g2"], "s": ["ink", "br0", "br1"], "e": ["ink", "br0", "br0"], "m": ["ink", "d1", "d2"],
	"M": ["ink", "d1", "d2"], "a": ["ink", "d1", "d2"], "n": ["ink", "ink", "d1"], "t": ["d2", "g0", "g1"],
	"f": ["d1", "g0", "g1"], "F": ["ink", "d2", "g0"], "c": ["ink", "br0", "br1"],
	"b": ["ink", "ink", "d1"], "B": ["ink", "d1", "d2"],
}

## luz_direita: contraluz do sol (luz vem da direita e de cima); senão a luz vem da esquerda e de cima.
func pinta(rows: Array, ramps: Dictionary, luz_direita: bool) -> Image:
	var w := (rows[0] as String).length()
	var h := rows.size()
	var im: Image = L.blank(w, h)
	var lx := 1 if luz_direita else -1
	for y in h:
		var r: String = rows[y]
		for x in w:
			var ch := r[x]
			if not ramps.has(ch):
				continue
			var rp: Array = ramps[ch]
			var c = rp[1]
			if _letra(rows, x + lx, y) != ch or _letra(rows, x, y - 1) != ch:
				c = rp[2]
			elif _letra(rows, x - lx, y) != ch or _letra(rows, x, y + 1) != ch:
				c = rp[0]
			L.P(im, x, y, c)
	return im

func _letra(rows: Array, x: int, y: int) -> String:
	if y < 0 or y >= rows.size():
		return "."
	var r: String = rows[y]
	if x < 0 or x >= r.length():
		return "."
	return r[x]

# ================================================================================================ armazém
func sack(im: Image, x: int, y: int, w: int, h: int, ramp: Array, gap: String, mark := "") -> void:
	L.R(im, x, y, w, h, gap)
	L.rrect(im, x, y, w - 1, h - 1, ramp[1])
	L.R(im, x + 1, y, w - 3, 1, ramp[2])
	L.R(im, x + 1, y + h - 2, w - 3, 1, ramp[0])
	L.P(im, x, y + h - 3, ramp[0])
	# costura e marca de estêncil
	for i in range(x + 2, x + w - 3, 2):
		L.P(im, i, y + 1, ramp[0])
	if mark != "":
		L.R(im, x + w / 2 - 3, y + 3, 5, 1, mark)
		L.P(im, x + w / 2 - 1, y + 2, mark)

## b. Armazém frio: socando a pilha de sacos de café no palete, bafo de frio, luz fria da janela alta.
func quadro_b() -> Image:
	var im: Image = L.blank(W, H)
	# parede de chapa ondulada
	for y in 44:
		for x in W:
			var c := "st0"
			if x % 4 == 1:
				c = "st1"
			elif x % 4 == 3:
				c = "d1"
			L.P(im, x, y, c)
	L.R(im, 0, 0, W, 4, "d1")
	L.R(im, 0, 4, W, 1, "ink")
	for i in range(0, W, 24):
		L.line(im, i, 0, i + 12, 3, "st0")
		L.line(im, i + 12, 3, i + 24, 0, "st0")
	# janela alta (vidro sujo de geada)
	L.R(im, 13, 7, 32, 11, "d1")
	for y in range(8, 17):
		for x in range(14, 44):
			L.P(im, x, y, "white" if (x * 3 + y * 5) % 7 == 0 else "b3")
	L.R(im, 24, 8, 1, 9, "d1")
	L.R(im, 34, 8, 1, 9, "d1")
	L.R(im, 14, 12, 30, 1, "d1")
	# chão de cimento
	L.R(im, 0, 44, W, 12, "g0")
	L.R(im, 0, 44, W, 1, "d1")
	for y in range(45, H):
		for x in W:
			if posmod(x * 7 + y * 3, 19) == 0:
				L.P(im, x, y, "d2")
	L.line(im, 20, 52, 34, 49, "d2")
	L.line(im, 34, 49, 40, 50, "d2")
	# pilha do fundo: sacos de cimento (papel)
	for r in 3:
		for i in 3:
			sack(im, -6 + i * 15 + (r % 2) * 7, 37 - r * 6, 15, 7, ["g1", "g2", "g3"], "d1")
	# palete e pilha da frente: sacos de café (juta) com a marca
	L.R(im, 108, 50, 70, 3, "br1")
	for i in range(110, W, 9):
		L.R(im, i, 51, 4, 2, "br0")
	L.R(im, 108, 53, 70, 1, "br0")
	for r in 6:
		var off := (r % 2) * 8
		for i in 5:
			var sx := 112 - off + i * 17
			if r >= 5 and i < 1:
				continue
			sack(im, sx, 43 - r * 7, 17, 7, ["br1", "br2", "br3"], "br0", "br0")
	# luz da janela: faixa diagonal que clareia um passo (dither)
	for y in range(18, H):
		var a := 14.0 + (y - 18) * 1.1
		for x in range(int(a), int(a + 30)):
			if x >= 0 and x < W and (x + y) % 2 == 0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), 1))
	# o soco: saco amassado e pó
	var hit := V(110, 32)
	L.shade_rect(im, 111, 29, 3, 6, -1)
	L.ellipse_dither(im, hit.x + 1, hit.y, 4, 3, "g3")
	for d in [V(-3, -4), V(4, -5), V(-1, 5), V(5, 4)]:
		L.P(im, int(hit.x + d.x), int(hit.y + d.y), "cream")
	# o Bento socando, pintado pixel a pixel (MAP_B), visto de 3/4 de costas (sem rosto): moletom cinza com a manga
	# arregaçada, antebraço enorme, cabelo branco rente, orelha de couve-flor, cinta de carga, calção de lona de saco de café,
	# canela de fora, botina de cais. Luz da janela alta pela esquerda.
	var fig: Image = L.outlined(pinta(MAP_B, RAMP_ARMAZEM, false))
	var at := Vector2i(72, 10)
	im.blend_rect(fig, Rect2i(Vector2i.ZERO, fig.get_size()), at - Vector2i(1, 1))
	var mouth := Vector2(at) + V(30, 11)
	L.ellipse_dither(im, mouth.x + 1, mouth.y - 4, 2.5, 1.5, "white")
	L.ellipse_dither(im, mouth.x + 4, mouth.y - 7, 2.0, 1.5, "st3", 1)
	L.P(im, int(mouth.x + 6), int(mouth.y - 10), "st3")
	report.append("b: Bento (MAP_B 40x40) com o canto em %s, bafo em %s" % [str(at), str(mouth)])
	return im

# ================================================================================================ ovo
## c. Café da manhã: a mão quebra o ovo cru no copo americano; marmita, bandeja de ovos, guindaste na janela.
func quadro_c() -> Image:
	var im: Image = L.blank(W, H)
	# azulejo da copa do cais
	for y in 40:
		for x in W:
			var c := "st1"
			if x % 8 == 0 or y % 8 == 0:
				c = "st0"
			elif x % 8 == 1 and y % 8 == 1:
				c = "st2"
			L.P(im, x, y, c)
	# janela com o dia nascendo e um guindaste
	L.R(im, 127, 3, 44, 29, "g3")
	L.R(im, 128, 4, 42, 27, "cream")
	grad(im, 130, 6, 38, 17, ["p1", "r3", "y1"])
	L.R(im, 130, 23, 38, 6, "b1")
	for x in range(130, 168, 3):
		L.P(im, x, 23, "b2")
	disc(im, V(158, 23), 3.0, "y2")
	L.R(im, 155, 23, 7, 1, "y1")
	crane(im, 136, 22, 5, 16, "p0")
	L.R(im, 148, 6, 1, 23, "cream")
	L.R(im, 130, 14, 38, 1, "cream")
	L.R(im, 127, 32, 44, 2, "g2")
	# luz quente da janela na parede (um passo, dither)
	for y in range(0, 40):
		for x in range(96, 127):
			if (x + y) % 2 == 0 and (V(x, y) - V(127, 18)).length() < 26.0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), 1))
	# mesa de madeira
	L.R(im, 0, 40, W, 12, "br2")
	for y in [42, 45, 49]:
		for x in W:
			if posmod(x + y * 5, 13) < 9:
				L.P(im, x, y, "br1")
	L.R(im, 0, 40, W, 1, "br3")
	L.R(im, 0, 52, W, 4, "br0")
	L.R(im, 0, 52, W, 1, "br1")
	# marmita de alumínio com a tampa aberta encostada atrás
	L.trap(im, 21, 31, 15.0, 53.0, 13.0, 55.0, "st2")
	L.R(im, 15, 21, 38, 1, "st3")
	L.R(im, 14, 31, 42, 1, "st1")
	L.R(im, 13, 32, 44, 15, "st2")
	L.R(im, 13, 32, 44, 2, "st3")
	L.R(im, 13, 45, 44, 2, "st1")
	L.R(im, 13, 38, 44, 1, "st1")
	L.R(im, 13, 32, 1, 15, "st1")
	L.R(im, 32, 36, 6, 4, "d2")
	L.R(im, 33, 37, 4, 1, "st3")
	L.R(im, 13, 47, 44, 1, "br0")
	# bandeja de ovos (papelão) com 3 ovos
	L.R(im, 117, 41, 48, 7, "g2")
	L.R(im, 117, 47, 48, 1, "g1")
	L.R(im, 117, 41, 48, 1, "g3")
	for i in 4:
		var cx := 124 + i * 11
		L.ellipse(im, cx, 43, 4, 1.5, "g1")
		if i < 3:
			L.ellipse(im, cx, 39.5, 3.2, 3.8, "cream")
			L.ellipse(im, cx - 0.8, 38.5, 1.6, 2.0, "white")
	L.R(im, 117, 48, 48, 1, "br0")
	# cascas quebradas na mesa
	L.ellipse(im, 104, 46, 3, 1.6, "cream")
	L.P(im, 103, 45, "white")
	L.P(im, 102, 47, "br1")
	L.ellipse(im, 110.5, 47, 2.5, 1.4, "white")
	L.P(im, 110, 48, "g3")
	# o copo americano: boca lisa em cima, gomos verticais embaixo, fundo grosso
	var top := 17
	var bot := 47
	var cxg := 80.0
	for y in range(top, bot + 1):
		var t := float(y - top) / float(bot - top)
		var hw := lerpf(11.0, 9.0, t)
		var x0 := int(round(cxg - hw))
		var x1 := int(round(cxg + hw))
		for x in range(x0, x1 + 1):
			var col: Color = im.get_pixel(x, y)
			col = L.shade(col, 1)
			var k := x - x0
			if y > top + 7 and posmod(k, 4) == 1:
				col = L.col("white") if y < bot - 10 else L.shade(col, 1)
			elif y > top + 7 and posmod(k, 4) == 3:
				col = L.shade(col, -1)
			im.set_pixel(x, y, col)
		L.P(im, x0, y, "st3")
		L.P(im, x1, y, "st2")
		if y == top + 7:
			L.R(im, x0, y, x1 - x0 + 1, 1, "st3")
	L.R(im, int(cxg - 10), top, 21, 1, "white")
	L.R(im, int(cxg - 11), top + 1, 23, 1, "st3")
	L.R(im, int(cxg - 9), bot - 1, 19, 2, "st3")
	L.R(im, int(cxg - 8), bot - 1, 6, 1, "white")
	L.R(im, int(cxg - 9), bot + 1, 19, 1, "st1")
	L.R(im, int(cxg - 8), top + 2, 1, 5, "white")
	# dentro: clara e duas gemas, já com 3 ovos
	for y in range(33, bot - 1):
		var t := float(y - top) / float(bot - top)
		var hw := lerpf(11.0, 9.0, t) - 1.0
		for x in range(int(round(cxg - hw)), int(round(cxg + hw)) + 1):
			var c := "y2"
			if (x + y) % 2 == 0 and posmod(x - int(cxg), 4) == 2:
				c = "cream"
			L.P(im, x, y, c)
	L.R(im, int(cxg - 9), 33, 19, 1, "white")
	for g in [[V(76, 41), 3.2], [V(84, 38.5), 3.0], [V(80, 44), 2.4]]:
		L.ellipse(im, g[0].x, g[0].y, g[1], g[1] * 0.85, "y0")
		L.ellipse(im, g[0].x - 0.6, g[0].y - 0.5, g[1] * 0.55, g[1] * 0.45, "y1")
		L.P(im, int(g[0].x - 1), int(g[0].y - 1), "y2")
	# a mão que quebra o ovo (vem da direita, manga do moletom, fita no pulso), com o fio da gema caindo no copo
	var hand: Image = L.blank(W, H)
	limb(hand, V(178, -2), V(128, 4), 6.0, 5.0, "g1")
	limb(hand, V(178, 1), V(130, 7), 3.0, 3.0, "g0")
	L.R(hand, 120, -2, 2, 16, "g0")
	limb(hand, V(124, 5), V(98, 9), 4.6, 4.2, "sk1")
	limb(hand, V(124, 8), V(100, 11), 2.6, 2.4, "sk0")
	for i in 3:
		L.R(hand, 113 + i * 2, 1, 1, 13, "cream")
	L.R(hand, 112, 2, 7, 1, "g3")
	disc(hand, V(95, 7.5), 5.2, "sk1")
	disc(hand, V(96, 10.5), 3.4, "sk0")
	for i in 4:
		L.P(hand, 91 + i * 2, 3, "sk2")
		L.R(hand, 90 + i * 2, 6 + i % 2, 1, 4, "sk0")
	# duas metades da casca abrindo, com o polegar em cima
	L.ellipse(hand, 86.5, 9, 3.2, 3.6, "white")
	L.ellipse(hand, 85.8, 8.4, 1.6, 2.0, "cream")
	L.ellipse(hand, 78.5, 10, 2.6, 3.0, "cream")
	L.ellipse(hand, 79.4, 9.4, 1.4, 1.8, "white")
	limb(hand, V(92, 3), V(86, 4.5), 1.8, 1.4, "sk1")
	L.P(hand, 87, 3, "sk2")
	for p in [V(83, 7), V(82, 8), V(83, 9), V(82, 10), V(83, 11)]:
		L.P(hand, int(p.x), int(p.y), "g2")
	var ho: Image = L.outlined(hand)
	im.blend_rect(ho, Rect2i(0, 0, W + 2, H + 2), Vector2i(-1, -1))
	for y in range(13, 19):
		L.P(im, 82, y, "y0")
		L.P(im, 81 + (1 if y > 15 else 0), y, "y1" if y % 2 == 0 else "y0")
	L.ellipse(im, 81.5, 21.5, 1.4, 1.8, "y0")
	L.P(im, 81, 21, "y2")
	L.ellipse_dither(im, 81, 26, 1.5, 1.2, "y2")
	return im

# ================================================================================================ placa
func stripes(im: Image, y0: int, h: int) -> void:
	for y in range(y0, y0 + h):
		for x in W:
			L.P(im, x, y, "ink" if posmod(x + y, 10) < 5 else "y1")

func placa_fundo(linha1: bool, rotulo := "DIAS SEM CAIR") -> Image:
	var im: Image = L.blank(W, H)
	stripes(im, 0, 6)
	stripes(im, 49, 7)
	L.R(im, 0, 6, W, 43, "y1")
	L.R(im, 0, 6, W, 1, "ink")
	L.R(im, 0, 48, W, 1, "ink")
	L.R(im, 1, 7, W - 2, 1, "y2")
	L.R(im, 1, 47, W - 2, 1, "y0")
	L.R(im, 0, 6, 1, 43, "ink")
	L.R(im, W - 1, 6, 1, 43, "ink")
	# sujeira de fábrica nos cantos (um passo abaixo, dither)
	for y in range(8, 47):
		for x in range(1, W - 1):
			var e := minf(minf(x, W - 1 - x) / 14.0, (46 - y) / 8.0)
			if e < 1.0 and bay(x, y) > e + 0.25:
				L.P(im, x, y, "y0")
	for p in [V(4, 10), V(W - 5, 10), V(4, 44), V(W - 5, 44)]:
		L.P(im, int(p.x), int(p.y), "g1")
		L.P(im, int(p.x) - 1, int(p.y), "br1")
		L.P(im, int(p.x), int(p.y) - 1, "g3")
	if linha1:
		L.text_center(im, "ESTÁ HÁ", W / 2, 9, "ink")
	L.text_center(im, rotulo, W / 2, 38, "ink")
	return im

func plaquinha(d: String, red := false) -> Image:
	var im: Image = L.blank(PLATE_W, PLATE_H)
	L.R(im, 0, 0, PLATE_W, PLATE_H, "ink")
	L.R(im, 1, 1, PLATE_W - 2, 8, "white")
	L.R(im, 1, 9, PLATE_W - 2, 8, "cream")
	L.R(im, 1, 9, PLATE_W - 2, 1, "g3")
	L.R(im, 1, PLATE_H - 2, PLATE_W - 2, 1, "g3")
	var gw: int = L.glyph_w(d) * 2
	L.text(im, d, PLATE_W / 2 - gw / 2, 2, "r1" if red else "ink", 2)
	L.P(im, 1, 1, "g3")
	L.P(im, PLATE_W - 2, 1, "g3")
	return im

func fileira(s: String) -> Array:
	var tot := 0
	for i in s.length():
		tot += (DOT_W if s[i] == "." else PLATE_W) + (PLATE_GAP if i > 0 else 0)
	var x := (W - tot) / 2
	var out := []
	for i in s.length():
		var w := DOT_W if s[i] == "." else PLATE_W
		out.append([s[i], x])
		x += w + PLATE_GAP
	return out

func placa(n: String) -> Image:
	var im := placa_fundo(true)
	for e in fileira(n):
		if e[0] == ".":
			L.R(im, e[1] + 1, ROW_Y + 14, 2, 2, "ink")
		else:
			var p := plaquinha(e[0])
			im.blend_rect(p, Rect2i(0, 0, PLATE_W, PLATE_H), Vector2i(e[1], ROW_Y))
	return im

## Zerada: tiraram as plaquinhas de 41 anos (fica o amarelo limpo onde elas estavam e os furos dos parafusos) e penduraram
## uma plaquinha nova com o 0 vermelho no meio. O "ESTÁ HÁ" foi raspado (fica a marca).
func placa_zero() -> Image:
	var im := placa_fundo(false)
	# marca raspada do "ESTÁ HÁ"
	var tw: int = L.text_w("ESTÁ HÁ")
	for y in range(7, 17):
		for x in range(W / 2 - tw / 2 - 1, W / 2 + tw / 2 + 2):
			if (x * 3 + y) % 5 == 0:
				L.P(im, x, y, "y0")
	for e in fileira("14.976"):
		if e[0] == ".":
			L.R(im, e[1] + 1, ROW_Y + 14, 2, 2, "y2")
			continue
		for yy in range(ROW_Y, ROW_Y + PLATE_H):
			for xx in range(e[1], e[1] + PLATE_W):
				if (xx + yy) % 2 == 0 or xx == e[1] or yy == ROW_Y:
					L.P(im, xx, yy, "y2")
		L.R(im, e[1] + 1, ROW_Y + PLATE_H, PLATE_W - 1, 1, "y0")
		L.P(im, e[1] + 2, ROW_Y + 2, "br0")
		L.P(im, e[1] + PLATE_W - 3, ROW_Y + 2, "br0")
	var z := plaquinha("0", true)
	var zx := W / 2 - PLATE_W / 2
	# a plaquinha nova pendurada no meio, com a sombra embaixo
	L.R(im, zx + 1, ROW_Y + PLATE_H, PLATE_W, 1, "y0")
	L.R(im, zx + PLATE_W, ROW_Y + 1, 1, PLATE_H, "y0")
	im.blend_rect(z, Rect2i(0, 0, PLATE_W, PLATE_H), Vector2i(zx, ROW_Y))
	return im

func digitos() -> Image:
	var im: Image = L.blank(PLATE_W * 11, PLATE_H)
	for i in 10:
		im.blend_rect(plaquinha(str(i)), Rect2i(0, 0, PLATE_W, PLATE_H), Vector2i(i * PLATE_W, 0))
	im.blend_rect(plaquinha("0", true), Rect2i(0, 0, PLATE_W, PLATE_H), Vector2i(10 * PLATE_W, 0))
	return im

# ================================================================================================ fita velha e telão
## Granulado de fita velha (transparente, 2 quadros): pontinhos claros e escuros, uma faixa de tracking e o canto queimado.
func granulado(q: int) -> Image:
	var im: Image = L.blank(W, H)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9200 + q
	var wc: Color = L.C.white
	var ic: Color = L.C.ink
	for i in 150:
		var x := rng.randi_range(0, W - 1)
		var y := rng.randi_range(0, H - 1)
		if rng.randf() < 0.5:
			im.set_pixel(x, y, Color(wc.r, wc.g, wc.b, 0.45))
		else:
			im.set_pixel(x, y, Color(ic.r, ic.g, ic.b, 0.5))
	var ty := 40 if q == 0 else 9
	for x in W:
		if rng.randf() < 0.7:
			im.set_pixel(x, ty, Color(wc.r, wc.g, wc.b, 0.3))
		if rng.randf() < 0.25:
			im.set_pixel(x, ty + 1, Color(wc.r, wc.g, wc.b, 0.25))
	for y in H:
		for x in W:
			var e := minf(minf(x, W - 1 - x) / 10.0, minf(y, H - 1 - y) / 6.0)
			if e < 1.0 and bay(x, y) > e and im.get_pixel(x, y).a == 0.0:
				im.set_pixel(x, y, Color(ic.r, ic.g, ic.b, 0.35))
	return im

## Só para a prancha: como fica no vidro (linhas de varredura iguais às do screen_scan da 8b1).
func no_vidro(src: Image, grain: Image) -> Image:
	var im: Image = src.duplicate()
	if grain != null:
		im.blend_rect(grain, Rect2i(0, 0, W, H), Vector2i.ZERO)
	var ic: Color = L.C.ink
	var sl: Image = L.blank(W, H)
	for y in range(1, H, 2):
		for x in W:
			sl.set_pixel(x, y, Color(ic.r, ic.g, ic.b, 0.2))
	im.blend_rect(sl, Rect2i(0, 0, W, H), Vector2i.ZERO)
	return im

func arena_com(img: Image, escura: bool) -> Image:
	var bg: Image = Image.load_from_file(R + "assets/sprites/fight/arena_nacional_bg.png")
	bg.convert(Image.FORMAT_RGBA8)
	if escura:
		for y in bg.get_height():
			for x in bg.get_width():
				bg.set_pixel(x, y, L.shade(bg.get_pixel(x, y), -2))
	bg.blend_rect(img, Rect2i(0, 0, W, H), GLASS)
	if escura:
		# o telão acende o entorno da moldura (um passo, dither)
		for y in range(40, 140):
			for x in range(200, 440):
				var d := Vector2((x - 320) / 1.6, y - 85).length()
				if d < 70.0 and (x + y) % 2 == 0 and not Rect2i(GLASS, Vector2i(W, H)).has_point(Vector2i(x, y)):
					bg.set_pixel(x, y, L.shade(bg.get_pixel(x, y), 1))
	return bg

# ================================================================================================ prancha
func paste(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func up(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func moldura(dst: Image, src4: Image, x: int, y: int) -> void:
	L.R(dst, x - 6, y - 6, src4.get_width() + 12, src4.get_height() + 12, "ink")
	L.R(dst, x - 5, y - 5, src4.get_width() + 10, 1, "d2")
	paste(dst, src4, x, y)

func prancha(q: Dictionary) -> Image:
	var PW := 760
	var im: Image = L.blank(PW, 4000)
	im.fill(L.col("d1"))
	var y := 14
	L.text(im, "9B - ENTRADA DO BENTO ARRIMO", 16, y, "y1", 3, "ink")
	y += 30
	L.text(im, "AMOSTRA PARA APROVAR: SÓ O QUE PASSA NO TELÃO", 16, y, "cream", 2, "ink")
	y += 22
	L.text(im, "VIDRO 178X56 (1X NO JOGO), AQUI EM 4X COM AS LINHAS DO TELÃO E O GRANULADO DE FITA.", 16, y, "g3", 1)
	y += 12
	L.text(im, "GERADO POR CÓDIGO: tools/art/make_amostra_fase9b_entrada.gd. PEÇAS EM assets/sprites/world/.", 16, y, "g3", 1)
	y += 24
	var itens := [
		["1. MADRUGADA NO CAIS", "SOBE CORRENDO A ESCADA DE PEDRA DO PORTO. GUINDASTES ATRÁS, SOL NASCENDO NO MAR.", q.a, q.ga],
		["2. ARMAZÉM FRIO", "SOCA A PILHA DE SACOS DE CAFÉ NO PALETE. BAFO DE FRIO, LUZ DA JANELA ALTA.", q.b, q.gb],
		["3. CAFÉ DA MANHÃ", "QUEBRA OVO CRU NO COPO AMERICANO. MARMITA E BANDEJA DE OVOS NA MESA.", q.c, q.ga],
		["4. A LUZ DO ESTÁDIO CAI: A PLACA", "PLACA DE FÁBRICA AMARELA E PRETA, PLAQUINHAS DE NÚMERO.", q.p1, null],
		["5. AO VENCER: PLACA ZERADA", "TIRARAM AS PLAQUINHAS (FICA A MARCA LIMPA) E PENDURARAM UM 0 VERMELHO.", q.p0, null],
	]
	for it in itens:
		L.text(im, it[0], 24, y, "y1", 2, "ink")
		y += 20
		L.text(im, it[1], 24, y, "cream", 1)
		y += 16
		moldura(im, up(no_vidro(it[2], it[3]), 4), 24, y)
		y += H * 4 + 12
		y += 18
	L.text(im, "NA ARENA (2X): A LUZ CAI E O TELÃO MOSTRA A PLACA", 24, y, "y1", 2, "ink")
	y += 24
	var crop := Rect2i(170, 20, 300, 130)
	moldura(im, up(arena_com(no_vidro(q.p1, null), true).get_region(crop), 2), 80, y)
	y += crop.size.y * 2 + 22
	L.text(im, "DEPOIS DA VITÓRIA: LUZ DE VOLTA, 0 DIAS SEM CAIR", 24, y, "y1", 2, "ink")
	y += 24
	moldura(im, up(arena_com(no_vidro(q.p0, null), false).get_region(crop), 2), 80, y)
	y += crop.size.y * 2 + 22
	for ln in ["ORDEM: 3 QUADROS (~1,5 S CADA, GRANULADO ALTERNANDO 2 QUADROS) - CORTA - PLACA - ELE ENTRA A PÉ.",
			"SE APERTAR: SÓ OS QUADROS 1 E 2. A PLACA NÃO SE CORTA. PLACA DAS CAMPANHAS SEGUINTES: BASE + PLAQUINHAS 0..9.",
			"LINHA DA HOMENAGEM: ESCADA DE PEDRA DO PORTO (NÃO MUSEU), SACO DE CAFÉ (NÃO CARNE), COPO AMERICANO,",
			"SEM ROSTO, SEM MÚSICA, SEM FRASE DE FILME. O 4º QUADRO (NO ALTO DO CAIS) FOI CORTADO PELO DONO.",
			"PLACEHOLDER DE CÓDIGO: A VERSÃO FINAL PEDE UM ARTISTA (CONTRALUZ DO QUADRO 1 E A MÃO DO QUADRO 3)."]:
		L.text(im, ln, 24, y, "g3", 1)
		y += 12
	return im.get_region(Rect2i(0, 0, PW, y + 10))

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var out := R + "assets/sprites/world/"
	DirAccess.make_dir_recursive_absolute(out)
	var q := {"a": quadro_a(), "b": quadro_b(), "c": quadro_c(),
		"p1": placa("14.976"), "p0": placa_zero(), "ga": granulado(0), "gb": granulado(1)}
	for k in ["a", "b", "c"]:
		(q[k] as Image).save_png(out + "telao_bento_montagem_%s.png" % k)
	(q.p1 as Image).save_png(out + "telao_bento_placa_14976.png")
	(q.p0 as Image).save_png(out + "telao_bento_placa_zero.png")
	placa_fundo(true).save_png(out + "telao_bento_placa_base.png")
	placa_fundo(true, "DIA SEM CAIR").save_png(out + "telao_bento_placa_base_1.png")  # singular: "1 DIA SEM CAIR"
	digitos().save_png(out + "telao_bento_placa_digitos.png")
	var g: Image = L.blank(W * 2, H)
	paste(g, q.ga, 0, 0)
	paste(g, q.gb, W, 0)
	g.save_png(out + "telao_fita_granulado.png")
	# conferência: as peças opacas não podem ter cor fora da paleta
	for k in ["a", "b", "c", "p1", "p0"]:
		var im: Image = q[k]
		var fora := 0
		var vazio := 0
		for y in H:
			for x in W:
				var c := im.get_pixel(x, y)
				if c.a < 1.0:
					vazio += 1
				elif cname(c) == "":
					fora += 1
		report.append("%s: %d px fora da paleta, %d px transparentes" % [k, fora, vazio])
	prancha(q).save_png(R + "docs/arte/mockups/fase9b_amostra_entrada.png")
	for l in report:
		print(l)
	print("ok")
	quit()
