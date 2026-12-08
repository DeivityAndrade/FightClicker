extends SceneTree
## 9b (Artista de Personagens): AMOSTRA v2 do campeão mundial Bento Arrimo, "O Poste do Cais", e do treinador dele,
## Seu Hermes (docs/fases/fase9b-conceito-v2.md, Conceito 1, §1.1 e §1.2). Só amostra: NÃO registra nada no manifest.
## v1 reprovada pelo dono ("muito simples"): a v2 é o personagem mais trabalhado do elenco.
##
## Como é feito (acima do Açougueiro/Lobo em acabamento):
##  1. Esqueleto e proporção no rig comum (personagem_lib.gd): IK, comprimentos fixos, juntas fundidas, contorno só na
##     silhueta. Cada material sai do rig numa COR-CHAVE (pele, lona, meião, roupão, fita) e é repintado depois.
##  2. VOLUME: cada grupo de partes (braço inteiro, perna inteira, tronco) ganha um campo de distância até a borda; a
##     normal sai do gradiente e a luz única (de cima e da frente) escolhe o tom numa rampa de 4–5 tons, com pontilhado
##     ordenado só na passagem entre tons. Assim o braço é redondo, a corcunda pega luz em cima e a barriga é dura.
##  3. ANATOMIA E MARCAS por cima, em coordenadas do corpo (acompanham a pose): linha do peitoral, costelas, deltoide,
##     veias e cicatriz de corda no antebraço, cicatriz de gancho na corcunda, manchas de sol, pelo grisalho, tatuagem
##     velha de âncora com a fita "N.S. DO CAIS" (desbotada), plaqueta de estiva na corrente.
##  4. ROUPA DE LUTA PRÓPRIA: calção de lona de saco de café (trama, carimbo de exportação vermelho), cinta de carga
##     amarela com catraca na cintura (a cor que lê de longe), meião grosso dobrado, botina de cais com biqueira gasta,
##     fita de lona encardida nas mãos.
##  5. Cabeça, mãos, botina, banquinho, balde e esponja DESENHADOS À MÃO como dados (nada girado por código).
## Seu Hermes: mesmo processo; boné do sindicato com âncora, sobrancelha de vassoura, olho apertado, palito no canto da
## boca, suspensório vermelho, cronômetro no cordão, calça dobrada, balde amassado e esponja.
## Homenagem só pelo CONTEXTO (toalha, banquinho, treinador velho de boné com balde). Nada de chapéu de feltro, jaqueta
## de couro, rosto de ator ou nome parecido.
##
## Quadro de trabalho 128x136, pivô (64,130) = entre os pés, na sola, virado para a ESQUERDA como no jogo (desenhado
## para a direita e espelhado). A guarda cabe no quadro de luta 112x104 / pivô (56,98).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase9b_bento.gd -- <repo> [<saida>]
## Grava assets/sprites/opponents/amostra_9b/*.png e docs/arte/mockups/fase9b_amostra_bento.png (em <saida>, se dada,
## mais zooms de conferência). A faixa ANTES lê docs/arte/mockups/fase9b_amostra_bento_antes/ (a v1 reprovada).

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
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ rampas finais
const SKIN := ["br0", "br1", "sk0", "sk1", "sk2"]                 # pele curtida de sol
const SACO := ["g1", "g2", "g3", "cream", "white"]               # lona de saco de café
const MEIAO := ["g1", "g2", "g3", "cream", "white"]
const FITA := ["g1", "g2", "g3", "cream"]
const ROUP := ["br0", "br1", "br2", "br3", "cream"]                  # roupão de lona de carga (cáqui sujo)
const CINTA := ["y0", "y0", "y1", "y1", "y2"]
const TOALHA := ["g2", "g3", "cream", "white"]
# Hermes
const H_SKIN := ["br0", "br1", "sk0", "sk1", "sk2"]
const CAMISA := ["g1", "g2", "g3", "cream", "white"]
const CALCA := ["d1", "br0", "br1", "br2", "br3"]

# cores-chave (o rig pinta nelas; nada do personagem usa essas cores no fim)
const K_SHORTS := ["gr0", "gr1", "gr2"]
const K_SOCK := ["f0", "f1", "f2"]
const K_ROBE := ["p0", "p1", "p2"]
const K_BAND := "b3"

# ================================================================================================ dados desenhados à mão
## Botina de cais: cano curto com o meião dobrado por cima, cadarço claro, biqueira de aço gasta brilhando na ponta,
## vira escura e sola grossa. D/M/L couro (sombra/base/luz), w cadarço e o aço da biqueira, c sola. (Legenda do rig.)
const BOTINA_FLAT := [
	"..DMwM......",
	".DMwMML.....",
	".DMMwMML....",
	"DMMMMwMML...",
	"DMMMMMMMMLL.",
	"DMMMMMMMMMwL",
	"DDDDDDDDDDDD",
	"cccccccccccc",
]
const BOTINA_BALL := [
	".DMw........",
	".DMMw.......",
	"..DMwML.....",
	"..DMMwMLL...",
	"...DMMMMMLL.",
	"....DMMMMMwL",
	".....DDDDDDD",
	"......cccccc",
]

func botina() -> Dictionary:
	return {"flat": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": 0.0},
		"ball": {"rows": BOTINA_BALL, "toe": Vector2i(11, 7), "ankle": Vector2i(2, 1), "ang": 0.0},
		"up": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": -90.0},
		"kneel": {"rows": BOTINA_FLAT, "toe": Vector2i(11, 7), "ankle": Vector2i(3, 1), "ang": 180.0}}

## Sapato velho do Hermes (bico redondo, gasto).
const SAPATO := ["..DMM.....", ".DMMMLL...", "DMMMMMMMD.", "DMMMMMMMLD", "cccccccccc"]

## (v2, reprovada no rosto: o nariz e a boca projetavam como focinho; fica só para a comparação da prancha)
## BENTO de perfil (para a direita), 17x18. 66 anos.
## H/h/W cabelo branco rente (sombra/base/brilho) | S/s/l/L pele (sombra/base/luz/brilho) | D ruga funda | E/c orelha
## de couve-flor (gomos) | b sobrancelha grossa, k cicatriz cortando a sobrancelha | e olho, d pálpebra pesada |
## n nariz quebrado (o calo no osso) | u/U barba branca por fazer (luz/sombra) | x boca | j queixo quadrado.
const HEAD_BENTO_V2 := [
	"......hhhhh......",
	"....hhhhWWhhh....",
	"...HhhhhhhWhhh...",
	"..HHhhhhhhhhhhl..",
	"..HHHhhhhssslll..",
	".HHHHhhsDDDsslll.",
	".HHHHssslllllsll.",
	".HHHssssDDDDllll.",
	"HHHSsssbbbkbbbs..",
	"HEESssSSddDSnll..",
	"EccESssSsDesslll.",
	"EcEcESsssssSslllL",
	"EEcEESssssDslllll",
	".EEESSsssssDsSl..",
	".HSSsSsussDsxxx..",
	".HSSSsusssusssu..",
	"..SSSsuSsususuS..",
	"...SSSSSSSSSSS...",
]
## BENTO v3 de perfil (para a direita), 16x18, âncora (8,9) = olho. Perfil HUMANO de velho, lido pelos rostos de perfil
## que já funcionam no jogo (HEAD_SIDE, Aurélio): a frente do rosto é quase uma reta vertical; só a sobrancelha e o nariz
## passam dela, e a boca e o queixo RECUAM.
##  - testa alta (cabelo branco rente lá em cima) com duas rugas (D);
##  - sobrancelha grossa e saliente cortada pela cicatriz (b, k), passando 1 px da testa;
##  - olho fundo embaixo da pálpebra pesada (d), mas visível (e);
##  - nariz quebrado de gente: dorso com o calo torto (n) e ponta larga (L), 2 px para a frente;
##  - boca fina (x) com o lábio de cima recuado; queixo quadrado na linha da testa;
##  - barba branca curta (u/U) contornando a mandíbula e o queixo, não o rosto todo;
##  - orelha de couve-flor (E/c) na altura do olho ao nariz, no meio da cabeça;
##  - a mandíbula termina reta embaixo e volta para trás: o pescoço sai atrás do queixo.
const HEAD_BENTO := [
	"......hhhh......",
	"....hhhWWhhh....",
	"..HhhhhhhhhWh...",
	".HHhhhhhshsssl..",
	".HHHhhssssDDll..",
	"HHHHhsssllllll..",
	"HHHHssssDDDDll..",
	"HHHSssbbbbkbbll.",
	"HHESsssSdddSll..",
	"HEcESsssSDesll..",
	"HEccEssssssnll..",
	".EcEEsssssslllL.",
	".HEESssssDsllll.",
	".HSSssssssDsSs..",
	".HSSsussssDxxs..",
	"..SSuusuusssuU..",
	"..SSSUuuuuuuuU..",
	"....SSSSSSSSS...",
]
const BENTO_LEG := {"H": "g1", "h": "g3", "W": "white", "S": "br1", "s": "sk0", "l": "sk1", "L": "sk2",
	"D": "br0", "E": "br1", "c": "sk0", "b": "g2", "k": "sk2", "e": "ink", "d": "br0", "n": "sk1",
	"u": "g2", "U": "g1", "x": "br0"}
const BENTO_ANCHOR := Vector2i(8, 9)
const BENTO_ANCHOR_V2 := Vector2i(8, 9)

## SEU HERMES de perfil (para a direita), 17x16. 90 anos.
## C/c/k boné de pano (sombra/base/luz), Y âncora bordada | h cabelo branco da nuca | b sobrancelha de vassoura |
## D pálpebra/ruga | e olho apertado | o/O bigode | t palito no canto da boca | x boca murcha.
const HEAD_HERMES := [
	".....CCcccc......",
	"...CCcccckkkc....",
	"..CCcccYYckkkc...",
	"..CCccccYcccckc..",
	".hCCCCCCCCCCCCCCk",
	".hhsDsbbbbbbs....",
	".hEEsssDDDess....",
	".EcEEsDsssssll...",
	".EEcEssssssllLl..",
	".hEEEsDssssllllS.",
	"..hEssDssssSSs...",
	"..sssDsOoooo.....",
	"..SsssDOooooott..",
	"...SsssSxss......",
	"...SSssssS.......",
	".....SSSS........",
]
const HERMES_LEG := {"C": "b0", "c": "b1", "k": "b2", "Y": "y1", "h": "white", "S": "br1", "s": "sk1", "l": "sk2",
	"L": "y2", "D": "sk0", "E": "sk0", "e": "ink", "b": "white", "o": "white", "O": "g3", "x": "br0", "t": "br3"}
const HERMES_ANCHOR := Vector2i(8, 8)

## Punho enfaixado (fita de lona encardida). Forma desenhada à mão; o volume e as voltas da fita vêm por código.
const WRAP := {
	"up": {"rows": ["..MMMM..", ".MMMMMM.", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", ".MMMMMM.", "..MMMM.."], "anchor": Vector2i(4, 4)},
	"side": {"rows": ["..MMMMM.", ".MMMMMMM", "MMMMMMMM", "MMMMMMMM", "MMMMMMMM", ".MMMMMM."], "anchor": Vector2i(3, 3)},
	"down": {"rows": [".MMMMM.", "MMMMMMM", "MMMMMMM", "MMMMMMM", "MMMMMMM", ".MMMMM.", "..MMM.."], "anchor": Vector2i(3, 3)},
}

## Banquinho de canto PENDURADO pela perna (de cabeça para baixo, como sai do ombro): pernas para cima, travessa, o
## assento grosso embaixo com a tábua remendada (P) mais clara e torta, os pregos aparentes (n), uma rachadura (r) e a
## cantoneira de lata (m). Desenhado já na posição: nada girado.
const BANCO_INV := [
	"DM............DM",
	"DML..........DML",
	".DM..........DM.",
	".DML........DML.",
	".DMLHHHHHHHHHDM.",
	".DMDMMMMMMMMMDM.",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"HHHHHHHHHHHHHHHH",
	"LLnLLPPPPPLLLnLm",
	"MMMMMPPHPPMMMMMm",
	"MMrMMPPPPPMMMMMm",
	"DDDDDDDDDDDDDDDD",
]
const BANCO := [
	"HHHHHHHHHHHHHHHH",
	"LLnLLPPPPPLLLnLm",
	"MMMMMPPHPPMMMMMm",
	"MMrMMPPPPPMMMMMm",
	"DDDDDDDDDDDDDDDD",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	"..DML......DML..",
	"..DM........DM..",
	".DMLHHHHHHHHHDM.",
	".DMDMMMMMMMMMDM.",
	".DML........DML.",
	".DM..........DM.",
	"DML..........DML",
	"DM............DM",
]
const BANCO_LEG := {"D": "br0", "M": "br1", "L": "br2", "H": "br3", "P": "y0", "n": "g3", "r": "d1", "m": "st2"}

## Balde de lata amassado com água: S/s/l/w lata, a água (b) com reflexo (B), aro (r), amassado (a), ferrugem (f).
const BALDE := [
	"rrrrrrrrrrrr",
	"SbbbBbbbbbbS",
	"Sssssssllwss",
	"SsasssslwlsS",
	"SaassssllwsS",
	".Sssssfslls.",
	".SSsssssslS.",
	".SSsfsssslS.",
	"..SSSSSSSS..",
]
const BALDE_LEG := {"S": "st0", "s": "st1", "l": "st2", "w": "st3", "b": "b1", "B": "b3", "r": "st2", "a": "d2", "f": "br1"}
## Esponja (amarela, com os furos).
const ESPONJA := [".yYYYy", "yYyYYY", "YYYYyY", "yYyYYy", ".yyyy."]
const ESPONJA_LEG := {"Y": "y1", "y": "y0"}

## Tatuagem velha (desbotada, azul-esverdeada borrada): âncora com a fita embaixo. a = traço, f = fita.
const TATTOO := [
	"...a...",
	"..aaa..",
	"...a...",
	"...a...",
	"a..a..a",
	"aa.a.aa",
	".aaaaa.",
	"fffffff",
]

# ================================================================================================ utilidades
func fx(img: Image, x: int, y: int, c) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, L.col(c))

var _names := {}
func cn(c: Color) -> String:
	if _names.is_empty():
		for k in L.PAL_HEX:
			_names[L.PAL_HEX[k]] = k
	return _names.get(c.to_html(false), "")

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[y % 4][x % 4]) + 0.5) / 16.0

func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func idat(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= P.cw or y >= P.ch:
		return 0
	return P.ids[y * P.cw + x]

func cname(x: int, y: int) -> String:
	return cn(P.img.get_pixel(x, y))

## Coordenadas do tronco: t (0 quadril .. 1 pescoço) e s (para a frente).
func tcoord(x: int, y: int, ctx: Dictionary) -> Vector2:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var ln := (top - hip).length()
	var q := Vector2(x + 0.5, y + 0.5) - hip
	return Vector2(q.dot(ctx.dn) / ln, q.dot(ctx.fr))

## Coordenada ao longo de um osso a->b: (u 0..1 ao longo, s lateral com sinal pelo lado da luz).
func bone(x: int, y: int, a: Vector2, b: Vector2) -> Vector2:
	var d := b - a
	var ln := maxf(d.length(), 0.01)
	var dn := d / ln
	var n := Vector2(-dn.y, dn.x)
	if n.dot(LV) < 0.0:
		n = -n
	var q := Vector2(x + 0.5, y + 0.5) - (a + HALF)
	return Vector2(q.dot(dn) / ln, q.dot(n))

## Anda n tons numa rampa própria (a cor tem que estar nela).
func shift(c: String, ramp: Array, n: int) -> String:
	var i := ramp.find(c)
	if i < 0:
		return c
	return ramp[clampi(i + n, 0, ramp.size() - 1)]

## Campo de distância (chanfro 1 / 1,41) até fora da máscara.
func dist_field(mask: PackedByteArray) -> PackedFloat32Array:
	var w: int = P.cw
	var h: int = P.ch
	var d := PackedFloat32Array()
	d.resize(w * h)
	for i in w * h:
		d[i] = 0.0 if mask[i] == 0 else 999.0
	for y in h:
		for x in w:
			var i := y * w + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i - 1] + 1.0) if x > 0 else 1.0
			m = minf(m, d[i - w] + 1.0) if y > 0 else 1.0
			if x > 0 and y > 0:
				m = minf(m, d[i - w - 1] + 1.414)
			if x < w - 1 and y > 0:
				m = minf(m, d[i - w + 1] + 1.414)
			d[i] = m
	for y in range(h - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var i := y * w + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i + 1] + 1.0) if x < w - 1 else 1.0
			m = minf(m, d[i + w] + 1.0) if y < h - 1 else 1.0
			if x < w - 1 and y < h - 1:
				m = minf(m, d[i + w + 1] + 1.414)
			if x > 0 and y < h - 1:
				m = minf(m, d[i + w - 1] + 1.414)
			d[i] = m
	return d

func mask_ids(idl: Array) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(P.cw * P.ch)
	for i in P.cw * P.ch:
		m[i] = 1 if P.ids[i] in idl else 0
	return m

## VOLUME: repinta os pixels de `ids` cuja cor está em `src` com a rampa `tones`, pela normal do campo de distância
## do grupo inteiro (o grupo pode incluir roupa: assim a borda pele/roupa não vira borda falsa). R = espessura da
## curva (px), bias = mais escuro (<0, lado de trás) ou mais claro, k = força da luz.
func volume(ids_: Array, src: Array, tones: Array, R_: float, bias := 0.0, k := 0.45, cond = null) -> void:
	var m := mask_ids(ids_)
	var d := dist_field(m)
	var w: int = P.cw
	var n := tones.size()
	for y in P.ch:
		for x in w:
			var i: int = y * w + x
			if m[i] == 0:
				continue
			var nm := cname(x, y)
			if not nm in src:
				continue
			if cond != null and not (cond as Callable).call(x, y):
				continue
			var dc := func(xx: int, yy: int) -> float:
				if xx < 0 or yy < 0 or xx >= w or yy >= P.ch:
					return 0.0
				return minf(d[yy * w + xx], R_ + 1.0)
			var g := Vector2(dc.call(x + 1, y) - dc.call(x - 1, y), dc.call(x, y + 1) - dc.call(x, y - 1))
			g += 0.5 * Vector2(dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1), dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1))
			g += 0.5 * Vector2(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1), -(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1)))
			var lam := 0.0
			if g.length() > 0.01:
				lam = (-g.normalized()).dot(LV)
			var e := clampf(1.0 - (d[i] - 1.0) / R_, 0.0, 1.0)
			e = e * (0.4 + 0.6 * e)
			var v := 0.53 + k * lam * e + bias + (bayer(x, y) - 0.5) * 0.07
			P.put(x, y, tones[clampi(int(v * n), 0, n - 1)], P.ids[i])

## Pinta só onde o id está na lista (marcas por cima da pele/roupa, nunca fora do corpo).
func paint(x: int, y: int, c: String, onl: Array) -> void:
	var id := idat(x, y)
	if id in onl:
		P.put(x, y, c, id)

func darken_at(x: int, y: int, ramp: Array, n: int, onl: Array) -> void:
	var id := idat(x, y)
	if not id in onl:
		return
	var nm := cname(x, y)
	if nm in ramp:
		P.put(x, y, shift(nm, ramp, -n), id)

## Distância até sair do id andando em dir.
func to_edge(x: int, y: int, id: int, dir: Vector2, maxd := 8) -> int:
	for k in range(1, maxd + 1):
		var q := Vector2(x + 0.5, y + 0.5) + dir * float(k)
		if idat(int(floor(q.x)), int(floor(q.y))) != id:
			return k
	return maxd + 1

## Distância até o FUNDO (atravessa outras partes do corpo): a borda de verdade da silhueta do tronco, mesmo com o
## braço passando na frente.
func to_bg(x: int, y: int, dir: Vector2, maxd := 9) -> int:
	for k in range(1, maxd + 1):
		var q := Vector2(x + 0.5, y + 0.5) + dir * float(k)
		var id := idat(int(floor(q.x)), int(floor(q.y)))
		if id == 0 or id == 15:
			return k
	return maxd + 1

## Membros grossos: a junta do rig é menor que o braço/perna do Bento; aqui ela vira do tamanho do membro.
func juntas_grossas() -> void:
	for pr in [[P.NEAR_THIGH, P.NEAR_SHIN], [P.FAR_THIGH, P.FAR_SHIN], [P.NEAR_UP, P.NEAR_FORE], [P.FAR_UP, P.FAR_FORE]]:
		var acc := Vector2.ZERO
		var n := 0
		for y in P.ch:
			for x in P.cw:
				if P.ids[y * P.cw + x] != pr[0]:
					continue
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if idat(x + d.x, y + d.y) == pr[1]:
						acc += Vector2(x, y)
						n += 1
						break
		if n > 0:
			P.joint(pr[0], pr[1], acc / float(n), 7.0)

# ================================================================================================ BENTO: corpo
## Fatias do tronco: barriga dura (t 0,3), peito de barril (t 0,6–0,85 na frente), corcunda e trapézio enormes atrás.
const BENTO_SL := [[-0.2, -5.6, 4.4], [-0.1, -6.4, 5.4], [0.08, -6.4, 6.2], [0.3, -6.0, 6.8], [0.48, -6.6, 6.6],
	[0.66, -8.0, 7.2], [0.8, -8.8, 7.0], [0.92, -8.4, 5.8], [1.0, -6.8, 4.2], [1.06, -4.8, 3.0], [1.12, -2.6, 2.0]]

func build_bento(roupao: bool) -> Dictionary:
	var o := {"lu": 17.5, "lf": 18.0, "lt": 19.5, "ls": 18.5,
		"skin": ["br1", "sk0", "sk1"], "hair": ["g1", "g3"], "brow": "g2",
		"head_side": HEAD_BENTO, "head_anchor_side": BENTO_ANCHOR, "faces_side": {}, "head_legend_extra": BENTO_LEG,
		"top": "none", "shirt": K_ROBE,
		"bottom": "shorts", "shorts": K_SHORTS, "band": K_BAND, "shorts_t": 0.55,
		"shoes": ["br0", "br1", "br2", "g3", "ink"], "socks": "", "shoe_maps": botina(),
		"sock_on": true, "sock_ramp": K_SOCK,
		"glove": "none", "glove_ramp": ["g2", "g3", "cream"],
		"sl_side": BENTO_SL, "shoulder": 1.55, "hip_w": 1.2, "belly": 1.6,
		"arm_r": [5.4, 4.0, 5.2, 3.7], "leg_r": [6.2, 4.8, 4.4, 2.8]}
	if roupao:
		o["top"] = "tshirt"
		o["sleeve_t"] = 0.95
		o["sleeve_add"] = 1.6
		o["trim"] = "p0"
	return P.build(o)

## Cabeça e pescoço grosso. O pescoço do rig é fino (2,6): aqui um pescoço de touro sai do trapézio e entra na nuca.
func pescoco(ctx: Dictionary) -> void:
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var hd: Vector2 = ctx.hd
	var a := top - dn * 2.0 - fr * 1.0
	var b: Vector2 = hd + P.rotv(V(-3.0, 5.0), float(ctx.hrot))     # sai atrás do queixo, embaixo da orelha
	P.limb(P.TORSO, a, b, 5.2, 4.4, ["br1", "sk0", "sk1"])

## Mão enfaixada: forma à mão, volume por código, voltas diagonais da fita, encardido e o nó dos dedos marcando.
func wrap_hand(id: int, el: Vector2, hand: Vector2, far: bool, force := "") -> void:
	var kf: Array = P.glove_kind(el, hand)
	var k: String = kf[0]
	var flip: bool = kf[1]
	if force != "":
		k = force
	var kk := "up" if k in ["up", "diag"] else ("down" if k == "down" else "side")
	var m: Dictionary = WRAP[kk]
	var d := (hand - el).normalized()
	P.pmap(id, m.rows, {"M": "g2"}, hand + d * 0.5, m.anchor, 0.0, flip)
	# a fita sobe 6 px pelo punho (mesma cor-chave: o volume pega mão e punho juntos)
	var fore: int = P.NEAR_FORE if not far else P.FAR_FORE
	var wr := hand - d * 3.0
	for y in range(int(wr.y) - 7, int(wr.y) + 8):
		for x in range(int(wr.x) - 7, int(wr.x) + 8):
			if idat(x, y) != fore:
				continue
			var q: Vector2 = Vector2(x + 0.5, y + 0.5) - (hand + HALF)
			if -q.dot(d) < 7.5:
				P.put(x, y, "g2", id)
	volume([id], ["g2"], FITA, 3.0, -0.12 if far else 0.0, 0.5)
	# voltas da fita (diagonais), encardido e as juntas dos dedos
	var c0 := hand + HALF
	for y in range(int(c0.y) - 12, int(c0.y) + 12):
		for x in range(int(c0.x) - 12, int(c0.x) + 12):
			if idat(x, y) != id:
				continue
			var q2 := Vector2(x + 0.5, y + 0.5) - c0
			var along := q2.dot(d)
			var side := q2.dot(Vector2(-d.y, d.x))
			if fposmod(along * 1.0 + side * 0.6, 3.0) < 0.8:
				darken_at(x, y, FITA, 1, [id])
			if hashf(x, y, 31) < 0.04:
				P.put(x, y, "br3" if not far else "br2", id)                    # encardido de café/graxa
			if along > 2.2 and absf(side) < 3.0 and int(side + 10.0) % 2 == 0:
				darken_at(x, y, FITA, 1, [id])                                    # nós dos dedos
	P.joint(fore, id, wr, 5.0)

# ------------------------------------------------------------------------------------------------ marcas na pele
func tatuagem(ctx: Dictionary) -> void:
	var sf: Vector2 = ctx.sf
	var el: Vector2 = ctx.elf
	var c := sf.lerp(el, 0.5)
	for j in TATTOO.size():
		var r: String = TATTOO[j]
		for i in r.length():
			var ch := r[i]
			if ch == ".":
				continue
			var x := int(c.x) - 3 + i
			var y := int(c.y) - 4 + j
			if idat(x, y) != P.NEAR_UP:
				continue
			var nm := cname(x, y)
			var col := "b1" if nm in ["sk1", "sk2"] else ("b0" if nm in ["sk0"] else "d2")
			if ch == "f":
				col = "st1" if nm in ["sk1", "sk2"] else "st0"
				if (i + j) % 2 == 0:
					col = "b1" if nm in ["sk1", "sk2"] else "b0"
			if hashf(x, y, 5) < 0.08:
				continue                                          # desbotada: falha aqui e ali
			P.put(x, y, col, P.NEAR_UP)

## Antebraço de estivador: duas veias saltadas (sobem do punho em zigue-zague) e a cicatriz de corda (faixa clara
## atravessada). Só no braço da frente; o de trás ganha só a veia.
func antebraco(el: Vector2, hand: Vector2, id: int, far: bool) -> void:
	var a := el
	var b := hand
	for y in range(int(minf(a.y, b.y)) - 7, int(maxf(a.y, b.y)) + 8):
		for x in range(int(minf(a.x, b.x)) - 7, int(maxf(a.x, b.x)) + 8):
			if idat(x, y) != id:
				continue
			var nm := cname(x, y)
			if not nm in SKIN:
				continue
			var bs := bone(x, y, a, b)
			var u := bs.x
			var s := bs.y
			# veia: segue o meio do lado da luz, ondulando
			var vs := 1.2 + 0.9 * sin(u * 14.0)
			if u > 0.25 and u < 0.85 and absf(s - vs) < 0.5:
				P.put(x, y, shift(nm, SKIN, -1), id)
			var vs2 := -1.0 + 0.7 * sin(u * 11.0 + 1.3)
			if not far and u > 0.4 and u < 0.8 and absf(s - vs2) < 0.45:
				P.put(x, y, shift(nm, SKIN, -1), id)
			# cicatriz de corda: faixa inclinada mais clara, com a borda escura embaixo
			if not far:
				var band := u * 9.0 + s * 0.45
				if band > 5.6 and band < 6.4:
					P.put(x, y, "sk2" if nm in ["sk1", "sk2", "sk0"] else "sk1", id)
				elif band >= 6.4 and band < 6.9:
					P.put(x, y, shift(nm, SKIN, -1), id)
			# pelo grisalho no antebraço
			if s < -1.0 and hashf(x, y, 17) < 0.03:
				P.put(x, y, "g2", id)

## Tronco: anatomia por cima do volume (peitoral, costelas, barriga dura, pelo, manchas de sol, cicatriz de gancho).
func tronco(ctx: Dictionary) -> void:
	var onl := [P.TORSO]
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var nm := cname(x, y)
			if not nm in SKIN:
				continue
			var ts := tcoord(x, y, ctx)
			var t := ts.x
			var ef := to_bg(x, y, ctx.fr, 8)
			var eb := to_bg(x, y, -(ctx.fr as Vector2), 9)
			# peitoral de barril: a borda de baixo do peito faz sombra curva
			if t > 0.58 and t < 0.66 and ef <= 6 and ef >= 1:
				var cur := 0.62 - (6.0 - ef) * 0.006
				if absf(t - cur) < 0.022:
					P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
			# costelas (3 traços curtos na lateral)
			if t > 0.42 and t < 0.58 and ef >= 6 and ef <= 8 and fposmod(t * 60.0, 4.0) < 1.0:
				P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
			# barriga dura de velho forte: luz forte na curva da frente
			if t > 0.3 and t < 0.48 and ef <= 2 and nm == "sk0":
				P.put(x, y, "sk1", P.TORSO)
			# umbigo
			if absf(t - 0.33) < 0.014 and ef == 2:
				P.put(x, y, "br1", P.TORSO)
			# pelo grisalho no peito (tufo) e na barriga (linha)
			if t > 0.62 and t < 0.9 and ef <= 3:
				var hh := hashf(x, y, 7)
				if hh < 0.2:
					P.put(x, y, "g3" if hh < 0.07 else "g2", P.TORSO)
			elif t > 0.32 and t < 0.56 and ef == 1 and hashf(x, y, 9) < 0.25:
				P.put(x, y, "g2", P.TORSO)
			# manchas de sol no alto das costas e ombro
			if t > 0.7 and eb <= 6 and nm in ["sk1", "sk2"] and hashf(x, y, 11) < 0.05:
				P.put(x, y, "sk0", P.TORSO)
			# vinco da coluna/omoplata (dá o peso da corcunda)
			if t > 0.45 and t < 0.86 and eb == 4:
				P.put(x, y, shift(nm, SKIN, -1), P.TORSO)
	# cicatriz de gancho na corcunda: um arco claro de 6 px com os pontos da costura
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (((ctx.top as Vector2) + HALF) - hip).length()
	var c0 := hip + dn * ln * 0.78 - fr * 6.0
	for i in 8:
		var ang := -0.6 + float(i) * 0.22
		var p := c0 + (dn * cos(ang) + fr * sin(ang)) * 3.2
		paint(int(p.x), int(p.y), "sk2", onl)
		if i % 2 == 0:
			var p2 := c0 + (dn * cos(ang) + fr * sin(ang)) * 4.2
			paint(int(p2.x), int(p2.y), "br1", onl)

## Corrente com a plaqueta de estiva: sai da nuca, desce pelo peito e, como ele é curvado, a plaqueta PENDURA
## longe do peito (o peso puxa para baixo). Não passa por cima do braço da frente.
func corrente(ctx: Dictionary) -> void:
	var top: Vector2 = ctx.top
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var a := top + dn * 0.5 + fr * 3.0
	var b := top - dn * 3.0 + fr * 10.0
	var drop := b + V(0, 7)
	var pts := []
	for i in 9:
		pts.append(a.lerp(b, float(i) / 8.0) + V(0, sin(float(i) / 8.0 * PI) * 1.0))
	for i in 7:
		pts.append(b.lerp(drop, float(i + 1) / 7.0))
	var k := 0
	for p in pts:
		var x := int(round(p.x))
		var y := int(round(p.y))
		if idat(x, y) >= P.NEAR_UP and idat(x, y) < 80:
			k += 1
			continue
		P.put(x, y, "st3" if k % 2 == 0 else "st1", 79)
		k += 1
	# plaqueta (chapa de estiva, número gravado)
	var pl := drop + V(-1, 1)
	for yy in 4:
		for xx in 3:
			var c := "st2"
			if xx == 0:
				c = "st3"
			if yy == 3 or xx == 2:
				c = "st1"
			if xx == 1 and yy in [1, 2]:
				c = "st0"
			var px := int(pl.x) + xx
			var py := int(pl.y) + yy
			if idat(px, py) >= P.NEAR_UP and idat(px, py) < 80:
				continue
			P.put(px, py, c, 79)

## Cinta de carga amarela com catraca na cintura (a cor que identifica de longe) e a ponta solta descendo pela coxa.
func cinta(ctx: Dictionary) -> void:
	var catraca := Vector2(-999, -999)
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var t := tcoord(x, y, ctx).x
			if t < 0.18 or t > 0.31:
				continue
			var ef := to_edge(x, y, P.TORSO, ctx.fr, 8)
			var eb := to_edge(x, y, P.TORSO, -(ctx.fr as Vector2), 12)
			var c := "y1"
			var u := (t - 0.18) / 0.13
			if u < 0.16 or u > 0.84:
				c = "y0"                                         # costura das bordas
			elif u > 0.6 and ef > 1:
				c = "y2" if ef <= 4 else "y1"
			if eb <= 3:
				c = "y0" if c != "y0" else "br3"
			if fposmod(float(x) * 0.5 + float(y), 6.0) < 0.6 and u > 0.2 and u < 0.8:
				c = "y0"                                         # trama da cinta
			if ef <= 4 and u > 0.1 and u < 0.95:
				c = "st3" if ef <= 1 else ("st2" if u < 0.5 else "st1")
				if ef == 3:
					c = "st0"
				catraca = Vector2(x, y)
			P.put(x, y, c, P.TORSO)
	if catraca.x > -900:
		# ponta solta da cinta descendo da catraca (por cima da coxa da frente)
		for i in range(1, 9):
			var p := catraca + V(-1.0 - float(i) * 0.25, float(i))
			for dx in [0, -1]:
				var x: int = int(p.x) + dx
				var y := int(p.y)
				if idat(x, y) in [0, P.NEAR_THIGH, P.TORSO, P.FAR_THIGH]:
					P.put(x, y, ("y1" if dx == 0 else "y0") if i < 8 else "y0", 56)
		P.put(int(catraca.x) - 3, int(catraca.y) + 9, "d1", 56)

## Calção de saco de café: trama, carimbo de exportação vermelho na coxa e a costura da barra.
func calcao(ctx: Dictionary) -> void:
	var ids_ := [P.TORSO, P.NEAR_THIGH, P.FAR_THIGH]
	volume([P.TORSO, P.NEAR_THIGH], K_SHORTS, SACO, 5.0, -0.04, 0.5)
	volume([P.FAR_THIGH], K_SHORTS, SACO, 4.0, -0.2, 0.45)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in ids_:
				continue
			var nm := cname(x, y)
			if not nm in SACO:
				continue
			if id == P.TORSO and tcoord(x, y, ctx).x > 0.2:
				continue
			# trama de juta: traços curtos alternados
			if (x + (y / 2) * 2) % 4 == 0 and y % 2 == 0:
				P.put(x, y, shift(nm, SACO, -1), id)
	# carimbo de exportação na coxa da frente: oval vermelho com a estrela e duas linhas de "texto"
	var c := ((ctx.nh as Vector2) + HALF).lerp(_knee_n + HALF, 0.35) + (ctx.fr as Vector2) * 0.5
	var oval := ["..rrrr..", ".r....r.", "r..y...r", "r.yyy..r", "r..y.l.r", ".r....r.", "..rrrr.."]
	for j in oval.size():
		var r: String = oval[j]
		for i in r.length():
			var ch := r[i]
			if ch == ".":
				continue
			var x := int(c.x) - 4 + i
			var y := int(c.y) - 3 + j
			if idat(x, y) != P.NEAR_THIGH or not cname(x, y) in SACO:
				continue
			if hashf(x, y, 21) < 0.15:
				continue
			P.put(x, y, "r1" if ch == "r" else ("r1" if ch == "y" else "r0"), P.NEAR_THIGH)
	# "SANTOS 60 KG" em traços de estêncil preto embaixo do carimbo
	for i in 7:
		var x := int(c.x) - 3 + i
		var y := int(c.y) + 5
		if i != 3 and idat(x, y) == P.NEAR_THIGH and cname(x, y) in SACO:
			P.put(x, y, "d2", P.NEAR_THIGH)

var _knee_n := Vector2.ZERO

## Meião grosso de lã (canelado) com a dobra por cima da botina.
func meiao() -> void:
	volume([P.NEAR_SHIN], K_SOCK, MEIAO, 3.0, 0.02, 0.5)
	volume([P.FAR_SHIN], K_SOCK, MEIAO, 3.0, -0.18, 0.45)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in [P.NEAR_SHIN, P.FAR_SHIN]:
				continue
			var nm := cname(x, y)
			if nm in ["g3", "cream"] and y % 2 == 0:
				P.put(x, y, shift(nm, MEIAO, -1), id)         # canelado

## Volume na pele de todos os membros e do tronco.
func pele(roupao: bool) -> void:
	volume([P.NEAR_UP, P.NEAR_FORE], SKIN, SKIN, 3.6, -0.06, 0.58)
	volume([P.FAR_UP, P.FAR_FORE], SKIN, SKIN, 3.6, -0.22, 0.5)
	volume([P.NEAR_THIGH, P.NEAR_SHIN], SKIN, SKIN, 3.6, -0.06, 0.55)
	volume([P.FAR_THIGH, P.FAR_SHIN], SKIN, SKIN, 3.6, -0.22, 0.5)
	if not roupao:
		volume([P.TORSO], SKIN, SKIN, 6.0, -0.05, 0.58)

## Toalha de rosto encardida dobrada no ombro da frente (felpa pontilhada, duas listras desbotadas nas pontas).
func toalha(ctx: Dictionary, front_len := 10.0, back_len := 12.0, sw := 0.0) -> void:
	var sf: Vector2 = ctx.sf
	var fr: Vector2 = ctx.fr
	var dn: Vector2 = ctx.dn
	var a: Vector2 = sf + fr * 3.0 + dn * 2.5
	var b: Vector2 = sf - fr * 2.5 + dn * 3.2
	var down := ((-dn) * 0.45 + V(0, 1) * 0.55).normalized()
	var af: Vector2 = a + down * front_len + V(sw, 0)
	var bf: Vector2 = b + down * back_len + V(-1.0 + sw, 0)
	P.limb(75, b, bf, 2.0, 2.4, ["g2", "g3", "cream"])
	P.limb(76, a, b, 2.1, 2.1, ["g3", "cream", "white"])
	P.limb(77, a, af, 2.0, 2.4, ["g3", "cream", "white"])
	P.joint(75, 76, b, 3.5)
	P.joint(76, 77, a, 3.5)
	volume([75, 76, 77], ["g2", "g3", "cream", "white"], TOALHA, 2.4, 0.0, 0.55)
	for pr in [[a, af, 77], [b, bf, 75]]:
		var s: Vector2 = pr[0]
		var e: Vector2 = pr[1]
		var dd := (e - s).normalized()
		var ln := (e - s).length()
		for y in range(int(minf(s.y, e.y)) - 4, int(maxf(s.y, e.y)) + 5):
			for x in range(int(minf(s.x, e.x)) - 4, int(maxf(s.x, e.x)) + 5):
				if idat(x, y) != pr[2]:
					continue
				var q: Vector2 = Vector2(x + 0.5, y + 0.5) - (s + HALF)
				var along: float = q.dot(dd)
				if absf(along - (ln - 3.0)) < 0.6 or absf(along - (ln - 5.0)) < 0.5:
					P.put(x, y, "b1" if along > ln - 4.0 else "b0", pr[2])
				elif along > ln + 1.2 and (x + y) % 2 == 0:
					P.put(x, y, "g2", pr[2])                     # franja
				elif hashf(x, y, 41) < 0.12:
					P.put(x, y, "g3", pr[2])                     # felpa encardida

# ------------------------------------------------------------------------------------------------ roupão
func roupao_saia(ctx: Dictionary, O: Vector2, hem_y: float) -> void:
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var top: Vector2 = (ctx.top as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var ln := (top - hip).length()
	var waist := hip + dn * ln * 0.26
	var y0 := int(waist.y) - 1
	var y1 := int(O.y + hem_y)
	var bx := 999
	var fx_ := -999
	for x in P.cw:
		if idat(x, y0) == P.TORSO:
			bx = mini(bx, x)
			fx_ = maxi(fx_, x)
	if bx == 999:
		return
	for y in range(y0, y1 + 1):
		var k := float(y - y0) / maxf(float(y1 - y0), 1.0)
		var xa := float(bx) - 0.5 - k * 5.0
		var xb := float(fx_) + 2.0 + k * 7.0
		# barra ondulada (o peso da lona)
		var hem_wave := 0
		for x in range(int(floor(xa)), int(ceil(xb)) + 1):
			hem_wave = 1 if (x / 4) % 2 == 0 else 0
			if y > y1 - hem_wave:
				continue
			P.put(x, y, "p1", 55)
	volume([55], K_ROBE, ROUP, 6.0, -0.04, 0.36)
	# dobras: sombras compridas que abrem da cintura para a barra + luz ao lado de cada dobra
	for y in range(y0 + 2, y1 + 1):
		var k := float(y - y0) / maxf(float(y1 - y0), 1.0)
		for f in [0.22, 0.48, 0.7]:
			var xa := float(bx) - 0.5 - k * 5.0
			var xb := float(fx_) + 2.0 + k * 7.0
			var xf := lerpf(xa, xb, f + (f - 0.5) * k * 0.3)
			var x := int(xf)
			if idat(x, y) == 55:
				var nm := cname(x, y)
				P.put(x, y, shift(nm, ROUP, -1), 55)
				if idat(x + 1, y) == 55 and k > 0.2:
					P.put(x + 1, y, shift(cname(x + 1, y), ROUP, 1), 55)
	# barra: costura escura
	for x in range(0, P.cw):
		for y in range(y1 - 2, y1 + 1):
			if idat(x, y) == 55 and idat(x, y + 1) != 55:
				P.put(x, y, "br1", 55)
	# estêncil na saia (lado de trás): a TAÇA de "frágil" (símbolo de carga) em tinta preta com falhas
	var taca := ["ttttt", "t...t", ".t.t.", "..t..", "..t..", ".ttt."]
	var cx := bx + 2
	var cy := y0 + 8
	for j in taca.size():
		for i in 5:
			if taca[j][i] == "t" and idat(cx + i, cy + j) == 55 and hashf(cx + i, cy + j, 51) > 0.12:
				P.put(cx + i, cy + j, "d1", 55)
	# cordão do roupão: nó na frente da cintura e as duas pontas caindo
	var kn := Vector2(float(fx_) - 1.0, float(y0) + 1.0)
	for d in [V(0, 0), V(1, 0), V(0, 1), V(1, 1)]:
		P.put(int(kn.x + d.x), int(kn.y + d.y), "br2" if d.y == 0 else "br1", 56)
	for i in range(2, 9):
		P.put(int(kn.x) + (1 if i % 3 != 0 else 0), int(kn.y) + i, "br2" if i % 2 == 0 else "br1", 56)
		P.put(int(kn.x) - 1, int(kn.y) + i + 1, "br1", 56)

## Costas do roupão no tronco: o símbolo de carga ESTE LADO PARA CIMA (duas setas sobre a barra) em estêncil grande.
func roupao_tronco(ctx: Dictionary) -> void:
	volume([P.TORSO, P.NEAR_UP, P.FAR_UP], K_ROBE, ROUP, 5.0, -0.02, 0.42)
	# trama da lona e dobras diagonais das costas (do ombro para a cintura)
	for y in P.ch:
		for x in P.cw:
			var id := idat(x, y)
			if not id in [P.TORSO, P.NEAR_UP, P.FAR_UP]:
				continue
			var nm := cname(x, y)
			if not nm in ROUP:
				continue
			if id == P.TORSO:
				var ts := tcoord(x, y, ctx)
				if fposmod(ts.x * 34.0 + ts.y * 0.9, 11.0) < 0.8 and ts.x > 0.35 and ts.x < 0.85 and ts.y < -2.0:
					P.put(x, y, shift(nm, ROUP, -1), id)
	var hip: Vector2 = (ctx.hip as Vector2) + HALF
	var dn: Vector2 = ctx.dn
	var fr: Vector2 = ctx.fr
	var ln := (((ctx.top as Vector2) + HALF) - hip).length()
	# símbolo ↑↑ sobre a barra, girado com as costas (desenhado em coordenadas do tronco: t para cima, s para a frente)
	var base := hip + dn * ln * 0.5 - fr * 7.0
	var sym := [
		".s...s.",
		"sss.sss",
		".s...s.",
		".s...s.",
		".s...s.",
		"sssssss",
	]
	for j in sym.size():
		for i in 7:
			if sym[j][i] != "s":
				continue
			var p := base + dn * float(5 - j) * 1.0 + fr * float(i - 3) * 0.8
			var x := int(floor(p.x))
			var y := int(floor(p.y))
			if idat(x, y) == P.TORSO and hashf(x, y, 61) > 0.1:
				P.put(x, y, "d1", P.TORSO)
	# gola xale de lona dobrada
	for y in P.ch:
		for x in P.cw:
			if idat(x, y) != P.TORSO:
				continue
			var ts := tcoord(x, y, ctx)
			if ts.x > 0.86 and ts.x < 1.0:
				var ef := to_edge(x, y, P.TORSO, fr, 5)
				if ef <= 3:
					P.put(x, y, "br3" if ef == 1 else "br2", P.TORSO)

# ------------------------------------------------------------------------------------------------ ganchos de pose
func bento_hooks(p: Dictionary, o := {}) -> Dictionary:
	var roup: bool = o.get("roupao", false)
	var has_towel: bool = o.get("toalha", false)
	var banco: bool = o.get("banco", false)
	p["before_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		if banco:
			# banquinho pendurado pela perna, de cabeça para baixo, nas costas (a mão de trás o segura por cima do ombro)
			P.pmap(15, BANCO_INV, BANCO_LEG, ctx.hb, Vector2i(14, 2))
		pescoco(ctx)
	p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		pass
	p["after_near_leg"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		pass
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		_knee_n = P.ik(ctx.nh, O + (p.toef as Vector2) + P.rotv(Vector2(Vector2i(3, 1) - Vector2i(11, 7)), 0.0), 19.5, 18.5, p.get("kf", Vector2(1, 0)))
		pele(roup)
		meiao()
		if roup:
			calcao(ctx)
			cinta(ctx)
			roupao_tronco(ctx)
			roupao_saia(ctx, O, -18.0)
		else:
			calcao(ctx)
			cinta(ctx)
			tronco(ctx)
			tatuagem(ctx)
		antebraco(ctx.elf, ctx.hf, P.NEAR_FORE, false)
		antebraco(ctx.elb, ctx.hb, P.FAR_FORE, true)
		wrap_hand(P.FAR_GLOVE, ctx.elb, ctx.hb, true, o.get("wfb", ""))
		wrap_hand(P.NEAR_GLOVE, ctx.elf, ctx.hf, false, o.get("wff", ""))
		if not roup:
			corrente(ctx)
		juntas_grossas()
		if has_towel:
			toalha(ctx, o.get("tf", 10.0), o.get("tb", 12.0), o.get("tsw", 0.0))
	return p

func frames_bento() -> Dictionary:
	var out := {}
	var bn := build_bento(false)
	# GUARDA: o muro inclinado. Tronco 30° para a frente, cabeça baixa e à frente (olha por baixo da sobrancelha), a mão
	# da frente baixa e comprida medindo a distância, a de trás embaixo do queixo. Base curta e larga, peso nos calcanhares.
	var g := {"hip": V(-6, -40), "top": V(13, -72), "head": V(23, -78), "hrot": 6.0, "toef": V(11, -1), "toeb": V(-13, -1),
		"sf": V(15, -68), "sb": V(6, -71),
		"hf": V(33, -54), "hb": V(31, -65), "pf": V(0.1, 1.0), "pb": V(-0.2, 1.0), "kf": V(1.0, -0.1), "kb": V(1.0, 0.1)}
	out["guarda"] = P.fight_frame(bn, bento_hooks(g), "Bento guarda", Vector2i(FW, FH), PIV)
	# ENTRADA: anda devagar de roupão; toalha no ombro da frente; banquinho pendurado nas costas pela mão de trás, por
	# cima do ombro; a mão da frente solta, comprida, quase no joelho.
	var br := build_bento(true)
	var e := {"hip": V(-1, -41), "top": V(12, -73), "head": V(21, -80), "hrot": 4.0, "toef": V(12, -1), "toeb": V(-9, -1),
		"shoeb": "ball", "sf": V(14, -69), "sb": V(6, -71),
		"hf": V(19, -40), "hb": V(-1, -72), "pf": V(-0.3, 1.0), "pb": V(1.0, 0.6), "kf": V(1.0, -0.1), "kb": V(1.0, 0.0)}
	out["entrada"] = P.fight_frame(br, bento_hooks(e, {"roupao": true, "toalha": true, "banco": true, "wff": "down", "wfb": "up", "tf": 11.0, "tb": 10.0}),
		"Bento entrada", Vector2i(FW, FH), PIV)
	# DE JOELHO NA CORDA: joelho de trás no chão, pé da frente plantado, tronco caído e cabeça baixa (cansado, não
	# vencido); a mão de TRÁS agarrada na corda lá em cima (por trás da cabeça, para o rosto aparecer), a da frente
	# empurrando o joelho; a toalha que o Hermes jogou no ombro.
	var k := {"hip": V(-6, -26), "top": V(12, -50), "head": V(23, -50), "hrot": 32.0, "toef": V(16, -1), "toeb": V(-22, -8),
		"shoeb": "kneel", "sf": V(14, -47), "sb": V(6, -50),
		"hf": V(21, -17), "hb": V(24, -79), "pf": V(1.0, 0.0), "pb": V(-0.6, -0.3), "kf": V(1.0, -0.4), "kb": V(0.2, 1.0)}
	out["joelho"] = P.fight_frame(bn, bento_hooks(k, {"toalha": true, "wfb": "up", "wff": "side", "tf": 8.0, "tb": 10.0, "tsw": 0.5}),
		"Bento joelho na corda", Vector2i(FW, FH), PIV)
	return out

# ================================================================================================ HERMES
const K_SHIRT := ["gr0", "gr1", "gr2"]
const K_PANTS := ["f0", "f1", "f2"]

func build_hermes() -> Dictionary:
	var o := {"lu": 10.5, "lf": 10.5, "lt": 13.5, "ls": 13.0,
		"skin": ["br1", "sk0", "sk1"], "hair": ["white", "white"], "brow": "white",
		"head_side": HEAD_HERMES, "head_anchor_side": HERMES_ANCHOR, "faces_side": {}, "head_legend_extra": HERMES_LEG,
		"top": "tshirt", "sleeve_t": 0.55, "sleeve_add": 1.0, "shirt": K_SHIRT, "shirt_detail": "", "trim": "",
		"bottom": "pants", "shorts": K_PANTS, "band": "f0", "pants_add": 1.0, "pants_shin_t": 0.86,
		"shoes": ["d1", "d2", "g0", "g2", "ink"],
		"shoe_maps": {"flat": {"rows": SAPATO, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 0.0},
			"ball": {"rows": SAPATO, "toe": Vector2i(9, 4), "ankle": Vector2i(3, 0), "ang": 0.0}},
		"glove": "fist", "shoulder": 0.84, "hip_w": 0.95, "belly": 2.8,
		"arm_r": [2.5, 1.9, 2.1, 1.6], "leg_r": [3.5, 2.7, 2.5, 1.6]}
	return P.build(o)

func hermes_hooks(p: Dictionary) -> Dictionary:
	p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
		# volume: pele, camisa (camiseta de baixo, gasta), calça de brim
		volume([P.NEAR_UP, P.NEAR_FORE, 62], SKIN, H_SKIN, 2.6, 0.02, 0.5)
		volume([P.FAR_UP, P.FAR_FORE, 22, 45], SKIN, H_SKIN, 2.6, -0.15, 0.45)
		volume([P.TORSO, P.NEAR_UP], K_SHIRT, CAMISA, 4.0, 0.0, 0.5)
		volume([P.FAR_UP], K_SHIRT, CAMISA, 3.0, -0.18, 0.45)
		volume([P.TORSO, P.NEAR_THIGH, P.NEAR_SHIN], K_PANTS, CALCA, 3.6, 0.0, 0.5)
		volume([P.FAR_THIGH, P.FAR_SHIN], K_PANTS, CALCA, 3.6, -0.18, 0.45)
		volume([P.NEAR_SHIN, P.FAR_SHIN], SKIN, H_SKIN, 2.0, -0.1, 0.4)
		# camisa: vinco, botões da carcela e o bolso; calça: barra dobrada (bainha clara) e o vinco
		for y in P.ch:
			for x in P.cw:
				var id := idat(x, y)
				var nm := cname(x, y)
				if id == P.TORSO and nm in CAMISA:
					var ts := tcoord(x, y, ctx)
					var ef := to_edge(x, y, P.TORSO, ctx.fr, 6)
					if ef == 2 and ts.x > 0.3 and ts.x < 0.9 and int(ts.x * 30.0) % 3 == 0:
						P.put(x, y, "g1", id)                                 # botões
					if ts.x > 0.62 and ts.x < 0.75 and ef >= 3 and ef <= 5:
						P.put(x, y, shift(nm, CAMISA, -1) if ts.x < 0.64 or ts.x > 0.73 else nm, id)   # bolso
					if (x + y * 3) % 13 == 0:
						P.put(x, y, shift(nm, CAMISA, -1), id)                # tecido gasto
				elif id in [P.NEAR_SHIN, P.FAR_SHIN, P.NEAR_THIGH, P.FAR_THIGH] and nm in CALCA:
					if idat(x, y + 1) != id or idat(x, y + 2) != id:
						P.put(x, y, "br2" if id < 50 else "br3", id)          # barra dobrada
					elif x % 4 == 0 and y % 3 == 0 and hashf(x, y, 8) < 0.3:
						P.put(x, y, shift(nm, CALCA, -1), id)                 # brim
		# suspensório vermelho (a alça da frente desce do ombro até a cintura, com o botão), e o de trás nas costas
		var hip: Vector2 = (ctx.hip as Vector2) + HALF
		var top: Vector2 = (ctx.top as Vector2) + HALF
		var dn: Vector2 = ctx.dn
		var fr: Vector2 = ctx.fr
		var ln := (top - hip).length()
		for st in [[2.2, 1.0], [-3.2, 0.0]]:
			for i in range(0, 30):
				var t := 0.24 + float(i) / 29.0 * 0.74
				var p2: Vector2 = hip + dn * ln * t + fr * (float(st[0]) + (1.0 - t) * 0.8)
				for w in [0.0, 1.0]:
					var x := int(floor(p2.x + fr.x * w))
					var y := int(floor(p2.y + fr.y * w))
					if idat(x, y) == P.TORSO:
						P.put(x, y, ("r2" if w == 1.0 else "r1") if st[1] == 1.0 else "r0", P.TORSO)
			var pb: Vector2 = hip + dn * ln * 0.27 + fr * float(st[0])
			if idat(int(pb.x), int(pb.y)) == P.TORSO:
				P.put(int(pb.x), int(pb.y), "y1", P.TORSO)
		# cronômetro pendurado no cordão (sai da nuca e cai à frente do peito)
		var a := top - fr * 1.0
		var b := top - dn * ln * 0.25 + fr * 4.0
		for i in 12:
			var q := a.lerp(b, float(i) / 11.0) + V(0, sin(float(i) / 11.0 * PI) * 0.8)
			var x := int(q.x)
			var y := int(q.y)
			if idat(x, y) < P.NEAR_UP:
				P.put(x, y, "g3" if i % 2 == 0 else "cream", 79)
		var wc := b + V(0, 2)
		var watch := [".kk.", "kwwk", "kwek", ".kk."]
		for j in 4:
			for i in 4:
				var ch: String = watch[j][i]
				if ch == ".":
					continue
				P.put(int(wc.x) - 1 + i, int(wc.y) + j, {"k": "st1", "w": "white", "e": "ink"}[ch], 79)
		P.put(int(wc.x) + 1, int(wc.y) - 1, "st2", 79)
		# balde pendurado na mão da frente: a alça de arame passa por baixo dos dedos
		var h: Vector2 = ctx.hf
		var top_l := h + V(-6, 7)
		var top_r := h + V(5, 7)
		P.pmap(57, BALDE, BALDE_LEG, h + V(0, 7), Vector2i(6, 0))
		for t in range(0, 13):
			var u := float(t) / 12.0
			var p3 := top_l.lerp(top_r, u) + V(0, -6.5 * sin(u * PI))
			P.put(int(round(p3.x)), int(round(p3.y)), "st2", 58)
		P.pmap(63, ["sll", "SsS"], {"S": "br1", "s": "sk0", "l": "sk1"}, h + V(0, -1), Vector2i(1, 0))
		# gota caindo do balde
		P.put(int(h.x) + 3, int(h.y) + 18, "b2", 57)
		# esponja na mão de trás, à frente da barriga
		P.pmap(46, ESPONJA, ESPONJA_LEG, (ctx.hb as Vector2) + V(2, -4), Vector2i(3, 2))
	return p

func frame_hermes() -> Image:
	var b := build_hermes()
	var p := {"hip": V(0, -30), "top": V(6, -50), "head": V(12, -56), "hrot": 8.0, "toef": V(8, -1), "toeb": V(-6, -1),
		"hf": V(4, -26), "hb": V(12, -37), "pf": V(-0.6, 1.0), "pb": V(0.0, 1.0), "far_glove_front": true,
		"kf": V(1.0, -0.2), "kb": V(1.0, -0.2)}
	return P.fight_frame(b, hermes_hooks(p), "Hermes parado", Vector2i(FW, FH), PIV)

# ================================================================================================ prancha
func painel(w: int, h: int, c := "b0") -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col(c))
	return im

func player_idle() -> Image:
	return P.load_png(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, PFW, PFH))

func opp_idle(oid: String) -> Image:
	return P.load_png(R + "assets/sprites/opponents/%s/%s_idle.png" % [oid, oid]).get_region(Rect2i(0, 0, PFW, PFH))

func altura(fr: Image, pivy: int) -> int:
	for y in fr.get_height():
		for x in fr.get_width():
			if fr.get_pixel(x, y).a > 0.0:
				return pivy - y + 1
	return 0

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func cordas(bg: Image, y_top: int, x0: int, x1: int) -> void:
	for ry in [y_top, y_top + 22]:
		for x in range(x0, x1):
			fx(bg, x, ry - 1, "ink")
			fx(bg, x, ry, "r2")
			fx(bg, x, ry + 1, "r1")
			fx(bg, x, ry + 2, "ink")
			if x % 7 == 0:
				fx(bg, x, ry, "r1")

func cartao(fr: Image, pvx: int, pvy: int, w: int, h: int, floor_y: int, extra := Callable()) -> Image:
	var bg := painel(w, h)
	L.R(bg, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	if extra.is_valid():
		extra.call(bg)
	bg.blend_rect(fr, Rect2i(Vector2i.ZERO, fr.get_size()), Vector2i(w / 2 - pvx, floor_y - pvy))
	return bg

func silhueta(fr: Image, c := "d1") -> Image:
	var s: Image = fr.duplicate()
	for y in s.get_height():
		for x in s.get_width():
			if s.get_pixel(x, y).a > 0.0:
				s.set_pixel(x, y, L.col(c))
	return s

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

## Costas do roupão aberto (chapado, 4x na prancha): lona com dobras, o FRÁGIL grande em estêncil, o símbolo de
## carga ESTE LADO PARA CIMA (setas sobre a barra) e a taça, com falhas de tinta.
func detalhe_roupao() -> Image:
	var w := 96
	var h := 92
	var im := painel(w, h, "d1")
	for y in range(4, h - 2):
		var k := float(y - 4) / float(h - 6)
		var half := 34.0 + k * 9.0
		if y < 12:
			half = 24.0 + float(y - 4) * 1.25
		for x in w:
			var u := (float(x) - (w / 2.0 - half)) / (2.0 * half)
			if u < 0.0 or u > 1.0:
				continue
			var v := 0.55 + (u - 0.5) * 0.5 + (bayer(x, y) - 0.5) * 0.14
			var c: String = ROUP[clampi(int(v * 5.0), 0, 4)]
			var fold := fposmod(float(x) + (u - 0.5) * k * 16.0, 13.0)
			if y > 16 and fold < 1.0:
				c = shift(c, ROUP, -1)
			elif y > 16 and fold < 2.0:
				c = shift(c, ROUP, 1)
			if (x * 3 + y * 7) % 11 == 0:
				c = shift(c, ROUP, -1)
			if y >= h - 4:
				c = "br1"
			fx(im, x, y, c)
	for x in range(34, 62):
		fx(im, x, 4, "br1")
		fx(im, x, 5, "br2")
	var tx := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	L.text_center(tx, "FRÁGIL", w / 2, 14, "d1", 2)
	L.text_center(tx, "ESTE LADO", w / 2, 66, "d1", 1)
	L.text_center(tx, "PARA CIMA", w / 2, 76, "d1", 1)
	# setas ↑↑ sobre a barra + taça
	var sym := [
		"...s.......s...",
		"..sss.....sss..",
		".sssss...sssss.",
		"...s.......s...",
		"...s.......s...",
		"...s.......s...",
		"...s.......s...",
		"sssssssssssssss",
	]
	for j in sym.size():
		for i in 15:
			if sym[j][i] == "s":
				for dd in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					fx(tx, w / 2 - 26 + i * 2 + dd.x, 38 + j * 2 + dd.y, "d1")
	var taca := ["ttttttt", "t.....t", ".t...t.", "..ttt..", "...t...", "...t...", ".ttttt."]
	for j in taca.size():
		for i in 7:
			if taca[j][i] == "t":
				for dd in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					fx(tx, w / 2 + 8 + i * 2 + dd.x, 40 + j * 2 + dd.y, "d1")
	for y in h:
		for x in w:
			if tx.get_pixel(x, y).a > 0.0 and im.get_pixel(x, y) != L.col("d1") and hashf(x, y, 71) > 0.1:
				im.set_pixel(x, y, L.col("d1"))
	return im

func cabeca_zoom(rows: Array, leg: Dictionary, k: int) -> Image:
	var w := 0
	for r in rows:
		w = maxi(w, (r as String).length())
	P.canvas(w + 2, rows.size() + 2)
	P.pmap(40, rows, leg, Vector2(1, 1), Vector2i.ZERO)
	var im: Image = P.finish()
	var bg := painel(im.get_width(), im.get_height())
	bg.blend_rect(flipped(im), Rect2i(Vector2i.ZERO, im.get_size()), Vector2i.ZERO)
	return P.scaled(bg, k)

func tattoo_zoom(k: int) -> Image:
	var im := painel(84, 28, "sk0")
	for y in 28:
		for x in 84:
			var v := 0.55 + (float(x) - 42.0) / 84.0 * 0.4 + (bayer(x, y) - 0.5) * 0.14
			im.set_pixel(x, y, L.col(SKIN[clampi(int(v * 5.0), 1, 4)]))
	var art := [
		"......aaa.....",
		"......a.a.....",
		"....aaaaaaa...",
		"......aaa.....",
		"......aaa.....",
		"......aaa.....",
		".a....aaa....a",
		".aa...aaa...aa",
		"..aa..aaa..aa.",
		"...aaaaaaaaa..",
		".....aaaaa....",
	]
	for j in art.size():
		for i in (art[j] as String).length():
			if art[j][i] == "a" and hashf(i, j, 5) > 0.12:
				im.set_pixel(35 + i, 2 + j, L.col("b1"))
	for x in range(4, 80):
		for y in range(14, 25):
			var edge := y == 14 or y == 24
			if hashf(x, y, 9) > 0.06:
				im.set_pixel(x, y, L.col("b0" if edge else "st2"))
	L.text_center(im, "N.S. DO CAIS", 42, 16, "b0", 1)
	return P.scaled(im, k)

func cena(bento: Image, hermes: Image) -> Image:
	var ar: Image = P.load_png(R + "assets/sprites/fight/arena_nacional_bg.png")
	var FLOOR_Y := 318
	P.canvas(18, 18)
	P.pmap(1, BANCO, BANCO_LEG, Vector2(1, 1), Vector2i.ZERO)
	var bq: Image = P.finish()
	for pr in [[296, 13], [352, 16], [404, 9]]:
		for y in range(FLOOR_Y - 2, FLOOR_Y + 3):
			for x in range(pr[0] - pr[1], pr[0] + pr[1] + 1):
				var e := Vector2((x - pr[0]) / float(pr[1]), (y - FLOOR_Y) / 2.5).length()
				if e <= 1.0 and (x + y) % 2 == 0:
					ar.set_pixel(x, y, L.shade(ar.get_pixel(x, y), -2))
	blit(ar, flipped(hermes), 410 - PIV_FLIPX, FLOOR_Y - 6 - int(PIV.y))
	blit(ar, flipped(bq), 386, FLOOR_Y - 6 - 16)
	blit(ar, player_idle(), 296 - PPIV.x, FLOOR_Y - PPIV.y)
	blit(ar, bento, 354 - PIV_FLIPX, FLOOR_Y - int(PIV.y))
	return ar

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

func prancha(fr: Dictionary, herm: Image) -> Image:
	var W := 2010
	var H := 3400
	var im := painel(W, H, "d1")
	titulo(im, "9B - AMOSTRA V3 (ROSTO NOVO): BENTO ARRIMO, \"O POSTE DO CAIS\", E SEU HERMES (PARA O DONO APROVAR)", 14, 10, 3)
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_amostra_fase9b_bento.gd): ESQUELETO NO RIG COMUM, VOLUME POR CAMPO DE DISTÂNCIA COM A LUZ ÚNICA, ANATOMIA, MARCAS E ROUPA POR CIMA; CABEÇAS, MÃOS, BOTINA, BANQUINHO E BALDE À MÃO. VIRADOS PARA A ESQUERDA. NADA NO MANIFEST.", 14, 40, "g3", 1)
	var y := 60
	var cw := 128
	var chh := 116
	var floor_y := 110
	# 0. ROSTO V2 x ROSTO V3: as cabeças em 8x e o corpo em 3x com cada uma
	titulo(im, "ROSTO V2 (REPROVADO: FOCINHO)  X  ROSTO V3 (PERFIL DE VELHO DURÃO) - CABEÇA EM 8X E NO CORPO EM 3X", 14, y, 2)
	y += 26
	var h2 := cabeca_zoom(HEAD_BENTO_V2, _leg_bento(), 8)
	var h3 := cabeca_zoom(HEAD_BENTO, _leg_bento(), 8)
	blit(im, h2, 14, y)
	L.text(im, "V2", 20, y + 6, "g2", 2, "ink")
	blit(im, h3, 14 + h2.get_width() + 12, y)
	L.text(im, "V3", 20 + h2.get_width() + 12, y + 6, "y1", 2, "ink")
	var hx0 := 14 + h2.get_width() + h3.get_width() + 36
	var antes := R + "docs/arte/mockups/fase9b_amostra_bento_antes/"
	var row := []
	for f in ["v2_bento_guarda.png", "v2_bento_joelho_corda.png"]:
		if FileAccess.file_exists(antes + f):
			row.append([cartao(P.load_png(antes + f), PIV_FLIPX, int(PIV.y), cw, chh, floor_y), "V2"])
	row.append([cartao(fr.guarda, PIV_FLIPX, int(PIV.y), cw, chh, floor_y), "V3"])
	row.append([cartao(fr.joelho, PIV_FLIPX, int(PIV.y), cw, chh, floor_y), "V3"])
	var x := hx0
	var i := 0
	for c in row:
		var crop: Image = (c[0] as Image).get_region(Rect2i(24, 0, 80, chh))
		var s3: Image = P.scaled(crop, 3)
		blit(im, s3, x, y)
		L.text(im, c[1], x + 6, y + 6, "g2" if c[1] == "V2" else "y1", 2, "ink")
		x += s3.get_width() + (24 if i == 1 else 8)
		i += 1
	y += maxi(chh * 3, h3.get_height()) + 20
	# 1. as poses
	titulo(im, "1. EM 3X, MESMO CHÃO: LUTADOR PADRÃO / BENTO EM GUARDA / NA ENTRADA / DE JOELHO NA CORDA / SEU HERMES", 14, y, 2)
	y += 26
	var pl := cartao(player_idle(), PPIV.x, PPIV.y, cw, chh, floor_y)
	var gu := cartao(fr.guarda, PIV_FLIPX, int(PIV.y), cw, chh, floor_y)
	var en := cartao(fr.entrada, PIV_FLIPX, int(PIV.y), cw, chh, floor_y)
	var jo := cartao(fr.joelho, PIV_FLIPX, int(PIV.y), cw, chh, floor_y, func(bg: Image) -> void:
		cordas(bg, floor_y - 79, 0, cw))
	var he := cartao(herm, PIV_FLIPX, int(PIV.y), cw, chh, floor_y)
	var cards := [[pl, "LUTADOR (PADRÃO)", altura(player_idle(), PPIV.y)], [gu, "BENTO: GUARDA", altura(fr.guarda, int(PIV.y))],
		[en, "BENTO: ENTRADA", altura(fr.entrada, int(PIV.y))], [jo, "BENTO: DE JOELHO NA CORDA", altura(fr.joelho, int(PIV.y))],
		[he, "SEU HERMES", altura(herm, int(PIV.y))]]
	x = 14
	for c in cards:
		var s3: Image = P.scaled(c[0], 3)
		blit(im, s3, x, y)
		for k2 in range(0, 11):
			var ry := y + (floor_y - k2 * 10) * 3
			if ry > y:
				L.R(im, x, ry, 6 if k2 % 5 == 0 else 3, 3, "g1")
		L.text(im, c[1], x + 6, y + 6, "white", 2, "ink")
		L.text(im, "%d PX" % c[2], x + 6, y + chh * 3 - 22, "y1", 2, "ink")
		x += s3.get_width() + 12
	y += chh * 3 + 16
	# 2. 1x e silhuetas
	titulo(im, "2. EM 1X (TAMANHO REAL) E A SILHUETA (TEM QUE LER SÓ PELO CONTORNO)", 14, y, 2)
	y += 26
	x = 14
	for c in cards:
		blit(im, c[0], x, y)
		x += cw + 6
	x += 20
	for f in [[player_idle(), PPIV.x, PPIV.y], [fr.guarda, PIV_FLIPX, int(PIV.y)], [fr.entrada, PIV_FLIPX, int(PIV.y)], [fr.joelho, PIV_FLIPX, int(PIV.y)], [herm, PIV_FLIPX, int(PIV.y)]]:
		var sc := painel(cw, chh, "cream")
		sc.blend_rect(silhueta(f[0]), Rect2i(Vector2i.ZERO, (f[0] as Image).get_size()), Vector2i(cw / 2 - int(f[1]), floor_y - int(f[2])))
		blit(im, sc, x, y)
		x += cw + 6
	y += chh + 20
	# 3. zoom 6x da guarda e do Hermes (para ver o acabamento)
	titulo(im, "3. ACABAMENTO AMPLIADO: BENTO EM GUARDA (6X), NA ENTRADA (5X) E SEU HERMES (6X)", 14, y, 2)
	y += 26
	var zx := 14
	for zi in [fr.guarda, fr.entrada, herm]:
		var bb := bbox(zi).grow(2)
		var zz := painel(bb.size.x, bb.size.y)
		zz.blend_rect(zi, bb, Vector2i.ZERO)
		var z6: Image = P.scaled(zz, 6 if zi != fr.entrada else 5)
		if zi == fr.entrada:
			z6 = P.scaled(zz, 5)
		blit(im, z6, zx, y)
		zx += z6.get_width() + 16
	var zh := 0
	for zi in [fr.guarda, fr.entrada, herm]:
		zh = maxi(zh, (bbox(zi).grow(2).size.y) * (6 if zi != fr.entrada else 5))
	y += zh + 20
	# 4. arena + detalhes
	titulo(im, "4. NA ARENA (3X, ARENA NACIONAL PROVISÓRIA)   |   COSTAS DO ROUPÃO (4X)   |   ROSTOS (8X)   |   TATUAGEM (6X)", 14, y, 2)
	y += 26
	var ar := cena(fr.guarda, herm)
	var crop: Image = ar.get_region(Rect2i(200, 196, 260, 136))
	var a2: Image = P.scaled(crop, 3)
	blit(im, a2, 14, y)
	var dx := 14 + a2.get_width() + 16
	var dr: Image = P.scaled(detalhe_roupao(), 4)
	blit(im, dr, dx, y)
	var hx := dx + dr.get_width() + 16
	var hb := cabeca_zoom(HEAD_BENTO, _leg_bento(), 8)
	blit(im, hb, hx, y)
	var hh := cabeca_zoom(HEAD_HERMES, _leg_hermes(), 8)
	blit(im, hh, hx, y + hb.get_height() + 30)
	L.text(im, "BENTO", hx + 4, y + hb.get_height() + 4, "white", 2, "ink")
	L.text(im, "HERMES", hx + 4, y + hb.get_height() + 34 + hh.get_height(), "white", 2, "ink")
	var tz := tattoo_zoom(6)
	blit(im, tz, hx + hb.get_width() + 16, y)
	y += maxi(a2.get_height(), dr.get_height()) + 20
	y = maxi(y, y)
	# 5. notas
	titulo(im, "5. O QUE CADA POSE MOSTRA", 14, y, 2)
	y += 26
	var notas := [
		"BENTO, O CORPO: O ÚNICO CURVADO PARA A FRENTE DO JOGO, UM MURO INCLINADO. PEITO DE BARRIL, PESCOÇO DE TOURO, TRAPÉZIO E CORCUNDA DE CARREGADOR, BARRIGA DURA DE VELHO FORTE, ANTEBRAÇOS DE ESTIVADOR (MAIS GROSSOS QUE A CANELA) COM VEIAS E A CICATRIZ DE CORDA, PERNAS CURTAS E GROSSAS. PELE CURTIDA COM MANCHAS DE SOL NOS OMBROS, PELO GRISALHO NO PEITO, NA BARRIGA E NO BRAÇO, CICATRIZ DE GANCHO COSTURADA NA CORCUNDA, TATUAGEM VELHA DE ÂNCORA COM A FITA 'N.S. DO CAIS' (NOME DE NAVIO INVENTADO), PLAQUETA DE ESTIVA NA CORRENTE (PENDURA LONGE DO PEITO PORQUE ELE É CURVADO).",
		"ROUPA DE LUTA: CALÇÃO DE LONA DE SACO DE CAFÉ (TRAMA DE JUTA, CARIMBO VERMELHO DE EXPORTAÇÃO NA COXA), CINTA DE CARGA AMARELA COM CATRACA DE AÇO NA CINTURA E A PONTA SOLTA (A COR QUE LÊ DE LONGE), MEIÃO GROSSO CANELADO DOBRADO, BOTINA DE CAIS COM A BIQUEIRA DE AÇO GASTA, FITA DE LONA ENCARDIDA NAS MÃOS.",
		"ROSTO V3: PERFIL HUMANO DE VELHO (A FRENTE DO ROSTO É QUASE RETA; SÓ A SOBRANCELHA E O NARIZ PASSAM DELA): TESTA ALTA COM DUAS RUGAS, SOBRANCELHA GROSSA SALIENTE CORTADA PELA CICATRIZ, OLHO FUNDO SOB A PÁLPEBRA PESADA, NARIZ QUEBRADO DE GENTE (CALO TORTO NO DORSO, PONTA LARGA), BOCA FINA COM O LÁBIO DE CIMA RECUADO, QUEIXO QUADRADO, BARBA BRANCA CURTA SÓ NA MANDÍBULA, ORELHA DE COUVE-FLOR NO MEIO DA CABEÇA, PESCOÇO GROSSO SAINDO ATRÁS DO QUEIXO, CABELO BRANCO RENTE.",
		"GUARDA: MÃO DA FRENTE BAIXA E COMPRIDA MEDINDO A DISTÂNCIA, A DE TRÁS EMBAIXO DO QUEIXO. ENTRADA: ROUPÃO DE LONA DE CARGA COM DOBRAS E PESO, O SÍMBOLO DE CARGA 'ESTE LADO PARA CIMA' NAS COSTAS E A TAÇA DE 'FRÁGIL' NA SAIA (O FRÁGIL ESCRITO APARECE INTEIRO NAS COSTAS, NO DETALHE), TOALHA DE ROSTO ENCARDIDA COM AS LISTRAS, BANQUINHO DE CANTO DE MADEIRA REMENDADA (TÁBUA NOVA, PREGOS, RACHADURA, CANTONEIRA DE LATA) PENDURADO PELA PERNA NAS COSTAS, DESENHADO À MÃO NESSA POSIÇÃO.",
		"DE JOELHO NA CORDA (O FIM): O JOELHO DE TRÁS NO CHÃO, O PÉ DA FRENTE PLANTADO, A CABEÇA BAIXA; A MÃO DE TRÁS AGARRADA NA CORDA, A DA FRENTE EMPURRANDO O JOELHO; A TOALHA QUE O HERMES JOGOU NO OMBRO. A CORDA SÓ EXISTE NA PRANCHA.",
		"SEU HERMES: 90 ANOS, BAIXINHO, BARRIGUDO E CURVADO. BONÉ DE PANO DO SINDICATO COM A ÂNCORA BORDADA, SOBRANCELHA DE VASSOURA, OLHO APERTADO, NARIZ GRANDE, BIGODE BRANCO, PALITO NO CANTO DA BOCA. CAMISETA DE BOTÃO GASTA COM BOLSO, SUSPENSÓRIO VERMELHO, CRONÔMETRO NO CORDÃO, CALÇA DE BRIM DOBRADA NA CANELA, BALDE DE LATA AMASSADO COM ÁGUA (PINGANDO) E A ESPONJA.",
		"HOMENAGEM SÓ PELO CONTEXTO (TOALHA, BANQUINHO, TREINADOR VELHO DE BONÉ COM BALDE). NADA DE CHAPÉU DE FELTRO, JAQUETA DE COURO, ROSTO DE ATOR OU NOME PARECIDO.",
		"ESCALA: LUTADOR 80 PX; BENTO %d PX MESMO CURVADO (AURÉLIO 89, AÇOUGUEIRO 92, LOBO 88); HERMES %d PX. QUADRO DE TRABALHO 128X136, PIVÔ (64,130); A GUARDA CABE NO QUADRO DE LUTA 112X104 / PIVÔ (56,98)." % [altura(fr.guarda, int(PIV.y)), altura(herm, int(PIV.y))],
		"AINDA PEDE PIXEL ARTIST HUMANO: OS ROSTOS EM 1X (CADA PIXEL CONTA), A TATUAGEM E O CARIMBO SÃO SÓ SUGESTÃO EM 1X (LEGÍVEIS SÓ NOS DETALHES), E O PANO (ROUPÃO, TOALHA) QUANDO VIRAR ANIMAÇÃO.",
	]
	for n in notas:
		y = _wrap(im, n, 14, y, W - 40, 2)
		y += 8
	y += 10
	return im.get_region(Rect2i(0, 0, W, y))

func _leg_bento() -> Dictionary:
	return P.head_legend(build_bento(false))

func _leg_hermes() -> Dictionary:
	return P.head_legend(build_hermes())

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
	for pair in [["BENTO", HEAD_BENTO], ["HERMES", HEAD_HERMES], ["BOTINA", BOTINA_FLAT], ["BANCO", BANCO_INV], ["BALDE", BALDE]]:
		var w0 := (pair[1][0] as String).length()
		for i in (pair[1] as Array).size():
			if (pair[1][i] as String).length() != w0:
				print("AVISO %s linha %d tem %d colunas (esperado %d)" % [pair[0], i, (pair[1][i] as String).length(), w0])
	var fr := frames_bento()
	var herm := frame_hermes()
	var vir := {"guarda": flipped(fr.guarda), "entrada": flipped(fr.entrada), "joelho": flipped(fr.joelho)}
	var hv := flipped(herm)
	# conferência: nenhuma cor-chave pode sobrar no quadro final
	for nm in vir:
		var im: Image = vir[nm]
		var sobra := {}
		for yy in im.get_height():
			for xx in im.get_width():
				var c := cn(im.get_pixel(xx, yy))
				if c in K_SHORTS + K_SOCK + K_ROBE + [K_BAND] + ["p0", "f0"]:
					sobra[c] = true
		if not sobra.is_empty():
			print("AVISO %s: cor-chave sobrando %s" % [nm, sobra.keys()])
	var sd := out + "assets/sprites/opponents/amostra_9b/"
	DirAccess.make_dir_recursive_absolute(sd)
	vir.guarda.save_png(sd + "amostra_bento_guarda.png")
	vir.entrada.save_png(sd + "amostra_bento_entrada.png")
	vir.joelho.save_png(sd + "amostra_bento_joelho_corda.png")
	hv.save_png(sd + "amostra_hermes_parado.png")
	DirAccess.make_dir_recursive_absolute(out + "docs/arte/mockups/")
	prancha(vir, hv).save_png(out + "docs/arte/mockups/fase9b_amostra_bento.png")
	for k in vir:
		var bb := bbox(vir[k])
		print("%s: altura %d px, caixa x %d..%d y %d..%d" % [k, int(PIV.y) - bb.position.y + 1, bb.position.x, bb.end.x - 1, bb.position.y, bb.end.y - 1])
	print("hermes: altura %d px" % [int(PIV.y) - bbox(hv).position.y + 1])
	if conferir:
		var nm2 := ["guarda", "entrada", "joelho", "hermes"]
		var j := 0
		for im3 in [vir.guarda, vir.entrada, vir.joelho, hv]:
			var bb3 := bbox(im3).grow(2)
			var zz := painel(bb3.size.x, bb3.size.y)
			zz.blend_rect(im3, bb3, Vector2i.ZERO)
			P.scaled(zz, 8).save_png(out + "zoom8_%s.png" % nm2[j])
			j += 1
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok ", out)
	quit()
