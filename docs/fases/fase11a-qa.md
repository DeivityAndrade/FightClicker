# Fase 11a — QA (reencontro e última luta)

QA, 2026-12-17. Worktree `fase-11`, commits da 11a até `9fd71bf5` (o branch já recebeu commits da 11b durante o teste; só arte/textos da 11b).
Save do dono: backup feito antes e conferido no fim (md5 igual, nenhum processo Godot meu ficou aberto). Testes usam `user://test/`.

## Veredito
**NÃO está pronto para o Diretor.** 1 bug de gravidade Alta (B1: a tela de luta trava depois da fala do John na derrota). O resto passa.

## Resultados
| Comando | Resultado |
|---|---|
| `tools\run_tests.ps1` (77 arquivos) | **TODOS PASSARAM** (exit 0; inclui `test_fase11a.gd` e `test_fase11a_pontos.gd`) |
| cena principal `--quit-after 300` (headless) | sem erro |
| `tests/qa_11a_extras.gd` (novo, headless) | **203/203** (extremos, recusas, save sujo, 150 derrotas seguidas, J1 em 1.080 lutas, textos, save do dono) |
| `tests/qa_11a_ui.gd` (novo, com janela, 2º monitor) | S2, S3, S6, S7, S9 OK; S1/S8 reprovam por B1 (ver abaixo) |
| `ui_audit --estrito` estados `f11a_*` (14) | **0 problemas**, placar IGNORE 3 (meta ≤ 15). Rodei só os 14 estados `f11a_*` (o `todos` passa de 1 h); os vizinhos 10f* não foram tocados pela 11a |
| `foto.gd` (critério 1) | **idêntica** à foto da 10f2 (`cmp` sem diferença, 712.185 bytes) |

## Critérios de aceite (11a)
| # | Critério | Veredito | Evidência |
|---|---|---|---|
| 1 | Nada muda antes (`foto.gd`) | OK | foto da fase-11 == foto da 10f2 |
| 2 | Gatilho: ÚLTIMA LUTA grande, prévia em ≤ 2 cliques, PASSAR O POSTO pequeno em 1 clique; fora do dojo nada; John lutador nada | OK | captura `f11a_dojo_0min/10min`; 11 casos do botão; `qa_11a_extras` recusas; trava Carreira 1 no `test_fase11a`. Depois de vencer: botão grande vira PASSAR O POSTO, sem pequeno (`qa_11a_ui` S9) |
| 3 | Sem pista antes | OK | prévia oculta: título QUEM TREINA AQUI, retrato silhueta, linha "A LASCA NO POSTE É RECENTE.", nenhuma das palavras proibidas nos campos visíveis (teste). O `opponent.id` interno `opp_final_john` existe no dicionário, mas a janela não o escreve |
| 4 | Reencontro: 1 vez, pulável, versão curta ≤ 1,5 s, nome depois | OK com ressalvas | full ~21,4 s; clique em 0,2 s não pula, depois de 0,3 s pula (S1); 60 cliques seguidos = 1 `luta_comecou` (S2); ESPAÇO pula (S3); versão curta `intro_seconds` 1,50 (S4). Ressalvas: B2, B3 |
| 5 | Luta clara: gancho sempre depois dos dois toques; derrota mostra faltou + motivo | OK nos dados, FALHOU na tela | J1: 1.173 ganchos em 1.080 lutas (3 artes x 3 táticas x 3 forças), todos com o aviso a exatamente 1,0 s antes; "TOC, TOC." só no 1º aviso; faltou 1–100 e motivo nas derrotas (K.O. e pontos). Mas B1 |
| 6 | Força | OK (não refeito) | `tools/sim/fase11a_sim.py` e `test_fase11a` (72 casos exatos); prévia 0% na chegada nas capturas |
| 7 | Teto ≤ 10% | OK (não refeito) | design §9: 6,5% (+5%), 9,8% (+10%); prêmio zero |

Conferido também: custo zero (perder 150x e 3x: dinheiro, fama, dia, escada, Legado iguais; só `lost`), vitória sem prêmio, só VOLTAR AO DOJO, rodízio da fala sem repetir em seguida, trava de 120 s solta a sala, sala parada durante a luta (10 s simulados, relógio do dojo não anda), save antigo (cópia do save do dono) abre sem nada da 11a e sem regravar campos novos, save sujo (strings, negativos, NaN, 1e30) cai em contadores sãos, extremos (0, 1, 1e30, INF, NaN, negativo) não quebram a prévia nem a luta (faltou sempre 1–100; obs.: INF/NaN geram avisos de JSON no log, impossível no jogo real), vitória sem dojo alcançado descartada.

## Bugs
**B1 — ALTA — a tela de luta fica parada depois da fala do John na derrota (quem corrige: Programador/UI).**
Passos: ÚLTIMA LUTA, LUTAR, perder. O balão "de novo." aparece, fecha sozinho, e a tela fica congelada: nenhuma janela abre. Só segurar ESC (0,5 s) / PULAR destrava (`qa_11a_ui.gd` S8: 12 s depois `balao ativo=false`, `finalizada=false`; ESC segurado destrava em 542 ms e abre a janela). Cliques não fazem nada (o balão já não existe).
Causa: `ui/tela_luta.gd` `_ao_balao_fechou` só continua se o id do balão começa com `rival_` (linha ~3406); o id da fala do John é `final_defeat_N`, então `_ap_espera` nunca é rearmado e `_fim_falas()` nunca chega. A vitória não tem fala e passa (S9). O `ui_audit` não pega porque nunca deixa a luta correr até o fim.
Correção sugerida: aceitar também `final_defeat_` (ou ids que comecem por `final_`) em `_ao_balao_fechou`; depois rodar `qa_11a_ui.gd` (S8 e S1 têm que passar).

**B2 — BAIXA — o ESC pula só segurado (0,5 s) na tela de luta.** O storyboard/escopo dizem "clique, ESPAÇO ou ESC a partir de 0,3 s". Clique e ESPAÇO pulam na hora; ESC tocado 8x não pula (`_tick_esc` com alvo 0,5 s, igual a todas as entradas do jogo). Provavelmente aceitável (padrão do jogo); o Diretor decide.

**B3 — BAIXA — fechar o jogo no meio grava o resultado.** `final_lutar` salva a ficha antes de a tela abrir: sair no meio de uma luta ganha conta a vitória (`won=1`, a final some) mesmo sem o jogador ver o fim; sair no meio da 1ª cena já grava o marco (a cena longa não volta e a prévia fica revelada). Derrota custa zero, então só a vitória importa. Decisão de design; registrar.

**B4 — MÉDIA (leitura) — a faísca dos toques não se vê.** Confirma o aviso do UI/UX: `fx_tap_spark` (7x7 px no 640x360, posição 330,262 frame 0) não aparece na captura `f11a_luta_toques.png`. O aviso que se lê ali é o texto "TOC, TOC." (que só existe no 1º aviso de cada luta) e a pose `gesture_short`, quase igual à guarda na captura. Nos avisos seguintes o jogador conta com pose pequena + som. Para a regra "luta clara": subir a faísca (maior, mais clara, ou mais perto das luvas) ou dar a ela 1 quadro mais longo. Quem corrige: UI/UX com a Arte.

Observações sem gravidade: o nome na cena (R7) aparece em minúsculas pequenas ("john bullet") abaixo da janela; o ícone pequeno de PASSAR O POSTO no canto é discreto (só se entende pela dica).

## Leitura da luta (regra "luta clara")
- Prévia oculta: lê bem (silhueta, QUEM TREINA AQUI, 0% PERIGOSO, tática Defensiva explica "o crítico dele não entra").
- Derrota por pontos: "NO SINO, ELE ESTAVA 54% À FRENTE / ELE AGUENTOU OS 3 ROUNDS / dica / fala / VOLTAR AO DOJO" — claro e alinhado (0 problemas no verificador). Isso depois de B1 destravar.
- Aviso: o 1º lê pelo texto; os demais ficam fracos (B4).

## Riscos
- **R1** A 11b entrou no mesmo branch durante o teste (commits `art(11b)`, `feat(11b)`); o QA da 11b deve rodar de novo `test_fase11a*` e `qa_11a_*`, e a vitória hoje só abre a janela "ÚLTIMA LUTA VENCIDA" (a cena é da 11b).
- **R2** Os estados `f11a_*` do verificador não rodam a luta até o fim; B1 só aparece com `qa_11a_ui.gd`. Convém acrescentar um estado "derrota até a janela" ao verificador.
- **R3** B3: a vitória é gravada antes de a tela terminar; se a 11b ligar a cena Vitória final à 1ª vitória, fechar o jogo no meio perde a cena (o marco/`won` já constam).
- **R4** Rodei `todos` do `ui_audit` apenas nos 14 estados `f11a_*` (decisão de tempo); sem mudanças da 11a nas outras telas além do botão da barra, que aparece em todos os estados do dojo.

## Arquivos
`tests/qa_11a_extras.gd`, `tests/qa_11a_ui.gd` (este último estende o `ui_audit.gd`; rodar com `--position 1950,40 --max-fps 30 --resolution 1280x720 --script res://tests/qa_11a_ui.gd -- --estados f11a_dojo_0min --saida <dir>`; roda S1..S9; S1, S7 e S8 reprovam enquanto B1 existir; S4 e S5 têm checagens fracas de harness (o jogo é o mesmo)).
