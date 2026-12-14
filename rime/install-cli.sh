#!/usr/bin/env bash
# 安装或更新 rime-cli 到 RIME_BIN_DIR.

set -euo pipefail

workspace="${RIME_WORKSPACE:-${XDG_STATE_HOME:-$HOME/.local/state}/rime}"
bin_dir="${RIME_BIN_DIR:-$workspace/bin}"
version="${RIME_CLI_VERSION:-latest}"

os="$(uname -s)"
arch="$(uname -m)"

case "$os/$arch" in
Darwin/arm64)
  asset="rime-cli-macOS.tar.gz"
  ;;
Linux/x86_64)
  asset="rime-cli-Linux.tar.gz"
  ;;
*)
  echo "暂无可用的预编译包: $os/$arch" >&2
  echo "请改用 cargo install rime-cli." >&2
  exit 1
  ;;
esac

case "$version" in
latest | v*) ;;
*) version="v$version" ;;
esac

if ! command -v curl >/dev/null 2>&1; then
  echo "需要 curl." >&2
  exit 1
fi

tmp="/tmp/rime-cli-install"
rm -rf "$tmp"
mkdir -p "$tmp/extract" "$bin_dir"
trap 'rm -rf "$tmp"' EXIT

if [ "$version" = "latest" ]; then
  url="https://github.com/lotem/rime-cli/releases/latest/download/${asset}"
else
  url="https://github.com/lotem/rime-cli/releases/download/${version}/${asset}"
fi

curl -fsSL --retry 3 "$url" -o "$tmp/$asset"
tar -xzf "$tmp/$asset" -C "$tmp/extract"

if [ "$os" = "Darwin" ]; then
  rm -rf "$bin_dir/rime-plugins"
  rm -f "$bin_dir"/librime*.dylib
fi

cp -RPp "$tmp/extract/." "$bin_dir/"
chmod +x "$bin_dir/rime"

if [ "$os" = "Darwin" ]; then
  xattr -dr com.apple.quarantine "$bin_dir" 2>/dev/null || true
fi

if ! "$bin_dir/rime" --version; then
  echo "rime-cli 已安装到 $bin_dir, 但无法执行." >&2
  echo "Linux 需要安装 librime." >&2
  exit 1
fi
