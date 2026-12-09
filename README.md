# Claude Code 작업 셋업

이 저장소는 AI 에이전트와 혼자 제품을 만들 때 쓰는 Claude Code 스킬, hook, 전역 지침을 모아 둔 곳입니다.

에이전트는 잊어버리고, 같은 실수를 반복하고, 끝나지 않은 일을 끝났다고 말합니다. 이 셋업은 그 세 가지를 작업 방식으로 막습니다.

- **판단은 앞에서 한 번만 합니다.** 무엇을 왜 만들지는 상위 모델과 정하고, 하위 모델은 정해진 대로 구현만 합니다.
- **검증이 통과해야 끝입니다.** 통과하면 바로 커밋하고, 더 테스트하거나 다시 검토하지 않습니다. 실패하면 정해진 횟수만 고치고 멈춥니다.
- **되돌릴 수 없는 일은 막아 둡니다.** 위험한 명령은 hook이 차단하고, 위험한 변경은 사람이 확인합니다.

## 작업 흐름

```mermaid
flowchart LR
    G["/grilling<br/>만들 가치 판단"] --> S["/spec<br/>한 쪽 설계"]
    S --> T["/track<br/>큰 작업 나누기"]
    S --> O["/order<br/>작은 작업 넘기기"]
    T --> I["새 세션 · 하위 모델<br/>구현 + 검증 + 커밋"]
    O --> I
    I --> D["/debrief<br/>무엇이 바뀌었나"]
    I -->|위험: 높음| R["/code-review<br/>새 세션 · 상위 모델"]
    R --> D
```

전부 거칠 필요는 없습니다. 이미 만들기로 정했다면 `/grilling`을 건너뛰고, 작은 수정은 스킬 없이 바로 요청합니다. 버그나 장애가 생기면 `/debugging`을 따로 씁니다.

## 스킬

| 스킬 | 하는 일 | 모델 | 결과물 |
| --- | --- | --- | --- |
| [`grilling`](skills/grilling/SKILL.md) | 질문 5개 이내로 만들 가치와 핵심 결정을 따져 봅니다. 결론은 만들기, 먼저 확인하기, 만들지 않기 중 하나입니다 | 상위 | 채팅 |
| [`spec`](skills/spec/SKILL.md) | 문제, 동작, 완료 기준, 권한, 실패할 때의 동작을 한 쪽으로 정합니다. 사용자가 승인하기 전에는 구현하지 않습니다 | 상위 | `docs/specs/*.md` (git 제외) |
| [`track`](skills/track/SKILL.md) | 큰 작업을 검증 단위로 나눠 `TRACK.md`에 적습니다. 하위 모델이 이 파일만 읽고 이어서 할 수 있게 합니다 | 계획은 상위, 구현은 하위 | `TRACK.md` (git 제외) |
| [`order`](skills/order/SKILL.md) | 한 세션에 끝나는 작업 1~3개를 다른 세션에 붙여 넣을 지시서로 만듭니다 | 작성은 상위, 구현은 하위 | 지시서 |
| [`debrief`](skills/debrief/SKILL.md) | AI가 한 일을 25줄 안에 설명합니다. 대신 내린 결정, 테스트한 것과 안 한 것, 직접 볼 곳을 짚습니다 | 상위 | 채팅 |
| [`debugging`](skills/debugging/SKILL.md) | 장애는 복구부터 하고, 버그는 재현한 뒤 증거로 원인을 좁힙니다 | 상위 | 원인, 증거, 남은 미확인 |

사람이 읽는 사용 설명서는 [GUIDE.md](GUIDE.md)에 있습니다.

## 숫자로 정한 멈춤 기준

에이전트는 스스로 멈추는 시점을 잘 모릅니다. 그래서 셀 수 있는 기준으로 정했습니다.

| 상황 | 기준 | 어디에 |
| --- | --- | --- |
| 검증 실패 | 수정 2번까지. 그래도 실패하면 Blocked로 옮기고 멈춤 | `track`, `order` |
| 원인 찾기 | 틀린 원인 3개, 실패한 수정 2번, 아무것도 배제하지 못한 확인 3번이면 멈추고 보고 | `debugging` |
| 검증 통과 | 테스트 추가, 재검토, 같은 검사 반복 없이 바로 커밋 | `track`, `order` |
| 지시에 없는 선택 | 사용자에게 보이는 동작, 공개 API, 데이터 구조, 새 의존성을 바꾸면 추측하지 않고 질문 | `track`, `order` |
| 위험한 변경 | 로그인, 권한, 결제, 개인정보, DB 데이터, 배포, 동시성은 `위험: 높음`으로 표시하고 사람이 확인할 때까지 대기 | `track` |
| 세션 정리 | 작업이 끝났거나 컨텍스트가 약 20만 토큰이면 새 세션 | [GUIDE.md](GUIDE.md) |

## Hook

[`settings.example.json`](settings.example.json)에서 Bash 명령 전에 두 hook을 실행합니다.

| hook | 하는 일 |
| --- | --- |
| [`danger-guard.sh`](hooks/danger-guard.sh) | `rm -rf`(빌드·캐시 폴더 제외), 강제 push, `reset --hard`, `DROP`/`TRUNCATE`/WHERE 없는 `DELETE`, `docker compose down -v`, 방화벽 초기화, `.env`·인증 파일·hook 자체 수정을 막습니다. 애매하면 사용자에게 묻고, 준비나 파싱에 실패하면 차단합니다(fail-closed). 결정은 비밀값을 가린 채 로그에 남깁니다 |
| [`git-guard.sh`](hooks/git-guard.sh) | 커밋하지 않은 변경을 버리는 git 명령 전에 확인을 받습니다 |

같은 설정 파일의 `permissions.deny`는 `.env`, 키 파일, `~/.ssh`, 전역 Claude 설정과 hook 파일의 수정을 막습니다. 에이전트가 자기 안전장치를 풀 수 없게 하기 위해서입니다.

## 전역 지침

[`global-CLAUDE.md`](global-CLAUDE.md)는 모든 프로젝트에 적용하는 짧은 규칙입니다. 그중 하나는 **같은 지적을 두 번 하면 lint 규칙, 테스트, hook을 제안하라**입니다. 사람이 반복해서 말하는 대신 기계가 막게 하자는 원칙입니다.

## 설치

```bash
git clone https://github.com/answndud/skills.git
mkdir -p ~/.claude/skills ~/.claude/hooks
cp -R skills/* ~/.claude/skills/
cp hooks/*.sh ~/.claude/hooks/ && chmod +x ~/.claude/hooks/*.sh
```

hook은 `jq`와 `perl`이 필요합니다. `settings.example.json`의 `hooks`와 `permissions`를 `~/.claude/settings.json`에 직접 합치세요. 기존 설정을 덮어쓰지 않도록 복사하지 말고 합칩니다. `global-CLAUDE.md`는 필요한 줄만 `~/.claude/CLAUDE.md`에 옮기면 됩니다.

## 구조

```text
skills/<이름>/SKILL.md   Claude가 읽는 지침(영어, 출력은 한국어)
hooks/                   Bash PreToolUse hook
settings.example.json    hook 등록과 수정 금지 경로
global-CLAUDE.md         전역 지침
GUIDE.md                 사람이 읽는 사용 설명서
```
