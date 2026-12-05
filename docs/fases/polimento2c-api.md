# Polimento 2c: API da Demonstração na praça e do sorteio dos convites (Programador -> UI/UX)

Tudo em `GameState.x()`. Vale tudo da 7a2 (balão, `convite_ir`, `treino_jogo`, `treino_concluir`, `treino_voltar`); muda o que vem depois do IR
quando o tipo é `"demo"`. Design: `polimento2c-design.md`; textos: `polimento2c-textos.md`; lógica: `scripts/minigame_demo.gd` (`DemoLogica`).
A Panfletagem saiu: não existe mais `"flyers"`, `PanfletoLogica`, `minigames.flyers` nem `treino_fora == "flyers"`.

## Convite
- `convite_visivel()` / sinal `convite_mudou(tipo)` / `convite_info().kind` agora são `"spar"` | `"demo"`. O texto do balão é a lista `invite_demo`
  (escolha por `open_since % n`, como o `invite_spar`). O botão continua `invite_go`. O ícone a pôr no balão: `icon_demo_16` (Choque: `icon_spar_16`).
- O tipo é sorteado quando o balão abre (relógio igual ao da 7a2). A UI só lê; não sorteia.
- `convite_ir()` -> `{kind "demo", art, level (0-5), variant "demo", countdown_s 2, duration_s 30, first_time (bool: 1ª partida da vida, 25% mais lenta),
  rumor_text, rumor_crowd}`. `rumor_crowd` true + `rumor_text` não vazio = esta é a partida da pista: mostrar o balão do Osmar com `rumor_text`
  (`black_cat_rumor_demo`) na abertura e pôr o **vulto de capuz no fundo do público** a partida inteira, com a legenda `black_cat_crowd_tag`.
  O marco `black_cat_rumor_heard` já foi gravado no IR. Nas outras partidas os dois vêm vazios/falsos.
- Estado: `treino_fora == "demo"` durante a partida (sinal `treino_fora_mudou("demo")`). `fluxo.gd` ainda abre `TelaPanfleto` para qualquer tipo
  diferente de `"spar"`: **TODO do UI/UX** trocar por `TelaDemo` (`ui/tela_demo.gd`).

## Durante a partida: `treino_jogo()` devolve `DemoLogica`
Quem faz o tempo passar é o tick do GameState (a UI NÃO chama `passo`). A tela só manda duas entradas e lê.
- Entradas: `apertar()` (botão do mouse ou espaço apertado) e `soltar()` (solto). Apertar durante a pausa do golpe vale: ao fim da pausa ele começa a
  carregar sozinho. `sair()` = botão SAIR (vale também na contagem).
- `estado()` -> `{fase "contagem"|"jogando"|"fim", contagem (s que faltam), tempo, restante, estado "pronto"|"carregando"|"golpe", p (ponteiro 0..1),
  z0, z1 (faixa verde 0..1 da barra), fill (s para o ponteiro ir de 0 a 1 nesta tentativa), acertos, erros, cedo, tarde, meta (11), nivel,
  pilha {material "plank"|"tile"|"brick", count 1..3} (a que está para quebrar), proxima_pilha (a seguinte, para a faixa "AGORA, TELHA."),
  quebrada ({} sem acerto; senão a pilha que o último acerto quebrou), primeira_tabua (acertos == 0), segurando, primeira_vez}`.
  A faixa muda a cada tentativa (só vale a lida quando `estado == "pronto"` ou depois); transição de 0,2 s é da tela.
- `pegar_eventos()` (esvazia) -> `"acerto"` | `"cedo"` | `"tarde"` | `"fim"`. Acerto: número/rótulo `demo_hit_<material>` (use `quebrada.material`),
  fala `demo_cheer_<material>`; mudou o material da `pilha`: faixa `demo_next_tile` / `demo_next_brick`. Cedo: `demo_miss_early`. Tarde: `demo_miss_late`
  (se a pilha era tijolo: `demo_miss_brick`). Erro: `demo_boo`. Listas escolhem por índice determinístico (acertos/erros % n), nunca por `_rng_fala`.
- Contador na tela: `demo_count` ("{n} DE {goal}" com `acertos` e `meta`); tempo: `mini_time`; frase da contagem: `demo_tip`; ao segurar: `demo_hold`.
- Erro não custa ponto nem dor; só a pausa de 1,2 s (`miss_s`; acerto: 1,0 s `hit_s`). Carregando quando o tempo acaba = tentativa não conta.

## Fim ou SAIR
`treino_concluir()` (idempotente) aplica a FAMA, soma +1 em `permanent.minigames_played.demo`, salva e devolve:
`{kind "demo", acertos, erros, cedo, tarde, nota (0,25..1), saiu, pilha_max ({material, count} da maior pilha quebrada; {} sem acerto),
titulo ("zero" = nenhum quebrado | "brick" = chegou ao tijolo (>= 7) | ""), meta, fama (+N), treino 0, atributos {}, venceu false, aquecido false,
aquecido_ja false, sem_luta false}`.
Título da janela: `demo_reward_title_zero` / `_brick` / `demo_reward_title`; linhas: `demo_result_line` ({n} = acertos), `demo_reward_fame`, nota
`demo_reward_note` (ou `demo_reward_note_zero`). `treino_voltar()` devolve a sala. FAMA: `max(1, arredonda(max(5, 0,25 x FAMA do próximo adversário, até o Kid) x nota))`,
`nota = 0,25 + 0,75 x min(1, acertos / 11)`; entra em `fama` na hora (sinais `fama_mudou`, `escada_mudou`, `economia_mudou`).

## Para o sorteio e a P2d (função pública)
- `convite_sortear(eleg, ultimo, seguidos, warm, u) -> String` (regra pura) e `convite_semente(campanha, oferecidos) -> int`; `partidas_jogadas(kind) -> int`.
- Dados: `minigames.draw` (`last_mult`, `max_repeat`, `warm_excludes`, `seed_a/b/c`, `kinds {id: {weight, gives_warm}}`, na ordem do arquivo) e
  `invite.kinds`. Minigame novo (P2d): põe-se o id em `invite.kinds` e `invite.draw.kinds` e o bloco em `TreinoFora._bloco_do(kind)`.

## Save (continua v13; só campos opcionais)
- `career.training_invite`: `open`/`last` agora `"" | "spar" | "demo"` (`"flyers"` de saves antigos vira `"demo"`); novos `streak` (0..max_repeat; ausente = 1 com
  `last`, senão 0) e `offered` (convites oferecidos nesta campanha, semente do sorteio; ausente = 0).
- `permanent.minigames_played` `{id: n}`: só existe depois da 1ª partida; chave fora de `invite.kinds` é descartada, valor ruim = 0.
- Panfletagem a meio no save antigo: abre na sala, sem prêmio (como antes). Nível do minigame = índice da escada (nada a migrar). A FAMA e o marco da pista ficam onde estavam.

## Textos (ui_texts.json)
`demo_name`, `invite_demo`, `demo_tip`, `demo_hold`, `demo_hit_*`, `demo_cheer_*`, `demo_next_*`, `demo_miss_early|late|brick`, `demo_boo`, `demo_count`,
`demo_reward_title(+_zero,_brick)`, `demo_result_line`, `demo_reward_fame`, `demo_reward_note(+_zero)`, `black_cat_rumor_demo`, `black_cat_crowd_tag`.
Saíram: `flyers_*`, `invite_flyers`, `black_cat_rumor`.
