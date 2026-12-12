# QA 10c1-sons (branch fase-10c1-sons, commit abd5a7d1)

Veredito: **APROVADO COM 1 BUG MEDIO (B1)**. O B1 já existia na main (a escadinha), mas o som novo o torna bem audível; vale corrigir antes de fechar.

## 1. Testes automáticos
- `tools/run_tests.ps1`: tudo passou, exceto `test_fase6a.gd` uma vez ("90 s depois: prioridade alta", teste de tempo) rodado junto com 2 janelas do verificador (carga alta). Rodado sozinho 2 vezes: **239/239 PASS**. É instabilidade de tempo sob carga, não relacionada aos sons. `test_fase10c1.gd` (com o novo `_teste_sons`) passou; o guarda do save real passou.
- `tools/refatoracao/foto.gd` (md5 a32227f4...): **não rodei** (sessão interrompida). Pendente; o diff não mexe em estado do jogo, só em ui/ e dados de voz/texto.

## 2. Arquivos de som
- 61 `.wav` antigos vs `origin/main`: **0 diferentes** (md5 idêntico).
- 13 novos (22050 Hz, mono, 16 bits), todos com duração > 0, sem clipping (0 amostras no teto):

| som | dur | pico | RMS |
|---|---|---|---|
| boing | 0,30 | 0,78 | 0,20 |
| voice_visitor_a/e/i/o/u | 0,06 | 0,68 | 0,40-0,45 |
| ufo_hum | 0,70 | 0,54 | 0,16 |
| ufo_beam | 0,50 | 0,54 | 0,19 |
| relay_tuc | 0,08 | 0,68 | 0,14 |
| ladder_clank | 0,30 | 0,59 | 0,08 |
| rubber_step | 0,10 | 0,49 | 0,14 |
| mask_fwip | 0,18 | 0,49 | 0,13 |
| cymbal_short | 0,35 | 0,49 | 0,06 |

Risco R1: a voz do Visitante tem RMS ~0,43 contra ~0,12 da voz do rival (onda quadrada), com o mesmo volume -8 dB: tende a soar bem mais alta que as outras vozes. Conferir de ouvido.

## 3. Sons nos momentos certos (instrumentado)
Script `tests/qa_10c1_sons.gd` (herda o ui_audit e registra cada início de som de qualquer AudioStreamPlayer). Resultado nos estados da luta real:
- Entrada: 7 `relay_tuc` (volume sobe -10 a -5), `lamp_hum` (refletor, antigo), `ufo_hum`, `ufo_beam` (círculo), `ladder_clank` (escada), 2 `rubber_step`, `cymbal_short` no nome, depois `bell_start`.
- Luta: `boing` junto do `punch` mais leve; com aviso "BOING!" -4 dB, sem aviso -10 dB; `mask_fwip` no escorregão e na máscara voando. O acerto que quica não toca hit_heavy/punch_crit.
- Fim: `voice_visitor_*` nas falas (só voz do Visitante), `ufo_hum`, `rubber_step` ao subir, `relay_tuc` na volta das luzes, `ring_clink` da janela da Neide (antigo, mantido).
- Outras lutas (beco, Cornélio, James, luta normal): **nenhum** `boing/ufo/relay/ladder/rubber/mask_fwip/cymbal_short/voice_visitor` fora dos estados do Visitante; só os sons de antes (punch, crowd, voice_rival etc.). Por código: `quica_borracha` exige `_borracha()` (só vale na luta do Visitante); `boing()` só é chamado em `luta_visitante.quica`.
- `timbre_fala`: teste direto do Balão (`tests/qa_10c1_balao.gd`): sem timbre = rival; com timbre = visitor; depois de zerar = rival; speaker coach = coach. Não vaza (zerado logo depois do `mostrar`, e `_montar` recalcula a cada fala).
- Limitação: a ordem dos estados do ui_audit pôs o Visitante por último, então não testei "fala do Visitante e logo depois fala de rival" no mesmo processo; o teste direto do Balão cobre isso.

## 4. Alinhamento (alinhamento-ui)
- `--estados todos --estrito` completo foi **interrompido** pela queda da sessão (ia na fase 10b; até ali, sem nenhum problema impresso). Reexecutei os estados de 10b e 10c1 (os da luta do Visitante e prêmios): `ESTADOS 66 | PROBLEMAS 0`, estrito 0 achados, `PLACAR IGNORE: total 7 (meta <= 15)`. Outra rodada (18 estados do Visitante) também 0.
- Mudança de UI deste commit é só o texto do prêmio; o resto é áudio. Não rodei de novo os estados antigos (1ª a 9ª fase) por tempo: risco baixo.
- Captura `f10c1_premio_vitoria`: janela "FIM DA LENDA", linha "O GATO PRETO DORMIU. A BOLA VOLTOU." centralizada, cabe na janela, sem corte, 0 sobreposição. OK.

## Bugs
**B1 (média) - a escadinha "clanqueia" a cada quadro na ida embora longa do Visitante.**
Em `ui/luta_visitante.gd`, `_saida_longa` chama `_set_escada` em dois lugares por quadro: linha 706 `_set_escada(1 if s < 1.15 else 2)` (vale para todo `s >= 1.05`) e linha 725 `_set_escada(1 if s < 2.3 else (0 if s < 2.4 else -1))` (para `s >= 2.2`). A partir de `s >= 2.2` os dois alternam o valor, `_muda` vê mudança em todo quadro e toca `ladder_clank` ~30 vezes por segundo até o fim da saída (medido: 216 toques nos 4 estados de ida embora; ex.: 30 a 33 s no log). Também deve piscar a escadinha (visible/quadro alternando). Reproduzir: `--script res://tests/qa_10c1_sons.gd -- --estados f10c1_saida_balao --log <arq>` e contar `ladder_clank`. Já existia na main (com `metal_bump`), mas agora o som é bem marcante. Correção sugerida: o ramo da linha 706 só deve valer para `s < 2.2`.

**Observações (sem bug):** `lamp_hum`, `whoosh` (senta, puxado) e `ring_clink` (Neide) continuam antigos de propósito; confirmar se o Diretor quer sons novos ali.

## Riscos
R1 voz do Visitante mais alta (acima). R2 teste `test_fase6a` instável sob carga. R3 foto.gd não conferido nesta rodada.

Arquivos de QA criados: `tests/qa_10c1_sons.gd`, `tests/qa_10c1_balao.gd`. Nada de scripts/, scenes/, ui/, data/ foi alterado. Nenhum Godot meu ficou aberto.
