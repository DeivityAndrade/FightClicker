extends SceneTree
## QA P2a: abre o save de teste do Ringue (APPDATA de teste) e diz onde ele esta. Nao grava nada.
## APPDATA=...FightclickerTesteRingueQA godot --headless --path . --script res://tests/qa_p2_saves.gd
const GS := preload("res://scripts/game_state.gd")


func _initialize() -> void:
	await process_frame
	var appdata := OS.get_environment("APPDATA")
	if not appdata.contains("FightclickerTeste"):
		print("ABORTA: APPDATA real")
		quit(1)
		return
	var gs: Node = GS.new()
	gs.inicializar("user://", "res://data/config.json")
	gs.autosave_ativo = false
	print("local=%s arte=%s campanha=%s" % [gs.local_id, gs.arte_id, str(gs.permanente.get("career_number"))])
	print("ringue aberto=%s degrau=%d campeao_venceu=%s desafio_feito=%s" % [str(gs.ringue_aberto()), gs.ringue_degrau(), str(gs.ringue_campeao_venceu()), str(gs.ringue_campeao_desafio())])
	var q: Array = gs.quadro_noite()
	var nomes: Array = []
	for c in q:
		nomes.append("%s(%s)" % [str(c.get("name", "")), str(c.get("fighter", ""))])
	print("quadro: %s" % ", ".join(nomes))
	print("capuz=%s" % str(gs.capuz))
	gs.free()
	quit(0)
