extends SceneTree
## Cria um save de TESTE do Ringue da Lua em user:// (pasta do APPDATA de teste). Argumentos (depois de "--"):
##   --lobo      Ringue aberto, degrau 1 (nenhum lutador vencido).
##   --vampiro   Lobo vencido (com desafio), degrau 2.
##   --campeao   Lobo e Vampiro vencidos (com desafio), degrau 3: o campeao esta no quadro.
##   --desafio   Os 3 vencidos, o campeao sem o desafio cumprido (da para tentar o raro: "VENCA COM 80% DA VIDA").
## Todos: academia, boxe, campanha 12, Lenda no nivel 6, Apagao vencido, Cinturao Nacional, atributos altos, capuz quase no prego.
## So roda se o APPDATA for o de teste (nunca toca o save real do dono). Use pelo jogar_teste_ringue.ps1.
const GS := preload("res://scripts/game_state.gd")
const LOBO := "opp_ringue_lobo"
const VAMPIRO := "opp_ringue_vampiro"
const CAMPEAO := "opp_ringue_campeao"


func _initialize() -> void:
	await process_frame
	var appdata := OS.get_environment("APPDATA")
	if not appdata.contains("FightclickerTeste"):
		print("ERRO: APPDATA nao e o de teste (%s). Abortando." % appdata)
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var modo := "lobo"
	for m in ["vampiro", "campeao", "desafio"]:
		if ("--" + m) in args:
			modo = m
	var gs: Node = GS.new()
	gs.inicializar("user://", "res://data/config.json")
	gs.autosave_ativo = false
	gs._gravar_marco("prologue_seen", {}, false)
	gs._gravar_marco(str(gs.escola_cfg.gym_arrival.milestone), {}, false)
	for id in ["cl_primeira_academia", "cl_liga_regional", "cl_cinturao_regional"]:
		gs.escola["lines_seen"][id] = 1
	gs.local_id = "gym"
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.arte_id = ""
	gs.passiva_carreira = 1
	gs.escolher_arte("boxing", 1)
	gs.pular_abertura()
	gs.permanente["career_number"] = 12
	gs.permanente["regional_belts"] = 1
	gs.permanente["national_belts"] = 1
	gs.escola.milestones["black_cat_rumor_heard"] = {"campaign": 8, "version": 1}
	gs.escola.milestones["regional_league_opened"] = {"campaign": 8, "version": 1}
	var lenda := int(gs.ronda_cfg.niveis[5])
	var alley := {}
	for i in ["tire", "bike", "gate"]:
		alley[i] = {"won": 1, "lost": 0, "first_win_campaign": 5, "challenge": true}
	var ringue := {}
	if modo in ["vampiro", "campeao", "desafio"]:
		ringue[LOBO] = {"won": 1, "lost": 0, "first_win_campaign": 10, "challenge": true}
	if modo in ["campeao", "desafio"]:
		ringue[VAMPIRO] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true}
	if modo == "desafio":
		ringue[CAMPEAO] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false}
	var bc := {"legend": lenda, "rounds": 20, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(lenda), "open_campaign": 3, "alley": alley,
		"boss": {"apagao": {"won": 1, "lost": 0, "first_win_campaign": 9, "challenge": false}}}
	if not ringue.is_empty():
		bc["ringue"] = ringue
	gs.permanente["black_cat"] = bc
	# carreira: atributos altos (a luta do Ringue e dura) e o capuz perto do prego (sai em ~10 s de sala, nao em 3 min)
	gs.indice_escada = 3
	gs.fama = 1500
	gs.fight_day = -1
	gs.atributos = {"strength": 2.0e10, "agility": 2.0e10, "endurance": 2.0e10}
	gs.dinheiro = 120000.0
	gs.capuz = {"hood_s": 170.0, "next_at": 180.0, "open": ""}
	var ok: bool = gs.salvar()
	print("save de teste do Ringue (%s) salvo: %s (ringue aberto: %s, degrau %d)" % [modo, str(ok), str(gs.ringue_aberto()), gs.ringue_degrau()])
	gs.free()
	quit(0 if ok else 1)
