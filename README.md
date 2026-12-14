# ai-framework

새 AI 프로젝트를 시작할 때 복사해 쓰는 가벼운 에이전트 기본 구조다.
Codex와 Claude Code가 같은 규칙, 스킬, 검증을 함께 쓴다. 파일은 20개이고 의존성은 `python3`, `jq`, `pytest`뿐이다.

## 시작하기

```bash
# 1. 이 레포를 템플릿으로 새 프로젝트를 만든다 (또는 파일을 복사한다)
# 2. 에이전트를 연다
codex            # 처음 한 번 프로젝트 신뢰(trust)를 승인해야 레포 훅이 켜진다
claude

# 3. 첫 요청
#    "docs/PRD.md, ARCHITECTURE.md, ADR.md와 AGENTS.md의 {...}를 나와 같이 채우자"
# 4. 구현할 준비가 되면
#    Codex:  $harness      Claude:  /harness
```

`harness` 스킬이 문서를 읽고 → 논의하고 → step을 설계해 `phases/`에 적는다. 그다음 실행한다.

```bash
python3 scripts/execute.py <phase>                 # codex (기본)
python3 scripts/execute.py <phase> --agent claude  # claude
python3 scripts/execute.py <phase> --push          # 끝나면 브랜치 push
```

## 전체 골격

```
ai-framework/
│
├── AGENTS.md ················ ★ 단일 규칙 소스 (Codex 자동 로드)
├── CLAUDE.md ················ "@AGENTS.md" 한 줄 (Claude용)
│
├── docs/ ···················· 사람이 채우는 "의도" — step마다 프롬프트에 주입된다
│   ├── PRD.md                   무엇을 만드나
│   ├── ARCHITECTURE.md          어떻게 구성하나
│   └── ADR.md                   왜 그렇게 정했나
│
├── .agents/skills/ ·········· 공용 스킬
│   ├── harness/                 탐색 → 논의 → step 설계 → 실행   ($harness · /harness)
│   └── harness-review/          규칙·아키텍처 기준 리뷰
│
├── .claude/
│   ├── skills -> ../.agents/skills   같은 스킬 (심볼릭 링크)
│   └── settings.json            가드 훅 + 종료 시 검증 훅
├── .codex/hooks.json ········ 가드 훅
│
├── phases/ ·················· 작업 계획·실행 대기열 (계획 기록은 여기 한 곳)
│   ├── index.json
│   └── <phase>/                 index.json + step0.md, step1.md …
│
├── scripts/
│   ├── execute.py               step 순차 실행기
│   ├── verify.sh              ★ 단일 검증 진입점 (lint·test 명령을 여기에 추가)
│   ├── hooks/guard-bash.sh      위험 명령 차단 (두 에이전트 공용)
│   ├── hooks/stop-verify.sh     Claude가 끝내기 전 verify.sh 실행
│   └── test_execute.py, test_guard.py
│
└── .github/workflows/verify.yml   CI — verify.sh 실행
```

## 동작 흐름

```
   사람: docs/PRD · ARCHITECTURE · ADR 작성
                    │
                    ▼
              ┌───────────┐
              │ AGENTS.md │  규칙 · CRITICAL 제약 · 명령어
              └─────┬─────┘
        자동 로드   │   @import
        ┌───────────┴───────────┐
        ▼                       ▼
   ┌─────────┐  공용 스킬  ┌─────────────┐
   │  Codex  │◄──────────►│ Claude Code │
   └────┬────┘  공용 가드  └──────┬──────┘
        └───────────┬─────────────┘
                    ▼
        harness 스킬: step 설계 → phases/<phase>/stepN.md
                    ▼
        python3 scripts/execute.py <phase>
   ┌─────────────────────────────────────────────────────┐
   │ step마다 (샌드박스 안에서)                            │
   │   규칙+docs 주입 → 에이전트 실행 → verify.sh 게이트   │
   │     통과    → 실행기가 커밋 → 다음 step               │
   │     실패    → 에러를 넣어 재시도 (최대 3회)           │
   │     blocked → 사람 개입 대기 후 중단                  │
   └─────────────────────────────────────────────────────┘
                    ▼
        harness-review → feat-<phase> 브랜치 → PR → CI(verify.sh)
```

## 안전장치

| 장치 | 무엇을 막나 | 적용 대상 |
|---|---|---|
| 샌드박스 (실행기 기본) | 작업 디렉토리 밖 쓰기, 네트워크 | Codex, Claude |
| 가드 훅 | `rm -rf`, force push, `reset --hard`, `git clean -f`, 파괴적 SQL | Codex, Claude |
| 검증 | `verify.sh`가 실패한 step의 완료 처리 | 실행기, Claude Stop 훅, CI |

- 샌드박스가 실제 경계다. 가드 훅은 정규식이라 실수 방지용으로만 본다.
- 샌드박스 안에서는 네트워크가 막힌다. 패키지 설치나 외부 API 호출이 필요한 step은 사람이 미리 준비하거나,
  격리된 환경(컨테이너)에서 `--unsafe`로 돌린다. `--unsafe`는 승인과 샌드박스를 모두 끈다.
- Codex는 프로젝트를 신뢰(trust)하기 전에는 `.codex/hooks.json`을 읽지 않는다. 새 레포에서 한 번 승인한다.
- 민감한 데이터를 다루는 프로젝트는 실제 자격증명을 작업 디렉토리 안에 두지 않는다.

## 새 프로젝트에서 채울 것

1. `AGENTS.md`의 `{...}`에 스택과 CRITICAL 규칙을 적는다.
2. `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/ADR.md`를 채운다.
3. `scripts/verify.sh` 하단에 프로젝트의 lint, test 명령을 넣는다. 훅, 실행기, CI에 한 번에 반영된다.
4. `.github/workflows/verify.yml`에 프로젝트 의존성 설치 단계를 넣는다.

## 출처

- [harness_framework](https://github.com/jha0313/harness_framework)에서 기획 문서 템플릿과 step 실행기를 가져왔다.
- [repository-harness](https://github.com/hoangnb24/repository-harness)에서 `AGENTS.md` 단일 진입점과 "근거 없는 정책을 지어내지 않는다 / 완료는 실행 결과로 주장한다" 원칙을 가져왔다.
  설치기, 업데이터, 부가 스킬은 가볍게 유지하려고 뺐다. 필요하면 해당 레포의 설치 스크립트를 `--merge` 옵션으로 실행해 추가한다.
