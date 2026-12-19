# Telas do jogo, botões e descobertas técnicas

Coordenadas em **pixels do palco do Flash (600×450)**, origem no canto superior esquerdo. Valores marcados com ✔ foram **confirmados clicando** no jogo; os demais foram lidos nas capturas (`docs/screens/`, que têm 960×720 = palco × 1,6) e têm margem de ±5 px.

## Como o jogo é controlado (original)

| Contexto | Entrada |
|---|---|
| Menus, lista de temas, pausa | **somente mouse** |
| Escolha de personagem | ← / → escolhem, **Espaço** confirma (J2: Enter); botões BACK/START por mouse |
| Partida 1 jogador | setas + **Espaço** (bomba). **WASD não move** o J1 neste modo ✔ |
| Partida 2 jogadores | J1: **WASD + Espaço** · J2: **setas + Enter** |
| Pausa | só o botão **PAUSE** na tela (60,416) ✔. As teclas P e Esc **não** pausam ✔ |

O jogo permite remapear teclas na tela "How to play" (SAVE/RESET); o remapeamento é salvo no `localStorage` do navegador.

## Telas e botões

### Menu principal (`01_title.png`)
| Botão | x,y |
|---|---|
| START GAME ✔ | 505,135 |
| HIGH SCORES ✔ | 505,193 |
| HOW TO PLAY ✔ | 505,251 |
| MORE GAMES (abre site externo — evitar) | 505,310 |
| MUSIC / SOUND (alternam) | ~78,395 / ~78,415 |
| QUALITY (alterna) | ~60,437 |

### High Scores (`02_highscores.png`)
Abas: ARCADE ~106,72 · WEAPONS ONLY ~230,72 · COLLECT THE COINS ~364,72 · COLOR THE TILES ~485,72. **BACK ✔ 487,414 (canto inferior direito — diferente das outras telas)**. "3000+GAMES" é link externo (evitar).

### How to play / Controles (`03_controls.png`)
SAVE ~302,315 · RESET ~302,351 · **BACK ✔ 193,425** · **POWER-UPS ✔ 405,425**. Há botões de remapeamento de teclas no centro (não mapeados).

### Power-ups (`04_powerups.png`)
**BACK ✔ 193,425**.

### Game Settings (`05_settings.png`, `06_dropdown.png`)
| Grupo | Opções (x,y) |
|---|---|
| Modo (cartões) | ARCADE ~90,128 · WEAPONS ONLY ~232,128 · COLLECT THE COINS ~370,128 · COLOR THE TILES ~509,128 |
| PLAYERS | 1 ~208,219 · 2 ~275,219 |
| ENEMIES | 3 ~208,255 · 2 ~275,255 · 1 ~341,255 · 0 ~408,255 (desabilitado no ARCADE) |
| LEVELS | 5 ~208,292 · 10 ~275,292 · 15 ~341,292 · 20 ~408,292 |
| THEME (combo, padrão "Random") | combo ~300,331; ao abrir, itens em x≈289: Theme park ~126 · Crystal Mine ~156 · Factory ~185 · Disco ~215 · Winter ~244 · Beach ~272 · Random ~301 (y aproximados) |
| DIFFICULTY | EASY ~246,371 · NORMAL ~369,371 · HARD ~498,371 |
| **BACK** ✔ | ~200,424 |
| **OK** ✔ | 405,425 |

**Retângulos usados pela navegação por foco** (palco 600×450; `NAV_SCREENS` em `src/app/bridge.js`): cartões de modo 132×136 em y=130 (x 92/229/366/506); PLAYERS 1/2 em y=219 (x 209/277); ENEMIES em y=255 (x 210/277/343/409); LEVELS em y=293 (x 209/276/342/408); THEME 262×30 em (309,332); DIFFICULTY 124×32 em y=372 (x 241/369/497); BACK (195,425) 128×34; OK (405,425) 142×34. Botões de opção 62×30. High scores: abas ARCADE (108,73) · WEAPONS ONLY (232,73) · COLLECT THE COINS (363,73) · COLOR THE TILES (487,73), BACK (485,415). Controles: SAVE (301,315), RESET (301,351), BACK (193,425), POWER-UPS (402,425). Power-ups: BACK (193,425). Resultado "YOUR SCORE": RESTART LEVEL ≈(300,391), mas **Espaço também reinicia**. Escolha de personagem: BACK (194,424) 128×34 e START (402,424) 142×34; o resto é por teclas (1P: ← → + Espaço; 2P: P1 A D + Espaço, P2 ← → + Enter). Lista de temas aberta: itens 216×27 em x=290, y = 128/155/186/214/243/272/302 (Theme park … Random); fechar sem escolher = clicar no combo (309,332).

### Escolha de personagem (`07_charselect.png`)
Teclado (← → / Espaço). Mouse: BACK ~194,424 · START ~402,424. Em 1P, Espaço já inicia a partida.

### Partida (`08_game.png`)
Painel lateral esquerdo (x < 108): cartões dos 4 jogadores, LEVEL, TIME e botão **PAUSE ✔ (60,416)**. O tema do cenário é aleatório (Winter, Beach, Disco, Factory…), mas o painel é fixo.

### Pausa (`09_pause.png`)
Clicar em PAUSE mostra uma tela de **Power-ups** semitransparente sobre a partida. Como retomar **não foi verificado** (hipótese: clicar PAUSE de novo).

### Fim de partida (`12_end00..09.png`)
Aparece um aviso **"YOU LOSE"** no centro após perder todas as vidas. As telas seguintes (resultado, ranking, continuar) **ainda não foram revisadas/mapeadas**. Observação: apertar Espaço repetidamente avançou sozinho para uma nova partida.

## Descobertas técnicas do Ruffle 0.8.0 (úteis para continuar)

- O Ruffle escuta **teclado na `window`** e **ponteiro no `<canvas>`** (`pointerenter/move/down/up`). Eventos `mouse*` sozinhos não bastam; é preciso `pointerenter` antes do primeiro `pointermove`.
- Eventos sintéticos de ponteiro só valem com coordenadas do **palco real**: o jogo usa `NO_SCALE`, então é preciso `forceScale: true` + `scale: showAll`, e calcular o letterbox a partir do retângulo do canvas.
- Há um aviso "hardware acceleration is disabled" quando o WebGL é por software; foi ocultado por CSS (`#hardware-acceleration-modal`).
- O Ruffle **não expõe** lista de objetos de exibição; só `call_exposed_callback`, `set_trace_observer`, `renderer_debug_info`, volume, pause/play. Detectar a tela exige **ler pixels**.
- Para amostrar pixels do canvas WebGL: antes de criar o player, envolver `HTMLCanvasElement.prototype.getContext` forçando `preserveDrawingBuffer: true` (feito em `dev/explore_screens2.py`, constante `PATCH`).

## Detecção de tela por assinatura de pixels (plano)

`dev/make_sigs.py` + `dev/screens_ref.json` escolhem, para cada tela de referência, ~18 pontos de **cor uniforme** e **distintos** das demais telas; `dev/sigs.json` guarda o resultado (a matriz de reconhecimento nas capturas deu acerto total entre as 9 telas conhecidas). Falta: assinatura da lista de temas aberta (pouco distinta da tela de configurações — usar região da lista com limiar menor), das telas de fim de partida e portar a leitura de pixels para o `bridge.js` (amostragem a ~4 Hz).
