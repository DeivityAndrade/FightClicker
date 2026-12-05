extends SceneTree
## Polimento 2, P2b (Artista de Personagens): prancha ANTES x DEPOIS do acabamento do Açougueiro (opp_ringue_campeao).
## Só lê PNGs e grava a prancha. Rodar de uma pasta com project.godot vazio:
##   godot --headless --path <tmp_proj> --script <repo>/tools/art/make_mockup_polimento2b.gd -- <pasta_antes> <pasta_depois> <saida.png>
## <pasta_*> = pasta com opponents/opp_ringue_campeao/*.png (ex.: uma cópia da main e a saída nova do gerador).

const OID := "opp_ringue_campeao"
var L
var A := ""
var D := ""

func frames_of(dir: String, act: String, fw: int) -> Array:
	var im := Image.load_from_file(dir + "opponents/%s/%s_%s.png" % [OID, OID, act])
	im.convert(Image.FORMAT_RGBA8)
	var out := []
	for i in im.get_width() / fw:
		out.append(im.get_region(Rect2i(i * fw, 0, fw, im.get_height())))
	return out

func card(fr: Image, k: int, bg := "b0", floor_y := -1, reg := Rect2i()) -> Image:
	var src := fr
	if reg.size != Vector2i.ZERO:
		src = fr.get_region(reg)
	var w := src.get_width()
	var h := src.get_height()
	var b: Image = L.blank(w, h)
	b.fill(L.col(bg))
	if floor_y >= 0 and floor_y < h:
		L.R(b, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	b.blend_rect(src, Rect2i(0, 0, w, h), Vector2i.ZERO)
	b.resize(w * k, h * k, Image.INTERPOLATE_NEAREST)
	return b

func put(pr: Image, im: Image, x: int, y: int) -> int:
	pr.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x, y))
	return x + im.get_width()

func label(pr: Image, s: String, x: int, y: int, k := 1, c = "g3") -> void:
	L.text(pr, s, x, y, c, k, "ink")

## Uma linha "ANTES" e outra "DEPOIS" com os mesmos quadros.
func par(pr: Image, y: int, titulo: String, act: String, fw: int, idx: Array, k: int, floor_y: int, reg := Rect2i(), bg := "b0", gap := 4) -> int:
	label(pr, titulo, 14, y, 1, "y1")
	y += 12
	var hh := 0
	for lado in [["ANTES", A], ["DEPOIS", D]]:
		label(pr, lado[0], 14, y + 2)
		var fs := frames_of(lado[1], act, fw)
		var x := 70
		for i in idx:
			var c := card(fs[mini(int(i), fs.size() - 1)], k, bg, floor_y, reg)
			x = put(pr, c, x, y) + gap
			hh = c.get_height()
		y += hh + 6
	return y + 8

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	A = a[0].replace("\\", "/").trim_suffix("/") + "/"
	D = a[1].replace("\\", "/").trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	var W := 1800
	var pr: Image = L.blank(W, 4200)
	pr.fill(L.col("d1"))
	L.text(pr, "POLIMENTO 2 (P2B) - O AÇOUGUEIRO: ANTES X DEPOIS (ARTISTA DE PERSONAGENS)", 14, 10, "y1", 2, "ink")
	label(pr, "GERADO POR CÓDIGO: acougueiro_lib.gd + make_sprites_elenco.gd (modo campeao) + make_sprites_fase8b4.gd. VIRADO PARA A ESQUERDA COMO NO JOGO. MESMOS QUADROS, PIVÔS E MÃOS DO MANIFEST.", 14, 32)
	var y := 52
	y = par(pr, y, "1) GUARDA (IDLE 0 E 2) EM 3X - PUNHO NU (ERA LUVA VERMELHA), REDE DA TOUCA EM LOSANGOS, DOBRAS QUE SAEM DOS JOELHOS", "idle", 112, [0, 2], 3, 98, Rect2i(16, 0, 80, 104))
	y = par(pr, y, "2) ASSINATURA, QUADROS 3, 4 (PICO) E 5 EM 4X - CABEÇA GIRADA SEM SERRILHAR (ESCALA 4X, GIRA, DESCE, BORDA REFEITA)", "cleaver", 112, [3, 4, 5], 4, -1, Rect2i(28, 0, 64, 52))
	y = par(pr, y, "3) K.O. DEITADO (KO 4, FALL 8, GROUND_HIT 0) EM 3X - O PANO ASSENTA PELA GRAVIDADE (ERA UM LENÇOL EM PÉ)", "ko", 112, [4], 3, 48, Rect2i(0, 50, 112, 54))
	y -= 8
	var yy := y - 2 * (54 * 3 + 6)
	for lado in [[A, 0], [D, 1]]:
		var c1 := card(frames_of(lado[0], "fall", 112)[8], 3, "b0", 48, Rect2i(0, 50, 112, 54))
		var c2 := card(frames_of(lado[0], "ground_hit", 112)[0], 3, "b0", 48, Rect2i(0, 50, 112, 54))
		var yr: int = yy + int(lado[1]) * (54 * 3 + 6)
		put(pr, c1, 70 + 336 + 4, yr)
		put(pr, c2, 70 + 2 * (336 + 4), yr)
	y += 8
	y = par(pr, y, "4) MÃOS EM 6X (JAB 2, HEAVY 2, BLOCK 1) - PELE SUJA COM SANGUE SECO, NÓS DOS DEDOS E POLEGAR; NENHUM GOLPE ESPIRRA SANGUE", "jab", 112, [2], 6, -1, Rect2i(0, 18, 44, 34))
	y -= 8
	yy = y - 2 * (34 * 6 + 6)
	for lado in [[A, 0], [D, 1]]:
		var yr: int = yy + int(lado[1]) * (34 * 6 + 6)
		var c1 := card(frames_of(lado[0], "heavy", 112)[2], 6, "b0", -1, Rect2i(0, 18, 44, 34))
		var c2 := card(frames_of(lado[0], "block", 112)[1], 6, "b0", -1, Rect2i(18, 10, 44, 34))
		put(pr, c1, 70 + 264 + 4, yr)
		put(pr, c2, 70 + 2 * (264 + 4), yr)
	y += 8
	y = par(pr, y, "5) O MOMENTO (TRANSFORM, 8 Q., 128X136, PIVÔ 64,130) EM 1X - MAIS LONGE NO 0-1 (30 PX, ERA 18), CORRENTES EM PÊNDULO, QUADRO 5 = FOCO", "transform", 128, [0, 1, 2, 3, 4, 5, 6, 7], 1, 130, Rect2i(), "b0", 3)
	y = par(pr, y, "6) QUADROS 0 E 5 DO MOMENTO EM 3X NO ESCURO (A TELA ESCURECE O RESTO) - NO 5 A LUZ VEM DE CIMA SÓ NELE E ABRE UMA POÇA NO CHÃO", "transform", 128, [0, 5], 3, 130, Rect2i(), "d1", 6)
	y = par(pr, y, "7) CORRENTES DA LUTA (CHAINS) EM 1X - ANTES 4 QUADROS, DEPOIS 8 (DESCEM, PASSAM DO PONTO, BALANÇAM CADA UMA NA SUA FASE, ASSENTAM)", "chains", 128, [0, 1, 2, 3, 4, 5, 6, 7], 1, 130, Rect2i(), "b0", 3)
	y = par(pr, y, "8) TAMANHO DE JOGO (1X): IDLE, JAB, HEAVY, HIT, KO, VICTORY", "idle", 112, [0], 1, 98)
	y -= 8
	yy = y - 2 * (104 + 6)
	for lado in [[A, 0], [D, 1]]:
		var x := 70 + 112 + 4
		var yr: int = yy + int(lado[1]) * (104 + 6)
		for act in [["jab", 2], ["heavy", 2], ["hit", 1], ["ko", 4], ["victory", 1], ["dodge", 1], ["tired", 1]]:
			x = put(pr, card(frames_of(lado[0], act[0], 112)[act[1]], 1, "b0", 98), x, yr) + 4
	y += 8
	label(pr, "AINDA PEDE PIXEL ARTIST HUMANO: O PANO DEITADO (HOJE ELE ASSENTA POR REGRA, NÃO É DESENHADO), O DETALHE FINO DOS DEDOS E A REDE NOS QUADROS GIRADOS.", 14, y)
	y += 14
	var fin: Image = pr.get_region(Rect2i(0, 0, W, y))
	fin.save_png(a[2])
	print("prancha: ", a[2], " ", fin.get_size())
	quit()
