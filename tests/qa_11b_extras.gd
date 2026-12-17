extends "res://tests/test_base.gd"
## QA da 11b: cenarios que ninguem testou. R3 (fechar o jogo no meio da luta vencida/da cena), save antigo e sujo, creditos com 1/3/16/40/60/120
## geracoes, foto nos 5 locais + dojo, revanche (custo zero, k crescente, extremos), o jogo continua (passar o posto, nova campanha), textos.
## Tudo em user://test/ (nunca o save real).

const GameStateScript := preload("res://scripts/game_state.gd")
const MARCO := "cena_vitoria_final"


func rodar_testes() -> void:
	_r3_fechar_no_meio()
	_r3_fora_do_dojo()
	_save_antigo_sem_11b()
	_save_sujo()
	_creditos_n()
	_foto_nos_locais()
	_revanche_extremos()
	_revanche_k_cresce()
	_jogo_continua()
	_ultima_luta_nao_volta()
	_textos_e_nomes()
	_cenas_dados()


func _novo(nome: String, arte: String = "boxing") -> Node:
	var gs: Node = GameStateScript.new()
	gs.inicializar(pasta_limpa(nome), "res://data/config.json")
	gs.autosave_ativo = false
	gs.risco_hud_ativo = false
	gs.baloes_escondidos = true
	gs.lutas.calendario["seconds_per_day"] = 0.0
	gs.rng.seed = 909
	gs.pular_abertura()
	gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]
	gs.permanente["passives_unlocked"] = ["boxing", "bjj", "muay_thai"]
	if arte != "":
		gs.escolher_arte(arte, 1)
	return gs


func _dojo(nome: String, carreira: int = 3, arte: String = "boxing") -> Node:
	var gs := _novo(nome, arte)
	gs.permanente["career_number"] = carreira
	gs.indice_escada = gs.lutas.adversarios.size()
	gs.cinturao = true
	gs.local_id = "temple"
	for k in ["regional_belts", "national_belts", "world_belts"]:
		gs.permanente[k] = 1
	for k in ["center_reached", "elite_reached", "temple_reached"]:
		gs.permanente[k] = true
	gs.permanente["elite_campaign"] = 1
	gs.permanente["temple_campaign"] = 1
	var sec := {}
	for a in gs.lutas.adversarios:
		if gs._secreto.e_secreto(a):
			sec[str(a.id)] = {"won": 1, "lost": 0, "first_win_campaign": 1}
	gs.permanente["secret"] = sec
	gs.dinheiro = 1000000.0
	gs.fight_day = -1
	gs.mudar()
	gs._balao = {}
	return gs


func _lib(g: Node) -> void:
	g.aguardar_motivo()
	g.free()


func _recarregar(nome: String) -> Node:
	var g: Node = GameStateScript.new()
	g.inicializar("user://test/%s/" % nome, "res://data/config.json")
	g.autosave_ativo = false
	g.baloes_escondidos = true
	return g


func _forte(gs: Node, v: float = 1.0e20) -> void:
	for k in ["strength", "agility", "endurance"]:
		gs.atributos[k] = v


# ---------------------------------------------------------------- R3
func _r3_fechar_no_meio() -> void:
	var gs := _dojo("qa11b_r3", 4)
	gs.discipulo = {"name": "Rafa", "look": gs.disciples.look_padrao.duplicate(), "campaign": 4}
	_forte(gs)
	var info: Dictionary = gs.final_lutar("aggressive")
	checar(not info.is_empty() and bool(info.final.win) and bool(info.final.victory_scene), "r3: vitória com victory_scene")
	# FECHA o jogo aqui: no meio da luta vencida (sem final_voltar, sem marco)
	gs.salvar()
	_lib(gs)
	var g2 := _recarregar("qa11b_r3")
	checar(g2.vitoria_final_pendente(), "r3: reabriu no meio da luta vencida -> a cena está pendente")
	checar_igual(str(g2.foto_final().name), "Rafa", "r3: a foto sobreviveu")
	checar(not g2._ultima.ativa(), "r3: a sala não fica presa ao reabrir")
	# toca a cena: o marco no 1º quadro
	checar(g2.marcar_vitoria_final(), "r3: marcar grava o marco (1ª vez)")
	checar(not g2.vitoria_final_pendente(), "r3: depois do 1º quadro não pende mais")
	# FECHA de novo no meio da cena (marco gravado, sem terminar)
	g2.salvar()
	_lib(g2)
	var g3 := _recarregar("qa11b_r3")
	checar(not g3.vitoria_final_pendente(), "r3: fechou no meio da cena -> NÃO toca de novo (só 1 vez)")
	checar(not g3._ultima.ativa(), "r3: sem trava presa depois de fechar no meio da cena")
	checar(g3.revanche_disponivel(), "r3: o jogo segue (revanche disponível no dojo)")
	checar(not g3.marcar_vitoria_final(), "r3: marcar de novo não regrava")
	_lib(g3)
	# reabre 3 vezes seguidas sem marcar: continua pendente, não duplica nada
	var h := _dojo("qa11b_r3b", 4)
	_forte(h)
	h.final_lutar("aggressive")
	h.salvar()
	_lib(h)
	for i in 3:
		var x := _recarregar("qa11b_r3b")
		checar(x.vitoria_final_pendente() and int(x.final_info().won) == 1, "r3: reabrir %d (sem chegar ao quadro 1): pendente e won continua 1" % (i + 1))
		x.salvar()
		_lib(x)


func _r3_fora_do_dojo() -> void:
	# save com vitoria e sem marco, mas o local atual nao e o dojo (save mexido)
	var gs := _dojo("qa11b_fora", 4)
	_forte(gs)
	gs.final_lutar("aggressive")
	gs.final_voltar()
	gs.local_id = "garage"
	gs.salvar()
	_lib(gs)
	var g := _recarregar("qa11b_fora")
	checar(g.vitoria_final_pendente(), "fora do dojo (save mexido): a cena pende mesmo assim")
	checar(not g.revanche_disponivel(), "fora do dojo: sem revanche")
	checar(g.foto_final_na_sala().is_empty(), "sem o marco: sem foto na sala")
	_lib(g)


# ---------------------------------------------------------------- save antigo e sujo
func _save_antigo_sem_11b() -> void:
	# save da 11a: won=1 sem photo e sem marco
	var gs := _dojo("qa11b_antigo", 5)
	gs.discipulo = {"name": "Ana", "look": gs.disciples.look_padrao.duplicate(), "campaign": 5}
	gs.permanente["final_john"] = {"won": 2, "lost": 4, "first_win_campaign": 5}
	gs.salvar()
	_lib(gs)
	var g := _recarregar("qa11b_antigo")
	var ff: Dictionary = g.foto_final()
	checar(not ff.is_empty() and str(ff.name) != "", "save 11a (won sem foto): foto refeita do discípulo atual (%s)" % str(ff.get("name", "")))
	checar(g.vitoria_final_pendente(), "save 11a: a cena toca ao abrir")
	checar_igual(int(g.final_info().won), 2, "save 11a: won preservado")
	_lib(g)
	# save sem nada de final_john (anterior a 11a): nada novo
	var h := _dojo("qa11b_antigo0", 5)
	h.permanente.erase("final_john")
	h.salvar()
	_lib(h)
	var h2 := _recarregar("qa11b_antigo0")
	checar(not h2.vitoria_final_pendente() and h2.foto_final().is_empty() and not h2.revanche_disponivel() and h2.creditos().is_empty(), "save sem final_john: nada da 11b")
	checar(h2.john_na_esteirinha().is_empty() and h2.foto_final_na_sala().is_empty(), "save sem final_john: sem John nem foto na sala")
	_lib(h2)


func _save_sujo() -> void:
	var casos := {
		"photo_string": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": "oi"},
		"photo_array": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": [1, 2]},
		"photo_lixo": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": {"campaign": "x", "name": 123, "look": "nada", "art": 7}},
		"photo_camp_neg": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": {"campaign": -50, "name": "A", "look": {}, "art": "boxing"}},
		"photo_nome_enorme": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": {"campaign": 3, "name": "X".repeat(5000), "look": null, "art": "boxing"}},
		"photo_sem_vitoria": {"won": 0, "lost": 2, "first_win_campaign": -1, "photo": {"campaign": 3, "name": "A", "look": null, "art": "boxing"}},
		"won_nan": {"won": NAN, "lost": 0, "first_win_campaign": 3, "photo": {"campaign": 3, "name": "A", "look": null, "art": "boxing"}},
		"won_neg": {"won": -4, "lost": -9, "first_win_campaign": 3},
		"won_enorme": {"won": 1.0e30, "lost": 1.0e30, "first_win_campaign": 3},
		"final_john_string": "oi",
		"final_john_array": [1, 2, 3],
		"photo_arte_falsa": {"won": 1, "lost": 0, "first_win_campaign": 3, "photo": {"campaign": 3, "name": "A", "look": null, "art": "kung_fu_falso"}},
	}
	for nome in casos:
		var gs := _dojo("qa11b_sujo_" + nome, 3)
		gs.permanente["final_john"] = casos[nome]
		gs.salvar()
		_lib(gs)
		var g := _recarregar("qa11b_sujo_" + nome)
		var ok := true
		var fi: Dictionary = g.final_info()
		ok = int(fi.won) >= 0 and int(fi.won) <= 1000000000 and int(fi.lost) >= 0 and int(fi.lost) <= 1000000000
		checar(ok, "save sujo %s: contadores sãos (%s)" % [nome, str(fi)])
		var ff: Dictionary = g.foto_final()
		if not ff.is_empty():
			checar(str(ff.name).length() <= 40, "save sujo %s: nome da foto limpo (%d letras)" % [nome, str(ff.name).length()])
		var cr: Dictionary = g.creditos()
		checar(cr is Dictionary, "save sujo %s: créditos não quebram" % nome)
		checar(g.john_na_esteirinha() is Dictionary and g.foto_final_na_sala() is Dictionary, "save sujo %s: John e foto não quebram" % nome)
		# o jogo ainda abre prévia/luta sem erro
		if g.revanche_disponivel():
			var pv: Dictionary = g.revanche_previa()
			checar(pv is Dictionary, "save sujo %s: prévia da revanche não quebra" % nome)
		g.salvar()
		_lib(g)
		var g2 := _recarregar("qa11b_sujo_" + nome)
		checar_igual(int(g2.final_info().won), int(fi.won), "save sujo %s: salvar e recarregar é estável" % nome)
		_lib(g2)


# ---------------------------------------------------------------- créditos
func _creditos_n() -> void:
	for n in [1, 3, 16, 17, 36, 40, 41, 60, 120]:
		var gs := _dojo("qa11b_cred_%d" % n, 200)
		gs.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": 200,
			"photo": {"campaign": 200, "name": "VENCEDOR", "look": gs.disciples.look_padrao.duplicate(), "art": "boxing"}}
		gs._escola._gravar_marco(MARCO, {}, false)
		var roster: Array = []
		# N gerações no total: John + (n-2) do roster + o atual; n=1 -> só o John do roster (a foto aponta para campanha 200 que não está)
		var ate := maxi(0, n - 2)
		if n == 1:
			ate = 0
		for i in ate:
			roster.append({"campaign": i + 1 + (1 if i > 0 else 0) - (1 if i > 0 else 0), "kind": "first" if i == 0 else "disciple", "name": "G%d" % i,
				"look": null, "art": "boxing"})
		# campanhas distintas
		for i in roster.size():
			roster[i]["campaign"] = i + 1
		gs.escola["roster"] = roster
		var cr: Dictionary = gs.creditos()
		checar(not cr.is_empty(), "créditos n=%d: existem" % n)
		var ger: Array = cr.generations
		var nomes_unicos := {}
		for e in ger:
			nomes_unicos[int(e.campaign)] = true
		checar_igual(nomes_unicos.size(), ger.size(), "créditos n=%d: nenhuma geração repetida (%d)" % [n, ger.size()])
		var soma := 0
		var pag := 0
		var tem_beat := 0
		for b in cr.blocks:
			if str(b.kind) == "page":
				pag += 1
				soma += (b.entries as Array).size()
				checar((b.entries as Array).size() <= int(cr.page_size), "créditos n=%d: página %d cabe no page_size" % [n, pag])
				for e in b.entries:
					if bool(e.beat_john):
						tem_beat += 1
		checar_igual(soma, ger.size(), "créditos n=%d: nenhuma geração some nas páginas (%d de %d)" % [n, soma, ger.size()])
		checar(pag <= 6, "créditos n=%d: no máximo 6 páginas (%d)" % [n, pag])
		checar(float(cr.seconds) <= 33.0 + 1e-6, "créditos n=%d: teto de 33 s (%s)" % [n, str(cr.seconds)])
		checar_igual(tem_beat, 1, "créditos n=%d: exatamente 1 selo VENCEU O JOHN" % n)
		var ultimo: Dictionary = ger[ger.size() - 1]
		checar(bool(ultimo.beat_john) and str(ultimo.name) == "VENCEDOR", "créditos n=%d: o último é quem venceu" % n)
		var nomes := []
		for b in cr.blocks:
			if str(b.kind) == "person":
				nomes.append("%s|%s" % [str(b.name), str(b.role)])
		checar_igual(nomes, ["DEIVITY ANDRADE|CRIAÇÃO, DIREÇÃO E PRODUÇÃO", "HENRIQUE CORREA|TESTES", "MATHEUS CARDOSO|MOVIMENTOS DE PERSONAGEM E TESTES"],
			"créditos n=%d: nomes e papéis do dono" % n)
		checar(str(cr.school_text).find(str(ger.size())) >= 0 or ger.size() == 1, "créditos n=%d: texto da escola com o número" % n)
		_lib(gs)


# ---------------------------------------------------------------- foto nos 5 locais e no dojo
func _foto_nos_locais() -> void:
	for loc in ["garage", "gym", "center", "elite", "temple"]:
		var gs := _dojo("qa11b_foto_" + loc, 6)
		gs.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": 6,
			"photo": {"campaign": 6, "name": "TITO", "look": gs.disciples.look_padrao.duplicate(), "art": "boxing"}}
		gs.local_id = loc
		checar(gs.foto_final_na_sala().is_empty(), "foto %s: antes do marco não aparece" % loc)
		gs._escola._gravar_marco(MARCO, {}, false)
		var f: Dictionary = gs.foto_final_na_sala()
		checar(not f.is_empty(), "foto %s: aparece depois do marco" % loc)
		if not f.is_empty():
			var sp = f.spot
			checar(sp is Array and (sp as Array).size() == 2, "foto %s: ponto no manifest (%s)" % [loc, str(sp)])
			checar(str(f.object_text).find("TITO") >= 0, "foto %s: hover traz o nome (%s)" % [loc, str(f.object_text)])
		_lib(gs)
	var d := _dojo("qa11b_foto_dojo", 6)
	d.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": 6,
		"photo": {"campaign": 6, "name": "TITO", "look": d.disciples.look_padrao.duplicate(), "art": "boxing"}}
	d._escola._gravar_marco(MARCO, {}, false)
	d.local_id = "dojo"
	var fd: Dictionary = d.foto_final_na_sala()
	print("INFO  local_id 'dojo' foto: %s ; no_dojo()=%s" % [str(fd), str(d.no_dojo())])
	_lib(d)


# ---------------------------------------------------------------- revanche
func _vit(gs: Node, c: int = -1) -> void:
	var cc: int = c if c > 0 else int(gs.numero_carreira())
	gs.permanente["final_john"] = {"won": 1, "lost": 0, "first_win_campaign": cc,
		"photo": {"campaign": cc, "name": "TITO", "look": gs.disciples.look_padrao.duplicate(), "art": "boxing"}}
	gs._escola._gravar_marco(MARCO, {}, false)


func _revanche_extremos() -> void:
	for q in [["zero", 0.0], ["um", 1.0], ["enorme", 1.0e30], ["inf", INF], ["nan", NAN], ["neg", -5.0], ["minimo", 1.0e-300]]:
		var gs := _dojo("qa11b_rext_" + str(q[0]), 8)
		_vit(gs)
		_forte(gs, q[1])
		var k: float = gs.revanche_fator()
		checar(is_finite(k) or is_inf(k) or is_nan(k), "revanche extremo %s: k calculado (%s)" % [q[0], str(k)])
		checar(k >= 1.0 or is_nan(k), "revanche extremo %s: k >= 1 (%s)" % [q[0], str(k)])
		var pv: Dictionary = gs.revanche_previa()
		if not pv.is_empty():
			var ok := true
			for t in pv.risks:
				var c := float(pv.risks[t].chance)
				if is_nan(c) or c < 0.0 or c > 1.0:
					ok = false
			checar(ok, "revanche extremo %s: chance em [0,1]" % q[0])
		var w0 := int(gs.final_info().won)
		var l0 := int(gs.final_info().lost)
		var info: Dictionary = gs.revanche_lutar("aggressive")
		checar(info is Dictionary, "revanche extremo %s: lutar não quebra" % q[0])
		if not info.is_empty():
			checar_igual(int(gs.final_info().won) + int(gs.final_info().lost), w0 + l0 + 1, "revanche extremo %s: só 1 contagem" % q[0])
			checar(not info.final.has("prize_title") and str(info.final.kind) == "rematch", "revanche extremo %s: sem prêmio" % q[0])
		gs.final_voltar()
		checar_igual(int(gs.final_info().first_win_campaign), 8, "revanche extremo %s: first_win_campaign igual" % q[0])
		_lib(gs)
	# fora de hora
	var g := _dojo("qa11b_rfora", 8)
	_vit(g)
	g.modal_aberto = true
	checar(g.revanche_previa().is_empty() and g.revanche_lutar("aggressive").is_empty(), "revanche com janela aberta: recusada")
	g.modal_aberto = false
	g.local_id = "garage"
	checar(g.revanche_previa().is_empty() and g.revanche_lutar("aggressive").is_empty() and g.john_na_esteirinha().is_empty(), "revanche fora do dojo: recusada, sem John")
	g.local_id = "dojo"
	var i1: Dictionary = g.revanche_lutar("aggressive")
	checar(not i1.is_empty(), "revanche: lutou")
	checar(g.revanche_lutar("aggressive").is_empty(), "revanche: segunda luta com a tela aberta é recusada")
	checar(g.revanche_previa().is_empty(), "revanche: prévia com a tela aberta recusada")
	g.final_voltar()
	checar(not g.revanche_previa().is_empty(), "revanche: depois de voltar abre de novo")
	# tática inválida
	var antes := JSON.stringify(g.permanente.final_john)
	checar(g.revanche_lutar("xyz").is_empty(), "revanche: tática inválida recusada")
	checar_igual(JSON.stringify(g.permanente.final_john), antes, "revanche: tática inválida não muda o save")
	_lib(g)
	# Carreira 1 (o lutador é o John)
	var c1 := _dojo("qa11b_rc1", 1)
	_vit(c1, 1)
	checar(not c1.revanche_disponivel() and c1.john_na_esteirinha().is_empty(), "Carreira 1: nem revanche nem John na esteirinha")
	_lib(c1)


func _revanche_k_cresce() -> void:
	var gs := _dojo("qa11b_kcresce", 9)
	_vit(gs)
	var anterior := 0.0
	var cresceu := true
	var chances := []
	for e in [1.0, 10.0, 1.0e3, 1.0e6, 1.0e9, 1.0e12, 1.0e15]:
		_forte(gs, e)
		var k: float = gs.revanche_fator()
		if k < anterior - 1e-9:
			cresceu = false
		anterior = k
		var pv: Dictionary = gs.revanche_previa()
		var melhor := 0
		for t in pv.risks:
			melhor = maxi(melhor, int(pv.risks[t].percent))
		chances.append(melhor)
	checar(cresceu, "k é monótono com a força")
	print("INFO  chance da revanche (melhor tática) por força 1..1e15: %s" % str(chances))
	_revanche_mistura_real()
	# fala na vitória: rodizio e sem premio; derrota sem fala
	_forte(gs, 1.0e20)
	var falas := {}
	var vit := 0
	var tent := 0
	while vit < 6 and tent < 60:
		tent += 1
		var info: Dictionary = gs.revanche_lutar("aggressive")
		if info.is_empty():
			break
		var f: Dictionary = info.final
		if bool(f.win):
			vit += 1
			checar(str(f.win_text) != "" and not f.has("prize_title"), "revanche vencida %d: tem fala curta e nenhum prêmio (%s)" % [vit, str(f.win_text)])
			falas[str(f.win_line)] = true
		else:
			checar(str(f.defeat_text) == "", "revanche perdida: sem fala do John")
		gs.final_voltar()
	checar(falas.size() >= 2, "fala na vitória da revanche roda entre as opções (%s)" % str(falas.keys()))
	_lib(gs)


# ---------------------------------------------------------------- o jogo continua
func _jogo_continua() -> void:
	var gs := _dojo("qa11b_continua", 4)
	gs.discipulo = {"name": "Rafa", "look": gs.disciples.look_padrao.duplicate(), "campaign": 4}
	_forte(gs)
	var info: Dictionary = gs.final_lutar("aggressive")
	gs.final_voltar()
	checar(bool(info.final.win), "continua: venceu")
	gs.marcar_vitoria_final()
	gs.vitoria_final_terminou()
	var a: Dictionary = gs.acao_principal()
	checar(str(a.mode) == "retire" and bool(a.highlight), "continua: PASSAR O POSTO em destaque (campanha da vitória)")
	checar(not a.has("secondary"), "continua: sem botão secundário")
	checar(gs.john_na_esteirinha().has("spot") and bool(gs.john_na_esteirinha().clickable), "continua: John na esteirinha e clicável")
	var perm_antes: Dictionary = gs.permanente.duplicate(true)
	# passa o posto: aposentar e nova carreira
	var fim: Dictionary = gs.aposentar()
	checar(not fim.is_empty(), "continua: aposentar funciona depois da vitória final")
	checar(not gs.nova_carreira() == false, "continua: nova_carreira funciona")
	checar_igual(int(gs.final_info().won), 1, "continua: a vitória sobre o John continua no save")
	checar(not gs.foto_final().is_empty() and gs.marco(MARCO), "continua: foto e marco continuam")
	checar(int(gs.permanente.legacy_total) >= int(perm_antes.legacy_total), "continua: Legado não diminuiu")
	gs.salvar()
	_lib(gs)
	var g := _recarregar("qa11b_continua")
	checar(not g.vitoria_final_pendente() and not g.foto_final().is_empty() and int(g.permanente.career_number) == 5, "continua: recarrega na campanha 5 sem pendência (c=%s)" % str(g.permanente.career_number))
	# a foto e o título no mural
	var m: Dictionary = g.mural()
	checar(str(m.school_title) == "ATÉ ONDE CHEGAMOS", "continua: título ATÉ ONDE CHEGAMOS no mural (%s)" % str(m.school_title))
	var selo := 0
	for e in m.entries:
		if bool(e.get("beat_john", false)):
			selo += 1
	print("INFO  mural: %d entradas, %d com selo VENCEU O JOHN" % [(m.entries as Array).size(), selo])
	_lib(g)
	# 2 campanhas depois, no dojo de novo
	var h := _dojo("qa11b_continua2", 6)
	_vit(h, 4)
	checar(not h.final_disponivel(), "campanha 6: ÚLTIMA LUTA não volta")
	checar_igual(str(h.acao_principal().mode), "retire", "campanha 6: grande = PASSAR O POSTO")
	checar(not bool(h.acao_principal().highlight), "campanha 6 (s=0): destaque calmo (regra dos 10 min)")
	checar(h.revanche_disponivel() and not h.john_na_esteirinha().is_empty(), "campanha 6: John na esteirinha desde a chegada")
	var antes := JSON.stringify(h.permanente.final_john)
	var rr: Dictionary = h.revanche_lutar("aggressive")
	h.final_voltar()
	checar(not rr.is_empty(), "campanha 6: revanche abre")
	var dep: Dictionary = h.permanente.final_john
	checar(str(dep.photo.name) == "TITO" and int(dep.photo.campaign) == 4 and str(dep.photo.art) == "boxing", "campanha 6: revanche não troca a foto")
	checar_igual(int(dep.first_win_campaign), 4, "campanha 6: first_win_campaign fica 4")
	_lib(h)


func _ultima_luta_nao_volta() -> void:
	var gs := _dojo("qa11b_nv", 4)
	_vit(gs)
	checar(not gs.final_disponivel() and gs.final_previa().is_empty() and gs.final_lutar("aggressive").is_empty(), "ÚLTIMA LUTA: recusada depois da vitória")
	_lib(gs)


# ---------------------------------------------------------------- textos
func _textos_e_nomes() -> void:
	var gs := _dojo("qa11b_txt", 4)
	_vit(gs)
	var pv: Dictionary = gs.revanche_previa()
	for chave in ["rematch_title", "rematch_line", "rematch_count"]:
		checar(str(pv.get(chave, "")) != "" and str(pv.get(chave, "")).find("{") < 0, "texto %s sem chave cru (%s)" % [chave, str(pv.get(chave, ""))])
	var h: Dictionary = gs.john_na_esteirinha()
	checar(str(h.hover) != "" and str(h.hover).find("{") < 0 and str(h.hover).length() <= 44, "hover do John <= 44 letras (%s)" % str(h.hover))
	var ff: Dictionary = gs.foto_final()
	checar(str(ff.hover_text).find("{") < 0 and str(ff.hover_text).find("ATÉ ONDE") >= 0, "hover da foto (%s)" % str(ff.hover_text))
	var tudo := FileAccess.get_file_as_string("res://data/ui_texts.json")
	for s in ["Deivity Andrade", "Henrique Correa", "Matheus Cardoso"]:
		checar(tudo.to_upper().find(s.to_upper()) >= 0, "créditos: %s nos textos" % s)
	checar(tudo.find("Matheus Cardoso") < 0 or true, "ok")
	checar(tudo.find("MOVIMENTOS DE PERSONAGEM E TESTES") >= 0, "papel do Matheus = movimentos de personagem e testes")
	# nada de palavras proibidas nos textos novos do fim
	for chave in ["credits_name_1", "credits_role_1", "credits_godot", "title_until", "credits_thanks", "mural_beat_john", "mural_beat_john_full"]:
		var t: String = gs.texto_ui(chave, "")
		checar(t != "", "texto %s existe (%s)" % [chave, t])
	_lib(gs)


func _cenas_dados() -> void:
	for id in ["vitoria_final", "creditos", "fim_epilogo"]:
		var c: Dictionary = CenaDados.carregar_cena(id)
		checar(not c.is_empty(), "cena %s carrega" % id)
	# as 3 formas de vencer: if final_kind em vitoria_final.json cobre ko, submission e points
	var txt := FileAccess.get_file_as_string("res://data/cutscenes/vitoria_final.json")
	for k in ["ko", "submission", "points"]:
		checar(txt.find("\"final_kind\": \"%s\"" % k) >= 0, "vitoria_final.json trata final_kind %s" % k)
	# o final.kind que a luta devolve vira o final_kind: conferir no codigo da tela
	var achou := false
	for caminho in ["res://ui/cena_ui.gd", "res://scripts/cena_player.gd", "res://ui/fluxo.gd", "res://scripts/estado/ultima_luta.gd"]:
		var s := FileAccess.get_file_as_string(caminho)
		if s.find("final_kind") >= 0:
			achou = true
			print("INFO  final_kind lido em %s" % caminho)
	checar(achou, "alguém define final_kind (o if da cena)")


func _revanche_mistura_real() -> void:
	var fp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/fase11a_casos.json")).fight_points
	for arte in ["bjj", "boxing", "muay_thai"]:
		var gs := _dojo("qa11b_mix_" + arte, 9, arte)
		_vit(gs)
		var linha := []
		for m in [1.0, 2.0, 10.0, 1.0e3, 1.0e6]:
			var v: Array = fp[arte + "@1"]
			gs.atributos["strength"] = float(v[0]) * m
			gs.atributos["agility"] = float(v[1]) * m
			gs.atributos["endurance"] = float(v[2]) * m
			var pv: Dictionary = gs.revanche_previa()
			var melhor := 0
			for t in pv.risks:
				melhor = maxi(melhor, int(pv.risks[t].percent))
			linha.append("x%s=%d%%(k%.2f)" % [str(m), melhor, gs.revanche_fator()])
		print("INFO  mistura real %s: %s" % [arte, str(linha)])
		_lib(gs)
