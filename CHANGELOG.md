# CHANGELOG

Formato: mais recente primeiro. Mudanças de comportamento do jogo/app devem ser listadas aqui.

## [Não lançado]
### Adicionado
- `CLAUDE.md`: regras permanentes de desenvolvimento e sincronização (checkpoints, proteção contra fim de tokens, segurança, relatório de sessão).
- `tools/sync.sh`: `status` e `checkpoint` — commit + push seguros (sem force push, bloqueia segredos, token só em cabeçalho temporário, verifica o push).
- `CHANGELOG.md`.
### Documentação
- `PROJECT_STATUS.md`: pausa confirmada (PAUSE de novo retoma), tela de resultado "YOUR SCORE" mapeada, estado da branch `wip/pixel-grab`.
### Branches
- `wip/title-focus` (não mesclada; **não testada na TV**): navegação por foco **só na tela inicial** — destaque amarelo em START GAME / HIGH SCORES / HOW TO PLAY, direcional ↑/↓ move, A/X/Start/OK confirma, Voltar do controle remoto fica com o sistema na tela inicial. Cursor virtual e demais funções inalteradas. `?nav=0` desliga; `?pd=0` desliga a leitura de pixels. Testado em Chromium headless com gamepad falso (`dev/headless/navtest.mjs`). **A leitura de pixels para sozinha ao detectar a partida** (assinatura do painel lateral, 3 leituras seguidas; só volta após recarregar o app) — `dev/headless/gametest.mjs`; o `preserveDrawingBuffer` continua ativo (não dá para trocar depois que o contexto WebGL existe).
- `wip/pixel-grab` (não mesclada): `__bomb.grab()` — leitura de pixels do palco com `preserveDrawingBuffer` (`?pd=0` desliga). Experimental, não testada na TV.

## [1.0.0] — 2026-12-16
- Primeiro commit: porte do Bomb It 2 (SWF) para LG webOS via Ruffle 0.8.0 (wasm "vanilla" embutido, offline via `file://`), ponte de gamepad/controle remoto com cursor virtual, esquemas 1P/2P, painel de diagnóstico, build do `.ipk` reproduzível.
