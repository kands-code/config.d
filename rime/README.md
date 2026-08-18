# rime

雾凇拼音小鹤双拼与カギロイ日文罗马字输入的个人配置, 在 macOS, Linux 与 Android 之间同步.

macOS 与 Linux 使用 rime-cli 安装方案本体, 词库与模型. Android 使用 `package.sh` 的产物.
rime-cli 的 workspace 位于 `~/.local/state/rime`, 二进制位于 `~/.local/state/rime/bin`.

## 目录

```text
rime/install-cli.sh          # 安装或更新 rime-cli
rime/install.sh              # 同步工作区与配置到 Rime 目录
rime/fetch-grammar.sh        # 下载万象 LTS 语法模型
rime/package.sh              # 组装 Android 分发包
rime/recipes/rime-ice.recipe.toml
rime/recipes/kagiroi.recipe.toml
rime/recipes/desktop.recipe.toml
rime/shared/default.custom.yaml
rime/shared/double_pinyin_flypy.custom.yaml
rime/shared/melt_eng.custom.yaml
rime/shared/radical_pinyin.custom.yaml
rime/shared/custom_phrase_double.txt
rime/linux/ibus_rime.custom.yaml
rime/local/                  # 本机专用覆盖
```

`shared/` 只包含 custom patch, 不包含 `default.yaml`, `*.schema.yaml`, 词库或 `build/`.
`linux/` 只在 Linux 目标应用.
`install.sh` 同步 `$RIME_WORKSPACE/src` 与 `$RIME_WORKSPACE/stage`, 不含 `build/`.

## 环境

`bash/profile` 与 `zsh/zshenv` 设置以下变量:

```bash
RIME_WORKSPACE=~/.local/state/rime
RIME_BIN_DIR=~/.local/state/rime/bin
RIME_NO_MODIFY_PATH=1
RIME_FRONTEND=ibus-rime
```

macOS 的 `RIME_FRONTEND` 为 `squirrel`.
`RIME_NO_MODIFY_PATH=1` 阻止安装脚本写入 shell 配置. 新变量在重新打开终端后生效.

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

`desktop.recipe.toml` 依赖 `rime-ice.recipe.toml` 与 `kagiroi.recipe.toml`.
`rime-ice.recipe.toml` 声明顶层配置, `cn_dicts/`, `en_dicts/`, `opencc/` 与 `lua/`.
`kagiroi.recipe.toml` 声明方案文件与 `kagiroi.ico`.

## 安装

以下命令从仓库根目录开始执行.

### macOS

```bash
./rime/install-cli.sh
rime install ./rime/recipes/desktop.recipe.toml
./rime/fetch-grammar.sh "$HOME/Library/Rime"
./rime/install.sh macos
"/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel" --reload
```

### Linux

安装 `ibus-rime` 后执行以下命令. 用户目录为 `~/.config/ibus/rime`.

```bash
./rime/install-cli.sh
rime install ./rime/recipes/desktop.recipe.toml
./rime/fetch-grammar.sh "$HOME/.config/ibus/rime"
./rime/install.sh linux
ibus-daemon -drx
```

`ibus-daemon -drx` 重启输入法并重新加载配置. 也可以在 IBus 菜单中执行 Deploy.
候选数量由 `shared/default.custom.yaml` 的 `menu/page_size` 控制. 竖排候选由 `linux/ibus_rime.custom.yaml` 的 `style/horizontal` 控制.

### Android

1. 从 `rime-latest` release 下载 `rime.zip`, 或执行 `./rime/package.sh` 生成.
2. 将压缩包内容解压到 Rime 用户目录.
3. 在输入法中执行部署.

Android 端需支持 Lua 与 octagram, 万象 LTS 语法模型可直接使用.

## 更新

```bash
./rime/install-cli.sh
rime install ./rime/recipes/desktop.recipe.toml
./rime/install.sh macos
"/Library/Input Methods/Squirrel.app/Contents/MacOS/Squirrel" --reload
```

Linux 将 `macos` 换成 `linux`, 并执行 `ibus-daemon -drx`.

rime-cli 不改动 `*.custom.yaml`. 方案包更新后重新执行 `install.sh`, 再让前端重新部署.
`fetch-grammar.sh` 只在缓存缺失时下载 373 MB 的 `wanxiang-lts-zh-hans.gram`.

Android 更新时重新下载 `rime.zip`, 删除旧的 `kagiroi*.dict.yaml` 与 `build/`, 覆盖解压后重新部署.
保留用户目录中的 `installation.yaml`, `*.userdb/` 与 `sync/`.

## 打包

`package.sh` 组装 Android 分发包,
内容包括 rime-ice 的全部方案与词库, カギロイ 的预编译文件, 万象 LTS 语法模型,
以及 `shared/` 中的 patch.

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
