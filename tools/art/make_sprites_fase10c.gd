extends SceneTree
## Fase 10c1 (Artista de Personagens): as FOLHAS FINAIS do VISITANTE (night_final; arquivos night_w4_*), chefe final da
## lenda do Gato Preto, no padrão do night_w3 (Cornélio): as 9 ações do rig, as 17 reações que o jogo espera dos lutadores da
## chave, as folhas do storyboard (boing, mascara, arruma, murcha, desce, gravata_aceno, senta_mascara, sobe), o K.O. com o
## rosto verde, a camada da MÁSCARA SOLTA (objeto próprio, sai do quadro no K.O.), o retrato e a silhueta do Dossiê.
## Corpo: tools/art/viloes10c_lib.gd (o da amostra aprovada). Poses: tools/art/poses_10c.json (gerado por poses_10c.py).
##
## Rodar a partir de uma pasta com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10c.gd -- <repo> <saida> [prancha.png]
## Grava <saida>/opponents/night_w4/*.png, <saida>/opponents/portrait_night_w4*.png e <saida>/fase10c_viloes.json.
## QUADRO (design §12): corpo 128x136, pivô (64,130) (desenhado em 63,130 virado para a direita e espelhado), como o
## Cornélio; a máscara solta é a folha night_w4_mascara_solta (20x20, 4 quadros), posta pela tela.

const OPP := "night_w4"
const FW := 128
const FH := 136
const DPIV := Vector2(63, 130)
const FPIV := [64, 130]
const MW := 20
const MH := 20

var R := ""
var OUT := ""
var L
var P
var VC
var POSES := {}
var REG := {}
var BY := {}
var report := []
var FR := {}

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ poses
const VEC := ["hip", "top", "head", "sf", "sb", "hf", "hb", "toef", "toeb", "kf", "kb", "pf", "pb", "hat_off", "hat_pos",
	"mask_off", "ef", "eb"]
const FLT := ["hrot", "hat_rot", "mask_rot"]

func _vec(a) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))

func _ease(t: float, e: String) -> float:
	match e:
		"lin":
			return t
		"in":
			return t * t
		"out":
			return 1.0 - (1.0 - t) * (1.0 - t)
		"step":
			return 0.0
	return t * t * (3.0 - 2.0 * t)

## Pose do quadro i: interpola os quadros-chave (vetores e números; o resto vem da chave de antes).
func pose_at(a: Dictionary, i: int) -> Dictionary:
	var keys: Array = a.keys
	var k0: Dictionary = keys[0]
	for k in keys:
		if int(k.at) <= i:
			k0 = k
	var k1: Dictionary = k0
	for k in keys:
		if int(k.at) > i:
			k1 = k
			break
	var t := 0.0
	if k1 != k0:
		var span := float(int(k1.at) - int(k0.at))
		var hold := float(k0.get("hold", 0))
		t = clampf((float(i - int(k0.at)) - hold) / maxf(span - hold, 1.0), 0.0, 1.0)
		t = _ease(t, str(k1.get("ease", "inout")))
	var p := {}
	for kk in k0:
		if kk in ["at", "ease", "hold", "_hr"]:
			continue
		var v0 = k0[kk]
		var v1 = k1.get(kk, v0)
		if kk in VEC:
			p[kk] = _vec(v0).lerp(_vec(v1), t)
		elif kk in FLT:
			p[kk] = lerpf(float(v0), float(v1), t)
		else:
			p[kk] = v0
	# o chapéu: se uma chave voa e a outra está na cabeça, fica o modo da chave de antes (sem misturar posições)
	if str(k0.get("hat", "head")) != str(k1.get("hat", "head")):
		p["hat_pos"] = _vec(k0.get("hat_pos", [0, 0]))
		p["hat_off"] = _vec(k0.get("hat_off", [0, 0]))
	p["rings"] = int(k0.get("rings", 0))
	return p

func flip(im: Image) -> Image:
	var o: Image = im.duplicate()
	o.flip_x()
	return o

func rel(v: Vector2) -> Array:
	return [-roundf(v.x), roundf(v.y)]

func check_borda(im: Image, id: String, i: int) -> void:
	var w := im.get_width()
	var h := im.get_height()
	for x in w:
		if im.get_pixel(x, 0).a > 0.0:
			report.append("AVISO %s[%d]: encosta na borda de cima" % [id, i])
			return
	for y in h:
		if im.get_pixel(0, y).a > 0.0 or im.get_pixel(w - 1, y).a > 0.0:
			report.append("AVISO %s[%d]: encosta na borda lateral (y %d)" % [id, i, y])
			return

func gerar(nome: String) -> void:
	var a: Dictionary = POSES[nome]
	var frames := []
	var hands := []
	var heads := []
	var bellies := []
	var masks := []
	for i in int(a.n):
		var p := pose_at(a, i)
		var im := flip(VC.visitante(p.duplicate(true), "%s[%d]" % [nome, i]))
		check_borda(im, nome, i)
		frames.append(im)
		hands.append({"hand_front": rel(p.hf), "hand_back": rel(p.hb)})
		heads.append(rel(VC.last.get("hd", Vector2.ZERO)))
		bellies.append(rel(VC.last.belly) if VC.last.has("belly") else [])
		masks.append(rel(VC.last.mask) if VC.last.has("mask") else [])
	FR[nome] = {"frames": frames, "hands": hands, "heads": heads, "bellies": bellies, "masks": masks}

func salvar(nome: String) -> void:
	var a: Dictionary = POSES[nome]
	var f: Dictionary = FR[nome]
	var acao: String = a.get("action", nome)
	var sid := OPP + "_" + acao
	var dir := OUT + "opponents/night_w4/"
	DirAccess.make_dir_recursive_absolute(dir)
	var e := {"action": acao, "facing": "esquerda", "fps": float(a.fps), "frames": int(a.n), "loop": bool(a.get("loop", false)),
		"hands": f.hands, "frame_size": [FW, FH], "pivot": FPIV, "note": NOTA + " " + str(a.get("_ideia", ""))}
	for k in ["hit_frame", "ground_frame", "hold_last", "peak_frame"]:
		if a.has(k):
			e[k] = a[k]
	if a.has("hit_frame"):
		var hfi := int(a.hit_frame)
		var on := str(a.get("hit_on", "hand"))
		e["hit_point"] = (f.hands[hfi] as Dictionary).hand_back if on == "hand_back" else (f.hands[hfi] as Dictionary).hand_front
		e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
	if a.has("mask_off_frame"):
		var mi := int(a.mask_off_frame)
		e["mask_off_frame"] = mi
		e["mask_at"] = f.heads[mi - 1] if mi > 0 else f.heads[0]
		e["mask_note"] = "A MÁSCARA SAI NESTE QUADRO: do mask_off_frame em diante o rosto é VERDE (sem máscara). A tela solta a camada night_w4_mascara_solta em mask_at (o centro da cabeça no quadro de antes, relativo ao pivô, já virado) e faz o arco de ~24 px para trás (para a direita da tela) até o chão; o último quadro dela é a máscara caída."
	if nome in ["boing", "hit_body"]:
		e["belly_at"] = f.bellies
		e["belly_note"] = "Por quadro: o centro da onda na barriga (onde o soco quica), relativo ao pivô, já virado; [] = sem onda. Bom lugar para o BOING! e o fx do impacto."
	if nome == "senta_mascara":
		e["mask_hand_at"] = f.masks
		e["mask_note"] = "Quadro 0: a máscara está NA MÃO (mask_hand_at = o centro dela, relativo ao pivô): a camada night_w4_mascara_solta caída tem de sumir aqui. Quadro 1: a máscara está na cabeça, torta."
	e["head_at"] = f.heads
	e["file"] = "res://assets/sprites/opponents/night_w4/%s.png" % sid
	P.strip(f.frames).save_png(dir + sid + ".png")
	REG[sid] = e

const NOTA := "O Visitante (night_final, chefe final da lenda do Gato Preto, 10c1; amostra B aprovada pelo dono na 10b): um ser de fora numa fantasia de borracha de 'terráqueo' mal feita, comprido e magro demais, pescoço com as dobras da borracha, máscara de sorriso fixo com o olho vazado (o brilho verde lá dentro), bigode de cabeça para baixo, zíper na nuca, chapéu de feltro com a ANTENA furando a copa, camisa social de manga curta com gravata vermelha, calção xadrez com fivela, meia social, sapato de verniz, luvas de borracha de 3 dedos. Por baixo: pele verde-limo e o olho redondo amarelo. Corpo em tools/art/viloes10c_lib.gd, poses em tools/art/poses_10c.py, folhas em tools/art/make_sprites_fase10c.gd. head_at = o centro da cabeça por quadro (relativo ao pivô, já virado)."

# ================================================================================================ a máscara solta
func mascara_solta() -> void:
	var frames := []
	for i in 4:
		frames.append(flip(VC.mascara_quadro(i)))
	FR["mascara_solta"] = {"frames": frames}
	var sid := OPP + "_mascara_solta"
	P.strip(frames).save_png(OUT + "opponents/night_w4/" + sid + ".png")
	REG[sid] = {"file": "res://assets/sprites/opponents/night_w4/%s.png" % sid, "facing": "esquerda", "fps": 12.0, "frames": 4,
		"loop": false, "frame_size": [MW, MH], "pivot": [MW - 1 - 10, 10], "floor_frame": 3, "floor_y": 6,
		"note": "Fase 10c1 (Artista de Personagens): A MÁSCARA SOLTA do Visitante (objeto/camada própria, design §12): a cabeça de borracha VAZIA (o mesmo cabelo pintado, o sorriso e o bigode da máscara; o buraco do olho agora é fundo, a boca da máscara aberta embaixo). 0-2 = girando no ar (giros de 90 graus, limpos), em loop enquanto voa; 3 = caída de cara para cima, murcha, no chão. Pivô = o centro do quadro; no quadro 3 a base dela fica em y +6 do pivô (floor_y): para pousar, ponha o pivô 6 px acima do chão. Arco do K.O.: sai do mask_at da folha do K.O., ~24 px para trás e para cima, e cai ao lado do corpo. Some no quadro 0 do senta_mascara (ele pega)."}

# ================================================================================================ retratos
func retrato() -> void:
	var p := pose_at(POSES["idle"], 0)
	var fr: Image = VC.visitante(p.duplicate(true), "retrato")
	var hd: Vector2 = VC.last.get("hd", Vector2(5, -89))
	var hc := DPIV + hd + V(1, -5)
	var crop: Image = flip(fr.get_region(Rect2i(int(hc.x) - 15, int(hc.y) - 15, 32, 32)))
	var bg := _fundo_retrato()
	bg.blend_rect(crop, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	var nrm := bg
	# 32x32 virado para a DIREITA (como os outros retratos): o recorte já espelhado de volta
	nrm = flip(bg)
	nrm.save_png(OUT + "opponents/portrait_night_w4.png")
	# silhueta: escura com o contorno de cima e UMA pista: a ANTENA com a bolinha verde acesa
	var sil := _fundo_retrato()
	var sl: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			var c := crop.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var nm: String = VC.cn(c)
			if nm in ["gr1", "gr2", "gr3", "y2"] and y < 9:
				sl.set_pixel(x, y, c)
			else:
				var te := y == 0 or crop.get_pixel(x, y - 1).a < 0.5
				sl.set_pixel(x, y, L.col("d2" if te else "ink"))
	sil.blend_rect(sl, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	sil = flip(sil)
	sil.save_png(OUT + "opponents/portrait_night_w4_silhouette.png")
	REG["portrait_night_w4"] = {"facing": "direita", "file": "res://assets/sprites/opponents/portrait_night_w4.png", "fps": 0.0,
		"frame_size": [32, 32], "frames": 1, "pivot": [0, 0],
		"note": "Retrato 32x32 (recorte do próprio sprite de luta), virado para a DIREITA (no HUD o adversário usa flip_h). Serve também de retrato do Dossiê, da prévia e do cartão CAPÍTULO FINAL. " + NOTA}
	REG["portrait_night_w4_silhouette"] = {"file": "res://assets/sprites/opponents/portrait_night_w4_silhouette.png", "fps": 0.0,
		"frame_size": [32, 32], "frames": 1, "pivot": [0, 0],
		"note": "Fase 10c1 (Artista de Personagens): silhueta do Dossiê/cartão antes de vencer = o recorte do retrato pintado de escuro com o contorno em cima e UMA pista: a ANTENA com a bolinha verde acesa furando o chapéu ('o do chapéu com a antena')."}
	FR["retrato"] = {"normal": nrm, "sil": sil}

func _fundo_retrato() -> Image:
	var bg: Image = L.blank(32, 32)
	L.R(bg, 0, 0, 32, 32, "d1")
	L.dither(bg, 0, 18, 32, 6, "b0")
	L.R(bg, 0, 24, 32, 8, "b0")
	L.dither(bg, 0, 28, 32, 4, "b1", 1)
	return bg

# ================================================================================================ registro
func registro() -> void:
	var acoes := {}
	for nome in POSES:
		var a: Dictionary = POSES[nome]
		var acao: String = a.get("action", nome)
		acoes[acao] = OPP + "_" + acao
	acoes["signature"] = OPP + "_boing"
	BY["night_final"] = {"actions": acoes, "color": "gr1", "facing": "esquerda", "name_hint": "O Visitante",
		"portrait": "portrait_night_w4", "portrait_frame": "ui_portrait_frame_gold", "portrait_silhouette": "portrait_night_w4_silhouette",
		"mask_layer": OPP + "_mascara_solta", "pos": [346, 318], "profile": "RESISTENTE", "scale": 1.3,
		"_nota": "Fase 10c1 (Artista de Personagens). Quadro 128x136, pivô (64,130), como o Cornélio (design §12); 112 px com a antena. Folhas do storyboard: boing (BOING! e ESCORREGOU!; signature), mascara (a máscara escorrega, 1 vez por luta), arruma, murcha (opcional), desce, gravata_aceno (entrada, derrota do jogador, topo da escada), senta_mascara e sobe (a ida embora). K.O. (ko, ko_back, ko_knees): mask_off_frame/mask_at dizem quando a máscara sai e de onde a camada mascara_solta (mask_layer) voa; daí em diante o rosto é verde. head_at = o centro da cabeça por quadro. Poses em tools/art/poses_10c.py; corpo em tools/art/viloes10c_lib.gd; folhas em tools/art/make_sprites_fase10c.gd. NÃO registrado no manifest (quem registra é o UI/UX)."}
	var f := FileAccess.open(OUT + "fase10c_viloes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"sprites": REG, "by_data_id": BY}, "\t"))
	f.close()

# ================================================================================================ prancha
func painel(w: int, h: int, c := "b0") -> Image:
	var im: Image = L.blank(w, h)
	im.fill(L.col(c))
	return im

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.3:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	if x1 < 0:
		return Rect2i(0, 0, 1, 1)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

## Uma fileira da folha: cada quadro recortado pela caixa comum, sobre o fundo com o chão, k vezes.
func fileira(im: Image, frames: Array, x: int, y: int, k: int, nome: String, info: String, pico := -1) -> int:
	var bb := Rect2i()
	for i in frames.size():
		var b := bbox(frames[i])
		bb = b if i == 0 else bb.merge(b)
	bb = bb.grow(3)
	bb.size.y = maxi(bb.size.y, int(FPIV[1]) + 3 - bb.position.y)
	L.text(im, nome, x, y, "y1", 2, "ink")
	L.text(im, info, x, y + 22, "g3", 1, "ink")
	var xx := x + 250
	for i in frames.size():
		var card := painel(bb.size.x, bb.size.y)
		var fl: int = int(FPIV[1]) - bb.position.y
		L.R(card, 0, fl + 1, bb.size.x, bb.size.y - fl - 1, "d1")
		L.R(card, 0, fl + 1, bb.size.x, 1, "r1")
		card.blend_rect(frames[i], bb, Vector2i.ZERO)
		var s: Image = P.scaled(card, k)
		if i == pico:
			L.R(im, xx - 2, y - 2, s.get_width() + 4, s.get_height() + 4, "y1")
		blit(im, s, xx, y)
		L.text(im, str(i), xx + 3, y + 3, "white", 1, "ink")
		xx += s.get_width() + 4
	return y + bb.size.y * k + 14

func vulto_idle() -> Image:
	var vul: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_body.png").get_region(Rect2i(0, 0, 112, 104))
	vul.blend_rect(P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_head_short.png").get_region(Rect2i(0, 0, 112, 104)), Rect2i(0, 0, 112, 104), Vector2i.ZERO)
	return vul

func prancha(path: String) -> void:
	var W := 2400
	var H := 14000
	var im := painel(W, H, "d1")
	L.text(im, "10C1 - FOLHAS FINAIS DO VISITANTE (NIGHT_FINAL, ARQUIVOS NIGHT_W4_*), CHEFE FINAL DA LENDA - 2X", 14, 10, "y1", 3, "ink")
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_sprites_fase10c.gd + viloes10c_lib.gd + poses_10c.py; corpo = o da amostra B aprovada, make_amostra_fase10b.gd). QUADRO 128X136 PIVÔ 64,130. VIRADO PARA A ESQUERDA COMO NO JOGO. LINHA VERMELHA = CHÃO. MOLDURA AMARELA = QUADRO DE PICO / CONTATO / MÁSCARA SAI.", 14, 42, "g3", 1, "ink")
	var y := 64
	# antes / depois primeiro (é o que o dono olha)
	L.text(im, "ANTES (AMOSTRA B APROVADA, 10B) X DEPOIS (FOLHA FINAL): GUARDA, BOING!, MÁSCARA ESCORREGOU. EM 1X E 3X", 14, y, "y1", 2, "ink")
	y += 26
	var depois := [FR["idle"].frames[0], FR["boing"].frames[0], FR["mascara"].frames[0]]
	var antes := []
	if AMOSTRA.size() == 3:
		antes = AMOSTRA
	var xx := 14
	for lado in 2:
		var lista: Array = antes if lado == 0 else depois
		L.text(im, "ANTES (AMOSTRA)" if lado == 0 else "DEPOIS (FOLHA)", xx, y, "white", 2, "ink")
		var x2 := xx
		for fr in lista:
			var card := painel(FW, FH)
			L.R(card, 0, int(FPIV[1]) + 1, FW, FH - int(FPIV[1]) - 1, "d1")
			blit(card, fr, 0, 0)
			blit(im, card, x2, y + 24)
			blit(im, P.scaled(card, 3), x2 - 0, y + 24 + FH + 8)
			x2 += FW * 3 + 8
		xx += 3 * (FW * 3 + 8) + 40
	y += 24 + FH + 8 + FH * 3 + 20
	for nome in POSES:
		var a: Dictionary = POSES[nome]
		var pico := int(a.get("hit_frame", a.get("peak_frame", a.get("mask_off_frame", -1))))
		var info := "%d Q. %.1f FPS%s%s%s%s" % [int(a.n), float(a.fps), " LOOP" if a.get("loop", false) else "",
			(" HIT %d" % int(a.hit_frame)) if a.has("hit_frame") else "", (" CHÃO %d" % int(a.ground_frame)) if a.has("ground_frame") else "",
			(" MÁSCARA SAI %d" % int(a.mask_off_frame)) if a.has("mask_off_frame") else ""]
		y = fileira(im, FR[nome].frames, 14, y, 2, OPP + "_" + str(a.get("action", nome)), info, pico)
	# a máscara solta
	L.text(im, "NIGHT_W4_MASCARA_SOLTA (20X20, 4 Q.: 0-2 GIRANDO, 3 CAÍDA) EM 1X E 4X", 14, y, "y1", 2, "ink")
	y += 26
	var mx := 14
	for i in 4:
		var c := painel(MW, MH)
		blit(c, FR["mascara_solta"].frames[i], 0, 0)
		blit(im, c, mx, y)
		blit(im, P.scaled(c, 4), mx + 26, y)
		mx += 26 + MW * 4 + 16
	y += MH * 4 + 16
	# 1x no chão, com o vulto e o Cornélio
	L.text(im, "EM 1X NO MESMO CHÃO: O VULTO / O CORNÉLIO / O VISITANTE (GUARDA, JAB, BOING!, MÁSCARA, ARRUMA, ACENO, K.O. FINAL, SENTA)", 14, y, "y1", 2, "ink")
	y += 26
	var chao := painel(1300, 150)
	L.R(chao, 0, 136, 1300, 14, "d1")
	blit(chao, vulto_idle(), 10, 136 - 98)
	var cor: Image = P.load_png(R + "assets/sprites/opponents/night_w3/night_w3_idle.png").get_region(Rect2i(0, 0, 128, 136))
	blit(chao, cor, 110, 136 - 130)
	var cx := 230
	for pr in [["idle", 0], ["jab", 1], ["boing", 0], ["mascara", 0], ["arruma", 0], ["gravata_aceno", 1], ["ko", 4], ["senta_mascara", 1]]:
		blit(chao, FR[pr[0]].frames[pr[1]], cx, 136 - 130)
		cx += 130
	blit(im, chao, 14, y)
	blit(im, P.scaled(chao.get_region(Rect2i(0, 0, 760, 150)), 2), 14, y + 160)
	y += 160 + 300 + 16
	# o momento da borracha em sequência (como a tela toca: boing 0,15 s -> mascara 0,45 s -> arruma 0,2 s -> guarda)
	L.text(im, "O MOMENTO DA BORRACHA (1º ACERTO, 0,8 S): BOING 0 -> BOING 1 -> MÁSCARA -> ARRUMA -> GUARDA. E O K.O.: KO 0..4 (A MÁSCARA SAI NO 1). 3X", 14, y, "y1", 2, "ink")
	y += 26
	var seq := [FR["boing"].frames[0], FR["boing"].frames[1], FR["mascara"].frames[0], FR["arruma"].frames[0], FR["idle"].frames[0]]
	y = fileira(im, seq, 14, y, 3, "BORRACHA", "SEQUÊNCIA")
	y = fileira(im, FR["ko"].frames, 14, y, 3, "K.O.", "SEQUÊNCIA")
	# retratos
	L.text(im, "RETRATO E SILHUETA DO DOSSIÊ (32X32, 1X E 4X)", 14, y, "y1", 2, "ink")
	y += 26
	var rt: Dictionary = FR["retrato"]
	blit(im, rt.normal, 14, y)
	blit(im, rt.sil, 54, y)
	blit(im, P.scaled(rt.normal, 4), 100, y)
	blit(im, P.scaled(rt.sil, 4), 240, y)
	y += 140
	for n in NOTAS:
		L.text(im, n, 14, y, "white", 1, "ink")
		y += 14
	im.get_region(Rect2i(0, 0, W, y + 10)).save_png(path)

const NOTAS := [
	"O QUE ENTROU: AS 9 AÇÕES DO RIG E AS 17 REAÇÕES DOS LUTADORES DA CHAVE (MESMOS NOMES, QUADROS E FPS DO NIGHT_W3) E AS 8 FOLHAS DO STORYBOARD (BOING, MASCARA, ARRUMA, MURCHA, DESCE, GRAVATA_ACENO, SENTA_MASCARA, SOBE), A MÁSCARA SOLTA EM CAMADA, O RETRATO E A SILHUETA.",
	"CORPO = O DA AMOSTRA APROVADA SEM MUDAR UM PIXEL NA GUARDA (MESMA LIB, MESMAS MEDIDAS). NOVO: 4 CABEÇAS NO MESMO ENCAIXE (MÁSCARA / ESCORREGOU / TORTA / ROSTO VERDE, COM O ROSTO ZONZO), A ANTENA PRESA NA CABEÇA (FICA QUANDO O CHAPÉU PULA OU CAI), O CHAPÉU QUE VOA E CAI, A BARRIGA EM ONDA.",
	"A MÁSCARA NUNCA MUDA DE EXPRESSÃO (O SORRISO PINTADO É A PIADA): QUEM MOSTRA DOR É O CORPO E O CHAPÉU. NO K.O. A MÁSCARA SAI NO MASK_OFF_FRAME E A TELA SOLTA A CAMADA MASCARA_SOLTA EM MASK_AT.",
]
var AMOSTRA: Array = []

## Os 3 quadros da amostra aprovada (refeitos pela mesma conta da amostra: guarda, quica, máscara), para o antes/depois.
func amostra() -> void:
	var g := pose_at(POSES["idle"], 0)
	g["hf"] = V(24, -70)
	g["hb"] = V(16, -78)
	g["top"] = V(1, -71)
	g["hip"] = V(0, -44)
	g["head"] = V(5, -89)
	g["sf"] = V(3, -68)
	g["sb"] = V(-2, -69)
	g["hrot"] = 0.0
	AMOSTRA.append(flip(VC.visitante(g, "amostra guarda")))
	var q := g.duplicate(true)
	for kv in [["hip", V(-3, -44)], ["top", V(-7, -70)], ["head", V(-4, -88)], ["hf", V(10, -99)], ["hb", V(-12, -93)],
			["pf", V(-1, 0)], ["pb", V(-1, 0.2)], ["hat_off", V(1, -7)], ["toef", V(15, -1)], ["toeb", V(-8, -1)]]:
		q[kv[0]] = kv[1]
	q.erase("sf")
	q.erase("sb")
	q["hrot"] = -6.0
	q["hat_rot"] = 16.0
	q["gkb"] = "up"
	q["gkf"] = "up"
	q["shoeb"] = "ball"
	AMOSTRA.append(flip(VC.visitante(q, "amostra quica")))
	var s := g.duplicate(true)
	for kv in [["hip", V(-2, -44)], ["top", V(-5, -70)], ["head", V(-3, -88)], ["hf", V(-8, -79)], ["hb", V(16, -58)],
			["pf", V(1.0, 0.3)], ["pb", V(0.2, 1.0)], ["hat_off", V(-3, -2)], ["toef", V(13, -1)], ["toeb", V(-9, -1)]]:
		s[kv[0]] = kv[1]
	s.erase("sf")
	s.erase("sb")
	s["hrot"] = -14.0
	s["hat_rot"] = -18.0
	s["head_mode"] = "slip"
	s["shoef"] = "ball"
	AMOSTRA.append(flip(VC.visitante(s, "amostra mascara")))

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	OUT = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	VC = load(R + "tools/art/viloes10c_lib.gd").new(L, P, R)
	POSES = (JSON.parse_string(FileAccess.get_file_as_string(R + "tools/art/poses_10c.json")) as Dictionary).anims
	DirAccess.make_dir_recursive_absolute(OUT + "opponents/night_w4/")
	for nome in POSES:
		gerar(nome)
		salvar(nome)
	mascara_solta()
	retrato()
	registro()
	if args.size() > 2 and args[2] != "":
		amostra()
		prancha(args[2])
	for l in report:
		print(l)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok fim ", OUT)
	quit()
