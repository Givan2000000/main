# PROJECT_STATUS — bombitport

Última atualização: 2026-12-17 · versão do app: **1.0.0** (sem mudanças de jogo desde o 1º commit) · id webOS: `com.heroarena.bombit2`
Este arquivo existe para que o trabalho continue em **outra sessão ou outra conta** sem depender de arquivos de uma conversa específica. Leia também [`docs/SCREENS.md`](docs/SCREENS.md).

## Última versão testada na TV

**Nenhuma.** O primeiro `.ipk` deste projeto (`dist/com_heroarena_bombit2_1_0_0_all.ipk`) ainda não foi instalado na TV. Tudo foi validado só em Chromium headless (WebGL por software, ~9 fps, muito mais lento que a TV).
Referência do outro projeto do autor (repositório `bomb-it-remake`): TV LG 55UR8750PSA, webOS 23, Chromium 94; o motor three.js abriu nela; instalar um pacote com **mesmo id e versão menor** que o já instalado resultou em "instala mas não abre".

## Descobertas da sessão de 2026-12-17 (validadas em Chromium headless)

- **Pausa**: clicar em PAUSE (60,416) pausa (mostra a tela de Power-ups translúcida) e **clicar de novo retoma**. Hipótese anterior confirmada.
- **Fim de partida**: "YOU LOSE" → tela **"YOUR SCORE"** (bônus + LEVEL SCORE/TOTAL SCORE) com **um único botão, RESTART LEVEL ≈ (300,391)** (lido na captura 960×720 em ~(480,625)/1,6; **falta confirmar clicando** — o clique feito na sessão acertou o mapa, não o botão). Reinicia a fase com mapa novo. **Não há botão de voltar ao menu**: será preciso criar um (ex.: recarregar o app).
- Ainda **não vistas**: tela de vitória/"próxima fase" e entrada de nome no ranking.
- O jogo mostra uma tela de **pré-carga (barra de bombas, %)** antes do título; é uma tela a reconhecer/ignorar.
- Ambiente de teste sem browser: `npm i @sparticuz/chromium playwright-core` entrega um Chromium (158) que roda o app (WebGL por SwiftShader, fluido). Cada comando do container tem limite de ~300 s.
- Branch **`wip/pixel-grab`** (não mesclada na `main`): `__bomb.grab()` devolve miniatura 150×112 do palco (força `preserveDrawingBuffer`; `?pd=0` desliga). Base do reconhecimento de tela; **impacto de desempenho no Chromium 94 da TV desconhecido**. Referências de miniaturas por tela foram capturadas só localmente (não versionadas); a referência de "score" daquela captura não é confiável e deve ser refeita.

## Fluxo de trabalho / continuidade

Regras permanentes em [`CLAUDE.md`](CLAUDE.md); histórico em [`CHANGELOG.md`](CHANGELOG.md). Sincronizar com `tools/sync.sh`.

**Branch única: `main`** (em 2026-12-17 todas as demais foram unificadas nela e apagadas: `title-focustest1`, `wip/title-focus`, `wip/pixel-grab`, `maine`; todo o histórico está preservado na `main`). Os nomes de branches citados mais abaixo e no `CHANGELOG.md` são históricos.

**Gráficos Full HD feitos** (`docs/HD_RENDER.md`; bitmaps do título/menus continuam em resolução original).

**Foco atual (a pedido, a TV fica em segundo plano): expandir de 2 para 4 jogadores** — análise e plano em [`docs/MULTIPLAYER_4P.md`](docs/MULTIPLAYER_4P.md) (viável; recompilar o SWF com FFDec foi validado). **Etapa 1 (motor) concluída**: 3/4 humanos jogáveis com `?players=3|4`. **Etapas 2 e 3 concluídas** (botões PLAYERS 3/4, gamepads 3/4). Próxima tarefa: observar o fim de partida em 4P (0 robôs) e então escolha de personagem para 4, rótulos P3/P4 e placar.

## Teste de viabilidade: navegação por foco só na tela inicial (branch `wip/title-focus`)

- **Resultado em Chromium headless: viável.** A tela inicial é reconhecida por 24 amostras de cor (pré-carga e as outras 9 telas pontuam 0–0,17; título 0,92–1,0). Destaque, ↑/↓, A e cursor virtual funcionam (`dev/headless/navtest.mjs`).
- **Leitura de pixels só nos menus:** ao reconhecer a partida (painel lateral; 33 capturas em temas diferentes = 1,0; demais telas = 0,0) a leitura para de vez; medido: 0 leituras durante a partida. Motivo de poder parar sem retomar: o jogo só volta ao título recarregando o app. **Limite:** o `preserveDrawingBuffer` continua ligado na partida (só `?pd=0` o desliga, junto com a navegação).
- **Configurações (concluído no teste headless):** assinatura em duas partes (pontos fixos + espaço que a lista de temas cobre): 1,0 nas configurações, 0,58 com a lista aberta (limiar 0,85), ≤0,42 nas outras telas. **Lista de temas: feita** (limiar próprio 0,65 por ter só 6 pontos estáveis — conferir na TV se reconhece com as cores reais). **Escolha de personagem: feita** (modo teclas; B=BACK, Start=START; 1P e 2P com 2 gamepads simulados). **Também feitos:** high scores, controles, power-ups; voltar ao menu (segurar Start 1,5 s / amarelo x2); resultado = Espaço/A reinicia. **Falta:** tela de **vitória/próxima fase** (nunca vista), remapear teclas em Controles (só cursor), validação em TV real. Selecionar uma opção diferente da padrão não foi coberto pelas assinaturas (os pontos evitam as áreas que mudam, mas confirmar na TV).
- **Limitações/riscos:** nunca rodado na TV (custo de `preserveDrawingBuffer` + leitura de ~2,5 Hz no Chromium 94 é a incógnita; `?pd=0`/`?nav=0` desligam). O fundo do título é animado — a assinatura usa tolerância alta. Ao voltar ao título o destaque leva ~0,8 s para reaparecer.
- **Mudança de comportamento na tela inicial:** Start do gamepad e Voltar do remoto não "pausam" mais ali (antes clicavam em (60,416), que no título é o botão SOUND).
- Para testar na TV: gerar `.ipk` **a partir da branch `wip/title-focus`** (subir versão em `src/webos/appinfo.json`); se ruim/lento, abrir com `?nav=0`.

## Problema da TV (2026-12-17): trava/desliga após "5) jogo carregado no Ruffle"

Relato do autor: `title-focustest1` roda no navegador do PC, mas na TV trava logo após a etapa 5 e a TV desliga. Hipótese principal: leitura de pixels (`preserveDrawingBuffer` + `drawImage`/`getImageData` do canvas WebGL) com SWF de 120 fps. **v1.0.1** liga a leitura só sob pedido (botão verde na tela de entrada) e traz diagnóstico persistente. **Próximo passo (TV):** instalar 1.0.1 e abrir com o padrão (navegação OFF) → se rodar, olhar a linha de batimento (fps/heap); depois tentar verde (ON). Se mesmo OFF travar, o problema é Ruffle/memória (SWF 5 MB + `data:` URLs ~25 MB, 120 fps): testar azul (qualidade low) e considerar `frameRate` na config do Ruffle (afeta a velocidade do jogo) ou servir wasm/swf como arquivos.

## Funcionalidades implementadas

- **Carregamento offline via `file://`**: o Ruffle (`ruffle.js`), o WebAssembly e o SWF são embutidos como `data:` URLs em `data/wasm.js` e `data/swf.js` (não há fetch/XHR de arquivos locais). Teste: abre e inicia o jogo em ~3 s no Chromium headless.
- **Ruffle 0.8.0** com WebAssembly "vanilla" (sem extensões) forçado — compatível com Chromium 94.
- **Tela de entrada** com barra de progresso, "Aperte OK/A" (também serve de gesto real para liberar o áudio) e resumo dos controles.
- **Painel de diagnóstico** (verde/vermelho) com etapas e erros; some após 14 s se não houve erro.
- **Palco 4:3 escalado** (`scale: showAll`, `forceScale: true`) dentro de um quadro centralizado; fundo decorativo azul nas laterais.
- **Ponte de controles** (`src/app/bridge.js`):
  - gamepad → teclas (D-pad/analógico esquerdo; A/B/X = bomba), com repetição automática de tecla;
  - esquemas **1P** (setas+Espaço) e **2P** (J1 WASD+Espaço, J2 setas+Enter), escolha automática por nº de gamepads e alternância manual (Select/Y/botão vermelho);
  - **cursor virtual** (analógico direito, ou LB + direcional), clique com A/B/X enquanto ativo (some após 10 s sem uso);
  - Start / Voltar do controle remoto / Esc → clica no botão PAUSE (60,416);
  - OK do controle remoto → Espaço no modo 1P; o mouse mágico da LG funciona nativamente;
  - avisos (toast) ao trocar esquema.
- **Build reproduzível**: `npm run ipk` (Node puro) gera o `.ipk` no layout provado na TV.
- **Documentação das telas** com coordenadas e capturas de referência.

## Funcionalidades pendentes

1. **Navegação por botões destacados (preferência do autor, sem depender de cursor).** Plano:
   - reconhecer a tela atual por assinatura de pixels (`dev/make_sigs.py` + `dev/sigs.json` já geram assinaturas das telas conhecidas; em runtime ler pixels do canvas WebGL — ver "Decisões técnicas");
   - tabela de botões por tela (ver `docs/SCREENS.md`), foco com navegação espacial pelo D-pad, **destaque visual** do botão focado (overlay DOM), A confirma (clique sintético), B = BACK quando existir;
   - cursor virtual permanece como **reserva** para telas não mapeadas.
2. Mapear as telas ainda não vistas: **resultado/fim de fase, game over ("YOU LOSE" já visto), vitória, entrada de nome no ranking**, e o que a **pausa** oferece (clicar PAUSE abre uma tela de Power-ups; como retomar não foi verificado). Capturas parciais em `docs/screens/12_end*.png` (ainda não revisadas).
3. Instalar e testar na TV: tempo de carga, FPS (o SWF declara **120 fps**), memória, áudio, gamepad real.
4. Testar o modo **2 jogadores** com dois gamepads reais.
5. Ícones definitivos (os atuais são recortes da tela inicial do jogo).
6. Opção de limitar a taxa de quadros/qualidade se a TV não aguentar (`frameRate` e `quality` do Ruffle).

## Problemas conhecidos

- Nunca testado em hardware real; desempenho do Ruffle numa TV é incógnita (SWF de 120 fps, 5 MB, muitos vetores).
- Compatibilidade do Ruffle com o AS3 deste jogo só foi exercitada em parte (menus, uma fase, bombas); armas, veículos e outros modos não foram testados.
- O áudio pode ficar mudo até haver um **gesto real** (OK no controle remoto); gamepad não conta como gesto no Chromium 94.
- Menus do jogo só aceitam mouse; no momento dependem do cursor virtual (pode "esconder" após 10 s e A volta a ser só bomba/Espaço).
- Pausa só existe como botão de mouse na tela; não há tecla de pausa no jogo (P e Esc testados: não pausam).
- "MORE GAMES" e "3000+GAMES"/AGAME.COM tentam abrir sites externos — evitar na navegação por foco.
- Scripts em `dev/` usam caminhos absolutos do ambiente original (`/home/claude/swf`, `localhost:8765`) e precisam de ajuste; testes headless são lentos (~9 fps) e geram timeouts se houver capturas entre ações.
- O botão **Voltar** do controle remoto foi remapeado para pausa (não fecha o app; use Home).

## Decisões técnicas já tomadas

- **Ruffle em vez de outras opções**: não há Flash na webOS; Ruffle roda em WebAssembly+WebGL e aceita `load({data})`.
- **Tudo embutido em `data:` URLs** (`wasm.js` ~19 MB, `swf.js` ~6,6 MB): evita fetch/XHR em `file://`. O `fetch` do Ruffle para o `.wasm` é interceptado e respondido com `fetch(data:…)`.
- **Forçar o wasm "vanilla"** substituindo `WebAssembly.validate` por `false` até o Ruffle pedir o `.wasm`; só o módulo `ruffle_web-wasm_mvp_bg.*.wasm` é embutido (Chromium 94 não tem *reference types*, Chrome ≥ 96).
- **`forceScale: true`**: o jogo define `NO_SCALE`; sem isso o Ruffle desenha 600×450 pequeno no centro e as coordenadas sintéticas ficam erradas.
- **Entrada**: o Ruffle escuta **teclado em `window`** (`keydown/keyup`) e **ponteiro no `<canvas>`** (`pointerenter/move/down/up`, não `mouse*`). Eventos sintéticos funcionam se: tiverem `code`+`key`+`keyCode`; o ponteiro for precedido de `pointerenter`; `setPointerCapture` for neutralizado; as coordenadas usarem o retângulo real do palco (letterbox).
- **Ler pixels da tela** (para detectar telas): o Ruffle não expõe lista de objetos. Para amostrar o canvas WebGL, envolver `getContext` com `preserveDrawingBuffer: true` antes de criar o player, depois `toDataURL`/`readPixels`.
- **Esquemas de teclas** confirmados por teste: no modo 1P o WASD **não** move o jogador; 2P usa J1 WASD+Espaço e J2 setas+Enter.
- **Pausa**: apenas clique no botão PAUSE em (60,416) (stage 600×450).
- **Layout do `.ipk`**: `ar` com nomes terminando em `/`, tar com caminhos `./usr/palm/...`, pastas 0755 / arquivos 0644 — o mesmo dos pacotes que instalaram e abriram na TV no projeto irmão.
- **Id novo (`com.heroarena.bombit2`)** para não colidir com outros apps; sempre aumentar a versão ao reinstalar.
- Qualidade padrão do Ruffle `medium` (`?q=` altera) para aliviar a GPU da TV.

## Próximas tarefas recomendadas

**Próxima tarefa (ordem de execução):** (a) confirmar o clique em RESTART LEVEL e criar um jeito de voltar ao menu; (b) retomar a branch `wip/pixel-grab` → assinaturas por tela + tabela de botões + foco/destaque; (c) atualizar docs, subir versão e gerar `.ipk`; (d) instalar na TV (você) e medir FPS.

1. Instalar `dist/*.ipk` na TV e ler o painel de diagnóstico (se algo falhar, a última linha mostra a etapa); medir FPS.
2. Rodar o fluxo completo até o fim de uma partida e **capturar/mapear** todas as telas restantes (resultado, game over, vitória, ranking, retomar da pausa) → atualizar `docs/SCREENS.md`.
3. Implementar a navegação por foco com destaque (item 1 das pendências), mantendo o cursor como reserva.
4. Validar 2P com dois gamepads; ajustar mapeamentos.
5. Se houver lentidão: testar `quality=low` e limitar `frameRate`.
6. Trocar os ícones e revisar textos (PT/EN) da tela de entrada.
