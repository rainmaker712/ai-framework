#!/usr/bin/env bash
# PreToolUse 가드 — Claude Code와 Codex가 함께 쓴다.
# 실수 방지용이다. 실제 경계는 샌드박스다 (scripts/execute.py 기본 모드).
# stdin: 훅 JSON (.tool_input.command). exit 2 = 차단, stderr가 에이전트에게 전달된다.
cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null)
[ -z "$cmd" ] && exit 0

deny() { echo "BLOCKED: $1 — 필요하면 사람에게 요청하라." >&2; exit 2; }

# 공백·따옴표를 정리해 단순 변형(rm  -r -f, "rm" -rf)을 같이 잡는다.
norm=$(printf '%s' "$cmd" | tr -d "\"'\\\\" | tr -s '[:space:]' ' ')

if printf '%s' "$norm" | grep -qE '(^|[^[:alnum:]_])rm( -[[:alnum:]-]+)* -([[:alnum:]]*[rR][[:alnum:]]*f|[[:alnum:]]*f[[:alnum:]]*[rR])'; then deny "재귀 강제 삭제(rm -rf)"; fi
if printf '%s' "$norm" | grep -qE '(^|[^[:alnum:]_])rm .*(-r|-R|--recursive) .*(-f|--force)|(^|[^[:alnum:]_])rm .*(-f|--force) .*(-r|-R|--recursive)'; then deny "재귀 강제 삭제(rm -r -f)"; fi
if printf '%s' "$norm" | grep -qE 'git push .*(--force( |$)|-f( |$)| \+[[:alnum:]_/.-]+)'; then deny "git force push"; fi
if printf '%s' "$norm" | grep -qE 'git reset .*--hard'; then deny "git reset --hard"; fi
if printf '%s' "$norm" | grep -qE 'git clean .*-[[:alnum:]]*f'; then deny "git clean -f"; fi
if printf '%s' "$norm" | grep -qE 'git (checkout|restore)( [^&|;]*)? \.( |$)'; then deny "작업 트리 전체 되돌리기"; fi
if printf '%s' "$norm" | grep -qiE '(DROP (TABLE|DATABASE|SCHEMA)|TRUNCATE TABLE)'; then deny "파괴적 SQL"; fi
exit 0
