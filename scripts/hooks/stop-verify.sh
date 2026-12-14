#!/usr/bin/env bash
# Stop 훅 — 에이전트가 끝내려 할 때 scripts/verify.sh를 돌린다.
# 실패하면 exit 2로 결과를 에이전트에게 돌려보내 고치게 한다.
input=$(cat)
# 이미 이 훅 때문에 이어서 도는 중이면 통과시킨다 (무한 루프 방지).
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ] && exit 0

root=$(cd "$(dirname "$0")/../.." && pwd)
if ! out=$(bash "$root/scripts/verify.sh" 2>&1); then
  printf 'scripts/verify.sh 실패 — 고친 뒤 끝내라:\n%s\n' "$(printf '%s' "$out" | tail -40)" >&2
  exit 2
fi
exit 0
