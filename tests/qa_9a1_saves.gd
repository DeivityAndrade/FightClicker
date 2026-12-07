extends "res://tests/test_base.gd"
## QA 9a1: saves v13 gerados pela main (Ringue lobo/vampiro/campeao/desafio) abrem na branch e a luta contra o Acougueiro roda.
## godot --headless --path . --script res://tests/qa_9a1_saves.gd -- --dir=C:\pasta\com\save_*.json

const GameStateScript := preload("res://scripts/game_state.gd")


func rodar_testes() -> void:
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--dir="):
			dir = str(a).substr(6)
	var arqs: Array = []
	for n in DirAccess.get_files_at(dir):
		if n.begins_with("save_") and n.ends_with(".json"):
			arqs.append(n)
	checar(arqs.size() >= 1, "achou %d saves em %s" % [arqs.size(), dir])
	for n in arqs:
		var pasta := pasta_limpa("qa9a1_" + n.get_basename())
		DirAccess.copy_absolute(dir.path_join(n), ProjectSettings.globalize_path(pasta).path_join("save.json"))
		var gs: Node = GameStateScript.new()
		gs.inicializar(pasta, "res://data/config.json")
		gs.autosave_ativo = false
		checar(gs.arte_id == "boxing", "%s: abriu com a arte (%s)" % [n, gs.arte_id])
		checar(gs.permanente.has("black_cat"), "%s: tem a Ronda" % n)
		var b: Dictionary = gs._beco.alvo("opp_ringue_campeao")
		var adv: Array = gs._beco._array(b)
		var jog: Array = gs._luta._atributos_cru()
		var ok := true
		for t in gs.lutas.taticas:
			var r: Dictionary = gs.motor.lutar(jog, adv, str(t.id), 11)
			ok = ok and r.has("win")
		checar(ok, "%s: luta contra o Acougueiro roda nas 3 taticas" % n)
		var s: Dictionary = gs.para_save()
		checar(int(s.get("version", s.get("save_version", 13))) == 13, "%s: ao salvar continua versao 13 (%s)" % [n, str(s.get("version"))])
		gs.aguardar_motivo()
		gs.free()
