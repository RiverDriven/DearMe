#!/usr/bin/env bash
# 发布：从源码树同步站点产物到本发布树，提交后推送到发布源 DearMe，触发 Pages 部署。
# 本目录的 origin 指向发布源（RiverDriven/DearMe），只放站点产物，不放源码。
# 用法：
#   ./publish.sh                       # 自动生成带时间戳的提交说明
#   ./publish.sh "同步最新文案与图标"  # 自定义提交说明

set -e
cd "$(dirname "$0")"

SRC="${SOURCE_DIR:-../DearMe}"
MSG="${1:-Publish site $(date '+%Y-%m-%d %H:%M')}"

if [ ! -f "$SRC/index.html" ]; then
  echo "找不到源码树：$SRC/index.html" >&2
  echo "可用 SOURCE_DIR 环境变量指定源码目录的绝对路径。" >&2
  exit 1
fi

echo "=== 从 $SRC 同步站点产物 ==="
cp "$SRC/index.html" ./index.html
cp -R "$SRC/assets/." ./assets/
cp -R "$SRC/library/." ./library/

echo "=== 校验产物完整 ==="
test -f ./index.html
test -f ./assets/dearme-icon-512.png
test -f ./library/v1.json

if [ -z "$(git status --porcelain)" ]; then
  echo "产物与发布源一致，无需发布。"
  exit 0
fi

git add -A
git commit -m "$MSG"

# 本地代理对 HTTP2 偶发失败，用 HTTP/1.1 并对 502/Empty reply 重试。
for i in 1 2 3; do
  if git -c http.version=HTTP/1.1 push origin main; then
    break
  fi
  echo "push 失败，重试 $i/3 ..."
  if [ "$i" -eq 3 ]; then
    echo "推送失败，请检查网络代理后重试。" >&2
    exit 1
  fi
  sleep 2
done

echo ""
echo "已推送发布源，GitHub Actions 正在部署（约 1 分钟）。"
echo "页面地址：https://RiverDriven.github.io/DearMe/"
echo "查看部署状态：gh run list --repo RiverDriven/DearMe"
