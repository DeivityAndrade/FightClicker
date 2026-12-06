# Fase 9 — Topo do mundo: escopo

Diretor de Jogo, 2026-12-06. Base: `PROMPT.md` §3, §5.6, §5.7, §5.8 e §5.9; `docs/roadmap.md` (Fase 9, Arco 5); `docs/visao.md` (local 5);
`docs/direcao-narrativa.md` (Arco 5); `fase8b-escopo.md`; as revisões `fase8b1`–`fase8b4` (P1–P7); `polimento2ab-revisao.md` §2;
o fechamento do Polimento 2 em `polimento2f-revisao.md`; `ronda2-ideias.md` (capítulo mundial). O jogo não foi rodado.

## 1. Objetivo e sensação
- **Objetivo:** a escola chega ao topo do mundo. O discípulo aprende uma **segunda arte com a própria linhagem**, sai do complexo para a
  **liga mundial**, vence um **campeão mundial** que não é o James e abre o **templo na montanha** (local 5). As **histórias do Osmar**
  começam a se confirmar (Arco 5). À noite, o Gato Preto enfrenta **vilões de nível mundial**.
- **Sensação:** "travaram o meu jeito? Eu tenho outro, que o meu mentor me ensinou." E depois: "o velho não estava mentindo."
- **Tom:** o mundial é o meio do caminho para o absurdo. O dia ainda é esporte (estádio, mundo todo assistindo), mas o campeão já parece
  saído de uma história de bar. O absurdo pleno (urso, ciborgue, dojo no fim da realidade) é a Fase 10.

## 2. Divisão em subfases (ordem recomendada)
| Parte | O que traz | Depende de |
|---|---|---|
| **9a — Segunda arte (plano B)** | 2ª arte ensinada por um mentor da linhagem, região LINHAGEM na árvore (destino do Legado), remedida das travas do Açougueiro, minigame com 2 artes | Polimento 2 (feito) |
| **9b — Liga mundial** | liga saindo do complexo, arena mundial, adversários mundiais, campeão mundial próprio, cinturão mundial, 1ª semente do Arco 5 | 9a aprovada |
| **9c — Templo na montanha** | local 5, gerador novo, região TEMPLO, histórias do velho confirmadas no cenário | 9b (cinturão mundial) |
| **9d — Gato Preto mundial: a chave** | destrave, arena da noite mundial, 2 vilões mundiais, prêmio novo (páginas de quadrinho) | 9b (cinturão mundial) |
| **9e — Gato Preto mundial: o chefe** | supervilão mundial, troféus, título, marco no menu | 9d |
| **CFG — Configurações (à parte)** | som liga/desliga e volume geral, barra de espaço nos minigames | nada; em paralelo à 9a (decisão D7) |

**Por que a 2ª arte vem antes da liga mundial (e não depois, como diz o roadmap):**
- A liga mundial precisa ser calibrada **já com a 2ª arte no jogo**. Se a 2ª arte vier depois, a liga é medida duas vezes.
- O jogo de hoje **já trava o jeito do jogador** (regionais com trava, James que estuda a escola, Câmara Fria do Açougueiro). A 2ª arte
  nasce como resposta a isso e é útil no mesmo dia, sem esperar conteúdo novo.
- Resolve o **Legado que sobra** depois da ELITE (D2 da 8b2) logo na 1ª subfase.
- Combina com o PROMPT §5.7 ("com o prestígio é possível desbloquear uma segunda arte") e com a direção narrativa ("a escola guarda o
  que aprendeu"): quem ensina a 2ª arte é **um mentor que já lutou com ela**.
- 9c e 9d só dependem do cinturão mundial. Podem andar em paralelo (cenário x elenco, artistas diferentes), cada uma com aprovação própria.

## 3. O que entra
### 3.1 9a — Segunda arte (plano B)
- **Como funciona (proposta, D2):** na chegada à academia, o discípulo escolhe a arte principal e a passiva, como hoje, e **pode** escolher
  uma 2ª arte. Na luta, a passiva principal vale como hoje. **Quando o adversário trava o seu jeito**, entra a passiva da 2ª arte
  (passiva 1 dela, mais fraca: número do Designer). A prévia diz em 1 linha: "PLANO B: CANELA".
  - Sem conta nova no motor além de "trava ativa → usa a passiva da 2ª arte". Golpes da 2ª arte só nessa hora (os de `moves.json`).
  - A regra de clique, o aparelho assinatura e a sala continuam os da arte principal.
- **Destrave (D3):** só com o **cinturão nacional** na linhagem. A 2ª arte é comprada com **Legado** na região nova **LINHAGEM** da árvore
  (3–4 nós, nenhum nó antigo muda). Só dá para escolher como 2ª arte uma arte que **algum mentor da escola já lutou**; o mural mostra
  quem ensina. 1 fala desse mentor na 1ª vez (caixa de diálogo, pulável, ≤ 15 s, sem cena nova).
- **Minigame com 2 artes (D4):** a vaga do Osmar continua a mesma (mesmos convites por hora, mesmo AQUECIDO). Na metade "da arte",
  sorteia entre o minigame da arte principal e o da 2ª. Quem não tem 2ª arte joga **exatamente** a main.
- **Acertos herdados que entram aqui:**
  - **Travas do Açougueiro:** remedir todas as combinações com o **vetor próprio** de cada uma (com e sem 2ª arte). Corrigir
    **Contragolpista 76%** e **Finalização 15%** para a faixa 30–51% de quem acabou de chegar. Alavanca: travas por jeito no
    `data/ronda.json`; **nunca** a força total dele (mexe em todas).
  - **Travas do James e dos regionais:** remedir a prévia honesta e a saída (existe 1 tática ≥ 50%) com o plano B.
  - **Legado que sobra (~37 mil depois da ELITE):** a região LINHAGEM é o destino. Meta: fechar em 4–7 campanhas, como a ELITE.
  - **P7** (27% "nunca até a 20ª"): continua parado até o dono jogar. Só remedir se a 2ª arte mexer nele.

### 3.2 9b — Liga mundial
- **Onde abre:** no complexo, com o cinturão nacional, abre a liga mundial com data no calendário (regra da 5.3). Some o
  "no complexo não há luta nova". **Nada muda antes da mudança para o complexo.**
- **Tamanho (proposta):** 4 lutas, como a nacional: 3 mundiais com passiva própria (cada uma trava um jeito diferente, para o plano B
  importar) e o **campeão mundial**, personagem próprio, com passiva e "momento" visual que não mexe na luta.
- **Campeão mundial (D5):** saído das **histórias do Osmar** (um nome que ele já contou como lenda). O Osmar reconhece na prévia:
  1 fala, a 1ª semente do Arco 5. **Amostra de arte ao dono antes do elenco**, como no Apagão e no Açougueiro.
- **Arena mundial:** degrau acima da nacional (estádio aberto, transmissão mundial, bandeiras inventadas). Nome com o Roteirista.
  O telão da nacional pode ser reaproveitado maior; nada de arena da Fase 10.
- **James:** fica fora da liga mundial. No máximo 1 fala de torcida dele na prévia do campeão (respeito, sem virar parceiro).
- **Fim:** cinturão mundial com "TEMPLO NA MONTANHA LIBERADO" (a mudança chega na 9c).
- **Vigia herdada (8b2):** a liga é calibrada com a Comissão técnica cheia. Se ficar fácil, o 1º corte é reforço ×2 → ×1,5, não o preço.

### 3.3 9c — Templo na montanha (local 5)
- **Mudança:** cinturão mundial + dinheiro levam ao MUDAR, no padrão do centro e do complexo (dados em arquivo próprio). Cenário,
  multiplicador, aparelhos em versão nova e **1 gerador novo** só dali.
- **Região TEMPLO** na árvore (3–4 nós), só depois da 1ª mudança. Segundo destino do Legado, para a árvore não acabar.
- **Arco 5 — As histórias do velho:** no templo, **objetos que batem com histórias do Osmar** (narrativa ambiental: uma foto, uma marca na
  pedra, um objeto que ele descreveu). Hover com 1 linha. Chegada com 1 fala do Osmar, sem cena.
- Sem luta nova no templo (os torneios secretos são a Fase 10).
- **Originalidade:** templo próprio da escola, nada de cenário de filme de kung fu. Direção com o Diretor de Arte.

### 3.4 9d e 9e — Gato Preto mundial
- **Formato:** o do Ringue da Lua (chave curta, 2 vilões na 9d, chefe na 9e). Todas as regras da Ronda continuam: opcional, relógio
  parado, 1 capuz = 1 noite, sorteio próprio, atributos crus, perder só gasta o capuz, vulto sem rosto, nada diz quem é o vulto.
- **Destrave:** cinturão mundial na linhagem + Ringue fechado (campeão do Ringue vencido) + 1 nível de lenda acima, se o Designer achar
  preciso. O Esconderijo mostra o que falta, uma coisa por vez.
- **Onde (D6):** a regra da 8b2 diz que o capuz não aparece no complexo. Proposta: o capuz **volta no complexo só para a chave mundial**
  (os vilões são calibrados para quem está lá). O Ringue continua fechado no complexo.
- **Vilões:** "mais fantasiosos", nível mundial, mas **sem** o absurdo da Fase 10 (urso e ciborgue ficam lá). Originais, sem nada de quadrinho
  ou filme existente. Amostra ao dono antes do chefe.
- **Prêmios (só visual e lore):** ficha no Dossiê, troféus normal e raro, título da imprensa, marco no menu e um prêmio novo:
  **páginas de quadrinho** que contam a lenda pelo olhar da cidade (1 por vilão).

### 3.5 CFG — Configurações (recomendação do Diretor)
- **Recomendo fazer agora, pequena e à parte**, pelo UI/UX e pelo Programador, enquanto o Designer trabalha na 9a. É qualidade de vida
  pedida pelo dono duas vezes, não mexe em número e não atropela ninguém.
- **Entra:** som liga/desliga e volume geral (já existe a tela OPÇÕES e `user://opcoes.cfg`); **barra de espaço** valendo como o botão
  do mouse nos minigames (Choque, Demonstração, Na Medida, Aparador, Pegada) e no clique da sala.
- **Cuidado:** segurar a tecla não pode virar "martelar" (repetição do teclado ignorada); a Pegada usa "segurar" de verdade. Os robôs
  anti-afobado de cada minigame rodam de novo com a tecla.
- **Fica de fora:** volume por canal, remapear todas as teclas, acessibilidade ampla (tamanho de fonte, cores) → Fase 13.

## 4. Fica de fora
| Item | Fase |
|---|---|
| Torneios secretos, dojo no fim da realidade (local 6), urso, ciborgue, mestres impossíveis | 10 |
| Arte marcial do Gato Preto, golpe "da noite", aliado/informante da rua | 10 |
| Música da noite, sons novos, volume por canal | 13 |
| Revelar quem é o vulto; o 1º lutador como último adversário | 11 |
| 3ª arte ao mesmo tempo, 4ª arte, híbrido com nome e golpe próprio de MMA | — (só se o dono pedir; uma 4ª arte ganharia verbo próprio) |
| Aparelho da 2ª arte na sala, regra de clique da 2ª arte | — (a 2ª arte é só plano B de luta) |
| Golpes novos nas artes, posições novas de chão | só se a 9a pedir, no Polimento |
| James como parceiro de treino | — (só se o dono pedir) |
| Prêmio de poder do Gato Preto | — (continua só visual e lore) |
| Offline, conquistas, Steam | 13 / 14 |

## 5. Save
- Campos opcionais na v13, se couber: 2ª arte da carreira, mentor que ensinou, região LINHAGEM e TEMPLO, degrau da liga mundial, cinturão
  mundial, local `temple`, chave mundial, prêmios e falas vistas. Se precisar de v14, migração com teste.
- A cópia do save do dono abre sem erro e sem nada novo até o cinturão nacional na linhagem.

## 6. Critérios de aceite
### 9a
1. **Nada muda antes:** sem cinturão nacional na linhagem, a foto (`foto.gd`) é idêntica à da main. Com o cinturão e sem comprar a 2ª arte,
   também.
2. **Em ≤ 2 minutos** depois de abrir a árvore com Legado suficiente, o jogador compra a 2ª arte; na chegada à academia seguinte escolhe
   as duas em ≤ 30 s; só aparecem artes que algum mentor já lutou.
3. **Plano B legível:** contra um adversário que trava o jeito principal, a prévia mostra "PLANO B: …" em 1 linha e a luta mostra os golpes
   da 2ª arte. Sem trava, a luta é igual à de quem não tem 2ª arte (mesma semente, mesmo resultado).
4. **Honesto e nunca imbatível:** para cada adversário com trava e cada combinação, existe 1 tática ≥ 50% no treino mediano do degrau;
   em 1.000 lutas, a vitória real fica a ±5 pontos da prévia.
5. **Açougueiro:** com o vetor próprio, **toda** combinação (incluindo Contragolpista e Finalização sem 2ª arte) fica em 30–51% para quem
   acabou de chegar; o raro ≤ 20% por tentativa. Teste T14 refeito.
6. **Equilíbrio:** a diferença entre as combinações fica ≤ 15% (mediana) no tempo até o campeão nacional; nenhuma 2ª arte é "a certa"
   (nenhuma é escolhida pelo robô em mais de 50% dos casos).
7. **Legado:** a região LINHAGEM fecha em 4–7 campanhas; nenhum nó antigo muda.
8. **Minigame:** convites por hora iguais à main; quem não tem 2ª arte = `foto.gd` idêntica; nunca 3 iguais seguidos; `teto` ≤ 10%
   (folga atual 1,6 ponto; se passar, cai o sorteio e fica só o minigame da arte principal).
### 9b
9. **Nada muda antes da mudança para o complexo** (foto igual). No complexo com o cinturão nacional, aparece a data da 1ª luta mundial.
10. **Ritmo:** 1º cinturão mundial **2–4 campanhas depois do 1º nacional** (mediana); lutas de 8 a 20 s; tempo morto ≤ 10 min contando a liga;
    1 clique ≥ 25% da renda/s no fim; combinações a ≤ 15%.
11. **Honesto e nunca imbatível:** mesmo critério 4, para os 4 mundiais.
12. **Campeão mundial:** o dono aprova a amostra; o Osmar o reconhece em 1 fala; o "momento" não muda a luta (mesma semente, mesmo resultado).
### 9c
13. Com o cinturão mundial e o dinheiro, MUDAR leva ao templo, com multiplicador, aparelhos e gerador novo visíveis; sem o cinturão, o botão
    não aparece; tempo morto no templo ≤ 10 min.
14. Região TEMPLO só depois da 1ª mudança; com LINHAGEM + TEMPLO, o Legado tem destino por mais 4–7 campanhas.
15. **Arco 5:** pelo menos 3 objetos do templo batem com falas do Osmar que o jogador já pode ter ouvido; cada um com hover de 1 linha.
### 9d e 9e
16. **Quem não usa o capuz = igual** (foto idêntica) e **quem vai à chave = quem só faz SUSTO** (mesmos dias, treino, dinheiro, FAMA,
    Legado, liga, `rng`).
17. Destrave testado com save no ponto certo e no errado; o chefe tem 30–50% na prévia para quem acabou de chegar; o raro ≤ 20%.
18. **Perder é pequeno:** não encerra carreira, não mexe em Legado, FAMA, dias nem AQUECIDO, não volta degrau.
19. **Tom e originalidade:** busca por nomes de heróis e vilões de quadrinho = 0; nenhuma fala diz quem é o vulto; o dono aprova a amostra
    do chefe.
### CFG
20. Som desligado persiste depois de fechar e abrir o jogo; barra de espaço faz em cada minigame o mesmo que o botão do mouse; segurar a
    tecla não conta como cliques repetidos; robôs anti-afobado iguais com tecla e com mouse.
### Todas
21. `tools/run_tests.ps1` verde, com save de teste, janelas em `--position 1950,40`, `--headless` sempre que der.
22. `ui_audit --estados todos --estrito` com **0 problemas**; placar de `ignore` ≤ 15 (hoje 12).
23. `teto` com 24 jogadores e tudo junto ≤ 10% em cada subfase.

## 7. Riscos
- **2ª arte esvaziar as travas:** se o plano B for forte, James, regionais e Açougueiro deixam de ser desafio. Proteção: plano B mais fraco
  que a passiva principal (Designer) e critérios 4–5.
- **Combinações demais:** 6 hoje, até 18 com 2ª arte (3 artes × 2 passivas × 2 outras artes, contando só a passiva 1 da 2ª). O robô mede
  todas; se ficar caro, o plano B usa só a passiva 1 da 2ª arte (já é a proposta).
- **Teto com folga curta (1,6 ponto):** o sorteio de minigame com 2 artes e a região LINHAGEM mexem nele. Se passar, primeiro cai o sorteio
  (D4), depois encolhe a LINHAGEM.
- **Mundial fácil demais com a Comissão cheia:** corte já combinado (reforço ×2 → ×1,5).
- **Custo de arte:** 9b (arena + 3 lutadores + campeão) e 9e (chefe) são caras. Ordem de corte: pose de assinatura vira quadro parado;
  lutadores no rig comum; público reaproveitado. Não se corta: arena mundial, rosto e "momento" do campeão mundial.
- **Adiantar a 10:** nada de torneio secreto, urso, ciborgue ou luta no templo. O templo fica com a campanha completa.

## 8. Decisões para o dono
| # | Pergunta | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Ordem das subfases | **9a 2ª arte → 9b liga mundial → 9c templo / 9d–9e Gato Preto** | a do roadmap: liga primeiro e a 2ª arte só depois do cinturão mundial (a liga é medida duas vezes e o Legado sobra mais tempo) |
| D2 | Como a 2ª arte funciona | **Plano B:** quando o adversário trava o seu jeito, entra o jeito da 2ª arte, mais fraco | a 2ª arte só melhora o treino (clique e aparelho dela), sem mexer na luta: mais barato, menos "MMA" |
| D3 | Como se libera | **Com Legado, depois do cinturão nacional, ensinada por um mentor da escola que já lutou aquela arte** | libera só com o cinturão mundial, no templo (chega tarde: quase não há luta para usar) |
| D4 | Minigame com 2 artes | **Mesma vaga, sorteia entre os 2 minigames das artes**; se o teto passar de 10%, fica só o da principal | só o minigame da arte principal, sempre |
| D5 | Quem é o campeão mundial | **Uma lenda das histórias do Osmar**, meio absurdo, abre o Arco 5 (amostra de arte antes) | um astro do esporte, pé no chão, e o absurdo só na Fase 10 |
| D6 | Gato Preto mundial | **2 subfases como o Ringue (chave + chefe), capuz volta no complexo só para isso, prêmio novo = páginas de quadrinho; aliado vai para a 10 e música para a 13** | 1 subfase só com o chefe, sem chave |
| D7 | Tela de configurações | **Agora, pequena, à parte: som liga/desliga, volume geral e barra de espaço nos minigames** | esperar a Fase 13 (Polimento) |

## Resumo para o Produtor
- A Fase 9 vira 5 subfases + 1 item à parte: **9a 2ª arte** (plano B quando travam o seu jeito, ensinada por um mentor, paga com o Legado
  que sobra), **9b liga mundial** (campeão próprio, saído das histórias do Osmar), **9c templo**, **9d/9e Gato Preto mundial**.
- Os acertos herdados entram na 9a: travas do Açougueiro remedidas (Contragolpista 76% e Finalização 15% para 30–51%), Legado que sobra
  vai para a região LINHAGEM, minigame com 2 artes sem passar do teto.
- Recomendo fazer a **tela de configurações agora**, pequena (som, volume, barra de espaço), em paralelo à 9a.
- 7 decisões para o dono (D1–D7), cada uma com recomendação e alternativa.

## Decisões do dono (2026-12-06)
- D1 ordem: 9a 2ª arte → 9b liga mundial → 9c templo e 9d/9e Gato Preto mundial em paralelo (recomendado).
- D2 2ª arte = **plano B na luta** (recomendado).
- D3 libera com Legado depois do cinturão nacional, ensinada por um mentor (recomendado).
- D4 minigame com 2 artes sorteia entre as duas; se passar do teto, só o da principal (recomendado).
- D5 campeão mundial = **lenda das histórias do Osmar** (recomendado); amostra de arte antes do elenco.
- D6 Gato Preto mundial em 2 subfases (recomendado).
- D7 **tela de configurações espera a Fase 13** (o dono escolheu a alternativa). O item CFG sai da Fase 9.
