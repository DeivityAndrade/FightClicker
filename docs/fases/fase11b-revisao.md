# Fase 11b — Revisão do Diretor (o fim) e fechamento da Fase 11

Diretor de Jogo, 2026-12-17. Worktree `fase-11`, até `8164d86a`.
Base: `fase11-escopo.md` (critérios 9–15), `fase11b-design.md`, `fase11b-storyboard.md`, `fase11b-qa.md` (com reteste), `fase11a-revisao.md`,
capturas `f11b_cap_final` e a prancha `docs/arte/mockups/fase11b_foto_ajuste.png`.

## Veredito
**11b: APROVADA COM RESSALVAS.** **Fase 11: FECHADA (com ressalvas).**
Os 3 bugs do QA foram corrigidos e retestados. A ressalva que sobra é de processo: o `ui_audit todos` tem de rodar uma vez antes do PR para a main.

## Correções conferidas
| Item | Estado |
|---|---|
| B1: LUTAR da prévia não fazia nada (final e revanche) | corrigido em `5da443ff`; U7 "LUTAR leva à luta" verde |
| B2: rever os créditos no dojo tocava o epílogo de novo | corrigido; U3[dojo] verde |
| B3: lâmpada da arena sobrando no V7 | corrigido (sai no `stage_cut`), visto em tempo real |
| Balão do V7 (potencial) | o balão fica preso dentro da câmera |
| S9 da 11a (1ª vitória agora toca a cena) | teste atualizado, `qa_11a_ui` 32/32 |
| Testes | `qa_11b_ui` 83/83, `qa_11b_extras` 325/325, `run_tests` verde, `foto.gd` igual à main, save do dono intocado |
| Verificador | 52 estados `f11a_`/`f11b_` em `--estrito`, **0 problemas** |

## O que ficou bom
- **O fim fecha a história sem fechar o jogo** (crit. 9–11). Vitória final em ~19 s, pulável, foto no mural mesmo se pular, créditos de 24 s
  sobre a linhagem real, e volta ao dojo com o PASSAR O POSTO em destaque.
- **Créditos com a linhagem do save:** com 60 gerações a fileira de retratos lê bem e os nomes do dono ficam legíveis por baixo.
- **Foto nos 5 locais:** depois do ajuste da garagem e do templo, ela não cobre mais a ficha nem fica atrás do painel. Na garagem, John jovem
  e velho aparecem lado a lado, como o dono pediu.
- **Cartaz do menu** pequeno e no lugar certo, "ATÉ ONDE CHEGAMOS", sem mexer no menu aprovado. Só aparece com o marco (crit. 13).
- **Revanche sem fazenda** (crit. 12): 0 de Legado e 0 de poder, testado. Só conta no histórico.
- **Pendência ao abrir o save** (R3 da 11a): fechar o jogo no meio da vitória toca a cena 1 vez ao reabrir.
- **Regras do dono:** nada de bala, tiro ou sangue; a luz amarela da lâmpada é a única luz quente; nenhuma arte aprovada mudou.

## Decisões
**1. A lâmpada da garagem não aparece no V7 → aceito, sem tarefa.** O V7 é o plano da parede da memória e da foto, e a lâmpada fica fora
desse recorte. A ponte pela luz é trabalho do V6 (lâmpada do dojo → lâmpada da garagem), e o V8 segura o amarelo na foto nova.
Com a lâmpada da arena removida (B3), o plano ficou limpo, que é o que importa (luta clara, leitura clara).
Só fica uma conferência para o QA da 13, que não segura nada agora: assistir ao V6 em tempo real e ver que os dois lados do corte mostram
a lâmpada. Se o lado da garagem estiver sem ela, vira ajuste pequeno de arte.

**2. Revanche a ~97% com atributos iguais extremos → fica, com nota para o Designer na 13.** A revanche não dá prêmio, então ser fácil não
quebra a economia nem cria fazenda. Com a mistura real do jogo fica em 64–78%, que é uma "volta da vitória" honesta. O caso dos 97% é um
build artificial. O Designer só olha isso na 13, no balanço geral, e só se o teste do dono achar a revanche sem graça.

**3. Critério 15 parcial (52 estados em vez de "todos") → aceito para fechar a 11b, com uma condição antes do merge.** Os 52 estados cobrem
tudo o que a fase mexeu: foto nos 5 locais, mural, menu, dojo, créditos, cenas e revanche. O `foto.gd` igual à main prova que nada muda
para quem não chegou ao dojo. Mas `fluxo.gd` e `cena_ui.gd` são telas que o jogo todo usa. **Antes do PR da fase-11 para a main**, o Produtor
roda uma vez `ui_audit --estados todos --estrito` (2º monitor, `--max-fps 30`, e só quando o dono não estiver jogando). A meta é 0 problemas
e `ignore` ≤ 15. Se aparecer problema em estado antigo, volta para quem mexeu, sem reabrir a fase.

## Fica para a Fase 13 (soma à lista da 11a)
Da 11a:
- Nome "john bullet" no R7 pequeno e em minúsculas.
- Ícone do PASSAR O POSTO no dojo discreto demais.
- Pose `gesture_short` quase igual à guarda.
- Avisos de JSON com INF/NaN no log.

Da 11b:
- Conferir o V6 em tempo real: a lâmpada aparece nos dois lados do corte.
- Revanche a ~97% com build extremo: olhar no balanço geral, se o dono pedir.
- Teste que clique de verdade no LUTAR de toda prévia do jogo. O `ui_audit` nunca clica, e foi assim que o B1 passou na 11a.
- As capturas do V7/V8 pelo audit adiantam o relógio. Para avaliar arte de cena, usar sempre a captura em tempo real (`qa_11b_real.gd`).

## Commit
Não tenho terminal nesta sessão. O Produtor commita este arquivo.

## Resumo para o Produtor (repassar ao dono)
- A 11b e a Fase 11 inteira estão **aprovadas com ressalvas**: vitória final, foto nos 5 locais, créditos com a linhagem, epílogo, revanche
  sem prêmio e cartaz no menu funcionam. Os 3 bugs do QA estão corrigidos e todos os testes passam.
- A lâmpada da garagem fora do V7 fica assim. A revanche fácil com build extremo também fica, porque não dá prêmio.
- Antes de juntar com a main, falta rodar uma vez o verificador de telas em "todos". Se o dono estiver jogando, roda depois.
- A história está completa. Os detalhes pequenos vão para a lista do polimento (Fase 13).
