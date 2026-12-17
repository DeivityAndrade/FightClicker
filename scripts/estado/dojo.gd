extends RefCounted
## Fase 10f1: Dojo no fim da realidade (local 6, `dojo`): mudança depois do dono do torneio, gerador O COMPASSO e seus 4 reforços,
## a volta da vitória (pote que cresce sozinho, cada vez mais devagar, até um teto), o rasgo do crítico, o sinal do último desafio,
## a chegada (fala do Osmar) e a vista do menu. Trabalha nas variáveis do GameState (`gs`); a API pública tem repasse no GameState.
## Dados: data/dojo.json (lido por DojoData; o local entra em `academia.locais` por `registrar_local`). Design: docs/fases/fase10f1-design.md.
## Padrão do templo (9c1): gerador entra nas listas de `gs.centro` (location "dojo"), os reforços em `gs.dados.reforcos`.
## Nada daqui aparece antes de vencer o dono do torneio (o MUDAR depende do requisito `secret_owner`).

var gs: EstadoJogo  # o GameState (autoload)
var _pausada := false  # a UI segura o relógio entre os balões 2 e 3 da 1ª chegada (ela os abre fora do `_balao`)
var _rasgo_n := 0  # rodízio dos 6 pontos do rasgo (só tela: não vai para o save)


func _init(g: EstadoJogo) -> void:
	gs = g


# ---------------------------------------------------------------- dados e local
## Chamada em `inicializar` depois do templo: põe o dojo como 6º local (depois do templo). Sem templo, sem dojo.
func registrar_local() -> void:
	var d: DojoData = gs.dojo
	if not d.ativo:
		return
	if not gs.templo.ativo:
		d.ativo = false
		return
	var id := str(d.local_dados.get("id", ""))
	if gs.academia.local(id).is_empty():
		var item: Dictionary = d.local_dados.duplicate(true)
		for k in ["name", "short_name", "ambience", "move_description"]:
			if item.has(k):
				item[k] = gs.texto_ui(str(item[k]), str(item[k]))
		var loc: Dictionary = gs.academia._montar_local(item, id)
		loc["short_name"] = str(item.get("short_name", loc.name))
		gs.academia.locais.append(loc)
	d.local = id  # o `location` do arquivo e o do local têm de ser o mesmo


## Chamada em `inicializar` depois de validar: junta O COMPASSO e os reforços às listas do centro e dos dados (textos já resolvidos).
func absorver() -> void:
	var d: DojoData = gs.dojo
	if not d.ativo:
		return
	for g in d.geradores:
		g["name"] = gs.texto_ui(str(g.name), str(g.name))
		g["description"] = gs.texto_ui(str(g.description), str(g.description))
		var curto := str(d.nomes_curtos.get(str(g.id), ""))
		g["short_name"] = gs.texto_ui(curto, str(g.name)) if curto != "" else str(g.name)
		g["first_screen_until"] = 1
		gs.centro.geradores.append(g)
	for r in d.reforcos:
		for k in ["name", "description", "effect_text"]:
			r[k] = gs.texto_ui(str(r[k]), str(r[k]))
		gs.dados.reforcos.append(r)


## 10f2: a região DOJO e os 4 nós trazem CHAVES do ui_texts.json (o temple.json traz o texto direto); troca pelo texto, em cima da árvore já lida.
## Chamada em `inicializar` depois de `lutas` carregado (vale mesmo com o dojo desligado).
func resolver_textos_da_arvore() -> void:
	for r in gs.lutas.regioes:
		if str(r.id) == "dojo":
			r["name"] = gs.texto_ui(str(r.name), str(r.name))
	for n in gs.lutas.arvore:
		if str(n.region) == "dojo":
			n["name"] = gs.texto_ui(str(n.name), str(n.name))
			n["description"] = gs.texto_ui(str(n.description), str(n.description))
			n["effect_text"] = gs.texto_ui(str(n.effect_text), str(n.effect_text))


func existe() -> bool:
	return gs.dojo.ativo


func no_dojo() -> bool:
	return gs.dojo.ativo and gs.local_id == gs.dojo.local


## Chamada por mudar() com o local já trocado: grava o marco `dojo_arrival`, os campos do permanent (só na 1ª vez) e o pote da chegada
## congelado (`career.dojo = {base, s}`). Sem salvar: quem chama salva no mesmo save da mudança. true se chegou ao dojo agora.
func ao_mudar_para(local: String) -> bool:
	if not gs.dojo.ativo or local != gs.dojo.local:
		return false
	if not bool(gs.permanente.get("dojo_reached", false)):
		gs.permanente["dojo_reached"] = true
		gs.permanente["dojo_campaign"] = gs.numero_carreira()
	gs._escola._gravar_marco(str(gs.dojo.chegada.get("milestone", "dojo_arrival")), {}, false)
	gs.dojo_estado = {}
	gs.dojo_estado = {"base": gs.legado_em_jogo(), "s": 0.0}
	_rasgo_n = 0
	_pausada = false
	return true


## Dados da chegada para a tela: {first_lines (3 balões, ids em ordem), first_line, again_group, max_seconds, trigger, view_hold_s, first
## (true = ainda não viu a fala da 1ª chegada: segura a vista ~1,5 s)}; {} sem o dojo.
func chegada_info() -> Dictionary:
	if not gs.dojo.ativo:
		return {}
	var c: Dictionary = gs.dojo.chegada
	var ids: Array = []
	for id in c.get("first_lines", []):
		if not gs.dialogos.linha(str(id)).is_empty():
			ids.append(str(id))
	var primeira := str(c.get("first", "cl_primeiro_dojo"))
	return {"first_lines": ids, "first_line": primeira, "again_group": str(c.get("again_group", "dojo_volta")),
		"max_seconds": float(c.get("max_seconds", 15.0)), "trigger": str(c.get("trigger", "dojo_arrival")),
		"view_hold_s": float(c.get("view_hold_s", 1.5)), "first": not gs.escola.get("lines_seen", {}).has(primeira)}


## Sprite da vista do menu (só com `permanent.dojo_reached`); "" antes da 1ª chegada ou sem o dojo.
func vista_do_menu() -> String:
	if not gs.dojo.ativo or gs.dojo.vista_menu.is_empty():
		return ""
	return str(gs.dojo.vista_menu.sprite) if bool(gs.permanente.get(str(gs.dojo.vista_menu.requires), false)) else ""


# ---------------------------------------------------------------- relógio e volta da vitória
func _v() -> Dictionary:
	return gs.dojo.volta


## Pote que a volta soma com `base` e `s` segundos de sala: 0 em s <= 0; floor(B x cap x (1 - 0,5^(s/meia-vida))) até o fim; o teto exato depois.
func calcular(base: int, s: float) -> int:
	var v := _v()
	if v.is_empty() or base <= 0 or s <= 0.0:
		return 0
	var teto := float(base) * float(v.cap_share)
	if s >= float(v.end_s):
		return int(floor(teto + 1.0e-9))
	return int(floor(teto * (1.0 - pow(0.5, s / float(v.half_life_s))) + 1.0e-9))


## Ritmo do pote por minuto (só para o HUD): B x cap x ln2 / meia-vida x 0,5^(s/meia-vida) x 60; 0 a partir do fim.
func ritmo(base: int, s: float) -> float:
	var v := _v()
	if v.is_empty() or base <= 0 or s >= float(v.end_s):
		return 0.0
	return float(base) * float(v.cap_share) * log(2.0) / float(v.half_life_s) * pow(0.5, maxf(s, 0.0) / float(v.half_life_s)) * 60.0


## A volta que já entrou no pote agora (0 fora do dojo).
func volta() -> int:
	if not no_dojo() or gs.dojo_estado.is_empty():
		return 0
	return calcular(int(gs.dojo_estado.base), float(gs.dojo_estado.s))


func segundos() -> float:
	return float(gs.dojo_estado.get("s", 0.0)) if no_dojo() else 0.0


## A UI segura o relógio da volta enquanto um balão dela está aberto (balões 2 e 3 da 1ª chegada). Zera ao carregar, mudar e nova campanha.
func pausar_volta(p: bool) -> void:
	_pausada = p


## Chamada pelo `tick` com o tempo de sala do quadro (`dt` já é 0 sem sala ativa). Fala/gesto/abertura na sala também param o relógio.
func tick(dt: float) -> void:
	if dt <= 0.0 or not no_dojo() or gs.dojo_estado.is_empty() or _pausada or gs._treino._escondido():
		return
	dt = minf(dt, 1.0)  # um quadro gigante não leva a volta ao teto
	gs.dojo_estado["s"] = minf(float(_v().end_s), float(gs.dojo_estado.s) + dt)


## Legado que a volta soma AGORA ao APOSENTAR (com cinturão e Caderno do velho): total com a volta - total sem ela.
func legado_da_volta() -> int:
	var v := volta()
	if v <= 0:
		return 0
	return int(gs.previa_aposentar().total) - gs._carreira.total_do_pote(gs.legado_em_jogo() - v)


## Legado por minuto que o ritmo atual rende ao APOSENTAR (float: aproxima o multiplicador da saída).
func ritmo_de_legado() -> float:
	if not no_dojo() or gs.dojo_estado.is_empty():
		return 0.0
	var c: Dictionary = gs.lutas.carreira
	var f := float(c.retire_share) + (float(c.retire_belt_bonus_share) if gs.cinturao else 0.0)
	return ritmo(int(gs.dojo_estado.base), float(gs.dojo_estado.s)) * f * (1.0 + gs._arvore._b("legacy_bonus"))


## Bloco VOLTA DA VITÓRIA para a tela: {show, seconds, pot_bonus, legacy_now, rate_per_min, share (0..1 do teto), hint, done, title, text, help,
## end_s, hint_s}. `legacy_now` e `rate_per_min` já com o APOSENTAR. `show` só no dojo.
func volta_info() -> Dictionary:
	if not no_dojo() or gs.dojo_estado.is_empty():
		return {"show": false}
	var v := _v()
	var s := float(gs.dojo_estado.s)
	var base := int(gs.dojo_estado.base)
	var pote := volta()
	var teto := int(floor(float(base) * float(v.cap_share) + 1.0e-9))
	var feito := s >= float(v.end_s)
	var dica := s >= float(v.hint_s)
	var agora := legado_da_volta()
	var por_min := int(round(ritmo_de_legado())) if not feito else 0
	var texto := ""
	if feito:
		texto = gs.texto_ui(str(v.done), "VOLTA COMPLETA")
	elif dica:
		texto = gs.preencher(gs.texto_ui(str(v.hint), "PASSAR O POSTO LEVA {n} DE LEGADO"), {"n": int(gs.previa_aposentar().total)})
	else:
		texto = gs.preencher(gs.texto_ui(str(v.line), "+{n} DE LEGADO / +{r} POR MIN"), {"n": agora, "r": por_min})
	return {"show": true, "seconds": s, "pot_bonus": pote, "legacy_now": agora, "rate_per_min": por_min,
		"share": (float(pote) / float(teto)) if teto > 0 else 0.0, "hint": dica, "done": feito,
		"title": gs.texto_ui(str(v.title), "VOLTA DA VITÓRIA"), "text": texto, "help": gs.texto_ui(str(v.help), ""),
		"end_s": float(v.end_s), "hint_s": float(v.hint_s)}


## 10f2/11a/11b: o que o botão grande da faixa de baixo faz: {mode "fight" | "final" | "retire", highlight, done, secondary?}. Fora do dojo é o LUTAR!
## de sempre. No dojo com a última luta disponível (`final_disponivel`) o grande é ÚLTIMA LUTA (modo `final`, destaque parado) e `secondary` é o
## PASSAR O POSTO pequeno ({mode "retire", highlight, done}). Sem a final: PASSAR O POSTO grande (destaque a partir de `hint_s`; `done` = volta
## completa). Habilitar (janela aberta etc.) é da tela.
func acao_principal() -> Dictionary:
	if not no_dojo():
		return {"mode": "fight", "highlight": false, "done": false}
	var s := float(gs.dojo_estado.s) if not gs.dojo_estado.is_empty() else 0.0
	# 11b: na campanha da 1ª vitória sobre o John o destaque é sempre (a volta dos créditos), mesmo antes dos 10 min
	var venceu_agora: bool = int(gs.final_info().first_win_campaign) == gs.numero_carreira()
	var retire := {"mode": "retire", "highlight": (s >= float(_v().hint_s) or venceu_agora) and not gs.dojo_estado.is_empty(),
		"done": s >= float(_v().end_s) and not gs.dojo_estado.is_empty()}
	if gs._ultima.final_disponivel():
		return {"mode": "final", "highlight": true, "done": false, "secondary": retire}
	return retire


## Dica do APOSENTAR no dojo (`dica_aposentar`): com `s >= hint_s` mostra o destaque. {} fora do dojo.
func dica_aposentar() -> Dictionary:
	if not no_dojo() or gs.dojo_estado.is_empty():
		return {}
	var legado := int(gs.previa_aposentar().total)
	var mostrar: bool = gs.fim.is_empty() and gs.luta.is_empty() and float(gs.dojo_estado.s) >= float(_v().hint_s) and legado > 0
	return {"show": mostrar, "legacy": legado, "days": -1,
		"text": gs.preencher(gs.texto_ui(str(_v().hint), "PASSAR O POSTO LEVA {n} DE LEGADO"), {"n": legado})}


## Linha da tela de fim (aposentar no dojo): "VOLTA DA VITÓRIA: +{n}" ou "" (sem volta). `n` vem do resumo do fim.
func linha_do_fim(f: Dictionary) -> String:
	var n := int(f.get("summary", {}).get("dojo_lap", 0))
	if n <= 0 or not gs.dojo.ativo:
		return ""
	return gs.preencher(gs.texto_ui(str(_v().end_line), "VOLTA DA VITÓRIA: +{n}"), {"n": n})


## Em `_encerrar_carreira` (antes de montar o fim): quanto Legado a volta somou, para o resumo (0 = não grava a chave).
func resumo_do_fim() -> int:
	return legado_da_volta()


# ---------------------------------------------------------------- rasgo do crítico (só tela)
## Config do rasgo e o PRÓXIMO ponto do rodízio: {frames, tear_s, spots, sprite, spot, index}; {} fora do dojo. Não avança o rodízio.
func rasgo() -> Dictionary:
	if not no_dojo() or gs.dojo.rasgo.is_empty():
		return {}
	var r: Dictionary = gs.dojo.rasgo
	var spots: Array = r.spots
	var i := _rasgo_n % spots.size()
	return {"frames": int(r.frames), "tear_s": float(r.tear_s), "spots": spots.duplicate(), "sprite": str(r.sprite),
		"spot": str(spots[i]), "index": i}


## Chamada por `_socar` depois do clique manual: crítico (ou rodado, que é crítico) no dojo emite `dojo_rasgo(info)` com o ponto da vez
## e avança o rodízio. Auto-soco, equipe e cliques normais nunca.
func ao_critico_do_clique(info: Dictionary) -> void:
	if bool(info.get("auto", false)) or not bool(info.get("critico_real", false)):  # o RODADO forçado não conta: só crítico sorteado
		return
	var r := rasgo()
	if r.is_empty():
		return
	_rasgo_n += 1
	gs.dojo_rasgo.emit(r)


# ---------------------------------------------------------------- sinal do último desafio (só cenário; nunca grava nada)
## {id, spot, sprite, hover} no dojo; {} fora dele.
func sinal() -> Dictionary:
	if not no_dojo() or gs.dojo.sinal.is_empty():
		return {}
	var s: Dictionary = gs.dojo.sinal
	return {"id": str(s.id), "spot": str(s.spot), "sprite": str(s.sprite), "hover": gs.texto_ui(str(s.hover), "")}


# ---------------------------------------------------------------- save
## Save com career.location "dojo" sem o dono vencido nesta campanha: volta para o templo, com aviso (COMPASSO e reforços zerados,
## `career.dojo` removido). Fora do dojo, reforço do COMPASSO é removido, com aviso.
func corrigir_local_sem_dono() -> void:
	if not gs.dojo.ativo:
		return
	if gs.local_id == gs.dojo.local and not gs._secreto.dono_vencido_na_campanha():
		var i := 0
		for k in gs.academia.locais.size():
			if gs.academia.locais[k].id == gs.local_id:
				i = k
		gs.local_id = str(gs.academia.locais[maxi(0, i - 1)].id)
		gs._avisar("Save no dojo sem o dono do torneio vencido nesta campanha: voltou para '%s'." % gs.local_id)
		for g in gs.dojo.geradores:
			gs.geradores.erase(g.id)
		gs.dojo_estado = {}
		gs._academia._atualizar_passiva()
	if gs._reforcos.local_alcanca(gs.dojo.local):
		return
	for r in gs.dojo.reforcos:
		if r.id in gs.reforcos_comprados:
			gs.reforcos_comprados.erase(r.id)
			gs._avisar("Reforço do COMPASSO fora do dojo: removido.")


## `career.dojo` {base int >= 0, s 0..end_s}: só vale no dojo. `base` maior que o pote atual sem a volta = o pote atual; `s` fora da faixa = preso.
## Chamada ao carregar, depois de fama, cinturão, escolinha e do local já validados.
func validar_carreira(c: Dictionary) -> void:
	gs.dojo_estado = {}
	_pausada = false
	if not no_dojo():
		if c.has("dojo"):
			gs._avisar("Estado do dojo fora do dojo: descartado.")
		return
	var pote := gs.legado_em_jogo()  # dojo_estado vazio: sem a volta
	var b = c.get("dojo", null)
	if not (b is Dictionary):
		gs._avisar("Save no dojo sem o estado da volta: recomeçou do pote atual.")
		gs.dojo_estado = {"base": pote, "s": 0.0}
		return
	var base := gs._inteiro_valido(b.get("base", 0), 1.0e15)
	if base > pote:
		gs._avisar("Pote da volta maior que o pote atual (%d): ajustado para %d." % [base, pote])
		base = pote
	var bruto = b.get("s", 0.0)
	var s := 0.0
	if typeof(bruto) == TYPE_INT or typeof(bruto) == TYPE_FLOAT:
		s = float(bruto) if is_finite(float(bruto)) else 0.0
	var fim_s := float(_v().end_s)
	if s < 0.0 or s > fim_s:
		gs._avisar("Tempo de dojo fora da faixa (%s): ajustado." % str(s))
		s = clampf(s, 0.0, fim_s)
	gs.dojo_estado = {"base": base, "s": s}


## permanent.dojo_reached e dojo_campaign (só gravados quando verdadeiro). Sem a ficha do dono com won >= 1 = removido, com aviso.
func validar_permanente(p: Dictionary, r: Dictionary) -> void:
	if not (typeof(p.get("dojo_reached", false)) == TYPE_BOOL and p.get("dojo_reached", false)):
		return
	var ok := false
	var s = r.get("secret", {})
	if s is Dictionary:
		for a in gs.lutas.adversarios:
			if gs._secreto.e_dono(a) and s.get(str(a.id), {}) is Dictionary and int(s.get(str(a.id), {}).get("won", 0)) >= 1:
				ok = true
	if not ok:
		gs._avisar("Dojo alcançado sem o dono do torneio vencido na linhagem: descartado.")
		return
	r["dojo_reached"] = true
	r["dojo_campaign"] = maxi(1, gs._inteiro_valido(p.get("dojo_campaign", 0), 1.0e9))


## Nova campanha: tudo isto é da campanha.
func zerar() -> void:
	gs._ultima.zerar()
	gs.dojo_estado = {}
	_pausada = false
	_rasgo_n = 0
