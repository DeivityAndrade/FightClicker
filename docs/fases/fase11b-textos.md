# Fase 11b — Textos (Roteirista, 2026-12-17)

Todas as chaves no fim de `data/ui_texts.json`. Grep antes: nenhuma colidia. Contagem = caracteres com espaços e pontuação.
Falas do John: Simples, minúsculas, voz `first_old`. Sem bala, tiro, sangue.

| Chave | Texto | Letras | Limite |
|---|---|---|---|
| `fim_ensinei` | essa eu não te ensinei. | 23 | 26, 1 linha |
| `fim_ensinou` | você ensinou / quem me ensinou. (`\n`) | 12 + 15 (29 em 1 linha) | 29 passa de 26: quebrei em 2 linhas |
| `dojo_john_hover` | JOHN BULLET TREINA AQUI. REVANCHE? | 34 | 36 |
| `final_photo_hover` | {disciple_name} E JOHN BULLET. / ATÉ ONDE CHEGAMOS. VITÓRIAS: {n} (`\n`) | linha 2: 36 com n de 1 dígito | 2 linhas |
| `rematch_title` | REVANCHE | 8 | título |
| `rematch_line` | SEM PRÊMIO. SÓ CONTA NO HISTÓRICO. | 34 | 40 |
| `rematch_count` | VITÓRIAS SOBRE O JOHN: {n} | 26 com n de 1 dígito | 32 |
| `rematch_preview_trained` | ELE TAMBÉM TREINOU. | 19 | 28 |
| `rematch_win_title` | REVANCHE VENCIDA | 16 | título |
| `rematch_win_1` | essa eu já vi. | 14 | 20 |
| `rematch_win_2` | amanhã tem mais. | 16 | 20 |
| `rematch_win_3` | a guarda melhorou. | 18 | 20 |
| `mural_school_title` | ATÉ ONDE CHEGAMOS | 17 | faixa do mural |
| `mural_beat_john` | VENCEU O JOHN | 13 | selo |
| `mural_beat_john_full` | VENCEU JOHN BULLET | 18 | linha extra, se couber |
| `credits_name_1` / `credits_role_1` | DEIVITY ANDRADE / CRIAÇÃO, DIREÇÃO E PRODUÇÃO | 15 / 27 | |
| `credits_name_2` / `credits_role_2` | HENRIQUE CORREA / TESTES | 15 / 6 | |
| `credits_name_3` / `credits_role_3` | MATHEUS CARDOSO / MOVIMENTOS DE PERSONAGEM E TESTES | 15 / 37 | papel longo: 2 linhas se faltar largura |
| `credits_godot` | FEITO COM GODOT ENGINE | 22 | |
| `credits_school` | {school_name} · {n} GERAÇÕES | 14 + nome | nome longo: UI trata |
| `credits_school_one` | {school_name} · 1 GERAÇÃO | 13 + nome | usar com n = 1 |
| `title_until` | ATÉ ONDE CHEGAMOS | 17 | título dos créditos (2x) |
| `credits_thanks` | OBRIGADO POR JOGAR. | 19 | |

## Decisões e avisos
- Nomes de chave: segui os do design (§10) onde existiam (`dojo_john_hover`, `final_photo_hover`, `mural_school_title`, `mural_beat_john`, `rematch_*`); os do storyboard viraram `fim_*`, `credits_name_n/role_n`, `credits_godot`, `credits_school`, `title_until`, `credits_thanks`. `john_room_hover` e `objects.final_photo` do storyboard = `dojo_john_hover` e `final_photo_hover`.
- O "algumas" do Matheus saiu (nome na lista do dono: "movimentos de personagem e testes"); ficou "MOVIMENTOS DE PERSONAGEM E TESTES".
- Hover da foto: caixa alta como o `dojo_sign_hover`; inclui a contagem de vitórias (design) e o nome guardado na foto (`{disciple_name}`).
- `mural_beat_john`: selo curto; a versão "VENCEU JOHN BULLET" fica como `_full` para o UI escolher por largura.
- Falas da revanche não repetem "agora sim." (é do Osmar); usam ver/guarda, como a bíblia pede.
