#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

REPO_NAME="atelier-macos-savers"
REPO_DESC="Atelier Savers: 6 elevated, museum-grade native macOS screensavers inspired by Fliqlo, Padbury, Braun, Word Clock, Macintosh 1984 & Drift/Flurry (Swift Universal Binary + GitHub Actions auto-build)"

echo "=================================================="
echo "  Atelier macOS Savers — GitHub 一键上传助手"
echo "=================================================="

if [[ ! -d .git ]]; then
  git init -b main
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "feat: initial release of 6 elevated Atelier macOS screensavers"
fi

# Mode 1: Argument provided (e.g. ./upload_to_github.sh https://github.com/user/repo.git)
if [[ -n "${1:-}" ]]; then
  REMOTE_URL="$1"
  if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "$REMOTE_URL"
  else
    git remote add origin "$REMOTE_URL"
  fi
  git push -u origin main
  echo ""
  echo "推送成功！GitHub Actions 已自动开始编译全部 6 款 .saver 安装包。"
  exit 0
fi

# Mode 2: GitHub CLI (gh) installed & authenticated
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  echo "检测到已登录的 GitHub CLI (gh)，将自动创建公开仓库 ${REPO_NAME} 并推送..."
  gh repo create "$REPO_NAME" --public --description "$REPO_DESC" --source=. --remote=origin --push
  echo ""
  echo "上传完成！打开 GitHub 仓库的 Actions 页面即可下载自动编译好的 .saver 压缩包。"
  exit 0
fi

# Mode 3: Interactive prompt for remote URL
echo ""
echo "未检测到已登录的 gh CLI。请先在 GitHub 网页新建一个空仓库（不要勾选 README/License），"
echo "然后把仓库地址粘贴到下面（支持 HTTPS 或 SSH，例如 https://github.com/你的用户名/${REPO_NAME}.git）："
read -r -p "GitHub 仓库地址: " REMOTE_URL

if [[ -z "$REMOTE_URL" ]]; then
  echo "未输入地址，已取消。你也可以直接运行："
  echo "  ./upload_to_github.sh https://github.com/你的用户名/${REPO_NAME}.git"
  exit 1
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

git push -u origin main
echo ""
echo "推送成功！前往仓库的 Actions 标签页即可看到 macOS 自动编译任务。"
