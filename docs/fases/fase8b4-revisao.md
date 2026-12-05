# Fase 8b4 — Ringue da Lua: o campeão (revisão do Diretor)

Diretor de Jogo, 2026-12-04. Esta revisão fecha a 8b inteira.
Base: `fase8b-escopo.md` §3.4 e critérios 11–20, `fase8b4-design.md` (com a aprovação do dono: D1–D6), `fase8b4-textos.md`,
`fase8b4-api.md`, `fase8b4-qa.md` (APROVADO, BUG-1 corrigido) e `fase8b3-revisao.md` (R4).
Arte: `docs/arte/mockups/fase8b4_campeao.png`, `fase8b4_premios.png`. Capturas `r4_*.png` do `ui_audit`.

## Veredito: APROVADO COM RESSALVAS (R1–R4; nenhuma bloqueia a mecânica, todas antes do PR)

## 1. O que ficou bom
- **O Açougueiro tem cara de chefe final de lenda urbana.** Corpo pesado e no estilo do jogo, viseira sem rosto, sangue só no visual dele,
  como o dono pediu. A folha está completa: entrada, cutelo, vitória, queda, K.O. de joelhos e retrato com silhueta.
- **O momento funciona e é só visual.** A luz apaga, as correntes descem e ele volta mais perto. O QA mediu que não há pulo na
  saída nem vão no começo. A luta, o sorteio e a chance ficam iguais (T6).
- **A passiva se explica sozinha.** "CÂMARA FRIA" junta duas peças que o jogador já conhece (guarda + travas). A prévia mostra o efeito
  em 1 linha, e "VOLTE MAIS FORTE" troca o 0% seco por um recado honesto.
- **Os prêmios fecham o arco.** Troféu no lugar 1 da prateleira, título, cartaz "FECHOU O AÇOUGUE DA LUA" ao lado do cartaz do Apagão,
  e a chave inteira com CAMPEÃO dourado. Agora a parede do menu conta a história da linhagem.
- **D5 do dono foi atendido.** O capuz de viseira tem liga/desliga na personalização. O QA trocou 50 vezes e recarregou: está coerente.
- **As tramas se cruzam sem entregar nada.** O James fala 1 vez e ganha o recorte ("NÃO FALOU O NOME. NEM EU PERGUNTEI."). O Osmar
  estranha 2 vezes e nunca conclui. **Critério 16 aprovado por mim:** nenhuma fala diz quem é o vulto.
- **A parte incremental está protegida.** A foto sem capuz é idêntica à da main (crit. 11), o pior trecho do `teto` ficou em 8,1% (crit. 13)
  e perder é pequeno (crit. 15, testado 15 vezes).
- **Números do QA:** 7180/7181 (a única falha é de tempo, no `test_fase4`, com tudo rodando em paralelo; isolado passa), `ui_audit` com
  787 estados e 0 problemas, `ignore` em 14 de 15 (crit. 19 e 20).

## 2. Critérios 11–20
| # | Situação |
|---|---|
| 11 | cumpre (foto idêntica, `fc /b`) |
| 12 | cumpre (T16 + T8) |
| 13 | cumpre (8,1% no pior trecho, 24 jogadores, corrida inteira) |
| 14 | destrave cumpre; desafio cumpre (máx. 2% para quem chega, > 0 em x1,25). Prévia 30–50%: **cumpre com exceção aceita** (§3) |
| 15 | cumpre |
| 16 | cumpre (revisado por mim) |
| 17 | cumpre nos textos (0 em batman/gotham/sangue; "morcego" só num comentário de código). Falta o dono ver o campeão final **no jogo** (R4) |
| 18 | cumpre (T4, T5, T8; persiste na recarga). Falta recapturar a janela do prêmio raro (R2) |
| 19 | cumpre (a falha de tempo do `test_fase4` vai para o Polimento 2, item P6) |
| 20 | cumpre (0 problemas; `ignore` 14). Refazer depois das OBS-3..6 (R1) |

## 3. Decisão sobre a OBS-2 (critério 14: mua2 22%, sem arte 14%)
**Decisão: aceitável. Não mexer agora.** Motivos:
1. **Sem arte, 14%.** Para chegar ao Ringue é preciso ter lenda 6, o Apagão vencido e o cinturão nacional. Nessa altura, quase ninguém
   está sem arte. O critério fala de "quem acabou de chegar", e esse jogador tem arte. Fica registrado como exceção.
2. **Muay Thai Clinch, 22%.** O número estava na tabela do design (§10.2), mas o texto dizia "30–51% nas artes". Isso é erro de
   documento, não de jogo. O motor mede com **um vetor fixo** de atributos (F 2,39B / A 2,10B / R 2,49B). Quem joga Clinch de verdade
   chega com outra mistura. Com +25% de atributos (x1,25), o Clinch já tem 89% de vitória, então ele não fica preso. O prêmio é só
   visual, numa chave opcional, e o dono já aceitou que o último degrau demore (D1).
3. **Mexer agora custaria caro:** refazer T12/T13/T14 e o `teto`, perto do PR, por um prêmio que não dá poder.

**A alavanca, se for preciso mudar (fica para o Polimento 2, item P1, com o Designer):**
- Primeiro, medir o Clinch com o **vetor dele mesmo** (o do robô na noite em que vence o Vampiro), não com o vetor comum.
- Se ficar abaixo de 25%, a alavanca é a **trava do jeito do Clinch** dentro do `adv_acougueiro`: passar de 0,5 para ~0,6,
  só no `data/ronda.json`, sem código. Depois, rodar T14 de novo.
- **Não usar** a força total dele (7,7B): ela mexe nas 6 artes e tira as outras da faixa.
- Se a 2ª arte e os híbridos da fase 9 já mudarem esse quadro, a medida é refeita lá, e não no Polimento 2.

## 4. O que desvia da visão (pequeno)
- **A janela do prêmio na última vitória diz "A CHAVE AVANÇOU."** No degrau 3 a chave **fecha**. Isso apaga o momento de "fechei o Ringue".
- **A captura `r4_premio_raro` mostra "TROFÉU RARO: A LÂMPADA ACENDEU"**, que é o texto do Apagão. O código já foi corrigido em
  1072546 (agora usa `ringue_trophy_rare`), mas falta uma captura nova que prove isso.
- **"Mais perto" está tímido** (~10 px). O mockup mostra a luz voltando **nele**, como um foco, e no jogo a tela só clareia.
  Funciona, mas é o "momento" de que o escopo dizia "não se corta". Fica para o Polimento 2 (P2), sem bloquear.

## 5. Ressalvas (antes do PR)
| # | O que | Quem | Quando |
|---|---|---|---|
| R1 | OBS-3..6: nome dos troféus em até 2 linhas e "BALCÃO" sem encostar na borda; boneco da personalização **com o capuz** quando a linha CAPUZ está ligada; conferir o balão completo do Osmar 7; prêmio raro mais curto (juntar "TROFÉU NOVO" e "TROFÉU RARO" numa linha só quando os dois vêm juntos). Fechar com `ui_audit --estrito` = 0 | UI/UX | agora (em curso) |
| R2 | Texto próprio para fechar a chave no degrau 3 (sugestão: "O TELHADO FICOU QUIETO. A CHAVE FECHOU."), em vez de "A CHAVE AVANÇOU". Depois, recapturar `r4_premio_campeao` e `r4_premio_raro` e confirmar "CORRENTE DO BALCÃO" na linha do raro | Roteirista (texto) + Programador (1 chave) + QA (captura) | agora, antes do PR |
| R3 | Corrigir o texto do design §10.2 e §13 (crit. 14): Clinch 22% e sem arte 14% como exceções aceitas pelo Diretor (§3 desta revisão) | Designer | agora (só documento) |
| R4 | Mostrar ao dono o Açougueiro **no jogo** (entrada, momento e K.O.), para fechar o critério 17 ("o dono aprova") | Produtor | na apresentação da 8b |

## 6. A 8b inteira: o que fica para depois
### Polimento 2 (entre a 8b e a 9)
| # | Item | Quem |
|---|---|---|
| P1 | Medir o Clinch contra o campeão com o vetor dele; se < 25%, trava do Clinch 0,5 → 0,6 (§3) | Designer (+ Programador para o T14) |
| P2 | Momento do Açougueiro mais legível: foco de luz nele quando a luz volta e "mais perto" um pouco maior. Prova visual do quadro 0 e do pulo por ESC | Diretor de Arte / Artista de Personagens + UI/UX; QA prova |
| P3 | Acabamento da folha que o mockup deixou anotado: dobras do avental quadro a quadro, rede da touca e correntes balançando com mais quadros | Artista de Personagens |
| P4 | Minigames novos no lugar da Panfletagem: Na Medida (Boxe), Aparador (Muay Thai), Pegada (Jiu-jitsu), sempre opcionais | Designer → Programador + UI/UX |
| P5 | Placar de `ignore` em 14 de 15: baixar para ter folga antes da 9 | UI/UX |
| P6 | `test_fase4` falha por tempo quando roda em paralelo: dar folga ao limite ou rodar isolado no `run_tests` | Programador |
| P7 | Acompanhar os 27% de "nunca até a 20ª" (D1) com os dados de jogo do dono; só mexer se ele sentir falta | Designer |

### Fase 9 e depois (já previstos no escopo; não adiantar)
- **9:** liga mundial, campeão mundial, templo (local 5), 2ª arte e híbridos. A 2ª arte obriga a medir de novo as travas do
  `adv_acougueiro`, porque um "jeito" a mais muda a passiva dele. Também na 9: capítulo mundial (vilões mundiais, aliado,
  páginas de quadrinho, música da noite).
- **10:** arte marcial do Gato Preto, golpe "da noite" e o urso (vilão absurdo guardado).
- **11:** revelar quem é o vulto.
- **13:** offline, sons novos e conquistas.

## Resumo para o Produtor
- **8b4 aprovada com ressalvas** e, com ela, a 8b inteira. O Açougueiro, o momento das correntes, os prêmios e as falas do James e do Osmar estão na visão.
- **OBS-2 aceita:** Clinch 22% e sem arte 14% ficam como exceções. A alavanca é a trava do Clinch (só dado) e vai para o Polimento 2.
- **Antes do PR:** R1 (UI/UX em curso), R2 (texto "a chave fechou" + recaptura do prêmio raro), R3 (corrigir o documento do Designer) e R4 (o dono vê o Açougueiro no jogo).
- **Depois:** Polimento 2 (P1–P7: momento mais legível, acabamento da folha, minigames novos, `ignore`) e, então, a fase 9 (mundial e 2ª arte).
