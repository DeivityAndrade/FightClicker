# Fase 10a — Gato Preto mundial: a chave (design)

Designer de Jogo, 2026-12-09. Branch `fase-10`. Base: `fase10-escopo.md` (§4.1, critérios 1–6 e 20; P1–P8 aprovados), `fase10a-propostas.md`
(escolha do dono: **1C Magno Sumiço** e **2A Seu Nonato**; o Capivarão é o aliado), `ronda-design.md`, `ronda2a-design.md`, `ronda2a2-design.md`,
`fase8b3-design.md`, `fase8b4-design.md`, `fase9b-design.md`, `fase9c2-design.md` e `docs/codigo/mapa.md`.
Simulador: `tools/sim/fase10a_sim.py` (novo; roda em cima do `fase9c2_sim.py` + `fase8b4_sim.py`; **só acrescenta**). Dados: `data/ronda.json →
nights.world` (bloco novo; **fora do `night_order`** até o Programador ligar, então o jogo de hoje não muda). **[ROT]** = texto do Roteirista;
**[ART]** = Diretor de Arte / Artista.

## 0. A ideia em uma frase
Quem já tem o **cinturão mundial** na linhagem, venceu o **Vampiro** no Ringue e tem **lenda 150** ganha a **CHAVE MUNDIAL**: o capuz volta a
aparecer **no complexo e no templo, só para ela**. São 2 vilões de fantasia (1º **Magno Sumiço**, o mágico; 2º **Seu Nonato**, o fantasma de 1961)
e um "???" (o chefe, 10b). O **Capivarão** traz as **pistas**: quem perde de um vilão volta com uma pista que deixa a passiva dele mais fraca **só à
noite**. Cada vitória cola uma **página de quadrinho** no álbum do Esconderijo. Nada dá poder de dia.

## 1. Regras fixas (as do Ringue; o que muda está em negrito)
| Regra | Na chave mundial |
|---|---|
| Opcional | o capuz é o de sempre; quem nunca clica não vê nada |
| Relógio parado | `ronda_ativa == "world"` congela o jogo como a briga (mesmo `tick_jogo`) |
| 1 capuz = 1 noite | gasta o capuz; o próximo vem no relógio de sempre (300 s de sala) |
| Sorteio próprio | só `_rng_ronda` |
| Atributos crus | `_atributos_cru()` (sem AQUECIDO, sem bônus de liga); **plano B vale** (`motor_para`, como na briga de hoje) |
| Passivas | só peças que já existem no motor (`locks`, `guard`); **as pistas só mudam números delas** (§5) |
| Perder | gasta o capuz, marca REVANCHE, **dá 1 pista** (até 2 por vilão). Não volta degrau; não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Lenda da noite | a da briga: `floor` 1 + SUSTO 1 + vitória 2 → **1 a 4** |
| Dinheiro da noite | `pagar_noite()` (nó Lanterna do gato, $2.000), igual a qualquer noite |
| Gravação única | no LUTAR (2a1 §3.4) |
| **Onde** | **só no complexo (`elite`) e no templo (`temple`)** (`nights.world.locations`). Na garagem, academia e centro a chave não aparece no quadro (lá ficam SUSTO, brigas, Apagão e Ringue, como hoje) |
| **Capuz no complexo/templo** | aparece **só se** a chave está aberta **e** há algo a fazer nela (próximo degrau lutável ou desafio pendente). Ronda 1, brigas e Ringue continuam fechados lá (regra da 8b2 preservada) |

## 2. Como o capuz volta no complexo e no templo (D1)
- **Hoje:** `capuz_visivel()` é falso no `elite` (8b2) e no `temple` (9c1). O relógio `hood_s` não anda lá.
- **10a:** no `elite`/`temple`, o relógio do capuz anda **só com `chave_mundial_tem_noite()` verdadeiro** (= aberta e com degrau ou desafio
  pendente). Com isso falso, tudo fica como hoje (nem relógio, nem prego). Assim:
  - quem não tem a chave: **foto idêntica** (critério 1), o complexo e o templo não ganham nada;
  - quem fechou a chave da 10a (os 2 vencidos, desafios feitos): o capuz some de novo do complexo/templo até a 10b pôr o chefe.
- **Ponto do prego:** `hood.spot_by_location` ganha `elite: "elite_hood_spot"` e `temple: "temple_hood_spot"` [ART] (sem ponto = `spot` vazio,
  como hoje).
- **Clique no capuz no complexo/templo:** abre o Esconderijo em **modo "chave mundial"**: o quadro ESTA NOITE só tem os cartões da chave
  (o resto aparece cinza "SÓ NA CIDADE", sem IR). Dossiê, prateleira e álbum ficam acessíveis como sempre.
- **Na garagem/academia/centro:** o cartão CHAVE MUNDIAL aparece no quadro (trancado ou com "SÓ NO COMPLEXO E NO TEMPLO"), para o jogador saber
  onde ir. Ele não luta ali: os vilões foram medidos com o treino do complexo/templo.
- **Começo adiantado (9c2):** a campanha que começa no complexo ou no templo **tem** noite (se a chave estiver aberta). É a única noite
  possível nessas campanhas.

## 3. Destrave: 3 travas, o que falta uma por vez (D2, D3)
`nights.world.requires = {world_belts_min: 1, ringue_won: "opp_ringue_vampiro", legend_min: 150}`.
| Ordem | Chave | Vale quando | Texto do que falta [ROT] |
|---|---|---|---|
| 1 | `world_belts_min` 1 | `permanent.world_belts ≥ 1` ou `cinturao_mundial()` | `world_lock_belt`: PRECISA DO CINTURÃO MUNDIAL |
| 2 | `ringue_won` | `permanent.black_cat.ringue.<id>.won ≥ 1` | `world_lock_ringue`: VENÇA O {nome} NO RINGUE |
| 3 | `legend_min` 150 | `permanent.black_cat.legend ≥ 150` | `world_lock_legend`: PRECISA DE {n} DE LENDA |
| — | as 3 | aberta | Capivarão: `tem gente de longe\nchegando. de mala.` |
- **Lenda 150 é `legend_min` (contador cru), não um nível 7.** Um nível 7 bateria no canal das falas do Osmar (`legend_line_due` 7 e 8 já são as
  falas do campeão do Ringue, 8b4) e pediria recorte/rua novos. `legend_min` é o mesmo truque do Apagão (D9 da 8b3). 150 > 120 (lenda do Ringue).
- **O cartão trancado** só entra no quadro depois que o Ringue abriu (como o do Ringue espera o Apagão).
- **O Ringue que a trava pede: Vampiro (recomendado) e não o campeão (escopo).** Ver §8.1: com o campeão, **2 de 3 linhagens nunca abrem a
  chave até a 20ª campanha** no robô de hoje.

## 4. Os 2 vilões (escolha do dono; mecânica ajustada às propostas)
| Degrau | id | Nome [ROT] | Perfil | Força | Agilidade | Resistência | Soma | Passiva | Desafio |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `night_w1` | MAGNO SUMIÇO / O MÁGICO DA PONTE / O HOMEM DA CARTOLA | RÁPIDO (frágil) | 36,6B | 61B | 24,4B | **122B** (B3; era 114B) | `adv_sumico` | VENÇA EM ATÉ 2 ROUNDS |
| 2 | `night_w2` | NONATO FERRAZ / O CAMPEÃO DE 1961 / O VELHO DE LUVA DE TIRA | RESISTENTE | 4,75T | 3,8T | 7,13T | **15,7T** | `adv_brilho` | VENÇA COM 60% DA VIDA |
| 3 | `night_w3` | ??? (10b) | — | — | — | — | — | — | — |

### 4.1 Magno Sumiço: `adv_sumico` ("some e reaparece; a cartola treme antes")
- **Conta:** `locks` em **todos os 6 jeitos**, no campo do **embalo** (o que junta sequência): Mão rápida `ko_per_streak/ko_cap` ×0,6,
  Contragolpista `ko_per_charge/ko_cap` ×0,6, Finalização `sub_base/sub_cap` ×0,6, Por cima `td_base/td_cap` ×0,6, Canela `spin_ko` ×0,6,
  Clinch `clinch_base/clinch_cap` ×0,7. Ideia: **a sequência quebra quando ele some** (agarrar fumaça, combo no vazio). Perfil RÁPIDO com
  resistência baixa: ele **esquiva muito** (a agilidade alta já faz isso no motor) **e cai rápido** quando é pego ("rápido e frágil").
- **Por que todos os jeitos:** a proposta é "esquiva legível", não "fecha uma arte". Trava igual para as 6 = justo entre as artes, e o plano B
  não muda nada contra ele (todos os tipos travados → `usa_b` falso). Igual em forma ao Açougueiro, mas só no embalo, sem guarda.
- **Sinal na luta (só visual):** a cada acerto que a trava segurou, o sinal **SUMIU!** (ícone da cartola), e **1 s antes** a cartola treme (é o
  "padrão legível" da proposta, puramente de tela: o resultado já está decidido, como todos os sinais da 8a1).
- **Momento (só visual):** o lençol cobre o ringue e a arena "muda de lugar" por 1 s (`moment.sheet_s` 1,0). Mesma semente, mesmo resultado.
  **B3: agora na entrada, e o sumiço é mostrado em todo 1º ataque dele (ver §13).**
- **Desafio:** **VENÇA EM ATÉ 2 ROUNDS** (`early_finish`, `max_round` 2): "pegue antes do próximo truque". Combina com "frágil".

### 4.2 Seu Nonato: `adv_brilho` ("atravessa o soco quando brilha")
- **Conta:** `guard {rounds 2, taken_mult 0,5}`: nos 2 primeiros rounds ele está **brilhante** e o soco quase atravessa (leva 50% do dano);
  depois o brilho apaga e ele apanha normal. É a guarda do Bento **sem a leitura**: ele luta "à moda antiga, guarda alta, sem pressa".
  Plano B não muda nada (não há trava de jeito).
- **Sinal (só visual):** acerto na guarda = número cinza e o sinal **ATRAVESSOU** (o mesmo caminho do GUARDA FECHADA da 8a1); fim da guarda =
  **O BRILHO APAGOU** (o mesmo caminho do A GUARDA ABRIU). Relógio no peito marcando 21h [ART].
- **Momento (só visual):** luzes do ginásio que não existe acendendo uma por uma, cadeiras vazias aplaudindo (palmas sem gente), relógio
  marcando 21h. Entrada ≤ 4 s, pulável, mais curta depois da 1ª vez.
- **Desafio:** **VENÇA COM 60% DA VIDA** (`clean_win`, `min_life` 0,6): "luta limpa, à moda antiga".

## 5. O Capivarão e as pistas (o papel mecânico do aliado) (D4)
O aliado **não luta** e **não dá poder de dia**. Ele faz 3 coisas:
| O quê | Quando | Efeito |
|---|---|---|
| **Abre o degrau** | quando a chave abre e quando cada vilão é vencido | 1 balão com a **pista de onde** (`clue_lines[0]` [ROT], a "Pista do Capivarão" das propostas). O cartão do degrau aparece junto. Sem espera, sem custo |
| **Pista da revanche** | **cada derrota** para um vilão ainda não vencido, até `clues.max` = **2** por vilão | 1 balão (`clue_lines[1..2]` [ROT]) na volta, e o vilão fica **mais fraco só à noite** (tabela abaixo). A prévia já mostra (honesta) |
| **Reação** | 1ª vez na chave, vitória, derrota, quadro vazio, álbum | as falas fixas da Parte 3 das propostas [ROT]. Busto no canto do Esconderijo, 1 toque pula |

**Pista = a passiva dele afrouxa** (`nights.world.clues`):
| Passiva | Campo | 0 pistas | 1 pista | 2 pistas | Texto na prévia [ROT] |
|---|---|---|---|---|---|
| `adv_sumico` | cada campo de trava | ×0,6 (clinch ×0,7) | +0,2 → 0,8 (0,9) | +0,4 → 1,0 (1,0): a trava some | `world_clue_line`: "PISTA DO CAPIVARÃO: {n}/2" + `night_w1_clue_effect` "A CARTOLA TREME ANTES" |
| `adv_brilho` | `guard.taken_mult` | 0,5 | +0,1 → 0,6 | +0,2 → 0,7 | idem + `night_w2_clue_effect` "O BRILHO FALHA" |
- **Por que pista só na derrota:** é o "perder é pequeno" virando progresso: quem tenta a 35% e perde volta com a chance maior. É um **relógio
  de piedade** curto (2 derrotas), não um atalho: quem vence de primeira nunca precisa dele.
- **Medido (§8.3):** no treino em que o Nonato está "no ponto" (noite mediana do templo) 2 pistas dão **+8 a +22 pontos** (52–72% → 64–91%);
  no Magno, **+0 a +4** (a trava dele pesa pouco perto da agilidade). **B3: a pista do Magno agora tira 20% da agilidade dele: +6 a +41
  pontos com 1 pista (§13.4).** O robô que só luta com ≥ 50% quase nunca perde, então quase nunca usa
  (0 de 26 vitórias); o robô "teimoso" (luta a partir de 30%) usou em 1 de 26. **É uma rede para o jogador azarado, não o caminho normal.**
- **Não vale de dia, nem no desafio depois de vencido:** depois da 1ª vitória o desafio usa o vilão **com as pistas que ele já tinha** (não
  ganha mais). Pistas ficam salvas na linhagem (`permanent.black_cat.world.<id>.clues`).

## 6. Prêmios (só visual e lore, P7)
| Quando | Prêmio | Onde |
|---|---|---|
| Chave abre | capa do álbum (`comic.cover`) + Capivarão aparece | Esconderijo |
| 1ª vitória sobre cada vilão | ficha no Dossiê (retrato, nome, ficha, manchete, testemunha, **a pista do Capivarão em 1 linha**, carimbo "VENCIDO NA {n}ª CAMPANHA") + **1 página de quadrinho** + recorte | Dossiê, álbum |
| Desafio de cada vilão | **estilo** (Magno: faixa `world_cartola`, roxo com estrela; Nonato: calção `world_1961`, creme antigo com listra) + a página vira a **versão rara** (`image_rare`, mais detalhe e selo) | personalização do próximo discípulo; álbum |
| 3º degrau | ficha "???" (`dossier_missing_prev`) + pista do chefe do Capivarão (`tem uma luz no céu\nque não é de poste.`) | Dossiê |

### 6.1 Páginas de quadrinho (o álbum)
- **Álbum** = um livro no Esconderijo (ao lado do Dossiê), aberto por 1 clique; mostra a capa e as páginas na ordem da chave; página que falta
  = moldura vazia com "???" (sem dica de conteúdo).
- **Página** = **1 imagem única** (papel de jornal, 3 quadros desenhados por alguém da cidade) + título, desenhista e legenda [ROT] (Parte 4 das
  propostas: Magno "O COELHO NA PLATEIA", vendedor de espetinho; Nonato "O GINÁSIO QUE NINGUÉM MOSTRA NO MAPA", Dona Gilda).
- **Versão rara:** com o desafio cumprido, a mesma página ganha detalhe e o selo do gato (`image_rare`). Sem desafio, a normal.
- **Persistência:** derivada do save (vilão `won ≥ 1` → página; `challenge` → rara). Nada de lista separada.
- 10b (chefe) e 10c (fim da lenda) acrescentam páginas no mesmo `comic.pages`.

## 7. Convivência com o dia e o teto de 10%
- A noite mundial **troca 1 capuz por 1 noite** com o relógio parado: nenhum segundo de treino a menos, nenhum ganho de treino a mais.
- **Lenda:** sobe 1–4 por noite, mas **nenhum nó da árvore usa lenda acima do nível 5 (64)**; nesta altura a região GATO PRETO já está toda
  aberta. Nada de poder novo.
- **Dinheiro:** só o nó Lanterna ($2.000 por noite); no complexo e no templo os preços são de $100 mil a bilhões: < 0,01% do que se ganha.
- **Pistas:** mudam só a passiva do vilão **na noite**. Não existem de dia.
- **Prêmios:** fichas, páginas, estilos: só visual.
- **Teto:** o modo força do `teto` não tem calendário nem capuz no complexo/templo; a chave mundial não entra. **O teto da 10a é o da 9c2:
  8,4% (CENTRO cheio), 8,7% a 3/s** (QA da 9c2). Não rodei o teto de novo (corrida longa; nada nele muda).
- **Critério 2 ("quem vai à chave = quem só faz SUSTO"):** no complexo/templo não existe SUSTO. A prova vira: o mesmo save, no complexo, com e
  sem a noite mundial: mesmos dias, treino, FAMA, Legado, liga e `rng`; muda só `permanent.black_cat`, `career.black_cat_hood` e
  `dinheiro` (+ o valor do nó Lanterna, se comprado; o mesmo que uma noite de SUSTO dá na cidade).

## 8. Números (simulador)
Corrida: `fase10a_sim.py chave`, **3 jogadores × 20 campanhas** por combinação, as 6 a 4/s = **18 linhagens** (amostra pequena, pedida).
Robô = o de hoje (`fase9c2_sim`: liga mundial, templo, região TEMPLO e degraus de começo adiantado) + o Ringue inteiro (`fase8b4_sim`) nas
noites da cidade. A chave é **observadora** (congela o jogo, não dá economia), então várias trilhas rodam na mesma carreira. Robô da chave:
luta com prévia ≥ 50% na melhor tática; depois volta pelo DESAFIO. Sonda sem carreira: `fase10a_sim.py sonda` (vetores da 9b × fator).
Comandos: `SIM_N10=3 SIM_K10=20 SIM_TRILHAS10="150:1:1:2" fase10a_sim.py chave` (escala 1 = os números gravados);
`SIM_10A_SO_EXTRAS=1 SIM_10A_PTS="opp_mun_2*1.6,opp_mun_champ*10" SIM_10A_ESC=1 fase10a_sim.py sonda`; `aprox`; `exportar`.

### 8.1 Destrave: o que trava de verdade
| Trava | Campanha (med) | Leitura |
|---|---|---|
| 1º cinturão mundial | 11 (8–16; 2 de 18 sem até a 20ª) | igual à 9b/9c2 |
| Lobo / Vampiro / campeão do Ringue (robô de hoje) | Vampiro **13–17** (3 de 18 sem); campeão só **6 de 18** até a 20ª | o começo adiantado (9c2) tira as noites da cidade: quem começa no complexo não tem capuz nenhum. O campeão ficou mais longe que na 8b4 (27% → 67% "nunca até a 20ª") |
| Lenda | no fim da campanha do Vampiro: med **191** (p10 170); +3 a +20 por campanha depois | 150 quase nunca segura; é só o "acima do Ringue" do escopo |
| **Chave abre (Vampiro)** | **14** (p25 12, p75 16); **28%** sem abrir até a 20ª | trilha gravada |
| Chave abre (campeão, o texto do escopo) | 16; **67%** sem abrir até a 20ª | 1ª corrida; por isso o D2 |

### 8.2 Por que os vilões são medidos por "noite do local" e não por "campanha"
No complexo e no templo o treino explode: as noites do complexo vão de **18B (p10) a 1,3T (p90)**, mediana **111B**; as do templo de **2,8T a
132T**, mediana **16,5T**. Um vilão de força fixa vai de 0% a 100% em poucos minutos de sala. Então:
- **Magno (degrau 1) é o vilão do complexo:** 50–80% na **noite mediana do complexo**; 0% na 1ª noite depois da chegada; 100% no templo.
- **Nonato (degrau 2) é o vilão do templo:** 0% no complexo; 50–80% na **noite mediana do templo**; 100% no fim de uma estadia longa.
- O jogador **escolhe a hora**: o capuz fica no prego até ele clicar, e a prévia aparece antes do LUTAR (fechar antes não gasta nada).
- O chefe (10b) fica para o templo avançado (acima de ~50T), 30–50% para quem chega.

### 8.3 Prévia no ponto de calibre (sonda; melhor tática, 200 sementes; "0 pistas → 2 pistas")
| Combinação | Magno 114B na noite mediana do complexo (~110B) | Nonato 15,7T na noite mediana do templo (~16,5T) | desafio do Nonato ali (60% da vida) |
|---|---|---|---|
| Boxe Mão rápida | 70% → 70% | 57% → 78% | 9% → 16% |
| Boxe Contragolpista | 93% → 94% | 72% → 82% | 4% → 8% |
| JJ Finalização | 98% → 98% | 53% → 73% | 0% → 2% |
| JJ Por cima | 98% → 98% | 72% → 91% | 5% → 24% |
| MT Canela | 90% → 90% | 52% → 64% | 2% → 8% |
| MT Clinch | 90% → 93% | 69% → 88% | 4% → 12% |
- **Critério 4 (50–80%):** Nonato **cumpre** (52–72%). Magno fica **70–98%** (acima de 80% em 5 de 6): de propósito um pouco mais fácil, é o
  degrau de entrada (como o Lobo); com 0,33 (126B) a Mão rápida cai a 26% (a trava do embalo pesa nela). Alavanca: §11, D5.
- **Desafio do Magno (2 rounds):** 54–92% no ponto de calibre (Mão rápida 58%), por tentativa 87–100% no robô: é o estilo fácil.
- **Desafio do Nonato:** 0–9% no ponto de calibre (raro), 57–65% por tentativa no robô (ele volta pelo desafio já mais forte). O raro é de
  quem volta mais forte, como no Ringue.
- Sem arte: o mesmo motor da briga; não medi (nesta altura todo discípulo tem arte).

### 8.4 A chave na carreira (trilha gravada; 18 linhagens)
| Medida | Valor |
|---|---|
| Chave abre | campanha 14 (p25 12, p75 16) |
| Magno vencido | na **mesma campanha** em que a chave abre (abre→Magno 0, p75 0); noites com ele no cartão até vencer: 2 (p75 2) |
| Nonato vencido | na mesma campanha ou na seguinte (Magno→Nonato 0, p75 0–1); noites até vencer 3 (p75 4); precisa chegar ao templo |
| Nunca até a 20ª | 28% (são as linhagens em que a **chave nem abre**; quem abre, fecha a chave) |
| Noites mundiais por campanha com a chave aberta | 3 (p25 0, p75 5) |
| Aproximação (SUSTO: atento / médio / distraído) | Magno 82 / 68 / 49%; Nonato 59 / 48 / 35% (só lenda +1) |
- **Leitura:** a chave da 10a é **rápida depois de aberta** (1–2 campanhas para os 2 vilões). O "difícil de alcançar" do dono está no destrave
  (cinturão mundial + Ringue + lenda) e na ida ao templo. Se o dono quiser a chave mais longa, a alavanca é o Nonato ×2 (31T: vira "fim de
  estadia no templo"), mas aí o chefe da 10b precisa ir ainda mais alto (D5).

## 9. Contrato de dados e API
### 9.1 `data/ronda.json → nights.world` (gravado; fora do `night_order`)
| Campo | Valor | Uso |
|---|---|---|
| `id` / `kind` | `world` / `world_fight` | kind novo em `RondaData.KINDS` (lógica = a do `ringue_fight`) |
| `name`, `arena` | `world_name`, `arena_noite_mundial` | [ROT] / [ART] (sugestão: terraço do shopping fechado) |
| `locations` | `["elite", "temple"]` | onde a chave luta; o capuz só aparece lá para ela (§2) |
| `requires` | `{world_belts_min: 1, ringue_won: "opp_ringue_vampiro", legend_min: 150}` | §3; `REQUISITOS_WORLD`; ordem do "falta" = esta |
| `entrance_s` | 1,5 | letreiro |
| `clues` | `{ally: "capivarao", max: 2, guard_add: 0,1, lock_add: 0,2}` | §5 |
| `capivarao` | `bust`, `lines {first, empty, unlock, win_1, win_2, loss, boss_clue, album}` | §5 [ROT] |
| `comic` | `cover {id, image, title}`, `pages[] {id, fighter, image, image_rare, title, artist, caption}` | §6.1 [ROT/ART] |
| `hood_spot_by_location` | `{elite: "elite_hood_spot", temple: "temple_hood_spot"}` | juntar a `hood.spot_by_location` ao ligar |
| `fighters[i]` | formato do Ringue + `clue_lines` [3: onde, pista 1, pista 2], `moment`, `signal`, `_doc_calibre` | §4 |
| `fighters[2]` | `{id: night_w3, step: 3, hidden: true}` | "???" (10b) |
- **Para ligar:** `night_order` += `"world"` depois de `"ringue"`; `hood.spot_by_location` += os 2 pontos.

### 9.2 Save (v13, só opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.world` | `{night_w1: {won, lost, first_win_campaign, challenge, clues}, night_w2: {...}}` | a do Ringue; `clues` int 0..`clues.max` (fora = corta); w2 vencido sem w1 = conserta w1 (degrau nunca volta); vencido sem as travas = mantido, com aviso |
| `permanent.black_cat.world_seen` | lista de ids de falas do Capivarão já ditas (`first`, `unlock`, `win_1`...) | lixo removido |
- Degrau atual **não é gravado** (1º sem `won`). Páginas e estilos **derivados** (`won` → página; `challenge` → rara + estilo).
- `foto.gd` já apaga `permanent.black_cat` e `career.black_cat_hood`.

### 9.3 API (módulo novo `scripts/estado/chave_mundial.gd`, var `_mundo_noite`, ou seção no `ringue.gd`; repasses de 1 linha; mapa atualizado)
`chave_mundial_aberta() -> bool`, `chave_mundial_falta() -> String` (`""` | `world_belts_min` | `ringue_won` | `legend_min`; `"city"` fora do
complexo/templo), `chave_mundial_falta_texto()`, `chave_mundial_tem_noite() -> bool` (aberta + degrau ou desafio pendente; é o que liga o relógio do
capuz no `elite`/`temple`), `chave_mundial_degrau() -> int`, `pistas(id) -> int`, `album() -> Array` ([{id, image, rare, title, artist, caption}
| {id, locked}]), `capivarao_fala_pendente() -> String` / `capivarao_fala_dita(id)`; `ronda_ir("world", id)`; o resto reaproveita
`briga_estado`, `briga_previa`, `briga_lutar`, `briga_resultado` e `dossie` (bloco CHAVE MUNDIAL). `alvo(id)` devolve o vilão **com as pistas
aplicadas** (a mesma conta do simulador, `com_pistas`): prévia, luta e motivo usam esse.
- Prêmio da noite (`night_prize`) ganha: `clue_new` (0/1), `clues`, `clue_line`, `comic_page_new` (id ou ""), `comic_rare_new`, `ally_line`.
- Prévia ganha: `clues`, `clues_max`, `clue_effect_line` (só com pista).

## 10. Casos de teste (Programador / QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | sem cinturão mundial, Vampiro vencido, lenda 200 | falta `world_belts_min` |
| T2 | cinturão, Vampiro **não** vencido | falta `ringue_won` |
| T3 | cinturão, Vampiro, lenda 149 | falta `legend_min` |
| T4 | as 3, discípulo no complexo | capuz aparece no relógio; Esconderijo só com a chave; cartão Magno, DEGRAU 1 DE 3 |
| T5 | as 3, discípulo no centro | sem luta mundial no quadro ("SÓ NO COMPLEXO E NO TEMPLO"); SUSTO/brigas/Ringue normais |
| T6 | sem as 3, no complexo/templo | nem capuz, nem relógio (`hood_s` igual) — foto idêntica (critério 1) |
| T7 | perder do Magno 3× | `lost` 3, `clues` 2 (não passa de 2); prévia com a trava a 1,0; capuz gasto; carreira, Legado, FAMA, dias, AQUECIDO iguais |
| T8 | vencer o Magno com 1 pista | página `comic_w1` no álbum, ficha, degrau 2; desafio depois usa 1 pista |
| T9 | desafio cumprido | estilo `world_cartola` no próximo discípulo; página vira `image_rare` |
| T10 | os 2 vencidos e cumpridos | capuz some do complexo/templo (`chave_mundial_tem_noite` falso); "???" no Dossiê |
| T11 | lutas exatas | `tests/data/fase10a_casos.json` (378: sem arte + 6 combinações × 2 vilões × 0/1/2 pistas × 3 tamanhos × táticas, semente 77, `win/ko/t_ko/pct/challenge` e `chance_200`) |
| T12 | prévia honesta | 1.000 lutas por vilão e nº de pistas: real a ±5 pontos da prévia |
| T13 | gravação única | fechar no meio: nada duplicado nem perdido (pista inclusive) |
| T14 | momentos | lençol do Magno e luzes do Nonato: mesma semente, mesmo resultado, puláveis |
| T15 | critério 2 | mesmo save no complexo, com e sem a noite: só `permanent.black_cat`, `career.black_cat_hood` e o dinheiro da Lanterna mudam |
| T16 | save sujo | `clues` 9, w2 sem w1, id desconhecido → validação do §9.2 |
| T17 | `legend_line_due` | subir lenda na noite mundial não grava fala 7/8 (não há nível 7) |

## 11. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Onde a chave luta | **Só no complexo e no templo** (capuz volta lá só para ela, com relógio parado quando não há o que fazer); na cidade o cartão diz "SÓ NO COMPLEXO E NO TEMPLO" | lutar em qualquer local (os vilões teriam que ser medidos para a cidade, e a cidade já tem SUSTO, brigas e Ringue) |
| D2 | Trava do Ringue | **Vampiro vencido**: chave abre na campanha 14, 28% sem abrir até a 20ª | campeão do Ringue (texto do escopo): **67%** sem abrir até a 20ª no robô de hoje (o começo adiantado da 9c2 tirou as noites da cidade) |
| D3 | "Lenda acima da do Ringue" | **`legend_min` 150** (contador cru, como o Apagão) | nível 7 novo: bate no canal das falas 7/8 do campeão do Ringue e pede recorte/rua novos |
| D4 | Papel do Capivarão | **Abre cada degrau (pista de onde) + pista da revanche**: cada derrota dá 1 pista (até 2) que afrouxa a passiva do vilão **só à noite** | só lore (as pistas viram 1 linha na ficha, sem efeito) |
| D5 | Força dos vilões | **Magno 114B (vilão do complexo), Nonato 15,7T (vilão do templo)**: a chave fecha 0–1 campanha depois de abrir | Nonato ×2 (31T): chave mais longa (fim de estadia no templo), e o chefe da 10b sobe junto; Magno ×1,1 (126B) põe 5 de 6 na faixa 50–80%, mas a Mão rápida cai a 26% |
| D6 | Mecânica dos 2 | **Magno = trava do embalo nos 6 jeitos ×0,6** (some e o combo quebra; sinal SUMIU! com a cartola tremendo antes); **Nonato = guarda de 2 rounds ×0,5** (brilho: o soco atravessa; depois "O BRILHO APAGOU") | Magno com guarda de 1 round (some = não apanha no 1º round) e Nonato com a leitura do Bento (repetiria o Bento) |
| D7 | Desafios | **Magno: até 2 rounds** (fácil, 1º estilo); **Nonato: 60% da vida** (raro no ponto de calibre) | Nonato 70% (mais raro); Magno 60% da vida |
| D8 | Páginas de quadrinho | **1 imagem por vilão + versão rara com o desafio**, álbum no Esconderijo | só a versão normal (menos arte) |

## 12. Resumo
- **Chave mundial** no complexo e no templo: o capuz volta lá **só para ela**; mesmas regras do Ringue (opcional, relógio parado, `_rng_ronda`,
  atributos crus, lenda 1–4, perder só gasta o capuz). Destrave: **cinturão mundial + Vampiro + lenda 150**, abre na **campanha 14** (p25 12,
  p75 16).
- **Magno Sumiço** (122B depois do B3, RÁPIDO frágil, trava do embalo ×0,6 em todos os jeitos; desafio 2 rounds) é o vilão do complexo: 70–98% na noite
  mediana de lá. **Seu Nonato** (15,7T, RESISTENTE, guarda "brilho" 2 rounds ×0,5; desafio 60% da vida) é o vilão do templo: **52–72%** na
  noite mediana de lá. A chave fecha 0–1 campanha depois de abrir.
- **Capivarão:** abre cada degrau com a pista de onde e dá **1 pista por derrota** (até 2) que afrouxa a passiva só à noite: +8 a +22 pontos
  no Nonato; no Magno, depois do B3, −20% de agilidade por pista (+6 a +41 pontos).
- **B3:** lençol na entrada (100% das lutas) e sumiço com aviso de 1 s no 1º ataque dele, a cada 3 ataques e em toda esquiva: sumiço
  visível em 100% das lutas no ponto de calibre (o 1º aos 0,9 s). Magno 122B, mediana 79%.
- **Prêmios só visuais:** ficha, **página de quadrinho** (rara com o desafio), estilo. **Teto = o da 9c2 (8,4–8,7%)**: a noite não dá economia.
- **Achado:** com o começo adiantado da 9c2 o campeão do Ringue ficou longe (67% sem até a 20ª); por isso a trava pede o Vampiro (D2).


## Decisão do dono (2026-12-09)
Aprovado D1 a D8 pela recomendação, inclusive D2 (a trava é o Vampiro vencido). A amostra ajustada também foi aprovada: coelho menor, sentado na beira do ringue; Nonato sem relógio.

## 13. B3 do QA: o Magno tem que se mostrar em toda luta (revisão de 2026-12-09)
**O problema (QA, motor real):** as lutas do Magno duram 3–6 s. O SUMIU! só saía quando a trava do embalo segurava um golpe (0–10% das
lutas), o lençol só entrava se a luta passasse da virada do round 1 (6,83 s; ~10% das lutas) e a pista valia +0 a +4 pontos. O dono pediu
visual impactante e "jogo gostoso que faça sentido": o jogador tem que **ver o que o Magno é** em quase toda luta.

**Decisão:** o que é o Magno passa a ser mostrado em **eventos que toda luta tem** (só tela; resultado e semente iguais), a pista ganha peso
de verdade e a força sobe um pouco para a prévia continuar na faixa.

### 13.1 Lençol na entrada (`moment.when: "entrance"`)
- O lençol vira **a entrada do Magno**: depois do letreiro, com o relógio parado (`_pre`), o lençol cobre o ringue, a arena "muda de lugar"
  por `sheet_s` **1,0 s** e o Magno aparece de baixo do lençol, já de cartola tremendo. **100% das lutas** têm.
- Pulável como toda entrada; depois da 1ª vitória sobre ele, `sheet_s_short` **0,6 s**.
- Some o gatilho da virada do round 1 (e a regra "só se a luta passa de 6,83 s").

### 13.2 Sumiço garantido cedo (`signal.opening_trick`, `trick_every`, `dodge_is_vanish`)
Os sumiços passam a ser mostrados em 4 casos (todos são eventos que o motor já gera; nada muda na luta):
| Caso | Evento do motor | Na tela |
|---|---|---|
| 1. Truque de abertura | **1º ataque dele** na luta (`who == 1`) | cartola treme `tell_s` 1,0 s antes; fumaça, ele some, reaparece do outro lado do jogador e o golpe cai (acerto, crítico ou erro, como o evento diz); sinal **SUMIU!** |
| 2. Truque de ritmo | depois, **1 a cada `trick_every` = 3 ataques dele** (o 4º, o 7º...) | igual ao 1 (é o "padrão legível": quem conta, sabe quando vem) |
| 3. Esquiva | **toda esquiva dele** (evento `dodge` com `who == 0`) | fumaça no lugar, o soco do jogador passa no vazio, ele reaparece no mesmo ponto; SUMIU! |
| 4. Trava | acerto segurado pela trava do embalo (`opp_block`) | SUMIU! como já era |
- **O aviso de 1 s antes vale para os 4.** Se o sumiço cai antes de 1 s de luta (o 1º ataque dele vem em ~0,9 s), o tremor começa no fim da
  entrada (relógio ainda parado) e continua na luta. Entre dois avisos, no mínimo 1,2 s: um truque de ritmo que cairia em cima de outro
  sumiço é pulado (não sobrepõe).
- **Medido** (`fase10a_sim.py b3`, 200 sementes, melhor tática): na noite mediana do complexo **100% das lutas** têm sumiço visível, o 1º em
  **0,9 s**, **2,4 a 4,1 sumiços por luta**. Com o jogador 2× mais forte (a luta acaba em 2,5–4,4 s): **92–100%** das lutas, o 1º em 0,9–1,8 s.
  (Antes: só as esquivas reais, 6–77% das lutas e o 1º perto dos 4–5 s.)

### 13.3 Força do Magno: 114B → **122B** (36,6B / 61B / 24,4B; mesma forma RÁPIDO frágil)
| Combinação | Prévia 0 / 1 / 2 pistas (antes, 114B, sem o corte) | Prévia 0 / 1 / 2 pistas (agora, 122B) | Duração média (s) | Desafio 2 rounds |
|---|---|---|---|---|
| Boxe Mão rápida | 70 / 70 / 70% | **36 / 77 / 100%** | 7,0 | 36% |
| Boxe Contragolpista | 93 / 94 / 94% | 79 / 96 / 100% | 12,8 | 12% |
| JJ Finalização | 98 / 98 / 98% | 92 / 98 / 100% | 13,8 | 14% |
| JJ Por cima | 98 / 98 / 98% | 92 / 98 / 100% | 14,8 | 6% |
| MT Canela | 90 / 90 / 90% | 68 / 87 / 98% | 13,0 | 4% |
| MT Clinch | 90 / 92 / 93% | 74 / 93 / 98% | 11,0 | 42% |
| **Mediana** | 93% | **79%** (36–92%) | | |
- Noite mediana do complexo (vetor do Pião × 1,6 ≈ 110B), melhor tática. A mediana volta para a faixa 50–80%. A luta ficou um pouco mais
  longa (7–15 s com a melhor tática), como o dono aceitou.
- **Boxe Mão rápida fica em 36%**: o Magno ágil é o pior adversário dela (a Mão rápida depende de agilidade). É o caso em que a pista mais
  ajuda (1 pista: 77%). Aceito como "o mágico que dá trabalho ao boxeador rápido"; se o dono não quiser, a alavanca é voltar a 118B (Mão
  ~50%, mediana ~86%).
- O desafio (até 2 rounds) ficou mais difícil: 4–42% no ponto de calibre (era 54–92%). Fica como o estilo "médio" da chave.

### 13.4 A pista do Magno ganha peso: **−20% de agilidade por pista** (`fighters[0].clue.agility_cut` 0,2)
- "O Capivarão viu: a cartola treme antes. Você sabe onde ele volta." Cada pista tira 20% da **agilidade** dele (1 pista ×0,8; 2 pistas ×0,6),
  além do afrouxar da trava que já existia (`clues.lock_add`). Só à noite, prévia honesta.
- **Vale +6 a +41 pontos com 1 pista** (Mão rápida 36 → 77%) e deixa a luta "ganha" com 2 (96–100%). Antes valia +0 a +4.
- Com menos agilidade ele também **esquiva menos** (menos sumiços do caso 3); os truques 1, 2 e 4 continuam: o jogador ainda vê o mágico.
- O Nonato não muda (a pista dele já valia +8 a +22).

### 13.5 O que o código precisa mudar (o Designer não editou código; o Produtor repassa)
| Onde | Mudança |
|---|---|
| `scripts/estado/chave_mundial.gd` (onde monta o vilão com as pistas, o `alvo`/`com_pistas` do jogo) | depois do `lock_add`/`guard_add`: se o vilão tem `clue.agility_cut` > 0 e `n` pistas, **agilidade × (1 − agility_cut × n)** (mínimo 0). Vale para prévia, luta, motivo da derrota e risco. É a mesma conta de `magno_agil()` no simulador |
| `ui/luta_mundo.gd` `agendar()` | com `moment.when == "entrance"`: tocar o lençol **na entrada** (fase `_pre`, relógio parado), depois do letreiro, por `sheet_s` (ou `sheet_s_short` se `won ≥ 1`); apagar o gatilho em `round_length` e o "a luta acaba antes" |
| `ui/luta_mundo.gd` `avisar()` + quem chama | montar a lista de sumiços da luta a partir de `luta.result` / eventos: 1º ataque dele, depois 1 a cada `trick_every`, toda esquiva dele (`dodge` com `who == 0`) e todo `opp_block`; para cada um, cartola treme em `max(t − tell_s, 0)` (antes de 0 = começa no fim da entrada) e no `t` a fumaça + sumir/reaparecer + sinal SUMIU!; pular o truque de ritmo se ficar a < 1,2 s de outro |
| `ui/tela_luta.gd` | o "reaparecer do outro lado": trocar a posição do Magno por 0,25 s no golpe do truque (só sprite; o evento de dano é o mesmo) |
| `ui_texts.json` [ROT] | `night_w1_clue_effect`: "A CARTOLA TREME ANTES: ELE SOME MENOS" (a linha da prévia com pista) |
| `tests/test_fase10a.gd` | os casos novos (`tests/data/fase10a_casos.json`, 378) trazem `opp` com a agilidade já cortada; o teste deve montar o Magno com o corte (vai falhar até a 1ª linha da tabela entrar) |
| `tools/ui/audit` / QA | `qa_10a_luta_real.gd --blocos`: conferir lençol em 100% e SUMIU! em ≥ 90% das lutas |

### 13.6 Dados mudados (só o Magno, `data/ronda.json → nights.world.fighters[0]`)
`strength` 36,6B, `agility` 61B, `endurance` 24,4B; `clue {agility_cut 0,2}`; `moment {id sheet, when entrance, sheet_s 1,0, sheet_s_short 0,6}`;
`signal {block_text, tell_s 1,0, opening_trick true, trick_every 3, dodge_is_vanish true}`. Casos exatos regenerados. Simulador: seção nova
`b3` (`SIM_B3_FAT`, `SIM_B3_SOMAS`, `SIM_B3_FORMAS`, `SIM_B3_CORTE`).
- **Teto:** nada muda (a noite continua sem economia; só a noite ficou diferente). A chave na carreira também não muda de forma: o Magno
  continua caindo na campanha em que a chave abre (a 1,07× da força o "ponto do complexo" anda poucos segundos).
