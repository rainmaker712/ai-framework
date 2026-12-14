#!/usr/bin/env bash
# 이 레포의 단일 검증 진입점.
# Claude Stop 훅, scripts/execute.py(step 완료 게이트), CI가 모두 이 파일을 부른다.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== harness 실행기·가드 테스트"
python3 -m pytest scripts/test_execute.py scripts/test_guard.py -q -p no:cacheprovider

# ---------------------------------------------------------------------------
# 프로젝트 검증 — 스택을 정하면 여기에 lint / test / build 명령을 추가한다.
# 예:
#   ruff check .
#   pytest tests
# ---------------------------------------------------------------------------
