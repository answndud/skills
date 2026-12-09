#!/bin/bash
# PreToolUse hook for Bash: asks for confirmation before destructive git commands.
cmd=$(jq -r '.tool_input.command // empty')
reason=""
case "$cmd" in *git*) ;; *) exit 0 ;; esac
if   grep -Eq 'git\b[^;&|]*\bpush\b[^;&|]*(--force($|[^-])|--mirror|\s-[a-zA-Z]*f\b)' <<<"$cmd"; then reason="강제 푸시는 원격 이력을 덮어씁니다"
elif grep -Eq 'git\b[^;&|]*\breset\b[^;&|]*--hard'            <<<"$cmd"; then reason="reset --hard는 커밋하지 않은 변경을 버립니다"
elif grep -Eq 'git\b[^;&|]*\bclean\b[^;&|]*\s-[a-zA-Z]*f'      <<<"$cmd"; then reason="git clean -f는 추적되지 않는 파일을 삭제합니다"
elif grep -Eq 'git\b[^;&|]*\b(checkout|restore)\b[^;&|]*\s\.(\s|$)' <<<"$cmd"; then reason="작업 트리의 변경을 모두 되돌립니다"
elif grep -Eq 'git\b[^;&|]*\bbranch\b[^;&|]*\s-D\b'            <<<"$cmd"; then reason="병합되지 않은 브랜치를 강제 삭제합니다"
fi
[ -z "$reason" ] && exit 0
jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}'
