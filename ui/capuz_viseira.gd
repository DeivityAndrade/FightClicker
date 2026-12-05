class_name CapuzViseira
extends RefCounted
## 8b4: o CAPUZ DE VISEIRA EMBAÇADA (prêmio raro do campeão do Ringue, só visual). Este arquivo é a ÚNICA ponte entre a tela e o jogo:
## `ganhou()` = a pessoa tem o prêmio (mostra a linha CAPUZ na personalização) e `ligado()` = o vulto usa a viseira agora.
## A tela só lê; a escolha vai por `definir()`. Se o GameState ainda não tiver as funções (`capuz_viseira_opcao`, `capuz_viseira_ligado`,
## `definir_capuz_viseira`), valem `capuz_info().variant` ("capuz_viseira" = ligado) e as variáveis de teste abaixo (o verificador as usa).
## Trocar o jeito de ler = mexer só aqui.

const VARIANTE := "capuz_viseira"

## Só o verificador mexe: -1 = pergunta ao jogo; 0 ou 1 = força.
static var teste_ganhou := -1
static var teste_ligado := -1

static var _cache := -1  # -1 = não lido; 0/1


static func esquecer() -> void:
	_cache = -1


static func ganhou() -> bool:
	if teste_ganhou >= 0:
		return teste_ganhou == 1
	if GameState.has_method("capuz_viseira_opcao"):
		return not (GameState.call("capuz_viseira_opcao") as Dictionary).is_empty()
	var info: Dictionary = GameState.capuz_info() if GameState.has_method("capuz_info") else {}
	return bool(info.get("variant_earned", false)) or str(info.get("variant", "")) == VARIANTE


## Lido uma vez e guardado (o DiscVisual pergunta todo quadro): `esquecer()` quando a escolha muda ou a tela abre.
static func ligado() -> bool:
	if teste_ligado >= 0:
		return teste_ligado == 1
	if _cache < 0:
		var v := false
		if GameState.has_method("capuz_viseira_ligado"):
			v = bool(GameState.call("capuz_viseira_ligado"))
		elif GameState.has_method("capuz_info"):
			v = str((GameState.capuz_info() as Dictionary).get("variant", "")) == VARIANTE
		_cache = 1 if v else 0
	return _cache == 1


static func definir(ligar: bool) -> void:
	if teste_ligado >= 0:
		teste_ligado = 1 if ligar else 0
	if GameState.has_method("definir_capuz_viseira"):
		GameState.call("definir_capuz_viseira", ligar)
	esquecer()


## É uma folha do vulto (luta ou Ronda)?
static func e_folha_do_vulto(nome: String) -> bool:
	return nome.begins_with("fight_vulto_") or nome.begins_with("ronda_vulto_")


## O retrato 32x32 do vulto (HUD da luta e prévia): com a viseira ligada, o retrato da viseira.
static func retrato(padrao: String = "portrait_vulto") -> String:
	var art: Dictionary = UiTema.manifest().get("by_data_id", {}).get("ringue_lua", {}).get("champion_art", {})
	var v := str(art.get("hood_variant", {}).get("portrait", "portrait_vulto_viseira"))
	if ligado() and not UiTema.sprite(v).is_empty():
		return v
	return padrao
