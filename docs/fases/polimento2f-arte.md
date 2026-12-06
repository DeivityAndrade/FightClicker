# Polimento 2f — Arte da PEGADA (para o UI/UX e o Programador)

Diretor de Arte, 2026-12-06. Placeholder em pixel art **gerado por código**: um sprite por arquivo, tamanhos padronizados, fácil de trocar.
Tudo já está no `assets/sprites/manifest.json` e o contrato da tela está em `minigame_layout.pegada`.
Decisões do dono seguidas (§14): **x2 com tatame próprio 320×180**; **um parceiro, um fundo e um figurino em todo local**.

## Regra da tela: TUDO x2
- Fundo `pegada_bg` pintado em **320x180 nativo**, desenhado **x2** (nearest) = 640x360.
- **Pares** (lutador + parceiro): folhas **176x100**, pivô **(88,94)** = o chão no meio da dupla, desenhadas **x2**.
  O parceiro e o lutador **tocam sempre o mesmo par e o mesmo quadro**: onde o parceiro passa na frente (as pernas dele na
  guarda, o tronco dele na montada, o braço dele na chave), a folha do lutador tem um **buraco** com o contorno do lutador em volta
  (o mesmo truque do boneco do P1a). Assim a luva e a paleta do discípulo nunca multiplicam o parceiro.
- **Ordem de desenho:** `pegada_bg` → Osmar → `spar_partner_jj_pegada_<acao>` → `fight_player_pegada_<acao>…` (mesmo quadro) → fx → HUD/barra.
- **Pés na tela (1x):** par **(248, 296)** (canto do quadro **(72, 108)**), Osmar **(72, 284)** (canto **(-40, 88)**; o quadro dele
  sai da tela à esquerda, só pixels vazios).
- **Faixa lisa da barra:** x ≥ **472** (parede d1 e tatame b0 chapados, sem emenda). Sugestão (`minigame_layout.pegada.bar`):
  corda em `[544, 64, 24, 240]`, útil de y 300 (0, pé) a 68 (1, topo); barra da posição fina em `[580, 64, 6, 240]`.
- **Parede lisa para PREPARAR e a frase:** `[128, 40, 320, 124]` (tela). Topo da cabeça mais alta da dupla ~y **180** (lutador
  ajoelhado/montado, parceiro por cima no raspado, punho dele no TEMPO); Osmar ~y 160, mas em x < 110 (fora da parede do texto).
  **Placa da frase acima de y 170.**
- A lâmpada fica em x 244, y 0–26.

## Pares (lutador `fight_player_pegada_<acao>[_glove_lN]_disc[_layered]` + parceiro `spar_partner_jj_pegada_<acao>`)

| acao | Quadros | fps / loop | Contato (`contact_frames`) | Tempo (bate com o design) | Lutador | Parceiro |
|---|---|---|---|---|---|---|
| `guard` | 2 | 2,5, loop | — | parado | Por cima, na guarda dele (posição 0), respira | Guarda fechada por baixo, segura os punhos |
| `pass` | 3 | 6, sem loop | **2** (`contact_point` 30,−20) | 3/6 = **0,5 s = `pass_s`** | Passou a guarda → cem quilos | Pernas abrem e caem de lado |
| `side` | 2 | 2,5, loop | — | parado | Cem quilos (posição 1), respira | De costas, empurrando o quadril |
| `mount` | 3 | 6, sem loop | **2** (20,−14) | **0,5 s = `pass_s`** | Montou | Pernas esticam, braços na frente |
| `mounted` | 2 | 2,5, loop | — | parado | Montada (posição 2), respira | Montado por baixo, braços empurrando |
| `finish` | 3 | 6, sem loop | **2** (35,−34) | 0,5 s | Finalizou → chave de braço | Braço esticado entre as luvas |
| `tap` | 3 | 9, loop, **`loop_count` 3** | **2** em cada volta (61,−2) | 3 x 1/3 s = **1,0 s**; finish + tap = **1,5 s = `break_s`** | Chave segurando (aperta 1 px no 2) | **Bate 3 vezes** no tatame com a mão livre; o 3º contato da 3ª volta = finalização |
| `swept` | 2 | 5, sem loop, **`hold_last` 0,8** | **1** (−14,−6) | quadro 0 por 0,2 s, segura o 1 até **0,8 s = `sweep_s`** | Raspado: rola, depois de costas, pernas para o alto, cara de "ué" | Raspou: vira por cima, ajoelhado na guarda dele, rindo |
| `time` | 2 | 3, loop | — | intervalo | Sentado, mão na nuca, cansado | Sentado, braço no ar, rindo |
| `getup` | 3 | 6, sem loop | — | 0,5 s; o quadro 2 = `guard[0]` | Solta a chave e volta à guarda | Levanta o tronco e puxa para a guarda |

`contact_point` é relativo ao pivô do par, em pixels nativos: **tela = pair_feet + contact_point × 2**.
**O ritmo vem do manifest** (`fps`, `contact_frames`, `hold_last`, `loop_count`); a tela nunca usa constante (lição da P2e).

### Sequência (`minigame_layout.pegada.sequence`)
- Contagem/aula: `guard`. Parado: `guard` / `side` / `mounted`.
- Subiu: 0→1 `pass` (depois `side`); 1→2 `mount` (depois `mounted`); finalização `finish` → `tap` ×3 (no intervalo) → `getup`.
- Raspou: `swept` (segura o quadro 1 até 0,8 s) → corte para o parado da posição de baixo.
- Tempo: `time` em loop no intervalo → corte para `guard` na rodada seguinte.

Variações do lutador (iguais às do Choque do JJ): **5 luvas** (`""`, `_glove_l1`…`_glove_l4`), plano (`_disc`) e **em camadas**
(`_disc_layered`: corpo, regata/camiseta, meião, símbolo, 4 cortes, faixa, máscara; cores-chave da `disciple_palette`).
Ids sem sufixo em `minigame_layout.pegada.pairs`: o jogo acrescenta a luva e `_disc` / `_disc_layered`, como no Choque.

## Outros arquivos

| id (manifest) | Arquivo | Quadro | Quadros | fps / loop | Uso |
|---|---|---|---|---|---|
| `pegada_bg` | `assets/sprites/minigame/pegada_bg.png` | 320x180 | 1 | — | Tatame depois da aula: placas de EVA azul/verde com emenda e encaixe, reboco com barrado verde, faixa de quimono no gancho, garrafa d'água, uma lâmpada. Sombras da dupla e do Osmar já pintadas |
| `pegada_osmar_idle` | `minigame/pegada_osmar_idle.png` | 112x104, pivô (56,98) | 2 | 2, loop | Osmar **de joelhos**, de juiz, mão espalmada no tatame, olhando a dupla (virado à **direita**) |
| `pegada_osmar_isso` | `minigame/pegada_osmar_isso.png` | 112x104 | 3 | 8 | "isso! bateu." na finalização: soco no ar, de joelhos. `head_anchor` = saída do balão |
| `pegada_bar_track` | `minigame/pegada_bar_track.png` | 12x120 | 1 | — | A barra = **faixa preta de quimono** pendurada (costura clara, ponta vermelha). x2 = 24x240 |
| `pegada_bar_band` | `minigame/pegada_bar_band.png` | 16x40, pivô (8,20) | 2 | — | A sua faixa = **faixa branca enrolada na corda**, o **nó** em cima e **duas pontas** caindo (B1: não é mais um cartão; o nó antigo parecia caveira). 0 solta, 1 **ENCAIXOU** (contorno de fora aceso). **9-slice** `[0,7,0,7]` (esq, cima, dir, baixo): esticar só o meio até band_h |
| `pegada_bar_sleeve` | `minigame/pegada_bar_sleeve.png` | 14x12, pivô (7,5) | 2 | — | O encaixe = **manga azul** do quimono dele (punho branco, trama). 0 normal, 1 brilho |
| `icon_pegada_16` | `assets/sprites/ui/icon_pegada_16.png` | 16x16 | 1 | — | Punho segurando a ponta de uma faixa branca (molde do `icon_aparador_16`) |

Faixa (branca, com nó) × manga (azul, com trama): **cor e textura** diferentes (daltonismo). Nada de peixe, anzol ou boia.
A faixa é branca porque o jogo ainda não tem graduação; se um dia tiver, trocar `white`/`cream` do nó pela cor da faixa.

## Como gerar de novo
`python tools/art/poses_p2f.py`, depois `make_arte_polimento2f.gd` (headless, pasta temporária com `project.godot` vazio; `--rapido`
gera só a prévia dos pares) e `python tools/art/manifest_p2f.py <out>` (comandos no topo do `make_arte_polimento2f.gd`), e
`godot --headless --path . --import`. As poses são dados (`tools/art/golpes_p2f.json`): lutador = posições do `fighter_jj_ground`
do P1a convertidas para a escala da luta (×1,23); parceiro = o do Choque do JJ (corpo de `make_sprites_fase7a2.gd`), deitado.
Rosto novo do lutador "ue" **acrescentado** em `tools/art/personagem_lib.gd` (FACES_SIDE); nenhum rosto existente mudou.

## Prévia
- `docs/arte/mockups/polimento2f_prancha.png` — 6 cenas x2 com uma barra montada com as peças, todos os pares quadro a quadro,
  as 5 luvas, o Osmar, as peças da barra e o ícone.
- `docs/arte/mockups/polimento2f_cena.png` — a cena da contagem/aula em 640x360.

## Limites (placeholder)
Um pixel artist humano melhoraria: o entrelaçado das pernas na guarda fechada (lê como "pernas em volta", mas os pés cruzados
nas costas são só sugeridos), a chave de braço (em perfil o lutador fica reclinado sobre o parceiro; o braço esticado entre as luvas
é o que conta a história), o quadro de rolagem do raspado (transição de 0,2 s, propositalmente bagunçado), as caretas (2–4 px)
e a luz da lâmpada (elipses chapadas).
