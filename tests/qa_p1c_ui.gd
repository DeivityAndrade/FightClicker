extends SceneTree
## QA P1c criterio 1: acha e compra um no no meio da campanha com 2 cliques (botao do mapa + no), sem sair da campanha.
## Roda com janela (--position 1950,40). Save de teste isolado (user://test/qa_p1c_ui/).

var gs: Node
var _cena: Node


func _initialize() -> void:
	await process_frame
	gs = root.get_node("GameState") if root.has_node("GameState") else null
	print("GameState autoload: ", gs != null)
	if gs == null:
		quit(2)
		return
	gs.inicializar("user://test/qa_p1c_ui/", "res://data/config.json")
	gs.autosave_ativo = false
	gs.apagar_save()
	gs.pular_abertura()
	gs.permanente = {"legacy_total": 300, "career_number": 2, "careers_finished": 1, "best_wins": 2, "belts_won": 0, "arts_unlocked": [], "last_art": "",
		"skill_nodes": ["body_jab", "gar_tape"], "tree_last_node": "gar_tape"}
	gs.nos_ativos_ids = ["body_jab", "gar_tape"]
	gs._recalcular_bonus()
	gs.fama = 5000  # pote alto: nao pode virar saldo
	_cena = load("res://scenes/main.tscn").instantiate()
	root.add_child(_cena)
	await create_timer(0.8).timeout
	var t0 := Time.get_ticks_msec()
	var cliques := 0
	var botao: Node = _cena.get_node("BotaoMapa")
	print("selo visivel=", botao._selo.visible, " dica=", botao.texto_dica(), " compraveis=", gs.nos_compraveis(), " legado_em_jogo=", gs.legado_em_jogo(), " guardado=", gs.legado_disponivel())
	botao.pressed.emit()  # clique 1
	cliques += 1
	await create_timer(0.6).timeout
	var j: Node = _cena.get_node("Fluxo").janela
	print("janela: ", j.get_class(), " ", j.name)
	var saldo_antes: int = gs.legado_disponivel()
	var alvo := ""
	for it in gs.arvore_mapa():
		if it.state == "visible" and it.affordable:
			var p: Vector2 = j.centro_na_tela(it.id)
			var dentro: bool = p.x >= 0.0
			print("  pagavel ", it.id, " tela=", p, " dentro=", dentro, " selo=", it.buy_tag, " | ", it.buy_line)
			if dentro and alvo == "":
				alvo = it.id
	print("alvo: ", alvo)
	var clique0: float = gs.por_clique()
	var pos: Vector2 = j.centro_na_tela(alvo)
	# clique 2: evento de mouse real no no (dentro da janela do mapa)
	var loc: Vector2 = pos - j.VP.position
	j._entrada(_mb(loc, true))
	j._entrada(_mb(loc, false))
	cliques += 1
	await create_timer(0.3).timeout
	var ms := Time.get_ticks_msec() - t0
	print("comprou=", alvo in gs.nos_comprados(), " ativo=", alvo in gs.nos_ativos(), " saldo ", saldo_antes, "->", gs.legado_disponivel(), " cliques=", cliques, " ms=", ms)
	print("efeito: ", gs.ultimo_efeito_no(), " clique ", clique0, "->", gs.por_clique(), " fim vazio=", gs.fim.is_empty(), " luta vazia=", gs.luta.is_empty())
	await create_timer(0.5).timeout
	quit(0)


func _mb(p: Vector2, pressed: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = p
	return e
