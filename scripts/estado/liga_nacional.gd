extends RefCounted
## Fase 8b1: liga nacional (4 lutas do centro depois do James regional), cinturão nacional, o James preparado que estuda o jeito
## da escola, sinais por trava e telão. Trabalha nas variáveis do GameState (`gs`); as funções públicas têm repasse no GameState.
## Dados: data/league_national.json (lido pelo FightData). Design: docs/fases/fase8b1-design.md. Nenhuma conta nova no motor:
## a passiva do James é montada aqui (guarda + trava do jeito estudado) e viaja como 4º item do array dele, como as outras.

var gs: EstadoJogo  # o GameState (autoload)

const TIPOS := ["fast_hands", "counter_punch", "submission", "top_control", "shin", "thai_clinch", "sheet"]  # 10c2: sheet = O LENÇOL (plano B)
# nome do jeito (chave de ui_texts) por tipo de passiva do jogador, e o padrão se a chave faltar
const NOME_JEITO := {"fast_hands": ["passive_boxing_name", "MÃO RÁPIDA"], "counter_punch": ["passive_counter_punch_name", "CONTRAGOLPISTA"],
	"submission": ["passive_bjj_name", "FINALIZAÇÃO"], "top_control": ["passive_top_control_name", "POR CIMA"],
	"shin": ["passive_muay_thai_name", "CANELA"], "thai_clinch": ["passive_thai_clinch_name", "CLINCH"],
	"sheet": ["passive_gato_preto_name", "O LENÇOL"]}
# sinal na tela (sufixo de `fight_opp_block_*`) por tipo de passiva do jogador travada
const SINAL_DA_TRAVA := {"fast_hands": "adv_iron_chin", "top_control": "adv_wide_base", "thai_clinch": "adv_slippery",
	"counter_punch": "counter", "shin": "spin", "submission": "sub"}


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- liga e cinturão
## Existe liga nacional nos dados (arquivo lido)?
func existe() -> bool:
	return not gs.lutas.liga_por_id("national").is_empty()


## A liga nacional está aberta: a escada passou do adversário depois do qual ela abre (o James regional).
func liga_aberta() -> bool:
	if not existe():
		return false
	var i: int = gs.lutas.indice_adversario(str(gs.lutas.liga_por_id("national").after))
	return i >= 0 and gs.indice_escada > i


## Cinturão nacional = a escada passou do campeão (`national_belt`). Não é salvo: sai do índice.
func cinturao_nacional() -> bool:
	var i: int = gs.lutas.indice_cinturao_nacional()
	return i >= 0 and gs.indice_escada > i


func e_nacional(opp: Dictionary) -> bool:
	return str(opp.get("league", "")) == "national"


## O James preparado (adversário nacional com `rival: "james"`).
func e_james_nac(opp: Dictionary) -> bool:
	return e_nacional(opp) and str(opp.get("rival", "")) == "james"


## 9a2: o jeito com que a luta em fechamento foi lutada ("" fora de `concluir_luta`): o James estuda o do plano B quando foi ele que venceu.
var tipo_luta := ""


func tipo_do_jogador() -> String:
	return str(gs.motor.passiva.get("type", ""))


func nome_do_jeito(tipo: String) -> String:
	if not NOME_JEITO.has(tipo):
		return ""
	return gs.texto_ui(NOME_JEITO[tipo][0], NOME_JEITO[tipo][1]).to_upper()


# ---------------------------------------------------------------- o James estuda a escola (§4.1)
func _rival_bruto() -> Dictionary:
	var r = gs.escola.get("rival", {})
	return r if r is Dictionary else {}


## Tipo estudado: o jeito da última vitória da escola sobre o James NUMA CAMPANHA ANTERIOR ("" = nunca / save antigo).
func estudado() -> String:
	var r := _rival_bruto()
	var ultimo := str(r.get("last_win_type", ""))
	if int(r.get("last_win_campaign", 0)) < gs.numero_carreira():
		return ultimo
	return str(r.get("prev_win_type", ""))


## A passiva que vale na luta contra `opp` ({} = nenhuma). Só o James preparado muda: guarda + `locks {estudado: study[estudado]}`.
## Prévia, risco, motivo e luta passam todos por aqui (a prévia continua honesta por construção).
func passiva_efetiva(opp: Dictionary) -> Dictionary:
	var pv = opp.get("passive", {})
	if not (pv is Dictionary) or pv.is_empty():
		return {}
	if pv.has("read"):
		return gs._mundial.passiva_lida(pv)  # 9b: o Bento lê o jeito principal do jogador
	if not pv.has("study"):
		return pv
	var r := {"id": str(pv.id)}
	if pv.has("guard"):
		r["guard"] = pv.guard
	var est := estudado()
	if est != "" and pv.study.has(est):
		r["locks"] = {est: pv.study[est]}
	if pv.has("locks"):
		var l: Dictionary = r.get("locks", {})
		for t in pv.locks:
			if not l.has(t):
				l[t] = pv.locks[t]
		r["locks"] = l
	return r


## Grava a vitória da escola sobre o James (regional ou nacional): o jeito dela vira o "último"; se a campanha mudou, o último passa para `prev`.
func gravar_vitoria_sobre_james() -> void:
	if not existe():
		return
	var r := _rival_bruto()
	if r.is_empty():
		return
	var camp := gs.numero_carreira()
	if int(r.get("last_win_campaign", 0)) != camp:
		r["prev_win_type"] = str(r.get("last_win_type", ""))
	r["last_win_type"] = tipo_luta if tipo_luta != "" else tipo_do_jogador()
	r["last_win_campaign"] = camp


# ---------------------------------------------------------------- prévia e tela de luta
## Ajusta as chaves da prévia (`chaves_previa` já montou as da 8a1): o campeão e o James preparado. Só mexe nos nacionais.
func ajustar_previa(opp: Dictionary, r: Dictionary) -> void:
	if not e_nacional(opp) or r.is_empty():
		return
	var tipo := tipo_do_jogador()
	if e_james_nac(opp):
		var est := estudado()
		var pv := passiva_efetiva(opp)
		if not pv.has("locks"):
			est = ""
		r["opp_studied"] = est
		r["opp_passive_hits"] = true
		if est == "":
			r["opp_passive_hits_text"] = gs.texto_ui("opp_passive_guard_hits", "ATRAPALHA: TODOS NO 1º ROUND")
		elif est == tipo:
			r["opp_passive_hits_text"] = gs.preencher(gs.texto_ui("opp_passive_studied", "ELE ESTUDOU SEU JEITO: {jeito}"), {"jeito": nome_do_jeito(est)})
		else:
			r["opp_passive_hits_text"] = gs.preencher(gs.texto_ui("opp_passive_studied_other", "ELE ESTUDOU: {jeito}. VOCÊ MUDOU: SÓ A GUARDA"), {"jeito": nome_do_jeito(est)})
	elif str(opp.get("passive", {}).get("id", "")) == "adv_champion":
		var jeito := nome_do_jeito(tipo)
		if jeito == "":
			jeito = gs.texto_ui("opp_passive_adv_champion_jeito", "TODOS OS JEITOS")
		r["opp_passive_hits"] = true
		r["opp_passive_hits_text"] = gs.preencher(gs.texto_ui("opp_passive_half", "ATRAPALHA: {jeito} (METADE)"), {"jeito": jeito})


## Campos extras de `info_luta` (`opp_passive`) para os nacionais e os sinais por trava:
## `block_kind` = o tipo de passiva do jogador que a trava segura ("" se nenhum; é a chave de `signals_by_lock` do manifest),
## `block_text` já no texto certo, `studied` (James: tipo estudado ou ""), `read_tape` (James: a trava estudada vale contra o seu jeito).
## `tipo_usado` (9a2): o jeito do motor que lutou (o do plano B, se foi ele); "" = o principal.
func completar_info_luta(opp: Dictionary, r: Dictionary, tipo_usado: String = "") -> void:
	var pv := passiva_efetiva(opp)
	var tipo := tipo_usado if tipo_usado != "" else tipo_do_jogador()
	var kind := tipo if (tipo != "" and gs.trava_ativa(pv, tipo)) else ""  # 9a2: só trava ativa (um x1,25 não segura nada)
	r["block_kind"] = kind
	if kind != "" and SINAL_DA_TRAVA.has(kind):
		var t := gs.texto_ui("fight_opp_block_%s" % SINAL_DA_TRAVA[kind], "")
		if t != "":
			r["block_text"] = t
		var t2 := gs._secreto.texto_trava(opp, kind)  # 10d2: A PRENSA tem o sinal dela (NÃO DOBRA! / TRAVOU!)
		if t2 != "":
			r["block_text"] = t2
	if e_james_nac(opp):
		var est := estudado() if pv.has("locks") else ""
		r["studied"] = est
		r["read_tape"] = est != "" and est == tipo


## Marcas do telão ao vivo (arena nacional): [{index, t, who (quem bate), target (quem apanha/cai), kind "crit"|"fall"}] com os
## acertos críticos e o golpe final (`fall`). O UI repete esses momentos no telão. [] fora da liga nacional.
func marcas_do_telao(opp: Dictionary, eventos: Array) -> Array:
	var r: Array = []
	if not e_nacional(opp) and not gs._mundial.e_mundial(opp):
		return r
	for i in eventos.size():
		var e: Dictionary = eventos[i]
		var cai: bool = str(e.get("finish", "")) != "" or bool(e.get("ko", false))
		if cai:
			r.append({"index": i, "t": float(e.t), "who": int(e.who), "target": int(e.get("target", 1 - int(e.who))), "kind": "fall"})
		elif str(e.get("type", "")) == "crit" or str(e.get("kind", "")) == "crit":
			r.append({"index": i, "t": float(e.t), "who": int(e.who), "target": int(e.get("target", 1 - int(e.who))), "kind": "crit"})
	return r


# ---------------------------------------------------------------- vitória: cinturão e marcos
## Chamada de `_liga.ao_vencer` (depois de somar a escada). {national_invite (venceu o James regional e a liga existe),
## national_belt (ganhou AGORA), first_national_belt (o 1º da linhagem)}; os gatilhos das falas do Osmar saem daqui.
func ao_vencer(opp: Dictionary) -> Dictionary:
	var r := {}
	if not existe():
		return r
	if bool(opp.get("regional_belt", false)):
		r["national_invite"] = true
	if bool(opp.get("national_belt", false)):
		r["national_belt"] = true
		gs.permanente["national_belts"] = int(gs.permanente.get("national_belts", 0)) + 1
		if int(gs.permanente.get("first_national_belt_campaign", 0)) <= 0:
			gs.permanente["first_national_belt_campaign"] = gs.numero_carreira()
		r["first_national_belt"] = gs._escola._gravar_marco("national_belt_first", {}, false)
		if r.first_national_belt:
			gs.disparar_gatilho("national_belt_first")
	return r


## Chamada em `mudar()`: a 1ª chegada ao local da liga nacional (o centro) com a liga aberta grava o marco. Devolve true se gravou AGORA
## (quem chama dispara o gatilho depois do salvar).
func ao_mudar_para(local: String) -> bool:
	if not liga_aberta() or local != str(gs.lutas.liga_por_id("national").location):
		return false
	return gs._escola._gravar_marco("national_league_opened", {}, false)


## A fala do Osmar da abertura da liga espera a da chegada ao centro (a de prioridade 9 ganharia dela na mesma vaga e a
## "pendura a foto ali, torta" se perderia). Chamada no início de `_resolver_gatilhos`; só dispara com a vaga e o balão livres.
var fala_pendente := false


func tick_fala() -> void:
	if not fala_pendente or not gs._gatilhos_quadro.is_empty() or not gs._vaga.is_empty() or not gs._balao.is_empty():
		return
	fala_pendente = false
	gs.disparar_gatilho("national_league_opened")


## Ao carregar: save parado no centro com a liga aberta (e save antigo no fim da 8a2) abre a liga (marco + fala, uma vez);
## a fala nunca se perde. Vem DEPOIS de `_reiniciar_falas`.
func ao_carregar() -> void:
	if not liga_aberta():
		return
	if gs.local_id == str(gs.lutas.liga_por_id("national").location):
		if gs._escola._gravar_marco("national_league_opened", {}, false) or not gs.escola.lines_seen.has("cl_liga_nacional"):
			gs.disparar_gatilho("national_league_opened")
	if cinturao_nacional() and not gs.escola.lines_seen.has("cl_cinturao_nacional"):
		gs._escola._gravar_marco("national_belt_first", {}, false)
		gs.disparar_gatilho("national_belt_first")


# ---------------------------------------------------------------- o James preparado: placar e falas (§4.3)
## Chamada de `_liga.registrar_luta` para o James nacional (vitória ou derrota), ANTES do salvar().
func registrar_luta(ganhou: bool) -> void:
	if not gs.escola.has("rival"):
		gs.escola["rival"] = {"met": 0, "school_wins": 0, "james_wins": 0}
	var r: Dictionary = gs.escola["rival"]
	r["nac_met"] = int(r.get("nac_met", 0)) + 1
	if ganhou:
		r["nac_school_wins"] = int(r.get("nac_school_wins", 0)) + 1
		gravar_vitoria_sobre_james()


func situacao_intro() -> String:
	var est := estudado() if passiva_efetiva(gs.proximo_adversario()).has("locks") else ""
	if est == "":
		return "first"
	return "studied" if est == tipo_do_jogador() else "changed"


func intro_pendente() -> bool:
	return not bool(gs.rival_spoke.get("before_nac", false))


func ids_intro() -> Array:
	return gs._liga._falas_em_ordem(gs._complexo.prefixo_intro_nacional(situacao_intro())).map(func(f: Dictionary) -> String: return str(f.id))


## Id da fala de depois ("" se já falou nesta campanha). `ganhou` = o jogador venceu (a fala é do ponto de vista do James).
func id_depois(ganhou: bool) -> String:
	if bool(gs.rival_spoke.get("after_nac", false)):
		return ""
	var sit := "first" if int(_rival_bruto().get("nac_met", 0)) == 0 else "many"
	var jr: String = gs._complexo.id_depois_respeito(ganhou, sit == "first")  # 8b2: depois do respeito, as falas `rival_jr_*`
	if jr != "":
		return jr
	var id := "rival_jn_after_%s_%s_1" % ["lose" if ganhou else "win", sit]
	return id if not gs.dialogos.linha(id).is_empty() else ""


## Em lutar(): grava `before_nac` / `after_nac` AGORA e devolve {intro_lines, intro_falas, outro_line, outro_fala}.
func falas_da_luta(ganhou: bool) -> Dictionary:
	var r := {"intro_lines": [], "intro_falas": [], "outro_line": "", "outro_fala": {}}
	if intro_pendente():
		var falas: Array = gs._liga._falas_em_ordem(gs._complexo.prefixo_intro_nacional(situacao_intro()))
		r["intro_falas"] = falas
		r["intro_lines"] = falas.map(func(f: Dictionary) -> String: return str(f.id))
		gs.rival_spoke["before_nac"] = true
		var jr := gs._ringue.james_fala_e_marcar()  # 8b4: 1 balão fixo a mais (campeão do Ringue vencido + respeito), depois das falas de entrada
		if not jr.is_empty():
			falas.append(jr)
			r["intro_lines"].append(str(jr.id))
	# 8b2: a 1ª vitória sobre o James preparado com o complexo já alcançado: os 5 balões do respeito NO LUGAR da fala de depois
	var resp: Dictionary = gs._complexo.gravar_respeito(gs.proximo_adversario()) if ganhou else {}
	if not resp.is_empty():
		r["respect_lines"] = resp.lines
		r["respect_falas"] = resp.falas
		r["respect_seconds"] = resp.balloon_seconds
		r["respect_max_seconds"] = resp.max_seconds
		gs.rival_spoke["after_nac"] = true
		return r
	var id := id_depois(ganhou)
	if id != "":
		var l: Dictionary = gs.dialogos.linha(id)
		r["outro_line"] = id
		r["outro_fala"] = {"id": id, "speaker": str(l.speaker), "text": gs.dialogos.texto_balao(l)}
		gs.rival_spoke["after_nac"] = true
	return r


# ---------------------------------------------------------------- save (tudo opcional; ausente = padrão)
## Campos planos do placar nacional e do estudo dentro de `school.rival` (`b` = bruto do save, `rv` = o validado, que recebe os campos).
func validar_rival(b: Variant, rv: Dictionary) -> void:
	var nm := 0
	var nw := 0
	var ult := ""
	var prev := ""
	var camp := 0
	if b is Dictionary:
		nm = gs._inteiro_valido(b.get("nac_met", 0), 1.0e9)
		nw = gs._inteiro_valido(b.get("nac_school_wins", 0), 1.0e9)
		ult = _tipo_valido(b.get("last_win_type", ""))
		prev = _tipo_valido(b.get("prev_win_type", ""))
		camp = gs._inteiro_valido(b.get("last_win_campaign", 0), 1.0e9)
	if nw > nm:
		nm = nw
	if camp > gs.numero_carreira():
		camp = gs.numero_carreira()
	rv["nac_met"] = nm
	rv["nac_school_wins"] = nw
	rv["last_win_type"] = ult
	rv["prev_win_type"] = prev
	rv["last_win_campaign"] = camp


func _tipo_valido(v: Variant) -> String:
	var t := str(v) if v is String else ""
	if t != "" and not (t in TIPOS):
		gs._avisar("Jeito estudado inválido ('%s'): ignorado." % t)
		return ""
	return t


## career.rival_spoke -> {before, after, before_nac, after_nac}.
func validar_falou(v: Variant, r: Dictionary) -> void:
	for chave in ["before_nac", "after_nac"]:
		r[chave] = v is Dictionary and typeof(v.get(chave, false)) == TYPE_BOOL and v.get(chave, false)


## permanent.national_belts / first_national_belt_campaign (ausente = 0; só entram quando > 0).
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var n := gs._inteiro_valido(p.get("national_belts", 0), 1.0e9)
	var c := gs._inteiro_valido(p.get("first_national_belt_campaign", 0), 1.0e9)
	if n > 0:
		r["national_belts"] = n
	if c > 0:
		r["first_national_belt_campaign"] = c
