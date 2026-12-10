extends SceneTree
## Cria um save de TESTE da 9c2 (comecar mais a frente) em user:// (pasta do APPDATA de teste). Argumentos (depois de "--"):
##   --nascida   A campanha atual JA nasceu no centro (degrau 2), com a janela de escolha da arte aberta.
##   --posto     Campanha viva (academia, algumas vitorias) pronta para APOSENTAR: a proxima nasce no centro.
## Os dois: linhagem que ja chegou ao templo, os 2 degraus comprados (ctr_start_gym e elt_start_center), start_attrs gravado
## e Legado de sobra para comprar tpl_gate, tpl_steps e tpl_bell.
## So roda se o APPDATA for o de teste (nunca toca o save real do dono). Use pelo jogar_teste_9c2.ps1.
const GS := preload("res://scripts/game_state.gd")
const NOS := ["ctr_door", "ctr_schedule", "ctr_floor", "ctr_metro_6", "ctr_metro_7", "ctr_metro_8", "ctr_start_gym",
	"elt_catraca", "elt_laudo", "elt_vestiario", "elt_pico", "elt_start_center"]


func _initialize() -> void:
	await process_frame
	var appdata := OS.get_environment("APPDATA")
	if not appdata.contains("FightclickerTeste"):
		print("ERRO: APPDATA nao e o de teste (%s). Abortando." % appdata)
		quit(1)
		return
	var modo := "posto" if "--posto" in OS.get_cmdline_user_args() else "nascida"
	var gs: Node = GS.new()
	gs.inicializar("user://", "res://data/config.json")
	gs.autosave_ativo = false
	gs._gravar_marco("prologue_seen", {}, false)
	gs._gravar_marco(str(gs.escola_cfg.gym_arrival.milestone), {}, false)
	for id in ["cl_primeira_academia", "cl_liga_regional", "cl_cinturao_regional"]:
		gs.escola["lines_seen"][id] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.pular_abertura()
	# linhagem: chegou ao templo, 2 degraus comprados, Legado de sobra
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["center_reached"] = true
	gs.permanente["elite_reached"] = true
	gs.permanente["temple_reached"] = true
	gs.permanente["temple_campaign"] = 14
	gs.permanente["career_number"] = 14
	gs.permanente["skill_nodes"] = NOS.duplicate()
	gs.permanente["legacy_total"] = 300000
	# start_attrs: um pouco acima do adversario ancora (assim o cartao mostra "registro da linhagem")
	var sa := {}
	for par in [["gym", "opp_james", 1.6], ["center", "opp_nac_champ", 1.4]]:
		var o: Dictionary = gs.lutas.adversario(str(par[1]))
		var f := float(par[2])
		sa[par[0]] = [float(o.strength) * f, float(o.agility) * f, float(o.endurance) * f]
	gs.permanente["start_attrs"] = sa
	if modo == "nascida":
		gs._carreira._reiniciar_campanha()  # a campanha 15 nasce ja no centro
	else:
		# campanha viva na academia, entre lutas, com vitorias: APOSENTAR leva ao nascimento no centro
		gs._carreira._reiniciar_campanha()
		gs.start_nivel = 0
		gs.nos_ativos_ids = NOS.duplicate()
		gs.local_id = "gym"
		gs.arte_id = ""
		gs.escolher_arte("boxing", 1)
		gs.indice_escada = 3
		gs.fama = 1500
		gs.fight_day = -1
		gs.atributos = {"strength": 2.0e6, "agility": 2.0e6, "endurance": 2.0e6}
		gs.dinheiro = 50000.0
	if gs.lutador_atual() == "disciple" and gs.discipulo.is_empty():
		gs.discipulo = gs._sucessao._discipulo_padrao()
	var ok: bool = gs.salvar()
	print("save de teste da 9c2 (%s) salvo: %s (degraus: %d, local: %s, start_nivel: %d, aposentar: %s)" % [modo, str(ok), gs.degraus_comprados(), gs.local_id, gs.start_nivel, str(gs.pode_aposentar())])
	gs.free()
	quit(0 if ok else 1)
