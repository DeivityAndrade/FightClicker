extends SceneTree
## Fase 10c (Artista de Personagens): as FOLHAS FINAIS do CAPITÃO NAUFRÁGIO (night_w4), chefe final da lenda do Gato Preto,
## no padrão do night_w3 (Cornélio): as 9 ações do rig, as 17 reações que o jogo espera dos lutadores da chave, a passiva
## A MARÉ (chamar a maré, ONDA SOBE, ONDA QUEBRA, maré baixa), a entrada, o K.O. sentado, a vela que vira lençol na
## vitória do vulto, o retrato e a silhueta. Corpo: tools/art/viloes10c_lib.gd (amostra aprovada + retoques).
## Poses: tools/art/poses_10c.json (gerado por tools/art/poses_10c.py: quadros-chave autorais, como DADOS).
##
## Rodar a partir de uma pasta com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10c.gd -- <repo> <saida> [split|full] [prancha.png]
## Grava <saida>/opponents/night_w4/*.png, <saida>/opponents/portrait_night_w4*.png e <saida>/fase10c_viloes.json.
##
## QUADRO (decisão do Designer, docs/fases/fase10c1-design.md §10 e DN4), modo "split" (padrão):
##   CORPO no quadro de chefe 128x136, pivô (64,130), como o Cornélio: night_w4_<ação>.png.
##   ÂNCORA + CORRENTE + IMPACTO numa camada por ação, night_w4_<ação>_anchor.png, quadro 224x200, pivô (139,192) no MESMO
##          chão: mesmo índice de quadro do corpo, desenhada POR CIMA dele (só tem os pixels que aparecem; a parte que fica
##          atrás da perna na guarda já vem recortada). A corrente muda de comprimento e de curva a cada quadro (vai da mão
##          ao olhal), por isso a camada é por quadro e não 4-6 desenhos soltos. Por quadro o registro traz anchor_at (o
##          OLHAL, onde a corrente prende), anchor_hand (a mão que segura) e anchor_z (back/front), para conferir o encaixe.
##   POMBO numa folha própria de 3 quadros, night_w4_pombo.png (0 pousado, 1 assustado, 2 voando), pivô nos pés, posto em
##          pombo_at por quadro (pombo_frame -1 = fora de cena). O atraso do voo já está nas posições.
##   Folhas de MOMENTO (relógio parado) têm quadro próprio grande: night_w4_sail (224x200).
## Modo "full" (reserva): tudo num quadro de 224x200, pivô (139,192).
## Virado para a ESQUERDA como no jogo (desenhado para a direita e espelhado); mãos e pontos por quadro relativos ao pivô.

const OPP := "night_w4"
const FW := 224
const FH := 200
const DPIV := Vector2(84, 192)      # pivô no desenho (virado para a direita)
const FPIV := [139, 192]            # pivô do quadro inteiro depois de espelhar
const BW := 128
const BH := 136
const BPY := 130
const DX0 := 21                     # coluna do desenho onde começa o recorte do corpo (antes de espelhar): pivô 64 depois
var BPX := 0
const PW := 16                      # quadro do pombo
const PH := 14
const PPIV := Vector2(7, 11)        # pés do pombo no desenho (virado para a direita)

var R := ""
var OUT := ""
var MODO := "split"
var L
var P
var VC
var POSES := {}
var REG := {}
var BY := {}
var report := []
var FR := {}            # anim -> {"comp": [Image virado à esquerda 224x200], "body": [...], "anchor": [...], "hands": [...], ...}

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ poses
const VEC := ["hip", "top", "head", "sf", "sb", "hf", "hb", "toef", "toeb", "kf", "kb", "pf", "pb", "hat_off", "hat_pos", "pombo_pos",
	"eb", "ef", "pombo_to"]
const FLT := ["hrot", "tw", "coat_sw", "braid_sw", "hem_add", "waist_load", "hat_rot", "drag_rot"]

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

## Pose do quadro i: interpola os quadros-chave (vetores e números; o resto vem da chave de antes) e aplica o "fr" do quadro.
func pose_at(a: Dictionary, i: int) -> Dictionary:
	var keys: Array = a.keys
	var k0: Dictionary = keys[0]
	var k1: Dictionary = keys[0]
	for k in keys:
		if int(k.at) <= i:
			k0 = k
	k1 = k0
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
		if kk in ["at", "ease", "hold", "_c"]:
			continue
		var v0 = k0[kk]
		var v1 = k1.get(kk, v0)
		if kk in VEC:
			p[kk] = _vec(v0).lerp(_vec(v1), t)
		elif kk in FLT:
			p[kk] = lerpf(float(v0), float(v1), t)
		elif kk == "anchor":
			p[kk] = _anchor_lerp(v0, v1, t)
		else:
			p[kk] = v0
	var fo: Dictionary = a.get("fr", {})
	if fo.has(str(i)):
		var o: Dictionary = fo[str(i)]
		for kk in o:
			var v = o[kk]
			if kk in VEC:
				p[kk] = _vec(v)
			elif kk == "anchor":
				p[kk] = _anchor_lerp(v, v, 0.0)
			else:
				p[kk] = v
	return p

func _anchor_lerp(a0, a1, t: float) -> Dictionary:
	if a0 == null or (a0 is Dictionary and (a0 as Dictionary).is_empty()):
		return {}
	var d: Dictionary = (a0 as Dictionary).duplicate()
	var b: Dictionary = a1 if (a1 is Dictionary and not (a1 as Dictionary).is_empty()) else a0
	d["pos"] = _vec(a0.pos).lerp(_vec(b.pos), t)
	d["ang"] = lerpf(float(a0.ang), float(b.get("ang", a0.ang)), t)
	if a0.has("end"):
		d["end"] = _vec(a0.end).lerp(_vec(b.get("end", a0.end)), t)
	if a0.has("sag") and b.has("sag"):
		d["sag"] = lerpf(float(a0.sag), float(b.sag), t)
	if a0.has("hoff"):
		d["hoff"] = _vec(a0.hoff)
	return d

## Ombro do pombo calculado da pose (sem desenhar): a mesma conta do viloes10c_lib.ombro_pombo, no espaço do quadro.
func ombro_de(p: Dictionary) -> Vector2:
	var hip: Vector2 = p.hip * VC.KS
	var top: Vector2 = p.top * VC.KS
	var dn := (top - hip).normalized()
	var fr := Vector2(-dn.y, dn.x)
	return top + dn * 0.5 + fr * -8.0

## Todas as poses da folha com o ATRASO quadro a quadro: a aba do casaco e as tranças são molas puxadas pelo movimento
## do quadril e da cabeça (vão atrás, passam do ponto e voltam); o pombo voando persegue o alvo com atraso.
func poses_folha(nome: String) -> Array:
	var a: Dictionary = POSES[nome]
	var n := int(a.n)
	var cru := []
	for i in n:
		cru.append(pose_at(a, i))
	var passes := 2 if bool(a.get("loop", false)) else 1
	var co := 0.0
	var cv := 0.0
	var bo := 0.0
	var bv := 0.0
	var prev: Dictionary = cru[n - 1] if passes == 2 else cru[0]
	var pomb := ombro_de(cru[0]) if not a.has("pombo_start") else _vec(a.pombo_start)
	var out := []
	for ps in passes:
		out = []
		for i in n:
			var p: Dictionary = (cru[i] as Dictionary).duplicate(true)
			var dh: float = (p.hip.x - prev.hip.x) * VC.KS
			var dhd: float = (p.head.x - prev.head.x) * VC.KS
			var dvy: float = (p.head.y - prev.head.y) * VC.KS
			cv = cv * 0.45 - co * 0.38 + dh * 0.6
			co += cv
			bv = bv * 0.45 - bo * 0.38 - dhd * 0.4 + absf(dvy) * 0.05
			bo += bv
			p["coat_sw"] = float(p.get("coat_sw", 0.0)) + clampf(co, -6.0, 9.0)
			p["braid_sw"] = float(p.get("braid_sw", 0.0)) + clampf(bo, -5.0, 5.0)
			# pombo: alvo e atraso
			var st := str(p.get("pombo", "pousado"))
			var omb := ombro_de(p)
			if st == "voando" or st == "pousando":
				var alvo: Vector2 = omb + (p.get("pombo_to", V(-16, -34)) as Vector2) if st == "voando" else omb + V(0, -2)
				var kf := 0.5 if st == "voando" else 0.7
				pomb = pomb + (alvo - pomb) * kf
				pomb.x = clampf(pomb.x, float(DX0) - DPIV.x + 24.0, float(DX0 + BW) - DPIV.x - 12.0)
				pomb.y = maxf(pomb.y, -float(BPY) + 12.0)
				p["pombo"] = "voando"
				p["pombo_pos"] = pomb
				p["pombo_fase"] = i
			else:
				pomb = omb
			prev = cru[i]
			out.append(p)
	return out

# ================================================================================================ desenho
func flip(im: Image) -> Image:
	var o: Image = im.duplicate()
	o.flip_x()
	return o

func _classifica(comp: Image, ids: PackedInt32Array, grupo: Array) -> Image:
	var out: Image = L.blank(FW, FH)
	for y in FH:
		for x in FW:
			var c := comp.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var id := ids[y * FW + x]
			var eh: bool = id in grupo
			if id == 0:
				# contorno: é da camada se só encosta nela
				var na := false
				var nb := false
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var qx: int = x + d.x
					var qy: int = y + d.y
					if qx < 0 or qy < 0 or qx >= FW or qy >= FH:
						continue
					var q := ids[qy * FW + qx]
					if q == 0:
						continue
					if q in grupo:
						na = true
					else:
						nb = true
				eh = na and not nb
			if eh:
				out.set_pixel(x, y, c)
	return out

## Pombo: estado e posição dos pés (desenho virado para a direita, relativo ao pivô).
func pombo_de(p: Dictionary, info: Dictionary) -> Array:
	var st := str(p.get("pombo", "pousado"))
	var omb := ombro_de(p)
	match st:
		"pousado":
			return [0, omb]
		"assustado":
			return [1, omb]
		"chapeu":
			return [0, (info.get("chapeu_topo", Vector2.ZERO) as Vector2) - Vector2(VC.PIV) + V(-1, 1)]
		"joelho":
			return [0, p.get("pombo_pos", omb)]
		"voando":
			return [2 if int(p.get("pombo_fase", 0)) % 2 == 0 else 1, p.get("pombo_pos", omb)]
	return [-1, Vector2.ZERO]

func render(p: Dictionary, tag: String) -> Dictionary:
	var res := {}
	if MODO == "full":
		res["comp"] = VC.naufragio(p.duplicate(true), tag)
		res["info"] = VC.last.duplicate()
		return res
	var pa := p.duplicate(true)
	pa["pombo"] = ""
	var comp: Image = VC.naufragio(pa, tag)
	var ids: PackedInt32Array = P.ids.duplicate()
	var info: Dictionary = VC.last.duplicate()
	var pb := pa.duplicate(true)
	pb.erase("anchor")
	pb.erase("fx_impact")
	var body: Image = VC.naufragio(pb, tag + " corpo")
	info["chapeu_topo"] = VC.last.get("chapeu_topo", Vector2.ZERO)
	res["info"] = info
	res["body"] = body
	res["anchor"] = _classifica(comp, ids, VC.ANCHOR_IDS)
	res["pombo"] = pombo_de(p, info)
	return res

## A folha do pombo (3 quadros, virada para a esquerda, pivô nos pés).
var POMBO_SHEET: Array = []
func folha_pombo() -> void:
	var mapas := [[VC.POMBO, Vector2i(4, 8), V(0, 0)], [VC.POMBO_SUSTO, Vector2i(4, 8), V(0, -1)], [VC.POMBO_VOA, Vector2i(5, 8), V(0, 0)]]
	for m in mapas:
		P.canvas(PW, PH)
		P.pmap(47, m[0], VC.POMBO_LEG, PPIV + (m[2] as Vector2), m[1])
		POMBO_SHEET.append(flip(P.finish()))
	P.strip(POMBO_SHEET).save_png(OUT + "opponents/night_w4/night_w4_pombo.png")
	REG["night_w4_pombo"] = {"file": "res://assets/sprites/opponents/night_w4/night_w4_pombo.png", "facing": "esquerda", "fps": 0.0,
		"frames": 3, "loop": false, "frame_size": [PW, PH], "pivot": [PW - 1 - int(PPIV.x), int(PPIV.y)],
		"note": "Fase 10c (Artista de Personagens): o POMBO-PAPAGAIO do Naufrágio em camada (pedido do Designer, §10): 0 pousado, 1 assustado (asas meio abertas), 2 voando. Pivô nos pés. Cada folha do capitão diz por quadro onde ele está (pombo_at, relativo ao pivô do capitão, já virado) e qual quadro usar (pombo_frame; -1 = fora de cena). No voo as posições já trazem o atraso (ele persegue o alvo) e o bater de asas alterna 2 e 1. Desenhar por cima do corpo."}

func crop_body(im_flipped: Image) -> Image:
	var x0: int = int(FPIV[0]) - BPX
	var y0 := int(DPIV.y) - BPY
	return im_flipped.get_region(Rect2i(x0, y0, BW, BH))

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

## O corpo tem de caber no 128x136 (avisa onde passa).
func check_corpo(body_full_flipped: Image, id: String, i: int) -> void:
	var x0: int = int(FPIV[0]) - BPX
	var y0 := int(DPIV.y) - BPY
	var bb := Rect2i()
	var fora := false
	for y in FH:
		for x in FW:
			if body_full_flipped.get_pixel(x, y).a > 0.0 and (x < x0 or x >= x0 + BW or y < y0 or y >= y0 + BH):
				var q := Rect2i(x - x0, y - y0, 1, 1)
				bb = q if not fora else bb.merge(q)
				fora = true
	if fora:
		report.append("AVISO %s[%d]: corpo sai do 128x136: %s" % [id, i, str(bb)])

## Monta o quadro inteiro como o jogo vai montar (corpo + âncora + pombo), para a prancha e a conferência.
func montar(body: Image, anc: Image, pf: int, pat: Vector2) -> Image:
	var c: Image = L.blank(FW, FH)
	c.blend_rect(body, Rect2i(0, 0, BW, BH), Vector2i(int(FPIV[0]) - BPX, int(FPIV[1]) - BPY))
	c.blend_rect(anc, Rect2i(0, 0, FW, FH), Vector2i.ZERO)
	if pf >= 0:
		var pp: Image = POMBO_SHEET[pf]
		var pv := Vector2i(PW - 1 - int(PPIV.x), int(PPIV.y))
		c.blend_rect(pp, Rect2i(0, 0, PW, PH), Vector2i(int(FPIV[0]) + int(round(pat.x)) - pv.x, int(FPIV[1]) + int(round(pat.y)) - pv.y))
	return c

func gerar(nome: String) -> void:
	var ps := poses_folha(nome)
	var comp := []
	var body := []
	var anc := []
	var hands := []
	var coroas := []
	var aat := []
	var ahd := []
	var az := []
	var pat := []
	var pfr := []
	for i in ps.size():
		var r := render(ps[i], "%s[%d]" % [nome, i])
		var inf: Dictionary = r.info
		var hf: Vector2 = inf.get("hf", Vector2.ZERO)
		var hb: Vector2 = inf.get("hb", Vector2.ZERO)
		hands.append({"hand_front": [-roundf(hf.x), roundf(hf.y)], "hand_back": [-roundf(hb.x), roundf(hb.y)]})
		coroas.append(inf.get("coroa", Vector2(9999, 9999)))
		var an: Dictionary = (ps[i] as Dictionary).get("anchor", {})
		if inf.has("olhal"):
			var ol: Vector2 = inf.olhal
			aat.append([-roundf(ol.x), roundf(ol.y)])
			ahd.append(str(an.get("hand", "hb")).replace("hf", "hand_front").replace("hb", "hand_back"))
			az.append(str(inf.get("anchor_z", "back")))
		else:
			aat.append([])
			ahd.append("none")
			az.append("")
		if MODO == "full":
			var cf := flip(r.comp)
			comp.append(cf)
			check_borda(cf, nome, i)
			continue
		var bf := flip(r.body)
		check_corpo(bf, nome, i)
		var bc := crop_body(bf)
		body.append(bc)
		var af := flip(r.anchor)
		anc.append(af)
		var pb: Array = r.pombo
		var pv: Vector2 = pb[1]
		var pm := V(-roundf(pv.x), roundf(pv.y))
		pat.append([pm.x, pm.y] if int(pb[0]) >= 0 else [])
		pfr.append(int(pb[0]))
		var m := montar(bc, af, int(pb[0]), pm)
		check_borda(m, nome, i)
		comp.append(m)
	FR[nome] = {"comp": comp, "body": body, "anchor": anc, "hands": hands, "coroas": coroas, "poses": ps,
		"anchor_at": aat, "anchor_hand": ahd, "anchor_z": az, "pombo_at": pat, "pombo_frame": pfr}

func salvar(nome: String) -> void:
	var a: Dictionary = POSES[nome]
	var f: Dictionary = FR[nome]
	var acao: String = a.get("action", nome)
	var sid := OPP + "_" + acao
	var dir := OUT + "opponents/night_w4/"
	DirAccess.make_dir_recursive_absolute(dir)
	var e := {"action": acao, "facing": "esquerda", "fps": float(a.fps), "frames": int(a.n), "loop": bool(a.get("loop", false)),
		"hands": f.hands, "note": NOTA + " " + str(a.get("_ideia", ""))}
	for k in ["hit_frame", "ground_frame", "hold_last", "peak_frame", "loop_from"]:
		if a.has(k):
			e[k] = a[k]
	if a.has("hit_frame"):
		var hfi := int(a.hit_frame)
		var on := str(a.get("hit_on", "hand"))
		if on == "anchor":
			var co: Vector2 = f.coroas[hfi]
			e["hit_point"] = [-roundf(co.x), roundf(co.y) - 4.0]
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo): a coroa da âncora no asfalto. fx_fight_hit/crit aqui."
		else:
			e["hit_point"] = (f.hands[hfi] as Dictionary).hand_back if on == "hand_back" else (f.hands[hfi] as Dictionary).hand_front
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
	e["file"] = "res://assets/sprites/opponents/night_w4/%s.png" % sid
	if MODO == "split":
		P.strip(f.body).save_png(dir + sid + ".png")
		e["frame_size"] = [BW, BH]
		e["pivot"] = [BPX, BPY]
		var aid := sid + "_anchor"
		var vazia := true
		for im in f.anchor:
			if not (im as Image).is_invisible():
				vazia = false
		if not vazia:
			P.strip(f.anchor).save_png(dir + aid + ".png")
			e["anchor_layer"] = aid
			e["anchor_at"] = f.anchor_at
			e["anchor_hand"] = f.anchor_hand
			e["anchor_z"] = f.anchor_z
			REG[aid] = {"file": "res://assets/sprites/opponents/night_w4/%s.png" % aid, "facing": "esquerda", "fps": float(a.fps),
				"frames": int(a.n), "loop": bool(a.get("loop", false)), "frame_size": [FW, FH], "pivot": FPIV, "layer_of": sid,
				"z": "front", "note": "Fase 10c (Artista de Personagens): CAMADA DA ÂNCORA de %s (âncora, corrente da mão até o olhal e o impacto no asfalto). Mesmo índice de quadro e mesmo chão (pivô) do corpo; desenhar POR CIMA do corpo. Só tem os pixels que aparecem: quando a âncora está atrás (anchor_z back, a guarda), a parte coberta pela perna já vem recortada." % sid}
		e["pombo_layer"] = "night_w4_pombo"
		e["pombo_at"] = f.pombo_at
		e["pombo_frame"] = f.pombo_frame
	else:
		P.strip(f.comp).save_png(dir + sid + ".png")
		e["frame_size"] = [FW, FH]
		e["pivot"] = FPIV
	REG[sid] = e

const NOTA := "Capitão Naufrágio (night_w4, chefe final da lenda do Gato Preto, 10c; amostra aprovada pelo dono, com os retoques): velho capitão enorme e curvado, casaco azul-marinho com galão, tapa-olho com o olho pintado, tranças de barba com boias, chapéu de três pontas com a estrela-do-mar, mãos de corda, galochas, o pombo-papagaio no ombro e a âncora de 40 kg na corrente. Corpo em tools/art/viloes10c_lib.gd, poses em tools/art/poses_10c.py."

# ================================================================================================ a vela que vira lençol
## Pano da vela: lona creme com as costuras horizontais, as dobras verticais pela luz única, um remendo e a corda da
## borda. mask(x,y) = dentro do pano. Desenha por cima de im (virado para a DIREITA), com contorno.
func pano(im: Image, dentro: Callable, seed_ := 0) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		for x in w:
			m[y * w + x] = 1 if dentro.call(x, y) else 0
	for y in h:
		for x in w:
			if m[y * w + x] == 0:
				continue
			var borda := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var qx: int = x + d.x
				var qy: int = y + d.y
				if qx < 0 or qy < 0 or qx >= w or qy >= h or m[qy * w + qx] == 0:
					borda = true
			var fold := sin(float(x) * 0.42 + float(y) * 0.05 + float(seed_)) + 0.5 * sin(float(x) * 0.17 - float(seed_) * 0.7)
			var c := "cream"
			if fold > 0.95:
				c = "white"
			elif fold < -0.55:
				c = "g3"
			if fold < -1.15:
				c = "g2"
			if posmod(y + seed_ * 3, 11) == 0:
				c = "g2" if c != "white" else "g3"            # costura da lona
			var rp := Vector2(x - 120, y - 118)
			if absf(rp.x) < 6.0 and absf(rp.y) < 4.0:
				c = "br2" if fold > 0.0 else "br1"            # remendo
			if borda:
				c = "ink"
			im.set_pixel(x, y, L.col(c))
	# a corda da borda de baixo (onde o pano termina embaixo)
	for x in w:
		for y in range(h - 1, 0, -1):
			if m[y * w + x] == 1:
				if y < h - 1 and y > 0 and m[(y - 1) * w + x] == 1:
					im.set_pixel(x, y - 1, L.col("br1" if posmod(x, 3) != 0 else "br2"))
				break

func vela() -> void:
	var a: Dictionary = POSES["sail"]
	var ps := poses_folha("sail")
	var frames := []
	var hands := []
	for i in ps.size():
		var p: Dictionary = ps[i]
		var im: Image = VC.naufragio(p.duplicate(true), "sail[%d]" % i)
		var inf: Dictionary = VC.last.duplicate()
		var hf: Vector2 = inf.get("hf", Vector2.ZERO)
		var hb: Vector2 = inf.get("hb", Vector2.ZERO)
		hands.append({"hand_front": [-roundf(hf.x), roundf(hf.y)], "hand_back": [-roundf(hb.x), roundf(hb.y)]})
		var cl: Dictionary = (a.cloth as Array)[i]
		if not cl.is_empty():
			# extensão por linha do capitão (acumulada de cima para baixo: o pano desce e alarga como um lençol)
			var ext := []
			var lo := 9999
			var hi := -1
			var topo := -1
			for y in FH:
				for x in FW:
					if im.get_pixel(x, y).a > 0.5:
						lo = mini(lo, x)
						hi = maxi(hi, x)
						if topo < 0:
							topo = y
				ext.append([lo, hi])
			var ytop := int(DPIV.y) + int(cl.top)
			var ybot := int(DPIV.y) + int(cl.bot)
			var abre := float(cl.get("open", 0.0))
			var ondula := float(cl.get("wave", 2.0))
			var sobe := float(cl.get("lift", 0.0))
			var cx := DPIV.x + 4.0
			var hw := float(cl.get("flat", 0.0))
			var dentro := func(x: int, y: int) -> bool:
				var bot := float(ybot) + sin(float(x) * 0.23 + float(i)) * ondula
				if y < ytop or float(y) > bot:
					return false
				if hw > 0.0:
					# pano esticado no ar (caindo ou subindo): retângulo com a barra ondulando
					return absf(float(x) - cx) < hw + sin(float(y) * 0.2 + float(i)) * 2.0
				var e: Array = ext[clampi(y, 0, FH - 1)]
				if int(e[1]) < 0:
					return false
				var r := 3.0 + maxf(0.0, float(y - topo)) * abre
				return float(x) >= float(e[0]) - r and float(x) <= float(e[1]) + r
			pano(im, dentro, i)
			# sombra do pano no chão
			if ybot >= int(DPIV.y) - 2:
				for x in range(int(cx) - 70, int(cx) + 80):
					if x >= 0 and x < FW and im.get_pixel(x, int(DPIV.y) + 1).a < 0.5 and posmod(x, 2) == 0:
						pass
		frames.append(flip(im))
	var sid := OPP + "_sail"
	var dir := OUT + "opponents/night_w4/"
	P.strip(frames).save_png(dir + sid + ".png")
	REG[sid] = {"action": "sail", "facing": "esquerda", "file": "res://assets/sprites/opponents/night_w4/%s.png" % sid,
		"fps": float(a.fps), "frames": int(a.n), "loop": false, "hold_last": true, "peak_frame": int(a.peak_frame),
		"frame_size": [FW, FH], "pivot": FPIV, "hands": hands,
		"note": "Fase 10c (Artista de Personagens): A VELA VIRA LENÇOL (vitória do vulto, relógio parado). Quadro inteiro 224x200 nos dois modos (é uma folha de momento, com o capitão e o pano juntos). 0 o capitão sentado (o fim do K.O.); 1 a vela solta cai do alto; 2 cobre a cabeça e os ombros; 3 (pico) cobre tudo, um lençol com as pontas do chapéu marcando; 4 assenta (é aqui que o vulto some, na tela); 5 o pano sobe puxado pelo mastro; 6 o capitão sentado olha em volta, o chapéu torto; 7 ele levanta a mão: 'isso aqui é terra firme?' (fica no último). " + str(a.get("_ideia", ""))}
	FR["sail"] = {"comp": frames, "hands": hands}

# ================================================================================================ retratos
func retrato() -> void:
	var ps := poses_folha("idle")
	var p: Dictionary = (ps[0] as Dictionary).duplicate(true)
	p.erase("anchor")
	var fr: Image = VC.naufragio(p, "retrato")
	var hd: Vector2 = VC.last.get("hd", Vector2(29, -102))
	var hc := DPIV + hd + V(2, -4)
	var crop: Image = fr.get_region(Rect2i(int(hc.x) - 16, int(hc.y) - 15, 32, 32))
	var bg := _fundo_retrato()
	bg.blend_rect(crop, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	bg.save_png(OUT + "opponents/portrait_night_w4.png")
	# silhueta: escura com o contorno de cima e UMA pista: a estrela-do-mar e o galão do chapéu de três pontas
	var sil := _fundo_retrato()
	var sl: Image = L.blank(32, 32)
	for y in 32:
		for x in 32:
			var c := crop.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var nm: String = VC.cn(c)
			if nm in ["br3", "y1", "y0"] and y < 12:
				sl.set_pixel(x, y, c)
			else:
				var te := y == 0 or crop.get_pixel(x, y - 1).a < 0.5
				sl.set_pixel(x, y, L.col("d2" if te else "ink"))
	sil.blend_rect(sl, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
	sil.save_png(OUT + "opponents/portrait_night_w4_silhouette.png")
	REG["portrait_night_w4"] = {"facing": "direita", "file": "res://assets/sprites/opponents/portrait_night_w4.png", "fps": 0.0,
		"frame_size": [32, 32], "frames": 1, "pivot": [0, 0],
		"note": "Retrato 32x32 (recorte do próprio sprite de luta), virado para a DIREITA (no HUD o adversário usa flip_h). Serve também de retrato do Dossiê, da prévia e do cartão CAPÍTULO FINAL. " + NOTA}
	REG["portrait_night_w4_silhouette"] = {"file": "res://assets/sprites/opponents/portrait_night_w4_silhouette.png", "fps": 0.0,
		"frame_size": [32, 32], "frames": 1, "pivot": [0, 0],
		"note": "Fase 10c (Artista de Personagens): silhueta do Dossiê/cartão antes de vencer = o recorte do retrato pintado de escuro com contorno em cima e UMA pista: o GALÃO do chapéu de três pontas e a ESTRELA-DO-MAR na copa ('o do chapéu com a estrela')."}
	FR["retrato"] = {"normal": bg, "sil": sil}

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
	acoes["signature"] = OPP + "_wave_break"
	BY["night_final"] = {"actions": acoes, "color": "b1", "facing": "esquerda", "name_hint": "Capitão Naufrágio",
		"portrait": "portrait_night_w4", "portrait_frame": "ui_portrait_frame_gold", "portrait_silhouette": "portrait_night_w4_silhouette",
		"pos": [346, 318], "profile": "FORTE", "scale": 1.3, "frame_mode": MODO,
		"_nota": "Fase 10c (Artista de Personagens). " + ("QUADRO DO DESIGNER (DN4): corpo 128x136, pivô (%d,%d); a âncora em camada por ação (anchor_layer, 224x200, pivô (139,192), mesmo índice de quadro, por cima do corpo; anchor_at = o olhal por quadro, anchor_z = atrás/na frente) e o pombo em camada (pombo_layer night_w4_pombo, 3 quadros, pombo_at e pombo_frame por quadro). " % [BPX, BPY] if MODO == "split" else "MODO FULL: quadro 224x200, pivô (139,192). ") + "As folhas da passiva A MARÉ: tide_call (aviso: chama a maré), wave_rise (ONDA SOBE, segura no pico), wave_break (ONDA QUEBRA, hit na coroa da âncora), low_tide (maré baixa: aberto; quadros 2-5 em loop). sail = a vela vira lençol (vitória do vulto). profile FORTE (decisão do Designer na 10c1: PESADO não existe). Poses em tools/art/poses_10c.py; corpo em tools/art/viloes10c_lib.gd; folhas em tools/art/make_sprites_fase10c.gd."}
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
func fileira(im: Image, frames: Array, x: int, y: int, k: int, nome: String, info: String) -> int:
	var bb := Rect2i()
	for i in frames.size():
		var b := bbox(frames[i])
		bb = b if i == 0 else bb.merge(b)
	bb = bb.grow(3)
	bb.size.y = maxi(bb.size.y, int(FPIV[1]) + 3 - bb.position.y)
	L.text(im, nome, x, y, "y1", 2, "ink")
	L.text(im, info, x, y + 22, "g3", 1, "ink")
	var xx := x + 230
	for i in frames.size():
		var card := painel(bb.size.x, bb.size.y)
		var fl: int = int(FPIV[1]) - bb.position.y
		L.R(card, 0, fl + 1, bb.size.x, bb.size.y - fl - 1, "d1")
		card.blend_rect(frames[i], bb, Vector2i.ZERO)
		var s: Image = P.scaled(card, k)
		blit(im, s, xx, y)
		L.text(im, str(i), xx + 3, y + 3, "white", 1, "ink")
		xx += s.get_width() + 4
	return y + bb.size.y * k + 12

func prancha(path: String) -> void:
	var W := 2600
	var H := 16000
	var im := painel(W, H, "d1")
	L.text(im, "10C - FOLHAS FINAIS DO CAPITÃO NAUFRÁGIO (NIGHT_W4), CHEFE FINAL DA LENDA - MODO " + MODO.to_upper() + " - 2X", 14, 10, "y1", 3, "ink")
	L.text(im, "GERADO POR CÓDIGO (tools/art/make_sprites_fase10c.gd + viloes10c_lib.gd + poses_10c.py). MESMA PALETA, SEM MODULATE. VIRADO PARA A ESQUERDA COMO NO JOGO. NO MODO SPLIT A PRANCHA MOSTRA O CORPO COM A CAMADA DA ÂNCORA POR CIMA (O QUE O JOGO VAI MONTAR).", 14, 42, "g3", 1, "ink")
	var y := 64
	for nome in POSES:
		if nome == "sail":
			continue
		var a: Dictionary = POSES[nome]
		var info := "%d Q. %.1f FPS%s%s%s" % [int(a.n), float(a.fps), " LOOP" if a.get("loop", false) else "",
			(" HIT %d" % int(a.hit_frame)) if a.has("hit_frame") else "", (" CHÃO %d" % int(a.ground_frame)) if a.has("ground_frame") else ""]
		y = fileira(im, FR[nome].comp, 14, y, 2, OPP + "_" + str(a.get("action", nome)), info)
	y = fileira(im, FR["sail"].comp, 14, y, 2, OPP + "_sail", "A VELA VIRA LENÇOL")
	# 1x no chão, com o vulto e o Cornélio
	y += 10
	L.text(im, "EM 1X NO MESMO CHÃO: O VULTO / O CORNÉLIO / O NAUFRÁGIO (GUARDA, CHAMA A MARÉ, ONDA SOBE, ONDA QUEBRA, MARÉ BAIXA, K.O.)", 14, y, "y1", 2, "ink")
	y += 26
	var chao := painel(1100, 210)
	L.R(chao, 0, 196, 1100, 14, "d1")
	var vul: Image = P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_body.png").get_region(Rect2i(0, 0, 112, 104))
	vul.blend_rect(P.load_png(R + "assets/sprites/ronda2a/vulto/fight_vulto_idle_disc_head_short.png").get_region(Rect2i(0, 0, 112, 104)), Rect2i(0, 0, 112, 104), Vector2i.ZERO)
	blit(chao, vul, 20 - 56 + 56, 196 - 98)
	var cor: Image = P.load_png(R + "assets/sprites/opponents/night_w3/night_w3_idle.png").get_region(Rect2i(0, 0, 128, 136))
	blit(chao, cor, 130, 196 - 130)
	var xx := 250
	for pr in [["idle", 0], ["tide_call", 3], ["wave_rise", 4], ["wave_break", 2], ["low_tide", 3], ["ko", 4]]:
		var fr: Image = FR[pr[0]].comp[pr[1]]
		blit(chao, fr, xx, 196 - 192)
		xx += 140 if pr[0] != "wave_break" else 170
	blit(im, chao, 14, y)
	y += 220
	# antes / depois
	L.text(im, "ANTES (AMOSTRA APROVADA) / DEPOIS (FOLHA FINAL): ROSTO EM 1X E 6X, PATAS DA ÂNCORA GIRADA (ONDA QUEBRA) E A CINTURA DE TRÁS NA GUARDA", 14, y, "y1", 2, "ink")
	y += 26
	var ad := antes_depois()
	blit(im, ad, 14, y)
	y += ad.get_height() + 16
	if MODO == "split":
		L.text(im, "CAMADAS: CORPO 128X136 (PIVÔ %d,%d) / CAMADA DA ÂNCORA 224X200 (PIVÔ 139,192) / CORPO + ÂNCORA + POMBO = O QUE O JOGO MONTA (ONDA QUEBRA, QUADRO 2, 3X)" % [BPX, BPY], 14, y, "y1", 2, "ink")
		y += 26
		var bq: Image = FR["wave_break"].body[2]
		var aq: Image = FR["wave_break"].anchor[2]
		var c1 := painel(BW, BH, "b0")
		blit(c1, bq, 0, 0)
		var c2 := painel(FW, FH, "b0")
		blit(c2, aq, 0, 0)
		var c3 := painel(FW, FH, "b0")
		blit(c3, FR["wave_break"].comp[2], 0, 0)
		var x3 := 14
		for c in [c1, c2, c3]:
			var s: Image = P.scaled(c, 3)
			blit(im, s, x3, y)
			x3 += s.get_width() + 20
		y += FH * 3 + 16
	# retratos
	L.text(im, "RETRATO E SILHUETA (32X32, 1X E 4X)", 14, y, "y1", 2, "ink")
	y += 26
	var rt: Dictionary = FR["retrato"]
	blit(im, rt.normal, 14, y)
	blit(im, rt.sil, 54, y)
	blit(im, P.scaled(rt.normal, 4), 100, y)
	blit(im, P.scaled(rt.sil, 4), 240, y)
	y += 140
	var notas := [
		"O QUE ENTROU: AS 9 AÇÕES DO RIG E AS 17 REAÇÕES DOS LUTADORES DA CHAVE (MESMOS NOMES, QUADROS E FPS DO NIGHT_W3), A PASSIVA A MARÉ EM 4 FOLHAS (TIDE_CALL = O AVISO, WAVE_RISE = ONDA SOBE, WAVE_BREAK = ONDA QUEBRA COM O HIT NA COROA DA ÂNCORA, LOW_TIDE = MARÉ BAIXA, ABERTO), A ENTRADA ('RIO À VISTA!'), A VITÓRIA (O POMBO POUSA NO CHAPÉU), O K.O. SENTADO E A VELA QUE VIRA LENÇOL.",
		"MOVIMENTO: A ABA DO CASACO E AS TRANÇAS SÃO MOLAS PUXADAS PELO QUADRIL E PELA CABEÇA (VÃO ATRÁS, PASSAM DO PONTO E VOLTAM); NAS FOLHAS EM LOOP A MOLA RODA 2 VEZES PARA EMENDAR. O POMBO SE ASSUSTA NO GOLPE, VOA ATRÁS DO ALVO COM ATRASO E VOLTA PARA O OMBRO.",
		"RETOQUES DA AMOSTRA: O OLHO PINTADO TEM PUPILA ESCURA E ÍRIS (LÊ EM 1X); A BOCA NA BARBA TEM SOMBRA; AS PATAS DA ÂNCORA TÊM ESPESSURA MÍNIMA (NÃO SOMEM GIRADAS); A GUARDA CARREGA O PESO NA PERNA DE TRÁS COM AS DOBRAS NA CINTURA DE TRÁS; A GALOCHA E A BARRA DO CASACO FUNCIONAM SENTADO E DEITADO.",
	]
	for n in notas:
		L.text(im, n, 14, y, "white", 1, "ink")
		y += 14
	im.get_region(Rect2i(0, 0, W, y + 10)).save_png(path)

func antes_depois() -> Image:
	var ps := poses_folha("idle")
	var p0: Dictionary = ps[0]
	var pq: Dictionary = poses_folha("wave_break")[2]
	var out := painel(2200, 520, "d1")
	var x := 0
	for an in [true, false]:
		VC.antes = an
		var pp := p0.duplicate(true)
		if an:
			pp["waist_load"] = 0.0
			pp["hip"] = V(0, -43)
		var g: Image = flip(VC.naufragio(pp, "ad guarda"))
		var hd: Vector2 = VC.last.get("hd", Vector2.ZERO)
		var q: Image = flip(VC.naufragio(pq.duplicate(true), "ad quebra"))
		# rosto 1x e 6x
		var hc := Vector2(FW - 1 - (DPIV.x + hd.x), DPIV.y + hd.y)
		var rc := Rect2i(int(hc.x) - 16, int(hc.y) - 16, 32, 34)
		var rosto := painel(32, 34)
		rosto.blend_rect(g, rc, Vector2i.ZERO)
		blit(out, rosto, x, 0)
		blit(out, P.scaled(rosto, 6), x + 40, 0)
		# âncora girada
		var bq := bbox(q)
		var aq := painel(90, 70)
		aq.blend_rect(q, Rect2i(bq.position.x - 2, int(DPIV.y) - 64, 90, 70), Vector2i.ZERO)
		blit(out, P.scaled(aq, 3), x + 250, 0)
		# cintura de trás
		var cz := painel(60, 50)
		cz.blend_rect(g, Rect2i(int(FPIV[0]) - 18, int(DPIV.y) - 80, 60, 50), Vector2i.ZERO)
		blit(out, P.scaled(cz, 4), x + 250, 220)
		L.text(out, "ANTES" if an else "DEPOIS", x, 480, "y1", 2, "ink")
		x += 560
	VC.antes = false
	return out

# ================================================================================================ main
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	OUT = args[1].replace("\\", "/").trim_suffix("/") + "/"
	if args.size() > 2:
		MODO = args[2]
	BPX = BW - 1 - (int(DPIV.x) - DX0)
	L = load(R + "tools/art/pixel_lib.gd").new()
	P = load(R + "tools/art/personagem_lib.gd").new(L)
	VC = load(R + "tools/art/viloes10c_lib.gd").new(L, P, R)
	POSES = (JSON.parse_string(FileAccess.get_file_as_string(R + "tools/art/poses_10c.json")) as Dictionary).anims
	var so := []
	if args.size() > 4:
		so = args[4].split(",")
	DirAccess.make_dir_recursive_absolute(OUT + "opponents/night_w4/")
	folha_pombo()
	for nome in POSES:
		if nome == "sail":
			continue
		if not so.is_empty() and not (nome in so):
			continue
		gerar(nome)
		salvar(nome)
		print("ok ", nome)
	if so.is_empty() or "sail" in so:
		vela()
	retrato()
	registro()
	if args.size() > 3 and args[3] != "" and so.is_empty():
		prancha(args[3])
	for l in report:
		print(l)
	for l in P.log_lines:
		if String(l).begins_with("AVISO"):
			print(l)
	print("ok fim ", OUT)
	quit()
