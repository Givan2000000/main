#!/usr/bin/env bash
# Sincronização segura com o GitHub (sem force push, sem gravar o token).
# Uso:
#   GITHUB_TOKEN=... tools/sync.sh status
#   GITHUB_TOKEN=... tools/sync.sh checkpoint "mensagem do commit"
# O token vai apenas num cabeçalho HTTP temporário desta execução.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
BR=$(git rev-parse --abbrev-ref HEAD)
mask(){ sed -E 's/(github_pat_|ghp_|gho_)[A-Za-z0-9_]+/***/g'; }
need_token(){ [ -n "${GITHUB_TOKEN:-}" ] || { echo "ERRO: defina GITHUB_TOKEN (o token nao e gravado em lugar nenhum). Backup NAO feito." >&2; exit 2; }; }
gitr(){ git -c http.extraheader="Authorization: Basic $(printf 'x-access-token:%s' "$GITHUB_TOKEN" | base64 -w0)" "$@" 2>&1 | mask; return "${PIPESTATUS[0]}"; }

scan_secrets(){  # bloqueia o commit se algo parecido com segredo estiver no que vai ser versionado
  local bad; bad=$(git diff --cached --name-only | grep -Ei '(^|/)(\.env|.*\.(pem|key)|.*(token|secret).*)$' || true)
  [ -z "$bad" ] || { echo "BLOQUEADO: arquivos sensiveis no commit:"; echo "$bad"; exit 3; }
  if git diff --cached -U0 | grep -E '^\+' | grep -Eq '(github_pat_|ghp_|gho_)[A-Za-z0-9_]{20,}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY'; then
    echo "BLOQUEADO: possivel token/chave no conteudo do commit."; exit 3; fi
}
url_check(){ git remote -v | grep -Eq 'x-access-token|github_pat_|@github.com' && { echo "BLOQUEADO: o remoto contem credencial; remova com git remote set-url."; exit 3; } || true; }

case "${1:-status}" in
  status)
    url_check; echo "branch: $BR"; git status -sb
    if [ -n "${GITHUB_TOKEN:-}" ]; then gitr fetch origin >/dev/null || echo "(fetch falhou)"; fi
    if git rev-parse "origin/$BR" >/dev/null 2>&1; then
      read -r a b < <(git rev-list --left-right --count "$BR"...origin/"$BR"); echo "a frente do remoto: $a | atras do remoto: $b"
    else echo "branch ainda nao existe no remoto"; fi ;;
  checkpoint)
    need_token; url_check; MSG="${2:-checkpoint: salvamento automatico}"
    git add -A; scan_secrets
    git diff --cached --quiet || git commit -q -m "$MSG" && echo "commit: $(git log --oneline -1)"
    gitr fetch origin >/dev/null || { echo "ERRO: fetch falhou. Backup NAO feito."; exit 4; }
    if git rev-parse "origin/$BR" >/dev/null 2>&1; then
      read -r a b < <(git rev-list --left-right --count "$BR"...origin/"$BR")
      if [ "$b" -gt 0 ]; then
        echo "Remoto tem $b commit(s) novo(s). Integrando com merge (sem reescrever historico)..."
        git merge --no-edit "origin/$BR" >/dev/null || { echo "CONFLITO: resolva manualmente. Backup NAO feito."; exit 5; }
      fi
    fi
    gitr push -u origin "$BR" || { echo "ERRO: push falhou. Backup NAO feito."; exit 6; }
    gitr fetch origin >/dev/null
    [ "$(git rev-parse HEAD)" = "$(git rev-parse "origin/$BR")" ] && echo "OK: push verificado — origin/$BR = $(git rev-parse --short HEAD)" \
      || { echo "ERRO: origin/$BR difere de HEAD. Backup NAO confirmado."; exit 7; } ;;
  *) echo "uso: tools/sync.sh status | checkpoint [mensagem]"; exit 1 ;;
esac
