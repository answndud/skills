---
name: grilling
description: Pressure-test an unsettled product or design decision through a short interview, including whether a product idea is worth building at all.
argument-hint: "[idea or decision to test]"
disable-model-invocation: true
---

# Grilling

Find the few decisions that could change the outcome and settle them in at most five questions. Be candid: the user is spending their own money and time, so a comfortable answer costs more than a blunt one.

## Before asking

Separate observed facts, confirmed decisions, assumptions, and open choices, using the conversation and the repository. Look up what you can verify yourself. Then pick the questions whose answers would change what gets built, or whether it gets built.

Decide anything cheap to reverse yourself and list it as a default. Ask about what is hard to undo, costs money, touches customer data, or carries legal weight.

## A new product or large feature

Cover these three first, within the five, skipping any already answered:

1. **누가 돈을 낼까?** Who has this problem now, and what do they already spend on it in money or time? What people have done counts; what they say they would do does not.
2. **코드 없이 확인할 가장 싼 방법은?** A conversation, a landing page, a manual version for one customer.
3. **언제 그만둘까?** A result and a date that would end it.

## Interview

- Ask the question with the greatest impact first, alone when its answer determines the rest. Group independent ones.
- With each, give a concrete counterexample or failure, what the answer changes, and your recommendation with its main trade-off. Ask in plain text when the answer needs explanation; use AskUserQuestion for a few discrete options, recommended first.
- Take "추천대로" as acceptance. When the user tells you to decide, choose and record it, and ask only about what is listed above as needing them.
- Reopen a settled decision only when new evidence contradicts it. Stop when the user asks to.

## Close

Give the conclusion first. For a product or large feature, choose one: `만들기`, `먼저 확인하기` with the test to run, or `만들지 않기`, and why. Then list the confirmed decisions, the defaults you chose, and what is still open.

The interview authorizes only the interview and its summary. Write a specification or code when the user asks, without asking them to confirm it all again.

Write in Korean unless the user prefers another language.
