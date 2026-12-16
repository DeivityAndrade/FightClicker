# Fase 10e2 — O dono do torneio (O COBRADOR / O CREDOR): revisão do Diretor

Diretor de Jogo, 2026-12-16. Worktree `fase-10e`, HEAD `ca78a529` (fio da alma refeito depois do reteste).
Base: `fase10e-escopo.md` (com as decisões do dono), `fase10e2-design.md`, `fase10e2-textos.md`, `fase10e2-qa.md` (relatório + reteste).
Capturas olhadas: `scratchpad\q5\` (c001, c093, c095, c097 na ida; c118, c120 na volta), `scratchpad\a2\f10e2_troca_nome.png`,
`scratchpad\a6\f10e2_cartaz_vigia.png`. Código: só conferi por grep que o B3 está no `textos.gd` (linhas 386-387 e 452).

## Veredito: APROVADA COM RESSALVAS
A luta bate com a visão: um duelo ao pôr do sol que vira luta contra o diabo da história, 1 regra por fase, troca à vista e nada sai da
luta. Os 4 bugs do QA foram fechados. B2, B3 e B4 foram fechados no reteste, e o B1 agora lê nas capturas em tamanho normal. As ressalvas
são de acabamento e de equilíbrio, nenhuma bloqueia, e vão para o Polimento (13).

## Réguas do dono
| Régua | Situação | Por quê |
|---|---|---|
| **Luta clara** | OK | Saque: aviso 1,0 s (espora em S e S+0,5, pose, "BATA ANTES DELE!" na 1ª vez); corte com "DUELO CORTADO!". Troca medida em 3,00 s / 1,00 s, pulável: cai, chapéu rola, pistola derrete, barra enche, nome e retrato trocam, letreiro "2ª FASE: O CREDOR". A derrota diz a fase e quem venceu. Alma: relicário certo (B2) e o fio agora se vê (abaixo) |
| **Visual impactante** | OK | Hangar com sol baixo e dirigível, plateia cheia, a camada passa de sol a brasa na fase 2. O CREDOR é grande, de chifres, sobretudo virando couro, brasa nas costuras: imponente e lê na hora, com silhueta bem diferente do Cobrador |
| **Sem tiro e sem sangue** | OK | 0 moves de pistola em 2.520 lutas; a pistola só fica na mesa e derrete; o som do saque é um soco (ZCR de soco, não de tiro); 0 palavras proibidas nas 46 chaves; vermelho só como brasa |
| **Nada de John ou Visitante** | OK | Sem bala, mira, cinto de balas nem gesto de 2 toques no chapéu; nenhuma fala sobre "o primeiro". A alma vai na horizontal, curta, dourada, do peito ao cinto: nada de feixe de cima, verde ou esticar |

## O fio da alma (B1) depois do refazer
- **Ida (c093-c097):** em c097 a linha creme vai do peito do discípulo até o relicário, com a faísca na ponta, sem número de dano em
  cima. Em tamanho normal ela se vê sem lupa. Em movimento (0,6 s, crescendo) lê como "saiu dele e foi para o cinto".
- **Volta (c118-c120):** a mesma linha no sentido contrário, do relicário até o discípulo. Lê.
- Ainda é **fina** ao lado do corpo enorme do Credor, e o texto "BATA! ELA VOLTA!" passa perto. Não bloqueia: o relicário, o texto e as
  2 barras contam a mesma história. Engrossar 1 px ou dar um pulso no relicário fica para o Polimento.

## O que ficou bom
- A amarração do roteiro: ficha com verso, cartaz PROCURA-SE com o rosto do discípulo ("VIVO. A ALMA SE ACERTA NO RINGUE."), "O
  ORGANIZADOR / PROFISSÃO: COBRANÇA" antes da 1ª vitória, "RECOMPENSA: PAGA", "ALMA DEVOLVIDA: REGULAMENTO". Humor seco no tom do Arco 5.
- A pistola como relógio da transformação: à vista a luta toda, derrete na troca. É a melhor ideia da fase e está na tela.
- Anti-incremental respeitado: no máximo 2 almas, cura de até 12%, nada sai da luta, a alma nunca é salva.
- Só o aviso do dojo: nada do 10f vazou (os textos da 10f1 saíram do branch).
- Testes: `run_tests` verde, `ui_audit` com 0 problemas (ignore 3-4), save real intacto, regressões do urso, da PRENSA e do Vigia limpas.

## O que desvia (pequeno) e decisão sobre os riscos
| Risco | Decisão | Motivo |
|---|---|---|
| **JJ Finalização com penhasco** (73% no ponto mediano, 15% com 15% menos força; Defensivo 18%; lutas de 22-30 s, até 38 s) | **Polimento (13)**, junto com a chegada irregular do JJ ao templo (D3) | Cabe na guarda de 6 campanhas (D12 aprovado pelo dono), e a prévia mostra a chance real. Mas o "sem tática de salvação" vai contra o critério 5 no espírito. No Polimento: medir o JJ inteiro (chegada + Vigia + dono) e, se ainda for íngreme, aplicar a saída já desenhada (demônio com 10% menos resistência). Não mexer agora para não rodar de novo a fase |
| **O LENÇOL nunca aparece contra o dono** | **Aceito, sem mudança.** Registro no Polimento só para tirar o teste ou o estado do `ui_audit`, se confundir | É a regra (o dono não trava nada, E6). O brilho por cima do pano existe e está testado; no jogo real o jogador o vê no Vigia. Não é defeito. A brasa sobre o pano preto ser fraca só importa se um dia o pano aparecer: fica anotado |
| **Pose da mão no coldre ambígua** (parece alcançar com as 2 mãos) | **Polimento (13)**, Artista de Personagens | O sinal lê pelo conjunto (espora em 2 tempos, aba baixa, base larga, texto na 1ª vez, tirinha da prévia). Em c001 dá para ver que ele vai fazer algo forte, mas não que é "saque". Pedido: 1 mão baixa ao lado do quadril, dedos abertos, e a outra recolhida, sem mudar o resto da folha aprovada (regra "aprovado não mexe": só esse quadro de aviso) |
| **`pct` do simulador devolve o máximo e chama de p90** | **Polimento (13)**, Designer/Programador, só a ferramenta | Não muda o jogo nem os números aprovados: as guardas foram checadas contra um valor **mais alto** que o p90, então ficaram do lado seguro. Corrigir a função ou o rótulo e anotar no doc de medição que os p90 da 10e2 são máximos |

## Lista para a fase 13 (Polimento) vinda da 10e2
1. Fio da alma: +1 px ou halo mais forte e um pulso curto no relicário quando a alma chega ou sai; afastar do texto "BATA! ELA VOLTA!".
2. Pose de aviso do saque mais clara (só o quadro de aviso).
3. JJ Finalização: medir o caminho inteiro até o título e, se o penhasco seguir, aplicar a alternativa do D12. Junto com o D3.
4. `pct` do simulador: corrigir a função ou o rótulo.
5. Sons (ouvido do dono): `dono_soul_back` com envelope invertido, estalo no fim de `dono_soul_take`, sinais (`spur`, `soul_warn`) 16 dB
   abaixo dos golpes.
6. Tirinha da prévia: rótulo embaixo de cada quadro e o fio desenhado no 4º.
7. Alma que volta em < 0,3 s: ida e volta viram um piscar só. Talvez segurar a volta até o fim do fio de ida.
8. O LENÇOL contra o dono: só registro, nada a fazer a menos que o dono peça.

## Antes de mostrar ao dono
- Rodar de novo `run_tests` e o `ui_audit --estrito` dos estados `f10e2_*` no HEAD `ca78a529` (o fio mudou depois do reteste do QA).
- Uma captura da janela de derrota na fase 2 para fechar o B3 com foto ("O CREDOR VENCEU..." e a dica da alma). O código está certo, mas
  o QA não repetiu a captura.

## Resumo para o Produtor
- **10e2 aprovada com ressalvas.** A luta com O COBRADOR / O CREDOR bate com a visão: duelo ao pôr do sol, a pistola na mesa que derrete,
  o demônio imponente, troca clara em 3 s, nada sai da luta.
- As réguas do dono passam: luta clara, visual forte, sem tiro e sem sangue, nada de John nem de Visitante. O fio da alma agora se vê,
  do peito ao relicário e de volta.
- Para o Polimento (13): penhasco do JJ Finalização (com o D3), pose do aviso do saque, fio um pouco mais grosso, rótulo do `pct` do
  simulador, sons finos. O LENÇOL contra o dono fica só registrado (é a regra).
- Antes de integrar: `run_tests` e `ui_audit` no HEAD atual, mais 1 captura da derrota na fase 2.
