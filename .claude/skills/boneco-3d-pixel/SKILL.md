---
name: boneco-3d-pixel
description: Gera sprites de personagem do Fightclicker (lutador, adversários, chefes, figurantes) em pixel art a partir de um boneco 3D com pele única e animação de mocap (Mixamo), renderizado de lado e pixelizado na paleta do jogo. Determinístico (mesma entrada = mesmos pixels) e em massa (personagem novo = um JSON de parâmetros). Use quando o dono pedir personagem novo, chefe novo, animação nova, refazer sprites, ou reclamar de braço/ombro deslocado, "cara de Lego", contorno grosso ou animação dura. Não abre o Blender na mão: tudo por script, headless.
---

# Boneco 3D → pixel art (padrão de arte dos personagens)

Por que existe: o gerador antigo (`tools/art/personagem_lib.gd`) monta o corpo com cápsulas rígidas e IK 2D de osso fixo.
Isso dá cara de Lego (membro só gira, junta não dobra) e erra golpe fora do plano (gancho passava a luva por cima da cabeça).
Aqui o esqueleto é 3D de verdade (mocap) e a pele é uma peça só por membro (metaball), então ombro não escorrega e joelho dobra.

Status (2026-12-18): **ligado no jogo** para o lutador (luta e garagem, com as 5 luvas e o guarda-roupa do discípulo) e para o
Seu Muralha. As outras folhas (agarrão, Muay Thai, minigames, cenas, demais adversários) continuam no desenho antigo.

## Onde fica cada coisa
| O quê | Onde |
|---|---|
| Scripts (esta skill) | `.claude/skills/boneco-3d-pixel/scripts/` |
| Fichas de personagem (corpo, cores, cabeça; `"herda"` copia de outra) | `tools/art/boneco3d/personagens/<nome>.json` |
| Biblioteca de clipes de mocap, comum a todos | `tools/art/boneco3d/clipes.json` |
| Que quadros do mocap viram cada folha do jogo (fps, contato, chão) | `tools/art/boneco3d/acoes.json` |
| Cabeças desenhadas, exportadas do código do jogo (não editar à mão) | `tools/art/boneco3d/cabecas.json`, por `dump_cabecas.gd` |
| FBX da Mixamo (sem pele, 30 fps) e renders | `tmp/` (fora do git; outro lugar = variável `BONECO_TMP`) |
| Folhas prontas | `assets/sprites/boneco3d/<ficha>/*.png` |
| Dados das folhas e chave de ligar | `assets/sprites/manifest_boneco3d.json` |

Os FBX não vão para o git (licença da Mixamo e repositório público): quem for gerar de novo baixa os arquivos listados em `clipes.json`.
O jogo não precisa deles nem do Blender, só das folhas prontas.
Blender: `D:\Program Files\Blender\blender.exe` (5.2), ou a variável `BLENDER`. Python com numpy e Pillow.

## Comandos (da raiz do projeto)
```bash
python .claude/skills/boneco-3d-pixel/scripts/run.py muralha               # ficha do jogo: render só dos quadros usados + exporta (~1,5 min)
python .claude/skills/boneco-3d-pixel/scripts/exporta.py muralha           # só cor, cabeça, fps ou luva mudou: sem Blender (segundos)
python .claude/skills/boneco-3d-pixel/scripts/run.py lutador jab hook      # ficha de estudo: clipes inteiros + folha de contato + conferência
python .claude/skills/boneco-3d-pixel/scripts/run.py lutador --so-pixel    # idem, sem Blender
```
Depois de exportar: `--import` do Godot, `tests/test_boneco3d.gd`, a suíte e `ui_audit` (skill `alinhamento-ui`). Commitar os `.import` novos.
`exporta.py` grava todas as fichas no mesmo manifest: rodar uma ficha por vez.

## Como entra no jogo
- `UiTema.manifest()` põe as folhas das fichas com `"ligado": true` por cima do `manifest.json`. `false` devolve a arte antiga daquela
  ficha, sem apagar nada. O `manifest.json` não é alterado.
- O exportador copia da folha antiga o que é do jogo (posição na sala, loop, dono) e calcula do 3D o que é do desenho: quadros, fps,
  pivô, `hit_frame`, `hit_point`, mãos, âncoras e `ground_frame`.
- Ficha com `"guarda_roupa": true` sai em: base + 4 luvas, discípulo pronto (`_disc`) e em camadas (`_disc_layered`) nas cores-chave do
  `DiscVisual`. O exportador monta as camadas e exige resultado igual, pixel a pixel, ao desenho feito de uma vez só.
- `acoes.json`: golpe começa `hit/fps` segundos antes do contato; manter esse tempo perto do antigo para não mudar a sensação do clique.
  O contato tem de ser o quadro mais esticado do trecho (conferido). Telas que pedem quadros por número fixo: ver `MINIMO` no teste.
- Garagem: mesmo boneco a 35 px/m (`lutador_sala`). `alvo` desloca o pivô para a luva encostar no saco, igual na parada e nos golpes.
  A corda 3D vai para as folhas `rope_*`: tudo na camada da frente (o render já escondeu o que passa atrás) e a de trás vazia.

## Como o pipeline funciona
1. **Blender headless** (`build_render.py`): importa o esqueleto do `base_fbx`; monta o corpo por **famílias de metaball**
   (tronco, cada braço, cada perna: junta lisa dentro da família, nada funde entre famílias); pesos automáticos;
   material por face pelo osso dominante (regata = Spine*, calção = quadril até `shorts_len` da coxa; acima de `Neck - neckline` é sempre pele).
   O trapézio tem o peso do pescoço passado para o Spine2 (senão balança junto com a cabeça).
   Peças rígidas por osso: cabeça/cabelo/nariz/orelha (material `head`, só servem de volume), luvas + punho, tênis + sola.
2. Para cada clipe: aplica a action do FBX no mesmo esqueleto (nomes Mixamo batem), trava o deslocamento (`root_lock`),
   renderiza em **Cycles 1 amostra, sem filtro** 3 passes em supersample x4: id de material (cores puras), normal na câmera,
   profundidade. Câmera **ortográfica de lado**, personagem olhando para a direita, pivô igual ao do jogo (`[56, 98]` em 112×104).
   O deslocamento da câmera é arredondado para pixel inteiro (corpo parado não treme).
   Grava marcadores projetados por quadro (`head`, `head_top`, luvas; `[x, y, profundidade]`) no `meta.json`.
3. **Pixelização** (`pixelize.py`, Python do sistema com numpy/PIL): bloco 4×4 → 1 px (material mais frequente, olho tem prioridade),
   luz em 3 faixas (4 nas rampas de 4 cores), **lado de lá do corpo um tom abaixo** (`far_m`), linha interna onde a profundidade salta
   (`inner_line_m`), contorno ink de 1 px por fora. **Paleta = `tools/art/pixel_lib.gd`** (lida de lá; nunca copiar cores).
4. **Cabeça desenhada**: o volume 3D da cabeça é apagado e no lugar entra o mapa `HEAD_SIDE` 14×14 do jogo
   (cabeça da ficha em `cabecas.json`, com a expressão: `"face": "pain"` no clipe), carimbado no marcador
   `head`, girado em degraus de 15° pela direção `head`→`head_top` (reta abaixo de 10°). Luva mais perto que a frente da cabeça fica por cima.
   O lado do rosto vem de `head`→`head_front` (marcador só para a frente; **não usar `eye`**, que fica na lateral da cabeça e
   inverte o lado quando a cabeça rola). Espelha quando cima×frente inverte o sinal com o perfil bem definido (>30° na tela e frente
   mais de lado que para a câmera); senão segura o lado do quadro anterior. Decidido no clipe inteiro de uma vez (não pisca).
   Topo da cabeça apontado para a câmera: "cima" sai da frente girada 90°.
   Giro do carimbo: silhueta e sombras por RotSprite (Scale2x 3× = 8×, gira, amostra o centro de cada pixel), que mantém
   nariz, cabelo e contorno sem pixel solto. Traços (olho+sobrancelha, boca, orelha = peças de pixels vizinhos) giram como
   peças rígidas: o centro gira pelo ângulo todo, o desenho só em passos de 90°. Girar pixel a pixel deixava a boca torta e o
   olho solto da sobrancelha; supersample por maioria comia o nariz. Folha de conferência: todos os carimbos usados.
   Marcador novo sem render: `run.py ... --so-meta` (Blender só recalcula o `meta.json`, ~1 min para 40 clipes).
   Conferência automática (`scripts/confere.py`, o run.py roda no fim; grava `out/<nome>/confere.json`): sem olhar imagem,
   pelos marcadores, reprova clipe que não começa/termina na guarda (ataque, bloco, esquiva, reação), golpe que não vai
   pra frente, luva acima do olho e atrás da cabeça, rosto virado pra trás em pé, salto da cabeça entre quadros,
   boneco encostando na borda e contato fora da luva desenhada. Rodar SEMPRE antes de gerar em série ou exportar;
   clipe com problema não vai pro jogo (troca o mocap ou ajusta por pose). Limites em `LIM` no topo do script.
   Impacto do golpe = quadro em que a luva vai mais à frente da cabeça (horizontal). O pixelize força esse quadro como
   pose-chave (antes ele podia ficar de fora e o soco aparecia curto) e grava `strip.json` com frames, fps, `hit_frame`
   (índice na tira) e `hit_point` (centro da luva), os mesmos campos do manifest do jogo.
   Tocar no clique: o jogo NÃO pode tocar o golpe inteiro (impacto a 0,5–1 s; a 3 cliques/s nenhum soco chega). Tocar
   "guiado": começa 2 poses antes do impacto, impacto rápido, volta acelerada pelo ritmo e interrompida pelo próximo clique.
   `face` pode ser nome fixo ou linha do tempo `[[0,"normal"],[0.2,"effort"],[0.8,"normal"]]` (segundos do clipe).
   Expressões de perfil: as do jogo (`normal`, `pain`, `tired`, `ko`, `joy`) + `effort` (no pixelize.py; o json pode somar em `faces`).
   Padrão usado: golpe = effort em volta do pico da luva; bloco = effort; reação = pain; queda = pain até a cabeça chegar ao chão, depois ko.
5. **Ritmo de sprite**: o Blender renderiza a 15 fps (`step` 2), o pixelize escolhe **poses-chave** (Douglas-Peucker sobre luvas+cabeça,
   `keys_per_s` 6) e monta a tira a **12 fps com seguras** (chave repetida até a próxima). A tira toca em fps fixo no jogo.

## Personagem novo (em massa)
Crie `tools/art/boneco3d/personagens/<nome>.json` com `"herda": "lutador"`, `"acoes": "luta"`, `"head": "<cabeça de cabecas.json>"` e
`"exporta": {"prefixo": "opp_x_", "vira": true, "ritmo": 0.82}`; `"so"` limita as ações. Depois mexa só em números e cores:
- `body`: `height_scale`, `belly`, raios (`chest`/`waist`/`hips` = [meia largura, meia profundidade]; membros = [raio início, fim]),
  `head`, `glove`, `shoe`, `hair` (`up`, `back`, `scale`), `shorts_len` (comprimento do calção na coxa), `waist_h` (altura do cós ou cinturão). Raios em metros; `mb_scale` compensa o metaball (1,7).
- `materials`: rampas escuro→claro com nomes da paleta do jogo (`sk0..sk2`, `br0..br3`, `r0..r3`, `b0..b2`, `g0..g3`, `y0..y2`, `ink`, `d1`, `d2`...).
- `brow` (opcional em `materials`): cor da sobrancelha; padrão = tom base do cabelo.
Exemplo pronto: `muralha.json` (pesado, grisalho, cinturão), feito só com parâmetros.

## Animação nova
Baixar da Mixamo com o personagem padrão (Y Bot): **FBX Binary, Without Skin, 30 fps, Keyframe Reduction none, In Place se tiver**.
Salvar em `tmp/mocap/mixamo/` e adicionar em `clipes.json`. Um conjunto serve para todo personagem.
A Mixamo não tem API oficial: não automatizar por token. Funciona pilotar o Chrome do dono (Claude in Chrome, logado, com o ok dele):
busca por URL `https://www.mixamo.com/#/?page=1&query=<termo>&type=Motion%2CMotionPack`, clica no card, DOWNLOAD, confere o diálogo
(Without Skin fica salvo entre downloads) e DOWNLOAD de novo; o arquivo cai em `Downloads` com o nome da Mixamo. ~30 s por animação, sem CAPTCHA (2026-11-13).
Mapa clipe do jogo → FBX: ver `clipes.json`. "Cansado" não existe na Mixamo.
**Não escolher pelo nome**: "Center Block" é desvio de cima, "Kneeling Down" não ajoelha. Baixe 2–4 candidatas por clipe
(arquivo `<clipe>_b <nome Mixamo> <apelido>.fbx`, clipe `<clipe>_b` no json), renderize só elas e mostre ao dono ao lado do sprite do jogo.
Alternativas para variar golpe (jab_b, heavy_b, hook_b…) seguem o mesmo nome. Crítico e contra-ataque no jogo usam o `heavy`
(`scripts/game_state.gd`); um crítico próprio (`crit_a`) só entra se o jogo ganhar essa animação.

## Pose montada (animação que a Mixamo não tem, ex.: bloco)
Clipe com `"pose"`: pernas/tronco do `fbx` base, e os ossos de `bones` puxados para a rotação de outro fbx num quadro, com peso
e empurrão por chave (`[quadro, peso 0-1, empurrão px]`, interpolado). `"ik": {"Left": [frente, cima, lado], "Right": [...]}`
(metros a partir do centro da cabeça) puxa cada pulso para o ponto, partindo da pose da doadora (sem polo: o cotovelo fica onde ela pôs).
Guarda = **as duas luvas lado a lado, um pouco à frente da cara** (dono, 2026-11-17); luva cruzando por cima da outra não é guarda.
Bloco: `Fighting Idle` + braços do `Center Block` (quadros 17–27, luvas lado a lado à frente do rosto; o tronco dele é que lia como
esquiva, e a pose descarta o tronco) + IK. Variantes: `block_media` (luvas na altura dos olhos, mais perto do jogo), `block_alta`,
`block_queixo` (colado na cabeça). Fecha em 2 quadros, empurrado 2 px, segura e volta.
Não é desenho por script: a anatomia continua vindo do corpo 3D. O render reavalia a action, por isso o build solta a action nos
quadros posados (senão a pose some). Serve também para `tired` (guarda baixa) e para quadros de impacto.
Clipe que **lê como esquiva** vai para `dodge_*` mesmo que a Mixamo chame de block (`Center Block` = `dodge_d`).

## Regras do padrão (o que já foi decidido iterando)
- Contorno **ink** (o `selout` sumia no fundo escuro do jogo).
- Cabelo bem mais escuro que a pele (`["ink","br0","br1"]` no lutador): rampa clara de cabelo se confunde com pele.
- Regata com sombra clara (`["g3","cream","white"]`): cinza `g2` ficava sujo.
- Rosto nunca vem do 3D: 14 px de cabeça não seguram olho/nariz renderizados. Sempre o mapa desenhado do jogo (mesmo rosto do jogo atual).
- "Parece objeto animado" = movimento contínuo demais. Remédio: poses-chave com segura (12 fps), não só baixar fps uniforme
  (baixar fps uniforme pula o quadro de impacto). Câmera em pixel inteiro.
- Normal da câmera do Blender vem com **z para dentro da tela**: o pixelize inverte. Se a luz parecer vir de trás, é isso.
- Caminhos para o Blender sempre absolutos (relativo ele grava em lugar nenhum).
- Determinismo verificado: rodar duas vezes dá `strip.png` idêntico byte a byte (os passes crus mudam só metadado).

## Loops e corda
- Clipe com `"keys": "todas"` (corrida, corda) não passa pela segura de poses-chave (que só olha luvas e cabeça e picotava as pernas):
  sai todo quadro-fonte no fps do mocap (15). `strip.json` ganha `src` (quadro-fonte de cada quadro do strip).

## Câmera girada e corda 3D (garagem, teste de 2026-11-18)
- `render`: `cam_yaw` (graus em volta do corpo, para o lado da frente), `cam_pitch` (graus olhando de cima), `cam_dist` (m; com ele a
  câmera é em perspectiva, a escala no plano do pivô continua `px_per_m`). Sem esses campos = perfil ortográfico, que é o do jogo
  (o dono vetou 3/4 em 2026-11-18).
- Clipe com `"corda": true` ganha uma corda 3D no Blender (curva com espessura `corda_mm`, presa nas luvas, fase pelo pulo do quadril):
  fica na frente ou atrás do corpo sozinha e funciona em qualquer câmera. Material `rope` (rampa no json); no pixelize a corda ganha
  o bloco com 2 subpixels (senão some).

## Corte da roupa (regata, camiseta, sem camisa)
- O render separa o tronco em regiões fixas da pose de repouso (não pelo osso de maior peso: perto do ombro manda o osso do ombro
  e a regata virava tomara que caia): `shirt` (corpo + alças), `collar` (cava e decote), `sleeve` (deltoide + manga curta até `sleeve_len`).
- Medidas no `body`: `strap` [de, até] m do meio do corpo (alça), `armhole` (m abaixo da junta do braço), `scoop_front`/`scoop_back`
  (decote, m abaixo do pescoço). Pescoço = perto do meio, acima do `Neck`; o alto do trapézio mais pro lado é onde passa a alça.
- `collar` e `sleeve` são pele se a roupa não disser nada (regata). Camiseta = ficha com `collar` e `sleeve` na rampa da camisa.
  Tudo no pixelize, sem Blender: um render serve regata, camiseta e sem camisa.

## Pendências conhecidas
- Proporções seguem o esqueleto realista da Y Bot; a cabeça já é aumentada, mas não há encolhimento de perna/tronco (ficar mais "fofo" exigiria escalar ossos).
- Cansado (`tired`) não existe na Mixamo: usa a guarda curvada do `hit_body` com o rosto `tired`.
- Calça ou calção comprido: é medida da ficha (`shorts_len`), ainda não é peça do guarda-roupa do jogo.
- Faltam no 3D: agarrão, Muay Thai, minigames, cenas, gestos e os outros adversários.
