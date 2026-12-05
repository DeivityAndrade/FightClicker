# Polimento 2b — Designer: a medida do Clinch contra o campeão (P1 da fase8b4-revisao)

Designer, 2026-12-05. Escopo: `polimento2-escopo.md` (P2b, critério 4). Só número, em `data/ronda.json`; nenhum código de jogo.

## 1. O que foi medido
- **Quem acabou de chegar** = o discípulo da noite em que vence o Vampiro (mesma definição do `fase8b4-design.md` §10.1).
- **Vetor de quem joga Clinch:** capturado no robô da 8b4 (`fase8b4_sim`, 6 jogadores x 4/s e 3/s, 20 campanhas; script de captura no
  scratchpad, sem mudar o sim). 12 discípulos. Mediana **F 2,67B / A 1,93B / R 2,33B** (soma 7,11B; forma 38/28/34%): a soma é a mesma do vetor
  comum (7,0B), mas com mais força e menos agilidade.
- **Motor real:** `tools/sim/polimento2b_motor.gd` (novo, só mede; 400 sementes, melhor tática; desafio só nas táticas com vitória ≥ 50%).
  `-- clinch=0.5,0.6` troca a trava só na medida; `-- vet=muay_thai:2:F,A,R;...` mede cada discípulo real.

## 2. Antes / depois (Muay Thai Clinch contra O Açougueiro)
| Trava `thai_clinch` (base = cap) | vetor do Clinch (mediana) | mediana dos 12 discípulos | vetor comum da 8b4 | desafio x1,0 / x1,25 / x1,5 |
|---|---|---|---|---|
| 0,5 (antes) | **21%** | 26% | 22% | 0% / 5% / 18% |
| 0,6 | 25% | 31% | 24% | 0% / 5% / 19% |
| **0,7 (decisão)** | **30%** | **36,5%** | **28%** | **0% / 7% / 22%** |
| 0,8 | 33% | 40,5% | 32% | 0% / 7% / 25% |
| 0,9 | 37% | — | — | 0% / 8% / 27% |

Discípulos com a trava em 0,7: [40, 2, 37, 36, 24, 56, 61, 45, 95, 0, 3, 8]%. A dispersão vem da soma (5,0B a 8,9B), como no robô da 8b4.

## 3. Decisão
- `data/ronda.json` → `nights.ringue.fighters[opp_ringue_campeao].passive.locks.thai_clinch`: **`clinch_base` 0,5 → 0,7 e `clinch_cap` 0,5 → 0,7**.
- Por que 0,7 e não 0,6: com 0,6 o vetor mediano do Clinch fica em 25% (no limite do critério 4 e fora da faixa 30–50%). 0,7 é o menor
  valor que põe as duas medidas na faixa (30% e 36,5%). Com 0,8 também cabe, mas o Clinch fica com uma trava mais fraca que as outras artes
  sem necessidade.
- O Açougueiro continua travando o Clinch (0,7 < 1); a "metade de cada jeito" vira "o clinch dele pega um pouco mais".
  O texto da passiva não cita número, então nada muda no texto.

## 4. As outras artes (não mudam)
A trava `thai_clinch` só vale para quem luta com a passiva do Clinch. Nas varreduras de 0,5 a 0,9 os números das outras 6 colunas foram
**idênticos** (motor real, vetor comum, x1,0): sem arte 14%, Mão rápida 30%, Contragolpista 37%, Finalização 35%, Por cima 51%, Canela 45%.
Desafio de quem acabou de chegar ≤ 3% em todas; > 0 em x1,25/x1,5. Critério 4 do escopo: Clinch ≥ 25% (28–30%) e as outras 5 em 30–51%.

**Para o Diretor (fora do P2b, não mexido):** a mesma medida com o vetor **de cada arte** (mediana de 11–12 discípulos que venceram o
Vampiro; motor real, x1,0, trava 0,7):
| Arte | Vetor F / A / R (soma) | Prévia | Desafio x1,0 / x1,25 |
|---|---|---|---|
| Boxe Mão rápida | 2,20 / 2,48 / 2,38B (7,06B) | 32% | 0% / 10% |
| Boxe Contragolpista | 2,58 / 2,91 / 2,48B (8,00B) | **76%** | 3% / 20% |
| JJ Finalização | 1,50 / 1,29 / 3,86B (6,86B) | **15%** | 0% / 0% |
| JJ Por cima | 1,67 / 1,48 / 4,23B (7,38B) | 51% | 0% / 9% |
| MT Canela | 2,53 / 1,90 / 2,30B (6,69B) | 32% | 0% / 4% |
| MT Clinch | 2,67 / 1,93 / 2,33B (7,11B) | 30% | 0% / 7% |
Com o vetor próprio, duas artes saem da faixa: o **Contragolpista** chega mais forte (8,0B) e a **Finalização** chega com 58% em
resistência. Elas não dependem da trava do Clinch. Para mexer nelas seria preciso mudar a força ou a forma do Açougueiro (ou as travas delas),
o que o escopo deixa para a Fase 9 (remedir com a 2ª arte). Desafio ≤ 20% para quem acabou de chegar em todas.

## 5. Robô e teto
- Robô da chave (`fase8b4_sim.py chave`, só a linha do Clinch, trava 0,7): ver §5.1.
- Teto (`fase8b4_sim.py teto`, só a linha do Clinch): ver §5.1. O Ringue é observador (congela o jogo e não dá economia), e os trechos do teto
  são os adversários da liga. Por isso a trava não entra na conta, e o teto do Clinch tem de dar o mesmo número da 8b4.

### 5.1 Números
| Medida (só Muay Thai Clinch, 4/s e 3/s, trava 0,7) | Resultado | Meta |
|---|---|---|
| Teto, pior trecho (24 jogadores, 5 variantes) | **7,7%** (3/s, tudo_max, campeão nacional), igual à 8b4 | ≤ 10% → cumpre |
| Desafio do campeão por tentativa (robô) | **0%** (6 tentativas) | ≤ 20% → cumpre |
| Campeão "nunca até a 20ª" (robô, 12 linhagens) | 67% (4/s: 3 de 6; 3/s: 5 de 6) | sem meta nova (D1 da 8b4) |
- O "nunca até a 20ª" do Clinch vem de **chegar tarde ao Vampiro** (1ª vitória na campanha 15–16, mediana), o mesmo motivo da D1 da 8b4.
  A trava não chega lá: o robô só tenta com prévia ≥ 50% e sobram poucas campanhas. Fica com o P7 / Fase 9, como o escopo decidiu.
- A "prévia na 1ª noite em que ele aparece" do robô continua 0% (discípulo novo no começo da campanha; ver 8b4 §10.1). Por isso a medida
  que vale é a do §2.

## 6. Para o Programador (T14)
- Refazer o T14 / `fase8b4_motor.gd` com o data novo: na linha x1,0, o Clinch passa de 22% para **28%**; o resto fica igual.
- `tests/data/fase8b4_casos.json` grava a passiva do campeão (trava 0,5): rodar `tools/sim/fase8b4_exportar.py` de novo para os casos exatos
  usarem 0,7. `test_fase8b4` linha 52 confere só `shin.spin_ko` = 0,5 e continua valendo.
- `foto.gd`: muda só pela trava do Clinch (critério 2 do escopo).

## Resumo
Clinch medido com o vetor dele: 21% (abaixo de 25%). Trava `thai_clinch` do Açougueiro 0,5 → **0,7**: Clinch **30%** (vetor mediano) /
**36,5%** (mediana dos discípulos) / 28% (vetor comum); desafio 0% para quem chega, 7% em x1,25. As outras 5 artes não mudam.
