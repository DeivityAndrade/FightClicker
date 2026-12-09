extends SceneTree
## Fase 9c1 (Artista de Personagens): GENTE QUE SOBE A SERRA (gerador temple_climbers, só no templo) e as figuras dos
## 4 reforços. Textos e piadas: docs/fases/fase9c1-textos.md §2 e §4; uso: docs/fases/fase9c1-design.md §3.
## Mesmo formato dos alunos da Raízes (8a2) e da Comissão (8b2): quadro de pessoa 48x72, pivô (22,67), 4 quadros em laço,
## parados no lugar (cada um com o seu "tique"), no MESMO rig e acabamento (personagem_lib.gd, garage_frame 3/4).
## Padrão: .claude/skills/padrao-personagem. Cada um muda a SILHUETA, não só a cor:
##   climber_neusa    Dona Neusa Prado, 71: baixinha, casaco rosa-claro, cachos brancos, óculos, braços cruzados (a pose do
##                    Osmar) com a garrafa térmica verde em pé no braço, tênis de corrida rosa. Bate o pé: "demorou".
##   climber_arlindo  Seu Arlindo, 64: boné azul de carteiro, bigode branco, camisa amarela, bermuda, meia branca até a
##                    canela, bolsa de carteiro a tiracolo com envelope. Dedo levantado: "faltam só uns 40".
##   climber_jussara  Jussara, 38: cabelão de escova (o maior volume da serra), avental preto com a tesoura e o pente no
##                    bolso, argola dourada. Serve café da garrafa vermelha no copinho e oferece. Ninguém pediu.
##   climber_cleber   Cléber, 41: o mais alto e magro; camisa social, gravata frouxa, calça de alfaiataria e tênis de
##                    corrida neon, lanterna de cabeça acesa de dia, celular no alto procurando sinal.
##   climber_baltazar Baltazar, 58: o mais largo; boina, nariz torto, orelha de lutador, barba grisalha, camiseta listrada
##                    do cais, mochila com o travesseiro amarrado em cima. Dá um jab de velho e aponta o nariz: medalha.
##
## Rodar headless de uma pasta temporária com project.godot vazio (nunca no projeto), APPDATA temporário:
##   godot --headless --max-fps 30 --path <tmp> --script <repo>/tools/art/make_sprites_fase9c1_serra.gd -- <repo> <saida> [<prancha.png>]
## Grava <saida>/characters/climber_<nome>_idle.png, <saida>/fase9c1_serra.json (entradas para o manifest; quem registra
## é a UI/UX ou o Diretor de Arte), <saida>/seq/ (quadros na cena) e, se pedido, a prancha de conferência.
## Não lê nem grava o manifest do projeto.

const FW := 48
const FH := 72
const PIV := Vector2(22, 67)
const IDS := ["climber_neusa", "climber_arlindo", "climber_jussara", "climber_cleber", "climber_baltazar"]
## Pontos PROPOSTOS no terraço do templo (o Diretor de Arte confirma no layout final). Fora da zona do alvo
## (273..371 x 150..292), fora do painel fixado (x >= 506) e sem cobrir o rosto de ninguém da equipe (pontos do complexo).
const POS := {"climber_neusa": Vector2(152, 233), "climber_arlindo": Vector2(252, 231), "climber_jussara": Vector2(232, 292),
	"climber_cleber": Vector2(468, 336), "climber_baltazar": Vector2(92, 238)}
const FACING := {"climber_neusa": "direita", "climber_arlindo": "esquerda", "climber_jussara": "direita",
	"climber_cleber": "esquerda", "climber_baltazar": "direita"}
const FPS := {"climber_neusa": 6.0, "climber_arlindo": 5.0, "climber_jussara": 5.0, "climber_cleber": 5.0, "climber_baltazar": 4.0}
const QUEM := {
	"climber_neusa": "Dona Neusa Prado (gerador, 1ª unidade): baixinha, casaco rosa-claro, cachos brancos, óculos, braços cruzados como o Osmar com a garrafa térmica verde em pé no braço, tênis rosa. Laço: bate o pé (0 parada, 1 levanta o pé, 2 bate e ergue a sobrancelha, 3 levanta de novo).",
	"climber_arlindo": "Seu Arlindo (reforço 1, Corrimão): boné azul de carteiro, bigode branco, camisa amarela, bermuda, meia branca, bolsa a tiracolo com envelope. Laço: 0 mão no peito, 1 levanta o dedo, 2 dedo no alto falando (faltam só uns 40), 3 sacode o dedo.",
	"climber_jussara": "Jussara (reforço 2, Café): cabelão de escova, avental preto com tesoura e pente no bolso, argola dourada, garrafa térmica vermelha e copinho. Laço: 0 oferece o copo, 1 inclina a garrafa, 2 o café cai no copo, 3 oferece de novo com um sorriso.",
	"climber_cleber": "Cléber (reforço 3, Lanterna): o mais alto e magro; camisa social, gravata frouxa, tênis neon, lanterna de cabeça acesa, celular no alto. Laço: 0 olha o celular, 1 ergue na ponta dos pés, 2 tenta do outro lado, 3 olha de novo (sem sinal, a tela pisca).",
	"climber_baltazar": "Baltazar (reforço 4, Alojamento): o mais largo; boina, nariz torto, orelha de lutador, barba grisalha, camiseta listrada do cais, mochila com o travesseiro amarrado. Laço: 0 parado, 1 jab de velho, 2 aponta o nariz torto com o polegar (orgulho), 3 volta.",
}
## Em que momento cada um aparece (proposta para a UI/UX; o código decide).
const QUANDO := {"climber_neusa": "1+ unidade de temple_climbers", "climber_arlindo": "reforço climb_up_1 comprado",
	"climber_jussara": "reforço climb_up_2 comprado", "climber_cleber": "reforço climb_up_3 comprado",
	"climber_baltazar": "reforço climb_up_4 comprado"}

var L
var P
var report: Array = []

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================ cabeças 3/4 (dados desenhados à mão + volume de cabelo)
## Base = HEAD_34 da lib (o mesmo rosto: olho, sobrancelha, boca nos mesmos pixels). As cabeças abaixo são o HEAD_34
## deslocado por pad (colunas/linhas a mais à esquerda/em cima) com o cabelo e os acessórios de cada um desenhados por cima.

func padded(pad: Vector2i, w: int, h: int) -> Array:
	var g := []
	for j in h:
		var row := ""
		for i in w:
			var bi := i - pad.x
			var bj := j - pad.y
			var c := "."
			if bj >= 0 and bj < P.HEAD_34.size() and bi >= 0 and bi < (P.HEAD_34[bj] as String).length():
				c = P.HEAD_34[bj][bi]
			row += c
		g.append(row)
	return g

func setc(g: Array, i: int, j: int, c: String) -> void:
	if j < 0 or j >= g.size() or i < 0 or i >= (g[j] as String).length():
		return
	var r: String = g[j]
	g[j] = r.substr(0, i) + c + r.substr(i + 1)

func getc(g: Array, i: int, j: int) -> String:
	if j < 0 or j >= g.size() or i < 0 or i >= (g[j] as String).length():
		return "."
	return g[j][i]

## Escreve uma linha inteira a partir da coluna i (".": mantém o que estava, "_": apaga).
func over(g: Array, i: int, j: int, s: String) -> void:
	for k in s.length():
		var c := s[k]
		if c == ".":
			continue
		setc(g, i + k, j, "." if c == "_" else c)

## Nuvem de cabelo: elipse (centro, raios) com borda irregular; não cobre o rosto (pele) da linha face_row para baixo.
func cloud(g: Array, c: Vector2, r: Vector2, face_row: int, bump: float, seed_: int) -> void:
	for j in g.size():
		for i in (g[j] as String).length():
			var d := Vector2((i + 0.5 - c.x) / r.x, (j + 0.5 - c.y) / r.y)
			var ang := atan2(d.y, d.x)
			var edge := 1.0 + bump * sin(ang * 7.0 + seed_) * 0.5 + bump * 0.5 * sin(ang * 11.0 + seed_ * 2)
			if d.length() > edge:
				continue
			var cur := getc(g, i, j)
			if j >= face_row and cur in ["s", "S", "l", "e", "b", "E", "m", "x", "u", "o"]:
				continue
			var lvl := d.length() / edge
			var lit := (i + 0.5 - c.x) / r.x > 0.1 and (j + 0.5 - c.y) / r.y < -0.2
			setc(g, i, j, "H" if lvl > 0.86 or (i + 0.5 < c.x - r.x * 0.45 and lvl > 0.6) else ("j" if lit and lvl > 0.45 and lvl < 0.8 else "h"))

func head_neusa() -> Array:
	# cachos brancos de permanente (mais volume em cima e atrás), óculos de aro dourado, ruguinha na bochecha
	# (mapa à mão: HEAD_34 deslocado 2,2; cachos = h branco, H cinza-claro nas dobras; óculos = g aro, e olho)
	return [
		"....hHh.hHh.....",
		"..hhhhhhhhhhh...",
		".hhHhhhhHhhhhh..",
		"hhhhhhHhhhhhHhh.",
		"hHhhhhhhhhhHhhhh",
		"hhhHhhhhHhhhHhs.",
		"HhhhHhsslllllll.",
		"HhHhHSsbbsslbbl.",
		"hHhHESgegsggeg..",
		".HHEsSssssslll..",
		"..hHESssssssss..",
		"...HSssssssSSs..",
		"....SsssmmSs....",
		".....SSsssss....",
		".......SSSs.....",
	]

func head_arlindo() -> Array:
	# boné azul de carteiro (copa alta, faixa amarela com o envelope, aba para a frente), cabelo grisalho curto, bigode
	var pad := Vector2i(0, 2)
	var g := padded(pad, 16, 15)
	over(g, 0, 0, "...kkkkkk.......")
	over(g, 0, 1, "..Ccccckkkk.....")
	over(g, 0, 2, ".CcccccccckkC...")
	over(g, 0, 3, "CCcccccYWYcccC..")
	over(g, 0, 4, "CCCCCCCYYYCCCC..")
	over(g, 0, 5, "HHHHCCCCCCCVVVVv")
	over(g, 0, 6, "HHHHsslllllll___")
	over(g, 0, 7, "HHHSsbbsslbbl")
	over(g, 0, 11, ".HSssooooooS.")
	over(g, 0, 12, "..SsssmmmSs..")
	return g

func head_jussara() -> Array:
	# cabelão de escova bem feita (o maior volume da serra), franja varrida para o lado, argola dourada
	var pad := Vector2i(5, 4)
	var g := padded(pad, 22, 18)
	cloud(g, Vector2(10.2, 8.6), Vector2(10.0, 8.4), 8, 0.05, 1)
	over(g, 9, 8, "sslllllll")
	over(g, 5, 9, "HHHSsbbsslbbl")
	over(g, 5, 10, "HHESsesssles")
	over(g, 5, 11, "HEsSssssslll")
	over(g, 5, 12, "hHESssssssss")
	over(g, 5, 13, "hHSsssssssSs")
	over(g, 5, 14, "hHHSsssmmmSs")
	over(g, 5, 15, "HHHHSSsssss")
	over(g, 5, 16, ".HHH..SSSs")
	# franja varrida (cai da esquerda para a testa, lado do sol aceso)
	over(g, 8, 7, "hhhhjjhhhhH")
	over(g, 9, 8, "Hhhh")
	# argola dourada pendurada na orelha
	setc(g, 7, 13, "G")
	setc(g, 6, 14, "G")
	setc(g, 8, 14, "G")
	setc(g, 7, 15, "G")
	return g

func head_cleber() -> Array:
	# cabelo curto com risca de lado e entradas, lanterna de cabeça (elástico preto, lâmpada acesa na testa)
	var pad := Vector2i(0, 1)
	var g := padded(pad, 16, 14)
	over(g, 0, 0, "....HHHHHH.....")
	over(g, 0, 1, "..HHHhhhhHHH...")
	over(g, 0, 2, ".HHhhhhhjhhHH..")
	over(g, 0, 3, "HHHHHHHHHhHsl..")
	over(g, 0, 4, "BBBBBBBBBBBKKA.")
	over(g, 0, 5, "HHHHssllllllKAY")
	return g

func head_baltazar() -> Array:
	# boina marrom (achatada, caída para a frente), orelha de lutador, nariz torto, barba grisalha por fazer
	var pad := Vector2i(1, 1)
	var g := padded(pad, 16, 14)
	over(g, 0, 0, "....kkkkkk......")
	over(g, 0, 1, "..CccckkkkkcC...")
	over(g, 0, 2, ".CcccccccccccCC.")
	over(g, 0, 3, "CCCCCCCCCCCCCCCV")
	over(g, 0, 4, ".HHHHHHHHHHHHs..")
	over(g, 1, 5, "HHHHsslllllll")
	over(g, 1, 6, "HHHSsbbsslbbl")
	# orelha de couve-flor (mais grossa, com dobra) e nariz torto (a ponta vira para baixo e para trás)
	over(g, 0, 7, "EHEESsesssleSl")
	over(g, 0, 8, "EEEsSsssssSsll")
	over(g, 0, 9, ".EHESsssssssSS")
	return g

# ================================================================ corpo de cada um
func build(sid: String) -> Dictionary:
	var o := {}
	var rows := []
	var pad := Vector2i.ZERO
	match sid:
		"climber_neusa":
			rows = head_neusa(); pad = Vector2i(2, 2)
			o = {"hair": ["g3", "white"], "brow": "g2", "skin": ["sk1", "sk2", "y2"],
				"head_legend_extra": {"j": "white", "g": "st0"},
				"top": "tshirt", "sleeve_long": true, "shirt": ["f1", "f2", "f2"],
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "f1", "pants_add": 0.2,
				"shoes": ["g2", "white", "white", "f1", "f2"], "glove": "none", "shoulder": 0.86, "hip_w": 0.96, "belly": 1.2,
				"glu": 8.8, "glf": 9.2, "glt": 12.6, "gls": 11.8,
				"g_arm_r": [2.3, 1.9, 2.1, 1.6], "g_leg_r": [3.3, 2.6, 2.3, 1.4]}
		"climber_arlindo":
			rows = head_arlindo(); pad = Vector2i(0, 2)
			o = {"hair": ["g2", "g3"], "brow": "g3", "skin": ["br0", "sk0", "sk1"], "mustache": "white",
				"cap": ["b0", "b1", "b2"], "head_legend_extra": {"Y": "y1", "W": "white", "V": "b0", "v": "b1"},
				"top": "tshirt", "sleeve_t": 0.5, "shirt": ["y0", "y1", "y2"], "shirt_detail": "social",
				"bottom": "shorts", "shorts": ["b0", "b1", "b2"], "band": "br0", "shorts_t": 0.62,
				"belt": ["br0", "br1", "br1", "st3"], "sock_on": true, "sock_ramp": ["g3", "white", "b1"],
				"shoes": ["ink", "br0", "br1", "br2", "ink"], "glove": "fist", "shoulder": 0.95, "hip_w": 1.02, "belly": 2.4,
				"g_arm_r": [2.4, 1.9, 2.0, 1.5], "g_leg_r": [3.2, 2.4, 2.2, 1.4]}
		"climber_jussara":
			rows = head_jussara(); pad = Vector2i(5, 4)
			o = {"hair": ["r0", "r1"], "brow": "ink", "skin": ["br0", "sk0", "sk1"],
				"head_legend_extra": {"j": "r2", "G": "y1"},
				"top": "tshirt", "sleeve_t": 0.4, "shirt": ["p0", "p1", "p2"],
				"bottom": "pants", "shorts": ["b0", "b1", "b2"], "band": "d1", "pants_add": 0.3,
				"shoes": ["d1", "d2", "g1", "y0", "y0"], "glove": "fist", "shoulder": 0.9, "hip_w": 1.04,
				"g_arm_r": [2.2, 1.7, 1.9, 1.4], "g_leg_r": [3.3, 2.5, 2.2, 1.3]}
		"climber_cleber":
			rows = head_cleber(); pad = Vector2i(0, 1)
			o = {"hair": ["br0", "br1"], "brow": "br0", "skin": ["sk1", "sk2", "y2"],
				"head_legend_extra": {"j": "br2", "K": "d1", "A": "st3", "Y": "y2"}, "headband": "",
				"top": "tshirt", "sleeve_long": true, "shirt": ["b2", "b3", "white"], "shirt_detail": "social",
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "ink", "pants_add": 0.4,
				"belt": ["ink", "d1", "d1", "st3"],
				"shoes": ["gr1", "white", "white", "gr3", "gr3"], "glove": "fist", "shoulder": 0.92, "hip_w": 0.88,
				"glu": 10.6, "glf": 11.0, "glt": 15.2, "gls": 14.4,
				"g_arm_r": [2.1, 1.6, 1.8, 1.3], "g_leg_r": [3.0, 2.2, 2.0, 1.3]}
		"climber_baltazar":
			rows = head_baltazar(); pad = Vector2i(1, 1)
			o = {"hair": ["g1", "g2"], "brow": "g1", "skin": ["sk0", "sk1", "sk2"], "stubble": "g2",
				"cap": ["br0", "br1", "br2"], "head_legend_extra": {"V": "br0"},
				"top": "tshirt", "sleeve_t": 0.55, "shirt": ["g3", "cream", "white"],
				"bottom": "pants", "shorts": ["d1", "d2", "g0"], "band": "d1", "pants_add": 0.9,
				"shoes": ["ink", "d1", "d2", "g1", "ink"], "glove": "fist", "shoulder": 1.32, "hip_w": 1.18, "belly": 3.4,
				"g_arm_r": [3.2, 2.5, 2.7, 2.0], "g_leg_r": [3.9, 3.0, 2.7, 1.7]}
	rows = fix_rows(rows)
	o["head_34"] = rows
	o["head_anchor_34"] = Vector2i(6 + pad.x, 6 + pad.y)
	var b: Dictionary = P.build(o)
	b["faces_34"] = P._cut_faces(P.HEAD_34, P.FACES_34, rows, pad.x, pad.y)
	b["_pad"] = pad
	if sid == "climber_baltazar":
		# a barba não pinta o nariz torto (linha 8 do mapa, colunas do nariz)
		pass
	return b

func fix_rows(rows: Array) -> Array:
	var w := 0
	for r in rows:
		w = maxi(w, (r as String).length())
	var out := []
	for r in rows:
		out.append((r as String).rpad(w, "."))
	return out

# ================================================================ poses (relativas ao pivô, virado à direita)
func gpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -31), "top": V(1, -50), "head": V(1, -57), "sl": V(-7, -47), "sr": V(8, -47),
		"hl": V(-8, -50), "hr": V(10, -51), "el": V(-9, -40), "er": V(10, -40), "toel": V(-1, 0), "toer": V(10, 0)}
	for k in o:
		p[k] = o[k]
	return p

func sem(p: Dictionary, chaves: Array) -> Dictionary:
	for k in chaves:
		p.erase(k)
	return p

func shifted(p: Dictionary, dy: float) -> Dictionary:
	var q := p.duplicate()
	for k in ["hip", "top", "head", "sl", "sr", "hl", "hr", "el", "er"]:
		if q.has(k):
			q[k] = (q[k] as Vector2) + V(0, dy)
	return q

func poses(sid: String) -> Array:
	match sid:
		"climber_neusa":
			# baixinha: quadril -27, ombro -42, cabeça -48. Braços cruzados (como o Osmar, mãos escondidas), o pé da frente bate.
			var base := gpose({"hip": V(0, -27), "top": V(1, -43.5), "head": V(1.5, -49.5), "sl": V(-6, -41), "sr": V(7, -41),
				"hl": V(4, -35), "el": V(-6.5, -33.5), "hr": V(-3, -36.5), "er": V(7.5, -33.5),
				"toel": V(-1, 0), "toer": V(9, 0), "kl": V(1, 0), "kr": V(1, 0), "gkl": "", "gkr": ""})
			var f0 := base.duplicate()
			var f1 := base.duplicate()
			f1.merge({"toer": V(10, -2), "kr": V(1, -0.3)}, true)
			var f2 := shifted(base, 0.0)
			f2.merge({"face": "brow_up", "head": V(2, -49.5)}, true)
			var f3 := base.duplicate()
			f3.merge({"toer": V(10, -2), "kr": V(1, -0.3), "face": "brow_up", "head": V(2, -49.5)}, true)
			return [f0, f1, f2, f3]
		"climber_arlindo":
			# o dedo sobe acima do boné; a outra mão segura a alça da bolsa
			var base := {"hip": V(0, -31), "top": V(1.5, -49.5), "head": V(2, -56), "sl": V(-7, -46.5), "sr": V(8.5, -46.5),
				"hl": V(-5, -38), "el": V(-9.5, -38.5), "pl": V(-1, 0.4), "toel": V(-2, 0), "toer": V(9, 0), "kl": V(1, 0), "kr": V(1, 0),
				"gkl": "", "gkr": ""}
			var a0 := gpose(base); a0.merge({"hr": V(5, -43), "er": V(11, -39)}, true)
			var a1 := gpose(base); a1.merge({"hr": V(13, -55), "er": V(14, -45), "finger": "up", "face": "whoa"}, true)
			var a2 := gpose(base); a2.merge({"hr": V(13, -59), "er": V(14.5, -48), "finger": "up", "face": "talk", "head": V(2.5, -56.5)}, true)
			var a3 := gpose(base); a3.merge({"hr": V(15, -58), "er": V(14.5, -48), "finger": "tilt", "face": "whoa", "head": V(2.5, -56.5)}, true)
			return [a0, a1, a2, a3]
		"climber_jussara":
			# copinho na mão da frente (hr), garrafa na de trás (hl) que sobe e inclina para servir
			var base := {"hip": V(0, -31), "top": V(1.5, -50), "head": V(2, -56.5), "sl": V(-6.5, -47), "sr": V(8.5, -47),
				"hr": V(16, -37), "pr": V(0.3, 1), "toel": V(-2, 0), "toer": V(9, 0), "kl": V(1, 0), "kr": V(1, 0),
				"gkl": "", "gkr": ""}
			var j0 := sem(gpose(base), ["el", "er"]); j0.merge({"hl": V(-4, -35), "pl": V(-1, 0.3), "pot": 0, "face": "joy"}, true)
			var j1 := sem(gpose(base), ["el", "er"]); j1.merge({"hl": V(6, -40), "pl": V(-0.3, 1), "pot": 1}, true)
			var j2 := sem(gpose(base), ["el", "er"]); j2.merge({"hl": V(9, -42), "pl": V(-0.2, 1), "pot": 2, "face": "focus", "head": V(2.5, -56)}, true)
			var j3 := sem(gpose(base), ["el", "er"]); j3.merge({"hl": V(-4, -35), "pl": V(-1, 0.3), "pot": 0, "face": "wink", "hr": V(17, -38)}, true)
			var outj := []
			for p in [j0, j1, j2, j3]:
				var q := shifted(p, 1.5)
				outj.append(q)
			return outj
		"climber_cleber":
			# alto: quadril -34, ombro -51, cabeça -60. Mão de trás na cintura; a da frente com o celular no alto.
			var base := {"hip": V(0, -32.5), "top": V(1, -52), "head": V(1.5, -57.5), "sl": V(-6, -49), "sr": V(7.5, -49),
				"hl": V(-6, -35), "pl": V(-1, -0.3), "toel": V(-2, 0), "toer": V(9, 0), "kl": V(1, 0), "kr": V(1, 0),
				"gkl": "", "gkr": ""}
			var c0 := gpose(base); c0.merge({"hr": V(15, -51), "pr": V(0.4, 1), "phone": 0, "face": "focus"}, true)
			var c1 := shifted(gpose(base), -1.5)
			c1.merge({"hr": V(14, -59.5), "pr": V(1, 0.4), "phone": 1, "face": "huh", "head": V(1.5, -57), "toel": V(-2, -0.5), "toer": V(9, -0.5),
				"shoel": "34ball", "shoer": "34ball"}, true)
			var c2 := shifted(gpose(base), -1.5)
			c2.merge({"hr": V(6, -60), "pr": V(1, 0.2), "phone": 1, "face": "huh", "head": V(1, -57.5), "toel": V(-2, -0.5), "toer": V(9, -0.5),
				"shoel": "34ball", "shoer": "34ball"}, true)
			var c3 := gpose(base); c3.merge({"hr": V(15, -51.5), "pr": V(0.4, 1), "phone": 2, "face": "whoa"}, true)
			for p in [c0, c1, c2, c3]:
				(p as Dictionary).erase("er")
				(p as Dictionary).erase("el")
			return [c0, c1, c2, c3]
		"climber_baltazar":
			var base := {"hip": V(0, -31), "top": V(1, -50), "head": V(2, -56), "sl": V(-8, -47), "sr": V(9.5, -47),
				"toel": V(-3, 0), "toer": V(10, 0), "kl": V(1, 0), "kr": V(1, 0)}
			var b0 := gpose(base); b0.merge({"hl": V(-6, -36), "el": V(-11, -40), "hr": V(9, -37), "er": V(13, -40)}, true)
			var b1 := gpose(base)
			b1.merge({"hip": V(0.5, -31), "top": V(2.5, -50), "head": V(3.5, -56), "sl": V(-6.5, -47.5), "sr": V(11, -47.5),
				"hl": V(-2, -45), "el": V(-10, -41), "hr": V(20, -47), "pr": V(0.2, 1), "gkr": "side", "face": "effort", "tw": 1.0}, true)
			b1.erase("er")
			var b2 := gpose(base)
			b2.merge({"hl": V(-6, -36), "el": V(-11, -40), "hr": V(12, -53), "er": V(15, -44), "gkr": "up", "thumb": true, "face": "joy"}, true)
			var b3 := gpose(base); b3.merge({"hip": V(0, -30.5), "top": V(1, -49.5), "head": V(2, -55.5), "hl": V(-6, -35.5), "el": V(-11, -39.5),
				"hr": V(9, -36.5), "er": V(13, -39.5)}, true)
			return [b0, b1, b2, b3]
	return []

# ================================================================ adereços (ganchos da pose, na ordem certa de profundidade)
func pix(lib, x: int, y: int, c, id: int) -> void:
	lib.put(x, y, c, id)

## Pinta só onde ainda não tem nada (fica ATRÁS do que já foi desenhado: mochila, travesseiro).
func pix_behind(lib, x: int, y: int, c, id: int) -> void:
	if x < 0 or y < 0 or x >= lib.cw or y >= lib.ch:
		return
	if lib.ids[y * lib.cw + x] != 0:
		return
	lib.put(x, y, c, id)

func stamp(lib, rows: Array, legend: Dictionary, x0: int, y0: int, id: int, behind := false) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[i]
			if ch == "." or not legend.has(ch):
				continue
			if behind:
				pix_behind(lib, x0 + i, y0 + j, legend[ch], id)
			else:
				pix(lib, x0 + i, y0 + j, legend[ch], id)

## Barra do casaco/avental abaixo da cintura (por cima das coxas, por baixo dos braços).
func skirt(lib, hip: Vector2, rows: Array, legend: Dictionary, dx: int, dy: int) -> void:
	stamp(lib, rows, legend, int(round(hip.x)) + dx, int(round(hip.y)) + dy, 31)

func hooks(sid: String, p: Dictionary, q: int) -> void:
	match sid:
		"climber_neusa":
			p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# casaco até o meio da coxa (rosa-claro, zíper claro, bolso), sobre a legging
				skirt(lib, ctx.hip, [
					"SssssssllW",
					"SsssssslllW",
					"SSssssskklW",
					"SSsssssslllW",
					"SSSsssssslll",
					".FFFFFFFFFFF",
				], {"S": "f1", "s": "f2", "l": "f2", "W": "white", "k": "f1", "F": "f1"}, -6, -2)
			p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# garrafa térmica verde em pé no braço cruzado (copo-tampa branco, alça escura)
				var hx := int(round(ctx.hl.x)) + 4
				var hy := int(round(ctx.hl.y)) - 1
				stamp(lib, [
					".www.",
					"wWWWw",
					"dgGGl",
					"dgGGl",
					"dgGGl",
					"dgGGl",
					"dgGGl",
					".dgg.",
				], {"w": "g3", "W": "white", "d": "gr0", "g": "gr1", "G": "gr2", "l": "gr3"}, hx - 2, hy - 8, 78)
				# braços cruzados legíveis: borda de cima dos antebraços pega luz, a de baixo faz sombra
				rim_limb(lib, [61, 70], "white", "f1")
				# o braço da frente passa por cima da garrafa (a garrafa está apoiada no braço)
				var ex := int(round(ctx.hr.x))
				var ey := int(round(ctx.hr.y))
				for i in range(ex - 1, hx + 4):
					for j in range(ey + 1, ey + 3):
						if lib.ids[clampi(j, 0, lib.ch - 1) * lib.cw + clampi(i, 0, lib.cw - 1)] == 78 and j >= hy - 1:
							pix(lib, i, j, "f2" if j == ey + 1 else "f1", 79)
		"climber_arlindo":
			p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# alça da bolsa: do ombro de trás, cruzando o peito até o quadril da frente
				var a: Vector2 = ctx.sr + V(-1, 0)
				var b2: Vector2 = ctx.hip + V(-5, 1)
				var n := int(maxf(absf(a.x - b2.x), absf(a.y - b2.y)))
				for k in range(n + 1):
					var pt := a.lerp(b2, float(k) / float(n)).round()
					pix(lib, int(pt.x), int(pt.y), "br1", 32)
					pix(lib, int(pt.x) + 1, int(pt.y), "br0", 32)
				# bolsa de carteiro (couro, aba com fivela, envelope branco saindo)
				stamp(lib, [
					"....Ww...",
					"..WWwW...",
					"BBBBBBBBB",
					"BbbbbbbbB",
					"Bbbbybbbb",
					"BBbbbbbbb",
					"BBbbbbbbb",
					".BBBBBBB.",
				], {"W": "white", "w": "g3", "B": "br1", "b": "br2", "y": "y1"}, int(round(ctx.hip.x)) - 9, int(round(ctx.hip.y)) - 2, 33)
			p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				if p.has("finger"):
					var hr: Vector2 = ctx.hr
					var hx := int(round(hr.x))
					var hy := int(round(hr.y))
					if p.finger == "up":
						pix(lib, hx, hy - 3, "sk1", 76); pix(lib, hx, hy - 4, "sk1", 76); pix(lib, hx, hy - 5, "sk0", 76)
					else:
						pix(lib, hx + 1, hy - 3, "sk1", 76); pix(lib, hx + 1, hy - 4, "sk1", 76); pix(lib, hx + 2, hy - 5, "sk0", 76)
		"climber_jussara":
			p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# avental preto da cintura ao meio da coxa, bolso com o pente e a tesoura (argolas de aço para fora)
				var top: Vector2 = ctx.top
				var hip: Vector2 = ctx.hip
				# peitilho do avental + alça no pescoço
				var tx := int(round(top.x))
				var ty := int(round(top.y))
				for j in range(ty + 4, int(round(hip.y)) - 1):
					for i in range(tx - 3, tx + 4):
						pix(lib, i, j, "d2" if i < tx + 2 else "g0", 31)
				pix(lib, tx - 3, ty + 2, "d1", 31); pix(lib, tx - 3, ty + 3, "d1", 31)
				pix(lib, tx + 3, ty + 2, "d1", 31); pix(lib, tx + 3, ty + 3, "d1", 31)
				skirt(lib, hip, [
					"DddddddggG",
					"DdddddddggG",
					"DddRRRddgG.",
					"DddPPPPdgG.",
					"DddPPPPddgG",
					"DDddddddddg",
					".DDDDDDDDD.",
				], {"D": "d1", "d": "d2", "g": "g0", "G": "g1", "P": "d1", "R": "g1"}, -6, -2)
				# tesoura grande e pente no bolso do avental (as argolas de aço para fora do bolso)
				var hx := int(round(hip.x)) - 1
				var hy := int(round(hip.y)) - 1
				stamp(lib, [
					"oo...oo",
					"o.o.o.o",
					".oo.oo.",
					"...v...",
					"..v.v..",
					".v...v.",
					"v.....v",
				], {"o": "st3", "v": "st3"}, hx, hy - 1, 35)
			p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# copinho branco na mão da frente
				var hr: Vector2 = ctx.hr
				var cx := int(round(hr.x)) + 1
				var cy := int(round(hr.y)) - 4
				stamp(lib, ["CCCC", "cwwC", ".cw.", ".cc."], {"C": "g3", "c": "g3", "w": "white"}, cx - 1, cy, 77)
				if int(p.pot) == 0:
					pix(lib, cx, cy - 1, "white", 77)   # vapor
					pix(lib, cx + 1, cy - 2, "white", 77)
					pix(lib, cx, cy - 3, "white", 77)
				# garrafa térmica vermelha (tampa branca, alça escura); inclina para servir
				var hl: Vector2 = ctx.hl
				var rows := [".ww..", "wWWw.", "RrrrK", "RrrrK", "RrrrK", "RrrrK", "RrrrK", "RRrr.", ".RR.."]
				var leg := {"w": "g3", "W": "white", "R": "r0", "r": "r1", "K": "d1"}
				var ang := 0.0
				if int(p.pot) == 1:
					ang = 35.0
				elif int(p.pot) == 2:
					ang = 62.0
				P.pmap(74, rows, leg, hl + V(0, -3), Vector2i(2, 5), ang, false)
				if int(p.pot) == 2:
					# o café cai do bico no copo
					var sp: Vector2 = hl + V(0, -3) + P.rotv(V(0, -5), 62.0) + V(1, 0)
					var n := int(round(cy - sp.y))
					for k in range(n):
						pix(lib, int(round(lerpf(sp.x, cx + 0.5, float(k) / maxf(n, 1)))), int(sp.y) + k, "br0", 76)
		"climber_cleber":
			p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# gravata vermelha frouxa: nó um pouco abaixo do colarinho, ponta torta
				var top: Vector2 = ctx.top
				var tx := int(round(top.x)) + 1
				var ty := int(round(top.y))
				stamp(lib, ["rR", ".r", ".rR", "..r", ".rR", ".rr", "..R"], {"r": "r1", "R": "r2"}, tx - 1, ty + 2, 34)
				# crachá da empresa no cinto (a fita já foi para o bolso)
				pix(lib, tx + 3, int(round(ctx.hip.y)) - 1, "white", 34)
				pix(lib, tx + 3, int(round(ctx.hip.y)), "b2", 34)
			p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				# celular (de lado, tela acesa voltada para ele); no quadro 3 a tela pisca vermelho (sem sinal)
				var hr: Vector2 = ctx.hr
				var px := int(round(hr.x))
				var py := int(round(hr.y)) - 4
				var scr := "b3" if int(p.phone) != 2 else "r2"
				stamp(lib, ["KK", "Ks", "Ks", "KK"], {"K": "d1", "s": scr}, px - 1, py, 77)
				if int(p.phone) == 1:
					pix(lib, px + 2, py - 1, "y2", 77)   # "uma barrinha?"
				# facho da lanterna de cabeça (acesa de dia): cone curto para a frente, translúcido
				var hd: Vector2 = ctx.hd
				var lx := int(round(hd.x)) + 9
				var ly := int(round(hd.y)) - 2
				beam.append([lx, ly, 1 if q % 2 == 0 else 0])
		"climber_baltazar":
			p["after_torso"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				var top: Vector2 = ctx.top
				var hip: Vector2 = ctx.hip
				var tx := int(round(top.x))
				var ty := int(round(top.y))
				# mochila de lona verde atrás das costas (só onde não tem corpo) e o travesseiro amarrado em cima
				var bx := tx - 17
				var by := ty - 1
				stamp(lib, [
					"..GGGGGGGGG...",
					".GggggggggggG.",
					"GgggglgggggggG",
					"GgkkkkkkkgggGG",
					"GgkgggggkgggGG",
					"GgkgggggkggggG",
					"GgkkkkkkkggggG",
					"GgggggggggggGG",
					"GgggggggggggGG",
					"GGgggggggggGG.",
					".GGgggggggGG..",
					"..GGGGGGGGG...",
				], {"G": "gr0", "g": "gr1", "k": "gr0", "l": "gr2"}, bx, by, 5, true)
				# travesseiro de fronha florida amarrado em cima da mochila com corda (passa da cabeça para trás)
				stamp(lib, [
					"...cccRcccccc....",
					".ccwwwRwwwwwwcc..",
					"cwwfwwRwwwfwwwwc.",
					"cwwwwwRwwwwwwfwwc",
					"cwfwwwRwwfwwwwwwc",
					".cwwwwRwwwwwfwwc.",
					"..cccccccccccc...",
				], {"c": "cream", "w": "white", "f": "f2", "R": "br2"}, bx - 3, by - 6, 6, true)
				# alça da mochila no ombro de perto
				var s: Vector2 = ctx.sl
				for k in 9:
					pix(lib, int(round(s.x)) + 2 + (k / 4), int(round(s.y)) - 1 + k, "gr0", 32)
				# camiseta listrada do cais (listras azuis sobre o creme), também nas mangas
				stripes(lib, [30, 31, 20, 32])
			p["after_left"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				stripes(lib, [60])
			p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void:
				stripes(lib, [70])
				if p.get("thumb", false):
					# polegar apontando o nariz (para trás e para cima, na direção do rosto)
					var hr: Vector2 = ctx.hr
					var hx := int(round(hr.x))
					var hy := int(round(hr.y))
					pix(lib, hx - 1, hy - 3, "sk1", 76); pix(lib, hx - 2, hy - 4, "sk1", 76); pix(lib, hx - 2, hy - 5, "sk0", 76)

## Antebraço deitado: a linha de cima pega luz, a de baixo vira sombra (lê o braço cruzado por cima do casaco).
func rim_limb(lib, ids_ok: Array, top_c: String, bot_c: String) -> void:
	for y in range(1, lib.ch - 1):
		for x in lib.cw:
			var id: int = lib.ids[y * lib.cw + x]
			if not ids_ok.has(id):
				continue
			var up: int = lib.ids[(y - 1) * lib.cw + x]
			var dn: int = lib.ids[(y + 1) * lib.cw + x]
			if not ids_ok.has(up) and up != 0:
				lib.img.set_pixel(x, y, L.col(top_c))
			elif not ids_ok.has(dn):
				lib.img.set_pixel(x, y, L.col(bot_c))

## Listras horizontais (a cada 3 linhas) só nos pixels de camiseta dos ids pedidos.
func stripes(lib, ids_ok: Array) -> void:
	var map := {L.col("g3").to_html(false): "b0", L.col("cream").to_html(false): "b1", L.col("white").to_html(false): "b2"}
	for y in lib.ch:
		if y % 3 != 0:
			continue
		for x in lib.cw:
			var id: int = lib.ids[y * lib.cw + x]
			if not ids_ok.has(id):
				continue
			var hx: String = lib.img.get_pixel(x, y).to_html(false)
			if map.has(hx):
				lib.img.set_pixel(x, y, L.col(map[hx]))

# ================================================================ rostos extras
## Sobrancelha que sobe ("e aí, vem ou não vem?"), fala, piscadela. Por linha do HEAD_34 (o _cut_faces desloca).
const EXTRA_FACES := {
	"brow_up": {4: "HHHHsbblllbbl", 5: "HHHSsssssllll"},
	"talk": {10: "..SssxxxsSs..", 11: "...SSsxss...."},
	"wink": {6: "HHESsesssSxs.", 10: "..Ssxsssxss..", 11: "...Ssxxxss..."},
}

var beam: Array = []

func gen(sid: String) -> Array:
	var b := build(sid)
	var pad: Vector2i = b._pad
	var extra: Dictionary = P._cut_faces(P.HEAD_34, EXTRA_FACES, b.head_34, pad.x, pad.y)
	for k in extra:
		b.faces_34[k] = extra[k]
	var left: bool = FACING[sid] == "esquerda"
	var out := []
	var ps := poses(sid)
	for i in ps.size():
		var p: Dictionary = ps[i]
		beam = []
		hooks(sid, p, i)
		var im: Image = P.garage_frame(b, p, "%s[%d]" % [sid, i], Vector2i(FW, FH), PIV)
		for bm in beam:
			draw_beam(im, bm[0], bm[1], bm[2])
		luz(im, p)
		if left:
			im.flip_x()
		_check_bounds(im, sid, i)
		out.append(im)
	return out

## Facho da lanterna: cone translúcido amarelo-claro saindo da testa (por cima do fundo, nunca do corpo).
func draw_beam(im: Image, x0: int, y0: int, strong: int) -> void:
	var c: Color = L.col("y2")
	for k in range(1, 9):
		var half := int(k / 3)
		for d in range(-half, half + 1):
			var x := x0 + k
			var y := y0 + d + int(k / 5)
			if x < 1 or y < 1 or x >= FW - 1 or y >= FH - 1:
				continue
			if im.get_pixel(x, y).a > 0.0:
				continue
			var a := (0.9 if strong == 1 else 0.75) * (1.0 - float(k) / 11.0)
			if absi(d) == half and half > 0:
				a *= 0.5
			im.set_pixel(x, y, Color(c, a))
	im.set_pixel(x0, y0, L.col("white"))

## Luz igual à dos alunos (8a2) e da Comissão (8b2): pernas 1 tom abaixo, emenda de 2 linhas em xadrez.
func luz(im: Image, p: Dictionary) -> void:
	var y_perna := int(round(PIV.y + (p.hip as Vector2).y)) + 7
	for y in range(y_perna, FH):
		for x in FW:
			var c := im.get_pixel(x, y)
			if c.a == 0.0 or c.a < 0.99:
				continue
			if y < y_perna + 2 and (x + y) % 2 == 0:
				continue
			im.set_pixel(x, y, L.shade(c, -1))

func _check_bounds(im: Image, id: String, i: int) -> void:
	for y in FH:
		for x in FW:
			if im.get_pixel(x, y).a > 0.0 and (x == 0 or y == 0 or x == FW - 1 or y == FH - 1):
				report.append("AVISO %s[%d]: pixel na borda do quadro (%d,%d)" % [id, i, x, y])
				return

# ================================================================ prancha
func _load(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func scaled(im: Image, k: int) -> Image:
	var r: Image = im.duplicate()
	r.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return r

func fr_of(sheet: Image, q: int) -> Image:
	return sheet.get_region(Rect2i(q * FW, 0, FW, FH))

func checker(dst: Image, x: int, y: int, w: int, h: int, cell: int) -> void:
	for yy in range(0, h, cell):
		for xx in range(0, w, cell):
			L.R(dst, x + xx, y + yy, mini(cell, w - xx), mini(cell, h - yy), "g1" if ((xx / cell + yy / cell) % 2 == 0) else "g0")

## Equipe que já existe no complexo (os mesmos pontos valem no templo até o Diretor de Arte mudar).
const EQUIPE := [
	["fighter_idle", Vector2(303, 272), 0], ["coach_idle_gym", Vector2(196, 236), 0],
	["student_1_idle", Vector2(390, 250), 1], ["student_2_idle", Vector2(436, 257), 1], ["student_3_idle", Vector2(530, 316), 1],
	["student_4_idle", Vector2(24, 300), 1], ["neighbor_1_idle", Vector2(72, 322), 1], ["neighbor_2_idle", Vector2(126, 322), 1],
	["neighbor_3_idle", Vector2(590, 322), 1], ["uncle_1_idle", Vector2(400, 324), 1], ["uncle_2_idle", Vector2(484, 262), 1],
	["coach_1_idle", Vector2(548, 250), 1],
]
const PIVS := {"uncle_1_idle": Vector2(25, 67), "uncle_2_idle": Vector2(25, 67)}

func scene(repo: String, sheets: Dictionary, q: int, equipe: bool, who: Array) -> Image:
	var im := _load(repo + "docs/arte/mockups/fase9c1_templo_tarde_vazio.png")
	var sh := _load(repo + "assets/sprites/garage/floor_shadow.png")
	var people := []
	if equipe:
		for e in EQUIPE:
			var path: String = repo + "assets/sprites/characters/%s.png" % e[0]
			if not FileAccess.file_exists(path):
				continue
			var s := _load(path)
			var flip: bool = e[0] in ["student_2_idle", "student_3_idle", "uncle_1_idle", "uncle_2_idle"] and false
			people.append([e[0], e[1], PIVS.get(e[0], PIV), s, q % (s.get_width() / FW), flip])
	for sid in who:
		people.append([sid, POS[sid], PIV, sheets[sid], q, false])
	people.sort_custom(func(a, b): return (a[1] as Vector2).y < (b[1] as Vector2).y)
	for e in people:
		var pos := Vector2i(e[1])
		im.blend_rect(sh, Rect2i(Vector2i.ZERO, sh.get_size()), pos - Vector2i(16, 5))
		var f := fr_of(e[3], e[4])
		var pv: Vector2 = e[2]
		im.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), pos - Vector2i(pv))
	return im

func silhouette(im: Image) -> Image:
	var o: Image = im.duplicate()
	for y in o.get_height():
		for x in o.get_width():
			if o.get_pixel(x, y).a > 0.5:
				o.set_pixel(x, y, L.col("ink"))
			else:
				o.set_pixel(x, y, Color(0, 0, 0, 0))
	return o

func mockup(repo: String, sheets: Dictionary, path: String) -> void:
	var W := 1940
	var out: Image = L.blank(W, 3000)
	out.fill(L.col("d1"))
	var y := 6
	L.text(out, "FASE 9C1 - GENTE QUE SOBE A SERRA (gerador temple_climbers + 4 reforcos)   48x72, pivo (22,67), 4 quadros em laco, parados no lugar (padrao 8a2/8b2)", 6, y, "white")
	y += 14
	# 1) os 5 + lutador + Osmar lado a lado, 4x (quadro 0) e silhueta
	L.text(out, "LADO A LADO 4x (quadro 0): LUTADOR, OSMAR, NEUSA, ARLINDO, JUSSARA, CLEBER, BALTAZAR  |  abaixo: so a silhueta (tem de ler sem cor)", 6, y, "y1")
	y += 12
	var crop := Rect2i(2, 0, 44, 70)
	var lineup := [["LUTADOR", _load(repo + "assets/sprites/characters/fighter_idle.png")], ["OSMAR", _load(repo + "assets/sprites/characters/coach_idle_gym.png")]]
	var nomes := {"climber_neusa": "NEUSA 71", "climber_arlindo": "ARLINDO 64", "climber_jussara": "JUSSARA 38", "climber_cleber": "CLEBER 41", "climber_baltazar": "BALTAZAR 58"}
	for sid in IDS:
		var sh: Image = sheets[sid]
		if FACING[sid] == "esquerda":
			sh = sh.duplicate()
			# na prancha todos olham para a direita (como na folha de trabalho)
			var fl: Image = L.blank(sh.get_width(), FH)
			for q in 4:
				var f := fr_of(sh, q)
				f.flip_x()
				fl.blit_rect(f, Rect2i(0, 0, FW, FH), Vector2i(q * FW, 0))
			sh = fl
		lineup.append([nomes[sid], sh])
	var x := 6
	var k := 4
	for e in lineup:
		L.R(out, x, y, crop.size.x * k, crop.size.y * k, "g1")
		var f := scaled(fr_of(e[1], 0).get_region(crop), k)
		out.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(x, y))
		L.text(out, e[0], x + 4, y + crop.size.y * k + 3, "white")
		var s := scaled(silhouette(fr_of(e[1], 0).get_region(crop)), 2)
		L.R(out, x, y + crop.size.y * k + 14, crop.size.x * 2, crop.size.y * 2, "g3")
		out.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(x, y + crop.size.y * k + 14))
		var s1 := fr_of(e[1], 0).get_region(crop)
		L.R(out, x + crop.size.x * 2 + 8, y + crop.size.y * k + 14, crop.size.x, crop.size.y, "g1")
		out.blend_rect(s1, Rect2i(Vector2i.ZERO, s1.get_size()), Vector2i(x + crop.size.x * 2 + 8, y + crop.size.y * k + 14))
		x += crop.size.x * k + 8
	y += crop.size.y * k + 14 + crop.size.y * 2 + 10
	# 2) ciclos 4x
	L.text(out, "CICLOS 4x (quadros 0-3, como saem na folha; Arlindo e Cleber viram para a esquerda no jogo)", 6, y, "y1")
	y += 12
	var k2 := 4
	var cw := crop.size.x * k2 + 4
	x = 6
	var row_y := y
	var col := 0
	for sid in IDS:
		var bx := x
		for q in 4:
			checker(out, bx, row_y, crop.size.x * k2, crop.size.y * k2, 12)
			var f := scaled(fr_of(sheets[sid], q).get_region(crop), k2)
			out.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(bx, row_y))
			bx += cw
		L.text(out, str(nomes[sid]) + ": " + str(QUEM[sid]).split(". Laço:")[1].strip_edges() if str(QUEM[sid]).contains("Laço:") else "", x, row_y + crop.size.y * k2 + 2, "white")
		col += 1
		if col % 2 == 1:
			x = 6 + cw * 4 + 20
		else:
			x = 6
			row_y += crop.size.y * k2 + 16
	if col % 2 == 1:
		row_y += crop.size.y * k2 + 16
	y = row_y + 4
	# 3) na cena do templo (tarde), 1x os 4 quadros + 2x
	L.text(out, "NO TEMPLO 1x (quadros 0-3) com a equipe nos pontos do complexo; pontos propostos: " + _pos_txt(), 6, y, "y1")
	y += 12
	for q in 4:
		var sc := scene(repo, sheets, q, true, IDS)
		out.blit_rect(sc, Rect2i(0, 0, 640, 360), Vector2i(6 + (q % 3) * 644, y + (q / 3) * 364))
	# o 4º quadro ocupa a 2ª linha; ao lado dele, a cena só com a Dona Neusa (1 unidade)
	var only := scene(repo, sheets, 0, true, ["climber_neusa"])
	L.text(only, "1 UNIDADE: SO A DONA NEUSA", 8, 344, "white", 1, "ink")
	out.blit_rect(only, Rect2i(0, 0, 640, 360), Vector2i(6 + 644, y + 364))
	var sil := scene(repo, sheets, 0, false, IDS)
	L.text(sil, "SO OS 5 (sem a equipe)", 8, 344, "white", 1, "ink")
	out.blit_rect(sil, Rect2i(0, 0, 640, 360), Vector2i(6 + 644 * 2, y + 364))
	y += 364 * 2 + 6
	L.text(out, "NO TEMPLO 2x (quadro 0, recortes)", 6, y, "y1")
	y += 12
	var full := scene(repo, sheets, 0, true, IDS)
	var left_crop := scaled(full.get_region(Rect2i(40, 168, 300, 192)), 2)
	out.blit_rect(left_crop, Rect2i(Vector2i.ZERO, left_crop.get_size()), Vector2i(6, y))
	var right_crop := scaled(full.get_region(Rect2i(360, 168, 280, 192)), 2)
	out.blit_rect(right_crop, Rect2i(Vector2i.ZERO, right_crop.get_size()), Vector2i(6 + 610, y))
	y += 384 + 8
	out.crop(W, y)
	out.save_png(path)

func _pos_txt() -> String:
	var s := []
	for sid in IDS:
		s.append("%s %d,%d" % [sid.replace("climber_", ""), int(POS[sid].x), int(POS[sid].y)])
	return ", ".join(s)

# ================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var repo: String = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out_dir: String = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(repo + "tools/art/pixel_lib.gd").new()
	P = load(repo + "tools/art/personagem_lib.gd").new(L)
	var sheets := {}
	var entradas := {}
	DirAccess.make_dir_recursive_absolute(out_dir + "characters")
	DirAccess.make_dir_recursive_absolute(out_dir + "seq")
	for sid in IDS:
		var fr := gen(sid)
		var s: Image = P.strip(fr)
		s.save_png(out_dir + "characters/%s_idle.png" % sid)
		sheets[sid] = s
		entradas[sid] = {"file": "res://assets/sprites/characters/%s_idle.png" % sid, "frame_size": [FW, FH], "frames": fr.size(),
			"fps": FPS[sid], "pivot": [int(PIV.x), int(PIV.y)], "loop": true, "pos": [int(POS[sid].x), int(POS[sid].y)],
			"facing": FACING[sid], "shows_when": QUANDO[sid],
			"note": "Fase 9c1 (Artista de Personagens): " + QUEM[sid] + " Já virado para o lado certo (não espelhar). Sombra: floor_shadow nos pés. Gerador: tools/art/make_sprites_fase9c1_serra.gd."}
	var by := {"temple_climbers": {"people": ["climber_neusa"],
		"crew_people": {"climb_up_1": "climber_arlindo", "climb_up_2": "climber_jussara", "climb_up_3": "climber_cleber", "climb_up_4": "climber_baltazar"},
		"_nota": "Proposta: a Dona Neusa aparece com 1+ unidade (pessoas_desenhadas('temple_climbers') > 0); cada reforço comprado põe a pessoa dele na cena (crew_people). Cada uma com floor_shadow nos pés. pos = proposta do Artista de Personagens; o Diretor de Arte confirma no layout do templo."}}
	var f := FileAccess.open(out_dir + "fase9c1_serra.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"sprites": entradas, "by_data_id": by}, "\t"))
	f.close()
	if args.size() > 2:
		mockup(repo, sheets, args[2])
		for q in 4:
			scene(repo, sheets, q, true, IDS).save_png(out_dir + "seq/templo_%d.png" % q)
	var rf := FileAccess.open(out_dir + "relatorio.txt", FileAccess.WRITE)
	for l in P.log_lines:
		rf.store_line(l)
	rf.store_line("---- conferência")
	for l in report:
		rf.store_line(l)
	rf.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		if (l as String).begins_with("AVISO"):
			print(l)
	print("ok 9c1 serra: %d pessoas" % sheets.size())
	quit()
