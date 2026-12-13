extends SceneTree
## QA 10c2 (headless): criterios 7, 8, 13 e a busca de sementes para as capturas (K.O. debaixo do pano, gongo, espera, cheio sem tempo).
## Uso: godot --headless --path . --script res://tests/qa_10c2_extra.gd -- --modo=busca|c13|c8|c7|bordas
## Save so em user://test/.
const GS := preload("res://scripts/game_state.gd")

var gs: Node
var MODO := "busca"
var N := 300


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--modo="): MODO = a.substr(7)
		if a.begins_with("--n="): N = int(a.substr(4))
	await process_frame
	gs = GS.new()
	gs.inicializar("user://test/qa10c2_extra/", "res://data/config.json")
	gs.autosave_ativo = false
	gs.pular_abertura()
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.permanente["career_number"] = 14
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	var mundo := {}
	for k in ["night_w1", "night_w2", "night_w3"]:
		mundo[k] = {"won": 1, "lost": 0, "first_win_campaign": 11, "challenge": true, "clues": 0}
	mundo["night_final"] = {"won": 1, "lost": 0, "first_win_campaign": 12, "challenge": false, "clues": 0}
	gs.permanente["black_cat"] = {"legend": 150, "rounds": 30, "scares": 9, "shown_level": gs.ronda_cfg.nivel_de(150), "open_campaign": 3, "alley": {}, "world": mundo}
	gs.permanente["skill_nodes"] = ["lin_mentor"]
	gs.nos_ativos_ids = ["lin_mentor"]
	gs._arvore._recalcular_bonus()
	gs.local_id = "temple"
	_arte("boxing", 1)
	match MODO:
		"busca": _busca()
		"c13": _c13()
		"c8": _c8()
		"c7": _c7()
		"c8all": _c8all()
		"bordas": _bordas()
	quit(0)


func _arte(arte: String, pas: int) -> void:
	gs.arte_id = arte
	gs.passiva_carreira = pas
	gs._atualizar_passiva()
	gs.segunda_arte = "gato_preto"
	gs._linhagem.refazer_motor_b()


func _opp(id: String) -> Dictionary:
	for o in gs.lutas.adversarios:
		if str(o.id) == id:
			return o
	return {}


func _sem(k: int) -> int:
	var r := RandomNumberGenerator.new()
	r.seed = k
	return int(r.randi())


# K.O. debaixo do pano, gongo, espera, cheio sem tempo: acha uma semente de cada (pela mesma semente que o gs.lutar() sorteia com rng.seed = k)
func _busca() -> void:
	for oid in ["opp_reg_1", "opp_mun_1", "opp_mun_champ"]:
		var adv: Array = gs._luta._array_adversario(_opp(oid))
		for f in [0.85, 1.0, 1.4, 2.0]:
			var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
			if gs._linhagem.motor_para(adv, "aggressive", jog) != gs.motor_b:
				continue
			var ach := {}
			for k in range(1, 400):
				var r: Dictionary = gs.motor_b.lutar(jog, adv, "aggressive", _sem(k), false)
				var cv: Array = r.covers
				var tags := []
				if str(r.get("finish", "")) == "sheet_ko": tags.append("ko_coberto")
				if bool(r.get("full_no_time", false)): tags.append("cheio_sem_tempo")
				for c in cv:
					if bool(c[3]): tags.append("espera")
				if cv.size() >= 1 and float(cv[0][2]) - float(cv[0][1]) < 1.2 - 1e-6 and not bool(r.ko): tags.append("gongo")
				if cv.size() >= 2: tags.append("2panos")
				if str(r.get("finish", "")) == "sheet_ko" and cv.size() >= 1 and float(r.t_ko) - float(cv[-1][1]) >= 0.8: tags.append("ko_meio")
				for tg in tags:
					if not ach.has(tg):
						ach[tg] = k
			print("%s f=%.2f planoB=sim achados(sem k)=%s" % [oid, f, str(ach)])


# criterio 13: em quantas lutas em que o plano B entra o pano cai >= 1 vez (motor_para real, jogador x1/x2)
func _c13() -> void:
	for oid in ["opp_reg_1", "opp_mun_1", "opp_mun_champ"]:
		var adv: Array = gs._luta._array_adversario(_opp(oid))
		for f in [0.7, 0.85, 1.0, 1.2, 1.5, 2.0, 4.0]:
			for tat in ["aggressive", "defensive", "counter"]:
				var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				if mu != gs.motor_b:
					continue
				var com := 0
				var ko := 0
				var win := 0
				for k in range(1, N + 1):
					var r: Dictionary = mu.lutar(jog, adv, tat, 1000 + k, false)
					if not (r.covers as Array).is_empty(): com += 1
					if str(r.get("finish", "")) == "sheet_ko": ko += 1
					if r.win: win += 1
				print("C13 %s f=%.2f %s: pano cai em %d/%d (%.0f%%), K.O. pelo pano %d, vitoria %d%%" % [oid, f, tat, com, N, 100.0 * com / N, ko, 100 * win / N])


# criterio 8: previa x real (chance_detalhada vs 1000 lutas com sementes novas) nos pontos Bento x0,85
func _c8() -> void:
	for oid in ["opp_mun_champ", "opp_mun_1", "opp_reg_1"]:
		var adv: Array = gs._luta._array_adversario(_opp(oid))
		for f in [0.85, 1.0]:
			for tat in ["aggressive", "defensive", "counter"]:
				var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				if mu != gs.motor_b:
					continue
				var det: Dictionary = mu.chance_detalhada(jog, adv, tat)
				var w := 0
				for k in range(1, 1001):
					if mu.lutar(jog, adv, tat, 50000 + k * 7, false).win:
						w += 1
				print("C8 %s f=%.2f %s: previa %.1f%% real %.1f%% dif %.1f" % [oid, f, tat, 100.0 * float(det.chance), w / 10.0, w / 10.0 - 100.0 * float(det.chance)])


# criterio 7: sem trava a luta e igual a de quem nao tem 2a arte (mesma semente)
func _c7() -> void:
	var difs := 0
	var tot := 0
	for o in gs.lutas.adversarios:
		var adv: Array = gs._luta._array_adversario(o)
		for f in [0.5, 1.0, 3.0]:
			for tat in ["aggressive", "defensive", "counter"]:
				var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
				var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
				if mu == gs.motor_b:
					continue
				for k in range(1, 6):
					tot += 1
					var a: Dictionary = mu.lutar(jog, adv, tat, k, true)
					var b: Dictionary = gs.motor.lutar(jog, adv, tat, k, true)
					if a.win != b.win or a.t_end != b.t_end or a.pct_player != b.pct_player or a.pct_opponent != b.pct_opponent or (a.events as Array).size() != (b.events as Array).size():
						difs += 1
	print("C7 sem plano B (motor_para = principal): %d lutas comparadas, %d diferentes" % [tot, difs])
	# 2a arte gato_preto escolhida contra adversarios sem trava: motor identico ao de quem nao tem 2a arte
	var sem := 0
	var d2 := 0
	for o in gs.lutas.adversarios:
		var adv: Array = gs._luta._array_adversario(o)
		var jog := [adv[0], adv[1], adv[2]]
		var locks: Dictionary = (o.get("passive", {}) as Dictionary).get("locks", {}) if o.get("passive", {}) is Dictionary else {}
		if locks.is_empty():
			sem += 1
			var mu: Luta = gs._linhagem.motor_para(adv, "aggressive", jog)
			if mu == gs.motor_b:
				d2 += 1
	print("C7b adversarios sem trava: %d, em que o plano B entrou (devia ser 0 menos Bento/guarda): %d" % [sem, d2])


# criterio 8 em todas as 6 combinacoes: Bento (dia) e Visitante (noite, 500 sementes na previa): so onde o plano B O LENCOL entra
func _c8all() -> void:
	var pior := 0.0
	var soma := 0.0
	var n := 0
	for alvo in ["opp_mun_champ", "night_final"]:
		var adv: Array
		if alvo == "night_final":
			adv = gs.adv_final(0)
		else:
			adv = gs._luta._array_adversario(_opp(alvo))
		for arte in ["boxing", "bjj", "muay_thai"]:
			for pas in [1, 2]:
				_arte(arte, pas)
				for f in [0.8, 0.9, 1.0, 1.1, 1.3]:
					for tat in ["aggressive", "defensive", "counter"]:
						var jog := [adv[0] * f, adv[1] * f, adv[2] * f]
						var mu: Luta = gs._linhagem.motor_para(adv, tat, jog)
						if mu != gs.motor_b:
							continue
						var det: Dictionary = mu.chance_detalhada(jog, adv, tat, 500 if alvo == "night_final" else 200)
						var w := 0
						for k in range(1, 1001):
							if mu.lutar(jog, adv, tat, 50000 + k * 7, false).win:
								w += 1
						var dif := w / 10.0 - 100.0 * float(det.chance)
						n += 1
						soma += absf(dif)
						pior = maxf(pior, absf(dif))
						print("C8all %s %s:%d f=%.1f %s: previa %.1f%% real %.1f%% dif %+.1f%s" % [alvo, arte, pas, f, tat, 100.0 * float(det.chance), w / 10.0, dif, "  <<<" if absf(dif) > 5.0 else ""])
	print("C8all resumo: %d pontos com plano B, media |dif| %.2f, pior %.1f" % [n, soma / maxf(n, 1), pior])


func _bordas() -> void:
	# 1) aviso unico: vira marco, salva, recarrega em instancia nova => nunca mais
	var a: Dictionary = gs.aviso_arte()
	print("B1 aviso pendente antes: ", a.get("text", "(nenhum)"))
	gs.aviso_arte_visto()
	print("B1 depois de visto: pendente=", not gs.aviso_arte().is_empty())
	gs.segunda_arte = "gato_preto"
	gs.salvar()
	var g2: Node = GS.new()
	g2.inicializar("user://test/qa10c2_extra/", "res://data/config.json")
	g2.carregar_save()
	print("B1 apos fechar/abrir: aviso pendente=", not g2.aviso_arte().is_empty(), " second_art=", g2.segunda_arte, " esconderijo.art_notice=", g2._beco.esconderijo().has("art_notice"))
	# 2) save sujo: second_art gato sem vitoria, save sem black_cat
	var j: Dictionary = gs.para_save()
	var ruim := j.duplicate(true)
	ruim.permanent.black_cat.world.erase("night_final")
	g2.aplicar_save(ruim)
	print("B2 sem Visitante vencido: second_art='", g2.segunda_arte, "' motor_b=", g2.motor_b, " avisos=", str(g2.avisos))
	var velho := j.duplicate(true)
	velho.career.erase("second_art")
	velho.permanent.erase("last_second_art")
	g2.aplicar_save(velho)
	print("B2 save v13 sem campos novos: ok second_art='", g2.segunda_arte, "'")
	var lixo := j.duplicate(true)
	lixo.career["second_art"] = 12345
	g2.aplicar_save(lixo)
	print("B2 second_art lixo (int): second_art='", g2.segunda_arte, "'")
	lixo.career["second_art"] = "gato_preto_xx"
	g2.aplicar_save(lixo)
	print("B2 second_art id inventado: '", g2.segunda_arte, "'")
	# 3) round curto / ultimo round: motor com launch alto
	var m: Luta = gs.motor_b
	var adv: Array = gs._luta._array_adversario(_opp("opp_mun_champ"))
	var jog := [adv[0], adv[1], adv[2]]
	var espera := 0
	var cheio := 0
	var viol := 0
	for k in range(1, 801):
		var r: Dictionary = m.lutar(jog, adv, "aggressive", 7000 + k, false)
		for c in r.covers:
			if bool(c[3]): espera += 1
			if float(c[2]) - float(c[1]) > 1.2 + 1e-6 or float(c[1]) - float(c[0]) > 0.9 + 0.3 + 1e-6 and not bool(c[3]): viol += 1
		if bool(r.get("full_no_time", false)): cheio += 1
	print("B3 800 lutas Bento: panos com espera=%d, full_no_time=%d, violacoes de tempo=%d" % [espera, cheio, viol])
	# 4) James estuda o pano; Visitante sem trava; Magno/Soberano com entrada
	var ln := FileAccess.get_file_as_string("res://data/league_national.json")
	print("B4 study.sheet no JSON do James: ", ln.contains('"sheet"'))
	print("B4 valores extremos: ")
	for f in [0.0, 1e-9, 1e12]:
		var jg := [adv[0] * f + 1.0, adv[1] * f + 1.0, adv[2] * f + 1.0]
		var rr: Dictionary = m.lutar(jg, adv, "aggressive", 3, true)
		print("   f=%s win=%s t_end=%s covers=%d" % [str(f), str(rr.win), str(rr.t_end), (rr.covers as Array).size()])
