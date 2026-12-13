# Fase 10c2 — O LENÇOL: relatório do QA

QA, 2026-12-12. Branch `fase-10c2`, commit `f4921897`. Save real do dono: nunca tocado (todas as rodadas com `APPDATA` temporário; md5 do
`save.json`/`save.json.bak`/`opcoes.cfg` igual antes e depois). Scripts de QA novos: `tests/qa_10c2_luta.gd` (luta real do dia, capturas e FPS),
`tests/qa_10c2_noite.gd` (luta real da noite, Visitante), `tests/qa_10c2_extra.gd` (busca de sementes, critérios 7/8/13, bordas),
`tests/qa_10c2_explora.gd`. Evidências em `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\out\`.

## Veredito: NÃO APROVADA ainda (1 bug de alinhamento que reprova o `ui_audit` + 2 bugs menores de clareza). O resto está sólido.

## 1. Rodadas automáticas
| Item | Resultado |
|---|---|
| `tools\run_tests.ps1` | 64 de 65 grupos passam (inclui `test_fase10c2` 76/76, guarda do save real 4/4). **`test_soak_jogo.gd` falhou só sob carga paralela** (parou após 1 episódio, sem mensagem); rodado sozinho: **7/7 PASS**. Anotado como R5 |
| `foto.gd` | md5 **A32227F4EEE11A400DDE65577364ED0C** = a32227f4eee11a400dde65577364ed0c. OK (nada muda sem a arte) |
| `ui_audit --estados todos --estrito` | 1084 estados. `ignore` = 15 (≤ 15, todos com motivo), estrito 0 achados. **PROBLEMAS 1** (B1 abaixo). Estados `f10c2_*`: 23 gerados, sem achado próprio |
| `--cena principal --quit-after` | OK dentro do run_tests |

## 2. Critérios de aceite
| # | Resultado | Evidência |
|---|---|---|
| 1 | OK | foto idêntica; sem Visitante vencido a fileira não ganha cartão (`test_fase10c2`, B2 abaixo) |
| 2 | OK com ressalva | `f10c2_cartao_tres.png`: 3 linhas "JIU-JITSU / MUAY THAI / GATO PRETO". O cartão mostra **"O CAPUZ"** sem o prefixo "ENSINA:" que as outras linhas têm (R1) |
| 3 | OK | `qa_10c2_extra --modo=bordas`: aviso pendente "O CAPUZ APRENDEU UM JEITO" antes; depois de visto = não pendente; salvar e abrir instância nova: não volta, `art_notice` do Esconderijo some. Capturas `f10c2_aviso_unico.png`, `f10c2_premio_aviso.png` |
| 4 | OK | save sem Visitante vencido: `second_art` removida com aviso "Segunda arte salva inválida ('gato_preto'): removida."; save v13 sem os campos novos, `second_art` inteiro (12345) e id inventado carregam sem erro. Cópia do save do dono não foi alterada (usei só leitura do md5) |
| 5 | OK | fileira alinhada com 3 cartões (`ui_audit` sem achado em `f10c2_cartao_*`); escolha é 1 clique |
| 6 | OK | `f10c2_previa.png`: "PLANO B: O LENÇOL" em 1 linha; Soberano/Açougueiro/Magno: testes verdes e 18/18 lutas idênticas |
| 7 | OK | `qa_10c2_extra --modo=c7`: **765 lutas sem plano B, 0 diferentes** (mesma semente, com e sem 2ª arte). Contra adversário sem trava o plano B só entrou no Bento (guarda) |
| 8 | OK com ressalva | `--modo=c8all`, 1.000 lutas novas por ponto: **47 pontos com plano B, média 0,87, pior 7,4**. Visitante (500 sementes na prévia, 6 combinações): todos ≤ 2,7. Único ponto > 5: Bento com atributos 1,0x dele, Boxe Mão Rápida, Agressivo (prévia 63,0%, real 55,6%; é o caso conhecido de "maldição do vencedor", ver R2). Nos pontos do design (Bento ×0,85) dentro de 0,3 |
| 9 | OK | `cap_reg1b/p1_0020_t7.20.png`: 3 pontinhos vermelhos legíveis sem zoom, enchem 1 por golpe (log `acesos=2` → `3`) |
| 10 | OK | voo → coberto = **0,150 s** medido no relógio da luta em 6 panos (4 luta-dia, 2 noite), limite 0,3 s. P (regional, altura 75), M (Bento, 84), G (Visitante, 111). Zero quadro com sprite/sombra dele visível coberto ("NADA DE FORA" = 0). Capturas `cap_reg1b` (7,20 a 8,80), `cap_bento` (4,70 a 5,40), `cap_noite2/p2_*`. Pano cobre tudo e a silhueta sobe para o chão sem pé nem cabeça de fora. Nota: o Bento (84) cai no tamanho **M**, não G como o storyboard previa; na imagem cobre inteiro, não é problema |
| 11 | **FALHOU parcial** | O pano respeita a régua (min. 5,4 s entre avisos nas lutas do dia), **mas**: (a) à noite o Visitante dá **BOING! duas vezes a 0,65 s** (t=0,26 e 0,93, `cap_noite2/p1_0088_t0.95.png`), antes do pano, e a régua de 1,2 s não vale para o BOING (B2); (b) o pano cai com o letreiro "2º ROUND" ainda em tela (`cap_noite2/p2_0217_t5.80.png`: DEBAIXO DO PANO! + 2º ROUND juntos) (B3) |
| 12 | OK | K.O. com o pano em cena (Zé Bigorna, `sem=14`, K.O. em 12,00 com cobertura desde 11,10): pano sai em 11,85–12,00, corpo à vista no golpe e caído no chão em 12,30 e 12,60 (`cap_ko2/p2_0340/0355/0360/0390/0418`); `zz_fim.png` mostra o corpo e a janela VENCEU. Caso K.O. no instante exato da cobertura (`sem=8`, 15,60): nenhum pano aparece, só os pontinhos. Gongo cortando (Bento, `sem=3`): pano sai antes do "2º ROUND" (`cap_bento/p1_0099_t5.30.png`, `p1_0110_t5.40.png`) |
| 13 | OK | `--modo=c13`: onde o plano B entra, o pano cai em **92–100%** (Zé Bigorna, Dr. Mun 1, Bento, 300 lutas por ponto, ×0,7 a ×1,2). Com o jogador ×2 ou mais o plano B nem é escolhido (confere com design §8.4) |
| 14 | PARA O PRODUTOR | pergunta-régua ao dono. Minha leitura: sem texto, a sequência (pontinhos → pano voa do ombro → cobre → afunda → sai) se entende; o aviso DEBAIXO DO PANO! ajuda mas o pano basta |
| 15–19 | NÃO REMEDIDO por mim | números do Designer (simulador). Verifiquei só o critério 8 e o 13 pelo motor real. Critério 19: `test_fase10c2` verde (fator 1 sem minigame) |
| 20 | Produtor | amostra já aprovada pelo dono (consta no design) |
| 21 | OK | run_tests verde exceto o soak sob carga (R5); janelas a 1950,40 |
| 22 | **FALHOU** | 1 problema no `ui_audit` (B1) |
| 23 | OK | textos novos conferidos por leitura (O LENÇOL, O CAPUZ, DEBAIXO DO PANO!): sem nome conhecido |

Casos de borda: sem arte (`f10c2_sem_arte`, sem pontinhos nem camada); arte sem trava = luta igual (c7); James (`study.sheet` presente no JSON, testes verdes); Visitante sem trava (plano B entra, medido no c8all); round com < 0,4 s e último round (`full_no_time`) cobertos pelos casos exatos do `test_fase10c2` e pelo estado `f10c2_cheio_sem_tempo`; 800 lutas do Bento: 0 violações de tempo de cobertura; valores extremos (força 0, 1e-9, 1e12) sem erro. Som: `sfx.pano(false)` na hora do voo (`luta_pano.gd:275`) e `pano(true)` na saída (l.329), `sheet_whoosh.wav` existe e importa; luta com `--audio-driver Dummy` sem erro.

## 3. Bugs
**B1 (média, reprova o `ui_audit`)** — Janela "FIM DA LENDA" do prêmio raro estoura a tela. `OFFSCREEN ... f10c1_premio_raro fora da tela 640x360: [176.0,-1.0 288.0x364.0]` (4 px a mais). Causa provável: a nova linha "O CAPUZ APRENDEU UM JEITO" na `ui/janela_premio_briga.gd`, somada às demais linhas do caso máximo (troféu raro + DESAFIO CUMPRIDO + estilo novo + página rara). Captura: `out\audit\f10c1_premio_raro.png` (título colado no topo, botão VOLTAR a 4 px do rodapé). Reproduzir: `ui_audit --estados f10c1_premio_raro --estrito`. Quem faz: UI/UX.

**B2 (baixa-média)** — Critério 11: o BOING! do Visitante repete a 0,65 s no 1º round (t=0,26 e 0,93; `qa_10c2_noite.gd --f=1.0 --tat=aggressive --sem=2`, log "AVISOS"). O pano respeita a régua de 1,9 s (0,7 de vida + 1,2 de folga), mas o BOING! (`luta_visitante.gd` → `_numero_aviso`) não consulta `_aviso_t`. Hoje só acontece no Visitante, sem o pano em cena; ainda assim o critério pede ≥ 1,2 s "somando BOING!".

**B3 (baixa)** — Pano cai com o letreiro do round na tela: Visitante, `--sem=2`, acerto em 5,40 (2º round começou em 5,33), cobre em 5,70: DEBAIXO DO PANO! aparece em cima do "2º ROUND" (`cap_noite2/p2_0217_t5.80.png`). O storyboard §4 diz que letreiros grandes nunca aparecem com o pano em cena e que o aviso respeita a régua. Só acontece quando o 3º golpe entra nos ~0,9 s do início do round (raro); no dia só vi o gongo cortando (OK).

## 4. FPS com o pano (tarefa extra do Produtor)
Medição: `qa_10c2_luta.gd --fps` (Zé Bigorna, 2 panos, sem `--max-fps`, só `--position 1950,40`, áudio normal; **o `ui_audit` completo rodava ao mesmo tempo no mesmo PC**, então é pior caso):
| Trecho | Quadros | Média | Máximo | Picos > 33 ms |
|---|---|---|---|---|
| antes do pano | 252 | 16,68 ms (60 fps) | 17,0 ms | 0 |
| voo | 24 | 16,69 ms | 16,9 ms | 0 |
| cobertura (socos afundando) | 120 | 16,68 ms | 19,3 ms | 0 |
| saída | 60 | 16,68 ms | 17,0 ms | 0 |
| resto da luta | 699 | 16,76 ms | 43,7 ms | 2 (t=2,45 e t=17,50) |
**Conclusão: a queda de FPS não existe no motor da tela.** Os 3 suspeitos (barramento "Abafado" criado no 1º golpe abafado, 1º carregamento do `sheet_whoosh`, `get_image` em `altura_do_sprite`) custam no máximo +2,6 ms no 1º pano (cobertura máx. 19,3 ms; 60 fps mantidos). Os 2 únicos picos (35,6 ms em t=2,45 e 43,7 ms no fim) estão longe do pano (t=2,45 é antes do pano; t=17,5 é o fechamento da luta).
Sobre os 30 fps das janelas do QA: com `--max-fps 30` (e com `--audio-driver Dummy`) cada quadro dura 33,3 ms e todos os trechos mostram 30 fps; **o dono pode ter tido a impressão de "queda" se viu uma janela do QA/verificador a 30 fps no 2º monitor** (ou se o jogo dele roda com vsync de monitor mais lento). Medi só o pano G da noite por captura (não em FPS): não testei G com FPS livre. Registro como R4.

## 5. Riscos e sugestões
- **R1** Cartão da academia mostra "O CAPUZ" no lugar de "ENSINA: O CAPUZ" (escopo critério 2 e `taught_by`). Conferir se foi decisão por largura.
- **R2** Prévia do Bento (Boxe Mão Rápida, 1,0x, Agressivo) 7,4 pontos otimista (200 sementes, ponto quase vertical da curva). É a "maldição do vencedor" do design §8.5; vale lembrar para o Polimento.
- **R3** Bento cai no pano M (altura 84 ≤ 96), não G: se o Diretor de Arte queria o calombo dos ombros, falta ajustar `size_by_height` ou `sheet_size` (dado).
- **R4** FPS: medir também o pano G (Visitante) sem limite de FPS, se o dono insistir; esperado igual (a camada é a mesma).
- **R5** `test_soak_jogo` parou sob carga paralela (sem mensagem); sozinho 7/7. Provável sensibilidade a carga; não ligado à 10c2.
- **R6** A rodada do harness mostra que lutas com falas de intro (Bento) travam em `_pre == "falas"` quando o balão não aparece (meu preparo com `baloes_escondidos`); não é bug do jogo, só aviso para quem filmar o Bento.
- Sugestão: no critério 11 passar a régua de 1,2 s para o BOING! e para o letreiro de round (B2, B3).

## Reteste (commit 9e294334)
Rodado com `APPDATA` temporário, `--position 1950,40 --max-fps 30`; nada pendente no fim; save real intocado.
| Bug | Resultado | Evidência |
|---|---|---|
| B1 | **CORRIGIDO** | `ui_audit --estados f10c1_premio_raro,f10c2_premio_aviso,f10c2_aviso_unico --estrito`: 3 estados, **0 problemas**, ignore 5. Capturas `out\audit2\f10c1_premio_raro.png` e `f10c2_premio_aviso.png`: janela cabe na tela (título e VOLTAR com folga). Nenhum texto encosta em outro. Ressalva R8: no prêmio raro a linha "O CAPUZ APRENDEU UM JEITO" ficou um pouco mais colada (19 px) nas vizinhas que as outras (22 px); legível, sem tocar |
| B2 | **CORRIGIDO** | `qa_10c2_noite.gd --f=1.0 --tat=aggressive --sem=2`: avisos de texto só em t=0,26 e t=6,34 (antes 0,26, 0,93 e 5,70). Menor intervalo 6,08 s |
| B3 | **CORRIGIDO (texto)** | DEBAIXO DO PANO! agora sai em t=6,34, depois do letreiro (`out\cap_noite3\p2_0273_t6.40.png`); em 5,80 só o "2º ROUND" e o pano (`p2_0213_t5.80.png`), nunca dois textos juntos. Ressalva R7: o próprio pano (imagem) ainda cobre o adversário enquanto o "2º ROUND" está em tela (cobre em 5,70); é só visual e raro |
Regressão do dia (Zé Bigorna, `sem=3`): voo→coberto 0,15–0,17 s, avisos em 7,50 e 12,90, 0 falhas. Veredito do reteste: **aprovado** (R1 aceito, R7/R8 menores).
