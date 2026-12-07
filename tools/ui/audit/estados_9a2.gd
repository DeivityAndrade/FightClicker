extends RefCounted
## Estados do ui_audit.gd: Fase 9a2 (2ª arte como plano B, região LINHAGEM, mentor que ensina). Janela da arte com a fileira "2ª ARTE (PLANO B)"
## (sem o nó, sem mentor, 1 e 2 opções, marcada, NENHUMA), a fala do mentor (2 balões, pular), a prévia com a linha PLANO B (e a troca de tática),
## "ELE TRAVA OS DOIS JEITOS", o AJUDA do Açougueiro, o letreiro PLANO B! da luta, a vitória no plano B, o mural com ENSINA e o mapa com a região
## LINHAGEM (fechada, aberta, completa e o cartão com os textos LONGOS do Roteirista). Roda com o auditor `au` (núcleo em tools/ui/ui_audit.gd).
## Receitas: docs/fases/fase9a2-api.md.

const TODAS := ["boxing", "bjj", "muay_thai"]
const NOMES := [
	"f9a2_arte_sem_no", "f9a2_arte_sem_mentor", "f9a2_arte_uma_opcao", "f9a2_arte_duas_opcoes", "f9a2_arte_marcada", "f9a2_arte_nenhuma",
	"f9a2_fala_1", "f9a2_fala_2", "f9a2_fala_pular",
	"f9a2_previa_plano_b", "f9a2_previa_outra_tatica", "f9a2_previa_trava_dois",
	"f9a2_previa_acougueiro_aberto", "f9a2_previa_acougueiro_travado",
	"f9a2_luta_letreiro", "f9a2_vitoria_plano_b",
	"f9a2_mural_ensina", "f9a2_mural_sem_no",
	"f9a2_mapa_fechado", "f9a2_mapa_aberto", "f9a2_mapa_completo", "f9a2_mapa_cartao_longo", "f9a2_mapa_cartao_longo_raizes",
]
# Os textos longos do Roteirista (docs/fases/fase9a2-textos.md §1) que o Programador encurtou (limite 16/44 letras).
const LONGOS := {
	"lin_mentor": ["O mentor ensina", "Quem apanhou com a arte ensina de graça. Quase."],
	"lin_cruzado": ["Treino cruzado", "Misturar as artes e levar um chute em cada."],
	"lin_escola": ["Escola de duas artes", "Dois quadros na parede, uma conta para pagar."],
	"lin_raizes": ["Raízes", "Todo golpe tem um avô. Você finalmente conheceu os dois."],
}

var au


func _init(auditor) -> void:
	au = auditor


func _alguma() -> bool:
	for n in NOMES:
		if au._quer(n):
			return true
	return false


func _quer_prefixo(p: String) -> bool:
	for n in NOMES:
		if n.begins_with(p) and au._quer(n):
			return true
	return false


func _fluxo() -> Node:
	return au._cena.get_node("Fluxo")


func _rodar_fase9a2() -> void:
	if not _alguma():
		return
	await _escolha()
	await _fala()
	await _previas()
	await _luta_e_vitoria()
	await _mural()
	await _mapa()


# ---------------------------------------------------------------------------------------------
# Montagem
# ---------------------------------------------------------------------------------------------

func _entrada(campanha: int, nome: String, arte: String, vitorias: int) -> Dictionary:
	return {"campaign": campanha, "kind": "disciple", "name": nome, "look": au._look_6b2({"top_color": ["red", "blue", "green"][campanha % 3]}),
		"end": "retire", "wins": vitorias, "belt": false, "art": arte, "opponent": "", "legacy_gained": 10, "honor": 6}


## Roster do estado: o John (sem arte) e os mentores pedidos {arte: nome}.
func _roster(mentores: Dictionary) -> void:
	var lista: Array = [{"campaign": 1, "kind": "first", "name": "JOHN BULLET", "look": null, "end": "retire", "wins": 3, "belt": true, "art": "",
		"opponent": "", "legacy_gained": 100, "honor": 15}]
	var i := 2
	for a in mentores:
		lista.append(_entrada(i, str(mentores[a]), str(a), 5 - (i % 3)))
		i += 1
	au.gs.escola["roster"] = lista
	au.gs.escola["mentors"] = ["first"]


func _nos(ids: Array) -> void:
	au.gs.permanente["skill_nodes"] = ids.duplicate()
	au.gs.nos_ativos_ids = ids.duplicate()
	au.gs._arvore._recalcular_bonus()


## Tela de escolha da arte (3 artes liberadas) com o nó da linhagem (ou não), os mentores e a última 2ª arte marcada.
func _preparar_escolha(com_no: bool, mentores: Dictionary, ultima: String = "") -> void:
	au._f7b2._preparar_escolha({}, [], {})
	au.gs.permanente["last_second_art"] = ultima
	_roster(mentores)
	_nos(["lin_mentor"] if com_no else [])


func _abrir_escolha(nome: String) -> Node:
	await au._abrir()
	await au._esperar(0.5)
	au._estado = nome
	var fj: Node = _fluxo().janela
	au._exigir(fj != null and fj.has_method("_escolher"), nome, "a janela da escolha de arte abre")
	if fj == null or not fj.has_method("_escolher"):
		return null
	for c in fj._cartoes:
		au._exigir(Rect2(0, 0, 640, 360).encloses(c.rect), nome, "o cartão %s cabe na tela: %s" % [c.id, au._fmt(c.rect)])
		for o in fj._opcoes.get(c.id, []):
			var caixa := Rect2((o.borda as Control).position, (o.borda as Control).size)
			au._exigir(Rect2(Vector2.ZERO, c.rect.size).encloses(caixa), nome, "a caixa da passiva %d de %s cabe no cartão" % [int(o.n), c.id])
		for o in fj._seg_opcoes.get(c.id, []):
			var caixa2 := Rect2((o.borda as Control).position, (o.borda as Control).size)
			au._exigir(Rect2(Vector2.ZERO, c.rect.size).encloses(caixa2), nome, "a caixa da 2ª arte '%s' de %s cabe no cartão" % [str(o.id), c.id])
	return fj


# ---------------------------------------------------------------------------------------------
# Janela da arte: a fileira "2ª ARTE (PLANO B)"
# ---------------------------------------------------------------------------------------------

func _escolha() -> void:
	if au._quer("f9a2_arte_sem_no"):
		_preparar_escolha(false, {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
		var f0: Node = await _abrir_escolha("f9a2_arte_sem_no")
		if f0 != null:
			au._exigir(not f0._com_segunda and f0._seg_opcoes.is_empty(), au._estado, "sem o nó lin_mentor a fileira da 2ª arte não existe")
		await au._ver("f9a2_arte_sem_no")
	if au._quer("f9a2_arte_sem_mentor"):
		_preparar_escolha(true, {})
		var f1: Node = await _abrir_escolha("f9a2_arte_sem_mentor")
		if f1 != null:
			au._exigir(f1._com_segunda, au._estado, "com o nó a fileira existe")
			au._exigir(f1._seg_opcoes.get("boxing", []).is_empty(), au._estado, "sem mentor de outra arte, sem opções: só o aviso")
		await au._ver("f9a2_arte_sem_mentor")
	if au._quer("f9a2_arte_uma_opcao"):
		_preparar_escolha(true, {"boxing": "ANA", "bjj": "BETO"})
		var f2: Node = await _abrir_escolha("f9a2_arte_uma_opcao")
		if f2 != null:
			# NENHUMA + 1 opção nos cartões do Boxe e do Jiu-jitsu; o Muay Thai tem NENHUMA + 2.
			au._exigir(f2._seg_opcoes["boxing"].size() == 2 and f2._seg_opcoes["bjj"].size() == 2 and f2._seg_opcoes["muay_thai"].size() == 3, au._estado,
				"NENHUMA + 1 opção no Boxe e no Jiu-jitsu, NENHUMA + 2 no Muay Thai (%d/%d/%d)" % [f2._seg_opcoes["boxing"].size(), f2._seg_opcoes["bjj"].size(), f2._seg_opcoes["muay_thai"].size()])
		await au._ver("f9a2_arte_uma_opcao")
	if au._quer("f9a2_arte_duas_opcoes"):
		_preparar_escolha(true, {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
		var f3: Node = await _abrir_escolha("f9a2_arte_duas_opcoes")
		if f3 != null:
			for c in f3._cartoes:
				au._exigir(f3._seg_opcoes[c.id].size() == 3, au._estado, "o cartão %s tem NENHUMA + 2 opções" % c.id)
				au._exigir(str(f3._seg.get(c.id, "x")) == "", au._estado, "sem última escolha o cartão %s vem com NENHUMA marcada" % c.id)
		await au._ver("f9a2_arte_duas_opcoes")
	if au._quer("f9a2_arte_marcada") or au._quer("f9a2_arte_nenhuma"):
		_preparar_escolha(true, {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"}, "bjj")
		var f4: Node = await _abrir_escolha("f9a2_arte_marcada")
		if f4 != null:
			au._exigir(str(f4._seg["boxing"]) == "bjj" and str(f4._seg["muay_thai"]) == "bjj", au._estado, "a última 2ª arte (Jiu-jitsu) já vem marcada no Boxe e no Muay Thai (%s/%s)" % [str(f4._seg["boxing"]), str(f4._seg["muay_thai"])])
			au._exigir(str(f4._seg["bjj"]) == "", au._estado, "no cartão do próprio Jiu-jitsu a marca não vale (NENHUMA)")
			if au._quer("f9a2_arte_marcada"):
				(f4._seg_opcoes["muay_thai"][1].botao as Button).pressed.emit()  # troca para o Boxe como 2ª arte do Muay Thai
				await au._esperar(0.2)
				au._exigir(str(f4._seg["muay_thai"]) == "boxing", au._estado, "clicar na opção a marca (%s)" % str(f4._seg["muay_thai"]))
				var marcada: ColorRect = f4._seg_opcoes["muay_thai"][1].borda
				var outra: ColorRect = f4._seg_opcoes["muay_thai"][2].borda
				au._exigir(marcada.color != outra.color, au._estado, "a marcada tem a borda diferente da outra")
				await au._ver("f9a2_arte_marcada")
			if au._quer("f9a2_arte_nenhuma"):
				au._estado = "f9a2_arte_nenhuma"
				(f4._seg_opcoes["boxing"][0].botao as Button).pressed.emit()
				await au._esperar(0.2)
				au._exigir(str(f4._seg["boxing"]) == "", au._estado, "clicar em NENHUMA tira a 2ª arte")
				await au._ver("f9a2_arte_nenhuma")


# ---------------------------------------------------------------------------------------------
# Fala do mentor
# ---------------------------------------------------------------------------------------------

## Escolhe o Boxe com o Jiu-jitsu como 2ª arte e espera a fala abrir. Devolve a janela da fala (ou null).
func _abrir_fala(nome: String) -> Node:
	_preparar_escolha(true, {"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"}, "bjj")
	var f: Node = await _abrir_escolha(nome)
	if f == null:
		return null
	f._escolher("boxing")
	await au._esperar(1.2)
	au._estado = nome
	var j: Node = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaFalaMentor"), nome, "depois do ESCOLHER a fala do mentor abre")
	if j == null or not au._eh(j, "JanelaFalaMentor"):
		return null
	au._exigir(Rect2(0, 0, 640, 360).encloses(j.painel.get_global_rect()), nome, "a janela da fala cabe na tela")
	au._exigir(j.total_baloes() == 2, nome, "a fala tem 2 balões (%d)" % j.total_baloes())
	return j


func _completar(j: Node) -> void:
	j.avancar()  # completa a escrita do balão
	await au._esperar(0.2)


func _fala() -> void:
	if not _quer_prefixo("f9a2_fala_"):
		return
	if au._quer("f9a2_fala_1") or au._quer("f9a2_fala_2"):
		var j: Node = await _abrir_fala("f9a2_fala_1")
		if j != null:
			await au._esperar(0.3)
			await _completar(j)
			if au._quer("f9a2_fala_1"):
				au._estado = "f9a2_fala_1"
				await au._ver("f9a2_fala_1")
			j.avancar()  # 2º balão
			await au._esperar(0.3)
			await _completar(j)
			if au._quer("f9a2_fala_2"):
				au._estado = "f9a2_fala_2"
				await au._ver("f9a2_fala_2")
			j.avancar()  # acabou: encerra e grava o marco
			await au._esperar(0.4)
			au._exigir(au.gs.fala_mentor_pendente() == "", "f9a2_fala_2", "ao acabar a fala vira marco (não repete)")
			au._exigir(not au._eh(_fluxo().janela, "JanelaFalaMentor"), "f9a2_fala_2", "a janela da fala fecha ao acabar")
	if au._quer("f9a2_fala_pular"):
		var j2: Node = await _abrir_fala("f9a2_fala_pular")
		if j2 != null:
			await au._esperar(0.4)
			await au._ver("f9a2_fala_pular")
			var b: Button = j2.painel.get_node_or_null("Pular")
			au._exigir(b != null, "f9a2_fala_pular", "a fala tem o botão PULAR")
			if b != null:
				b.pressed.emit()
				await au._esperar(0.4)
				au._exigir(au.gs.fala_mentor_pendente() == "", "f9a2_fala_pular", "pular também grava o marco")
				au._exigir(not au._eh(_fluxo().janela, "JanelaFalaMentor"), "f9a2_fala_pular", "pular fecha a janela")


# ---------------------------------------------------------------------------------------------
# Prévia
# ---------------------------------------------------------------------------------------------

func _aparelhos(arte: String) -> Array:
	return ["treadmill", "jump_rope", "kick_bag"] if arte == "muay_thai" else ["treadmill", "jump_rope"]


## Carreira na academia com a arte, a 2ª arte e o nó da linhagem (antes de _abrir()).
func _montar(arte: String, segunda: String, idx: int = 4) -> void:
	au._novo_jogo()
	au._academia(arte, _aparelhos(arte), 800.0, "kick_bag" if arte == "muay_thai" else "punching_bag", idx)
	au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
	au.gs.permanente["national_belts"] = 1
	_roster({"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
	_nos(["lin_mentor"])
	au.gs.passiva_carreira = 1
	au.gs.segunda_arte = segunda
	au.gs._academia._atualizar_passiva()


## Procura (arte principal, 2ª arte): um adversário que trava o jeito principal e os atributos em que o plano B entra. Devolve {opp, esc, tatica} ou {}.
func _achar_plano_b(arte: String, segunda: String) -> Dictionary:
	_montar(arte, segunda)
	var tipo := str(au.gs.academia.arte(arte).passive.type)
	for a in au.gs.lutas.adversarios:
		var pv = a.get("passive", {})
		if not (pv is Dictionary and pv.get("locks", {}) is Dictionary and pv.get("locks", {}).has(tipo) and not pv.has("study") and str(a.get("league", "")) != ""):
			continue
		au.gs.local_id = str(a.get("location", "gym"))
		au.gs.indice_escada = au.gs.lutas.indice_adversario(str(a.id))
		au.gs.luta = {}
		au.gs.fight_day = 1
		au.gs.segundos_campanha = 1.0e9
		var bs := [float(a.strength), float(a.agility), float(a.endurance)]
		for esc in [0.55, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 1.0, 1.1, 1.2]:
			au.gs.atributos = {"strength": bs[0] * esc, "agility": bs[1] * esc, "endurance": bs[2] * esc}
			var adv: Array = au.gs._luta._array_adversario(a)
			for t in au.gs.lutas.taticas:
				if au.gs.motor_para(adv, str(t.id)) == au.gs.motor_b:
					return {"opp": a, "esc": esc, "tatica": str(t.id), "idx": au.gs.indice_escada, "local": au.gs.local_id}
	return {}


func _preparar_previa(achada: Dictionary, arte: String, segunda: String) -> void:
	_montar(arte, segunda, int(achada.idx))
	var a: Dictionary = achada.opp
	au.gs.local_id = str(achada.local)
	au.gs.indice_escada = int(achada.idx)
	au.gs.luta = {}
	au.gs.fight_day = 1
	au.gs.segundos_campanha = 1.0e9
	var esc := float(achada.esc)
	au.gs.atributos = {"strength": float(a.strength) * esc, "agility": float(a.agility) * esc, "endurance": float(a.endurance) * esc}
	au.gs.definir_tatica(str(achada.tatica))


func _abrir_previa(nome: String) -> Node:
	await au._abrir()
	_fluxo().abrir_previa()
	await au._esperar(0.5)
	au._estado = nome
	var j: Node = _fluxo().janela
	au._exigir(j != null and au._eh(j, "JanelaPrevia"), nome, "a prévia abre")
	return j if j != null and au._eh(j, "JanelaPrevia") else null


func _conferir_cartao_adv(nome: String, j: Node) -> void:
	var card = j._cartao_adv
	au._exigir(card != null, nome, "a prévia tem o cartão da passiva dele")
	if card == null:
		return
	var r: Rect2 = card.get_global_rect()
	au._exigir(Rect2(0, 0, 640, 360).encloses(r), nome, "o cartão dele cabe na tela: %s" % au._fmt(r))
	au._exigir(r.end.x <= 152.0 + 0.5, nome, "o cartão dele não toca a janela (termina em x %.1f)" % r.end.x)
	if card.plano_rotulo != null:
		var l: Label = card.plano_rotulo
		au._exigir(l.get_global_rect().end.y <= r.end.y + 0.5, nome, "a linha do plano B cabe dentro do cartão dele")


func _previas() -> void:
	if not _quer_prefixo("f9a2_previa_"):
		return
	if au._quer("f9a2_previa_plano_b") or au._quer("f9a2_previa_outra_tatica"):
		var achada := _achar_plano_b("muay_thai", "boxing")
		if achada.is_empty():
			achada = _achar_plano_b("boxing", "muay_thai")
		var arte := str(au.gs.arte_id)
		var seg := str(au.gs.segunda_arte)
		if achada.is_empty():
			au._problema("AUDIT", "estado f9a2_previa_plano_b", "não achei adversário/atributos em que o plano B entra")
		else:
			_preparar_previa(achada, arte, seg)
			var j := await _abrir_previa("f9a2_previa_plano_b")
			if j != null:
				var d: Dictionary = j._dados
				au._exigir(bool(d.get("plan_b", false)) and str(d.get("plan_b_line", "")).begins_with("PLANO B"), au._estado, "a prévia diz PLANO B (%s)" % str(d.get("plan_b_line", "")))
				_conferir_cartao_adv(au._estado, j)
				au._exigir(j._cartao_adv.plano_rotulo != null and j._cartao_adv.plano_rotulo.visible and j._cartao_adv.plano_rotulo.text.begins_with("PLANO B"), au._estado,
					"o cartão dele mostra a linha PLANO B")
				au._exigir(j._cartao != null and j._cartao.find_child("SeloPlanoB", true, false) != null, au._estado, "o cartão da passiva leva o selo PLANO B")
				await au._ver("f9a2_previa_plano_b")
				if au._quer("f9a2_previa_outra_tatica"):
					# Uma tática em que o plano B NÃO entra: a linha some e o selo também.
					var outra := ""
					for t in au.gs.lutas.taticas:
						if not bool(d.plan_b_tactics.get(str(t.id), false)):
							outra = str(t.id)
					au._estado = "f9a2_previa_outra_tatica"
					if outra == "":
						au._problema("AUDIT", "estado f9a2_previa_outra_tatica", "o plano B entra em todas as táticas deste caso")
					else:
						j._escolher(outra, false)
						await au._esperar(0.4)
						au._exigir(not j._cartao_adv.plano_rotulo.visible, au._estado, "sem plano B na tática %s a linha some" % outra)
						au._exigir(j._cartao.find_child("SeloPlanoB", true, false) == null, au._estado, "sem plano B o selo some")
						await au._ver("f9a2_previa_outra_tatica")
	if au._quer("f9a2_previa_trava_dois"):
		# Quem trava os dois jeitos: o Soberano (campeão nacional). Boxe + Muay Thai.
		_montar("boxing", "muay_thai", 13)
		var sob: Dictionary = au.gs.lutas.adversario("opp_nac_champ")
		au.gs.local_id = "center"
		au.gs.indice_escada = au.gs.lutas.indice_adversario("opp_nac_champ")
		au.gs.luta = {}
		au.gs.fight_day = 1
		au.gs.segundos_campanha = 1.0e9
		au.gs.atributos = {"strength": float(sob.strength) * 0.8, "agility": float(sob.agility) * 0.8, "endurance": float(sob.endurance) * 0.8}
		var nome := "f9a2_previa_trava_dois"
		var j2 := await _abrir_previa(nome)
		if j2 != null:
			var d2: Dictionary = j2._dados
			au._exigir(bool(d2.get("plan_b_both_locked", false)), nome, "o Soberano trava os dois jeitos")
			au._exigir(j2._cartao_adv != null and j2._cartao_adv.plano_rotulo != null and j2._cartao_adv.plano_rotulo.visible, nome,
				"a linha ELE TRAVA OS DOIS JEITOS aparece em todas as táticas")
			if j2._cartao_adv != null and j2._cartao_adv.plano_rotulo != null:
				au._exigir(j2._cartao_adv.plano_rotulo.text.begins_with("ELE TRAVA"), nome, "o texto é ELE TRAVA OS DOIS JEITOS (%s)" % j2._cartao_adv.plano_rotulo.text)
			_conferir_cartao_adv(nome, j2)
			await au._ver(nome)
	for q in [["f9a2_previa_acougueiro_aberto", "bjj", ""], ["f9a2_previa_acougueiro_travado", "boxing", "bjj"]]:
		if not au._quer(q[0]):
			continue
		var b4 = au._f8b4
		b4._montar(b4._dois())
		au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
		_roster({"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
		_nos(["lin_mentor"])
		au.gs.arte_id = str(q[1])
		au.gs.passiva_carreira = 1
		au.gs.segunda_arte = str(q[2])
		au.gs._academia._atualizar_passiva()
		au.gs.atributos = {"strength": 2.4e9, "agility": 2.1e9, "endurance": 2.5e9}
		await b4._b()._ate_a_previa(b4.CAMP, q[0])
		var jp = _fluxo().janela
		au._estado = q[0]
		au._exigir(jp != null and au._eh(jp, "JanelaPreviaBriga"), q[0], "a prévia do Açougueiro abre")
		if jp != null and au._eh(jp, "JanelaPreviaBriga"):
			var dd: Dictionary = jp._dados
			var cartao = jp._cartao_adv
			au._exigir(cartao != null, q[0], "a prévia dele tem o cartão da passiva")
			if cartao != null:
				au._exigir(Rect2(0, 0, 640, 360).encloses(cartao.get_global_rect()), q[0], "o cartão dele cabe na tela: %s" % au._fmt(cartao.get_global_rect()))
			if q[0] == "f9a2_previa_acougueiro_aberto":
				au._exigir(str(dd.get("opp_passive_open_text", "")) != "", q[0], "contra a Finalização o texto é o AJUDA")
				au._exigir(cartao != null and cartao.hits_rotulo.text.begins_with("AJUDA"), q[0], "o cartão diz AJUDA: ... (%s)" % (cartao.hits_rotulo.text if cartao != null else ""))
				au._exigir(not str(dd.get("opp_passive_line", "")).contains("METADE"), q[0], "o texto não diz METADE")
			else:
				au._exigir(bool(dd.get("plan_b_both_locked", false)), q[0], "com a 2ª arte o Açougueiro trava os dois jeitos")
				au._exigir(cartao != null and cartao.plano_rotulo != null and cartao.plano_rotulo.visible, q[0], "a linha ELE TRAVA OS DOIS JEITOS aparece")
		await au._ver(q[0])
		if jp != null:
			jp.sair_pedido.emit()
			await au._esperar(0.4)
		au._f8b4._fim()


# ---------------------------------------------------------------------------------------------
# Luta e vitória no plano B
# ---------------------------------------------------------------------------------------------

func _luta_e_vitoria() -> void:
	if not (au._quer("f9a2_luta_letreiro") or au._quer("f9a2_vitoria_plano_b")):
		return
	var achada := _achar_plano_b("muay_thai", "boxing")
	var arte := "muay_thai"
	var seg := "boxing"
	if achada.is_empty():
		achada = _achar_plano_b("boxing", "muay_thai")
		arte = "boxing"
		seg = "muay_thai"
	if achada.is_empty():
		au._problema("AUDIT", "estado f9a2_luta_letreiro", "não achei uma luta em que o plano B entra")
		return
	if au._quer("f9a2_luta_letreiro"):
		_preparar_previa(achada, arte, seg)
		await au._abrir()
		var fl := _fluxo()
		fl.abrir_previa()
		await au._esperar(0.3)
		fl.janela.lutar_pedido.emit()
		await au._esperar(0.3)
		au._estado = "f9a2_luta_letreiro"
		var tela: Node = fl.tela
		var selo: Control = tela.get_node_or_null("LetreiroPlanoB") if tela != null else null
		au._exigir(selo != null, au._estado, "a luta de plano B mostra o letreiro PLANO B!")
		if selo != null:
			var r := selo.get_global_rect()
			au._exigir(Rect2(0, 0, 640, 360).encloses(r), au._estado, "o letreiro cabe na tela: %s" % au._fmt(r))
			au._exigir(absf((r.position.x + r.size.x / 2.0) - 320.0) <= 1.0, au._estado, "o letreiro está no meio da tela")
			await au._esperar(0.15)  # no ponto cheio da animação
		await au._ver("f9a2_luta_letreiro")
		await au._esperar(1.1)
		au._exigir(tela == null or tela.get_node_or_null("LetreiroPlanoB") == null, au._estado, "o letreiro some em cerca de 1 s")
	if au._quer("f9a2_vitoria_plano_b"):
		_preparar_previa(achada, arte, seg)
		var snap: Dictionary = au.gs.para_save()
		var resumo := {}
		for k in range(1, 60):
			au.gs.rng.seed = k
			var info: Dictionary = au.gs.lutar()
			if info.is_empty():
				break
			if bool(info.result.win) and bool(info.get("plan_b", false)):
				au.gs.aguardar_motivo()
				resumo = au.gs.concluir_luta()
				break
			au.gs.aplicar_save(snap.duplicate(true))
		if resumo.is_empty() or not bool(resumo.get("plan_b", false)):
			au._problema("AUDIT", "estado f9a2_vitoria_plano_b", "não achei uma vitória no plano B")
			return
		await au._abrir()
		au._estado = "f9a2_vitoria_plano_b"
		var fluxo := _fluxo()
		fluxo._fechar_tudo()
		fluxo._abrir_vitoria(resumo, false)
		await au._esperar(1.0)
		var jv: Node = fluxo.janela
		au._exigir(jv != null, au._estado, "a janela da vitória abre")
		if jv != null:
			au._exigir(Rect2(0, 0, 640, 360).encloses(jv.painel.get_global_rect()), au._estado, "a janela da vitória cabe na tela: %s" % au._fmt(jv.painel.get_global_rect()))
			var l: Label = jv.find_child("LinhaPlanoB", true, false)
			au._exigir(l != null and l.text == "VENCEU NO PLANO B", au._estado, "a vitória tem a linha VENCEU NO PLANO B")
		await au._ver("f9a2_vitoria_plano_b")


# ---------------------------------------------------------------------------------------------
# Mural: ENSINA {ARTE}
# ---------------------------------------------------------------------------------------------

func _mural() -> void:
	for q in [["f9a2_mural_ensina", true], ["f9a2_mural_sem_no", false]]:
		if not au._quer(q[0]):
			continue
		au._novo_jogo()
		au._academia("boxing", _aparelhos("boxing"), 800.0)
		au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
		_roster({"boxing": "ANA", "bjj": "BETO", "muay_thai": "CAIO"})
		_nos(["lin_mentor"] if bool(q[1]) else [])
		await au._abrir()
		_fluxo().abrir_mural()
		await au._esperar(0.5)
		au._estado = q[0]
		var jm: Node = _fluxo().janela
		au._exigir(jm != null and str(jm.get_script().resource_path).ends_with("janela_mural.gd"), q[0], "o mural abre")
		if jm != null:
			var marcas := jm.find_children("MarcaEnsina", "", true, false)
			au._exigir(marcas.size() == (3 if bool(q[1]) else 0), q[0], "marcas ENSINA: %d (esperava %d)" % [marcas.size(), 3 if bool(q[1]) else 0])
			for m in marcas:
				var mr: Rect2 = (m as Control).get_global_rect()
				var pai: Rect2 = (m.get_parent() as Control).get_global_rect()
				au._exigir(pai.encloses(mr), q[0], "a faixa ENSINA cabe na moldura do retrato: %s em %s" % [au._fmt(mr), au._fmt(pai)])
		await au._ver(q[0])


# ---------------------------------------------------------------------------------------------
# Mapa: região LINHAGEM
# ---------------------------------------------------------------------------------------------

func _preparar_mapa(cinturao: int, comprados: Array, legado: int) -> void:
	au._novo_jogo()
	au._academia("boxing", _aparelhos("boxing"), 800.0)
	au.gs.permanente["arts_unlocked"] = TODAS.duplicate()
	au.gs.permanente["national_belts"] = cinturao
	au.gs.permanente["regional_belts"] = 1
	au.gs.permanente["center_reached"] = true
	var base := ["body_jab", "gym_membership", "gym_league", "ctr_door", "ctr_metro_8"]
	au._f54_f6a._com_nos54(base + comprados, legado)


func _mapa() -> void:
	if not _quer_prefixo("f9a2_mapa_"):
		return
	if au._quer("f9a2_mapa_fechado"):
		_preparar_mapa(0, [], 9000)
		var j: Node = await au._f54_f6a._abrir_arvore()
		au._estado = "f9a2_mapa_fechado"
		au._exigir(au._eh(j, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j, "JanelaMapa"):
			au._exigir(not ("lin_mentor" in j.nos_desenhados()), au._estado, "sem o 1º cinturão nacional a LINHAGEM não aparece")
			au._exigir(not ("lineage" in j.placas_desenhadas()), au._estado, "a plaquinha LINHAGEM não aparece fechada")
			j.ir_para("ctr_metro_8")
			await au._esperar(0.4)
		await au._ver("f9a2_mapa_fechado")
	for q in [["f9a2_mapa_aberto", [], 100000], ["f9a2_mapa_completo", ["lin_mentor", "lin_cruzado", "lin_escola", "lin_raizes"], 3000]]:
		if not au._quer(q[0]):
			continue
		_preparar_mapa(1, q[1], int(q[2]))
		var j2: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		au._exigir(au._eh(j2, "JanelaMapa"), au._estado, "o mapa abre")
		if au._eh(j2, "JanelaMapa"):
			j2.ir_para("lin_mentor")
			await au._esperar(0.5)
			var esperados: Array = ["lin_mentor"] if (q[1] as Array).is_empty() else ["lin_mentor", "lin_cruzado", "lin_escola", "lin_raizes"]
			for id in esperados:
				au._exigir(id in j2.nos_desenhados(), au._estado, "o nó %s está desenhado" % id)
			au._exigir("lineage" in j2.placas_desenhadas(), au._estado, "a plaquinha da região LINHAGEM aparece (%s)" % str(j2.placas_desenhadas()))
		await au._ver(q[0])
	for q in [["f9a2_mapa_cartao_longo", "lin_escola"], ["f9a2_mapa_cartao_longo_raizes", "lin_raizes"]]:
		if not au._quer(q[0]):
			continue
		_preparar_mapa(1, ["lin_mentor", "lin_cruzado", "lin_escola"] if str(q[1]) == "lin_raizes" else ["lin_mentor"], 2000)
		var j3: Node = await au._f54_f6a._abrir_arvore()
		au._estado = q[0]
		if au._eh(j3, "JanelaMapa"):
			# Troca os textos pelos LONGOS do Roteirista (sem mexer em data/): o cartão quebra em linhas e cresce.
			for id in LONGOS:
				if j3._por_id.has(id):
					j3._por_id[id]["name"] = LONGOS[id][0]
					j3._por_id[id]["description"] = LONGOS[id][1]
			j3.ir_para(str(q[1]))
			await au._esperar(0.5)
			j3.mostrar_cartao(str(q[1]))
			await au._esperar(0.3)
			var c: Control = j3.painel.get_node_or_null("CartaoNo")
			au._exigir(c != null, au._estado, "o cartão do nó abre")
			if c != null:
				au._exigir(j3.painel.get_global_rect().encloses(c.get_global_rect()), au._estado, "o cartão com o texto longo cabe na janela: %s" % au._fmt(c.get_global_rect()))
				for l in c.find_children("*", "Label", true, false):
					var lab := l as Label
					au._exigir(lab.get_combined_minimum_size().y <= lab.size.y + 0.5, au._estado, "o texto '%s' cabe nas linhas do cartão" % lab.text.left(20))
		await au._ver(q[0])
