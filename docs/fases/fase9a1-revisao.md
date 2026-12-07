# Fase 9a1 — Motor (trava na passiva inteira) + travas do Açougueiro (revisão do Diretor)

Diretor de Jogo, 2026-12-06. Branch `fase-9`, commit `99fad05`.
Base: `fase9-escopo.md` (crit. 1, 4, 5, 21, 23 e decisões do dono), `fase9a-design.md` (§2.1, §5, §11.3b, §12, decisões do dono D3, D4, D8
e as correções do Designer: plano B nunca entra contra o Açougueiro; Clinch dele 0,7 → 0,85), `fase9a1-api.md`, `fase9a1-qa.md`
(reprovado, depois APROVADO no reteste `e8d76eb`) e as pendências P1–P7 de `fase8b4-revisao.md`. O jogo não foi rodado por mim.

## Veredito: APROVADO (vai para a main), com 2 ressalvas de documento e 1 aviso ao dono

## 1. O que ficou bom
- **A mudança é do tamanho certo.** Só o motor (`preparar()` usa a passiva já travada) e as travas de 3 jeitos do Açougueiro, no
  `data/ronda.json`. A força total dele ficou igual (7,7B). Nenhum nó, tela ou save mudou.
- **Nada fora do Açougueiro mudou.** A foto é idêntica à main (SHA igual). Na amostra do QA com 2.268 combinações, só mudam as lutas do
  campeão do Ringue contra Contragolpista, Finalização e Clinch. Isso prova que a regra nova não mexeu em nenhuma trava antiga.
- **Os dois números da 8b4 que fugiam agora entram na faixa:** Contragolpista **78% → 44,7%** e Finalização **14,8% → 33,2%**. O P1 da 8b4
  também fecha: o Clinch foi de 26,6% para **32,9%**.
- **"No chão ele cede" dá personalidade.** A Câmara Fria virou "trava quase tudo, menos a chave". Isso é mais legível que um número.
- **A ambiguidade do plano B foi resolvida antes da 9a2**, e não no meio dela. A regra "ele tem entrada nos 6 jeitos, então o plano B
  nunca entra" é simples e evita que a 2ª arte vire "escolha a Finalização para o Ringue" (o Contragolpista iria a 80%).
- **O processo funcionou.** O QA não aceitou a faixa de teste mais larga que escondia o Clinch (BUG-2), e o Designer corrigiu no dado, sem código.

## 2. Critérios da 9a que a 9a1 toca
| # | Situação |
|---|---|
| 1 (nada muda antes) | cumpre (foto idêntica; amostra de 2.268 combinações) |
| 4 (honesto, prévia × luta) | cumpre para o Açougueiro (44/44, ±7 pontos em 600 lutas). O resto do crit. 4 (James e regionais com plano B) é da 9a2 |
| 5 (Açougueiro 30–51%, raro ≤ 20%) | cumpre, com a Canela na borda (§3) e "sem arte" 13,8% como exceção já aceita na 8b4. Maior desafio ×1,25: 10,4% |
| 21 (`run_tests`) | cumpre (60 arquivos, save de teste, guarda do save real) |
| 2, 3, 6, 7, 8, 22, 23 | são da 9a2 (2ª arte, LINHAGEM, minigame, tela, teto) |

## 3. Decisão sobre OBS-5 e OBS-6
**OBS-5 (Mão rápida, desafio ×1,25 em 10,4%): aceita, sem retoque.**
- O limite duro é o do escopo (raro ≤ 20%). Os 10% do design eram uma meta interna com folga, e 0,4 ponto acima é ruído.
- O número é igual ao da main (a 9a1 não tocou a Mão rápida). O prêmio do desafio é só visual, numa chave opcional.

**OBS-6 (Canela 29,5% com 2.500 sementes): aceita como ruído, com vigia.**
- Com 600 sementes dá 30,8%; com 400, 32%. Com 2.500 sementes, a margem de erro fica perto de 1 ponto, e 0,5 abaixo do piso está dentro dela.
- É igual à main e não é assunto desta subfase. Mexer agora (0,5 → 0,55) obrigaria a gerar de novo `fase8b4_casos.json`, o T14 e a amostra,
  só para ganhar 1 ponto.
- **Vigia (Designer):** o T14 final da 9a2 mede a Canela com 2.500 sementes. Se ficar **abaixo de 29%**, a trava da Canela vai de 0,5 para 0,55
  no `data/ronda.json`, sem código. Fora isso, não mexer.
- **Designer, só documento:** registrar no §5.1 do design os números de 2.500 sementes (Mão rápida 31,2% / 10,4%, Canela 29,5%) e as duas
  exceções aceitas (sem arte e Canela na borda).

## 4. O que desvia da visão (pequeno)
- **A prévia mente no texto para quem luta com a Finalização (OBS-3).** O número da chance está certo, mas a linha diz "ATRAPALHA" e "CADA JEITO SEU
  PESA PELA METADE", e a luta mostra o sinal de trava. Para o Clinch (×0,85), "metade" também já não é verdade. A correção já está desenhada
  (§11.3b, chave `_line_open`) e entra na 9a2. **Não bloqueia a main:** a chance é honesta, e o Ringue é opcional e fica no fim da campanha.
  Mas o dono precisa saber disso antes de testar.
- **`fase9a1-api.md` está desatualizado.** A parte "Para a 9a2" ainda diz que o plano B entra com a Finalização contra o Açougueiro (4 casos `true`).
  Isso foi revogado no reteste: são 0 casos. A 9a2 tem que ler a regra certa.

## 5. Ressalvas
| # | O que | Quem | Quando |
|---|---|---|---|
| R1 | Corrigir o "Para a 9a2" do `fase9a1-api.md`: plano B **nunca** entra contra o Açougueiro (0 casos `true`), e a regra `usa_b` olha `locks.has` do lado do plano B (§2.1) | Programador (só documento) | antes do PR |
| R2 | §5.1 do design com os números de 2.500 sementes e as exceções (§3 desta revisão). Trocar "(9a2, BUG-2)" por "(9a1, BUG-2)" na linha do Clinch | Designer (só documento) | antes do PR |
| R3 | Avisar o dono, no roteiro de teste, que a prévia da Finalização ainda diz "ATRAPALHA" (é texto, não número) | Produtor | na apresentação |

## 6. Pendências da 8b4 (P1–P7)
| # | Situação |
|---|---|
| P1 Clinch × campeão | **fechada** na 9a1 (trava 0,85, 32,9%) |
| P2, P3, P4, P5, P6 | fechadas no Polimento 2 (P2a–P2f) |
| P7 (27% "nunca até a 20ª") | continua parada até o dono jogar. A 9a1 não mexe nisso (só o Ringue mudou) |

## 7. O que a 9a2 herda
- **Regra do plano B fechada:** trava ativa do SEU lado = entrada **e** algum mult < 1; do lado do plano B = só `locks.has`. Uma função só
  (`trava_ativa`) usada pela prévia, pelo `block_kind` e pelo `usa_b`. Contra o Açougueiro e o Soberano: "ELE TRAVA OS DOIS JEITOS".
- **OBS-3 primeiro:** textos `_line_open`/`_hits_open` do Açougueiro para a Finalização, e o sinal de trava fora da luta da Finalização. Conferir
  também a linha do Clinch (×0,85 não é "metade").
- **T14 final com 2.500 sementes**, com e sem 2ª arte (os números têm que ser os mesmos), com a vigia da Canela (§3).
- **Crit. 4 completo:** James com cada estudo, regionais e brigas da noite com o plano B, prévia ±5 pontos em 1.000 lutas.
- **Teto** (crit. 8 e 23) com o sorteio de minigame e a LINHAGEM. A folga é curta: se passar, cai o sorteio (D4).
- **D5 do dono:** o crit. 6 (28%) fica aceito nesta fase e é medido de novo na 9b.
- **Aviso para a 9b (do QA):** agora qualquer trava vale na passiva inteira. Os mundiais podem travar dano ou contragolpe, mas cada trava nova
  tem que ser medida no motor real, não só na prévia.
- **Não usar a força total do Açougueiro** como alavanca. Se algo sair da faixa, mexer só na trava daquele jeito.

## 8. Roteiro de teste para o dono (≈ 10 min)
Use o save do campeão do Ringue (o mesmo da 8b4/Polimento 2, ex.: `-Campeao`) ou um save seu que já chegou ao último degrau do Ringue.
1. **Contragolpista:** escolha Boxe Contragolpista na academia e vá ao Ringue à noite. A prévia contra o Açougueiro deve mostrar uma chance
   **perto de 40–45%**, e não mais perto de 75%. Lute 3 vezes: deve ser uma luta disputada, e não um passeio.
2. **Finalização:** numa campanha com JJ Finalização, a mesma prévia deve dar **perto de 30–35%** (antes, ~15%). Na luta, o chão deve funcionar.
   **Aviso:** a prévia ainda diz "ATRAPALHA"/"METADE". É só texto e será corrigido na 9a2. O número está certo.
3. **Clinch (se tiver um save com Muay Thai):** chance perto de 30–35%.
4. **O resto não muda:** lute uma luta da liga e uma briga de beco qualquer. Tudo deve parecer igual a antes.
5. Diga: com o Contragolpista, o Açougueiro ainda parece um chefe final? Com a Finalização, dá vontade de tentar de novo?

## Resumo para o Produtor
- **9a1 aprovada; pode ir para a main** depois de R1 e R2 (só documentos). O motor agora aplica a trava na passiva inteira, e nada fora do Açougueiro mudou.
- Açougueiro na faixa: Contragolpista 78% → 45%, Finalização 15% → 33%, Clinch 27% → 33%. O P1 da 8b4 fecha.
- OBS-5 (10,4%) aceita. OBS-6 (Canela 29,5%) aceita como ruído, com vigia: se o T14 da 9a2 der < 29%, Canela 0,5 → 0,55 (Designer, só dado).
- Avise o dono: a prévia da Finalização contra o Açougueiro ainda diz "ATRAPALHA" (só texto; a 9a2 corrige). A 9a2 herda a regra do plano B já fechada, a OBS-3 e o T14 final.
