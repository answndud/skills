---
name: order
description: Write a prompt that hands work to another session, whether to a cheaper model or to continue a long conversation afresh, precise enough that it finishes without drifting or looping.
argument-hint: "[work to hand over; defaults to what was just discussed]"
disable-model-invocation: true
---

# Order

Write a prompt for another session to do the work. Assume a less capable model unless the user says otherwise. It follows explicit instructions well, but it fills gaps with guesses, wanders into adjacent problems, and keeps testing and polishing finished work. Settle what needs judgment here, so that what remains is execution.

Output the prompt in one code block, ready to paste. Do not implement the work or create files. Do not start or offer a new session either; the user pastes the prompt, or asks for a session after seeing it. The executor has none of this conversation, so the prompt must stand on its own. Leave out secrets and personal data.

When the same or a stronger model will continue, keep the context and the rules but let it make the design choices that do not need the user.

## Preparing

- **Decide.** Resolve design choices from the conversation, the code, and project documents. Ask the user about those only they can settle before writing the prompt.
- **Fix the starting point.** The new session may open in a separate worktree, so write paths relative to the repository root. Files that git ignores, such as specs and `TRACK.md`, may be missing there; copy what the executor needs from them into the prompt. Name the branch to start from. If the work depends on uncommitted changes, tell the user before giving the prompt. The executor commits each finished task on the current branch unless the user wants otherwise.
- **Carry over what the conversation settled.** Include the user's instructions that still apply, such as files not to touch, in their own meaning, and approaches already tried and dropped with the reason. Leave out the rest of the history.
- **Check every reference.** Confirm that each path, symbol, and command exists, and mark files to be created as new. A wrong reference is where wandering starts. Read the code the work touches, not the whole repository.
- **Make the check decisive.** Run a quick, safe command once now, unless this conversation already shows its result, and note failures that already exist, so the executor does not chase them. When no command applies, as in documentation, list two or three things to confirm in one pass.
- **Size.** Include what fits one session, usually one to three tasks, each judged by one check. Tell the user what you left for a later prompt.
- **Exclude what tempts.** List the detours this executor would plausibly take, such as a nearby refactor or a known unrelated failing test, not generic prohibitions.
- **Do not write the code.** Give signatures, data shapes, and logic that is easy to get wrong. Beyond that, the expensive model is doing the implementation.
- **Hold back work that is too hard.** When a task cannot be reduced to execution, leave it out and tell the user why it needs a stronger model.

## Prompt

Drop any line with nothing specific to say. Adjust the limits when the work calls for it, in things the executor can count, such as attempts; it cannot measure its own token use.

````text
<저장소 이름> 저장소의 현재 작업 폴더에서 아래 작업을 순서대로 해줘. 이 작업까지만 하고 끝내.

목표: <이 작업이 왜 필요하고 무엇이 달라지는지 한두 문장>
시작 상태: <브랜치. 이미 실패 중인 검사>
먼저 읽을 파일: <상대 경로와 볼 부분>
지킬 것: <사용자가 정한 제한과 선호>
이미 실패한 방법: <방법과 실패한 이유>

1. <작업 이름>
   - 작업: <바꿀 파일과 동작, 따라 할 기존 코드>
   - 제외: <빠지기 쉬운 옆길과 하지 않는 이유>
   - 완료: <관찰 가능한 결과>
   - 검증: <정확한 명령, 또는 한 번만 확인할 항목 2~3개. 테스트를 추가한다면 어떤 것 몇 개인지>
   - 중단: <이 작업에서 멈춰야 하는 구체적 상황>

규칙:
- 검증이 통과하면 그 작업은 끝이다. 테스트를 더 추가하거나 다시 검토하거나 같은 검사를 또 돌리지 말고, 그 작업의 변경만 커밋한 뒤 다음 작업으로 넘어간다. 새 브랜치를 만들지 않고 현재 브랜치에 커밋한다. push, 머지, 배포는 하지 않는다.
- 검증이 실패하면 수정은 2번까지만 한다. 그래도 실패하거나, 필요한 명령이 훅이나 권한에 막히거나, 중단 상황이 되면 그 작업을 멈춘다. 막힌 명령을 우회하지 않는다. 그 작업에서 바꾼 파일이 남아 있으면 되돌리거나 치우지 말고 거기서 끝낸다. 없을 때만 거기에 의존하지 않는 다음 작업으로 간다.
- 작업 중 발견한 다른 문제는 고치지 말고 마지막 보고에 한 줄로 적는다. 지금 작업을 막을 때만 고치고, 이것도 수정 횟수에 포함한다.
- 지시에 없는 선택이 사용자에게 보이는 동작, 공개 API, 데이터 구조, 새 의존성을 바꾼다면 추측하지 말고 그 작업을 멈춘 뒤 마지막 보고에 질문을 적는다. 그 밖의 선택은 주변 코드를 따라 정하고 계속한다.
- 끝나면 완료한 작업과 커밋, 검증 결과, 막힌 것(시도한 것, 오류, 수정 중인 파일), 발견한 문제만 짧게 보고한다.
````

Write in Korean unless the repository or the user prefers another language.
