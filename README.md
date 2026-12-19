# bombitport — Bomb It 2 (Flash) na TV LG webOS

Porte do jogo **Bomb It 2** (arquivo `.swf`, Flash/ActionScript 3, 600×450) para rodar como app `.ipk` em **TV LG com webOS**, usando o emulador de Flash **[Ruffle](https://ruffle.rs)** (WebAssembly) e controles adaptados para **gamepad e controle remoto**, no mesmo estilo do outro projeto do autor (*Hero Blast Academy*, repositório `bomb-it-remake`).

> Estado atual: o app carrega e joga no navegador de testes (Chromium headless) com cursor virtual; **ainda não foi instalado na TV**. A navegação por botões destacados (sem cursor) é a próxima grande tarefa. Veja [`PROJECT_STATUS.md`](PROJECT_STATUS.md).

## Objetivo

- Jogar o `1123.swf` (Bomb It 2) na TV, sem Flash Player (que não existe na webOS).
- Controlar tudo com gamepad (Xbox/genérico) e com o controle remoto da LG, inclusive os menus, que no jogo original só funcionam com mouse.
- Manter o projeto reproduzível: qualquer sessão (ou conta) deve conseguir reconstruir o `.ipk` só com este repositório.

## Tecnologias

| Peça | Uso |
|---|---|
| **Ruffle 0.8.0** (`@ruffle-rs/ruffle`, fixado no `package.json`) | Emula o SWF (AS3) no navegador via WebAssembly + WebGL |
| HTML/JS puro (`src/app/`) | Carregador, painel de diagnóstico, ponte de controles |
| Gamepad API + eventos sintéticos | Converte botões em teclado e mouse virtual para o Ruffle |
| Node.js ≥ 18 (`tools/*.mjs`, sem dependências extras) | Embute os dados e gera o `.ipk` |
| Python 3 + Playwright (`dev/`) | Testes e exploração em Chromium headless (opcional) |
| webOS (Chromium 94 na TV de testes) | Plataforma alvo |

## Estrutura

```
assets/1123.swf        jogo original (fonte)
src/app/               index.html (carregador + diagnóstico) e bridge.js (Ruffle + controles)
src/webos/             appinfo.json e ícones (icon.png 80x80, largeIcon.png 130x130)
tools/embed-assets.mjs gera build/app: copia o app e embute Ruffle (wasm) + SWF como data: URLs
tools/pack-ipk.mjs     empacota build/app em dist/*.ipk (layout dos pacotes que já abriram na TV)
docs/SCREENS.md        telas do jogo, botões e coordenadas, descobertas técnicas
docs/screens/          capturas de referência das telas
dev/                   scripts Playwright de exploração/teste (usam caminhos do ambiente original; ajuste antes de usar)
build/ dist/           saídas geradas (não versionadas)
```

## Requisitos

- Node.js 18 ou superior e npm.
- (Opcional, para testar no PC) Python 3, `pip install playwright pillow numpy` e `playwright install chromium`.
- (Para a TV) TV LG com **Modo Desenvolvedor** ativado e o **webOS CLI** (`npm i -g @webos-tools/cli`).

## Instalar dependências

```bash
npm install
```

## Executar localmente

```bash
npm run serve        # gera build/app e serve em http://localhost:8080
```

Abra `http://localhost:8080/?auto=1` num Chromium/Chrome (o parâmetro `auto=1` pula a tela "Aperte OK"). Outros parâmetros: `?q=low|medium|high` (qualidade do Ruffle; padrão `medium`).
Sem gamepad: setas + Espaço jogam (1 jogador); o mouse funciona normalmente nos menus.

## Gerar o `.ipk`

```bash
npm run ipk          # = embed-assets + pack-ipk
# saída: dist/com_heroarena_bombit2_1_0_0_all.ipk  (~12 MB)
```

Para trocar de versão/id, edite `src/webos/appinfo.json`. **Importante:** ao reinstalar, use sempre um número de versão **maior** que o instalado (ou desinstale antes); no outro projeto, instalar versão menor com o mesmo id fez o app instalar mas não abrir.

## Instalar e testar na TV LG

1. Na TV: instale o app **Developer Mode**, entre com a conta LG Developer, ative *Dev Mode Status* e *Key Server* e anote o IP e a passphrase.
2. No PC: `ares-setup-device` (adicione a TV, ex.: nome `tv`, host = IP, porta 9922, usuário `prisoner`), depois `ares-novacom --device tv --getkey`.
3. Instalar: `ares-install --device tv dist/com_heroarena_bombit2_1_0_0_all.ipk`
4. Abrir: `ares-launch --device tv com.heroarena.bombit2` (ou pelo menu da TV).
5. Depurar: `ares-inspect --device tv --app com.heroarena.bombit2 --open`.
6. Ao abrir, o app mostra um **painel verde de diagnóstico** no topo (etapas da inicialização, WebGL, erros em vermelho); ele some sozinho após ~14 s se não houve erro. Se o app não abrir, a última linha do painel indica onde parou.
7. Na tela inicial, aperte **OK** no controle remoto (ou **A** no gamepad). Se estiver sem som, aperte OK no controle remoto uma vez (autoplay de áudio exige gesto real).

## Controles atuais

| Entrada | Ação |
|---|---|
| Direcional / analógico esquerdo | Mover (setas no modo 1P; WASD/setas nos modos 2P) |
| A / B / X | Bomba (Espaço; Enter para o jogador 2) e confirmar |
| Analógico direito (ou segurar LB + direcional) | Mover o cursor virtual; A/B/X clicam enquanto o cursor está ativo |
| Start / botão Voltar do controle remoto | Pausar (clica no botão PAUSE do jogo) |
| Select / Y / botão vermelho do controle | Alternar esquema 1P ↔ 2P |
| OK do controle remoto | Bomba (Espaço) no modo 1P |

Esquemas do jogo original: **1 jogador** = setas + Espaço; **2 jogadores** = J1 WASD + Espaço, J2 setas + Enter. Com 2+ gamepads o app escolhe 2P sozinho (dá para alternar).

## Estado atual

Resumo: build e empacotamento reproduzíveis; jogo roda no Ruffle com controle e cursor virtual em testes headless; **falta** validar na TV e implementar a navegação por destaque de botões. Detalhes em [`PROJECT_STATUS.md`](PROJECT_STATUS.md).

## Continuidade entre sessões

O projeto é desenvolvido em várias sessões/contas do Claude. As regras (commits, checkpoints a cada ~30 min, backup antes de acabar o limite, segurança) estão em [`CLAUDE.md`](CLAUDE.md); estado e próxima tarefa em [`PROJECT_STATUS.md`](PROJECT_STATUS.md); histórico em [`CHANGELOG.md`](CHANGELOG.md). Sincronização segura: `GITHUB_TOKEN=... tools/sync.sh checkpoint "mensagem"` (o token nunca é gravado).

## Avisos

- `1123.swf` (Bomb It 2, © Spil Games / AGAME.COM) é conteúdo de terceiros fornecido pelo autor para uso pessoal; mantenha o repositório **privado**.
- Ruffle é licenciado sob MIT/Apache-2.0.
