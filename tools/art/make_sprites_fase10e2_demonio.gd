extends SceneTree
## Fase 10e2 (Artista de Personagens): FOLHA do DONO DO TORNEIO (opp_sec_demonio): o CAÇADOR (fase 1), a TROCA de fase e o
## DEMÔNIO (fase 2). Proposta A "O SOBRETUDO", v3 aprovada pelo dono ("legal") + aviso do saque corrigido (pose de duelo).
## Biblioteca: tools/art/demonio10e2_folha_lib.gd (motor do urso v2 / PRENSA / Vigia; só as 45 cores; sem modulate).
## Aqui ficam as POSES como dados (quadro 176x152, chão 146, desenhado virado para a DIREITA; a folha espelha) e as pranchas.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10e2_demonio.gd -- <repo> [<saida>]
## Grava em <saida>/:
##   assets/sprites/opponents/opp_sec_demonio/opp_sec_demonio_cacador_<ação>.png (fase 1), opp_sec_demonio_<ação>.png (fase 2),
##   opp_sec_demonio_troca_<etapa>.png, opp_sec_demonio_ko.png, opp_sec_demonio_pistola.png (objeto de cena da mesa),
##   assets/sprites/opponents/portrait_opp_sec_demonio(_silhouette|_f2).png, tools/art/fase10e2_dono_sprites.json,
##   docs/arte/mockups/fase10e2_demonio_folha_x3.png, _folha_1x.png, _folha_hangar.png.
## NADA no manifest (o UI/UX copia do JSON). Os tempos do aviso e do agarrão são PROVISÓRIOS (o Designer fecha).

const OPP := "opp_sec_demonio"
const PIVO := Vector2i(96, 146)    # depois de espelhar (desenho: x 79) = sola, entre os pés
const ALVO_PEITO := Vector2(116, 90)   # peito do lutador no quadro do demônio (desenho), na distância de luta
const MESA := Vector2i(546, 311)
const PEITO_LUTADOR := Vector2i(293, 265)
const CX := 360
const FEET := 318

var L
var D
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func com(P: Dictionary, over: Dictionary) -> Dictionary:
	var Q := P.duplicate(true)
	for k in over:
		Q[k] = over[k]
	return Q

## tira cabeça e chapéu fixos (a biblioteca calcula pelo pescoço)
func limpa(P: Dictionary, shear := 0.0) -> Dictionary:
	var Q := P.duplicate(true)
	if not Q.get("deitado", false):
		Q.erase("cab")
		if Q.get("chapeu") != null:
			Q.erase("chapeu")
	Q["shear"] = shear
	return Q

const CIMA := ["shN", "shF", "hN", "hF"]
func sobe(P0: Dictionary, d: Vector2) -> Dictionary:
	var P := limpa(P0, float(P0.get("shear", 0.0)))
	for k in CIMA:
		P[k] = (P[k] as Vector2) + d
	var pe: Array = P.peito
	P.peito = [(pe[0] as Vector2) + d, pe[1], pe[2]]
	var pc: Array = P.pescoco
	P.pescoco = [(pc[0] as Vector2) + d, (pc[1] as Vector2) + d]
	return P

func move(P0: Dictionary, d: Vector2) -> Dictionary:
	var P := sobe(P0, d)
	for k in ["hip", "hipN", "hipF"]:
		P[k] = (P[k] as Vector2) + d
	var b: Array = P.barriga
	P.barriga = [(b[0] as Vector2) + d, b[1]]
	return P

func maos(P: Dictionary, d: Vector2) -> Dictionary:
	return com(P, {"hN": (P.hN as Vector2) + d, "hF": (P.hF as Vector2) + d})

func gira(P: Dictionary, g: float) -> Dictionary:
	var pe: Array = P.peito
	return com(P, {"peito": [pe[0], pe[1], float(pe[2]) + g]})

## fase 1 -> fase 2: o mesmo gesto no corpo maior (escala 1,15 em volta do pivô, ombros mais largos, tronco do demônio)
func f2(P0: Dictionary) -> Dictionary:
	var P := limpa(P0)
	P.erase("shear")
	P.erase("chapeu_solto")
	P.erase("tilintar")
	P["forma"] = 2
	var piv := V(79, 146)
	for k in ["hip", "hipN", "hipF", "fN", "fF", "shN", "shF", "hN", "hF"]:
		var p: Vector2 = piv + ((P[k] as Vector2) - piv) * 1.15
		if k in ["fN", "fF"] and p.y > 138.0:
			p.y = 140.0
		P[k] = p
	P.shN = (P.shN as Vector2) + V(3, 0)
	P.shF = (P.shF as Vector2) + V(-3, 0)
	var pe: Array = P.peito
	P.peito = [piv + ((pe[0] as Vector2) - piv) * 1.15, V(15.0, 12.5), pe[2]]
	var b: Array = P.barriga
	P.barriga = [piv + ((b[0] as Vector2) - piv) * 1.15, V(10.5, 9.0)]
	var pc: Array = P.pescoco
	P.pescoco = [piv + ((pc[0] as Vector2) - piv) * 1.15, piv + ((pc[1] as Vector2) - piv) * 1.15 + V(0, 2)]
	P["head"] = {"golpe": "aviso", "guarda": "guarda", "aviso": "aviso", "fecha": "fecha"}.get(P.get("head", "guarda"), "guarda")
	return P

# ================================================================================================ poses da FASE 1 (caçador)
func G1() -> Dictionary:
	return limpa(D.p1_guarda())

func AVISO1(tilinta: bool) -> Dictionary:
	return com(limpa(D.p1_aviso(), 0.1), {"tilintar": tilinta})

func SAQUE1() -> Dictionary:
	return limpa(D.p1_saque(), -0.05)

func TOMOU(G: Dictionary, forte: bool) -> Dictionary:
	if not forte:
		return com(maos(sobe(G, V(-4, 1)), V(-3, 2)), {"head": "golpe", "shear": -0.04})
	return com(gira(maos(sobe(G, V(-8, 2)), V(-6, 5)), 8.0), {"head": "golpe", "shear": -0.08})

func ESQUIVA(G: Dictionary, fundo: bool) -> Dictionary:
	return gira(move(G, V(-9, 6) if fundo else V(-5, 3)), 8.0 if fundo else 4.0)

func JAB(G: Dictionary, arma: bool, f := 1) -> Dictionary:
	var k := 1.0 if f == 1 else 1.15
	var h: Vector2 = (G.hN as Vector2) + (V(-4, 1) if arma else V(20, -2)) * k
	return com(G, {"hN": h, "head": "golpe" if not arma else G.get("head", "guarda")})

func SENTA1() -> Dictionary:
	return {"forma": 1, "hip": V(68, 132), "hipN": V(71, 133), "hipF": V(65, 132), "fN": V(98, 141), "fF": V(92, 141),
		"peito": [V(64, 113), V(10.5, 10.0), 28.0], "barriga": [V(66, 125), V(8.5, 7.5)],
		"shN": V(68, 104), "shF": V(60, 103), "hN": V(86, 118), "hF": V(50, 140), "sN": -1.0, "sF": 1.0,
		"maoN": "pende", "maoF": "aberta", "pescoco": [V(64, 100), V(65, 94)], "head": "golpe", "shear": -0.06}

func CHAO1() -> Dictionary:
	return {"forma": 1, "hip": V(74, 134), "hipN": V(77, 135), "hipF": V(71, 134), "fN": V(104, 141), "fF": V(98, 141),
		"peito": [V(58, 121), V(10.5, 10.0), 50.0], "barriga": [V(66, 130), V(8.5, 7.5)],
		"shN": V(58, 113), "shF": V(52, 114), "hN": V(80, 104), "hF": V(74, 100), "sN": -1.0, "sF": -1.0,
		"pescoco": [V(56, 109), V(58, 103)], "head": "guarda", "chapeu": null, "chapeu_solto": [V(26, 141), 0.0, "chao"], "asa": false}

func PRESO1() -> Dictionary:
	return {"forma": 1, "hip": V(78, 98), "hipN": V(82, 99), "hipF": V(74, 98), "fN": V(100, 140), "fF": V(58, 140),
		"peito": [V(88, 80), V(10.5, 10.0), -40.0], "barriga": [V(83, 90), V(8.5, 7.5)],
		"shN": V(96, 73), "shF": V(86, 70), "hN": V(120, 92), "hF": V(116, 86), "sN": -1.0, "sF": -1.0,
		"maoN": "garra", "maoF": "garra", "pescoco": [V(98, 72), V(103, 68)], "head": "golpe", "shear": 0.12}

func ANDA1(k: int) -> Dictionary:
	var P := {"forma": 1, "hip": V(80, 96), "hipN": V(83, 97), "hipF": V(77, 96),
		"fN": V(100, 140) if k == 0 else V(90, 140), "fF": V(62, 140) if k == 0 else V(72, 140),
		"calcF": 1.0 if k == 0 else 0.0,
		"peito": [V(82, 74), V(10.5, 10.0), -2.0], "barriga": [V(80, 87), V(8.5, 7.5)],
		"shN": V(87, 65), "shF": V(76, 63), "hN": V(92, 92) if k == 0 else V(88, 93), "hF": V(58, 99) if k == 0 else V(62, 100),
		"sN": 1.0, "sF": 1.0, "maoN": "pende", "maoF": "punho", "pistola_mao": "F",
		"pescoco": [V(84, 61), V(86, 55)], "head": "guarda"}
	if k == 1:
		P = sobe(P, V(0, -1))
	return P

## entrega a pistola à juíza (no córner, atrás dele): o braço de lá estende para trás, segurando pelo cano, apontada para o chão
func ENTREGA1(vazia: bool) -> Dictionary:
	var P := com(G1(), {"hF": V(46, 92), "sF": 1.0, "maoF": "pende" if vazia else "punho", "hN": V(92, 92), "sN": 1.0,
		"maoN": "pende", "head": "guarda"})
	if not vazia:
		P["pistola_mao"] = "F"
	return P

func VITORIA1(k: int) -> Dictionary:
	return com(G1(), {"hN": V(90, 90), "hF": V(70, 89), "sN": -1.0, "sF": -1.0, "head": "guarda",
		"shear": -0.05 if k == 1 else 0.0})

# ================================================================================================ poses da FASE 2 (demônio)
func G2() -> Dictionary:
	return limpa(D.p2_guarda())

func GOLPE2(arma: bool) -> Dictionary:
	var G := G2()
	if arma:
		return com(gira(sobe(G, V(-3, 1)), 6.0), {"hN": V(96, 64), "hF": V(104, 46)})
	return com(gira(move(G, V(6, 0)), -12.0), {"hN": V(140, 60), "calcF": 1.0, "head": "aviso"})

func ALMA_AVISO() -> Dictionary:
	return limpa(D.p2_aviso())

func ALMA_AGARRA(puxa: bool) -> Dictionary:
	var P := limpa(D.p2_agarra(ALVO_PEITO if not puxa else ALVO_PEITO + V(-8, 0)))
	if not puxa:
		P["alma_mao"] = false
	return P

func ENGOLIU() -> Dictionary:
	return limpa(D.p2_engoliu())

func LEVANTA2(meio: bool) -> Dictionary:
	if not meio:
		return limpa(D.t3_levanta())
	return {"forma": 2, "hip": V(76, 102), "hipN": V(80, 103), "hipF": V(72, 102), "fN": V(102, 140), "fF": V(52, 140),
		"peito": [V(82, 76), V(15.0, 12.5), -18.0], "barriga": [V(79, 92), V(10.5, 9.0)],
		"shN": V(92, 66), "shF": V(74, 62), "hN": V(112, 88), "hF": V(100, 82), "sN": -1.0, "sF": -1.0,
		"maoN": "punho", "pescoco": [V(88, 62), V(91, 57)], "head": "guarda", "brasa": true}

func KO_JOELHOS2() -> Dictionary:
	# os dois joelhos cedem: canelas deitadas para trás, tronco ainda de pé, braços caídos
	return {"forma": 2, "hip": V(80, 112), "hipN": V(84, 113), "hipF": V(76, 112), "fN": V(66, 141), "fF": V(56, 140),
		"joelhoN_chao": true, "joelhoF_chao": true, "calcN": 1.0, "calcF": 1.0,
		"peito": [V(84, 86), V(15.0, 12.5), 6.0], "barriga": [V(82, 101), V(10.5, 9.0)],
		"shN": V(94, 76), "shF": V(74, 73), "hN": V(102, 110), "hF": V(80, 112), "sN": 1.0, "sF": 1.0,
		"maoN": "pende", "maoF": "pende", "pescoco": [V(88, 72), V(91, 67)], "head": "fecha"}

## de joelhos, tomba para a frente e apoia as mãos no chão; a cabeça e os chifres pendem (o K.O. fica de pé no chão: imponente)
func KO_TOMBA2(apaga: bool) -> Dictionary:
	return {"forma": 2, "apagado": apaga, "hip": V(76, 116), "hipN": V(80, 117), "hipF": V(72, 116), "fN": V(58, 141), "fF": V(50, 140),
		"joelhoN_chao": true, "joelhoF_chao": true, "calcN": 1.0, "calcF": 1.0,
		"peito": [V(92, 98), V(15.0, 12.5), 38.0], "barriga": [V(84, 108), V(10.5, 9.0)],
		"shN": V(104, 92), "shF": V(88, 86), "hN": V(118, 139), "hF": V(106, 138), "sN": 1.0, "sF": 1.0,
		"maoN": "garra_chao", "maoF": "aberta", "pescoco": [V(104, 88), V(110, 86)], "cab": Vector2i(104, 78), "head": "fecha"}

## o caçador caindo de costas (o chapéu sai voando) - meio da troca
func CAI_MEIO() -> Dictionary:
	var P := com(SENTA1(), {"peito": [V(60, 116), V(10.5, 10.0), 48.0], "shN": V(62, 110), "shF": V(56, 108),
		"hN": V(78, 96), "hF": V(44, 128), "maoN": "aberta", "pescoco": [V(58, 106), V(57, 100)],
		"chapeu_solto": [V(100, 74), 0.0, "rola"]})
	P["chapeu"] = null
	return P

# ================================================================================================ faixas
## [ação, quadros, fps, loop, extras, estilo]  (prefixo do arquivo: "cacador_" na fase 1, "" na fase 2, "troca_")
func faixas_f1() -> Array:
	var G := G1()
	var A := AVISO1(true)
	var Ab := AVISO1(false)
	var Ch := CHAO1()
	var Pr := PRESO1()
	var chao_sem_chapeu := func(P: Dictionary) -> Dictionary: return com(P, {"chapeu": null, "chapeu_solto": [V(26, 141), 0.0, "chao"]})
	return [
		["idle", [G, sobe(G, V(0, 1)), G, sobe(G, V(0, 1))], 5.0, true, {"sb": ["guarda"],
			"note": "O CAÇADOR em guarda: punhos altos, chapéu de aba larga, sobretudo aberto, coldre VAZIO (a pistola está na mesa da juíza). Respira 1 px."}],
		["heavy", [A, Ab, A, Ab, A, Ab, A, Ab, SAQUE1(), sobe(G, V(2, 0))], 10.0, false, {"hit_frame": 8,
			"warn_frames": [0, 7], "sb": ["aviso"],
			"note": "O SAQUE. Quadros 0-7 = AVISO (0,8 s a 10 fps): base de duelo larga, a aba tapa os olhos, a mão do coldre aberta logo ACIMA do coldre vazio, a outra à frente na altura da barriga; a espora tilinta nos quadros pares. Quadro 8 = CONTATO: soco que sai do quadril em arco (não é tiro). Se o jogador acerta golpe forte durante o aviso, a tela troca para 'draw_broken' (o duelo é cortado)."}],
		["draw_warn", [A, Ab], 5.0, true, {"sb": ["aviso_loop"],
			"note": "O mesmo AVISO em loop (2 quadros: a espora tilinta no 0), para a tela segurar o tempo que o Designer fechar."}],
		["draw_broken", [com(sobe(A, V(-6, 2)), {"head": "golpe", "maoN": "aberta", "hN": V(80, 80), "shear": -0.06, "tilintar": false}),
			com(sobe(A, V(-8, 3)), {"head": "golpe", "maoN": "aberta", "hN": V(78, 84), "shear": -0.08, "tilintar": false}),
			sobe(G, V(-2, 1))], 10.0, false, {"sb": ["duelo_cortado"],
			"note": "Duelo CORTADO (golpe forte do jogador no aviso): ele cambaleia para trás, a mão sai do coldre, o chapéu levanta: abre a janela."}],
		["jab", [JAB(G, true), JAB(G, false), JAB(G, true)], 12.0, false, {"hit_frame": 1, "sb": ["arma_jab", "jab", "volta_jab"],
			"note": "Jab da mão da frente. Sem aviso (o aviso só existe para o SAQUE)."}],
		["hit", [TOMOU(G, false), TOMOU(G, true), sobe(G, V(-1, 0))], 12.0, false, {"sb": ["tomou_a", "tomou_b", "volta"]}],
		["dodge", [ESQUIVA(G, false), ESQUIVA(G, true), ESQUIVA(G, false)], 10.0, false, {"sb": ["esquiva_a", "esquiva_b", "esquiva_c"],
			"note": "Esquiva curta para trás: o tronco recua e desce, os punhos ficam."}],
		["fall", [TOMOU(G, true), com(SENTA1(), {"chapeu": null, "chapeu_solto": [V(110, 120), 0.0, "rola"]}), Ch], 10.0, false,
			{"ground_frame": 1, "sb": ["cai", "senta", "chao_caiu"],
			"note": "Knockdown (não é o K.O. da fase 1): tomba, senta e termina de costas em guarda; o chapéu cai e fica no chão atrás dele."}],
		["ground_bottom_idle", [Ch, sobe(Ch, V(0, 1))], 4.0, true, {"sb": ["chao"],
			"note": "No chão de costas (Por cima / Finalização): apoiado, joelhos para cima, punhos em guarda; o chapéu no chão atrás."}],
		["ground_hit", [com(sobe(Ch, V(-3, 3)), {"head": "golpe"}), com(sobe(Ch, V(-5, 4)), {"head": "golpe"}), Ch], 12.0, false,
			{"sb": ["chao_dano_a", "chao_dano_b", "chao_volta"]}],
		["ground_punch", [com(Ch, {"hN": V(70, 112)}), com(Ch, {"hN": V(98, 88), "head": "golpe"}), Ch], 10.0, false,
			{"hit_frame": 1, "sb": ["chao_arma", "chao_soco", "chao_volta2"], "note": "Soco de baixo para cima."}],
		["tap_out", [com(Ch, {"hN": V(88, 128), "maoN": "aberta", "head": "golpe"}), com(Ch, {"hN": V(92, 140), "maoN": "aberta", "head": "golpe"}),
			com(Ch, {"hN": V(88, 128), "maoN": "aberta", "head": "golpe"}), com(Ch, {"hN": V(92, 140), "maoN": "aberta", "head": "golpe"}),
			com(Ch, {"hN": V(88, 128), "maoN": "aberta", "head": "golpe"}), com(Ch, {"hN": V(92, 140), "maoN": "aberta", "head": "golpe"})],
			10.0, false, {"sb": ["desiste"], "note": "Desiste: bate a mão aberta na lona 3 vezes (quadros 1, 3 e 5)."}],
		["held_clinch", [Pr, sobe(Pr, V(1, 0)), sobe(Pr, V(0, 1)), sobe(Pr, V(-1, 0))], 8.0, true, {"sb": ["preso"],
			"note": "Preso no clinch: curvado, a aba baixa, as mãos agarradas na cintura do lutador; se debate 1 px."}],
		["hit_clinch", [sobe(Pr, V(-2, 2)), sobe(Pr, V(-1, 1)), Pr], 12.0, false, {"sb": ["preso_dano_a", "preso_dano_b", "preso_volta"]}],
		["clinch_punch", [com(sobe(Pr, V(-2, 0)), {"hN": V(98, 106), "hF": V(118, 88), "maoN": "punho"}),
			com(sobe(Pr, V(3, -1)), {"hN": V(122, 72), "hF": V(116, 90), "maoN": "punho", "head": "golpe"}), Pr], 10.0, false,
			{"hit_frame": 1, "sb": ["preso_arma", "preso_soco", "preso_volta2"],
			"note": "10e2 (pedido §12.3): preso no clinch ele ainda bate: solta a mão de cá, encolhe e dá um soco curto de baixo na costela. Sem aviso (o saque nunca sai preso)."}],
		["entrance", [ANDA1(0), ANDA1(1)], 4.0, true, {"sb": ["entra"],
			"note": "Entrada: anda devagar (a UI anda com o sprite) trazendo a pistola na mão de lá, SEGURA PELO CANO e apontada para o chão (nunca para alguém). Depois, 'land'."}],
		["land", [ENTREGA1(false), ENTREGA1(true), G], 4.0, false, {"sb": ["entrega", "mao_vazia", "guarda_entrada"],
			"note": "Chegou: estende a pistola para trás, para a juíza no córner (quadro 0); a mão volta vazia (quadro 1); a guarda. A pistola passa a ser o objeto de cena da mesa (opp_sec_demonio_pistola quadro 0). Sem gesto no chapéu."}],
		["victory", [VITORIA1(0), VITORIA1(1)], 3.0, true, {"sb": ["vitoria"],
			"note": "Venceu na fase 1: polegares no cinto, o queixo sobe e a brasa do olho aparece embaixo da aba."}],
	]

func faixas_f2() -> Array:
	var G := G2()
	var Ch := com(f2(CHAO1()), {"asa": false})
	var Pr := f2(PRESO1())
	var Av := ALMA_AVISO()
	var Avb := sobe(Av, V(0, 1))
	return [
		["idle", [G, sobe(G, V(0, 1)), G, sobe(G, V(0, 1))], 5.0, true, {"sb": ["guarda2"],
			"note": "O DEMÔNIO em guarda: chifres no lugar da aba, asas de couro (o sobretudo virou ele), punho de cá em brasa com crosta. Cinto, coldre vazio, relicário e espora continuam: é o mesmo homem."}],
		["heavy", [GOLPE2(true), GOLPE2(true), GOLPE2(false), sobe(G, V(2, 0))], 10.0, false, {"hit_frame": 2,
			"sb": ["arma2", "arma2b", "direto2", "recupera2"], "note": "Direto pesado da mão de brasa (golpe comum, sem regra especial)."}],
		["soul_warn", [Av, Avb], 5.0, true, {"sb": ["alma_aviso"],
			"note": "AVISO DA ALMA em loop: a mão de brasa sobe e ABRE com os dedos à mostra e o halo; a outra vai ao relicário. Fica enquanto a tela quiser (>= 0,8 s)."}],
		["soul_grab", [Av, Avb, Av, Avb, Av, Avb, Av, Avb, ALMA_AGARRA(false), ALMA_AGARRA(true)], 10.0, false,
			{"hit_frame": 8, "warn_frames": [0, 7], "soul_frame": 9, "sb": ["alma_aviso", "agarra", "puxa"],
			"note": "AGARRÃO DA ALMA. Quadros 0-7 = AVISO (0,8 s a 10 fps). Quadro 8 = CONTATO (a mão fecha no peito do lutador). Quadro 9 = PUXA: a alma dourada vem na mão, na HORIZONTAL; a tela desenha o fio dourado do peito do lutador até a mão (ver _alma). Se errar, volta ao idle; se acertar, 'soul_swallow'."}],
		["soul_swallow", [ENGOLIU(), sobe(ENGOLIU(), V(0, 1))], 2.0, true, {"sb": ["engoliu"],
			"note": "ENGOLIU: 1 s parado de olhos fechados, o relicário aceso (a janela do jogador). 2 quadros a 2 fps = 1 s."}],
		["jab", [JAB(G, true, 2), JAB(G, false, 2), JAB(G, true, 2)], 12.0, false, {"hit_frame": 1, "sb": ["arma_jab2", "jab2", "volta_jab2"]}],
		["hit", [TOMOU(G, false), TOMOU(G, true), sobe(G, V(-1, 0))], 12.0, false, {"sb": ["tomou2_a", "tomou2_b", "volta2"]}],
		["dodge", [ESQUIVA(G, false), ESQUIVA(G, true), ESQUIVA(G, false)], 10.0, false, {"sb": ["esquiva2_a", "esquiva2_b", "esquiva2_c"]}],
		["fall", [TOMOU(G, true), LEVANTA2(false), Ch], 10.0, false, {"ground_frame": 2, "sb": ["cai2", "joelho2", "chao2"],
			"note": "Knockdown do demônio (não é o K.O.): cai num joelho, a mão de brasa no chão, e vai ao chão de costas."}],
		["ground_bottom_idle", [Ch, sobe(Ch, V(0, 1))], 4.0, true, {"sb": ["chao2_idle"]}],
		["ground_hit", [com(sobe(Ch, V(-3, 3)), {"head": "aviso"}), sobe(Ch, V(-5, 4)), Ch], 12.0, false, {"sb": ["chao2_dano_a", "chao2_dano_b", "chao2_volta"]}],
		["ground_punch", [com(Ch, {"hN": V(72, 106)}), com(Ch, {"hN": (Ch.hN as Vector2) + V(16, -18), "head": "aviso"}), Ch], 10.0, false,
			{"hit_frame": 1, "sb": ["chao2_arma", "chao2_soco", "chao2_volta2"]}],
		["tap_out", [com(Ch, {"hN": V(92, 124), "maoN": "aberta"}), com(Ch, {"hN": V(96, 138), "maoN": "aberta"}),
			com(Ch, {"hN": V(92, 124), "maoN": "aberta"}), com(Ch, {"hN": V(96, 138), "maoN": "aberta"}),
			com(Ch, {"hN": V(92, 124), "maoN": "aberta"}), com(Ch, {"hN": V(96, 138), "maoN": "aberta"})], 10.0, false,
			{"sb": ["desiste2"], "note": "Desiste: a mão de brasa bate na lona 3 vezes (quadros 1, 3, 5)."}],
		["held_clinch", [Pr, sobe(Pr, V(1, 0)), sobe(Pr, V(0, 1)), sobe(Pr, V(-1, 0))], 8.0, true, {"sb": ["preso2"]}],
		["hit_clinch", [sobe(Pr, V(-2, 2)), sobe(Pr, V(-1, 1)), Pr], 12.0, false, {"sb": ["preso2_dano_a", "preso2_dano_b", "preso2_volta"]}],
		["clinch_punch", [com(sobe(Pr, V(-2, 0)), {"hN": V(104, 112), "maoN": "punho"}),
			com(sobe(Pr, V(4, -1)), {"hN": V(136, 76), "maoN": "punho", "head": "aviso"}), Pr], 10.0, false,
			{"hit_frame": 1, "sb": ["preso2_arma", "preso2_soco", "preso2_volta2"],
			"note": "10e2 (pedido §12.3): o golpe do demônio preso no clinch: o punho de brasa sobe curto na costela. Sem aviso (o agarrão nunca sai preso)."}],
		["land", [LEVANTA2(true), G], 4.0, false, {"sb": ["chegou2"],
			"note": "Fim da troca, se a tela quiser um respiro: meio de pé e a guarda. A ENTRADA do demônio é a troca (troca_*)."}],
		["victory", [com(ENGOLIU(), {"hN": V(112, 96), "hF": V(48, 94), "maoN": "aberta", "maoF": "aberta"}),
			com(sobe(ENGOLIU(), V(0, -1)), {"hN": V(114, 92), "hF": V(46, 90), "maoN": "aberta", "maoF": "aberta"})], 3.0, true,
			{"sb": ["vitoria2"], "note": "Venceu na fase 2: braços abertos, olhos fechados, o relicário aceso. Sério, sem grito."}],
	]

func faixas_troca() -> Array:
	var G := G1()
	return [
		["troca_cai", [TOMOU(G, true), CAI_MEIO(), limpa(D.t1_caido(false))], 8.0, false, {"hold_last": true,
			"sb": ["troca_tomou", "troca_caindo", "troca_caido"],
			"note": "TROCA 0,0-0,4 s: K.O. da fase 1 À VISTA: toma o golpe, cai de COSTAS, o chapéu sai voando e rola para fora (fica de pé sobre a aba). Ao mesmo tempo a pistola da mesa começa a derreter (opp_sec_demonio_pistola quadro 1)."}],
		["troca_cai_chao", [com(CHAO1(), {"hN": V(70, 124), "hF": V(60, 128), "sN": 1.0, "sF": 1.0, "maoN": "pende", "maoF": "pende",
			"head": "golpe", "chapeu_solto": [V(112, 114), 0.0, "rola"]}), limpa(D.t1_caido(false))], 6.0, false, {"hold_last": true,
			"sb": ["troca_chao_solta", "troca_chao_caido"],
			"note": "10e2 (pedido §12.3): a troca quando a fase 1 acaba com ele JÁ NO CHÃO (finalização): solta a guarda e tomba de costas, o chapéu levanta do chão e rola para a frente; o último quadro é o mesmo de troca_cai (segue para troca_brasa)."}],
		["troca_brasa", [limpa(D.t1_caido(true))], 1.0, false, {"hold_last": true, "sb": ["troca_brasa"],
			"note": "TROCA 0,5-1,5 s: caído, a brasa sobe pelas COSTURAS do sobretudo, das mangas e da calça (segurar este quadro ~1 s)."}],
		["troca_levanta", [LEVANTA2(false), LEVANTA2(true), G2()], 4.0, false, {"hold_last": true,
			"sb": ["troca_joelho", "troca_meio", "troca_de_pe"],
			"note": "TROCA 1,5-2,25 s: levanta já DEMÔNIO: um joelho e a mão de brasa no chão, meio de pé, guarda. Depois a tela enche a barra e troca o nome (até 3 s no total)."}],
		["ko", [TOMOU(G2(), true), KO_JOELHOS2(), KO_TOMBA2(false), KO_TOMBA2(true)], 8.0, false,
			{"ground_frame": 2, "hold_last": true, "sb": ["ko_tomou", "ko_joelhos", "ko_chao", "ko_fim"],
			"note": "K.O. FINAL (só na fase 2): os joelhos cedem, ele tomba para a frente e apoia as mãos no chão, a cabeça e os chifres pendem; no último quadro a brasa APAGA (rachaduras e costuras viram brasa morta, olhos fechados). Ajoelhado e não deitado: continua grande em 1x. Sem sangue."}],
	]

# ================================================================================================ saída
func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func scaled(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	if x1 < 0:
		return Rect2i(0, 0, 1, 1)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func cartao(fr: Image, r: Rect2i, k: int) -> Image:
	var card := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col("b0"))
	var gy: int = D.GY + 1 - r.position.y
	if gy < r.size.y:
		L.R(card, 0, gy, r.size.x, r.size.y - gy, "d1")
	blit_r(card, fr, r, 0, 0)
	return scaled(card, k)

func rel(p: Vector2) -> Array:
	return [int(round(D.W - 1 - p.x)) - PIVO.x, int(round(p.y)) - PIVO.y]

const RELIC_Q := 15

## recorta o relicário de verdade (a guarda do demônio) e acende 0, 1 ou 2 pontos na janela
func relicario_camada() -> Image:
	var G := G2().duplicate(true)
	D.build("A", G)
	var im: Image = D.render()
	var rc: Vector2 = (G.hip as Vector2) + V(3, -7)
	var c := Vector2i(int(rc.x), int(rc.y))
	var h := RELIC_Q / 2
	var base := Image.create_empty(RELIC_Q, RELIC_Q, false, Image.FORMAT_RGBA8)
	for y in range(-h, h + 1):
		for x in range(-h, h + 1):
			var q := c + Vector2i(x, y)
			if D.idat(q.x, q.y) == D.P_RELIC:
				base.set_pixel(x + h, y + h, im.get_pixel(q.x, q.y))
	# apagado: a janela escura (vidro sem luz) no meio
	var f0: Image = base.duplicate()
	for o: Vector2i in [Vector2i(0, -1), Vector2i(0, 0), Vector2i(0, 1)]:
		f0.set_pixel(h + o.x, h + o.y, L.col("br0"))
	var quadros := [f0]
	for n in [1, 2]:
		var f: Image = f0.duplicate()
		var pts := [Vector2i(0, 0)] if n == 1 else [Vector2i(0, -1), Vector2i(0, 1)]
		for p: Vector2i in pts:
			f.set_pixel(h + p.x, h + p.y, L.col("white"))
			for o: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0)]:
				if f.get_pixel(h + p.x + o.x, h + p.y + o.y).a > 0.0:
					f.set_pixel(h + p.x + o.x, h + p.y + o.y, L.col("y2"))
		# reflexo dourado pontilhado em volta (no couro do cinto), mais forte com 2 almas
		for y in RELIC_Q:
			for x in RELIC_Q:
				if f.get_pixel(x, y).a > 0.0:
					continue
				var dd := Vector2(x - h, (y - h) * 0.8).length()
				if dd < 5.6 + n * 0.6 and dd > 4.2 and (x + y * 2) % (4 - n) == 0:
					f.set_pixel(x, y, L.col("y0" if n == 1 else "y1"))
		quadros.append(f)
	var out := Image.create_empty(RELIC_Q * 3, RELIC_Q, false, Image.FORMAT_RGBA8)
	for k in 3:
		var fl: Image = quadros[k]
		fl.flip_x()
		out.blend_rect(fl, Rect2i(0, 0, RELIC_Q, RELIC_Q), Vector2i(k * RELIC_Q, 0))
	return out

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	var dir := out + "assets/sprites/opponents/" + OPP + "/"
	DirAccess.make_dir_recursive_absolute(mock)
	DirAccess.make_dir_recursive_absolute(dir)
	DirAccess.make_dir_recursive_absolute(out + "tools/art/")
	L = load(R + "tools/art/pixel_lib.gd").new()
	D = load(R + "tools/art/demonio10e2_folha_lib.gd").new(L)
	var W: int = D.W
	var H: int = D.H
	var GY: int = D.GY
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	var fora := 0
	var reg := {"_sobre": "Fase 10e2 (Artista de Personagens): registro das folhas do DONO DO TORNEIO (" + OPP + "): o CAÇADOR (fase 1, arquivos " + OPP + "_cacador_*), a TROCA (" + OPP + "_troca_*) e o DEMÔNIO (fase 2, " + OPP + "_*), mais o K.O. final, o objeto de cena da pistola e os retratos, para o UI/UX copiar no manifest. Gerado por tools/art/make_sprites_fase10e2_demonio.gd + demonio10e2_folha_lib.gd. Quadro 176x152, pivô (96,146) = sola entre os pés, IGUAL nas 2 formas (a troca não pula); virado para a ESQUERDA. hit_point, hands e head_at relativos ao pivô, já virados. hand_front = a mão de cá (a do saque e a de brasa); hand_back = a de trás. NÃO foi registrado no manifest.", "sprites": {}}
	var sbm := {}
	var linhas := []
	var grupos := [["cacador_", faixas_f1(), "FASE 1 - O CAÇADOR"], ["", faixas_f2(), "FASE 2 - O DEMÔNIO"], ["", faixas_troca(), "TROCA E K.O."]]
	var por_chave := {}
	for g in grupos:
		var pre: String = g[0]
		for f in g[1]:
			var act: String = pre + String(f[0])
			var quadros: Array = f[1]
			var ex: Dictionary = f[4]
			var frs := []
			var hands := []
			var heads := []
			var alts := []
			var hitp := []
			var relic := []
			var relic_vis := []
			for P0 in quadros:
				var P: Dictionary = (P0 as Dictionary).duplicate(true)
				D.build("A", P)
				var im := flipped(D.render())
				frs.append(im)
				for y in H:
					for x in W:
						var c := im.get_pixel(x, y)
						if c.a > 0.0 and not pal.has(c.to_html(false)):
							fora += 1
				var aN: Array = D.ult.aN
				var aF: Array = D.ult.aF
				var dN: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
				var dF: Vector2 = ((aF[1] as Vector2) - (aF[0] as Vector2)).normalized()
				hands.append({"hand_front": rel((aN[1] as Vector2) + dN * 3.0), "hand_back": rel((aF[1] as Vector2) + dF * 3.0)})
				var hr: Rect2i = D.head_rect
				heads.append(rel(Vector2(hr.position) + Vector2(hr.size) * 0.5))
				var sb := bbox(flipped(D.silhueta()))
				alts.append(GY - sb.position.y + 1)
				hitp.append(rel((aN[1] as Vector2) + dN * 7.0))
				if int(P.forma) == 2 and not P.get("deitado", false):
					var rc: Vector2 = (P.hip as Vector2) + V(3, -7)
					relic.append(rel(rc))
					relic_vis.append(D.idat(int(rc.x), int(rc.y)) == D.P_RELIC)
				else:
					relic.append(null)
					relic_vis.append(false)
			var strip := Image.create_empty(W * frs.size(), H, false, Image.FORMAT_RGBA8)
			for k in frs.size():
				blit(strip, frs[k], k * W, 0)
			strip.save_png(dir + "%s_%s.png" % [OPP, act])
			var e := {"action": act, "facing": "esquerda", "file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, act],
				"frame_size": [W, H], "frames": frs.size(), "fps": f[2], "pivot": [PIVO.x, PIVO.y], "loop": f[3],
				"hands": hands, "head_at": heads, "body_height_px": alts,
				"phase": 1 if pre == "cacador_" else (0 if act.begins_with("troca") else 2)}
			if relic.any(func(r): return r != null):
				e["relic_at"] = relic
				e["relic_visible"] = relic_vis
			for k in ["hit_frame", "ground_frame", "hold_last", "note", "warn_frames", "soul_frame"]:
				if ex.has(k):
					e[k] = ex[k]
			if ex.has("hit_frame"):
				e["hit_point"] = hitp[int(ex.hit_frame)]
				e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
			if ex.has("soul_frame"):
				e["soul_point"] = hitp[int(ex.soul_frame)]
				e["soul_point_note"] = "Onde está a ALMA na mão (quadro soul_frame), relativo ao pivô: a ponta do fio dourado que sai do peito do lutador."
			reg.sprites["%s_%s" % [OPP, act]] = e
			var sbl: Array = ex.get("sb", [])
			for k3 in sbl.size():
				sbm[sbl[k3]] = {"sprite": "%s_%s" % [OPP, act], "frame": (k3 if sbl.size() > 1 else -1)}
			linhas.append([act, frs, alts, ex, f[2], g[2]])
			por_chave[act] = frs
	print("cores fora da paleta: ", fora)
	# ---- objeto de cena: a pistola na mesa da juíza (0 = inteira, 1 = derretendo)
	var pist := Image.create_empty(28, 9, false, Image.FORMAT_RGBA8)
	blit(pist, D.pistola(0), 0, 0)
	blit(pist, D.pistola(1), 14, 0)
	pist.save_png(dir + "%s_pistola.png" % OPP)
	reg.sprites["%s_pistola" % OPP] = {"file": "res://assets/sprites/opponents/%s/%s_pistola.png" % [OPP, OPP], "frame_size": [14, 9],
		"frames": 2, "fps": 0, "note": "Objeto de cena: a pistola entregue à juíza, em cima da mesa do córner (mockup: canto em (546,311) do hangar). Quadro 0 = inteira (a luta toda da fase 1); quadro 1 = derretendo em brasa (a partir da troca). Metal escuro, liso; NUNCA dispara."}
	# ---- relicário com 0, 1 e 2 pontos de luz (camada pequena por cima do cinto do demônio, em relic_at)
	var rq := relicario_camada()
	rq.save_png(dir + "%s_relicario.png" % OPP)
	reg.sprites["%s_relicario" % OPP] = {"file": "res://assets/sprites/opponents/%s/%s_relicario.png" % [OPP, OPP], "frame_size": [RELIC_Q, RELIC_Q],
		"frames": 3, "fps": 0, "pivot": [RELIC_Q / 2, RELIC_Q / 2],
		"note": "10e2 (pedido §12.3): o relicário do cinto com as ALMAS GUARDADAS. Quadro 0 = apagado (0 almas), 1 = um ponto de luz dourada, 2 = dois. Desenhar com o pivô em relic_at do quadro atual (registro de cada folha do demônio, relativo ao pivô dela, já virado), só quando relic_visible for true (a mão ou o braço pode estar na frente). Em soul_swallow a própria folha já acende o relicário inteiro (a alma entrando); a camada vale para o resto da luta."}
	reg["storyboard_poses"] = sbm
	reg["_tempos"] = "PROVISÓRIO: o Designer fecha os números; aqui estão os tempos desenhados. SAQUE (fase 1, cacador_heavy a 10 fps): aviso nos quadros 0-7 = 0,8 s (critério 18: >= 0,8 s), contato no quadro 8 = 0,8 s depois do início. Para um aviso mais longo, a tela segura cacador_draw_warn em loop e depois toca cacador_heavy a partir do quadro 8. Golpe forte do jogador durante o aviso = cacador_draw_broken (o duelo é cortado: não há finta). ALMA (fase 2, soul_grab a 10 fps): aviso nos quadros 0-7 = 0,8 s, contato no quadro 8 (0,8 s), puxa a alma no quadro 9 (0,9 s); se pegou, soul_swallow 1,0 s (2 quadros a 2 fps) = a janela. Para outro tempo de aviso, a tela usa soul_warn em loop e entra em soul_grab no quadro 8. TROCA (<= 3 s na 1ª vez): troca_cai 0,0-0,4 s (8 fps, o chapéu rola; a pistola passa ao quadro 1 = derrete) -> troca_brasa 0,5-1,5 s (1 quadro parado) -> troca_levanta 1,5-2,25 s (4 fps) -> a barra enche e o nome troca até 3,0 s. Depois da 1ª vez, a tela pode pular para o último quadro de troca_levanta (<= 1 s)."
	reg["_alma"] = "A ALMA é dourada e quente (white/y2/y1/y0 com borda br3 pontilhada), sempre na HORIZONTAL, curta, do peito do lutador até a mão de brasa (soul_point); nunca de cima, nunca lilás (a sombra do mestre é lilás e fria). O fio é desenhado pela TELA (2 px, y2 em cima e y1 embaixo, uma ondinha), como no mockup fase10e2_demonio_v3_hangar_f2.png. Depois a luz entra no relicário do cinto (soul_swallow acende o relicário)."
	# ---- retratos 32x32 (virados para a DIREITA), silhueta com uma pista: a aba do chapéu e a brasa do olho
	D.build("A", G1().duplicate(true))
	var g1: Image = D.render()
	var hr1: Rect2i = D.head_rect
	var por := g1.get_region(Rect2i(Vector2i(hr1.position.x + hr1.size.x / 2 - 15, hr1.position.y - 11), Vector2i(32, 32)))
	por.save_png(out + "assets/sprites/opponents/portrait_%s.png" % OPP)
	var sil := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var c := por.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.to_html(false) in [L.PAL_HEX["y0"], L.PAL_HEX["r2"], L.PAL_HEX["r3"]]:
				sil.set_pixel(x, y, c)
			else:
				var borda := false
				for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var xx := x + o.x
					var yy := y + o.y
					if xx < 0 or yy < 0 or xx >= 32 or yy >= 32 or por.get_pixel(xx, yy).a == 0.0:
						borda = true
				sil.set_pixel(x, y, L.col("br1" if borda else "d1"))
	sil.save_png(out + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP)
	D.build("A", G2())
	var g2: Image = D.render()
	var hr2: Rect2i = D.head_rect
	var por2 := g2.get_region(Rect2i(Vector2i(hr2.position.x + hr2.size.x / 2 - 15, hr2.position.y - 12), Vector2i(32, 32)))
	por2.save_png(out + "assets/sprites/opponents/portrait_%s_f2.png" % OPP)
	reg.sprites["portrait_" + OPP] = {"file": "res://assets/sprites/opponents/portrait_%s.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0, "facing": "direita",
		"note": "Retrato 32x32 do CAÇADOR (é assim que ele se apresenta): a cabeça da guarda com o chapéu, a sombra da aba e a brasa do olho. Virado para a DIREITA (no HUD o adversário usa flip_h)."}
	reg.sprites["portrait_%s_silhouette" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_silhouette.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0,
		"note": "Silhueta do Dossiê/cartão antes de vencer: escura, contorno de couro, e UMA pista: a brasa do olho embaixo da aba."}
	reg.sprites["portrait_%s_f2" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_f2.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0, "facing": "direita",
		"note": "Retrato 32x32 do DEMÔNIO (HUD na fase 2, quando o nome troca): cabeça, chifres e olhos de brasa."}
	var fj := FileAccess.open(out + "tools/art/fase10e2_dono_sprites.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(reg, "\t", false))
	fj.close()
	# ---- prancha 3x: uma fileira por faixa, pivô marcado
	var cards := []
	var pw := 0
	var ph := 0
	for ln in linhas:
		var frs: Array = ln[1]
		var u := Rect2i()
		for k in frs.size():
			var bb := bbox(frs[k])
			u = bb if k == 0 else u.merge(bb)
		u = u.grow(3).intersection(Rect2i(0, 0, W, H))
		u.size.y = mini(GY + 5, H) - u.position.y
		var row := []
		var rw := 0
		for k in frs.size():
			var c3 := cartao(frs[k], u, 3)
			var px0: int = (PIVO.x - u.position.x) * 3
			var py0: int = (GY + 1 - u.position.y) * 3 + 1
			for dd in range(-4, 5):
				if px0 + dd >= 0 and px0 + dd < c3.get_width() and py0 < c3.get_height():
					c3.set_pixel(px0 + dd, py0, L.col("y1"))
			row.append(c3)
			rw += c3.get_width() + 4
		cards.append(row)
		pw = maxi(pw, rw)
		ph += (row[0] as Image).get_height() + 16
	var pr := Image.create_empty(maxi(pw + 12, 900), ph + 30, false, Image.FORMAT_RGBA8)
	pr.fill(L.col("d1"))
	txt(pr, "10E2 - O DONO DO TORNEIO (OPP_SEC_DEMONIO): FOLHA COMPLETA EM 3X. QUADRO 176X152, PIVÔ (96,146) MARCADO EM AMARELO. VIRADO PARA A ESQUERDA.", 6, 4, "y1")
	var yy := 18
	for i in linhas.size():
		var ln: Array = linhas[i]
		var ex: Dictionary = ln[3]
		var lab := "%s - %s_%s - %d QUADROS A %s FPS" % [ln[5], OPP, ln[0], (ln[1] as Array).size(), str(ln[4])]
		if ex.has("warn_frames"):
			lab += " - AVISO NOS QUADROS %d-%d" % [ex.warn_frames[0], ex.warn_frames[1]]
		if ex.has("hit_frame"):
			lab += " - CONTATO NO QUADRO %d" % ex.hit_frame
		if ex.has("ground_frame"):
			lab += " - CHÃO NO QUADRO %d" % ex.ground_frame
		lab += " - ALTURA " + ",".join((ln[2] as Array).map(func(a): return str(a)))
		txt(pr, lab.to_upper(), 8, yy, "y1" if not String(ln[0]).begins_with("troca") and ln[0] != "ko" else "r3")
		var xx := 6
		for c3: Image in cards[i]:
			blit(pr, c3, xx, yy + 10)
			xx += c3.get_width() + 4
		yy += (cards[i][0] as Image).get_height() + 16
	pr.save_png(mock + "fase10e2_demonio_folha_x3.png")
	# ---- 1x: todos os quadros, tamanho real, na ordem da folha
	var pos := []
	var ox := 6
	var fil := 0
	for ln in linhas:
		for fr: Image in ln[1]:
			var bb := bbox(fr)
			if ox + bb.size.x > 794:
				ox = 6
				fil += 1
			pos.append([fr, bb, ox, fil])
			ox += bb.size.x + 3
	var alt_f := 150
	var im1 := Image.create_empty(800, 16 + (fil + 1) * alt_f, false, Image.FORMAT_RGBA8)
	im1.fill(L.col("b0"))
	txt(im1, "10E2 - O DONO DO TORNEIO: TODOS OS QUADROS EM 1X (TAMANHO REAL), NA ORDEM DA FOLHA (CAÇADOR, DEMÔNIO, TROCA E K.O.)", 6, 4, "y1")
	for f3 in fil + 1:
		L.R(im1, 0, 16 + (f3 + 1) * alt_f - 6, 800, 6, "d1")
	for q in pos:
		var bb: Rect2i = q[1]
		var base: int = 16 + (int(q[3]) + 1) * alt_f - 6
		blit_r(im1, q[0], bb, q[2], base - (GY + 1 - bb.position.y))
	im1.save_png(mock + "fase10e2_demonio_folha_1x.png")
	# ---- cena no hangar: 6 momentos, recortes 1x do ringue lado a lado
	var cenas := [
		["F1: AVISO DO SAQUE", por_chave["cacador_heavy"][0], 0, false],
		["F1: SAQUE", por_chave["cacador_heavy"][8], 0, false],
		["TROCA: BRASA NAS COSTURAS", por_chave["troca_brasa"][0], 1, false],
		["F2: AVISO DA ALMA", por_chave["soul_grab"][0], 1, false],
		["F2: PUXA A ALMA", por_chave["soul_grab"][9], 1, true],
		["K.O. FINAL", por_chave["ko"][3], 1, false],
	]
	var cw := 210
	var chh := 168
	var hz := Image.create_empty(cw * 3 + 8, (chh + 12) * 2 + 18, false, Image.FORMAT_RGBA8)
	hz.fill(L.col("d1"))
	txt(hz, "10E2 - O DONO DO TORNEIO NO HANGAR (1X): OS MOMENTOS QUE PRECISAM LER", 4, 3, "y1")
	var soul_rel: Array = reg.sprites["%s_soul_grab" % OPP].soul_point
	for k in cenas.size():
		var hg := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
		hg.convert(Image.FORMAT_RGBA8)
		blit(hg, D.pistola(cenas[k][2]), MESA.x, MESA.y)
		blit(hg, cenas[k][1], CX - PIVO.x, FEET - GY)
		if cenas[k][3]:
			var bx: int = CX + int(soul_rel[0]) + 4
			var by: int = FEET + int(soul_rel[1])
			for x in range(PEITO_LUTADOR.x, bx):
				var t := float(x - PEITO_LUTADOR.x) / maxf(bx - PEITO_LUTADOR.x, 1)
				var y := int(round(lerpf(PEITO_LUTADOR.y, by, t) + sin(t * TAU * 1.5)))
				hg.set_pixel(x, y, L.col("y2"))
				hg.set_pixel(x, y + 1, L.col("y1"))
		var reg_c := Rect2i(222 if k != 5 else 262, 318 - chh + 8, cw, chh)
		if k == 2:
			reg_c.position.x = 262
		var px := 4 + (k % 3) * (cw + 0)
		var py := 16 + (k / 3) * (chh + 12)
		blit_r(hz, hg, reg_c, px, py)
		L.R(hz, px, py, L.text_w(cenas[k][0]) + 6, 10, "ink")
		txt(hz, cenas[k][0], px + 3, py + 1, "y1")
	hz.save_png(mock + "fase10e2_demonio_folha_hangar.png")
	print("ok ", out)
	quit()
