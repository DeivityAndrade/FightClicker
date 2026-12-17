# Fase 12 — Pós-jogo (escopo)

Diretor de Jogo, 2026-12-17. Worktree `fase-12` (main `f995a094`, Fase 11 inteira).
Li: `PROMPT.md`; `docs/direcao-narrativa.md` (§2, §8, §10, §12); `docs/roadmap.md` (Fases 12–14); `fase11-escopo.md` (§5, o que manda para
a 12); `fase11a-revisao.md`; `fase11b-revisao.md`; `docs/estado-atual.md`; `docs/codigo/mapa.md` (só o mapa); `fase10f2-design.md` (região DOJO).
O jogo não foi rodado para este escopo. O dono só testa no fim.

## 1. Em uma frase
Depois dos créditos, a escola ganha **para onde ir**: uma escada que não acaba no dojo, com um recorde que é da escola, e torres de
combates de 5 andares com o elenco que o jogador já conhece. O Legado que sobra volta a ter destino.

**Sensação:** "agora é até onde a escola aguenta". Cada discípulo novo quer passar o recorde do anterior. Na torre, a pergunta é
"aguento 5 seguidas sem treinar no meio?". Vontade de mostrar a prateleira cheia.
**Tom:** o absurdo continua, mas com graça e sem peso. A história já fechou. Aqui não há drama novo nem vilão novo.

## 2. O que já existe e não muda (aprovado não muda)
- História inteira, cenas, John (jovem e mais velho), foto, créditos, cartaz do menu, revanche do John no dojo (sem prêmio).
- Elenco, arenas, artes de todos os adversários. A torre e o infinito **reaproveitam** essa arte. Nada aprovado é redesenhado.
- Motor de luta, táticas, prévia honesta, derrota com "quanto faltou" e um motivo. A árvore e as regiões já fechadas não mudam de número.
- **Nada muda antes do fim:** quem não tem o marco `cena_vitoria_final` joga exatamente a main (`foto.gd` idêntica).

## 3. Divisão em subfases (D1)
| Parte | O que traz | Quem pesa mais | Fecha jogável? |
|---|---|---|---|
| **12a — A escada sem fim** | modo infinito no dojo, recorde da escola, destino do Legado que sobra | Designer, Roteirista, Programador | sim: vencer o John, subir andares sem fim, bater o recorde, passar o posto, o discípulo seguinte passa o recorde |
| **12b — As torres** | 3 torres de 5 andares com o elenco de sempre, a dos chefes faz o papel de "revanche fora da campanha" | Designer, Diretor de Arte, UI/UX | sim: abrir uma torre em qualquer local, subir, perder sem custo, fechar e ganhar o troféu |
| **12c — A vitrine** | prêmios cosméticos (troféus, estilos, cartazes), uma tela para ver tudo, cartaz do recorde no menu | Diretor de Arte, Artista, UI/UX | sim: o que se ganhou na 12a e na 12b aparece na sala, no discípulo e no menu |

Ordem dentro de cada parte (regra da luta clara e do visual impactante): design e números → **amostra de arte ao dono** (tela da escada,
tela da torre, 1 troféu) → arte final → tela. Nada de folha completa antes da amostra aprovada.

## 4. O que entra
### 4.1 12a — A escada sem fim (modo infinito)
**Onde e quando**
- Só depois da 1ª vitória da escola sobre o John (marco `cena_vitoria_final`). Só **no dojo** (D2), onde a campanha está no ponto mais forte.
- No dojo, um botão (ao lado do PASSAR O POSTO e da revanche) abre a escada. Nome provisório **PÁGINA SEGUINTE**; o Roteirista dá o final.

**Como funciona**
- Andares numerados, um adversário por andar, força que cresce a cada andar (o Designer dá a curva). A campanha **segue viva**: o relógio,
  a equipe e o clique continuam entre as lutas. O incremental é esse: treinar, subir mais, treinar de novo.
- Perder não custa nada: volta para o dojo, o andar fica onde parou, tenta de novo quando quiser. Não gasta dia nem encerra a campanha.
- O andar alcançado é **da campanha** e recomeça a cada discípulo. O **recorde é da escola** e fica para sempre (mural e menu).
- **Só o recorde paga (D3):** vencer um andar acima do recorde da escola dá um pouco de Legado no pote do fim. Andares abaixo do
  recorde não pagam nada. Assim não vira fazenda, e formar outro discípulo (mais Legado, mais força) é o jeito de passar o recorde.
  É o que a direção pede: o infinito não pode matar o prestígio.

**Os adversários do infinito (D4)**
- Montados por combinação de peças **que já existem**: corpo e roupa de adversários do elenco (rig comum, outras cores), nome feito de
  duas partes (lista do Roteirista) e **um traço só**, tirado das passivas e travas que o motor já conhece (queixo de ferro, guarda
  fechada, ensaboado...).
- **Luta clara:** cada adversário mostra o seu traço com o ícone e o sinal de sempre, na prévia e na luta. Nada de traço novo.
- A cada 10 andares, um **andar marcado** com um adversário conhecido (revanche de um chefe do jogo, sem a cena de entrada longa). Ele
  quebra a repetição e dá meta curta ("chegar ao próximo marcado").
- Mesmo andar, mesmo adversário em toda campanha (semente fixa por andar): o jogador aprende e a escola tem um recorde comparável.
- O palco é a arena do dojo (página em branco). Cada andar vira uma página nova; a única novidade de arte é o número do andar e a
  virada da página. Nada de arena nova na 12a.

**Destino do Legado que sobra (D5)**
- A região DOJO fecha ~6 campanhas depois de abrir. Depois disso o Legado não tem onde ir.
- Entra **um nó repetível** na árvore, só depois do fim: custo que cresce a cada nível, efeito pequeno e sempre visível (proposta:
  +X% em todo o treino por nível; o Designer dá os números). Sempre há o que comprar, e cada nível ajuda a subir mais na escada.
- Fica de fora qualquer região nova grande.

### 4.2 12b — As torres
- **3 torres de 5 andares** (D6), liberadas depois do fim. Abrem de **qualquer local**, por um cartaz na parede da sala (nome provisório
  **TORRE DE CARTAZES**: cada andar é um cartaz colado, no tema C do jogo). Cada torre diz para qual local ela é feita, como a prévia já faz.
  1. **Torre do Bairro**: adversários da garagem, da academia e da liga regional (dá para fazer na academia).
  2. **Torre do Circuito**: nacionais, mundiais e a noite (Ringue, beco) (dá para fazer no complexo ou no templo).
  3. **Torre dos Chefes**: Apagão, Açougueiro, Cornélio, Visitante, dono do torneio. É a **revanche fora da campanha** pedida na Fase 11.
     O John não entra (D7): a revanche dele é no dojo e continua assim.
- **Regras (hipóteses do §10, para validar, D8):** entra com os atributos de agora; sem treino nem compras entre os andares; pode trocar
  de tática antes de cada andar; a vida volta cheia a cada andar; perder **encerra só a tentativa**, a campanha continua igual.
- **Relógio parado** durante a torre, como na Ronda (a sala não produz). Assim a torre não é atalho nem castigo.
- Força fixa por torre. Com os números crescendo, ela fica fácil com o tempo. Tudo bem: é conteúdo de colecionar, não de farm.
- **Prêmio só cosmético** (D9): fechar uma torre pela 1ª vez dá o troféu dela. Fechar sem perder nenhum round (desafio raro) dá a versão
  rara. Repetir não dá nada de poder, nem Legado.
- Lutas de chefe na torre usam a **versão curta** (letreiro em vez de cena). Se a fase de 2 lutas do Cornélio ou a transformação do
  Açougueiro não funcionarem bem fora da noite, o chefe usa só a 1ª fase (o Designer escolhe, com a regra da luta clara).

### 4.3 12c — A vitrine
- **Prateleira da escola:** os troféus das torres e uma placa do recorde da escada na sala (perto do mural, sem cobrir o que já está lá).
- **Estilos para a personalização do discípulo:** 1 por torre fechada e 1 a cada marco do recorde (10, 25, 50 andares...). Faixa, calção
  ou luva, como os estilos da Ronda. Só visual.
- **Cartaz novo no menu** com o recorde da escola (só depois do 1º recorde), sem mexer no menu aprovado.
- Uma tela simples **VITRINE** (nome provisório) que lista o que foi ganho e o que falta, com a silhueta do que ainda está trancado.

## 5. Fica de fora
| Item | Onde |
|---|---|
| Multiplayer (cartas no estilo do modo Arena/ARAM Mayhem do LoL), placar semanal e de todos os tempos | depois do single player completo (fase própria, depois da 14) |
| Movimento mais fluido, profundidade coerente nas salas, gráfico melhor, mais FPS | 13 (polimento, o "divisor de águas") |
| Pendências da 10f2, 11a e 11b (nome do John no R7, ícone do PASSAR O POSTO, pose do aviso, V6, teste do LUTAR, JSON com INF) | 13 |
| Degrau 3 ("começar mais à frente"), os 55% que não chegam ao dojo, balanço de várias carreiras | 13 |
| Progresso offline, sons novos, música, tela de configurações, nome final | 13 |
| Conquistas, Steam, nuvem | 14 |
| Arena nova para o infinito, adversário com arte nova, chefe novo, história nova | — (só se o dono pedir) |
| Escolher bônus ("cartas") entre os andares da torre | — (é o coração do multiplayer; não adiantar, ver nota) |
| Infinito fora do dojo | — (D2) |
| Torre com bônus de poder ou Legado | — (D9) |

## 6. Save
- v13, só campos opcionais: `permanent.endless` {record, record_campaign, marks}, andar da campanha (`career.endless_floor`),
  `permanent.towers` {torre: {done, rare, best}}, nível do nó repetível, estilos novos com `requires`.
- A cópia do save do dono abre sem erro e **sem nada novo** enquanto não tiver o marco `cena_vitoria_final`.
- Se precisar de v14: migração com teste.

## 7. Critérios de aceite
### Os três
1. **Nada muda antes do fim:** `foto.gd` de uma campanha sem `cena_vitoria_final` **idêntica à main**.
2. `tools/run_tests.ps1` verde, save de teste próprio, janelas em `--position 1950,40 --max-fps 30`, `--headless` sempre que der.
3. `ui_audit --estados todos --estrito` com **0 problemas**, `ignore` ≤ 15; estados próprios de cada parte.
4. **Luta clara:** amostra de arte aprovada pelo dono **antes** da arte final. Todo adversário novo do infinito mostra 1 traço só, com
   ícone e sinal que já existem. Nada de tiro, bala ou sangue.

### 12a
5. **Acesso:** no dojo, depois do fim, a escada abre em 1 clique; da prévia à luta em ≤ 2 cliques. Fora do dojo ou antes do fim, nada.
6. **Ritmo (meta do Designer, medida no simulador):** na 1ª campanha depois do fim, o jogador sobe **10–20 andares em 15 min de dojo**;
   depois disso a parede aparece (precisa treinar mais). Ninguém fica 10 min sem andar novo com treino normal.
7. **Prestígio vivo:** o discípulo seguinte passa o recorde do anterior em **≤ 2 campanhas** (mediana); passar o posto continua valendo a
   pena (o Designer mostra a conta: Legado por hora na escada x Legado por hora numa campanha nova).
8. **Sem fazenda:** andar abaixo do recorde paga 0 de Legado (teste: Legado igual antes e depois). Perder custa 0.
9. **Mesmo andar, mesmo adversário** em campanhas diferentes (teste com 2 campanhas).
10. **Legado que sobra:** com a árvore cheia, o nó repetível sempre tem nível comprável no fim de uma campanha que chegou ao dojo.

### 12b
11. **Torre:** abre de qualquer local depois do fim; perder encerra só a tentativa (teste: campanha, dinheiro, atributos e dia iguais
    antes e depois); relógio parado durante a torre.
12. **Força:** cada torre é vencível na mediana no local indicado, depois de alguns minutos de treino lá (meta do Designer); a Torre dos
    Chefes no templo ou no dojo.
13. **Prêmio:** 0 de Legado e 0 de poder (teste). Troféu 1 vez por torre; o raro troca o normal no mesmo lugar.
14. **Chefes fora da noite:** cada chefe da torre lê na hora (versão curta, traço com ícone), sem travar a tela (teste que clica de
    verdade no LUTAR de cada andar).

### 12c
15. Cada troféu, estilo e cartaz só aparece com o prêmio correspondente; a sala com tudo ganho não cobre mural, foto, ficha nem HUD.
16. A VITRINE mostra ganhos e trancados; nada cortado, botões centrados (skill `alinhamento-ui`).

## 8. Riscos
- **O infinito matar o prestígio.** Se subir andares render mais que passar o posto, ninguém forma discípulo. Proteção: só o recorde paga
  (crit. 7 e 8) e o nó repetível dá motivo para voltar ao começo.
- **Procedural confuso.** Combinação aleatória lê mal. Proteção: 1 traço por adversário, só traços conhecidos, semente fixa por andar.
- **Repetitivo.** Andares iguais cansam. Proteção: andar marcado a cada 10 e meta curta visível ("próximo marcado em 4").
- **Chefes fora do lugar.** Cornélio (2 fases), Açougueiro (transformação), Visitante (borracha) foram feitos para a noite. Pode quebrar
  tela. Proteção: versão curta e teste que clica de verdade (lição do B1 da 11a).
- **Nó repetível sem freio.** Pode acelerar a campanha a ponto de pular o jogo todo. Proteção: efeito pequeno, custo que cresce rápido,
  só depois do fim (a história nunca é afetada).
- **Custo de arte.** A ordem de corte é: tela VITRINE vira lista simples → estilos só por torre (sem os marcos do recorde) → cartaz do
  menu reaproveita a placa do recorde. **Não se corta:** a amostra ao dono, a virada de página da escada e o troféu de cada torre.

## 9. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Dividir a fase | **12a** (escada sem fim) → **12b** (torres) → **12c** (vitrine) | tudo junto (mais lento para fechar) |
| D2 | Onde fica o modo infinito | **Só no dojo, depois de vencer o John**, com a campanha viva (treina entre as lutas) | em qualquer local (força desencaixada; na garagem não dá para subir nada) |
| D3 | O que o infinito paga | **Só o recorde paga** um pouco de Legado; abaixo do recorde, nada | todo andar paga (vira fazenda e mata o "passar o posto") / nunca paga (sem motivo para subir) |
| D4 | Adversários do infinito | **Combinação de peças que já existem** (corpo, cor, nome, 1 traço conhecido) + um chefe conhecido a cada 10 andares | só repetir o elenco em ciclos (mais simples, mais repetitivo) |
| D5 | Legado que sobra | **Um nó repetível** depois do fim (efeito pequeno, custo crescente) | loja de cosméticos com Legado / nada (o Legado fica parado) |
| D6 | Quantas torres | **3 de 5 andares** (Bairro, Circuito, Chefes) | 1 torre só (a dos Chefes) / torres de 8 |
| D7 | John na torre | **Não**: a revanche dele fica no dojo | John no topo da Torre dos Chefes |
| D8 | Regras da torre | **Atributos de agora, sem compras no meio, tática por andar, vida cheia por andar, perder só encerra a tentativa, relógio parado** | vida que não volta entre andares (mais difícil, mais frustrante) |
| D9 | Prêmio da torre | **Só cosmético** (troféu, versão rara, estilo) | um pouco de Legado na 1ª vez (precisa medir o teto) |

**Pergunta aberta:** os nomes (PÁGINA SEGUINTE, TORRE DE CARTAZES, VITRINE) são provisórios. O dono quer sugerir algum ou deixa com o Roteirista?

## 10. Nota para o futuro (multiplayer, sem adiantar)
Nada do multiplayer entra na 12. Duas coisas da 12 já deixam o terreno pronto, sem custo a mais:
- O **recorde da escola** guarda andar, campanha, arte e data. Um placar semanal ou de todos os tempos pode ler isso depois.
- A **semente fixa por andar** faz todo mundo enfrentar os mesmos adversários. É o que um placar justo precisa.
As cartas no estilo do modo Arena (bônus escolhidos entre lutas) **não entram na torre**: são o coração do multiplayer e devem nascer
lá, desenhadas para PvP.

## Resumo para o Produtor
- A Fase 12 dá ao jogador para onde ir depois dos créditos: **escada sem fim no dojo** (recorde da escola), **3 torres de 5 andares** com o
  elenco que já existe (a dos Chefes é a revanche fora da campanha) e uma **vitrine** com troféus e estilos. Tudo só depois de vencer o John.
- Proposta em 3 partes: 12a (escada + destino do Legado), 12b (torres), 12c (vitrine). Amostra de arte ao dono antes de cada arte final.
- Decisões mais importantes: **D3** (só o recorde paga Legado, para não matar o "passar o posto"), **D5** (nó repetível para o Legado que
  sobra) e **D9** (torre só com prêmio cosmético).
- Multiplayer, movimento, profundidade e gráfico ficam fora (multiplayer depois do single player; o resto é a 13). Não tenho terminal: o Produtor commita este arquivo.

## Aprovação do dono (2026-12-17)
O dono aprovou D1–D9 como recomendado. Os nomes (PÁGINA SEGUINTE, TORRE DE CARTAZES, VITRINE) ficam com o Roteirista.
