class_name NomeAdv
extends RefCounted
## Fase 10d1: o nome que a tela mostra do adversário. O urso do torneio secreto é "O INSCRITO Nº 12" até a 1ª vitória (a regra é a de
## `GameState.ficha_secreta`; a UI só lê). Os outros adversários mostram o nome de sempre.


## O adversário aparece como anônimo agora? (tem `anon_name` e a linhagem ainda não o venceu)
static func anonimo(opp: Dictionary) -> bool:
	return str(opp.get("anon_name", "")) != "" and int(GameState.ficha_secreta(str(opp.get("id", ""))).get("won", 0)) == 0


static func de(opp: Dictionary) -> String:
	return str(opp.get("anon_name", "")) if anonimo(opp) else str(opp.get("name", ""))


## O retrato: a silhueta enquanto anônimo (se o manifest tiver uma).
static func retrato(opp: Dictionary, info: Dictionary) -> String:
	if anonimo(opp) and str(info.get("portrait_silhouette", "")) != "":
		return str(info.portrait_silhouette)
	return str(info.get("portrait", ""))
