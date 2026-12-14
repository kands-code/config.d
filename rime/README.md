# rime

雾凇拼音小鹤双拼与カギロイ日文罗马字输入的个人配置, 在 macOS, Linux 与 Android 之间同步.

macOS 与 Linux 使用 rime-cli 就地安装到输入法用户目录. Android 使用 `package.sh` 生成的 `rime.zip`.
rime-cli 的工作区位于 `~/.local/state/rime`, 二进制位于 `~/.local/state/rime/bin`.

## 目录

```text
rime/install-cli.sh          # 安装或更新 rime-cli
rime/install.sh              # 就地安装桌面端配置
rime/fetch-grammar.sh        # 下载万象 LTS 语法模型
rime/package.sh              # 组装 Android 分发包
rime/recipes/desktop.recipe.toml
rime/recipes/linux.recipe.toml
rime/recipes/rime-ice.recipe.toml
rime/recipes/kagiroi.recipe.toml
rime/shared/                 # 跨平台 patch 与自定义短语
rime/linux/                  # Linux 平台 patch
rime/local/                  # 本机专用覆盖
```

`shared/`, `linux/` 与 `local/` 各自包含 `recipe.toml`, 由 rime-cli 作为本地配方安装.
补丁在安装时写入输入法用户目录.
`local/` 中的文件不参与跨机同步.

## 环境

`bash/profile` 与 `zsh/zshenv` 设置以下变量:

```bash
RIME_WORKSPACE=~/.local/state/rime
RIME_BIN_DIR=~/.local/state/rime/bin
RIME_NO_MODIFY_PATH=1
RIME_FRONTEND=ibus-rime
```

macOS 的 `RIME_FRONTEND` 为 `squirrel`.
`RIME_NO_MODIFY_PATH=1` 阻止官方安装脚本写入 shell 配置. 新变量在重新打开终端后生效.

`rime install` 在设置 `RIME_FRONTEND` 或传入 `--frontend` 时直接写入输入法用户目录.
`install.sh` 总是显式传入前端名称, 因此不受当前 shell 中 `RIME_FRONTEND` 的影响.

## 当前配置

- 中文: 雾凇拼音 `double_pinyin_flypy`, 默认简体, 挂载万象 LTS 语法模型
- 日文: `kagiroi`, 罗马字输入
- Linux: ibus-rime 竖排候选
- `Ctrl+1` 切换中英文
- `Ctrl+Shift+J` 在最近两个方案间切换, 即中文与日文互切

以下按键绑定由 Rime 处理, 外接键盘可用:

| 按键                             | 作用                                  |
| -------------------------------- | ------------------------------------- |
| `F4` 或 `Ctrl` 加反引号          | 方案菜单                              |
| `Ctrl+Shift+J`                   | 中文与日文切换                        |
| `Ctrl+Shift+4`                   | 简繁切换                              |
| `Ctrl+Shift+3`                   | 中英标点切换                          |
| `Ctrl+1`                         | 中文与英文切换                        |
| `Enter`                          | 上屏原始编码                          |
| `Shift+Enter` 或 `Ctrl+Enter`    | 上屏原始编码, `preedit_format` 已清空 |
| `Ctrl+Shift+Enter`               | 上屏候选的拼音注释                    |
| `Ctrl+U` 或 `Ctrl+I` 或 `Ctrl+O` | 日文: 平假名, 片假名, 半角片假名      |

## 配方

`desktop.recipe.toml` 依赖 `rime-ice.recipe.toml`, `kagiroi.recipe.toml`, `../shared` 与 `../local`.
`linux.recipe.toml` 在桌面配方基础上追加 `../linux`.

`rime-ice.recipe.toml` 声明顶层配置, `cn_dicts/`, `en_dicts/`, `opencc/`, `lua/` 与 `custom_phrase.txt`.
`kagiroi.recipe.toml` 声明方案文件, `lua/`, `opencc/`, `kagiroi.ico` 与 `kagiroi_custom_phrases.txt`.
`custom_phrase.txt`, `custom_phrase_double.txt` 与 `kagiroi_custom_phrases.txt` 属于运行时资源, 由 rime-cli 安装到输入法用户目录.

## 安装

以下命令从仓库根目录开始执行.

### macOS

```bash
./rime/install-cli.sh
./rime/install.sh macos
```

`install.sh` 依次准备语法模型, 调用 `rime install` 就地安装, 移除 `squirrel.yaml` 并备份, 最后触发 Squirrel 重新部署.

### Linux

安装 `ibus-rime` 后执行以下命令. 用户目录为 `~/.config/ibus/rime`.

```bash
./rime/install-cli.sh
./rime/install.sh linux
```

Linux 使用 `linux.recipe.toml`, 安装后强制重建 `build/ibus_rime.yaml` 并执行 `ibus-daemon -drx`.

### Android

1. 从 `rime-latest` release 下载 `rime.zip`, 或执行 `./rime/package.sh` 生成.
2. 将压缩包内容解压到 Rime 用户目录.
3. 在输入法中执行部署.

Android 端需支持 Lua 与 octagram, 万象 LTS 语法模型可直接使用.

## 迁移

从旧 workspace 模式迁移到就地安装时执行一次:

```bash
./rime/install.sh macos --force
```

Linux 将 `macos` 换成 `linux`.
`--force` 允许覆盖未记录在 `installed.toml` 中的旧文件.
迁移完成后可以删除 `$RIME_WORKSPACE/src` 与 `$RIME_WORKSPACE/stage`.

## 更新

```bash
./rime/install-cli.sh
./rime/install.sh macos
```

Linux 将 `macos` 换成 `linux`.

`install.sh` 会重新安装方案包与本地配方. rime-cli 不改动 `*.custom.yaml`; 本仓库的 patch 由 `shared/`, `linux/` 与 `local/` 配方提供.
`fetch-grammar.sh` 在缓存与目标目录都缺少模型时下载 373 MB 的 `wanxiang-lts-zh-hans.gram`. 目标文件内容不同时才会复制.

Android 更新时重新下载 `rime.zip`, 删除旧的 `kagiroi*.dict.yaml` 与 `build/`, 覆盖解压后重新部署.
保留用户目录中的 `installation.yaml`, `*.userdb/` 与 `sync/`.

## 打包

`package.sh` 组装 Android 分发包, 内容包括 rime-ice 的全部方案与词库, カギロイ 的预编译文件, 万象 LTS 语法模型, 以及 `shared/` 中的 patch 与短语.

```bash
./rime/package.sh [输出目录]
```

默认输出到 `dist/`, 产物为 `rime.zip`. 压缩包根目录对应 Rime 用户目录, 解压后即可部署.

カギロイ 使用 build 分支的 `build/`, 不含 `kagiroi*.dict.yaml`. 手机端直接加载预编译词库.
产物不含桌面端配置, `installation.yaml`, `user.yaml`, `sync/` 与 `*.userdb/`.

`.github/workflows/rime.yml` 手动触发该脚本, 并覆盖更新 `rime-latest` release 的 `rime.zip`.

## 不要同步的内容

- `build/`: 本机编译产物. 分发包自带的 `build/kagiroi*` 不要删除.
- `*.userdb/` 与 `sync/`: 运行中的数据库, 实时同步会损坏.
- `installation.yaml` 与 `user.yaml`: 含各机专属的 installation_id.
- `*.gram`: 373 MB, 由 `fetch-grammar.sh` 或 `package.sh` 提供, 不参与词频同步.
