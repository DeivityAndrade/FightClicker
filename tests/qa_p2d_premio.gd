extends "res://tests/test_base.gd"
## QA P2d, critério 4 (parte do jogo): prêmio do Aparador x Choque no Muay Thai e AQUECIDO que não acumula.
## godot --headless --path . --script res://tests/qa_p2d_premio.gd
const GS := preload("res://scripts/game_state.gd")


func _novo(nome: String, arte: String = "muay_thai") -> Node:
	var g: Node = GS.new()
	g.inicializar(pasta_limpa(nome), "res://data/config.json")
	g.autosave_ativo = false
	g.risco_hud_ativo = false
	g.dados.crit_chance = 0.0
	g.lutas.calendario["seconds_per_day"] = 0.0
	g.pular_abertura()
	g.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	g.escolher_arte(arte)
	g._gravar_marco("garage_saved", {}, false)
	g.convite = {"room_s": 400.0, "next_at": 9999.0, "open": "", "open_since": 0.0, "last": "", "warm": false, "streak": 0, "offered": 0}
	return g


func _pads(g: Node, pontos: int, sair: bool = false) -> Dictionary:
	g.convite["open"] = "pads"
	g.convite_ir()
	var j: AparadorLogica = g.treino_jogo()
	j.pontos = pontos
	j.acertos = 5
	if sair:
		j.sair()
	var p: Dictionary = g.treino_concluir()
	g.treino_voltar()
	return p


func _spar(g: Node, pontos: int) -> Dictionary:
	g.convite["open"] = "spar"
	g.convite_ir()
	var j: ChoqueLogica = g.treino_jogo()
	j.pontos = pontos
	var p: Dictionary = g.treino_concluir()
	g.treino_voltar()
	return p


func rodar_testes() -> void:
	# 1) mesma economia: treino do Aparador na nota máxima = treino do Choque na nota máxima (Muay Thai)
	var g := _novo("p2d_premio_a")
	g.dados.crit_chance = 0.0
	var antes_saldo: float = g.dinheiro
	var pa := _pads(g, 55)
	var s1: float = g.dinheiro
	checar(pa.venceu and pa.aquecido and not pa.aquecido_ja, "pads 55 pts: venceu, AQUECIDO novo")
	checar(g.convite.warm and g.aquecido(), "warm = true e aquecido()")
	var treino_pads: float = pa.treino
	# 2) Choque com AQUECIDO guardado: não acumula
	var ps := _spar(g, 99999)
	var sp: Dictionary = ps
	checar(sp.has("aquecido_ja") and sp.aquecido_ja and not sp.aquecido, "Choque vencendo com AQUECIDO guardado: ja=true, novo=false")
	checar(g.convite.warm, "warm continua true (um só)")
	var mult1: float = g._treino.mult_aquecido()
	checar_igual(mult1, 1.0 + float(g.minigames.spar.warm.attr_bonus), "bônus do AQUECIDO = 1 + 0,03 (não 1,06)")
	# de novo o Aparador
	var pb := _pads(g, 120)
	checar(pb.aquecido_ja and not pb.aquecido, "Aparador de novo: já guardado")
	checar_igual(g._treino.mult_aquecido(), mult1, "bônus ainda o mesmo depois de 3 vitórias")
	# nota/treino: pads 120 pts e 55 pts valem o mesmo (nota 1)
	checar(absf(pb.treino - pa.treino) / maxf(pa.treino, 1.0) < 0.5, "treino igual em nota máxima (%.1f vs %.1f; produção muda)" % [pb.treino, pa.treino])
	# 3) gasta quando a luta começa
	g._treino.gastar_aquecido()
	checar(not g.convite.warm, "gastar_aquecido zera")
	# 4) Choque e Aparador seguidos sem luta: só o primeiro dá AQUECIDO novo
	var h := _novo("p2d_premio_b")
	var s_first := _spar(h, 99999)
	var p_second := _pads(h, 80)
	checar(s_first.aquecido and p_second.aquecido_ja and not p_second.aquecido, "Choque depois Aparador: 1 AQUECIDO só")
	var p_third := _pads(h, 80)
	checar(p_third.aquecido_ja, "terceira vitória: já guardado")
	# 5) comparação direta de treino spar x pads com mesmas condições (nota 1): mesmos atributos pelo mesmo aparelho
	var a := _novo("p2d_premio_c")
	var b := _novo("p2d_premio_d")
	a.dinheiro = 1000.0
	b.dinheiro = 1000.0
	var ra := _spar(a, 99999)
	var rb := _pads(b, 99999)
	checar(absf(ra.treino - rb.treino) < 1e-6, "treino Choque max = Aparador max (%.4f vs %.4f)" % [ra.treino, rb.treino])
	var mesma := true
	for k in ra.atributos:
		if absf(float(ra.atributos[k]) - float(rb.atributos.get(k, -1.0))) > 1e-6:
			mesma = false
	checar(mesma, "mesma divisão de atributos (%s vs %s)" % [str(ra.atributos), str(rb.atributos)])
	# 6) SAIR com meta batida leva o AQUECIDO; SAIR sem meta não
	var c := _novo("p2d_premio_e")
	var rs := _pads(c, 60, true)
	checar(rs.saiu and rs.venceu and rs.aquecido, "SAIR com meta batida: AQUECIDO")
	var d := _novo("p2d_premio_f")
	var rn := _pads(d, 30, true)
	checar(rn.saiu and not rn.venceu and not rn.aquecido and not d.convite.warm, "SAIR sem meta: sem AQUECIDO")
	checar_igual(d.partidas_jogadas("pads"), 1, "SAIR conta a partida")
	# 7) concluir duas vezes não duplica
	var e := _novo("p2d_premio_g")
	e.convite["open"] = "pads"
	e.convite_ir()
	var jj: AparadorLogica = e.treino_jogo()
	jj.pontos = 60
	var r1: Dictionary = e.treino_concluir()
	var din1: float = e.dinheiro
	var r2: Dictionary = e.treino_concluir()
	checar(r1 == r2 and e.dinheiro == din1 and e.partidas_jogadas("pads") == 1, "treino_concluir idempotente")
	# 8) boxing/bjj nunca recebem pads; Boxe com AQUECIDO via Choque
	var bx := _novo("p2d_premio_h", "boxing")
	bx.convite["open"] = "pads"
	checar(bx.convite_ir().is_empty() or str(bx.convite_ir().get("kind", "")) != "pads", "IR 'pads' no Boxe não abre Aparador (kind=%s)" % str(bx.convite_ir().get("kind", "")))
	# 9) escada completa: sem_luta
	var f := _novo("p2d_premio_i")
	f.indice_escada = f.lutas.adversarios.size() + 5
	print("INFO escada_completa=", f.escada_completa())
	if f.escada_completa():
		var rf := _pads(f, 80)
		checar(rf.sem_luta and not rf.aquecido and not f.convite.warm, "escada completa: sem_luta e sem warm")
	# 10) valores extremos no prêmio
	var x := _novo("p2d_premio_j")
	x.convite["open"] = "pads"
	x.convite_ir()
	var jx: AparadorLogica = x.treino_jogo()
	jx.pontos = 2000000000
	jx.acertos = 2000000000
	var rx: Dictionary = x.treino_concluir()
	checar(rx.nota == 1.0 and is_finite(rx.treino), "pontos absurdos: nota 1, treino finito (%s)" % str(rx.treino))
	for gg in [g, h, a, b, c, d, e, f, x, bx]:
		gg.aguardar_motivo()
		gg.free()
