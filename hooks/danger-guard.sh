#!/bin/bash
# PreToolUse hook for Bash.
#   deny : 되돌리기 어려운 명령은 차단
#   ask  : 주의가 필요한 명령은 사용자 확인
# 결정(deny/ask)은 blocked.log에 기록한다. git 관련 일부 확인은 git-guard.sh가 담당.
# Fail closed: 준비/파싱 실패 시 exit 2 → Claude Code가 호출을 차단한다.
fail() { echo "danger-guard: $1 — 안전을 위해 차단합니다" >&2; exit 2; }
command -v jq   >/dev/null 2>&1 || fail "jq를 찾을 수 없음"
command -v perl >/dev/null 2>&1 || fail "perl을 찾을 수 없음"
input=$(cat) || fail "입력을 읽지 못함"
cmd=$(jq -er '.tool_input.command // ""' <<<"$input" 2>/dev/null) || fail "입력 JSON 파싱 실패"
cwd=$(jq -r '.cwd // ""' <<<"$input" 2>/dev/null)
[ -z "$cmd" ] && exit 0
set -f   # 토큰 분리 시 glob 확장 방지
LOG=${DANGER_GUARD_LOG:-$HOME/.claude/hooks/blocked.log}

# 커밋 메시지(-m "...", heredoc) 안의 단어 때문에 오탐하지 않도록 검사 대상에서 제외
scan=$cmd
if grep -Eq 'git[[:space:]]+commit' <<<"$scan"; then
  scan=$(perl -0pe 's/(-m|--message)(=|\s+)"(\\.|[^"\\])*"/$1 ""/g; s/(-m|--message)(=|\s+)\x27[^\x27]*\x27/$1 \x27\x27/g; s/<<-?\s*[\x27"]?(\w+)[\x27"]?.*?^\s*\1\s*$//msg' <<<"$scan") \
    || fail "명령 전처리 실패"
fi
flat=$(tr '\n' ' ' <<<"$scan" | sed -E 's/\\[nrt]/ /g')   # 여러 줄 SQL 검사용(문자 그대로의 \n도 공백으로)
segs=$(tr ';&|' '\n\n\n' <<<"$scan")      # 명령 단위 검사용

decision=""; reason=""
deny() { if [ "$decision" != deny ]; then decision=deny; reason=$1; fi; }
ask()  { if [ -z "$decision" ]; then decision=ask; reason=$1; fi; }
m()  { grep -Eq  "$1" <<<"$scan"; }
mi() { grep -Eiq "$1" <<<"$flat"; }
S='[[:space:]]'; Q='([[:space:]"'\'')]|$)'; B='(^|[[:space:]"'\''(`])'

# ---------- 파일 삭제 ----------
# 프로젝트 안의 빌드/캐시 폴더(단순 상대경로)는 rm -rf 허용
SAFE='^(\./)?([A-Za-z0-9_-][A-Za-z0-9_.-]*/)*(node_modules|dist|build|out|\.next|\.nuxt|\.output|\.svelte-kit|\.turbo|\.cache|\.parcel-cache|\.vite|coverage|target|__pycache__|\.pytest_cache|\.mypy_cache|\.ruff_cache|\.venv|venv|\.tox)/?$'
while IFS= read -r seg; do
  r=$(grep -Eo "${B}(sudo${S}+)?rm${S}.*" <<<"$seg" | head -1); [ -z "$r" ] && continue
  rec=0; force=0; unsafe=0
  for tok in ${r#*rm}; do
    tok=${tok//\"/}; tok=${tok//\'/}; tok=${tok//\`/}; tok=${tok//)/}
    case $tok in
      ""|--) ;;
      --recursive) rec=1 ;;
      --force) force=1 ;;
      --*) ;;
      -*) [[ $tok == *[rR]* ]] && rec=1; [[ $tok == *f* ]] && force=1 ;;
      *) [[ $tok =~ $SAFE ]] || unsafe=1 ;;
    esac
  done
  [ $rec = 1 ] && [ $unsafe = 1 ] || continue
  if [ $force = 1 ]; then deny "rm -rf(재귀 강제 삭제)는 차단되어 있습니다(빌드·캐시 폴더 제외)"
  else ask "rm -r(재귀 삭제)는 확인이 필요합니다"; fi
done <<<"$segs"
m "${B}rm${S}[^;&|]*\.git([[:space:]/\"']|$)" && deny ".git 디렉터리 삭제는 차단되어 있습니다"
m "find${S}[^;&|]*(-delete|-exec(dir)?${S}+(sudo${S}+)?rm${S})" && ask "find로 파일을 지우는 명령은 확인이 필요합니다"
m "xargs${S}+(-[^[:space:]]+${S}+)*(sudo${S}+)?rm${Q}" && ask "xargs rm은 확인이 필요합니다"

# ---------- git ----------
G="git${S}[^;&|]*"
m "${G}push[^;&|]*(--force(\$|[^-])|--mirror|${S}-[a-zA-Z]*f(${S}|\$)|${S}\+[^[:space:]]+)" && deny "강제 푸시(--force/-f/+refspec/--mirror)는 차단되어 있습니다"
m "${G}push[^;&|]*(--force-with-lease|--delete|${S}-d(${S}|\$)|${S}:[^[:space:]]+)" && ask "force-with-lease 푸시나 원격 브랜치 삭제는 확인이 필요합니다"
m "${G}reset[^;&|]*--hard" && deny "git reset --hard는 차단되어 있습니다"
m "${G}clean[^;&|]*${S}-[a-zA-Z]*f" && deny "git clean -f는 차단되어 있습니다"
m "${G}(filter-branch|filter-repo|update-ref${S}+-d|reflog${S}+(expire|delete))" && deny "git 이력 재작성/삭제 명령은 차단되어 있습니다"
m "${G}stash${S}+(clear|drop)" && ask "git stash clear/drop은 확인이 필요합니다"
ENVSAFE='s/\.env\.(example|sample|template|dist|bak|backup|orig)/_envsafe_/g'
scan_env=$(sed -E "$ENVSAFE" <<<"$scan")
GADD="git(${S}[^;&|]*)?${S}add${S}"
grep -Eq "${GADD}([^;&|]*[[:space:]/\"'])?\.env(\.[A-Za-z0-9_.-]+)?${Q}" <<<"$scan_env" && deny ".env를 git에 추가하는 것은 차단되어 있습니다"
m "${GADD}([^;&|]*${S})?(-f|--force)${Q}" && ask "git add -f(무시 파일 강제 추가)는 확인이 필요합니다"

# ---------- 데이터베이스 (여러 줄 SQL 포함) ----------
mi '\bdrop[[:space:]]+(table|database|schema|collection|index|view)\b' && deny "DROP 문은 차단되어 있습니다"
mi '\btruncate[[:space:]]+(table[[:space:]]+)?[a-z_"`]' && deny "TRUNCATE 문은 차단되어 있습니다"
while IFS= read -r stmt; do
  grep -Eiq '\bdelete[[:space:]]+from\b' <<<"$stmt" && ! grep -Eiq '\bwhere\b' <<<"$stmt" \
    && deny "WHERE 없는 DELETE FROM은 차단되어 있습니다"
done < <(tr ';' '\n' <<<"$flat")
m "(^|[;&|[:space:]])(dropdb|dropuser)${S}" && deny "dropdb/dropuser는 차단되어 있습니다"
mi '(dropDatabase\(|flushall|flushdb|prisma[[:space:]]+migrate[[:space:]]+reset|prisma[[:space:]]+db[[:space:]]+push[^;&|]*--force-reset|db:(drop|reset)|migrate:(fresh|reset)|supabase[[:space:]]+db[[:space:]]+reset)' \
  && deny "데이터베이스 초기화/삭제 명령은 차단되어 있습니다"

# ---------- Docker (볼륨 = DB 데이터) ----------
m "docker(${S}+|-)compose[^;&|]*${S}down[^;&|]*${S}(-v|--volumes)${Q}" && deny "docker compose down -v는 볼륨(DB 데이터)을 지우므로 차단되어 있습니다"
m "docker${S}+volume${S}+(rm|remove|prune)" && deny "docker 볼륨 삭제는 차단되어 있습니다"
m "docker${S}+system${S}+prune[^;&|]*--volumes" && deny "docker system prune --volumes는 차단되어 있습니다"
m "docker${S}+(system|image|container|network|builder)${S}+prune" && ask "docker prune은 확인이 필요합니다"

# ---------- 서버 접속 끊김 / 시스템 ----------
m "ufw${S}+(--force${S}+)?(disable|reset)" && deny "ufw disable/reset은 서버 접속이 끊길 수 있어 차단되어 있습니다"
m "iptables${S}([^;&|]*${S})?(-F|--flush)${Q}|nft${S}+flush" && deny "방화벽 규칙 초기화는 차단되어 있습니다"
m "systemctl${S}+(stop|disable|mask)${S}[^;&|]*\bsshd?(\.service|\.socket)?\b|service${S}+sshd?${S}+stop" && deny "ssh 서비스 중지는 서버 접속이 끊기므로 차단되어 있습니다"
m "crontab${S}+(-u${S}+[^[:space:]]+${S}+)?-[a-z]*r" && deny "crontab -r(전체 삭제)은 차단되어 있습니다"
m "(chmod|chown)${S}+-R${S}[^;&|]*${S}/(${S}|\$)|chmod${S}+-R${S}+0?777" && deny "루트 경로 권한 일괄 변경/777은 차단되어 있습니다"
m "${B}(sudo${S}+)?(reboot|shutdown|halt|poweroff)${Q}|systemctl${S}+(reboot|poweroff|halt)" && ask "재부팅/종료는 확인이 필요합니다"
m "(^|[;&|[:space:]])(mkfs(\.[a-z0-9]+)?|diskutil${S}+(erase|zero|secureErase)[a-zA-Z]*)${S}|(^|[;&|[:space:]])dd${S}[^;&|]*of=/dev/" && deny "디스크 포맷/덮어쓰기 명령은 차단되어 있습니다"

# ---------- 되돌릴 수 없는 외부 작업 ----------
m "gh${S}+repo${S}+delete" && deny "gh repo delete는 차단되어 있습니다"
m "terraform${S}[^;&|]*(destroy|apply[^;&|]*-destroy)" && deny "terraform destroy는 차단되어 있습니다"
m "aws${S}+s3${S}+(rm${S}[^;&|]*--recursive|rb${S})" && deny "S3 일괄 삭제는 차단되어 있습니다"
m "(npm|pnpm|yarn|bun)${S}+publish|gh${S}+release${S}+delete|kubectl(${S}[^;&|]*)?${S}delete${S}" && ask "배포/삭제 같은 외부 작업은 확인이 필요합니다"
m "(curl|wget)${S}[^;&]*\|${S}*(sudo${S}+)?(ba|z|da)?sh\b|(ba|z)?sh${S}+(-c${S}+)?[\"']?(<\(|\\\$\()${S}*(curl|wget)" && ask "원격 스크립트를 바로 실행하는 것은 확인이 필요합니다"

# ---------- 보호 파일: 읽기는 허용, 수정·삭제는 차단 ----------
HOMEP='(~|\$HOME|\$\{HOME\}|/Users/[^/[:space:]]+|/home/[^/[:space:]]+|/root)'
ENV='\.env(\.[A-Za-z0-9_.-]+)?'"$Q"
CRED='\.ssh(/|'"$Q"')|\.aws/|\.pem'"$Q"'|\.key'"$Q"'|credentials\.json|\.netrc'
HOOKS='\.claude/hooks(/|'"$Q"')'
GSET="$HOMEP/\.claude/settings(\.local)?\.json"
PSET='\.claude/settings(\.local)?\.json'
# 홈 디렉터리에서 실행 중이거나 ~/.claude로 cd한 경우, 상대경로 설정 파일도 전역 설정으로 본다
[ -n "$cwd" ] && [ "$cwd" = "$HOME" ] && GSET="($GSET|(^|[[:space:]\"'=])(\./)?$PSET)"
[ -n "$cwd" ] && [ "$cwd" = "$HOME/.claude" ] && GSET="($GSET|(^|[[:space:]\"'=/])settings(\.local)?\.json)"
m "cd${S}+[\"']?$HOMEP/\.claude/?[\"']?(${S}|\$)" && GSET="($GSET|(^|[[:space:]\"'=/])settings(\.local)?\.json)"
# VPS 배포(ssh/scp/rsync)에서는 .env 생성·수정을 허용(삭제는 계속 차단)
REMOTE=0; m "(^|[[:space:];&|(])(ssh|scp|rsync)${S}" && REMOTE=1

W1="${B}(sudo${S}+)?(rm|rmdir|mv|tee|truncate|shred|chmod|chown|unlink|dd)${S}|(sed|perl)${S}[^|]*-[a-zA-Z]*i"
W2="${B}(sudo${S}+)?(cp|rsync|install|ln|scp)${S}"
writes() {   # $1=경로 패턴, $2=명령 조각 → 그 경로를 수정/삭제하면 0
  local p=$1 s=$2
  { grep -Eq "$p" <<<"$s" && grep -Eq "$W1" <<<"$s"; } && return 0
  grep -Eq ">${S}*[\"']?[^[:space:]]*($p)" <<<"$s" && return 0
  grep -Eq "$W2" <<<"$s" && grep -Eq "($p)" <<<"$(awk '{print $NF}' <<<"$s") " && return 0
  return 1
}
while IFS= read -r seg; do
  [ -z "$seg" ] && continue
  seg=$(sed -E "$ENVSAFE" <<<"$seg")
  writes "$HOOKS" "$seg" && deny "안전장치(훅) 파일 수정/삭제는 차단되어 있습니다"
  writes "$GSET"  "$seg" && deny "전역 Claude 설정 파일 수정은 차단되어 있습니다"
  writes "$CRED"  "$seg" && deny "인증 정보 파일 수정/삭제는 차단되어 있습니다(읽기는 가능)"
  if [ $REMOTE = 1 ]; then
    grep -Eq "${B}(sudo${S}+)?(rm|shred|unlink)${S}[^;&|]*$ENV" <<<"$seg" && deny ".env 삭제는 차단되어 있습니다(VPS 배포 중 생성·수정은 가능)"
  else
    writes "$ENV" "$seg" && deny ".env 수정/삭제는 차단되어 있습니다(읽기는 가능)"
  fi
  writes "$PSET" "$seg" && ask "프로젝트 Claude 설정 파일 수정은 확인이 필요합니다"
  writes 'sshd_config' "$seg" && ask "sshd_config 수정은 서버 접속에 영향을 줄 수 있어 확인이 필요합니다"
done <<<"$segs"

[ -z "$decision" ] && exit 0

# ---------- 기록 (비밀값처럼 보이는 KEY=value는 가림) ----------
{
  [ -f "$LOG" ] && [ "$(wc -c <"$LOG")" -gt 1048576 ] && tail -n 2000 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
  masked=$(tr '\n\t' '  ' <<<"$cmd" | sed -E 's/([A-Za-z_][A-Za-z0-9_]*=)[^[:space:]"'\'']+/\1***/g' | cut -c1-300)
  (umask 077; printf '%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "$decision" "$cwd" "$reason" "$masked" >>"$LOG")
} 2>/dev/null

if [ "$decision" = deny ]; then msg="$reason — 꼭 필요하면 사용자가 직접 터미널에서 실행하세요."
else msg="$reason"; fi
jq -n --arg d "$decision" --arg r "$msg" \
  '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:$d,permissionDecisionReason:$r}}'
