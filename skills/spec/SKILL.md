---
name: spec
description: Write or update a one-page specification for a product or feature before it is built, covering the problem, intended behavior, and technical contract, as a file in the repository rather than a shared online doc. Also use for PRD, TRD, requirements, or technical design requests. When the user has not asked for one but the work calls for it, ask for permission before writing.
argument-hint: "[product or feature]"
---

# Spec

Write one page that settles what to build and how, before building it. This is where careful thinking is cheapest: the user approves it, a less capable model may implement from it, and after that the code is the truth.

## Permission

Write when the user asked for this document, by invoking the skill or in their own words. Otherwise, when the work calls for it, say in a sentence what you would specify and why, ask whether to write it, and wait for a yes. If the user declines, continue without it and do not ask again about the same content.

## Target

Use the path the user names, or the repository's existing place for specifications, or `docs/specs/<기능>.md`. Before writing it, make sure the repository's `.gitignore` lists the file or its folder, such as `/docs/specs/`, since it is never committed. If git already tracks it, leave it tracked and ask the user whether to remove it from the repository. Read an existing `PRD.md` or `TRD.md` as input and leave it alone; when the user asks to update one of those, edit it in its own format instead of the one below.

## Shape

```md
# <기능 이름>

상태: 초안 | 승인 | 구현됨 · <날짜>

## 문제

<누가 언제 어떤 문제를 겪고, 지금은 어떻게 해결하는지>

## 가설

- **성공**: <언제까지 무엇이 보이면 계속할지>
- **중단**: <언제까지 무엇이 안 보이면 그만둘지>

## 동작

- **포함**: <사용자가 하거나 보게 되는 것>
- **제외**: <이번에 하지 않는 것>

## 완료 기준

- [ ] <직접 확인할 수 있는 결과>

## 기술 계약

- **데이터**: <저장하는 것, 개인정보 여부>
- **화면·API**: <입력과 출력>
- **권한**: <누가 할 수 있고 누가 못 하는지>
- **실패할 때**: <중복 요청, 외부 서비스 장애, 중간에 끊긴 경우>

## 되돌리기 어려운 것

- <결정과 되돌리는 비용>

## 정해야 할 것

- <질문>: <추천과 이유>
```

Keep it to a page; split a feature that does not fit. Drop sections that do not apply. `가설` is for something customers will see; an internal change does not need one.

## Writing

- **Read first.** Look at the code, schema, and conventions the feature touches, so that the contract fits this system. Name only paths and interfaces that exist, or mark them as new.
- **Do not invent the business.** Users, demand, and numbers come from the user or from evidence. Mark anything else `가정`. If nothing supports the problem, say so plainly and suggest `/grilling` before building.
- **Decide what you can.** Choose the simplest design that meets the criteria. Put in `정해야 할 것` only what needs the user: scope, money, customer data, legal duties, or anything hard to undo. Ask about it before they approve.
- **Make it checkable.** Each behavior needs a criterion someone can observe. "빠르다" is not one; "목록이 1초 안에 보인다" is.

Show the user the problem, the behavior, and the open decisions in a few lines, and ask for approval. Do not implement before that.

## After building

Set the status to `구현됨` and stop maintaining it. A later change in behavior gets its own spec. Suggest adding what every session needs to the project's `CLAUDE.md`, one line each: structure, commands, and decisions that are hard to reverse, with the reason.

Write in Korean unless the repository or the user prefers another language.
