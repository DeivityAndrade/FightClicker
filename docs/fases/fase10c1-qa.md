# Fase 10c1 (O Visitante, chefe final da lenda): relatório do QA

QA, 2026-12-11. Branch `fase-10c`, commit `96f921ab`. Critérios: `fase10c1-design.md`, `fase10c1-storyboard.md`, `fase10c1-textos.md`.
Tudo rodou com `APPDATA` temporário (o save real do dono nunca foi aberto), janelas com `--position 1950,40 --max-fps 30`. Nenhum código foi corrigido.
Evidência (capturas e logs): `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\`
(`caps\`, scripts `qa_vis.gd`, `qa_sweep.gd`, `qa_find.gd`, `qa_logic.gd`).

## Veredito
**Quase pronto: o Diretor pode revisar, mas com 2 bugs de gravidade média (B1, B2) para o dono decidir se corrige antes.**
A luta se entende em movimento: quem chegou, quando começa, o K.O. e o resultado pela luz estão claros. Os testes automáticos e o verificador de telas passam.
O que falha é a **fala `vou contar lá em cima.` escondida atrás do letreiro** (B1) e o **final por pontos com texto do beco** (B2).

## 1. Resultado dos comandos
| Comando | Resultado |
|---|---|
| `tools\run_tests.ps1` inteiro | **TODOS OS TESTES PASSARAM**: 65 arquivos `test_*.gd`, 8.827 checagens, 0 falhas; cena torta do verificador reprova como esperado; cena principal 120 quadros sem erro; guarda do save real PASS (`test_fase10c1.gd`: 163/163) |
| cena principal `--quit-after 300` | exit 0, 0 linhas de ERROR |
| `foto.gd` da main (`d2089896`, worktree isolado) e da branch, em sequência | **idênticas** (`cmp` sem diferença, mesmo md5 `a32227f4eee11a400dde65577364ed0c`, 1.032 linhas): o jogo sem o capítulo novo não mudou |
| `ui_audit --estados todos --estrito` | **1.058 estados, 0 problemas**; placar de `ignore` = **15** (meta ≤ 15), todos com motivo. `f10a_luta_w1_aviso` **não oscilou** nesta rodada (1 execução completa); as 35 capturas `f10c1_*` conferidas a olho |
| Varredura do motor (`qa_sweep.gd`, 1.440 lutas: 6 combinações × 4 tamanhos × 3 táticas × 20 sementes, `anotar_eventos` como a tela recebe) | 0 vitórias sem quique ou `boing_ko` antes do K.O.; 0 pares de avisos a menos de 1,2 s (mínimo medido 1,4 s); máscara escorrega 1×/luta; BOING! só no 1º round; no máximo 5 avisos numa luta |
| Saves sujos/antigos (`qa_logic.gd`, 35 itens) | 0 falhas, 0 erro de script (ver §4) |

## 2. Critérios do dono (clareza), vistos em movimento
Quadros a cada 0,25 s (e 0,07–0,1 s nos trechos curtos) de 12 execuções reais pela cena principal (`qa_vis.gd`): 1ª vez e depois, vitória por K.O., por pontos, derrota por K.O. e por pontos, Boxe/JJ/MT.

| Pergunta | Resposta | Evidência |
|---|---|---|
| Dá para entender quem chegou e quando a luta começa? | **OK.** Os postes apagam em onda, os refletores acendem verdes, o disco desce, o círculo se pinta, ele desce a escadinha, acena e o **nome só aparece no fim** (3,9 s na 1ª vez, 1,4 s depois). Em seguida vêm `1º ROUND` e `LUTEM!` de sempre. Ressalva: o HUD dele mostra `???` e nenhum perfil (B3) | `caps\b_lose_first\e1.png`, `c_win_seen\s0.png` |
| Nunca 2 avisos ao mesmo tempo | **OK.** Contador de BOING!/ESCORREGOU! na tela: máximo **1** em todas as 12 execuções; no motor, mínimo 1,4 s entre avisos. (O `ESQUIVOU` e o `COMBO` de sempre continuam existindo; não contam.) | logs `max_avisos_simultaneos=1` |
| O K.O. é inequívoco | **OK com ressalvas** (B4, B5): corpo no chão, rosto verde, máscara voando, `APAGOU!` + `VITÓRIA`, gongo e ~1 s parado antes da cena dele | `aud10c1\f10c1_ko_vitoria.png`, `c_win_seen\ko_crop.png` |
| A luz só volta na vitória | **OK.** Vitória: os postes reacendem de trás para a frente e a janela da Dona Neide é a última (1ª vez) / 2 passos (depois). Derrota por K.O. e por pontos: o bairro, o disco e o círculo **continuam** como estavam | `c_win_seen\s5.png`, `b_lose_first\s4.png`, `j_pontos_lose\q1.png` |
| A entrada longa só na 1ª vez | **OK.** 1ª luta: 3,9 s; depois: 1,4 s. Ver nota em B7 (vale "já lutou", não "já venceu") | logs `vis._modo` |
| O PULAR do K.O. só aos 1,8 s | **PARCIAL.** Ele **não aparece cedo** (clicar rápido durante o K.O. não pula: teste com clique a cada 0,2 s, 2 cliques perdidos, nada pulou). Mas o tempo medido é ~3,3 s depois do impacto, não 1,8 s (B5) | `a_spam`, `k_spam` |
| Entrada pulável | **OK.** O botão aparece com 0,40 s (medido 0,40–0,43 s); clique com 0,47 s pulou direto para o `1º ROUND` | log `spam` |

## 3. Critérios de aceite do design (§15) e pontos pedidos
| Item | Veredito | Evidência |
|---|---|---|
| T1 hidden = jogo de hoje; `foto.gd` idêntica | **OK** | `foto.gd` main × branch idênticas; `test_fase10c1` T1 |
| T2/T3 destrave: Cornélio vencido + 1 campanha | **OK** | `qa_logic.gd`: vencido na campanha 12: campanha 12 = `after_campaigns` (cartão trancado, sem IR); 13, 14 e 20 = aberto; Cornélio não vencido = sem cartão; na academia = aberto, mas sem IR |
| T4/T5/T6 números do simulador, guarda, travas | **OK** | `test_fase10c1` (189 casos exatos, guarda x0,5 só no 1º round, Boxe/Canela sem `opp_block`); varredura: ESCORREGOU! aparece em JJ Por cima (58 de 120 lutas) e MT Clinch (47 de 120) |
| T7 sinais (≥ 95% com quique antes do K.O., 1 aviso por vez) | **OK** | varredura (acima) |
| T8 prévia honesta | **OK** | `test_fase10c1` T8 (500 sementes × 1.000 lutas novas, a ±5 pontos). Na janela: "PRÉVIA DE 500 LUTAS SIMULADAS" (`aud10c1\f10c1_previa.png`) |
| T9 pistas e desafio na prévia | **OK** | sem arte, ×1: Agressivo 36% → 69% → 83% (0/1/2 pistas); janela mostra "PISTA DO CAPIVARÃO 2/2", "A BORRACHA AFROUXA", "CHANCE DO DESAFIO 12%" e "VENÇA COM METADE DA VIDA" (`f10c1_previa_pistas.png`) |
| T10/T11 prêmios e desafio | **OK** | 1ª vitória: ficha, 2 páginas, carimbo FIM DA LENDA, bola chamuscada no lugar 3, título, placar do Brejo no menu (capturas `f10c1_premio_vitoria`, `f10c1_album_*`, `f10c1_esc_trofeu*`, `f10c1_menu_placar` sem problema). Desafio: troféu raro (anel verde), `comic_w4_rare`, estilo `world_disco` (testes) |
| T13 save sujo | **OK** (§4) | |
| T14 gravação única, sair antes do LUTAR | **OK** | fechar na prévia: ficha, lenda, rounds e capuz iguais ao reabrir. Fechar na entrada, no meio da luta e na ida embora: ficha `{won 1, lost 0, clues 0}`, lenda 154, rounds 31 antes e depois, sem duplicar nem perder; `ronda_ativa` vazia |
| T16 a luz conta o resultado | **OK** | ver §2 |
| Vitória por pontos | **FALHOU** (B1, B2); alcançável | ver B2 |
| Textos `world_short_final_anon`, `world_final_preview_n`, `world_pages_new` | **OK**, com B6 | cabem nos lugares (`O DA FANTASIA` no cartão ELE; "2 PÁGINAS NOVAS NO ÁLBUM" no prêmio); a chave `world_short_final_anon` está duplicada no JSON |
| Sons próprios (`visitor`, `boing`, `ufo_hum`...) | **PENDENTE (conhecido)** | a luta reusa `lamp_hum`, `step_1/2`, `whoosh`, `tap_glove`, `ring_clink`; a voz usa o timbre `rival`. Nenhum arquivo `*visitor*`/`*boing*`/`*ufo*` em `assets/sfx` |

## 4. Saves (qa_logic.gd)
- Ficha `night_final` com tipos errados (`"x"`, `[]`, `null`, `[1,2]`, `NAN`, `INF`, 1e30, negativos, `clues` 9): sempre vira dicionário, `clues` 0–2, números não negativos, desafio sem vitória descartado, w3/w2/w1 consertados quando o final vem vencido sem o Cornélio. `world` inteiro como lista/texto/número: vira vazio, sem erro.
- Depois de carregar sujo, `cartoes()`, `album()`, `dossie()`, `resumo()`, `album_capa()`, `capuz_info()` e a camada do menu rodam sem erro.
- Saves antigos (sem a ficha do final, sem `world`, sem `black_cat`): abrem; sem a ficha, o capítulo só aparece conforme o destrave; sem `black_cat`, 0 cartões.

## 5. Bugs
| # | Gravidade | Quem corrige | Bug |
|---|---|---|---|
| **B1** | **Média** | Programador / UI-UX | **A fala do Visitante na 1ª vitória fica escondida atrás do letreiro.** Em `luta_visitante.gd` `_saida_longa` (V1) o balão `vou contar lá em cima.` é aberto com `APAGOU!` + `VITÓRIA` ainda na tela; só a beirada do balão aparece sob a palavra. A derrota do jogador chama `t._apagar_letreiros_do_fim()` antes da fala (linha ~786); a ida embora não. Passos: 1ª vitória por K.O. (ex.: Boxe ×3, semente 3) e olhar 0,5–1,8 s depois do K.O. Evidência: `caps\i_ko_full\bal.png`, `aud10c1\f10c1_saida_balao.png` (o verificador não pega: o balão é `ignore`). Também acontece na vitória por pontos (B2) |
| **B2** | **Média** | Roteirista (texto) + Programador | **Vitória por pontos tem texto errado e é alcançável.** O letreiro é `SAIU TONTO E FUGIU` (`alley_points_win`, o texto do beco, reusado por `briga_beco.gd:948`), mas o Visitante não foge: fica em guarda, depois senta e vai embora. O storyboard pede "letreiro dos pontos da noite + VITÓRIA", ele cansado e a máscara escorregando; aqui ele fica em guarda ~1,5 s antes de a máscara escorregar (só começa na ida embora). **Alcance:** a UI/UX não achou a semente, mas ela existe: no motor, 40 de 972 vitórias (4%; 3% das 1.440 lutas) saem por pontos, quase só perto do calibre (×1,0–1,05) com Defensivo e Contra-ataque; achei `Boxe Mão rápida ×1,00, Defensivo (2ª tática), semente 5` (`qa_find.gd`). Passos: rodar essa semente. Evidência: `caps\h_pontos\p1.png`, `p2.png`, `pc.png`. Sugestão: letreiro próprio (há `world_final_win_line`: "AS LUZES VOLTARAM. O DISCO FOI EMBORA.", ainda sem uso) e, para a derrota por pontos, nada muda (`TEMPO!` + `SAIU MANCANDO` + acena: **OK**, `caps\j_pontos_lose\q1.png`) |
| B3 | Baixa | Programador | **HUD do Visitante sem nome e sem perfil.** O lado dele mostra `???` e nenhum `RESISTENTE`, na 1ª vez e depois de vencer. `tela_luta.gd` `_dados_bandido` só procura em `nights.world.fighters` e o Visitante está fora dessa lista (cai no `return {"name": "???"}`). O storyboard §2.1 diz que o letreiro usa "o nome que o HUD mostra". A prévia mostra o nome certo (`O DA FANTASIA`), então o jogador vê o nome na prévia e o HUD volta a `???`. Evidência: `caps\c_win_seen\crop_hud.png` |
| B4 | Baixa | Programador | **BOING! (texto) pode cair na pancada que dá o K.O.** Em 66 de 932 K.O.s (7%) o aviso nasce no golpe final e fica ~1,7 s na tela durante a câmera lenta, com a barra dele já em 0 e ele ainda de pé (`caps\c_win_seen\ko_crop.png`): lê-se "quicou" no golpe que ganhou a luta. Sugestão: em `anotar_eventos`, não dar `sign_text` ao evento em `t_ko` |
| B5 | Baixa | Programador (ou Diretor de Cutscenes ajustar o storyboard) | **Tempos do K.O. diferentes do storyboard.** Medido (1ª vitória, Boxe ×3): do impacto até `APAGOU!` ~2,0 s (previsto 1,2 s) e até o PULAR ~3,3 s (previsto 1,8 s). `_ja` e `GUARDA_KO` contam o relógio da luta, que corre em câmera lenta no K.O. Não prejudica a clareza (o PULAR nunca aparece cedo), só diverge do número do documento. A ida embora longa dura 4,3 s (0,5 s parado + 3,8 s) e a curta 1,8 s (0,5 + 1,3) |
| B6 | Baixa | Roteirista | **Chave duplicada** `world_short_final_anon` em `data/ui_texts.json` (linhas 1377 e 1379, mesmo valor). O Godot aceita (vale o último), mas é lixo e esconde erro futuro |
| B7 | Info / decisão | Diretor de Jogo | **"Depois da 1ª vez" = depois de qualquer luta.** `visitante.gd` `_antes()` usa `won + lost > 0`: depois de **perder** uma vez a entrada já é a curta (1,4 s), mas o nome ainda é `O HOMEM DA FANTASIA` e a ida embora ainda é a longa. O storyboard escreve "(`_bandido_conhecido()` falso)", que seria "até a 1ª vitória". A regra do dono ("a entrada longa só na 1ª vez") bate com o código; só confirmar |

### Não é bug desta fase, mas foi visto
- **Derrota por K.O. do jogador:** a barra do vulto chega a 0 no K.O. e ele só cai ~3,5 s depois (grogue, `luta.grogue`, comportamento de todas as lutas). Com o disco e o letreiro novos isso pode parecer "travado"; vale o Diretor olhar se quer encurtar (`caps\b_lose_first\s2.png`).
- A luta usa o cinza para "quicou" e branco depois; no `1º ROUND` → `2º ROUND` o jogador de fato vê o número mudar (varredura: 100% das lutas passam do gongo do 1º round).
- Com ESCORREGOU! na tela aparece também o `ESQUIVOU` pequeno de sempre (aviso de outro tipo, existente antes).

## 6. Riscos
1. A fala do Visitante na 1ª vitória (B1) é a única fala dele que o jogador vê ganhando: se não for corrigida, a cena de despedida perde o texto.
2. Com ~3% das lutas terminando em vitória por pontos (B2), um jogador que busca o desafio no calibre vai ver o `SAIU TONTO E FUGIU` com frequência.
3. Os testes automáticos de tela não pegam balão sobre letreiro (o balão é `ignore`): a regra "nada cobre a fala" só é conferida a olho.
4. Sons próprios continuam pendentes; a luta funciona com os reusados.
5. Ida embora longa (4,3 s) é pulável só depois do PULAR (~3,3 s depois do impacto): quem clica rápido assiste o K.O. inteiro; é o que o dono pediu, mas o tempo total até poder sair é maior que o do documento.

## 7. Como reproduzir
- Luta com quadros: `Godot --path <worktree> --position 1950,40 --max-fps 30 --script <scratchpad>\qa_vis.gd -- --m=3 --arte=boxing:1 --semente=3 --seen=0 --won=0 --full --dir=<pasta>` (`--seen=1 --won=1` = 2ª vez; `--tat=1 --m=1.0 --semente=5` = vitória por pontos; `--m=0.9 --tat=1 --semente=29` = derrota por pontos; `--spam`, `--fechar=entrada|luta|saida|previa`).
- Varredura do motor: `qa_sweep.gd` (headless). Busca de sementes: `qa_find.gd -- --arte=boxing:1 --quer=win|lose`.

---

# Reteste (commit `b7d66662`)

QA, 2026-12-11. APPDATA temporário, janelas em `--position 1950,40 --max-fps 30`, nenhum processo meu ficou aberto, nada em segundo plano.

## Comandos
| Comando | Resultado |
|---|---|
| `tools\run_tests.ps1` | **TODOS OS TESTES PASSARAM** (8.885 linhas PASS, 0 FALHOU; guarda do save real PASS) |
| cena principal `--quit-after 300` | 0 linhas de ERROR |
| `foto.gd` main (`d2089896`) e branch, em sequência | **idênticas** (md5 `a32227f4eee11a400dde65577364ed0c`, 1.032 linhas) |
| `ui_audit --estados todos --estrito` | **1.061 estados, 0 problemas**, placar de ignore 15 (meta ≤ 15), 15 com motivo |
| `qa_logic.gd` (saves sujos e antigos) | 35 itens, 0 falhas |
| chave `world_short_final_anon` em `data/ui_texts.json` | 1 ocorrência (B6 resolvido) |

## Correções vistas em movimento (quadros a cada 0,25 s, luta real na cena)
| Bug | Resultado | Evidência |
|---|---|---|
| B1 fala escondida | **OK.** Na 1ª vitória por K.O. o `APAGOU!/VITÓRIA` some antes do balão; "vou contar lá em cima." aparece inteiro, legível, enquanto ele senta, o disco desce e ele sobe a escada. Idem na vitória por pontos | `caps\r_ko\b.png`, `caps\r_pontos\b.png`, `aud10c1b\f10c1_pontos_balao.png` |
| B2 vitória por pontos | **OK.** Mesma semente da falha (Boxe ×1,0, Defensivo, semente 5): `TEMPO!`, a máscara escorrega, ele cansa (agachado) e o letreiro é `ELE DESISTIU / E VOLTOU PRO DISCO`; depois o balão, o disco e a subida. Sem `SAIU TONTO E FUGIU`. A luz volta | `caps\r_pontos\a.png`, `b.png` |
| B3 HUD | **OK.** Barra mostra `O HOMEM DA FANTASIA` e `RESISTENTE` desde o começo da luta | `caps\r_ko\a.png` |
| B4 aviso no golpe do K.O. | **OK.** Semente 3 (o motor ainda marca BOING! em `t_ko` = 4,36 s) não mostra texto nenhum no golpe final: só o agachar, o flash e `APAGOU!` | `caps\r_ko\a.png` (quadros 8 a 10) |
| B5 tempos | **OK.** `APAGOU!` aparece ~1 s depois do golpe e o PULAR do K.O. ~0,8 s depois, ou seja ~1,8 s do impacto, como no storyboard (antes ~3,3 s). Clique rápido antes do PULAR continua sem pular (0 cliques que pularam) | logs `PULAR do K.O. apareceu`, `cliques_no_KO_sem_PULAR=0` |
| B6 chave duplicada | **OK** | ver acima |

Câmera lenta das outras lutas: `tela_luta.gd` só usa 0,45 s se `alvo == 1 and _borracha()` (Visitante); o `else` mantém `_congelar(1.1, 0.3)` (diff de `96f921ab` a `b7d66662`). Não medi uma luta do beco/ringue em movimento: a conferência foi pelo código e pelos testes, que passaram (Cornélio e as 10b incluídas).
Regressões em outras telas: nenhuma (foto idêntica, ui_audit 0).
Continua valendo: 0 quadros com 2 avisos, o PULAR da entrada aos 0,4 s, entrada longa só na 1ª luta, derrota sem mudança.

## Sobras (baixa gravidade, não impedem)
- **B8 (baixa, Programador):** o nome do Visitante só foi corrigido no HUD. O balão da fala ainda mostra o título `???` e o placar do Brejo mostra `0 x 0 ???` (`aud10c1b\f10c1_pontos_balao.png`).
- Por 1 quadro o balão e o fim do fade do `ELE DESISTIU` aparecem juntos (`caps\r_pontos\b.png`, 4º quadro). Cosmético.
- B7 (decisão do Diretor) e sons próprios continuam pendentes.

## Veredito do reteste
**Pronto para o Diretor revisar.** B1 a B6 corrigidos; sobram só B8 e itens já conhecidos, todos de gravidade baixa.

---

# Segundo reteste (commit `cce09fa8`)

QA, 2026-12-11. APPDATA temporário, janelas em `--position 1950,40 --max-fps 30`, nenhum processo meu ficou aberto.

| Item | Resultado | Evidência |
|---|---|---|
| B8 balão do Visitante | **OK.** O balão mostra o título `o homem da fantasia` (em minúsculas, como os outros balões), não mais `???`. (O placar do Brejo no cenário ainda diz `0 x 0 ???`: é arte/placar do campinho, aceitável) | `caps\r3_fim\full\f055_*.png` |
| P4 prêmio abre com FIM DA LENDA | **OK.** A janela abre com o título `FIM DA LENDA`, +4 LENDA, a bola, os prêmios, "AS LUZES VOLTARAM. O DISCO FOI EMBORA." e a fala do Capivarão | `caps\r4_fim\full\f034_t16.50_PREMIO.png` |
| P6 PULAR e a placa BREJO | **OK.** O botão PULAR fica acima da placa: o `BREJO` do canto direito inferior aparece inteiro logo abaixo dele | `caps\r3_fim\full\f055_*.png` |
| P2 câmera lenta das outras lutas continua 1,1 s | **OK, medido.** Luta real do Mundial contra `O HOMEM DA CARTOLA` (`night_w1`, Boxe ×3, K.O.), com o relógio real: `Engine.time_scale` foi a 0,30 em t=5,439 s e voltou a 1,00 em t=6,539 s = **1,10 s**. Na luta do Visitante, na mesma medição: 0,30 em 9,744 s até 1,00 em 10,177 s = 0,43 s (o previsto 0,45 s) | logs `TS t=...` do `qa_vis2.gd`; quadros de 0,25 s em `caps\r2_w1\ko.png`, `ko2.png`, `ko3.png` |

Observações: o `qa_vis2.gd` usa a cena principal real. No K.O. do Cartola o adversário só cai ~6 s depois do impacto (grogue, comportamento antigo do motor, igual ao visto na derrota do jogador na primeira rodada); não é da 10c1.

**Veredito: pronto. B8, P4, P6 e P2 conferidos; nenhum bug novo.**
