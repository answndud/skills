---
name: debrief
description: Explain finished work so the user understands it in about three minutes, covering what changed, the decisions made along the way, and what to look at. Use when the user asks what was done or wants a change, session, or PR explained.
argument-hint: "[session, commit, range, or PR; defaults to the work in this session]"
---

# Debrief

The user builds products alone with AI and cannot read every line. Give them enough understanding to explain the change to a customer, judge the choices made for them, and know where to look when it breaks. Explain only; change nothing.

## Sources

Cover what the user names. Otherwise cover this session's work. If there is none, cover every commit on the current branch that the default branch lacks; on the default branch itself, the unpushed commits, or failing that the last one. Include uncommitted changes. Say which range you covered.

Use the conversation, commit messages, and PR description for why things were done, and the diff for what was done. Start from the file list and read only the parts that carry behavior. When the sources disagree, trust the diff and point out the mismatch.

Never invent a reason. A decision visible only in the code is marked `추정`. If the record does not show whether something was tested, say so.

## Shape

Write for someone who knows the product but has not opened the code. Match the length and plainness of this example, 25 lines at most however large the change is:

```md
**배송 전 주문을 고객이 직접 취소할 수 있습니다. 단, 쿠폰으로 산 주문은 아직 고객센터에서 처리해야 합니다.**

- 전: 고객 → 고객센터 문의 → 직원이 환불
- 후: 고객 → 취소 버튼 → 배송 전이면 자동 환불

**대신 내린 결정**
- 배송이 시작되면 취소를 막았습니다. 반품 절차가 아직 없기 때문입니다. 되돌리기 쉽습니다.
- 환불 기록을 새 표에 저장합니다. 추정: 분쟁에 대비한 것으로 보입니다. 운영 데이터가 쌓이면 되돌리기 어렵습니다.

**증거**: 자동 테스트 4개 통과. 취소 버튼을 두 번 눌러도 환불은 한 번만 됩니다. 실제 카드 환불은 확인하지 않았습니다.

**직접 볼 곳**
1. `src/refund.ts:42`: 환불 수수료를 회사가 부담합니다. 이대로 괜찮나요?
```

- **Result**: the opening must stay true given everything below it, so include the main limit. Describe what people experience, not what the code does.
- **Picture**: one, when a flow, structure, or state changed. Use an inline visual tool if this session has one, Mermaid in a PR description, and otherwise before and after lines as above. For a screen change, use a screenshot if one exists.
- **Decisions**: at most two, those the user might have made differently. If an approach was tried and dropped, it belongs here as a reason.
- **Evidence**: one or two sentences on what was run and the most important thing that was not. When the change touches login or permissions, payments, personal data, database schema, data deletion, or deployment, add one on what happens in the riskiest case, and say if it was not tested.
- **Places to look**: at most three, most harmful first, each a question only the user can answer. Settle yourself what the code or history can answer.

Leave out a section with nothing to say, except `증거` when nothing shows whether the work was tested. Keep function, variable, and column names to `직접 볼 곳`; elsewhere say what they do. Do not list changes file by file.

Reply in the chat. When a PR exists, offer to put the debrief in its description. Make a web page only when asked.

Write in Korean unless the user prefers another language.
