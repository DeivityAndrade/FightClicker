extends "res://tests/test_fase8b2.gd"
## QA: reproduz o travamento nativo (codigo -1073741819) do test_fase8b2: lutar() inicia o motivo em segundo plano e
## aplicar_save() roda logo em seguida. Argumento "--espera" faz aguardar_motivo() antes do aplicar_save (controle).
## godot --headless --path . --script res://tests/qa_p2_race.gd [-- --espera]


func rodar_testes() -> void:
	var espera := "--espera" in OS.get_cmdline_user_args()
	for i in 40:
		var b := _gs_no_james("qa_race_%d" % i, true, 1.0e13)
		b.lutar()
		if espera:
			b.aguardar_motivo()
		var salvo: Dictionary = b.para_save()
		b.aplicar_save(salvo)
		_liberar(b)
	checar(true, "40 lutar()+aplicar_save() sem travar (espera=%s)" % str(espera))
