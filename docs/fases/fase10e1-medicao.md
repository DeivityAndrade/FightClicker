# Fase 10e1 — Medição de ritmo antes do mestre (escopo §3.0, critério 13)

Designer de Jogo, 2026-12-14. Worktree `fase-10e`. Base: 10d2 final (urso e PRENSA com os valores de `data/league_secret.json`).
Decisões do dono que valem aqui: **E5** (título em 2–4 idas ao templo, nenhuma combinação passa de 6 campanhas na mediana) e
**E6** (o mestre trava Por cima e Clinch). A mecânica do mestre **não** é desenhada aqui; só o espaço que sobra para ele.

## 1. Como medi
Script: `tools/sim/fase10e_medicao.py` (em cima do `fase10d2_sim.py`; só mede, não muda regra). Python do Blender com `-I`.
Mesmo robô da 10d2: luta antes da data só no VERDE, no dia no AMARELO, passa o posto no VERMELHO; 4 cliques/s.

| Corrida | O que é | Para quê |
|---|---|---|
| **A** | 10 jogadores × 18 campanhas × 6 combinações, sem mestre (`carreira`) | as tabelas da 10d2, agora por jogador |
| **B** | igual à A, mas o robô fica 40 min no templo depois do topo (`SIM_10D_STINT=2400`) | quanto o jogador cresce depois de vencer a PRENSA |
| **C** | 24 campanhas + **mestre-sonda** ×1,8 da PRENSA, 6 dias depois dela (`SIM_10E_MESTRE=1 SIM_10E_M=1.8 SIM_10E_DIAS=6 SIM_K10D=24`) | se um 3º degrau cabe na mesma ida; a cauda sem o corte das 18 |
| **D** | igual à C com ×2,4 e 8 dias | o limite de cima |

O **mestre-sonda** é uma cópia da PRENSA (mesmo roteiro de 1 regra, só para ter uma passiva) com Por cima e Clinch travados a 0,5 (E6).
**Não é o mestre**: serve só para medir quantas idas um degrau a mais custa. As corridas A e B dão resultados idênticos aos da 10d2
(mesmas sementes): a 10d2 final está reproduzida.

Definições usadas nas tabelas:
- **Ida** = campanha que chega ao templo. Conta a ida da vitória (1 = venceu na 1ª ida).
- **Campanhas** = de calendário, da campanha da 1ª chegada até a da vitória, **as duas inclusas** (1 = venceu na mesma campanha em que chegou).
  A 10d2 contava "depois da 1ª chegada" (= este número − 1). Aqui uso o inclusivo porque é o mais rígido para a guarda de 6 (ver D2).
- Célula: **mediana; p90; máximo**. "nunca" = chegou ao templo e não venceu no horizonte (conta como pior caso na mediana).

## 2. Tabelas

### 2.1 Até o urso e a PRENSA (corrida A, 18 campanhas)
| Combinação | Jogadores | Nunca chegou ao templo | 1ª chegada (med; mín; máx) | Urso: idas | Urso: campanhas | PRENSA: idas | PRENSA: campanhas |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 10 | 0 | 11; 7; 16 | 1; 3; 3 | 1; 6; 6 | **2**; 3; 3 | **2**; 6; 6 |
| Boxe Contragolpista | 10 | 0 | 12; 8; 16 | 1; 2; 2 | 1; 5; 5 | **2**; nunca (2 nunca) | **3**; nunca |
| JJ Finalização | 10 | 1 | 13; 6; 15 | 1; 2; 2 | 1; 5; 5 | **2**; nunca (1 nunca) | **5**; nunca |
| JJ Por cima | 10 | 0 | 11; 8; 14 | 1; 1; 1 | 1; 1; 1 | **1**; 3; 3 | **1**; 5; 5 |
| MT Canela | 10 | 1 | 12; 6; 17 | 1; 3; 3 | 1; 9; 9 | **1**; 3; 3 | **1**; 9; 9 |
| MT Clinch | 10 | 1 | 10; 5; 16 | 2; nunca (1 nunca) | 2; nunca | **2**; nunca (1 nunca) | **3**; nunca |

### 2.2 A mesma coisa com 24 campanhas (corrida C; a PRENSA é igual à da A até ser vencida)
| Combinação | Nunca chegou | PRENSA: idas | PRENSA: campanhas | Campanhas de cada jogador até a PRENSA |
|---|---|---|---|---|
| Boxe Mão rápida | 0 | 2; 3; 3 | 2; 6; 6 | 1, 1, 1, 1, 1, 2, 2, 2, 6, 6 |
| Boxe Contragolpista | 0 | 2; 3; 3 | 3; 10; **11** | 1, 1, 2, 3, 3, 3, 4, 7, 10, 11 |
| JJ Finalização | 0 | 2; 3; 3 (1 nunca) | 5; 8; nunca | 1, 1, 1, 2, 5, 5, 6, 6, 8, nunca (chegou na 22) |
| JJ Por cima | 0 | 1; 3; 3 | 1; 5; 5 | 1, 1, 1, 1, 1, 1, 1, 2, 3, 5 |
| MT Canela | 0 | 1; 3; 3 | 1; 9; 9 | 1, 1, 1, 1, 1, 1, 2, 3, 4, 9 |
| MT Clinch | 0 | 2; 3; 3 | 3; 5; 5 | 1, 2, 2, 2, 2, 2, 3, 4, 4, 5 |
- Medianas iguais às da A. Com 24 campanhas **todos** chegam ao templo e **todos** os que chegam a tempo vencem a PRENSA.

### 2.3 Os que nunca venceram (corrida A) — a cauda
| Combinação | Jogador | O que houve nas 18 | Com 24 campanhas |
|---|---|---|---|
| JJ Finalização | 0 | nunca venceu o campeão mundial (morreu 8 vezes na regional, 4 na academia) | chega ao templo na **22** |
| JJ Finalização | 2 | 1ª chegada na 15 (venceu o urso, **passou** a PRENSA no VERMELHO); 16–18 sem templo | vence na 6ª campanha depois |
| Boxe Contragolpista | 1 | chega na 9 (passou a PRENSA), só volta na 17 (perde o urso) | vence com **11** campanhas (pior caso do jogo) |
| Boxe Contragolpista | 8 | chega na 16, passa a PRENSA na 16 e na 17 | vence com 4 |
| MT Canela | 6 | nunca venceu o campeão mundial | chega na 20, vence na 1ª ida |
| MT Clinch | 0 | chega na 16, perde o urso na 16 e na 17 | vence com 4 |
| MT Clinch | 1 | nunca venceu o campeão mundial | chega na 21, vence com 2 |
- **Nenhum jogador fica preso na PRENSA**: toda "nunca" é (a) chegada tardia ao templo (corte das 18) ou (b) campanhas seguidas que morrem
  **antes** do templo. A PRENSA, quando o robô luta com ela, cai: 36/40, 18/22, 22/22, 41/45, 31/35, 33/39 (82–100%).
- Os 2 piores casos de verdade (Boxe Contragolpista 10 e 11 campanhas) têm a mesma causa do JJ Finalização (§3).

## 3. Diagnóstico: por que o JJ Finalização chega ao templo de forma irregular
**Resposta curta:** não é o templo, nem o urso, nem a PRENSA. É a **campanha em morte súbita**: para voltar ao templo o jogador precisa
vencer **18 lutas seguidas** até o campeão mundial (academia → regional → nacional → mundial), e **qualquer derrota encerra a campanha**.
Com o robô lutando assim que a prévia fica VERDE (~90%), um risco pequeno por luta vira um risco grande por campanha.

| Combinação | Campanhas depois da 1ª chegada | Sem templo | Risco por luta até o mundial | Chance de campanha limpa (18 lutas) | Onde morre (derrotas) |
|---|---|---|---|---|---|
| JJ Por cima | 70 | 27 (39%) | 2,5% | 64% | nacional 14, mundial 6, regional 3 |
| Boxe Mão rápida | 68 | 29 (43%) | 2,7% | 61% | nacional 13, mundial 9, regional 4 |
| MT Canela | 61 | 30 (49%) | 3,4% | 54% | **regional 10**, nacional 10, mundial 7 |
| MT Clinch | 77 | 38 (49%) | 3,2% | 55% | nacional 21, mundial 9, regional 6 |
| **JJ Finalização** | 56 | **34 (61%)** | **4,3%** | **46%** | **regional 11**, nacional 10, mundial 9 |
| **Boxe Contragolpista** | 64 | **41 (64%)** | **4,5%** | **44%** | nacional 24, mundial 10, regional 5 |
- O risco medido bate com a conta: 1 − 0,957^18 ≈ 54% de campanhas perdidas (medido 61%; o resto é academia e o sorteio).
- **Nenhuma campanha** fica sem templo por falta de dinheiro (custo 500k): **0** casos. Nem por passar o posto antes do mundial: **0**.
- **O que é próprio do JJ Finalização:** morre muito mais na **regional** (11, sendo 6 no `opp_reg_3`; Por cima 3, Mão rápida 4). A chave
  precisa de tempo de pegada e a arte é lenta (`interval_mult` 1,25): contra os adversários da regional, que já não são fracos para o
  robô no VERDE, a luta tem mais variância. O Boxe Contragolpista tem a mesma doença por outro caminho (morre na nacional: `opp_nac_2` 8,
  `opp_nac_1` 7).
- **O exemplo da 10d2** (chegou na 6, só voltou na 13) é o jogador 3 da A: 6 templo (passou a PRENSA) → 7 perdeu **para o campeão
  mundial** → 8–12 perdeu na regional (8, 9, 10, 9, 8 lutas antes do mundial) → 13 templo e vence. Cinco campanhas mortas seguidas a
  45% de chance cada (0,54^5 ≈ 5%): azar, mas um azar que a arte deixa acontecer.
- **O robô não fica mais forte nas idas seguintes:** o vetor com que ele vence a PRENSA na 2ª ida é ×1,0 o da 1ª. O legado de uma
  campanha não compra uma volta segura pela escada de baixo; o robô sempre luta no limiar.
- **Ressalva:** o robô é o mesmo da 10d2 e luta no 1º VERDE. Um jogador que espera o VERDE "forte" erra menos; um que luta no AMARELO
  erra mais. O número exato depende disso; a forma (morte súbita × 18 lutas) não.

**Isto é de fase antiga** (calendário/derrota da 5.3 e escadas 6–9) e **não se corrige na 10e** (escopo §4). Vai como proposta (§6, D3).

## 4. Espaço para o mestre

### 4.1 Quanto o jogador cresce depois de vencer a PRENSA (corrida B, mesma ida)
| Combinação | Minuto no templo da 1ª vitória sobre a PRENSA (med; máx) | +2 min (4 dias) | +3 min (6 dias) | +4 min (8 dias) | +5 min | +6 min |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 14,7; 15,1 | ×1,4 | ×1,7 | ×1,9 | ×2,2 | ×2,6 |
| Boxe Contragolpista | 14,0; 15,0 | ×1,4 | ×1,7 | ×2,1 | ×2,5 | ×2,8 |
| JJ Finalização | 13,0; 14,1 | ×1,7 | ×2,1 | ×2,4 | ×2,8 | ×3,3 |
| JJ Por cima | 13,4; 14,6 | ×1,4 | ×1,8 | ×2,1 | ×2,5 | ×2,9 |
| MT Canela | 12,6; 14,7 | ×1,7 | ×2,2 | ×2,5 | ×2,9 | ×3,3 |
| MT Clinch | 12,0; 15,0 | ×1,7 | ×2,2 | ×2,7 | ×3,1 | ×3,9 |
(vetor = soma F+A+R, relativo ao vetor na vitória sobre a PRENSA)
- Diferença entre a combinação que mais cresce e a que menos cresce: **×1,29 com 6 dias**, ×1,42 com 8 dias. Mesma lição da 10d2:
  **data curta** aproxima as combinações.
- Na ida seguinte (escada zerada), o robô revence o urso em ~5–6 min e a PRENSA em ~9–12 min de templo.

### 4.2 Um 3º degrau cabe na mesma ida? (corridas C e D, mestre-sonda)
| Combinação | Sonda C (×1,8, 6 dias): lutas / vitórias / passou | Minuto do mestre na 1ª ida (med) | Sonda D (×2,4, 8 dias): lutas / vitórias / passou | Minuto (med) | Idas do mestre = idas da PRENSA? |
|---|---|---|---|---|---|
| Boxe Mão rápida | 69 / 62 / 0 | 18,0 | 67 / 63 / 0 | 20,1 | 9 de 10 (1 jogador +2 idas) |
| Boxe Contragolpista | 50 / 50 / 0 | 17,8 | 50 / 50 / 0 | 19,3 | 10 de 10 |
| JJ Finalização | 51 / 48 / 0 | 15,5 | 51 / 47 / 0 | 17,5 | 9 de 9 |
| JJ Por cima | 71 / 66 / 0 | 17,5 | 73 / 71 / 0 | 19,3 | C: 9 de 10 (+1); D: 10 de 10 |
| MT Canela | 65 / 64 / 0 | 15,5 | 66 / 64 / 0 | 17,1 | 10 de 10 |
| MT Clinch | 66 / 61 / 0 | 14,6 | 63 / 58 / 0 | 16,3 | 10 de 10 |
- **Com o mestre na faixa ×1,8–2,4 da PRENSA e 6–8 dias, a mediana vence o mestre na mesma ida em que vence a PRENSA (0 idas a mais)**,
  em todas as combinações. "Nunca" do mestre = "nunca" da PRENSA (critério 14 ok). Prévia na 1ª luta: 90–94%. Passou: 0.
- A estadia da 1ª ida sobe de ~13 min para ~15–18 min (6 dias) ou ~16–20 min (8 dias); máximo 21 min.
- **O que define o espaço não é a força, é a data:** enquanto o mestre for vencível no VERDE antes do dia dele, ele custa 0 idas;
  se for forte demais para o dia, o robô passa o posto e vira +1 ida, que custa caro em campanhas (§5).

### 4.3 Faixa recomendada para o design do mestre (números finais vêm no design, com a passiva real)
| Campo | Faixa | Por quê |
|---|---|---|
| `prep_days` (depois da PRENSA) | **6** (aceito até 8) | cresce ×1,7–2,2 (diferença 29%); estadia ~16 min; sobra calendário para o dono do torneio |
| Força | a do vetor do robô **no dia** com prévia mediana ~90% com a melhor tática. Na sonda isso deu **×1,8 da PRENSA (6 dias)**; com a passiva real a conta muda, então calibro pela prévia no dia, não pelo multiplicador | mesma régua do urso e da PRENSA |
| Meta de ritmo | **0 idas a mais** que a PRENSA na mediana; nenhum "passou" no dia acima de 1 por combinação | ver §5: +1 ida estoura a guarda de 6 campanhas |
| Travas (E6) | Por cima e Clinch | com as travas, JJ Por cima e MT Clinch venceram a sonda 66 de 71 e 61 de 66, sem passar o posto: travar não estoura o ritmo no ×1,8 |

## 5. Orçamento do título (E5) — o que sobra para mestre + dono do torneio
Projeção na corrida C (24 campanhas): o topo cai **j idas úteis** depois da 1ª PRENSA (ida útil = ida em que a PRENSA cai de novo, porque a
escada zera; supõe o degrau novo vencido na 1ª tentativa).

| Combinação | j = 0: idas / campanhas (med; p90) | j = 1: idas / campanhas | j = 2: idas / campanhas | Campanhas entre 2 idas úteis (med; máx) |
|---|---|---|---|---|
| Boxe Mão rápida | 2; 3 / 2; 6 | 3; 4 / **6**; 9 | 4; 5 / **7**; 11 | 2; 5 |
| Boxe Contragolpista | 2; 3 / 3; 11 | 4; 5 / **7**; 12 | 5; 6 / **9**; 15 | 2; 7 |
| JJ Finalização | 2; – / 5; – | 3; – / **8**; – | 4; – / **9**; – | 2; 6 |
| JJ Por cima | 1; 3 / 1; 5 | 3; 4 / 3; 8 | 4; 5 / 5; 9 | 2; 6 |
| MT Canela | 1; 3 / 1; 9 | 3; 4 / 5; 10 | 4; 5 / 6; 11 | 1; 7 |
| MT Clinch | 2; 3 / 3; 5 | 4; – / 5; – | 5; – / **8**; – | 2; 9 |
(– = 1 jogador que chegou na campanha 22 e não teve tempo; o p90 vira "nunca")

**Leitura:**
- **j = 0** (mestre **e** dono na mesma ida da 1ª PRENSA): título em **1–2 idas** e **1–5 campanhas**. Cabe na guarda de 6. **Fica abaixo do
  piso de 2 idas** em JJ Por cima e MT Canela (1).
- **j = 1** (o topo pede mais 1 ida útil): **3–4 idas** (dentro de 2–4), mas **6–8 campanhas**: JJ Finalização (8), Boxe Contragolpista (7)
  estouram a guarda de 6. Cada ida útil a mais custa ~2 campanhas, porque metade das campanhas morre antes do templo (§3).
- **j = 2**: estoura idas e campanhas.
- **Conclusão:** com a regra de hoje, **o topo inteiro (mestre e dono) precisa cair, na mediana, na mesma ida da 1ª PRENSA**. O mestre não
  pode gastar a "1 ida" que o critério 14 permite: se gastar, o dono do torneio não tem para onde ir na conta de campanhas. Recomendo que o
  critério 14 do mestre seja lido como **0 idas a mais na mediana** (1 ida a mais só na cauda).
- **O piso de 2** só se cumpre em todas as combinações se o título exigir uma ida a mais, e isso estoura a guarda para JJ Finalização e
  Boxe Contragolpista. **As duas regras do E5 não cabem juntas para as 6 combinações** (D1).

## 6. Decisões que podem precisar do dono (com recomendação)
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| **D1** | O piso "2" do E5 (título em 2–4 idas) briga com a guarda de 6 campanhas: para JJ Finalização e Boxe Contragolpista caberem em 6, o título cai na 1ª ida útil, e aí JJ Por cima e MT Canela fazem o título em **1 ida** | **Ler o 2–4 como teto (≤ 4 idas) e manter a guarda de 6**: quem é forte faz tudo na 1ª ida; ninguém passa de 4 idas nem de 6 campanhas | (b) manter o piso 2 com um dono do torneio que a mediana perde na 1ª vez: estoura 6 campanhas no JJ Finalização (8) e no Boxe Contragolpista (7); (c) piso 2 só como média geral, não por combinação |
| **D2** | Como contar as "6 campanhas" | **Inclusivo** (a campanha da 1ª chegada conta como 1): JJ Finalização já está em **5** só com a PRENSA, sobra 1 | Exclusivo (como a 10d2, "depois da 1ª chegada"): JJ Finalização em 4, sobram 2. Mais folga, mesma conclusão (j = 1 dá 7) |
| **D3** | A chegada irregular ao templo (morte súbita em 18 lutas; JJ Finalização e Boxe Contragolpista ~45% de campanha limpa) | **Não mexer na 10e** (escopo §4). Levar ao Diretor como proposta para o Polimento, para ele escolher uma: (a) depois do 1º cinturão mundial na linhagem, a 1ª derrota **antes** do mundial na campanha não encerra (revanche no dia seguinte); (b) com o cinturão na linhagem, campanha começa mais à frente na escada (casa com a ideia "Começar na academia" do dono); (c) olhar o `opp_reg_3` e a nacional (`opp_nac_1/2`) para JJ Finalização e Boxe Contragolpista | Corrigir já na 10e (adianta fase antiga, mexe na `foto.gd` de campanhas sem templo e quebra o critério 1) |
| **D4** | Eco do jab do Vigia (pedido do Artista): o jab acerta em 0,08 s, cedo demais para 0,8 s de sinal | **Eco só no golpe forte.** É 1 regra e 1 sinal: lanterna acende → 0,3 s o golpe forte → **0,8 s o eco** → janela 0,8–1,3 s. Jab nunca tem eco nem lanterna | Atrasar o eco do jab para 0,8 s (0,72 s depois do jab): dois ritmos de eco (0,5 s depois no forte, 0,72 s no jab) e o dobro de sombras na tela; é o "cópias demais" do risco do escopo |

**Sobre o D4, mais dois pontos para o Programador e o Artista:**
- **No chão e no clinch vale a mesma regra.** Pela nota do Artista, o eco no chão/clinch cai em 0,33 s (ou 0,58 s segurando o quadro): isso fica
  **abaixo de 0,8 s** de sinal e falha o critério 15. Recomendo: eco só no golpe "forte" da ordem também no chão e no clinch, com a lanterna em
  t = 0 e a sombra segurando o quadro de pé até o eco cair em **0,8 s**, igual ao em pé. Um tempo só em todo estado.
- O golpe que importa é o **eco** (o golpe forte em 0,3 s é o "aviso que bate"). O dano maior fica no eco; o golpe forte pode ser normal.
  Isso entra no design do mestre; aqui é só para o Artista não refazer quadros.

## 7. Comandos
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_10E_OUT=$TEMP/f10e_A $PY -I tools/sim/fase10e_medicao.py carreira ritmo jj projecao
SIM_10D_STINT=2400 SIM_10E_OUT=$TEMP/f10e_B $PY -I tools/sim/fase10e_medicao.py carreira cresc
SIM_K10D=24 SIM_10E_MESTRE=1 SIM_10E_M=1.8 SIM_10E_DIAS=6 SIM_10E_OUT=$TEMP/f10e_C $PY -I tools/sim/fase10e_medicao.py carreira ritmo projecao
SIM_K10D=24 SIM_10E_MESTRE=1 SIM_10E_M=2.4 SIM_10E_DIAS=8 SIM_10E_OUT=$TEMP/f10e_D $PY -I tools/sim/fase10e_medicao.py carreira ritmo projecao
SIM_10E_JJ="bjj:1,boxing:2,muay_thai:2" ... jj      (linha do tempo por jogador)
```
Cada corrida de 18 campanhas leva ~25 min em 11 processos; a de 24, ~35 min.

## Resumo
- **Hoje (10d2):** PRENSA em **1–2 idas** (mediana) e **1–5 campanhas** (JJ Finalização 5). Ninguém fica preso na PRENSA; os "nunca" são
  chegada tardia ou campanhas que morrem antes do templo. Com 24 campanhas, todos vencem.
- **JJ Finalização irregular:** campanha em morte súbita, 18 lutas até o mundial, **4,3% de risco por luta → 46% de campanha limpa**
  (morre muito na regional). O Boxe Contragolpista tem o mesmo problema (44%). Fase antiga: proposta ao Diretor, sem correção na 10e.
- **Espaço do mestre:** cabe **na mesma ida da PRENSA** com **6 dias** e força ~**×1,8 da PRENSA** (prévia ~90% no dia); estadia ~16 min.
  O mestre deve custar **0 idas a mais** na mediana, senão o dono do torneio não cabe em 6 campanhas.
- **Para o dono:** D1 (piso 2 do E5 não cabe com a guarda de 6; recomendo ler como teto ≤ 4), D2 (contar campanhas inclusivo), D3 (proposta
  para a chegada irregular, fora da 10e), D4 (**eco só no golpe forte**, a 0,8 s, igual no chão e no clinch).
