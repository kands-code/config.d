#!/usr/bin/env bash
# 将桌面端配置就地安装到 Rime 用户目录.
# 用法: ./install.sh [macos|linux] [--force]

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
workspace="${RIME_WORKSPACE:-${XDG_STATE_HOME:-$HOME/.local/state}/rime}"
bin="${RIME_BIN_DIR:-$workspace/bin}/rime"
platform=""
force=0

for arg in "$@"; do
  case "$arg" in
  --force) force=1 ;;
  macos | mac) platform="macos" ;;
  linux) platform="linux" ;;
  *)
    echo "未知参数: $arg" >&2
    echo "用法: $0 [macos|linux] [--force]" >&2
    exit 1
    ;;
  esac
done
platform="${platform:-macos}"

case "$platform" in
macos)
  frontend="squirrel"
  target="$HOME/Library/Rime"
  recipe="$here/recipes/desktop.recipe.toml"
  ;;
linux)
  frontend="ibus-rime"
  target="$HOME/.config/ibus/rime"
  recipe="$here/recipes/linux.recipe.toml"
  ;;
esac

if [ ! -x "$bin" ]; then
  echo "未找到 rime-cli: $bin" >&2
  echo "请先执行 $here/install-cli.sh." >&2
  exit 1
fi

if [ ! -d "$target" ]; then
  echo "目标目录不存在: $target" >&2
  echo "请先安装对应的 Rime 前端." >&2
  exit 1
fi

"$here/fetch-grammar.sh" "$target"

args=(install "$recipe" --frontend "$frontend")
if [ "$force" -eq 1 ]; then
  args+=(--force)
fi
"$bin" "${args[@]}"

if [ "$platform" = "macos" ] && [ -f "$target/squirrel.yaml" ]; then
  backup="$target/.rime-config-backup-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$backup"
  mv "$target/squirrel.yaml" "$backup/squirrel.yaml"
  echo "已移除 squirrel.yaml, 备份到 $backup."
fi

if [ "$platform" = "linux" ] && [ -f "$target/ibus_rime.custom.yaml" ]; then
  # 触发 ibus-rime 重建 build/ibus_rime.yaml.
  touch "$target/ibus_rime.custom.yaml"
  rm -f "$target/build/ibus_rime.yaml"
fi

case "$platform" in
macos)
  squirrel="/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel"
  if [ -x "$squirrel" ] && "$squirrel" --reload; then
    echo "已触发 Squirrel 重新部署."
  else
    echo "请在 Squirrel 菜单中执行重新部署."
  fi
  ;;
linux)
  if command -v ibus-daemon >/dev/null 2>&1 && ibus-daemon -drx; then
    echo "已重启 ibus-daemon."
  else
    echo "请在 IBus 菜单中执行部署."
  fi
  ;;
esac
