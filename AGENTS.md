# 프로젝트: {프로젝트명}

> Codex와 Claude Code가 함께 읽는 **단일 규칙 소스**다.
> Claude는 `CLAUDE.md`의 `@AGENTS.md` import로 읽는다. 규칙은 여기에만 적는다.

## 작업 원칙
- 레포가 기준이다. 의도는 `docs/PRD.md`, 구조는 `docs/ARCHITECTURE.md`, 결정은 `docs/ADR.md`에서 읽는다.
- 질문, 설명, 리뷰, 계획 요청은 읽기 전용이다. 아무것도 바꾸지 않는다.
- 문서에 근거가 없는 정책(한도, 권한, 외부 동작)은 지어내지 않는다. 선택지가 갈리면 멈추고 묻는다.
- 완료는 실행 결과로만 주장한다. `bash scripts/verify.sh`가 통과해야 한다.
- 여러 step으로 나눌 작업은 `harness` 스킬로 `phases/`에 기록한다. 계획 기록은 `phases/` 한 곳뿐이다.

## 기술 스택
- {언어/런타임 (예: Python 3.12)}
- {주요 라이브러리 (예: httpx, pydantic)}
- {실행 환경 (예: cron / GitHub Actions / k8s CronJob)}

## 아키텍처 규칙
- CRITICAL: {절대 지켜야 할 규칙 1 (예: 외부 시스템 쓰기는 반드시 dry-run 옵션을 거친다)}
- CRITICAL: {절대 지켜야 할 규칙 2 (예: 자격증명은 환경변수로만 받고 코드와 로그에 남기지 않는다)}
- {일반 규칙 (예: 연동 코드는 services/, 작업 단위는 jobs/에 둔다)}

## 개발 프로세스
- CRITICAL: 새 기능은 테스트를 먼저 쓰고, 그 테스트를 통과하는 구현을 작성한다 (TDD).
- 커밋 메시지는 conventional commits 형식을 따른다 (feat:, fix:, docs:, refactor:).
- lint, test 명령을 정하면 `scripts/verify.sh`에 추가한다. 훅, 실행기, CI가 모두 이 파일을 실행한다.

## 명령어
```bash
bash scripts/verify.sh                                      # 전체 검증 (훅·실행기·CI 공용)
python3 scripts/execute.py <phase> [--agent codex|claude]   # phase step 자동 실행 (샌드박스)
```
