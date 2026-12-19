# Expandir de 2 para 4 jogadores — análise de viabilidade (2026-12-17)

**Veredito: viável.** O jogo (SWF, ActionScript 3) decompila por completo e **pode ser recompilado**: o ciclo exportar → editar → reimportar → rodar no Ruffle foi validado (SWF com `Game.as` recompilado, sem mudança funcional, rodou o fluxo título → configurações → personagem → partida).

## Ferramenta (JPEXS FFDec 26.6.0, Java 21)
```
# baixar: github.com/jindrapetrik/jpexs-decompiler/releases (ffdec_26.6.0.zip) e descompactar
java -Djava.awt.headless=true -jar ffdec-cli.jar -export script OUT assets/1123.swf      # 470 scripts .as em ~10 s
java -Djava.awt.headless=true -jar ffdec-cli.jar -importScript assets/1123.swf NOVO.swf PASTA_COM_SOMENTE_OS_.as_EDITADOS   # mantém a estrutura de pastas (ex.: PASTA/actionSprite/Game.as)
```
Os `.as` exportados têm fim de linha CRLF. O SWF editado entra no app trocando `assets/1123.swf` (o `tools/embed-assets.mjs` o embute). Não versionar o resto dos `.as` exportados (conteúdo de terceiros): versionar só os arquivos **modificados** (pasta `swf-src/`, a criar) + um script que aplica o patch.

## Como o jogo funciona (relevante)
- `actionSprite/Person.as`: um jogador **humano** = uma instância com **teclas próprias** (`_leftKey/_rightKey/_upKey/_downKey/_bombKey`) — já é genérico por instância.
- `actionSprite/Game.as` → `robotInit()`: cria **um `Player` para P1** (`_uiManager.onePRobot`) e **outro para P2** só se `twoPRobot != -1`; os personagens restantes (de 4) viram robôs de IA (`enemiesNum`). `resetKey()` liga as teclas (P1/P2 vindas de `uiHowToPlay`). `_robotPosArr` tem **4 posições iniciais** e o HUD já tem **4 painéis** (rosa, azul, verde, laranja).
- Há uma distinção 1P/2P espalhada em: `Game.as` (~59 pontos: `_playerNum > 1`), `ui/UiManager.as` (85), `ui/HowToPlay.as` (105, remapeamento de teclas), `ui/TwoPScore.as` (40), `ui/TwoPKill.as` (32), `ui/CharacterSelect.as` (32), `ui/ScoreList.as`, `ui/GameSettings.as` (PLAYERS 1/2), `ui/TwoPGameOver.as`, `bomb_it_Edition_04_fla/ctrlField_245.as`.

## Plano em etapas (cada uma testável no Chromium headless)
1. **Motor**: `robotInit`/`resetKey` para até 4 humanos (personagens distintos, teclas P3/P4, IA preenche o resto); `Game` tratando `_playerNum` 1–4; **sem mexer na UI** (forçar 4P por um parâmetro/ExternalInterface só para teste). Critério: 4 personagens humanos se movem e botam bomba com 4 conjuntos de teclas distintos.
2. **Teclas/entrada**: P3/P4 (ex.: IJKL+Enter(num) e setas do numpad ou outras) + mapeamento dos 4 gamepads em `src/app/bridge.js` (hoje: 1 pad = 1P; 2 pads = P1 WASD+Espaço / P2 setas+Enter).
3. **Configurações**: botões PLAYERS 3 e 4 (criar por código: `Sprite`/`TextField`, sem depender de novos ativos gráficos) + `enemiesNum` coerente (4 − humanos) + atualizar `NAV_SCREENS.settings` e a assinatura de tela.
4. **Escolha de personagem** com até 4 seletores (cores/rótulos P1–P4) — `CharacterSelect.as` é a parte mais acoplada à arte.
5. **Placar e fim de partida** (`TwoP*` → 4 jogadores) e HUD com rótulos P3/P4. MVP aceitável: reaproveitar o layout de 2 e listar o resto em texto.
6. Documentar no `docs/SCREENS.md`, `CHANGELOG.md`, `PROJECT_STATUS.md`; testes `dev/headless/`.

## Riscos
- O compilador interno do FFDec pode falhar em classes grandes (`Game.as` compilou; confirmar em `UiManager`/`CharacterSelect`). Plano B: editar o P-code (`-deobfuscate`, GUI) ou recompor só as classes pequenas.
- Falta de arte para P3/P4 (rótulos, setas, botões): contornar desenhando por código.
- 4 jogadores no mesmo teclado/gamepad exigem 4 esquemas de teclas sem conflito com a ponte (`bridge.js`), os menus (`nav`) e o Ruffle (limite de teclas simultâneas do teclado físico).
- Conteúdo de terceiros: manter o repositório privado e não publicar o SWF editado.

---
## Andamento
### Etapa 1 (motor) — **concluída** (2026-12-17)
- Arquivos modificados do SWF em `swf-src/` (`actionSprite/Game.as`, `actionSprite/ui/UiManager.as`); `tools/build-swf.sh` os aplica sobre `assets/1123.swf` com o FFDec e gera **`assets/1123-4p.swf`** (o `tools/embed-assets.mjs` usa esse arquivo se existir; `SWF=orig` força o original). O SWF gerado está versionado para quem não tem Java/FFDec.
- `UiManager.playerNum`: se o modo é multijogador (PLAYERS=2) e o parâmetro de carga **`players`=3 ou 4** existe, vira 3 ou 4 humanos. No app: abrir com **`?players=4`** (a ponte repassa como flashvar) e escolher PLAYERS 2 nas configurações.
- `Game.robotInit`: P3 e P4 recebem automaticamente os personagens que sobraram (P1/P2 escolhem normalmente); `enemiesNum` é limitado a `4 − humanos` (4P = 0 robôs, 3P = no máximo 1).
- Teclas: **P3 = I J K L + O (bomba)**, **P4 = T F G H + R (bomba)**, fixas por enquanto (sem remapeamento). `bridge.js` ganhou essas teclas na tabela `KEYS`.
- HUD: os 4 painéis aparecem ativos (P3/P4 usam o quadro do P2; rótulos "P3/P4" ainda não existem).
- Teste (`dev/headless/p4.mjs`): 4 humanos iniciam a partida; P1, P3 e P4 se movem e P3/P4 soltam bombas com as teclas novas; 3P = 3 humanos + 1 robô; 1P e 2P (dois gamepads) seguem iguais.
### Limitações conhecidas (próximas etapas)
- Só acionável por `?players=3|4` (não há botões PLAYERS 3/4 nem seletores de personagem P3/P4).
- Os gamepads 3 e 4 ainda não têm mapeamento na ponte (só teclas).
- Placar e telas de fim usam o layout de 2 jogadores (mostram só P1 e P2).
- A escolha de personagem mostra 2 seletores; P3/P4 pegam os que sobram.

### Etapas 2 e 3 (gamepads 3/4 + botões PLAYERS 3/4) — **concluídas** (2026-12-17)
- **Configurações** (`swf-src/actionSprite/ui/GameSettings.as`): botões **PLAYERS 3 e 4** desenhados por código (sem arte nova) ao lado do "2"; os botões de inimigos passam a respeitar `máx = 4 − jogadores` (3P: só 1 — e 0 fora do Arcade; 4P: só 0). Os botões "2" e "1" de inimigos não têm quadro de "desabilitado" na arte: ficam transparentes (alpha 0,35). Trocar de modo reaplica os limites. Voltar para 1P/2P restaura tudo.
- **HUD** (`UiManager.as`): P3/P4 são reconhecidos pelos personagens que sobram (mesma regra do `Game.robotInit`) e ficam com o painel normal (antes ficavam esmaecidos, porque o HUD é montado antes de `robotInit`).
- **Ponte** (`src/app/bridge.js`): gamepad 3 = **IJKL + O**, gamepad 4 = **TFGH + R**; com 3 ou 4 controles a dica mostra os esquemas. `NAV_SCREENS.settings` ganhou `PLAYERS 3` (índice 20) e `PLAYERS 4` (21); assinatura `SET_SIG` refeita (24 pontos; 1,0 com 1–4 jogadores; 0,58 com a lista de temas aberta).
- `?players=3|4` continua existindo só como atalho de teste.
- Teste: `dev/headless/p4ui.mjs` (4 gamepads falsos: título → PLAYERS 4 → personagens → partida; P1/P3/P4 se movem, P3/P4 soltam bomba), `settest.mjs` (22 botões de foco), `s34.mjs`/`cap4.mjs`.
### Pendente
- Escolha de personagem para P3/P4 (hoje automática: os que sobram); rótulos "P3/P4" no HUD; placar e telas de fim de 3–4 jogadores; remapeamento de teclas P3/P4 na tela de controles.
- **Regra de fim de partida com 0 robôs (4P)** ainda não observada: testar quem vence (último humano vivo?) e o que mostram as telas de fim.

### Observações do fim de partida (2026-12-18)
- 4 humanos e 0 robôs, Arcade: com todos vivos, ao acabar o tempo aparece **"YOU WIN"** e depois **"YOUR SCORE" com botão NEXT LEVEL** (Espaço/A avança para o nível seguinte). O placar mostra **apenas as colunas P1 e P2** (`TwoPScore`); as colunas de P3/P4 ainda não existem. Plano para o placar: sobrepor por código uma tabela de 4 colunas usando as posições dos campos de texto existentes.
- Teste: `dev/headless/endtest.mjs idle|die A|B`.
