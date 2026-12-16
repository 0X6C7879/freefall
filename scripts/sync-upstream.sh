#!/bin/sh
# 同步官方上游更新并自动重新构建本地稳定签名版 Freefall.app。
# 用法:
#   scripts/sync-upstream.sh            # 默认 rebase 当前分支到 upstream/main 并重编
#   scripts/sync-upstream.sh --merge    # 使用 merge 代替 rebase
#   scripts/sync-upstream.sh --no-build # 仅同步代码，不重新编译
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

STRATEGY="rebase"
DO_BUILD=1
for arg in "$@"; do
  case "$arg" in
    --merge) STRATEGY="merge" ;;
    --no-build) DO_BUILD=0 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "未知参数: $arg"; exit 2 ;;
  esac
done

CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [ -n "$(git status --porcelain)" ]; then
  echo "错误：工作区有未提交改动，请先 git commit 或 git stash 后再同步。" >&2
  exit 1
fi

echo "==> 拉取官方上游 upstream/main"
git fetch upstream main

if git show-ref --verify --quiet refs/heads/main; then
  if [ "$CURRENT_BRANCH" != "main" ]; then
    git fetch upstream main:main 2>/dev/null || true
  fi
fi

echo "==> 将分支 $CURRENT_BRANCH 以 $STRATEGY 方式同步到 upstream/main"
if [ "$STRATEGY" = "merge" ]; then
  if ! git merge --no-edit upstream/main; then
    echo "同步产生冲突：请解决冲突后执行 git commit，再运行 make app-stable 重新打包。" >&2
    exit 1
  fi
else
  if ! git rebase upstream/main; then
    echo "同步产生冲突：请解决冲突后执行 git rebase --continue，再运行 make app-stable 重新打包。" >&2
    exit 1
  fi
fi

if [ "$DO_BUILD" = 1 ]; then
  echo "==> 重新编译 Freefall.app (本地稳定签名，保留 macOS 权限)"
  FREEFALL_LOCAL_SIGN=1 "$ROOT/app/scripts/bundle.sh"
  echo "==> 完成！如 Python 依赖也有更新，可再运行一次: make app-stable"
fi
