# Polimento 2e: Na Medida (Boxe) (design)

Designer de Jogo, 2026-12-05. Base: `polimento2-escopo.md` (regras gerais, P2e, critérios do P2d trocando para Boxe, riscos, decisões do dono:
**3 trocas de 10 s**), `polimento2d-design.md` (formato, sorteio por vagas, prêmio, save), `polimento2d-revisao.md` ("o que levar para a P2e"),
`polimento2c-design.md` §2.6 (modelo de reação do QA), `docs/propostas/minigames-novos-ideias.md` §1, `fase7a2-design.md` §3 (Choque do Boxe),
`data/moves.json` (golpes do Boxe: `jab`, `heavy` "Direto forte", `hook`, `uppercut`, `body_shot`).
Dados já gravados em **`data/minigames.json`**: bloco `medida`, `invite.kinds.medida` e `invite.draw.kinds.medida`. **O jogo de hoje não muda
com esses dados**: `_bloco_do("medida")` devolve `{}` até o Programador ligar o bloco, então o Na Medida ainda não é elegível.
Simulador: **`tools/sim/polimento2e_sim.py`** (`medida`, `qa`, `meio`, `finta`, `sorteio`, `ritmo`, `casos`, `teto`). Nenhuma lógica de jogo escrita.

## 0. Em uma frase
Os dois de lado, como na luta: você e o sparring do Choque. Embaixo, uma **barra com um ponteiro que vai e volta**. A parte **verde** é a
**brecha na guarda** dele; em volta, um pouco de **amarelo**; o resto é **vermelho**. **Clique quando o ponteiro estiver no verde.**
Verde = soco limpo; amarelo = jab; vermelho = ele bloqueia, devolve um tapinha, você **perde 1 ponto** e fica bufando um instante. **3 verdes seguidos carregam o DIRETO**:
o próximo verde derruba o parceiro e o Osmar faz a contagem, de brincadeira. Às vezes o parceiro **finta**: o verde pisca e muda de lugar.
**3 trocas de 10 s.** Prêmio: treino nos atributos do Boxe e **AQUECIDO** se bater a meta, como o Choque e o Aparador.

**O verbo é o tempo:** clicar no instante certo, em qualquer lugar da tela, olhando a barra. É diferente do Aparador (mirar um lugar),
da Demonstração (segurar e soltar) e do Choque do Boxe (cabo de guerra no ritmo dos cliques, com guarda).

## 1. Regras fixas e como o design as cumpre
| Regra | Como fica |
|---|---|
| Opcional, tela própria, convite do Osmar | Mesmo balão e mesmo relógio. Só muda **qual** minigame sai (§4) |
| Ritmo igual ao de hoje (14,9/h) | O relógio não muda; o sorteio escolhe o tipo dentro da vaga, não cria convite (§4.4) |
| Nenhum convite novo para quem não é do Boxe | `invite.kinds.medida.art = "boxing"`; para os outros o sorteio é **idêntico** ao da main (200.000 sorteios, §4.3) |
| 1 frase; 1ª vez mais lenta | `medida_tip` (§11). A 1ª brecha de toda partida é fixa e larga (a aula); a 1ª troca tem verde 25% maior e nunca finta; 1ª partida da vida com o ponteiro 25% mais lento (§2.5) |
| Erro cômico, sem dor | Vermelho = ele bloqueia e dá um tapinha na luva; o lutador bufa 0,6 s e **perde 1 ponto** (D5 do dono; o placar nunca fica negativo). Curto e cômico |
| SAIR leva o que já fez | Treino pelos pontos até ali; META já batida = AQUECIDO (§3) |
| AQUECIDO não acumula | É o **mesmo** AQUECIDO do Choque (`convite.warm`, um `bool`) (§3) |
| Teto ≤ 10% com 24 jogadores | §8 |
| Quem ignora = foto idêntica | §9 |
| Parceiro só com rosto e dificuldade por local | O parceiro é o **sparring do Choque do Boxe** (`spar_partner_box_*`, já existe); o Osmar fica de fora das cordas e faz a contagem. Dificuldade = nível da escada. Nenhum parceiro novo (D3) |
| Lições da P2d (revisão) | §2.5 (cena ensina, aula fixa), §10 (frase no centro em placa, uma escala por tela com fundo próprio, fila de textos, capturas no contato), §2.6 (anti "clica em tudo" e anti "clica no meio" medidos antes da arte), §4 (mesma vaga) |

## 2. O Na Medida
### 2.1 A tela e a regra
- Os dois de lado, como na luta (o lutador à esquerda, o parceiro à direita), **escala 2** (§10.1). O Osmar fora das cordas, ao fundo.
- **A barra** (0 = ponta esquerda, 1 = ponta direita): um **ponteiro** corre de uma ponta à outra em `sweep_s` segundos e volta, sem parar.
  Em cada troca ele começa na ponta esquerda, indo para a direita.
- **A brecha**: centro `c`, largura `w` (verde = `|p − c| ≤ w/2`); **amarelo** = mais `yellow_pad` 0,07 de cada lado; o resto, **vermelho**.
- O jogador **clica** (botão esquerdo, no aperto, **em qualquer lugar** da área de jogo, menos o SAIR). A tela chama `bater()`; o resultado
  depende **só de onde está o ponteiro** naquele passo:

| Onde está o ponteiro | Resultado | Pontos | Marcas do DIRETO | Pausa sem poder bater | Na tela |
|---|---|---|---|---|---|
| **Verde** | **soco limpo** (gancho ou no corpo, §2.4) | `green_points` **2** | +1 | `hit_s` 0,30 s | número grande "+2", o parceiro balança, tremidinha |
| **Verde com 3 marcas** | **DIRETO** (knockdown) | 2 + `direto_bonus` 6 = **8** | volta a 0 | `knockdown_s` **1,50 s** | letreiro DIRETO!, o parceiro senta no chão, o Osmar conta |
| **Amarelo** | **jab** (pegou na guarda) | `jab_points` **1** | volta a 0 | `jab_s` 0,30 s | "+1" pequeno, o parceiro nem se mexe |
| **Vermelho** | **bloqueou e devolveu** | **−`block_penalty` 1** (piso 0) | volta a 0 | `block_s` **0,60 s** | o parceiro bloqueia e dá um tapinha; o lutador bufa (bochecha cheia, ombros caídos) |
| **Verde piscando** (finta, §2.3) | **caiu na finta** (= vermelho) | **−1** (piso 0) | volta a 0 | 0,60 s | rótulo "CAIU NA FINTA", o parceiro ri |
| Na pausa, na queda, na contagem, no intervalo, no fim | **nada** (ignorado) | 0 | — | — | nada. Clique duplo não é punido |

- **Regra do vermelho (D5 do dono, 2026-12-06):** perde `block_penalty` **1** ponto do total, com **piso em 0** (com 0 pontos, não perde nada;
  o placar nunca fica negativo). Também zera as marcas do DIRETO, inclusive a carga (como já era). A pausa caiu de 0,90 para **0,60 s**: o
  ponto perdido já é o custo, e o tom pede erro curto (com 0,90 s + −1 o erro pesaria duas vezes; medido no §2.6, os números quase não mudam).
  O ponto sai da troca em que o erro aconteceu (`por_troca` guarda o líquido e pode ficar negativo numa troca; o total, não).
- Depois de **cada golpe** (qualquer cor), quando a pausa acaba, sai a **brecha seguinte** (outro lugar, outro tamanho). Se ninguém clica,
  a brecha fica: o ponteiro volta e passa de novo. **Não há "passou"**: esperar a passagem boa é a habilidade; o custo é o tempo da troca.
- **Trocas:** `rounds` **3** de `round_s` **10 s**, depois de `countdown_s` 2 s de contagem (só antes da 1ª). Entre as trocas, `break_s`
  **1,5 s** de intervalo ("RESPIRA"): ponteiro parado na ponta esquerda e a **brecha da troca seguinte já à vista, parada**. A brecha que
  estava na tela quando a troca acabou é descartada (não conta). A pausa de um golpe que acaba na troca seguinte também some.
  Jogo corrido: **30 s** sempre (a queda do DIRETO corre no relógio da troca). Partida inteira: 2 + 30 + 3 = **35 s**.
- **Marcas do DIRETO** passam de uma troca para a outra (o intervalo é só um respiro).

### 2.2 Onde e de que tamanho é a brecha (`medida.*`, sorteadas na criação)
`gaps_drawn` **96** brechas. A **1ª** é sempre `first_gap` **{c 0,60, w 0,30}** (sem sorteio, sem finta, largura absoluta). Para cada índice
`i ≥ 1`, **quatro** `randf()` nesta ordem, sempre os quatro:
1. `u_c` → **centro** `c = centro_de(u_c, c do anterior)`: em [`center_min` 0,22, `center_max` 0,78], **a pelo menos `min_shift` 0,25** do
   centro anterior (o comprimento livre, esquerda e depois direita, é percorrido por `u_c`; se não sobrar nada, usa a faixa toda).
   É o "ele abre a guarda num lado, depois no outro": dois verdes seguidos nunca ficam no mesmo lugar.
2. `u_w` → **largura base** `w = width_min 0,12 + u_w × (width_max 0,22 − 0,12)`.
3. `u_f` → **finta?** comparado na hora com o `feint_chance` do nível (§2.3).
4. `u_c2` → **centro depois da finta**: `centro_de(u_c2, c)` (longe do verde fingido).

Na hora em que a brecha sai: `w_ef = w × levels[nível].width_mult × round_cfg[troca].width_mult` (a 1ª: `w` absoluta);
`c_ef = clamp(c, w_ef/2 + yellow_pad, 1 − w_ef/2 − yellow_pad)` (o verde e o amarelo nunca saem da barra; o mesmo vale para `c2`).
A brecha *k* da partida usa `seq[k % 96]` (ninguém passa de ~35).

### 2.3 DIRETO e finta
- **DIRETO:** cada verde marca 1 (●●○, três luvinhas ao lado da barra). Com **`direto_marks` 3** marcas, o selo acende ("DIRETO CARREGADO")
  e o **próximo verde** é o DIRETO: 8 pontos, knockdown de 1,5 s (o parceiro senta, o Osmar conta "UM... DOIS..." e o parceiro levanta
  rindo), marcas a 0. Amarelo e vermelho **apagam** as marcas, inclusive a carga ("3 verdes **seguidos**").
  Ciclo limpo = 2 + 2 + 2 + 8 = 14 pontos em 4 golpes. O médio faz ~4 DIRETOS no nível 0 e ~2 no nível 5.
- **Finta:** a brecha tem finta se `u_f < levels[nível].feint_chance` **e** a troca deixa (`round_cfg[troca].feints`: troca 1 nunca) **e** a
  anterior não tinha finta **e** não é a 1ª brecha **e**, na 1ª partida da vida, ainda não houve `first_time.max_feints` **1** brecha com finta.
  Ela **dispara** no passo em que o ponteiro, **vindo na direção do verde**, cruza a marca de `feint.at` **0,30** antes da borda
  (`at − velocidade × passo < distância ≤ at`), se a brecha já está à vista há `feint.min_s` **0,25 s**. Uma vez só por brecha.
  Dispara → o verde **pisca** por `feint.blink_s` **0,35 s** (clicar = "caiu na finta", como o vermelho) → reaparece em `c2`, de verdade,
  e conta de novo como "à vista desde agora". Brecha que nasce perto do ponteiro não finta nessa passagem (o jogador ainda não viu).
- Por que dá para ler: do disparo até o ponteiro chegar ao centro do verde passam `(0,30 + w/2) × sweep` ≥ **0,27 s** no pior caso
  (nível 5, troca 3), mais que a reação de 0,25 s do robô do QA.

### 2.4 Golpe que o lutador solta (só visual; `medida.strikes`)
| Resultado | Golpe (`moves.json`, já existe) | Reação do parceiro |
|---|---|---|
| Verde com `c < 0,5` (brecha na metade esquerda) | `body_shot` (soco no estômago) | `hit_body` |
| Verde com `c ≥ 0,5` | `hook` (gancho) | `hit_head` |
| Amarelo | `jab` | bloqueia (`spar_partner_box_guard` / recoil curto) |
| DIRETO | `heavy` ("Direto forte") | **queda sentada** (pose nova, §10.1) |
| Vermelho / caiu na finta | `jab` sem o quadro de impacto | bloqueia e devolve (pose nova) |
Nenhum golpe novo de luta (o escopo proíbe): `moves.json` não muda.

### 2.5 Velocidade, níveis e "1ª vez mais lenta"
| Nível (0 Dudu … 5 Kid; liga = 5) | `sweep_s` (uma ponta à outra) | `width_mult` | `feint_chance` |
|---|---|---|---|
| 0 | 1,10 s | 1,00 | 0,20 |
| 1 | 1,05 s | 0,92 | 0,24 |
| 2 | 1,00 s | 0,85 | 0,28 |
| 3 | 0,96 s | 0,78 | 0,32 |
| 4 | 0,92 s | 0,72 | 0,36 |
| 5 | 0,88 s | 0,66 | 0,40 |

| Troca (`round_cfg`) | `width_mult` | `sweep_mult` (× `sweep_s`) | Finta |
|---|---|---|---|
| 1 (aula) | **1,25** | 1,00 | **nunca** |
| 2 | 1,00 | 1,00 | pode |
| 3 | 1,00 | **0,92** (mais rápido) | pode |
- Velocidade do ponteiro = `1 / (sweep_s × sweep_mult × slow)`. Verde mais estreito: nível 5, troca 3, `w` 0,12 → 0,079 da barra (0,064 s de janela).
- **A aula** (1ª brecha de toda partida): verde **0,45–0,75** (o maior do jogo), em qualquer nível, sem finta, **visível e parado durante o
  PREPARAR** (a cena ensina antes do texto). Depois do VAI o ponteiro sai da ponta esquerda e chega ao verde em ~0,5 s.
- **1ª partida da vida** (`permanent.minigames_played.medida == 0`): `slow` = `first_time.slow_mult` **1,25** no ponteiro (as pausas não mudam)
  e no máximo **1** finta na partida.
- **Entende em ≤ 5 s:** a frase fica na tela no PREPARAR (2 s) com a aula já desenhada; o robô do QA dá o 1º golpe **0,82 s depois do VAI**
  no nível 0 (0,66 s no nível 5), ou seja, **~2,8 s** depois de a tela abrir, e acerta o verde da aula em **100%** (§2.6).

### 2.6 Medido (`polimento2e_sim.py medida`, 400 partidas por célula)
Robôs (modelo de tempo, não de mira): veem a brecha, esperam a **reação**, miram o próximo instante em que o ponteiro passa no **centro do
verde** e clicam com **erro normal** em segundos; "lapso" = deixa passar uma passagem; "lê" = chance de ver a finta a tempo (precisa de uma
reação antes do clique planejado). **parado**; **afobado** (clica a cada 0,15 s, sem olhar); **aleatório** (clica sem olhar a cada 0,2–1,0 s, sorteado); **meio** (clica toda vez que o ponteiro passa no
meio da barra); **distraído** (0,45 s, σ 0,070 s, 15% de lapso, lê 30%); **novato** (0,45 s, σ 0,060, 8%, 40%); **médio** (0,30 s, σ 0,045,
5%, 60%); **bom** (0,25 s, σ 0,030, 2%, 85%); **perfeito** (0,20 s, σ 0, lê tudo).

Verdes / jabs / bloqueios / DIRETOS / pontos / META (pontos ≥ 58) / nota (% do prêmio máximo), **com o vermelho −1 e 0,60 s**:
| Perfil | nível 0 | nível 2 | nível 3 | nível 5 |
|---|---|---|---|---|
| parado | 0 / 0 / 0 / 0 / 0 / 0% / 25% | igual | igual | igual |
| afobado | 13,9 / 8,9 / 37 / 0 / 6 / 0% / 33% | 12,9 / 8,9 / 37 / 0 / 4 / 0% / 30% | 13,4 / 7,9 / 37 / 0 / 3 / 0% / 28% | 7,5 / 7,8 / 40 / 0 / 1 / 0% / 26% |
| aleatório | 5,5 / 4,3 / 27 / 0 / 2 / 0% / 27% | 4,6 / 4,0 / 27 / 0 / 2 / 0% / 27% | 4,1 / 4,1 / 28 / 0 / 1 / 0% / 27% | 3,2 / 3,9 / 29 / 0 / 1 / 0% / 26% |
| **meio** | 4,5 / 5,7 / 18 / 0 / 2 / 0% / 27% | 4,1 / 5,7 / 21 / 0 / 1 / 0% / 27% | 4,0 / 5,7 / 21 / 0 / 1 / 0% / 26% | 3,7 / 5,7 / 25 / 0 / 1 / 0% / 26% |
| distraído | 12,9 / 2,5 / 2,7 / 1,7 / 36 / 2% / 71% | 11,8 / 4,1 / 3,8 / 1,1 / 31 / 1% / 65% | 10,8 / 4,5 / 4,3 / 0,8 / 27 / 0% / 59% | 9,3 / 5,4 / 5,7 / 0,5 / 21 / 0% / 52% |
| novato | 15,3 / 1,9 / 1,5 / 2,6 / 46 / 13% / 85% | 14,5 / 3,7 / 2,5 / 1,8 / 41 / 6% / 78% | 13,3 / 4,4 / 3,0 / 1,4 / 37 / 2% / 72% | 11,5 / 5,8 / 4,3 / 0,8 / 29 / 0% / 63% |
| **médio** | 18,6 / 1,0 / 0,8 / 3,8 / 60 / **64%** / **96%** | 18,7 / 2,4 / 1,2 / 3,3 / 59 / **54%** / **95%** | 17,8 / 3,3 / 1,6 / 2,9 / 55 / **40%** / **92%** | 17,1 / 5,7 / 2,7 / 2,0 / 49 / **21%** / **87%** |
| bom | 20,6 / 0,2 / 0,3 / 4,8 / 70 / 95% / 100% | 21,1 / 0,8 / 0,4 / 4,6 / 71 / 95% / 100% | 21,1 / 1,2 / 0,4 / 4,5 / 70 / 94% / 100% | 21,2 / 2,9 / 0,7 / 3,9 / 68 / 90% / 100% |
| perfeito | 22,3 / 0 / 0 / 5,3 / 76 / 100% / 100% | 22,9 / 0 / 0 / 5,5 / 79 / 100% / 100% | 23,1 / 0 / 0 / 5,6 / 79 / 100% / 100% | 23,6 / 0 / 0 / 5,7 / 82 / 100% / 100% |
(~22 a 28 brechas por partida; fintas que acontecem por partida: médio 1,5 no nível 0 e 2,6 no nível 5, das quais ele cai em 0,06 e 1,35.)
**R3 da revisão (partidas seguintes à 1ª da vida, robô médio, níveis 0 a 5, 400 partidas; `polimento2e_sim.py seguintes`):** META 64 / 50 / 54 / 40 / 37 / **21%**,
nota 96 / 94 / 95 / 92 / 92 / 87%: **confirma o 64% → 21%** (o nível 1 abaixo do 2 é ruído do sorteio das brechas, ±3 pontos).

**Antes do D5** (vermelho 0 ponto, 0,90 s), para comparar (300 partidas): médio 67% → 28% de META, 97% → 91% de nota; meio 46% → 35%;
afobado 40% → 34%; aleatório 39% → 40%. **Vermelho −1 com 0,90 s** (pesa duas vezes): médio 64% → 21%; afobado 26% → 25%; meio 28% → 25%.
Com 0,60 s o médio, o bom e o perfeito ficam iguais aos de 0,90 s (±1 ponto) e quem erra muito perde igual: escolhi o erro mais curto.

Leitura:
- **Clicar no meio não paga (critério do escopo):** o "meio" fica em **27% → 26%** do prêmio (praticamente o piso de quem não faz nada;
  o melhor de 400 partidas: 44%), **nunca bate a meta** e faz ~1–2 pontos. Motivo: o centro da brecha anda pela barra toda e nunca repete
  o lugar (`min_shift`), então o meio cai no vermelho em ~60% das vezes, e cada vermelho agora **devolve** o ponto que o jab tinha dado.
- **Clicar a esmo também não:** afobado (~200 cliques) **33% → 26%**, aleatório **27% → 26%**: os dois ficam a **~55 pontos da meta**
  (fazem 1 a 6). Quem espera a passagem boa ganha.
- **A meta é o "VENCEU" do Choque:** o médio bate a meta em **64% → 21%** dos níveis 0 → 5 (Choque do Boxe, 7a2 §3.5: 77% → 37%; Aparador:
  68% → 15%). Como o Aparador, paga um pouco mais de treino que o Choque ao médio (nota 96% → 87% contra 94% → 78%): o teto usa a nota
  máxima nos dois e não muda (§8). Com o −1 do D5 o médio perde ~1–3 pontos por partida (66% → 64% no começo, 27% → 21% no Kid): **a meta 58 fica** (o médio continua
  perto de 60% no começo). Alavancas: `goal` 55 → médio 73% → 32%; `goal` 62 → 45% → 11%.
- **Os níveis pesam no lugar certo:** o perfeito faz o mesmo em todo nível (o ponteiro mais rápido dá mais passagens); quem erra o tempo
  sente o verde estreito e a finta (o médio cai em 1,4 fintas por partida no Kid).

### 2.7 Critério 1 e finta no modelo do QA (`polimento2e_sim.py qa` e `finta`; 1ª partida da vida)
**Modelo do QA para o tempo** (é o que o `tests/qa_p2e_primeira.gd` deve fazer), na linha do §2.6 da P2c:
- o robô vê a brecha (quando ela sai, ou quando reaparece depois da finta);
- **planeja o clique** para o próximo instante em que o ponteiro passa no **centro do verde**, contado **a partir de 0,25 s** (reação) depois
  de ver; clica nesse instante **+ erro normal σ 0,04 s** (recortado em ±3σ);
- se o verde **piscar** e o clique planejado estiver **≥ 0,25 s** depois do começo da piscada, cancela e replaneja quando o verde reaparecer;
  senão clica (cai na finta). Nunca clica sem brecha.

| Perfil | Nível | Verdes | Acertos (verdes + jabs) | ≥ 10 acertos | Aula no verde | 1º golpe (s depois do VAI) | Bloqueios | Pontos | META |
|---|---|---|---|---|---|---|---|---|---|
| **QA** | 0 / 2 / 5 | 19,1 / 20,2 / 20,2 | **19,3 / 21,0 / 23,4** | **100%** | **100%** | 0,82 / 0,75 / 0,66 | 0,0 | 65 / 68 / 66 | 98 / 98 / 93% |
| novato | 0 / 5 | 14,6 / 13,5 | 15,7 / 18,7 | 99,5 / 100% | 92% | 0,82 / 0,69 | 1,0 / 1,9 | 46 / 39 | 10 / 2% |
| médio | 0 / 5 | 17,0 / 17,4 | 17,4 / 21,0 | 100% | 95% | 0,82 / 0,66 | 0,7 / 1,0 | 55 / 54 | 46 / 37% |
| distraído | 0 / 5 | 12,5 / 10,9 | 14,0 / 16,2 | 95,9 / 98,7% | 86% | 0,82 / 0,67 | 1,8 / 3,4 | 36 / 29 | 2 / 0% |
Partidas seguintes, QA no nível 5: 26,0 acertos (20,5 verdes), 100% com ≥ 10. **Critério 1: cumpre com folga** (mínimo 10; o robô faz ~19–23).
O QA não precisa da tabela inteira: basta "≥ 10 acertos em ≥ 95% de 1.000 partidas, nível 0 e 5, `primeira_vez` true" e "1º golpe ≤ 3 s
depois do VAI".

**Fintas por troca** (`finta`, 400 partidas; fintas que **aconteceram**):
| Partida | Nível | Robô | Troca 1 / 2 / 3 | Por partida (média / máx.) | Partidas com > 1 |
|---|---|---|---|---|---|
| **1ª vez** | 0 | QA / médio / parado | 0 / 0,39–0,46 / 0,07 | 0,46–0,53 / **1** | **0%** |
| **1ª vez** | 5 | QA / médio / parado | 0 / 0,39–0,64 / 0,01–0,24 | 0,60–0,66 / **1** | **0%** |
| seguintes | 0 | QA / médio | 0 / 0,72–0,76 / 0,72–0,76 | 1,4–1,5 / 5 | 47–50% |
| seguintes | 5 | QA / médio | 0 / 1,24–1,28 / 0,99–1,03 | 2,2–2,3 / 6 | 78% |
**Critério "finta no máximo 1 vez a cada 3 trocas na 1ª vez": cumpre por construção** (`first_time.max_feints` 1: nenhuma partida da vida
começa com mais de uma). O QA no modelo acima cai em 0,00 fintas no nível 0 e 0,34 por partida no nível 5 (seguintes): dá para ler.

## 3. Prêmio (igual ao Choque e ao Aparador)
```
ref    = producao_total() + reward_ref.ref_clicks_per_s (3) × por_clique()
nota   = floor 0,25 + 0,75 × min(1, pontos / goal 58)
treino = max_seconds 20 × ref × nota        → gs._ganhar(treino, aparelho da arte)   # Boxe = speed_bag (pera), mesma divisão do Choque
META   = pontos ≥ goal (58)
```
- **AQUECIDO:** META batida (no fim **ou** antes do SAIR) → o mesmo `_treino_e_aquecido` do Aparador: escada completa = `sem_luta`;
  `convite.warm` já true = `aquecido_ja` ("já guardado", **sem bônus a mais**); senão `warm = true`. Bônus do Choque (`spar.warm.attr_bonus`
  0,03): **um AQUECIDO só, 1 por luta**.
- Pontos de referência: 0 = 0,25; 20 = 0,5086; 40 = 0,7672; 58+ = 1.
- `permanent.minigames_played.medida += 1` no fim ou no SAIR (o IR sozinho não conta).

## 4. O sorteio: mesma vaga de treino, sem reabrir a economia
### 4.1 Quem pode ser chamado
| id | Minigame | Elegível quando | Vaga (`slot`) |
|---|---|---|---|
| `spar` | Choque | com arte | `train` |
| `pads` | Aparador | arte = Muay Thai | `train` |
| `medida` | **Na Medida** | **arte = Boxe** (`invite.kinds.medida.art = "boxing"`) | `train` |
| `demo` | Demonstração | marco `garage_saved` | `demo` |
Ordem da lista: `spar`, `pads`, `medida`, `demo` (a do `invite.draw.kinds`). `medida`: `weight` 1,0 (peso dentro da vaga), `gives_warm` true.

### 4.2 A regra
**A da P2d, sem mudar uma linha** (§4.2 de `polimento2d-design.md`). Quem é do Boxe tem `eleg = [spar, medida, demo]`; Choque e Na Medida
dividem a vaga `train` meio a meio (o `last_mult` 0,5 dentro da vaga favorece trocar).

### 4.3 Medido (`polimento2e_sim.py sorteio`, 30.000 convites por linha, 12 por campanha)
| Cenário | Parte de cada um | Treino | Repete o anterior | 3 iguais | 1ª Demonstração no convite 1 / 2 / 3 / 4+ |
|---|---|---|---|---|---|
| main (P2d), Boxe, vence | Choque 44% / Demo 56% | 44% | 23% | 0 | 50% / 41% / 9% / 0% |
| **P2e, Boxe, vence** | Choque 22% / **Na Medida 22%** / Demo 56% | 44% | 19% | 0 | 50% / 41% / 9% / 0% |
| P2e, Boxe, sem AQUECIDO | 25% / 25% / 50% | 50% | 16% | 0 | 50% / 34% / 16% / 0% |
| P2e, Boxe, guarda o AQUECIDO e não luta | 17% / 17% / 67% | 33% | 31% | 0 | 50% / 50% / 0% / 0% |
| P2e, Muay Thai | Choque 22% / Aparador 22% / Demo 56% | 44% | 19% | 0 | = P2d |
- **Quem não é do Boxe:** o sorteio dá **o mesmo id da main** para todo `u` (200.000 sorteios aleatórios com Boxe-sem-medida, JJ, Muay Thai e
  sem arte: 200.000 iguais).
- **Quem é do Boxe:** a **vaga** que sai é sempre a mesma da main (mesmas sementes; 240.000 convites, 240.000 iguais). Mesma FAMA, mesmo
  treino por hora de convite, mesmo número de AQUECIDOs. A pista do vulto sai no mesmo convite.

### 4.4 Convites por hora de sala (critério 2)
O relógio (`first_after_s` 300, `interval_s` 240, `visible_s` 60, `min_after_return_s` 60) não mudou e o sorteio só roda quando o convite já
vai abrir: **14 em 1 h, 59 em 4 h, 149 em 10 h = 14,9/h**, igual para todas as artes (`polimento2e_sim.py ritmo`). Teste: mesma sessão de sala
com e sem Boxe → mesmos instantes de convite.

### 4.5 A regra S8 com três minigames de AQUECIDO
Fica como está e já cobre o Boxe: a regra trabalha por **vaga**, então Choque e Na Medida contam como uma coisa só (caso M7/M8 do §7.3).

## 5. Save (continua v13; nenhum campo novo)
| Onde | Campo | Muda o quê |
|---|---|---|
| `career.training_invite.open` / `.last` | `""` \| `"spar"` \| `"pads"` \| `"medida"` \| `"demo"` | aceita `"medida"`. `open = "medida"` sem Boxe → `""` (checagem de elegível de sempre) |
| `career.training_invite.streak` | int ≥ 0 | conta a **vaga** (já é assim desde a P2d). Sem migração |
| `permanent.minigames_played` | `{id: int}` | aceita a chave `medida` (1ª vez mais lenta) |
| `career.training_invite.warm` | bool | sem mudança |
`VERSAO_ATUAL` = 13. A partida em andamento não vai para o save (fechar no meio = convite gasto, sem prêmio, como hoje).
Teste de save: um save da main de Boxe com `last = "spar"`, `streak = 2` abre e o próximo convite **não** é da vaga de treino (nem Choque nem Na Medida).

## 6. Contrato para o Programador
### 6.1 `data/minigames.json` (gravado)
| Bloco | Chaves | Faixas para a validação (fora = padrão) |
|---|---|---|
| `invite.kinds.medida` | `requires_art` true, `art` "boxing", `requires_milestone` "" | como `pads` |
| `invite.draw.kinds.medida` | `weight` 1,0, `gives_warm` true, `slot` "train" | weight 0–100 |
| `medida` | `countdown_s` 2; `rounds` 3; `round_s` 10; `break_s` 1,5; `goal` 58; `green_points` 2; `jab_points` 1; `direto_marks` 3; `direto_bonus` 6; `hit_s` 0,30; `jab_s` 0,30; `block_s` **0,60**; `block_penalty` **1** (D5); `knockdown_s` 1,50; `yellow_pad` 0,07; `center_min` 0,22; `center_max` 0,78; `min_shift` 0,25; `width_min` 0,12; `width_max` 0,22; `gaps_drawn` 96 | tempos 0–120; rounds 1–9; goal 1–999; pontos e `block_penalty` 0–99 (ausente = 0); direto_marks 1–9; frações (pad, centros, shift, larguras) 0–1 com `center_min < center_max` e `width_min ≤ width_max`; gaps_drawn 1–999 |
| `medida.first_gap` | `center` 0,60; `width` 0,30 | 0–1 |
| `medida.first_time` | `slow_mult` 1,25; `max_feints` 1 | slow 1–5; max_feints 0–99 |
| `medida.feint` | `at` 0,30; `min_s` 0,25; `blink_s` 0,35 | at 0–1; tempos 0–10 |
| `medida.round_cfg[]` | `rounds` linhas `{width_mult, sweep_mult, feints}` (1,25/1,00/false; 1,00/1,00/true; 1,00/0,92/true) | ≥ `rounds` linhas; mults 0,1–3 |
| `medida.levels[]` | 6 linhas `{sweep_s, width_mult, feint_chance}` | sweep_s 0,1–10; width_mult 0,1–3; feint_chance 0–1 |
| `medida.strikes` | `green_low` "body_shot", `green_high` "hook", `jab` "jab", `direto` "heavy" | id de `moves.json` (só visual) |
| `medida.reward` | `max_seconds` 20; `floor` 0,25 | iguais aos do Choque |
Campo faltando no `medida` desliga só o Na Medida (o convite volta a ser Choque/Demonstração, idêntico à main).

### 6.2 Lógica pura `scripts/minigame_medida.gd` (`class_name MedidaLogica`)
Referência exata: classe `Medida` de `tools/sim/polimento2e_sim.py`. Passo fixo `PASSO = 0.02` com acumulador; folga `EPS = 1e-9`.
- `_init(medida: Dictionary, nivel: int, rng: RandomNumberGenerator, primeira_vez: bool, seq: Array = [])`. `seq` = `[{c, w, fu, c2, fixa}]`;
  vazia → `brechas_de(medida, rng)` (§2.2). Estáticas: `brechas_de(medida, rng) -> Array`, `centro_de(medida, u, anterior) -> float`
  (`anterior` < 0 = sem anterior). Na criação já sai a 1ª brecha (à vista na contagem).
- Estado: `fase` (`contagem|jogando|intervalo|fim`), `troca` (1..rounds), `relogio` (da troca), `t` (de jogo), `contagem`, `intervalo`,
  `p`, `dir` (±1), `momento` (`brecha|pausa|finta|queda`), `ate`, `indice` (brechas que já saíram), `b` {c, w, finta, fintou, c2},
  `vista_desde`, `ultima_finta`, `fintas_marcadas`, `marcas`, `pontos`, `verdes`, `jabs`, `bloqueios`, `perdidos` (pontos tirados pelo vermelho), `diretos`, `fintas`, `caiu_finta`,
  `por_troca[]`, `fintas_troca[]`, `saiu`.
- **Um passo** (nesta ordem):
  1. `fim` → nada. `contagem`: `contagem −= PASSO`; ≤ EPS → `jogando`. `intervalo`: `intervalo −= PASSO`; ≤ EPS → `jogando`. (Nos dois, sai.)
  2. `t += PASSO`; `relogio += PASSO`. Se `relogio ≥ round_s − EPS`: evento "fim_troca"; se `troca == rounds` → `fim` (evento "fim");
     senão `troca += 1`, `relogio = 0`, `p = 0`, `dir = +1`, `fase = intervalo`, `intervalo = break_s`, **nova brecha**. Sai.
  3. Move o ponteiro: `p += dir × vel × PASSO`; `p > 1` → `p = 2 − p`, `dir = −1`; `p < 0` → `p = −p`, `dir = +1`.
  4. `pausa` ou `queda` com `t ≥ ate − EPS` → **nova brecha**. Senão `finta` com `t ≥ ate − EPS` → `b.c = b.c2`, `momento = brecha`,
     `vista_desde = t`, evento "reaparece". Senão `brecha` com `b.finta`, não `b.fintou`, `t − vista_desde ≥ feint.min_s − EPS` e
     `_vindo()` (§2.3) → `b.fintou = true`, `momento = finta`, `ate = t + blink_s`, `fintas += 1`, evento "finta".
- **Nova brecha:** `g = seq[indice % n]`; `w` = `g.w` se `indice == 0`, senão `g.w × levels.width_mult × round_cfg.width_mult`;
  `meia = w/2 + yellow_pad`; `c = clamp(g.c, meia, 1 − meia)`, `c2 = clamp(g.c2, meia, 1 − meia)`;
  `finta = indice > 0 e round_cfg.feints e não ultima_finta e g.fu < feint_chance e (não primeira_vez ou fintas_marcadas < max_feints)`
  (se sim, `fintas_marcadas += 1`); `ultima_finta = finta`; `indice += 1`; `momento = brecha`; `vista_desde = t`; evento "brecha".
  `round_cfg` da troca **atual** (no fim de troca, a troca já foi somada: a brecha do intervalo usa a da troca nova).
- **`bater() -> String`:** fora de `jogando`, ou `momento` em `pausa|queda` → `""`. Zona do ponteiro: `finta` → "fintou" (`bloqueios += 1`,
  `caiu_finta += 1`); `|p − c| ≤ w/2 + EPS` → verde; `≤ w/2 + yellow_pad + EPS` → amarelo; senão vermelho → "bloqueio" (`bloqueios += 1`).
  Vermelho/finta: `perda = min(block_penalty, pontos)`; `pontos −= perda`; `por_troca[troca − 1] −= perda`; `perdidos += perda`
  (**piso em 0** no total); `marcas = 0`, `momento = pausa`, `ate = t + block_s`. Amarelo: `jabs += 1`, `marcas = 0`, `+jab_points`, pausa `jab_s`, "jab".
  Verde: `verdes += 1`; se `marcas ≥ direto_marks` → "direto": `diretos += 1`, `marcas = 0`, `+green_points + direto_bonus`, `momento = queda`,
  `ate = t + knockdown_s`; senão `marcas += 1`, `+green_points`, pausa `hit_s`, evento "carregou" se `marcas ≥ direto_marks`, senão "verde".
  Pontos também em `por_troca[troca − 1]`. Guarda `ultimo_golpe = {zona, strike, pts (−1 ou 0 no vermelho), c}` (strike pelo §2.4) para a tela.
- `sair()`: `fim` com `saiu = true` (vale na contagem). `venceu()` = `pontos ≥ goal`. `nota()` = §3. `acertos()` = `verdes + jabs`.
- Leitura: `estado()` → `{fase, troca, trocas, relogio, restante (da troca), intervalo, contagem, ponteiro, dir, momento, brecha {c, w,
  amarelo = w/2 + yellow_pad}, piscando (momento == finta), marcas, marcas_max, carregado (marcas ≥ direto_marks), pontos, meta, por_troca,
  verdes, jabs, bloqueios, perdidos, diretos, fintas, caiu_finta, nivel, primeira_vez, aula (indice == 1 e momento == brecha), ultimo_golpe}`;
  `pegar_eventos()` → "brecha" | "verde" | "carregou" | "direto" | "jab" | "bloqueio" | "fintou" | "finta" | "reaparece" | "fim_troca" | "fim";
  `resultado()`.
- A tela não testa lugar de clique: qualquer clique na área de jogo (fora do SAIR) chama `bater()`.

### 6.3 Estado (`scripts/estado/treino_fora.gd`)
- `_bloco_do("medida")` → `gs.minigames.medida`. `_elegivel`, `sortear` e `slot_de`: **sem mudança** (o `art` e o `slot` já vêm do data).
- `convite_ir("medida")`: `MedidaLogica.new(gs.minigames.medida, nivel_treino(), gs._rng_treino, partidas_jogadas("medida") == 0)`;
  `info` com `countdown_s`, `rounds`, `round_s`, `goal`, `first_time`.
- `treino_concluir`: `"medida"` → `_premio_medida(j)` = `_treino_e_aquecido` com `venceu = j.venceu()`; devolve `{kind "medida", pontos, meta,
  verdes, jabs, bloqueios, perdidos, diretos, fintas, caiu_finta, por_troca, nota, venceu, saiu, treino, atributos, fama 0, aquecido, aquecido_ja, sem_luta}`.
- `minigames_data.gd`: `_bloco_medida` (faixas do §6.1). Mapa do código: acrescentar a P2e no fim de `docs/codigo/mapa.md`.

## 7. Casos exatos (para o Programador e o QA)
**`seq_casos`:** a aula `{c 0,60, w 0,30}` e depois, repetidas até 96: `(0,30 w0,20) (0,70 w0,16) (0,40 w0,12 finta, c2 0,75) (0,75 w0,18)
(0,25 w0,14) (0,55 w0,20) (0,22 w0,12) (0,78 w0,16) (0,50 w0,14)`; `fu` = 0 na que tem finta, 1 nas outras; `c2` = `c` nas outras.
**`seq_finta`:** a aula, depois `{c 0,40, w 0,16, fu 0, c2 0,75}`, depois as 9 de cima repetidas. Nível 0, `primeira_vez` false, salvo dito.
"Passo k" = k-ésima chamada de `passo(0.02)`, contada de 0 na criação; `bater()` do passo k é chamado **antes** desse passo.
Saída completa: `polimento2e_sim.py casos`.

### 7.1 Tempo e cores
| # | Entradas | Esperado |
|---|---|---|
| T1 | nada | contagem acaba no passo **99** (→ jogando); troca 1 acaba no **599** (→ intervalo); troca 2 começa no **674**, acaba no **1174**; troca 3 começa no **1249**; **fim no 1749** (1.750 passos). 3 brechas saem (aula, a da troca 2, a da troca 3); pontos 0, nota 0,25 |
| T2 | ponteiro, nível 0, troca 1 (depois do passo k) | k99: 0; k100: 0,0182; k110: 0,2000; k124: 0,4545; k154: 1,0000; k155: 0,9818; k160: 0,8909; k209: 0 (ida e volta = 2,20 s) |
| C2 | `bater()` no passo 50 | ignorado (contagem) |
| C3 | `bater()` no 130 e no 131 | 130: p 0,545 = **verde** da aula (+2, marcas 1); 131: **ignorado** (pausa) |
| C4 | `bater()` no 122 | p 0,400 = **amarelo** da aula (verde 0,45–0,75; amarelo 0,38–0,82): **jab**, +1 |
| C5 | `bater()` no 105, 115 e 160 | 105: p 0,091 = **bloqueio** (com 0 pontos: perde 0, piso); 115: ignorado (bufando até t 0,70); 160: p 0,909 = **bloqueio** (a brecha nova é `(0,30 w0,20)` × 1,25 da troca 1: verde 0,175–0,425, amarelo até 0,495) |
| C6 | `bater()` no 130 e no 160 | 130: **verde** (pontos 2); 160: p 0,909 = **bloqueio**, **−1** → pontos **1**, `perdidos` 1, marcas 0 |
| F1 | `seq_finta`, nada | a brecha da troca 2 (`c 0,40`, verde 0,32–0,48) sai no intervalo; ida sem finta (o ponteiro passa da marca 0,02 antes de 0,25 s de vista); na volta, **finta depois do passo 742** (p 0,7636 indo à esquerda, t 11,36); **reaparece depois do 760** em `c 0,75` (t 11,72) |
| F2 | `seq_finta`, `bater()` no 743 ou no 750 | **"fintou"** (p 0,7636 / 0,6364, verde piscando): `caiu_finta` 1; pontos 0 (piso: não havia ponto para perder) |
| F3 | `seq_finta`, `bater()` no 741 | **bloqueio** (p 0,80, um passo antes da finta: vermelho da brecha de 0,40); a finta não acontece (brecha trocada) |
| F4 | `seq_finta`, `bater()` no 825 | **verde** (p 0,7273 no verde novo 0,67–0,83): +2 |
| F6 | `seq_finta`, `bater()` no 825 e no 850 | 825: **verde** (2); 850: p 0,8182 = **bloqueio** −1 → **1 ponto** (troca 2: 1) |
| F7 | `seq_finta`, `bater()` no 825 e no 870 | 825: verde (2); 870: p 0,4545 = **jab** (+1) → 3 pontos |
| F5 | `seq_finta`, `bater()` no 790 | **bloqueio** (p 0,0909: o verde já mudou de lugar) |

### 7.2 Pontos e DIRETO (robô exato: clica no 1º passo com `|p − c| ≤ meio passo`, nunca na piscada; `#i k c resultado marcas pontos`)
| # | Esperado |
|---|---|
| D1 nível 0 | #1 k133 c0,60 verde m1 p2; #2 k193 c0,30 verde m2 p4; #3 k248 c0,70 **carregou** m3 p6; **#4 k298 c0,40 direto m0 p14**; #5 k389 (depois da queda de 1,5 s) … Fim: **98 pontos** (trocas 28 / 32 / 38), 28 verdes, **7 DIRETOS**, 0 fintas, 30 brechas, META, nota 1 |
| D2 nível 5 | #1 k126 … #4 k258 direto p14; fim: 98 pontos (28 / 32 / 38), 28 verdes, 7 DIRETOS, 1 finta (lida), 29 brechas |
| D3 nível 0, `primeira_vez` | #1 k141 … #4 k347 direto; fim: **70 pontos** (20 / 22 / 28), 20 verdes, 5 DIRETOS, 1 finta |
Contas de apoio: `centro_de(u 0, sem anterior)` = 0,22; `(1, sem)` = 0,78; `(0,5, ant 0,60)` = 0,285; `(0, ant 0,60)` = 0,22;
`(0,99, ant 0,60)` = 0,3487; `(0,5, ant 0,30)` = 0,665. Nota: 0 = 0,25; 20 = 0,5086; 40 = 0,7672; 58 = 1.

### 7.3 Sorteio (`sortear(eleg, ultimo, seguidos, warm, u)`; P1–P14 da P2d continuam iguais)
| # | eleg | último | seguidos | warm | u | Esperado |
|---|---|---|---|---|---|---|
| M1 | spar, medida, demo | "" | 0 | não | 0,24 | spar |
| M2 | spar, medida, demo | "" | 0 | não | 0,26 | medida |
| M3 | spar, medida, demo | "" | 0 | não | 0,51 | demo |
| M4 | spar, medida, demo | medida | 1 | não | 0,20 | spar |
| M5 | spar, medida, demo | medida | 1 | não | 0,30 | medida |
| M6 | spar, medida, demo | "" | 0 | sim | 0,00 | demo (AQUECIDO tira os dois) |
| M7 | spar, medida, demo | demo | 2 | sim | 0,30 | **spar** (S8 por vaga) |
| M8 | spar, medida, demo | demo | 2 | sim | 0,70 | **medida** |
| M9 | spar, medida, demo | medida | 2 | não | 0,40 | demo (a vaga de treino saiu 2 vezes) |
| M10 | spar, medida, demo | spar | 1 | não | 0,40 | demo |
Elegibilidade: Boxe → `[spar, medida, demo]`; Muay Thai → `[spar, pads, demo]`; JJ → `[spar, demo]`; sem arte → `[demo]`.

## 8. Teto de 10% (24 jogadores, todos os minigames juntos)
**Como medi:** `SIM_P2E_TETO=1 polimento2e_sim.py teto` roda a mesma corrida da P2c/P2d (8b4 inteira; `todos_max` = nota máxima em todo
minigame, AQUECIDO sempre que pode) com o sorteio de vagas e o Na Medida no Boxe. No simulador o Na Medida é o Choque com o `max_seconds`
dele (mesma conta, mesma META → AQUECIDO), como o Aparador na P2d. Só as 2 combinações do Boxe mudam (as outras 4 têm o sorteio idêntico),
então rodei as duas, 4/s e 3/s, CENTRO 1/0, as 5 variantes, 24 jogadores por linha (saída completa no scratchpad da sessão, `teto_p2e_box.txt`).
**Refeito com o D5 (vermelho −1, `block_s` 0,60), 24 jogadores, as mesmas 40 linhas: saída idêntica linha a linha à de antes**
(`teto_p2e_box_d5.txt`). Esperado: o teto usa a nota máxima, e quem tira a nota máxima não cai no vermelho; a perda só baixa a nota de
quem erra, então o D5 nunca sobe o teto.

**Prova de que é a mesma corrida:** Boxe (as 2 combinações), 4/s, CENTRO 1, 4 jogadores, regra da P2d × regra da P2e: **tabelas idênticas
quadro a quadro** (a vaga que sai é a mesma; o Na Medida no máximo paga igual ao Choque no máximo).

**Resultado** (pior trecho de cada variante):
| Variante | Boxe Mão rápida (4/s C1 / 4/s C0 / 3/s C1 / 3/s C0) | Boxe Contragolpista (idem) | Pior |
|---|---|---|---|
| `so_7a2` (só os minigames do Osmar, nota máxima) | 3,0 / 3,2 / 3,4 / 3,2% | 2,8 / 2,7 / 2,9 / 5,6% | 5,6% (= o da P2c) |
| `so_regiao` (sem minigame) | 3,0 / 3,9 / 3,2 / 3,1% | 2,0 / 2,0 / 1,7 / 2,5% | 3,9% |
| `tudo_max` (minigames + região + Ronda, no máximo) | 4,5 / 5,3 / 4,6 / 4,9% | 5,5 / 4,7 / 4,7 / **6,4%** | **6,4%** (Contragolpista 3/s, CENTRO 0, Nac2) |
| `tudo_piso` | 3,0 / 4,0 / 4,1 / 3,1% | 2,2 / 2,3 / 3,6 / 4,2% | 4,2% |
- **Boxe: pior trecho 6,4%.** As outras 4 combinações não mudam (sorteio idêntico): o pior delas continua o da P2c, **8,4%** (Jiu-jitsu Por
  cima 3/s, CENTRO 1). **Pior trecho de tudo: 8,4% ≤ 10%: cumpre.** Folga de 1,6 ponto para a P2f, a mesma de antes. Nenhum corte necessário;
  se um dia passar, o 1º corte é `medida.reward.max_seconds`, não o AQUECIDO.
- AQUECIDO 1 por luta: é o mesmo `bool` do Choque; bater a meta com ele guardado dá "já guardado" sem bônus (caso de teste igual ao da P2d).

## 9. `foto.gd`: quem ignora todos os convites
**Foto idêntica à main**, sem mudar o `foto.gd`:
- não é do Boxe: o sorteio dá **o mesmo id** da main para todo `u`;
- é do Boxe: muda só o **tipo** do balão (Na Medida em metade das vagas de treino), que vive em `career.training_invite` (o `foto.gd` já apaga);
  a vaga e o `streak` são os mesmos da main;
- o sorteio usa a semente própria; `minigames_played.medida` só aparece depois de jogar.

**Muda de propósito para quem joga (Boxe):**
| O quê | main | P2e |
|---|---|---|
| Convites de treino | todos Choque | metade Choque, metade Na Medida (a mesma quantidade) |
| Treino por partida do jogador médio | Choque do Boxe: 94% → 78% do máximo | Na Medida: 96% → 87% |
| Chance de AQUECIDO do médio | 77% → 37% | 64% → 21% |
| Save | — | `"medida"` em `open/last`, `minigames_played.medida` |
| FAMA, Demonstração, pista do vulto, número de convites | — | **iguais** |

## 10. Pedidos para a arte e para a UI (sem desenhar)
### 10.1 Diretor de Arte / Artista de Personagens (skill `padrao-personagem`)
- **Escala: x2, por regra do estúdio.** A regra (revisão P2d): "uma escala de pixel por tela; plano fechado (x3) só se o verbo pedir
  precisão". Aqui a precisão está **na barra** (HUD, em escala de UI), não no corpo do parceiro: o jogador não mira nada nos personagens.
  E a cena precisa dos **dois corpos inteiros de lado** e do **knockdown** (o parceiro sentado no chão + o Osmar contando ao lado), que em x3
  não cabe em 640×360 sem cortar. Logo: **personagens x2** (as folhas de luta do Boxe ampliadas ×2 inteiro, nearest) e **fundo pintado nativo
  em 320×180 e ampliado ×2**, para tudo ter o mesmo pixel. Nada de recortar o fundo do Choque ou do Aparador.
- **Fundo próprio** `medida_bg`: o **ringuezinho de treino** da academia depois do expediente (lona gasta, duas cordas, um canto com
  balde e toalha, luz de uma lâmpada só), parede lisa atrás das cabeças (para a frase e o PREPARAR lerem limpo). Um fundo só para todos os locais (D3).
  Faixa de baixo (y ≥ ~290 em 640×360) mais escura e lisa: é onde fica a barra.
- **Parceiro** (`spar_partner_box_*`, o sparring do Choque, já existe; x2): guarda (idle), **abre a guarda** (2 quadros, de um lado; a
  pose acompanha `c < 0,5` corpo / `c ≥ 0,5` rosto), **finta** (`spar_partner_box_feint` existe: ombro baixa e volta), recebe no corpo
  (`hit_body`) e no rosto (`hit_head`), **bloqueia e devolve um tapinha** (pose nova, cômica), **ri** (caiu na finta), **knockdown sentado**
  (pose nova: senta de bunda na lona, olhos girando, sem sangue) e **levanta rindo** (2 quadros).
- **Lutador** (5 luvas, camadas e paleta do discípulo, como no Choque; x2): guarda do Boxe, `jab`, `hook`, `body_shot`, `heavy` (DIRETO),
  todos já existem; **bufando** (pose nova: bochecha cheia, ombros caídos, 2 quadros) para o vermelho.
- **Osmar** fora das cordas (roupa de treino de hoje): parado de braços cruzados; **contando** (pose nova: agachado, mão com 1 e 2 dedos,
  2 quadros); "isso!" no DIRETO pode reaproveitar o da P2d.
- **Ícone 16×16 `icon_medida_16`**: luva de boxe com um traço de "tempo" (ponteiro), no molde do `icon_aparador_16`.

### 10.2 Designer UI/UX
- **Tela própria** `ui/tela_medida.gd` no esqueleto das telas de minigame (contagem, SAIR, prêmio em `janela_premio_treino.gd` com `_montar_medida`).
- **Barra:** ~384×20 px (1x, 640×360), centrada, na faixa escura de baixo; verde, amarelo e vermelho com cores bem distintas **e** com
  textura/borda diferente no verde (para quem não distingue cor); ponteiro = traço vertical de 4 px com uma luvinha em cima. O verde piscando
  (finta) alterna verde/branco a cada ~0,09 s. Na contagem e no intervalo a barra e a brecha aparecem **paradas** (a cena ensina antes do texto).
- **HUD:** `medida_round` "TROCA {n}/3" com 3 bolinhas, tempo da troca, `medida_count` "{n} DE {meta}", selo do DIRETO (3 luvinhas ●●○ ao lado
  da barra; acende com "DIRETO CARREGADO"). Nada mais escrito durante o jogo.
- **Frase (`medida_tip`) no centro, em placa**, logo abaixo do PREPARAR (padrão A1 da P2d), desde o começo; some no 1º golpe ou no fim da troca 1;
  nas partidas seguintes só na contagem.
- **Retorno:** verde = "+2" grande sobre o parceiro (nunca sobre o rosto dele: ao lado da cabeça) + nome (`medida_hit_body` / `medida_hit_head`);
  DIRETO = letreiro grande `medida_direto` + tremida + contagem do Osmar em balão (`medida_count_osmar`); jab = "+1" pequeno; vermelho =
  rótulo cinza `medida_block`; finta = rótulo `medida_feint` na hora da piscada e `medida_feinted` se cair.
- **Fila de textos (lição B2 da P2d):** um golpe novo **apaga** os flutuantes do anterior. A queda do DIRETO dura 1,5 s e o letreiro some
  quando a brecha seguinte sai.
- **`ui_align` / `ui_audit` (pasta `tools/ui/audit/`, `estados_p2e.gd`, sem `ignore` novo), capturas tiradas no quadro do contato:**
  `p2e_balao_garagem`, `p2e_balao_academia` (balão do convite `invite_medida` com `icon_medida_16`); `p2e_contagem` (frase em placa + aula parada);
  `p2e_primeira` (1ª vez, ponteiro chegando na aula); `p2e_verde_borda_esq` e `p2e_verde_borda_dir` (**verde perto da borda**: `c` 0,22 e 0,78
  com a largura da troca 1, amarelo encostando na ponta, nada cortado); `p2e_verde_estreito` (nível 5, troca 3, `w` 0,079);
  `p2e_acerto_corpo`, `p2e_acerto_rosto`, `p2e_jab`, `p2e_bloqueio` (bufando); `p2e_finta` (verde piscando) e `p2e_caiu_finta`;
  `p2e_carregado` (3 luvinhas acesas); **`p2e_direto`** (quadro do contato, letreiro) e `p2e_contagem_osmar` (parceiro sentado + balão);
  `p2e_intervalo` ("RESPIRA", troca 2/3); **fim**: `p2e_premio_aquecido`, `p2e_premio_ja`, `p2e_premio_zero`, `p2e_premio_sair`
  (números coerentes: ex. 62 pontos, 19 verdes).

## 11. Textos ([TXT:...] para o Roteirista; sugestão entre aspas)
`[TXT:medida_name]` "NA MEDIDA" · `[TXT:invite_medida]` 3 falas do Osmar ("o parceiro ficou.\nbora uma troca na medida?") ·
`[TXT:medida_tip]` "CLIQUE QUANDO O PONTEIRO ESTIVER NO VERDE." · `[TXT:medida_round]` "TROCA {n}/{t}" · `[TXT:medida_break]` "RESPIRA" ·
`[TXT:medida_count]` "{n} DE {meta}" · `[TXT:medida_hit_body]` "NO CORPO!" · `[TXT:medida_hit_head]` "GANCHO!" · `[TXT:medida_jab]` "JAB" ·
`[TXT:medida_block]` "BLOQUEOU" · `[TXT:medida_feint]` "FINTA!" · `[TXT:medida_feinted]` "CAIU NA FINTA" · `[TXT:medida_charged]` "DIRETO CARREGADO" ·
`[TXT:medida_direto]` "DIRETO!" · `[TXT:medida_count_osmar]` lista de 3 ("um...", "dois...", "tá, tá, levanta.") ·
`[TXT:medida_reward_title]` (+ `_meta`, `_zero`) · `[TXT:medida_result_line]` "{n} PONTOS, {v} NA MEDIDA, {d} DIRETOS".
AQUECIDO e atributos reaproveitam `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr` e a linha de "já guardado". Listas com variação
escolhem por índice determinístico, nunca pelo `_rng_fala`.

## 12. Decisões em aberto (cada uma com a recomendação)
| # | Decisão | Recomendação | Alternativa |
|---|---|---|---|
| D1 | O que o DIRETO vale (a proposta dizia "derrubou = nota máxima") | **+6 pontos (8 no golpe) e 1,5 s de queda, a troca continua.** Nota máxima no 1º knockdown deixaria o minigame resolvido em ~4 golpes (o médio derruba ~4 vezes por partida) | derrubar = nota máxima e fim da partida |
| D2 | Escala | **x2 com fundo próprio pintado em 320×180** (§10.1): o verbo é tempo, não mira; o knockdown precisa de espaço | x3 (plano fechado, como o Aparador): o parceiro sentado e o Osmar não cabem |
| D3 | Rosto e local | **O sparring do Choque e o Osmar em todo local, um figurino, um fundo** (como a P2d) | figurino por local |
| D4 | Meta 58 | **Manter** (com o D5: médio 64% → 21% de AQUECIDO; Choque do Boxe 77% → 37%) | `goal` 55: médio 73% → 32%; `goal` 62: 45% → 11% |
| D5 | Vermelho | **Resolvido (dono, 2026-12-06): perde 1 ponto, piso 0, zera o DIRETO, 0,60 s bufando** (a pausa encurtou para o erro não pesar duas vezes) | — |
| D6 | Barra de vida do parceiro (a proposta citava) | **Não entra**: o "{n} DE {meta}" e o knockdown já contam a história; uma barra a mais no HUD de 640×360 aperta a tela | barra de vida que enche até a meta |
| D7 | Controle | **Clique em qualquer lugar** (fora do SAIR) | também a barra de espaço (acessibilidade; fica para a tela de configurações, como as teclas do Aparador) |
| D8 | "AQUECIDO JÁ GUARDADO" também no Choque (`warm_kept`, retoque citado na revisão da P2d) | **Entrar junto na P2e** se o UI/UX achar barato (só texto na janela de prêmio) | deixar para o próximo polimento |

## 13. Resumo
- **Verbo:** clicar na hora certa. Ponteiro vai e volta (1,10 → 0,88 s de ponta a ponta pelo nível); verde = brecha (largura 0,12–0,22 ×
  nível, ao menos 0,25 longe da anterior), amarelo 0,07 de cada lado, resto vermelho. 3 trocas de 10 s + 1,5 s de intervalo: **35 s**.
- **Pontos:** verde 2, jab 1, vermelho **−1** (piso 0, 0,6 s bufando, zera o DIRETO); 3 verdes seguidos carregam o **DIRETO** (8 pontos, knockdown de 1,5 s com a contagem
  do Osmar). Finta: o verde pisca 0,35 s e muda (20% → 40% das brechas pelo nível; nunca na troca 1; **no máximo 1 na 1ª partida da vida**).
  Meta **58** = AQUECIDO.
- **Critérios:** robô do QA faz **19–23 acertos** na 1ª partida (100% ≥ 10), acerta a aula em 100%, 1º golpe ~2,8 s depois de a tela abrir;
  **quem clica sempre no meio fica em 27% → 26% do prêmio (1–2 pontos) e nunca bate a meta**; afobado 33% → 26%, aleatório 27% → 26%;
  médio: AQUECIDO em **64% → 21%** (meta 58 mantida), nota 96% → 87%.
- **Prêmio e sorteio:** iguais à P2d. Na Medida divide a vaga do Choque com quem é do Boxe; para os outros o sorteio é **idêntico** à main;
  14,9 convites/h. **Save v13** sem campo novo; **foto de quem ignora: idêntica**. **Teto:** Boxe 6,4%, pior geral **8,4%** (o da P2c) com 24 jogadores, tudo junto. Cumpre sem corte.

## 14. Decisões do dono (2026-12-06)
| # | Decisão |
|---|---|
| D1 | DIRETO vale **+6 pontos (8 no golpe)**, a troca continua (recomendado) |
| D2 | Escala **x2**, fundo próprio 320×180 (recomendado) |
| D3 | Mesmo parceiro, Osmar e fundo em todos os locais (recomendado) |
| D4 | Meta **58** (recomendado) |
| D5 | **Vermelho perde 1 ponto** (o dono escolheu a alternativa, não a recomendação). O Designer refaz as contas desta mudança |
| D6 | Sem barra de vida do parceiro (recomendado) |
| D7 | Só clique (recomendado) |
| D8 | "AQUECIDO JÁ GUARDADO" também no Choque, nesta fase (recomendado) |
