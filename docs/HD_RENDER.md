# Gráficos em Full HD (2026-12-18)

## Diagnóstico
O SWF tem só 65 bitmaps (1,4 MP, em sua maioria arte do título e decorações). Quase tudo é **vetorial**, mas o jogo **rasteriza em 1× em tempo de execução** (`new BitmapData(640,480).draw(mc)`) o cenário de cada mapa, as caixas destrutíveis (`Box`, 150×150), os trilhos (`Rail`, 40×40), a moldura do HUD (620×460) e o fundo da partida (610×460). Em 1080p esses bitmaps eram esticados ~2,3× e apareciam borrados/serrilhados.

## Solução
Em vez de upscaling por IA (que inventaria detalhes), as classes que rasterizam agora **redesenham o vetor em escala maior e exibem reduzido**:
`BitmapData(w·S, h·S)` + `draw(mc, Matrix(S,…), smoothing=true)` + `Bitmap(smoothing)` com `scale = 1/S`. `S = UiManager.hdScale`.
- Padrão: **S = 3** no PC, **S = 1** na TV (`IS_TV`). Mudar: `?hd=1..4` (1 = comportamento original).
- `Box` e `Rail` têm **cache estático** por quadro/número (as caixas se repetem), então o custo é pequeno.
- Código em `swf-src/` (`actionSprite/mapData/*.as`, `Box.as`, `Rail.as`, `ui/GameInterFace.as`, `ui/UiManager.as`); `tools/build-swf.sh` gera `assets/1123-4p.swf`.

## Medição (Chromium headless, 1920×1080)
Tempo até a partida e heap JS iguais com `hd=1` e `hd=3` (8,1 s; 63–64 MB). Memória de GPU não medida. Comparação visual: árvores, gelo, bolas de neve e o cenário de fundo ficam nítidos (`dev/headless/hd2.mjs`, `hdperf.mjs`).

## O que NÃO mudou (limite honesto)
Os 65 bitmaps do próprio SWF (logo e personagens do título, padrões de fundo dos menus, decoração da roda-gigante) continuam na resolução original. Para melhorá-los seria preciso um upscaler (ESPCN/EDSR) **e** corrigir as matrizes de preenchimento das formas que os usam; não feito.
