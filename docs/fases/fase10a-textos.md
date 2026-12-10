# Fase 10a (chave mundial): textos (Roteirista)

Gravados em `data/ui_texts.json` (bloco depois de `cl_lenda_8`) e `data/dialogos.json` (1 fala + 1 gatilho). `data/ronda.json` não foi tocado: os campos de texto de `nights.world` já apontavam para estes ids. Tela em MAIÚSCULAS; balões em minúsculas, até 26 caracteres por linha, 2 linhas. Nonato: sem relógio e sem "21h" em nenhum texto.

## Vilões
| id | Magno Sumiço (`night_w1`) | Seu Nonato (`night_w2`) |
|---|---|---|
| name / nick / anon | MAGNO SUMIÇO / O MÁGICO DA PONTE / O HOMEM DA CARTOLA | NONATO FERRAZ / O CAMPEÃO DE 1961 / O VELHO DE LUVA DE TIRA |
| `world_occ_w*` (aproximação) | MAGNO, COM O COELHO | NONATO, NA ÚLTIMA FILEIRA |
| rap | O QUE FAZ: JÁ FEZ SUMIR UMA PONTE NA EUROPA. MANIA: NUNCA DEVOLVE O COELHO PRA QUEM PEDE. | O QUE FAZ: FOI CAMPEÃO MUNDIAL SEM TV, SEM JORNAL E SEM FOTO. MANIA: SÓ ACEITA LUTA QUE COMEÇA PONTUAL. |
| entrance (letreiro) | A CARTOLA TREME NO ESCURO / E O COELHO JÁ ESTÁ SENTADO NA BEIRA | UMA LUZ DE GINÁSIO ACENDE NO TELHADO / E AS CADEIRAS VAZIAS APLAUDEM |
| `_line` (entrada) | agora você me vê. / agora você me paga. | tem hora / pra tudo, rapaz. |
| `_win` (vitória dele) | sumi com a sua vitória. / que pena. | vai pra casa, rapaz. / volta pontual. |
| `_lose` (derrota dele) | o truque / era esse. | agora sim / podem fechar o ginásio. |
| headline | O MÁGICO DA PONTE SUMIU DO RINGUE. O COELHO FICOU | O CAMPEÃO DE 1961 FECHOU O GINÁSIO. DE NOVO |
| witness | "O COELHO NÃO PISCOU. O MÁGICO, SIM. O VULTO ESPEROU." - VENDEDOR DE ESPETINHO | "AS CADEIRAS VAZIAS APLAUDIRAM. EU TAMBÉM." - DONA GILDA, DO 4º ANDAR |
| clipping | MÁGICO DA PONTE FICA SEM TRUQUE | CAMPEÃO DE 1961 SAI DE LUVA NA MÃO |
| desafio (`world_ch_w*`) | VENÇA EM ATÉ 2 ROUNDS | VENÇA COM 60% DA VIDA |
| estilo | FAIXA CARTOLA | CALÇÃO 1961 |
| passiva (nome / jeito) | SOME E VOLTA / TODOS OS JEITOS | BRILHO / TODOS NOS 2 PRIMEIROS ROUNDS |
| sinais | SUMIU! | ATRAVESSOU / O BRILHO APAGOU |

Ainda: `opp_passive_adv_*_line`, `reason_opp_adv_*` e `tip_opp_adv_*` (2 dicas cada) para `adv_sumico` e `adv_brilho`.

## Capivarão (`capi_*`)
| id | Fala |
|---|---|
| `capi_first` | oi. eu sou o capivarão. / não me pergunte do zíper. |
| `capi_empty` | tá quieto. / boto a cabeça pra gelar. |
| `capi_unlock` | tem gente de longe / chegando. de mala. |
| `capi_win_1` (Magno) | o homem da cartola foi. / ficou o coelho. |
| `capi_win_2` (Nonato) | esse era dos bons. / trouxe água pra você. |
| `capi_loss` | acontece. / o zíper também falha. |
| `capi_boss_clue` | tem uma luz no céu / que não é de poste. |
| `capi_album` | tem desenho novo / na parede. ficou bonito. |
| `night_w1_clue` (onde) | tem um coelho sentado / na beira. sem convite. |
| `night_w1_clue_1` / `_2` (revanche) | a cartola treme / antes de sumir. // o coelho cruza os braços / quando ele vai sumir. |
| `night_w2_clue` (onde) | a luz acendeu sem lua. / tem aplauso, sem gente. |
| `night_w2_clue_1` / `_2` (revanche) | ele fica de luz só / no começo. depois apaga. // quando o brilho apaga, / é a hora. espera. |
| `capi_name` | CAPIVARÃO |

Mudanças em relação às propostas: `capi_win_1` foi reescrita para o Magno (a do Turista não servia); `capi_album` quebrou a linha (a original tinha 27 colunas); as pistas de revanche são novas; o coelho agora é pequeno e fica sentado na beira do ringue, como o dono aprovou na amostra.

## Páginas de quadrinho
| | Normal / rara | Título | Desenhista | Legenda |
|---|---|---|---|---|
| capa | `comic_world_cover_title` | A LENDA PELO OLHAR DA CIDADE | | |
| w1 | a rara é só imagem (`comic_rare_label`: VERSÃO RARA) | O COELHO NA PLATEIA | DESENHO DO VENDEDOR DE ESPETINHO | TODO MUNDO FALA DO COELHO. / O VULTO É A SOMBRA ATRÁS. |
| w2 | idem | O GINÁSIO QUE NINGUÉM MOSTRA NO MAPA | DESENHO DE DONA GILDA, 4º ANDAR | NÃO TEM NO MAPA, MAS TEM CADEIRA. / EU IA LÁ COM O MEU PAI. |

Álbum: `comic_album_title` ÁLBUM DO ESCONDERIJO; página que falta: `comic_locked` ???.

## Cartões e telas
`world_name` CHAVE MUNDIAL; `world_sub`; `world_open` TEM GENTE DE LONGE NA CIDADE. A CHAVE ESPERA; `world_city_only` SÓ NO COMPLEXO E NO TEMPLO; `world_lock_belt` PRECISA DO CINTURÃO MUNDIAL; `world_lock_ringue` VENÇA O {nome} NO RINGUE; `world_lock_legend` PRECISA DE {n} DE LENDA; `world_champ_hidden` (cartão "???"); `world_key_step` DEGRAU {n} DE 3; `world_win_title/line/line_final`; `world_lose_sub`; `world_ch_come_back`; `world_clue_line` PISTA DO CAPIVARÃO: {n}/2; `world_clue_new`; `world_dossier_clue`; efeitos na prévia `night_w1_clue_effect` A CARTOLA TREME ANTES e `night_w2_clue_effect` O BRILHO FALHA. Arena: `arena_noite_mundial_name/_sub` = CIRCO LUA TORTA / A LONA FECHOU E O PICADEIRO VIROU RINGUE. O TRAPÉZIO PAROU E O COELHO GUARDOU LUGAR. (escolha do dono).

## Osmar (`dialogos.json`)
`cl_ginasio_rua9`: "tinha um velho que lutava / no ginásio da rua 9." Gatilho novo `world_key_opened` (prioridade 9, defer true) e condição `milestone_present: ["world_key_opened"]`. **O Programador precisa disparar esse gatilho e gravar esse marco** quando a chave abrir; sem isso a fala fica quieta. Sem confirmar nada sobre o John nem o vulto.
