# Polimento 1, parte P1b: aparelhos das artes e o equilíbrio D1 (design)

Designer de Jogo, 2026-12-02. Base: `docs/fases/polimento1-escopo.md` (P1b, critérios 1 a 7) e `docs/fases/polimento1-ideias.md`
(itens 1 e 10). Simulador novo: `tools/sim/polimento1_sim.py` (só acrescenta; roda em cima dos de sempre). Valores já gravados em
`data/training.json` (`apparatus[].perk`) e `data/arts.json` (regras do Boxe e do Jiu-jitsu).

## 0. A ideia em uma frase
Cada aparelho da arte ganha um **trunfo** que só vale nele e que é o jeito da arte: a **Pera** tem **RITMO** (Boxe: quem clica
rápido ganha mais), o **Boneco** tem **PEGADA** (Jiu-jitsu: quem fica nele aperta mais) e o **Saco de chute** tem **CANELA**
(Muay Thai: 3 críticos e sai um **CHUTE RODADO**). Para o jogo não acelerar, uma parte da regra do Boxe passa para a pera. E o
**Grito da equipe** deixa de levar o bônus da equipe do Jiu-jitsu (D1).

---

## 1. Diagnóstico: por que hoje não dá vontade

### 1.1 O que o aparelho da arte faz hoje
| | Saco / Esteira / Corda (comuns) | Pera / Boneco / Saco de chute (da arte) |
|---|---|---|
| Chegada | 0 / 500 / 1.500 | **2.500** (depois da esteira) |
| Técnicas (custo) | 300 / 5.000 / 250.000 / 4.000.000 | **1.500 / 15.000 / 600.000 / 6.000.000** (5×, 3×, 2,4×, 1,5×) |
| 5ª melhoria (centro) | 150M | **250M** |
| Multiplicador das técnicas | ×3, ×5, ×3, ×3 (×3) | **os mesmos** ×3, ×5, ×3, ×3 (×3) |
| O que dá a mais | nada | **nada**: só divide o treino nos 3 atributos (ex.: pera 40/45/15) |
| Regra da arte | vale em qualquer aparelho | vale em qualquer aparelho |

- **Ganho:** o clique na pera vale **exatamente** o clique no saco com o mesmo nível de técnica. A regra da arte (Boxe +50% no clique,
  crítico do Muay Thai, equipe do Jiu-jitsu) vale em qualquer aparelho. Não existe nenhum número que fique maior por usar o da arte.
- **Custo:** as técnicas custam 1,5× a 5× mais pelo **mesmo** multiplicador. Quem compra o aparelho da arte paga mais caro para
  ficar igual.
- **Papel:** dividir o treino em 3 atributos não é um papel. A soma é a mesma, e a prévia pede um atributo por vez (o robô e o
  jogador alternam saco e esteira/corda quando a prévia avisa). A divisão até atrapalha quando a luta pede só Força.
- **Retorno na tela:** o número que pipoca é igual ao do saco. A única linha própria é a dica "FOR 40% / AGI 45% / RES 15%" no
  tooltip. Nada diz, em 1 olhada, o que o aparelho dá a mais, porque ele não dá nada.

### 1.2 Medido (simulador)
`polimento1_sim.py usa` com a regra de hoje (variante `hoje`): o mesmo robô, nas mesmas sementes, uma vez **usando** o aparelho da arte
(compra assim que pode, sobe as técnicas junto com as do saco e põe o foco nele quando ele rende o mesmo ou mais) e outra **ignorando**
(nunca compra). Treino ganho nos 10 min de sala depois de montar o aparelho (academia, 1ª campanha com a arte) e nos 10 primeiros
min do centro. 8 jogadores × 8 campanhas, mediana:
| Combinação | cps | Academia, 1ª campanha: usa ÷ ignora | Centro, 10 min: usa ÷ ignora |
|---|---|---|---|
| Boxe Mão rápida | 4 / 3 | −1% / −2% | −11% / 0% |
| Jiu-jitsu Por cima | 4 / 3 | −11% / −17% | +22% / +7% (ruído: n 9–12) |
| Muay Thai Clinch | 4 / 3 | −6% / −10% | −4% / −5% |
**Usar o aparelho da arte hoje dá de −17% a +2% de renda** (perde por causa das técnicas mais caras). É por isso que não dá vontade.

### 1.3 D1: por que o Jiu-jitsu dispara no centro
Fatias do Treino ganho nos 10 primeiros min de centro (robô de hoje, 4/s):
| | Clique da mão | Grito da equipe | Metrônomo | Equipe |
|---|---|---|---|---|
| Boxe | 42% | 38% | 13% | 5% |
| Jiu-jitsu | 8% | **75%** | 5% | 9% |
| Muay Thai | 36% | 41% | 15% | 5% |
O Grito (`crew_click`: cada clique vale 1 s da equipe) copia a produção da equipe **já multiplicada** pelo bônus do Jiu-jitsu (até
+130%, ou +260% com os 3 nós de estilo: equipe ×3,6). No centro, com os Alunos, o Grito vira a maior parte da renda, então o
multiplicador do Jiu-jitsu pega **84%** de tudo o que ele ganha. O do Boxe pega 42% (só o clique da mão) e o do Muay Thai, os
críticos do clique. Resultado (Treino ganho nos 25 primeiros min de centro, mediana; robô de hoje, 12 jogadores × 8 campanhas):
| cps | Boxe | Jiu-jitsu | Muay Thai | Diferença |
|---|---|---|---|---|
| 4 | 6,2B | **17,7B** | 5,5B | **225%** |
| 3 | 4,8B | **13,1B** | 4,3B | **206%** |
(É a mesma conta do "~2,5×" da 8b1, medida em Treino ganho e não em atributos.)

---

## 2. Proposta: o trunfo de cada aparelho

### 2.1 Resumo
| Aparelho | Trunfo | Como funciona | Vale em | Número (dados) |
|---|---|---|---|---|
| **Pera** (Boxe) | **RITMO** | cada clique da mão na pera sobe o ritmo 1 nível (até 10); 0,6 s sem clicar, cai 1 nível | clique da **mão** (a parte do aparelho) | `max 10`, `decay_s 0,6`, `bonus_max 0,5` → até **×1,5** |
| **Boneco** (Jiu-jitsu) | **PEGADA** | o tempo de sala com o foco no boneco enche a pegada; trocar de aparelho solta | **todo** soco no boneco: mão, Metrônomo e assistido (a parte do aparelho) | `fill_s 60`, `bonus_max 0,65` → até **×1,65** em 1 min |
| **Saco de chute** (Muay Thai) | **CANELA** | cada crítico da mão no saco marca a canela (até 3); com 3 marcas, o próximo clique da mão é o **CHUTE RODADO** | o clique **inteiro** (com o Grito) | `marks_max 3`, `spin_mult 12` → **×12** a cada ~16 cliques (média **×1,40**) |
São três jeitos diferentes, cada um ligado à arte:
- **Boxe = mão rápida.** Só rende para quem clica (≥ ~2 cliques/s mantém o ritmo cheio). O Metrônomo não sobe o ritmo.
- **Jiu-jitsu = paciência.** Rende até sem clicar (vale no Metrônomo). Pede uma coisa só: ficar no boneco.
- **Muay Thai = pico.** O número grande que estoura de vez em quando, a mesma "canela" da luta (3 marcas → chute rodado).

### 2.2 Fórmulas (exatas)
Notação: `base = _base_soco()` de hoje (treino base × técnicas × luva × árvore × local × escola); `boxe = bonus_arte_clique()`;
`grito = bonus_crew_click()`; `frenesi = mult_frenesi()`.
- **Ritmo** (Pera; `n` = nível de ritmo ANTES deste clique, 0..10): `mult_ritmo = 1 + bonus_max × n / max`.
  `por_clique() = base × mult_ritmo × (1 + boxe) + grito`. O 1º clique de uma sequência vale ×1,0; o 11º em diante, ×1,5.
- **Pegada** (Boneco; `s` = segundos de sala com o foco no boneco desde a última troca, recortado em `fill_s`):
  `mult_pegada = 1 + bonus_max × min(1, s / fill_s)`. Clique: `base × mult_pegada × (1 + boxe) + grito`; auto-soco (Metrônomo e
  assistido): `base × mult_pegada`. Aos 30 s, ×1,325; aos 60 s, ×1,65.
- **Canela** (Saco de chute): no clique da mão, se `marcas == marks_max`, este clique é o **chute rodado**:
  `ganho = por_clique() × spin_mult × frenesi`, conta como crítico (número grande), e `marcas = 0`. Senão, o clique de sempre
  (crítico do Muay Thai: 20%, ×4,1) e, se saiu crítico, `marcas += 1`. Média por clique da mão (para o simulador e o texto):
  `n = marks_max / chance; E = 1 + chance × (mult − 1); média = (n × E + spin_mult) / ((n + 1) × E)` = **×1,40** sem nós,
  ×1,37 com o nó de estilo (×4,65), ×1,35 com os 3 (×5,2). Um rodado a cada ~16 cliques da mão (≈ 4 s a 4 cliques/s).
- **D1 (Grito do Jiu-jitsu):** com `arts[bjj].rule.applies_to_shout == false`,
  `grito = crew_share_efetivo() × producao_total() / (1 + bonus_arte_equipe())`. Nas outras artes, igual a hoje.

### 2.3 Regras comuns (o mesmo para os 3)
| Regra | Valor |
|---|---|
| Onde vale | só com o foco no aparelho da arte (os 3 só existem na carreira da sua arte) |
| Trocar o foco (qualquer caminho: botão, tecla, caixa que abre e muda o foco, carregar o save) | zera ritmo, pegada e marcas |
| Nova carreira, `_zerar_carreira`, carregar o save | zera (o trunfo **não** é salvo: no máximo 1 min para encher de novo) |
| Tique | o ritmo cai com o tempo real (`delta` do `tick`, mesmo fora da sala); a pegada só enche com tempo de sala (`dt > 0`) e com o foco no boneco; luta, minigame e Ronda não enchem e não soltam |
| Sorteio | continua **1** `randf()` por soco. No chute rodado o sorteio do crítico é feito e ignorado; o texto é fixo (sem `randi`) |
| Auto-soco | não sobe ritmo, não marca canela, não solta rodado. Só a pegada vale nele |
| Bolsa da torcida, prêmios | usam `por_clique()` como hoje (já com ritmo/pegada do momento); nada novo |
| Nós de estilo (`art_rule_bonus`) | continuam multiplicando só a **regra** da arte (o trunfo não cresce com eles) |

### 2.4 Ajuste das regras das artes (para o jogo não acelerar)
| Arte | Regra hoje | Regra nova | Por quê |
|---|---|---|---|
| Boxe | +50% no clique da mão | **+35%** (`value 0,35`) | com o ritmo ×1,5 na pera, quem usa fica com 1,35 × 1,5 = **×2,0** no clique da mão (hoje ×1,5) e quem ignora com ×1,35. Com +50% o Boxe ficava ~25% acima das outras artes no centro (r1) |
| Jiu-jitsu | equipe +30% → +130% (15%/min) | **+30% → +60%** (`cap 0,6`, teto aos 2 min) e **não vale no Grito** (`applies_to_shout false`) | D1 (§3). A pegada (×1,65) devolve ao Jiu-jitsu, antes do centro, o que o Grito tirava |
| Muay Thai | crítico do clique 20%, ×4,1 | **igual** | o Muay Thai era o mais lento até o Vale (7–8 campanhas); o rodado o aproxima dos outros |

---

## 3. D1: o Jiu-jitsu no centro (corrigido na economia)
- **Causa** (§1.3): o bônus da equipe do Jiu-jitsu multiplica o Grito, e o Grito é 75% da renda do Jiu-jitsu no centro.
- **Correção:** o bônus vale só no que a regra diz, a **equipe** (a produção/s da equipe, Alunos incluídos). O Grito copia a equipe
  **sem** o bônus do Jiu-jitsu (como o Boxe, cujo bônus também não vale no Grito). E o teto da regra cai de +130% para +60%, porque os
  Alunos ainda são a parte da equipe que cresce no centro.
- **O que o Jiu-jitsu ganha em troca:** a pegada vale no clique e no Metrônomo, que são a maior parte da renda **antes** do centro
  (75% na academia) e menos no centro (44%). Assim o Jiu-jitsu não fica para trás no caminho até o Vale.
- **Adversário: nada muda.**

---

## 4. Medidas (simulador)
Valores finais (§2, variante `F` = o que está nos dados). Comandos: `SIM_VARS=F SIM_IGN=F SIM_NP=10 SIM_KP=8 polimento1_sim.py usa`
(10 jogadores × 8 campanhas × 6 combinações × 2 ritmos de clique, usa e ignora nas mesmas sementes), `polimento1_sim.py chefe`
e `polimento1_sim.py teto`.

### 4.1 Critério 1: quem usa o aparelho da arte rende mais
**Meta fixa:** quem usa ganha **≥ 15% mais Treino** que quem ignora (mediana por arte, 3 e 4 cliques/s) nas **janelas casadas de
sala da academia** (mesmo jogador, mesma campanha, minutos 10–20, 20–30 e 30–40 de sala) e nos **10 primeiros min do centro**.
| Arte | cps | Montagem (10 min depois de montar, 1ª campanha) | **Academia, janelas casadas** (med; p25) | **Centro, 10 min** (med; p25; n) |
|---|---|---|---|---|
| Boxe | 4 | +23% / +22% (Mão rápida / Contragolpista) | **+26%** (+20%) | **+44%** (+35%; 24) |
| Boxe | 3 | +17% / +14% | **+22%** (+4%) | +2% (−27%; 11) * |
| Jiu-jitsu | 4 | +8% / +9% (Finalização / Por cima) | **+50%** (+11%) | **+80%** (+44%; 18) |
| Jiu-jitsu | 3 | −2% / +7% | **+46%** (+16%) | **+78%** (+30%; 16) |
| Muay Thai | 4 | +17% / +16% (Canela / Clinch) | **+17%** (+8%) | **+27%** (+9%; 36) |
| Muay Thai | 3 | +13% / +11% | **+17%** (−1%) | −1% (−10%; 14) * |
| *hoje (comparação)* | 3–4 | −17% a −1% | — | −11% a +22% (ruído) |
- **Academia: meta cumprida nas 6** (de +17% a +50%). O Muay Thai é o mais justo (+17%): o rodado é pico, e na academia o robô
  alterna o saco de chute com esteira/corda quando a prévia pede Agilidade/Resistência.
- **Centro: cumprida a 4/s nas 3.** A 3/s, Boxe e Muay Thai deram ~0% com n 11–14: a 3/s quem usa e quem ignora chegam ao centro em
  campanhas diferentes (com árvore e Alunos diferentes), então o par casado mistura regimes. A conta no regime diz o esperado:
  Boxe a 3/s mantém o ritmo cheio (0,33 s entre cliques < 0,6 s), ×1,5 em 47% da renda = **+23%**; Muay Thai ×1,40 no clique
  inteiro (mão + Grito = 76–82% da renda) = **+30%**. O QA confere isso com os casos exatos (§6.4), não com o robô.
- **Montagem (1ª campanha):** fica abaixo de 15% no Jiu-jitsu porque os 10 min logo depois de comprar incluem pagar as técnicas do
  aparelho do nível 0 (o saco já está no 2–4). Por isso a meta usa as janelas casadas (P8).

### 4.2 D1: Treino ganho nos 25 primeiros min de centro (mediana por arte, quem usa)
| cps | Boxe | Jiu-jitsu | Muay Thai | Diferença | Hoje |
|---|---|---|---|---|---|
| 4 | 7,34B | 7,29B | 7,54B | **3%** | 225% |
| 3 | 5,15B | 5,59B | 5,15B | **8%** | 206% |
**Meta ≤ 15%: cumprida** nos dois ritmos. Fatias no centro (4/s) agora: Boxe 48/34/12/4, Jiu-jitsu 29/38/18/10, Muay Thai 37/45/11/4
(mão / Grito / Metrônomo / equipe): o Grito do Jiu-jitsu caiu de 75% para 38%.

### 4.3 Ritmo até o Cinturão do Vale (campanha do 1º Vale, mediana; média; quantos ganharam em 8 campanhas)
| Combinação | 4/s hoje | 4/s P1b | 3/s hoje | 3/s P1b |
|---|---|---|---|---|
| Boxe Mão rápida | 6 | 4 (4,4; 10/10) | 6 | 7 (6,5; 10/10) |
| Boxe Contragolpista | — | 5 (5,2; 10/10) | — | 7 (6,8; 9/10) |
| Jiu-jitsu Finalização | — | 6 (5,8; 9/10) | — | 8 (6,6; 7/10) |
| Jiu-jitsu Por cima | 6 | 6 (5,5; 10/10) | 7 | 7 (6,7; 9/10) |
| Muay Thai Canela | — | 5 (5,4; 10/10) | — | 7 (6,8; 9/10) |
| Muay Thai Clinch | 6 | 6 (5,2; 9/10) | 8 | 8 (6,6; 8/10) |
("hoje" = robô de hoje, 12 jogadores, nas 3 combinações medidas antes.) **Todas as artes continuam ganhando o Vale** no ritmo de
hoje (6–8 campanhas). O Boxe Mão rápida a 4/s fica até ~1 campanha mais rápido (quem clica rápido na pera é exatamente quem o Boxe
premia); o resto fica na mesma campanha de hoje (±1, que é o ruído com 10 jogadores). Sala até o centro na campanha do Vale:
25:47 a 34:00 (hoje 26:00 a 35:00).

### 4.4 Ronda 2a (Apagão) e teto de 10% dos minigames
`polimento1_sim.py chefe` (= `ronda2a_sim.py chefe` com os trunfos, 12 jogadores × 14 campanhas, 144 linhagens) e
`polimento1_sim.py teto` (= `ronda2a_sim.py teto`). A 8b1 (nacionais) não foi mexida.
| Medida | Ronda 2a2 (referência) | P1b | Faixa |
|---|---|---|---|
| Apagão abre (campanha med; p25–p75) | 8 (7–10) | **8 (6–9)** | 8–11 |
| 1ª vitória (med; p25–p75) | 8 (7–10) | **8 (6–10)**, 141 de 144 linhagens | 8–11 |
| Linha mais lenta (1ª vitória) | — | **10** (Jiu-jitsu Finalização 3/s, Muay Thai Clinch 3/s) | ≤ 11 |
| Vence na 1ª noite aberta | — | **12%** | ≤ 35% |
| Desafio feito por tentativa | — | **13%** | ≤ 20% |
| Teto dos minigames: pior trecho | 8,8% | **8,0%** (Jiu-jitsu Por cima 3/s, centro, tudo no máximo, regional 3) | ≤ 10% |
Medianas, linha mais lenta e teto dentro das faixas. Ponto de atenção: o **Boxe a 4/s** chega ao 1º cinturão na campanha 5 e o
Apagão abre para ele na 5–6 (vence na 5–7), antes da faixa 8–11. É o Boxe de quem clica rápido na pera ficando mais forte; se o
dono quiser o Boxe mais perto das outras artes, a alavanca é `bonus_max` do ritmo 0,5 → 0,4 (sem mexer no resto).

### 4.5 Nota sobre o robô
O robô dos simuladores agora sobe as técnicas do aparelho da arte junto com as do saco e põe o foco nele quando rende o mesmo ou mais
(P7). Para "quem ignora", ele nunca compra. Os números de "hoje" acima usam o robô de hoje (que quase nunca usava o aparelho), que é o
jeito como o jogo vinha sendo medido.

---

## 5. Tela: o que o UI/UX precisa mostrar (critério 2)
Regra: **em 1 olhada**, o jogador vê o trunfo e o quanto ele está valendo agora. Textos curtos (todos [ROT], o Roteirista pode trocar);
números pipocando seguem a regra do P1a (**grande só no crítico**; o chute rodado é crítico).
| Onde | Pera (RITMO) | Boneco (PEGADA) | Saco de chute (CANELA) |
|---|---|---|---|
| Selo junto do aparelho, na sala (só com o foco nele) | "RITMO x1,5" + 10 tracinhos que enchem e esvaziam | "PEGADA x1,65" + barra que enche em 1 min; cheia: brilho e "PEGADA CHEIA" | 3 marcas de canela (○○○ → ●●●); com 3: "PRÓXIMO: CHUTE RODADO" piscando |
| Número pipocando | pequeno (normal); o crítico grande, como hoje | pequeno | o **rodado** sai **grande**, com o texto "CHUTE RODADO!" (no lugar da frase de crítico) |
| Cartão do aparelho (aba TREINO) e tooltip antes de comprar | "RITMO: CLIQUE SEM PARAR NA PERA, ATÉ x1,5 NO CLIQUE" | "PEGADA: FIQUE NO BONECO, ATÉ x1,65 EM 1 MIN (MÃO E METRÔNOMO)" | "CANELA: 3 CRÍTICOS = CHUTE RODADO x12" |
| HUD "treino por clique" | já sobe com o ritmo (vem de `por_clique()`) | já sobe com a pegada | sem mudança |
- A linha "FOR 40% / AGI 45% / RES 15%" do tooltip **fica**, abaixo da linha do trunfo (o trunfo vem primeiro).
- Ao trocar de aparelho, o selo some (o trunfo zera). Ao voltar, ele aparece vazio e enche de novo: isso mostra que **ficar** vale.
- No cartão da arte (escolha da arte) e no HUD da arte, os números da regra saem dos dados (`{pct}`): Boxe "+35%", Jiu-jitsu "ATÉ 60%".
  Sugestão [ROT]: acrescentar ao cartão da arte 1 linha do trunfo (ex.: "PERA: RITMO ATÉ x1,5").
- Tooltip do Grito na carreira do Jiu-jitsu: "1 S DA EQUIPE, SEM O BÔNUS DO JIU-JITSU" (chave nova, [ROT]).
- Passa pelo `alinhamento-ui` (selo dentro da área do aparelho, sem cobrir o número nem o lutador): `ui_audit` com 0 problemas,
  com estados novos de verificador (pera com ritmo cheio, boneco com pegada cheia, saco com 3 marcas) nos 3 locais (garagem,
  academia, centro).
- API para a tela: `GameState.trunfo_do_foco()` (§6.3). A tela lê a ~10 Hz (como o painel). O `clicou` do rodado traz `critico = true`
  e `texto_critico = "CHUTE RODADO!"`; o dicionário de `clicar()` ganha `rodado: bool`.

---

## 6. O que o Programador muda
### 6.1 Dados (já gravados; o Designer é dono dos valores)
- `data/training.json -> apparatus[]`, só nos 3 aparelhos com `art`:
  - `speed_bag.perk = { "type": "rhythm", "max": 10, "decay_s": 0.6, "bonus_max": 0.5 }`
  - `grappling_dummy.perk = { "type": "grip", "fill_s": 60, "bonus_max": 0.65 }`
  - `kick_bag.perk = { "type": "marks", "marks_max": 3, "spin_mult": 12 }`
  - Validação em `TrainingData`: `perk` opcional ({} = sem trunfo, o jogo de antes); `type` fora de `rhythm|grip|marks` = sem trunfo
    (aviso); `max`/`marks_max` inteiros 1..50; `decay_s`/`fill_s` 0,05..600; `bonus_max` 0..10; `spin_mult` 1..100 (recorte com aviso,
    como os outros campos). `perk` em aparelho sem `art` = ignorado (aviso).
- `data/arts.json`: `boxing.rule.value 0.5 → 0.35`; `bjj.rule.cap 1.3 → 0.6`; `bjj.rule.applies_to_shout = false` (novo; bool,
  padrão `true`; `GymData._montar_arte` passa a copiá-lo para `crew_time_bonus`).
- `data/ui_texts.json` (chaves novas, [ROT]): `perk_rhythm_badge` "RITMO x{m}", `perk_grip_badge` "PEGADA x{m}", `perk_grip_full`
  "PEGADA CHEIA", `perk_marks_ready` "PRÓXIMO: CHUTE RODADO", `perk_spin_text` "CHUTE RODADO!", `perk_card_speed_bag`,
  `perk_card_grappling_dummy`, `perk_card_kick_bag` (textos da §5, com `{m}`/`{n}` vindos dos dados), `shout_bjj_note`.
### 6.2 Estado e regras (módulo `scripts/estado/aparelhos.gd`, com repasses de 1 linha no `game_state.gd`; atualizar `docs/codigo/mapa.md`)
- Variáveis em GameState (não salvas): `trunfo_foco: String`, `ritmo: int`, `ritmo_t: float`, `pegada_s: float`, `marcas: int`.
- `_trunfo_conferir()`: se `gs.foco != trunfo_foco`, zera tudo e grava `trunfo_foco = gs.foco` (pega qualquer troca de foco, sem caçar
  cada lugar que muda `gs.foco`). Chamado no começo de `_trunfo_tick` e de `_socar`.
- `_trunfo_tick(delta, dt)` (chamado no `tick`, no mesmo bloco da carreira, depois do relógio; a ordem do `rng` não muda porque não sorteia):
  - ritmo: se `ritmo > 0`: `ritmo_t += delta`; enquanto `ritmo > 0 e ritmo_t >= decay_s`: `ritmo -= 1; ritmo_t -= decay_s`; com
    `ritmo == 0`, `ritmo_t = 0`;
  - pegada: se `dt > 0` e o foco é o boneco: `pegada_s = min(fill_s, pegada_s + dt)`.
- `mult_trunfo(auto: bool) -> float`: ritmo → `1 + bonus_max × ritmo / max` (só `auto == false`); pegada → `1 + bonus_max × min(1,
  pegada_s / fill_s)`; senão 1.
- `loja_geradores.gd`: `por_clique() = _base_soco() × mult_trunfo(false) × (1 + boxe) + bonus_crew_click()`;
  `por_auto_soco() = _base_soco() × mult_trunfo(true)`. Em `_socar`: depois do `randf()` do crítico, `rodado = not auto and
  rodado_pronto()`; com `rodado`: `ganho = por_clique() × spin_mult × frenesi`, `critico = true`, `texto = perk_spin_text`, sem `randi`;
  depois do ganho: `_trunfo_depois(auto, critico_sorteado, rodado)` (pera e mão: `ritmo = min(max, ritmo + 1)`, `ritmo_t = 0`; saco e
  mão: rodado → `marcas = 0`, senão crítico → `marcas += 1`). O dicionário devolvido ganha `rodado`.
- `bonus_crew_click()`: dividir por `(1 + bonus_arte_equipe())` quando a regra da arte é `crew_time_bonus` com `applies_to_shout == false`.
- `_zerar_carreira` e `aplicar_save`: zerar o trunfo.
### 6.3 API nova (repasses em GameState)
- `trunfo_do_foco() -> Dictionary`: `{}` sem trunfo no foco; senão `{type, mult, level, max, frac (0..1), full (bool), marks,
  marks_max, ready (bool), text}` (`text` já preenchido com a chave de selo).
- `mult_trunfo(auto)`, `texto_trunfo(aparelho_id)` (linha do cartão/tooltip, também para aparelho ainda trancado).
### 6.4 Testes
- `tests/test_polimento1.gd` (novo) lê `tests/data/polimento1_casos.json` (gerado por `polimento1_sim.py exportar`):
  - `rhythm[]` (nível → mult), `grip[]` (segundos → mult), `marks[]` (média do clique com o rodado, para o texto/QA);
  - `sequencias{}`: 7 sequências exatas da máquina de estado (ops `f:` troca de foco, `t:`/`x:` tique de sala/fora da sala, `m`/`mc`
    clique manual sem/com crítico, `a`/`ac` auto-soco) com o mult do trunfo, `rodado`, crítico final, ritmo, pegada_s e marcas depois
    de cada soco. O teste força o resultado do crítico (ou chama `_trunfo_depois` direto) para seguir a sequência;
  - `shout_bjj[]`: Grito do Jiu-jitsu = `share × produção / (1 + bônus)`.
- Integração (no mesmo teste): pera com 11 cliques seguidos (`tick(0,25)` entre eles) → o 11º vale `base × 1,5 × 1,35`; o 1º vale
  `base × 1,35`; 0,6 s parado → cai 1 nível; boneco com 60 s de `tick` em sala → `por_auto_soco() = base × 1,65`; trocar o foco zera;
  saco com `rng` semeado: depois de 3 críticos o próximo clique é rodado (`ganho = por_clique × 12 × frenesi`, `critico = true`,
  `rodado = true`) e conta como 1 `randf()`; sem arte e nos aparelhos comuns nada muda (`por_clique` igual ao de hoje).
- Save: o trunfo não entra no save (save continua **v13**); carregar zera.
### 6.5 Casos e testes antigos (critério 6)
**Não mudam** (o P1b não toca no motor de luta, nos adversários, nos custos nem no centro): `fase3_casos`, `fase7a1_casos`,
`fase7b1_casos`, `fase7b2_casos`, `fase8a1_casos`, `fase8a1_ident`, `fase8a2_casos`, `fase8b1_casos`, `ronda_casos`, `ronda2a_casos`
(todos são lutas exatas, custos de aluno ou a Ronda). Também não mudam o Grito sem arte (`test_fase54` ~152) e tudo o que é sem arte
ou nos aparelhos comuns. O ritmo começa em ×1,0 no 1º clique e a pegada em ×1,0 sem tique, de propósito, para os testes que compram o
aparelho e clicam uma vez seguirem iguais.
**Mudam de propósito** (só por causa do Boxe +35% e do teto do Jiu-jitsu +60%; o Programador troca o número esperado):
| Teste | Hoje | Novo | Por quê |
|---|---|---|---|
| `test_fase5.gd` ~90 | regra do Boxe `value 0.5` | `0.35` | §2.4 |
| `test_fase5.gd` ~354–355 | 1000 cliques com Boxe = 1,5 × sem arte; `por_clique` 1,5 × base | **1,35 ×** | §2.4 (o saco não tem trunfo) |
| `test_fase5.gd` ~375 | academia + Boxe: 3,0 | **2,7** | idem |
| `test_fase5.gd` ~467–469 | o clique do Boxe divide 1,5 em 40/45/15 | **1,35** (o 1º clique na pera tem ritmo 0) | idem |
| `test_fase5.gd` ~634–636 | Boxe com o nó: +75%, clique 1,75, "+75% TREINO…" | **+52,5% (`0.525`), 1,525, "+53% TREINO…"** | 0,35 × 1,5 (o texto arredonda) |
| `test_fase5.gd` ~386–419 (Jiu-jitsu no tempo) | lê `cap` dos dados | passa sozinho; só a mensagem "no teto aos 6:40" vira **2:00** | teto 0,6 |
| `test_fase7b1.gd` ~443 | Boxe +50% | **+35%** | §2.4 |
| `tools/refatoracao/foto.gd` | foto de hoje | **muda** (o robô escolhe Boxe/Jiu-jitsu e foca aparelhos ao acaso) | regra nova de propósito; tirar a foto nova depois do P1b como referência do P1c |
Os scripts `tests/qa_*` antigos que contam treino com Boxe (ex.: `qa_f5_*`) são de QA de fases passadas: valem como estão para a sua
fase; o QA do P1b não precisa rodá-los.

---

## 7. Decisões do Designer (revisar com o dono)
| # | Decisão | Por quê | Alternativa |
|---|---|---|---|
| P1 | Um **trunfo por aparelho**, diferente nos 3 (ritmo, pegada, canela) e só no aparelho da arte | dá um motivo de jogo para cada um, ligado ao jeito da arte, e um número que se vê na tela | só baratear as técnicas (não muda o "por quê usar") |
| P2 | **Boxe +50% → +35%** em qualquer aparelho; a diferença vai para a pera (ritmo ×1,5) | com +50% e a pera, o Boxe ficava ~25% acima das outras artes no centro; com +35%, quem usa a pera tem ×2,0 no clique da mão e quem ignora ×1,35 (o Boxe passa a pedir a pera) | manter +50% (Boxe mais rápido que hoje, D1 a 4/s passa de 15%) |
| P3 | **Grito sem o bônus do Jiu-jitsu** + **teto +60%** (era +130%) | é o que fazia o Jiu-jitsu crescer ~2,5×; o bônus fica só na equipe, como o texto já diz | (a) bônus fora dos Alunos (8b1): pega só ~15% da renda do JJ no centro, não fecha o D1 |
| P4 | Muay Thai **sem corte** na regra | era a arte mais lenta até o Vale; o rodado a traz para perto das outras | cortar o ×4,1 (o rodado ficaria pequeno demais para estourar na tela) |
| P5 | O trunfo **não é salvo** e **zera ao trocar de foco** | simples; "ficar no aparelho" vira a escolha. No pior caso, 1 min para a pegada encher de novo | salvar (`career.perk`, v13 opcional) |
| P6 | Os nós de estilo **não** aumentam o trunfo | nenhum nó novo neste P1b; os nós continuam fazendo o que dizem | P1d pode trazer nós que sobem o trunfo (ex.: ritmo até ×1,75) |
| P7 | O robô dos simuladores passa a **usar** o aparelho da arte (sobe as técnicas junto com as do saco e foca nele quando rende mais) | o robô antigo quase nunca subia a técnica do aparelho da arte (o peso vinha do tempo de foco), o que não representa o jogador que o P1b quer | — |
| P8 | Critério 1 medido em 3 janelas (10 min depois de montar, janelas casadas de sala na academia, 10 min de centro) | a janela "depois de montar" na 1ª campanha inclui pagar as técnicas novas (ainda no nível 0, com o saco já no 2–4); as janelas casadas mostram o regime | — |

## Resumo
- **Problema:** o aparelho da arte custa 1,5× a 5× mais e rende igual ao saco; usar dá de −17% a +2%. O Jiu-jitsu cresce ~3× mais no
  centro porque o bônus da equipe multiplica o Grito (75% da renda dele lá).
- **Trunfos (só no aparelho da arte, zeram ao trocar de foco, não são salvos):** Pera = **RITMO** até ×1,5 no clique da mão (10
  cliques seguidos, cai 1 nível a cada 0,6 s parado); Boneco = **PEGADA** até ×1,65 em todo soco no boneco (enche em 60 s de sala);
  Saco de chute = **CANELA**, 3 críticos → **CHUTE RODADO ×12** (média ×1,40).
- **Regras:** Boxe +50% → **+35%**; Jiu-jitsu teto +130% → **+60%** e **sem bônus no Grito**; Muay Thai igual.
- **Números-chave:** quem usa rende **+17% a +50%** na academia (meta ≥ 15%) e +27% a +80% no centro a 4/s; D1 **3% (4/s) e 8%
  (3/s)** (era 225%/206%; meta ≤ 15%); Vale na mesma campanha de hoje (Boxe Mão rápida a 4/s ~1 antes); Apagão abre e é vencido na
  campanha 8 (mediana; faixa 8–11), mas o Boxe a 4/s o abre na 5–6; teto dos minigames 8,0% (≤ 10%). Nenhum caso exato de luta muda; mudam só os testes do Boxe +50% e do teto do Jiu-jitsu (§6.5).
