#!/usr/bin/env bash
# Definition of Done — 仓库内可自动检查项（对应 onboarding 指南 §7 子集）
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

fail=0
warn() { echo "WARN: $*" >&2; }
die() { echo "FAIL: $*" >&2; fail=1; }

echo "================================================================"
echo " DoD repo checks @ $REPO_ROOT"
echo "================================================================"

echo ">>> [1] bash scripts/verify.sh"
if bash scripts/verify.sh; then
  echo "<<< OK"
else
  die "verify.sh failed"
fi

echo ">>> [2] origin remote is SSH github"
if git remote get-url origin 2>/dev/null | grep -q '^git@github\.com:'; then
  git remote -v | sed -n '1,2p'
  echo "<<< OK"
else
  die "origin should be git@github.com:OWNER/REPO.git (got: $(git remote get-url origin 2>/dev/null || echo none))"
fi

echo ">>> [3] workflow calls verify.sh"
shopt -s nullglob
wf=(.github/workflows/*.yml .github/workflows/*.yaml)
if ((${#wf[@]} == 0)); then
  die "no .github/workflows/*.yml — git pull origin main?"
else
  ok=0
  for f in "${wf[@]}"; do
    if grep -qE 'scripts/verify\.sh|\./scripts/verify\.sh|verify\.sh' "$f"; then
      echo "    (found verify reference in $f)"
      ok=1
    fi
  done
  if ((ok)); then echo "<<< OK"; else die "workflow yml missing verify.sh step"; fi
fi

echo ">>> [4] AGENTS.md P0–P3"
if [[ -f AGENTS.md ]]; then
  if grep -q 'P0' AGENTS.md && grep -q 'P1' AGENTS.md && grep -q 'P2' AGENTS.md && grep -q 'P3' AGENTS.md; then
    echo "<<< OK"
  else
    die "AGENTS.md missing P0/P1/P2/P3 section markers"
  fi
else
  die "AGENTS.md missing"
fi

echo ">>> [5] .cursor rules + ship command"
if [[ -f .cursor/rules/00-workflow.mdc && -f .cursor/commands/ship.md ]]; then
  echo "<<< OK"
else
  die ".cursor/rules/00-workflow.mdc or .cursor/commands/ship.md missing"
fi

echo ">>> [6] doc/pipeline_test_report*.md"
if compgen -G 'doc/pipeline_test_report*.md' >/dev/null; then
  ls -1 doc/pipeline_test_report*.md
  echo "<<< OK"
else
  warn "no doc/pipeline_test_report*.md (阶段 14 留档)"
fi

echo "================================================================"
if ((fail)); then
  echo "RESULT: FAIL"
  exit 1
fi
echo "RESULT: PASS (仅仓库内项；§7 其余见 doc/definition_of_done_acceptance.md)"
exit 0
