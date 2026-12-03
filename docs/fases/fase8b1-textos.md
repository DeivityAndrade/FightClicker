# Fase 8b1 - textos (Roteirista)

Conferência da §11.3 do design contra `data/`: quase tudo já estava gravado. Este registro diz onde cada coisa mora.

## Onde está
| Grupo | Onde | Chaves |
|---|---|---|
| Nomes, apelidos, entrada e falas de luta | `data/league_national.json` | `opp_nac_1` Teodoro Lince, `opp_nac_2` Orlando Jequitibá, `opp_james_nac` James Blindado, `opp_nac_champ` Aurélio Soberano (`name`, `description`, `entry`, `wins_line`, `loses_line`) |
| Liga e arena | `data/ui_texts.json` | `league_national_name`, `league_national_next`, `league_national_invite_title`, `league_national_invite_line`, `arena_nacional_name` |
| Passivas | `ui_texts.json` | `opp_passive_adv_{cold_read,oak_leg,champion,blindado_study}_{name,line,jeito}`, `opp_passive_studied`, `opp_passive_studied_other`, `opp_passive_half` |
| Sinais de luta | `ui_texts.json` | `fight_opp_block_counter` LEU O CONTRA, `fight_opp_block_spin` PERNA DE PAU, `fight_opp_block_sub` SAIU DA CHAVE |
| Motivo e dica | `ui_texts.json` | `reason_opp_adv_*` e `tip_opp_adv_*` das 4 passivas |
| Cinturão | `ui_texts.json` | `belt_national_{title,line,unlock,soon,lost,label}` (`unlock` = COMPLEXO DE ELITE LIBERADO) |
| James preparado | `data/dialogos.json` | `rival_jn_intro_{first,studied,changed}_1..2`, `rival_jn_after_{win,lose}_{first,many}_1` |
| Osmar | `data/dialogos.json` | `cl_liga_nacional`, `cl_cinturao_nacional` |

## Escrito agora
- `national_poster_hover` (ui_texts.json): "CONVITE: LIGA NACIONAL. TEM TELÃO E TUDO" - hover do cartaz da liga no centro (ecoa a fala do Osmar).

## Arte (`tools/art/make_arte_fase8b1.gd`, textos pintados)
- Mantidos: TXT_LEAGUE "LIGA NACIONAL", TXT_ARENA "ARENA NACIONAL" (versão curta de `arena_nacional_name`, que na UI é o nome longo), TXT_TV "TV NACIONAL".
- Sinais TXT_COLD_READ / TXT_OAK_LEG / TXT_SUB_ESCAPE batem letra por letra com `fight_opp_block_counter|spin|sub`.
- Trocado: TXT_SPONSOR "SONO BOM COLCHÕES" -> "COLCHÕES SONECA" (inventado, 15 letras, menor que o anterior).
- Para a arte sair com o texto novo, rodar o script de novo (feito pelo Diretor de Arte/Programador, não por mim).

## Observação
`belt_national_soon` ("A MUDANÇA CHEGA NA PRÓXIMA VERSÃO") fala de versão do jogo; vale reescrever quando o Complexo de Elite existir.
