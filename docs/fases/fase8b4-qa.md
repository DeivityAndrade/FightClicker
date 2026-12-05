# Fase 8b4 — QA (Ringue da Lua: o campeão)

QA, 2026-12-04. Gravado pelo Produtor a partir do relatório do QA (o ambiente do QA não deixou gravar o arquivo).

**Veredito: APROVADO com 1 bug médio-baixo (BUG-1, já corrigido pelo Produtor) e observações menores.**

## Números medidos
- `tools/run_tests.ps1`: 53 arquivos, 7180/7181. A única falha foi `test_fase4` (teste de tempo, 31,9 ms com teto/audit/foto rodando em paralelo); isolado, 373/373 (4,5 ms). Não é da 8b4.
- `ui_audit --estados todos --estrito`: 787 estados, 0 problemas, estrito 0, placar de ignore 14 (≤ 15, todos com motivo).
- Critério 11: `foto.gd` da branch e de `origin/main` idênticas (621229 bytes, `fc /b` sem diferença).
- Critério 13: `fase8b4_sim.py teto` completo (24 jogadores, ~42 min). Pior trecho 8,1% (Muay Thai Canela). so_7a2 5,0%, so_regiao 7,7%, tudo_max 8,1%, tudo_piso 8,1%.
- Critério 14, motor real (`fase8b4_motor.gd`, 400 sementes, vitória na prévia / desafio por tentativa):
  - x1,00 (acabou de chegar): sem arte 14%/0%; box1 30/0; box2 37/0; bjj1 35/0; bjj2 51/2; mua1 45/0; mua2 22/0.
  - x1,25: vitória 89–100%, desafio 2–12%. x1,50: desafio 14–33%. x2,00: 63–79%.
  - Desafio ≤ 20% para quem acabou de chegar (máx. 2%) e > 0 em ponto alcançável (x1,25). OK.
  - Prévia 30–50%: 4 de 6 artes; bjj2 51% (1 ponto acima); **mua2 22%** (abaixo, não descrito no design); sem arte 14% (descrito).

## Critérios 15–18 (tests/qa_f8b4_fluxo.gd, qa_f8b4_sujo2.gd, qa_f8b4_vao.gd + test_fase8b4)
- Fluxo com Lobo e Vampiro vencidos: "O HOMEM DA VISEIRA" com silhueta, DEGRAU 3 DE 3.
- "VOLTE MAIS FORTE" com atributos fracos nas 3 táticas.
- Vitória: troféu normal, título, marco do menu, chave fechada, cartão some. Desafio (80%): troféu raro troca o normal, capuz novo; 3ª noite recusada.
- Viseira liga/desliga 50x coerente; "desligada" sobrevive à recarga.
- Perder 15x: degrau fica, permanente idêntico (sem Legado, FAMA, dias, AQUECIDO).
- Burlas recusadas; 15 variações de save sujo sem quebrar (exceto BUG-1).
- Critério 17: batman/gotham = 0; "morcego" só num comentário de código; "sangue" em nenhum texto; sangue só no visual do Açougueiro.
- Critério 16: Osmar 7 e 8 e James (1 vez, só com o respeito) ok; ninguém diz quem é o vulto.

## Momento (medido na folha)
- transform[7] idêntico ao idle[0]: sem pulo na saída.
- Sem vão no começo da luta; o quadro 0 com a compensação de -18 px fica a 2–4 px da posição de luta.
- No quadro 0 (0,24 s, ainda aceso) há troca de pose (punhos à frente → pendurado com a corrente), não pulo de posição.
- "Mais perto" é sutil (~10 px na base 640). Quadro 0 aceso e o pulo por ESC sem prova visual.

## Bugs e observações
- **BUG-1 (Programador, médio-baixo) — CORRIGIDO:** `scripts/estado/ronda.gd` comparava `james_ringue_said == true`; com valor não-bool no save dava SCRIPT ERROR e o bloco black_cat sumia. Agora usa `typeof(...) == TYPE_BOOL`. O mesmo padrão em `ringue.gd` (`james_dito`) também foi endurecido. `qa_f8b4_sujo2` 7/7, `test_fase8b4` 166/166, `test_fase8b3` 183/183.
- OBS-2 (Diretor): critério 14 — mua2 22% e sem arte 14%.
- OBS-3 (UI/UX, cosmético): na prateleira o nome dos troféus quebra em 3 linhas e "BALCÃO" encosta na borda.
- OBS-4 (UI/UX): a linha CAPUZ aparece em "RECEBER NOVO DISCÍPULO", mas o boneco de prévia não mostra o capuz.
- OBS-5 (UI/UX): captura do balão do Osmar 7 no meio da digitação ("no telha"); conferir o texto completo.
- OBS-6 (UI/UX, texto): prêmio raro com 9 linhas, legível mas denso.
