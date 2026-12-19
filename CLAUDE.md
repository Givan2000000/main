# CLAUDE.md — regras permanentes de desenvolvimento (bombitport / Bomb It Remake)

Estas regras valem para **qualquer sessão ou conta do Claude** que trabalhe neste repositório. Leia este arquivo, `PROJECT_STATUS.md` e `CHANGELOG.md` **antes de começar**.

- Repositório oficial: https://github.com/Givan2000000/bombitport.git (privado) · branch principal: `main`
- O estado do projeto vive **neste repositório**, não na memória de uma conversa. O container de uma sessão é descartado: o que não está no GitHub pode ser perdido.

## 1. Início de sessão

1. Clonar (ou `git fetch`) e rodar `tools/sync.sh status` para ver divergências e alterações locais.
2. Ler `PROJECT_STATUS.md` (estado, pendências, **próxima tarefa**).
3. Se houver alterações locais ou divergência inesperada, resolver **antes** de codar (nunca descartar trabalho funcional).
4. Configurar identidade só no repositório (`git config user.name/user.email`), nunca global.

## 2. Sincronização com o GitHub

- **Commit + push ao concluir cada funcionalidade importante** (commits pequenos, mensagem em português, descrevendo o "porquê").
- **Checkpoint a cada ~30 minutos de trabalho**, mesmo com a tarefa incompleta (`tools/sync.sh checkpoint "mensagem"`). Trabalho inacabado vai para uma branch `wip/<assunto>`, **não** para a `main`, se puder quebrar o jogo.
- **Antes de refatoração grande**: commit de segurança (e, se arriscado, trabalhar numa branch).
- Hoje existe **uma única branch, `main`** (as antigas foram unificadas em 2026-12-17). Experimentos arriscados continuam indo para `wip/<assunto>` e voltam à `main` por merge simples (sem force push); apagar uma branch só depois de conferir que está contida na `main` (`git merge-base --is-ancestor`).
- Não acumular alterações locais sem sincronizar.
- Antes de cada push: `git fetch` e conferir divergência. Se o remoto avançou, integrar com merge/rebase **local sem reescrever histórico já publicado**, resolver conflitos preservando as duas partes funcionais, testar e só então enviar.

## 3. Proteção contra fim de tokens / contexto

Quando a sessão estiver perto do fim ou o contexto estiver muito longo, **sem o usuário pedir**:

1. Parar de iniciar novas implementações.
2. Salvar o que está concluído (e o que está pela metade em `wip/...`).
3. Atualizar `PROJECT_STATUS.md` (estado, pendências, próxima tarefa) e `CHANGELOG.md`.
4. Commit + push (`tools/sync.sh checkpoint`).
5. **Confirmar** o push: `git status -sb` sem "ahead" e `git log origin/<branch> -1` igual ao `HEAD`. Só então dizer que o backup foi concluído.

Se o push falhar (token ausente/expirado, rede, divergência), **dizer claramente o problema** e que o backup **não** foi feito. Nunca afirmar sincronização sem a verificação do passo 5.

## 4. Segurança e integridade (regras invioláveis)

- **Nunca** `git push --force`, `--force-with-lease`, `reset --hard` em commits publicados, `rebase` de histórico publicado, nem apagar branches remotas sem pedido explícito.
- **Nunca** enviar tokens, senhas ou credenciais ao GitHub; **nunca** commitar `.env`, `*.pem`, `*.key` ou arquivos com "token"/"secret" (já no `.gitignore`).
- O token do GitHub é fornecido pelo usuário **a cada sessão** e usado só em memória (variável de ambiente `GITHUB_TOKEN` + cabeçalho HTTP temporário, como faz `tools/sync.sh`). **Nunca** gravá-lo em arquivo, na URL do remoto (`.git/config`), em memória persistente, em logs ou em mensagens de commit. Se aparecer em saída de comando, mascarar.
- Se o usuário colar um token no chat, lembrá-lo uma vez de revogá-lo depois da sessão.
- Preservar o histórico; não descartar alterações funcionais. Código experimental fica em branch `wip/...`.
- Não modificar o funcionamento do jogo sem necessidade: mudanças de comportamento devem constar no `CHANGELOG.md`.
- `assets/1123.swf` é conteúdo de terceiros: manter o repositório **privado**.

## 5. Documentação que deve estar sempre atualizada

| Arquivo | Conteúdo |
|---|---|
| `README.md` | apresentação, instalação, execução, geração do `.ipk` |
| `PROJECT_STATUS.md` | estado atual, concluído, pendências, problemas conhecidos, **próxima tarefa** |
| `CHANGELOG.md` | histórico das principais alterações (mais recente primeiro) |
| `CLAUDE.md` | estas regras |
| `docs/SCREENS.md` | telas do jogo, botões, coordenadas, descobertas técnicas |

Atualizar a documentação **no mesmo commit** da funcionalidade que a altera.

## 6. Relatório ao final de cada sessão

Apresentar, de forma curta:

- Último commit (hash + mensagem) e branch.
- **Confirmação do push** (verificada, ver seção 3).
- Funcionalidades implementadas.
- Arquivos modificados.
- Pendências.
- Próxima tarefa recomendada.
- Se existem alterações locais **não** sincronizadas (`tools/sync.sh status`).

## 7. Notas técnicas essenciais

- Gerar `.ipk`: `npm install && npm run ipk` → `dist/`. Ao reinstalar na TV, **sempre aumentar a versão** em `src/webos/appinfo.json`.
- Alvo: LG webOS 23 (Chromium 94). Não usar APIs mais novas que isso sem fallback.
- Detalhes do Ruffle/entrada/telas: `PROJECT_STATUS.md` e `docs/SCREENS.md`.
- Sem browser no container? `npm i @sparticuz/chromium playwright-core` fornece um Chromium para testes headless (cada comando do container tem limite de ~300 s).
