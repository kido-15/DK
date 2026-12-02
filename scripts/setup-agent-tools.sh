#!/usr/bin/env bash
# Claude Code / Codex 확장 도구 일괄 설치 (반복 실행해도 안전)
#
#   Claude Code : harness (revfactory/harness), oh-my-claudecode (Yeachan-Heo/oh-my-claudecode)
#   Codex       : Codex CLI, oh-my-codex (omx), codex-harness (revfactory/codex-harness)
#   단독 CLI    : gajae-code (gjc), Aside CLI (aside)
#
# 사용법: bash scripts/setup-agent-tools.sh
# 요구사항: node/npm 20+, bun 1.4+, git (claude/codex CLI는 없으면 해당 단계만 건너뜀)

set -u
export PATH="$HOME/.bun/bin:$HOME/.local/bin:$PATH"
log() { printf '\n[setup-agent-tools] %s\n' "$*"; }
step() { "$@" || log "경고: '$*' 실패 (계속 진행)"; }

# ---------- Claude Code 플러그인 ----------
if command -v claude >/dev/null 2>&1; then
  log "Claude Code 플러그인: harness, oh-my-claudecode"
  step claude plugin marketplace add revfactory/harness
  step claude plugin install harness@harness-marketplace
  step claude plugin marketplace add Yeachan-Heo/oh-my-claudecode
  step claude plugin install oh-my-claudecode@omc
else
  log "claude CLI 없음 → Claude Code 플러그인 단계 건너뜀"
fi

# ---------- Codex CLI + oh-my-codex ----------
if command -v npm >/dev/null 2>&1; then
  if ! command -v codex >/dev/null 2>&1; then
    log "Codex CLI 설치"
    step npm install -g @openai/codex
  fi
  log "oh-my-codex 설치 + 사용자 범위 setup"
  step npm install -g oh-my-codex
  command -v omx >/dev/null 2>&1 && step omx setup --scope user
else
  log "npm 없음 → Codex / oh-my-codex 단계 건너뜀"
fi

# ---------- Codex용 하네스 ----------
if command -v codex >/dev/null 2>&1; then
  log "Codex 플러그인: codex-harness"
  # 주의: omx setup 이 ~/.codex/config.toml 을 다시 쓰면서 플러그인 등록이 사라질 수 있으므로
  #       반드시 omx setup 다음에 실행하고, 남은 마켓플레이스 캐시는 지운 뒤 다시 등록한다.
  if ! codex plugin list 2>&1 | grep -q 'codex-harness@codex-harness'; then
    codex plugin marketplace remove codex-harness >/dev/null 2>&1 || true
    step codex plugin marketplace add https://github.com/revfactory/codex-harness.git
    step codex plugin add codex-harness@codex-harness
  fi
fi

# ---------- gajae-code (gjc) ----------
if command -v bun >/dev/null 2>&1; then
  log "gajae-code 설치 (bun 전역 패키지)"
  step bun install -g gajae-code
else
  log "bun 없음 → gajae-code는 공식 설치기 사용 권장: https://github.com/Yeachan-Heo/gajae-code#quick-start"
fi

# ---------- Aside CLI (aside) ----------
# 공식 설치기: https://docs.aside.com/help/developers.md (macOS/Linux, ~/.local/bin/aside)
if ! command -v aside >/dev/null 2>&1; then
  log "Aside CLI 설치"
  step bash -c 'curl -fsSL https://releases.aside.com/install.sh | bash'
fi

log "완료"
