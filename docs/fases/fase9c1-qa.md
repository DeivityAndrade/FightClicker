# Fase 9c1 (Chegar ao templo): QA

QA, 2026-12-08. Branch `fase-9c1`, ponta `64c95642` (inclui o quadro de avisos `ffafb396`). Todos os comandos com `APPDATA` temporário (o save do dono não foi tocado; `test_real_save_guard` passou antes e depois). Janelas com `--position 1950,40 --max-fps 30`.

## Veredito: APROVADO (1 ressalva baixa, nenhum bloqueio)

## Resultados dos comandos
| Verificação | Resultado |
|---|---|
| `tools/run_tests.ps1` (inteiro) | **TODOS OS TESTES PASSARAM** (8.392 linhas PASS, 0 FAIL). `test_queda_ko` ("CenarioTemplo") passou: a falha temporária sumiu |
| `ui_audit --estados todos --estrito` (rodada completa e limpa) | **948 estados, PROBLEMAS 0**, estrito 0 achados (TXT_CONTRASTE=0, FOLGA_VIZINHO=0...). **PLACAR IGNORE: 12** (meta ≤ 12; 12 com motivo, 0 sem) |
| `foto.gd` branch × main (cópia `git archive main` importada à parte) | `cmp`: **idênticas** (647.761 bytes). `estado_mudanca` do complexo `none` → `locked` não aparece na foto |
| Teto a 3 cliques/s, 24 jogadores (`SIM_CPS=3 SIM_NF=24 fase9c1_sim.py teto`) | pior trecho **9,3%** (JJ Por cima, CENTRO 1, tudo_max, opp_reg_3) ≤ 10%. Por combinação: Boxe Mão rápida 6,5; Boxe Contragolpista 5,8; JJ Finalização 8,1; JJ Por cima 9,3; MT Canela 6,8; MT Clinch 7,3. As 5 que o Designer não mediu ficam dentro |
| `tests/qa_9c1_extra.gd` (novo, meu) | **119/119 PASS** |

## Critérios de aceite (escopo §6, 9c1)
| # | Critério | Resultado |
|---|---|---|
| 1 | Nada muda antes (`foto.gd` = main) | **OK** (foto idêntica) |
| 2 | Anúncio na 1ª vitória; aviso único no save antigo | **OK**. `test_fase9c1` + meu teste: aviso com `world_belts=3` sem marco aparece; 3 recargas + reabrir pelo disco: não volta; `aviso_templo()` sem efeito colateral; quem já subiu (`temple_reached`) não vê; linha `_now` no complexo com Bento vencido. Janela do aviso e "não repete" têm captura no audit |
| 3 | MUDAR ≤ 3 cliques; sem cinturão o botão não existe; 1ª tela com ×16, aparelhos e gerador | **OK com ressalva R1**. `mudar_travado` = sem botão; `mudar_pronto` = cartão "TEMPLO NA MONTANHA / MUDAR $500K" visível. HUD "TREINO X16", aparelhos `_temple`. Ressalva R1 abaixo |
| 4 | 1º gerador ≤ 5 min; clique ≥ 25%; tempo morto ≤ 10 min | **OK** pelo simulador do Designer (p90 0:27; clique 91–299%; morto p90 ≤ 3:48). Não remedi |
| 5 | Arco 5: ≥ 3 objetos ligados a falas antigas, hover de 1 linha | **OK** (4 objetos com fala de origem existente, hover 1 linha ≤ 44 letras: 31–39). Mudança do dia 08: itens de parede saíram e entrou o quadro de avisos de madeira (hover + clique + `JanelaAvisos`): capturas `f9c1_quadro_hover`, `f9c1_avisos_*` sem corte |
| 6 | Dica de 2ª arte nas 6 combinações | **OK**. Prévia traz `plan_b_tip_line` igual a `dica_bento()` nos 6 jeitos; janela da arte etiqueta exatamente 1 cartão (= arte da tabela) nos 4 jeitos não fracos e nenhum nos 2 fracos (JJ); estado `f9c1_fim_dica` no audit |
| 7 | Teto ≤ 10% | **OK** (9,3% a 3/s; 9,3% a 4/s do design) |
| 8 | Dono aprova a amostra | fora do QA (o dono já aprovou, 2026-12-08) |
| 15 | `run_tests` verde | **OK** |
| 16 | `ui_audit` 0 problemas, ignore ≤ 15 | **OK** (0; 12) |

## O que tentei quebrar (`tests/qa_9c1_extra.gd`)
- **Save `location: temple` sem cinturão** (índices −5, 0, 5, 14, 17, 18, 99 e `world_belts` 0/2): volta ao local válido anterior com aviso, gerador e reforço zerados; nunca fica no templo sem cinturão. Nível 7 fora do templo volta a 6. Local com texto lixo vira local válido. Sem crash.
- **Mudar sem dinheiro**: 499.999,99, negativo e NaN recusam sem gastar nem gravar marco; exatos 500.000 passam; mudar de novo no templo = false.
- **Chegada e volta**: marco, `temple_reached`, `temple_campaign` gravados; 2 saves/loads seguidos mantêm; `aposentar` + `nova_carreira` voltam à garagem e `temple_reached` e o marco sobrevivem.
- **Gente da serra**: `pessoas_desenhadas` 0/1/4/5/11/12/24/25/500 = 0/1/1/2/2/3/3/4/4; reforço sem unidade recusado; 4 reforços saem nas unidades 1/3/6/10; sai do templo, gerador zera. As capturas `f9c1_hora_*` exigem ≥ 5 pessoas visíveis e passam.
- **Ciclo do dia**: 3 voltas a passo de 1 s: 0 saltos de degrau (sempre degrau +1; troca de fase só de 16 para 0 da próxima, ordem tarde, pôr do sol, noite, madrugada, manhã, meio-dia); passo de 0,1 s sem regressão; segundos −1, −720, 1e9, 3,4e38 dão fase e degrau válidos; abre na tarde também na volta.
- **Dica nos 3 lugares** (prévia, fim, janela da arte), 6 jeitos: OK.
- **Ronda e Ringue no templo**: `no_complexo()` verdadeiro, sem capuz, `ronda_ir()` vazio (inclusive "ringue" e "alley"), Ringue invisível, `ringue_falta = elite`, 600 ticks sem Ronda ativa. Fora do complexo (índice 3) `no_complexo()` é falso (não regrediu).
- **Extremos**: 200 compras seguidas do gerador com Treino 1e300, produção finita, sobrevive ao save; valores lixo no save (−5, 1e30, "abc", null, NaN) viram quantidade ≥ 0; 7ª melhoria nunca passa de nível 7 em nenhum aparelho.
- Observações sem gravidade: com dinheiro = INF a mudança passa e o dinheiro continua INF (estado impossível no jogo). Reforço 3 pode ser comprado sem o 1 e o 2 (a regra é só "precisa N unidades", como na Comissão).

## TXT_CONTRASTE em `f6b1_linha_a00` ("ESPERE FICAR VERDE")
**Antigo e instável, não da 9c1.** O rótulo vem de `ui/bloco_proxima.gd`, idêntico à main (`git diff main` vazio nesse arquivo) e o estado é da 6b1. Na rodada completa e limpa de agora o estrito deu `TXT_CONTRASTE=0`. O contraste é medido contra a cor média do que está atrás, que depende do quadro da sala em que a captura cai. Sem ação para esta fase; se voltar, tratar como ruído do verificador (vigiar, não bloquear).

## Placeholders (gravidade)
Confirmados no `manifest.json` (notas `DUBLE (9c1)`): `garage_crate_temple` (caixote), `wall_mural_temple` (mural), `wall_photo_old_temple` (foto), `wall_clipping_black_cat_temple` (recorte do gato): todos usam a folha do complexo. Ícone do local, cartão da mudança e `icon_climbers` já foram trocados (o campo `_nota` do manifest ainda cita `icon_students`: só texto velho).
| Placeholder | Gravidade |
|---|---|
| Caixote do templo = o do complexo | **Baixa**: objeto neutro, aparece pouco |
| Foto antiga e mural = os do complexo | **Baixa**: no templo o jogo diz que a parede foi retirada, as peças já quase não aparecem; mural e foto ainda são alcançáveis no quadro de avisos |
| Recorte do gato = o do complexo | **Baixa**: só aparece na Ronda, que não existe no templo |
Nenhum bloqueia a fase. Pedir folhas próprias ao Artista antes da 9c2 ou aceitar como polimento.

## Bugs e ressalvas
| # | Gravidade | Descrição | Responsável |
|---|---|---|---|
| R1 | Baixa | Critério 3 pede o gerador novo visível na 1ª tela. Na captura `f9c1_templo_1_unidade` a aba EQUIPE abre com VIZINHO/COLETES/TIO/SPARRING e "ALUNOS DA RAÍZES" fechado; o cartão SERRA (SUBIDORES) só aparece rolando (`f9c1_equipe_gente`). A gente (Dona Neusa) aparece na sala, e o ×16 está no HUD, então a chegada se entende, mas o cartão novo não está à vista | UI/UX (rolar a lista até o gerador novo ao chegar, ou subi-lo na ordem), ou o Diretor aceita |
| R2 | Info | Textos antigos no manifest (`_nota` do `temple_climbers`) | Programador/Artista, ao trocar os dublês |

Nenhum bug de lógica, save ou balanceamento encontrado.

## Riscos
- Há 4 processos Godot de foto.gd parados desde 07:25 de hoje (PIDs 16392, 24744, 12976, 5764), de uma sessão anterior da equipe, não meus. Não fechei: o Produtor decide (memória do dono autoriza fechar testes da equipe).
- A auditoria completa leva ~30 min em janela a 30 fps; rodar em paralelo com `run_tests` é seguro (APPDATA separado).

## Veredito
**Pronto para o Diretor revisar.** APROVADO.
