extends SceneTree
## Fase 8b4 (Artista de Personagens): ENTRADA e o MOMENTO do campeão do Ringue da Lua, Dermeval Nogueira "O Açougueiro"
## (opp_ringue_campeao), em folha própria maior (128x136, pivô 64,130 = entre os pés, na sola; virado para a ESQUERDA
## como no jogo), e a prancha docs/arte/mockups/fase8b4_campeao.png.
## Rodar depois do modo "campeao" do make_sprites_elenco.gd (o último quadro do momento é o idle[0] da luta, colado no
## mesmo pivô: a troca para a folha de luta não pula). Rodar a partir de uma pasta com project.godot vazio:
##   godot --headless --path <tmp_proj> --script <repo>/tools/art/make_sprites_fase8b4.gd -- <out_campeao> [prancha.png]
## Lê <out>/opponents/... e <out>/fase8b4_campeao.json; grava <out>/opponents/opp_ringue_campeao/..._entrance.png e
## ..._transform.png e acrescenta as entradas no fase8b4_campeao.json (quem registra no manifest é manifest_8b4_campeao.py).
## Corpo: acougueiro_lib.gd. Arena da prancha: ringue_lua_lib.gd (só leitura). Padrão: skill padrao-personagem.
##   opp_ringue_campeao_entrance   2 q. loop 3 fps  anda devagar no lugar arrastando a corrente com o gancho de carne,
##                                                  o cutelo pendurado na mão; solta o bafo frio
##   opp_ringue_campeao_transform  8 q. 6 fps       O MOMENTO: 0 aceso, mais LONGE (30 px para trás dentro do quadro);
##                                                  1 a luz apaga (ele vira vulto escuro, só a viseira brilha) e as
##                                                  correntes começam a descer; 2 ele some, as correntes descem; 3 o
##                                                  brilho da viseira reaparece MAIS PERTO (no pivô); 4 o vulto inteiro
##                                                  ali; 5 a luz volta nele (peak_frame 5 = balão "hoje o expediente\né
##                                                  mais longo."); 6 solta a corrente e fecha a guarda, as correntes
##                                                  sobem; 7 = idle[0] da luta no mesmo pivô.
##   opp_ringue_campeao_chains     8 q. 6 fps       só as correntes descendo e balançando (camada atrás dele), para o "momento" na
##                                                  luta (design 8b4 §5: blackout na virada do round 1)

const TW := 128
const TH := 136
const TPIV := Vector2(64, 130)   # no arquivo (virado para a esquerda)
const DPIV := Vector2(63, 130)   # no desenho (virado para a direita; o espelho devolve 64,130)
const OID := "opp_ringue_campeao"
const LONGE := -30.0             # quadro 0-1: ele está 30 px mais longe do vulto (no desenho, para a esquerda). P2: era 18
var R := ""
var L
var P
var AL
var RL
var OUT := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func sheet(frames: Array) -> Image:
	var w: int = frames[0].get_width()
	var h: int = frames[0].get_height()
	var im: Image = L.blank(w * frames.size(), h)
	for i in frames.size():
		im.blend_rect(frames[i], Rect2i(0, 0, w, h), Vector2i(i * w, 0))
	return im

func frames_of(path: String, fw: int) -> Array:
	var im: Image = P.load_png(path)
	var out := []
	for i in im.get_width() / fw:
		out.append(im.get_region(Rect2i(i * fw, 0, fw, im.get_height())))
	return out

func flipped(im: Image) -> Image:
	var o: Image = im.duplicate()
	o.flip_x()
	return o

## idle[0] da luta (112x104, pivô 56,98, já virado) colado no quadro grande no mesmo pivô.
func fight_idle_big() -> Image:
	var f: Image = frames_of(OUT + "opponents/%s/%s_idle.png" % [OID, OID], 112)[0]
	var im: Image = L.blank(TW, TH)
	im.blend_rect(f, Rect2i(0, 0, 112, 104), Vector2i(int(TPIV.x) - 56, int(TPIV.y) - 98))
	return im

func bbox(im: Image) -> Rect2i:
	var r := Rect2i()
	var first := true
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.5:
				if first:
					r = Rect2i(x, y, 1, 1)
					first = false
				else:
					r = r.expand(Vector2i(x + 1, y + 1)).expand(Vector2i(x, y))
	return r

# ------------------------------------------------------------------------------------------------ poses (desenho, x 1)
## Andando devagar arrastando a corrente (a pose "entrada" da amostra aprovada): o cutelo pendurado na mão da frente,
## o gancho deitado no chão atrás dele.
const ANDA := {"hip": Vector2(-1, -41), "top": Vector2(5, -72), "head": Vector2(13, -78), "toef": Vector2(14, -1), "toeb": Vector2(-12, -1),
	"shoeb": "ball", "hf": Vector2(12, -44), "hb": Vector2(-7, -46), "gkf": "down", "gkb": "down", "pf": Vector2(1.0, 0.3), "pb": Vector2(-0.6, 0.5),
	"cut": "front", "cang": 173.0, "chain": "drag"}

func pose(base: Dictionary, o := {}, dx := 0.0) -> Dictionary:
	var p := base.duplicate(true)
	p.merge(o, true)
	if dx != 0.0:
		for k in ["hip", "top", "head", "toef", "toeb", "hf", "hb"]:
			if p.has(k):
				p[k] = (p[k] as Vector2) + Vector2(dx, 0)
	return p

func draw(p: Dictionary, tag: String) -> Image:
	var b: Dictionary = AL.build_k()
	AL.prep(OID, p, "momento", 0, Vector2i(TW, TH), DPIV)
	var im: Image = P.fight_frame(b, p, tag, Vector2i(TW, TH), DPIV)
	return AL.post(OID, im)

## A luz apagou: o corpo vira vulto (ink, com um fio de luz fria por cima), só a viseira embaçada aparece fraca e o
## brilho do olho fica aceso. k < 1 = vulto meio formado (pontilhado), para quando ele "aparece".
func escuro(im: Image, k := 1.0) -> Image:
	var o: Image = L.blank(im.get_width(), im.get_height())
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if k < 1.0 and AL.bayer(x, y) >= k:
				continue
			var nm: String = AL.cn(c)
			var col := "ink"
			if nm == "white" and _na_viseira(x, y):
				col = "white"
			elif nm in ["st2", "st3"] and _na_viseira(x, y):
				col = "st0"
			elif y == 0 or im.get_pixel(x, y - 1).a < 0.5:
				col = "d2"
			o.set_pixel(x, y, L.col(col))
	return o

var _visor := Rect2i()
func _na_viseira(x: int, y: int) -> bool:
	return _visor.has_point(Vector2i(x, y))

func marca_viseira() -> void:
	var hd: Vector2 = AL._hd
	_visor = Rect2i(int(hd.x) - 1, int(hd.y) - 3, 12, 10)

## Correntes de câmara fria descendo do alto do quadro com o gancho vazio na ponta. desce = 0..1 (comprimento), sw =
## balanço do gancho em px. Desenhadas ATRÁS dele. Posições no desenho (virado para a direita).
## P2 (P3): cada corrente balança como pêndulo com fase própria (fase = ângulo do ciclo, amp = px na ponta): a ponta
## anda mais que o alto e a corrente faz uma leve curva para o lado de onde veio (atraso do peso).
const CORRENTES := [[14, 96, 1.0, 0.0], [36, 70, -1.0, 1.9], [92, 84, 1.4, 3.6], [116, 60, -1.4, 5.1]]
func correntes(desce: float, fase: float, amp: float, dark: bool) -> Image:
	P.canvas(TW, TH)
	for c in CORRENTES:
		var x0: int = c[0]
		var y1 := int(float(c[1]) * desce)
		if y1 < 4:
			continue
		var sw: float = float(c[2]) * amp * sin(fase + float(c[3]))
		var s := int(round(sw))
		AL.corrente(V(x0, -2), V(x0 + s, y1), 0.0, 5, dark)
		AL.gancho(V(x0 + s - 1, y1 + 2), 6, false, dark)
	return P.finish()

## P2: QUADRO DE FOCO (a luz volta só nele). Luz de cima: as 2 primeiras camadas de cada superfície virada para cima
## clareiam um tom (touca, ombros, punhos, borda do avental) e uma poça de luz pontilhada se abre no chão em volta dos
## pés (atrás dele). Tudo no próprio quadro: a tela só precisa do véu escuro em volta.
func foco(im: Image) -> Image:
	var o: Image = im.duplicate()
	for x in TW:
		var n := 0
		var dentro := false
		for y in TH:
			var c := im.get_pixel(x, y)
			if c.a < 0.5:
				dentro = false
				n = 0
				continue
			if AL.cn(c) == "ink":
				dentro = true
				continue
			if dentro and n < 2:
				o.set_pixel(x, y, L.shade(c, 1))
				n += 1
	var cx := TPIV.x
	var cy := TPIV.y + 1.0
	for y in range(int(cy) - 6, int(cy) + 5):
		for x in range(int(cx) - 36, int(cx) + 37):
			if x < 0 or y < 0 or x >= TW or y >= TH or o.get_pixel(x, y).a > 0.5:
				continue
			var r := Vector2((x + 0.5 - cx) / 34.0, (y + 0.5 - cy) / 4.5).length()
			if r > 1.0:
				continue
			var bz: float = AL.bayer(x, y)
			var col = null
			if r < 0.45:
				col = "b3" if bz < 0.5 else "b2"
			elif r < 0.75:
				col = "b2" if bz < 0.55 else null
			elif bz < 0.25:
				col = "b1"
			if col != null:
				o.set_pixel(x, y, L.col(col))
	return o

func junta(fundo: Image, frente: Image) -> Image:
	var o: Image = fundo.duplicate()
	o.blend_rect(frente, Rect2i(0, 0, TW, TH), Vector2i.ZERO)
	return o

func momento() -> Dictionary:
	P.skip_head = true
	var e0 := draw(pose(ANDA, {"bafo": 0}), "K ent0")
	var e1 := draw(pose(ANDA, {"hip": V(-1, -40), "top": V(6, -71), "head": V(14, -77), "hf": V(13, -43), "toeb": V(-10, -1), "shoeb": "flat", "bafo": 2}), "K ent1")
	# 0-1: parado mais longe; 1 = a luz apaga
	var longe := draw(pose(ANDA, {"bafo": 1, "chain": "hang", "csw": 0.0}, LONGE), "K longe")
	var longe1 := draw(pose(ANDA, {"bafo": 1, "chain": "hang", "csw": 2.0}, LONGE), "K longe1")
	marca_viseira()
	var longe_esc := escuro(longe1)
	# 3-5: no pivô (mais perto), em pé de frente para o vulto, cutelo pendurado, corrente na mão
	var PERTO := pose(ANDA, {"hip": V(0, -41), "top": V(6, -72), "head": V(14, -79), "hrot": 8.0, "toef": V(17, -1), "toeb": V(-10, -1),
		"shoeb": "flat", "hf": V(15, -45), "hb": V(-6, -47), "bafo": 2})
	var perto := draw(PERTO, "K perto")
	marca_viseira()
	var perto_meio := escuro(perto, 0.45)
	var perto_esc := escuro(perto)
	var pico := draw(pose(PERTO, {"hrot": 14.0, "head": V(14, -78), "bafo": 3}), "K pico")
	# 6: solta a corrente (fica no chão) e sobe os punhos para a guarda; o cutelo volta ao cordão
	var solta := draw({"hip": V(0, -41), "top": V(7, -71), "head": V(15, -79), "toef": V(19, -1), "toeb": V(-11, -1),
		"hf": V(24, -54), "hb": V(16, -58), "pf": V(0.4, 1.0), "pb": V(0.0, 1.0), "cut": "cord", "bafo": 1}, "K solta")
	P.canvas(TW, TH)
	AL.corrente(DPIV + V(-6, -1), DPIV + V(-40, -2), 0.0, 23)
	AL.gancho(DPIV + V(-41, -2), 23, true, false, "r1")
	var chao: Image = P.finish()
	P.skip_head = false
	var tr := [
		junta(correntes(0.0, 0.0, 0.0, false), longe),
		junta(correntes(0.3, 0.0, 0.6, true), longe_esc),
		correntes(0.65, 1.3, 1.6, true),
		junta(correntes(1.04, 2.6, 2.2, true), perto_meio),
		junta(correntes(1.0, 3.9, 1.8, true), perto_esc),
		junta(correntes(1.0, 5.2, 1.3, false), foco(pico)),
		junta(junta(correntes(0.5, 6.5, 0.8, false), chao), solta),
	]
	var out := []
	for im in tr:
		out.append(flipped(im))
	out.append(fight_idle_big())
	# 8b4 design §5: o "momento" NA LUTA (virada do round 1, blackout de 1,2 s): só as correntes descendo do alto, em
	# camada própria (mesmo quadro e pivô da entrada) para a tela desenhar ATRÁS dele enquanto a arena está escura.
	var ch := []
	# P2: 8 quadros (eram 4): descem, passam um pouco do ponto e voltam (peso), balançam com fases diferentes e assentam
	for k in [[0.2, 0.0, 0.3], [0.45, 0.8, 0.8], [0.7, 1.6, 1.4], [0.95, 2.4, 2.0], [1.05, 3.2, 2.2], [1.0, 4.0, 1.7],
			[1.0, 4.8, 1.1], [1.0, 5.6, 0.6]]:
		ch.append(flipped(correntes(float(k[0]), float(k[1]), float(k[2]), false)))
	return {"entrance": [flipped(e0), flipped(e1)], "transform": out, "chains": ch}

# ------------------------------------------------------------------------------------------------ manifest
const INFO := {
	"entrance": {"fps": 3.0, "loop": true, "peak": -1, "note": "Fase 8b4: ENTRADA do Açougueiro (Dermeval Nogueira): anda devagar no lugar arrastando a corrente com o gancho de carne, o cutelo pendurado na mão, bafo frio saindo da viseira. Loop enquanto o letreiro 'UMA CORRENTE ARRASTA NO ESCURO / E A VISEIRA EMBAÇA A LUA INTEIRA' passa; depois vem actions.transform. Sangue só no visual dele."},
	"chains": {"fps": 6.0, "loop": false, "peak": -1, "note": "Fase 8b4 (design §5, o momento NA LUTA): SÓ as correntes de câmara fria com o gancho vazio descendo do alto, 8 quadros (Polimento 2: eram 4): descem, passam um pouco do ponto e voltam com o peso, balançam como pêndulo cada uma na sua fase e assentam; segurar o último quadro até a luz voltar. Desenhar ATRÁS do adversário, no mesmo pivô dele, enquanto a arena está escura (dark_s 1,2); o ideal é espalhar os 8 quadros pelos quadros 1 a 4 da actions.transform. Quando a luz volta ele está mais perto: o quadro 0 da actions.transform mostra a distância usada aqui (closer_px = 30)."},
	"transform": {"fps": 6.0, "loop": false, "peak": 5, "note": "Fase 8b4: o MOMENTO do Açougueiro (só visual, não mexe na luta): 0 aceso, 30 px mais LONGE do vulto dentro do quadro (closer_px; Polimento 2: eram 18), a corrente pendurada da mão com o gancho rente ao chão; 1 a luz apaga (ele vira vulto escuro, só a viseira e o brilho do olho) e as correntes de câmara fria começam a descer do alto; 2 ele some, as correntes descem balançando; 3 o brilho reaparece MAIS PERTO (no pivô); 4 o vulto inteiro ali; 5 QUADRO DE FOCO: a luz volta só nele (luz de cima no corpo e poça de luz no chão em volta dos pés, no próprio quadro) com as correntes balançando em volta (peak_frame 5 = balão 'hoje o expediente\\né mais longo.'; segurar este quadro enquanto o balão estiver na tela); 6 solta a corrente no chão, fecha a guarda e as correntes sobem; 7 = idle[0] da luta no mesmo pivô (troca para actions.idle sem pulo). Sugestão para a tela: escurecer a arena nos quadros 1 a 4 (a 'luz apaga' é dele, o resto da cena é do código). Sangue só no visual dele: nenhum golpe faz sangue sair."},
}

func entrada(kind: String, n: int) -> Dictionary:
	var inf: Dictionary = INFO[kind]
	var e := {"file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OID, OID, kind], "frame_size": [TW, TH], "frames": n,
		"fps": inf.fps, "pivot": [int(TPIV.x), int(TPIV.y)], "loop": inf.loop, "facing": "esquerda", "action": kind,
		"note": str(inf.note) + " Quadro MAIOR que o da luta (128x136): alinhar pelo pivô (64,130) no mesmo ponto do chão do adversário (pos do by_data_id)."}
	if int(inf.peak) >= 0:
		e["peak_frame"] = inf.peak
	if kind == "transform":
		e["closer_px"] = int(-LONGE)   # P2: quantos px os quadros 0-1 estão desenhados mais longe que o pivô
	return e

# ------------------------------------------------------------------------------------------------ prancha
func label(im: Image, s: String, x: int, y: int, k := 1, c = "g3") -> void:
	L.text(im, s, x, y, c, k, "ink")

func card(fr: Image, k: int) -> Image:
	var w := fr.get_width()
	var h := fr.get_height()
	var bg: Image = L.blank(w, h)
	bg.fill(L.col("b0"))
	var floor_y := 98 if h == 104 else 130
	L.R(bg, 0, floor_y + 1, w, h - floor_y - 1, "d1")
	bg.blend_rect(fr, Rect2i(0, 0, w, h), Vector2i.ZERO)
	return P.scaled(bg, k)

func linha(pr: Image, frames: Array, x: int, y: int, k: int, gap := 3) -> int:
	var cx := x
	for f in frames:
		var c := card(f, k)
		pr.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(cx, y))
		cx += c.get_width() + gap
	return cx

func sheet_of(a: String) -> Array:
	return frames_of(OUT + "opponents/%s/%s_%s.png" % [OID, OID, a], 112)

## Arena da lua (320x180) com o vulto e ele; luz: "" normal, "apaga" = o momento (escuro, lâmpada pendurada nele).
func arena(fr: Image, ox: int, big := false, luz := "") -> Image:
	var ar: Image = RL.ringue("")
	var vx := 104
	RL.sombra(ar, vx, 13)
	ar.blend_rect(RL.vulto_idle(), Rect2i(0, 0, 112, 104), Vector2i(vx - 56, RL.FLOOR - 98))
	if luz == "apaga":
		var bulb := V(ox + 2, 40)
		for y in ar.get_height():
			for x in ar.get_width():
				var d := V(x, y) - bulb
				var k := 0.0
				if y > bulb.y:
					var hw := 3.0 + (y - bulb.y) * 0.4
					k = clampf((hw - absf(d.x)) / 6.0, 0.0, 1.0)
				if k >= 1.0:
					continue
				var n := -2
				if k > 0.0:
					n = 0 if AL.bayer(x, y) < k else -1
				if n != 0:
					ar.set_pixel(x, y, L.shade(ar.get_pixel(x, y), n))
		for y in range(0, int(bulb.y) - 1):
			AL.fx(ar, int(bulb.x), y, "d2")
		for dd in [V(-1, 0), V(0, 0), V(1, 0), V(-1, 1), V(0, 1), V(1, 1), V(0, 2)]:
			AL.fx(ar, int(bulb.x + dd.x), int(bulb.y + dd.y), "y2" if dd.y < 2 else "y1")
		AL.fx(ar, int(bulb.x), int(bulb.y), "white")
	RL.sombra(ar, ox, 18)
	if big:
		ar.blend_rect(fr, Rect2i(0, 0, TW, TH), Vector2i(ox - int(TPIV.x), RL.FLOOR - int(TPIV.y)))
	else:
		ar.blend_rect(fr, Rect2i(0, 0, 112, 104), Vector2i(ox - 56, RL.FLOOR - 98))
	return ar

func prancha(path: String, d: Dictionary) -> void:
	var W := 1880
	var pr: Image = L.blank(W, 3000)
	pr.fill(L.col("d1"))
	RL.titulo(pr, "8B4 - CAMPEÃO DO RINGUE DA LUA: DERMEVAL NOGUEIRA, O AÇOUGUEIRO (ELENCO COMPLETO)", 14, 10, 2)
	label(pr, "GERADO POR CÓDIGO: make_sprites_elenco.gd (modo campeao) + poses_8b4.py + acougueiro_lib.gd; entrada/momento: make_sprites_fase8b4.gd. VIRADO PARA A ESQUERDA COMO NO JOGO. VERSÃO B (SANGUE SÓ NO VISUAL DELE).", 14, 32)
	var y := 52
	# 0) antes (amostra aprovada) x depois (folha de luta), 3x
	label(pr, "ANTES: AMOSTRA B APROVADA (GUARDA) | DEPOIS: IDLE 0 DA LUTA, 112X104 PIVÔ 56,98 | 1X", 14, y)
	y += 10
	var am: Image = P.load_png(R + "docs/arte/mockups/ringue_campeao_pecas/ringue_acougueiro_b_cheio_guarda.png")
	var amc: Image = L.blank(am.get_width(), am.get_height())
	amc.fill(L.col("b0"))
	amc.blend_rect(am, Rect2i(Vector2i.ZERO, am.get_size()), Vector2i.ZERO)
	var amk: Image = P.scaled(amc, 3)
	pr.blend_rect(amk, Rect2i(Vector2i.ZERO, amk.get_size()), Vector2i(14, y))
	var id0: Array = sheet_of("idle")
	var ax := 14 + amk.get_width() + 12
	ax = linha(pr, [id0[0]], ax, y + amk.get_height() - 104 * 3, 3)
	pr.blend_rect(am, Rect2i(Vector2i.ZERO, am.get_size()), Vector2i(ax + 12, y + amk.get_height() - am.get_height()))
	pr.blend_rect(id0[0], Rect2i(0, 0, 112, 104), Vector2i(ax + 12 + am.get_width() + 6, y + amk.get_height() - 104))
	label(pr, "GUARDA (idle 0 E 2) EM 3X", ax + 12 + am.get_width() + 130, y - 10)
	linha(pr, [id0[0], id0[2]], ax + 12 + am.get_width() + 130, y + amk.get_height() - 104 * 3, 3, 3)
	y += amk.get_height() + 14
	# 1) luta: as ações principais (o quadro mais forte de cada), 2x
	var acts := ["idle", "jab", "heavy", "block", "dodge", "hit", "hit_head", "tired", "ko", "victory", "cleaver"]
	var pick := {"jab": 2, "heavy": 2, "dodge": 1, "hit": 1, "hit_head": 2, "ko": 4, "cleaver": 4, "victory": 1, "tired": 1}
	var frs := []
	var x := 14
	for a in acts:
		var fs := sheet_of(a)
		var i: int = mini(int(pick.get(a, 0)), fs.size() - 1)
		frs.append((fs[i] as Image).get_region(Rect2i(20, 0, 72, 104)))
		label(pr, (a as String).to_upper(), x + 2, y)
		x += 72 * 2 + 3
	y += 10
	linha(pr, frs, 14, y, 2)
	y += 104 * 2 + 10
	# 2) assinatura em 1x + guarda 3x
	label(pr, "ASSINATURA (CLEAVER: O CUTELO), TODOS OS QUADROS EM 1X - PICO = QUADRO 4", 14, y)
	y += 10
	linha(pr, sheet_of("cleaver"), 14, y, 1, 1)
	label(pr, "VITÓRIA (FECHEI O CAIXA) | GOLPES JAB E HEAVY, 1X", 14, y + 110)
	var vx2 := linha(pr, sheet_of("victory"), 14, y + 120, 1, 1)
	vx2 = linha(pr, sheet_of("jab"), vx2 + 10, y + 120, 1, 1)
	linha(pr, sheet_of("heavy"), vx2 + 10, y + 120, 1, 1)
	label(pr, "QUEDA (fall) E K.O. DE JOELHOS (ko_knees), 1X", 14, y + 230)
	linha(pr, sheet_of("fall"), 14, y + 240, 1, 1)
	linha(pr, sheet_of("ko_knees"), 14, y + 240 + 106, 1, 1)
	y += 240 + 106 + 104 + 12
	y = max(y, 0)
	# 3) entrada + momento
	label(pr, "ENTRADA (2 Q., LOOP) | O MOMENTO (8 Q.; PICO = 5; O ÚLTIMO É O IDLE DA LUTA NO MESMO PIVÔ) - QUADRO 128X136 EM 1X", 14, y)
	y += 10
	var x2 := linha(pr, d.entrance, 14, y, 1, 2)
	linha(pr, d.transform, x2 + 12, y, 1, 2)
	y += TH + 8
	label(pr, "O MOMENTO EM 2X", 14, y)
	y += 10
	var cx := 14
	for f in d.transform:
		var reg: Image = (f as Image).get_region(Rect2i(8, 0, 112, 136))
		var bgi: Image = L.blank(112, 136)
		bgi.fill(L.col("b0"))
		L.R(bgi, 0, 131, 112, 5, "d1")
		bgi.blend_rect(reg, Rect2i(0, 0, 112, 136), Vector2i.ZERO)
		var c: Image = P.scaled(bgi, 2)
		pr.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(cx, y))
		cx += 224 + 6
	y += 272 + 14
	# 4) retratos
	label(pr, "RETRATO 32X32 EM 4X | SILHUETA ANTES DE VENCER EM 4X | 1X | NA CHAVE DO ESCONDERIJO (DEGRAU 3) EM 2X: SILHUETA E RETRATO", 14, y)
	y += 10
	var px := 14
	var ims := [OUT + "opponents/portrait_%s.png" % OID, OUT + "opponents/portrait_%s_silhouette.png" % OID]
	for p in ims:
		var im: Image = P.load_png(p)
		var c: Image = P.scaled(im, 4)
		pr.blend_rect(c, Rect2i(0, 0, 128, 128), Vector2i(px, y))
		px += 134
	for p in ims:
		var im: Image = P.load_png(p)
		pr.blend_rect(im, Rect2i(0, 0, 32, 32), Vector2i(px, y + 96))
		px += 36
	px += 20
	var brp := R + "assets/sprites/ringue/ui_ringue_bracket.png"
	if FileAccess.file_exists(brp):
		for p in ims:
			var br: Image = P.load_png(brp)
			var im2: Image = P.load_png(p)
			br.blend_rect(im2, Rect2i(0, 0, 32, 32), Vector2i(242 + 2, 26 + 2))
			var reg2: Image = br.get_region(Rect2i(190, 0, br.get_width() - 190, mini(br.get_height(), 80)))
			var c2: Image = P.scaled(reg2, 2)
			pr.blend_rect(c2, Rect2i(Vector2i.ZERO, c2.get_size()), Vector2i(px, y))
			px += c2.get_width() + 12
	y += 172
	# 5) na arena
	label(pr, "NA ARENA (2X): VULTO X AÇOUGUEIRO (GUARDA) | O MOMENTO NA ARENA, QUADRO 5 (A LUZ VOLTA NELE; A TELA ESCURECE O RESTO)", 14, y)
	y += 10
	var a1: Image = P.scaled(arena(id0[0], 166), 2)
	pr.blend_rect(a1, Rect2i(Vector2i.ZERO, a1.get_size()), Vector2i(14, y))
	var a2: Image = P.scaled(arena(d.transform[5], 166, true, "apaga"), 2)
	pr.blend_rect(a2, Rect2i(Vector2i.ZERO, a2.get_size()), Vector2i(14 + a1.get_width() + 12, y))
	y += a1.get_height() + 10
	label(pr, "POLIMENTO 2: DOBRAS DO AVENTAL POR QUADRO (SAEM DOS JOELHOS), REDE DA TOUCA EM LOSANGOS, PUNHO NU, CORRENTES EM 8 QUADROS, QUADRO DE FOCO (5). AINDA PEDE PIXEL ARTIST: PANO DEITADO DESENHADO À MÃO.", 14, y)
	y += 14
	var fin: Image = pr.get_region(Rect2i(0, 0, W, y))
	fin.save_png(path)
	print("prancha: ", path, " ", fin.get_size())

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	OUT = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	R = OS.get_environment("FIGHTCLICKER_ROOT") if OS.get_environment("FIGHTCLICKER_ROOT") != "" else "E:/Fightclicker/"
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	AL = load(base + "/acougueiro_lib.gd").new(L, P, R)
	RL = load(base + "/ringue_lua_lib.gd").new(L, P, R)
	var d := momento()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "fase8b4_campeao.json"))
	for kind in ["entrance", "transform", "chains"]:
		var id := "%s_%s" % [OID, kind]
		sheet(d[kind]).save_png(OUT + "opponents/%s/%s.png" % [OID, id])
		meta.sprites[id] = entrada(kind, (d[kind] as Array).size())
		meta.by_data_id[OID].actions[kind] = id
	var bi := bbox(d.transform[7])
	var bp := bbox(d.transform[5])
	print("%s: altura no pico %d px (x %d..%d), idle da luta %d px (x %d..%d); pés do idle em y %d (pivô 130)" % [OID, bp.size.y, bp.position.x, bp.end.x, bi.size.y, bi.position.x, bi.end.x, bi.end.y])
	var f := FileAccess.open(OUT + "fase8b4_campeao.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, "\t"))
	f.close()
	if args.size() > 1:
		prancha(args[1], d)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	quit()
