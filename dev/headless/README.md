# Testes headless (Chromium via npm)

Sem browser instalado: `cd dev/headless && npm i @sparticuz/chromium playwright-core` (traz um Chromium; WebGL por SwiftShader).
Cada comando do container tem limite de ~300 s — rode scripts longos com `T=250 ./run.sh ...` e em partes.

- `navtest.mjs` — gamepad **falso** (Gamepad API sobrescrita): testa a navegação por foco da tela inicial (destaque, ↑/↓, A, cursor).
- `gametest.mjs` — percorre título → configurações → personagem → partida e confere que a leitura de pixels PARA na partida (contador de `drawImage`) e que Start ainda pausa.
- `settest.mjs` / `settest2.mjs` — navegação nas configurações (todas as direções, A, B/BACK, teclado, foco mantido, fluxo até a partida).
- `droptest.mjs` — lista de temas: abrir, mover, escolher (Winter), reabrir, B fecha, teclado.
- `cstest.mjs [start|a]` / `cs2p.mjs` — escolha de personagem: dica, direcional, B=BACK, Start=START, A confirma (1P); 2P com dois gamepads falsos.
- `sectest.mjs` — high scores, controles, power-ups (movimentos, abas, B) + Start curto só pausa. `holdtest.mjs` — segurar Start volta ao menu (o headless roda ~5 fps na partida: segure ≥3 s). `yel.mjs` — amarelo x2 (eventos reais via CDP).
- `build_sig.py` — construtor/validador de assinaturas (pontos estáveis nas capturas e distintos das demais telas).
- `capture_refs.mjs` — percorre menus e salva miniaturas (`__bomb.grab()`) em `refs.json` (não versionado) para gerar assinaturas de tela. A captura de "score" é frágil (depende de perder a partida a tempo): confira sempre as imagens.
- Assinatura da tela inicial (`TITLE_SIG` em `src/app/bridge.js`): 24 pontos estáveis e distintos das outras telas; tolerância 36/canal; limiar 0,85. O fundo do título é animado, então pontos "uniformes" estritos não existem — usar tolerância e pontos em botões/personagens.
