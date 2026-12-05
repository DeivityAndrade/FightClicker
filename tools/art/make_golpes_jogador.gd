extends SceneTree
## Gera os GOLPES do lutador do jogador a partir de tools/art/golpes.json (poses em dados), pelo mesmo esqueleto
## com IK de make_sprites_jogador.gd (personagem_lib.gd), com as 5 luvas (velha, L1 a L4). Não mexe nas folhas existentes.
## Para criar ou ajustar um golpe: edite golpes.json e rode de novo (nada de código).
## Rodar headless a partir de uma pasta temporária com um project.godot vazio (nunca no projeto):
##   godot --headless --path <pasta_tmp> --script <repo>/tools/art/make_golpes_jogador.gd -- <saida> [golpe ...]
## Escreve em <saida>: fight/fight_player_<golpe>[_glove_lN].png e golpes_manifest.json (entradas prontas para o
## assets/sprites/manifest.json: quadros, fps, pivô, hit_frame, hit_point e MÃOS por quadro).
## Convenções e chaves de pose: ver "_sobre" em golpes.json. Os adversários reaproveitam as mesmas poses.

const FW := 112
const FH := 104
const PIVOT := [56, 98]
const POSE_BASE := {"hip": [0, -37], "top": [2, -61], "toef": [15, -1], "toeb": [-3, -1]}
# Garagem (3/4, 48x72, pivô (22,67)): pose-base de make_sprites_jogador.gd (gpose). Cada quadro do JSON só diz o que muda.
const GPOSE_BASE := {"hip": [0, -31], "top": [1, -50], "head": [1, -57], "sl": [-7, -47], "sr": [8, -47],
	"hl": [-8, -50], "hr": [10, -51], "el": [-9, -40], "er": [10, -40], "toel": [-1, 0], "toer": [10, 0]}

const GLOVES := {
	"": {"name": "Luva velha", "style": "old", "ramp": ["r0", "r1", "r2"]},
	"_glove_l1": {"name": "Luva de lona", "style": "lona", "ramp": ["br3", "cream", "white"]},
	"_glove_l2": {"name": "Luva de couro", "style": "couro", "ramp": ["r0", "br1", "br2"]},
	"_glove_l3": {"name": "Luva de marca", "style": "marca", "ramp": ["d1", "d2", "g0"]},
	"_glove_l4": {"name": "Luva de competição", "style": "campeao", "ramp": ["b1", "b2", "b3"]},
}

## Fase 6a: quem veste o corpo. FC_LUTADOR=disc gera o discípulo padrão (arquivos e ids com "_disc" no fim);
## sem a variável, o 1º lutador (os arquivos de sempre).
var QUEM := "disc" if OS.get_environment("FC_LUTADOR") == "disc" else "primeiro"
var SUF := "_disc" if QUEM == "disc" else ""
## Fase 6b1: FC_LUTADOR=disc + FC_CAMADAS=1 grava também o discípulo EM CAMADAS em <saida>/disciple/ (ver personagem_lib.gd).
var CAMADAS := OS.get_environment("FC_CAMADAS") == "1" and QUEM == "disc"
var cam_meta := {}
var cam_store := {}

var L
var P
var out_dir := ""
var report: Array = []
var entradas := {}


## Quadro do JSON -> pose do rig (pares [x, y] viram Vector2; o resto passa direto).
func pose_do_quadro(q: Dictionary) -> Dictionary:
	var p := {}
	for k in POSE_BASE:
		p[k] = vec(POSE_BASE[k])
	for k in q:
		if (k as String).begins_with("_"):
			continue
		var v: Variant = q[k]
		p[k] = vec(v) if (v is Array and (v as Array).size() == 2) else v
	return p


func vec(a: Variant) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


func gpose_do_quadro(q: Dictionary) -> Dictionary:
	var p := {}
	for k in GPOSE_BASE:
		p[k] = vec(GPOSE_BASE[k])
	for k in q:
		if (k as String).begins_with("_"):
			continue
		var v: Variant = q[k]
		p[k] = vec(v) if (v is Array and (v as Array).size() == 2) else v
	# Luva da garagem: o rig usa "up" (de pé) quando ninguém diz nada. Se a pose mexe na mão, a luva tem que acompanhar o
	# antebraço ("" = automático, pela direção cotovelo -> mão); só a guarda parada fica com a luva de pé.
	if q.has("hl") and not q.has("gkl"):
		p["gkl"] = ""
	if q.has("hr") and not q.has("gkr"):
		p["gkr"] = ""
	# Cotovelo: se a pose mexe na mão e não diz o cotovelo, o IK acha (comprimento do braço sempre constante).
	# Cotovelo fixo com a mão longe dele esticava o antebraço (30 px em vez de ~10).
	if q.has("hl") and not q.has("el"):
		p.erase("el")
	if q.has("hr") and not q.has("er"):
		p.erase("er")
	# Fase 7a2: "prop" = panfletos da Panfletagem ("stack" = maço na mão esquerda da tela; "give" = maço + 1 panfleto na direita).
	if q.has("prop"):
		var kind: String = q.prop
		p.erase("prop")
		p["end"] = func(lib, _O: Vector2, ctx: Dictionary) -> void: panfletos(lib, ctx, kind)
	return p


## Fase 7a2: papel atrás dos dedos (não pinta por cima da mão: o polegar fica na frente = segurando).
func papel(lib, c: Vector2, w: int, h: int, marca: bool) -> void:
	var x0 := int(round(c.x)) - w / 2
	var y0 := int(round(c.y)) - h + 2
	for yy in h:
		for xx in w:
			var x := x0 + xx
			var y := y0 + yy
			if x < 0 or y < 0 or x >= lib.cw or y >= lib.ch:
				continue
			var idv: int = lib.ids[y * lib.cw + x]
			if idv == lib.NEAR_GLOVE or idv == lib.NEAR_GLOVE_TOP + 1:
				continue
			var cor := "white"
			if yy == h - 1 or xx == w - 1:
				cor = "cream"
			if marca and yy >= 1 and yy <= 3 and xx == 1:
				cor = "b1"          # o R da Raízes (carimbo azul), 1 px de largura
			if marca and yy == 1 and xx == 2:
				cor = "b1"
			lib.put(x, y, cor, lib.NEAR_GLOVE_TOP + 2)


func panfletos(lib, ctx: Dictionary, kind: String) -> void:
	papel(lib, ctx.hl + Vector2(0, 1), 5, 7, true)
	if kind == "give":
		papel(lib, ctx.hr + Vector2(2, 0), 4, 6, true)


## Golpes do TREINO (garagem): mesma ideia, visão 3/4. Devolve [quadros, ponto de contato relativo ao pivô].
func gen_garage(b: Dictionary, nome: String, g: Dictionary, suffix: String) -> Array:
	var frames := []
	var contato := Vector2.ZERO
	var i := 0
	for q in g.frames:
		var p := gpose_do_quadro(q)
		var dxg := float(p.get("dx", 0.0))
		# 7b1: "frame_size" no golpe = quadro mais largo (o chute no saco comprido passa dos 48 px); o pivô continua (22,67)
		var fsz: Array = g.get("frame_size", [48, 72])
		# P2c: pivô do quadro vem do golpe (todos os antigos têm [22, 67]: resultado igual)
		var pv: Array = g.get("pivot", [22, 67])
		frames.append(P.garage_frame(b, p, "fighter_%s%s[%d]" % [nome, suffix, i], Vector2i(int(fsz[0]), int(fsz[1])), Vector2(float(pv[0]) + dxg, float(pv[1]))))
		if i == int(g.hit_frame):
			contato = p[g.hit_hand] + Vector2(dxg, 0.0)
		i += 1
	return [frames, contato]


func entrada_garage(nome: String, g: Dictionary, suffix: String, contato: Vector2) -> Dictionary:
	var fs: Array = g.foco_saco
	return {
		"file": "res://assets/sprites/characters/fighter_%s%s.png" % [nome, suffix],
		"frame_size": g.get("frame_size", [48, 72]), "frames": g.frames.size(), "fps": g.fps, "pivot": g.pivot, "loop": false,
		"positions": {"foco_saco": fs}, "facing": "direita", "hit_frame": g.hit_frame,
		"hit_point": [fs[0] + contato.x, fs[1] + contato.y],
	}


# ---------------------------------------------------------------- PULAR CORDA (6 quadros, corda em 2 camadas)
# Corpo: garage_frame com a pose do JSON. Corda: curva de Bézier entre as duas luvas cujo ápice depende do ângulo "phi"
# (0 = em cima, 90 = na frente na horizontal, 180 = embaixo dos pés, 270 = atrás). Entre 190 e 340 graus a corda passa
# ATRÁS do personagem (camada _back); nos outros quadros ela passa na FRENTE, por cima do corpo (camada da frente).
const ROPES := {
	"rope_l0_swing": [217, 205, 180], "rope_l1_swing": [77, 123, 179],
	"rope_l0_swing_gym": [212, 71, 58], "rope_l1_swing_gym": [90, 102, 118],
}
const INK := Color8(20, 16, 26)
const ROPE_PIVOT := Vector2(22, 75)


func corda_pose(q: Dictionary) -> Dictionary:
	var p := {}
	for k in GPOSE_BASE:
		p[k] = vec(GPOSE_BASE[k])
	p.erase("el")
	p.erase("er")
	p["toel"] = Vector2(-2, 0)
	p["toer"] = Vector2(7, 0)
	p["gkl"] = ""
	p["gkr"] = ""
	p["pl"] = Vector2(-1, 0.4)
	p["pr"] = Vector2(1, 0.4)
	p["kl"] = Vector2(0.4, 0)
	p["kr"] = Vector2(0.6, 0)
	for k in q:
		if (k as String).begins_with("_") or k in ["phi", "slack", "layer", "rest", "bulge"]:
			continue
		var v: Variant = q[k]
		p[k] = vec(v) if (v is Array and (v as Array).size() == 2) else v
	return p


func corda_camada(q: Dictionary) -> String:
	if q.has("layer"):
		return str(q.layer)
	if bool(q.get("rest", false)):
		return "front"
	var c := fposmod(float(q.phi), 360.0)
	return "back" if (c > 190.0 and c < 340.0) else "front"


func gen_corda_corpo(b: Dictionary, g: Dictionary, suffix: String) -> Array:
	var frames := []
	var i := 0
	for q in g.frames:
		frames.append(P.garage_frame(b, corda_pose(q), "fighter_rope%s[%d]" % [suffix, i], Vector2i(48, 80), ROPE_PIVOT))
		i += 1
	return frames


func corda_sheet(g: Dictionary, rgb: Array, camada: String) -> Image:
	var n: int = g.frames.size()
	var sheet := Image.create(48 * n, 80, false, Image.FORMAT_RGBA8)
	var cor := Color8(rgb[0], rgb[1], rgb[2])
	for i in n:
		var q: Dictionary = g.frames[i]
		if corda_camada(q) != camada:
			continue
		var hl := ROPE_PIVOT + vec(q.hl)
		var hr := ROPE_PIVOT + vec(q.hr)
		var hm := (hl.y + hr.y) * 0.5
		# Fase 5.1: a corda é UM laço só, do mesmo formato nas duas camadas, girando em volta do eixo das mãos:
		#  - altura do ápice = raio x cos(phi) (37 px para cima, 29 para baixo, como antes);
		#  - o laço é mais largo que as mãos ("bulge" px a mais de cada lado, no meio da subida), como uma corda de verdade
		#    girando. Antes a barriga era 6 px atrás e 2 na frente (a corda mudava de largura ao trocar de camada) e, quando
		#    passava atrás do corpo, ficava escondida atrás das luvas e dos braços: parecia solta das mãos (QA da Fase 5).
		#  - "rest": true = repouso. A corda não gira: cai a prumo das duas luvas até o chão e descansa na frente dos pés
		#    (sem barriga). Substitui o "slack" (laço curto e frouxo na altura do joelho, o outro quadro torto).
		var pts := {}
		if bool(q.get("rest", false)):
			var chao := ROPE_PIVOT.y + float(g.get("rest_floor", 1.0))
			var cx := (hl.x + hr.x) * 0.5
			var a2 := (hr.x - hl.x) * 0.5
			var e := 2.0 / float(g.get("rest_n", 4.0))
			for k in 601:
				var th := PI * float(k) / 600.0
				var yy := lerpf(hl.y, hr.y, float(k) / 600.0) + (chao - hm) * pow(absf(sin(th)), e)
				var xx := cx - a2 * signf(cos(th)) * pow(absf(cos(th)), e)
				pts[Vector2i(roundi(xx), roundi(yy))] = true
		else:
			var apex: float
			if q.has("slack"):
				apex = hm + float(q.slack)
			else:
				var ang := deg_to_rad(float(q.phi))
				var c := cos(ang)
				apex = hm - (float(g.get("r_up", 37.0)) if c > 0.0 else float(g.get("r_down", 29.0))) * c
			# com a corda quase na horizontal (na frente do peito) a barriga some: senão viram dois ganchos ao lado das luvas
			var bul := float(q.get("bulge", g.get("bulge", 13.0))) * clampf((absf(apex - hm) - 8.0) / 6.0, 0.0, 1.0)
			var cx := (hl.x + hr.x) * 0.5
			var a2 := (hr.x - hl.x) * 0.5
			for k in 601:
				var u := float(k) / 600.0
				var th := PI * u
				var s := sin(th)
				var xx := cx - (a2 + bul * s) * signf(cos(th)) * pow(absf(cos(th)), 0.8)
				var yy := lerpf(hl.y, hr.y, u) + (apex - hm) * s
				pts[Vector2i(roundi(xx), roundi(yy))] = true
		var tinta := {}
		for pt in pts:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not pts.has(pt + d):
					tinta[pt + d] = true
		for pt in tinta:
			_pixel(sheet, i * 48 + pt.x, pt.y, INK)
		for pt in pts:
			_pixel(sheet, i * 48 + pt.x, pt.y, cor)
	return sheet


func _pixel(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


func entrada_corda(arquivo: String, g: Dictionary, nota: String) -> Dictionary:
	return {
		"file": arquivo, "frame_size": g.frame_size, "frames": g.frames.size(), "fps": g.fps, "pivot": g.pivot,
		"loop": false, "positions": {"foco_corda": g.foco_corda}, "facing": "direita", "hit_frame": g.hit_frame,
		"frames_note": nota,
	}


# ---------------------------------------------------------------- quadros-chave -> quadros (interpolação suavizada)
func suave(u: float, modo: String) -> float:
	match modo:
		"in":
			return u * u
		"out":
			return 1.0 - (1.0 - u) * (1.0 - u)
		"inout":
			return u * u * (3.0 - 2.0 * u)
	return u


## Cadeia cinética do soco: a força sobe do chão (pé de trás -> quadril -> tronco -> ombro -> mão), então cada parte do corpo
## chega ao alvo em momentos diferentes. `lag` (0 a ~0.5, por propriedade, no "lag" do golpe) atrasa a parte: no golpe (chegada
## "in") a mão sai por último e acelera no fim; na recuperação (chegada "out") o atraso inverte e a mão volta ANTES do corpo
## (o braço recolhe mais rápido do que foi). Nos chaves, todas as partes se encontram exatamente.
func u_parte(lin: float, modo: String, lag: float) -> float:
	var l := lin
	if lag > 0.0:
		if modo == "out":
			l = clampf(lin * (1.0 + lag), 0.0, 1.0)
		else:
			l = clampf((lin - lag) / (1.0 - lag), 0.0, 1.0)
	return suave(l, modo)


## Se o golpe tem "keys" + "n", cria g.frames com n quadros: entre dois chaves, números e pares [x, y] são interpolados com a
## suavização do chave de chegada; o resto (texto, verdadeiro/falso) vale o do chave de partida até chegar ao próximo.
func expandir(g: Dictionary) -> void:
	if not g.has("keys"):
		return
	var keys: Array = g.keys
	var n := int(g.n)
	var frames := []
	for i in n:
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
		if float(k0.at) == float(i):
			q["_hold"] = int(k0.get("hold", 0))  # quadro-chave com "hold": o quadro se repete (impacto segurado)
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
	# Segura os quadros pedidos (hold = repetições extras, como o `len` por quadro do Punch Club) e refaz o índice do contato.
	var final := []
	var mapa := {}
	for i in frames.size():
		mapa[i] = final.size()
		var rep := 1 + int(frames[i].get("_hold", 0))
		var q2: Dictionary = (frames[i] as Dictionary).duplicate()
		q2.erase("_hold")
		for r in rep:
			final.append(q2.duplicate())
	g["frames"] = final
	g["hit_frame"] = mapa[int(g.hit_frame)]
	if g.has("hit_hand"):
		pass
	elif g.has("hit_key") and final.size() > int(g.hit_frame) and final[int(g.hit_frame)].has(str(g.hit_key)):
		# 7b1: contato que não é a luva (canela, joelho): o quadro traz o ponto em "hit_key" (ex.: "hc"), com o deslize do corpo
		var fk: Dictionary = final[int(g.hit_frame)]
		var hk: Array = fk[str(g.hit_key)]
		g["hit_point"] = [float(hk[0]) + float(fk.get("dx", 0.0)), float(hk[1])]
	elif final.size() > int(g.hit_frame) and final[int(g.hit_frame)].has("hf"):
		var fq: Dictionary = final[int(g.hit_frame)]
		g["hit_point"] = [float(fq.hf[0]) + float(fq.get("dx", 0.0)), float(fq.hf[1])]  # onde a luva está no contato (com o deslize do corpo)


## Rastro (smear) do golpe: faixa clara entre a posição da luva no quadro anterior e a atual, só onde o quadro está vazio
## (nunca por cima do corpo). Para antes da luva, para ela continuar legível.
func rastro(im: Image, a: Vector2, b: Vector2) -> void:
	var d := b - a
	var comp := d.length() - 5.0
	if comp < 5.0:
		return
	var dir := d.normalized()
	var passos := int(comp)
	for st in passos:
		var t := float(st) / float(passos)
		var pos := a + dir * (comp * t)
		var alfa := 0.2 + 0.7 * t
		for off in [0, 1]:
			var x := roundi(pos.x)
			var y := roundi(pos.y) + int(off)
			if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height() and im.get_pixel(x, y).a < 0.5:
				im.set_pixel(x, y, Color(1, 1, 1, alfa))


func make_build(suffix: String) -> Dictionary:
	var g: Dictionary = GLOVES[suffix]
	var o: Dictionary = P.identidade(QUEM)
	o.merge({"glove": g.style, "glove_ramp": g.ramp}, true)
	return P.build(o)


func gen(b: Dictionary, nome: String, g: Dictionary, suffix: String) -> Array:
	var frames := []
	var piv := Vector2(PIVOT[0], PIVOT[1])
	var i := 0
	var mao_antes := Vector2.ZERO
	for q in g.frames:
		var p := pose_do_quadro(q)
		var tag := "fight_player_%s%s[%d]" % [nome, suffix, i]
		var origem := piv + Vector2(float(p.get("dx", 0.0)), 0.0)  # o corpo todo desliza (como o x/y por quadro do Punch Club)
		var im: Image = P.fight_frame(b, p, tag, Vector2i(FW, FH), origem)
		var hfp: Vector2 = origem + p.hf
		if bool(p.get("smear", false)) and i > 0:
			rastro(im, mao_antes, hfp)
			if CAMADAS:
				P.capture_sync_last(im)
		mao_antes = hfp
		var idf: int = P.ids[int(hfp.y) * FW + int(hfp.x)]
		if idf != P.NEAR_GLOVE:
			report.append("AVISO %s: mão da frente %s não cai na luva (id %d)" % [tag, str(p.hf), idf])
		frames.append(im)
		i += 1
	return frames


func entrada(nome: String, g: Dictionary, suffix: String) -> Dictionary:
	var maos := []
	for q in g.frames:
		var dx := float(q.get("dx", 0.0))
		var qf: Array = q.get("hf", [14, -58])
		var qb: Array = q.get("hb", [5, -61])
		maos.append({"hand_front": [float(qf[0]) + dx, float(qf[1])], "hand_back": [float(qb[0]) + dx, float(qb[1])]})
	return {
		"file": "res://assets/sprites/fight/fight_player_%s%s.png" % [nome, suffix],
		"frame_size": [FW, FH], "frames": g.frames.size(), "fps": g.fps, "pivot": PIVOT, "loop": false,
		"facing": "direita", "action": nome, "hit_frame": g.hit_frame, "hit_point": g.get("hit_point", [0, 0]), "hands": maos,
	}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0].trim_suffix("/") + "/"
	var so_estes := args.slice(1)
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	DirAccess.make_dir_recursive_absolute(out_dir + "fight")
	# Fase 7a1: FC_GOLPES=<arquivo .json> lê outro arquivo de poses (ex.: tools/art/golpes_7a1.json, Jiu-jitsu); sem a variável, golpes.json.
	var arq_golpes := OS.get_environment("FC_GOLPES")
	if arq_golpes == "":
		arq_golpes = base + "/golpes.json"
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(arq_golpes))
	var todos: Dictionary = dados.moves
	for nm in todos:
		expandir(todos[nm])
	for nm in dados.get("garage", {}):
		expandir(dados.garage[nm])
	var reacoes: Dictionary = dados.get("reactions", {})
	for nm in reacoes:
		expandir(reacoes[nm])
	var garagem: Dictionary = dados.get("garage", {})
	var corda: Dictionary = dados.get("rope", {}).get("corda", {})
	DirAccess.make_dir_recursive_absolute(out_dir + "characters")
	var cam_dir := out_dir + "disciple/"
	if CAMADAS:
		P.use_keys()
		P.capture = true
		DirAccess.make_dir_recursive_absolute(cam_dir)
	for gsuf in GLOVES:
		var b := make_build(gsuf)
		var suffix: String = gsuf + SUF
		for nome in todos:
			if not so_estes.is_empty() and not (nome in so_estes):
				continue
			var g: Dictionary = todos[nome]
			var fr := gen(b, nome, g, suffix)
			P.strip(fr).save_png(out_dir + "fight/fight_player_%s%s.png" % [nome, suffix])
			entradas["fight_player_%s%s" % [nome, suffix]] = entrada(nome, g, suffix)
			if CAMADAS:
				cam_meta["fight_player_" + nome] = P.save_layer_sheet(P.capture_take(), cam_dir, "fight_player_" + nome, gsuf, cam_store, report)
		if not corda.is_empty() and (so_estes.is_empty() or "corda" in so_estes):
			var frc := gen_corda_corpo(b, corda, suffix)
			P.strip(frc).save_png(out_dir + "characters/fighter_rope%s.png" % suffix)
			if CAMADAS:
				cam_meta["fighter_rope"] = P.save_layer_sheet(P.capture_take(), cam_dir, "fighter_rope", gsuf, cam_store, report)
			entradas["fighter_rope%s" % suffix] = entrada_corda("res://assets/sprites/characters/fighter_rope%s.png" % suffix, corda,
				"6 quadros, um giro por clique (ver tools/art/golpes.json, bloco rope). Desenhar rope_lN_swing_back ATRÁS e rope_lN_swing NA FRENTE, mesmo quadro e mesmo pivô. Quadro 5 = repouso.")
		for nome in reacoes:
			if not so_estes.is_empty() and not (nome in so_estes):
				continue
			var gr: Dictionary = reacoes[nome]
			P.strip(gen(b, nome, gr, suffix)).save_png(out_dir + "fight/fight_player_%s%s.png" % [nome, suffix])
			if CAMADAS:
				cam_meta["fight_player_" + nome] = P.save_layer_sheet(P.capture_take(), cam_dir, "fight_player_" + nome, gsuf, cam_store, report)
			var er := entrada(nome, gr, suffix)
			er.erase("hit_frame")
			er.erase("hit_point")
			er["action"] = nome
			if gr.has("ground_frame"):
				er["ground_frame"] = gr.ground_frame
			if gr.has("loop"):
				er["loop"] = gr.loop   # 7a1: poses paradas no chão (ground_top_idle) repetem
			entradas["fight_player_%s%s" % [nome, suffix]] = er
		for nome in garagem:
			if not so_estes.is_empty() and not (nome in so_estes):
				continue
			var g: Dictionary = garagem[nome]
			var r := gen_garage(b, nome, g, suffix)
			P.strip(r[0]).save_png(out_dir + "characters/fighter_%s%s.png" % [nome, suffix])
			if CAMADAS:
				cam_meta["fighter_" + nome] = P.save_layer_sheet(P.capture_take(), cam_dir, "fighter_" + nome, gsuf, cam_store, report)
			entradas["fighter_%s%s" % [nome, suffix]] = entrada_garage(nome, g, suffix, r[1])
	if QUEM == "primeiro" and not corda.is_empty() and (so_estes.is_empty() or "corda" in so_estes):
		DirAccess.make_dir_recursive_absolute(out_dir + "equipment")
		for nome in ROPES:
			var frente := corda_sheet(corda, ROPES[nome], "front")
			var atras := corda_sheet(corda, ROPES[nome], "back")
			var nome_costas: String = (nome as String).replace("_swing", "_swing_back")
			frente.save_png(out_dir + "equipment/%s.png" % nome)
			atras.save_png(out_dir + "equipment/%s.png" % nome_costas)
			entradas[nome] = entrada_corda("res://assets/sprites/equipment/%s.png" % nome, corda,
				"Corda NA FRENTE do personagem (desenhar POR CIMA do lutador), 6 quadros sincronizados com fighter_rope.")
			entradas[nome_costas] = entrada_corda("res://assets/sprites/equipment/%s.png" % nome_costas, corda,
				"Corda ATRÁS do personagem (desenhar POR BAIXO do lutador), 6 quadros sincronizados com fighter_rope.")
	if CAMADAS:
		var fm := FileAccess.open(cam_dir + "camadas_golpes.json", FileAccess.WRITE)
		fm.store_string(JSON.stringify(cam_meta, "\t"))
		fm.close()
	var expandidas := {}
	for nome in reacoes:
		expandidas[nome] = {"fps": reacoes[nome].fps, "frames": reacoes[nome].frames, "ground_frame": reacoes[nome].get("ground_frame", -1)}
		if bool(reacoes[nome].get("attack", false)):   # 7a1: golpe de adversário descrito como reação (ground_punch): leva o contato
			expandidas[nome]["attack"] = true
			expandidas[nome]["hit_frame"] = reacoes[nome].hit_frame
			expandidas[nome]["hit_point"] = reacoes[nome].get("hit_point", [0, 0])
		if reacoes[nome].has("loop"):
			expandidas[nome]["loop"] = reacoes[nome].loop
	var fx := FileAccess.open(out_dir + "reacoes_expandidas.json", FileAccess.WRITE)
	fx.store_string(JSON.stringify(expandidas))
	fx.close()
	var f := FileAccess.open(out_dir + "golpes_manifest.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(entradas, "\t"))
	f.close()
	var r := FileAccess.open(out_dir + "relatorio.txt", FileAccess.WRITE)
	for l in P.log_lines:
		r.store_line(l)
	r.store_line("---- conferência")
	for l in report:
		r.store_line(l)
	r.close()
	for l in P.log_lines:
		if (l as String).begins_with("AVISO"):
			print(l)
	for l in report:
		print(l)
	print("ok: %d folhas" % entradas.size())
	quit()
