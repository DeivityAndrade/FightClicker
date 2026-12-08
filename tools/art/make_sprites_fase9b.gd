extends SceneTree
## Fase 9b (Artista de Personagens): o CAMPEÃO MUNDIAL Bento Arrimo fora da luta (entrada com banquinho e toalha, larga o
## banquinho, tira o roupão, de joelho na corda), o treinador dele, Seu Hermes (parado no canto e jogando a toalha), os
## adereços soltos (banquinho, toalha voando) e a prancha docs/arte/mockups/fase9b_elenco.png com o elenco da liga mundial
## (Cadeado, Pião, Maré, Bento e Seu Hermes) ao lado do lutador padrão.
## Corpo: mundial_lib.gd (o visual v3 do Bento aprovado na amostra make_amostra_fase9b_bento.gd, portado sem mudar).
## Rodar DEPOIS do modo "mundial" do make_sprites_elenco.gd (o último quadro do roupão e o da entrada colam no idle[0] da
## luta pelo mesmo pivô), a partir de uma pasta com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase9b.gd -- <out> [prancha.png]
## Lê <out>/opponents/... e <out>/fase9b_mundial.json; grava as folhas abaixo em <out>/opponents/opp_mun_champ/ e acrescenta
## as entradas no fase9b_mundial.json (o registro no manifest é um passo separado).
## Quadro 128x136, pivô (64,130) = entre os pés, na sola; virado para a ESQUERDA como no jogo (desenhado para a direita
## e espelhado). Folhas:
##   opp_mun_champ_entrance     4 q. loop 4 fps  anda devagar no lugar: roupão de lona FRÁGIL, toalha no ombro, banquinho
##                                              pendurado nas costas pela mão de trás
##   opp_mun_champ_stool_drop   6 q. 6 fps       tira o banquinho das costas, desce na frente e LARGA no chão (pico 4);
##                                              o banquinho fica no quadro (o adereço solto é o _stool)
##   opp_mun_champ_robe_off     5 q. 5 fps       abre o roupão, tira (pendurado na mão), joga para trás; 4 = idle[0] da luta
##   opp_mun_champ_knee_rope    7 q. 5 fps       PERDEU: cambaleia, o joelho cede, cai de joelho agarrado na corda (pico 3,
##                                              segurar no balão "olha só. o chão / é duro mesmo."), a toalha do Hermes
##                                              cai no ombro (4), levanta puxando a corda e fica de pé com a toalha
##   opp_mun_champ_hermes_idle  4 q. loop 3 fps  Seu Hermes parado no canto: balde na mão, esponja, palito
##   opp_mun_champ_hermes_towel 5 q. 6 fps       Seu Hermes joga a toalha (pico 2 = a toalha sai da mão)
##   opp_mun_champ_stool        1 q.             o banquinho de pé (adereço: fica no canto do desafiante), pivô = pé
##   opp_mun_champ_towel_fly    3 q. loop 10 fps a toalha girando no ar (adereço, para a tela levar do Hermes ao Bento)

const TW := 128
const TH := 136
const TPIV := Vector2(64, 130)
const DPIV := Vector2(63, 130)
const OID := "opp_mun_champ"
const ROPE_Y := -79   # altura (a partir do pé) da corda que a mão agarra no knee_rope
var R := ""
var L
var P
var M
var OUT := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func flipped(im: Image) -> Image:
	var o: Image = im.duplicate()
	o.flip_x()
	return o

func frames_of(path: String, fw: int) -> Array:
	var im: Image = P.load_png(path)
	var out := []
	for i in im.get_width() / fw:
		out.append(im.get_region(Rect2i(i * fw, 0, fw, im.get_height())))
	return out

func sheet(frames: Array) -> Image:
	var w: int = frames[0].get_width()
	var h: int = frames[0].get_height()
	var im: Image = L.blank(w * frames.size(), h)
	for i in frames.size():
		im.blend_rect(frames[i], Rect2i(0, 0, w, h), Vector2i(i * w, 0))
	return im

## idle[0] da luta (112x104, pivô 56,98, já virado) no quadro grande, no mesmo pivô.
func fight_big(act: String, i := 0, oid := OID) -> Image:
	var f: Image = frames_of(OUT + "opponents/%s/%s_%s.png" % [oid, oid, act], 112)[i]
	var im: Image = L.blank(TW, TH)
	im.blend_rect(f, Rect2i(0, 0, 112, 104), Vector2i(int(TPIV.x) - 56, int(TPIV.y) - 98))
	return im

# ------------------------------------------------------------------------------------------------ poses (desenho, x 1)
func pose(base: Dictionary, o := {}) -> Dictionary:
	var p := base.duplicate(true)
	p.merge(o, true)
	return p

func bento(p: Dictionary, robe: bool, tag: String) -> Image:
	var b: Dictionary = M.build_bento(robe)
	p["robe"] = robe
	M.cfg(Vector2i(TW, TH), DPIV)
	M.bento_hooks(p)
	return flipped(P.fight_frame(b, p, tag, Vector2i(TW, TH), DPIV))

## ENTRADA (a pose da amostra aprovada, agora em 4 quadros de passo no lugar)
const ANDA := {"hip": Vector2(-1, -41), "top": Vector2(12, -73), "head": Vector2(21, -80), "hrot": 4.0, "toef": Vector2(12, -1),
	"toeb": Vector2(-9, -1), "shoeb": "ball", "sf": Vector2(14, -69), "sb": Vector2(6, -71),
	"hf": Vector2(19, -41), "hb": Vector2(-1, -72), "pf": Vector2(-0.3, 1.0), "pb": Vector2(1.0, 0.6), "kf": Vector2(1.0, -0.1),
	"kb": Vector2(1.0, 0.0), "towel": true, "stool": "back", "wff": "down", "wfb": "up", "tf": 11.0, "tb": 10.0}

func entrada() -> Array:
	var f0 := pose(ANDA)
	var f1 := pose(ANDA, {"hip": V(0, -42), "top": V(13, -74), "head": V(22, -81), "sf": V(15, -70), "sb": V(7, -72),
		"toef": V(5, -1), "toeb": V(1, -4), "shoef": "flat", "shoeb": "ball", "hf": V(16, -40), "hb": V(0, -73), "tsw": 0.5,
		"kb": V(1.0, 0.3)})
	var f2 := pose(ANDA, {"toef": V(-6, -1), "toeb": V(11, -1), "shoef": "ball", "shoeb": "flat", "hf": V(13, -41), "tsw": 1.0,
		"kf": V(1.0, 0.2), "kb": V(1.0, -0.1)})
	var f3 := pose(ANDA, {"hip": V(0, -42), "top": V(13, -74), "head": V(22, -81), "sf": V(15, -70), "sb": V(7, -72),
		"toef": V(3, -3), "toeb": V(4, -1), "shoef": "ball", "shoeb": "flat", "hf": V(16, -40), "hb": V(0, -73), "tsw": 0.5,
		"kf": V(1.0, 0.3)})
	var out := []
	var i := 0
	for p in [f0, f1, f2, f3]:
		out.append(bento(p, true, "Bento entrada %d" % i))
		i += 1
	return out

## LARGA O BANQUINHO (6 quadros)
func larga() -> Array:
	var de_pe := pose(ANDA, {"toef": V(12, -1), "toeb": V(-8, -1), "shoeb": "flat"})
	var f1 := pose(de_pe, {"hb": V(5, -79), "pb": V(1.0, 0.2), "tsw": -0.5})
	var f2 := pose(de_pe, {"stool": "hand", "hf": V(24, -50), "pf": V(0.2, 1.0), "wff": "side", "hb": V(4, -54), "pb": V(-0.3, 1.0), "wfb": "down"})
	var f3 := pose(de_pe, {"stool": "hand", "hip": V(-3, -37), "top": V(12, -66), "head": V(21, -71), "hrot": 14.0, "sf": V(14, -62), "sb": V(6, -64),
		"hf": V(23, -33), "pf": V(0.4, 1.0), "wff": "down", "hb": V(6, -46), "wfb": "down", "kf": V(1.0, -0.3), "kb": V(1.0, 0.0), "tsw": 1.0})
	var f4 := pose(f3, {"stool": "floor", "sx": 27.0, "hf": V(24, -31), "hrot": 10.0, "tsw": 0.5})
	var f5 := pose(de_pe, {"stool": "floor", "sx": 27.0, "hf": V(17, -39), "hb": V(3, -46), "wfb": "down", "hrot": 2.0})
	var out := []
	var i := 0
	for p in [de_pe, f1, f2, f3, f4, f5]:
		out.append(bento(p, true, "Bento banquinho %d" % i))
		i += 1
	return out

## TIRA O ROUPÃO (5 quadros; o último é o idle[0] da luta)
func roupao() -> Array:
	var de_pe := pose(ANDA, {"toef": V(12, -1), "toeb": V(-8, -1), "shoeb": "flat", "stool": "", "hf": V(17, -40), "hb": V(3, -46), "wfb": "down"})
	var f1 := pose(de_pe, {"top": V(11, -73), "sf": V(12, -70), "sb": V(4, -71), "hf": V(6, -47), "pf": V(-1.0, 0.4), "hb": V(-6, -50), "pb": V(-1.0, 0.5), "wff": "side", "wfb": "side"})
	var f2 := pose(de_pe, {"towel": false, "robe_sheet": "hand", "hb": V(-8, -52), "pb": V(-1.0, 0.4), "hf": V(18, -46), "wfb": "side", "wff": ""})
	var f3 := pose(de_pe, {"towel": false, "robe_sheet": "floor", "hb": V(16, -55), "hf": V(24, -52), "pb": V(-0.2, 1.0), "wff": "", "wfb": ""})
	var out := [bento(de_pe, true, "Bento roupão 0"), bento(f1, true, "Bento roupão 1"), bento(f2, false, "Bento roupão 2"),
		bento(f3, false, "Bento roupão 3"), fight_big("idle")]
	return out

## DE JOELHO NA CORDA (7 quadros): a pose aprovada da amostra no meio
const JOELHO := {"hip": Vector2(-6, -26), "top": Vector2(12, -50), "head": Vector2(23, -50), "hrot": 32.0, "toef": Vector2(16, -1),
	"toeb": Vector2(-22, -8), "shoeb": "kneel", "sf": Vector2(14, -47), "sb": Vector2(6, -50),
	"hf": Vector2(21, -17), "hb": Vector2(24, -79), "pf": Vector2(1.0, 0.0), "pb": Vector2(-0.6, -0.3), "kf": Vector2(1.0, -0.4),
	"kb": Vector2(0.2, 1.0), "wfb": "up", "wff": "side", "face": "tired", "tf": 8.0, "tb": 10.0, "tsw": 0.5}

func joelho() -> Array:
	var f0 := {"hip": V(-3, -40), "top": V(9, -70), "head": V(17, -76), "hrot": -12.0, "toef": V(12, -1), "toeb": V(-10, -1),
		"hf": V(22, -44), "hb": V(16, -50), "pf": V(0.2, 1.0), "pb": V(-0.2, 1.0), "face": "pain", "kf": V(1, 0.1), "kb": V(1, 0.1)}
	var f1 := {"hip": V(-5, -33), "top": V(9, -61), "head": V(18, -64), "hrot": 14.0, "toef": V(14, -1), "toeb": V(-14, -1),
		"shoeb": "ball", "hf": V(22, -30), "hb": V(18, -58), "pf": V(0.4, 1.0), "pb": V(-0.4, 0.6), "face": "ko", "kf": V(1, -0.2), "kb": V(0.6, 1.0)}
	var f2 := pose(JOELHO, {"hb": V(20, -70), "head": V(22, -52), "hrot": 26.0, "hf": V(22, -20)})
	var f3 := pose(JOELHO)
	var f4 := pose(JOELHO, {"towel": true})
	var f5 := pose(JOELHO, {"towel": true, "hip": V(-5, -33), "top": V(11, -59), "head": V(21, -63), "hrot": 18.0, "sf": V(13, -56), "sb": V(5, -58),
		"toeb": V(-16, -3), "shoeb": "ball", "hb": V(22, -78), "hf": V(20, -26), "kb": V(0.4, 1.0), "face": "normal"})
	var f6 := {"hip": V(-2, -41), "top": V(10, -71), "head": V(19, -78), "hrot": 4.0, "toef": V(12, -1), "toeb": V(-9, -1),
		"hf": V(17, -40), "hb": V(4, -46), "pf": V(-0.2, 1.0), "pb": V(-0.3, 1.0), "wff": "down", "wfb": "down", "towel": true,
		"tf": 11.0, "tb": 10.0, "kf": V(1, 0.0), "kb": V(1, 0.0)}
	var out := []
	var i := 0
	for p in [f0, f1, f2, f3, f4, f5, f6]:
		out.append(bento(p, false, "Bento joelho %d" % i))
		i += 1
	return out

# ------------------------------------------------------------------------------------------------ Seu Hermes
const H_BASE := {"hip": Vector2(0, -30), "top": Vector2(6, -50), "head": Vector2(12, -56), "hrot": 8.0, "toef": Vector2(8, -1),
	"toeb": Vector2(-6, -1), "hf": Vector2(4, -26), "hb": Vector2(12, -37), "pf": Vector2(-0.6, 1.0), "pb": Vector2(0.0, 1.0),
	"far_glove_front": true, "kf": Vector2(1.0, -0.2), "kb": Vector2(1.0, -0.2)}

func hermes(p: Dictionary, tag: String) -> Image:
	var b: Dictionary = M.build_hermes()
	M.cfg(Vector2i(TW, TH), DPIV)
	M.hermes_hooks(p)
	return flipped(P.fight_frame(b, p, tag, Vector2i(TW, TH), DPIV))

func hermes_parado() -> Array:
	var f1 := pose(H_BASE, {"top": V(6, -51), "head": V(12, -57), "hb": V(12, -38)})
	var f3 := pose(H_BASE, {"head": V(12, -56), "hrot": 4.0})
	var out := []
	var i := 0
	for p in [H_BASE, f1, f1, f3]:
		out.append(hermes(pose(p), "Hermes parado %d" % i))
		i += 1
	return out

func hermes_toalha() -> Array:
	var base := pose(H_BASE, {"bucket": "floor", "sponge": false, "far_glove_front": false})
	var f0 := pose(base, {"htowel": "hand", "hb": V(9, -35), "hf": V(6, -30)})
	var f1 := pose(base, {"htowel": "up", "top": V(4, -50), "head": V(10, -56), "hrot": -6.0, "hb": V(1, -63), "pb": V(-1.0, -0.3), "hf": V(9, -36)})
	var f2 := pose(base, {"htowel": "fly0", "top": V(8, -49), "head": V(14, -55), "hrot": 10.0, "hb": V(20, -55), "pb": V(-0.4, 1.0), "hf": V(4, -30), "toeb": V(-7, -2)})
	var f3 := pose(base, {"htowel": "fly1", "top": V(8, -49), "head": V(14, -55), "hrot": 8.0, "hb": V(20, -46), "pb": V(-0.2, 1.0), "hf": V(4, -30)})
	var f4 := pose(base, {"hb": V(12, -37), "hf": V(5, -28)})
	var out := []
	var i := 0
	for p in [f0, f1, f2, f3, f4]:
		out.append(hermes(p, "Hermes toalha %d" % i))
		i += 1
	return out

# ------------------------------------------------------------------------------------------------ adereços
func banco_prop() -> Image:
	P.canvas(18, 18)
	P.pmap(1, M.BANCO, M.BANCO_LEG, Vector2(1, 1), Vector2i.ZERO)
	return P.finish()

func toalha_voa() -> Array:
	var out := []
	for k in 3:
		P.canvas(14, 11)
		P.pmap(1, M.TOALHA_VOA[k], M.TOALHA_LEG, Vector2(2, 2), Vector2i.ZERO)
		out.append(P.finish())
	return out

# ------------------------------------------------------------------------------------------------ manifest
const INFO := {
	"entrance": {"fps": 4.0, "loop": true, "peak": -1, "note": "Fase 9b: ENTRADA do Bento Arrimo (campeão mundial): anda devagar no lugar, sem pressa, de roupão de lona de carga (FRÁGIL nas costas, ESTE LADO PARA CIMA), a toalha de rosto encardida no ombro e o BANQUINHO de canto pendurado nas costas pela mão de trás. Loop enquanto ele entra a pé (walk_s 3,0); depois vem actions.stool_drop."},
	"stool_drop": {"fps": 6.0, "loop": false, "peak": 4, "note": "Fase 9b: tira o banquinho das costas, desce na frente e LARGA no chão (peak_frame 4 = o banquinho encosta no chão: pode tocar metal_bump). O banquinho fica desenhado nos quadros 4-5 a 27 px à frente dele; depois a tela troca por actions.stool_prop no canto do desafiante (stool_s 1,5)."},
	"robe_off": {"fps": 5.0, "loop": false, "peak": -1, "note": "Fase 9b: abre o roupão, tira (pendurado na mão de trás) e joga para trás, no chão; o quadro 4 é o idle[0] da luta no mesmo pivô (troca para actions.idle sem pulo). A toalha sai junto com o roupão."},
	"knee_rope": {"fps": 5.0, "loop": false, "peak": 3, "note": "Fase 9b (loss_pose do moment): o Bento PERDEU. 0 cambaleia, 1 o joelho cede, 2 cai de joelho estendendo a mão de trás, 3 agarra a corda com a cabeça baixa (peak_frame 3: segurar enquanto o balão 'olha só. o chão / é duro mesmo.' estiver na tela), 4 a toalha que o Seu Hermes jogou cai no ombro dele (sincronizar com o quadro 3 de actions.hermes_towel), 5 levanta puxando a corda, 6 de pé com a toalha (hold_last). A mão agarra a corda a rope_y px acima do pé (pivô): a corda do ringue precisa passar ali; se não passar, a tela pode desenhar só o trecho da corda atrás da mão."},
	"hermes_idle": {"fps": 3.0, "loop": true, "peak": -1, "note": "Fase 9b: SEU HERMES (90 anos, treinador do Bento, figurante de canto): parado no canto do Bento, balde de lata na mão, esponja, palito no canto da boca, boné do sindicato; respira e mexe o palito. Mesmo quadro e pivô das folhas do Bento: alinhar o pivô no chão do canto."},
	"hermes_towel": {"fps": 6.0, "loop": false, "peak": 2, "note": "Fase 9b: Seu Hermes joga a toalha NO OMBRO do Bento (não no ringue): 0 toalha pendurada na mão, balde no chão; 1 ergue; 2 atira (peak_frame 2: a toalha sai da mão; a tela leva actions.towel_fly do Hermes até o ombro do Bento); 3 acompanha; 4 parado. Balão opcional lg_hermes 'levanta, menino.\\nsegunda tem turno.'"},
	"stool_prop": {"fps": 1.0, "loop": false, "peak": -1, "note": "Fase 9b: ADEREÇO, o banquinho de canto de madeira remendada (tábua nova, pregos, rachadura, cantoneira de lata), de pé. Quadro 18x18, pivô (9,17) = os pés do banquinho no chão. Fica no canto do desafiante a partir do fim do actions.stool_drop. Não se corta (design 9b §4.2)."},
	"towel_fly": {"fps": 10.0, "loop": true, "peak": -1, "note": "Fase 9b: ADEREÇO, a toalha de rosto encardida girando no ar (14x11, pivô no centro 7,5), para a tela levar da mão do Seu Hermes (quadro 2 do hermes_towel) até o ombro do Bento (quadro 4 do knee_rope)."},
}
const FILE := {"stool_prop": "stool", "towel_fly": "towel_fly"}

func entrada_manifest(kind: String, n: int, fw: int, fh: int, piv: Array) -> Dictionary:
	var inf: Dictionary = INFO[kind]
	var fname: String = FILE.get(kind, kind)
	var e := {"file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OID, OID, fname], "frame_size": [fw, fh], "frames": n,
		"fps": inf.fps, "pivot": piv, "loop": inf.loop, "facing": "esquerda", "action": kind, "note": str(inf.note)}
	if fw == TW:
		e["note"] = str(inf.note) + " Quadro MAIOR que o da luta (128x136): alinhar pelo pivô (64,130) no mesmo ponto do chão do adversário."
	if int(inf.peak) >= 0:
		e["peak_frame"] = inf.peak
	if kind == "knee_rope":
		e["rope_y"] = ROPE_Y
		e["hold_last"] = true
	return e

# ------------------------------------------------------------------------------------------------ prancha
func painel(w: int, h: int, c := "b0") -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col(c))
	return im

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func titulo(im: Image, s: String, x: int, y: int, k := 2, c = "y1") -> void:
	L.text(im, s, x, y, c, k, "ink")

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

## Cartão: o quadro (qualquer tamanho) com o pivô no chão de um painel w x h.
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

func altura(fr: Image, pivy: int) -> int:
	return pivy - bbox(fr).position.y + 1

func cordas(bg: Image, y_top: int, x0: int, x1: int) -> void:
	for ry in [y_top, y_top + 22]:
		for x in range(x0, x1):
			M.fx(bg, x, ry - 1, "ink")
			M.fx(bg, x, ry, "r2")
			M.fx(bg, x, ry + 1, "r1")
			M.fx(bg, x, ry + 2, "ink")

func linha(pr: Image, frames: Array, x: int, y: int, k: int, w: int, h: int, floor_y: int, pv: Vector2i, gap := 4, extra := Callable()) -> int:
	var cx := x
	for f in frames:
		var c: Image = P.scaled(cartao(f, pv.x, pv.y, w, h, floor_y, extra), k)
		blit(pr, c, cx, y)
		cx += c.get_width() + gap
	return cx

func sheet_of(oid: String, a: String) -> Array:
	return frames_of(OUT + "opponents/%s/%s_%s.png" % [oid, oid, a], 112)

func pl_idle() -> Image:
	return P.load_png(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))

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

const NOMES := {"opp_mun_1": "CÁSSIO TRINCO, O CADEADO", "opp_mun_2": "BARTOLOMEU EIXO, O PIÃO", "opp_mun_3": "MARISOL MARÉ, A MARÉ",
	"opp_mun_champ": "BENTO ARRIMO, O POSTE DO CAIS"}
const SIG := {"opp_mun_1": "padlock", "opp_mun_2": "spin", "opp_mun_3": "tide", "opp_mun_champ": "stand_firm"}

## Arena mundial (do Diretor de Arte) com o lutador e um adversário; recorte 3x.
func arena(op: Image, opw: int, oppiv: Vector2i, extra := []) -> Image:
	var p := R + "assets/sprites/fight/arena_mundial_bg.png"
	if not FileAccess.file_exists(p):
		p = R + "assets/sprites/fight/arena_nacional_bg.png"
	var ar: Image = P.load_png(p)
	var FLOOR := 318
	blit(ar, pl_idle(), 296 - 56, FLOOR - 98)
	for e in extra:
		blit(ar, e[0], int(e[1]), int(e[2]))
	blit(ar, op, 352 - oppiv.x, FLOOR - oppiv.y)
	return ar

func prancha(path: String, d: Dictionary) -> void:
	var W := 2700
	var pr: Image = painel(W, 6000, "d1")
	titulo(pr, "9B - ELENCO DA LIGA MUNDIAL: O CADEADO, O PIÃO, A MARÉ, BENTO ARRIMO (CAMPEÃO) E SEU HERMES - ARTE FINAL DE JOGO", 14, 10, 2)
	L.text(pr, "GERADO POR CÓDIGO: make_sprites_elenco.gd (modo mundial) + poses_9b.py + mundial_lib.gd (luta, 112X104 PIVÔ 56,98); make_sprites_fase9b.gd (entrada, joelho na corda, Seu Hermes, adereços: 128X136 PIVÔ 64,130). VIRADOS PARA A ESQUERDA COMO NO JOGO. NADA NO MANIFEST AINDA.", 14, 32, "g3", 1)
	var y := 50
	# 1. lado a lado no mesmo chão, 3x
	titulo(pr, "1. LADO A LADO EM 3X, MESMO CHÃO (GUARDA = idle 0): LUTADOR PADRÃO / CADEADO / PIÃO / MARÉ / BENTO / SEU HERMES / AÇOUGUEIRO (REFERÊNCIA DE NÍVEL)", 14, y, 2)
	y += 26
	var cw := 120
	var chh := 112
	var fy := 106
	var cards := [[pl_idle(), Vector2i(56, 98), "LUTADOR"]]
	for oid in ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]:
		cards.append([sheet_of(oid, "idle")[0], Vector2i(56, 98), (NOMES[oid] as String).split(",")[1].strip_edges()])
	cards.append([d.hermes_idle[0], Vector2i(64, 130), "SEU HERMES"])
	cards.append([pl_idle(), Vector2i(56, 98), "AÇOUGUEIRO"])   # trocado pela folha do projeto no desenho
	var x := 14
	for c in cards:
		var src: Image = c[0]
		if (c[2] as String) == "AÇOUGUEIRO":
			src = P.load_png(R + "assets/sprites/opponents/opp_ringue_campeao/opp_ringue_campeao_idle.png").get_region(Rect2i(0, 0, 112, 104))
		var cd: Image = P.scaled(cartao(src, (c[1] as Vector2i).x, (c[1] as Vector2i).y, cw, chh, fy), 3)
		blit(pr, cd, x, y)
		for k2 in range(0, 11):
			var ry := y + (fy - k2 * 10) * 3
			if ry > y:
				L.R(pr, x, ry, 6 if k2 % 5 == 0 else 3, 3, "g1")
		L.text(pr, c[2], x + 6, y + 6, "white", 2, "ink")
		L.text(pr, "%d PX" % altura(src, (c[1] as Vector2i).y), x + 6, y + chh * 3 - 22, "y1", 2, "ink")
		x += cd.get_width() + 8
	y += chh * 3 + 14
	# 2. 1x + silhuetas
	titulo(pr, "2. EM 1X (TAMANHO REAL) E SÓ A SILHUETA (CADA UM TEM QUE LER PELO CONTORNO)", 14, y, 2)
	y += 26
	x = 14
	for c in cards:
		var src2: Image = c[0]
		if (c[2] as String) == "AÇOUGUEIRO":
			src2 = P.load_png(R + "assets/sprites/opponents/opp_ringue_campeao/opp_ringue_campeao_idle.png").get_region(Rect2i(0, 0, 112, 104))
		blit(pr, cartao(src2, (c[1] as Vector2i).x, (c[1] as Vector2i).y, cw, chh, fy), x, y)
		var sc := painel(cw, chh, "cream")
		sc.blend_rect(silhueta(src2), Rect2i(Vector2i.ZERO, src2.get_size()), Vector2i(cw / 2 - (c[1] as Vector2i).x, fy - (c[1] as Vector2i).y))
		blit(pr, sc, x, y + chh + 4)
		x += cw + 6
	y += chh * 2 + 16
	# 3. por lutador: as ações principais em 2x (o quadro mais forte de cada)
	var acts := ["idle", "jab", "heavy", "block", "dodge", "hit_head", "tired", "SIG", "victory", "ko"]
	var pick := {"jab": 1, "heavy": 2, "dodge": 1, "hit_head": 2, "tired": 1, "victory": 1, "ko": 4}
	for oid in ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]:
		titulo(pr, "3. %s - AÇÕES DA LUTA EM 2X (O QUADRO MAIS FORTE DE CADA) E A ASSINATURA (%s) INTEIRA EM 2X" % [NOMES[oid], (SIG[oid] as String).to_upper()], 14, y, 2)
		y += 24
		var frs := []
		x = 14
		for a in acts:
			var an: String = SIG[oid] if a == "SIG" else a
			var fs := sheet_of(oid, an)
			var i: int = mini(int(pick.get(a, 0)), fs.size() - 1)
			if a == "SIG":
				var e: Dictionary = jsonm.sprites.get("%s_%s" % [oid, an], {})
				i = int(e.get("peak_frame", 0))
			frs.append(fs[i])
			L.text(pr, an.to_upper(), x + 4, y, "g3", 1, "ink")
			x += 112 * 2 + 4
		y += 10
		linha(pr, frs, 14, y, 2, 112, 104, 98, Vector2i(56, 98))
		y += 104 * 2 + 6
		var sig := sheet_of(oid, SIG[oid])
		var xx := linha(pr, sig, 14, y, 2, 112, 104, 98, Vector2i(56, 98))
		L.text(pr, "ASSINATURA", 18, y + 4, "y1", 1, "ink")
		var por: Image = P.load_png(OUT + "opponents/portrait_%s.png" % oid)
		blit(pr, P.scaled(por, 4), xx + 16, y)
		blit(pr, por, xx + 16 + 136, y + 96)
		L.text(pr, "RETRATO 4X E 1X", xx + 16, y + 132, "g3", 1, "ink")
		y += 104 * 2 + 18
	# 4. Bento fora da luta (2x) + Hermes
	titulo(pr, "4. BENTO FORA DA LUTA, 128X136 EM 2X: ENTRADA (4 Q. LOOP) | LARGA O BANQUINHO (6 Q., PICO 4) | TIRA O ROUPÃO (5 Q., O ÚLTIMO = IDLE DA LUTA)", 14, y, 2)
	y += 26
	var bw := 112
	var bh := 120
	var bfy := 114
	x = linha(pr, d.entrance, 14, y, 2, bw, bh, bfy, Vector2i(64, 130), 4)
	y += bh * 2 + 8
	linha(pr, d.stool_drop, 14, y, 2, bw, bh, bfy, Vector2i(64, 130), 4)
	y += bh * 2 + 8
	linha(pr, d.robe_off, 14, y, 2, bw, bh, bfy, Vector2i(64, 130), 4)
	y += bh * 2 + 12
	titulo(pr, "5. DE JOELHO NA CORDA (7 Q., PICO 3; A TOALHA DO HERMES CHEGA NO 4) - A CORDA SÓ EXISTE NA PRANCHA, A %d PX DO PÉ" % -ROPE_Y, 14, y, 2)
	y += 26
	linha(pr, d.knee_rope, 14, y, 2, bw, bh, bfy, Vector2i(64, 130), 4, func(bg: Image) -> void:
		cordas(bg, bfy + ROPE_Y, 0, bw))
	y += bh * 2 + 12
	titulo(pr, "6. SEU HERMES: PARADO NO CANTO (4 Q. LOOP) | JOGA A TOALHA (5 Q., PICO 2) | ADEREÇOS 4X: BANQUINHO, TOALHA VOANDO", 14, y, 2)
	y += 26
	x = linha(pr, d.hermes_idle, 14, y, 2, 80, bh, bfy, Vector2i(64, 130), 4)
	x = linha(pr, d.hermes_towel, x + 16, y, 2, 80, bh, bfy, Vector2i(64, 130), 4)
	var bq: Image = P.scaled(cartao(d.stool[0], 9, 17, 26, 24, 20), 4)
	blit(pr, bq, x + 16, y)
	var tx := x + 16 + bq.get_width() + 8
	for t in d.towel_fly:
		var tc: Image = P.scaled(cartao(t, 7, 10, 20, 16, 13), 4)
		blit(pr, tc, tx, y)
		tx += tc.get_width() + 6
	y += bh * 2 + 14
	# 7. zoom de acabamento
	titulo(pr, "7. ACABAMENTO AMPLIADO (6X): CADEADO, PIÃO, MARÉ E BENTO EM GUARDA", 14, y, 2)
	y += 26
	x = 14
	var zh := 0
	for oid in ["opp_mun_1", "opp_mun_2", "opp_mun_3", "opp_mun_champ"]:
		var f: Image = sheet_of(oid, "idle")[0]
		var bb := bbox(f).grow(2)
		var zz := painel(bb.size.x, bb.size.y)
		zz.blend_rect(f, bb, Vector2i.ZERO)
		var z6: Image = P.scaled(zz, 6)
		blit(pr, z6, x, y)
		x += z6.get_width() + 14
		zh = maxi(zh, z6.get_height())
	y += zh + 14
	# 8. na arena mundial
	titulo(pr, "8. NA ARENA MUNDIAL (3X): LUTADOR X BENTO COM SEU HERMES E O BANQUINHO NO CANTO | LUTADOR X MARÉ", 14, y, 2)
	y += 26
	var hb: Image = d.hermes_idle[0]
	var a1 := arena(sheet_of("opp_mun_champ", "idle")[0], 112, Vector2i(56, 98), [[hb, 420 - 64, 318 - 6 - 130], [d.stool[0], 396, 318 - 6 - 17]])
	var c1: Image = P.scaled(a1.get_region(Rect2i(200, 180, 280, 150)), 3)
	blit(pr, c1, 14, y)
	var a2 := arena(sheet_of("opp_mun_3", "idle")[0], 112, Vector2i(56, 98))
	var c2: Image = P.scaled(a2.get_region(Rect2i(200, 180, 280, 150)), 3)
	blit(pr, c2, 14 + c1.get_width() + 12, y)
	y += c1.get_height() + 14
	# 9. notas
	titulo(pr, "9. QUEM É CADA UM", 14, y, 2)
	y += 26
	var notas := [
		"O CADEADO (CÁSSIO TRINCO, RÁPIDO, FECHA O BOXE): CHAVEIRO DE RUA, SECO E ALTO, NA PONTA DOS PÉS, GUARDA FECHADA COM AS LUVAS COLADAS NAS BOCHECHAS. CABELO PRETO RENTE COM ENTRADAS, BIGODE GROSSO, UMA CHAVE DE LATÃO DE BRINCO; O CADEADO DE LATÃO NO PEITO NUMA CORRENTE GROSSA, CALÇÃO CINZA-AÇO COM O CÓS DE LATÃO E A FECHADURA NA COXA, MOLHO DE CHAVES NO CÓS, BOTA ALTA PRETA COM CADARÇO DE LATÃO, LUVAS CINZA-AÇO. ASSINATURA: JUNTA AS LUVAS NA FRENTE DO ROSTO (TRANCOU), ESPIA E TRANCA DE NOVO.",
		"O PIÃO (BARTOLOMEU EIXO, RESISTENTE, FECHA O JIU-JITSU): BAIXO E LARGO, BASE BAIXA E ABERTA. CABEÇA RASPADA COM O TUFO EM PONTA NO ALTO (A PONTA DO PIÃO), BARBA PRETA CHEIA, ORELHA DE COUVE-FLOR. QUIMONO VERMELHO DE TRAMA GROSSA COM A LAPELA CLARA E AS FAIXAS DO PIÃO (AMARELA E VERDE) NA BARRA DAS MANGAS E DA CALÇA, FAIXA PRETA COM A PONTEIRA VERMELHA, DESCALÇO. ASSINATURA: GIRA COM OS BRAÇOS ABERTOS E ATERRISSA NA OUTRA BASE, LEVANTANDO POEIRA.",
		"A MARÉ (MARISOL MARÉ, FORTE, FECHA O MUAY THAI): ALTA, OMBRO DE REMADORA, PERNA COMPRIDA. TRANÇA LONGA COM O BÚZIO NA PONTA (BALANÇA NO RITMO), ARGOLA DOURADA, TOP AZUL-MARINHO, CALÇÃO DE MUAY THAI LARGO AZUL-CLARO COM A ONDA BRANCA NA BARRA E O CÓS DOURADO ALTO, BRAÇADEIRAS DE CORDA DE REDE, TORNOZELEIRA, DESCALÇA. ASSINATURA: RECUA DESLIZANDO (A MARÉ BAIXA) E VOLTA (A MARÉ SOBE).",
		"BENTO ARRIMO (CAMPEÃO): O VISUAL V3 APROVADO, SEM MUDAR O DESENHO. GUARDA = O MURO INCLINADO DA AMOSTRA; ASSINATURA 'NÃO CAIU': RECEBE O SOCO, A CABEÇA VIRA 1 QUADRO E OS PÉS NÃO SAEM DO LUGAR. VITÓRIA SEM PULO: TOCA A FITA NA SOBRANCELHA (O CUMPRIMENTO DO CAIS). FORA DA LUTA: ENTRADA COM ROUPÃO FRÁGIL, TOALHA E BANQUINHO; LARGA O BANQUINHO; TIRA O ROUPÃO; DE JOELHO NA CORDA, A TOALHA DO HERMES NO OMBRO, E LEVANTA.",
		"SEU HERMES: O MESMO DA AMOSTRA APROVADA (BONÉ DO SINDICATO, PALITO, SUSPENSÓRIO, CRONÔMETRO, BALDE E ESPONJA), AGORA PARADO NO CANTO (RESPIRA, MEXE O PALITO) E JOGANDO A TOALHA NO OMBRO DO BENTO.",
		"CONTRATO: AS 9 AÇÕES DO RIG, AS 16 REAÇÕES DE SEMPRE, O IDLE PRÓPRIO E A ASSINATURA DE CADA UM, NO QUADRO 112X104 / PIVÔ 56,98, MÃOS E HIT_POINT NA REGRA DOS OUTROS ADVERSÁRIOS (MÃOS DO JOGADOR X ESCALA, ESPELHADAS). AS FOLHAS FORA DA LUTA SÃO 128X136 / PIVÔ 64,130, COMO A ENTRADA DO AÇOUGUEIRO.",
		"AINDA PEDE PIXEL ARTIST HUMANO: OS ROSTOS EM 1X (CADA PIXEL CONTA), O GIRO DO PIÃO (O RIG SÓ TEM VISTA DE PERFIL: É UMA TROCA DE BASE COM POEIRA, NÃO UM GIRO DE COSTAS), O PANO SOLTO (ROUPÃO CAINDO, TOALHA NO AR) E AS QUEDAS NO CHÃO (A BOTINA DO BENTO ENCOSTA NA BORDA DO QUADRO NAS POSES DEITADAS, COMO NO AÇOUGUEIRO).",
	]
	for n in notas:
		y = _wrap(pr, n, 14, y, W - 40, 2)
		y += 8
	var fin: Image = pr.get_region(Rect2i(0, 0, W, y + 10))
	fin.save_png(path)
	print("prancha: ", path, " ", fin.get_size())

var jsonm := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUT = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	R = OS.get_environment("FIGHTCLICKER_ROOT") if OS.get_environment("FIGHTCLICKER_ROOT") != "" else "E:/Fightclicker/"
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	M = load(base + "/mundial_lib.gd").new(L, P, R)
	var d := {"entrance": entrada(), "stool_drop": larga(), "robe_off": roupao(), "knee_rope": joelho(),
		"hermes_idle": hermes_parado(), "hermes_towel": hermes_toalha(), "stool": [banco_prop()], "towel_fly": toalha_voa()}
	# conferência: nenhuma cor-chave pode sobrar
	for k in d:
		for im in d[k]:
			for yy in (im as Image).get_height():
				for xx in (im as Image).get_width():
					var c: String = M.cn((im as Image).get_pixel(xx, yy))
					if (im as Image).get_pixel(xx, yy).a > 0.0 and c in ["f0", "f1", "f2", "p0", "p1", "p2", "k_lap"]:
						print("AVISO %s: cor-chave %s em %d,%d" % [k, c, xx, yy])
	jsonm = JSON.parse_string(FileAccess.get_file_as_string(OUT + "fase9b_mundial.json"))
	var dirp := OUT + "opponents/%s/" % OID
	DirAccess.make_dir_recursive_absolute(dirp)
	for kind0 in d:
		var kind: String = kind0
		var id := "%s_%s" % [OID, kind]
		var mk := kind
		var piv := [int(TPIV.x), int(TPIV.y)]
		if kind == "stool":
			mk = "stool_prop"
			piv = [9, 17]
		elif kind == "towel_fly":
			piv = [7, 5]
		sheet(d[kind]).save_png(dirp + id + ".png")
		var fs: Vector2i = (d[kind][0] as Image).get_size()
		jsonm.sprites[id] = entrada_manifest(mk, (d[kind] as Array).size(), fs.x, fs.y, piv)
		jsonm.by_data_id[OID].actions[mk] = id
	jsonm.by_data_id[OID]["corner"] = {"actions": {"idle": OID + "_hermes_idle", "towel": OID + "_hermes_towel"}, "name_hint": "Seu Hermes",
		"_nota": "Fase 9b: o treinador do Bento no canto dele (figurante, só apresentação)."}
	var f := FileAccess.open(OUT + "fase9b_mundial.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(jsonm, "\t"))
	f.close()
	for k in ["entrance", "knee_rope", "hermes_idle"]:
		var bb := bbox(d[k][0])
		print("%s: altura %d px, x %d..%d" % [k, int(TPIV.y) - bb.position.y + 1, bb.position.x, bb.end.x - 1])
	if args.size() > 1:
		prancha(args[1], d)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	quit()
