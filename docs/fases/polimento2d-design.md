# Polimento 2d: Aparador (Muay Thai) e as vagas do sorteio (design)

Designer de Jogo, 2026-12-05. Base: `polimento2-escopo.md` (regras gerais, P2d, decisões do dono de 2026-12-04, riscos),
`docs/propostas/minigames-novos-ideias.md` (§2 Aparador), `polimento2c-design.md` (sorteio §4, save §5, modelo do QA §2.6),
`fase7a2-design.md` (Choque, AQUECIDO), `fase7b1-design.md` (golpes do Muay Thai), `polimento1-p1b-design.md` (CANELA → CHUTE RODADO).
Dados já gravados em **`data/minigames.json`**: bloco `pads`, `invite.kinds.pads`, `invite.draw.slots`, `invite.draw.kinds.*.slot` e
`invite.draw.kinds.pads`. **O jogo de hoje não muda com esses dados**: `_bloco_do("pads")` devolve `{}` até o Programador ligar o bloco,
então o Aparador ainda não é elegível.
Simulador: **`tools/sim/polimento2d_sim.py`** (`pads`, `qa`, `sorteio`, `ritmo`, `casos`, `teto`). Nenhuma lógica de jogo escrita.

## 0. Em uma frase
O seu Osmar segura os **aparadores** e levanta **um de cada vez**. **Clique no aparador levantado antes que ele baixe.** O lugar diz o golpe:
alto = soco, meio = cotovelo, peito = joelhada, baixo = canela. Acertos seguidos aceleram e valem mais; 3 canelas sem errar viram o
**CHUTE RODADO**; o aparador de **ouro** vale 3. 30 s. Prêmio: treino nos atributos do Muay Thai e **AQUECIDO** se bater a meta, como o Choque.

**O verbo é mirar:** levar o mouse até o alvo e clicar nele. É diferente da Demonstração (segurar e soltar no ponto, sem mirar) e do
Choque do Muay Thai (clicar no ritmo, em qualquer lugar).

## 1. Regras fixas e como o design as cumpre
| Regra | Como fica |
|---|---|
| Opcional, tela própria, convite do Osmar | Mesmo balão e mesmo relógio do convite. Só muda **qual** minigame sai (§4) |
| Ritmo igual ao de hoje (14,9/h) | O relógio não muda nem uma chave. O sorteio escolhe o tipo, não cria convite (§4.4) |
| Nenhum convite novo para quem não é do Muay Thai | `invite.kinds.pads.art = "muay_thai"`; para os outros o sorteio é **idêntico** ao da main (provado em 200.000 sorteios, §4.3) |
| 1 frase; 1ª vez mais lenta | `pads_tip` (§10). 1º aparador de toda partida = o do peito, parado 1,6 s; 1ª partida da vida toda 25% mais lenta (§2.4) |
| Erro cômico, sem dor | Fora = "de raspão": o Osmar baixa o aparador e balança a cabeça. Nenhum ponto perdido (§2.3) |
| SAIR leva o que já fez | Treino pelos pontos até ali; META já batida = AQUECIDO (§3) |
| AQUECIDO não acumula | É o **mesmo** AQUECIDO do Choque (`convite.warm`, um `bool`). Bater a meta com ele guardado dá "já guardado" (§3) |
| Teto ≤ 10% com 24 jogadores | §8 |
| Quem ignora = foto idêntica | §9 |
| Parceiro só com rosto e dificuldade por local | Quem segura é o **Osmar** (já existe). Dificuldade = nível da escada (como os outros minigames). Nenhum parceiro novo (§11, D3) |

## 2. O Aparador
### 2.1 A tela e a regra
- O lutador de lado (esquerda) e o Osmar de frente para ele (direita), **em plano fechado** (os dois maiores que na sala, ver §10.1),
  para os 4 alvos ficarem longe uns dos outros.
- Um aparador por vez sobe numa das 4 posições e fica **levantado** por `vida` segundos. Um anel em volta dele encolhe com o tempo (`alvo_frac`).
- O jogador **clica** (botão esquerdo, no aperto). A tela vê onde foi o clique e chama `bater(id)`:

| Situação no clique | Resultado | Pontos | Na tela |
|---|---|---|---|
| Aparador levantado e o clique **dentro** dele (`radius_px` em volta do centro) | **ACERTO**: golpe limpo do lugar | `hit_points` 1 (ouro: `gold_points` 3) + bônus da sequência (+ rodado) | número grande "+N" no aparador, impacto, tremidinha |
| Aparador levantado e o clique **fora** dele | **FORA**: golpe comum, de raspão | 0 | o golpe sai, o Osmar baixa o aparador antes e balança a cabeça; rótulo pequeno `pads_miss` |
| Nenhum aparador levantado (na espera, na contagem, no fim) | **nada** (ignorado) | 0 | nada. Clique duplo depois de um acerto **não** é punido |
| O aparador baixa sem ninguém acertar | **PASSOU** | 0 | o Osmar baixa o aparador; sem texto |

- **Fora** e **passou** zeram a sequência e as canelas. Fora também derruba esse aparador: o próximo sobe só depois de `miss_gap_s` **0,70 s**
  (é o que impede o "clica em tudo": medido, quem clica a esmo faz ~10 acertos e fica abaixo do distraído, §2.5).
- Depois de um acerto, o próximo sobe após `gap_s` da faixa da sequência; depois de "passou", após `tiers[0].gap_s` (0,40 s).
- **Dura 30 s** (`duration_s`) depois de 2 s de contagem. Aparador levantado quando o tempo acaba não conta.

### 2.2 Os alvos (`pads.targets`, ordem fixa)
| id | Onde (sugestão, tela 640×360; o manifest decide) | Golpe (`strike`) | Peso do sorteio | Raio do clique |
|---|---|---|---|---|
| `high` | alto, na altura da cabeça (360, 124) | soco (`jab`, já existe) | 0,30 | 20 px |
| `mid` | meio, ao lado do ombro (430, 164) | cotovelo (`elbow`, **pose nova só do minigame**, D1) | 0,20 | 20 px |
| `chest` | peito, o aparador grande (368, 204) | joelhada (`knee`, já existe) | 0,15 | **26 px** |
| `low` | baixo, na coxa (400, 276) | canela (`low_kick`, já existe) | 0,35 | 20 px |
Regras de posição para a UI/arte: centros a **≥ 64 px** um do outro; nenhum círculo de clique a menos de 16 px de outro, do HUD ou da borda.
O raio é do **clique** (pode ser um pouco maior que o desenho). A canela tem o maior peso porque alimenta o CHUTE RODADO.

**Sorteio da sequência** (na criação, com o `rng` recebido; os testes passam a sua): `seq_drawn` 96 alvos. O índice 0 é sempre
`{target: chest, gold: false}` (sem sorteio). Para cada índice `i ≥ 1`, **dois** `randf()` nesta ordem: `u1` = posição (pesos dos
alvos **sem o anterior**, acumulados na ordem da lista: o 1º cuja soma passa `u1 × total`), `u2` = ouro (`i ≥ gold_after 3` e `u2 < gold_chance 0,06`).
O aparador *k* da partida usa `seq[k % 96]` (ninguém passa de ~45).

### 2.3 Sequência, bônus, CHUTE RODADO e ouro
- **Sequência** (`combo`) = acertos seguidos. Vale a linha de `tiers` com o maior `combo` ≤ sequência:

| Sequência | Vida do próximo aparador | Espera até o próximo | Bônus por acerto |
|---|---|---|---|
| 0–4 | ×1,00 | 0,40 s | +0 |
| 5–9 | ×0,88 | 0,32 s | **+1** |
| 10 ou mais | ×0,76 | 0,26 s | **+2** |
  O bônus usa a sequência **já com o acerto somado** (o 5º acerto seguido já vale +1). A vida usa a sequência no instante em que o aparador sobe.
  Errar volta para a 1ª linha: o jogo **desacelera sozinho** quando o jogador se perde.
- **CHUTE RODADO:** cada acerto na canela marca 1 (○○○, como o selo CANELA da sala). Na `spin_marks`-ª (3ª) canela **sem errar no meio**
  (outros alvos no meio não apagam as marcas; fora/passou apagam), esse acerto é o CHUTE RODADO: **+`spin_bonus` 2** pontos, letreiro grande,
  e as marcas zeram.
- **Ouro:** ~6% dos aparadores a partir do 4º. Vale `gold_points` **3** em vez de 1 (+ bônus, + rodado se for canela). O Osmar solta "ISSO!".
- Um acerto vale de 1 (comum, sequência 0–4) a **7** (canela de ouro que vira rodado com sequência ≥ 10).

### 2.4 Velocidade, níveis e "1ª vez mais lenta"
| Nível (índice da escada, 0 Dudu … 5 Kid; liga = 5) | `life_s` |
|---|---|
| 0 | 1,05 s |
| 1 | 1,00 s |
| 2 | 0,96 s |
| 3 | 0,92 s |
| 4 | 0,88 s |
| 5 | 0,84 s |
- `vida = life_s(nível) × life_mult(sequência)`; no 10+ do nível 5: 0,64 s.
- **1º aparador de toda partida** (a "aula"): sempre o do **peito** (o maior, no meio), parado `first_pad.life_s` **1,60 s**, em qualquer nível, nunca de ouro.
- **1ª partida da vida** (`permanent.minigames_played.pads == 0`): toda `vida` e toda espera × `first_time.slow_mult` **1,25**
  (o 1º aparador fica 2,0 s). A espera inicial (`start_gap_s` 0,50 s depois da contagem) não muda.
- **Entende em ≤ 5 s:** a frase fica na tela nos 2 s de contagem; aos 2,5 s sobe o aparador grande do peito, que fica até os 4,1 s
  (4,5 s na 1ª vida). O robô do QA acerta esse 1º aparador em **99,8%** das partidas (§2.6).

### 2.5 Medido (`polimento2d_sim.py pads`, 400 partidas por célula)
Robôs: reação + mão (s, com desvio), erro de mira normal em px por eixo, chance de "lapso" (demora mais). **parado**; **afobado** (clica num
aparador qualquer a cada 0,15 s, sem olhar); **um_lugar** (metralhadora parada no peito); **distraído** (0,42 + 0,36 s, σ 11 px, 15% de lapso);
**novato** (0,45 + 0,40 s, σ 12 px); **médio** (0,30 + 0,30 s, σ 8 px, 5% de lapso); **bom** (0,25 + 0,24 s, σ 6 px); **perfeito** (0,20 + 0,18 s, σ 3 px).

Acertos / foras / pontos / META (pontos ≥ 55) / nota (% do prêmio máximo):
| Perfil | nível 0 | nível 2 | nível 3 | nível 5 |
|---|---|---|---|---|
| parado | 0 / 0 / 0 / 0% / 25% | igual | igual | igual |
| afobado | 9,8 / 31 / 11 / 0% / 40% | igual | igual | igual |
| um_lugar | 8,2 / 35 / 9 / 0% / 37% | igual | igual | igual |
| distraído | 16,5 / 3,2 / 22 / 0% / 54% | 15,8 / 3,0 / 20 / 0% / 52% | 15,0 / 2,9 / 18 / 0% / 50% | 11,4 / 2,2 / 13 / 0% / 43% |
| novato | 14,6 / 4,2 / 18 / 0% / 50% | 12,5 / 3,5 / 15 / 0% / 45% | 10,8 / 3,0 / 12 / 0% / 42% | 7,5 / 2,0 / 8 / 0% / 36% |
| **médio** | 28,3 / 1,0 / 63 / **68%** / **96%** | 27,5 / 1,0 / 58 / **56%** / **94%** | 26,9 / 1,0 / 53 / **42%** / **92%** | 26,1 / 0,9 / 46 / **15%** / **87%** |
| bom | 36,6 / 0 / 104 / 100% / 100% | 36,2 / 0,1 / 101 / 100% / 100% | 36,1 / 0 / 100 / 100% / 100% | 35,6 / 0,1 / 95 / 100% / 100% |
| perfeito | 45 / 0 / 136 / 100% / 100% | igual | igual | igual |
(~24 a 45 aparadores sobem em 30 s; o médio vê ~31 e faz sequência máxima de ~18 no nível 0 e ~11 no 5. O médio faz ~2 CHUTES RODADOS e vê ~1,5 ouro por partida.)

Leitura:
- **Mirar paga, clicar a esmo não:** o afobado (≈ 200 cliques) fica em 40%, abaixo do distraído (54%), e nunca bate a meta.
- **A meta é o "VENCEU" do Choque:** o médio bate a meta em 68% → 15% dos níveis 0 → 5 (Choque do Muay Thai, 7b1 §7.2: 56% → 16%).
  O Aparador paga **mais treino** que o Choque do Muay Thai ao jogador médio (nota 96–87% contra 85–61%). É de propósito: é o minigame
  "clicker" e o Choque no compasso é o mais duro dos três. Não mexe no teto (o teto usa a nota máxima nos dois, §8). Alavanca: `goal` 55 → 65
  deixa o médio em 46% → 1% de meta e 92% → 78% de nota (D4).

### 2.6 Critério 1 no modelo do QA (`polimento2d_sim.py qa`, 5.000 jogadores por linha; 1ª partida da vida)
**Modelo do QA para cliques** (é o que o `tests/qa_p2d_primeira.gd` deve fazer):
- o robô vê o aparador subir; **clica 0,25 s (reação) + 0,30 s (levar o mouse) depois**, fixos;
- o ponto do clique = centro do aparador + **erro normal de σ = 8 px em x e em y** (tela 640×360; recortado em ±3σ; 8 px = 16 px da janela 1280×720);
- se o clique cai fora do círculo do aparador levantado, é FORA (o aparador cai); o robô espera o próximo. Nunca clica sem aparador.
| Perfil | Nível | Acertos (média) | ≥ 10 acertos | 1º aparador acertado | Foras | Pontos | META |
|---|---|---|---|---|---|---|---|
| **QA** | 0 / 2 / 5 | **29,3** | **100%** | **99,8%** | 1,1 | 74 | 87% |
| novato | 0 | 15,3 | 99,5% | 90,6% | 4,2 | 22 | 0% |
| novato | 5 | 13,7 | 97,0% | 90,6% | 3,7 | 17 | 0% |
| médio | 0 / 5 | 26,6 / 25,8 | 100% | 99,8% | 1,0 | 63 / 57 | 73% / 53% |
| distraído | 0 / 5 | 16,3 / 15,2 | 99,8% / 99,1% | 94,0% | 3,1 | 24 / 20 | 0% |
Partidas seguintes (sem o 1,25), QA no nível 5: 32,2 acertos, 100% com ≥ 10. **Critério 1: cumpre com folga** (o mínimo é 10; o robô faz ~29).
O QA não precisa da tabela inteira: basta "≥ 10 acertos em ≥ 95% de 1.000 partidas, nível 0 e 5, primeira_vez true".

## 3. Prêmio (igual ao Choque)
```
ref    = producao_total() + reward_ref.ref_clicks_per_s (3) × por_clique()
nota   = floor 0,25 + 0,75 × min(1, pontos / goal 55)
treino = max_seconds 20 × ref × nota        → gs._ganhar(treino, aparelho da arte)   # Muay Thai = kick_bag, mesma divisão do Choque
META   = pontos ≥ goal (55)
```
- **AQUECIDO:** META batida (no fim **ou** antes do SAIR) → as mesmas três saídas do `_premio_spar`: escada completa = `sem_luta`;
  `convite.warm` já true = `aquecido_ja` ("já guardado", **sem bônus a mais**); senão `warm = true`, `aquecido_mudou(true)`, `atualizar_risco_hud()`.
  O bônus é o do Choque (`spar.warm.attr_bonus` 0,03): **um AQUECIDO só, 1 por luta**, gasto quando a luta começa.
- Pontos de referência: nota com 0 pts = 0,25; 20 = 0,5227; 40 = 0,7955; 55+ = 1.
- `permanent.minigames_played.pads += 1` no fim ou no SAIR (o IR sozinho não conta), como a Demonstração.

## 4. O sorteio com VAGAS
### 4.1 Quem pode ser chamado
| id | Minigame | Elegível quando | Vaga (`slot`) |
|---|---|---|---|
| `spar` | Choque | com arte | `train` |
| `pads` | Aparador | **arte = Muay Thai** (`invite.kinds.pads.art`) | `train` |
| `demo` | Demonstração | marco `garage_saved` | `demo` (o próprio id) |
Ordem da lista: `spar`, `pads`, `demo` (a do `invite.draw.kinds`). P2e/P2f entram como `pads`: `art` próprio e `slot: "train"`.

### 4.2 A regra (P2c + vagas)
Mudam só os passos que falam do "último" e o sorteio; a semente, o relógio e o "AQUECIDO tira quem dá AQUECIDO" ficam iguais.
1. `eleg` = os elegíveis na ordem do data. **Vaga** de um id = `kinds[id].slot`, ou o próprio id.
2. **Nunca 3 da mesma vaga seguidos:** se a vaga do último já saiu `max_repeat` (2) vezes seguidas, **todos** os ids dessa vaga saem (se sobrar alguém).
3. **AQUECIDO guardado:** saem os que dão AQUECIDO (`spar` e `pads`), se sobrar alguém.
4. Sobrou 1: é esse.
5. **Sorteia a vaga:** peso = `slots[vaga].weight` (sem entrada em `slots`: o `weight` do id); a **vaga do último** × `last_mult` (0,5).
   `x = u × total`; a vaga é a 1ª cuja soma acumulada passa `x`.
6. **Dentro da vaga, com o mesmo `u`:** `dentro = (x − soma antes da vaga) / peso da vaga` (0..1). Peso de cada id da vaga = o seu `weight`
   (1,0 cada), **o próprio último × `last_mult`**. Escolhe o 1º cuja soma passa `dentro × total da vaga`.
7. Grava `last` = escolhido; `streak` = `streak + 1` se a **vaga** for a mesma do anterior, senão 1; `offered += 1`.

Por que assim:
- **Quem não é do Muay Thai:** todas as vagas têm um id só, `slots.train.weight` = 1 = o peso do Choque de hoje → **o mesmo resultado da main
  para todo `u`** (200.000 sorteios aleatórios, 200.000 iguais). Os casos S1–S10 da P2c continuam valendo.
- **Quem é do Muay Thai:** a **vaga** que sai é sempre a mesma que sairia na main (mesma semente; 240.000 convites, 240.000 iguais); o Aparador
  só pega **metade das vagas do Choque**. Logo: mesma FAMA por campanha, mesmo treino por hora de convite, mesmo número de AQUECIDOs. Variedade
  sem mexer na economia.
- O passo 6 favorece trocar: depois de um Choque, a próxima vaga de treino é Aparador em 2 de 3 vezes.

### 4.3 Medido (`polimento2d_sim.py sorteio`, 30.000 convites por linha, 12 por campanha)
| Cenário | Parte de cada um | Treino (Choque + Aparador) | Repete o anterior | 3 iguais | 1ª Demonstração no convite 1 / 2 / 3 / 4+ |
|---|---|---|---|---|---|
| main (P2c), vai em tudo e vence | Choque 44% / Demo 56% | 44% | 23% | 0 | 50% / 41% / 9% / 0% |
| main, sem AQUECIDO | 50% / 50% | 50% | 23% | 0 | 50% / 34% / 16% / 0% |
| P2d, não Muay Thai, vence | Choque 44% / Demo 56% | 44% | 23% | 0 | **igual à main** |
| **P2d, Muay Thai, vence** | Choque 22% / **Aparador 22%** / Demo 56% | 44% | 19% | 0 | 50% / 41% / 9% / 0% |
| P2d, Muay Thai, sem AQUECIDO | 25% / 25% / 50% | 50% | 16% | 0 | 50% / 34% / 16% / 0% |
| P2d, Muay Thai, guarda o AQUECIDO e não luta | 17% / 17% / 67% | 33% | 31% | 0 | 50% / 50% / 0% / 0% |
A pista do vulto (1ª Demonstração) sai no mesmo convite que na main para quem é do Muay Thai (a vaga é a mesma).

### 4.4 Convites por hora de sala (critério 2)
O relógio (`first_after_s` 300, `interval_s` 240, `visible_s` 60, `min_after_return_s` 60) **não mudou**, e o sorteio só roda quando o convite
já vai abrir: o número é o da main **por construção**. Contado no relógio (`polimento2d_sim.py ritmo`): 14 em 1 h, 59 em 4 h, **149 em 10 h = 14,9/h**,
igual para os três tipos. O teste: mesma sessão de sala com e sem Muay Thai → mesmos instantes de convite.

### 4.5 A regra S8 ("nunca 3 iguais" vence "quem dá AQUECIDO sai") com dois minigames de AQUECIDO
**Continua fazendo sentido e fica.** Com AQUECIDO guardado, o Muay Thai vê Demo, Demo e então uma vaga de treino (Choque **ou** Aparador), que só
rende treino e "AQUECIDO JÁ GUARDADO". Como a regra agora trabalha por **vaga**, os dois minigames de AQUECIDO contam como uma coisa só: o caso
acontece **exatamente como na main** (1 vaga de treino a cada 3 convites, para quem guarda o AQUECIDO e não luta), nunca mais vezes.
O AQUECIDO não acumula em nenhum dos dois (é o mesmo `bool`). Sem a regra, quem guarda o AQUECIDO veria só Demonstração.
Casos P10/P11 (§7.3) cobrem o S8 com as duas opções.

## 5. Save (continua v13; só campos opcionais)
| Onde | Campo | Muda o quê |
|---|---|---|
| `career.training_invite.open` / `.last` | `""` \| `"spar"` \| `"pads"` \| `"demo"` | aceita `"pads"`. `open = "pads"` sem Muay Thai → `""` (checagem de elegível de sempre) |
| `career.training_invite.streak` | int ≥ 0 | passa a contar a **vaga** do `last`. Saves da P2c já estão certos (lá vaga = id). Sem migração |
| `permanent.minigames_played` | `{id: int}` | aceita a chave `pads` (1ª vez mais lenta) |
| `career.training_invite.warm` | bool | sem mudança (o Aparador usa o mesmo) |
Nenhum campo novo; a partida em andamento não vai para o save (fechar no meio = convite gasto, sem prêmio, como hoje). `VERSAO_ATUAL` = 13.
Teste de save: um save da main (P2c) de Muay Thai com `last = "spar"`, `streak = 2` abre e o próximo convite **não** é da vaga de treino.

## 6. Contrato para o Programador
### 6.1 `data/minigames.json` (gravado)
| Bloco | Chaves | Faixas para a validação (fora = padrão) |
|---|---|---|
| `invite.kinds.pads` | `requires_art` true, **`art` "muay_thai"** (novo, opcional em todos: `""` = qualquer arte), `requires_milestone` "" | `art` = id de `arts.json` ou "" |
| `invite.draw.slots` | `{train: {weight 1,0}}` (novo, opcional; ausente = `{}`, cada id é a sua vaga) | weight 0–100 |
| `invite.draw.kinds.*.slot` | `spar` e `pads` = "train"; `demo` sem slot | string; ausente = o id |
| `invite.draw.kinds.pads` | `weight` 1,0 (peso dentro da vaga), `gives_warm` true | weight 0–100 |
| `pads` | `countdown_s` 2; `duration_s` 30; `goal` 55; `start_gap_s` 0,50; `miss_gap_s` 0,70; `hit_points` 1; `gold_points` 3; `gold_chance` 0,06; `gold_after` 3; `spin_marks` 3; `spin_bonus` 2; `seq_drawn` 96 | tempos 0–120; goal 1–999; pontos 0–99; gold_chance 0–1; spin_marks 1–9; seq_drawn 1–999 |
| `pads.first_pad` | `target` "chest"; `life_s` 1,60 | target = um id de `targets`; life_s 0,1–10 |
| `pads.first_time` | `slow_mult` 1,25 | 1–5 |
| `pads.targets[]` | 4 linhas `{id, strike, weight, radius_px}` na ordem high, mid, chest, low | ≥ 2 linhas; ids únicos; weight 0–100; radius_px 4–80 |
| `pads.tiers[]` | 3 linhas `{combo, life_mult, gap_s, bonus}` | 1ª linha combo 0; combo crescente; life_mult 0,1–3; gap_s 0–5; bonus 0–99 |
| `pads.levels[]` | 6 linhas `{life_s}` | life_s 0,1–10 |
| `pads.reward` | `max_seconds` 20; `floor` 0,25 | iguais aos do Choque |
Campo faltando no `pads` desliga só o Aparador (o convite volta a ser Choque/Demonstração, idêntico à main).

### 6.2 Lógica pura `scripts/minigame_aparador.gd` (`class_name AparadorLogica`)
Referência exata: classe `Aparador` de `tools/sim/polimento2d_sim.py`. Passo fixo `PASSO = 0.02` com acumulador (como a `DemoLogica`); folga `1e-9`.
- `_init(pads: Dictionary, nivel: int, rng: RandomNumberGenerator, primeira_vez: bool, seq: Array = [])`. `seq` = `[{target, gold}]`;
  vazia → sorteia como no §2.2 (`sequencia_de`).
- Estado: `fase` (`contagem|jogando|fim`), `momento` (`espera|alvo`), `tempo`, `contagem`, `alvo` ({target, gold} ou vazio), `alvo_ate`,
  `vida` (do aparador atual), `prox_em`, `indice` (quantos já subiram), `combo`, `melhor`, `marcas`, `pontos`, `acertos`, `foras`, `perdidos`,
  `ouros`, `rodados`, `por_alvo {id: n}`, `saiu`.
- **Um passo:** (contagem) `contagem −= PASSO`; ao chegar a ≤ 0 → `jogando`, `momento = espera`, `prox_em = tempo + start_gap_s` (sem o slow).
  (jogando) `tempo += PASSO`; se `tempo ≥ duration_s` → `fim` (evento "fim"; aparador levantado some sem contar); senão, se `alvo` e
  `tempo ≥ alvo_ate` → **passou** (`perdidos += 1`, combo e marcas 0, espera `tiers[0].gap_s × slow`); depois, se `espera` e `tempo ≥ prox_em` → **sobe**.
- **Sobe:** `alvo = seq[indice % n]`; `vida = first_pad.life_s` se `indice == 0`, senão `levels[nivel].life_s × tier(combo).life_mult`;
  `alvo_ate = tempo + vida × slow`; `indice += 1`; evento "sobe".
- **`bater(id: String) -> String`:** fora de `jogando` ou sem alvo → `""` (ignorado). `id != alvo.target` (inclui `""`) → "fora": `foras += 1`,
  combo e marcas 0, espera `miss_gap_s × slow`. Senão acerto: `combo += 1`; `melhor = max`; `pts = (gold_points se ouro, senão hit_points) +
  tier(combo).bonus`; se `low`: `marcas += 1` e, se `marcas ≥ spin_marks`, `pts += spin_bonus`, `marcas = 0`, `rodados += 1` (evento "rodado");
  ouro: `ouros += 1` (evento "ouro" se não for rodado; senão "acerto"); `acertos += 1`, `pontos += pts`, espera `tier(combo).gap_s × slow`.
  Devolve o evento. Guarda `ultimo_golpe = {target, strike, pts, gold, rodado}` para a tela.
- `sair()`: `fim` com `saiu = true` (vale na contagem). `venceu()` = `pontos ≥ goal`. `nota()` = §3.
- Leitura: `estado()` → `{fase, contagem, tempo, restante, momento, alvo (id ou ""), ouro, alvo_frac = (alvo_ate − tempo) / (vida × slow),
  combo, tier (0..2), marcas, marcas_max, pontos, meta, acertos, foras, perdidos, ouros, rodados, nivel, aula: indice == 1 e momento == alvo,
  ultimo_golpe}`; `pegar_eventos()` → "sobe" | "acerto" | "ouro" | "rodado" | "fora" | "passou" | "fim"; `resultado()`.
- O teste de clique (onde caiu) é da **tela**: centro do aparador levantado vem do manifest (`minigame_layout.pads.targets.<id>`), raio do
  `pads.targets[].radius_px`; dentro → `bater(id)`, fora → `bater("")`.

### 6.3 Estado (`scripts/estado/treino_fora.gd`)
- `_elegivel`: além de `requires_art`, se `kinds[k].art != ""` exige `gs.arte_id == art`.
- `_bloco_do("pads")` → `gs.minigames.pads`.
- `sortear(eleg, ultimo, seguidos, warm, u)` com as vagas (§4.2; função pura `slot_de(id)`). `_escolher` sem mudança de chamada.
  Onde grava `last`/`streak`: `streak = streak + 1` se `slot_de(novo) == slot_de(last)`, senão 1.
- `convite_ir("pads")`: `AparadorLogica.new(gs.minigames.pads, nivel_treino(), gs._rng_treino, partidas_jogadas("pads") == 0)`;
  `info` com `countdown_s`, `duration_s`, `goal`, `targets` (ids, strike, raio).
- `treino_concluir`: `"pads"` → `_premio_pads(j)`: igual ao `_premio_spar` com `venceu = j.venceu()`; devolve
  `{kind "pads", pontos, meta, acertos, foras, perdidos, ouros, rodados, melhor, nota, venceu, saiu, treino, atributos, fama 0, aquecido, aquecido_ja, sem_luta}`.
- `minigames_data.gd`: `_bloco_pads` (faixas do §6.1), `invite.kinds.*.art`, `draw.slots`, `draw.kinds.*.slot`.
- Mapa do código: acrescentar a P2d no fim de `docs/codigo/mapa.md`.

## 7. Casos exatos (para o Programador e o QA)
Montagem comum: `seq = [chest, high, low, mid, low★, high, low, chest, low, mid] × 10` (★ = ouro; o resto sem ouro), nível 0, `primeira_vez` false.
"Passo k" = k-ésima chamada de `passo(0.02)`, contada de 0; `bater()` do passo k é chamado **antes** desse passo. A contagem acaba no passo 99.
Saída completa: `polimento2d_sim.py casos`.

### 7.1 Tempo
| # | Entradas | Esperado |
|---|---|---|
| A1 | nada | 1º sobe no passo **124** (tempo 0,50), baixa 2,10; 2º sobe no **224** (2,50), baixa 3,55 (passa no passo 277, tempo 3,56); 3º no **297** (3,96); **20** sobem; pontos 0, perdidos 20, nota 0,25 |
| A1b | nada, `primeira_vez` true | 1º fica 2,0 s (baixa 2,50); 2º sobe no passo **249** (3,00) e baixa 4,3125 |
| A2 | `bater("chest")` no 150 | acerto, pontos 1, nota 0,2636; 21 sobem |
| A3 | `bater("high")` no 150, `bater("chest")` no 160 e no 170 | 150 = **fora** (o peito estava levantado); 160 e 170 = **ignorado** (o aparador caiu); pontos 0, foras 1 |
| A4 | `bater("chest")` no 110 | ignorado (ainda não subiu nada) |
| A5 | `bater(alvo)` no mesmo passo em que vê o aparador, sempre | 111 acertos, **370 pontos**, 11 ouros, 14 rodados |

### 7.2 Pontos (B: `bater(alvo certo)` 25 passos depois de cada subida; `#i alvo kPasso cCombo mMarcas pTotal evento`)
| # | Esperado |
|---|---|
| B1 nível 0 | #1 chest k150 c1 m0 p1 acerto; #2 high k195 c2 p2; #3 low k240 c3 **m1** p3; #4 mid k285 c4 m1 p4; **#5 low★ k330 c5 m2 p8 ouro** (3 + 1); #6 high k371 c6 p10; **#7 low k412 c7 m0 p14 rodado** (1 + 1 + 2); #8 chest k453 p16; #9 low k494 m1 p18; **#10 mid k535 c10 p21** (1 + 2). Fim: **119 pontos**, 38 acertos, 4 ouros, 5 rodados, META true, nota 1 |
| B2 | B1 com `bater("")` no 6º: #6 k371 **c0 m0 p8 fora**; #7 low sobe 0,70 s depois e é acertado no k431 (c1 m1 p9). Fim: 99 pontos, 35 acertos, 1 fora, 4 rodados, melhor 30 |
| B3 nível 5 | igual ao B1 (0,50 s sempre cabe na vida): 119 pontos |
| B4 nível 5, 40 passos (0,80 s) | o 6º **passa** (vida 0,84 × 0,88 = 0,739 s < 0,80); fim: 33 pontos, 21 acertos, 4 perdidos, 1 rodado, melhor 5, nota **0,70**, META false |
| B5 nível 0, `primeira_vez` | #2 k200, #3 k250 … (esperas × 1,25); fim: 103 pontos, 34 acertos |
Faixas: `tier(0)` = `tier(4)` = ×1,00 / 0,40 / +0; `tier(5)` = `tier(9)` = ×0,88 / 0,32 / +1; `tier(10)` = `tier(30)` = ×0,76 / 0,26 / +2.
Nota: 0 pts = 0,25; 20 = 0,5227; 40 = 0,7955; 55 = 1. Posição: `u1` 0,00 com anterior chest → high; 0,35 → high; 0,99 → low; `u1` 0,30 com anterior high → chest; 0,50 com anterior low → mid.

### 7.3 Sorteio com vagas (`sortear(eleg, ultimo, seguidos, warm, u)`; S1–S10 da P2c continuam iguais)
| # | eleg | último | seguidos | warm | u | Esperado |
|---|---|---|---|---|---|---|
| P1 | spar, pads, demo | "" | 0 | não | 0,24 | spar |
| P2 | spar, pads, demo | "" | 0 | não | 0,26 | pads |
| P3 | spar, pads, demo | "" | 0 | não | 0,49 | pads |
| P4 | spar, pads, demo | "" | 0 | não | 0,51 | demo |
| P5 | spar, pads, demo | pads | 1 | não | 0,20 | spar (vaga treino 0,5 / demo 1; dentro: spar 1, pads 0,5) |
| P6 | spar, pads, demo | pads | 1 | não | 0,30 | pads |
| P7 | spar, pads, demo | demo | 2 | não | 0,49 | spar |
| P8 | spar, pads, demo | demo | 2 | não | 0,51 | pads |
| P9 | spar, pads, demo | "" | 0 | sim | 0,00 | demo (AQUECIDO tira os dois) |
| P10 | spar, pads, demo | demo | 2 | sim | 0,30 | **spar** (S8: "nunca 3" antes do AQUECIDO) |
| P11 | spar, pads, demo | demo | 2 | sim | 0,70 | **pads** |
| P12 | spar, pads, demo | pads | 2 | não | 0,40 | demo (a vaga de treino saiu 2 vezes: os dois saem) |
| P13 | spar, demo | spar | 1 | não | 0,30 | spar (= S3) |
| P14 | spar, demo | spar | 1 | não | 0,34 | demo (= S4) |
Elegibilidade: Muay Thai → `[spar, pads, demo]`; Boxe/JJ → `[spar, demo]`; sem arte → `[demo]`. Semente sem mudança (1000020, 2000023 …).

## 8. Teto de 10% (24 jogadores, todos os minigames juntos)
**Como medi:** `SIM_P2D_TETO=1 polimento2d_sim.py teto` roda a mesma corrida da P2c (8b4 inteira; política `todos_max` = nota máxima em todo
minigame, AQUECIDO sempre que pode) com o sorteio de vagas e o Aparador no Muay Thai. No simulador o Aparador é o Choque com o `max_seconds`
dele (mesma duração, mesma conta, mesma META → AQUECIDO). Só as 2 combinações do Muay Thai mudam (as outras 4 têm o sorteio idêntico ao da
main, §4.3), então rodei as duas, 4/s e 3/s, CENTRO 1/0, as 5 variantes, 24 jogadores por linha.

**Resultado** (pior trecho de cada variante; saída completa no scratchpad da sessão, `teto_p2d_mt.txt`):
| Variante | Muay Thai Canela (4/s e 3/s, CENTRO 1/0) | Muay Thai Clinch | Pior |
|---|---|---|---|
| `so_7a2` (só os minigames do Osmar, nota máxima) | 1,8 / 2,6 / 3,3 / 3,8% | 4,0 / 3,8 / 4,2 / 2,6% | 4,2% |
| `so_regiao` (sem minigame) | 7,7 / 3,0 / 2,9 / 2,9% | 3,9 / 5,1 / 4,2 / 2,7% | 7,7% (igual à P2c) |
| `tudo_max` (minigames + região + Ronda, no máximo) | **8,1** / 5,0 / 6,1 / 5,7% | 6,2 / 6,5 / 7,2 / 5,8% | **8,1%** (Canela 4/s, CENTRO 1, Sabão) |
| `tudo_piso` | 8,1 / 3,6 / 4,1 / 3,9% | 4,5 / 5,5 / 5,5 / 4,8% | 8,1% |
- **Prova de que é a mesma corrida:** uma linha de conferência (Canela 4/s, CENTRO 1, 4 jogadores, `so_7a2` e `tudo_max`) dá **tempos idênticos
  quadro a quadro** com a regra da P2c e com a da P2d (a vaga que sai é a mesma; o Aparador no máximo paga igual ao Choque no máximo).
- As outras 4 combinações não mudam nada (sorteio idêntico): o pior delas continua o da P2c, **8,4%** (Jiu-jitsu Por cima 3/s, CENTRO 1).
- **Pior trecho de tudo: 8,4% ≤ 10%: cumpre.** Folga de 1,6 ponto, a mesma da P2c, para a P2e e a P2f (que entram na mesma vaga).
  Nenhum corte necessário. Se um dia passar, o 1º corte é `pads.reward.max_seconds` (treino por partida), não o AQUECIDO.
- Fora do teto (que usa a nota máxima): o jogador médio de Muay Thai treina um pouco mais nas partidas de Aparador do que nas de Choque
  (§2.5). Mesmo que todas as vagas de treino pagassem 100%, o teto já mede esse caso.

## 9. `foto.gd`: quem ignora todos os convites
**Foto idêntica à main**, sem mudar o `foto.gd`:
- não é do Muay Thai: o sorteio dá **o mesmo id** da main para todo `u`; nada muda;
- é do Muay Thai: muda só o **tipo** do balão (Aparador em metade das vagas de treino), que vive em `career.training_invite`, que o `foto.gd` já apaga;
  a vaga e o `streak` são os mesmos da main;
- o sorteio usa a mesma semente própria (nenhum `rng` do jogo é tocado); `minigames_played.pads` só aparece depois de jogar.

**Muda de propósito para quem joga (Muay Thai):**
| O quê | main | P2d |
|---|---|---|
| Convites de treino | todos Choque | metade Choque, metade Aparador (a mesma quantidade) |
| Treino por partida do jogador médio | Choque do Muay Thai: 85% → 61% do máximo | Aparador: 96% → 87% (mais fácil de ler) |
| Chance de AQUECIDO do médio | 56% → 16% | 68% → 15% |
| Save | — | `"pads"` em `open/last`, `minigames_played.pads`; `streak` por vaga (mesmo valor para quem não tem o Aparador) |
| FAMA, Demonstração, pista do vulto, número de convites | — | **iguais** |

## 10. Pedidos para a arte e para a UI (sem desenhar)
### 10.1 Diretor de Arte / Artista de Personagens (skill `padrao-personagem`)
- **Escala:** plano fechado, os dois em **escala 2** (desenho nativo maior ou ×2 inteiro do lutador de camadas), para os alvos ficarem ≥ 64 px
  um do outro (§2.2). O Diretor de Arte decide; a regra dos 64 px é o que importa.
- **Fundo:** reaproveitar o fundo do Choque (`spar_bg`, "depois do expediente"), recortado para o plano fechado. Nada de fundo por local (D3).
- **Osmar com aparadores** (roupa de treino de hoje): guarda com os aparadores baixos; **levantando** em cada uma das 4 posições (alto, meio ao
  lado do ombro, aparador grande no peito, baixo na coxa) com 2 quadros de subida; **recebendo** o golpe em cada posição (o aparador recua);
  **baixando e balançando a cabeça** (fora, cômico); **"ISSO!"** (ouro); **recebendo o CHUTE RODADO** (recua um passo, quase cai, ri).
- **Aparador de ouro:** troca de paleta (dourado + brilho de 2 quadros) para as 4 posições.
- **Lutador** (as 5 luvas, camadas e paleta do discípulo, como no Choque): soco alto (`jab`, já existe), **cotovelo no meio (pose nova, só do
  minigame; não entra no `moves.json`, D1)**, joelhada (`knee`, existe), canela (`low_kick`, existe), **CHUTE RODADO** (`spin_kick`, existe),
  guarda parada (`mt_idle`, existe). O "de raspão" usa o mesmo golpe sem o quadro de impacto.
- **Ícone 16×16 `icon_aparador_16`**: um aparador de Muay Thai com um traço de impacto, no molde do `icon_demo_16`.
### 10.2 Designer UI/UX
- **Tela própria** `ui/tela_aparador.gd` no esqueleto das telas de minigame (contagem, tempo, SAIR, prêmio em `janela_premio_treino.gd` com `_montar_pads`).
- **HUD:** tempo, `pads_count` ("{n} DE {meta}"), selo da **sequência** (`pads_combo`, muda de cor nas faixas 5 e 10), selo das **canelas** ○○○
  (mesmo desenho do selo CANELA da sala). Nada mais escrito durante o jogo.
- **Aparador levantado:** anel claro em volta que encolhe com `alvo_frac`; o 1º da partida (`aula`) pulsa. Cursor normal (é a mira do jogador).
- **Retorno:** acerto = "+N" grande no aparador + nome do golpe (`pads_hit_*`); rodado = letreiro grande `pads_spin` (como o da sala) + tremida;
  ouro = balão do Osmar `pads_gold_shout`; fora = rótulo pequeno cinza `pads_miss`; passou = nada.
- **Teste de clique:** centro de cada alvo em `minigame_layout.pads.targets.<id>` (manifest), raio do `pads.targets[].radius_px`. Só o aparador levantado conta.
- **Balão do convite:** `invite_pads` + `icon_aparador_16` à esquerda do IR (como `icon_spar_16` / `icon_demo_16`).
- **`ui_align` / `ui_audit` (pasta `tools/ui/audit/`, sem `ignore` novo):** contagem com a frase (1ª vez); 1º aparador (aula, peito);
  **alvo perto da borda** (o alto e o baixo, com o "+N" e o anel, longe do HUD e da borda); acerto com "+7"; **alvo de ouro** com o balão "ISSO!";
  CHUTE RODADO; fora; **fim** (prêmio com META e AQUECIDO, sem META, "AQUECIDO JÁ GUARDADO", SAIR no meio); balão do convite com o ícone.

## 11. Textos ([TXT:...] para o Roteirista; sugestão entre aspas)
`[TXT:pads_name]` "APARADOR" · `[TXT:invite_pads]` 3 falas do Osmar ("peguei os aparadores.\nbora bater?") · `[TXT:pads_tip]` "CLIQUE NO
APARADOR ANTES QUE ELE BAIXE." · `[TXT:pads_count]` "{n} DE {meta}" · `[TXT:pads_combo]` "SEQUÊNCIA {n}" · `[TXT:pads_hit_high]` "SOCO!" ·
`[TXT:pads_hit_mid]` "COTOVELO!" · `[TXT:pads_hit_chest]` "JOELHADA!" · `[TXT:pads_hit_low]` "CANELA!" · `[TXT:pads_spin]` "CHUTE RODADO!" ·
`[TXT:pads_gold_shout]` "ISSO!" · `[TXT:pads_miss]` "DE RASPÃO" · `[TXT:pads_reward_title]` (+ `_meta`, `_zero`) · `[TXT:pads_result_line]`
"{n} PONTOS, {a} ACERTOS". AQUECIDO e atributos reaproveitam `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr` e a linha de "já guardado" do Choque.
Listas com variação escolhem por índice determinístico, nunca pelo `_rng_fala`.

## 12. Decisões em aberto (cada uma com a recomendação)
| # | Decisão | Recomendação | Alternativa |
|---|---|---|---|
| D1 | O cotovelo não existe nos golpes da 7b (o Muay Thai tem chute baixo, joelhada, clinch e rodado) | **Pose nova de cotovelo só no Aparador** (é o que o dono descreveu; não vira golpe de luta, não fura o "sem golpes novos") | o meio vira gancho (`hook`, do Boxe, já existe) e o texto diz "GANCHO" |
| D2 | Vagas: quanto o Aparador aparece | **Metade da vaga do Choque** (~22–25% dos convites, ~3,5 por hora de sala): economia igual à main e teto igual | 3 pesos iguais (Aparador 33%): mais Aparador, mas mais treino/AQUECIDO e menos FAMA para o Muay Thai (teto a remedir) |
| D3 | Rosto e local | **Osmar em todo local, um figurino**, fundo do Choque; a dificuldade sobe com a escada | Osmar com o figurino de cada local (4× a folha de aparadores) |
| D4 | Meta 55 deixa o Aparador mais generoso que o Choque do Muay Thai para o médio | **Manter 55** (é o "clicker" da arte; o teto não muda) | `goal` 65: médio com 46% → 1% de META, perto do Choque |
| D5 | Clique fora | **0 ponto e o aparador cai** (sem isso, clicar a esmo rendia 64% do prêmio) | contar o golpe comum como ¼ de ponto (volta a premiar o "clica em tudo") |
| D6 | Teclado | **Só mouse** (o verbo é mirar) | teclas 1–4 para os alvos (acessibilidade; fica para a tela de configurações) |

## 13. Resumo
- **Verbo:** mirar e clicar no aparador levantado (~1 s; 1,05 → 0,84 s pelo nível, × 0,88 / 0,76 com a sequência). Alto = soco, meio = cotovelo,
  peito = joelhada, baixo = canela. Fora = de raspão, 0 ponto, o aparador cai. 30 s; SAIR leva o feito.
- **Pontos:** 1 por acerto (ouro 3), +1 com 5 seguidos, +2 com 10; 3 canelas sem errar = CHUTE RODADO (+2). Meta **55** = AQUECIDO.
- **Critério 1:** robô do QA (0,25 s + 0,30 s, mira σ 8 px) faz **29 acertos** na 1ª partida (100% com ≥ 10) e acerta a aula em 99,8%.
- **Prêmio:** igual ao Choque (20 s de produção × nota, divisão do saco de chute); o mesmo AQUECIDO, 1 por luta, sem acumular.
- **Sorteio:** vagas. Choque e Aparador dividem a vaga do Choque; quem não é do Muay Thai sorteia **idêntico** à main; 14,9 convites/h de sala.
  A regra S8 fica e passa a valer por vaga.
- **Save v13** sem campo novo; **foto de quem ignora: idêntica**. **Teto:** pior trecho **8,4%** com 24 jogadores, tudo junto (igual à P2c; Muay Thai 8,1%). Cumpre sem corte.

## Decisões do dono (2026-12-05)
- D1 cotovelo: **pose nova só no Aparador** (não vira golpe de luta).
- D2 Aparador com **metade da vaga do Choque**.
- D3 Osmar com um figurino e fundo do Choque em todos os locais: **aprovado**.
- D4 meta 55: **aprovada**.
- D5 clicar fora vale 0 e derruba o alvo: **aprovado**.
- D6 só mouse: **aprovado**.
