extends SceneTree
## Polimento 2d (Diretor de Arte, skill padrao-personagem para a gente): APARADOR (Muay Thai). PLACEHOLDER gerado por código.
## Rodar headless de uma pasta com project.godot vazio e APPDATA temporário (nunca no projeto):
##   python tools/art/poses_p2d.py
##   FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=<repo>/tools/art/golpes_p2d.json godot --headless --path <tmp> \
##       --script <repo>/tools/art/make_golpes_jogador.gd -- <tmp>/out_j
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_polimento2d.gd -- <tmp>/out_j <tmp>/out
##   python tools/art/manifest_p2d.py <tmp>/out_j <tmp>/out      (copia as folhas do lutador e registra tudo no manifest)
## PLANO FECHADO x3: lutador, Osmar e aparadores são folhas NATIVAS (rig de sempre) que a tela desenha com escala 3 (nearest).
## O fundo já sai pronto em 640x360 (recorte do spar_bg x3). Tudo alinhado na grade de 3 px (pivôs em múltiplos de 3).
## Grava no projeto (pasta do próprio script/../..):
##   assets/sprites/minigame/pads_bg.png                          canto de treino pintado (nativo 214x120) e ampliado x3, 640x360
##   assets/sprites/minigame/pads_osmar_<acao>[_gold].png         o seu Osmar com os aparadores (112x104, pivô 56,98, virado à esq.)
##   assets/sprites/minigame/pads_pad[_big][_gold].png            o aparador sozinho (normal / ouro com brilho de 2 quadros)
##   assets/sprites/ui/icon_aparador_16.png
##   docs/arte/mockups/polimento2d_*.png                           mockups e folhas de contato
## Grava em <out>: p2d_sprites.json (entradas do manifest) e p2d_layout.json (minigame_layout.pads). O lutador é do
## make_golpes_jogador.gd (lido de <out_j> só para os mockups e as folhas de contato).

var ROOT := ""
var ASSETS := ""
var MOCK := ""
var L
var P
var D: Dictionary
var OUTJ := ""
var OUT := ""
var report: Array = []
var entradas := {}
var bg_nat: Image                               # o fundo em 1x (recorte já tratado), para as folhas de contato

# ------------------------------------------------------------------ contrato da tela (1x). Vai para o manifest (minigame_layout.pads).
const K := 3                                   # escala do plano fechado
const FW := 112
const FH := 104
const PIV := Vector2i(56, 98)                  # pivô das folhas (lutador e Osmar já espelhado)
const OS_PIV_LOCAL := Vector2(55, 98)          # pivô do Osmar antes de espelhar (55 -> 56)
const FIGHTER := Vector2i(237, 342)            # pés do lutador na tela (múltiplos de 3: grade alinhada com o fundo)
const HUD_H := 40
const BG_CROP := Rect2i(214, 204, 214, 120)    # recorte do spar_bg (x3 = 642x360, corta 2 px à direita)
const RAIO := {"high": 20, "mid": 20, "chest": 26, "low": 20}   # do data/minigames.json (pads.targets[].radius_px)
const ORDEM := ["high", "mid", "chest", "low"]
const GOLPE := {"high": "pads_jab", "mid": "pads_elbow", "chest": "pads_knee", "low": "pads_low"}
const NOME := {"high": "SOCO!", "mid": "COTOVELO!", "chest": "JOELHADA!", "low": "CANELA!"}

var GAP := 56
var ALVO := {}                                 # id -> Vector2 (nativo, espaço do lutador)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func tela(p: Vector2) -> Vector2i:
	## ponto nativo (espaço do lutador) -> centro do pixel na tela
	return Vector2i(FIGHTER.x + int(round(p.x)) * K + 1, FIGHTER.y + int(round(p.y)) * K + 1)

func osmar_tela() -> Vector2i:
	return Vector2i(FIGHTER.x + GAP * K, FIGHTER.y)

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
	D = JSON.parse_string(FileAccess.get_file_as_string(base + "/golpes_p2d.json"))
	GAP = int(D.geometria.gap)
	for k in D.geometria.targets:
		var t: Array = D.geometria.targets[k]
		ALVO[k] = V(float(t[0]), float(t[1]))
	confere_alvos()
	var bg := pads_bg()
	bg.save_png(ASSETS + "minigame/pads_bg.png")
	reg("pads_bg", "minigame/pads_bg.png", 640, 360, 1, 0.0, [0, 0], {"pos": [0, 0], "layer": "fundo", "z": -100, "note":
		"Polimento 2d: cenário do APARADOR, PINTADO (arte nativa 214x120 mostrada x3, já em 640x360): o canto de treino do Choque "
		+ "('depois do expediente') em plano fechado: parede de reboco gasta com o barrado verde, cimento e o tatame de EVA, saco velho "
		+ "pendurado à esquerda, corda e toalha num prego à direita, luz do poste no meio. O mesmo em todos os locais (D3). Miolo liso "
		+ "e de pouco contraste atrás dos alvos (x 290..420, y 90..320) para o aparador creme e o de ouro saltarem; bordas mais "
		+ "escuras; sem dither. Pixels de 3x3 alinhados com as folhas x3 (pivôs em múltiplos de 3). Sombra da dupla já pintada. "
		+ "y 0..39 = parede (HUD por cima, com painel)."})
	var os := gera_osmar()
	var pads := gera_pads()
	var icon := icon_aparador()
	icon.save_png(ASSETS + "ui/icon_aparador_16.png")
	reg("icon_aparador_16", "ui/icon_aparador_16.png", 16, 16, 1, 0.0, [0, 0], {"note":
		"Polimento 2d: APARADOR (aparador de Muay Thai, couro preto e face creme, com o traço do impacto): balão do convite (à esquerda do IR), "
		+ "tela de prêmio, título. Mesmo molde do icon_demo_16 / icon_spar_16."})
	var lut := carrega_lutador()
	mockups(bg, os, lut, icon)
	prancha_golpes(bg, os, lut)
	prancha_osmar(bg, os)
	prancha_luvas(bg, os)
	prancha_alvos(bg, os)
	if args.size() > 2:
		antes_depois(load_img(args[2]), bg, os, lut, icon)   # o pads_bg anterior, para a comparação
	var f := FileAccess.open(OUT + "p2d_sprites.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entradas, "\t"))
	f.close()
	var f2 := FileAccess.open(OUT + "p2d_layout.json", FileAccess.WRITE)
	f2.store_string(JSON.stringify(layout(), "\t"))
	f2.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("p2d: %d entradas" % entradas.size())
	quit()

func reg(id: String, rel: String, fw: int, fh: int, frames: int, fps: float, piv: Array, extra := {}) -> void:
	var e := {"file": "res://assets/sprites/" + rel, "frame_size": [fw, fh], "frames": frames, "fps": fps, "pivot": piv}
	e.merge(extra, true)
	entradas[id] = e

## Regra do design: centros a >= 64 px na tela; nenhum círculo a menos de 16 px de outro, do HUD ou da borda.
func confere_alvos() -> void:
	for i in ORDEM.size():
		var a: String = ORDEM[i]
		var pa := tela(ALVO[a])
		if pa.y - RAIO[a] < HUD_H + 16 or pa.x - RAIO[a] < 16 or pa.x + RAIO[a] > 624 or pa.y + RAIO[a] > 344:
			report.append("AVISO alvo %s: círculo perto do HUD ou da borda (%s)" % [a, str(pa)])
		for j in range(i + 1, ORDEM.size()):
			var b: String = ORDEM[j]
			var pb := tela(ALVO[b])
			var d := Vector2(pa - pb).length()
			if d < 64.0 or d - RAIO[a] - RAIO[b] < 16.0:
				report.append("AVISO alvos %s-%s: %.1f px (folga %.1f)" % [a, b, d, d - RAIO[a] - RAIO[b]])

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

# ================================================================== CENÁRIO: o canto de treino do Choque, PINTADO em plano fechado
## Arte nativa 214x120 mostrada x3 (corta 2 px à direita). Mesma noite do spar_bg: fundos da academia depois do expediente,
## um poste acende o canto de cima. Pintura em faixas chapadas (sem dither: em x3 o dither vira xadrez).
## Regra do dono: miolo CALMO e de pouco contraste atrás dos alvos (tela x 290..420, y 90..320 = nativo x 97..140, y 30..107),
## em tons médios-escuros (g0/g1, gr0/gr1) para o aparador creme e o de ouro saltarem; bordas um passo mais escuras.
const BW := 214
const BH := 120
const LUZ_C := Vector2(112, 34)     # centro da poça de luz do poste (nativo)
const PAREDE_Y := 80                # pé da parede (rodapé)
const BARRA_Y := 54                 # topo do barrado verde
const TATAME_Y := 96                # borda de trás do tatame

## 2 = miolo iluminado, 1 = meia-luz, 0 = borda escura. Faixas com a borda levemente irregular (nada de compasso).
func nivel(x: int, y: int) -> int:
	var nx := (x + 0.5 - LUZ_C.x) / 84.0
	var ny := (y + 0.5 - LUZ_C.y) / 96.0
	var d := sqrt(nx * nx + ny * ny) + 0.035 * sin(float(x) * 0.31 + float(y) * 0.17)
	if d < 1.0:
		return 2
	if d < 1.32:
		return 1
	return 0

func pinta(c: Image, x: int, y: int, rampa: Array) -> void:
	if x >= 0 and y >= 0 and x < BW and y < BH:
		c.set_pixel(x, y, L.col(rampa[nivel(x, y)]))

func retangulo(c: Image, x0: int, y0: int, w: int, h: int, rampa: Array) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			pinta(c, x, y, rampa)

func pads_bg() -> Image:
	var c: Image = L.blank(BW, BH)
	# --- parede de reboco (noite): d2 na borda, g0 na meia-luz, g1 no miolo. Lisa no miolo.
	retangulo(c, 0, 0, BW, BARRA_Y, ["d1", "d2", "g0"])
	# reboco gasto: manchas um tom acima/abaixo, só fora do miolo dos alvos (x 90..150)
	for m in [[8, 6, 14, 5, -1], [44, 22, 10, 4, 1], [30, 40, 8, 3, -1], [160, 8, 12, 4, 1], [176, 36, 16, 5, -1], [196, 18, 9, 3, 1]]:
		for y in range(m[1], m[1] + m[3]):
			for x in range(m[0], m[0] + m[2]):
				if (x == m[0] or x == m[0] + m[2] - 1) and (y == m[1] or y == m[1] + m[3] - 1):
					continue
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), m[4]))
	# tijolo aparecendo onde o reboco caiu (dois cantos)
	for t in [[52, 10], [58, 13], [50, 13], [168, 28], [174, 25], [162, 25]]:
		for x in range(t[0], t[0] + 5):
			pinta(c, x, t[1], ["br0", "br1", "br1"])
			pinta(c, x, t[1] + 1, ["r0", "br0", "br0"])
	# --- barrado verde da academia (a cor de dentro vista de fora) com friso claro em cima
	retangulo(c, 0, BARRA_Y, BW, PAREDE_Y - BARRA_Y, ["gr0", "gr0", "gr1"])
	retangulo(c, 0, BARRA_Y, BW, 1, ["gr1", "gr1", "gr2"])
	retangulo(c, 0, BARRA_Y + 1, BW, 1, ["d1", "gr0", "gr0"])
	# rodapé
	retangulo(c, 0, PAREDE_Y, BW, 1, ["ink", "d1", "d1"])
	# --- chão de cimento e o tatame de EVA velho
	retangulo(c, 0, PAREDE_Y + 1, BW, TATAME_Y - PAREDE_Y - 1, ["d1", "d2", "g0"])
	for x in [0, 46, 172]:                         # juntas do cimento (longe do miolo)
		for y in range(PAREDE_Y + 2, TATAME_Y):
			pinta(c, x + (y - PAREDE_Y) / 5, y, ["ink", "d1", "d2"])
	for y in range(TATAME_Y, BH):
		var fileira := 0 if y < TATAME_Y + 11 else 1
		for x in BW:
			var bloco := int(floor((x + fileira * 17 + 6) / 34.0))
			var azul := (bloco + fileira) % 2 == 0
			pinta(c, x, y, ["b0", "b0", "b1"] if azul else ["gr0", "gr0", "gr1"])
	retangulo(c, 0, TATAME_Y, BW, 1, ["b1", "b1", "b2"])
	retangulo(c, 0, TATAME_Y + 11, BW, 1, ["d1", "d1", "d2"])
	for y in range(TATAME_Y + 1, BH):              # emendas dos blocos
		for x in BW:
			var fileira := 0 if y < TATAME_Y + 11 else 1
			if (x + fileira * 17 + 6) % 34 == 0:
				pinta(c, x, y, ["d1", "d1", "d2"])
	# gasto no meio do tatame (onde se pisa): um tom abaixo, mancha chapada
	for y in range(TATAME_Y + 13, BH - 1):
		for x in range(92, 128):
			var nx := (x - 110.0) / 18.0
			var ny := (y - 113.0) / 5.0
			if nx * nx + ny * ny < 1.0:
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))
	# --- saco velho pendurado à esquerda (atrás do lutador, fora dos alvos): suporte, corrente, couro remendado
	saco(c, 22)
	# --- corda enrolada num prego e toalha à direita
	corda(c, 190, 30)
	# --- sombra da dupla no tatame (chapada, sem dither)
	var fx := float(FIGHTER.x) / K
	var ox := fx + GAP
	var fy := float(FIGHTER.y) / K
	for y in range(int(fy) - 3, int(fy) + 3):
		for x in range(int(fx) - 20, int(ox) + 20):
			var nx := (x + 0.5 - (fx + ox) * 0.5) / ((ox - fx) * 0.5 + 18.0)
			var ny := (y + 0.5 - fy) / 2.6
			if nx * nx + ny * ny <= 1.0 and x >= 0 and x < BW and y < BH:
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))
	bg_nat = c
	var big := scaled(c, K)
	return big.get_region(Rect2i(0, 0, 640, 360))

func saco(c: Image, x0: int) -> void:
	# suporte de cantoneira na parede + corrente
	retangulo(c, x0 - 6, 6, 14, 2, ["d1", "st0", "st1"])
	retangulo(c, x0 - 5, 8, 2, 4, ["d1", "st0", "st1"])
	for y in range(8, 16):
		pinta(c, x0 + (1 if y % 2 == 0 else 0), y, ["st0", "st1", "st2"])
	# corpo do saco: couro marrom com luz do lado do poste (direita), fita prata no meio
	for y in range(16, 60):
		var w := 9 if (y > 17 and y < 58) else 7
		for k in range(-w, w + 1):
			var x := x0 + k
			var cor := "br1"
			if k <= -w + 2:
				cor = "br0"
			elif k >= w - 3:
				cor = "br2"
			if y > 34 and y < 39:
				cor = "g1" if k < w - 3 else "g2"
			if y == 16 or y == 59 or k == -w or k == w:
				cor = "ink"
			c.set_pixel(x, y, L.col(cor))
	for y in [24, 50]:                                 # costuras
		for k in range(-7, 8):
			if k % 2 == 0:
				c.set_pixel(x0 + k, y, L.col("br0"))
	# a sombra do saco na parede (um tom abaixo, deslocada para a esquerda: luz à direita)
	for y in range(18, 62):
		for k in range(-12, -9):
			var x := x0 + k
			if x >= 0 and c.get_pixel(x, y) != L.col("ink"):
				c.set_pixel(x, y, L.shade(c.get_pixel(x, y), -1))

func corda(c: Image, x0: int, y0: int) -> void:
	c.set_pixel(x0, y0 - 2, L.col("st2"))                # prego
	c.set_pixel(x0, y0 - 1, L.col("st1"))
	# rolo da corda: anel oval creme com miolo escuro
	for y in range(-7, 8):
		for x in range(-6, 7):
			var d := (x * x) / 36.0 + (y * y) / 49.0
			var px := x0 + x
			var py := y0 + 6 + y
			if d <= 1.0 and d >= 0.38:
				c.set_pixel(px, py, L.col("cream" if (x + y) % 3 != 0 else "br3"))
			elif d > 1.0 and d <= 1.35:
				c.set_pixel(px, py, L.col("ink"))
	# pontas caindo e a toalha dobrada no mesmo prego
	for y in range(13, 26):
		c.set_pixel(x0 - 2 + int(y % 3 == 0), y0 + y, L.col("cream"))
		c.set_pixel(x0 - 3 + int(y % 3 == 0), y0 + y, L.col("ink"))
	for y in range(2, 20):
		for x in range(5, 11):
			var cor := "b2" if x < 9 else "b1"
			if y == 15 or y == 16:
				cor = "white"
			if x == 5 or x == 10 or y == 19:
				cor = "ink"
			c.set_pixel(x0 + x, y0 + y, L.col(cor))

func antes_depois(antes_bg: Image, novo_bg: Image, os: Dictionary, lut: Dictionary, icon: Image) -> void:
	var cenas := []
	for b in [antes_bg, novo_bg]:
		var a := cena(b, os["pads_osmar_hit_high"][0], lut["pads_jab"][hit_frame("pads_jab")])
		anel(a, tela(ALVO.high), RAIO.high, 0.55)
		var g := cena(b, os["pads_osmar_up_chest_gold"][2], lut["mt_idle"][0])
		cenas.append([a, g])
	var out: Image = L.blank(1280 + 4, 720 + 4 + 24)
	out.fill(L.col("ink"))
	L.text(out, "ANTES (CHOQUE RECORTADO X3)", 4, 4, "g3", 2)
	L.text(out, "DEPOIS (PINTADO, NATIVO 214X120 X3)", 646, 4, "y1", 2)
	for col in 2:
		for lin in 2:
			L.blit(out, cenas[col][lin], 2 + col * 642, 24 + lin * 362)
	out.save_png(MOCK + "polimento2d_fundo.png")

# ================================================================== OSMAR (gente: skill padrao-personagem)
## Cabeça de perfil do Osmar (14x14, âncora 7,7, virada à direita como o HEAD_SIDE): careca com brilho, cabelo grisalho
## só dos lados e atrás (H/h), sobrancelha e bigode brancos (o bigode o rig põe na linha 10). Mesmo rosto do coach_idle 3/4.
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
	"focus": {5: "HhHSssssbbbs..", 6: "HhHEEsssbesl.."},                                   # concentrado: a sobrancelha desce
	"effort": {5: "HhHSssssbbbs..", 6: "HhHEEsssbxsl..", 11: "...SSssxxxSs.."},            # segura o impacto: aperta o olho
	"shout": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSsssxxxs..", 12: "....SSssxxx..."},   # ISSO! boca bem aberta
	"shout2": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSssssxxs..", 12: "....SSsssxx..."},
	"tsk": {5: "HhHSsssssbbl..", 6: "HhHEEssssxsl..", 11: "...SSssssxxs.."},              # "tsc, tsc": olho meio fechado, boca de lado
	"whoa": {4: "HHSssssbbbll..", 5: "HhHSssssssll..", 11: "...SSssssxxs..", 12: "....SSsssxx..."},
	"laugh": {6: "HhHEEsssxxsl..", 11: "...SSsssxxxs..", 12: "....SSssxxx..."},             # rindo: olho fechado
	"laugh2": {6: "HhHEEsssxxsl..", 11: "...SSssssxxs..", 12: "....SSsssxs..."},
}

func osmar_build() -> Dictionary:
	return P.build({"head_side": OSMAR_HEAD_SIDE, "faces_side": OSMAR_FACES, "head_anchor_side": Vector2i(7, 7),
		"hair": ["g2", "g3"], "brow": "white", "mustache": "white", "skin": ["sk0", "sk1", "sk2"],
		"top": "tshirt", "shirt": ["st1", "st2", "st3"], "sleeve_t": 0.5, "trim": "white",
		"bottom": "pants", "shorts": ["g0", "g1", "g2"], "band": "d1", "belt": ["d1", "d2", "d2", "g3"],
		"shoes": ["br0", "br0", "br1", "br2", "ink"], "glove": "fist",
		"belly": 3.5, "shoulder": 0.96, "hip_w": 1.05, "head_legend_extra": {"o": "white"}})

# ------------------------------------------------------------------ o aparador (dados de arte, espaço local: face para a direita)
## Aparador de Muay Thai visto meio de lado (cola o lado K/B e a face F/f/G): a face bate a 3 px do centro (âncora).
## s = tiras (correias do antebraço), w = etiqueta da escola. Couro PRETO com a face CREME: contrasta com as 5 luvas
## (vermelha, lona, couro, preta, azul), com a pele e com o ouro; vermelho no aparador sumia com a luva velha.
const PAD_V := [
	"..KBFF..",
	".KBFfffF",
	"KsBFffFF",
	"KsBFfwFF",
	"KBBFfwFF",
	"KBBFFwFF",
	"KBBFFFFF",
	"KBBFFFFF",
	"KBBFFFFF",
	"KsBFFFFG",
	"KsBFFFGG",
	"KBBFFGGG",
	"KBBFGGGG",
	".KBGGGG.",
	"..KGG...",
]
const PAD_V_ANCHOR := Vector2i(4, 7)
## Os dois aparadores juntos na frente da barriga (o "aparador grande" do peito): duas almofadas deitadas, uma em cima
## da outra, com a emenda (G) no meio. A face fica a 3 px da âncora, como no PAD_V.
const PAD_BIG := [
	"...KBBFFF..",
	"..KBBFFfffF",
	".KsBFFffffF",
	"KKsBFfwwfFF",
	"KBBBFffffFF",
	"KBBBFFFFFFF",
	"KsBBFFFFFFG",
	"KsBBFFFFFGG",
	"KBBBGGGGGGG",
	"KBBBFFffFFF",
	"KsBBFffffFF",
	"KsBBFfwwfFF",
	"KBBBFFffFFF",
	"KBBBFFFFFFG",
	"KsBBFFFFFGG",
	".KsBFFFGGGG",
	"..KBGGGGGG.",
	"...KGGG....",
]
const PAD_BIG_ANCHOR := Vector2i(7, 9)
const PAD_COR := {"K": "ink", "B": "d2", "F": "cream", "f": "white", "G": "g3", "s": "r1", "w": "r2"}
const PAD_OURO := {"K": "br1", "B": "br2", "F": "y1", "f": "y2", "G": "y0", "s": "br0", "w": "br2"}

func pad_legend(gold: bool, far: bool) -> Dictionary:
	var lg: Dictionary = (PAD_OURO if gold else PAD_COR).duplicate()
	if far:
		for k in lg:
			lg[k] = L.shade(L.col(lg[k]), -1)
	return lg

func draw_pad(lib, kind: String, c: Vector2, gold: bool, far: bool, id: int) -> void:
	if kind == "double":
		lib.pmap(id, PAD_BIG, pad_legend(gold, far), c, PAD_BIG_ANCHOR)
	elif kind == "v":
		lib.pmap(id, PAD_V, pad_legend(gold, far), c, PAD_V_ANCHOR)

## Brilho do ouro (2 quadros), depois do contorno (sem contorno): risco claro na face + estrelinhas em volta.
func brilho(im: Image, c: Vector2i, kind: String, fase: int) -> void:
	var s := 1.3 if kind == "double" else 1.0
	var risco := [Vector2i(0, -4), Vector2i(1, -5), Vector2i(2, -6)] if fase == 0 else [Vector2i(0, 2), Vector2i(1, 1), Vector2i(2, 0)]
	for p in risco:
		L.P(im, c.x + p.x, c.y + p.y, "white")
	var est := [Vector2(6, -9), Vector2(-5, 4)] if fase == 0 else [Vector2(-4, -9), Vector2(6, 7)]
	for e in est:
		var q := Vector2i(c.x + int(round(e.x * s)), c.y + int(round(e.y * s)))
		L.P(im, q.x, q.y, "white")
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if im.get_pixel(q.x + d.x, q.y + d.y).a == 0.0:
				L.P(im, q.x + d.x, q.y + d.y, "y2")

func pose_osmar(q: Dictionary) -> Dictionary:
	var p := {}
	for k in q:
		if (k as String).begins_with("_") or (k as String).begins_with("pad_") or k in ["active", "dx"]:
			continue
		var v: Variant = q[k]
		p[k] = Vector2(float(v[0]), float(v[1])) if (v is Array and (v as Array).size() == 2) else v
	return p

func osmar_frame(b: Dictionary, q: Dictionary, tag: String, gold: bool, fase: int) -> Image:
	var p := pose_osmar(q)
	var dx := float(q.get("dx", 0.0))
	var origem := OS_PIV_LOCAL + V(dx, 0)
	var act: String = q.get("active", "")
	var nk: String = q.get("pad_near_kind", "v")
	var fk: String = q.get("pad_far_kind", "v")
	var pn := V(float(q.pad_near[0]), float(q.pad_near[1]))
	var pf := V(float(q.pad_far[0]), float(q.pad_far[1]))
	var g_near := gold and act in ["near", "both"]
	var g_far := gold and act == "both"
	if fk != "none":
		var gancho := func(lib, O: Vector2, _ctx: Dictionary) -> void: draw_pad(lib, fk, O + pf, g_far, true, 23 if q.get("pad_far_layer", "front") == "back" else 35)
		p["before_torso" if q.get("pad_far_layer", "front") == "back" else "after_torso"] = gancho
	p["end"] = func(lib, O: Vector2, _ctx: Dictionary) -> void: draw_pad(lib, nk, O + pn, g_near, false, 77)
	var im: Image = P.fight_frame(b, p, tag, Vector2i(FW, FH), origem)
	if g_near and fase >= 0:
		var c := origem + pn
		brilho(im, Vector2i(int(round(c.x)), int(round(c.y))), nk, fase)
	im.flip_x()
	return im

const OSMAR_NOTA := {
	"guard": "GUARDA: os dois aparadores baixos na frente da barriga, respira (loop). Estado entre os alvos.",
	"up": "LEVANTA o aparador %s: 0-1 sobe, 2-3 parado lá (loop 2-3). BAIXAR (passou, ou depois do acerto) = tocar 2, 1, 0 e voltar à guarda.",
	"hit": "RECEBE o golpe no aparador %s: começa no hit_frame do golpe do lutador; 0 o aparador recua 3 px e o corpo absorve, 1 volta, 2 parado lá. Depois: baixar (up ao contrário).",
	"isso": "OURO, 'ISSO!' no aparador %s: 0 recebe, 1 volta, 2-4 levanta o queixo e grita (o balão pads_gold_shout sai do head_anchor), 5 parado lá. Só existe dourado.",
	"miss": "FORA (de raspão) no aparador %s: começa junto com o golpe _graze do lutador; 0 o aparador baixa antes do golpe chegar, 1 guarda, 2-5 balança a cabeça ('tsc, tsc', cômico), 6 guarda.",
	"spin": "Recebe o CHUTE RODADO no aparador baixo (começa no hit_frame do pads_spin): 0 o aparador afunda e o corpo chacoalha, 1 recua um passo, 2 quase cai, 3-6 se apruma e RI, 7 volta o passo, 8 guarda.",
}
const POS_NOME := {"high": "ALTO (soco)", "mid": "do MEIO (cotovelo)", "chest": "do PEITO (joelhada; os dois juntos = o aparador grande)", "low": "BAIXO (canela, na coxa)"}

func gera_osmar() -> Dictionary:
	var b := osmar_build()
	var out := {}
	for id in D.osmar:
		var g: Dictionary = D.osmar[id]
		var partes: PackedStringArray = (id as String).split("_")
		var acao: String = partes[2]
		var pos: String = partes[3] if partes.size() > 3 else ""
		var variantes := []
		if acao == "guard":
			variantes = [false]
		elif acao == "isso":
			variantes = [true]
		else:
			variantes = [false, true]
		for gold in variantes:
			var nome: String = (id as String) + ("_gold" if gold and acao != "isso" else "")
			var shine: Array = g.get("shine", [])
			var frames := []
			for i in (g.frames as Array).size():
				var fase := -1
				if gold and i in shine:
					fase = shine.find(i) % 2
				frames.append(osmar_frame(b, g.frames[i], "%s[%d]" % [nome, i], gold, fase))
			confere(nome, frames)
			strip(frames).save_png(ASSETS + "minigame/%s.png" % nome)
			out[nome] = frames
			var nota: String = OSMAR_NOTA[acao]
			if "%s" in nota:
				nota = nota % POS_NOME.get(pos, pos)
			if gold:
				nota += " APARADOR DE OURO (troca de paleta dourada; brilho de 2 quadros nos quadros %s)." % str(shine)
			var extra := {"loop": bool(g.get("loop", false)), "facing": "esquerda", "who": "osmar", "head_anchor": head_anchor(g.frames[0]),
				"note": "Polimento 2d: " + nota + " Desenhar x3 com o pivô em minigame_layout.pads.osmar_feet; o lutador por cima."}
			if g.has("loop_from"):
				extra["loop_from"] = g.loop_from
			if acao != "guard":
				extra["target"] = pos if pos != "" else "low"
			if gold:
				extra["gold"] = true
			reg(nome, "minigame/%s.png" % nome, FW, FH, frames.size(), float(g.fps), [PIV.x, PIV.y], extra)
	return out

## ponto logo acima da cabeça (pivô já espelhado: x vira -x)
func head_anchor(q: Dictionary) -> Array:
	var h: Array = q.head
	return [-(float(h[0]) + float(q.get("dx", 0.0))), float(h[1]) - 10.0]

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

# ================================================================== o aparador sozinho (normal e ouro) e o ícone
func pad_sozinho(kind: String, gold: bool, fase: int) -> Image:
	var w := 16 if kind == "v" else 20
	var h := 22 if kind == "v" else 26
	P.canvas(w, h)
	var c := V(w / 2, h / 2)
	draw_pad(P, kind, c, gold, false, 77)
	var im: Image = P.finish()
	if gold and fase >= 0:
		brilho(im, Vector2i(int(c.x), int(c.y)), kind, fase)
	im.flip_x()
	return im

func gera_pads() -> Dictionary:
	var d := {}
	for kind in ["v", "double"]:
		var base := "pads_pad" if kind == "v" else "pads_pad_big"
		var n := pad_sozinho(kind, false, -1)
		var g := [pad_sozinho(kind, true, 0), pad_sozinho(kind, true, 1)]
		n.save_png(ASSETS + "minigame/%s.png" % base)
		strip(g).save_png(ASSETS + "minigame/%s_gold.png" % base)
		d[base] = [n]
		d[base + "_gold"] = g
		var fw := n.get_width()
		var fh := n.get_height()
		var o := "aparador de Muay Thai" if kind == "v" else "os dois aparadores juntos (o 'aparador grande' do peito)"
		reg(base, "minigame/%s.png" % base, fw, fh, 1, 0.0, [fw / 2 - 1, fh / 2], {"facing": "esquerda", "note":
			"Polimento 2d: %s sozinho, NORMAL (couro preto ink/d2, face creme/branca, tiras r1, etiqueta r2), virado para o lutador. Pivô = centro do alvo. " % o
			+ "Já está dentro das folhas do Osmar; este arquivo é para ícone, prêmio, tutorial ou se a UI quiser desenhar à parte (x3)."})
		reg(base + "_gold", "minigame/%s_gold.png" % base, fw, fh, 2, 6.0, [fw / 2 - 1, fh / 2], {"facing": "esquerda", "loop": true,
			"gold": true, "note": "Polimento 2d: %s de OURO (troca de paleta y0-y2/br1-br2) com brilho de 2 quadros (risco na face + estrelinhas)." % o})
	return d

func icon_aparador() -> Image:
	## aparador (meio de lado, face à esquerda) com o traço do impacto à esquerda, no molde do icon_demo_16
	var img: Image = L.blank(16, 16)
	var rows := [
		".KBFF.",
		"KBFffF",
		"KsFfwF",
		"KBFfwF",
		"KBFFFF",
		"KsFFFG",
		"KBFFGG",
		"KBFGGG",
		".KBGG.",
	]
	var lg := PAD_COR
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[r.length() - 1 - i]       # espelhado: face para a esquerda
			if ch != "." and lg.has(ch):
				L.P(img, 8 + i, 4 + j, lg[ch])
	var o: Image = L.outlined(img.get_region(Rect2i(0, 0, 16, 16)), "ink").get_region(Rect2i(1, 1, 16, 16))
	# traços do impacto (amarelo claro, sem contorno), batendo na face
	for p in [Vector2i(5, 7), Vector2i(4, 7), Vector2i(3, 7), Vector2i(5, 5), Vector2i(4, 4), Vector2i(5, 10), Vector2i(4, 11)]:
		L.P(o, p.x, p.y, "y1")
	L.P(o, 2, 7, "white")
	L.R(o, 7, 14, 7, 1, "g2")
	return o

# ================================================================== lutador (folhas do make_golpes_jogador.gd)
const GOLPES := ["pads_jab", "pads_elbow", "pads_knee", "pads_low", "pads_spin",
	"pads_jab_graze", "pads_elbow_graze", "pads_knee_graze", "pads_low_graze"]

func carrega_lutador(suf := "") -> Dictionary:
	var d := {}
	for nm in GOLPES:
		var p := OUTJ + "fight/fight_player_%s%s_disc.png" % [nm, suf]
		if FileAccess.file_exists(p):
			d[nm] = frames_of(p, FW)
		else:
			report.append("AVISO: falta %s (rodar o make_golpes_jogador.gd antes)" % p)
	var idle := ASSETS + "fight/fight_player_mt_idle%s_disc.png" % suf
	d["mt_idle"] = frames_of(idle, FW)
	return d

func hit_frame(nm: String) -> int:
	return int(D.moves[nm].hit_frame)

# ================================================================== layout (vai para minigame_layout.pads)
func layout() -> Dictionary:
	var tg := {}
	for k in ORDEM:
		var t := tela(ALVO[k])
		tg[k] = {"center": [t.x, t.y], "native": [ALVO[k].x, ALVO[k].y], "click_radius_px": RAIO[k],
			"rect": [t.x - RAIO[k], t.y - RAIO[k], RAIO[k] * 2, RAIO[k] * 2],
			"fighter": GOLPE[k], "fighter_graze": GOLPE[k] + "_graze",
			"osmar_up": "pads_osmar_up_" + k, "osmar_hit": "pads_osmar_hit_" + k, "osmar_gold_hit": "pads_osmar_isso_" + k,
			"osmar_miss": "pads_osmar_miss_" + k}
	var os := osmar_tela()
	return {
		"_nota": "Polimento 2d (Diretor de Arte): contrato da tela do APARADOR (1x, 640x360). PLANO FECHADO: lutador, Osmar e aparadores "
			+ "são folhas nativas desenhadas com escala %d (nearest), pivô nos pés; o fundo pads_bg já vem em 640x360. Centros dos alvos " % K
			+ "e raios de clique valem para o teste de clique (o raio do data/minigames.json manda; este é o mesmo). HUD é sugestão (a final é do "
			+ "UI/UX). Gerador: tools/art/make_arte_polimento2d.gd + poses_p2d.py (constantes no topo; mudar nos dois rodando de novo) + "
			+ "manifest_p2d.py. Mockups: docs/arte/mockups/polimento2d_*.png.",
		"bg": "pads_bg", "hud_band": [0, 0, 640, HUD_H], "scale": K,
		"fighter_feet": [FIGHTER.x, FIGHTER.y], "osmar_feet": [os.x, os.y], "frame_size": [FW, FH], "pivot": [PIV.x, PIV.y],
		"frame_topleft_note": "canto do quadro na tela = pés - pivô x %d: lutador (%d,%d), Osmar (%d,%d). Múltiplos de 3: a grade de pixel das "
			% [K, FIGHTER.x - PIV.x * K, FIGHTER.y - PIV.y * K, os.x - PIV.x * K, os.y - PIV.y * K]
			+ "folhas casa com a do fundo. Não mover os pés sem mover o recorte do fundo (BG_CROP) junto.",
		"draw_order": "fundo, Osmar, lutador (o lutador por cima: a luva/canela/joelho cobre 1 px da face do aparador no contato).",
		"targets": tg,
		"target_order": ORDEM,
		"targets_note": "center = centro do aparador levantado na tela (é onde vão o anel, o '+N' e o teste de clique: distância <= "
			+ "click_radius_px). Centros a >= 70 px um do outro (regra: 64); folga entre círculos >= 21 px (regra: 16); nada a menos de 16 "
			+ "px do HUD (y < %d) ou da borda. native = o mesmo ponto em px da arte (pivô do lutador = 0,0)." % HUD_H,
		"fighter_idle": "fight_player_mt_idle",
		"fighter_spin": "pads_spin", "osmar_spin": "pads_osmar_spin",
		"osmar_guard": "pads_osmar_guard",
		"fighter_note": "Ids do lutador sem o sufixo: o jogo acrescenta a luva (_glove_lN) e _disc / _disc_layered como no Choque "
			+ "(fight_player_<id>...). A guarda é a fight_player_mt_idle de sempre. Cada golpe começa e termina na guarda; no hit_frame do "
			+ "golpe a folha do Osmar troca para osmar_hit (ou osmar_gold_hit no ouro). _graze = de raspão (clique fora): sem segurar o "
			+ "contato; o Osmar toca osmar_miss junto, desde o quadro 0. Um clique novo pode cortar o golpe na guarda.",
		"osmar_note": "Sequência do Osmar por alvo: guarda -> osmar_up (0-1 sobe, 2-3 parado em loop) -> acerto: osmar_hit / osmar_gold_hit "
			+ "-> baixar (osmar_up ao contrário: 2,1,0) -> guarda. Passou: baixar. Fora: osmar_miss. Ouro: as mesmas folhas com _gold "
			+ "(pads_osmar_up_<alvo>_gold etc.; o isso só existe dourado). CHUTE RODADO: pads_osmar_spin[_gold] no hit_frame do pads_spin.",
		"gold_shout_anchor": "head_anchor da folha do Osmar (x3, a partir de osmar_feet): o balão ISSO! sai dali, para cima e para a esquerda.",
		"counter_box": [264, 6, 112, 20], "timer_box": [584, 6, 48, 18], "combo_box": [8, 6, 104, 20], "shin_marks": [120, 10],
		"exit_button": [8, 334, 48, 18], "tip_center": [320, 343],
	}

# ================================================================== cena (mockups e folhas)
func pos_folha(feet: Vector2i) -> Vector2i:
	return Vector2i(feet.x - PIV.x * K, feet.y - PIV.y * K)

func desenha(im: Image, quadro: Image, feet: Vector2i) -> void:
	L.blit(im, scaled(quadro, K), pos_folha(feet).x, pos_folha(feet).y)

func cena(bg: Image, osm: Image, lut: Image) -> Image:
	var im: Image = bg.duplicate()
	desenha(im, osm, osmar_tela())
	desenha(im, lut, FIGHTER)
	return im

func anel(im: Image, c: Vector2i, r: int, frac: float, cor := "white") -> void:
	## anel do alvo (sugestão para a UI): círculo claro que encolhe com alvo_frac de 1,6 x raio até o raio do clique
	var rr := float(r) * (1.0 + 0.6 * frac)
	L.ring(im, c.x, c.y, rr + 1.5, rr + 1.5, 3.0, "ink")
	L.ring(im, c.x, c.y, rr + 0.5, rr + 0.5, 1.6, cor)

func hud(im: Image, n: int, meta: int, tempo: String, combo: int, marcas: int, icon: Image) -> void:
	L.panel(im, 264, 6, 112, 20, "d1", "d2", "ink")
	L.blit(im, icon, 270, 8)
	L.text(im, "%d DE %d" % [n, meta], 292, 12, "white")
	L.panel(im, 584, 6, 48, 18, "d1", "d2", "ink")
	L.text_center(im, tempo, 608, 11, "y1")
	var cc := "white" if combo < 5 else ("y1" if combo < 10 else "r3")
	L.panel(im, 8, 6, 104, 20, "d1", "d2", "ink")
	L.text(im, "SEQUÊNCIA %d" % combo, 16, 12, cc)
	var marca := frames_of(ASSETS + "ui/ui_shin_mark.png", 11)
	for i in 3:
		L.blit(im, marca[1 if i < marcas else 0], 120 + i * 12, 10)
	L.button(im, 8, 334, 48, 18, "d2", "SAIR")

func balao(im: Image, texto: String, ponta: Vector2i) -> void:
	var w: int = L.text_w(texto, 2) + 12
	var h := 22
	var x: int = ponta.x - w + 10
	var y := ponta.y - h - 8
	L.R(im, x + 1, y, w - 2, h, "ink")
	L.R(im, x, y + 1, w, h - 2, "ink")
	L.R(im, x + 2, y + 1, w - 4, h - 2, "white")
	L.R(im, x + 1, y + 2, w - 2, h - 4, "white")
	for k in 7:
		L.R(im, ponta.x - 4 + k / 2, y + h - 1 + k, 7 - k, 1, "ink" if k == 6 else "white")
		L.P(im, ponta.x - 5 + k / 2, y + h - 1 + k, "ink")
		L.P(im, ponta.x + 3 - k / 2, y + h - 1 + k, "ink")
	L.text_center(im, texto, x + w / 2, y + 4, "ink", 2)

func mockups(bg: Image, os: Dictionary, lut: Dictionary, icon: Image) -> void:
	# 1) SOCO no aparador alto (o estado mais comum): contato, anel, "+2" e o nome do golpe
	var j: Array = lut["pads_jab"]
	var a := cena(bg, os["pads_osmar_hit_high"][0], j[hit_frame("pads_jab")])
	anel(a, tela(ALVO.high), RAIO.high, 0.55)
	numero(a, tela(ALVO.high), "+2", NOME.high)
	hud(a, 23, 55, "0:14", 7, 1, icon)
	scaled(a, 2).save_png(MOCK + "polimento2d_aparador.png")
	# 2) OURO no peito: "ISSO!" do Osmar
	var b := cena(bg, os["pads_osmar_isso_chest"][2], lut["pads_knee"][hit_frame("pads_knee") + 2])
	numero(b, tela(ALVO.chest), "+5", NOME.chest)
	var ha: Array = entradas["pads_osmar_isso_chest"].head_anchor
	balao(b, "ISSO!", Vector2i(osmar_tela().x + int(ha[0]) * K, osmar_tela().y + int(ha[1]) * K))
	hud(b, 41, 55, "0:09", 11, 2, icon)
	scaled(b, 2).save_png(MOCK + "polimento2d_aparador_ouro.png")
	# 3) CHUTE RODADO no baixo: o Osmar quase cai
	var hs := hit_frame("pads_spin")
	var c := cena(bg, os["pads_osmar_spin"][1], lut["pads_spin"][hs + 1])
	numero(c, tela(ALVO.low), "+7", "")
	var ban := load_img(ASSETS + "ui/ui_banner_spin_kick.png")
	var ban2 := scaled(ban, 2)
	L.blit(c, ban2, 320 - ban2.get_width() / 2, 70)
	hud(c, 48, 55, "0:05", 12, 0, icon)
	scaled(c, 2).save_png(MOCK + "polimento2d_aparador_rodado.png")
	# 4) FORA: de raspão, o Osmar baixa e balança a cabeça; o aparador do meio já desceu
	var d := cena(bg, os["pads_osmar_miss_mid"][3], lut["pads_elbow_graze"][hit_frame("pads_elbow_graze")])
	L.text_center(d, "DE RASPÃO", tela(ALVO.mid).x, tela(ALVO.mid).y - 34, "g3", 1, null, "ink")
	hud(d, 17, 55, "0:21", 0, 0, icon)
	scaled(d, 2).save_png(MOCK + "polimento2d_aparador_fora.png")
	# 5) a aula: 1º aparador (peito, o grande), parado, frase da dica embaixo
	var e := cena(bg, os["pads_osmar_up_chest"][2], lut["mt_idle"][0])
	anel(e, tela(ALVO.chest), RAIO.chest, 1.0, "y1")
	hud(e, 0, 55, "0:30", 0, 0, icon)
	L.text_center(e, "CLIQUE NO APARADOR ANTES QUE ELE BAIXE.", 320, 343, "white", 1, null, "ink")
	scaled(e, 2).save_png(MOCK + "polimento2d_aparador_aula.png")

func numero(im: Image, c: Vector2i, n: String, golpe: String) -> void:
	L.text_center(im, n, c.x, c.y - 40, "y1", 2, null, "ink")
	if golpe != "":
		L.text_center(im, golpe, c.x, c.y - 52, "white", 1, null, "ink")

# ------------------------------------------------------------------ folha de contato dos golpes (no fundo real, 1x e x3)
func celula(bgn: Image, osm: Image, lu: Image) -> Image:
	## recorte nativo 1x: lutador e Osmar nos pivôs de verdade (fundo_nativo começa em x 46, y 30 do recorte)
	var cel: Image = bgn.duplicate()
	var fx: int = FIGHTER.x / K - 46
	var fy: int = FIGHTER.y / K - 30
	L.blit(cel, osm, fx + GAP - PIV.x, fy - PIV.y)
	L.blit(cel, lu, fx - PIV.x, fy - PIV.y)
	return cel

func fundo_nativo() -> Image:
	## o fundo em 1x, recortado em volta da dupla (x 46..186 e y 30..120 do recorte): célula de 140x90, pés em y 84
	return bg_nat.get_region(Rect2i(46, 30, 140, 90))

func seq_osmar(os: Dictionary, nm: String, n: int, hf: int) -> Array:
	## que quadro do Osmar acompanha cada quadro do golpe
	var out := []
	var graze := nm.ends_with("_graze")
	var alvo := "low"
	for k in GOLPE:
		if nm.begins_with(GOLPE[k]):
			alvo = k
	var up: Array = os["pads_osmar_up_" + alvo]
	var hit: Array = os["pads_osmar_spin"] if nm == "pads_spin" else os["pads_osmar_hit_" + alvo]
	var miss: Array = os["pads_osmar_miss_" + alvo]
	for i in n:
		if graze:
			out.append(miss[mini(i, miss.size() - 1)])
		elif i < hf:
			out.append(up[2])
		else:
			out.append(hit[mini(i - hf, hit.size() - 1)])
	return out

func prancha_golpes(bg: Image, os: Dictionary, lut: Dictionary) -> void:
	var bgn := fundo_nativo()
	var cw := bgn.get_width()
	var chh := bgn.get_height()
	var linhas := []
	var maxn := 0
	for nm in GOLPES:
		maxn = maxi(maxn, (lut[nm] as Array).size())
	var im: Image = L.blank(cw * maxn + 2, (chh + 9) * GOLPES.size() + 2)
	im.fill(L.col("ink"))
	var y := 1
	for nm in GOLPES:
		var fr: Array = lut[nm]
		var hf := hit_frame(nm)
		var osq := seq_osmar(os, nm, fr.size(), hf)
		L.text(im, "%s  (%d quadros, contato no %d)" % [nm.to_upper(), fr.size(), hf], 2, y, "y1")
		for i in fr.size():
			var cel := celula(bgn, osq[i], fr[i])
			if i == hf:
				L.R(cel, 0, 0, cw, 1, "y1")
				L.R(cel, 0, chh - 1, cw, 1, "y1")
			L.blit(im, cel, 1 + i * cw, y + 8)
		y += chh + 9
	im.save_png(MOCK + "polimento2d_golpes_x1.png")
	scaled(im, 3).save_png(MOCK + "polimento2d_golpes_x3.png")

func prancha_osmar(bg: Image, os: Dictionary) -> void:
	var bgn := fundo_nativo()
	var ids := []
	for k in os:
		ids.append(k)
	ids.sort()
	var cw := 72
	var chh := 90
	var maxn := 0
	for k in ids:
		maxn = maxi(maxn, (os[k] as Array).size())
	var im: Image = L.blank(cw * maxn + 2 + 120, (chh + 2) * ids.size() + 2)
	im.fill(L.col("ink"))
	var y := 1
	for k in ids:
		L.text(im, (k as String).replace("pads_osmar_", "").to_upper(), 2, y + 36, "y1")
		var fr: Array = os[k]
		for i in fr.size():
			var cel: Image = bgn.get_region(Rect2i(53, 0, cw, chh))
			# Osmar: pivô 56 -> x 89 do fundo nativo = x 36 da célula; pés em y 84
			L.blit(cel, fr[i], 36 - PIV.x, 84 - PIV.y)
			L.blit(im, cel, 120 + i * cw, y)
		y += chh + 2
	scaled(im, 2).save_png(MOCK + "polimento2d_osmar_x2.png")

func prancha_luvas(bg: Image, os: Dictionary) -> void:
	## o quadro de contato de cada golpe nas 5 luvas (mesmo corpo; só a luva muda)
	var bgn := fundo_nativo()
	var sufs := ["", "_glove_l1", "_glove_l2", "_glove_l3", "_glove_l4"]
	var golpes := ["pads_jab", "pads_elbow", "pads_knee", "pads_low", "pads_spin"]
	var cw := bgn.get_width()
	var chh := bgn.get_height()
	var im: Image = L.blank(cw * golpes.size() + 2, (chh + 1) * sufs.size() + 2)
	im.fill(L.col("ink"))
	for r in sufs.size():
		var lut := carrega_lutador(sufs[r])
		for c in golpes.size():
			var nm: String = golpes[c]
			var hf := hit_frame(nm)
			var osq := seq_osmar(os, nm, (lut[nm] as Array).size(), hf)
			L.blit(im, celula(bgn, osq[hf], lut[nm][hf]), 1 + c * cw, 1 + r * (chh + 1))
	scaled(im, 2).save_png(MOCK + "polimento2d_luvas_x2.png")

func prancha_alvos(bg: Image, os: Dictionary) -> void:
	## os 4 alvos levantados (um por vez) com o círculo de clique e as distâncias: conferência da regra dos 64 px
	var im: Image = bg.duplicate()
	desenha(im, os["pads_osmar_guard"][0], osmar_tela())
	desenha(im, frames_of(ASSETS + "fight/fight_player_mt_idle_disc.png", FW)[0], FIGHTER)
	for k in ORDEM:
		var c := tela(ALVO[k])
		L.ring(im, c.x, c.y, RAIO[k] + 0.5, RAIO[k] + 0.5, 1.0, "y1")
		L.ring(im, c.x, c.y, 2.5, 2.5, 2.5, "r3")
		L.text(im, k.to_upper(), c.x + RAIO[k] + 3, c.y - 3, "y1", 1, null, "ink")
	for i in ORDEM.size():
		for j in range(i + 1, ORDEM.size()):
			var a := tela(ALVO[ORDEM[i]])
			var b := tela(ALVO[ORDEM[j]])
			var d := Vector2(a - b).length()
			if d < 90.0:
				L.line(im, a.x, a.y, b.x, b.y, "g3")
				var m := (a + b) / 2
				L.text(im, "%d" % int(d), m.x + 2, m.y - 3, "white", 1, null, "ink")
	L.text(im, "ALVOS DO APARADOR: CENTROS A 70+ PX (REGRA 64); FOLGA ENTRE CÍRCULOS 21+ PX (REGRA 16)", 8, 344, "white", 1, null, "ink")
	# miniaturas dos 4 levantados
	var mini_w := 160
	var out: Image = L.blank(640 + mini_w, 360)
	out.fill(L.col("ink"))
	L.blit(out, im, 0, 0)
	var iy := 0
	for k in ORDEM:
		var t := cena(bg, os["pads_osmar_up_" + k][2], frames_of(ASSETS + "fight/fight_player_mt_idle_disc.png", FW)[0])
		var c := tela(ALVO[k])
		L.ring(t, c.x, c.y, RAIO[k] + 0.5, RAIO[k] + 0.5, 1.0, "y1")
		var rr: Image = t.get_region(Rect2i(200, 60, 240, 270))
		rr.resize(80, 90, Image.INTERPOLATE_NEAREST)
		L.blit(out, rr, 640 + (iy % 2) * 80, (iy / 2) * 90)
		L.text(out, k.to_upper(), 642 + (iy % 2) * 80, (iy / 2) * 90 + 2, "y1", 1, null, "ink")
		iy += 1
	scaled(out, 2).save_png(MOCK + "polimento2d_alvos.png")
