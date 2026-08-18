#!/usr/bin/env bash
# 将 rime-cli 工作区, rime/shared 与平台目录应用到指定 Rime 用户目录.
# 用法: ./install.sh [macos|linux|<目录>] [--no-local] [--no-sources]

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target=""
skip_local=0
sync_sources=1

for arg in "$@"; do
  case "$arg" in
  --no-local) skip_local=1 ;;
  --no-sources) sync_sources=0 ;;
  *) target="$arg" ;;
  esac
done
target="${target:-macos}"
platform=""

case "$target" in
macos | mac)
  target="$HOME/Library/Rime"
  platform="macos"
  ;;
linux)
  target="$HOME/.config/ibus/rime"
  platform="linux"
  ;;
esac

if [ ! -d "$target" ]; then
  echo "目标目录不存在: $target" >&2
  echo "请先安装对应的 Rime 前端, 或用参数指定实际的用户目录." >&2
  exit 1
fi

stamp="$(date +%Y%m%d-%H%M%S)"
backup="$target/.rime-config-backup-$stamp"
applied=0
workspace="${RIME_WORKSPACE:-${XDG_STATE_HOME:-$HOME/.local/state}/rime}"

apply_tree() {
  local src="$1"
  local prune_build="${2:-0}"
  local rel dst
  [ -d "$src" ] || return 0
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    case "$rel" in
    user.yaml|installation.yaml|*.custom.yaml|*.userdb|*.userdb/*|*.userdb.*|*.DS_Store)
      continue
      ;;
    esac
    dst="$target/$rel"
    if [ -f "$dst" ] && cmp -s "$f" "$dst"; then
      continue
    fi
    mkdir -p "$(dirname "$dst")"
    cp -p "$f" "$dst"
    applied=$((applied + 1))
  done < <(
    if [ "$prune_build" -eq 1 ]; then
      find "$src" -path "$src/build" -prune -o -type f -print0
    else
      find "$src" -type f -print0
    fi
  )
}

apply_dir() {
  local src="$1"
  [ -d "$src" ] || return 0
  for f in "$src"/*; do
    [ -f "$f" ] || continue
    local base
    base="$(basename "$f")"
    if [ -f "$target/$base" ] && ! cmp -s "$f" "$target/$base"; then
      mkdir -p "$backup"
      cp -p "$target/$base" "$backup/$base"
    fi
    cp -p "$f" "$target/$base"
    echo "  已复制 $base"
    applied=$((applied + 1))
  done
}

if [ "$sync_sources" -eq 1 ]; then
  if [ -d "$workspace/src" ]; then
    echo "同步 rime-cli 源文件: $workspace/src"
    apply_tree "$workspace/src" 0
    if [ -d "$workspace/stage" ]; then
      echo "同步 rime-cli 运行时资源: $workspace/stage"
      # build 由前端生成.
      apply_tree "$workspace/stage" 1
    fi
  else
    echo "未找到 $workspace/src, 跳过源文件同步." >&2
    echo "请先执行 rime install." >&2
  fi
fi

echo "应用共用设置到 $target"
apply_dir "$here/shared"

if [ -n "$platform" ] && [ -d "$here/$platform" ]; then
  echo "应用平台设置: $platform/"
  apply_dir "$here/$platform"
fi

if [ "$skip_local" -eq 0 ]; then
  echo "应用本机覆盖: local/"
  apply_dir "$here/local"
fi

if [ "$platform" = "linux" ] && [ -f "$target/ibus_rime.custom.yaml" ]; then
  # 触发 ibus-rime 重建 build/ibus_rime.yaml.
  touch "$target/ibus_rime.custom.yaml"
  rm -f "$target/build/ibus_rime.yaml"
fi

# 保留输入法内置外观设置.
if [ "$target" = "$HOME/Library/Rime" ] && [ -f "$target/squirrel.yaml" ]; then
  mkdir -p "$backup"
  mv "$target/squirrel.yaml" "$backup/squirrel.yaml"
  echo "  已移除 squirrel.yaml 并备份"
  applied=$((applied + 1))
fi

if [ "$applied" -eq 0 ]; then
  echo "没有可应用的文件."
else
  echo
  echo "完成. 请在各前端执行重新部署:"
  echo "  macOS   : /Library/Input\\ Methods/Squirrel.app/Contents/MacOS/Squirrel --reload"
  echo "  Linux   : ibus-daemon -drx"
  echo "  Android : 在输入法中执行部署"
fi
