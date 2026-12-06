# Polimento 2f: Pegada (Jiu-jitsu) (design)

Designer de Jogo, 2026-12-06. Base: `polimento2-escopo.md` (regras gerais, P2f, critérios do P2d trocando para Jiu-jitsu + os extras:
**médio vence ≥ 1 rodada em 2 de 3 partidas** e **partida ≤ 45 s**), `polimento2e-design.md` (molde, sorteio por vagas, prêmio, save),
`polimento2e-revisao.md` (lições para a P2f, todas seguidas: §1), `polimento2d-revisao.md` (regras do estúdio),
manifest `fighter_jj_ground_disc` (as 5 posições e passagens de chão do P1a).
Dados já gravados em **`data/minigames.json`**: bloco `pegada`, `invite.kinds.pegada` e `invite.draw.kinds.pegada`. **O jogo de hoje não muda
com esses dados**: `_bloco_do("pegada")` devolve `{}` até o Programador ligar o bloco, então a Pegada ainda não é elegível.
Simulador: **`tools/sim/polimento2f_sim.py`** (`pegada`, `qa`, `afobados`, `duracao`, `sorteio`, `ritmo`, `casos`, `teto`). Nenhuma lógica de jogo escrita.

## 0. Em uma frase
Os dois **no chão**, de lado, e ao lado deles uma **barra vertical**. Na barra há **a sua faixa** (um pedaço de faixa de jiu-jitsu, a "pegada")
e **o encaixe** (o ponto onde ele está solto: a manga, a gola). **Segurar o clique sobe a faixa; soltar, ela cai.** Mantenha o encaixe **dentro
da faixa**: a posição enche; fora, esvazia. Cheia = você **sobe de posição** (guarda → passagem → montada → **finalização**). Vazia = **ele
raspa** e você volta uma posição, com uma pose cômica. **Melhor de 3 rodadas de 12 s.** Prêmio: treino nos atributos do Jiu-jitsu e
**AQUECIDO** se vencer a melhor de 3, como o Choque, o Aparador e o Na Medida.

**O verbo é dosar:** segurar e soltar **o tempo todo** para acompanhar alguém que foge. É diferente do Choque do JJ (segurar = puxar com
força, cabo de guerra), do Na Medida (clicar na hora), do Aparador (mirar) e da Demonstração (segurar e soltar **uma vez** no ponto).
Identidade: nada de peixe nem de vara. A barra é **a corda da faixa**, o encaixe é **a manga do kimono dele** (§10).

## 1. Regras fixas e como o design as cumpre
| Regra | Como fica |
|---|---|
| Opcional, tela própria, convite do Osmar | Mesmo balão e mesmo relógio. Só muda **qual** minigame sai (§4) |
| Ritmo igual ao de hoje (14,9/h) | O relógio não muda; o sorteio escolhe o tipo dentro da vaga (§4.4) |
| Nenhum convite novo fora do Jiu-jitsu | `invite.kinds.pegada.art = "bjj"`; para os outros o sorteio é **idêntico** ao da main (§4.3) |
| 1 frase; 1ª vez mais lenta | `pegada_tip` (§11). **Aula** fixa em toda partida (§2.5); 1ª partida da vida com o encaixe 25% mais lento |
| Erro cômico e curto (lição 5) | Esvaziou = **ele raspa**: você cai de costas de pernas para o alto, ele sorri, 0,8 s; volta **uma** posição; **nunca perde ponto** nem rodada na hora (§2.1) |
| SAIR leva o que já fez | Treino pelos pontos até ali; META já batida = AQUECIDO (§3) |
| AQUECIDO não acumula | É o **mesmo** AQUECIDO do Choque (`convite.warm`, um `bool`) |
| Teto ≤ 10% com 24 jogadores | §8 |
| Quem ignora = foto idêntica | §9 |
| Parceiro só com rosto e dificuldade por local (D3 da P2d) | O parceiro é o **sparring do Choque do JJ** (`spar_partner_jj_*`, já existe); o Osmar de joelhos ao lado, de juiz. Um fundo, um figurino |
| Partida ≤ 45 s (extra do escopo) | Máximo **41 s** de tela por construção (§2.1) |
| Médio vence ≥ 1 rodada em 2 de 3 partidas (extra) | §2.6 e §2.7 |

**Lições da revisão P2e, uma por uma:**
| # | Lição | Onde |
|---|---|---|
| 1 | x2 e fundo próprio desde o início | §10.1 (`pegada_bg` pintado em 320×180, x2) |
| 2 | Aula: 1ª posição com o encaixe parado e a faixa já sobre ele na contagem | §2.5 |
| 3 | Frase no centro em placa, com margem medida contra os personagens | §10.2 |
| 4 | Anti-afobado medido antes da arte; médio ≥ 1 rodada; ≤ 45 s | §2.6, §2.7, §2.8 |
| 5 | Erro cômico e curto | §2.1 (raspada 0,8 s, sem perder ponto) |
| 6 | Estado do verificador para cada pose que vem depois | §10.2 (raspada, passagem, finalização, tapinha, levantar) |
| 7 | Ritmo da arte vem do manifest | §6.3 e §10.1 (`contact_frames` / `hit_frame`, nunca constante na tela) |
| 8 | Nome do minigame uma vez no prêmio; contadores com palavra própria | §11 (`pegada_result_line` sem "PEGADA") |
| 9 | Indicador só aparece quando vale | §10.2 (selo da posição só na posição de verdade; "ESCAPOU!" só na escapada) |
| 10 | Refazer capturas depois de retoque | §10.2 (fechamento) |
| 11 | Vaga `train`, sem peso extra; se passar do teto, corta treino, não AQUECIDO | §4 e §8 |

## 2. A Pegada
### 2.1 A tela e a regra
- Os dois no chão, de lado, **escala 2** (§10.1). A barra vertical fica **à direita** dos corpos (0 = pé, 1 = topo).
- **A faixa:** altura `band_h` (0,31 → 0,30 da barra pelo nível), `y` = pé da faixa. Com o botão **apertado** a velocidade sobe `up_acc`
  **6,0**/s²; **solto**, desce `down_acc` **5,0**/s²; sempre entre −`v_max` e +`v_max` **1,2**/s. Bateu no pé ou no topo, para (v = 0).
  Leve "peso" (inércia curta: ~0,2 s para inverter): dá para **pairar** com toques, como segurar alguém no chão.
- **O encaixe** (um ponto na barra) anda sozinho: vai a um **alvo**, fica **parado** um pouco (`dwell`), vai a outro. **Ele foge da sua faixa:**
  cada alvo sai a pelo menos `min_shift` **0,40** do **centro da sua faixa** naquele instante, dentro de [`m_min` 0,10, `m_max` 0,90].
  Às vezes o movimento é uma **ESCAPADA** (`dart_chance` 8% → 18%): velocidade × `dart_mult` 1,7.
- **Dentro** = `|encaixe − centro da faixa| ≤ band_h/2`. A **barra da posição** (0 a 1, começa em `start_fill` **0,40**):
  - dentro **há `grip_s` 0,30 s seguidos** ("encaixou") → enche `1/fill_s` por segundo (`fill_s` **1,6**);
  - fora → esvazia `1/drain_s` por segundo (`drain_s` **1,6**) e o "encaixou" zera.
- **Cheia (1)** → **sobe de posição**: guarda (0) → passagem (1) → montada (2) → **finalização** (= rodada sua). Pausa `pass_s` **0,5 s**
  (a animação da passagem), tudo parado; a barra volta a 0,40; o encaixe **sai andando** assim que a pausa acaba.
- **Vazia (0)** → **ELE RASPA**: você volta uma posição (na guarda, fica na guarda), pausa `sweep_s` **0,8 s** com a pose cômica, barra a 0,40,
  e o encaixe sai andando no fim da pausa. **Não tira ponto** (os pontos são a maior posição alcançada na rodada) e não acaba a rodada.
- **Rodadas:** `rounds` **3** de `round_s` **12 s** (relógio corre nas pausas). **Finalizou** = rodada sua (o parceiro bate três vezes no chão);
  **acabou o tempo** = rodada dele ("TEMPO!"). **Melhor de 3:** a partida acaba quando alguém tem `wins_needed` **2**.
  Contagem `countdown_s` 2 s antes da 1ª; entre rodadas, `break_s` **1,5 s** ("RESPIRA"), tudo parado.
- **Duração máxima de tela:** 2 + 3 × 12 + 2 × 1,5 = **41 s** (≤ 45 s). Quem vence 2 a 0 joga bem menos (§2.8).
- **Rodadas 2 e 3** começam com a faixa **no pé da barra** e o encaixe saindo do lugar onde estava (só a aula começa com a faixa sobre ele).

| Evento | Efeito | Pausa | Na tela |
|---|---|---|---|
| Encaixou (dentro há 0,30 s) | a barra da posição começa a encher | — | a faixa "aperta" (borda clara), o encaixe brilha |
| Posição cheia | sobe 1 (guarda→passagem→montada) | 0,5 s | passagem do P1a com o parceiro; selo da posição nova |
| Montada cheia | **FINALIZOU**: rodada sua | (intervalo) | chave de braço, o parceiro bate 3 vezes, letreiro |
| Posição vazia | **ELE RASPA**: desce 1 | 0,8 s | você de costas, pernas para cima; ele ri; "RASPOU!" pequeno |
| Escapada | o encaixe corre (× 1,7) | — | "ESCAPOU!" pequeno, só se ele sair de dentro da faixa |
| Tempo da rodada | rodada dele | (intervalo) | "TEMPO!"; o parceiro levanta o braço, de brincadeira |

### 2.2 O caminho do encaixe (`pegada.*`, sorteado na criação)
`moves_drawn` **128** movimentos. Para cada um, **três** `randf()` nesta ordem, sempre os três: `u_t` (para onde foge), `u_d` (espera),
`u_x` (escapada?). O **alvo** não é sorteado antes: sai **na hora** em que o movimento começa, `alvo = centro_de(u_t, centro da faixa agora)`
(a mesma `centro_de` do Na Medida, com `m_min`, `m_max`, `min_shift` da Pegada). Espera parado no alvo:
`dwell = dwell_min + u_d × (dwell_max − dwell_min)` do nível, × `slow`. Escapada: `u_x < dart_chance` do nível.
Velocidade do encaixe: `speed` do nível × `pos_speed[posição]` (1,00 / 1,10 / 1,20) / `slow` (× 1,7 na escapada).
Movimento *k* da partida = `seq[k % 128]` (ninguém passa de ~80).

**Por que "foge da faixa":** é o que mata o "segurar sempre" e o "pisca-pisca". Uma faixa parada (no topo, no pé ou pairando no meio) nunca vê o
encaixe **parar** dentro dela: ele só passa. Quem acompanha o encaixe o vê parar dentro da faixa (porque ela estava longe do alvo quando ele
saiu). E o `grip_s` 0,30 faz uma passagem rápida render quase nada. Medido no §2.6.

### 2.3 Por que "melhor de 3" com rodadas que não acabam no erro
- Errar (raspar) custa **tempo** e uma posição, não a rodada: o erro é curto e engraçado (lição 5), e a rodada só se perde no relógio.
- O médio quase nunca "perde feio": perde rodada por tempo, na montada, querendo a finalização. É a sensação do jiu-jitsu (ele quase pegou).

### 2.4 Golpe/pose que se vê (só visual; `pegada` não tem `strikes`: as poses são do chão)
| Momento | Lutador (folha `fighter_jj_ground_*`, P1a, com o parceiro no lugar do boneco) | Parceiro (`spar_partner_jj_*`) |
|---|---|---|
| Guarda (posição 0) | por cima, na guarda dele (posição 1 do P1a) | por baixo, guarda fechada |
| Subiu para a passagem | passagem "passou a guarda" (P1a passagem 1) → cem quilos | é empurrado de lado |
| Subiu para a montada | passagem "montou" (P1a 2) → montada | por baixo, braços na frente |
| Finalizou | passagem "finalizou" (P1a 3) → chave de braço | **bate 3 vezes no chão** (pose nova, `tap_out` do elenco serve de modelo) |
| Ele raspou | **pose nova:** você rolado de costas, pernas para o alto, cara de "ué" | **pose nova:** por cima, sorriso de canto |
| Tempo (rodada dele) | sentado, mão na nuca | braço levantado, de brincadeira |
| Levanta para a próxima rodada | volta à guarda | volta à guarda |
Nenhum golpe novo de luta: `moves.json` não muda.

### 2.5 Velocidade, níveis, aula e "1ª vez mais lenta"
| Nível (0 Dudu … 5 Kid; liga = 5) | `band_h` | `speed` (barra/s) | `dwell` (s) | `dart_chance` |
|---|---|---|---|---|
| 0 | 0,310 | 0,450 | 0,35–0,80 | 0,08 |
| 1 | 0,308 | 0,456 | 0,33–0,76 | 0,10 |
| 2 | 0,306 | 0,462 | 0,31–0,72 | 0,12 |
| 3 | 0,304 | 0,468 | 0,29–0,68 | 0,14 |
| 4 | 0,302 | 0,474 | 0,27–0,64 | 0,16 |
| 5 | 0,300 | 0,480 | 0,25–0,60 | 0,18 |
O que pesa mais no nível são as **esperas mais curtas** e as **escapadas**; a faixa e a velocidade mudam pouco, porque o jogo é muito sensível
a elas (§2.6: +0,08 de velocidade derruba o médio no Kid de 73% para 26% de "vence ≥ 1 rodada").
- **A aula** (1ª posição da 1ª rodada de toda partida): o encaixe fica **parado** em `aula.center` **0,45** até `aula.hold_s` **2,5 s** de jogo,
  e já parado na contagem, **com a faixa em volta dele**. Ao VAI, se o jogador não faz nada, a faixa cai e sai do encaixe; se segura um pouco,
  ela volta: **a cena ensina "segurar sobe, soltar desce"** antes de o encaixe andar. Termina antes se a posição subir ou ele raspar.
- **1ª partida da vida** (`permanent.minigames_played.pegada == 0`): `slow` = `first_time.slow_mult` **1,25** no encaixe (velocidade / 1,25,
  esperas × 1,25). A faixa não muda (o controle é o mesmo sempre).
- **Entende em ≤ 5 s:** a frase fica no PREPARAR (2 s) com a aula desenhada; a 1ª subida do robô do QA sai **1,25 s depois do VAI** (~3,3 s depois de a tela abrir), em 100% (§2.7).

### 2.6 Medido (`polimento2f_sim.py pegada`, partidas seguintes, 400 partidas por célula)
**Robôs de controle** (rastreiam, não clicam num instante): veem o encaixe com **atraso** (reação), medem a velocidade dele e preveem uma
parte (`pred`), sentem a própria faixa com metade do atraso, querem a faixa andando na velocidade `pred × vel. do encaixe + kp × (alvo − centro)`
e seguram se ela está mais lenta que isso; trocam no máximo a cada `toque` s; erro de leitura normal (`sigma`, novo a cada 0,25 s);
lapso = mão travada por um instante. **parado** (= "soltar sempre"); **segurar** (sempre); **afobado** (martela: 0,07 s apertado / 0,08 s solto,
sem olhar); **aleatório** (segura/solta por 0,1–1,0 s sorteados, sem olhar); **ritmo fixo** (§2.7, 64 ritmos); **distraído** (0,34 s, σ 0,06,
lapso 0,35/s); **novato** (0,30 s, σ 0,05, 0,18/s); **médio** (0,25 s, σ 0,04, 0,10/s); **bom** (0,20 s, σ 0,03); **perfeito** (0,14 s, σ 0); **QA** (0,22 s, σ 0,03, sem lapso).

Rodadas vencidas / raspadas / pontos / **vence ≥ 1 rodada** / **META** (venceu a melhor de 3) / nota (% do prêmio):
| Perfil | nível 0 | nível 2 | nível 3 | nível 5 |
|---|---|---|---|---|
| parado (soltar sempre) | 0 / 16 / 0 / 0% / 0% / 25% | igual | igual | igual |
| segurar sempre | 0 / 15,6 / 0,1 / 0% / 0% / 26% | 0 / 15,6 / 0 / 0% / 0% / 26% | 0 / 15,6 / 0 / 0% / 0% / 25% | 0 / 15,6 / 0 / 0% / 0% / 25% |
| afobado | 0 / 15,0 / 0 / 0% / 0% / 25% | igual | igual | igual |
| aleatório | 0 / 12,9 / 0,1 / 0% / 0% / 26% | 0 / 13,0 / 0,1 / 0% / 0% / 26% | 0 / 13,1 / 0,1 / 0% / 0% / 26% | 0 / 13,2 / 0,1 / 0% / 0% / 26% |
| distraído | 0 / 5,7 / 0,8 / 0% / 0% / 35% | 0 / 6,3 / 0,6 / 0% / 0% / 33% | 0 / 6,8 / 0,5 / 0% / 0% / 32% | 0 / 7,3 / 0,4 / 0% / 0% / 30% |
| novato | 0,10 / 2,7 / 2,6 / 10% / 0% / 57% | 0,04 / 3,3 / 2,0 / 4% / 0% / 50% | 0,01 / 3,6 / 1,7 / 1% / 0% / 47% | 0,01 / 4,5 / 1,3 / 0% / 0% / 42% |
| **médio** | 1,91 / 0,6 / 6,4 / **98%** / **92%** / **100%** | 1,73 / 0,9 / 6,5 / **93%** / **80%** / **98%** | 1,57 / 1,2 / 6,3 / **90%** / **68%** / **97%** | 1,06 / 1,9 / 5,6 / **70%** / **36%** / **90%** |
| bom | 2 / 0,1 / 6,0 / 100% / 100% / 100% | 2 / 0,2 / 6,1 / 100% / 100% / 100% | 1,99 / 0,2 / 6,1 / 100% / 99% / 100% | 1,96 / 0,5 / 6,4 / 100% / 96% / 100% |
| perfeito | 2 / 0 / 6,0 / 100% / 100% / 100% | igual | igual | 2 / 0,1 / 6,0 / 100% / 100% / 100% |

**Médio, níveis 0 a 5 (partidas seguintes):** vence ≥ 1 rodada 98 / 96 / 93 / 90 / 79 / **70%**; META (AQUECIDO) **92** / 86 / 80 / 68 / 51 / **36%**;
nota 100 / 99 / 98 / 97 / 93 / 90%; encaixe dentro da faixa 71% → 64% do tempo.

Leitura:
- **Quem não olha fica no piso:** parado, segurar sempre, afobado e aleatório fazem **0 rodadas** em 400 partidas por célula e 25–26% do prêmio
  (o piso de quem não faz nada). Motivo: o encaixe **foge da faixa** (nunca para dentro de uma faixa que não o seguiu) e só enche depois de
  0,30 s seguidos dentro.
- **O médio vence ≥ 1 rodada em 70% das partidas até no Kid** (extra do escopo: 2 de 3 = 67%) e em ≥ 90% até o nível 3.
- **AQUECIDO do médio: 92% → 36%** (Choque do JJ 81% → 27%; Choque do Boxe 77% → 37%; Aparador 68% → 15%; Na Medida 64% → 21%).
  No Kid fica igual ao Choque do Boxe; no começo é o mais generoso (D7). Paga mais treino que o Choque ao médio (nota 100% → 90% contra
  93% → 69%): o teto usa a nota máxima nos dois e não muda (§8).
- **A curva é íngreme na velocidade do encaixe:** com o Kid a 0,54 (em vez de 0,48) o médio cai para 26% de "≥ 1 rodada" e 1% de META.
  Por isso o nível pesa nas **esperas** e nas **escapadas**, não na velocidade. Se o dono achar fácil, a alavanca segura é o `dwell` do nível 0.
- Os robôs novato e distraído caem muito (10% e 0% de "≥ 1 rodada"): é um jogo de **acompanhar**, e quem reage a 0,30 s e se distrai sente.
  Na 1ª partida da vida (mais lenta) o novato vence ≥ 1 rodada em 42% → 10% (§2.7).

### 2.7 Critério 1, "vence ≥ 1 rodada" e anti-afobado (`qa`, `afobados`)
**Modelo do QA** (é o que o `tests/qa_p2f_primeira.gd` deve fazer): robô de controle do §2.6 com reação **0,22 s**, previsão 0,7, `kp` 3,2,
erro de leitura σ 0,03 (novo a cada 0,25 s), troca no máximo a cada 0,08 s, **sem lapso**.

**1ª partida da vida** (`primeira_vez`, 1.000 jogadores por linha):
| Perfil | Nível | Vence ≥ 1 rodada | META | Rodadas | Aula (1ª posição sem raspar) | 1ª subida (s depois do VAI) | Raspadas | Pontos | Nota |
|---|---|---|---|---|---|---|---|---|---|
| **QA** | 0 / 2 / 5 | **100 / 100 / 100%** | 100 / 100 / 100% | 2,0 | **100%** | **1,25** | 0,0–0,1 | 6,0 | 100% |
| **médio** | 0 / 2 / 5 | **100 / 99,3 / 97,5%** | 100 / 98 / 92% | 2,0 / 1,97 / 1,89 | 99,3–99,6% | 1,60–1,67 | 0,3–0,7 | 6,2–6,4 | 99–100% |
| novato | 0 / 2 / 5 | 41,5 / 24,5 / 10% | 10 / 4 / 1% | 0,5 / 0,3 / 0,1 | 86–92% | 3,0–4,1 | 2,2–2,8 | 4,3 / 3,5 / 2,6 | 77 / 68 / 57% |
| distraído | 0 / 2 / 5 | 1,6 / 1,4 / 0,2% | 0% | 0,0 | 33–47% | 7,2–7,8 | 4,3–5,7 | 1,4 / 1,1 / 0,7 | 42 / 39 / 33% |
- **Critério 1 ("entende em ≤ 5 s; faz a coisa na 1ª partida"):** o "acerto" da Pegada é **subir de posição**. O robô do QA sobe a 1ª posição
  (a aula) **1,25 s depois do VAI** (~3,3 s depois de a tela abrir) em **100%** e vence a melhor de 3 em 100%. Para o teste do QA basta:
  "1ª subida ≤ 3 s depois do VAI e ≥ 1 rodada em ≥ 95% de 1.000 partidas, níveis 0 e 5, `primeira_vez` true".
- **Extra "médio vence ≥ 1 rodada em 2 de 3 partidas":** 1ª partida da vida **97,5–100%**; partidas seguintes **98% (Dudu) → 70% (Kid)**.
  Cumpre em todo nível; o pior caso (Kid, partidas seguintes) fica 3 pontos acima dos 67%.

**Anti "clica em tudo" (400 partidas por célula, níveis 0 / 2 / 5, partidas seguintes e 1ª vez):**
| Perfil | Vence ≥ 1 rodada | Máx. rodadas numa partida | META | Nota | Raspadas |
|---|---|---|---|---|---|
| soltar sempre (parado) | **0%** | 0 | 0% | 25% | 16 |
| segurar sempre | **0%** | 0 | 0% | 25–26% | 15,6 |
| afobado (martela a ~7/s) | **0%** | 0 | 0% | 25% | 15 |
| aleatório (0,1–1,0 s) | **0%** | 0 | 0% | 26% | 13 |
| **ritmo fixo**: 64 ritmos (0,08–0,8 s apertado × 0,08–0,8 s solto), 100 partidas cada | média **0,2%** (13 rodadas em 6.400 partidas no Dudu; 0 no Kid); **pior ritmo** (0,15 / 0,15) 8% no Dudu, 0% no Kid; 1ª vez: pior 2–3% | **1** | **0%** | ≤ 46% | — |
- **Nenhum perfil sem olhar chega à META** (0 em ~40.000 partidas). Segurar, soltar, martelar e o aleatório **nunca** vencem rodada.
- O pisca-pisca no ritmo que mais o ajuda (0,15 / 0,15 s, que ninguém acerta sem querer) leva **1** rodada em 8% das partidas no Dudu e nunca
  duas: fica no "quase" e perde a melhor de 3. Para zerar, a alavanca é `grip_s` 0,30 → 0,35, mas aí o médio no Kid cai abaixo de 67% (D8).

### 2.8 Duração (`duracao`)
- **Máximo de tela: 41,0 s** (2 de contagem + 3 × 12 + 2 × 1,5), por construção: as pausas correm no relógio da rodada. **Cumpre ≤ 45 s.**
- Medido (400 partidas; tela = contagem + jogo + intervalos): parado 27,5 s (perde 2 a 0 no tempo); médio **22,9 s** no Dudu (máx. 39,3) e
  **30,9 s** no Kid (máx. 41,0); bom 15,8 / 20,9 s; perfeito 13,7 / 15,4 s. Quem joga bem termina mais cedo (2 a 0).

## 3. Prêmio (igual ao Choque, ao Aparador e ao Na Medida)
```
pontos = soma, por rodada, da maior posição alcançada (0 guarda, 1 passagem, 2 montada; finalizou = 3)
ref    = producao_total() + reward_ref.ref_clicks_per_s (3) × por_clique()
nota   = floor 0,25 + 0,75 × min(1, pontos / goal 6)
treino = max_seconds 20 × ref × nota        → gs._ganhar(treino, aparelho da arte)   # JJ = grappling_dummy, mesma divisão do Choque
META   = rodadas vencidas ≥ wins_needed (2)  (venceu a melhor de 3)
```
- **AQUECIDO:** META batida → o mesmo `_treino_e_aquecido` do Aparador/Na Medida: escada completa = `sem_luta`; `convite.warm` já true =
  `aquecido_ja` ("já guardado", sem bônus a mais); senão `warm = true`. **Um AQUECIDO só, 1 por luta.**
- Pontos de referência: 0 = 0,25; 2 = 0,50; 3 = 0,625; 5 = 0,875; 6+ = 1. Quem vence 2 a 0 faz exatamente 6.
- Caso raro: perder a melhor de 3 com 3 + 2 + 2 = 7 pontos dá nota 1 **sem** AQUECIDO (como no Choque, onde nota máxima e VENCEU também
  podem se separar). O teto usa a nota máxima, então não muda nada.
- `permanent.minigames_played.pegada += 1` no fim ou no SAIR (o IR sozinho não conta).

## 4. O sorteio: mesma vaga de treino, sem reabrir a economia
### 4.1 Quem pode ser chamado
| id | Minigame | Elegível quando | Vaga (`slot`) |
|---|---|---|---|
| `spar` | Choque | com arte | `train` |
| `pads` | Aparador | arte = Muay Thai | `train` |
| `medida` | Na Medida | arte = Boxe | `train` |
| `pegada` | **Pegada** | **arte = Jiu-jitsu** (`invite.kinds.pegada.art = "bjj"`) | `train` |
| `demo` | Demonstração | marco `garage_saved` | `demo` |
Ordem da lista: `spar`, `pads`, `medida`, `pegada`, `demo`. `pegada`: `weight` 1,0, `gives_warm` true, `slot` "train". Nada de peso extra.

### 4.2 A regra
**A da P2d, sem mudar uma linha.** Quem é do JJ tem `eleg = [spar, pegada, demo]`; Choque e Pegada dividem a vaga `train` meio a meio.
Nunca 3 iguais: a vaga que saiu `max_repeat` 2 vezes seguidas sai da lista (regra de sempre).

### 4.3 Medido (`sorteio`, 30.000 convites por linha, 12 por campanha)
| Cenário | Parte de cada um | Treino | Repete o anterior | 3 iguais |
|---|---|---|---|---|
| main (P2e), JJ, vence | Choque 44% / Demo 56% | 44% | 23% | 0 |
| **P2f, JJ, vence** | Choque 22% / **Pegada 22%** / Demo 56% | 44% | 19% | **0** |
| P2f, JJ, sem AQUECIDO | 25% / 25% / 50% | 50% | 16% | 0 |
| P2f, JJ, guarda o AQUECIDO e não luta | 17% / 17% / 67% | 33% | 31% | 0 |
| P2f, Boxe | Choque 22% / Na Medida 22% / Demo 56% | 44% | 19% | 0 (= P2e) |
| P2f, Muay Thai | Choque 22% / Aparador 22% / Demo 56% | 44% | 19% | 0 (= P2d) |
- **Quem não é do JJ:** o sorteio dá **o mesmo id da main** para todo `u` (200.000 sorteios aleatórios com JJ-sem-pegada, Boxe, Muay Thai e
  sem arte: **200.000 iguais**).
- **Quem é do JJ:** a **vaga** que sai é sempre a mesma da main (mesmas sementes; **240.000 convites, 240.000 iguais**). Mesma FAMA, mesmo
  treino por hora de convite, mesmo número de AQUECIDOs, pista do vulto no mesmo convite.

Casos do sorteio (`sortear(eleg, último, seguidos, warm, u)`; P1–P14 da P2d e M1–M10 da P2e continuam iguais):
| # | eleg | último | seguidos | warm | u | Esperado |
|---|---|---|---|---|---|---|
| G1 | spar, pegada, demo | "" | 0 | não | 0,24 | spar |
| G2 | spar, pegada, demo | "" | 0 | não | 0,26 | pegada |
| G3 | spar, pegada, demo | "" | 0 | não | 0,51 | demo |
| G4 | spar, pegada, demo | pegada | 1 | não | 0,20 | spar |
| G5 | spar, pegada, demo | pegada | 1 | não | 0,30 | pegada |
| G6 | spar, pegada, demo | "" | 0 | sim | 0,00 | demo (AQUECIDO tira os dois) |
| G7 | spar, pegada, demo | demo | 2 | sim | 0,30 | **spar** (S8 por vaga) |
| G8 | spar, pegada, demo | demo | 2 | sim | 0,70 | **pegada** |
| G9 | spar, pegada, demo | pegada | 2 | não | 0,40 | demo (a vaga de treino saiu 2 vezes: nunca 3 iguais) |
| G10 | spar, pegada, demo | spar | 1 | não | 0,40 | demo |
Elegibilidade: JJ → `[spar, pegada, demo]`; Boxe → `[spar, medida, demo]`; Muay Thai → `[spar, pads, demo]`; sem arte → `[demo]`.

### 4.4 Convites por hora de sala (critério 2)
O relógio não muda e o sorteio só roda quando o convite já vai abrir: **14 em 1 h, 59 em 4 h, 149 em 10 h = 14,9/h** para todas as artes (`ritmo`).
Teste: mesma sessão de sala com e sem JJ → mesmos instantes de convite.

## 5. Save (continua v13; nenhum campo novo)
| Onde | Campo | Muda o quê |
|---|---|---|
| `career.training_invite.open` / `.last` | `""` \| `"spar"` \| `"pads"` \| `"medida"` \| `"pegada"` \| `"demo"` | aceita `"pegada"`. `open = "pegada"` sem JJ → `""` (checagem de elegível de sempre) |
| `career.training_invite.streak` | int ≥ 0 | conta a **vaga** (já é assim). Sem migração |
| `permanent.minigames_played` | `{id: int}` | aceita a chave `pegada` |
| `career.training_invite.warm` | bool | sem mudança |
`VERSAO_ATUAL` = 13. A partida em andamento não vai para o save (fechar no meio = convite gasto, sem prêmio, como hoje).
Teste de save: um save da main de JJ com `last = "spar"`, `streak = 2` abre e o próximo convite **não** é da vaga de treino.

## 6. Contrato para o Programador
### 6.1 `data/minigames.json` (gravado)
| Bloco | Chaves | Faixas para a validação (fora = padrão) |
|---|---|---|
| `invite.kinds.pegada` | `requires_art` true, `art` "bjj", `requires_milestone` "" | como `pads`/`medida` |
| `invite.draw.kinds.pegada` | `weight` 1,0, `gives_warm` true, `slot` "train" | weight 0–100 |
| `pegada` | `countdown_s` 2; `rounds` 3; `wins_needed` 2; `round_s` 12; `break_s` 1,5; `goal` 6; `positions` 3; `start_fill` 0,40; `grip_s` 0,30; `fill_s` 1,6; `drain_s` 1,6; `pass_s` 0,5; `sweep_s` 0,8; `up_acc` 6; `down_acc` 5; `v_max` 1,2; `m_min` 0,10; `m_max` 0,90; `min_shift` 0,40; `moves_drawn` 128; `pos_speed` [1, 1,1, 1,2]; `dart_mult` 1,7 | tempos 0–120 (`fill_s`, `drain_s` > 0); rounds 1–9; `wins_needed` 1–`rounds`; goal 1–99; positions 1–9; frações 0–1 com `m_min < m_max`; acelerações 0,1–100; `v_max` 0,01–10; moves_drawn 1–999; `pos_speed` ≥ `positions` linhas, 0,1–5 |
| `pegada.aula` | `center` 0,45; `hold_s` 2,5 | 0–1; 0–30 |
| `pegada.first_time` | `slow_mult` 1,25 | 1–5 |
| `pegada.levels[]` | 6 linhas `{band_h, speed, dwell_min, dwell_max, dart_chance}` (§2.5) | band_h 0,05–0,9; speed 0,01–5; dwell 0–10 com min ≤ max; chance 0–1 |
| `pegada.reward` | `max_seconds` 20; `floor` 0,25 | iguais aos do Choque |
Campo faltando no `pegada` desliga só a Pegada (o convite volta a ser Choque/Demonstração, idêntico à main).

### 6.2 Lógica pura `scripts/minigame_pegada.gd` (`class_name PegadaLogica`)
Referência exata: classe `Pegada` de `tools/sim/polimento2f_sim.py`. Passo fixo `PASSO = 0.02` com acumulador; folga `EPS = 1e-9`.
- `_init(pegada: Dictionary, nivel: int, rng: RandomNumberGenerator, primeira_vez: bool, seq: Array = [])`. `seq` = `[{ut, ud, ux}]`;
  vazia → `movimentos_de(pegada, rng)` (3 `randf()` por movimento, nesta ordem). Estática: `centro_de(pegada, u, anterior) -> float`
  (mesma conta do Na Medida; `anterior` < 0 = sem anterior). Na criação: encaixe em `aula.center`, estado `aula` até `aula.hold_s`,
  faixa centrada nele (`y = clamp(m − h/2, 0, 1 − h)`, v = 0), posição 0, barra `start_fill`.
- Estado: `fase` (`contagem|jogando|intervalo|fim`), `rodada`, `relogio` (da rodada), `t` (de jogo), `contagem`, `intervalo`, `segurando`,
  `m`, `m_estado` (`aula|indo|parado`), `m_ate`, `mov` {alvo, dart, ud}, `indice`, `y`, `v`, `h`, `pos`, `barra`, `firme`, `momento`
  (`luta|passou|raspou`), `ate`, `vitorias`, `derrotas`, `melhor_rod[]`, `resultado_rod[]`, `subidas`, `raspadas`, `finalizacoes`,
  `escapadas`, `dentro_s`, `saiu`.
- `segurar(sim: bool)`: só guarda o estado (a tela chama no aperto e na soltura do botão esquerdo, em qualquer lugar fora do SAIR; soltar
  fora da janela também solta). Ignorado fora de `jogando` (a tela pode chamar sempre).
- **Um passo** (nesta ordem):
  1. `fim` → nada. `contagem`/`intervalo`: desconta PASSO; ≤ EPS → `jogando`. Sai.
  2. `t += PASSO`; `relogio += PASSO`. Se `relogio ≥ round_s − EPS` → evento "tempo" e **fim de rodada (dele)**. Sai.
  3. `momento` `passou`/`raspou`: se `t ≥ ate − EPS` → `luta`. **Sai** (tudo parado na pausa).
  4. **Encaixe:** `aula` ou `parado` com `t ≥ m_ate − EPS` → **próximo movimento**; senão fica. `indo`: passo = `vel × PASSO`
     (`vel = speed × pos_speed[pos] / slow`, × `dart_mult` na escapada); se `|alvo − m| ≤ passo + EPS` → `m = alvo`, `parado`,
     `m_ate = t + (dwell_min + ud × (dwell_max − dwell_min)) × slow`; senão anda `passo` na direção do alvo.
  5. **Faixa:** `v = min(v + up_acc × PASSO, v_max)` se segurando, senão `max(v − down_acc × PASSO, −v_max)`; `y += v × PASSO`;
     `y < 0` → `y = 0, v = 0`; `y > 1 − h` → `y = 1 − h, v = 0`.
  6. **Barra:** dentro (`|m − (y + h/2)| ≤ h/2 + EPS`) → `dentro_s += PASSO`, `firme += PASSO`, e se `firme ≥ grip_s − EPS`,
     `barra += PASSO / fill_s`. Fora → `firme = 0`, `barra −= PASSO / drain_s`.
  7. `barra ≥ 1 − EPS` → `pos += 1`, `subidas += 1`; se `pos ≥ positions` → `finalizacoes += 1`, evento "finalizou", **fim de rodada (sua)**;
     senão `melhor_rod[r] = max(.., pos)`, barra = `start_fill`, `firme = 0`, `momento = passou`, `ate = t + pass_s`, `v = 0`,
     **mexer já** (`ate`), evento "subiu". Senão `barra ≤ EPS` → `raspadas += 1`, `pos = max(0, pos − 1)`, barra = `start_fill`,
     `firme = 0`, `momento = raspou`, `ate = t + sweep_s`, `v = 0`, **mexer já** (`ate`), evento "raspou".
- **Próximo movimento:** `g = seq[indice % n]`; `dart = g.ux < dart_chance`; `alvo = centro_de(g.ut, y + h/2)`; `indice += 1`; `indo`;
  evento "escapada" se dart.
- **Mexer já (quando):** se `m_estado != indo` → `parado`, `m_ate = quando` (o encaixe sai assim que a pausa acaba; também encerra a aula).
- **Fim de rodada (dono):** `resultado_rod[r] = dono`; sua → `vitorias += 1`, `melhor_rod[r] = positions`; dele → `derrotas += 1`; evento
  "rodada_sua"/"rodada_dele". Se `vitorias ≥ wins_needed` ou `derrotas ≥ wins_needed` ou `rodada == rounds` → `fim`, evento "fim".
  Senão `rodada += 1`, `relogio = 0`, `intervalo = break_s`, `pos = 0`, barra `start_fill`, `firme = 0`, `luta`, `segurando = false`,
  **faixa no pé** (`y = 0, v = 0`), mexer já (`t`).
- `sair()`: `fim` com `saiu = true` (vale na contagem). `venceu()` = `vitorias ≥ wins_needed`. `pontos()` = soma de `melhor_rod`. `nota()` = §3.
- Leitura: `estado()` → `{fase, rodada, rodadas, relogio, restante, intervalo, contagem, segurando, encaixe (m), encaixe_estado, faixa {y, h, v},
  dentro, encaixou (firme ≥ grip_s), barra, posicao, posicoes, momento, vitorias, derrotas, resultado_rod, pontos, meta (wins_needed),
  subidas, raspadas, finalizacoes, escapadas, nivel, primeira_vez, aula (m_estado == aula)}`;
  `pegar_eventos()` → "subiu" | "finalizou" | "raspou" | "escapada" | "tempo" | "rodada_sua" | "rodada_dele" | "fim"; `resultado()`.

### 6.3 Estado (`scripts/estado/treino_fora.gd`) e tela
- `_bloco_do("pegada")` → `gs.minigames.pegada`. `_elegivel`, `sortear` e `slot_de`: **sem mudança** (o `art` e o `slot` vêm do data).
- `convite_ir("pegada")`: `PegadaLogica.new(gs.minigames.pegada, nivel_treino(), gs._rng_treino, partidas_jogadas("pegada") == 0)`;
  `info` com `countdown_s`, `rounds`, `round_s`, `wins_needed`, `first_time`.
- `treino_concluir`: `"pegada"` → `_premio_pegada(j)` = `_treino_e_aquecido` com `venceu = j.venceu()`; devolve `{kind "pegada", pontos, meta,
  vitorias, derrotas, resultado_rod, subidas, raspadas, finalizacoes, nota, venceu, saiu, treino, atributos, fama 0, aquecido, aquecido_ja, sem_luta}`.
- `minigames_data.gd`: `_bloco_pegada` (faixas do §6.1). Mapa do código: acrescentar a P2f no fim de `docs/codigo/mapa.md`.
- **Ritmo da arte (lição 7):** a pausa `pass_s` 0,5 s é a da lógica; a tela toca a passagem do manifest e põe o número/selo no
  `contact_frames` da folha, nunca numa constante própria. Se a passagem da folha for mais longa que 0,5 s, a tela acelera a folha
  (fps do manifest × fator), não muda o dado.

## 7. Casos exatos (para o Programador e o QA)
**`seq_casos`:** 6 movimentos repetidos até 128: `(ut 0,80, ud 0, ux 1) (0,30, 0,5, 1) (0,75, 1, ux 0 = escapada) (0,20, 0, 1) (0,60, 0,5, 1)
(0,15, 1, 1)`. Nível 0, `primeira_vez` false, salvo dito. "Passo k" = k-ésima chamada de `passo(0.02)`, contada de 0 na criação; `segurar()`
do passo k é chamado **antes** desse passo. Saída completa: `polimento2f_sim.py casos`.

| # | Entradas | Esperado |
|---|---|---|
| T1 | nada | contagem acaba no passo **99**; 1º "raspou" no **142** (t 0,86: a faixa caiu da aula; encaixe ainda em 0,45); depois raspa a cada **72 passos** (0,64 s de barra 0,40 → 0 + 0,8 s de pausa); rodada 1 acaba no **699** (TEMPO, dele) → intervalo até o **774**; rodada 2 também dele: **fim em 1.375 passos**, 0 a 2, 16 raspadas, pontos 0, nota 0,25 |
| T2 | segura do passo 100 ao 129 | depois do passo k (pé da faixa, velocidade, encaixe, barra): k99 (0,295, 0, 0,45, 0,40); k100 (0,2974, 0,12, 0,45, 0,40); k105 (0,3454, 0,72, 0,45, 0,40); k110 (0,4510, **1,20** = v_max, 0,45, 0,3875); k129 (0,69 = topo, 0, 0,45, 0,15); k130 (0,688, −0,10, 0,45, 0,1375); k140 (0,558, −1,10, 0,45, 0,0125) |
| C1 | nada | = T1. Eventos: k142 raspou (faixa 0–0,31, encaixe 0,45); k214 raspou (encaixe 0,738); k286 raspou (0,795); k399 **escapada** |
| C2 | `segurar(true)` **uma vez só** (antes do passo 0 ou do 100) e nunca mais | k141 raspou (faixa 0,69–1,0, encaixe 0,45); k213 raspou (encaixe 0,322: fugiu para baixo); … A rodada nova zera o `segurando` (§6.2), então a **rodada 2 é jogada solta** (raspa no k874, k946…): 0 a 2, **15 raspadas**, nota 0,25 |
| C2b | `segurar(true)` **antes de todo passo** (segurar de verdade, inclusive depois do intervalo) | igual ao C2 na rodada 1; na rodada 2 raspa no k818, k890… (faixa no topo): 0 a 2, **16 raspadas**, nota 0,25, 1.375 passos |
| C3 | segura do 100 ao 111 | k153 raspou (faixa 0,019–0,329: subiu e desceu de novo); 0 a 2, 16 raspadas |
| R1 | robô exato: `segurar((m − centro) − 0,25 × v > −0,02)` em todo passo jogando | k161 subiu (t 1,24), k248 subiu, k373 **finalizou** (rodada 1), k480 raspou, k584 subiu, k671 subiu, **k758 finalizou, fim**: 2 a 0, 6 pontos, 6 subidas, 1 raspada, META, nota 1, t 11,68, dentro 7,98 s |
| R2 | R1 no nível 5 | k161, k248 subiu; k539 finalizou; k712, k799 subiu; **k937 finalizou, fim**: 2 a 0, 0 raspadas, t 15,26 |
| R3 | R1 no nível 0, `primeira_vez` | k161, k248 subiu; k335 finalizou; k478, k565 subiu; **k652 finalizou, fim**, t 9,56 |
Contas de apoio: `centro_de(u 0, sem anterior)` = 0,10; `(1, sem)` = 0,90; `(0,5, ant 0,45)` = 0,875; `(0, ant 0,45)` = 0,85; `(0,99, ant 0,45)` = 0,8995;
`(0,5, ant 0,80)` = 0,25. Nota: 0 = 0,25; 2 = 0,50; 3 = 0,625; 5 = 0,875; 6 = 1.
O QA confere também: `segurar()` fora de `jogando` não move nada; `sair()` na contagem dá nota 0,25 e `saiu`; a faixa nunca sai de [0, 1 − h].

## 8. Teto de 10% (24 jogadores, todos os minigames juntos)
**Como medi:** `SIM_P2F_TETO=1 polimento2f_sim.py teto` roda a mesma corrida da P2c/P2d/P2e (8b4 inteira; `todos_max` = nota máxima em todo
minigame, AQUECIDO sempre que pode) com o sorteio de vagas e a Pegada no JJ. No simulador a Pegada é o Choque com o `max_seconds` dela (mesma
conta, mesma META → AQUECIDO), como o Aparador e o Na Medida. Só as 2 combinações do JJ mudam (as outras 4 têm o sorteio idêntico), então rodei
as duas, 4/s e 3/s, CENTRO 1/0, as 5 variantes, **24 jogadores** por linha (saída completa no scratchpad da sessão, `teto_p2f_bjj.txt`).

**Resultado** (pior trecho de cada variante):
| Variante | JJ Finalização (4/s C1 / 4/s C0 / 3/s C1 / 3/s C0) | JJ Por cima (idem) | Pior |
|---|---|---|---|
| `so_7a2` (só os minigames do Osmar, nota máxima) | 3,3 / 3,9 / 4,8 / 4,3% | 3,0 / 3,9 / 5,0 / 4,6% | 5,0% |
| `so_regiao` (sem minigame) | 3,2 / 5,1 / 5,0 / 3,5% | 4,9 / 7,7 / 5,9 / 7,3% | 7,7% |
| `tudo_max` (minigames + região + Ronda, no máximo) | 4,9 / 6,2 / 7,2 / 5,7% | 6,1 / 7,7 / **8,4** / 7,3% | **8,4%** (Por cima 3/s, CENTRO 1, James) |
| `tudo_piso` | 3,8 / 5,1 / 5,0 / 4,5% | 4,9 / 7,7 / 7,3 / 7,3% | 7,7% |
- **JJ: pior trecho 8,4%**, o mesmo número da P2c/P2d/P2e (era exatamente esta linha). Boxe 6,4% e Muay Thai 8,1% não mudam (sorteio idêntico).
  **Pior trecho de tudo, com os 4 minigames de AQUECIDO: 8,4% ≤ 10%: cumpre.** Nenhum corte. Folga de 1,6 ponto mantida.
- Motivo: a Pegada ocupa metade da **mesma vaga** do Choque, com o mesmo `max_seconds` 20 e o mesmo AQUECIDO (1 por luta). Se um dia passar,
  o 1º corte é `pegada.reward.max_seconds`, não o AQUECIDO (lição 11).

## 9. `foto.gd`: quem ignora todos os convites
**Foto idêntica à main**, sem mudar o `foto.gd`:
- não é do JJ: o sorteio dá **o mesmo id** da main para todo `u` (§4.3);
- é do JJ: muda só o **tipo** do balão (Pegada em metade das vagas de treino), que vive em `career.training_invite` (o `foto.gd` já apaga);
  a vaga e o `streak` são os mesmos da main;
- o sorteio usa a semente própria; `minigames_played.pegada` só aparece depois de jogar.

**Muda de propósito para quem joga (JJ):**
| O quê | main | P2f |
|---|---|---|
| Convites de treino | todos Choque | metade Choque, metade Pegada (a mesma quantidade) |
| Treino por partida do jogador médio | Choque do JJ: 93% → 69% do máximo | Pegada: 100% → 90% |
| Chance de AQUECIDO do médio | 81% → 27% | 92% → 36% |
| Save | — | `"pegada"` em `open/last`, `minigames_played.pegada` |
| FAMA, Demonstração, pista do vulto, número de convites | — | **iguais** |

## 10. Pedidos para a arte e para a UI (sem desenhar)
### 10.1 Diretor de Arte / Artista de Personagens (skill `padrao-personagem`)
- **Escala x2, fundo próprio desde o início** (lição 1). O verbo não mira o corpo (a precisão está na barra, que é HUD), e a cena precisa dos
  **dois corpos inteiros deitados** + a pose da raspada (pernas para cima) + o Osmar de joelhos. Em x3 não cabe. **Personagens x2**
  (folhas de chão ampliadas ×2, nearest) e **fundo `pegada_bg` pintado nativo em 320×180 e ampliado ×2**.
- **Fundo:** o **tatame** da academia depois da aula (placas de EVA com emenda, uma faixa de kimono largada na parede, garrafa d'água, luz de
  lâmpada). Parede lisa atrás (para a frase e o PREPARAR) e **uma faixa lisa à direita** (x ≥ ~470 em 640×360) para a barra vertical.
- **Lutador** (5 luvas, camadas e paleta do discípulo; x2): as **posições e passagens do `fighter_jj_ground_disc`** (P1a) servem de base, mas
  com o **parceiro** no lugar do boneco: guarda (por cima), passagem, montada, chave de braço. **Novas:** "raspado" (de costas, pernas para o
  alto, cara de "ué", 2 quadros), "tempo" (sentado, mão na nuca). Contato (`contact_frames`) em cada passagem, como no P1a.
- **Parceiro** (`spar_partner_jj_*`, o sparring do Choque; x2): por baixo na guarda fechada, de lado (cem quilos), montado por baixo, na chave
  com **3 tapinhas** no chão (3 quadros, o 3º é o contato da finalização), **por cima rindo** (raspou), braço levantado (tempo), levantando.
  **Nenhuma folha recortada do boneco:** o boneco do P1a fica no P1a.
- **Osmar** de joelhos ao lado, de juiz (pose nova: mão no tatame; "isso!" do P2d serve na finalização).
- **Ícone 16×16 `icon_pegada_16`:** mão fechada segurando uma ponta de faixa, no molde de `icon_aparador_16` e `icon_medida_16`.
- **Barra (pedido junto com a UI):** a barra é **uma corda/faixa de kimono vertical**; a sua faixa é **um nó/pegada** que desliza nela (cor da
  sua faixa de graduação, se já existir no save; senão branca); o encaixe é **uma manga de kimono** pequena. Nada de peixe, anzol, boia.

### 10.2 Designer UI/UX
- **Tela própria** `ui/tela_pegada.gd` no esqueleto das telas de minigame (contagem, SAIR, prêmio em `janela_premio_treino.gd` com `_montar_pegada`).
- **Barra vertical** ~24×240 px (1x, 640×360) à direita dos corpos; ao lado dela, **a barra da posição** (fina, 6 px, enche de baixo para cima)
  e, em cima, **3 degraus** (GUARDA / PASSAGEM / MONTADA) com o atual aceso. A faixa com borda clara quando "encaixou" (firme ≥ grip_s):
  é o sinal de que está enchendo. Cor **e** textura diferentes para a faixa e o encaixe (daltonismo).
- **HUD:** `pegada_round` "RODADA {n}/3" com 3 bolinhas (sua/dele), tempo da rodada, nada mais escrito durante o jogo.
- **Frase (`pegada_tip`) no centro, em placa**, abaixo do PREPARAR, com margem **medida contra as cabeças dos dois e o Osmar** (lição 3/R2),
  desde a contagem; some na 1ª subida ou no fim da aula; nas partidas seguintes só na contagem.
- **Retorno:** subiu = selo da posição nova grande + "+1" pequeno; finalizou = letreiro `pegada_finish` + tapinhas; raspou = rótulo cinza
  `pegada_swept` curto ao lado (nunca sobre o rosto); tempo = `pegada_time`; escapada = `pegada_escape` **só se ele saiu de dentro da faixa** (lição 9).
- **Fila de textos:** uma subida/raspada nova apaga o texto anterior; o letreiro da finalização some no fim do intervalo.
- **`ui_align` / `ui_audit` (pasta `tools/ui/audit/`, `estados_p2f.gd`, sem `ignore` novo), capturas no quadro do contato (lição 6/7):**
  `p2f_balao_garagem`, `p2f_balao_academia` (balão `invite_pegada` com `icon_pegada_16`); `p2f_contagem` (frase em placa + aula: encaixe parado
  dentro da faixa); `p2f_primeira` (1ª vez, faixa caindo da aula); `p2f_faixa_topo` e `p2f_faixa_pe` (faixa encostada no topo e no pé, encaixe
  em `m_max`/`m_min`, nada cortado); `p2f_encaixou` (borda clara, barra enchendo); `p2f_guarda`, `p2f_passagem`, `p2f_montada` (cada posição
  parada); **`p2f_subiu_passagem`** e **`p2f_subiu_montada`** (quadro do contato da passagem); **`p2f_finalizou`** (contato da chave) e
  **`p2f_tapinha`** (3º tapinha + letreiro); **`p2f_raspou`** (você de pernas para cima + parceiro rindo, quadro do contato) e
  **`p2f_raspou_levanta`** (volta à posição de baixo); `p2f_escapada`; **`p2f_tempo`** (rodada dele) ; `p2f_intervalo` ("RESPIRA", 2/3,
  faixa no pé); `p2f_faixa_estreita` (nível 5, `band_h` 0,30, montada); **fim**: `p2f_premio_aquecido` (2 a 0, 6 pontos), `p2f_premio_virada`
  (2 a 1), `p2f_premio_ja`, `p2f_premio_zero`, `p2f_premio_sair` (números coerentes).
- **Fechamento (lição 10):** depois de qualquer retoque, refazer `ui_audit --estados todos --estrito` e as capturas antes da revisão.

## 11. Textos ([TXT:...] para o Roteirista; sugestão entre aspas)
`[TXT:pegada_name]` "PEGADA" · `[TXT:invite_pegada]` 3 falas do Osmar ("tatame livre.\nbora rolar um pouco?") ·
`[TXT:pegada_tip]` "SEGURE PARA SUBIR, SOLTE PARA DESCER. NÃO DEIXE A MANGA ESCAPAR." ·
`[TXT:pegada_round]` "RODADA {n}/{t}" · `[TXT:pegada_break]` "RESPIRA" · `[TXT:pegada_pos_0]` "GUARDA" · `[TXT:pegada_pos_1]` "PASSAGEM" ·
`[TXT:pegada_pos_2]` "MONTADA" · `[TXT:pegada_passed]` "PASSOU!" · `[TXT:pegada_mounted]` "MONTOU!" · `[TXT:pegada_finish]` "FINALIZOU!" ·
`[TXT:pegada_swept]` lista de 3 curtas ("RASPOU!", "OPA, VIROU.", "DE NOVO.") · `[TXT:pegada_time]` "TEMPO!" · `[TXT:pegada_escape]` "ESCAPOU!" ·
`[TXT:pegada_osmar_finish]` "isso! bateu." · `[TXT:pegada_reward_title]` (+ `_meta`, `_zero`; o nome do minigame aparece **uma vez**, no título) ·
`[TXT:pegada_result_line]` "RODADAS {v} A {d}, {f} FINALIZAÇÕES, {r} RASPADAS" (sem a palavra PEGADA; lição 8).
AQUECIDO e atributos reaproveitam `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr` e a linha de "já guardado". Listas com variação
escolhem por índice determinístico (nº da raspada), nunca pelo `_rng_fala`.

## 12. Decisões em aberto (cada uma com a recomendação)
| # | Decisão | Recomendação | Alternativa |
|---|---|---|---|
| D1 | O que acontece quando a posição esvazia na guarda | **Ele raspa, você fica na guarda, 0,8 s, rodada continua** (erro curto; só o relógio perde a rodada) | raspou na guarda = rodada dele (mais tenso, partidas mais curtas, mas um erro no começo encerra a rodada) |
| D2 | O encaixe "foge da sua faixa" | **Sim** (é o que faz "segurar sempre"/"pisca-pisca" ficarem no piso, §2.7) | alvos sorteados sem olhar a faixa: numa versão anterior o pisca-pisca venceu ≥ 1 rodada em até 35% das partidas |
| D3 | Escala | **x2 com fundo próprio (tatame) em 320×180** | x3 (plano fechado): os dois deitados + a raspada não cabem |
| D4 | META | **Vencer a melhor de 3** (médio: 92% → 36%) | META por pontos (`goal` 6 sem exigir 2 rodadas): mais AQUECIDO no Kid, mas "perdi e ganhei AQUECIDO" confunde |
| D5 | Controle | **Segurar o botão esquerdo** em qualquer lugar (fora do SAIR) | também a barra de espaço (fica para a tela de configurações, como as teclas dos outros) |
| D6 | Rosto e local | **O sparring do Choque do JJ e o Osmar em todo local, um fundo** (como P2d/P2e) | figurino por local |
| D7 | Nível 0 generoso | **Manter** (médio bate a meta em 92% no Dudu; o Choque do JJ dá 81%). O extra do escopo obriga o Kid a ficar ≥ 67% em "vence ≥ 1 rodada", e a curva é íngreme | encaixe mais rápido no nível 0 (0,48): médio ~66% de META no Dudu, o Kid fica igual |
| D8 | Pisca-pisca no ritmo que mais o ajuda leva 1 rodada em 8% das partidas no Dudu (nunca a META) | **Aceitar** (nunca vence a melhor de 3; média de todos os ritmos 0,2%; 0% no Kid) | `grip_s` 0,35: pior ritmo ~3%, mas o médio no Kid cai abaixo dos 67% pedidos |

## 13. Resumo
- **Verbo:** dosar. Segurar sobe a sua faixa, soltar ela cai (inércia curta). O encaixe (a manga dele) anda e **foge da sua faixa**; dentro dela
  por 0,30 s seguidos, a posição enche (1,6 s de 0 a 1); fora, esvazia. Cheia = guarda → passagem → montada → **finalização**; vazia = **ele raspa**
  (0,8 s cômicos, volta uma posição, sem perder ponto).
- **Melhor de 3 rodadas de 12 s**; finalizou = rodada sua, tempo = dele. **Máximo 41 s de tela** (médio: 23 → 31 s).
- **Medido:** robô do QA sobe a aula 1,25 s depois do VAI em 100% e vence em 100% na 1ª partida; **médio vence ≥ 1 rodada em 98% → 70%**
  (1ª partida 97,5–100%); **AQUECIDO do médio 92% → 36%** (Choque do JJ 81% → 27%). Segurar sempre, soltar sempre, afobado e aleatório:
  **0 rodadas**; ritmo fixo: média 0,2%, pior ritmo 1 rodada em 8% no Dudu; **nenhum chega à META**.
- **Prêmio e sorteio:** iguais aos outros. Pegada divide a vaga `train` do Choque com quem é do JJ (22% / 22% / 56%, nunca 3 iguais); para os
  outros o sorteio é **idêntico** à main; 14,9 convites/h. **Save v13** sem campo novo; **foto de quem ignora: idêntica**.
  **Teto:** JJ 8,4%, pior geral **8,4%** com 24 jogadores, tudo junto. Cumpre sem corte.
- **Arte:** x2 com fundo próprio (tatame), poses de chão do P1a com o parceiro no lugar do boneco + raspado, tapinhas, tempo; ícone `icon_pegada_16`.
- **Decisões em aberto:** D1 (raspar na guarda não tira a rodada), D2 (encaixe foge da faixa), D4 (META = vencer a melhor de 3), D7 (Dudu generoso),
  D8 (pisca-pisca no melhor ritmo leva 1 rodada em 8%).

## 14. Decisões do dono (2026-12-06)
Todas pela recomendação: D1 raspou = volta 1 posição e a rodada segue; D2 o encaixe foge da faixa; D3 x2 com tatame próprio 320×180;
D4 META = vencer a melhor de 3; D5 só botão esquerdo; D6 um parceiro, um fundo e um figurino em todo local; D7 Dudu fica em ~92% de AQUECIDO;
D8 aceito o ritmo fixo levar 1 rodada (nunca a partida) em ~8% das partidas no Dudu.
