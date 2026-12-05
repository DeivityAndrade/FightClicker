# Polimento 2: escopo

Diretor de Jogo, 2026-12-04. Branch `polimento-2` (da main com a 8b inteira, PR #74).
Base: `PROMPT.md`, `docs/propostas/minigames-novos-ideias.md` (decisões do dono de 2026-12-02), `polimento1-*.md`,
`fase8b4-revisao.md` (P1–P7), `fase8b3-revisao.md`, `fase8b2-revisao.md`, `docs/estado-atual.md` e pedidos novos do dono.

## Objetivo
Trocar o minigame que o dono achou ruim (Panfletagem) por um que se entende sozinho, dar a cada arte um minigame com o seu verbo
e fechar as pontas soltas da 8b, **sem abrir sistema de fase futura**.
**Sensação:** "quando o Osmar me chama, eu sei o que fazer em 2 segundos, e cada arte tem a sua graça; o Açougueiro ficou um chefe de verdade".

## Regras que valem em todas as subfases
- Minigame **sempre opcional**, em **tela própria**, chamado pelo convite do Osmar. Ignorar e ir não custam nada. Relógio da campanha parado.
- **Ritmo de convites igual ao de hoje** (~1 a cada 4 min de sala). Mais minigames = mais variedade, **não** mais interrupção.
- **Teto de 10%** (em dias de campanha, regra do dono) somando todos os minigames, medido com **24 jogadores**.
- 1 tela de instrução com **1 frase**. Primeira vez mais lenta (velocidades nos dados).
- Lógica pura em `scripts/minigame_*.gd`, números em `data/minigames.json`, simulador do Designer, casos exatos.
- Sem sangue nem dor exagerada nos minigames: o erro é cômico.
- Cada subfase fecha com: `run_tests` verde, `ui_audit --estrito` = 0 problemas, placar de `ignore` sem subir, save antigo abrindo.

## Ordem das subfases
| # | O quê | Por que nesta posição |
|---|---|---|
| **P2a** | Ferramentas de teste e limpeza: botão de som, saves do Ringue, `test_fase4`, `ignore`, pendências pequenas | Barato, sem mexer em número, e deixa o dono e o QA testarem o resto mais rápido |
| **P2b** | Açougueiro: momento mais legível, acabamento da folha, medida do Clinch | Fecha a 8b enquanto o Designer desenha os minigames. Pode correr em paralelo com o P2a |
| **P2c** | Demonstração na praça no lugar da Panfletagem | É a troca 1 por 1 (mesma vaga de convite). Tira logo o que o dono não gostou |
| **P2d** | Aparador (Muay Thai) + alternância dos convites | O mais simples e o mais "clicker". Cria a regra de alternar os convites, que os outros dois reaproveitam |
| **P2e** | Na Medida (Boxe) | Usa a alternância já pronta |
| **P2f** | Pegada (Jiu-jitsu) | A sensação mais difícil de acertar fica por último, com tudo o mais estável |

Cada subfase é um PR, testado pelo QA e jogável sozinho.

---

## P2a: ferramentas de teste e limpeza
**Entra**
- **Som ligado/desligado (pedido do dono).** Hoje só dá para testar sem som com `--audio-driver Dummy`. Entra um botão **SOM: LIGADO / DESLIGADO**
  em OPÇÕES, guardado em `user://opcoes.cfg`, que vale para música, efeitos e vozes. Ver decisão 4.
- **Saves de teste do Ringue (pedido do dono)**, no padrão de `tools/teste/` (`criar_save_*.gd` + `jogar_teste_*.ps1`), com save isolado:
  `-Lobo` (Ringue recém-aberto, degrau 1), `-Vampiro` (degrau 2), `-Campeao` (degrau 3 aberto, capuz pronto) e `-Desafio` (atributos x1,25 para o raro).
- **P6:** `test_fase4` com folga de tempo, ou rodando isolado no `run_tests`, para não falhar em paralelo.
- **P5:** placar de `ignore` de 14 para ≤ 12, para ter folga antes da 9.
- **Pendência da 8b2:** cartaz do James e placa do complexo **atrás do painel**; estante de cinturões/pôster nacional do mockup com lugar visível
  (ou registro de que não cabem).
- **B3 do P1:** limitar o Metrônomo carregado por `metronomo_cap()` no `save_validacao.gd`.

**Fica de fora**
- Volume por canal (música/efeitos/vozes separados) e sons novos: Fase 13 (sons). Ver decisão 4.

**Critérios de aceite**
1. Com SOM DESLIGADO, nenhum som toca no menu, na sala, na luta, nas cutscenes e nos minigames; a escolha volta igual ao reabrir o jogo.
2. Cada save de teste do Ringue abre no ponto prometido em ≤ 1 min (do comando ao Ringue na tela), sem tocar no save real do dono.
3. `run_tests` verde 3 vezes seguidas em paralelo (o `test_fase4` não falha mais por tempo).
4. Placar de `ignore` ≤ 12; `ui_audit --estrito` = 0.
5. `foto.gd`: foto idêntica à main (só a tela de OPÇÕES muda).

**Quem faz:** Programador (som, saves, testes, B3) · UI/UX (botão, `ignore`, cartaz) · QA.

---

## P2b: o Açougueiro fechado (itens P1, P2, P3 da revisão 8b4)
**Entra**
- **P2:** no momento das correntes, um **foco de luz nele** quando a luz volta e o "mais perto" um pouco maior. Continua só visual.
- **P3:** acabamento da folha: dobras do avental quadro a quadro, rede da touca, correntes balançando com mais quadros.
- **P1:** medir o Clinch contra o campeão com o **vetor de quem joga Clinch**. Se < 25%, trava do Clinch 0,5 → ~0,6 em `data/ronda.json`, sem código.

**Fica de fora**
- Força total do Açougueiro (mexe nas 6 artes). Remedir tudo com a 2ª arte: Fase 9.
- **P7** (27% "nunca até a 20ª"): só se o dono disser que sentiu falta. Ver decisão 6.

**Critérios de aceite**
1. Numa captura do quadro em que a luz volta, o Açougueiro está iluminado e visivelmente mais perto (o dono reconhece o momento sem explicação).
2. A luta, o sorteio e a chance não mudam: `foto.gd` idêntica, salvo a trava do Clinch se ela mudar.
3. Pular com ESC no meio do momento não dá pulo nem vão (prova em captura do quadro 0 e da saída).
4. Se a trava mudar: Clinch ≥ 25% na prévia de quem acabou de chegar e as outras 5 artes continuam em 30–51%; T14 e `teto` refeitos.
5. Folha nova no estilo e no acabamento do resto do elenco (regra "nada feito às coxas"); `ui_audit --estrito` = 0.

**Quem faz:** Artista de Personagens + Diretor de Arte · UI/UX (foco/encaixe) · Designer (medida) · Programador (T14) · QA.

---

## P2c: Demonstração na praça (substitui a Panfletagem)
**Entra**
- Convite novo do Osmar, **sem arte**, na mesma vaga e no mesmo ritmo da Panfletagem: a escola quebra tábuas na rua para chamar alunos.
- Verbo próprio: **segurar para carregar a força e soltar no ponto**. A pilha cresce a cada acerto: tábua → telha → tijolo.
- Herda o prêmio da Panfletagem: **FAMA** e a pista do vulto (marco `black_cat_rumor_heard`): o vulto mascarado aparece no meio do público.
- **Save antigo:** quem tinha Panfletagem em andamento ou nível subido abre sem perder nada (nível, fama e pista passam para a Demonstração).
- A Panfletagem sai do jogo (tela, convite, textos).

**Fica de fora**
- Pilha absurda ("coisas impossíveis"): Fase 10, com o elenco absurdo.
- Plateia que muda por local além do que já existe: Fase 13.

**Critérios de aceite**
1. Um jogador que nunca viu entende o que fazer só com a frase de instrução e acerta a 1ª tábua na 1ª tentativa (teste do QA "sem ler o design" + confirmação do dono).
2. A FAMA por minuto de minigame fica na faixa da Panfletagem (±10%, simulador); a pista do vulto aparece no mesmo ponto da campanha (campanha 2+).
3. Quem ignora todos os convites: `foto.gd` idêntica à main.
4. Save antigo com a Panfletagem a meio (QA cria 3 saves: sem nível, com nível, com a pista) abre sem perder nada.
5. Teto ≤ 10% com 24 jogadores; `ui_audit --estrito` = 0.

**Quem faz:** Designer + Roteirista · Diretor de Arte (praça, tábuas, público) · Programador · UI/UX · QA.

---

## P2d: Aparador (Muay Thai) e a alternância dos convites
**Entra**
- O treinador levanta os **aparadores**; cada um é um alvo que dura ~1 s. O lugar diz o golpe: alto = soco, meio = cotovelo, baixo = canela,
  peito = joelhada (golpes da 7b já existem).
- Acerto = golpe limpo, número grande; fora = golpe comum. Acertos seguidos aceleram e sobem o bônus. 3 canelas seguidas = **CHUTE RODADO**.
  Alvo de ouro raro vale 3. ~30 s. SAIR leva o que já fez.
- Prêmio: treino nos atributos da arte + **AQUECIDO** na próxima luta, como o Choque.
- **Alternância:** o Osmar continua chamando no mesmo ritmo; quem é do Muay Thai passa a receber Choque **ou** Aparador **ou** Demonstração.
  A regra (ordem, sorteio ou "o menos jogado") é do Designer, ver decisão 2.

**Fica de fora**
- Parceiros que crescem com a campanha além do Osmar e dos alunos que já existem: ver decisão 3. Parceiros absurdos: Fase 10.
- Golpes novos de Muay Thai.

**Critérios de aceite**
1. O jogador entende em ≤ 5 s (1ª vez mais lenta) e faz ≥ 10 acertos na 1ª partida (robô "jogador médio" do QA).
2. Convites por hora de sala iguais aos da main (simulador); nenhum convite novo para quem não tem Muay Thai.
3. Quem ignora os convites: `foto.gd` idêntica à main.
4. Teto ≤ 10% com 24 jogadores, somando tudo; AQUECIDO não acumula (1 por luta).
5. `ui_audit --estrito` = 0 (alvo perto da borda, 1ª vez, alvo de ouro, fim).

**Quem faz:** Designer · Diretor de Arte + Artista (aparadores, poses) · Programador · UI/UX · QA.

---

## P2e: Na Medida (Boxe)
**Entra**
- Os dois de lado, como na luta. Barra de tempo: ponteiro vai e volta; **verde = brecha na guarda** (muda de lugar e tamanho), amarelo = jab,
  vermelho = ele bloqueia e devolve (perde um pouco de fôlego, de forma cômica).
- 3 verdes seguidos carregam o **DIRETO** (knockdown com contagem cômica do Osmar). O parceiro às vezes finta (o verde pisca e muda).
- Formato: ver decisão 1. Prêmio e alternância iguais ao P2d.

**Fica de fora:** golpes novos de Boxe; parceiros absurdos (Fase 10).

**Critérios de aceite:** os mesmos 1–5 do P2d, trocando "Muay Thai" por "Boxe", mais: a finta aparece no máximo 1 vez a cada 3 trocas na 1ª vez,
e quem clica sempre no meio da barra não tira nota máxima (simulador).

**Quem faz:** Designer · Artista (poses de sparring) · Programador · UI/UX · QA.

---

## P2f: Pegada (Jiu-jitsu)
**Entra**
- Os dois **no chão** (animação do P1a: raspar, passar, montar, finalizar) e uma barra vertical. Segurar o clique sobe a sua faixa, soltar desce.
- Faixa em cima do marcador enche a posição; fora, esvazia. Cheia = sobe: guarda → passagem → montada → finalização. Esvaziou = ele raspa.
- **Melhor de 3.** Prêmio e alternância iguais ao P2d. O Choque do JJ (segurar/soltar) continua.

**Fica de fora:** posições novas de chão; parceiros absurdos (Fase 10).

**Critérios de aceite:** os mesmos 1–5 do P2d, trocando para "Jiu-jitsu", mais: o robô "jogador médio" vence ≥ 1 rodada em 2 de 3 partidas,
e a partida inteira dura ≤ 45 s.

**Quem faz:** Designer · Artista (encaixe das poses de chão) · Programador · UI/UX · QA.

---

## Fica de fora do Polimento 2 inteiro
- 2ª arte, híbridos, liga mundial, remedir as travas do Açougueiro com um "jeito" a mais: **Fase 9**.
- Parceiros absurdos, pilha absurda da Demonstração, arte do Gato Preto, urso: **Fase 10**.
- Karatê: não entra (decisão do dono). Uma 4ª arte, se vier, ganha verbo próprio na Fase 9.
- Offline, sons novos, volume por canal, conquistas: **Fase 13**.
- Legado sobrando depois da ELITE (D2 da 8b2): **Fase 9**.

## Riscos
- **Teto de 10%:** 3 minigames a mais com AQUECIDO. Se passar, o primeiro corte é o treino por partida, não o AQUECIDO (é o que o jogador sente).
- **Alternância confusa:** o jogador não sabe qual minigame vem. O balão do Osmar tem de dizer o nome e mostrar o ícone.
- **Pegada é "pescaria":** sensação difícil; se o P2f atrasar, o P2c–P2e saem sem ele.
- **Identidade:** mecânicas genéricas, mas nomes, telas e parceiros são nossos. Nada de barra de pescaria com peixe nem de pênalti.
- **`ignore`:** 4 telas novas não podem somar `ignore`.
- **Foto idêntica** só vale para quem ignora convites; para quem joga, o Designer lista o que muda de propósito.

## Decisões do dono
O doc de minigames não numera as decisões em aberto; li estas três como as que ficaram pendentes:
1. **Na Medida: 3 trocas de 10 s ou 30 s corridos?** Recomendo **3 trocas de 10 s**: cada troca tem começo e fim, cabe o DIRETO e a finta, e combina com "melhor de 3" da Pegada.
2. **Como os convites se alternam** (Choque, minigame da arte e Demonstração)? Recomendo **revezar em ordem** (o que foi jogado ou ignorado por último vai para o fim da fila). Previsível e justo; sorteio pode repetir o mesmo 3 vezes.
3. **Parceiro que cresce com a campanha** (vizinho na garagem, alunos na academia, sparrings no regional/nacional)? Recomendo **entrar só a troca de rosto e a dificuldade por local**, com personagens que já existem; parceiros novos e absurdos ficam para a Fase 10.

Pedidos novos:

4. **Som:** recomendo **um botão só, SOM LIGADO/DESLIGADO, em OPÇÕES**. Volume por canal fica para a Fase 13. Quer também uma tecla de atalho (ex.: M) durante o jogo?
5. **Saves de teste do Ringue:** os 4 pontos (`-Lobo`, `-Vampiro`, `-Campeao`, `-Desafio`) bastam?
6. **P7 (27% nunca vencem o campeão até a 20ª campanha):** jogando, você sentiu falta de vencer o Açougueiro? Se não, fica como está.
7. **Ordem:** pode ser Demonstração (P2c) antes dos três minigames de arte, para tirar logo a Panfletagem?

## Resumo para o Produtor
- Polimento 2 em 6 subfases: P2a (som, saves do Ringue, testes, limpeza), P2b (Açougueiro fechado), P2c (Demonstração no lugar da Panfletagem), P2d (Aparador + alternância), P2e (Na Medida), P2f (Pegada).
- P2a e P2b podem correr juntos e não mexem em número; o Designer desenha os minigames nesse meio-tempo.
- Regra fixa: minigame opcional, tela própria, convite no mesmo ritmo, teto ≤ 10% com 24 jogadores, quem ignora = foto idêntica.
- 7 decisões para o dono; as principais são o formato do Na Medida, a alternância dos convites e o botão de som.

## Decisões do dono (2026-12-04)
- Plano e ordem P2a → P2f: **aprovados**.
- Na Medida: **3 trocas de 10 s**.
- Convites (Choque, minigame da arte, Demonstração): **sorteio** (não revezar em ordem). O número de convites continua o de hoje.
- **Som: NÃO entra no Polimento 2.** O dono quer o som numa tela de configurações mais adiante. Sai do P2a.
- Saves do Ringue (4 pontos) e parceiro só com rosto/dificuldade por local: seguem a recomendação do Diretor.
- P7 (27%): fica parado até o dono jogar.
