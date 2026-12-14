#!/usr/bin/env bash
# 下载或更新万象 LTS 语法模型到指定 Rime 用户目录.

set -euo pipefail

target="${1:?用法: $0 <Rime 用户目录>}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/rime-package"
url="https://github.com/amzxyz/RIME-LMDG/releases/download/LTS/wanxiang-lts-zh-hans.gram"
name="wanxiang-lts-zh-hans.gram"
gram="$cache/$name"
meta="$cache/$name.meta"

mkdir -p "$cache" "$target"

remote_len=""
remote_etag=""
if headers="$(curl -fsIL --retry 3 "$url" 2>/dev/null)"; then
  headers="$(printf '%s\n' "$headers" | tr -d '\r')"
  remote_len="$(printf '%s\n' "$headers" | awk 'tolower($1) == "content-length:" { len = $2 } END { print len }')"
  remote_etag="$(printf '%s\n' "$headers" | awk 'tolower($1) == "etag:" { etag = $2 } END { print etag }')"
fi

cached_len=""
cached_etag=""
if [ -f "$meta" ]; then
  cached_len="$(sed -n 's/^len=//p' "$meta")"
  cached_etag="$(sed -n 's/^etag=//p' "$meta")"
fi

stale=1
if [ -f "$gram" ]; then
  if [ -z "$remote_len" ] || { [ "$cached_len" = "$remote_len" ] && [ "$cached_etag" = "$remote_etag" ]; }; then
    stale=0
  fi
fi

if [ "$stale" -eq 1 ]; then
  if [ ! -f "$gram" ] && [ -z "$remote_len" ] && [ -f "$target/$name" ]; then
    cp -p "$target/$name" "$gram"
  else
    curl -fL --retry 3 "$url" -o "$gram.tmp"
    mv "$gram.tmp" "$gram"
    printf 'len=%s\netag=%s\n' "$remote_len" "$remote_etag" >"$meta"
  fi
fi

if [ -f "$target/$name" ] && cmp -s "$gram" "$target/$name"; then
  echo "语法模型已是最新: $target/$name"
  exit 0
fi

cp -p "$gram" "$target/"
echo "已安装 $name 到 $target"
