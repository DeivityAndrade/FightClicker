# Fase 10d1 — QA (convite secreto, arena do hangar e o urso ARMANDO PARDO)

QA, 2026-12-14. Worktree `fase-8b`, branch `fase-10d`, commits `2303fea7` (telas) e `8494c03b` (10 sons `bear_*.wav`). Testado contra
`fase10d-escopo.md` (critérios "valem para os dois" e "só 10d1"), `fase10d1-design.md`, `fase10d1-storyboard.md` e `fase10d1-textos.md`.
Tudo com `APPDATA` temporário: o save real do dono não foi tocado (o guarda da bateria confirma: 4/4 PASS).

## Veredito
**Pronto para o Diretor revisar, com ressalvas pequenas (nenhum bug bloqueante).** A luta do urso lê bem em movimento, o fluxo inteiro funciona
e todos os verificadores estão verdes. Há 1 bug de texto (B1), 1 lacuna de conteúdo (B2) e 4 ressalvas de acabamento/medida (B3 a B6) para o
Diretor decidir se entram agora ou no Polimento.

## Resultados dos verificadores
| Verificação | Resultado |
|---|---|
| `tools\run_tests.ps1` (bateria final, sem nenhum outro Godot aberto) | **verde, EXIT 0**: 67 arquivos de teste, 0 FAIL, `test_fase10d1.gd` 183/183, guarda do save real 4/4, cena principal sem erro |
| Cena principal `--quit-after 300` | sem ERROR/WARNING/SCRIPT ERROR |
| `foto.gd` (nada muda antes do templo) | MD5 **A32227F4EEE11A400DDE65577364ED0C** = o esperado `a32227f4eee11a400dde65577364ed0c` |
| `ui_audit --estados todos --estrito` (janela em 1950,40, 30 fps) | **1124 estados, 0 PROBLEMAS**, 0 achados estritos, placar de `ignore` **15** (meta ≤ 15, 15 com motivo, 0 sem). Os 40 estados `f10d1_*` capturados e vistos |
| Meus testes (`tests/qa_10d1_*.gd`) | `qa_10d1_extra.gd` 79/79, `qa_10d1_sons.gd` 51/51 |
| Sons `bear_*.wav` (10) | todos existem, importam, 0,20–0,60 s, picos 0,29–0,54 (sem silêncio, sem estouro), os 10 são chamados em `ui/luta_urso.gd` |
| Save | segue v13, só campos opcionais; 10 formas de `permanent.secret` corrompido (texto, lista, id estranho, negativos, 1e30, NaN, decimais, vitória sem cinturão mundial, vazio) carregam sem quebrar e sem "vitória fantasma"; save antigo no templo sem campo novo mostra o envelope |

## Luta clara (regra do dono): a luta em movimento
Método: `tests/qa_10d1_sequencia.gd` roda a luta real do motor na cena do jogo e grava 1 quadro a cada 0,4–0,5 s do relógio da luta (mais um log
de pose e aviso por quadro); `tests/qa_10d1_folha.gd` monta as folhas de contato. 5 lutas vistas: Boxe Defensivo (2 sementes de 1,8 s, vitória com
K.O. no 3º round), Boxe Contra-ataque, JJ Por cima (derruba depois da patada), MT Clinch (aviso perdido no clinch) e uma derrota rápida.

| Pergunta-régua | Resposta | Evidência |
|---|---|---|
| EM PÉ! lê na hora? | **Sim.** O urso passa de ~66 px para 118 px, o texto EM PÉ! sobe da cabeça, y fixo, longe do HUD, cabe na tela | folhas `seq1/folha01`, `seq_a/folha00` |
| A patada é avisada? | **Sim, 100%.** 1105 patadas em 720 lutas simuladas (6 combinações × 3 forças × 40 sementes + as 3 táticas): antecedência mínima **1,000 s**, nenhuma patada sem EM PÉ, nenhuma luta sem sinal | `qa_10d1_extra.gd` (`PASS 100% das patadas com EM PÉ >= 0,8 s`, `PASS sinal EM PÉ em todas as lutas`) |
| A janela aberta lê? | **Pela pose, sim** (cabeça baixa, boca aberta, o discípulo em ritmo). **Pelos números dourados, mais ou menos**: existem (o ui_audit exige ≥ 1 e passa), mas são pequenos e caem sobre a torcida e a corda (B4) | `seq_a/folha01`, zoom `z4` |
| O arranhão lê? | Sim: de 4, rápido, número pequeno, sem texto | `seq1/folha01-02` |
| Pano alto e baixo | Sim: o pano cai sobre ele em pé e afunda para a silhueta de 4 | `f10d1_luta_pano_alto/baixo.png` |
| Derrubado (Por cima) e preso (Clinch) no aviso | Sim: ele vai ao chão de costas ou fica preso de 4 com "CLINCH!"; nunca em pé no chão/clinch; a patada vira arranhão | `seq_b/folha01`, `seq_c/folha02` |
| K.O. | Sim: tombado à vista, letreiro K.O. só com o corpo no chão; no meio do aviso ele cai em pé para trás | `seq1/folha04`, `f10d1_ko_em_pe.png` |
| Derrota com o motivo | Sim: o urso volta ao banco; a janela traz "A PATADA PEGOU: ELE AVISOU EM PÉ" como 1ª linha | `seq_d`, `f10d1_fim_paw.png` |
| **"Deu para entender o urso na 1ª luta?"** | **Sim, na minha leitura.** Uma regra (EM PÉ → patada pesada → desce aberto), um sinal (a altura dobra), um texto. A lição da tática (aguentar × esquivar) só aparece nas prévias e no motivo da derrota, como pensado. A pergunta continua para o dono jogar | |

## Fluxo completo
| Passo | Resultado |
|---|---|
| Convite no templo | OK. Envelope na mala + "FALTAM 14 DIAS" no mesmo quadro da chegada (`f10d1_templo_chegada.png`). Papel de 6 linhas inteiras com "DATA: DIA 15" (= hoje + 14) (`f10d1_papel.png`) |
| Fala `cl_torneio_secreto` | OK, balão preso ao Osmar, digitando (`f10d1_templo_fala.png`); 1 vez na linhagem (T7) |
| 2ª chegada / ponto errado | OK: sem fala; sem envelope no complexo antes do Bento e em templo de campanha passada (T4, T5, `f10d1_templo_sem_envelope.png`) |
| Calendário | OK: "FALTAM 14 DIAS" + nome + "TORNEIO DO NÃO CONSTA" no mesmo molde dos outros estados |
| Prévia anônima | OK: "O INSCRITO Nº 12" e "PROFISSÃO: URSO. PESO: NÃO CONSTA." até a 1ª vitória; depois o nome (`f10d1_previa_anon/nome.png`) |
| Vinheta do banco | Completa só na 1ª luta (3,6 s), curta depois (T9); 12 derrotas seguidas: completa só na 1ª |
| Luta, derrota, vitória | OK (T1–T6, minhas 12 derrotas e 6 vitórias seguidas contam certo na ficha) |
| Prêmio | OK: URSO VENCIDO, perna de banco comum e "assinada" (raro, com "DESAFIO CUMPRIDO"), +$800K, +1,30K fama (`f10d1_premio*.png`) |
| Prateleira (Esconderijo, aba BECO) | OK: 5º lugar, troféu comum ou assinado (`f10d1_estante*.png`) |
| Urso parceiro no templo | OK: só depois da 1ª vitória, na volta à sala, sem número novo (`foto.gd` igual); reage ao crítico (`f10d1_templo_urso*.png`); o envelope volta na campanha seguinte (D2) |
| Desafio raro | OK: "SEM PATADA E COM 90% DE VIDA" na prévia com a chance, e no prêmio |
| Sair no meio da luta | OK: salvar com a luta pendente e carregar dá a mesma luta e as mesmas patadas; concluir 2 vezes conta 1 só |
| Extremos | atributos 0, 1, 1e300, 1e-300, só força, só agilidade: a luta roda, sem NaN, a ficha conta 1 |

## Critérios de aceite
### Valem para os dois
| # | Critério | Resultado |
|---|---|---|
| 1 | Nada muda antes | **OK**: `foto.gd` md5 igual ao esperado; envelope só no templo com o Bento vencido; save antigo carrega |
| 2 | Convite ≤ 1 dia de jogo | **OK**: aparece na chegada (0 dias), no `mudar()`; certo e errado testados (T4/T5) |
| 3 | Luta clara | **OK** (seção acima). Sinal em 100% das lutas (meta ≥ 95%), K.O. e derrota sempre à vista |
| 4 | Ritmo 8–20 s | **PARCIAL (B5)**: máximo 16 s; mas há lutas de 5 a 7,9 s quando o jogador é forte (ver B5) |
| 5 | Honesto e nunca imbatível | **OK** (designer: melhor tática ≥ 50%; prévia × real média 2,49 pts, pior 8,8 pts: ver desvios) |
| 6 | Medido com O LENÇOL | não repeti (precisa do Python do simulador, que não existe nesta máquina); a bateria exige os números do design (T1 bate os 100 casos exatos com o Python) |
| 7 | Momentos | **OK**: vinheta ≤ 5 s só na 1ª, depois curta, pulável, mesma semente = mesmo resultado (T9) |
| 8 | Arte | Visto em movimento e nas capturas: arena do hangar, urso de 4, em pé, patada, aberto, arranhão, chão, preso, pano, K.O., banco quebrado, envelope, troféu. Amostra do dono já aprovada |
| 9 | Originalidade | OK (textos do Roteirista §11) |
| 10 | Teto | **não remedido** (simulador em Python indisponível aqui). Pelo design, o teto não chega ao urso |
| 11 | `run_tests` verde | **OK** |
| 12 | `ui_audit` 0 e `ignore` ≤ 15 | **OK**: 0 problemas, 15 |
### Só 10d1
| # | Critério | Resultado |
|---|---|---|
| 13 | Urso no ritmo | Não remedido (simulador). Os números do design (mediana 1 visita, máx 3) ficam como estão |
| 14 | Urso no templo | **OK**: aparece na volta depois da 1ª vitória e nas campanhas seguintes; `foto.gd` igual; não cobre botão, saco nem texto (`ui_audit` 0). Ele fica perto dos pés do parceiro de luvas vermelhas (B6, só estético) |
| 15 | Leitura do urso | **OK**: aviso de exatamente 1,000 s em 1105 de 1105 patadas; nenhuma patada de 4 |

## Desvios aceitos, medidos de novo
Medidos com `chance_detalhada` (400 sementes) no vetor mediano do `fase10d1_vetores.json`, **sem 2ª arte e sem plano B** (o simulador do Designer mede com a pilha inteira; por isso os números diferem um pouco).
| Item | Aceito | Medido agora | Leitura |
|---|---|---|---|
| Desafio raro, Boxe Mão rápida ×1,00 | 19,5% | **24,3%** (×0,85: 8,0%; ×1,15: 57,5%) | acima do aceito. Sem plano B a Mão rápida é travada e o Contra-ataque dela vence mais sem patada; é a conta mais sensível. Peço ao Designer para confirmar com a pilha inteira |
| Contragolpista ×1,00 | 15,2% | **11,5%** (×0,85: 2,5%; ×1,15: 37,8%) | dentro |
| Outras (×1,00) | — | JJ Finalização 0,0%; JJ Por cima 0,3%; MT Canela 10,5%; MT Clinch 5,5% | dentro de ≤ 15% |
| Prévia × luta real (54 pontos, 1000 sementes novas) | média 1,8; pior 8,5 | média **2,49**, pior **8,80** (MT Clinch ×1,00 Agressivo: prévia 27,5%, real 36,3%) | mesmo tamanho do aceito (ruído de 200 sementes) |
| O teto não chega ao urso | — | não remedido | por construção, ver critério 10 |

## Bugs e ressalvas
| # | Gravidade | O quê | Passos / evidência | Quem corrige |
|---|---|---|---|---|
| **B1** | média-baixa | A **dica da derrota** do urso é sorteada entre as 2 e a 2ª ("MÃO RÁPIDA E CANELA NÃO PASSAM DO PELO. TENTE OUTRO PLANO B") aparece para quem **não** é travado. Em `f10d1_fim_paw.png` o jogador é de JIU-JITSU, o motivo é a patada, e a dica fala de Mão rápida e Canela | `textos_nota` escolhe a dica por semente (`scripts/estado/textos.gd:441`, `liga.textos_nota`). Usar a dica 1 (aguente/esquive, bata quando descer) para `paw`, `down` e `claws`, e a dica 2 só para `fur` | Programador |
| **B2** | baixa | O **Dossiê do urso nunca aparece**. Os textos `secret_urso_rap`, `_headline`, `_witness` e `_clipping` estão no `league_secret.json` (linhas 113-118) mas nenhuma tela os lê; o escopo §3.6 pede "ficha no Dossiê de cada um" | Esconderijo → BECO só lista bandidos; a ficha do urso só existe como troféu na prateleira. Decidir: ligar (UI/UX) ou deixar para o Polimento | Diretor decide; UI/UX liga |
| **B3** | baixa | O texto da passiva diz **"DE 4 ELE SE GUARDA"**, mas a decisão D1 diz que de 4 não há guarda (golpes ×1). O jogador pode achar que bater de 4 vale menos | `opp_passive_adv_urso_line` (`ui_texts.json`), visto na prévia. Trocar por algo como "DE 4 ELE ARRANHA" | Roteirista |
| **B4** | baixa | Os **números dourados da janela são pequenos** e sobem sobre a torcida/corda: pouco contraste. A janela aberta lê pela pose, mas o "número dourado" prometido no storyboard (D3) mal se vê. O número da patada do urso (crítico) lê bem | `seq_a/folha01`, zoom `z4` ("2.16T" dourado minúsculo ao lado de "11.6T!"). Sugestão: contorno mais escuro ou subir a posição para sobre o urso | UI/UX |
| **B5** | baixa | **Lutas curtas** (critério 4: 8–20 s): em 40 sementes do Defensivo no vetor mediano, lutas com t_end < 8 s: Boxe Mão rápida ×1,00 = 7/40 (×1,15 = 16/40); MT Clinch ×1,00 = 7/40 (×1,15 = 13/40); JJ Finalização ×1,15 = 11/40. Máximo 16 s. O mínimo medido foi 5,0 s | `qa_10d1_extra.gd` (`QAMED`). O design mediu 8,0–19,0 s; o ruído da semente faz o forte acabar cedo. O sinal EM PÉ continua em 100% mesmo assim | Designer decide (aceitar ou segurar o K.O. no 1º round) |
| **B6** | muito baixa (arte) | O urso do templo fica com a cabeça encostada nos pés do parceiro de luvas vermelhas (`f10d1_templo_urso.png`); e os **destroços verdes do banco** no canto do ringue, em miniatura, parecem um corpo deitado de verde (`seq1/folha01`) | Ajuste fino de posição/destroço, só estético | Artista |

Pontos que o UI/UX levantou, minha leitura:
| Ponto | Julgamento |
|---|---|
| Calendário mostra "Faltam N dias" + nome em vez do texto longo | **Aceito.** Mesmo molde dos outros estados; perde o "Nº 12" (fica "O INSCRITO"), o cartão de baixo traz "TORNEIO DO NÃO CONSTA" |
| Urso parceiro movido para [236,324] | **Aceito** (não cobre saco, botões, HUD nem texto; ui_audit 0). Ver B6 |
| "CHANCE DO DESAFIO: 0%" para jogador fraco | **Aceito**: é honesto. Se o Diretor preferir, esconder abaixo de 1% |
| Letreiro do K.O. cobre o nome da arena | **Aceito**: é o letreiro grande, 1 s, e o nome volta depois |
| Derrota com "ESPERE O VERDE" no urso | **Aceito**: é a linha de sempre das derrotas por tática; já aparece em todos os adversários. O problema na janela é a dica (B1) |
| "SUPER!" subiu 5 px | **OK**: não encosta na barra de tática (`seq1/folha02`) |

## Riscos
- **Teto e ritmo do urso (critérios 6, 10, 13) não foram remedidos**: o simulador é Python (Blender) e não roda nesta máquina. Confiar nos números do Designer; o T1 prova que o motor Godot bate os 100 casos exatos.
- A etapa de importação da bateria acusou `ERROR: Condition "f.is_null()"` (`get_multiple_md5`) uma vez, quando o Artista ainda mexia nos arquivos `*ciborgue*`; a bateria seguinte, sem arquivos novos, não teve o erro. Atenção na hora de integrar a 10d2.
- A 1ª bateria que rodei junto de capturas com janela reprovou 2 testes de tempo do `test_fase4.gd` (`lutar() não calcula o motivo na hora`). Sem outro Godot aberto, passou. Teste sensível a carga: vale o aviso do Programador sobre rodar a bateria sozinha.

## Arquivos do QA
`tests/qa_10d1_extra.gd` (extremos, perder/vencer em série, saves ruins, sair no meio, varredura de 720 lutas, prévia × real), `tests/qa_10d1_sons.gd`,
`tests/qa_10d1_sequencia.gd` (luta em movimento com log), `tests/qa_10d1_folha.gd` e `tests/qa_10d1_zoom.gd` (folhas e ampliações). Capturas em
`C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\` (`seq1`, `seq_a` a `seq_d`, `audit`).

**Veredito: pronto para o Diretor revisar.** Nenhum bug trava a fase; B1 vale corrigir antes de mostrar ao dono (a dica errada aparece na tela de derrota).


---

# Reteste (commit 87a19669), 2026-12-14
Só os itens pedidos pelo Diretor; sem a bateria inteira (outro QA roda a 10d2). `APPDATA` temporário, janela em 1950,40.

| Verificação | Resultado |
|---|---|
| `test_fase10d1.gd` sozinho, headless | **236/236 PASS** (antes 183: os testes novos das correções entraram), 0 FAIL, save real intacto |
| `ui_audit --estrito` só nos estados `f10d1_*` (42 estados, com `f10d1_ficha_aba` e `f10d1_ficha_ler`) | **0 PROBLEMAS**, 0 achados estritos |

| Bug | Resultado | Evidência |
|---|---|---|
| **B1** dica por motivo | **CORRIGIDO** | `f10d1_fim_paw`: motivo "A PATADA PEGOU..." com a dica "EM PÉ, ELE AVISA: AGUENTE OU ESQUIVE. BATA FORTE QUANDO DESCER" (o mesmo jogador de JJ que antes recebia a dica do pelo). `f10d1_fim_fur`: "O PELO GROSSO SEGUROU O GOLPE LEVE" com a dica "MÃO RÁPIDA E CANELA NÃO PASSAM DO PELO...", só aqui |
| **B2** ficha no Dossiê | **CORRIGIDO** | `f10d1_ficha_aba`: aba nova SECRETO ao lado de MUNDIAL, com cartão "ARMANDO PARDO / O DO BANCO QUEBRADO / VENCIDO NA 1ª CAMPANHA / SEM PATADA E COM 90% DE VIDA" e a recortada "URSO SENTA NO BANCO E LEVA O BANCO JUNTO". `f10d1_ficha_ler`: janela com perfil, "O QUE FAZ", manchete, testemunha do juiz e desafio, tudo inteiro e centralizado |
| **B3** texto da passiva | **CORRIGIDO** | `f10d1_previa_anon`: "DE 4 ELE ARRANHA. EM PÉ, AVISA E BATE A PATADA..." |
| **B4** número dourado | **CORRIGIDO** | `f10d1_luta_aberto`: "5.62T" dourado, maior, sobre placa escura, lê bem sobre a corda e a torcida |
| **B6** urso do templo e destroços | **CORRIGIDO** | `f10d1_templo_urso`: urso em [172,326], longe do parceiro de luvas vermelhas e sem cobrir saco, botões ou texto. `f10d1_entrada_e4`: destroços agora são pernas e tábuas verdes quebradas (não parecem mais um corpo deitado) |

Sem bug novo. B5 (lutas < 8 s para jogador forte) continua como decisão do Designer, fora deste reteste.

**Veredito do reteste: aprovado. A 10d1 está pronta para o Diretor fechar.**
