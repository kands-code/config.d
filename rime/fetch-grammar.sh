#!/usr/bin/env bash
# 下载万象 LTS 语法模型到指定 Rime 用户目录.

set -euo pipefail

target="${1:?用法: $0 <Rime 用户目录>}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/rime-package"
url="https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram"
gram="$cache/wanxiang-lts-zh-hans.gram"

mkdir -p "$cache" "$target"
if [ ! -f "$gram" ]; then
  curl -fL --retry 3 "$url" -o "$gram.tmp"
  mv "$gram.tmp" "$gram"
fi

cp -p "$gram" "$target/"
echo "已安装 $(basename "$gram") 到 $target"
