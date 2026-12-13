# Fase 10c2 — A arte do Gato Preto: O LENÇOL (escopo)

Diretor de Jogo, 2026-12-12. Branch `fase-10c2` (da main `73c6f387`, com a 10c1 e a 10c1-sons).
Base: `PROMPT.md`, `fase10-escopo.md` (P2, P7, critérios 8–10 e 20), `fase10c-conceito.md` (§1, §4, D1–D13), `fase10c1-design.md` (§6.4, §10.2),
`fase10c1-revisao.md`, `fase9a-design.md` (sistema de plano B), `fase10a/10b-design.md` (plano B vale à noite).

## 0. Objetivo e sensação
- **Objetivo:** quem venceu O Visitante ganha **a arte do Gato Preto**, a passiva **O LENÇOL**, que pode ser escolhida como **2ª arte (plano B)**.
  É a 1ª peça da noite com poder de dia, e é pequena: só entra quando alguém trava o seu jeito.
- **Sensação:** "o capuz me ensinou um truque". Quando o adversário trava o seu jeito e bate sem parar, o pano voa, cobre ele inteiro, e
  você bate livre por baixo. **Tem que ler na hora**, sem precisar do texto: viu o pano, entendeu.

## 1. O que mudou desde o conceito (o Naufrágio saiu)
O dono trocou o chefe final: o Capitão Naufrágio está guardado (`naufragio-guardado`, não volta agora) e o chefe final é **O Visitante** (BORRACHA,
já na main). Revisão do conceito item a item:

| No conceito | Agora | Por quê |
|---|---|---|
| A vela do navio vira o lençol; a arte nasce desse gesto | **A arte vem de vencer o Visitante** (`night_final.won ≥ 1`, derivado, nada gravado à parte), como a 10c1 já registrou (§10.2) | O gesto O LENÇOL já existe desde a 10b (golpe final de toda vitória da noite). A 10c2 só dá o poder. **Nenhuma cena nova** para "explicar" a arte |
| Destrave: Naufrágio vencido + nó `lin_mentor` | **Visitante vencido + nó `lin_mentor`** (o mesmo da 2ª arte). Vale para a linhagem inteira, para sempre | mesma regra, outro chefe |
| "Quem ganha a arte já venceu o Cornélio (o Naufrágio pede o Cornélio)" | **Continua valendo:** o Visitante pede o Cornélio + 1 campanha. A luta normal do Cornélio não muda para ninguém; só o **raro** pendente | — |
| "O Naufrágio é a 1ª luta com ela" (alternativa da D10) | **Perdeu o sentido.** A arte é o prêmio do chefe final (D10 aprovada) | — |
| O Naufrágio medido sem a arte | **O Visitante já foi medido sem a arte** (10c1). Agora mede-se **o desafio raro dele com a arte** (VENÇA COM METADE DA VIDA) | é a única luta do Visitante que sobra para quem tem a arte |
| D5–D9, D11, D12 (navio, maré, rio, convés, página da vela) | **Encerradas.** Trocadas pelas DN1–DN6 da 10c1, já feitas | — |
| "À noite, o vulto **sempre** tem O LENÇOL como plano B; a 2ª arte do dia não vai para a noite" | **Conflita com o jogo de hoje:** desde a 10a o plano B da 2ª arte **vale à noite** (o Boxe com 2ª arte MT ganha +8 a +18 no Visitante; o coelho do Cornélio é vencido no plano B). Trocar isso mudaria lutas que já existem. **Decisão E1** | ver §6 |
| Soberano e Açougueiro ganham entrada no tipo novo (D3) | **Continua.** Sem isso, O LENÇOL seria o único plano B contra os 2 chefes mais duros | — |
| O LENÇOL sem minigame (D4) | **Continua** | — |
| K.O. "derrubar debaixo do pano: o pano cai, sobra o adversário sentado" | **Precisa mudar** (regra "luta clara"): o K.O. não pode acontecer escondido. **Decisão E3** | foi o erro do Naufrágio (a vela cobria o K.O.) |

**Contra quem ela é medida agora:** o Visitante (só o raro), o Cornélio (só o raro), os raros pendentes do Ringue e da chave mundial, o dia inteiro
de quem tem a arte (Bento, os 3 mundiais, James preparado, regionais que travam), Soberano/Açougueiro (prova de que nada muda), critério 9 e teto.

## 2. O que entra
1. **A passiva O LENÇOL** (nome provisório [ROT]), um **7º laço** no `scripts/luta.gd`, com prévia, sinais, motivo da derrota e casos exatos:
   - a cada **N golpes que o adversário acerta** (alvo N = 4) o pano enche (4 pontinhos no HUD da passiva);
   - cheio: o pano **cobre o adversário ~1,2 s** (ele não ataca e não esquiva) e você bate livre; letreiro curto **DEBAIXO DO PANO!**;
   - o "jeito" (o que fecha a luta): abaixo de X% da vida do adversário, chance de K.O. durante a cobertura;
   - como 2ª arte: o "jeito" entra ×0,6 (×0,8 com a LINHAGEM cheia); contador e tempo coberto ficam inteiros (regra da 9a).
   - Números (N, tempo coberto, X%, chance) saem do simulador do Designer. Passiva **mais fraca que uma passiva principal**.
   - **Dados separados da lógica** (a definição da passiva vai em `data/`, como as outras).
2. **A 3ª escolha de 2ª arte** na chegada à academia: cartão **"ENSINA: O CAPUZ"** (o capuz no prego, sem rosto, nada revela o vulto). Só aparece
   com o Visitante vencido e o `lin_mentor` comprado.
3. **Regra da noite** conforme a decisão E1 (recomendo: a mesma de hoje, a 2ª arte escolhida vale de dia e de noite).
4. **Entradas no tipo novo** no Soberano e no Açougueiro (só dados): continuam "travando os dois jeitos".
5. **O aviso único** `night_final_art_notice` ("O CAPUZ APRENDEU UM JEITO" [ROT]):
   - quem vence o Visitante depois da 10c2: 1 linha a mais na janela de prêmio do FIM DA LENDA;
   - quem já tinha vencido antes: aviso 1 vez ao abrir o Esconderijo; a arte já está na fileira da academia na próxima chegada.
6. **A animação do pano** (§4): o pano voando, cobrindo o adversário, a silhueta mexendo por baixo, o pano saindo. Ícone 16×16 e 9×9, 4 pontinhos
   do HUD, letreiro DEBAIXO DO PANO! no padrão dos sinais. 1 som curto do pano (gerado por código em `tools/sfx`, como os da 10c1-sons).
7. **Remedições** (Designer, com o simulador): Visitante raro, Cornélio raro, raros pendentes do Ringue e da chave, critério 9, teto (24 jogadores,
   tudo junto), e informar o caso R1 (CENTRO vazio) sem corrigir.
8. **Save:** `career.second_art` aceita o id novo. Sem o Visitante vencido = removida com aviso (como hoje). Nada mais gravado.

## 3. O que fica de fora
| Item | Onde |
|---|---|
| O LENÇOL como **arte principal** (aparelho, sala, clique, minigame próprio) | — (só se o dono pedir; seria fase própria) |
| Minigame do capuz no Osmar | — (D4: sorteio igual ao de quem não tem 2ª arte) |
| O LENÇOL em toda luta do dia (carta na manga, alternativa B da D1) | — (recusada; fora do escopo P2) |
| Cena nova "o vulto aprende a arte" / cutscene | — (o aviso de 1 linha basta; o gesto existe desde a 10b) |
| Capitão Naufrágio | guardado, sem fase marcada |
| Torneios secretos (urso, ciborgue) medidos já com a arte | 10d (só lá) |
| Visitante como lutador extra / chefe com fases novas | 10d ou depois, se o dono quiser |
| Corrigir o R1 do teto (CENTRO vazio) | Polimento |
| P7 da 10c1 (vulto grogue ~3,5 s no K.O.) | Polimento geral |
| P6 da 10c1 (placa BREJO sob o PULAR) | próxima vez que mexerem na arena (não nesta fase) |
| Botão de som, música | tela de configurações / 13 |
| "Começar na academia" (ideia do dono) | futuro |
| Revelar quem é o vulto | 11 |

## 4. Clareza primeiro (regra "luta clara")
O pano cobrindo o adversário é **animação nova dentro da luta**. Por isso:
- **Antes do design final:** storyboard curto do **Diretor de Cutscenes** (`fase10c2-storyboard.md`), com 4 quadros: pontinhos enchendo → pano voa e
  cobre → golpes por baixo + DEBAIXO DO PANO! → pano sai (e o K.O., se houver). Dia e noite. Um adversário pequeno (regional) e um grande (Bento ou
  Visitante, 128×136). Regras de convivência com os sinais que já existem (PLANO B!, BOING!, ESCORREGOU!, JÁ VI!): **1 aviso por vez**.
- **Antes da folha inteira:** **amostra do Diretor de Arte ao dono**: o pano cobrindo 3 adversários de tamanhos diferentes, parado e em 3 quadros.
  No estilo e no capricho da arte do jogo (pixel art, dobra do pano com volume, silhueta que se reconhece por baixo).
- **O pano não pode parecer o lençol do Magno** (entrada da 10a): cor, forma ou borda diferentes. O Diretor de Arte confirma lado a lado.
- **O K.O. nunca fica escondido:** quando o adversário cai, o corpo está à vista e o letreiro de K.O. é o padrão (ver E3).
- Pouco movimento: o cenário não muda, a câmera não mexe; só o pano e o adversário.

## 5. Critérios de aceite
**Destrave e save**
1. **Nada muda antes:** sem o Visitante vencido, `foto.gd` idêntica à main; nenhuma escolha nova aparece.
2. Com o Visitante vencido **e** `lin_mentor`: o cartão "ENSINA: O CAPUZ" aparece na fileira 2ª ARTE; sem o nó, não aparece (como as outras 2ªs artes).
3. Quem já venceu antes da 10c2 recebe a arte na hora e vê o aviso **1 vez** (nunca 2, nem depois de fechar e abrir o jogo).
4. Save sujo: `second_art` = id novo sem o Visitante vencido → removida com aviso; save antigo e cópia do save do dono abrem sem erro.

**Escolha e prévia**
5. O jogador escolhe a arte em **≤ 30 s** na chegada à academia; a fileira fica alinhada com 3 ou 4 cartões (`ui_audit` 0 problemas).
6. Contra quem trava o seu jeito: a prévia mostra **"PLANO B: O LENÇOL"** em 1 linha; no Soberano e no Açougueiro, "ELE TRAVA OS DOIS JEITOS".
7. **Sem trava, a luta é igual** à de quem não tem 2ª arte (mesma semente, mesmo resultado). Soberano e Açougueiro: idênticas com e sem a arte.
8. **Prévia honesta:** em 1.000 lutas, a vitória real a ±5 pontos da prévia (Bento de dia; raro do Visitante com 500 sementes à noite).

**Clareza em movimento** (o QA grava sequências de capturas ou vídeo, no 2º monitor, e o Diretor revisa)
9. Os 4 pontinhos do pano enchem 1 por golpe que você leva, e se leem sem zoom.
10. Quando enche, o pano **cobre o adversário inteiro em ≤ 0,3 s**, de qualquer tamanho (do menor regional ao Visitante), sem pano sobrando no
    ar nem pé/cabeça de fora por erro; a silhueta mexe por baixo.
11. **No máximo 1 aviso de texto na tela** e ≥ 1,2 s entre avisos, somando DEBAIXO DO PANO! com PLANO B!, BOING!, ESCORREGOU! e JÁ VI!.
12. **K.O. inequívoco:** em 100% dos K.O.s com o pano em cena, o corpo do adversário está à vista quando o letreiro de K.O. aparece.
13. **A arte se vê:** em ≥ 90% das lutas em que o plano B O LENÇOL entra, o pano cai pelo menos 1 vez antes do fim (medido também com o jogador ×2).
14. Pergunta-régua para o dono (Produtor): "deu para entender o que o pano faz na 1ª vez que você viu?".

**Equilíbrio**
15. **Mais fraca que uma principal:** O LENÇOL com o "jeito" inteiro (×1) rende menos que a passiva principal mediana, no mesmo ponto de medida.
16. **Critério 9:** nenhuma 2ª arte é escolhida pelo robô em > 50% dos casos; O LENÇOL é a melhor em **no máximo 3 das 6 combinações**; diferença
    entre combinações no tempo até o Bento ≤ 28%, a 4/s.
17. **Raros com a arte ≤ 20%** no ponto de calibre: Visitante (VENÇA COM METADE DA VIDA), Cornélio, raros pendentes do Ringue e da chave mundial.
18. **Teto** com 24 jogadores e tudo junto ≤ 10% (hoje 8,4–8,7%); o caso R1 é medido e informado.
19. Minigames do Osmar: com O LENÇOL de 2ª arte, o sorteio é idêntico ao de quem não tem 2ª arte. A meta da 2ª passiva (7b2) não conta vitória
    no plano B.

**Qualidade**
20. Amostra do pano aprovada pelo dono antes da folha completa.
21. `tools/run_tests.ps1` verde; casos exatos do 7º laço; save de teste (nunca o save do dono); janelas em `--position 1950,40`, `--max-fps 30`.
22. `ui_audit --estados todos --estrito` com 0 problemas (academia, prévia, HUD com os pontinhos, pano em cena, aviso único); `ignore` ≤ 15.
23. Originalidade: busca por nomes conhecidos nos textos novos = 0.

## 6. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| E1 | O LENÇOL à noite | **Uma regra só:** a 2ª arte que você escolhe vale de dia **e** de noite, como hoje. Se escolher O LENÇOL, o capuz usa ele à noite também. Depois do Visitante só sobram raros na noite, então quase nada muda | (b) a do conceito: à noite O LENÇOL é **sempre** o plano B, no lugar da 2ª arte do dia. Muda lutas que já existem (Boxe+MT perde +8 a +18 no raro do Visitante; o coelho do Cornélio muda) e cria 2 regras. (c) à noite usa a melhor das duas: mais força, mais risco nos raros |
| E2 | Pano de dia | **O mesmo pano escuro** de dia e de noite (1 peça de arte, lê igual) | toalha do corner: barata, mas "jogar a toalha" é **desistir** no boxe; confunde |
| E3 | Como fecha a luta debaixo do pano | **O pano sai primeiro, o adversário cai à vista**, K.O. padrão (o "jeito" é a chance de K.O. **durante** a cobertura) | a do conceito: ele cai debaixo do pano e sobra sentado. Esconde o K.O. (o erro do Naufrágio) |
| E4 | Visitante contra O LENÇOL | **Sem trava no começo** (o pano cobre a borracha). Só se o raro dele passar de 20% por causa da arte: uma trava leve só nele, com o ESCORREGOU! que já existe ("o pano escorrega na borracha"), em vez de enfraquecer a arte em todo lugar | cortar a força da arte para todos (o 1º corte do conceito) |
| E5 | Confirmar D1, D3, D4 do conceito | **Plano B só quando travam** (D1); **Soberano e Açougueiro continuam travando tudo** (D3); **sem minigame** (D4) | — |

## 7. Riscos
| Risco | Proteção |
|---|---|
| **7º laço no motor** (a parte mais arriscada) | casos exatos, prévia honesta ±5, `foto.gd` idêntica sem a arte; o Programador faz o motor antes da tela |
| **Pano não ler** (luta confusa de novo) | storyboard antes do design final; amostra ao dono; critérios 9–14 filmados em movimento |
| Pano em adversários de tamanhos muito diferentes | a amostra já mostra 3 tamanhos; critério 10 em todos |
| Confundir com o lençol do Magno ou com o golpe final O LENÇOL (10b, que cobre o **vulto**) | pano diferente do do Magno; o golpe final cobre o vulto, a passiva cobre o **adversário**. Roteirista confere se o nome da passiva deve ser outro |
| Virar "a 2ª arte certa" (todas as combinações podem pegar) | ela depende do adversário (vale contra quem bate muito); D3; critério 16; 1º corte = força do "jeito" (×0,6 → ×0,5), 2º = N (4 → 5), nunca o destrave |
| Teto | só entra contra quem trava; medir com 24 jogadores |
| Raros pendentes ficarem fáceis | critério 17; E4 para o Visitante |
| Poucos robôs chegam ao Visitante (medida fraca no critério 9) | o Designer mede também ligando a arte à força no ponto de destrave (pior caso) e informa os dois |
| Adiantar a 10d | os torneios secretos não entram aqui; só serão medidos com a arte lá |

## 8. Ordem de trabalho
1. **Em paralelo:** Designer (simulador: números, remedições) + Diretor de Cutscenes (storyboard curto) + Diretor de Arte (amostra do pano em 3
   adversários) + Roteirista (nome final, DEBAIXO DO PANO!, aviso, linha da academia, motivo da derrota).
2. Designer fecha `fase10c2-design.md` **com o storyboard**; Produtor mostra plano + amostra ao dono e espera aprovação.
3. Programador: motor (7º laço) e dados primeiro; depois UI/UX: academia, HUD, pano, aviso (skill `alinhamento-ui`).
4. QA (com os critérios de clareza filmados) → revisão do Diretor.

## Resumo para o Produtor
- A 10c2 dá o poder da arte do Gato Preto: **O LENÇOL**, 3ª escolha de 2ª arte ("ENSINA: O CAPUZ"), que entra **só quando travam o seu jeito**.
  Vem de **vencer o Visitante** (o Naufrágio saiu; tudo do navio e da vela foi retirado do plano). Nenhuma cena nova.
- O maior cuidado é a **clareza**: storyboard curto e amostra do pano ao dono antes; o QA filma o pano cobrindo adversários grandes e pequenos, 1
  aviso por vez e o K.O. sempre à vista.
- Medir com ela: raros do Visitante, Cornélio, Ringue e chave (≤ 20%), critério 9 (no máximo 3 das 6 combinações) e teto (≤ 10%).
- Decisões do dono: **E1** (recomendo: a 2ª arte vale de dia e de noite, como hoje), **E2** (mesmo pano escuro de dia), **E3** (K.O. com o pano
  fora), **E4** (Visitante sem trava no começo) e confirmar D1/D3/D4.
