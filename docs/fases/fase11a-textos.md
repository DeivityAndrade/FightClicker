# Fase 11a — Textos (Roteirista, 2026-12-16)

Todas as chaves estão em `data/ui_texts.json` (fim do arquivo). Nenhuma colidia (grep antes). Contagem = caracteres, espaços e pontuação incluídos.
Registro das falas do John: **Simples**, minúsculas, voz `first_old`. Sem bala, tiro, sangue.

| Chave | Texto | Letras | Limite |
|---|---|---|---|
| `final_button` | ÚLTIMA LUTA | 11 | botão |
| `final_title_hidden` | QUEM TREINA AQUI | 16 | aprovado |
| `final_preview_line_hidden` | A LASCA NO POSTE É RECENTE. | 27 | só lembra o sinal |
| `final_name` | John Bullet | 11 | HUD/faixa |
| `final_preview_line` | DOIS TOQUES: LÁ VEM O GANCHO. | 29 | |
| `fim_chegaram` | então vocês chegaram. | 21 | 26 (1 linha) |
| `fim_ver` | quero ver o que / aprenderam. | 15 + 11 | 26 (2 linhas, `\n`) |
| `fight_john_taps` | TOC, TOC. | 9 | aviso |
| `final_defeat_1` | de novo. | 8 | 20 |
| `final_defeat_2` | a guarda caiu. | 14 | 20 |
| `final_defeat_3` | ainda não vi tudo. | 18 | 20 |
| `final_short_ko` | FALTOU {n}% DA VIDA DELE | 24 com n=100 | 32 |
| `final_short_points` | NO SINO, ELE ESTAVA {n}% À FRENTE | 32 com n de 2 dígitos; 33 só com n=100 | 32 |
| `reason_adv_john_heavy` | O GANCHO DEPOIS DOS DOIS TOQUES DECIDIU | 39 | 40 |
| `reason_adv_john_points` | ELE AGUENTOU OS 3 ROUNDS | 24 | 40 |
| `reason_adv_john_jabs` | OS GOLPES CURTOS DELE SOMARAM | 29 | 40 |
| `final_prize_title` | ÚLTIMA LUTA VENCIDA | 19 | sem número |
| `final_prize_line` | SEM PRÊMIO. ELE VIU O QUE APRENDERAM. | 37 | sem número |

Extras (a prévia e a janela de derrota leem este padrão para os outros adversários; sem eles ficaria texto vazio):
`opp_passive_adv_john_name` (DOIS TOQUES), `_line`, `_jeito` (TODOS OS JEITOS) e `tip_opp_adv_john` (2 dicas).

## Decisões e avisos
- **Linha da prévia antes do marco:** troquei o rascunho "ELE AVISA ANTES DE BATER FORTE." por **"A LASCA NO POSTE É RECENTE."**. O rascunho entregava a mecânica do golpe antes da cena; a nova só ecoa o sinal do dojo (`dojo_sign_hover`). Se o Diretor preferir o rascunho, é só trocar o valor da chave.
- `final_short_points` passa 1 letra do limite só no caso impossível n=100 (diferença de 100 pontos percentuais). Se o Programador quiser folga: "NO SINO, ELE TINHA {n}% A MAIS" (30).
- `final_name` está em caixa mista, como o aprovado da faixa; o HUD deve aplicar o padrão dele (maiúsculas) sozinho.
- Motivos: o `points` diz "AGUENTOU OS 3 ROUNDS" (sem "cansou", como pedido); `guard` do rascunho não existe (design §5.2).
- Chaves de cena (`fim_chegaram`, `fim_ver`, `final_defeat_*`) são `text_key` no `lines` do JSON da cutscene, speaker `first` com timbre `first_old` (Diretor de Cutscenes monta).
- Nenhum texto antes do marco cita nome, bala, tiro, "primeiro" ou "mestre": os textos visíveis antes são `final_button`, `final_title_hidden`, `final_preview_line_hidden`, `opp_passive_adv_john_*` e o "faltou"/motivos (sem nome).
- A fala `final_defeat_1` "de novo." é a mais seca; ordem do rodízio é a do design (1, 2, 3).
