extends RefCounted
## Fase 9b: liga mundial (4 lutas no complexo depois do campeão nacional), Bento Arrimo (lê o jeito principal), cinturão mundial,
## placa DIAS SEM CAIR e o "momento" do campeão. Trabalha nas variáveis do GameState (`gs`); a API pública tem repasse no GameState.
## Dados: data/league_world.json (lido pelo FightData; arquivo ausente = jogo da 9a). Design: docs/fases/fase9b-design.md.
## Nenhuma conta nova no motor: a passiva dele é montada aqui (guarda + trava do jeito principal) e viaja como 4º item do array dele.

var gs: EstadoJogo  # o GameState (autoload)
var fala_pendente := false  # a fala do Osmar da abertura da liga espera a da chegada ao complexo (mesmo molde da liga nacional)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- liga e cinturão
func existe() -> bool:
	return not gs.lutas.liga_por_id("world").is_empty()


## A liga mundial está aberta: a escada passou do campeão nacional.
func liga_aberta() -> bool:
	if not existe():
		return false
	var i: int = gs.lutas.indice_adversario(str(gs.lutas.liga_por_id("world").after))
	return i >= 0 and gs.indice_escada > i


## Cinturão mundial = a escada passou do Bento (`world_belt`). Não é salvo: sai do índice.
func cinturao_mundial() -> bool:
	var i: int = gs.lutas.indice_cinturao_mundial()
	return i >= 0 and gs.indice_escada > i


func e_mundial(opp: Dictionary) -> bool:
	return str(opp.get("league", "")) == "world"


func e_bento(opp: Dictionary) -> bool:
	return e_mundial(opp) and bool(opp.get("world_belt", false))


## Há luta mundial pela frente? (o HUD troca "CAMPANHA COMPLETA" por `league_world_next` enquanto houver)
func mundial_pela_frente() -> bool:
	return liga_aberta() and gs.indice_escada < gs.lutas.adversarios.size()


# ---------------------------------------------------------------- a passiva do Bento (§4.1)
## `pv` é a passiva do JSON (com `read`). Devolve {id, guard, locks {tipo do jogador: read[tipo]}}; sem arte só a guarda.
func passiva_lida(pv: Dictionary) -> Dictionary:
	var r := {"id": str(pv.id)}
	if pv.has("guard"):
		r["guard"] = pv.guard
	var tipo := gs._nacional.tipo_do_jogador()
	var lido: Dictionary = pv.get("read", {})
	if tipo != "" and lido.has(tipo):
		r["locks"] = {tipo: lido[tipo]}
	if pv.has("locks"):
		var l: Dictionary = r.get("locks", {})
		for t in pv.locks:
			if not l.has(t):
				l[t] = pv.locks[t]
		r["locks"] = l
	return r


## Prévia (chamada depois de `_liga.chaves_previa`): o texto do Bento e as chaves dele. Só mexe no campeão mundial.
func ajustar_previa(opp: Dictionary, r: Dictionary) -> void:
	if not e_bento(opp) or r.is_empty():
		return
	var tipo := gs._nacional.tipo_do_jogador()
	if tipo != "":
		var jeito := gs._nacional.nome_do_jeito(tipo)
		r["opp_passive_hits"] = true
		r["opp_passive_hits_text"] = gs.preencher(gs.texto_ui("opp_passive_adv_legend_read_hits_text", "ELE LÊ O SEU {JEITO}. GUARDA FECHADA NOS 2 PRIMEIROS ROUNDS"),
			{"JEITO": jeito, "jeito": jeito})
	r["opp_read"] = tipo  # o jeito que ele lê ("" sem arte: só a guarda)
	var falas := falas_da_previa(opp)
	r["coach_line"] = str(falas.get("coach_line", ""))
	r["james_line"] = str(falas.get("james_line", ""))
	r["legend_sign"] = placa_info()
	gs._templo.ajustar_previa(r)  # 9c1: dica de 2ª arte (plan_b_tip_line), só texto


## Campos extras de `info_luta` do Bento: `read_kind` (= `block_kind`, o jeito lido que a trava segurou) e `legend`.
func completar_info_luta(opp: Dictionary, r: Dictionary) -> void:
	if not e_bento(opp):
		return
	r["read_kind"] = str(r.get("block_kind", ""))
	r["legend"] = true


# ---------------------------------------------------------------- falas da prévia (Osmar, James) e do canto (Hermes)
func _fala(id: String) -> Dictionary:
	var l: Dictionary = gs.dialogos.linha(id)
	if l.is_empty():
		return {}
	return {"id": id, "speaker": str(l.speaker), "text": gs.dialogos.texto_balao(l)}


## Falas pendentes da prévia do Bento, sem efeito colateral: {coach_line (id ou ""), coach_fala, james_line, james_fala}.
## Osmar: 1ª prévia da linhagem (marco `world_champ_seen`); James: 1 vez, só com o respeito dele (`james_world_said`).
func falas_da_previa(opp: Dictionary) -> Dictionary:
	var r := {"coach_line": "", "coach_fala": {}, "james_line": "", "james_fala": {}}
	if not e_bento(opp):
		return r
	if not gs.marco("world_champ_seen"):
		var id := str(opp.get("coach_preview_line", "lg_osmar_previa"))
		r["coach_line"] = id
		r["coach_fala"] = _fala(id)
	if gs._complexo.respeitado() and not gs.marco("james_world_said"):
		var idj := str(opp.get("james_preview_line", "lg_james_previa"))
		r["james_line"] = idj
		r["james_fala"] = _fala(idj)
	return r


## A UI chama ao mostrar a prévia do Bento: grava os marcos (falas saem 1 vez) e devolve o mesmo de `falas_da_previa`.
func previa_vista() -> Dictionary:
	var r := falas_da_previa(gs.proximo_adversario())
	if str(r.coach_line) != "":
		gs._escola._gravar_marco("world_champ_seen", {}, false)
	if str(r.james_line) != "":
		gs._escola._gravar_marco("james_world_said", {}, false)
	if str(r.coach_line) != "" or str(r.james_line) != "":
		gs.salvar()
	return r


# ---------------------------------------------------------------- placa DIAS SEM CAIR (§5)
func _sinal() -> Dictionary:
	var s = gs.permanente.get("world_champ_sign", null)
	if s is Dictionary and s.has("campaign") and s.has("day") and s.has("banked"):
		return s
	return {}


func _dado_bento() -> Dictionary:
	var i: int = gs.lutas.indice_cinturao_mundial()
	return gs.lutas.adversarios[i] if i >= 0 else {}


func _cap() -> int:
	return int(_dado_bento().get("sign", {}).get("cap", 99999))


## Dias na placa: -1 = nunca derrubado (a UI mostra `legend_days`); senão os dias de campanha desde a última queda (já com o teto).
func placa_dias() -> int:
	var s := _sinal()
	if s.is_empty():
		return -1
	var camp := gs.numero_carreira()
	var dias := int(s.banked)
	if camp == int(s.campaign):
		dias += maxi(0, gs.dia_campanha() - int(s.day))
	elif camp > int(s.campaign):
		dias += gs.dia_campanha()
	return mini(dias, _cap())


## {days (o número mostrado), legend (nunca derrubado), full_entrance (entrada completa), text (a placa pronta)}.
func placa_info() -> Dictionary:
	var d := placa_dias()
	var legend := d < 0
	var n: int = int(_dado_bento().get("sign", {}).get("legend_days", 14976)) if legend else d
	return {"days": n, "legend": legend, "full_entrance": legend, "text": texto_placa(n)}


func texto_placa(n: int) -> String:
	if n <= 0:
		return gs.texto_ui("legend_sign_zero", "0 DIAS SEM CAIR")
	if n == 1:
		return gs.texto_ui("legend_sign_one", "ESTÁ HÁ 1 DIA SEM CAIR")
	return gs.preencher(gs.texto_ui("legend_sign_text", "ESTÁ HÁ {N} DIAS SEM CAIR"), {"N": _milhar(n)})


## 1204 -> "1.204".
func _milhar(n: int) -> String:
	var s := str(absi(n))
	var r := ""
	while s.length() > 3:
		r = "." + s.substr(s.length() - 3) + r
		s = s.substr(0, s.length() - 3)
	return s + r


## Fim de TODA carreira (aposentar, derrota, passar o posto): soma os dias da campanha que acabou no `banked`.
## Chamada no começo de `_encerrar_carreira`, antes de salvar.
func ao_fim_de_carreira() -> void:
	var s := _sinal()
	if s.is_empty():
		return
	var final := gs.dia_campanha()
	var inicio := int(s.day) if gs.numero_carreira() == int(s.campaign) else 0
	s["banked"] = mini(int(s.banked) + maxi(0, final - inicio), 1000000000)


# ---------------------------------------------------------------- o momento e as chaves da luta (só apresentação)
## Chaves extras de `lutar()` / `luta_atual()` contra o Bento (nada disto muda sorteio, dano nem resultado):
## intro_line (texto da entrada), intro_again, legend_moment {...}, legend_zero (vitória), loss_pose, wins_line, loses_line, hermes_line.
func extras_luta(opp: Dictionary, ganhou: bool) -> Dictionary:
	var r := {}
	if not e_bento(opp):
		return r
	var p := placa_info()
	var again: bool = not bool(p.full_entrance)
	r["intro_again"] = again
	r["intro_line"] = str(opp.get("entry_again", opp.get("entry", ""))) if again else str(opp.get("entry", ""))
	var m: Dictionary = opp.get("moment", {})
	if not m.is_empty():
		var quadros: Array = m.get("montage_frames", []) if not again else []
		var total := float(m.sign_s) + float(m.walk_s) + float(m.stool_s) + float(quadros.size()) * float(m.frame_s)
		r["legend_moment"] = {"id": str(m.id), "full": not again, "frames": quadros, "frame_s": float(m.frame_s), "sign_s": float(m.sign_s),
			"walk_s": float(m.walk_s), "stool_s": float(m.stool_s), "total_s": minf(total, float(m.max_s)), "max_s": float(m.max_s),
			"zero_s": float(m.zero_s), "sign_days": int(p.days), "sign_legend": bool(p.legend), "sign_text": str(p.text)}
		r["loss_pose"] = str(m.loss_pose)
	r["legend_zero"] = ganhou
	r["sign_zero_text"] = texto_placa(0) if ganhou else ""
	r["wins_line"] = str(opp.get("wins_line", ""))
	r["loses_line"] = str(opp.get("loses_line", ""))
	if ganhou:
		r["hermes_line"] = ""
	else:
		r["hermes_line"] = "lg_hermes"
		r["hermes_fala"] = _fala("lg_hermes")
	return r


# ---------------------------------------------------------------- vitória: cinturão, placa e marcos
## Chamada de `_liga.ao_vencer` (depois de somar a escada). {world_invite (venceu o campeão nacional e a liga existe),
## world_belt (ganhou AGORA), first_world_belt, world_belt_again, legend_zero, legend_sign_text}; os gatilhos das falas saem daqui.
func ao_vencer(opp: Dictionary) -> Dictionary:
	var r := {}
	if not existe():
		return r
	if bool(opp.get("national_belt", false)):
		r["world_invite"] = true
	if bool(opp.get("world_belt", false)):
		r["world_belt"] = true
		gs.permanente["world_belts"] = int(gs.permanente.get("world_belts", 0)) + 1
		if int(gs.permanente.get("first_world_belt_campaign", 0)) <= 0:
			gs.permanente["first_world_belt_campaign"] = gs.numero_carreira()
		r["first_world_belt"] = gs._escola._gravar_marco("world_belt_first", {}, false)
		r["world_belt_again"] = not r.first_world_belt
		gs._templo.ao_vencer_bento(r)  # 9c1: TEMPLO NA MONTANHA LIBERADO (só na 1ª da linhagem)
		if r.first_world_belt:
			gs.disparar_gatilho("world_belt_first")
		# a placa zera: a escola o derrubou HOJE (campanha e dia de agora)
		gs.permanente["world_champ_sign"] = {"campaign": gs.numero_carreira(), "day": gs.dia_campanha(), "banked": 0}
		r["legend_zero"] = true
		r["legend_sign_text"] = texto_placa(0)
	return r


## Chamada em `mudar()`: a 1ª chegada ao complexo com a liga mundial aberta grava o marco. true se gravou AGORA.
func ao_mudar_para(local: String) -> bool:
	if not liga_aberta() or local != str(gs.lutas.liga_por_id("world").location):
		return false
	return gs._escola._gravar_marco("world_league_opened", {}, false)


## A fala do Osmar da abertura espera a da chegada ao complexo (a de prioridade 9 não pode ganhar dela na mesma vaga).
func tick_fala() -> void:
	if not fala_pendente or not gs._gatilhos_quadro.is_empty() or not gs._vaga.is_empty() or not gs._balao.is_empty():
		return
	fala_pendente = false
	gs.disparar_gatilho("world_league_opened")


## Ao carregar (depois de `_reiniciar_falas`): save parado no complexo com a liga aberta (e o fim da 9a) abre a liga; a fala nunca se perde.
func ao_carregar() -> void:
	if not liga_aberta():
		return
	if gs.local_id == str(gs.lutas.liga_por_id("world").location):
		if gs._escola._gravar_marco("world_league_opened", {}, false) or not gs.escola.lines_seen.has("cl_liga_mundial"):
			fala_pendente = true
	if cinturao_mundial() and not gs.escola.lines_seen.has("lg_osmar_vitoria"):
		gs._escola._gravar_marco("world_belt_first", {}, false)
		gs.disparar_gatilho("world_belt_first")


# ---------------------------------------------------------------- save (tudo opcional; ausente = padrão)
## permanent.world_belts / first_world_belt_campaign (só entram > 0) e world_champ_sign (campo inválido = removido, com aviso).
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	var n := gs._inteiro_valido(p.get("world_belts", 0), 1.0e9)
	var c := gs._inteiro_valido(p.get("first_world_belt_campaign", 0), 1.0e9)
	if n > 0:
		r["world_belts"] = n
	if c > 0:
		r["first_world_belt_campaign"] = c
	if not p.has("world_champ_sign"):
		return
	var s = p.world_champ_sign
	var camp_atual := maxi(1, gs._inteiro_valido(p.get("career_number", 1), 1.0e9))
	if s is Dictionary:
		var camp := gs._inteiro_valido(s.get("campaign", 0), 1.0e9)
		var dia := gs._inteiro_valido(s.get("day", 0), 1.0e9)
		var banco := gs._inteiro_valido(s.get("banked", 0), 1.0e9)
		if camp >= 1 and dia >= 1 and camp <= camp_atual and typeof(s.get("campaign", null)) in [TYPE_INT, TYPE_FLOAT] \
				and typeof(s.get("day", null)) in [TYPE_INT, TYPE_FLOAT]:
			r["world_champ_sign"] = {"campaign": camp, "day": dia, "banked": banco}
			return
	gs._avisar("Placa DIAS SEM CAIR inválida: removida.")
