#!/usr/bin/env bash
# F-Droid fdroiddata 收录 MR 一键提交 —— 唯一需要用户提供的东西:
#   一个具备 api 权限的 GitLab Personal Access Token(环境变量 GITLAB_TOKEN,
#   只在本进程内使用,不写入任何文件)。
# 用法:
#   GITLAB_TOKEN=glpat-xxxx ./tool/fdroid_submit_mr.sh
# 行为(全部幂等,中断后重跑安全):
#   fork fdroid/fdroiddata → 等待导入完成 → 建 add-io.github.iptton.dshapp
#   分支 → 把 docs/fdroid/io.github.iptton.dshapp.yml 提交为
#   metadata/io.github.iptton.dshapp.yml → 对上游开跨仓 MR。
# 上游仓库体量大,首次 fork 导入可能要数十分钟;超时后按提示重跑即可续传。
set -euo pipefail
cd "$(dirname "$0")/.."

API="https://gitlab.com/api/v4"
UPSTREAM_ID=36528               # fdroid/fdroiddata(2026-09-01 实测)
UPSTREAM_ENC="fdroid%2Ffdroiddata"
BRANCH="add-io.github.iptton.dshapp"
SRC="docs/fdroid/io.github.iptton.dshapp.yml"
DST_ENC="metadata%2Fio.github.iptton.dshapp.yml"
H=("PRIVATE-TOKEN: ${GITLAB_TOKEN:?必须以 GITLAB_TOKEN 环境变量提供具备 api 权限的 Personal Access Token}")

api() { curl -sf -H "${H[0]}" "$@"; }

# 0) 身份确认
ME=$(api "$API/user" | python3 -c 'import json,sys;print(json.load(sys.stdin)["username"])')
echo "[mr] 认证成功:@$ME"

# 1) fork(幂等)
FORK_ID=$(api "$API/projects/$ME%2Ffdroiddata" 2>/dev/null \
  | python3 -c 'import json,sys;d=json.load(sys.stdin);print(d.get("id",""))' || true)
if [[ -z "$FORK_ID" ]]; then
  echo "[mr] fork fdroid/fdroiddata 到 @$ME ..."
  FORK_ID=$(curl -sf -X POST -H "${H[0]}" "$API/projects/$UPSTREAM_ENC/fork" \
    | python3 -c 'import json,sys;print(json.load(sys.stdin)["id"])')
else
  echo "[mr] fork 已存在(id=$FORK_ID),复用。"
fi

# 2) 等待导入完成(大仓库可达数十分钟;超时退出后重跑续传)
for i in $(seq 1 120); do
  ST=$(api "$API/projects/$FORK_ID" | python3 -c 'import json,sys;print(json.load(sys.stdin)["import_status"])')
  [[ "$ST" == "finished" ]] && break
  if [[ $((i % 8)) == 1 ]]; then echo "[mr] fork 导入中(import_status=$ST),每 15s 轮询 ..."; fi
  sleep 15
done
[[ "$ST" == "finished" ]] || { echo "[mr] 导入超时未完成(status=$ST);稍后重跑本脚本续传。" >&2; exit 1; }
echo "[mr] fork 导入完成。"

# 3) 建分支(幂等)
if api "$API/projects/$FORK_ID/repository/branches/$BRANCH" >/dev/null 2>&1; then
  echo "[mr] 分支已存在:$BRANCH"
else
  api -X POST "$API/projects/$FORK_ID/repository/branches?branch=$BRANCH&ref=master" >/dev/null
  echo "[mr] 分支已建:$BRANCH"
fi

# 4) 提交 metadata 文件(存在=更新,不存在=创建)
B64=$(base64 < "$SRC" | tr -d '\n')
if api "$API/projects/$FORK_ID/repository/files/$DST_ENC?ref=$BRANCH" >/dev/null 2>&1; then
  VERB=PUT; MSG="chore: update io.github.iptton.dshapp metadata"
else
  VERB=POST; MSG="add io.github.iptton.dshapp (DshAPP) metadata"
fi
CODE=$(curl -s -o /dev/null -w "%{http_code}" -X "$VERB" -H "${H[0]}" -H "Content-Type: application/json" \
  -d "{\"branch\":\"$BRANCH\",\"commit_message\":\"$MSG\",\"content\":\"$B64\",\"encoding\":\"base64\"}" \
  "$API/projects/$FORK_ID/repository/files/$DST_ENC")
[[ "$CODE" =~ ^20 ]] || { echo "[mr] 文件提交失败(HTTP $CODE)" >&2; exit 1; }
echo "[mr] metadata 文件已提交($VERB,HTTP $CODE)。"

# 5) 开跨仓 MR(幂等:同源分支已有 opened MR 则直接给链接)
EXISTING=$(api "$API/projects/$UPSTREAM_ID/merge_requests?source_branch=$BRANCH&state=opened" \
  | python3 -c 'import json,sys;mr=json.load(sys.stdin);print(mr[0]["web_url"] if mr else "")')
if [[ -n "$EXISTING" ]]; then
  echo "[mr] MR 已存在:$EXISTING"
  exit 0
fi
MR_URL=$(curl -sf -X POST -H "${H[0]}" -H "Content-Type: application/json" \
  -d "{
    \"source_branch\":\"$BRANCH\",
    \"target_branch\":\"master\",
    \"target_project_id\":$UPSTREAM_ID,
    \"title\":\"Add io.github.iptton.dshapp (DshAPP)\",
    \"description\":\"Add DshAPP (package io.github.iptton.dshapp), a GPL-3.0-only Flutter client for self-hosted DeepSeek Harness (DSH).\\n\\nNotes for review:\\n- Uses the flutter srclib, pinned via .flutter-version = 3.35.7 (upstream tag) with srclib flutter@3.35.7.\\n- prebuild runs tool/fdroid_prepare.sh: it strips the mobile_scanner dependency (pulls proprietary MLKit binaries on Android) and swaps in a clipboard-paste fallback page — same approach as info.zverev.ilya.every_door.\\n- flutter_webrtc is kept: precedent chat.fluffy.fluffychat ships it in the main repository.\\n- Store metadata (fastlane/metadata/android) including 6 phone screenshots and changelog lives in the source repo.\\n\"
  }" \
  "$API/projects/$FORK_ID/merge_requests" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin)["web_url"])')
echo "[mr] ✅ MR 已创建:$MR_URL"
