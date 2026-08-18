#!/usr/bin/env bash
# 组装 Android 分发包: rime-ice 全部方案与词库, カギロイ, 万象 LTS 语法模型,
# 以及 shared/ 中的 patch. カギロイ 使用 build 分支的预编译文件.
#
# 用法:
#   ./package.sh [输出目录]
#
# 默认输出到仓库根目录的 dist/, 产物为 rime.zip 与 metadata.txt.
# 依赖: bash, curl, git, unzip, zip, find.
# 语法模型缓存在 ${XDG_CACHE_HOME:-$HOME/.cache}/rime-package/.

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(dirname "$here")"
out="${1:-$root/dist}"

mkdir -p "$out"
out="$(cd "$out" && pwd)"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

cache="${XDG_CACHE_HOME:-$HOME/.cache}/rime-package"
mkdir -p "$cache" "$work/rime"

echo "下载 rime-ice"
curl -fsSL --retry 3 \
  https://github.com/iDvel/rime-ice/releases/download/nightly/full.zip \
  -o "$work/full.zip"
unzip -q "$work/full.zip" -d "$work/rime"

echo "下载 kagiroi"
git clone --depth 1 -q --branch build https://github.com/rimeinn/rime-kagiroi "$work/kagiroi"
mkdir -p "$work/rime/lua/kagiroi" "$work/rime/opencc"
cp "$work"/kagiroi/lua/kagiroi/*.lua "$work/rime/lua/kagiroi/"
cp "$work"/kagiroi/opencc/* "$work/rime/opencc/"
cp "$work"/kagiroi/kagiroi*.yaml "$work"/kagiroi/kagiroi.ico "$work/rime/"
mkdir -p "$work/rime/build"
cp -a "$work"/kagiroi/build/. "$work/rime/build/"
curl -fsSL --retry 3 https://raw.githubusercontent.com/rimeinn/rime-kagiroi/main/LICENSE \
  -o "$work/rime/LICENSE-kagiroi"

echo "下载语法模型"
gram="$cache/wanxiang-lts-zh-hans.gram"
if [ ! -f "$gram" ]; then
  curl -fL --retry 3 \
    https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram \
    -o "$gram.tmp"
  mv "$gram.tmp" "$gram"
fi
cp "$gram" "$work/rime/"

echo "应用共用设置"
"$here/install.sh" --no-local --no-sources "$work/rime"

rm -rf "$work/rime/sync"
rm -rf "$work/rime"/.rime-config-backup-*
rm -f "$work/rime/installation.yaml" "$work/rime/user.yaml" \
  "$work/rime/squirrel.yaml" "$work/rime/weasel.yaml" "$work/rime/.DS_Store"
find "$work/rime" -name '*.userdb' -prune -exec rm -rf {} +

echo "打包"
asset="$out/rime.zip"
rm -f "$asset"
(cd "$work/rime" && zip -qr -n .gram "$asset" .)

{
  echo "rime-ice: $(git ls-remote https://github.com/iDvel/rime-ice refs/heads/main | cut -f1)"
  echo "kagiroi: $(git -C "$work/kagiroi" rev-parse HEAD) (build)"
  echo "grammar: amzxyz/RIME-LMDG LTS, CC-BY-4.0"
} >"$out/metadata.txt"

echo "产物: $asset"
du -h "$asset" | cut -f1
