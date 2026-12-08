# Fase 9a2 — Segunda arte (plano B), LINHAGEM, mentor, prévia honesta, minigame com 2 artes (revisão do Diretor)

Diretor de Jogo, 2026-12-07. Branch `fase-9a2-telas` (lógica na main pelo PR #81; telas em `5363160` e `52c2a3a`).
Base: `PROMPT.md` §5.7, `fase9-escopo.md` (§3.1, crit. 1–8, 21–23, decisões do dono), `fase9a-design.md`, `fase9a2-api.md`,
`fase9a2-textos.md`, `fase9a1-revisao.md` (o que a 9a2 herdava) e `fase9a2-qa.md` (APROVADO). O jogo não foi rodado por mim.

## Veredito: APROVADO

## 1. O que ficou bom
- **É a ideia do escopo, sem enfeite.** A 2ª arte é só plano B de luta: entra quando travam o seu jeito; clique, aparelho e sala continuam
  os da arte principal. Nenhuma 3ª arte, nenhum golpe novo, nenhuma regra de clique nova. Nada da 9b entrou.
- **Nada muda para quem não usa.** Sem o nó `lin_mentor`, a fileira não existe e nenhuma chave nova aparece (prévia, mural, save).
  Save continua v13, só com campos opcionais; save antigo abre sem 2ª arte.
- **A sensação pedida aparece na tela:** "PLANO B: MÃO RÁPIDA" na prévia, letreiro "PLANO B!" na entrada da luta (≤ 1 s, não para o
  relógio) e "VENCEU NO PLANO B" na vitória. É curto e legível. Contra o Açougueiro e o Soberano a prévia diz a verdade:
  "ELE TRAVA OS DOIS JEITOS".
- **O mentor é da própria escola.** Só dá para escolher arte que um mentor do mural já lutou, o mural marca "ENSINA BOXE", e a fala tem
  2 balões curtos, pulável, uma vez por arte. Bom uso da linhagem, sem cena nova.
- **Textos com o tom certo e originais** ("perna sem canela é perna de visita", "Todo golpe tem um avô"). Pé no chão, com humor de academia.
- **OBS-3 da 9a1 fechada:** a prévia da Finalização contra o Açougueiro não mente mais ("NO CHÃO, ELE CEDE"), o "PELA METADE" saiu do
  texto dele e o sinal de trava só aparece com trava ativa.
- **LINHAGEM com arte própria** (4 ícones de nó, região e rótulo no mapa) e 4 nós, 33 mil de Legado, sem mexer em nenhum nó antigo.
  Resolve o "Legado que sobra" depois da ELITE.
- **Qualidade:** `run_tests` verde (59 testes + guarda do save real), `ui_audit --estrito` com 0 problemas em 884 estados, placar de
  `ignore` 12 (limite 15), 23 estados próprios da 9a2 vistos nas capturas, QA próprio 43/43.

## 2. Critérios da 9a
| # | Situação |
|---|---|
| 1 Nada muda antes | cumpre (sem nó = nada novo; foto conferida na 9a1 e testes de "sem 2ª arte") |
| 2 Comprar e escolher rápido | cumpre na tela (fileira na janela da arte, só artes de mentor). Tempo real só o dono mede |
| 3 Plano B legível | cumpre (linha na prévia, letreiro, golpes e HUD da 2ª arte) |
| 4 Honesto e nunca imbatível | cumpre pelo `test_fase9a2` (prévia x luta ≤ 5 pontos) e design §6 (pior diferença 1,2 ponto) |
| 5 Açougueiro | cumpre (T14 final com e sem 2ª arte no teste; plano B nunca entra contra ele) |
| 6 Equilíbrio | aceito pelo dono no D5 (22%, ≤ 28%); nenhuma 2ª arte passa de 50% no robô (no limite) |
| 7 LINHAGEM fecha em 4–7 campanhas | cumpre no design (mediana 5) |
| 8 Minigame | cumpre (convites iguais, nunca 3 seguidos, quem não tem 2ª arte = igual) |
| 21–22 | cumprem |
| 23 Teto | não foi remedido pelo QA; o design argumenta que o sorteio não muda a conta (8,4%). Ver §3 |

## 3. O que ajustar no futuro (nada bloqueia)
| # | O que | Quem | Quando |
|---|---|---|---|
| F1 | Anotar no `fase9a2-qa.md` ou no PR o número da **Canela no T14 de 2.500 sementes** (vigia da 9a1: < 29% = trava 0,5 → 0,55 só no `data/ronda.json`) e o **teto** com tudo junto | QA / Designer | no PR |
| F2 | 1 px de respiro na última linha do cartão da passiva do plano B ("2 EM 10 VITÓRIAS POR K.O.") | UI/UX | próxima vez que mexer na prévia |
| F3 | `data/league_world.json` (trabalho da 9b) e `tests/qa_9a2_fluxo.gd` **fora** do PR da 9a2 | Produtor | no PR |
| F4 | Crit. 6: a escolha do robô está no limite (Finalização 50%). Remedir na 9b, com os mundiais travando jeitos diferentes | Designer | 9b |
| F5 | JJ ganha pouco com o plano B (aceito no D6). Se o dono sentir que o JJ "não tem plano B", rever na 9b ou no Polimento | Designer | depois do teste do dono |
| F6 | P7 (27% "nunca até a 20ª") segue parado até o dono jogar | — | — |

## 4. Desvios da visão
- Nenhum relevante. O plano B é mais fraco que a passiva principal, opcional, e não adianta a liga mundial.

## 5. Como o dono testa (≈ 10 min)
1. Com um save que já tem o cinturão nacional, abra a árvore: a região LINHAGEM aparece. Compre "O mentor ensina" e comece um discípulo novo:
   na janela da arte, escolha a 2ª arte (só aparecem as de mentores do mural) e veja a fala do mentor.
2. Lute com alguém que trava o seu jeito (ex.: Zé Bigorna, Jequitibá ou o James): a prévia mostra "PLANO B: …", a luta abre com "PLANO B!" e,
   se vencer, "VENCEU NO PLANO B". No Açougueiro aparece "ELE TRAVA OS DOIS JEITOS".
3. Diga: o plano B dá a sensação de "tenho outro jeito"? Ele parece forte demais ou fraco demais?

## Resumo para o Produtor
- **9a2 aprovada.** Segunda arte como plano B, LINHAGEM, mentor da escola, prévia honesta e minigame com 2 artes, como o escopo pediu.
- Testes verdes, verificador com 0 problemas, placar de ignore 12. Nada da 9b entrou.
- No PR: anotar a Canela do T14 e o teto (F1) e deixar fora `league_world.json` e o script de QA (F3).
- Para o dono: comprar "O mentor ensina", escolher a 2ª arte, lutar com quem trava o jeito e ver "PLANO B".
