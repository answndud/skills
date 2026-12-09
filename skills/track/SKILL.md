---
name: track
description: Create, update, simplify, or resume implementation work from a persistent TRACK.md. Use for TRACK.md maintenance, session resumption from that file, or when the user wants a repository's implementation plan written to a file such as PLAN.md, not for a plan-mode or in-chat outline.
---

# Track

Maintain one compact `TRACK.md` per repository so the next session, often a less capable model that reads only this file, can do the next work without guessing, drifting, or looping.

## Target

`TRACK.md` lives at the repository root, next to `CLAUDE.md` or `AGENTS.md`. When asked to create or reorganize the plan, move one found elsewhere to the root and update references to its old path. Before writing it, make sure the repository's `.gitignore` lists `/TRACK.md`, since it is never committed. If git already tracks it, leave it tracked and ask the user whether to remove it from the repository.

When the user asks for an implementation plan under another name, such as `PLAN.md`, ask once whether to use `TRACK.md` so the plan does not end up in two files.

Plan maintenance stays within `TRACK.md` and its line in `.gitignore`. Implementation follows the scope of the user's request. Read enough of the code to make the next work executable, and do not audit the whole repository unless the user asks for a broad plan from scratch.

## Shape

```md
> 검증이 통과하면 테스트 추가나 재검토 없이 그 항목의 변경만 커밋하고, 커밋이 된 뒤에 항목을 지우고 다음으로 간다. 커밋이 실패하면 검증 실패로 본다. `TRACK.md`는 커밋하지 않는다. 새 브랜치를 만들지 않고 현재 브랜치에 커밋하며, Git 저장소가 아니면 커밋은 건너뛴다. push, 머지, 배포는 요청받을 때만 한다.
> `위험: 높음` 항목은 검증이 통과해도 지우지 않는다. 커밋하고 메모에 `확인 대기`라고 적은 뒤, 비싼 모델의 새 세션에서 `/code-review medium <커밋>~1..<커밋>`을 한 번 돌려보라고 실제 커밋 해시를 넣어 알리고 끝낸다. 사용자가 확인했다고 하면 지우고 다음으로 간다.
> 검증이 실패하면 수정은 2번까지만 한다. 그래도 실패하거나, 사용자 결정이 필요하거나, 필요한 명령이 훅이나 권한에 막히면 Blocked로 옮긴다. 막힌 명령을 우회하지 않는다. 그 항목에서 바꾼 파일이 `TRACK.md` 말고도 남아 있으면 되돌리거나 치우지 말고 거기서 끝낸다. 없을 때만 그 항목에 의존하지 않는 다음 항목으로 간다.
> 지시에 없는 선택이 사용자에게 보이는 동작, 공개 API, 데이터 구조, 새 의존성을 바꾼다면 추측하지 말고 사용자 결정이 필요한 것으로 본다. 그 밖의 선택은 주변 코드를 따라 정하고 계속한다.
> `작업`이 없는 항목은 시작하지 않는다. 계획을 먼저 채워야 한다고 알리고 끝낸다.
> 발견한 다른 문제는 Backlog에 한 줄만 적는다. 지금 항목을 막을 때만 고치고, 이것도 수정 횟수에 포함한다.
> Backlog는 요청받을 때만 시작한다. Active에 할 수 있는 항목이 없으면 끝낸다.

## Goal

<무엇이 끝나면 완료인지, 관찰 가능한 상태로>

## Active

1. <작업 이름>
   - **작업**: <바꿀 파일과 동작, 따라 할 기존 코드>
   - **제외**: <선택. 빠지기 쉬운 옆길과 하지 않는 이유>
   - **위험**: <선택. 높음, 그리고 잘못되면 생기는 일>
   - **완료**: <관찰 가능한 결과>
   - **검증**: <정확한 명령이나 확인 방법. 테스트를 추가한다면 어떤 것 몇 개인지>
   - **메모**: <선택. 중단 지점, 제약, 검사 결과(통과/실패/미실행)>

## Blocked

- <작업>: <막힌 이유, 시도한 것, 수정 중인 파일> → <풀리는 조건. 사용자 결정이면 무엇을 정해야 하는지>

## Backlog

- <이번 범위 밖의 구체적 작업>
```

Copy the opening rules into every `TRACK.md` as written, since the executor may not have read this skill. Other standing rules for working in the repository belong in `AGENTS.md` or `CLAUDE.md`.

Keep `Active` in execution order; one item is enough for a small change. Leave out `Blocked` and `Backlog` when they are empty. When unrelated goals are in progress at the same time, give each its own `### <이름>` under both `Goal` and `Active`; a single goal needs no subheadings. When the goal is reached, keep the file and write `없음` under `Active`; replace `Goal` when new work starts. Group items into phases only when that clarifies dependencies. Keep these section names so every `TRACK.md` reads the same way, and put anything that does not fit a section into the `메모` of the item it concerns. When asked to create or reorganize the plan, move differently organized content into this shape without dropping anything the next session needs.

## Items

- Group the changes and tests that together deliver one outcome, judged by one check. Split work when each item can be completed and verified on its own once its prerequisites are met.
- Detail the next one to three items in full. A later item needs only its name and `완료` until it comes up, since earlier work will change it.
- Settle design choices while planning. Find answers in the code, ask the user about what only they can decide, and put an item that depends on an open decision in `Blocked`.
- Plan by reading, not by experimenting. Do not write or run prototypes, benchmarks, or other trial code while planning, even in a scratch folder, unless the user asks. When reading does not settle a technical choice, pick the conventional option and let the item's `검증` test it. In an empty folder there is no code to read, so write the plan right away.
- Confirm that the paths, symbols, and commands you write exist, and mark files to be created as new. When no check exists yet, choose one now; do not leave the executor to find it.
- Mark `위험: 높음` on an item that changes login or permissions, payments, personal data, secrets, existing database data or columns, data deletion, deployment, or concurrent processing. Adding a new table or an optional column is not high risk by itself. Put such items as late as their dependencies allow, so that ordinary work is not held up behind them.
- In `제외`, list only detours the executor would plausibly take, such as a nearby refactor or a known unrelated failing test.

## Start command

After writing or updating the plan, give the user a prompt that runs it in a new session, in a code block:

```text
/track TRACK.md의 Active에서 "<첫 항목>"부터 "<마지막 항목>"까지 맨 위 규칙대로 진행해줘. 항목 사이에 계속할지 묻지 말고, 마지막 항목을 마치거나 규칙이 끝내라고 할 때 멈춰. 항목마다 검증 결과와 커밋 해시를 한 줄로 보고하고, 멈추면 이유와 내가 할 일을 알려줘.
```

End the range at the first `위험: 높음` item or the last item before one without `작업`, whichever comes first. Remind the user to open that session in this same folder, since a separate worktree does not have `TRACK.md`.

## Working from the file

1. If a blocked item's changes are still in the working tree, say so and stop until the user decides what to do with them. When the user asks to resume a blocked item, move it to the top of `Active`, treat its leftover changes as its own work, and count fixes afresh. Otherwise start with the first item in `Active`. Compare that item with the code it touches and correct it if it is stale. Do not re-verify finished work or rerun checks recorded as passed.
2. If that item is marked `확인 대기`, tell the user what it changed and what could go wrong, and stop, unless they have already confirmed it.
3. If the next item has no `작업`, say that it needs planning and stop. Fill in its details only when the user asks for planning, then give a new start command.
4. Follow the opening rules, or the ones in the template above if the file lacks them. Leave changes that were there before you started, or that belong to an item still in `Blocked`, out of the commit, except those of a resumed item and the `.gitignore` line for working documents; if they cannot be separated, do not commit and say so.
5. Before ending the session, update the file to match where the work stopped. For unfinished work, say in its `메모` whether each check passed, failed, or was not run; do not run checks just to fill this in.

When the next action is no longer visible at a glance, prune finished items and stale notes.

Write in Korean unless the repository or the user prefers another language. Use the repository's own terms for identifiers and item titles.
