# Fase 10c1 — Gato Preto: o capítulo final, O VISITANTE (design)

Designer de Jogo, 2026-12-11. Branch `fase-10c`. **Troca do dono:** sai o Capitão Naufrágio (guardado em `naufragio-guardado`, nada dele
entra aqui) e entra **O Visitante**, a proposta B de `fase10b-propostas.md`, com as amostras aprovadas `docs/arte/mockups/fase10b_personagens.png`
e `fase10b_cenas.png` (seção B). Base: `fase10c-conceito.md` (estrutura do capítulo final, 10c1 → 10c2), o storyboard do Diretor de Cutscenes
`fase10c1-storyboard.md` (234f539c, **fechado com este design**, §2), `fase10b-design.md`, `fase10a-design.md`, `docs/codigo/mapa.md`.
Simulador: `tools/sim/fase10c1_sim.py` (novo; roda em cima do `fase10b_sim.py`, só acrescenta). Dados: `data/ronda.json → nights.world.final`
(bloco novo, **`hidden: true`**: o jogo de hoje não lê nada dele) e a opção `world_disco` em `data/disciples.json` (`enabled: false`).
Casos: `tests/data/fase10c1_casos.json` (189). **[ROT]** = texto do Roteirista; **[ART]** = Diretor de Arte / Artista.

## 0. A ideia em uma frase
A lenda do vulto atravessou o oceano na chave mundial e **saiu do planeta**: alguém de muito longe ouviu pelo rádio e veio. Os postes do bairro
apagam em onda, um disco desce no campinho do Brejo F.C. e dele sai **um "homem" numa fantasia de borracha de gente** muito mal feita. **No 1º
round o soco quica** (a fantasia é de borracha); quem agarra **escorrega**. Quando ele cai, a máscara voa, ele vai embora no disco e **as luzes do
bairro voltam a acender**. É a última página do álbum.

## 1. Clareza primeiro (por que o Naufrágio foi reprovado e o que muda)
O dono: *"não está nada fluido esse começo de luta, não dá pra entender muito o que acontece, nem quando a gente derrota ele"*.

| O Naufrágio tinha | O Visitante tem | Regra |
|---|---|---|
| entrada de 6 s, 8 quadros, letreiro no começo | 4,0 s (1,5 s depois), **letreiro do nome no fim**, depois o `1º ROUND`/`LUTEM!` de sempre | começo que lê na hora |
| fundo andando em 5 camadas, viaduto, água subindo em 3 degraus | **cenário parado** (só a torcida mexe, como em toda arena) | nada andando |
| 3 sinais (MARÉ SOBE!, ONDA!, MARÉ BAIXA) + aviso de 1 s + régua | **1 regra que se vê no número**: cinza no 1º round = quicou; branco depois. Texto: só **BOING!** (todos) e **ESCORREGOU!** (só quem agarra), 1 por vez | no máximo 2 tipos de aviso |
| a vela cobria o navio na vitória (o K.O. sumia) | **K.O. padrão primeiro e sozinho**: congela, cai, máscara voa, `APAGOU!` + `VITÓRIA` + gongo, 1 s parado. Só depois a cena dele | K.O. inequívoco |
| passiva nova no motor (conta da maré, 3 pontos em 6 laços) | **nenhuma peça nova no motor**: a guarda por round do Nonato + a trava por jeito do Bento/Magno | risco técnico baixo |
| resultado lido no texto | **a luz conta o resultado**: vitória = postes reacendem; derrota = o bairro continua apagado | lê sem ler |

## 2. O que fecha com o storyboard (§8 de lá)
| Ponto do storyboard | Decisão neste design |
|---|---|
| 8.1 chaves de dados | **Aceitas como propostas:** `moment {id ufo, when entrance, ufo_s 4.0, ufo_s_short 1.5, exit_s 3.8, exit_s_short 1.3, banner_at_end true}`; `signal {bounce_text world_boing, slip_text world_escorregou, bounce_text_every 3, gap_s 1.2, mask_slip first_hit}`; `lines {win, lose}` (convenção do Cornélio: `win` = o vulto venceu). Gravadas em `nights.world.final.fighter` |
| 8.2 desafio | **"VENÇA SEM A MÁSCARA CAIR" sai** (a máscara sempre cai no K.O.). Novo: **VENÇA COM METADE DA VIDA** (`clean_win`, `min_life` 0,5). Título claro, sem jogo de palavras (regra de clareza). §9 |
| 8.3 ESCORREGOU! | é **só** da trava de agarrar (Finalização, Por cima, Clinch). Boxe e Canela nunca veem (medido: 0%) |
| 8.4 ≥ 1 acerto que quica antes do K.O. | **medido: 99–100%** no ponto de calibre, **97–100%** com o jogador ×2. A ×4 (muito forte) cai a 88–100%: aí vale a regra do storyboard (o quadro `boing` no impacto do K.O.). §5 |
| 8.5 O LENÇOL decide | sim (golpe da noite da 10b, só visual) |
| R1–R5 | todas valem; nada aqui muda evento, sorteio, dano ou prévia além da passiva |

## 3. Regras fixas (as da chave mundial; o que muda está em negrito)
| Regra | No Visitante |
|---|---|
| Opcional, relógio parado, 1 capuz = 1 noite, `_rng_ronda`, atributos crus, gravação única no LUTAR, lenda 1–4 | iguais à 10a/10b |
| Onde | só complexo e templo (`nights.world.locations`); **cartão próprio "CAPÍTULO FINAL"** no Esconderijo, depois do cartão do Cornélio (não é degrau 4) |
| Destrave | **Cornélio vencido + 1 campanha depois** (§8) |
| Luta | **1 fase**, passiva **BORRACHA** (§4) |
| **Prévia** | **500 sementes** (`fighter.preview_samples`), 3 táticas (lição da 10b: 200 sementes erram até 5–8 pontos no chefe) |
| Perder | gasta o capuz, REVANCHE, 1 pista do Capivarão (até 2). Não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Capuz no complexo/templo | volta enquanto o Visitante estiver aberto e **por vencer ou com o desafio pendente** (`chave_mundial_tem_noite` olhando também o `final`) |

## 4. A passiva BORRACHA (`adv_borracha`)
### 4.1 A regra, como o jogador vê
1. **No 1º round tudo quica.** Todo golpe seu que acerta nele sai pela metade (número **cinza**, quadro `boing`, BOING!). No gongo do 1º round
   a borracha cede: do 2º round em diante o número volta a **branco**. O `2º ROUND` de sempre já avisa; nenhum texto novo.
2. **Borracha não se agarra.** Quem luta agarrando (JJ Finalização, JJ Por cima, MT Clinch) tem o acabamento mais fraco **a luta inteira**; quando
   a trava muda um acerto (`opp_block`), aparece **ESCORREGOU!**.
3. **No 1º acerto que quica** a máscara escorrega e aparece a pele verde (só imagem, 1 vez por luta). Ela só cai de vez no K.O.

### 4.2 A regra, como o motor faz (nenhuma peça nova)
| Peça | Já existe desde | Valor | Efeito |
|---|---|---|---|
| `guard {rounds, taken_mult}` | 8a1 (Nonato) | **1 / 0,5** | `t < 1 × round_length` (5,33 s): dano nele × 0,5; o evento já sai com `guard: true` (é o BOING!) |
| `locks[tipo]` | 8a1 (Magno, Bento) | tabela abaixo | multiplica campos da **sua** passiva; o motor marca `opp_block` quando a trava mudou o resultado |
| plano B | 9a | — | jeito com trava → a 2ª arte entra se a chance dela for maior (`usa_b`) |
- **Nenhum sorteio novo, nenhum laço novo, nenhuma linha em `scripts/luta.gd`.** A prévia, o risco, o motivo e a luta usam a mesma conta.

| Jeito | `locks` | Para o jogador |
|---|---|---|
| Boxe Mão rápida (`fast_hands`) | `damage_mult` 0,9 | só o BOING! (calibre: sem sinal, não gera `opp_block`) |
| Boxe Contragolpista (`counter_punch`) | `damage_mult` 0,8 | só o BOING! (idem) |
| JJ Finalização (`submission`) | `sub_base` 0,8, `sub_cap` 0,8 | BOING! + ESCORREGOU! |
| JJ Por cima (`top_control`) | `td_base` 0,35, `td_cap` 0,35 | BOING! + ESCORREGOU! (a queda escorrega) |
| MT Canela (`shin`) | — | só o BOING! |
| MT Clinch (`thai_clinch`) | `clinch_base` 0,5, `clinch_cap` 0,5 | BOING! + ESCORREGOU! (o clinch escorrega) |
- Os `damage_mult` do Boxe são só **calibre** (o mesmo papel da leitura igualada do Cornélio). Sem eles a faixa ia de 34% (Canela) a 63%
  (Contragolpista). A Canela fica sem entrada porque é a mais fraca contra ele (a resistência alta da borracha segura as marcas).

### 4.3 Versões consideradas (por que esta)
| Versão | Clareza | Motor | Decisão |
|---|---|---|---|
| **A. Guarda no 1º round + trava de agarrar** (a proposta B) | a regra se vê no número (cinza/branco); 1 palavra por jeito | **nada novo** | **escolhida** |
| B. "A fantasia rasga depois de N golpes" (contador) | boa, mas pede contador na tela | laço novo nos 6 | não: repete o custo do Naufrágio |
| C. Só a guarda, sem trava | a mais simples | nada novo | não: sem a trava o Por cima e o Clinch vão a 73–87% e a ligação "borracha não se agarra" some |
| D. Máscara como barra (cai = vulnerável) | confunde com a vida | laço novo | não: 2 barras no mesmo corpo |

## 5. O que o jogador vê (medido, ×50 = ponto de calibre, melhor tática, 500 sementes)
| Combinação | Luta (med; p90) | ≥ 1 acerto que quica antes do K.O. | BOING! por luta (med) | Passa do gongo do 1º round | ESCORREGOU! | Vitórias por K.O. |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 9,0 s (9,8) | 100% | 4 | 100% | 0% | 100% |
| Boxe Contragolpista | 14,4 s (16,0) | 100% | 3 | 100% | 0% | 80% |
| JJ Finalização | 16,0 s (16,0) | 99% | 2 | 100% | (não medido*) | 95% |
| JJ Por cima | 13,5 s (16,0) | 99% | 2 | 100% | 72% | 90% |
| MT Canela | 8,1 s (10,3) | 100% | 3 | 100% | 0% | 100% |
| MT Clinch | 12,6 s (14,4) | 100% | 3 | 100% | 51% | 96% |
- \*O simulador Python conta `opp_block` só no Boxe, no Por cima e no Clinch. A Finalização tem o sinal no motor (8b1, "SAIU DA CHAVE"): o QA mede
  no jogo. Com a trava fraca (0,8) espero poucas lutas com ESCORREGOU! nela; se o dono quiser ver mais, sobe a trava e baixa o corpo (DN4).
- **Quem chega forte** (×70 / ×100 / ×200): acerto que quica antes do K.O. 100% / 97–100% / 88–100%; K.O. no 1º round 0% / 0–38% / 42–100%.
  O storyboard cobre o resto (quadro `boing` no impacto).
- **Lutas longas e legíveis:** 8–16 s, todas passam do gongo do 1º round (o jogador vê o número mudar de cinza para branco).

## 6. Números (simulador)
Comandos (Python do Blender, `-I`): `fase10c1_sim.py sonda ver planob honesta exportar`. Alavancas: `SIM_10C_FAT`, `SIM_10C_FATH`, `SIM_10C_S`,
`SIM_10C_SOMA`, `SIM_10C_FORMA`, `SIM_10C_GUARD`, `SIM_10C_LOCKS`, `SIM_10C_CUT`, `SIM_10C_PIS`, `SIM_10C_N`, `SIM_10C_MINLIFE`.
**Ponto de calibre:** vetor do Bento ×50 de cada combinação (**~84T**, ~p86 das noites do templo; o Cornélio foi calibrado a ×30, ~50T).

### 6.1 O Visitante
| id | Nome [ROT] | Perfil | Força | Agilidade | Resistência | Soma | Passiva |
|---|---|---|---|---|---|---|---|
| `night_final` | O VISITANTE | **RESISTENTE** (0,32/0,28/0,40: a borracha) | 27,2T | 23,8T | 34T | **85T = 1,83× o Cornélio** | `adv_borracha` |

### 6.2 Prévia por tamanho (0 pistas, melhor tática, 500 sementes)
| Combinação | ×45 (76T) | ×46 (78T) | ×48 (81T) | **×50 (84T)** | ×52 (88T) | ×55 (93T) | ×60 (101T) |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 5% | 8% | 21% | **37%** AGR | 51% | 72% | 97% |
| Boxe Contragolpista | 20% | 25% | 35% | **46%** CON | 57% | 72% | 92% |
| JJ Finalização | 23% | 26% | 30% | **38%** CON | 54% | 78% | 98% |
| JJ Por cima | 20% | 22% | 33% | **46%** AGR | 63% | 82% | 99% |
| MT Canela | 8% | 9% | 11% | **34%** AGR | 58% | 74% | 96% |
| MT Clinch | 11% | 16% | 26% | **39%** DEF | 53% | 75% | 95% |
| **Mediana (faixa)** | 20% (5–23) | 22% (8–26) | 30% (11–35) | **39% (34–46)** | 57% (51–63) | 75% (72–82) | 97% (92–99) |
- **Alvo 30–50% cumprido** nas 6 a ×50. **Ninguém imbatível:** toda combinação passa de 50% a ×52 (88T), na mesma estadia no templo.
- **A melhor tática varia** (AGR no Mão rápida, Por cima e Canela; CON no Contragolpista e na Finalização; DEF no Clinch). Melhor − pior a ×50:
  9 (Canela, Finalização) a 38 pontos (Por cima). A lição aqui não é a tática (foi a do Naufrágio): é **"aguente o 1º round"** e, para quem
  agarra, **"a borracha escorrega"**.

### 6.3 Prévia honesta (×50: prévia de 500 × 1.000 lutas reais com sementes novas)
| Combinação | Tática | Prévia 500 | Real | Diferença | (prévia 200) |
|---|---|---|---|---|---|
| Boxe Mão rápida | AGR | 37,0% | 36,0% | −1,0 | +1,5 |
| Boxe Contragolpista | CON | 46,4% | 46,2% | −0,2 | +3,2 |
| JJ Finalização | CON | 38,2% | 35,6% | −2,6 | −0,1 |
| JJ Por cima | AGR | 46,0% | 48,5% | +2,5 | +5,0 |
| MT Canela | AGR | 34,4% | 34,5% | +0,1 | −1,0 |
| MT Clinch | DEF | 39,2% | 37,2% | −2,0 | −0,8 |
- **500 sementes: −2,6 a +2,5** (critério ±5). Com 200 o Por cima erraria 5,0: por isso o chefe final usa 500.

### 6.4 Plano B (×50, 0 pistas; mult 0,6 → 0,8 com a LINHAGEM cheia)
| Combinação | 2ª arte Boxe | 2ª arte JJ | 2ª arte MT |
|---|---|---|---|
| Boxe Mão rápida | — | 37% → 37% (não entra) | **37% → 47% / 55%** |
| Boxe Contragolpista | — | 46% → 46% (não entra) | **46% → 54% / 61%** |
| JJ Finalização | 38% (não entra) | — | 38% (não entra) |
| JJ Por cima | 46% (não entra) | — | 46% (não entra) |
| MT Canela | 34% (sem trava: nunca) | 34% (nunca) | — |
| MT Clinch | 39% (não entra) | 39% (não entra) | — |
- **Honesto e diferente do esperado na proposta:** para quem agarra, o plano B de bater **nunca é melhor** (a trava de agarrar só pega o
  acabamento; o soco do plano B, × 0,6, rende menos que o jeito principal travado). Quem ganha é o **Boxe com 2ª arte Muay Thai** (+8 a +18): o
  `damage_mult` do soco é trava, e a canela do plano B não tem. Leitura que cabe na história: "a borracha segura o soco; o chute passa".
  Decisão DN3. Os números do §6.2 são **sem** 2ª arte (o pior caso).

## 7. Pistas do Capivarão (2, só à noite)
A conta de sempre da chave (`chave_mundial.com_pistas`, sem código novo): cada pista soma `clues.guard_add` 0,1 à guarda (0,5 → 0,6 → 0,7),
`clues.lock_add` 0,2 a cada campo `_base`/`_cap` das travas (teto 1; o `damage_mult` não muda) e tira `clue.agility_cut` **0,1** da agilidade dele.
| Pista | Fala [ROT] (da proposta) | Efeito que o jogador sente |
|---|---|---|
| 1 | `o zíper dele\né igual ao meu.` | a borracha quica menos e ele fica mais lento |
| 2 | `ele molha a fantasia\npra não esquentar.` | escorrega menos (as travas afrouxam) e ele fica mais lento |

| Combinação (×50) | 0 pistas | 1 pista | 2 pistas |
|---|---|---|---|
| Boxe Mão rápida | 37% | 62% | 75% |
| Boxe Contragolpista | 46% | 58% | 72% |
| JJ Finalização | 38% | 52% | 67% |
| JJ Por cima | 46% | 69% | 88% |
| MT Canela | 34% | 48% | 63% |
| MT Clinch | 39% | 69% | 84% |
| **Mediana** | **39%** | **62%** | **75%** |
- +12 a +30 pontos com 1 pista: a rede do azarado, não o caminho normal.

## 8. Destrave
- **`requires: {won: night_w3, after_campaigns: 1}`** (o mesmo medido para o Naufrágio, que não depende do chefe): abre **na campanha seguinte à 1ª
  vitória sobre o Cornélio** (`campanha atual ≥ night_w3.first_win_campaign + 1`, campo que o save já tem). Lógica: "de lá de cima até aqui é
  longe". Continua valendo tudo o que a chave pede (cinturão mundial, Vampiro, lenda 150).
- Por que não uma lenda nova: depois do Cornélio a lenda cresce **+0 a +8** por campanha (o capuz some quando a chave fecha); um `legend_min` acima
  do de hoje seria espera sem fim ou nada.
- Na corrida da chave da 10a (18 linhagens), das 9 que vencem o Cornélio, 6 ficam com ~84T no templo 1 a 6 campanhas depois (mediana ~2,5): o
  capítulo final é o fim de uma linhagem longa, nunca uma espera vazia (a prévia avisa quando ainda está cedo).
- **Falta mostrada (1 por vez):** Cornélio não vencido = sem cartão; vencido nesta campanha = cartão trancado `world_final_lock`
  ("TEM UMA LUZ NO CÉU. AINDA ESTÁ LONGE." [ROT]). A fala que o jogo já tem depois do Cornélio, `world_win_line_final` ("FALTA UM, E ELE AINDA
  NÃO CHEGOU.") e a pista `capi_boss_clue` ("tem uma luz no céu / que não é de poste.") passam a apontar para ele, sem mudar uma letra.

## 9. Desafio raro: **VENÇA COM METADE DA VIDA** (`clean_win`, `min_life` 0,5)
| Maior chance entre as 3 táticas, 0 pistas | ×50 (calibre) | ×55 | ×60 |
|---|---|---|---|
| **50% da vida (escolhido)** | **2–8%** | 9–21% | 25–45% |
| 60% da vida | 1–4% | 5–14% | 12–23% |
| K.O. no 1º round ("antes da borracha ceder") | 0–1% | 0–1% | 0–4% (JJ 0% sempre) |
- **Raro (≤ 20%) no ponto de calibre**, alcançável voltando mais forte, e igual para as 6 artes. O K.O. no 1º round seria o mais ligado à
  passiva, mas é 0% no JJ em qualquer tamanho: recusado. A prévia mostra a chance nas mesmas 500 sementes.
- **Prêmio:** troféu raro, página rara `comic_w4_rare`, estilo `world_disco` (§10).

## 10. Prêmios e o fecho da lenda (só visual e lore; nada de dia)
| Quando | Prêmio | Onde |
|---|---|---|
| Cartão abre | `capi_final_unlock`; pista de onde `night_final_clue` [ROT] (ex.: `tem um disco parado\nem cima do campinho.`) | Esconderijo |
| **1ª vitória** | ficha no Dossiê; **página `comic_w4` "O JOGO QUE NINGUÉM APITOU"** (do **garoto do pão**: desenhou o disco **como uma bola de futebol gigante** e o placar `VULTO 1 x 0 DISCO`); **página final `comic_final` "A CIDADE DESENHOU"** (§10.1); **carimbo FIM DA LENDA** na capa; troféu **a bola chamuscada do Brejo** (a bola do saco de bolas, com o anel queimado da luz do disco) no **lugar 3**; título `press_title_final` [ROT] (ex.: "O VULTO QUE MANDOU UM DISCO VOADOR DE VOLTA"); marco no menu, camada `placar_brejo` (o placar pintado `BREJO 0 x 0 ???` pendurado na parede de cartazes, o `???` riscado e um gato desenhado no lugar); `capi_final_win` e `capi_album_end` (`acabou o álbum.\nvou comprar outro.`) | Dossiê, álbum, prateleira, menu |
| Desafio | troféu raro (a bola com o anel aceso em verde), `comic_w4_rare` (o disco colorido a lápis, com estrelinhas), estilo **`world_disco`** (calção verde-limo com a faixa amarela: a pele e o olho dele; `shorts_color`, gravado em `disciples.json` com `enabled false`) | prateleira, álbum, próximo discípulo |

### 10.1 A última página: **"A CIDADE DESENHOU"** (`comic_final`, `panels` 7, sem rara)
- Página **a várias mãos**: um quadrinho de cada testemunha que já existe (Dona Neide, garoto do pão, Seu Amadeu, vendedor de espetinho, Seu Tião,
  Dona Gilda) e um canto torto do **Capivarão** ("desenhei com a luva"). Cada um desenhou o vulto **de um jeito** (alto, baixo, gordo, com orelhas
  de gato, como uma sombra). **Último quadro:** o campinho de manhã cedo, o **círculo queimado na grama** e as crianças do bairro jogando bola
  dentro dele, como se fosse o círculo central. Ninguém sabe quem foi.
- Legenda [ROT] (do conceito): `NINGUÉM SABE QUEM ELE É. TODO MUNDO SABE ONDE ELE MORA: AQUI.`
- **Nada revela quem é o vulto** (Fase 11). Ordem no álbum: capa → `comic_w1..w3` → `comic_w4` → `comic_final` (sempre a última).

### 10.2 FIM DA LENDA e a arte do Gato Preto
- Com `night_final.won ≥ 1` a capa `comic_world_cover` ganha o carimbo **FIM DA LENDA** [ART] (derivado; sem campo novo).
- `art_prize`: a arte do Gato Preto (10c2) é **derivada de `night_final.won ≥ 1`**. Na 10c1 **nada aparece** (nem "em breve"). Quando a 10c2
  entrar, quem já venceu ganha na hora e vê **uma vez** `night_final_art_notice` ("O CAPUZ APRENDEU UM JEITO" [ROT]).
- Ligação boa para a 10c2 (só registro, sem adiantar): a BORRACHA é a 1ª luta em que **o plano B importa contra uma trava de jeito sem leitura**;
  O LENÇOL como 2ª arte será medido contra ele na 10c2.

## 11. Arena: o campinho do Brejo F.C. (e o "de fora do mundo")
- **Arena `arena_brejo`** (cena B2 aprovada; detalhe no storyboard §1): frente = alambrado remendado, banco de reserva, saco de bolas; meio = o
  **círculo queimado** com as cordas nas traves de 2 gols portáteis e em 2 estacas; fundo = arquibancada de 3 degraus com o bairro de pijama, placar
  `BREJO 0 x 0 ???`, refletores velhos verdes; longe = o morro, 6 postes, a caixa-d'água, a janela da Dona Neide e o **disco parado no alto**.
  2 estados: `acesa` (entrada e fim da vitória) e `escura` (a luta). **Nada anda durante a luta.**
- **Avaliação da ideia do Diretor ("o Visitante como de fora do mundo"):** **cabe e resolve o maior risco da proposta B.** Na 10b o risco era o
  disco "roubar a força" do chefe final; agora ele **é** o chefe final, e "de fora do mundo" é a escada natural da lenda: a cidade (Apagão, Ringue)
  → o mundo (Magno, Nonato, Cornélio) → **fora do mundo**. Recomendo levar a ideia **no personagem e na luz, não na arena**: lutar *dentro* do
  disco ou num lugar alienígena tiraria a ligação com o bairro (Capivarão, Brejo, Dona Neide) e pediria cenário novo e estranho, o oposto da regra
  de clareza. O "fora do mundo" aparece no disco parado no céu, na pele verde sob a máscara e na fala `vou contar\nlá em cima.`
- **Ligação com a história:** é o espelho do Capivarão (os dois presos numa fantasia com zíper, pista 1), e pousa no campo do time onde o Capivarão
  era mascote.

## 12. O quadro do Visitante (a regra: 128×136 + camadas para os extras)
| Peça | Quadro | Por quê |
|---|---|---|
| Corpo (todas as ações e os quadros `boing`, `mascara`, `arruma`, `murcha`, `desce`, `gravata_aceno`, `senta_mascara`, `sobe`, `ko` sem máscara) | **128×136, pivô (64,130)**, virado para a esquerda; ele tem 112 px com a antena | igual a Bento, Cornélio, Magno, Nonato: `head_point` [4, −80] único, BOING!/ESCORREGOU!, números e balão nascem certos |
| Máscara solta (`mascara_solta`, ~20×20, 3 quadros girando + 1 caída) | **camada/objeto próprio**, sai do quadro no K.O. | o arco de ~24 px passa do quadro; não faz o quadro inteiro crescer |
| Disco, cone de luz, escadinha, círculo | **camadas da arena** (`ufo_disco`, `ufo_cone`, `ufo_escada`, `brejo_circulo`) | tocam com o relógio parado; não usam `head_point` |
- Nada de quadro largo: o único quadro grande permitido continua sendo o de **momento** (como `night_w3_transform`), e aqui nenhum é preciso.

## 13. Contrato de dados, API e save
### 13.1 `data/ronda.json → nights.world.final` (gravado; **`hidden: true`** até ligar)
| Campo | Valor | Uso |
|---|---|---|
| `hidden` | `true` (→ `false` ao ligar) | com `true` o jogo **não lê nada** do bloco (fica fora de `fighters`: nem "???") |
| `card` | `{title world_final_card, subtitle world_final_card_sub, art final_card_disco}` | cartão CAPÍTULO FINAL |
| `requires` | `{won night_w3, after_campaigns 1}` | §8 |
| `comic_pages` | `comic_w4` (com `image_rare`), `comic_final` (`panels` 7, sem rara) | §10; vão depois das 3 da chave |
| `cover_stamp` | `{id fim_da_lenda, image comic_cover_stamp_fim, text comic_cover_stamp_text}` | §10.2 |
| `capivarao_lines` | `unlock, seen, win, loss, album_end, where` | [ROT] |
| `art_prize` | `{id gato_preto, from 10c2, notice night_final_art_notice}` | só documentação |
| `fighter.id` / `approach` | `night_final` / `world_final` (gap 1,1–1,7; aviso 0,45; olhar 1,8; finta 0,35) | aproximação de 1 ocorrência |
| `fighter.name/nickname/anon/profile` | `night_final_name/_nick/_anon`, `RESISTENTE` | [ROT] |
| `fighter.preview_samples` | **500** | prévia e risco deste lutador (os outros continuam 200) |
| `fighter.strength/agility/endurance` | 27,2T / 23,8T / 34T | §6.1 |
| `fighter.passive` | `{id adv_borracha, guard {rounds 1, taken_mult 0,5}, locks {...}}` | §4.2 (formato do 8a1: nada novo) |
| `fighter.challenge` | `{type clean_win, min_life 0,5, text world_ch_final}` | §9 |
| `fighter.clue` | `{agility_cut 0,1}` (+ `clues.guard_add`/`lock_add` de sempre) | §7 |
| `fighter.clue_lines` | `night_final_clue`, `_clue_1`, `_clue_2` | [ROT] |
| `fighter.dossier`, `clipping`, `entrance_banner` | ids `night_final_*` | [ROT/ART] |
| `fighter.moment` | `{id ufo, when entrance, ufo_s 4, ufo_s_short 1,5, exit_s 3,8, exit_s_short 1,3, banner_at_end true}` | storyboard §2, §4 |
| `fighter.signal` | `{bounce_text world_boing, slip_text world_escorregou, bounce_text_every 3, gap_s 1,2, mask_slip first_hit}` | storyboard §3 |
| `fighter.lines` | `{win night_final_line_win, lose night_final_line_lose}` (`win` = o vulto venceu) | balões [ROT] |
| `fighter.arena` | `arena_brejo` | §11 |
| `fighter.style` | `{id world_disco, field shorts_color, option world_disco}` | desafio |
| `fighter.trophy` | `{id bola_brejo, slot 3, sprite trophy_final_bola, sprite_rare trophy_final_bola_rare, name/name_rare}` | prateleira (lugar 3 livre) |
| `fighter.press_title`, `menu_layer` | `press_title_final`, `placar_brejo` | como os outros chefes |

### 13.2 Save (continua **v13**, só opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.world.night_final` | `{won, lost, first_win_campaign, challenge, clues}` (a ficha da 10a) | `won ≥ 1` sem `night_w3.won ≥ 1` = conserta w3 (e w2, w1) como vencidos; `clues` 0–2; tipos errados = padrão com aviso |
- Páginas, carimbo, troféu, título, marco, estilo e a arte da 10c2: **derivados**. Nada gravado à parte.
- **Sem o conteúdo novo** (bloco `hidden` ou save sem a ficha): nenhum campo aparece. **`foto.gd` conferida idêntica** à de antes deste commit
  (rodada nas duas árvores, `cmp` = 0 diferenças). A opção `world_disco` nasce `enabled false`: não entra no sorteio.

### 13.3 API (no `scripts/estado/chave_mundial.gd`; repasses de 1 linha no GameState; mapa atualizado)
| Função | O que faz |
|---|---|
| `final_aberto() -> bool` / `final_falta() -> String` | §8 (`""`, `"won"`, `"after_campaigns"`) |
| `adv_final(pistas = -1)` | o lutador com `com_pistas` (a função que já existe: guarda, travas e agilidade) |
| prévia / risco do `night_final` | as de sempre da noite, com `n = fighter.preview_samples` (500) |
| `briga_lutar` / `luta_atual()` | a luta de sempre; a tela lê `guard` (BOING!) e `opp_block` (ESCORREGOU!) nos eventos, que o motor **já** devolve; mais `moment`, `signal`, `lines`, `arena` |
| `night_prize` | os da 10b + `comic_new` [`comic_w4`, `comic_final`], `cover_stamp_new`, `trophy`, `press_title`, `menu_layer` |
- `chave_mundial_tem_noite`: verdadeiro também com o final aberto e (por vencer ou desafio pendente).
- Motivo da derrota: o `nota_adversario` de sempre (guarda + trava, como o Bento); texto novo `reason_final_rubber` [ROT] ("A BORRACHA SEGUROU {n}%
  DO SEU DANO NO 1º ROUND") + `tip_final_round1` ("AGUENTE O 1º ROUND: DEPOIS ELA CEDE").

## 14. O que cada um faz (o Designer não editou código)
| Onde | Mudança |
|---|---|
| `scripts/luta.gd` | **nada** |
| `scripts/ronda_data.gd` | ler `nights.world.final` (só com `hidden false`): `requires.after_campaigns`, `preview_samples` (validar 50–2000), `comic_pages`, `cover_stamp`, `moment`/`signal` novos, `arena` |
| `scripts/estado/chave_mundial.gd` | §13.3; `hidden` → `false` |
| `ui/tela_esconderijo.gd` | cartão CAPÍTULO FINAL (trancado / aberto / DESAFIO), prateleira lugar 3, álbum com as 2 páginas e o carimbo |
| `ui/luta_mundo.gd`, `ui/tela_luta.gd` | o storyboard inteiro (entrada com letreiro no fim, BOING!/ESCORREGOU! 1 por vez, máscara 1 vez, K.O. padrão + `VITÓRIA`, ida embora, derrota, timbre `visitor`) |
| `tests/test_fase10c1.gd` (novo) | §15; o T4 usa `tests/data/fase10c1_casos.json` |
| `tools/ui/audit/` | cartão (3 estados), prévia, entrada, BOING!, ESCORREGOU!, K.O. com `APAGOU!` + `VITÓRIA`, prêmio, álbum final (skill `alinhamento-ui`) |

## 15. Casos de teste (Programador / QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | bloco `hidden: true` | jogo idêntico; `foto.gd` idêntica; nenhum cartão novo |
| T2 | Cornélio **não** vencido | sem cartão CAPÍTULO FINAL |
| T3 | Cornélio vencido **nesta** campanha | cartão trancado `world_final_lock`; sem IR |
| T4 | luta exata (estatística) | `fase10c1_casos.json` (189: sem arte + 6 combinações × 0/1/2 pistas × 3 tamanhos × 3 táticas): `opp` e `opp_passive` **exatos** (a saída de `com_pistas`); `chance_200` e `challenge_200` a ≤ 15 pontos por caso, média ≤ 0,04 |
| T5 | guarda | acerto seu com `t < round_length` tem `guard: true` e dano × 0,5 (0,6 / 0,7 com 1 / 2 pistas); com `t ≥ round_length`, `guard: false` |
| T6 | travas | Boxe e Canela: `opp_blocks` = 0 em 500 lutas; Por cima e Clinch: `opp_block` aparece (medido 72% e 51% das lutas a ×50) |
| T7 | sinais (`qa_10c1_luta_real.gd --blocos`) | ≥ 1 acerto que quica antes do K.O. em ≥ 95% das lutas a ×50 e ×100; nunca 2 avisos de texto juntos; ≥ 1,2 s entre avisos; máscara escorrega 1 vez por luta |
| T8 | prévia honesta | 1.000 lutas a ×50 do Bento de cada combinação: real a ±5 pontos da prévia de 500 |
| T9 | perder 3× | `clues` 2 (não passa); guarda 0,7, travas +0,4 (teto 1), agilidade × 0,8 na prévia e na luta |
| T10 | vencer | ficha, `comic_w4` + `comic_final` (a última do álbum), carimbo FIM DA LENDA, troféu lugar 3, título, marco `placar_brejo`, falas do Capivarão; `chave_mundial_tem_noite` só com o desafio pendente |
| T11 | desafio | vencer com `pct_player ≥ 0,5` → troféu raro, `comic_w4_rare`, estilo `world_disco` no próximo discípulo |
| T12 | plano B | Boxe + 2ª arte MT: o plano B entra quando a chance dele for maior (a prévia mostra "PLANO B"); JJ e Clinch com 2ª arte: prévia = sem 2ª arte |
| T13 | save sujo | `night_final.won` 1 sem w3 = conserta w3/w2/w1; `clues` 9 = 2; tipos errados = padrão com aviso |
| T14 | gravação única | fechar na entrada, no meio ou na ida embora: nada duplicado nem perdido |
| T15 | critério 2 | o mesmo save no templo, com e sem a noite do Visitante: só `permanent.black_cat`, `career.black_cat_hood` e a Lanterna mudam |
| T16 | luz do resultado | vitória: arena volta a `acesa`; derrota: fica `escura` com o disco no alto |

## 16. Textos (ids para o Roteirista; todos novos)
| Grupo | Ids |
|---|---|
| Nomes | `night_final_name` (O VISITANTE), `night_final_nick` (O DO DISCO NO CAMPINHO), `night_final_anon` (O HOMEM DA FANTASIA) |
| Cartão | `world_final_card` (CAPÍTULO FINAL), `world_final_card_sub`, `world_final_lock` (TEM UMA LUZ NO CÉU. AINDA ESTÁ LONGE.) |
| Aproximação | `world_occ_final`, `world_occ_final_anon`, `world_spot_final`, `world_short_final_anon` (o padrão dos 3 da chave) |
| Letreiros | `night_final_entrance` (2 linhas, **no fim** da entrada, ≤ 26 letras por linha) |
| Falas dele | `night_final_line_win` (`vou contar\nlá em cima.`), `night_final_line_lose` (`saudações, terráqueo\ncomum como eu.`) |
| Sinais | `world_boing` (BOING!), `world_escorregou` (ESCORREGOU!; conferir a lutadora com "O Escorrega" na descrição); sub `VITÓRIA` do K.O. (reusar se existir) |
| Desafio | `world_ch_final` (VENÇA COM METADE DA VIDA) |
| Pistas | `night_final_clue` (onde), `night_final_clue_1` (`o zíper dele\né igual ao meu.`), `night_final_clue_2` (`ele molha a fantasia\npra não esquentar.`) |
| Motivo da derrota | `reason_final_rubber` ({n}%), `tip_final_round1` |
| Dossiê | `night_final_rap` ("O QUE FAZ: VEIO DE MUITO LONGE PARA UMA LUTA SÓ. MANIA: CUMPRIMENTA TODO MUNDO COM A MÃO ERRADA."), `night_final_headline`, `night_final_witness`, `night_final_clipping` |
| Álbum | `comic_w4_title` (O JOGO QUE NINGUÉM APITOU), `comic_w4_artist` (garoto do pão), `comic_w4_caption`, `comic_final_title` (A CIDADE DESENHOU), `comic_final_artist` (várias mãos), `comic_final_caption`, `comic_cover_stamp_text` (FIM DA LENDA) |
| Prêmios | `trophy_final_name`, `trophy_final_rare_name`, `press_title_final`, nome do estilo `world_disco` |
| Capivarão | `capi_final_unlock`, `capi_final_seen`, `capi_final_win`, `capi_final_loss`, `capi_album_end`, `capi_final_where` |
| 10c2 (só reservar) | `night_final_art_notice` (O CAPUZ APRENDEU UM JEITO) |

## 17. Peças [ART] (a lista completa de quadros está no storyboard §2.4, §3.3, §4.5)
- **Visitante** (quadro 128×136, pivô 64,130): guarda, golpe, dano, esquiva, cansado, K.O. (3º quadro sem máscara, rosto verde), vitória, e os
  especiais `boing`, `mascara`, `arruma`, `desce`, `gravata_aceno`, `senta_mascara`, `sobe` (opcional `murcha`). Acabamento da amostra B4.
- **Objetos/camadas:** `mascara_solta`, `ufo_disco`, `ufo_cone` (dither), `ufo_escada`, `brejo_circulo`, `brejo_postes` (7 quadros, a janela da
  Dona Neide por último), `brejo_refletores`.
- **Arena** `arena_brejo` em 4 camadas, estados `acesa` e `escura`. **Nada anda.**
- Cartão CAPÍTULO FINAL (`final_card_disco`: o disco desenhado no quadro de cortiça), retrato do Dossiê, troféu normal/raro (bola chamuscada; anel
  verde), páginas `comic_w4`/`_rare` e **`comic_final` (7 quadros, 7 traços)**, carimbo FIM DA LENDA, camada `placar_brejo` do menu
  (`assets/sprites/menu/parede.json`), ícone `adv_borracha` 16×16 e 9×9, sinais BOING!/ESCORREGOU! no padrão dos letreiros da noite.

## 18. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| DN1 | A passiva | **BORRACHA = guarda no 1º round (×0,5) + trava nos jeitos de agarrar**, sem nada novo no motor; 1 regra que se vê no número (cinza/branco) | só a guarda (mais simples, mas Por cima e Clinch ficam fáceis demais: 73–87%) |
| DN2 | Desafio | **VENÇA COM METADE DA VIDA** (2–8% no calibre; igual para as 6 artes) | 60% da vida (1–4%); K.O. no 1º round (0% no JJ: recusado) |
| DN3 | Plano B | **Fica como o sistema decide:** só o Boxe com 2ª arte MT ganha (+8 a +18, "a borracha segura o soco, o chute passa"); quem agarra não ganha | tirar o `damage_mult` do Boxe (plano B nunca entra), mas o Contragolpista sobe a ~55% e sai da faixa |
| DN4 | ESCORREGOU! na Finalização | **trava leve (0,8)**: o aviso aparece pouco (o QA mede) | trava mais forte para o aviso aparecer mais, com o corpo mais leve para compensar |
| DN5 | Destrave | **Cornélio vencido + 1 campanha** | abrir na hora (`after_campaigns` 0) |
| DN6 | Arena e o "de fora do mundo" | **o campinho do Brejo, parado; o "fora do mundo" vai no personagem, no disco e na luz** | arena dentro do disco (perde a ligação com o bairro e pede cenário novo e confuso) |

## 19. Resumo
- **O Visitante** (27,2T/23,8T/34T, **85T = 1,83× o Cornélio**, RESISTENTE), 1 fase, cartão próprio CAPÍTULO FINAL, abre na campanha seguinte ao
  Cornélio. Prévia de **500 sementes** (honesta: −2,6 a +2,5 pontos).
- **BORRACHA:** no 1º round todo golpe seu que acerta sai × 0,5 (número cinza, BOING!); do 2º round em diante, branco. Quem agarra escorrega a luta
  toda (trava 0,8 / 0,35 / 0,5; ESCORREGOU!). **Zero mudança no motor**: guarda do Nonato + trava do Bento.
- **Calibre (×50 do Bento, ~84T):** **34–46% (mediana 39%)**; 1 pista 62%, 2 pistas 75%; 51–63% a ×52. **Desafio (50% da vida): 2–8%.**
- **Clareza medida:** ≥ 1 acerto que quica antes do K.O. em **99–100%** das lutas (97–100% a ×2); todas passam do gongo do 1º round; 2 tipos de
  aviso no máximo; cenário parado; K.O. padrão primeiro.
- **Fecho:** `comic_w4` "O JOGO QUE NINGUÉM APITOU" + `comic_final` "A CIDADE DESENHOU", carimbo FIM DA LENDA, bola chamuscada no lugar 3, placar
  do Brejo no menu, calção `world_disco`. A arte do Gato Preto chega na 10c2, derivada da vitória.
- Save v13 só com `permanent.black_cat.world.night_final`; `foto.gd` idêntica (conferida). Dados gravados com `hidden: true`.
