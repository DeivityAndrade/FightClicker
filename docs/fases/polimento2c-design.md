# Polimento 2c: Demonstração na praça (design)

Designer de Jogo, 2026-12-05. Base: `polimento2-escopo.md` (regras gerais, P2c, P2d e **Decisões do dono 2026-12-04**: convites por
**sorteio**, mesmo número de convites), `docs/propostas/minigames-novos-ideias.md`, `fase7a2-design.md` (convite, Panfletagem, teto),
`polimento2c-textos.md` (Roteirista: nomes e chaves usados aqui).
Dados já gravados em **`data/minigames.json`**: bloco `demo`, `invite.draw`, `invite.kinds.demo`, `invite.choice = "draw"` e o
`black_cat_seed.rumor` apontando para a Demonstração. Os blocos `flyers` e `invite.kinds.flyers` **já saíram do JSON** (o Programador
tirou a Panfletagem do código); os números dela ficam só no simulador, como referência histórica (`tools/sim/fase7a2_sim.py`,
`FLYERS_HIST`, valores exatos de antes do P2c), para a comparação de FAMA e a corrida do teto.
Simulador: **`tools/sim/polimento2c_sim.py`** (`demo`, `primeira`, `reacao`, `sorteio`, `casos`, `teto`). Nenhuma lógica de jogo escrita.
**Revisão pós-QA (2026-12-05, B1/B2):** 1ª tábua alargada de 0,30 para **0,44** (§2.4, §2.6, §7); o simulador volta a rodar todas as
seções no repositório.

## 0. Em uma frase
O Osmar chama para uma **demonstração na praça, de dia**: a escola quebra tábuas na calçada para chamar aluno. **Segure** o clique e
a barra de força sobe; **solte** com o ponteiro na **faixa verde** e a pilha quebra. A cada acerto a pilha cresce: **tábua → telha →
tijolo**. 30 s. Prêmio: **FAMA**, igual à Panfletagem. Na campanha 2+, um **vulto de capuz** aparece no fundo do público (a pista do
Gato Preto que a Panfletagem dava).

## 1. Regras fixas e como o design as cumpre
| Regra | Como fica |
|---|---|
| Opcional, tela própria, convite do Osmar | Mesmo balão, mesma vaga e mesmo relógio do convite da 7a2 (`invite`: 1º aos 300 s de sala, depois a cada 240 s, some em 60 s). Só muda **qual** minigame vem (§4) |
| Ritmo igual ao de hoje | O relógio do convite não muda nem uma chave. O sorteio escolhe o tipo, não cria convite |
| Relógio da campanha parado; ignorar e ir não custam nada | Igual à 7a2 (estado `treino_fora`, só a equipe produz enquanto o jogo roda) |
| 1 frase de instrução; 1ª vez mais lenta | `demo_tip`: "SEGURE PARA CARREGAR. SOLTE NA FAIXA." A **1ª tábua** é sempre lenta e larga; a **1ª partida da vida** é toda 25% mais lenta (§2.4) |
| Erro cômico, sem dor | Erro só custa tempo (a animação da tábua que não quebra). Nenhum ponto perdido, nenhuma dor (§2.3) |
| SAIR leva o que já fez | FAMA pelos acertos até ali, piso incluído (§3) |
| FAMA por minuto ±10% da Panfletagem | Mesma duração, mesma conta de FAMA; a nota do jogador médio fica a **+3%** (§3.2) |
| Teto ≤ 10% com 24 jogadores | §8 |
| Quem ignora = foto idêntica | §7 |

## 2. A Demonstração
### 2.1 A tela e a regra
- Praça de dia, o lutador ao lado de uma **pilha** sobre dois apoios (blocos de concreto), público em semicírculo atrás.
  Ao lado, uma **barra de força vertical** (0 embaixo, 1 em cima) com uma **faixa verde**.
- **Segurar** (clique do mouse ou espaço) = o ponteiro sobe de 0 a 1 em `fill_s` segundos, em linha reta (velocidade constante).
- **Soltar** = o golpe, julgado pela posição `p` do ponteiro na hora:

| Onde estava o ponteiro | Resultado | Na tela (chaves do Roteirista) |
|---|---|---|
| `p < z0` (abaixo da faixa) | **CEDO**: força fraca | a mão bate e a tábua nem se mexe: `demo_miss_early` |
| `z0 ≤ p ≤ z1` (na faixa) | **QUEBROU**: +1 acerto, a pilha cresce | `demo_hit_plank/tile/brick` + `demo_cheer_*` |
| `p > z1`, ou o ponteiro chegou em 1 ainda segurando | **TARDE**: passou do ponto | a mão passa raspando / a tábua escapa: `demo_miss_late` (tijolo: `demo_miss_brick`) |

- Depois do golpe vem uma pausa curta: `hit_s` **1,0 s** no acerto (quebra, público, pilha nova sobe) e `miss_s` **1,2 s** no erro
  (a piada). Nessa pausa apertar não carrega nada; **quem continua segurando começa a carregar sozinho quando a pausa acaba** (ninguém
  precisa "soltar e apertar de novo" para descobrir que o jogo voltou).
- A faixa **muda de lugar a cada tentativa** (centro sorteado entre `center_min` 0,55 e `center_max` 0,85), exceto na 1ª tábua.
  Assim o jogador olha a barra, não decora um tempo.
- **Dura 30 s** (`duration_s`) depois de 2 s de contagem. Carregando quando o tempo acaba = a tentativa não conta (nem acerto nem erro).
- **Sem multa por erro:** a Panfletagem tirava meio ponto por erro para impedir o "clica em todo mundo". Aqui o "aperta e solta
  depressa" (afobado) só faz CEDO, e cada erro já gasta 1,2 s: medido, o afobado faz **0 acertos** (§2.5). Multa seria punição dupla.

### 2.2 A pilha (`demo.piles`, uma linha por acerto já feito)
| Acertos já feitos | Pilha | Largura da faixa (antes do nível) |
|---|---|---|
| 0 | 1 tábua (**1ª tábua**, regra própria, §2.4) | 0,44 (`first_plank.width`; a linha 0 do `piles` só dá o desenho) |
| 1 | 2 tábuas | 0,26 |
| 2 | 3 tábuas | 0,23 |
| 3 | 1 telha | 0,20 |
| 4 | 2 telhas | 0,18 |
| 5 | 3 telhas | 0,16 |
| 6 | 1 tijolo | 0,14 |
| 7 | 2 tijolos | 0,13 |
| 8 ou mais | 3 tijolos (fica nela) | 0,12 |
Faixa final: `z0 = max(zone_lo 0,30, centro − largura/2)` e `z1 = min(zone_hi 0,95, centro + largura/2)`, com largura = `width ×
width_mult` do nível. Errar não derruba a pilha: tenta de novo a mesma. A pilha "impossível" fica para a Fase 10.

### 2.3 Acerto e erro: o que conta
- **Acerto** = +1 no contador ("{n} DE {goal}"). Nada mais muda (a pilha e a faixa da próxima).
- **Erro** = `erros += 1` (só para a tela e o teste; não entra no prêmio). Separado em `cedo` e `tarde` para a UI escolher a piada.
- Meta (`goal`) **11** acertos = prêmio cheio. É chegar aos **tijolos** (o 7º acerto já é tijolo): "A PRAÇA INTEIRA OLHOU".

### 2.4 Velocidade e "1ª vez mais lenta"
| Nível (= índice da escada, como a Panfletagem: 0 Dudu ... 5 Kid; liga/escada completa = 5) | `fill_s` (0→1) | `width_mult` |
|---|---|---|
| 0 | 1,50 s | 1,00 |
| 1 | 1,45 s | 0,96 |
| 2 | 1,40 s | 0,92 |
| 3 | 1,35 s | 0,88 |
| 4 | 1,30 s | 0,84 |
| 5 | 1,25 s | 0,80 |

- **1ª tábua de toda partida** (`acertos == 0`, inclusive se errou e tenta de novo): sempre **centro 0,70, largura 0,44, `fill_s` 1,95 s**,
  em qualquer nível (`first_plank`). Faixa de 0,48 a 0,92 = **0,86 s** de janela; o ponteiro leva 0,94 s para chegar nela.
- **1ª partida da vida** (`permanent.minigames_played.demo == 0`, §5): todo `fill_s` × **1,25** (`first_time.slow_mult`), a 1ª tábua
  inclusive (2,44 s; janela de 1,07 s).
- Por que a 1ª tábua não depende do nível: o critério 1 é "acerta a 1ª tábua na 1ª tentativa só com a frase". Medido (§2.5 e §2.6):
  **99,9%** do novato e **100%** de quem mira no centro e só reage (0,25 s), em qualquer nível.
- Por que 0,44 e não 0,30 (QA, B2): quem mira no centro e solta **depois** de ver o ponteiro chegar fica sempre atrasado em
  `reação / fill` da barra (0,25 / 1,95 = 0,128). Com ±0,08 de erro, o pior solta em centro + 0,21: a metade da faixa precisa ser ≥ 0,21.
  Mexi só na largura (centro e velocidade iguais), o que muda o menor número de casos de teste.

### 2.5 Medido (`polimento2c_sim.py demo` e `primeira`, 300 partidas por célula; 1.000 jogadores na 1ª tábua)
Robôs: o jogador mira o meio da faixa e solta com um erro de tempo (desvio padrão σ). **parado** (não aperta), **afobado** (aperta e
solta logo), **distraído** (σ 0,13 s, 25% das vezes solta a esmo, demora 0,9 s para apertar), **médio** (σ 0,09 s, 10% a esmo, 0,5 s),
**bom** (σ 0,06 s, 3%, 0,35 s), **perfeito** (no meio, 0,25 s), **novato** (nunca viu: σ 0,15 s, tende a soltar tarde, demora 1,2 s).

Acertos (média) / erros / nota (% do prêmio máximo); entre parênteses, a nota da **Panfletagem** com o robô de mesmo nome (7a2 §4.3):
| Perfil | nível 0 | nível 2 | nível 3 | nível 5 |
|---|---|---|---|---|
| parado | 0 / 0 / 25% (25%) | 0 / 0 / 25% (25%) | 0 / 0 / 25% (25%) | 0 / 0 / 25% (25%) |
| afobado | 0 / 18,5 / 25% (26%) | 0 / 18,5 / 25% (25%) | 0 / 18,5 / 25% (25%) | 0 / 18,5 / 25% (25%) |
| distraído | 6,1 / 3,6 / 67% (54%) | 5,8 / 4,1 / 64% (52%) | 5,6 / 4,3 / 63% (50%) | 5,2 / 4,9 / 61% (48%) |
| **médio** | 8,6 / 2,7 / **83%** (79%) | 8,3 / 3,2 / **82%** (79%) | 8,1 / 3,6 / **80%** (77%) | 7,7 / 4,3 / **77%** (75%) |
| bom | 10,9 / 1,1 / 97% (94%) | 10,7 / 1,7 / 96% (94%) | 10,6 / 2,0 / 95% (94%) | 10,2 / 2,8 / 93% (94%) |
| perfeito | 12,9 / 0 / 100% (97%) | 13,0 / 0 / 100% (97%) | 13,2 / 0 / 100% (98%) | 13,9 / 0 / 100% (98%) |
(~10 a 14 tentativas em 30 s. O perfeito passa da meta: a nota trava em 100%.)

**1ª tábua na 1ª tentativa, na 1ª partida da vida:** novato **99,9%** (era 97,7% com 0,30), médio 95,9% (94,0%), distraído 89,1%
(83,9%; os ~11% são o "solta a esmo" do robô), iguais nos níveis 0, 2 e 5. **Critério 1 do escopo: cumpre no design** (o dono confirma).

Leitura: o **erro do afobado não paga** (0 acertos), **o médio e o bom ficam na Panfletagem** (+1 a +4 pontos de nota) e o
**distraído ganha +12** pontos: é de propósito, era quem a Panfletagem castigava por não entender o sinal (a queixa do dono).

### 2.6 1ª tábua no modelo do QA (`polimento2c_sim.py reacao`, 20.000 jogadores por linha; = `tests/qa_p2c_primeira.gd`)
Reação fixa, erro uniforme de ±0,08 na barra. **A** = mira no centro e solta a reação depois de ver o ponteiro chegar (atraso puro);
**B** = solta a reação depois de o ponteiro entrar no verde; **C** = compensa a reação e mira no centro.
| Reação | Partida | Faixa 0,30 (antes): A | **Faixa 0,44 (agora): A** (tarde) | B | C |
|---|---|---|---|---|---|
| 0,25 s | 1ª vez da vida (fill 2,44 s) | 76,5% | **100%** (0%) | 100% | 100% |
| 0,25 s | seguintes (fill 1,95 s) | 58,2% | **100%** (0%) | 100% | 100% |
| 0,30 s | 1ª vez da vida | 64,2% | **100%** (0%) | 100% | 100% |
| 0,30 s | seguintes | 41,6% | 87,0% (13,0%) | 100% | 100% |
Meta do QA (A ≥ 90% com 0,25 s, na 1ª vez e depois): **cumpre com folga**. O simulador reproduz o QA (76,6% / 58,6% no Godot).
Alternativas medidas (A, 0,25 s, seguintes): 0,40 → 90,2% (no limite); 0,42 → 96,5%; 0,40 com `fill_s` 2,20 → 100% (mas mexe em
quase todos os casos D). Ninguém erra "cedo" no modelo A, e B/C seguem 100%: a faixa maior não deixa a 1ª tábua "sem jogo",
porque é uma só por partida (a 2ª já cai para 0,26 × nível).

## 3. Prêmio: herda a Panfletagem
### 3.1 FAMA (mesma conta, mesmas chaves em `demo.reward`)
```
fama_max = max(min_fame 5, fame_share 0,25 × prize_fame do próximo adversário)   # liga / escada completa: o Kid (como hoje, 8a1)
nota     = floor 0,25 + 0,75 × min(1, acertos / goal 11)
fama     = max(1, arredonda(fama_max × nota))                                     # arredonda = floor(x + 0,5)
```
Piso e teto por adversário iguais aos da Panfletagem (Dudu 1/5 … Kid 13/50). Vai para `gs.fama` na hora, com os mesmos sinais
(`fama_mudou`, `escada_mudou`, `economia_mudou`). Nada de treino, atributo ou AQUECIDO.

### 3.2 FAMA por minuto de minigame (critério 2)
Os dois duram o mesmo (2 s + 30 s + a tela de prêmio), então FAMA por minuto = FAMA por partida. Média dos 6 níveis:
| Perfil | Demonstração | Panfletagem | Razão |
|---|---|---|---|
| parado / afobado | 5,7 | 5,7 | 1,00 |
| distraído | 13,8 | 10,9 | 1,27 |
| **médio** (a régua) | **17,5** | **16,9** | **1,03** |
| bom | 20,9 | 20,8 | 1,00 |
| perfeito (o do teto) | 22,2 | 21,7 | 1,02 |
| média dos 4 que jogam | | | 1,08 |
**Cumpre (±10%)** no jogador médio, no bom, no máximo e na média dos quatro que jogam. A única linha fora é o distraído (+27%; era
+26% com a 1ª tábua de 0,30), explicada acima: é de propósito. A 1ª tábua mais larga quase não mexe na FAMA (é 1 tábua por partida). Alavanca: `demo.goal` (11 → 12 baixa todos ~5%).

**Consequência a registrar (não é do critério):** com o sorteio a Demonstração sai em ~50–56% dos convites, contra ~35% da Panfletagem
hoje (7a2 §8.4: Choque ~9, Panfletagem 3–5 em 8 campanhas). Quem vai em tudo junta **mais FAMA por campanha** (~1,5×), o que somava
+4–8% de Legado em 8 campanhas e passa a somar ~+6–12%. A FAMA não mexe nos dias da campanha (o teto de 10% não muda por isso).
Se o Diretor quiser a FAMA por campanha igual à de hoje: `invite.draw.kinds.demo.weight` 1,0 → 0,6. Recomendo deixar 1,0 (ver D2).

### 3.3 A pista do vulto (marco `black_cat_rumor_heard`, mesmo nome)
- Mesma regra de hoje, trocando o lugar: na **abertura da Demonstração**, uma vez na vida do save, na 1ª Demonstração jogada com o
  recorte do jornal já visível (campanha 2+, marco `garage_saved`, e na academia o marco da cena; `_recorte_condicoes()` sem mudança).
- Na partida da pista, o **vulto de capuz fica no fundo do público** a partida inteira (só visual), com a legenda `black_cat_crowd_tag`
  e a fala do Osmar `black_cat_rumor_demo` na abertura (`rumor.where = "demo_intro"`, `text_key = "black_cat_rumor_demo"`).
  O marco é gravado quando a fala aparece (como hoje). Nas partidas seguintes o vulto **não** aparece (ver D3).
- **Mesmo ponto da campanha:** hoje a 1ª Panfletagem da campanha 2 é sempre o **2º convite** (o 1º é o Choque). Com o sorteio
  (§4.3): 52% no 1º convite, 40% no 2º, 9% no 3º, nunca depois (a regra de "nunca 3 iguais" garante). **Mesma campanha, 91% no mesmo
  convite ou antes, no pior caso 1 convite (4 min de sala) depois.** A Ronda abre "1 campanha depois da pista" (`ronda.json`), logo não muda.
- Quem ignora os convites nunca ouve a pista (como hoje; a Ronda abre pela regra `no_rumor_from_campaign` 5).

## 4. O sorteio dos convites (prepara a P2d)
### 4.1 Quem pode ser chamado (`invite.kinds`)
| id | Minigame | Elegível quando |
|---|---|---|
| `spar` | Choque | com arte (`arte_id != ""`) |
| `demo` | Demonstração | marco `garage_saved` (a regra exata da Panfletagem) |
| (P2d) id da arte | Aparador / Na Medida / Pegada | será definido na P2d (com arte e o minigame da arte existindo). **Na P2c não existe** |
Quem recebia a Panfletagem recebe a Demonstração, nas mesmas condições: na 1ª carreira, depois do cinturão e antes da arte, **só a
Demonstração**; com arte, Choque e Demonstração sorteados.

### 4.2 A regra (`invite.choice = "draw"`, números em `invite.draw`)
Quando o convite vai abrir (mesmo instante de hoje):
1. `eleg` = os elegíveis, **na ordem do `invite.draw.kinds`** (`spar`, depois `demo`; a P2d põe o da arte entre os dois).
2. **Nunca 3 iguais seguidos:** se o último oferecido já saiu `max_repeat` (**2**) vezes seguidas, ele sai da lista (se sobrar outro).
3. **AQUECIDO guardado** (`warm_excludes` true): saem os que dão AQUECIDO (`gives_warm`: `spar`; na P2d, o da arte), se sobrar outro.
   É a regra "AQUECIDO → Panfletagem" de hoje, generalizada.
4. Sobrou 1: é esse. Senão, peso = `weight` (1,0 cada); **o último oferecido vale `weight × last_mult` (0,5)**.
5. `u` = `randf()` de um `RandomNumberGenerator` **novo**, com
   `seed = seed_a × numero_carreira() + seed_b × offered + seed_c` (1000003, 7919, 17), onde `offered` = convites já oferecidos nesta
   campanha (§5). Escolhe o 1º da lista em que a soma acumulada dos pesos passa `u × soma total`.
6. Grava `last` = escolhido, `streak` = `streak + 1` se igual ao anterior, senão 1, e `offered += 1`.
- **Por que essa semente:** o sorteio não toca em `rng`, `_rng_evento`, `_rng_fala`, `_rng_sucessao` nem `_rng_treino` (a foto não
  muda; §7), é **reproduzível** (fechar e abrir o jogo dá o mesmo convite: sem "recarregar para trocar") e testável.
- **Ordem 2 antes de 3, de propósito (observação do QA, caso S8):** com AQUECIDO guardado, o Choque ainda sai 1 vez a cada 3 (depois
  de 2 Demonstrações seguidas), porque "nunca 3 iguais" vence "quem dá AQUECIDO sai". **O AQUECIDO não acumula** (conferido em
  `treino_fora.gd` `_premio_spar`: é um `bool`; vencer o Choque com ele guardado só devolve `aquecido_ja`, "AQUECIDO JÁ GUARDADO",
  sem bônus a mais). Esse Choque é só um convite a mais: rende o treino de atributos de sempre (já medido no teto, §8) e nenhum
  AQUECIDO extra. **A regra fica:** sem ela, quem guarda o AQUECIDO e não luta veria só Demonstração para sempre, e a frase do
  escopo ("AQUECIDO não acumula, 1 por luta") continua valendo.
- Ignorado ou aceito, conta igual (como o "último oferecido" de hoje).
- O 1º convite da campanha também é sorteado (hoje era sempre o Choque).

### 4.3 Medido (`polimento2c_sim.py sorteio`, 20.000 convites por linha)
| Cenário | Parte de cada um | Repete o anterior | 3 iguais seguidos | 1ª Demonstração no convite 1 / 2 / 3 / 4+ |
|---|---|---|---|---|
| P2c, vai em tudo e vence (AQUECIDO) | Choque 44% / Demo 56% | 23% | **0** | 52% / 40% / 9% / 0% |
| P2c, sem AQUECIDO | 50% / 50% | 24% | **0** | 52% / 33% / 15% / 0% |
| P2d (prévia), 3 tipos, vence | Choque 25% / arte 25% / Demo 50% | 19% | **0** | 34% / 46% / 14% / 6% |
| P2d (prévia), 3 tipos, sem AQUECIDO | 33% / 33% / 33% | 16% | **0** | 34% / 26% / 17% / 22% |
Responde à preocupação do Diretor: **o sorteio nunca repete o mesmo 3 vezes** e repete 2 vezes em ~1 de cada 4–6 convites (com peso
0,5 para o último). Variedade sem virar ordem fixa.

## 5. Save (continua v13; só campos opcionais)
### 5.1 Campos
| Onde | Campo | Tipo | Padrão (ausente) | Novo? | O que é |
|---|---|---|---|---|---|
| `career.training_invite` | `room_s`, `next_at`, `open_since`, `warm` | iguais | iguais | não | sem mudança |
| `career.training_invite` | `open` | `""` \| `"spar"` \| `"demo"` | `""` | valor novo | `"flyers"` vira `"demo"` (§5.2) |
| `career.training_invite` | `last` | `""` \| `"spar"` \| `"demo"` | `""` | valor novo | idem |
| `career.training_invite` | `streak` | int ≥ 0 | 1 se `last != ""`, senão 0 | **sim** | quantas vezes seguidas `last` saiu |
| `career.training_invite` | `offered` | int ≥ 0 | 0 | **sim** | convites oferecidos nesta campanha (semente do sorteio) |
| `permanent` | `minigames_played` | `{id: int ≥ 0}` | `{}` | **sim** | partidas jogadas na vida (1ª vez mais lenta). Grava a chave **só com algo dentro** |
| `school.milestones` | `black_cat_rumor_heard` | marco | — | não | **mesmo nome** |
| raiz | `fame` | int | — | não | a FAMA já ganha na Panfletagem fica onde está |

### 5.2 Migração (no `validar` do convite e na carga do `permanent`)
1. `open == "flyers"` → `"demo"` (o balão que estava aberto continua aberto, agora como Demonstração; depois passa pela checagem de
   elegível de sempre). `last == "flyers"` → `"demo"`.
2. `streak` ausente/ruim → 1 se `last != ""`, senão 0; recorta em 0..`max_repeat`. `offered` ausente/ruim → 0; recorta em 0..1e6.
3. `minigames_played` ausente/ruim → `{}`; chaves fora da lista de minigames são descartadas; valores ruins → 0.
4. **Nível:** a Panfletagem não tinha nível salvo; o nível é o índice da escada, que continua o mesmo. **Nada a migrar.**
5. **FAMA:** já está em `fama`. **Pista:** o marco tem o mesmo nome; quem já ouviu não ouve de novo, quem não ouviu ouve na 1ª
   Demonstração. **Panfletagem "a meio":** o IR já tinha consumido o convite e salvo, e o minigame não vai para o save: ao abrir, o
   jogador está na sala, sem prêmio (= ignorado), como era antes.
6. `VERSAO_ATUAL` continua **13**.
Os 3 saves do QA (critério 4): **sem nível** (campanha 1, `garage_saved`, `open = "flyers"`), **com nível** (campanha 2, escada 3,
`last = "flyers"`, fama > 0) e **com a pista** (marco presente). Os três abrem com `open/last = "demo"`, mesma FAMA, mesmo nível de
minigame (= escada), e o terceiro não repete a fala.

## 6. Contrato para o Programador
### 6.1 `data/minigames.json` (gravado)
| Bloco | Chaves | Faixas para a validação |
|---|---|---|
| `invite` | `choice` = `"draw"`; `kinds.demo` = `{requires_art false, requires_milestone "garage_saved"}` | — |
| `invite.draw` | `last_mult` 0,5; `max_repeat` 2; `warm_excludes` true; `seed_a/b/c` 1000003/7919/17; `kinds.{spar,demo}.{weight, gives_warm}` | last_mult 0–1; max_repeat 1–9; weight 0–100; ausente = estes padrões |
| `demo` | `countdown_s` 2; `duration_s` 30; `goal` 11; `hit_s` 1,0; `miss_s` 1,2; `center_min/max` 0,55/0,85; `zone_lo/hi` 0,30/0,95; `centers_drawn` 64 | tempos 0–120; goal 1–99; 0 ≤ zone_lo < zone_hi ≤ 1; centers_drawn 1–999 |
| `demo.first_plank` | `center` 0,70; `width` **0,44** (era 0,30; QA B2); `fill_s` 1,95 | width 0,01–1; fill_s 0,1–10 |
| `demo.first_time` | `slow_mult` 1,25 | 1–5 |
| `demo.piles[]` | 9 linhas `{material: plank\|tile\|brick, count 1–3, width}` | ≥ 1 linha; width 0,01–1. A linha 0 é desenhada, mas a faixa dela vem do `first_plank` |
| `demo.levels[]` | 6 linhas `{fill_s, width_mult}` | fill_s 0,1–10; width_mult 0,1–2 |
| `demo.reward` | `fame_share` 0,25; `min_fame` 5; `floor` 0,25 | iguais aos do `flyers` |
| `black_cat_seed.rumor` | `where` "demo_intro"; `text_key` "black_cat_rumor_demo"; `milestone` igual | — |
Campo faltando desliga só a Demonstração (como hoje com a Panfletagem). **Ao tirar a Panfletagem: apagar `flyers` e `invite.kinds.flyers`.**

### 6.2 Lógica pura `scripts/minigame_demo.gd` (`class_name DemoLogica`, no lugar de `minigame_panfleto.gd`)
Referência exata: classe `Demo` de `tools/sim/polimento2c_sim.py`. Passo fixo `PASSO = 0.02` com acumulador (igual à Panfletagem).
- `_init(demo: Dictionary, nivel: int, rng: RandomNumberGenerator, primeira_vez: bool, centros: Array = [])`: sorteia
  `centers_drawn` centros com `rng.randf_range(center_min, center_max)` na criação (se `centros` vier vazio; os testes passam os seus).
- Estado: `fase` (`contagem|jogando|fim`), `estado` (`pronto|carregando|golpe`), `tempo`, `p`, `z0`, `z1`, `fill`, `acertos`, `erros`,
  `cedo`, `tarde`, `tentativa`, `saiu`, `segurando`.
- `apertar()`: `segurando = true`; se jogando e pronto → carregando com `p = 0`. `soltar()`: `segurando = false`; se carregando →
  julga (§2.1; empate na borda conta como acerto, folga 1e-9). `sair()`: fim com `saiu = true` (vale na contagem).
- Faixa da tentativa (calculada quando fica pronto): com `acertos == 0` → `first_plank`; senão `centro = centros[tentativa % n]`,
  `largura = piles[min(acertos, n-1)].width × levels[nivel].width_mult`, `fill = levels[nivel].fill_s`; `primeira_vez` → `fill × slow_mult`.
- Um passo: (contagem) desconta; ao zerar → jogando e, se `segurando`, já carrega. (jogando) `tempo += PASSO`; carregando:
  `p = min(1, p + PASSO / fill)` e, em 1, julga (TARDE); golpe: em `tempo ≥ golpe_ate` → pronto, faixa nova e, se `segurando`, carrega;
  `tempo ≥ duration_s` → fim. Golpe: `golpe_ate = tempo + hit_s` (acerto) ou `+ miss_s` (erro).
- Leitura: `estado()` → `{fase, contagem, tempo, restante, estado, p, z0, z1, acertos, erros, meta, nivel, pilha: {material, count},
  proxima_pilha, primeira_tabua: acertos == 0}`; `pegar_eventos()` → `"acerto" | "cedo" | "tarde" | "fim"`; `nota()`; `fama(prize)`;
  `resultado()`.

### 6.3 Estado (`scripts/estado/treino_fora.gd`)
- `"flyers"` → `"demo"` em todo lugar (`_elegivel`, `convite_ir`, `treino_concluir`, sinais `convite_mudou` / `treino_fora_mudou`).
- `_escolher()` vira o sorteio do §4.2 (função pura separada, testável: `sortear(eleg, ultimo, seguidos, warm, u) -> String`).
- `convite_ir("demo")`: `DemoLogica.new(minigames.demo, nivel_treino(), _rng_treino, minigames_played.demo == 0)`; `info.rumor_text`
  com `black_cat_rumor_demo` e `info.rumor_crowd = true` quando a pista é devida (a tela põe o vulto no público).
- `_premio_demo(j)`: igual ao `_premio_panfleto`, com `{"kind": "demo", "acertos", "erros", "nota", "saiu", "fama", "pilha_max"}`;
  soma `permanent.minigames_played.demo += 1` (no fim ou no SAIR; o IR sozinho não conta).
- `minigames_data.gd`: `flyers` → `demo` (`_bloco_demo`) e o bloco `draw`.

## 7. Casos exatos (para o Programador e o QA)
Montagem comum: `DemoLogica.new(demo, nivel, rng, primeira_vez, centros)` com `centros = [0.60, 0.80, 0.65, 0.75] × 16` (64).
"Passo k" = k-ésima chamada de `passo(0.02)`, contada de 0. A contagem acaba no passo 99 (o jogo está "jogando" a partir do passo 100).
| # | Entradas (antes do passo indicado) | Esperado |
|---|---|---|
| D1 | nível 0, nada | fim aos 30 s; acertos 0, erros 0, nota 0,25; FAMA Dudu (10) = **1**, Kid (200) = **13** |
| D2 | `apertar()` no passo 0 e nunca solta | 1º TARDE aos **1,96 s** de jogo (1ª tábua, fill 1,95), 2º aos 5,12 s; no fim **9 erros, todos TARDE**, 0 acertos |
| D3 | nível 0: `apertar` no 101, `soltar` no 169 | p = 68 × 0,02 / 1,95 = **0,6974** ∈ [0,48; 0,92] → **acerto** (1ª tábua); nota **0,3182**; FAMA Kid **16** |
| D4 | nível 0: `apertar` no 101, `soltar` no **147** | p = 46 × 0,02 / 1,95 = **0,4718** → **CEDO** (no 148, p = 0,4821, já é acerto; o antigo 150, p = 0,5026, agora é acerto) |
| D5 | nível 0: `apertar` no 101, `soltar` no 191 | p = 0,9231 → **TARDE** (no 190, p = 0,9128, é acerto) |
| D6 | D3 e depois `apertar` no 225, `soltar` no 283 | 2ª tentativa: faixa **0,67–0,93** (centro `centros[1]` 0,80, largura 0,26), fill 1,50; p = 58 × 0,02 / 1,5 = 0,7733 → **acerto**; a 3ª faixa é **0,535–0,765** (centro 0,65, largura 0,23) |
| D7 | D3 e `apertar` no 200 (durante o golpe), sem soltar | a pausa acaba aos 2,38 s e já carrega a 2ª pilha; 1º TARDE aos **3,88 s**; no fim 1 acerto e **10 TARDE** |
| D8 | D3 e `sair()` no 300 | `saiu` true, acertos 1, nota 0,3182 (leva o que fez) |
| D9 | `sair()` no 10 (na contagem) | `saiu` true, nota 0,25 (piso) |
| D10 | nível 5, sem entradas | a 1ª faixa é **0,48–0,92** e fill **1,95** (a 1ª tábua não depende do nível) |
| D11 | nível 0, `primeira_vez` true | fill da 1ª tábua **2,4375**; das outras `1,50 × 1,25` |
| D12 | nível 5, 2ª pilha (1 acerto) com centro 0,80 | largura 0,26 × 0,80 = 0,208 → faixa 0,696–0,904, fill 1,25 |
| D13 | 1ª tábua com centro forçado 0,90 (teste da borda; `first_plank.center` 0,90 só no teste) | z0 **0,68**, z1 recortado em `zone_hi` **0,95** |
Mudaram na revisão pós-QA (1ª tábua 0,30 → 0,44): **D3** (só o intervalo do texto), **D4** (passo 150 → 147), **D10** e **D13** (faixas).
D1, D2, D5–D9, D11, D12, FAMA e sorteio não mudam (centro e velocidade da 1ª tábua são os mesmos).

FAMA (`fama(prize)` com `acertos`): (10, 0) = 1; (10, 11) = 5; (60, 3) = 7; (120, 8) = 24; (200, 0) = 13; (200, 5) = 30; (200, 11) = 50; (200, 14) = 50.

Sorteio (`sortear(eleg, ultimo, seguidos, warm, u)`, com os pesos do data):
| # | eleg | último | seguidos | warm | u | Esperado |
|---|---|---|---|---|---|---|
| S1 | spar, demo | "" | 0 | não | 0,10 | spar |
| S2 | spar, demo | "" | 0 | não | 0,60 | demo |
| S3 | spar, demo | spar | 1 | não | 0,30 | spar (pesos 0,5 / 1: spar vai até 1/3) |
| S4 | spar, demo | spar | 1 | não | 0,34 | demo |
| S5 | spar, demo | spar | 2 | não | 0,00 | demo (nunca 3) |
| S6 | spar, demo | demo | 2 | não | 0,99 | spar |
| S7 | spar, demo | "" | 0 | sim | 0,00 | demo (AQUECIDO tira o Choque) |
| S8 | spar, demo | demo | 2 | sim | 0,50 | **spar** (o "nunca 3" vem antes do AQUECIDO; o Choque dá "AQUECIDO JÁ GUARDADO") |
| S9 | demo | "" | 0 | não | 0,50 | demo |
| S10 | spar | "" | 0 | não | 0,50 | spar |
Semente: campanha 1, `offered` 0 → **1000020**; campanha 2, 0 → 2000023; campanha 2, 3 → 2023780; campanha 7, 12 → 7095066.
Teste de jogo: mesma campanha e mesmo save, abrir e fechar o jogo antes do convite → o mesmo tipo sai.
Migração: os 3 saves do §5.2 e um `training_invite` com `open = "flyers"`, `last = "flyers"`, sem `streak`/`offered` →
`open = "demo"`, `last = "demo"`, `streak = 1`, `offered = 0`.

## 8. Teto de 10% (24 jogadores, todos os minigames juntos)
**Como medi:** `polimento2c_sim.py teto` roda **a mesma corrida inteira da 8b4** (`fase8b4_sim teto`, = 8b3/8b2: força, sem calendário,
robô só luta no verde, derrota sem custo, árvore/hall/CENTRO cheios, 7a2 + região GATO PRETO + Ronda 2a, até o campeão nacional),
**trocando só a escolha do convite** (alternar → sorteio). A Demonstração dura o mesmo que a Panfletagem e paga FAMA pela mesma conta
(que não mexe nos dias), então no simulador ela ocupa a vaga do `flyers` sem mudar mais nada. 24 jogadores, 6 combinações × 4/s e 3/s ×
CENTRO 1/0 (24 linhas), as 5 variantes da 2a (`base`, `so_7a2`, `so_regiao`, `tudo_max`, `tudo_piso`), mesmas sementes nas duas regras.

**Resultado:** pior trecho de cada variante, nas 24 linhas (saídas completas no scratchpad: `teto_sorteio.txt` e `teto_alterna_par.txt`).
| Variante | Alternar (hoje) | **Sorteio (P2c)** |
|---|---|---|
| `so_7a2` (só os minigames do Osmar, tudo no máximo) | 5,0% (Muay Thai Canela 3/s, CENTRO 0) | **5,6%** (Boxe Contragolpista 3/s, CENTRO 0) |
| `so_regiao` (sem minigame) | 7,7% | 7,7% (igual: não depende do convite) |
| `tudo_max` (minigames + região + Ronda, tudo no máximo) | 8,1% (Muay Thai Canela 4/s, CENTRO 1, Sabão) | **8,4%** (Jiu-jitsu Por cima 3/s, CENTRO 1, James) |
| `tudo_piso` (vai e não faz nada) | 8,1% | 8,1% |
| **Pior trecho de tudo** | **8,1%** (= o da 8b4, o que confirma o simulador) | **8,4% ≤ 10%: cumpre** |
O sorteio sobe o pior trecho em +0,3 ponto: sem a regra "o 1º é o Choque" e com o "nunca 3 iguais" vencendo o AQUECIDO, o Choque sai
um pouco mais em alguns trechos do meio da carreira. Folga de 1,6 ponto para a P2d–P2f (que somam AQUECIDO e treino da arte; o 1º
corte, se passar, é o treino por partida, como diz o escopo). Não há ajuste de dados nesta subfase.
**Revisão pós-QA:** a 1ª tábua mais larga não entra no teto (a Demonstração só dá FAMA, que não mexe nos dias): continua **8,4%**
(o QA confirmou 8,4% numa cópia). A seção `teto` volta a rodar no repositório (conferida com 1 jogador, Boxe 4/s, `so_7a2`).

## 9. `foto.gd`: quem ignora todos os convites
**Foto idêntica à main**, sem mudar o `foto.gd`:
- o sorteio usa um `RandomNumberGenerator` próprio com semente fixa (nenhum sorteio do jogo é chamado; ordem do `rng` intacta);
- tudo o que muda para quem ignora fica em `career.training_invite` (`open`, `last`, `streak`, `offered`), que o `foto.gd` já apaga;
- `permanent.minigames_played` só é gravado depois de jogar (ausente para quem ignora);
- a pista só sai dentro da Demonstração; o recorte da parede não muda.

**Muda de propósito para quem joga:**
| O quê | Antes | Agora |
|---|---|---|
| Qual minigame o Osmar chama | 1º sempre Choque, depois alterna; AQUECIDO → Panfletagem | sorteio (§4); o 1º da campanha pode ser a Demonstração |
| Minigame da FAMA | Panfletagem | Demonstração (mesma conta; nota do médio +3%) |
| FAMA por campanha de quem vai em tudo | Panfletagem em ~35% dos convites | Demonstração em ~50–56% |
| Onde a pista aparece | abertura da Panfletagem (noite) | abertura da Demonstração (dia), vulto no público |
| Save | — | `streak`, `offered`, `minigames_played` |
| Choque e AQUECIDO | — | **iguais** (só a frequência do Choque muda com o sorteio; medida no §8) |

## 10. Pedidos para a arte e para a UI (sem desenhar)
### 10.1 Diretor de Arte / Artista de Personagens
- **Praça de dia** (`demo_bg`, mesmo tamanho do `flyers_bg`): calçada larga, um banco, poste apagado, árvore, uma faixa de pano
  "RAÍZES FIGHT CLUB" amarrada em dois postes (texto vem da escola). Paleta diurna do jogo, sem copiar praça famosa.
- **Pilha** sobre dois blocos de concreto: tábua, telha (cerâmica curva) e tijolo, cada um em 1, 2 e 3 unidades (9 pilhas), e o
  **quebrado** de cada um (duas metades + lascas/pó, sem nada cortante exagerado). A pilha nova "sobe" (2–3 quadros).
- **Lutador** (as 5 luvas dão o mesmo corpo, como na Panfletagem): parado; **carregando** (2–3 quadros de tensão, braço sobe);
  **golpe** que quebra; **erro cedo** (a mão bate e fica parada, cara de "ué"); **erro tarde** (a mão passa raspando/a tábua escorrega,
  ele quase perde o equilíbrio). **Sem dor**: nada de sacudir a mão, sem "ai".
- **Público** de 6–8 pessoas em semicírculo (reaproveitar os 5 tipos de pedestre da Panfletagem com poses novas): olhando, aplaudindo
  (acerto), "uuuh" (erro), celular filmando (tijolo).
- **Vulto de capuz** no fundo do público, no meio (não na ponta), parado, rosto na sombra; só aparece na partida da pista. Mesmo capuz
  do recorte do jornal. Discreto: o jogador tem de achar.
- **Ícone 16×16** `icon_demo_16` (Roteirista sugere tábua partida em duas com um traço de impacto). Na P2d os ícones dos três
  minigames de arte seguem o mesmo molde.

### 10.2 Designer UI/UX
- **Tela própria** `ui/tela_demo.gd` no lugar da `tela_panfleto.gd`, no mesmo esqueleto da tela de minigame (contagem, tempo, SAIR,
  prêmio em `janela_premio_treino.gd` com `_montar_demo`).
- **1 frase de instrução** na contagem: `demo_tip`. Nada mais escrito durante o jogo além do contador `demo_count` e do tempo.
- **Barra de força vertical** ao lado da pilha, **alta e larga** (é o centro da tela): ponteiro bem visível, **faixa verde** com
  borda clara, o resto da barra neutro (não vermelho, para "cedo" não parecer perigo). A faixa muda de lugar com uma transição curta
  (0,2 s) quando fica pronta. Ao segurar, rótulo pequeno `demo_hold`.
- **Retorno do golpe:** acerto = número/rótulo grande do material (`demo_hit_*`) + tremidinha + fala do público; erro = rótulo
  `demo_miss_*` em tom de piada + `demo_boo`. Subida de material: faixa curta `demo_next_tile` / `demo_next_brick`.
- **1ª tábua:** a faixa larga e lenta é a "aula"; sem tutorial extra.
- **Balão do Osmar:** o texto de `invite_demo` já diz o nome; acrescentar o **ícone do minigame** (`icon_spar_16` / `icon_demo_16`)
  no balão, à esquerda do IR, para o jogador saber o que vem antes de ler (risco "alternância confusa" do escopo). O texto continua
  escolhido por `open_since % n` (determinístico).
- `ui_align` em todos os estados novos no `tools/ui/audit/` (contagem, carregando, faixa perto do topo, acerto, erro, tijolo, vulto,
  prêmio, 1ª vez), sem `ignore` novo; tirar os estados `f7a2_panfleto_*`.

## 11. Textos
Todos do `polimento2c-textos.md` (Roteirista): `demo_name`, `invite_demo` (3), `demo_tip`, `demo_hold`, `demo_hit_plank/tile/brick`,
`demo_cheer_plank/tile/brick`, `demo_next_tile/brick`, `demo_miss_early`, `demo_miss_late`, `demo_miss_brick`, `demo_boo`,
`demo_reward_title` (+ `_zero` com 0 acertos, `_brick` com ≥ 7 acertos), `demo_count`, `demo_result_line`, `demo_reward_fame`,
`demo_reward_note`, `black_cat_crowd_tag`, `black_cat_rumor_demo`. Chaves `flyers_*`, `invite_flyers` e `black_cat_rumor` saem (§8 do
doc de textos). Listas com variação escolhem por índice determinístico (acertos/erros % n), nunca pelo `_rng_fala`.
Nenhum [TXT:...] pendente.

## 12. Decisões em aberto (o dono mandou seguir: fiz a recomendação, **a confirmar com o dono**)
| # | Decisão | O que fiz (recomendação) | Alternativa |
|---|---|---|---|
| D1 | Formato | **30 s corridos** (como a Panfletagem, o que deixa o teto igual) | N tentativas (ex.: 10): partida mais curta para quem é bom, mais longa para quem erra |
| D2 | FAMA por campanha sobe (~1,5×) porque a Demonstração sai mais que a Panfletagem | **manter peso 1,0** (sorteio justo, é pouco Legado e não mexe em dias) | `kinds.demo.weight` 0,6: mesma FAMA por campanha de hoje |
| D3 | O vulto no público | **só na partida da pista** (uma vez na vida): é uma pista, não enfeite | aparecer de vez em quando depois, sem fala |
| D4 | 1º convite da campanha | **sorteado** (regra única, como o dono pediu) | manter "1º é o Choque" |
| D5 | Erro sem multa de ponto | **sem multa** (o tempo perdido já pesa; medido: o afobado faz 0) | meio ponto por erro como a Panfletagem |

## 13. Resumo
- **Verbo:** segurar sobe o ponteiro (1,25–1,50 s de 0 a 1, conforme o nível); soltar na faixa verde quebra a pilha; cedo = "nem se
  mexeu", tarde = "bateu no ar", só custa 1,2 s. Pilha: 3 tábuas → 3 telhas → 3 tijolos, faixa de 0,26 a 0,12 da barra. 30 s; SAIR leva o feito.
- **1ª tábua** sempre larga (**0,44**, faixa 0,48–0,92) e lenta (1,95 s; 2,44 s na 1ª vida): **99,9%** do novato e **100%** de quem
  mira no centro e só reage (0,25 s, ±0,08; modelo do QA), na 1ª vez e nas outras partidas.
- **Prêmio:** FAMA com a conta da Panfletagem, meta 11; FAMA por minuto do jogador médio **+3%** (bom 0%, máximo +2%).
- **Pista:** mesmo marco; vulto de capuz no público na 1ª Demonstração com o recorte visível; 91% no mesmo convite de hoje ou antes.
- **Sorteio:** pesos iguais, último ×0,5, nunca 3 iguais (vence o AQUECIDO, que não acumula), AQUECIDO tira quem dá AQUECIDO;
  semente própria e reproduzível.
- **Save v13:** `flyers` → `demo`; novos opcionais `streak`, `offered`, `minigames_played`. **Foto de quem ignora: idêntica.**
- **Teto:** **8,4%** com 24 jogadores, tudo junto (hoje 8,1%); só os minigames 5,6%. Cumpre.

## Decisões do dono (2026-12-05)
- D1 30 s corridos, D3 vulto só na partida da pista, D5 erro sem perder ponto: **aprovados**.
- D2 Demonstração em ~metade dos convites (~1,5× FAMA por campanha): **manter**.
- D4 1º convite da campanha também sorteado: **aprovado**.
