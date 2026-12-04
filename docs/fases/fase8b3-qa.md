# Fase 8b3 (Ringue da Lua: a chave): relatório do QA

QA, 2026-12-04. Branch `fase-8b` (HEAD `4a4ac27`), tudo rodado com APPDATA temporário (o save real do dono nunca foi aberto).
Critérios: `fase8b-escopo.md` 11–17 (parte da 8b3) e `fase8b3-design.md` §10/§12/§13.

## Veredito: APROVADO (0 bloqueadores; 3 detalhes menores, nenhum impede o Diretor de revisar)

## 1. Bateria e verificador de telas
| Item | Resultado |
|---|---|
| `tools/run_tests.ps1` (todos os `tests/test_*.gd`, cena torta do verificador, cena principal, guarda do save) | **TODOS OS TESTES PASSARAM** (50+ arquivos; `test_fase8b3.gd` incluso, com T1–T20 do design) |
| `ui_audit.gd --estados todos --estrito` (janela, `--position 1950,40 --max-fps 30`) | **765 estados, PROBLEMAS 0**; ESTRITO 0 achados (todas as 11 regras em 0); PLACAR IGNORE 14 (meta ≤ 15), 14 com motivo, 0 sem motivo |
| Estados da 8b3 (`r3_*`, 21 capturas) | todos presentes e olhados (seção 5) |
| Foto (critério 11) | `tools/refatoracao/foto.gd` (o mesmo arquivo) rodado em `origin/main` (8036157, PR #72) e na branch: **1032 linhas, `cmp` IDÊNTICOS** |

Observação sobre a foto: o `main` LOCAL está 136 commits atrás; a base certa é `origin/main`. Não use o `main` local como "antes da 8b3".

## 2. Critério 13: teto ≤ 10% com 24 jogadores (corrida completa)
Comando (6 combinações em paralelo, 2 processos cada): `SIM_NF=24 SIM_STUDY=own SIM_BOSS_REQ=lenda=110 SIM_COMBOS=<arte:k> python tools/sim/fase8b3_sim.py teto`.
Os 24 trechos de cada combinação (4/s e 3/s, CENTRO 1 e 0, 4 variantes) terminaram. Pior trecho de cada uma:

| Combinação | Pior trecho |
|---|---|
| Boxe Mão rápida | 6,3% (3/s, CENTRO 1, tudo_max, JamesN) |
| Boxe Contragolpista | 5,6% (3/s, CENTRO 0, tudo_max, Nac2) |
| Jiu-jitsu Finalização | 7,8% (4/s, CENTRO 0, tudo_max, Reg3) |
| Jiu-jitsu Por cima | 8,0% (4/s, CENTRO 0, tudo_max, Reg3) |
| Muay Thai Canela | **8,1%** (4/s, CENTRO 1, tudo_max, Reg3) |
| Muay Thai Clinch | 7,2% (3/s, CENTRO 1, tudo_max, Campeão nacional) |

**Pior de todos: 8,1% (< 10%). OK.** É o mesmo número da 8b2 (o Ringue não dá economia). Arquivos: `scratchpad/teto_*.txt`.

### Chance dos desafios
1. **No motor real do jogo** (`tests/qa_f8b3_chances.gd`, 400 sementes por ponto; jogador com os 3 atributos = escala x do adversário; "des" = desafio cumprido):

| Jogador | Lobo (vitória / desafio, Agressivo) | Vampiro (vitória / desafio, Agressivo) |
|---|---|---|
| x0,8 | 2% / 0% | 0% / 0% |
| x1,0 | 98% / 53% | 89% / 0% |
| x1,2 | 100% / 96% | 100% / 2% |
| x1,5 | 100% / 100% | 100% / 54% |
| x2,0 | 100% / 100% | 100% / 100% |

A curva é um degrau (padrão do motor): ninguém "meio" ganha. O Lobo exige ~soma 6B para existir chance; o Vampiro exige ~7–9B para o desafio (bate com "soma ~7B quando vence o Vampiro" do design).
2. **Por tentativa, com o robô do Designer** (`fase8b3_sim.py chave`, amostra menor: 4 jogadores x 14 campanhas x 12 linhas; o Designer usou 6 x 17): **Lobo 65%** (meta 68%), **Vampiro 30%** (meta 33%); 1ª vitória: Lobo 63%, Vampiro 30%. Abre N+1 nos dois; Lobo vence 0 campanhas depois (p25-p75 0–1), Vampiro 1 (1–4). "Nunca até a 14ª": Lobo 13%, Vampiro 43%, mas só com 14 campanhas e amostra de 47 (o Designer mediu 0% e 6% com 17 campanhas); não é o mesmo corte, só confirma que o Vampiro é o degrau lento. Sem discrepância com o design.

## 3. Critério 17 ("morcego" = 0)
- **Textos do jogo: 0 ocorrências** de morcego/batman/gotham em `data/` (ui_texts, ronda, dialogos, disciples), `scripts/`, `ui/`, `scenes/`. O letreiro agora é "UMA ASA PRETA POUSA NO TELHADO / E DEIXA A CAPA CUIDAR DO RESTO" (visto na captura `r3_entrada_vampiro`). `test_fase8b3` já tem essa checagem e passa.
- Ainda aparece só fora do jogo (observação, não é bug): `assets/sprites/manifest.json` (2 `note` de arte do Lúcio: "o morcego..."), `tools/art/*` (geradores e `fase8b3_lutadores.json`), um comentário em `ui/tela_luta.gd:2151`, os testes que proíbem a palavra, e `docs/`. O jogador não vê nenhum.
- Visual: o Vampiro some em revoada de bichinhos na transformação; sem sangue. Ressalva do critério 17 sobre "dono aprova a amostra do campeão" fica para a 8b4.

## 4. Fluxo jogado (save de teste: lenda 120, Apagão vencido, cinturão nacional) e tentativas de quebrar
Script: `tests/qa_f8b3_fluxo.gd` (32/32), mais os `test_fase8b3` (T1–T20).

| Cenário | Resultado |
|---|---|
| Travas uma por vez (lenda 119 / Apagão aberto sem vencer / só cinturão regional) | OK: `legend_level`, `boss_won`, `national_belts_min`; textos "UM TELHADO TE ESPERA. PRECISA DA LENDA 6", "A LUZ VOLTOU, MAS O TELHADO AINDA ESTÁ ESCURO. VENÇA O APAGÃO", e o do cinturão (capturas `r3_esc_trancado_*`) |
| Cartão nunca no complexo | OK: `local elite` => `ringue_aberto` false, `falta "elite"`, `ringue_visivel` false |
| Pular degrau por código: `ronda_ir("ringue", Vampiro)` sem o Lobo, `ronda_ir(Campeão)`, id inexistente | recusados (retorna `{}`) |
| Perder do Lobo | capuz gasto, `lost 1`, degrau 1, FAMA igual, REVANCHE, "O DEGRAU CONTINUA SEU", balão dele ("reunião encerrada...") |
| Vencer Lobo (discípulo forte) | DEGRAU VENCIDO, `step_won 1`, ficha nova, estilo CALÇÃO RASGADO, desafio cumprido, degrau 2 |
| Lobo vencido + desafio feito: cartão DESAFIO some | OK (`so_desafio` falso, `ronda_ir` recusa) |
| Vampiro: perder (degrau segue 2), vencer (degrau 3) | OK; cartão "???" com IR desligado; 3ª ficha `hidden` "VENÇA ??? PRIMEIRO" |
| Recarregar o save no meio (`para_save` -> novo GameState -> `aplicar_save`) | degrau 2 e Lobo vencido mantidos; T15 (gravação única) passa |
| Save sujo: Vampiro vencido sem Lobo | Lobo vira vencido, com aviso; `ringue` como texto/array/null/número, lutador como null/array/texto, campos null: nenhum quebra, `quadro_noite`/`dossie_ringue`/`esconderijo` seguem funcionando |
| Save sem `black_cat`; save antigo com lenda 130 | Ringue trancado (`legend_level`); nível 6 na carga, sem balão duplicado |
| Osmar `cl_lenda_1..6` | todos existem, sem "morcego"; `cl_lenda_6`: "vi luz num telhado, ontem. tem gente lutando lá." Balão aparece na sala (`r3_osmar_lenda`); `_rng_fala`/lines_seen intactos (T16 passa) |
| Rua da lenda 6 | `ronda_ir()` com lenda 100 => 4 camadas; lenda 120 => as 4 + `moon_vigil`; a folha `ronda_layer_moon_vigil.png` existe (gatinhos, cartazes, lampiões, "RINGUE DA LUA" no chão) |
| Entrada com transformação | `r3_entrada_humano`: letreiro de 2 linhas + folha humana no chão do adversário; `r3_entrada_pico`: folha parada no `peak_frame` com o balão aberto (e 1 s depois ainda parada); fechar o balão devolve o idle; clique pula (Vampiro). ESC segurado e Espaço usam o mesmo caminho (lido em `ui/tela_luta.gd:2482-2530`) |
| Salto de tamanho na troca para o idle (`tests/qa_f8b3_salto.gd`, caixa dos pixels em relação ao pivô) | último quadro da transformação = idle[0]: Lobo x -35..22, y -87..0 (os dois); Vampiro x -21..24, y -91..0 (os dois). **Sem salto.** Do pico (Lobo y -100, Vampiro x -31..33) para o idle é a animação normal dos quadros 6–7 |
| Prévia honesta (T14), lutas exatas Python x GDScript (T13) | passam (no `test_fase8b3`) |
| Quem vai ao Ringue = quem só faz SUSTO (T18), foto sem capuz (T17) | passam; foto idêntica ao `origin/main` (seção 1) |

Nota de teste (não é bug): num GameState recarregado com o calendário correndo, o capuz não voltou em 3000 s depois da derrota porque o dia da luta marcada esconde o capuz (`ronda.gd:176`, regra da 2a). Com o relógio parado o capuz volta (T8).

## 5. Capturas: legibilidade
Alinhado e sem cortes em todas. Pontos de olho:
- **BUG-1 (menor, Arte + UI/UX): silhuetas escuras demais nos cartões do Esconderijo.** No cartão do Lobo "O HOMEM DO CRACHÁ" (topo, `r3_esc_degrau1`) o retrato é um quadrado preto (nem a silhueta do lobo aparece); as 2 fichas de baixo com "AINDA NÃO ENFRENTADO"/"VENÇA ??? PRIMEIRO" e o cartão "O HOMEM DE CAPA" (`r3_esc_degrau2`) idem: só se vê o contorno da moldura. Já no desenho da chave (à direita) as silhuetas aparecem bem. Pedido: clarear a silhueta `portrait_*_silhouette` (ou fundo mais claro no retrato) para a cabeça ficar reconhecível.
- **BUG-2 (menor, Roteirista): 3º degrau com os dois vencidos diz "VENÇA OS DOIS PRIMEIRO"** (`r3_esc_chave_completa`, cartão e 3ª ficha), mas os dois já estão vencidos e o IR está desligado: o texto parece errado/travado. Sugestão: outra linha quando os 2 estão vencidos (ex.: algo como "A LUA AINDA NÃO CHEGOU AO ÚLTIMO DEGRAU"), mantendo "VENÇA ??? PRIMEIRO" só enquanto falta o Lobo/Vampiro. Também a 3ª ficha "VENÇA ??? PRIMEIRO" lê bem, mas o "???" de dentro da frase confunde (é o nome escondido do degrau anterior); aceitável por enquanto.
- **BUG-3 (cosmético, UI/UX): o degrau 3 fica sempre dourado (destacado como "atual")** no desenho da chave, mesmo quando o degrau 1 é o atual ou o Ringue está trancado (`r3_esc_degrau1`, `r3_esc_trancado_*`). O dourado devia ficar no degrau atual.
- OK: prévia (`r3_previa_*`; "CHANCE DO DESAFIO: 0%" é do discípulo fraco do teste), prêmio de vitória/derrota (+4/+2 LENDA, DEGRAU VENCIDO, ESTILO NOVO: CALÇÃO RASGADO, REVANCHE), ficha do Lobo, personalização (calção 9/9 e faixa 8/8 com o selo do gato), arena do telhado, letreiros e balão.

## 6. Bugs (quem corrige)
| # | Gravidade | Dono | Resumo |
|---|---|---|---|
| 1 | baixa | Arte (+ UI/UX se for o fundo do retrato) | Silhuetas dos cartões/fichas do Esconderijo praticamente pretas |
| 2 | baixa | Roteirista | Texto do 3º degrau ("VENÇA OS DOIS PRIMEIRO") falso quando os 2 já estão vencidos |
| 3 | cosmética | UI/UX | Degrau 3 sempre em dourado na chave |

## 7. Riscos
- O robô do Designer com 14 campanhas deu "nunca" 13%/43% (o design mediu 17 campanhas: 0%/6%); não reprovei, mas se o dono achar o Vampiro lento, a alavanca é a escala (D3).
- O `main` local está desatualizado (use `origin/main` para qualquer comparação de foto).
- Nada da 8b4 foi testado (campeão), como combinado.

## 8. Arquivos de QA (não são de jogo)
`tests/qa_f8b3_fluxo.gd`, `tests/qa_f8b3_chances.gd`, `tests/qa_f8b3_salto.gd`, `tests/qa_f8b3_rua.gd`, `tests/qa_f8b3_volta.gd`. Capturas: `...\scratchpad\ui_out\r3_*.png`. Nenhum código de `scripts/ scenes/ ui/ data/` foi alterado.

**Pronto para o Diretor revisar: sim.**
