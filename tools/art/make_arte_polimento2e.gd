extends SceneTree
## Polimento 2e (Diretor de Arte, skill padrao-personagem): NA MEDIDA (Boxe). PLACEHOLDER gerado por código.
## Rodar headless de uma pasta com project.godot vazio e APPDATA temporário (nunca no projeto):
##   python tools/art/poses_p2e.py
##   FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=<repo>/tools/art/golpes_p2e.json godot --headless --path <tmp> \
##       --script <repo>/tools/art/make_golpes_jogador.gd -- <tmp>/out_j
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_polimento2e.gd -- <tmp>/out_j <tmp>/out
##   python tools/art/manifest_p2e.py <tmp>/out_j <tmp>/out      (copia as folhas do lutador e registra tudo no manifest)
## ESCALA x2 (D2 do dono): TUDO é nativo e a tela desenha x2 (nearest): fundo 320x180 -> 640x360, folhas 112x104 -> 224x208.
## Mesmo parceiro, Osmar e fundo em todos os locais (D3).
## Grava no projeto (pasta do próprio script/../..):
##   assets/sprites/minigame/medida_bg.png                 ringuezinho de treino, 320x180 nativo (x2 = 640x360)
##   assets/sprites/minigame/medida_ropes.png              só cordas/postes/toalha (320x180, transparente): por cima do Osmar
##   assets/sprites/minigame/spar_partner_box_<nova>.png   o sparring do Choque, poses novas (112x104, pivô 56,98, virado à esq.)
##   assets/sprites/minigame/medida_osmar_<acao>.png       o Osmar fora das cordas (112x104, pivô 56,98, virado à esq.)
##   assets/sprites/minigame/medida_fx_puff.png            sopro do BUFANDO (12x10, 3 quadros)
##   assets/sprites/ui/icon_medida_16.png
##   docs/arte/mockups/polimento2e_*.png                   prancha (cenas x2 sobre o fundo + folhas)
## Grava em <out>: p2e_sprites.json (entradas do manifest) e p2e_layout.json (minigame_layout.medida). O lutador é do
## make_golpes_jogador.gd (lido de <out_j> só para a prancha).

var ROOT := ""
var ASSETS := ""
var MOCK := ""
var L
var P
var D: Dictionary
var G: Dictionary
var OUTJ := ""
var OUT := ""
var report: Array = []
var entradas := {}

const K := 2                                   # escala da tela (x2)
const FW := 112
const FH := 104
const PIV := Vector2i(56, 98)                  # pivô das folhas (depois de espelhar)
const PIV_LOCAL := Vector2(55, 98)             # pivô antes de espelhar (55 -> 56)
const BW := 320
const BH := 180
# pés na arte NATIVA (320x180); na tela = x2
const FEET_J := Vector2i(134, 140)             # lutador
const FEET_P := Vector2i(184, 140)             # parceiro (GAP 50, como a luta)
const FEET_O := Vector2i(240, 104)             # Osmar, fora das cordas, no chão atrás do ringue
const BAND_Y := 146                            # faixa de baixo (barra): y >= 146 nativo = 292 na tela
const WALL_Y := 97                             # rodapé
const BARRA_Y := 84                            # topo do barrado verde
const LONA_Y := 108                            # borda de trás da lona
const ROPE_Y := [76, 92]                       # cordas de trás (topo de cada uma)
const POST_X := [34, 286]
const LUZ := Vector2(160, 28)                  # a lâmpada
const MOUTH := [[13, -64], [13, -65]]          # boca do lutador no medida_puff (quadros A e B), relativa ao pivô

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUTJ = args[0].trim_suffix("/") + "/"
	OUT = args[1].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	ROOT = base.get_base_dir().get_base_dir() + "/"
	ASSETS = ROOT + "assets/sprites/"
	MOCK = ROOT + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(OUT)
	DirAccess.make_dir_recursive_absolute(ASSETS + "minigame")
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	D = JSON.parse_string(FileAccess.get_file_as_string(base + "/golpes_p2e.json"))
	G = JSON.parse_string(FileAccess.get_file_as_string(base + "/golpes.json"))
	var cords := cordas()
	var bg := medida_bg(cords)
	bg.save_png(ASSETS + "minigame/medida_bg.png")
	cords.save_png(ASSETS + "minigame/medida_ropes.png")
	reg("medida_bg", "minigame/medida_bg.png", BW, BH, 1, 0.0, [0, 0], {"layer": "fundo", "z": -100, "scale": K, "note":
		"Polimento 2e: cenário do NA MEDIDA, PINTADO em 320x180 NATIVO e desenhado x2 (nearest) = 640x360, no mesmo pixel dos "
		+ "personagens. O ringuezinho de treino da academia depois do expediente: parede de reboco lisa com o barrado verde, "
		+ "uma lâmpada só no meio (y 0..28: fio, cúpula e lâmpada), duas cordas de trás, postes com protetor vermelho/azul, "
		+ "canto da esquerda com balde e toalha, lona gasta. Parede LISA atrás das cabeças (x 90..230, y 30..84 nativo = "
		+ "tela 180..460, 60..168) para a frase e o PREPARAR. Faixa de baixo y >= 146 nativo (292 na tela) escura e lisa (d1): "
		+ "a barra fica ali. Sombras da dupla e do Osmar já pintadas. O mesmo em todos os locais (D3)."})
	reg("medida_ropes", "minigame/medida_ropes.png", BW, BH, 1, 0.0, [0, 0], {"layer": "cordas", "z": -50, "scale": K, "note":
		"Polimento 2e: SÓ as cordas, os postes e a toalha (o resto transparente), iguais aos do medida_bg. Desenhar x2 POR CIMA "
		+ "do Osmar e POR BAIXO da dupla: o Osmar fica 'fora das cordas'. Ordem: medida_bg, Osmar, medida_ropes, parceiro, lutador."})
	var parc := gera_parceiro()
	var osm := gera_osmar()
	var puff := fx_puff()
	strip(puff).save_png(ASSETS + "minigame/medida_fx_puff.png")
	reg("medida_fx_puff", "minigame/medida_fx_puff.png", 12, 10, 3, 10.0, [1, 6], {"loop": false, "facing": "direita",
		"scale": K, "note": "Polimento 2e: o SOPRO do lutador bufando (nuvenzinha que sai da boca e some, 3 quadros). Pivô = "
		+ "a boca: desenhar x2 em lutador_pés + mouth_point x2 (ver fight_player_medida_puff.mouth_point) uma vez por quadro "
		+ "B do bufando (ou só no começo). Sem contorno preto (é ar)."})
	var icon := icon_medida()
	icon.save_png(ASSETS + "ui/icon_medida_16.png")
	reg("icon_medida_16", "ui/icon_medida_16.png", 16, 16, 1, 0.0, [0, 0], {"note":
		"Polimento 2e: NA MEDIDA (luva de boxe vermelha com o traço do ponteiro numa barrinha verde/vermelha embaixo): balão "
		+ "do convite (à esquerda do IR), tela de prêmio, título. Mesmo molde do icon_aparador_16 / icon_spar_16."})
	var lut := carrega_lutador()
	prancha(bg, cords, parc, osm, lut, puff, icon)
	var f := FileAccess.open(OUT + "p2e_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entradas, "\t"))
	f.close()
	var f2 := FileAccess.open(OUT + "p2e_layout.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(layout(), "\t"))
	f2.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("p2e: %d entradas" % entradas.size())
	quit()

func reg(id: String, rel: String, fw: int, fh: int, frames: int, fps: float, piv: Array, extra := {}) -> void:
	var e := {"file": "res://assets/sprites/" + rel, "frame_size": [fw, fh], "frames": frames, "fps": fps, "pivot": piv}
	e.merge(extra, true)
	entradas[id] = e

# ------------------------------------------------------------------ utilidades
func strip(frames: Array) -> Image:
	var f0: Image = frames[0]
	var out: Image = L.blank(f0.get_width() * frames.size(), f0.get_height())
	for i in frames.size():
		out.blit_rect(frames[i], Rect2i(Vector2i.ZERO, f0.get_size()), Vector2i(i * f0.get_width(), 0))
	return out

func scaled(img: Image, k: int) -> Image:
	var o: Image = img.duplicate()
	o.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return o

func load_img(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func frames_of(path: String, fw: int) -> Array:
	var s := load_img(path)
	var out := []
	for i in s.get_width() / fw:
		out.append(s.get_region(Rect2i(i * fw, 0, fw, s.get_height())))
	return out

func confere(id: String, frames: Array) -> void:
	for i in frames.size():
		var im: Image = frames[i]
		for y in im.get_height():
			for x in [0, im.get_width() - 1]:
				if im.get_pixel(x, y).a > 0.0:
					report.append("AVISO %s[%d]: pixel na borda (x %d)" % [id, i, x])
					return
		for x in im.get_width():
			if im.get_pixel(x, 0).a > 0.0:
				report.append("AVISO %s[%d]: pixel na borda de cima" % [id, i])
				return

# ================================================================== CENÁRIO: o ringuezinho de treino, PINTADO 320x180
## Mesma academia da P2d (reboco + barrado verde), à noite, uma lâmpada no meio. Faixas chapadas (sem dither: x2).
## 2 = poça de luz, 1 = meia-luz, 0 = borda escura. Borda das faixas levemente irregular (nada de compasso).
func nivel(x: int, y: int) -> int:
	var nx := (x + 0.5 - LUZ.x) / 128.0
	var ny := (y + 0.5 - (LUZ.y + 70.0)) / 120.0
	var d := sqrt(nx * nx + ny * ny) + 0.03 * sin(float(x) * 0.29 + float(y) * 0.19)
	if d < 0.78:
		return 2
	if d < 1.08:
		return 1
	return 0

func pinta(c: Image, x: int, y: int, rampa: Array) -> void:
	if x >= 0 and y >= 0 and x < BW and y < BH:
		c.set_pixel(x, y, L.col(rampa[nivel(x, y)]))

func retangulo(c: Image, x0: int, y0: int, w: int, h: int, rampa: Array) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			pinta(c, x, y, rampa)

## borda lateral da lona (perspectiva leve): de (POST_X, LONA_Y) até fora da tela na frente
func lona_x0(y: int) -> float:
	return float(POST_X[0]) - (y - LONA_Y) * 1.05

func lona_x1(y: int) -> float:
	return float(POST_X[1]) + (y - LONA_Y) * 1.05

func medida_bg(cords: Image) -> Image:
	var c: Image = L.blank(BW, BH)
	# --- parede de reboco: lisa no meio (atrás das cabeças); manchas só nas bordas
	retangulo(c, 0, 0, BW, BARRA_Y, ["d1", "d2", "g0"])
	for m in [[6, 8, 16, 5, -1], [20, 46, 10, 4, 1], [268, 12, 14, 4, 1], [296, 40, 12, 5, -1], [250, 58, 8, 3, -1], [64, 64, 9, 3, -1]]:
		for y in range(m[1], m[1] + m[3]):
			for x in range(m[0], m[0] + m[2]):
				if (x == m[0] or x == m[0] + m[2] - 1) and (y == m[1] or y == m[1] + m[3] - 1):
					continue
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), m[4]))
	for t in [[10, 22], [16, 25], [8, 25], [300, 20], [306, 23], [294, 23]]:   # tijolo onde o reboco caiu
		for x in range(t[0], t[0] + 5):
			pinta(c, x, t[1], ["br0", "br1", "br1"])
			pinta(c, x, t[1] + 1, ["r0", "br0", "br0"])
	# --- barrado verde com friso claro, rodapé
	retangulo(c, 0, BARRA_Y, BW, WALL_Y - BARRA_Y, ["gr0", "gr0", "gr1"])
	retangulo(c, 0, BARRA_Y, BW, 1, ["gr1", "gr1", "gr2"])
	retangulo(c, 0, BARRA_Y + 1, BW, 1, ["d1", "gr0", "gr0"])
	retangulo(c, 0, WALL_Y, BW, 1, ["ink", "d1", "d1"])
	# --- chão de cimento atrás do ringue (onde o Osmar pisa)
	retangulo(c, 0, WALL_Y + 1, BW, LONA_Y - WALL_Y - 1, ["ink", "d1", "d2"])
	for x in [70, 250]:
		for y in range(WALL_Y + 2, LONA_Y):
			pinta(c, x + (y - WALL_Y) / 4, y, ["ink", "ink", "d1"])
	# --- relógio de parede (passou das dez: depois do expediente) e um aviso de papel, longe do meio
	relogio(c, 58, 40)
	for y in range(30, 46):
		for x in range(292, 304):
			var cor := "g3" if x < 303 else "g2"
			if y == 30:
				cor = "cream"
			if (y == 34 or y == 37 or y == 40) and x > 293 and x < 301:
				cor = "g1"
			c.set_pixel(x, y, L.shade(L.col(cor), -1 if nivel(x, y) == 0 else 0))
	c.set_pixel(297, 29, L.col("r1"))
	# --- a lona: lados em leve perspectiva; fora dela, o avental do ringue (escuro)
	for y in range(LONA_Y, BAND_Y):
		var x0 := lona_x0(y)
		var x1 := lona_x1(y)
		for x in BW:
			if x < x0 or x > x1:
				pinta(c, x, y, ["ink", "d1", "d1"])
			else:
				pinta(c, x, y, ["g1", "g2", "g3"])
	# borda de trás da lona (a lona dobra no avental) e as quinas laterais
	for x in range(int(lona_x0(LONA_Y)), int(lona_x1(LONA_Y)) + 1):
		pinta(c, x, LONA_Y, ["g2", "g3", "cream"])
		pinta(c, x, LONA_Y - 1, ["ink", "ink", "d1"])
	for y in range(LONA_Y, BAND_Y):
		pinta(c, int(lona_x0(y)), y, ["g2", "g3", "cream"])
		pinta(c, int(lona_x1(y)), y, ["g2", "g3", "cream"])
	# lona GASTA: manchas chapadas um tom abaixo (suor, fita velha) e o gasto claro no meio, onde se pisa
	for m in [[60, 124, 14, 4], [250, 120, 12, 3], [96, 113, 8, 2], [218, 136, 16, 3], [40, 138, 10, 3], [282, 134, 9, 2]]:
		for y in range(m[1], m[1] + m[3]):
			for x in range(m[0], m[0] + m[2]):
				if (x == m[0] or x == m[0] + m[2] - 1) and (y == m[1] or y == m[1] + m[3] - 1):
					continue
				if x >= lona_x0(y) + 1 and x <= lona_x1(y) - 1:
					c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))
	for y in range(118, 144):
		for x in range(118, 202):
			var nx := (x + 0.5 - 159.0) / 40.0
			var ny := (y + 0.5 - 131.0) / 12.0
			if nx * nx + ny * ny < 1.0 and nivel(x, y) == 2:
				c.set_pixel(x, y, L.col("cream"))
	# fita gasta marcando o meio (dois riscos claros, quebrados)
	for x in range(150, 170):
		if x % 5 != 4:
			c.set_pixel(x, 127, L.col("white"))
	# --- sombras: a dupla e o Osmar (chapadas, um tom abaixo)
	sombra(c, FEET_J.x, FEET_J.y, 17.0, 2.4)
	sombra(c, FEET_P.x, FEET_P.y, 17.0, 2.4)
	sombra(c, FEET_O.x, FEET_O.y, 11.0, 1.8)
	# --- a faixa de baixo: frente da lona (beirada clara) e o avental liso e escuro, onde fica a barra
	for x in BW:
		c.set_pixel(x, BAND_Y, L.col("g3" if (x > 20 and x < 300) else "g2"))
		c.set_pixel(x, BAND_Y + 1, L.col("ink"))
		for y in range(BAND_Y + 2, BH):
			c.set_pixel(x, y, L.col("d2" if y < BAND_Y + 4 else "d1"))
	# --- balde no chão, fora do canto da esquerda
	balde(c, 18, 94)
	# --- a lâmpada (fio, cúpula, lâmpada) e um anel de luz no teto que não existe: só a cúpula iluminada por dentro
	lampada(c)
	# --- cordas, postes e toalha (os mesmos do overlay)
	L.blit(c, cords, 0, 0)
	return c

func sombra(c: Image, cx: int, cy: int, rx: float, ry: float) -> void:
	for y in range(cy - 3, cy + 3):
		for x in range(int(cx - rx - 1), int(cx + rx + 2)):
			var nx := (x + 0.5 - cx) / rx
			var ny := (y + 0.5 - (cy - 0.5)) / ry
			if nx * nx + ny * ny <= 1.0 and x >= 0 and x < BW and y < BAND_Y:
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))

func relogio(c: Image, cx: int, cy: int) -> void:
	for y in range(-6, 7):
		for x in range(-6, 7):
			var d := sqrt(float(x * x + y * y))
			if d <= 6.4:
				var cor := "cream" if d < 5.0 else ("ink" if d > 5.6 else "g1")
				c.set_pixel(cx + x, cy + y, L.shade(L.col(cor), -1))
	for p in [Vector2i(0, -4), Vector2i(4, 0), Vector2i(0, 4), Vector2i(-4, 0)]:
		c.set_pixel(cx + p.x, cy + p.y, L.col("g1"))
	# ponteiros: 10 e pouco (hora para a esquerda-cima, minuto para cima)
	for i in range(0, 4):
		c.set_pixel(cx, cy - i, L.col("ink"))
	for p in [Vector2i(-1, 0), Vector2i(-2, -1), Vector2i(-3, -1)]:
		c.set_pixel(cx + p.x, cy + p.y, L.col("ink"))
	c.set_pixel(cx, cy, L.col("r1"))

func balde(c: Image, x0: int, y0: int) -> void:
	# balde de alumínio (st), alça, água com reflexo; luz vinda da direita (lâmpada)
	for y in range(0, 12):
		var w := 6 if y < 2 else (6 if y < 10 else 5)
		for k in range(-w, w + 1):
			var cor := "st1"
			if k <= -w + 1:
				cor = "st0"
			elif k >= w - 2:
				cor = "st2"
			if y == 4 or y == 9:
				cor = "st0" if k < w - 2 else "st1"
			if y == 0:
				cor = "st3" if k > -w else "st1"
			if k == -w or k == w or y == 11:
				cor = "ink"
			c.set_pixel(x0 + k, y0 + y, L.col(cor))
	for k in range(-4, 5):
		c.set_pixel(x0 + k, y0 + 1, L.col("b1" if k < 2 else "b2"))
	c.set_pixel(x0 + 2, y0 + 1, L.col("b3"))
	for p in [Vector2i(-6, -1), Vector2i(-5, -3), Vector2i(-3, -4), Vector2i(-1, -5), Vector2i(1, -5), Vector2i(3, -4), Vector2i(5, -3), Vector2i(6, -1)]:
		c.set_pixel(x0 + p.x, y0 + p.y, L.col("st2"))
	# esponja amarela na beira
	for p in [Vector2i(3, -1), Vector2i(4, -1), Vector2i(5, -1), Vector2i(4, -2)]:
		c.set_pixel(x0 + p.x, y0 + p.y, L.col("y0"))

func lampada(c: Image) -> void:
	var x := int(LUZ.x)
	for y in range(0, 20):
		c.set_pixel(x, y, L.col("ink"))
	# cúpula de esmalte verde-escuro (de fora) com a borda clara de dentro
	for y in range(20, 25):
		var w := (y - 20) + 2
		for k in range(-w, w + 1):
			var cor := "gr0" if k < w - 1 else "gr1"
			if y == 24:
				cor = "y1" if absi(k) < w - 1 else "gr1"
			if k == -w or k == w:
				cor = "ink"
			c.set_pixel(x + k, y, L.col(cor))
	for k in range(-1, 2):
		c.set_pixel(x + k, 25, L.col("y2"))
	c.set_pixel(x, 26, L.col("white"))
	# raios curtos (chapados, sem dither): só um brilho em volta da lâmpada
	for p in [Vector2i(-4, 27), Vector2i(4, 27), Vector2i(-6, 26), Vector2i(6, 26), Vector2i(0, 28)]:
		c.set_pixel(x + p.x, p.y, L.col("y1"))

## Cordas de trás, postes com protetor e a toalha (overlay que vai POR CIMA do Osmar).
func cordas() -> Image:
	var c: Image = L.blank(BW, BH)
	# cordas laterais (dos postes de trás até fora da tela, na frente): finas e escuras (estão de lado)
	for ry in ROPE_Y:
		for s in [-1, 1]:
			var px: int = POST_X[0] if s < 0 else POST_X[1]
			var x := px
			var y := float(ry)
			while x >= -2 and x <= BW + 1:
				var yi := int(round(y))
				for t in 2:
					var cor := "g2" if t == 0 else "g0"
					if x >= 0 and x < BW and yi + t < BAND_Y:
						c.set_pixel(x, yi + t, L.col(cor))
				x += s
				y += 0.62
	# cordas de trás: 2 px (luz em cima, sombra embaixo), um tom mais escuro nas pontas (fora da luz)
	for ry in ROPE_Y:
		for x in range(POST_X[0] + 2, POST_X[1] - 1):
			var n := nivel(x, ry)
			c.set_pixel(x, ry, L.col(["g2", "g3", "white"][n]))
			c.set_pixel(x, ry + 1, L.col(["g0", "g1", "g2"][n]))
	# postes de trás (aço) com o protetor do canto (vermelho à esquerda, azul à direita) nas duas cordas
	for i in 2:
		var px: int = POST_X[i]
		for y in range(ROPE_Y[0] - 5, LONA_Y):
			for k in range(-1, 2):
				c.set_pixel(px + k, y, L.col(["st0", "st1", "st2"][k + 1]))
			c.set_pixel(px - 2, y, L.col("ink"))
			c.set_pixel(px + 2, y, L.col("ink"))
		for k in range(-2, 3):
			c.set_pixel(px + k, ROPE_Y[0] - 6, L.col("ink"))
		var cr: Array = ["r0", "r1", "r2"] if i == 0 else ["b0", "b1", "b2"]
		for ry in ROPE_Y:
			for y in range(ry - 3, ry + 5):
				for k in range(-3, 4):
					var cor: String = cr[1]
					if k <= -2:
						cor = cr[0]
					elif k >= 2:
						cor = cr[2]
					if y == ry - 3 or y == ry + 4 or k == -3 or k == 3:
						cor = "ink"
					c.set_pixel(px + k, y, L.col(cor))
	# a toalha pendurada na corda de cima, perto do poste da esquerda (listra azul, ponta caindo mais de um lado)
	var tx := POST_X[0] + 7
	for y in range(ROPE_Y[0] - 1, ROPE_Y[0] + 15):
		var w := 7 if y < ROPE_Y[0] + 11 else 4
		for k in range(0, w):
			var cor := "cream" if k < w - 2 else "g3"
			if y == ROPE_Y[0] - 1:
				cor = "white"
			if y == ROPE_Y[0] + 7 or y == ROPE_Y[0] + 8:
				cor = "b1" if k < w - 2 else "b0"
			if k == 0 or k == w - 1 or y == ROPE_Y[0] + 14 or (w == 7 and y == ROPE_Y[0] + 10 and k >= 4):
				cor = "ink"
			c.set_pixel(tx + k, y, L.col(cor))
	return c

# ================================================================== PARCEIRO (o sparring do Choque; corpo do make_sprites_fase7a2.gd)
## Capacete de treino azul da Raízes (cópia do make_sprites_fase7a2.gd, que não roda como biblioteca).
const HEAD_CAPACETE := [
	"....GGGGGG....",
	"..GGgggwwGGG..",
	".GGggggwwgGGG.",
	".GgggggggggGG.",
	"GggggggGGsll..",
	"GgggggGGsbbbl.",
	"GgwggGGssesl..",
	"GgwggGGssssl..",
	".GgggGGssssll.",
	".GGgGssssssss.",
	"..GGSsssssss..",
	"...GSssssmSs..",
	"...GGSsssss...",
	"....GSSSss....",
]
## Rostos novos do parceiro (só do Na Medida), escritos direto no mapa do capacete.
const PARC_FACES := {
	# ri: olho fechado (risco), sobrancelha sobe, boca aberta
	"laugh": {4: "GggggggGGbbl..", 5: "GgggggGGssssl.", 6: "GgwggGGsxxsl..", 10: "..GGSssssxxs..", 11: "...GSsssxxSs..", 12: "...GGSssxss..."},
	"laugh2": {4: "GggggggGGbbl..", 5: "GgggggGGssssl.", 6: "GgwggGGsxxsl..", 10: "..GGSsssssxs..", 11: "...GSssssxxs..", 12: "...GGSsssss..."},
	# tonto: os olhos trocam de lugar em diagonal (giram), sobrancelha torta, boca mole aberta
	"dizzy": {5: "GgggggGGsssbl.", 6: "GgwggGGsxssl..", 7: "GgwggGGsssxl..", 11: "...GSsssxxSs.."},
	"dizzy2": {5: "GgggggGGsbssl.", 6: "GgwggGGsssxl..", 7: "GgwggGGsxssl..", 11: "...GSssssxSs.."},
}

func transfer_faces(base: Array, faces: Dictionary, custom: Array) -> Dictionary:
	var out := {}
	var face_chars := ["s", "S", "l", "e", "b", "m", "x", "E", "u", "o"]
	for f in faces:
		var ov: Dictionary = faces[f]
		var nd := {}
		for k in ov:
			var pr: String = base[int(k)]
			var fr: String = ov[k]
			var cr: String = custom[int(k)]
			var nr := ""
			for i in cr.length():
				var ch := cr[i]
				if i < pr.length() and i < fr.length() and pr[i] != fr[i] and ch in face_chars:
					ch = fr[i]
				nr += ch
			nd[int(k)] = nr
		out[f] = nd
	return out

func parceiro_build() -> Dictionary:
	# Aluno da Raízes, um pouco mais alto e mais magro que o discípulo (braço e perna +5%), ombro estreito (= 7a2, "box").
	var o := {"lu": 12.6, "lf": 13.6, "lt": 18.3, "ls": 17.3, "shoulder": 1.0, "hip_w": 0.92,
		"arm_r": [2.8, 2.0, 2.2, 1.6], "leg_r": [3.9, 2.8, 2.5, 1.5],
		"hair": ["d1", "d2"], "brow": "ink", "skin": ["br1", "br2", "br3"],
		"head_side": HEAD_CAPACETE, "head_legend_extra": {"G": "b0", "g": "b1", "w": "b2"},
		"top": "tank", "shirt": ["g1", "g2", "g3"], "shorts": ["r0", "r1", "r2"], "band": "white", "shorts_t": 0.45,
		"shoes": ["d1", "d2", "g0", "white", "g1"], "glove": "plain", "glove_ramp": ["gr0", "gr1", "gr2"]}
	var fc := transfer_faces(P.HEAD_SIDE, P.FACES_SIDE, HEAD_CAPACETE)
	for k in PARC_FACES:
		fc[k] = PARC_FACES[k]
	o["faces_side"] = fc
	return P.build(o)

## quadros-chave -> quadros (cópia de make_sprites_fase7a2.expandir, para as reações do golpes.json)
func suave(u: float, modo: String) -> float:
	match modo:
		"in":
			return u * u
		"out":
			return 1.0 - (1.0 - u) * (1.0 - u)
		"inout":
			return u * u * (3.0 - 2.0 * u)
	return u

func u_parte(lin: float, modo: String, lag: float) -> float:
	var l := lin
	if lag > 0.0:
		if modo == "out":
			l = clampf(lin * (1.0 + lag), 0.0, 1.0)
		else:
			l = clampf((lin - lag) / (1.0 - lag), 0.0, 1.0)
	return suave(l, modo)

func expandir(g: Dictionary) -> Array:
	if not g.has("keys"):
		return g.frames
	var keys: Array = g.keys
	var frames := []
	for i in int(g.n):
		var k0: Dictionary = keys[0]
		for kk in keys:
			if float(kk.at) <= float(i):
				k0 = kk
		var k1: Dictionary = k0
		for kk in keys:
			if float(kk.at) > float(k0.at):
				k1 = kk
				break
		var lin := 0.0
		if k1 != k0:
			lin = (float(i) - float(k0.at)) / (float(k1.at) - float(k0.at))
		var lags: Dictionary = g.get("lag", {})
		var q := {}
		for key in k0:
			if key in ["at", "ease", "hold"]:
				continue
			var a: Variant = k0[key]
			var b: Variant = k1.get(key, a)
			var u := u_parte(lin, str(k1.get("ease", "inout")), float(lags.get(key, 0.0)))
			if a is Array and b is Array and (a as Array).size() == 2:
				q[key] = [lerpf(float(a[0]), float(b[0]), u), lerpf(float(a[1]), float(b[1]), u)]
			elif (a is float or a is int) and (b is float or b is int):
				q[key] = lerpf(float(a), float(b), u)
			else:
				q[key] = a
		frames.append(q)
	return frames

const EXTRAS := ["dx", "stars", "hands", "fingers", "view", "prop"]

func pose(q: Dictionary) -> Dictionary:
	var p := {}
	for k in q:
		if (k as String).begins_with("_") or k in EXTRAS:
			continue
		var v: Variant = q[k]
		p[k] = Vector2(float(v[0]), float(v[1])) if (v is Array and (v as Array).size() == 2) else v
	return p

## estrelinhas do tonto (depois do contorno, sem contorno): 2 posições que se alternam em volta do capacete
func estrelas(im: Image, hd: Vector2, fase: int) -> void:
	var pos := [V(-8, -9), V(7, -6)] if fase == 0 else [V(-2, -12), V(8, -11), V(-9, -3)]
	if fase == 0:
		pos.append(V(1, -13))
	for e in pos:
		var q := Vector2i(int(round(hd.x + e.x)), int(round(hd.y + e.y)))
		if im.get_pixel(q.x, q.y).a > 0.0:
			continue
		L.P(im, q.x, q.y, "y2")
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if im.get_pixel(q.x + d.x, q.y + d.y).a == 0.0:
				L.P(im, q.x + d.x, q.y + d.y, "y0")

func parceiro_frame(b: Dictionary, q: Dictionary, tag: String) -> Image:
	var origem := PIV_LOCAL + V(float(q.get("dx", 0.0)), 0.0)
	var im: Image = P.fight_frame(b, pose(q), tag, Vector2i(FW, FH), origem)
	if q.has("stars"):
		var h: Array = q.head
		estrelas(im, origem + V(float(h[0]), float(h[1])), int(q.stars))
	im.flip_x()
	return im

const PARC_NOTA := {
	"box_guard": "AMARELO (jab na guarda): 0 a luva bate na guarda fechada e ele recua 2 px, 1 guarda fechada, 2 volta à guarda. Nem pisca.",
	"box_open_body": "ABRE A GUARDA no CORPO (brecha com c < 0,5): 0 começa a subir, 1 luvas cobrindo a cabeça e cotovelos abertos (a barriga fica de fora). Segurar o quadro 1 enquanto a brecha estiver aberta; fechar = tocar ao contrário e voltar ao idle.",
	"box_open_head": "ABRE A GUARDA no ROSTO (c >= 0,5): 0 começa a descer, 1 luvas na barriga e queixo para a frente (cara de 'vem'). Segurar o quadro 1; fechar = ao contrário.",
	"box_block_tap": "VERMELHO e CAIU NA FINTA: BLOQUEIA e devolve um TAPINHA (cômico). 0 bloqueia (recua 2 px), 1 guarda fechada, 2 meio passo e arma, 3 CONTATO: a luva da frente encosta na testa do lutador (hit_frame; o lutador troca para fight_player_medida_puff), 4 ainda lá, 5 guarda. 0,5 s; depois idle.",
	"box_laugh": "RI (caiu na finta): guarda solta na barriga, tronco e cabeça para trás, olho fechado, boca aberta; balança 1 px (loop).",
	"box_knockdown": "KNOCKDOWN SENTADO (DIRETO, 1,5 s): começa no hit_frame do fight_player_heavy. 0 os joelhos cedem, 1 desce, 2 senta de bunda na lona (pernas para a frente; escorrega 4 px para trás), 3-6 tonto: olhos girando + estrelinhas (loop_from 3). Sem sangue. No fim: spar_partner_box_getup.",
	"box_getup": "LEVANTA RINDO (2 quadros): 0 apoia a luva no joelho da frente e sobe, rindo; 1 de pé, guarda solta, rindo. Depois: spar_partner_box_idle.",
	"box_hit_body": "RECEBE NO CORPO (verde com c < 0,5, junto do body_shot): a reação hit_body da luta com o corpo do parceiro (7 quadros; o ar sai, dobra, volta à guarda). Começa no hit_frame do fight_player_body_shot.",
	"box_hit_head": "RECEBE NO ROSTO (verde com c >= 0,5, junto do hook): a reação hit_head da luta com o corpo do parceiro (7 quadros; a cabeça vai de lado e para trás, volta). Começa no hit_frame do fight_player_hook.",
}

func gera_parceiro() -> Dictionary:
	var b := parceiro_build()
	var out := {}
	var lista := {}
	for nm in D.parceiro:
		lista[nm] = D.parceiro[nm]
	for nm in D.parceiro_de_golpes:
		lista[nm] = G.reactions[D.parceiro_de_golpes[nm]]
	for nm in lista:
		var g: Dictionary = lista[nm]
		var frames := []
		var qs := expandir(g)
		for i in qs.size():
			frames.append(parceiro_frame(b, qs[i], "spar_partner_%s[%d]" % [nm, i]))
		var id := "spar_partner_%s" % nm
		confere(id, frames)
		strip(frames).save_png(ASSETS + "minigame/%s.png" % id)
		out[id] = frames
		var extra := {"action": (nm as String).trim_prefix("box_"), "facing": "esquerda", "who": "parceiro", "loop": bool(g.get("loop", false)),
			"scale": K, "note": "Polimento 2e, Na Medida: " + PARC_NOTA[nm] + " Virado para a ESQUERDA; desenhar x2 com o pivô em "
			+ "minigame_layout.medida.partner_feet."}
		if g.has("loop_from"):
			extra["loop_from"] = int(g.loop_from)
		if g.has("hit_point"):
			extra["hit_frame"] = int(g.hit_frame)
			extra["hit_point"] = g.hit_point
		var h: Array = qs[0].get("head", [5, -71])
		extra["head_anchor"] = [-(float(h[0]) + float(qs[0].get("dx", 0.0))), float(h[1]) - 10.0]
		reg(id, "minigame/%s.png" % id, FW, FH, frames.size(), float(g.fps), [PIV.x, PIV.y], extra)
	# a guarda (idle) e a finta já existem; carregadas só para a prancha
	for nm in ["idle", "feint"]:
		out["spar_partner_box_" + nm] = frames_of(ASSETS + "minigame/spar_partner_box_%s.png" % nm, FW)
	return out

# ================================================================== OSMAR fora das cordas (roupa de treino da P2d, sem aparadores)
const OSMAR_HEAD_SIDE := [
	"....SSSSSS....",
	"..SSssllssSS..",
	".SSssllllsssS.",
	".SSsssslssssS.",
	"HHSsssssssll..",
	"HhHSssssbbbl..",
	"HhHEEssssesl..",
	"HHHEsEsssssl..",
	".HHEEssssssll.",
	".HHSsssssssss.",
	"..HSssssssss..",
	"...SSssssmSs..",
	"....SSsssss...",
	".....SSSss....",
]
const OSMAR_FACES := {
	"normal": {},
	"shout": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSsssxxxs..", 12: "....SSssxxx..."},
	"shout2": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSssssxxs..", 12: "....SSsssxx..."},
	"whoa": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSssssxxs..", 12: "....SSsssxx..."},
	# Polimento 2e: contando ("DOIS..."): boca meio aberta, sobrancelha normal
	"count": {11: "...SSssssxxs..", 12: "....SSsssss..."},
}

func osmar_build() -> Dictionary:
	return P.build({"head_side": OSMAR_HEAD_SIDE, "faces_side": OSMAR_FACES, "head_anchor_side": Vector2i(7, 7),
		"hair": ["g2", "g3"], "brow": "white", "mustache": "white", "skin": ["sk0", "sk1", "sk2"],
		"top": "tshirt", "shirt": ["st1", "st2", "st3"], "sleeve_t": 0.5, "trim": "white",
		"bottom": "pants", "shorts": ["g0", "g1", "g2"], "band": "d1", "belt": ["d1", "d2", "d2", "g3"],
		"shoes": ["br0", "br0", "br1", "br2", "ink"], "glove": "fist",
		"belly": 3.5, "shoulder": 0.96, "hip_w": 1.05, "head_legend_extra": {"o": "white"}})

## Mão contando (espaço local, virada à direita): palma 3x4 e 1 ou 2 dedos para cima (o vão entre os dois vira contorno).
func mao_contando(lib, h: Vector2, dedos: int) -> void:
	var x := int(round(h.x))
	var y := int(round(h.y))
	for yy in range(-1, 3):
		for xx in range(-1, 2):
			var cor := "sk1"
			if xx == -1 or yy == 2:
				cor = "sk0"
			elif yy == -1:
				cor = "sk2"
			lib.put(x + xx, y + yy, cor, 77)
	# polegar dobrado na frente da palma
	lib.put(x + 2, y, "sk1", 77)
	lib.put(x + 2, y + 1, "sk0", 77)
	# indicador (sempre) e médio (no 2)
	for yy in range(-4, -1):
		lib.put(x + 1, y + yy, "sk2" if yy == -4 else "sk1", 77)
	if dedos >= 2:
		for yy in range(-4, -1):
			lib.put(x - 1, y + yy, "sk1" if yy == -4 else "sk0", 77)

func osmar_frame(b: Dictionary, q: Dictionary, tag: String) -> Image:
	var origem := PIV_LOCAL + V(float(q.get("dx", 0.0)), 0.0)
	var p := pose(q)
	var hands: String = q.get("hands", "")
	var keep: String = b.glove
	if hands == "none" or hands == "count":
		b.glove = "none"
	elif hands == "fist":
		b.glove = "fist"
	if hands == "count":
		var dedos := int(q.get("fingers", 1))
		p["end"] = func(lib, O: Vector2, ctx: Dictionary) -> void: mao_contando(lib, ctx.hf, dedos)
	var im: Image = P.fight_frame(b, p, tag, Vector2i(FW, FH), origem)
	b.glove = keep
	im.flip_x()
	return im

const OSMAR_NOTA := {
	"medida_osmar_idle": "Fora das cordas, de BRAÇOS CRUZADOS, olhando a dupla; respira (loop). Estado de sempre.",
	"medida_osmar_count": "CONTANDO (knockdown do DIRETO): agachado do lado de fora, a mão da frente mostra 1 dedo (quadro 0, balão 'um...') e 2 dedos (quadro 1, 'dois...'). A tela troca o quadro junto com o balão (medida_count_osmar); no 'tá, tá, levanta.' pode segurar o 1 ou voltar ao idle.",
	"medida_osmar_isso": "ISSO! (opcional, no DIRETO): soco no ar e grito (sem os aparadores da P2d). 0-1-0, depois idle.",
}

func gera_osmar() -> Dictionary:
	var b := osmar_build()
	var out := {}
	for id in D.osmar:
		var g: Dictionary = D.osmar[id]
		var frames := []
		for i in (g.frames as Array).size():
			frames.append(osmar_frame(b, g.frames[i], "%s[%d]" % [id, i]))
		confere(id, frames)
		strip(frames).save_png(ASSETS + "minigame/%s.png" % id)
		out[id] = frames
		var h: Array = g.frames[0].head
		var extra := {"loop": bool(g.get("loop", false)), "facing": "esquerda", "who": "osmar", "scale": K,
			"head_anchor": [-float(h[0]), float(h[1]) - 10.0],
			"note": "Polimento 2e, Na Medida: " + OSMAR_NOTA[id] + " Desenhar x2 com o pivô em minigame_layout.medida.osmar_feet, "
			+ "ANTES do medida_ropes (as cordas passam na frente dele)."}
		if id == "medida_osmar_count":
			var hf: Array = g.frames[0].hf
			extra["hand_point"] = [-float(hf[0]), float(hf[1]) - 3.0]
		reg(id, "minigame/%s.png" % id, FW, FH, frames.size(), float(g.fps), [PIV.x, PIV.y], extra)
	return out

# ================================================================== sopro (fx) e ícone
func fx_puff() -> Array:
	## nuvenzinha que sai da boca para a frente (direita) e some: 3 quadros 12x10, pivô (1,6) = a boca
	var out := []
	var forma := [
		[[3, 6, 1.6]],
		[[5, 5, 2.2], [8, 6, 1.6]],
		[[7, 4, 2.0], [10, 5, 1.4], [5, 6, 1.2]],
	]
	for f in 3:
		var im: Image = L.blank(12, 10)
		for bolha in forma[f]:
			var cx: float = bolha[0]
			var cy: float = bolha[1]
			var r: float = bolha[2]
			for y in 10:
				for x in 12:
					var d := Vector2(x + 0.5 - cx, y + 0.5 - cy).length()
					if d <= r:
						var cor := "white" if (y + 0.5 < cy and f < 2) else "cream"
						if f == 2:
							cor = "g3"
						im.set_pixel(x, y, L.col(cor))
		# a base da nuvem um tom abaixo (volume sem contorno)
		for y in range(9, 0, -1):
			for x in 12:
				if im.get_pixel(x, y).a > 0.0 and (y == 9 or im.get_pixel(x, y + 1).a == 0.0):
					im.set_pixel(x, y, L.col("g3" if f < 2 else "g2"))
		out.append(im)
	return out

func icon_medida() -> Image:
	## luva de boxe vermelha DEITADA (socando para a direita, punho creme à esquerda) + barrinha com o verde e o ponteiro
	var img: Image = L.blank(16, 16)
	var rows := [
		"...RRRRRR...",
		"WWRRRRRRhhR.",
		"WWRRRRRRRhhR",
		"WWRtRRRRRRhR",
		"WWRRttRRRRRR",
		"WWRRRRRRRRR.",
		"...RRRRRR...",
	]
	var lg := {"R": "r1", "h": "r2", "t": "r0", "W": "cream"}
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] != ".":
				L.P(img, 2 + i, 1 + j, lg[r[i]])
	L.P(img, 11, 2, "r3")
	L.P(img, 3, 3, "white")
	var o: Image = L.outlined(img.get_region(Rect2i(0, 0, 16, 16)), "ink").get_region(Rect2i(1, 1, 16, 16))
	# traços de velocidade atrás do punho
	L.P(o, 0, 3, "y1")
	L.P(o, 0, 5, "y1")
	# a barrinha: vermelho | amarelo | VERDE | amarelo | vermelho, com contorno; o ponteiro branco no verde
	L.R(o, 1, 11, 14, 4, "ink")
	var cores := ["r1", "r1", "r1", "y0", "gr2", "gr2", "gr2", "gr2", "y0", "r1", "r1", "r1"]
	for i in cores.size():
		L.R(o, 2 + i, 12, 1, 2, cores[i])
	for y in range(11, 16):
		L.P(o, 8, y, "white")
	L.R(o, 7, 10, 3, 1, "white")
	return o

# ================================================================== lutador (folhas do make_golpes_jogador.gd e do projeto)
func carrega_lutador() -> Dictionary:
	var d := {}
	var p := OUTJ + "fight/fight_player_medida_puff_disc.png"
	if FileAccess.file_exists(p):
		d["medida_puff"] = frames_of(p, FW)
	else:
		report.append("AVISO: falta %s (rodar o make_golpes_jogador.gd antes)" % p)
	for g in ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]:
		var pg := OUTJ + "fight/fight_player_medida_puff%s_disc.png" % g
		if FileAccess.file_exists(pg):
			d["medida_puff" + g] = frames_of(pg, FW)
	for nm in ["idle", "jab", "hook", "body_shot", "heavy"]:
		d[nm] = frames_of(ASSETS + "fight/fight_player_%s_disc.png" % nm, FW)
	return d

# ================================================================== contrato da tela (1x, 640x360) -> minigame_layout.medida
func tela(feet: Vector2i) -> Array:
	return [feet.x * K, feet.y * K]

func topo(feet: Vector2i) -> Array:
	return [feet.x * K - PIV.x * K, feet.y * K - PIV.y * K]

func layout() -> Dictionary:
	return {
		"_nota": "Polimento 2e (Diretor de Arte): contrato da tela do NA MEDIDA (1x, 640x360). ESCALA x2: fundo 320x180 e folhas "
			+ "112x104 nativas desenhadas com escala 2 (nearest); pés/pontos abaixo já em pixels da tela. HUD e barra são do UI/UX "
			+ "(aqui só a faixa reservada). Gerador: tools/art/make_arte_polimento2e.gd + poses_p2e.py + manifest_p2e.py. "
			+ "Prancha: docs/arte/mockups/polimento2e_prancha.png.",
		"bg": "medida_bg", "ropes": "medida_ropes", "scale": K, "frame_size": [FW, FH], "pivot": [PIV.x, PIV.y],
		"draw_order": "medida_bg, Osmar, medida_ropes, parceiro, lutador, fx (sopro, números), HUD/barra.",
		"fighter_feet": tela(FEET_J), "partner_feet": tela(FEET_P), "osmar_feet": tela(FEET_O),
		"frame_topleft": {"fighter": topo(FEET_J), "partner": topo(FEET_P), "osmar": topo(FEET_O)},
		"frame_topleft_note": "canto do quadro na tela = pés - pivô x 2. Pés em números pares: a grade de 2 px das folhas casa com a do fundo.",
		"bar_band": [0, BAND_Y * K, 640, 360 - BAND_Y * K],
		"bar_band_note": "faixa escura e lisa (d1) de y 292 para baixo: a barra (~384x20) centrada ali, ex. [128, 304, 384, 20].",
		"text_wall": [180, 60, 280, 108],
		"text_wall_note": "parede lisa atrás das cabeças (tela): PREPARAR e a frase em placa leem limpo aqui.",
		"lamp": [int(LUZ.x) * K, 0, 2, 56],
		"fighter_idle": "fight_player_idle",
		"fighter_actions": {"green_body": "fight_player_body_shot", "green_head": "fight_player_hook", "yellow": "fight_player_jab",
			"direto": "fight_player_heavy", "red": "fight_player_jab (sem segurar o contato) e depois fight_player_medida_puff",
			"puff": "fight_player_medida_puff"},
		"fighter_note": "Ids sem o sufixo: o jogo acrescenta a luva (_glove_lN) e _disc / _disc_layered como no Choque. O medida_puff "
			+ "tem as 5 luvas e as camadas do discípulo. No hit_frame do golpe o parceiro troca de folha.",
		"partner_actions": {"idle": "spar_partner_box_idle", "open_body": "spar_partner_box_open_body",
			"open_head": "spar_partner_box_open_head", "feint": "spar_partner_box_feint", "hit_body": "spar_partner_box_hit_body",
			"hit_head": "spar_partner_box_hit_head", "guard": "spar_partner_box_guard", "block_tap": "spar_partner_box_block_tap",
			"laugh": "spar_partner_box_laugh", "knockdown": "spar_partner_box_knockdown", "getup": "spar_partner_box_getup"},
		"partner_note": "Sequência: idle -> open_body/open_head (segura o quadro 1 com a brecha aberta; a pose segue c < 0,5 corpo / "
			+ "c >= 0,5 rosto) -> verde: hit_body/hit_head; amarelo: guard; vermelho: block_tap (o lutador bufa no hit_frame 3); "
			+ "finta: feint na piscada, e se cair: block_tap e depois laugh; DIRETO: knockdown (loop 3-6) -> getup -> idle.",
		"osmar_actions": {"idle": "medida_osmar_idle", "count": "medida_osmar_count", "isso": "medida_osmar_isso"},
		"osmar_note": "O Osmar fica fora das cordas, atrás e à direita da dupla. Balão da contagem: sai do head_anchor da folha "
			+ "(x2, a partir de osmar_feet), para cima e para a esquerda. Quadro 0 = 'um...', 1 = 'dois...'.",
		"puff_fx": "medida_fx_puff: na boca do lutador (fight_player_medida_puff.mouth_point x2, a partir de fighter_feet).",
	}

# ================================================================== PRANCHA (para o dono): cenas x2 sobre o fundo + folhas
func desenha(im: Image, quadro: Image, feet: Vector2i) -> void:
	## quadro nativo x2 com o pivô nos pés (feet em pixels da tela)
	L.blit(im, scaled(quadro, K), feet.x - PIV.x * K, feet.y - PIV.y * K)

func cena(bg: Image, cords: Image, osm: Image, par: Image, lut: Image, extra := Callable()) -> Image:
	var im: Image = scaled(bg, K)
	if osm != null:
		desenha(im, osm, FEET_O * K)
	L.blit(im, scaled(cords, K), 0, 0)
	if par != null:
		desenha(im, par, FEET_P * K)
	if lut != null:
		desenha(im, lut, FEET_J * K)
	if extra.is_valid():
		extra.call(im)
	return im

## barra de mentira (só para a prancha; a de verdade é do UI/UX): vermelho, amarelo, verde com borda, ponteiro com luvinha
func barra(im: Image, c: float, w: float, p: float, pisca := false) -> void:
	var x0 := 128
	var y0 := 304
	var bw := 384
	L.R(im, x0 - 2, y0 - 2, bw + 4, 24, "ink")
	for x in bw:
		var u := (x + 0.5) / bw
		var cor := "r1"
		if absf(u - c) <= w * 0.5:
			cor = "gr2" if not pisca else ("white" if (x / 6) % 2 == 0 else "gr2")
		elif absf(u - c) <= w * 0.5 + 0.07:
			cor = "y0"
		L.R(im, x0 + x, y0, 1, 20, cor)
	var gx0 := x0 + int((c - w * 0.5) * bw)
	var gx1 := x0 + int((c + w * 0.5) * bw)
	L.R(im, gx0, y0, gx1 - gx0, 2, "gr3")
	L.R(im, gx0, y0 + 18, gx1 - gx0, 2, "gr0")
	var px := x0 + int(p * bw)
	L.R(im, px - 2, y0 - 4, 4, 28, "white")
	L.R(im, px - 5, y0 - 12, 10, 8, "ink")
	L.R(im, px - 4, y0 - 11, 8, 6, "r2")

func rotulo(im: Image, s: String) -> void:
	L.R(im, 0, 0, 640, 14, "ink")
	L.text(im, s, 4, 3, "y1", 1)

func balao(im: Image, s: String, ponta: Vector2i) -> void:
	var w: int = L.text_w(s, 2) + 12
	var x: int = ponta.x - w + 10
	var y := ponta.y - 30
	L.R(im, x, y, w, 22, "ink")
	L.R(im, x + 2, y + 2, w - 4, 18, "white")
	L.R(im, ponta.x - 2, y + 22, 4, 4, "ink")
	L.R(im, ponta.x - 1, y + 21, 2, 4, "white")
	L.text(im, s, x + 6, y + 5, "ink", 2)

func osmar_balao_ponto(osm_id: String) -> Vector2i:
	var ha: Array = entradas[osm_id].head_anchor
	return Vector2i(FEET_O.x * K + int(ha[0]) * K, FEET_O.y * K + int(ha[1]) * K)

func prancha(bg: Image, cords: Image, parc: Dictionary, osm: Dictionary, lut: Dictionary, puff: Array, icon: Image) -> void:
	var cenas := []
	# 1) PREPARAR: aula parada
	var c1 := cena(bg, cords, osm.medida_osmar_idle[0], parc.spar_partner_box_open_head[1], lut.idle[0],
		func(im: Image) -> void: barra(im, 0.60, 0.30, 0.0))
	rotulo(c1, "1. GUARDA / ABRE A GUARDA NO ROSTO (OSMAR DE BRACOS CRUZADOS, FORA DAS CORDAS)")
	cenas.append(c1)
	# 2) verde no rosto: hook + hit_head
	var hk: int = 4
	var c2 := cena(bg, cords, osm.medida_osmar_idle[1], parc.spar_partner_box_hit_head[1], lut.hook[hk],
		func(im: Image) -> void: barra(im, 0.66, 0.18, 0.67))
	rotulo(c2, "2. VERDE (ROSTO): HOOK X RECEBE NO ROSTO")
	cenas.append(c2)
	# 3) verde no corpo: body_shot + hit_body (com abre no corpo antes, na miniatura)
	var c3 := cena(bg, cords, osm.medida_osmar_idle[0], parc.spar_partner_box_hit_body[2], lut.body_shot[4],
		func(im: Image) -> void: barra(im, 0.30, 0.18, 0.31))
	rotulo(c3, "3. VERDE (CORPO): BODY SHOT X RECEBE NO CORPO")
	cenas.append(c3)
	# 4) vermelho: tapinha + bufando (+ sopro)
	var pf: Array = lut.get("medida_puff", lut.idle)
	var c4 := cena(bg, cords, osm.medida_osmar_idle[2], parc.spar_partner_box_block_tap[3], pf[0],
		func(im: Image) -> void:
			barra(im, 0.70, 0.16, 0.12)
			var mp: Vector2i = FEET_J * K + Vector2i(MOUTH[0][0] * K, MOUTH[0][1] * K)
			L.blit(im, scaled(puff[1], K), mp.x - 1 * K, mp.y - 6 * K))
	rotulo(c4, "4. VERMELHO: BLOQUEIA E DEVOLVE O TAPINHA X LUTADOR BUFANDO")
	cenas.append(c4)
	# 5) DIRETO: knockdown sentado + Osmar contando
	var c5 := cena(bg, cords, osm.medida_osmar_count[0], parc.spar_partner_box_knockdown[3], lut.heavy[4],
		func(im: Image) -> void:
			barra(im, 0.45, 0.18, 0.1)
			balao(im, "UM...", osmar_balao_ponto("medida_osmar_count")))
	rotulo(c5, "5. DIRETO: KNOCKDOWN SENTADO (TONTO) X OSMAR CONTANDO (1 DEDO)")
	cenas.append(c5)
	# 6) levanta rindo / caiu na finta: ri
	var c6 := cena(bg, cords, osm.medida_osmar_count[1], parc.spar_partner_box_knockdown[4], lut.idle[1],
		func(im: Image) -> void:
			barra(im, 0.45, 0.18, 0.5)
			balao(im, "DOIS...", osmar_balao_ponto("medida_osmar_count")))
	rotulo(c6, "6. CONTAGEM: 2 DEDOS (O PARCEIRO AINDA TONTO, ESTRELINHAS)")
	cenas.append(c6)
	var c7 := cena(bg, cords, osm.medida_osmar_idle[0], parc.spar_partner_box_getup[0], lut.idle[0],
		func(im: Image) -> void: barra(im, 0.45, 0.18, 0.0))
	rotulo(c7, "7. LEVANTA RINDO (QUADRO 0)")
	cenas.append(c7)
	var c8 := cena(bg, cords, osm.medida_osmar_isso[1], parc.spar_partner_box_laugh[0], pf[1],
		func(im: Image) -> void: barra(im, 0.25, 0.16, 0.25, true))
	rotulo(c8, "8. CAIU NA FINTA: O PARCEIRO RI (OSMAR: ISSO!, OPCIONAL)")
	cenas.append(c8)
	# folhas: cada animação x2, quadros lado a lado sobre um recorte da lona/parede
	var linhas := [
		["spar_partner_box_open_body", parc.spar_partner_box_open_body], ["spar_partner_box_open_head", parc.spar_partner_box_open_head],
		["spar_partner_box_guard", parc.spar_partner_box_guard], ["spar_partner_box_hit_body", parc.spar_partner_box_hit_body],
		["spar_partner_box_hit_head", parc.spar_partner_box_hit_head], ["spar_partner_box_block_tap", parc.spar_partner_box_block_tap],
		["spar_partner_box_laugh", parc.spar_partner_box_laugh], ["spar_partner_box_knockdown", parc.spar_partner_box_knockdown],
		["spar_partner_box_getup", parc.spar_partner_box_getup],
		["medida_osmar_idle", osm.medida_osmar_idle], ["medida_osmar_count", osm.medida_osmar_count], ["medida_osmar_isso", osm.medida_osmar_isso],
	]
	for g in ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]:
		if lut.has("medida_puff" + g):
			linhas.append(["fight_player_medida_puff%s_disc" % g, lut["medida_puff" + g]])
	var cel_w := 120 * K / 2 * 2      # 240 px por quadro (x2), recorte 120x104 nativo
	var cel_h := FH * K
	var cols := 5
	var alt_folhas := 0
	for l in linhas:
		alt_folhas += 16 + cel_h * int(ceil(float((l[1] as Array).size()) / cols))
	var W := 1280
	var H := 4 * 360 + 24 + alt_folhas + 120
	var out: Image = L.blank(W, H)
	out.fill(L.col("ink"))
	L.text(out, "POLIMENTO 2E - NA MEDIDA (BOXE): ARTE PLACEHOLDER GERADA POR CODIGO, TUDO X2 (FUNDO 320X180, FOLHAS 112X104)", 6, 6, "white", 1)
	for i in cenas.size():
		L.blit(out, cenas[i], (i % 2) * 640, 24 + (i / 2) * 360)
	var y := 24 + 4 * 360 + 8
	var fundo_cel: Image = scaled(bg.get_region(Rect2i(FEET_P.x - 60, FEET_P.y - 98, 120, 104)), K)
	for l in linhas:
		var nome: String = l[0]
		var fr: Array = l[1]
		L.text(out, "%s  (%d QUADROS)" % [nome.to_upper(), fr.size()], 6, y + 4, "y1", 1)
		y += 16
		for i in fr.size():
			var cx := (i % cols) * (cel_w + 4)
			var cy := y + (i / cols) * cel_h
			L.blit(out, fundo_cel, cx, cy)
			L.blit(out, scaled(fr[i], K), cx + 60 * K - PIV.x * K, cy)
			L.text(out, str(i), cx + 4, cy + 4, "white", 1)
		y += cel_h * int(ceil(float(fr.size()) / cols))
	# ícone e sopro
	L.text(out, "ICON_MEDIDA_16 (1X, 4X)   MEDIDA_FX_PUFF (X4)", 6, y + 6, "y1", 1)
	L.blit(out, icon, 8, y + 24)
	L.blit(out, scaled(icon, 4), 32, y + 24)
	for i in puff.size():
		var pc := scaled(puff[i], 4)
		L.R(out, 120 + i * 56, y + 24, 52, 44, "d1")
		L.blit(out, pc, 122 + i * 56, y + 26)
	out = out.get_region(Rect2i(0, 0, W, y + 96))
	out.save_png(MOCK + "polimento2e_prancha.png")
	# a cena principal sozinha em 640x360 (o que o UI/UX vai montar)
	cenas[0].save_png(MOCK + "polimento2e_cena.png")
