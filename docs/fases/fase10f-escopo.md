# Fase 10f — Dojo no fim da realidade (escopo)

Diretor de Jogo, 2026-12-15. Worktree `fase-10e` (a 10e2 está em andamento: a lógica do Cobrador/Credor já entrou).
Base: `PROMPT.md` §3 (tom); `docs/roadmap.md` (Fases 10, 11 e 13); `docs/visao.md` (local 6); `docs/narrativa.md` (tom do local 6);
`docs/direcao-narrativa.md` (Arcos 5 e 6); `fase10-escopo.md` (§4.6, critérios 15–17); `fase10e-escopo.md` (§3.4 e §4);
`fase10e2-design.md` (depois do dono = CAMPANHA COMPLETA, índice 22); molde de mudança: `fase9c-escopo.md`, `fase9c1-revisao.md`,
`fase9c2-design.md` e `fase9c2-revisao.md`; ideia do dono "começar mais à frente" (2026-12-07/08).
O jogo não foi rodado para este escopo. **O dono só joga no fim:** cada decisão abaixo se responde sem jogar.

## 1. Objetivo e sensação
- **Objetivo:** depois do título secreto ("RECOMPENSA: PAGA"), a escola **muda para o dojo no fim da realidade** (local 6, o último). Lá o
  treino dá o último salto, chega um gerador absurdo, os aparelhos mostram que a escola aguenta a escala, o Osmar fecha o Arco 5 e **um sinal
  diz que ainda existe alguém acima de tudo**. A árvore ganha a região **DOJO**, destino do Legado que voltou a sobrar.
- **Sensação:** na chegada, "uau, onde é que a gente veio parar?". Depois, em silêncio: "tem alguém aqui antes de mim".
- **Tom:** absurdo total, **quase poético** (`narrativa.md`): as regras do mundo dobradas, sem explicação. É sério, calmo e bonito, sem piada
  alta. O humor fica no detalhe (remendo, placa, fita adesiva na realidade). **A sala continua sendo a sala** (direção visual): o absurdo está
  em volta dela.

## 2. Divisão (F1)
| Parte | O que traz | Quem pesa mais | Fecha jogável? |
|---|---|---|---|
| **10f1 — Chegar ao dojo** | MUDAR, cenário, multiplicador, aparelhos do dojo, gerador novo, soco que racha o cenário, sinal do último desafio, fala do Osmar, menu com a vista | Diretor de Arte, Roteirista, UI/UX | sim: o jogador mora no dojo |
| **10f2 — Região DOJO** | 3–4 nós da árvore, medição do fim de campanha com o dojo, `teto` final da Fase 10, medição para o "começar mais à frente" | Designer, Programador | sim: o Legado tem destino |
- Mesmo molde da 9c1/9c2: o cenário pesa na arte, a árvore pesa nos números; um não segura o outro.
- **Paralelo:** os 3 conceitos e a amostra do dojo podem andar durante o QA da 10e2 (é a arte mais cara da fase). Os números da 10f1 só
  fecham com a 10e2 aprovada (o MUDAR depende do título).

## 3. O que entra
### 3.1 10f1 — Chegar ao dojo
**Mudança**
- Hoje, depois do dono do torneio, a campanha fica **CAMPANHA COMPLETA** (índice 22, relógio parado). Na 10f1, nesse ponto, aparece o
  cartão **MUDAR** no templo, no padrão dos locais anteriores. Requisito: dono do torneio vencido **nesta campanha** (como o cinturão de cada
  local) + dinheiro (número do Designer). Dados em `data/locations.json` (local `dojo`) e num arquivo próprio do dojo, se precisar.
- Sem o título nesta campanha, o botão não aparece. Quem já tem um save no ponto certo vê o MUDAR ao abrir a versão nova, sem aviso extra
  (o aviso "DOJO LIBERADO" já foi dado na 10e2).

**No dojo**
- **Multiplicador de treino** acima do templo (número do Designer).
- **Aparelhos em versão do dojo** (básicos + aparelho de cada arte, mesmo papel, outra cara). **"A escola reage à escala"** (Arco 5):
  reforço, rachadura e remendo nos aparelhos. Só visual. **Todos com folha própria**: nada de arte emprestada de local anterior (lição da 9c1).
- **1 gerador novo**, só no dojo, e aqui pode ser absurdo. Nome e ideia do Roteirista + Diretor de Arte (entra nos 3 conceitos). Proibido:
  sombra, eco ou cópia de si mesmo (é o Mestre), alienígena, feixe de luz ou verde (é o Visitante), gente da linhagem ou de outra época da
  escola (puxa o 1º lutador, Fase 11), alma ou brasa (é o Credor).
- O cartão do gerador novo aparece **na 1ª tela da aba EQUIPE sem rolar** enquanto tiver 0 unidades (lição R1 da 9c1).
- **Soco que racha o cenário** (`visao.md`, F6): no **golpe crítico** do clique, o vazio atrás da sala trinca e se fecha sozinho. Só visual,
  só no crítico (regra do dono: o grande fica para o crítico). Não cobre o alvo nem os números.
- **Menu principal com a vista do dojo** depois da 1ª chegada (`permanent.dojo_reached`), como foi com o templo. Antes disso, menu de sempre.

**História**
- **Fim do Arco 5:** 1 fala do Osmar na 1ª chegada (caixa de diálogo, pulável, ≤ 15 s, sem cena nova). Ele já não conta história: chegou
  aonde as histórias dele paravam.
- **Anúncio do último desafio (F4):** 1 sinal no cenário diz que existe alguém acima de tudo. **Não diz quem é** e não vira investigação:
  hover de 1 linha, nada para clicar depois, nada que mude com o tempo, nenhum nome, rosto, luva, faixa, gesto ou objeto do 1º lutador.
  Proposta em F4. O Roteirista escreve a linha; o Diretor confere antes da arte final.

**Arte (visual impactante)**
- Processo da Fase 10 (P8 aprovado): Roteirista + Diretor de Arte fazem **3 conceitos** → o dono escolhe → **amostra ao dono** (sala +
  vazio + 1 aparelho + o sinal) → só então o cenário completo. Direção recomendada em F2.
- Tem de ser **bem diferente de tudo** que veio antes (garagem, academia, centro, complexo, templo, arenas, noites, hangar, brejo). Nada de
  cenário de filme de artes marciais, de espaço sideral estrelado ou de outro jogo.
- **Fundo parado ou quase parado:** nada que dispute o olho com o clique (lição do Naufrágio). Movimento só no crítico (a rachadura).

### 3.2 10f2 — Região DOJO
- **3–4 nós**, aberta só depois da 1ª mudança para o dojo. Efeitos no padrão dos que já existem; **nenhum nó antigo muda**; nada que tire
  coisa do jogador. Destino do Legado que sobra depois do TEMPLO (~40 mil por campanha, segundo a 9c2) por mais **4–7 campanhas**.
- **Para que serve ficar no dojo (F3):** o Designer mede quanto o tempo no dojo soma ao Legado da campanha. O dojo é a **volta da vitória**:
  vale a pena ir, mas **não pode virar fazenda infinita** (relógio parado = pode ficar para sempre) nem sala morta.
- **Medição para o "começar mais à frente" (F5):** com o dojo, o Designer mede o tempo de uma campanha inteira (centro → dojo) por
  combinação. É o número que decide, no Polimento, se entra o degrau 3 (e a regra de calendário do Bento). **Só medir; nada muda.**
- `teto` final da Fase 10 com tudo junto.

## 4. Fica de fora
| Item | Onde |
|---|---|
| O 1º lutador como adversário, quem ele é, cena "Reencontro final", créditos, foto no mural | 11 |
| Qualquer luta no dojo, escada nova depois do torneio | 11 (última luta) / 12 (torre) |
| Investigar o sinal (pistas, segundo hover, objeto que muda entre campanhas) | — (nunca: direção narrativa, Arco 6) |
| Degraus "começar no complexo / templo / dojo" (F5) | 13 (balanço de várias carreiras), com regra de calendário do Bento, se a medição da 10f2 pedir |
| Cena nova (storyboard) de chegada ao dojo | — (só fala; cena só se o dono pedir) |
| Capuz / Gato Preto no dojo | — (a noite já fechou na 10c; relógio parado depois do torneio) |
| Urso, mestre, Credor ou outro lutador vencido morando no dojo | 13, se o dono pedir |
| Música e sons do dojo, configurações | 13 |
| Modo infinito, torre | 12 |
| Ressalvas antigas (R1 da 9c2, chegada irregular do JJ ao templo, folhas do templo com arte do complexo) | 13 |

## 5. Save
- v13, só campos opcionais: local `dojo`, `permanent.dojo_reached`, fala e sinal vistos, nós da região DOJO (a árvore já é genérica). Se
  precisar de v14: migração com teste.
- A cópia do save do dono abre sem erro e **sem nada novo** até ter o dono do torneio vencido na campanha.

## 6. Critérios de aceite
### 10f1
1. **Nada muda antes:** `foto.gd` de uma campanha que não vence o dono do torneio **idêntica à main**.
2. **Mudança:** com o dono vencido nesta campanha e o dinheiro, MUDAR leva ao dojo em ≤ 3 cliques; sem isso, o botão não aparece (testado
   com save no ponto certo e no errado). O MUDAR aparece em ≤ 1 min depois de fechar a janela de prêmio do dono.
3. **Chegada:** na 1ª tela do dojo ficam visíveis multiplicador, aparelhos e o cartão do gerador novo, **sem rolar**.
4. **Renda visível:** em ≤ 5 min no dojo o jogador compra o 1º gerador novo; renda/s cresce de forma visível nos 15 min seguintes; 1 clique
   ≥ 25% da renda/s; tempo morto no dojo ≤ 10 min (p90).
5. **Tudo que funciona no templo funciona no dojo:** minigames das artes, escolinha, parceiros, árvore, aposentar. Teste por item.
6. **Rachadura:** aparece em 100% dos críticos no dojo e em 0% dos cliques normais; fecha sozinha em ≤ 1 s; não cobre alvo nem número
   (`ui_audit` com estado próprio).
7. **Fala e sinal:** a fala do Osmar aparece 1 vez na 1ª chegada (≤ 15 s, pulável). O sinal está no cenário desde a chegada, com hover de
   1 linha sem corte.
8. **Sem insinuar o 1º lutador:** busca nos textos novos pelo nome dele, por bala/tiro/primeiro/"o mestre do mestre" e por nomes conhecidos
   = 0. O Diretor confere a arte do sinal contra a folha do 1º lutador (luvas, faixa, gesto, cores) antes da arte final.
9. **Arte:** 3 conceitos → dono escolhe → **amostra aprovada pelo dono** → cenário completo, no acabamento das melhores (templo, Bento,
   Credor). Aparelhos todos com folha própria do dojo.
### 10f2
10. **Quem não compra = igual:** sem os nós novos, `foto.gd` idêntica à da 10f1.
11. **Região DOJO** só depois da 1ª mudança; LINHAGEM + ELITE + TEMPLO + DOJO dão destino ao Legado por mais **4–7 campanhas** (mediana);
    nenhum nó antigo muda.
12. **Volta da vitória com fim:** ficar no dojo rende Legado a mais, mas o ganho por minuto cai de forma visível; o Designer mostra o ponto
    em que "passar o posto" vira a melhor escolha (≤ 30 min de dojo na mediana). Nenhuma forma de Legado sem limite.
13. **Medição F5 entregue:** tempo da campanha inteira com o degrau 2 (centro → dojo), mediana e p90 por combinação.
### As duas
14. **Teto:** `teto` com 24 jogadores e tudo junto (torneio, dojo, região DOJO) ≤ 10%; informar o R1 sem corrigir.
15. `tools/run_tests.ps1` verde, save de teste próprio, janelas em `--position 1950,40 --max-fps 30`, `--headless` sempre que der.
16. `ui_audit --estados todos --estrito` com **0 problemas**; `ignore` ≤ 15; estados próprios para chegada, gerador com 0 unidades,
    rachadura, hover do sinal, fala do Osmar e MUDAR.

## 7. Riscos
- **Adiantar a 11 (alto).** O sinal é a parte mais perigosa da fase: se apontar para o 1º lutador, estraga o reencontro; se for mistério
  demais, vira investigação. Proteção: 1 sinal, 1 linha, nada muda com o tempo, conferência do Diretor contra a folha do 1º lutador.
- **Dojo sem função (alto).** Depois do dono do torneio não há mais luta e o relógio para. Se o dojo não render nada, ninguém vai; se render
  sem limite, vira fazenda. Proteção: critério 12 (ganho que cai, ponto claro de passar o posto) e a região DOJO.
- **Clichê visual.** "Fim da realidade" puxa espaço estrelado, buraco negro ou dojo de filme. Proteção: 3 conceitos, amostra, direção F2.
- **Parecer o Visitante, o Mestre ou o Credor.** Os três usam efeitos fortes (feixe e verde; sombra preta; brasa e dourado). O dojo e o
  gerador não usam nenhum deles.
- **Fundo que distrai o clique.** O vazio é grande e tentador de animar. Proteção: fundo parado; movimento só na rachadura do crítico.
- **Teto.** Mais um multiplicador e um gerador no fim de uma escada já longa. Ordem de corte: gerador do dojo mais fraco → multiplicador
  menor → região DOJO com 3 nós. Não se corta: o cenário, a rachadura e o sinal.
- **Custo de arte:** cenário, aparelhos (básicos + 3 artes), gerador, rachadura, sinal, vista do menu. Ordem de corte: vista do menu reaproveita
  o cenário recortado; gerador com menos poses. **Não se corta:** cenário no acabamento da amostra e aparelhos com folha própria.
- **Campanhas longas no fim do jogo.** Cada campanha refaz garagem/centro → templo → torneio → dojo. A Fase 11 vai pedir chegar ao topo de
  novo. Proteção: medição F5 agora, decisão no Polimento.

## 8. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| F1 | Dividir a 10f | **Sim:** 10f1 (chegar ao dojo) → 10f2 (região DOJO), como na 9c | uma 10f só (maior, mais lenta para testar) |
| F2 | Direção do dojo para os 3 conceitos | **"Página em branco":** a sala de madeira da escola de pé num vazio **claro** (pérola, papel, luz sem sol), onde o chão termina em bordas que se desfazem como desenho inacabado; calmo e muito diferente de tudo. Os outros 2 conceitos: **"Ilha dos lugares"** (a sala montada com pedaços dos 5 locais da escola flutuando juntos) e **"Horizonte dobrado"** (céu e chão trocados, a sala de cabeça para cima no meio) | vazio escuro com estrelas (clichê, perto do Visitante) |
| F3 | Para que serve ficar no dojo | **Volta da vitória:** treino e escolinha rendem Legado a mais por um tempo, com ganho que cai até ficar claro que é hora de passar o posto | (a) só cenário e região, sem ganho (ninguém vai); (b) ganho sem limite (fazenda, anti-ritmo) |
| F4 | O sinal do último desafio | **Um lugar de treino vazio**, gasto e com marcas recentes, que nunca tem ninguém. Hover: algo como "Alguém treina aqui. Chega sempre antes." Na Fase 11 o jogador entende de quem era | (b) placa de campeões com o nome do topo coberto (puxa "quem é?", vira investigação); (c) um nome riscado (soa como vingança, e o Arco 6 não é vingança) |
| F5 | "Começar mais à frente" (degrau 3 em diante) | **Não entra na 10f.** Os degraus 1 e 2 (academia e centro) já existem desde a 9c2. O degrau 3 foi medido como armadilha (chega ao Bento cedo demais) e só funciona com regra nova de calendário. Na 10f2 o Designer só **mede** a campanha inteira com o dojo; a decisão vai para o **Polimento (13)**, no balanço de várias carreiras | entrar na 10f2 com o degrau 3 e a regra de calendário do Bento (fase maior, mexe no começo de toda campanha) |
| F6 | Soco que racha o cenário | **Sim, só no golpe crítico**, a rachadura fecha em ≤ 1 s, só no dojo | em todo clique (cansa e esconde o número) / não fazer (perde a imagem que a visão promete para o local 6) |

## Resumo para o Produtor
- A 10f fecha a Fase 10: depois do título "RECOMPENSA: PAGA", a escola muda para o **dojo no fim da realidade**, o último local. Proponho
  dividir em **10f1** (mudança, cenário, gerador absurdo, aparelhos remendados, rachadura no crítico, fala do Osmar, sinal) e **10f2**
  (região DOJO da árvore e medições).
- O último desafio é só um **sinal**: um lugar de treino vazio com marcas recentes, 1 linha, sem nome nem pista. Nada da Fase 11.
- Arte: 3 conceitos → o dono escolhe → amostra → cenário completo. Recomendo o **"Página em branco"** (vazio claro, bordas de desenho inacabado).
- O "começar mais à frente" já tem academia e centro (9c2). O próximo degrau precisa de regra nova de calendário: recomendo **só medir agora e
  decidir no Polimento (13)**.
- 6 decisões para o dono (F1–F6), cada uma com a recomendação; as mais importantes são **F2** (cara do dojo), **F3** (para que serve ficar lá) e **F4** (o sinal).

## Decisões do dono sobre o escopo da 10f (2026-12-15)
- **F1, F3, F4, F5 e F6 aprovadas** como recomendado pelo Diretor.
- **F2:** o dono escolhe o conceito do dojo vendo os 3 mockups.
- **F2 decidida pelo dono (2026-12-15):** conceito **A, "Página em branco"**. Próximo: amostra caprichada antes do cenário final.
- **Amostra do dojo aprovada pelo dono (2026-12-15)** (fase10f_dojo_amostra.png): seguir para o cenário final sem redesenhar; só acabamento (R da escola, animação dos aparelhos e do compasso).

## Decisões do dono sobre o design da 10f1 (2026-12-15)
- **D1–D7 da 10f1 aprovadas** como recomendado: treino x32; MUDAR $1.000.000; volta da vitória com teto de 75%, meia-vida de 5 min e aviso aos 10 min; O COMPASSO com 4 reforços; aparelhos só visuais; relógio só com o jogo aberto; som do rasgo na fase 13.
