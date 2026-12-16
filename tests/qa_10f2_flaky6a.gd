extends "res://tests/test_fase6a.gd"
## QA 10f2: repete o bloco de comentarios da 6a (onde "caixa: toca" as vezes falha) com sorteios novos, para achar a causa.
## Modo normal: conta as rodadas com falha. Com "--sem-parada": neutraliza o relogio de "sala parada" (gesto idle e comentario idle) e conta de novo.
var sem_parada := false


func _pronto(nome: String) -> Node:
	var gs := super._pronto(nome)
	if sem_parada:
		gs._parado = -1.0e9
	return gs


func rodar_testes() -> void:
	for rodada in [false, true]:
		sem_parada = rodada
		var ruins := 0
		for i in 250:
			var antes := _falhas
			_teste_comentarios_espacamento()
			if _falhas > antes:
				ruins += 1
		print("RODADAS COM FALHA (sem_parada=%s): %d de 250" % [str(rodada), ruins])
