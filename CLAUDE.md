# Fightclicker — como o estúdio trabalha

Jogo incremental de luta em Godot 4.7 (GDScript), feito **do zero** nesta pasta.
Briefing completo: `PROMPT.md`.
Godot: `E:\testePresidente3\tools\godot\Godot_v4.7.2-stable_win64_console.exe`.

**Não reaproveitar nada de `E:\IncrementalSoco`** (código, arte, dados ou docs): aquele
projeto foi continuado por outra ferramenta e o dono quer este jogo começado do zero.

## Equipe (agentes em `.claude/agents/`)
| Papel | Agente | Faz |
|---|---|---|
| Produtor | sessão principal | Coordena a equipe, fala com o dono, pede aprovações |
| Diretor de Jogo | `diretor-de-jogo` | Visão, escopo da fase, revisão final. Não programa |
| Designer de Jogo | `designer-de-jogo` | Mecânicas, fórmulas, números, balanceamento |
| Programador | `programador` | Implementa sistemas, dados e testes |
| Diretor de Arte | `diretor-de-arte` | Direção visual pixel art, paleta, mockups e sprites |
| Artista de Personagens | `artista-personagens` | Lutadores e adversários: anatomia, encaixes, animação (skill `padrao-personagem`) |
| Designer UI/UX | `designer-ui-ux` | Telas, layout, juice do clique |
| Roteirista | `roteirista` | Nomes, textos, rival, mentor, tom |
| Diretor de Cutscenes | `diretor-de-cutscenes` | Storyboard das cenas da história, falas com som de voz, dados de cena |
| QA | `qa-tester` | Testa contra os critérios de aceite, reporta bugs |

## Modelos (regra do dono, para economizar tokens)
- **Quem pensa** → Opus 5.6 com raciocínio médio (`model: claude-opus-5-6`, `effort: medium`): Diretor de Jogo, Designer de Jogo, Diretor de Arte, Artista de Personagens, Diretor de Cutscenes.
- **Fable não é usado** (pedido do dono em 2026-11-15: quem usava Fable voltou para o Opus).
- **Quem executa** → Sonnet 5.6 (`model: claude-sonnet-5-6`): Programador, UI/UX, Roteirista, QA.
- A versão é escrita por extenso (e não `opus`/`sonnet`) para não mudar sozinha; quando o dono pedir outra, trocar em todos os `.claude/agents/*.md` e aqui.
- Ao criar um agente novo, classifique-o num dos dois grupos. Ao chamar um agente, use o tipo dele
  (não `general-purpose`), para valer o modelo do arquivo.

## Fluxo de cada fase
1. **Diretor** → `docs/fases/faseN-escopo.md` (entra / fica de fora / critérios de aceite).
2. **Designer** (+ **Roteirista** para nomes, quando houver conteúdo) → `docs/fases/faseN-design.md`.
3. **Produtor** mostra o plano ao dono e **espera aprovação**.
4. **Programador** e **UI/UX** implementam (em paralelo quando não mexem nos mesmos arquivos).
5. **QA** → `docs/fases/faseN-qa.md`. Bugs voltam para quem fez.
6. **Diretor** → `docs/fases/faseN-revisao.md`.
7. **Produtor** apresenta ao dono como testar e espera aprovação para a próxima fase.

## Regras do PROMPT.md que valem sempre
Fases pequenas e jogáveis; nunca adiantar fases futuras; explicar em português simples;
dados separados da lógica; identidade 100% original.

## Alinhamento de telas (regra permanente do dono)
Toda mudança em tela/UI (ui/, scenes/, temas, fontes, textos que mudam largura) passa pela skill
`alinhamento-ui` (`.claude/skills/alinhamento-ui/`) antes de ser dada como pronta: declarar a intenção
(`ui_align`), rodar `tools/ui/ui_audit.gd`, olhar as capturas e corrigir até **0 problemas**.
Texto de botão centralizado, botões centralizados no seu espaço, janelas no meio, fileiras iguais,
nada cortado. O QA reprova a fase se o verificador acusar problema.

## Código grande: consulte o mapa antes (regra do dono, para gastar menos tokens)
- O estado do jogo é `scripts/game_state.gd` (núcleo, ~1.000 linhas) + módulos em `scripts/estado/`.
  **Leia primeiro `docs/codigo/mapa.md`** e abra só o módulo do assunto. Nunca leia o `game_state.gd` inteiro
  para achar uma regra: use grep pelo nome da função.
- A API pública não muda de lugar: telas e testes chamam `GameState.x()`. Função nova vai no módulo do assunto,
  com um repasse de uma linha no `game_state.gd`, e o mapa é atualizado.
- O verificador de telas segue o mesmo padrão: núcleo em `tools/ui/ui_audit.gd` e estados por fase em `tools/ui/audit/`.
- Refatoração que só move código prova que não mudou nada com `tools/refatoracao/foto.gd` (foto idêntica antes e depois).

## Testes
Toda janela de teste (ui_audit, cenas, scripts de QA com janela) abre **no segundo monitor** ou em
segundo plano, nunca na frente do dono: acrescente `--position 1950,40` ao comando do Godot
(o monitor 2 começa em x=1920). Testes `--headless` não abrem janela.
Testes automáticos nunca podem apagar o save real do dono: devem usar um caminho de
save próprio de teste (ou uma cópia isolada do projeto).
